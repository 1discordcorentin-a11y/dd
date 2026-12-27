-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/coins/cl_coins_vip_markup.lua
-- HTML / CSS / JS of the VIP machine window. Data and actions: cl_coins_menu.lua.
JailBreak.VipMarkup = {
body = [==[
<div id="vm" class="hidden">
  <div class="vm-sign"><b>Cantine VIP</b><span>Offre un moment à toute la prison</span><button class="vm-x" id="vm-x" type="button">Fermer</button></div>
  <div class="vm-main">
    <div class="vm-left">
      <div class="vm-tabs" id="vm-tabs"></div>
      <div class="vm-glass"><div id="vm-shelves"></div><div class="vm-shine"></div></div>
      <div class="vm-tray"><span id="vm-push">Poussez</span><div id="vm-drop"></div></div>
    </div>
    <div class="vm-right">
      <div class="led">
        <div class="led-row"><span>Solde</span><b id="vm-bal">0</b></div>
        <div class="led-body" id="vm-led"></div>
      </div>
      <div class="vm-act" id="vm-act"></div>
      <div class="vm-slot"><i id="vm-coin"></i></div>
      <div class="vm-now" id="vm-now"></div>
    </div>
  </div>
</div>
]==],
css = [==[
#vm{--vip:#FFC94A;--vip-d:#8a6420;position:absolute;top:50%;left:50%;width:118vh;margin-left:-59vh;height:82vh;margin-top:-41vh;display:flex;flex-direction:column;
  background:linear-gradient(100deg,#3b2d10,#5a4417 18%,#33270e 50%,#5a4417 84%,#33270e);border:.25vh solid #7a5a1e;border-radius:1vh;padding:1.2vh;
  box-shadow:0 0 9vh rgba(255,190,60,.28);animation:vm-in .22s ease-out}
@keyframes vm-in{from{opacity:0;transform:translateY(2vh)}}
.vm-sign{flex:none;height:8.4vh;display:flex;align-items:center;padding:0 2vh;background:#120e06;border:.2vh solid var(--vip-d);border-radius:.6vh}
.vm-sign b{font:700 4.6vh/1 var(--font-display);text-transform:uppercase;letter-spacing:.05em;color:var(--vip);text-shadow:0 0 1.6vh rgba(255,190,60,.75)}
.vm-sign span{margin-left:2vh;color:#cdbb92;font-size:1.7vh}
.vm-x{margin-left:auto;height:3.8vh;padding:0 1.6vh;background:transparent;border:1px solid #5d4a22;border-radius:.4vh;color:#cdbb92;font:600 1.7vh var(--font-display);cursor:pointer}
.vm-x:hover{border-color:var(--vip);color:var(--vip)}
.vm-main{flex:1;min-height:0;display:flex;margin-top:1.2vh}
.vm-left{flex:1;min-width:0;display:flex;flex-direction:column}
.vm-tabs{flex:none;display:flex}
.vm-tabs button{height:4.4vh;padding:0 2.4vh;margin-right:.6vh;border:0;border-radius:.6vh .6vh 0 0;background:#231a0a;color:#b3a27a;font:700 2vh var(--font-display);cursor:pointer}
.vm-tabs button:hover{color:var(--ink)}
.vm-tabs button.on{background:#10151a;color:var(--vip)}
.vm-glass{position:relative;flex:1;min-height:0;background:linear-gradient(#10151a,#0b0f13);border-radius:0 .6vh 0 0;overflow:hidden;box-shadow:inset 0 0 5vh rgba(255,205,110,.13)}
#vm-shelves{position:absolute;top:0;left:0;right:0;bottom:0;display:flex;flex-direction:column}
.vm-shine{position:absolute;top:-20%;left:58%;width:16%;height:150%;transform:rotate(14deg);background:rgba(255,255,255,.028);pointer-events:none}
.shelf{flex:1;min-height:0;display:flex;flex-direction:column;padding:.7vh 1.4vh 0}
#vm-shelves h4{flex:none;margin:.9vh 1.4vh 0;font:600 1.6vh/1.2 var(--font-display);color:var(--ink-muted)}
.shelf .row{flex:1;min-height:0;display:flex}
.cell{position:relative;flex:1 1 0;min-width:0;margin-right:1vh;padding:0;border:0;background:transparent;color:var(--ink);cursor:pointer;display:flex;flex-direction:column;font-family:var(--font-display)}
.cell:last-child{margin-right:0}
.cell .stage{position:relative;flex:1;min-height:0;display:flex;align-items:flex-end;justify-content:center;padding-bottom:.5vh}
.cell .stage svg{height:88%;max-height:30vh;max-width:92%;display:block;transition:transform .15s}
.cell:hover .stage svg,.cell.sel .stage svg{transform:translateY(-.6vh)}
.cell.sel .stage{background:radial-gradient(ellipse at 50% 100%,rgba(255,201,74,.34),transparent 68%)}
.cell .rail{flex:none;height:3.4vh;display:flex;align-items:center;justify-content:space-between;padding:0 .8vh;background:#2a323a;border-top:.2vh solid #48545f;font-weight:700;font-size:1.7vh;font-variant-numeric:tabular-nums}
.cell .rail em{font-style:normal;color:var(--ink-muted)}
.cell.sel .rail{background:var(--vip);color:#241a05;border-color:#ffe3a0}.cell.sel .rail em{color:#6b4e10}
.cell.poor .rail b{color:var(--alert)}.cell.sel.poor .rail b{color:#8d1218}
.cell.mine .rail b{color:var(--success)}.cell.sel.mine .rail b{color:#1f5a0c}
.cell .nm{flex:none;text-align:center;font-weight:600;font-size:1.65vh;line-height:1.1;padding:.3vh 0 .5vh;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.vm-kills .shelf{padding-top:.4vh}
.vm-tray span.off{opacity:0}
.vm-kills .cell{margin-right:.7vh}
.vm-tray{position:relative;flex:none;height:8vh;margin-top:1vh;background:#0a0907;border:.2vh solid #5d4a22;border-radius:.6vh;overflow:hidden;display:flex;align-items:center;justify-content:center}
.vm-tray span{font:700 2vh var(--font-display);color:#5d4f30;text-transform:uppercase;letter-spacing:.2em}
#vm-drop{position:absolute;left:0;right:0;top:0;bottom:0;display:flex;align-items:flex-end;justify-content:center;pointer-events:none}
#vm-drop svg{height:7.2vh;animation:drop .55s cubic-bezier(.4,0,.7,1) both}
@keyframes drop{0%{transform:translateY(-9vh) rotate(-14deg)}70%{transform:translateY(0) rotate(5deg)}84%{transform:translateY(-1vh)}100%{transform:none}}
.vm-right{flex:none;width:37vh;margin-left:1.4vh;display:flex;flex-direction:column}
.led{flex:1;min-height:0;display:flex;flex-direction:column;background:#0b0d0a;border:.2vh solid #5d4a22;border-radius:.6vh;padding:1.4vh 1.6vh;box-shadow:inset 0 0 3vh rgba(255,190,60,.07)}
.led-row{flex:none;display:flex;align-items:baseline;justify-content:space-between;padding-bottom:.8vh;border-bottom:1px solid #2d2819;font:600 1.8vh var(--font-display);color:#b3a27a}
.led-row b{font-size:3.6vh;line-height:1;color:var(--vip);font-variant-numeric:tabular-nums}
.led-body{flex:1;min-height:0;overflow-y:auto;padding-top:1.3vh}
.led-body h3{margin:0;font:700 3vh/1.05 var(--font-display)}
.led-body p{margin:.8vh 0 0;font-size:1.65vh;line-height:1.42;color:#cfd6dc}
.led-body .meta{color:var(--vip);font:600 1.8vh/1.3 var(--font-display)}
.led-body .say{margin-top:1vh;padding:1vh 1.2vh;background:#1a1f24;border-radius:.4vh;font:600 1.9vh/1.25 var(--font-display)}
.say .k{color:var(--guard)}.say .v{color:var(--prisoner)}
.songs{margin-top:1vh}
.songs button{display:block;width:100%;height:3.6vh;margin-bottom:.4vh;padding:0 1.1vh;text-align:left;background:#191d1f;border:1px solid transparent;border-radius:.3vh;color:var(--ink);font:600 1.75vh var(--font-display);cursor:pointer}
.songs button:hover{background:#242a2d}.songs button.on{border-color:var(--vip);color:var(--vip)}
.sum{margin-top:1.4vh;border-top:1px solid #2d2819}
.sum div{display:flex;justify-content:space-between;padding:.7vh 0;border-bottom:1px solid #1d1b14;font:600 1.9vh var(--font-display);color:#b3a27a}
.sum b{color:var(--ink);font-variant-numeric:tabular-nums}.sum .left b{color:var(--vip)}
.err{color:var(--alert)!important}.good{color:var(--success)!important}
.vm-act{flex:none;margin-top:1vh}
.vm-act button{display:block;width:100%;height:5.6vh;border-radius:.5vh;border:0;background:var(--vip);color:#241a05;font:700 2.2vh var(--font-display);cursor:pointer}
.vm-act button:hover{background:#ffd97e}
.vm-act button.sec{height:4vh;margin-top:.7vh;background:transparent;border:1px solid #5d4a22;color:#cdbb92;font-size:1.8vh}
.vm-act button.sec:hover{border-color:var(--vip);color:var(--vip)}
.vm-act button:disabled{background:#28251d;color:#9b8d6b;cursor:default}
.need{height:.7vh;margin-top:.8vh;background:#28251d;border-radius:.3vh;overflow:hidden}.need i{display:block;height:100%;background:var(--vip)}
.vm-slot{flex:none;position:relative;height:2.4vh;margin-top:1vh}
.vm-slot:after{content:"";position:absolute;left:50%;top:.8vh;width:9vh;margin-left:-4.5vh;height:.7vh;border-radius:.35vh;background:#050403;box-shadow:0 0 0 .3vh #7a5a1e}
#vm-coin{position:absolute;left:50%;top:-5vh;width:4vh;height:4vh;margin-left:-2vh;border-radius:50%;background:var(--vip);border:.5vh solid #d99a1e;opacity:0}
#vm-coin.go{animation:coin .5s ease-in 2}
@keyframes coin{0%{opacity:0;transform:translateY(-3vh)}25%{opacity:1}80%{opacity:1;transform:translateY(5vh) scaleY(.35)}100%{opacity:0;transform:translateY(5.8vh) scaleY(0)}}
.vm-now{flex:none;min-height:6.6vh;margin-top:.8vh;padding:.9vh 1.2vh;background:#120e06;border-radius:.5vh;font:600 1.65vh/1.4 var(--font-display);color:#b3a27a}
.vm-now b{color:var(--ink)}.vm-now div{white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
@media (max-aspect-ratio:3/2){#vm{transform-origin:50% 50%;zoom:.88}}
]==],
js = [==[
(function () {
  var $ = function (id) { return document.getElementById(id); };
  var D = null, tab = "all", sel = null, opt = null, step = "look", msg = null, shown = 0, sig = "", timer = null;

  function esc(v) {
    return String(v == null ? "" : v).replace(/[&<>"']/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]; });
  }
  function clock(s) { s = Math.max(0, Math.floor(s)); if (s >= 3600) return Math.floor(s / 3600) + " h " + ("0" + Math.floor(s % 3600 / 60)).slice(-2); return Math.floor(s / 60) + ":" + (s % 60 < 10 ? "0" : "") + s % 60; }

  // Product drawings: what stands behind the glass
  var S = 'xmlns="http://www.w3.org/2000/svg"';
  var ART = {
    round: '<svg ' + S + ' viewBox="0 0 120 120"><path d="M20 44h40l-5 62H25z" fill="#e5383b"/><path d="M20 44h40l-1 12H21z" fill="#fff"/><path d="M44 44 52 16l14-4" fill="none" stroke="#fff" stroke-width="5"/><path d="M16 38h48v7H16z" fill="#c9d1d8"/><path d="M58 82h54v8H58z" fill="#7cb342"/><path d="M56 90h58v9H56z" fill="#8d4a21"/><path d="M58 99h54q0 9-9 9H67q-9 0-9-9z" fill="#e6a34b"/><path d="M58 82q2-22 27-22t27 22z" fill="#f0b45c"/><circle cx="76" cy="70" r="2" fill="#fff3d6"/><circle cx="88" cy="67" r="2" fill="#fff3d6"/><circle cx="98" cy="74" r="2" fill="#fff3d6"/></svg>',
    xp: '<svg ' + S + ' viewBox="0 0 120 120"><path d="M14 40 60 24l46 16v52l-46 18-46-18z" fill="#5b3fb8"/><path d="M60 58 14 40v52l46 18z" fill="#7a5be0"/><path d="M60 24 14 40l46 18 46-18z" fill="#a48cf5"/><path d="M52 27 98 43v12l-10 4V47L42 31z" fill="#ffc94a"/><text x="37" y="90" font-family="Barlow Condensed,sans-serif" font-weight="700" font-size="34" text-anchor="middle" fill="#fff" transform="skewY(18) translate(0 -12)">x2</text></svg>',
    radio: '<svg ' + S + ' viewBox="0 0 120 120"><path d="M30 44 92 14" stroke="#c9d1d8" stroke-width="4"/><rect x="8" y="42" width="104" height="66" rx="6" fill="#3f7a6d"/><rect x="8" y="42" width="104" height="10" rx="5" fill="#58a191"/><circle cx="40" cy="80" r="21" fill="#16201e"/><circle cx="40" cy="80" r="13" fill="#2c3f3a"/><circle cx="40" cy="80" r="5" fill="#ffc94a"/><rect x="70" y="60" width="34" height="13" fill="#ffe3a0"/><path d="M84 60v13" stroke="#e5383b" stroke-width="3"/><circle cx="77" cy="91" r="6" fill="#ffc94a"/><circle cx="97" cy="91" r="6" fill="#c9d1d8"/></svg>',
    msg: '<svg ' + S + ' viewBox="0 0 120 90"><rect x="8" y="10" width="104" height="68" rx="4" fill="#e9dfc4"/><path d="M20 30h80M20 44h62" stroke="#a89b78" stroke-width="5"/><rect x="58" y="50" width="46" height="20" rx="2" fill="none" stroke="#e5383b" stroke-width="4" transform="rotate(-9 81 60)"/><path d="M66 61h30" stroke="#e5383b" stroke-width="4" transform="rotate(-9 81 60)"/></svg>',
    snd: '<svg ' + S + ' viewBox="0 0 120 90"><rect x="10" y="12" width="100" height="66" rx="5" fill="#2f6f9f"/><rect x="18" y="19" width="84" height="26" rx="2" fill="#e8edf2"/><circle cx="42" cy="60" r="9" fill="#0e1216"/><circle cx="78" cy="60" r="9" fill="#0e1216"/><circle cx="42" cy="60" r="3" fill="#e8edf2"/><circle cx="78" cy="60" r="3" fill="#e8edf2"/><path d="M30 32h12l8-7v14l-8-7M60 27q6 5 0 10M70 24q10 8 0 16" stroke="#2f6f9f" stroke-width="3" fill="none"/></svg>'
  };

  function item(id) { return D.items.filter(function (i) { return i.id === id; })[0]; }
  function shelves() {
    var inTab = D.items.filter(function (i) { return i.tab === tab; }), names = [];
    inTab.forEach(function (i) { if (names.indexOf(i.shelf) < 0) names.push(i.shelf); });
    $("vm-shelves").className = tab === "kills" ? "vm-kills" : "";
    $("vm-shelves").innerHTML = names.map(function (n) {
      var list = inTab.filter(function (i) { return i.shelf === n; }), rows = [];
      while (list.length) rows.push(list.splice(0, 4));
      return rows.map(function (r, k) {
        return (k === 0 && names.length > 1 ? "<h4>" + esc(n) + "</h4>" : "") + '<div class="shelf"><div class="row">' + r.map(cell).join("") + "</div></div>";
      }).join("");
    }).join("");
  }
  function cell(i) {
    var c = "cell" + (i.id === sel ? " sel" : "") + (i.owned ? " mine" : D.coins < i.price ? " poor" : "");
    return '<button type="button" class="' + c + '" data-id="' + esc(i.id) + '"><div class="stage">' + (ART[i.icon] || "") + '</div><div class="nm">' + esc(i.name) +
      '</div><div class="rail"><em>' + esc(i.code) + "</em><b>" + (i.on ? "Équipé" : i.owned ? "À toi" : i.price) + "</b></div></button>";
  }
  function sayHtml(t) {
    return esc(t).replace("{k}", function () { return "<span class=\"k\">" + esc(D.me) + "</span>"; }).replace("{v}", '<span class="v">Zeko</span>');
  }

  function led() {
    var i = sel && item(sel), h = "", a = "";
    if (!i) {
      h = "<h3>Choisis un article</h3><p>Clique sur un produit derrière la vitre.</p><p>Les coins se gagnent en jouant, et tu les gardes d'une manche à l'autre.</p>";
    } else if (step === "done") {
      h = '<h3 class="good">' + (i.tab === "all" ? "C'est offert !" : "C'est à toi !") + "</h3><p>" + esc(msg) + "</p>";
      a = '<button type="button" data-a="back">Continuer</button>';
    } else if (step === "sure" || step === "wait") {
      var o = (i.opts || []).filter(function (x) { return x.id === opt; })[0];
      h = "<h3>" + (i.tab === "all" ? "Offrir à toute la prison ?" : "Acheter pour toi ?") + "</h3>" + '<div class="sum"><div><span>' + esc(i.name) + "</span><b>" + i.price +
        "</b></div>" + (o ? "<div><span>Morceau</span><b>" + esc(o.name) + "</b></div>" : "") + '<div class="left"><span>Il te restera</span><b>' + (D.coins - i.price) + "</b></div></div>" +
        (i.tab === "all" ? "<p>Ton nom sera affiché à tout le monde.</p>" : "");
      a = step === "wait" ? '<button type="button" disabled>Insertion des coins…</button>' :
        '<button type="button" data-a="pay">Insérer ' + i.price + ' coins</button><button type="button" class="sec" data-a="back">Annuler</button>';
    } else {
      h = "<h3>" + esc(i.name) + '</h3><div class="meta">' + esc(i.meta) + "</div>" + (i.say ? '<div class="say">' + sayHtml(i.say) + "</div>" : "") + "<p>" + esc(i.desc) + "</p>";
      if (i.opts) h += '<div class="songs">' + i.opts.map(function (x) { return '<button type="button" class="' + (x.id === opt ? "on" : "") + '" data-opt="' + esc(x.id) + '">' + esc(x.name) + "</button>"; }).join("") + "</div>";
      if (msg) h += '<p class="err">' + esc(msg) + "</p>";
      if (i.owned) a = '<button type="button" data-a="equip">' + (i.on ? "Retirer" : "Équiper") + "</button>";
      else if (i.block) a = '<button type="button" disabled>' + esc(i.block) + "</button>";
      else if (D.coins < i.price) a = '<button type="button" disabled>Il te manque ' + (i.price - D.coins) + ' coins</button><div class="need"><i style="width:' + Math.round(100 * D.coins / i.price) + '%"></i></div>';
      else a = '<button type="button" data-a="sure">' + (i.tab === "all" ? (i.wait ? "Offrir, " + esc(i.wait) : "Offrir à tous") : "Acheter") + "</button>";
      if (i.listen) a += '<button type="button" class="sec" data-a="listen">Écouter</button>';
    }
    var box = $("vm-led"), top = box.scrollTop;
    box.innerHTML = h; box.scrollTop = top; $("vm-act").innerHTML = a;
  }
  // Who comes next, on one line whatever the number of gifts waiting
  function after(r) {
    if (!r.more) return "";
    var list = r.nx || [];
    return "<div>En file : " + r.more + ". Ensuite " + list.map(function (x) { return esc(x.by.length > 12 ? x.by.substring(0, 11) + "…" : x.by) + " (" + clock(x.left) + ")"; }).join(", ") + (r.more > list.length ? "…" : "") + "</div>";
  }
  function now() {
    var h = (D.running || []).map(function (r) {
      return "<div><b>" + esc(r.name) + "</b> " + clock(r.paused ? r.left : r.left - (Date.now() - D.at) / 1000) + (r.paused ? " en pause" : "") + ", offert par " + esc(r.by) + "</div>" + after(r);
    }).join("");
    var shown = (D.running || []).reduce(function (n, r) { return n + (r.more || 0); }, 0);
    if (D.queued > shown) h += "<div>En attente : " + (D.queued - shown) + "</div>";
    $("vm-now").innerHTML = h || "Rien en cours. Lance quelque chose !";
  }
  function balance() {
    if (shown === D.coins) { $("vm-bal").textContent = shown; return; }
    var gap = D.coins - shown; shown += gap > 0 ? Math.ceil(gap / 6) : Math.floor(gap / 6);
    $("vm-bal").textContent = shown; setTimeout(balance, 40);
  }
  function draw() {
    $("vm-tabs").innerHTML = [["all", "Pour tous"], ["kills", "Mes kills"]].map(function (t) {
      return '<button type="button" class="' + (t[0] === tab ? "on" : "") + '" data-tab="' + t[0] + '">' + t[1] + "</button>";
    }).join("");
    shelves(); led(); now();
  }
  function pick(id) {
    sel = id; step = "look"; msg = null;
    var i = item(id); opt = i && i.opts ? i.opts[0].id : null;
    draw();
  }

  JB.on("vip", function (d) {
    var first = !D, s = JSON.stringify([d.items, d.coins]);
    D = d; D.at = Date.now();
    $("vm").classList.remove("hidden");
    if (first) shown = d.coins;
    if (first || s !== sig) { sig = s; draw(); } else now(); // rebuilt only when something changed
    balance();
    if (!timer) timer = setInterval(now, 1000);
  });
  JB.on("vipresult", function (r) {
    if (r.id !== sel) return;
    msg = r.msg; step = r.ok ? "done" : "look";
    if (r.ok) { var i = item(sel); $("vm-drop").innerHTML = ART[i.icon] || ""; $("vm-push").className = "off"; setTimeout(function () { $("vm-drop").innerHTML = ""; $("vm-push").className = ""; }, 3500); }
    led();
  });

  $("vm").addEventListener("click", function (e) {
    var b = e.target.closest("button"); if (!b) return;
    if (b.id === "vm-x") return jb.close();
    if (step === "wait") return; // one purchase at a time
    if (b.getAttribute("data-tab")) { tab = b.getAttribute("data-tab"); sel = null; step = "look"; msg = null; return draw(); }
    if (b.getAttribute("data-id")) return pick(b.getAttribute("data-id"));
    if (b.getAttribute("data-opt")) { opt = b.getAttribute("data-opt"); jb.listen(sel, opt); return led(); }
    switch (b.getAttribute("data-a")) {
      case "sure": step = "sure"; msg = null; led(); break;
      case "back": step = "look"; msg = null; led(); break;
      case "listen": jb.listen(sel, opt || ""); break;
      case "equip": jb.equip(sel); break;
      case "pay":
        step = "wait"; led();
        var c = $("vm-coin"); c.className = ""; void c.offsetWidth; c.className = "go";
        jb.buy(sel, opt || "");
        setTimeout(function () { if (step === "wait") { step = "look"; msg = "La machine ne répond pas. Regarde ton solde avant de réessayer."; led(); } }, 6000);
    }
  });
  document.addEventListener("mousedown", function (e) { if (D && !(e.target.closest && e.target.closest("#vm,[data-scene]"))) jb.close(); });
})();
]==],
}

