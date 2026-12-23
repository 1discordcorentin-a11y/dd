-- oink.industries
-- lua source: addons/kvn_casier/lua/kvn_casier/web/cl_web_004.lua

KvnCasier.Web[4] = [==[ + '" data-id="' + r.id + '" title="' + esc(r.aide) + '"><span class="nm">' + esc(r.nom) + '</span><span class="ech">' + ech + '</span></button>';
      });
      h += '<div class="groupe-t" style="color:#F59ABD;margin-top:20px"><i></i>Définitif dès la 1re fois</div><div class="perms">';
      CFG.bans.forEach(function (r) {
        if (r.echelle.length !== 1) return;
        h += '<button class="rp' + (f.ids[0] === r.id ? ' choisie' : '') + '" data-id="' + r.id + '" title="' + esc(r.aide) + '">' + esc(r.nom) + '</button>';
      });
      h += '</div>';
      S.aideDefaut = 'Passe la souris sur une raison : sa définition s\'affiche ici. <b>Un ban plus court</b> ne remplace jamais un ban plus long déjà en cours.';
    }
    box.innerHTML = h;
    $('form-sous').innerHTML = S.aideDefaut;
    filtrer();
  }
  function filtrer() {
    var q = $('filtre').value.trim().toLowerCase();
    var el = $('raisons').querySelectorAll('.r,.rb,.rp');
    for (var i = 0; i < el.length; i++) {
      var t = el[i].textContent.toLowerCase() + ' ' + (el[i].getAttribute('title') || '').toLowerCase();
      el[i].classList.toggle('cache', !!q && t.indexOf(q) < 0 && !el[i].classList.contains('choisie'));
    }
  }
  $('filtre').addEventListener('input', filtrer);
  
  function raisonDe(id) {
    var l = CFG.warns.concat(CFG.bans);
    for (var i = 0; i < l.length; i++) if (l[i].id === id) return l[i];
    return null;
  }
  $('raisons').addEventListener('mouseover', function (e) {
    var b = e.target.closest('[data-id]');
    var r = b && raisonDe(b.getAttribute('data-id'));
    if (r) $('form-sous').innerHTML = '<b>' + esc(r.nom) + '</b> : ' + esc(r.aide);
  });
  $('raisons').addEventListener('mouseleave', function () { if (S.form) $('form-sous').innerHTML = S.aideDefaut || ''; });
  $('raisons').addEventListener('click', function (e) {
    var b = e.target.closest('[data-id]');
    if (!b || !S.form) return;
    var id = b.getAttribute('data-id'), f = S.form;
    if (f.genre === 'warn') {
      var i = f.ids.indexOf(id);
      if (i >= 0) f.ids.splice(i, 1);
      else if (f.ids.length >= CFG.fautesMax) { toast('Une scène = ' + CFG.fautesMax + ' fautes au plus.', false); return; }
      else f.ids.push(id);
    } else {
      f.ids = f.ids[0] === id ? [] : [id];
    }
    f.res = null; f.ok = false; f.message = null;
    dessinerRaisons();
    dessinerCharte();
    demanderApercu();
  });

  var apercuMinuterie = 0;
  function demanderApercu() {
    clearTimeout(apercuMinuterie);
    if (!S.form || !S.form.ids.length) return;
    S.form.attente = true;
    apercuMinuterie = setTimeout(function () {
      S.req = (S.req + 1) % 65000;
      lua({ op: 'apercu', genre: S.form.genre, cible: S.dossier.sid64, ids: S.form.ids, req: S.req });
    }, 120);
  }

  function dessinerCharte() {
    var f = S.form, h = '<div class="tt">Ce que dit la charte</div>';
    var r = f.res;
    if (!f.ids.length) h += '<div class="att">' + (f.genre === 'warn' ? 'Coche une faute : la gravité, les points et le palier s\'affichent ici.' : 'Choisis une raison : la durée du ban s\'affiche ici.') + '</div>';
    else if (!r) h += '<div class="att">' + (f.message ? esc(f.message) : 'Calcul…') + '</div>';
    else if (f.genre === 'warn') {
      var g = G[r.gravite];
      h += '<div class="res"><span class="gros" style="color:' + g.c + '">' + g.nom + '</span><span class="puce pts" style="font-size:15px;height:28px">+' + pts(r.points) + '</span></div>';
      h += '<div class="lignes">';
      var recid = '';
      if (r.recidive > 0) recid = ', déjà ' + r.recidive + ' fois active : ' + (r.gravite_base === r.gravite ? g.nom + ' reste ' + g.nom : G[r.gravite_base].nom + ' devient ' + g.nom);
      h += '<div><span>Faute : <b>' + esc(r.nom) + '</b>' + recid + '</span></div>';
      if (r.extrasNoms && r.extrasNoms.length) h += '<div><span>En plus : ' + esc(r.extrasNoms.join(', ')) + ' (+' + r.extrasNoms.length + ')</span></div>';
      h += '<div><span>Points : ' + r.avant + ' → <b>' + r.apres + '</b></span></div>';
      h += '<div><span>Actif jusqu\'au ' + jour(r.expire) + '</span></div>';
      h += '</div>';
      if (r.bloque) h += '<div class="alerte bloque">' + esc(r.bloque) + '</div>';
      else if (r.palier) h += '<div class="alerte ban">Palier de ' + r.palier.points + ' points franchi : ban de ' + duree(r.palier.minutes) + ', posé tout seul à la validation.</div>';
      else h += '<div class="alerte info">Prochain palier : ' + r.prochain.points + ' points, ban de ' + duree(r.prochain.minutes) + ' (encore ' + pts(r.prochain.manque) + ').</div>';
    } else {
      var perm = r.minutes === 0;
      h += '<div class="res"><span class="gros" style="color:' + (perm ? '#F59ABD' : '#F8907F') + '">' + (perm ? 'Définitif' : duree(r.minutes)) + '</span></div>';
      h += '<div class="lignes"><div><span>Raison : <b>' + esc(r.nom) + '</b></span></div>';
      h += '<div><span>' + (r.precedents > 0 ? 'Déjà ' + r.precedents + ' ban' + (r.precedents > 1 ? 's' : '') + ' pour cette raison en 2 mois : ' + r.rang + 'e cran de l\'échelle' : '1re fois en 2 mois : 1er cran de l\'échelle') + '</span></div></div>';
      if (r.bloque) h += '<div class="alerte bloque">' + esc(r.bloque) + '</div>';
      else if (r.couvert) h += '<div class="alerte info">Déjà banni plus longtemps : le ban est noté au casier, le plus long reste.</div>';
    }
    $('charte').innerHTML = h;
    majValider();
  }
  function majValider() {
    var f = S.form, v = $('valider');
    if (!f) return;
    var n = $('detail').value.trim().length;
    v.disabled = !(f.res && f.ok && n >= CFG.detailMin && !S.attente);
    v.textContent = f.genre === 'warn' ? (f.res && f.res.palier && f.ok ? 'Valider le warn et le ban de ' + duree(f.res.palier.minutes) : 'Valider le warn')
      : (f.res && f.ok ? (f.res.minutes === 0 ? 'Bannir définitivement' : 'Bannir ' + duree(f.res.minutes)) : 'Bannir');
    if (f.res && f.ok && n < CFG.detailMin) v.title = 'Décris ce qui s\'est passé (' + CFG.detailMin + ' caractères au moins).';
    else v.title = '';
  }
  $('detail').addEventListener('input', function () { $('compte').textContent = this.value.length + ' / ' + CFG.detailMax; majValider(); });
  $('valider').addEventListener('click', function () {
    var f = S.form;
    if (!f || this.disabled) return;
    S.attente = true;
    majValider();
    S.req = (S.req + 1) % 65000;
    lua({ op: 'sanction', genre: f.genre, cible: S.dossier.sid64, ids: f.ids, detail: $('detail').value.trim(), preuve: $('preuve').value.trim(), req: S.req });
  });

  
  var aClavier = false;
  function clavier(v) { if (aClavier !== v) { aClavier = v; lua({ op: 'clavier', oui: v }); } }
  document.addEventListener('mousedown', function (e) {
    var t = e.target;
    clavier(!!(t && (t.tagName === 'INPUT' || t.tagName === 'TEXTAREA')));
  }, true);
  document.addEventListener('keydown', function (e) {
    if (e.keyCode === 27) {
      e.preventDefault();
      Casier.echap();
    }
  });
  $('fermer').addEventListener('click', function () { lua({ op: 'fermer' }); });

  
  window.Casier = {
    pret: function () { lua({ op: 'pret', version: VERSION }); },
    echelle: function (s) { $('stage').style.transform = 'scale(' + s + ')'; },
    echap: function () {
      
      var t = Date.now();
      if (t - (S.echapT || 0) < 250) return;
      S.echapT = t;
      if (S.annul) { S.annul = null; dessinerLignes(); return; }
      if (S.form) { fermerForm(); return; }
      lua({ op: 'fermer' });
    },
    focus: function () { var a = document.activeElement; if (a && a.focus) a.focus(); },
    recevoir: function (m) {
      if (!m || !m.t) return;
      if (m.t === 'ouvrir') {
        S.droits = m.droits; S.serveur = m.serveur || 'rp'; S.enLigne = m.enLigne || []; S.recherche = [];
        S.dossier = m.dossier || null; S.onglet = 'warns'; S.form = null; S.annul = null; S.attente = false; S.ouvert = null;
        document.body.classList.remove('formulaire');
        document.body.classList.toggle('staff', !!S.droits.lire);
        document.body.classList.toggle('joueur', !S.droits.lire);
        $('sous').textContent = (S.serveur === 'norp' ? 'KAVEN NoRP' : 'KAVEN RP') + (S.droits.lire ? ' · warns et bannissements' : ' · mes warns et bannissements');
        $('cherche').value = m.recherche || '';
        $('form').style.display = 'none';
        dessinerJoueurs();
        dessinerFiche();
        if (m.recherche) lua({ op: 'chercher', texte: m.recherche });
        
        S.modeAttente = !S.dossier && (m.mode === 'warn' || m.mode === 'ban') ? m.mode : null;
        $('accueil').querySelector('b').textContent = S.modeAttente === 'warn' ? 'Qui veux-tu warn ?' : S.modeAttente === 'ban' ? 'Qui veux-tu bannir ?' : 'Choisis un joueur';
        if (S.dossier && (m.mode === 'warn' || m.mode === 'ban')) ouvrirForm(m.mode);
        else if (!S.dossier && S.droits.lire) setTimeout(function () { clavier(true); $('cherche').focus(); }, 30);
      } else if (m.t === 'dossier') {
        S.dossier = m.dossier; S.annul = null; S.ouvert = null;
        dessinerFiche();
        if (S.modeAttente && S.droits.sanctionner && S.dossier.sid64 !== S.droits.sid64) { var md = S.modeAttente; S.modeAttente = null; ouvrirForm(md); }
      } else if (m.t === 'recherche') {
        if (m.texte !== $('cherche').value.trim()) return;
        S.recherche = m.resultats || [];
        dessinerJoueurs();
      } else if (m.t === 'apercu') {
        if (!S.form || m.req !== S.req) return;
        S.form.res = m.res || null; S.form.ok = !!m.ok; S.form.message = m.message || null;
        dessinerRaisons();
        dessinerCharte();
      } else if (m.t === 'resultat') {
        S.attente = false;
        if (m.ok) {
          toast(m.message, true);
          if (m.dossier) S.dossier = m.dossier;
          if (m.enLigne) S.enLigne = m.enLigne;
          S.onglet = m.genre === 'ban' ? 'bans' : 'warns';
          S.form = null;
          document.body.classList.remove('formulaire');
          $('form').style.display = 'none';
          dessinerFiche();
        } else {
          toast(m.message || 'Refusé.', false);
          majValider();
        }
      } else if (m.t === 'annulation') {
        toast(m.message, !!m.ok);
        if (m.ok) S.annul = null;
        if (m.dossier && S.dossier && m.dossier.sid64 === S.dossier.sid64) { S.dossier = m.dossier; dessinerFiche(); }
      }
    }
  };
  window.Casier.pret();
})();
</script>
</body>
</html>
]==]

