-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/inventory/cl_inventory_markup.lua
-- HTML / CSS / JS of the inventory (validated mockup). Data comes from cl_inventory_ui.lua via JB.emit("inventory", data).
JailBreak.InventoryMarkup = {}

JailBreak.InventoryMarkup.body = [==[
<div id="inv">
  <div class="inv-head">
    <div class="inv-title">Inventaire</div>
    <div class="money" id="money"></div>
  </div>
  <div class="slots" id="slots"></div>
  <div class="inv-foot"><span><span class="key">I</span><span class="key">Échap</span>Fermer</span><span><span class="key">Clic</span>Jeter 1 <span style="margin-left:1.6vh" class="key">Clic droit</span>Tout jeter</span></div>
</div>
]==]

JailBreak.InventoryMarkup.css = [==[
#inv{position:absolute;top:50%;left:50%;transform:translate(-50%,-50%);width:62vh;background:rgba(22,28,34,.95);
  border:1px solid var(--line);border-radius:4px;overflow:hidden;font-family:var(--font-sans);--role:var(--prisoner)}
#inv.guard{--role:var(--guard)} #inv.escaped{--role:var(--escaped)}
.inv-head{display:flex;align-items:center;justify-content:space-between;padding:1.4vh 1.8vh;background:var(--bg-900);border-bottom:2px solid var(--role)}
.inv-title{font-family:var(--font-display);font-weight:700;font-size:2.6vh;letter-spacing:.04em;text-transform:uppercase}
.money{display:flex;align-items:center;gap:1vh;text-align:right}
.money .ico{width:2.6vh;height:2.6vh;color:var(--success)}
.money b{display:block;font-family:var(--font-display);font-weight:700;font-size:2.6vh;line-height:2.6vh;font-variant-numeric:tabular-nums}
.money small{display:block;font-size:1.15vh;color:var(--warning);letter-spacing:.02em}
.slots{display:grid;grid-template-columns:repeat(4,1fr);gap:1vh;padding:1.8vh}
.slot{position:relative;background:var(--bg-700);border:1px solid var(--line);border-radius:2px;height:12vh;display:flex;flex-direction:column;
  align-items:center;justify-content:center;gap:.8vh}
.slot .ico{width:4.4vh;height:4.4vh;color:var(--ink)}
.slot .nm{font-family:var(--font-display);font-weight:600;font-size:1.25vh;letter-spacing:.08em;text-transform:uppercase;color:var(--ink-muted)}
.slot .qty{position:absolute;top:.6vh;right:.8vh;font-family:var(--font-display);font-weight:700;font-size:2vh;font-variant-numeric:tabular-nums}
.slot.full{cursor:pointer}
.slot.full:hover{border-color:var(--role);background:#28323b}
.slot.empty{background:transparent;border-style:dashed}
.slot.empty .ico,.slot.empty .qty{color:var(--line)}
.inv-foot{display:flex;justify-content:space-between;padding:.9vh 1.8vh;border-top:1px solid var(--line);background:var(--bg-900);color:var(--ink-muted);font-size:1.2vh}
.key{display:inline-block;padding:0 .5vh;border:1px solid var(--line);border-radius:2px;color:var(--ink);font-family:var(--font-display);font-weight:700;margin-right:.4vh}
]==]

JailBreak.InventoryMarkup.js = [==[
(function () {
  // Fixed slot order: every resource always has its reserved slot, even at 0.
  var SLOTS = [["wood","Bois"],["plastic","Plastique"],["metal","Métal"],["hinge","Charnière"],
               ["gunpowder","Poudre"],["glue","Colle"],["cloth","Tissu"],["wepkits","Kit d'arme"]];
  JB.on("inventory", function (d) {
    document.getElementById("inv").className = d.role;
    document.getElementById("money").innerHTML = jbIcon("money") +
      "<div><b>$ " + d.money.toLocaleString("fr-FR") + "</b></div>";
    var slots = document.getElementById("slots"); slots.innerHTML = "";
    SLOTS.forEach(function (s) {
      var n = d.items[s[0]] || 0;
      var e = document.createElement("div");
      e.className = "slot" + (n ? " full" : " empty");
      if (n) {
        e.onclick = function () { if (window.jb) jb.drop(s[0], false); };
        e.oncontextmenu = function (ev) { ev.preventDefault(); if (window.jb) jb.drop(s[0], true); };
      }
      e.innerHTML = '<span class="qty">' + n + '</span>' + jbIcon(s[0]) + '<span class="nm">' + s[1] + '</span>';
      slots.appendChild(e);
    });
  });

  // Empty state drawn immediately: the window has its final size before the first data
  JB.emit("inventory", { role: "prisoner", money: 0, items: {} });
  // A click outside the window closes it (same as the craft table)
  document.addEventListener("mousedown", function (e) {
    if (window.jb && !(e.target.closest && e.target.closest("#inv"))) jb.close();
  });
})();
]==]

