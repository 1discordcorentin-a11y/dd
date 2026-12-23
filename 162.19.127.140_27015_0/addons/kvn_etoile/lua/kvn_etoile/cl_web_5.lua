-- oink.industries
-- lua source: addons/kvn_etoile/lua/kvn_etoile/cl_web_5.lua


KvnEtoile.Web = KvnEtoile.Web or {}
KvnEtoile.Web[5] = [=[
"round"/><path d="M14 44c0-10 8-16 18-16h36c10 0 18 6 18 16l4 34c0 10-8 16-18 16H28c-10 0-18-6-18-16z"/>',
    otage: '<circle cx="50" cy="24" r="16"/><path d="M18 92c0-24 12-40 32-40s32 16 32 40z"/>',
    masque: '<path d="M50 6c22 0 38 14 40 36 2 26-12 44-40 54C22 86 8 68 10 42 12 20 28 6 50 6zM22 46c6 8 18 8 24 0-6-8-18-8-24 0zm32 0c6 8 18 8 24 0-6-8-18-8-24 0z" fill-rule="evenodd"/>',
    charge: '<rect x="14" y="34" width="72" height="50" rx="9"/><path d="M50 34V18c0-8 12-10 16-4" fill="none" stroke="currentColor" stroke-width="7" stroke-linecap="round"/><circle cx="70" cy="10" r="6"/>',
    camera: '<rect x="8" y="30" width="56" height="40" rx="9"/><path d="M64 44l26-14v40L64 56z"/>',
    radio: '<rect x="16" y="34" width="68" height="56" rx="11"/><path d="M30 34L70 8" fill="none" stroke="currentColor" stroke-width="8" stroke-linecap="round"/><circle cx="38" cy="62" r="12" fill="#07111B"/><path d="M60 54h16M60 68h16" stroke="#07111B" stroke-width="7" stroke-linecap="round"/>',
    cadenas: '<path d="M30 44V30a20 20 0 0140 0v14" fill="none" stroke="currentColor" stroke-width="11" stroke-linecap="round"/><rect x="16" y="44" width="68" height="48" rx="11"/>',
    flamme: '<path d="M52 4c6 18 28 30 28 56a30 30 0 01-60 0c0-12 6-20 12-26 2 8 6 12 10 12C40 30 44 16 52 4z"/>',
    horloge: '<circle cx="50" cy="50" r="38" fill="none" stroke="currentColor" stroke-width="11"/><path d="M50 28v24l16 10" fill="none" stroke="currentColor" stroke-width="10" stroke-linecap="round" stroke-linejoin="round"/>',
    gps: '<path d="M50 4C30 4 16 18 16 38c0 24 34 58 34 58s34-34 34-58C84 18 70 4 50 4zm0 48a15 15 0 110-30 15 15 0 010 30z" fill-rule="evenodd"/>',
    couronne: '<path d="M10 78V30l22 20L50 16l18 34 22-20v48z"/>'
  };
  E.picto = function (nom, classe) {
    return '<svg class="et-picto' + (classe ? ' ' + classe : '') + '" viewBox="0 0 100 100" aria-hidden="true" fill="currentColor">' + (P[nom] || '') + '</svg>';
  };

  
  
  E.MASQUES = {
    pique:   { n: 1, nom: 'As de pique',     rang: 'A', signe: 'pique',   c1: '#565F78', c2: '#232836', c3: '#0B0E15', cs: '#F7F3EA', ct: '#1E222C' },
    coeur:   { n: 2, nom: 'Roi de cœur',     rang: 'R', signe: 'coeur',   c1: '#FF7E88', c2: '#D63B48', c3: '#7C1622', cs: '#FFE29A', ct: '#D63B48' },
    carreau: { n: 3, nom: 'Dame de carreau', rang: 'D', signe: 'carreau', c1: '#FFB3A6', c2: '#F06A5A', c3: '#A3382C', cs: '#FFF6E8', ct: '#E4523F' },
    trefle:  { n: 4, nom: 'Valet de trèfle', rang: 'V', signe: 'trefle',  c1: '#7BF0B4', c2: '#22C978', c3: '#0E7A45', cs: '#F7F3EA', ct: '#149A58' },
    joker:   { n: 5, nom: 'Joker',           rang: 'J', signe: 'joker',   c1: '#DCC6FF', c2: '#B78CF2', c3: '#5E3BA8', cs: '#FFD166', ct: '#8A5FD6' },
    de:      { n: 6, nom: 'Le Dé',           rang: '6', signe: 'de',      c1: '#FFF0BF', c2: '#FFD166', c3: '#B97E12', cs: '#07111B', ct: '#C98A12' }
  };
  E.ORDRE_MASQUES = ['pique', 'coeur', 'carreau', 'trefle', 'joker', 'de'];

  
  
  
  
  E.IMAGES_MASQUES = {};
  E.images = function (base) {
    E.IMAGES_MASQUES = {};
    if (base === null) return;
    for (var i = 0; i < E.ORDRE_MASQUES.length; i++) E.IMAGES_MASQUES[E.ORDRE_MASQUES[i]] = (base || 'images/') + 'masques/' + E.ORDRE_MASQUES[i] + '.png';
  };
  E.images();
  E.masque = function (id) {
    var m = E.MASQUES[id] || E.MASQUES.pique, g = 'etg-' + id;
    if (E.IMAGES_MASQUES[id]) return '<img class="et-masque" src="' + E.IMAGES_MASQUES[id] + '" alt="">';
    var signe = '', plus = '';
    var forme = 'M100 10C142 10 176 38 180 84c3 34-8 66-24 94-12 22-30 44-56 52-26-8-44-30-56-52C28 150 17 118 20 84 24 38 58 10 100 10z';
    if (id === 'coeur') {
      signe = '<path d="M70 66V38l14 13 16-22 16 22 14-13v28z" fill="#FFD166" stroke="#07111B" stroke-width="5" stroke-linejoin="round"/>' +
        '<g transform="translate(34 136) scale(.2)" fill="#FFE29A" stroke="#07111B" stroke-width="16">' + P.coeur + '</g>';
    } else if (id === 'de') {
      signe = '<g transform="translate(100 46) rotate(-10) translate(-27 -27) scale(.54)" fill="#F7F3EA" stroke="#07111B" stroke-width="8">' + P.de + '</g>';
      plus = '<g fill="#07111B"><circle cx="46" cy="138" r="7"/><circle cx="60" cy="160" r="7"/><circle cx="154" cy="138" r="7"/><circle cx="140" cy="160" r="7"/></g>';
    } else {
      signe = '<g transform="translate(72 22) scale(.56)" fill="' + m.cs + '" stroke="#07111B" stroke-width="7" stroke-linejoin="round">' + P[m.signe] + '</g>';
    }
    if (id === 'carreau') {
      plus = '<g fill="none" stroke="#07111B" stroke-width="5" stroke-linecap="round"><path d="M40 94l-12-8M36 102l-14-2M160 94l12-8M164 102l14-2"/></g>' +
        '<g transform="translate(128 118) scale(.16)" fill="#FFF6E8" stroke="#07111B" stroke-width="18">' + P.carreau + '</g>';
    } else if (id === 'trefle') {
      plus = '<path d="M22 118c26 12 130 12 156 0l-4 22c-30 12-118 12-148 0z" fill="#0E7A45" opacity=".55"/>';
    } else if (id === 'joker') {
      plus = '<path d="M100 10c42 0 76 28 80 74 3 34-8 66-24 94-12 22-30 44-56 52z" fill="#3A2470" opacity=".62"/>' +
        '<path d="M66 68l12 30-12 34-12-34zM134 68l12 30-12 34-12-34z" fill="#07111B" opacity=".5"/>' +
        '<path d="M58 176c26 26 58 26 84 0-26 12-58 12-84 0z" fill="#07111B"/>';
    } else if (id === 'pique') {
      plus = '<path d="M30 128c10 26 20 44 34 62M170 128c-10 26-20 44-34 62" fill="none" stroke="#F7F3EA" stroke-width="4" stroke-linecap="round" opacity=".5"/>';
    }
    return '<svg class="et-masque" viewBox="0 0 200 240" aria-hidden="true">' +
      '<path d="' + forme + '" fill="url(#' + g + ')" stroke="#07111B" stroke-width="7" stroke-linejoin="round"/>' +
      (id === 'joker' ? plus : '') +
      '<path d="' + forme + '" fill="url(#etg-ombre)"/>' +
      (id === 'joker' ? '' : plus) +
      '<path d="M100 104l-9 44q9 8 18 0z" fill="#fff" opacity=".13"/>' +
      '<path d="M38 88c16-13 42-13 56 0M162 88c-16-13-42-13-56 0" fill="none" stroke="#07111B" stroke-width="5" stroke-linecap="round" opacity=".55"/>' +
      '<path d="M44 100c12-14 34-14 46-2-8 14-32 16-46 2zM156 100c-12-14-34-14-46-2 8 14 32 16 46 2z" fill="#07111B"/>' +
      '<path d="M52 98c9-8 22-8 30-2M148 98c-9-8-22-8-30-2" fill="none" stroke="#fff" stroke-width="2.5" stroke-linecap="round" opacity=".28"/>' +
      (id === 'joker' ? '' : '<path d="M88 188v14M100 190v16M112 188v14" fill="none" stroke="#07111B" stroke-width="6" stroke-linecap="round" opacity=".7"/>') +
      signe +
      '<path d="M50 40c18-18 52-24 80-16-26 0-50 8-66 24z" fill="#fff" opacity=".34"/>' +
      '<path d="M28 92c0-10 2-20 6-28" fill="none" stroke="#fff" stroke-width="5" stroke-linecap="round" opacity=".3"/>' +
      '</svg>';
  };

  
  
  E.carte = function (id, o) {
    o = o || {};
    var m = E.MASQUES[id] || E.MASQUES.pique, h = o.taille || 210;
    var cl = 'et-carte et-m-' + id + (o.mini ? ' et-mini' : '') + (o.dos ? ' et-dos' : '') + (o.toi ? ' et-toi' : '') +
      (o.libre ? ' et-libre' : '') + (o.etat && o.etat !== 'vivant' ? ' et-' + o.etat : '') + (o.classe ? ' ' + o.classe : '');
    var coin = '<span class="et-carte-coin"><b>' + m.rang + '</b>' + E.picto(m.signe) + '</span>';
    var corps;
    if (o.dos) {
      corps = '<span class="et-carte-dos">' + E.picto('etoile') + '</span>';
    } else if (o.mini) {
      corps = '<span class="et-carte-face"><b class="et-carte-rang">' + m.rang + '</b>' + E.picto(m.signe, 'et-carte-signe') + '</span>';
    } else {
      corps = '<span class="et-carte-face">' + coin + '<span class="et-carte-coin et-bas"><b>' + m.rang + '</b>' + E.picto(m.signe) + '</span>' +
        '<span class="et-carte-art">' + E.masque(id) + '</span></span>';
    }
    var badge = '';
    if (o.etat === 'tombe') badge = '<i class="et-carte-badge et-b-tombe">' + E.picto('croix') + '</i>';
    else if (o.etat === 'arrete') badge = '<i class="et-carte-badge et-b-arrete">' + E.picto('menottes') + '</i>';
    else if (o.etat === 'rendu') badge = '<i class="et-carte-badge et-b-rendu">' + E.picto('mains') + '</i>';
    else if (o.etat === 'abord') badge = '<i class="et-carte-badge et-b-abord">' + E.picto('coche') + '</i>';
    if (o.etoile) badge += '<i class="et-carte-badge et-b-etoile">' + E.picto('etoile') + '</i>';
    if (o.chef) badge += '<i class="et-carte-chef">Chef</i>';
    if (o.touche) badge += '<i class="et-touche et-carte-touche">' + E.sur(o.touche) + '</i>';
    return '<span class="' + cl + '" style="--h:' + h + 'px" data-masque="' + id + '">' + corps + badge + '</span>';
  };

  
  
  
  E.IMAGE_ETOILE = null;
  E.diamant = function (classe) {
    if (E.IMAGE_ETOILE) return '<img class="et-diamant' + (classe ? ' ' + classe : '') + '" src="' + E.IMAGE_ETOILE + '" alt="">';
    var s = '', k, a, R, r0 = 19, cx = 100, cy = 100;
    function pt(angle, rayon) { var t = (angle - 90) * Math.PI / 180; return (cx + rayon * Math.cos(t)).toFixed(1) + ',' + (cy + rayon * Math.sin(t)).toFixed(1); }
    for (k = 0; k < 8; k++) {
      R = k % 2 === 0 ? 97 : 56;
      a = k * 45;
      
      s += '<polygon points="' + pt(a, R) + ' ' + pt(a - 22.5, r0) + ' ' + cx + ',' + cy + '" fill="url(#etg-dia-' + (k % 2 ? 'b' : 'a') + ')"/>';
      s += '<polygon points="' + pt(a, R) + ' ' + pt(a + 22.5, r0) + ' ' + cx + ',' + cy + '" fill="url(#etg-dia-' + (k % 2 ? 'd' : 'c') + ')"/>';
    }
    var table = '';
    for (k = 0; k < 8; k++) table += (k ? ' ' : '') + pt(k * 45 + 22.5, 12);
    return '<svg class="et-diamant' + (classe ? ' ' + classe : '') + '" viewBox="0 0 200 200" aria-hidden="true">' +
      '<g stroke="#07111B" stroke-width="9" stroke-linejoin="round" fill="#07111B"><polygon points="' + E.pointsEtoile(cx, cy, 97, 56, r0) + '"/></g>' +
      s + '<polygon points="' + table + '" fill="#FFFFFF" opacity=".95"/>' +
      '<polygon points="' + pt(0, 97) + ' ' + pt(-22.5, r0) + ' ' + pt(-9, 52) + '" fill="#fff" opacity=".75"/>' +
      '<polygon points="' + pt(270, 97) + ' ' + pt(292.5, r0) + ' ' + pt(279, 52) + '" fill="#fff" opacity=".5"/>' +
      '</svg>';
  };
  E.pointsEtoile = function (cx, cy, L, M, r0) {
    var pts = [], k, t;
    for (k = 0; k < 8; k++) {
      var R = k % 2 === 0 ? L : M;
      t = (k * 45 - 90) * Math.PI / 180; pts.push((cx + R * Math.cos(t)).toFixed(1) + ',' + (cy + R * Math.sin(t)).toFixed(1));
      t = ((k + 0.5) * 45 - 90) * Math.PI / 180; pts.push((cx + r0 * Math.cos(t)).toFixed(1) + ',' + (cy + r0 * Math.sin(t)).toFixed(1));
    }
    return pts.join(' ');
  };

  
  E.sacDessin = function (pieces) {
    var t = pieces >= 6 ? 3 : (pieces >= 3 ? 2 : 1);
    var billets = t >= 2 ? '<g stroke="#07111B" stroke-width="4" stroke-linejoin="round"><rect x="92" y="14" width="46" height="26" rx="4" fill="#BFE3B4" transform="rotate(-14 115 27)"/><rect x="118" y="12" width="46" height="26" rx="4" fill="#D8F0CE" transform="rotate(9 141 25)"/></g>' : '';
    var lingot = t >= 3 ? '<path d="M56 34l8-18h34l8 18z" fill="url(#etg-or)" stroke="#07111B" stroke-width="4" stroke-linejoin="round"/><path d="M66 20h30" stroke="#FFF6D6" stroke-width="3" stroke-linecap="round" opacity=".8"/>' : '';
    return '<svg class="et-sac-dessin et-sac-t' + t + '" viewBox="0 0 240 176" aria-hidden="true">' +
      '<path d="M80 46C80 4 160 4 160 46" fill="none" stroke="#07111B" stroke-width="17" stroke-linecap="round"/>' +
      '<path d="M80 46C80 4 160 4 160 46" fill="none" stroke="#5A6E84" stroke-width="8" stroke-linecap="round"/>' +
      billets + lingot +
      '<path d="M22 76c0-22 22-34 50-36h96c28 2 50 14 50 36l6 56c0 20-18 32-40 32H56c-22 0-40-12-40-32z" fill="url(#etg-sac)" stroke="#07111B" stroke-width="7" stroke-linejoin="round"/>' +
      '<path d="M40 62c40-14 120-14 160 0" fill="none" stroke="#FFD166" stroke-width="5" stroke-linecap="round" stroke-dasharray="3 9"/>' +
      '<path d="M66 44l-8 118M174 44l8 118" fill="none" stroke="#22C9BE" stroke-width="13"/>' +
      '<path d="M66 44l-8 118M174 44l8 118" fill="none" stroke="#7FE8DC" stroke-width="4" opacity=".7"/>' +
      '<path d="M34 86c8-12 22-18 38-20" fill="none" stroke="#fff" stroke-width="6" stroke-linecap="round" opacity=".42"/>' +
      '<path d="M24 132c4 14 16 22 32 24h128c16-2 28-10 32-24" fill="none" stroke="#000" stroke-width="10" stroke-linecap="round" opacity=".28"/>' +
      '<rect x="100" y="92" width="40" height="30" rx="7" fill="#07111B" opacity=".55"/>' +
      '<g transform="translate(108 95) scale(.24)" fill="#FFD166">' + P.etoile + '</g>' +
      '</svg>';
  };

  
  
  E.poserDegrades = function () {
    if (doc.getElementById('et-degrades')) return;
    var d = '', id, m;
    for (id in E.MASQUES) {
      m = E.MASQUES[id];
      d += '<radialGradient id="etg-' + id + '" cx="36%" cy="20%" r="92%"><stop offset="0" stop-color="' + m.c1 + '"/><stop offset=".5" stop-color="' + m.c2 + '"/><stop offset="1" stop-color="' + m.c3 + '"/></radialGradient>';
    }
    d += '<linearGradient id="etg-ombre" x1="0" y1="0" x2="0" y2="1"><stop offset=".45" stop-color="#000" stop-opacity="0"/><stop offset="1" stop-color="#000" stop-opacity=".38"/></linearGradient>';
    d += '<linearGradient id="etg-or" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFEDB8"/><stop offset=".5" stop-color="#FFD166"/><stop offset="1" stop-color="#E3A93C"/></linearGradient>';
    d += '<linearGradient id="etg-sac" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#2A3542"/><stop offset=".55" stop-color="#151C25"/><stop offset="1" stop-color="#090D12"/></linearGradient>';
    d += '<linearGradient id="etg-dia-a" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#FFFFFF"/><stop offset="1" stop-color="#B9F5EC"/></linearGradient>';
    d += '<linearGradient id="etg-dia-c" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#7FE8DC"/><stop offset="1" stop-color="#2FA9A2"/></linearGradient>';
    d += '<linearGradient id="etg-dia-b" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#E4FFFA"/><stop offset="1" stop-color="#8FE9DF"/></linearGradient>';
    d += '<linearGradient id="etg-dia-d" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#4CC9BE"/><stop offset="1" stop-color="#1F7F80"/></linearGradient>';
    d += '<linearGradient id="etg-laiton" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#F3E0A8"/><stop offset=".45" stop-color="#C9A45C"/><stop offset="1" stop-color="#7C5E2A"/></linearGradient>';
    var svg = E.h('div', 'et-degrades');
    svg.id = 'et-degrades';
    svg.innerHTML = '<svg width="0" height="0" aria-hidden="true"><defs>' + d + '</defs></svg>';
    doc.body.insertBefore(svg, doc.body.firstChild);
  };

  
  
  
  E.essai = {
    coffre: 2740000, etoile: 548000, butin: 2398000, part: 599500, duree: 408, otages: 7,
    noms: ['Thomas White', 'Marco Rossi', 'Yanis Kader', 'Léo Marchand', 'Sofia Reyes', 'Noah Lambert'],
    gangs: ['Yakuza', 'Mafieux', 'Bloodz', 'Cripz', 'Yakuza', 'Mafieux'],
    gendarmes: ['Cne Lucas Morel', 'Adj. Inès Faure', 'Gnd Hugo Petit', 'Gnd Nora Diaz'],
    
    equipe: function (etats, etoile) {
      var l = [], i;
      for (i = 0; i < etats.length; i++) {
        l.push({ masque: E.ORDRE_MASQUES[i], nom: E.essai.noms[i], gang: E.essai.gangs[i], etat: etats[i], toi: i === 0, chef: i === 0, etoile: etoile === i });
      }
      return l;
    }
  };

  
  function pret() {
    E.poserDegrades();
    E.scene();
    
    
    var essais = 0;
    (function dire() {
      if (racine.kaven && racine.kaven.action) { racine.kaven.action('pret', E.version); return; }
      if (++essais < 40) setTimeout(dire, 250);
    })();
  }
  if (doc.readyState === 'loading') doc.addEventListener('DOMContentLoaded', pret); else pret();

  racine.Etoile = E;
})(window);













