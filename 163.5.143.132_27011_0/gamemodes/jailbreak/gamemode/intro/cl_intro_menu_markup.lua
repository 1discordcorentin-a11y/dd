-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/intro/cl_intro_menu_markup.lua
-- Join main menu: logo, server, players per side, "Jouer". The intro shots loop behind it (cl_intro.lua).
-- Fed by cl_intro.lua: JB.on("start", {host, map, cams}), JB.on("players", {prisoner, guard, escaped, total, max}),
-- JB.on("shot", {i, n, name, dur}). Calls jb.play() when the button is clicked.
-- No infinite CSS animation (cost of the web panel): only transitions.
JailBreak.IntroMenuMarkup = {}

JailBreak.IntroMenuMarkup.css = [==[
#root{position:absolute;left:0;top:0;width:100%;height:100%}
#scrim{position:absolute;left:0;top:0;bottom:0;width:1100px;background:linear-gradient(90deg,rgba(14,18,22,.94) 0,rgba(14,18,22,.78) 560px,rgba(14,18,22,0) 1100px);transition:opacity .6s ease}
#root.nocam #scrim{width:100%;background:rgba(14,18,22,.88)}
#menu{position:absolute;left:112px;top:50%;transform:translate(-20px,-50%);opacity:0;transition:opacity .8s ease,transform .8s ease;width:620px}
#root.on #menu{opacity:1;transform:translate(0,-50%)}
#root.out #menu{opacity:0;transform:translate(-20px,-50%);transition:opacity .35s ease,transform .35s ease}
.lbl{font:700 15px/1 var(--font-display);letter-spacing:.14em;text-transform:uppercase;color:var(--ink-muted)}
#host{margin-top:8px;font:600 22px/1.2 var(--font-display);color:var(--ink);white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#logo{margin:34px 0 0;font:700 132px/.86 var(--font-display);letter-spacing:.02em;color:var(--ink)}
#logo i{font-style:normal;color:var(--prisoner);display:block}
#tag{margin-top:22px;font:500 20px/1.45 var(--font-sans);color:var(--ink-muted);max-width:480px}
#sides{display:flex;gap:10px;margin-top:40px}
.side{flex:1;background:rgba(22,28,34,.85);border:1px solid var(--line);border-top:3px solid var(--c);border-radius:3px;padding:12px 14px}
.side b{display:block;font:700 34px/1 var(--font-display);color:var(--ink)}
.side span{display:block;margin-top:6px;font:700 14px/1 var(--font-display);letter-spacing:.1em;text-transform:uppercase;color:var(--c)}
#count{margin-top:12px;font:600 16px var(--font-display);letter-spacing:.04em;color:var(--ink-muted)}
#play{margin-top:40px;width:100%;height:84px;border:0;border-radius:3px;background:var(--warning);color:var(--on-role);font:700 40px/84px var(--font-display);letter-spacing:.16em;text-transform:uppercase;cursor:pointer;transition:transform .12s ease,box-shadow .12s ease;box-shadow:0 0 0 0 rgba(245,197,66,0)}
#play:hover{transform:translateY(-2px);box-shadow:0 10px 30px rgba(245,197,66,.25)}
#play:active{transform:none}
#hint{margin-top:14px;font:500 16px var(--font-sans);color:var(--ink-muted)}
#shot{position:absolute;left:112px;bottom:56px;display:flex;align-items:center;gap:14px;opacity:0;transition:opacity .6s ease}
#shot.in{opacity:1}
#shot .n{font:700 15px/1 var(--font-display);letter-spacing:.12em;color:var(--ink-muted)}
#shot b{font:700 24px/1 var(--font-display);text-transform:uppercase;letter-spacing:.04em;color:var(--ink);border-left:3px solid var(--prisoner);padding-left:12px;text-shadow:0 2px 12px rgba(0,0,0,.6)}
#map{position:absolute;right:64px;bottom:56px;font:600 16px var(--font-display);letter-spacing:.08em;text-transform:uppercase;color:rgba(232,237,242,.55);text-shadow:0 2px 10px rgba(0,0,0,.6)}
]==]

JailBreak.IntroMenuMarkup.body = [==[
<div id="root">
  <div id="scrim"></div>
  <div id="menu">
    <div class="lbl">Serveur</div>
    <div id="host"></div>
    <h1 id="logo">JAIL<i>BREAK</i></h1>
    <div id="tag">Sors de la prison, ou empêche les autres d'en sortir.</div>
    <div id="sides">
      <div class="side" style="--c:var(--prisoner)"><b id="np">0</b><span>Prisonniers</span></div>
      <div class="side" style="--c:var(--guard)"><b id="ng">0</b><span>Gardiens</span></div>
      <div class="side" style="--c:var(--escaped)"><b id="ne">0</b><span>Évadés</span></div>
    </div>
    <div id="count"></div>
    <button id="play">Jouer</button>
    <div id="hint">Tu rejoins la manche en cours.</div>
  </div>
  <div id="shot"><span class="n" id="si"></span><b id="sname"></b></div>
  <div id="map"></div>
</div>
]==]

JailBreak.IntroMenuMarkup.js = [==[
(function () {
  function $(id) { return document.getElementById(id); }
  function two(n) { return (n < 10 ? "0" : "") + n; }
  var gone = false;

  JB.on("start", function (d) {
    $("host").textContent = d.host || "";
    $("map").textContent = d.map || "";
    $("root").className = d.cams ? "" : "nocam";
    setTimeout(function () { $("root").className = (d.cams ? "" : "nocam ") + "on"; }, 60);
  });

  JB.on("players", function (p) {
    $("np").textContent = p.prisoner; $("ng").textContent = p.guard; $("ne").textContent = p.escaped;
    $("count").textContent = p.total + " / " + p.max + " joueurs connectés";
  });

  JB.on("shot", function (d) {
    var s = $("shot");
    s.className = "";
    setTimeout(function () {
      $("si").textContent = two(d.i) + " / " + two(d.n);
      $("sname").textContent = d.name || "";
      if (d.name) s.className = "in";
    }, 600);
  });

  $("play").addEventListener("click", function () {
    if (gone) return; // the menu fades out: one click is enough
    gone = true;
    $("root").className += " out";
    jb.play();
  });

  // Same layout as a 1080p screen on every resolution
  function fit() {
    var z = window.innerHeight / 1080, r = $("root");
    document.body.style.zoom = z.toFixed(4);
    r.style.width = Math.round(window.innerWidth / z) + "px"; r.style.height = "1080px";
  }
  window.addEventListener("resize", fit); fit();
})();
]==]

