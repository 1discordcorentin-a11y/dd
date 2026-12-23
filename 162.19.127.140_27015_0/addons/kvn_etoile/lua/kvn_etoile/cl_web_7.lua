-- oink.industries
-- lua source: addons/kvn_etoile/lua/kvn_etoile/cl_web_7.lua


KvnEtoile.Web = KvnEtoile.Web or {}
KvnEtoile.Web[7] = [=[
';
        if (!avant || avant.mode !== 'refus') E.son('nego_refus');
      }
      if (corps.getAttribute('data-cle') !== h) {
        corps.innerHTML = h; corps.setAttribute('data-cle', h);
        if (avant) E.rejouer(corps, 'et-neuf', 300);
      }
      if (d.mode !== 'libre' && d.mode !== 'sonne') {
        
        etat.innerHTML = 'En ligne <b></b>' + (d.mode === 'ligne' || d.mode === 'attente' ? btn('et-btn-sec', 'R', 'Raccrocher', 'nego_raccrocher') : '');
        var debut = Date.now() - (d.duree || 0) * 1000, b = etat.querySelector('b');
        b.textContent = E.chrono(d.duree || 0);
        if (!E.fige) E.rebours('nego', 3600, function () { b.textContent = E.chrono((Date.now() - debut) / 1000 - .5); });
      }
      if (d.mode === 'propose') {
        var cercle = corps.querySelector('.et-reste'), nb = corps.querySelector('.et-ng-decompte b'), total = d.delai || 10;
        nb.textContent = String(total);
        if (!E.fige && cercle && (!avant || avant.mode !== 'propose')) {
          cercle.style.transition = 'none'; cercle.style.strokeDashoffset = '0';
          void cercle.getBoundingClientRect();
          cercle.style.transition = 'stroke-dashoffset ' + total + 's linear'; cercle.style.strokeDashoffset = '163.4';
          E.rebours('nego-delai', total, function (s) { var n = corps.querySelector('.et-ng-decompte b'); if (n) n.textContent = String(s); });
        } else if (E.fige && cercle) { cercle.style.strokeDashoffset = '49'; nb.textContent = String(Math.round(total * .7)); }
      } else { E.rebours('nego-delai', null); }
    },
    touche: function (el, t, bas, d) {
      if (!bas) return false;
      if (d.mode === 'libre' && t === 'N') { E.action('nego_prendre'); return true; }
      if (d.mode === 'sonne' && t === 'E' && d.camp !== 'police') { E.action('nego_decrocher'); E.son('tel_decroche'); return true; }
      if (d.mode === 'propose' && t === 'E') { E.action('nego_accepter'); return true; }
      if (d.mode === 'propose' && t === 'R') { E.action('nego_refuser'); return true; }
      if (d.mode === 'ligne' && t === '1') { E.action('nego_proposer', 'otage'); return true; }
      if (d.mode === 'ligne' && t === '2') { E.action('nego_proposer', 'reddition'); return true; }
      if (t === 'R' && d.mode !== 'libre') { E.action('nego_raccrocher'); E.son('tel_raccroche'); return true; }
      return false;
    },
    quitter: function () { E.rebours('nego', null); E.rebours('nego-delai', null); E.scene().classList.remove('et-au-telephone'); },
    exemples: (function () {
      var flic = { nom: 'Cne Lucas Morel', role: 'gendarmerie' }, chef = { nom: 'Thomas White', role: 'As de pique' };
      return [
        { id: 'libre', titre: 'Police : personne ne négocie', fond: 'comico', d: { camp: 'police', mode: 'libre' } },
        { id: 'sonne-police', titre: 'Police : ça sonne', fond: 'comico', d: { camp: 'police', mode: 'sonne', lui: chef } },
        { id: 'sonne', titre: 'Braqueur : le négociateur appelle', fond: 'hall-rouge', d: { camp: 'braqueur', mode: 'sonne', lui: flic } },
        { id: 'ligne', titre: 'Braqueur : en ligne, les deux accords', fond: 'hall-rouge', d: { camp: 'braqueur', mode: 'ligne', lui: flic, duree: 42, restants: 3, parle: true } },
        { id: 'ligne-police', titre: 'Police : en ligne (un échange déjà fait)', fond: 'comico', d: { camp: 'police', mode: 'ligne', lui: chef, duree: 96, restants: 2 } },
        { id: 'propose', titre: 'Braqueur : il propose un otage contre une minute', fond: 'hall-rouge', d: { camp: 'braqueur', mode: 'propose', accord: 'otage', lui: flic, duree: 58, delai: 10 } },
        { id: 'attente', titre: 'Police : tu as proposé, ils réfléchissent', fond: 'comico', d: { camp: 'police', mode: 'attente', accord: 'otage', lui: chef, duree: 58 } },
        { id: 'accord', titre: 'Accord : un otage sort, +1:00', fond: 'hall-rouge', d: { camp: 'braqueur', mode: 'accord', accord: 'otage', lui: flic, duree: 63 } },
        { id: 'reddition', titre: 'Braqueur : il propose « rendez-vous »', fond: 'hall-rouge', d: { camp: 'braqueur', mode: 'propose', accord: 'reddition', lui: flic, duree: 131, delai: 10 } },
        { id: 'refus', titre: 'Refusé', fond: 'comico', d: { camp: 'police', mode: 'refus', accord: 'reddition', lui: chef, duree: 140 } }
      ];
    })()
  });
})(window.Etoile);







