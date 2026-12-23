-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/81-caisses-web-007.lua

KAVEN = KAVEN or {}
KAVEN.CaissesWeb = KAVEN.CaissesWeb or {}
KAVEN.CaissesWeb[7] = [==[
; flex-direction: column; gap: 12px; background: rgba(6,20,26,.46); border: 1px solid rgba(127,232,220,.16); }
.k2-onglets { display: flex; gap: 4px; padding: 4px; border-radius: 14px; background: rgba(5,15,20,.55); }
.k2-onglets button { flex: 1; height: 38px; border-radius: 11px; display: flex; align-items: center; justify-content: center; gap: 7px; font-size: 15px; font-weight: 700; color: rgba(244,247,243,.66); }
.k2-onglets button.on { color: #06302E; background: linear-gradient(180deg, #8FF0E5, #22C9BE); }
.k2-onglets i { font-style: normal; min-width: 22px; height: 20px; padding: 0 6px; border-radius: 7px; display: grid; place-items: center; font-size: 12px; background: rgba(6,48,46,.2); }
.k2-panneau .kristal, .k2-prix .kristal { margin: 0; }
.k2-tetep span { white-space: nowrap; }
.k2-tetep { display: flex; align-items: center; justify-content: space-between; height: 30px; }
.k2-tetep b { font-family: var(--titre); font-weight: 400; font-size: 21px; }
.k2-tetep span { display: flex; align-items: center; gap: 5px; font-size: 14px; font-weight: 700; color: rgba(244,247,243,.72); }
.k2-packs { flex: 1; display: flex; flex-direction: column; gap: 6px; min-height: 0; }
.k2-pack { flex: 1; min-height: 36px; max-height: 50px; padding: 0 14px; border-radius: 13px; display: flex; align-items: center; gap: 8px; font-size: 15px; font-weight: 600; color: rgba(244,247,243,.78); background: rgba(244,247,243,.06); border: 2px solid transparent; transition: background .12s, border-color .12s; }
.k2-pack:hover { background: rgba(244,247,243,.11); }
.k2-pack.on { color: #F4F7F3; background: rgba(34,201,190,.2); border-color: #22C9BE; }
.k2-pack b { min-width: 26px; font-family: var(--titre); font-weight: 400; font-size: 21px; color: #F4F7F3; text-align: left; }
.k2-pack em { font-style: normal; font-size: 12px; font-weight: 700; padding: 3px 8px; border-radius: 7px; color: #3A2600; background: #FFD166; }
.k2-pack em.plus { margin-left: 4px; color: #06302E; background: #7FE8DC; }
.k2-pack u { margin-left: auto; text-decoration: none; display: flex; align-items: center; gap: 6px; font-family: var(--titre); font-size: 19px; color: #F4F7F3; }
.k2-panneau .majeur { margin: 0; }
.k2-panneau .payer { flex: none; width: 100%; height: 70px; border-radius: 18px; flex-direction: column; gap: 5px; margin: 0; }
.k2-panneau .payer b { position: relative; font-family: var(--titre); font-weight: 400; font-size: 23px; line-height: 1; }
.k2-panneau .payer .carte-l { position: relative; display: flex; align-items: center; gap: 5px; font-family: var(--texte); font-size: 14px; font-weight: 700; letter-spacing: 0; color: rgba(58,38,0,.8); }
.maintenir.tient .remplir { transition-duration: .6s; }
.k2-dollars { flex: none; height: 40px; padding: 0 14px; margin-top: 4px; border-radius: 13px; display: flex; align-items: center; gap: 9px; font-size: 14px; font-weight: 600; color: rgba(244,247,243,.82); background: rgba(255,209,102,.1); border: 1px solid rgba(255,209,102,.3); }
.k2-dollars:hover { background: rgba(255,209,102,.18); }
.k2-dollars b { margin-left: auto; font-family: var(--titre); font-weight: 400; font-size: 16px; color: #FFD166; }
.k2-dollars.court { opacity: .55; }
.k2-dollars.sur { color: #3A2600; background: #FFD166; }
.k2-dollars.sur b { color: #3A2600; }
.k2-note { margin: 0; font-size: 14px; font-weight: 600; line-height: 1.35; color: rgba(244,247,243,.75); }
.k2-note.faux { color: #FF8F82; }
.k2-reste { flex: 1; display: flex; align-items: center; justify-content: center; gap: 14px; min-height: 60px; }
.k2-reste .nb { font-family: var(--titre); font-size: 64px; line-height: 1; color: #7FE8DC; text-shadow: 0 4px 0 rgba(0,0,0,.35); }
.k2-reste span:last-child { display: flex; flex-direction: column; gap: 2px; font-size: 15px; font-weight: 600; color: rgba(244,247,243,.7); }
.k2-reste b { font-family: var(--titre); font-weight: 400; font-size: 21px; color: #F4F7F3; }
.k2-mult { display: flex; gap: 8px; }
.k2-mult button { flex: 1; height: 44px; border-radius: 13px; font-family: var(--titre); font-size: 18px; color: rgba(244,247,243,.8); background: rgba(244,247,243,.07); border: 2px solid transparent; }
.k2-mult button.on { color: #7FE8DC; background: rgba(34,201,190,.2); border-color: #22C9BE; }
.k2-mult button:disabled { opacity: .3; }
.k2-panneau .ouvrir { flex: none; width: 100%; height: 78px; margin: 0 0 6px; border-radius: 20px; font-size: 30px; }
.k2-panneau .ouvrir.ecran { font-size: 22px; flex-direction: row; }
.k2-panneau .interrupteur { justify-content: space-between; width: 100%; height: 26px; }
.k2-panneau .eclats { margin: 0; }
.k2-panneau.vide { align-items: center; justify-content: center; text-align: center; }
.k2-panneau.vide b { font-family: var(--titre); font-weight: 400; font-size: 28px; }

.k2-dedans { position: absolute; left: 32px; right: 32px; top: 452px; bottom: 18px; }
.k2-legende { display: flex; align-items: baseline; gap: 12px; height: 24px; font-size: 14px; font-weight: 600; color: rgba(244,247,243,.62); }
.k2-legende b { font-family: var(--titre); font-weight: 400; font-size: 19px; color: #F4F7F3; }
.k2-legende .p { margin-left: auto; display: flex; align-items: center; gap: 6px; font-size: 13px; font-weight: 700; color: rgba(244,247,243,.82); }
.k2-legende .p i { width: 10px; height: 10px; border-radius: 50%; margin-left: 12px; }
.k2-legende .p em { font-style: normal; color: rgba(244,247,243,.5); }
.k2-objets { margin-top: 10px; height: 216px; display: flex; gap: 12px; }
.k2-hauts { flex: none; width: 420px; display: grid; gap: 8px; grid-auto-rows: minmax(0, 1fr); }
.k2-hauts.n1 { width: 260px; }
.k2-hauts.n3 { width: 470px; }
.k2-autres { flex: 1; min-width: 0; display: grid; gap: 8px; grid-auto-rows: 104px; overflow-y: auto; overflow-x: hidden; align-content: start; }
.k2-autres::-webkit-scrollbar { width: 8px; }
.k2-autres::-webkit-scrollbar-thumb { border-radius: 4px; background: rgba(127,232,220,.35); }
.k2-autres::-webkit-scrollbar-track { background: rgba(5,15,20,.3); border-radius: 4px; }
.k2-obj { position: relative; min-width: 0; border-radius: 14px; overflow: hidden; display: block; text-align: left; border: 1.5px solid rgba(var(--p), .55); transition: transform .12s ease-out; }
.k2-obj::after { content: ''; position: absolute; left: 0; right: 0; bottom: 0; height: 52%; background: linear-gradient(180deg, transparent, rgba(6,20,26,.82) 62%); }
.k2-obj img { position: absolute; left: 5%; top: 4px; width: 90%; height: 66%; object-fit: contain; transition: transform .16s ease-out; }
.k2-obj:hover img { transform: scale(1.1); }
.k2-obj.on { border-color: #fff; box-shadow: inset 0 0 0 1.5px #fff; }
.k2-obj .t { position: absolute; z-index: 1; left: 8px; right: 6px; bottom: 6px; display: flex; flex-direction: column; gap: 1px; }
.k2-obj .t .a { font-size: 10.5px; font-weight: 700; color: rgba(255,255,255,.72); white-space: nowrap; }
.k2-obj .t b { font-size: 12.5px; font-weight: 700; line-height: 1.15; color: #fff; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.k2-obj .t small { font-size: 12px; font-weight: 700; color: #FFE29A; white-space: nowrap; }
.k2-obj.grand .t { left: 12px; bottom: 9px; }
.k2-obj.grand .t .a { font-size: 12px; }
.k2-obj.grand .t b { font-family: var(--titre); font-weight: 400; font-size: 18px; }
.k2-hauts.n4 .k2-obj.grand .t b { font-size: 15px; }
.k2-hauts.n4 .k2-obj.grand .t .a { display: none; }
.k2-hauts.n4 .k2-obj.grand img { left: 30%; width: 68%; height: 80%; }
.k2-hauts.n3 .k2-obj.grand .t b { font-size: 15px; white-space: normal; }
.k2-obj .possede { position: absolute; z-index: 1; right: 6px; top: 6px; width: 18px; height: 18px; border-radius: 50%; display: grid; place-items: center; color: #06302E; background: #7FE8DC; }


.tuile, .annonce, .skin { border-width: 1.5px; }
.tuile::before, .skin:not(.manque)::before, .lot .face::before { content: ''; position: absolute; left: 0; right: 0; bottom: 0; height: 50%; background: linear-gradient(180deg, transparent, rgba(6,20,26,.8) 66%); pointer-events: none; }
.tuile > *, .skin:not(.manque) > *, .lot .face > * { position: relative; }
.tuile .trait, .tuile .possede, .lot .face .trait, .lot .face .ruban-l, .lot .face .st, .skin .badge, .skin .coin-g { position: absolute; }
.tuile .a, .lot .face .a { color: rgba(255,255,255,.74); }
.tuile img, .annonce img, .skin img, .lot .face img, .case img { filter: none; }
.case img { width: 196px; height: 150px; }
.voie .case img { width: 114px; height: 74px; }
.skin.manque img { filter: none; opacity: .62; }
.skin.manque { background: #123640; border-style: solid; border-color: rgba(127,232,220,.16); }
.skin.manque:hover img { opacity: 1; }
.vitrine .k2-arme { position: absolute; left: 18px; top: 12px; width: 520px; height: 214px; }
.vitrine.multi .k2-arme { height: 160px; }
.rv-objet { cursor: grab; }


.rv-fond { position: absolute; left: 0; top: 0; width: 1400px; height: 720px; }
.rv-fond::after { content: ''; position: absolute; left: 0; right: 0; bottom: 0; height: 64%; background: linear-gradient(180deg, transparent, rgba(6,20,26,.82) 52%, rgba(6,20,26,.94)); }
.rv .halo { display: none; }
.rv.secret .halo { display: block; }
.rv-txt .arme { color: rgba(255,255,255,.8); }
.rv .rv-txt .nom { color: #fff !important; text-shadow: 0 4px 0 rgba(0,0,0,.45) !important; }
.rv.secret .rv-txt .nom { text-shadow: none !important; }
.rv .degats-gain { color: #fff !important; background: rgba(6,20,26,.5) !important; border-color: transparent !important; }
.rv .degats-gain b, .rv .degats-gain small { color: #fff; }
.rv .actions .bplat { background: rgba(6,20,26,.6); }
.case.myst { background: radial-gradient(72% 78% at 50% 44%, #FFF3CF, #E8B040 38%, #85601C 76%, #2C2312 118%); border-color: #FFD166; }
.k2-liste .borne-bandeau { position: relative; left: auto; right: auto; top: auto; margin-top: 14px; }
.k2-liste .borne-bandeau + .k2-grille { margin-top: 12px; grid-auto-rows: 262px; }
.k2-liste .borne-bandeau + .k2-grille .k2-carte { height: 262px; }
.k2-panneau .ouvrir.ecran { box-shadow: 0 6px 0 var(--turq-f), 0 16px 36px rgba(34,201,190,.3); }

.k2-liste .hero-evt { position: relative; left: auto; right: auto; top: auto; margin-top: 26px; }
.k2-liste .hero-evt .boite { height: 286px; }
.k2-liste .hero-evt + .k2-grille { margin-top: 18px; }

.rv.fixe .rv-objet.tournable { pointer-events: auto; }

kv-feu.givre kv-o { color: #4A0A12; }
kv-feu.givre kv-t { color: #FFD98A; background: linear-gradient(180deg, #FFFFFF 12%, #FFF0C2 36%, #FFCB57 60%, #E0912A 88%); -webkit-background-clip: text; -webkit-text-fill-color: transparent; }


#fen { transition: left .26s cubic-bezier(.2,.9,.3,1); }
body.mode-cl #fen { transition: none; }
#affiche { position: absolute; left: 80px; top: 140px; width: 340px; height: 800px; padding: 0; border: 0; border-radius: 28px; overflow: hidden; display: block; text-align: center; cursor: pointer; color: #F4F7F3; background: #06332A;
	box-shadow: 0 34px 60px -22px rgba(0,0,0,.6); z-index: 0; visibility: hidden; opacity: 0; transform: translateX(190px); pointer-events: none; transition: transform .26s cubic-bezier(.2,.9,.3,1), opacity .16s ease-out, visibility 0s .26s; }
body.avec-aff #fen, body.avec-aff #lueurFen { left: 440px; }
body.avec-aff #affiche { visibility: visible; opacity: 1; transform: none; pointer-events: auto; z-index: 1; transition: transform .26s cubic-bezier(.2,.9,.3,1), opacity .2s ease-out, visibility 0s, z-index 0s .24s; }
body.avec-aff #affiche:hover { transform: translateY(-5px); }
body.spect #affiche { display: none; }
#affiche::after { content: ''; position: absolute; left: 0; top: 0; right: 0; bottom: 0; border-radius: 28px; border: 1.5px solid rgba(255,217,138,.55); pointer-events: none; transition: border-color .2s; }
#affiche:hover::after { border-color: #FFE29A; }
.aff-img { position: absolute; left: 0; top: 0; right: 0; bottom: 0; background: 50% 50% / cover no-repeat; }
.aff-nom { position: absolute; left: 0; right: 0; top: 34px; display: flex; flex-direction: column; gap: 10px; }
.aff-nom b { font-family: var(--titre); font-weight: 400; font-size: 52px; line-height: 1; color: #fff; text-shadow: 0 3px 0 rgba(0,0,0,.4); }
.aff-nom span { font-size: 17px; font-weight: 600; line-height: 1.35; color: #FFE29A; }
.aff-pied { position: absolute; left: 24px; right: 24px; bottom: 24px; display: flex; align-items: center; justify-content: space-between; text-align: left; }
.aff-pied .c { display: flex; flex-direction: column; gap: 3px; }
.aff-pied .c > span { font-size: 14px; font-weight: 600; color: rgba(244,247,243,.82); }
.aff-pied .c b, .aff-pied .rebours-t { font-size: 19px; font-weight: 700; line-height: 1.1; color: #fff; white-space: nowrap; }
.aff-pied .k2-prix { height: 50px; padding: 0 18px; border-radius: 15px; gap: 8px; font-size: 25px; }


.scene-caisse.k2-scene.noel { border-color: rgba(255,217,138,.55); background: #06332A; }
.scene-caisse.k2-scene.noel .rayons, .scene-caisse.k2-scene.noel .k2-lum { display: none; }
.scene-caisse.noel .nuit { position: absolute; left: 0; top: 0; right: 0; bottom: 0; background: 50% 50% / cover no-repeat; }

.scene-caisse.noel .k2-titre b { font-size: 37px; }
.scene-caisse.noel .k2-titre { background: linear-gradient(180deg, transparent, rgba(3,24,20,.8)); }
.scene-caisse.noel .k2-titre .temps-evt { position: absolute; right: 26px; bottom: 18px; color: rgba(244,247,243,.86); }
.scene-caisse.noel .k2-titre .rebours-t { font-weight: 700; color: #fff; }


.rv .nuit-n { position: absolute; left: 0; right: 0; top: -80px; bottom: 0; background: 50% 50% / cover no-repeat; opacity: 0; transition: opacity .6s ease-out; }
.rv.go .nuit-n { opacity: 1; }
.rv .nuit-n::after { content: ''; position: absolute; left: 0; right: 0; bottom: 0; height: 52%; background: linear-gradient(180deg, rgba(3,24,20,0), rgba(3,24,20,.82) 78%); }
.rv.secret.noel .halo { display: none; }
.rv.secret.noel .degats-gain { background: #06332A !important; border-color: #FFD98A !important; color: #FFE29A !important; }

#fen.secret-n::after { border-color: rgba(255,217,138,.9); }
#lueurFen.secret.noel { box-shadow: 0 0 0 8px rgba(255,217,138,.12), 0 0 170px rgba(255,205,110,.36); }
#fondFen.secret.noel { background: radial-gradient(62% 58% at 50% 42%, #0F6A4E 0%, #07382D 52%, #04211C 100%); }
.ouverture.secret.noel .annonce-or span { color: #FFE29A; }
.ouverture.secret.noel .annonce-or b { color: #FFFFFF; text-shadow: 0 3px 0 rgba(0,0,0,.4); }
.ouverture.secret.noel .aiguille { background: linear-gradient(180deg, #FFFFFF, #FFD166); box-shadow: 0 0 16px rgba(255,226,154,.9), 0 0 40px rgba(255,205,110,.5); }


.k2-nomme { grid-template-columns: max-content 1fr; }
.scene-caisse .k2-arme[data-id^="awp_"] { left: 112px; }
</style>
</head>
<body>
<div id="scene">
	<div id="voile"></div>
	<div id="fete"><div class="halo"></div></div>
	<div id="lueurFen"></div>
	<button id="affiche" data-a="caisse"></button>
	<section id="fen">
		<div id="fondFen"></div>
		<header>
			<div class="marque" id="marque"></div>
			<nav></nav>
			<div class="compteurs">
				<span class="pil cles"><span id="icoCles"></span><span id="nbCles">0</span></span>
				<span class="pil argent"><span id="icoArgent"></span><span id="argent">0 $</span></span>
				<button class="pil kristaux" data-a="kristaux" title="Tes Kristaux : recharger"><span id="icoKristaux"></span><span id="nbKristaux">…</span><i>+</i></button>
				<button class="pil promo" id="pilPromo" data-a="kristaux" style="display:none" title="La promo du moment sur les clés"></button>
				<button class="btn-ico" id="son" data-a="son" title="Son"></button>
				<button class="btn-ico fermer" id="fermer" data-a="fermer" title="Fermer"></button>
			</div>
		</header>
		<div id="vue"></div>
		<div id="modale"></div>
		<div id="toast"></div>
	</section>
	<div id="eclair"></div>
</div>
<div id="fx"></div>
<script>

var Son = (function () {
	
	
	var ctx = null, maitre, rev, bruitBuf, actif = true, volume = 0.9, dernierTic = -1;

	function demarrer() {
		if (ctx) { if (ctx.state === 'suspended') ctx.resume(); return ctx; }
		var AC = window.AudioContext || window.webkitAudioContext;
		if (!AC) return null;
		ctx = new AC();
		var comp = ctx.createDynamicsCompressor();
		comp.threshold.value = -16; comp.knee.value = 14; comp.ratio.value = 5; comp.attack.value = 0.002; comp.release.value = 0.18;
		maitre = ctx.createGain(); maitre.gain.value = volume;
		maitre.connect(comp); comp.connect(ctx.destination);
		rev = ctx.createConvolver(); rev.buffer = impulsion(2.4, 2.8);
		var retour = ctx.createGain(); retour.gain.value = 0.34;
		rev.connect(retour); retour.connect(maitre);
		bruitBuf = ctx.createBuffer(1, ctx.sampleRate, ctx.sampleRate);
		var d = bruitBuf.getChannelData(0);
		for (var i = 0; i < d.length; i++) d[i] = Math.random() * 2 - 1;
		return ctx;
	}
	function impulsion(duree, chute) {
		var n = Math.floor(ctx.sampleRate * duree), b = ctx.createBuffer(2, n, ctx.sampleRate);
		for (var c = 0; c < 2; c++) {
			var d = b.getChannelData(c);
			for (var i = 0; i < n; i++) d[i] = (Math.random() * 2 - 1) * Math.pow(1 - i / n, chute);
		}
		return b;
	}
	function pret() { return actif && demarrer() !== null; }

	
	
	function note(forme, f, t, att, duree, vol, o) {
		o = o || {};
		var os = ctx.createOscillator(), g = ctx.createGain(), sortie = g;
		os.type = forme;
		if (f instanceof Array) { os.frequency.setValueAtTime(f[0], t); os.frequency.exponentialRampToValueAtTime(f[1], t + (o.glisse || duree)); }
		else os.frequency.setValueAtTime(f, t);
		if (o.detune) os.detune.value = o.detune;
		g.gain.setValueAtTime(0.0001, t);
		g.gain.exponentialRampToValueAtTime(vol, t + att);
		g.gain.exponentialRampToValueAtTime(0.0001, t + att + duree);
		os.connect(g);
		if (o.pb) {
			var f2 = ctx.createBiquadFilter(); f2.type = 'lowpass'; f2.Q.value = o.q || 0.8;
			f2.frequency.setValueAtTime(o.pb[0], t); f2.frequency.exponentialRampToValueAtTime(o.pb[1], t + (o.pbT || duree));
			g.connect(f2); sortie = f2;
		}
		sortie.connect(maitre);
		if (o.rev) { var s = ctx.createGain(); s.gain.value = o.rev; sortie.connect(s); s.connect(rev); }
		os.start(t); os.stop(t + att + duree + 0.05);
	}
	
	function bruit(t, att, duree, vol, type, f, q, o) {
		o = o || {};
		var src = ctx.createBufferSource(), fl = ctx.createBiquadFilter(), g = ctx.createGain();
		src.buffer = bruitBuf; src.loop = true;
		fl.type = type; fl.Q.value = q || 1;
		if (f instanceof Array) { fl.frequency.setValueAtTime(f[0], t); fl.frequency.exponentialRampToValueAtTime(f[1], t + att + duree); }
		else fl.frequency.setValueAtTime(f, t);
		g.gain.setValueAtTime(0.0001, t);
		g.gain.exponentialRampToValueAtTime(vol, t + att);
		g.gain.exponentialRampToValueAtTime(0.0001, t + att + duree);
		src.connect(fl); fl.connect(g); g.connect(maitre);
		if (o.rev) { var s = ctx.createGain(); s.gain.value = o.rev; g.connect(s); s.connect(rev); }
		src.start(t, Math.random() * 0.5); src.stop(t + att + duree + 0.05);
	}
	function maintenant() { return ctx.currentTime + 0.005; }

	var S = {};
	S.reglage = function (on, vol) { actif = on !== false; if (vol != null) volume = vol; if (maitre) maitre.gain.value = volume; };
	S.actif = function () { return actif; };
	S.reveiller = function () { if (actif) demarrer(); };

	
	S.tic = function (lent) {
		if (!pret()) return;
		var t = maintenant();
		if (t - dernierTic < 0.022) return;
		dernierTic = t;
		var p = 1 + (Math.random() - 0.5) * 0.06;
		bruit(t, 0.001, 0.016, 0.7, 'bandpass', 3400 * p, 1.4);
		note('triangle', 2150 * p, t, 0.001, 0.022, lent ? 0.26 : 0.18);
		note('sine', 940 * p, t, 0.001, 0.035, 0.12);
	};
	S.survol = function () { if (!pret()) return; var t = maintenant(); note('sine', 1900, t, 0.002, 0.03, 0.04); };
	S.clic = function () {
		if (!pret()) return;
		var t = maintenant();
		note('triangle', [700, 520], t, 0.002, 0.06, 0.3);
		bruit(t, 0.001, 0.01, 0.18, 'highpass', 3000, 0.7);
	};
	
	S.cle = function () {
		if (!pret()) return;
		var t = maintenant();
		bruit(t, 0.001, 0.025, 0.22, 'bandpass', 5200, 3);
		note('sine', 3300, t, 0.001, 0.05, 0.05);
		bruit(t + 0.07, 0.001, 0.025, 0.2, 'bandpass', 4300, 3);
		note('sine', [190, 85], t + 0.16, 0.003, 0.11, 0.32);
		bruit(t + 0.16, 0.002, 0.05, 0.16, 'lowpass', 900, 0.8);
	};
	
	S.lancer = function () {
		if (!pret()) return;
		var t = maintenant();
		bruit(t, 0.18, 0.55, 0.5, 'bandpass', [280, 2600], 0.9);
		note('sine', [160, 420], t, 0.05, 0.5, 0.12);
	};
	
	S.arret = function () {
		if (!pret()) return;
		var t = maintenant();
		note('sine', [120, 58], t, 0.003, 0.16, 0.6);
		bruit(t, 0.002, 0.06, 0.25, 'lowpass', 700, 0.7);
	};
	S.retourne = function () {
		if (!pret()) return;
		var t = maintenant();
		bruit(t, 0.004, 0.05, 0.5, 'bandpass', [900, 2600], 1.2);
		note('sine', [380, 760], t, 0.004, 0.06, 0.18);
	};
	
	S.vole = function () {
		if (!pret()) return;
		var t = maintenant();
		bruit(t, 0.14, 0.3, 0.34, 'bandpass', [480, 3400], 1.1);
		note('sine', [230, 640], t, 0.08, 0.3, 0.09, { glisse: 0.36 });
	};
	
	S.monte = function (d) {
		if (!pret()) return;
		var t = maintenant();
		d = d || 0.5;
		bruit(t, d, 0.08, 0.24, 'bandpass', [300, 2900], 1.4);
		note('triangle', [330, 990], t, d, 0.1, 0.06, { glisse: d });
	};
	S.tremble = function (duree) {
		if (!pret()) return;
		var t = maintenant();
		bruit(t, 0.08, duree || 0.6, 0.18, 'lowpass', 260, 1.5);
		note('sine', [70, 95], t, 0.08, duree || 0.6, 0.12);
	};
	
	S.etoile = function () {
		if (!pret()) return;
		var t = maintenant();
		[0, 0.26, 0.8, 1.06].forEach(function (d, i) { note('sine', [72, 44], t + d, 0.004, 0.16, i % 2 ? 0.34 : 0.48); });
		bruit(t, 1.6, 0.25, 0.26, 'bandpass', [220, 4800], 1.1, { rev: 0.4 });
		note('sine', [180, 760], t + 0.1, 1.5, 0.2, 0.05, { glisse: 1.7 });
		note('triangle', [360, 1520], t + 0.4, 1.2, 0.2, 0.025, { glisse: 1.4 });
	};
	S.piece = function () {
		if (!pret()) return;
		var t = maintenant();
		note('square', 1318, t, 0.002, 0.06, 0.05, { pb: [5000, 3000] });
		note('sine', 1760, t + 0.07, 0.002, 0.4, 0.14, { rev: 0.25 });
		note('sine', 2637, t + 0.07, 0.002, 0.25, 0.04);
		bruit(t, 0.001, 0.012, 0.08, 'highpass', 6000, 0.7);
	};
	S.erreur = function () {
		if (!pret()) return;
		var t = maintenant();
		note('square', 170, t, 0.004, 0.09, 0.07, { pb: [900, 600] });
		note('square', 140, t + 0.12, 0.004, 0.12, 0.07, { pb: [900, 500] });
	};

	 
	
	S.feu = function (fort) {
		if (!pret()) return;
		var t = maintenant(), v = fort ? 1 : 0.55;
		bruit(t, 0.06, 0.75, 0.44 * v, 'bandpass', [240, 1900], 0.7, { rev: 0.3 });
		bruit(t + 0.03, 0.03, 0.5, 0.16 * v, 'highpass', [2600, 5400], 0.6);
		note('sine', [72, 44], t, 0.012, 0.55, 0.42 * v);
		for (var i = 0; i < (fort ? 9 : 5); i++) bruit(t + 0.1 + Math.random() * 0.7, 0.001, 0.012 + Math.random() * 0.02, 0.22 * v, 'bandpass', 2400 + Math.random() * 3600, 2.6);
		if (fort) [293.66, 440, 587.33].forEach(function (f, k) { note('sawtooth', f, t + 0.05 + k * 0.05, 0.03, 1.1, 0.05, { pb: [600, 2600], pbT: 0.5, rev: 0.5, detune: (k - 1) * 7 }); });
	};
	
	S.braise = function () {
		if (!pret()) return;
		var t = maintenant();
		[0, 0.07, 0.19, 0.3].forEach(function (d) { bruit(t + d, 0.001, 0.014 + Math.random() * 0.016, 0.42, 'bandpass', 2600 + Math.random() * 3000, 2.8); });
		bruit(t, 0.06, 0.34, 0.16, 'bandpass', [300, 900], 0.8);
		note('sine', [90, 60], t, 0.02, 0.3, 0.12);
	};
	
	
	S.alerte = function (court) {
		if (!pret()) return;
		var t = maintenant(), d = court ? 1.45 : 2.65;
		[0, 0.22, 0.6, 0.8, 1.12, 1.3, 1.56, 1.72, 1.94, 2.08, 2.26, 2.38, 2.5].forEach(function (x, i) {
			if (x < d - 0.08) note('sine', [80, 42], t + x, 0.004, 0.13, i % 2 ? 0.36 : 0.52);
		});
		bruit(t, d, 0.25, 0.3, 'bandpass', [190, 5200], 0.9, { rev: 0.4 });
		bruit(t + 0.2, d - 0.2, 0.2, 0.1, 'highpass', [1800, 7200], 0.6);
		[0, 1, 2].forEach(function (k) {
			var x = t + 0.28 + k * (d - 0.55) / 3, m = Math.pow(1.05946, k);
			note('sawtooth', 311.13 * m, x, 0.02, 0.2, 0.055, { pb: [900, 2800], pbT: 0.2, rev: 0.3 });
			note('sawtooth', 415.3 * m, x + 0.22, 0.02, 0.3, 0.055, { pb: [900, 2800], pbT: 0.25, rev: 0.3 });
		});
		note('sine', [150, 900], t + 0.1, d - 0.25, 0.2, 0.06, { glisse: d });
		note('triangle', [300, 1800], t + 0.4, d - 0.55, 0.2, 0.03, { glisse: d - 0.3 });
	};
	 
	
	S.grelots = function (fort) {
		if (!pret()) return;
		var t = maintenant(), v = fort ? 1 : 0.6, n = fort ? 9 : 5;
		for (var i = 0; i < n; i++) {
			var x = t + i * 0.105 + (i % 2) * 0.012, k = i % 2 ? 0.7 : 1;
			[3140, 4190, 5230, 6280].forEach(function (f, j) { note('sine', f * (1 + (i % 3) * 0.006), x, 0.001, 0.16 - j * 0.02, 0.042 * v * k, { rev: 0.35 }); });
			bruit(x, 0.001, 0.035, 0.05 * v * k, 'highpass', 6800, 0.8);
		}
		if (fort) [1174.66, 1479.98, 1760, 2349.32].forEach(function (f, j) { note('sine', f, t + 0.1 + j * 0.11, 0.002, 1.1, 0.07, { rev: 0.7 }); });
	};
	
	S.minuit = function (court) {
		if (!pret()) return;
		var t = maintenant(), d = court ? 1.45 : 2.65;
		[0, 0.62, 1.16, 1.62, 2.02, 2.34].forEach(function (x, i) {
			if (x > d - 0.15) return;
			note('sine', [104, 98], t + x, 0.003, 1.1, 0.34, { rev: 0.5 });
			[261.63, 523.25, 659.25, 1046.5, 1318.5].forEach(function (f, j) { note('sine', f * Math.pow(1.05946, i), t + x, 0.002, 1.2 - j * 0.16, [0.2, 0.15, 0.1, 0.07, 0.04][j], { rev: 0.6 }); });
		});
		bruit(t, d, 0.25, 0.2, 'bandpass', [260, 5200], 0.8, { rev: 0.5 });
		for (var i = 0; i * 0.16 < d - 0.2; i++) [4190, 5230].forEach(function (f) { note('sine', f, t + i * 0.16, 0.001, 0.1, 0.014 + 0.02 * i / 16, { rev: 0.3 }); });
	};
	
	S.sceau = function () {
		if (!pret()) return;
		var t = maintenant();
		note('sine', [96, 48], t, 0.003, 0.22, 0.62);
		bruit(t, 0.001, 0.06, 0.7, 'bandpass', 1900, 1.2, { rev: 0.4 });
		note('square', [240, 120], t, 0.002, 0.1, 0.22, { pb: [3200, 500] });
		note('sine', 1318.5, t, 0.002, 0.7, 0.2, { rev: 0.6 });
		note('sine', 1975.5, t, 0.002, 0.5, 0.11, { rev: 0.6 });
		note('sine', 2637, t + 0.01, 0.002, 0.35, 0.06, { rev: 0.6 });
	};

	
	S.revele = function (p, petit) {
		if (!pret()) return;
		var t = maintenant();
		if (p === 'C') {
			note('triangle', 523.25, t, 0.003, 0.32, 0.36);
			note('sine', 1046.5, t, 0.003, 0.2, 0.12);
		} else if (p === 'R') {
			note('sine', 659.25, t, 0.003, 0.9, 0.14, { rev: 0.5 });
			note('sine', 987.77, t + 0.07, 0.003, 0.9, 0.12, { rev: 0.5 });
			note('triangle', 1975.5, t + 0.07, 0.003, 0.35, 0.03);
		} else if (p === 'E') {
			[523.25, 659.25, 783.99, 1046.5].forEach(function (f, i) {
				note('sine', f, t + i * 0.06, 0.003, 1.0, 0.11, { rev: 0.55 });
				note('triangle', f * 2, t + i * 0.06, 0.003, 0.3, 0.025);
			});
		} else if (p === 'L') {
			bruit(t, 0.002, 0.18, 0.42, 'lowpass', 1600, 0.7);
			note('sine', [74, 44], t, 0.004, 0.45, 0.6);
			[440, 554.37, 659.25, 880].forEach(function (f, i) {
				note('sawtooth', f, t + i * 0.012, 0.02, 1.7, 0.085, { pb: [2600, 800], pbT: 1.4, rev: 0.45, detune: (i - 1.5) * 6 });
			});
			if (!petit) [1760, 2217.5, 2637, 3520, 2960].forEach(function (f, i) {
				note('sine', f, t + 0.22 + i * 0.075, 0.002, 0.45, 0.05, { rev: 0.7 });
			});
		} else if (p === 'S' && petit) {
			
			note('sine', [66, 30], t, 0.005, 0.9, 0.55);
			bruit(t, 0.002, 0.32, 0.4, 'lowpass', [2200, 260], 0.6, { rev: 0.3 });
			[146.83, 220, 293.66, 440].forEach(function (f, i) { note('sawtooth', f, t + 0.02, 0.03, 1.2, 0.05, { pb: [500, 3000], pbT: 0.5, rev: 0.45, detune: (i % 3 - 1) * 8 }); });
		} else if (p === 'S') {
			
			
			note('sine', [64, 27], t, 0.005, 1.9, 0.62);
			bruit(t, 0.002, 0.5, 0.5, 'lowpass', [2400, 240], 0.6, { rev: 0.35 });
			bruit(t + 0.05, 0.02, 1.5, 0.13, 'bandpass', [1100, 320], 0.8, { rev: 0.5 });
			for (var k = 0; k < 10; k++) bruit(t + 0.15 + Math.random() * 1.3, 0.001, 0.012 + Math.random() * 0.02, 0.14, 'bandpass', 2400 + Math.random() * 3600, 2.6);
			[73.42, 110, 146.83, 220, 293.66, 369.99, 440, 587.33, 739.99].forEach(function (f, i) {
				note('sawtooth', f, t + 0.02, 0.03, 4.2, 0.034, { pb: [420, 3600], pbT: 0.8, rev: 0.5, detune: (i % 3 - 1) * 9 });
				if (i < 5) note('square', f / 2, t + 0.02, 0.05, 2.6, 0.011, { pb: [380, 1300], pbT: 0.9 });
			});
			[440, 587.33, 739.99, 880].forEach(function (f, i) { note('triangle', f, t + 0.85, 0.7, 2.4, 0.03, { rev: 0.7, detune: (i - 1.5) * 5 }); });
			[1174.7, 1480, 1760, 2349.3, 2960, 3520, 4698.6, 3520, 4698.6].forEach(function (f, i) {
				note('sine', f, t + 0.32 + i * 0.085, 0.002, 1.5, 0.065, { rev: 0.85 });
			});
			bruit(t + 0.2, 0.5, 2.2, 0.05, 'highpass', 6500, 0.6, { rev: 0.6 });
		} else if (p === 'M') {
			note('sine', [58, 33], t, 0.006, 1.4, 0.55);
			bruit(t, 0.002, 0.35, 0.36, 'lowpass', [1400, 300], 0.6);
			[146.83, 220, 293.66, 369.99, 440, 587.33, 659.25].forEach(function (f, i) {
				note('sawtooth', f, t + 0.02, 0.03, 3.2, 0.04, { pb: [500, 3200], pbT: 0.6, rev: 0.45, detune: (i % 3 - 1) * 8 });
				note('square', f / 2, t + 0.02, 0.05, 2.2, 0.012, { pb: [400, 1400], pbT: 0.8 });
			});
			[1174.7, 1480, 1760, 2349.3, 2637, 2960, 3520].forEach(function (f, i) {
				note('sine', f, t + 0.3 + i * 0.09, 0.002, 1.3, 0.07, { rev: 0.8 });
			});
			bruit(t + 0.2, 0.4, 1.6, 0.05, 'highpass', 6500, 0.6, { rev: 0.6 });
		}
	};
	return S;
})();
</script>
<script>

var Fx = (function () {
	var hote, effets = [], tourne = false, dernier = 0, echelle = 1, ox = 0, oy = 0;
	
	var SW = 1920, SH = 1080;

	
	
	
	function toile(x, y, l, h, res) {
		x = Math.max(0, x); y = Math.max(0, y);
		l = Math.min(SW - x, l); h = Math.min(SH - y, h);
		res = res || 1;
		var cv = document.createElement('canvas'), lw = Math.max(1, Math.ceil(l * echelle)), lh = Math.max(1, Math.ceil(h * echelle));
		cv.width = Math.max(1, Math.ceil(lw * res)); cv.height = Math.max(1, Math.ceil(lh * res));
		cv.style.cssText = 'position:absolute;pointer-events:none;left:' + Math.round(ox + x * echelle) + 'px;top:' + Math.round(oy + y * echelle) + 'px;width:' + lw + 'px;height:' + lh + 'px';
		hote.appendChild(cv);
		return { cv: cv, c2d: cv.getContext('2d'), x: x, y: y, parts: [], res: res };
	}
	function dessiner(e, dt) {
		var c2d = e.c2d, vivants = [], ech = echelle * (e.res || 1);
		c2d.clearRect(0, 0, e.cv.width, e.cv.height);
		if (e.melange) c2d.globalCompositeOperation = e.melange;
		for (var i = 0; i < e.parts.length; i++) {
			var p = e.parts[i];
			p.vie -= dt;
			if (p.vie <= 0) continue;
			vivants.push(p);
			p.vx *= p.frein; p.vy = p.vy * p.frein + p.g * dt;
			p.x += p.vx * dt; p.y += p.vy * dt;
			var a = Math.min(1, p.vie / p.fondu), x = (p.x - e.x) * ech, y = (p.y - e.y) * ech;
			if (e.bas) a = Math.min(a, Math.max(0, (e.bas - p.y) / 90));
			c2d.globalAlpha = a;
			c2d.fillStyle = p.c;
			if (p.genre === 'confetti') {
				p.r += p.vr * dt;
				var l = p.l * ech, h = p.h * ech * Math.abs(Math.cos(p.r * 1.7)), co = Math.cos(p.r), si = Math.sin(p.r);
				c2d.setTransform(co, si, -si, co, x, y);
				c2d.fillRect(-l / 2, -h / 2, l, Math.max(1, h));
				c2d.setTransform(1, 0, 0, 1, 0, 0);
			} else if (p.genre === 'braise') {
				
				p.vx += Math.sin(p.vie * 5 + p.sc) * 46 * dt;
				c2d.globalAlpha = a * (0.6 + 0.4 * Math.sin(p.vie * p.sc));
				var rb = p.l * ech;
				c2d.beginPath(); c2d.arc(x, y, rb, 0, 6.2832); c2d.fill();
				c2d.fillStyle = '#FFF6D8';
				c2d.beginPath(); c2d.arc(x, y, rb * 0.45, 0, 6.2832); c2d.fill();
			} else if (p.genre === 'trait') {
				var v = Math.sqrt(p.vx * p.vx + p.vy * p.vy) || 1, lg = Math.min(22, v * 0.03) * ech;
				c2d.strokeStyle = p.c; c2d.lineWidth = p.l * ech; c2d.lineCap = 'round';
				c2d.beginPath(); c2d.moveTo(x, y); c2d.lineTo(x - p.vx / v * lg, y - p.vy / v * lg); c2d.stroke();
			} else {
				c2d.beginPath(); c2d.arc(x, y, p.l * ech * a, 0, 6.2832); c2d.fill();
			}
		}
		c2d.globalAlpha = 1;
		if (e.melange) c2d.globalCompositeOperation = 'source-over';
		e.parts = vivants;
	}
	function boucle(t) {
		var dt = Math.min(0.05, (t - (dernier || t)) / 1000); dernier = t;
		var restent = [];
		effets.forEach(function (e) {
			dessiner(e, dt);
			if (e.parts.length) restent.push(e);
			else if (e.cv.parentNode) e.cv.parentNode.removeChild(e.cv);
		});
		effets = restent;
		if (effets.length) requestAnimationFrame(boucle);
		else { tourne = false; dernier = 0; }
	}
	function relancer() { if (!tourne) { tourne = true; requestAnimationFrame(boucle); } }
	function hasard(a, b) { return a + Math.random() * (b - a); }

	var F = {};
	F.init = function (el) { hote = el; };
	F.taille = function (z, x, y) { if (z != null) { echelle = z; ox = x; oy = y; } };
	
	F.scene = function (l, h, zone) { SW = l; SH = h; if (zone) FEN = zone; };
	
	
	F.eclat = function (x, y, couleurs, n, force) {
		if (!hote) return;
		force = force || 1;
		var rayon = Math.round(300 * force + 40);
		var e = toile(x - rayon, y - rayon, 2 * rayon, 2 * rayon + 60);
		for (var i = 0; i < n; i++) {
			var ang = Math.random() * 6.2832, v = hasard(240, 720) * force;
			e.parts.push({ genre: i % 3 ? 'trait' : 'point', x: x + hasard(-24, 24), y: y + hasard(-16, 16), vx: Math.cos(ang) * v, vy: Math.sin(ang) * v - 90,
				g: 320, frein: 0.955, vie: hasard(0.4, 0.85), fondu: 0.35, l: hasard(2, 4.5), c: couleurs[i % couleurs.length] });
		}
		effets.push(e);
		relancer();
	};
	
	
	
	var FEN = { x: 260, y: 140, l: 1400, h: 520 };
	function zoneFete() {
		for (var i = 0; i < effets.length; i++) if (effets[i].fete) return effets[i];
		var e = toile(FEN.x, FEN.y, FEN.l, FEN.h, 0.5);
		e.fete = true;
		e.bas = FEN.y + FEN.h;
		effets.push(e);
		return e;
	}
	F.canons = function (n, couleurs) {
		if (!hote) return;
		var e = zoneFete();
		for (var i = 0; i < n; i++) {
			var gauche = i % 2 === 0, ang = (gauche ? -1.12 : -2.02) + hasard(-0.25, 0.25), v = hasard(900, 1400);
			e.parts.push({ genre: 'confetti', x: gauche ? FEN.x + 40 : FEN.x + FEN.l - 40, y: FEN.y + FEN.h - 60, vx: Math.cos(ang) * v * 0.8, vy: Math.sin(ang) * v * 0.8,
				g: 560, frein: 0.982, vie: hasard(2, 3), fondu: 0.7, l: hasard(8, 12), h: hasard(12, 17), r: hasard(0, 6), vr: hasard(-9, 9),
				c: couleurs[i % couleurs.length] });
		}
		relancer();
	};
	F.pluie = function (n, couleurs) {
		if (!hote) return;
		var e = zoneFete();
		for (var i = 0; i < n; i++) {
			e.parts.push({ genre: 'confetti', x: hasard(FEN.x, FEN.x + FEN.l), y: hasard(FEN.y - 300, FEN.y), vx: hasard(-70, 70), vy: hasard(140, 300),
				g: 110, frein: 0.995, vie: hasard(2.2, 3.2), fondu: 0.8, l: hasard(8, 12), h: hasard(12, 18), r: hasard(0, 6), vr: hasard(-6, 6),
				c: couleurs[i % couleurs.length] });
		}
		relancer();
	};
	
	]==]

