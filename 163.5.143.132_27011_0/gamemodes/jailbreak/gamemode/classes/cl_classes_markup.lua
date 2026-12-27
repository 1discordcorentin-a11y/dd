-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/classes/cl_classes_markup.lua
-- HTML / CSS / JS of the class menu (validated mockup 2026-12-22), over the 3D scene. Data: cl_classes.lua, event "classes".
-- Sources: /mnt/project-files/classes/src (classes.js, build.py).

-- Class icons, also used by the TAB (scoreboard/cl_scoreboard.lua)
JailBreak.ClassIconJS = [==[
window.jbClassIcon = function (id) {
  var P = {
    mineur: '<g transform="rotate(45 12 12)"><path d="M1.5 10.5C5.5 2 18.5 2 22.5 10.5 18 7 6 7 1.5 10.5z"/><path d="M12 8v14.5"/></g>',
    crocheteur: '<g transform="rotate(-42 12 12)"><rect x="1" y="6.8" width="8.5" height="4.6" rx="2.3"/><path d="M9.5 9.1H20c1.6 0 2.5-.9 2.5-2.6M4 16.2H19.5v-2.7"/></g>',
    artificier: '<circle cx="10" cy="14.5" r="7"/><path d="M12.8 8l2-2 3.7 3.7-2 2M16.7 7.8c.8-2.3 2-3.3 3.8-3.3M20.5 1.5v.2M22.8 6.3v.2"/>',
    medecin: '<rect x="3" y="7" width="18" height="13" rx="1.5"/><path d="M9 7V4.5h6V7M12 10.5v6M9 13.5h6"/>',
    bricoleur: '<path d="M4 20.5L13.5 11M11 5.5l3-3 8 8-3 3-2.5-2.5-2 .5-3.5-3.5.5-2z"/>',
    contrebandier: '<rect x="2" y="7" width="20" height="13" rx="1.5"/><path d="M9 7V4.5h6V7M2 12h20M7 10.5v3M17 10.5v3"/>',
    pickpocket: '<rect x="2" y="5.5" width="20" height="13" rx="2"/><path d="M2 10h20M6 14.5h5"/>',
    technicien: '<path d="M14.7 6.3a1 1 0 0 0 0 1.4l1.6 1.6a1 1 0 0 0 1.4 0l3.8-3.8a6 6 0 0 1-7.9 7.9l-6.9 6.9a2.1 2.1 0 0 1-3-3l6.9-6.9a6 6 0 0 1 7.9-7.9z"/>',
    geolier: '<circle cx="6.5" cy="14.5" r="4.5"/><circle cx="17.5" cy="14.5" r="4.5"/><path d="M8.5 10.2c0-4.5 7-4.5 7 0"/>',
    electricien: '<path d="M13.5 2L4.5 13.5h6.5L10 22l9.5-12H13z"/>',
    secouriste: '<circle cx="12" cy="12" r="9.5"/><path d="M12 7.5v9M7.5 12h9"/>',
    antiemeute: '<path d="M12 2l8.5 3v7c0 5-3.5 8.3-8.5 10-5-1.7-8.5-5-8.5-10V5z"/><path d="M7.5 9.5h9"/>',
    douanier: '<circle cx="10.5" cy="10.5" r="7.5"/><path d="M16 16l6 6M7.5 10.5h6"/>',
    intervention: '<circle cx="15" cy="4" r="2"/><path d="M6 10l4.5-2.5 4 2-2.5 5 3.5 2.5v5M12 14.5L9.5 18H4M14.5 9.5l2.5 2.5h3.5"/>',
    armurier: '<path d="M8 2h9l-1 8c0 4-1 8-3 12H5c2-4 3-8 3-12z"/><path d="M8 6h8.5M7.8 11h8"/>',
    docker: '<rect x="3" y="3.5" width="18" height="17" rx="1.5"/><path d="M3 9h18M3 15h18M8 9l8 6"/>',
    meneur: '<path d="M3 9.5v5h3.5L17 20V4L6.5 9.5zM7 14.5l1.5 6h3M20.5 9v6"/>'
  };
  return P[id] ? '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">' + P[id] + "</svg>" : "";
};
]==]

JailBreak.ClassMarkup = {}