(function (E) {
  'use strict';
  var TOUR = 879.6;
  E.ecran('meche', {
    entree: 400, sonEntree: 'meche_souffle',
    creer: function (el) {
      el.innerHTML = '<div class="et-mc-boite"><svg viewBox="0 0 340 340"><circle class="et-mc-bord" cx="170" cy="170" r="140"/><circle class="et-mc-fond" cx="170" cy="170" r="140"/>' +
        '<circle class="et-mc-reste" cx="170" cy="170" r="140"/></svg><span class="et-mc-nb et-contour"></span><span class="et-mc-mot et-contour"></span></div>';
    },
    maj: function (el, d) {
      var total = d.total || 5, reste = Math.max(0, Math.min(total, d.reste === undefined ? total : d.reste));
      var cercle = el.querySelector('.et-mc-reste'), nb = el.querySelector('.et-mc-nb');
      E.texte(el.querySelector('.et-mc-mot'), d.mot || 'RECULE');
      cercle.style.transition = 'none'; cercle.style.strokeDashoffset = String(TOUR * (1 - reste / total));
      if (!E.fige) {
        void cercle.getBoundingClientRect();
        cercle.style.transition = 'stroke-dashoffset ' + reste.toFixed(2) + 's linear'; cercle.style.strokeDashoffset = String(TOUR);
      }
      E.rebours('meche', reste, function (s) { E.texte(nb, String(Math.max(1, s))); E.rejouer(nb, 'et-bat', 500); E.son('meche_tic'); });
    },
    quitter: function () { E.rebours('meche', null); },
    exemples: [
      { id: 'cinq', titre: 'La charge est posée : 5', fond: 'rideau', d: { reste: 5, total: 5, mot: 'RECULE' } },
      { id: 'deux', titre: 'Plus que 2', fond: 'rideau', d: { reste: 2, total: 5, mot: 'RECULE' } },
      { id: 'dedans', titre: 'Vu de l’intérieur', fond: 'hall-rouge', d: { reste: 3, total: 5, mot: 'ÇA VA SAUTER' } }
    ]
  });
})(window.Etoile);







