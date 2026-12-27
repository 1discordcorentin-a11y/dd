-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/shop/cl_shop_markup.lua
-- HTML / CSS / JS of the vending machine (validated mockup). Data comes from cl_shop_ui.lua via JB.emit("shop", data).
JailBreak.ShopMarkup = {}

JailBreak.ShopMarkup.body = [==[
<div id="shop">
  <div class="sh-head">
    <div><div class="sh-title" id="sh-title">Distributeur</div><div class="sh-sub" id="sh-sub"></div></div>
    <div class="wallet" id="wallet"></div>
  </div>
  <div class="sh-body"><div class="products" id="products"></div></div>
  <div class="sh-foot"><span><span class="key">E</span><span class="key">Échap</span>Fermer</span><span id="sh-hint"></span></div>
</div>
]==]

JailBreak.ShopMarkup.css = (JailBreak.UI.ArtCSS or "") .. [==[
#shop{position:absolute;top:50%;left:50%;transform:translate(-50%,-50%);width:88vh;background:rgba(22,28,34,.95);
  border:1px solid var(--line);border-radius:4px;overflow:hidden;font-family:var(--font-sans);--role:var(--prisoner)}
#shop.guard{--role:var(--guard)} #shop.escaped{--role:var(--escaped)}
.sh-head{display:flex;align-items:center;justify-content:space-between;padding:1.4vh 1.8vh;background:var(--bg-900);border-bottom:2px solid var(--role)}
.sh-title{font-family:var(--font-display);font-weight:700;font-size:2.6vh;letter-spacing:.04em;text-transform:uppercase}
.sh-sub{color:var(--ink-muted);font-size:1.25vh;margin-top:.2vh}
.wallet{display:flex;align-items:center;gap:1vh}
.wallet .art{width:2.6vh;height:2.6vh;color:var(--success);--cut:var(--bg-900)}
.wallet b{font-family:var(--font-display);font-weight:700;font-size:2.6vh;line-height:2.6vh;font-variant-numeric:tabular-nums}
.sh-body{min-height:40vh;padding:1.8vh}
.products{display:grid;grid-template-columns:repeat(2,1fr);gap:1vh}
.prod{display:flex;gap:1.4vh;align-items:stretch;background:var(--bg-700);border:1px solid var(--line);border-radius:4px;padding:1.3vh}
.prod.poor{opacity:.75}
.prod .pic{width:9vh;height:9vh;flex:none;display:flex;align-items:center;justify-content:center;background:var(--bg-800);border-radius:2px;color:var(--ink)}
.prod .pic .art{width:7vh;height:7vh;--cut:var(--bg-800)}
.prod .info{flex:1;display:flex;flex-direction:column;gap:.6vh;min-width:0}
.prod h3{margin:0;font-family:var(--font-display);font-weight:700;font-size:1.9vh;letter-spacing:.04em;text-transform:uppercase;line-height:2.1vh}
.prod .kind{font-size:1.1vh;color:var(--ink-muted);letter-spacing:.06em;text-transform:uppercase;font-family:var(--font-display);font-weight:600}
.effect{align-self:flex-start;font-family:var(--font-display);font-weight:600;font-size:1.35vh;padding:.15vh .7vh;background:var(--bg-800);border-radius:2px;color:var(--ink)}
.effect.hp{color:var(--success)} .effect.armor{color:var(--armor)} .effect.melee{color:var(--warning)}
.buy{display:flex;align-items:center;gap:1vh;margin-top:auto}
.price{font-family:var(--font-display);font-weight:700;font-size:2vh;font-variant-numeric:tabular-nums;min-width:8vh}
.prod.poor .price{color:var(--alert)} .price.free{color:var(--success)}
.btn{flex:1;height:3.4vh;border:0;border-radius:4px;font:700 1.4vh var(--font-display);letter-spacing:.08em;text-transform:uppercase;cursor:pointer}
.btn.go{background:var(--role);color:var(--on-role)}
.btn.go:hover{filter:brightness(1.1)}
.btn.no{background:transparent;border:1px solid var(--line);color:var(--ink-muted);cursor:default}
.sh-foot{display:flex;justify-content:space-between;padding:.9vh 1.8vh;border-top:1px solid var(--line);background:var(--bg-900);color:var(--ink-muted);font-size:1.2vh}
.key{display:inline-block;padding:0 .5vh;border:1px solid var(--line);border-radius:2px;color:var(--ink);font-family:var(--font-display);font-weight:700;margin-right:.4vh}
]==]

JailBreak.ShopMarkup.js = [==[
(function () {
  function el(tag, cls, html) { var e = document.createElement(tag); if (cls) e.className = cls; if (html != null) e.innerHTML = html; return e; }
  function money(n) { return "$ " + n.toLocaleString("fr-FR"); }

  JB.on("shop", function (d) {
    document.getElementById("shop").className = d.role;
    document.getElementById("sh-title").textContent = d.title;
    document.getElementById("sh-sub").textContent = d.location || "";
    document.getElementById("wallet").innerHTML = jbArt(JB_SMALL, "money") + "<b>" + money(d.money) + "</b>";

    var list = document.getElementById("products"); list.innerHTML = "";
    d.products.forEach(function (p) {
      var poor = d.money < p.price;
      var blocked = (d.blocked || {})[p.id]; // e.g. Kevlar already full: the server says why
      var c = el("div", "prod" + (poor ? " poor" : ""));
      c.appendChild(el("div", "pic", jbArt(JB_SQUARE, p.icon)));
      var info = el("div", "info");
      var h = el("h3"); h.textContent = p.name; info.appendChild(h);
      var k = el("div", "kind"); k.textContent = p.kind; info.appendChild(k);
      var fx = el("div", "effect " + (p.effectType || "")); fx.textContent = p.effect; info.appendChild(fx);
      var buy = el("div", "buy");
      buy.appendChild(el("div", "price" + (p.price > 0 ? "" : " free"), p.price > 0 ? money(p.price) : "Gratuit"));
      var label = blocked ? blocked : poor ? ("Il manque " + money(p.price - d.money)) : p.price > 0 ? "Acheter" : "Prendre";
      var b = el("button", "btn " + (poor || blocked ? "no" : "go")); b.textContent = label;
      if (!poor && !blocked) b.onclick = function () { if (window.jb) jb.buy(p.id); };
      buy.appendChild(b); info.appendChild(buy);
      c.appendChild(info); list.appendChild(c);
    });
    document.getElementById("sh-hint").textContent = d.hint || "";
  });
  // A click outside the window closes it (same as the craft table)
  document.addEventListener("mousedown", function (e) {
    if (window.jb && !(e.target.closest && e.target.closest("#shop"))) jb.close();
  });
})();
]==]

