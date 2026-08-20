<!DOCTYPE html>
<html>
<head>
<title></title>
<meta http-equiv="Content-Type" content="text/html; charset=utf-8">
<meta http-equiv="Pragma" content="no-cache">
<meta http-equiv="Expires" content="-1">

<link rel="shortcut icon" href="images/favicon.ico">
<link rel="icon" href="images/favicon.png">
<link rel="stylesheet" type="text/css" href="/bootstrap/css/bootstrap.min.css">
<link rel="stylesheet" type="text/css" href="/bootstrap/css/main.css">
<link rel="stylesheet" type="text/css" href="/bootstrap/css/engage.itoggle.css">

<script type="text/javascript" src="/jquery.js"></script>
<script type="text/javascript" src="/bootstrap/js/bootstrap.min.js"></script>
<script type="text/javascript" src="/bootstrap/js/engage.itoggle.min.js"></script>
<script type="text/javascript" src="/state.js"></script>
<script type="text/javascript" src="/general.js"></script>
<script type="text/javascript" src="/itoggle.js"></script>
<script type="text/javascript" src="/wireless.js"></script>
<script type="text/javascript" src="formcontrol.js"></script>
<script>
var $j = jQuery.noConflict();

$j(document).ready(function() {
	init_itoggle('wl_radio_x', wl_wps_change);
	init_itoggle('wl_closed', wl_wps_change);
	init_itoggle('wl_WPS', wl_wps_change);
	wps_status_poll();
	setInterval(wps_status_poll, 10000);
});

</script>
<script>

var had_wrong_wep_key = false;

<% wl_bssid_5g(); %>

function initial(){
	flash_button();
	loadXML();

	if(parent.document.wl_form.wl_ssid.value == ""){
		document.form.wl_ssid.value = decodeURIComponent(document.form.wl_ssid2.value);
		document.form.wl_wpa_psk.value = decodeURIComponent(document.form.wl_wpa_psk_org.value);
		document.form.wl_key1.value = decodeURIComponent(document.form.wl_key1_org.value);
		document.form.wl_key2.value = decodeURIComponent(document.form.wl_key2_org.value);
		document.form.wl_key3.value = decodeURIComponent(document.form.wl_key3_org.value);
		document.form.wl_key4.value = decodeURIComponent(document.form.wl_key4_org.value);
	}
	else{
		document.form.wl_ssid.value = parent.document.wl_form.wl_ssid.value;
		document.form.wl_ssid2.value = parent.document.wl_form.wl_ssid2.value;
		document.form.wl_key_type.value = parent.document.wl_form.wl_key_type.value;
		document.form.wl_auth_mode.value = parent.document.wl_form.wl_auth_mode.value;
		document.form.wl_wpa_mode.value = parent.document.wl_form.wl_wpa_mode.value;
		document.form.wl_wep_x.value = parent.document.wl_form.wl_wep_x.value;
		document.form.wl_key.value = parent.document.wl_form.wl_key.value;
		document.form.wl_key1.value = parent.document.wl_form.wl_key1.value;
		document.form.wl_key2.value = parent.document.wl_form.wl_key2.value;
		document.form.wl_key3.value = parent.document.wl_form.wl_key3.value;
		document.form.wl_key4.value = parent.document.wl_form.wl_key4.value;
		document.form.wl_crypto.value = parent.document.wl_form.wl_crypto.value;
		document.form.wl_wpa_psk.value = parent.document.wl_form.wl_wpa_psk.value;
	}

	if(document.form.wl_wpa_psk.value.length <= 0)
		document.form.wl_wpa_psk.value = "Please type Password";

	if(document.form.wl_auth_mode.value == "psk"){
		if(document.form.wl_wpa_mode.value == "0")
			document.form.wl_auth_mode[5].selected = true;
		else if(document.form.wl_wpa_mode.value == "1")
			document.form.wl_auth_mode[2].selected = true;
		else if(document.form.wl_wpa_mode.value == "5")
			document.form.wl_auth_mode[4].selected = true;
		else if(document.form.wl_wpa_mode.value == "6")
			document.form.wl_auth_mode[6].selected = true;
		else
			document.form.wl_auth_mode[3].selected = true;
	}

	wl_auth_mode_change(1);

	if(sw_mode == "3"){
		stopFlag = 1;
	}
	show_middle_status_router();
	show_LAN_info();
	domore_create();
}

function show_middle_status_router(){
	var auth_mode = document.form.wl_auth_mode_orig.value;
	var wpa_mode = document.form.wl_wpa_mode_orig.value;
	var wep_x = parseInt(document.form.wl_wep_x_orig.value);
	var security_mode;

	if(auth_mode == "open")
		security_mode = "Open System";
	else if(auth_mode == "shared")
		security_mode = "Shared Key";
	else if(auth_mode == "psk"){
		if(wpa_mode == "1")
			security_mode = "WPA-Personal";
		else if(wpa_mode == "2")
			security_mode = "WPA2-Personal";
		else if(wpa_mode == "5")
			security_mode = "WPA3-Personal";
		else if(wpa_mode == "0")
			security_mode = "WPA-Auto-Personal";
		else if(wpa_mode == "6")
			security_mode = "WPA2-WPA3-Mixed";
	}
	else if(auth_mode == "wpa"){
		if(wpa_mode == "3")
			security_mode = "WPA-Enterprise";
		else if(wpa_mode == "4")
			security_mode = "WPA-Auto-Enterprise";
	}
	else if(auth_mode == "wpa2")
		security_mode = "WPA2-Enterprise";
	else if(auth_mode == "radius")
		security_mode = "Radius with 802.1x";

	//parent.$("wl_securitylevel_span").innerHTML = security_mode;

	if(auth_mode == "open" && wep_x == 0){
		parent.$j("#wl_securitylevel_span").removeClass("badge badge-success");
		parent.$j("#wl_securitylevel_span").addClass("badge badge-important");
		parent.$j("#wl_securitylevel_span").html('<i class="icon-exclamation-sign icon-white"></i>');
	}else{
		parent.$j("#wl_securitylevel_span").removeClass("badge badge-important");
		parent.$j("#wl_securitylevel_span").addClass("badge badge-success");
		parent.$j("#wl_securitylevel_span").html('<i class="icon-lock icon-white"></i>');
	}
}

