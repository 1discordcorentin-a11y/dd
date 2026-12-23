-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/cl_web_ordi_2.lua


KvnPolice = KvnPolice or {} KvnPolice.Web = KvnPolice.Web or {}
KvnPolice.Web["ordi"] = KvnPolice.Web["ordi"] or {}
KvnPolice.Web["ordi"].n = 2
KvnPolice.Web["ordi"][2] = [==[

'use strict';

 
(function () { var s = document.createElement('style'); s.textContent = '.ins-insigne_10{background-image:url(data:image/webp;base64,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)}.ins-insigne_12{background-image:url(data:image/webp;base64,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)}.ins-insigne_3{background-image:url(data:image/webp;base64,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)}.ins-insigne_6{background-image:url(data:image/webp;base64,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)}'; (document.head || document.documentElement).appendChild(s); })();

ICONES.alerte = '<path d="M12 4.3l8.7 15.2H3.3z"/><path d="M12 10.2v4.1M12 17.3v.3"/>';
ICONES.agenda = '<rect x="4" y="5.5" width="16" height="14.5" rx="2.5"/><path d="M4 10h16M8.5 3.5v4M15.5 3.5v4"/>';
ICONES.horloge = '<circle cx="12" cy="12" r="8.2"/><path d="M12 7.6V12l3 2"/>';
ICONES.etoile = '<path d="M12 4l2.4 4.9 5.4.8-3.9 3.8.9 5.4-4.8-2.6-4.8 2.6.9-5.4-3.9-3.8 5.4-.8z"/>';
ICONES.personnes = ICONES.effectifs;
ICONES.chevron = '<path d="M9.5 6l6 6-6 6"/>';
ICONES.loupe = '<circle cx="11" cy="11" r="6.3"/><path d="M15.8 15.8L20 20"/>';

var UNITES_TB = [
	{ cle: 'policier', classe: 'gendarmerie', nom: 'Gendarmerie' },
	{ cle: 'gipn', classe: 'raid', nom: 'GIGN' },
	{ cle: 'bac', classe: 'bac', nom: 'BAC' },
	{ cle: 'commissaire', classe: 'commissaire', nom: 'Commissaires' }
];
var ORDRE_METIER = { commissaire: 0, gipn: 1, policier: 2, bac: 3 };


function agentsEnService() {
	return E.enLigne.filter(function (x) { return x && x.metier; }).map(function (x) {
		var a = E.registreParSid[x.sid] || {};
		return {
			sid: String(x.sid), nom: x.nom || a.nom || 'Agent', grade: nombre(x.grade || a.grade, 1),
			metier: x.metier, branche: x.branche, civil: x.civil, lieu: x.lieu || ''
		};
	}).sort(function (a, b) {
		var o = nombre(ORDRE_METIER[a.metier], 9) - nombre(ORDRE_METIER[b.metier], 9);
		if (o) return o;
		if (a.grade !== b.grade) return b.grade - a.grade;
		return plat(a.nom) < plat(b.nom) ? -1 : 1;
	});
}

function ligneTerrain(a) {
	var role = a.metier === 'commissaire' ? nomChef() : nomGrade(a.grade) + ' · ' + nomUnite(a.metier, a.branche);
	if (a.metier === 'bac' && a.civil) role += ' · en civil';
	return '<div class="agent-ligne" data-sid="' + h(a.sid) + '">' + avatar('agent:' + a.sid, a.nom, 36) +
		'<div class="qui"><b>' + h(a.nom) + '</b><small>' + h(role) + '</small></div>' +
		(a.metier === 'commissaire' ? '' : insigne(a.grade, 30)) +
		'<span class="ou">' + h(a.lieu) + '</span></div>';
}

function ligneAlerte(ic, classe, titre, sous, droite, aller) {
	return '<div class="alerte-ligne"' + (aller ? ' data-aller="' + aller + '"' : '') + '><span class="ic ' + classe + '">' + icone(ic, 16) + '</span>' +
		'<div class="txt"><b>' + h(titre) + '</b>' + (sous ? '<small>' + h(sous) + '</small>' : '') + '</div>' + (droite || '') + '</div>';
}

Vues.tableau = {
	construire: function () {
		var v = $('#v-tableau');
		v.innerHTML =
			'<div id="tb-unites" class="unites"></div>' +
			'<div class="grille-tb">' +
				'<div class="col-tb">' +
					'<div class="verre carte terrain">' +
						'<div class="carte-tete"><span class="surtitre">Sur le terrain</span><span id="tb-terrain-n" class="petit"></span></div>' +
						'<div id="tb-terrain" class="terrain-liste defile"></div>' +
					'</div>' +
				'</div>' +
				'<div class="col-tb">' +
					'<div id="tb-ceremonie" class="verre dore carte ceremonie-tb"></div>' +
					'<div class="verre carte alertes-tb">' +
						'<div class="carte-tete"><span class="surtitre">En ville</span></div>' +
						'<div id="tb-stats" class="stat-ligne"></div>' +
						'<div class="filet-h"></div>' +
						'<div id="tb-alertes" class="tb-alertes defile"></div>' +
					'</div>' +
				'</div>' +
			'</div>';
		v.addEventListener('click', function (e) {
			var l = e.target.closest('[data-sid]');
			if (l) { ouvrirDossier(l.getAttribute('data-sid')); return; }
			var o = e.target.closest('[data-aller]');
			if (o) Cadre.ouvrir(o.getAttribute('data-aller'));
		});
	},

	entete: function () {
		var n = agentsEnService().length;
		var al = liste(E.tableau && E.tableau.alertes).filter(alerteVisible).length;
		if (!n) return { sous: 'Personne en service pour l\'instant' + (al ? ', ' + pluriel(al, 'alerte') + ' en cours' : '') };
		return { sous: pluriel(n, 'agent') + ' en service' + (al ? ', ' + pluriel(al, 'alerte') + ' en cours' : '') };
	},

	rendre: function () {
		var tb = E.tableau || {};
		var unites = tb.unites || {};

		poser($('#tb-unites'), UNITES_TB.map(function (u) {
			var n = nombre(unites[u.cle]);
			var places = nombre(E.unites[u.cle] && E.unites[u.cle].places, 0);
			var pct = places ? Math.min(100, Math.round(n / places * 100)) : 0;
			return '<div class="verre unite ' + u.classe + '"><span class="emb emb-' + u.classe + '"></span><div class="infos">' +
				'<span class="nom-unite">' + u.nom + '</span>' +
				'<div class="compte-unite"><span class="gros num">' + n + '</span><span class="sur">' + (places ? 'sur ' + places : 'en service') + '</span></div>' +
				'<div class="barre-progres"><div style="width:' + pct + '%"></div></div></div></div>';
		}).join(''));

		var terrain = agentsEnService();
		$('#tb-terrain-n').textContent = terrain.length ? pluriel(terrain.length, 'agent') : '';
		if (poser($('#tb-terrain'), terrain.length ? terrain.map(ligneTerrain).join('') :
			'<div class="vide tb-vide">Personne n\'est en service pour l\'instant. Les agents apparaissent ici dès leur prise de service, avec l\'endroit où ils sont.</div>')) {
			poserPortraits($('#tb-terrain'));
		}

		
		var c = E.ceremonie, html;
		if (c) {
			var ouverte = c.phase === 'ouverte';
			html = '<div class="carte-tete"><span class="surtitre">Cérémonie</span><span class="puce or">' + (ouverte ? 'En cours' : 'Prévue') + '</span></div>' +
				'<div class="quand"><span class="gros">' + h(heureParlee(c.debut)) + '</span><span class="t2">' + (ouverte ? 'encore ' : 'dans ') +
				'<span class="num" data-chrono="' + nombre(ouverte ? c.fin : c.debut) + '"></span></span></div>' +
				'<div class="note coupe">' + h(c.nom + (c.sous ? ' · ' + c.sous : '')) + '</div>' +
				'<div class="bas"><span class="petit coupe">Programmée par ' + h(c.par || 'le commissaire') + '</span><span class="ressort"></span>' +
				'<button class="bouton petit-b" type="button" data-aller="ceremonies">Voir</button></div>';
		} else {
			var der = liste(E.ceremonies)[0];
			var bas = der ? 'Dernière : ' + jourCourt(der.debut) + ', ' + (der.etat === 'annulee' ? 'annulée' : pluriel(der.presents, 'présent')) :
				'Grades et médailles, remis devant tout le monde.';
			html = '<div class="carte-tete"><span class="surtitre">Cérémonie</span></div>' +
				'<div class="vide">Aucune cérémonie prévue.</div>' +
				'<div class="bas"><span class="petit coupe">' + h(bas) + '</span><span class="ressort"></span>' +
				'<button class="bouton principal petit-b" type="button" data-aller="ceremonies">Programmer</button></div>';
		}
		poser($('#tb-ceremonie'), html);

		
		var ap = tb.appels || {};
		var attente = nombre(ap.attente), pris = nombre(ap.pris), arr = nombre(tb.arrestationsJour);
		poser($('#tb-stats'),
			'<div><b class="num">' + attente + '</b><span>' + accord(attente, 'appel') + ' en attente</span></div>' +
			'<div><b class="num">' + pris + '</b><span>' + accord(pris, 'appel pris', 'appels pris') + '</span></div>' +
			'<div><b class="num">' + arr + '</b><span>' + accord(arr, 'arrestation') + ' du jour</span></div>');

		var lignes = [];
		liste(tb.alertes).filter(alerteVisible).forEach(function (a) {
			var niv = nombre(a.niveau, 1);
			var droite = nombre(a.fin) > KP.maintenant() ? '<span class="quand-a num" data-chrono="' + nombre(a.fin) + '"></span>' :
				nombre(a.debut) ? '<span class="quand-a" data-depuis="' + nombre(a.debut) + '"></span>' : '';
			lignes.push(ligneAlerte('alerte', niv >= 3 ? 'rouge' : niv === 2 ? 'or' : 'bleu', a.titre || 'Alerte', a.lieu || '', droite));
		});
		if (tb.convocation) {
			lignes.push(ligneAlerte('convocations', 'or', 'Convocation en cours', tb.convocation.lieu || '',
				'<span class="quand-a num" data-chrono="' + nombre(tb.convocation.fin) + '"></span>', 'convocations'));
		} else if (tb.derniereConvocation) {
			var dc = tb.derniereConvocation;
			var abs = liste(dc.absents);
			lignes.push(ligneAlerte('convocations', 'bleu', 'Dernière convocation : ' + nombre(dc.venus) + ' sur ' + nombre(dc.total),
				abs.length ? (abs.length > 1 ? 'Absents : ' : 'Absent : ') + abs.join(', ') : 'Tout le monde était là.',
				'<span class="quand-a" data-depuis="' + nombre(dc.t) + '"></span>', 'convocations'));
		}
		if (tb.note && tb.note.texte) {
			lignes.push(ligneAlerte('note', 'or', 'Note de service', tb.note.texte,
				nombre(tb.note.t) ? '<span class="quand-a" data-depuis="' + nombre(tb.note.t) + '"></span>' : '', 'note'));
		}
		if (tb.agenda) lignes.push(ligneAlerte('agenda', 'bleu', 'Agenda de la gendarmerie', tb.agenda, ''));
		poser($('#tb-alertes'), lignes.length ? lignes.join('') : '<div class="vide">Rien à signaler pour l\'instant.</div>');
	}
};


function alerteVisible(a) { return a && a.genre !== 'convocation' && a.genre !== 'note' && a.genre !== 'ceremonie'; }

</script>
<script>



'use strict';

var LIGNE_EF = 58;              
var FILTRES_EF = [
	['tous', 'Tous'], ['service', 'En service'], ['enligne', 'En ligne'], ['horsligne', 'Hors ligne'],
	['raid', 'Liste GIGN'], ['psig', 'Liste PSIG'], ['sanctions', 'Sanctionnés'], ['radies', 'Blacklistés']
];
var RANG_ETAT = { service: 0, enligne: 1, suspendu: 2, renvoye: 2, horsligne: 3, radie: 4 };
var EF = { filtre: 'tous', tri: 'statut', sens: 1, q: '', liste: [], comptes: {}, raf: 0 };

function filtreEf(a, f, m) {
	var en = E.enLigneParSid[a.sid];
	if (f === 'service') return !!(en && en.metier);
	if (f === 'enligne') return !!en;
	if (f === 'horsligne') return !en;
	if (f === 'raid') return !!nombre(a.raid);
	if (f === 'psig') return !!nombre(a.psig);
	if (f === 'sanctions') return !nombre(a.radie) && (nombre(a.avert) > 0 || nombre(a.susp) > m || nombre(a.renv) > m);
	if (f === 'radies') return !!nombre(a.radie);
	return true;
}


function comparerEf(tri, sens) {
	return function (x, y) {
		var a = x.a, b = y.a, d = 0;
		if (tri === 'nom') d = x.cle < y.cle ? -1 : x.cle > y.cle ? 1 : 0;
		else if (tri === 'grade') d = (nombre(b.comm) - nombre(a.comm)) || (nombre(b.grade) - nombre(a.grade)) || (nombre(b.sec) - nombre(a.sec));
		else if (tri === 'heures') d = nombre(b.sec) - nombre(a.sec);
		else d = (x.rang - y.rang) || (nombre(b.grade) - nombre(a.grade)) || (nombre(b.sec) - nombre(a.sec));
		if (!d) d = x.cle < y.cle ? -1 : x.cle > y.cle ? 1 : 0;
		return d * sens;
	};
}

function calculerEf() {
	var m = KP.maintenant();
	var q = plat(EF.q).trim();
	var comptes = {};
	FILTRES_EF.forEach(function (f) { comptes[f[0]] = 0; });
	var l = [];
	E.registre.forEach(function (a) {
		var cle = plat(a.nom);
		if (q && cle.indexOf(q) < 0 && String(a.sid).indexOf(q) !== 0) return;
		FILTRES_EF.forEach(function (f) { if (filtreEf(a, f[0], m)) comptes[f[0]]++; });
		if (!filtreEf(a, EF.filtre, m)) return;
		var et = etatAgent(a);
		l.push({ a: a, et: et, cle: cle, rang: nombre(RANG_ETAT[et.cle], 3) });
	});
	l.sort(comparerEf(EF.tri, EF.sens));
	EF.liste = l;
	EF.comptes = comptes;
}

function ligneEf(x, i) {
	var a = x.a, en = E.enLigneParSid[a.sid];
	var sous = '';
	if (en && en.metier) sous = (en.metier === 'commissaire' ? nomChef() : nomUnite(en.metier, en.branche)) + (en.lieu ? ' · ' + en.lieu : '');
	else if (nombre(a.raid)) sous = 'Liste du GIGN';
	else if (nombre(a.psig)) sous = 'Liste du PSIG';
	var grade = nombre(a.comm) ? '<span class="emb emb-commissaire ef-emb"></span><span>' + h(nomChef()) + '</span>' :
		insigne(a.grade, 34) + '<span>' + h(nomGrade(a.grade)) + '</span>';
	return '<div class="ef-ligne' + (a.sid === E.choisi ? ' choisi' : '') + (nombre(a.radie) ? ' radie-l' : '') + '" data-sid="' + h(a.sid) +
		'" style="top:' + (i * LIGNE_EF) + 'px">' +
		'<div class="ef-agent">' + avatar('agent:' + a.sid, a.nom, 38) + '<div class="qui"><b>' + h(a.nom) + '</b>' + (sous ? '<small>' + h(sous) + '</small>' : '') + '</div></div>' +
		'<div class="ef-grade">' + grade + '</div>' +
		'<div class="ef-heures num">' + heures(a.sec) + '</div>' +
		'<div class="ef-statut">' + puceEtat(x.et) + '</div>' +
		'<div class="ef-avert">' + (nombre(a.avert) ? pointsAvert(a.avert) : '') + '</div>' +
		'<div class="ef-chevron">' + icone('chevron', 16) + '</div></div>';
}


function dessinerEf() {
	var vue = $('#ef-vue'), dedans = $('#ef-interieur');
	if (!vue || !dedans) return;
	var l = EF.liste;
	var haut = vue.clientHeight || 600;
	var d = Math.max(0, Math.floor(vue.scrollTop / LIGNE_EF) - 4);
	var f = Math.min(l.length, Math.ceil((vue.scrollTop + haut) / LIGNE_EF) + 4);
	dedans.style.height = (l.length * LIGNE_EF) + 'px';
	var html = '';
	for (var i = d; i < f; i++) html += ligneEf(l[i], i);
	if (poser(dedans, html)) poserPortraits(dedans);

	var msg = '';
	if (!E.registreRecu) msg = '<div class="chargement"><i></i>Chargement du registre…</div>';
	else if (!l.length && EF.q.trim()) msg = 'Personne ne répond à « ' + h(EF.q.trim()) + ' ».';
	else if (!l.length && EF.filtre !== 'tous') msg = 'Personne dans ce filtre pour l\'instant.';
	else if (!l.length) msg = 'Le registre est vide : les agents y entrent à leur première prise de service ou au test réussi.';
	var m = $('#ef-message');
	poser(m, msg);
	m.classList.toggle('cache', !msg);
}

Vues.effectifs = {
	construire: function () {
		var v = $('#v-effectifs');
		v.innerHTML =
			'<div class="ef-barre">' +
				'<label class="recherche">' + icone('loupe', 18) + '<input id="ef-q" class="champ" type="text" maxlength="40" spellcheck="false" placeholder="Nom ou SteamID"></label>' +
				'<div id="ef-filtres" class="ef-filtres"></div>' +
				'<button id="ef-actualiser" class="bouton petit-b" type="button">Actualiser</button>' +
			'</div>' +
			'<div class="verre ef-table">' +
				'<div class="ef-entetes">' +
					'<span data-tri="nom">Agent</span><span data-tri="grade">Grade</span><span class="d" data-tri="heures">Service</span>' +
					'<span data-tri="statut">Statut</span><span>Avert.</span><span></span>' +
				'</div>' +
				'<div id="ef-vue" class="ef-vue"><div id="ef-interieur" class="ef-interieur"></div><div id="ef-message" class="ef-vide cache"></div></div>' +
			'</div>';

		$('#ef-q').addEventListener('input', function () { EF.q = this.value; $('#ef-vue').scrollTop = 0; Vues.effectifs.rendre(); });
		$('#ef-q').addEventListener('keydown', function (e) {
			
			if (e.keyCode === 13 && EF.liste.length === 1) ouvrirDossier(EF.liste[0].a.sid);
		});
		$('#ef-filtres').addEventListener('click', function (e) {
			var b = e.target.closest('[data-filtre]');
			if (!b) return;
			EF.filtre = b.getAttribute('data-filtre');
			$('#ef-vue').scrollTop = 0;
			KP.son('clic');
			Vues.effectifs.rendre();
		});
		$('.ef-entetes', v).addEventListener('click', function (e) {
			var b = e.target.closest('[data-tri]');
			if (!b) return;
			var t = b.getAttribute('data-tri');
			if (EF.tri === t) EF.sens = -EF.sens; else { EF.tri = t; EF.sens = 1; }
			KP.son('clic');
			Vues.effectifs.rendre();
		});
		
		$('#ef-actualiser').addEventListener('click', function () {
			KP.son('clic');
			envoyer('registre', {});
		});
		$('#ef-vue').addEventListener('scroll', function () {
			if (EF.raf) return;
			EF.raf = requestAnimationFrame(function () { EF.raf = 0; dessinerEf(); });
		});
		$('#ef-vue').addEventListener('click', function (e) {
			var l = e.target.closest('.ef-ligne');
			if (l) ouvrirDossier(l.getAttribute('data-sid'));
		});
	},

	ouverte: function () { setTimeout(function () { var q = $('#ef-q'); if (q) q.focus(); }, 30); },

	entete: function () {
		if (!E.registreRecu) return { sous: 'Chargement du registre' };
		var service = E.enLigne.filter(function (x) { return x && x.metier; }).length;
		return { sous: pluriel(E.registreTotal || E.registre.length, 'agent') + ' au registre' + (service ? ' · ' + service + ' en service' : '') };
	},

	registreChange: function () {   },
	redimension: function () { dessinerEf(); },

	rendre: function () {
		calculerEf();
		poser($('#ef-filtres'), FILTRES_EF.map(function (f) {
			var n = EF.comptes[f[0]] || 0;
			return '<button class="pastille' + (EF.filtre === f[0] ? ' actif' : '') + '" type="button" data-filtre="' + f[0] + '">' + f[1] +
				'<span class="n">' + n + '</span></button>';
		}).join(''));
		$$('.ef-entetes [data-tri]').forEach(function (s) {
			var actif = s.getAttribute('data-tri') === EF.tri;
			s.classList.toggle('actif', actif);
			s.classList.toggle('inverse', actif && EF.sens < 0);
		});
		dessinerEf();
	}
};

</script>
<script>






'use strict';

var DO = { sid: null, arme: false, minuterie: null, offrir: 3600, blacklist: 900, erreurs: {}, motifPour: null };

var ACTIONS_DO = {
	promouvoir: { nom: 'promouvoir', motif: false },
	retrograder: { nom: 'retrograder', motif: true },
	offrir: { nom: 'offrir', motif: false, sansMotif: true },
	avertir: { nom: 'avertir', motif: true },
	renvoyer: { nom: 'renvoyer', motif: true },
	radier: { nom: 'radier', motif: true },
	lever: { nom: 'lever_blacklist', motif: true },
	raid_ajouter: { nom: 'raid', motif: false, oui: true },
	raid_retirer: { nom: 'raid', motif: true, oui: false },
	psig_ajouter: { nom: 'psig', motif: false, oui: true },
	psig_retirer: { nom: 'psig', motif: true, oui: false }
};
var COULEUR_HISTO = {
	promotion: 'or', temps: 'or', medaille: 'or', ceremonie: 'or', commissaire: 'or', raid: 'raid', psig: 'or', test: 'vert',
	reintegration: 'vert', avertissement: 'ambre', renvoi: 'ambre', suspension: 'ambre', retrogradation: 'ambre', radiation: 'rouge'
};
var AIDE_MOTIF = 'Obligatoire pour rétrograder, sanctionner ou retirer d\'une liste.';

function dossierCourant() { return E.choisi ? E.dossiers[E.choisi] || null : null; }

function boutonDo(act, style, texte, inactif, titre) {
	var occupe = Attente.a(Attente.cle(ACTIONS_DO[act].nom, E.choisi));
	return '<button class="bouton' + (style ? ' ' + style : '') + (occupe ? ' occupe' : '') + '" type="button" data-act="' + act + '"' +
		(inactif || occupe ? ' disabled' : '') + (titre ? ' title="' + h(titre) + '"' : '') + '><span>' + h(texte) + '</span></button>';
}

function majMotif(erreur) {
	var t = $('#do-motif');
	var max = nombre(E.config.motifMax, 120);
	if (String(t.getAttribute('maxlength')) !== String(max)) t.setAttribute('maxlength', max);
	$('#do-motif-n').textContent = longueur(t.value) + '/' + max;
	t.classList.toggle('erreur', !!erreur);
	$('#do-motif-aide').innerHTML = erreur ? '<span class="err">' + h(erreur) + '</span>' : AIDE_MOTIF;
}

function desarmer() {
	DO.arme = false;
	clearTimeout(DO.minuterie);
}


function armerRadiation() {
	DO.arme = true;
	clearTimeout(DO.minuterie);
	DO.minuterie = setTimeout(function () { DO.arme = false; rendreTout(); }, 5000);
	KP.son('clic');
	rendreTout();
}

function agirDo(act) {
	var d = dossierCourant();
	var conf = ACTIONS_DO[act];
	if (!d || !conf || Attente.a(Attente.cle(conf.nom, d.sid))) return;
	var motif = $('#do-motif').value.trim();
	var min = nombre(E.config.motifMin, 3);
	if (conf.motif && longueur(motif) < min) {
		majMotif(motif ? 'Motif trop court : ' + min + ' lettres au moins.' : 'Écris le motif : il reste dans son dossier.');
		$('#do-motif').focus();
		KP.son('erreur');
		return;
	}
	if (act === 'radier' && !DO.arme) { armerRadiation(); return; }
	var t = { cible: d.sid };
	if (motif && !conf.sansMotif) t.motif = motif;
	if (act === 'offrir') t.secondes = DO.offrir;
	if (conf.oui !== undefined) t.oui = conf.oui;
	if (act === 'radier') { t.confirme = true; t.duree = DO.blacklist; desarmer(); }
	DO.motifPour = t.motif ? { nom: conf.nom, sid: d.sid } : null;
	envoyer(conf.nom, t);
	rendreTout();
}

function sectionCarriere(d, m) {
	var g = nombre(d.grade, 1), maxG = E.grades.length || 10;
	var reste = nombre(d.dernierePromo) ? nombre(d.dernierePromo) + nombre(E.config.promotionDelai, 86400) - m : 0;
	 
	var ceremonie = E.ceremonie && E.ceremonie.phase === 'ouverte';
	var promoBloque = g >= maxG ? 'Plus haut grade atteint.' : reste > 0 ? 'Une promotion par semaine : la prochaine dans ' + duree(reste, true) + '.' :
		!ceremonie ? 'Les promotions se donnent pendant une cérémonie.' :
		(d.prochain && d.prochain.ceremonie && nombre(d.prochain.reste) > 0) ? 'Encore ' + duree(d.prochain.reste) + ' de service avant ' + d.prochain.nom + '.' : '';
	var retroBloque = g <= 1 ? 'Premier grade : rien en dessous.' : '';
	var aide = promoBloque || ('Au-dessus : ' + nomGrade(g + 1) + (g > 1 ? ' · en dessous : ' + nomGrade(g - 1) : ' · premier grade, rien en dessous') + '.');
	 
	var chef = !!E.moi.chef;
	if (!chef) aide = retroBloque || ('Promotions et temps de service : ' + nomChef() + '.');
	return '<div class="surtitre">Carrière</div><div class="do-boutons">' +
		(chef ? boutonDo('promouvoir', 'principal', 'Promouvoir', !!promoBloque, promoBloque) : '') +
		boutonDo('retrograder', '', 'Rétrograder', !!retroBloque, retroBloque) +
		'</div><div class="do-aide">' + h(aide) + '</div>';
}

function sectionTemps(d) {
	if (!E.moi.chef) return '';
	var max = nombre(E.config.offertMax, 7200);
	var restant = Math.max(0, max - nombre(d.offert));
	var choix = liste(E.config.offrir).map(Number).filter(function (s) { return s > 0; });
	if (DO.offrir > restant) {
		var possibles = choix.filter(function (s) { return s <= restant; });
		if (possibles.length) DO.offrir = possibles[possibles.length - 1];
	}
	var aide = restant >= max ? 'Jusqu\'à ' + duree(max) + ' par agent sur 24 h.' :
		restant > 0 ? 'Encore ' + duree(restant) + ' à offrir sur 24 h.' : 'Plafond atteint : ' + duree(max) + ' offertes sur les dernières 24 h.';
	return '<div class="surtitre">Offrir du temps de service</div><div class="do-offrir"><div class="segments">' +
		choix.map(function (s) {
			return '<button type="button" data-offrir="' + s + '" class="' + (s === DO.offrir && s <= restant ? 'actif' : '') + '"' +
				(s > restant ? ' disabled' : '') + '>+' + duree(s) + '</button>';
		}).join('') + '</div>' +
		boutonDo('offrir', '', 'Offrir', restant <= 0 || DO.offrir > restant) +
		'</div><div class="do-aide">' + h(aide) + '</div>';
}

function sectionSanctions(d) {
	var n = nombre(d.avertissements), maxA = nombre(E.config.avertissementsSuspension, 3);
	var hS = nombre(E.config.suspensionHeures, 24), mR = nombre(E.config.renvoiMinutes, 30);
	var aide = h(n >= maxA - 1 ? 'Au prochain avertissement : suspendu ' + hS + ' h.' : 'Renvoi : ' + mR + ' min sans service. Au ' + maxA + 'e avertissement : ' + hS + ' h.');
	return '<div class="surtitre">Sanctions</div><div class="do-boutons">' +
		boutonDo('avertir', 'attention', 'Avertir') +
		boutonDo('renvoyer', 'attention', 'Renvoyer') +
		'</div><div class="do-aide">' + aide + '</div>' + sectionBlacklist(d);
}




function sectionBlacklist(d) {
	var choix = liste(E.config.blacklist).map(Number).filter(function (s) { return s > 0; });
	if (choix.indexOf(DO.blacklist) < 0) DO.blacklist = choix[0] || 900;
	var perte = nombre(E.config.blacklistPerte, 86400);
	var aide = DO.arme ? '<span class="err">' + h(d.nom + ' ne pourra plus être gendarme pendant ' + dureeLongue(DO.blacklist) +
			(DO.blacklist >= perte ? ' et repassera le test d\'entrée. Sans raison valable, c\'est toi qui seras sanctionné' : '') +
			'. Clique encore pour confirmer.') + '</span>' :
		'<span class="err">En cas extrême seulement, ' + Math.round(nombre(E.config.blacklistMax, 864000) / 86400) + NBSP + 'jours au plus. ' +
		'Il y a eu trop d\'abus : un commissaire qui blackliste trop longtemps sans raison valable sera sanctionné par le staff.</span> ' +
		'Préfère d\'abord le renvoi du service, ou une blacklist courte de 15 ou 30 min.';
	return '<div class="surtitre">Blacklist de la gendarmerie</div><div class="do-blacklist"><div class="segments">' +
		choix.map(function (s) {
			return '<button type="button" data-blacklist="' + s + '" class="' + (s === DO.blacklist ? 'actif' : '') + '">' + dureeLongue(s) + '</button>';
		}).join('') + '</div></div><div class="do-boutons">' +
		boutonDo('radier', 'danger' + (DO.arme ? ' arme' : ''), DO.arme ? 'Confirmer' : 'Blacklister ' + dureeLongue(DO.blacklist)) +
		'</div><div class="do-aide avis">' + aide + '</div>';
}



function sectionLever(d, m) {
	var reste = nombre(d.radieJusqua) > m ? 'Encore ' + dureeLongue(nombre(d.radieJusqua) - m, true) + '. ' : '';
	return '<div class="surtitre">Blacklist de la gendarmerie</div><div class="do-boutons">' +
		boutonDo('lever', 'principal', 'Lever la blacklist') +
		'</div><div class="do-aide">' + h(reste + 'Il reprend son service tout de suite.') + '</div>';
}

function sectionRaid(d) {
	var g = nombre(d.grade, 1), gr = nombre(E.config.gradeRaid, 4);
	var sous;
	if (d.raid) sous = ['Depuis ' + (nombre(d.raidQuand) ? jourCourt(d.raidQuand) : 'un moment'), d.raidPar].filter(Boolean).join(' · ');
	else sous = g < gr ? 'Entrée au GIGN dès ' + nomGrade(gr) + '.' : 'Peut entrer au GIGN dès son inscription.';
	return '<div class="do-raid"><span class="emb emb-raid do-raid-emb"></span>' +
		'<div class="pile"><b>' + (d.raid ? 'GIGN · sur la liste' : 'GIGN · pas sur la liste') + '</b><span class="petit coupe">' + h(sous) + '</span></div>' +
		(d.raid ? boutonDo('raid_retirer', 'attention petit-b', 'Retirer') : boutonDo('raid_ajouter', 'petit-b', 'Ajouter')) + '</div>';
}


function sectionPsig(d) {
	var g = nombre(d.grade, 1), gp = nombre(E.config.gradePsig, 3);
	var sous;
	if (d.psig) sous = ['Depuis ' + (nombre(d.psigQuand) ? jourCourt(d.psigQuand) : 'un moment'), d.psigPar].filter(Boolean).join(' · ');
	else sous = g < gp ? 'Entrée au PSIG dès ' + nomGrade(gp) + '.' : 'Peut entrer au PSIG dès son inscription.';
	return '<div class="do-raid"><span class="emb emb-gendarmerie do-raid-emb"></span>' +
		'<div class="pile"><b>' + (d.psig ? 'PSIG · sur la liste' : 'PSIG · pas sur la liste') + '</b><span class="petit coupe">' + h(sous) + '</span></div>' +
		(d.psig ? boutonDo('psig_retirer', 'attention petit-b', 'Retirer') : boutonDo('psig_ajouter', 'petit-b', 'Ajouter')) + '</div>';
}

function carteIdentite(d) {
	var et = etatDossier(d);
	var g = nombre(d.grade, 1);
	var puces = puceEtat(et) + (d.raid ? '<span class="puce raid">GIGN</span>' : '') + (d.psig ? '<span class="puce">PSIG</span>' : '') + (d.commissaire ? '<span class="puce or">' + h(nomChef()) + '</span>' : '');
	var html = '<div class="do-tete">' + avatar('agent:' + d.sid, d.nom, 64) + '<div class="pile"><span class="do-nom">' + h(d.nom) + '</span>' +
		'<div class="do-puces">' + puces + '</div></div></div>';
	if (d.commissaire) {
		html += '<div class="do-grade"><span class="emb emb-commissaire do-grade-emb"></span><div class="pile"><b>' + h(nomChef()) + '</b>' +
			'<span class="petit">Liste du staff, sans grade · ' + heures(d.secondes) + ' de service</span></div></div>';
	} else {
		var seuil = nombre(E.grades[g - 1] && E.grades[g - 1].seuil);
		var pr = d.prochain, pct = 100, prog = 'Le plus haut grade de la gendarmerie.';
		if (pr && pr.nomination) {
			prog = pr.nom + ' : sur nomination, avec Promouvoir.';
		} else if (pr) {
			 
			if (pr.depart != null) seuil = nombre(pr.depart);
			var ecart = nombre(pr.seuil) - seuil;
			pct = ecart > 0 ? Math.max(0, Math.min(100, Math.round((nombre(d.secondes) - seuil) / ecart * 100))) : 0;
			prog = pr.ceremonie ? (nombre(pr.reste) > 0 ? 'Encore ' + duree(pr.reste) + ' avant de pouvoir passer ' + pr.nom + ' en cérémonie.' : pr.nom + ' : promotion à remettre en cérémonie.') :
				nombre(pr.reste) > 0 ? 'Encore ' + duree(pr.reste) + ' avant ' + pr.nom + '.' : pr.nom + ' à sa prochaine minute de service.';
		}
		html += '<div class="do-grade">' + insigne(g, 64) + '<div class="pile"><b>' + h(d.gradeNom || nomGrade(g)) + '</b>' +
			'<span class="petit">' + h((d.gradeCourt || courtGrade(g)) + ' · grade ' + g + ' sur ' + (E.grades.length || 10) + ' · ' + heures(d.secondes) + ' de service') + '</span></div></div>' +
			'<div class="do-progres"><div class="barre-progres"><div style="width:' + pct + '%"></div></div><span class="note">' + h(prog) + '</span></div>';
	}
	var s = d.stats || {};
	var tuiles = [
		[s.arrestations, 'arrestation', 'arrestations'], [s.appels, 'appel au 17', 'appels au 17'],
		[s.braquages, 'braquage', 'braquages'], [s.amendes, 'amende', 'amendes'],
		[s.ceremonies, 'cérémonie', 'cérémonies'], [liste(d.medailles).length, 'médaille', 'médailles']
	];
	html += '<div class="do-stats">' + tuiles.map(function (t) {
		var n = nombre(t[0]);
		return '<div><b class="num">' + milliers(n) + '</b><span>' + accord(n, t[1], t[2]) + '</span></div>';
	}).join('') + '</div>';
	return html;
}

function carteInfos(d, m) {
	var en = E.enLigneParSid[d.sid];
	var maintenant;
	if (d.enService) maintenant = (d.metier === 'commissaire' ? nomChef() : nomUnite(d.metier, d.branche)) + (en && en.lieu ? ' · ' + en.lieu : '');
	else if (d.enLigne) maintenant = 'En ligne, pas en service';
	else maintenant = nombre(d.vu) ? 'Vu ' + depuis(d.vu) : 'Pas encore vu';
	var maxA = nombre(E.config.avertissementsSuspension, 3), maxO = nombre(E.config.offertMax, 7200);
	var l = [['Maintenant', h(maintenant)]];
	if (d.enService && d.metier === 'bac' && d.civil) l.push(['Nom en civil', h(d.civil)]);
	l.push(['Avertissements', pointsAvert(d.avertissements) + '<span class="num">' + nombre(d.avertissements) + ' sur ' + maxA + '</span>']);
	if (nombre(d.suspendu) > m) l.push(['Suspendu jusqu\'à', h(quandFutur(d.suspendu))]);
	if (nombre(d.renvoye) > m) l.push(['Renvoyé jusqu\'à', h(quandFutur(d.renvoye))]);
	l.push(['Temps offert sur 24 h', h(nombre(d.offert) ? duree(d.offert) + ' sur ' + duree(maxO) : 'rien pour l\'instant')]);
	l.push(['Dernière promotion', h(nombre(d.dernierePromo) ? quandCourt(d.dernierePromo) : 'aucune')]);
	l.push(['Test d\'entrée', d.test ? 'réussi' : 'pas encore']);
	l.push(['SteamID', '<span class="num">' + h(d.sid) + '</span>']);
	return '<div class="carte-tete"><span class="surtitre">Fiche</span></div><div class="do-infos-liste">' + l.map(function (x) {
		return '<div class="info-ligne"><span>' + x[0] + '</span><span>' + x[1] + '</span></div>';
	}).join('') + '</div>';
}

function carteMedailles(d) {
	var meds = liste(d.medailles);
	return '<div class="carte-tete"><span class="surtitre">Médailles</span><span class="petit">' + (meds.length || '') + '</span></div>' +
		(meds.length ? '<div class="do-medailles-liste defile">' + meds.map(function (x) {
			return '<div class="do-med"><span class="medaille ' + classeMedaille(x.id) + '"></span><div class="pile"><b>' + h(x.nom || x.id) + '</b>' +
				'<small>' + (nombre(x.t) ? h(jourCourt(x.t)) : '') + '</small></div></div>';
		}).join('') + '</div>' : '<div class="vide">Aucune médaille pour l\'instant.</div>');
}

function lignesHistorique(d) {
	var hist = liste(d.historique);
	if (!hist.length) return '<div class="vide">Rien dans ce dossier pour l\'instant.</div>';
	return hist.map(function (x) {
		return '<div class="histo-ligne"><span class="point ' + (COULEUR_HISTO[x.genre] || 'neutre') + '"></span><div class="pile">' +
			'<span class="txt">' + h(x.texte) + '</span>' + (x.motif ? '<span class="motif">« ' + h(x.motif) + ' »</span>' : '') +
			'<span class="q">' + h((x.auteur ? x.auteur + ' · ' : '') + quandCourt(x.t)) + '</span></div></div>';
	}).join('');
}

Vues.dossier = {
	construire: function () {
		var v = $('#v-dossier');
		v.innerHTML =
			'<div id="do-vide" class="do-vide"></div>' +
			'<div class="do-col do-gauche">' +
				'<div id="do-identite" class="verre carte do-identite"></div>' +
				'<div id="do-infos" class="verre carte do-infos"></div>' +
			'</div>' +
			'<div class="do-col do-milieu"><div class="verre carte do-actions defile">' +
				'<div id="do-bloque" class="do-bloque cache"></div>' +
				'<div id="do-formulaire" class="do-formulaire">' +
					'<div class="do-section">' +
						'<div class="carte-tete"><span class="surtitre">Motif</span><span id="do-motif-n" class="petit num"></span></div>' +
						'<div class="motif-zone"><textarea id="do-motif" class="champ" rows="2" maxlength="120" spellcheck="false" ' +
						'placeholder="Pourquoi ? Il reste écrit dans son dossier."></textarea>' +
						'<div class="motif-pied"><span id="do-motif-aide">' + AIDE_MOTIF + '</span></div></div>' +
					'</div>' +
					'<div id="do-carriere" class="do-section"></div>' +
					'<div id="do-raid" class="do-section"></div>' +
					'<div id="do-temps" class="do-section"></div>' +
					'<div id="do-sanctions" class="do-section"></div>' +
				'</div>' +
			'</div></div>' +
			'<div class="do-col do-droite">' +
				'<div id="do-medailles" class="verre carte do-medailles"></div>' +
				'<div class="verre carte do-historique"><div class="carte-tete"><span class="surtitre">Historique</span></div>' +
				'<div id="do-histo" class="histo defile"></div></div>' +
			'</div>';
		majMotif();
		$('#do-motif').addEventListener('input', function () { majMotif(); });
		v.addEventListener('click', function (e) {
			var b = e.target.closest('[data-act]');
			if (b) { if (!b.disabled) agirDo(b.getAttribute('data-act')); return; }
			var bl = e.target.closest('[data-blacklist]');
			if (bl) {
				DO.blacklist = nombre(bl.getAttribute('data-blacklist'), 900);
				desarmer();
				KP.son('clic');
				Vues.dossier.rendre();
				return;
			}
			var o = e.target.closest('[data-offrir]');
			if (o) {
				if (!o.disabled) { DO.offrir = nombre(o.getAttribute('data-offrir'), 3600); KP.son('clic'); Vues.dossier.rendre(); }
				return;
			}
			var a = e.target.closest('[data-aller]');
			if (a) Cadre.ouvrir(a.getAttribute('data-aller'));
		});
	},

	entete: function () {
		var d = dossierCourant();
		var a = E.choisi && E.registreParSid[E.choisi];
		var fil = '<button type="button" data-onglet="effectifs">Effectifs</button><span>/</span><span>Dossier</span>';
		if (!d) return { titre: a ? a.nom : 'Dossier', sous: DO.erreurs[E.choisi] ? 'Dossier indisponible' : 'Ouverture du dossier', fil: fil };
		var role = d.commissaire ? nomChef() : (d.gradeNom || nomGrade(d.grade));
		return { titre: d.nom, sous: role + ' · ' + heures(d.secondes) + ' de service', fil: fil };
	},

	seconde: function () { Vues.dossier.rendre(); },

	retour: function (nom, ok, r) {
		if (nom === 'dossier' && !ok && r.cible) DO.erreurs[r.cible] = r.message || 'Ce dossier ne s\'ouvre pas.';
		if (nom === 'dossier' && ok && r.cible) delete DO.erreurs[r.cible];
		
		if (ok && DO.motifPour && DO.motifPour.nom === nom && DO.motifPour.sid === r.cible) {
			DO.motifPour = null;
			if (r.cible === E.choisi) { $('#do-motif').value = ''; majMotif(); }
		}
	},

	rendre: function () {
		var v = $('#v-dossier');
		if (E.choisi !== DO.sid) {
			DO.sid = E.choisi;
			desarmer();
			$('#do-motif').value = '';
			majMotif();
			$('#do-histo').scrollTop = 0;
		}
		var d = dossierCourant();
		v.classList.toggle('attente', !d);
		if (!d) {
			var err = E.choisi && DO.erreurs[E.choisi];
			poser($('#do-vide'), err ? '<div>' + h(err) + '</div><button class="bouton petit-b" type="button" data-aller="effectifs">Retour aux effectifs</button>' :
				'<div class="chargement"><i></i>Ouverture du dossier…</div>');
			return;
		}
		var m = KP.maintenant();
		if (poser($('#do-identite'), carteIdentite(d))) poserPortraits($('#do-identite'));
		poser($('#do-infos'), carteInfos(d, m));

		var bloque = '';
		if (d.sid === E.moi.id) bloque = 'C\'est ton dossier. Ta carrière et tes sanctions, c\'est le staff.';
		else if (d.commissaire || d.metier === 'commissaire') bloque = nomChef() + ' : sa carrière et ses sanctions, c\'est le staff.';
		$('#do-bloque').textContent = bloque;
		$('#do-bloque').classList.toggle('cache', !bloque);
		$('#do-formulaire').classList.toggle('cache', !!bloque);
		if (bloque) desarmer();
		else if (d.radie) {
			
			desarmer();
			poser($('#do-carriere'), '');
			poser($('#do-temps'), '');
			poser($('#do-sanctions'), sectionLever(d, m));
			poser($('#do-raid'), '');
		} else {
			poser($('#do-carriere'), sectionCarriere(d, m));
			poser($('#do-temps'), sectionTemps(d));
			poser($('#do-sanctions'), sectionSanctions(d));
			poser($('#do-raid'), '<div class="surtitre">Listes</div>' + sectionRaid(d) + sectionPsig(d));
		}
		poser($('#do-medailles'), carteMedailles(d));
		poser($('#do-histo'), lignesHistorique(d));
	}
};

</script>
<script>



'use strict';

var CV = { qui: 'tous', lieu: null, delai: null };
var QUI_CV = [['tous', 'Toute la gendarmerie'], ['gipn', 'Le GIGN'], ['bac', 'La BAC']];

function enServiceDans(metier) {
	return E.enLigne.filter(function (x) {
		return x && x.metier && x.sid !== E.moi.id && (metier === 'tous' || x.metier === metier);
	}).length;
}

function lieuChoisi(id) {
	if (id === 'ici') return { id: 'ici', nom: 'Bureau du commissaire', sous: 'là où tu es' };
	return E.lieux.filter(function (l) { return l.id === id; })[0] || null;
}


function pastillesLieux(choisi, attribut) {
	return E.lieux.map(function (l) {
		return '<button class="pastille' + (choisi === l.id ? ' actif' : '') + '" type="button" ' + attribut + '="' + h(l.id) + '" title="' + h(l.sous || '') + '">' + h(l.nom) + '</button>';
	}).join('') + '<button class="pastille' + (choisi === 'ici' ? ' actif' : '') + '" type="button" ' + attribut + '="ici">Là où je suis</button>';
}

function texteDelai(s) { return duree(s); }

Vues.convocations = {
	construire: function () {
		var v = $('#v-convocations');
		v.innerHTML =
			'<div class="verre carte form-col">' +
				'<div class="surtitre">Qui</div>' +
				'<div id="cv-qui" class="segments cv-qui"></div>' +
				'<div class="surtitre m">Où</div>' +
				'<div id="cv-lieux" class="pastilles"></div>' +
				'<div class="surtitre m">Dans combien de temps</div>' +
				'<div id="cv-delais" class="pastilles"></div>' +
				'<div class="carte-tete m"><span class="surtitre">Message</span><span id="cv-n" class="petit num"></span></div>' +
				'<div class="motif-zone"><textarea id="cv-texte" class="champ" rows="3" maxlength="120" spellcheck="false" ' +
				'placeholder="Facultatif. Par exemple : briefing avant la patrouille de nuit."></textarea>' +
				'<div class="motif-pied"><span id="cv-aide-texte"></span></div></div>' +
				'<div class="filet-h ce-filet"></div>' +
				'<div class="regles">' +
					'<div class="regle"><span class="ic">' + icone('convocations', 18) + '</span><div class="pile"><b>L\'alerte et le point GPS</b>' +
					'<span>Chaque agent convoqué les reçoit tout de suite, avec le compte à rebours.</span></div></div>' +
					'<div class="regle"><span class="ic">' + icone('horloge', 18) + '</span><div class="pile"><b>L\'appel à l\'heure dite</b>' +
					'<span>Le serveur note qui est sur place, à moins de 15 m du lieu.</span></div></div>' +
					'<div class="regle"><span class="ic">' + icone('journal', 18) + '</span><div class="pile"><b>Présents et absents</b>' +
					'<span>Ils s\'affichent à droite et restent dans le journal.</span></div></div>' +
				'</div>' +
				'<div class="form-bas"><span id="cv-aide" class="note coupe"></span><span class="ressort"></span>' +
				'<button id="cv-envoyer" class="bouton principal" type="button">Convoquer</button></div>' +
			'</div>' +
			'<div class="cote">' +
				'<div class="verre carte cote-carte"><div class="surtitre">Ce qu\'ils verront</div><div id="cv-apercu" class="apercu-carte"></div></div>' +
				'<div id="cv-derniere" class="verre carte cote-carte cote-bas"></div>' +
			'</div>';
		v.addEventListener('click', function (e) {
			var q = e.target.closest('[data-qui]');
			if (q && !q.disabled) { CV.qui = q.getAttribute('data-qui'); KP.son('clic'); Vues.convocations.rendre(); return; }
			var l = e.target.closest('[data-cv-lieu]');
			if (l) { CV.lieu = l.getAttribute('data-cv-lieu'); KP.son('clic'); Vues.convocations.rendre(); return; }
			var d = e.target.closest('[data-cv-delai]');
			if (d) { CV.delai = nombre(d.getAttribute('data-cv-delai')); KP.son('clic'); Vues.convocations.rendre(); }
		});
		$('#cv-texte').addEventListener('input', function () { Vues.convocations.rendre(); });
		$('#cv-envoyer').addEventListener('click', function () {
			if (Attente.a(Attente.cle('convoquer', ''))) return;
			if (CV.qui !== 'tous' && !enServiceDans(CV.qui)) {
				KP.toast((CV.qui === 'gipn' ? 'Personne du GIGN' : 'Personne de la BAC') + ' n\'est en service.', true);
				return;
			}
			var t = { lieu: CV.lieu, delai: CV.delai, qui: CV.qui };
			var txt = $('#cv-texte').value.trim();
			if (txt) t.texte = txt;
			envoyer('convoquer', t);
			rendreTout();
		});
	},

	retour: function (nom, ok) {
		if (nom === 'convoquer' && ok) $('#cv-texte').value = '';
	},

	rendre: function () {
		if (!CV.lieu || (CV.lieu !== 'ici' && !lieuChoisi(CV.lieu))) CV.lieu = E.lieux[0] ? E.lieux[0].id : 'ici';
		var delais = E.delais.length ? E.delais : [60, 120, 300];
		if (delais.indexOf(CV.delai) < 0) CV.delai = delais[Math.min(1, delais.length - 1)];

		poser($('#cv-qui'), QUI_CV.map(function (q) {
			var n = enServiceDans(q[0]);
			return '<button type="button" data-qui="' + q[0] + '" class="' + (CV.qui === q[0] ? 'actif' : '') + '"' +
				(q[0] !== 'tous' && !n ? ' disabled title="Personne en service"' : '') + '>' + q[1] + '<span class="n">' + n + '</span></button>';
		}).join(''));
		poser($('#cv-lieux'), pastillesLieux(CV.lieu, 'data-cv-lieu'));
		poser($('#cv-delais'), delais.map(function (s) {
			return '<button class="pastille' + (CV.delai === s ? ' actif' : '') + '" type="button" data-cv-delai="' + s + '">' + texteDelai(s) + '</button>';
		}).join(''));

		var ta = $('#cv-texte');
		var max = nombre(E.config.convocationMax, 120);
		if (String(ta.getAttribute('maxlength')) !== String(max)) ta.setAttribute('maxlength', max);
		var txt = ta.value.trim();
		$('#cv-n').textContent = longueur(ta.value) + '/' + max;
		var parDefaut = 'Rendez-vous dans ' + duree(CV.delai) + '.';
		$('#cv-aide-texte').textContent = 'Sans message, ils lisent : « ' + parDefaut + ' »';

		var n = enServiceDans(CV.qui);
		var tb = E.tableau || {};
		var aide = !n ? 'Personne en service pour l\'instant : la convocation part quand même.' :
			(CV.qui === 'tous' ? pluriel(n, 'agent') + ' en service ' + accord(n, 'reçoit', 'reçoivent') + ' l\'alerte et le point GPS.' :
				pluriel(n, 'agent') + (CV.qui === 'gipn' ? ' du GIGN ' : ' de la BAC ') + accord(n, 'reçoit', 'reçoivent') + ' l\'alerte.');
		if (tb.convocation) aide = 'Une convocation est en cours : la nouvelle la remplace.';
		$('#cv-aide').textContent = aide;
		var b = $('#cv-envoyer');
		var occupe = Attente.a(Attente.cle('convoquer', ''));
		b.disabled = occupe;
		b.classList.toggle('occupe', occupe);

		var l = lieuChoisi(CV.lieu) || {};
		poser($('#cv-apercu'),
			'<div class="bandeau">' + icone('convocations', 16) + '<b>Convocation</b><span>' + h(E.moi.nom ? (E.moi.commissaire ? nomChef() : (E.moi.role || nomChef())) + ' ' + E.moi.nom : 'Le commandement') + '</span></div>' +
			'<div class="corps"><div class="msg">' + h(txt || parDefaut) + '</div>' +
			'<div class="pied"><span class="lieu">' + h((l.nom || '') + (l.sous ? ' · ' + l.sous : '')) + '</span><span class="chrono num">' + chrono(CV.delai) + '</span></div></div>');

		var html;
		if (tb.convocation) {
			html = '<div class="carte-tete"><span class="surtitre">En cours</span><span class="puce or">Convocation</span></div>' +
				'<div class="cv-encours"><div class="pile"><b class="coupe">' + h(tb.convocation.lieu || '') + '</b><span class="petit">Le compte se fait à la fin.</span></div>' +
				'<span class="gros num" data-chrono="' + nombre(tb.convocation.fin) + '"></span></div>';
		} else if (tb.derniereConvocation) {
			var dc = tb.derniereConvocation;
			var abs = liste(dc.absents);
			html = '<div class="carte-tete"><span class="surtitre">Dernière convocation</span><span class="petit" data-depuis="' + nombre(dc.t) + '"></span></div>' +
				'<div class="cv-encours"><div class="pile"><b class="coupe">' + h(dc.lieu || '') + '</b><span class="petit">' +
				(nombre(dc.total) ? 'présents à l\'heure dite' : 'Personne n\'était en service') + '</span></div>' +
				'<span class="gros num">' + nombre(dc.venus) + '<span class="t3">/' + nombre(dc.total) + '</span></span></div>' +
				(abs.length ? '<div class="surtitre m">' + accord(abs.length, 'Absent') + '</div><div class="absents defile">' + abs.map(function (x) {
					return '<div><span>' + h(x) + '</span><span>pas là</span></div>';
				}).join('') + '</div>' : '<div class="vide">Tout le monde était là.</div>');
		} else {
			html = '<div class="carte-tete"><span class="surtitre">Dernière convocation</span></div><div class="vide">Aucune convocation depuis le démarrage du serveur.</div>';
		}
		poser($('#cv-derniere'), html);
	}
};

</script>
<script>



'use strict';

var CE = { lieu: null, delai: 600, arme: false, minuterie: null };

function reglesCeremonie() {
	var c = E.config.ceremonie || {};
	var duree_ = nombre(c.duree, 900), presence = nombre(c.presence, 180), gain = nombre(c.gain, 900), ecart = nombre(c.intervalle, 7200);
	var rayon = nombre(c.rayon, 600);
	var r = [
		['convocations', 'Toute la gendarmerie prévenue', 'Chaque agent en service reçoit l\'alerte, le point GPS et le compte à rebours.'],
		['horloge', duree(duree_) + ' sur place', 'La cérémonie reste ouverte ' + duree(duree_) + ' à partir de l\'heure dite.'],
		['etoile', '+' + duree(gain) + ' de service pour les présents', duree(presence) + ' à moins de ' + metres(rayon) + ' du lieu. Une fois toutes les ' + duree(ecart) + ' par agent.'],
		['ceremonies', 'Grades et médailles', 'Sur place, tu les remets depuis ton F2, onglet Cérémonie. Tout le monde voit la remise.']
	];
	return '<div class="regles">' + r.map(function (x) {
		return '<div class="regle"><span class="ic">' + icone(x[0], 18) + '</span><div class="pile"><b>' + h(x[1]) + '</b><span>' + h(x[2]) + '</span></div></div>';
	}).join('') + '</div>';
}

function desarmerCe() { CE.arme = false; clearTimeout(CE.minuterie); }

Vues.ceremonies = {
	construire: function () {
		var v = $('#v-ceremonies');
		v.innerHTML =
			'<div id="ce-gauche" class="verre carte form-col"></div>' +
			'<div class="cote">' +
				'<div class="verre carte cote-carte cote-bas"><div class="carte-tete"><span class="surtitre">Les dernières</span></div>' +
				'<div id="ce-histo" class="histo-cer defile"></div></div>' +
			'</div>';
		v.addEventListener('click', function (e) {
			var l = e.target.closest('[data-ce-lieu]');
			if (l) { CE.lieu = l.getAttribute('data-ce-lieu'); KP.son('clic'); Vues.ceremonies.rendre(); return; }
			var d = e.target.closest('[data-ce-delai]');
			if (d) { CE.delai = nombre(d.getAttribute('data-ce-delai')); KP.son('clic'); Vues.ceremonies.rendre(); return; }
			var b = e.target.closest('[data-ce]');
			if (!b || b.disabled) return;
			var quoi = b.getAttribute('data-ce');
			if (quoi === 'programmer') {
				if (Attente.a(Attente.cle('ceremonie', ''))) return;
				envoyer('ceremonie', { lieu: CE.lieu, delai: CE.delai });
				rendreTout();
			} else if (quoi === 'annuler') {
				if (Attente.a(Attente.cle('ceremonie_annuler', ''))) return;
				if (!CE.arme) {
					CE.arme = true;
					clearTimeout(CE.minuterie);
					CE.minuterie = setTimeout(function () { CE.arme = false; rendreTout(); }, 5000);
					KP.son('clic');
					rendreTout();
					return;
				}
				desarmerCe();
				envoyer('ceremonie_annuler', {});
				rendreTout();
			}
		});
	},

	retour: function (nom) { if (nom === 'ceremonie' || nom === 'ceremonie_annuler') desarmerCe(); },

	entete: function () {
		var c = E.ceremonie;
		if (!c) return {};
		return { sous: (c.phase === 'ouverte' ? 'En cours : ' : 'Prévue à ' + heureParlee(c.debut) + ' : ') + c.nom };
	},

	rendre: function () {
		var c = E.ceremonie, html;
		if (c) {
			var ouverte = c.phase === 'ouverte';
			var occupe = Attente.a(Attente.cle('ceremonie_annuler', ''));
			html = '<div class="carte-tete"><span class="surtitre">' + (ouverte ? 'Cérémonie en cours' : 'Cérémonie prévue') + '</span>' +
				'<span class="puce or">' + (ouverte ? 'Ouverte' : 'Prévue') + '</span></div>' +
				'<div class="cer-heure"><div class="rond"><b>' + h(heureDe(c.debut)) + '</b><small>heure</small></div>' +
				'<div class="pile cer-lieu"><span class="do-nom">' + h(c.nom || '') + '</span>' +
				'<span class="note coupe">' + h(c.sous || '') + '</span><span class="petit coupe">Programmée par ' + h(c.par || 'le commissaire') + '</span></div>' +
				'<span class="ressort"></span><div class="pile cer-chrono"><span class="petit">' + (ouverte ? 'se termine dans' : 'commence dans') + '</span>' +
				'<span class="gros num" data-chrono="' + nombre(ouverte ? c.fin : c.debut) + '"></span></div></div>' +
				'<div class="filet-h"></div>' + reglesCeremonie() +
				'<div class="form-bas"><span class="note coupe' + (CE.arme ? ' err-t' : '') + '">' +
				(CE.arme ? 'Tous les gendarmes en service sont prévenus de l\'annulation. Clique encore pour confirmer.' :
					(ouverte ? 'Rends-toi sur place pour remettre grades et médailles.' : 'Les présents gagnent leur temps tout seuls, rien à faire.')) +
				'</span><span class="ressort"></span>' +
				'<button class="bouton danger' + (CE.arme ? ' arme' : '') + (occupe ? ' occupe' : '') + '" type="button" data-ce="annuler"' + (occupe ? ' disabled' : '') + '>' +
				(CE.arme ? 'Confirmer l\'annulation' : 'Annuler la cérémonie') + '</button></div>';
		} else {
			desarmerCe();
			if (!CE.lieu || (CE.lieu !== 'ici' && !lieuChoisi(CE.lieu))) CE.lieu = E.lieux[0] ? E.lieux[0].id : 'ici';
			var delais = E.delaisCeremonie.length ? E.delaisCeremonie : [300, 600, 900, 1800];
			if (delais.indexOf(CE.delai) < 0) CE.delai = delais[Math.min(1, delais.length - 1)];
			var occ = Attente.a(Attente.cle('ceremonie', ''));
			var heure = heureParlee(KP.maintenant() + CE.delai);
			html = '<div class="surtitre">Où</div><div class="pastilles">' + pastillesLieux(CE.lieu, 'data-ce-lieu') + '</div>' +
				'<div class="surtitre m">Dans combien de temps</div><div class="pastilles">' + delais.map(function (s) {
					return '<button class="pastille' + (CE.delai === s ? ' actif' : '') + '" type="button" data-ce-delai="' + s + '">' + duree(s) + '</button>';
				}).join('') + '</div>' +
				'<div class="filet-h ce-filet"></div>' + reglesCeremonie() +
				'<div class="form-bas"><span class="note coupe">Elle commencera vers ' + h(heure) + '.</span><span class="ressort"></span>' +
				'<button class="bouton principal' + (occ ? ' occupe' : '') + '" type="button" data-ce="programmer"' + (occ ? ' disabled' : '') + '>Programmer la cérémonie</button></div>';
		}
		poser($('#ce-gauche'), html);

		var hist = liste(E.ceremonies);
		poser($('#ce-histo'), hist.length ? hist.map(function (x) {
			var annulee = x.etat === 'annulee';
			var remises = [nombre(x.promotions) ? pluriel(x.promotions, 'promotion') : '', nombre(x.medailles) ? pluriel(x.medailles, 'médaille') : ''].filter(Boolean);
			return '<div><span class="point ' + (annulee ? 'neutre' : 'or') + '"></span><div class="pile"><b>' + h(x.nom || 'Cérémonie') + '</b>' +
				'<small>' + h(quandCourt(x.debut) + (x.par ? ' · ' + x.par : '')) + '</small>' +
				(remises.length && !annulee ? '<small>' + h(remises.join(' · ')) + '</small>' : '') + '</div>' +
				'<span class="petit histo-cer-d">' + h(annulee ? 'Annulée' : pluriel(nombre(x.presents), 'présent')) + '</span></div>';
		}).join('') : '<div class="vide">Aucune cérémonie pour l\'instant.</div>');
	}
};

</script>
<script>


'use strict';

var CA = { q: '', choisi: null, minuterie: null, demande: false };

function chercherCasier(q) {
	CA.q = q;
	envoyer('casier', { q: q });
}

Vues.casier = {
	construire: function () {
		var v = $('#v-casier');
		v.innerHTML =
			'<div class="verre carte ca-gauche">' +
				'<label class="recherche">' + icone('loupe', 18) + '<input id="ca-q" class="champ" type="text" maxlength="40" spellcheck="false" placeholder="Nom ou SteamID d\'un citoyen"></label>' +
				'<div class="carte-tete"><span id="ca-titre" class="surtitre">Derniers passages</span><span id="ca-n" class="petit"></span></div>' +
				'<div id="ca-res" class="ca-res defile"></div>' +
			'</div>' +
			'<div id="ca-fiche" class="verre carte ca-droite"></div>';
		$('#ca-q').addEventListener('input', function () {
			var q = this.value.trim();
			clearTimeout(CA.minuterie);
			CA.minuterie = setTimeout(function () { chercherCasier(q); }, 350);
		});
		$('#ca-q').addEventListener('keydown', function (e) {
			if (e.keyCode === 13) { clearTimeout(CA.minuterie); chercherCasier(this.value.trim()); }
		});
		$('#ca-res').addEventListener('click', function (e) {
			var l = e.target.closest('[data-citoyen]');
			if (!l) return;
			CA.choisi = l.getAttribute('data-citoyen');
			envoyer('casier_fiche', { cible: CA.choisi });
			KP.son('clic');
			Vues.casier.rendre();
		});
	},

	ouverte: function () {
		if (!CA.demande) { CA.demande = true; chercherCasier(''); }
		setTimeout(function () { var q = $('#ca-q'); if (q) q.focus(); }, 30);
	},

	rendre: function () {
		var c = E.casier;
		var res = c ? liste(c.resultats) : [];
		$('#ca-titre').textContent = c && c.q ? 'Résultats' : 'Derniers passages';
		$('#ca-n').textContent = res.length ? String(res.length) : '';
		var html;
		if (!c) html = '<div class="chargement"><i></i>Lecture du casier…</div>';
		else if (c.absent) html = '<div class="vide">Le casier n\'existe pas encore sur ce serveur : il se remplit à la première mise en cellule.</div>';
		else if (!res.length) html = '<div class="vide">' + (c.q ? 'Personne ne répond à « ' + h(c.q) + ' ».' : 'Personne n\'est encore passé par le geôlier.') + '</div>';
		else html = res.map(function (r) {
			var sous = nombre(r.n) ? pluriel(nombre(r.n), 'passage') + ' · dernier ' + quandCourt(r.dernier) : 'Casier vierge';
			return '<div class="ca-ligne' + (r.sid === CA.choisi ? ' choisi' : '') + '" data-citoyen="' + h(r.sid) + '">' + avatar(null, r.nom, 38) +
				'<div class="pile"><b>' + h(r.nom) + '</b><small>' + h(sous) + '</small></div>' +
				(r.recherche ? '<span class="puce radie"><span class="point"></span>Recherché</span>' : '') +
				'<span class="n num">' + nombre(r.n) + '</span></div>';
		}).join('');
		poser($('#ca-res'), html);

		var f = E.casierFiche;
		if (!CA.choisi) {
			poser($('#ca-fiche'), '<div class="do-vide">' + icone('casier', 34) + '<div>Choisis un citoyen à gauche,<br>ou cherche-le par son nom.</div></div>');
			return;
		}
		if (!f || f.sid !== CA.choisi) {
			poser($('#ca-fiche'), '<div class="do-vide"><div class="chargement"><i></i>Ouverture du casier…</div></div>');
			return;
		}
		var passages = liste(f.passages);
		var total = 0;
		passages.forEach(function (p) { total += nombre(p.secondes); });
		var puces = (f.recherche ? '<span class="puce radie ca-recherche"><span class="point"></span>Recherché' + (f.motif ? ' : ' + h(f.motif) : '') + '</span>' : '') +
			(f.enLigne ? '<span class="puce enligne"><span class="point"></span>En ligne</span>' : '<span class="puce horsligne"><span class="point"></span>Hors ligne</span>');
		html = '<div class="do-tete">' + avatar(null, f.nom, 56) + '<div class="pile"><span class="do-nom">' + h(f.nom) + '</span><div class="do-puces">' + puces + '</div></div></div>' +
			'<div class="stat-ligne"><div><b class="num">' + passages.length + '</b><span>' + accord(passages.length, 'passage') + ' au geôlier</span></div>' +
			'<div><b class="num">' + (total ? duree(total) : '0') + '</b><span>de cellule au total</span></div>' +
			'<div><b>' + (passages[0] ? h(jourCourt(passages[0].t)) : '-') + '</b><span>dernier passage</span></div></div>' +
			'<div class="carte-tete"><span class="surtitre">Passages</span></div>' +
			'<div class="defile ca-passages">' + (passages.length ? passages.map(function (p) {
				var ids = liste(p.ids);
				return '<div class="ca-passage"><div class="date-p"><b>' + h(jourCourt(p.t)) + '</b><small>' + h(heureParlee(p.t)) + '</small></div>' +
					'<div class="pile"><div class="ca-infra">' + (ids.length ? ids.map(function (id) {
						return '<span>' + h(E.infractions[id] || id) + '</span>';
					}).join('') : '<span>Sans motif écrit</span>') + '</div>' +
					(p.agent ? '<small class="petit">Écroué par ' + h(p.agent) + '</small>' : '') + '</div>' +
					'<div class="peine"><b class="num">' + duree(p.secondes) + '</b><small>de cellule</small></div></div>';
			}).join('') : '<div class="vide">Casier vierge.</div>') + '</div>';
		poser($('#ca-fiche'), html);
	}
};

</script>
<script>



'use strict';

var JR = { filtre: 'tout', q: '' };
var FAMILLES_JR = {
	carriere: { promotion: 1, retrogradation: 1, temps: 1, raid: 1, psig: 1, commissaire: 1, medaille: 1, test: 1, ceremonie: 1, reintegration: 1, admin: 1 },
	sanctions: { avertissement: 1, suspension: 1, renvoi: 1, radiation: 1 },
	terrain: { arrestation: 1, convocation: 1, note: 1, alerte: 1, braquage: 1, appel: 1, amende: 1, prime: 1, service: 1, ordinateur: 1 }
};
var FILTRES_JR = [['tout', 'Tout'], ['carriere', 'Carrière'], ['sanctions', 'Sanctions'], ['terrain', 'Terrain']];
var LIBELLES_JR = {
	promotion: 'Promotion', retrogradation: 'Rétrogradation', temps: 'Temps offert', raid: 'GIGN', psig: 'PSIG', commissaire: 'Commissaire',
	medaille: 'Médaille', test: 'Test', ceremonie: 'Cérémonie', reintegration: 'Réintégration', admin: 'Staff',
	avertissement: 'Avertissement', suspension: 'Suspension', renvoi: 'Renvoi', radiation: 'Blacklist',
	arrestation: 'Arrestation', convocation: 'Convocation', note: 'Note', alerte: 'Alerte', braquage: 'Braquage',
	appel: 'Appel au 17', amende: 'Amende', prime: 'Prime', service: 'Service', ordinateur: 'PC'
};
var CLASSES_JR = {
	promotion: 'g-carriere', temps: 'g-carriere', medaille: 'g-carriere', ceremonie: 'g-carriere', commissaire: 'g-carriere',
	raid: 'g-carriere', psig: 'g-carriere', test: 'g-vert', reintegration: 'g-vert', prime: 'g-vert', retrogradation: 'g-sanction',
	avertissement: 'g-sanction', suspension: 'g-sanction', renvoi: 'g-sanction', radiation: 'g-grave', braquage: 'g-grave',
	alerte: 'g-grave', arrestation: 'g-service', convocation: 'g-service', note: 'g-service', appel: 'g-service', amende: 'g-service'
};

function familleJr(genre) {
	for (var f in FAMILLES_JR) if (FAMILLES_JR[f][genre]) return f;
	return 'terrain';
}

Vues.journal = {
	construire: function () {
		var v = $('#v-journal');
		v.innerHTML =
			'<div class="jr-barre">' +
				'<label class="recherche">' + icone('loupe', 18) + '<input id="jr-q" class="champ" type="text" maxlength="40" spellcheck="false" placeholder="Chercher un nom, un mot"></label>' +
				'<div id="jr-filtres" class="jr-filtres"></div>' +
				'<button id="jr-actualiser" class="bouton petit-b" type="button">Actualiser</button>' +
			'</div>' +
			'<div class="verre carte jr-liste-c"><div id="jr-defile" class="defile jr-defile"><div id="jr-liste" class="jr-liste"></div><div id="jr-plus" class="jr-plus"></div></div></div>';
		$('#jr-q').addEventListener('input', function () { JR.q = this.value; Vues.journal.rendre(); });
		$('#jr-filtres').addEventListener('click', function (e) {
			var b = e.target.closest('[data-jr]');
			if (!b) return;
			JR.filtre = b.getAttribute('data-jr');
			KP.son('clic');
			Vues.journal.rendre();
		});
		$('#jr-actualiser').addEventListener('click', function () { KP.son('clic'); envoyer('journal', { n: E.journalDemande || 80 }); });
		$('#jr-plus').addEventListener('click', function (e) {
			if (!e.target.closest('button')) return;
			envoyer('journal', { n: Math.min(400, (E.journalDemande || 80) + 120) });
			KP.son('clic');
		});
		$('#jr-liste').addEventListener('click', function (e) {
			var l = e.target.closest('[data-sid]');
			if (l) ouvrirDossier(l.getAttribute('data-sid'));
		});
	},

	
	ouverte: function () { if (E.journalRecu) envoyer('journal', { n: E.journalDemande || 80 }); },

	entete: function () {
		if (!E.journalRecu) return {};
		return { sous: E.journal.length ? 'Les ' + E.journal.length + ' dernières lignes, de la plus récente à la plus ancienne' : 'Rien d\'écrit pour l\'instant' };
	},

	rendre: function () {
		var comptes = { tout: 0, carriere: 0, sanctions: 0, terrain: 0 };
		var q = plat(JR.q).trim();
		var l = E.journal.filter(function (x) {
			if (!x) return false;
			if (q && plat(x.texte).indexOf(q) < 0) return false;
			var f = familleJr(x.genre);
			comptes.tout++;
			comptes[f]++;
			return JR.filtre === 'tout' || JR.filtre === f;
		});
		poser($('#jr-filtres'), FILTRES_JR.map(function (f) {
			return '<button class="pastille' + (JR.filtre === f[0] ? ' actif' : '') + '" type="button" data-jr="' + f[0] + '">' + f[1] +
				'<span class="n">' + comptes[f[0]] + '</span></button>';
		}).join(''));
		var html;
		if (!E.journalRecu) html = '<div class="chargement jr-attente"><i></i>Lecture du journal…</div>';
		else if (!l.length) html = '<div class="vide jr-attente">' + (q ? 'Rien ne correspond à « ' + h(JR.q.trim()) + ' ».' : 'Rien dans ce filtre pour l\'instant.') + '</div>';
		else html = l.map(function (x) {
			var agent = x.sid && familleJr(x.genre) !== 'terrain';
			return '<div class="jr-ligne"' + (agent ? ' data-sid="' + h(x.sid) + '"' : '') + '><span class="jr-quand num">' + h(quandCourt(x.t)) + '</span>' +
				'<span class="jr-genre ' + (CLASSES_JR[x.genre] || 'g-neutre') + '">' + h(LIBELLES_JR[x.genre] || premiereMajuscule(x.genre || 'divers')) + '</span>' +
				'<span class="jr-texte">' + h(x.texte) + '</span></div>';
		}).join('');
		poser($('#jr-liste'), html);
		poser($('#jr-plus'), E.journalPlus && E.journalDemande < 400 ? '<button class="bouton petit-b" type="button">Plus ancien</button>' : '');
	}
};

</script>
<script>


'use strict';

Vues.note = {
	construire: function () {
		var v = $('#v-note');
		v.innerHTML =
			'<div class="verre carte form-col">' +
				'<div class="carte-tete"><span class="surtitre">Ta note</span><span id="no-n" class="petit num"></span></div>' +
				'<textarea id="no-texte" class="champ no-texte" rows="9" maxlength="300" spellcheck="false" ' +
				'placeholder="Par exemple : contrôles renforcés autour de la banque jusqu\'à minuit."></textarea>' +
				'<div class="motif-pied"><span id="no-aide"></span></div>' +
				'<div class="form-bas"><span class="note coupe">Elle remplace la note en cours.</span><span class="ressort"></span>' +
				'<button id="no-envoyer" class="bouton principal" type="button">Envoyer la note</button></div>' +
			'</div>' +
			'<div class="cote">' +
				'<div class="verre carte cote-carte"><div class="surtitre">Ce qu\'ils verront</div><div id="no-apercu" class="apercu-carte"></div></div>' +
				'<div id="no-actuelle" class="verre carte cote-carte cote-bas"></div>' +
			'</div>';
		$('#no-texte').addEventListener('input', function () { this.classList.remove('erreur'); Vues.note.rendre(); });
		$('#no-envoyer').addEventListener('click', function () {
			if (Attente.a(Attente.cle('note', ''))) return;
			var t = $('#no-texte').value.trim();
			if (!t) {
				$('#no-texte').classList.add('erreur');
				$('#no-texte').focus();
				KP.toast('Écris d\'abord ta note.', true);
				return;
			}
			envoyer('note', { texte: t });
			rendreTout();
		});
	},

	retour: function (nom, ok) { if (nom === 'note' && ok) $('#no-texte').value = ''; },

	rendre: function () {
		var ta = $('#no-texte');
		var max = nombre(E.config.noteMax, 300);
		if (String(ta.getAttribute('maxlength')) !== String(max)) ta.setAttribute('maxlength', max);
		var txt = ta.value.trim();
		$('#no-n').textContent = longueur(ta.value) + '/' + max;
		$('#no-aide').textContent = 'Chaque gendarme en service la reçoit à l\'écran ; elle reste au tableau de bord.';
		var b = $('#no-envoyer');
		var occupe = Attente.a(Attente.cle('note', ''));
		b.disabled = occupe;
		b.classList.toggle('occupe', occupe);

		poser($('#no-apercu'),
			'<div class="bandeau">' + icone('note', 16) + '<b>Note de service</b><span>' + h(E.moi.nom || 'Le commissaire') + '</span></div>' +
			'<div class="corps"><div class="msg' + (txt ? '' : ' t3') + '">' + h(txt || 'Ta note s\'affichera ici.') + '</div></div>');

		var n = (E.tableau || {}).note;
		poser($('#no-actuelle'), '<div class="carte-tete"><span class="surtitre">Note en cours</span>' +
			(n && nombre(n.t) ? '<span class="petit" data-depuis="' + nombre(n.t) + '"></span>' : '') + '</div>' +
			(n && n.texte ? '<div class="citation"><div class="note-texte">' + h(n.texte) + '</div><span class="petit">' + h((n.auteur || 'Le commissaire') + (nombre(n.t) ? ' · ' + quandCourt(n.t) : '')) + '</span></div>' :
				'<div class="vide">Aucune note pour l\'instant.</div>'));
	}
};

</script>
<script>


'use strict';

function seconde() {
	if (!KP.pret) return;
	if (Attente.purger()) rendreTout();
	Cadre.horloge();
	var v = Vues[ongletActif];
	if (v && v.seconde) v.seconde();
	majChronos($('#v-' + ongletActif));
}

demarrerPage(function () {
	Cadre.construire();
	Object.keys(Vues).forEach(function (k) {
		try { if (Vues[k].construire) Vues[k].construire(); } catch (e) { console.error('vue ' + k + ' : ' + (e && e.stack || e)); }
	});
	Cadre.ouvrir('tableau', true);
	document.addEventListener('keydown', function (e) {
		if (e.keyCode === 27) { e.preventDefault(); KP.action('fermer', {}); }
	});
	setInterval(seconde, 1000);
	
	setTimeout(rendreTout, 0);
});

</script>
</body>
</html>
]==]

