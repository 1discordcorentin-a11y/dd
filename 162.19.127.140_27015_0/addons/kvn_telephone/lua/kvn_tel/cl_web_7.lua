-- oink.industries
-- lua source: addons/kvn_telephone/lua/kvn_tel/cl_web_7.lua

KvnTel = KvnTel or {} KvnTel.Web = KvnTel.Web or {} KvnTel.Web[7] = [=[
horloge: ['#FFD166', '<circle cx="20" cy="20" r="8" fill="none" stroke="#2B1E00" stroke-width="2.4"/><path d="M20 15.4V20l3.1 2" fill="none" stroke="#2B1E00" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>'],
croix: ['#5A7278', '<path d="M15.2 15.2l9.6 9.6m0-9.6-9.6 9.6" stroke="#fff" stroke-width="2.8" stroke-linecap="round"/>'],
sortie: ['#5A7278', '<path d="M18 12.5h-4.5v15H18" fill="none" stroke="#fff" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/><path d="M20 20h8.2m-3.4-3.6 3.6 3.6-3.6 3.6" fill="none" stroke="#fff" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>']
};
function cpArgent(n, titan) {
const e = titan ? ' ' : CP_NBSP;
const v = Math.round(Number(n) || 0);
return (v < 0 ? '-' : '') + String(Math.abs(v)).replace(/\B(?=(\d{3})+(?!\d))/g, e) + e + '$';
}
function cpMetres(m, titan) {
const e = titan ? ' ' : CP_NBSP;
m = Math.max(0, Number(m) || 0);
if (m < 1000) return Math.max(5, Math.round(m / 5) * 5) + e + 'm';
return (m / 1000).toFixed(m < 10000 ? 1 : 0).replace('.', ',') + e + 'km';
}
function cpEncore(s) {
if (s <= 0) return 'dernières secondes';
if (s < 60) return 'encore ' + Math.ceil(s) + CP_NBSP + 's';
if (s < 3600) return 'encore ' + Math.ceil(s / 60) + CP_NBSP + 'min';
const m = Math.floor((s % 3600) / 60);
return 'encore ' + Math.floor(s / 3600) + CP_NBSP + 'h' + (m ? CP_NBSP + pad(m) : '');
}
function cpDepuis(s) {
if (s < 60) return 'avis à l\'instant';
if (s < 3600) return 'avis il y a ' + Math.floor(s / 60) + CP_NBSP + 'min';
return 'avis il y a ' + Math.floor(s / 3600) + CP_NBSP + 'h';
}
function cpAuteur(a) {
a = a && typeof a === 'object' ? a : {};
const role = String(a.role == null ? '' : a.role).trim();
const nom = String(a.nom == null ? '' : a.nom).trim();
let l = String(a.texte == null ? '' : a.texte).trim();
if (role === 'automatique' || (!l && !nom && !role)) return 'Avis automatique';
if (!l) l = role && nom.toLowerCase().indexOf(role.toLowerCase()) !== 0 ? (role + ' ' + nom).trim() : (nom || role);
if (/^police\b/i.test(l)) return 'Avis de la ' + l;
return /^[AEIOUYÀÂÉÈÊÎÔÛaeiouyh]/.test(l) ? 'Avis de l\'' + l : 'Avis du ' + l;
}
function cpCasier(n) {
n = Math.max(0, Math.floor(Number(n) || 0));
if (!n) return 'Casier vierge';
return 'Casier' + CP_NBSP + ': ' + n + ' passage' + (n > 1 ? 's' : '') + ' en cellule';
}
const CP_CHEZ_LUI = 'chez' + CP_NBSP + 'lui';
const CP_DEDANS = 'à' + CP_NBSP + 'l\'intérieur';
function cpLieuCourt(l) {
if (!l || !l.nom) return 'On le cherche';
return String(l.nom) + (l.chezLui ? ', ' + CP_CHEZ_LUI : '');
}
function cpDetailFiche(l) {
if (!l || !l.nom) return 'Position en cours de relevé';
const p = [];
if (l.detail) p.push(String(l.detail));
if (l.chezLui) p.push(CP_CHEZ_LUI);
p.push(l.dedans ? CP_DEDANS : 'dehors');
return p.join(CP_NBSP + '· ');
}
function cpDetailSuivi(l) {
if (!l) return '';
const p = [];
if (l.detail) { const d = String(l.detail); p.push(d.charAt(0).toLowerCase() + d.slice(1)); }
if (l.chezLui) p.push(CP_CHEZ_LUI);
if (!p.length) return l.dedans ? CP_DEDANS : '';
return p.join(', ');
}
function cpMajuscule(t) {
t = String(t == null ? '' : t);
return t.charAt(0).toUpperCase() + t.slice(1);
}
function cpCle(c) {
if (!c || typeof c.modele !== 'string' || !c.modele) return '';
return c.modele.toLowerCase() + '|' + (Math.floor(Number(c.skin)) || 0) + '|' + (typeof c.bodygroups === 'string' ? c.bodygroups : '');
}
function cpFin(c) {
const nom = String(c.nom || 'Ta cible');
const moi = c.parMoi === true;
const gain = Number(c.gain) || 0;
const raison = String(c.raison || '');
switch (c.statut) {
case 'arrete': return ['bouclier', 'Arrêté par la police', nom + ' a été écroué avant que tu le livres. Pas de prime cette fois.'];
case 'livre':
if (moi) return ['coche', 'Livré au geôlier', nom + ' part en cellule. ' + (gain ? 'Tu touches ' + cpArgent(gain) + '.' : 'La prime est pour toi.')];
return ['menottes', raison || 'Livré par un autre', 'Un autre chasseur l\'a livré avant toi. Pas de prime cette fois.'];
case 'abattu':
if (moi) return ['coche', 'Abattu', 'Il t\'avait tiré dessus' + CP_NBSP + ': ' + (gain ? 'tu touches la moitié, ' + cpArgent(gain) + '.' : 'tu touches la moitié.')];
return ['viseur', raison || 'Abattu', nom + ' a été abattu avant que tu arrives. Pas de prime cette fois.'];
case 'abattu_sans':
if (moi) return ['viseur', 'Abattu sans prime', 'Il ne t\'avait pas tiré dessus. Pas de prime cette fois.'];
return ['viseur', 'Abattu sans prime', nom + ' a été abattu par quelqu\'un qu\'il n\'avait pas visé. Plus de prime sur sa tête.'];
case 'leve': return ['coche', 'Avis levé', 'L\'avis sur ' + nom + ' a été levé. Plus de prime sur sa tête.'];
case 'expire': return ['horloge', 'Avis expiré', 'Personne ne l\'a attrapé à temps. Plus de prime sur sa tête.'];
case 'mort': return ['croix', 'Mort', nom + ' est mort avant que tu le trouves. Pas de prime cette fois.'];
case 'parti': return ['sortie', 'Parti de la ville', nom + ' a quitté la ville. Plus de prime sur sa tête.'];
}
return ['croix', raison || 'Prime fermée', 'Plus de prime sur sa tête.'];
}
const Primes = vue('primes', {
appli: true,
theme: 'sombre',
d: null,                
decalage: 0,            
ecran: 'liste',         
id: null,               
tombee: null,           
vus: {},                
suiviId: null,          
suiviLocal: null,       
nomsSuivi: {},          
nomsId: null,           
portraits: {},          
demandes: {},           
rendu: '',              
minuteur: 0,
demandeA: 0,
gpsA: 0,                
entrer() {
this.demander();
if (this.d && this.d.visible !== true) {
setTimeout(() => { if (vueActive === 'primes' && !primesVisible()) aller('accueil'); }, 0);
}
if (this.ecran === 'tombee' && (!this.tombee || Date.now() - this.tombee.t > CP_FIN_VIEILLE)) this.versListe(true);
this.rendu = '';
this.afficher();
const f = $('.cp-defile', this.el);
if (f && this.ecran === 'liste') f.scrollTop = 0;
clearInterval(this.minuteur);
this.minuteur = setInterval(() => this.tic(), 1000);
},
sortir() {
clearInterval(this.minuteur);
this.minuteur = 0;
},
demander() {
if (Date.now() - this.demandeA < 1000) return;
this.demandeA = Date.now();
action('primes_etat', {});
},
maintenant() { return Date.now() / 1000 + this.decalage; },
contrats() {
const cs = this.d ? liste(this.d.contrats).filter(c => c && typeof c === 'object' && c.id != null) : [];
return cs.map((c, i) => ({ c: c, i: i })).sort((a, b) => {
const oa = a.c.statut === 'ouvert', ob = b.c.statut === 'ouvert';
if (oa !== ob) return oa ? -1 : 1;
if (oa) return (Number(b.c.montant) || 0) - (Number(a.c.montant) || 0) || a.i - b.i;
return a.i - b.i;
}).map(x => x.c);
},
contrat(id) {
if (id == null || !this.d) return null;
const l = liste(this.d.contrats);
for (let i = 0; i < l.length; i++) if (l[i] && Number(l[i].id) === Number(id)) return l[i];
return null;
},
ouverts(sauf) {
return this.contrats().filter(c => c.statut === 'ouvert' && Number(c.id) !== Number(sauf)).length;
},
suivi() {
const l = this.suiviLocal;
if (l && Date.now() - l.t < 3000) return l.id;
return this.suiviId;
},
recevoir(d) {
d = d && typeof d === 'object' ? d : {};
if (typeof d.maintenant === 'number') this.decalage = d.maintenant - Date.now() / 1000;
const visibleAvant = primesVisible();
const badgeAvant = badgePrimes();
this.d = d;
E.primes = d;
const visible = primesVisible();
if (visible !== visibleAvant || badgePrimes() !== badgeAvant) {
Accueil.rendreIcones();
if (vueActive === 'recherche') Recherche.rendre();
}
if (!visible) {
this.ecran = 'liste';
this.id = null;
this.tombee = null;
this.suiviId = null;
this.suiviLocal = null;
this.nomsSuivi = {};
this.nomsId = null;
if (vueActive === 'primes') aller('accueil');
return;
}
this.voirFermetures();
const s = d.suivi == null ? null : Number(d.suivi);
this.suiviId = s;
if (this.suiviLocal && this.suiviLocal.id === s) this.suiviLocal = null;
if (s != null) {
const cs = this.contrat(s);
this.noterLieu(s, cs && cs.lieu && cs.lieu.nom);
}
this.demanderPortraits();
if (vueActive === 'primes') this.afficher();
},
voirFermetures() {
const ids = [];
if (this.suiviId != null) ids.push(this.suiviId);
if ((this.ecran === 'fiche' || this.ecran === 'suivi') && this.id != null && ids.indexOf(this.id) < 0) ids.push(this.id);
ids.forEach(id => {
const c = this.contrat(id);
if (!c || c.statut === 'ouvert' || this.vus[id]) return;
this.vus[id] = true;
const regarde = vueActive === 'primes' && (this.ecran === 'fiche' || this.ecran === 'suivi') && this.id === id;
if (!regarde && id !== this.suiviId) return;
this.tombee = { c: JSON.parse(JSON.stringify(c)), t: Date.now() };
if (regarde || vueActive !== 'primes') { this.ecran = 'tombee'; this.id = id; }
});
},
demanderPortraits() {
const presentes = {};
this.contrats().forEach(c => {
const cle = cpCle(c);
if (!cle) return;
presentes[cle] = true;
if (this.portraits[cle] != null) return;
if (this.demandes[cle] && Date.now() - this.demandes[cle] < 15000) return;
this.demandes[cle] = Date.now();
action('primes_portrait', { cle: cle, modele: c.modele, skin: Math.floor(Number(c.skin)) || 0, bodygroups: typeof c.bodygroups === 'string' ? c.bodygroups : '' });
});
const cles = Object.keys(this.portraits);
if (cles.length > CP_PORTRAITS_MAX) {
const t = this.tombee && cpCle(this.tombee.c);
cles.forEach(k => { if (!presentes[k] && k !== t) { delete this.portraits[k]; delete this.demandes[k]; } });
}
},
recevoirPortrait(d) {
const cle = String(d && d.cle || '');
if (!cle) return;
const url = String(d && d.portrait || '').replace(/\s+/g, '');
this.portraits[cle] = CP_IMAGE.test(url) ? url : '';
delete this.demandes[cle];
if (vueActive !== 'primes' || !this.portraits[cle]) return;
$$('[data-cp-cle]', this.el).forEach(el => {
if (el.dataset.cpCle === cle) el.innerHTML = '<img src="' + url + '" alt="">';
});
},
surGps() {
this.gpsA = Date.now();
if (vueActive === 'primes') this.majDistances();
},
distanceDe(c) {
const l = c && c.lieu;
const p = position();
if (l && typeof l.x === 'number' && typeof l.y === 'number' && p && Date.now() - this.gpsA < CP_FRAIS) {
return distance(p.x, p.y, l.x, l.y) * CP_M;
}
return c && typeof c.distance === 'number' ? c.distance : null;
},
noterLieu(id, nom) {
if (this.nomsId !== id) { this.nomsSuivi = {}; this.nomsId = id; }
if (!nom) return;
this.nomsSuivi[String(nom)] = true;
this.nomsSuivi[cpMajuscule(nom)] = true;
},
aDestination(c) {
const l = c && c.lieu;
return !!(c && c.statut === 'ouvert' && l && typeof l.x === 'number' && typeof l.y === 'number');
},
cle() {
if (!this.d) return 'attente';
const s = this.suivi();
if (this.ecran === 'tombee' && this.tombee) return 'tombee|' + this.tombee.c.id;
if (this.ecran === 'fiche' || this.ecran === 'suivi') {
const c = this.contrat(this.id);
if (c) {
const copie = Object.assign({}, c);
delete copie.distance;
return this.ecran + '|' + (s === Number(c.id)) + '|' + JSON.stringify(copie);
}
}
const m = this.d.moi && typeof this.d.moi === 'object' ? this.d.moi.gradeNom : '';
return 'liste|' + s + '|' + m + '|' + this.contrats().map(c => {
const l = c.lieu || {};
return [c.id, c.statut, c.nom, c.motif, c.montant, l.nom, !!l.chezLui, c.raison, cpCle(c)].join('~');
}).join('/');
},
afficher() {
if (this.ecran === 'tombee' && !this.tombee) this.ecran = 'liste';
if (this.ecran === 'fiche' || this.ecran === 'suivi') {
const c = this.contrat(this.id);
if (!c || c.statut !== 'ouvert') this.versListe(true);
else if (this.ecran === 'suivi' && this.suivi() !== Number(c.id)) this.ecran = 'fiche';
}
if (this.cle() !== this.rendu) this.rendre();
else this.maj();
},
rendre() {
const cle = this.cle();
let html;
if (!this.d) html = this.htmlListe([]);
else if (this.ecran === 'tombee') html = this.htmlTombee(this.tombee.c);
else if (this.ecran === 'fiche') html = this.htmlFiche(this.contrat(this.id));
else if (this.ecran === 'suivi') html = this.htmlSuivi(this.contrat(this.id));
else html = this.htmlListe(this.contrats());
const f = $('.cp-defile', this.el);
const haut = f && this.rendu.indexOf(this.ecran) === 0 ? f.scrollTop : 0;
this.el.innerHTML = html;
const g = $('.cp-defile', this.el);
if (g && haut) g.scrollTop = haut;
this.rendu = cle;
this.maj();
},
photo(c, classe) {
const cle = cpCle(c);
const url = cle ? this.portraits[cle] : '';
const dedans = url ? '<img src="' + url + '" alt="">' : '<span class="cp-initiales">' + h(initiales(c.nom) || '?') + '</span>';
return '<span class="cp-photo ' + classe + '" data-cp-cle="' + h(cle) + '">' + dedans + '</span>';
},
retour() {
return '<button class="cp-retour" data-a="cp-liste">' + ICO.chevronG('#FFB547') + 'Primes</button>';
},
htmlListe(cs) {
const d = this.d || {};
const moi = d.moi && typeof d.moi === 'object' ? d.moi : {};
const n = cs.filter(c => c.statut === 'ouvert').length;
let sous = this.d ? (n ? n + ' avis ouvert' + (n > 1 ? 's' : '') : 'Aucun avis ouvert') : '';
if (this.d && moi.gradeNom) sous += ' · tu es ' + moi.gradeNom;
const s = this.suivi();
let html = '<div class="cp-liste"><div class="cp-haut">' + tuile('primes', 46) +
'<div class="cp-haut-texte"><span class="cp-titre">Primes</span><span class="cp-sous">' + h(sous) + '</span></div></div>';
if (this.d && !cs.length) {
html += '<div class="cp-vide"><b>Personne n\'est recherché</b>Dès qu\'un avis est lancé en ville, ton téléphone sonne.</div>';
} else {
html += '<div class="cp-defile defile">' + cs.map(c => this.htmlLigne(c, s)).join('') + '</div>';
}
return html + '</div><div class="cp-regle">Livré vivant au geôlier' + CP_NBSP + ': la prime entière. Abattu après t\'avoir tiré dessus' + CP_NBSP + ': la moitié.</div>';
},
htmlLigne(c, s) {
const ouvert = c.statut === 'ouvert';
const suivie = ouvert && s === Number(c.id);
let html = '<div class="cp-prime' + (ouvert ? ' appui' : ' fermee') + (suivie ? ' suivie' : '') + '"' + (ouvert ? ' data-a="cp-ouvrir" data-v="' + h(c.id) + '"' : '') + '>' +
this.photo(c, 'cp-rond') +
'<div class="cp-nom">' + h(c.nom) + '</div>' +
'<div class="cp-motif">' + h(ouvert ? (c.motif || 'Avis de recherche') : (c.raison || 'Prime fermée')) + '</div>' +
'<div class="cp-droite"><span class="cp-somme">' + cpArgent(c.montant, true) + '</span>' +
(suivie ? '<span class="cp-etiquette">suivi</span>' : '') + '</div>';
if (ouvert) {
html += '<div class="cp-ou">' + CP_ICO.repere + '<span class="cp-ou-texte">' + h(cpLieuCourt(c.lieu)) +
'<span class="cp-ou-dist" data-cp-dist="' + h(c.id) + '" data-cp-avant=" · "></span></span></div>';
}
return html + '</div>';
},
htmlFiche(c) {
const l = c.lieu;
const moitie = typeof c.moitie === 'number' ? c.moitie : Math.round((Number(c.montant) || 0) / 200) * 100;
const etat = CP_ETATS[c.etat];
const biens = liste(c.proprietes).filter(x => typeof x === 'string' && x).slice(0, 8);
let html = this.retour() + '<div class="cp-fiche cp-defile defile">' +
'<div class="cp-id">' + this.photo(c, 'cp-rond cp-grand') + '<div class="cp-id-texte"><span class="cp-id-nom">' + h(c.nom) + '</span>' +
'<span class="cp-petit">' + h(c.metier || 'Citoyen') + (etat ? ' · ' + etat : '') + ' · <span data-cp-depuis="' + h(c.id) + '"></span></span></div></div>' +
'<div class="cp-cellule cp-montants"><div class="cp-col"><span class="cp-gros">' + cpArgent(c.montant, true) + '</span><span class="cp-petit">livré vivant au geôlier</span></div>' +
'<div class="cp-col cp-droite-texte"><span class="cp-moitie">' + cpArgent(moitie) + '</span><span class="cp-petit cp-serre">abattu après<br>t\'avoir tiré dessus</span></div></div>' +
'<div class="cp-cellule cp-bloc"><span class="cp-caps">Recherché pour</span><span class="cp-motif-texte">' + h(c.motif || 'Avis de recherche') + '</span>' +
'<span class="cp-petit">' + h(cpAuteur(c.auteur)) + ' · <span data-cp-encore="' + h(c.id) + '"></span></span></div>' +
'<div class="cp-cellule cp-lieu">' + this.miniCarte(l) +
'<div class="cp-lieu-bas"><div class="cp-col cp-lieu-texte"><span class="cp-lieu-nom">' + h(l && l.nom ? l.nom : 'On le cherche') + '</span>' +
'<span class="cp-petit">' + h(cpDetailFiche(l)) + '</span></div><span class="cp-lieu-dist" data-cp-dist="' + h(c.id) + '" data-cp-titan="1"></span></div></div>';
if (biens.length) html += '<div class="cp-biens"><span class="cp-caps">Ses biens</span>' + biens.map(b => '<span class="cp-puce">' + h(b) + '</span>').join('') + '</div>';
html += '<span class="cp-petit cp-casier">' + h(cpCasier(c.casier)) + '</span></div>';
return html + '<button class="cp-bouton" data-a="cp-aller"' + (this.aDestination(c) ? '' : ' disabled') + '>Y aller</button>';
},
miniCarte(l) {
const L = 350, H = 124;
if (!l || typeof l.x !== 'number' || typeof l.y !== 'number') return '<div class="cp-carte"><div class="cp-fond mini-carte" style="width:' + L + 'px;height:' + H + 'px"></div></div>';
const b = l.boite && typeof l.boite === 'object' ? l.boite : null;
const boite = b && [b.x1, b.y1, b.x2, b.y2].every(v => typeof v === 'number') ? b : null;
let cx = l.x, cy = l.y, z = 0.12, zone = '';
if (boite) {
const x1 = Math.min(boite.x1, boite.x2), x2 = Math.max(boite.x1, boite.x2);
const y1 = Math.min(boite.y1, boite.y2), y2 = Math.max(boite.y1, boite.y2);
const bw = Math.max(x2 - x1, 1), bh = Math.max(y2 - y1, 1);
z = Math.max(0.015, Math.min(0.16, (L - 120) / bw, (H - 28) / bh));
cx = (x1 + x2) / 2;
cy = (y1 + y2) / 2;
zone = '<div class="cp-zone" style="left:' + (L / 2 + (x1 - cx) * z).toFixed(1) + 'px;top:' + (H / 2 - (y2 - cy) * z).toFixed(1) +
'px;width:' + (bw * z).toFixed(1) + 'px;height:' + (bh * z).toFixed(1) + 'px"></div>';
}
const px = L / 2 + (l.x - cx) * z, py = H / 2 - (l.y - cy) * z;
return '<div class="cp-carte"><div class="cp-fond mini-carte" style="width:' + L + 'px;height:' + H + 'px;' + styleMiniCarte(cx, cy, z, L, H) + '"></div>' + zone +
'<div class="cp-pointe" style="left:' + (px - 15).toFixed(1) + 'px;top:' + (py - 36).toFixed(1) + 'px">' + CP_ICO.epingle + '</div></div>';
},
htmlSuivi(c) {
const l = c.lieu || {};
const etat = CP_ETATS[c.etat];
const sous = cpDetailSuivi(c.lieu);
return this.retour() + '<div class="cp-suivi">' +
'<div class="cp-suivi-id">' + this.photo(c, 'cp-rond cp-ambre') + '<div class="cp-col cp-suivi-texte"><span class="cp-suivi-nom">' + h(c.nom) + '</span>' +
'<span class="cp-petit">' + cpArgent(c.montant) + (etat ? ' · ' + etat : '') + ' · <span data-cp-encore="' + h(c.id) + '"></span></span></div>' +
'<span class="cp-etiquette cp-grande">tu le suis</span></div>' +
'<div class="cp-cellule cp-ici"><span class="cp-caps">Il est à</span><span class="cp-batiment">' + h(l.nom || 'On le cherche') + '</span>' +
(sous ? '<span class="cp-petit cp-sous-lieu">' + h(sous) + '</span>' : '') +
'<span class="cp-enorme" data-cp-dist="' + h(c.id) + '" data-cp-titan="1"></span><span class="cp-petit cp-de-toi">de toi</span></div>' +
'<div class="cp-cellule cp-conseil">' + CP_ICO.gps + '<span>Le GPS t\'y emmène. S\'il change de bâtiment, le trajet suit.</span></div>' +
'<div class="cp-cellule cp-conseil">' + CP_ICO.menottes + '<span>Menotte-le, E sur lui pour l\'escorter, puis E sur le geôlier du commissariat.</span></div>' +
'</div><button class="cp-bouton cp-gris" data-a="cp-arreter">Arrêter de le suivre</button>';
},
htmlTombee(c) {
const f = cpFin(c);
const p = CP_PASTILLES[f[0]] || CP_PASTILLES.croix;
return '<div class="cp-tombee"><div class="cp-tombee-photo">' + this.photo(c, 'cp-rond cp-eteint') +
'<svg class="cp-pastille" width="40" height="40" viewBox="0 0 40 40" aria-hidden="true"><circle cx="20" cy="20" r="18" fill="' + p[0] + '" stroke="#071116" stroke-width="4"/>' + p[1] + '</svg></div>' +
'<span class="cp-tombee-titre">' + h(f[1]) + '</span><span class="cp-tombee-texte">' + h(f[2]) + '</span>' +
'<span class="cp-tombee-autres" data-cp-autres="' + h(c.id) + '"></span></div>' +
'<button class="cp-bouton" data-a="cp-liste">Voir les primes</button>';
},
maj() {
this.majDistances();
this.majTemps();
const a = $('[data-cp-autres]', this.el);
if (a) {
const n = this.d ? this.ouverts(a.dataset.cpAutres) : 0;
const t = n ? (n > 1 ? n + ' autres primes sont ouvertes' : '1 autre prime est ouverte') : 'Aucune autre prime ouverte';
if (a.textContent !== t) a.textContent = t;
}
},
majDistances() {
$$('[data-cp-dist]', this.el).forEach(el => {
const m = this.distanceDe(this.contrat(el.dataset.cpDist));
const t = m == null ? '' : (el.dataset.cpAvant || '') + cpMetres(m, el.dataset.cpTitan === '1');
if (el.textContent !== t) el.textContent = t;
});
const de = $('.cp-de-toi', this.el);
if (de) de.style.display = $('.cp-enorme', this.el).textContent ? '' : 'none';
},
majTemps() {
const t = this.maintenant();
$$('[data-cp-encore]', this.el).forEach(el => {
const c = this.contrat(el.dataset.cpEncore);
const x = c && typeof c.fin === 'number' ? cpEncore(c.fin - t) : '';
if (el.textContent !== x) el.textContent = x;
});
$$('[data-cp-depuis]', this.el).forEach(el => {
const c = this.contrat(el.dataset.cpDepuis);
const x = c && typeof c.debut === 'number' ? cpDepuis(Math.max(0, t - c.debut)) : 'avis de recherche';
if (el.textContent !== x) el.textContent = x;
});
},
tic() {
if (vueActive !== 'primes') {
clearInterval(this.minuteur);
this.minuteur = 0;
return;
}
if (E.ouvert && Date.now() - this.demandeA > CP_SONDE) this.demander();
this.majTemps();
},
ouvrir(id) {
const c = this.contrat(id);
if (!c || c.statut !== 'ouvert') return;
son('clic');
this.id = Number(c.id);
this.ecran = this.suivi() === this.id ? 'suivi' : 'fiche';
this.rendu = '';
this.afficher();
},
versListe(silencieux) {
if (!silencieux) son('clic');
this.ecran = 'liste';
this.id = null;
if (!silencieux) { this.rendu = ''; this.afficher(); }
},
allerVers() {
const c = this.contrat(this.id);
if (!this.aDestination(c)) return;
const l = c.lieu;
const nom = cpMajuscule(l.nom || c.nom || 'Cible');
action('primes_suivre', { id: Number(c.id) });
action('gps_destination', { x: l.x, y: l.y, nom: nom });     
E.gps = E.gps || {};
E.gps.dest = { nom: nom, x: l.x, y: l.y };
this.noterLieu(Number(c.id), nom);
this.suiviLocal = { id: Number(c.id), t: Date.now() };
Ile.maj();
this.ecran = 'suivi';
this.afficher();
},
arreter() {
son('clic');
action('primes_arreter', {});
const dest = E.gps && E.gps.dest;
if (dest && this.nomsSuivi[String(dest.nom)]) {
action('gps_arreter', {});
E.gps.dest = null;
Ile.maj();
}
this.nomsSuivi = {};
this.nomsId = null;
this.suiviLocal = { id: null, t: Date.now() };
this.versListe(true);
this.rendu = '';
this.afficher();
}
});
ACTIONS['cp-ouvrir'] = el => Primes.ouvrir(Number(el.dataset.v));
ACTIONS['cp-liste'] = () => Primes.versListe();
ACTIONS['cp-aller'] = () => Primes.allerVers();
ACTIONS['cp-arreter'] = () => Primes.arreter();
(function () {
const ouvert = RECEPTION.ouvert;
RECEPTION.ouvert = d => { ouvert(d); if (d && vueActive === 'primes') Primes.demander(); };
const gps = RECEPTION.gps;
RECEPTION.gps = d => { gps(d); Primes.surGps(); };
RECEPTION.primes = d => Primes.recevoir(d);
RECEPTION.primes_portrait = d => Primes.recevoirPortrait(d);
let essais = 0;
const premiere = () => {
if (window.gmod && typeof gmod.action === 'function') Primes.demander();
else if (++essais < 80) setTimeout(premiere, 250);
};
premiere();
})();
const CB_NBSP = ' ';
const CB_IMAGE = /^data:image\/(jpeg|png|webp);base64,[A-Za-z0-9+\/=]+$/;
const CB_REGLES = { pv: 100, duree: 180, paris: 60, preparation: 5, reponse: 45, commission: 0.2, vainqueur: 0.35, perdant: 0.15, miseMin: 100, miseMax: 25000000 };
const CB_AUTRE = { rouge: 'bleu', bleu: 'rouge' };
const CB_DIRECT = { preparation: true, combat: true, fin: true };
const CB_ICO = {
repere: (t, c, e) => '<svg width="' + t + '" height="' + t + '" viewBox="0 0 24 24" aria-hidden="true"><path d="M12 22s7-7.2 7-12.2A7 7 0 0 0 5 9.8C5 14.8 12 22 12 22z" fill="none" stroke="' + c + '" stroke-width="' + e + '"/><circle cx="12" cy="10" r="' + (e > 2 ? 2.8 : 2.6) + '" fill="' + c + '"/></svg>',
coche: '<svg width="12" height="12" viewBox="0 0 12 12" aria-hidden="true"><path d="m2.5 6.2 2.3 2.3 4.7-5" stroke="#fff" stroke-width="1.9" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg>',
fermer: '<svg width="12" height="12" viewBox="0 0 14 14" aria-hidden="true"><path d="m3.5 3.5 7 7m0-7-7 7" stroke="#8FA6AB" stroke-width="2" stroke-linecap="round"/></svg>',
gant: '<svg width="18" height="18" viewBox="0 0 24 24" aria-hidden="true"><path d="M7 11C6.6 6.5 9.5 3.5 13.3 3.5C17.2 3.5 19.8 6.4 19.5 10.2C19.3 13.3 17.4 15.3 15 15.6L9.4 15.6C7.9 15.3 7.1 13.4 7 11Z" fill="none" stroke="#FF8A73" stroke-width="2" stroke-linejoin="round"/><path d="M9.6 15.6H15.6V20H9.6Z" fill="none" stroke="#FF8A73" stroke-width="2" stroke-linejoin="round"/></svg>',
coeur: '<svg width="18" height="18" viewBox="0 0 24 24" aria-hidden="true"><path d="M12 20.5C12 20.5 3.5 15.4 3.5 9.3A4.6 4.6 0 0 1 12 6.8A4.6 4.6 0 0 1 20.5 9.3C20.5 15.4 12 20.5 12 20.5Z" fill="none" stroke="#7FE8DC" stroke-width="2" stroke-linejoin="round"/></svg>',
pieces: '<svg width="18" height="18" viewBox="0 0 24 24" aria-hidden="true"><ellipse cx="12" cy="7" rx="7" ry="3" fill="none" stroke="#FFD166" stroke-width="2"/><path d="M5 7v5c0 1.7 3.1 3 7 3s7-1.3 7-3V7M5 12v5c0 1.7 3.1 3 7 3s7-1.3 7-3v-5" fill="none" stroke="#FFD166" stroke-width="2"/></svg>'
};
const CB_GANT = '<g transform="rotate(-16 32 32) translate(32 31) scale(1.16) translate(-33 -33)">' +
'<path d="M23.5 41H41.5L42.5 50.5Q42.5 53.5 39.5 53.5H26.5Q23.5 53.5 23.5 50.5Z" fill="#D9503F" stroke="' + ENCRE + '" stroke-width="2.6" stroke-linejoin="round"/>' +
'<path d="M23.9 45.2H42.2V49H23.9Z" fill="#F4F1E8" stroke="' + ENCRE + '" stroke-width="1.8"/>' +
'<path d="M20 30C19 18 27 10 37 10C47 10 53 18 52 28C51 36 46 41 40 42L25 42C21 41 20 36 20 30Z" fill="#F06A5A" stroke="' + ENCRE + '" stroke-width="2.6" stroke-linejoin="round"/>' +
'<path d="M22.5 26.5C16.5 25.5 13.2 30.5 15.2 35C17.2 39.2 23.5 39.4 27.4 36.2C29.6 34.4 29 30.8 26.4 29.8" fill="#FF8A73" stroke="' + ENCRE + '" stroke-width="2.4" stroke-linejoin="round"/></g>';
const CB_LOGO = t => '<svg width="' + t + '" height="' + t + '" viewBox="0 0 64 64" aria-hidden="true"><rect width="64" height="64" fill="url(#g-ri)"/>' + (t > 34 ? DESSINS.combat : CB_GANT) + '</svg>';
const CB_GANT_ILE = '<svg width="16" height="16" viewBox="0 0 64 64" aria-hidden="true"><g transform="rotate(-16 32 32) translate(32 31) scale(1.3) translate(-33 -33)">' +
'<path d="M23.5 41H41.5L42.5 50.5Q42.5 53.5 39.5 53.5H26.5Q23.5 53.5 23.5 50.5Z" fill="#D9503F"/>' +
'<path d="M20 30C19 18 27 10 37 10C47 10 53 18 52 28C51 36 46 41 40 42L25 42C21 41 20 36 20 30Z" fill="#FF8A73"/>' +
'<path d="M22.5 26.5C16.5 25.5 13.2 30.5 15.2 35C17.2 39.2 23.5 39.4 27.4 36.2C29.6 34.4 29 30.8 26.4 29.8" fill="#FFB3A6"/></g></svg>';
const CB_AFFICHE = '<svg class="cb-affiche" width="366" height="206" viewBox="0 0 366 206" aria-hidden="true"><defs>' +
'<linearGradient id="cb-fond" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#0A171C"/><stop offset="1" stop-color="#16292E"/></linearGradient>' +
'<radialGradient id="cb-lampe" cx=".5" cy="0" r=".7"><stop offset="0" stop-color="#F4CB85" stop-opacity=".32"/><stop offset="1" stop-color="#F4CB85" stop-opacity="0"/></radialGradient>' +
'<linearGradient id="cb-bois" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#5E4630"/><stop offset="1" stop-color="#3A2B1E"/></linearGradient></defs>' +
'<rect width="366" height="206" fill="url(#cb-fond)"/><rect class="cb-seul-direct" x="0" y="0" width="366" height="150" fill="url(#cb-lampe)"/>' +
'<path d="M52 124 L314 124 L352 186 L14 186 Z" fill="url(#cb-bois)"/><path class="cb-seul-direct" d="M14 186 L352 186 L352 206 L14 206 Z" fill="#241A12"/>' +
'<path d="M60 88 L306 88 M60 101 L306 101 M60 114 L306 114" stroke="#E9E2D0" stroke-opacity=".55" stroke-width="2"/>' +
'<path class="cb-seul-direct" d="M58 84 L58 126 M308 84 L308 126" stroke="#3A2B1E" stroke-width="6"/>' +
'<path d="M10 140 L356 140 M6 156 L360 156 M2 172 L364 172" stroke="#F06A5A" stroke-opacity=".75" stroke-width="3"/>' +
'<path class="cb-seul-direct" d="M8 132 L8 190 M358 132 L358 190" stroke="#2A1F16" stroke-width="9"/></svg>';
function cbNombre(v) { const n = Number(v); return isFinite(n) ? n : 0; }
function cbEntier(v) { return Math.max(0, Math.floor(cbNombre(v))); }
function cbGroupes(n, esp) {
return String(n).replace(/\B(?=(\d{3})+(?!\d))/g, esp);
}
function cbCote(x) {
if (x == null || !isFinite(x) || x <= 0) return '–';
const c = Math.floor(x * 100 + 1e-7) / 100;
return c.toFixed(2).replace('.', ',');
}
function cbChrono(s) {
s = Math.max(0, Math.ceil(cbNombre(s)));
return Math.floor(s / 60) + ':' + pad(s % 60);
}
function cbDuree(s) {
s = Math.max(0, cbNombre(s));
if (s < 60) return 'moins d\'une minute';
const m = Math.ceil(s / 60);
if (m < 60) return m + CB_NBSP + 'min';
return Math.floor(m / 60) + CB_NBSP + 'h' + (m % 60 ? CB_NBSP + pad(m % 60) : '');
}
function cbHeure(t, titan) {
const d = new Date(cbNombre(t) * 1000), e = titan ? ' ' : CB_NBSP;
return d.getHours() + e + 'h' + e + pad(d.getMinutes());
}
function cbTexte(t) {
return h(t).replace(/ ([:;?!»])/g, CB_NBSP + '$1').replace(/« /g, '«' + CB_NBSP);
}
function cbPrenom(nom) {
const n = String(nom == null ? '' : nom).trim();
const p = n.split(/\s+/)[0] || '';
const t = p.length >= 2 ? p : n;
return t.length > 18 ? t.slice(0, 17) + '…' : t;
}
function cbPalmares(p) {
p = p && typeof p === 'object' ? p : {};
const v = cbEntier(p.v), d = cbEntier(p.d), n = cbEntier(p.n);
if (!v && !d && !n) return 'Premier combat';
return v + CB_NBSP + 'V · ' + d + CB_NBSP + 'D' + (n ? ' · ' + n + CB_NBSP + 'N' : '');
}
function cbPalmaresLong(p) {
p = p && typeof p === 'object' ? p : {};
const v = cbEntier(p.v), d = cbEntier(p.d), n = cbEntier(p.n), ko = cbEntier(p.ko);
if (!v && !d && !n) return 'Premier combat au ring';
const parts = [v + CB_NBSP + (v > 1 ? 'victoires' : 'victoire'), d + CB_NBSP + (d > 1 ? 'défaites' : 'défaite')];
if (n) parts.push(n + CB_NBSP + (n > 1 ? 'nuls' : 'nul'));
if (ko) parts.push(ko + CB_NBSP + 'KO');
return parts.join(' · ');
}
function cbDegrade(nom) {
let s = 2166136261;
const t = String(nom || '');
for (let i = 0; i < t.length; i++) { s ^= t.charCodeAt(i); s = Math.imul(s, 16777619) >>> 0; }
const g = DEGRADES[(s >>> 3) % DEGRADES.length];
return 'linear-gradient(160deg,' + g[0] + ',' + g[1] + ')';
}
function cbCleModele(f) {
if (!f || typeof f.modele !== 'string' || !f.modele) return '';
return f.modele.toLowerCase() + '|' + (cbEntier(f.skin)) + '|' + String(f.bodygroups == null ? '' : f.bodygroups);
}
const Combat = vue('combat', {
appli: true,
theme: 'sombre',
d: null,                
direct: null,           
horloge: { heure: 0, a: 0 },    
decalage: 0,            
portraits: {},          
construit: false,
pose: false,            
ecran: '',              
rendu: '',              
dernierHtml: '',
choix: null,            
mise: '',               
ajout: false,           
envoi: 0,               
miseAvant: 0,           
reponse: 0,             
refus: null,            
resultat: null,         
suivi: null,            
heuresPari: {},         
cotesVues: {},          
minuteursCote: {},
videoActive: false,     
videoRect: '',          
videoMinuteur: 0,
minuteur: 0,
echeance: 0,
demandeA: 0,
entrer() {
this.construire();
this.pose = false;
this.demandeA = Date.now();
action('combat_ouverte', {});
if (this.resultat && Date.now() - this.resultat.t > 300000) this.resultat = null;
this.rendu = '';
this.afficher();
clearInterval(this.minuteur);
this.minuteur = setInterval(() => this.tic(), 500);
clearTimeout(this.videoMinuteur);
this.videoMinuteur = setTimeout(() => { this.pose = true; this.majVideo(); }, 560);
},
sortir() {
clearInterval(this.minuteur);
this.minuteur = 0;
clearTimeout(this.videoMinuteur);
this.pose = false;
this.videoActive = false;
this.majVideo();
action('combat_fermee', {});
const i = $('#cb-mise');
if (i) i.blur();
},
construire() {
if (this.construit) return;
this.el.innerHTML = '<div id="cb-video" class="cb-video">' + CB_AFFICHE + '<div id="cb-pause" class="cb-pause">Direct en pause</div>' +
'<div id="cb-surimpression" class="cb-surimpression"></div></div><div id="cb-page" class="cb-page"></div>';
this.construit = true;
},
demander() {
if (Date.now() - this.demandeA < 1000) return;
this.demandeA = Date.now();
action('combat_etat', {});
},
regles() {
const r = this.d && this.d.regles && typeof this.d.regles === 'object' ? this.d.regles : {};
const o = {};
Object.keys(CB_REGLES).forEach(k => {
const v = r[k], part = k === 'commission' || k === 'vainqueur' || k === 'perdant';
o[k] = typeof v === 'number' && isFinite(v) && (part ? v >= 0 && v < 1 : v > 0) ? v : CB_REGLES[k];
});
return o;
},
devise() {
const v = this.d && typeof this.d.devise === 'string' ? this.d.devise.trim() : '';
return v || '$';
},
argent(n, titan) {
const e = titan ? ' ' : CB_NBSP;
const v = Math.round(cbNombre(n));
return (v < 0 ? '-' : '') + cbGroupes(Math.abs(v), e) + e + this.devise();
},
curTime() { return this.horloge.heure + (Date.now() - this.horloge.a) / 1000; },
osNow() { return Date.now() / 1000 + this.decalage; },
combat() {
const c = this.d && this.d.combat;
return c && typeof c === 'object' && (c.etat === 'invitation' || c.etat === 'paris' || CB_DIRECT[c.etat]) ? c : null;
},
combattant(c, coin) {
const f = c && c[coin] && typeof c[coin] === 'object' ? c[coin] : {};
return { nom: String(f.nom == null ? '' : f.nom) || (coin === 'rouge' ? 'Coin rouge' : 'Coin bleu'), palmares: f.palmares, accepte: f.accepte, pv: f.pv, cle: cbCleModele(f) };
},
invitation() {
const d = this.d;
const i = d && d.invitation;
if (!i || typeof i !== 'object') return null;
if (typeof i.expire === 'number' && i.expire - this.curTime() < -2) return null;
return i;
},
monPari() {
const p = this.d && this.d.monPari;
return p && typeof p === 'object' && (p.coin === 'rouge' || p.coin === 'bleu') ? p : null;
},
monCoin() {
const m = this.d && this.d.monCoin;
return m === 'rouge' || m === 'bleu' ? m : null;
},
orga() { return !!(this.d && this.d.jeSuisOrga); },
totaux(c) {
const t = c && c.totaux && typeof c.totaux === 'object' ? c.totaux : {};
return { rouge: cbEntier(t.rouge), bleu: cbEntier(t.bleu) };
},
cote(c, coin, ajout) {
const t = this.totaux(c), sur = t[coin] + (ajout || 0), autre = t[CB_AUTRE[coin]];
if (sur <= 0) {
const x = c && c.cotes && typeof c.cotes[coin] === 'number' ? c.cotes[coin] : null;
return ajout ? null : x;
}
if (autre <= 0) return 1;
return 1 + (1 - this.regles().commission) * autre / sur;
},
gainSi(c, coin, total, ajout) {
const t = this.totaux(c), A = t[coin] + (ajout || 0), B = t[CB_AUTRE[coin]];
if (A <= 0 || total <= 0) return total;
const R = B - Math.floor(this.regles().commission * B);
return total + Math.floor(total * R / A);
},
recevoir(d) {
d = d && typeof d === 'object' ? d : {};
if (typeof d.heure === 'number') this.horloge = { heure: d.heure, a: Date.now() };
if (typeof d.maintenant === 'number') this.decalage = d.maintenant - Date.now() / 1000;
this.d = d;
E.combat = d;
this.suivre(d);
if (this.envoi) {
const p = this.monPari(), c = this.combat();
if (p && cbEntier(p.mise) > this.miseAvant) { this.finEnvoi(); this.mise = ''; this.ajout = false; }
else if (!c || c.etat !== 'paris') this.finEnvoi();
}
if (this.reponse && !d.invitation) this.finReponse();
if (vueActive === 'combat') this.afficher();
Accueil.rendreIcones();
Ile.maj();
this.planifier();
},
suivre(d) {
const c = d.combat && typeof d.combat === 'object' ? d.combat : null;
const id = c ? String(c.id) : '';
const s = this.suivi;
if (c && (!s || s.id !== id)) {
this.choix = null;
this.mise = '';
this.ajout = false;
this.refus = null;
this.cotesVues = {};
}
if (c && c.etat !== 'invitation' && this.resultat && this.resultat.id !== id) this.resultat = null;
const p = this.monPari();
if (c && p && !this.heuresPari[id]) this.heuresPari[id] = Date.now() / 1000;
if (c && c.etat === 'fin') {
const garde = p || this.monCoin() || d.jeSuisOrga || vueActive === 'combat' || (this.resultat && this.resultat.id === id);
if (garde) this.resultat = { id: id, combat: c, pari: p, orga: String(c.orga || (d.orga && d.orga.nom) || ''), monCoin: this.monCoin(), t: Date.now() };
} else if (s && (!c || s.id !== id) && !(this.resultat && this.resultat.id === s.id) && (s.etat === 'paris' || s.etat === 'preparation' || s.etat === 'combat')) {
const hist = liste(d.historique).filter(x => x && String(x.id) === s.id)[0];
const mien = liste(d.mesParis).filter(x => x && String(x.id) === s.id)[0];
if (s.pari || mien || vueActive === 'combat') {
const res = hist && (hist.vainqueur === 'rouge' || hist.vainqueur === 'bleu' || hist.vainqueur === 'nul')
? { vainqueur: hist.vainqueur, methode: hist.methode, duree: hist.duree, rapport: hist.rapport }
: { vainqueur: 'annule', methode: 'annule' };
const pari = mien ? { coin: mien.coin, mise: mien.mise, gain: mien.gain, etat: mien.etat }
: (s.pari ? { coin: s.pari.coin, mise: s.pari.mise, gain: s.pari.mise, etat: 'rembourse' } : null);
this.resultat = { id: s.id, combat: Object.assign({}, s.combat, { etat: 'fin', resultat: res }), pari: pari, orga: String(s.combat.orga || ''), monCoin: s.monCoin, t: Date.now() };
}
}
this.suivi = c ? { id: id, etat: c.etat, combat: c, pari: p, monCoin: this.monCoin() } : null;
},
planifier() {
clearTimeout(this.echeance);
const i = this.d && this.d.invitation;
if (!i || typeof i !== 'object' || typeof i.expire !== 'number') return;
const reste = (i.expire - this.curTime() + 2.5) * 1000;
if (reste <= 0) { this.d.invitationEchue = true; return; }
this.echeance = setTimeout(() => {
if (this.d && this.d.invitation === i) this.d.invitationEchue = true;
Accueil.rendreIcones();
if (vueActive === 'combat') this.afficher();
}, Math.min(reste, 600000));
},
recevoirDirect(t) {
if (!t || typeof t !== 'object') return;
if (typeof t.heure === 'number') this.horloge = { heure: t.heure, a: Date.now() };
this.direct = t;
if (vueActive === 'combat' && this.ecran === 'direct') this.majDirect();
},
recevoirRetour(r) {
r = r && typeof r === 'object' ? r : {};
const texte = String(r.texte == null ? '' : r.texte).trim();
if (r.action === 'parier') {
this.finEnvoi();
if (r.ok) { this.mise = ''; this.ajout = false; this.refus = null; }
else this.refus = { action: 'parier', texte: texte || 'Le pari n\'est pas passé.', t: Date.now() };
} else if (r.action === 'repondre') {
this.finReponse();
if (!r.ok) this.refus = { action: 'repondre', texte: texte || 'La réponse n\'est pas passée.', t: Date.now() };
} else return;
if (vueActive === 'combat') this.afficher();
},
recevoirPortrait(p) {
const cle = String(p && p.cle || '');
const url = String(p && p.url || '').replace(/\s+/g, '');
if (!cle || !CB_IMAGE.test(url) || this.portraits[cle] === url) return;
const cles = Object.keys(this.portraits);
if (cles.length >= 40) delete this.portraits[cles[0]];
this.portraits[cle] = url;
$$('[data-portrait]', this.el).forEach(el => {
if (el.dataset.portrait === cle) el.innerHTML = '<img src="' + h(url) + '" alt="">';
});
},
recevoirVideo(v) {
this.videoActive = !!(v && v.actif);
this.appliquerTrou();
},
finEnvoi() { clearTimeout(this.envoiMinuteur); this.envoi = 0; },
finReponse() { clearTimeout(this.reponseMinuteur); this.reponse = 0; },
quelEcran() {
const d = this.d;
if (!d) return 'chargement';
if (d.indisponible) return 'indispo';
if (this.invitation() && !d.invitationEchue) return 'invitation';
const c = this.combat();
if (c && c.etat === 'paris') return 'paris';
if (c && (c.etat === 'preparation' || c.etat === 'combat')) return 'direct';
if (c && c.etat === 'fin') return 'resultat';
if (this.resultat) return 'resultat';
return 'accueil';
},
modeParis() {
if (this.orga()) return 'orga';
return this.monPari() && !this.ajout ? 'pris' : 'coupon';
},
cleRendu(ecran) {
const c = this.combat();
const noms = c ? this.combattant(c, 'rouge').nom + '|' + this.combattant(c, 'bleu').nom : '';
if (ecran === 'paris') return 'paris|' + c.id + '|' + this.modeParis() + '|' + (this.monCoin() || '') + '|' + noms + '|' + (this.monPari() ? this.monPari().coin : '');
if (ecran === 'direct') return 'direct|' + c.id + '|' + (this.monPari() ? 1 : 0) + '|' + (this.monCoin() || '') + '|' + noms + '|' + (this.d.lieu ? 1 : 0);
if (ecran === 'invitation') {
const i = this.invitation();
return 'inv|' + i.coin + '|' + i.orga + '|' + i.adversaire + '|' + noms;
}
if (ecran === 'resultat') {
const r = this.donneesResultat();
return 'res|' + r.id + '|' + JSON.stringify(r.res) + '|' + JSON.stringify(r.pari) + '|' + (r.combat.etat === 'fin' && this.combat() ? 1 : 0);
}
return ecran;
},
afficher() {
if (!this.construit) this.construire();
const ecran = this.quelEcran();
const cle = this.cleRendu(ecran);
if (cle !== this.rendu || ecran !== this.ecran) this.rendre(ecran, cle);
else this.maj();
},
rendre(ecran, cle) {
const page = $('#cb-page');
const garder = document.activeElement && document.activeElement.id === 'cb-mise';
let html = '';
if (ecran === 'paris') html = this.htmlParis();
else if (ecran === 'direct') html = this.htmlDirect();
else if (ecran === 'resultat') html = this.htmlResultat();
else if (ecran === 'invitation') html = this.htmlInvitation();
else if (ecran === 'accueil') html = this.htmlAccueil();
else html = this.entete(34, '') + '<div class="cb-attente">' + (ecran === 'indispo' ? 'Pas de ring sur cette carte.' : 'On ouvre le ring…') + '</div>';
page.innerHTML = html;
this.dernierHtml = ecran === 'accueil' ? html : '';
this.ecran = ecran;
this.rendu = cle;
this.rendreVideo(ecran);
if (ecran === 'paris') this.brancherSaisie(garder);
this.maj();
this.majVideo();
},
entete(t, droite) {
const grand = t > 34;
return '<div class="cb-entete' + (grand ? '' : ' petit') + '"><span class="cb-logo">' + CB_LOGO(t) + '</span>' +
(grand ? '<div class="cb-marque"><span class="cb-nom">Le Ring</span><span class="cb-sous">Combats des égouts</span></div>' : '<span class="cb-nom">Le Ring</span>') +
(droite || '') + '</div>';
},
boutonYAller() {
if (typeof (this.d && this.d.lieu) !== 'string' || !this.d.lieu) return '';
return '<button class="cb-y-aller appui" data-a="cb-y-aller">' + CB_ICO.repere(14, '#7FE8DC', 2.4) + 'Y aller</button>';
},
portrait(nom, cle, classe) {
const c = cle || (this.d && this.d.visages && typeof this.d.visages === 'object' ? String(this.d.visages[nom] || '') : '');
const url = c && this.portraits[c];
const dedans = url ? '<img src="' + h(url) + '" alt="">' : '<span class="cb-initiales" style="background:' + cbDegrade(nom) + '">' + h(initiales(nom) || '?') + '</span>';
return '<span class="' + classe + '"' + (c ? ' data-portrait="' + h(c) + '"' : '') + '>' + dedans + '</span>';
},
titreDuel(c) {
const r = this.combattant(c, 'rouge').nom, b = this.combattant(c, 'bleu').nom;
const pr = cbPrenom(r), pb = cbPrenom(b);
return pr === pb ? r + ' contre ' + b : pr + ' contre ' + pb;
},
htmlAccueil() {
const d = this.d || {};
const hist = liste(d.historique).filter(x => x && typeof x === 'object').slice(0, 8);
const paris = liste(d.mesParis).filter(x => x && typeof x === 'object' && (x.coin === 'rouge' || x.coin === 'bleu')).slice(0, 8);
const refus = this.refus && this.refus.action === 'repondre' && Date.now() - this.refus.t < 8000 ? this.refus : null;
let html = this.entete(38, this.boutonYAller()) + '<div class="cb-defile defile">' +
(refus ? '<div class="cb-refus cb-refus-accueil">' + cbTexte(refus.texte) + '</div>' : '') + this.carteProchain(d);
html += '<div class="cb-section">Derniers combats</div><div class="cb-liste">' +
(hist.length ? hist.map(x => this.ligneCombat(x)).join('') : '<div class="cb-ligne cb-vide">Pas encore de combat au ring.</div>') + '</div>';
const bilan = typeof d.bilanSemaine === 'number' && isFinite(d.bilanSemaine) ? Math.round(d.bilanSemaine) : null;
if (paris.length) {
html += '<div class="cb-section cb-section-paris"><span>Mes paris</span>' +
(bilan != null ? '<span class="cb-bilan">' + cbTexte('Cette semaine : ' + (bilan > 0 ? '+' : '') + this.argent(bilan)) + '</span>' : '') + '</div>' +
'<div class="cb-mes-paris">' + paris.map(p => this.lignePari(p)).join('') + '</div>';
}
const on = d.prevenir !== false;
html += '<button class="cb-prevenir" data-a="cb-prevenir" role="switch" aria-checked="' + on + '"><span>Me prévenir des combats</span>' +
'<span class="cb-interrupteur' + (on ? ' on' : '') + '"><i></i></span></button>' +
'<div class="cb-explication cb-bas">' + cbTexte(this.explication()) + '</div><div class="cb-mention">Argent de Kaven, sans valeur réelle.</div></div>';
return html;
},
carteProchain(d) {
const c = this.combat();
const orga = d.orga && typeof d.orga === 'object' && d.orga.nom ? String(d.orga.nom) : '';
if (c && c.etat === 'invitation') return this.carteInvitations(d, c, orga);
const prochain = typeof d.prochain === 'number' ? d.prochain : null;
const reste = prochain != null ? prochain - this.osNow() : 0;
const plusTard = reste > 0;
let grand, texte;
if (!orga) {
grand = 'Fermé';
texte = 'Personne n\'organise en ce moment. Le métier « Organisateur de combats » est libre au F4.' +
(plusTard ? ' Premier combat possible à ' + cbHeure(prochain) + '.' : '');
} else if (d.jeSuisOrga) {
grand = plusTard ? cbHeure(prochain, true) : 'Maintenant';
texte = plusTard ? 'Tu peux relancer dans ' + cbDuree(reste) + '. Les deux combattants se choisissent au F2.'
: 'Tu peux lancer un combat : choisis les deux combattants au F2.';
} else {
grand = plusTard ? cbHeure(prochain, true) : 'Maintenant';
texte = cbPrenom(orga) + (plusTard ? ' peut relancer dans ' + cbDuree(reste) + '.' : ' peut lancer un combat dès maintenant.') +
(d.prevenir !== false ? ' Tu recevras une notif quand les paris s\'ouvrent.' : '');
}
return '<div class="cb-prochain"><span class="cb-etiquette">PROCHAIN COMBAT</span><span class="cb-prochain-grand">' + h(grand) + '</span>' +
'<span class="cb-prochain-texte">' + cbTexte(texte) + '</span>' + (orga ? this.ligneOrga(orga) : '') + '</div>';
},
ligneOrga(orga) {
const heure = new Date().getHours();
const quand = heure >= 18 || heure < 5 ? ' organise ce soir' : ' organise les combats';
return '<div class="cb-orga">' + this.portrait(orga, '', 'cb-avatar cb-avatar-orga') + '<span><b>' + h(orga) + '</b><span>' + quand + '</span></span></div>';
},
carteInvitations(d, c, orga) {
const moi = this.monCoin();
const r = this.combattant(c, 'rouge'), b = this.combattant(c, 'bleu');
let texte;
if (d.jeSuisOrga) texte = 'Invitations envoyées. On attend leurs réponses.';
else if (moi) {
const autre = this.combattant(c, CB_AUTRE[moi]);
texte = autre.accepte === true ? 'Vous avez accepté tous les deux : les paris s\'ouvrent.' : 'Tu as accepté. On attend la réponse de ' + cbPrenom(autre.nom) + '.';
} else texte = (orga ? cbPrenom(orga) : 'L\'organisateur') + ' attend leurs réponses. Les paris s\'ouvrent quand les deux acceptent.';
const statut = (f, coin) => '<div class="cb-statut ' + coin + (f.accepte === true ? ' oui' : '') + '"><i></i><b>' + h(cbPrenom(f.nom)) + '</b>' +
(f.accepte === true ? 'a accepté' : 'n\'a pas encore répondu') + '</div>';
return '<div class="cb-prochain"><span class="cb-etiquette">COMBAT EN VUE</span><span class="cb-prochain-duel">' + h(this.titreDuel(c)) + '</span>' +
'<span class="cb-prochain-texte">' + cbTexte(texte) + '</span><div class="cb-statuts">' + statut(r, 'rouge') + statut(b, 'bleu') + '</div>' +
(orga ? this.ligneOrga(orga) : '') + '</div>';
},
ligneCombat(x) {
const v = x.vainqueur === 'rouge' || x.vainqueur === 'bleu' ? x.vainqueur : '';
const nr = String(x.rouge == null ? '' : x.rouge), nb = String(x.bleu == null ? '' : x.bleu);
const gagnant = v === 'bleu' ? nb : nr, perdant = v === 'bleu' ? nr : nb;
const titre = v ? '<b>' + h(gagnant) + '</b> <span>bat ' + h(perdant) + '</span>' : '<b>' + h(nr) + '</b> <span>contre ' + h(nb) + '</span>';
const m = x.methode;
let comment = 'Annulé, mises rendues';
if (x.vainqueur === 'nul' || m === 'nul') comment = 'Match nul, mises rendues';
else if (v && m === 'ko') comment = 'Par KO en ' + cbChrono(x.duree);
else if (v && m === 'points') comment = 'Aux points';
else if (v && m === 'abandon') comment = 'Par abandon';
else if (v) comment = 'Victoire';
const rapport = v && typeof x.rapport === 'number' ? cbCote(x.rapport) : '–';
return '<div class="cb-ligne">' + this.portrait(gagnant, '', 'cb-avatar ' + (v || 'gris')) +
'<span class="cb-ligne-corps"><span class="cb-ligne-titre">' + titre + '</span><span class="cb-ligne-sous">' + h(comment) + ' · ' + this.argent(x.cagnotte) + '</span></span>' +
'<span class="cb-rapport"><b>' + rapport + '</b><span>rapport</span></span></div>';
},
lignePari(p) {
const coin = p.coin;
const sur = cbPrenom(coin === 'rouge' ? p.rouge : p.bleu) || (coin === 'rouge' ? 'le coin rouge' : 'le coin bleu');
const mise = cbEntier(p.mise), gain = cbEntier(p.gain);
let sous = 'En cours', droite = this.argent(mise, true), classe = 'gris';
if (p.etat === 'gagne' && gain > mise) {
sous = 'Gagné, cote finale ' + cbCote(mise > 0 ? gain / mise : 0);
droite = '+' + this.argent(gain - mise, true);
classe = 'vert';
} else if (p.etat === 'gagne') {
sous = 'Mise rendue, personne en face';
droite = this.argent(0, true);
} else if (p.etat === 'perdu') {
sous = gain > 0 && mise > 0 ? 'Perdu, on t\'a rendu ' + Math.floor(gain / mise * 100) + CB_NBSP + '%' : 'Perdu';
droite = '-' + this.argent(Math.max(0, mise - gain), true);
classe = 'sombre';
} else if (p.etat === 'rembourse') {
const hist = liste(this.d && this.d.historique).filter(x => x && String(x.id) === String(p.id))[0];
sous = mise > 0 && gain < mise ? 'Remboursé à ' + Math.floor(gain / mise * 100) + CB_NBSP + '%'
: (hist && hist.vainqueur === coin ? 'Mise rendue, personne en face' : 'Remboursé');
droite = this.argent(Math.min(0, gain - mise), true);
}
return '<div class="cb-pari-ligne"><span class="cb-pari-corps"><b>' + h(this.argent(mise)) + ' sur ' + h(sur) + '</b><span>' + h(sous) + '</span></span>' +
'<span class="cb-pari-net ' + classe + '">' + h(droite) + '</span></div>';
},
htmlParis() {
const c = this.combat(), mode = this.modeParis();
let html = this.entete(38, '<span class="cb-ouverts"><i></i>PARIS OUVERTS</span>') +
'<div class="cb-titre-ligne"><span class="cb-duel-nom">' + h(this.titreDuel(c)) + '</span><span class="cb-gong">Paris fermés dans <b id="cb-fermeture">0:00</b></span></div>';
if (mode === 'pris') {
html += '<div class="cb-duel compact"><div class="cb-minis">' + this.htmlMini(c, 'rouge') + this.htmlMini(c, 'bleu') + '</div>' + this.htmlRepartition() + '</div>' +
this.htmlCagnotte(312) + '<div class="cb-pris-titre">Pari pris</div>' + this.htmlTicketPris(c) +
'<div class="cb-explication cb-sous-ticket">' + cbTexte(this.explication()) + '</div>';
} else {
html += '<div class="cb-duel"><div class="cb-coins">' + this.htmlCoin(c, 'rouge') + this.htmlCoin(c, 'bleu') +
'<span class="cb-contre">contre</span></div>' + this.htmlRepartition() + '</div>' + this.htmlCagnotte(440) +
(mode === 'orga' ? this.htmlCommission(c) : this.htmlCoupon());
}
return html;
},
htmlCoin(c, coin) {
const f = this.combattant(c, coin);
return '<button class="cb-coin ' + coin + ' appui" id="cb-coin-' + coin + '" data-a="cb-coin" data-v="' + coin + '">' +
'<span class="cb-coin-etiquette">COIN ' + (coin === 'rouge' ? 'ROUGE' : 'BLEU') + '</span>' + this.portrait(f.nom, f.cle, 'cb-portrait') +
'<span class="cb-coin-nom">' + h(f.nom) + '</span><span class="cb-coin-palmares">' + h(cbPalmares(f.palmares)) + '</span>' +
'<span class="cb-coin-cote"><span>cote estimée</span><b id="cb-cote-' + coin + '">–</b><i id="cb-var-' + coin + '" class="cb-variation"></i></span><span class="cb-coche">' + CB_ICO.coche + '</span></button>';
},
htmlMini(c, coin) {
const f = this.combattant(c, coin), p = this.monPari(), mien = !!p && p.coin === coin;
return '<div class="cb-mini ' + coin + (mien ? ' choisi' : '') + '"' + (mien ? ' data-a="cb-remiser"' : '') + '>' + this.portrait(f.nom, f.cle, 'cb-portrait') +
'<span class="cb-mini-corps"><span class="cb-mini-nom">' + h(f.nom) + '</span><span class="cb-mini-cote"><b id="cb-cote-' + coin + '">–</b><i id="cb-var-' + coin + '" class="cb-variation"></i></span></span></div>';
},
htmlRepartition() {
return '<div class="cb-repartition"><div class="cb-barre"><span id="cb-barre-rouge" class="rouge"></span><span id="cb-barre-bleu" class="bleu"></span></div>' +
'<div class="cb-parts"><span id="cb-part-rouge" class="rouge"></span><span id="cb-part-bleu" class="bleu"></span></div></div>';
},
htmlCagnotte(haut) {
return '<div class="cb-cagnotte" style="top:' + haut + 'px"><span id="cb-parieurs">Cagnotte</span><b id="cb-cagnotte"></b></div>';
},
htmlCoupon() {
const d = this.devise();
return '<div class="cb-coupon"><div class="cb-coupon-haut"><span>' + (this.ajout ? 'Ajouter à ta mise' : 'Ton pari') + '</span><span class="cb-coupon-droite">' +
'<span id="cb-sur" class="cb-sur"><i></i><span id="cb-sur-nom"></span></span>' +
(this.ajout ? '<button class="cb-fermer appui" data-a="cb-ajout-fin" aria-label="Revenir au ticket">' + CB_ICO.fermer + '</button>' : '') + '</span></div>' +
'<label id="cb-saisie" class="cb-saisie"><span class="cb-mise-boite"><input id="cb-mise" class="cb-mise" type="text" inputmode="numeric" autocomplete="off" spellcheck="false" maxlength="13" placeholder="0">' +
'<span id="cb-miroir" class="cb-miroir"></span></span><span class="cb-curseur"></span><span class="cb-devise">' + h(d) + '</span>' +
'<span class="cb-sur-toi"><span id="cb-minimum"></span><br><span id="cb-argent"></span></span></label>' +
'<div class="cb-raccourcis"><button class="appui" data-a="cb-plus" data-v="1000">+1' + CB_NBSP + '000</button><button class="appui" data-a="cb-plus" data-v="5000">+5' + CB_NBSP + '000</button>' +
'<button class="appui" data-a="cb-plus" data-v="10000">+10' + CB_NBSP + '000</button></div>' +
'<div class="cb-gains"><div class="cb-gains-ligne"><span id="cb-si"></span><b id="cb-gain">–</b></div><span id="cb-note" class="cb-note"></span></div>' +
'<span id="cb-part-argent" class="cb-part-argent"></span>' +
'<button id="cb-parier" class="cb-parier" data-a="cb-parier">Parier</button><button id="cb-refus" class="cb-refus" data-a="cb-refus-fermer"></button></div>';
},
htmlCommission(c) {
const r = this.combattant(c, 'rouge'), b = this.combattant(c, 'bleu');
return '<div class="cb-coupon cb-commission"><div class="cb-coupon-haut"><span>Ta commission</span></div>' +
'<div class="cb-gains-ligne"><span>Si ' + h(cbPrenom(r.nom)) + ' gagne</span><b id="cb-com-rouge">–</b></div>' +
'<div class="cb-gains-ligne"><span>Si ' + h(cbPrenom(b.nom)) + ' gagne</span><b id="cb-com-bleu">–</b></div>' +
'<span class="cb-note">' + cbTexte('L\'organisateur ne parie pas. Ta part : la moitié des ' + Math.round(this.regles().commission * 100) +
' % pris sur l\'argent des perdants. Montants estimés jusqu\'à la fin des paris.') + '</span></div>';
},
numeroTicket(id) { return String(id == null ? '0' : id).replace(/\D/g, '').slice(-6).padStart(4, '0'); },
heurePari(c) {
const id = String(c && c.id);
const m = liste(this.d && this.d.mesParis).filter(x => x && String(x.id) === id && typeof x.t === 'number')[0];
const t = m ? m.t : this.heuresPari[id];
return t ? hm(t) : '';
},
htmlTicketPris(c) {
const p = this.monPari(), coin = p.coin, f = this.combattant(c, coin), moi = this.monCoin() === coin;
const qui = moi ? 'Gains estimés si tu gagnes' : 'Gains estimés si ' + cbPrenom(f.nom) + ' gagne';
return '<div class="cb-ticket cb-ticket-pris"><div class="cb-ticket-haut"><span>LE RING · TICKET ' + this.numeroTicket(c.id) + '</span><span>' + this.heurePari(c) + '</span></div>' +
'<div class="cb-ticket-nom"><span>' + h(f.nom) + '</span><span class="cb-puce-coin ' + coin + '"><i></i>coin ' + coin + '</span></div>' +
'<div class="cb-ticket-lignes"><div><span>Mise</span><b id="cb-t-mise"></b></div><div><span>Cote estimée</span><b id="cb-t-cote"></b></div>' +
'<div><span>' + h(qui) + '</span><b id="cb-t-gain"></b></div></div><div class="cb-pointilles"></div><i class="cb-poincon g"></i><i class="cb-poincon d"></i>' +
'<div class="cb-ticket-pied">' + cbTexte('La cote se fige à la fin des paris : tous ceux qui ont misé sur ' + (moi ? 'toi' : cbPrenom(f.nom)) + ' toucheront la même.') + '</div></div>';
},
explication() {
return 'Tu paries contre les autres joueurs : les gagnants se partagent l\'argent des perdants, moins ' + Math.round(this.regles().commission * 100) +
' % de commission. Si personne ne mise en face, ta mise t\'est rendue.';
},
brancherSaisie(garder) {
const i = $('#cb-mise');
if (!i) return;
i.value = this.mise ? cbGroupes(this.mise, ' ') : '';
const auBout = () => setTimeout(() => {
if (i.selectionStart !== i.selectionEnd) return;
const n = i.value.length;
try { i.setSelectionRange(n, n); } catch (e) {   }
}, 0);
i.addEventListener('input', () => {
this.mise = chiffres(i.value).replace(/^0+/, '').slice(0, 9);
const v = this.mise ? cbGroupes(this.mise, ' ') : '';
if (i.value !== v) i.value = v;
i.setSelectionRange(v.length, v.length);
if (this.refus && this.refus.action === 'parier') this.refus = null;
this.majCoupon();
});
i.addEventListener('keydown', e => {
if (e.key === 'Enter') { e.preventDefault(); i.blur(); }
else if (e.key === 'ArrowLeft' || e.key === 'ArrowRight' || e.key === 'Home' || e.key === 'End') e.preventDefault();
});
i.addEventListener('focus', auBout);
i.addEventListener('click', auBout);
if (garder) { viser(i); auBout(); }
if (document.fonts && document.fonts.ready) document.fonts.ready.then(() => this.majLargeurMise());
},
coinCoupon() {
if (this.orga()) return null;
const p = this.monPari();
if (p) return p.coin;
return this.monCoin() || (this.choix === 'rouge' || this.choix === 'bleu' ? this.choix : null);
},
argentSurMoi() {
const a = this.d && typeof this.d.argent === 'number' ? this.d.argent : (typeof E.joueur.argent === 'number' ? E.joueur.argent : null);
return a == null ? null : Math.max(0, Math.floor(a));
},
etatCoupon() {
const R = this.regles(), coin = this.coinCoupon(), mise = Number(this.mise) || 0, a = this.argentSurMoi();
let raison = '';
if (!coin) raison = 'Choisis un combattant';
else if (mise && mise < R.miseMin) raison = 'Mise minimum : ' + this.argent(R.miseMin);
else if (mise > R.miseMax) raison = 'Au plus ' + this.argent(R.miseMax) + ' d\'un coup';
else if (mise && a != null && mise > a) raison = 'Pas assez d\'argent sur toi';
return { coin: coin, mise: mise, raison: raison, pret: !!coin && mise >= R.miseMin && !raison };
},
htmlDirect() {
const c = this.combat(), p = this.monPari();
const cellule = coin => '<div class="cb-d-cote ' + coin + '"><span class="cb-coin-etiquette">COIN ' + (coin === 'rouge' ? 'ROUGE' : 'BLEU') + '</span>' +
'<span class="cb-d-cote-ligne"><span>' + h(cbPrenom(this.combattant(c, coin).nom)) + '</span><b id="cb-cote-' + coin + '">–</b></span></div>';
let html = this.entete(30, '<span id="cb-entete-droite" class="cb-entete-droite"></span>') +
'<div class="cb-d-titre"><span>' + h(this.titreDuel(c)) + '</span><span>Cotes figées à la fin des paris</span></div>' +
'<div class="cb-d-cotes">' + cellule('rouge') + cellule('bleu') + '</div>' +
'<div class="cb-cagnotte" style="top:484px"><span>Cagnotte</span><b id="cb-cagnotte"></b></div>';
if (p) {
const f = this.combattant(c, p.coin), moi = this.monCoin() === p.coin;
html += '<div class="cb-ticket cb-ticket-direct"><span class="cb-td-haut">TON PARI · TICKET ' + this.numeroTicket(c.id) + '</span>' +
'<span class="cb-td-mise">' + h(this.argent(p.mise)) + ' sur ' + h(moi ? 'toi' : cbPrenom(f.nom)) + '</span>' +
'<div class="cb-td-ligne"><span>' + (moi ? 'Si tu gagnes, tu touches' : 'S\'il gagne, tu touches') + '</span><b id="cb-t-gain"></b></div></div>';
}
if (typeof this.d.lieu === 'string' && this.d.lieu) {
html += '<button class="cb-d-aller appui" data-a="cb-y-aller" style="top:' + (p ? 676 : 530) + 'px">' + CB_ICO.repere(18, '#7FE8DC', 2) +
'<span>Y aller</span><span class="cb-d-aller-sous">par la plaque d\'égout</span></button>';
}
return html;
},
donneesResultat() {
const c = this.combat();
if (c && c.etat === 'fin') return { id: String(c.id), combat: c, res: c.resultat && typeof c.resultat === 'object' ? c.resultat : {}, pari: this.monPari(), orga: String(c.orga || ''), monCoin: this.monCoin() };
const r = this.resultat || { combat: {}, pari: null };
return { id: r.id, combat: r.combat, res: r.combat.resultat && typeof r.combat.resultat === 'object' ? r.combat.resultat : {}, pari: r.pari, orga: r.orga, monCoin: r.monCoin };
},
htmlResultat() {
const r = this.donneesResultat(), c = r.combat, res = r.res;
const v = res.vainqueur === 'rouge' || res.vainqueur === 'bleu' ? res.vainqueur : '';
const rendu = !v;
const t = this.totaux(c);
const fr = this.combattant(c, 'rouge'), fb = this.combattant(c, 'bleu');
let html = this.entete(30, '<span class="cb-entete-droite">' + (res.vainqueur === 'annule' ? 'Combat annulé' : 'Combat terminé') + '</span>');
const p = r.pari && (r.pari.coin === 'rouge' || r.pari.coin === 'bleu') ? r.pari : null;
if (p) html += this.htmlTicketResultat(r, c, res, p);
let com;
if (rendu) com = res.vainqueur === 'annule' ? 'Combat annulé : chaque mise est rendue, pas de commission.' : 'Match nul : chaque mise est rendue, pas de commission.';
else {
const perdant = CB_AUTRE[v], B = t[perdant], cm = Math.floor(this.regles().commission * B);
const g = this.combattant(c, v), l = this.combattant(c, perdant);
if (cm <= 0) com = 'Personne n\'avait misé sur ' + cbPrenom(l.nom) + ' : pas de commission.';
else if (!t[v] && res.commission === 0) com = 'Personne n\'avait misé sur ' + cbPrenom(g.nom) + ' : chaque mise est rendue, pas de commission.';
else {
const qui = res.methode === 'abandon' ? [r.orga ? cbPrenom(r.orga) : 'l\'organisateur', cbPrenom(g.nom)] : [r.orga ? cbPrenom(r.orga) : 'l\'organisateur', cbPrenom(fr.nom), cbPrenom(fb.nom)];
com = 'Commission du combat : ' + this.argent(cm) + ', partagés entre ' + (qui.length > 2 ? qui.slice(0, -1).join(', ') + ' et ' + qui[qui.length - 1] : qui.join(' et ')) + '.';
if (!t[v]) com += ' Personne n\'avait misé sur ' + cbPrenom(g.nom) + ' : le reste revient aux perdants.';
}
}
const tot = t.rouge + t.bleu;
const pr = tot ? Math.round(t.rouge / tot * 100) : 50;
html += '<div class="cb-r-bas" style="top:' + (p ? 608 : 330) + 'px"><div class="cb-r-com">' + cbTexte(com) + '</div>' +
'<div class="cb-r-repartition"><div class="cb-r-noms"><span>' + h(cbPrenom(fr.nom)) + ' · coin rouge</span><span>' + h(cbPrenom(fb.nom)) + ' · coin bleu</span></div>' +
'<div class="cb-barre"><span class="rouge" style="flex:' + pr + ' 1 0"></span><span class="bleu" style="flex:' + (100 - pr) + ' 1 0"></span></div>' +
'<div class="cb-parts"><span class="rouge">' + h(this.argent(t.rouge)) + ' sur lui</span><span class="bleu">' + h(this.argent(t.bleu)) + '</span></div></div></div>' +
'<button class="cb-gris-bouton cb-retour appui" data-a="cb-retour">Retour au Ring</button>';
return html;
},
htmlTicketResultat(r, c, res, p) {
const f = this.combattant(c, p.coin), mise = cbEntier(p.mise), v = res.vainqueur;
const final = p.etat === 'gagne' || p.etat === 'perdu' || p.etat === 'rembourse';
const gagnant = v === 'rouge' || v === 'bleu';
let gain = cbEntier(p.gain);
if (!final) gain = !gagnant ? mise : (v === p.coin ? this.gainSi(c, p.coin, mise, 0) : 0);
let tampon = 'REMBOURSÉ', classe = 'rendu long', label = 'On te rend', sous = v === 'annule' ? 'Combat annulé' : 'Match nul';
if (gagnant && v === p.coin && gain > mise) {
tampon = 'GAGNÉ'; classe = 'gagne'; label = 'Tu touches'; sous = 'dont ' + this.argent(gain - mise) + ' de gains';
} else if (gagnant && v === p.coin) {
tampon = 'MISE RENDUE'; sous = 'Personne n\'avait misé en face';
} else if (gagnant && mise > 0 && gain >= mise) {
sous = 'Personne n\'avait misé sur ' + cbPrenom(this.combattant(c, v).nom);
} else if (gagnant) {
tampon = 'PERDU'; classe = 'perdu'; label = 'Tu touches';
sous = gain > 0 && mise > 0 ? 'On te rend ' + Math.floor(gain / mise * 100) + ' % de ta mise' : 'Mise perdue';
}
const cote = v === p.coin && typeof res.rapport === 'number' ? res.rapport : this.cote(c, p.coin, 0);
const lignes = '<div><span>Mise</span><b>' + h(this.argent(mise, true)) + '</b></div>' +
(gagnant ? '<div><span>Cote finale</span><b>' + cbCote(cote) + '</b></div>' : '');
return '<div class="cb-ticket cb-ticket-resultat"><div class="cb-ticket-haut"><span>LE RING · TICKET ' + this.numeroTicket(r.id) + '</span><span>' + this.heurePari(c) + '</span></div>' +
'<div class="cb-tr-nom">' + h(f.nom) + '</div><div class="cb-ticket-lignes cb-tr-lignes">' + lignes + '</div>' +
'<div class="cb-pointilles"></div><i class="cb-poincon g"></i><i class="cb-poincon d"></i>' +
'<div class="cb-tr-bas"><span>' + label + '</span><b>' + h(this.argent(gain, true)) + '</b><span>' + cbTexte(sous) + '</span></div>' +
'<div class="cb-tampon ' + classe + '">' + tampon + '</div></div>';
},
htmlInvitation() {
const i = this.invitation(), c = this.combat() || {};
const coin = i.coin === 'bleu' ? 'bleu' : 'rouge', autre = CB_AUTRE[coin];
const adv = c[autre] ? this.combattant(c, autre) : { nom: String(i.adversaire || ''), palmares: null, cle: '' };
const R = this.regles();
const orga = cbPrenom(i.orga || c.orga || 'L\'organisateur');
const ligne = (ico, fond, texte) => '<div class="cb-i-ligne"><span class="cb-i-ico" style="background:' + fond + '">' + ico + '</span><span>' + cbTexte(texte) + '</span></div>';
return this.entete(30, '') +
'<div class="cb-i-flux"><div class="cb-i-haut"><span class="cb-etiquette">INVITATION</span><span class="cb-i-titre">' + h(orga) + ' te propose un combat</span></div>' +
'<div class="cb-i-carte">' + this.portrait(adv.nom, adv.cle, 'cb-portrait ' + autre) + '<span class="cb-i-qui"><span>contre</span><b>' + h(adv.nom) + '</b><span>' + h(cbPalmaresLong(adv.palmares)) + '</span></span></div>' +
'<div class="cb-i-lignes">' +
ligne(CB_ICO.gant, 'rgba(240,106,90,.14)', 'Mains nues, ' + R.pv + ' PV, ' + Math.round(R.duree / 60) + ' min au plus. Tu seras coin ' + coin + '.') +
ligne(CB_ICO.coeur, 'rgba(127,232,220,.12)', 'Personne ne meurt : au KO, c\'est fini. Ta vie et ton gilet te sont rendus après.') +
ligne(CB_ICO.pieces, 'rgba(255,209,102,.14)', 'Tu touches ' + Math.round(R.vainqueur * 100) + ' % de la commission si tu gagnes, ' + Math.round(R.perdant * 100) + ' % si tu perds.') +
ligne(CB_ICO.repere(18, '#8CC8FF', 2), 'rgba(140,200,255,.12)', 'Après ' + R.paris + ' s de paris, tu seras dans ton coin du ring, puis gong.') +
'</div></div>' +
'<div class="cb-i-temps"><div class="cb-i-temps-ligne"><span id="cb-i-consigne">Réponds avant la fin du temps</span><b id="cb-i-reste">0:00</b></div><div class="cb-i-barre"><span id="cb-i-barre"></span></div></div>' +
'<div class="cb-i-boutons"><button id="cb-refuser" class="cb-gris-bouton appui" data-a="cb-repondre" data-v="non">Refuser</button>' +
'<button id="cb-accepter" class="cb-jaune appui" data-a="cb-repondre" data-v="oui">J\'accepte</button><div id="cb-i-refus" class="cb-refus cb-i-refus"></div></div>';
},
rendreVideo(ecran) {
const v = $('#cb-video');
const montre = ecran === 'direct' || ecran === 'resultat';
v.className = 'cb-video' + (montre ? ' visible ' + ecran : '');
let html = '';
if (ecran === 'direct') {
const c = this.combat();
const nom = coin => h(cbPrenom(this.combattant(c, coin).nom));
html = '<div class="cb-live"><i></i>EN DIRECT</div><div id="cb-chrono" class="cb-chrono">0:00</div><div class="cb-degrade"></div>' +
'<div class="cb-pv-ligne"><div class="cb-pv rouge"><div class="cb-pv-haut"><span>' + nom('rouge') + '</span><b id="cb-pv-rouge"></b></div><div class="cb-pv-barre"><span id="cb-pvb-rouge"></span></div></div>' +
'<div class="cb-pv bleu"><div class="cb-pv-haut"><b id="cb-pv-bleu"></b><span>' + nom('bleu') + '</span></div><div class="cb-pv-barre"><span id="cb-pvb-bleu"></span></div></div></div>' +
'<div id="cb-prepa" class="cb-prepa"><b>Les jeux sont faits</b><span id="cb-prepa-gong"></span></div>';
} else if (ecran === 'resultat') {
const r = this.donneesResultat(), res = r.res, c = r.combat;
const v2 = res.vainqueur === 'rouge' || res.vainqueur === 'bleu' ? res.vainqueur : '';
const g = v2 ? cbPrenom(this.combattant(c, v2).nom) : '';
let mot = 'Annulé', taille = 'moyen', texte = 'Tout le monde est remboursé';
if (v2 && res.methode === 'ko') { mot = 'K.O.'; taille = ''; texte = g + ' gagne par KO en ' + cbChrono(res.duree); }
else if (v2 && res.methode === 'points') {
mot = 'Aux points'; taille = 'petit'; texte = g + ' gagne aux points';
const pv = res.pv && typeof res.pv === 'object' ? res.pv : null;
if (pv && typeof pv[v2] === 'number' && typeof pv[CB_AUTRE[v2]] === 'number') texte += ' (' + Math.round(pv[v2]) + ' contre ' + Math.round(pv[CB_AUTRE[v2]]) + ')';
}
else if (v2 && res.methode === 'abandon') { mot = 'Abandon'; texte = g + ' gagne par abandon'; }
else if (v2) { mot = 'Victoire'; texte = g + ' gagne'; }
else if (res.vainqueur === 'nul') {
mot = 'Match nul'; taille = 'petit'; texte = 'Égalité : tout le monde est remboursé';
const pv = res.pv && typeof res.pv === 'object' ? res.pv : null;
if (pv && typeof pv.rouge === 'number' && pv.rouge === pv.bleu) texte = 'Égalité à ' + Math.round(pv.rouge) + ' PV : tout le monde est remboursé';
}
if (res.vainqueur === 'annule' && res.raison) texte = String(res.raison);
html = '<div class="cb-voile"></div><div class="cb-ko"><span class="cb-ko-mot ' + taille + '">' + h(mot) + '</span><span class="cb-ko-texte">' + cbTexte(texte) + '</span></div>';
}
$('#cb-surimpression').innerHTML = html;
},
videoVoulue() {
const c = this.combat();
return !!c && CB_DIRECT[c.etat] === true && (c.etat !== 'fin' || !!(c.resultat && c.resultat.pv)) &&
(this.ecran === 'direct' || this.ecran === 'resultat');
},
majVideo() {
const v = $('#cb-video');
let r = '';
if (this.pose && vueActive === 'combat' && this.videoVoulue() && v && v.offsetParent) {
const x = rectDe(v);
if (x && x.l > 0 && x.h > 0) r = JSON.stringify(x);
}
if (r !== this.videoRect) {
this.videoRect = r;
action('combat_video', r ? JSON.parse(r) : {});
}
this.appliquerTrou();
},
appliquerTrou() {
const v = $('#cb-video');
const trou = this.videoActive && E.ouvert && this.pose && vueActive === 'combat' && !!this.videoRect && this.videoVoulue();
ECRAN.classList.toggle('cb-trou', trou);
if (!v) return;
v.classList.toggle('trou', trou);
v.classList.toggle('pause', !E.ouvert && this.videoVoulue());
},
maj() {
if (this.ecran === 'paris') this.majParis();
else if (this.ecran === 'direct') this.majDirect();
else if (this.ecran === 'invitation') this.majInvitation();
else if (this.ecran === 'accueil') {
const html = this.htmlAccueil();
if (html !== this.dernierHtml) {
const f = $('.cb-defile', this.el);
const haut = f ? f.scrollTop : 0;
$('#cb-page').innerHTML = html;
this.dernierHtml = html;
const f2 = $('.cb-defile', this.el);
if (f2) f2.scrollTop = haut;
}
}
},
texte(id, t) {
const el = document.getElementById(id);
if (el && el.textContent !== t) el.textContent = t;
return el;
},
resteFermeture(c) {
const R = this.regles();
if (typeof c.fermeture === 'number') return c.fermeture - this.curTime();
if (typeof c.paris === 'number') return c.paris + R.paris - this.osNow();
if (typeof c.gong === 'number') return c.gong - R.preparation - this.curTime();
return 0;
},
resteGong(c) {
const R = this.regles();
if (typeof c.gong === 'number') return c.gong - this.curTime();
if (typeof c.fermeture === 'number') return c.fermeture + R.preparation - this.curTime();
if (typeof c.paris === 'number') return c.paris + R.paris + R.preparation - this.osNow();
return 0;
},
majRepartition(c) {
const t = this.totaux(c), tot = t.rouge + t.bleu;
const pr = tot ? Math.round(t.rouge / tot * 100) : 50;
const br = document.getElementById('cb-barre-rouge'), bb = document.getElementById('cb-barre-bleu');
if (br) br.style.flex = pr + ' 1 0';
if (bb) bb.style.flex = (100 - pr) + ' 1 0';
this.texte('cb-part-rouge', tot ? pr + CB_NBSP + '% de l\'argent' : 'Personne n\'a encore misé');
this.texte('cb-part-bleu', tot ? (100 - pr) + CB_NBSP + '%' : '');
const n = cbEntier(c.parieurs && c.parieurs.rouge) + cbEntier(c.parieurs && c.parieurs.bleu);
this.texte('cb-parieurs', n ? 'Cagnotte · ' + n + ' parieur' + (n > 1 ? 's' : '') : 'Cagnotte');
this.texte('cb-cagnotte', this.argent(tot, true));
this.majCotes(c);
},
majCotes(c) {
['rouge', 'bleu'].forEach(coin => {
const x = this.cote(c, coin, 0), t = cbCote(x);
this.texte('cb-cote-' + coin, t);
const avant = this.cotesVues[coin];
this.cotesVues[coin] = x;
const v = document.getElementById('cb-var-' + coin);
if (!v || avant == null || x == null || t === cbCote(avant)) return;
v.className = 'cb-variation ' + (x > avant ? 'hausse' : 'baisse');
clearTimeout(this.minuteursCote[coin]);
this.minuteursCote[coin] = setTimeout(() => { v.className = 'cb-variation'; }, 3000);
});
},
majParis() {
const c = this.combat();
if (!c) return;
this.texte('cb-fermeture', cbChrono(this.resteFermeture(c)));
this.majRepartition(c);
const mode = this.modeParis();
if (mode === 'pris') {
const p = this.monPari(), mise = cbEntier(p.mise);
this.texte('cb-t-mise', this.argent(mise, true));
this.texte('cb-t-cote', cbCote(this.cote(c, p.coin, 0)));
this.texte('cb-t-gain', this.argent(this.gainSi(c, p.coin, mise, 0), true));
} else if (mode === 'orga') {
const t = this.totaux(c), R = this.regles();
['rouge', 'bleu'].forEach(coin => {
const cm = Math.floor(R.commission * t[CB_AUTRE[coin]]);
this.texte('cb-com-' + coin, this.argent(Math.floor(cm * (1 - R.vainqueur - R.perdant)), true));
});
} else this.majCoupon();
},
majCoupon() {
const c = this.combat();
if (!c || !$('#cb-mise')) return;
const e = this.etatCoupon(), coin = e.coin, moi = this.monCoin(), p = this.monPari();
['rouge', 'bleu'].forEach(k => {
const b = document.getElementById('cb-coin-' + k);
if (!b) return;
b.classList.toggle('choisi', coin === k);
b.classList.toggle('bloque', (!!moi && moi !== k) || (!!p && p.coin !== k));
});
const sur = $('#cb-sur');
if (sur) {
sur.className = 'cb-sur' + (coin ? ' ' + coin : ' aucun');
this.texte('cb-sur-nom', coin ? 'sur ' + (moi === coin ? 'toi' : cbPrenom(this.combattant(c, coin).nom)) : '');
}
const a = this.argentSurMoi();
this.texte('cb-minimum', this.argent(this.regles().miseMin) + ' minimum');
this.texte('cb-argent', a == null ? '' : 'sur toi ' + this.argent(a));
this.majLargeurMise();
const saisie = $('#cb-saisie');
if (saisie) saisie.classList.toggle('pleine', !!this.mise);
const deja = p && p.coin === coin ? cbEntier(p.mise) : 0;
const f = coin ? this.combattant(c, coin) : null;
this.texte('cb-si', coin ? 'Gains estimés si ' + (moi === coin ? 'tu gagnes' : cbPrenom(f.nom) + ' gagne') : 'Choisis ton combattant');
let gain = '–', note;
if (!coin) note = 'Touche un des deux coins pour parier sur lui.';
else if (!e.mise) note = 'La cote bouge jusqu\'à la fin des paris, puis elle est figée.';
else {
gain = this.argent(this.gainSi(c, coin, deja + e.mise, e.mise), true);
const autre = this.totaux(c)[CB_AUTRE[coin]];
note = autre > 0 ? 'Cote estimée avec ta mise : ' + cbCote(this.cote(c, coin, e.mise)) + '. Elle bouge jusqu\'à la fin des paris, puis elle est figée.'
: 'Personne n\'a misé en face pour l\'instant : si ça ne change pas, ta mise te sera rendue.';
}
const g = this.texte('cb-gain', gain);
if (g) g.classList.toggle('sans', gain === '–');
const n = $('#cb-note');
if (n) { const x = cbTexte(note); if (n.innerHTML !== x) n.innerHTML = x; }
const part = e.pret && a ? Math.round(e.mise / a * 100) : 0;
this.texte('cb-part-argent', part > 50 ? 'Tu mises ' + part + CB_NBSP + '% de ton argent sur toi.' : '');
const b = $('#cb-parier'), r = $('#cb-refus');
const refus = this.refus && this.refus.action === 'parier' && Date.now() - this.refus.t < 8000 ? this.refus : null;
if (b) {
b.style.display = refus ? 'none' : '';
b.disabled = !!this.envoi || !e.pret;
const l = this.envoi ? 'Pari en cours…' : (e.pret ? 'Parier ' + this.argent(e.mise) : (e.raison || 'Parier'));
if (b.textContent !== l) b.textContent = l;
}
if (r) {
r.style.display = refus ? '' : 'none';
if (refus) { const x = cbTexte(refus.texte); if (r.innerHTML !== x) r.innerHTML = x; }
}
},
zoomPage() { return (ECRAN.getBoundingClientRect().width / 390) || 1; },
majLargeurMise() {
const i = $('#cb-mise'), m = $('#cb-miroir'), s = $('#cb-saisie');
if (!i || !m) return;
const n = this.mise.length;
const taille = n > 6 ? String(Math.min(n, 9)) : '';
if (s && (s.getAttribute('data-taille') || '') !== taille) {
if (taille) s.setAttribute('data-taille', taille); else s.removeAttribute('data-taille');
}
const t = i.value || i.placeholder || '0';
if (m.textContent !== t) m.textContent = t;
const l = Math.ceil(m.getBoundingClientRect().width / this.zoomPage()) + 'px';
if (i.style.width !== l) i.style.width = l;
},
majDirect() {
const c = this.combat();
if (!c) return;
const R = this.regles(), prepa = c.etat === 'preparation';
const v = $('#cb-video');
if (v) v.classList.toggle('prepa', prepa);
const dr = this.direct && String(this.direct.id) === String(c.id) ? this.direct : null;
const fin = dr && typeof dr.fin === 'number' ? dr.fin : (typeof c.fin === 'number' ? c.fin : null);
this.texte('cb-chrono', prepa || fin == null ? cbChrono(R.duree) : cbChrono(fin - this.curTime()));
this.texte('cb-prepa-gong', prepa ? 'Gong dans ' + cbChrono(this.resteGong(c)) : '');
['rouge', 'bleu'].forEach(coin => {
const f = this.combattant(c, coin);
let pv = dr && dr.pv && typeof dr.pv[coin] === 'number' ? dr.pv[coin] : (typeof f.pv === 'number' ? f.pv : R.pv);
pv = Math.max(0, Math.min(R.pv, Math.round(pv)));
this.texte('cb-pv-' + coin, String(pv));
const b = document.getElementById('cb-pvb-' + coin);
const l = (pv / R.pv * 100).toFixed(1) + '%';
if (b && b.style.width !== l) b.style.width = l;
});
const t = this.totaux(c), n = cbEntier(c.parieurs && c.parieurs.rouge) + cbEntier(c.parieurs && c.parieurs.bleu);
this.texte('cb-entete-droite', n ? n + ' parieur' + (n > 1 ? 's' : '') : 'Aucun parieur');
this.texte('cb-cagnotte', this.argent(t.rouge + t.bleu, true));
['rouge', 'bleu'].forEach(coin => this.texte('cb-cote-' + coin, cbCote(this.cote(c, coin, 0))));
const p = this.monPari();
if (p) this.texte('cb-t-gain', this.argent(this.gainSi(c, p.coin, cbEntier(p.mise), 0), true));
},
majInvitation() {
const i = this.invitation();
if (!i) return;
const R = this.regles();
const reste = typeof i.expire === 'number' ? i.expire - this.curTime() : R.reponse;
const fini = reste <= 0;
this.texte('cb-i-reste', cbChrono(reste));
this.texte('cb-i-consigne', fini ? 'Temps écoulé' : 'Réponds avant la fin du temps');
const b = document.getElementById('cb-i-barre');
const l = Math.max(0, Math.min(100, reste / R.reponse * 100)).toFixed(1) + '%';
if (b && b.style.width !== l) b.style.width = l;
const refus = this.refus && this.refus.action === 'repondre' && Date.now() - this.refus.t < 8000 ? this.refus : null;
const oui = $('#cb-accepter'), non = $('#cb-refuser'), r = $('#cb-i-refus');
[oui, non].forEach(x => { if (x) { x.disabled = fini || !!this.reponse; x.style.display = refus ? 'none' : ''; } });
if (oui) { const t = this.reponse && this.reponse.accepte ? 'Réponse envoyée…' : 'J\'accepte'; if (oui.textContent !== t) oui.textContent = t; }
if (non) { const t = this.reponse && !this.reponse.accepte ? 'Réponse envoyée…' : 'Refuser'; if (non.textContent !== t) non.textContent = t; }
if (r) {
r.style.display = refus ? '' : 'none';
if (refus) { const x = cbTexte(refus.texte); if (r.innerHTML !== x) r.innerHTML = x; }
}
},
tic() {
if (vueActive !== 'combat') {
clearInterval(this.minuteur);
this.minuteur = 0;
return;
}
if (this.refus && Date.now() - this.refus.t > 8000) this.refus = null;
this.afficher();
},
choisir(coin) {
if (coin !== 'rouge' && coin !== 'bleu' || this.orga() || this.envoi) return;
const moi = this.monCoin(), p = this.monPari();
if ((moi && moi !== coin) || (p && p.coin !== coin)) return;
son('clic');
this.choix = coin;
this.majCoupon();
},
plus(n) {
if (this.envoi) return;
son('clic');
this.mise = String(Math.min(999999999, (Number(this.mise) || 0) + n));
this.refus = null;
const i = $('#cb-mise');
if (i) i.value = cbGroupes(this.mise, ' ');
this.majCoupon();
},
parier() {
const e = this.etatCoupon();
if (!e.pret || this.envoi) return;
son('envoi');
this.envoi = Date.now();
this.miseAvant = this.monPari() ? cbEntier(this.monPari().mise) : 0;
this.refus = null;
action('combat_parier', { coin: e.coin, mise: e.mise });
clearTimeout(this.envoiMinuteur);
this.envoiMinuteur = setTimeout(() => {
if (!this.envoi) return;
this.envoi = 0;
this.demandeA = 0;
this.demander();
if (vueActive === 'combat') this.maj();
}, 5000);
const i = $('#cb-mise');
if (i) i.blur();
this.majCoupon();
},
repondre(accepte) {
const i = this.invitation();
if (!i || this.reponse) return;
if (typeof i.expire === 'number' && i.expire - this.curTime() <= 0) return;
son(accepte ? 'envoi' : 'clic');
this.reponse = { accepte: accepte };
this.refus = null;
action('combat_repondre', { accepte: accepte });
clearTimeout(this.reponseMinuteur);
this.reponseMinuteur = setTimeout(() => {
if (!this.reponse) return;
this.reponse = 0;
this.demandeA = 0;
this.demander();
if (vueActive === 'combat') this.maj();
}, 5000);
this.maj();
},
yAller() {
const id = this.d && typeof this.d.lieu === 'string' ? this.d.lieu : '';
if (!id) return;
const l = E.lieux.filter(x => String(x.id) === id)[0];
if (l) Plans.aller(l);
else { son('clic'); action('gps_destination', { id: id }); }
aller('plans');
},
prevenir() {
const d = this.d;
if (!d) return;
son('clic');
d.prevenir = d.prevenir === false;
action('combat_prevenir', { actif: d.prevenir });
this.maj();
},
retour() {
son('clic');
this.resultat = null;
this.afficher();
},
ile() {
const c = this.combat();
if (!c || vueActive === 'combat') return null;
if (c.etat === 'paris') return { icone: CB_GANT_ILE, texte: 'Paris ' + cbChrono(this.resteFermeture(c)) };
if (c.etat === 'preparation') return { icone: CB_GANT_ILE, texte: 'Gong ' + cbChrono(this.resteGong(c)) };
if (c.etat === 'combat') {
const dr = this.direct && String(this.direct.id) === String(c.id) ? this.direct : null;
const fin = dr && typeof dr.fin === 'number' ? dr.fin : (typeof c.fin === 'number' ? c.fin : null);
return { icone: CB_GANT_ILE, texte: 'Direct ' + cbChrono(fin == null ? this.regles().duree : fin - this.curTime()) };
}
return null;
}
});
ACTIONS['cb-coin'] = el => Combat.choisir(el.dataset.v);
ACTIONS['cb-plus'] = el => Combat.plus(Number(el.dataset.v) || 0);
ACTIONS['cb-parier'] = () => Combat.parier();
ACTIONS['cb-refus-fermer'] = () => { Combat.refus = null; Combat.maj(); };
ACTIONS['cb-remiser'] = () => { son('clic'); Combat.ajout = true; Combat.afficher(); };
ACTIONS['cb-ajout-fin'] = () => { son('clic'); Combat.ajout = false; Combat.mise = ''; Combat.refus = null; Combat.afficher(); };
ACTIONS['cb-repondre'] = el => Combat.repondre(el.dataset.v === 'oui');
ACTIONS['cb-y-aller'] = () => Combat.yAller();
ACTIONS['cb-prevenir'] = () => Combat.prevenir();
ACTIONS['cb-retour'] = () => Combat.retour();
(function () {
const ouvert = RECEPTION.ouvert;
RECEPTION.ouvert = d => {
ouvert(d);
Combat.appliquerTrou();
if (d && vueActive === 'combat') Combat.demander();
};
RECEPTION.combat = d => Combat.recevoir(d);
RECEPTION.combat_direct = d => Combat.recevoirDirect(d);
RECEPTION.combat_retour = d => Combat.recevoirRetour(d);
RECEPTION.combat_portrait = d => Combat.recevoirPortrait(d);
RECEPTION.combat_video = d => Combat.recevoirVideo(d);
Ile.combat = () => Combat.ile();
let essais = 0;
const demander = () => {
if (window.gmod && typeof gmod.action === 'function') action('combat_etat', {});
else if (++essais < 80) setTimeout(demander, 250);
};
demander();
})();











function pzPouce(haut, t) {
return '<svg width="' + t + '" height="' + t + '" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">' +
'<g' + (haut ? '' : ' transform="rotate(180 12 12)"') + '><path d="M7 10v12"/><path d="M15 5.88 14 10h5.83a2 2 0 0 1 1.92 2.56l-2.33 8A2 2 0 0 1 17.5 22H4a2 2 0 0 1-2-2v-8a2 2 0 0 1 2-2h2.76a2 2 0 0 0 1.79-1.11L12 2a3.13 3.13 0 0 1 3 3.88Z"/></g></svg>';
}
function pzVoteDe(v) {
const n = Number(v);
return n === 1 ? 1 : n === -1 ? -1 : 0;
}
function pzExtrait(t) {
const s = String(t == null ? '' : t).replace(/\s+/g, ' ').trim();
return s.length > 170 ? s.slice(0, 167).replace(/\s+\S*$/, '') + '…' : s;
}

function pzQuand(t) {
if (!t) return '';
const d = new Date(t * 1000), auj = new Date(maintenant() * 1000);
if (memeJour(d, auj)) return hm(t);
if (memeJour(d, new Date(auj.getTime() - 86400000))) return 'Hier';
return pad(d.getDate()) + '/' + pad(d.getMonth() + 1);
}
function pzQuandLong(t) {
if (!t) return '';
const j = jourRelatif(t);
return (j === 'Aujourd\'hui' ? 'aujourd\'hui' : j === 'Hier' ? 'hier' : 'le ' + j) + ' à ' + hm(t);
}
const Presse = vue('presse', {
appli: true,
theme: 'sombre',
articles: [],
lus: {},
ecran: 'liste',
id: null,
confirmer: 0,
entrer(opts) {
if (opts && opts.id != null && this.article(Number(opts.id))) this.ouvrir(Number(opts.id));
else this.versListe();
},
recevoir(d) {
d = d && typeof d === 'object' ? d : {};
this.articles = liste(d.articles).filter(a => a && typeof a === 'object' && isFinite(Number(a.id))).map(a => ({
id: Number(a.id), titre: String(a.titre == null ? '' : a.titre), texte: String(a.texte == null ? '' : a.texte),
auteur: String(a.auteur == null ? '' : a.auteur), date: Number(a.date) || 0, peutSupprimer: a.peutSupprimer === true,
likes: Math.max(0, Number(a.likes) || 0), dislikes: Math.max(0, Number(a.dislikes) || 0), monVote: pzVoteDe(a.monVote),
peutVoter: a.peutVoter === true
})).sort((a, b) => b.id - a.id).slice(0, 30);
const lus = {};
liste(d.lus).forEach(id => { lus[Number(id)] = true; });
this.lus = lus;
if (this.ecran === 'fiche' && !this.article(this.id)) { this.ecran = 'liste'; this.id = null; }
if (vueActive === 'presse') this.afficher();
Accueil.rendreIcones();
},
article(id) {
for (let i = 0; i < this.articles.length; i++) if (this.articles[i].id === id) return this.articles[i];
return null;
},
nonLus() { return this.articles.filter(a => !this.lus[a.id]).length; },
toutLu() {
const ids = this.articles.filter(a => !this.lus[a.id]).map(a => a.id);
if (!ids.length) return;
ids.forEach(id => { this.lus[id] = true; });
action('presse_tout_lu', { ids: ids });
const avant = E.notifs.length;
E.notifs = E.notifs.filter(n => n.app !== 'presse');
if (E.notifs.length !== avant) Verrou.rendre();
Accueil.rendreIcones();
this.afficher();
},
voter(sens) {
const a = this.article(this.id);
if (!a || !a.peutVoter) return;
const voulu = a.monVote === sens ? 0 : sens;
if (a.monVote === 1) a.likes = Math.max(0, a.likes - 1);
else if (a.monVote === -1) a.dislikes = Math.max(0, a.dislikes - 1);
if (voulu === 1) a.likes++;
else if (voulu === -1) a.dislikes++;
a.monVote = voulu;
action('presse_vote', { id: a.id, vote: voulu });
this.majVotes();
},
votes(d) {
liste(d && d.votes).forEach(v => {
const a = v && typeof v === 'object' ? this.article(Number(v.id)) : null;
if (!a) return;
a.likes = Math.max(0, Number(v.l) || 0);
a.dislikes = Math.max(0, Number(v.d) || 0);
a.monVote = pzVoteDe(v.m);
});
if (vueActive === 'presse') this.majVotes();
},
majVotes() {

if (Appui.retenir('presse_votes', () => this.majVotes())) return;
if (this.ecran === 'fiche') {
const a = this.article(this.id), b = $('.pz-votes', this.el);
if (a && b) { b.outerHTML = this.htmlVotes(a); return; }
}
this.afficher();
},
ouvrir(id) {
if (!this.article(id)) return;
this.ecran = 'fiche';
this.id = id;
this.confirmer = 0;
if (!this.lus[id]) {
this.lus[id] = true;
action('presse_lu', { id: id });
Accueil.rendreIcones();
}
this.afficher();
},
versListe() {
this.ecran = 'liste';
this.id = null;
this.afficher();
},
afficher() {
if (this.ecran === 'fiche') {
const a = this.article(this.id);
if (a) { this.el.innerHTML = this.htmlFiche(a); return; }
this.ecran = 'liste';
this.id = null;
}
const f = $('.pz-defile', this.el);
const haut = f ? f.scrollTop : 0;
this.el.innerHTML = this.htmlListe();
const g = $('.pz-defile', this.el);
if (g && haut) g.scrollTop = haut;
},
htmlListe() {
const total = this.articles.length;
const nl = this.nonLus();
let html = '<div class="pz-haut"><span class="pz-titre">La Presse</span>' +
(nl ? '<button class="pz-toutlu appui" data-a="pz-tout-lu"><svg width="14" height="14" viewBox="0 0 14 14" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M2.5 7.5 5.5 10.5 11.5 3.5"/></svg>Tout lu</button>'
: total ? '<span class="pz-nb">' + total + ' article' + (total > 1 ? 's' : '') + '</span>' : '') + '</div>';
if (!total) return html + '<div class="pz-vide"><b>Pas encore d\'article</b>Les articles des journalistes arrivent ici. Ton téléphone sonne à chaque nouvel article.</div>';
return html + '<div class="pz-defile defile">' + this.articles.map(a => this.htmlLigne(a)).join('') + '</div>';
},
htmlLigne(a) {
const nl = !this.lus[a.id];
const meta = [a.auteur, pzQuand(a.date)].filter(x => x).join(' · ');
return '<button class="pz-article appui' + (nl ? ' non-lu' : '') + '" data-a="pz-ouvrir" data-v="' + a.id + '">' +
'<span class="pz-a-haut">' + (nl ? '<span class="pz-point" aria-label="Pas encore lu"></span>' : '') + '<span class="pz-a-meta">' + h(meta) + '</span>' +
(a.likes || a.dislikes ? '<span class="pz-a-votes">' + pzPouce(true, 14) + '<span class="pz-n">' + a.likes + '</span>' + pzPouce(false, 14) + '<span class="pz-n">' + a.dislikes + '</span></span>' : '') + '</span>' +
'<span class="pz-a-titre">' + h(a.titre || 'Sans titre') + '</span>' +
'<span class="pz-a-debut">' + h(pzExtrait(a.texte)) + '</span></button>';
},
htmlFiche(a) {
const meta = (a.auteur ? 'Par ' + a.auteur + (a.date ? ' · ' : '') : '') + pzQuandLong(a.date);
return '<button class="pz-retour" data-a="pz-liste"><svg width="12" height="20" viewBox="0 0 12 20" fill="none" stroke="#7FE8DC" stroke-width="3" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M10 2 2 10l8 8"/></svg>La Presse</button>' +
'<div class="pz-fiche defile">' +
'<div class="pz-f-titre">' + h(a.titre || 'Sans titre') + '</div>' +
(meta ? '<div class="pz-f-meta">' + h(meta) + '</div>' : '') +
'<div class="pz-f-trait"></div>' +
'<div class="pz-f-texte">' + h(a.texte) + '</div>' +
this.htmlVotes(a) +
(a.peutSupprimer ? '<div class="pz-f-cale"></div><button class="pz-suppr' + (this.confirmer ? ' confirmer' : '') + '" data-a="pz-supprimer">' +
(this.confirmer ? 'Toucher encore pour supprimer' : 'Supprimer l\'article') + '</button>' : '') +
'</div>';
},
htmlVotes(a) {

const fige = a.peutVoter ? '' : ' disabled';
return '<div class="pz-votes">' +
'<button class="pz-vote pour appui' + (a.monVote === 1 ? ' actif' : '') + '" data-a="pz-pour" aria-label="J\'aime"' + fige + '>' + pzPouce(true, 20) + '<span>' + a.likes + '</span></button>' +
'<button class="pz-vote contre appui' + (a.monVote === -1 ? ' actif' : '') + '" data-a="pz-contre" aria-label="J\'aime pas"' + fige + '>' + pzPouce(false, 20) + '<span>' + a.dislikes + '</span></button>' +
(a.peutVoter ? '' : '<span class="pz-votes-note">Ton article</span>') + '</div>';
},
supprimer() {
const a = this.article(this.id);
if (!a || !a.peutSupprimer) return;

if (!this.confirmer || Date.now() - this.confirmer > 4000) {
this.confirmer = Date.now();
this.afficher();
setTimeout(() => {
if (this.confirmer && Date.now() - this.confirmer >= 4000) {
this.confirmer = 0;
if (vueActive === 'presse') this.afficher();
}
}, 4100);
return;
}
this.confirmer = 0;
action('presse_supprimer', { id: a.id });
const b = $('.pz-suppr', this.el);
if (b) { b.disabled = true; b.textContent = 'Suppression…'; }
}
});
RECEPTION.presse = d => Presse.recevoir(d);
ACTIONS['pz-ouvrir'] = el => Presse.ouvrir(Number(el.dataset.v));
ACTIONS['pz-liste'] = () => Presse.versListe();
ACTIONS['pz-supprimer'] = () => Presse.supprimer();
RECEPTION.presse_votes = d => Presse.votes(d);
ACTIONS['pz-tout-lu'] = () => Presse.toutLu();
ACTIONS['pz-pour'] = () => Presse.voter(1);
ACTIONS['pz-contre'] = () => Presse.voter(-1);






document.head.insertAdjacentHTML('beforeend', '<style>' +
'.appel{position:absolute;top:0;left:0;width:390px;height:844px;z-index:6;display:none;border-radius:47px;overflow:hidden;background:var(--nuit);color:#fff}' +
'.appel.visible{display:block}' +
'.ap-fond{position:absolute;top:0;left:0;width:390px;height:520px}' +
'.ap-fond::after{content:"";position:absolute;left:0;right:0;bottom:0;height:300px;background:linear-gradient(rgba(7,17,22,0),var(--nuit))}' +
'.ap-id{position:absolute;top:128px;left:20px;right:20px;display:flex;flex-direction:column;align-items:center}' +
'.ap-id .avatar{font-family:"Titan One",sans-serif;font-weight:400;letter-spacing:1px;box-shadow:0 14px 34px rgba(0,10,14,.38),0 0 0 4px rgba(255,255,255,.85),inset 0 -4px 10px rgba(0,0,0,.12)}' +
'.ap-etat{margin-top:16px;font-size:17px;font-weight:600;color:rgba(255,255,255,.88);font-feature-settings:"tnum";text-align:center}' +
'.ap-aide{position:absolute;left:44px;right:44px;bottom:236px;text-align:center;font-size:13.5px;line-height:1.45;color:var(--texte-2)}' +
'.ap-boutons{position:absolute;left:0;right:0;bottom:92px;display:flex;justify-content:center;gap:96px}' +
'.ap-bouton{display:flex;flex-direction:column;align-items:center;gap:9px;background:none;border:0;padding:0;color:#fff;font-size:13.5px;font-weight:600}' +
'.ap-rond{width:74px;height:74px;border-radius:37px;display:flex;align-items:center;justify-content:center;box-shadow:inset 0 1px 0 rgba(255,255,255,.35),0 8px 22px rgba(0,0,0,.35)}' +
'.ap-rond.rouge{background:linear-gradient(180deg,#FF6A5C,#E5483C)}.ap-rond.rouge svg{transform:rotate(135deg)}' +
'.ap-rond.vert{background:linear-gradient(180deg,#6FE08F,#2FB65A)}' +
'.ile{cursor:pointer}.ile-d.vert{color:#6FE08F}' +
'.tl-segment{margin-top:14px;display:grid;grid-template-columns:repeat(2,minmax(0,1fr));padding:3px;border-radius:13px;background:rgba(120,170,172,.13)}' +
'.tl-segment button{height:34px;border:0;background:transparent;color:var(--texte-2);font-size:14px;font-weight:600;border-radius:10px}' +
'.tl-segment button.actif{background:var(--cellule-2);color:var(--texte);box-shadow:inset 0 1px 0 rgba(255,255,255,.08)}' +
'.tl-liste{margin-top:10px}.tl-ligne{height:64px}' +
'.tl-corps{flex:1;min-width:0;display:flex;flex-direction:column;gap:2px}' +
'.tl-nom{font-size:17px;font-weight:500;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}' +
'.tl-sous{display:flex;align-items:center;gap:5px;font-size:13px;color:var(--texte-2)}' +
'.tl-ligne.manque .tl-nom{color:#FF7A6B}' +
'.tl-numero{margin-top:22px;height:40px;text-align:center;font-size:31px;font-weight:500;letter-spacing:.5px;white-space:nowrap}' +
'.tl-qui{height:20px;text-align:center;font-size:14px;color:var(--texte-2);white-space:nowrap;overflow:hidden;text-overflow:ellipsis}' +
'.tl-pave{margin:14px auto 0;width:264px;display:grid;grid-template-columns:repeat(3,72px);gap:14px 24px}' +
'.tl-touche{width:72px;height:72px;border-radius:36px;border:0;padding:0;background:rgba(120,170,172,.15);color:var(--texte);font-family:"Fredoka",sans-serif;font-size:30px;font-weight:500;display:flex;align-items:center;justify-content:center;box-shadow:inset 0 1px 0 rgba(255,255,255,.06)}' +
'.tl-touche:active{background:rgba(120,170,172,.3)}.tl-touche.trou{visibility:hidden}' +
'.tl-touche.eff{background:none;box-shadow:none}.tl-touche.eff:active{background:rgba(120,170,172,.15)}' +
'.tl-appeler{display:flex;margin:16px auto 0;width:72px;height:72px;border-radius:36px;border:0;padding:0;align-items:center;justify-content:center;background:linear-gradient(180deg,#6FE08F,#2FB65A);box-shadow:inset 0 1px 0 rgba(255,255,255,.35),0 8px 22px rgba(0,0,0,.3)}' +
'.tl-appeler[disabled]{opacity:.4;box-shadow:none;cursor:default}' +
'.fiche-actions button{font-size:12px;white-space:nowrap}' +
'</style>');
E.silence = false;
E.appels = [];


const SonAppel = {
ctx: null,
minuteur: 0,
notes: [],
contexte() {
if (this.ctx) {
if (this.ctx.state === 'suspended') this.ctx.resume();
return this.ctx;
}
const AC = window.AudioContext || window.webkitAudioContext;
if (!AC) return null;
try { this.ctx = new AC(); } catch (e) { return null; }
return this.ctx;
},
note(c, f, t, duree, vol, forme) {
const o = c.createOscillator(), g = c.createGain();
o.type = forme || 'sine';
o.frequency.setValueAtTime(f, t);
g.gain.setValueAtTime(0.0001, t);
g.gain.exponentialRampToValueAtTime(vol, t + 0.02);
g.gain.setValueAtTime(vol, t + Math.max(0.03, duree - 0.04));
g.gain.exponentialRampToValueAtTime(0.0001, t + duree);
o.connect(g);
g.connect(c.destination);
o.start(t);
o.stop(t + duree + 0.03);
this.notes.push(o);
if (this.notes.length > 48) this.notes.splice(0, this.notes.length - 48);
},
arreter() {
clearInterval(this.minuteur);
this.minuteur = 0;
this.notes.forEach(o => { try { o.stop(); } catch (e) {   } });
this.notes = [];
},
boucle(periode, jouer) {
this.arreter();
if (!E.reglages.sons) return;
const une = () => {
const c = this.contexte();
if (c) { try { jouer(c, c.currentTime + 0.05); } catch (e) {   } }
};
une();
this.minuteur = setInterval(une, periode);
},

sonnerie() {
this.boucle(3000, (c, t) => {
[0, 0.85].forEach(k => {
for (let i = 0; i < 6; i++) this.note(c, i % 2 ? 1109 : 880, t + k + i * 0.09, 0.085, 0.14, 'triangle');
});
});
},

tonalite() {
this.boucle(5000, (c, t) => this.note(c, 440, t, 1.5, 0.06, 'sine'));
},
fin() {
this.arreter();
if (!E.reglages.sons) return;
const c = this.contexte();
if (!c) return;
try {
const t = c.currentTime + 0.05;
for (let i = 0; i < 3; i++) this.note(c, 440, t + i * 0.42, 0.24, 0.06, 'sine');
} catch (e) {   }
}
};
const AP_FINS = {
raccroche: ['Appel terminé', 'Appel terminé'],
annule: ['Appel annulé', 'Appel manqué'],
refuse: ['Appel refusé', 'Appel terminé'],
manque: ['Pas de réponse', 'Appel manqué'],
coupe: ['Appel coupé', 'Appel coupé'],
occupe: ['Occupé', 'Occupé'],
injoignable: ['Injoignable', 'Injoignable'],
soi: ['C\'est ton propre numéro', ''],
interdit: ['Impossible d\'appeler maintenant', ''],
reseau: ['Pas de réponse du réseau', '']
};
function apDuree(s) {
s = Math.max(0, Math.floor(s));
const m = Math.floor(s / 60);
return (m >= 60 ? Math.floor(m / 60) + ':' + pad(m % 60) : pad(m)) + ':' + pad(s % 60);
}

function apDureeTexte(s) {
s = Math.max(0, Math.floor(Number(s) || 0));
if (s < 60) return s + NBSP + 's';
return Math.floor(s / 60) + NBSP + 'min' + (s % 60 ? NBSP + pad(s % 60) : '');
}
function apManque(a) {
return !a.sortant && a.resultat !== 'abouti' && a.resultat !== 'refuse';
}
const Appel = {
d: null,            
reduit: false,      
debut: 0,           
minuteur: 0,
fermeture: 0,
attente: 0,
vus: Number(Memoire.lire('appels_vus')) || 0,
actif() { return !!this.d && this.d.etat !== 'fini'; },
visible() { return !!this.d && !this.reduit; },

manques() {
let n = 0;
E.appels.forEach(a => { if (apManque(a) && a.t > this.vus) n++; });
return n;
},
lancer(numero) {
if (this.actif()) { this.montrer(); return; }
const n = normaliserNumero(numero);
if (!n) return;
clearTimeout(this.fermeture);
this.d = { etat: 'envoi', sens: 'sortant', numero: n };
this.reduit = false;
action('appel_lancer', { a: n });
son('envoi');

clearTimeout(this.attente);
this.attente = setTimeout(() => {
if (this.d && this.d.etat === 'envoi') this.recevoir({ etat: 'fini', sens: 'sortant', numero: n, raison: 'reseau' });
}, 6000);
this.rendre();
},
recevoir(d) {
const etat = d && d.etat;
if (etat === 'aucun') {

if (this.d && (this.d.etat === 'sonne' || this.d.etat === 'cours')) this.fermer();
return;
}
if (etat !== 'sonne' && etat !== 'cours' && etat !== 'fini') return;
clearTimeout(this.attente);
clearTimeout(this.fermeture);
const avant = this.d;
const numero = chiffres(d.numero) || (avant ? avant.numero : '');
if (etat === 'fini') {
clearInterval(this.minuteur);
this.minuteur = 0;

if (!avant || avant.etat === 'fini' || this.reduit) { this.fermer(); return; }
SonAppel.fin();
this.d = { etat: 'fini', sens: d.sens === 'entrant' ? 'entrant' : 'sortant', numero: numero, raison: String(d.raison || ''), reste: Number(d.reste) || 0 };
this.rendre();
this.fermeture = setTimeout(() => this.fermer(), 2200);
return;
}
const neuf = !avant || avant.id !== d.id;
if (neuf) this.reduit = false;
this.d = { etat: etat, sens: d.sens === 'entrant' ? 'entrant' : 'sortant', numero: numero, id: d.id };
clearInterval(this.minuteur);
this.minuteur = 0;
if (etat === 'cours') {
SonAppel.arreter();
this.debut = Date.now() - (Number(d.depuis) || 0) * 1000;
this.minuteur = setInterval(() => this.tic(), 1000);
} else if (neuf || avant.etat !== 'sonne') {
if (this.d.sens === 'sortant') SonAppel.tonalite();
else if (!E.silence) SonAppel.sonnerie();
}
this.rendre();
},
tic() {
const t = this.texteEtat();
$$('.compte-appel').forEach(el => { if (el.textContent !== t) el.textContent = t; });
},
texteEtat() {
const d = this.d;
if (!d) return '';
if (d.etat === 'cours') return apDuree((Date.now() - this.debut) / 1000);
if (d.etat === 'fini') {
if (d.raison === 'patiente') return 'Patiente ' + Math.max(1, d.reste) + NBSP + 's avant de rappeler';
const f = AP_FINS[d.raison] || AP_FINS.raccroche;
return f[d.sens === 'entrant' ? 1 : 0] || f[0];
}
return d.sens === 'entrant' ? 'Appel entrant' : 'Appel…';
},
bouton(a, couleur, texte) {
return '<button class="ap-bouton appui" data-a="' + a + '"><span class="ap-rond ' + couleur + '">' + ICO.combine(30, '#fff') + '</span>' + texte + '</button>';
},
rendre() {
const el = $('#appel');
const d = this.d;
el.classList.toggle('visible', !!d && !this.reduit);
if (d && !this.reduit) {

const a = document.activeElement;
if (estChamp(a)) a.blur();
rendreClavier();

const g = contactDe(d.numero) ? couleursDe(d.numero) : ['#6E8388', '#3D5055'];
let boutons = '', aide = '';
if (d.etat === 'sonne' && d.sens === 'entrant') boutons = this.bouton('ap-refuser', 'rouge', 'Refuser') + this.bouton('ap-repondre', 'vert', 'Répondre');
else if (d.etat !== 'fini') boutons = this.bouton('ap-raccrocher', 'rouge', 'Raccrocher');
if (d.etat === 'cours') aide = 'Maintiens ta touche micro pour parler.<br>Tu peux baisser le téléphone, l\'appel continue.';
el.innerHTML = '<div class="ap-fond" style="background:linear-gradient(172deg,' + g[0] + ' 0%,' + g[1] + ' 58%,#0B1D23 100%)"></div>' +
'<div class="ap-id">' + avatar(d.numero, 104) + '<div class="fiche-nom">' + h(nomDe(d.numero)) + '</div>' +
(contactDe(d.numero) ? '<div class="fiche-num mono">' + numeroAffiche(d.numero) + '</div>' : '') +
'<div class="ap-etat compte-appel">' + h(this.texteEtat()) + '</div></div>' +
(aide ? '<div class="ap-aide">' + aide + '</div>' : '') +
'<div class="ap-boutons">' + boutons + '</div>';
}
Ile.maj();
},
montrer() {
if (!this.d) return;
this.reduit = false;
this.rendre();
},
reduire() {
if (!this.actif()) { this.fermer(); return; }
this.reduit = true;
this.rendre();
},
fermer() {
clearTimeout(this.fermeture);
clearTimeout(this.attente);
clearInterval(this.minuteur);
this.minuteur = 0;
SonAppel.arreter();
this.d = null;
this.reduit = false;
this.rendre();
},
repondre(ok) {
if (!this.d || this.d.etat !== 'sonne' || this.d.sens !== 'entrant') return;
SonAppel.arreter();
action('appel_repondre', { accepte: ok });
},
raccrocher() {
if (!this.actif()) return;
SonAppel.arreter();
action('appel_raccrocher', {});
if (this.d.etat === 'envoi') this.fermer();
}
};

Ile.appel = () => {
if (!Appel.actif() || !Appel.reduit) return null;
return { icone: '<span class="ile-rond" style="background:#2FB65A">' + ICO.combine(13, '#fff') + '</span>', texte: Appel.texteEtat() };
};
$('#ile').addEventListener('click', () => { if (Appel.actif()) Appel.montrer(); });

const apAccueil = ACTIONS.accueil;
ACTIONS.accueil = (el, e) => {
if (Appel.visible()) Appel.reduire();
else apAccueil(el, e);
};
ACTIONS['ap-repondre'] = () => Appel.repondre(true);
ACTIONS['ap-refuser'] = () => Appel.repondre(false);
ACTIONS['ap-raccrocher'] = () => Appel.raccrocher();
ACTIONS['fil-appeler'] = () => { if (Messages.numero) Appel.lancer(Messages.numero); };
ACTIONS['fiche-appeler'] = () => { if (Contacts.numero) Appel.lancer(Contacts.numero); };
ACTIONS['rg-silence'] = () => {
E.silence = !E.silence;
action('appel_silence', { actif: E.silence });
son('clic');
if (E.silence && Appel.d && Appel.d.etat === 'sonne' && Appel.d.sens === 'entrant') SonAppel.arreter();
Reglages.rendre();
};
const AP_FLECHES = {
sortant: '<svg width="12" height="12" viewBox="0 0 12 12" aria-hidden="true"><path d="M3 9 9 3M4.2 3H9v4.8" stroke="currentColor" stroke-width="1.6" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg>',
entrant: '<svg width="12" height="12" viewBox="0 0 12 12" aria-hidden="true"><path d="M9 3 3 9M3 4.2V9h4.8" stroke="currentColor" stroke-width="1.6" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg>'
};
function apResultat(a) {
if (a.resultat === 'abouti') return (a.sortant ? 'Sortant' : 'Entrant') + ' · ' + apDureeTexte(a.duree);
if (!a.sortant) return a.resultat === 'refuse' ? 'Refusé' : 'Manqué';
return ({ refuse: 'Refusé', manque: 'Sans réponse', annule: 'Annulé', occupe: 'Occupé', injoignable: 'Injoignable' })[a.resultat] || 'Sortant';
}
const Telephone = vue('telephone', {
appli: true,
theme: 'sombre',
onglet: 'recents',
saisie: '',
entrer(opts) {
if (opts && opts.onglet) this.onglet = opts.onglet;
action('appel_journal', {});
this.rendre();
},
rendre() {
if (Appui.retenir('telephone', () => this.rendre())) return;
const defile = $('.tl-defile', this.el);
const haut = defile ? defile.scrollTop : 0;
const rec = this.onglet !== 'clavier';
this.el.innerHTML = '<div class="page active"><div class="defile page-defile tl-defile">' +
'<h1 class="grand-titre">Téléphone</h1>' +
'<div class="tl-segment"><button class="' + (rec ? 'actif' : '') + '" data-a="tl-onglet" data-v="recents">Récents</button>' +
'<button class="' + (rec ? '' : 'actif') + '" data-a="tl-onglet" data-v="clavier">Clavier</button></div>' +
(rec ? this.htmlRecents() : this.htmlClavier()) + '</div></div>';
const d2 = $('.tl-defile', this.el);
if (d2 && rec) d2.scrollTop = haut;
if (!rec) this.majClavier();
if (rec && vueActive === 'telephone') this.marquerVus();
},
htmlRecents() {
if (!E.appels.length) {
return '<div class="vide">' + ICO.combine(54, '#3A5359') + '<b>Aucun appel</b>Compose un numéro au clavier, ou appelle depuis la fiche d\'un contact.</div>';
}
return '<div class="tl-liste">' + E.appels.slice(0, 40).map(a => {
return '<button class="contact tl-ligne' + (apManque(a) ? ' manque' : '') + '" data-a="tl-rappeler" data-v="' + h(a.numero) + '">' + avatar(a.numero, 38) +
'<span class="tl-corps"><span class="tl-nom">' + h(nomDe(a.numero)) + '</span>' +
'<span class="tl-sous">' + (a.sortant ? AP_FLECHES.sortant : AP_FLECHES.entrant) + h(apResultat(a)) + '</span></span>' +
'<span class="ct-num">' + h(heureListe(a.t)) + '</span></button>';
}).join('') + '</div>';
},
htmlClavier() {
const touches = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '', '0', 'eff'];
return '<div id="tl-numero" class="tl-numero mono"></div><div id="tl-qui" class="tl-qui"></div>' +
'<div class="tl-pave">' + touches.map(t => {
if (t === '') return '<span class="tl-touche trou"></span>';
if (t === 'eff') return '<button class="tl-touche eff" data-a="tl-effacer" aria-label="Effacer">' +
'<svg width="30" height="24" viewBox="0 0 30 24" aria-hidden="true"><path d="M10 3h15a3 3 0 0 1 3 3v12a3 3 0 0 1-3 3H10l-8-9z" fill="none" stroke="#EEF5F4" stroke-width="1.8" stroke-linejoin="round"/><path d="m14 8.5 7 7m0-7-7 7" stroke="#EEF5F4" stroke-width="1.8" stroke-linecap="round"/></svg></button>';
return '<button class="tl-touche" data-a="tl-touche" data-v="' + t + '">' + t + '</button>';
}).join('') + '</div>' +
'<button id="tl-appeler" class="tl-appeler appui" data-a="tl-appeler" aria-label="Appeler">' + ICO.combine(30, '#fff') + '</button>';
},

majClavier() {
const n = $('#tl-numero');
if (!n) return;
const s = this.saisie;
n.textContent = s.replace(/(\d\d)(?=\d)/g, '$1' + NBSP);
const complet = normaliserNumero(s);
const c = complet ? contactDe(complet) : null;
$('#tl-qui').textContent = c ? c.nom : (s.length === 10 && !complet ? 'Un numéro commence par 06 ou 07.' : '');
$('#tl-appeler').disabled = !complet || complet === chiffres(E.moi.numero);
},
marquerVus() {
let max = Appel.vus;
E.appels.forEach(a => { if (a.t > max) max = a.t; });
if (max === Appel.vus) return;
Appel.vus = max;
Memoire.ecrire('appels_vus', max);
Accueil.rendreIcones();
}
});
ACTIONS['tl-onglet'] = el => {
Telephone.onglet = el.dataset.v === 'clavier' ? 'clavier' : 'recents';
Telephone.rendre();
};
ACTIONS['tl-touche'] = el => {
if (Telephone.saisie.length >= 10) return;
Telephone.saisie += String(el.dataset.v).replace(/\D/g, '').slice(0, 1);
son('clic');
Telephone.majClavier();
};
ACTIONS['tl-effacer'] = () => {
Telephone.saisie = Telephone.saisie.slice(0, -1);
Telephone.majClavier();
};
ACTIONS['tl-appeler'] = () => {
const n = normaliserNumero(Telephone.saisie);
if (n) Appel.lancer(n);
};
ACTIONS['tl-rappeler'] = el => Appel.lancer(el.dataset.v);
RECEPTION.appel = d => Appel.recevoir(d);
RECEPTION.appels = d => {
E.appels = liste(d && d.appels).filter(a => a && normaliserNumero(a.numero)).map(a => ({
numero: chiffres(a.numero), sortant: a.sortant === true, t: Number(a.t) || 0, duree: Number(a.duree) || 0, resultat: String(a.resultat || '')
}));
if (vueActive === 'telephone') Telephone.rendre();
Accueil.rendreIcones();
};
RECEPTION.appel_silence = d => {
E.silence = d === true;
if (vueActive === 'reglages') Reglages.rendre();
};

const apContacts = RECEPTION.contacts;
RECEPTION.contacts = d => {
apContacts(d);
if (Appel.visible()) Appel.rendre();
if (vueActive === 'telephone') Telephone.rendre();
};
</script>
</body>
</html>]=]

