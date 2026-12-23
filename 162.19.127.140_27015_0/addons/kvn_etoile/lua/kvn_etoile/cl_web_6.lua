-- oink.industries
-- lua source: addons/kvn_etoile/lua/kvn_etoile/cl_web_6.lua


KvnEtoile.Web = KvnEtoile.Web or {}
KvnEtoile.Web[6] = [=[

        E.rejouer(eclair, 'et-eclair-joue', 1000);
      } else if (!d.eclair) { eclair.className = 'et-eclair'; }
      if (d.masqueId && (!avant || avant.masqueId !== d.masqueId)) { E.rejouer(el, 'et-masque-pose', 800); E.son('masque_pose'); }
    },
    exemples: [
      { id: 'bandes', titre: 'Les bandes de cinéma', d: { bandes: true, lieu: 'Casino L’Étoile · 21 h 41' } },
      { id: 'alarme', titre: 'L’alarme : le bord rouge', d: { bord: 'rouge' } },
      { id: 'police', titre: 'La police : le bord bleu', d: { camp: 'police', bord: 'bleu' } },
      { id: 'coffre', titre: 'Le coffre s’ouvre : bord et éclair or', d: { bord: 'or', eclair: 'or', eclairId: 1, eclairFixe: true } }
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
    function suivant() { i++; rendre(); if (i < mots.length) el._t = setTimeout(suivant, Math.max(60, ms * (mots[i].length + 1) / total)); }
    if (E.fige || !ms) { i = mots.length; rendre(); return; }
    rendre(); el._t = setTimeout(suivant, 120);
  }
  E.ecran('cerveau', {
    entree: 900,
    creer: function (el) {
      el.innerHTML = '<div class="et-cv-panneau et-panneau et-eventail">' +
        '<div class="et-cv-gauche"><div class="et-cv-portrait"><span class="et-cv-nom">Le Cerveau<span class="et-voix"><i></i><i></i><i></i><i></i><i></i></span></span></div>' +
        '<div class="et-cv-dit"></div></div>' +
        '<div class="et-cv-droite">' +
        '<div class="et-cv-tete"><span class="et-cv-titre">L’équipe</span><span class="et-cv-compte"></span>' +
        '<span class="et-cv-delai">' + E.picto('horloge') + 'Départ dans <b></b></span></div>' +
        '<div class="et-filet"></div>' +
        '<div class="et-cv-cartes"></div>' +
        '<div class="et-cv-refus">' + E.picto('cadenas') + '<span></span></div>' +
        '<div class="et-cv-bas"><div class="et-cv-coffre"><span class="et-etiquette">Dans le coffre ce soir</span><span class="et-argent et-contour et-riche"></span></div>' +
        '<div class="et-cv-actions"></div></div>' +
        '</div><button class="et-fermer" data-action="cerveau_fermer">' + E.picto('croix') + '</button></div>';
      el.addEventListener('click', function (ev) {
        var c = ev.target;
        while (c && c !== el) {
          if (c.getAttribute && c.getAttribute('data-action')) { E.action(c.getAttribute('data-action'), c.getAttribute('data-arg') || undefined); return; }
          c = c.parentNode;
        }
      });
    },
    maj: function (el, d, avant) {
      var places = d.places || [], pris = 0, moi = null, i, p, h = '', min = d.min || 3;
      for (i = 0; i < places.length; i++) { if (places[i].nom) pris++; if (places[i].toi) moi = places[i]; }
      for (i = 0; i < places.length; i++) {
        p = places[i];
        var libre = !p.nom, vient = avant && avant.places && avant.places[i] && !avant.places[i].nom && p.nom;
        h += '<div class="et-cv-place ' + (libre ? 'et-libre' : 'et-prise') + (p.toi ? ' et-moi' : '') + (vient ? ' et-vient' : '') + '" data-action="cerveau_carte" data-arg="' + p.masque + '">' +
          E.carte(p.masque, { taille: 236, toi: p.toi, chef: p.chef, touche: libre ? String(i + 1) : null }) +
          '<span class="et-cv-qui"><b>' + (libre ? 'Libre' : (p.toi ? 'Toi' : E.sur(p.nom))) + '</b>' +
          '<small>' + (libre || p.toi ? E.MASQUES[p.masque].nom : E.sur(p.gang || '')) + '</small></span></div>';
      }
      var cartes = el.querySelector('.et-cv-cartes');
      if (cartes.getAttribute('data-cle') !== h) {
        cartes.innerHTML = h; cartes.setAttribute('data-cle', h);
        if (avant) E.son('carte_pose');
      }
      var compte = el.querySelector('.et-cv-compte');
      if (compte.textContent !== pris + ' / ' + places.length) {
        compte.textContent = pris + ' / ' + places.length;
        if (avant) { E.rejouer(compte, 'et-saute', 450); if (pris === min) E.son('equipe_prete'); }
      }
      var delai = el.querySelector('.et-cv-delai');
      delai.style.display = (d.reste || d.reste === 0) ? '' : 'none';
      if (d.reste || d.reste === 0) E.rebours('cerveau', d.reste, function (s) { delai.querySelector('b').textContent = E.chrono(s); });
      E.texte(el.querySelector('.et-cv-coffre .et-argent'), E.argent(d.coffre || 0));
      var portrait = el.querySelector('.et-cv-portrait');
      if (d.portrait && !portrait.querySelector('img')) { var im = new Image(); im.src = d.portrait; im.alt = ''; portrait.insertBefore(im, portrait.firstChild); }
      if (!avant || avant.replique !== d.replique) {
        ecrire(el.querySelector('.et-cv-dit'), d.replique || '', (d.duree || 0) * 1000);
        if (d.duree) E.rejouer(el, 'et-parle', d.duree * 1000);
      }
      
      var actions = '';
      if (moi) actions += '<button class="et-btn et-btn-sec et-btn-petit" data-action="cerveau_quitter"><i class="et-touche">R</i>Quitter</button>';
      if (d.chef) {
        
        actions += (pris >= min && !d.refus)
          ? '<button class="et-btn et-btn-or" data-action="cerveau_lancer"><i class="et-touche">E</i>On y va</button>'
          : '<span class="et-btn et-eteint"><i class="et-touche">E</i>' + (pris >= min ? 'On y va' : 'Il en faut ' + min) + '</span>';
      } else if (moi) {
        actions += '<span class="et-cv-attente">Le chef donne le départ</span>';
      } else {
        actions += '<span class="et-cv-attente">Clique une carte, ou appuie sur 1 à 6</span>';
      }
      el.querySelector('.et-cv-actions').innerHTML = actions;
      E.classe(el, 'et-cv-refuse', !!d.refus);
      el.querySelector('.et-cv-refus span').textContent = d.refus || '';
      if (d.refus && (!avant || avant.refus !== d.refus)) { E.rejouer(el.querySelector('.et-cv-refus'), 'et-secoue', 500); E.son('carte_refus'); }
    },
    touche: function (el, t, bas, d) {
      if (!bas) return false;
      var n = parseInt(t, 10);
      if (n >= 1 && n <= 6 && d.places && d.places[n - 1]) { E.action('cerveau_carte', d.places[n - 1].masque); return true; }
      if (t === 'E' && d.chef) {
        var pris = 0, i;
        for (i = 0; i < (d.places || []).length; i++) if (d.places[i].nom) pris++;
        if (pris >= (d.min || 3) && !d.refus) { E.action('cerveau_lancer'); E.son('on_y_va'); } else E.son('carte_refus');
        return true;
      }
      if (t === 'R') { E.action('cerveau_quitter'); return true; }
      if (t === 'Escape') { E.action('cerveau_fermer'); return true; }
      return false;
    },
    quitter: function () { E.rebours('cerveau', null); },
    exemples: (function () {
      function places(n, toi) {
        var l = [], i;
        for (i = 0; i < 6; i++) l.push(i < n ? { masque: E.ORDRE_MASQUES[i], nom: E.essai.noms[i], gang: E.essai.gangs[i], toi: i === toi, chef: i === 0 } : { masque: E.ORDRE_MASQUES[i] });
        return l;
      }
      var P = 'fonds/persos/cerveau.png';
      return [
        { id: 'arrivee', titre: 'Tu arrives : prends une carte', fond: 'camionnette', d: { places: (function () { var l = places(2, -1); l[0].chef = true; return l; })(), min: 3, coffre: 2740000, reste: 104, replique: 'Les Yakuza. Ponctuels, j’aime ça. Prends une carte.', portrait: P } },
        { id: 'attente', titre: 'Tu as ta carte, il manque du monde (toi = chef)', fond: 'camionnette', d: { places: places(2, 0), min: 3, coffre: 2740000, reste: 96, chef: true, replique: 'À deux, vous n’ouvrez rien. Il m’en faut trois.', portrait: P } },
        { id: 'pret', titre: 'Cinq sur six : le chef peut lancer', fond: 'camionnette', d: { places: places(5, 0), min: 3, coffre: 2740000, reste: 72, chef: true, replique: 'Cinq. C’est une belle main. On y va quand tu veux.', portrait: P } },
        { id: 'equipier', titre: 'Vu d’un équipier (pas chef)', fond: 'camionnette', d: { places: (function () { var l = places(5, 2); return l; })(), min: 3, coffre: 2740000, reste: 72, replique: 'Cinq. C’est une belle main. On attend ton chef.', portrait: P } },
        { id: 'refus', titre: 'Refus : pas assez de gendarmes', fond: 'camionnette', d: { places: places(3, 0), min: 3, coffre: 2740000, chef: true, refus: 'Pas assez de gendarmes en service (2 sur 3). Le Cerveau attend.', replique: 'Pas ce soir. Sans gendarmes, ça ne vaut rien.', portrait: P } }
      ];
    })()
  });
})(window.Etoile);