(function (E) {
  'use strict';
  function cases(el, t) {
    t = String(t);
    if (el.getAttribute('data-v') === t) return;
    var enfants = el.querySelectorAll('.et-c'), i;
    if (enfants.length !== t.length) {
      var h = '';
      for (i = 0; i < t.length; i++) h += '<span class="et-c et-contour' + (t.charAt(i) === ':' ? ' et-c-deux' : '') + '"></span>';
      el.innerHTML = h + '<span class="et-chiffre-bonus et-contour"></span>';
      enfants = el.querySelectorAll('.et-c');
    }
    for (i = 0; i < t.length; i++) E.texte(enfants[i], t.charAt(i));
    el.setAttribute('data-v', t);
  }
  E.ecran('chiffre', {
    fond: 'hall-rouge',  
    classe: 'et-centre-h',
    entree: 700,
    creer: function (el) {
      el.innerHTML = '<div class="et-chiffre-col">' +
        '<div class="et-chiffre-lab et-contour"></div>' +
        '<div class="et-chiffre-nb"></div>' +
        '<div class="et-chiffre-mot et-contour"></div>' +
        '<div class="et-objectif"><i class="et-obj-fleche">' + E.picto('chevron') + '</i><i class="et-obj-coche">' + E.picto('coche') + '</i>' +
        '<span class="et-obj-texte"></span><b class="et-obj-dist"></b></div></div>';
    },
    maj: function (el, d, avant) {
      var lab = el.querySelector('.et-chiffre-lab'), nb = el.querySelector('.et-chiffre-nb'), mot = el.querySelector('.et-chiffre-mot');
      var obj = el.querySelector('.et-objectif'), camp = d.camp || 'braqueur';
      el.className = el.className.replace(/\s*\bcamp-\w+/g, '') + ' camp-' + camp;
      E.classe(el, 'et-sans-chiffre', !d.libelle && !d.mot);
      E.classe(el, 'et-mot', !!d.mot);
      if (d.mot) {
        E.texte(mot, d.mot);
        if (!avant || avant.mot !== d.mot) { E.rejouer(el, 'et-claque', 600); E.son('assaut'); }
        E.rebours('chiffre', null);
        el.classList.remove('et-urgent');
      } else if (d.libelle) {
        E.texte(lab, d.libelle);
        if (avant && avant.libelle && avant.libelle !== d.libelle) { E.rejouer(el, 'et-change', 600); E.son('chiffre_change'); }
        E.rebours('chiffre', d.reste, function (s) {
          cases(nb, E.chrono(s));
          var urgent = s <= 10 && s > 0;
          E.classe(el, 'et-urgent', urgent);
          if (urgent) { E.rejouer(nb, 'et-bat', 400); E.son('tic'); }
        }, d.pause);
      } else {
        E.rebours('chiffre', null);
        el.classList.remove('et-urgent');
      }
      
      var texte = d.objectif || '', dist = (d.distance || d.distance === 0) ? Math.round(d.distance) + ' m' : '';
      var compte = d.objectifReste || d.objectifReste === 0;
      function poser() {
        obj.classList.remove('et-fait');
        obj.querySelector('.et-obj-texte').textContent = texte;
        obj.querySelector('.et-obj-dist').textContent = compte ? E.chrono(obj._reste === undefined ? d.objectifReste : obj._reste) : dist;
        E.classe(obj, 'et-vide', !texte);
      }
      if (compte) {
        E.rebours('chiffre-objectif', d.objectifReste, function (s) {
          obj._reste = s;
          if (!obj.classList.contains('et-fait')) obj.querySelector('.et-obj-dist').textContent = E.chrono(s);
        }, d.pause);
      } else { E.rebours('chiffre-objectif', null); obj._reste = undefined; }
      if (avant && avant.objectif && avant.objectif !== texte && !E.fige) {
        clearTimeout(obj._t);
        obj.classList.add('et-fait'); E.son('objectif_fait');
        obj._t = setTimeout(function () { poser(); E.rejouer(obj, 'et-nouveau', 500); }, 520);
      } else if (!obj.classList.contains('et-fait')) { poser(); }
      
      if (d.bonus && (!avant || avant.bonusId !== d.bonusId)) {
        var b = nb.querySelector('.et-chiffre-bonus');
        if (b) {
          E.texte(b, '+' + E.chrono(d.bonus));
          if (E.fige) el.classList.add('et-bonus-la'); else E.rejouer(el, 'et-bonus-la', 2000);
          E.son('minute_gagnee');
        }
      } else if (!d.bonus) { el.classList.remove('et-bonus-la'); }
    },
    quitter: function () { E.rebours('chiffre', null); E.rebours('chiffre-objectif', null); },
    exemples: [
      { id: 'assaut', titre: 'Assaut dans 2:41', d: { camp: 'braqueur', libelle: 'ASSAUT DANS', reste: 161, objectif: 'Va à la porte de la caisse', distance: 42 } },
      { id: 'urgent', titre: 'Les dix dernières secondes', d: { camp: 'braqueur', libelle: 'ASSAUT DANS', reste: 8, objectif: 'Reste près de la lance' } },
      { id: 'go', titre: 'À zéro : ASSAUT !', d: { camp: 'braqueur', mot: 'ASSAUT !', objectif: 'La police entre. Tiens le coffre.' } },
      { id: 'helico', titre: 'Hélico dans 0:38', d: { camp: 'braqueur', libelle: 'HÉLICO DANS', reste: 38, objectif: 'Remplis ton sac' } },
      { id: 'repart', titre: 'L’hélico repart dans 0:45', d: { camp: 'braqueur', libelle: 'L’HÉLICO REPART DANS', reste: 45, objectif: 'Monte dans l’hélico', distance: 64 } },
      { id: 'bonus', titre: 'Une minute gagnée (+1:00)', d: { camp: 'braqueur', libelle: 'ASSAUT DANS', reste: 132, objectif: 'Reste près de la lance', bonus: 60, bonusId: 1 } },
      { id: 'police', titre: 'Vu de la police', d: { camp: 'police', libelle: 'ASSAUT DANS', reste: 172, objectif: 'Encercle le casino', distance: 120 } },
      { id: 'police-go', titre: 'Police : ASSAUT !', d: { camp: 'police', mot: 'ASSAUT !', objectif: 'Pose une charge sur un rideau' } },
      { id: 'police-avant', titre: 'Police : le coffre est ouvert, l’assaut pas encore donné', fond: 'rideau', d: { camp: 'police', libelle: 'HÉLICO DANS', reste: 58, objectif: 'Prépare ta charge. Assaut dans', objectifReste: 87 } },
      { id: 'objectif', titre: 'L’objectif seul (approche)', d: { camp: 'braqueur', objectif: 'Mets ton masque et entre dans le casino', distance: 85 } }
    ]
  });
})(window.Etoile);







