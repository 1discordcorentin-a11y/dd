-- oink.industries
-- lua source: addons/kvn_urssaf/lua/kvn_urssaf/cl_web_4.lua

KvnUrssaf = KvnUrssaf or {} KvnUrssaf.Web = KvnUrssaf.Web or {} KvnUrssaf.Web[4] = [==[

		(e.declarer ? '<span class="regret">Déclaré à temps, ça t’aurait coûté ' + K.eur(e.declarer) + '.</span>' : '') : '';
	carte().innerHTML = '<div class="carte">' + grain() + '<div class="carte-temps" id="a-temps" style="width:100%"></div><div class="carte-corps">' +
		tete('AVIS DE CONTRÔLE', 'remis en main propre', true) +
		'<div><h2>Contrôle de tes déclarations</h2><p class="texte">' + K.esc(nomControleur()) + ', ' + K.esc((t.autre && t.autre.grade) || 'contrôleur de l’URSSAF').toLowerCase() +
		', te demande de présenter tes comptes. Tu as ' + Math.round(A.total) + ' secondes pour lui répondre.</p></div>' +
		chiffres + '<div id="a-zone"></div></div></div>';
	A.menu();
	chronoAvis();
	K.son('avis');
};

A.menu = function () {
	A.etape = 'avis';
	K.$('a-zone').innerHTML = '<div class="choix-liste">' +
		'<button class="choix c1" id="a-c1"><svg width="26" height="26" viewBox="0 0 24 24" aria-hidden="true"><path d="M7 3.5h7.5L19 8v12.5H7z" fill="none" stroke="#7FE8DC" stroke-width="1.8" stroke-linejoin="round"/><path d="M14 3.5V8h5M10 12.5h6M10 16h6" fill="none" stroke="#7FE8DC" stroke-width="1.8" stroke-linecap="round"/></svg>' +
		'<span class="t"><b>Présenter mes comptes</b><span>Il épluche ton relevé pendant 20 secondes.</span></span><kbd>1</kbd></button>' +
		'<button class="choix c2" id="a-c2"><svg width="26" height="26" viewBox="0 0 24 24" aria-hidden="true"><rect x="3" y="6" width="18" height="12.5" rx="1.5" fill="none" stroke="#2B1C0B" stroke-width="1.8"/><path d="M3.5 7l8.5 6.2L20.5 7" fill="none" stroke="#2B1C0B" stroke-width="1.8" stroke-linejoin="round"/></svg>' +
		'<span class="t"><b>Glisser une enveloppe</b><span>S’il la prend, ton dossier est classé. S’il refuse, +10 %.</span></span><kbd>2</kbd></button>' +
		'<button class="choix c3" id="a-c3"><svg width="26" height="26" viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="8.5" fill="none" stroke="#C8412F" stroke-width="1.8"/><path d="M6.2 6.2l11.6 11.6" stroke="#C8412F" stroke-width="1.8" stroke-linecap="round"/></svg>' +
		'<span class="t"><b>Refuser le contrôle</b><span>Obstacle à contrôle : montant doublé, police prévenue.</span></span><kbd>3</kbd></button></div>';
	K.$('a-c1').addEventListener('click', function () { A.choisir(1); });
	K.$('a-c2').addEventListener('click', function () { A.choisir(2); });
	K.$('a-c3').addEventListener('click', function () { A.choisir(3); });
};


A.choisir = function (n) {
	if (A.etape === 'avis') {
		if (n === 1) { A.envoyer('presenter'); }
		else if (n === 2) { A.pageEnveloppe(); }
		else if (n === 3) { A.envoyer('refuser'); }
	} else if (A.etape === 'enveloppe') {
		if (n === 1) A.envoyer('enveloppe', A.montant);
		else if (n === 3) { if (A.controle && A.controle.phase === 'releve') A.pendant(); else A.menu(); }
	}
};

A.envoyer = function (choix, montant) {
	K.action('avis', { choix: choix, montant: montant || 0 });
	K.son(choix === 'refuser' ? 'refus' : 'papier');
	var titres = {
		presenter: ['Comptes présentés', 'Il épluche ton relevé. Rester là, c’est le mieux.'],
		enveloppe: ['Enveloppe glissée', 'Il a 10 secondes pour la prendre ou la refuser.'],
		refuser: ['Contrôle refusé', 'Obstacle à contrôle. La police est prévenue.']
	};
	var t = titres[choix];
	A.etape = 'envoye';
	var zone = K.$('a-zone');
	if (zone) zone.innerHTML = '<div class="attente"><svg class="tourne" width="26" height="26" viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3a9 9 0 1 1-8.5 6" fill="none" stroke="#7FE8DC" stroke-width="2.4" stroke-linecap="round"/></svg>' +
		'<span class="t"><b>' + t[0] + '</b><span>' + t[1] + '</span></span></div>';
};

A.pageEnveloppe = function () {
	A.etape = 'enveloppe';
	var e = (A.controle && A.controle.estimation) || {};
	var max = Math.max(0, A.solde);
	var conseil = e.siTout ? Math.round(e.siTout * 0.4 / 1000) * 1000 : 10000;
	A.montant = Math.max(Math.min(conseil, max), Math.min(1000, max));
	var puces = [10000, 25000, 50000].filter(function (v) { return v < max; });
	var html = '<div style="display:flex;flex-direction:column;gap:12px"><span style="font-weight:600;font-size:15px">Combien tu glisses dans l’enveloppe ?</span>';
	if (max < 1) {
		html += '<span style="font-size:14px;color:#8E2E22">Tu n’as pas un euro sur toi. Difficile de soudoyer qui que ce soit.</span>' +
			'<div class="deux"><button class="bt-retour" id="a-retour" style="flex-grow:1">Retour</button></div></div>';
	} else {
		html += '<div class="somme-env"><span class="etiquette">Montant</span><b id="a-somme">' + K.eur(A.montant) + '</b></div>' +
			'<input class="curseur" id="a-curseur" type="range" min="1" max="' + Math.floor(max) + '" step="1" value="' + A.montant + '" aria-label="Montant de l’enveloppe">' +
			'<div class="puces">';
		puces.forEach(function (v) { html += '<button class="puce-somme" data-v="' + v + '">' + K.eur(v) + '</button>'; });
		html += '<button class="puce-somme" data-v="' + Math.floor(max) + '">Tout (' + K.eur(max) + ')</button></div>' +
			'<div class="deux"><button class="bt-plein" id="a-glisser">Glisser l’enveloppe <span style="opacity:.6">· 1</span></button>' +
			'<button class="bt-retour" id="a-retour">Retour · 3</button></div></div>';
	}
	var zone = K.$('a-zone') || K.$('a-zone-bulle');
	zone.innerHTML = html;
	var r = K.$('a-retour');
	if (r) r.addEventListener('click', function () { A.choisir(3); });
	if (max < 1) return;
	var curseur = K.$('a-curseur');
	function poser(v) {
		v = Math.max(1, Math.min(Math.floor(max), Math.round(v)));
		
		if (v > 2000 && v < max) v = Math.round(v / 500) * 500;
		A.montant = v;
		K.$('a-somme').textContent = K.eur(v);
		curseur.value = String(v);
	}
	curseur.addEventListener('input', function () { poser(Number(curseur.value)); });
	var boutons = zone.querySelectorAll('.puce-somme');
	for (var i = 0; i < boutons.length; i++) boutons[i].addEventListener('click', function () { poser(Number(this.getAttribute('data-v'))); K.son('clic'); });
	K.$('a-glisser').addEventListener('click', function () { A.choisir(1); });
};


A.pendant = function () {
	annulerFermeture();
	A.etape = 'pendant';
	var inopine = A.controle && A.controle.inopine;
	var lignes = '';
	var n = Math.max(1, Math.min(10, A.nb || 8));
	var w1 = [46, 88, 104, 96, 52, 112, 88, 98, 70, 90], w2 = [30, 52, 44, 52, 44, 52, 44, 44, 40, 50];
	for (var i = 0; i < n; i++) {
		lignes += '<div class="mini-ligne" id="a-mini-' + i + '">' + (A.estPlace(i) ? '<span class="f"></span>' : '') +
			'<i style="width:24px;background:#B9B1A1;height:6px"></i><i style="width:' + w1[i] + 'px;background:#5E6A6F"></i><i style="flex-grow:1"></i><i style="width:' + w2[i] + 'px;background:#34434A"></i></div>';
	}
	carte().innerHTML = (inopine ? '<div class="bandeau-inopine"><span>DICTATURE</span>Contrôle inopiné : pas d’avis, pas de délai.</div>' : '') +
		'<div class="bulle"><div class="bulle-tete"><span class="clignote"></span><b>Il épluche tes comptes</b><span class="chrono" id="a-chrono">0:20</span></div>' +
		'<div class="mini"><div class="mini-tete"><b>URSSAF</b><span>RELEVÉ DE COMPTE</span></div>' + lignes + '</div>' +
		'<div class="compte-sur"><b id="a-nb">' + A.surlignees + '</b><span id="a-nb-txt">' + (A.surlignees > 1 ? 'lignes surlignées pour l’instant' : 'ligne surlignée pour l’instant') + '</span></div>' +
		(inopine ? '<div id="a-zone-bulle"><button class="bt-env" id="a-env" style="width:100%">Glisser une enveloppe</button></div>' : '') +
		'<span class="note">Partir maintenant, c’est un obstacle à contrôle : montant doublé et police prévenue.</span></div>';
	if (inopine) K.$('a-env').addEventListener('click', function () {
		
		carte().insertAdjacentHTML('beforeend', '<div class="carte" style="left:auto;right:48px;transform:none;width:480px">' + grain() + '<div class="carte-corps"><div id="a-zone"></div></div></div>');
		A.pageEnveloppe();
	});
	K.quatreFois('avis', function () {
		var el = K.$('a-chrono');
		if (!el) { K.quatreFois('avis', null); return; }
		el.textContent = K.chrono(K.resteDe(A.echeance));
	});
};
A.estPlace = function (i) { for (var k in A.places) if (A.places.hasOwnProperty(k) && A.places[k] === i) return true; return false; };

A.releve = function (t) {
	A.nb = Math.max(1, Math.min(10, t.nb || 8));
	A.places = {}; A.surlignees = 0;
	A.echeance = K.echeance(t.reste || 20);
	A.pendant();
};

A.surlignage = function (t) {
	if (A.etape !== 'pendant') return;
	var id = String(t.ligne);
	if (t.actif) {
		if (A.places[id] == null) {
			
			var libres = [];
			for (var i = 0; i < A.nb; i++) if (!A.estPlace(i)) libres.push(i);
			if (libres.length) {
				var h = 0; for (var j = 0; j < id.length; j++) h = (h * 31 + id.charCodeAt(j)) >>> 0;
				A.places[id] = libres[h % libres.length];
			}
		}
		var el = K.$('a-mini-' + A.places[id]);
		if (el && !el.querySelector('.f')) el.insertAdjacentHTML('afterbegin', '<span class="f"></span>');
	} else if (A.places[id] != null) {
		var el2 = K.$('a-mini-' + A.places[id]);
		var f = el2 && el2.querySelector('.f');
		if (f) f.parentNode.removeChild(f);
		delete A.places[id];
	}
	A.surlignees = t.nb != null ? t.nb : Object.keys(A.places).length;
	var nb = K.$('a-nb'), tx = K.$('a-nb-txt');
	if (nb) nb.textContent = String(A.surlignees);
	if (tx) tx.textContent = A.surlignees > 1 ? 'lignes surlignées pour l’instant' : 'ligne surlignée pour l’instant';
	K.son('surligne-loin');
};


function tamponCoin(mot, couleur) {
	var d = new Date();
	function z(n) { return (n < 10 ? '0' : '') + n; }
	setTimeout(function () { K.son('tampon'); }, 690);
	return '<div class="tampon-coin" style="color:' + couleur + '"><span class="lisere"></span><b>' + mot + '</b><span>URSSAF DE KAVEN · ' + z(d.getDate()) + '.' + z(d.getMonth() + 1) + '</span></div>';
}

A.verdictRecu = function (v) {
	annulerFermeture();
	A.verdict = v;
	A.etape = 'verdict';
	K.quatreFois('avis', null);
	var nom = nomControleur();
	var h = '', mot = '', couleur = '#C8412F', type = 'AVIS DE REDRESSEMENT', sous = K.reference(nom);
	if (v.genre === 'redressement' && (v.total || 0) > 0) {
		
		var pc = K.partsControle(v);
		h = '<h2>Tu t’es fait redresser</h2><div class="lignes-avis">' +
			'<div><span>Ventes retenues (' + K.pluriel(pc.justes, 'ligne', 'lignes') + ')</span><b>' + K.eur(v.base) + '</b></div>' +
			'<div><span>Taux de redressement</span><b>' + K.pct(v.taux || 0.15) + '</b></div>' +
			'<div><span>Majoration de retard</span><b>' + K.pctSigne(v.majRetard) + '</b></div>' +
			'<div id="a-majc"><span>' + (v.parfait ? 'Majoration de contrôle, sans faute' : 'Majoration de contrôle (' + pc.justes + ' × 5 %)') + '</span><b>' + K.pctSigne(pc.controle) + '</b></div>' +
			(pc.corruption ? '<div id="a-corr"><span>Tentative de corruption</span><b>' + K.pctSigne(pc.corruption) + '</b></div>' : '') +
			(v.dictature ? '<div><span>Dictature</span><b>×1,5</b></div>' : '') +
			(v.recidive ? '<div><span>Récidive</span><b>×1,5</b></div>' : '') +
			'<div class="total"><span>Prélevé sur toi</span><b id="a-total">' + K.eur(v.paye != null ? v.paye : v.total) + '</b></div>' +
			((v.reste || 0) > 0 ? '<div class="reste"><span>Reste dû</span><b id="a-reste">' + K.eur(v.reste) + '</b></div>' : '') + '</div>';
		if ((v.reste || 0) > 0) h += '<div class="avertir">' + K.SVG.alerte + '<span>Tu n’avais pas assez sur toi. Tant que le reste dû n’est pas payé, il peut mettre tes machines sous scellés. Paie-le dans l’appli URSSAF du téléphone.</span></div>';
		if (v.contestable) {
			var chances = Math.min(90, 35 * (v.erreurs || 1));
			h += '<div id="a-recours" class="recours"><p>Il a surligné ' + (v.erreurs > 1 ? v.erreurs + ' lignes' : 'une ligne') + ' à tort. C’est un vice de procédure : tu peux contester, avec' + chances + ' % de chances de faire sauter la majoration de contrôle.</p>' +
				'<div class="deux"><button class="bt-recours" id="a-contester">Contester</button><span>Tu as encore <b class="mono" id="a-recours-chrono">0:20</b> pour te décider.</span></div></div>';
		}
		mot = 'REDRESSEMENT';
	} else if (v.genre === 'redressement') {
		h = '<h2>Contrôle sans suite</h2><p class="texte">Il n’a rien trouvé à redresser. Tu t’en sors bien cette fois, mais tes ventes non déclarées sont toujours là.</p>';
		mot = 'SANS SUITE'; couleur = '#3F6C8A'; type = 'CONTRÔLE TERMINÉ';
	} else if (v.genre === 'conforme') {
		
		var ordre = (v.cache || 0) > 0 ? 'Rien d’assez gros pour un redressement.' : 'Tes comptes sont en ordre.';
		if ((v.indemnite || 0) > 0) {
			h = '<h2>Rien à signaler</h2><p class="texte">' + ordre + ' Pour le dérangement, l’URSSAF te dédommage.</p>' +
				'<div class="bilan-ok"><span class="t"><b>Indemnité de dérangement</b><span>Payée par le contrôleur, de sa poche.</span></span><b style="color:#9BE15D">' + K.eurSigne(v.indemnite) + '</b></div>';
		} else {
			h = '<h2>Rien à signaler</h2><p class="texte">' + ordre + ' Le contrôleur devait te dédommager, mais il n’avait pas de quoi.</p>';
		}
		mot = 'CONFORME'; couleur = '#1E7F72'; type = 'CONTRÔLE TERMINÉ';
	} else if (v.genre === 'obstacle') {
		h = '<h2>Obstacle à contrôle</h2><div class="lignes-avis">' +
			'<div><span>Taxation forfaitaire (montant doublé)</span><b>' + K.eur(v.total || 0) + '</b></div>' +
			'<div class="total"><span>Prélevé sur toi</span><b>' + K.eur(v.paye || 0) + '</b></div>' +
			((v.reste || 0) > 0 ? '<div class="reste"><span>Reste dû</span><b>' + K.eur(v.reste) + '</b></div>' : '') + '</div>' +
			'<div class="avertir">' + K.SVG.alerte + '<span>La police a ton signalement pour 5 minutes.' + ((v.reste || 0) > 0 ? ' Et tant que le reste dû court, tes machines risquent les scellés.' : '') + '</span></div>';
		mot = 'OBSTACLE';
	} else if (v.genre === 'classe') {
		h = '<h2>Dossier classé</h2><p class="texte">Il a pris ton enveloppe de ' + K.eur(v.enveloppe || 0) + '. Ton compte repart à zéro. Si l’inspection interne s’en mêle, ton dossier revient et l’enveloppe est perdue.</p>';
		mot = 'SANS SUITE'; couleur = '#5B4BA8'; type = 'CONTRÔLE TERMINÉ';
	}
	carte().innerHTML = '<div class="carte">' + grain() + '<div class="carte-corps">' + tete(type, sous, false) + h + '</div>' + tamponCoin(mot, couleur) + '</div>';
	if (v.contestable) {
		var fin = K.echeance(v.resteContestation || 20);
		K.$('a-contester').addEventListener('click', function () {
			K.action('contester', {});
			K.quatreFois('avis', null);
			K.$('a-recours').outerHTML = '<div id="a-recours" class="attente" style="background:rgba(15,42,51,.06);color:#14232A"><svg class="tourne" width="26" height="26" viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3a9 9 0 1 1-8.5 6" fill="none" stroke="#0F2A33" stroke-width="2.4" stroke-linecap="round"/></svg><span class="t"><b>La commission de recours relit ton dossier…</b></span></div>';
		});
		K.quatreFois('avis', function () {
			var el = K.$('a-recours-chrono');
			if (!el) { K.quatreFois('avis', null); return; }
			var r = K.resteDe(fin);
			el.textContent = K.chrono(r);
			if (r <= 0) { K.quatreFois('avis', null); var rc = K.$('a-recours'); if (rc) rc.style.display = 'none'; A.fermer(3000); }
		});
		A.fermer(26000);
	} else {
		A.fermer(v.genre === 'obstacle' ? 10000 : 8000);
	}
};

A.contestation = function (t) {
	var rc = K.$('a-recours');
	if (!rc) return;
	if (t.reussie) {
		
		var avant = A.verdict ? (A.verdict.paye != null ? A.verdict.paye : A.verdict.total) : 0;
		var paye = t.paye != null ? t.paye : Math.min(avant, t.total || 0);
		var rendu = t.rendu != null ? Math.max(0, t.rendu) : Math.max(0, avant - paye);
		var texte = rendu > 0 ? 'La majoration de contrôle saute. On te rend la différence.'
			: ((t.reste || 0) > 0 ? 'La majoration de contrôle saute. Ton reste dû baisse d’autant.' : 'La majoration de contrôle saute.');
		rc.outerHTML = '<div class="bilan-ok"><span class="t"><b>Contestation acceptée</b><span>' + texte + '</span></span>' +
			(rendu > 0 ? '<b style="color:#9BE15D">' + K.eurSigne(rendu) + '</b>' : '') + '</div>';
		var mc = K.$('a-majc'); if (mc) mc.classList.add('barre');
		var cr = K.$('a-corr'); if (cr) cr.classList.add('barre');
		var tt = K.$('a-total'); if (tt) tt.textContent = K.eur(paye);
		var rs = K.$('a-reste'); if (rs && t.reste != null) rs.textContent = K.eur(t.reste);
		K.son(rendu > 0 ? 'caisse' : 'papier');
	} else {
		rc.outerHTML = '<div class="bilan-ko"><b>Contestation rejetée</b><span>Le redressement est maintenu tel quel. Prochaine fois, déclare.</span></div>';
		K.son('rate');
	}
	A.fermer(6000);
};

</script>
<script>


'use strict';

(function () {
	var mode = 'feuille';

	
	function interrompu(raison) {
		var textes = {
			cible_morte: 'Ta cible est tombée.',
			cible_arretee: 'Ta cible vient d’être arrêtée.',
			controleur_mort: 'Tu es tombé.',
			metier: 'Tu as rendu ton porte-bloc.',
			eloigne: 'Tu t’es trop éloigné de ta cible.',
			suspension: 'Tu viens d’être suspendu.'
		};
		return textes[raison] || 'Personne ne paie, le dossier reste ouvert.';
	}

	var feuille = {
		carriere: function (t) { F.carriere = t; if (F.vue === 'tournee') F.rendreTournee(); },
		dossiers: function (t) { F.dossiers = t; if (F.vue === 'tournee') F.rendreTournee(); },
		suivi: function (t) { F.suivi = t; F.majPalier(); },
		controle: function (t) {
			if (t.role !== 'controleur') return;
			var nouveau = !R.controle || R.controle.id !== t.id;
			R.controle = t;
			if (t.phase === 'avis') { R.echeance = K.echeance(t.reste); R.attente(); }
			else if (t.phase === 'releve' && nouveau) { R.echeance = K.echeance(t.reste); R.attente(); }
		},
		releve: function (t) { R.releve(t); },
		enveloppe: function (t) { R.enveloppe(t); },
		verdict: function (t) { R.verdict(t); },
		contestation: function (t) { R.contestation(t); },
		fin: function (t) {
			if (R.dernierVerdict) return; 
			if (!R.controle) return;
			var c = K.$('f-contenu');
			c.innerHTML = K.entete('CONTRÔLE', K.reference('')) + '<div class="double"></div><div class="pv-titre"><b>Contrôle annulé</b><span>' + K.esc(interrompu(t.raison)) + '</span></div>';
			K.$('f-pied').innerHTML = '<span>Dossier suivant dans un instant</span><span></span>';
			K.quatreFois('releve', null); K.quatreFois('attente', null);
			R.retourTournee(2500);
		}
	};

	var avis = {
		controle: function (t) {
			if (t.role !== 'cible') return;
			A.controle = t;
			if (t.phase === 'avis') A.avis(t, t.solde);
			else if (t.phase === 'releve' && A.etape !== 'pendant') { A.echeance = K.echeance(t.reste); if (t.inopine) A.pendant(); }
		},
		releve: function (t) { A.releve(t); },
		surlignage: function (t) { A.surlignage(t); },
		verdict: function (t) { A.verdictRecu(t); },
		contestation: function (t) { A.contestation(t); },
		fin: function () { if (!A.verdict) A.fermer(0); }
	};

	window.kvn = {
		mode: function (m) {
			mode = m === 'avis' ? 'avis' : 'feuille';
			document.body.setAttribute('data-mode', mode);
			if (mode === 'feuille') F.montrer('tournee');
		},
		recevoir: function (op, json) {
			var t = (typeof json === 'string') ? JSON.parse(json || '{}') : (json || {});
			var table = mode === 'avis' ? avis : feuille;
			if (table[op]) table[op](t);
		},
		touche: function (n) { if (mode === 'avis') A.choisir(Number(n)); },
		
		apercu: function (quoi) {
			var nom = 'Kevin Lefèvre';
			var lignes = [
				{ id: 'a', heure: '16:42', libelle: 'Salaire', origine: 'Mairie de Kaven · paie Mineur', montant: 444 },
				{ id: 'b', heure: '16:51', libelle: 'Vente de lingots', origine: 'Acheteur PNJ · Fonderie', montant: 18400 },
				{ id: 'c', heure: '16:58', libelle: 'Virement de Sacha', origine: 'Joueur · Sacha Moreau', montant: 2000 },
				{ id: 'd', heure: '17:04', libelle: 'Remboursement', origine: 'Acheteur PNJ · Fonderie', montant: 12750 },
				{ id: 'e', heure: '17:10', libelle: 'Retrait', origine: 'Distributeur · place de la Mairie', montant: 5000 },
				{ id: 'f', heure: '17:13', libelle: 'Cadeau de mamie', origine: 'Acheteur PNJ · Fonderie', montant: 21300 },
				{ id: 'g', heure: '17:21', libelle: 'Vente de lingots', origine: 'Acheteur PNJ · Fonderie', montant: 9600 },
				{ id: 'h', heure: '17:26', libelle: 'Gain au casino', origine: 'Casino de Kaven · machine 4', montant: 3500 }
			];
			var carriere = { nom: 'Lucas Garnier', matricule: '0427', grade: 3, nomGrade: 'Inspecteur du recouvrement', total: 3400000, prochain: 6000000, commission: 0.19, serie: 3, mult: 1.2, stats: { controles: 6, reussis: 5 } };
			var dossiers = { suivi: 'a', liste: [
				{ id: 'a', genre: 'auto', secteur: 'Laboratoire', quartier: 'Port / entrepôts', tranche: 2, age: 52 },
				{ id: 'b', genre: 'auto', secteur: 'Distillerie', quartier: 'Ferme', tranche: 4, age: 190, dore: true },
				{ id: 'c', genre: 'signale', secteur: 'Mine', quartier: 'Mine', tranche: 1, age: 40, nom: nom },
				{ id: 'd', genre: 'auto', secteur: 'Smoothies', quartier: 'Place de la fontaine', tranche: 1, age: 25 },
				{ id: 'e', genre: 'entreprise', secteur: 'Station-service', quartier: 'Station essence', tranche: 2, age: 65 }
			] };
			var controle = { id: 1, role: 'controleur', phase: 'releve', autre: { nom: nom }, reste: 20 };
			var v = { genre: 'redressement', base: 52450, taux: 0.15, majRetard: 0.04, majControle: 0.15, total: 9362, paye: 9362, reste: 0,
				lignes: { a: 'rien', b: 'juste', c: 'erreur', d: 'juste', f: 'juste', g: 'ratee' }, parfait: false, erreurs: 1, contestable: true, resteContestation: 20,
				part: 3855, mult: 1.3, serie: 4 };
			if (quoi === 'avis' || quoi === 'pendant' || quoi === 'redressement' || quoi === 'conforme' || quoi === 'obstacle' || quoi === 'classe') {
				window.kvn.mode('avis');
				var c2 = { id: 1, role: 'cible', phase: 'avis', autre: { nom: 'Lucas Garnier', grade: 'Inspecteur du recouvrement' }, reste: 15, solde: 48200,
					estimation: { cache: 62050, siTout: 20787, declarer: 6453 } };
				if (quoi === 'avis') { window.kvn.recevoir('controle', c2); return; }
				if (quoi === 'pendant') { c2.phase = 'releve'; A.controle = c2; window.kvn.recevoir('releve', { nb: 8, reste: 14 }); ['b', 'd', 'f'].forEach(function (id) { window.kvn.recevoir('surlignage', { ligne: id, actif: true }); }); return; }
				A.controle = c2;
				if (quoi === 'redressement') { window.kvn.recevoir('verdict', v); return; }
				if (quoi === 'conforme') { window.kvn.recevoir('verdict', { genre: 'conforme', indemnite: 5000, cache: 6200 }); return; }
				if (quoi === 'obstacle') { window.kvn.recevoir('verdict', { genre: 'obstacle', total: 31025, paye: 18000, reste: 13025 }); return; }
				if (quoi === 'classe') { window.kvn.recevoir('verdict', { genre: 'classe', enveloppe: 25000 }); return; }
			}
			window.kvn.mode('feuille');
			window.kvn.recevoir('carriere', carriere);
			window.kvn.recevoir('dossiers', dossiers);
			window.kvn.recevoir('suivi', { id: 'a', palier: 3 });
			if (quoi === 'tournee') return;
			window.kvn.recevoir('controle', controle);
			window.kvn.recevoir('releve', { lignes: lignes, reste: 20 });
			if (quoi === 'releve' || quoi === 'verdict' || quoi === 'enveloppe') {
				setTimeout(function () {
					['b', 'c', 'd', 'f'].forEach(function (id) { var b = document.querySelector('.ligne[data-id="' + id + '"]'); if (b) b.click(); });
					if (quoi === 'verdict') setTimeout(function () { window.kvn.recevoir('verdict', v); }, 400);
					if (quoi === 'enveloppe') window.kvn.recevoir('enveloppe', { montant: 25000, reste: 10 });
				}, 2300);
			}
			if (quoi === 'pv-conforme') window.kvn.recevoir('verdict', { genre: 'conforme', indemnite: 5000, cache: 6200, seuil: 20000 });
			if (quoi === 'pv-obstacle') window.kvn.recevoir('verdict', { genre: 'obstacle', total: 31025, paye: 18000, reste: 13025, part: 3420, raison: 'fuite' });
			if (quoi === 'pv-classe') window.kvn.recevoir('verdict', { genre: 'classe', enveloppe: 25000 });
		}
	};

	document.addEventListener('DOMContentLoaded', function () {
		F.montrer('tournee');
		K.action('pret', {});
		var m = /[?#&]apercu=([a-z-]+)/.exec(location.href);
		if (m) window.kvn.apercu(m[1]);
	});
})();

</script>
</body>
</html>
]==]