(function (E) {
  'use strict';
  E.ecran('fige', {
    entree: 700,
    creer: function (el) {
      el.innerHTML = '<i class="et-fg-trame"></i><i class="et-fg-ciel"><i class="et-fg-rayons"></i></i>' +
        '<div class="et-fg-bande"><i></i><i></i><i></i></div>' +
        '<div class="et-fg-la-carte"></div>' +
        '<div class="et-fg-texte"><span class="et-fg-nom et-contour"></span>' +
        '<span class="et-fg-sous"><span class="et-fg-carte-nom"></span><span class="et-fg-gang"></span></span></div>' +
        '<div class="et-fg-suite"></div>' +
        '<div class="et-fg-titre"><i class="et-fg-ciel"><i class="et-fg-astre">' + E.picto('etoile') + '</i></i>' +
        '<span class="et-fg-t1 et-contour" data-t="DÉCROCHER">DÉCROCHER</span>' +
        '<span class="et-fg-t2 et-contour" data-t="L’ÉTOILE">L’ÉTOILE</span>' +
        '<div class="et-fg-main"></div></div>';
    },
    maj: function (el, d) {
      var m = E.MASQUES[d.masque] || E.MASQUES.pique, i, h = '';
      el.className = el.className.replace(/\s*\bet-m-\w+/g, '').replace(/\s*\bet-fg-mode-titre/g, '') + (d.titre ? ' et-fg-mode-titre' : ' et-m-' + (d.masque || 'pique'));
      if (d.titre) {
        var eq = d.equipe || [], n = eq.length;
        for (i = 0; i < n; i++) h += E.carte(eq[i].masque, { taille: 196, classe: 'et-fg-c' }).replace('style="', 'style="transform:rotate(' + ((i - (n - 1) / 2) * 9).toFixed(1) + 'deg);');
        el.querySelector('.et-fg-main').innerHTML = h;
        E.rejouer(el, 'et-entre', 1400);
        E.son('titre_coup');
        return;
      }
      var nom = el.querySelector('.et-fg-nom');
      E.texte(nom, d.nom || '');
      
      var corps = Math.max(64, Math.min(128, Math.floor(1050 / (0.67 * Math.max(1, String(d.nom || '').length)))));
      nom.style.fontSize = corps + 'px';
      nom.style.setProperty('--trait', Math.round(corps * 0.14) + 'px');
      nom.style.setProperty('--chute', Math.round(corps * 0.078) + 'px');
      el.querySelector('.et-fg-carte-nom').innerHTML = E.picto(m.signe) + E.sur(m.nom);
      el.querySelector('.et-fg-gang').textContent = d.gang || '';
      el.querySelector('.et-fg-la-carte').innerHTML = E.carte(d.masque, { taille: 420 });
      for (i = 1; i <= (d.sur || 0); i++) h += '<i class="' + (i <= (d.n || 0) ? 'et-vu' : '') + '"></i>';
      el.querySelector('.et-fg-suite').innerHTML = h;
      E.rejouer(el, 'et-entre', 700);
      E.son('fige_coup');
    },
    exemples: [
      { id: 'pique', titre: 'Thomas White, As de pique', fond: 'hall', persos: [{ img: 'fonds/persos/thomas-fige.webp', x: 1250, y: 110, h: 960 }], avec: [['scene', { bandes: true, lieu: 'Casino L’Étoile · 21 h 41' }]], d: { masque: 'pique', nom: 'Thomas White', gang: 'Yakuza', n: 1, sur: 5 } },
      { id: 'coeur', titre: 'Marco Rossi, Roi de cœur', fond: 'hall', avec: [['scene', { bandes: true }]], d: { masque: 'coeur', nom: 'Marco Rossi', gang: 'Mafieux', n: 2, sur: 5 } },
      { id: 'carreau', titre: 'Yanis Kader, Dame de carreau', fond: 'hall', avec: [['scene', { bandes: true }]], d: { masque: 'carreau', nom: 'Yanis Kader', gang: 'Bloodz', n: 3, sur: 5 } },
      { id: 'trefle', titre: 'Léo Marchand, Valet de trèfle', fond: 'hall', avec: [['scene', { bandes: true }]], d: { masque: 'trefle', nom: 'Léo Marchand', gang: 'Cripz', n: 4, sur: 5 } },
      { id: 'joker', titre: 'Sofia Reyes, Joker', fond: 'hall', avec: [['scene', { bandes: true }]], d: { masque: 'joker', nom: 'Sofia Reyes', gang: 'Yakuza', n: 5, sur: 5 } },
      { id: 'de', titre: 'Noah Lambert, Le Dé (nom long)', fond: 'hall', avec: [['scene', { bandes: true }]], d: { masque: 'de', nom: 'Noah-Alexandre Lambert', gang: 'Mafieux', n: 6, sur: 6 } },
      { id: 'titre', titre: 'Le titre : DÉCROCHER L’ÉTOILE', fond: 'hall-titre', avec: [['scene', { bandes: true, bord: 'rouge' }]], d: { titre: true, equipe: E.essai.equipe(['vivant', 'vivant', 'vivant', 'vivant', 'vivant']) } }
    ]
  });
})(window.Etoile);