(function (E) {
  'use strict';
  function prenom(nom) { return String(nom || '').split(' ')[0]; }
  E.ecran('equipe', {
    fond: 'hall-rouge',  
    entree: 800,
    creer: function (el) { el.innerHTML = '<div class="et-eq-rang"></div>'; },
    maj: function (el, d, avant) {
      var rang = el.querySelector('.et-eq-rang'), liste = d.equipe || [], h = '', i, m;
      var cle = JSON.stringify(liste);
      if (rang.getAttribute('data-cle') === cle) return;
      for (i = 0; i < liste.length; i++) {
        m = liste[i];
        var hors = m.etat === 'tombe' || m.etat === 'arrete' || m.etat === 'rendu';
        h += '<div class="et-eq-place' + (m.toi ? ' et-toi' : '') + (hors ? ' et-hors' : '') + '">' +
          E.carte(m.masque, { mini: true, taille: 62, etat: m.etat, toi: m.toi, etoile: m.etoile }) +
          '<span class="et-eq-nom">' + (m.toi ? 'Toi' : E.sur(prenom(m.nom))) + '</span></div>';
      }
      rang.innerHTML = h;
      rang.setAttribute('data-cle', cle);
      if (avant && avant.equipe) {
        var places = rang.children;
        for (i = 0; i < liste.length; i++) {
          var a = avant.equipe[i];
          if (a && a.etat !== liste[i].etat) {
            E.rejouer(places[i], 'et-secoue', 500);
            E.son(liste[i].etat === 'abord' ? 'equipier_abord' : 'equipier_tombe');
          }
        }
      }
    },
    exemples: [
      { id: 'cinq', titre: 'Cinq braqueurs, tous debout', d: { equipe: E.essai.equipe(['vivant', 'vivant', 'vivant', 'vivant', 'vivant']) } },
      { id: 'six', titre: 'Six braqueurs', d: { equipe: E.essai.equipe(['vivant', 'vivant', 'vivant', 'vivant', 'vivant', 'vivant']) } },
      { id: 'pertes', titre: 'Un tombé, un rendu, un arrêté', d: { equipe: E.essai.equipe(['vivant', 'tombe', 'vivant', 'rendu', 'arrete', 'vivant'], 2) } },
      { id: 'abord', titre: 'Sur le toit : trois à bord, toi avec l’Étoile', d: { equipe: E.essai.equipe(['vivant', 'abord', 'abord', 'tombe', 'abord'], 0) } }
    ]
  });
})(window.Etoile);







