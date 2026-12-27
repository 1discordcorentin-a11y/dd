-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/craft/cl_craft_markup.lua
-- HTML / CSS / JS of the craft table (validated mockup). Data comes from cl_craft_ui.lua via JB.emit("craft", data).
JailBreak.CraftMarkup = {}

JailBreak.CraftMarkup.body = [==[
<div id="craft">
  <div class="cr-head">
    <div><div class="cr-title" id="cr-title">Établi</div><div class="cr-sub" id="cr-sub"></div></div>
    <div class="bench" id="bench"></div>
  </div>
  <div class="cr-body">
    <div class="cards" id="cards"><div class="loading"><div class="spin"></div>Chargement des recettes…</div></div>
    <div class="side"><h4>Tes matériaux</h4><div id="stock"></div></div>
  </div>
  <div class="cr-foot"><span><span class="key">E</span><span class="key">Échap</span>Fermer</span><span id="cr-hint"></span></div>
</div>
]==]

JailBreak.CraftMarkup.css = [==[
#craft{position:absolute;top:50%;left:50%;transform:translate(-50%,-50%);width:104vh;background:rgba(22,28,34,.95);
  border:1px solid var(--line);border-radius:4px;overflow:hidden;font-family:var(--font-sans);--role:var(--prisoner)}
#craft.guard{--role:var(--guard)} #craft.escaped{--role:var(--escaped)}
.cr-head{display:flex;align-items:center;justify-content:space-between;padding:1.4vh 1.8vh;background:var(--bg-900);border-bottom:2px solid var(--role)}
.cr-title{font-family:var(--font-display);font-weight:700;font-size:2.6vh;letter-spacing:.04em;text-transform:uppercase}
.cr-sub{color:var(--ink-muted);font-size:1.25vh;margin-top:.2vh}
.bench{font-family:var(--font-display);font-weight:700;font-size:1.3vh;letter-spacing:.08em;text-transform:uppercase;padding:.3vh .8vh;border:1px solid var(--line);border-radius:2px;color:var(--ink-muted)}
.bench:empty{display:none}
.bench.illegal{border-color:var(--alert);color:var(--alert)}
.cr-body{display:grid;grid-template-columns:1fr 26vh;min-height:52vh}
.cards{display:grid;grid-template-columns:repeat(3,1fr);gap:1vh;padding:1.8vh;align-content:start}
.card{background:var(--bg-700);border:1px solid var(--line);border-radius:4px;padding:1.3vh;display:flex;flex-direction:column;gap:.9vh}
.card.locked{opacity:.75}
.card-top{display:flex;align-items:center;gap:1vh}
.card-top .ico{width:3.6vh;height:3.6vh;flex:none;color:var(--ink);background:var(--bg-800);border-radius:2px;padding:.5vh}
.card h3{margin:0;font-family:var(--font-display);font-weight:700;font-size:1.8vh;letter-spacing:.04em;text-transform:uppercase;line-height:2vh}
.card .kind{font-size:1.1vh;color:var(--ink-muted);letter-spacing:.06em;text-transform:uppercase;font-family:var(--font-display);font-weight:600}
.req{display:flex;flex-wrap:wrap;gap:.5vh}
.req span{display:inline-flex;align-items:center;gap:.4vh;font-family:var(--font-display);font-weight:600;font-size:1.3vh;padding:.15vh .6vh;
  background:var(--bg-800);border-radius:2px;color:var(--ink);font-variant-numeric:tabular-nums}
.req span .ico{width:1.5vh;height:1.5vh}
.req span.ko{color:var(--alert)}
.btn{margin-top:auto;height:3.6vh;border:0;border-radius:4px;font:700 1.4vh var(--font-display);letter-spacing:.08em;text-transform:uppercase;cursor:pointer}
.btn.go{background:var(--role);color:var(--on-role)}
.btn.no{background:transparent;border:1px solid var(--line);color:var(--ink-muted);cursor:default}
.side{background:var(--bg-900);border-left:1px solid var(--line);padding:1.8vh}
.side h4{margin:0 0 1vh;font-family:var(--font-display);font-weight:700;font-size:1.4vh;letter-spacing:.08em;text-transform:uppercase;color:var(--ink-muted)}
.side .row{display:flex;align-items:center;gap:.9vh;padding:.55vh 0;border-bottom:1px solid rgba(46,56,66,.6);font-size:1.4vh}
.side .row .ico{width:2vh;height:2vh;color:var(--ink-muted)}
.side .row b{margin-left:auto;font-family:var(--font-display);font-size:1.7vh;font-variant-numeric:tabular-nums}
.side .row.zero{color:var(--ink-muted)} .side .row.zero b{color:var(--line)}
.cr-foot{display:flex;justify-content:space-between;padding:.9vh 1.8vh;border-top:1px solid var(--line);background:var(--bg-900);color:var(--ink-muted);font-size:1.2vh}
.key{display:inline-block;padding:0 .5vh;border:1px solid var(--line);border-radius:2px;color:var(--ink);font-family:var(--font-display);font-weight:700;margin-right:.4vh}
.loading{grid-column:1 / -1;align-self:center;justify-self:center;margin-top:18vh;display:flex;flex-direction:column;align-items:center;gap:1.4vh;
  font-family:var(--font-display);font-weight:600;font-size:1.4vh;letter-spacing:.08em;text-transform:uppercase;color:var(--ink-muted)}
.spin{width:4vh;height:4vh;border:.4vh solid var(--line);border-top-color:var(--role);border-radius:50%;animation:spin .8s linear infinite}
@keyframes spin{to{transform:rotate(360deg)}}
.btn.soon{background:transparent;border:1px dashed var(--line);color:var(--ink-muted);cursor:default}
]==]

