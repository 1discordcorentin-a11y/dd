-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/moderation/cl_report_markup.lua
-- HTML / CSS / JS of the report window. Data and actions: see the matching cl_ file.
JailBreak.ReportMarkup = {
body = [==[
<div id="veil"><div id="rep">
  <div class="rh"><div><small>Signaler</small><b id="r-n"></b></div><button id="r-x">×</button></div>
  <div class="rl">Que s'est-il passé ?</div>
  <div id="r-rs"></div>
  <textarea id="r-t" placeholder="Détails utiles pour le staff (facultatif)"></textarea>
  <div class="rf"><span>Le staff voit déjà qui t'a tué, avec quelle arme et quand.</span><button id="r-s" disabled>Envoyer</button></div>
</div></div>
]==],
css = [==[
#veil{position:absolute;top:0;left:0;right:0;bottom:0;background:rgba(9,11,14,.6);display:flex;align-items:center;justify-content:center;font-family:var(--font-display)}
#rep{width:52vh;background:var(--bg-800);border:1px solid var(--line);border-top:0.3vh solid var(--role);border-radius:2px;padding:1.6vh 1.8vh 1.8vh}
#rep.prisoner{--role:var(--prisoner)}#rep.guard{--role:var(--guard)}#rep.escaped{--role:var(--escaped)}
.rh{display:flex;justify-content:space-between;align-items:flex-start;margin-bottom:1.4vh}
.rh small{display:block;font-size:1.5vh;font-weight:600;color:var(--ink-muted)}.rh b{font-size:3vh;line-height:3.2vh;color:var(--role)}
.rl{font-weight:600;font-size:1.6vh;margin-bottom:0.8vh}
#rep button{font-family:var(--font-display);font-weight:600;font-size:1.8vh;color:var(--ink);background:var(--bg-700);border:1px solid var(--line);border-radius:2px;height:4.2vh;cursor:pointer;padding:0 1.4vh}
#rep button:hover{background:#2c3640}
#rep button.sel{border-color:var(--ink);background:#38444f}
#r-rs{display:grid;grid-template-columns:1fr 1fr 1fr;grid-gap:0.7vh}
#rep #r-x{background:transparent;border-color:transparent;font-size:2.6vh;padding:0 1vh;color:var(--ink-muted)}
#rep textarea{display:block;width:100%;height:9vh;margin-top:1vh;resize:none;font-family:var(--font-sans);font-weight:500;font-size:1.6vh;line-height:2.1vh;color:var(--ink);background:var(--bg-900);border:1px solid var(--line);border-radius:2px;padding:0.9vh 1.1vh;user-select:text}
#rep textarea:focus{border-color:var(--ink-muted)}
.rf{display:flex;align-items:center;justify-content:space-between;margin-top:1.3vh}
.rf span{font-family:var(--font-sans);font-size:1.35vh;font-weight:500;color:var(--ink-muted);margin-right:1.4vh}
#rep #r-s{background:var(--warning);border-color:var(--warning);color:var(--on-role);font-weight:700;flex:none}
#rep #r-s[disabled]{opacity:.35;cursor:default}
]==],
js = [==[
(function () {
  var $ = function (id) { return document.getElementById(id); }, reason = null;
  function close() { if (window.jb && jb.close) jb.close(); }
  JB.on("report", function (d) {
    $("rep").className = d.role; $("r-n").textContent = d.n; $("r-t").maxLength = d.max;
    $("r-rs").innerHTML = "";
    d.reasons.forEach(function (x) {
      var b = document.createElement("button"); b.textContent = x;
      b.onclick = function () {
        reason = x; $("r-s").disabled = false;
        [].forEach.call($("r-rs").children, function (c) { c.className = c === b ? "sel" : ""; });
      };
      $("r-rs").appendChild(b);
    });
  });
  $("r-s").onclick = function () { if (reason && window.jb && jb.send) jb.send(reason, $("r-t").value); };
  $("r-x").onclick = close;
  $("veil").addEventListener("mousedown", function (e) { if (e.target === $("veil")) close(); });
})();
]==],
}