(function (E) {
  'use strict';
  E.ecran('sac', {
    fond: 'coffre',  
    classe: 'et-centre-h',
    entree: 600,
    creer: function (el) {
      el.innerHTML = '<div class="et-sac-boite">' +
        '<span class="et-sac-etoile">' + E.diamant() + '</span>' +
        '<span class="et-sac-gain et-argent et-contour"></span>' +
        '<span class="et-sac-image"></span>' +
        '<span class="et-sac-col"><span class="et-sac-montant et-argent et-contour"></span>' +
        '<span class="et-sac-pieces"></span><span class="et-sac-mot">Sac plein</span>' +
        '<span class="et-sac-mains">' + E.picto('mains') + 'L’Étoile à deux mains : pas d’arme</span></span></div>';
    },
    maj: function (el, d, avant) {
      var max = d.max || 8, pieces = Math.max(0, Math.min(max, d.pieces || 0)), i, h = '';
      var image = el.querySelector('.et-sac-image'), montant = el.querySelector('.et-sac-montant');
      
      var sur8 = Math.round(pieces * 8 / max), taille = sur8 >= 6 ? 3 : (sur8 >= 3 ? 2 : 1);
      if (image.getAttribute('data-t') !== String(taille)) { image.innerHTML = E.sacDessin(sur8); image.setAttribute('data-t', taille); }
      for (i = 0; i < max; i++) h += '<i class="' + (i < pieces ? 'et-pleine' : '') + (avant && i === pieces - 1 && (avant.pieces || 0) < pieces ? ' et-vient' : '') + '"></i>';
      el.querySelector('.et-sac-pieces').innerHTML = h;
      E.classe(el.querySelector('.et-sac-pieces'), 'et-serre', max > 10);
      E.classe(el, 'et-plein-sac', pieces >= max && !d.etoile);
      E.classe(el, 'et-porte-etoile', !!d.etoile);
      if (d.etoile && avant && !avant.etoile) { E.rejouer(el, 'et-entre-etoile', 700); E.son('etoile_prise'); }
      var de = avant ? (avant.montant || 0) : (d.montant || 0);
      if (d.gain && (!avant || avant.gainId !== d.gainId)) {
        E.texte(el.querySelector('.et-sac-gain'), E.argent(d.gain, true));
        if (E.fige) el.classList.add('et-gagne'); else E.rejouer(el, 'et-gagne', 1150);
        E.son(d.gain >= 100000 ? 'prise_lingot' : 'prise_liasse');
        if (pieces >= max) E.son('sac_plein');
        de = (d.montant || 0) - d.gain;
        setTimeout(function () { E.compter(de, d.montant || 0, 450, function (v) { E.texte(montant, E.argent(v)); }); }, E.fige ? 0 : 560);
        if (!E.fige) E.texte(montant, E.argent(de));
      } else {
        if (!d.gain) el.classList.remove('et-gagne');
        E.texte(montant, E.argent(d.montant || 0));
      }
    },
    exemples: [
      { id: 'vide', titre: 'Sac vide', d: { pieces: 0, montant: 0 } },
      { id: 'deux', titre: 'Deux pièces (petit sac)', d: { pieces: 2, montant: 150000 } },
      { id: 'prise', titre: 'Une prise : + 100 000 $', d: { pieces: 5, montant: 450000, gain: 100000, gainId: 1 } },
      { id: 'plein', titre: 'Sac plein (gros sac)', d: { pieces: 8, montant: 700000 } },
      { id: 'etoile', titre: 'L’Étoile à deux mains', d: { pieces: 4, montant: 848000, etoile: true } }
    ]
  });
})(window.Etoile);