JailBreak.ClassMarkup.css = [==[
/* The mugshot wall and the characters are drawn by Lua under this page (cl_classes.lua) */
#root{--side:var(--prisoner);position:absolute;left:0;top:0;overflow:hidden;font:500 18px/1.4 var(--font-sans)}
button{font:inherit;color:inherit;background:none;border:0;padding:0;cursor:pointer;text-align:left}
#wall{position:absolute;left:0;right:0;top:0;height:800px}
#floor{position:absolute;left:0;right:0;top:798px;bottom:0;background:var(--bg-900)}
#top{display:flex;gap:10px}
#reb{display:flex;align-items:center;gap:10px;height:48px;padding:0 20px;border-radius:3px;background:rgba(14,18,22,.72);border:1px solid var(--warning);color:var(--warning);font:700 21px/1 var(--font-display)}
#reb:hover{background:var(--bg-700)}#reb.ready{background:var(--warning);color:var(--on-role)}
#reb svg{width:22px;height:22px}
#close{width:48px;height:48px;border-radius:3px;background:rgba(14,18,22,.72);border:1px solid var(--line);font:700 24px/1 var(--font-display);text-align:center}
#close:hover{border-color:var(--ink-muted)}
#wall::after{content:"";position:absolute;left:0;right:0;top:0;bottom:0;background:linear-gradient(180deg,rgba(14,18,22,.72),rgba(14,18,22,0) 34%,rgba(14,18,22,0) 62%,#0E1216)}
header{position:absolute;left:96px;right:96px;top:44px;display:flex;justify-content:space-between;align-items:flex-start;z-index:5}
h1{margin:0;font:700 68px/1 var(--font-display);text-transform:uppercase;letter-spacing:.01em}
header p{margin:8px 0 0;font-size:22px;color:#C9D2DA}
#camp{display:flex;align-items:center;gap:10px;height:48px;padding:0 20px;border-radius:3px;background:rgba(14,18,22,.72);border:1px solid var(--line);font:600 21px/1 var(--font-display)}
#camp:hover{border-color:var(--ink-muted)}
#line{position:absolute;will-change:transform;top:150px;height:630px;display:flex}
.c{flex:none;position:relative;height:100%}
.c .n{position:absolute;left:0;right:0;bottom:6px;text-align:center;text-shadow:0 2px 10px #0E1216,0 0 4px #0E1216}
.c b{display:block;font:700 46px/1 var(--font-display);text-transform:uppercase;color:#B9C3CC}
.c.locked b,.c.locked span{color:var(--ink-muted)}.c.locked em{background:var(--bg-700);color:var(--ink)}
.c.on b{color:var(--side)}.c:hover:not(.on) b{color:var(--ink)}
.c span{display:block;margin-top:6px;font-size:18px;color:#B9C3CC}
.c em{position:absolute;left:50%;top:14px;transform:translateX(-50%);padding:7px 12px;border-radius:3px;background:var(--side);color:var(--on-role);font:700 19px/1 var(--font-display);white-space:nowrap}
#info{position:absolute;left:96px;right:96px;top:838px;height:214px;display:flex;background:var(--bg-800);border:1px solid var(--line);border-radius:4px}
#info section{padding:22px 28px}
#info h2{margin:0;font:700 28px/1.1 var(--font-display)}
#perk{flex:1.15;border-right:1px solid var(--line)}
.ba{display:flex;align-items:baseline;gap:16px;margin:14px 0 8px;font:700 60px/1 var(--font-display);white-space:nowrap}
.ba s{text-decoration:none;color:var(--ink-muted);font-size:40px}.ba svg{align-self:center}.ba strong{color:var(--success)}
.t{margin:0;color:#C9D2DA;font-size:19px}
#prog{flex:1.5}
#prog .bar{margin-top:20px}
.top{display:flex;justify-content:space-between;align-items:baseline;gap:16px}
#prog .top span,#perk .top span{font:600 23px/1 var(--font-display);color:var(--side);white-space:nowrap}
.steps{display:flex;gap:10px;margin-top:8px}
.steps div{flex:1}
.bar{height:12px;background:var(--bg-700);border-radius:2px;overflow:hidden}.bar i{display:block;height:100%;background:var(--side)}
.steps small{display:block;margin-top:12px;font:500 16px/1.25 var(--font-sans);color:var(--ink-muted)}
.steps strong{display:flex;align-items:center;gap:7px;margin-top:3px;font:700 23px/1.1 var(--font-display);color:#C9D2DA}
.steps .ok strong{color:var(--ink)}.steps .ok small{color:var(--success)}
.steps svg{flex:none;color:var(--side)}
#go{flex:0 0 380px;display:flex;flex-direction:column;justify-content:center;gap:12px;text-align:center;padding-left:0!important}
#ok{height:88px;border-radius:3px;background:var(--warning);color:var(--on-role);font:700 34px/1 var(--font-display);text-align:center;text-transform:uppercase;transition:transform .12s ease}
#ok:hover{transform:translateY(-2px)}
#ok[disabled]{background:var(--bg-700);color:var(--ink-muted);cursor:default;transform:none}
#go p{margin:0;font-size:18px;color:#C9D2DA}
.steps svg{width:22px;height:22px}
/* Rebirth window */
#rv{position:absolute;left:0;right:0;top:0;bottom:0;z-index:20;display:flex;align-items:center;justify-content:center;background:rgba(8,10,13,.78)}
#rw{position:relative;width:1300px;padding:34px 38px 32px;background:var(--bg-800);border:1px solid var(--line);border-radius:4px;box-shadow:0 20px 60px rgba(0,0,0,.6)}
#rw h2{margin:0;display:flex;align-items:center;gap:18px;font:700 46px/1 var(--font-display);text-transform:uppercase}
#rw .stars{display:flex;gap:6px}#rw .stars svg{width:36px;height:36px;color:var(--bg-700)}#rw .stars svg.on{color:var(--warning)}
#rw>p{margin:12px 0 0;max-width:1080px;font-size:20px;color:#C9D2DA}
#rx{position:absolute;right:24px;top:24px;width:48px;height:48px;border:1px solid var(--line);border-radius:3px;font:700 24px/1 var(--font-display);text-align:center}#rx:hover{border-color:var(--ink-muted)}
.gs{display:flex;gap:12px;margin-top:24px}
.gs>div{flex:1;padding:14px 16px;border:1px solid var(--line);border-radius:3px;background:var(--bg-900);color:var(--ink-muted)}
.gs>div.open{color:var(--ink)}.gs>div.now{border-color:var(--side)}
.gs h3{display:flex;align-items:center;gap:7px;margin:0 0 10px;font:700 22px/1 var(--font-display)}.gs h3 svg{width:20px;height:20px;color:var(--warning)}
.gs span{display:flex;align-items:center;gap:9px;margin-top:7px;font-size:19px}.gs span svg{width:21px;height:21px;flex:none}
.gs .open span svg{color:var(--side)}
.td{display:flex;gap:12px;margin-top:12px}
.td>div{flex:1;display:flex;flex-direction:column;padding:18px 20px 20px;border:1px solid var(--line);border-radius:3px;background:var(--bg-900)}
.td>div.ready{border-color:var(--warning)}
.td h3{display:flex;align-items:center;gap:10px;margin:0 0 6px;font:700 30px/1 var(--font-display)}.td h3 svg{width:26px;height:26px;color:var(--side)}
.td .q{margin-top:13px}.td .q p{display:flex;justify-content:space-between;gap:12px;margin:0 0 6px;font-size:18px;color:#C9D2DA}
.td .q b{font:700 20px/1.2 var(--font-display);color:var(--ink);white-space:nowrap}.td .q.ok b{color:var(--success)}.td .q.ok .bar i{background:var(--success)}
.td .bar{height:8px}
.td button,#rc button{margin-top:20px;height:58px;border-radius:3px;background:var(--warning);color:var(--on-role);font:700 25px/1 var(--font-display);text-align:center;text-transform:uppercase}
.td button[disabled]{background:var(--bg-700);color:var(--ink-muted);cursor:default}
#rc{margin-top:24px;padding:26px 28px;border:1px solid var(--warning);border-radius:3px;background:var(--bg-900)}
#rc h3{margin:0;font:700 32px/1.1 var(--font-display)}#rc ul{margin:14px 0 0;padding:0;list-style:none;font-size:20px;color:#C9D2DA}#rc li{margin-top:7px}#rc li b{color:var(--ink)}
#rc button{padding:0 30px;margin-right:12px}#rc button.no{background:var(--bg-700);color:var(--ink)}
#root.guard{--side:var(--guard)}
/* Sliding line: arrow tabs on the edges, then one small icon per class with a frame around those on screen */
.go{position:absolute;top:372px;width:84px;height:150px;z-index:4;background:var(--side);color:var(--on-role);text-align:center;transition:opacity .2s,transform .2s,width .12s;box-shadow:0 6px 26px rgba(0,0,0,.55)}
#next{right:0;border-radius:6px 0 0 6px}#prev{left:0;border-radius:0 6px 6px 0}
.go:hover{width:96px}
.go i{display:block;height:52px}.go svg{width:50px;height:50px}#prev i{transform:scaleX(-1)}
.go b{display:block;margin-top:10px;font:700 34px/1 var(--font-display)}
.go svg{animation:push 1.3s ease-in-out infinite}
@keyframes push{0%,100%{transform:translateX(-5px)}50%{transform:translateX(6px)}}
#next.none{opacity:0;pointer-events:none;transform:translateX(90px)}#prev.none{opacity:0;pointer-events:none;transform:translateX(-90px)}
#rail{position:absolute;left:96px;right:96px;top:788px;height:42px;display:flex;align-items:center;gap:20px;z-index:3}
#strip{position:relative;height:42px;background:var(--bg-800);border-radius:4px}
#tiles{position:relative;display:flex}
#tiles button{width:56px;height:42px;display:flex;align-items:center;justify-content:center;color:var(--ink-muted)}
#tiles button:hover{color:var(--ink)}#tiles button.on{color:var(--side)}
#tiles svg{width:24px;height:24px}
#view{position:absolute;top:0;bottom:0;background:var(--bg-700);border-bottom:3px solid var(--side);border-radius:4px;box-sizing:border-box}
#rail p{display:flex;align-items:center;gap:9px;margin:0;font-size:18px;color:#C9D2DA}
]==]

JailBreak.ClassMarkup.body = [==[
<div id="root">
  <div id="wall"></div><div id="floor"></div>
  <header>
    <div><h1>Choisis ta classe</h1><p>Chaque classe a son avantage. Le reste, tout le monde peut le faire.</p></div>
    <div id="top"><button id="reb" class="hidden"></button><button id="camp"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4"><path d="M15 5l-7 7 7 7"/></svg>Changer de camp</button><button id="close">✕</button></div>
  </header>
  <div id="line"></div>
  <button id="prev" class="go none"><i><svg viewBox="0 0 30 30" fill="none" stroke="currentColor" stroke-width="4.5"><path d="M5 4l11 11L5 26"/><path d="M16 4l11 11-11 11"/></svg></i><b></b></button>
  <button id="next" class="go none"><i><svg viewBox="0 0 30 30" fill="none" stroke="currentColor" stroke-width="4.5"><path d="M5 4l11 11L5 26"/><path d="M16 4l11 11-11 11"/></svg></i><b></b></button>
  <div id="rail"><div id="strip"><div id="view"></div><div id="tiles"></div></div>
    <p><svg width="17" height="24" viewBox="0 0 17 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="1.5" y="1.5" width="14" height="21" rx="7"/><path d="M8.5 6v4.5" stroke-width="2.6" stroke-linecap="round"/></svg>Molette pour faire défiler</p></div>
  <div id="info">
    <section id="perk"></section><section id="prog"></section>
    <section id="go"><button id="ok"></button><p id="when"></p></section>
  </div>
  <div id="rv" class="hidden"><div id="rw"></div></div>
</div>
]==]

JailBreak.ClassMarkup.js = [==[
(function () {
  var ICON = window.jbClassIcon, $ = function (i) { return document.getElementById(i); };
  var S = null, sel = 0, built = false;
  var ENTER = 320, SPEED = 8;          // px the line comes from when the menu opens; SPEED = SCROLL_SPEED in cl_stage.lua
  var goal = 0, at = 0, last = 0, wheel = 0; // px the line is slid to the left: wanted, now
  function esc(s) { return String(s == null ? "" : s).replace(/[&<>"']/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]; }); }
  function f(n) { return String(Math.floor(n)).replace(/\B(?=(\d{3})+$)/g, "\u202f"); }
  var STAR = '<svg viewBox="0 0 24 24" fill="currentColor"><path d="M12 1.8l3.1 6.6 7.2.9-5.3 5 1.4 7.1L12 17.9l-6.4 3.5L7 14.3l-5.3-5 7.2-.9z"/></svg>';
  function times(n) { return n + (n > 1 ? " rebirths" : " rebirth"); }
  function names(list) { return list.map(function (c) { return c.name; }).join(", ").replace(/, ([^,]*)$/, " et $1"); }
  function indexOf(id) { for (var i = 0; i < S.list.length; i++) if (S.list[i].id === id) return i; return -1; }

  function build() {
    built = true;
    $("root").classList.toggle("guard", S.side === "guard");
    $("line").innerHTML = S.list.map(function (c, i) {
      return '<button class="c" data-i="' + i + '" style="width:' + S.column + 'px"><div class="n"><b>' + esc(c.name) + "</b><span>" + esc(c.short) + "</span></div><em></em></button>";
    }).join("");
    Array.prototype.forEach.call(document.querySelectorAll(".c"), function (e, i) {
      e.addEventListener("mouseenter", function () { jb.hover(S.list[i].id); });
      e.addEventListener("mouseleave", function () { jb.hover(""); });
    });
    $("line").style.left = S.left + "px";
    $("tiles").innerHTML = S.list.map(function (c, i) { return '<button data-i="' + i + '" title="' + esc(c.name) + '">' + ICON(c.id) + "</button>"; }).join("");
    $("rail").classList.toggle("hidden", !S.slide);
    if (S.slide) { at = -ENTER; jb.scroll(at, true); }
  }

  /* The line of classes slides: wheel, arrows on both sides, small icons under the names */
  function slide(px) {
    goal = Math.max(0, Math.min(S.slide, px));
    jb.scroll(goal, false);
    marks();
    if (!last) { last = performance.now(); requestAnimationFrame(move); }
  }
  // One class further, stopping where a class starts at the left margin
  function step(way) { slide(way > 0 ? (Math.floor(goal / S.column + .01) + 1) * S.column : (Math.ceil(goal / S.column - .01) - 1) * S.column); }
  function visible(i) { return i * S.column >= goal - 8 && (i + 1) * S.column <= goal + S.width - S.left + 8; }
  function reveal(i) {
    if (visible(i)) return slide(goal);
    slide(i * S.column < goal ? i * S.column : (i + 1) * S.column + 2 * S.left - S.width);
  }
  function move(now) {
    var dt = Math.min(.05, (now - last) / 1000);
    last = now;
    at += (goal - at) * (1 - Math.exp(-SPEED * dt));
    if (Math.abs(goal - at) < .1) at = goal;
    place();
    if (at === goal) last = 0; else requestAnimationFrame(move);
  }
  function place() {
    $("line").style.transform = "translateX(" + (-at).toFixed(1) + "px)";
    var tile = 56, a = Math.max(0, (at - S.left) / S.column), b = Math.min(S.list.length, (at - S.left + S.width) / S.column);
    $("view").style.left = a * tile + "px"; $("view").style.width = Math.max(0, b - a) * tile + "px";
  }
  // How many classes wait on each side
  function marks() {
    var before = 0, after = 0;
    S.list.forEach(function (c, i) { if (!visible(i)) { if (i * S.column < goal) before++; else after++; } });
    [["prev", before], ["next", after]].forEach(function (m) {
      $(m[0]).classList.toggle("none", !m[1]);
      if (m[1]) $(m[0]).querySelector("b").textContent = "+" + m[1];
    });
  }

  function draw() {
    Array.prototype.forEach.call($("tiles").children, function (e, i) { e.classList.toggle("on", i === sel); });
    var c = S.list[sel], cur = indexOf(S.cur), next = S.next !== S.cur ? indexOf(S.next) : -1;
    Array.prototype.forEach.call(document.querySelectorAll(".c"), function (e, i) {
      e.classList.toggle("on", i === sel);
      e.classList.toggle("locked", !!S.list[i].locked);
      var t = i === cur ? "Ta classe" : i === next ? "À ta prochaine vie" : S.list[i].locked ? times(S.list[i].locked) + " requis" : "", m = e.querySelector("em");
      m.textContent = t; m.classList.toggle("hidden", !t);
    });
    $("perk").innerHTML = '<div class="top"><h2>' + esc(c.perk) + "</h2>" + (c.full ? "<span>Niv. " + c.fullAt + " : " + esc(c.full) + "</span>" : "") + '</div><div class="ba"><s>' + esc(c.a) + '</s><svg width="34" height="34" viewBox="0 0 24 24" fill="none" stroke="#A3AFBB" stroke-width="2.4"><path d="M3 12h17M14 6l6 6-6 6"/></svg><strong>' + esc(c.b) + '</strong></div><p class="t">' + esc(c.txt) + "</p>";

    // Bar of the current level, then three rewards: the last one he got and the next two
    var at = 0;
    while (at < c.rewards.length && c.rewards[at].n <= Math.max(c.level, c.best || 0)) at++;
    var shown = c.rewards.slice(Math.max(0, Math.min(at - 1, c.rewards.length - 3))).slice(0, 3);
    $("prog").innerHTML = '<div class="top"><h2>' + esc(c.name) + " niveau " + c.level + "</h2><span>" + f(c.count) + (c.to ? " / " + f(c.to) : "") + " " + esc(c.unit) + '</span></div><div class="bar"><i style="width:' + (c.to ? (c.count - c.from) / (c.to - c.from) * 100 : 100) + '%"></i></div><div class="steps">' + shown.map(function (r) {
      var ok = Math.max(c.level, c.best || 0) >= r.n; // a rebirth takes nothing back
      return '<div class="' + (ok ? "ok" : "") + '"><small>' + (ok ? "Niveau " + r.n + ", débloqué" : "Niveau " + r.n) + "</small><strong>" + (r.icon ? ICON(c.id) : "") + esc(r.t) + "</strong></div>";
    }).join("") + "</div>";

    var same = sel === cur && next < 0, wait = sel === next;
    var locked = c.locked && !same && !wait;
    $("ok").disabled = same || wait;
    $("ok").textContent = locked ? "Débloquer" : same ? "Ta classe actuelle" : wait ? "Choix enregistré" : sel === cur ? "Rester " + c.name : "Jouer " + c.name;
    $("when").textContent = locked ? times(c.locked) + " requis, tu en as " + S.reb.n + "." : wait ? "Tu deviens " + c.name + " à ta prochaine vie."
      : same ? "Elle est gardée à chaque connexion."
      : cur < 0 ? "Tu pourras changer avec F4."
      : sel === cur ? "Annule ton changement."
      : (S.wait ? "Prend effet à ta prochaine vie. " : "") + (c.players ? c.players + (c.players > 1 ? " joueurs déjà." : " joueur déjà.") : "Personne pour l'instant.");
  }

  // Rebirth window: the groups, what each class of the present group asks for, then the confirmation
  var open = false, ask = null;
  function rebirth() {
    var R = S.reb, any = R && R.todo.some(function (c) { return c.ready; });
    $("reb").classList.toggle("hidden", !R);
    if (!R) open = false;
    $("rv").classList.toggle("hidden", !open);
    if (!R) return;
    $("reb").classList.toggle("ready", any);
    $("reb").innerHTML = STAR + (any ? "Rebirth disponible" : "Rebirth " + R.n + " / " + R.max);
    if (!open) return;
    var stars = "", todo = R.todo.filter(function (c) { return c.id === ask && c.ready; })[0];
    for (var i = 0; i < R.max; i++) stars += STAR.replace("<svg", '<svg class="' + (i < R.n ? "on" : "") + '"');
    var h = "<h2>Rebirth " + (S.side === "guard" ? "gardien" : "prisonnier") + '<span class="stars">' + stars + '</span></h2><button id="rx" data-x="1">✕</button><p>' +
      (R.n >= R.max ? "Tu as débloqué toutes les classes de ce camp."
        : "Monte une seule de ces classes au niveau " + R.level + " et finis ses quêtes. Elle repart au niveau 1, le groupe suivant s'ouvre et tu gagnes une étoile dans le TAB. Tes titres, tes coins et tes badges restent.") + "</p>";
    h += '<div class="gs">' + R.groups.map(function (g, i) {
      return '<div class="' + (i <= R.n ? "open" : "") + (i === R.n ? " now" : "") + '"><h3>' + (i ? STAR + times(i) : "Au départ") + "</h3>" + g.map(function (c) { return "<span>" + ICON(c.id) + esc(c.name) + "</span>"; }).join("") + "</div>";
    }).join("") + "</div>";
    if (todo) {
      h += '<div id="rc"><h3>Faire ton rebirth avec ' + esc(todo.name) + ' ?</h3><ul><li><b>Tu perds :</b> le niveau ' + todo.level + " de " + esc(todo.name) + ", qui repart au niveau 1.</li><li><b>Tu gagnes :</b> une étoile, et " +
        esc(names(R.groups[R.n + 1])) + '.</li><li><b>Tu gardes :</b> tes autres classes, tes titres, tes coins et tes badges.</li></ul><button class="no" data-no="1">Annuler</button><button data-yes="' + esc(todo.id) + '">Confirmer le rebirth</button></div>';
    } else if (R.todo.length) {
      h += '<div class="td">' + R.todo.map(function (c) {
        function row(name, p, t) { return '<div class="q' + (p >= t ? " ok" : "") + '"><p>' + esc(name) + "<b>" + f(Math.min(p, t)) + " / " + f(t) + '</b></p><div class="bar"><i style="width:' + Math.min(100, p / t * 100) + '%"></i></div></div>'; }
        return '<div class="' + (c.ready ? "ready" : "") + '"><h3>' + ICON(c.id) + esc(c.name) + "</h3>" + row("Niveau de classe", c.level, R.level) +
          c.quests.map(function (q) { return row(q.name, q.p, q.t); }).join("") + '<button data-ask="' + esc(c.id) + '"' + (c.ready ? "" : " disabled") + ">" + (c.ready ? "Faire mon rebirth" : "Pas encore prêt") + "</button></div>";
      }).join("") + "</div>";
    }
    $("rw").innerHTML = h;
  }
  function show(on) { open = on; ask = null; if (S) rebirth(); }
  $("reb").addEventListener("click", function () { show(true); });
  $("rv").addEventListener("click", function (e) {
    var b = e.target.closest("button");
    if (e.target === $("rv") || b && b.hasAttribute("data-x")) return show(false);
    if (!b || b.disabled) return;
    if (b.hasAttribute("data-yes")) { jb.rebirth(b.getAttribute("data-yes")); ask = null; b.disabled = true; } // the answer of the server draws the window again
    else { ask = b.getAttribute("data-ask"); rebirth(); }
  });

  JB.on("classes", function (d) {
    var first = !S;
    S = d;
    S.width = $("root").offsetWidth;
    if (!built) build();
    if (first) { sel = Math.max(0, indexOf(d.next || d.cur)); jb.select(S.list[sel].id); reveal(sel); }
    draw();
    rebirth();
  });

  function choose(e) {
    var b = e.target.closest("[data-i]");
    if (!b || !S) return;
    sel = +b.getAttribute("data-i");
    jb.select(S.list[sel].id);
    reveal(sel);
    draw();
  }
  $("line").addEventListener("click", choose);
  $("tiles").addEventListener("click", choose);
  $("prev").addEventListener("click", function () { step(-1); });
  $("next").addEventListener("click", function () { step(1); });
  window.addEventListener("wheel", function (e) {
    e.preventDefault();
    if (!S || !S.slide || open) return;
    var d = Math.abs(e.deltaX) > Math.abs(e.deltaY) ? e.deltaX : e.deltaY;
    if (e.deltaMode === 1) d *= 40;
    if (d * wheel < 0) wheel = 0;
    wheel += d;
    if (Math.abs(wheel) >= 40) { step(wheel); wheel = 0; } // a notch = a class, small steps of a touchpad add up
  }, { passive: false });
  $("ok").addEventListener("click", function () { if (!S || $("ok").disabled) return; if (S.list[sel].locked && S.list[sel].id !== S.cur && S.list[sel].id !== S.next) show(true); else jb.pick(S.list[sel].id); });
  $("camp").addEventListener("click", function () { jb.back(); });
  $("close").addEventListener("click", function () { jb.close(); });

  // Layout of a 1080p screen on every resolution. cl_classes.lua places the 3D characters with the same numbers.
  function fit() {
    var r = $("root"), W = window.innerWidth, z = Math.min(W / 1600, window.innerHeight / 1080);
    document.body.style.zoom = z.toFixed(4);
    r.style.width = Math.round(W / z) + "px"; r.style.height = Math.round(window.innerHeight / z) + "px"; // taller than 1080 on a square screen
  }
  window.addEventListener("resize", fit); fit();
})();
]==]