JailBreak.CraftMarkup.js = [==[
(function () {
  var NAMES = {wood:"Bois",plastic:"Plastique",metal:"Métal",hinge:"Charnière",gunpowder:"Poudre",glue:"Colle",cloth:"Tissu",wepkits:"Kit d'arme"};
  var ORDER = ["wood","plastic","metal","hinge","gunpowder","glue","cloth","wepkits"];
  function el(tag, cls, html) { var e = document.createElement(tag); if (cls) e.className = cls; if (html != null) e.innerHTML = html; return e; }

  document.addEventListener("keydown", function (e) { if (e.keyCode === 27 && window.jb) jb.close(); });
  // A click outside the window closes it
  document.addEventListener("mousedown", function (e) {
    if (window.jb && !(e.target.closest && e.target.closest("#craft"))) jb.close();
  });

  JB.on("craft", function (d) {
    var root = document.getElementById("craft"); root.className = d.role;
    document.getElementById("cr-title").textContent = d.title;
    document.getElementById("cr-sub").textContent = d.location;
    var bench = document.getElementById("bench");
    bench.className = "bench " + d.bench; bench.textContent = d.bench === "illegal" ? "Établi illégal" : "Établi légal";

    var cards = document.getElementById("cards"); cards.innerHTML = "";
    d.recipes.forEach(function (r) {
      var missing = 0;
      var req = el("div", "req");
      Object.keys(r.requirements).forEach(function (k) {
        var need = r.requirements[k], have = d.items[k] || 0;
        if (have < need) missing += need - have;
        req.appendChild(el("span", have < need ? "ko" : "", jbIcon(k) + NAMES[k] + " " + have + "/" + need));
      });
      var c = el("div", "card" + (missing ? " locked" : ""));
      var top = el("div", "card-top", jbIcon(r.icon) + "<div><h3></h3><div class='kind'></div></div>");
      top.querySelector("h3").textContent = r.name; top.querySelector(".kind").textContent = r.kind;
      c.appendChild(top); c.appendChild(req);
      var b;
      if (r.available === false) b = el("button", "btn soon", "Bientôt disponible");
      else if (missing) b = el("button", "btn no", "Il manque " + missing + " matériau" + (missing > 1 ? "x" : ""));
      else { b = el("button", "btn go", "Fabriquer"); b.onclick = function () { if (window.jb) jb.craft(r.id); }; }
      c.appendChild(b); cards.appendChild(c);
    });

    var stock = document.getElementById("stock"); stock.innerHTML = "";
    ORDER.forEach(function (k) {
      var n = d.items[k] || 0;
      stock.appendChild(el("div", "row" + (n ? "" : " zero"), jbIcon(k) + NAMES[k] + "<b>" + n + "</b>"));
    });
    document.getElementById("cr-hint").textContent = d.hint || "";
  });
})();
]==]