(function (E) {
  'use strict';
  E.ecran('banniere', {
    classe: 'et-centre-h',
    entree: 500,
    creer: function (el) {
      el.innerHTML = '<div class="et-ban-boite"><span class="et-ban-ico"></span><span class="et-ban-titre"></span>' +
        '<span class="et-ban-texte"></span><span class="et-ban-temps"></span><i class="et-ban-fin"></i></div>';
    },
    maj: function (el, d, avant) {
      var temps = el.querySelector('.et-ban-temps');
      el.className = el.className.replace(/\s*\bet-ban-(rouge|bleu|or|encre)\b/g, '') + ' et-ban-' + (d.ton || 'rouge');
      el.querySelector('.et-ban-ico').innerHTML = E.picto(d.picto || 'sirene');
      el.querySelector('.et-ban-titre').textContent = d.titre || '';
      el.querySelector('.et-ban-texte').textContent = d.texte || '';
      if (d.reste || d.reste === 0) E.rebours('banniere', d.reste, function (s) { temps.textContent = E.chrono(s); });
      else { E.rebours('banniere', null); temps.textContent = ''; }
      if (avant && avant.titre !== d.titre) { E.rejouer(el.querySelector('.et-ban-boite'), 'et-neuf', 450); E.son('ville_alerte'); }
    },
    quitter: function () { E.rebours('banniere', null); },
    exemples: [
      { id: 'alerte', titre: 'Braquage à L’Étoile, assaut dans 2:41', fond: 'ville', d: { ton: 'rouge', picto: 'sirene', titre: 'Braquage à L’Étoile', texte: 'Assaut dans', reste: 161 } },
      { id: 'assaut', titre: 'La gendarmerie donne l’assaut', fond: 'ville', d: { ton: 'bleu', picto: 'charge', titre: 'Assaut à L’Étoile', texte: 'La gendarmerie entre dans le casino.' } },
      { id: 'helico', titre: 'Un hélico se pose sur le casino', fond: 'ville', d: { ton: 'rouge', picto: 'helico', titre: 'Un hélico sur L’Étoile', texte: 'Il repart dans', reste: 38 } },
      { id: 'envoles', titre: 'Fini : ils se sont envolés', fond: 'ville', d: { ton: 'or', picto: 'etoile', titre: 'L’Étoile est décrochée', texte: 'Les braqueurs se sont envolés avec 2 398 000 $.' } },
      { id: 'dejoue', titre: 'Fini : casse déjoué', fond: 'ville', d: { ton: 'bleu', picto: 'menottes', titre: 'Casse déjoué', texte: 'La gendarmerie a arrêté les braqueurs de L’Étoile.' } }
    ]
  });
})(window.Etoile);