(function (E) {
  'use strict';
  E.ecran('carton', {
    fond: 'bouclage',  
    classe: 'et-centre-h',
    entree: 600,
    creer: function (el) {
      el.innerHTML = '<div class="et-ct-boite"><span class="et-ct-ico"></span><div><div class="et-ct-titre"></div><div class="et-ct-ligne"></div></div></div>';
    },
    maj: function (el, d, avant) {
      el.className = el.className.replace(/\s*\bet-ct-\w+/g, '') + ' et-ct-' + (d.ton || 'encre');
      el.querySelector('.et-ct-ico').innerHTML = d.picto === 'diamant' ? E.diamant() : E.picto(d.picto || 'etoile');
      el.querySelector('.et-ct-titre').textContent = d.titre || '';
      el.querySelector('.et-ct-ligne').textContent = d.ligne || '';
      if (!avant || avant.titre !== d.titre) { E.rejouer(el, 'et-entre', 600); E.son('carton_' + (d.ton || 'encre')); }
    },
    exemples: [
      { id: 'sors', titre: 'Client : sors maintenant !', d: { ton: 'rouge', picto: 'sirene', titre: 'Braquage ! Sors du casino', ligne: 'Les rideaux de fer tombent.' } },
      { id: 'otage', titre: 'Client : tu es otage', d: { ton: 'encre', picto: 'cadenas', titre: 'Tu es otage', ligne: 'Reste calme. La police négocie ta sortie.' } },
      { id: 'libre', titre: 'Otage relâché : tu es libre', d: { ton: 'lagon', picto: 'coche', titre: 'Tu es libre', ligne: 'Les braqueurs t’ont relâché. Sors par la porte.' } },
      { id: 'etoile', titre: 'L’Étoile est décrochée', d: { ton: 'or', picto: 'diamant', titre: 'L’Étoile est décrochée', ligne: 'Thomas White la porte. Protégez-le.' } },
      { id: 'rendu', titre: 'Tu t’es rendu', d: { ton: 'blanc', picto: 'mains', titre: 'Tu t’es rendu', ligne: 'Mains en l’air. Ne bouge plus.' } },
      { id: 'recherche', titre: 'Après le vol : recherché', d: { ton: 'rouge', picto: 'sirene', titre: 'Recherché 10 min', ligne: 'Arrêté, tu perds la moitié de ta part.' } }
    ]
  });
})(window.Etoile);







