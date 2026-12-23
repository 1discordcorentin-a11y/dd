-- oink.industries
-- lua source: addons/kvn_interface/lua/kaven_tab_v3/cl_web_021.lua
KAVEN=KAVEN or {}
KAVEN.TabWeb=KAVEN.TabWeb or {}
KAVEN.TabWeb[21]=[====[
anifier); });
    else disposition();
    if (!visible) {
      arme = null;
      voulu = null;
      var a = document.activeElement; if (a && a.blur) a.blur();
      pont('keyboard', false);
      dessiner();
    }
  }
  function chercher() { var r = el('recherche'); demanderClavier(r); r.focus(); r.select(); }
  
  
  
  
  var echapChamp = 0;
  function echap() {
    var a = document.activeElement;
    if (a === el('recherche')) { echapChamp = Date.now(); a.value = ''; q = ''; a.blur(); dessiner(); }
    else if (a && a.classList && a.classList.contains('raison')) { echapChamp = Date.now(); desarmer(); a.blur(); }
  }

  var pret = false, lance = false;
  function prets() {
    if (pret) { pont('ready', String(CONFIG.version || '')); return; }
    if (lance) return;
    lance = true;
    var attente = [];
    if (document.fonts && document.fonts.ready) attente.push(document.fonts.ready);
    Object.keys(BADGES).forEach(function (k) {
      attente.push(new Promise(function (ok) { var i = new Image(); i.onload = ok; i.onerror = ok; i.src = BADGES[k]; if (i.complete) ok(); }));
    });
    Promise.all(attente).then(function () { pret = true; requestAnimationFrame(function () { pont('ready', String(CONFIG.version || '')); }); });
  }

  el('recherche').addEventListener('input', function () { q = sansAccents(this.value).trim(); el('liste').scrollTop = 0; dessiner(); });
  el('recherche').addEventListener('mousedown', function () { demanderClavier(this); });
  el('recherche').addEventListener('focus', function () { demanderClavier(this); });
  el('recherche').addEventListener('blur', rendreClavier);
  el('recherche').addEventListener('keydown', function (e) {
    
    if (e.key === 'Escape') { e.preventDefault(); e.stopPropagation(); echapChamp = Date.now(); this.value = ''; q = ''; this.blur(); dessiner(); }
  });
  el('lignes').addEventListener('click', clicFiche);
  document.querySelectorAll('.tri').forEach(function (n) {
    n.addEventListener('click', function () {
      var cle = n.getAttribute('data-tri');
      sens = cle === tri ? -sens : SENS_DEFAUT[cle];
      tri = cle; triLocal = Date.now();
      el('liste').scrollTop = 0;
      dessiner();
      pont('sort', tri, sens);
    });
  });
  el('liste').addEventListener('scroll', planifier, { passive: true });
  el('discord').addEventListener('click', function () { pont('action', 'discord', '', ''); });
  document.addEventListener('keydown', function (e) {
    var champ = document.activeElement && document.activeElement.tagName === 'INPUT';
    if (e.key === '/' && !champ) { e.preventDefault(); chercher(); return; }
    
    
    if (e.key === 'Tab') { e.preventDefault(); pont('tab'); return; }
    if (e.key === 'Escape' && !champ) { e.preventDefault(); if (Date.now() - echapChamp > 400) pont('close'); }
  });

  window.KavenTab = {
    ready: prets, receive: recevoir, resize: redimensionner, setVisible: montrer, search: chercher, escape: echap, refocus: reprendre, photo: photo,
    select: function (cle) { sel = String(cle); arme = null; dessiner(); },
    diagnostics: function () { return { version: CONFIG.version, ready: pret, visible: visible, scale: echelle, players: joueurs.length, rows: el('lignes').children.length, selected: sel, search: q, staff: staffVue, armed: arme && arme.action }; }
  };

  if (!APERCU) document.body.classList.add('jeu');
  if (APERCU && CONFIG.apercu) {
    document.body.classList.add('apercu');
    if (/(?:\?|&)sanskm=1(?:&|$)/.test(window.location.search)) document.body.classList.add('sanskm');
    if (CONFIG.apercu.fond) el('fond').src = CONFIG.apercu.fond;
    redimensionner(1);
    recevoir(CONFIG.apercu.donnees);
    if (CONFIG.apercu.choisi) KavenTab.select(CONFIG.apercu.choisi);
    montrer(true);
  }
})();
</script>
</body>
</html>
]====]