(function (E) {
  'use strict';
  var ETATS = { abord: ['Envolé', 1], vivant: ['En fuite', 1], tombe: ['Tombé', 0], arrete: ['Arrêté', 0], rendu: ['Rendu', 0] };
  E.ecran('journal', {
    entree: 800, sonEntree: 'journal_tombe',
    creer: function (el) {
      el.innerHTML = '<div class="et-jr-feuille"><div class="et-jr-tete">' + E.picto('etoile') + '<span class="et-jr-nom">KAVEN INFO</span>' +
        '<span class="et-jr-date"></span></div><div class="et-jr-regle"></div>' +
        '<div class="et-jr-titre"></div><div class="et-jr-chapo"></div>' +
        '<div class="et-jr-corps"><div class="et-jr-photo"><span class="et-jr-legende"></span></div><div class="et-jr-col"></div></div>' +
        '<div class="et-jr-pied"></div></div>' +
        '<button class="et-btn et-btn-sec et-btn-petit" data-action="journal_fermer"><i class="et-touche">E</i>Fermer</button>';
      el.addEventListener('click', function (ev) {
        var c = ev.target;
        while (c && c !== el) { if (c.getAttribute && c.getAttribute('data-action')) { E.action('journal_fermer'); return; } c = c.parentNode; }
      });
    },
    maj: function (el, d) {
      var q = function (s) { return el.querySelector(s); }, eq = d.equipe || [], g = d.gendarmes || [], h = '', i, e;
      q('.et-jr-date').textContent = d.date || '';
      
      
      var une = E.IMAGES_UNE || { reussi: 'images/une-reussi.jpg', rate: 'images/une-rate.jpg' };
      var photo = q('.et-jr-photo'), src = d.image || (d.reussi ? une.reussi : une.rate) || '';
      var img = photo.querySelector('img');
      if (!img) { img = new Image(); img.alt = ''; photo.insertBefore(img, photo.firstChild); }
      photo.style.display = src ? '' : 'none';
      if (src && img.getAttribute('src') !== src) img.src = src;
      if (d.reussi) {
        
        var rien = !(d.montant > 0);
        q('.et-jr-titre').textContent = rien ? 'Envolés, les mains vides' : 'Ils ont décroché l’Étoile';
        q('.et-jr-chapo').innerHTML = rien ? 'Les braqueurs ont quitté le toit du casino en hélico sans rien emporter, en ' + E.duree(d.duree || 0) + '.'
          : '<b>' + E.argent(d.montant || 0) + '</b> envolés par le toit du casino, en ' + E.duree(d.duree || 0) + '.';
        q('.et-jr-legende').textContent = d.legende || 'L’hélico des braqueurs quitte le toit de L’Étoile.';
        h = '<div class="et-jr-lab">Les braqueurs</div><div class="et-jr-liste">';
        for (i = 0; i < eq.length; i++) {
          e = ETATS[eq[i].etat] || ETATS.vivant;
          h += '<div class="et-jr-ligne">' + E.carte(eq[i].masque, { mini: true, taille: 50 }) + '<span class="et-jr-qui">' + E.sur(eq[i].nom) + '</span><small class="' + (e[1] ? 'et-jr-noir' : '') + '">' + e[0] + '</small></div>';
        }
        h += '</div>';
        q('.et-jr-pied').innerHTML = '<span>La gendarmerie les recherche encore.</span><span>Le casino rouvre ce soir.</span>';
      } else {
        
        
        
        var seuls = !g.length;
        q('.et-jr-titre').textContent = 'Casse déjoué à L’Étoile';
        q('.et-jr-chapo').innerHTML = (seuls ? 'Les braqueurs sont repartis les mains vides.' : 'La gendarmerie a arrêté les braqueurs.') +
          ' Le coffre est intact : <b>' + E.argent(d.coffre || 0) + '</b>.';
        q('.et-jr-legende').textContent = d.legende || (seuls ? 'Le casino L’Étoile, au lendemain du casse.' : 'Les gendarmes devant le casino, après l’assaut.');
        if (!seuls) {
          h = '<div class="et-jr-lab">Ils ont tenu</div><div class="et-jr-liste">';
          for (i = 0; i < g.length; i++) h += '<div class="et-jr-ligne"><i class="et-jr-badge">' + E.picto('menottes') + '</i><span class="et-jr-qui">' + E.sur(g[i]) + '</span></div>';
          h += '</div>';
        }
        h += '<div class="et-jr-lab"' + (seuls ? '' : ' style="margin-top:16px"') + '>Les braqueurs</div><div class="et-jr-main">';
        for (i = 0; i < eq.length; i++) {
          var etat = eq[i].etat;
          if (seuls && (etat === 'arrete' || etat === 'abord')) etat = 'vivant';
          h += E.carte(eq[i].masque, { mini: true, taille: 50, etat: etat });
        }
        h += '</div>';
        q('.et-jr-pied').innerHTML = '<span>' + (seuls ? 'Personne n’a été blessé.' : 'Tous les otages sont sortis sains et saufs.') + '</span><span>Le casino rouvre ce soir.</span>';
      }
      q('.et-jr-col').innerHTML = h;
    },
    touche: function (el, t, bas) {
      if (bas && (t === 'E' || t === 'Escape')) { E.action('journal_fermer'); return true; }
      return false;
    },
    exemples: [
      { id: 'reussi', titre: 'La une, casse réussi', fond: 'ville', d: { reussi: true, date: '10 novembre 2026', montant: 2398000, duree: 408, equipe: E.essai.equipe(['abord', 'abord', 'abord', 'tombe', 'abord']) } },
      { id: 'rate', titre: 'La une, casse raté : celle des gendarmes', fond: 'ville', d: { reussi: false, date: '10 novembre 2026', coffre: 2740000, gendarmes: E.essai.gendarmes, equipe: E.essai.equipe(['arrete', 'arrete', 'tombe', 'rendu', 'arrete']) } },
      { id: 'rate_seuls', titre: 'La une, casse raté sans gendarme (hélico manqué)', fond: 'ville', d: { reussi: false, date: '12 novembre 2026', coffre: 1308615, gendarmes: [], equipe: E.essai.equipe(['arrete', 'arrete', 'arrete']) } }
    ]
  });
})(window.Etoile);











