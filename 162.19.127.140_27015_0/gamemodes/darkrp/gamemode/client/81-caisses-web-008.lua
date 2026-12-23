-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/81-caisses-web-008.lua

KAVEN = KAVEN or {}
KAVEN.CaissesWeb = KAVEN.CaissesWeb or {}
KAVEN.CaissesWeb[8] = [==[

	var BRAISES = ['#FFD23F', '#FF8A1F', '#FFF1C2', '#FF5A2A'];
	F.braises = function (n, zone, res) {
		if (!hote) return;
		var e, z = zone || FEN;
		if (zone) { e = toile(zone.x, zone.y, zone.l, zone.h, res || 0.5); effets.push(e); z = { x: e.x, y: e.y, l: zone.l, h: zone.h }; }
		else e = zoneFete();
		for (var i = 0; i < n; i++) {
			e.parts.push({ genre: 'braise', x: hasard(z.x + z.l * 0.08, z.x + z.l * 0.92), y: hasard(z.y + z.h * 0.5, z.y + z.h), vx: hasard(-30, 30), vy: -hasard(50, 190),
				g: -26, frein: 0.992, vie: hasard(1.1, 2.5), fondu: 0.7, l: hasard(1.8, 4.2), sc: hasard(9, 22), c: BRAISES[i % BRAISES.length] });
		}
		relancer();
	};
	F.vider = function () {
		effets.forEach(function (e) { if (e.cv.parentNode) e.cv.parentNode.removeChild(e.cv); });
		effets = [];
	};
	return F;
})();
</script>
<script>

