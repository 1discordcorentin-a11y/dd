-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/81-caisses-web-010.lua

KAVEN = KAVEN or {}
KAVEN.CaissesWeb = KAVEN.CaissesWeb or {}
KAVEN.CaissesWeb[10] = [==[
document.getElementById('scene3d') : null;
		var d = { visible: false };
		if (g) {
			var r = g.getBoundingClientRect();
			if (r.width > 20) d = { visible: true, x: Math.round(r.left), y: Math.round(r.top), w: Math.round(r.width), h: Math.round(r.height), genre: 'gant', id: S.modale.id };
		}
		var sig = JSON.stringify(d);
		if (sig === sig3d) return;
		sig3d = sig;
		envoyer('vue3d', d);
	}

	

	var MULTS_BORNE = [1, 3, 5];
	
	var FOND_P = { S: ['.55', '.85'], M: ['.5', '.7'], L: ['.42', '.45'], E: ['.38', '.35'], R: ['.36', '.3'], C: ['.26', '.22'] };
	function fondPalier(p) {
		var P = PAL[p] || PAL.C, f = FOND_P[p] || FOND_P.C;
		return 'background:radial-gradient(90% 100% at 50% 125%, rgba(' + P.rgb + ',' + f[0] + '), transparent 70%), #0C2530;border-color:rgba(' + P.rgb + ',' + f[1] + ')';
	}
	function autourTxt() { var a = S.borne ? S.borne.autour : 0; return a > 1 ? a + ' personnes autour' : a === 1 ? '1 personne autour' : ''; }
	function bandeauBorne(texte, ou) {
		return '<div class="borne-bandeau ' + ou + '">' + ico('ecran', 24, 2.4) + '<span class="t">' + texte + '</span><span class="borne-autour">' + autourTxt() + '</span></div>';
	}
	

	var CL_PAGE = 30;
	
	
	var CL_VALEUR = true;
	function ordinal(n) { return n === 1 ? '1<span class="o">er</span>' : nombre(n) + '<span class="o">e</span>'; }
	function ordinalTxt(n) { return n === 1 ? '1er' : nombre(n) + 'e'; }
	function valeurTxt(v) {
		if (!v) return '';
		if (v >= 1e6) return (Math.round(v / 1e5) / 10).toString().replace('.', ',') + ' M$';
		return argent(v);
	}
	function skinsTxt(n) { return nombre(n) + (n > 1 ? ' skins' : ' skin'); }
	var NOMS_P = { S: ['Secret', 'Secrets'], M: ['Mythique', 'Mythiques'], L: ['Légendaire', 'Légendaires'], E: ['Épique', 'Épiques'], R: ['Rare', 'Rares'], C: ['Commun', 'Communs'] };
	
	function tableau(x) { return Object.prototype.toString.call(x) === '[object Array]' ? x : []; }
	
	function clComptes(n, max) {
		var t = [], rares = ['S', 'M', 'L', 'E'].some(function (p) { return n && n[p]; });
		(rares ? ['S', 'M', 'L', 'E'] : ['R', 'C']).forEach(function (p) {
			var k = n && n[p] || 0;
			if (k && t.length < max) t.push('<b style="color:' + PAL[p].c + '">' + nombre(k) + '</b> ' + NOMS_P[p][k > 1 ? 1 : 0]);
		});
		return t.join(' · ');
	}

	
	
	function clJetons(n, max, noms) {
		var t = [], rares = ['S', 'M', 'L', 'E'].some(function (p) { return n && n[p]; });
		(rares ? ['S', 'M', 'L', 'E'] : ['R', 'C']).forEach(function (p) {
			var k = n && n[p] || 0, P = PAL[p];
			if (!k || t.length >= max) return;
			t.push('<span class="kc-j" style="color:' + P.c + ';background:rgba(' + P.rgb + ',.13);border-color:rgba(' + P.rgb + ',.42)">' +
				(p === 'S' || p === 'M' ? sceauPalier(p, 15) : '<i style="background:' + P.c + '"></i>') + '<b>' + nombre(k) + '</b>' +
				(noms ? '<small>' + NOMS_P[p][k > 1 ? 1 : 0] + '</small>' : '') + '</span>');
		});
		return t.join('');
	}

	

	var clFile = {}, clEnCours = {}, clDernier = {}, clMinuteur = {};
	function clDemander(action, data) { clFile[action] = data; clPousser(action); }
	function clPousser(action) {
		var d = clFile[action], t = Date.now();
		if (!d || clMinuteur[action]) return;
		var attente = clEnCours[action] && t - clEnCours[action] < 4000 ? 4000 - (t - clEnCours[action]) : (clDernier[action] || 0) + 320 - t;
		if (attente > 0) { clMinuteur[action] = setTimeout(function () { clMinuteur[action] = null; clPousser(action); }, attente); return; }
		clFile[action] = null; clEnCours[action] = clDernier[action] = t;
		envoyer(action, d);
	}
	function clRecu(action) {
		clEnCours[action] = 0;
		if (clMinuteur[action]) { clearTimeout(clMinuteur[action]); clMinuteur[action] = null; }
		clPousser(action);
	}
	function clChargerListe() {
		clDemander('classement', { page: 0, texte: '' });
		var l = $('#clListe'); if (l && S.cl.liste) l.classList.add('charge');
	}
	
	
	function clChoisir(id, j) {
		var cl = S.cl, c = cl.colls[id];
		cl.sel = id; cl.filtre = ''; cl.selLigne = j || null;
		if (!c || c.absent || (cl.liste && c.maj !== cl.liste.maj)) clDemander('collection', { joueur: id });
	}
	
	function clOuvrir() {
		var cl = S.cl;
		cl.page = 0; cl.texte = ''; cl.filtre = ''; cl.versMoi = false; cl.sel = null; cl.selLigne = null;
		if (cl.liste && cl.liste.texte) cl.liste = null;
		if (cl.liste && cl.liste.liste.length) clChoisir(cl.liste.liste[0].id, cl.liste.liste[0]);
	}
	function clRecuListe(d) {
		clRecu('classement');
		var cl = S.cl;
		if (!d || d.texte) return;   
		d.liste = tableau(d.liste);
		cl.liste = d; cl.page = 0;
		if (cl.sel == null && d.liste.length) clChoisir(d.liste[0].id, d.liste[0]);
		else if (cl.sel != null && cl.colls[cl.sel] && cl.colls[cl.sel].maj !== d.maj) clDemander('collection', { joueur: cl.sel });
		if (S.vue === 'classement' && !S.phase) { clMajListe(); clMajColl(); }
	}
	function clRecuMoi(d) {
		S.cl.moi = d;
		if (S.vue === 'classement' && !S.phase) { clMajBas(); clMajListe(true); }
	}
	function clRecuColl(d) {
		clRecu('collection');
		if (!d || d.id == null) return;
		var cl = S.cl;
		if (d.o) d.o = tableau(d.o);
		
		if (cl.nColls > 40) { var garde = cl.colls[cl.sel]; cl.colls = {}; cl.nColls = 0; if (garde) { cl.colls[cl.sel] = garde; cl.nColls = 1; } }
		if (!cl.colls[d.id]) cl.nColls++;
		cl.colls[d.id] = d;
		if (d.id === cl.sel && S.vue === 'classement' && !S.phase) clMajColl();
	}

	
	function clRang(r, grand) {
		if (!r) return '<span class="kc-rang">–</span>';
		return r <= 3 ? '<span class="kc-med m' + r + (grand ? ' grand' : '') + '">' + r + '</span>' : '<span class="kc-rang' + (r >= 1000 ? ' long' : '') + '">' + nombre(r) + '</span>';
	}
	
	var CL_MED = { 1: '255,209,102', 2: '220,230,234', 3: '232,168,116' };
	
	function clVedette(k, cls) {
		if (!k) return '<span class="' + cls + ' rien"></span>';
		var P = pal(k[1]);
		return '<span class="' + cls + '" style="background:radial-gradient(closest-side, rgba(' + P.rgb + ',.5), rgba(' + P.rgb + ',.12) 62%, transparent)"><img src="' + imgSkin(k[0]) + '"></span>';
	}
	
	function clLigne(j, i) {
		var cl = S.cl, k = tableau(j.k), t = j.t || 0, moi = !!cl.moi && cl.moi.id === j.id;
		return '<button class="kc-ligne' + (moi ? ' moi' : '') + (cl.sel === j.id ? ' on' : '') + '" data-a="clVoir" data-id="' + j.id + '"' +
			(i < 8 ? ' style="animation-delay:' + (120 + i * 26) + 'ms"' : ' style="animation:none"') + '>' + clRang(j.r) +
			'<span class="kc-qui"><span class="kc-nom"><b>' + esc(j.nom) + '</b>' + (moi ? '<em>TOI</em>' : '') + '</span><span class="kc-jetons">' + (clJetons(j.n, 3, true) || '<span class="kc-cpt">' + skinsTxt(t) + '</span>') + '</span></span>' +
			clVedette(k[0], 'kc-ved') +
			(CL_VALEUR ? '<span class="kc-val"><b>' + (valeurTxt(j.v) || '–') + '</b><small>' + skinsTxt(t) + '</small></span>' : '') + '</button>';
	}
	
	function clMarche(j, r) {
		if (!j) return '<span class="kc-pod vide m' + r + '"></span>';
		var cl = S.cl, k = tableau(j.k), moi = !!cl.moi && cl.moi.id === j.id, rgb = CL_MED[r], best = k[0], P = best ? pal(best[1]) : PAL.C;
		return '<button class="kc-pod m' + r + (moi ? ' moi' : '') + (cl.sel === j.id ? ' on' : '') + '" data-a="clVoir" data-id="' + j.id + '" style="--m:' + rgb + ';animation-delay:' + [0, 60, 0, 120][r] + 'ms">' +
			rayons(rgb, r === 1 ? 0.2 : 0.13, true) +
			'<span class="kc-pod-lueur" style="background:radial-gradient(closest-side, rgba(' + P.rgb + ',.42), transparent)"></span>' +
			clRang(r) + (best ? '<img class="kc-pod-img" src="' + imgGain(best[0]) + '">' : '') +
			'<span class="kc-pod-skin" style="color:' + P.titre + '">' + (best ? esc(quoi(best[0]) + ' | ' + skin(best[0]).nom) : '') + '</span>' +
			'<span class="kc-pod-nom"><b>' + esc(j.nom) + '</b>' + (moi ? '<em>TOI</em>' : '') + '</span>' +
			(CL_VALEUR ? '<span class="kc-pod-val">' + (valeurTxt(j.v) || '–') + '<small>' + skinsTxt(j.t || 0) + '</small></span>' : '') +
			'<span class="kc-jetons">' + clJetons(j.n, 3) + '</span><span class="kc-pod-socle"></span></button>';
	}
	function clListeHtml() {
		var L = S.cl.liste, h = '';
		if (!L) {
			h = '<div class="kc-podium"><span class="kc-pod vide m2"></span><span class="kc-pod vide m1"></span><span class="kc-pod vide m3"></span></div><div class="kc-liste" id="clListe">';
			for (var i = 0; i < 6; i++) h += '<span class="kc-ligne vide"></span>';
			return h + '</div>';
		}
		if (!L.liste.length) return '<div class="kc-rien">' + etoile(48) + '<b>Personne n\'est encore classé</b>Ouvre une caisse : ton premier skin te met tout en haut.</div>';
		var l = L.liste;
		return '<div class="kc-podium">' + clMarche(l[1], 2) + clMarche(l[0], 1) + clMarche(l[2], 3) + '</div>' +
			'<div class="kc-liste" id="clListe">' + (l.length > 3 ? l.slice(3).map(clLigne).join('') : '<div class="kc-rien petit">Le top 30 se remplit : une caisse et tu y es.</div>') + '</div>';
	}
	
	function clTuile(x, i, n) {
		var p = PAL[x[1]] ? x[1] : 'C', P = PAL[p], s = skin(x[0]);
		var haut = (x[3] ? '<span class="kc-num' + (p === 'S' ? ' s' : '') + '">Nº ' + x[3] + '</span>' : '') + (x[4] > 1 ? '<span class="kc-x">×' + x[4] + '</span>' : '');
		var puces = (x[2] ? '<span class="kc-st">StatTrak</span>' : '') + (x[5] ? '<span class="kc-eq">' + ico('ok', 10, 3.6) + (portable(x[0]) ? 'Porté' : 'Équipé') + '</span>' : '') + (x[6] ? '<span class="kc-mv">Au marché</span>' : '');
		return '<button class="kc-tuile p' + p + '" data-a="clFiche" data-i="' + i + '" style="' + fondPalier(p) + (n < 25 ? ';animation-delay:' + (n * 14) + 'ms' : ';animation:none') + '">' +
			'<span class="kc-haut">' + haut + '</span><img src="' + imgSkin(x[0]) + '"><span class="kc-a">' + esc(quoi(x[0]).toUpperCase()) + '</span>' +
			'<span class="kc-s" style="color:' + P.titre + '">' + esc(s.nom) + '</span><span class="kc-puces">' + puces + '</span><span class="kc-trait" style="background:' + P.c + '"></span></button>';
	}
	function clCollHtml() {
		var cl = S.cl, id = cl.sel;
		if (id == null) return cl.liste && cl.liste.liste.length ? '<div class="kc-rien">' + etoile(56) + '<b>Clique sur un joueur</b>Sa collection complète s\'ouvre ici.</div>' : '';
		var c = cl.colls[id], j = c && !c.absent ? c : cl.selLigne || {}, moi = !!cl.moi && cl.moi.id === id;
		if (c && c.absent) return '<div class="kc-rien">' + etoile(56) + '<b>Plus au classement</b>Ce joueur n\'y est plus : choisis-en un autre.</div>';
		var o = c ? tableau(c.o) : [], best = o[0], P0 = best ? pal(best[1]) : PAL.C;
		
		
		var place = !j.r ? '' : j.r <= 3 ? clRang(j.r, true) : '<span class="kc-grang">' + ordinal(j.r) + '</span>';
		var tete = '<div class="kc-tete" style="background:radial-gradient(48% 120% at 78% 46%, rgba(' + P0.rgb + ',.26), transparent 70%)">' +
			(best ? rayons(P0.rgb, best[1] === 'S' || best[1] === 'M' ? 0.16 : 0.1, true) + '<div class="kc-vedette"><img src="' + imgGain(best[0]) + '"><span class="kc-ved-nom" style="color:' + P0.titre + '">' + esc(quoi(best[0])) + ' <b>' + esc(skin(best[0]).nom) + '</b></span></div>' : '') +
			'<div class="kc-id">' + place + '<span class="kc-lui"><span class="kc-k">' + (moi ? 'TA COLLECTION' : 'SA COLLECTION') + '</span>' +
			'<span class="kc-nom2"><b>' + esc(j.nom || '…') + '</b>' + (moi ? '<em>TOI</em>' : '') + '</span>' +
			'<span class="kc-sous">' + (CL_VALEUR && j.v ? (moi ? 'Elle vaut' : 'Sa collection vaut') + ' <b>~ ' + argent(j.v) + '</b> · ' : '') + skinsTxt(j.t || 0) + '</span>' +
			'<span class="kc-jetons grand">' + clJetons(j.n, 4, true) + '</span></span></div></div>';
		if (!c) {
			var sq = '';
			for (var q = 0; q < 10; q++) sq += '<span class="kc-tuile vide"></span>';
			return tete + '<div class="kc-filtres"></div><div class="kc-grille" id="clGrille">' + sq + '</div>';
		}
		if (!o.length) return tete + '<div class="kc-rien bas">' + etoile(48) + '<b>' + (moi ? 'Ta collection est vide' : 'Aucun skin pour l\'instant') + '</b>' + (moi ? 'Ouvre une caisse : chaque skin est à toi pour toujours.' : '') + '</div>';
		var comptes = {}, total = 0;
		o.forEach(function (x) { comptes[x[1]] = (comptes[x[1]] || 0) + x[4]; total += x[4]; });
		var filtres = '<button data-a="clFiltre" data-p="" class="' + (cl.filtre ? '' : 'on') + '">Tout<i>' + nombre(total) + '</i></button>' +
			ORDRE.filter(function (p) { return comptes[p]; }).map(function (p) {
				var P = PAL[p], on = cl.filtre === p;
				return '<button data-a="clFiltre" data-p="' + p + '" class="' + (on ? 'on' : '') + '" style="' + (on ? 'color:' + P.chipC + ';background:' + P.c : 'color:' + P.c) + '">' +
					(p === 'S' || p === 'M' ? sceauPalier(p, 13, on ? P.chipC : null) : '<span class="pt" style="background:' + (on ? P.chipC : P.c) + '"></span>') + NOMS_P[p][comptes[p] > 1 ? 1 : 0] + '<i>' + nombre(comptes[p]) + '</i></button>';
			}).join('');
		var n = 0, tuiles = o.map(function (x, i) { return !cl.filtre || x[1] === cl.filtre ? clTuile(x, i, n++) : ''; }).join('');
		return tete + '<div class="kc-filtres">' + filtres + '</div><div class="kc-grille" id="clGrille">' + tuiles + '</div>';
	}
	function clBasHtml() {
		var m = S.cl.moi;
		if (!m) return '<span class="cl-chip">TA PLACE</span><span class="kc-pas">…</span>';
		var detail = clComptes(m.n, 3), palier = m.mq && NOMS_P[m.mq] ? NOMS_P[m.mq][0] : null, place, conseil = '';
		if (m.r) {
			place = '<span class="kc-maplace">' + ordinal(m.r) + '</span><span class="kc-sur">sur ' + nombre(m.tous) + '</span>';
			conseil = m.r === 1 ? 'Le plus bel arsenal de la ville, c\'est le tien' : palier && m.sv ? 'Encore un ' + palier + ' et tu passes ' + ordinalTxt(m.sv)
				: m.sv ? 'Encore quelques skins et tu passes ' + ordinalTxt(m.sv) : '';
		} else if (m.hors) place = '<span class="kc-pas">Hors classement</span>';
		else { place = '<span class="kc-pas">Pas encore classé</span>'; conseil = 'Ouvre une caisse : ton premier skin te fait entrer au classement'; detail = ''; }
		var a = m.r || m.t || m.hors;
		return '<span class="cl-chip">TA PLACE</span>' + place + (detail ? '<span class="kc-detail">' + detail + '</span>' : '') + (conseil ? '<span class="kc-conseil">' + conseil + '</span>' : '') +
			'<span class="kc-actions">' + (a ? '<button class="bplat' + (S.cl.sel === m.id ? ' on' : '') + '" data-a="clMoi">' + ico('oeil', 18) + 'Ma collection</button>' : '') +
			'<button class="b3d or" data-a="onglet" data-v="liste">OUVRIR UNE CAISSE</button></span>';
	}
	function vueClassement() {
		return '<div class="vue kc">' +
			'<div class="kc-gauche" id="clGauche">' + clListeHtml() + '</div>' +
			'<div class="kc-droite" id="clColl">' + clCollHtml() + '</div>' +
			'<div class="kc-bas" id="clBas">' + clBasHtml() + '</div></div>';
	}
	
	
	function clMajListe(garder) {
		var g = $('#clGauche');
		if (!g) return;
		var l0 = $('#clListe'), y = l0 ? l0.scrollTop : 0;
		g.innerHTML = clListeHtml();
		peindre(g);
		var l = $('#clListe');
		if (!l) return;
		if (garder) { l.scrollTop = y; [].forEach.call(g.querySelectorAll('.kc-ligne, .kc-pod'), function (e) { e.style.animation = 'none'; }); }
		else l.scrollTop = 0;
		if (S.cl.versMoi) {
			var m = l.querySelector('.kc-ligne.moi');
			if (m) { S.cl.versMoi = false; l.scrollTop = Math.max(0, m.offsetTop - (l.clientHeight - m.offsetHeight) / 2); }
		}
	}
	function clMajColl() { var e = $('#clColl'); if (e) { e.innerHTML = clCollHtml(); peindre(e); } clMajBas(); }
	function clMajBas() { var e = $('#clBas'); if (e) e.innerHTML = clBasHtml(); }
	function clMarquer() { [].forEach.call(document.querySelectorAll('.kc-ligne, .kc-pod'), function (e) { e.classList.toggle('on', +e.getAttribute('data-id') === S.cl.sel); }); }
	
	function clFiche(i) {
		var cl = S.cl, c = cl.colls[cl.sel], x = c && tableau(c.o)[i];
		if (!x) return;
		var p = PAL[x[1]] ? x[1] : 'C', P = PAL[p], s = skin(x[0]), moi = !!cl.moi && cl.moi.id === c.id, rare = p === 'S' || p === 'M';
		var chips = '<span class="chip" style="letter-spacing:.1em;color:' + P.chipC + ';background:' + P.c + '">' + sceauPalier(p, 12, P.chipC) + P.NOM + '</span>' +
			(x[3] ? '<span class="chip" style="color:' + (p === 'S' ? '#FFB0A4;background:rgba(255,59,59,.14)' : '#FFE29A;background:rgba(255,209,102,.1)') + '">Nº ' + x[3] + ' sur ' + (S.cat.series[x[0]] || '?') + '</span>' : '') +
			(x[2] ? '<span class="chip" style="color:#FFB48A;background:rgba(255,138,76,.12)">StatTrak</span>' : '') +
			
			
			(avantage(x[0], p) ? '<span class="chip" style="color:' + P.c + ';background:rgba(' + P.rgb + ',.12);border:1px solid rgba(' + P.rgb + ',.4)">' + avantage(x[0], p) + '</span>' : '') +
			(x[5] ? '<span class="chip" style="color:#06302E;background:#7FE8DC">' + ico('ok', 12, 3.4) + (estCosm(x[0]) ? (moi ? 'Tu le portes' : 'Il le porte') : estGant(x[0]) ? (moi ? 'Tu les portes' : 'Il les porte') : (moi ? 'Sur ton ' : 'Sur son ') + esc(s.arme)) + '</span>' : '') +
			(x[4] > 1 ? '<span class="chip" style="color:#F4F7F3;background:rgba(244,247,243,.1)">' + (moi ? 'Tu en as ' : 'Il en a ') + x[4] + '</span>' : '') +
			(x[6] ? '<span class="chip" style="color:#F4F7F3;background:rgba(244,247,243,.1)">' + (x[4] > 1 ? x[6] + ' au marché' : 'En vente au marché') + '</span>' : '');
		var ci = caisseDe(x[0]), cc = ci >= 0 ? caisse(ci) : null, m = cc ? moment(cc) : null;
		var origine = !cc ? '' : m === 'apres' && !nbCles(ci) ? '<div class="fi-or"><span>' + esc(exclusivite(cc).toUpperCase()) + '</span><b>Plus aucune caisse ne le donne</b></div>'
			: '<div class="fi-or"><span>' + (m === 'avant' ? 'IL SORTIRA DE LA CAISSE' : 'IL SORT DE LA CAISSE') + '</span><b style="color:' + cc.accent + '">' + esc(cc.nom) + '</b></div>' +
			'<button class="b3d turq" data-a="clCaisse" data-i="' + ci + '">Voir la caisse' + ico('droite', 16, 3) + '</button>';
		var cote = CL_VALEUR && x[7] ? '<div class="fi-cote"><span>À LA COTE</span><b>' + argent(x[7]) + '</b><small>' + (x[4] > 1 ? '~ ' + argent(x[7] * x[4]) + ' pour les ' + x[4] : 'le prix d\'un exemplaire au marché') + '</small></div>' : '';
		S.modale = { genre: 'fiche' };
		modale('<div class="fi-scene" style="background:radial-gradient(58% 78% at 50% 60%, rgba(' + P.rgb + ',' + (rare ? '.42' : '.3') + '), transparent 72%), ' + (p === 'S' ? '#200C0D' : p === 'M' ? '#1E1A0D' : '#0C2530') + '">' +
			rayons(P.rgb, rare ? 0.16 : 0.09, true) + '<img src="' + imgHd(x[0]) + '"><button class="btn-ico fi-x" data-a="mFermer">' + ico('croix', 16, 2.8) + '</button></div>' +
			'<div class="fi-corps"><span class="fi-qui">' + (moi ? 'DANS TA COLLECTION' : 'DANS LA COLLECTION DE <b>' + esc(String(c.nom || '').toUpperCase()) + '</b>') + '</span>' +
			'<span class="fi-arme">' + esc(quoi(x[0]).toUpperCase()) + '</span>' + (p === 'S' ? feuTxt(s.nom, 'fi-nom', skinNoel(x[0])) : '<b class="fi-nom" style="color:' + P.titre + ';text-shadow:0 3px 0 ' + P.ombre + '">' + esc(s.nom) + '</b>') +
			'<div class="chips">' + chips + '</div><div class="fi-bas">' + cote + origine + '</div></div>', 'fiche');
		peindre($('#modale'));
	}

	 
	

	 
	function skinsDe(arme) { return Object.keys(S.cat.skins).filter(function (id) { return S.cat.skins[id].arme === arme && seMontre(id); }); }
	

	function palierDe(id) {
		var s = S.cat.skins[id], meilleur = 'C';
		if (s && PAL[s.p]) return s.p;
		S.cat.caisses.forEach(function (c) { c.objets.forEach(function (o) { if (o.id === id && pal(o.p).rang < PAL[meilleur].rang) meilleur = PAL[o.p] ? o.p : 'C'; }); });
		return meilleur;
	}
	function palierObjet(o) { return o && PAL[o.p] ? o.p : palierDe(o.ref); }
	function palierSkin(id) { var o = meilleureCopie(id); return o ? palierObjet(o) : palierDe(id); }
	
	function caisseDe(id) { for (var i = 0; i < S.cat.caisses.length; i++) if (S.cat.caisses[i].objets.some(function (o) { return o.id === id; })) return ouSortir(id); return -1; }
	function meilleureCopie(id) {
		var l = copies(id); if (!l.length) return null;
		l.sort(function (a, b) { return (b.equipe ? 1 : 0) - (a.equipe ? 1 : 0) || (b.st ? 1 : 0) - (a.st ? 1 : 0) || (a.num || 9e9) - (b.num || 9e9); });
		return l[0];
	}
	

	function copiesTriees(ref) {
		return copies(ref).sort(function (a, b) { return (a.niveau ? 1 : 0) - (b.niveau ? 1 : 0) || (b.st ? 1 : 0) - (a.st ? 1 : 0) || (a.num || 9e9) - (b.num || 9e9) || a.id - b.id; });
	}
	function verrouJours(o) { var r = (o.verrou || 0) - heureServeur(); return r > 0 ? Math.ceil(r / 86400) : 0; }
	function motsCopie(o) {
		var l = [];
		if (o.niveau) l.push('<em class="niv">Niveau ' + o.niveau + '</em>');
		if (o.st) l.push('<em class="st">StatTrak</em> · ' + (o.kills || 0) + ' élim.');
		if (o.num) l.push('<em class="num">Nº ' + o.num + '</em>');
		if (!l.length) l.push('Normal');
		if (o.lie) l.push('lié à ton compte');
		return l.join(' · ');
	}
	function pastilleCopie(o, on) {
		var j = verrouJours(o);
		return '<button class="copie' + (on ? ' on' : '') + '" data-a="voirCopie" data-id="' + o.id + '">' + (o.equipe ? '<span class="eq">' + ico('ok', 10, 3.8) + '</span>' : '') +
			'<span>' + motsCopie(o) + '</span>' + (j ? '<span class="v">' + ico('cadenas', 11, 3) + j + ' j</span>' : '') + '</button>';
	}
	
	
	function ligneCopie(o) {
		var k = o.kills || 0;
		return '<span class="copie-m">' + (o.st ? '<em class="st">StatTrak</em> · ' + k + ' élimination' + (k > 1 ? 's' : '') : estGant(o.ref) ? 'Des gants, sur tes mains' : estCosm(o.ref) ? 'Un cosmétique, sur toi' : 'Sans StatTrak') + '</span>' +
			(o.num ? '<span class="copie-m"><em class="num">Nº ' + o.num + ' sur ' + (S.cat.series[o.ref] || '?') + '</em></span>' : '');
	}
	function autresCopies(o) {
		var n = copies(o.ref).length - 1;
		return n > 0 ? '<span class="aide-m autres">Tu en as ' + (n + 1) + ' : c\'est cet exemplaire qui part, ' + (n > 1 ? 'les ' + n + ' autres restent' : 'l\'autre reste') + '.</span>' : '';
	}
	
	function caissesGantsTxt() {
		var l = S.cat.caisses.filter(function (c) { return !c.evenement && caisseGants(c); }).map(function (c) { return c.nom; });
		return l.length > 1 ? l.slice(0, -1).join(', ') + ' ou ' + l[l.length - 1] : l[0] || '';
	}
	function vueArsenal() {
		
		
		
		var places = ARMES.concat(skinsDe(GANTS).length ? [GANTS] : []).concat(skinsDe(COSM).length ? [COSM] : []);
		var cosmA = S.arme === COSM, gant = S.arme === GANTS || cosmA;
		var liste = places.map(function (a) {
			var ids = skinsDe(a), n = ids.filter(possede).length;
			return '<button data-a="arme" data-n="' + esc(a) + '" class="' + (a === S.arme ? 'on' : '') + (a === GANTS ? ' gants' : a === COSM ? ' gants cosm' : '') + '">' + (a === GANTS ? '<em>' + ico('gant', 15, 2.4) + esc(a) + '</em>' : a === COSM ? '<em>' + etoile(14, 'currentColor') + esc(a) + '</em>' : esc(a)) + '<span>' + n + ' / ' + ids.length + '</span></button>';
		}).join('');
		var ids = skinsDe(S.arme).sort(function (a, b) { return PAL[palierSkin(a)].rang - PAL[palierSkin(b)].rang || (possede(b) ? 1 : 0) - (possede(a) ? 1 : 0); });
		var equipe = null;
		S.objets.forEach(function (o) { if (o.equipe && skin(o.ref).arme === S.arme) equipe = o; });
		var meilleurId = ids.filter(possede)[0];
		var vedette = S.skinSel && possede(S.skinSel) && skin(S.skinSel).arme === S.arme ? meilleureCopie(S.skinSel) : equipe || (meilleurId ? meilleureCopie(meilleurId) : null);
		
		if (vedette && S.copieSel != null) {
			var choisi = S.objets.filter(function (o) { return o.id === S.copieSel && o.ref === vedette.ref; })[0];
			if (choisi) vedette = choisi; else S.copieSel = null;
		}
		var vit;
		if (vedette) {
			var s = skin(vedette.ref), p = palierObjet(vedette), P = PAL[p];
			var chips = '<span class="chip" style="letter-spacing:.1em;color:' + P.chipC + ';background:' + P.c + '">' + sceauPalier(p, 12, P.chipC) + P.NOM + '</span>' +
				
				
				
				
				
				'<span class="chip" style="color:' + P.c + ';background:rgba(' + P.rgb + ',.12);border:1px solid rgba(' + P.rgb + ',.4)">' + (cosmA ? esc(quoi(vedette.ref)) : gant ? reculTxt(p) + ' de recul' + (vedette.num ? '' : ' sur toutes tes armes') : bonusTxt(p) + ' de dégâts' + (p === 'S' || vedette.st ? '' : ' sur ton ' + esc(S.arme))) + '</span>' +
				(vedette.num ? '<span class="chip" style="color:' + (p === 'S' ? '#FFB0A4;background:rgba(255,59,59,.14)' : '#FFE29A;background:rgba(255,209,102,.1)') + '">Nº ' + vedette.num + ' sur ' + (S.cat.series[vedette.ref] || '?') + '</span>' : '') +
				(!vedette.st && caisse(ouSortir(vedette.ref)).evenement ? '<span class="chip" style="color:#FFD23F;background:rgba(255,210,63,.1)">' + esc(exclusivite(caisse(ouSortir(vedette.ref))).replace('Exclusivité ', '')) + '</span>' : '') +
				(vedette.st ? '<span class="chip" style="color:#FFB48A;background:rgba(255,138,76,.12)">StatTrak · ' + (vedette.kills || 0) + (vedette.num ? ' élim.' : ' élimination' + ((vedette.kills || 0) > 1 ? 's' : '')) + '</span>' : '') +
				
				(vedette.niveau ? '<span class="chip niv">' + ico('niveau', 13, 3) + 'Niveau ' + vedette.niveau + '</span>' : '') +
				'';
			
			var ex = copiesTriees(vedette.ref), multi = ex.length > 1;
			var bande = multi ? '<div class="exemplaires"><span class="k">' + ex.length + ' EXEMPLAIRES</span><div class="liste">' + ex.map(function (o) { return pastilleCopie(o, o.id === vedette.id); }).join('') + '</div></div>' : '';
			
			
			var actions = (vedette.equipe ? '<button class="bplat" data-a="desequiper" data-id="' + vedette.id + '">Retirer<small style="color:rgba(244,247,243,.6)">' + (cosmA ? 'tu le portes' : gant ? 'de tes mains' : 'de ton ' + esc(S.arme)) + '</small></button>'
				: '<button class="b3d turq" data-a="equiper" data-id="' + vedette.id + '">' + (cosmA ? 'Porter<small>sur toi</small>' : gant ? 'Porter<small>sur tes mains</small>' : 'Équiper<small>sur ton ' + esc(S.arme) + '</small>') + '</button>') +
				(vedette.niveau ? '' : '<button class="bplat" data-a="mVendreObjet" data-id="' + vedette.id + '">Mettre au marché<small>vaut ~ ' + argent(vedette.estime) + '</small></button>') +
				
				(vedette.niveau ? '<span class="lie">Récompense du niveau ' + vedette.niveau + '<small>liée à ton compte : elle reste à toi</small></span>'
					: '<button class="bplat" data-a="rVendreObjet" data-id="' + vedette.id + '">Vente rapide<small>+' + argent(prixRapide(vedette)) + '</small></button>');
			vit = '<div class="vitrine' + (multi ? ' multi' : '') + '" style="' + fondP(p, 26, 48) + ' border-color: rgba(' + P.rgb + ',' + (p === 'S' ? '.7' : '.4') + ')">' +
				(cosmA && !sansVideo(vedette.ref) ? '<div class="clip-cadre vit">' + clipHtml(vedette.ref) + '</div>' : '<div class="im k2-arme' + (aTour(vedette.ref) ? ' tournable' : '') + '" data-id="' + vedette.ref + '"><img src="' + imgHd(vedette.ref) + '"></div>') + bande + '<div class="t"><span class="k">' + (vedette.equipe ? ico('ok', 14, 3) + (cosmA ? 'TU LE PORTES' : gant ? 'TU LES PORTES' : 'SUR TON ' + esc(S.arme.toUpperCase())) : gant && !cosmA && !equipe ? 'AUCUN GANT PORTÉ' : 'DANS TON ARSENAL') + '</span>' + (p === 'S' ? feuTxt(s.nom) : '<b style="color:' + P.titre + ';text-shadow:0 3px 0 ' + P.ombre + '">' + esc(s.nom) + '</b>') + '<div class="chips">' + chips + '</div><div class="actions">' + actions + '</div></div></div>';
		} else {
			vit = '<div class="vitrine" style="background:#12313B"><div class="vide">' + (cosmA ? '<b>Aucun cosmétique</b>Ouvre la COUP DE FOLIE : chacun est à toi pour toujours, sur toi et vu par toute la ville.'
				
				: gant ? '<b>Aucun gant porté</b>Ouvre une caisse ' + esc(caissesGantsTxt()) + ' : tes gants sont à toi pour toujours, et te font reculer jusqu\'à ' + recul('M') + ' % de moins sur toutes tes armes.'
				: '<b>Aucun skin sur ton ' + esc(S.arme) + '</b>Ouvre une caisse : chaque skin est à toi pour toujours, sur toutes tes armes du modèle.') + '</div></div>';
		}
		var tuiles = ids.map(function (id) {
			var a = possede(id), p = palierSkin(id), P = PAL[p], o = a ? meilleureCopie(id) : null, n = copies(id).length;
			if (!a) {
				
				if (caisseDe(id) < 0) return '<span class="skin manque exclu"><img src="' + imgSkin(id) + '"><span class="n"><i style="background:' + P.c + '"></i>' + esc(skin(id).nom) + '</span><span class="ou-trouver niv">' + (skin(id).niveau ? 'Récompense du niveau ' + skin(id).niveau : 'Récompense de niveau') + '</span></span>';
				var ci = ouSortir(id), cc = caisse(ci), mm = moment(cc);
				
				
				if (mm === 'apres' && !nbCles(ci)) return '<span class="skin manque exclu"><img src="' + imgSkin(id) + '"><span class="n"><i style="background:' + P.c + '"></i>' + esc(skin(id).nom) + '</span><span class="ou-trouver">' + esc(exclusivite(cc)) + '</span></span>';
				return '<button class="skin manque" data-a="caisse" data-i="' + ci + '"><img src="' + imgSkin(id) + '"><span class="n"><i style="background:' + P.c + '"></i>' + esc(skin(id).nom) + '</span><span class="ou-trouver">' + (mm === 'avant' ? esc(cc.nom) + ' · ' + esc(quand(cc.evenement.debut)) : 'Dans ' + esc(cc.nom)) + ico('droite', 12, 3) + '</span></button>';
			}
			
			var info = (o.niveau ? PAL[p].nom : (o.st ? 'StatTrak · ' : '') + (o.num ? 'Nº ' + o.num : p === 'M' ? 'Mythique' : PAL[p].nom)) + ' · ' + (cosmA ? quoi(id) : gant ? reculTxt(p) + ' recul' : bonusTxt(p) + ' dégâts');   
			return '<button class="skin' + (o.equipe ? ' equipe' : '') + (S.skinSel === id ? ' choisi' : '') + (p === 'S' ? ' secret' : '') + '" data-a="voirSkin" data-id="' + id + '" style="' + fondP(p, 50, 40) + '">' +
				'<img src="' + imgSkin(id) + '"><span class="n"><i style="background:' + P.c + '"></i>' + esc(skin(id).nom) + '</span><span class="info">' + esc(info) + '</span>' +
				(o.equipe ? '<span class="badge">' + ico('ok', 11, 3.6) + (cosmA ? 'Porté' : gant ? 'Portés' : 'Équipé') + '</span>' : '') +
				'<span class="coin-g">' + (n > 1 ? '<span class="nb">×' + n + '</span>' : '') + (o.niveau ? '<span class="niv">' + ico('niveau', 11, 3.4) + 'NIVEAU ' + o.niveau + '</span>' : '') + '</span></button>';
		}).join('');
		var nu = nbUniques(), nt = nbSkins(), na = ids.filter(possede).length;
		return '<div class="vue">' +
			'<aside class="armes' + (places.length > ARMES.length ? ' avec-gants' : '') + (places.indexOf(COSM) >= 0 ? ' avec-cosm' : '') + '"><div class="titre-bloc"><h2>Tes armes</h2></div><div class="liste">' + liste + '</div>' +
			'<button class="vers-contrat" data-a="onglet" data-v="contrat"><b>Contrat 10 → 1</b><span>Tes doublons contre un skin plus rare</span></button>' +
			'<div class="total"><span class="l"><span>Ta collection</span><b>' + nu + ' sur ' + nt + '</b></span><span class="barre"><i style="width:' + Math.round(100 * nu / nt) + '%"></i></span></div></aside>' +
			vit + '<div class="skins-titre titre-bloc"><h2>' + (cosmA ? 'Les cosmétiques' : gant ? 'Les gants' : 'Skins ' + (/^[AEIOU]/.test(S.arme) ? "d'" : 'de ') + esc(S.arme)) + '</h2><span>' + na + ' sur ' + ids.length + ' · ceux qui te manquent disent où les trouver</span></div>' +
			'<div class="grille-skins">' + tuiles + '</div></div>';
	}

	

	var SUIVANT = { C: 'R', R: 'E', E: 'L' };
	function eligibles(p) {
		return S.objets.filter(function (o) { return (o.p || palierDe(o.ref)) === p && !o.lie && !o.niveau; })
			.sort(function (a, b) { return (a.equipe ? 1 : 0) - (b.equipe ? 1 : 0) || (a.st ? 1 : 0) - (b.st ? 1 : 0) || (a.estime || 0) - (b.estime || 0); });
	}
	function caseContrat(o, i, P, nouveau) {
		return o ? '<button c]==]

