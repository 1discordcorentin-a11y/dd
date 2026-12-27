-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/hud/cl_hud_markup.lua
-- HTML / CSS / JS of the HUD. The data comes from cl_hud.lua through JB.emit("hud", state).
JailBreak.HUDMarkup = {}

JailBreak.HUDMarkup.body = [==[
<div id="hud" class="hidden">
  <div id="topbar" class="topbar"></div>

  <!-- Squad stack (validated mockup v3): you at the bottom left, squad mates above, bottom to top -->
  <div class="stack" id="stack">
    <div class="p me" id="status">
      <div class="top"><span class="dot" id="me-dot"></span><span class="nm" id="me-name"></span><span class="tag" id="me-tag"></span><span class="hm off" id="me-helm"><svg viewBox="0 0 24 24"><path fill="currentColor" d="M3 16.5C3 10.7 7 6 12 6s9 4.7 9 10.5V18H3z"/><path fill="#0e1216" opacity=".45" d="M12 7.6v5.2h1.2V7.7z"/><rect x="2" y="17" width="20" height="2.2" rx="1" fill="currentColor"/></svg></span><span class="mic" id="me-mic"><svg viewBox="0 0 24 24"><rect x="8.5" y="2.5" width="7" height="12" rx="3.5" fill="currentColor"/><path d="M5 11.5a7 7 0 0 0 14 0M12 18.5V22" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"/></svg></span><span class="right">PV <b id="hp-value">100</b></span></div>
      <div class="bar"><i id="hp-fill"></i><s id="hp-lost"></s></div>
      <div class="seg ar" id="armor-seg"></div>
    </div>
    <div class="mates" id="mates"></div>
  </div>

  <div class="weapon block" id="weapon">
    <div class="weapon-name" id="weapon-name"></div>
    <div class="ammo" id="ammo"><span id="clip">0</span><small> / <span id="reserve">0</span></small></div>
  </div>
  <div class="tool" id="tool-taser">
    <div class="tool-row"><div class="tool-name"><svg class="ico" viewBox="0 0 24 24"><path d="M13 2 4 14h7l-1 8 9-12h-7z" fill="currentColor"/></svg>Taser</div><div class="tool-state" id="taser-state">Prêt</div></div>
    <div class="tool-track"><i id="taser-fill"></i><svg class="bolts" id="bolts"></svg></div>
  </div>

  <div class="tool" id="tool-cuffs">
    <div class="tool-row"><div class="tool-name"><svg class="ico lock" viewBox="0 -3 18 23"><path class="shackle" d="M4 9V6a5 5 0 0 1 10 0v3" fill="none" stroke="currentColor" stroke-width="2.4"/><rect x="1" y="9" width="16" height="11" rx="2" fill="currentColor"/></svg>Menottes</div><div class="tool-state" id="cuffs-state">Prêt</div></div>
    <div class="tool-track"><i id="cuffs-fill"></i></div>
    <div class="tool-sub" id="cuffs-sub">Maintiens clic gauche sur un prisonnier</div>
  </div>

  <div class="tool" id="tool-pick">
    <div class="tool-row"><div class="tool-name"><svg class="ico pick" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><g transform="rotate(-42 12 12)"><rect x="1" y="6.8" width="8.5" height="4.6" rx="2.3"/><path d="M9.5 9.1H14M4 16.2H19.5v-2.7"/><path class="pick-tip" d="M14 9.1h6c1.6 0 2.5-.9 2.5-2.6"/></g></svg>Crochet</div><div class="tool-state" id="pick-state">Prêt</div></div>
    <div class="tool-track"><i id="pick-fill"></i><span class="pins" id="pins"><b></b><b></b><b></b><b></b><b></b></span></div>
    <div class="tool-sub" id="pick-sub">Maintiens clic gauche sur une porte rouge</div>
  </div>

  <div class="tool" id="tool-repair">
    <div class="tool-row"><div class="tool-name"><svg class="ico wrench" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M14.7 6.3a1 1 0 0 0 0 1.4l1.6 1.6a1 1 0 0 0 1.4 0l3.8-3.8a6 6 0 0 1-7.9 7.9l-6.9 6.9a2.1 2.1 0 0 1-3-3l6.9-6.9a6 6 0 0 1 7.9-7.9z"/></svg>Réparation</div><div class="tool-state" id="repair-state">Prêt</div></div>
    <div class="tool-track"><i id="repair-fill"></i></div>
    <div class="tool-sub" id="repair-sub">Maintiens clic gauche sur un obstacle cassé</div>
  </div>
  <div class="tool" id="tool-pocket">
    <div class="tool-row"><div class="tool-name"><svg class="ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><rect x="2.5" y="5" width="19" height="14" rx="2"/><path d="M2.5 9.5h19M6 15h5"/></svg>Fouille</div><div class="tool-state" id="pocket-state"></div></div>
    <div class="tool-track"><i id="pocket-fill"></i></div>
    <div class="tool-sub" id="pocket-sub"></div>
  </div>
  <div class="tool" id="tool-bomb">
    <div class="tool-row"><div class="tool-name"><svg class="ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><circle cx="10" cy="15" r="7"/><path d="M15 10l2.5-2.5M17.5 7.5c0-2.5 1.5-4 4-4"/></svg>Bombe</div><div class="tool-state" id="bomb-state">Prête</div></div>
    <div class="tool-track"><i id="bomb-fill"></i></div>
    <div class="tool-sub" id="bomb-sub">Maintiens clic gauche sur un obstacle</div>
  </div>
</div>
]==]