(function (E) {
  'use strict';
  var TOUR = 314.16;
  E.ecran('invite', {
    fond: 'porte-caisse',  
    entree: 350,
    creer: function (el) {
      el.innerHTML = '<div class="et-invite-boite"><div class="et-anneau">' +
        '<svg viewBox="0 0 124 124"><circle class="et-an-bord" cx="62" cy="62" r="50"/><circle class="et-an-fond" cx="62" cy="62" r="50"/><circle class="et-an-plein" cx="62" cy="62" r="50"/></svg>' +
        '<i class="et-an-eclat"></i><i class="et-touche"></i><i class="et-an-coche">' + E.picto('coche') + '</i></div>' +
        '<div class="et-invite-texte"><span class="et-invite-quoi"></span><span class="et-invite-plus"></span></div></div>';
    },
    maj: function (el, d, avant) {
      var plein = el.querySelector('.et-an-plein'), tenir = d.tenir || 1, depuis = Math.max(0, Math.min(tenir, d.depuis || 0));
      el.className = el.className.replace(/\s*\bet-t-\w+/g, '') + (d.teinte ? ' et-t-' + d.teinte : '');
      el.style.top = (d.y || 590) + 'px';
      el.querySelector('.et-touche').textContent = d.touche || 'E';
      el.querySelector('.et-invite-quoi').textContent = d.texte || '';
      el.querySelector('.et-invite-plus').textContent = d.plus || '';
      E.classe(el, 'et-simple', !d.tenir);
      E.classe(el, 'et-tenu', !!d.tenu && !d.fait);
      E.classe(el, 'et-fait', !!d.fait);
      if (d.fait) {
        plein.style.transition = 'none'; plein.style.strokeDashoffset = '0';
        if (!avant || !avant.fait) E.son('tenir_fait');
      } else if (d.tenu && !E.fige) {
        
        plein.style.transition = 'none'; plein.style.strokeDashoffset = String(TOUR * (1 - depuis / tenir));
        void plein.getBoundingClientRect();
        plein.style.transition = 'stroke-dashoffset ' + (tenir - depuis).toFixed(2) + 's linear'; plein.style.strokeDashoffset = '0';
        if (!avant || !avant.tenu) E.son('tenir_debut');
      } else {
        plein.style.transition = E.fige ? 'none' : ''; plein.style.strokeDashoffset = String(TOUR * (1 - depuis / tenir));
        if (avant && avant.tenu && !avant.fait) E.son('tenir_lache');
      }
    },
    exemples: [
      { id: 'simple', titre: 'Une touche à appuyer : parler au Cerveau', fond: 'camionnette', d: { texte: 'Parler au Cerveau' } },
      { id: 'repos', titre: 'Au repos : la porte de la caisse', d: { texte: 'Défoncer la porte', tenir: 4 } },
      { id: 'tenu', titre: 'Tenu à 62 %', d: { texte: 'Défoncer la porte', tenir: 4, depuis: 2.5, tenu: true } },
      { id: 'fait', titre: 'Fait', d: { texte: 'Défoncer la porte', tenir: 4, fait: true } },
      { id: 'lance', titre: 'Poser la lance (braise)', d: { texte: 'Poser la lance', teinte: 'braise', tenir: 3, depuis: 1.2, tenu: true } },
      { id: 'lingot', titre: 'Prendre le lingot (or)', d: { texte: 'Prendre le lingot', plus: '+ 100 000 $', teinte: 'or', tenir: 1.2, depuis: .7, tenu: true } },
      { id: 'sac', titre: 'Ramasser le sac d’un équipier tombé', fond: 'sac-sol', d: { texte: 'Ramasser le sac', plus: '+ 300 000 $', teinte: 'or', tenir: 1, depuis: .4, tenu: true } },
      { id: 'etoile', titre: 'Prendre l’Étoile', d: { texte: 'Prendre l’Étoile', plus: 'À deux mains : tu ranges ton arme', teinte: 'or', tenir: 3, depuis: 1.9, tenu: true } },
      { id: 'charge', titre: 'Police : poser la charge', d: { texte: 'Poser la charge', teinte: 'bleu', tenir: 3, depuis: 1.4, tenu: true } },
      { id: 'saisir', titre: 'Police : saisir le sac', d: { texte: 'Saisir le sac', plus: '10 % pour toi', teinte: 'bleu', tenir: 1.5 } },
      { id: 'rendre', titre: 'Te rendre', d: { texte: 'Te rendre', plus: 'Tu lâches ton arme et ton sac. Peine réduite.', teinte: 'blanc', tenir: 2, depuis: .8, tenu: true } }
    ]
  });
})(window.Etoile);








