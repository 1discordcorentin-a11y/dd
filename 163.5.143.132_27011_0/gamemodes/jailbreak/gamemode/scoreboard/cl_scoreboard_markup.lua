-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/scoreboard/cl_scoreboard_markup.lua
-- HTML / CSS / JS of the scoreboard (validated mockup v2 + badges mockup 2026-12-21). Data comes from cl_scoreboard.lua via JB.emit("scoreboard", data).
-- Badge chips (jbBadge) and their style come from badges/cl_badges.lua.
JailBreak.ScoreboardMarkup = {}

JailBreak.ScoreboardMarkup.body = [==[
<div id="sb">
  <div class="sb-head">
    <div><div class="sb-title">Jailbreak</div><div class="sb-sub" id="sb-server"></div></div>
    <div class="sb-right">
      <div class="sb-meta" id="sb-meta"></div>
    </div>
  </div>
  <div class="sb-list" id="sb-list"></div>
  <div class="sb-foot"><span><span class="key">Clic droit</span>Options du joueur · <span class="key">Clic</span>ta ligne : choisir tes badges</span><span class="sb-fr"><span id="sb-map"></span>
    <button id="sb-discord" class="hidden"><svg viewBox="0 0 24 24" fill="currentColor"><path d="M20.317 4.3698a19.7913 19.7913 0 00-4.8851-1.5152.0741.0741 0 00-.0785.0371c-.211.3753-.4447.8648-.6083 1.2495-1.8447-.2762-3.68-.2762-5.4868 0-.1636-.3933-.4058-.8742-.6177-1.2495a.077.077 0 00-.0785-.037 19.7363 19.7363 0 00-4.8852 1.515.0699.0699 0 00-.0321.0277C.5334 9.0458-.319 13.5799.0992 18.0578a.0824.0824 0 00.0312.0561c2.0528 1.5076 4.0413 2.4228 5.9929 3.0294a.0777.0777 0 00.0842-.0276c.4616-.6304.8731-1.2952 1.226-1.9942a.076.076 0 00-.0416-.1057c-.6528-.2476-1.2743-.5495-1.8722-.8923a.077.077 0 01-.0076-.1277c.1258-.0943.2517-.1923.3718-.2914a.0743.0743 0 01.0776-.0105c3.9278 1.7933 8.18 1.7933 12.0614 0a.0739.0739 0 01.0785.0095c.1202.099.246.1981.3728.2924a.077.077 0 01-.0066.1276 12.2986 12.2986 0 01-1.873.8914.0766.0766 0 00-.0407.1067c.3604.698.7719 1.3628 1.225 1.9932a.076.076 0 00.0842.0286c1.961-.6067 3.9495-1.5219 6.0023-3.0294a.077.077 0 00.0313-.0552c.5004-5.177-.8382-9.6739-3.5485-13.6604a.061.061 0 00-.0312-.0286zM8.02 15.3312c-1.1825 0-2.1569-1.0857-2.1569-2.419 0-1.3332.9555-2.4189 2.157-2.4189 1.2108 0 2.1757 1.0952 2.1568 2.419 0 1.3332-.9555 2.4189-2.1569 2.4189zm7.9748 0c-1.1825 0-2.1569-1.0857-2.1569-2.419 0-1.3332.9554-2.4189 2.1569-2.4189 1.2108 0 2.1757 1.0952 2.1568 2.419 0 1.3332-.946 2.4189-2.1568 2.4189Z"/></svg>Rejoindre le Discord</button></span></div>
</div>
<div id="sb-menu" class="hidden"></div>
<div id="sb-tip" class="hidden"></div>
<div id="sb-veil" class="hidden"><div id="sb-pf"></div></div>
]==]