function domore_create(){
	if(get_ap_mode()){
		$("Router_domore").remove(6);
		$("Router_domore").remove(5);
		$("Router_domore").options[4].value="../Advanced_APLAN_Content.asp";
	}
}

var wpsFailUntil = 0;	// 触发失败后的显示窗口, 期间轮询不覆盖

function wps_pbc(){
	var $button = $j('#btn_connect');
	if($button.hasClass('disabled') || $button.prop('disabled')) return;	// 配对中禁止重复触发
	$button.button('loading');	// spin (teal) via disabled state
	$j.getJSON('/wps_action.asp',function(response){
		var idTimeOut;
		if(response.status == 0) {
			$j('#wps_status_txt').text('配对中…');
			// trigger accepted: pairing feedback up to 30s (practical WPS window),
			// then success (teal) for 2s and reset
			idTimeOut = setTimeout(function(){
				clearTimeout(idTimeOut);
				$button.removeClass('btn-info').addClass('btn-success');
				$button.button('reset');
				$button.addClass('wps-done');
				var idTimeOut2 = setTimeout(function(){
					clearTimeout(idTimeOut2);
					$button.removeClass('wps-done')
					       .removeClass('btn-success')
					       .removeClass('btn-info')
					       .addClass('btn-success');
				}, 2000);
			}, 30000);
		} else {
			// trigger failed: error (amber), 失败窗口内轮询不查询/不覆盖
			wpsFailUntil = Date.now() + 4000;
			$j('#wps_status_txt').text('配对失败');
			$button.removeClass('btn-success').addClass('btn-info');
			idTimeOut = setTimeout(function(){
				clearTimeout(idTimeOut);
				$button.button('reset');
				$button.removeClass('btn-success')
				       .removeClass('btn-info')
				       .addClass('btn-success');
			}, 2000);
		}
	})
}

function wps_status_poll(){
	$j.getJSON('/wps_status.asp',function(res){
		var el = $j('#wps_status_txt');
		if(!el.length) return;
		var btn = $j('#btn_connect');
		var s = res.status;
		if(Date.now() < wpsFailUntil) return;	// 触发失败窗口: 保持琥珀失败态
		if(s >= 3){
			el.text('配对中…');
			if(!btn.hasClass('disabled')) btn.button('loading');
		} else {
			if(s == 2) el.text('配对失败');
			else if(s == 34) el.text('已完成');
			else el.text('空闲');
			if(btn.hasClass('disabled')) btn.button('reset');
		}
	});
}

function wl_wps_change(){
	var mode = document.form.wl_auth_mode.value;
	var opts = document.form.wl_auth_mode.options;
	var wl_close = document.form.wl_closed.value;
	var wl_radio = document.form.wl_radio_x.value;

	if( opts[opts.selectedIndex].text == "WPA3-Personal" || opts[opts.selectedIndex].text == "WPA2-WPA3-Mixed") {
		// WPA3 is not compatible with WPS: force off and hide the setting
		document.form.wl_WPS.value = "0";
		$("wl_WPS").style.display = "none";
		$("wps_button").style.display = "none";
	} else if( wl_radio == 1 && (mode == "open" || mode == "psk") && wl_close == 0) {
		$("wl_WPS").style.display = "";
		$("wps_button").style.display = (document.form.wl_WPS.value == 0) ? "none" : "";
	} else {
		$j("label.itoggle")[2].click();
		$("wl_WPS").style.display = "none";
		$("wps_button").style.display = "none";
	}
}

