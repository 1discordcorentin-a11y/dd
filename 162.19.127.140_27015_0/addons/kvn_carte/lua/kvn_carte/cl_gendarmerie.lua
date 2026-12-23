-- oink.industries
-- lua source: addons/kvn_carte/lua/kvn_carte/cl_gendarmerie.lua

















local K = KvnCarte
K.GN = K.GN or {}


K.GN.Fond = { 229, 234, 241 }

local CSS = [==[
.carte.g-gn { background: #E5EAF1; }
.carte.g-gn .c-fond { background: linear-gradient(115deg, #E3E8EF 0%, #EEF1F5 46%, #DDE4EE 100%); }
.carte.g-gn .c-etiq { color: #4F6182; }
.carte.g-gn .c-titre { color: #14284F; }
.carte.g-gn .c-soustitre { color: #3A5080; }
.carte.g-gn .c-pays { border-color: #14284F; color: #14284F; }
.carte.g-gn .c-grille3 { grid-template-columns: minmax(0, 1fr); }
.carte.g-gn .c-grille3 > .c-champ + .c-champ { display: none; }
.carte.g-gn .c-grade { font-size: 16px; font-weight: 800; color: #1D4296; }
/* les zooms fractionnaires de la texture (1,65 en main, 0,94 et 0,66 à l'écran) arrondissent la ligne d'1 px : un pixel
   de marge, rendu par une marge négative (la grille ne bouge pas, rien n'est rogné) */
.carte.g-gn .c-val { padding-bottom: 1px; margin-bottom: -1px; }
.carte.g-gn .c-micro { color: rgba(20, 40, 79, 0.5); }
.carte.g-gn .c-entete::after { content: ''; position: absolute; left: 46px; top: 39px; width: 66px; height: 3px; border-radius: 1px;
	background: linear-gradient(90deg, #1F3B8C 0 33.4%, #FFFFFF 33.4% 66.6%, #C8313E 66.6%); box-shadow: 0 0 0 0.5px rgba(20, 40, 79, 0.35); }
.carte.g-gn .c-tampon-gn { position: absolute; left: 68px; top: 153px; width: 124px; height: 124px; transform: rotate(-14deg); opacity: 0.78; mix-blend-mode: multiply; pointer-events: none; }
.carte.g-gn .c-tampon-gn svg { display: block; }
.carte.g-gn .c-mention { position: absolute; left: 26px; right: 26px; top: 156px; font-size: 13px; font-weight: 500; line-height: 17px; color: #3A4A66; white-space: normal; max-height: 34px; overflow: hidden; }
]==]

local JS = [==[
var c = document.querySelector('.carte');
if (!c) return;
c.classList.add('g-gn');
var st = document.getElementById('kvngn');
if (!st) { st = document.createElement('style'); st.id = 'kvngn'; document.head.appendChild(st); }
st.textContent = CSS;
function q(s) { return c.querySelector(s); }
function txt(s, v) { var e = q(s); if (e) e.textContent = v == null ? '' : String(v); return e; }
function etiq(val, t) { var e = val && val.parentNode && val.parentNode.querySelector('.c-etiq'); if (e) e.innerHTML = t; }

/* Grenade maison (pas le logo officiel) : une boule pleine et, au-dessus, une masse de flammes à cinq langues qui
   ondulent, en un seul tracé fermé, plus une langue intérieure. f = flammes ; b = boule ; l = liseré.
   uni = une seule couleur, en silhouette pleine (film, tampon). */
function grenade(t, f, b, uni, l, large) {
	var feu = 'M13.4 26.5C11.2 23 10.4 18.6 11.3 13.8C12.6 16.6 13.8 17.8 15.2 18.2C14.2 14.2 14.6 9.8 16.4 6.4' +
		'C17.2 9.6 18.2 11.8 19.2 12.6C18.8 8.4 19.6 4.6 21.6 1.6C22.6 5.2 23.4 8.6 22.9 12.4C24.2 11.2 25.4 9.6 26 7.2' +
		'C27.4 10.4 27.4 13.6 26 16.6C27.4 16.2 28.4 15 29.2 13.4C29.8 18.4 28.8 23 26.6 26.5Z';
	var langue = 'M17.6 24C16.6 21.4 17.2 18.6 18.8 16.4C19 18.4 19.8 19.4 20.8 19.8C20.6 17.6 21.2 15.8 22.4 14.6C23.4 17.6 23.2 21.2 22.2 24Z';
	var s = '<svg width="' + t + '" height="' + t + '" viewBox="0 0 40 40" aria-hidden="true">';
	if (uni) {
		s += '<path d="' + feu + '" fill="' + f + '"/><circle cx="20" cy="30.5" r="7.3" fill="' + f + '"/>';
	} else {
		/* en-tête : la grenade remplit sa case comme l'étoile de la carte d'identité (flammes élargies, boule plus grosse) */
		var r = large ? 8.3 : 7, g0 = large ? '<g transform="translate(20 21) scale(1.08) translate(-20 -21)">' : '<g>';
		s += g0 + '<g' + (large ? ' transform="translate(20 0) scale(1.35 1) translate(-20 0)"' : '') + '>' +
			'<path d="' + feu + '" fill="' + f + '" stroke="' + l + '" stroke-width="0.9" stroke-linejoin="round"/>' +
			'<path d="' + langue + '" fill="' + b + '" opacity="0.9"/></g>' +
			'<circle cx="20" cy="30.5" r="' + r + '" fill="' + b + '" stroke="' + l + '" stroke-width="1.4"/>' +
			'<path d="M' + (20 - r * 0.52) + ' ' + (30.5 - r * 0.3) + 'A' + (r * 0.63) + ' ' + (r * 0.63) + ' 0 0 1 ' + (20 + r * 0.09) + ' ' + (30.5 - r * 0.66) + '" fill="none" stroke="#FFFFFF" stroke-width="1" stroke-linecap="round" opacity="0.8"/></g>';
	}
	return s + '</svg>';
}

/* Trame : argent au lieu du rose, bleu de la gendarmerie */
var ps = c.querySelectorAll('.c-trame path');
for (var i = 0; i < ps.length; i++) ps[i].setAttribute('stroke', i % 2 ? 'rgba(120,134,156,0.22)' : 'rgba(44,70,130,0.20)');
var cercles = ['rgba(120,134,156,0.16)', 'rgba(44,70,130,0.16)', 'rgba(120,134,156,0.14)'];
var cs = c.querySelectorAll('.c-trame circle');
for (i = 0; i < cs.length; i++) cs[i].setAttribute('stroke', cercles[i % 3]);

/* En-tête */
var em = q('.c-entete > svg');
if (em) em.outerHTML = grenade(34, '#2C4A8C', '#C6CEDA', 0, '#14284F', true).replace('<svg ', '<svg style="overflow:visible;transform:scale(1.15)" ');
txt('.c-titre', 'GENDARMERIE NATIONALE');
var so = q('.c-soustitre');
if (so) so.innerHTML = 'CARTE PROFESSIONNELLE <i>/ PROFESSIONAL CARD</i>';
/* La pastille garde « KAV » : la carte est délivrée par la République de Kaven, comme la MRZ et le micro-texte */

/* Champs du recto (nom et prénoms : ceux de la carte d'identité) */
var g = txt('.c-sexe', d.grade);
if (g) { g.classList.add('c-grade'); etiq(g, 'GRADE'); }
etiq(txt('.c-lieu', d.unite), 'UNITÉ');
etiq(txt('.c-numero', d.matricule), 'MATRICULE');
etiq(txt('.c-expir', d.validite), "VALIDE JUSQU'AU");

/* Tampon rond de la gendarmerie, à la place de celui de l'état civil (même place, même rotation, même mélange) */
if (d.face !== 'verso' && !q('.c-tampon-gn')) {
	var r = q('.c-recto');
	if (r) {
		var t = document.createElement('div');
		t.className = 'c-tampon-gn';
		t.innerHTML = '<svg width="124" height="124" viewBox="0 0 158 158" xmlns:xlink="http://www.w3.org/1999/xlink" aria-hidden="true">' +
			'<defs><filter id="gnEncre" x="0" y="0" width="1" height="1"><feTurbulence type="fractalNoise" baseFrequency="0.85" numOctaves="2" seed="11" result="b"/>' +
			'<feColorMatrix in="b" type="matrix" values="0 0 0 0 0  0 0 0 0 0  0 0 0 0 0  0 0 0 -1.7 1.85" result="m"/>' +
			'<feComposite in="SourceGraphic" in2="m" operator="in"/></filter>' +
			'<path id="gnHaut" d="M25.4 98.5A57 57 0 1 1 132.6 98.5"/><path id="gnBas" d="M14 79A65 65 0 0 0 144 79"/></defs>' +
			'<g filter="url(#gnEncre)" fill="none" stroke="#2A4686">' +
			'<circle cx="79" cy="79" r="75" stroke-width="2"/><circle cx="79" cy="79" r="70.5" stroke-width="0.9"/>' +
			'<circle cx="79" cy="79" r="47" stroke-width="1.3"/>' +
			'<g fill="#2A4686" stroke="none" font-family="Geist, sans-serif" font-weight="700" letter-spacing="1.4">' +
			'<text font-size="11" text-anchor="middle"><textPath href="#gnHaut" xlink:href="#gnHaut" startOffset="50%">GENDARMERIE NATIONALE</textPath></text>' +
			'<text font-size="11" text-anchor="middle"><textPath href="#gnBas" xlink:href="#gnBas" startOffset="50%">ROCKFORD</textPath></text>' +
			'<circle cx="28.7" cy="111.7" r="1.8"/><circle cx="129.3" cy="111.7" r="1.8"/></g>' +
			'<g transform="translate(55 53)">' + grenade(48, '#2A4686', '', 1).replace('<svg ', '<svg x="0" y="0" ') + '</g>' +
			'</g></svg>';
		r.appendChild(t);
	}
}

/* Film holographique : la grenade à la place de l'étoile (le film 3D, lui, garde l'étoile de l'État) */
var ho = q('.c-holo svg');
if (ho) ho.outerHTML = grenade(58, 'rgba(255,255,255,0.88)', '', 1);
txt('.c-micro', new Array(6).join('GENDARMERIE NATIONALE · RÉPUBLIQUE DE KAVEN · ') + 'GENDARMERIE NATIONALE');
var micro = q('.c-micro');
if (micro) micro.style.overflow = 'visible';

/* Verso */
etiq(txt('.c-adresse', d.affectation), 'AFFECTATION');
var dl = txt('.c-taille', d.delivree);
if (dl) { dl.classList.add('c-mono'); etiq(dl, 'DÉLIVRÉE LE'); }
etiq(txt('.c-delivree', d.numero), 'N° DE LA CARTE');
etiq(txt('.c-autorite', d.autorite), 'AUTORITÉ');
var vc = q('.c-verso-champs');
if (vc && !q('.c-mention')) {
	var mn = document.createElement('div');
	mn.className = 'c-mention';
	mn.textContent = "Les autorités civiles et militaires sont invitées à prêter aide et assistance au titulaire de la présente carte dans l'exercice de ses fonctions.";
	vc.parentNode.appendChild(mn);
}
/* Une valeur trop longue pour sa ligne (repli sans kvn_perso, titre du chef, unité réglée plus longue) : resserrée,
   jamais coupée. Mesurée une fois les polices chargées ; la copie de la page attend 0,3 s après « carte_prete ». */
function ajuster() {
	/* micro-texte : on retire des mentions entières tant qu'il dépasse, il finit donc toujours sur un mot entier */
	var mi = q('.c-micro');
	if (mi && mi.offsetParent) {
		var bouts = mi.textContent.split(' · ');
		while (bouts.length > 1 && mi.scrollWidth > mi.clientWidth) { bouts.pop(); mi.textContent = bouts.join(' · '); }
		var rg = document.createRange();
		rg.selectNodeContents(mi);
		var zoom = mi.getBoundingClientRect().width / mi.clientWidth || 1;
		var reste = mi.clientWidth - rg.getBoundingClientRect().width / zoom - 1, espaces = mi.textContent.split(' ').length - 1;
		if (reste > 0 && espaces > 0) mi.style.wordSpacing = (reste / espaces) + 'px';
	}
	['.c-nom', '.c-prenoms', '.c-sexe', '.c-lieu', '.c-adresse', '.c-autorite'].forEach(function (s) {
		var e = q(s);
		if (!e || !e.offsetParent) return;
		var t = parseFloat(getComputedStyle(e).fontSize) || 15, min = t * 0.7;
		while (e.scrollWidth > e.clientWidth + 0.5 && t > min) {
			t -= 0.5;
			e.style.fontSize = t + 'px';
			e.style.letterSpacing = '0px';
		}
	});
}
if (document.fonts && document.fonts.ready) document.fonts.ready.then(ajuster); else ajuster();

var P = window.Presse;
if (P && P.mrz) {
	var l = P.mrz({ numero: d.numero, naissance: d.naissance, expiration: d.validite, sexe: d.sexe, nom: d.nom, prenoms: d.prenoms });
	txt('.c-mrz1', String(l[0]).replace(/^IDKAV/, 'CPKAV'));
	txt('.c-mrz2', l[1]);
	txt('.c-mrz3', l[2]);
}
]==]


local function chaineJS(s)
	s = string.gsub(s, "\\", "\\\\")
	s = string.gsub(s, "'", "\\'")
	s = string.gsub(s, "\r", "")
	s = string.gsub(s, "\n", " ")
	return s
end

local CODE = "(function(d){var CSS='" .. chaineJS(CSS) .. "';" .. JS .. "})(d);"


function K.GN.Code() return CODE end

