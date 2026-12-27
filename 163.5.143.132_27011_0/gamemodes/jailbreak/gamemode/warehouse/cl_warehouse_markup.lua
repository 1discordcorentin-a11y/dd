-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/warehouse/cl_warehouse_markup.lua
-- HTML of the warehouse crates, inside the HUD page (hud/cl_hud.lua). Validated mockup 2026-12-19
-- (mockups/crates.html): "E Prendre" hint, "Caisse" card with the way to the dock, "+300 $" toast.
-- The hint reuses the .ph style of the "E Ramasser" hint and the card the .tool frame of the tool bars.
JailBreak.CrateHUDMarkup = {
    body = [==[
<div id="crhint" class="ph"><span class="ph-k">E</span><span class="ph-t" id="crhint-t">Prendre</span><span class="ph-n" id="crhint-n">Caisse</span><span class="cr-v" id="crhint-v"></span></div>
<div class="tool" id="tool-crate">
  <div class="tool-row"><div class="tool-name"><svg class="ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linejoin="round"><path d="M3 7l9-4 9 4v10l-9 4-9-4z"/><path d="M3 7l9 4 9-4M12 11v10"/></svg><span id="crate-n">Caisse</span></div><div class="tool-state cr-val" id="crate-v"></div></div>
  <div class="cr-dock"><svg class="cr-arrow" id="crate-arrow" viewBox="0 0 24 24"><path d="M12 2l7 18-7-4-7 4z" fill="currentColor"/></svg><b id="crate-dock">QUAI</b><span id="crate-dist"></span></div>
  <div class="tool-sub"><span class="cr-k">E</span>sur le quai pour livrer &nbsp; <span class="cr-k">G</span>lâcher</div>
</div>
<div class="cr-toast" id="crtoast"><span id="crtoast-t">Caisse livrée</span><b id="crtoast-v"></b></div>
]==],
    css = [==[
.cr-v{font-weight:700;font-size:1.6vh;color:var(--success);margin-left:0.8vh}
#crhint.seal .ph-n{color:var(--warning)}
#tool-crate .ico{color:var(--escaped)}
#tool-crate.seal .ico,#tool-crate.seal .cr-val{color:var(--warning)}
.cr-val{font-weight:700;font-size:1.8vh;color:var(--success)}
.cr-dock{display:flex;align-items:center;margin-top:0.8vh;height:3.2vh;background:var(--bg-800);padding:0 1vh}
.cr-arrow{width:2.2vh;height:2.2vh;color:#fff;transition:transform .2s}
.cr-dock b{margin-left:0.9vh;font-weight:700;font-size:1.7vh;letter-spacing:.04em}
.cr-dock span{margin-left:auto;font-weight:600;font-size:1.7vh;color:var(--ink-muted);font-variant-numeric:tabular-nums}
#tool-crate.here .cr-dock{background:rgba(124,214,82,.16)}
#tool-crate.here .cr-dock b{color:var(--success)}
#tool-crate.here .cr-arrow{visibility:hidden;width:0}
#tool-crate.here .cr-dock b{margin-left:0}
.cr-k{font-weight:700;font-size:1.2vh;font-family:var(--font-display);color:#fff;border:1px solid var(--ink-muted);border-radius:2px;padding:0 0.45vh;margin-right:0.3vh}
.cr-toast{position:absolute;left:50%;bottom:13.5vh;transform:translate(-50%,1vh);display:flex;align-items:baseline;padding:0.8vh 1.6vh;
  background:var(--hud-scrim);border-left:0.4vh solid var(--success);border-radius:2px;opacity:0;transition:opacity .2s,transform .2s;white-space:nowrap}
.cr-toast.on{opacity:1;transform:translate(-50%,0)}
.cr-toast span{font-weight:600;font-size:1.6vh;color:var(--ink-muted);text-transform:uppercase;letter-spacing:.04em;margin-right:1vh}
.cr-toast b{font-weight:700;font-size:3vh;color:var(--success);font-variant-numeric:tabular-nums}
.cr-toast.seal{border-color:var(--warning)} .cr-toast.seal b{color:var(--warning)}
]==],
    js = [==[
(function () {
  function $(i) { return document.getElementById(i); }
  // d: { hint: {t, n, v, seal} or null, carry: bool, seal, v, here, dist, ang }
  JB.on("crate", function (d) {
    d = d || {};
    var h = d.hint;
    if (h) {
      $("crhint-t").textContent = h.t; $("crhint-n").textContent = h.n; $("crhint-v").textContent = h.v;
      $("crhint").className = "ph on" + (h.seal ? " seal" : "");
    } else {
      $("crhint").className = "ph";
    }
    var card = $("tool-crate");
    if (!d.carry) { card.className = "tool"; return; }
    card.className = "tool on" + (d.seal ? " seal" : "") + (d.here ? " here" : "");
    $("crate-n").textContent = d.seal ? "Caisse scellée" : "Caisse";
    $("crate-v").textContent = d.v + " $";
    $("crate-dock").textContent = d.here ? "TU ES SUR LE QUAI" : (d.dist == null ? "AUCUN QUAI" : "QUAI");
    $("crate-dist").textContent = (d.here || d.dist == null) ? "" : d.dist + " m";
    $("crate-arrow").style.transform = "rotate(" + (d.ang || 0) + "deg)";
  });
  var hide = null;
  JB.on("crate_done", function (d) {
    $("crtoast-v").textContent = "+" + d.v + " $";
    $("crtoast-t").textContent = d.seal ? "Caisse scellée livrée" : "Caisse livrée";
    $("crtoast").className = "cr-toast on" + (d.seal ? " seal" : "");
    if (hide) clearTimeout(hide);
    hide = setTimeout(function () { $("crtoast").className = "cr-toast" + (d.seal ? " seal" : ""); }, 2000);
  });
})();
]==],
}

