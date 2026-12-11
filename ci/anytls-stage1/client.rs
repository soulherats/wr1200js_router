// Probe entry point only. The protocol, TLS and SOCKS5 remain upstream code.
use std::io::{self, IsTerminal, Read};
use std::path::PathBuf;
use tokio_util::sync::CancellationToken;

const USAGE: &str = "anytls-client --version | --help | {--check|--stdin} [--port N] [--root-cert PEM]\nRead one AnyTLS URI from redirected stdin; SOCKS5 binds to 127.0.0.1 only.";
const MAX_URI: usize = 8192;

fn invalid(msg: &'static str) -> io::Error {
    io::Error::new(io::ErrorKind::InvalidInput, msg)
}

fn main() -> io::Result<()> {
    let mut cli = std::env::args().skip(1);
    let mode = cli.next();
    let check = match mode.as_deref() {
        Some("--version") if cli.len() == 0 => {
            println!("anytls-client {} (wr1200js-stage1)", env!("CARGO_PKG_VERSION"));
            return Ok(());
        }
        Some("--help") if cli.len() == 0 => { println!("{USAGE}"); return Ok(()); }
        Some("--check") => true,
        Some("--stdin") => false,
        _ => return Err(invalid("invalid mode; use --help (never pass a node URL on the command line)")),
    };
    let mut port = 11080u16;
    let mut ca: Option<PathBuf> = None;
    while let Some(opt) = cli.next() {
        match opt.as_str() {
            "--port" => {
                port = cli.next().and_then(|v| v.parse().ok()).filter(|p| *p > 0)
                    .ok_or_else(|| invalid("invalid loopback port"))?;
            }
            "--root-cert" => ca = Some(cli.next().ok_or_else(|| invalid("missing CA path"))?.into()),
            _ => return Err(invalid("unknown option; use --help")),
        }
    }
    let stdin = io::stdin();
    if stdin.is_terminal() { return Err(invalid("use protected redirected stdin, not a terminal")); }
    let mut data = Vec::new();
    stdin.lock().take((MAX_URI + 1) as u64).read_to_end(&mut data)?;
    if data.len() > MAX_URI { return Err(invalid("node input too long")); }
    let text = std::str::from_utf8(&data).map_err(|_| invalid("node input is not UTF-8"))?;
    let uri = text.strip_suffix('\n').unwrap_or(text);
    let uri = uri.strip_suffix('\r').unwrap_or(uri);
    if !uri.starts_with("anytls://") || uri.chars().any(|c| c.is_control() || c.is_whitespace()) {
        return Err(invalid("expected exactly one AnyTLS URI"));
    }
    let listen = format!("socks5://127.0.0.1:{port}");
    let mut args = anytls::ClientArgs::from_cli_args(&[
        "anytls-client", "--url", uri, "--listen", &listen, "--log", "error",
    ]).map_err(|_| invalid("invalid node fields"))?;
    if args.insecure == Some(true) { return Err(invalid("TLS certificate verification is mandatory")); }
    if args.password.as_ref().is_none_or(String::is_empty) { return Err(invalid("missing node password")); }
    args.url = None;
    args.fragment = None;
    args.insecure = Some(false);
    args.root_cert = ca;
    drop(data);
    if check { println!("config-ok"); return Ok(()); } // Does not attest to CA contents or connectivity.
    tokio::runtime::Builder::new_current_thread().enable_all().build()?.block_on(async move {
        let stop = CancellationToken::new();
        let signal_stop = stop.clone();
        let signal = ctrlc2::AsyncCtrlC::new(move || { signal_stop.cancel(); true })?;
        let client = anytls::run_client(stop, args, None);
        tokio::pin!(client);
        tokio::select! {
            result = &mut client => result,
            result = signal => { result?; client.await }
        }
    })
}
