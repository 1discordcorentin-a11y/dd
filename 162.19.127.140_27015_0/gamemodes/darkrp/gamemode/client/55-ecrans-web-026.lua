-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/55-ecrans-web-026.lua
KAVEN=KAVEN or {}
KAVEN.EcransWeb=KAVEN.EcransWeb or {}
KAVEN.EcransWeb[26]=[====[
 s = String(Math.abs(n)).replace(/\B(?=(\d{3})+(?!\d))/g, ' '); return (n < 0 ? '-' : '') + s; }
  function argent(n) { return nombre(n) + ' $'; }
  function signe(n) { n = Math.floor(Number(n) || 0); return (n > 0 ? '+' : n < 0 ? '−' : '') + nombre(Math.abs(n)) + ' $'; }
  function duree(min) { min = Math.max(0, Math.floor(Number(min) || 0)); var h = Math.floor(min / 60), m = min % 60; return h > 0 ? h + ' h ' + (m < 10 ? '0' : '') + m : m + ' min'; }
  function rang(r) { return r === 1 ? '1<sup>er</sup>' : r + '<sup>e</sup>'; }
  function initiale(nom) { var m = String(nom || '').match(/[A-Za-zÀ-ÿ0-9]/); return m ? m[0].toUpperCase() : '?'; }
  
  
  
  function court(n) {
    n = Math.floor(Number(n) || 0);
    var a = Math.abs(n);
    if (a < 1e6) return nombre(n) + ' $';
    var m = a / 1e6, t = m >= 100 ? String(Math.round(m)) : m >= 10 ? m.toFixed(1) : m.toFixed(2);
    return (n < 0 ? '-' : '') + t.replace('.', ',') + ' M$';
  }
  function signeCourt(n) { n = Math.floor(Number(n) || 0); return (n > 0 ? '+' : n < 0 ? '−' : '') + court(Math.abs(n)); }

  var PALIERS = {
    vip: { cle: 'vip', mot: 'VIP', badge: 'badge_vip' },
    plus: { cle: 'plus', mot: 'VIP+', badge: 'badge_plus' },
    elite: { cle: 'elite', mot: 'ÉLITE', badge: 'badge_elite' },
    legende: { cle: 'legende', mot: 'LÉGENDE', badge: 'badge_legende' },
    gold: { cle: 'gold', mot: 'GOLD', badge: 'badge_gold' },
    platine: { cle: 'platine', mot: 'PLATINE', badge: 'badge_platine' },
    black: { cle: 'black', mot: 'BLACK', badge: 'badge_black' }
  };

  
  var TABLEAUX = {
    fortune: { theme: 'or', mur: ['LES PLUS', 'RICHES'], titre: 'LES PLUS RICHES', sous: 'Argent sur toi + à la banque', emb: 'emb_fortune' },
    niveau: { theme: 'ciel', mur: ['MEILLEURS', 'NIVEAUX'], titre: 'LES MEILLEURS NIVEAUX', sous: 'L’XP monte quand tu joues', emb: 'emb_niveau' },
    vip: { theme: 'violet', mur: ['MEILLEURS', 'VIP'], titre: 'LES MEILLEURS VIP', sous: 'Les plus belles cartes de la ville', emb: 'emb_vip' },
    gains: { theme: 'lagon', mur: ['PLUS GROS', 'GAINS'], titre: 'LES PLUS GROS GAINS', sous: 'Ce que chacun a gagné depuis lundi', emb: 'emb_gains' },
    temps: { theme: 'saumon', mur: ['LES PLUS', 'ACTIFS'], titre: 'LES PLUS ACTIFS', sous: 'Temps de jeu depuis lundi', emb: 'emb_temps' },
    
    skins: { theme: 'or', mur: ['LES PLUS BEAUX SKINS DE LA VILLE'], titre: 'LES PLUS BEAUX SKINS', sous: 'Classés par la valeur de tous leurs skins', emb: 'emb_skins' }
  };

  

  
  
  var CAISSES = CONFIG.caisses || 'https://kavenrp.fr/caisses/';
  var PAL_SK = { S: '255,59,59', M: '255,209,102', L: '255,138,76', E: '183,140,242', R: '78,168,240', C: '143,169,176' };
  var COUL_SK = { S: '#FF3B3B', M: '#FFD166', L: '#FF8A4C', E: '#B78CF2', R: '#4EA8F0', C: '#8FA9B0' };
  var SEIZE = '100,0 127.6,33.5 170.7,29.3 166.5,72.4 200,100 166.5,127.6 170.7,170.7 127.6,166.5 100,200 72.4,166.5 29.3,170.7 33.5,127.6 0,100 33.5,72.4 29.3,29.3 72.4,33.5';
  var NOMS_SK = { S: ['Secret', 'Secrets'], M: ['Mythique', 'Mythiques'], L: ['Légendaire', 'Légendaires'], E: ['Épique', 'Épiques'] };
  
  function tuileSkin(k) {
    var id = k[0], p = k[1] || 'C', rgb = PAL_SK[p] || PAL_SK.C;
    var img = '<span class="om"></span><img src="' + esc(CAISSES + 'n/s/' + id + '.webp') + '" alt="">';
    if (p === 'M') return '<span class="sk M">' + img + '<span class="coin"><svg viewBox="0 0 200 200"><polygon points="' + SEIZE + '" fill="#3A2600"/></svg></span><span class="tr" style="background:#FFD166"></span></span>';
    if (p === 'S') return '<span class="sk S">' + img + '<span class="coin"><svg viewBox="0 0 200 200"><polygon points="' + SEIZE + '" fill="#4A0A0A"/></svg></span><span class="tr" style="background:#FF3B3B"></span></span>';
    return '<span class="sk" style="background:linear-gradient(180deg,rgba(' + rgb + ',0) 30%,rgba(' + rgb + ',.26) 100%),#12313B;border-color:rgba(' + rgb + ',.34)">' + img + '<span class="tr" style="background:' + COUL_SK[p] + '"></span></span>';
  }
  
  
  function comptesSkins(c, max) {
    var t = [];
    [['S', 3], ['M', 0], ['L', 1], ['E', 2]].forEach(function (q) { var p = q[0], n = (c || [])[q[1]] || 0; if (n && t.length < max) t.push('<b style="color:' + COUL_SK[p] + '">' + n + '</b> ' + NOMS_SK[p][n > 1 ? 1 : 0]); });
    return t.join(' · ');
  }
  
  function jetonsSkins(c, max) {
    var t = [];
    [['S', 3], ['M', 0], ['L', 1], ['E', 2]].forEach(function (q) {
      var p = q[0], n = (c || [])[q[1]] || 0, rgb = PAL_SK[p];
      if (!n || t.length >= max) return;
      var ico = p === 'M' ? '<svg viewBox="0 0 200 200"><polygon points="' + SEIZE + '" fill="#FFD166"/></svg>'
        : p === 'S' ? '<svg viewBox="0 0 200 200"><polygon points="100,8 188,84 100,192 12,84" fill="#FF3B3B"/></svg>'
        : '<i style="background:' + COUL_SK[p] + '"></i>';
      
      t.push('<span class="jt" style="color:' + (p === 'S' ? '#FFA092' : COUL_SK[p]) + ';background:rgba(' + rgb + ',.13);border-color:rgba(' + rgb + ',.45)">' + ico + '<b>' + n + '</b><small>' + NOMS_SK[p][n > 1 ? 1 : 0] + '</small></span>');
    });
    return t.join('');
  }
  
  function vedetteSkin(k) {
    if (!k) return '';
    var rgb = PAL_SK[k[1]] || PAL_SK.C;
    return '<div class="ved" style="background:radial-gradient(closest-side,rgba(' + rgb + ',.5),rgba(' + rgb + ',.12) 62%,transparent)"><img src="' + esc(CAISSES + 'n/s/' + k[0] + '.webp') + '" alt=""></div>';
  }
  
  function rangeeSkins(j) {
    var k = j.k || [], h = '<div class="rangee" data-total="' + Math.max(Number(j.q) || 0, k.length) + '">';
    for (var i = 0; i < k.length; i++) h += tuileSkin(k[i]);
    return h + '</div>';
  }

  function skinsMur(e, d) {
    var t = TABLEAUX.skins, liste = d.liste || [];
    var h = carte(e, 'mur skins theme-or') + embleme(t.emb)
      + '<div class="ruban"><div class="titre contour"><span>' + esc(t.mur[0]) + '</span></div>'
      + '<div class="info"><div class="direct"><i></i>EN DIRECT</div></div></div>';
    if (!liste.length) return h + '<div class="vide"><div class="fort">Personne pour l’instant</div><p>Ouvre une caisse à la borne : ton premier skin rare te met tout en haut.</p></div></div>';
    h += '<div class="liste">';
    for (var i = 0; i < liste.length && i < 5; i++) {
      var j = liste[i], r = j.r || i + 1, p = r <= 3;
      h += '<div class="ligne' + (p ? ' p p' + r : '') + (j.moi ? ' moi' : '') + '">' + (p ? medaille(r) : '<div class="rang">' + r + '</div>')
        + '<div class="qui"><div class="nom">' + esc(j.n) + '</div><div class="jetons">' + jetonsSkins(j.c, 3) + '</div></div>'
        + vedetteSkin((j.k || [])[0]) + '</div>';
    }
    return h + '</div></div>';
  }

  function skinsGrand(e, d) {
    var t = TABLEAUX.skins, liste = d.liste || [], m = d.moi;
    var info = 'TOP 8' + (d.total ? ' SUR ' + nombre(d.total) : '');
    var h = carte(e, 'grand skins theme-or') + embleme(t.emb)
      + '<div class="ruban"><div class="titre contour"><span>' + esc(t.titre) + '</span></div><div class="sous">' + esc(t.sous) + '</div>'
      + '<div class="info"><div class="direct"><i></i>EN DIRECT</div><div class="quoi">' + info + '</div></div></div>';
    h += '<div class="liste">';
    for (var i = 0; i < liste.length && i < 8; i++) {
      var j = liste[i], r = j.r || i + 1;
      h += '<div class="ligne' + (r <= 3 ? ' p' + r : '') + (j.moi ? ' moi' : '') + '"><div class="rang">' + r + '</div>'
        + '<div class="qui"><div class="nom">' + esc(j.n) + '</div><div class="cpt">' + comptesSkins(j.c, 1) + '</div></div>'
        + rangeeSkins(j) + '</div>';
    }
    if (liste.length < 8) h += '<div class="libre">' + (liste.length + 1) + '<sup>e</sup>&nbsp;place libre</div>';
    h += '</div>';
    
    if (!m || !m.r) {
      h += '<div class="toi"><div class="col"><div class="lab">TA PLACE</div><div class="txt">Pas encore classé : ton premier skin rare te fait entrer au classement.</div></div></div>';
    } else {
      var palier = m.mq && NOMS_SK[m.mq] ? NOMS_SK[m.mq][0] : null;
      var conseil = m.r === 1 ? 'Le plus bel arsenal de la ville, c’est le tien'
        : m.r <= 3 ? 'Sur le podium, bravo !'
        : palier && m.sv ? 'Encore un ' + palier + ' et tu passes ' + m.sv + '<sup>e</sup>'
        : 'Continue, tu remontes !';
      var detail = comptesSkins(m.c, 3) || (m.tt ? m.tt + (m.tt > 1 ? ' skins' : ' skin') + ', aucun rare' : '');
      h += '<div class="toi"><div class="r">' + rang(m.r) + '</div><div class="col"><div class="lab">TA PLACE</div><div class="txt">' + detail + '</div></div>'
        + '<div class="conseil">' + conseil + '</div></div>';
    }
    return h + '</div>';
  }

  

  
  
  
  function portrait(j) {
    return '<div class="portrait">' + (j && j.a ? '<img src="' + esc(j.a) + '" alt="">'
      : '<div class="ini">' + (j ? esc(initiale(j.n)) : '?') + '</div>') + '</div>';
  }
  function caseGain(cle, texte) {
    return '<div class="case">' + (I[cle] ? '<img src="' + I[cle] + '" alt="">' : '') + '<div class="t">' + esc(texte) + '</div></div>';
  }
  function statueMur(e, d) {
    var l = d.l || [], p1 = l[0], att = d.etat === 'attente', ferme = d.etat === 'fermee';
    var quand = d.quand || 'dimanche 21 h 30';
    var h = carte(e, 'mur statue');
    
    h += '<div class="col gauche"><div class="premier' + (p1 ? '' : ' libre') + '"><div class="rayons"></div>'
      + (I.st_couronne ? '<img class="couronne" src="' + I.st_couronne + '" alt="">' : '') + portrait(p1)
      + (p1 ? medaille(1) : '') + '<div class="infos">';
    if (p1) {
      h += '<div class="lab">' + (att ? 'IL A GAGNÉ' : 'EN TÊTE') + '</div>'
        + '<div class="nom n">' + esc(p1.n) + '</div>'
        + '<div class="pts"><b>' + nombre(p1.v) + '</b><span>POINTS</span></div>'
        + '<div class="tient">' + (att ? 'Sa statue se dévoile dans quelques minutes.' : 'S’il tient jusqu’à dimanche, <b>il gagne tout</b> !') + '</div>';
    } else {
      h += '<div class="lab">1<sup>re</sup> PLACE LIBRE</div><div class="nom n">À prendre</div>'
        + '<div class="pts"><b>' + nombre(d.pas || 50) + '</b><span>POINTS</span></div>'
        + '<div class="tient">suffisent pour la prendre. <b>Mise la première !</b></div>';
    }
    h += '</div></div><div class="suivants">';
    for (var i = 1; i <= 2; i++) {
      var j = l[i];
      h += j ? '<div class="p p' + (i + 1) + '">' + medaille(i + 1) + '<div class="bloc"><div class="nom">' + esc(j.n)
        + '</div><div class="val">' + nombre(j.v) + '<small>POINTS</small></div></div></div>'
        : '<div class="p libre">' + medaille(i + 1) + '<div class="bloc"><div class="nom">Place libre</div><div class="val">Prends-la</div></div></div>';
    }
    h += '</div></div>';
    
    h += '<div class="col milieu"><div class="halo"></div><div class="titre-st"><div class="t contour">LA STATUE D’OR</div>'
      + '<div class="s">L’ENCHÈRE DE LA SEMAINE</div></div>'
      + '<div class="ici"><div class="p">LE GAGNANT A</div><div class="f">SA STATUE ICI</div><div class="fl">▼</div></div></div>';
    
    h += '<div class="col droite"><div class="gains"><div class="lab">LE GAGNANT REÇOIT · <b>7 JOURS</b></div><div class="cases">'
      + caseGain('st_statue', 'Sa statue en or') + caseGain('st_voiture', d.voiture || 'Lamborghini d’Or')
      + caseGain('st_canon', d.canon || 'Canon à billets') + '</div></div><div class="appel">';
    var t1, t2;
    if (att) { t1 = 'BIENTÔT LA SUIVANTE'; t2 = 'Elle s’ouvre juste après le dévoilement'; }
    else if (ferme) { t1 = 'PROCHAINE ENCHÈRE'; t2 = 'Elle s’ouvre très bientôt'; }
    else if (p1) { t1 = 'PRENDS SA PLACE'; t2 = nombre(d.pas) + ' points pour passer devant'; }
    else { t1 = 'MISE LA PREMIÈRE'; t2 = nombre(d.pas || 50) + ' points et la 1re place est à toi'; }
    h += '<div class="bouton">' + (att || ferme ? '' : '<div class="touche">E</div>')
      + '<div class="tx"><div class="t1">' + t1 + '</div><div class="t2">' + esc(t2) + '</div></div></div>';
    if (!att && !ferme) {
      h += d.rdv ? '<div class="fin rdv"><div class="l">DERNIÈRES</div><div class="v">MINUTES</div></div>'
        : '<div class="fin"><div class="l">FIN DANS</div><div class="v">' + esc(d.reste || '') + '</div></div>';
    }
    return h + '</div></div></div>';
  }

  
  
  
  function statueDirect(e, d) {
    var f = window.EcransDirect && window.EcransDirect.statue;
    if (typeof f === 'function') {
      try { return f(e, d, window.EcransOutils); } catch (err) { if (window.console) console.log('KAVEN direct statue : ' + err); }
    }
    return statueMur(e, d);
  }

  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  

  
  
  var AF_FORMES = { gn_usp: 2.29, gn_ump: 1.96, gn_mp5sd: 3.00, gn_nova: 4.82, gn_famas: 2.72, gn_m4a4: 2.87, gn_fiveseven: 1.41,
    gn_aug: 2.49, gn_deagle: 1.98, gn_m4a1: 4.21, gign_usp: 2.65, gign_m4a1: 4.23, gign_m4a4: 2.89, gign_awp: 5.34,
    gign_fiveseven: 1.41, gign_m3: 4.12, gign_xm1014: 4.99, gign_mp5sd: 3.02 };
  
  
  
  
  var AF_UNITES = {
    gn: { nom: 'GENDARMERIE', matiere: 'Nacre, lapis et or gravé.', atouts: ['Une arme par grade', 'Se pose tout seul en service', 'À toi pour toujours'], bonus: 'de dégâts',
      fond: 'fond_gn', embleme: 'gn_ecusson', vedette: 'skin_gn_usp', boite: [624, 272], rangs: 2, largeur: 1232, ecart: 36, haut: 94 },
    gign: { nom: 'GIGN', matiere: 'Carbone, loup d’acier, œil de glace.', atouts: ['Pour les 4 spécialités', 'Se pose seul en service', 'À toi pour toujours'], bonus: 'de dégâts',
      fond: 'fond_gign', embleme: 'gign_loup', paires: true, seule: 'atout', largeur: 728, ecart: 30, haut: 81 }
  };
  var AF_COCHE = '<path d="M9 16.8l5 5L23.4 11" fill="none" stroke-width="4.6" stroke-linecap="round" stroke-linejoin="round"/>';
  var AF_TROIS = '<i></i><i></i><i></i>';

  
  function afListe(x) { return Object.prototype.toString.call(x) === '[object Array]' ? x : []; }
  
  function afKristal() {
    var f = [['100,8 40,62 78,74', '#B6F7EF'], ['100,8 78,74 122,74', '#74ECE1'], ['100,8 122,74 160,62', '#33BFB4'],
      ['40,62 78,74 78,166 40,178', '#5FE6D9'], ['78,74 122,74 122,166 78,166', '#2ED0C3'], ['122,74 160,62 160,178 122,166', '#159C93'],
      ['100,232 40,178 78,166', '#34CDC1'], ['100,232 78,166 122,166', '#1AA89E'], ['100,232 122,166 160,178', '#0E7F78']];
    var h = '<svg class="af-k" viewBox="0 0 200 240"><g transform="rotate(9 100 120)">'
      + '<polygon points="100,8 160,62 160,178 100,232 40,178 40,62" fill="#0A1F26" stroke="#0A1F26" stroke-width="14" stroke-linejoin="round"/>';
    f.forEach(function (p) { h += '<polygon points="' + p[0] + '" fill="' + p[1] + '"/>'; });
    return h + '<circle cx="100" cy="120" r="40" fill="#FFD166" stroke="#0A1F26" stroke-width="8"/><circle cx="94" cy="114" r="20" fill="#FFECAA"/></g></svg>';
  }
  
  function afCoche(classe) { return '<svg class="' + classe + '" viewBox="0 0 32 32"><circle cx="16" cy="16" r="15"/>' + AF_COCHE + '</svg>'; }
  
  function afEclat(t, x, y) {
    return '<svg class="af-eclat" viewBox="0 0 32 32" style="width:' + t + 'px;height:' + t + 'px;left:' + x + '%;top:' + y + '%;margin:' + (-t / 2) + 'px 0 0 ' + (-t / 2) + 'px">'
      + '<path d="M16 0C17 10 22 15 32 16C22 17 17 22 16 32C15 22 10 17 0 16C10 15 15 10 16 0Z" fill="#FFFBEA"/></svg>';
  }
  
  function afAToi(rond) {
    return '<span class="af-atoi' + (rond ? ' af-rond' : '') + '"><svg viewBox="0 0 32 32">' + AF_COCHE.replace('fill="none"', 'fill="none" stroke="currentColor"') + '</svg>' + (rond ? '' : 'À TOI') + '</span>';
  }
  
  function afRang(armes, largeur, ecart, haut) {
    var s = 0;
    armes.forEach(function (a) { s += a.f; });
    return { armes: armes, h: Math.floor(Math.min(haut, (largeur - ecart * (armes.length - 1)) / s)) };
  }
  
  
  function afRangees(armes, n, largeur, ecart, haut) {
    var mieux = null;
    n = Math.max(1, Math.min(n, armes.length));
    function essayer(debut, reste, coupe) {
      if (reste === 1) {
        var c = coupe.concat([armes.slice(debut)]), pire = 0;
        c.forEach(function (r) { var s = 0; r.forEach(function (a) { s += a.f; }); if (s > pire) pire = s; });
        if (!mieux || pire < mieux.pire) mieux = { pire: pire, rangs: c };
        return;
      }
      for (var i = debut + 1; i <= armes.length - reste + 1; i++) essayer(i, reste - 1, coupe.concat([armes.slice(debut, i)]));
    }
    if (armes.length) essayer(0, n, []);
    return (mieux ? mieux.rangs : []).map(function (r) { return afRang(r, largeur, ecart, haut); });
  }
  
  
  function afPaires(armes, largeur, ecart, haut) {
    var t = armes.slice().sort(function (x, y) { return y.f - x.f; }), rangs = [];
    for (var i = 0; i < Math.ceil(t.length / 2); i++) {
      rangs.push(afRang(i === t.length - 1 - i ? [t[i]] : [t[i], t[t.length - 1 - i]], largeur, ecart, haut));
    }
    return rangs;
  }
  function afficheMur(e, d) {
    d = d || {};
    var gign = d.unite === 'gign', U = AF_UNITES[gign ? 'gign' : 'gn'], p = d.prix || {};
    var a = {}, armes = [], vedette = null, n = 0;
    afListe(d.a).forEach(function (id) { a[id] = true; });
    afListe(d.skins).forEach(function (s) {
      var cle = 'sk_' + String(s.id).replace(/^skin_/, '');
      if (!I[cle]) return;
      var arme = { img: I[cle], f: AF_FORMES[cle.slice(3)] || 3, a: !!a[s.id] };
      if (arme.a) n++;
      if (U.vedette && s.id === U.vedette) vedette = arme; else armes.push(arme);
    });
    var total = armes.length + (vedette ? 1 : 0), complet = total > 0 && n >= total;
    var h = '<div class="affiche ' + (gign ? 'af-gign' : 'af-gn') + '" style="width:' + e.l + 'px;height:' + e.h + 'px">'
      + (I[U.fond] ? '<img class="af-fond" src="' + I[U.fond] + '" alt="">' : '') + '<div class="af-voile"></div>';

    
    h += '<div class="af-scene">';
    if (vedette) {
      var vl = Math.round(Math.min(U.boite[0], U.boite[1] * vedette.f)), vh = Math.round(vl / vedette.f);
      h += '<div class="af-lueur"></div><div class="af-vedette" style="width:' + vl + 'px;height:' + vh + 'px;right:0;top:' + Math.round((U.boite[1] - vh) / 2 + 14) + 'px">'
        + '<img src="' + vedette.img + '" alt="">' + afEclat(22, 44, 6) + afEclat(30, 97, 3) + afEclat(18, 86.5, 96) + (vedette.a && !complet ? afAToi() : '') + '</div>';
    }
    h += (I[U.embleme] ? '<img class="af-embleme" src="' + I[U.embleme] + '" alt="">' : '') + '</div>';

    
    h += '<div class="af-tete"><div class="af-sur">' + (gign ? '' : '<span class="af-drapeau">' + AF_TROIS + '</span>') + 'COLLECTION</div>'
      + '<div class="af-nom af-cerne">' + U.nom + (gign ? '<span class="af-barres">' + AF_TROIS + '</span>' : '') + '</div>'
      + '<div class="af-matiere">' + U.matiere + '</div></div><div class="af-atouts">';
    
    
    
    var atouts = U.atouts.slice(0), bonus = Number(d.bonus) || 0;
    if (bonus > 0) atouts[0] = '<b>+' + nombre(bonus) + '&nbsp;%</b><span>&nbsp;' + U.bonus + '</span>';   
    atouts.forEach(function (t) { h += '<div class="af-atout">' + afCoche('af-coche') + t + '</div>'; });
    
    var seule = p.skin > 0 && !complet;
    if (seule && U.seule === 'atout') h += '<div class="af-atout">' + afCoche('af-coche') + 'Une arme seule :' + afKristal() + '<b>' + nombre(p.skin) + '</b></div>';
    h += '</div>';

    
    h += '<div class="af-rayons">';
    (U.paires ? afPaires(armes, U.largeur, U.ecart, U.haut) : afRangees(armes, U.rangs, U.largeur, U.ecart, U.haut)).forEach(function (r) {
      h += '<div class="af-rang" style="height:' + r.h + 'px">';
      r.armes.forEach(function (x) {
        var l = Math.round(r.h * x.f);
        h += '<div class="af-arme" style="width:' + l + 'px;height:' + r.h + 'px"><img src="' + x.img + '" alt="">' + (x.a && !complet ? afAToi(l < 210) : '') + '</div>';
      });
      h += '</div>';
    });
    h += '</div>';

    
    h += '<div class="af-appel">';
    if (complet) {
      h += '<div class="af-offre af-fait">' + afCoche('af-sceau') + '<div><div class="af-complet"><span>COLLECTION</span> <span>COMPLÈTE</span></div>'
        + '<div class="af-seule">Les ' + total + ' skins sont à toi.</div></div></div>';
    } else if (p.collection > 0) {
      h += '<div class="af-offre"><div class="af-prix"><span class="af-net">' + afKristal() + '<b>' + nombre(p.collection) + '</b></span><span class="af-avant">'
        + (p.barre > p.collection ? '<s>' + nombre(p.barre) + '</s>' : '') + (p.remise > 0 ? '<i>−' + nombre(p.remise) + '&nbsp;%</i>' : '') + '</span></div>'
        + (seule && U.seule !== 'atout' ? '<div class="af-seule">ou une arme seule, dès' + afKristal() + '<b>' + nombre(p.skin) + '</b></div>' : '') + '</div>';
    } else {
      h += '<div class="af-offre"></div>';
    }
    
    var touche = String(d.touche || 'E').replace(/_/g, ' ').slice(0, 9), longue = touche.length > 1;
    h += '<div class="af-bouton' + (longue ? ' af-long' : '') + '"><span class="af-touche"' + (longue ? ' style="font-size:' + (touche.length <= 3 ? 28 : touche.length <= 6 ? 21 : 16) + 'px"' : '') + '>'
      + esc(touche) + '</span><span class="af-voir">VOIR LA COLLECTION</span></div></div>';
    return h + '<div class="af-cadre"></div></div>';
  }

  function carte(e, classes) {
    return '<div class="carte ' + classes + '" style="left:' + e.marge + 'px;top:' + e.marge + 'px;width:' + (e.l - e.marge * 2) + 'px;height:' + (e.h - e.marge * 2) + 'px">';
  }
  function embleme(cle) { return '<div class="embleme">' + (I[cle] ? '<img src="' + I[cle] + '" alt="">' : '<div class="rond"></div>') + '</div>'; }
  function medaille(r) {
    var img = I['medaille' + r];
    if (img) return '<div class="medaille"><img src="' + img + '" alt=""></div>';
    return '<div class="medaille m' + r + '"><div class="etoile etoile16 e1"></div><div class="etoile etoile16 e2"></div><div class="chiffre">' + r + '</div></div>';
  }
  function palier(p) {
    var t = PALIERS[p] || PALIERS.vip;
    return '<div class="pal ' + t.cle + '">' + (I[t.badge] ? '<img src="' + I[t.badge] + '" alt="">' : '') + '<span>' + t.mot + '</span></div>';
  }
  function icones(mods, max) {
    
    
    mods = (mods || []).filter(function (m) { return String(m).indexOf('carte_') !== 0; });
    if (!mods.length) return '';
    var n = mods.length > max ? max - 1 : mods.length, h = '<div class="mods">';
    for (var i = 0; i < n; i++) h += '<div class="ic"><img src="' + esc(ICONES + mods[i] + '.webp') + '" alt=""></div>';
    if (mods.length > n) h += '<div class="plus">+' + (mods.length - n) + '</div>';
    return h + '</div>';
  }
  function tendance(j) {
    if (j.t === 0) return '<span class="tend neuf">★</span>';
    if (!j.t || j.t === j.r) return '';
    return j.t > j.r ? '<span class="tend monte">▲ ' + (j.t - j.r) + '</span>' : '<span class="tend descend">▼ ' + (j.r - j.t) + '</span>';
  }

  

  function valeurMur(type, j) {
    if (type === 'fortune') return court(j.v);
    if (type === 'gains') return signeCourt(j.v);
    if (type === 'temps') return duree(j.v);
    if (type === 'niveau') return 'Niveau ' + nombre(j.v);
    return '';
  }

  function classementMur(e, d) {
    var t = TABLEAUX[e.type], liste = d.liste || [];
    var h = carte(e, 'mur theme-' + t.theme) + embleme(t.emb)
      + '<div class="ruban"><div class="titre contour"><span>' + esc(t.mur[0]) + '</span><span>' + esc(t.mur[1]) + '</span></div></div>';
    if (!liste.length) {
      if (e.type === 'vip') return h + '<div class="vide"><div class="fort">Aucune carte pour l’instant</div><p>La 1<sup>re</sup> place t’attend.</p><div class="cta">kavenrp.fr/boutique</div></div></div>';
      return h + '<div class="vide"><div class="fort">Personne pour l’instant</div><p>La 1<sup>re</sup> place est libre.</p></div></div>';
    }
    h += '<div class="liste">';
    for (var i = 0; i < liste.length && i < 5; i++) {
      var j = liste[i], r = j.r || i + 1, p = r <= 3;
      h += '<div class="ligne' + (p ? ' p p' + r : '') + (j.moi ? ' moi' : '') + '">' + (p ? medaille(r) : '<div class="rang">' + r + '</div>')
        + '<div class="bloc"><div class="nom">' + esc(j.n) + '</div>'
        + (e.type === 'vip' ? palier(j.p) : '<div class="val">' + valeurMur(e.type, j) + '</div>') + '</div></div>';
    }
    return h + '</div></div>';
  }

  

  function valeurGrand(type, j) {
    if (type === 'fortune') return argent(j.v);
    if (type === 'gains') return signe(j.v);
    if (type === 'temps') return duree(j.v);
    if (type === 'niveau') return 'Niveau ' + nombre(j.v);
    return '';
  }

  function podiumGrand(type, j, i) {
    var r = Math.min(j.r || i + 1, 3);
    var h = '<div class="pod p' + r + (j.moi ? ' moi' : '') + '">' + medaille(r) + '<div class="bloc">';
    if (type === 'vip') {
      h += '<div class="haut"><div class="nom">' + esc(j.n) + '</div>' + palier(j.p) + '</div>' + icones(j.m, 7);
    } else {
      h += '<div class="haut"><div class="nom">' + esc(j.n) + '</div>' + tendance(j) + '</div><div class="val">' + valeurGrand(type, j) + '</div>';
      if (type === 'niveau') h += '<div class="xp"><i style="width:' + (Math.max(0, Math.min(1, Number(j.x) || 0)) * 100).toFixed(1) + '%"></i></div>';
    }
    return h + '</div></div>';
  }

  function ligneGrand(type, j, i) {
    var h = '<div class="ligne' + (j.moi ? ' moi' : '') + '"><div class="rang">' + (j.r || i + 1) + '</div>';
    if (type === 'vip') return h + '<div class="bloc"><div class="nom">' + esc(j.n) + '</div>' + palier(j.p) + '</div>' + icones(j.m, 5) + '</div>';
    return h + '<div class="nom">' + esc(j.n) + '</div>' + tendance(j) + '<div class="val">' + valeurGrand(type, j) + '</div></div>';
  }

  function piedGrand(type, d) {
    var m = d.moi;
    if (type === 'vip') {
      if (m && m.r) return '<div class="toi"><div class="r">' + rang(m.r) + '</div><div class="col"><div class="lab">TA CARTE</div><div class="txt">'
        + (m.r <= 3 ? 'Sur le podium des cartes !' : 'Merci de faire vivre KAVEN !') + '</div></div>' + (m.p ? palier(m.p) : '') + '</div>';
      return '<div class="toi"><div class="col"><div class="lab">PAS ENCORE DE CARTE ?</div><div class="txt">Prends la tienne : ton nom s’affiche ici.</div></div><div class="cta">kavenrp.fr/boutique</div></div>';
    }
    if (!m || !m.r) return '<div class="toi"><div class="col"><div class="lab">TA PLACE</div><div class="txt">' + esc(d.invite || 'Joue pour entrer au classement !') + '</div></div></div>';
    var txt;
    if (m.r <= 3) txt = 'Sur le podium, bravo !';
    else if (m.r <= 10) txt = 'Dans le top 10 !';
    else if (m.e) txt = 'Encore ' + (type === 'temps' ? duree(m.e) : argent(m.e)) + ' pour passer ' + (m.r - 1) + '<sup>e</sup>';
    else txt = 'Continue, tu remontes !';
    return '<div class="toi"><div class="r">' + rang(m.r) + '</div><div class="col"><div class="lab">TA PLACE</div><div class="txt">' + txt + '</div></div>'
      + '<div class="val">' + valeurGrand(type, m) + '</div></div>';
  }

  function classementGrand(e, d) {
    var t = TABLEAUX[e.type], liste = d.liste || [], vip = e.type === 'vip';
    var info = d.etiquette ? esc(d.etiquette) : 'TOP 10' + (d.total ? ' SUR ' + nombre(d.total) : '');
    var h = carte(e, 'grand theme-' + t.theme + (vip ? ' vipg' : '')) + embleme(t.emb)
      + '<div class="ruban"><div class="titre contour"><span>' + esc(t.titre) + '</span></div><div class="sous">' + esc(t.sous) + '</div>'
      + '<div class="info"><div class="direct"><i></i>EN DIRECT</div><div class="quoi">' + info + '</div></div></div>';
    if (!liste.length) {
      if (vip) return h + '<div class="vide"><div class="fort">Aucune carte pour l’instant</div><p>La première carte de la ville prend la 1<sup>re</sup> place.</p>'
        + '<div class="icones"><div><img src="' + ICONES + 'carte_black.webp" alt=""></div><div><img src="' + ICONES + 'carte_platine.webp" alt=""></div><div><img src="' + ICONES + 'carte_gold.webp" alt=""></div></div>'
        + '<div class="cta">kavenrp.fr/boutique</div></div></div>';
      return h + '<div class="vide"><div class="fort">Personne pour l’instant</div><p>La 1<sup>re</sup> place est libre : à toi de la prendre.</p></div>' + piedGrand(e.type, d) + '</div>';
    }
    var max = vip ? 7 : 10;
    h += '<div class="podium">';
    for (var i = 0; i < liste.length && i < 3; i++) h += podiumGrand(e.type, liste[i], i);
    
    if (liste.length < 3) h += '<div class="libre">' + (liste.length + 1) + '<sup>e</sup>&nbsp;place libre</div>';
    h += '</div><div class="reste">';
    for (var k = 3; k < liste.length && k < max; k++) h += ligneGrand(e.type, liste[k], k);
    if (liste.length >= 3 && liste.length < max) h += '<div class="libre">' + (liste.length + 1) + '<sup>e</sup>&nbsp;place libre</div>';
    return h + '</div>' + piedGrand(e.type, d) + '</div>';
  }

  

  function avatar(a, n) {
    return '<div class="av">' + (a ? '<img src="' + esc(a) + '" alt="">' : '<div class="ini">' + esc(initiale(n)) + '</div>') + '</div>';
  }

  function maire(d, grand) {
    var m = d.maire, h = '<div class="maire">';
    if (m) {
      h += avatar(m.a, m.n) + '<div class="qui"><div class="lab">MAIRE DE LA VILLE</div><div class="n">' + esc(m.n) + '</div>'
        + (grand && m.depuis ? '<div class="dep">' + esc(m.depuis) + '</div>' : '') + '</div>'
        + '<div class="regime ' + (d.regime === 2 ? 'dicta' : 'demo') + '">' + (d.regime === 2 ? 'DICTATURE' : 'DÉMOCRATIE') + '</div>';
    } else {
      h += '<div class="av"><div class="ini">?</div></div><div class="qui"><div class="lab">MAIRE DE LA VILLE</div><div class="n">Poste libre</div>'
        + (grand ? '<div class="dep">Présente-toi : tape /candidat</div>' : '') + '</div><div class="regime aucun">ÉLECTION</div>';
    }
    if (grand) h += '<div class="note">Une loi abusive est annulée par le staff.<br><b>/candidat</b> pour devenir maire.</div>';
    return h + '</div>';
  }

  function listeLois(d) {
    var lois = d.lois || [];
    if (!lois.length) return '<div class="rien">Aucune loi pour l’instant</div>';
    var h = '<ol>';
    lois.forEach(function (t, i) { h += '<li' + (d.neuve === i + 1 ? ' class="neuve"' : '') + '><span class="num">' + (i + 1) + '</span><span class="t">' + esc(t) + '</span></li>'; });
    return h + '</ol>';
  }

  function lois(e, d) {
    if (e.mode === 'grand') {
      var n = (d.lois || []).length;
      return carte(e, 'grand lois theme-or') + embleme('emb_lois')
        + '<div class="ruban"><div class="titre contour"><span>LOIS DE LA VILLE</span></div><div class="sous">Elles s’appliquent à tout le monde</div>'
        + '<div class="info"><div class="direct"><i></i>EN DIRECT</div><div class="quoi">' + (n ? nombre(n) + (n > 1 ? ' LOIS EN VIGUEUR' : ' LOI EN VIGUEUR') : 'AUCUNE LOI') + '</div></div></div>'
        + maire(d, true) + '<div class="corps" data-min="20" data-max="38">' + listeLois(d) + '</div></div>';
    }
    
    
    
    var large = e.l / e.h > 1.6;
    return carte(e, 'mur lois theme-or' + (large ? ' large' : '')) + embleme('emb_lois')
      + '<div class="ruban"><div class="titre contour"><span>LOIS DE LA VILLE</span></div></div>'
      + maire(d, false) + '<div class="corps" data-min="' + (large ? 34 : 28) + '" data-max="' + (large ? 50 : 48) + '">' + listeLois(d) + '</div></div>';
  }

  

  function panneau(e, d) {
    if (d.enseigne) {
      return '<div class="enseigne" style="left:0;top:0;width:' + e.l + 'px;height:' + e.h + 'px">'
        + '<div class="mot">' + esc(d.gauche || '') + '</div>'
        + '<div class="rond">' + (I.logo ? '<img src="' + I.logo + '" alt="">' : '') + '</div>'
        + '<div class="mot">' + esc(d.droite || '') + '</div></div>';
    }
    var h = '<div class="panneau" style="left:0;top:0;width:' + e.l + 'px;height:' + e.h + 'px">';
    if (I.logo) h += '<img class="logo" src="' + I.logo + '" alt="">';
    h += '<div class="mots"><div class="gros cerne">' + esc(d.titre || '') + '</div>';
    if (d.sous) h += '<div class="petit">' + esc(d.sous) + '</div>';
    h += '</div>';
    if (I.logo && d.symetrique) h += '<img class="logo" src="' + I.logo + '" alt="" style="transform:rotate(6deg)">';
    return h + '</div>';
  }

  

  
  
  ]====]