(function () {
	'use strict';
	var K = window.KavenCaisses = {};

	
	
	var PAL = {
		S: { nom: 'Secret', NOM: 'SECRET', c: '#FF3B3B', rgb: '255,59,59', titre: '#FFE4D8', ombre: '#6B0A12', chip: 'linear-gradient(180deg,#FF8571,#FF3B3B 55%,#D4182C)', chipC: '#2B0005', rang: -1 },
		M: { nom: 'Mythique', NOM: 'MYTHIQUE', c: '#FFD166', rgb: '255,209,102', titre: '#FFE29A', ombre: '#5C4100', chip: 'linear-gradient(180deg,#FFE7A6,#FFD166 60%,#EBAF35)', chipC: '#3A2600', rang: 0 },
		L: { nom: 'Légendaire', NOM: 'LÉGENDAIRE', c: '#FF8A4C', rgb: '255,138,76', titre: '#FFE0CC', ombre: '#7A3210', chip: 'linear-gradient(180deg,#FFB48A,#FF8A4C)', chipC: '#2E1200', rang: 1 },
		E: { nom: 'Épique', NOM: 'ÉPIQUE', c: '#B78CF2', rgb: '183,140,242', titre: '#EADCFC', ombre: '#3E2266', chip: 'linear-gradient(180deg,#D3B8F7,#B78CF2)', chipC: '#1F0E3A', rang: 2 },
		R: { nom: 'Rare', NOM: 'RARE', c: '#4EA8F0', rgb: '78,168,240', titre: '#DCEEFC', ombre: '#123E66', chip: 'linear-gradient(180deg,#9CCBF5,#4EA8F0)', chipC: '#062037', rang: 3 },
		C: { nom: 'Commun', NOM: 'COMMUN', c: '#8FA9B0', rgb: '143,169,176', titre: '#F4F7F3', ombre: '#0A1F26', chip: 'linear-gradient(180deg,#C2D2D6,#8FA9B0)', chipC: '#0A1F26', rang: 4 }
	};
	
	var ORDRE = ['S', 'M', 'L', 'E', 'R', 'C'];
	function pal(p) { return PAL[p] || PAL.C; }
	var MULTS = [1, 3, 5, 10];
	var ARMES = ['AK-47', 'AWP', 'M4A4', 'M4A1-S', 'Desert Eagle', 'Glock-18', 'USP-S', 'MAC-10', 'MP9', 'XM1014', 'Nova', 'Sawed-Off'];

	var S = {
		cat: null, cfg: { images: '', son: true, rapide: false, majeur: false, nom: '' },
		cles: {}, argent: 0, objets: [], restants: {}, jour: { etat: 'attente', serie: 0, reste: 0 }, fil: [],
		
		
		
		vue: 'liste', sel: 0, selCle: 0, pack: 0, mult: 1, arme: 'AWP', skinSel: null, modeCles: 'kristaux', nbDollars: 1,
		phase: null, lots: [], attente: false, fete: false,
		marche: { liste: [], page: 0, tri: 1, palier: '', texte: '', miennes: false, suite: false, charge: false }, modale: null,
		contrat: { palier: 'C', choix: [] },
		
		
		borne: null, unclic: null, unclicEnCours: null, erreurUc: null, oublier: false, villeAttente: false,
		
		
		cl: { page: 0, texte: '', liste: null, moi: null, sel: null, selLigne: null, colls: {}, nColls: 0, filtre: '', versMoi: false },
		
		
		credits: null
	};
	var minuteurs = [], rafs = [], anims = [];
	K._S = S;
	K._essai = function () { return { scenario: scenario, manque: manque }; };   

	 
	function $(s) { return document.querySelector(s); }
	function esc(t) { return String(t == null ? '' : t).replace(/[&<>"']/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]; }); }
	function argent(n) { return String(Math.round(n || 0)).replace(/\B(?=(\d{3})+(?!\d))/g, ' ') + ' $'; }
	function nombre(n) { return String(Math.round(n || 0)).replace(/\B(?=(\d{3})+(?!\d))/g, ' '); }
	

	function creditsTxt(n) { return nombre(n) + (Math.round(n || 0) > 1 ? ' Kristaux' : ' Kristal'); }
	var FACETTES = [['100,8 40,62 78,74', '#B6F7EF'], ['100,8 78,74 122,74', '#74ECE1'], ['100,8 122,74 160,62', '#33BFB4'],
		['40,62 78,74 78,166 40,178', '#5FE6D9'], ['78,74 122,74 122,166 78,166', '#2ED0C3'], ['122,74 160,62 160,178 122,166', '#159C93'],
		['100,232 40,178 78,166', '#34CDC1'], ['100,232 78,166 122,166', '#1AA89E'], ['100,232 122,166 160,178', '#0E7F78']];
	function kristal(t) {
		t = t || 16;
		return '<svg class="kristal" width="' + Math.round(t * 200 / 240) + '" height="' + t + '" viewBox="0 0 200 240"><g transform="rotate(9 100 120)">' +
			'<polygon points="100,8 160,62 160,178 100,232 40,178 40,62" fill="#0A1F26" stroke="#0A1F26" stroke-width="14" stroke-linejoin="round"/>' +
			FACETTES.map(function (f) { return '<polygon points="' + f[0] + '" fill="' + f[1] + '"/>'; }).join('') +
			'<circle cx="100" cy="120" r="40" fill="#FFD166" stroke="#0A1F26" stroke-width="8"/><circle cx="94" cy="114" r="20" fill="#FFECAA"/></g></svg>';
	}
	
	function prixK(n, t) { return '<span class="pk">' + kristal(t || 15) + nombre(n) + '</span>'; }
	function plus(ms, f) { var id = setTimeout(f, ms); minuteurs.push(id); return id; }
	function arreterTout() { minuteurs.forEach(clearTimeout); minuteurs = []; rafs.forEach(cancelAnimationFrame); rafs = []; anims.forEach(function (a) { a.cancel(); }); anims = []; }
	function imgSkin(id) { return S.cfg.images + 'n/s/' + id + '.webp'; }

	

	var ESSAIS_IMAGE = [800, 2500, 7000];
	function relancerImage(im, n) {
		var base = (im.getAttribute('data-src0') || im.getAttribute('src') || '').replace(/[?&]r=\d+$/, '');
		if (!base || base.indexOf('data:') === 0) return;
		im.setAttribute('data-src0', base);
		im.setAttribute('data-essai', n);
		im.src = base + (base.indexOf('?') < 0 ? '?' : '&') + 'r=' + n + '' + (Date.now() % 100000);
	}
	document.addEventListener('error', function (e) {
		var im = e.target;
		
		if (im && im.tagName === 'VIDEO' && im.classList.contains('clip')) {
			var vid = im.getAttribute('data-id');
			
			if (im.classList.contains('survol')) { finSurvolClip(); }
			else if (im.parentNode && im.parentNode.classList.contains('clip-cadre')) { im.parentNode.outerHTML = '<img class="im" src="' + imgHd(vid) + '">'; }
			S.sansVideo = S.sansVideo || {};
			if (vid && !S.sansVideo[vid]) { S.sansVideo[vid] = true; if (S.modale && S.modale.genre === 'apercu' && S.modale.id === vid) { modale(apercuHtml(vid), 'apercu'); peindre($('#modale')); } }
			return;
		}
		if (!im || im.tagName !== 'IMG') return;
		var n = +(im.getAttribute('data-essai') || 0), src = im.getAttribute('src') || '';
		if (src.indexOf('/xl/') >= 0) { im.removeAttribute('data-src0'); im.src = src.replace('/xl/', '/c/').replace(/[?&]r=\d+$/, ''); return; }
		if (n >= ESSAIS_IMAGE.length) return;
		setTimeout(function () { if (im.isConnected) relancerImage(im, n + 1); }, ESSAIS_IMAGE[n]);
	}, true);
	function reparerImages() {
		var l = document.images;
		for (var i = 0; i < l.length; i++) {
			var im = l[i];
			if (im.complete && im.naturalWidth === 0 && (im.getAttribute('src') || '').indexOf('data:') !== 0) relancerImage(im, 1);
		}
	}
	
	function imgCaisse(id) { return S.cfg.images + (/^black_friday/.test(id) ? 'c/' + id : 'n/c/' + id + '_s') + '.webp'; }
	
	
	function imgHd(id) { return S.cfg.images + 'n/h/' + id + '.webp'; }
	
	
	
	
	function enGrand() { return (K.zoom || 1) > 1.05; }
	function imgGain(id) { return imgHd(id); }
	function imgCaisseXl(id) { return S.cfg.images + (/^black_friday/.test(id) ? 'xl/' : 'n/c/') + id + '.webp'; }
	function caisse(i) { return S.cat.caisses[i]; }
	function caisseId(id) { for (var i = 0; i < S.cat.caisses.length; i++) if (S.cat.caisses[i].id === id) return i; return -1; }
	function skin(id) { return S.cat.skins[id] || { arme: '?', nom: id }; }
	

	var GANTS = 'Gants';
	function estGant(id) { var s = S.cat.skins[id]; return !!s && (s.gant === true || s.arme === GANTS); }
	function quoi(id) { var s = skin(id); return estGant(id) ? s.famille || GANTS : estCosm(id) ? 'Cosmétique' : s.arme; }
	
	function quoiCourt(id) { return estGant(id) ? quoi(id).replace(/ Gloves$/, '') : quoi(id); }
	
	function nomComplet(id) { return estCosm(id) ? skin(id).nom : quoi(id) + ' | ' + skin(id).nom; }
	
	function caisseGants(c) { return !!c && c.objets.length > 0 && c.objets.every(function (o) { return estGant(o.id); }); }
	
	
	var ARGUMENT_GANTS = 'Des vrais gants de CS:GO, sur tes mains et vus par toute la ville';
	

	var COSM = 'Cosmétiques';
	function estCosm(id) { var s = S.cat.skins[id]; return !!s && !!s.cosm; }
	function portable(id) { return estGant(id) || estCosm(id); }
	function caisseCosm(c) { return !!c && c.objets.length > 0 && c.objets.every(function (o) { return estCosm(o.id); }); }
	function iCosm() { for (var i = 0; i < S.cat.caisses.length; i++) if (caisseCosm(S.cat.caisses[i])) return i; return -1; }
	function nbCles(i) { return S.cles[caisse(i).id] || 0; }
	function totalCles() { var t = 0; for (var k in S.cles) t += S.cles[k] || 0; return t; }
	
	function depuis(ts) {
		var s = Math.max(0, Date.now() / 1000 - (S.horloge || 0) - ts), m = Math.floor(s / 60);
		if (m < 1) return "à l'instant";
		if (m < 60) return 'il y a ' + m + ' min';
		var h = Math.floor(m / 60);
		return h < 24 ? 'il y a ' + h + ' h' : 'il y a ' + Math.floor(h / 24) + ' j';
	}
	

	function heureServeur() { return Date.now() / 1000 - (S.horloge || 0); }
	

	function promoK() { var p = S.cat && S.cat.promo, t = heureServeur(); return p && p.r > 0 && t >= p.debut && t < p.fin ? p : null; }
	function enPromoK(v) {
		var p = promoK();
		if (!p || v <= 0) return v;
		var brut = v * (100 - p.r) / 100, pas = brut >= 100 ? 10 : brut >= 20 ? 5 : 1;
		return Math.max(1, Math.floor(brut / pas + 1e-9) * pas);
	}
	

	function enPromoD(v) { var p = promoK(); return p && v > 0 ? Math.floor(v * (100 - p.r) / 100 / 5000 + 1e-6) * 5000 : v; }
	function promoCles(cat) {
		if (!cat || !cat.promo) return;
		function brancher(o) {
			if (!o || typeof o.k !== 'number') return;
			var plein = o.k;
			Object.defineProperty(o, 'kPlein', { value: plein, enumerable: false });
			Object.defineProperty(o, 'k', { get: function () { return enPromoK(plein); }, enumerable: true, configurable: true });
		}
		function brancherD(c) {
			if (!c || typeof c.dollars !== 'number') return;
			var plein = c.dollars;
			Object.defineProperty(c, 'dollars', { get: function () { return enPromoD(plein); }, enumerable: true, configurable: true });
		}
		(cat.caisses || []).forEach(function (c) { brancher(c); brancherD(c); (c.packs || []).forEach(brancher); });
	}
	
	
	function barrePromo(q) { return promoK() && q.kPlein > q.k ? q.kPlein : 0; }
	function pctPromo(q) { var p = promoK(); return p ? p.r : Math.round((1 - q.k / q.kPlein) * 100); }
	
	
	function moment(c) { var e = c && c.evenement; if (!e) return null; var t = heureServeur(); return t < e.debut ? (e.sansAvant ? 'pendant' : 'avant') : t <= e.fin ? 'pendant' : 'apres'; }
	
	function enVente(c) { if (c && c.retiree) return false; var m = moment(c); return !m || m === 'pendant'; }
	
	function nouvelle(c) { return !!(c && c.nouvelle && heureServeur() < c.nouvelle); }
	
	function iEvt() { for (var k = 0; k < S.cat.caisses.length; k++) if (S.cat.caisses[k].evenement && moment(S.cat.caisses[k]) !== 'apres') return k; for (var i = 0; i < S.cat.caisses.length; i++) { var c = S.cat.caisses[i]; if (c.evenement && (moment(c) !== 'apres' || nbCles(i) > 0)) return i; } return -1; }
	
	function ordinaires(aVendre) { var l = []; S.cat.caisses.forEach(function (c, i) { if (!c.evenement && (!c.retiree || (!aVendre && nbCles(i) > 0))) l.push(i); }); return l; }
	function premiere() { var l = ordinaires(); return l.length ? l[0] : 0; }
	function deux(n) { return (n < 10 ? '0' : '') + n; }
	
	function reste(ts) { var s = Math.max(0, Math.ceil(ts - heureServeur())); return { j: Math.floor(s / 86400), h: Math.floor(s % 86400 / 3600), m: Math.floor(s % 3600 / 60), s: s % 60, total: s }; }
	
	function resteTxt(r) { return r.j ? r.j + ' j ' + deux(r.h) + ' h ' + deux(r.m) + ' min' : r.h ? r.h + ' h ' + deux(r.m) + ' min ' + deux(r.s) + ' s' : r.m + ' min ' + deux(r.s) + ' s'; }
	
	
	function rebours(ts, forme) {
		var r = reste(ts);
		if (forme !== 'cases') return '<span class="rebours-t" data-rebours="' + ts + '">' + resteTxt(r) + '</span>';
		return '<span class="rebours" data-rebours="' + ts + '" data-forme="cases">' +
			'<span class="u' + (r.j ? '' : ' cache') + '"><b data-u="j">' + r.j + '</b><i>J</i></span><span class="u' + (r.j || r.h ? '' : ' cache') + '"><b data-u="h">' + deux(r.h) + '</b><i>H</i></span>' +
			'<span class="u"><b data-u="m">' + deux(r.m) + '</b><i>MIN</i></span><span class="u s"><b data-u="s">' + deux(r.s) + '</b><i>S</i></span></span>';
	}
	function majRebours(el) {
		var r = reste(+el.getAttribute('data-rebours'));
		if (el.getAttribute('data-forme') !== 'cases') { var t = resteTxt(r); if (el.textContent !== t) el.textContent = t; return r; }
		[['j', String(r.j)], ['h', deux(r.h)], ['m', deux(r.m)], ['s', deux(r.s)]].forEach(function (u) {
			var b = el.querySelector('[data-u="' + u[0] + '"]');
			if (b && b.textContent !== u[1]) b.textContent = u[1];
		});
		var j = el.firstElementChild, h = j && j.nextElementSibling;
		if (j && j.classList.contains('cache') !== !r.j) j.classList.toggle('cache', !r.j);
		if (h && h.classList.contains('cache') !== !(r.j || r.h)) h.classList.toggle('cache', !(r.j || r.h));
		return r;
	}
	
	
	var JOURS = ['dimanche', 'lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi', 'samedi'];
	function paris(ts) {
		var an = new Date(ts * 1000).getUTCFullYear();
		function dernierDimanche(mois) { var d = new Date(Date.UTC(an, mois + 1, 0)); return Date.UTC(an, mois, d.getUTCDate() - d.getUTCDay(), 1) / 1000; }
		return new Date((ts + (ts >= dernierDimanche(2) && ts < dernierDimanche(9) ? 7200 : 3600)) * 1000);
	}
	
	function quand(ts) {
		var d = paris(ts), n = paris(heureServeur());
		var jd = Math.floor(d.getTime() / 86400000), jn = Math.floor(n.getTime() / 86400000);
		var jour = jd === jn ? "aujourd'hui" : jd === jn + 1 ? 'demain' : JOURS[d.getUTCDay()];
		return jour + ' à ' + d.getUTCHours() + ' h' + (d.getUTCMinutes() ? ' ' + deux(d.getUTCMinutes()) : '');
	}
	
	function editionTxt(c) { return String(c.evenement.edition || '').toLowerCase().replace(/(^|[\s-])([a-zà-ÿ])/g, function (m, a, b) { return a + b.toUpperCase(); }); }
	function exclusivite(c) { return 'Exclusivité ' + (c.evenement.exclusivite || editionTxt(c) + ' ' + paris(c.evenement.debut).getUTCFullYear()); }
	
	
	
	function noel(c) { return !!c && c.id === 'noel'; }
	function skinNoel(id) { return /_noel$/.test(id || ''); }
	function imgNoel(q) { return S.cfg.images + 'n/c/noel_' + q + '.webp'; }
	function secretsDe(c) { return c.objets.filter(function (o) { return o.p === 'S'; }); }
	function secretDe(c) { for (var i = 0; i < c.objets.length; i++) if (c.objets[i].p === 'S') return c.objets[i]; return null; }
	function restantsDe(id) { var tot = S.cat.series[id] || 0; return S.restants[id] != null ? S.restants[id] : tot; }

	
	
	
	
	
	
	
	
	
	
	
	
	
	
	function jauge(i, avecTexte) {
		var b = '', prix = [];
		
		
		ordinaires(true).forEach(function (j) { if (prix.indexOf(caisse(j).prix) < 0) prix.push(caisse(j).prix); });
		var rang = prix.filter(function (p) { return p < caisse(i).prix; }).length;
		var sansM = !caisse(i).objets.some(function (o) { return o.p === 'M'; });
		for (var k = 0; k < prix.length; k++) b += '<i class="' + (k <= rang ? 'on' : '') + '"></i>';
		return '<span class="jauge">' + (avecTexte ? '<em>Chance d’avoir un ' + (sansM ? 'Légendaire' : 'Mythique') + '</em>' : '') + '<span class="barres">' + b + '</span></span>';
	}
	
	
	function eclatsHtml(n, plus) {
		var e = S.cat.eclats || { cle: 100 }, part = Math.max(0, Math.min(1, (n || 0) / e.cle));
		return '<span class="eclats"><span class="t">' + etoile(14, '#7FE8DC') + 'Clé offerte</span><span class="barre-e"><i style="transform:scaleX(' + part.toFixed(3) + ')"></i></span>' +
			'<span class="v"><b>' + (n || 0) + '</b>/' + e.cle + '</span>' + (plus ? '<span class="plus">+' + plus + ' par clé</span>' : '') + '</span>';
	}
	
	function animerEclats(racine) {
		var d = S.dernierEclats, el = racine && racine.querySelector('.eclats');
		if (!d || !el) return;
		S.dernierEclats = null;
		var e = S.cat.eclats || { cle: 100 }, fill = el.querySelector('.barre-e i'), v = el.querySelector('.v b');
		var cible = Math.min(e.cle, d.avant + d.gagnes);
		el.classList.add('monte');
		fill.style.transform = 'scaleX(' + (cible / e.cle).toFixed(3) + ')';
		var t0 = null, de = d.avant;
		var compte = function (t) {
			if (t0 === null) t0 = t;
			var u = Math.min(1, (t - t0) / 700);
			v.textContent = Math.round(de + (cible - de) * u);
			if (u < 1) rafs.push(requestAnimationFrame(compte));
		};
		rafs.push(requestAnimationFrame(compte));
		if (d.offertes > 0) {
			plus(760, function () {
				el.classList.add('plein');
				el.querySelector('.t').innerHTML = etoile(14, '#3A2600') + (d.offertes > 1 ? d.offertes + ' clés offertes !' : 'Clé offerte !');
				Son.piece();
				voler(el);
				if (S.clesDifferees) { var k = S.clesDifferees; S.clesDifferees = null; K.toast('+' + cleTxt(k.nombre) + ' ' + k.nom, 'or'); }
			});
			plus(2300, function () {
				el.classList.remove('plein');
				el.classList.add('repart');
				el.querySelector('.t').innerHTML = etoile(14, '#7FE8DC') + 'Clé offerte';
				fill.style.transform = 'scaleX(' + (d.apres / e.cle).toFixed(3) + ')';
				v.textContent = d.apres;
			});
		}
	}
	function cleTxt(n) { return n + (n > 1 ? ' clés' : ' clé'); }
	
	function packsDe(c) { return c.packs || [{ n: 1, r: 0, prix: c.prix, k: c.k }]; }
	
	
	
	function premierDouble(c) { return !!S.premierAchat && !c.evenement; }
	
	
	function bonus(p) { return (S.cat.bonus && S.cat.bonus[p]) || 0; }
	function bonusTxt(p) { return '+' + bonus(p) + ' %'; }
	
	
	
	
	
	function bonusDe(id, p) { return portable(id) ? 0 : bonus(p); }
	function bonusMax(c) { var m = 0; c.objets.forEach(function (o) { m = Math.max(m, bonusDe(o.id, o.p)); }); return m; }
	
	function fourchette(c) { var ie = iEvt(), haut = c ? bonusMax(c) : Math.max(bonus('M'), ie >= 0 ? bonusMax(caisse(ie)) : 0); return '+' + bonus('C') + ' à +' + haut + ' %'; }
	
	
	
	
	function recul(p) { return (S.cat.recul && S.cat.recul[p]) || 0; }
	function reculTxt(p) { return '-' + recul(p) + ' %'; }
	function reculDe(id, p) { return estGant(id) ? recul(p) : 0; }
	function reculMax(c) { var m = 0; c.objets.forEach(function (o) { m = Math.max(m, reculDe(o.id, o.p)); }); return m; }
	function fourchetteRecul(c) { return '-' + recul('C') + ' à -' + reculMax(c) + ' %'; }
	
	function avantage(id, p) { return bonusDe(id, p) ? bonusTxt(p) + ' de dégâts' : reculDe(id, p) ? reculTxt(p) + ' de recul' : ''; }
	
	function avantageCourt(id, p) { return bonusDe(id, p) ? bonusTxt(p) : reculDe(id, p) ? reculTxt(p) : ''; }
	
	function laMoinsChere() { var m = caisse(premiere()); S.cat.caisses.forEach(function (c) { if (!c.evenement && !c.retiree && c.prix < m.prix) m = c; }); return m.id; }
	var BADGE_MOINS = '<span class="badge-moins"><span class="ruban moins">LA MOINS CHÈRE</span></span>';
	function possede(id) { for (var i = 0; i < S.objets.length; i++) if (S.objets[i].ref === id) return true; return false; }
	function copies(id) { return S.objets.filter(function (o) { return o.ref === id; }); }
	function nbUniques() { var v = {}, n = 0; S.objets.forEach(function (o) { if (!v[o.ref]) { v[o.ref] = 1; n++; } }); return n; }
	
	
	
	
	
	function seMontre(id) { return possede(id) || !!S.cat.skins[id].niveau || caisseDe(id) >= 0; }
	function nbSkins() { return Object.keys(S.cat.skins).filter(seMontre).length; }
	function ouSortir(id) { for (var i = 0; i < S.cat.caisses.length; i++) { var c = S.cat.caisses[i]; for (var j = 0; j < c.objets.length; j++) if (c.objets[j].id === id && !c.objets[j].invite) return i; } for (i = 0; i < S.cat.caisses.length; i++) { c = S.cat.caisses[i]; if (c.evenement) continue; for (j = 0; j < c.objets.length; j++) if (c.objets[j].id === id) return i; } return premiere(); }
	function envoyer(action, data) {
		var json = JSON.stringify(data || {});
		if (window.kaven && typeof window.kaven[action] === 'function') window.kaven[action](json);
		else if (K.mock) K.mock(action, data || {});
	}

	 
	var VINGT = '100,0 120.2,24.7 150,13.4 155.2,44.8 186.6,50 175.3,79.8 200,100 175.3,120.2 186.6,150 155.2,155.2 150,186.6 120.2,175.3 100,200 79.8,175.3 50,186.6 44.8,155.2 13.4,150 24.7,120.2 0,100 24.7,79.8 13.4,50 44.8,44.8 50,13.4 79.8,24.7';
	var SEIZE = '100,0 127.6,33.5 170.7,29.3 166.5,72.4 200,100 166.5,127.6 170.7,170.7 127.6,166.5 100,200 72.4,166.5 29.3,170.7 33.5,127.6 0,100 33.5,72.4 29.3,29.3 72.4,33.5';
	var SCEAU = '<svg width="44" height="44" viewBox="-14 -14 228 228"><polygon points="' + VINGT + '" fill="#22C9BE" stroke="#0A1F26" stroke-width="12" stroke-linejoin="round"/><text x="100" y="134" text-anchor="middle" font-family="Titan One" font-size="104" fill="#F4F7F3" stroke="#0A1F26" stroke-width="12" paint-order="stroke">K</text><g transform="translate(150,-10) scale(.3)"><polygon points="' + SEIZE + '" fill="#FFD166" stroke="#0A1F26" stroke-width="20" stroke-linejoin="round"/></g></svg>';
	function etoile(t, c) { return '<svg width="' + t + '" height="' + t + '" viewBox="0 0 200 200"><polygon points="' + SEIZE + '" fill="' + (c || '#FFD166') + '"/></svg>'; }
	
	
	function rubis(t, plat) {
		t = t || 14;
		if (plat) return '<svg class="rubis" width="' + t + '" height="' + t + '" viewBox="0 0 200 200"><polygon points="100,8 188,84 100,192 12,84" fill="' + plat + '"/></svg>';
		return '<svg class="rubis" width="' + t + '" height="' + t + '" viewBox="0 0 200 200"><polygon points="100,8 188,84 100,192 12,84" fill="#2B0005" stroke="#2B0005" stroke-width="14" stroke-linejoin="round"/>' +
			'<polygon points="100,8 12,84 58,84" fill="#FF7A6A"/><polygon points="100,8 58,84 100,84" fill="#FFC2B4"/><polygon points="100,8 100,84 142,84" fill="#FF7A6A"/><polygon points="100,8 142,84 188,84" fill="#E22A36"/>' +
			'<polygon points="12,84 58,84 100,192" fill="#E22A36"/><polygon points="58,84 142,84 100,192" fill="#FF4B48"/><polygon points="142,84 188,84 100,192" fill="#A50E21"/></svg>';
	}
	
	function sceauPalier(p, t, c) { return p === 'S' ? rubis(t, c) : p === 'M' ? etoile(t, c) : ''; }
	
	
	
	function feuTxt(t, cls, or) { if (or) cls = (cls ? cls + ' ' : '') + 'givre'; return '<kv-feu' + (cls ? ' class="' + cls + '"' : '') + '><kv-o>' + esc(t) + '</kv-o><kv-t>' + esc(t) + '</kv-t></kv-feu>'; }
	

	function feu(c, cls) { if (noel(c)) return '<span class="nuit" style="background-image:url(' + imgNoel('scene') + ')"></span>'; return '<span class="feu' + (cls ? ' ' + cls : '') + '" style="background-image:url(' + imgCaisse(c.id + '_feu') + ')"></span>'; }
	function ico(nom, t, ep) {
		t = t || 16; ep = ep || 2.4;
		var p = {
			cle: '<circle cx="8" cy="15" r="4.2"/><path d="M11 12 20 3"/><path d="M16.5 6.5 19 9"/><path d="M14 9l2 2"/>',
			pieces: '<ellipse cx="12" cy="6.5" rx="7" ry="3"/><path d="M5 6.5v5c0 1.7 3.1 3 7 3s7-1.3 7-3v-5"/><path d="M5 11.5v5c0 1.7 3.1 3 7 3s7-1.3 7-3v-5"/>',
			droite: '<path d="M9 6l6 6-6 6"/>', gauche: '<path d="M15 18l-6-6 6-6"/>', ok: '<path d="M5 12.5l4.5 4.5L19 7.5"/>',
			croix: '<path d="M6 6l12 12M18 6 6 18"/>', voix: '<path d="M3 10v4h3l6 4V6L6 10z"/><path d="M16 9a4 4 0 0 1 0 6"/><path d="M19 6.5a8 8 0 0 1 0 11"/>',
			muet: '<path d="M3 10v4h3l6 4V6L6 10z"/><path d="M16 9.5l5 5M21 9.5l-5 5"/>',
			viseur: '<circle cx="12" cy="12" r="7"/><circle cx="12" cy="12" r="1.6"/><path d="M12 2v4M12 18v4M2 12h4M18 12h4"/>', oeil: '<path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/>',
			ecran: '<rect x="3" y="4" width="18" height="12" rx="2"/><path d="M8 20h8M12 16v4"/>', tel: '<rect x="6" y="2.5" width="12" height="19" rx="2.5"/><path d="M10.5 18.5h3"/>',
			cadenas: '<rect x="5" y="11" width="14" height="9.5" rx="2.2"/><path d="M8.2 11V8a3.8 3.8 0 0 1 7.6 0v3"/>', loupe: '<circle cx="10.5" cy="10.5" r="6.5"/><path d="M15.5 15.5 20.5 20.5"/>', niveau: '<path d="M6 12l6-6 6 6"/><path d="M6 19l6-6 6 6"/>', sablier: '<path d="M7 3h10M7 21h10M8 3v3.5c0 2 4 3.5 4 5.5s-4 3.5-4 5.5V21M16 3v3.5c0 2-4 3.5-4 5.5s4 3.5 4 5.5V21"/>',
			
			tourne: '<path d="M20 12a8 8 0 1 1-2.6-5.9"/><path d="M20 4v4.5h-4.5"/>',
			
			gant: '<path d="M18 11V6a2 2 0 0 0-4 0"/><path d="M14 10V4a2 2 0 0 0-4 0v2"/><path d="M10 10.5V6a2 2 0 0 0-4 0v8"/><path d="M18 8a2 2 0 1 1 4 0v6a8 8 0 0 1-8 8h-2c-2.8 0-4.5-.86-6-2.34l-3.6-3.6a2 2 0 0 1 2.83-2.82L7 15"/>'
		}[nom];
		return '<svg width="' + t + '" height="' + t + '" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="' + ep + '" stroke-linecap="round" stroke-linejoin="round">' + p + '</svg>';
	}
	
	
	
	var toiles = {};
	function toileRayons(rgb, a, large) {
		var cle = rgb + '|' + a + '|' + (large ? 1 : 0);
		if (toiles[cle]) return toiles[cle];
		var T = 640, R = T / 2, cv = document.createElement('canvas'), g;
		cv.]==]

