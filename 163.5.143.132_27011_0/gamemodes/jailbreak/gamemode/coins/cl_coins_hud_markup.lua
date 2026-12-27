-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/coins/cl_coins_hud_markup.lua
-- HTML / CSS / JS of the coins part of the HUD page (gifts, announcements, gains). Data: cl_coins.lua.
JailBreak.CoinsHUDMarkup = {
body = [==[
<div id="cx"><div id="cx-ann"></div><div id="cx-ev"></div><div id="cx-gain"></div></div>
]==],
css = [==[
/* Coins and gifts (gamemode/coins): top left corner */
#cx{position:absolute;left:2.6vh;top:2.4vh;width:42vh;font-family:var(--font-display);--vip:#FFC94A}
#cx-ann{overflow:hidden}
.cx-a{margin-bottom:.8vh;padding:1.1vh 1.6vh 1.2vh;background:#19140a;border:.2vh solid var(--vip);border-radius:.4vh;animation:cx-in .3s ease-out}
.cx-a small{display:block;font-weight:600;font-size:1.7vh;color:#d8c79c}
.cx-a b{display:block;font-weight:700;font-size:3vh;line-height:1.1;color:var(--vip)}
.cx-a span{display:block;margin-top:.3vh;font-weight:600;font-size:1.7vh}
.cx-a.out{opacity:0;transition:opacity .35s}
@keyframes cx-in{from{opacity:0;transform:translateX(-4vh)}}
.cx-e{display:flex;align-items:center;margin-bottom:.5vh;font-weight:600;font-size:1.7vh;text-shadow:0 1px 3px #000}
.cx-e i{flex:none;width:.9vh;height:.9vh;border-radius:50%;background:var(--vip);margin-right:.9vh}
.cx-e b{flex:none;white-space:nowrap;margin-right:.7vh}.cx-e span{overflow:hidden;text-overflow:ellipsis;white-space:nowrap;color:#d5dbe0}
.cx-e small{flex:none;margin-left:.7vh;font-size:1.5vh;color:var(--vip)}
.cx-e em{flex:none;white-space:nowrap;margin-left:auto;padding-left:1vh;font-style:normal;font-variant-numeric:tabular-nums}
#cx-gain{height:2.6vh;font-weight:700;font-size:2vh;color:var(--vip);text-shadow:0 1px 3px #000;opacity:0;transition:opacity .25s}
#cx-gain.on{opacity:1}#cx-gain small{font-size:1.6vh;font-weight:600;color:#d5dbe0;margin-left:.8vh}
]==],
js = [==[
(function () {
  var $ = function (id) { return document.getElementById(id); }, list = [], at = 0, tick = null, gainT = null, queue = [], busy = false;
  function esc(v) { return String(v == null ? "" : v).replace(/[&<>"']/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]; }); }
  function short(n) { n = String(n); return n.length > 22 ? n.substring(0, 21) + "…" : n; }
  function clock(s) { s = Math.max(0, Math.floor(s)); if (s >= 3600) return Math.floor(s / 3600) + " h " + ("0" + Math.floor(s % 3600 / 60)).slice(-2); return Math.floor(s / 60) + ":" + (s % 60 < 10 ? "0" : "") + s % 60; }
  function events() {
    $("cx-ev").innerHTML = list.map(function (e) {
      return '<div class="cx-e"><i></i><b>' + esc(e.name) + "</b><span>par " + esc(short(e.by)) + "</span>" + (e.more ? "<small>+" + e.more + "</small>" : "") + "<em>" + (e.paused ? (e.need ? "attend " + e.need + " joueurs" : "en pause") : clock(e.left - (Date.now() - at) / 1000)) + "</em></div>";
    }).join("");
  }
  JB.on("cxev", function (d) {
    list = d.list || []; at = Date.now(); events();
    clearInterval(tick); tick = list.length ? setInterval(events, 1000) : null; // nothing running: no timer
  });
  function next() {
    if (busy || !queue.length) return;
    var d = queue.shift(); busy = true;
    $("cx-ann").innerHTML = '<div class="cx-a"><small>' + esc(d.kicker) + "</small><b>" + esc(d.title) + "</b>" + (d.sub ? "<span>" + esc(d.sub) + "</span>" : "") + "</div>";
    setTimeout(function () { if ($("cx-ann").firstChild) $("cx-ann").firstChild.className += " out"; }, 4600);
    setTimeout(function () { $("cx-ann").innerHTML = ""; busy = false; next(); }, 5000); // one at a time, 5 s at most
  }
  JB.on("cxann", function (d) { if (queue.length < 4) queue.push(d); next(); });
  JB.on("cxgain", function (d) {
    var g = $("cx-gain"); g.innerHTML = (d.n > 0 ? "+" : "") + d.n + " coins<small>" + esc(d.why || "") + "</small>"; g.className = "on";
    clearTimeout(gainT); gainT = setTimeout(function () { g.className = ""; }, 4000);
  });
})();
]==],
}