JailBreak.HUDMarkup.css = [==[
#hud{position:absolute;top:0;left:0;right:0;bottom:0;font-family:var(--font-display);--role:var(--prisoner)}
#hud.guard{--role:var(--guard)} #hud.escaped{--role:var(--escaped)}
.block{position:absolute;background:var(--hud-scrim);border-radius:2px;padding:1.1vh 1.1vh}

/* Squad stack (validated mockup v3): same simple row for everybody */
.stack{position:absolute;left:2.6vh;bottom:2.6vh;width:32vh;display:flex;flex-direction:column-reverse}
.mates{display:flex;flex-direction:column-reverse}
.p{margin-top:1.5vh;--role:var(--prisoner)}
.p.guard{--role:var(--guard)} .p.escaped{--role:var(--escaped)}
.p .top{display:flex;align-items:center;font-weight:700;font-size:2.1vh;line-height:1.1;text-shadow:0 1px 3px #000,0 0 6px rgba(0,0,0,.6)}
.p .dot{width:1.15vh;height:1.15vh;border-radius:50%;margin-right:0.85vh;flex:none;box-shadow:0 0 0 0.25vh rgba(0,0,0,.55);background:var(--role)}
.p .nm{overflow:hidden;text-overflow:ellipsis;white-space:nowrap;padding:0.4vh 0.6vh;margin:-0.4vh -0.6vh} /* room for the text shadow (overflow would cut it) */
.p .tag{margin-left:0.95vh;font-size:1.22vh;font-weight:700;padding:0.12vh 0.8vh;border-radius:2px;background:rgba(0,0,0,.5);color:var(--role);
  text-transform:uppercase;letter-spacing:.05em;white-space:nowrap;text-shadow:none}
.p .right{margin-left:auto;padding-left:1vh;font-size:1.47vh;font-weight:600;color:var(--ink-muted);white-space:nowrap}
.p .right b{color:var(--ink);font-size:1.7vh;margin-left:0.3vh;font-variant-numeric:tabular-nums}
.p .bar{height:0.75vh;margin-top:0.45vh;background:rgba(255,255,255,.14);position:relative;box-shadow:0 1px 3px rgba(0,0,0,.5)}
.p .bar i{position:absolute;left:0;top:0;bottom:0;background:var(--success);transition:width .25s} /* green for everybody: red read as "dead" (user choice 2026-12-14) */
.p .bar s{position:absolute;top:0;bottom:0;width:0;background:var(--alert);opacity:.85;text-decoration:none} /* what was just lost, shrinks in 0.6 s */
.seg{display:flex;margin-top:0.3vh}
.seg i{flex:1;height:0.5vh;margin-right:0.2vh;background:rgba(255,255,255,.14);box-shadow:0 1px 2px rgba(0,0,0,.5)}
.seg i:last-child{margin-right:0} .seg.ar i.on{background:var(--armor)}
.p.me .top{font-size:2.4vh} .p.me .bar{height:0.95vh} .p.me .seg i{height:0.6vh}
.p.dead{opacity:.5} .p.dead .bar i{background:#56606a} .p.dead .nm{text-decoration:line-through}
.p.hit{animation:hp-hit .35s}
/* Helmet (gameplay/sv_helmet.lua), validated mockup variant A: next to the role tag, Kevlar blue.
   Bought: pops in. Broken by a bullet: white flash, red, then gone. No helmet: nothing shown. */
.hm{display:inline-flex;flex:none;width:0.85em;height:0.85em;margin-left:0.35em;color:var(--armor);filter:drop-shadow(0 1px 2px #000)}
.hm svg{width:100%;height:100%;display:block}
.hm.off{display:none}
/* Own microphone (hud/cl_voice.lua): fixed icon, only while talking */
.mic{display:none;flex:none;width:0.85em;height:0.85em;margin-left:0.35em;color:var(--ink);filter:drop-shadow(0 1px 2px #000)}
.mic.on{display:inline-flex}
.mic svg{width:100%;height:100%;display:block}
.hm.brk{animation:hm-brk .7s forwards}
@keyframes hm-brk{0%{color:#fff;transform:scale(1.35)}35%{color:var(--alert);transform:scale(1.1)}100%{color:var(--alert);transform:scale(.6) translateY(.3em);opacity:0}}
.hm.new{animation:hm-pop .35s}
@keyframes hm-pop{0%{transform:scale(.3);opacity:0}70%{transform:scale(1.2)}}
@keyframes hp-hit{20%{transform:translateX(-0.4vh)}40%{transform:translateX(0.4vh)}60%{transform:translateX(-0.2vh)}}

.weapon{right:2.2vh;bottom:2.2vh;min-width:20vh;text-align:right}
.weapon-name{font-weight:700;font-size:1.6vh;letter-spacing:.06em;text-transform:uppercase}
.ammo{font-weight:700;font-size:4.4vh;line-height:4.4vh;margin-top:0.4vh;font-variant-numeric:tabular-nums}
.ammo small{font-size:2vh;color:var(--ink-muted)}
.ammo.low #clip{color:var(--warning)}

.topbar{position:absolute;top:2.2vh;left:50%;transform:translateX(-50%);display:flex;align-items:center;gap:1vh;
  background:var(--hud-scrim);border:1px solid transparent;border-radius:2px;padding:0.6vh 1.2vh;white-space:nowrap;
  font-weight:600;font-size:1.4vh;letter-spacing:.06em;text-transform:uppercase}
.topbar .sep{width:0.4vh;height:0.4vh;background:var(--ink-muted)}
.topbar .accent{color:var(--role)} .topbar .alert{color:var(--alert)}
.topbar.alerting{border-color:var(--alert)}

/* Guard tools: bottom center, only while the tool is held */
.tool{position:absolute;left:50%;bottom:5vh;width:34vh;margin-left:-17vh;padding:1vh 1.4vh 1.2vh;border-radius:2px;
  background:var(--hud-scrim);opacity:0;transform:translateY(1vh);transition:opacity .18s,transform .18s}
.tool.on{opacity:1;transform:none}
.tool-row{display:flex;align-items:center;justify-content:space-between;margin-bottom:0.7vh}
.tool-name{display:flex;align-items:center;font-weight:700;font-size:2vh;letter-spacing:.04em;text-transform:uppercase}
.ico{width:1.8vh;height:1.8vh;margin-right:0.8vh;overflow:visible}
.ico.lock{height:2.3vh}
.tool-state{font-weight:600;font-size:1.6vh;color:var(--ink-muted);font-variant-numeric:tabular-nums}
.tool-track{position:relative;height:1.2vh;background:var(--line)}
.tool-track i{position:absolute;left:0;top:0;bottom:0;width:0}
.tool-sub{margin-top:0.6vh;font-family:var(--font-sans);font-weight:500;font-size:1.3vh;color:var(--ink-muted);height:1.8vh;
  white-space:nowrap;overflow:hidden;text-overflow:ellipsis}

#tool-taser .ico{color:var(--guard)}
#taser-fill{background:var(--guard);box-shadow:0 0 1vh rgba(76,148,255,.55)}
#tool-taser.ready #taser-fill{box-shadow:0 0 1.6vh rgba(76,148,255,.9)} /* static glow: a looping animation would repaint the page every frame */
#tool-taser.ready #taser-state{color:var(--guard)}
#tool-taser.shock{animation:tool-shake .45s linear}
#tool-taser.shock .tool-track{animation:tool-flick .45s steps(1)}
@keyframes tool-shake{0%,100%{transform:none}10%{transform:translate(-0.6vh,0.2vh)}20%{transform:translate(0.5vh,-0.3vh)}
  30%{transform:translate(-0.5vh,-0.1vh)}40%{transform:translate(0.4vh,0.3vh)}55%{transform:translate(-0.3vh,0.1vh)}
  70%{transform:translate(0.2vh,-0.2vh)}85%{transform:translate(-0.1vh,0.1vh)}}
@keyframes tool-flick{0%{background:#fff}12%{background:var(--line)}24%{background:#cfe0ff}36%{background:var(--line)}55%{background:#9cc3ff}70%{background:var(--line)}}
.bolts{position:absolute;left:-1vh;right:-1vh;top:-2.2vh;width:calc(100% + 2vh);height:5.6vh;overflow:visible}
.bolts polyline{fill:none;stroke:#fff;stroke-width:2;stroke-linejoin:round;filter:drop-shadow(0 0 4px #4C94FF)}

#cuffs-fill{background:var(--prisoner)}
#tool-cuffs.done #cuffs-fill{background:var(--success);box-shadow:0 0 1.4vh rgba(124,214,82,.7)}
#tool-cuffs.done{animation:tool-pop .35s cubic-bezier(.3,1.6,.5,1)}
#tool-cuffs.done #cuffs-state,#tool-cuffs.done .ico{color:var(--success)}
#tool-cuffs.fast #cuffs-fill{background:linear-gradient(90deg,var(--guard),var(--success))}
#tool-cuffs.fail #cuffs-fill{background:var(--alert)}
#tool-cuffs.fail{animation:tool-shake .35s linear}
#tool-cuffs.fail #cuffs-state{color:var(--alert)}
@keyframes tool-pop{0%{transform:scale(1)}40%{transform:scale(1.06)}100%{transform:scale(1)}}
.shackle{transform:translateY(-3px);transition:transform .25s cubic-bezier(.3,1.6,.5,1)}
#tool-cuffs.done .shackle{transform:none}

/* Lockpick: 5 pins along the bar set one by one */
#tool-pick .ico{color:var(--prisoner)}
#pick-fill{background:var(--prisoner)}
.pins{position:absolute;left:0;right:0;top:-0.5vh;bottom:-0.5vh}
.pins b{position:absolute;top:0;bottom:0;width:0.35vh;margin-left:-0.35vh;background:#5a6672;transition:background .15s}
.pins b:nth-child(1){left:20%} .pins b:nth-child(2){left:40%} .pins b:nth-child(3){left:60%} .pins b:nth-child(4){left:80%} .pins b:nth-child(5){left:100%}
.pins b.set{background:#fff;box-shadow:0 0 0.8vh rgba(242,140,40,.9);animation:pin-set .25s ease-out}
@keyframes pin-set{0%{transform:translateY(0.6vh)}60%{transform:translateY(-0.3vh)}100%{transform:none}}
#tool-pick.tick .pick-tip{animation:pick-jiggle .2s}
@keyframes pick-jiggle{50%{transform:rotate(-8deg);transform-origin:12px 12px}}
#tool-pick.done #pick-fill{background:var(--success);box-shadow:0 0 1.4vh rgba(124,214,82,.7)}
#tool-pick.done .pins b{background:var(--success);box-shadow:none}
#tool-pick.done{animation:tool-pop .35s cubic-bezier(.3,1.6,.5,1)}
#tool-pick.done #pick-state,#tool-pick.done .ico{color:var(--success)}
#tool-pick.fail #pick-fill{background:var(--alert)}
#tool-pick.fail{animation:tool-shake .35s linear}
#tool-pick.fail #pick-state{color:var(--alert)}
#tool-pick.broken .ico{color:var(--alert)}
#tool-pocket .ico{color:var(--prisoner)}
#pocket-fill{background:var(--prisoner)}
#tool-pocket.done #pocket-fill{background:var(--success);box-shadow:0 0 1.4vh rgba(124,214,82,.7)}
#tool-pocket.done{animation:tool-pop .35s cubic-bezier(.3,1.6,.5,1)}
#tool-pocket.done #pocket-state,#tool-pocket.done .ico{color:var(--success)}
#tool-pocket.fail #pocket-fill{background:var(--alert)}
#tool-pocket.fail{animation:tool-shake .35s linear}
#tool-pocket.fail #pocket-state{color:var(--alert)}
#tool-bomb .ico{color:var(--prisoner)}
#bomb-fill{background:var(--prisoner)}
#tool-bomb.duo #bomb-fill{background:linear-gradient(90deg,var(--prisoner),#fff)}
#tool-bomb.duo #bomb-state{color:var(--ink)}
#tool-bomb.done #bomb-fill{background:var(--success);box-shadow:0 0 1.4vh rgba(124,214,82,.7)}
#tool-bomb.done{animation:tool-pop .35s cubic-bezier(.3,1.6,.5,1)}
#tool-bomb.done #bomb-state,#tool-bomb.done .ico{color:var(--success)}
#tool-bomb.fail #bomb-fill{background:var(--alert)}
#tool-bomb.fail{animation:tool-shake .35s linear}
#tool-bomb.fail #bomb-state{color:var(--alert)}
#tool-repair .ico{color:var(--guard)}
#repair-fill{background:var(--guard)}
#tool-repair.kit #repair-fill{background:linear-gradient(90deg,var(--guard),#fff)}
#tool-repair.run .wrench{animation:wrench-turn .6s ease-in-out infinite alternate;transform-origin:12px 12px} /* only while repairing */
@keyframes wrench-turn{from{transform:rotate(-12deg)}to{transform:rotate(14deg)}}
#tool-repair.done #repair-fill{background:var(--success);box-shadow:0 0 1.4vh rgba(124,214,82,.7)}
#tool-repair.done{animation:tool-pop .35s cubic-bezier(.3,1.6,.5,1)}
#tool-repair.done #repair-state,#tool-repair.done .ico{color:var(--success)}
#tool-repair.fail #repair-fill{background:var(--alert)}
#tool-repair.fail{animation:tool-shake .35s linear}
#tool-repair.fail #repair-state{color:var(--alert)}
#tool-repair.fail .ico{animation:none}
#tool-pick.broken .pick-tip{transform:translate(3px,-3px) rotate(25deg);transform-origin:12px 12px;transition:transform .2s}
]==]

JailBreak.HUDMarkup.js = [==[
(function () {
  var $ = function (id) { return document.getElementById(id); };
  var hud = $("hud");
  var roundEndsAt = null;   // Date.now() based, so the timer runs without a push every second
  var last = null;

  function fmt(sec) {
    sec = Math.max(0, Math.floor(sec));
    var m = Math.floor(sec / 60), s = sec % 60;
    return (m < 10 ? "0" : "") + m + ":" + (s < 10 ? "0" : "") + s;
  }

  function el(tag, cls, text) {
    var e = document.createElement(tag);
    if (cls) e.className = cls;
    if (text != null) e.textContent = text;
    return e;
  }

  // items: list of [text, class] ; a separator is added between items
  function renderTopbar(items, alerting) {
    var bar = $("topbar");
    bar.innerHTML = "";
    items.forEach(function (it, i) {
      if (i > 0) bar.appendChild(el("span", "sep"));
      bar.appendChild(el("span", it[1] || "", it[0]));
    });
    bar.classList.toggle("alerting", !!alerting);
  }

  function topbarItems(s) {
    var time = s.round.active ? fmt((roundEndsAt - Date.now()) / 1000) : "--:--";
    var phase = s.round.active ? "Round en cours" : "Prochain round";
    // Mass escape: prisoners win with "need" escaped outside at the same time
    var out = "Dehors " + s.counts.escaped + (s.counts.need > 0 ? " / " + s.counts.need : "");
    if (s.role === "guard")
      return [[time], [phase, "accent"], [out]];
    if (s.role === "escaped")
      return [["En fuite", "alert"], ["Objectif : libérer les détenus", "accent"],
              [s.counts.prisoners + " à l'intérieur"], [out]];
    return [[time], [phase], [s.counts.prisoners + " détenus"], [out]];
  }

  // 10 segments of 10 %: a segment is lit as soon as part of it is left
  function segments(node, percent) {
    if (!node.children.length) for (var i = 0; i < 10; i++) node.appendChild(document.createElement("i"));
    var lit = Math.ceil(percent / 10);
    for (var j = 0; j < 10; j++) node.children[j].classList.toggle("on", j < lit);
  }

  // Helmet icon: only plays an animation when the state changes (pop when gained, break when lost)
  function helmet(node, on) {
    if (!node) return;
    on = !!on;
    var was = node.getAttribute("data-on") === "1";
    if (on === was) return;
    node.setAttribute("data-on", on ? "1" : "0");
    node.classList.remove("off", "brk", "new");
    void node.offsetWidth;
    node.classList.add(on ? "new" : "brk");
  }

  function replayHit(node) { node.classList.remove("hit"); void node.offsetWidth; node.classList.add("hit"); }

  // White piece of bar showing what was just lost, then shrinking
  function lostChunk(node, left, width) {
    if (width <= 0) return;
    node.style.transition = "none";
    node.style.left = left + "%"; node.style.width = width + "%";
    void node.offsetWidth;
    node.style.transition = "width .6s .25s";
    node.style.width = "0";
  }

  function esc(v) { return String(v == null ? "" : v).replace(/[&<>"']/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]; }); }
  var ROLE_NAME = { prisoner: "Prisonnier", guard: "Gardien", escaped: "Évadé" };
  var mateKey = "", mateHp = {};
  // Squad mates: the rows are built once per squad change, then only updated
  function renderMates(list) {
    var box = $("mates");
    var key = list.map(function (m) { return m.id; }).join(",");
    if (key !== mateKey) {
      mateKey = key; mateHp = {};
      box.innerHTML = list.map(function (m) {
        return '<div class="p" id="m' + m.id + '"><div class="top"><span class="dot" style="background:var(--squad-' + m.slot + ')"></span><span class="nm">' + esc(m.n) +
          '</span><span class="tag"></span><span class="hm off"><svg viewBox="0 0 24 24"><path fill="currentColor" d="M3 16.5C3 10.7 7 6 12 6s9 4.7 9 10.5V18H3z"/><path fill="#0e1216" opacity=".45" d="M12 7.6v5.2h1.2V7.7z"/><rect x="2" y="17" width="20" height="2.2" rx="1" fill="currentColor"/></svg></span><span class="right"></span></div><div class="bar"><i></i><s></s></div><div class="seg ar"></div></div>';
      }).join("");
    }
    list.forEach(function (m) {
      var row = $("m" + m.id);
      if (!row) return;
      row.className = "p " + m.role + (m.dead ? " dead" : m.hp <= 25 ? " low" : "");
      row.querySelector(".tag").textContent = m.dead ? "Mort" : ROLE_NAME[m.role] || "";
      row.querySelector(".right").textContent = m.dead ? "respawn" : m.dist + " m";
      var prev = mateHp[m.id];
      if (prev != null && m.hp < prev) { replayHit(row); lostChunk(row.querySelector(".bar s"), m.hp, prev - m.hp); }
      mateHp[m.id] = m.hp;
      row.querySelector(".bar i").style.width = m.hp + "%";
      segments(row.querySelector(".seg"), m.ar);
      helmet(row.querySelector(".hm"), m.helmet && !m.dead);
    });
  }

  function render(s) {
    hud.classList.toggle("hidden", !s.visible);
    hud.className = hud.className.replace(/\b(prisoner|guard|escaped)\b/g, "").trim();
    hud.classList.add(s.role);

    // Own row: squad color dot (role color without a squad), name, role tag, health and Kevlar
    var me = $("status");
    me.className = "p me " + s.role + (s.lowHealth ? " low" : "");
    $("me-dot").style.background = "var(--" + s.dot + ")";
    $("me-name").textContent = s.name;
    $("me-tag").textContent = s.title;
    var hp = Math.max(0, s.health);
    var pct = Math.min(100, hp / s.maxHealth * 100);
    if (last && hp < Math.max(0, last.health)) {
      replayHit(me);
      lostChunk($("hp-lost"), pct, Math.min(100, Math.max(0, last.health) / last.maxHealth * 100) - pct);
    }
    $("hp-value").textContent = hp;
    $("hp-fill").style.width = pct + "%";
    segments($("armor-seg"), Math.min(100, s.armor));
    helmet($("me-helm"), s.helmet);
    renderMates(s.mates || []);

    var w = s.weapon;
    $("weapon").classList.toggle("hidden", !w);
    if (w) {
      $("weapon-name").textContent = w.name;
      $("ammo").classList.toggle("hidden", w.clip < 0);
      $("ammo").classList.toggle("low", w.lowAmmo);
      $("clip").textContent = w.clip;
      $("reserve").textContent = w.reserve;
      $("reserve").parentNode.classList.toggle("hidden", w.reserve < 0);
    }

    renderTopbar(topbarItems(s), s.role === "escaped");
  }

  JB.on("hud", function (s) {
    if (s.round.active) roundEndsAt = Date.now() + s.round.remaining * 1000;
    render(s); // render first: it compares with the previous state (hit shake)
    last = s;
  });

  // Own microphone icon
  JB.on("mic", function (m) { $("me-mic").classList.toggle("on", !!m.on); });

  // Refresh only the timer once a second
  setInterval(function () { if (last && last.round.active) renderTopbar(topbarItems(last), last.role === "escaped"); }, 1000);
  // ---- Tools bar: taser, cuffs, lockpick, repair, bomb (event "tool" from cl_hud.lua) ----
  var tool = { kind: "none" };
  var taserReadyAt = 0, taserTotal = 4000;
  var cuff = { progress: 0, start: 0, duration: 1500, state: "idle", stateAt: 0 };
  var IDLE_SUB = "Maintiens clic gauche sur un prisonnier";
  function cuffReady() { return tool.kind === "cuffs" && tool.broken ? "Inutilisables" : "Prêt"; }
  function cuffSub() { // jailer class: instant cuffs left, or how long before they come back
    if (tool.kind === "cuffs" && tool.broken) return "Seuls les gardiens ont les clés";
    if (tool.kind !== "cuffs" || !tool.max) return IDLE_SUB;
    return tool.left > 0 ? "Menottage immédiat : encore " + tool.left + (tool.left > 1 ? " détenus" : " détenu") : "Menottage immédiat dans " + tool.wait + " s";
  }
  var pick = { progress: 0, start: 0, duration: 4000, state: "idle", stateAt: 0, pins: 0 };
  var PICK_SUB = "Maintiens clic gauche sur une porte rouge";
  var rep = { progress: 0, start: 0, duration: 4000, state: "idle", stateAt: 0 };
  var REPAIR_SUB = "Maintiens clic gauche sur un obstacle cassé";
  var bomb = { progress: 0, start: 0, duration: 4000, state: "idle", stateAt: 0 };
  var pocket = { progress: 0, start: 0, duration: 3000, state: "idle" };
  var BOMB_SUB = "Maintiens clic gauche sur un obstacle";

  function bolts() {
    var svg = $("bolts"), w = svg.clientWidth || 300, h = svg.clientHeight || 56, out = "";
    for (var n = 0; n < 3; n++) {
      var x = Math.random() * w * 0.9 + w * 0.05, y = h / 2, p = [];
      for (var i = 0; i < 6; i++) { p.push((x | 0) + "," + (y | 0)); x += (Math.random() - 0.5) * w * 0.11; y += (Math.random() - 0.5) * h * 0.45; }
      out += '<polyline points="' + p.join(" ") + '"/>';
    }
    svg.innerHTML = out;
    setTimeout(function () { svg.innerHTML = ""; }, 120);
  }

  function replay(node, cls, ms) {
    node.classList.remove(cls); void node.offsetWidth; node.classList.add(cls);
    if (ms) setTimeout(function () { node.classList.remove(cls); }, ms);
  }

  function setCuff(state, text, sub) {
    var node = $("tool-cuffs");
    cuff.state = state; cuff.stateAt = Date.now();
    node.classList.remove("done", "fast", "fail");
    if (state === "done") node.classList.add("done");
    if (state === "fast") { node.classList.add("done"); node.classList.add("fast"); }
    if (state === "fail") node.classList.add("fail");
    $("cuffs-state").textContent = text;
    $("cuffs-sub").textContent = sub;
  }

  function setPick(state, text, sub) {
    var node = $("tool-pick");
    pick.state = state; pick.stateAt = Date.now();
    node.classList.remove("done", "fail", "broken");
    if (state === "done") node.classList.add("done");
    if (state === "fail" || state === "broken") node.classList.add("fail");
    if (state === "broken") node.classList.add("broken");
    $("pick-state").textContent = text;
    $("pick-sub").textContent = sub;
  }

  function setRepair(state, text, sub, kit) {
    var node = $("tool-repair");
    rep.state = state; rep.stateAt = Date.now();
    node.classList.remove("run", "done", "fail", "kit");
    if (state === "run" || state === "done" || state === "fail") node.classList.add(state);
    if (kit) node.classList.add("kit");
    $("repair-state").textContent = text;
    $("repair-sub").textContent = sub;
  }

  function setBomb(state, text, sub, duo) {
    var node = $("tool-bomb");
    bomb.state = state; bomb.stateAt = Date.now();
    node.classList.remove("done", "fail", "duo");
    if (state === "done" || state === "fail") node.classList.add(state);
    if (duo) node.classList.add("duo");
    $("bomb-state").textContent = text;
    $("bomb-sub").textContent = sub;
  }

  function setPocket(state, text, sub) {
    var node = $("tool-pocket");
    pocket.state = state;
    node.classList.remove("done", "fail");
    if (state !== "run") node.classList.add(state);
    $("pocket-state").textContent = text;
    $("pocket-sub").textContent = sub;
  }

  function setPins(n) {
    if (n === pick.pins) return;
    var list = $("pins").children;
    for (var i = 0; i < list.length; i++) list[i].classList.toggle("set", i < n);
    if (n > pick.pins) replay($("tool-pick"), "tick", 220);
    pick.pins = n;
  }

  JB.on("tool", function (t) {
    $("tool-taser").classList.toggle("on", t.kind === "taser");
    $("tool-cuffs").classList.toggle("on", t.kind === "cuffs");
    $("tool-pick").classList.toggle("on", t.kind === "pick");
    $("tool-repair").classList.toggle("on", t.kind === "repair");
    $("tool-bomb").classList.toggle("on", t.kind === "bomb");
    $("tool-pocket").classList.toggle("on", t.kind === "pocket");

    if (t.kind === "taser") {
      taserTotal = t.recharge * 1000;
      taserReadyAt = Date.now() + t.remaining * 1000;
      // a shot that just happened (not a weapon switch in the middle of a recharge)
      if (tool.kind === "taser" && t.remaining > t.recharge - 0.3) {
        replay($("tool-taser"), "shock", 460);
        bolts(); setTimeout(bolts, 140); setTimeout(bolts, 280);
      }
    } else if (t.kind === "cuffs") {
      cuff.duration = t.duration * 1000;
      if (t.cuffing) {
        cuff.start = Date.now() - t.elapsed * 1000;
        setCuff("run", "Menottage…", t.target);
      } else if (t.resultAge < 1) {
        if (t.result === 1) { cuff.progress = 1; setCuff("done", "Menotté", ""); }
        else if (t.result === 2) { cuff.progress = 1; setCuff("fast", "Menotté", "Cible paralysée : immédiat"); }
        else if (t.result === 5) { cuff.progress = 1; setCuff("fast", "Menotté", t.left > 0 ? "Encore " + t.left + " d'affilée" : "Prochain immédiat dans " + t.wait + " s"); }
        else if (t.result === 3) setCuff("fail", "Annulé", "Tu as lâché trop tôt");
        else if (t.result === 4) setCuff("fail", "Annulé", "Cible trop loin");
      } else if (cuff.state === "run") {
        cuff.progress = 0; setCuff("idle", "Prêt", IDLE_SUB);
      }
      tool = t;
      if (cuff.state === "idle") setCuff("idle", cuffReady(), cuffSub());
    } else if (t.kind === "pick") {
      pick.duration = t.duration * 1000;
      if (t.picking) {
        pick.start = Date.now() - t.elapsed * 1000;
        setPick("run", "Crochetage…", "Garde le clic, vise la serrure");
      } else if (t.resultAge < 1) {
        if (t.result === 1) { pick.progress = 1; setPins(5); setPick("done", "Ouvert", t.left > 0 ? "Ton crochet tient encore pour " + t.left + " porte" + (t.left > 1 ? "s" : "") : "La porte est ouverte"); }
        else if (t.result === 2) { pick.progress = 1; setPins(5); setPick("broken", "Cassé", "La porte s'ouvre, mais le crochet a cassé"); }
        else if (t.result === 3) setPick("fail", "Annulé", "Tu as lâché ou détourné le regard");
        else if (t.result === 4) setPick("fail", "Impossible", "Le crochet n'ouvre que les portes rouges");
      } else if (pick.state === "run") {
        pick.progress = 0; setPins(0); setPick("idle", "Prêt", PICK_SUB);
      }
    } else if (t.kind === "repair") {
      rep.duration = t.duration * 1000;
      if (t.repairing) {
        rep.start = Date.now() - t.elapsed * 1000;
        setRepair("run", "Réparation…", t.kit ? t.target + " · avec un kit" : t.target, t.kit);
      } else if (t.resultAge < 1) {
        if (t.result === 1) { rep.progress = 1; setRepair("done", "Réparé", t.left > 0 ? "Ta clé tient encore pour " + t.left + " obstacle" + (t.left > 1 ? "s" : "") : ""); }
        else if (t.result === 6) { rep.progress = 1; setRepair("done", "Réparé", "Ta clé a cassé · distributeur pour une autre"); }
        else if (t.result === 2) { rep.progress = 1; setRepair("done", "Réparé", "Kit utilisé · " + t.kits + " restant" + (t.kits > 1 ? "s" : ""), true); }
        else if (t.result === 3) setRepair("fail", "Annulé", "Tu as lâché ou détourné le regard");
        else if (t.result === 4) setRepair("fail", "Bloqué", "Quelqu'un est dans le passage");
        else if (t.result === 5) { rep.progress = 0; setRepair("fail", "Trop tôt", "Réparable dans " + t.wait + " s · ou avec un kit"); }
        else if (rep.state === "run") { rep.progress = 0; setRepair("idle", "Prêt", REPAIR_SUB); } // repaired by someone else
      } else if (rep.state === "run") {
        rep.progress = 0; setRepair("idle", "Prêt", REPAIR_SUB);
      }
    } else if (t.kind === "pocket") { // shown only while searching and just after
      pocket.duration = t.duration * 1000;
      if (t.running) {
        pocket.start = Date.now() - t.elapsed * 1000;
        setPocket("run", "Fouille…", "Reste dans le dos de " + t.target);
      } else if (t.result === 1) { pocket.progress = 1; setPocket("done", "Carte volée", "Elle ouvre les portes rouges et jaunes"); }
      else if (t.result === 2) { pocket.progress = 1; setPocket("fail", "Raté", "Rien trouvé sur " + t.target); }
      else if (t.result === 3) setPocket("fail", "Annulé", "Tu as lâché trop tôt");
      else setPocket("fail", "Annulé", "Il s'est retourné ou éloigné");
    } else if (t.kind === "bomb") {
      bomb.duration = t.duration * 1000;
      if (t.mode !== "idle") {
        bomb.start = Date.now() - t.progress * bomb.duration; // the speed changes when a teammate joins or leaves
        if (t.mode === "help") setBomb("run", "Pose à deux", "Tu aides " + t.mate, true);
        else if (t.mode === "invite") setBomb("run", "Pose…", "Maintiens E pour aider " + t.mate);
        else if (t.mate) setBomb("run", "Pose à deux", "Avec l'aide de " + t.mate, true);
        else setBomb("run", "Pose…", "Un coéquipier peut aider avec E");
      } else if (t.resultAge < 1 && t.result === 1) { bomb.progress = 1; setBomb("done", "Posée", "Éloigne-toi !"); }
      else if (t.resultAge < 1 && t.result === 2) setBomb("fail", "Annulé", "Tu as lâché ou détourné le regard");
      else { bomb.progress = 0; setBomb("idle", "Prête", BOMB_SUB); }
    }
    tool = t;
    kick();
  });

  // Writes only when the value changes: an unchanged page is not repainted by the game
  var written = {};
  function put(id, prop, value) {
    var k = id + "." + prop;
    if (written[k] === value) return;
    written[k] = value;
    if (prop === "text") $(id).textContent = value; else $(id).style[prop] = value;
  }

  // The animation loop only runs while a bar is moving, then stops until the next "tool" event
  var running = false;
  function kick() { if (!running) { running = true; requestAnimationFrame(frame); } }

  function frame() {
    var now = Date.now(), busy = false;
    if (tool.kind === "taser") {
      var left = Math.max(0, taserReadyAt - now);
      put("taser-fill", "width", ((1 - left / taserTotal) * 100).toFixed(1) + "%");
      var ready = left <= 0;
      $("tool-taser").classList.toggle("ready", ready);
      put("taser-state", "text", ready ? "Prêt" : "Recharge " + (left / 1000).toFixed(1) + " s");
      busy = !ready;
    } else if (tool.kind === "cuffs") {
      if (cuff.state === "run") cuff.progress = Math.min(1, (now - cuff.start) / cuff.duration);
      else if (cuff.state === "fail") {
        cuff.progress = Math.max(0, cuff.progress - 0.04);
        if (now - cuff.stateAt > 1400) setCuff("idle", cuffReady(), cuffSub());
      } else if ((cuff.state === "done" || cuff.state === "fast") && now - cuff.stateAt > 1800) {
        cuff.progress = 0; setCuff("idle", cuffReady(), cuffSub());
      }
      put("cuffs-fill", "width", (cuff.progress * 100).toFixed(1) + "%");
      busy = cuff.state !== "idle";
    } else if (tool.kind === "pick") {
      if (pick.state === "run") {
        pick.progress = Math.min(1, (now - pick.start) / pick.duration);
        setPins(Math.floor(pick.progress * 5 + 1e-6));
        $("pick-state").textContent = "Goupilles " + pick.pins + "/5";
      } else if (pick.state === "fail") {
        pick.progress = Math.max(0, pick.progress - 0.04);
        setPins(Math.floor(pick.progress * 5 + 1e-6));
        if (now - pick.stateAt > 1400) setPick("idle", "Prêt", PICK_SUB);
      } else if ((pick.state === "done" || pick.state === "broken") && now - pick.stateAt > 1800) {
        pick.progress = 0; setPins(0); setPick("idle", "Prêt", PICK_SUB);
      }
      put("pick-fill", "width", (pick.progress * 100).toFixed(1) + "%");
      busy = pick.state !== "idle";
    } else if (tool.kind === "repair") {
      if (rep.state === "run") rep.progress = Math.min(1, (now - rep.start) / rep.duration);
      else if (rep.state === "fail") {
        rep.progress = Math.max(0, rep.progress - 0.04);
        if (now - rep.stateAt > 1400) setRepair("idle", "Prêt", REPAIR_SUB);
      } else if (rep.state === "done" && now - rep.stateAt > 1800) {
        rep.progress = 0; setRepair("idle", "Prêt", REPAIR_SUB);
      }
      put("repair-fill", "width", (rep.progress * 100).toFixed(1) + "%");
      busy = rep.state !== "idle";
    } else if (tool.kind === "pocket") {
      if (pocket.state === "run") pocket.progress = Math.min(1, (now - pocket.start) / pocket.duration);
      put("pocket-fill", "width", (pocket.progress * 100).toFixed(1) + "%");
      busy = pocket.state === "run";
    } else if (tool.kind === "bomb") {
      if (bomb.state === "run") bomb.progress = Math.min(1, (now - bomb.start) / bomb.duration);
      else if (bomb.state === "fail") {
        bomb.progress = Math.max(0, bomb.progress - 0.04);
        if (now - bomb.stateAt > 1400) setBomb("idle", "Prête", BOMB_SUB);
      } else if (bomb.state === "done" && now - bomb.stateAt > 1800) {
        bomb.progress = 0; setBomb("idle", "Prête", BOMB_SUB);
      }
      put("bomb-fill", "width", (bomb.progress * 100).toFixed(1) + "%");
      busy = bomb.state !== "idle";
    }
    if (busy) requestAnimationFrame(frame); else running = false;
  }
})();
]==]

