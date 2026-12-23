-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/55-ecrans-web-027.lua
KAVEN=KAVEN or {}
KAVEN.EcransWeb=KAVEN.EcransWeb or {}
KAVEN.EcransWeb[27]=[====[

  
  function quandPret(jeton, fini) {
    var imgs = Array.prototype.slice.call(scene.querySelectorAll('img'));
    var reste = imgs.length + 1, fait = false;
    function un() { reste--; if (reste <= 0) fin(); }
    function fin() {
      if (fait || jeton !== enCours) return;
      fait = true;
      ajuster();
      requestAnimationFrame(function () { requestAnimationFrame(function () { if (jeton === enCours) fini(); }); });
    }
    imgs.forEach(function (im) {
      if (im.complete && im.naturalWidth > 0) return un();
      im.addEventListener('load', un);
      im.addEventListener('error', function () {
        var av = im.parentNode;
        if (av && av.classList && av.classList.contains('av')) av.innerHTML = '<div class="ini">?</div>';
        else if (im.parentNode) im.parentNode.removeChild(im);
        un();
      });
    });
    (document.fonts ? document.fonts.ready : Promise.resolve()).then(un);
    setTimeout(fin, 2500);
  }

  function chaque(sel, f) { Array.prototype.forEach.call(scene.querySelectorAll(sel), f); }

  
  
  
  
  
  function ajuster() {
    chaque('.ruban .titre, .panneau .gros, .statue .titre-st .t', function (el) {
      el.style.fontSize = '';
      el.style.lineHeight = '';
      var t = parseFloat(getComputedStyle(el).fontSize), lignes = el.querySelectorAll('span');
      function deborde() {
        if (!lignes.length) return el.scrollWidth > el.clientWidth + 1;
        for (var i = 0; i < lignes.length; i++) if (lignes[i].scrollWidth > el.clientWidth + 1) return true;
        return false;
      }
      while (deborde() && t > 18) { t -= 1; el.style.fontSize = t + 'px'; el.style.lineHeight = Math.round(t * 1.07) + 'px'; }
    });
    
    
    chaque('.rangee', function (r) {
      var tuiles = r.querySelectorAll('.sk:not(.plusn)'), plusn = r.querySelector('.sk.plusn'), i;
      if (!tuiles.length) return;
      for (i = 0; i < tuiles.length; i++) { tuiles[i].style.display = ''; tuiles[i].style.width = ''; }
      if (plusn) plusn.style.display = 'none';
      var total = Math.max(Number(r.getAttribute('data-total')) || 0, tuiles.length);
      var w = tuiles[0].offsetWidth, gap = parseFloat(getComputedStyle(r).columnGap) || 0;
      var place = Math.max(1, Math.floor((r.clientWidth + gap) / (w + gap)));
      if (total <= place) return;
      var garder = Math.min(tuiles.length, place - 1);
      for (i = garder; i < tuiles.length; i++) tuiles[i].style.display = 'none';
      if (!plusn) { plusn = document.createElement('span'); plusn.className = 'sk plusn'; r.appendChild(plusn); }
      plusn.style.display = '';
      plusn.style.height = tuiles[0].offsetHeight + 'px';
      plusn.textContent = '+' + (total - garder);
      
      var large = Math.floor((r.clientWidth - gap * (garder)) / (garder + 1));
      for (i = 0; i < garder; i++) tuiles[i].style.width = large + 'px';
      plusn.style.width = large + 'px';
    });
    chaque('.nom, .lois .maire .n, .mur .val', function (el) {
      el.style.fontSize = '';
      var t0 = parseFloat(getComputedStyle(el).fontSize), t = t0;
      while (el.scrollWidth > el.clientWidth + 1 && t > t0 * 0.7) { t -= 1; el.style.fontSize = t + 'px'; }
    });
    chaque('.lois .corps', function (corps) {
      
      if (corps.kavenLois == null) corps.kavenLois = corps.innerHTML; else corps.innerHTML = corps.kavenLois;
      var ol = corps.querySelector('ol');
      if (!ol) return;
      var min = Number(corps.getAttribute('data-min')) || 20, max = Number(corps.getAttribute('data-max')) || 44;
      function essayer(fs, cols) {
        corps.style.setProperty('--fs', fs + 'px');
        corps.style.setProperty('--lh', Math.round(fs * 1.24) + 'px');
        corps.style.setProperty('--pad', Math.round(fs * 0.4) + 'px');
        corps.style.setProperty('--gap', Math.round(fs * 0.34) + 'px');
        ol.className = cols === 2 ? 'deux' : '';
        return ol.scrollHeight <= corps.clientHeight + 1;
      }
      
      
      function chercher() {
        var lois = ol.querySelectorAll('li:not(.encore)').length;
        for (var fs = max; fs >= min; fs -= 2) {
          if (essayer(fs, 1)) return [fs, 1];
          if (lois > 1 && essayer(fs, 2)) return [fs, 2];
        }
        return null;
      }
      var choix = chercher(), cachees = 0;
      
      
      while (!choix && ol.querySelectorAll('li:not(.encore)').length > 1) {
        var lis = ol.querySelectorAll('li:not(.encore)');
        ol.removeChild(lis[lis.length - 1]);
        cachees++;
        var encore = ol.querySelector('li.encore');
        if (!encore) { encore = document.createElement('li'); encore.className = 'encore'; ol.appendChild(encore); }
        encore.textContent = '+ ' + cachees + (cachees > 1 ? ' autres lois' : ' autre loi') + ' · vise l’écran et appuie sur E';
        choix = chercher();
      }
      if (!choix) choix = [min, 2];
      essayer(choix[0], choix[1]);
    });
    ajusterStatue();
  }

  
  
  
  function ajusterStatue() {
    
    chaque('.statue .premier .n, .statue .suivants .nom', function (el) {
      var t = parseFloat(getComputedStyle(el).fontSize), min = el.classList.contains('n') ? 24 : 16, r = document.createRange();
      r.selectNodeContents(el);
      function large() { return r.getBoundingClientRect().width > el.getBoundingClientRect().width - 4; }
      while (large() && t > min) { t -= 1; el.style.fontSize = t + 'px'; }
    });
    
    chaque('.statue .premier .pts', function (el) {
      var b = el.querySelector('b'), t = b ? parseFloat(getComputedStyle(b).fontSize) : 0;
      var r2 = document.createRange(); r2.selectNodeContents(el);
      while (b && r2.getBoundingClientRect().width > el.getBoundingClientRect().width - 2 && t > 34) { t -= 2; b.style.fontSize = t + 'px'; b.style.lineHeight = Math.round(t * 1.08) + 'px'; }
    });
  }

  
  
  
  function reperes(e) {
    var s = scene.getBoundingClientRect(), k = s.width / e.l || 1, t = [];
    chaque('.direct i', function (el) {
      var r = el.getBoundingClientRect();
      t.push([(r.left - s.left + r.width / 2) / k, (r.top - s.top + r.height / 2) / k, r.width / k]);
    });
    return JSON.stringify(t);
  }

  

  
  var DOMAINES = {
    logistique: { nom: 'Logistique', lieu: 'Le port de Rockford', teinte: '#1F8F88',
      ic: '<path d="M3 8.5 12 4l9 4.5v8L12 21l-9-4.5z"/><path d="M3 8.5 12 13l9-4.5M12 13v8M7.5 6.2l9 4.6"/>' },
    btp: { nom: 'BTP', lieu: 'Le Chantier', teinte: '#B86A1E',
      ic: '<path d="M4 17h16M5 17v-2a7 7 0 0 1 14 0v2"/><path d="M10 8.3V5.5h4v2.8M12 5.5V3.5M3 20h18"/>' },
    boite: { nom: 'Boîte de nuit', lieu: 'Le club', teinte: '#7A4FC0',
      ic: '<path d="M5 4h14l-7 8z"/><path d="M12 12v7M8 20h8M15.5 6.5l3-3"/>' },
    immo: { nom: 'Immobilier', lieu: 'L’agence Lascaris', teinte: '#2E77B8',
      ic: '<path d="M3 11 12 4l9 7"/><path d="M5.5 9.5V20h13V9.5M10 20v-5.5h4V20"/>' },
    hotel: { nom: 'Hôtel', lieu: 'Le Castelmar', teinte: '#B0505E',
      ic: '<path d="M4 17h16M6 17a6 6 0 0 1 12 0"/><path d="M12 9V7.5M10.5 7.5h3M3 20h18"/>' },
    auto: { nom: 'Automobile', lieu: 'La concession', teinte: '#A6393A',
      ic: '<path d="M4 15.5 5.8 10a2 2 0 0 1 1.9-1.4h8.6a2 2 0 0 1 1.9 1.4l1.8 5.5"/><path d="M3.5 15.5h17v3.5h-17zM7 19v1.5M17 19v1.5M7.5 12.5h9"/>' }
  };
  function domaine(id) { return DOMAINES[id] || { nom: 'Entreprises', lieu: '', teinte: '#2E6F73', ic: DOMAINES.logistique.ic }; }

  
  function initiales(nom) {
    var mots = String(nom || '').replace(/n°\s*\d+/gi, ' ').split(/[\s'’\-]+/).filter(function (m) { return /[A-Za-zÀ-ÿ0-9]/.test(m) && !/^(de|du|des|la|le|les|et|à)$/i.test(m); });
    var t = mots.slice(0, 2).map(function (m) { return (m.match(/[A-Za-zÀ-ÿ0-9]/) || ['?'])[0].toUpperCase(); }).join('');
    return t || '?';
  }
  function anneau(j, r, teinte) {
    return '<div class="ent-lg' + (r <= 3 ? ' r' + r : '') + '"><i style="background:' + teinte + '">' + esc(initiales(j.n)) + '</i></div>';
  }
  function valeurEnt(cr, j) {
    if (cr === 'ca') return '<span class="or-v">' + court(j.v) + '</span>';
    return '<span class="sar-v">Niv. ' + nombre(j.l || 1) + '</span>' + (j.x > 0 ? '<span class="pres">' + ['', 'I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X'][Math.min(10, j.x)] + '</span>' : '');
  }
  function sousLigne(cr, j) {
    var t = [];
    if (j.p) t.push(esc(j.p));
    if (cr === 'niv' && j.x > 0) t.push('prestige ' + ['', 'I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X'][Math.min(10, j.x)]);
    return t.join(' · ');
  }
  
  var CRITERES_ENT = {
    ca: { titre: 'Chiffre d’affaires', court: 'Chiffre d’affaires', sous: 'de la semaine', classe: 'or', pied: 'Remis à zéro chaque lundi à 6 h', bref: 'cette semaine, remis à zéro lundi 6 h' },
    niv: { titre: 'Niveau et prestige', court: 'Niveau et prestige', sous: 'de l’entreprise', classe: 'sar', pied: 'Le prestige continue après le niveau 50', bref: 'prestige après le niveau 50' }
  };
  
  function rangEnt(r) { return r === 1 ? '1re' : r + 'e'; }
  function teteEnt(D, droite) {
    return '<div class="ent-tete"><div class="ent-ic"><svg viewBox="0 0 24 24" style="stroke:#7FE8DC">' + D.ic + '</svg></div>'
      + '<div class="ent-titre"><div class="t">' + esc(D.nom) + '</div><div class="s">Classement des entreprises · ' + esc(D.lieu) + '</div></div>' + droite + '</div>';
  }

  function entrepriseMur(e, d) {
    var D = domaine(d.dom), cr = d.cr === 'niv' ? 'niv' : 'ca', K = CRITERES_ENT[cr], l = d.liste || [];
    
    
    var h = '<div class="ent ent-m" style="left:10px;top:8px;width:' + (e.l - 20) + 'px;height:' + (e.h - 20) + 'px">'
      + teteEnt(D, '<div class="ent-crit"><div class="c ' + K.classe + '">' + K.court + '</div><div class="s">' + K.sous
        + '<span class="pts"><i' + (cr === 'ca' ? ' class="on"' : '') + '></i><i' + (cr === 'niv' ? ' class="on"' : '') + '></i></span></div></div>')
      + '<div class="ent-filet"></div>';
    if (!l.length) {
      h += '<div class="ent-vide"><div class="t">' + (cr === 'ca' ? 'Rien de vendu cette semaine' : 'Aucune entreprise pour l’instant') + '</div>'
        + '<div class="s">' + (cr === 'ca' ? 'La première mission vendue cette semaine prend la tête du classement.' : 'La première place est libre : les entreprises s’achètent à la Chambre de commerce, dans le hall de la mairie.') + '</div></div>';
      return h + '<div class="ent-pied"><span>' + K.pied + '</span><span>' + esc(D.nom) + '</span></div></div>';
    }
    h += '<div class="ent-podium">';
    for (var i = 0; i < 3 && i < l.length; i++) {
      var j = l[i], r = i + 1, s = sousLigne(cr, j);
      h += '<div class="ent-pod r' + r + (j.moi ? ' moi' : '') + '">' + '<span class="rg">' + r + '</span>' + anneau(j, r, D.teinte)
        + '<div class="q"><div class="nom2">' + esc(j.n) + '</div>' + (s ? '<div class="p">' + s + '</div>' : '') + '<div class="v">' + valeurEnt(cr, j) + '</div></div></div>';
    }
    
    for (var v = l.length; v < 3; v++) h += '<div class="ent-pod libre"><span class="rg">' + (v + 1) + '</span><div class="q"><div class="nom2">Place libre</div></div></div>';
    h += '</div>';
    if (l.length > 3) {
      h += '<div class="ent-suite">';
      for (var k = 3; k < 10 && k < l.length; k++) {
        var jj = l[k];
        h += '<div class="ent-l' + (jj.moi ? ' moi' : '') + '"><span class="pl">' + (k + 1) + '</span>' + anneau(jj, k + 1, D.teinte)
          + '<span class="nom">' + esc(jj.n) + '</span><span class="v">' + valeurEnt(cr, jj) + '</span></div>';
      }
      h += '</div>';
    } else {
      h += '<div class="ent-libre"><div class="t">Places 4 à 10 libres</div><div class="s">Une entreprise de plus dans le métier, et le tableau se remplit.</div></div>';
    }
    
    var toi = 0;
    for (var m = 0; m < 10 && m < l.length; m++) if (l[m].moi) { toi = m + 1; break; }
    return h + '<div class="ent-pied">' + (toi ? '<span class="toi">Ton entreprise : ' + rangEnt(toi) + '</span>' : '<span>' + K.pied + '</span>')
      + '<span>Appuie sur E pour les deux classements</span></div></div>';
  }

  function colonneEnt(cote, cr, l, teinte) {
    var K = CRITERES_ENT[cr];
    var h = '<div class="ent-col ' + cote + '"><div class="h"><b class="' + (cr === 'ca' ? 'or-v' : 'sar-v') + '">' + K.titre + '</b><span>' + K.bref + '</span></div>';
    if (!l.length) return h + '<div class="ent-libre"><div class="t">' + (cr === 'ca' ? 'Rien de vendu cette semaine' : 'Personne pour l’instant') + '</div><div class="s">La première place est libre.</div></div></div>';
    for (var i = 0; i < 10 && i < l.length; i++) {
      var j = l[i], r = i + 1, s = sousLigne(cr, j);
      h += '<div class="ent-l' + (r <= 3 ? ' r' + r : '') + (j.moi ? ' moi' : '') + '"><span class="pl">' + r + '</span>' + anneau(j, r, teinte)
        + '<div class="q"><span class="nom">' + esc(j.n) + '</span>' + (s ? '<div class="p">' + s + '</div>' : '') + '</div><span class="v">' + valeurEnt(cr, j) + '</span></div>';
    }
    return h + '</div>';
  }

  function entrepriseGrand(e, d) {
    var D = domaine(d.dom), m = e.marge;
    var toi = [];
    (d.ca || []).forEach(function (j, i) { if (j.moi) toi.push(rangEnt(i + 1) + ' au chiffre d’affaires'); });
    (d.niv || []).forEach(function (j, i) { if (j.moi) toi.push(rangEnt(i + 1) + ' au niveau'); });
    toi = toi.length ? 'Ton entreprise : ' + toi.join(', ') : '';
    return '<div class="ent ent-g" style="left:' + m + 'px;top:' + m + 'px;width:' + (e.l - m * 2) + 'px;height:' + (e.h - m * 2) + 'px">'
      + teteEnt(D, '<div class="ent-crit"><div class="c sar">Top 10</div>' + (toi ? '<div class="toi">' + toi + '</div>' : '') + '</div>') + '<div class="ent-filet" style="top:128px"></div>'
      + colonneEnt('g', 'ca', d.ca || [], D.teinte) + colonneEnt('d', 'niv', d.niv || [], D.teinte) + '</div>';
  }

  window.EcransOutils = { esc: esc, nombre: nombre, court: court, carte: carte, embleme: embleme, medaille: medaille,
    portrait: portrait, caseGain: caseGain, initiale: initiale, statueMur: statueMur, images: I };
  window.EcransDirect = window.EcransDirect || {};

  window.Ecrans = {
    
    caisses: function (u) { if (u) CAISSES = u; },
    
    
    direct: function (css, code) {
      var st = document.getElementById('direct-css');
      if (!st) { st = document.createElement('style'); st.id = 'direct-css'; document.head.appendChild(st); }
      st.textContent = css || '';
      window.EcransDirect = {};
      if (code) {
        try { (new Function('O', code))(window.EcransOutils); } catch (err) { if (window.console) console.log('KAVEN direct code : ' + err); }
      }
    },
    
    afficher: function (e, d) {
      enCours++;
      var jeton = enCours;
      e.marge = e.marge == null ? (e.mode === 'grand' ? 20 : 24) : e.marge;
      scene.style.width = e.l + 'px';
      scene.style.height = e.h + 'px';
      scene.style.zoom = e.zoom || 1;
      cadre.style.left = '0px';
      cadre.style.top = '0px';
      var h = e.type === 'lois' ? lois(e, d) : e.type === 'panneau' ? panneau(e, d)
        : e.type === 'affiche' ? afficheMur(e, d)
        : e.type === 'skins' ? (e.mode === 'grand' ? skinsGrand(e, d) : skinsMur(e, d))
        : e.type === 'statue' ? statueDirect(e, d)
        : e.type === 'entreprise' ? (e.mode === 'grand' ? entrepriseGrand(e, d) : entrepriseMur(e, d))
        : e.mode === 'grand' ? classementGrand(e, d) : classementMur(e, d);
      scene.innerHTML = h;
      ajuster();
      quandPret(jeton, function () {
        if (window.kavenecrans && window.kavenecrans.pret) window.kavenecrans.pret(e.id, e.jeton || jeton, reperes(e));
      });
      return jeton;
    },
    
    
    
    
    decaler: function (x, y, jeton) {
      cadre.style.left = (-x) + 'px';
      cadre.style.top = (-y) + 'px';
      requestAnimationFrame(function () { requestAnimationFrame(function () {
        if (window.kavenecrans && window.kavenecrans.decale) window.kavenecrans.decale(jeton);
      }); });
    }
  };
  if (window.kavenecrans && window.kavenecrans.charge) window.kavenecrans.charge(CONFIG.version || '');
  if (CONFIG.apercu) Ecrans.afficher(CONFIG.apercu.e, CONFIG.apercu.d);
})();
</script>
</body>
</html>
]====]