(function (E) {
  'use strict';
  E.ecran('coffre', {
    fond: 'ouverture',  
    creer: function (el) {
      el.innerHTML = '<div class="et-cf-verrous"></div><div class="et-cf-montant"><i class="et-cf-astre"></i>' +
        '<span class="et-cf-lab et-contour" data-t="DANS LE COFFRE">DANS LE COFFRE</span>' +
        '<span class="et-cf-somme et-argent et-contour et-riche"></span></div>';
    },
    maj: function (el, d, avant) {
      var n = d.verrous || 10, s = Math.min(n, d.sautes || 0), h = '', i, avantS = avant ? (avant.sautes || 0) : s;
      for (i = 0; i < n; i++) h += '<i class="' + (i < s ? 'et-saute' : '') + (i < s && i >= avantS ? ' et-vient' : '') + '"></i>';
      el.querySelector('.et-cf-verrous').innerHTML = h;
      if (avant && s > avantS) E.son('verrou_choc');
      E.classe(el, 'et-cf-ouvert', !!d.ouvert);
      var somme = el.querySelector('.et-cf-somme');
      if (d.ouvert && (!avant || !avant.ouvert)) {
        E.rejouer(el, 'et-claque', 1100);
        E.son('coffre_ouvre');
        E.compter(0, d.montant || 0, 900, function (v) { E.texte(somme, E.argent(v)); }, function () { E.son('coffre_montant'); });
      } else if (d.ouvert) { E.texte(somme, E.argent(d.montant || 0)); }
    },
    exemples: [
      { id: 'verrous', titre: 'Les verrous sautent (6 sur 10)', avec: [['scene', { bandes: true }]], d: { verrous: 10, sautes: 6 } },
      { id: 'ouvert', titre: 'La porte pivote : le montant claque', avec: [['scene', { bandes: true, bord: 'or' }]], d: { verrous: 10, sautes: 10, ouvert: true, montant: 2740000 } }
    ]
  });
})(window.Etoile);