(function (E) {
  'use strict';
  function ecrire(el, texte, ms) {
    var mots = String(texte).split(' '), total = texte.length || 1, i = 0;
    clearTimeout(el._t);
    function rendre() {
      var dits = E.sur(mots.slice(0, i).join(' ')), reste = E.sur(mots.slice(i).join(' '));
      el.innerHTML = dits + (reste ? ' <span class="et-a-dire">' + reste + '</span>' : '');
    }
    function suivant() {
      i++; rendre();
      if (i < mots.length) el._t = setTimeout(suivant, Math.max(60, ms * (mots[i].length + 1) / total));
    }
    if (E.fige || !ms) { i = mots.length; rendre(); return; }
    rendre(); el._t = setTimeout(suivant, 120);
  }
  E.ecran('radio', {
    fond: 'lance',  
    entree: 500, sonEntree: 'radio_bip',
    creer: function (el) {
      el.innerHTML = '<div class="et-radio-boite"><span class="et-radio-rond"></span><div class="et-radio-col">' +
        '<div class="et-radio-qui"><span class="et-radio-nom"></span><span class="et-voix"><i></i><i></i><i></i><i></i><i></i></span><small></small></div>' +
        '<div class="et-radio-dit"></div></div></div>';
    },
    maj: function (el, d, avant) {
      el.querySelector('.et-radio-nom').textContent = d.qui || 'Le Cerveau';
      el.querySelector('.et-radio-qui small').textContent = d.canal || 'radio';
      el.querySelector('.et-radio-rond').innerHTML = d.image ? '<img src="' + d.image + '" alt="">' : E.picto('radio');
      if (!avant || avant.texte !== d.texte) {
        ecrire(el.querySelector('.et-radio-dit'), d.texte || '', (d.duree || 0) * 1000);
        if (d.duree) E.rejouer(el, 'et-parle', d.duree * 1000);
      }
    },
    exemples: [
      { id: 'lance', titre: 'Devant la porte du coffre', d: { texte: 'Quatre tonnes d’acier. La lance fera le reste.' } },
      { id: 'helico', titre: 'L’hélico arrive', d: { texte: 'L’hélico décolle. Remplissez les sacs et montez.' } },
      { id: 'parle', titre: 'En train de parler (moitié dite)', d: { texte: 'Les rideaux tombent. Personne ne sort.', duree: 2.4 } }
    ]
  });
})(window.Etoile);









