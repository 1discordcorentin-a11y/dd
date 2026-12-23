-- oink.industries
-- lua source: addons/kvn_chat/lua/kvn_chat/cl_pages.lua


KvnChat = KvnChat or {}
KvnChat.Pages = KvnChat.Pages or {}
KvnChat.Pages.atlas = [==[<!doctype html>
<html><head><meta charset="utf-8">
<!--
KAVEN. L'atlas des GIF du chat (kvn_chat, cl_gifs.lua).

Le chat est dessine en Lua ; seul le navigateur du jeu sait animer un GIF. Cette page n'est jamais affichee : huit
cases de 256 px, une image animee par case, et le chat pose a l'ecran la partie de la texture de la page qui
correspond a chaque GIF visible. Une seule page pour tous les GIF, et une case videe des que son GIF n'est plus a
l'ecran : rien ne tourne pour rien.
-->
<style>
html,body{margin:0;padding:0;width:1024px;height:512px;overflow:hidden;background:transparent}
.c{position:absolute;width:256px;height:256px;overflow:hidden}
.c img{position:absolute;left:0;top:0;display:block}
</style></head>
<body>
<div class="c" style="left:0;top:0"></div><div class="c" style="left:256px;top:0"></div>
<div class="c" style="left:512px;top:0"></div><div class="c" style="left:768px;top:0"></div>
<div class="c" style="left:0;top:256px"></div><div class="c" style="left:256px;top:256px"></div>
<div class="c" style="left:512px;top:256px"></div><div class="c" style="left:768px;top:256px"></div>
<script>
var cases = document.querySelectorAll('.c'), jetons = [];
// Pose (ou vide) une case. jeton : le numero de la demande, rendu au jeu avec la taille de l'image, pour qu'une
// case reprise entre-temps par un autre GIF ne recoive pas la reponse de l'ancien.
function poser(i, url, jeton) {
	var c = cases[i];
	if (!c) return;
	jetons[i] = jeton;
	c.innerHTML = '';
	if (!url) return;
	var im = new Image();
	im.onload = function () {
		if (jetons[i] !== jeton) return;
		var s = Math.min(256 / im.naturalWidth, 200 / im.naturalHeight);
		var w = Math.max(1, Math.round(im.naturalWidth * s)), h = Math.max(1, Math.round(im.naturalHeight * s));
		im.style.width = w + 'px';
		im.style.height = h + 'px';
		c.appendChild(im);
		if (window.kvnchat) kvnchat.pret(i, jeton, w, h);
	};
	im.onerror = function () {
		if (jetons[i] === jeton && window.kvnchat) kvnchat.erreur(i, jeton);
	};
	im.src = url;
}
</script>
</body></html>
]==]
KvnChat.Pages.choix = [==[<!doctype html>
<html><head><meta charset="utf-8">
<!--
KAVEN. La grille du choix des GIF (kvn_chat, cl_choix.lua), reservee a la carte Black : les GIF de la banque
(sh_gifs.lua), rien d'autre.

Le cadre, les onglets et la recherche sont dessines par le chat en Lua ; cette page ne montre que les images, en
trois colonnes qui se remplissent par la plus courte. Clic : le GIF part. Etoile : favori. Aucun texte ici, donc
aucune police a embarquer. Une image hors de la vue n'est chargee qu'en y descendant (les favoris vont jusqu'a 100).
-->
<style>
html,body{margin:0;padding:0;background:transparent;overflow-x:hidden}
body{padding:0 4px 8px 0;user-select:none;-webkit-user-select:none}
::-webkit-scrollbar{width:6px}
::-webkit-scrollbar-track{background:transparent}
::-webkit-scrollbar-thumb{background:rgba(127,232,220,.26);border-radius:3px}
::-webkit-scrollbar-thumb:hover{background:rgba(127,232,220,.45)}
.g{display:flex;align-items:flex-start}
.col{flex:1;min-width:0;margin-right:6px}
.col:last-child{margin-right:0}
.t{position:relative;height:0;border-radius:10px;overflow:hidden;background:rgba(10,31,38,.62);margin-bottom:6px;cursor:pointer}
.t img{position:absolute;left:0;top:0;width:100%;height:100%;object-fit:cover;opacity:0;transition:opacity .16s}
.t img.ok{opacity:1}
.t:after{content:'';position:absolute;left:0;top:0;right:0;bottom:0;border-radius:10px;box-shadow:inset 0 0 0 1px rgba(127,232,220,.10);pointer-events:none;transition:box-shadow .12s}
.t:hover:after{box-shadow:inset 0 0 0 2px rgba(127,232,220,.6)}
.t:hover img{filter:brightness(1.1)}
.e{position:absolute;top:5px;right:5px;width:24px;height:24px;border-radius:12px;background:rgba(10,31,38,.78);display:flex;align-items:center;justify-content:center;opacity:0;transition:opacity .12s}
.t:hover .e,.e.on{opacity:1}
.e svg{width:14px;height:14px;display:block}
</style></head>
<body>
<div class="g"><div class="col"></div><div class="col"></div><div class="col"></div></div>
<script>
var cols = document.querySelectorAll('.col'), etoiles = [];
var ETOILE = '<svg viewBox="0 0 24 24"><path d="M12 2.8l2.8 5.7 6.3.9-4.55 4.43 1.07 6.27L12 17.13l-5.62 2.97 1.07-6.27L2.9 9.4l6.3-.9z" fill="REMPLI" stroke="#FFD166" stroke-width="2" stroke-linejoin="round"/></svg>';
function dessinEtoile(on) { return ETOILE.replace('REMPLI', on ? '#FFD166' : 'none'); }

// liste : [{ u: adresse de la vignette, w: largeur, h: hauteur, f: favori (0/1) }]
function afficher(liste) {
	var hauteurs = [0, 0, 0];
	etoiles = [];
	for (var c = 0; c < 3; c++) cols[c].innerHTML = '';
	window.scrollTo(0, 0);
	liste = liste || [];
	for (var i = 0; i < liste.length; i++) {
		var it = liste[i];
		var r = (it.w > 0 && it.h > 0) ? Math.min(2, Math.max(0.4, it.h / it.w)) : 0.75;
		var k = 0;
		if (hauteurs[1] < hauteurs[k]) k = 1;
		if (hauteurs[2] < hauteurs[k]) k = 2;
		hauteurs[k] += r;
		var t = document.createElement('div');
		t.className = 't';
		t.style.paddingBottom = (r * 100).toFixed(2) + '%';
		var im = document.createElement('img');
		im.loading = 'lazy';
		im.onload = function () { this.className = 'ok'; };
		im.src = it.u;
		t.appendChild(im);
		var e = document.createElement('div');
		e.className = it.f ? 'e on' : 'e';
		e.innerHTML = dessinEtoile(it.f);
		t.appendChild(e);
		etoiles[i] = e;
		(function (n, etoile) {
			t.onclick = function () { if (window.kvnchat) kvnchat.choisir(n); };
			etoile.onclick = function (ev) { ev.stopPropagation(); if (window.kvnchat) kvnchat.favori(n); };
		})(i, e);
		cols[k].appendChild(t);
	}
}

function marquer(i, on) {
	var e = etoiles[i];
	if (!e) return;
	e.className = on ? 'e on' : 'e';
	e.innerHTML = dessinEtoile(on);
}
</script>
</body></html>
]==]