JailBreak.ScoreboardMarkup.css = [==[
#sb{position:absolute;top:50%;left:50%;transform:translate(-50%,-50%);width:92vh;min-height:60vh;max-height:70vh;display:flex;flex-direction:column;
  background:rgba(22,28,34,.95);border:1px solid var(--line);border-radius:4px;font-family:var(--font-sans);overflow:hidden}
.sb-head{display:flex;align-items:center;justify-content:space-between;padding:1.2vh 1.8vh;background:var(--bg-900);border-bottom:1px solid var(--line);flex:none}
.sb-title{font-family:var(--font-display);font-weight:700;font-size:2.6vh;line-height:2.8vh;letter-spacing:.04em;text-transform:uppercase}
.sb-sub{color:var(--ink-muted);font-size:1.2vh}
.sb-right{display:flex;align-items:center;gap:2vh}
.sb-fr{display:flex;align-items:center;gap:1.4vh;flex:none}
#sb-discord{display:flex;align-items:center;gap:.6vh;height:2.6vh;padding:0 1vh;border:0;border-radius:2px;background:#5865F2;color:#fff;
  font:700 1.3vh/1 var(--font-display);letter-spacing:.06em;text-transform:uppercase;cursor:pointer}
#sb-discord:hover{background:#4752C4}
#sb-discord svg{width:1.7vh;height:1.7vh;flex:none}
.sb-meta{display:flex;gap:2vh;font-family:var(--font-display);font-weight:600;font-size:1.35vh;letter-spacing:.06em;text-transform:uppercase;color:var(--ink-muted)}
.sb-meta b{color:var(--ink);font-weight:700;font-size:1.9vh;margin-left:.5vh;font-variant-numeric:tabular-nums}
.sb-list{flex:1;overflow-y:auto;padding:.2vh 1.8vh .8vh;min-height:0}
.sb-list::-webkit-scrollbar{width:.6vh} .sb-list::-webkit-scrollbar-thumb{background:var(--line);border-radius:2px}
.sb-team{--role:var(--prisoner);margin-top:.4vh} .sb-team.guard{--role:var(--guard)} .sb-team.escaped{--role:var(--escaped)}
/* 3 parts: avatar + name | badges centered on the board | stats */
.sb-cols-head,.sb-row{display:grid;grid-template-columns:minmax(0,1fr) 8.4vh minmax(0,1fr);align-items:center;gap:1.1vh}
.L{display:flex;align-items:center;gap:1.1vh;min-width:0}
.Rt{display:grid;grid-template-columns:7.4vh 5vh 6vh 5vh 4vh;gap:1.1vh;justify-content:end}
.sb-cols-head{padding:.5vh .6vh .35vh;border-bottom:2px solid var(--role);font-family:var(--font-display);font-weight:600;font-size:1.15vh;
  letter-spacing:.08em;text-transform:uppercase;color:var(--ink-muted)}
.sb-cols-head .t{color:var(--role);font-weight:700;font-size:1.6vh;letter-spacing:.06em;white-space:nowrap}
.sb-cols-head .t span{color:var(--ink-muted);font-weight:600;font-size:1.2vh;margin-left:.8vh}
.sb-cols-head .bh{text-align:center}
.n{text-align:right;font-variant-numeric:tabular-nums}
.sb-row{padding:.15vh .6vh;border-radius:2px;font-size:1.4vh;line-height:2.5vh;cursor:context-menu}
.sb-row:nth-child(odd){background:rgba(34,42,50,.55)}
.sb-row.me{background:var(--bg-700);box-shadow:inset 3px 0 0 var(--role);cursor:pointer}
.sb-row.dead{color:var(--ink-muted)} .sb-row.dead .av{opacity:.35;filter:grayscale(1)} .sb-row.dead .bd{opacity:.55}
.av{flex:none;width:2.4vh;height:2.4vh;border-radius:2px;background:var(--bg-700) center/cover no-repeat;display:flex;align-items:center;justify-content:center;
  font-family:var(--font-display);font-weight:700;font-size:1.1vh;color:var(--ink-muted)}
.name{white-space:nowrap;overflow:hidden;text-overflow:ellipsis;font-weight:600}
.cls{flex:none;display:flex;align-items:center;gap:.4vh;color:var(--role);font:600 1.25vh/1 var(--font-display)}
.cls svg{width:1.7vh;height:1.7vh}
.tag{flex:none;display:inline-block;padding:0 .45vh;border-radius:2px;font-family:var(--font-display);font-size:1.05vh;font-weight:700;
  letter-spacing:.06em;line-height:1.6vh;text-transform:uppercase;border:1px solid var(--line);color:var(--ink-muted)}