function wl_auth_mode_change(isload){
	var mode = document.form.wl_auth_mode.value;
	var opts = document.form.wl_auth_mode.options;
	var new_array;
	var cur_pmf;
	var cur_crypto;
	var cur_key_index, cur_key_obj;

	if(mode == "open" || mode == "shared"){
		$("all_related_wep").style.display = "";
		$("all_wep_key").style.display = "";
		$("asus_wep_key").style.display = "";
		change_wep_type(mode);
	}
	else{
		$("all_related_wep").style.display = "none";
		$("all_wep_key").style.display = "none";
		$("asus_wep_key").style.display = "none";
	}

	if(mode == "wpa" || mode == "wpa2" || mode == "psk")
		$("wl_crypto").style.display = "";
	else
		$("wl_crypto").style.display = "none";

	if(mode == "psk")
		$("wl_wpa_psk").style.display = "";
	else
		$("wl_wpa_psk").style.display = "none";

	for(var i = 0; i < document.form.wl_pmf.length; ++i)
		if(document.form.wl_pmf[i].selected){
			cur_pmf = document.form.wl_pmf[i].value;
			break;
		}

	free_options(document.form.wl_pmf);
	$("wl_pmf").style.display = "";
	if(opts[opts.selectedIndex].text == "WPA2-Personal" || opts[opts.selectedIndex].text == "WPA2-Enterprise (Radius)") {
		new_array = new Array("<#PMF_Disabled#>","<#PMF_Capable#>","<#PMF_Mandatory#>");
	} else if (opts[opts.selectedIndex].text == "WPA3-Personal" || opts[opts.selectedIndex].text == "Enhanced Open") {
		new_array = new Array("<#PMF_Mandatory#>");
	} else if (opts[opts.selectedIndex].text == "WPA2-WPA3-Mixed") {
		new_array = new Array("<#PMF_Capable#>");
	} else {
		$("wl_pmf").style.display = "none";
		new_array = new Array("<#PMF_Disabled#>");
	}

	for(var i in new_array){
		var tmp;
		if (new_array[i] == "<#PMF_Disabled#>")
			tmp = 0;
		else if (new_array[i] == "<#PMF_Capable#>")
			tmp = 1;
		else
			tmp = 2;
		document.form.wl_pmf[i] = new Option(new_array[i], tmp);
		document.form.wl_pmf[i].value = tmp;
		if(tmp == cur_pmf)
			document.form.wl_pmf[i].selected = true;
	}

	for(var i = 0; i < document.form.wl_crypto.length; ++i)
		if(document.form.wl_crypto[i].selected){
			cur_crypto = document.form.wl_crypto[i].value;
			break;
		}

	if(mode == "psk"){
		if(opts[opts.selectedIndex].text == "WPA-Personal")
			new_array = new Array("TKIP");
		else if(opts[opts.selectedIndex].text == "WPA2-Personal" || opts[opts.selectedIndex].text == "WPA3-Personal" || opts[opts.selectedIndex].text == "WPA2-WPA3-Mixed")
			new_array = new Array("AES");
		else
			new_array = new Array("AES", "TKIP+AES");

		free_options(document.form.wl_crypto);
		for(var i in new_array){
			document.form.wl_crypto[i] = new Option(new_array[i], new_array[i].toLowerCase());
			document.form.wl_crypto[i].value = new_array[i].toLowerCase();
			if(new_array[i].toLowerCase() == cur_crypto)
				document.form.wl_crypto[i].selected = true;
		}
	}
	else if(mode == "wpa"){
		if(opts[opts.selectedIndex].text == "WPA-Enterprise (Radius)")
			new_array = new Array("TKIP");
		else
			new_array = new Array("AES", "TKIP+AES");
		
		free_options(document.form.wl_crypto);
		for(var i in new_array){
			document.form.wl_crypto[i] = new Option(new_array[i], new_array[i].toLowerCase());
			document.form.wl_crypto[i].value = new_array[i].toLowerCase();
			if(new_array[i].toLowerCase() == cur_crypto)
				document.form.wl_crypto[i].selected = true;
		}
	}
	else if(mode == "wpa2"){
		new_array = new Array("AES");
		
		free_options(document.form.wl_crypto);
		for(var i in new_array){
			document.form.wl_crypto[i] = new Option(new_array[i], new_array[i].toLowerCase());
			document.form.wl_crypto[i].value = new_array[i].toLowerCase();
			if(new_array[i].toLowerCase() == cur_crypto)
				document.form.wl_crypto[i].selected = true;
		}
	}
	
	for(var i = 0; i < document.form.wl_key.length; ++i)
		if(document.form.wl_key[i].selected){
			cur_key_index = document.form.wl_key[i].value;
			break;
		}
	
	if(mode == "psk" || mode == "wpa" || mode == "wpa2")
		new_array = new Array("2", "3");
	else{
		new_array = new Array("1", "2", "3", "4");
		
		if(!isload)
			cur_key_index = "1";
	}

	free_options(document.form.wl_key);
	for(var i in new_array){
		document.form.wl_key[i] = new Option(new_array[i], new_array[i]);
		document.form.wl_key[i].value = new_array[i];
		if(new_array[i] == cur_key_index)
			document.form.wl_key[i].selected = true;
	}

	wl_wps_change();
	wl_wep_change();
}

function change_wep_type(mode){
	var cur_wep = document.form.wl_wep_x.value;
	var wep_type_array;
	var value_array;

	free_options(document.form.wl_wep_x);

	if(mode == "shared"){
		wep_type_array = new Array("WEP-64bits", "WEP-128bits");
		value_array = new Array("1", "2");
	}
	else{
		wep_type_array = new Array("None", "WEP-64bits", "WEP-128bits");
		value_array = new Array("0", "1", "2");
	}

	add_options_x2(document.form.wl_wep_x, wep_type_array, value_array, cur_wep);

	if(mode == "open"){
		if(document.form.wl_wep_x.value == 0){
			document.form.wl_wep_x.selectedIndex = 0;
		}
	}

	if(mode == "psk" || mode == "wpa" || mode == "wpa2")
		document.form.wl_wep_x.value = "0";

	change_wlweptype(document.form.wl_wep_x);
}