(function (E) {
  'use strict';
  E.ecran('vol', {
    classe: 'et-centre-h',
    entree: 700,
    creer: function (el) {
      el.innerHTML = '<div class="et-vol-col"><span class="et-vol-lab et-contour" data-t="BUTIN">BUTIN</span>' +
        '<span class="et-vol-somme et-argent et-contour et-riche"></span><div class="et-vol-parts"></div></div>';
    },
    maj: function (el, d, avant) {
      var somme = el.querySelector('.et-vol-somme'), l = d.abord || [], h = '', i;
      if (!avant) {
        E.son('vol_compte');
        E.compter(0, d.butin || 0, d.partage ? 0 : 3000, function (v) { E.texte(somme, E.argent(v)); }, function () { E.son('vol_total'); });
      } else { E.texte(somme, E.argent(d.butin || 0)); }
      for (i = 0; i < l.length; i++) {
        h += '<div class="et-vol-part' + (l[i].toi ? ' et-toi' : '') + '">' + E.carte(l[i].masque, { taille: 150, toi: l[i].toi }) +
          '<b>' + (l[i].toi ? 'Toi' : E.sur(String(l[i].nom || '').split(' ')[0])) + '</b>' +
          '<span class="et-argent et-contour" data-t="' + E.argent(d.part || 0) + '">' + E.argent(d.part || 0) + '</span></div>';
      }
      el.querySelector('.et-vol-parts').innerHTML = h;
      E.classe(el, 'et-vol-partage', !!d.partage);
      if (d.partage && (!avant || !avant.partage)) { E.rejouer(el, 'et-part-joue', 1200); E.son('part_tombe'); }
    },
    exemples: (function () {
      var abord = [{ masque: 'pique', nom: 'Thomas White', toi: true }, { masque: 'coeur', nom: 'Marco Rossi' }, { masque: 'carreau', nom: 'Yanis Kader' }, { masque: 'joker', nom: 'Sofia Reyes' }];
      return [
        { id: 'compte', titre: 'Le butin se compte', fond: 'vol', avec: [['scene', { bandes: true, lieu: 'Au-dessus de Kaven' }]], d: { butin: 2398000, abord: abord, part: 599500 } },
        { id: 'partage', titre: 'Le partage : une part par carte', fond: 'vol', avec: [['scene', { bandes: true, lieu: 'Au-dessus de Kaven' }]], d: { butin: 2398000, abord: abord, part: 599500, partage: true } }
      ];
    })()
  });
})(window.Etoile);
















