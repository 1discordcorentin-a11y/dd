-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/moderation/cl_duty_markup.lua
-- HTML / CSS / JS of the staff duty screen (status bar, tickets, context menu). Data and actions: see the matching cl_ file.
JailBreak.DutyMarkup = {
body = [==[
<div id="duty">
  <div id="bg"></div>
  <div id="pill" class="hidden"></div>
  <div id="bar" class="hidden">
    <span class="on"><i></i>En service</span><b id="clock">0:00</b>
    <button id="b-cloak"></button><button id="b-fly"></button><button id="b-phys"></button><button id="b-chams"></button>
    <span class="mut" id="staff"></span>
    <button id="b-quit" class="quit">Quitter</button>
  </div>
  <div id="room" class="hidden"><span>Salle admin</span><b id="room-n"></b><button id="b-room">Terminer et renvoyer</button></div>
  <div id="tickets"></div>
  <div id="feed"></div>
  <div id="watch" class="hidden">
    <div class="w1"><span class="mut">Tu regardes</span><b id="w-n"></b><span id="w-hp"></span><span id="w-ar"></span><span class="mut" id="w-w"></span></div>
    <div class="w2"><kbd>Clic gauche</kbd>Menu<kbd>Clic droit</kbd>Ses yeux / derrière lui<kbd>Espace</kbd>Arrêter</div>
  </div>
  <div id="hint" class="hidden"></div>
  <div id="menu" class="hidden"></div>
  <div id="fly" class="hidden"></div>
  <div id="toasts"></div>
</div>
]==],
css = [==[
#duty{position:absolute;top:0;left:0;right:0;bottom:0;font-family:var(--font-display);--staff:#B07CFF;font-size:1.6vh;color:var(--ink)}
#bg{position:absolute;top:0;left:0;right:0;bottom:0}
#duty button{font-family:var(--font-display);font-weight:600;font-size:1.55vh;color:var(--ink);background:var(--bg-700);border:1px solid var(--line);
  border-radius:2px;padding:0 1vh;height:3.2vh;cursor:pointer;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;display:inline-flex;align-items:center;justify-content:center}
#duty button:hover{background:#2c3640;border-color:#4a5865}
#duty button:active{background:#38444f}
#duty button[disabled]{opacity:.35;cursor:default;background:var(--bg-700);border-color:var(--line)}
#duty .mut{color:var(--ink-muted);font-weight:600}
kbd{font-family:var(--font-display);font-weight:700;font-size:1.3vh;border:1px solid var(--ink-muted);border-radius:2px;padding:0.1vh 0.6vh;margin:0 0.6vh 0 1.4vh;color:#fff}
kbd:first-child{margin-left:0}
.prisoner{--role:var(--prisoner)}.guard{--role:var(--guard)}.escaped{--role:var(--escaped)}

/* Status bar */
#bar{position:absolute;top:2.2vh;left:50%;transform:translateX(-50%);display:flex;align-items:center;background:var(--bg-800);border:1px solid var(--line);
  border-top:0.3vh solid var(--staff);border-radius:2px;padding:0.6vh 0.8vh 0.6vh 1.2vh;white-space:nowrap}
#bar>*{margin-right:1vh}#bar>*:last-child{margin-right:0}
#bar .on{display:flex;align-items:center;font-weight:700;color:var(--staff)}
#bar .on i{width:0.9vh;height:0.9vh;border-radius:50%;background:var(--staff);margin-right:0.8vh}
#bar b{font-variant-numeric:tabular-nums;min-width:5vh}
#bar button{height:2.8vh}
#b-cloak{min-width:8vh}#b-fly{min-width:9.5vh}#b-phys{min-width:10vh}#b-chams{min-width:9vh}
#duty #bar button.lit{border-color:var(--staff);color:var(--staff)}
#b-cloak.warn{color:var(--warning)}
#room{position:absolute;top:7.8vh;left:50%;transform:translateX(-50%);display:flex;align-items:center;background:var(--bg-800);border:1px solid var(--line);border-radius:2px;padding:0.6vh 0.8vh 0.6vh 1.2vh;white-space:nowrap}
#room span{color:var(--ink-muted);font-weight:600;margin-right:0.8vh}#room b{margin-right:1.2vh}#room button{height:2.8vh}
#pill{position:absolute;top:2.2vh;right:2.2vh;cursor:pointer;background:var(--hud-scrim);border-radius:2px;padding:0.7vh 1.2vh;font-weight:600}
#pill b{color:var(--warning);margin-right:0.5vh}#pill i{font-style:normal;color:var(--ink-muted);margin-left:0.8vh}

/* Tickets: top right (user 2026-12-21). The quest tracker, normally there, is hidden on duty. */
#tickets{position:absolute;top:2.2vh;right:2.2vh;width:40vh;max-height:70vh;overflow:hidden}
.cur #tickets{overflow-y:auto}
#tickets::-webkit-scrollbar{width:0.6vh}#tickets::-webkit-scrollbar-thumb{background:#4a5865}
.tk{background:rgba(22,28,34,.94);border:1px solid var(--line);border-radius:2px;margin-bottom:0.6vh;overflow:hidden}
.tk.mine{border-color:var(--staff)}
.tk.gone{opacity:.45}
.tk .h{display:flex;align-items:center;height:3.8vh;padding:0 1.1vh;cursor:pointer}
.tk .h:hover{background:rgba(255,255,255,.04)}
.tk .rs{color:var(--warning);font-weight:700;margin-right:0.9vh;flex:none;max-width:15vh;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.tk.help .rs{color:var(--guard)}
.tk .n{font-weight:700;font-size:1.8vh;color:var(--role,#fff);overflow:hidden;text-overflow:ellipsis;white-space:nowrap;flex:1}
.tk .x{background:var(--warning);color:var(--on-role);font-weight:700;border-radius:2px;padding:0 0.6vh;margin-left:0.8vh;flex:none}
.tk .t{color:var(--ink-muted);font-weight:600;font-variant-numeric:tabular-nums;margin-left:0.9vh;flex:none}
.tk .b{padding:0 1.1vh 1.1vh;font-family:var(--font-sans);font-weight:500;font-size:1.4vh;line-height:2vh}
.tk .b p{margin:0 0 0.5vh;word-break:break-word}
.tk .by{color:var(--ink-muted)}
.tk .f{color:var(--ink);padding-left:1vh;border-left:0.3vh solid var(--warning);margin-bottom:0.7vh}
.tk .g{display:grid;grid-template-columns:1fr 1fr 1fr;grid-gap:0.5vh}
#duty .tk .g button{height:3vh;font-size:1.45vh;padding:0 0.4vh}
#duty .main{background:var(--staff);border-color:var(--staff);color:var(--on-role)}
#duty .main:hover{background:#c49bff;border-color:#c49bff}
#duty .main[disabled]{background:var(--staff);border-color:var(--staff)}
.tk.new .h{animation:tk-new 1.2s}
@keyframes tk-new{0%,60%{background:rgba(245,197,66,.28)}100%{background:transparent}}

/* Team kills: top left, never lower than the chat (starts at 43 % of the screen) */
#feed{position:absolute;top:2.2vh;left:2.2vh;width:31vh}
/* Narrow screens (4:3): below the status bar */
@media (max-aspect-ratio:155/100){#tickets,#feed{top:8.4vh}#feed{max-height:33vh;overflow:hidden}}
.al{background:rgba(22,28,34,.94);border:1px solid var(--line);border-left:0.3vh solid var(--alert);border-radius:2px;padding:0.8vh 1.1vh;margin-bottom:0.6vh}
.al .a1{display:flex;justify-content:space-between;color:var(--alert);font-weight:700;font-size:1.4vh}
.al .a1 span{color:var(--ink-muted);font-weight:600}
.al .a2{font-weight:700;font-size:1.8vh;margin:0.2vh 0 0.7vh;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.al .a2 em{font-style:normal;color:var(--ink-muted);font-weight:600;margin:0 0.6vh}
.al .g{display:grid;grid-template-columns:1fr 1fr;grid-gap:0.5vh}
#duty .al button{height:2.8vh}

/* Watching + hints: bottom center */
#watch{position:absolute;bottom:4vh;left:50%;transform:translateX(-50%);background:var(--bg-800);border:1px solid var(--line);border-top:0.3vh solid var(--staff);border-radius:2px;padding:0.9vh 1.4vh;white-space:nowrap;text-align:center}
.w1{display:flex;align-items:center;justify-content:center;font-size:1.9vh;font-weight:700}.w1>*{margin-right:1.1vh}.w1>*:last-child{margin-right:0}
#w-n{color:var(--role);font-size:2.2vh}#w-hp{color:var(--success)}#w-ar{color:var(--armor)}
.w2,#hint{color:var(--ink-muted);font-weight:600;font-size:1.4vh;margin-top:0.7vh}
#hint{position:absolute;bottom:3vh;left:50%;transform:translateX(-50%);white-space:nowrap;text-shadow:0 1px 3px #000}
.cur #hint{visibility:hidden}

/* Context menu: fixed size, fixed place. A button that cannot be used is greyed, never removed. */
#menu{position:absolute;width:35vh;height:49.4vh;background:var(--bg-800);border:1px solid var(--line);border-top:0.3vh solid var(--role);border-radius:2px;box-shadow:0 1vh 3vh rgba(0,0,0,.5)}
#menu .hd{display:flex;align-items:center;height:7.6vh;padding:0 1.2vh}
#menu .av{width:5.2vh;height:5.2vh;border-radius:2px;background:var(--bg-700);margin-right:1.1vh;flex:none;display:flex;align-items:center;justify-content:center;font-weight:700;font-size:2.6vh;color:var(--role);overflow:hidden}
#menu .av img{width:100%;height:100%;display:block}
#menu .id{flex:1;min-width:0}
#menu .nm{font-weight:700;font-size:2.4vh;line-height:2.6vh;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
#menu .rl{font-weight:600;font-size:1.45vh;color:var(--ink-muted);white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#menu .rl b{color:var(--role)}
#duty #menu .cl{width:3vh;height:3vh;padding:0;align-self:flex-start;margin-top:1vh;background:transparent;border-color:transparent;color:var(--ink-muted);font-size:2vh}
#menu .hpb{height:0.7vh;margin:0 1.2vh;background:rgba(255,255,255,.12);position:relative}
#menu .hpb i{position:absolute;left:0;top:0;bottom:0;background:var(--success)}
#menu .hpb.k{height:0.4vh;margin-top:0.3vh}#menu .hpb.k i{background:var(--armor)}
#menu .st{display:grid;grid-template-columns:1fr 1fr 1fr 1fr;padding:0.9vh 1.2vh 0.3vh;height:5.4vh}
#menu .st div{font-weight:600;font-size:1.25vh;color:var(--ink-muted);line-height:1.7vh}
#menu .st b{display:block;font-size:1.8vh;line-height:2vh;color:var(--ink);font-variant-numeric:tabular-nums;white-space:nowrap}
#menu .st b.w{color:var(--warning)}
#menu .sec{padding:0.6vh 1.2vh 0}
#menu .lb{font-weight:600;font-size:1.3vh;color:var(--ink-muted);height:2.1vh}
#menu .g2,#menu .g3{display:grid;grid-template-columns:1fr 1fr;grid-gap:0.5vh}#menu .g3{grid-template-columns:1fr 1fr 1fr}
#duty #menu .sec button{height:3.6vh;font-size:1.65vh}
#duty #menu button.act{border-color:var(--staff);color:var(--staff)}
#duty #menu button.warnb{color:var(--warning)}#duty #menu button.dng{color:var(--alert)}
#duty #menu button.open{background:#38444f;border-color:var(--ink-muted)}
#menu .ft{position:absolute;left:1.2vh;right:1.2vh;bottom:1.1vh;display:grid;grid-template-columns:1fr 1fr;grid-gap:0.5vh}
#duty #menu .ft button{height:2.8vh;font-size:1.35vh;background:transparent;color:var(--ink-muted)}
#menu.off .hpb,#menu.off .st{opacity:.4}

/* Side panel of a sanction */
#fly{position:absolute;width:30vh;background:var(--bg-800);border:1px solid var(--line);border-radius:2px;padding:1.1vh 1.2vh 1.2vh;box-shadow:0 1vh 3vh rgba(0,0,0,.5)}
#fly h4{margin:0 0 0.9vh;font-size:1.9vh;font-weight:700}
#fly .lb{font-weight:600;font-size:1.3vh;color:var(--ink-muted);margin:0.9vh 0 0.5vh}
#fly .rs{display:grid;grid-gap:0.5vh}
#duty #fly .rs button{justify-content:flex-start;height:3.3vh}
#duty #fly button.sel{border-color:var(--ink);background:#38444f}
#fly .tabs{display:grid;grid-template-columns:1fr 1fr 1fr;grid-gap:0.5vh;margin-bottom:0.9vh}
#duty #fly .tabs button{border-bottom:0.3vh solid var(--c)}
#fly .du{display:grid;grid-template-columns:1fr 1fr 1fr;grid-gap:0.5vh}
#duty #fly .du button{background:#4a2327;border-color:#7d3338;color:#ffd9da;height:3.8vh}
#duty #fly .du button:hover{background:var(--alert);color:var(--on-role)}
#fly input,#rep textarea{width:100%;font-family:var(--font-sans);font-weight:500;font-size:1.5vh;color:var(--ink);background:var(--bg-900);border:1px solid var(--line);border-radius:2px;padding:0 1vh;height:3.3vh;margin-top:0.5vh;user-select:text}
#fly input:focus,#rep textarea:focus{border-color:var(--ink-muted)}

#toasts{position:absolute;top:13vh;left:50%;transform:translateX(-50%);text-align:center;pointer-events:none}
.to{display:table;margin:0.6vh auto 0;background:var(--bg-800);border:1px solid var(--line);border-left:0.3vh solid var(--success);border-radius:2px;padding:0.7vh 1.3vh;font-weight:600;font-size:1.65vh;max-width:70vh}
.to.no{border-left-color:var(--alert)}
]==],
js = [==[
(function () {
  var $ = function (id) { return document.getElementById(id); };
  var root = $("duty"), S = { on: false }, TK = [], cur = false, M = null, I = null, sinceAt = 0, order = [], openId = null, alerts = [], alSeq = 0;
  var ROLE = { prisoner: "Prisonnier", guard: "Gardien", escaped: "Évadé" };
  function ask(o) { if (window.jb && jb.req) jb.req(JSON.stringify(o)); }
  function act(a, o) { o = o || {}; o.what = "act"; o.a = a; ask(o); }
  function el(tag, cls, text) { var e = document.createElement(tag); if (cls) e.className = cls; if (text != null) e.textContent = text; return e; }
  function btn(text, cls, fn, off) { var b = el("button", cls, text); b.disabled = !!off; b.onclick = function (e) { e.stopPropagation(); fn(); }; return b; }
  function show(e, on) { e.classList.toggle("hidden", !on); }
  function clock(s) { s = Math.max(0, Math.floor(s)); var h = Math.floor(s / 3600), m = Math.floor(s / 60) % 60; s = s % 60; return (h ? h + ":" + (m < 10 ? "0" : "") : "") + m + ":" + (s < 10 ? "0" : "") + s; }
  function set(e, t) { t = String(t); if (e.textContent !== t) e.textContent = t; }
  function now() { return Date.now() / 1000; }

  // ---- status bar -------------------------------------------------------------------------------
  function tog(id, text, on) { $(id).textContent = text; $(id).className = on ? "lit" : ""; }
  function keys(l) { var h = ""; for (var i = 0; i < l.length; i += 2) h += "<kbd>" + l[i] + "</kbd>" + l[i + 1]; return h; }
  JB.on("duty", function (d) {
    S = d;
    if (d.since != null) sinceAt = now() - d.since;
    root.className = cur ? "cur" : "";
    show($("bar"), d.on); show($("tickets"), d.on); show($("feed"), d.on);
    show($("watch"), d.on && d.watch > 0);
    show($("hint"), d.on && !(d.watch > 0));
    if (!d.on) { closeMenu(); alerts = []; renderFeed(); show($("room"), false); return; }
    $("b-cloak").textContent = d.cloak ? "Invisible" : "Visible";
    $("b-cloak").className = d.cloak ? "lit" : "warn";
    tog("b-fly", "Noclip (V)", d.fly); tog("b-phys", "Physgun (2)", d.phys); tog("b-chams", "Chams (" + d.key + ")", d.chams);
    $("b-phys").disabled = !(d.perms || {}).teleport;
    $("hint").innerHTML = d.phys ? keys(["Clic gauche", "Attraper un joueur", "Clic droit", "Le figer sur place", "Molette", "Distance", "1", "Lâcher le physgun"])
      : keys(["C maintenu", "Souris", "Clic gauche", "Menu du joueur visé", "2", "Physgun", "V", d.fly ? "Marcher" : "Voler"].concat((d.perms || {}).world ? ["E", "Réparer l'obstacle visé"] : []));
    $("staff").textContent = d.staff > 1 ? d.staff + " en service" : "Seul en service";
    var r = d.room || {}, l = r.list || [];
    show($("room"), r.mine);
    $("room-n").textContent = l.map(function (p) { return p.n; }).join(", ");
    renderTickets(); renderMenu(); refreshInfo();
  });
  $("b-cloak").onclick = function () { ask({ what: "dutycloak" }); };
  $("b-fly").onclick = function () { ask({ what: "dutyfly" }); };
  $("b-phys").onclick = function () { ask({ what: "dutyphys", on: !S.phys }); };
  $("pill").onclick = function () { act("duty_toggle"); };
  $("b-chams").onclick = function () { ask({ what: "chams" }); };
  $("b-quit").onclick = function () { act("duty_toggle"); };
  $("b-room").onclick = function () { act("summon_end"); };

  // ---- mouse --------------------------------------------------------------------------------------
  JB.on("cursor", function (d) {
    cur = d.on; root.className = cur ? "cur" : ""; renderPill();
    if (!cur) { order = []; TK = TK.filter(function (t) { return !t.gone; }); renderTickets(); pruneAlerts(); }
  });
  $("bg").addEventListener("mousedown", function (e) {
    if (e.button === 2) { ask({ what: "cursoroff" }); return; }
    ask({ what: "pick", x: e.clientX / window.innerWidth, y: e.clientY / window.innerHeight });
  });
  document.addEventListener("contextmenu", function (e) { e.preventDefault(); });
  document.addEventListener("focusin", function (e) { if (e.target.tagName === "INPUT") ask({ what: "keyboard", on: true }); });
  document.addEventListener("focusout", function (e) { if (e.target.tagName === "INPUT") ask({ what: "keyboard", on: false }); });

  // ---- tickets ------------------------------------------------------------------------------------
  // While the mouse is out nothing changes place: new tickets go to the end, closed ones stay greyed.
  JB.on("tickets", function (d) {
    var list = (d.list || []).map(function (t) { t.at = now() - t.age; return t; });
    if (cur) {
      var by = {}, out = [];
      list.forEach(function (t) { by[t.id] = t; });
      TK.forEach(function (t) { if (by[t.id]) { out.push(by[t.id]); delete by[t.id]; } else { t.gone = true; out.push(t); } });
      list.forEach(function (t) { if (by[t.id]) out.push(t); });
      list = out;
    }
    TK = list;
    waiting = d.on ? 0 : +d.count || 0; renderPill();
    renderTickets();
  });
  // Off duty: how many tickets wait. A click takes the duty (C held shows the mouse).
  var waiting = 0;
  function renderPill() {
    show($("pill"), waiting > 0);
    $("pill").innerHTML = "<b>" + waiting + "</b>ticket" + (waiting > 1 ? "s" : "") + " en attente<i>" + (cur ? "Prendre mon service" : "!service") + "</i>";
  }
  var fresh = {};
  JB.on("ticketnew", function (d) { fresh[d.id] = now(); renderTickets(); });

  function renderTickets() {
    var box = $("tickets"), top = box.scrollTop;
    box.innerHTML = "";
    if (!S.on) return;
    var open = TK.filter(function (t) { return t.id === openId && !t.gone; })[0] || (openId === 0 ? null : TK.filter(function (t) { return !t.gone; })[0]);
    TK.forEach(function (t) {
      var isOpen = open && open.id === t.id;
      var c = el("div", "tk " + (t.role || "") + (t.help ? " help" : "") + (t.mine ? " mine" : "") + (t.gone ? " gone" : "") + (fresh[t.id] && now() - fresh[t.id] < 1.2 ? " new" : ""));
      var h = el("div", "h");
      h.appendChild(el("span", "rs", t.help ? "Aide" : t.reason));
      h.appendChild(el("span", "n", t.n));
      if (t.count > 1) h.appendChild(el("span", "x", "×" + t.count));
      var age = el("span", "t", t.gone ? "fermé" : t.claimed && !t.mine ? "pris par " + t.claimer : clock(now() - t.at));
      if (!t.gone && !(t.claimed && !t.mine)) age.setAttribute("data-at", t.at);
      h.appendChild(age);
      h.onclick = function () { openId = isOpen ? 0 : t.id; renderTickets(); };
      c.appendChild(h);
      if (isOpen) {
        var b = el("div", "b"), who = t.help ? t.byUid : t.uid;
        if (t.text) b.appendChild(el("p", "", "« " + t.text + " »"));
        if (!t.help) b.appendChild(el("p", "by", "#" + t.id + " par " + t.by.slice(0, 3).join(", ") + (t.by.length > 3 ? " et " + (t.by.length - 3) + " autres" : "")));
        if (t.facts && t.facts.length) { var f = el("div", "f"); t.facts.forEach(function (x) { f.appendChild(el("div", "", x)); }); b.appendChild(f); }
        // Same six places whatever the state of the ticket
        var g = el("div", "g"), other = t.claimed && !t.mine, p = S.perms || {}, r = S.room || {};
        if (t.mine) g.appendChild(btn(t.help ? "Convoquer" : "Convoquer", "main", function () { act("ticket_summon", { id: t.id }); }, !p.teleport || !r.ready));
        else g.appendChild(btn("Prendre", "main", function () { openId = t.id; act("ticket_claim", { id: t.id }); }, other));
        g.appendChild(btn("Regarder", "", function () { ask({ what: "dutywatch", uid: who }); }, !who));
        g.appendChild(btn("Menu", "", function () { ask({ what: "open", uid: who, x: .5, y: .3 }); }, !who));
        g.appendChild(btn("Traité", "", function () { act("ticket_close", { id: t.id, result: "done" }); }, other));
        g.appendChild(btn("Sans suite", "", function () { act("ticket_close", { id: t.id, result: "rejected" }); }, other));
        g.appendChild(btn("Rendre", "", function () { act("ticket_release", { id: t.id }); }, !t.mine));
        b.appendChild(g); c.appendChild(b);
      }
      box.appendChild(c);
    });
    box.scrollTop = top;
  }

  // ---- team kills -----------------------------------------------------------------------------------
  JB.on("tk", function (d) { d.at = now(); d.id = ++alSeq; alerts.push(d); if (alerts.length > 4) alerts.shift(); renderFeed(); });
  function pruneAlerts() {
    if (cur) return;
    var n = alerts.length;
    alerts = alerts.filter(function (a) { return now() - a.at < 25; });
    if (alerts.length !== n) renderFeed();
  }
  function renderFeed() {
    var f = $("feed"); f.innerHTML = "";
    alerts.forEach(function (a) {
      var c = el("div", "al " + a.role), h = el("div", "a1", "Team kill"), t = el("span", "", clock(now() - a.at));
      t.setAttribute("data-at", a.at); h.appendChild(t); c.appendChild(h);
      var l = el("div", "a2"); l.appendChild(document.createTextNode(a.an)); l.appendChild(el("em", "", a.w || "a tué")); l.appendChild(document.createTextNode(a.vn)); c.appendChild(l);
      var g = el("div", "g");
      g.appendChild(btn("Menu", "", function () { ask({ what: "open", uid: a.a, x: .5, y: .3 }); }));
      g.appendChild(btn("Regarder", "", function () { ask({ what: "dutywatch", uid: a.a }); }));
      c.appendChild(g); f.appendChild(c);
    });
  }

  // ---- context menu -----------------------------------------------------------------------------------
  var menu = $("menu"), fly = $("fly"), flyKind = null, level = null, reason = null;
  function px(vh) { return vh * window.innerHeight / 100; }
  JB.on("menuopen", function (d) {
    M = d; I = null; closeFly();
    show(menu, true);
    // Placed once, beside the click, whole on the screen. Never moved again.
    var W = window.innerWidth, H = window.innerHeight, w = menu.offsetWidth, h = menu.offsetHeight;
    var x = d.x * W + px(5), y = d.y * H - px(12);
    if (x + w > W - px(2)) x = d.x * W - px(5) - w;
    menu.style.left = Math.round(Math.max(px(2), Math.min(x, W - w - px(2)))) + "px";
    menu.style.top = Math.round(Math.max(px(2), Math.min(y, H - h - px(2)))) + "px";
    renderMenu();
  });
  function closeMenu() { M = null; I = null; show(menu, false); closeFly(); }
  JB.on("menuclose", closeMenu);
  JB.on("info", function (d) { if (M && M.uid === d.uid) { I = d; renderMenu(); } });
  JB.on("gone", function (d) { if (M && M.uid === d.uid) { M.gone = true; closeFly(); renderMenu(); } });

  function renderMenu() {
    if (!M) return;
    var i = I || { n: M.n, role: M.role }, p = S.perms || {}, r = S.room || {}, no = M.gone || !I, u = { uid: M.uid };
    function go(a, extra) { return function () { var o = extra || {}; o.uid = M.uid; act(a, o); setTimeout(refreshInfo, 350); }; }
    menu.className = (i.role || "") + (M.gone ? " off" : "");
    menu.innerHTML = "";
    var hd = el("div", "hd"), av = el("div", "av");
    if (i.avatar && /^https:\/\//.test(i.avatar)) { var im = el("img"); im.src = i.avatar; av.appendChild(im); } else av.textContent = (i.n || "?").charAt(0).toUpperCase();
    hd.appendChild(av);
    var id = el("div", "id"); id.appendChild(el("div", "nm", i.n));
    var rl = el("div", "rl"); rl.appendChild(el("b", "", ROLE[i.role] || "")); rl.appendChild(document.createTextNode(M.gone ? " · déconnecté" : I ? " · " + i.rank + " · " + i.ping + " ms" : "")); id.appendChild(rl);
    hd.appendChild(id); hd.appendChild(btn("×", "cl", function () { closeMenu(); ask({ what: "menuclosed" }); })); menu.appendChild(hd);
    menu.insertAdjacentHTML("beforeend", '<div class="hpb"><i id="m-hp"></i></div><div class="hpb k"><i id="m-ar"></i></div>');
    var st = el("div", "st");
    [["Vie", "m-hpt", ""], ["Distance", "m-dist", ""], ["K / M", "", I ? i.k + " / " + i.d : "–"], ["Points", "", I ? i.points : "–"]].forEach(function (s, n) {
      var c = el("div"), v = el("b", n === 3 && I && i.points > 0 ? "w" : "", s[2]); if (s[1]) v.id = s[1]; c.appendChild(v); c.appendChild(document.createTextNode(s[0])); st.appendChild(c);
    });
    menu.appendChild(st);
    function sec(name, cls, list) { var s = el("div", "sec"), g = el("div", cls); s.appendChild(el("div", "lb", name)); list.forEach(function (b) { g.appendChild(b); }); s.appendChild(g); menu.appendChild(s); }
    var watching = S.watch === M.uid;
    sec("Déplacer", "g2", [
      btn("Aller vers", "", go("duty_goto"), no || !p.teleport),
      btn("Amener ici", "", go("duty_bring"), no || !p.teleport || !i.can || !i.alive || i.summoned),
      btn("Convoquer", "", go("summon"), no || !p.teleport || !i.can || i.summoned || !r.ready || (r.by && !r.mine)),
      btn("Renvoyer", i.summoned ? "act" : "", go("duty_back"), no || !p.teleport || !i.back)]);
    sec("Surveiller", "g2", [
      btn(watching ? "Ne plus regarder" : "Regarder", watching ? "act" : "", function () { ask({ what: "dutywatch", uid: watching ? 0 : M.uid }); }, no),
      btn(i.locked && !i.summoned ? "Libérer" : "Figer", i.locked && !i.summoned ? "act" : "", go("duty_lock"), no || !p.teleport || !i.can || i.summoned || (!i.alive && !i.locked))]);
    sec("Aider", "g2", [
      btn(I && i.refunds > 0 ? "Rembourser (" + i.refunds + ")" : "Rembourser", "", go("refund_last"), no || !p.refund || !(i.refunds > 0)),
      btn("Soigner", "", go("heal"), no || !p.give || !i.alive)]);
    sec("Sanctionner", "g3", [
      btn("Avertir", "warnb" + (flyKind === "warn" ? " open" : ""), function () { openFly("warn"); }, no || !p.warn || !i.can),
      btn("Kick", "warnb" + (flyKind === "kick" ? " open" : ""), function () { openFly("kick"); }, no || !p.kick || !i.can),
      btn("Ban", "dng" + (flyKind === "ban" ? " open" : ""), function () { openFly("ban"); }, no || !p.ban || !i.can)]);
    var ft = el("div", "ft");
    ft.appendChild(btn(i.sid || "SteamID", "", function () { ask({ what: "copy", text: i.sid }); toast({ text: "SteamID copié", ok: true }); }, !i.sid));
    ft.appendChild(btn("Profil Steam", "", function () { ask({ what: "profile", uid: M.uid }); }, no));
    menu.appendChild(ft);
    live(M.live || { hp: i.hp || 0, ar: i.ar || 0, dist: null });
  }
  function refreshInfo() { if (M && !M.gone) ask({ what: "dutyinfo", uid: M.uid }); }
  function live(d) {
    if (!$("m-hp")) return;
    $("m-hp").style.width = Math.min(100, d.hp) + "%"; $("m-ar").style.width = Math.min(100, d.ar) + "%";
    set($("m-hpt"), d.alive === false ? "Mort" : d.hp + (d.ar > 0 ? " + " + d.ar : ""));
    set($("m-dist"), d.dist == null ? "–" : d.dist + " m");
  }
  JB.on("live", function (d) {
    if (d.on === "menu") {
      if (!M || M.uid !== d.uid) return;
      M.live = d; live(d);
      if (I && (I.alive !== d.alive || I.role !== d.role)) refreshInfo();
    } else {
      var w = $("watch"); w.className = d.role; set($("w-n"), d.n);
      set($("w-hp"), d.alive ? d.hp + " PV" : "Mort"); set($("w-ar"), d.ar > 0 ? d.ar + " Kevlar" : ""); set($("w-w"), d.w || "");
    }
  });

  // ---- sanctions ----------------------------------------------------------------------------------------
  function closeFly() { flyKind = null; show(fly, false); fly.innerHTML = ""; }
  function openFly(kind) {
    if (flyKind === kind) { closeFly(); renderMenu(); return; }
    flyKind = kind; reason = null; level = level || (S.warns && S.warns[0] && S.warns[0].id);
    renderFly(); renderMenu();
    show(fly, true);
    var m = menu.getBoundingClientRect(), w = fly.offsetWidth, x = m.right + px(.8);
    if (x + w > window.innerWidth - px(1)) x = m.left - w - px(.8);
    fly.style.left = Math.round(x) + "px"; placeFly();
  }
  function placeFly() { var m = menu.getBoundingClientRect(); fly.style.top = Math.round(Math.max(px(2), m.bottom - fly.offsetHeight)) + "px"; }
  function done(a, o) { o.uid = M.uid; act(a, o); closeFly(); renderMenu(); if (a === "duty_warn") setTimeout(refreshInfo, 350); }
  function field(ph, enter) {
    var i = el("input"); i.maxLength = 80; i.placeholder = ph;
    i.onkeydown = function (e) { e.stopPropagation(); if (e.keyCode === 13 && i.value.trim()) enter(i.value.trim()); };
    return i;
  }
  function renderFly() {
    fly.innerHTML = "";
    var rs = el("div", "rs");
    if (flyKind === "warn") {
      fly.appendChild(el("h4", "", "Avertir " + (I ? I.n : "")));
      var tabs = el("div", "tabs");
      (S.warns || []).forEach(function (w) {
        var b = btn(w.name + " " + w.pts, w.id === level ? "sel" : "", function () { level = w.id; renderFly(); placeFly(); }, w.id === "severe" && !(S.perms || {}).severe);
        b.style.setProperty("--c", w.color); tabs.appendChild(b);
      });
      fly.appendChild(tabs);
      var lv = (S.warns || []).filter(function (w) { return w.id === level; })[0] || { reasons: [] };
      lv.reasons.forEach(function (x) { rs.appendChild(btn(x, "", function () { done("duty_warn", { level: level, reason: x }); })); });
      fly.appendChild(rs);
      fly.appendChild(field("Autre motif, puis Entrée", function (v) { done("duty_warn", { level: level, reason: v }); }));
    } else if (flyKind === "kick") {
      fly.appendChild(el("h4", "", "Kick " + (I ? I.n : "")));
      (S.kickReasons || []).forEach(function (x) { rs.appendChild(btn(x, "", function () { done("duty_kick", { reason: x }); })); });
      fly.appendChild(rs);
      fly.appendChild(field("Autre motif, puis Entrée", function (v) { done("duty_kick", { reason: v }); }));
    } else {
      // The reason is already chosen: one click on a length bans at once
      fly.appendChild(el("h4", "", "Ban " + (I ? I.n : "")));
      reason = reason || (S.banReasons || ["Cheat"])[0];
      var input = field("Autre motif", function () {});
      (S.banReasons || []).forEach(function (x) { rs.appendChild(btn(x, x === reason ? "sel" : "", function () { reason = x; renderFly(); })); });
      fly.appendChild(rs); fly.appendChild(input);
      fly.appendChild(el("div", "lb", "Un clic sur la durée bannit tout de suite"));
      var du = el("div", "du");
      (S.bans || []).forEach(function (b) { du.appendChild(btn(b.name, "", function () { done("duty_ban", { minutes: b.m, reason: input.value.trim() || reason }); })); });
      fly.appendChild(du);
    }
  }

  // ---- toasts, clocks --------------------------------------------------------------------------------------
  function toast(d) {
    var t = el("div", "to" + (d.ok === false ? " no" : ""), d.text); $("toasts").appendChild(t);
    while ($("toasts").children.length > 3) $("toasts").removeChild($("toasts").firstChild);
    setTimeout(function () { if (t.parentNode) t.parentNode.removeChild(t); }, 4500);
  }
  JB.on("toast", toast);
  setInterval(function () {
    if (!S.on) return;
    set($("clock"), clock(now() - sinceAt));
    var l = document.querySelectorAll("[data-at]");
    for (var i = 0; i < l.length; i++) set(l[i], clock(now() - +l[i].getAttribute("data-at")));
    pruneAlerts();
  }, 1000);
})();
]==],
}