(function (E) {
  'use strict';
  E.ecran('facade', {
    classe: 'et-monde',
    monde: { l: 1024, h: 512 },
    creer: function (el) {
      el.innerHTML = '<i class="et-fa-fond"></i><i class="et-fa-rais"></i>' +
        '<div class="et-fa-etat et-fa-e-jackpot"><span class="et-fa-astre">' + E.picto('etoile') + '</span>' +
        '<span class="et-fa-lab">JACKPOT DE LA MAISON</span><span class="et-fa-somme"></span></div>' +
        '<div class="et-fa-etat et-fa-e-direct"><div class="et-fa-vue"><span class="et-fa-live"><i></i>EN DIRECT</span><span class="et-fa-cam"></span></div>' +
        '<div class="et-fa-cote"><span class="et-fa-quoi">BRAQUAGE<br>EN COURS</span><span class="et-fa-quand"></span><span class="et-fa-chrono"></span><span class="et-fa-qui"></span></div></div>' +
        '<div class="et-fa-etat et-fa-e-ferme"><span class="et-fa-mot">FERMÉ</span><span class="et-fa-retour">Le casino rouvre dans<b></b></span></div>' +
        '<i class="et-fa-trame"></i>';
    },
    maj: function (el, d, avant) {
      var etat = d.etat || 'jackpot', somme = el.querySelector('.et-fa-somme');
      el.className = el.className.replace(/\s*\bet-fa-(jackpot|direct|ferme)\b/g, '') + ' et-fa-' + etat;
      E.rebours('facade', null);
      if (etat === 'jackpot') {
        var de = avant && avant.etat === 'jackpot' ? (avant.montant || 0) : (d.montant || 0);
        if (de !== d.montant) { E.rejouer(somme, 'et-monte', 500); E.compter(de, d.montant || 0, 900, function (v) { somme.textContent = E.argent(v); }); }
        else somme.textContent = E.argent(d.montant || 0);
      } else if (etat === 'direct') {
        var vue = el.querySelector('.et-fa-vue');
        vue.style.backgroundImage = d.image && d.image !== 'neige' ? 'url("' + d.image + '")' : '';
        el.querySelector('.et-fa-cam').textContent = d.image === 'neige' ? 'CAMÉRA DÉTRUITE' : (d.camera || '').toUpperCase();
        el.querySelector('.et-fa-quand').textContent = d.libelle || 'ASSAUT DANS';
        el.querySelector('.et-fa-qui').textContent = (d.braqueurs || 0) + ' braqueurs · ' + (d.otages || 0) + ' otages';
        E.rebours('facade', d.reste, function (s) { el.querySelector('.et-fa-chrono').textContent = E.chrono(s); });
      } else {
        E.rebours('facade', d.reste, function (s) { el.querySelector('.et-fa-retour b').textContent = E.chrono(s); });
      }
    },
    quitter: function () { E.rebours('facade', null); },
    exemples: [
      { id: 'jackpot', titre: 'Au repos : le jackpot de la maison', d: { etat: 'jackpot', montant: 2740000 } },
      { id: 'direct', titre: 'Pendant le casse : en direct', d: { etat: 'direct', libelle: 'ASSAUT DANS', reste: 161, braqueurs: 5, otages: 7, camera: 'Caméra du hall', image: 'fonds/cam-hall.jpg' } },
      { id: 'ferme', titre: 'Après le casse : fermé', d: { etat: 'ferme', reste: 30 } }
    ]
  });
})(window.Etoile);











(function (E) {
  'use strict';
  E.ecran('comico', {
    classe: 'et-monde',
    monde: { l: 1280, h: 720 },
    creer: function (el) {
      el.innerHTML = '<div class="et-co-tete"><span class="et-co-live"><i></i>EN DIRECT</span><span class="et-co-titre">CASINO L’ÉTOILE</span>' +
        '<span class="et-co-rebours"><span></span><b></b></span></div><div class="et-co-grille"></div><div class="et-co-pied"></div>';
    },
    maj: function (el, d) {
      var cams = d.cameras || [], h = '', i, c;
      for (i = 0; i < 4; i++) {
        c = cams[i] || { nom: '', neige: true };
        h += '<div class="et-co-cam' + (c.neige ? ' et-neige' : '') + '"' + (c.image && !c.neige ? ' style="background-image:url(\'' + c.image + '\')"' : '') + '>' +
          '<span class="et-co-vus' + (c.vus ? '' : ' et-zero') + '">' + E.picto('masque') + (c.vus || 0) + '</span>' +
          '<span class="et-co-perdue">CAMÉRA DÉTRUITE</span><span class="et-co-nom">' + E.sur((c.nom || '').toUpperCase()) + '</span></div>';
      }
      el.querySelector('.et-co-grille').innerHTML = h;
      el.querySelector('.et-co-rebours span').innerHTML = E.sur(d.libelle || 'ASSAUT DANS').replace(' ', '<br>');
      E.rebours('comico', d.reste, function (s) { el.querySelector('.et-co-rebours b').textContent = E.chrono(s); });
      el.querySelector('.et-co-pied').innerHTML =
        '<span class="et-co-fait et-rouge"><b>' + (d.braqueurs || 0) + '</b>braqueurs</span>' +
        '<span class="et-co-fait"><b>' + (d.otages || 0) + '</b>otages</span>' +
        '<span class="et-co-fait et-lagon"><b>' + (d.relaches || 0) + '</b>relâchés</span>';
    },
    quitter: function () { E.rebours('comico', null); },
    exemples: [
      { id: 'direct', titre: 'Les quatre caméras, une détruite', d: { libelle: 'ASSAUT DANS', reste: 161, braqueurs: 5, otages: 7, relaches: 0, cameras: [
        { nom: 'Hall', vus: 2, image: 'fonds/cam-hall.jpg' }, { nom: 'Caisse', vus: 0, neige: true },
        { nom: 'Coffre', vus: 3, image: 'fonds/cam-coffre.jpg' }, { nom: 'Toit', vus: 0, image: 'fonds/cam-toit.jpg' }] } },
      { id: 'nego', titre: 'Après un échange : un otage relâché, +1:00', d: { libelle: 'ASSAUT DANS', reste: 132, braqueurs: 5, otages: 6, relaches: 1, cameras: [
        { nom: 'Hall', vus: 1, image: 'fonds/cam-hall.jpg' }, { nom: 'Caisse', vus: 0, neige: true },
        { nom: 'Coffre', vus: 4, image: 'fonds/cam-coffre.jpg' }, { nom: 'Toit', vus: 0, image: 'fonds/cam-toit.jpg' }] } }
    ]
  });
})(window.Etoile);