.tag.muted{border-color:var(--alert);color:var(--alert)}
.bds{display:flex;gap:.6vh;align-items:center;justify-content:center;--bs:2.3vh}
.sb-row .bd:hover{transform:scale(1.12)}
/* rebirths: a gold star and their number, before the level */
.rb{display:inline-flex;align-items:center;gap:.25vh;margin-right:.9vh;color:var(--warning);font-weight:700}
.n.lv{display:flex;align-items:center;justify-content:flex-end}
.rb svg{width:1.45vh;height:1.45vh;flex:none}.sb-row.dead .rb{opacity:.6}
.pf-sub .rb{margin:0 0 0 1.2vh;vertical-align:middle}
.n.max{color:var(--warning);font-weight:700}
.ping.bad{color:var(--warning)}
.sb-foot{display:flex;justify-content:space-between;align-items:center;padding:.8vh 1.8vh;border-top:1px solid var(--line);background:var(--bg-900);color:var(--ink-muted);font-size:1.2vh;flex:none}
.key{display:inline-block;padding:0 .5vh;border:1px solid var(--line);border-radius:2px;color:var(--ink);font-family:var(--font-display);font-weight:700;margin-right:.4vh}
.sb-row.selected,.sb-row:hover{background:var(--bg-700)}
.sb-row.selected{box-shadow:inset 3px 0 0 var(--role)}
#sb-menu{position:absolute;z-index:10;width:24vh;background:var(--bg-800);border:1px solid var(--line);border-radius:4px;padding:.6vh;
  box-shadow:0 1vh 3vh rgba(0,0,0,.45);font-family:var(--font-sans)}
#sb-menu .who{display:flex;align-items:center;gap:.8vh;padding:.4vh .6vh .8vh;margin-bottom:.4vh;border-bottom:1px solid var(--line);
  font-weight:700;font-size:1.4vh;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#sb-menu .who .av{width:2.6vh;height:2.6vh}
#sb-menu button{display:flex;align-items:center;width:100%;height:3.2vh;padding:0 .8vh;border:0;border-radius:2px;background:transparent;
  color:var(--ink);font:600 1.35vh var(--font-sans);text-align:left;cursor:pointer}
#sb-menu button:hover{background:var(--bg-700)}
#sb-menu button.danger{color:var(--alert)}
#sb-menu button.hl{color:var(--warning)}

/* hover bubble of a badge */
#sb-tip{position:fixed;z-index:20;width:32vh;background:var(--bg-800);border:1px solid var(--line);border-radius:4px;padding:1vh;box-shadow:0 1vh 3vh rgba(0,0,0,.5);pointer-events:none}
#sb-tip h4{margin:0 0 .3vh;font:700 1.6vh/1.1 var(--font-display);letter-spacing:.04em;text-transform:uppercase}
#sb-tip h4 small{margin-left:.8vh;font-size:1.1vh;color:var(--ink-muted);letter-spacing:.08em}
#sb-tip .q{color:var(--ink-muted);font-size:1.25vh;line-height:1.35;margin-bottom:.9vh}
#sb-tip .all{display:flex;flex-wrap:wrap;gap:.5vh;padding-top:.8vh;border-top:1px solid var(--line);--bs:2.2vh}
#sb-tip .lbl{width:100%;font:600 1.05vh/1 var(--font-display);letter-spacing:.08em;text-transform:uppercase;color:var(--ink-muted)}

