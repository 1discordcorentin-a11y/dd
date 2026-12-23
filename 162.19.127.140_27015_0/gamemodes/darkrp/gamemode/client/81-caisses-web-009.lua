-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/81-caisses-web-009.lua

KAVEN = KAVEN or {}
KAVEN.CaissesWeb = KAVEN.CaissesWeb or {}
KAVEN.CaissesWeb[9] = [==[
width = cv.height = T; g = cv.getContext('2d');
		g.fillStyle = 'rgba(' + rgb + ',' + a + ')';
		for (var i = 0; i < 24; i++) {
			var a0 = (i * 15 - 90) * Math.PI / 180;
			g.beginPath(); g.moveTo(R, R); g.arc(R, R, R, a0, a0 + 5 * Math.PI / 180); g.closePath(); g.fill();
		}
		g.globalCompositeOperation = 'destination-in';
		var rg = g.createRadialGradient(R, R, 0, R, R, R);
		rg.addColorStop(0, '#000'); rg.addColorStop(large ? 0.2 : 0.12, '#000'); rg.addColorStop(large ? 0.72 : 0.64, 'rgba(0,0,0,0)'); rg.addColorStop(1, 'rgba(0,0,0,0)');
		g.fillStyle = rg; g.fillRect(0, 0, T, T);
		toiles[cle] = cv;
		return cv;
	}
	function rayons(rgb, a, large) { return '<canvas class="rayons" width="640" height="640" data-rgb="' + rgb + '" data-a="' + a + '"' + (large ? ' data-large="1"' : '') + '></canvas>'; }
	function peindre(racine) {
		[].forEach.call((racine || document).querySelectorAll('canvas[data-rgb]'), function (cv) {
			if (cv.getAttribute('data-peint')) return;
			cv.setAttribute('data-peint', '1');
			cv.getContext('2d').drawImage(toileRayons(cv.getAttribute('data-rgb'), +cv.getAttribute('data-a'), !!cv.getAttribute('data-large')), 0, 0);
		});
	}

	 
	function entete() {
		var n = totalCles();
		$('#nbCles').textContent = n;
		$('#argent').textContent = argent(S.argent);
		
		$('#icoKristaux').innerHTML = kristal(20);
		$('#nbKristaux').textContent = S.credits ? nombre(S.credits.solde) : '…';
		
		var pp = promoK(), pe = $('#pilPromo');
		if (pe) { pe.style.display = pp ? '' : 'none'; if (pp) pe.innerHTML = '<b>−' + pp.r + ' %</b><small>sur les clés</small>'; }
		$('#son').innerHTML = ico(Son.actif() ? 'voix' : 'muet', 18);
		
		
		
		
		var cl = S.vue === 'classement';
		if (S.marqueCl !== cl) {
			S.marqueCl = cl;
			$('#marque').innerHTML = SCEAU + (cl ? '<b>Les plus beaux skins</b><span class="sous-cl">de la ville</span>' : '<b>Caisses</b>');
			document.body.classList.toggle('mode-cl', cl);
		}
		var onglets = [['liste', 'Caisses'], ['arsenal', 'Arsenal'], ['marche', 'Marché']];
		var actif = S.vue === 'caisse' ? 'liste' : S.vue === 'contrat' ? 'arsenal' : S.vue;
		$('nav').innerHTML = onglets.map(function (o) {
			var pastille = o[0] === 'liste' && actif !== 'liste' && S.jour.etat === 'dispo' ? '<span class="pastille">1</span>' : '';
			return '<button data-a="onglet" data-v="' + o[0] + '" class="' + (o[0] === actif ? 'on' : '') + '">' + o[1] + pastille + '</button>';
		}).join('');
		$('nav').className = S.phase ? 'eteint' : '';
	}
	function voler(depuis) {
		var cible = $('.pil.cles'), sc = $('#scene');
		
		if (!cible || !sc || S.vue === 'classement') return;
		var z = K.zoom || 1, a = depuis ? depuis.getBoundingClientRect() : { left: window.innerWidth / 2, top: window.innerHeight / 2, width: 0, height: 0 }, b = cible.getBoundingClientRect();
		var x = (a.left + a.width / 2 - K.ox) / z - 17, y = (a.top + a.height / 2 - K.oy) / z - 17;
		var v = document.createElement('span');
		v.className = 'vol'; v.innerHTML = ico('cle', 18, 2.6);
		v.style.left = x + 'px'; v.style.top = y + 'px';
		v.style.setProperty('--dx', ((b.left + b.width / 2 - K.ox) / z - 17 - x) + 'px');
		v.style.setProperty('--dy', ((b.top + b.height / 2 - K.oy) / z - 17 - y) + 'px');
		sc.appendChild(v);
		setTimeout(function () { v.remove(); bump('.pil.cles'); }, 900);
	}
	function bump(sel) { var e = $(sel); if (!e) return; e.classList.remove('bump'); void e.offsetWidth; e.classList.add('bump'); }

	 
	

	var FAMILLES = [
		{ id: 'armes', nom: 'Skins d\'armes', court: 'SKINS D\'ARMES', ligne: 'Ton arme plus belle, et plus forte' },
		{ id: 'gants', nom: 'Gants', court: 'GANTS', ligne: 'Sur tes mains, vus de tous' },
		{ id: 'cosm', nom: 'Cosmétiques', court: 'COSMÉTIQUES', ligne: 'Sur toi, vus de toute la ville' }
	];
	function familleDe(c) { return caisseCosm(c) ? 'cosm' : caisseGants(c) ? 'gants' : 'armes'; }
	function famille(id) { for (var k = 0; k < FAMILLES.length; k++) if (FAMILLES[k].id === id) return FAMILLES[k]; return FAMILLES[0]; }
	function picFamille(id, t) { return id === 'cosm' ? etoile(t, 'currentColor') : id === 'gants' ? ico('gant', t, 2.4) : ico('viseur', t, 2.6); }
	

	function compteurSerie(c, m) {
		var sec = secretDe(c), tot = sec ? S.cat.series[sec.id] || 0 : 0;
		if (!tot) return '';
		var nom = esc(skin(sec.id).nom), r = restantsDe(sec.id), sortis = Math.max(0, tot - r), h = '';
		var der = S.fil.filter(function (x) { return x.ref === sec.id && x.p === 'S'; })[0];
		var gros = S.fil.filter(function (x) { return x.caisse === c.id; })[0];
		var txt = m === 'avant' ? '<b>' + tot + ' exemplaires</b> pour tout le serveur, pas un de plus'
			: r <= 0 ? 'Les <b>' + tot + ' ' + nom + '</b> sont sortis'
			: sortis ? nom + ' sortis : <b>' + sortis + ' sur ' + tot + '</b>' + (der ? '<em>le dernier : ' + esc(der.moi ? 'toi' : der.qui) + (der.ts ? ', ' + depuis(der.ts) : '') + '</em>' : '')
			: 'Aucun ' + nom + ' sorti : <b>les ' + tot + ' sont à gagner</b>' + (gros ? '<em>dernier gros lot : ' + esc(gros.moi ? 'toi' : gros.qui) + ', ' + esc(skin(gros.ref).nom) + '</em>' : '');
		for (var k = 0; k < tot; k++) h += '<i' + (k < sortis ? ' class="pris"' : '') + '>' + (k < sortis ? '' : rubis(17)) + '</i>';
		return '<span class="serie-evt"><span class="pierres">' + h + '</span><span class="t">' + txt + '</span></span>';
	}
	function tagEvt(c, fini) { return '<span class="tag-evt">' + (fini ? 'ÉDITION <b>' + esc(c.evenement.edition) + '</b> · TERMINÉE' : 'ÉDITION <b>' + esc(c.evenement.edition) + '</b>') + '</span>'; }
	

	function iNoel() { for (var k = 0; S.cat && k < S.cat.caisses.length; k++) if (noel(S.cat.caisses[k]) && moment(S.cat.caisses[k]) !== 'apres') return k; return -1; }
	function majAffiche() {
		var i = iNoel(), el = $('#affiche'), va = i >= 0 && !S.phase && (S.vue === 'liste' || S.vue === 'arsenal' || S.vue === 'marche');
		document.body.classList.toggle('avec-aff', va);
		if (!va) return;
		var c = caisse(i), e = c.evenement, n = nbCles(i), avant = moment(c) === 'avant', cle = i + '/' + n + '/' + avant + '/' + c.k;
		if (el.getAttribute('data-cle') === cle) return;
		el.setAttribute('data-cle', cle); el.setAttribute('data-i', i);
		el.innerHTML = '<span class="aff-img" style="background-image:url(' + imgNoel('affiche') + ')"></span>' +
			'<span class="aff-nom"><b>' + esc(c.nom) + '</b><span>' + secretsDe(c).map(function (o) { return esc(nomComplet(o.id).replace(' | ', ' ')); }).reverse().join('<br>') + '</span></span>' +
			'<span class="aff-pied"><span class="c"><span>' + (avant ? 'Ouvre dans' : 'Finit dans') + '</span><b>' + rebours(avant ? e.debut : e.fin) + '</b></span>' +
			(n ? '<span class="k2-prix a">' + ico('cle', 18, 2.6) + n + '</span>' : '<span class="k2-prix">' + kristal(20) + nombre(c.k) + '</span>') + '</span>';
	}
	function heroEvt(i) {
		var c = caisse(i), e = c.evenement, m = moment(c), n = nbCles(i), sec = secretDe(c), s = sec && skin(sec.id), milieu;
		if (m === 'avant') {
			milieu = '<span class="k">OUVERTURE ' + esc(quand(e.debut).toUpperCase()) + '</span>' + rebours(e.debut, 'cases') +
				'<span class="b3d sombre">' + ico('cadenas', 17, 2.6) + 'VOIR LA CAISSE</span><button class="lien-evt k" data-a="kristaux">' + kristal(14) + 'Préparer mes Kristaux</button>';
		} else if (m === 'pendant') {
			milieu = '<span class="k">' + (reste(e.fin).total < 3600 ? 'DERNIÈRES MINUTES' : 'SE TERMINE DANS') + '</span>' + rebours(e.fin, 'cases') +
				(n ? '<span class="b3d turq">OUVRIR<small>tu as ' + cleTxt(n) + '</small></span><button class="lien-evt" data-a="evtCles" data-i="' + i + '">' + ico('cle', 14, 2.6) + 'Prendre d\'autres clés</button>'
					: '<button class="b3d or" data-a="evtCles" data-i="' + i + '"><span class="reflet"></span>' + ico('cle', 20, 2.6) + 'PRENDRE DES CLÉS</button>');
		} else {
			milieu = '<span class="k">PLUS EN VENTE</span><span class="fini">Tes clés, elles,<br>s\'ouvrent toujours.</span>' +
				'<span class="b3d turq">OUVRIR<small>il te reste ' + cleTxt(n) + '</small></span>';
		}
		return '<div class="hero-evt ' + m + '" data-a="caisse" data-i="' + i + '"><span class="fond">' + feu(c) + '</span>' +
			'<img class="boite" src="' + (enGrand() ? imgCaisseXl(c.id) : imgCaisse(c.id)) + '">' + (m === 'avant' ? '<span class="verrou-c"><span class="verrou">' + ico('cadenas', 24, 2.6) + '</span></span>' : '') +
			'<span class="gauche">' + tagEvt(c, m === 'apres') + feuTxt(c.nom, 'titre-evt') +
			(sec ? '<span class="ligne-s"><span class="palier-chip" style="color:' + PAL.S.chipC + ';background:' + PAL.S.chip + '">' + rubis(13, PAL.S.chipC) + 'SECRET</span><b>' + esc(nomComplet(sec.id)) + '</b>' + (bonusDe(sec.id, 'S') ? '<em>' + bonusTxt('S') + ' de dégâts</em>' : '') + '</span>'
				: '<span class="ligne-s"><b>' + esc(c.desc) + '</b></span>') +
			compteurSerie(c, m) + '</span>' +
			'<span class="milieu">' + milieu + '</span></div>';
	}

	

	function mythiques(c) { return c.objets.filter(function (o) { return o.p === 'M'; }); }
	
	
	var FONDS = { S: ['#FFC4B5', '#E0342B', '#6A1117', '#260A0E'], M: ['#FFF3CF', '#E8B040', '#85601C', '#2C2312'], L: ['#FFE0C8', '#F07F42', '#82391A', '#2D1811'],
		E: ['#EBDDFF', '#9D70EC', '#4B2C86', '#1C1538'], R: ['#DAEFFF', '#4497E2', '#1A5288', '#0F2439'], C: ['#E6EEF0', '#93ABB2', '#465D65', '#172A31'] };
	function fondP(p, x, y) {
		var f = FONDS[p] || FONDS.C;
		return 'background:radial-gradient(72% 78% at ' + (x || 50) + '% ' + (y || 44) + '%, ' + f[0] + ', ' + f[1] + ' 38%, ' + f[2] + ' 76%, ' + f[3] + ' 118%);';
	}
	function nomsHauts(c) {
		var p = c.objets.some(function (o) { return o.p === 'M'; }) ? 'M' : 'L';
		var l = c.objets.filter(function (o) { return o.p === p; }).sort(function (a, b) { return (b.id === c.vedette) - (a.id === c.vedette) || (S.cat.series[a.id] || 0) - (S.cat.series[b.id] || 0); }).map(function (o) { return skin(o.id); }), moitie = l[0] && l.every(function (s) { return s.nom === l[0].nom; });
		if (moitie && l.length > 1) return l.map(function (s) { return s.arme; }).join(' et ') + ' ' + l[0].nom;
		return (p === 'L' ? l.slice(0, 3) : l).map(function (s) { return s.nom; }).join(' · ');
	}
	function carteCaisse(c, i, k) {
		var n = nbCles(i), m = mythiques(c).length, f = familleDe(c), jour = S.jour.caisse === c.id;
		var mot = jour ? (S.jour.etat === 'dispo' ? '<em class="turq">CLÉ DU JOUR</em>' : '<em>1 OFFERTE PAR JOUR</em>')
			: f !== 'armes' ? '<em>' + esc(famille(f).court) + '</em>' : m > 1 ? '<em class="or">' + m + ' MYTHIQUES</em>' : '';
		return '<button class="carte k2-carte" data-a="caisse" data-i="' + i + '" style="--amb:' + c.amb + ';--acc:' + c.accent + ';animation-delay:' + (k * 45) + 'ms">' +
			'<span class="k2-lum"></span><img class="boite" src="' + imgCaisse(c.id) + '">' +
			'<span class="k2-pied"><span class="c"><b>' + esc(c.nom) + mot + '</b><span>' + esc(nomsHauts(c)) + '</span></span>' +
			(n ? '<span class="k2-prix a">' + ico('cle', 15, 2.6) + n + '</span>' : '<span class="k2-prix">' + kristal(17) + nombre(c.k) + '</span>') + '</span></button>';
	}
	function vueListe() {
		var ie = iEvt(), vendues = ordinaires(true), gardees = ordinaires().filter(function (i) { return vendues.indexOf(i) < 0; });
		
		if (ie >= 0 && (noel(caisse(ie)) || moment(caisse(ie)) === 'apres')) ie = -1;
		gardees = S.cat.caisses.map(function (c, i) { return i; }).filter(function (i) { return caisse(i).evenement && moment(caisse(i)) === 'apres' && nbCles(i) > 0; }).concat(gardees);
		var fil = S.fil.slice(0, 8).map(function (f, i) {
			var P = pal(f.p);
			return '<span class="puce ' + (f.p === 'M' || f.p === 'S' ? f.p : '') + (f.moi ? ' moi' : '') + '" style="animation-delay:' + (i * 50) + 'ms"><img src="' + imgSkin(f.ref) + '"><span class="qui">' + esc(f.moi ? 'Toi' : f.qui) + '</span><span class="quoi" style="color:' + P.c + '">' + (f.p === 'S' ? rubis(13) : '') + esc(nomComplet(f.ref)) + '</span></span>';
		}).join('') || '<span class="puce"><span class="qui" style="padding-left:8px">Les plus beaux tirages de la ville passent ici.</span></span>';
		
		var vieilles = gardees.map(function (i) { return '<button class="k2-vieille" data-a="caisse" data-i="' + i + '">' + ico('cle', 14, 2.6) + esc(caisse(i).nom) + ' <b>×' + nbCles(i) + '</b></button>'; }).join('');
		var haut = S.borne ? bandeauBorne("Tu es à la borne : choisis ta caisse, elle s'ouvre sur le grand écran.", 'liste') + (vieilles ? '<div class="direct">' + vieilles + '</div>' : '')
			: '<div class="direct">' + vieilles + '<span class="rouge"><i></i>EN DIRECT</span>' + fil + '</div>';
		var j = S.jour, jc = caisse(j.caisse && caisseId(j.caisse) >= 0 ? caisseId(j.caisse) : premiere()), bonus = caisse(j.bonus && caisseId(j.bonus) >= 0 ? caisseId(j.bonus) : premiere());
		var serie = j.serie || 0, jours = '';
		for (var d = 1; d <= 7; d++) {
			var fait = d <= serie, auj = !fait && d === serie + 1 && j.etat !== 'pris';
			jours += '<i class="' + (fait ? 'fait' : auj ? 'auj' : '') + (d === 7 ? ' fin' : '') + '">' + (fait ? ico('ok', 12, 3.6) : d === 7 ? etoile(13, 'currentColor') : d) + '</i>';
		}
		var jour = '<div class="k2-jour' + (j.etat === 'dispo' ? ' dispo' : '') + '"><img src="' + imgCaisse(jc.id) + '"><span class="c"><b>' +
			(j.etat === 'dispo' ? 'Ta clé du jour est prête' : j.etat === 'attente' ? 'Ta clé du jour dans ' + Math.max(1, Math.ceil(j.reste / 60)) + ' min' : 'Clé du jour prise, à demain') + '</b><small>Le 7<sup>e</sup> jour d\'affilée, une ' + esc(bonus.nom) + '</small></span>' +
			'<span class="jours-k2">' + jours + '</span>' + (j.etat === 'dispo' ? '<button class="b3d turq" data-a="jour">Prendre</button>' : '') + '</div>';
		var nu = nbUniques(), nt = nbSkins();
		var droite = S.premierAchat
			? '<div class="k2-double">' + etoile(22, '#3A2600') + '<span><b>Tes premières clés sont doublées</b><small>une seule fois, jusqu\'à ' + (S.cat.premierMax || 10) + ' clés offertes</small></span></div>'
			: '<button class="k2-coll" data-a="onglet" data-v="arsenal"><span class="l"><b>Ta collection</b><span>' + nu + ' sur ' + nt + '</span></span><span class="barre"><i style="width:' + Math.max(2, Math.round(100 * nu / nt)) + '%"></i></span></button>';
		return '<div class="vue k2-liste' + (ie >= 0 || (S.borne && vieilles) ? ' avec-evt' : '') + '"><div class="liste-defil">' + haut + (ie >= 0 ? heroEvt(ie) : '') +
			'<div class="k2-grille">' + vendues.map(function (i, k) { return carteCaisse(caisse(i), i, k); }).join('') + '</div></div>' +
			'<div class="k2-bas">' + jour + droite + '</div></div>';
	}

	 
	
	function duoCles(c) {
		var lp = packsDe(c), i0 = 0, i1 = -1, i;
		lp.forEach(function (q, k) { if (S.mult > 1 && q.n === S.mult) i0 = k; });
		for (i = i0 + 1; i < lp.length; i++) if (lp[i].r > 0) { i1 = i; break; }
		function un(k) {
			var q = lp[k];
			return '<button class="b3d or" data-a="manque" data-pack="' + k + '"><span class="reflet"></span><b>' + (q.n > 1 ? 'ENCORE ' + q.n : 'ENCORE UNE') + '</b>' +
				'<small>' + prixK(q.k, 14) + (barrePromo(q) ? '<s>' + nombre(q.kPlein) + '</s><em>−' + pctPromo(q) + ' %</em>'
					: q.r ? '<s>' + nombre(q.n * c.k) + '</s><em>−' + Math.round(q.r * 100) + ' %</em>' : '') + '</small></button>';
		}
		return '<div class="duo-cles">' + un(i0) + (i1 >= 0 ? un(i1) : '') + '</div>';
	}
	
	function pierres(id, t) {
		var tot = S.cat.series[id] || 0, sortis = Math.max(0, tot - restantsDe(id)), h = '';
		for (var k = 0; k < tot; k++) h += '<i' + (k < sortis ? ' class="pris"' : '') + '>' + (k < sortis ? '' : rubis(t || 17)) + '</i>';
		return '<span class="pierres">' + h + '</span>';
	}
	function serieTxt(id, court) {
		var tot = S.cat.series[id] || 0, r = restantsDe(id);
		return !tot ? '' : r > 0 ? (court ? 'plus que ' + r + ' sur ' + tot : 'Plus que ' + r + ' sur ' + tot + ' dans toute la ville') : 'Série épuisée';
	}
	
	function vitrine(c) {
		var id = S.voir, e = c.evenement, m = moment(c);
		var nav = '<button class="retour" data-a="onglet" data-v="liste">' + ico('gauche', 16, 2.8) + 'Toutes les caisses</button>' + (S.borne ? '' : '<span class="k2-nav"><button data-a="voisine" data-d="-1" title="La caisse d\'avant">' + ico('gauche', 18, 2.8) + '</button><button data-a="voisine" data-d="1" title="La caisse d\'après">' + ico('droite', 18, 2.8) + '</button></span>');
		if (id && S.cat.skins[id]) {
			var s = skin(id), p = palierDe(id), P = pal(p), co = estCosm(id), g = estGant(id), a = possede(id), av = avantage(id, p);
			var media = co && !sansVideo(id) ? '<div class="k2-video">' + clipHtml(id) + '</div>' : '<div class="k2-arme' + (aTour(id) ? ' tournable' : '') + '" data-id="' + id + '"><img src="' + imgHd(id) + '"></div>';
			return '<div class="scene-caisse k2-scene k2-objet" style="' + fondP(p, 50, 42) + 'border-color:rgba(' + P.rgb + ',.7)">' + rayons(P.rgb, p === 'M' || p === 'S' ? 0.2 : 0.1) + '<span class="k2-sol"></span>' + media +
				'<button class="retour" data-a="voirCaisse">' + ico('gauche', 16, 2.8) + 'La caisse</button>' + (!aTour(id) ? '' : '<span class="k2-astuce">' + ico('tourne', 15, 2.6) + 'Fais tourner avec la souris</span>') +
				'<div class="k2-nomme"><span class="palier-chip" style="color:' + P.chipC + ';background:' + P.chip + '">' + sceauPalier(p, 13, P.chipC) + P.NOM + '</span><span class="a">' + esc(quoi(id).toUpperCase()) + '</span><b>' + esc(s.nom) + '</b></div>' +
				'<div class="k2-faits">' + (av ? '<span class="or">' + ico(g ? 'gant' : 'viseur', 16, 2.4) + av + '</span>' : co ? '<span class="or">Sur toi, vu de toute la ville</span>' : '') +
				((p === 'M' || p === 'S') && S.cat.series[id] ? '<span>' + serieTxt(id) + '</span>' : '') + (a ? '<span class="turq">' + ico('ok', 14, 3.4) + 'Déjà à toi</span>' : '') + '</div></div>';
		}
		return '<div class="scene-caisse k2-scene' + (e ? ' evt ' + m : '') + (noel(c) ? ' noel' : '') + '" style="--amb:' + c.amb + ';--acc:' + c.accent + '">' + rayons(c.amb, 0.16) + '<span class="k2-lum"></span>' + (e ? feu(c) : '') + '<span class="onde" style="border-color:' + c.accent + '"></span>' +
			(noel(c) ? '' : '<img class="boite" src="' + imgCaisseXl(c.id) + '">') + nav +
			'<div class="k2-titre">' + (e && !noel(c) ? feuTxt(c.nom, 'nom-evt') : '<b>' + esc(c.nom) + '</b>') + '<span>' + esc(c.desc) + '</span>' +
			(e ? '<span class="temps-evt">' + (m === 'avant' ? 'ouverture ' + esc(quand(e.debut)) : m === 'pendant' ? (noel(c) ? 'Finit dans ' : 'se termine dans ') + rebours(e.fin) : 'terminé : tes clés s\'ouvrent toujours') + '</span>' : '') + '</div></div>';
	}
	
	function panneau(c, i) {
		var n = nbCles(i), vend = enVente(c), ouvre = n > 0 && (S.panneau !== 'acheter' || !vend), mults = S.borne ? MULTS_BORNE : MULTS, m = moment(c);
		var onglets = n && vend ? '<div class="k2-onglets"><button data-a="panneau" data-v="ouvrir" class="' + (ouvre ? 'on' : '') + '">Ouvrir <i>' + n + '</i></button><button data-a="panneau" data-v="acheter" class="' + (ouvre ? '' : 'on') + '">Prendre des clés</button></div>' : '';
		if (ouvre) {
			var max = mults.filter(function (x) { return x <= n; }).pop() || 1;
			if (S.mult > max || mults.indexOf(S.mult) < 0) S.mult = max;
			var bouton = S.borne ? '<button class="b3d turq ouvrir ecran" data-a="ville"' + (S.villeAttente ? ' disabled' : '') + '>' + (S.villeAttente ? 'LE GRAND ÉCRAN SE PRÉPARE…' : 'SUR LE GRAND ÉCRAN' + (S.mult > 1 ? ' ×' + S.mult : '')) + '</button>'
				: '<button class="b3d turq ouvrir" data-a="ouvrir">' + (S.mult > 1 ? 'OUVRIR ×' + S.mult : 'OUVRIR') + '<span class="kbd">ENTRÉE</span></button>';
			return '<div class="k2-panneau">' + onglets + '<div class="k2-reste"><span class="nb">' + n + '</span><span>' + (n > 1 ? 'clés' : 'clé') + '<b>' + esc(c.nom) + '</b></span></div>' +
				'<div class="k2-mult">' + mults.map(function (x) { return '<button data-a="mult" data-m="' + x + '" class="' + (x === S.mult ? 'on' : '') + '"' + (x > n ? ' disabled' : '') + '>×' + x + '</button>'; }).join('') + '</div>' + bouton +
				'<button class="interrupteur' + (S.cfg.rapide ? ' on' : '') + '" data-a="rapide">Ouverture rapide<span class="rail"><i></i></span></button>' + eclatsHtml(S.eclats, c.eclats) + '</div>';
		}
		if (!vend) return '<div class="k2-panneau vide"><b>' + (m === 'avant' ? 'En vente ' + esc(quand(c.evenement.debut)) : 'Plus en vente') + '</b><span>' + (m === 'avant' ? 'Prépare tes Kristaux.' : 'Ses clés s\'ouvrent toujours.') + '</span><button class="bplat" data-a="onglet" data-v="liste">Les autres caisses</button></div>';
		var lp = packsDe(c), q = lp[Math.min(S.pack, lp.length - 1)], pm = S.cat.premierMax || 10;
		var lignes = lp.map(function (x, k) {
			var b = premierDouble(c) ? Math.min(x.n, pm) : 0;
			return '<button class="k2-pack' + (k === Math.min(S.pack, lp.length - 1) ? ' on' : '') + '" data-a="pack" data-i="' + k + '"><b>' + x.n + '</b><span>' + (x.n > 1 ? 'clés' : 'clé') + (b ? ' <em class="plus">+' + b + ' offerte' + (b > 1 ? 's' : '') + '</em>' : '') + '</span>' +
				(barrePromo(x) ? '<em>−' + pctPromo(x) + ' %</em>' : x.r ? '<em>−' + Math.round(x.r * 100) + ' %</em>' : '') + '<u>' + kristal(16) + nombre(x.k) + '</u></button>';
		}).join('');
		return '<div class="k2-panneau achat-k2">' + (onglets || '<div class="k2-tetep"><b>' + (premierDouble(c) ? 'Clés doublées' : 'Prends tes clés') + '</b><span>' + (S.credits ? 'Tu as ' + kristal(14) + nombre(S.credits.solde) : '') + '</span></div>') +
			'<div class="k2-packs">' + lignes + '</div>' + paiementPage(i, q, c) + '</div>';
	}
	
	function paiementPage(i, q, c) {
		var k = S.credits, cr = parCredits(q.k), envoi = !!S.unclicEnCours, direct = q.n <= 10 && !S.borne, b;
		var dollars = c.dollars ? '<button class="k2-dollars' + (S.argent >= q.n * c.dollars ? '' : ' court') + '" data-a="dollars">' + ico('pieces', 16, 2.4) + '<span>Avec ton argent du jeu</span><b>' + argent(q.n * c.dollars) + '</b></button>' : '';
		if (k && k.belgique) return '<p class="k2-note">Les caisses payantes sont interdites en Belgique : tes Kristaux venus d\'une carte belge ne paient pas de clés.</p>' + dollars;
		if (cr) b = '<button class="b3d or maintenir payer' + (envoi ? ' envoye' : '') + '"' + (envoi ? ' disabled' : '') + ' data-mode="credits" data-caisse="' + i + '" data-n="' + q.n + '"><span class="remplir"></span><b>' +
			(envoi ? 'PAIEMENT EN COURS…' : direct ? 'ACHETER ET OUVRIR' : 'ACHETER ' + q.n + ' CLÉS') + '</b><span class="carte-l">' + (envoi ? 'Ne ferme pas le menu' : 'Garde appuyé · ' + kristal(15) + nombre(q.k)) + '</span></button>';
		else b = '<button class="b3d or payer recharger" data-a="payer"><span class="reflet"></span><b>RECHARGER</b><span class="carte-l">' + (!k ? 'Tes Kristaux arrivent…' : 'Il te manque ' + kristal(15) + nombre(q.k - k.solde)) + '</span></button>';
		return (S.cfg.majeur ? '' : caseMajeur()) + b + (S.erreurUc ? '<p class="k2-note faux">' + esc(S.erreurUc) + '</p>' : '') + dollars;
	}
	function tuileObjet(o, grand) {
		var s = skin(o.id), P = pal(o.p), on = S.voir === o.id, av = avantageCourt(o.id, o.p);
		return '<button class="k2-obj ouvrable' + (grand ? ' grand' : '') + (on ? ' on' : '') + '" data-a="voir" data-id="' + o.id + '" style="--p:' + P.rgb + ';' + fondP(o.p, 50, 40) + '"><img src="' + imgSkin(o.id) + '">' +
			'<span class="t"><span class="a">' + esc(quoiCourt(o.id)) + (av && grand ? ' · ' + av : '') + '</span><b>' + esc(s.nom) + '</b>' + (grand && S.cat.series[o.id] ? '<small>' + serieTxt(o.id, true) + '</small>' : '') + '</span>' +
			(possede(o.id) ? '<span class="possede">' + ico('ok', 11, 3.6) + '</span>' : '') + '</button>';
	}
	function vueCaisse() {
		var c = caisse(S.sel);
		S.selCle = S.sel;
		if (S.voir && !c.objets.some(function (o) { return o.id === S.voir; })) S.voir = null;
		var hauts = c.objets.filter(function (o) { return o.p === 'M' || o.p === 'S'; }), autres = c.objets.filter(function (o) { return o.p !== 'M' && o.p !== 'S'; }).map(function (o, k) { return [pal(o.p).rang, k, o]; }).sort(function (a, b) { return a[0] - b[0] || a[1] - b[1]; }).map(function (x) { return x[2]; });
		var cols = hauts.length ? (autres.length <= 14 ? 7 : 9) : 11, lh = hauts.length > 3 ? 2 : Math.max(1, hauts.length);
		var paliers = ['L', 'E', 'R', 'C'].filter(function (p) { return autres.some(function (o) { return o.p === p; }); });
		var cosm = caisseCosm(c), gants = caisseGants(c), mot = cosm ? 'cosmétiques' : gants ? 'paires de gants' : 'skins';
		return '<div class="vue k2-page">' + vitrine(c) + panneau(c, S.sel) +
			'<div class="k2-dedans"><div class="k2-legende"><b>' + c.objets.length + ' ' + mot + '</b>' + (cosm ? '<span>sur toi, vus de toute la ville</span>' : '<span>plus c\'est rare, plus ' + (gants ? 'ton arme reste stable' : 'tu tapes fort') + '</span>') +
			'<span class="p">' + (hauts.some(function (o) { return o.p === 'S'; }) ? ['S'] : []).concat(hauts.length ? ['M'] : []).concat(paliers).map(function (p) { return '<i style="background:' + PAL[p].c + '"></i>' + PAL[p].nom + (cosm ? '' : ' <em>' + (gants ? reculTxt(p) : bonusTxt(p)) + '</em>'); }).join('') + '</span></div>' +
			'<div class="k2-objets">' + (hauts.length ? '<div class="k2-hauts n' + Math.min(4, hauts.length) + '" style="grid-template-columns:repeat(' + lh + ',minmax(0,1fr))">' + hauts.map(function (o) { return tuileObjet(o, true); }).join('') + '</div>' : '') +
			'<div class="k2-autres" style="grid-template-columns:repeat(' + cols + ',minmax(0,1fr))">' + autres.map(function (o) { return tuileObjet(o); }).join('') + '</div></div></div></div>';
	}
	

	var tour = null, TOURS = {}, AVEC_TOUR = ' ak47_anarchy ak47_aztec ak47_bloodsport ak47_empress ak47_fireserpent ak47_gold_arabesque ak47_island_floral ak47_mastery ak47_noel ak47_phantom_disruptor ak47_point_disarray ak47_professional ak47_strone awp_dragon awp_enamel awp_exoskeleton awp_gungnir awp_hydra awp_limbo_snake awp_mastery awp_medusa awp_neonoir awp_noel awp_strone awp_wildfire awp_zone9 deagle_aggressor deagle_aureus deagle_corinthian deagle_corroden deagle_exo deagle_mecha deagle_printstream glock_dark_fall glock_elite_camo glock_liquescent glock_moon_rabbit glock_noir glock_warmaiden glock_wrathys m4a1_basilisk m4a1_ct_elegant_update m4a1_hyper_beast m4a1_metritera m4a1_milspec m4a1_nightmare m4a1_printstream m4a1_snakebite_gold m4a1_soultaker m4a4_chopper_ghost m4a4_emperor m4a4_hellfire m4a4_howling m4a4_neo_noir mac10_checker mac10_fish_bait mac10_monkeyflage mac10_nacre mac10_neonrider mac10_redhot mp9_deadly_poison mp9_food_chain mp9_goo mp9_island_floral mp9_starlight mp9_superlight nova_antique nova_ranger nova_sci_fi nova_walnut sawedoff_black_sand sawedoff_devourer sawedoff_fubar sawedoff_kisslove usp_cut usp_cyrex usp_kill_confirmed usp_progressiv usp_tactical_camo usp_voltage xm1014_caritas xm1014_oxide_blaze xm1014_spectrum xm1014_watchdog ';
	function aTour(id) { return AVEC_TOUR.indexOf(' ' + id + ' ') >= 0; }
	function imagesTour(id) {
		if (TOURS[id]) return TOURS[id];
		var t = TOURS[id] = { l: [], n: 0 };
		for (var k = 0; k < 36; k++) (function (k) {
			var im = new Image();
			im.onload = function () { t.n++; if (tour && tour.id === id) peindreTour(); };
			im.onerror = function () { t.rate = true; };
			im.src = S.cfg.images + 'n/t/' + id + '/' + (k < 10 ? '0' : '') + k + '.webp';
			t.l[k] = im;
		})(k);
		return t;
	}
	
	function largeurTour(el, id) {
		var l = el.clientWidth || 740, h = el.clientHeight || 306, haut = /^(deagle|glock|usp|mac10|mp9)_/.test(id) ? 610 : 430;
		return Math.round(108 * Math.min(1, h / haut * 1200 / l)) + '%';
	}
	function peindreTour() {
		if (!tour || !tour.cv) return;
		var t = TOURS[tour.id], k = ((Math.round(tour.a) % 36) + 36) % 36, im = t.l[k], d = 0;
		while (!(im && im.complete && im.naturalWidth) && d < 18) { d++; im = t.l[(k + d) % 36]; if (!(im && im.complete && im.naturalWidth)) im = t.l[(k - d + 36) % 36]; }
		if (!(im && im.naturalWidth)) return;
		if (tour.vu === im) return;
		tour.vu = im;
		if (!tour.el.classList.contains('tourne')) tour.el.classList.add('tourne');
		var g = tour.cv.getContext('2d'); g.clearRect(0, 0, 1200, 640); g.drawImage(im, 0, 0, 1200, 640);
	}
	document.addEventListener('mousedown', function (e) {
		var el = e.button === 0 && e.target.closest && e.target.closest('.tournable');
		if (!el || S.spect) return;
		var id = el.getAttribute('data-id');
		e.preventDefault();
		var cv = el.querySelector('canvas');
		if (!cv) { cv = document.createElement('canvas'); cv.width = 1200; cv.height = 640; cv.style.width = largeurTour(el, id); el.appendChild(cv); }
		if (!tour || tour.id !== id || tour.el !== el) tour = { id: id, el: el, cv: cv, a: 0 };
		tour.tire = e.clientX; tour.v = 0;
		el.classList.add('prise');
		imagesTour(id); peindreTour();
	});
	document.addEventListener('mousemove', function (e) {
		if (!tour || tour.tire == null) return;
		var dx = (e.clientX - tour.tire) / (K.zoom || 1);
		tour.tire = e.clientX; tour.v = -dx / 17; tour.a += tour.v;
		peindreTour();
	});
	document.addEventListener('mouseup', function () {
		if (!tour || tour.tire == null) return;
		tour.tire = null; tour.el.classList.remove('prise');
		var t = tour;
		(function glisse() {
			if (tour !== t || t.tire != null || Math.abs(t.v) < 0.04 || !document.contains(t.el)) return;
			t.a += t.v; t.v *= 0.9; peindreTour(); requestAnimationFrame(glisse);
		})();
	});
	

	function clip(id, ext) { return S.cfg.images + 'v/' + id + ext; }
	
	var CLIP_MUET = { cosm_deuxieme_tete: true };
	function sansVideo(id) { return !!(S.sansVideo && S.sansVideo[id]); }
	
	
	
	function clipHtml(id, sansSon) {
		var on = !!S.cosmSon && Son.actif() && !CLIP_MUET[id], son = on && !sansSon;
		return '<video class="clip" data-id="' + id + '" src="' + clip(id, '.webm') + '" poster="' + clip(id, '_apercu.webp') + '" autoplay muted loop playsinline preload="auto" oncanplay="if(this.paused&&!window.KAVEN_DORT){var r=this.play();if(r&&r.catch)r.catch(function(){})}"></video>' +
			(son ? '<audio class="son-clip" data-id="' + id + '" src="' + clip(id, '.ogg') + '" autoplay loop></audio>' : '') +
			(CLIP_MUET[id] ? '' : '<button class="son-c' + (on ? ' on' : '') + '" data-a="cosmSon" title="Le son du jeu">' + ico(on ? 'voix' : 'muet', 18) + '</button>');
	}
	

	function majSonClips() {
		var on = !!S.cosmSon && Son.actif() && !K.dort;
		[].forEach.call(document.querySelectorAll('video.clip[data-id]'), function (v) {
			var id = v.getAttribute('data-id'), boite = v.parentNode;
			if (CLIP_MUET[id] || v.classList.contains('survol') || !boite) return;
			var a = boite.querySelector('audio.son-clip');
			if (on && !a) {
				boite.insertAdjacentHTML('beforeend', '<audio class="son-clip" data-id="' + id + '" src="' + clip(id, '.ogg') + '" loop></audio>');
				a = boite.querySelector('audio.son-clip');
				
				try { a.currentTime = v.currentTime || 0; } catch (x) {}
				try { var r = a.play(); if (r && r.catch) r.catch(function () {}); } catch (x) {}
			}
			if (!on && a) { try { a.pause(); } catch (x) {} a.remove(); }
			var b = boite.querySelector('.son-c');
			if (b) { b.classList.toggle('on', on); b.innerHTML = ico(on ? 'voix' : 'muet', 18); }
		});
	}
	
	var survolClip = null;
	function finSurvolClip() {
		if (!survolClip) return;
		[].forEach.call(survolClip.querySelectorAll('.survol, .voile-survol'), function (v) { try { if (v.pause) v.pause(); } catch (x) {} v.remove(); });
		survolClip.classList.remove('en-video', 'joue');
		survolClip = null;
	}
	function survolerClip(t) {
		var id = t && t.getAttribute('data-id');
		if (t === survolClip) return;
		finSurvolClip();
		if (!t || !estCosm(id) || sansVideo(id) || K.dort || S.phase) return;
		survolClip = t;
		t.classList.add('en-video');
		t.insertAdjacentHTML('afterbegin', '<video class="clip survol" data-id="' + id + '" src="' + clip(id, '.webm') + '" poster="' + clip(id, '_apercu.webp') + '" muted loop playsinline preload="auto" oncanplay="this.classList.add(\'joue\');if(this.parentNode)this.parentNode.classList.add(\'joue\');if(this.paused&&!window.KAVEN_DORT){var r=this.play();if(r&&r.catch)r.catch(function(){})}"></video><span class="voile-survol"></span>');
	}
	function jouerClips() {
		if (K.dort) return;
		[].forEach.call(document.querySelectorAll('video.clip, audio.son-clip'), function (m) { if (m.paused) { try { var r = m.play(); if (r && r.catch) r.catch(function () {}); } catch (x) {} } });
	}
	

	var sig3d = '';
	function maj3D() {
		var g = S.modale && S.modale.genre === 'apercu' && !S.phase && !K.dort && S.cat ? ]==]

