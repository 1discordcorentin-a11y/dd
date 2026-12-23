-- oink.industries
-- lua source: addons/kvn_gn_tablette/lua/kvn_gn_tablette/cl_web_003.lua

KvnGnTab = KvnGnTab or {}
KvnGnTab.Web = KvnGnTab.Web or {}
KvnGnTab.Web[3] = [====[
defs>' +
'<rect width="120" height="120" fill="url(#' + id + ')"/>' + t[2] + '</svg>';
}
var JOURS = ['dimanche', 'lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi', 'samedi'];
var JOURS3 = ['dim.', 'lun.', 'mar.', 'mer.', 'jeu.', 'ven.', 'sam.'];
var MOIS = ['janvier', 'février', 'mars', 'avril', 'mai', 'juin', 'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre'];
GN.maintenant = function () { return new Date(); };          
GN.heureServeur = function () { return Math.floor(GN.maintenant().getTime() / 1000 + GN.decalage); };
GN.fmt = {
heure: function (t) { var d = new Date(t * 1000); return deux(d.getHours()) + ':' + deux(d.getMinutes()); },
jour: function (t) {
var d = new Date(t * 1000), n = GN.maintenant();
var j0 = new Date(n.getFullYear(), n.getMonth(), n.getDate()).getTime();
var j = new Date(d.getFullYear(), d.getMonth(), d.getDate()).getTime();
if (j === j0) return "aujourd'hui";
if (j === j0 - 86400000) return 'hier';
return JOURS3[d.getDay()] + ' ' + deux(d.getDate()) + '/' + deux(d.getMonth() + 1);
},
dateLongue: function (d) { return JOURS[d.getDay()] + ' ' + (d.getDate() === 1 ? '1er' : d.getDate()) + ' ' + MOIS[d.getMonth()]; },
duree: function (s) {
s = Math.max(0, Math.round(s || 0));
if (s < 60) return s + ' s';
var m = Math.floor(s / 60), r = s % 60;
if (m >= 60) { var h = Math.floor(m / 60); m = m % 60; return h + ' h' + (m ? ' ' + deux(m) : ''); }
return m + ' min' + (r ? ' ' + deux(r) : '');
},
reste: function (s) {
s = Math.max(0, Math.round(s || 0));
if (s < 60) return "moins d'une minute";
var m = Math.round(s / 60);
if (m < 60) return m + ' min';
var h = Math.floor(m / 60); m = m % 60;
return h + ' h' + (m ? ' ' + deux(m) : '');
},
echeance: function (t) {
var d = new Date(t * 1000);
return JOURS[d.getDay()] + ' ' + deux(d.getDate()) + '/' + deux(d.getMonth() + 1) + ' à ' + d.getHours() + ' h' + (d.getMinutes() ? ' ' + deux(d.getMinutes()) : '');
},
pluriel: function (n, un, plusieurs) { return n + ' ' + (n > 1 ? plusieurs : un); }
};
GN.initiales = function (nom) {
var m = String(nom || '').replace(/[^A-Za-zÀ-ÿ0-9 '\-]/g, ' ').trim().split(/[\s\-]+/);
var a = (m[0] || '?').charAt(0), b = m.length > 1 ? m[m.length - 1].charAt(0) : '';
return (a + b).toUpperCase();
};
GN.portrait = function (nom, enLigne, grand) {
var p = el('div', 'portrait' + (grand ? ' grand' : '') + (enLigne === false ? ' absent' : ''), GN.initiales(nom));
if (enLigne) p.appendChild(el('i', 'presence'));
return p;
};
GN.nomBatiment = function (id) {
if (GN.inter && GN.inter.bat === id && GN.inter.batNom) return GN.inter.batNom;      
var b = GN.batiments[id];
if (b && b.nom) return b.nom;
id = String(id || '').replace(/[_\-]+/g, ' ');
return id.charAt(0).toUpperCase() + id.slice(1);
};
GN.rect = function (e) {          
var r = e.getBoundingClientRect(), k = GN.k || 1;
return { x: Math.round(r.left / k), y: Math.round(r.top / k), w: Math.round(r.width / k), h: Math.round(r.height / k) };
};
function versHote(f) { if (hotePret) f(); else fileHote.push(f); }
GN.demander = function (nom, args) {
return new Promise(function (ok, non) {
var id = prochain++;
attente[id] = { ok: ok, non: non, t: setTimeout(function () { delete attente[id]; non('Le serveur ne répond pas.'); }, 9000) };
versHote(function () {
try { window.gn.demander(id, nom, JSON.stringify(args || {})); }
catch (e) { GN.reponse(id, false, 'Liaison avec le jeu perdue.'); }
});
});
};
function decoder(d) {
if (typeof d !== 'string') return d;
var c = d.charAt(0);
if (c !== '{' && c !== '[' && d !== 'null') return d;
try { return JSON.parse(d); } catch (e) { console.log('[tablette] JSON illisible (' + d.length + ' caractères)'); return null; }
}
GN.reponse = function (id, ok, donnees) {
var a = attente[id];
if (!a) return;
clearTimeout(a.t); delete attente[id];
if (ok === true || ok === 'true' || ok === 1) a.ok(decoder(donnees) || {});
else a.non(typeof donnees === 'string' && donnees ? donnees : 'Demande refusée.');
};
GN.scene = function (nom, args) { versHote(function () { try { window.gn.scene(nom, JSON.stringify(args || {})); } catch (e) {} }); };
GN.son = function (nom) { if (hotePret) { try { window.gn.son(nom); } catch (e) {} } };
GN.fermerTablette = function () { try { window.gn.fermer(); } catch (e) {} };
GN.ecouter = function (nom, cle, fn) { (ecoutes[nom] = ecoutes[nom] || {})[cle] = fn; };
GN.evenement = function (nom, d) {
d = decoder(d);
if (nom === 'moi') majMoi(d);
else if (nom === 'inter') { GN.inter = (d && d.id !== undefined && d.bat) ? d : null; majDecompte(true); majWidgets(); }
else if (nom === 'avis') { GN.avis = liste(d && d.avis !== undefined ? d.avis : d); majWidgets(); }
else if (nom === 'batiments') { var b = liste(d); GN.batiments = {}; for (var i = 0; i < b.length; i++) GN.batiments[b[i].id] = b[i]; majWidgets(); }
var e = ecoutes[nom], k;
if (e) for (k in e) { try { e[k](d); } catch (x) { console.log('[tablette] ' + nom + ' : ' + x); } }
if (ouverte && ouverte.def.evenement) { try { ouverte.def.evenement(nom, d); } catch (x2) { console.log('[tablette] ' + ouverte.nom + ' : ' + x2); } }
};
GN.hote = function () {
if (hotePret || !window.gn) return;
hotePret = true;
try { window.gn.pret(); } catch (e) {}
var f = fileHote; fileHote = [];
for (var i = 0; i < f.length; i++) f[i]();
demarrer();
};
function estChamp(e) { return !!e && (e.tagName === 'INPUT' || e.tagName === 'TEXTAREA'); }
function demanderClavier(champ) {
champVoulu = champ;
if (clavierDonne) { champ.focus(); return; }
versHote(function () { try { window.gn.clavier(true); } catch (e) {} });
}
GN.focus = demanderClavier;
GN.clavierPret = function () {
clavierDonne = true;
if (champVoulu && document.body.contains(champVoulu)) champVoulu.focus();
};
function rendreClavier() {
if (!clavierDonne && !champVoulu) return;
clavierDonne = false; champVoulu = null;
versHote(function () { try { window.gn.clavier(false); } catch (e) {} });
}
document.addEventListener('mousedown', function (e) {
if (estChamp(e.target)) { if (!clavierDonne) demanderClavier(e.target); else champVoulu = e.target; }
else if (estChamp(document.activeElement)) document.activeElement.blur();
}, true);
document.addEventListener('focusout', function (e) {
if (!estChamp(e.target)) return;
setTimeout(function () { if (!estChamp(document.activeElement)) rendreClavier(); }, 40);
}, true);
document.addEventListener('contextmenu', function (e) { e.preventDefault(); });
document.addEventListener('dragstart', function (e) { e.preventDefault(); });
document.addEventListener('click', function () { var a = document.activeElement; if (a && a.tagName === 'BUTTON') a.blur(); });
function echap() {
if (feuilles.length) { feuilles[feuilles.length - 1].fermer(); return; }
if (ouverte) {
if (ouverte.def.echap && ouverte.def.echap() === true) return;
GN.accueil();
return;
}
GN.fermerTablette();
}
function unEchap() {
var t = Date.now();
if (t - echapPage < 300) return;
echapPage = t;
var a = document.activeElement;
if (estChamp(a) && !feuilles.length) { a.blur(); return; }          
echap();
}
document.addEventListener('keydown', function (e) {
if (e.key === 'Escape' || e.keyCode === 27) { e.preventDefault(); if (!e.repeat) unEchap(); }
}, true);
GN.echap = unEchap;
var AVIS_DUREE = 2800;
var avisT = null, avisT2 = null, avisFin = 0;
function retirerAvis() {
var a = document.getElementById('avis-bref');
clearTimeout(avisT); clearTimeout(avisT2);
avisT = avisT2 = null; avisFin = 0;
a.className = '';
vider(a);
}
function cacherAvis() {
var a = document.getElementById('avis-bref');
clearTimeout(avisT); clearTimeout(avisT2);
avisT = null; avisFin = 0;
a.classList.remove('visible');
avisT2 = setTimeout(retirerAvis, 200);          
}
function veillerAvis() { if (avisFin && Date.now() > avisFin + 400) retirerAvis(); }
function rattraper() {
veillerAvis();
if (decompteFin && Date.now() > decompteFin + 400) { decompteFin = 0; ecran.classList.remove('decompte'); }
var i, n, restes = zoneFeuilles.querySelectorAll('.voile');
for (i = 0; i < restes.length; i++) { n = restes[i]; if (!n.classList.contains('ouverte') && Date.now() - (n.fermeA || 0) > 600) zoneFeuilles.removeChild(n); }
restes = zoneApplis.querySelectorAll('.appli');
for (i = 0; i < restes.length; i++) { n = restes[i]; if ((!ouverte || n !== ouverte.el) && Date.now() - (n.fermeA || 0) > 600) zoneApplis.removeChild(n); }
if (ouverte && ouverte.def.transparente && Date.now() - (ouverte.ouvertA || 0) > 600) ecran.classList.add('scene-nue');
}
GN.dire = function (texte, genre) {
var a = document.getElementById('avis-bref');
retirerAvis();
a.className = 'pose' + (genre ? ' ' + genre : '');
a.appendChild(icone(genre === 'erreur' ? 'alerte' : genre === 'ok' ? 'coche' : 'info'));
a.appendChild(el('span', '', texte));
a.offsetWidth;
a.classList.add('visible');
avisFin = Date.now() + AVIS_DUREE;
avisT = setTimeout(cacherAvis, AVIS_DUREE);
if (genre === 'erreur') GN.son('refus');
};
GN.taire = retirerAvis;
GN.feuille = function (o) {
var voile = el('div', 'voile');
var f = el('div', 'feuille');
if (o.largeur) f.style.width = o.largeur + 'px';
var tete = el('div', 'f-tete');
var titres = el('div', 'f-titres', [el('h2', 'f-titre', o.titre || '')]);
if (o.sous) titres.appendChild(el('div', 'f-sous', o.sous));
var fermerB = el('button', 'bouton-icone f-fermer', icone('croix'));
fermerB.setAttribute('aria-label', 'Fermer');
tete.appendChild(titres); tete.appendChild(fermerB);
var corps = el('div', 'f-corps defile');
if (o.contenu) corps.appendChild(o.contenu);
var pied = el('div', 'f-pied');
var info = el('div', 'info', o.info || '');
pied.appendChild(info);
var boutons = {};
var api = {
el: f, corps: corps,
fermer: function () {
var i = feuilles.indexOf(api);
if (i < 0) return;
feuilles.splice(i, 1);
voile.classList.remove('ouverte');
voile.style.pointerEvents = 'none';
voile.fermeA = Date.now();
if (estChamp(document.activeElement)) document.activeElement.blur();
setTimeout(function () { if (voile.parentNode) voile.parentNode.removeChild(voile); }, ecran.classList.contains('fige') ? 0 : 240);
if (o.fermee) o.fermee();
},
erreur: function (t) { info.className = t ? 'f-erreur' : 'info'; info.textContent = t || o.info || ''; if (t) GN.son('refus'); },
info: function (t) { o.info = t; info.className = 'info'; info.textContent = t || ''; },
attente: function (oui) { for (var k in boutons) boutons[k].classList.toggle('attente', !!oui); },
bouton: function (cle) { return boutons[cle]; }
};
liste(o.boutons).forEach(function (b, i) {
var e = el('button', 'bouton' + (b.genre ? ' ' + b.genre : ''), b.texte);
e.addEventListener('click', function () { if (b.action) b.action(api); else api.fermer(); });
boutons[b.cle || ('b' + i)] = e;
pied.appendChild(e);
});
fermerB.addEventListener('click', api.fermer);
voile.addEventListener('mousedown', function (e) { if (e.target === voile) api.fermer(); });
f.appendChild(tete); f.appendChild(corps); f.appendChild(pied);
voile.appendChild(f);
zoneFeuilles.appendChild(voile);
voile.offsetWidth;
voile.classList.add('ouverte');
feuilles.push(api);
GN.son('page');
return api;
};
GN.fermerFeuilles = function () { while (feuilles.length) feuilles[feuilles.length - 1].fermer(); };
GN.appli = function (nom, def) {
if (!applis[nom]) ordre.push(nom);
applis[nom] = def;
ordre.sort(function (a, b) { return (applis[a].ordre || 99) - (applis[b].ordre || 99); });
if (ecran) dessinerDock();
};
GN.appliOuverte = function () { return ouverte ? ouverte.nom : null; };
GN.ouvrir = function (nom, args) {
var def = applis[nom];
if (!def) return;
if (!initFait) { ouvertureVoulue = [nom, args]; return; }
if (!GN.moi.service) return;
if (ouverte) {
if (ouverte.nom === nom) { if (def.aller) def.aller(args || {}); return; }
fermerAppli(true);
}
retirerAvis();
GN.fermerFeuilles();
var e = el('div', 'appli' + (def.transparente ? ' transparente' : ''));
e.setAttribute('data-appli', nom);
zoneApplis.appendChild(e);
ouverte = { nom: nom, def: def, el: e, ouvertA: Date.now() };
try { def.ouvrir(e, args || {}); } catch (x) { console.log('[tablette] ouverture de ' + nom + ' : ' + x); }
e.offsetWidth;
e.classList.add('ouverte');
ecran.classList.add('dans-appli');
if (def.transparente) {
var moi = ouverte;
setTimeout(function () { if (ouverte === moi) ecran.classList.add('scene-nue'); }, ecran.classList.contains('fige') ? 0 : 230);
}
GN.son('ouvrir');
};
function fermerAppli(sansAnim) {
if (!ouverte) return;
var o = ouverte; ouverte = null;
try { if (o.def.fermer) o.def.fermer(); } catch (x) { console.log('[tablette] fermeture de ' + o.nom + ' : ' + x); }
ecran.classList.remove('scene-nue');
o.el.classList.remove('ouverte');
o.el.style.pointerEvents = 'none';
o.el.fermeA = Date.now();
var retirer = function () { if (o.el.parentNode) o.el.parentNode.removeChild(o.el); };
if (sansAnim || ecran.classList.contains('fige')) retirer(); else setTimeout(retirer, 240);
}
GN.accueil = function () {
if (!ouverte) return;
retirerAvis();
GN.fermerFeuilles();
fermerAppli(false);
ecran.classList.remove('dans-appli');
majAccueil();
GN.son('retour');
};
function dessinerDock() {
var d = vider(document.getElementById('dock'));
ordre.forEach(function (nom) {
var def = applis[nom];
if (def.cachee) return;
var b = el('button', 'app-icone');
b.setAttribute('data-appli', nom);
var t = el('div', 'tuile');
t.innerHTML = tuile(nom, def);
b.appendChild(t);
b.appendChild(el('div', 'nom', def.court || def.titre || nom));
b.addEventListener('click', function () { GN.ouvrir(nom); });
d.appendChild(b);
});
}
function widget(nomIcone, titre, appli) {
var w = el('div', 'widget');
w.setAttribute('role', 'button');
var tete = el('div', 'w-tete', [icone(nomIcone), el('span', '', titre)]);
w.appendChild(tete);
w.addEventListener('click', function () { GN.ouvrir(appli); });
return w;
}
function pied(gauche, droite) {
var p = el('div', 'w-pied');
p.appendChild(gauche && gauche.nodeType ? gauche : el('span', '', gauche || ''));
if (droite) p.appendChild(el('span', 'aller', [droite, icone('chevron')]));
return p;
}
var effectifsCache = null, effectifsA = 0;
var etatVu = null, minuterieDecompte = null, decompteFin = 0;
function majDecompte(enDirect) {
var etat = GN.inter ? GN.inter.etat : null, avant = etatVu;
etatVu = etat;
if (etat === 'assaut' && avant === 'assaut') return;          
clearTimeout(minuterieDecompte);
decompteFin = 0;
if (etat === 'decompte') { ecran.classList.add('decompte'); return; }
if (etat === 'assaut' && enDirect && (avant === 'decompte' || avant === 'preparation')) {
ecran.classList.add('decompte');
decompteFin = Date.now() + 3000;
minuterieDecompte = setTimeout(function () { decompteFin = 0; ecran.classList.remove('decompte'); }, 3000);
return;
}
ecran.classList.remove('decompte');
}
function majWidgets() {
var z = document.getElementById('widgets');
if (!z) return;
vider(z);
var w = widget('batiment', 'Intervention', 'inter'), it = GN.inter;
if (it) {
var places = 0, cols = liste(it.colonnes);
cols.forEach(function (c) { places += liste(c.membres).length; });
var nomBat = GN.nomBatiment(it.bat);
w.appendChild(el('div', 'w-titre' + (nomBat.length > 30 ? ' tres-long' : nomBat.length > 22 ? ' long' : ''), nomBat));
w.appendChild(el('div', 'w-sous', it.chef ? 'Menée par ' + (it.chefNom || 'un chef') : 'Sans chef : à reprendre, sinon elle s\'arrête'));
w.appendChild(el('div', 'w-liste', el('div', 'w-ligne', [el('b', 'chiffres', GN.fmt.pluriel(cols.length, 'colonne', 'colonnes')), el('span', 'chiffres', GN.fmt.pluriel(places, 'agent placé', 'agents placés'))])));
var etat = el('span', 'w-etat' + (it.etat === 'assaut' ? ' assaut' : ''), [el('i'), it.etat === 'assaut' ? 'Assaut en cours' : it.etat === 'decompte' ? 'Décompte lancé' : 'Préparation en cours']);
w.appendChild(pied(etat, 'Voir le plan'));
} else {
w.appendChild(el('div', 'w-vide', 'Aucune intervention'));
w.appendChild(el('div', 'w-sous', GN.moi.peutPreparer ? 'Tu peux en préparer une.' : 'Le plan s\'affiche ici dès qu\'un chef en prépare une.'));
w.appendChild(pied('', GN.moi.peutPreparer ? 'Préparer' : 'Ouvrir'));
}
z.appendChild(w);
w = widget('cible', 'Avis de recherche', 'avis');
var av = GN.avis;
if (av.length) {
w.appendChild(el('div', 'w-titre', GN.fmt.pluriel(av.length, 'personne recherchée', 'personnes recherchées')));
var l = el('div', 'w-liste');
av.slice(0, 3).forEach(function (a) { l.appendChild(el('div', 'w-ligne', [el('b', '', a.nom), el('span', '', a.motif || '')])); });
w.appendChild(l);
w.appendChild(pied(av.length > 3 ? 'et ' + (av.length - 3) + ' de plus' : '', 'Tout voir'));
} else {
w.appendChild(el('div', 'w-vide', 'Personne n\'est recherché'));
w.appendChild(el('div', 'w-sous', 'Un avis lancé apparaît ici pour toute l\'unité.'));
w.appendChild(pied('', 'Ouvrir'));
}
z.appendChild(w);
w = widget('grade', 'Effectifs', 'effectifs');
var ag = effectifsCache;
if (ag && ag.length) {
w.appendChild(el('div', 'w-titre', GN.fmt.pluriel(ag.length, 'agent en service', 'agents en service')));
var par = {}, l2 = el('div', 'w-liste');
ag.forEach(function (a) { var u = GN.unites[a.unite] || 'Gendarmerie'; par[u] = (par[u] || 0) + 1; });
var vus = {};
GN.ordreUnites.forEach(function (u) {
var n = GN.unites[u];
if (!par[n] || vus[n]) return;
vus[n] = true;
if (l2.childNodes.length < 3) l2.appendChild(el('div', 'w-ligne', [el('b', '', n), el('span', 'chiffres', GN.fmt.pluriel(par[n], 'agent', 'agents'))]));
});
w.appendChild(l2);
w.appendChild(pied('', 'Voir qui'));
} else {
w.appendChild(el('div', 'w-vide', ag ? 'Aucun agent en service' : 'Effectifs'));
w.appendChild(el('div', 'w-sous', ag ? 'La liste se remplit à la prise de service.' : 'Qui est en service, unité par unité.'));
w.appendChild(pied('', 'Ouvrir'));
}
z.appendChild(w);
}
function majHeure(force) {
var n = GN.maintenant(), h = deux(n.getHours()) + ':' + deux(n.getMinutes());
if (h === derniereMinute && !force) return;
derniereMinute = h;
document.getElementById('barre-heure').textContent = h;
document.getElementById('barre-jour').textContent = JOURS3[n.getDay()] + ' ' + n.getDate() + ' ' + MOIS[n.getMonth()];
document.getElementById('acc-heure').textContent = h;
document.getElementById('verrou-heure').textContent = h;
var dl = GN.fmt.dateLongue(n);
document.getElementById('acc-date').textContent = dl.charAt(0).toUpperCase() + dl.slice(1);
document.getElementById('verrou-date').textContent = dl.charAt(0).toUpperCase() + dl.slice(1);
}
function majMoi(d) {
if (!d) return;
var avant = !!GN.moi.service;
for (var k in d) GN.moi[k] = d[k];
GN.moi.service = (GN.moi.service === true);
ecran.classList.toggle('verrouille', !GN.moi.service);
if (avant && !GN.moi.service) { retirerAvis(); GN.fermerFeuilles(); if (ouverte) { fermerAppli(true); ecran.classList.remove('dans-appli'); } GN.inter = null; majDecompte(false); GN.avis = []; effectifsCache = null; }
if (!avant && GN.moi.service && hotePret && !GN.infractions.length) demarrer();
var m = GN.moi, u = m.unite || 'gendarme';
ecran.setAttribute('data-unite', u);
var nomUnite = u === 'gendarme' ? 'Gendarmerie' : (GN.nomsUnites[u] || (u === 'colonel_gign' ? 'Commandant du GIGN' : u === 'commissaire' ? 'Commissaire' : GN.unites[u] || 'Gendarmerie'));
document.getElementById('acc-nom').textContent = m.nom || '';
var g = vider(document.getElementById('acc-grade'));
g.appendChild(el('b', '', nomUnite));
var grade = (m.grade && m.grade !== nomUnite) ? m.grade : '';
var suite = [grade, m.code ? '« ' + m.code + ' »' : ''].filter(Boolean).join(' · ');
if (suite) g.appendChild(document.createTextNode(' · ' + suite));
var s = document.getElementById('acc-service');
s.className = 'service' + (m.service ? '' : ' hors');
s.lastChild.textContent = m.service ? 'En service' : 'Hors service';
var b = vider(document.getElementById('barre-agent'));
b.appendChild(el('b', '', nomUnite));
if (grade) b.appendChild(document.createTextNode(' · ' + grade));
majWidgets();
}
function majAccueil() {
majHeure(false);
if (!GN.moi.service) return;
GN.demander('avis.liste').then(function (d) { GN.avis = liste(d.avis); majWidgets(); }, function () {});
if (Date.now() - effectifsA > 15000) {
effectifsA = Date.now();
GN.demander('effectifs').then(function (d) { effectifsCache = liste(d.agents); majWidgets(); }, function () {});
}
}
GN.visible = function (oui) {
oui = (oui === true || oui === 'true' || oui === 1);
ecran.classList.toggle('cache', !oui);
if (oui) {
rattraper();
majHeure(true);
if (!ouverte) majAccueil();
else if (ouverte.def.evenement) { try { ouverte.def.evenement('visible', {}); } catch (e) {} }
} else {
retirerAvis();
if (estChamp(document.activeElement)) document.activeElement.blur();
rendreClavier();
if (ouverte && ouverte.def.evenement) { try { ouverte.def.evenement('cachee', {}); } catch (e2) {} }
}
};
GN.coins = function (r) { if (ecran) ecran.style.borderRadius = (parseFloat(r) || 0) + 'px'; };
function echelle() {
var k = Math.min(window.innerWidth / L, window.innerHeight / H) || 1;
GN.k = k;
ecran.style.transform = 'scale(' + k + ')';
}
function demarrer() {
GN.demander('init').then(function (d) {
GN.infractions = liste(d.infractions);
GN.familles = liste(d.familles || d.categories);
GN.motifs = liste(d.motifs);
GN.bornes = d.bornes || {};
GN.remise = d.remise || 0;
if (d.maintenant) GN.decalage = d.maintenant - GN.maintenant().getTime() / 1000;
liste(d.unites).forEach(function (u) { if (u && u.id) GN.nomsUnites[u.id] = u.nom; });
GN.roles = liste(d.roles);
GN.inter = (d.inter && d.inter.bat) ? d.inter : null;
majDecompte(false);
majMoi(d.moi || {});
initFait = true;
GN.evenement('init', d);
if (ouvertureVoulue) { var v = ouvertureVoulue; ouvertureVoulue = null; GN.ouvrir(v[0], v[1]); }
}, function (e) { console.log('[tablette] init : ' + e); });
}
function interDeRepli() {
var zone = null;
GN.appli('inter', {
titre: 'Intervention', court: 'Intervention', ordre: 2, transparente: true,
ouvrir: function (racine) {
var page = el('div', 'deux-colonnes');
var gauche = el('div', 'colonne-liste');
var tete = el('div', 'entete-liste');
tete.appendChild(el('h1', 'grand-titre', 'Intervention'));
tete.appendChild(el('div', 'sous-titre', GN.inter ? GN.nomBatiment(GN.inter.bat) : 'Aucune intervention en cours'));
gauche.appendChild(tete);
gauche.appendChild(el('div', 'etat-vide', [el('div', 'rond', icone('batiment')), el('h3', '', 'Plan indisponible'), el('p', '', 'Le plan en 3D des bâtiments ne se charge pas sur cette tablette.')]));
zone = el('div', 'colonne-fiche');
page.appendChild(gauche); page.appendChild(zone);
racine.appendChild(page);
GN.scene('montrer', GN.rect(zone));
},
fermer: function () { zone = null; GN.scene('cacher', {}); }
});
}
function init() {
ecran = document.getElementById('ecran');
zoneApplis = document.getElementById('applis');
zoneFeuilles = document.getElementById('feuilles');
document.getElementById('maison').addEventListener('click', function () { GN.accueil(); });
document.getElementById('verrou-icone').appendChild(icone('cadenas'));
echelle();
window.addEventListener('resize', echelle);
if (!applis.inter) interDeRepli();
dessinerDock();
majHeure(true);
majMoi({});
setInterval(function () { rattraper(); if (!ecran.classList.contains('cache')) majHeure(false); }, 5000);
if (window.gn) GN.hote();
}
if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', init); else init();
})();
(function () {
'use strict';
var GN = window.GN, el = GN.el, vider = GN.vider, liste = GN.liste, icone = GN.icone, fmt = GN.fmt;
var FAMILLES = [
{ id: 'ordre', nom: 'Ordre public' }, { id: 'autorite', nom: "Contre l'autorité" }, { id: 'vols', nom: 'Vols et trafics' },
{ id: 'armes', nom: 'Armes et violences' }, { id: 'grand', nom: 'Grand banditisme' }
];
var FAMILLE_DE = {
outrage: 'ordre', trouble: 'ordre', conduite: 'ordre', couvrefeu: 'ordre', intrusion: 'ordre',
refus: 'autorite', corruption: 'autorite', urssaf: 'autorite', evasion: 'autorite',
tire: 'vols', vehicule: 'vols', imprimante: 'vols', alcool: 'vols', piratage: 'vols', racket: 'vols', cambriolage: 'vols', drogue: 'vols',
menace: 'armes', port: 'armes', tirs: 'armes', agression: 'armes', tentative: 'armes', meurtre: 'armes',
superette: 'grand', otage: 'grand', braquage: 'grand', meurtre_agent: 'grand', assaut: 'grand'
};
var COLONNES = [['ordre', 'autorite'], ['vols'], ['armes', 'grand']];
var MAX_INFRACTIONS = 8, MAX_NOTE = 160;
var racine = null, e = {};
var joueurs = [], filtre = 'tous', q = '', choisi = null, fiche = null, ficheErreur = null;
var numListe = 0, numFiche = 0, minuterieQ = null, listeChargee = false, listeErreur = null;
function nomInfraction(id) {
for (var i = 0; i < GN.infractions.length; i++) if (GN.infractions[i].id === id) return GN.infractions[i].nom;
return id;
}
var lignes = {};               
function trier(a, b) {
if (!!a.enLigne !== !!b.enLigne) return a.enLigne ? -1 : 1;
var na = GN.sansAccent(a.nom), nb = GN.sansAccent(b.nom);
if (na !== nb) return na < nb ? -1 : 1;
return a.sid < b.sid ? -1 : 1;
}
function ecrire(noeud, t) { if (noeud.textContent !== t) noeud.textContent = t; }
function signature(j) { return [j.nom, j.metier, j.enLigne ? 1 : 0, j.nb || 0, j.recherche ? 1 : 0, j.sid === GN.moi.sid ? 1 : 0].join('\u0001'); }
function fabriquer(j) {
var c = el('button', 'cellule');
c.appendChild(GN.portrait(j.nom, !!j.enLigne));
var corps = el('div', 'corps');
corps.appendChild(el('div', 'ligne-1', j.nom));
corps.appendChild(el('div', 'ligne-2', j.enLigne ? (j.metier || 'En ville') : 'Hors ligne'));
c.appendChild(corps);
var fin = el('div', 'fin');
if (j.sid === GN.moi.sid) fin.appendChild(el('span', 'pastille accent', 'Toi'));
if (j.recherche) fin.appendChild(el('span', 'pastille alerte', 'Recherché'));
if (j.nb > 0) { var n = el('span', 'compte', j.nb); if (fin.childNodes.length) n.style.marginLeft = '8px'; fin.appendChild(n); }
c.appendChild(fin);
var sid = j.sid;
c.addEventListener('click', function () { GN.son('clic'); choisir(sid); });
return c;
}
function etatListe(nb) {
var cle = (listeErreur && !joueurs.length) ? 'erreur' : !listeChargee ? 'attente' : nb ? 'pleine' : q.trim() ? 'recherche' : filtre;
if (cle === e.vide.cle) return;
e.vide.cle = cle;
vider(e.vide);
e.vide.style.display = (cle === 'pleine' || cle === 'attente') ? 'none' : '';
if (cle === 'erreur') {
e.vide.appendChild(el('h3', '', 'Liste indisponible'));
e.vide.appendChild(el('p', '', listeErreur));
var br = el('button', 'bouton petit', 'Réessayer');
br.addEventListener('click', function () { listeErreur = null; dessinerListe(); chargerListe(); });
e.vide.appendChild(br);
} else if (cle === 'recherche') {
e.vide.appendChild(el('h3', '', 'Aucun joueur à ce nom'));
e.vide.appendChild(el('p', '', 'Vérifie l\'orthographe, ou cherche avec le début du nom.'));
} else if (cle === 'fiches') {
e.vide.appendChild(el('h3', '', 'Aucun casier ouvert'));
e.vide.appendChild(el('p', '', 'Personne n\'a de ligne au casier cette semaine.'));
} else if (cle === 'recherches') {
e.vide.appendChild(el('h3', '', 'Personne n\'est recherché'));
} else if (cle === 'tous') {
e.vide.appendChild(el('h3', '', 'Aucun joueur en ville'));
}
}
function dessinerListe() {
if (!racine) return;
var vus = {}, enVille = 0, fiches = 0, recherches = 0, i, l, j;
for (i = 0; i < joueurs.length; i++) {
j = joueurs[i]; l = lignes[j.sid];
var sig = signature(j);
vus[j.sid] = true;
if (j.enLigne) enVille++;
if (j.nb > 0) fiches++;
if (j.recherche) recherches++;
if (!l || l.sig !== sig) {
var neuve = fabriquer(j);
if (l && l.el.parentNode) l.el.parentNode.replaceChild(neuve, l.el);
lignes[j.sid] = { el: neuve, sig: sig, plat: GN.sansAccent(j.nom), montre: true, pris: false };
}
}
for (var sid in lignes) if (!vus[sid]) { if (lignes[sid].el.parentNode) lignes[sid].el.parentNode.removeChild(lignes[sid].el); delete lignes[sid]; }
var enfant = e.lignes.firstChild;
for (i = 0; i < joueurs.length; i++) {
var n = lignes[joueurs[i].sid].el;
if (n === enfant) enfant = enfant.nextSibling;
else e.lignes.insertBefore(n, enfant);
}
var cherche = GN.sansAccent(q.trim()), nb = 0;
for (i = 0; i < joueurs.length; i++) {
j = joueurs[i]; l = lignes[j.sid];
var montre = !(filtre === 'fiches' && !(j.nb > 0)) && !(filtre === 'recherches' && !j.recherche) && (!cherche || l.plat.indexOf(cherche) >= 0);
if (montre) nb++;
if (l.montre !== montre) { l.montre = montre; l.el.style.display = montre ? '' : 'none'; }
var pris = choisi === j.sid;
if (l.pris !== pris) { l.pris = pris; l.el.classList.toggle('choisie', pris); }
}
ecrire(e.sous, !listeChargee ? ' ' : fmt.pluriel(enVille, 'joueur en ville', 'joueurs en ville') + ' · ' + fmt.pluriel(fiches, 'fiché cette semaine', 'fichés cette semaine'));
ecrire(e.segN.fiches, String(fiches)); ecrire(e.segN.recherches, String(recherches));
['tous', 'fiches', 'recherches'].forEach(function (f) { var a = filtre === f; if (e.seg[f].classList.contains('actif') !== a) e.seg[f].classList.toggle('actif', a); });
etatListe(nb);
}
function chargerListe() {
var moi = ++numListe;
GN.demander('casier.liste', { q: q.trim().slice(0, 32) }).then(function (d) {
if (moi !== numListe || !racine) return;
var recu = liste(d.joueurs), par = {};
recu.forEach(function (j) { par[j.sid] = j; });
if (q.trim()) joueurs.forEach(function (j) { if (!par[j.sid]) recu.push(j); });
joueurs = recu.sort(trier);
listeChargee = true; listeErreur = null;
dessinerListe();
if (choisi && fiche === null && !ficheErreur) dessinerFiche();
}, function (err) {
if (moi !== numListe || !racine) return;
listeErreur = String(err);
dessinerListe();
});
}
function joueur(sid) { for (var i = 0; i < joueurs.length; i++) if (joueurs[i].sid === sid) return joueurs[i]; return null; }
function choisir(sid) {
choisi = sid; fiche = null; ficheErreur = null;
dessinerListe();
dessinerFiche();
chargerFiche();
}
function chargerFiche() {
if (!choisi) return;
var moi = ++numFiche, sid = choisi;
GN.demander('casier.fiche', { sid: sid }).then(function (d) {
if (moi !== numFiche || !racine || choisi !== sid) return;
recevoirFiche(d);
}, function (err) {
if (moi !== numFiche || !racine || choisi !== sid) return;
ficheErreur = String(err); fiche = null;
dessinerFiche();
});
}
function recevoirFiche(d) {
fiche = d; ficheErreur = null;
fiche.lignes = liste(d.lignes).sort(function (a, b) { return b.t - a.t; });
var j = joueur(d.sid);
if (j) { j.nb = fiche.lignes.length; j.recherche = !!d.recherche; if (d.nom) j.nom = d.nom; }
dessinerListe();
dessinerFiche();
}
function entete(nom, metier, enLigne, recherche, avecBouton) {
var t = el('div', 'cj-tete');
t.appendChild(GN.portrait(nom, !!enLigne, true));
var c = el('div', 'cj-identite');
c.appendChild(el('h1', 'cj-nom', nom));
var sous = el('div', 'cj-sous');
sous.appendChild(el('span', '', enLigne ? (metier || 'En ville') : 'Hors ligne'));
if (recherche) sous.appendChild(el('span', 'pastille alerte', [icone('cible'), 'Recherché']));
c.appendChild(sous);
t.appendChild(c);
if (avecBouton === 'soi') {
t.appendChild(el('div', 'cj-soi', 'C\'est ton casier : tu ne peux rien y inscrire.'));
} else if (avecBouton) {
var b = el('button', 'bouton principal', [icone('plus'), 'Ajouter une mention']);
b.addEventListener('click', function () { ouvrirMention(null); });
t.appendChild(b);
}
return t;
}
function chiffre(valeur, libelle) { return el('div', 'cj-chiffre', [el('div', 'v chiffres', valeur), el('div', 'l', libelle)]); }
function ligneCasier(l) {
var prison = l.genre === 'prison';
var c = el('div', 'cj-ligne');
c.appendChild(el('div', 'cj-rond' + (prison ? ' prison' : ''), icone(prison ? 'cellule' : 'mention')));
var corps = el('div', 'cj-corps');
var haut = el('div', 'cj-haut');
haut.appendChild(el('span', 'cj-genre', prison ? 'Mise en cellule' : 'Mention'));
if (prison && l.secondes > 0) haut.appendChild(el('span', 'pastille peine chiffres', fmt.duree(l.secondes)));
haut.appendChild(el('span', 'cj-date chiffres', fmt.jour(l.t) + ' à ' + fmt.heure(l.t)));
corps.appendChild(haut);
var noms = liste(l.infractions).map(nomInfraction);
corps.appendChild(el('div', 'cj-infractions', noms.length ? noms.join(' · ') : 'Aucune infraction précisée'));
if (l.note) corps.appendChild(el('div', 'cj-note', '« ' + l.note + ' »'));
corps.appendChild(el('div', 'cj-agent', l.agent ? 'Par ' + l.agent : 'Agent inconnu'));
c.appendChild(corps);
if (GN.moi.peutEffacer) {
var b = el('button', 'bouton-icone cj-effacer', icone('corbeille'));
b.setAttribute('aria-label', 'Effacer cette ligne');
b.addEventListener('click', function () { ouvrirEffacer(l); });
c.appendChild(b);
}
return c;
}
function dessinerFiche() {
if (!racine) return;
var z = vider(e.fiche);
if (!choisi) {
var v = el('div', 'etat-vide');
v.appendChild(el('div', 'rond', icone('personne')));
v.appendChild(el('h3', '', 'Choisis un joueur'));
v.appendChild(el('p', '', 'Son casier de la semaine s\'affiche ici : mises en cellule et mentions.'));
z.appendChild(v);
return;
}
var j = joueur(choisi) || {};
var f = fiche;
var nom = (f && f.nom) || j.nom || 'Joueur';
var connu = !!(f || j.sid);
if (!connu && !ficheErreur) { z.appendChild(el('div', 'cj-attente')); return; }
if (connu) z.appendChild(entete(nom, (f && f.metier) || j.metier, f ? f.enLigne : j.enLigne, f ? f.recherche : j.recherche, ficheErreur ? false : (choisi === GN.moi.sid ? 'soi' : true)));
if (ficheErreur) {
var er = el('div', 'etat-vide');
er.appendChild(el('div', 'rond', icone('alerte')));
er.appendChild(el('h3', '', 'Casier indisponible'));
er.appendChild(el('p', '', ficheErreur));
var br = el('button', 'bouton', 'Réessayer');
br.addEventListener('click', function () { ficheErreur = null; dessinerFiche(); chargerFiche(); });
er.appendChild(br);
z.appendChild(er);
return;
}
if (!f) { z.appendChild(el('div', 'cj-attente')); return; }
var prisons = 0, mentions = 0, secondes = 0;
f.lignes.forEach(function (l) { if (l.genre === 'prison') { prisons++; secondes += l.secondes || 0; } else mentions++; });
if (!f.lignes.length) {
var vide = el('div', 'etat-vide');
vide.appendChild(el('div', 'rond', icone('coche')));
vide.appendChild(el('h3', '', 'Casier vierge'));
vide.appendChild(el('p', '', 'Aucune mise en cellule ni mention cette semaine pour ' + nom + '.'));
z.appendChild(vide);
} else {
var res = el('div', 'cj-resume');
res.appendChild(chiffre(prisons, prisons > 1 ? 'mises en cellule' : 'mise en cellule'));
res.appendChild(chiffre(mentions, mentions > 1 ? 'mentions' : 'mention'));
res.appendChild(chiffre(secondes ? fmt.duree(secondes) : '0', 'de prison cette semaine'));
z.appendChild(res);
z.appendChild(el('h2', 'titre-bloc cj-titre', 'Cette semaine'));
var l = el('div', 'cj-lignes defile');
f.lignes.forEach(function (x) { l.appendChild(ligneCasier(x)); });
z.appendChild(l);
}
if (!f.remise && GN.remise) f.remise = GN.remise;
if (f.remise) z.appendChild(el('div', 'cj-remise', [icone('horloge'), 'Tous les casiers repartent de zéro ' + fmt.echeance(f.remise) + '.']));
}
function ouvrirMention(dejaCochees) {
if (!choisi || choisi === GN.moi.sid) return;
var j = joueur(choisi) || {}, nom = (fiche && fiche.nom) || j.nom || 'ce joueur';
var coches = {}, nb = 0, cases = [];
MAX_INFRACTIONS = GN.bornes.infractions || MAX_INFRACTIONS; MAX_NOTE = GN.bornes.note || MAX_NOTE;      
var corps = el('div', 'cj-mention');
var grille = el('div', 'cj-familles');
var familles = GN.familles.length ? GN.familles : FAMILLES;
var parFamille = {};
GN.infractions.forEach(function (inf) {
var f = inf.famille || inf.categorie || FAMILLE_DE[inf.id] || 'autres';
(parFamille[f] = parFamille[f] || []).push(inf);
});
var rangees = COLONNES.map(function (c) { return c.slice(); });
Object.keys(parFamille).forEach(function (f) {          
var connue = false;
rangees.forEach(function (c) { if (c.indexOf(f) >= 0) connue = true; });
if (!connue) rangees[1].push(f);
});
var api;
function maj() {
cases.forEach(function (c) { c.el.classList.toggle('bloquee', nb >= MAX_INFRACTIONS && !coches[c.id]); });
api.info(nb ? fmt.pluriel(nb, 'infraction cochée', 'infractions cochées') + (nb >= MAX_INFRACTIONS ? ' (le maximum)' : '') : 'Coche au moins une infraction.');
api.bouton('ok').disabled = nb < 1;
}
rangees.forEach(function (col) {
var c = el('div', 'cj-colonne');
col.forEach(function (fid) {
var infs = parFamille[fid];
if (!infs) return;
var nomF = fid === 'autres' ? 'Autres' : fid;
familles.forEach(function (x) { if (x.id === fid) nomF = x.nom; });
c.appendChild(el('h3', 'titre-section cj-famille', nomF));
infs.forEach(function (inf) {
var b = el('button', 'coche');
b.appendChild(el('span', 'case', icone('coche')));
b.appendChild(el('span', 'libelle', inf.nom));
b.addEventListener('click', function () {
if (coches[inf.id]) { delete coches[inf.id]; nb--; }
else { if (nb >= MAX_INFRACTIONS) return; coches[inf.id] = true; nb++; }
b.classList.toggle('cochee', !!coches[inf.id]);
GN.son('clic');
maj();
});
cases.push({ id: inf.id, el: b });
c.appendChild(b);
});
});
grille.appendChild(c);
});
corps.appendChild(grille);
var champ = el('label', 'champ cj-champ-note');
var reste = el('span', 'reste', '0 / ' + MAX_NOTE);
champ.appendChild(el('span', 'etiquette', [el('span', '', 'Note (facultatif)'), reste]));
var note = el('input');
note.type = 'text'; note.maxLength = MAX_NOTE; note.placeholder = 'Lieu, circonstances, témoin…';
note.setAttribute('spellcheck', 'false'); note.setAttribute('autocomplete', 'off');
note.addEventListener('input', function () { reste.textContent = note.value.length + ' / ' + MAX_NOTE; });
champ.appendChild(note);
corps.appendChild(champ);
function valider(f) {
if (nb < 1) return;
var ids = GN.infractions.filter(function (i) { return coches[i.id]; }).map(function (i) { return i.id; });
var sid = choisi;
f.attente(true);
GN.demander('casier.ajouter', { sid: sid, infractions: ids, note: note.value.trim().slice(0, MAX_NOTE) }).then(function (d) {
f.fermer();
GN.son('valider');
GN.dire('Mention inscrite au casier de ' + nom + '.', 'ok');
if (choisi === sid && d && d.sid) recevoirFiche(d); else chargerFiche();
}, function (err) { f.attente(false); f.erreur(String(err)); });
}
note.addEventListener('keydown', function (ev) { if (ev.key === 'Enter') { ev.preventDefault(); valider(api); } });
api = GN.feuille({
titre: 'Ajouter une mention', largeur: 1040,
sous: 'Au casier de ' + nom + '. Une mention n\'entraîne ni peine ni amende : la prison reste au geôlier.',
contenu: corps,
boutons: [{ texte: 'Annuler', cle: 'non' }, { texte: 'Inscrire au casier', genre: 'principal', cle: 'ok', action: valider }]
});
if (dejaCochees && dejaCochees.length) cases.forEach(function (c) { if (dejaCochees.indexOf(c.id) >= 0) c.el.click(); });
maj();
}
function ouvrirEffacer(l) {
var corps = el('div', 'cj-effacement');
var rappel = el('div', 'cj-rappel');
rappel.appendChild(el('div', 'r1', (l.genre === 'prison' ? 'Mise en cellule' : 'Mention') + ' · ' + fmt.jour(l.t) + ' à ' + fmt.heure(l.t)));
rappel.appendChild(el('div', 'r2', liste(l.infractions).map(nomInfraction).join(' · ') || 'Aucune infraction précisée'));
corps.appendChild(rappel);
var champ = el('label', 'champ');
champ.appendChild(el('span', 'etiquette', [el('span', '', 'Motif')]));
var motif = el('input');
motif.type = 'text'; motif.maxLength = GN.bornes.motifMax || 120; motif.placeholder = 'Erreur de personne, doublon…';
motif.setAttribute('spellcheck', 'false'); motif.setAttribute('autocomplete', 'off');
champ.appendChild(motif);
var aide = el('div', 'aide', 'Le motif est écrit au journal de la gendarmerie, avec ton nom.');
champ.appendChild(aide);
corps.appendChild(champ);
var api;
function valider(f) {
var m = motif.value.trim();
var min = GN.bornes.motifMin || 4;
if (m.length < min) { champ.classList.add('erreur'); aide.textContent = 'Écris un motif de ' + min + ' caractères au moins.'; GN.focus(motif); return; }
var sid = choisi;
f.attente(true);
GN.demander('casier.effacer', { id: l.id, motif]====]