/* profile: the whole collection */
#sb-veil{position:fixed;top:0;left:0;right:0;bottom:0;z-index:30;background:rgba(8,10,13,.6);display:flex;align-items:center;justify-content:center}
#sb-pf{width:80vh;max-height:90vh;display:flex;flex-direction:column;background:var(--bg-800);border:1px solid var(--line);border-radius:4px;overflow:hidden;box-shadow:0 2vh 6vh rgba(0,0,0,.6)}
.pf-head{--role:var(--prisoner);display:grid;grid-template-columns:7vh 1fr auto;gap:1.6vh;align-items:center;padding:1.6vh 1.8vh;background:var(--bg-900);border-bottom:2px solid var(--role)}
.pf-head.guard{--role:var(--guard)} .pf-head.escaped{--role:var(--escaped)}
.pf-head .av{width:7vh;height:7vh;border-radius:3px;font-size:3vh}
.pf-name{display:flex;align-items:center;gap:1vh;font:700 2.8vh/1.05 var(--font-display);letter-spacing:.03em;text-transform:uppercase;--bs:3vh}
.pf-name .bds{gap:.6vh}
.pf-sub{margin-top:.4vh;color:var(--ink-muted);font-size:1.3vh}
.pf-sub b{color:var(--role);font-weight:700}
.pf-count{text-align:right;font-family:var(--font-display);text-transform:uppercase;letter-spacing:.06em;color:var(--ink-muted);font-weight:600;font-size:1.2vh}
.pf-count b{display:block;color:var(--ink);font-size:3.4vh;line-height:1;letter-spacing:0}
.pf-count b span{font-size:.5em;color:var(--ink-muted)}
.pf-x{width:3.4vh;height:3.4vh;margin-left:1.4vh;border:1px solid var(--line);border-radius:2px;background:transparent;color:var(--ink-muted);font:700 1.6vh var(--font-display);cursor:pointer}
.pf-x:hover{color:var(--ink);background:var(--bg-700)}
.pf-body{overflow-y:auto;padding:.6vh 1.8vh 1.6vh}
.pf-body::-webkit-scrollbar{width:.6vh} .pf-body::-webkit-scrollbar-thumb{background:var(--line);border-radius:2px}
.pf-hint{margin:1vh 0 0;padding:.8vh 1vh;border:1px dashed var(--line);border-radius:3px;color:var(--ink-muted);font-size:1.25vh}
.pf-hint b{color:var(--ink)}
.grp{margin-top:1.4vh}
.grp h5{margin:0 0 .7vh;font:700 1.25vh/1 var(--font-display);letter-spacing:.08em;text-transform:uppercase;color:var(--ink-muted)}
.cards{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:.8vh}
.card{--c:var(--ink-muted);position:relative;display:grid;grid-template-columns:4vh 1fr;gap:1vh;align-items:start;padding:1vh;border:1px solid var(--line);border-radius:3px;
  background:var(--bg-900);text-align:left;color:var(--ink);font:inherit;--bs:4vh}
.card .bd{cursor:inherit}
.card .lk{width:4vh;height:4vh;display:flex;align-items:center;justify-content:center;border:1.5px dashed var(--ink-muted);border-radius:3px;color:var(--ink-muted)}
.card .lk svg{width:55%;height:55%}
.card .t{font:700 1.5vh/1.1 var(--font-display);letter-spacing:.04em;text-transform:uppercase;color:var(--c);padding-right:5vh}
.card .r{display:block;margin-top:.2vh;font:600 1vh/1 var(--font-display);letter-spacing:.08em;text-transform:uppercase;color:var(--ink-muted)}
.card .d{margin-top:.3vh;color:var(--ink-muted);font-size:1.2vh;line-height:1.35}
.card .how{margin-top:.5vh;font:600 1.05vh/1.2 var(--font-display);letter-spacing:.06em;text-transform:uppercase;color:var(--ink-muted)}
.pbar{margin-top:.6vh;height:.6vh;background:var(--bg-700);border-radius:2px;overflow:hidden}
.pbar i{display:block;height:100%;background:var(--c)}
.card.off{opacity:.45} .card.off .t{color:var(--ink-muted)}
.card.pick{cursor:pointer} .card.pick:hover{border-color:var(--ink-muted);background:var(--bg-700)}
.card.on{border-color:var(--c);box-shadow:inset 0 0 0 1px var(--c)}
.card .shown,.card .soon{position:absolute;top:.6vh;right:.7vh;font:700 1vh/1 var(--font-display);letter-spacing:.08em;text-transform:uppercase;padding:.3vh .5vh;border-radius:2px}
.card .shown{color:var(--bg-900);background:var(--ink)}
.card .soon{color:var(--ink-muted);border:1px solid var(--line)}
]==]

