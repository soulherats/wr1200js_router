"""Build-time checks for a standalone MT7621 probe (Python 3.11+)."""
import hashlib
import json
from pathlib import Path
import shutil
import struct
import sys
import tomllib

SOURCE_SHA = "bdc27d093bc32f52ddf5bba73147e226b156075d"
LOCK_SHA = "6e38cdc7afb7c6c6e6aa8908a743c32a252cc7eb727c971c2cff11357bb072b3"
TARGET = "mipsel-unknown-linux-musl"


def require(condition, message):
    if not condition:
        raise ValueError(message)


def prepare(src):
    require(json.loads((src / ".cargo_vcs_info.json").read_bytes())["git"]["sha1"] == SOURCE_SHA, "upstream commit drift")
    require(hashlib.sha256((src / "Cargo.lock").read_bytes()).hexdigest() == LOCK_SHA, "published lock mismatch")
    manifest = (src / "Cargo.toml.orig").read_text(encoding="utf-8")
    original = tomllib.loads(manifest)
    require(original["package"]["version"] == "0.5.4", "unexpected source version")
    changes = {
        'crate-type = ["rlib", "cdylib"]': 'crate-type = ["rlib"]',
        'rustls = { version = "0.23.46", optional = true }': 'rustls = { version = "0.23.46", optional = true, default-features = false, features = ["std", "ring", "tls12"] }',
        'tokio-rustls = { version = "0.26.6", optional = true }': 'tokio-rustls = { version = "0.26.6", optional = true, default-features = false, features = ["ring", "tls12"] }',
    }
    for old, new in changes.items():
        require(manifest.count(old) == 1, "pinned manifest anchor missing/ambiguous")
        manifest = manifest.replace(old, new)
    (src / "Cargo.toml").write_text(manifest, encoding="utf-8", newline="\n")
    shutil.copyfile(Path(__file__).with_name("client.rs"), src / "bin" / "client.rs")


def packages(lock):
    return {(p["name"], p["version"], p.get("source"), p.get("checksum"))
            for p in tomllib.loads(lock.read_text(encoding="utf-8"))["package"]}


def dependencies(published, resolved, tree):
    require(hashlib.sha256(published.read_bytes()).hexdigest() == LOCK_SHA, "untrusted reference lock")
    require(packages(resolved) <= packages(published), "dependency version, source or checksum changed")
    lines = tree.read_text(encoding="utf-8").splitlines()
    names = {line.split()[0] for line in lines if line.split()}
    require({"anytls", "ring", "rustls", "tokio-rustls"} <= names, "required client/TLS packages absent")
    require(not any(n.startswith("aws-lc-") or n == "reqwest" for n in names), "unexpected default TLS provider or panel dependencies")


def check_elf(b):
    require(len(b) >= 52 and b[:7] == b"\x7fELF\x01\x01\x01", "not ELF32 little-endian")
    typ, machine, version, entry, phoff, _, flags, eh, phsize, count, *_ = struct.unpack_from("<HHIIIIIHHHHHH", b, 16)
    require((typ, machine, version, eh, phsize) == (2, 8, 1, 52, 32), "not executable MIPS ELF32")
    require(flags & 0xf0000000 == 0x70000000 and flags & 0xf000 == 0x1000 and not flags & 0x20, "requires MIPS32r2 o32")
    require(0 < count < 256 and phoff >= eh and phoff + count * phsize <= len(b), "invalid program headers")
    abi = None
    executable_entry = False
    for i in range(count):
        pt, off, va, _, fsz, msz, perm, _ = struct.unpack_from("<8I", b, phoff + i * phsize)
        require(pt not in (2, 3), "dynamic section or interpreter is forbidden")
        require(off <= len(b) and fsz <= len(b) - off, "segment out of bounds")
        if pt == 1:
            require(fsz <= msz, "invalid load size")
            executable_entry |= bool(perm & 1 and va <= entry < va + fsz)
        if pt == 0x70000003:  # PT_MIPS_ABIFLAGS, Elf_MIPS_ABIFlags_v0
            require(abi is None and fsz >= 24, "missing or duplicate ABI record")
            abi = struct.unpack_from("<H6B", b, off)
    require(executable_entry, "entry not in a file-backed executable segment")
    require(abi == (0, 32, 2, 1, 0, 0, 3), "must positively identify o32 soft-float ABI")
    return {"target": TARGET, "isa": "MIPS32r2", "abi": "o32 soft-float", "static": True,
            "bytes": len(b), "sha256": hashlib.sha256(b).hexdigest()}


if __name__ == "__main__":
    cmd, *args = sys.argv[1:]
    if cmd == "prepare" and len(args) == 1:
        prepare(Path(args[0]))
    elif cmd == "deps" and len(args) == 3:
        dependencies(*map(Path, args))
    elif cmd == "elf" and len(args) == 1:
        print(json.dumps(check_elf(Path(args[0]).read_bytes()), indent=2))
    else:
        sys.exit("usage: guard.py prepare SRC | deps UPSTREAM_LOCK EFFECTIVE_LOCK TREE | elf CLIENT")
