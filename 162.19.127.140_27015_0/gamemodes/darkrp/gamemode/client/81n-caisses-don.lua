-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/81n-caisses-don.lua











local page, polices

local function cssPolices()
	if polices == nil then
		polices = KAVEN and KAVEN.CaissesWeb and string.match(table.concat(KAVEN.CaissesWeb), "(<style>@font%-face.-</style>)") or ""
	end
	return polices
end

local HTML = [==[
<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
%POLICES%
<style>
:root { --encre: #0F2A33; --profond: #0A1F26; --nuit: #081820; --carte: #12313B; --turq: #22C9BE; --lagon: #7FE8DC;
	--craie: #F4F7F3; --or: #FFD166; --or-f: #B9801A; --alerte: #F06A5A; --titre: 'Titan One', sans-serif; --texte: 'Fredoka', sans-serif; }
* { box-sizing: border-box; }
html, body { margin: 0; width: 100%; height: 100%; overflow: hidden; background: transparent; }
body { font-family: var(--texte); color: var(--craie); user-select: none; -webkit-user-select: none; cursor: default; }
button { font-family: var(--texte); color: inherit; border: 0; background: none; padding: 0; margin: 0; cursor: pointer; }
button:focus, input:focus { outline: none; }
.kd { position: absolute; top: 0; left: 0; right: 0; bottom: 0; border-radius: 20px; padding: 18px 20px 14px;
	background: linear-gradient(180deg, #12313B 0%, #0A1F26 100%); border: 2px solid rgba(34,201,190,.35);
	box-shadow: inset 0 1px 0 rgba(255,255,255,.06); display: flex; flex-direction: column; }
.kd-tete { display: flex; align-items: center; justify-content: space-between; }
.kd-titre { font-family: var(--titre); font-size: 26px; letter-spacing: .5px; }
.kd-titre b { color: var(--or); font-weight: 400; }
.kd-x { width: 34px; height: 34px; border-radius: 10px; background: rgba(255,255,255,.06); font-size: 17px; }
.kd-x:hover { background: rgba(240,106,90,.3); }
.kd-lab { font-size: 12.5px; font-weight: 600; text-transform: uppercase; letter-spacing: 1.6px; color: var(--lagon); opacity: .85; margin: 14px 0 6px; }
input { width: 100%; height: 40px; border-radius: 12px; border: 2px solid rgba(127,232,220,.18); background: rgba(8,24,32,.7);
	color: var(--craie); font-family: var(--texte); font-size: 16px; padding: 0 12px; }
input:focus { border-color: var(--turq); }
.kd-liste { height: 124px; overflow-y: auto; margin-top: 6px; border-radius: 12px; background: rgba(8,24,32,.45); padding: 4px; }
.kd-j { padding: 7px 10px; border-radius: 9px; font-size: 15px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; cursor: pointer; }
.kd-j:hover { background: rgba(34,201,190,.14); }
.kd-j.sel { background: var(--turq); color: var(--encre); font-weight: 600; }
.kd-vide { padding: 10px; font-size: 14px; opacity: .6; }
.kd-caisses { overflow: hidden; }
.kd-c { float: left; margin: 0 6px 6px 0; padding: 7px 11px; border-radius: 11px; border: 2px solid rgba(255,255,255,.1);
	background: rgba(8,24,32,.55); font-family: var(--titre); font-size: 13.5px; letter-spacing: .4px; }
.kd-bas { display: flex; align-items: center; margin-top: 6px; }
.kd-nb { display: flex; align-items: center; background: rgba(8,24,32,.6); border-radius: 12px; padding: 4px; }
.kd-nb button { width: 36px; height: 36px; border-radius: 9px; background: rgba(255,255,255,.07); font-size: 20px; }
.kd-nb button:hover { background: rgba(34,201,190,.2); }
.kd-nb span { width: 44px; text-align: center; font-family: var(--titre); font-size: 22px; color: var(--or); }
.kd-go { flex: 1; margin-left: 12px; height: 46px; border-radius: 13px; padding: 0 12px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis;
	background: linear-gradient(180deg, #FFE29A 0%, #FFD166 45%, #E6A93A 100%); color: #3A2606; font-family: var(--titre); font-size: 15.5px;
	box-shadow: 0 4px 0 var(--or-f); }
.kd-go:active { box-shadow: 0 1px 0 var(--or-f); margin-top: 3px; margin-bottom: -3px; }
.kd-go.off { opacity: .45; cursor: default; }
.kd-msg { min-height: 21px; margin-top: 12px; font-size: 15px; font-weight: 600; }
.kd-msg.ok { color: var(--lagon); }
.kd-msg.ko { color: var(--alerte); }
.kd-histo { flex: 1; overflow-y: auto; font-size: 13.5px; }
.kd-h { padding: 5px 2px; border-bottom: 1px solid rgba(255,255,255,.05); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.kd-h i { font-style: normal; opacity: .5; margin-right: 8px; }
.kd-h b { font-family: var(--titre); font-weight: 400; letter-spacing: .3px; }
.kd-onglets { display: flex; margin-top: 12px; background: rgba(8,24,32,.6); border-radius: 12px; padding: 4px; }
.kd-onglets button { flex: 1; height: 34px; border-radius: 9px; font-family: var(--titre); font-size: 14px; letter-spacing: .5px; opacity: .6; }
.kd-onglets button.sel { background: var(--turq); color: var(--encre); opacity: 1; }
.kd-nb span.large { width: 72px; }
.cache { display: none !important; }
</style>
</head>
<body>
<div class="kd">
	<div class="kd-tete"><div class="kd-titre">Donner des <b id="quoi">clés</b></div><button class="kd-x" onclick="kvn.fermer()">✕</button></div>
	<div id="onglets" class="kd-onglets cache"><button id="o-cles" class="sel" onclick="KD.mode('cles')">Clés</button><button id="o-k" onclick="KD.mode('kristaux')">Kristaux</button></div>
	<div class="kd-lab">Le joueur</div>
	<input id="q" placeholder="Pseudo d'un joueur en ligne, ou SteamID" oninput="KD.liste()">
	<div id="liste" class="kd-liste"></div>
	<div id="bloc-cles"><div class="kd-lab">La caisse</div>
	<div id="caisses" class="kd-caisses"></div></div>
	<div id="bloc-k" class="cache"><div class="kd-lab">Combien de Kristaux</div>
	<div id="presets" class="kd-caisses"></div></div>
	<div class="kd-bas">
		<div class="kd-nb"><button onclick="KD.plus(-1)">−</button><span id="n">1</span><button onclick="KD.plus(1)">+</button></div>
		<button id="go" class="kd-go off" onclick="KD.donner()">Choisis un joueur et une caisse</button>
	</div>
	<div id="msg" class="kd-msg"></div>
	<div class="kd-lab">Derniers dons</div>
	<div id="histo" class="kd-histo"></div>
</div>
<script>
var KD = { j: [], c: [], max: 10, sid: null, nom: null, parSid: false, caisse: null, n: 1, envoi: false, m: 'cles', k: 500, kmax: 0 };
var PRESETS = [100, 250, 500, 1000];
function milliers(n) { return String(n).replace(/(\d)(\d{3})$/, '$1 $2'); }
var RE_SID = /^(STEAM_\d:[01]:\d+|7656119\d{10})$/;
function el(id) { return document.getElementById(id); }
function esc(s) { return String(s == null ? '' : s).replace(/[&<>"']/g, function (m) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[m]; }); }
function caisse(id) { for (var i = 0; i < KD.c.length; i++) if (KD.c[i].id === id) return KD.c[i]; return null; }
KD.ouvrir = function (t, zoom) {
	document.body.style.zoom = zoom;
	KD.j = t.joueurs || []; KD.c = t.caisses || []; KD.max = t.max || 10;
	KD.kmax = (t.kristaux && t.kristaux.max) || 0;
	if (KD.kmax) { el('onglets').className = 'kd-onglets'; KD.k = Math.min(KD.k, KD.kmax); }
	KD.liste(); KD.caisses(); KD.presets(); KD.histo(t.histo || []);
	el('q').focus();
};
KD.liste = function () {
	var q = el('q').value.replace(/^\s+|\s+$/g, ''), h = '', n = 0, ql = q.toLowerCase();
	if (RE_SID.test(q)) {
		KD.sid = q; KD.nom = q; KD.parSid = true;
		el('liste').innerHTML = '<div class="kd-j sel">SteamID : ' + esc(q) + '</div>';
		KD.maj(); return;
	}
	if (KD.parSid) { KD.sid = null; KD.nom = null; KD.parSid = false; }
	for (var i = 0; i < KD.j.length; i++) {
		var p = KD.j[i];
		if (ql && p.nom.toLowerCase().indexOf(ql) < 0) continue;
		n++;
		h += '<div class="kd-j' + (p.sid === KD.sid ? ' sel' : '') + '" onclick="KD.choisir(' + i + ')">' + esc(p.nom) + '</div>';
	}
	el('liste').innerHTML = n ? h : '<div class="kd-vide">Personne en ligne avec ce nom : colle son SteamID.</div>';
	KD.maj();
};
KD.choisir = function (i) { var p = KD.j[i]; KD.sid = p.sid; KD.nom = p.nom; KD.parSid = false; KD.liste(); };
KD.caisses = function () {
	var h = '';
	for (var i = 0; i < KD.c.length; i++) {
		var c = KD.c[i], sel = c.id === KD.caisse, a = c.accent || '#F4F7F3';
		h += '<button class="kd-c" onclick="KD.prendre(\'' + c.id + '\')" style="color:' + a + ';' +
			(sel ? 'border-color:' + a + ';background:rgba(' + (c.amb || '255,255,255') + ',.24)' : '') + '">' + esc(c.nom) + '</button>';
	}
	el('caisses').innerHTML = h;
};
KD.prendre = function (id) { KD.caisse = id; KD.caisses(); KD.maj(); };
KD.mode = function (m) {
	KD.m = m;
	el('o-cles').className = m === 'cles' ? 'sel' : ''; el('o-k').className = m === 'kristaux' ? 'sel' : '';
	el('bloc-cles').className = m === 'cles' ? '' : 'cache'; el('bloc-k').className = m === 'kristaux' ? '' : 'cache';
	el('quoi').textContent = m === 'cles' ? 'clés' : 'Kristaux';
	el('msg').textContent = '';
	KD.maj();
};
KD.presets = function () {
	var h = '';
	for (var i = 0; i < PRESETS.length; i++) {
		if (PRESETS[i] > KD.kmax) continue;
		var sel = PRESETS[i] === KD.k;
		h += '<button class="kd-c" onclick="KD.fixer(' + PRESETS[i] + ')" style="color:#FFD166;' + (sel ? 'border-color:#FFD166;background:rgba(255,209,102,.2)' : '') + '">' + milliers(PRESETS[i]) + '</button>';
	}
	el('presets').innerHTML = h;
};
KD.fixer = function (v) { KD.k = v; KD.presets(); KD.maj(); };
KD.plus = function (d) {
	if (KD.m === 'kristaux') { KD.k = Math.max(50, Math.min(KD.kmax, KD.k + d * 50)); KD.presets(); }
	else KD.n = Math.max(1, Math.min(KD.max, KD.n + d));
	KD.maj();
};
KD.maj = function () {
	var go = el('go');
	if (KD.m === 'kristaux') {
		el('n').textContent = milliers(KD.k); el('n').className = 'large';
		if (KD.sid) { go.className = 'kd-go'; go.textContent = 'Donner ' + milliers(KD.k) + ' Kristaux à ' + KD.nom; }
		else { go.className = 'kd-go off'; go.textContent = 'Choisis un joueur'; }
		return;
	}
	el('n').textContent = KD.n; el('n').className = '';
	var c = caisse(KD.caisse);
	if (KD.sid && c) {
		go.className = 'kd-go';
		go.textContent = 'Donner ' + KD.n + ' clé' + (KD.n > 1 ? 's ' : ' ') + c.nom + ' à ' + KD.nom;
	} else {
		go.className = 'kd-go off';
		go.textContent = 'Choisis un joueur et une caisse';
	}
};
KD.donner = function () {
	var k = KD.m === 'kristaux';
	if (KD.envoi || !KD.sid || (!k && !caisse(KD.caisse))) return;
	KD.envoi = true;
	el('msg').className = 'kd-msg'; el('msg').textContent = 'Envoi…';
	kvn.donner(JSON.stringify(k ? { type: 'kristaux', sid: KD.sid, n: KD.k } : { type: 'cles', sid: KD.sid, caisse: KD.caisse, n: KD.n }));
};
KD.resultat = function (t) {
	KD.envoi = false;
	el('msg').className = 'kd-msg ' + (t.ok ? 'ok' : 'ko'); el('msg').textContent = t.texte || '';
	if (t.histo) KD.histo(t.histo);
	if (t.ok && KD.m === 'cles') { KD.n = 1; KD.maj(); }
};
KD.histo = function (l) {
	var h = '';
	for (var i = 0; i < l.length; i++) {
		var x = l[i];
		h += '<div class="kd-h"><i>' + esc(x.quand) + '</i>' + esc(x.par) + ' → ' + esc(x.a) + ' : ' + milliers(x.n) + ' <b style="color:' + (x.accent || '#F4F7F3') + '">' + esc(x.caisse) + '</b></div>';
	}
	el('histo').innerHTML = h || '<div class="kd-vide">Aucun don pour l\'instant.</div>';
};
document.onkeydown = function (e) { if (e.keyCode === 27) kvn.fermer(); };
</script>
</body>
</html>
]==]

local function fermer()
	if IsValid(page) then page:Remove() end
	page = nil
end

local function ouvrir(t)
	fermer()
	local s = ScrH() / 1080



	local h = vgui.Create("DHTML")
	h:SetSize(math.floor(560 * s), math.floor(640 * s))
	h:Center()
	h:MakePopup()
	h:SetMouseInputEnabled(true)
	h:SetKeyboardInputEnabled(true)
	h:AddFunction("kvn", "fermer", function() timer.Simple(0, fermer) end)
	h:AddFunction("kvn", "donner", function(j)
		net.Start("kvn_caisses_don")
		net.WriteString("donner")
		net.WriteString(tostring(j or ""))
		net.SendToServer()
	end)
	h:SetHTML((string.gsub(HTML, "%%POLICES%%", function() return cssPolices() end)))
	h:QueueJavascript("KD.ouvrir(" .. util.TableToJSON(t) .. "," .. string.format("%.3f", s) .. ")")
	h:RequestFocus()
	h.html = h
	page = h
end

net.Receive("kvn_caisses_don", function()
	local quoi = net.ReadString()
	local t = util.JSONToTable(net.ReadString()) or {}
	if quoi == "ouvrir" then
		ouvrir(t)
	elseif quoi == "resultat" and IsValid(page) and IsValid(page.html) then
		page.html:QueueJavascript("KD.resultat(" .. util.TableToJSON(t) .. ")")
	end
end)

local function pret()
	net.Start("kvn_caisses_don")
	net.WriteString("pret")
	net.SendToServer()
end
hook.Add("InitPostEntity", "kvn_caisses_don", pret)

