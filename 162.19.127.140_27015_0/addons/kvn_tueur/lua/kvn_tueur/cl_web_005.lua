-- oink.industries
-- lua source: addons/kvn_tueur/lua/kvn_tueur/cl_web_005.lua

KvnTueur = KvnTueur or {}
KvnTueur.Web = KvnTueur.Web or {}
KvnTueur.Web[5] = [====[
 && nb.n) {
marque = el('span', 'marque-nb ' + (nb.couleur || 'glacier') + ((marquesAvant[nom] || 0) < nb.n ? ' arrive anim' : ''), nb.n > 9 ? '9+' : String(nb.n));
}
marquesAvant[nom] = nb ? nb.n || 0 : 0;
var b = bouton('onglet' + (nom === courant ? ' actif' : ''), [KTT.icone(d.icone), el('span', '', d.titre), marque], function () { KTT.navigue = true; KTT.aller(nom); });
b.setAttribute('data-section', nom);
b.setAttribute('role', 'tab');
nav.appendChild(b);
});
}
KTT.dessinerCote = dessinerOnglets;
KTT.eclatOnglet = function (nom) {
var b = document.querySelector('.onglet[data-section="' + nom + '"]');
if (!b) return;
b.classList.remove('eclat');
void b.offsetWidth;
b.classList.add('eclat', 'anim');
setTimeout(function () { b.classList.remove('eclat'); }, 800);
};
function racine(nom) {
var r = document.getElementById('vue-' + nom);
if (!r) {
r = el('section', 'vue');
r.id = 'vue-' + nom;
document.getElementById('vues').appendChild(r);
}
return r;
}
KTT.aller = function (nom, opts) {
if (!ecrans[nom]) return;
fermerTout();
var ancien = courant;
if (ancien && ancien !== nom && ecrans[ancien].sortir) { try { ecrans[ancien].sortir(); } catch (e) { console.log(e); } }
courant = nom;
var l = document.querySelectorAll('.vue');
for (var i = 0; i < l.length; i++) l[i].classList.remove('active', 'entree');
var r = racine(nom);
var d = ecrans[nom];
r.classList.add('active');            
if (d.entrer) d.entrer(opts || {});
dessiner(nom, true);
if (ancien !== nom) { void r.offsetWidth; r.classList.add('entree'); }
dessinerOnglets(false);
};
var enRetard = false;
function champActif() { var a = document.activeElement; return !!a && (a.tagName === 'INPUT' || a.tagName === 'TEXTAREA'); }
function dessiner(nom, force) {
var d = ecrans[nom];
var sig = d.signature ? d.signature() : null;
if (!force && sig !== null && sig === d._sig) return;
var r = racine(nom);
if (!force && champActif() && r.contains(document.activeElement)) { enRetard = true; return; }
if (!force && (appui || r.querySelector('.attente, [data-arme]'))) { enRetard = true; return; }
d._sig = sig;
var places = {}, l = r.querySelectorAll('[data-defile]'), i;
for (i = 0; i < l.length; i++) places[l[i].getAttribute('data-defile')] = l[i].scrollTop;
vider(r);
try { d.rendre(r); } catch (e) { console.log('[tablette] ' + nom + ' : ' + (e && e.stack || e)); }
l = r.querySelectorAll('[data-defile]');
for (i = 0; i < l.length; i++) {
var k = l[i].getAttribute('data-defile');
if (places[k] !== undefined) l[i].scrollTop = places[k];
}
tic(true);
}
KTT.redessiner = function () { if (courant) dessiner(courant, true); };
var rafraichirPrevu = false;
KTT.rafraichir = function () {
if (rafraichirPrevu) return;
rafraichirPrevu = true;
setTimeout(function () {
rafraichirPrevu = false;
if (appui) { enRetard = true; return; }
dessinerOnglets(false);
if (courant) dessiner(courant, false);
var f = feuilles.length && feuilles[feuilles.length - 1];
if (f && f.maj) { try { f.maj(); } catch (e) { console.log(e); } }
}, 0);
};
var feuilles = [];
KTT.feuille = function (opts) {
var f = el('div', 'feuille' + (opts.classe ? ' ' + opts.classe : '') + (opts.fermable === false ? ' sans-croix' : ''));
f.setAttribute('role', 'dialog');
var obj = { el: f, maj: opts.maj || null, leger: !!opts.ancre, fermer: function () { fermerFeuille(obj); } };
if (opts.fermable !== false) f.appendChild(bouton('fermer', KTT.icone('croix'), function () { obj.fermer(); }, 'Fermer'));
if (opts.titre) f.appendChild(el('h2', '', opts.titre));
if (opts.sous) f.appendChild(el('p', 'f-sous', opts.sous));
if (opts.contenu) ajouter(f, opts.contenu(obj));
obj.surFermeture = opts.surFermeture || null;
document.getElementById('feuilles').appendChild(f);
if (opts.ancre) ancrer(f, opts.ancre);
feuilles.push(obj);
majVoile();
return obj;
};
function ancrer(f, b) {
var x = 0, y = 0, e = b, ecran = document.getElementById('ecran');
while (e && e !== ecran) { x += e.offsetLeft; y += e.offsetTop; e = e.offsetParent; }
f.classList.add('ancree');
f.style.right = Math.round(1320 - x - b.offsetWidth) + 'px';
f.style.bottom = Math.round(880 - y + 8) + 'px';
}
function majVoile() {
var v = document.getElementById('voile'), haut = feuilles[feuilles.length - 1];
v.classList.toggle('ouvert', !!haut);
v.classList.toggle('leger', !!(haut && haut.leger));
}
function fermerFeuille(obj) {
var i = feuilles.indexOf(obj);
if (i < 0) return;
feuilles.splice(i, 1);
var f = obj.el;
if (f.contains(document.activeElement)) document.activeElement.blur();
majVoile();
if (obj.surFermeture) { try { obj.surFermeture(); } catch (e) { console.log(e); } }
if (!f.parentNode) return;
if (document.getElementById('ecran').classList.contains('fige')) { f.parentNode.removeChild(f); return; }
var parti = false;
var retirer = function () { if (!parti) { parti = true; if (f.parentNode) f.parentNode.removeChild(f); } };
f.addEventListener('animationend', function (e) { if (e.target === f) retirer(); });
f.classList.add('sort');
setTimeout(retirer, 220);
}
function fermerTout() { while (feuilles.length) fermerFeuille(feuilles[feuilles.length - 1]); }
KTT.fermerFeuilles = fermerTout;
KTT.pied = function (elements) { return el('div', 'f-pied', elements); };
KTT.confirmer = function (titre, sous, libelle, danger, faire) {
KTT.feuille({
titre: titre, sous: sous, fermable: false,
contenu: function (f) {
var ok = bouton('btn ' + (danger ? 'rouge' : 'plein'), libelle, function (b) { faire(b, f); });
return KTT.pied([bouton('btn texte', 'Annuler', function () { f.fermer(); }), ok]);
}
});
};
var avisT = null;
function dansEcran(x) {
var e = document.getElementById('ecran').getBoundingClientRect(), r = x.getBoundingClientRect(), k = (e.height || 880) / 880;
return { g: (r.left - e.left) / k, h: (r.top - e.top) / k, l: r.width / k, b: (r.bottom - e.top) / k };
}
KTT.avis = function (message, genre) {
var a = document.getElementById('avis');
vider(a);
var cl = genre === 'erreur' ? 'erreur' : (genre === 'gps' || genre === 'info' ? 'info' : '');
var haut = feuilles.length ? feuilles[feuilles.length - 1].el : null;
var vue = !haut && courant ? document.getElementById('vue-' + courant) : null;
var rangee = vue ? vue.querySelector('[data-avis]') : null;
a.style.left = ''; a.style.bottom = '';
if (haut && dansEcran(haut).b > 800) cl += ' haut';
else if (rangee && rangee.offsetParent !== null) {
var z = dansEcran(rangee);
a.style.left = Math.round(z.g + z.l / 2) + 'px';
a.style.bottom = Math.round(880 - z.h + 12) + 'px';
} else if (!haut && courant === 'terrain') cl += ' terrain';
a.className = cl;
a.appendChild(KTT.icone(genre === 'erreur' ? 'alerte' : (genre === 'gps' ? 'gps' : (genre === 'info' ? 'info' : 'coche'))));
a.appendChild(el('span', '', String(message || '')));
void a.offsetWidth;
a.classList.add('vu');
clearTimeout(avisT);
avisT = setTimeout(function () { a.classList.remove('vu'); }, genre === 'erreur' ? 4200 : 2600);
};
var clavierDemande = false, champVoulu = null, repriseJeu = false;
function estChamp(e) { return !!e && (e.tagName === 'INPUT' || e.tagName === 'TEXTAREA'); }
function demanderClavier(champ) {
champVoulu = champ;
if (!clavierDemande) { clavierDemande = true; appel('clavier', [true]); }
setTimeout(function () { if (champVoulu && document.body.contains(champVoulu) && document.activeElement !== champVoulu) champVoulu.focus(); }, 30);
}
KTT.focus = demanderClavier;
function rendreClavier() {
champVoulu = null;
if (!clavierDemande) return;
clavierDemande = false;
if (!repriseJeu) appel('clavier', [false]);
}
function clavierDuJeu(actif) {
if (actif) {
clavierDemande = true;
if (champVoulu && document.body.contains(champVoulu)) champVoulu.focus();
return;
}
clavierDemande = false; champVoulu = null;
repriseJeu = true;
if (estChamp(document.activeElement)) document.activeElement.blur();
repriseJeu = false;
fin();
}
function fin() {
if (enRetard && !champActif()) { enRetard = false; KTT.rafraichir(); }
}
var appui = 0;
function relacher() { if (!appui) return; appui = 0; if (enRetard) { enRetard = false; KTT.rafraichir(); } }
document.addEventListener('mousedown', function (e) {
if (e.button === 0) {
var t = appui = Date.now();
setTimeout(function () { if (appui === t) relacher(); }, 1500);
}
if (estChamp(e.target)) demanderClavier(e.target);
else if (estChamp(document.activeElement)) {
if (e.target.closest && e.target.closest('.garde-champ')) e.preventDefault();
else document.activeElement.blur();
}
}, true);
window.addEventListener('mouseup', relacher, true);
document.addEventListener('focusout', function (e) {
if (!estChamp(e.target)) return;
setTimeout(function () { if (!estChamp(document.activeElement)) { rendreClavier(); fin(); } }, 40);
}, true);
document.addEventListener('contextmenu', function (e) { e.preventDefault(); });
document.addEventListener('dragstart', function (e) { e.preventDefault(); });
document.addEventListener('click', function () { var a = document.activeElement; if (a && a.tagName === 'BUTTON') a.blur(); });
document.addEventListener('keydown', function (e) {
if ((e.key === 'Escape' || e.keyCode === 27) && feuilles.length && !e.repeat) { e.preventDefault(); feuilles[feuilles.length - 1].fermer(); }
}, true);
document.getElementById('voile').addEventListener('click', function () { if (feuilles.length) feuilles[feuilles.length - 1].fermer(); });
function tic(seul) {
var t = KTT.maintenant();
var l = document.querySelectorAll('#ecran [data-fin]');
for (var i = 0; i < l.length; i++) {
var e = l[i];
if (e.offsetParent === null && !seul) continue;
var reste = nombre(e.getAttribute('data-fin')) - t;
var avant = e.getAttribute('data-avant') || '', apres = e.getAttribute('data-apres') || '';
var s = reste > 0 ? avant + KTT.rebours(reste) + apres : (e.getAttribute('data-fini') || 'Terminé');
texte(e, s);
var r = nombre(e.getAttribute('data-rouge'), 0);
if (r) {
var rouge = reste <= r;
e.classList.toggle('c-rouge', rouge);
var pu = e.parentNode;
if (pu && pu.classList && pu.classList.contains('puce')) pu.classList.toggle('rouge', rouge);
var u = e.closest ? e.closest('[data-urgence]') : null;
if (u) u.classList.toggle('urgent', rouge);
}
}
if (!seul) majBarre();
}
KTT.tic = tic;
KTT.compte = function (fin, o) {
o = o || {};
var e = el(o.balise || 'span', 'chiffres' + (o.classes ? ' ' + o.classes : ''));
e.setAttribute('data-fin', String(nombre(fin)));
if (o.avant) e.setAttribute('data-avant', o.avant);
if (o.apres) e.setAttribute('data-apres', o.apres);
if (o.fini) e.setAttribute('data-fini', o.fini);
if (o.rouge) e.setAttribute('data-rouge', String(o.rouge));
var reste = nombre(fin) - KTT.maintenant();
e.textContent = reste > 0 ? (o.avant || '') + KTT.rebours(reste) + (o.apres || '') : (o.fini || 'Terminé');
if (o.rouge && reste <= o.rouge) e.classList.add('c-rouge');
return e;
};
var carteVoulue = null;
KTT.carteVisible = function (oui) {
oui = !!oui;
if (carteVoulue === oui) return;
carteVoulue = oui;
appel('carteVisible', [oui]);
};
function init() {
var pile = document.getElementById('barre-pile');
pile.innerHTML = PILE;
dessinerOnglets(true);
majBarre();
KTT.aller(ordre[0] || 'contrats');
setInterval(function () { tic(false); }, 1000);
}
KTT.demarrer = init;
})();
(function () {
'use strict';
var KTT = window.KTT, el = KTT.el, bouton = KTT.bouton, icone = KTT.icone, nombre = KTT.nombre;
var choix = null;
var prise = null, sigPrise = null, derniere = null;
var CONDITIONS = {
blanche: { nom: "À l'arme blanche", aide: 'Lame, mise à mort ou poison.', icone: 'lame', court: 'Arme blanche' },
discret: { nom: 'Sans témoin', aide: "Personne d'autre à moins de 15 m.", icone: 'oeilBarre', court: 'Sans témoin' },
public: { nom: 'En public', aide: 'Au moins trois personnes à moins de 20 m.', icone: 'foule', court: 'En public' },
distance: { nom: 'De loin', aide: 'Un tir à plus de 100 m.', icone: 'viseur', court: 'De loin' }
};
KTT.condition = function (id) {
var d = CONDITIONS[id] || { nom: String(id || 'Condition'), aide: '', icone: 'info', court: String(id || 'Condition') };
var r = { nom: d.nom, aide: d.aide, icone: d.icone, court: d.court };
KTT.liste(KTT.regle('conditions', null)).forEach(function (x) {
if (x && x.id === id) { if (x.nom) r.nom = String(x.nom); if (x.aide !== undefined && x.aide !== null) r.aide = String(x.aide); }
});
return r;
};
function acceptesMax() { return nombre(KTT.regle('acceptesMax', 2), 2); }
function groupes() {
var g = { encours: [], offre: [], ouvert: [] };
KTT.contrats().forEach(function (c) {
var k = KTT.genre(c);
if (prise !== null && String(c.id) === String(prise)) k = 'ouvert';     
g[k === 'negocie' ? 'ouvert' : k].push(c);
});
g.encours.sort(function (a, b) { return KTT.finContrat(a) - KTT.finContrat(b); });
g.offre.sort(function (a, b) { return nombre(b.cree) - nombre(a.cree); });
g.ouvert.sort(function (a, b) {
var ra = a.reserve ? 1 : 0, rb = b.reserve ? 1 : 0;
if (ra !== rb) return rb - ra;
var na = KTT.genre(a) === 'negocie' ? 1 : 0, nb = KTT.genre(b) === 'negocie' ? 1 : 0;
if (na !== nb) return na - nb;
return nombre(b.cree) - nombre(a.cree);
});
return g;
}
KTT.groupesContrats = groupes;
function places(g) {
var tenus = g.encours.filter(function (x) { return !x.pnj; }).length;
var offres = g.offre.filter(function (x) { return !x.pnj; }).length;
return { accepter: tenus < acceptesMax(), offrir: tenus + offres < acceptesMax() };
}
function nouveaux() {
var n = 0;
KTT.contrats().forEach(function (c) { if (KTT.genre(c) === 'ouvert' && !KTT.vus[c.id]) n++; });
return n;
}
function filIci(c) { var g = KTT.genre(c); return !c.pnj && ((g === 'ouvert' && c.reserve) || g === 'offre'); }
function nonLus() {
var n = 0;
KTT.contrats().forEach(function (c) { if (filIci(c)) n += nombre(c.nonLus); });
return n;
}
function clientAEcrit(c) { return KTT.liste(c.messages).some(function (m) { return m && m.de === 'lui'; }); }
KTT.deuxTemps = function (classes, libelle, confirmation, faire) {
var arme = null;
var b = bouton(classes, libelle, function () {
if (!arme) {
KTT.vider(b);
KTT.ajouter(b, confirmation);
b.classList.add('danger');
b.setAttribute('data-arme', '');
arme = setTimeout(function () {
arme = null;
KTT.vider(b); KTT.ajouter(b, libelle); b.classList.remove('danger'); b.removeAttribute('data-arme');
KTT.rafraichir();
}, 3000);
return;
}
clearTimeout(arme); arme = null;
b.removeAttribute('data-arme');
faire(b);
});
return b;
};
KTT.ligneMetier = function (c) {
var l = el('div', 'presence');
if (c.cible && c.cible.metier) { l.appendChild(el('span', '', c.cible.metier)); l.appendChild(el('span', 'sep', '·')); }
var en = !!(c.cible && c.cible.enLigne);
l.appendChild(el('i', 'point ' + (en ? 'menthe' : 'eteint')));
l.appendChild(el('span', en ? 'c-menthe' : '', c.pnj ? (en ? 'Dans la ville' : 'Introuvable') : (en ? 'En ligne' : 'Hors ligne')));
return l;
};
KTT.blocsClient = function (c, racine) {
var vide = true;
[['Description', c.description], ['Raison', c.raison], ['Informations', c.infos]].forEach(function (b) {
if (!b[1]) return;
vide = false;
racine.appendChild(el('div', 'texte-client', [el('div', 'tc-lab', c.pnj && b[0] === 'Description' ? 'Qui il est' : b[0]), el('p', '', String(b[1]))]));
});
if (c.message) {
vide = false;
racine.appendChild(el('div', 'texte-client', [el('div', 'tc-lab', 'Mot pour sa carte de visite'), el('p', 'mot-carte', '« ' + String(c.message) + ' »')]));
}
return vide;
};
KTT.ouvrirTextes = function (id) {
var c = KTT.contrat(id);
if (!c) return;
KTT.feuille({
classe: 'large',
contenu: function () {
var corps = el('div', 'f-corps defile');
corps.appendChild(el('h2', 'serif', (c.cible && c.cible.nom) || 'Le contrat'));
corps.appendChild(el('p', 'f-sous', c.pnj ? 'Dossier de la maison' : (c.anonyme ? 'Écrit par un client anonyme' : 'Écrit par ' + KTT.nomClient(c))));
var conds = KTT.liste(c.conditions);
if (conds.length) {
var lc = el('div', 'conditions');
conds.forEach(function (x) {
var def = KTT.condition(x.id);
lc.appendChild(el('div', 'condition', [icone(def.icone), el('div', '', [el('div', '', def.nom), def.aide ? el('div', 'c-aide', def.aide) : null]), el('span', 'c-bonus', '+ ' + KTT.dollars(x.bonus))]));
});
corps.appendChild(lc);
}
if (KTT.blocsClient(c, corps)) corps.appendChild(el('p', 'vide-ligne', "Le client n'a rien écrit."));
return corps;
}
});
};
function ligne(c) {
var g = KTT.genre(c);
var b = bouton('ligne' + (String(c.id) === String(choix) ? ' choisie' : '') + (g === 'negocie' ? ' terne' : '') + (KTT.arrivees[c.id] ? ' arrivee anim' : ''), null, function () {
choix = c.id;
if (!KTT.vus[c.id]) { KTT.vus[c.id] = true; KTT.rafraichir(); }
KTT.redessiner();
});
delete KTT.arrivees[c.id];
if ((g === 'ouvert' && !KTT.vus[c.id]) || (filIci(c) && nombre(c.nonLus) > 0)) b.appendChild(el('i', 'point glacier neuf'));
b.appendChild(KTT.portrait(c.cible, 'p48', false));
b.appendChild(el('div', 'l-texte', [el('div', 'l-nom coupe', (c.cible && c.cible.nom) || 'Cible inconnue'),
el('div', 'l-sous coupe', g === 'offre' ? 'Ton offre' : (g === 'negocie' ? 'En négociation' : ((c.cible && c.cible.metier) || KTT.nomClient(c))))]));
var d = el('div', 'l-droite');
d.appendChild(el('div', 'l-prix', KTT.dollars(g === 'offre' ? c.monOffre.montant : c.mise)));
d.appendChild(KTT.compte(KTT.finContrat(c), { classes: 'l-temps', fini: 'expiré', rouge: 900, balise: 'div' }));
b.appendChild(d);
return b;
}
function taillePrix(texte) {
var n = texte.length;
if (n <= 10) return '';
if (n <= 11) return ' l11';
if (n <= 12) return ' l12';
if (n <= 14) return ' l13';
return ' l15';
}
function offre(c, g) {
var genre = KTT.genre(c);
var pris = prise !== null && String(prise) === String(c.id);
var pl = places(g);
var o = el('div', 'offre verre' + (genre === 'ouvert' && pl.accepter && !pris ? ' prenable' : ''));
var haut = el('div', 'offre-haut');
haut.appendChild(KTT.portrait(c.cible, 'p-offre', false));
var t = el('div', 'o-texte');
var sur = el('div', 'surtitre');
if (genre === 'offre') sur.appendChild(el('span', 'c-glacier', 'Ton offre attend la réponse du client'));
else if (genre === 'negocie') sur.appendChild(document.createTextNode('Un autre tueur négocie ce contrat'));
else if (c.pnj) sur.appendChild(document.createTextNode('Dossier de la maison'));
else if (c.reserve) sur.appendChild(el('span', 'c-glacier', 'Réservé pour toi'));
else sur.appendChild(document.createTextNode(c.anonyme ? 'Commande anonyme' : 'Commande de ' + KTT.nomClient(c)));
t.appendChild(sur);
t.appendChild(el('h2', 'nom', (c.cible && c.cible.nom) || 'Cible inconnue'));
t.appendChild(KTT.ligneMetier(c));
var prix = KTT.dollars(genre === 'offre' ? c.monOffre.montant : c.mise);
t.appendChild(el('div', 'prix-or' + taillePrix(prix), prix));
t.appendChild(el('div', 'prix-sous', genre === 'offre' ? 'Mise du client : ' + KTT.dollars(c.mise) : (nombre(c.bonus) > 0 ? '+ ' + KTT.dollars(c.bonus) + ' de bonus possible' : (c.pnj ? 'Payé par la ville' : 'Payé à la seconde où il tombe'))));
haut.appendChild(t);
o.appendChild(haut);
var puces = el('div', 'puces');
puces.appendChild(el('span', 'puce', [icone('horloge'), el('b', '', KTT.duree(nombre(c.delai) || 3600)), 'pour agir']));
var exp = KTT.finContrat(c) - KTT.maintenant();
puces.appendChild(el('span', 'puce' + (exp < 900 ? ' rouge' : ''), ['Expire dans', KTT.compte(KTT.finContrat(c), { balise: 'b', fini: 'peu', rouge: 900 })]));
KTT.liste(c.conditions).forEach(function (x) {
var def = KTT.condition(x.id);
puces.appendChild(el('span', 'puce or', [icone(def.icone), def.court, el('b', '', '+ ' + KTT.dollars(x.bonus))]));
});
o.appendChild(puces);
var resume = c.description || c.raison || c.infos;
if (resume) o.appendChild(el('p', 'resume', String(resume)));
var liens = el('div', 'liens', bouton('lire', 'Tout lire', function () { KTT.ouvrirTextes(c.id); }));
var nl = nombre(c.nonLus);
if (genre === 'ouvert' && c.reserve && !c.pnj && (nl > 0 || clientAEcrit(c))) {
liens.appendChild(bouton('btn petit glacier', [icone('messages'), 'Messages', nl ? el('span', 'nb', String(nl)) : null], function () { KTT.ouvrirMessages(c.id); }));
}
o.appendChild(liens);
var bas = el('div', 'offre-bas');
bas.setAttribute('data-avis', '');      
if (pris) {
bas.appendChild(el('div', 'ecart'));
bas.appendChild(bouton('btn neon attente', 'Accepter'));
} else if (genre === 'ouvert') {
bas.appendChild(KTT.deuxTemps('btn texte refuser', 'Refuser', 'Confirmer le refus', function (b) {
KTT.action('tueur.refuser', { id: c.id }, b, function () { if (String(choix) === String(c.id)) choix = null; KTT.avis('Contrat refusé.'); }, false);
}));
bas.appendChild(el('div', 'ecart'));
if (!pl.accepter) bas.appendChild(el('span', 'etat', 'Déjà ' + acceptesMax() + ' contrats en cours'));
else if (!pl.offrir) bas.appendChild(el('span', 'etat', 'Déjà ' + acceptesMax() + ' contrats ou offres en cours'));
var off = bouton('btn second grand', 'Faire une offre', function () { KTT.ouvrirOffre(c.id); });
if (!pl.offrir) off.disabled = true;
bas.appendChild(off);
var acc = bouton('btn neon', 'Accepter', function (b) { accepter(c, o, b); });
if (!pl.accepter) acc.disabled = true;
bas.appendChild(acc);
} else if (genre === 'offre') {
bas.appendChild(el('div', 'ecart'));
bas.appendChild(el('span', 'etat', 'Il accepte ou refuse ; sinon, le contrat reste ouvert.'));
if (!c.pnj) bas.appendChild(bouton('btn second grand glacier', ['Écrire au client', nl ? el('span', 'nb', String(nl)) : null], function () { KTT.ouvrirMessages(c.id); }));
} else if (genre === 'negocie') {
bas.appendChild(el('div', 'ecart'));
bas.appendChild(el('span', 'etat', 'Tu pourras le prendre si le client refuse son offre.'));
var bloque = bouton('btn neon', 'Accepter');
bloque.disabled = true;
bas.appendChild(bloque);
}
o.appendChild(bas);
return o;
}
function accepter(c, o, b) {
if (prise !== null) return;
var id = c.id, page = o.parentNode, debut = 0;
prise = id; sigPrise = derniere;
if (page) page.style.pointerEvents = 'none';
function encore() { return prise !== null && String(prise) === String(id); }
function finir(versCible) {
KTT.ecouter('tueur', 'prise', null);
prise = null; sigPrise = null;
if (versCible && KTT.courant() === 'contrats') { KTT.aller('cible', { id: id, entree: true }); KTT.eclatOnglet('cible'); }
else KTT.redessiner();
}
function verifier() {
if (!encore()) return;
if (KTT.genre(KTT.contrat(id)) === 'encours') finir(true);
else if (Date.now() - debut >= 3000) finir(false);
}
KTT.action('tueur.accepter', { id: id }, b, function () {
debut = Date.now();
o.classList.add('eclat', 'anim');
setTimeout(function () {
verifier();
if (!encore()) return;
KTT.ecouter('tueur', 'prise', verifier);
setTimeout(verifier, 2310);
}, 700);
}).then(function (d) { if (d === undefined && encore()) finir(false); });
}
KTT.ouvrirOffre = function (id) {
var c = KTT.contrat(id);
if (!c) return;
var base = nombre(c.mise);
KTT.feuille({
titre: 'Faire une offre',
sous: 'Le client accepte ou refuse ton prix.',
fermable: false,
contenu: function (f) {
var valeur = c.monOffre ? nombre(c.monOffre.montant) : Math.round(base * 1.25 / 500) * 500;
var champ = el('div', 'champ');
var s = el('div', 'saisie grande');
var inp = el('input');
inp.type = 'text'; inp.inputMode = 'numeric'; inp.maxLength = 17; inp.setAttribute('aria-label', 'Ton prix en dollars');
s.appendChild(inp);
s.appendChild(el('span', 'unite', '$'));
champ.appendChild(s);
var rac = el('div', 'raccourcis garde-champ');
[[-25, '−25 %'], [25, '+25 %'], [50, '+50 %']].forEach(function (r) {
rac.appendChild(bouton('btn second petit', r[1], function () { poser(Math.round(base * (1 + r[0] / 100) / 500) * 500); }));
});
champ.appendChild(rac);
var ecart = el('b', 'chiffres');
champ.appendChild(el('div', 'calcul', [el('span', 'chiffres', ['Mise du client : ', el('b', '', KTT.dollars(base))]), el('span', '', ['Écart : ', ecart])]));
var err = el('div', 'erreur-champ');
champ.appendChild(err);
var envoyer = bouton('btn plein', "Envoyer l'offre", function (b) {
var v = lire();
var pb = probleme(v);
if (pb) { err.textContent = pb; s.classList.add('faux'); KTT.son('erreur'); return; }
KTT.action('tueur.offre', { id: c.id, montant: v }, b, function () { f.fermer(); KTT.avis('Offre envoyée au client.', 'info'); });
});
function lire() { return nombre(String(inp.value).replace(/[^\d]/g, '').slice(0, 13)); }
function probleme(v) {
var min = nombre(KTT.regle('miseMin', 10000), 10000);
if (!v) return 'Écris un montant.';
if (v < min) return 'Au moins ' + KTT.dollars(min) + '.';
if (v === base) return "C'est la mise du client : accepte plutôt le contrat.";
return '';
}
function maj() {
var v = lire();
ecart.textContent = v ? KTT.signe(v - base) : '—';
err.textContent = '';
s.classList.remove('faux');
}
function poser(v) { inp.value = KTT.chiffres(Math.max(0, v)); maj(); }
inp.addEventListener('input', function () {
var v = lire();
inp.value = v ? KTT.chiffres(v) : '';
maj();
});
inp.addEventListener('keydown', function (e) { if (e.key === 'Enter') envoyer.click(); });
poser(valeur);
return [champ, KTT.pied([bouton('btn texte', 'Annuler', function () { f.fermer(); }), envoyer])];
}
});
};
KTT.ouvrirAbandon = function (id) {
var c = KTT.contrat(id);
if (!c) return;
KTT.confirmer('Rendre ce contrat ?',
c.pnj ? 'Le témoin repart. Ça compte dans ton carnet.' : 'Le client récupère sa mise. Ça compte dans ton carnet.',
'Rendre le contrat', true, function (b, f) {
KTT.action('tueur.abandonner', { id: c.id }, b, function () { f.fermer(); KTT.avis('Contrat rendu.'); }, false);
});
};
function empreinte(c) {
var ci = c.cible || {};
return [c.id, KTT.genre(c), c.mise, c.bonus, c.conditions, c.delai, c.cree, c.fin, c.reserve, c.anonyme, c.pnj,
c.client && c.client.nom, c.monOffre && c.monOffre.montant, c.description, c.raison, c.infos, c.message,
ci.nom, ci.metier, ci.enLigne, ci.modele, ci.skin, ci.bg, nombre(c.nonLus), clientAEcrit(c)];
}
function calculer() {
if (!KTT.etat) return 'connexion';
var g = groupes();
return JSON.stringify([g.ouvert.concat(g.offre).map(empreinte), g.encours.map(function (x) { return [x.id, !!x.pnj]; }),
choix, nouveaux(), acceptesMax()]);
}
KTT.ecran('contrats', {
titre: 'Contrats', icone: 'contrats', ordre: 1,
nb: function () { return { n: nouveaux() + nonLus(), couleur: 'glacier' }; },
entrer: function (o) { if (o.id !== undefined) choix = o.id; },
signature: function () { return prise !== null ? sigPrise : calculer(); },
rendre: function (r) {
derniere = prise !== null ? sigPrise : calculer();
var cadre = el('div', 'cadre');
r.appendChild(cadre);
if (!KTT.etat) {
cadre.appendChild(el('div', 'vide-etat', [el('h3', '', 'Connexion…'), el('p', '', 'La tablette récupère tes contrats.')]));
return;
}
var g = groupes();
var tous = g.ouvert.concat(g.offre);
if (!tous.length) {
cadre.appendChild(el('div', 'vide-etat', [el('h3', '', 'Pas de contrat pour l’instant.'),
el('p', '', g.encours.length ? 'Occupe-toi de ta cible : les nouvelles commandes arrivent ici.' : 'Reste en service : la tablette sonne dès qu’un client passe commande.'),
g.encours.length ? bouton('btn second grand', 'Voir ma cible', function () { KTT.aller('cible'); }) : null]));
return;
}
var c = prise !== null ? KTT.contrat(prise) : null;
if (!c) tous.forEach(function (x) { if (String(x.id) === String(choix)) c = x; });
if (!c) { c = tous[0]; choix = c.id; }
if (!KTT.vus[c.id]) { KTT.vus[c.id] = true; setTimeout(KTT.rafraichir, 0); }
var page = el('div', 'contrats');
if (prise !== null) page.style.pointerEvents = 'none';
var col = el('div', 'col-liste');
col.appendChild(el('div', 'tete-liste', [el('h1', '', 'Contrats'), el('span', 'sous', tous.length + (tous.length > 1 ? ' offres' : ' offre'))]));
var l = el('div', 'liste defile');
l.setAttribute('data-defile', 'contrats');
if (g.ouvert.length) { if (g.offre.length) l.appendChild(el('div', 'groupe-titre', 'Nouveaux')); g.ouvert.forEach(function (x) { l.appendChild(ligne(x)); }); }
if (g.offre.length) { l.appendChild(el('div', 'groupe-titre', 'Tes offres')); g.offre.forEach(function (x) { l.appendChild(ligne(x)); }); }
col.appendChild(l);
page.appendChild(col);
page.appendChild(offre(c, g));
cadre.appendChild(page);
}
});
})();
(function () {
'use strict';
var KTT = window.KTT, el = KTT.el, bouton = KTT.bouton, icone = KTT.icone, nombre = KTT.nombre;
KTT.dossierChoix = null;
var entree = false;                 
var brouillons = {};
function cibles() {
return KTT.contrats().filter(function (c) { return KTT.genre(c) === 'encours'; })
.sort(function (a, b) { return KTT.finContrat(a) - KTT.finContrat(b); });
}
KTT.cibles = cibles;
function photosDe(c) {
var nom = c.cible && c.cible.nom;
return KTT.photos.filter(function (p) {
return p && ((p.contrat && String(p.contrat) === String(c.id)) || (!nombre(p.contrat) && nom && p.cible === nom));
}).sort(function (a, b) { return nombre(b.t) - nombre(a.t); });
}
function renseignement(c) {
if (c.pnj) return (c.cible && c.cible.quartier) ? { quartier: c.cible.quartier, jusqua: KTT.finContrat(c) } : null;
var r = KTT.renseignements[c.id];
if (!r && c.cible && c.cible.quartier) r = { quartier: c.cible.quartier, jusqua: c.cible.quartierJusqua };
return r || null;
}
function legende(p, avecJour) {
var s = (avecJour ? KTT.jour(p.t) + ' · ' : '') + KTT.heure(p.t);
if (p.lieu) s += ' · ' + p.lieu;
if (nombre(p.distance)) s += ' · ' + Math.round(nombre(p.distance)) + ' m';
return el('div', 'legende-photo', s);
}
function fiche(c) {
var corps = el('div', 'cible-corps');
corps.setAttribute('data-urgence', '');
if (nombre(KTT.finContrat(c)) - KTT.maintenant() <= 900) corps.classList.add('urgent');
var g = el('div', '');
g.appendChild(el('div', 'cadre-cible', KTT.portrait(c.cible, 'p-cible', false)));
var derniere = photosDe(c)[0];
g.appendChild(derniere ? legende(derniere, false) : el('div', 'legende-photo', c.pnj ? 'Fiche de la maison' : 'Photo du client'));
corps.appendChild(g);
var t = el('div', 'cible-texte');
t.appendChild(el('div', 'surtitre', c.pnj ? 'Témoin à faire taire' : 'Ta cible · pour ' + KTT.nomClient(c)));
t.appendChild(el('h1', 'nom', (c.cible && c.cible.nom) || 'Cible inconnue'));
t.appendChild(KTT.ligneMetier(c));
t.appendChild(el('div', 'delai', [KTT.compte(KTT.finContrat(c), { classes: 'd-val', fini: 'Délai écoulé', rouge: 900 }), el('span', 'd-lab', 'restant')]));
var r = renseignement(c);
var valide = r && nombre(r.jusqua) > KTT.maintenant();
var faits = el('div', 'faits');
function fait(lab, val, classes, sous) {
faits.appendChild(el('div', 'fait', [el('div', 'f-lab', lab), el('div', 'f-val' + (classes ? ' ' + classes : ''), val), sous ? el('div', 'f-sous', sous) : null]));
}
if (valide) fait('Dernier lieu', String(r.quartier), 'serif', c.pnj ? null : KTT.compte(r.jusqua, { avant: 'valable ', fini: 'expiré' }));
else fait('Dernier lieu', 'Inconnu', '', r ? 'renseignement expiré' : null);
fait(c.pnj ? 'Prime' : 'Mise', KTT.dollars(c.mise), 'c-or', nombre(c.bonus) > 0 ? '+ ' + KTT.dollars(c.bonus) + ' si les conditions' : null);
var rdv = KTT.rdvActif(c);
if (rdv) fait('Rendez-vous', KTT.heure(rdv.heure), rdv.statut === 'accepte' ? 'c-menthe' : 'c-glacier', String(rdv.nom || 'point sur la carte'));
else fait(c.pnj ? 'Payé par' : 'Client', KTT.nomClient(c));
t.appendChild(faits);
var a = el('div', 'actions');
if (!c.pnj) {
var prix = KTT.dollars(nombre(KTT.regle('prixRenseignement', 5000), 5000));
a.appendChild(KTT.deuxTemps('btn or', (valide ? 'Mettre à jour' : 'Renseignement') + ' · ' + prix, 'Payer ' + prix, function (bt) {
KTT.action('tueur.renseigner', { id: c.id }, bt, function (d) {
if (d && d.quartier) KTT.renseignements[c.id] = { quartier: d.quartier, jusqua: nombre(d.jusqua) };
KTT.redessiner();
});
}));
var nl = nombre(c.nonLus);
a.appendChild(bouton('btn glacier', [icone('messages'), 'Messages', nl ? el('span', 'nb', String(nl)) : null], function () { KTT.ouvrirMessages(c.id); }));
}
a.appendChild(bouton('btn second carre', icone('points'), function (b) { menu(c, b); }, 'Plus'));
t.appendChild(a);
corps.appendChild(t);
return corps;
}
function menu(c, ancre) {
var ph = photosDe(c);
KTT.feuille({
classe: 'menu-plus', ancre: ancre, fermable: false,
contenu: function (f) {
function ligneMenu(ic, texte, sous, action, classes) {
return bouton('menu-ligne' + (classes ? ' ' + classes : ''), [icone(ic), el('span', 'ml-texte', texte), sous ? el('span', 'ml-sous', sous) : null], function () { f.fermer(); action(); });
}
var l = el('div', '');
l.appendChild(ligneMenu('contrats', 'Le contrat', c.pnj ? 'la maison' : KTT.nomClient(c), function () { KTT.ouvrirTextes(c.id); }));
l.appendChild(ligneMenu('crayon', 'Mes notes', c.notes ? String(c.notes).length + ' car.' : 'vides', function () { notes(c); }));
l.appendChild(ligneMenu('photo', 'Photos aux jumelles', String(ph.length), function () { photos(c); }));
l.appendChild(ligneMenu('carte', 'Voir le terrain', null, function () { KTT.aller('terrain'); }));
l.appendChild(ligneMenu('croix', 'Rendre le contrat', null, function () { KTT.ouvrirAbandon(c.id); }, 'danger'));
return l;
}
});
}
function notes(c) {
var max = KTT.longueur('note', 400);
KTT.feuille({
classe: 'large',
titre: 'Mes notes',
sous: 'Sur ' + ((c.cible && c.cible.nom) || 'ta cible') + '. Toi seul les lis.',
fermable: false,
contenu: function (f) {
var z = el('textarea', 'zone-texte defile');
z.maxLength = max;
z.placeholder = 'Habitudes, horaires, véhicule, entourage…';
z.value = brouillons[c.id] !== undefined ? brouillons[c.id] : String(c.notes || '');
z.style.marginTop = '18px';
var compte = el('span', 'compte');
var enr = bouton('btn plein', 'Enregistrer', function (bt) {
var texte = z.value;
KTT.action('tueur.note', { id: c.id, texte: texte }, bt, function () { delete brouillons[c.id]; c.notes = texte; f.fermer(); KTT.avis('Notes enregistrées.'); }, false);
});
function maj() {
compte.textContent = z.value.length + ' / ' + max;
var change = z.value !== String(c.notes || '');
enr.disabled = !change;
if (change) brouillons[c.id] = z.value; else delete brouillons[c.id];
}
z.addEventListener('input', maj);
maj();
return [z, KTT.pied([compte, el('div', 'ecart'), bouton('btn texte', 'Fermer', function () { f.fermer(); }), enr])];
}
});
}
function photos(c) {
var ph = photosDe(c);
KTT.feuille({
classe: 'large',
titre: 'Photos aux jumelles',
sous: ph.length ? ph.length + (ph.length > 1 ? ' clichés de ' : ' cliché de ') + ((c.cible && c.cible.nom) || 'ta cible') : 'Vise la cible aux jumelles et prends-la en photo : les clichés arrivent ici.',
contenu: function () {
var corps = el('div', 'f-corps defile');
var g = el('div', 'planche');
ph.forEach(function (p) {
var b = bouton('cliche', null, function () { KTT.ouvrirPhoto(p.fichier); });
var f = el('div', 'photo-f p-planche avec-image');
var img = el('img'); img.alt = ''; img.draggable = false; img.src = p.url || '';
f.appendChild(img);
b.appendChild(el('div', 'c-image', f));
b.appendChild(legende(p, false));
g.appendChild(b);
});
corps.appendChild(g);
return corps;
}
});
}
KTT.ouvrirPhoto = function (fichier) {
var p = null;
KTT.photos.forEach(function (x) { if (x && x.fichier === fichier) p = x; });
if (!p) return;
KTT.feuille({
classe: 'photo',
fermable: false,
contenu: function (f) {
var cadre = el('div', 'photo-f p-grande avec-image');
var img = el('img'); img.alt = ''; img.draggable = false; img.src = p.url || '';
cadre.appendChild(img);
var sup = KTT.deuxTemps('btn texte', 'Supprimer', 'Supprimer la photo', function () {
KTT.appel('photoSupprimer', [p.fichier]);
KTT.photos = KTT.photos.filter(function (x) { return x !== p; });
f.fermer();
KTT.avis('Photo supprimée.');
KTT.redessiner();
});
var pied = el('div', 'f-pied');
pied.appendChild(el('div', 'ecart', [el('h2', 'serif', p.cible || 'Photo'), legende(p, true)]));
pied.appendChild(sup);
pied.appendChild(bouton('btn second', 'Fermer', function () { f.fermer(); }));
return [cadre, pied];
}
});
};
KTT.ecran('cible', {
titre: 'Cible', icone: 'cible', ordre: 2,
nb: function () {
var n = 0;
cibles().forEach(function (c) { n += nombre(c.nonLus); });
return { n: n, couleur: 'glacier' };
},
entrer: function (o) { if (o.id !== undefined) KTT.dossierChoix = o.id; entree = !!o.entree; },
signature: function () {
var c = cibles().map(function (x) { return [x.id, x.cible, x.fin, x.mise, x.bonus, x.rdv, x.nonLus, x.notes]; });
return JSON.stringify([c, KTT.dossierChoix, KTT.photos.length, KTT.photos[0] && KTT.photos[0].fichier, !!KTT.etat,
KTT.regle('prixRenseignement', 0)]);
},
rendre: function (r) {
var cadre = el('div', 'cadre');
r.appendChild(cadre);
if (!KTT.etat) {
cadre.appendChild(el('div', 'vide-etat', [el('h3', '', 'Connexion…'), el('p', '', 'La tablette récupère tes contrats.')]));
return;
}
var l = cibles();
if (!l.length) {
var n = KTT.contrats().filter(function (x) { return KTT.genre(x) === 'ouvert'; }).length;
cadre.appendChild(el('div', 'vide-etat', [el('h3', '', 'Personne à suivre ce soir.'),
el('p', '', n ? (n > 1 ? n + ' contrats t’attendent.' : 'Un contrat t’attend.') : 'La tablette sonne dès qu’un client passe commande.'),
n ? bouton('btn second grand', 'Voir les contrats', function () { KTT.aller('contrats'); }) : null]));
return;
}
var c = null;
l.forEach(function (x) { if (String(x.id) === String(KTT.dossierChoix)) c = x; });
if (!c) { c = l[0]; KTT.dossierChoix = c.id; }
var page = el('div', 'cible' + (entree ? ' cible-entree anim' : ''));
entree = false;
if (l.length > 1) {
var s = el('div', 'choix-cible');
l.forEach(function (x) {
s.appendChild(bouton(String(x.id) === String(c.id) ? 'actif' : '', [KTT.portrait(x.cible, 'p28', false), el('span', '', (x.cible && x.cible.nom) || 'Cible'),
KTT.compte(KTT.finContrat(x), { classes: 'chiffres', fini: 'écoulé', rouge: 900 })], function () { KTT.dossierChoix = x.id; KTT.redessiner(); }));
});
page.appendChild(s);
}
page.appendChild(fiche(c));
cadre.appendChild(page);
}
});
})();
(function () {
'use strict';
var KTT = window.KTT, el = KTT.el, bouton = KTT.bouton, icone = KTT.icone, nombre = KTT.nombre;
var brouillons = {}, luDemande = {};
function carteRdv(c) {
var r = c.rdv, st = r.statut, moi = r.de === 'moi';
var cls = st === 'accepte' ? 'ok' : (st === 'refuse' ? 'non' : '');
var txt = { propose: moi ? 'Tu proposes un rendez-vous' : 'Rendez-vous proposé', accepte: 'Rendez-vous confirmé', refuse: 'Rendez-vous refusé' }[st] || 'Rendez-vous';
var carte = el('div', 'rdv-carte' + (cls ? ' ' + cls : '') + (moi ? ' moi' : ' lui'));
carte.appendChild(el('div', 'rc-tete', [icone('lieu'), el('span', '', txt)]));
carte.appendChild(el('div', 'rc-lieu', String(r.nom || 'Point sur la carte')));
var h = el('div', 'rc-heure', el('span', 'h', KTT.heure(r.heure)));
if (nombre(r.heure) > KTT.maintenant() && st !== 'refuse') h.appendChild(KTT.compte(r.heure, { classes: 'd', avant: 'dans ', fini: '' }));
carte.appendChild(h);
var a = el('div', 'rc-actions');
if (st === 'propose' && !moi && nombre(r.heure) > KTT.maintenant() && KTT.genre(c) === 'encours') {
a.appendChild(bouton('btn petit plein', 'Accepter', function (b) { KTT.action('tueur.rdv_rep', { id: c.id, accepter: true }, b, function () { KTT.avis('Rendez-vous confirmé.'); }); }));
a.appendChild(bouton('btn petit texte', 'Refuser', function (b) { KTT.action('tueur.rdv_rep', { id: c.id, accepter: false }, b, null, false); }));
}
if (st !== 'refuse') a.appendChild(bouton('btn petit glacier', [icone('gps'), 'GPS'], function () { KTT.gps(r.nom || 'Rendez-vous', r.x, r.y, r.z); }));
if (a.firstChild) carte.appendChild(a);
return carte;
}
function remplirFil(zone, c) {
KTT.vider(zone);
var msgs = KTT.liste(c.messages);
var jour = null;
if (!msgs.length) zone.appendChild(el('div', 'vide-etat petit', [el('h3', '', 'Pas encore de message.'),
el('p', '', c.anonyme ? 'Le client reste anonyme, mais il lit tout ce que tu écris.' : 'Demande-lui ce qu’il sait, ou fixe un rendez-vous.')]));
msgs.forEach(function (m, i) {
if (!m) return;
var t = nombre(m.t);
if (jour === null || !KTT.memeJour(t, jour)) {
jour = t;
zone.appendChild(el('div', 'm-jour', KTT.memeJour(t, KTT.maintenant()) ? "A]====]