function change_wlweptype(wep_type_obj){
	var mode = document.form.wl_auth_mode.value;
	var gmode = document.form.wl_gmode.value;

	if(wep_type_obj.value == "0"){
		$("all_wep_key").style.display = "none";
		$("asus_wep_key").style.display = "none";
	}
	else{
		if((gmode == "1" || gmode == "3") && document.form.wl_wep_x.value != 0){
			nmode_limitation2();
		}
		$("all_wep_key").style.display = "";
		$("asus_wep_key").style.display = "";
	}

	wl_wep_change();
}

function wl_wep_change(){
	var mode = document.form.wl_auth_mode.value;
	var wep = document.form.wl_wep_x.value;

	if(mode == "psk" || mode == "wpa" || mode == "wpa2"){
		if(mode == "psk"){
			$("wl_crypto").style.display = "";
			$("wl_wpa_psk").style.display = "";
		}
		
		//blocking("all_related_wep", 0);
		$("all_related_wep").style.display = "none";
		$("all_wep_key").style.display = "none";
		$("asus_wep_key").style.display = "none";
	}
	else{
		$("wl_crypto").style.display = "none";
		$("wl_wpa_psk").style.display = "none";
		
		if(wep == "0" || mode == "radius"){
			$("all_wep_key").style.display = "none";
			$("asus_wep_key").style.display = "none";
		}
		else{
			$("all_wep_key").style.display = "";
			$("asus_wep_key").style.display = "";
			show_key();
		}
	}
	change_key_des();
}

function change_key_des(){
	var objs = getElementsByName_iefix("span", "key_des");
	var wep_type = document.form.wl_wep_x.value;
	var str = "";

	if(wep_type == "1")
		str = " (<#WLANConfig11b_WEPKey_itemtype1#>)";
	else if(wep_type == "2")
		str = " (<#WLANConfig11b_WEPKey_itemtype2#>)";

	str += ":";

	for(var i = 0; i < objs.length; ++i)
		showtext(objs[i], str);
}

function change_auth_mode(auth_mode_obj){
	wl_auth_mode_change(0);
	if(auth_mode_obj.value == "psk" || auth_mode_obj.value == "wpa"){
		var opts = document.form.wl_auth_mode.options;

		if(opts[opts.selectedIndex].text == "WPA-Personal")
			document.form.wl_wpa_mode.value = "1";
		else if(opts[opts.selectedIndex].text == "WPA2-Personal")
			document.form.wl_wpa_mode.value="2";
		else if(opts[opts.selectedIndex].text == "WPA3-Personal")
			document.form.wl_wpa_mode.value="5";
		else if(opts[opts.selectedIndex].text == "WPA-Auto-Personal")
			document.form.wl_wpa_mode.value="0";
		else if(opts[opts.selectedIndex].text == "WPA2-WPA3-Mixed")
			document.form.wl_wpa_mode.value="6";
		else if(opts[opts.selectedIndex].text == "WPA-Enterprise (Radius)")
			document.form.wl_wpa_mode.value="3";
		else if(opts[opts.selectedIndex].text == "WPA-Auto-Enterprise (Radius)")
			document.form.wl_wpa_mode.value = "4";

		if(auth_mode_obj.value == "psk"){
			document.form.wl_wpa_psk.focus();
			document.form.wl_wpa_psk.select();
		}

	}
	else if(auth_mode_obj.value == "shared"){
		show_key();
	}
	else{
		document.form.wl_wep_x.selectedIndex = 0;
		show_key();
		wl_wep_change();
	}
	nmode_limitation2();
}

function show_key(){
	var wep_type = document.form.wl_wep_x.value;
	var keyindex = document.form.wl_key.value;
	var cur_key_obj = eval("document.form.wl_key"+keyindex);
	var cur_key_length = cur_key_obj.value.length;

	if(wep_type == 1){
		if(cur_key_length == 5 || cur_key_length == 10)
			document.form.wl_asuskey1.value = cur_key_obj.value;
		else if(parent.document.wl_form.wl_asuskey1.value != "")
			document.form.wl_asuskey1.value = parent.document.wl_form.wl_asuskey1.value;
		else
			document.form.wl_asuskey1.value = "0000000000";
	}
	else if(wep_type == 2){
		if(cur_key_length == 13 || cur_key_length == 26)
			document.form.wl_asuskey1.value = cur_key_obj.value;
		else if(parent.document.wl_form.wl_asuskey1.value != "")
			document.form.wl_asuskey1.value = parent.document.wl_form.wl_asuskey1.value;
		else
			document.form.wl_asuskey1.value = "00000000000000000000000000";
	}
	else
		document.form.wl_asuskey1.value = "";

	document.form.wl_asuskey1.focus();
	document.form.wl_asuskey1.select();
}

function show_LAN_info(){
	var lan_ipaddr_t = '<% nvram_get_x("LANHostConfig", "lan_ipaddr_t"); %>';
	if(lan_ipaddr_t != '')
		showtext($("LANIP"), '<% nvram_get_x("LANHostConfig", "lan_ipaddr_t"); %>');
	else
		showtext($("LANIP"), '<% nvram_get_x("LANHostConfig", "lan_ipaddr"); %>');
	showtext($("MAC"), get_bssid_ra0());
}

function show_wepkey_help(){
}

var secs;
var timerID = null;
var timerRunning = false;
var timeout = 1000;
var delay = 500;
var stopFlag=0;

