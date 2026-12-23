-- oink.industries
-- lua source: addons/kvn_ferrailleur/lua/kvn_ferrailleur/cl_web_3.lua

KvnFerrailleur = KvnFerrailleur or {}
KvnFerrailleur.Web = KvnFerrailleur.Web or {}
KvnFerrailleur.Web[3] = [==[
      <div class="ligneClasse">
          <span class="badge" id="badge"><span id="lettre"></span></span>
          <span class="titan" id="nomClasse"></span>
          <span class="espace"></span>
          <span class="titan petit" id="points"></span>
        </div>
        <div class="jauge"><div id="jauge"></div></div>
        <div class="suite" id="suite"></div>
      </div>
    </aside>
    <section id="droite">
      <header id="tete">
        <div class="titre">Contrats</div>
        <div class="sous" id="sous"></div>
        <div class="espace"></div>
        <div class="pastille" id="renouveau"></div>
        <button class="fermer" data-a="fermer" aria-label="Fermer">
          <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#F06A5A" stroke-width="2.8" stroke-linecap="round"><path d="M6 6l12 12M18 6L6 18"></path></svg>
        </button>
      </header>
      <div id="liste"></div>
    </section>
  </div>
</div>
<script>












(function () {
  'use strict';
  var K = window.KavenFerrailleur = {};
  var d = null, recu = 0, attente = false, pris = null, achat = false;
  var photos = {}, portrait = null;

  function lua(action, data) {
    if (window.kaven && typeof window.kaven[action] === 'function') window.kaven[action](JSON.stringify(data || {}));
  }

  function el(tag, cls, texte) {
    var e = document.createElement(tag);
    if (cls) e.className = cls;
    if (texte !== undefined && texte !== null) e.textContent = String(texte);
    return e;
  }

  function argent(n) {
    n = Math.floor(Number(n) || 0);
    return String(n).replace(/\B(?=(\d{3})+(?!\d))/g, ' ') + ' $';
  }

  function duree(s) {
    s = Math.max(0, Math.floor(s));
    var m = Math.floor(s / 60), r = s % 60;
    return m + ':' + (r < 10 ? '0' : '') + r;
  }

  function reste(s) { return Math.max(0, (Number(s) || 0) - (Date.now() - recu) / 1000); }

  
  function teintes(hex) {
    hex = /^[0-9a-fA-F]{6}$/.test(hex || '') ? hex : '8FA9B0';
    var r = parseInt(hex.substr(0, 2), 16), g = parseInt(hex.substr(2, 2), 16), b = parseInt(hex.substr(4, 2), 16);
    var c = function (v) { return Math.round(v + (255 - v) * 0.3); };
    return { pleine: '#' + hex, claire: 'rgb(' + c(r) + ',' + c(g) + ',' + c(b) + ')', halo: 'rgba(' + r + ',' + g + ',' + b + ',.38)' };
  }

  function badge(lettre, hex) {
    var t = teintes(hex);
    var b = el('span', 'badge');
    b.style.background = 'linear-gradient(180deg,' + t.claire + ',' + t.pleine + ')';
    b.appendChild(el('span', null, lettre || '?'));
    return b;
  }

  var SVG_PERSO = '<svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="#FF9A5C" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="8" r="4"></circle><path d="M4 21c1.5-4 4.5-6 8-6s6.5 2 8 6"></path></svg>';
  var SVG_LIEU = '<svg width="17" height="17" viewBox="0 0 24 24" fill="#FF9A5C"><path d="M12 2a7 7 0 0 0-7 7c0 5.2 7 13 7 13s7-7.8 7-13a7 7 0 0 0-7-7zm0 9.5a2.5 2.5 0 1 1 0-5 2.5 2.5 0 0 1 0 5z"></path></svg>';
  var SVG_VOITURE = '<svg width="124" height="52" viewBox="0 0 240 100"><path d="M12 70 C12 60 18 54 32 51 L66 46 C82 31 104 24 130 24 C154 24 171 31 188 44 L216 50 C226 52 230 58 230 66 L230 72 C230 76 227 78 223 78 L208 78 C206 66 196 57 184 57 C172 57 162 66 160 78 L84 78 C82 66 72 57 60 57 C48 57 38 66 36 78 L18 78 C14 78 12 76 12 72 Z" fill="none" stroke="rgba(127,232,220,.35)" stroke-width="6" stroke-linejoin="round"></path><circle cx="60" cy="78" r="15" fill="none" stroke="rgba(127,232,220,.35)" stroke-width="6"></circle><circle cx="184" cy="78" r="15" fill="none" stroke="rgba(127,232,220,.35)" stroke-width="6"></circle></svg>';
  var SVG_CADENAS = '<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="$C" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><rect x="5" y="11" width="14" height="10" rx="2"></rect><path d="M8 11V8a4 4 0 0 1 8 0v3"></path></svg>';

  function info(svg, texte, fort) {
    var e = el('div', 'info');
    e.innerHTML = svg;
    var s = el('span');
    if (fort) {
      s.appendChild(document.createTextNode('à '));
      s.appendChild(el('b', null, texte));
    } else {
      s.textContent = texte;
    }
    e.appendChild(s);
    return e;
  }

  function vignette(c, verrou) {
    var t = teintes(c.teinte);
    var v = el('div', 'vignette');
    v.style.background = 'radial-gradient(ellipse at 50% 78%,' + t.halo + ' 0%,rgba(0,0,0,0) 66%),#071820';
    v.setAttribute('data-photo', String(c.id));
    v.innerHTML = SVG_VOITURE;
    var img = el('img');
    img.alt = '';
    if (verrou) img.style.filter = 'brightness(0) drop-shadow(0 0 1px ' + t.pleine + ') drop-shadow(0 0 1px ' + t.pleine + ')';
    img.onload = function () { img.className = 'vu'; var s = v.querySelector('svg'); if (s) s.style.display = 'none'; };
    if (photos[c.id]) img.src = photos[c.id];
    v.appendChild(img);
    return v;
  }

  
  function blocage() {
    if (!d) return 'attente';
    if (reste(d.recharge) > 0) return 'recharge';
    if ((d.police || 0) < (d.policeMin || 1)) return 'police';
    if ((d.actives || 0) >= (d.activesMax || 99)) return 'plein';
    if (pris !== null || d.enCours) return 'unseul';
    return null;
  }

  function ligne(c, enCours) {
    var verrou = !!c.verrou && !enCours;
    var l = el('div', 'ligne' + (verrou ? ' verrou' : ''));
    l.style.boxShadow = '0 4px 0 #06181F, inset 5px 0 0 ' + teintes(c.teinte).pleine;
    l.appendChild(vignette(c, verrou));
    var i = el('div', 'infos');
    var n = el('div', 'nomLigne');
    n.appendChild(badge(c.lettre, c.teinte));
    n.appendChild(el('span', 'nomVoiture' + (String(c.nom || '').length > 18 ? ' long' : ''), c.nom));
    i.appendChild(n);
    i.appendChild(info(SVG_PERSO, c.proprio || '?', true));
    i.appendChild(info(SVG_LIEU, c.lieu || 'en ville'));
    l.appendChild(i);
    var dr = el('div', 'droiteLigne');
    dr.appendChild(el('div', 'prime', argent(c.prime)));
    if (enCours) {
      var e = el('div', 'etiquette encours');
      e.setAttribute('data-reste', '1');
      e.textContent = 'En cours · ' + duree(enCours.reste());
      dr.appendChild(e);
      if (enCours.lacher) {
        var lb = el('button', 'lacher', 'Laisser tomber');
        lb.setAttribute('data-a', 'abandonner');
        dr.appendChild(lb);
      }
    } else if (verrou) {
      var t = teintes(c.teinte);
      var p = el('div', 'etiquette classe');
      p.style.borderColor = t.pleine;
      p.style.color = t.pleine;
      p.innerHTML = SVG_CADENAS.replace('$C', t.pleine);
      p.appendChild(document.createTextNode('Classe ' + (c.lettre || '')));
      dr.appendChild(p);
    } else {
      var b = el('button', 'btn', 'Voler');
      b.setAttribute('data-a', 'prendre');
      b.setAttribute('data-id', String(c.id));
      var bl = blocage();
      if (bl) b.disabled = true;
      if (bl === 'recharge') { b.className = 'btn attente'; b.textContent = duree(reste(d.recharge)); b.setAttribute('data-recharge', '1'); }
      dr.appendChild(b);
    }
    l.appendChild(dr);
    return l;
  }

  function rendreListe() {
    var liste = document.getElementById('liste');
    liste.innerHTML = '';
    if (!d) return;
    if (d.enCours) {
      
      var ec = d.enCours;
      liste.appendChild(ligne(ec, { reste: function () { return reste(ec.reste); }, lacher: true }));
      liste.appendChild(el('div', 'note', 'Livre-la au broyeur de la casse. Les autres contrats attendront.'));
      return;
    }
    var l = d.commandes || [];
    if (!l.length) {
      var v = el('div', 'vide');
      v.appendChild(el('div', 'grand', 'Aucune voiture à voler'));
      var p = el('div', 'petit');
      p.textContent = 'Personne n’a sorti de voiture en ville. Dès qu’une sort, le contrat tombe ici.';
      v.appendChild(p);
      liste.appendChild(v);
      return;
    }
    for (var i = 0; i < l.length && i < 3; i++) {
      var c = l[i];
      if (pris !== null && pris.id === c.id) {
        liste.appendChild(ligne(c, { reste: function () { return reste(pris.reste); } }));
      } else {
        liste.appendChild(ligne(c, null));
      }
    }
  }

  function rendreTete() {
    var s = document.getElementById('sous');
    var bl = blocage();
    s.className = 'sous';
    if (bl === 'recharge') { s.className = 'sous alerte'; s.textContent = 'Repasse dans ' + duree(reste(d.recharge)) + '.'; }
    else if (bl === 'police') { s.className = 'sous alerte'; s.textContent = 'Aucun gendarme en service : pas de vol.'; }
    else if (bl === 'plein') { s.className = 'sous alerte'; s.textContent = 'Trop de voitures disparaissent. Repasse plus tard.'; }
    else s.textContent = 'Vole-la, ramène-la à la casse.';
    var r = document.getElementById('renouveau');
    r.textContent = 'Nouveaux dans ';
    r.appendChild(el('b', null, duree(reste(d ? d.prochain : 0))));
  }

  function rendreCote() {
    if (!d) return;
    document.getElementById('replique').textContent = '« ' + (d.replique || '') + ' »';
    var t = teintes(d.teinteRang);
    var b = document.getElementById('badge');
    b.style.background = 'linear-gradient(180deg,' + t.claire + ',' + t.pleine + ')';
    document.getElementById('lettre').textContent = d.lettre || 'C';
    document.getElementById('nomClasse').textContent = 'Classe ' + (d.lettre || 'C');
    var pts = Math.max(0, Math.floor(d.points || 0));
    var j = document.getElementById('jauge');
    if (d.seuilSuivant !== undefined && d.seuilSuivant !== null) {
      document.getElementById('points').textContent = pts + ' / ' + d.seuilSuivant;
      var bas = d.seuil || 0, haut = d.seuilSuivant;
      j.style.width = Math.max(0, Math.min(100, ((pts - bas) / Math.max(1, haut - bas)) * 100)) + '%';
      j.style.background = 'linear-gradient(90deg,' + t.pleine + ',' + teintes(d.teinteSuivante).pleine + ')';
      var manque = Math.max(0, haut - pts);
      document.getElementById('suite').textContent = 'Encore ' + manque + (manque > 1 ? ' points' : ' point') + ' pour la classe ' + (d.lettreSuivante || '');
    } else {
      document.getElementById('points').textContent = String(pts);
      j.style.width = '100%';
      j.style.background = t.pleine;
      document.getElementById('suite').textContent = 'Tout en haut : toutes les voitures sont pour toi.';
    }
  }

  
  
  function rendreAchat() {
    var a = document.getElementById('achat');
    var c = d && d.crochet;
    if (!c || !c.prix) { a.className = 'achat'; return; }
    a.className = 'achat vu';
    var prix = document.getElementById('achatPrix');
    prix.textContent = argent(c.prix);
    prix.className = 'achatPrix' + (!c.possede && !c.assez ? ' cher' : '');
    var place = document.getElementById('achatAction');
    place.innerHTML = '';
    if (c.possede) {
      place.appendChild(el('span', 'etiquette surtoi', 'Sur toi'));
      return;
    }
    var b = el('button', 'btn petit', 'Acheter');
    b.setAttribute('data-a', 'acheter');
    if (!c.assez || achat) b.disabled = true;
    place.appendChild(b);
  }

  function poserPortrait() {
    if (!portrait) return;
    var p = document.getElementById('portrait');
    var img = p.querySelector('img');
    if (!img) {
      img = el('img');
      img.alt = '';
      img.onload = function () { img.className = 'vu'; var s = p.querySelector('svg'); if (s) s.style.display = 'none'; };
      p.appendChild(img);
    }
    if (img.getAttribute('src') !== portrait) img.src = portrait;
  }

  
  setInterval(function () {
    if (!d) return;
    rendreTete();
    var bl = blocage();
    var enc = document.querySelectorAll('[data-reste]');
    for (var i = 0; i < enc.length; i++) {
      var src = d.enCours ? d.enCours.reste : (pris ? pris.reste : 0);
      enc[i].textContent = 'En cours · ' + duree(reste(src));
    }
    var rech = document.querySelectorAll('[data-recharge]');
    if (rech.length && bl !== 'recharge') rendreListe();
    for (var k = 0; k < rech.length; k++) rech[k].textContent = duree(reste(d.recharge));
    var pr = document.querySelectorAll('[data-prochain]');
    for (var m = 0; m < pr.length; m++) pr[m].textContent = 'Nouveaux contrats dans ' + duree(reste(d.prochain)) + '.';
  }, 1000);

  function echelle() {
    var s = Math.min(window.innerWidth / 1920, window.innerHeight / 1080);
    var sc = document.getElementById('scene');
    sc.style.transform = 'translate(' + ((window.innerWidth - 1920 * s) / 2) + 'px,' + ((window.innerHeight - 1080 * s) / 2) + 'px) scale(' + s + ')';
  }
  window.addEventListener('resize', echelle);

  document.addEventListener('click', function (e) {
    var t = e.target;
    while (t && t !== document && !(t.getAttribute && t.getAttribute('data-a'))) t = t.parentNode;
    if (!t || t === document) return;
    var a = t.getAttribute('data-a');
    if (a === 'prendre') {
      if (attente || t.disabled) return;
      attente = true;
      var bs = document.querySelectorAll('.btn');
      for (var i = 0; i < bs.length; i++) bs[i].disabled = true;
      lua('prendre', { id: Number(t.getAttribute('data-id')) });
      setTimeout(function () { if (attente) { attente = false; rendreListe(); } }, 2500);
    } else if (a === 'acheter') {
      if (achat || t.disabled) return;
      achat = true;
      t.disabled = true;
      lua('acheter', {});
      setTimeout(function () { if (achat) { achat = false; rendreAchat(); } }, 2500);
    } else if (a === 'abandonner') {
      lua('abandonner', {});
    } else if (a === 'fermer') {
      lua('fermer', {});
    }
  });

  K.recevoir = function (genre, donnees) {
    donnees = donnees || {};
    if (genre === 'menu') {
      d = donnees;
      recu = Date.now();
      attente = false;
      pris = null;
      achat = false;
      rendreCote();
      rendreTete();
      rendreListe();
      rendreAchat();
    } else if (genre === 'photo') {
      if (donnees.id === undefined || !donnees.url) return;
      photos[donnees.id] = donnees.url;
      var vs = document.querySelectorAll('[data-photo="' + String(donnees.id) + '"] img');
      for (var i = 0; i < vs.length; i++) vs[i].src = donnees.url;
    } else if (genre === 'portrait') {
      if (!donnees.url) return;
      portrait = donnees.url;
      poserPortrait();
    } else if (genre === 'pris') {
      attente = false;
      
      if (d) { d.prochain = reste(d.prochain); d.recharge = 0; }
      recu = Date.now();
      pris = { id: donnees.id, reste: Number(donnees.reste) || 0 };
      rendreListe();
      rendreTete();
    } else if (genre === 'crochet') {
      achat = false;
      if (d) { d.crochet = donnees; rendreAchat(); }
    } else if (genre === 'sortir') {
      document.getElementById('panneau').className = 'sort';
    } else if (genre === 'reveiller') {
      var p = document.getElementById('panneau');
      p.className = 'entre';
      setTimeout(function () { p.className = ''; }, 20);
    }
  };

  echelle();
  lua('pret', {});
})();


</script>
</body>
</html>
]==]