(function (E) {
  'use strict';
  function cadran() {
    var s = '', k, a, x1, y1, x2, y2, cx = 320, cy = 292;
    function pt(angle, r) { var t = (angle - 90) * Math.PI / 180; return [cx + r * Math.cos(t), cy + r * Math.sin(t)]; }
    
    s += '<path d="M24 292a296 296 0 01592 0z" fill="#07111B"/>';
    s += '<path d="M34 292a286 286 0 01572 0z" fill="url(#etg-laiton)"/>';
    s += '<path d="M52 292a268 268 0 01536 0z" fill="#0F2A33"/>';
    s += '<path d="M60 292a260 260 0 01520 0" fill="none" stroke="#C9A45C" stroke-width="2.5"/>';
    for (k = 0; k <= 12; k++) {             
      a = -72 + k * 12; x1 = pt(a, 96); x2 = pt(a, 258);
      s += '<path d="M' + x1[0].toFixed(1) + ' ' + x1[1].toFixed(1) + 'L' + x2[0].toFixed(1) + ' ' + x2[1].toFixed(1) + '" stroke="#1B4652" stroke-width="3"/>';
    }
    s += '<path d="M146 292a174 174 0 01348 0" fill="none" stroke="#C9A45C" stroke-width="2" opacity=".7"/>';
    var arrets = [[-66, 'CASINO'], [-22, '−1'], [22, '−2'], [66, 'COFFRE']];
    for (k = 0; k < arrets.length; k++) {
      a = arrets[k][0]; x1 = pt(a, 232); y1 = pt(k === 0 ? -40 : (k === 3 ? 40 : a), k === 0 || k === 3 ? 150 : 190);
      s += '<circle cx="' + x1[0].toFixed(1) + '" cy="' + x1[1].toFixed(1) + '" r="9" fill="' + (k === 3 ? '#FFD166' : '#F4F7F3') + '" stroke="#07111B" stroke-width="3"/>';
      var gros = k === 0 || k === 3;
      s += '<text x="' + y1[0].toFixed(1) + '" y="' + (y1[1] + (gros ? 26 : 12)).toFixed(1) + '" text-anchor="middle" font-family="Titan One" font-size="' + (gros ? 30 : 34) + '" letter-spacing="1" fill="' + (k === 3 ? '#FFD166' : '#F4F7F3') + '" stroke="#07111B" stroke-width="6" stroke-linejoin="round" paint-order="stroke fill">' + arrets[k][1] + '</text>';
    }
    return '<svg class="et-ca-fond" viewBox="0 0 640 320" aria-hidden="true">' + s + '</svg>';
  }
  E.ecran('cabine', {
    classe: 'et-monde',
    monde: { l: 640, h: 320 },
    creer: function (el) {
      el.innerHTML = cadran() + '<i class="et-ca-lampe et-ca-lampe-g"></i><i class="et-ca-lampe et-ca-lampe-d"></i>' +
        '<span class="et-ca-aiguille"><i></i></span><i class="et-ca-moyeu"></i>';
    },
    maj: function (el, d, avant) {
      var p = Math.max(0, Math.min(1, d.progres || 0)), aig = el.querySelector('.et-ca-aiguille');
      aig.style.transitionDuration = (E.fige || !avant ? 0 : (d.duree || 6)) + 's';
      aig.style.transform = 'rotate(' + (-66 + 132 * p).toFixed(1) + 'deg)';
      var g = el.querySelector('.et-ca-lampe-g'), dr = el.querySelector('.et-ca-lampe-d');
      clearTimeout(el._t);
      function lampes() { E.classe(g, 'et-allumee', p <= 0.02); E.classe(dr, 'et-allumee', p >= 0.98); }
      if (avant && !E.fige && avant.progres !== d.progres) {
        g.classList.remove('et-allumee'); dr.classList.remove('et-allumee');
        E.son('asc_moteur');
        el._t = setTimeout(function () { lampes(); E.son('asc_ding'); }, (d.duree || 6) * 1000);
      } else lampes();
    },
    exemples: [
      { id: 'casino', titre: 'En haut : CASINO', d: { progres: 0 } },
      { id: 'descente', titre: 'En pleine descente', d: { progres: .58 } },
      { id: 'coffre', titre: 'Arrivée : COFFRE', d: { progres: 1 } }
    ]
  });
})(window.Etoile);













