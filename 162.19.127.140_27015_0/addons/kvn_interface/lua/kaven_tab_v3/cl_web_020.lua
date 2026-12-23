-- oink.industries
-- lua source: addons/kvn_interface/lua/kaven_tab_v3/cl_web_020.lua
KAVEN=KAVEN or {}
KAVEN.TabWeb=KAVEN.TabWeb or {}
KAVEN.TabWeb[20]=[====[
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"}};
(function () {
  var el = function (id) { return document.getElementById(id); };
  var BADGES = CONFIG.badges || {};
  var APERCU = /(?:\?|&)apercu=1(?:&|$)/.test(window.location.search);

  
  
  var CATS = { cit: { c: '#22C9BE', l: '#7FE8DC' }, gov: { c: '#4EA8F0', l: '#8CC8FF' }, crim: { c: '#F06A5A', l: '#F8907F' }, com: { c: '#FFD166', l: '#FFE29A' }, vip: { c: '#B78CF2', l: '#D2B8F7' } };
  
  
  
  var ACTS = [['bring', 'Bring', 'tp'], ['goto', 'Goto', 'tp'], ['return', 'Return', 'tp'], ['spectate', 'Spectate', 'tp'], ['freeze', 'Freeze', 'mod'], ['mutechat', 'Mute chat', 'mod'], ['gag', 'Mute voix', 'mod'], ['respawn', 'Respawn', 'mod'], ['journal', 'Logs', 'suivi'], ['warn', 'Avertir', 'suivi'],
    
    ['rembourser', 'Rembourser', 'suivi']];
  var COL = { tp: ['rgba(34,201,190,.14)', '#7FE8DC', 'rgba(127,232,220,.45)'], mod: ['rgba(255,209,102,.12)', '#FFD166', 'rgba(255,209,102,.45)'], suivi: ['rgba(240,106,90,.14)', '#F8907F', 'rgba(240,106,90,.55)'] };
  
  
  var ARMER = {};
  
  var GROUPES = { freeze: true, journal: true };
  
  
  
  
  var PALIERS = {
    vip: { mot: 'VIP', fond: 'linear-gradient(90deg,rgba(183,140,242,.28),rgba(183,140,242,.06))', bord: 'rgba(183,140,242,.7)', lueur: '0 0 18px rgba(183,140,242,.25)', pastille: 'linear-gradient(135deg,#D2B8F7,#B78CF2)', halo: 'rgba(183,140,242,.6)', texte: '' },
    plus: { mot: 'VIP+', fond: 'linear-gradient(90deg,rgba(245,195,74,.26),rgba(183,140,242,.10) 55%,rgba(183,140,242,.04))', bord: 'rgba(245,195,74,.75)', lueur: '0 0 18px rgba(245,195,74,.25)', pastille: 'linear-gradient(135deg,#FFE7A3,#F5C34A)', halo: 'rgba(245,195,74,.6)', texte: 'g-plus' },
    elite: { mot: 'ÉLITE', fond: 'linear-gradient(90deg,rgba(227,238,244,.24),rgba(179,199,211,.10) 55%,rgba(179,199,211,.04))', bord: 'rgba(227,238,244,.8)', lueur: '0 0 18px rgba(200,220,235,.28)', pastille: 'linear-gradient(135deg,#FFFFFF,#B3C7D3)', halo: 'rgba(200,220,235,.65)', texte: 'g-elite' },
    
    
    
    
    gold: { carte: true, mot: 'GOLD', fond: 'linear-gradient(90deg,rgba(245,195,74,.26),rgba(245,195,74,.09) 55%,rgba(245,195,74,.03))', bord: 'rgba(245,195,74,.75)', lueur: '0 0 18px rgba(245,195,74,.25)', pastille: 'linear-gradient(135deg,#FFF0C2,#F5C34A 55%,#D9971F)', pastilleC: '#3A2600', halo: 'rgba(245,195,74,.75)', texte: 'g-gold' },
    platine: { carte: true, mot: 'PLATINE', fond: 'linear-gradient(90deg,rgba(227,238,244,.24),rgba(179,199,211,.10) 55%,rgba(179,199,211,.04))', bord: 'rgba(227,238,244,.8)', lueur: '0 0 18px rgba(200,220,235,.28)', pastille: 'linear-gradient(135deg,#FFFFFF,#D3E0E8 55%,#9FB6C4)', pastilleC: '#1D2E38', halo: 'rgba(220,235,245,.8)', texte: 'g-platine' },
    black: { carte: true, mot: 'BLACK', fond: 'linear-gradient(90deg,rgba(5,6,9,.6),rgba(16,18,24,.42) 50%,rgba(255,150,220,.10) 76%,rgba(122,242,214,.07) 90%,rgba(138,180,255,.05))', bord: 'rgba(255,211,110,.85)', lueur: '0 0 20px rgba(255,150,220,.22),0 0 12px rgba(122,242,214,.14)', pastille: 'linear-gradient(180deg,rgba(255,255,255,.17),rgba(255,255,255,.04) 46%,rgba(255,255,255,0) 54%),linear-gradient(100deg,#2C2E36,#0C0D11 46%,#17191F)', pastilleC: '#FFD36E', iri: true, motClasse: 'mot-or', pastilleClasse: 'noire', ombre: '0 0 0 1px rgba(5,6,9,.6),0 2px 6px rgba(0,0,0,.45),0 0 12px rgba(255,150,220,.2)', texte: 'g-black', nom: 'g-black' },
    legende: { mot: 'LÉGENDE', fond: 'linear-gradient(90deg,rgba(255,122,198,.24),rgba(255,211,110,.14) 35%,rgba(122,242,214,.10) 65%,rgba(138,180,255,.05))', bord: 'rgba(255,211,110,.8)', lueur: '0 0 22px rgba(255,150,220,.35)', pastille: 'linear-gradient(90deg,#ff7ac6,#ffd36e,#7af2d6,#8ab4ff)', halo: 'rgba(255,150,220,.65)', texte: 'g-legende' }
  };
  function palier(p) { return p.vip ? (PALIERS[p.palier] || PALIERS.vip) : null; }
  
  
  var SOI = [['noclip', 'Noclip', 'Couper le noclip'], ['cloak', 'Invisible', 'Redevenir visible'], ['god', 'Invincible', 'Redevenir mortel'], ['return', 'Revenir', ''],
    
    ['annonce', 'Faire une annonce', '']];

  var joueurs = [], parCle = new Map(), lignes = new Map(), ordre = '', vus = [];
  
  var tri = 'grade', sens = 1, triLocal = 0;
  var SENS_DEFAUT = { grade: 1, nom: 1, niv: -1, km: -1, ping: 1 };
  var sel = null, q = '', visible = false, echelle = 1, staffVue = false, droits = {};
  var arme = null;        
  var finReflet = 0;      
  var retours = {};       
  var monnaie = '$', collator = new Intl.Collator('fr', { sensitivity: 'base', numeric: true });

  function pont(nom) {
    if (APERCU) return;
    var k = window.kavenboard;
    if (!k || typeof k[nom] !== 'function') return;
    try { k[nom].apply(k, Array.prototype.slice.call(arguments, 1)); } catch (_) {}
  }
  function texte(n, t) { t = String(t == null ? '' : t); if (n.textContent !== t) n.textContent = t; }
  function style(n, prop, v) { if (n.style.getPropertyValue(prop) !== v) n.style.setProperty(prop, v); }
  function montre(n, oui, mode) { style(n, 'display', oui ? (mode || 'block') : 'none'); }
  function nombre(v, d) { v = Number(v); return isFinite(v) ? v : (d || 0); }
  function couleur(v, d) { return /^#[0-9a-f]{6}$/i.test(String(v)) ? v : d; }
  function sansAccents(s) { return String(s || '').normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase(); }
  function badge(id) { return BADGES[id] || BADGES['12-membre'] || ''; }
  function urlBadge(id) { var b = badge(id); return b ? 'url(' + b + ')' : 'none'; }
  function argent(n) { return String(Math.floor(Math.max(0, nombre(n)))).replace(/\B(?=(\d{3})+(?!\d))/g, ' ') + ' ' + monnaie; }
  
  function initiales(nom) {
    var ini = String(nom).split(/[\s_\-.]+/).map(function (w) { return w.replace(/[^A-Za-zÀ-ÿ0-9]/g, ''); }).filter(Boolean).slice(0, 2).map(function (w) { return w[0]; }).join('').toUpperCase();
    return ini || '?';
  }
  function session(s) {
    s = Math.max(0, Math.floor(nombre(s)));
    var h = Math.floor(s / 3600), m = Math.floor((s % 3600) / 60);
    return (h ? h + ' h ' : '') + m + ' min';
  }
  function echapper(s) { return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]; }); }

  function propre(p) {
    var cat = CATS[p.cat] ? p.cat : 'cit';
    var ping = Math.max(0, Math.round(nombre(p.ping)));
    
    var jc = couleur(p.jobC, null);
    return {
      cle: String(p.key), nom: String(p.name || 'Habitant'), metier: String(p.job || ''), cat: cat, c: jc || CATS[cat].c, cl: jc || CATS[cat].l,
      grade: String(p.role || 'Membre'), gradeC: couleur(p.roleC, '#9DB7BD'), badge: String(p.badge || '12-membre'), ord: nombre(p.ord, 11),
      staff: !!p.staff, vip: !!p.vip, palier: String(p.palier || ''), moi: !!p.me, nouveau: !!p.isNew, bot: !!p.bot, soi: p.soi || null,
      
      cadre: Math.min(4, Math.max(0, Math.floor(nombre(p.cadre)))),
      niv: Math.max(0, Math.floor(nombre(p.lvl))), k: Math.max(0, Math.floor(nombre(p.k))), m: Math.max(0, Math.floor(nombre(p.d))),
      ping: ping, pingC: ping < 50 ? '#22C9BE' : ping < 100 ? '#FFD166' : '#F06A5A', argent: nombre(p.money, -1),
      steam: String(p.steam || ''), session: nombre(p.session), muet: !!p.muted, gele: !!p.frozen, muetChat: !!p.chatMuted, muetVoix: !!p.voiceMuted,
      
      titre: String(p.titre == null ? '' : p.titre).slice(0, 48), titreC: couleur(p.titreC, '#9DB7BD'), reflet: p.titreE === 'reflet'
    };
  }

  

  function creerLigne(cle) {
    var n = document.createElement('div');
    n.style.cssText = 'border-radius:14px;border:2px solid transparent;transition:background .2s;margin-bottom:2px';
    n.innerHTML =
      '<div class="ligne-tete grille">' +
        '<span class="ini" style="width:36px;height:36px;border-radius:50%;background:#0F2A33;border:2px solid;display:grid;place-items:center;font-weight:700;font-size:13px;box-sizing:border-box"><span class="ini-t"></span></span>' +
        '<div class="qui"><div class="qui-l">' +
          '<span class="nom" style="font-weight:700;font-size:19px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis"></span>' +
          '<span class="metier" style="display:none;flex:0 1 auto;max-width:45%;font-size:14px;font-weight:700;white-space:nowrap;overflow:hidden;text-overflow:ellipsis"></span>' +
          '<span class="toi" style="display:none;font-size:12px;font-weight:700;color:#0F2A33;background:#7FE8DC;border-radius:999px;padding:1px 9px;flex:none">toi</span>' +
          '<span class="neuf" style="display:none;font-size:12px;font-weight:700;color:#0F2A33;background:#FFD166;border-radius:999px;padding:1px 9px;flex:none">NOUVEAU</span>' +
          '<span class="vip" style="display:none;font-family:\'Titan One\';font-size:12px;letter-spacing:.06em;color:#0F2A33;background:linear-gradient(135deg,#D2B8F7,#B78CF2);border-radius:999px;padding:2px 10px;flex:none;box-shadow:0 0 10px rgba(183,140,242,.6)">VIP</span>' +
        '</div><span class="titre"></span></div>' +
        '<span style="display:flex;align-items:center;gap:10px;min-width:0"><span class="badge" style="width:34px;height:34px;flex:none;display:block;background:center/contain no-repeat"></span><span class="grade" style="font-size:15px;font-weight:700;white-space:nowrap;overflow:hidden;text-overflow:ellipsis"></span></span>' +
        '<span class="ins"><span class="ins-i"></span><span class="ins-n"><span></span><span></span><span class="niv"></span></span></span>' +
        '<span class="km" style="font-size:15px;font-weight:700;text-align:center;white-space:nowrap"><span class="kills" style="color:#F4F7F3"></span><span style="color:rgba(244,247,243,.35)"> / </span><span class="morts" style="color:rgba(244,247,243,.6)"></span></span>' +
        '<span class="ping" style="font-size:15px;font-weight:700;text-align:right;white-space:nowrap"></span>' +
      '</div>' +
      '<div class="fiche" style="display:none"></div>';
    var L = { n: n, cle: cle, fiche: n.querySelector('.fiche'), sig: '' };
    ['ini', 'qui', 'nom', 'metier', 'toi', 'neuf', 'vip', 'titre', 'badge', 'grade', 'niv', 'kills', 'morts', 'ping'].forEach(function (c) { L[c] = n.querySelector('.' + c); });
    L.iniT = n.querySelector('.ini-t');
    
    L.titre.addEventListener('animationend', function () { L.titre.classList.remove('passe'); });
    L.ins = n.querySelector('.ins'); L.insN = n.querySelector('.ins-n'); L.insC = L.insN.querySelectorAll('span');
    n.firstChild.addEventListener('click', function () { choisir(cle); });
    lignes.set(cle, L);
    return L;
  }

  function majLigne(L, p) {
    var choisie = sel === p.cle, pal = palier(p);
    
    style(L.n, 'background', choisie ? 'rgba(127,232,220,.13)' : pal ? pal.fond : p.moi ? 'rgba(34,201,190,.1)' : 'transparent');
    style(L.n, 'border-color', choisie ? 'rgba(127,232,220,.55)' : pal ? pal.bord : p.moi ? 'rgba(34,201,190,.35)' : 'transparent');
    style(L.n, 'box-shadow', pal && !choisie ? pal.lueur : 'none');
    var carte = !!(pal && pal.carte);
    
    L.n.classList.toggle('iri', !!(pal && pal.iri && !choisie));
    style(L.ini, 'border-color', p.c); style(L.ini, 'color', p.cl); texte(L.iniT, initiales(p.nom)); poserPhoto(L);
    texte(L.nom, p.nom);
    
    var classeNom = 'nom' + (pal && pal.nom ? ' ' + pal.nom : '');
    if (L.nom.className !== classeNom) L.nom.className = classeNom;
    
    var voitMetier = staffVue && !p.moi && !!p.metier;
    montre(L.metier, voitMetier, 'inline');
    if (voitMetier) { style(L.metier, 'color', p.cl); texte(L.metier, p.metier); }
    montre(L.toi, p.moi); montre(L.neuf, p.nouveau); montre(L.vip, !!pal);
    
    L.qui.classList.toggle('t', !!p.titre);
    if (p.titre) { style(L.titre, 'color', p.titreC); texte(L.titre, p.titre); }
    var reflet = !!(p.titre && p.reflet);
    if (L.titre.classList.contains('reflet') !== reflet) { L.titre.classList.toggle('reflet', reflet); if (!reflet) L.titre.classList.remove('passe'); }
    style(L.titre, 'background-image', reflet ? 'linear-gradient(100deg,' + p.titreC + ' 43%,#FFF3C4 47%,#FFFFFF 50%,#FFF3C4 53%,' + p.titreC + ' 57%)' : 'none');
    if (pal) {
      var classeMot = pal.motClasse || (pal.iri ? 'mot-iri' : '');
      var html = classeMot ? '<span class="' + classeMot + '">' + echapper(pal.mot) + '</span>' : echapper(pal.mot);
      if (L.vip.innerHTML !== html) L.vip.innerHTML = html;
      L.vip.classList.toggle('iri', !!pal.iri);
      L.vip.classList.toggle('noire', pal.pastilleClasse === 'noire');
      style(L.vip, 'background', pal.pastille); style(L.vip, 'color', pal.pastilleC || '#0F2A33');
      style(L.vip, 'border', pal.pastilleB || '0'); style(L.vip, 'padding', pal.pastilleB ? '1px 9px' : '2px 10px');
      style(L.vip, 'box-shadow', pal.ombre || '0 0 10px ' + pal.halo);
    }
    style(L.badge, 'background-image', urlBadge(p.badge));
    
    style(L.badge, 'width', carte ? '40px' : '34px');
    var classe = 'grade' + (pal && pal.texte ? ' ' + pal.texte : '');
    if (L.grade.className !== classe) L.grade.className = classe;
    style(L.grade, 'color', p.gradeC); texte(L.grade, p.grade);
    
    var metal = p.cadre === 1 ? 'ins m1' : p.cadre === 2 ? 'ins m2' : p.cadre === 4 ? 'ins m4' : 'ins';
    if (L.ins.className !== metal) L.ins.className = metal;
    var chiffres = String(p.niv), classeN = chiffres.length > 2 ? 'ins-n n3' : 'ins-n';
    if (L.insN.className !== classeN) L.insN.className = classeN;
    for (var c = 0; c < L.insC.length; c++) texte(L.insC[c], chiffres);
    texte(L.kills, p.k); texte(L.morts, p.m);
    style(L.ping, 'color', p.bot ? '#8FA3AA' : p.pingC); texte(L.ping, p.bot ? 'BOT' : p.ping + ' ms');
    if (choisie) majFiche(L, p);
    else if (L.fiche.style.display !== 'none') { L.fiche.style.display = 'none'; L.fiche.innerHTML = ''; L.sig = ''; }
  }

  

  function bouton(action, libelle, css, classe) {
    return '<span data-a="' + action + '" class="' + (classe || '') + '" style="' + css + '">' + echapper(libelle) + '</span>';
  }
  function retour(cle, action) {
    var r = retours[cle + ':' + action];
    return r && r.fin > Date.now() ? r.texte : null;
  }
  function actionsStaff(p) {
    return ACTS.map(function (a, i) {
      var id = a[0], kind = a[2], on = arme && arme.cle === p.cle && arme.action === id;
      if (id === 'rembourser' && (droits.rembourser !== true || p.bot)) return '';
      
      var c = COL[kind], lib = a[1];
      if (id === 'freeze' && p.gele) lib = 'Unfreeze';
      if (id === 'mutechat' && p.muetChat) lib = 'Unmute chat';
      if (id === 'gag' && p.muetVoix) lib = 'Unmute voix';
      if (on) lib = 'Confirmer ' + a[1].toLowerCase() + ' ?';
      var fait = retour(p.cle, id); if (fait && !on) lib = fait;
      var interdit = p.moi || droits[id] === false || (p.bot && id === 'warn');
      var css = 'cursor:pointer;white-space:nowrap;font-weight:700;font-size:13px;border-radius:9px;padding:6px ' + (droits.rembourser === true ? '8px' : '10px') + ';background:' + (on ? '#F06A5A' : c[0]) + ';color:' + (on ? '#0F2A33' : c[1]) + ';border:2px solid ' + (on ? '#F06A5A' : c[2]) + ';margin-left:' + (GROUPES[id] ? '10px' : '0') + ';transition:all .15s ease-out';
      return bouton('staff:' + id, lib, css, 'b-staff' + (interdit ? ' off' : ''));
    }).join('');
  }
  function actionsSoi(p) {
    var s = p.soi || {};
    return SOI.map(function (a) {
      var id = a[0], actif = !!s[id], lib = actif && a[2] ? a[2] : a[1];
      if (id === 'annonce' && droits.annonce !== true) return '';
      var fait = retour(p.cle, 'moi:' + id); if (fait) lib = fait;
      var css = 'cursor:pointer;white-space:nowrap;font-weight:700;font-size:14px;border-radius:9px;padding:6px 12px;background:' + (actif ? '#7FE8DC' : 'rgba(34,201,190,.14)') + ';color:' + (actif ? '#0F2A33' : '#7FE8DC') + ';border:2px solid ' + (actif ? '#7FE8DC' : 'rgba(127,232,220,.45)') + ';margin-left:' + (id === 'return' || id === 'annonce' ? '10px' : '0');
      return bouton('moi:' + id, lib, css, 'b-soi' + (droits[id] === false ? ' off' : ''));
    }).join('');
  }
  function formulaire(p) {
    if (!arme || arme.cle !== p.cle) return '';
    var place = arme.action === 'report' ? 'Pourquoi tu le signales ?' : 'Raison (facultatif)';
    var h = '<div class="form" style="display:flex;align-items:center;gap:8px;flex-wrap:wrap;background:rgba(8,24,32,.45);border-radius:12px;padding:8px 12px">';
    h += '<input class="raison" type="text" maxlength="120" autocomplete="off" spellcheck="false" placeholder="' + place + '" style="flex:1;min-width:220px;background:rgba(8,24,32,.4);border:none;outline:none;border-radius:999px;padding:7px 16px;color:#F4F7F3;font-family:\'Fredoka\';font-size:14px;font-weight:500">';
    h += '<span style="font-size:12px;font-weight:600;color:rgba(244,247,243,.55);white-space:nowrap">Entrée pour valider · Échap pour annuler</span></div>';
    return h;
  }
  function signature(p) {
    return [p.badge, p.gradeC, p.grade, p.palier, JSON.stringify(p.soi), p.metier, p.cl, p.steam, session(p.session), p.muet, p.gele, p.muetChat, p.muetVoix, p.moi, p.bot, staffVue, JSON.stringify(droits),
      SOI.map(function (a) { return retour(p.cle, 'moi:' + a[0]); }).join(','),
      arme && arme.cle === p.cle ? arme.action + ':' + arme.minutes : '', retour(p.cle, 'copy'), retour(p.cle, 'report'), ACTS.map(function (a) { return retour(p.cle, a[0]); }).join(',')].join('|');
  }
  function majFiche(L, p) {
    var sig = signature(p);
    if (L.fiche.style.display === 'none') L.fiche.style.display = 'block';
    if (sig === L.sig) return;
    
    
    var champ = L.fiche.querySelector('input.raison'), valeur = champ ? champ.value : '', focus = champ && document.activeElement === champ;
    L.sig = sig;
    var copie = retour(p.cle, 'copy'), signale = retour(p.cle, 'report'), armeReport = arme && arme.cle === p.cle && arme.action === 'report';
    var h = '<div style="display:flex;flex-direction:column;gap:8px;padding:2px 14px 12px 64px">';
    h += '<div style="display:flex;align-items:center;gap:12px">';
    h += '<span style="width:44px;height:44px;flex:none;display:block;background:' + urlBadge(p.badge) + ' center/contain no-repeat;filter:drop-shadow(0 0 12px ' + p.gradeC + '88)"></span>';
    h += '<div style="display:flex;flex-direction:column;line-height:1.2;min-width:0;flex:1"><span class="' + ((palier(p) || {}).texte || '') + '" style="font-family:\'Titan One\';font-size:17px;color:' + p.gradeC + ';white-space:nowrap">' + echapper(p.grade) + '</span><span style="font-size:14px;font-weight:600;color:rgba(244,247,243,.75);white-space:nowrap;overflow:hidden;text-overflow:ellipsis">' + (p.metier ? '<span style="color:' + p.cl + ';font-weight:700">' + echapper(p.metier) + '</span> · en jeu depuis ' : 'En jeu depuis ') + session(p.session) + '</span></div>';
    if (!p.bot) {
      h += bouton('profile', 'PROFIL STEAM', 'flex:none;white-space:nowrap;background:linear-gradient(135deg,#7FE8DC,#22C9BE);color:#0F2A33;font-family:\'Titan One\';font-size:14px;border-radius:11px;padding:8px 14px;border:3px solid #0F2A33;box-shadow:0 4px 0 #0F2A33;cursor:pointer', 'b-profil');
      h += bouton('copy', copie || 'Copier SteamID', 'flex:none;white-space:nowrap;font-weight:700;font-size:14px;border-radius:11px;padding:8px 12px;border:2px solid rgba(127,232,220,.4);cursor:pointer', 'b-simple');
      if (!p.moi) {
        h += bouton('mute', p.muet ? 'Rétablir sa voix' : 'Couper sa voix', 'flex:none;white-space:nowrap;font-weight:700;font-size:14px;border-radius:11px;padding:8px 12px;border:2px solid rgba(127,232,220,.4);cursor:pointer', 'b-simple');
        h += bouton('report', armeReport ? 'Envoyer le signalement' : (signale || 'Signaler'), 'flex:none;white-space:nowrap;color:#F8907F;font-weight:700;font-size:14px;border-radius:11px;padding:8px 12px;border:2px solid rgba(240,106,90,.55);cursor:pointer', 'b-signaler' + (armeReport ? ' arme' : ''));
      }
    }
    h += '</div>';
    if (armeReport) h += formulaire(p);
    if (staffVue && p.moi) {
      h += '<div style="display:flex;align-items:center;gap:8px;flex-wrap:wrap;background:rgba(8,24,32,.45);border-radius:12px;padding:8px 12px">';
      h += '<span style="display:flex;align-items:center;gap:6px;font-size:11px;letter-spacing:.14em;font-weight:700;color:#7FE8DC;margin-right:6px"><span style="width:8px;height:8px;border-radius:50%;background:#7FE8DC;display:block"></span>TOI</span>';
      h += actionsSoi(p) + '</div>';
    } else if (staffVue) {
      
      h += '<div style="display:flex;align-items:center;gap:6px;flex-wrap:wrap;background:rgba(8,24,32,.45);border-radius:12px;padding:8px 12px">';
      h += '<span style="display:flex;align-items:center;gap:6px;font-size:11px;letter-spacing:.14em;font-weight:700;color:#FFD166;margin-right:6px"><span style="width:8px;height:8px;border-radius:50%;background:#FFD166;display:block"></span>STAFF</span>';
      h += actionsStaff(p) + '</div>';
      if (arme && arme.cle === p.cle && arme.action !== 'report') h += formulaire(p);
    }
    h += '</div>';
    L.fiche.innerHTML = h;
    var nouveau = L.fiche.querySelector('input.raison');
    if (nouveau) {
      nouveau.value = valeur;
      brancherChamp(nouveau);
      if (focus || (arme && arme.focus)) { if (arme) arme.focus = false; demanderClavier(nouveau); nouveau.focus(); }
    }
  }

  
  
  
  
  
  
  var voulu = null;
  function demanderClavier(champ) { voulu = champ; pont('keyboard', true); }
  function reprendre() { if (voulu && voulu.isConnected && document.activeElement !== voulu) voulu.focus(); }
  
  
  function rendreClavier() {
    setTimeout(function () {
      var a = document.activeElement;
      if (!a || a.tagName !== 'INPUT') { voulu = null; pont('keyboard', false); }
    }, 0);
  }

  function brancherChamp(champ) {
    champ.addEventListener('mousedown', function () { demanderClavier(champ); });
    champ.addEventListener('focus', function () { demanderClavier(champ); });
    champ.addEventListener('blur', rendreClavier);
    champ.addEventListener('keydown', function (e) {
      if (e.key === 'Enter') { e.preventDefault(); valider(); }
      else if (e.key === 'Escape') { e.preventDefault(); e.stopPropagation(); echapChamp = Date.now(); desarmer(); champ.blur(); }
      e.stopPropagation();
    });
  }

  

  function choisir(cle) {
    sel = sel === cle ? null : cle;
    arme = null;
    dessiner();
  }
  function desarmer() { if (arme) { arme = null; dessiner(); } }
  function marquer(cle, action, t, ms) { retours[cle + ':' + action] = { texte: t, fin: Date.now() + (ms || 1600) }; setTimeout(dessiner, (ms || 1600) + 30); }
  function valider() {
    if (!arme) return;
    var p = parCle.get(arme.cle); if (!p) { arme = null; dessiner(); return; }
    var champ = document.querySelector('.fiche input.raison');
    var raison = champ ? champ.value.trim() : '';
    if (arme.action === 'report' && !raison) { if (champ) { champ.focus(); champ.style.boxShadow = '0 0 0 2px #F06A5A'; } return; }
    var a = arme.action, extra = JSON.stringify({ raison: raison, minutes: arme.minutes });
    arme = null;
    if (champ) champ.blur();
    if (a === 'report') { pont('action', 'report', p.cle, extra); marquer(p.cle, 'report', 'Signalé ✓', 2500); }
    else { pont('action', 'staff:' + a, p.cle, extra); }
    dessiner();
  }
  function clicFiche(e) {
    var b = e.target.closest('[data-a]'); if (!b) return;
    var ligne = e.target.closest('.fiche'); if (!ligne) return;
    var p = parCle.get(sel); if (!p) return;
    var a = b.getAttribute('data-a');
    if (b.classList.contains('off')) return;
    if (a === 'profile' || a === 'copy' || a === 'mute') {
      arme = null;
      pont('action', a, p.cle, '');
      if (a === 'copy') marquer(p.cle, 'copy', 'SteamID copié');
      if (a === 'mute') p.muet = !p.muet;
      dessiner();
      return;
    }
    if (a === 'report') {
      if (arme && arme.cle === p.cle && arme.action === 'report') { valider(); return; }
      arme = { cle: p.cle, action: 'report', minutes: 0, focus: true }; dessiner(); return;
    }
    if (a.indexOf('moi:') === 0) {
      arme = null;
      pont('action', a, p.cle, '');
      var ce = a.slice(4), s = p.soi || (p.soi = {});
      if (ce === 'noclip' || ce === 'cloak' || ce === 'god') s[ce] = !s[ce];
      else if (ce !== 'annonce') marquer(p.cle, a, 'Retour ✓');
      dessiner();
      return;
    }
    if (a.indexOf('staff:') === 0) {
      var id = a.slice(6);
      if (ARMER[id]) {
        if (arme && arme.cle === p.cle && arme.action === id) { valider(); return; }
        arme = { cle: p.cle, action: id, minutes: 1440, focus: true }; dessiner(); return;
      }
      arme = null;
      pont('action', a, p.cle, '');
      if (id === 'freeze') p.gele = !p.gele;
      if (id === 'mutechat') p.muetChat = !p.muetChat;
      if (id === 'gag') p.muetVoix = !p.muetVoix;
      if (id === 'respawn') marquer(p.cle, id, 'Respawn ✓', 1600);
      if (id === 'rembourser') marquer(p.cle, id, 'Envoyé ✓', 1600);
      dessiner();
    }
  }

  

  function correspond(p) {
    if (!q) return true;
    return sansAccents(p.nom + ' ' + p.grade + ' ' + p.metier).indexOf(q) !== -1;
  }
  function ratio(p) { return p.k / Math.max(1, p.m); }
  function trier(a, b) {
    var d = 0;
    if (tri === 'grade') d = a.ord - b.ord;
    else if (tri === 'nom') d = collator.compare(a.nom, b.nom);
    else if (tri === 'niv') d = a.niv - b.niv;
    else if (tri === 'km') d = (ratio(a) - ratio(b)) || (a.k - b.k);
    else if (tri === 'ping') d = (a.bot ? 1e6 : a.ping) - (b.bot ? 1e6 : b.ping);
    return (d * sens) || (a.ord - b.ord) || collator.compare(a.nom, b.nom) || collator.compare(a.cle, b.cle);
  }
  function enTete() {
    document.querySelectorAll('.tri').forEach(function (n) {
      var on = n.getAttribute('data-tri') === tri;
      n.classList.toggle('actif', on);
      n.classList.toggle('monte', on && sens === 1);
      n.classList.toggle('descend', on && sens === -1);
    });
  }

  function dessiner() {
    vus = joueurs.filter(correspond).sort(trier);
    enTete();
    if (sel && !parCle.has(sel)) { sel = null; arme = null; }
    var o = vus.map(function (p) { return p.cle; }).join('\u0001');
    var hote = el('lignes');
    vus.forEach(function (p) { var L = lignes.get(p.cle) || creerLigne(p.cle); majLigne(L, p); });
    if (o !== ordre) {
      var f = document.createDocumentFragment();
      vus.forEach(function (p) { f.appendChild(lignes.get(p.cle).n); });
      while (hote.firstChild) hote.removeChild(hote.firstChild);
      hote.appendChild(f);
      ordre = o;
    }
    montre(el('vide'), vus.length === 0); texte(el('vide-q'), el('recherche').value.trim());
    planifier();
  }

  
  
  
  
  
  
  
  
  var photos = {};
  function photo(cle, url) {
    cle = String(cle);
    var i = new Image();
    i.onload = function () { photos[cle] = url; var L = lignes.get(cle); if (L) poserPhoto(L); planifier(); };
    i.src = url;
  }
  function poserPhoto(L) {
    var url = photos[L.cle];
    if (!url) { if (L.photo) { L.ini.removeChild(L.photo); L.photo = null; } return; }
    if (!L.photo) {
      L.photo = document.createElement('img');
      L.photo.alt = ''; L.photo.draggable = false;
      L.photo.style.cssText = 'position:absolute;left:0;top:0;width:100%;height:100%;border-radius:50%;object-fit:cover;pointer-events:none';
      L.ini.style.position = 'relative';
      L.ini.appendChild(L.photo);
    }
    if (L.photo.getAttribute('src') !== url) L.photo.setAttribute('src', url);
  }
  var dispo = 0;
  function disposition() {
    dispo = 0;
    var avatars = [], zone = el('liste').getBoundingClientRect();
    if (visible) {
      vus.forEach(function (p) {
        if (p.bot || !p.steam || photos[p.cle] || avatars.length >= 24) return;
        var L = lignes.get(p.cle); if (!L || !L.n.isConnected) return;
        var r = L.ini.getBoundingClientRect();
        if (r.bottom <= zone.top || r.top >= zone.bottom) return;
        avatars.push({ key: p.cle, x: r.left, y: r.top, w: r.width, h: r.height });
      });
    }
    pont('layout', JSON.stringify({ avatars: avatars, clip: { x: zone.left, y: zone.top, w: zone.width, h: zone.height } }));
  }
  function planifier() { if (!dispo) dispo = requestAnimationFrame(disposition); }

  function recevoir(d) {
    if (typeof d === 'string') { try { d = JSON.parse(d); } catch (_) { return; } }
    if (!d || !Array.isArray(d.players)) return;
    monnaie = d.cur || '$';
    
    if (SENS_DEFAUT[d.sort] && Date.now() - triLocal > 1500) { tri = d.sort; sens = d.dir === -1 ? -1 : 1; }
    staffVue = !!d.viewerStaff; droits = d.perms || {};
    joueurs = d.players.filter(function (p) { return p && p.key != null; }).map(propre);
    parCle = new Map(); joueurs.forEach(function (p) { parCle.set(p.cle, p); });
    lignes.forEach(function (L, cle) { if (!parCle.has(cle)) { L.n.remove(); lignes.delete(cle); } });
    Object.keys(photos).forEach(function (cle) { if (!parCle.has(cle)) delete photos[cle]; });
    
    montre(el('mode-staff'), staffVue, 'flex');
    texte(el('en-ligne'), joueurs.length); texte(el('places'), Math.max(1, Math.round(nombre(d.max, 80))));
    var staff = joueurs.filter(function (p) { return p.staff; }).sort(function (a, b) { return a.ord - b.ord; });
    texte(el('staff-n'), staff.length);
    var sb = staff.slice(0, 4).map(function (p) { return p.badge; }).join(',');
    var hb = el('staff-badges');
    if (hb.getAttribute('data-sig') !== sb) {
      hb.setAttribute('data-sig', sb);
      hb.innerHTML = staff.slice(0, 4).map(function (p) { return '<span style="width:36px;height:36px;margin-right:-12px;display:block;background:' + urlBadge(p.badge) + ' center/contain no-repeat;filter:drop-shadow(0 2px 4px rgba(0,0,0,.5))"></span>'; }).join('');
    }
    
    
    var metiers = (d.jobs || []).map(function (j) { return '<span style="display:flex;align-items:baseline;gap:6px;font-size:15px;font-weight:600;white-space:nowrap;color:rgba(244,247,243,.9)"><span style="font-weight:700;font-size:17px;line-height:19px;color:' + couleur(j.c, '#7FE8DC') + '">' + Math.max(0, Math.floor(nombre(j.n))) + '</span>' + echapper(j.label) + '</span>'; }).join('');
    if (el('metiers').innerHTML !== metiers) el('metiers').innerHTML = metiers;
    var riche = null;
    joueurs.forEach(function (p) { if (p.argent >= 0 && (!riche || p.argent > riche.argent)) riche = p; });
    style(el('riche-badge'), 'background-image', riche ? urlBadge(riche.badge) : 'none');
    texte(el('riche-nom'), riche ? riche.nom : '—'); texte(el('riche-argent'), riche ? argent(riche.argent) : '');
    texte(el('carte'), d.map || ''); texte(el('heure'), d.clock || '');
    if (d.discord) texte(el('discord'), d.discord);
    dessiner();
  }

  function redimensionner(s) {
    echelle = Math.max(.25, Math.min(4, nombre(s, 1)));
    
    
    el('stage').style.transform = APERCU ? 'none' : 'scale(' + echelle + ') translate(-330px,-140px)';
    planifier();
  }
  function montrer(oui) {
    var etait = visible;
    visible = !!oui;
    document.body.classList.toggle('cache', !visible);
    
    if (visible !== etait) {
      clearTimeout(finReflet);
      lignes.forEach(function (L) {
        L.titre.classList.remove('passe');
        if (visible && L.titre.classList.contains('reflet')) { void L.titre.offsetWidth; L.titre.classList.add('passe'); }
      });
      
      if (visible) finReflet = setTimeout(function () { lignes.forEach(function (L) { L.titre.classList.remove('passe'); }); }, 1000);
    }
    if (visible) requestAnimationFrame(function () { requestAnimationFrame(pl]====]

