-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/intro/cl_intro_markup.lua
-- Join intro overlay: cinema bars, server name, name of the shot, progress, "Espace : passer".
-- Fed by cl_intro.lua: JB.on("start", {preview, title, host, map}), JB.on("shot", {i, n, name, dur}).
-- No infinite CSS animation (cost of the web panel): only transitions started at each shot.
JailBreak.IntroMarkup = {}

JailBreak.IntroMarkup.css = [==[
#root{position:absolute;left:0;top:0;width:100%;height:100%}
.bar{position:absolute;left:0;right:0;height:112px;background:#000;transition:transform .7s ease}
#top{top:0;transform:translateY(-100%)}
#bot{bottom:0;transform:translateY(100%)}
.on #top,.on #bot{transform:none}
#brand{position:absolute;left:64px;top:38px;display:flex;align-items:baseline;gap:16px;opacity:0;transition:opacity .8s ease .3s}
.on #brand{opacity:1}
#brand b{font:700 34px/1 var(--font-display);letter-spacing:.14em;color:var(--ink)}
#brand b i{font-style:normal;color:var(--prisoner)}
#brand span{font:600 18px/1 var(--font-display);letter-spacing:.06em;color:var(--ink-muted);text-transform:uppercase;max-width:640px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#badge{position:absolute;right:64px;top:38px;font:700 15px/28px var(--font-display);letter-spacing:.1em;background:var(--warning);color:var(--on-role);border-radius:2px;padding:0 10px}
#shot{position:absolute;left:64px;bottom:150px;opacity:0;transform:translateX(-24px);transition:opacity .5s ease,transform .5s ease}
#shot.in{opacity:1;transform:none}
#shot .n{font:700 16px/1 var(--font-display);letter-spacing:.12em;color:var(--ink-muted)}
#shot .n b{color:var(--prisoner);font-weight:700}
#shot h1{margin:10px 0 0;font:700 60px/1 var(--font-display);text-transform:uppercase;letter-spacing:.02em;color:var(--ink);text-shadow:0 2px 18px rgba(0,0,0,.65);border-left:4px solid var(--prisoner);padding-left:18px}
#prog{position:absolute;left:64px;right:420px;bottom:52px;display:flex;gap:6px}
#prog div{flex:1;height:4px;background:rgba(232,237,242,.16);overflow:hidden}
#prog i{display:block;height:100%;width:0;background:var(--ink)}
#skip{position:absolute;right:64px;bottom:40px;display:flex;align-items:center;gap:12px;font:600 20px/1 var(--font-display);letter-spacing:.04em;color:var(--ink-muted);text-transform:uppercase}
.key{display:inline-block;min-width:96px;padding:0 12px;border:1px solid #4a5866;border-bottom-width:3px;border-radius:3px;font:700 16px/30px var(--font-display);letter-spacing:.1em;color:var(--ink);text-align:center}
]==]

JailBreak.IntroMarkup.body = [==[
<div id="root">
  <div class="bar" id="top"></div>
  <div class="bar" id="bot"></div>
  <div id="brand"><b>JAIL<i>BREAK</i></b><span id="host"></span></div>
  <div id="badge" class="hidden">APERÇU</div>
  <div id="shot"><div class="n"><b id="si">01</b> / <span id="sn">01</span></div><h1 id="sname"></h1></div>
  <div id="prog"></div>
  <div id="skip"><span class="key">ESPACE</span><span id="sk">Passer l'intro</span></div>
</div>
]==]

JailBreak.IntroMarkup.js = [==[
(function () {
  function $(id) { return document.getElementById(id); }
  function two(n) { return (n < 10 ? "0" : "") + n; }
  var count = 0;

  JB.on("start", function (d) {
    $("host").textContent = d.preview ? (d.map || "") : (d.host || "");
    $("badge").className = d.preview ? "" : "hidden";
    $("sk").textContent = d.preview ? "Arrêter l'aperçu" : "Passer l'intro";
    setTimeout(function () { $("root").className = "on"; }, 30);
  });

  JB.on("shot", function (d) {
    if (d.n !== count) {
      count = d.n;
      var h = "";
      for (var k = 0; k < d.n; k++) h += "<div><i></i></div>";
      $("prog").innerHTML = h;
    }
    var bars = $("prog").querySelectorAll("i");
    for (var j = 0; j < bars.length; j++) {
      bars[j].style.transition = "none";
      bars[j].style.width = j < d.i - 1 ? "100%" : "0";
    }
    var cur = bars[d.i - 1];
    if (cur) {
      void cur.offsetWidth; // apply width 0 before the transition starts
      cur.style.transition = "width " + d.dur + "s linear";
      cur.style.width = "100%";
    }
    var shot = $("shot");
    shot.className = "";
    $("si").textContent = two(d.i);
    $("sn").textContent = two(d.n);
    $("sname").textContent = d.name || "";
    setTimeout(function () { if (d.name) shot.className = "in"; }, 350);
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