(function (E) {
  'use strict';
  E.ecran('scene', {
    fond: 'hall',  
    classe: 'et-plein',
    creer: function (el) {
      el.innerHTML = '<i class="et-bord"></i><i class="et-eclair"></i>' +
        '<i class="et-paupiere et-paupiere-haut"></i><i class="et-paupiere et-paupiere-bas"></i>' +
        '<i class="et-bande et-bande-haut"></i><i class="et-bande et-bande-bas"></i><span class="et-lieu"></span>';
    },
    maj: function (el, d, avant) {
      var eclair = el.querySelector('.et-eclair'), lieu = el.querySelector('.et-lieu');
      el.className = el.className.replace(/\s*\b(camp|et-bord)-\w+/g, '') + ' camp-' + (d.camp || 'braqueur') + (d.bord ? ' et-bord-' + d.bord : '');
      E.classe(el, 'et-bandes', !!d.bandes);
      if (d.bandes && (!avant || !avant.bandes)) { E.rejouer(el, 'et-bandes-entre', 700); E.son('bandes'); }
      lieu.innerHTML = d.lieu ? '<i></i>' + E.sur(d.lieu) : '';
      if (d.bord && (!avant || avant.bord !== d.bord)) { E.rejouer(el, 'et-bord-bat', 1500); if (d.bord === 'rouge') E.son('alarme_coup'); }
      if (d.eclair && (!avant || avant.eclairId !== d.eclairId)) {
        eclair.className = 'et-eclair et-eclair-' + d.eclair + (d.eclairFixe ? ' et-eclair-fixe' : '');]=]

