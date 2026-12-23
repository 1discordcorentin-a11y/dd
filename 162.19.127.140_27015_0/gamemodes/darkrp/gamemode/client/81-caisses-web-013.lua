-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/81-caisses-web-013.lua

KAVEN = KAVEN or {}
KAVEN.CaissesWeb = KAVEN.CaissesWeb or {}
KAVEN.CaissesWeb[13] = [==[
NE]); if (l.p === 'S') sec.push(rails[v].children[GAGNE]); });
			
			if (sec.length) plus(300, function () { alerteSecret(c, racine, sec, function () { plus(240, function () { reveleSecret(c, lots, sec[0]); }); }); });
			else if (myth.length) plus(300, function () { etoileOr(racine, myth, function () { plus(240, function () { bilan(c, lots, true, true); }); }); });
			else plus(550, function () { bilan(c, lots, true, true); });
		}
		S.finRail = function () { lots.forEach(function (l, v) { rails[v].style.transform = 'translateX(' + (-fins[v]) + 'px)'; }); };
		S.arrivee = function () { Son.arret(); lots.forEach(function (l, v) { arreter(v, true); }); finVoies(); };
		return function () {
			S.phase = 'voies'; S.lots = lots; entete();
			eclair();
			montrer(racine, true);
			Son.lancer();
			lots.forEach(function (lot, v) {
				animerRail(rails[v], fins[v], base + v * ecart, 0, PAS, 700, v === lots.length - 1 ? function () { tic(aigs[v]); } : null, function () {
					arreter(v);
					if (--reste === 0) finVoies();
				});
			});
		};
	}

	
	
	
	
	function dix(c, lots) {
		lots.forEach(function (l) { precharger(imgSkin(l.ref)); });
		var html = '<div class="ouverture vue"><div class="bilan-tete"><span class="mult">×10</span><span class="c"><b style="color:' + c.accent + '">' + esc(c.nom) + '</b><span class="sous">10 caisses d\'un coup</span></span>' +
			'<button class="passer" data-a="passer" style="margin-left:auto">Passer<span class="kbd">ESPACE</span></button></div>' + ANNONCE_OR + '<div class="dix" style="--amb:' + c.amb + '">';
		lots.forEach(function (lot, i) { html += carteLot(c, lot, i, false); });
		var racine = remplacer(html + '</div></div>', true);
		decoder(racine);
		return function () {
		S.phase = 'dix'; S.lots = lots; entete();
		eclair();
		montrer(racine, true);
		var t = 250, pas = S.cfg.rapide ? 110 : 190, iSec = -1;
		var ordre = lots.map(function (l, i) { return i; }).sort(function (a, b) { return (lots[a].p === 'S' ? 1 : 0) - (lots[b].p === 'S' ? 1 : 0); });
		ordre.forEach(function (i) {
			var lot = lots[i];
			var attente = { S: 2500, M: 1300, L: 700, E: 260 }[lot.p] || 0;
			if (!attente && Math.random() < 0.24) attente = Math.random() < 0.35 ? 700 : 260;
			else if (lot.p === 'E' && Math.random() < 0.3) attente = 700;
			if (S.cfg.rapide) attente = Math.round(attente / (lot.p === 'S' ? 1.7 : 2));
			if (lot.p === 'S') { iSec = i; t += 500; }
			if (attente) plus(t, function () {
				var e = $('#lot' + i); if (e) e.classList.add('tremble');
				if (lot.p === 'S') {
					var an = racine.querySelector('.annonce-or');
					if (an) an.innerHTML = '<span>' + rubis(15) + (noel(c) ? 'MINUIT SONNE' : 'ALERTE ROUGE') + rubis(15) + '</span><b>Un Secret arrive…</b>';
					racine.classList.add('or', 'secret');
					fete(true, 'S'); eclair(noel(c) ? '#FFE2A0' : '#FF6A3C'); if (noel(c)) Son.minuit(S.cfg.rapide); else Son.alerte(S.cfg.rapide);
				} else { Son.tremble(attente / 1000); if (lot.p === 'M') Son.etoile(); }
			});
			t += attente;
			plus(t, function () { retourner(i, lot); });
			t += pas;
		});
		S.finRail = null;
		plus(t + (iSec >= 0 ? 700 : 350), function () {
			if (S.phase !== 'dix') return;
			var e = iSec >= 0 && $('#lot' + iSec);
			if (iSec >= 0) reveleSecret(c, lots, e ? e.querySelector('.face') : null); else bilan(c, lots, false);
		});
		};
	}
	function retourner(i, lot) {
		var e = $('#lot' + i); if (!e || e.classList.contains('retourne')) return;
		e.classList.remove('tremble'); e.classList.add('retourne');
		Son.retourne();
		var P = pal(lot.p);
		if (P.rang <= 3) plus(140, function () { Son.revele(lot.p, lot.p !== 'M'); });
		if (P.rang <= 2) {
			var r = e.getBoundingClientRect(), z = K.zoom || 1;
			Fx.eclat((r.left + r.width / 2 - (K.ox || 0)) / z, (r.top + r.height / 2 - (K.oy || 0)) / z, lot.p === 'S' ? ['#FFD23F', '#FF8A1F', '#FF3B3B', '#FFF1C2'] : [P.c, '#F4F7F3'], lot.p === 'E' ? 16 : lot.p === 'S' ? 60 : 34, lot.p === 'S' ? 0.8 : 0.55);
		}
		if (lot.p === 'L') secouer(e);
		if (lot.p === 'M') { secouer(e); fete(true); eclair(); Fx.canons(70, ['#FFD166', '#FFE29A', '#22C9BE', '#7FE8DC', '#FF8A4C', '#F4F7F3']); }
		if (lot.p === 'S') { secouer(e); fete(true, 'S'); eclair('#FFE9C4'); }
	}
	function carteLot(c, lot, i, face, entree) {
		var P = pal(lot.p), s = skin(lot.ref), SEC = lot.p === 'S';
		return '<div class="lot' + (face ? ' retourne' : '') + (lot.vendu ? ' vendu' : '') + (entree ? ' monte' : '') + (SEC ? ' secret' : '') + '" id="lot' + i + '"' + (entree ? ' style="animation-delay:' + entree + 'ms"' : '') + '><div class="dos"><span class="ombre-c"></span><img src="' + imgCaisse(c.id) + '"></div>' +
			'<div class="face" style="' + fondP(lot.p, 50, 40) + (P.rang <= 1 ? 'border:1.5px solid rgba(' + P.rgb + ',.8)' : '') + '">' +
			'<img src="' + imgSkin(lot.ref) + '"><span class="a">' + esc(quoiCourt(lot.ref).toUpperCase()) + (avantageCourt(lot.ref, lot.p) ? ' <em class="bn" style="color:' + P.c + '">' + avantageCourt(lot.ref, lot.p) + '</em>' : '') + (lot.st && !estGant(lot.ref) ? ' <em class="st-l">· STATTRAK</em>' : '') + '</span><span class="s" style="color:' + P.titre + '">' + esc(lot.vendu ? s.nom + ' · vendu' : s.nom) + '</span><span class="trait" style="background:' + P.c + '"></span>' +
			(P.rang <= 1 ? '<span class="ruban-l" style="color:' + P.chipC + ';background:' + P.c + '">' + sceauPalier(lot.p, 11, P.chipC) + P.NOM + '</span>' : '') +
			(SEC && lot.num ? '<span class="st num-l">Nº ' + lot.num + ' sur ' + (S.cat.series[lot.ref] || '?') + '</span>' : '') +
			'</div></div>';
	}
	
	
	function bilan(c, lots, entree, fondu) {
		if (S.spect) return bilanSpect(c, lots, entree, fondu);
		S.phase = 'bilan'; entete();
		$('#voile').style.background = '';
		var compte = ORDRE.map(function (p) { return { p: p, n: lots.filter(function (l) { return l.p === p; }).length }; }).filter(function (q) { return q.n; });
		var noms = { S: ['Secret', 'Secrets'], M: ['Mythique', 'Mythiques'], L: ['Légendaire', 'Légendaires'], E: ['Épique', 'Épiques'], R: ['Rare', 'Rares'], C: ['Commun', 'Communs'] };
		var n = lots.length, reste = nbCles(S.sel), ok = reste >= n;
		var ordre = lots.map(function (l, i) { return i; }).sort(function (a, b) { return pal(lots[b].p).rang - pal(lots[a].p).rang; });
		var delai = function (i) { return fondu ? 60 + ordre.indexOf(i) * 110 : 0; };
		var grille = lots.length === 10 ? '<div class="dix">' + lots.map(function (l, i) { return carteLot(c, l, i, true, delai(i)); }).join('') + '</div>'
			: '<div class="dix grand" style="grid-template-columns:repeat(' + n + ', minmax(0, 1fr));' + (n === 3 ? 'left:250px;right:250px;' : '') + 'top:150px">' + lots.map(function (l, i) { return carteLot(c, l, i, true, delai(i)); }).join('') + '</div>';
		var html = '<div class="ouverture vue"' + (fondu ? '' : ' style="animation:none"') + '>' +
			'<div class="bilan-tete"><span class="mult">×' + n + '</span><span class="c"><b style="color:' + c.accent + '">' + esc(c.nom) + '</b><span class="sous">Tout est rangé dans ton arsenal</span></span>' +
			'<div class="comptes">' + compte.map(function (q, i) { var P = PAL[q.p]; return '<span style="color:' + P.c + ';background:rgba(' + P.rgb + ',.1);animation-delay:' + (i * 60) + 'ms"><i style="background:' + P.c + '"></i>' + q.n + ' ' + noms[q.p][q.n > 1 ? 1 : 0] + '</span>'; }).join('') + '</div></div>' +
			grille +
			'<div class="bilan-actions"><div class="rangee">' +
			'<button class="bplat large" data-a="onglet" data-v="contrat"><span>Contrat 10 → 1</span><span class="sous">tes doublons contre plus rare</span></button>' +
			(ok ? '<button class="b3d or principal" data-a="encore"><span class="reflet"></span><b>ENCORE ×' + n + '</b><small>' + n + ' clés · il t\'en reste ' + reste + '</small></button>'
				: !enVente(c) ? '<button class="b3d turq principal" data-a="onglet" data-v="liste"><b>LES AUTRES CAISSES</b><small>' + esc(c.nom) + ' n\'est plus en vente</small></button>'
				: duoCles(c)) +
			'<button class="b3d turq equiper" data-a="onglet" data-v="arsenal" style="width:240px">Voir mon arsenal</button></div><span class="aide">' + eclatsHtml(S.dernierEclats ? S.dernierEclats.avant : S.eclats) + '<span>Entrée : recommencer · Échap : revenir</span></span></div></div>';
		if (fondu) remplacer(html);
		else $('#vue').innerHTML = html;
		if (S.dernierEclats) plus(fondu ? 60 + (lots.length - 1) * 110 + 500 : 300, function () { animerEclats($('#vue > :last-child')); });
		if (entree) {
			var meilleur = lots.slice().sort(function (a, b) { return pal(a.p).rang - pal(b.p).rang; })[0];
			var feter = function () {
				Son.revele(meilleur.p);
				if (meilleur.p === 'M') { fete(true); Fx.canons(70, ['#FFD166', '#FFE29A', '#22C9BE', '#7FE8DC', '#FF8A4C', '#F4F7F3']); plus(600, function () { Fx.pluie(70, ['#FFD166', '#FFE29A', '#22C9BE', '#FF8A4C']); }); }
			};
			if (fondu) plus(60 + (lots.length - 1) * 110 + 260, feter); else feter();
		}
	}
	K.passer = function () {
		if (S.phase === 'roule' || S.phase === 'voies') {
			arreterTout();
			if (S.finRail) S.finRail();
			if (S.arrivee) S.arrivee();
		} else if (S.phase === 'etoile') {
			arreterTout();
			if (S.apresEtoile) S.apresEtoile();
		} else if (S.phase === 'dix') {
			arreterTout();
			var c2 = caisse(S.sel);
			
			if (S.lots.some(function (l) { return l.p === 'S'; })) { reveleSecret(c2, S.lots, null); return; }
			if (S.lots.some(function (l) { return l.p === 'M'; })) { fete(true); }
			bilan(c2, S.lots, true);
		}
	};

	 
	var A = {
		onglet: function (d) {
			Son.clic();
			if (d.v === 'arsenal' && !S.armeChoisie && S.objets.length) { S.arme = skin(S.objets[0].ref).arme; S.skinSel = null; S.copieSel = null; }
			if (d.v === 'marche') chargerMarche(true);
			
			if (d.v === 'cles' && d.x2 && caisse(S.selCle).evenement) S.selCle = premiere();
			aller(d.v);
		},
		caisse: function (d) {
			var c = caisse(+d.i), m = moment(c);
			Son.clic();
			if (noel(c)) m = null; if (m === 'pendant') Son.feu(); else if (m === 'avant') Son.braise();
			aller('caisse', { sel: +d.i, voir: null, panneau: null, pack: 0 });
		},
		
		voisine: function (d) {
			var l = ordinaires(true), k = l.indexOf(S.sel);
			Son.clic(); S.sel = l[((k < 0 ? 0 : k + (+d.d)) + l.length) % l.length]; S.voir = null; S.panneau = null; S.pack = 0; S.erreurUc = null; S.vueRendue = null; rendre();
		},
		
		voir: function (d) { if (!S.cat.skins[d.id]) return; Son.clic(); S.voir = S.voir === d.id ? null : d.id; rendre(); },
		voirCaisse: function () { Son.clic(); S.voir = null; rendre(); },
		panneau: function (d) { Son.clic(); S.panneau = d.v; S.erreurUc = null; rendre(); },
		
		evtCles: function (d) { aller('caisse', { sel: +d.i }); if (S.vue === 'caisse' && enVente(caisse(S.sel))) manque(); },
		mult: function (d) { Son.clic(); S.mult = +d.m; rendre(); },
		
		
		
		cosmSon: function () {
			S.cosmSon = !S.cosmSon;
			if (S.cosmSon && !Son.actif()) { S.cosmSon = false; K.toast('Le son du menu est coupé'); return; }
			majSonClips();
		},
		rapide: function () { Son.clic(); S.cfg.rapide = !S.cfg.rapide; envoyer('reglage', { rapide: S.cfg.rapide }); rendre(); },
		ouvrir: function () { K.ouvrir(); },
		manque: function (d) { manque(d && d.pack != null ? +d.pack : null); },
		passer: function () { K.passer(); },
		rouvrir: function () { K.rouvrir(); },
		suiteSecret: function () { if (S.suiteSecret) { Son.clic(); S.suiteSecret(); } },
		encore: function () { K.rouvrir(); },
		selCle: function (d) { Son.clic(); S.selCle = +d.i; rendre(); },
		pack: function (d) { Son.clic(); S.pack = +d.i; rendre(); },
		modeCles: function (d) { Son.clic(); S.modeCles = d.v === 'dollars' ? 'dollars' : 'kristaux'; rendre(); },
		nbDollars: function (d) { Son.clic(); S.nbDollars = +d.n || 1; rendre(); },
		clesDollars: function () { Son.clic(); aller('cles', caisse(S.selCle).dollars ? { modeCles: 'dollars' } : { modeCles: 'dollars', selCle: caisseId(laMoinsChere()) }); },
		payer: function () { var lp = packsDe(caisse(S.selCle)); acheterOuRecharger(S.selCle, lp[Math.min(S.pack, lp.length - 1)]); },
		
		kristaux: function () { Son.clic(); envoyer('ouvrirKristaux', {}); },
		majeur: function (d, el) {
			S.cfg.majeur = !S.cfg.majeur; envoyer('reglage', { majeur: S.cfg.majeur }); Son.clic();
			if (el) el.classList.toggle('on', S.cfg.majeur);
			
			if (S.credits) majPaiement();
		},
		
		dollars: function (d, el) {
			var c = caisse(S.sel), lp = packsDe(c), nd = lp[Math.min(S.pack, lp.length - 1)].n, cout = nd * c.dollars;
			if (!c.dollars) return;
			if (cout > S.cat.marche.plafond) { Son.erreur(); K.toast('En $, ' + cleTxt(Math.floor(S.cat.marche.plafond / c.dollars)) + ' au plus d\'un coup', 'rouge'); return; }
			if (S.argent < cout) { Son.erreur(); K.toast('Il te manque ' + argent(cout - S.argent), 'rouge'); return; }
			Son.clic();
			if (el && !el.classList.contains('sur')) {
				el.classList.add('sur'); el.querySelector('span').textContent = 'Confirmer';
				setTimeout(function () { if (el.parentNode && el.classList.contains('sur')) { el.classList.remove('sur'); el.querySelector('span').textContent = 'Avec ton argent du jeu'; } }, 3000);
				return;
			}
			S.panneau = null; S.mult = nd > 10 ? 10 : nd;
			envoyer('acheter', { caisse: c.id, nombre: nd });
		},

		jour: function () { Son.clic(); envoyer('jour', {}); },
		equiper: function (d) { envoyer('equiper', { id: +d.id }); },
		desequiper: function (d) { envoyer('equiper', { id: +d.id, retirer: true }); },
		arme: function (d) { Son.clic(); S.arme = d.n; S.armeChoisie = true; S.skinSel = null; S.copieSel = null; rendre(); },
		voirSkin: function (d) { Son.clic(); S.skinSel = d.id; S.copieSel = null; rendre(); },
		
		voirCopie: function (d) { Son.clic(); S.copieSel = +d.id; rendre(); },
		cPalier: function (d) { Son.clic(); S.contrat.palier = d.p; S.contrat.choix = []; rendre(); },
		cChoisir: function (d) {
			var k = S.contrat, id = +d.id, i = k.choix.indexOf(id);
			var ajoute = false;
			if (i >= 0) k.choix.splice(i, 1); else if (k.choix.length < 10) { k.choix.push(id); ajoute = true; Son.tic(true); } else { Son.erreur(); return; }
			majContrat(ajoute ? id : null);
		},
		cRetirer: function (d) { var k = S.contrat, i = k.choix.indexOf(+d.id); if (i >= 0) { k.choix.splice(i, 1); Son.clic(); majContrat(null); } },
		cRemplir: function () { var k = S.contrat; k.choix = eligibles(k.palier).slice(0, 10).map(function (o) { return o.id; }); Son.piece(); majContrat(-1); },
		cSigner: function () {
			var k = S.contrat;
			if (k.choix.length !== 10 || S.attente) return;
			S.attente = true; Son.cle();
			document.querySelectorAll('.emplacement.plein').forEach(function (e, i) { setTimeout(function () { e.classList.add('aspire'); Son.tic(); }, i * 45); });
			setTimeout(function () { envoyer('contrat', { ids: k.choix.slice() }); }, 520);
		},
		mPalier: function (d) { Son.clic(); S.marche.palier = d.p; chargerMarche(true); rendre(); },
		mTri: function (d) { Son.clic(); S.marche.tri = +d.t; chargerMarche(true); rendre(); },
		mMiennes: function () { Son.clic(); S.marche.miennes = !S.marche.miennes; chargerMarche(true); rendre(); },
		mPlus: function () { Son.clic(); S.marche.page += 1; chargerMarche(false); },
		mAcheter: function (d) { Son.clic(); var a = S.marche.liste.filter(function (x) { return x.id === +d.id; })[0]; if (a) ouvrirAchat(a); },
		mConfirmer: function () { var md = S.modale; if (md && md.genre === 'achat') { Son.clic(); envoyer('marcheAcheter', { annonce: md.id, attendu: md.prix }); modale(null); } },
		mRetirer: function (d) { Son.clic(); envoyer('marcheRetirer', { annonce: +d.id }); },
		mVendreObjet: function (d) { Son.clic(); ouvrirVente(S.objets.filter(function (o) { return o.id === +d.id; })[0]); },
		mPrixVal: function (d) { var i = $('#mPrix'); if (i) { i.value = argent(+d.v).replace(/\s?\$$/, ''); majVente(); } },
		mVendre: function () { var md = S.modale, v = majVente(); if (!md || !v) { Son.erreur(); return; } Son.clic(); envoyer('marcheMettre', { objet: md.id, demande: v }); modale(null); },
		mFermer: function () { Son.clic(); modale(null); },
		rVendreObjet: function (d) { Son.clic(); ouvrirRapide(S.objets.filter(function (o) { return o.id === +d.id; })[0]); },
		rConfirmer: function () { var md = S.modale; if (md && md.genre === 'rapide') { Son.piece(); envoyer('venteRapide', { objet: md.id, attendu: md.prix }); modale(null); } },
		oPack: function (d) { if (S.unclicEnCours) return; Son.clic(); S.modale.pack = +d.i; S.erreurUc = null; S.oublier = false; offre(); },
		oPayer: function () {
			var md = S.modale, p = packsDe(caisse(md.i))[md.pack];
			
			
			if (acheterOuRecharger(md.i, p)) modale(null);
		},
		oDollars: function () {
			var md = S.modale, c = caisse(md.i), nd = md.nd || 1, cout = nd * c.dollars;
			if (!c.dollars) return;
			if (cout > S.cat.marche.plafond) { Son.erreur(); K.toast('En $, ' + cleTxt(Math.floor(S.cat.marche.plafond / c.dollars)) + ' au plus d\'un coup', 'rouge'); return; }
			if (S.argent < cout) { Son.erreur(); K.toast('Il te manque ' + argent(cout - S.argent), 'rouge'); return; }
			Son.clic(); envoyer('acheter', { caisse: c.id, nombre: nd }); modale(null);
		},
		oToutes: function () { var md = S.modale; Son.clic(); modale(null); quitterPhase(); aller('cles', { selCle: md.i, pack: md.pack, modeCles: 'kristaux' }); },
		son: function () { Son.reglage(!Son.actif()); S.cfg.son = Son.actif(); envoyer('reglage', { son: Son.actif() }); entete(); if (Son.actif()) Son.clic(); },
		
		ville: function () {
			if (S.villeAttente || S.attente || S.phase || !S.borne) return;
			var c = caisse(S.sel), m = MULTS_BORNE.indexOf(S.mult) >= 0 ? S.mult : 1;
			if (nbCles(S.sel) < m) { manque(); return; }
			Son.reveiller(); Son.cle();
			S.villeAttente = true;
			var jeton = S.villeJeton = (S.villeJeton || 0) + 1;
			envoyer('ouvrirVille', { caisse: c.id, nombre: m });
			rendre();
			setTimeout(function () {
				if (!S.villeAttente || S.villeJeton !== jeton) return;
				S.villeAttente = false;
				Son.erreur(); K.toast("Le grand écran n'a pas répondu : réessaie.", 'rouge');
				if (!S.phase && S.vue === 'caisse') rendre();
			}, 6000);
		},
		ici: function () { if (!S.villeAttente) K.ouvrir(); },
		
		ucAutre: function () {
			if (S.unclicEnCours) return;
			if (S.modale && S.modale.genre === 'offre') { var md = S.modale, c = caisse(md.i), p = packsDe(c)[md.pack]; if (payerSiMajeur(c.id, p.n)) modale(null); }
			else A.payer();
		},
		ucOublier: function () { if (S.unclicEnCours) return; Son.clic(); S.oublier = true; S.erreurUc = null; majPaiement(); },
		ucGarder: function () { Son.clic(); S.oublier = false; majPaiement(); },
		ucOublierOui: function () {
			Son.clic(); envoyer('oublierCarte', {});
			if (S.unclic) S.unclic.carte = null;
			S.oublier = false;
			K.toast('Carte oubliée : la prochaine fois, ce sera la page de paiement');
			majPaiement();
		},
		
		payeOuvrir: function () {
			var md = S.modale;
			if (!md || md.genre !== 'paye' || nbCles(md.i) < md.mult) return;
			Son.clic(); modale(null);
			if (S.phase) quitterPhase();
			S.sel = md.i; S.mult = md.mult; S.vue = 'caisse';
			rendre();
			if (S.borne) A.ville(); else K.ouvrir();
		},
		
		clVoir: function (d) {
			var id = +d.id, L = S.cl.liste, j = L ? L.liste.filter(function (x) { return x.id === id; })[0] : null;
			if (S.cl.sel === id) return;
			Son.clic(); clChoisir(id, j); clMarquer(); clMajColl();
		},
		clFiltre: function (d) { if ((d.p || '') === S.cl.filtre) return; Son.clic(); S.cl.filtre = d.p || ''; clMajColl(); },
		clFiche: function (d) { Son.clic(); clFiche(+d.i); },
		
		clMoi: function () {
			var cl = S.cl, m = cl.moi;
			if (!m) return;
			Son.clic();
			var dans = m.r && m.r <= CL_PAGE && !!cl.liste;
			if (dans) cl.versMoi = true;
			var L = cl.liste, j = L ? L.liste.filter(function (x) { return x.id === m.id; })[0] : null;
			clChoisir(m.id, j || { id: m.id, r: m.r, nom: '…', v: m.v, t: m.t, n: m.n });
			if (dans) clMajListe(true); else clMarquer();
			clMajColl();
		},
		
		clCaisse: function (d) { modale(null); A.caisse(d); },
		fermer: function () { envoyer('fermer', {}); }
	};
	K.rouvrir = function () {
		var n = S.lots.length > 1 ? S.lots.length : 1;
		if (S.attente || nbCles(S.sel) < n) { if (!S.attente) manque(); return; }
		arreterTout();
		fete(false);
		S.phase = 'eclate'; S.vue = 'caisse'; S.mult = n;
		var b = document.querySelector('#vue > :last-child .principal'); if (b) b.classList.add('appuye');
		K.ouvrir(true);
	};
	
	
	
	K.sortir = function () {
		var f = $('#fen');
		if (f.animate) f.animate([{ opacity: 1, transform: 'none' }, { opacity: 0, transform: 'translateY(10px) scale(.98)' }], { duration: 150, easing: 'ease-in', fill: 'forwards' });
	};
	K.dormir = function () {
		K.dort = true;
		lacher();
		if (S.modale) modale(null);
		if (S.phase) { quitterPhase(); S.vue = S.vue === 'contrat' ? 'contrat' : 'caisse'; rendre(true); }
		S.attente = false;
		Son.reglage(false);
		
		
		var f = $('#fen');
		if (f.getAnimations) f.getAnimations().forEach(function (a) { a.cancel(); });
		
		window.KAVEN_DORT = true;
		[].forEach.call(document.querySelectorAll('video, audio'), function (m) { try { m.pause(); } catch (x) {} });
		maj3D();
	};
	K.reveiller = function (vue, cid) {
		K.dort = false;
		S.actif = true; vu('f9');
		if (!S.cat) return;   
		Son.reglage(S.cfg.son);
		var i = cid ? caisseId(cid) : -1, avant = S.vue + ':' + S.sel;
		if (i >= 0) { S.vue = 'caisse'; S.sel = i; }
		else if (vue) S.vue = vue === 'cles' ? 'liste' : vue;
		
		else if (S.vue === 'classement') S.vue = 'liste';
		
		
		if (S.vue === 'classement') { clOuvrir(); avant = null; S.vueRendue = null; }
		
		
		if (S.vue + ':' + S.sel !== avant) rendre(true);
		else reparerImages();
		demander(S.vue);
		envoyer('creditsEtat', {});
		
		
		var f = $('#fen');
		if (f.getAnimations) f.getAnimations().forEach(function (a) { a.cancel(); });
		if (f.animate) f.animate([{ transform: 'translateY(16px) scale(.97)' }, { transform: 'none' }], { duration: 220, easing: 'cubic-bezier(.2,1.2,.4,1)' });
		battre();
		setTimeout(maj3D, 240);
		window.KAVEN_DORT = false;
		setTimeout(jouerClips, 60);
	};
	K.echap = function () {
		if (S.modale) { modale(null); return true; }
		
		if (S.vue === 'classement' && !S.phase) return false;
		if (S.phase === 'roule' || S.phase === 'voies' || S.phase === 'dix') { K.passer(); return true; }
		if (S.phase === 'etoile') { K.passer(); return true; }
		if (S.phase === 'arret' || S.phase === 'eclate') return true;
		if (S.suiteSecret) { S.suiteSecret(); return true; }
		if (S.phase) { var deContrat = S.lots[0] && S.lots[0].contrat; quitterPhase(); S.vue = deContrat ? 'contrat' : 'caisse'; rendre(true); return true; }
		if (S.vue === 'caisse') { aller('liste'); return true; }
		if (S.vue !== 'liste') { aller('liste'); return true; }
		return false;
	};

	document.addEventListener('click', function (e) {
		
		if (e.target.id === 'modale' && S.modale && S.modale.genre === 'fiche') { Son.clic(); modale(null); return; }
		var t = e.target.closest('[data-a]');
		if (!t || t.disabled) return;
		if (!S.actif) { S.actif = true; vu('f9'); }
		var f = A[t.getAttribute('data-a')];
		if (f) f(t.dataset, t);
	});
	
	document.addEventListener('wheel', function (e) {
		var l = e.target.closest && e.target.closest('.exemplaires .liste');
		if (l && l.scrollWidth > l.clientWidth) { l.scrollLeft += e.deltaY; e.preventDefault(); }
	}, { passive: false });
	var rechercheId = 0;
	document.addEventListener('input', function (e) {
		if (e.target.id === 'mRecherche') {
			var id = ++rechercheId, v = e.target.value;
			setTimeout(function () { if (id === rechercheId) { S.marche.texte = v; chargerMarche(true); } }, 350);
		} else if (e.target.id === 'mPrix') majVente();
	});
	var survolDernier = null;
	document.addEventListener('mouseover', function (e) { survolerClip(e.target.closest ? e.target.closest('.ouvrable[data-id]') : null); });
	document.addEventListener('mouseover', function (e) {
		var t = e.target.closest('[data-a]');
		if (t && t !== survolDernier) { Son.survol(); if (t.classList.contains('hero-evt') || t.classList.contains('tuile-evt')) Son.braise(); }
		survolDernier = t;
	});
	document.addEventListener('keydown', function (e) {
		if (S.modale) {
			
			if (e.keyCode === 13) {
				e.preventDefault();
				var g = S.modale.genre;
				if (g === 'vente') A.mVendre(); else if (g === 'offre') A.oPayer(); else if (g === 'paye') A.payeOuvrir(); else if (g === 'achat') A.mConfirmer(); else modale(null);
			}
			else if (e.keyCode === 27 && !window.kaven) modale(null);
			return;
		}
		if (e.target && e.target.tagName === 'INPUT') return;
		if (e.keyCode === 13) {
			e.preventDefault();
			if (S.suiteSecret) S.suiteSecret();
			else if ((S.phase === 'revele' || S.phase === 'bilan') && !(S.lots[0] && S.lots[0].contrat)) K.rouvrir();
			else if (!S.phase && S.vue === 'caisse' && S.borne) A.ville();
			else if (!S.phase && S.vue === 'caisse') { if (nbCles(S.sel) >= S.mult) K.ouvrir(); else manque(); }
		} else if (e.keyCode === 32) { e.preventDefault(); K.passer(); }
		
		else if (e.keyCode === 27 && !window.kaven) { if (!K.echap()) envoyer('fermer', {}); }
	});

	

	var SP = { W: 2400, H: 280, bx: 560, cx: 1010, cy: 140, objL: 420, objH: 236 };
	
	function aleaGraine(a) {
		return function () {
			a = a + 0x6D2B79F5 | 0;
			var t = Math.imul(a ^ a >>> 15, 1 | a);
			t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t;
			return ((t ^ t >>> 14) >>> 0) / 4294967296;
		};
	}
	function laPlusChere() { var m = caisse(premiere()); S.cat.caisses.forEach(function (c) { if (!c.evenement && !c.retiree && c.prix > m.prix) m = c; }); return m.id; }
	function vueSpectRepos(d) {
		var fil = (d.fil || []).filter(function (f) { return S.cat.skins[f.ref]; }).slice(0, 5);
		var tuiles = fil.map(function (f) {
			var s = skin(f.ref), P = pal(f.p);
			return '<div class="tuile" style="background: radial-gradient(110% 80% at 50% 120%, rgba(' + P.rgb + ',.24), transparent 65%), ' + (f.p === 'S' ? '#200C0D' : '#12313B') + ';border-color:rgba(' + P.rgb + ',' + (f.p === 'S' ? '.75' : f.p === 'M' ? '.5' : '.14') + ')">' +
				'<img src="' + imgSkin(f.ref) + '"><span class="a">' + esc(quoi(f.ref).toUpperCase()) + '</span><span class="s" style="color:' + P.titre + '">' + esc(s.nom) + '</span>' +
				'<span class="q">' + esc(f.qui || '') + '</span><span class="trait" style="background:' + P.c + '"></span></div>';
		}).join('');
		var file = (d.file || []).slice(0, 3);
		return '<div class="vue spect-repos">' +
			'<div class="sp-appel"><span class="vign"><img src="' + imgCaisse(laPlusChere()) + '"></span><span class="col"><span class="qui">LA BORNE EST SUR LA PLACE</span>' +
			'<b>OUVRE TA CAISSE ICI</b><span class="sous">Devant toute la ville · touche E à la borne</span></span></div>' +
			'<div class="sp-fil"><span class="etiquette">LES DERNIERS GROS TIRAGES DE LA VILLE</span><div class="rang">' +
			(tuiles || '<span class="sp-rien">' + etoile(40) + 'Le prochain gros tirage passe ici.</span>') + '</div></div>' +
			(file.length ? '<div class="sp-file"><span>ENSUITE</span>' + file.map(function (n) { return '<b>' + esc(n) + '</b>'; }).join('') + '</div>' : '') +
			'</div>';
	}
	function spectRepos(d) {
		S.spectRepos = d || {};
		if (S.phase) return;
		var v = $('#vue');
		if (!v.firstElementChild) { v.innerHTML = vueSpectRepos(S.spectRepos); decoder(v); return; }
		decoder(remplacer(vueSpectRepos(S.spectRepos)));
	}
	
	function spectOuvre(d) {
		var i = caisseId(d.caisse), lots = sansStatTrak((d.lots || []).slice(0, 5));
		if (i < 0 || !lots.length) return;
		quitterPhase();
		S.sel = i;
		S.spect.qui = d.qui || '';
		lots.forEach(function (l, k) { l.id = -100 - k; l.nouveau = false; });
		var c = caisse(i), lancer;
		alea = aleaGraine((+d.graine || 1) | 0);
		try { lancer = lots.length === 1 ? rouler(c, lots[0]) : voies(c, lots); }
		finally { alea = Math.random; }
		Son.lancer();
		lancer();
	}
	
	function bilanSpect(c, lots, entree, fondu) {
		S.phase = 'bilan';
		var n = lots.length, noms = { S: ['Secret', 'Secrets'], M: ['Mythique', 'Mythiques'], L: ['Légendaire', 'Légendaires'], E: ['Épique', 'Épiques'], R: ['Rare', 'Rares'], C: ['Commun', 'Communs'] };
		var compte = ORDRE.map(function (p) { return { p: p, n: lots.filter(function (l) { return l.p === p; }).length }; }).filter(function (q) { return q.n; });
		var ordre = lots.map(function (l, i) { return i; }).sort(function (a, b) { return pal(lots[b].p).rang - pal(lots[a].p).rang; });
		var delai = function (i) { return fondu ? 60 + ordre.indexOf(i) * 110 : 0; };
		var l = n >= 5 ? 1400 : 960;
		var html = '<div class="ouverture vue">' + enteteOuverture(c, n + ' caisses d\'un coup') +
			'<div class="dix grand" style="grid-template-columns:repeat(' + n + ', minmax(0, 1fr));left:' + (SP.bx + (1400 - l) / 2) + 'px;width:' + l + 'px">' +
			lots.map(function (lot, i) { return carteLot(c, lot, i, true, delai(i)); }).join('') + '</div>' +
			'<div class="comptes">' + compte.map(function (q, i) { var P = PAL[q.p]; return '<span style="color:' + P.c + ';background:rgba(' + P.rgb + ',.1);animation-delay:' + (i * 60) + 'ms"><i style="background:' + P.c + '"></i>' + q.n + ' ' + noms[q.p][q.n > 1 ? 1 : 0] + '</span>'; }).join('') + '</div></div>';
		remplacer(html);
		if (entree) {
			var meilleur = lots.slice().sort(function (a, b) { return pal(a.p).rang - pal(b.p).rang; })[0];
			plus(60 + (n - 1) * 110 + 260, function () {
				Son.revele(meilleur.p);
				if (meilleur.p === 'M') { fete(true); Fx.canons(70, ['#FFD166', '#FFE29A', '#22C9BE', '#7FE8DC', '#FF8A4C', '#F4F7F3']); plus(600, function () { Fx.pluie(70, ['#FFD166', '#FFE29A', '#22C9BE', '#FF8A4C']); }); }
			});
		}
	}
	function initSpect() {
		S.spect = { qui: '' };
		S.vue = 'spect';
		S.cfg.rapide = false;
		document.body.classList.add('spect');
		Fx.scene(SP.W, SP.H, { x: 0, y: 0, l: SP.W, h: SP.H });
		ajuster();
		prechargement();
		spectRepos(S.spectRepos || {});
	}

	 
	
	
	function sansStatTrak(l) { (l || []).forEach(function (o) { if (o && portable(o.ref)) o.st = false; }); return l; }
	function appliquerEtat(d) {
		if (d.cles) S.cles = d.cles;
		if (d.argent != null) S.argent = d.argent;
		if (d.objets) S.objets = sansStatTrak(d.objets);
		if (d.restants) S.restants = d.restants;
		if (d.jour) S.jour = d.jour;
		if (d.maintenant) S.horloge = Date.now() / 1000 - d.maintenant;
		if (d.eclats != null) S.eclats = d.eclats;
		if (d.premierAchat != null) S.premierAchat = d.premierAchat;
		if (d.fil) S.fil = d.fil.map(function (f) { f.moi = f.moi || (!!f.sid && f.sid === S.cfg.sid); return f; });
	}
	var enAttente = [];
	K.recevoir = function (type, donnees) {
		var d = typeof donnees === 'string' ? JSON.parse(donnees) : donnees;
		if (type !== 'init' && !S.cat) { enAttente.push([type, d]); return; }
		if (type === 'init') {
			S.cat = d.catalogue;
			promoCles(S.cat);
			for (var k in d.config) S.cfg[k] = d.config[k];
			Son.reglage(S.cfg.son, S.cfg.volume);
			
			if (S.cfg.spect) { initSpect(); var f0 = enAttente; enAttente = []; f0.forEach(function (m) { K.recevoir(m[0], m[1]); }); return; }
			appliquerEtat(d.etat || {});
			
			S.sel = S.selCle = premiere();
			if (d.ouvrir && d.ouvrir.caisse) { var i = caisseId(d.ouvrir.caisse); if (i >= 0) { S.vue = 'caisse'; S.sel = i; } }
			if (d.ouvrir && d.ouvrir.vue) S.vue = d.ouvrir.vue === 'cles' ? (d.ouvrir.caisse ? 'caisse' : 'liste') : d.ouvrir.vue;
			if (S.vue === 'classement') clOuvrir();
			prechargement();
			rendre();
			demander(S.vue);
			envoyer('creditsEtat', {});
			var file = enAttente; enAttente = [];
			file.forEach(function (m) { K.recevoir(m[0], m[1]); });
		} else if (type === 'etat') {
			var avantCles = totalCles(), avantArgent = S.argent;
			appliquerEtat(d);
			entete();
			if (totalCles() > avantCles) bump('.pil.cles');
			if (S.argent !== avantArgent) bump('.pil.argent');
			
			
			var sig = JSON.stringify([d.cles, d.objets, d.restants, d.jour, d.fil, d.eclats, d.premierAchat, S.vue === 'caisse' ? S.argent : 0]);
			
			if (!S.phase && sig !== S.sigEtat && S.vue !== 'classement') rafraichir();
			S.sigEtat = sig;
			
			if (S.modale && S.modale.genre === 'paye') mPaye();
			essaiAuto();
		} else if (type === 'resultat') {
			S.attente = false;
			S.dernierEclats = d.eclats || null;
			var c = caisse(caisseId(d.caisse)), lots = sansStatTrak(d.objets);
			lots.forEach(function (l) { l.nouveau = l.nouveau || false; });
			var reste = Math.max(0, 560 - (Date.now() - (S.depart || 0)));
			S.phase = 'eclate'; entete();
			var lancer = lots.length === 1 ? rouler(c, lots[0]) : lots.length === 10 ? dix(c, lots) : voies(c, lots);
			plus(reste, lancer);
		} else if (type === 'refus') {
			S.attente = false;
			if (S.villeAttente) { S.villeAttente = false; S.villeJeton = (S.villeJeton || 0) + 1; }
			if (S.unclicEnCours) { S.unclicEnCours = null; majPaiement(); }
			if (S.phase === 'eclate') S.phase = null;
			Son.erreur();
			K.toast(d.texte || 'Refusé.', 'rouge');
			rendre();
		} else if (type === 'cles') {
			if (S.phase && S.phase !== 'revele' && S.phase !== 'bilan' && S.dernierEclats && S.dernierEclats.offertes > 0) { S.clesDifferees = d; return; }
			Son.piece();
			K.toast('+' + cleTxt(d.nombre) + ' ' + d.nom, 'or');
			var depuis = document.querySelector('.paye-ok, .payer, .k2-dollars, .k2-jour .b3d');
			for (var q = 0; q < Math.min(6, d.nombre || 1); q++) (function (q) { setTimeout(function () { voler(depuis); }, q * 90); })(q);
		} else if (type === 'equipe') {
			Son.clic();
			S.lots.forEach(function (l) { if (l.id === d.id) l.equipe = !d.retire; });
			
			K.toast(d.cosm || estCosm(d.ref) ? (d.retire ? d.nom + ' : retiré' : 'Tu portes : ' + d.nom) : estGant(d.ref) || d.arme === GANTS ? (d.retire ? 'Gants retirés' : 'Tu portes les ' + (d.ref ? nomComplet(d.ref) : d.nom)) : d.retire ? 'Retiré' : d.nom + ' est sur ton ' + d.arme);
			if (S.phase === 'revele') { quitterPhase(); S.vue = 'caisse'; }
			rendre();
]==]

