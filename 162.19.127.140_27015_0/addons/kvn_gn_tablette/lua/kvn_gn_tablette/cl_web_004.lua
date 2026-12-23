-- oink.industries
-- lua source: addons/kvn_gn_tablette/lua/kvn_gn_tablette/cl_web_004.lua

KvnGnTab = KvnGnTab or {}
KvnGnTab.Web = KvnGnTab.Web or {}
KvnGnTab.Web[4] = [====[
: m.slice(0, 120) }).then(function (d) {
f.fermer();
GN.dire('Ligne effacée.', 'ok');
if (choisi === sid && d && d.sid) recevoirFiche(d); else chargerFiche();
}, function (err) { f.attente(false); f.erreur(String(err)); });
}
motif.addEventListener('input', function () { if (champ.classList.contains('erreur')) { champ.classList.remove('erreur'); aide.textContent = 'Le motif est écrit au journal de la gendarmerie, avec ton nom.'; } });
motif.addEventListener('keydown', function (ev) { if (ev.key === 'Enter') { ev.preventDefault(); valider(api); } });
api = GN.feuille({
titre: 'Effacer cette ligne', largeur: 540,
contenu: corps,
boutons: [{ texte: 'Annuler', cle: 'non' }, { texte: 'Effacer la ligne', genre: 'danger', cle: 'ok', action: valider }]
});
GN.focus(motif);
}
GN.appli('casier', {
titre: 'Casier judiciaire', court: 'Casier', ordre: 1,
ouvrir: function (racineEl, args) {
racine = racineEl;
filtre = 'tous'; q = ''; choisi = (args && args.sid) || null; fiche = null; ficheErreur = null;
listeChargee = joueurs.length > 0; listeErreur = null;      
var page = el('div', 'deux-colonnes');
var gauche = el('div', 'colonne-liste');
var tete = el('div', 'entete-liste');
tete.appendChild(el('h1', 'grand-titre', 'Casier judiciaire'));
e.sous = el('div', 'sous-titre', ' ');
tete.appendChild(e.sous);
var rech = el('div', 'recherche');
rech.appendChild(icone('recherche'));
var champ = el('input');
champ.type = 'text'; champ.placeholder = 'Rechercher un joueur'; champ.maxLength = 32;
champ.setAttribute('spellcheck', 'false'); champ.setAttribute('autocomplete', 'off');
var effacer = el('button', 'effacer', icone('croix'));
effacer.setAttribute('aria-label', 'Effacer la recherche');
rech.appendChild(champ); rech.appendChild(effacer);
champ.addEventListener('input', function () {
q = champ.value;
rech.classList.toggle('plein', !!q);
dessinerListe();
clearTimeout(minuterieQ);
minuterieQ = setTimeout(chargerListe, 320);
});
champ.addEventListener('focus', function () { rech.classList.add('actif'); });
champ.addEventListener('blur', function () { rech.classList.remove('actif'); });
effacer.addEventListener('click', function () { champ.value = ''; q = ''; rech.classList.remove('plein'); dessinerListe(); chargerListe(); });
tete.appendChild(rech);
var seg = el('div', 'segment');
e.seg = {}; e.segN = {};
[['tous', 'Tous'], ['fiches', 'Fichés'], ['recherches', 'Recherchés']].forEach(function (s) {
var b = el('button', '', s[1]);
if (s[0] !== 'tous') { e.segN[s[0]] = el('span', 'n', '0'); b.appendChild(e.segN[s[0]]); }
b.addEventListener('click', function () { filtre = s[0]; GN.son('clic'); dessinerListe(); });
e.seg[s[0]] = b; seg.appendChild(b);
});
tete.appendChild(seg);
gauche.appendChild(tete);
e.liste = el('div', 'liste defile');
e.lignes = el('div', 'cj-rangees');
e.vide = el('div', 'etat-vide petit');
e.vide.style.display = 'none';
e.liste.appendChild(e.lignes); e.liste.appendChild(e.vide);
lignes = {};
gauche.appendChild(e.liste);
e.fiche = el('div', 'colonne-fiche cj-fiche');
page.appendChild(gauche); page.appendChild(e.fiche);
racine.appendChild(page);
e.champ = champ; e.rech = rech;
dessinerListe(); dessinerFiche();
chargerListe();
if (choisi) chargerFiche();
},
aller: function (args) { if (args && args.sid) choisir(args.sid); },
fermer: function () { racine = null; e = {}; lignes = {}; clearTimeout(minuterieQ); numListe++; numFiche++; },
evenement: function (nom, d) {
if (!racine) return;
if (nom === 'casier') { chargerListe(); if (d && d.sid === choisi) chargerFiche(); }
else if (nom === 'avis' || nom === 'visible') { chargerListe(); if (choisi) chargerFiche(); }
else if (nom === 'moi') { dessinerListe(); dessinerFiche(); }
}
});
GN.casierEssai = { mention: function (ids) { ouvrirMention(ids); }, effacer: function () { if (fiche && fiche.lignes[0]) ouvrirEffacer(fiche.lignes[0]); }, chercher: function (t) { if (e.champ) { e.champ.value = t; q = t; e.rech.classList.toggle('plein', !!t); dessinerListe(); } }, filtrer: function (f) { filtre = f; dessinerListe(); } };
})();
(function () {
'use strict';
var GN = window.GN, el = GN.el, vider = GN.vider, liste = GN.liste, icone = GN.icone, fmt = GN.fmt;
var ZONE = { x: 438, y: 52, w: 988, h: 894 };
var COLONNE_L = 424;
var MEMBRES_MAX = 8, COLONNES_MAX = 6;
var ETATS = { preparation: ['Préparation', 'accent'], decompte: ['Décompte lancé', 'peine'], assaut: ['Assaut en cours', 'alerte'] };
var PEUT_DIRIGER = { commissaire: true, psig: true, gign: true, colonel_gign: true };
var REPREND = { commissaire: true, colonel_gign: true };
var racine = null, e = {};
var inter = null;                 
var lieux = null;                 
var choisi = null;                
var plan = null;                  
var etatPlan = 'rien';            
var messagePlan = '';
var etage = 0;                    
var colonne = null;               
var outil = null;                 
var places = {};                  
var q = '';
var montre = null;                
var occupe = false;               
var aSuivre = false;              
var maColonne = null;             
function moi() { return GN.moi || {}; }
function estChef() { return !!(inter && inter.chef && inter.chef === moi().sid); }
function agent(sid) { return (inter && inter.agents && inter.agents[sid]) || null; }
function nomAgent(sid) {
var a = agent(sid);
if (!a) return 'Agent';
return a.code ? a.code : a.nom;
}
function role(id) {
var r = liste(GN.roles), i;
for (i = 0; i < r.length; i++) if (r[i].id === id) return r[i].nom;
return id || '';
}
function colonnes() { return inter ? liste(inter.colonnes) : []; }
function colonneParId(id) {
var c = colonnes(), i;
for (i = 0; i < c.length; i++) if (c[i].id === id) return c[i];
return null;
}
function affectation(sid) {
var c = colonnes(), i, j, m;
for (i = 0; i < c.length; i++) {
m = liste(c[i].membres);
for (j = 0; j < m.length; j++) if (m[j].sid === sid) return { colonne: c[i], rang: j + 1, role: m[j].role };
}
return null;
}
function entree(id) {
var t = plan ? liste(plan.entrees) : [], i;
for (i = 0; i < t.length; i++) if (t[i].id === id) return t[i];
return null;
}
function nomEtage(n) {
var t = plan ? liste(plan.etages) : [], i;
for (i = 0; i < t.length; i++) if (t[i].n === n) return t[i].nom;
return 'Niveau ' + n;
}
function dePalier(en) { return !!en && en.dehors === false; }
function entreeVisible(en) { return etage === 0 ? !dePalier(en) : en.etage === etage; }
function libelleAncre(c) {
if (!c.entree) return 'Point libre';
var en = entree(c.entree);
if (dePalier(en)) return (en.nom || ('Porte ' + c.entree)) + ' · ' + nomEtage(en.etage);
return 'Entrée ' + c.entree + (en && en.nom ? ' · ' + en.nom : '');
}
function distance(d) { return d <= 2 ? 'sur place' : (d < 1000 ? d + ' m' : (Math.round(d / 100) / 10 + ' km').replace('.', ',')); }
function sansAccent(s) { return GN.sansAccent ? GN.sansAccent(String(s || '')) : String(s || '').toLowerCase(); }
function demander(nom, args, apres) {
if (occupe) return;
occupe = true;
GN.demander(nom, args).then(function (d) {
occupe = false;
if (apres) apres(d);
}, function (err) {
occupe = false;
GN.dire(String(err), 'erreur');
});
}
function montrer(bat, enInter) {
if (montre !== bat) { plan = null; etatPlan = 'charge'; etage = 0; places = {}; }
montre = bat;
GN.scene('montrer', { x: ZONE.x, y: ZONE.y, w: ZONE.w, h: ZONE.h, bat: bat, mode: enInter ? 'inter' : 'reperage' });
}
function cacher() {
if (montre === null) return;
montre = null; plan = null; etatPlan = 'rien';
GN.scene('cacher', {});
}
function poserEtage(n) {
etage = n;
GN.scene('etage', { n: n });
GN.son('clic');
dessinerPlan();
}
function poserOutil(nom) {
outil = nom;
GN.scene('outil', { nom: nom || '' });
dessinerPlan();
}
function choisirColonne(id) {
colonne = id;
GN.scene('colonne', id === null ? {} : { id: id });
}
function suivreColonne(c) {
if (!c || !c.entree || !plan) return false;
var en = entree(c.entree);
if (!en || entreeVisible(en)) return false;
etage = dePalier(en) ? en.etage : 0;
GN.scene('etage', { n: etage });
return true;
}
function suivreLaMienne() {
if (!aSuivre || !inter || !plan) return;
aSuivre = false;
var a = affectation(moi().sid);
suivreColonne(a ? a.colonne : colonneParId(colonne));
}
function celluleBatiment(b) {
var c = el('button', 'cellule' + (choisi === b.id ? ' choisie' : ''));
c.appendChild(el('div', 'it-vignette', icone('batiment')));
var corps = el('div', 'corps');
corps.appendChild(el('div', 'ligne-1', b.nom));
var sous = [b.quartier];
if (b.etages > 1) sous.push(b.etages + ' niveaux');
if (b.entrees) sous.push(fmt.pluriel(b.entrees, 'entrée', 'entrées'));
corps.appendChild(el('div', 'ligne-2', sous.filter(Boolean).join(' · ')));
c.appendChild(corps);
c.appendChild(el('div', 'fin', el('span', 'it-distance chiffres', distance(b.d))));
c.addEventListener('click', function () {
if (choisi === b.id) return;
choisi = b.id;
GN.son('clic');
montrer(choisi, false);
dessiner();
});
return c;
}
function dessinerListe() {
var g = vider(e.gauche);
var tete = el('div', 'entete-liste');
tete.appendChild(el('h1', 'grand-titre', 'Intervention'));
tete.appendChild(el('div', 'sous-titre', 'Aucune intervention en cours'));
g.appendChild(tete);
var proches = lieux ? liste(lieux.proches) : [];
var tous = lieux && lieux.tous ? liste(lieux.tous) : null;
if (tous) {
var rech = el('div', 'recherche' + (q ? ' plein' : ''));
rech.appendChild(icone('recherche'));
var champ = el('input');
champ.type = 'text'; champ.placeholder = 'Rechercher un bâtiment'; champ.maxLength = 32; champ.value = q;
champ.setAttribute('spellcheck', 'false'); champ.setAttribute('autocomplete', 'off');
var effacer = el('button', 'effacer', icone('croix'));
effacer.setAttribute('aria-label', 'Effacer la recherche');
rech.appendChild(champ); rech.appendChild(effacer);
champ.addEventListener('input', function () { q = champ.value; rech.classList.toggle('plein', !!q); remplir(); });
champ.addEventListener('focus', function () { rech.classList.add('actif'); });
champ.addEventListener('blur', function () { rech.classList.remove('actif'); });
effacer.addEventListener('click', function () { champ.value = ''; q = ''; rech.classList.remove('plein'); remplir(); });
tete.appendChild(rech);
}
var zone = el('div', 'liste defile');
g.appendChild(zone);
function section(titre, n) {
var t = el('div', 'it-section');
t.appendChild(el('h2', 'titre-section', titre));
if (n !== undefined) t.appendChild(el('span', 'it-nb chiffres', String(n)));
zone.appendChild(t);
}
function remplir() {
vider(zone);
if (!lieux || !lieux.pret) {
zone.appendChild(el('div', 'etat-vide petit', [el('h3', '', 'Plans en cours de chargement'), el('p', '', 'La liste des bâtiments arrive.')]));
return;
}
var cle = sansAccent(q).trim();
if (tous && cle) {
var trouves = tous.filter(function (b) { return sansAccent(b.nom + ' ' + (b.quartier || '')).indexOf(cle) >= 0; });
if (!trouves.length) {
zone.appendChild(el('div', 'etat-vide petit', [el('h3', '', 'Aucun bâtiment trouvé'), el('p', '', 'Essaie un autre nom, ou un quartier.')]));
return;
}
section('Résultats', trouves.length);
trouves.forEach(function (b) { zone.appendChild(celluleBatiment(b)); });
return;
}
section('À proximité', proches.length);
if (proches.length) proches.forEach(function (b) { zone.appendChild(celluleBatiment(b)); });
else zone.appendChild(el('div', 'it-rien', tous ? 'Aucun bâtiment autour de toi.' : 'Aucun bâtiment autour de toi. Approche-toi d\'un bâtiment pour voir son plan.'));
if (tous) {
var parQuartier = {}, ordre = [];
tous.forEach(function (b) {
var k = b.quartier || 'Ville';
if (!parQuartier[k]) { parQuartier[k] = []; ordre.push(k); }
parQuartier[k].push(b);
});
ordre.sort(function (a, b) { return a.localeCompare(b, 'fr'); });
ordre.forEach(function (k) {
section(k, parQuartier[k].length);
parQuartier[k].sort(function (a, b) { return a.nom.localeCompare(b.nom, 'fr'); });
parQuartier[k].forEach(function (b) { zone.appendChild(celluleBatiment(b)); });
});
} else {
zone.appendChild(el('div', 'it-note-liste', [icone('info'), el('span', '', 'Au commissariat, tous les bâtiments de la ville sont ouverts.')]));
}
}
remplir();
}
function pastilleColonne(c, texte) {
var p = el('span', 'it-rang it-c' + c.couleur, texte);
return p;
}
function carteAffectation() {
var a = affectation(moi().sid);
var carte = el('div', 'it-affect' + (a ? ' it-c' + a.colonne.couleur : ' vide'));
carte.appendChild(el('div', 'it-affect-titre', 'Ton affectation'));
if (!a) {
carte.appendChild(el('div', 'it-affect-nom', 'Non affecté'));
carte.appendChild(el('div', 'it-affect-sous', estChef() ? 'Tu diriges l\'intervention. Place-toi dans une colonne si tu entres.' : 'Le chef ne t\'a pas encore placé. Reste à l\'écoute.'));
return carte;
}
carte.appendChild(el('div', 'it-affect-nom', [el('span', 'it-puce'), 'Colonne ' + a.colonne.nom]));
var faits = el('div', 'it-affect-faits');
var en = a.colonne.entree ? entree(a.colonne.entree) : null;
if (dePalier(en)) faits.appendChild(el('div', '', [el('b', '', en.nom || ('Porte ' + en.id)), el('span', '', nomEtage(en.etage))]));
else faits.appendChild(el('div', '', [el('b', '', a.colonne.entree ? 'Entrée ' + a.colonne.entree : 'Point libre'), el('span', '', a.colonne.entree ? ((en || {}).nom || 'Entrée') : 'Position')]));
faits.appendChild(el('div', '', [el('b', 'chiffres', a.rang === 1 ? 'Pointe' : 'Rang ' + a.rang), el('span', '', 'sur ' + liste(a.colonne.membres).length)]));
faits.appendChild(el('div', '', [el('b', '', role(a.role) || 'Assaut'), el('span', '', 'Rôle')]));
carte.appendChild(faits);
if (places[moi().sid]) carte.appendChild(el('div', 'it-affect-ok', [icone('coche'), 'Tu es en place']));
return carte;
}
function ligneMembre(c, m, rang, chef) {
var l = el(chef ? 'button' : 'div', 'it-membre');
l.appendChild(pastilleColonne(c, String(rang)));
var corps = el('div', 'it-membre-corps');
corps.appendChild(el('div', 'it-membre-nom', [nomAgent(m.sid), m.sid === moi().sid ? el('span', 'it-toi', 'toi') : null]));
corps.appendChild(el('div', 'it-membre-role', role(m.role)));
l.appendChild(corps);
if (places[m.sid]) l.appendChild(el('span', 'it-enplace', [icone('coche'), 'en place']));
if (chef) {
l.appendChild(icone('chevron'));
l.addEventListener('click', function () { feuilleMembre(c, m, rang); });
}
return l;
}
function carteColonne(c, chef) {
var m = liste(c.membres);
var carte = el('div', 'it-col it-c' + c.couleur + (chef && colonne === c.id ? ' choisie' : ''));
var tete = el(chef ? 'button' : 'div', 'it-col-tete');
tete.appendChild(el('span', 'it-puce'));
tete.appendChild(el('span', 'it-col-nom', c.nom));
tete.appendChild(el('span', 'it-col-ancre', libelleAncre(c)));
tete.appendChild(el('span', 'it-col-nb chiffres', m.length + '/' + MEMBRES_MAX));
if (chef) tete.addEventListener('click', function () {
choisirColonne(c.id);
var change = suivreColonne(c);
GN.scene('viser', { colonne: c.id });
GN.son('clic');
if (change) dessiner(); else dessinerGauche();
});
carte.appendChild(tete);
m.forEach(function (mm, i) { carte.appendChild(ligneMembre(c, mm, i + 1, chef)); });
if (!m.length) carte.appendChild(el('div', 'it-col-vide', chef ? 'Personne encore. Touche un agent en service pour l\'ajouter.' : 'Personne encore.'));
if (chef && colonne === c.id && inter.etat === 'preparation') {
var pied = el('div', 'it-col-pied');
var suppr = el('button', 'bouton discret alerte petit', [icone('corbeille'), 'Retirer la colonne']);
suppr.addEventListener('click', function () {
demander('inter.colonne', { op: 'retirer', id: c.id }, function () { if (colonne === c.id) choisirColonne(null); });
});
pied.appendChild(suppr);
carte.appendChild(pied);
}
return carte;
}
function dessinerInter() {
var g = vider(e.gauche);
var chef = estChef();
var tete = el('div', 'entete-liste');
tete.appendChild(el('h1', 'grand-titre', 'Intervention'));
var st = ETATS[inter.etat] || ETATS.preparation;
tete.appendChild(el('div', 'it-sous', [
el('span', 'pastille ' + st[1], st[0]),
el('span', 'it-chef', chef ? 'Tu diriges' : (inter.sansChef ? 'Sans chef' : ('Chef : ' + (inter.chefNom || 'aucun'))))
]));
g.appendChild(tete);
var corps = el('div', 'it-corps defile');
g.appendChild(corps);
if (inter.sansChef) {
var b = el('div', 'it-alerte');
b.appendChild(icone('alerte'));
var texte = el('div', '', [el('b', '', 'Le chef a quitté le service.'), el('span', '', 'Sans nouveau chef, l\'intervention se termine dans une minute.')]);
if (REPREND[moi().unite]) {
var prendre = el('button', 'bouton petit', 'Prendre le commandement');
prendre.addEventListener('click', function () { demander('inter.chef', { sid: moi().sid }); });
texte.appendChild(prendre);
}
b.appendChild(texte);
corps.appendChild(b);
}
corps.appendChild(carteAffectation());
if (inter.note || chef) {
var note = el(chef ? 'button' : 'div', 'it-objectif' + (inter.note ? '' : ' vide'));
note.appendChild(el('div', 'it-objectif-titre', 'Objectif'));
note.appendChild(el('div', 'it-objectif-texte', inter.note || 'Écrire l\'objectif de l\'intervention'));
if (chef) note.addEventListener('click', feuilleNote);
corps.appendChild(note);
}
var cols = colonnes();
var tc = el('div', 'it-section');
tc.appendChild(el('h2', 'titre-section', 'Colonnes'));
tc.appendChild(el('span', 'it-nb chiffres', String(cols.length)));
if (chef && inter.etat === 'preparation' && cols.length < COLONNES_MAX) {
var plus = el('button', 'bouton petit it-plus', [icone('plus'), 'Colonne']);
plus.addEventListener('click', feuilleColonne);
tc.appendChild(plus);
}
corps.appendChild(tc);
if (!cols.length) {
corps.appendChild(el('div', 'it-rien', chef ? 'Touche une entrée sur le plan (A, B, C…) pour y poser une colonne. Les portes d\'appartement sont à leur étage.' : 'Le chef prépare le plan.'));
}
cols.forEach(function (c) { corps.appendChild(carteColonne(c, chef)); });
var libres = [];
Object.keys(inter.agents || {}).forEach(function (sid) {
if (!affectation(sid)) libres.push({ sid: sid, a: inter.agents[sid] });
});
libres.sort(function (x, y) {
var ox = GN.ordreUnites.indexOf(x.a.unite), oy = GN.ordreUnites.indexOf(y.a.unite);
if (ox !== oy) return ox - oy;
return String(x.a.nom).localeCompare(String(y.a.nom), 'fr');
});
var ta = el('div', 'it-section');
ta.appendChild(el('h2', 'titre-section', 'Agents en service'));
ta.appendChild(el('span', 'it-nb chiffres', String(libres.length)));
corps.appendChild(ta);
if (!libres.length) corps.appendChild(el('div', 'it-rien', 'Tous les agents en service sont placés.'));
libres.forEach(function (x) {
var l = el(chef ? 'button' : 'div', 'cellule it-agent');
l.appendChild(GN.portrait(x.a.nom, true));
var c = el('div', 'corps');
c.appendChild(el('div', 'ligne-1', [x.a.code ? x.a.code : x.a.nom, x.sid === moi().sid ? el('span', 'it-toi', 'toi') : null]));
c.appendChild(el('div', 'ligne-2', (GN.unites[x.a.unite] || 'Gendarmerie') + ' · ' + (x.a.code ? x.a.nom : x.a.grade)));
l.appendChild(c);
if (chef) {
l.appendChild(el('div', 'fin', el('span', 'it-ajout', icone('plus'))));
l.addEventListener('click', function () { placer(x.sid); });
}
corps.appendChild(l);
});
var pied = el('div', 'it-pied');
if (chef) {
if (inter.etat === 'preparation') {
var lancer = el('button', 'bouton principal it-large', [icone('horloge'), 'Lancer le décompte']);
lancer.addEventListener('click', feuilleDecompte);
pied.appendChild(lancer);
var rangee = el('div', 'it-rangee');
var assaut = el('button', 'bouton', 'Assaut immédiat');
assaut.addEventListener('click', feuilleAssaut);
var autres = el('button', 'bouton', 'Autres');
autres.addEventListener('click', feuilleAutres);
rangee.appendChild(assaut); rangee.appendChild(autres);
pied.appendChild(rangee);
} else if (inter.etat === 'decompte') {
var annuler = el('button', 'bouton it-large', 'Annuler le décompte');
annuler.addEventListener('click', function () { demander('inter.decompte', { s: 0 }); });
pied.appendChild(annuler);
var a2 = el('button', 'bouton danger it-large', 'Assaut immédiat');
a2.addEventListener('click', function () { demander('inter.assaut', {}); });
pied.appendChild(a2);
} else {
var fin = el('button', 'bouton danger it-large', 'Terminer l\'intervention');
fin.addEventListener('click', feuilleTerminer);
pied.appendChild(fin);
var a3 = el('button', 'bouton it-large', 'Passer la main');
a3.addEventListener('click', feuilleChef);
pied.appendChild(a3);
}
g.appendChild(pied);
} else if (REPREND[moi().unite]) {
var term = el('button', 'bouton it-large', 'Terminer l\'intervention');
term.addEventListener('click', feuilleTerminer);
pied.appendChild(term);
g.appendChild(pied);
}
}
function placer(sid) {
var cols = colonnes();
if (!cols.length) { GN.dire('Pose d\'abord une colonne : touche une entrée sur le plan.', 'erreur'); return; }
var c = colonneParId(colonne) || cols[0];
if (liste(c.membres).length >= MEMBRES_MAX) { GN.dire('La colonne ' + c.nom + ' est complète.', 'erreur'); return; }
if (colonne !== c.id) choisirColonne(c.id);
GN.son('valider');
demander('inter.placer', { sid: sid, colonne: c.id });
}
function feuilleMembre(c, m, rang) {
var corps = el('div', 'it-f');
corps.appendChild(el('div', 'it-f-titre', 'Rôle'));
var f;
liste(GN.roles).forEach(function (r) {
var b = el('button', 'coche' + (r.id === m.role ? ' cochee' : ''));
b.appendChild(el('span', 'case', icone('coche')));
b.appendChild(el('span', 'libelle', r.nom));
b.addEventListener('click', function () {
demander('inter.placer', { sid: m.sid, colonne: c.id, rang: rang, role: r.id });
f.fermer();
});
corps.appendChild(b);
});
var n = liste(c.membres).length;
var rangee = el('div', 'it-f-rangee');
var monter = el('button', 'bouton', 'Monter d\'un rang');
if (rang <= 1) monter.setAttribute('disabled', '');
monter.addEventListener('click', function () { demander('inter.placer', { sid: m.sid, colonne: c.id, rang: rang - 1, role: m.role }); f.fermer(); });
var descendre = el('button', 'bouton', 'Descendre d\'un rang');
if (rang >= n) descendre.setAttribute('disabled', '');
descendre.addEventListener('click', function () { demander('inter.placer', { sid: m.sid, colonne: c.id, rang: rang + 1, role: m.role }); f.fermer(); });
rangee.appendChild(monter); rangee.appendChild(descendre);
corps.appendChild(rangee);
f = GN.feuille({
titre: nomAgent(m.sid), sous: 'Colonne ' + c.nom + ' · ' + (rang === 1 ? 'pointe' : 'rang ' + rang), largeur: 520, contenu: corps,
boutons: [
{ texte: 'Retirer de la colonne', genre: 'discret alerte', action: function (ff) { demander('inter.placer', { sid: m.sid }); ff.fermer(); } },
{ texte: 'Fermer' }
]
});
}
function feuilleColonne() {
var corps = el('div', 'it-f');
var f;
var prises = {};
colonnes().forEach(function (c) { if (c.entree) prises[c.entree] = c.nom; });
var entrees = plan ? liste(plan.entrees) : [];
function ligne(en) {
var b = el('button', 'cellule it-entree' + (prises[en.id] ? ' prise' : ''));
b.appendChild(el('span', 'it-lettre', en.id));
var c = el('div', 'corps');
c.appendChild(el('div', 'ligne-1', en.nom || ('Entrée ' + en.id)));
c.appendChild(el('div', 'ligne-2', prises[en.id] ? ('Tenue par la colonne ' + prises[en.id]) : (en.genre === 'garage' ? 'Porte de garage' : en.genre === 'double' ? 'Porte double' : (dePalier(en) ? 'Porte de palier' : 'Porte'))));
b.appendChild(c);
if (prises[en.id]) b.setAttribute('disabled', '');
b.addEventListener('click', function () { ajouterColonne({ entree: en.id }); f.fermer(); });
corps.appendChild(b);
}
var dehors = entrees.filter(function (en) { return !dePalier(en); });
if (dehors.length) corps.appendChild(el('div', 'it-f-titre', 'Dehors'));
dehors.forEach(ligne);
(plan ? liste(plan.etages) : []).forEach(function (et) {
var portes = entrees.filter(function (en) { return dePalier(en) && en.etage === et.n; });
if (!portes.length) return;
corps.appendChild(el('div', 'it-f-titre', et.nom));
portes.forEach(ligne);
});
corps.appendChild(el('div', 'it-f-titre', 'Ailleurs'));
var libre = el('button', 'cellule it-entree');
libre.appendChild(el('span', 'it-lettre', icone('lieu')));
var cl = el('div', 'corps');
cl.appendChild(el('div', 'ligne-1', 'Point libre'));
cl.appendChild(el('div', 'ligne-2', 'Touche ensuite le sol sur le plan : tireur, périmètre, appui.'));
libre.appendChild(cl);
libre.addEventListener('click', function () { poserOutil('point'); f.fermer(); });
corps.appendChild(libre);
f = GN.feuille({ titre: 'Nouvelle colonne', sous: 'Une colonne par entrée, ' + COLONNES_MAX + ' colonnes au plus.', largeur: 560, contenu: corps, boutons: [{ texte: 'Annuler' }] });
}
function ajouterColonne(ancre) {
var avant = {};
colonnes().forEach(function (c) { avant[c.id] = true; });
demander('inter.colonne', Object.assign({ op: 'ajouter' }, ancre), function (d) {
var change = false;
liste(d && d.colonnes).forEach(function (c) { if (!avant[c.id]) { choisirColonne(c.id); change = suivreColonne(c) || change; } });
GN.son('valider');
if (change) dessiner(); else dessinerGauche();
});
}
function feuilleNote() {
var corps = el('div', 'it-f');
var ch = el('label', 'champ');
var reste = el('span', 'reste chiffres', '');
ch.appendChild(el('div', 'etiquette', [el('span', '', 'Objectif, visible par tous les agents'), reste]));
var zone = el('textarea');
zone.rows = 4; zone.maxLength = 200; zone.value = inter.note || '';
zone.placeholder = 'Otages au guichet. Entrée principale en premier.';
var maj = function () { reste.textContent = String(200 - zone.value.length); };
zone.addEventListener('input', maj); maj();
ch.appendChild(zone);
corps.appendChild(ch);
GN.feuille({
titre: 'Objectif', largeur: 600, contenu: corps,
boutons: [{ texte: 'Annuler' }, { texte: 'Enregistrer', genre: 'principal', action: function (f) { demander('inter.note', { texte: zone.value }); f.fermer(); } }]
});
GN.focus(zone);
}
function feuilleDecompte() {
var corps = el('div', 'it-f');
var f;
var choix = el('div', 'it-durees');
[10, 30, 60].forEach(function (s) {
var b = el('button', 'it-duree', [el('b', 'chiffres', String(s)), el('span', '', 'secondes')]);
b.addEventListener('click', function () { demander('inter.decompte', { s: s }); f.fermer(); });
choix.appendChild(b);
});
corps.appendChild(choix);
var ch = el('label', 'champ it-autre');
ch.appendChild(el('div', 'etiquette', el('span', '', 'Autre durée, de 5 à 300 secondes')));
var champ = el('input');
champ.type = 'text'; champ.maxLength = 3; champ.placeholder = '45'; champ.setAttribute('inputmode', 'numeric');
ch.appendChild(champ);
corps.appendChild(ch);
f = GN.feuille({
titre: 'Lancer le décompte', sous: 'Chaque agent en service le voit à l\'écran, arme en main.', largeur: 560, contenu: corps,
boutons: [{ texte: 'Annuler' }, {
texte: 'Lancer', genre: 'principal', action: function (ff) {
var s = parseInt(champ.value, 10);
if (!(s >= 5 && s <= 300)) { ff.erreur('Écris une durée de 5 à 300 secondes, ou touche 10, 30 ou 60.'); ch.classList.add('erreur'); return; }
demander('inter.decompte', { s: s }); ff.fermer();
}
}]
});
}
function feuilleAssaut() {
GN.feuille({
titre: 'Donner l\'assaut maintenant ?', sous: 'Sans décompte : « ASSAUT » s\'affiche tout de suite chez tous les agents.', largeur: 520,
boutons: [{ texte: 'Annuler' }, { texte: 'Assaut', genre: 'danger', action: function (f) { demander('inter.assaut', {}); f.fermer(); } }]
});
}
function feuilleTerminer() {
GN.feuille({
titre: 'Terminer l\'intervention ?', sous: 'Le plan disparaît de toutes les tablettes.', largeur: 520,
boutons: [{ texte: 'Annuler' }, { texte: 'Terminer', genre: 'danger', action: function (f) { demander('inter.terminer', {}); f.fermer(); } }]
});
}
function feuilleChef() {
var corps = el('div', 'it-f');
var f, n = 0;
Object.keys(inter.agents || {}).forEach(function (sid) {
var a = inter.agents[sid];
if (sid === moi().sid || !PEUT_DIRIGER[a.unite]) return;
n++;
var b = el('button', 'cellule');
b.appendChild(GN.portrait(a.nom, true));
var c = el('div', 'corps');
c.appendChild(el('div', 'ligne-1', a.code ? a.code : a.nom));
c.appendChild(el('div', 'ligne-2', (GN.unites[a.unite] || '') + ' · ' + (a.code ? a.nom : a.grade)));
b.appendChild(c);
b.addEventListener('click', function () { demander('inter.chef', { sid: sid }); f.fermer(); });
corps.appendChild(b);
});
if (!n) corps.appendChild(el('div', 'it-rien', 'Aucun autre agent en service ne peut diriger une intervention.'));
f = GN.feuille({ titre: 'Passer la main', sous: 'Le nouveau chef modifie le plan et donne l\'assaut.', largeur: 520, contenu: corps, boutons: [{ texte: 'Annuler' }] });
}
function feuilleAutres() {
var corps = el('div', 'it-f');
var f;
var main = el('button', 'cellule');
main.appendChild(el('div', 'it-vignette', icone('personne')));
main.appendChild(el('div', 'corps', [el('div', 'ligne-1', 'Passer la main'), el('div', 'ligne-2', 'Un autre agent devient le chef de l\'intervention.')]));
main.addEventListener('click', function () { f.fermer(); feuilleChef(); });
var fin = el('button', 'cellule');
fin.appendChild(el('div', 'it-vignette alerte', icone('croix')));
fin.appendChild(el('div', 'corps', [el('div', 'ligne-1', 'Terminer l\'intervention'), el('div', 'ligne-2', 'Le plan disparaît de toutes les tablettes.')]));
fin.addEventListener('click', function () { f.fermer(); feuilleTerminer(); });
corps.appendChild(main); corps.appendChild(fin);
f = GN.feuille({ titre: 'Intervention', largeur: 520, contenu: corps, boutons: [{ texte: 'Fermer' }] });
}
function dessinerPlan() {
var p = e.plan;
var vide = montre === null;
p.classList.toggle('plein', vide || etatPlan === 'absent' || etatPlan === 'erreur');
vider(e.dessus);
if (vide) {
var proches = lieux ? liste(lieux.proches) : [];
var auPoste = !!(lieux && lieux.tous);
e.dessus.appendChild(el('div', 'etat-vide', [
el('div', 'rond', icone('batiment')),
el('h3', '', auPoste || proches.length ? 'Choisis un bâtiment' : 'Aucun bâtiment à proximité'),
el('p', '', auPoste ? 'Son plan en 3D s\'ouvre ici : extérieur, étages, entrées.' : (proches.length ? 'Son plan en 3D s\'ouvre ici.' : 'Approche-toi d\'un bâtiment pour voir son plan. Au commissariat, toute la liste est ouverte.'))
]));
return;
}
if (etatPlan === 'absent') {
e.dessus.appendChild(el('div', 'etat-vide', [
el('div', 'rond', icone('batiment')), el('h3', '', 'Plan indisponible'),
el('p', '', 'Ce bâtiment n\'existe pas sur cette version de la carte.')
]));
return;
}
if (etatPlan === 'erreur') {
var er = el('div', 'etat-vide', [el('div', 'rond', icone('alerte')), el('h3', '', 'Le plan n\'a pas pu être chargé'), el('p', '', messagePlan || 'Réessaie dans un instant.')]);
var b = el('button', 'bouton', 'Réessayer');
b.addEventListener('click', function () { var bat = montre; montre = null; montrer(bat, !!inter); dessinerPlan(); });
er.appendChild(b);
e.dessus.appendChild(er);
return;
}
var nom = (plan && plan.nom) || (inter && inter.batNom) || GN.nomBatiment(montre) || '';
var titre = el('div', 'it-titre');
titre.appendChild(el('div', 'it-titre-nom', nom));
var sous = [];
if (plan && plan.quartier) sous.push(plan.quartier);
if (plan) {
var nb = liste(plan.entrees).filter(entreeVisible).length;
if (etage !== 0) sous.push(nomEtage(etage));
if (nb || etage === 0) sous.push(fmt.pluriel(nb, etage === 0 ? 'entrée' : 'porte', etage === 0 ? 'entrées' : 'portes'));
}
if (!inter) sous.push('repérage');
titre.appendChild(el('div', 'it-titre-sous', sous.join(' · ')));
e.dessus.appendChild(titre);
var outils = el('div', 'it-outils');
var centrer = el('button', 'it-rond', icone('cible'));
centrer.setAttribute('aria-label', 'Recentrer la vue');
centrer.addEventListener('click', function () { GN.scene('recentrer', {}); GN.son('clic'); });
outils.appendChild(centrer);
e.dessus.appendChild(outils);
if (etatPlan === 'charge') {
e.dessus.appendChild(el('div', 'it-charge', [icone('batiment'), el('span', '', 'Chargement du plan')]));
}
var et = plan ? liste(plan.etages) : [];
if (et.length) {
var pile = el('div', 'it-etages');
var ext = el('button', etage === 0 ? 'actif' : '', 'Extérieur');
ext.addEventListener('click', function () { poserEtage(0); });
pile.appendChild(ext);
pile.appendChild(el('span', 'it-etages-filet'));
et.slice().reverse().forEach(function (x) {
var b = el('button', etage === x.n ? 'actif' : '', x.nom);
b.addEventListener('click', function () { poserEtage(x.n); });
pile.appendChild(b);
});
e.dessus.appendChild(pile);
}
if (outil === 'point') {
var band = el('div', 'it-bandeau');
band.appendChild(el('span', '', 'Touche le sol sur le plan pour poser la colonne'));
var ann = el('button', 'bouton petit', 'Annuler');
ann.addEventListener('click', function () { poserOutil(null); });
band.appendChild(ann);
e.dessus.appendChild(band);
} else {
e.dessus.appendChild(el('div', 'it-aide', 'Glisser : tourner · Molette : zoom · Clic droit : déplacer'));
}
if (!inter && moi().peutPreparer && etatPlan !== 'charge') {
var cta = el('button', 'bouton principal it-preparer', [icone('cible'), 'Préparer une intervention ici']);
cta.addEventListener('click', function () { demander('inter.creer', { bat: montre }); });
e.dessus.appendChild(cta);
}
}
function dessinerGauche() {
if (!racine) return;
if (inter) dessinerInter(); else dessinerListe();
}
function dessiner() { dessinerGauche(); dessinerPlan(); }
function poserInter(d) {
var avant = inter;
inter = (d && d.id !== undefined && d.bat) ? d : null;
if (!racine) return;
if (inter) {
var am = affectation(moi().sid), mc = am ? am.colonne.id : null;
if (!avant || avant.id !== inter.id) {
choisi = null; outil = null; colonne = null; places = {};
GN.fermerFeuilles();
aSuivre = true;
} else if (mc !== null && mc !== maColonne) {
aSuivre = true;               
}
maColonne = mc;
if (montre !== inter.bat || !avant) montrer(inter.bat, true);
if (estChef()) {
if (!colonneParId(colonne)) { var c = colonnes(); choisirColonne(c.length ? c[0].id : null); }
} else if (colonne !== null) {
choisirColonne(null);
}
if (outil && (!estChef() || inter.etat !== 'preparation')) poserOutil(null);
suivreLaMienne();
} else if (avant) {
GN.fermerFeuilles();
outil = null; colonne = null; places = {}; aSuivre = false; maColonne = null;
GN.dire('L\'intervention est terminée.', 'ok');
cacher();
GN.scene('liste', { suivi: true });
}
dessiner();
}
function surClic(d) {
if (!d) return;
if (!inter) {
if (d.entree) GN.scene('viser', { entree: d.entree });
return;
}
var chef = estChef();
if (d.agent) {
var a = affectation(d.agent);
if (chef && a) feuilleMembre(a.colonne, { sid: d.agent, role: a.role }, a.rang);
else GN.scene('viser', { sid: d.agent });
return;
}
if (d.entree) {
var deja = null;
colonnes().forEach(function (c) { if (c.entree === d.entree) deja = c; });
if (deja) {
if (chef) { choisirColonne(deja.id); dessinerGauche(); }
GN.scene('viser', { entree: d.entree });
} else if (chef && inter.etat === 'preparation') {
if (colonnes().length >= COLONNES_MAX) { GN.dire(COLONNES_MAX + ' colonnes au plus.', 'erreur'); return; }
ajouterColonne({ entree: d.entree });
} else {
GN.scene('viser', { entree: d.entree });
}
return;
}
if (d.sol && chef && outil === 'point') {
poserOutil(null);
ajouterColonne({ point: d.sol });
}
}
var molette = 0, moletteT = null;
function brancherZone(z) {
z.addEventListener('mousedown', function (ev) {
GN.scene('pointeur', { t: 'bas', b: ev.button });
ev.preventDefault();
});
var dedans = false;
z.addEventListener('mouseenter', function () { dedans = true; GN.scene('pointeur', { t: 'entre' }); });
z.addEventListener('mouseleave', function () { dedans = false; GN.scene('pointeur', { t: 'sort' }); });
z.addEventListener('mousemove', function () { if (!dedans) { dedans = true; GN.scene('pointeur', { t: 'entre' }); } });
z.addEventListener('contextmenu', function (ev) { ev.preventDefault(); });
z.addEventListener('wheel', function (ev) {
ev.preventDefault();
molette += ev.deltaY < 0 ? 1 : -1;
if (moletteT) return;
moletteT = setTimeout(function () {
moletteT = null;
if (molette) GN.scene('molette', { d: molette });
molette = 0;
}, 40);
});
}
GN.appli('inter', {
titre: 'Intervention', court: 'Intervention', ordre: 2, transparente: true,
ouvrir: function (racineEl) {
racine = racineEl;
lieux = null; choisi = null; plan = null; etatPlan = 'rien'; etage = 0; colonne = null; outil = null; places = {}; q = ''; montre = null; occupe = false;
aSuivre = false; maColonne = null;
var page = el('div', 'it-page');
e.gauche = el('div', 'colonne-liste it-gauche');
e.plan = el('div', 'it-plan plein');
e.zone = el('div', 'it-zone');
e.zone.style.left = (ZONE.x - COLONNE_L) + 'px'; e.zone.style.top = ZONE.y + 'px';
e.zone.style.width = ZONE.w + 'px'; e.zone.style.height = ZONE.h + 'px';
e.dessus = el('div', 'it-dessus');
e.dessus.style.left = e.zone.style.left; e.dessus.style.top = e.zone.style.top;
e.dessus.style.width = e.zone.style.width; e.dessus.style.height = e.zone.style.height;
brancherZone(e.zone);
e.plan.appendChild(e.zone); e.plan.appendChild(e.dessus);
page.appendChild(e.gauche); page.appendChild(e.plan);
racine.appendChild(page);
inter = null;
if (GN.inter) poserInter(GN.inter);
else { GN.scene('liste', { suivi: true }); dessiner(); }
},
fermer: function () {
racine = null; e = {};
clearTimeout(moletteT); moletteT = null; molette = 0;
montre = null;
GN.scene('liste', { suivi: false });
GN.scene('cacher', {});
},
evenement: function (nom, d) {
if (!racine) return;
if (nom === 'inter') poserInter(d);
else if (nom === 'moi') dessiner();
else if (nom === 'scene.liste') {
lieux = d || {};
lieux.pret = lieux.pret !== false;
if (!inter) {
var proches = liste(lieux.proches);
if (choisi === null && proches.length) { choisi = proches[0].id; montrer(choisi, false); }
dessiner();
}
} else if (nom === 'scene.pret') {
if (d && d.bat === montre) { plan = d; suivreLaMienne(); dessiner(); }
} else if (nom === 'scene.etat') {
if (d && d.bat === montre) {
etatPlan = d.etat; messagePlan = d.message || '';
if (etatPlan === 'absent' || etatPlan === 'erreur') GN.scene('cacher', {});
dessinerPlan();
}
} else if (nom === 'scene.clic') surClic(d);
else if (nom === 'scene.places') { places = (d && d.places) || {}; if (inter) dessinerGauche(); }
else if (nom === 'visible') {
if (montre !== null && etatPlan !== 'absent' && etatPlan !== 'erreur') montrer(montre, !!inter);
if (!inter) GN.scene('liste', { suivi: true });
} else if (nom === 'cachee') {
GN.scene('liste', { suivi: false });
GN.scene('cacher', {});
}
},
echap: function () {
if (outil) { poserOutil(null); return true; }
return false;
}
});
})();
(function () {
'use strict';
var GN = window.GN, el = GN.el, vider = GN.vider, liste = GN.liste, icone = GN.icone, fmt = GN.fmt;
var racine = null, e = {}, avis = [], erreur = null, charge = false, num = 0, minuterie = null, empreinte = '';
var ETATS = { cellule: 'En cellule', recherche: 'Déjà recherché', mort: 'À terre' };
var DETAIL_MAX = 60;
function recevoir(d) {
if (d && d.maintenant) GN.decalage = d.maintenant - GN.maintenant().getTime() / 1000;
avis = liste(d && d.avis); GN.avis = avis; erreur = null; charge = true;
dessiner(false);
}
function charger() {
var moi = ++num;
GN.demander('avis.liste').then(function (d) { if (moi === num && racine) recevoir(d); },
function (err) { if (moi !== num || !racine) return; if (!charge) { erreur = String(err); charge = true; dessiner(true); } });
}
function reste(a) {
var t = GN.heureServeur();
return a.fin && a.fin > t ? 'encore ' + fmt.reste(a.fin - t) : '';
}
function dessiner(force) {
if (!racine) return;
var emp = JSON.stringify([erreur, charge, avis.map(function (a) { return [a.sid, a.nom, a.motif, a.par, re]====]