(function (E) {
  'use strict';
  var RAISONS = {
    arrete: ['Arrêté', 'Tu as été arrêté pendant le casse.'],
    tombe: ['Tombé', 'Tu es tombé pendant le casse.'],
    rendu: ['Rendu', 'Tu t’es rendu. Ta peine est réduite.'],
    helico: ['Trop tard', 'L’hélico est reparti sans toi.'],
    equipe: ['Raté', 'Plus personne n’est debout.']
  };
  function heures(s) { var h = Math.round((s || 0) / 360) / 10; return s >= 3600 ? (String(h).replace('.', ',') + ' h') : (Math.round((s || 0) / 60) + ' min'); }
  function detail(l) {
    var h = '', i;
    for (i = 0; i < l.length; i++) h += '<div class="' + (l[i][2] ? 'et-d-or' : '') + '">' + l[i][0] + '<b>' + l[i][1] + '</b></div>';
    return h;
  }
  E.ecran('fin', {
    entree: 900,
    creer: function (el) {
      el.innerHTML = '<div class="et-fin-carte et-panneau et-eventail"><div class="et-fin-bandeau"></div><div class="et-fin-corps">' +
        '<div class="et-fin-pieces"></div>' +
        '<div class="et-fin-gros et-argent et-contour et-riche"></div><span class="et-fin-tampon" style="display:none"><b>Record</b><small>de l’Étoile</small></span>' +
        '<div class="et-fin-titre"></div><div class="et-fin-ligne"></div><div class="et-fin-detail"></div>' +
        '<div class="et-fin-equipe"></div><div class="et-fin-noms"></div><div class="et-fin-avis"></div>' +
        '<div class="et-fin-actions"><button class="et-btn et-btn-prim" data-action="fin_fermer"><i class="et-touche">E</i>Fermer</button></div>' +
        '</div></div>';
      el.addEventListener('click', function (ev) {
        var c = ev.target;
        while (c && c !== el) { if (c.getAttribute && c.getAttribute('data-action')) { E.action(c.getAttribute('data-action')); return; } c = c.parentNode; }
      });
    },
    maj: function (el, d, avant) {
      var police = d.camp === 'police', q = function (s) { return el.querySelector(s); };
      var bandeau = '', gros = null, titre = '', ligne = '', det = [], avis = '', i, h = '';
      el.className = el.className.replace(/\s*\bet-fin-(or|bleu|sobre)\b/g, '') + (d.reussi ? (police ? ' et-fin-bleu' : ' et-fin-or') : ' et-fin-sobre');
      if (!police && d.reussi) {
        bandeau = E.picto('etoile') + 'Casse réussi · L’Étoile';
        gros = d.part; ligne = 'Ta part, déjà sur toi.';
        det = [['Sorti du coffre', E.argent(d.butin || 0), 1], ['À bord', (d.abord || 0) + ' sur ' + (d.sur || 0)], ['Temps', E.duree(d.duree || 0)]];
        if (d.recherche) avis = '<span class="et-fin-avis et-avis-rouge">' + E.picto('sirene') + 'La police te recherche ' + heures(d.recherche) + '. Arrêté, tu perds la moitié de ta part.</span>';
      } else if (!police) {
        var r = RAISONS[d.raison] || RAISONS.equipe;
        bandeau = 'Le casse de L’Étoile';
        titre = r[0]; ligne = r[1] + ' Le butin retourne au coffre.';
        if (d.delai) avis = '<span class="et-fin-avis et-avis-lagon">' + E.picto('horloge') + 'Le Cerveau revient dans ' + heures(d.delai) + '.</span>';
      } else if (d.reussi) {
        bandeau = E.picto('menottes') + 'Casse déjoué · L’Étoile';
        gros = d.prime; ligne = 'Prime de la ville, pour chaque gendarme présent.';
        det = [['Braqueurs arrêtés', String(d.arretes || 0)], ['Coffre sauvé', E.argent(d.sauve || 0), 1], ['Otages libres', String(d.otages || 0)]];
      } else {
        bandeau = 'Le casse de L’Étoile';
        titre = 'Ils se sont envolés';
        ligne = (d.enFuite || 0) + ' braqueurs en fuite avec ' + E.argent(d.butin || 0) + '.';
        if (d.saisie) det = [['Ton sac saisi', E.argent(d.saisie, true), 1]];
        if (d.recherche) avis = '<span class="et-fin-avis et-avis-bleu">' + E.picto('menottes') + 'Recherchés ' + heures(d.recherche) + ' : arrête-les, la moitié de leur part est saisie.</span>';
      }
      q('.et-fin-bandeau').innerHTML = bandeau;
      q('.et-fin-titre').textContent = titre;
      q('.et-fin-ligne').textContent = ligne;
      q('.et-fin-detail').innerHTML = detail(det);
      var eq = d.equipe || [];
      for (i = 0; i < eq.length; i++) {
        var hors = eq[i].etat === 'tombe' || eq[i].etat === 'arrete' || eq[i].etat === 'rendu';
        h += '<div class="et-fin-membre' + (hors ? ' et-hors' : '') + '">' + E.carte(eq[i].masque, { mini: true, taille: 72, etat: eq[i].etat, toi: eq[i].toi, etoile: eq[i].etoile }) +
          '<b>' + (eq[i].toi ? 'Toi' : E.sur(String(eq[i].nom || '').split(' ')[0])) + '</b></div>';
      }
      q('.et-fin-equipe').innerHTML = h;
      h = '';
      var g = d.gendarmes || [];
      for (i = 0; i < g.length; i++) h += '<span>' + E.picto('menottes') + E.sur(g[i]) + '</span>';
      q('.et-fin-noms').innerHTML = h;
      q('.et-fin-avis').outerHTML = avis || '<div class="et-fin-avis"></div>';
      var somme = q('.et-fin-gros'), tampon = q('.et-fin-tampon');
      tampon.style.display = 'none';
      if (gros === null) { somme.textContent = ''; somme.removeAttribute('data-t'); if (!avant) E.son('fin_rate'); return; }
      if (avant) { E.texte(somme, E.argent(gros, true)); tampon.style.display = d.record ? '' : 'none'; return; }
      E.son(police ? 'fin_police' : 'fin_reussi');
      E.compter(0, gros, 1400, function (v) { E.texte(somme, E.argent(v, true)); }, function () {
        if (d.record) { tampon.style.display = ''; E.rejouer(tampon, 'et-pose', 600); E.son('tampon'); }
        if (E.fige) return;
        var boite = q('.et-fin-pieces'), k, p, n = 14;
        boite.innerHTML = '';
        for (k = 0; k < n; k++) {
          p = E.h('span', 'et-fin-piece' + (k % 2 ? ' et-p' : ''), '$');
          var angle = -Math.PI * (0.12 + 0.76 * (k / (n - 1))), portee = 300 + Math.random() * 260;
          p.style.setProperty('--dx', Math.round(Math.cos(angle) * portee) + 'px');
          p.style.setProperty('--dy', Math.round(Math.sin(angle) * portee) + 'px');
          p.style.setProperty('--rot', Math.round(-120 + Math.random() * 240) + 'deg');
          p.style.animationDelay = (k * 35) + 'ms';
          boite.appendChild(p);
        }
        setTimeout(function () { boite.innerHTML = ''; }, 2200);
      });
    },
    touche: function (el, t, bas) {
      if (bas && (t === 'E' || t === 'Escape')) { E.action('fin_fermer'); return true; }
      return false;
    },
    exemples: [
      { id: 'reussi', titre: 'Braqueur : casse réussi, record', fond: 'planque', d: { camp: 'braqueur', reussi: true, part: 599500, butin: 2398000, abord: 4, sur: 5, duree: 408, record: true, recherche: 600, equipe: E.essai.equipe(['abord', 'abord', 'abord', 'tombe', 'abord'], 0) } },
      { id: 'helico', titre: 'Braqueur : l’hélico est reparti sans toi', fond: 'toit', d: { camp: 'braqueur', reussi: false, raison: 'helico', delai: 7200, equipe: E.essai.equipe(['vivant', 'abord', 'abord', 'tombe', 'abord']) } },
      { id: 'arrete', titre: 'Braqueur : arrêté', fond: 'hall-rouge', d: { camp: 'braqueur', reussi: false, raison: 'arrete', delai: 7200, equipe: E.essai.equipe(['arrete', 'arrete', 'tombe', 'rendu', 'arrete']) } },
      { id: 'dejoue', titre: 'Police : casse déjoué', fond: 'rue-ferme', d: { camp: 'police', reussi: true, prime: 25000, arretes: 5, sauve: 2740000, otages: 7, gendarmes: E.essai.gendarmes } },
      { id: 'envoles', titre: 'Police : ils se sont envolés', fond: 'toit-vide', d: { camp: 'police', reussi: false, enFuite: 4, butin: 2398000, saisie: 30000, recherche: 600 } }
    ]
  });
})(window.Etoile);








