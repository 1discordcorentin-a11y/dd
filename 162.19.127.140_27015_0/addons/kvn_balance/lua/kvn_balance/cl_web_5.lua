-- oink.industries
-- lua source: addons/kvn_balance/lua/kvn_balance/cl_web_5.lua

KvnBalance = KvnBalance or {}
KvnBalance.Web = KvnBalance.Web or {}
KvnBalance.Web[5] = [==[
SelectorAll('.place.vide').length;
      son(vides === 0 ? 'equipe_complete' : 'pote_rejoint');
    }
  }

  
  function ouvrir(e) {
    e = e || {};
    if (sequence) { fileAttente.push({ genre: 'ouvrir', d: e }); return; }
    if (convOuverte) { maj(e); return; }
    convOuverte = true;
    var conv = $('conv');
    conv.classList.remove('cache');
    conv.classList.remove('j-sortie');
    annuler('sortie');
    jouer(conv, 'j-entree', 1000);
    son('bandes_ferme');
    dessiner(e, 'entree');
  }
  function maj(e) {
    e = e || {};
    if (sequence) { fileAttente.push({ genre: 'maj', d: e }); return; }
    if (!convOuverte) { ouvrir(e); return; }
    var ecranAvant = etat ? texte(etat.ecran, 'salut') : null, ecran = texte(e.ecran, 'salut');
    var mode = 'place';
    if (ecranAvant !== ecran) mode = 'ecran';
    else if (ecran === 'mission' && etat && etat.mission && e.mission && texte(etat.mission.id) !== texte(e.mission.id)) mode = 'autre';
    dessiner(e, mode);
  }
  function sortir() {
    sequence = null; fileAttente = [];
    annulerPrefixe('contrat'); annulerPrefixe('transfo'); annuler('reveler'); annuler('tampon'); annuler('glisse'); annuler('cartes');
    arreterAnneau();
    if (ecriture) { ecriture = null; }
    couperVoix();
    if (!convOuverte) return;
    convOuverte = false;
    var conv = $('conv');
    conv.classList.remove('j-entree');
    jouer(conv, 'j-sortie', 500);
    son('bandes_ouvre');
    minuteur('sortie', function () {
      conv.classList.add('cache');
      conv.classList.remove('j-sortie');
      vider($('centre'));
      dossierCourant = null;
      etat = null;
    }, 460);
  }
  function viderFile() {
    while (fileAttente.length && !sequence) {
      var msg = fileAttente.shift();
      K.recevoir(msg.genre, msg.d);
    }
  }

  
  function replique(d) {
    d = d || {};
    if (!convOuverte) return;
    var duree = Math.max(300, nombre(d.duree) || 2000), cible = $('replique');
    var phrase = texte(d.texte);
    cible.classList.toggle('longue', phrase.length > 90);
    cacherChoix();
    if (ecriture) ecriture.passer();
    var p = ecrire(cible, phrase, duree, function () { ecriture = null; });
    ecriture = { passer: p };
    voix($('voix'), duree);
    minuteur('reveler', revelerChoix, Math.round(duree * 0.4));
    if (etat) etat.replique = phrase;
  }

  
  var COULEURS_GANG = { mafieux: ['#C9A96E', '#E8D3A8', 'rgba(201,169,110,.75)', 'rgba(201,169,110,.25)'], yakuza: ['#F0F0F0', '#F4F7F3', 'rgba(240,240,240,.7)', 'rgba(240,240,240,.22)'],
    bloodz: ['#E8453C', '#FFB3AD', 'rgba(232,69,60,.7)', 'rgba(232,69,60,.22)'], cripz: ['#4F7BE8', '#B9CEFA', 'rgba(79,123,232,.7)', 'rgba(79,123,232,.22)'] };
  function transformation(d) {
    d = d || {};
    if (sequence) { fileAttente.push({ genre: 'transformation', d: d }); return; }
    if (!convOuverte) { convOuverte = true; $('conv').classList.remove('cache'); }
    sequence = 'transfo';
    var m = mots(etat && etat.police), centre = $('centre');
    vider(centre); dossierCourant = null; arreterAnneau();
    $('voile').className = 'voile voile-centre';
    $('quitter').classList.add('cache'); $('pastilleHaut').classList.add('cache');
    var gang = texte(d.gang), nom = texte(d.nom, gang), couleurs = COULEURS_GANG[gang] || COULEURS_GANG.mafieux;
    $('sousNom').textContent = texte(d.sousNom, m.regarde);
    $('dialogue').classList.remove('etroit');
    var t = el('div', 'transfo');
    t.style.setProperty('--g-bord', couleurs[0]); t.style.setProperty('--g-texte', couleurs[1]);
    t.style.setProperty('--g-flash', couleurs[2]); t.style.setProperty('--g-flash-2', couleurs[3]);
    t.appendChild(el('div', 'rayons'));
    t.appendChild(el('div', 'flash'));
    var im = el('img', 'grand-rendu'); im.alt = ''; poserImage(im, imageSkin(gang)); t.appendChild(im);
    var bloc = el('div', 'titre-bloc');
    bloc.appendChild(el('span', 'eyebrow', m.nouveauMetier));
    var phrase = m.tes + nom + '.';
    bloc.appendChild(el('div', 'titre-choc' + (phrase.length > 14 ? ' long' : ''), phrase));
    t.appendChild(bloc);
    var gains = el('div', 'gains');
    for (var i = 0; i < m.gains.length; i++) { var g = el('span', 'gain'); g.appendChild(coche(SVG_COCHE_ENCRE)); g.appendChild(document.createTextNode(m.gains[i])); gains.appendChild(g); }
    t.appendChild(gains);
    centre.appendChild(t);
    son('transformation');
    
    var rep = d.replique;
    $('choix').classList.add('cache'); $('indice').classList.add('cache');
    if (rep && typeof rep === 'object') { if (etat) etat.replique = texte(rep.texte); replique(rep); }
    else if (rep !== undefined) { if (etat) etat.replique = texte(rep); repliqueStatique($('replique'), texte(rep)); }
    minuteur('transfo-fin', function () { sequence = null; viderFile(); }, 2400);
  }

  
  function contrat(d) {
    d = d || {};
    if (sequence) { fileAttente.push({ genre: 'contrat', d: d }); return; }
    if (!convOuverte) { convOuverte = true; $('conv').classList.remove('cache'); }
    sequence = 'contrat';
    fileAttente = [];           
    var police = !!d.police, m = mots(police), taille = Math.min(3, Math.max(1, nombre(d.taille) || 1));
    var conv = $('conv'), centre = $('centre');
    vider(centre); dossierCourant = null; arreterAnneau(); annuler('tampon'); annuler('reveler');
    poserAccent({ police: police, ecran: 'contrat', mission: { taille: taille } });
    $('voile').className = 'voile voile-centre';
    $('quitter').classList.add('cache'); $('pastilleHaut').classList.add('cache');
    $('choix').classList.add('cache'); $('dialogue').classList.remove('etroit');
    var indice = $('indice'); indice.className = 'indice'; indice.textContent = m.indiceContrat; indice.classList.remove('cache');
    if (!ecriture) repliqueStatique($('replique'), texte(d.replique));
    if (etat) etat.ecran = 'contrat';

    var c = el('div', 'contrat');
    
    var couv = el('div', 'couverture');
    var onglet = el('div', 'dossier-onglet');
    if (police) { onglet.appendChild(svg(SVG_CAGOULE)); onglet.appendChild(document.createTextNode('Tuyau · Gendarmerie')); }
    else { onglet.appendChild(pers(taille)); onglet.appendChild(document.createTextNode(TAILLES[taille - 1])); }
    couv.appendChild(onglet);
    couv.appendChild(el('div', 'cachet-titre', m.leCoup));
    var titre = texte(d.titre);
    couv.appendChild(el('h1', titre.length > 16 ? 'long' : null, titre));
    couv.appendChild(el('div', 'ligne', texte(d.lieu)));
    var elas = el('div', 'elastique'); elas.appendChild(el('i')); elas.appendChild(el('i')); couv.appendChild(elas);
    var accepte = el('div', 'tampon accepte');
    accepte.appendChild(el('span', 'gros', 'Accepté'));
    accepte.appendChild(el('span', 'petit', 'La Balance' + (texte(d.heure) ? ' · ' + texte(d.heure) : '')));
    couv.appendChild(accepte);
    var part = el('div', 'part');
    part.appendChild(el('div', 'etiquette', m.taPart));
    var montant = el('div', 'argent montant' + (nombre(d.part) >= 1000000 ? ' long' : ''), argent(d.part));
    part.appendChild(montant);
    couv.appendChild(part);
    var mini = el('div', 'photo-mini');
    var src = image(d.image);
    if (src) { var im = el('img'); im.alt = ''; im.src = src; mini.appendChild(im); } else mini.appendChild(el('div', 'vide')).style.height = '118px';
    couv.appendChild(mini);
    c.appendChild(couv);
    
    var gps = el('div', 'gps-pose');
    gps.appendChild(el('span', 'point-gps'));
    gps.appendChild(document.createTextNode(m.gps + ' · '));
    gps.appendChild(el('b', null, texte(d.distance) || m.cibleMarquee));
    c.appendChild(gps);
    
    var carte = el('div', 'carte');
    var fond = el('img'); fond.alt = ''; poserImage(fond, image('carte')); carte.appendChild(fond);
    var W = 640, H = 620, pos = d.carte || {}, toi = pos.toi || { x: 0.25, y: 0.75 }, cible = pos.cible || { x: 0.67, y: 0.43 };
    var x1 = Math.round(Math.min(0.95, Math.max(0.05, nombre(toi.x))) * W), y1 = Math.round(Math.min(0.95, Math.max(0.05, nombre(toi.y))) * H);
    var x2 = Math.round(Math.min(0.95, Math.max(0.05, nombre(cible.x))) * W), y2 = Math.round(Math.min(0.95, Math.max(0.2, nombre(cible.y))) * H);
    
    var dx = x2 - x1, dy = y2 - y1, L = Math.max(1, Math.sqrt(dx * dx + dy * dy)), nx = -dy / L, ny = dx / L, k = Math.min(120, L * 0.25);
    var c1x = x1 + dx * 0.3 + nx * k, c1y = y1 + dy * 0.3 + ny * k, c2x = x1 + dx * 0.7 + nx * k * 0.6, c2y = y1 + dy * 0.7 + ny * k * 0.6;
    var trajet = svg('<svg class="trajet" viewBox="0 0 ' + W + ' ' + H + '"><path d="M' + x1 + ' ' + y1 + ' C ' + c1x.toFixed(0) + ' ' + c1y.toFixed(0) + ', ' + c2x.toFixed(0) + ' ' + c2y.toFixed(0) + ', ' + x2 + ' ' + y2 + '"/></svg>');
    carte.appendChild(trajet);
    var pointToi = el('span', 'toi'); pointToi.style.left = x1 + 'px'; pointToi.style.top = y1 + 'px'; carte.appendChild(pointToi);
    var goutte = el('div', 'cible'); goutte.style.left = x2 + 'px'; goutte.style.top = y2 + 'px';
    var g = el('div', 'goutte'); g.appendChild(el('i')); goutte.appendChild(g); carte.appendChild(goutte);
    var etiq = el('div', 'etiquette-cible'); etiq.style.left = x2 + 'px'; etiq.style.top = y2 + 'px';
    etiq.appendChild(document.createTextNode(titre + (texte(d.distance) ? ' · ' : '')));
    if (texte(d.distance)) etiq.appendChild(el('b', null, texte(d.distance)));
    carte.appendChild(etiq);
    carte.appendChild(el('div', 'titre-carte', m.taCarte));
    var gps2 = el('div', 'gps'); gps2.appendChild(el('b', null, 'GPS')); gps2.appendChild(document.createTextNode(m.guide)); carte.appendChild(gps2);
    c.appendChild(carte);
    centre.appendChild(c);

    
    son('dossier_ferme');
    minuteur('contrat-tampon', function () { accepte.classList.add('j-tampon-fort'); son('tampon'); }, 450);
    minuteur('contrat-gps', function () { gps.classList.add('j-gps'); son('gps_allume'); }, 1700);
    minuteur('contrat-sortie', function () {
      sequence = null;
      convOuverte = false;
      conv.classList.remove('j-entree');
      jouer(conv, 'j-sortie', 500);
      son('bandes_ouvre');
      minuteur('sortie', function () {
        conv.classList.add('cache');
        conv.classList.remove('j-sortie');
        vider(centre);
        dossierCourant = null;
        etat = null;
        lua('contratFini');
        viderFile();
      }, 460);
    }, 3800);
  }

  
  
  
  var derniereZone = '';
  function signalerZone() {
    var s = $('suivi'), v = null;
    if (!s.classList.contains('cache')) {
      var p = posDans(s, null), z = K.zoom || 1;
      v = { x: Math.round(p.x * z), y: Math.round(p.y * z), w: Math.round(s.offsetWidth * z), h: Math.round(s.offsetHeight * z) };
    }
    var cle = JSON.stringify(v);
    if (cle === derniereZone) return;
    derniereZone = cle;
    lua('zone', v);
  }
  function suivi(d) {
    d = d || {};
    var s = $('suivi');
    if (d.aucune) { s.classList.add('cache'); vider(s); dernierSuivi = null; signalerZone(); return; }
    var police = !!d.police, m = mots(police), taille = Math.min(3, Math.max(1, nombre(d.taille) || 1));
    var etapes = d.etapes || [], courante = Math.min(etapes.length, Math.max(1, nombre(d.etape) || 1));
    var avant = dernierSuivi, railAvant = (avant && avant.titre === d.titre) ? avant.rail : 0;
    var premiere = s.classList.contains('cache') || !avant;
    vider(s);
    s.className = 'suivi ' + classeAccent(taille, police);
    var onglet = el('div', 'onglet');
    if (police) onglet.appendChild(svg(SVG_CAGOULE)); else onglet.appendChild(pers(taille));
    onglet.appendChild(el('span', null, (police ? 'Tuyau' : TAILLES[taille - 1]) + ' · ' + texte(d.titre)));
    s.appendChild(onglet);
    var corps = el('div', 'ardoise corps');
    corps.appendChild(el('h2', null, texte(d.titre)));
    var sous = m.etape + ' ' + courante + ' ' + m.sur + ' ' + etapes.length;
    if (texte(d.depuis)) sous += ' · ' + texte(d.depuis) + ' ' + m.depuisDepart;
    if (d.equipe && d.equipe.length) sous += ' · ' + m.avec + ' ' + d.equipe.map(function (n) { return texte(n); }).join(', ');
    corps.appendChild(el('div', 'sous', sous));
    var liste = el('div', 'etapes');
    for (var i = 0; i < etapes.length; i++) {
      var n = i + 1, cls = n < courante ? 'faite' : (n === courante ? 'en-cours' : '');
      var et = el('div', 'etape ' + cls);
      var rond = el('span', 'rond'); rond.appendChild(el('em', null, String(n))); rond.appendChild(svg(SVG_COCHE_ENCRE)); et.appendChild(rond);
      et.appendChild(el('span', 'texte', texte(etapes[i])));
      if (n === courante && texte(d.dist)) et.appendChild(el('span', 'dist', texte(d.dist)));
      liste.appendChild(et);
      
      if (avant && avant.titre === d.titre && n === courante - 1 && courante > nombre(avant.etape)) jouer(et, 'j-coche', 600);
    }
    corps.appendChild(liste);
    var rail = el('div', 'rail'), barre = el('i');
    var pct = etapes.length ? Math.round(((courante - 1) + 0.3) / etapes.length * 100) : 0;
    barre.style.width = railAvant + '%';
    rail.appendChild(barre); corps.appendChild(rail);
    var puces = el('div', 'puces');
    if (texte(d.part)) puces.appendChild(puce('or', m.taPart, texte(d.part)));
    
    if (!police && texte(d.flics) === 'prévenus') puces.appendChild(puce('chaud', m.flics, texte(d.flics)));
    if (puces.firstChild) corps.appendChild(puces);
    s.appendChild(corps);
    s.classList.remove('cache');
    if (premiere) jouer(s, 'j-pose', 600);
    if (avant && avant.titre === d.titre && courante > nombre(avant.etape)) son('etape_ok');
    requestAnimationFrame(function () { barre.style.width = pct + '%'; });
    dernierSuivi = { titre: d.titre, etape: courante, rail: pct };
    signalerZone();
    minuteur('zone', signalerZone, 700);
  }
  function distance(d) {
    d = d || {};
    var s = $('suivi');
    if (s.classList.contains('cache')) return;
    var cour = s.querySelector('.etape.en-cours');
    if (!cour) return;
    var dist = cour.querySelector('.dist');
    if (!texte(d.dist)) { if (dist) dist.parentNode.removeChild(dist); return; }
    if (!dist) { dist = el('span', 'dist'); cour.appendChild(dist); }
    if (dist.textContent !== texte(d.dist)) dist.textContent = texte(d.dist);
    signalerZone();     
  }
  function etapeFaite(d) {
    d = d || {};
    var t = $('toast'), m = mots(!!d.police);
    vider(t);
    t.classList.remove('j-toast-part');
    var c = el('span', 'coche'); c.appendChild(svg(SVG_COCHE_LAGON)); t.appendChild(c);
    t.appendChild(el('span', 'texte', texte(d.texte)));
    t.appendChild(el('small', null, m.fait));
    t.classList.remove('cache');
    jouer(t, 'j-toast', 600);
    minuteur('toast', function () {
      t.classList.add('j-toast-part');
      minuteur('toast-cache', function () { t.classList.add('cache'); t.classList.remove('j-toast-part'); }, 340);
    }, 2200);
  }
  function sms(d) {
    d = d || {};
    var s = $('sms'), qui = texte(d.qui, 'La Balance'), duree = Math.max(0, nombre(d.duree)), appel = !!d.appel;
    annuler('sms'); annuler('sms-cache');
    vider(s);
    s.classList.remove('j-part');
    s.className = 'sms ardoise' + (d.police ? ' acc-tuyau' : (qui.indexOf('radio') >= 0 ? ' acc-tuyau' : ''));
    var entete = el('div', 'entete');
    var av = el('img', 'avatar'); av.alt = ''; poserImage(av, image('avatar')); entete.appendChild(av);
    entete.appendChild(el('span', 'qui', qui));
    entete.appendChild(el('span', 'quand', texte(d.quand, 'à l’instant')));
    s.appendChild(entete);
    var bulle = el('div', 'bulle');
    s.appendChild(bulle);
    if (appel && duree > 0) {
      ecrire(bulle, texte(d.texte), duree);
      var ligne = el('div', 'appel');
      var v = el('span', 'voix'); for (var i = 0; i < 5; i++) v.appendChild(el('i'));
      ligne.appendChild(v);
      ligne.appendChild(document.createTextNode(qui.indexOf('radio') >= 0 ? 'À la radio' : 'Au téléphone'));
      s.appendChild(ligne);
      voixLocale(v, duree);
    } else bulle.textContent = texte(d.texte);
    s.classList.remove('cache');
    jouer(s, 'j-vibre', 600);
    var visible = Math.max(6000, duree + 2500);
    minuteur('sms', function () {
      s.classList.add('j-part');
      minuteur('sms-cache', function () { s.classList.add('cache'); s.classList.remove('j-part'); }, 340);
    }, visible);
  }
  
  function voixLocale(conteneur, dureeMs) {
    var barres = conteneur.querySelectorAll('i'), debut = Date.now();
    function tic() {
      if (!conteneur.parentNode) return;
      var t = Date.now() - debut;
      for (var k = 0; k < barres.length; k++) barres[k].style.height = (6 + Math.abs(Math.sin(t / 90 + k * 1.3)) * 16) + 'px';
      if (t < dureeMs) requestAnimationFrame(tic); else for (var j = 0; j < barres.length; j++) barres[j].style.height = '';
    }
    requestAnimationFrame(tic);
  }
  function alerte(d) {
    d = d || {};
    var a = $('alerte'), v = $('vignette'), flics = texte(d.genre, 'flics') !== 'tuyau', m = mots(!flics || !!d.police);
    annuler('alerte'); annuler('alerte-cache');
    vider(a);
    a.className = 'alerte' + (flics ? ' rouge-alerte' : ' acc-tuyau');
    var b = el('div', 'banniere ' + (flics ? 'rouge' : 'bleue'));
    var ico = el('span', 'ico'); ico.appendChild(svg(flics ? SVG_SIRENE : SVG_CAGOULE_BLEUE)); b.appendChild(ico);
    var tx = el('div', 'textes');
    tx.appendChild(el('h2', null, texte(d.titre)));
    if (texte(d.sous)) tx.appendChild(el('div', 'sous', texte(d.sous)));
    b.appendChild(tx);
    if (d.touches) {
      var act = el('div', 'actions-alerte');
      act.appendChild(bouton('btn-prim', 'E', m.jyVais));
      act.appendChild(bouton('btn-sec', 'R', m.pasMoi));
      b.appendChild(act);
    }
    a.appendChild(b);
    var puces = d.puces || [];
    if (puces.length) {
      var ligne = el('div', 'puces');
      for (var i = 0; i < puces.length && i < 4; i++) ligne.appendChild(pucePhrase(/\+\s?\d/.test(texte(puces[i])) ? 'or' : '', puces[i]));
      a.appendChild(ligne);
    }
    a.classList.remove('cache');
    jouer(a, 'j-tombe', 600);
    v.className = 'vignette-alerte' + (flics ? '' : ' bleue');
    v.classList.remove('cache');
    jouer(v, 'j-bat', 1500);
    minuteur('alerte', alerteCacher, flics ? 6000 : 12000);
  }
  function alerteCacher() {
    annuler('alerte');
    var a = $('alerte'), v = $('vignette');
    if (a.classList.contains('cache')) return;
    jouer(a, 'j-part', 400);
    minuteur('alerte-cache', function () { a.classList.add('cache'); a.classList.remove('j-part'); v.classList.add('cache'); }, 340);
  }

  
  function compter(cible, montant, dureeMs, auBout) {
    var debut = null;
    function pas(ts) {
      if (debut === null) debut = ts;
      var p = Math.min(1, (ts - debut) / dureeMs), e = 1 - Math.pow(1 - p, 3);     
      cible.textContent = plus(montant * e);
      if (p < 1 && cible.parentNode) requestAnimationFrame(pas); else { cible.textContent = plus(montant); if (auBout) auBout(); }
    }
    requestAnimationFrame(pas);
  }
  
  function pieces(x, y, n) {
    var conteneur = $('pieces');
    vider(conteneur);
    conteneur.style.left = x + 'px'; conteneur.style.top = y + 'px';
    n = n || 14;
    for (var k = 0; k < n; k++) {
      var p = el('span', 'piece' + (k % 2 ? ' p' : ''), '$');
      var angle = -Math.PI * (0.15 + 0.7 * (k / n)), portee = 260 + Math.random() * 240;
      p.style.setProperty('--dx', Math.round(Math.cos(angle) * portee) + 'px');
      p.style.setProperty('--dy', Math.round(Math.sin(angle) * portee) + 'px');
      p.style.setProperty('--rot', Math.round(-120 + Math.random() * 240) + 'deg');
      p.style.animationDelay = (k * 35) + 'ms';
      conteneur.appendChild(p);
    }
    minuteur('pieces', function () { vider(conteneur); }, 1300 + n * 35 + 100);
  }
  function partageLibelle(n) { return n === 2 ? 'À deux' : n === 3 ? 'À trois' : 'À ' + n; }
  function fin(d) {
    d = d || {};
    var f = $('fin'), police = !!d.police, m = mots(police), reussie = d.reussie !== false, taille = Math.min(3, Math.max(1, nombre(d.taille) || 1));
    annulerPrefixe('fin'); annuler('pieces');
    vider(f); vider($('pieces'));
    f.className = 'fin ardoise ' + (reussie ? classeAccent(taille, police) : 'ratee');
    var autres = (d.autres || []).map(function (n) { return texte(n); });
    if (reussie) {
      var bandeau = el('div', 'bandeau' + ((m.coupReussi + texte(d.titre)).length > 28 ? ' long' : ''));
      if (police) bandeau.appendChild(svg(SVG_CAGOULE)); else bandeau.appendChild(pers(taille));
      bandeau.appendChild(el('span', null, m.coupReussi + ' · ' + texte(d.titre)));
      f.appendChild(bandeau);
      var ligne = el('div', 'ligne-montant');
      var montant = el('div', 'argent gros-montant' + (nombre(d.montant) >= 1000000 ? ' long' : ''), plus(0));
      ligne.appendChild(montant);
      var tampon = null;
      if (nombre(d.prime) > 0) { tampon = tamponPrime(true); ligne.appendChild(tampon); }
      f.appendChild(ligne);
      var sous = m.dejaSurToi;
      if (autres.length === 1) sous += ' ' + autres[0] + m.aLaSienne;
      else if (autres.length > 1) sous += ' ' + autres.slice(0, -1).join(', ') + ' et ' + autres[autres.length - 1] + m.ontLaLeur;
      f.appendChild(el('div', 'sous-montant', sous));
      var detail = el('div', 'detail'), partage = nombre(d.partage);
      if (nombre(d.base) > 0) { var d1 = el('div', null, m.leCoup); d1.appendChild(el('b', null, argent(d.base))); detail.appendChild(d1); }
      if (nombre(d.prime) > 0) { var d2 = el('div', 'plus', m.laPrime); d2.appendChild(el('b', null, plus(d.prime))); detail.appendChild(d2); }
      if (partage > 1) { var d3 = el('div', null, partageLibelle(partage)); d3.appendChild(el('b', null, '÷ ' + partage)); detail.appendChild(d3); }
      if (texte(d.duree)) { var d4 = el('div', null, m.temps); d4.appendChild(el('b', null, texte(d.duree))); detail.appendChild(d4); }
      if (detail.firstChild) f.appendChild(detail);
    } else {
      f.appendChild(el('div', 'bandeau')).appendChild(el('span', null, m.pasCeCoup));
      f.appendChild(el('h1', null, m.rate));
      if (texte(d.raison)) f.appendChild(el('p', 'pourquoi', texte(d.raison)));
      var rien = el('div', 'rien-perdu');
      rien.appendChild(puce('', m.matos, m.aToi));
      rien.appendChild(puce('', m.tonArgent, m.intact));
      rien.appendChild(puce('', 'La Balance', m.enVeutPas));
      f.appendChild(rien);
    }
    var mot = null;
    if (texte(d.replique)) {
      mot = el('div', 'mot');
      var av = el('img', 'avatar avatar-petit'); av.alt = ''; poserImage(av, image('avatar')); mot.appendChild(av);
      mot.appendChild(el('span', 'bulle', '« ' + texte(d.replique) + ' »'));
      if (reussie) mot.style.opacity = '0';
      f.appendChild(mot);
    }
    var actions = el('div', 'actions');
    actions.appendChild(bouton(reussie ? 'btn-prim' : 'btn-sec', 'E', reussie ? m.uneAutre : m.uneAutreCourt));
    actions.appendChild(bouton('btn-sec', 'R', m.plusTard));
    f.appendChild(actions);
    f.classList.remove('cache');
    jouer(f, 'j-vient', 700);
    if (reussie) {
      
      minuteur('fin-compte', function () {
        son('compteur');
        jouer(montant, 'j-compteur', 600);
        compter(montant, nombre(d.montant), 1400, function () {
          son('kaching');
          var p = posDans(montant, $('calques'));
          pieces(p.x + montant.offsetWidth / 2, p.y + montant.offsetHeight / 2, 14);
          son('pieces');
          if (tampon) minuteur('fin-tampon', function () { jouer(tampon, 'j-tampon', 600); tampon.style.opacity = '1'; son('tampon_prime'); }, 250);
          if (mot) minuteur('fin-mot', function () { mot.style.opacity = ''; jouer(mot, 'j-mot', 500); }, 450);
        });
      }, 350);
    }
  }
  function finCacher() {
    annulerPrefixe('fin'); annuler('pieces');
    var f = $('fin');
    vider($('pieces'));
    if (f.classList.contains('cache')) return;
    jouer(f, 'j-part', 400);
    minuteur('fin-cache', function () { f.classList.add('cache'); f.classList.remove('j-part'); vider(f); }, 340);
  }
  function cacherTout() {
    suivi({ aucune: true });
    annuler('toast'); annuler('toast-cache'); $('toast').classList.add('cache');
    annuler('sms'); annuler('sms-cache'); $('sms').classList.add('cache');
    annuler('alerte'); annuler('alerte-cache'); $('alerte').classList.add('cache'); $('vignette').classList.add('cache');
    annulerPrefixe('fin'); annuler('pieces'); $('fin').classList.add('cache'); vider($('fin')); vider($('pieces'));
    sortir();
    $('conv').classList.add('cache');
    vider($('centre'));
  }

  
  function toucheCode(ev) {
    var c = ev.code || '';
    if (!c) {
      var k = ev.key || '';
      if (k === ' ') c = 'Space'; else if (k === 'Enter') c = 'Enter'; else if (/^[1-4]$/.test(k)) c = 'Digit' + k; else if (/^[a-z]$/i.test(k)) c = 'Key' + k.toUpperCase();
    }
    return c;
  }
  document.addEventListener('keydown', function (ev) {
    if (!convOuverte || ev.repeat) return;
    var c = toucheCode(ev), ecran = etat ? texte(etat.ecran, 'salut') : '';
    if (c === 'Space' || c === 'Enter' || c === 'NumpadEnter') { ev.preventDefault(); passer(); return; }
    if (sequence) return;
    if (c === 'KeyE') {
      ev.preventDefault();
      if (ecran === 'salut') { var r = (etat.reponses || [])[0]; if (r) { son('choix_clic'); lua(texte(r.a, 'ecouter'), r.v); } }
      else if (ecran === 'mission') { son('choix_clic'); lua('jyvais'); }
      else if (ecran === 'gang' && choixGang) { son('choix_clic'); lua('gang', choixGang); }
      return;
    }
    if (c === 'KeyR') {
      ev.preventDefault();
      if (ecran === 'mission' && etat.mission && nombre(etat.mission.autres) > 0) { son('choix_clic'); lua('autre'); }
      return;
    }
    var md = /^(Digit|Numpad)([1-4])$/.exec(c);
    if (md) {
      ev.preventDefault();
      var n = Number(md[2]);
      if (ecran === 'salut') { var rep = (etat.reponses || [])[n - 1]; if (rep) { son('choix_clic'); lua(texte(rep.a, 'ecouter'), rep.v); } }
      else if (ecran === 'gang') viserGangNumero(n);
    }
  });
  $('replique').addEventListener('click', function () { if (convOuverte) passer(); });

  
  K.recevoir = function (genre, d) {
    try {
      switch (genre) {
        case 'ouvrir': return ouvrir(d);
        case 'maj': return maj(d);
        case 'replique': return replique(d);
        case 'transformation': return transformation(d);
        case 'contrat': return contrat(d);
        case 'sortir': return sortir();
        case 'suivi': return suivi(d);
        case 'distance': return distance(d);
        case 'etapeFaite': return etapeFaite(d);
        case 'sms': return sms(d);
        case 'alerte': return alerte(d);
        case 'alerteCacher': return alerteCacher();
        case 'fin': return fin(d);
        case 'finCacher': return finCacher();
        case 'cacherTout': return cacherTout();
        default: if (window.console) console.log('KavenBalance : genre inconnu', genre);
      }
    } catch (err) {
      if (window.console) console.log('KavenBalance : erreur sur ' + genre + ' : ' + (err && err.message), err);
    }
  };
  K.etat = function () { return etat; };

  window.addEventListener('resize', function () { echelle(); signalerZone(); });
  precharger();
  poserImage($('avatar'), image('avatar'));
  echelle();
  
  
  (function direPret(n) {
    if (window.kaven && typeof window.kaven.action === 'function') { lua('pret'); return; }
    if (n < 300) setTimeout(function () { direPret(n + 1); }, 100);
  })(0);
})();


</script>
</body>
</html>
]==]

