-- oink.industries
-- lua source: addons/kvn_casier/lua/kvn_casier/web/cl_web_003.lua

KvnCasier.Web[3] = [==[-columns:84px minmax(0,1fr) 112px 92px 112px 116px 14px}
.tbl-tete{height:34px;font-size:12px;font-weight:600;color:rgba(244,247,243,.46);flex:none}
#lignes{flex:1;min-height:0;overflow-y:auto;margin-right:-8px;padding-right:8px}
.ligne{min-height:44px;border-top:1px solid rgba(244,247,243,.06);cursor:pointer;transition:background .12s}
.ligne:hover{background:rgba(244,247,243,.03)}
.ligne.ouverte{background:rgba(244,247,243,.045);border-top-color:transparent}
.ligne > *{min-width:0;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.grav{display:flex;align-items:center;gap:8px;font-size:13.5px;font-weight:600}
.grav i{width:7px;height:7px;border-radius:50%;background:currentColor;flex:none}
.rais{font-size:15px;font-weight:500;color:#F4F7F3}
.rais small{font-size:13.5px;font-weight:500;color:rgba(244,247,243,.5);margin-left:8px}
.ligne.annulee .rais span{text-decoration:line-through;text-decoration-color:rgba(244,247,243,.45)}
.ligne.eteinte .rais,.ligne.eteinte .grav,.ligne.eteinte .num{opacity:.55}
.num{font-size:13.5px;font-weight:600;font-variant-numeric:tabular-nums;color:#F4F7F3}
.qd{font-size:13.5px;font-weight:500;color:rgba(244,247,243,.72);font-variant-numeric:tabular-nums}
.qd small{color:rgba(244,247,243,.42);font-size:13.5px;margin-left:5px}
.par{font-size:13.5px;font-weight:500;color:rgba(244,247,243,.86)}
.etat{display:flex;align-items:center;gap:7px;font-size:13.5px;font-weight:600}
.etat i{width:6px;height:6px;border-radius:50%;background:currentColor;flex:none}
.etat.actif{color:#7FE8DC}.etat.encours{color:#F8907F}.etat.definitif{color:#F59ABD}.etat.fini{color:rgba(244,247,243,.5)}
.etat small{font-weight:500;color:rgba(244,247,243,.5);margin-left:2px}
.chev{width:14px;height:14px;opacity:.45;transition:transform .15s,opacity .15s}
.ligne:hover .chev{opacity:.8}
.ligne.ouverte .chev{transform:rotate(180deg);opacity:.8}


.detail{padding:2px 12px 16px 110px;background:rgba(244,247,243,.045);display:flex;flex-direction:column;gap:9px}
.detail p{margin:0;font-size:15px;line-height:1.45;color:rgba(244,247,243,.92);white-space:pre-wrap;word-wrap:break-word;max-width:760px}
.detail .infos{display:flex;flex-wrap:wrap;gap:4px 18px;font-size:13.5px;font-weight:500;color:rgba(244,247,243,.55)}
.detail .infos b{font-weight:600;color:rgba(244,247,243,.86)}
.detail .infos .lien{color:#7FE8DC;cursor:pointer;text-decoration:underline;text-underline-offset:2px;max-width:340px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.detail .note{display:flex;align-items:baseline;gap:8px;font-size:13.5px;font-weight:500;color:rgba(244,247,243,.78)}
.detail .note i{width:6px;height:6px;border-radius:50%;flex:none;transform:translateY(-1px)}
.detail .bas{display:flex;gap:8px;align-items:center}
.lien-btn{font-size:13.5px;font-weight:600;color:rgba(244,247,243,.62);text-decoration:underline;text-underline-offset:3px;text-decoration-color:rgba(244,247,243,.25)}
.lien-btn:hover{color:#F8907F;text-decoration-color:#F8907F}
.zone-annul{display:flex;gap:8px;align-items:center;max-width:760px}
.zone-annul .champ{flex:1;padding:6px 12px;border-radius:8px}
.zone-annul .champ input{font-size:15px} 
.petit-bouton{height:30px;padding:0 12px;border-radius:7px;font-size:13.5px;font-weight:600;background:rgba(244,247,243,.07);border:1px solid rgba(244,247,243,.12);color:#F4F7F3;transition:background .15s,border-color .15s,color .15s}
.petit-bouton:hover{background:rgba(240,106,90,.14);border-color:rgba(248,144,127,.5);color:#F8907F}
.puce{display:inline-flex;align-items:center;height:24px;padding:0 9px;border-radius:6px;font-size:13.5px;font-weight:600;white-space:nowrap;background:rgba(244,247,243,.07);color:rgba(244,247,243,.92)}
.puce.pts{font-variant-numeric:tabular-nums}
.regle{flex:none;margin-top:10px;padding-top:10px;border-top:1px solid rgba(244,247,243,.06);font-size:13.5px;line-height:1.45;color:rgba(244,247,243,.55)}
.regle b{color:rgba(244,247,243,.86);font-weight:600}
.rien{padding:44px 10px;text-align:center;color:rgba(244,247,243,.55);font-size:15px;line-height:1.5}
.rien b{display:block;font-size:15px;font-weight:600;color:#F4F7F3;margin-bottom:4px}


#form{display:none;flex-direction:column;flex:1;min-height:0}
.form-tete{display:flex;align-items:center;gap:14px;flex:none;margin-bottom:14px}
.retour{width:34px;height:34px;border-radius:9px;background:rgba(8,24,32,.4);display:grid;place-items:center;flex:none;transition:background .15s}
.retour:hover{background:rgba(127,232,220,.18)}
.retour svg{width:18px;height:18px}
.form-tete .t{display:flex;flex-direction:column;line-height:1.1;min-width:0;flex:1}
.form-tete .t > b{font-family:'Titan One';font-weight:400;font-size:22px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.form-tete .t span{font-size:13.5px;font-weight:500;color:rgba(244,247,243,.7);line-height:1.35;margin-top:3px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.form-tete .t span b{color:#F4F7F3;font-weight:600}
.form-tete .champ{margin-left:auto;width:280px;flex:none}
.form-corps{flex:1;min-height:0;display:flex;gap:16px}
.raisons{flex:1;min-width:0;overflow-y:auto;background:rgba(6,20,26,.5);border:1px solid rgba(244,247,243,.07);border-radius:12px;padding:6px 16px 16px;margin:0}
.raisons.cols{display:flex;gap:14px;padding:6px 14px 14px}
.raisons.cols .colonne{flex:1;min-width:0;display:flex;flex-direction:column}
.raisons.cols .groupe{flex-direction:column;flex-wrap:nowrap;gap:3px}
.raisons.cols .r{width:100%;height:28px;padding:0 7px 0 11px;font-size:15px;gap:7px}
.raisons.cols .r .txt{flex:1;min-width:0;text-align:left;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.groupe-t{display:flex;align-items:center;gap:10px;margin:14px 2px 10px;font-size:12px;font-weight:700;letter-spacing:.14em}
.groupe-t .pt{font-family:'Titan One';letter-spacing:0;font-size:13.5px;font-weight:400;height:22px;padding:0 8px;border-radius:5px;display:grid;place-items:center}
.groupe-t .aide{margin-left:auto;letter-spacing:0;font-weight:500;font-size:12px;color:rgba(244,247,243,.46)}
.aide-bas{flex:none;margin-top:10px;font-size:13.5px;font-weight:500;color:rgba(244,247,243,.46);line-height:1.35}
.aide-bas b{color:rgba(244,247,243,.8);font-weight:600}
.groupe{display:flex;flex-wrap:wrap;gap:8px}
.r{position:relative;height:38px;padding:0 14px 0 12px;border-radius:8px;font-size:15px;font-weight:500;background:rgba(244,247,243,.06);color:rgba(244,247,243,.9);display:inline-flex;align-items:center;gap:8px;border:1px solid transparent;transition:background .12s,border-color .12s}
.r:hover{background:rgba(244,247,243,.11)}
.r i{width:9px;height:9px;border-radius:3px;flex:none;background:var(--c)}
.r.choisie{background:rgba(34,201,190,.2);border-color:rgba(127,232,220,.7);color:#F4F7F3}
.r .marque{display:none;font-size:12px;font-weight:700;letter-spacing:.06em;height:20px;padding:0 7px;border-radius:6px;align-items:center}
.r.choisie .marque{display:inline-flex}
.r .marque.princ{background:#22C9BE;color:#0F2A33}
.r .marque.plus{background:rgba(244,247,243,.16);color:#F4F7F3}
.r .rec{display:none;font-size:12px;font-weight:700;height:20px;padding:0 7px;border-radius:6px;align-items:center;background:rgba(183,140,242,.25);color:#D4BBF8;flex:none}
.r .marque{flex:none}
.r.recidive .rec{display:inline-flex}
.r.cache{display:none}

.rb{display:flex;align-items:center;gap:12px;width:100%;padding:9px 12px;border-radius:8px;background:rgba(244,247,243,.05);border:1px solid transparent;text-align:left;transition:background .12s,border-color .12s}
.rb:hover{background:rgba(244,247,243,.1)}
.rb.choisie{background:rgba(240,106,90,.16);border-color:rgba(248,144,127,.7)}
.rb .nm{flex:1;min-width:0;font-size:15px;font-weight:500;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.rb .ech{display:flex;gap:4px;flex:none}
.rb .ech span{height:24px;padding:0 8px;border-radius:5px;display:grid;place-items:center;font-size:12px;font-weight:600;background:rgba(244,247,243,.07);color:rgba(244,247,243,.62);white-space:nowrap}
.rb .ech span.ici{background:#F06A5A;color:#0F2A33}
.rb .ech span.perm{color:#F59ABD}
.rb .ech span.perm.ici{background:#D63B6E;color:#F4F7F3}
.rb.cache{display:none}
.rb + .rb{margin-top:6px}
.perms{display:flex;flex-wrap:wrap;gap:7px}
.perms .rp{height:34px;padding:0 13px;border-radius:7px;font-size:15px;font-weight:500;background:rgba(214,59,110,.12);color:rgba(244,247,243,.92);border:1px solid transparent;transition:background .12s,border-color .12s}
.perms .rp:hover{background:rgba(214,59,110,.22)}
.perms .rp.choisie{background:rgba(214,59,110,.35);border-color:#F59ABD}
.perms .rp.cache{display:none}


.cote{width:340px;flex:none;display:flex;flex-direction:column;gap:12px;min-height:0}
.charte{background:rgba(6,20,26,.6);border:1px solid rgba(244,247,243,.07);border-radius:12px;padding:16px 18px;flex:none}
.charte .tt{font-size:12px;font-weight:700;letter-spacing:.14em;color:#7FE8DC}
.charte .att{margin-top:10px;font-size:15px;line-height:1.4;color:rgba(244,247,243,.62)}
.charte .res{margin-top:10px;display:flex;align-items:center;gap:12px}
.charte .gros{font-family:'Titan One';font-size:22px;line-height:1}
.charte .lignes{margin-top:10px;display:flex;flex-direction:column;gap:6px;font-size:15px;line-height:1.35;color:rgba(244,247,243,.86)}
.charte .lignes div{display:flex;gap:8px}
.charte .lignes div::before{content:"";width:5px;height:5px;border-radius:50%;background:rgba(127,232,220,.7);flex:none;margin-top:8px}
.charte .alerte{margin-top:12px;padding:10px 12px;border-radius:8px;font-size:15px;font-weight:600;line-height:1.35}
.charte .alerte.ban{background:rgba(240,106,90,.12);border:1px solid rgba(248,144,127,.35);color:#F8907F}
.charte .alerte.bloque{background:rgba(240,106,90,.2);border:1px solid rgba(248,144,127,.6);color:#FFB2A6}
.charte .alerte.info{background:rgba(78,168,240,.1);border:1px solid rgba(140,200,255,.3);color:#9CD0FF}
.zone{display:flex;flex-direction:column;gap:6px}
.zone label{font-size:12px;font-weight:700;letter-spacing:.12em;color:#7FE8DC;display:flex;justify-content:space-between}
.zone label span{letter-spacing:0;font-weight:500;color:rgba(244,247,243,.46)}
.zone textarea,.zone input{width:100%;background:rgba(8,24,32,.45);border:1px solid rgba(127,232,220,.14);border-radius:9px;color:#F4F7F3;font-family:'Fredoka';font-size:15px;font-weight:500;padding:11px 13px;outline:none;resize:none}
.zone textarea{flex:1;min-height:120px;line-height:1.4}
.zone textarea:focus,.zone input:focus{border-color:rgba(127,232,220,.5)}
.zone.grand{flex:1;min-height:0}
.valider{height:44px;border-radius:8px;font-size:15px;font-weight:600;flex:none;transition:filter .15s,transform .15s ease-out}
.valider:hover{filter:brightness(1.1);transform:translateY(-1px)}
.valider.warn{background:#22C9BE;color:#0F2A33}
.valider.ban{background:#F06A5A;color:#0F2A33}
.valider[disabled]{opacity:.35;cursor:default;filter:none;transform:none}


#toast{position:absolute;left:50%;bottom:28px;transform:translate(-50%,16px);opacity:0;pointer-events:none;transition:opacity .2s,transform .2s ease-out;max-width:760px;padding:13px 20px;border-radius:10px;font-size:15px;font-weight:600;line-height:1.35;text-align:center;z-index:5;box-shadow:0 18px 40px rgba(0,0,0,.45)}
#toast.vu{opacity:1;transform:translate(-50%,0)}
#toast.ok{background:#22C9BE;color:#0F2A33}
#toast.ko{background:#F06A5A;color:#0F2A33}


.raisons{background:transparent;border:none;padding:0}
.raisons.cols{gap:20px;padding:0}
.raisons.cols .colonne + .colonne{border-left:1px solid rgba(244,247,243,.07);padding-left:20px}
.groupe-t{margin:4px 0 8px;font-size:13.5px;font-weight:600;letter-spacing:0;display:flex;align-items:center;gap:8px}
.groupe-t i{width:7px;height:7px;border-radius:50%;background:currentColor}
.groupe-t small{font-size:12px;font-weight:500;color:rgba(244,247,243,.46)}
.groupe-t .aide{margin-left:auto}
.raisons.cols .groupe{gap:1px}
.r,.raisons.cols .r{height:29px;padding:0 6px;border-radius:6px;background:transparent;border:1px solid transparent;font-size:13.5px;font-weight:500;color:rgba(244,247,243,.86);gap:9px}
.r:hover{background:rgba(244,247,243,.05)}
.r i{width:12px;height:12px;border-radius:50%;background:transparent;border:1.5px solid rgba(244,247,243,.3);box-sizing:border-box}
.r.choisie{background:rgba(34,201,190,.1);border-color:transparent;color:#F4F7F3}
.r.choisie i{background:var(--c);border-color:var(--c)}
.r .marque,.r .rec{height:auto;padding:0;border-radius:0;background:none;font-size:12px;font-weight:600;letter-spacing:0}
.r .marque.princ{background:none;color:#7FE8DC}
.r .marque.plus{background:none;color:rgba(244,247,243,.55)}
.r .rec{color:#D4BBF8}
.rb{padding:7px 8px;border-radius:6px;background:transparent;border:1px solid transparent}
.rb + .rb{margin-top:1px}
.rb:hover{background:rgba(244,247,243,.05)}
.rb.choisie{background:rgba(240,106,90,.1);border-color:transparent}
.rb .nm{font-size:13.5px}
.rb .ech span{height:22px;padding:0 7px;border-radius:5px;font-size:12px;background:transparent;color:rgba(244,247,243,.5)}
.rb .ech span.ici{background:rgba(240,106,90,.18);color:#F8907F}
.rb .ech span.perm.ici{background:rgba(214,59,110,.2);color:#F59ABD}
.perms{gap:4px}
.perms .rp{height:30px;padding:0 10px;border-radius:6px;font-size:13.5px;background:transparent;border:1px solid rgba(244,247,243,.1)}
.perms .rp:hover{background:rgba(244,247,243,.05)}
.perms .rp.choisie{background:rgba(214,59,110,.14);border-color:rgba(245,154,189,.45)}
.charte{background:rgba(6,20,26,.4);border:1px solid rgba(244,247,243,.07);border-radius:10px;padding:14px 16px}
.charte .tt{font-size:12px;font-weight:600;letter-spacing:0;color:rgba(244,247,243,.55)}
.charte .gros{font-size:22px}
.charte .lignes{font-size:13.5px;gap:4px}
.charte .alerte{font-size:13.5px;font-weight:500;padding:9px 11px;border-radius:7px}
.zone label{font-size:12px;font-weight:600;letter-spacing:0;color:rgba(244,247,243,.55)}
.zone textarea,.zone input{font-size:15px;border-radius:8px;background:rgba(6,20,26,.45);border-color:rgba(244,247,243,.1)} 
</style>
</head>
<body class="jeu">
<div id="stage">
  <img id="fond" alt="">
  <div id="voile"></div>
  <div id="board">
    <div class="logo">
      <div class="e1 etoile24"></div><div class="e2 etoile24"></div><div class="e3 etoile24"></div>
      <span class="k"><span class="trait">K</span><span class="plein">K</span></span>
      <div class="p1 etoile16"></div><div class="p2 etoile16"></div>
    </div>
    <div id="tete">
      <div class="titres"><span class="t1">CASIER</span><span class="t2" id="sous">KAVEN RP</span></div>
      <span class="mode-staff"><i></i>MODE STAFF</span>
      <div class="vide"></div>
      <button class="fermer" id="fermer" title="Fermer (Échap)"><svg viewBox="0 0 16 16"><path d="M3 3l10 10M13 3L3 13" stroke="#F4F7F3" stroke-width="2.4" stroke-linecap="round"/></svg></button>
    </div>
    <div id="corps">
      <aside id="col">
        <div class="champ"><svg viewBox="0 0 16 16"><circle cx="7" cy="7" r="5" fill="none" stroke="#7FE8DC" stroke-width="2"/><path d="M11 11l3.5 3.5" stroke="#7FE8DC" stroke-width="2" stroke-linecap="round"/></svg><input id="cherche" type="text" maxlength="48" autocomplete="off" spellcheck="false" placeholder="Nom ou SteamID"></div>
        <div id="joueurs"></div>
      </aside>
      <section id="vue">
        <div id="accueil"><b>Choisis un joueur</b><span>À gauche, les joueurs en ligne. Tape un nom ou un SteamID pour trouver un joueur déconnecté.</span></div>
        <div id="fiche">
          <div class="fiche-tete">
            <div class="qui"><div class="nom" id="f-nom"></div><div class="meta" id="f-lignes"></div></div>
            <div class="pts-bloc" id="f-jauge"></div>
            <div class="actions" id="f-actions"></div>
          </div>
          <div class="onglets"><button class="onglet actif" data-o="warns">Warns<span class="n" id="n-warns">0</span></button><button class="onglet" data-o="bans">Bannissements<span class="n" id="n-bans">0</span></button></div>
          <div class="tbl tbl-tete" id="tbl-tete"></div>
          <div id="lignes"></div>
          <div class="regle" id="f-regle">Un warn compte <b>2 mois</b> : Faible <b>1 point</b>, Moyen <b>2</b>, Fort <b>3</b>. La même faute encore active monte d'un cran. À <b>6 points</b>, ban d'1 jour, puis un palier tous les 3 points.</div>
        </div>
        <div id="form">
          <div class="form-tete">
            <button class="retour" id="retour" title="Retour"><svg viewBox="0 0 18 18"><path d="M11 3L5 9l6 6" fill="none" stroke="#F4F7F3" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/></svg></button>
            <div class="t"><b id="form-titre"></b><span id="form-sous"></span></div>
            <div class="champ"><svg viewBox="0 0 16 16"><circle cx="7" cy="7" r="5" fill="none" stroke="#7FE8DC" stroke-width="2"/><path d="M11 11l3.5 3.5" stroke="#7FE8DC" stroke-width="2" stroke-linecap="round"/></svg><input id="filtre" type="text" maxlength="32" autocomplete="off" spellcheck="false" placeholder="Chercher une raison"></div>
          </div>
          <div class="form-corps">
            <div style="flex:1;min-width:0;display:flex;flex-direction:column;min-height:0"><div class="raisons" id="raisons" style="flex:1"></div></div>
            <div class="cote">
              <div class="charte" id="charte"></div>
              <div class="zone grand"><label>Ce qui s'est passé <span id="compte">0 / 600</span></label><textarea id="detail" maxlength="600" spellcheck="false" placeholder="Décris l'action : où, contre qui, comment. Le joueur le lira dans son casier."></textarea></div>
              <div class="zone"><label>Preuve <span>facultatif</span></label><input id="preuve" type="text" maxlength="300" autocomplete="off" spellcheck="false" placeholder="Lien d'un clip ou d'une capture"></div>
              <button class="valider warn" id="valider" disabled>Valider</button>
            </div>
          </div>
        </div>
      </section>
    </div>
  </div>
  <div id="toast"></div>
</div>
<script>
/*DONNEES*/
(function () {
  'use strict';
  var VERSION = 'b549e99f2f';
  var CFG = window.CASIER_CFG;          
  var G = { 1: { nom: 'Faible', c: '#FFD166', cls: 'g1' }, 2: { nom: 'Moyen', c: '#FF9F43', cls: 'g2' }, 3: { nom: 'Fort', c: '#F06A5A', cls: 'g3' } };
  var GRADES = { 'Fondateur': '#FFD166', 'Responsable Staff': '#F7A24B', 'Super-Admin': '#D63B6E', 'Admin': '#F06A5A', 'Modérateur': '#4EA8F0',
    'Modérateur test': '#79B8F5', 'Helper': '#7FE8DC', 'Développeur': '#22C9BE', 'Animateur RP': '#F4F7F3', 'Chef-Animateur': '#F4F7F3' };
  var S = { droits: null, serveur: 'rp', enLigne: [], recherche: [], dossier: null, onglet: 'warns', form: null, req: 0, attente: 0, annul: null };
  var $ = function (id) { return document.getElementById(id); };

  function lua(o) {
    try { if (window.casier && window.casier.envoyer) window.casier.envoyer(JSON.stringify(o)); else if (window.CASIER_FAUX) window.CASIER_FAUX(o); } catch (e) { console.log('casier: ' + e); }
  }
  function esc(s) {
    return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]; });
  }
  function deux(n) { return n < 10 ? '0' + n : '' + n; }
  function jour(t) { var d = new Date(t * 1000); return deux(d.getDate()) + '/' + deux(d.getMonth() + 1) + '/' + d.getFullYear(); }
  function heure(t) { var d = new Date(t * 1000); return deux(d.getHours()) + ':' + deux(d.getMinutes()); }
  function quand(t) { return jour(t) + ' à ' + heure(t); }
  function duree(m) {
    m = +m || 0;
    if (m <= 0) return 'définitif';
    var j = m / 1440;
    if (j >= 30 && j % 30 === 0) return (j / 30) + ' mois';
    if (j >= 1 && j % 1 === 0) return j + (j > 1 ? ' jours' : ' jour');
    var h = Math.round(m / 60);
    if (h >= 1) return h + (h > 1 ? ' heures' : ' heure');
    return m + ' min';
  }
  function court(m) {
    m = +m || 0;
    if (m <= 0) return 'déf.';
    var j = m / 1440;
    if (j >= 30 && j % 30 === 0) return (j / 30) + ' mois';
    if (j >= 1 && j % 1 === 0) return j + ' j';
    return Math.round(m / 60) + ' h';
  }
  function pts(n) { return n + (n > 1 ? ' points' : ' point'); }
  function couleurGrade(g) { return GRADES[g] || 'rgba(244,247,243,.86)'; }

  
  function seuil(i) { var P = CFG.paliers; return i <= P.length ? P[i - 1].points : P[P.length - 1].points + (i - P.length) * CFG.pas; }
  function dureePalier(i) { var P = CFG.paliers; return P[Math.min(i, P.length) - 1].minutes; }

  
  var toastMinuterie = 0;
  function toast(texte, ok) {
    var t = $('toast');
    t.textContent = texte;
    t.className = (ok ? 'ok' : 'ko') + ' vu';
    clearTimeout(toastMinuterie);
    toastMinuterie = setTimeout(function () { t.className = ok ? 'ok' : 'ko'; }, ok ? 3200 : 5200);
  }

  
  function classePts(p) { return p >= 6 ? 'p3' : p >= 3 ? 'p2' : p > 0 ? 'p1' : ''; }
  function ligneJoueur(j, enLigne) {
    var actif = S.dossier && S.dossier.sid64 === j.sid64 ? ' actif' : '';
    var sous = enLigne ? (j.grade && j.grade !== 'Membre' ? j.grade : (j.steam && j.steam !== j.nom ? j.steam : 'En ligne'))
      : (j.vu ? 'Vu le ' + jour(j.vu) : 'Hors ligne');
    return '<div class="j' + actif + '" data-sid="' + esc(j.sid64) + '"><span class="pastille' + (enLigne ? ' on' : '') + '"></span>'
      + '<span class="n"><b>' + esc(j.nom) + '</b><small>' + esc(sous) + '</small></span>'
      + (j.points != null ? '<span class="pts ' + classePts(j.points) + '">' + j.points + '</span>' : '') + '</div>';
  }
  function dessinerJoueurs() {
    var q = $('cherche').value.trim().toLowerCase();
    var h = '';
    var on = S.enLigne.filter(function (j) { return !q || j.nom.toLowerCase().indexOf(q) >= 0 || (j.steam || '').toLowerCase().indexOf(q) >= 0 || j.sid64 === q; });
    h += '<div class="liste-titre"><span>EN LIGNE</span><span>' + on.length + '</span></div>';
    if (!on.length) h += '<div class="vide-liste">Personne en ligne ne s\'appelle comme ça.</div>';
    on.forEach(function (j) { h += ligneJoueur(j, true); });
    if (q.length >= 2) {
      var vus = {};
      S.enLigne.forEach(function (j) { vus[j.sid64] = true; });
      var hors = S.recherche.filter(function (j) { return !vus[j.sid64]; });
      h += '<div class="liste-titre"><span>HORS LIGNE</span><span>' + hors.length + '</span></div>';
      if (!hors.length) h += '<div class="vide-liste">Aucun joueur déconnecté trouvé. Un SteamID64 ou STEAM_0:… marche aussi.</div>';
      hors.forEach(function (j) { h += ligneJoueur(j, !!j.enLigne); });
    }
    $('joueurs').innerHTML = h;
  }
  var chercheMinuterie = 0;
  $('cherche').addEventListener('input', function () {
    dessinerJoueurs();
    var q = this.value.trim();
    clearTimeout(chercheMinuterie);
    if (q.length >= 2) chercheMinuterie = setTimeout(function () { lua({ op: 'chercher', texte: q }); }, 220);
  });
  $('joueurs').addEventListener('click', function (e) {
    var l = e.target.closest('.j');
    if (!l) return;
    fermerForm();
    lua({ op: 'dossier', sid: l.getAttribute('data-sid') });
  });

  
  
  function jauge(d) {
    var p = d.points, pr = d.prochain;
    var max = Math.max(seuil(CFG.paliers.length), pr.points);
    var h = '<div class="pts-haut"><b style="color:' + (p >= 6 ? '#F8907F' : p > 0 ? '#FFD166' : '#7FE8DC') + '">' + p + '</b><span>' + (p > 1 ? 'points actifs' : 'point actif') + '</span>'
      + '<em>encore <b>' + pr.manque + '</b> avant un ban de <b>' + duree(pr.minutes) + '</b></em></div>';
    h += '<div class="barre"><div class="plein" style="width:' + Math.min(100, p / max * 100) + '%;background:' + (p >= 6 ? '#F8907F' : p > 0 ? '#FFD166' : '#7FE8DC') + '"></div>';
    var crans = '', i = 1;
    while (seuil(i) <= max && i < 40) {
      var x = seuil(i) / max * 100;
      h += '<div class="cran" style="left:' + x + '%"></div>';
      crans += '<span class="' + (seuil(i) <= p ? 'passe' : '') + '" style="left:' + x + '%">' + seuil(i) + '</span>';
      i++;
    }
    return h + '</div><div class="crans">' + crans + '</div>';
  }

  function dessinerFiche() {
    var d = S.dossier;
    if (!d) { $('fiche').style.display = 'none'; $('accueil').style.display = S.droits && S.droits.lire ? 'flex' : 'none'; return; }
    $('accueil').style.display = 'none';
    if (!S.form) $('fiche').style.display = 'flex';
    var soi = S.droits && d.sid64 === S.droits.sid64;
    $('f-nom').textContent = soi && !S.droits.lire ? 'Mon casier' : d.nom;
    var l = '';
    if (soi && !S.droits.lire) l += '<span>' + esc(d.nom) + '</span>';
    l += '<span class="g" style="color:' + couleurGrade(d.grade) + '">' + esc(d.grade || 'Membre') + '</span>';
    l += d.enLigne ? '<span class="on"><i></i>En ligne</span>' : '<span>Hors ligne</span>';
    if (d.banSAM != null) l += '<span class="ban">' + (d.banSAM === 0 ? 'Banni définitivement' : 'Banni jusqu\'au ' + quand(d.banSAM)) + '</span>';
    if (S.droits && S.droits.lire) l += '<span class="sid">' + esc(d.sid64) + '</span>';
    $('f-lignes').innerHTML = l;
    var a = '';
    if (S.droits && S.droits.sanctionner && !soi) {
      if (S.droits.warn !== false) a += '<button class="bouton warn" data-a="warn">Warn</button>';
      if (S.droits.bannir !== false) a += '<button class="bouton ban" data-a="ban">Bannir</button>';
    }
    $('f-actions').innerHTML = a;
    $('f-actions').style.display = a ? 'flex' : 'none';
    $('f-jauge').innerHTML = jauge(d);
    $('n-warns').textContent = d.warns.length;
    $('n-bans').textContent = d.bans.length;
    var ongs = document.querySelectorAll('.onglet');
    for (var i = 0; i < ongs.length; i++) ongs[i].classList.toggle('actif', ongs[i].getAttribute('data-o') === S.onglet);
    $('f-regle').style.display = soi && !S.droits.lire ? 'block' : 'none';
    dessinerLignes();
    dessinerJoueurs();
  }

  
  function reste(t) {
    var s = t - Date.now() / 1000;
    if (s <= 0) return '';
    var j = Math.floor(s / 86400);
    if (j >= 1) return j + ' j';
    var h = Math.floor(s / 3600);
    return h >= 1 ? h + ' h' : Math.max(1, Math.round(s / 60)) + ' min';
  }
  var CHEV = '<svg class="chev" viewBox="0 0 14 14"><path d="M3 5l4 4 4-4" fill="none" stroke="#F4F7F3" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/></svg>';
  function point(c) { return '<i style="background:' + c + '"></i>'; }
  function ouverte(genre, id) { return S.ouvert && S.ouvert.genre === genre && S.ouvert.id === id; }

  function zoneAnnul(genre, id) {
    if (!S.annul || S.annul.genre !== genre || S.annul.id !== id) return '';
    return '<div class="zone-annul"><div class="champ"><input id="motif" type="text" maxlength="200" autocomplete="off" spellcheck="false" placeholder="Pourquoi tu annules ? Le joueur le verra."></div>'
      + '<button class="petit-bouton" data-x="confirmer">Annuler la sanction</button><button class="petit-bouton" data-x="garder">Garder</button></div>';
  }
  function basDetail(e, genre) {
    var h = zoneAnnul(genre, e.id);
    if (!h && e.peutAnnuler) h = '<div class="bas"><button class="lien-btn" data-x="annuler" data-g="' + genre + '" data-id="' + e.id + '">Annuler cette sanction</button></div>';
    return h;
  }
  function infos(e, verbe) {
    var h = '<div class="infos"><span>' + verbe + ' par <b>' + esc(e.staff) + '</b>' + (e.grade ? ' (' + esc(e.grade) + ')' : '') + '</span><span>le <b>' + jour(e.date) + '</b> à ' + heure(e.date) + '</span>';
    if (e.preuve) h += '<span class="lien" data-url="' + esc(e.preuve) + '">' + esc(e.preuve) + '</span>';
    return h + '</div>';
  }
  function noteAnnul(e) {
    if (e.etat !== 'annule') return '';
    return '<div class="note">' + point('rgba(244,247,243,.5)') + '<span>Annulée par <b>' + esc(e.annule_par || '?') + '</b>' + (e.annule_date ? ' le ' + quand(e.annule_date) : '') + ' : ' + esc(e.annule_motif || '') + '</span></div>';
  }

  function ligneWarn(w) {
    var g = G[w.gravite] || G[2];
    var cls = w.etat === 'annule' ? ' eteinte annulee' : w.etat === 'expire' ? ' eteinte' : '';
    var plus = esc([w.recidive > 0 ? 'récidive' : '', w.extras && w.extras.length ? '+ ' + w.extras.join(', ') : '', !(w.recidive > 0) && !(w.extras && w.extras.length) && w.source === 'awarn' ? 'ancien système' : ''].filter(function (x) { return x; }).join(' · '));
    var etat = w.etat === 'actif' ? '<span class="etat actif"><i></i>Actif<small>' + reste(w.expire) + '</small></span>'
      : w.etat === 'expire' ? '<span class="etat fini"><i></i>Expiré</span>' : '<span class="etat fini"><i></i>Annulé</span>';
    var h = '<div class="tbl ligne' + cls + (ouverte('warn', w.id) ? ' ouverte' : '') + '" data-o="warn" data-id="' + w.id + '">'
      + '<span class="grav" style="color:' + g.c + '"><i></i>' + g.nom + '</span>'
      + '<span class="rais"><span>' + esc(w.nom) + '</span>' + (plus ? '<small>' + plus + '</small>' : '') + '</span>'
      + '<span class="num">+' + w.points + '</span>'
      + '<span class="qd">' + jour(w.date) + '</span>'
      + '<span class="par">' + esc(w.staff) + '</span>' + etat + CHEV + '</div>';
    if (!ouverte('warn', w.id)) return h;
    h += '<div class="detail">';
    if (w.detail) h += '<p>' + esc(w.detail) + '</p>';
    h += infos(w, 'Donné');
    var notes = '';
    if (w.recidive > 0) notes += '<div class="note">' + point('#D4BBF8') + '<span>Récidive : ' + (w.origine && w.origine.length ? esc(w.nom) + ' était déjà dans ' + w.origine.map(function (o) { return o.enPlus ? 'le warn ' + esc(o.nom) + ' du ' + jour(o.date) + ' (en faute en plus, par ' + esc(o.staff) + ')' : 'un warn du ' + jour(o.date) + ' (par ' + esc(o.staff) + ')'; }).join(' et ') : 'la même faute était déjà active') + ', ' + (G[w.base] && w.base !== w.gravite ? G[w.base].nom + ' devient ' + g.nom : (w.recidive + 1) + 'e fois') + '.</span></div>';
    if (w.extras && w.extras.length) notes += '<div class="note">' + point('rgba(244,247,243,.6)') + '<span>Fautes en plus dans la scène : ' + esc(w.extras.join(', ')) + ' (+1 point chacune).</span></div>';
    if (w.etat === 'actif') notes += '<div class="note">' + point('#7FE8DC') + '<span>Compte jusqu\'au ' + jour(w.expire) + '.</span></div>';
    if (w.ban) notes += '<div class="note">' + point('#F8907F') + '<span>A fait franchir un palier : ban de ' + duree(w.ban.minutes) + (w.ban.etat === 'annule' ? ' (annulé)' : '') + '.</span></div>';
    h += notes + noteAnnul(w) + basDetail(w, 'warn') + '</div>';
    return h;
  }

  function ligneBan(b) {
    var perm = b.minutes === 0 && b.fin === 0;
    var cls = b.etat === 'annule' ? ' eteinte annulee' : (b.etat === 'termine' || b.etat === 'leve' || b.etat === 'couvert') ? ' eteinte' : '';
    var etat = {
      encours: '<span class="etat encours"><i></i>En cours<small>' + reste(b.fin) + '</small></span>',
      definitif: '<span class="etat definitif"><i></i>Définitif</span>',
      termine: '<span class="etat fini"><i></i>Terminé</span>',
      leve: '<span class="etat fini"><i></i>Levé</span>',
      couvert: '<span class="etat fini"><i></i>Couvert</span>',
      annule: '<span class="etat fini"><i></i>Annulé</span>'
    }[b.etat] || '';
    var h = '<div class="tbl ban ligne' + cls + (ouverte('ban', b.id) ? ' ouverte' : '') + '" data-o="ban" data-id="' + b.id + '">'
      + '<span class="grav" style="color:' + (perm ? '#F59ABD' : '#F8907F') + '"><i></i>' + (perm ? 'Définitif' : duree(b.minutes)) + '</span>'
      + '<span class="rais"><span>' + esc(b.nom) + '</span>' + (b.rang > 1 && b.source === 'bannir' ? '<small>récidive</small>' : '') + '</span>'
      + '<span class="qd">' + esc(b.sourceNom || b.source) + '</span>'
      + '<span class="qd">' + jour(b.date) + '</span>'
      + '<span class="par">' + esc(b.source === 'lie' ? 'Autre serveur' : b.staff) + '</span>' + etat + CHEV + '</div>';
    if (!ouverte('ban', b.id)) return h;
    h += '<div class="detail">';
    if (b.detail) h += '<p>' + esc(b.detail) + '</p>';
    h += b.source === 'lie' ? '<div class="infos"><span>Posé sur le serveur <b>' + esc(b.grade || '?') + '</b></span><span>le <b>' + jour(b.date) + '</b> à ' + heure(b.date) + '</span></div>' : infos(b, 'Posé');
    var notes = '';
    if (b.etat === 'encours') notes += '<div class="note">' + point('#F8907F') + '<span>Fin le ' + quand(b.fin) + '.</span></div>';
    if (b.etat === 'termine') notes += '<div class="note">' + point('rgba(244,247,243,.5)') + '<span>Terminé le ' + quand(b.fin) + '.</span></div>';
    if (b.etat === 'leve') notes += '<div class="note">' + point('rgba(244,247,243,.5)') + '<span>Levé' + (b.leve_par ? ' par ' + esc(b.leve_par) : '') + (b.leve_date ? ' le ' + quand(b.leve_date) : '') + '.</span></div>';
    if (b.etat === 'couvert') notes += '<div class="note">' + point('rgba(244,247,243,.5)') + '<span>Un ban plus long était déjà en cours : c\'est lui qui compte.</span></div>';
    if (b.rang > 1 && b.source === 'bannir') notes += '<div class="note">' + point('#D4BBF8') + '<span>Récidive : ' + b.rang + 'e ban pour cette raison en 2 mois.</span></div>';
    if (b.warn_id) notes += '<div class="note">' + point('rgba(244,247,243,.6)') + '<span>Déclenché par le warn n°' + b.warn_id + '.</span></div>';
    h += notes + noteAnnul(b) + basDetail(b, 'ban') + '</div>';
    return h;
  }

  function dessinerLignes() {
    var d = S.dossier, h = '';
    var w = S.onglet === 'warns';
    var liste = w ? d.warns : d.bans;
    $('tbl-tete').className = 'tbl tbl-tete' + (w ? '' : ' ban');
    $('tbl-tete').innerHTML = w ? '<span>Gravité</span><span>Raison</span><span>Points</span><span>Date</span><span>Par</span><span>Statut</span><span></span>'
      : '<span>Durée</span><span>Raison</span><span>Source</span><span>Date</span><span>Par</span><span>Statut</span><span></span>';
    if (!liste.length) {
      var soi = S.droits.sid64 === d.sid64;
      h = w ? '<div class="rien"><b>Aucun warn</b>' + (soi ? 'Ton casier est propre.' : 'Ce joueur n\'a jamais reçu de warn ici.') + '</div>'
        : '<div class="rien"><b>Aucun bannissement</b>' + (soi ? 'Tu n\'as jamais été banni.' : 'Ce joueur n\'a jamais été banni ici.') + '</div>';
    } else {
      liste.forEach(function (e) { h += w ? ligneWarn(e) : ligneBan(e); });
    }
    $('lignes').innerHTML = h;
    var m = $('motif');
    if (m) setTimeout(function () { clavier(true); m.focus(); }, 0);
  }

  document.querySelector('.onglets').addEventListener('click', function (e) {
    var o = e.target.closest('.onglet');
    if (!o) return;
    S.onglet = o.getAttribute('data-o');
    S.annul = null; S.ouvert = null;
    dessinerFiche();
  });
  $('lignes').addEventListener('click', function (e) {
    var b = e.target.closest('[data-x]'), u = e.target.closest('[data-url]');
    if (u) { lua({ op: 'lien', url: u.getAttribute('data-url') }); return; }
    if (b) {
      var x = b.getAttribute('data-x');
      if (x === 'annuler') { S.annul = { genre: b.getAttribute('data-g'), id: +b.getAttribute('data-id') }; dessinerLignes(); }
      else if (x === 'garder') { S.annul = null; dessinerLignes(); }
      else if (x === 'confirmer') {
        var motif = ($('motif').value || '').trim();
        if (motif.length < CFG.motifMin) { toast('Dis pourquoi tu annules (' + CFG.motifMin + ' caractères au moins).', false); return; }
        lua({ op: 'annuler', genre: S.annul.genre, id: S.annul.id, motif: motif });
      }
      return;
    }
    var l = e.target.closest('.ligne');
    if (!l || e.target.closest('.detail')) return;
    var g = l.getAttribute('data-o'), id = +l.getAttribute('data-id');
    S.ouvert = ouverte(g, id) ? null : { genre: g, id: id };
    S.annul = null;
    dessinerLignes();
  });
  $('lignes').addEventListener('keydown', function (e) {
    if (e.target.id === 'motif' && e.keyCode === 13) { var c = document.querySelector('[data-x="confirmer"]'); if (c) c.click(); }
  });
  $('f-actions').addEventListener('click', function (e) {
    var b = e.target.closest('[data-a]');
    if (b) ouvrirForm(b.getAttribute('data-a'));
  });

  
  function ouvrirForm(genre) {
    if (!S.dossier || !S.droits.sanctionner || S.droits[genre === 'warn' ? 'warn' : 'bannir'] === false) return;
    S.form = { genre: genre, ids: [], res: null, ok: false, message: null };
    document.body.classList.add('formulaire');
    $('fiche').style.display = 'none';
    $('form').style.display = 'flex';
    $('form-titre').textContent = (genre === 'warn' ? 'Warn · ' : 'Bannir · ') + S.dossier.nom;
    $('form-sous').textContent = genre === 'warn'
      ? 'Coche la faute, décris ce qui s\'est passé, valide : la charte fait le reste.'
      : 'Choisis la raison : la durée vient de la charte et des bans déjà reçus pour la même raison.';
    $('filtre').value = '';
    $('detail').value = '';
    $('preuve').value = '';
    $('compte').textContent = '0 / ' + CFG.detailMax;
    var v = $('valider');
    v.className = 'valider ' + genre;
    dessinerRaisons();
    dessinerCharte();
  }
  function fermerForm() {
    if (!S.form) return;
    S.form = null;
    document.body.classList.remove('formulaire');
    $('form').style.display = 'none';
    dessinerFiche();
  }
  $('retour').addEventListener('click', fermerForm);

  function recidiveDe(id) {
    var n = 0, now = Date.now() / 1000;
    (S.dossier.warns || []).forEach(function (w) { if (w.etat === 'actif' && w.raison === id) n++; });
    return n;
  }
  function dessinerRaisons() {
    var f = S.form, h = '';
    var box = $('raisons');
    if (f.genre === 'warn') {
      box.className = 'raisons cols';
      [1, 2, 3].forEach(function (g) {
        var liste = CFG.warns.filter(function (r) { return r.gravite === g && (r.serveur === 'tous' || r.serveur === S.serveur); });
        h += '<div class="colonne"><div class="groupe-t" style="color:' + G[g].c + '"><i></i>' + G[g].nom + '<small>' + pts(g) + '</small></div><div class="groupe">';
        liste.forEach(function (r) {
          var i = f.ids.indexOf(r.id), n = recidiveDe(r.id);
          var marque = '';
          if (i >= 0 && f.res) {
            var princ = f.res.raison === r.id;
            marque = '<span class="marque ' + (princ ? 'princ' : 'plus') + '">' + (princ ? 'faute' : '+1 point') + '</span>';
          }
          h += '<button class="r' + (i >= 0 ? ' choisie' : '') + (n > 0 ? ' recidive' : '') + '" data-id="' + r.id + '" style="--c:' + G[g].c + '" title="' + esc(r.aide) + '"><i></i><span class="txt">' + esc(r.nom) + '</span>'
            + '<span class="rec" title="La même faute est déjà active ' + n + ' fois">' + (n + 1) + 'e fois</span>' + marque + '</button>';
        });
        h += '</div></div>';
      });
      S.aideDefaut = 'Plusieurs fautes : coche-les toutes, +1 point chacune. « 2e fois » : déjà active, un cran de plus.';
    } else {
      box.className = 'raisons';
      h += '<div class="groupe-t" style="color:#F8907F"><i></i>Avec une échelle<small>1re fois, puis chaque récidive en 2 mois</small></div>';
      CFG.bans.forEach(function (r) {
        if (r.echelle.length === 1) return;
        var ici = f.res && f.res.raison === r.id ? f.res.rang : 0;
        var ech = '';
        r.echelle.forEach(function (m, i) { ech += '<span class="' + (m === 0 ? 'perm' : '') + (i + 1 === ici ? ' ici' : '') + '">' + court(m) + '</span>'; });
        h += '<button class="rb' + (f.ids[0] === r.id ? ' choisie' : '')]==]

