-- oink.industries
-- lua source: addons/kvn_balance/lua/kvn_balance/cl_web_4.lua

KvnBalance = KvnBalance or {}
KvnBalance.Web = KvnBalance.Web or {}
KvnBalance.Web[4] = [==[

.banniere{gap:14px;padding:11px 22px 11px 14px;border-radius:17px;border-width:2px}
.banniere h2{font-size:25px}
.banniere .sous{margin-top:5px;font-size:15px}
.banniere .ico{width:44px;height:44px;border-radius:12px}
.banniere .ico svg{width:26px;height:26px}

</style>
</head>
<body>
<div id="scene">
  
  <div id="calques">
    <div id="vignette" class="vignette-alerte cache"></div>
    <div id="suivi" class="suivi cache"></div>
    <div id="toast" class="toast-etape cache"></div>
    <div id="sms" class="sms ardoise cache"></div>
    <div id="alerte" class="alerte cache"></div>
    <div id="fin" class="fin ardoise cache"></div>
    <div id="pieces" class="pieces"></div>
  </div>
  
  <div id="conv" class="cache">
    <div id="voile" class="voile voile-bas"></div>
    <div class="bande bande-haut"></div>
    <div class="bande bande-bas"></div>
    <div id="lieu" class="lieu"><span class="point"></span><span id="lieuTexte"></span></div>
    <div id="quitter" class="quitter"><span class="touche">Échap</span><span id="quitterTexte">Laisser tomber</span></div>
    <div id="pastilleHaut" class="pastille-haut cache"></div>
    <div id="centre"></div>
    <div id="dialogue" class="dialogue">
      <img id="avatar" class="avatar" alt="">
      <div class="colonne">
        <div class="nom"><span id="nomTexte">La Balance</span><span id="voix" class="voix"><i></i><i></i><i></i><i></i><i></i></span><span id="sousNom" class="sous-nom"></span></div>
        <div id="replique" class="replique"></div>
        <div id="choix" class="choix"></div>
        <div id="indice" class="indice"></div>
      </div>
    </div>
  </div>
</div>
<script>










(function () {
  'use strict';
  var K = window.KavenBalance = {};
  
  
  
  
  var RACINE_IMAGES = 'asset://garrysmod/materials/kvn_balance/';
  var IMAGES = {"armurerie":"armurerie.jpg","avatar":"avatar.jpg","banque":"banque.jpg","bijouterie":"bijouterie.jpg","brinks":"brinks.jpg","carte":"carte.jpg","casse":"casse.jpg","coffres":"coffres.jpg","gendarme":"gendarme.jpg","hacker":"hacker.jpg","imprimantes":"imprimantes.jpg","mairie":"mairie.jpg","racket":"racket.jpg","recherche":"recherche.jpg","skin_bloodz":"skin_bloodz.png","skin_citizen":"skin_citizen.png","skin_cripz":"skin_cripz.png","skin_hacker":"skin_hacker.png","skin_mafieux":"skin_mafieux.png","skin_police":"skin_police.png","skin_yakuza":"skin_yakuza.png","voiture_volee":"voiture_volee.jpg"};
  
  var VIDE = 'data:image/gif;base64,R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7';
  var manquantes = {};

  
  function $(id) { return document.getElementById(id); }
  function el(tag, cls, texte) {
    var e = document.createElement(tag);
    if (cls) e.className = cls;
    if (texte !== undefined && texte !== null) e.textContent = String(texte);
    return e;
  }
  function vider(e) { while (e.firstChild) e.removeChild(e.firstChild); }
  function svg(code) { var w = el('span'); w.innerHTML = code; return w.firstChild; }
  function texte(v, defaut) { return (v === undefined || v === null) ? (defaut || '') : String(v); }
  function nombre(v) { v = Number(v); return isFinite(v) ? v : 0; }
  function lua(action, valeur) {
    var d = { a: action };
    if (valeur !== undefined && valeur !== null) d.v = valeur;
    if (window.kaven && typeof window.kaven.action === 'function') window.kaven.action(JSON.stringify(d));
  }
  function son(nom) { lua('son', nom); }
  
  function argent(n) {
    n = Math.floor(Math.abs(nombre(n)));
    return String(n).replace(/\B(?=(\d{3})+(?!\d))/g, ' ') + ' $';
  }
  function plus(n) { return '+ ' + argent(n); }
  
  function jouer(e, classe, ms) {
    if (!e) return;
    e.classList.remove(classe);
    void e.offsetWidth;
    e.classList.add(classe);
    setTimeout(function () { e.classList.remove(classe); }, ms || 700);
  }
  
  var minuteurs = {};
  function minuteur(nom, fn, ms) { annuler(nom); minuteurs[nom] = setTimeout(function () { delete minuteurs[nom]; fn(); }, ms); }
  function annuler(nom) { if (minuteurs[nom]) { clearTimeout(minuteurs[nom]); delete minuteurs[nom]; } }
  function annulerPrefixe(p) { for (var k in minuteurs) if (k.indexOf(p) === 0) annuler(k); }
  
  function image(nom) {
    if (!nom || !IMAGES[nom]) return '';
    var url = RACINE_IMAGES + IMAGES[nom];
    return manquantes[url] ? '' : url;
  }
  function imageSkin(skin) { return image('skin_' + texte(skin)) || image('skin_citizen'); }
  
  function poserImage(im, url) {
    if (url) { im.classList.remove('sans-image'); im.src = url; } else { im.classList.add('sans-image'); im.src = VIDE; }
    return im;
  }
  
  
  document.addEventListener('error', function (ev) {
    var im = ev.target;
    if (!im || im.tagName !== 'IMG' || im.src === VIDE) return;
    if (im.src.indexOf(RACINE_IMAGES) === 0) manquantes[im.src] = true;
    poserImage(im, '');
  }, true);
  
  
  function precharger() {
    for (var nom in IMAGES) {
      (function (url) {
        var im = new Image();
        im.onerror = function () { manquantes[url] = true; };
        im.src = url;
      })(RACINE_IMAGES + IMAGES[nom]);
    }
  }
  
  function posDans(e, ancetre) {
    var x = 0, y = 0;
    while (e && e !== ancetre) { x += e.offsetLeft; y += e.offsetTop; e = e.offsetParent; }
    return { x: x, y: y };
  }

  var SVG_COCHE = '<svg width="12" height="12" viewBox="0 0 24 24"><path d="M5 12.5l4.2 4.2L19 7.5" stroke="#F4F7F3" stroke-width="3.6" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg>';
  var SVG_COCHE_ENCRE = '<svg width="16" height="16" viewBox="0 0 24 24"><path d="M5 12.5l4.2 4.2L19 7.5" stroke="#07111B" stroke-width="4" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg>';
  var SVG_COCHE_LAGON = '<svg width="24" height="24" viewBox="0 0 24 24"><path d="M5 12.5l4.2 4.2L19 7.5" stroke="#7FE8DC" stroke-width="3.6" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg>';
  var SVG_POINT_EXCL = '<svg width="12" height="12" viewBox="0 0 24 24"><path d="M12 5v9M12 17.5v1.5" stroke="#F4F7F3" stroke-width="3.6" stroke-linecap="round"/></svg>';
  var SVG_TROMBONE = '<svg class="trombone" viewBox="0 0 28 84"><path d="M8 20v44a6 6 0 0 0 12 0V14a9 9 0 0 0-18 0v50a13 13 0 0 0 26 0V22" fill="none" stroke="#5A4A36" stroke-width="3.5" stroke-linecap="round"/></svg>';
  var SVG_CAGOULE = '<svg width="18" height="18" viewBox="0 0 24 24"><path d="M12 2C7.6 2 4.5 5.2 4.5 9.6V15c0 4 3.4 7 7.5 7s7.5-3 7.5-7V9.6C19.5 5.2 16.4 2 12 2z" fill="#07111B"/><rect x="7" y="9" width="10" height="4" rx="2" fill="#5B9BE8"/></svg>';
  var SVG_CAGOULE_BLEUE = '<svg width="34" height="34" viewBox="0 0 24 24"><path d="M12 2C7.6 2 4.5 5.2 4.5 9.6V15c0 4 3.4 7 7.5 7s7.5-3 7.5-7V9.6C19.5 5.2 16.4 2 12 2z" fill="#5B9BE8"/><rect x="7" y="9" width="10" height="4" rx="2" fill="#07111B"/></svg>';
  var SVG_SIRENE = '<svg width="36" height="36" viewBox="0 0 24 24"><path d="M6 17v-5a6 6 0 0 1 12 0v5" fill="#F4F7F3"/><rect x="4" y="17" width="16" height="3.5" rx="1.5" fill="#F4F7F3"/><path d="M12 3v2M4.5 6l1.5 1.5M19.5 6 18 7.5" stroke="#FFD166" stroke-width="2" stroke-linecap="round"/></svg>';

  
  var MOTS = {
    tu: {
      laisserTomber: 'Laisser tomber', indiceMission: 'Échap pour laisser tomber. Il t’en voudra pas.',
      indiceAutre: 'R encore : il en a d’autres. Échap pour laisser tomber.',
      indiceGang: 'Échap : tu restes citoyen, il garde le dossier pour plus tard.', indiceRefus: 'Échap pour partir.',
      indiceEnCours: 'Échap : tu retournes à ton coup.', indiceSalut: '', indiceContrat: 'Le GPS te guide. Il t’écrit les détails.',
      cible: 'Cible', lieu: 'Lieu', ilFaut: 'Il te faut', equipe: 'L’équipe', ilManque: 'Il te manque',
      poteE: 'Un pote appuie sur E à côté de toi.', potesE: 'Tes potes appuient sur E à côté de toi.', complet: 'Équipe au complet.',
      taPart: 'Ta part', payer: 'Payer', pasAssez: 'Pas assez', pasAssezPhrase: 'Pas assez sur toi pour l’instant.', laisserCoup: 'Laisser tomber le coup', dejaSurUnCoup: 'T’es déjà sur un coup',
      etapeEnCours: 'Étape en cours', finisLe: 'Finis-le, ou laisse-le tomber ici.', uneAutre: 'Une autre, tout de suite', uneAutreCourt: 'Une autre',
      plusTard: 'Plus tard', coupReussi: 'Coup réussi', pasCeCoup: 'Pas ce coup-ci', rate: 'Raté.', dejaSurToi: 'Ta part, déjà sur toi.',
      matos: 'Ton matos', aToi: 'à toi', tonArgent: 'Ton argent', intact: 'intact', enVeutPas: 't’en veut pas', flics: 'Flics',
      jyVais: 'J’y vais', pasMoi: 'Pas moi', fait: 'fait', choisisCamp: 'Choisis ton camp',
      sousCamp: 'Un citoyen fait pas ça. Un geste, et c’est fait : pas de retour au spawn, pas d’attente.',
      jePrends: 'Je prends', ouSouris: 'ou la souris', nouveauMetier: 'Nouveau métier', tes: 'T’es ', regarde: 'Il te regarde de haut en bas',
      gains: ['Le costume est sur toi', 'Tu restes où tu es', 'Le dossier revient tout seul'], leCoup: 'Le coup',
      gps: 'GPS allumé', cibleMarquee: 'la cible est marquée', taCarte: 'Ta carte · l’objectif est marqué', guide: 'Il te guide jusqu’à la cible',
      depuisDepart: 'depuis le départ', avec: 'avec', etape: 'Étape', sur: 'sur', laPrime: 'La prime', temps: 'Temps',
      aLaSienne: ' a la sienne.', ontLaLeur: ' ont la leur.'
    },
    vous: {
      laisserTomber: 'Vous ne l’avez jamais vu', indiceMission: 'Échap : vous ne l’avez jamais vu.',
      indiceAutre: 'R encore : il a d’autres tuyaux. Échap : vous ne l’avez jamais vu.',
      indiceGang: 'Échap pour partir.', indiceRefus: 'Échap pour partir.',
      indiceEnCours: 'Échap : vous retournez à votre affaire.', indiceSalut: '', indiceContrat: 'Le GPS vous guide. Il vous écrit les détails.',
      cible: 'Qui', lieu: 'Où', ilFaut: 'Il vous faut', equipe: 'L’équipe', ilManque: 'Il vous manque',
      poteE: 'Un collègue appuie sur E à côté de vous.', potesE: 'Vos collègues appuient sur E à côté de vous.', complet: 'Équipe au complet.',
      taPart: 'Votre prime', payer: 'Payer', pasAssez: 'Pas assez', pasAssezPhrase: 'Pas assez sur vous pour l’instant.', laisserCoup: 'Laisser tomber l’affaire', dejaSurUnCoup: 'Vous êtes déjà sur une affaire',
      etapeEnCours: 'Étape en cours', finisLe: 'Finissez-la, ou laissez-la tomber ici.', uneAutre: 'Une autre, tout de suite', uneAutreCourt: 'Une autre',
      plusTard: 'Plus tard', coupReussi: 'Belle prise', pasCeCoup: 'Pas cette fois', rate: 'Filés.', dejaSurToi: 'Votre prime, déjà versée.',
      matos: 'Votre matériel', aToi: 'à vous', tonArgent: 'Votre argent', intact: 'intact', enVeutPas: 'vous rappellera', flics: 'Suspects',
      jyVais: 'J’y vais', pasMoi: 'Pas moi', fait: 'fait', choisisCamp: 'Choisissez votre camp',
      sousCamp: 'Un geste, et c’est fait : pas de retour au spawn, pas d’attente.',
      jePrends: 'Je prends', ouSouris: 'ou la souris', nouveauMetier: 'Nouveau métier', tes: 'Vous êtes ', regarde: 'Il vous regarde de haut en bas',
      gains: ['La tenue est sur vous', 'Vous restez où vous êtes', 'Le dossier revient tout seul'], leCoup: 'L’affaire',
      gps: 'GPS allumé', cibleMarquee: 'la cible est marquée', taCarte: 'Votre carte · l’objectif est marqué', guide: 'Il vous guide jusqu’à la cible',
      depuisDepart: 'depuis le départ', avec: 'avec', etape: 'Étape', sur: 'sur', laPrime: 'La prime', temps: 'Temps',
      aLaSienne: ' a la sienne.', ontLaLeur: ' ont la leur.'
    }
  };
  function mots(police) { return police ? MOTS.vous : MOTS.tu; }
  var TAILLES = ['Seul', 'À deux', 'À trois'];
  function classeAccent(taille, police) {
    if (police) return 'acc-tuyau';
    return ['acc-seul', 'acc-duo', 'acc-trio'][Math.min(3, Math.max(1, nombre(taille) || 1)) - 1];
  }
  function pers(taille) {
    var p = el('span', 'pers'), n = Math.min(3, Math.max(1, nombre(taille) || 1));
    for (var i = 0; i < n; i++) p.appendChild(el('i'));
    return p;
  }
  function coche(code) { var c = el('span', 'coche'); c.appendChild(svg(code)); return c; }
  function touche(t, petite) { return el('span', 'touche' + (petite ? ' petite' : ''), t); }
  function bouton(classe, t, libelle, action, valeur) {
    var b = el('button', 'btn ' + classe);
    if (t) b.appendChild(touche(t));
    b.appendChild(document.createTextNode(libelle));
    if (action) b.addEventListener('click', function (ev) { ev.preventDefault(); son('choix_clic'); lua(action, valeur); });
    return b;
  }
  function puce(classe, libelle, valeur) {
    var p = el('span', 'puce' + (classe ? ' ' + classe : ''), libelle + ' ');
    p.appendChild(el('b', null, valeur));
    return p;
  }
  
  function pucePhrase(classe, phrase) {
    phrase = texte(phrase);
    var i = phrase.lastIndexOf(' · ');
    if (i < 0) return el('span', 'puce' + (classe ? ' ' + classe : ''), phrase);
    return puce(classe, phrase.slice(0, i) + ' ·', phrase.slice(i + 3));
  }

  
  function echelle() {
    var html = document.documentElement;
    html.style.zoom = 1;
    var iw = window.innerWidth, ih = window.innerHeight;
    var z = Math.max(0.2, Math.min(iw / 1920, ih / 1080));
    html.style.zoom = z;
    K.zoom = z;
    var sc = $('scene');
    sc.style.left = Math.round((iw / z - 1920) / 2) + 'px';
    sc.style.top = Math.round((ih / z - 1080) / 2) + 'px';
  }

  
  var etat = null;              
  var convOuverte = false;
  var sequence = null;          
  var fileAttente = [];
  var choixGang = null;         
  var ecriture = null;          
  var voixActive = null;        
  var anneau = null;            
  var dernierSuivi = null;
  var dossierCourant = null;

  
  
  
  function ecrire(cible, phrase, dureeMs, auBout) {
    phrase = texte(phrase);
    var motsP = phrase.split(' '), total = Math.max(1, phrase.length), i = 0, fini = false, mn = null;
    vider(cible);
    var dit = el('span', 'mot-dit'), aDire = el('span', 'mot-a-dire'), curseur = el('span', 'curseur');
    cible.appendChild(dit); cible.appendChild(document.createTextNode(' ')); cible.appendChild(aDire); cible.appendChild(curseur);
    function rendre() {
      dit.textContent = motsP.slice(0, i).join(' ');
      aDire.textContent = motsP.slice(i).join(' ');
      if (fini && curseur.parentNode) curseur.parentNode.removeChild(curseur);
    }
    function suivant() {
      if (i >= motsP.length) { fini = true; rendre(); if (auBout) auBout(); return; }
      i += 1; rendre();
      if (i < motsP.length) {
        var part = (motsP[i].length + 1) / total;            
        mn = setTimeout(suivant, Math.max(60, dureeMs * part));
      } else { mn = setTimeout(suivant, 200); }
    }
    rendre();
    mn = setTimeout(suivant, 120);
    return function passer() {
      if (fini) return;
      clearTimeout(mn); i = motsP.length; fini = true; rendre(); if (auBout) auBout();
    };
  }
  function repliqueStatique(cible, phrase) {
    vider(cible);
    cible.appendChild(el('span', 'mot-dit', texte(phrase)));
  }
  
  function voix(conteneur, dureeMs) {
    var barres = conteneur.querySelectorAll('i'), debut = Date.now(), jeton = { fin: debut + dureeMs, barres: barres };
    voixActive = jeton;
    function tic() {
      if (voixActive !== jeton) { reposer(); return; }
      var t = Date.now() - debut;
      for (var k = 0; k < barres.length; k++) barres[k].style.height = (6 + Math.abs(Math.sin(t / 90 + k * 1.3)) * 16) + 'px';
      if (t < dureeMs) requestAnimationFrame(tic); else { voixActive = null; reposer(); }
    }
    function reposer() { for (var j = 0; j < barres.length; j++) barres[j].style.height = ''; }
    requestAnimationFrame(tic);
  }
  function couperVoix() { voixActive = null; }

  
  function cacherChoix() {
    $('choix').classList.add('attend');
    if (dossierCourant) { var a = dossierCourant.querySelector('.actions'); if (a) a.classList.add('attend'); }
  }
  function revelerChoix() {
    annuler('reveler');
    var c = $('choix');
    if (c.classList.contains('attend')) { c.classList.remove('attend'); jouer(c, 'j-reps', 700); }
    if (dossierCourant) {
      var a = dossierCourant.querySelector('.actions');
      if (a && a.classList.contains('attend')) { a.classList.remove('attend'); jouer(dossierCourant, 'j-reps', 700); }
    }
  }
  function passer() {
    if (ecriture) { ecriture.passer(); ecriture = null; }
    couperVoix();
    revelerChoix();
    lua('passer');
  }

  
  function dessinerDialogue(e, options) {
    options = options || {};
    var m = mots(e.police), ecran = texte(e.ecran, 'salut');
    poserImage($('avatar'), image('avatar'));
    $('sousNom').textContent = texte(e.sousNom);
    var rep = $('replique');
    rep.className = 'replique' + ((ecran === 'mission' || ecran === 'enCours') ? ' etroite' : '');
    var phrase = texte(e.replique);
    if (ecran === 'refus' && !phrase) phrase = texte(e.refus);
    if (phrase.length > 90) rep.classList.add('longue');
    if (!ecriture || options.nouvellePhrase) { repliqueStatique(rep, phrase); if (ecriture) { ecriture = null; couperVoix(); } }
    var choix = $('choix');
    vider(choix);
    if (ecran === 'salut') {
      var reponses = e.reponses || [];
      for (var i = 0; i < reponses.length && i < 4; i++) {
        (function (r, n) {
          var b = el('button', 'rep');
          b.appendChild(touche(texte(r.touche, String(n + 1))));
          b.appendChild(document.createTextNode(texte(r.texte)));
          b.addEventListener('mouseenter', function () { son('survol'); });
          b.addEventListener('click', function (ev) { ev.preventDefault(); son('choix_clic'); lua(texte(r.a, 'ecouter'), r.v); });
          choix.appendChild(b);
        })(reponses[i], i);
      }
    }
    var indice = $('indice');
    indice.className = 'indice';
    var txt = '';
    if (ecran === 'mission') txt = (e.mission && nombre(e.mission.autres) > 0) ? m.indiceAutre : m.indiceMission;
    else if (ecran === 'gang') txt = m.indiceGang;
    else if (ecran === 'refus') { txt = (texte(e.refus) && texte(e.refus) !== phrase) ? texte(e.refus) + '  ' + m.indiceRefus : m.indiceRefus; indice.className = 'indice refus'; }
    else if (ecran === 'enCours') txt = m.indiceEnCours;
    else if (ecran === 'contrat') txt = m.indiceContrat;
    indice.textContent = txt;
    indice.classList.toggle('cache', !txt);
    choix.classList.toggle('cache', ecran !== 'salut');
  }

  
  function besoinChip(b) {
    var ok = !!b.ok, c = el('span', 'besoin ' + (ok ? 'ok' : 'manque'));
    c.appendChild(coche(ok ? SVG_COCHE : SVG_POINT_EXCL));
    c.appendChild(document.createTextNode(texte(b.texte)));
    return c;
  }
  function tamponPrime(sansAnimation) {
    var t = el('div', 'tampon sur-encre' + (sansAnimation ? '' : ' j-tampon-attente'));
    t.appendChild(el('span', 'gros', '+20 %'));
    t.appendChild(el('span', 'petit', 'Prime de la Balance'));
    return t;
  }
  function blocEquipe(e, m) {
    var eq = e.equipe || {}, membres = eq.membres || [], max = Math.max(membres.length, nombre(eq.max) || 2, 1), reste = Math.max(0, nombre(eq.reste));
    var bloc = el('div', 'bloc-equipe');
    bloc.appendChild(el('div', 'lab', m.equipe));
    var liste = el('div', 'equipe');
    var anneauPose = false;
    for (var i = 0; i < max && i < 3; i++) {
      var membre = membres[i], place;
      if (membre) {
        place = el('div', 'place');
        place.setAttribute('data-nom', texte(membre.nom));
        var moi = texte(membre.nom) === 'Toi' || texte(membre.nom) === 'Vous';
        if (moi) place.appendChild(el('span', 'chef', texte(membre.nom)));
        var im = el('img'); im.alt = ''; poserImage(im, imageSkin(membre.skin)); place.appendChild(im);
        if (membre.pret && !moi) { var p = el('span', 'pret'); p.appendChild(svg(SVG_COCHE_ENCRE)); place.appendChild(p); }
        place.appendChild(el('span', 'qui', moi ? (membre.pret === false ? 'Pas prêt' : 'Prêt') : texte(membre.nom)));
      } else {
        place = el('div', 'place vide');
        if (!anneauPose) {
          anneauPose = true;
          var s = svg('<svg class="anneau" viewBox="0 0 108 108"><circle class="fond-anneau" cx="54" cy="54" r="50"/><circle class="reste" cx="54" cy="54" r="50" stroke-dasharray="314" stroke-dashoffset="0"/></svg>');
          place.appendChild(s);
          place.appendChild(touche('E'));
          var q = el('span', 'qui', reste + ' s');
          place.appendChild(q);
          place.setAttribute('data-anneau', '1');
        } else {
          place.appendChild(touche('E'));
        }
      }
      liste.appendChild(place);
    }
    bloc.appendChild(liste);
    var tx = el('div', 'texte-equipe');
    tx.appendChild(el('b', null, membres.length + ' / ' + max));
    tx.appendChild(el('br'));
    var complet = membres.length >= max;
    tx.appendChild(document.createTextNode(complet ? m.complet : (max - membres.length > 1 ? m.potesE : m.poteE)));
    bloc.appendChild(tx);
    return bloc;
  }
  
  
  function lancerAnneau(dossier, reste, idMission) {
    arreterAnneau();
    var place = dossier.querySelector('.place[data-anneau]');
    if (!place) return;
    var cercle = place.querySelector('.reste'), texteEl = place.querySelector('.qui');
    var total = (anneauTotaux[idMission] = Math.max(anneauTotaux[idMission] || 0, 15, reste));
    var longueur = 314;
    cercle.style.transition = 'none';
    cercle.setAttribute('stroke-dashoffset', String(longueur * (1 - reste / total)));
    void cercle.getBoundingClientRect();
    cercle.style.transition = 'stroke-dashoffset ' + reste + 's linear';
    cercle.setAttribute('stroke-dashoffset', String(longueur));
    var fin = Date.now() + reste * 1000, dernierTic = -1;
    anneau = { fin: fin, intervalle: setInterval(function () {
      var r = Math.max(0, Math.ceil((fin - Date.now()) / 1000));
      texteEl.textContent = r + ' s';
      if (r <= 5 && r > 0 && r !== dernierTic) { dernierTic = r; son('compte_tic'); }
      if (r <= 0) arreterAnneau();
    }, 250) };
  }
  var anneauTotaux = {};
  function arreterAnneau() { if (anneau) { clearInterval(anneau.intervalle); anneau = null; } }

  function achatLigne(e, m) {
    var a = e.materiel || {}, ligne = el('div', 'achat');
    var t = el('div', 'texte');
    t.appendChild(document.createTextNode(m.ilManque + ' ' + texte(a.nom) + ' · '));
    t.appendChild(el('b', null, argent(a.prix)));
    if (a.assez === false) t.appendChild(el('small', null, m.pasAssezPhrase));
    ligne.appendChild(t);
    var b = bouton('btn-or compact' + (a.assez === false ? ' eteint' : ''), null, m.payer, a.assez === false ? null : 'payer');
    ligne.appendChild(b);
    return ligne;
  }

  function dessinerDossier(e) {
    var m = mots(e.police), mi = e.mission || {}, police = !!e.police;
    var taille = Math.min(3, Math.max(1, nombre(mi.taille) || 1));
    var besoins = mi.besoins || [];
    var serre = !!e.equipe || !!e.materiel || besoins.length > 3;
    var d = el('div', 'dossier' + (serre ? ' serre' : ''));
    d.className += ' ' + classeAccent(taille, police);
    
    var onglet = el('div', 'dossier-onglet');
    if (police) { onglet.appendChild(svg(SVG_CAGOULE)); onglet.appendChild(document.createTextNode('Tuyau · Gendarmerie')); }
    else { onglet.appendChild(pers(taille)); onglet.appendChild(document.createTextNode(TAILLES[taille - 1])); }
    d.appendChild(onglet);
    d.appendChild(svg(SVG_TROMBONE));
    if (police) {
      var conf = el('div', 'tampon confidentiel');
      conf.appendChild(el('span', 'gros', 'Confidentiel'));
      conf.appendChild(el('span', 'petit', 'Ne vient pas de nous'));
      d.appendChild(conf);
    }
    
    var photo = el('div', 'photo');
    photo.appendChild(el('span', 'scotch scotch-g')); photo.appendChild(el('span', 'scotch scotch-d'));
    var src = image(mi.image);
    if (src) { var im = el('img'); im.alt = ''; im.src = src; photo.appendChild(im); }
    else photo.appendChild(el('div', 'vide'));
    photo.appendChild(el('div', 'legende', texte(mi.legende)));
    d.appendChild(photo);
    var titre = texte(mi.titre);
    d.appendChild(el('h1', titre.length > 22 ? 'long' : null, titre));
    if (texte(mi.accroche)) d.appendChild(el('p', 'accroche', texte(mi.accroche)));
    if (e.equipe) d.appendChild(blocEquipe(e, m));
    
    var fiche = el('div', 'fiche');
    if (!e.equipe) {
      if (texte(mi.cible)) { fiche.appendChild(el('div', 'lab', m.cible)); fiche.appendChild(el('div', 'val', texte(mi.cible))); }
      if (texte(mi.lieu)) {
        fiche.appendChild(el('div', 'lab', m.lieu));
        fiche.appendChild(el('div', 'val', texte(mi.lieu) + (texte(mi.distance) ? ' · ' + texte(mi.distance) : '')));
      }
    }
    if (besoins.length) {
      fiche.appendChild(el('div', 'lab', m.ilFaut));
      var val = el('div', 'val besoins');
      for (var i = 0; i < besoins.length; i++) val.appendChild(besoinChip(besoins[i]));
      fiche.appendChild(val);
    }
    if (fiche.firstChild) d.appendChild(fiche);
    if (e.materiel) d.appendChild(achatLigne(e, m));
    
    var paie = el('div', 'paie');
    var gauche = el('div');
    gauche.appendChild(el('div', 'etiquette', texte(mi.libellePaie, m.taPart)));
    var montant = el('div', 'argent montant', argent(mi.paie));
    if (nombre(mi.paie) >= 1000000) montant.classList.add('long');
    gauche.appendChild(montant);
    paie.appendChild(gauche);
    if (mi.prime) paie.appendChild(tamponPrime(false));
    d.appendChild(paie);
    
    var actions = el('div', 'actions');
    actions.appendChild(bouton(police ? 'btn-bleu' : 'btn-prim', 'E', texte(mi.bouton, m.jyVais), 'jyvais'));
    if (nombre(mi.autres) > 0) actions.appendChild(bouton('btn-sec', 'R', 'Autre chose', 'autre'));
    d.appendChild(actions);
    return d;
  }
  
  function ajusterDossier(d) {
    var BAS = 1012;
    if (d.offsetTop + d.offsetHeight > BAS) d.classList.add('serre');
    if (d.offsetTop + d.offsetHeight > BAS) d.classList.add('tres-serre');
    if (d.offsetTop + d.offsetHeight > BAS) d.style.top = Math.max(50, BAS - d.offsetHeight) + 'px';
  }
  
  function poserTampon(d, delai) {
    var t = d.querySelector('.j-tampon-attente');
    if (!t) return;
    t.style.opacity = '0';
    minuteur('tampon', function () {
      t.style.opacity = '';
      t.classList.remove('j-tampon-attente');
      jouer(t, 'j-tampon', 600);
      son('tampon');
    }, delai);
  }
  function pastilleAutres(e) {
    var p = $('pastilleHaut'), q = $('quitter');
    vider(p);
    var n = (e.ecran === 'mission' && e.mission) ? nombre(e.mission.autres) : 0;
    if (n <= 0) { p.classList.add('cache'); q.classList.remove('sous-pastille'); return; }
    for (var i = 0; i < 3; i++) p.appendChild(el('i', i < Math.min(3, n) ? null : 'vide'));
    p.appendChild(document.createTextNode(n > 3 ? 'Il en a plein d’autres' : (n === 1 ? 'Encore un autre' : 'Encore ' + n + ' autres')));
    p.classList.remove('cache');
    q.classList.add('sous-pastille');
  }

  
  function dessinerGangs(e) {
    var m = mots(e.police), centre = $('centre');
    var entete = el('div', 'entete-gangs');
    entete.appendChild(el('h2', null, m.choisisCamp));
    entete.appendChild(el('p', null, m.sousCamp));
    centre.appendChild(entete);
    var liste = el('div', 'gangs'), gangs = (e.gangs || []).slice(0, 4);
    choixGang = texte(e.choix) || null;
    var existe = false;
    for (var i = 0; i < gangs.length; i++) if (gangs[i].id === choixGang && !gangs[i].complet) existe = true;
    if (!existe) { choixGang = null; for (var j = 0; j < gangs.length; j++) if (!gangs[j].complet) { choixGang = texte(gangs[j].id); break; } }
    for (var k = 0; k < gangs.length; k++) {
      (function (g, n) {
        var id = texte(g.id), carte = el('div', 'gang ' + id.replace(/[^a-z0-9_-]/gi, '') + (g.complet ? ' complet' : '') + (id === choixGang ? ' vise' : ''));
        carte.setAttribute('data-id', id);
        carte.appendChild(touche(String(n + 1))).classList.add('numero');
        carte.appendChild(el('div', 'lueur'));
        var im = el('img', 'rendu'); im.alt = ''; poserImage(im, imageSkin(id)); carte.appendChild(im);
        var raison = texte(g.raison) || 'Complet';
        carte.appendChild(el('div', 'ruban' + (raison.length > 9 ? ' long' : ''), raison));
        var bande = el('div', 'bande-nom');
        bande.appendChild(el('h3', null, texte(g.nom, id)));
        var libres = nombre(g.libres), places = el('span', 'places');
        places.appendChild(el('b', null, String(libres)));
        places.appendChild(document.createTextNode(' ' + (libres > 1 ? 'places libres' : 'place libre')));
        bande.appendChild(places);
        var ch = el('span', 'choisir'); ch.appendChild(touche('E', true)); ch.appendChild(document.createTextNode(m.jePrends));
        bande.appendChild(ch);
        carte.appendChild(bande);
        if (!g.complet) {
          carte.addEventListener('mouseenter', function () { son('survol'); });
          carte.addEventListener('click', function (ev) { ev.preventDefault(); viserGang(id); son('choix_clic'); lua('gang', id); });
        }
        liste.appendChild(carte);
      })(gangs[k], k);
    }
    centre.appendChild(liste);
    var nav = el('div', 'nav-gangs');
    var s1 = el('span'); s1.appendChild(touche('1')); s1.appendChild(document.createTextNode('–')); s1.appendChild(touche('4')); s1.appendChild(document.createTextNode(m.ouSouris));
    var s2 = el('span'); s2.style.marginLeft = '26px'; s2.appendChild(touche('E')); s2.appendChild(document.createTextNode(m.jePrends));
    nav.appendChild(s1); nav.appendChild(s2);
    centre.appendChild(nav);
    return liste;
  }
  function viserGang(id) {
    var cartes = $('centre').querySelectorAll('.gang');
    for (var i = 0; i < cartes.length; i++) {
      var c = cartes[i];
      if (c.getAttribute('data-id') === id && !c.classList.contains('complet')) { c.classList.add('vise'); choixGang = id; }
      else c.classList.remove('vise');
    }
  }
  function viserGangNumero(n) {
    var cartes = $('centre').querySelectorAll('.gang');
    if (n < 1 || n > cartes.length) return;
    var c = cartes[n - 1];
    if (c.classList.contains('complet')) return;
    viserGang(c.getAttribute('data-id'));
    son('survol');
  }

  
  function dessinerRappel(e) {
    var m = mots(e.police), c = e.enCours || {}, r = el('div', 'rappel ardoise');
    var haut = el('div', 'haut');
    var src = image(c.image);
    var im = el(src ? 'img' : 'div', 'photo-rappel'); if (src) { im.alt = ''; im.src = src; }
    haut.appendChild(im);
    var tx = el('div');
    tx.appendChild(el('span', 'etiquette', m.dejaSurUnCoup));
    tx.appendChild(el('h2', null, texte(c.titre)));
    haut.appendChild(tx);
    r.appendChild(haut);
    if (texte(c.etape)) {
      var et = el('div', 'etape-rappel');
      var rond = el('span', 'rond'); rond.appendChild(svg(SVG_COCHE_ENCRE.replace('M5 12.5l4.2 4.2L19 7.5', 'M12 6v12M6 12h12')));
      et.appendChild(rond);
      et.appendChild(el('span', null, m.etapeEnCours + ' : ' + texte(c.etape)));
      r.appendChild(et);
    }
    var actions = el('div', 'actions');
    actions.appendChild(el('span', 'mot-rappel', m.finisLe));
    actions.appendChild(bouton('btn-sec compact', null, m.laisserCoup, 'quitter'));
    r.appendChild(actions);
    return r;
  }

  
  function voileDe(ecran) { return (ecran === 'mission' || ecran === 'enCours') ? 'voile-droite' : (ecran === 'salut' || ecran === 'refus') ? 'voile-bas' : 'voile-centre'; }
  function poserAccent(e) {
    var conv = $('conv'), cls = 'acc-seul acc-duo acc-trio acc-tuyau'.split(' ');
    for (var i = 0; i < cls.length; i++) conv.classList.remove(cls[i]);
    var acc = e.police ? 'acc-tuyau' : (e.mission && (e.ecran === 'mission' || e.ecran === 'contrat') ? classeAccent(e.mission.taille, false) : '');
    if (acc) conv.classList.add(acc);
  }
  
  function dessiner(e, mode) {
    etat = e;
    var ecran = texte(e.ecran, 'salut'), m = mots(e.police), centre = $('centre');
    poserAccent(e);
    $('voile').className = 'voile ' + voileDe(ecran);
    $('lieuTexte').textContent = texte(e.lieu);
    $('quitterTexte').textContent = m.laisserTomber;
    
    $('quitter').classList.toggle('cache', ecran === 'mission');
    $('dialogue').classList.toggle('etroit', ecran === 'mission' || ecran === 'enCours');
    pastilleAutres(e);
    dessinerDialogue(e, { nouvellePhrase: mode !== 'place' });

    var ancien = dossierCourant;
    dossierCourant = null;
    arreterAnneau();
    if (ecran === 'mission') {
      var d = dessinerDossier(e);
      if (mode === 'autre' && ancien && ancien.parentNode) {
        
        vider(centre);
        var part = ancien.cloneNode(true);
        part.className = ancien.className.replace(/\bj-\S+/g, '') + ' part';
        centre.appendChild(part);
        setTimeout(function () { if (part.parentNode) part.parentNode.removeChild(part); }, 650);
        d.classList.add('vient');
        centre.appendChild(d);
        ajusterDossier(d);
        setTimeout(function () { d.classList.remove('vient'); }, 950);
        son('dossier_repris');
        poserTampon(d, 1000);
      } else if (mode === 'place' && ancien && ancien.parentNode) {
        
        centre.replaceChild(d, ancien);
        ajusterDossier(d);
        var t = d.querySelector('.j-tampon-attente'); if (t) t.classList.remove('j-tampon-attente');
        marquerNouveaux(ancien, d);
      } else {
        vider(centre);
        centre.appendChild(d);
        ajusterDossier(d);
        jouer(d, 'j-dossier', 700);
        if (mode !== 'entree') son('dossier_glisse'); else minuteur('glisse', function () { son('dossier_glisse'); }, 450);
        poserTampon(d, mode === 'entree' ? 1000 : 700);
      }
      dossierCourant = d;
      if (e.equipe) lancerAnneau(d, Math.max(0, nombre(e.equipe.reste)), texte(e.mission && e.mission.id));
    } else if (ecran === 'gang') {
      vider(centre);
      var liste = dessinerGangs(e);
      if (mode !== 'place') { jouer(liste, 'j-gangs', 900); if (mode === 'entree') minuteur('cartes', function () { son('cartes_arrivent'); }, 450); else son('cartes_arrivent'); }
    } else if (ecran === 'enCours') {
      vider(centre);
      var r = dessinerRappel(e);
      centre.appendChild(r);
      if (mode !== 'place') jouer(r, 'j-dossier', 700);
    } else {
      vider(centre);
    }
    
    if (mode !== 'place') {
      cacherChoix();
      minuteur('reveler', revelerChoix, mode === 'entree' ? 750 : 300);
    } else if (!ecriture) revelerChoix();
  }
  
  function marquerNouveaux(ancien, nouveau) {
    var avant = {}, places = ancien.querySelectorAll('.place[data-nom]');
    for (var i = 0; i < places.length; i++) avant[places[i].getAttribute('data-nom')] = true;
    var apres = nouveau.querySelectorAll('.place[data-nom]'), nouveaux = 0;
    for (var j = 0; j < apres.length; j++) {
      if (!avant[apres[j].getAttribute('data-nom')]) { nouveaux++; jouer(apres[j], 'j-pop', 600); }
    }
    if (nouveaux) {
      var vides = nouveau.query]==]