function resetTimer()
{
	if (stopFlag==1){
		stopFlag=0;
		InitializeTimer();
	}
}

function InitializeTimer()
{
	if(document.form.wl_auth_mode.value == "shared"
		|| document.form.wl_auth_mode.value == "wpa"
		|| document.form.wl_auth_mode.value == "wpa2"
		|| document.form.wl_auth_mode.value == "radius")
		return;

	msecs = timeout;
	StopTheClock();
	StartTheTimer();
}

function StopTheClock()
{
	if(timerRunning)
		clearTimeout(timerID);
	timerRunning = false;
}

function StartTheTimer(){
	if(msecs == 0){
		StopTheClock();
		
		if(stopFlag == 1)
			return;
		
		msecs = timeout;
		StartTheTimer();
	}
	else{
		msecs = msecs-500;
		timerRunning = true;
		timerID = setTimeout("StartTheTimer();", delay);
	}
}

function loadXML()
{
	InitializeTimer();
}

function submitForm(){
	var auth_mode = document.form.wl_auth_mode.value;

	if(document.form.wl_wpa_psk.value == "Please type Password")
		document.form.wl_wpa_psk.value = "";

	if(!validate_string_ssid(document.form.wl_ssid))
		return false;

	if(auth_mode == "psk"){
		if(!validate_psk(document.form.wl_wpa_psk))
			return false;
	}
	else{
		if(!validate_wlkey(document.form.wl_asuskey1))
			return false;
	}

	stopFlag = 1;
	document.form.current_page.value = "/";
	document.form.next_page.value = "";
	document.form.action_mode.value = " Apply ";

	var wep11 = eval('document.form.wl_key'+document.form.wl_key.value);
	wep11.value = document.form.wl_asuskey1.value;

	if(auth_mode == "wpa" || auth_mode == "wpa2" || auth_mode == "radius"){
		document.form.target = "";
		document.form.next_page.value = "/Advanced_WSecurity_Content.asp";
	}

	parent.showLoading();

	document.form.submit();

	return true;
}

function nmode_limitation2(){
	var gmode = document.form.wl_gmode.value;
	if(gmode == "1" || gmode == "3"){
		if(document.form.wl_auth_mode.selectedIndex == 0 && (document.form.wl_wep_x.selectedIndex == "1" || document.form.wl_wep_x.selectedIndex == "2")){
			alert("<#WLANConfig11n_nmode_limition_hint#>");
			document.form.wl_auth_mode.selectedIndex = 0;
			document.form.wl_wep_x.selectedIndex = 0;
		}
		else if(document.form.wl_auth_mode.selectedIndex == 1){
			alert("<#WLANConfig11n_nmode_limition_hint#>");
			document.form.wl_auth_mode.selectedIndex = 3;
			document.form.wl_wpa_mode.value = 2;
		}
		else if(document.form.wl_auth_mode.selectedIndex == 2){
			alert("<#WLANConfig11n_nmode_limition_hint#>");
			document.form.wl_auth_mode.selectedIndex = 3;
			document.form.wl_wpa_mode.value = 2;
		}
		else if(document.form.wl_auth_mode.selectedIndex == 5){
			alert("<#WLANConfig11n_nmode_limition_hint#>");
			document.form.wl_auth_mode.selectedIndex = 6;
		}
		wl_auth_mode_change(1);
	}
	document.form.wl_wpa_psk.focus();
	document.form.wl_wpa_psk.select();
}

window.onunload  = function(){ 
	var auth_mode = document.form.wl_auth_mode.value;

	if(document.form.wl_wpa_psk.value == "Please type Password")
		document.form.wl_wpa_psk.value = "";

	validate_string_ssid(document.form.wl_ssid) 

	if(auth_mode == "psk")
		validate_psk(document.form.wl_wpa_psk)

	var keyindex = document.form.wl_key.value;
	var cur_key_obj = eval("parent.document.wl_form.wl_key"+keyindex);

	cur_key_obj.value = document.form.wl_asuskey1.value;
	parent.document.wl_form.wl_ssid.value = document.form.wl_ssid.value;
	parent.document.wl_form.wl_wpa_mode.value = document.form.wl_wpa_mode.value;
	parent.document.wl_form.wl_ssid2.value = document.form.wl_ssid2.value;
	parent.document.wl_form.wl_auth_mode.value = document.form.wl_auth_mode.value;
	parent.document.wl_form.wl_key_type.value = document.form.wl_key_type.value;
	parent.document.wl_form.wl_key.value = document.form.wl_key.value;
	parent.document.wl_form.wl_key1.value = document.form.wl_key1.value;
	parent.document.wl_form.wl_key2.value = document.form.wl_key2.value;
	parent.document.wl_form.wl_key3.value = document.form.wl_key3.value;
	parent.document.wl_form.wl_key4.value = document.form.wl_key4.value;
	parent.document.wl_form.wl_wep_x.value = document.form.wl_wep_x.value;
	parent.document.wl_form.wl_crypto.value = document.form.wl_crypto.value;
	parent.document.wl_form.wl_wpa_psk.value = document.form.wl_wpa_psk.value;
	parent.document.wl_form.wl_asuskey1.value = document.form.wl_asuskey1.value;
}
</script>

