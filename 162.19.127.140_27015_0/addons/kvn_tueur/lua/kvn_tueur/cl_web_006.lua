-- oink.industries
-- lua source: addons/kvn_tueur/lua/kvn_tueur/cl_web_006.lua

KvnTueur = KvnTueur or {}
KvnTueur.Web = KvnTueur.Web or {}
KvnTueur.Web[6] = [====[
ujourd'hui" : KTT.jour(t)));
}
if (m.de === 'systeme') { zone.appendChild(el('div', 'm-systeme', String(m.texte || ''))); return; }
var cote = m.de === 'moi' ? 'moi' : 'lui';
if (m.texte) zone.appendChild(el('div', 'bulle ' + cote, String(m.texte)));
var suivant = msgs[i + 1];
if (!suivant || suivant.de !== m.de || nombre(suivant.t) - t > 300) zone.appendChild(el('div', 'm-heure chiffres ' + cote, KTT.heure(t)));
});
if (KTT.rdvActif(c)) zone.appendChild(carteRdv(c));
setTimeout(function () { zone.scrollTop = zone.scrollHeight; }, 0);
if (nombre(c.nonLus) > 0 && !luDemande[c.id]) {
luDemande[c.id] = true;
KTT.demander('tueur.lu', { id: c.id }).then(function () { luDemande[c.id] = false; }, function () { luDemande[c.id] = false; });
}
}
KTT.ouvrirMessages = function (id) {
var c = KTT.contrat(id);
if (!c || c.pnj) return;
var sig = null, zone = null;
var cle = String(c.id);
var obj = KTT.feuille({
classe: 'large haute',
maj: function () {
var x = KTT.contrat(id);
if (!x) { obj.fermer(); return; }
var s = JSON.stringify([x.messages, x.rdv, x.nonLus, KTT.genre(x)]);
if (s !== sig) { sig = s; c = x; remplirFil(zone, x); }
},
contenu: function (f) {
var g = KTT.genre(c);
var tete = el('div', '', [el('h2', 'serif', KTT.nomClient(c)), el('p', 'f-sous', 'Contrat sur ' + ((c.cible && c.cible.nom) || 'ta cible') + ' · ' + KTT.dollars(g === 'offre' ? c.monOffre.montant : c.mise))]);
zone = el('div', 'fil defile');
sig = JSON.stringify([c.messages, c.rdv, c.nonLus, g]);
remplirFil(zone, c);
var bas;
if (g === 'encours' || g === 'offre') {
bas = el('div', 'composer');
if (g === 'encours') bas.appendChild(bouton('btn glacier carre', icone('lieu'), function () { f.fermer(); KTT.ouvrirRdv(c.id); }, 'Proposer un rendez-vous'));
var s = el('div', 'saisie');
var inp = el('input');
inp.type = 'text'; inp.maxLength = KTT.longueur('chat', 240); inp.placeholder = 'Écris au client…';
inp.value = brouillons[cle] || '';
inp.addEventListener('input', function () { brouillons[cle] = inp.value; });
s.appendChild(inp);
bas.appendChild(s);
var env = bouton('btn plein carre', icone('envoyer'), function (b) {
var texte = inp.value.trim();
if (!texte) return;
KTT.action('tueur.message', { id: c.id, texte: texte }, b, function () { inp.value = ''; delete brouillons[cle]; }, false);
}, 'Envoyer');
env.classList.add('garde-champ');
inp.addEventListener('keydown', function (e) { if (e.key === 'Enter') { e.preventDefault(); env.click(); } });
bas.appendChild(env);
} else bas = el('div', 'fil-ferme', 'Accepte le contrat ou fais une offre pour écrire au client.');
return [tete, zone, bas];
}
});
return obj;
};
var DANS = [5, 10, 15, 30, 60];
KTT.ouvrirRdv = function (id) {
var c = KTT.contrat(id);
if (!c) return;
var point = null, dans = 15, plan = null;
KTT.feuille({
classe: 'large',
titre: 'Proposer un rendez-vous',
sous: 'Choisis le point sur le plan, donne-lui un nom et l’heure. ' + KTT.nomClient(c) + ' accepte ou refuse.',
fermable: false,
surFermeture: function () { if (plan) plan.detruire(); setTimeout(function () { KTT.ouvrirMessages(c.id); }, 0); },
contenu: function (f) {
var mini = el('div', 'carte-mini');
var aide = el('div', 'aide-carte', 'Clique sur le plan pour poser le point');
var err = el('div', 'erreur-champ');
if (KTT.carte) {
setTimeout(function () {
plan = KTT.plan(mini, { clic: function (x, y) { point = { x: x, y: y }; plan.choix(x, y); aide.textContent = 'Point posé. Clique ailleurs pour le déplacer.'; err.textContent = ''; } });
if (KTT.position) plan.moi(KTT.position);
mini.appendChild(aide);
}, 0);
} else mini.appendChild(el('div', 'vide-etat petit', [el('h3', '', 'Plan indisponible'), el('p', '', 'Le plan de Rockford n’est pas encore arrivé.')]));
var ligneChamps = el('div', 'champs-ligne');
var c1 = el('div', 'champ');
c1.style.flex = '1';
c1.appendChild(el('label', '', 'Nom du lieu'));
var s = el('div', 'saisie');
var inp = el('input');
inp.type = 'text'; inp.maxLength = 40; inp.placeholder = 'Ex. Parking du port, côté hangars';
s.appendChild(inp);
c1.appendChild(s);
var c2 = el('div', 'champ');
c2.style.width = '370px';
c2.appendChild(el('label', '', 'Dans'));
var seg = el('div', 'segments');
DANS.forEach(function (m) {
seg.appendChild(bouton(m === dans ? 'actif' : '', m + ' min', function (b) {
dans = m;
var l = seg.children;
for (var i = 0; i < l.length; i++) l[i].classList.toggle('actif', l[i] === b);
}));
});
c2.appendChild(seg);
ligneChamps.appendChild(c1);
ligneChamps.appendChild(c2);
var ok = bouton('btn plein', 'Proposer le rendez-vous', function (b) {
var nom = inp.value.trim();
if (!point) { err.textContent = 'Pose d’abord le point sur le plan.'; KTT.son('erreur'); return; }
if (!nom) { err.textContent = 'Donne un nom au lieu, le client doit le reconnaître.'; s.classList.add('faux'); KTT.son('erreur'); return; }
KTT.action('tueur.rdv', { id: c.id, nom: nom, x: point.x, y: point.y, z: 0, dans: dans }, b, function () {
f.fermer(); KTT.avis('Rendez-vous proposé.', 'info');
});
});
inp.addEventListener('input', function () { s.classList.remove('faux'); err.textContent = ''; });
return [mini, ligneChamps, err, KTT.pied([bouton('btn texte', 'Annuler', function () { f.fermer(); }), ok])];
}
});
};
})();
(function () {
'use strict';
var KTT = window.KTT, el = KTT.el, bouton = KTT.bouton, icone = KTT.icone, nombre = KTT.nombre;
var SVG = 'http://www.w3.org/2000/svg';
function svg(vb, contenu) {
var s = document.createElementNS(SVG, 'svg');
s.setAttribute('viewBox', vb);
s.innerHTML = contenu;
return s;
}
var FLECHE = '<circle cx="15" cy="15" r="13" fill="rgba(111,211,255,.16)" stroke="rgba(111,211,255,.55)" stroke-width="1"/><path d="M15 5.5l6.6 16.2-6.6-3.6-6.6 3.6z" fill="#F2EEE8" stroke="#0B0B0E" stroke-width="1.4" stroke-linejoin="round"/>';
function epingle(c) { return '<path d="M12 29s-9-9.3-9-16.2a9 9 0 0118 0C21 19.7 12 29 12 29z" fill="' + c + '" stroke="#0B0B0E" stroke-width="1.4"/><circle cx="12" cy="12.6" r="3.4" fill="#0B0B0E"/>'; }
var EPINGLE = epingle('#6FD3FF'), EPINGLE_OK = epingle('#3CF2B0');
var EPINGLE_CHOIX = '<path d="M14 33S3.5 22.3 3.5 14.3a10.5 10.5 0 0121 0C24.5 22.3 14 33 14 33z" fill="#6FD3FF" stroke="#0B0B0E" stroke-width="1.4"/><circle cx="14" cy="14.6" r="3.8" fill="#0B0B0E"/>';
KTT.plan = function (zone, opts) {
opts = opts || {};
var c = KTT.carte;
var p = { k: 1, x: 0, y: 0, w: 0, h: 0, kmin: 0.1, pret: false, liste: [], pos: null, choix: null, gauche: opts.gauche || 0 };
var plan = el('div', 'plan');
var img = el('img');
img.alt = ''; img.draggable = false;
plan.appendChild(img);
var couche = el('div', 'marques');
zone.appendChild(plan);
zone.appendChild(couche);
var moi = null;
function versImage(wx, wy) {
return { u: (nombre(wx) - c.minX) / ((c.maxX - c.minX) || 1) * p.w, v: (c.maxY - nombre(wy)) / ((c.maxY - c.minY) || 1) * p.h };
}
function versMonde(u, v) {
return { x: c.minX + u / p.w * (c.maxX - c.minX), y: c.maxY - v / p.h * (c.maxY - c.minY) };
}
function versEcran(wx, wy) { var i = versImage(wx, wy); return { x: p.x + i.u * p.k, y: p.y + i.v * p.k }; }
function borner() {
var zw = zone.clientWidth, zh = zone.clientHeight, lw = p.w * p.k, lh = p.h * p.k;
var libre = zw - p.gauche;
if (lw <= libre) p.x = p.gauche + (libre - lw) / 2; else p.x = Math.min(p.gauche + libre * 0.35, Math.max(zw - libre * 0.35 - lw, p.x));
if (lh <= zh) p.y = (zh - lh) / 2; else p.y = Math.min(zh * 0.35, Math.max(zh * 0.65 - lh, p.y));
}
function poser(m, wx, wy) {
var e = versEcran(wx, wy);
m.style.transform = 'translate(' + Math.round(e.x) + 'px, ' + Math.round(e.y) + 'px)';
var g = e.x > zone.clientWidth - 230;
if (m._g !== g) { m._g = g; m.classList.toggle('gauche', g); }
}
function appliquer() {
if (!p.pret) return;
borner();
plan.style.transform = 'translate(' + Math.round(p.x * 10) / 10 + 'px, ' + Math.round(p.y * 10) / 10 + 'px) scale(' + p.k + ')';
var l = couche.children;
for (var i = 0; i < l.length; i++) { var m = l[i]; if (m._x !== undefined) poser(m, m._x, m._y); }
}
function ajuster() {
if (p.pret) return true;
if (!img.naturalWidth || !zone.clientWidth) return false;
p.w = img.naturalWidth; p.h = img.naturalHeight;
p.kfit = Math.min((zone.clientWidth - p.gauche) / p.w, zone.clientHeight / p.h);
p.kmin = p.kfit * 0.9;
p.k = p.kfit;
p.pret = true;
zone.classList.add('plan-pret');
appliquer();
if (p.attente) { var a = p.attente; p.attente = null; p.centrer(a[0], a[1], a[2]); }
return true;
}
img.addEventListener('load', function () { if (!ajuster()) setTimeout(ajuster, 50); });
img.src = c.url;
if (img.complete && img.naturalWidth) ajuster();
else if (img.complete) setTimeout(ajuster, 0);
p.zoomer = function (f, mx, my) {
if (!p.pret) return;
if (mx === undefined) { mx = zone.clientWidth / 2; my = zone.clientHeight / 2; }
var k = Math.max(p.kmin, Math.min(p.kfit * 8, p.k * f));
p.x = mx - (mx - p.x) * (k / p.k);
p.y = my - (my - p.y) * (k / p.k);
p.k = k;
appliquer();
};
p.centrer = function (wx, wy, zoom) {
if (!p.pret) { p.attente = [wx, wy, zoom]; return; }
if (zoom) p.k = Math.max(p.k, p.kfit * zoom);
var i = versImage(wx, wy);
p.x = p.gauche + (zone.clientWidth - p.gauche) / 2 - i.u * p.k;
p.y = zone.clientHeight / 2 - i.v * p.k;
appliquer();
};
function marque(genre, x, y, nom, temps) {
var m = el('div', 'marque ' + genre);
m._x = nombre(x); m._y = nombre(y);
if (genre === 'balise') m.appendChild(el('div', 'm-forme m-balise'));
else if (genre === 'rdv') m.appendChild(el('div', 'm-forme m-rdv', svg('0 0 24 30', EPINGLE)));
else if (genre === 'rdv ok') m.appendChild(el('div', 'm-forme m-rdv', svg('0 0 24 30', EPINGLE_OK)));
else if (genre === 'choix') m.appendChild(el('div', 'm-forme m-choix', svg('0 0 28 34', EPINGLE_CHOIX)));
if (nom) {
var n = el('div', 'm-nom', String(nom));
if (temps) n.appendChild(temps);
m.appendChild(n);
}
return m;
}
p.marques = function (liste) {
var l = couche.querySelectorAll('.marque:not(.moi)');
for (var i = 0; i < l.length; i++) couche.removeChild(l[i]);
(liste || []).forEach(function (d) { couche.insertBefore(marque(d.genre, d.x, d.y, d.nom, d.temps), moi); });
appliquer();
};
p.moi = function (pos) {
p.pos = pos;
if (!pos || pos.x === undefined) { if (moi) { couche.removeChild(moi); moi = null; } return; }
if (!moi) {
moi = el('div', 'marque moi', el('div', 'm-forme m-moi', svg('0 0 30 30', FLECHE)));
couche.appendChild(moi);
}
moi._x = nombre(pos.x); moi._y = nombre(pos.y);
moi.firstChild.firstChild.style.transform = 'rotate(' + Math.round(90 - nombre(pos.cap)) + 'deg)';
if (p.pret) poser(moi, moi._x, moi._y);
};
p.choix = function (x, y) {
var l = couche.querySelector('.marque.choix');
if (l) couche.removeChild(l);
if (x === null || x === undefined) return;
couche.appendChild(marque('choix', x, y));
appliquer();
};
var prise = null;
function mesure() {
var r = zone.getBoundingClientRect(), h = document.documentElement, z = parseFloat(h.style.zoom) || 1;
var q = h.getBoundingClientRect().width / (h.offsetWidth || 1);
var k = Math.abs(q - 1) <= Math.abs(q - z) ? z : 1;
return { x: r.left * k, y: r.top * k, s: (r.width * k / (zone.offsetWidth || 1)) || 1 };
}
zone.addEventListener('wheel', function (e) {
if (e.target.closest && e.target.closest('.panneau-terrain')) return;
e.preventDefault();
var m = mesure();
p.zoomer(e.deltaY < 0 ? 1.25 : 0.8, (e.clientX - m.x) / m.s, (e.clientY - m.y) / m.s);
}, { passive: false });
zone.addEventListener('mousedown', function (e) {
if (e.button !== 0 || !p.pret) return;
if (e.target.closest && (e.target.closest('.legende') || e.target.closest('.zoom') || e.target.closest('.panneau-terrain'))) return;
prise = { x: e.clientX, y: e.clientY, px: p.x, py: p.y, bouge: false, s: mesure().s };
zone.classList.add('prise');
});
function bouge(e) {
if (!prise) return;
var dx = (e.clientX - prise.x) / prise.s, dy = (e.clientY - prise.y) / prise.s;
if (Math.abs(dx) + Math.abs(dy) > 4) prise.bouge = true;
if (prise.bouge) { p.x = prise.px + dx; p.y = prise.py + dy; appliquer(); }
}
function lache(e) {
if (!prise) return;
var pr = prise; prise = null;
zone.classList.remove('prise');
if (!pr.bouge && opts.clic) {
var m = mesure();
var u = ((e.clientX - m.x) / m.s - p.x) / p.k, v = ((e.clientY - m.y) / m.s - p.y) / p.k;
if (u >= 0 && v >= 0 && u <= p.w && v <= p.h) { var w = versMonde(u, v); opts.clic(Math.round(w.x), Math.round(w.y)); }
}
}
document.addEventListener('mousemove', bouge);
document.addEventListener('mouseup', lache);
p.detruire = function () { document.removeEventListener('mousemove', bouge); document.removeEventListener('mouseup', lache); };
return p;
};
KTT.rendezVous = function () {
var l = [];
KTT.contrats().forEach(function (c) { if (c.mien && KTT.rdvActif(c)) l.push({ c: c, r: c.rdv }); });
return l.sort(function (a, b) { return nombre(a.r.heure) - nombre(b.r.heure); });
};
var plan = null, zonePlan = null, carteN = 0, planN = -1, onglet = 'carte', demandeSac = false;
var TENUES = [
{ genre: 'livreur', nom: 'Livreur', icone: 'colis' },
{ genre: 'entretien', nom: "Agent d'entretien", icone: 'balai' }
];
function actifs(l) { return KTT.liste(l).filter(function (x) { return x && nombre(x.fin) > KTT.maintenant(); }); }
function balises() { return actifs(KTT.gadgets && KTT.gadgets.balises); }
function parId(id) {
var l = balises();
for (var i = 0; i < l.length; i++) if (String(l[i].id) === String(id)) return l[i];
return null;
}
function ligneP(signe, texte, sous, droite, action) {
var contenu = [el('span', 'pt-signe', signe), el('div', 'pt-texte', [el('div', 'coupe', texte), sous ? el('div', 'pt-sous coupe', sous) : null]), droite];
return action ? bouton('pt-ligne', contenu, action) : el('div', 'pt-ligne', contenu);
}
function groupe(titre, droite) { return el('div', 'pt-groupe', [el('span', '', titre), droite ? el('span', 'chiffres', droite) : null]); }
function marquesTerrain() {
var m = [];
balises().forEach(function (b) { m.push({ genre: 'balise', x: b.x, y: b.y, nom: b.nom || 'Véhicule', temps: KTT.compte(b.fin, { fini: 'éteinte' }) }); });
KTT.rendezVous().forEach(function (x) { m.push({ genre: x.r.statut === 'accepte' ? 'rdv ok' : 'rdv', x: x.r.x, y: x.r.y, nom: x.r.nom || 'Rendez-vous', temps: el('span', '', KTT.heure(x.r.heure)) }); });
return m;
}
function surLaCarte(corps) {
var bl = balises(), rv = KTT.rendezVous();
corps.appendChild(ligneP(svg('0 0 30 30', FLECHE), 'Ta position', KTT.position ? null : 'en attente du GPS', null, function () { if (KTT.position && plan) plan.centrer(KTT.position.x, KTT.position.y, 2.5); }));
corps.appendChild(groupe('Balises', bl.length ? String(bl.length) : null));
if (!bl.length) corps.appendChild(el('div', 'pt-vide', 'Aucune balise ne suit de véhicule.'));
bl.forEach(function (b) {
corps.appendChild(ligneP(el('i', 'point glacier'), b.nom || 'Véhicule', null, KTT.compte(b.fin, { classes: 'pt-temps', fini: 'éteinte', rouge: 60 }), function () {
var v = parId(b.id) || b;
if (plan) plan.centrer(v.x, v.y, 2.5);
}));
});
corps.appendChild(groupe('Rendez-vous', rv.length ? String(rv.length) : null));
if (!rv.length) corps.appendChild(el('div', 'pt-vide', 'Aucun rendez-vous prévu.'));
rv.forEach(function (x) {
var ok = x.r.statut === 'accepte';
corps.appendChild(ligneP(svg('0 0 24 30', ok ? EPINGLE_OK : EPINGLE), x.r.nom || 'Rendez-vous', ok ? 'confirmé' : 'à confirmer', el('span', 'pt-temps', KTT.heure(x.r.heure)), function () { if (plan) plan.centrer(x.r.x, x.r.y, 2.5); }));
});
}
function sac(corps) {
var g = KTT.gadgets;
if (!g) {
corps.appendChild(el('div', 'pt-vide', 'Inventaire du sac…'));
if (!demandeSac) {
demandeSac = true;
KTT.demander('tueur.gadgets', {}).then(function (d) { demandeSac = false; if (!KTT.gadgets) KTT.recevoir('gadgets', d); }, function () { demandeSac = false; });
}
return;
}
var bl = actifs(g.balises), mi = actifs(g.micros);
corps.appendChild(groupe('Balises GPS', nombre(g.balisesRestantes) + ' en poche'));
if (!bl.length) corps.appendChild(el('div', 'pt-vide', 'Colle-la sous un véhicule : tu le suis sur la carte.'));
bl.forEach(function (b) {
corps.appendChild(ligneP(el('i', 'point glacier'), b.nom || 'Véhicule', KTT.compte(b.fin, { avant: 'émet encore ', fini: 'éteinte', rouge: 60 }),
bouton('btn petit glacier carre', icone('gps'), function () { var v = parId(b.id) || b; KTT.gps(b.nom || 'Balise', v.x, v.y, v.z); }, 'GPS')));
});
corps.appendChild(groupe('Micros', nombre(g.microsRestants) + ' en poche'));
if (!mi.length) corps.appendChild(el('div', 'pt-vide', 'Cache-le dans une pièce pour entendre les voix.'));
mi.forEach(function (m) {
var on = !!m.ecoute;
var bas = bouton('bascule' + (on ? ' oui' : ''), null, function (b) {
var voulu = !b.classList.contains('oui');
b.classList.toggle('oui', voulu);
KTT.action('tueur.ecoute', { id: m.id, actif: voulu }, b, null, false).then(function (d) { if (d === undefined) b.classList.toggle('oui', !voulu); });
}, on ? "Couper l'écoute" : "Ouvrir l'écoute");
bas.setAttribute('role', 'switch');
bas.setAttribute('aria-checked', on ? 'true' : 'false');
corps.appendChild(ligneP(icone('micro'), m.lieu || 'Micro', KTT.compte(m.fin, { avant: on ? 'à l’écoute · ' : 'coupé · ', fini: 'muet', rouge: 60 }), bas));
});
corps.appendChild(groupe('Poison'));
var n = nombre(g.poisons);
corps.appendChild(ligneP(icone('fiole'), n ? n + (n > 1 ? ' doses en poche' : ' dose en poche') : 'Fiole vide', n ? 'une dose par cible' : 'rechargée à ta prochaine apparition', null));
corps.appendChild(groupe('Tenue de couverture'));
var t = g.tenue && nombre(g.tenue.fin) > KTT.maintenant() ? g.tenue : null;
if (t) {
var def = null;
TENUES.forEach(function (x) { if (x.genre === t.genre) def = x; });
corps.appendChild(ligneP(icone('tenue'), def ? def.nom : 'Tenue', KTT.compte(t.fin, { avant: 'encore ', fini: 'terminée', rouge: 60 }),
bouton('btn petit second', 'Retirer', function (b) { KTT.action('tueur.tenue', { genre: 'retirer' }, b, function () { KTT.avis('Tenue retirée.'); }); })));
} else {
var attente = nombre(g.tenueProchaine) > KTT.maintenant();
var tn = el('div', 'tenues');
TENUES.forEach(function (x) {
var b = bouton('btn petit second', [icone(x.icone), x.nom], function (bt) {
KTT.action('tueur.tenue', { genre: x.genre }, bt, function () { KTT.avis('Tenue enfilée : ' + x.nom + '.'); });
});
if (attente) b.disabled = true;
tn.appendChild(b);
});
corps.appendChild(tn);
if (attente) corps.appendChild(KTT.compte(g.tenueProchaine, { balise: 'div', classes: 'pt-vide', avant: 'Prochaine tenue dans ', fini: 'disponible' }));
}
}
function signaturePanneau() {
var g = KTT.gadgets;
return [onglet, !!KTT.position, !!g,
balises().map(function (b) { return [b.id, b.nom]; }),
g ? actifs(g.micros).map(function (m) { return [m.id, m.lieu, !!m.ecoute]; }) : 0,
g ? [nombre(g.poisons), nombre(g.balisesRestantes), nombre(g.microsRestants),
g.tenue && nombre(g.tenue.fin) > KTT.maintenant() ? String(g.tenue.genre) : '', nombre(g.tenueProchaine) > KTT.maintenant()] : 0,
KTT.rendezVous().map(function (x) { return [x.c.id, x.r.statut, x.r.heure, x.r.nom]; })];
}
function oublierPlan() {
if (plan) plan.detruire();
plan = null; zonePlan = null; planN = -1;
}
KTT.ecran('terrain', {
titre: 'Terrain', icone: 'carte', ordre: 3,
entrer: function (o) { if (o.sac) onglet = 'sac'; KTT.carteVisible(true); },
sortir: function () { KTT.carteVisible(false); oublierPlan(); },
signature: function () { return JSON.stringify([carteN, !!KTT.carte, signaturePanneau()]); },
rendre: function (r) {
var cadre = el('div', 'cadre');
r.appendChild(cadre);
var zone;
if (KTT.carte) {
if (plan && zonePlan && planN === carteN) {
zone = zonePlan;
var ancien = zone.querySelector('.panneau-terrain');
if (ancien) zone.removeChild(ancien);
cadre.appendChild(zone);
} else {
oublierPlan();
zone = zonePlan = el('div', 'carte-zone');
cadre.appendChild(zone);
plan = KTT.plan(zone, { gauche: 336 });
planN = carteN;
var z = el('div', 'zoom');
z.appendChild(bouton('', icone('plus'), function () { if (plan) plan.zoomer(1.4); }, 'Zoomer'));
z.appendChild(bouton('', icone('moins'), function () { if (plan) plan.zoomer(1 / 1.4); }, 'Dézoomer'));
z.appendChild(bouton('', icone('viser'), function () { if (KTT.position && plan) plan.centrer(KTT.position.x, KTT.position.y, 2.5); else KTT.avis('Position pas encore reçue.', 'erreur'); }, 'Centrer sur moi'));
zone.appendChild(z);
}
plan.marques(marquesTerrain());
plan.moi(KTT.position);
} else {
oublierPlan();
zone = el('div', 'carte-zone sans-plan');
cadre.appendChild(zone);
zone.appendChild(el('div', 'vide-etat', [el('h3', '', 'Plan indisponible.'), el('p', '', 'Le plan de Rockford n’est pas encore arrivé sur la tablette.')]));
}
var pan = el('div', 'panneau-terrain');
var seg = el('div', 'segments');
[['carte', 'Sur la carte'], ['sac', 'Mon sac']].forEach(function (o) {
seg.appendChild(bouton(onglet === o[0] ? 'actif' : '', o[1], function () { onglet = o[0]; KTT.redessiner(); }));
});
pan.appendChild(seg);
var corps = el('div', 'pt-corps defile');
corps.setAttribute('data-defile', 'terrain-' + onglet);
if (onglet === 'sac') sac(corps); else surLaCarte(corps);
pan.appendChild(corps);
zone.appendChild(pan);
}
});
KTT.ecouter('carte', 'terrain', function () { carteN++; });
function suivre() { if (plan && KTT.courant() === 'terrain') plan.marques(marquesTerrain()); }
KTT.ecouter('gadgets', 'terrain', suivre);
KTT.ecouter('tueur', 'terrain', suivre);
var positionVue = false;
KTT.ecouter('position', 'terrain', function (d) {
if (KTT.courant() !== 'terrain') return;
if (plan) plan.moi(d);
if (!!d !== positionVue) { positionVue = !!d; KTT.rafraichir(); }
});
})();
(function () {
'use strict';
var KTT = window.KTT, el = KTT.el, bouton = KTT.bouton, icone = KTT.icone, nombre = KTT.nombre;
var classement = null, classementT = 0, edition = false, corpsClassement = null;
var focusCode = false;              
var CHIFFRES = ['Zéro', 'Un', 'Deux', 'Trois', 'Quatre', 'Cinq', 'Six'];
function decimal(n, d) {
n = nombre(n);
return (Math.round(n * Math.pow(10, d)) / Math.pow(10, d)).toString().replace('.', ',');
}
function gainContrat(c) {
var g = nombre(c.mise);
KTT.liste(c.conditions).forEach(function (x) { if (x && x.tenue) g += nombre(x.bonus); });
return g;
}
function reussi(c) { return !!c.resultat || c.etat === 'execute' || c.etat === 'reussi'; }
function identite(moi) {
var b = el('div', 'identite');
var g = el('div', 'id-gauche');
if (edition) {
var s = el('div', 'saisie');
var inp = el('input');
inp.type = 'text'; inp.maxLength = KTT.longueur('code', 18); inp.value = moi.code || ''; inp.setAttribute('aria-label', 'Nom de code');
s.appendChild(inp);
var ok = bouton('btn plein', 'Enregistrer', function (bt) {
var code = inp.value.trim().replace(/\s+/g, ' ');
var min = nombre(KTT.regle('codeMin', 3), 3);
if (code.length < min) {
s.classList.add('faux');
KTT.avis((CHIFFRES[min] || String(min)) + ' caractères au moins.', 'erreur');
return;
}
KTT.action('tueur.code', { code: code }, bt, function () { edition = false; KTT.avis('Nom de code changé.'); KTT.redessiner(); KTT.dessinerCote(true); });
});
ok.classList.add('garde-champ');
inp.addEventListener('input', function () { s.classList.remove('faux'); });
inp.addEventListener('keydown', function (e) { if (e.key === 'Enter') ok.click(); });
g.appendChild(el('div', 'id-code edition-code', [s, ok, bouton('btn texte', 'Annuler', function () { edition = false; KTT.redessiner(); })]));
g.appendChild(el('div', 'id-grade', 'Le nom que voient les clients, et la cible sur ta carte de visite.'));
if (focusCode) {
focusCode = false;
setTimeout(function () { if (document.body.contains(inp) && document.activeElement !== inp) KTT.focus(inp); }, 0);
}
} else {
g.appendChild(el('div', 'id-code', [el('div', 'nom-code coupe', moi.code || 'Sans nom'), bouton('btn petit texte carre crayon', icone('crayon'), function () { edition = true; focusCode = true; KTT.redessiner(); }, 'Changer de nom de code')]));
g.appendChild(el('div', 'id-grade', ['Grade ', el('b', '', moi.grade || 'Inconnu')]));
}
b.appendChild(g);
var d = el('div', 'id-droite');
var total = nombre(moi.total);
var actuel = 0;
KTT.grades().forEach(function (x) { if (total >= x[0]) actuel = x[0]; });
var bar = el('div', 'barre-grade');
var i = el('i');
if (moi.suivant && nombre(moi.suivant.min) > total) {
var f = Math.max(0, Math.min(1, (total - actuel) / ((nombre(moi.suivant.min) - actuel) || 1)));
i.style.width = Math.round(f * 1000) / 10 + '%';
bar.appendChild(i);
var reste = nombre(moi.suivant.min) - total;
d.appendChild(bar);
d.appendChild(el('div', 'barre-legende', [el('span', '', decimal(total, 2) + ' / ' + nombre(moi.suivant.min)),
el('span', '', moi.suivant.nom + ' dans ' + decimal(reste, 2) + ' contrat' + (reste > 1 ? 's' : ''))]));
} else {
i.style.width = '100%';
bar.appendChild(i);
d.appendChild(bar);
d.appendChild(el('div', 'barre-legende', [el('span', '', 'Grade le plus haut'), el('span', '', decimal(total, 2) + ' contrats')]));
}
b.appendChild(d);
return b;
}
function chiffres(moi) {
var g = el('div', 'chiffres-ligne');
function ch(lab, val) { g.appendChild(el('div', 'chiffre', [el('div', 'ch-val', val), el('div', 'ch-lab', lab)])); }
ch('Contrats réussis', String(nombre(moi.reussis)));
ch('Témoins réduits au silence', String(nombre(moi.pnj)));
ch('Note moyenne', nombre(moi.etoiles) ? [decimal(moi.etoiles, 1), KTT.etoiles(Math.round(nombre(moi.etoiles)), 'moyennes')] : '—');
ch('Gagné au total', el('span', 'c-or', KTT.dollars(moi.gains)));
return g;
}
function ouvrirClassement(moi) {
demanderClassement(true);
KTT.feuille({ titre: 'Classement des tueurs', sous: 'Contrats réussis, un témoin compte pour un quart.', maj: function () {}, contenu: function () {
var b = el('div', 'f-corps defile');
b.style.marginTop = '12px';
remplirClassement(b, moi);
corpsClassement = b;
return b;
} });
}
function remplirClassement(b, moi) {
if (!classement) { b.appendChild(el('p', 'vide-ligne', 'Chargement du classement.')); return b; }
var l = KTT.liste(classement.lignes);
if (!l.length) { b.appendChild(el('p', 'vide-ligne', 'Personne n’a encore rempli de contrat.')); return b; }
function rang(n, code, grade, reussis, estMoi) {
return el('div', 'classement-ligne' + (estMoi ? ' moi' : ''), [
el('span', 'cl-rang', String(n)),
el('div', 'cl-code coupe', [code || '—', el('div', 'cl-grade', grade || '')]),
el('div', 'cl-nb', nombre(reussis) + ' contrat' + (nombre(reussis) > 1 ? 's' : ''))]);
}
l.slice(0, 8).forEach(function (x, i) {
b.appendChild(rang(i + 1, x.code, x.grade, x.reussis, classement.moi === i + 1 || (x.code && x.code === moi.code)));
});
if (classement.moi > 8) b.appendChild(rang(classement.moi, moi.code || 'Toi', moi.grade, moi.reussis, true));
return b;
}
function chasse(moi) {
var h = KTT.historique().filter(reussi).sort(function (a, b) { return nombre(b.resultat && b.resultat.t) - nombre(a.resultat && a.resultat.t); });
var d = el('div', '');
var rang = classement && classement.moi ? ' · ' + classement.moi + (classement.moi === 1 ? 'er' : 'e') : '';
d.appendChild(el('div', 'titre-bloc', [el('h2', '', 'Tableau de chasse' + (h.length ? ' · ' + h.length : '')),
bouton('btn petit second', 'Classement' + rang, function () { ouvrirClassement(moi); })]));
if (!h.length) {
d.appendChild(el('div', 'chasse-vide', [el('h3', '', 'Chaque cible exécutée prend sa place ici.'), el('p', '', 'Sa photo barrée, la date, la somme, ta note.')]));
return d;
}
var g = el('div', 'trophees');
h.forEach(function (c) {
var res = c.resultat || {};
var t = el('div', 'trophee');
t.appendChild(KTT.portrait(c.cible, 'p-trophee', true));
t.appendChild(el('div', 'tr-nom coupe', (c.cible && c.cible.nom) || 'Inconnu'));
t.appendChild(el('div', 'legende-photo', [res.t ? KTT.jourCourt(res.t) + ', ' + KTT.heure(res.t) : '', nombre(res.distance) ? el('span', 'sep', ' · ') : null, nombre(res.distance) ? Math.round(nombre(res.distance)) + ' m' : null]));
t.appendChild(el('div', 'tr-bas', [el('span', '', KTT.dollars(gainContrat(c))), KTT.etoiles(res.etoiles)]));
g.appendChild(t);
});
d.appendChild(g);
return d;
}
function demanderClassement(force) {
if (!force && Date.now() - classementT < 60000) return;
classementT = Date.now();
KTT.demander('tueur.classement', {}).then(function (d) {
classement = d || { lignes: [] };
if (KTT.courant() === 'carnet' && !edition) KTT.redessiner();
var f = corpsClassement;
if (f && document.body.contains(f) && KTT.etat) { KTT.vider(f); remplirClassement(f, KTT.etat.moi || {}); }
}, function () { classementT = 0; });
}
KTT.editerCode = function () { edition = true; focusCode = true; KTT.aller('carnet'); };
KTT.ecran('carnet', {
titre: 'Carnet', icone: 'carnet', ordre: 4,
entrer: function () { demanderClassement(false); },
sortir: function () { edition = false; },
signature: function () {
return JSON.stringify([KTT.etat && KTT.etat.moi, KTT.historique().length, KTT.historique()[0] && KTT.historique()[0].id, edition, KTT.grades()]);
},
rendre: function (r) {
var cadre = el('div', 'cadre');
r.appendChild(cadre);
if (!KTT.etat) { cadre.appendChild(el('div', 'vide-etat', [el('h3', '', 'Connexion…')])); return; }
var moi = KTT.etat.moi || {};
var c = el('div', 'carnet defile');
c.setAttribute('data-defile', 'carnet');
c.appendChild(identite(moi));
c.appendChild(chiffres(moi));
c.appendChild(chasse(moi));
cadre.appendChild(c);
}
});
})();
(function () {
'use strict';
var KTT = window.KTT, el = KTT.el, bouton = KTT.bouton, nombre = KTT.nombre;
var anim = 0, minuteries = [];
var COMPTE = 1000;                  
function trouver(id) {
var l = KTT.contrats().concat(KTT.historique());
for (var i = 0; i < l.length; i++) if (String(l[i].id) === String(id)) return l[i];
return null;
}
function grade(G, total) {
var i = 0;
G.forEach(function (g, k) { if (total >= g[0]) i = k; });
return i;
}
function part(G, total) {
var i = grade(G, total), bas = G[i][0], haut = G[i + 1] ? G[i + 1][0] : bas + 1;
return G[i + 1] ? Math.max(0, Math.min(1, (total - bas) / (haut - bas))) : 1;
}
function legende(G, total) {
var i = grade(G, total), s = G[i + 1];
return [G[i][1], s ? String(Math.round(nombre(total) * 100) / 100).replace('.', ',') + ' / ' + s[0] : 'Grade le plus haut'];
}
function plus(ms, f) { minuteries.push(setTimeout(f, ms)); }
KTT.argentRecu = function (d) {
var zone = document.getElementById('argent');
KTT.fermerFeuilles();
fermer();
var id = ++anim;
var c = trouver(d.id);
var cible = (c && c.cible) || (typeof d.cible === 'object' && d.cible) || { nom: typeof d.cible === 'string' ? d.cible : '' };
var mise = nombre(d.montant), bonus = nombre(d.bonus), total = mise + bonus;
var moi = (KTT.etat && KTT.etat.moi) || {};
var pnj = d.pnj === true || !!(c && c.pnj);
var avant = nombre(d.totalAvant, nombre(moi.total)), apres = nombre(d.total, avant);
var gagne = (typeof d.grade === 'string' && d.grade) ? d.grade : null;
var G = KTT.grades();
var fige = document.getElementById('ecran').classList.contains('fige');
zone.appendChild(KTT.portrait(cible, 'p-argent', true));
zone.appendChild(el('div', 'ar-lab', (pnj ? 'Témoin réduit au silence' : 'Contrat rempli') + ' · ' + KTT.heure(KTT.maintenant())));
zone.appendChild(el('div', '', el('span', 'ar-cible', [cible.nom || 'Cible', el('i')])));
var chiffre = el('span', 'ar-ch', KTT.chiffres(fige ? total : 0));
var montant = el('div', 'ar-montant', [
el('span', 'ar-fantome', [el('span', 'ar-ch', KTT.chiffres(total)), el('span', 'ar-dollar', '$')]),
el('span', 'ar-compte', [chiffre, el('span', 'ar-dollar', '$')])]);
zone.appendChild(montant);
var detail = el('div', 'ar-detail', bonus > 0 ? KTT.dollars(mise) + ' + ' + KTT.dollars(bonus) + ' de bonus, déjà sur ton compte' : 'Déjà sur ton compte');
zone.appendChild(detail);
var et = KTT.etoiles(d.etoiles || 0, 'grandes');
zone.appendChild(et);
var g = el('div', 'ar-grade');
var barre = el('div', 'barre-grade');
var fil = el('i');
barre.appendChild(fil);
g.appendChild(barre);
var lg = legende(G, gagne ? avant : apres);
var lgNom = el('span', '', lg[0]), lgNb = el('span', '', lg[1]);
var lgBloc = el('div', 'barre-legende', [lgNom, lgNb]);
g.appendChild(lgBloc);
zone.appendChild(g);
var annonce = gagne ? el('div', 'ar-gagne', [el('div', 'ag-lab', 'Grade gagné'), el('div', 'ag-nom', gagne)]) : null;
if (annonce) zone.appendChild(annonce);
zone.appendChild(bouton('btn second', 'Fermer', function () { fermer(); }));
zone.classList.add('ouvert');
KTT.son('ok');
function barreA(p, anime) {
if (!anime) fil.style.transition = 'none';
fil.style.transform = 'scaleX(' + Math.round(p * 1000) / 1000 + ')';
if (!anime) { void fil.offsetWidth; fil.style.transition = ''; }
}
function nouveauGrade() {
var n = legende(G, apres);
KTT.texte(lgNom, n[0]); KTT.texte(lgNb, n[1]);
}
var etoiles = et.querySelectorAll('svg');
if (fige) {
barreA(part(G, apres), false);
nouveauGrade();
montant.classList.add('allume');
detail.classList.add('vu');
for (var k = 0; k < etoiles.length; k++) etoiles[k].style.opacity = '1';
g.classList.add('vu');
if (annonce) annonce.classList.add('vu');
return;
}
barreA(part(G, avant), false);
var debut = null, arrive = false;
function arrivee() {
if (arrive || id !== anim) return;
arrive = true;
KTT.texte(chiffre, KTT.chiffres(total));
montant.classList.add('pose', 'allume');
detail.classList.add('vu');
}
function pas(t) {
if (id !== anim || arrive) return;
if (debut === null) debut = t;
var x = Math.min(1, (t - debut) / COMPTE);
if (x >= 1) { arrivee(); return; }
KTT.texte(chiffre, KTT.chiffres(Math.round(total * (1 - Math.pow(2, -10 * x)) / (1 - Math.pow(2, -10)))));
requestAnimationFrame(pas);
}
requestAnimationFrame(pas);
plus(COMPTE + 60, arrivee);
for (var i = 0; i < etoiles.length; i++) {
(function (s, j) { plus(COMPTE + j * 120, function () { s.classList.add('tombe'); }); })(etoiles[i], i);
}
plus(1500, function () { g.classList.add('vu'); });
plus(1560, function () {
fil.classList.add('remplit');
barreA(gagne ? 1 : part(G, apres), true);
});
if (gagne) {
plus(1860, function () {
nouveauGrade();
lgBloc.classList.add('grade-neuf');
barreA(0, false);
barreA(part(G, apres), true);
annonce.classList.add('vu');
KTT.son('ok');
});
plus(2200, function () { fil.classList.remove('remplit'); });
} else plus(1880, function () { fil.classList.remove('remplit'); });
};
function fermer() {
anim++;
minuteries.forEach(clearTimeout);
minuteries = [];
var zone = document.getElementById('argent');
zone.classList.remove('ouvert');
KTT.vider(zone);
}
KTT.fermerArgent = fermer;
})();
KTT.demarrer();</script>
</body>
</html>
]====]

