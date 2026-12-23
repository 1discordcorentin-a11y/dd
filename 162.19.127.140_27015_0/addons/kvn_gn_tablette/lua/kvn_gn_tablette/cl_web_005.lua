-- oink.industries
-- lua source: addons/kvn_gn_tablette/lua/kvn_gn_tablette/cl_web_005.lua

KvnGnTab = KvnGnTab or {}
KvnGnTab.Web = KvnGnTab.Web or {}
KvnGnTab.Web[5] = [====[
ste(a)]; })]);
if (!force && emp === empreinte) return;
empreinte = emp;
e.sous.textContent = !charge ? ' ' : avis.length ? fmt.pluriel(avis.length, 'personne recherchée', 'personnes recherchées') + ' dans Rockford' : 'Personne n\'est recherché en ce moment';
var z = vider(e.corps);
if (erreur) {
var er = el('div', 'etat-vide', [el('div', 'rond', icone('alerte')), el('h3', '', 'Liste indisponible'), el('p', '', erreur)]);
var b = el('button', 'bouton', 'Réessayer');
b.addEventListener('click', function () { erreur = null; charge = false; charger(); });
er.appendChild(b); z.appendChild(er);
return;
}
if (!charge) return;
if (!avis.length) {
z.appendChild(el('div', 'etat-vide', [el('div', 'rond', icone('cible')), el('h3', '', 'Aucun avis en cours'),
el('p', '', 'Un avis lancé prévient tous les agents en service. Il se lève seul à la fin de son délai.')]));
return;
}
var carte = el('div', 'av-carte');
avis.forEach(function (a) {
var l = el('div', 'av-ligne');
l.appendChild(GN.portrait(a.nom, true));
var c = el('div', 'av-corps');
c.appendChild(el('div', 'av-nom', a.nom));
c.appendChild(el('div', 'av-motif', a.motif || 'Motif non précisé'));
l.appendChild(c);
var m = el('div', 'av-meta');
var r = reste(a);
if (r) m.appendChild(el('div', 'av-reste chiffres', r));
if (a.par) m.appendChild(el('div', 'av-par', 'Par ' + a.par));
l.appendChild(m);
var lever = el('button', 'bouton petit', 'Lever');
lever.addEventListener('click', function () { ouvrirLever(a); });
l.appendChild(lever);
var fiche = el('button', 'bouton petit discret', 'Casier');
fiche.addEventListener('click', function () { GN.ouvrir('casier', { sid: a.sid }); });
l.appendChild(fiche);
carte.appendChild(l);
});
z.appendChild(carte);
}
function ouvrirLever(a) {
GN.feuille({
titre: 'Lever l\'avis de recherche', largeur: 500,
sous: a.nom + ' ne sera plus recherché. Son casier ne change pas.',
boutons: [{ texte: 'Annuler', cle: 'non' }, {
texte: 'Lever l\'avis', genre: 'principal', cle: 'ok', action: function (f) {
f.attente(true);
GN.demander('avis.lever', { sid: a.sid }).then(function (d) { f.fermer(); GN.dire('Avis levé pour ' + a.nom + '.', 'ok'); recevoir(d); },
function (err) { f.attente(false); f.erreur(String(err)); });
}
}]
});
}
function ouvrirLancer() {
var joueurs = [], q = '', choisi = null, motif = null, api;
var corps = el('div', 'av-lancer');
var cols = el('div', 'av-cols');
var gauche = el('div', 'av-col');
gauche.appendChild(el('h3', 'titre-section', 'Qui'));
var rech = el('div', 'recherche');
rech.appendChild(icone('recherche'));
var champQ = el('input');
champQ.type = 'text'; champQ.placeholder = 'Rechercher un joueur'; champQ.maxLength = 32;
champQ.setAttribute('spellcheck', 'false'); champQ.setAttribute('autocomplete', 'off');
rech.appendChild(champQ);
gauche.appendChild(rech);
var zone = el('div', 'av-liste defile');
gauche.appendChild(zone);
cols.appendChild(gauche);
var droite = el('div', 'av-col');
droite.appendChild(el('h3', 'titre-section', 'Motif'));
var zoneM = el('div', 'av-liste av-motifs defile');
droite.appendChild(zoneM);
cols.appendChild(droite);
corps.appendChild(cols);
var champ = el('label', 'champ av-detail');
var compte = el('span', 'reste', '0 / ' + DETAIL_MAX);
champ.appendChild(el('span', 'etiquette', [el('span', '', 'Détail (facultatif)'), compte]));
var detail = el('input');
detail.type = 'text'; detail.maxLength = DETAIL_MAX; detail.placeholder = 'Devant la banque, veste rouge…';
detail.setAttribute('spellcheck', 'false'); detail.setAttribute('autocomplete', 'off');
detail.addEventListener('input', function () { compte.textContent = detail.value.length + ' / ' + DETAIL_MAX; });
champ.appendChild(detail);
corps.appendChild(champ);
function maj() {
api.bouton('ok').disabled = !(choisi && motif);
api.info(choisi && motif ? choisi.nom + ' · ' + motif.nom : choisi ? 'Choisis le motif.' : 'Choisis un joueur, puis le motif.');
}
function dessinerJoueurs() {
vider(zone);
var n = GN.sansAccent(q.trim());
var v = joueurs.filter(function (j) { return !n || GN.sansAccent(j.nom).indexOf(n) >= 0; });
if (!v.length) {
zone.appendChild(el('div', 'etat-vide petit', [el('h3', '', q.trim() ? 'Aucun joueur à ce nom' : 'Aucun joueur en ville'),
el('p', '', 'Les agents en service ne sont pas listés.')]));
return;
}
v.forEach(function (j) {
var pris = choisi && choisi.sid === j.sid;
var c = el('button', 'cellule' + (pris ? ' choisie' : '') + (j.etat ? ' eteinte' : ''));
c.appendChild(GN.portrait(j.nom, !j.etat));
c.appendChild(el('div', 'corps', [el('div', 'ligne-1', j.nom), el('div', 'ligne-2', j.metier || 'En ville')]));
if (j.etat) c.appendChild(el('div', 'fin', el('span', 'pastille', ETATS[j.etat] || 'Indisponible')));
else if (pris) c.appendChild(el('div', 'fin av-coche', icone('coche')));
if (!j.etat) c.addEventListener('click', function () { choisi = j; GN.son('clic'); dessinerJoueurs(); maj(); });
zone.appendChild(c);
});
}
function dessinerMotifs() {
vider(zoneM);
var tous = GN.motifs, vuAutres = false;
if (!tous.length) { zoneM.appendChild(el('div', 'etat-vide petit', [el('h3', '', 'Motifs indisponibles'), el('p', '', 'Range la tablette puis reprends-la.')])); return; }
tous.forEach(function (m) {
if (!m.frequent && !vuAutres) { vuAutres = true; zoneM.appendChild(el('div', 'av-sep', 'Autres motifs')); }
var b = el('button', 'coche ronde' + (motif && motif.id === m.id ? ' cochee' : ''));
b.appendChild(el('span', 'case', icone('coche')));
b.appendChild(el('span', 'libelle', m.nom));
b.addEventListener('click', function () { motif = m; GN.son('clic'); dessinerMotifs(); maj(); });
zoneM.appendChild(b);
});
}
champQ.addEventListener('input', function () { q = champQ.value; dessinerJoueurs(); });
champQ.addEventListener('focus', function () { rech.classList.add('actif'); });
champQ.addEventListener('blur', function () { rech.classList.remove('actif'); });
function valider(f) {
if (!choisi || !motif) return;
var cible = choisi;
f.attente(true);
GN.demander('avis.lancer', { sid: cible.sid, motif: motif.id, detail: detail.value.trim().slice(0, DETAIL_MAX) }).then(function (d) {
f.fermer(); GN.son('valider'); GN.dire('Avis de recherche lancé sur ' + cible.nom + '.', 'ok'); recevoir(d);
}, function (err) { f.attente(false); f.erreur(String(err)); });
}
detail.addEventListener('keydown', function (ev) { if (ev.key === 'Enter') { ev.preventDefault(); valider(api); } });
api = GN.feuille({
titre: 'Lancer un avis de recherche', largeur: 900,
sous: 'Toute la ville voit l\'avis, et les agents en service sont prévenus.',
contenu: corps,
boutons: [{ texte: 'Annuler', cle: 'non' }, { texte: 'Lancer l\'avis', genre: 'principal', cle: 'ok', action: valider }]
});
maj(); dessinerJoueurs(); dessinerMotifs();
GN.demander('avis.joueurs').then(function (d) { joueurs = liste(d.joueurs); dessinerJoueurs(); }, function (err) { api.erreur(String(err)); });
return {
choisir: function (i, idMotif, texte) {
choisi = joueurs.filter(function (j) { return !j.etat; })[i] || null;
GN.motifs.forEach(function (m) { if (m.id === idMotif) motif = m; });
detail.value = texte || ''; compte.textContent = detail.value.length + ' / ' + DETAIL_MAX;
dessinerJoueurs(); dessinerMotifs(); maj();
}
};
}
GN.appli('avis', {
titre: 'Avis de recherche', court: 'Avis de recherche', ordre: 3,
ouvrir: function (racineEl) {
racine = racineEl; avis = GN.avis || []; erreur = null; charge = false; empreinte = '';
var page = el('div', 'page-centre');
var tete = el('div', 'pc-tete');
var titres = el('div', 'pc-titres');
titres.appendChild(el('h1', 'grand-titre', 'Avis de recherche'));
e.sous = el('div', 'sous-titre', ' ');
titres.appendChild(e.sous);
tete.appendChild(titres);
var b = el('button', 'bouton principal', [icone('plus'), 'Lancer un avis']);
b.addEventListener('click', function () { ouvrirLancer(); });
tete.appendChild(b);
page.appendChild(tete);
e.corps = el('div', 'pc-corps defile');
page.appendChild(e.corps);
racine.appendChild(page);
dessiner(true); charger();
minuterie = setInterval(function () { if (racine && !document.getElementById('ecran').classList.contains('cache')) dessiner(false); }, 20000);
},
fermer: function () { racine = null; e = {}; num++; clearInterval(minuterie); },
evenement: function (nom, d) {
if (!racine) return;
if (nom === 'avis') recevoir(d && d.avis !== undefined ? d : { avis: d });
else if (nom === 'visible') charger();
}
});
GN.avisEssai = {
lancer: function () { var f = ouvrirLancer(); setTimeout(function () { f.choisir(1, 'vehicule', 'Devant la mairie, veste rouge'); }, 60); },
lever: function () { if (avis[0]) ouvrirLever(avis[0]); }
};
})();
(function () {
'use strict';
var GN = window.GN, el = GN.el, vider = GN.vider, liste = GN.liste, icone = GN.icone, fmt = GN.fmt;
var racine = null, e = {}, agents = null, erreur = null, num = 0, minuterie = null, empreinte = '';
var NOMS = { commissaire: 'Commandement', colonel_gign: 'GIGN', gign: 'GIGN', psig: 'PSIG', gendarme: 'Gendarmerie', bac: 'BAC' };
var ORDRE = ['Commandement', 'GIGN', 'PSIG', 'Gendarmerie', 'BAC'];
function charger() {
var moi = ++num;
GN.demander('effectifs').then(function (d) {
if (moi !== num || !racine) return;
var recu = liste(d.agents);
var emp = JSON.stringify(recu.map(function (a) { return [a.sid, a.nom, a.unite, a.grade, a.code, a.lieu]; }));
erreur = null;
if (emp === empreinte && agents) return;          
empreinte = emp; agents = recu;
dessiner();
}, function (err) { if (moi !== num || !racine) return; if (!agents) { erreur = String(err); dessiner(); } });
}
function dessiner() {
if (!racine) return;
var z = vider(e.corps);
if (erreur) {
var er = el('div', 'etat-vide', [el('div', 'rond', icone('alerte')), el('h3', '', 'Effectifs indisponibles'), el('p', '', erreur)]);
var b = el('button', 'bouton', 'Réessayer');
b.addEventListener('click', function () { erreur = null; charger(); });
er.appendChild(b); z.appendChild(er);
e.sous.textContent = ' ';
return;
}
if (!agents) { e.sous.textContent = ' '; return; }
e.sous.textContent = agents.length ? fmt.pluriel(agents.length, 'agent en service', 'agents en service') : 'Aucun agent en service';
if (!agents.length) {
z.appendChild(el('div', 'etat-vide', [el('div', 'rond', icone('grade')), el('h3', '', 'Personne en service'), el('p', '', 'La liste se remplit dès qu\'un agent prend son service.')]));
return;
}
var groupes = {};
agents.forEach(function (a) { var n = NOMS[a.unite] || 'Gendarmerie'; (groupes[n] = groupes[n] || []).push(a); });
ORDRE.forEach(function (n) {
var g = groupes[n];
if (!g) return;
g.sort(function (a, b) {
var ca = a.unite === 'colonel_gign' ? 0 : 1, cb = b.unite === 'colonel_gign' ? 0 : 1;
if (ca !== cb) return ca - cb;
return GN.sansAccent(a.nom) < GN.sansAccent(b.nom) ? -1 : 1;
});
var tete = el('div', 'ef-groupe', [el('h2', 'titre-bloc', n), el('span', 'ef-nb chiffres', fmt.pluriel(g.length, 'agent', 'agents'))]);
z.appendChild(tete);
var carte = el('div', 'ef-carte');
g.forEach(function (a) {
var l = el('div', 'ef-ligne' + (a.sid === GN.moi.sid ? ' moi' : ''));
l.appendChild(GN.portrait(a.nom, false));
var c = el('div', 'ef-nom');
c.appendChild(el('span', '', a.nom));
if (a.sid === GN.moi.sid) c.appendChild(el('span', 'pastille accent', 'Toi'));
l.appendChild(c);
l.appendChild(el('div', 'ef-grade', a.unite === 'colonel_gign' ? 'Commandant du GIGN' : (a.grade || '')));
l.appendChild(el('div', 'ef-code', a.code ? '« ' + a.code + ' »' : ''));
var lieu = el('div', 'ef-lieu');
if (a.lieu) { lieu.appendChild(icone('lieu')); lieu.appendChild(el('span', '', a.lieu)); }
l.appendChild(lieu);
carte.appendChild(l);
});
z.appendChild(carte);
});
}
GN.appli('effectifs', {
titre: 'Effectifs', court: 'Effectifs', ordre: 4,
ouvrir: function (racineEl) {
racine = racineEl; agents = null; erreur = null; empreinte = '';
var page = el('div', 'page-centre');
var tete = el('div', 'pc-tete');
var titres = el('div', 'pc-titres');
titres.appendChild(el('h1', 'grand-titre', 'Effectifs'));
e.sous = el('div', 'sous-titre', ' ');
titres.appendChild(e.sous);
tete.appendChild(titres);
page.appendChild(tete);
e.corps = el('div', 'pc-corps defile');
page.appendChild(e.corps);
racine.appendChild(page);
charger();
minuterie = setInterval(function () { if (racine && !document.getElementById('ecran').classList.contains('cache')) charger(); }, 10000);
},
fermer: function () { racine = null; e = {}; num++; clearInterval(minuterie); },
evenement: function (nom) { if (racine && (nom === 'visible' || nom === 'moi')) charger(); }
});
})();
(function () {
'use strict';
var GN = window.GN, el = GN.el, vider = GN.vider, liste = GN.liste, icone = GN.icone, fmt = GN.fmt;
var racine = null, e = {}, etat = null, erreur = null, num = 0, minuterie = null, empreinte = '';
var DESSIN = '<svg viewBox="0 0 320 150" aria-hidden="true" fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round">' +
'<g stroke-width="2.4"><path d="M132 78h56a8 8 0 018 8v6a14 14 0 01-14 14h-44a14 14 0 01-14-14v-6a8 8 0 018-8z"/>' +
'<path d="M132 82L84 66M188 82l48-16M84 66v-14M236 66v-14"/><circle cx="160" cy="112" r="9"/></g>' +
'<g stroke-width="2.4" opacity=".55"><path d="M44 50h80M196 50h80"/><path d="M146 106l-10 22M174 106l10 22M128 128h20M172 128h20"/></g>' +
'<circle cx="160" cy="112" r="3" fill="currentColor" stroke="none"/></svg>';
function charger() {
var moi = ++num;
GN.demander('drone.etat').then(function (d) {
if (moi !== num || !racine) return;
var emp = JSON.stringify(d);
erreur = null;
if (emp === empreinte && etat) return;          
empreinte = emp; etat = d;
dessiner();
}, function (err) { if (moi !== num || !racine) return; if (!etat) { erreur = String(err); dessiner(); } });
}
function agir() {
var b = e.bouton;
if (b) b.classList.add('attente');
GN.demander('drone.action', { action: 'prendre' }).then(function () { GN.son('valider'); GN.fermerTablette(); },
function (err) { if (b) b.classList.remove('attente'); GN.dire(String(err), 'erreur'); });
}
function vide(nomIcone, titre, texte, reessayer) {
var v = el('div', 'etat-vide', [el('div', 'rond', icone(nomIcone)), el('h3', '', titre), el('p', '', texte)]);
if (reessayer) {
var b = el('button', 'bouton', 'Réessayer');
b.addEventListener('click', function () { erreur = null; charger(); });
v.appendChild(b);
}
return v;
}
function dessiner() {
if (!racine) return;
var z = vider(e.corps);
if (erreur) { z.appendChild(vide('alerte', 'Drone indisponible', erreur, true)); return; }
if (!etat) return;
if (etat.disponible === false) { z.appendChild(vide('drone', 'Pas de drone', 'Le drone n\'est pas en dotation pour le moment.', false)); return; }
var pilote = etat.pilote !== undefined ? !!etat.pilote : !!GN.moi.peutDrone;
var vols = liste(etat.vols), mien = etat.mien && typeof etat.mien === 'object' ? etat.mien : null;
var carte = el('div', 'dr-carte');
var image = el('div', 'dr-image');
image.innerHTML = DESSIN;
carte.appendChild(image);
var texte = el('div', 'dr-texte');
var titre, sous, batterie = null;
if (pilote) {
if (mien) {
titre = mien.enVol === false ? 'Ton drone est posé' : 'Ton drone est en vol';
sous = 'Reprends la tablette du drone pour le piloter ou le rappeler.';
batterie = mien.batterie;
} else if (etat.abattu > 0) {
titre = 'Ton drone a été abattu';
sous = 'Un nouvel appareil est prêt dans ' + fmt.reste(etat.abattu) + '.';
} else {
titre = 'Ton drone est rangé';
batterie = etat.batterie;
sous = (typeof batterie === 'number' && etat.batterieMin && batterie < etat.batterieMin)
? 'Batterie trop faible pour décoller : il faut ' + etat.batterieMin + ' % au moins. Elle se recharge rangée.'
: 'Prends la tablette du drone, puis clic gauche pour le déployer.';
}
} else {
titre = vols.length ? fmt.pluriel(vols.length, 'drone en vol', 'drones en vol') : 'Aucun drone en vol';
sous = 'Le PSIG et le GIGN pilotent le drone. Tu vois ici les appareils en vol.';
}
texte.appendChild(el('h2', 'dr-titre', titre));
texte.appendChild(el('p', 'dr-sous', sous));
if (typeof batterie === 'number') {
var pile = el('div', 'dr-pile');
pile.appendChild(icone('pile'));
pile.appendChild(el('span', 'chiffres', 'Batterie ' + Math.round(batterie) + ' %'));
texte.appendChild(pile);
}
var b = el('button', 'bouton principal', pilote ? 'Prendre la tablette du drone' : 'Regarder l\'image du drone');
b.disabled = etat.aTablette === false || (!pilote && !vols.length);
b.addEventListener('click', agir);
e.bouton = b;
texte.appendChild(b);
if (etat.aTablette === false) texte.appendChild(el('div', 'dr-note', 'Tu n\'as pas la tablette du drone dans ton équipement.'));
carte.appendChild(texte);
z.appendChild(carte);
if (vols.length) {
z.appendChild(el('div', 'ef-groupe', [el('h2', 'titre-bloc', 'En vol'), el('span', 'ef-nb chiffres', fmt.pluriel(vols.length, 'appareil', 'appareils'))]));
var l = el('div', 'ef-carte');
vols.forEach(function (d) {
var r = el('div', 'ef-ligne');
r.appendChild(el('div', 'dr-rond', icone('drone')));
var nom = el('div', 'ef-nom', [el('span', '', d.pilote || 'Pilote inconnu')]);
if (d.mien) nom.appendChild(el('span', 'pastille accent', 'Le tien'));
r.appendChild(nom);
r.appendChild(el('div', 'ef-grade', 'Pilote'));
r.appendChild(el('div', 'ef-code chiffres', typeof d.batterie === 'number' ? Math.round(d.batterie) + ' %' : ''));
var lieu = el('div', 'ef-lieu');
if (d.lieu) { lieu.appendChild(icone('lieu')); lieu.appendChild(el('span', '', d.lieu)); }
r.appendChild(lieu);
l.appendChild(r);
});
z.appendChild(l);
}
}
GN.appli('drone', {
titre: 'Drone', court: 'Drone', ordre: 5,
ouvrir: function (racineEl) {
racine = racineEl; etat = null; erreur = null; empreinte = '';
var page = el('div', 'page-centre');
var tete = el('div', 'pc-tete');
var titres = el('div', 'pc-titres');
titres.appendChild(el('h1', 'grand-titre', 'Drone'));
titres.appendChild(el('div', 'sous-titre', 'Surveillance aérienne du PSIG'));
tete.appendChild(titres);
page.appendChild(tete);
e.corps = el('div', 'pc-corps defile');
page.appendChild(e.corps);
racine.appendChild(page);
charger();
minuterie = setInterval(function () { if (racine && !document.getElementById('ecran').classList.contains('cache')) charger(); }, 8000);
},
fermer: function () { racine = null; e = {}; num++; clearInterval(minuterie); },
evenement: function (nom) { if (racine && (nom === 'visible' || nom === 'moi')) charger(); }
});
})();</script>
</body>
</html>
]====]