JailBreak.ScoreboardMarkup.js = [==[
(function () {
  function el(tag, cls, text) { var e = document.createElement(tag); if (cls) e.className = cls; if (text != null) e.textContent = text; return e; }
  function esc(s) { return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]; }); }

  // Badge list (badges/sv_badges.lua) and catalogs
  var DEFS = { list: [], groups: [], rarities: [], stats: [] }, BY = {}, LAST = null, MYSTATS = null;
  function named(list, id) { for (var i = 0; i < (list || []).length; i++) if (list[i].id === id) return list[i]; return null; }
  JB.on('badgedefs', function (d) {
    DEFS = d || DEFS; BY = {};
    (DEFS.list || []).forEach(function (b) { BY[b.id] = b; });
    if (pfFor) openProfile(pfFor);
  });
  function badgeList(ids) { return (ids || []).filter(function (id) { return BY[id]; }); }
  function chips(ids, full) { return badgeList(ids).map(function (id) { return jbBadge(BY[id], full); }).join(''); }

  // Steam photo when the URL is known, initial otherwise (also if the image fails to load).
  // The node is kept per player and reused on each refresh, so the photo is not reloaded (no blinking).
  var avatars = {};
  function avatar(p) {
    var key = p.uid + "|" + (p.avatar || "");
    if (avatars[p.uid] && avatars[p.uid].key === key) return avatars[p.uid].node;
    var a = el("div", "av", p.name.charAt(0).toUpperCase());
    if (p.avatar) {
      var img = new Image();
      img.onload = function () { a.textContent = ""; a.style.backgroundImage = "url('" + p.avatar + "')"; };
      img.src = p.avatar;
    }
    avatars[p.uid] = { key: key, node: a };
    return a;
  }
  function avatarHTML(p) { var a = avatar(p); return a.outerHTML; }
  function find(uid) {
    if (!LAST) return null;
    var all = [].concat(LAST.guards || [], LAST.escaped || [], LAST.prisoners || []);
    for (var i = 0; i < all.length; i++) if (all[i].uid === uid) return all[i];
    return null;
  }

  function star(n) { return n > 0 ? '<span class="rb"><svg viewBox="0 0 24 24" fill="currentColor"><path d="M12 1.8l3.1 6.6 7.2.9-5.3 5 1.4 7.1L12 17.9l-6.4 3.5L7 14.3l-5.3-5 7.2-.9z"/></svg>' + (+n) + "</span>" : ""; }

  // Hover bubble: name, rarity, line of the badge + the player's whole collection
  var tip = document.getElementById("sb-tip");
  document.addEventListener("mouseover", function (e) {
    var c = e.target.closest ? e.target.closest(".sb-row .bd") : null;
    if (!c) { tip.classList.add("hidden"); return; }
    var row = c.closest(".sb-row"), p = find(+row.dataset.uid), b = BY[c.getAttribute("data-bk")];
    if (!p || !b) return;
    var r = named(DEFS.rarities, b.rarity);
    tip.innerHTML = '<h4 style="color:' + esc(b.color) + '">' + esc(b.name) + (r ? '<small>' + esc(r.name) + '</small>' : '') + '</h4>' +
      (b.desc ? '<div class="q">' + esc(b.desc) + '</div>' : '') +
      '<div class="all"><span class="lbl">Badges de ' + esc(p.name) + ' · ' + badgeList(p.owned).length + '</span>' + chips(p.owned, true) + '</div>';
    tip.classList.remove("hidden");
    var rc = c.getBoundingClientRect(), w = tip.offsetWidth, h = tip.offsetHeight;
    tip.style.left = Math.max(8, Math.min(rc.left - w / 2 + rc.width / 2, window.innerWidth - w - 8)) + "px";
    tip.style.top = (rc.bottom + h + 12 > window.innerHeight ? rc.top - h - 6 : rc.bottom + 6) + "px";
  });

  // Right click menu: badges, profile, mute, report. Stays open across refreshes.
  var menu = document.getElementById("sb-menu");
  var menuFor = null;
  function closeMenu() {
    menuFor = null; menu.classList.add("hidden");
    var sel = document.querySelector(".sb-row.selected"); if (sel) sel.classList.remove("selected");
  }
  function openMenu(p, x, y) {
    closeMenu();
    menuFor = p.uid;
    var row = document.querySelector('.sb-row[data-uid="' + p.uid + '"]'); if (row) row.classList.add("selected");
    menu.innerHTML = "";
    var who = el("div", "who"); who.appendChild(avatar(p).cloneNode(true)); who.appendChild(el("span", "", p.name));
    menu.appendChild(who);
    var actions = [["Voir les badges", "hl", function () { openProfile(p.uid); }], ["Ouvrir le profil Steam", "", function () { if (window.jb) jb.profile(p.uid); }]];
    if (!p.me) {
      actions.push([p.muted ? "Rétablir le son" : "Rendre muet", "", function () { if (window.jb) jb.mute(p.uid); }]);
      actions.push(["Signaler", "danger", function () { if (window.jb) jb.report(p.uid); }]);
    }
    actions.forEach(function (a) {
      var b = el("button", a[1], a[0]);
      b.onclick = function (e) { e.stopPropagation(); closeMenu(); a[2](); };
      menu.appendChild(b);
    });
    menu.classList.remove("hidden");
    // keep the menu on screen
    var w = menu.offsetWidth, h = menu.offsetHeight;
    menu.style.left = Math.min(x + 4, window.innerWidth - w - 8) + "px";
    menu.style.top = Math.min(y + 4, window.innerHeight - h - 8) + "px";
  }
  document.addEventListener("click", closeMenu);
  document.addEventListener("contextmenu", function (e) { if (!e.target.closest(".sb-row")) { e.preventDefault(); closeMenu(); } });

  // Profile: the whole collection. My own: click a badge to show / hide it (up to my slots).
  var veil = document.getElementById("sb-veil"), pf = document.getElementById("sb-pf"), pfFor = null, pfSig = null;
  function closeProfile() { pfFor = null; pfSig = null; veil.classList.add("hidden"); }
  // The TAB data comes twice a second: the profile is only rebuilt when what it shows changed
  function profileSig(p) { return JSON.stringify([p.badges, p.owned, p.slots, p.reb, p.name, (DEFS.list || []).length]); }
  function refreshProfile() {
    var p = find(pfFor);
    if (!p) { closeProfile(); return; }
    if (profileSig(p) !== pfSig) openProfile(pfFor);
  }
  function statOf(b) {
    var st = named(DEFS.stats, b.stat);
    var v = MYSTATS && MYSTATS[b.stat] ? MYSTATS[b.stat] / ((st && st.div) || 1) : 0;
    return { v: Math.floor(v), unit: st && st.unit ? ' ' + st.unit : '' };
  }
  function card(p, b, own, shown) {
    var has = own.indexOf(b.id) >= 0, on = shown.indexOf(b.id) >= 0, pick = p.me && has && !b.soon;
    var r = named(DEFS.rarities, b.rarity), extra = '';
    if (!has && p.me && b.mode === 'stat' && !b.soon && MYSTATS) {
      var s = statOf(b);
      extra = '<div class="pbar"><i style="width:' + Math.min(100, s.v / b.n * 100) + '%"></i></div><div class="how">' + Math.min(s.v, b.n) + ' / ' + b.n + esc(s.unit) + '</div>';
    }
    var lockSvg = '<span class="lk"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/></svg></span>';
    return '<' + (pick ? 'button' : 'div') + ' class="card' + (has ? '' : ' off') + (pick ? ' pick' : '') + (on ? ' on' : '') + '" style="--c:' + esc(b.color) + '" data-pick="' + esc(b.id) + '">' +
      (has || b.soon ? jbBadge(b) : lockSvg) + '<div><div class="t">' + esc(b.name) + (r ? '<span class="r">' + esc(r.name) + '</span>' : '') + '</div>' +
      (b.desc ? '<div class="d">' + esc(b.desc) + '</div>' : '') + (extra || (b.how ? '<div class="how">' + esc(b.how) + '</div>' : '')) + '</div>' +
      (b.soon ? '<span class="soon">Bientôt</span>' : on ? '<span class="shown">Affiché' + (shown.length > 1 ? ' ' + (shown.indexOf(b.id) + 1) : '') + '</span>' : '') +
      '</' + (pick ? 'button' : 'div') + '>';
  }
  function openProfile(uid) {
    var p = find(uid);
    if (!p) { closeProfile(); return; }
    if (pfFor !== uid && p.me && window.jb && jb.mystats) jb.mystats();
    var body = pf.querySelector(".pf-body"), keep = pfFor === uid && body ? body.scrollTop : 0; // same profile: keep the scroll
    pfFor = uid; pfSig = profileSig(p); tip.classList.add("hidden");
    var team = LAST.guards.indexOf(p) >= 0 ? 'guard' : LAST.escaped.indexOf(p) >= 0 ? 'escaped' : 'prisoner';
    var role = { guard: 'Gardien', escaped: 'Évadé', prisoner: 'Prisonnier' }[team];
    var own = badgeList(p.owned), shown = badgeList(p.badges), total = (DEFS.list || []).length;
    var h = '<div class="pf-head ' + team + '">' + avatarHTML(p) +
      '<div><div class="pf-name">' + esc(p.name) + '<span class="bds">' + chips(p.badges) + '</span></div><div class="pf-sub"><b>' + role + '</b>' + (p.reb ? star(p.reb).replace("</span>", (p.reb > 1 ? " rebirths" : " rebirth") + "</span>") : "") + '</div></div>' +
      '<div style="display:flex;align-items:flex-start"><div class="pf-count"><b>' + own.length + '<span> / ' + total + '</span></b>badges</div><button class="pf-x" data-x="1">✕</button></div></div><div class="pf-body">';
    if (p.me) h += '<div class="pf-hint">' + (p.slots > 1 ? 'Clique sur tes badges pour en <b>afficher jusqu’à ' + p.slots + ' dans le TAB</b>. Re-clique pour en retirer un.'
      : 'Clique sur un badge que tu possèdes pour l’<b>afficher dans le TAB</b>. Les VIP peuvent en afficher 3.') + '</div>';
    (DEFS.groups || []).forEach(function (g) {
      // staff badges are only listed for the players who have them
      var bs = (DEFS.list || []).filter(function (b) { return b.group === g.id && (g.id !== 'staff' || own.indexOf(b.id) >= 0); });
      if (!bs.length) return;
      h += '<div class="grp"><h5>' + esc(g.name) + '</h5><div class="cards">' + bs.map(function (b) { return card(p, b, own, shown); }).join('') + '</div></div>';
    });
    pf.innerHTML = h + '</div>';
    veil.classList.remove("hidden");
    pf.querySelector(".pf-body").scrollTop = keep;
  }
  pf.addEventListener("click", function (e) {
    e.stopPropagation();
    if (e.target.closest("[data-x]")) { closeProfile(); return; }
    var c = e.target.closest(".card.pick"), p = find(pfFor);
    if (!c || !p) return;
    var id = c.getAttribute("data-pick"), list = badgeList(p.badges);
    if (p.slots <= 1) list = [id];
    else if (list.indexOf(id) >= 0) list = list.filter(function (x) { return x !== id; });
    else { list.push(id); if (list.length > p.slots) list.shift(); }
    p.badges = list; // shown at once, the server confirms on the next refresh
    if (window.jb && jb.setbadges) jb.setbadges(JSON.stringify(list));
    openProfile(pfFor);
  });
  veil.addEventListener("click", function (e) { if (e.target === veil) closeProfile(); });
  JB.on("mystats", function (s) { MYSTATS = s || {}; if (pfFor) openProfile(pfFor); });
  JB.on("reset", function () { closeMenu(); closeProfile(); tip.classList.add("hidden"); });

  var discord = document.getElementById("sb-discord");
  discord.onclick = function () { if (window.jb && jb.discord) jb.discord(); };

  function team(key, label, players, statLabel) {
    var t = el("div", "sb-team " + key);
    var alive = players.filter(function (p) { return p.status !== "dead"; }).length;
    var head = el("div", "sb-cols-head");
    var title = el("span", "t", label); title.appendChild(el("span", "", alive + " / " + players.length + " en vie"));
    head.appendChild(title);
    head.appendChild(el("span", "bh", "Badges"));
    var rt = el("span", "Rt");
    ["Niveau", "Classe", statLabel, "Morts", "Ping"].forEach(function (c) { rt.appendChild(el("span", "n", c)); });
    head.appendChild(rt);
    t.appendChild(head);
    players.forEach(function (p) {
      var r = el("div", "sb-row" + (p.me ? " me" : "") + (p.status === "dead" ? " dead" : ""));
      r.dataset.uid = p.uid;
      if (menuFor === p.uid) r.classList.add("selected");
      r.oncontextmenu = function (e) { e.preventDefault(); e.stopPropagation(); openMenu(p, e.clientX, e.clientY); };
      if (p.me) r.onclick = function (e) { e.stopPropagation(); closeMenu(); openProfile(p.uid); };
      var L = el("div", "L");
      L.appendChild(avatar(p));
      L.appendChild(el("span", "name", p.name));
      if (p["class"]) { // title + icon of the class (classes/), fixed texts from sh_classes.lua
        var k = el("span", "cls");
        if (p["class"].id && window.jbClassIcon) k.innerHTML = jbClassIcon(p["class"].id);
        if (p["class"].title) k.appendChild(el("span", "", p["class"].title));
        L.appendChild(k);
      }
      if (p.muted) L.appendChild(el("span", "tag muted", "Muet"));
      r.appendChild(L);
      var bds = el("div", "bds"); bds.innerHTML = chips(p.badges); r.appendChild(bds);
      var rt = el("div", "Rt");
      var lv = p["class"] && p["class"].level; // level of the class he plays, gold at the last one (50)
      var g = el("div", "n lv"); g.innerHTML = star(p.reb) + (p.level ? +p.level : "–"); rt.appendChild(g); rt.appendChild(el("div", "n" + (lv >= 50 ? " max" : ""), lv || "–"));
      rt.appendChild(el("div", "n", p.a)); rt.appendChild(el("div", "n", p.b));
      rt.appendChild(el("div", "n ping" + (p.ping > 120 ? " bad" : ""), p.ping));
      r.appendChild(rt);
      t.appendChild(r);
    });
    return t;
  }

  JB.on("scoreboard", function (d) {
    LAST = d;
    ["guards", "escaped", "prisoners"].forEach(function (k) { d[k] = d[k] || []; });
    document.getElementById("sb-server").textContent = d.server;
    document.getElementById("sb-map").textContent = d.map;
    discord.classList.toggle("hidden", !d.discord); // no invite set in cl_scoreboard.lua = no button
    var meta = document.getElementById("sb-meta"); meta.innerHTML = "";
    [["Round", d.round], ["Joueurs", d.count], ["Évasions", d.escapes]].forEach(function (m) {
      var s = el("span", "", m[0]); s.appendChild(el("b", "", m[1])); meta.appendChild(s);
    });
    var list = document.getElementById("sb-list"), scroll = list.scrollTop; list.innerHTML = "";
    // A category is only shown when someone is in it
    if (d.guards.length) list.appendChild(team("guard", "Gardiens", d.guards, "Arrest."));
    if (d.escaped.length) list.appendChild(team("escaped", "Évadés", d.escaped, "Libérés"));
    if (d.prisoners.length) list.appendChild(team("prisoner", "Prisonniers", d.prisoners, "Kills"));
    list.scrollTop = scroll; // the list is rebuilt twice a second: never jump back to the top
    if (pfFor) refreshProfile(); // keeps the profile in step (shown badges, new badge earned), same scroll
  });
})();
]==]