(function (E) {
  'use strict';
  var N = 60;
  function anneau(p, etat, surch) {
    var s = '', k, a0, a1, cx = 256, cy = 256, r0 = 179, r1 = 213, plein = Math.round(N * p);
    function pt(angle, r) { var t = (angle - 90) * Math.PI / 180; return (cx + r * Math.cos(t)).toFixed(1) + ' ' + (cy + r * Math.sin(t)).toFixed(1); }
    
    s += '<circle cx="256" cy="256" r="196" fill="none" stroke="#07111B" stroke-width="54" opacity=".86"/>';
    for (k = 0; k < N; k++) {
      a0 = k * 360 / N + 1.1; a1 = (k + 1) * 360 / N - 1.1;
      var coul = 'rgba(244,247,243,.16)';
      if (etat === 'perce') coul = '#FFD166';
      else if (k < plein) coul = etat === 'surchauffe' ? '#F06A5A' : (k > plein - 4 ? '#FFD9A0' : '#FF7A2E');
      s += '<path d="M' + pt(a0, r0) + 'L' + pt(a0, r1) + 'A' + r1 + ' ' + r1 + ' 0 0 1 ' + pt(a1, r1) + 'L' + pt(a1, r0) + 'A' + r0 + ' ' + r0 + ' 0 0 0 ' + pt(a0, r0) + 'z" fill="' + coul + '"/>';
    }
    for (k = 1; k <= 2; k++) {
      var fait = surch >= k || etat === 'perce';
      s += '<g transform="rotate(' + (k * 120) + ' 256 256)"><path d="M256 12l20 30h-40z" fill="' + (fait ? '#7FE8DC' : '#F4F7F3') + '" stroke="#07111B" stroke-width="6" stroke-linejoin="round"/></g>';
    }
    return s;
  }
  E.ecran('jauge', {
    classe: 'et-monde',
    monde: { l: 512, h: 640 },
    creer: function (el) {
      el.innerHTML = '<svg class="et-jg-svg" viewBox="0 0 512 512" aria-hidden="true"></svg>' +
        '<div class="et-jg-plaque"><span class="et-jg-nb"></span><span class="et-jg-lab"></span></div>';
    },
    maj: function (el, d) {
      var etat = d.etat || 'brule', p = Math.max(0, Math.min(1, d.progres || 0));
      el.className = el.className.replace(/\s*\bet-jg-(repos|brule|surchauffe|perce)\b/g, '') + ' et-jg-' + etat;
      el.querySelector('.et-jg-svg').innerHTML = anneau(p, etat, d.surchauffes || 0);
      var nb = el.querySelector('.et-jg-nb'), lab = el.querySelector('.et-jg-lab');
      nb.textContent = etat === 'perce' ? 'PERCÉ' : Math.round(p * 100) + ' %';
      lab.textContent = etat === 'surchauffe' ? 'SURCHAUFFE' : (etat === 'repos' ? 'POSE LA LANCE' : 'LANCE THERMIQUE');
    },
    exemples: [
      { id: 'repos', titre: 'Avant : pose la lance', d: { progres: 0, etat: 'repos' } },
      { id: 'brule', titre: 'La lance brûle : 47 %', d: { progres: .47, etat: 'brule', surchauffes: 1 } },
      { id: 'surchauffe', titre: 'Surchauffe à 66 %', d: { progres: .66, etat: 'surchauffe', surchauffes: 1 } },
      { id: 'perce', titre: 'Percé', d: { progres: 1, etat: 'perce', surchauffes: 2 } }
    ]
  });
})(window.Etoile);