<style>
/* ===== WPS circular icon button (one SVG mask + CSS colors) ===== */
:root {
    --wps-mask: url("data:image/svg+xml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAxMDAgMTAwIj48ZyBmaWxsPSIjMDAwIj48cGF0aCBkPSJNIDUyLjUgMTcuMiBDIDQ1LjIgMTcuMiAzNi44IDIwLjggMzAuNSAyNy4xIEMgMjEuMiAzNi40IDE4LjUgNDkuOCAyMi44IDYxLjUgQyAyMy44IDY0LjIgMjUuNSA2Ny44IDI4LjIgNzEuMiBDIDI5LjUgNzIuOCAzMC44IDcyLjIgMjkuOCA3MC4xIEMgMjYuMiA2Mi44IDI1LjggNTUuMiAyOC4xIDQ3LjggQyAzMS41IDM2LjggNDEuMiAyOS41IDUyLjggMjkuNSBDIDU0LjggMjkuNSA1Ni41IDI5LjggNTYuNSAyNy4yIEMgNTYuNSAyMy41IDU1LjIgMTcuMiA1Mi41IDE3LjIgWiIvPjxwYXRoIGQ9Ik0gNDQuNSAxMS4yIEMgNDQuNSAxMC4yIDQ2LjIgMTAuMiA0Ny41IDExLjUgTCA2MC41IDI0LjUgQyA2MS44IDI1LjggNjEuOCAyNy4yIDYwLjUgMjguNSBMIDQ3LjUgNDEuNSBDIDQ2LjIgNDIuOCA0NC41IDQxLjggNDQuNSA0MC44IFoiLz48cGF0aCBkPSJNIDQ3LjUgODIuOCBDIDU0LjggODIuOCA2My4yIDc5LjIgNjkuNSA3Mi45IEMgNzguOCA2My42IDgxLjUgNTAuMiA3Ny4yIDM4LjUgQyA3Ni4yIDM1LjggNzQuNSAzMi4yIDcxLjggMjguOCBDIDcwLjUgMjcuMiA2OS4yIDI3LjggNzAuMiAyOS45IEMgNzMuOCAzNy4yIDc0LjIgNDQuOCA3MS45IDUyLjIgQyA2OC41IDYzLjIgNTguOCA3MC41IDQ3LjIgNzAuNSBDIDQ1LjIgNzAuNSA0My41IDcwLjIgNDMuNSA3Mi44IEMgNDMuNSA3Ni41IDQ0LjggODIuOCA0Ny41IDgyLjggWiIvPjxwYXRoIGQ9Ik0gNTUuNSA4OC44IEMgNTUuNSA4OS44IDUzLjggODkuOCA1Mi41IDg4LjUgTCAzOS41IDc1LjUgQyAzOC4yIDc0LjIgMzguMiA3Mi44IDM5LjUgNzEuNSBMIDUyLjUgNTguNSBDIDUzLjggNTcuMiA1NS41IDU4LjIgNTUuNSA1OS4yIFoiLz48L2c+PC9zdmc+");
}
    .table th{vertical-align: middle;}
    .table input, .table select{margin-bottom: 0px;}
</style>

</head>

<body class="body_iframe" onload="initial();">
<iframe name="hidden_frame" style="position: absolute;" id="hidden_frame" width="0" height="0" frameborder="0"></iframe>
<form method="post" name="form" id="form" action="/start_apply.htm">
<input type="hidden" name="current_page" value="">
<input type="hidden" name="next_page" value="">
<input type="hidden" name="sid_list" value="WLANConfig11a;">
<input type="hidden" name="group_id" value="">
<input type="hidden" name="action_mode" value="">
<input type="hidden" name="action_script" value="">

<input type="hidden" name="wl_wpa_mode" value="<% nvram_get_x("", "wl_wpa_mode"); %>">
<input type="hidden" name="wl_key1" value="">
<input type="hidden" name="wl_key2" value="">
<input type="hidden" name="wl_key3" value="">
<input type="hidden" name="wl_key4" value="">
<input type="hidden" name="wl_ssid2" value="<% nvram_char_to_ascii("", "wl_ssid"); %>">
<input type="hidden" name="wl_wpa_psk_org" value="<% nvram_char_to_ascii("", "wl_wpa_psk"); %>">
<input type="hidden" name="wl_auth_mode_orig" value="<% nvram_get_x("","wl_auth_mode"); %>">
<input type="hidden" name="wl_wpa_mode_orig" value="<% nvram_get_x("", "wl_wpa_mode"); %>">
<input type="hidden" name="wl_wep_x_orig" value="<% nvram_get_x("", "wl_wep_x"); %>">
<input type="hidden" name="wl_key_type" value="<% nvram_get_x("","wl_key_type"); %>">
<input type="hidden" name="wl_key1_org" value="<% nvram_char_to_ascii("", "wl_key1"); %>">
<input type="hidden" name="wl_key2_org" value="<% nvram_char_to_ascii("", "wl_key2"); %>">
<input type="hidden" name="wl_key3_org" value="<% nvram_char_to_ascii("", "wl_key3"); %>">
<input type="hidden" name="wl_key4_org" value="<% nvram_char_to_ascii("", "wl_key4"); %>">
<input type="hidden" name="wl_gmode" value="<% nvram_get_x("","wl_gmode"); %>">

<ul class="nav nav-tabs">
    <li><a href="router2g.asp">2.4GHz</a></li>
    <li class="active"><a href="javascript:;">5GHz</a></li>