(function (E) {
  'use strict';
  E.ecran('police', {
    classe: 'et-centre-h camp-police',
    entree: 600,
    creer: function (el) { el.innerHTML = '<div class="et-pol-boite"></div>'; },
    maj: function (el, d, avant) {
      var boite = el.querySelector('.et-pol-boite');
      E.classe(el, 'et-pol-saisie', d.mode === 'saisie');
      if (d.mode === 'saisie') {
        boite.innerHTML = '<span class="et-pol-ico">' + E.picto('sac') + '</span><div>' +
          '<div class="et-pol-titre et-argent et-contour" data-t="' + E.argent(d.prime || 0, true) + '">' + E.argent(d.prime || 0, true) + '</div>' +
          '<div class="et-pol-ligne">Sac saisi. Les ' + E.argent((d.sac || 0) - (d.prime || 0)) + ' restants retournent au coffre.</div></div>';
        if (!avant || avant.mode !== 'saisie') E.son('saisie');
        return;
      }
      boite.innerHTML = '<span class="et-pol-ico">' + E.picto('sirene') + '</span><div>' +
        '<div class="et-pol-titre">BRAQUAGE À L’ÉTOILE</div>' +
        '<div class="et-pol-ligne">' + (d.otages ? 'Le casino est bouclé. Des clients sont dedans.' : 'Des braqueurs masqués. Le casino se boucle.') + '</div></div>' +
        '<div class="et-pol-faits"><span class="et-pol-fait"><b>' + (d.braqueurs || 0) + '</b>braqueurs</span>' +
        (d.otages ? '<span class="et-pol-fait"><b>' + d.otages + '</b>otages</span>' : '') + '</div>' +
        '<span class="et-btn et-btn-sec"><i class="et-touche">E</i>GPS</span>';
      if (!avant || avant.mode !== d.mode) E.son('police_alerte');
    },
    touche: function (el, t, bas, d) {
      if (bas && t === 'E' && d.mode !== 'saisie') { E.action('police_gps'); return true; }
      return false;
    },
    exemples: [
      { id: 'alerte', titre: 'L’alerte : braquage à L’Étoile', fond: 'comico', d: { mode: 'alerte', braqueurs: 5 } },
      { id: 'otages', titre: 'Après le bouclage : les otages sont comptés', fond: 'rue-direct', d: { mode: 'alerte', braqueurs: 5, otages: 7 } },
      { id: 'saisie', titre: 'Un sac saisi : + 30 000 $', fond: 'sac-sol', d: { mode: 'saisie', prime: 30000, sac: 300000 } }
    ]
  });
})(window.Etoile);


















