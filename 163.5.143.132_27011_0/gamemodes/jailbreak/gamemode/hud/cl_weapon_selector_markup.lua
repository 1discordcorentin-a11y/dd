-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/hud/cl_weapon_selector_markup.lua
-- HTML / CSS / JS of the weapon selector, added to the HUD page (cl_hud.lua). Data: JB.emit("wsel", data).
JailBreak.WeaponSelectorMarkup = {}

JailBreak.WeaponSelectorMarkup.body = [==[
<div id="wsel" class="wsel hide"></div>
]==]

JailBreak.WeaponSelectorMarkup.css = [==[
.wsel{position:absolute;top:7.5vh;left:50%;transform:translateX(-50%);display:flex;align-items:flex-start;
  font-family:var(--font-display);transition:opacity .25s;--role:var(--prisoner)}
.wsel.guard{--role:var(--guard)} .wsel.escaped{--role:var(--escaped)}
.wsel.hide{opacity:0}
.ws-slot{width:18vh;margin:0 0.3vh;display:flex;flex-direction:column}
.ws-slot.empty{width:4.2vh}
.ws-num{height:3vh;display:flex;align-items:center;justify-content:center;background:var(--hud-scrim);border-radius:2px;
  font-weight:700;font-size:1.8vh;color:var(--ink-muted);transition:background .12s,color .12s}
.ws-slot.open .ws-num{color:var(--on-role);background:var(--role)}
.ws-slot.empty .ws-num{opacity:.35}
.ws-card{display:flex;position:relative;height:5.8vh;margin-top:0.6vh;padding:0.7vh 1vh 0.7vh 1.2vh;background:var(--hud-scrim);
  border-radius:2px;border-left:0.3vh solid transparent;overflow:hidden;align-items:center;transition:background .12s,border-color .12s}
.ws-card.on{border-left-color:var(--role);background:rgba(30,36,44,.92)}
.ws-card:after{content:"";position:absolute;left:0;top:0;bottom:0;width:60%;background:linear-gradient(90deg,var(--role),transparent);
  opacity:0;transition:opacity .12s}
.ws-card.on:after{opacity:.14}
.ws-card .ico{flex:none;width:3.2vh;height:3.2vh;color:var(--ink-muted);margin-right:0.9vh;transition:color .12s}
.ws-card.on .ico{color:var(--role)}
.ws-t{display:flex;flex-direction:column;line-height:1.1;overflow:hidden}
.ws-n{font-weight:700;font-size:1.7vh;text-transform:uppercase;letter-spacing:.03em;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;color:var(--ink-muted)}
.ws-card.on .ws-n{color:#fff}
.ws-a{font-weight:600;font-size:1.4vh;color:var(--ink-muted);margin-top:0.3vh;font-variant-numeric:tabular-nums}
.ws-a.low{color:var(--warning)}
.ws-w{display:flex;margin-top:0.6vh}
.ws-w i{width:1.4vh;height:0.45vh;margin-right:0.35vh;border-radius:1px;background:var(--ink-muted)}
.ws-w i.off{opacity:.22}
.ws-w.low i{background:var(--warning)}
/* Guns: taller card, name and ammo on one line, the weapon with its attachments below */
.ws-card.gun{height:9.6vh;flex-direction:column;align-items:stretch;padding:0.75vh 1vh 0.55vh}
.ws-top{display:flex;justify-content:space-between;align-items:baseline;line-height:1.1}
.ws-top .ws-n{flex:1;min-width:0}
.ws-top .ws-a{margin:0 0 0 0.8vh;white-space:nowrap}
.ws-card .art{--cut:#171c21;display:block;flex:none;width:11.3vh;height:6.1vh;margin:0.4vh auto 0;color:var(--ink-muted);transition:color .12s}
.ws-card.on .art{--cut:#1e242c;color:var(--role)}
]==] .. (JailBreak.UI.ArtCSS or "")

JailBreak.WeaponSelectorMarkup.js = [==[
(function () {
  var box = document.getElementById("wsel");
  var lastKey = null; // weapons layout: rebuilt only when the weapons change, otherwise only the highlight moves
  function esc(v) {
    return String(v == null ? "" : v).replace(/[&<>"']/g, function (c) {
      return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c];
    });
  }
  // wear = [left, max] -> one pip per use
  function pips(w) {
    var h = '<span class="ws-w' + (w[0] <= 1 ? " low" : "") + '">';
    for (var k = 0; k < w[1]; k++) h += '<i' + (k < w[0] ? "" : ' class="off"') + "></i>";
    return h + "</span>";
  }
  // Gun drawings: JB_WIDE (dealer cards) + the attachments mounted on the weapon.
  // m = muzzle end, r = rail under the optic, u = underbarrel, small = handgun (smaller, leaves room for its stock)
  var GUNS = {
    pistol: { m: [86, 14], r: [24, 8], small: true }, revolver: { m: [87, 14], r: [56, 10], small: true },
    deagle: { m: [89, 11], r: [24, 7], small: true }, smg: { m: [92, 22], r: [50, 17], u: [72, 28] },
    rifle: { m: [93, 22], r: [42, 15], u: [65, 27] }, battle: { m: [93, 22], r: [46, 17], u: [66, 27] },
    sniper: { m: [93, 20], r: [43, 18], u: [57, 31] }, shotgun: { m: [93, 18], r: [40, 15], u: [68, 28] }, dbarrel: {}
  };
  // The dealer drawing of the sniper has its scope on: taken off here, put back when it is really mounted
  var SCOPE = '<path d="M35 14v4M46 14v4"/><rect class="p" x="38" y="5" width="6" height="4" rx="1"/><path class="p" d="M24 7h5l4 2h15l5-3h7v11h-7l-5-3H33l-4 2h-5z"/>';
  function plate(x, y, w, h, r) { return '<rect class="p" x="' + x + '" y="' + y + '" width="' + w + '" height="' + h + '" rx="' + (r || 1) + '"/>'; }
  function dot(x, y) { return '<circle class="d" cx="' + x + '" cy="' + y + '" r="1.6"/>'; }
  function part(d) { return '<path class="p" d="' + d + '"/>'; }
  // key = pic of the attachment in dealer/sh_dealer.lua -> [anchor it needs, drawing]
  var ATTS = {
    supp: ["m", function (x, y) { return plate(x - 3, y - 4.5, 25, 9, 2) + '<path d="M' + (x + 2) + " " + (y - 4.5) + 'v9"/>'; }],
    suppak: ["m", function (x, y) { return plate(x - 3, y - 3.5, 8, 7) + plate(x + 4, y - 5, 18, 10, 2); }],
    suppsg: ["m", function (x, y) { return part("M" + (x - 3) + " " + (y - 6) + "h19l6 4v9h-25z") + '<path d="M' + (x + 4) + " " + (y - 6) + "v13M" + (x + 11) + " " + (y - 6) + 'v13"/>'; }],
    reddot: ["r", function (x, y) { return plate(x - 7, y - 3, 14, 3) + plate(x - 5.5, y - 13, 11, 10, 2.5) + dot(x, y - 8); }],
    holo: ["r", function (x, y) { return plate(x - 10, y - 4, 20, 4) + part("M" + (x - 3) + " " + (y - 4) + "v-8l2.5-3h9v11z") + dot(x + 3, y - 9); }],
    acog: ["r", function (x, y) { return plate(x - 7, y - 3, 14, 3) + part("M" + (x - 14) + " " + (y - 11) + "h7l3 1h8l4-2h7v10h-7l-4-1h-8l-3 1h-7z"); }],
    minidot: ["r", function (x, y) { return part("M" + (x - 9) + " " + y + "v-3h8l2-8h8v11z") + dot(x + 4.5, y - 6); }],
    scope: ["r", function () { return SCOPE; }],
    grip: ["u", function (x, y) { return part("M" + (x - 4) + " " + y + "h8l-1 12a2 2 0 0 1-2 2h-2a2 2 0 0 1-2-2z"); }],
    stop: ["u", function (x, y) { return part("M" + (x - 6) + " " + y + "h12l-2 6h-4z"); }]
  };
  var STOCK = part("M16 27L-14 17V13h-9v30h7l6-9 24 8z"); // handguns only, drawn behind the grip
  function gunArt(gun) {
    var g = GUNS[gun.pic], html = JB_WIDE[gun.pic].replace(SCOPE, "");
    // An empty Lua table arrives as [] or {}
    (gun.atts && gun.atts.length ? gun.atts : []).forEach(function (k) {
      if (k === "stock") { if (g.small) html = STOCK + html; return; }
      var a = ATTS[k], at = a && g[a[0]];
      if (at) html += a[1](at[0], at[1]);
    });
    if (g.small) html = '<g transform="translate(25 3) scale(.78)" stroke-width="2.5">' + html + "</g>";
    return '<svg class="art" viewBox="0 -8 118 64">' + html + "</svg>";
  }
  function gunCard(w, s, i) {
    return '<div class="ws-card gun" data-s="' + s + '" data-i="' + i + '"><div class="ws-top"><span class="ws-n">' + esc(w.name) +
      '</span><span class="ws-a' + (w.low ? " low" : "") + '">' + esc(w.ammo) + "</span></div>" + gunArt(w.gun) + "</div>";
  }
  function build(d) {
    var html = "";
    for (var s = 1; s <= 6; s++) {
      var list = d.slots[s - 1] || [];
      html += '<div class="ws-slot' + (list.length ? "" : " empty") + '" data-s="' + s + '"><div class="ws-num">' + s + "</div>";
      list.forEach(function (w, i) {
        if (w.gun && GUNS[w.gun.pic] && JB_WIDE[w.gun.pic]) { html += gunCard(w, s, i + 1); return; }
        html += '<div class="ws-card" data-s="' + s + '" data-i="' + (i + 1) + '">' + jbIcon(w.icon) + '<div class="ws-t"><span class="ws-n">' +
          esc(w.name) + "</span>" + (w.wear ? pips(w.wear) :
          '<span class="ws-a' + (w.low ? " low" : "") + '">' + (w.ammo ? esc(w.ammo) : "&nbsp;") + "</span>") + "</div></div>";
      });
      html += "</div>";
    }
    box.innerHTML = html;
  }
  JB.on("wsel", function (d) {
    box.className = "wsel " + d.role + (d.open ? "" : " hide");
    if (!d.open) return; // keep the content while it fades out
    var key = JSON.stringify(d.slots);
    if (key !== lastKey) { build(d); lastKey = key; }
    var slots = box.querySelectorAll(".ws-slot"), cards = box.querySelectorAll(".ws-card");
    for (var i = 0; i < slots.length; i++) slots[i].classList.toggle("open", +slots[i].getAttribute("data-s") === d.slot);
    for (var j = 0; j < cards.length; j++)
      cards[j].classList.toggle("on", +cards[j].getAttribute("data-s") === d.slot && +cards[j].getAttribute("data-i") === d.idx);
  });
})();
]==]