</ul>

<table class="table">
  <tr>
      <th style="border-top: 0 none; padding-top: 0px;" width="50%"><#WLANConfig11b_x_RadioEnable_itemname#></th>
      <td style="border-top: 0 none; padding-top: 0px;">
          <div class="main_itoggle">
              <div id="wl_radio_x_on_of">
                  <input type="checkbox" id="wl_radio_x_fake" <% nvram_match_x("", "wl_radio_x", "1", "value=1 checked"); %><% nvram_match_x("", "wl_radio_x", "0", "value=0"); %>>
              </div>
              <div style="position: absolute; margin-left: -10000px;">
                  <input type="radio" name="wl_radio_x" id="wl_radio_x_1" value="1" <% nvram_match_x("", "wl_radio_x", "1", "checked"); %>>On
                  <input type="radio" name="wl_radio_x" id="wl_radio_x_0" value="0" <% nvram_match_x("", "wl_radio_x", "0", "checked"); %>>Off
              </div>
          </div>
      </td>
  </tr>
  <tr>
    <th><#Wireless_name#> (SSID)</th>
    <td>
      <input id="sta_ssid" type="text" name="wl_ssid" value="<% nvram_get_x("", "wl_ssid"); %>" maxlength="32" size="22" class="input"/>
    </td>
  </tr>
  <tr>
    <th width="110"><#WLANConfig11b_x_BlockBCSSID_itemname#></th>
    <td>
        <div class="main_itoggle">
            <div id="wl_closed_on_of">
                <input type="checkbox" id="wl_closed_fake" <% nvram_match_x("", "wl_closed", "1", "value=1 checked"); %><% nvram_match_x("", "wl_closed", "0", "value=0"); %>>
            </div>
        </div>
        <div style="position: absolute; margin-left: -10000px;">
            <input type="radio" name="wl_closed" id="wl_closed_1" value="1" <% nvram_match_x("", "wl_closed", "1", "checked"); %>/><#checkbox_Yes#>
            <input type="radio" name="wl_closed" id="wl_closed_0" value="0" <% nvram_match_x("", "wl_closed", "0", "checked"); %>/><#checkbox_No#>
        </div>
    </td>
    </tr>
   <tr id='wl_WPS'>
      <th width="110"><#WLANConfig11b_x_WPS_itemname#></th>
      <td>
        <div class="main_itoggle">
            <div id="wl_WPS_on_of">
                <input type="checkbox" id="wl_WPS_fake" <% nvram_match_x("", "wl_WPS", "7", "value=7 checked"); %><% nvram_match_x("", "wl_WPS", "0", "value=0"); %>>
            </div>
        </div>
        <div style="position: absolute; margin-left: -10000px;">
            <input type="radio" name="wl_WPS" id="wl_WPS_1" value="7" <% nvram_match_x("", "wl_WPS", "7", "checked"); %>/><#checkbox_Yes#>
            <input type="radio" name="wl_WPS" id="wl_WPS_0" value="0" <% nvram_match_x("", "wl_WPS", "0", "checked"); %>/><#checkbox_No#>
        </div>
      </td>
  </tr>
    <tr>
    <th width="110"><#WLANConfig11b_AuthenticationMethod_itemname#></th>
    <td>
    <select name="wl_auth_mode" class="input" onchange="change_auth_mode(this);">
		<option value="open" <% nvram_match_x("","wl_auth_mode", "open","selected"); %>>Open System</option>
		<option value="shared" <% nvram_match_x("","wl_auth_mode", "shared","selected"); %>>Shared Key</option>
		<option value="psk" <% nvram_double_match_x("", "wl_auth_mode", "psk", "", "wl_wpa_mode", "1", "selected"); %>>WPA-Personal</option>
		<option value="psk" <% nvram_double_match_x("", "wl_auth_mode", "psk", "", "wl_wpa_mode", "2", "selected"); %>>WPA2-Personal</option>
		<option value="psk" <% nvram_double_match_x("", "wl_auth_mode", "psk", "", "wl_wpa_mode", "5", "selected"); %>>WPA3-Personal</option>
		<option value="psk" <% nvram_double_match_x("", "wl_auth_mode", "psk", "", "wl_wpa_mode", "0", "selected"); %>>WPA-Auto-Personal</option>
		<option value="psk" <% nvram_double_match_x("", "wl_auth_mode", "psk", "", "wl_wpa_mode", "6", "selected"); %>>WPA2-WPA3-Mixed</option>
		<option value="wpa" <% nvram_double_match_x("", "wl_auth_mode", "wpa", "", "wl_wpa_mode", "3", "selected"); %>>WPA-Enterprise (Radius)</option>
		<option value="wpa2" <% nvram_match_x("", "wl_auth_mode", "wpa2", "selected"); %>>WPA2-Enterprise (Radius)</option>
		<option value="wpa" <% nvram_double_match_x("", "wl_auth_mode", "wpa", "", "wl_wpa_mode", "4", "selected"); %>>WPA-Auto-Enterprise (Radius)</option>
		<option value="radius" <% nvram_match_x("","wl_auth_mode", "radius","selected"); %>>Radius with 802.1x</option>
	  </select>
    </td>
  </tr>

  <tr id='all_related_wep' style='display:none;'>
	<th width="110"><#WLANConfig11b_WEPType_itemname#></th>
		<td>
		<select name="wl_wep_x" id="wl_wep_x" class="input" onchange="change_wlweptype(this);">
		<option value="0" <% nvram_match_x("", "wl_wep_x", "0", "selected"); %>>None</option>
		<option value="1" <% nvram_match_x("", "wl_wep_x", "1", "selected"); %>>WEP-64bits</option>
		<option value="2" <% nvram_match_x("", "wl_wep_x", "2", "selected"); %>>WEP-128bits</option>
		</select>
	</td>
  </tr>

  <tr id='all_wep_key' style='display:none;'>
    <th width="110"><#WLANConfig11b_WEPDefaultKey_itemname#></th>
    <td>
      <select name="wl_key" class="input" onchange="show_key();">
        <option value="1" <% nvram_match_x("", "wl_key", "1", "selected"); %>>Key1</option>
        <option value="2" <% nvram_match_x("", "wl_key", "2", "selected"); %>>Key2</option>
        <option value="3" <% nvram_match_x("", "wl_key", "3", "selected"); %>>Key3</option>
        <option value="4" <% nvram_match_x("", "wl_key", "4", "selected"); %>>Key4</option>
      </select>
    </td>
  </tr>

  <tr id='asus_wep_key' style='display:none;'>
    <th width="110"><#WLANConfig11b_WEPKey_itemname#></th>
    <td>
      <input type="text" id="sta_asuskey1" name="wl_asuskey1" onfocus="show_wepkey_help();" onKeyUp="return change_wlkey(this, 'WLANConfig11a');" value="" size="22" class="input"/>
    </td>
  </tr>

  <tr id='wl_crypto' style='display:none;'>
	<th width="110"><#WLANConfig11b_WPAType_itemname#></th>
	<td>
		<select name="wl_crypto" class="input" onchange="wl_auth_mode_change(0);">
		<!--option value="tkip" <% nvram_match_x("", "wl_crypto", "tkip", "selected"); %>>TKIP</option-->
		<option value="aes" <% nvram_match_x("", "wl_crypto", "aes", "selected"); %>>AES</option>
		<option value="tkip+aes" <% nvram_match_x("", "wl_crypto", "tkip+aes", "selected"); %>>TKIP+AES</option>
		</select>
	</td>
  </tr>

  <tr id='wl_wpa_psk' style='display:none'>
    <th width="110"><#WPA-PSKKey#></th>
    <td>
        <div class="input-append">
            <input type="password" name="wl_wpa_psk" id="sta_wpa_psk" maxlength="63" size="22" value="" style="width: 175px;">
            <button style="margin-left: -5px;" class="btn" type="button" onclick="passwordShowHide('sta_wpa_psk')"><i class="icon-eye-close"></i></button>
        </div>
    </td>
  </tr>
  <tr id='wl_pmf' style='display:none;'>
	<th width="110"><#WLANConfig11b_PMFType_itemname#></th>
	<td>
		<select name="wl_pmf" class="input" onchange="wl_auth_mode_change(0);">
		<option value="0" <% nvram_match_x("", "wl_pmf", "0", "selected"); %>><#PMF_Disabled#></option>
		<option value="1" <% nvram_match_x("", "wl_pmf", "1", "selected"); %>><#PMF_Capable#></option>
		<option value="2" <% nvram_match_x("", "wl_pmf", "2", "selected"); %>><#PMF_Mandatory#></option>
		</select>
	</td>
  </tr>
  <tr>
    <th>&nbsp;</th>
    <td>
        <input id="bn_apply" type="button" class="btn btn-primary" value="<#CTL_apply#>" onclick="submitForm();" style="width: 219px;">
    </td>
  </tr>
 </table>
 <table class="table">
  <tr id="wps_button">
    <th width="50%"><#WPSControl#></th>
    <td>
      <button type="button" id="btn_connect" class="btn btn-success btn-wps" title="<#WPS_Trigger#>" onclick="wps_pbc()"></button>
      <span id="wps_status_txt" style="margin-left:10px;font-size:12px;color:#8FD4EF;vertical-align:middle"></span>
    </td>
  </tr>
  <tr>
    <th width="50%"><#LAN_IP#></th>
    <td id="LANIP"></td>
  </tr>
  <tr>
    <th><#MAC_Address#></th>
    <td id="MAC"></td>
  </tr>
 <tr>
    <th>&nbsp;</th>
    <td>
        <select id="Router_domore" class="domore" onchange="domore_link(this);">
            <option><#MoreConfig#>...</option>
            <option value="../Advanced_Wireless_Content.asp"><#menu5_1#> - <#menu5_1_1#></option>
            <option value="../Advanced_WGuest_Content.asp"><#menu5_1#> - <#menu5_1_2#></option>
            <option value="../Advanced_WAdvanced_Content.asp"><#menu5_1#> - <#menu5_1_6#></option>
            <option value="../Advanced_LAN_Content.asp"><#menu5_2_1#></option>
            <option value="../Advanced_DHCP_Content.asp"><#menu5_2_2#></option>
            <option value="../Advanced_GWStaticRoute_Content.asp"><#menu5_2_3#></option>
            <option value="../Main_WStatus_Content.asp"><#menu5_9#></option>
            <option value="../Main_LogStatus_Content.asp"><#menu5_7_2#></option>
        </select>
    </td>
  </tr>
</table>
</form>

</body>
</html>
