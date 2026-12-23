-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/81-caisses-web-012.lua

KAVEN = KAVEN or {}
KAVEN.CaissesWeb = KAVEN.CaissesWeb or {}
KAVEN.CaissesWeb[12] = [==[

	function offre() {
		var md = S.modale, c = caisse(md.i), lp = packsDe(c), p = lp[md.pack], pm = S.cat.premierMax || 10;
		var nd = md.nd || 1, cout = nd * (c.dollars || 0), trop = cout > S.cat.marche.plafond, assez = S.argent >= cout, e = c.evenement, sec = secretDe(c);
		var packs = lp.map(function (q, i) {
			var bonus = premierDouble(c) ? Math.min(q.n, pm) : 0;
			return '<button class="o-pack' + (i === md.pack ? ' on' : '') + '" data-a="oPack" data-i="' + i + '"><b>' + q.n + '</b><span>' + (q.n > 1 ? 'clés' : 'clé') + (q.r ? ' · −' + Math.round(q.r * 100) + ' %' : '') + '</span>' +
				(bonus ? '<em class="double">+' + bonus + '</em>' : '') + '<u>' + prixK(q.k, 13) + '</u>' + '</button>';
		}).join('');
		modale('<div class="offre" style="--amb:' + c.amb + '"><div class="o-tete"><span class="vign" style="background:radial-gradient(closest-side, rgba(' + c.amb + ',.42), transparent)"><img src="' + imgCaisse(c.id) + '"></span>' +
			'<span><span class="k">' + (e ? 'ÉDITION ' + esc(e.edition) : 'PLUS DE CLÉ') + '</span>' + (e ? feuTxt(c.nom, '', noel(c)) : '<b style="color:' + c.accent + '">' + esc(c.nom) + '</b>') +
			'<span class="o-sous">' + (caisseCosm(c) ? 'Un cosmétique à chaque clé. Encore une ?' : caisseGants(c) ? 'Jusqu\'à -' + reculMax(c) + ' % de recul. Encore une ?' : 'Jusqu\'à +' + bonusMax(c) + ' % de dégâts. Encore une ?') + '</span></span></div>' +
			(premierDouble(c) ? '<div class="premier">' + etoile(16, '#3A2600') + '<span><b>Premier achat : tes clés sont doublées</b><small>une seule fois, jusqu\'à ' + pm + ' clés offertes</small></span></div>' : '') +
			'<div class="o-packs">' + packs + '</div>' +
			paiementHtml('offre', md.i, p) +
			(c.dollars ? '<button class="o-dollars' + (assez && !trop ? '' : ' court') + '" data-a="oDollars">' + ico('pieces', 16, 2.4) + '<span>ou ' + cleTxt(nd) + ' avec ton argent du jeu</span><b>' + (trop ? 'trop d\'un coup en $' : argent(cout)) + '</b></button>'
				: e ? '<div class="o-evt">' + ico('sablier', 16, 2.4) + '<span>Se termine dans ' + rebours(e.fin) + '</span>' + (sec ? pierres(sec.id, 15) : '') + '</div>' : '') +
			'<div class="o-bas">' + (parCreditsPret(p.k) ? '<span>18 ans et plus · ce que tu gagnes reste dans le jeu</span>' : '<span></span>') +
			'<span class="liens"><button data-a="oToutes">Toutes les clés</button><button data-a="mFermer">Plus tard</button></span></div></div>', 'large');
	}

	

	
	function unClic(prix) {
		var u = S.unclic;
		if (!u || u.indisponible || !u.carte) return null;
		var r = +u.remise || 0, net = Math.round(prix * (100 - r) / 100);
		return { net: net, remise: r, carte: u.carte, marque: u.marque, max: +u.max || 0, reste: +u.reste || 0, ok: net <= (+u.max || 0) && net <= (+u.reste || 0) };
	}
	function unClicPret(prix) { var u = unClic(prix); return u && u.ok && S.cfg.majeur ? u : null; }
	

	function parCredits(prix) {
		var k = S.credits;
		return k && !k.belgique && k.solde >= prix ? { solde: k.solde, reste: k.solde - prix } : null;
	}
	function parCreditsPret(prix) { return S.cfg.majeur ? parCredits(prix) : null; }
	
	function carteIco(marque) {
		var m = String(marque || '').toLowerCase();
		var dedans = m.indexOf('visa') >= 0 ? '<rect x="1" y="1" width="28" height="18" rx="3" fill="#1A1F71"/><rect x="1" y="5" width="28" height="3" fill="#F7B600"/>'
			: m.indexOf('master') >= 0 ? '<rect x="1" y="1" width="28" height="18" rx="3" fill="#1B1B1B"/><circle cx="12" cy="10" r="5" fill="#EB001B"/><circle cx="18" cy="10" r="5" fill="#F79E1B" fill-opacity=".9"/>'
			: '<rect x="1" y="1" width="28" height="18" rx="3" fill="#0F2A33"/><rect x="1" y="5" width="28" height="3" fill="#7FE8DC"/>';
		return '<svg width="21" height="14" viewBox="0 0 30 20">' + dedans + '</svg>';
	}
	
	
	function paiementHtml(lieu, i, q) {
		var off = lieu === 'offre', cls = off ? 'o-payer' : 'payer', cr = parCredits(q.k), k = S.credits;
		if (cr && S.cfg.majeur) {
			var envoiC = !!S.unclicEnCours;
			return (off ? '' : caseMajeur()) + '<div class="uc ' + lieu + '"><button class="b3d or maintenir ' + cls + (envoiC ? ' envoye' : '') + '"' + (envoiC ? ' disabled' : '') + ' data-mode="credits" data-caisse="' + i + '" data-n="' + q.n + '">' +
				'<span class="remplir"></span><b>' + (envoiC ? 'PAIEMENT EN COURS…' : (MULTS.indexOf(q.n) >= 0 && !S.borne ? 'ACHETER ET OUVRIR' : 'ACHETER ' + cleTxt(q.n).toUpperCase())) + '</b>' +
				'<span class="carte-l">' + 'Garde appuyé · ' + kristal(15) + nombre(q.k) + '</span></button>' +
				'<div class="uc-ligne">' + (S.erreurUc ? '<span class="faux">' + esc(S.erreurUc) + '</span>' : '<span>' + (envoiC ? 'Ne ferme pas le menu' : 'Il t\'en restera ' + creditsTxt(cr.reste)) + '</span>') +
				'</div></div>';
		}
		
		
		var erreurK = S.erreurUc ? '<span class="uc-astuce faux">' + esc(S.erreurUc) + '</span>' : '';
		if (k && k.belgique) {
			
			var be = "Les caisses payantes sont interdites en Belgique : tes Kristaux venus d'une carte belge ne paient pas de clés." + (caisse(i).dollars ? " Avec ton argent du jeu, oui." : "");
			return off ? '<div class="uc offre"><span class="uc-astuce">' + be + '</span></div>' : '<span class="note uc-astuce">' + be + '</span>';
		}
		var manqueK = k ? Math.max(0, q.k - k.solde) : 0;
		var bouton = cr
			? '<button class="b3d turq ' + cls + '" data-a="' + (off ? 'oPayer' : 'payer') + '">' + kristal(20) + 'Payer ' + nombre(q.k) + (off ? '<span class="kbd">ENTRÉE</span>' : '') + '</button>'
			: '<button class="b3d or ' + cls + ' recharger" data-a="' + (off ? 'oPayer' : 'payer') + '"><span class="reflet"></span>' + kristal(20) + 'Recharger' + (off ? '<span class="kbd">ENTRÉE</span>' : '') + '</button>';
		var ligne = cr ? 'Coche la case : tes ' + creditsTxt(k.solde) + ' paient ce pack, d\'un appui.'
			: !k ? 'Tes Kristaux arrivent…'
			: k.solde > 0 ? 'Tu as ' + creditsTxt(k.solde) + ' : il t\'en manque ' + nombre(manqueK) + '. Recharge, et tes clés sont à toi.'
			: 'Il te faut ' + creditsTxt(q.k) + '. Recharge, et tes clés sont à toi.';
		if (off) return '<div class="uc offre">' + caseMajeur() + bouton + (erreurK || '<span class="uc-astuce">' + ligne + '</span>') + '</div>';
		return caseMajeur() + bouton + (erreurK || '<span class="note uc-astuce">' + ligne + '</span>');
	}
	

	function paiementCarteHtml(lieu, i, q) {
		var off = lieu === 'offre', u = unClic(q.prix), pret = u && u.ok && S.cfg.majeur, cls = off ? 'o-payer' : 'payer', cr = null;
		if (pret && S.oublier) {
			return '<div class="uc-oublier ' + lieu + '"><span>Oublier <b>' + esc(u.carte) + '</b> ? La prochaine fois, tu paieras sur la page de paiement.</span>' +
				'<div class="rangee-m"><button class="bplat" data-a="ucGarder">Garder ma carte</button><button class="b3d turq" data-a="ucOublierOui"><b>Oublier</b></button></div></div>';
		}
		if (pret) {
			var envoi = !!S.unclicEnCours;
			return (off ? '' : caseMajeur()) + '<div class="uc ' + lieu + '"><button class="b3d or maintenir ' + cls + (envoi ? ' envoye' : '') + '"' + (envoi ? ' disabled' : '') + ' data-caisse="' + i + '" data-n="' + q.n + '">' +
				'<span class="remplir"></span><b>' + (envoi ? 'PAIEMENT EN COURS…' : 'MAINTIENS POUR PAYER ' + euros(u.net)) + '</b>' +
				'<span class="carte-l">' + carteIco(u.marque) + esc(u.carte) + (u.remise ? '<span class="fondateur">−' + u.remise + ' % fondateur</span>' : '') +
				(off && !u.remise ? ' · tes clés arrivent tout de suite' : '') + '</span></button>' +
				'<div class="uc-ligne">' + (S.erreurUc ? '<span class="faux">' + esc(S.erreurUc) + '</span>' : '<span>' + (envoi ? 'Ne ferme pas le menu' : off ? 'Garde le bouton appuyé une seconde' : 'Appuie une seconde') + '</span>') +
				'<span class="liens"><button class="autre" data-a="ucAutre">Autre carte</button><button data-a="ucOublier">Oublier ma carte</button></span></div></div>';
		}
		
		
		var astuce = '';
		if (S.unclic && !S.unclic.indisponible) {
			if (!u) astuce = off ? 'Coche « Enregistrer ma carte » sur la page de paiement : la prochaine fois, ce sera en un clic.' : 'Coche « Enregistrer ma carte » au paiement : la prochaine fois, en un clic';
			else if (!S.cfg.majeur) astuce = 'Coche la case : avec ta ' + esc(u.carte) + ', ce sera en un clic.';
			else if (u.net > u.max) astuce = 'En un clic jusqu\'à ' + euros(u.max) + ' : ce pack passe par la page de paiement.';
			else if (!off) astuce = 'Plafond du jour en un clic : ce pack passe par la page de paiement.';
			else astuce = u.reste > 0 ? 'En un clic, encore ' + euros(u.reste) + ' aujourd\'hui : ce pack passe par la page de paiement.' : 'Plus de paiement en un clic aujourd\'hui : ce pack passe par la page de paiement.';
		}
		
		var k = S.credits;
		if (cr) astuce = 'Coche la case : tes ' + creditsTxt(cr.solde) + ' paient ce pack, d\'un appui.';
		else if (k && !k.belgique && k.solde > 0 && !(u && u.ok)) {
			var assezPour = packsDe(caisse(i)).filter(function (q2) { return q2.prix <= k.solde; }).pop();
			astuce = assezPour ? 'Tes ' + creditsTxt(k.solde) + ' paient le pack de ' + cleTxt(assezPour.n) + '.' : 'Tu as ' + creditsTxt(k.solde) + ' : il en faut ' + nombre(q.prix) + ' pour ce pack.';
		}
		var erreur = S.erreurUc ? '<span class="uc-astuce faux">' + esc(S.erreurUc) + '</span>' : '';
		if (off) return '<div class="uc offre">' + caseMajeur() + '<button class="b3d turq o-payer" data-a="oPayer">Payer ' + euros(q.prix) + '<span class="kbd">ENTRÉE</span></button>' +
			(erreur || (astuce ? '<span class="uc-astuce">' + astuce + '</span>' : '')) + '</div>';
		return caseMajeur() + '<button class="b3d turq payer" data-a="payer">Payer ' + euros(q.prix) + '</button>' +
			(erreur || (astuce ? '<span class="note uc-astuce">' + astuce + '</span>' : S.premierAchat ? '' : '<span class="note">Paiement par carte, sécurisé · tes clés arrivent ici une minute après</span>'));
	}
	function euros(c) { return (c / 100).toFixed(2).replace('.', ',') + ' €'; }
	
	
	function majPaiement() {
		if (tenue) { S.majApres = true; return; }
		if (S.modale && S.modale.genre === 'offre') offre();
		else if (!S.modale && !S.phase && S.vue === 'caisse') rendre();
	}
	
	var tenue = null, TENUE = 600;   
	function tenir(b) {
		if (tenue || S.unclicEnCours || b.disabled) return;
		if (!S.cfg.majeur) { trembleMajeur(); return; }
		var jeton = {};
		tenue = { el: b, jeton: jeton };
		S.erreurUc = null;
		b.classList.add('tient');
		Son.reveiller(); Son.clic();
		[150, 300, 450].forEach(function (t) { setTimeout(function () { if (tenue && tenue.jeton === jeton) Son.tic(true); }, t); });
		tenue.fin = setTimeout(function () { if (tenue && tenue.jeton === jeton) payerUnClic(b); }, TENUE);
	}
	function lacher() {
		if (!tenue) return;
		clearTimeout(tenue.fin);
		tenue.el.classList.remove('tient');
		tenue = null;
		if (S.majApres) { S.majApres = false; if (!S.phase) rendre(); if (S.modale && S.modale.genre === 'offre') offre(); }
	}
	
	function payerUnClic(b) {
		var i = +b.getAttribute('data-caisse'), n = +b.getAttribute('data-n'), c = caisse(i), cr = b.getAttribute('data-mode') === 'credits';
		tenue = null;
		Son.cle();
		S.unclicEnCours = { caisse: c.id, i: i, nombre: n, cles: nbCles(i), total: totalCles(), lieu: S.modale && S.modale.genre === 'offre' ? 'offre' : 'cles', credits: cr,
			
			
			auto: MULTS.indexOf(n) >= 0 && !S.borne };
		var jeton = S.unclicEnCours;
		envoyer(cr ? 'payerCredits' : 'unClic', { caisse: c.id, nombre: n, majeur: true });
		S.majApres = false;
		majPaiement();
		
		setTimeout(function () {
			if (S.unclicEnCours !== jeton) return;
			S.unclicEnCours = null;
			S.erreurUc = cr ? 'Pas de réponse du porte-monnaie : regarde tes clés avant de réessayer.' : 'Pas de réponse du paiement : regarde tes clés avant de réessayer.';
			Son.erreur();
			majPaiement();
		}, 30000);
	}
	document.addEventListener('mousedown', function (e) {
		if (e.button !== 0) return;
		var b = e.target.closest && e.target.closest('.maintenir');
		if (!b) return;
		e.preventDefault();
		tenir(b);
	});
	document.addEventListener('mouseup', lacher);
	document.addEventListener('mouseout', function (e) {
		if (tenue && e.target.closest && e.target.closest('.maintenir') === tenue.el && !(e.relatedTarget && tenue.el.contains(e.relatedTarget))) lacher();
	});
	window.addEventListener('blur', lacher);

	
	
	function mPaye() {
		var md = S.modale, c = caisse(md.i), k = md.paye;
		var nb = Math.max(nbCles(md.i), k.cles0 + k.n), tot = Math.max(totalCles(), k.total0 + k.n);
		var m = md.mult, arrivees = nbCles(md.i) >= m;
		var pil = $('.pil.cles'), fen = $('#fen'), pos = '';
		if (pil && fen) { var r = pil.getBoundingClientRect(), f = fen.getBoundingClientRect(), z = K.zoom || 1; pos = 'left:' + Math.round((r.left - f.left) / z - 2) + 'px;top:' + Math.round((r.top - f.top) / z - 2) + 'px'; }
		modale('<span class="paye-ok">' + ico('ok', 46, 3.4) + '</span><b class="paye-t">C\'EST PAYÉ</b>' +
			'<span class="paye-l1">' + cleTxt(k.n) + ' <b style="color:' + c.accent + '">' + esc(c.nom) + '</b> ' + (k.n > 1 ? 'sont' : 'est') + ' à toi</span>' +
			'<span class="paye-l2">' + (k.parCredits ? [k.credits ? creditsTxt(k.credits) : '', 'il te reste ' + creditsTxt(k.reste)]
				: [k.montant ? euros(k.montant) : '', k.carte ? esc(k.carte) : '', 'reçu par e-mail']).filter(Boolean).join(' · ') + '</span>' +
			'<button class="b3d or paye-ouvrir" data-a="payeOuvrir"' + (arrivees ? '' : ' disabled') + '><span class="reflet"></span><b>' + (S.borne ? 'OUVRIR SUR LE GRAND ÉCRAN' : m > 1 ? 'OUVRIR ×' + m : 'OUVRIR') + '</b>' +
			'<small>' + (arrivees ? cleTxt(m) + ' · il t\'en reste ' + nb : 'tes clés arrivent…') + '</small></button>' +
			'<button class="paye-fermer" data-a="mFermer">Fermer</button>', 'paye',
			'<span class="paye-pil" style="' + pos + '">' + ico('cle', 18) + tot + '<i>+' + k.n + '</i></span>');
	}
	
	
	function mValider(d) {
		var c = caisse(Math.max(0, caisseId(d.caisse)));
		modale('<span class="paye-ok valider">' + ico('tel', 42, 2.6) + '</span><b class="paye-t">PLUS QU\'UNE ÉTAPE</b>' +
			'<span class="paye-l1">Valide le paiement dans ton appli bancaire :<br>tes clés arrivent ici.</span>' +
			'<span class="paye-l2">' + [cleTxt(d.nombre || 1) + ' ' + esc(c.nom), d.montant ? euros(d.montant) : '', d.carte ? esc(d.carte) : ''].filter(Boolean).join(' · ') + '</span>' +
			'<button class="bplat paye-compris" data-a="mFermer">J\'ai compris</button>', 'paye');
	}

	
	function rouler(c, lot) {
		var GAGNE = 52, PAS = 220, n = 62;
		var sc = scenario(c, lot, n, GAGNE, 104), cases = sc.cases, decal = sc.decal;
		S.vol = precharger(imgGain(lot.ref));
		var gros = c.objets.filter(function (o) { return pal(o.p).rang <= 1; }).slice(0, 6).map(function (o) {
			var s = skin(o.id), P = pal(o.p);
			return '<div class="tuile" style="' + fondP(o.p, 50, 40) + 'border-color:rgba(' + P.rgb + ',' + (o.p === 'S' ? '.75' : o.p === 'M' ? '.5' : '.14') + ')"><img src="' + imgSkin(o.id) + '"><span class="a">' + esc(quoi(o.id).toUpperCase()) + '</span><span class="s" style="color:' + P.titre + '">' + esc(s.nom) + '</span></div>';
		}).join('');
		var racine = remplacer('<div class="ouverture vue">' + enteteOuverture(c, 'Bonne chance…') +
			'<div class="bande"><div class="fenetre"><div class="rail">' + cases.map(function (t, i) { return caseHtml(t, i * PAS, 208); }).join('') + '</div><span class="spot"></span></div>' +
			'<span class="bord g"></span><span class="bord d"></span><span class="lueur-centre"></span><span class="aiguille"></span>' + POINTES + '</div>' +
			ANNONCE_OR + '<div class="gros"><span class="etiquette" style="color:rgba(244,247,243,.44)">LE GROS LOT DE CETTE CAISSE</span><div class="rang">' + gros + '</div></div></div>', true);
		var rail = racine.querySelector('.rail'), aig = racine.querySelector('.aiguille'), sous = racine.querySelector('.sous');
		[].slice.call(rail.children, 0, 9).concat([].slice.call(racine.querySelectorAll('.gros img, .tete img'))).forEach(function (e) { var im = e.tagName === 'IMG' ? e : e.querySelector('img'); if (im && im.decode) im.decode().catch(function () {}); });
		var fin = GAGNE * PAS + 104 - 700 + decal;
		var duree = S.cfg.rapide ? 2.3 : 6.2, retour = Math.abs(decal) < 60 ? 14 : 0;
		S.finRail = function () { rail.style.transform = 'translateX(' + (-fin) + 'px)'; };
		S.arrivee = function () {
			[].forEach.call(rail.querySelectorAll('.centre'), function (e) { e.classList.remove('centre'); });
			arrivee(c, lot, rail.children[GAGNE], 596 - decal);
		};
		var centre = null;
		return function () {
			S.phase = 'roule'; S.lots = [lot]; entete();
			eclair();
			montrer(racine, true);
			plus(duree * 600, function () { sous.textContent = 'Ça ralentit…'; });
			animerRail(rail, fin, duree, retour, PAS, 700, function (u, idx) {
				tic(aig);
				
				if (u < 0.45) return;
				if (centre) centre.classList.remove('centre');
				centre = rail.children[idx] || null;
				if (centre) centre.classList.add('centre');
			}, function () { S.arrivee(); });
		};
	}
	
	
	function arrivee(c, lot, el, x0) {
		Son.arret();
		S.phase = 'arret';
		var P = pal(lot.p), racine = el.closest('.ouverture');
		racine.classList.add('arret');
		eclairerCase(racine.querySelector('.spot'), x0, 208, 0.66);
		el.classList.add('gagne');
		el.style.boxShadow = '0 0 0 3px ' + P.c + ', 0 0 44px rgba(' + P.rgb + ',.7)';
		if (P.rang >= 1 && P.rang <= 3) { var r = el.getBoundingClientRect(), z = K.zoom || 1; Fx.eclat((r.left + r.width / 2 - K.ox) / z, (r.top + r.height / 2 - K.oy) / z, [P.c, '#F4F7F3'], [0, 28, 18, 10][P.rang], 0.45); }
		
		var lancer = preparerRevele(c, lot, el);
		if (lot.p === 'S') {
			eclairerCase(racine.querySelector('.spot'), x0, 208, 0.9);
			alerteSecret(c, racine, [el], lancer);
			return;
		}
		if (lot.p === 'M') {
			eclairerCase(racine.querySelector('.spot'), x0, 208, 0.84);
			etoileOr(racine, [el], lancer);
			return;
		}
		if (lot.p === 'L') Son.monte(0.5);
		var pause = { C: 200, R: 280, E: 380, L: 540 }[lot.p];
		plus(S.cfg.rapide ? Math.round(pause * 0.6) : pause, lancer);
	}
	
	
	function etoileOr(racine, els, ensuite) {
		S.phase = 'etoile';
		racine.classList.add('or');
		els.forEach(function (e) { e.classList.add('battre'); });
		Son.etoile();
		S.apresEtoile = function () {
			S.apresEtoile = null;
			eclair();
			els.forEach(function (e) { e.classList.remove('battre'); e.classList.add('eclate-or'); });
			ensuite();
		};
		plus(S.cfg.rapide ? 1000 : 1650, function () { if (S.apresEtoile) S.apresEtoile(); });
	}

	

	function alerteSecret(c, racine, els, ensuite) {
		S.phase = 'etoile';
		var an = racine.querySelector('.annonce-or'), duree = S.cfg.rapide ? 1.5 : 2.7;
		if (an) an.innerHTML = '<span>' + rubis(15) + (noel(c) ? 'MINUIT SONNE' : 'ALERTE ROUGE') + rubis(15) + '</span><b>Un Secret arrive…</b>';
		racine.classList.add('or', 'secret');
		fete(true, 'S');
		if (noel(c)) racine.classList.add('noel');
		eclair(noel(c) ? '#FFE2A0' : '#FF6A3C');
		els.forEach(function (e) { e.classList.add('battre', 'fort'); });
		if (noel(c)) Son.minuit(S.cfg.rapide); else Son.alerte(S.cfg.rapide);
		
		
		
		
		var zone = racine.querySelector('.bande .fenetre') || racine, r = zone.getBoundingClientRect(), z = K.zoom || 1;
		var img = c && c.evenement && !noel(c) ? imgCaisse(c.id + '_feu') : '';
		if (img) {
			zone.insertAdjacentHTML('beforeend', '<div class="feu-alerte" style="animation-duration:' + duree + 's"><i class="b" style="background-image:url(' + img + ');animation-duration:' + duree + 's"></i><i class="a" style="background-image:url(' + img + ');animation-duration:' + duree + 's"></i></div>');
			var fa = zone.lastElementChild;
			setTimeout(function () { if (fa.parentNode) fa.parentNode.removeChild(fa); }, duree * 1000 + 900);
		}
		Fx.braises(S.cfg.rapide ? 22 : 34, { x: (r.left - K.ox) / z, y: (r.top - K.oy) / z, l: r.width / z, h: r.height / z }, zone === racine ? 0.5 : 1);
		S.apresEtoile = function () {
			S.apresEtoile = null;
			eclair('#FFE9C4');
			els.forEach(function (e) { e.classList.remove('battre', 'fort'); e.classList.add('eclate-or'); });
			ensuite();
		};
		plus(duree * 1000, function () { if (S.apresEtoile) S.apresEtoile(); });
	}
	
	
	function reveleSecret(c, lots, el) {
		var lot = lots.filter(function (l) { return l.p === 'S'; })[0];
		S.suiteSecret = function () { S.suiteSecret = null; arreterTout(); bilan(c, lots, false, true); };
		preparerRevele(c, lot, el, true)();
		
		if (S.spect) plus(7000, function () { if (S.suiteSecret) S.suiteSecret(); });
	}

	
	
	var VOL = 720;
	function revele(c, lot, el) { preparerRevele(c, lot, el)(); }
	
	function preparerRevele(c, lot, el, suite) {
		var P = pal(lot.p), s = skin(lot.ref), M = lot.p === 'M', SEC = lot.p === 'S', haut = M || SEC;
		var racine = el ? el.closest('.ouverture') : remplacer('<div class="ouverture vue"></div>');
		var chips = [];
		
		if (SEC && lot.num) chips.push('<span class="plaque-num"><i>Nº</i><b>' + lot.num + '</b><i>sur ' + (S.cat.series[lot.ref] || '?') + '</i></span>');
		if (lot.st && !portable(lot.ref)) chips.push('<span class="chip" style="color:#FFB48A;background:rgba(255,138,76,.14);border:1px solid rgba(255,138,76,.4)">STATTRAK™</span>');
		if (M && lot.num) chips.push('<span class="chip" style="color:#3A2600;background:#FFD166">Série limitée · Nº ' + lot.num + ' sur ' + (S.cat.series[lot.ref] || '?') + '</span>');
		if (haut || lot.p === 'L') chips.push('<span class="chip" style="color:#7FE8DC;background:rgba(34,201,190,.12)">' + ico('voix', 15) + 'Toute la ville l\'a vu</span>');
		if (SEC && c.evenement && !skinNoel(lot.ref)) chips.push('<span class="chip" style="color:#FFD23F;background:rgba(255,210,63,.1);border:1px solid rgba(255,210,63,.3)">Édition ' + esc(editionTxt(c)) + '</span>');
		if (lot.contrat) chips.push('<span class="chip" style="color:#FFE29A;background:rgba(255,209,102,.1)">Contrat signé · sorti de la ' + esc(c.nom) + '</span>');
		if (lot.nouveau && !haut) chips.push('<span class="chip" style="color:#7FE8DC;background:rgba(34,201,190,.12)">Nouveau dans ta collection</span>');
		var reste = nbCles(S.sel);
		
		var gauche = suite ? '' : '<button class="bplat" data-a="mVendreObjet" data-id="' + lot.id + '"><span>Mettre au marché</span><span class="sous">vaut ~ ' + argent(lot.estime || 0) + '</span></button>';
		
		var milieu = suite ? '<button class="b3d or principal" data-a="suiteSecret"><span class="reflet"></span><b>CONTINUER</b><small>voir tes autres skins</small></button>'
			: lot.contrat ? '<button class="b3d or principal" data-a="onglet" data-v="contrat"><span class="reflet"></span><b>UN AUTRE CONTRAT</b><small>avec tes doublons</small></button>'
			: reste > 0 ? '<button class="b3d or principal" data-a="rouvrir"><span class="reflet"></span><b>ROUVRIR</b><small>' + (reste === 1 ? 'Ta dernière clé ' + esc(c.nom) : '1 clé · il t\'en reste ' + reste) + '</small></button>'
			: !enVente(c) ? '<button class="b3d turq principal" data-a="onglet" data-v="arsenal"><b>MON ARSENAL</b><small>' + esc(c.nom) + ' n\'est plus en vente</small></button>'
			: duoCles(c);
		
		
		
		var G = portable(lot.ref), CO = estCosm(lot.ref), sur = CO ? 'sur toi' : G ? 'sur tes mains' : 'sur ton ' + esc(s.arme);
		var droite = suite ? '' : lot.equipe ? '<button class="b3d turq equiper deux" disabled><b>' + ico('ok', 15, 3) + (CO ? 'Porté' : G ? 'Portés' : 'Équipé') + '</b><small>' + sur + '</small></button>'
			: '<button class="b3d turq equiper deux" data-a="equiper" data-id="' + lot.id + '"><b>' + ico('ok', 15, 3) + (G ? 'Porter' : 'Équiper') + '</b><small>' + sur + '</small></button>';
		racine.insertAdjacentHTML('beforeend', '<div class="rv attend' + (SEC ? ' secret' : '') + (SEC && skinNoel(lot.ref) ? ' noel' : '') + '">' + (SEC && skinNoel(lot.ref) && !S.spect ? '<span class="nuit-n" style="background-image:url(' + imgNoel('nuit') + ')"></span>' : '') + (SEC || S.spect ? '' : '<span class="rv-fond" style="' + fondP(lot.p, 50, 32) + '"></span>') + rayons(SEC ? (skinNoel(lot.ref) ? '255,226,160' : '255,150,60') : P.rgb, SEC ? 0.2 : M ? 0.16 : 0.11) +
			'<div class="halo" style="background: radial-gradient(closest-side, rgba(' + (SEC ? (skinNoel(lot.ref) ? '255,214,130' : '255,96,40') : P.rgb) + ',' + (lot.p === 'C' ? '.18' : SEC ? '.46' : '.38') + '), transparent)"></div>' +
			
			
			(SEC && !skinNoel(lot.ref) ? '<span class="phenix" style="background-image:url(' + imgCaisse(c.id + '_phenix') + ')"></span>' : '') +
			'<div class="rv-chip"><span class="palier-chip" style="color:' + P.chipC + ';background:' + P.chip + ';box-shadow:0 8px 24px rgba(' + P.rgb + ',.35)">' + sceauPalier(lot.p, 14, P.chipC) + P.NOM + '</span>' +
			'<span class="degats-gain" style="color:' + P.c + ';border-color:rgba(' + P.rgb + ',.55);background:rgba(' + P.rgb + ',.14)">' + (CO ? '<b>COSMÉTIQUE</b><small>VU DE TOUTE LA VILLE</small>' : G ? '<b>' + reculTxt(lot.p) + '</b><small>DE RECUL</small>' : '<b>' + bonusTxt(lot.p) + '</b><small>DE DÉGÂTS</small>') + '</span></div>' +
			'<span class="ombre-a"></span><div class="rv-objet"></div>' +
			'<div class="rv-txt"><span class="arme">' + esc(quoi(lot.ref).toUpperCase()) + '</span>' +
			(SEC ? '<span class="nom S">' + feuTxt(s.nom, '', skinNoel(lot.ref)) + '</span>' : '<span class="nom ' + lot.p + '" style="color:' + P.titre + ';text-shadow:0 3px 0 ' + P.ombre + ', 0 0 30px rgba(' + P.rgb + ',.4)">' + esc(s.nom) + '</span>') +
			'<div class="chips">' + chips.join('') + '</div></div>' +
			'<div class="actions"><div class="rangee">' + gauche + milieu + droite + '</div><span class="aide">' + (lot.contrat || suite ? '' : eclatsHtml(S.dernierEclats ? S.dernierEclats.avant : S.eclats)) + '<span>' + (suite ? 'Entrée : continuer' : lot.contrat ? 'Échap pour revenir' : 'Entrée : rouvrir · Échap : revenir') + '</span></span></div></div>');
		var rv = racine.lastElementChild, obj = rv.querySelector('.rv-objet');
		peindre(rv);
		var src = imgGain(lot.ref), k = enGrand() ? 2 : 1;
		var img = S.vol && S.vol.src.indexOf(src.slice(src.lastIndexOf('/', src.lastIndexOf('/') - 1))) >= 0 ? S.vol : precharger(src);
		S.vol = null;
		var nw = img.naturalWidth / k, nh = img.naturalHeight / k;
		
		
		
		
		var f = ajuste(760, 300, nw && nh ? nw / nh : 2.2);
		
		var VID = CO && !S.spect && !sansVideo(lot.ref);
		if (VID) f = { w: 340, h: 340 };
		var ar = f.w / f.h;
		f.w = Math.round(f.w); f.h = Math.round(f.h);
		
		
		var CXR = S.spect ? SP.cx : 700;
		if (S.spect) { var g = ajuste(SP.objL, SP.objH, ar); f.w = Math.round(g.w); f.h = Math.round(g.h); }
		var haut0 = S.spect ? Math.round(SP.cy - f.h / 2) : Math.max(72, Math.round(232 - f.h / 2)), cy = haut0 + f.h / 2;
		obj.style.cssText = 'left:' + Math.round(CXR - f.w / 2) + 'px;top:' + haut0 + 'px;width:' + f.w + 'px;height:' + f.h + 'px';
		var bas = Math.max(386, haut0 + f.h + 18);
		if (!S.spect) rv.querySelector('.rv-txt').style.top = bas + 'px';
		rv.querySelector('.ombre-a').style.top = (haut0 + f.h - 26) + 'px';
		
		
		var ph = rv.querySelector('.phenix');
		if (ph) {
			var pw = S.spect ? 560 : 1000, phh = Math.round(pw * 486 / 1100);
			ph.style.cssText += ';left:' + Math.round(CXR - pw / 2) + 'px;top:' + Math.round(cy - phh * 0.52) + 'px;width:' + pw + 'px;height:' + phh + 'px';
		}
		if (VID) {
			obj.classList.add('rv-video');
			obj.innerHTML = '<div class="clip-cadre" style="border-color:rgba(' + P.rgb + ',.7);box-shadow:0 0 0 6px rgba(' + P.rgb + ',.12), 0 30px 60px rgba(0,0,0,.55), 0 0 60px rgba(' + P.rgb + ',.3)">' + clipHtml(lot.ref, true) + '</div>';
		} else {
			img.className = 'im';
			obj.appendChild(img);
			if (!S.spect && aTour(lot.ref)) { obj.classList.add('tournable'); obj.setAttribute('data-id', lot.ref); }
			if (P.rang <= 2) obj.insertAdjacentHTML('beforeend', '<span class="balai" style="-webkit-mask-image:url(' + src + ')"><i></i></span>');
		}

		return function () {
		S.phase = 'revele';
		racine.classList.add('fin');
		
		if (S.spect) { var so = racine.querySelector('.tete .sous'); if (so) so.textContent = 'vient d’ouvrir sa caisse'; }
		rv.classList.remove('attend');
		
		var dx = 0, dy = 60, ech = 0.3;
		if (el) {
			var cible = el.querySelector('img') || el.querySelector('svg'), r = cible.getBoundingClientRect(), z = K.zoom || 1, rr = racine.getBoundingClientRect();
			dx = (r.left + r.width / 2 - rr.left) / z - CXR;
			dy = (r.top + r.height / 2 - rr.top) / z - cy;
			var lt = cible.tagName === 'IMG' && ar ? ajuste(r.width / z, r.height / z, ar).w : r.width / z * 0.9;
			ech = Math.max(0.12, lt / f.w);
			if (cible.tagName === 'IMG') cible.style.visibility = 'hidden';
		}
		function tr(x, y, e, a) { return 'translate(' + x.toFixed(1) + 'px,' + y.toFixed(1) + 'px) scale(' + e.toFixed(3) + ') rotate(' + a + 'deg)'; }
		if (obj.animate) {
			obj.animate([
				{ transform: tr(dx, dy, ech, 0), offset: 0, easing: 'cubic-bezier(.2,.8,.4,1)' },
				{ transform: tr(dx * 0.82, dy - 48, ech * 1.5, -4), offset: 0.26, easing: 'cubic-bezier(.45,0,.2,1)' },
				{ transform: tr(0, 0, 1.05, 0.8), offset: 0.74, easing: 'cubic-bezier(.3,0,.3,1)' },
				{ transform: tr(0, 0, 1, 0), offset: 1 }
			], { duration: VOL, fill: 'backwards' });
		}
		void rv.offsetWidth;
		rv.classList.add('go');
		Son.vole();
		if (VID) jouerClips();
		plus(Math.round(VOL * 0.72), function () {
			rv.classList.add('pose');
			if (VID) majSonClips();
			plus(380, function () { animerEclats(rv); });
			Son.revele(lot.p);
			var cx = S.spect ? CXR : 960, cyE = S.spect ? cy : 220 + cy;
			if (lot.p === 'R') Fx.eclat(cx, cyE, ['#4EA8F0', '#9CCBF5', '#F4F7F3'], 16, 0.6);
			if (lot.p === 'E') Fx.eclat(cx, cyE, ['#B78CF2', '#D3B8F7', '#F4F7F3'], 28, 0.75);
			if (lot.p === 'L') { secouer(); Fx.eclat(cx, cyE, ['#FF8A4C', '#FFB48A', '#FFD166', '#F4F7F3'], 44, 0.9); }
			if (M) {
				fete(true); secouer();
				Fx.eclat(cx, cyE, ['#FFD166', '#FFE29A', '#F4F7F3', '#22C9BE'], 56, 1);
				Fx.canons(70, ['#FFD166', '#FFE29A', '#22C9BE', '#7FE8DC', '#FF8A4C', '#F4F7F3']);
				plus(700, function () { Fx.pluie(70, ['#FFD166', '#FFE29A', '#22C9BE', '#7FE8DC', '#FF8A4C', '#F4F7F3']); });
			}
			
			
			if (SEC) {
				fete(true, 'S'); secouer();
				Fx.eclat(cx, cyE, ['#FFD23F', '#FF8A1F', '#FF3B3B', '#FFF1C2'], 84, 1.15);
				if (skinNoel(lot.ref)) Son.grelots(true);
				Fx.braises(60);
				plus(900, function () { Fx.braises(46); });
				plus(1900, function () { Fx.braises(34); });
				if (lot.num) plus(560, function () { Son.sceau(); });
			}
			
			
			plus(Math.round(VOL * 0.28) + 80, function () { rv.classList.add('fixe', 'flotte'); });
			
			plus(1300, function () { var b = rv.querySelector('.principal'); if (b) { b.classList.add('reveil'); setTimeout(function () { b.classList.remove('reveil'); }, 1700); } });
		});
		};
	}

	
	function voies(c, lots) {
		var PAS = 130, GAGNE = 46, n = 56, h = lots.length * 118 - 14, haut = 112 + Math.round((600 - h) / 2);
		var place = 'top:' + haut + 'px', deux = S.spect && lots.length > 3;
		
		
		if (S.spect) {
			var hb = deux ? 3 * 118 - 14 : h, lb = deux ? 2 * 1400 + 34 : 1400, kb = Math.min(deux ? 0.7 : 1, (SP.H - 12) / hb);
			place = 'left:' + Math.round(deux ? SP.W - 18 - lb * kb : SP.bx + 700 * (1 - kb)) + 'px;top:' + Math.round((SP.H - hb * kb) / 2) + 'px;transform:scale(' + kb.toFixed(4) + ')';
		}
		var html = '<div class="ouverture vue' + (deux ? ' cinq' : '') + '">' + enteteOuverture(c, lots.length + ' caisses d\'un coup') + ANNONCE_OR + '<div class="bandes' + (deux ? ' deux' : '') + '" style="' + place + '">';
		var fins = [], x0s = [], unS = lots.some(function (l) { return l.p === 'S'; });
		lots.forEach(function (lot) {
			var sc = scenario(c, lot, n, GAGNE, 60, unS);
			fins.push(GAGNE * PAS + 60 - 700 + sc.decal);
			x0s.push(640 - sc.decal);
			html += '<div class="voie"><div class="fenetre"><div class="rail">' + sc.cases.map(function (t, i) { return caseHtml(t, i * PAS, 120); }).join('') + '</div><span class="spot"></span></div>' +
				'<span class="bord g"></span><span class="bord d"></span><span class="aiguille"></span></div>';
			precharger(imgSkin(lot.ref));
		});
		var racine = remplacer(html + '</div></div>', true);
		decoder(racine, 60);
		var reste = lots.length, base = S.cfg.rapide ? 1.8 : 4.4, ecart = S.cfg.rapide ? 0.22 : 0.42;
		var rails = racine.querySelectorAll('.voie .rail'), aigs = racine.querySelectorAll('.voie .aiguille'), spots = racine.querySelectorAll('.voie .spot');
		var arretes = [];
		function arreter(v, muet) {
			if (arretes[v]) return;
			arretes[v] = true;
			var el = rails[v].children[GAGNE], P = pal(lots[v].p);
			el.classList.add('gagne'); el.style.boxShadow = '0 0 0 3px ' + P.c + ', 0 0 30px rgba(' + P.rgb + ',.7)';
			eclairerCase(spots[v], x0s[v], 120, 0.6);
			if (!muet) { Son.arret(); if (P.rang <= 2) Son.revele(lots[v].p, true); }
		}
		function finVoies() {
			var myth = [], sec = [];
			lots.forEach(function (l, v) { if (l.p === 'M') myth.push(rails[v].children[GAG]==]

