-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/hud/cl_killfeed_markup.lua
-- HTML / CSS / JS of the kill feed, added to the HUD page (cl_hud.lua). Data: JB.emit("kill", line) from cl_killfeed.lua.
-- Validated mockup: https://claude.ai/artifact/FwXXF8AbCyTUmUR5sibVQP
JailBreak.KillFeedMarkup = {
body = [==[
<div id="kf"></div>
]==],
css = [==[
/* Kill feed: right edge, above the weapon block. Sizes in em, 1em = 1.8vh in the HUD page */
#kf{position:absolute;right:2.2vh;bottom:15.5vh;width:39vh;font-size:1.8vh;display:flex;flex-direction:column;align-items:flex-end}
.kf{display:flex;align-items:center;max-width:100%;margin-top:.28em;padding:.16em .6em;min-height:1.75em;background:var(--hud-scrim);border-radius:2px;
  font-family:var(--font-display);font-weight:700;line-height:1.15;color:var(--ink);text-shadow:0 1px 2px rgba(0,0,0,.6);box-shadow:inset 0 0 0 .08em transparent}
.kf b{font-weight:700;max-width:8.2em;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.kf .ico{flex:none;width:1.3em;height:1.3em;margin:0 .5em;color:var(--ink)}
.kf .art{--cut:#20272e;flex:none;width:2.75em;height:1.6em;margin:0 .5em;color:var(--ink);stroke-width:3}
.kf .ico.hs{width:1.15em;height:1.15em;margin-left:-.15em;color:var(--warning)}
.kf.solo .ico{margin-left:0}
.kf.mine{background:rgba(14,18,22,.92);box-shadow:inset 0 0 0 .1em var(--ink)}
.kf.mine .art{--cut:#0e1216}
.kf.dead{background:rgba(38,14,18,.94);box-shadow:inset 0 0 0 .1em var(--alert)}
.kf.dead .art{--cut:#260e12}
.kf.say{font-weight:600}
.kf.say p{margin:0;text-align:right}
.kf.say b{display:inline;white-space:normal}
.kf.say .art,.kf.say .ico{margin-right:0}
.kf.in{animation:kf-in .18s ease-out}
.kf.out{opacity:0;transition:opacity .35s}
@keyframes kf-in{from{opacity:0;transform:translateX(2em)}}
]==],
js = [==[
(function () {
  var MAX = 5, LIFE = 7000;
  // Not in the shared set: headshot, fall, death without a killer
  var OWN = {
    head: '<circle cx="12" cy="12" r="6.5"/><path d="M12 1.500v6M12 16.500v6M1.500 12h6M16.500 12h6"/>',
    fall: '<circle cx="15.500" cy="5" r="2.500"/><path d="M4 7l7 1 3 5-5 3M11 8L7 13M14 13l5 1M2.500 21.500h19"/>',
    skull: '<path d="M7.500 17.500C5 16.300 3.500 13.800 3.500 11 3.500 6.300 7.300 3 12 3s8.500 3.300 8.500 8c0 2.800-1.500 5.300-4 6.500V21h-9z"/><circle cx="8.700" cy="11.500" r="1.700"/><circle cx="15.300" cy="11.500" r="1.700"/><path d="M10.500 21v-2.500M13.500 21v-2.500"/>'
  };
  function esc(v) { return String(v == null ? "" : v).replace(/[&<>"']/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]; }); }
  function name(n, team) { return '<b style="color:var(--' + esc(team) + ')">' + esc(n) + "</b>"; }
  function icon(key, cls) {
    if (OWN[key]) return '<svg class="ico ' + (cls || "") + '" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">' + OWN[key] + "</svg>";
    return jbIcon(JB_ICONS[key] ? key : "skull", "ico " + (cls || ""));
  }
  // d: k / kc = killer and his team (none = nobody), v / vc = victim, gun = JB_WIDE drawing or icon = JB_ICONS key,
  // head = headshot, me = "k" | "v" when it is about this player, say = kill message bought at the VIP machine
  window.jbKillLine = function (d) {
    var how = d.gun && JB_WIDE[d.gun] ? jbArt(JB_WIDE, d.gun) : icon(d.icon || "skull");
    if (d.head) how += icon("head", "hs");
    var cls = "kf" + (d.me === "k" ? " mine" : d.me === "v" ? " dead" : ""), html;
    if (d.say) {
      cls += " say";
      html = "<p>" + esc(d.say).replace(/\{([kv])\}/g, function (_, w) { return w === "k" ? name(d.k, d.kc) : name(d.v, d.vc); }) + "</p>" + how;
    } else if (!d.k) { cls += " solo"; html = how + name(d.v, d.vc); }
    else html = name(d.k, d.kc) + how + name(d.v, d.vc);
    return '<div class="' + cls + '">' + html + "</div>";
  };
  var box = document.getElementById("kf");
  if (!box) return;
  function drop(n) { if (n.parentNode) n.parentNode.removeChild(n); }
  JB.on("kill", function (d) {
    var t = document.createElement("div"); t.innerHTML = jbKillLine(d);
    var n = t.firstChild; n.className += " in"; box.appendChild(n);
    while (box.children.length > MAX) drop(box.firstChild);
    setTimeout(function () { n.className += " out"; }, LIFE);
    setTimeout(function () { drop(n); }, LIFE + 350);
  });
})();
]==],
}