(function (E) {
  'use strict';
  var ACCORDS = {
    otage: { titre: 'Un otage contre une minute', braqueur: 'Tu relâches un otage. L’assaut recule d’une minute.', police: 'Ils relâchent un otage. L’assaut recule d’une minute.' },
    reddition: { titre: 'Rendez-vous', braqueur: 'Chacun choisit : se rendre, ou rester. Peine réduite.', police: 'Chaque braqueur choisit de se rendre ou non.' }
  };
  function btn(classe, touche, texte, action, arg) {
    return '<button class="et-btn et-btn-petit ' + classe + '" data-action="' + action + '"' + (arg ? ' data-arg="' + arg + '"' : '') + '><i class="et-touche">' + touche + '</i>' + texte + '</button>';
  }
  E.ecran('nego', {
    entree: 600,
    creer: function (el) {
      el.innerHTML = '<div class="et-ng-boite et-panneau"><div class="et-ng-tete"><span class="et-ng-rond">' + E.picto('telephone') + '</span>' +
        '<div class="et-ng-qui"><b></b><small></small></div><span class="et-voix"><i></i><i></i><i></i><i></i><i></i></span>' +
        '<span class="et-ng-etat"></span></div><div class="et-ng-corps"></div></div>';
      el.addEventListener('click', function (ev) {
        var c = ev.target;
        while (c && c !== el) { if (c.getAttribute && c.getAttribute('data-action')) { E.action(c.getAttribute('data-action'), c.getAttribute('data-arg') || undefined); return; } c = c.parentNode; }
      });
    },
    maj: function (el, d, avant) {
      var camp = d.camp || 'braqueur', police = camp === 'police', lui = d.lui || {}, a = ACCORDS[d.accord] || ACCORDS.otage, h = '', i;
      var corps = el.querySelector('.et-ng-corps'), etat = el.querySelector('.et-ng-etat');
      el.className = el.className.replace(/\s*\bcamp-\w+/g, '') + ' camp-' + camp;
      el.querySelector('.et-ng-qui b').textContent = police ? 'Les braqueurs' : 'Le négociateur';
      el.querySelector('.et-ng-qui small').textContent = (lui.nom || '') + (lui.role ? ' · ' + lui.role : '');
      E.classe(el, 'et-parle', !!d.parle && !E.fige);
      E.classe(E.scene(), 'et-au-telephone', !police);   
      E.rebours('nego', null);
      etat.innerHTML = '';
      E.classe(el, 'et-ng-libre', d.mode === 'libre');
      if (d.mode === 'libre') {
        
        el.querySelector('.et-ng-qui small').textContent = '';
        h = '<div class="et-ng-seul">' + btn('et-btn-bleu', 'N', 'Négocier avec les braqueurs', 'nego_prendre') + '</div>';
      } else if (d.mode === 'sonne') {
        etat.textContent = 'Ça sonne…';
        h = police
          ? '<div class="et-ng-seul">Tu appelles les braqueurs.' + btn('et-btn-sec', 'R', 'Raccrocher', 'nego_raccrocher') + '</div>'
          : '<div class="et-ng-seul">La gendarmerie veut te parler.' + btn('et-btn-prim', 'E', 'Décrocher', 'nego_decrocher') + btn('et-btn-sec', 'R', 'Refuser', 'nego_raccrocher') + '</div>';
        if (!avant || avant.mode !== 'sonne' || avant.sonneId !== d.sonneId) { E.rejouer(el, 'et-sonne', 2200); E.son('tel_sonne'); }
      } else if (d.mode === 'ligne') {
        var r = d.restants === undefined ? 3 : d.restants, pions = '';
        for (i = 0; i < 3; i++) pions += '<i class="' + (i < 3 - r ? 'et-pris' : '') + '"></i>';
        h = '<div class="et-ng-accords">' +
          '<button class="et-ng-accord' + (r <= 0 ? ' et-epuise' : '') + '" data-action="nego_proposer" data-arg="otage"><i class="et-touche">1</i><span><strong>Un otage contre une minute</strong>' +
          '<small><span class="et-ng-pions">' + pions + '</span>' + (r > 0 ? 'encore ' + r + ' fois' : 'plus possible') + '</small></span></button>' +
          '<button class="et-ng-accord" data-action="nego_proposer" data-arg="reddition"><i class="et-touche">2</i><span><strong>' + (police ? 'Rendez-vous' : 'On se rend') + '</strong>' +
          '<small>' + (police ? 'Chaque braqueur choisit.' : 'Chacun choisit. Peine réduite.') + '</small></span></button></div>';
      } else if (d.mode === 'propose') {
        var delai = d.delai || 10;
        h = '<div class="et-ng-prop"><div class="et-ng-prop-texte"><span class="et-etiquette">' + (police ? 'Ils proposent' : 'Il propose') + '</span>' +
          '<strong>' + a.titre + '</strong><small>' + a[camp] + '</small></div>' +
          '<span class="et-ng-decompte"><svg viewBox="0 0 62 62"><circle class="et-fond" cx="31" cy="31" r="26"/><circle class="et-reste" cx="31" cy="31" r="26"/></svg><b></b></span>' +
          btn(police ? 'et-btn-bleu' : 'et-btn-prim', 'E', 'Accepter', 'nego_accepter') + btn('et-btn-sec', 'R', 'Refuser', 'nego_refuser') + '</div>';
        if (!avant || avant.mode !== 'propose') E.son('nego_propose');
      } else if (d.mode === 'attente') {
        h = '<div class="et-ng-prop"><div class="et-ng-prop-texte"><span class="et-etiquette">Tu proposes</span><strong>' + a.titre + '</strong>' +
          '<small>' + (police ? 'Ils réfléchissent…' : 'Il réfléchit…') + '</small></div></div>';
      } else if (d.mode === 'accord') {
        h = '<div class="et-ng-issue et-ng-oui">' + E.picto('coche') + '<div><strong>Accord</strong><small>' +
          (d.accord === 'reddition' ? 'Les braqueurs peuvent se rendre.' : 'Un otage sort. L’assaut recule d’une minute.') + '</small></div></div>';
        if (!avant || avant.mode !== 'accord') E.son('nego_accord');
      } else if (d.mode === 'refus') {
        h = '<div class="et-ng-issue et-ng-non">' + E.picto('croix') + '<div><strong>Refusé</strong><small>' + a.titre + ' : c’est non.</small></div></div>]=]