(function (E) {
  'use strict';
  E.ecran('plaque', {
    classe: 'et-monde',
    monde: { l: 768, h: 256 },
    creer: function (el) {
      el.innerHTML = '<div class="et-pl-boite"><span class="et-pl-astre">' + E.diamant() + '</span>' +
        '<span class="et-pl-nom">L’ÉTOILE</span><span class="et-pl-valeur"></span></div>';
    },
    maj: function (el, d) {
      E.classe(el, 'et-pl-prise', !!d.prise);
      el.querySelector('.et-pl-valeur').textContent = d.prise ? 'DÉCROCHÉE' : E.argent(d.valeur || 0);
    },
    exemples: [
      { id: 'la', titre: 'L’Étoile est sur son socle', d: { valeur: 548000 } },
      { id: 'prise', titre: 'L’Étoile a été décrochée', d: { valeur: 548000, prise: true } }
    ]
  });
})(window.Etoile);







(function (E) {
  'use strict';
  E.ecran('records', {
    classe: 'et-monde',
    monde: { l: 1280, h: 720 },
    creer: function (el) {
      el.innerHTML = '<div class="et-rc-carte"><div class="et-rc-ruban">' + E.picto('etoile') + '<span>LES PLUS GROS CASSES</span>' + E.picto('etoile') + '</div>' +
        '<div class="et-rc-lignes"></div></div>';
    },
    maj: function (el, d) {
      var l = d.lignes || [], h = '', i, k, x;
      for (i = 0; i < 5; i++) {
        x = l[i];
        if (!x) { h += '<div class="et-rc-ligne et-rc-vide"><span class="et-rc-rang">' + (i + 1) + '</span><span class="et-rc-nom">Personne encore</span></div>'; continue; }
        var main = '';
        for (k = 0; k < (x.masques || []).length; k++) main += E.carte(x.masques[k], { mini: true, taille: 56 });   
        h += '<div class="et-rc-ligne' + (i === 0 ? ' et-premier' : '') + '"><span class="et-rc-rang">' + (i + 1) + '</span>' +
          '<span class="et-rc-main">' + main + '</span>' +
          '<span class="et-rc-nom">' + E.sur(x.chef) + '<small>' + E.sur(x.date || '') + ' · ' + (x.masques || []).length + ' à bord</small></span>' +
          '<span class="et-rc-somme">' + E.argent(x.montant || 0) + '</span></div>';
      }
      el.querySelector('.et-rc-lignes').innerHTML = h;
    },
    exemples: [
      { id: 'plein', titre: 'Cinq casses au mur', d: { lignes: [
        { chef: 'Thomas White', masques: ['pique', 'coeur', 'carreau', 'joker'], montant: 2398000, date: '10 nov.' },
        { chef: 'Sacha Morin', masques: ['coeur', 'trefle', 'de'], montant: 1950000, date: '8 nov.' },
        { chef: 'Inès Roche', masques: ['joker', 'pique', 'carreau', 'trefle', 'de'], montant: 1720000, date: '7 nov.' },
        { chef: 'Hugo Weber', masques: ['de', 'coeur', 'pique'], montant: 1400000, date: '5 nov.' },
        { chef: 'Mila Costa', masques: ['trefle', 'joker', 'coeur', 'pique', 'carreau', 'de'], montant: 1150000, date: '3 nov.' }] } },
      { id: 'debut', titre: 'Au début : un seul casse', d: { lignes: [{ chef: 'Thomas White', masques: ['pique', 'coeur', 'carreau', 'joker'], montant: 2398000, date: '10 nov.' }] } }
    ]
  });
})(window.Etoile);

</script>
<script>Etoile.IMAGES_MASQUES={"carreau": "data:image/webp;base64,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]=]

