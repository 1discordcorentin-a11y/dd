-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/dealer/cl_dealer_markup.lua
-- Weapon dealer page (validated mockup 2026-12-19). Fed by cl_dealer_ui.lua: JB.on("dealer"), JB.on("result").
-- Calls back: jb.buy(id), jb.close(). Designed at 1080p in px, zoomed to the screen height.
JailBreak.DealerMarkup = {}

JailBreak.DealerMarkup.css = (JailBreak.UI.ArtCSS or "") .. [==[:root{--fd:var(--font-display);--fs:var(--font-sans);--mut:var(--ink-muted);--role:var(--escaped)}
#root{position:absolute;left:0;top:0}
button{font:600 16px var(--fd);color:var(--ink);background:var(--bg-700);border:1px solid var(--line);border-radius:3px;cursor:pointer}
.dim{position:absolute;left:0;top:0;width:100%;height:100%;background:rgba(6,8,10,.45)}
#dealer{position:absolute;left:50%;top:50%;transform:translate(-50%,-50%);width:1280px;height:760px;display:flex;flex-direction:column;
 background:rgba(22,28,34,.97);border:1px solid var(--line);border-radius:4px;overflow:hidden}
#dealer.prisoner{--role:var(--prisoner)} #dealer.guard{--role:var(--guard)}
.dh{display:flex;align-items:center;gap:18px;padding:16px 22px;background:var(--bg-900);border-bottom:2px solid var(--role)}
.who{width:52px;height:52px;border-radius:50%;background:var(--bg-700);border:2px solid var(--role);display:flex;align-items:center;justify-content:center}
.who svg{width:34px;height:34px}
.dh h2{margin:0;font:700 32px/1 var(--fd);text-transform:uppercase;letter-spacing:.02em}
.dh .sub{color:var(--mut);font-size:15px;margin-top:4px}
.dh .sub i{font-style:normal;color:var(--ink)}
.wallet{margin-left:auto;display:flex;align-items:center;gap:10px}
.wallet svg{width:30px;height:30px;color:var(--success);--cut:var(--bg-900)}
.wallet b{font:700 34px/1 var(--fd)}
.db{flex:1;display:flex;min-height:0}
.cats{width:230px;flex:none;background:var(--bg-800);border-right:1px solid var(--line);display:flex;flex-direction:column;padding-top:8px}
.cat{display:flex;align-items:center;gap:12px;width:100%;min-height:58px;padding:0 16px;background:none;border:0;border-left:3px solid transparent;border-radius:0;text-align:left;font:700 21px var(--fd);text-transform:uppercase;letter-spacing:.03em;color:var(--mut)}
.cat svg{width:28px;height:28px;flex:none;--cut:var(--bg-800)}
.cat.on svg{--cut:var(--bg-700)}
.cat .n{margin-left:auto;font:600 16px var(--fd);color:var(--mut)}
.cat:hover{color:var(--ink);background:rgba(255,255,255,.03)}
.cat.on{color:var(--ink);background:var(--bg-700);border-left-color:var(--role)}
.carry{margin-top:auto;padding:14px 16px;border-top:1px solid var(--line)}
.lbl{font:700 13px/1 var(--fd);letter-spacing:.08em;text-transform:uppercase;color:var(--mut);margin-bottom:10px}
.cr{display:flex;align-items:center;justify-content:space-between;font:600 17px var(--fd);margin-top:7px}
.pips{display:flex}
.pips i{width:16px;height:8px;margin-left:4px;background:var(--bg-700);border:1px solid var(--line)}
.pips i.f{background:var(--ink);border-color:var(--ink)}
.list{flex:1;min-width:0;overflow-y:auto;padding:16px}
.grp{font:700 14px/1 var(--fd);letter-spacing:.08em;text-transform:uppercase;color:var(--mut);margin:6px 2px 10px}
.grid{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));grid-gap:10px;margin-bottom:16px}
.card{position:relative;display:flex;flex-direction:column;align-items:stretch;text-align:left;height:150px;padding:12px;background:var(--bg-700);border:1px solid var(--line);border-radius:4px;font-family:var(--fs);min-width:0}
.card:hover{border-color:#4a5866}
.card.on{border-color:var(--role);box-shadow:inset 0 0 0 1px var(--role)}
.card .pic{flex:1;min-height:0;display:flex;align-items:center;justify-content:center;color:var(--ink)}
.card .pic svg{width:126px;height:73px}
.card .stk+.pic{justify-content:flex-start}
.card .nm{flex:none;font:700 19px/1.1 var(--fd);text-transform:uppercase;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.card .ft{display:flex;justify-content:space-between;align-items:baseline;margin-top:4px}
.card .pr{font:700 20px var(--fd)}
.card .tag{white-space:nowrap;font:600 13px var(--fd);letter-spacing:.06em;text-transform:uppercase;color:var(--mut)}
.card .tag.ok{color:var(--success)}
.card .stk{position:absolute;top:8px;right:8px;font:700 13px/20px var(--fd);padding:0 7px;border-radius:2px;background:var(--bg-800);color:var(--warning)}
.card.poor .pr{color:var(--alert)}
.card.no{opacity:.5}
.card .why{position:absolute;top:8px;left:8px;right:8px;font:700 13px/20px var(--fd);padding:0 7px;border-radius:2px;background:rgba(255,90,95,.15);color:var(--alert);text-transform:uppercase;letter-spacing:.04em;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.det{width:380px;flex:none;border-left:1px solid var(--line);background:var(--bg-800);display:flex;flex-direction:column}
.hero{height:200px;flex:none;display:flex;align-items:center;justify-content:center;background:var(--bg-900);border-bottom:1px solid var(--line);color:var(--ink)}
.hero svg{width:240px;height:140px;--cut:var(--bg-900)}
.in{padding:16px 20px;flex:1;overflow-y:auto}
.det h3{margin:0;font:700 30px/1.05 var(--fd);text-transform:uppercase}
.det .k{font:600 14px var(--fd);letter-spacing:.06em;text-transform:uppercase;color:var(--mut);margin-top:4px}
.det p{margin:10px 0 0;color:#c3ccd5;font-size:15px;line-height:1.45}
.stats{margin-top:14px}
.st{display:flex;align-items:center;font:600 15px var(--fd);margin-bottom:8px}
.st span{width:94px;color:var(--mut);text-transform:uppercase;letter-spacing:.04em}
.st .seg{flex:1;display:flex}
.st .seg i{flex:1;height:8px;margin-right:3px;background:var(--bg-700)}
.st .seg i.f{background:var(--ink)}
.chips{display:flex;flex-wrap:wrap;margin-top:12px}
.chip{font:600 14px/26px var(--fd);padding:0 9px;margin:0 6px 6px 0;border-radius:2px;background:var(--bg-700);border:1px solid var(--line)}
.chip.yes{border-color:var(--success);color:var(--success)}
.info{margin-top:12px;font-size:14px;color:var(--mut)}
.info b{color:var(--ink);font-weight:700}
.info.warn{color:var(--warning)}
.info.bad{color:var(--alert)}
.buy{padding:16px 20px;border-top:1px solid var(--line);background:var(--bg-900)}
.buy .pl{display:flex;justify-content:space-between;align-items:baseline;margin-bottom:10px}
.buy .pl span{color:var(--mut);font-size:14px}
.buy .pl b{font:700 30px var(--fd)}
.buy .pl b.poor{color:var(--alert)}
.buy button{width:100%;height:52px;font:700 20px var(--fd);letter-spacing:.08em;text-transform:uppercase;border:0;border-radius:4px}
.buy button.go{background:var(--role);color:#fff}
.buy button.go:hover{filter:brightness(1.1)}
.buy button.x{background:transparent;border:1px solid var(--line);color:var(--mut);cursor:default}
.df{display:flex;align-items:center;padding:10px 22px;border-top:1px solid var(--line);background:var(--bg-900);color:var(--mut);font-size:14px}
.df>span{margin-right:22px}
.df .r{margin:0 0 0 auto}
.key{display:inline-block;min-width:22px;padding:0 6px;border:1px solid #4a5866;border-bottom-width:2px;border-radius:3px;font:700 13px/20px var(--fd);color:var(--ink);text-align:center;margin-right:7px}
.toast{position:absolute;left:50%;bottom:150px;transform:translateX(-50%);background:rgba(14,18,22,.97);border:1px solid var(--line);border-left:3px solid var(--success);border-radius:3px;padding:10px 18px;font:600 19px var(--fd);white-space:nowrap}
.toast.bad{border-left-color:var(--alert)}
.empty{color:var(--mut);font:600 18px var(--fd);padding:30px 10px}
::-webkit-scrollbar{width:10px}
::-webkit-scrollbar-track{background:transparent}
::-webkit-scrollbar-thumb{background:#3a4652;border-radius:5px;border:2px solid #161C22}
]==]

JailBreak.DealerMarkup.body = [==[<div id="root"></div>]==]

JailBreak.DealerMarkup.js = [==[
(function () {
  var STAT_NAMES = ["Dégâts", "Cadence", "Portée", "Précision"];
  var TEAM_NAMES = { escaped: "évadés", prisoner: "prisonniers", guard: "gardiens" };
  var S = null, cat = null, sel = null, toastMsg = null, toastBad = false, toastT = null;

  // Drawings: !lib/cl_ui_icons.lua (pic field of the catalogue = key of JB_WIDE)
  function ico(k) { return jbArt(JB_SMALL, k); }
  function pic(k) { return jbArt(JB_WIDE, JB_WIDE[k] ? k : "magpistol"); }
  function esc(s) { return String(s == null ? "" : s).replace(/[&<>"']/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]; }); }
  function money(n) { return "$" + String(Math.max(0, n | 0)).replace(/\B(?=(\d{3})+(?!\d))/g, " "); }
  function byId(id) { for (var i = 0; i < S.items.length; i++) if (S.items[i].id === id) return S.items[i]; return null; }
  function inCat(c) { return S.items.filter(function (it) { return it.cat === c; }); }
  function blocked(it) { return S.blocked[it.id] || null; }
  function hasGun(cls) { return S.carry.guns.indexOf(cls) >= 0; }
  function fitsMine(it) { return (it.fits || []).some(function (f) { return hasGun(f.class); }); }

  function tagOf(it) {
    if (it.cat === "weapons") return it.kind === "heavy" ? "Lourde" : it.kind === "pistol" ? "Pistolet" : "";
    if (it.cat === "atts") return fitsMine(it) ? '<span class="tag ok">Compatible</span>' : (it.fits || []).length + " armes";
    if (it.cat === "tools" || it.cat === "gear") return esc(it.uses || "");
    return "";
  }
  function pips(v, m) { var p = ""; for (var i = 0; i < m; i++) p += '<i class="' + (i < v ? "f" : "") + '"></i>'; return '<span class="pips">' + p + '</span>'; }
  function cr(n, v, m) { return '<div class="cr"><span>' + n + '</span>' + pips(v, m) + '</div>'; }

  function subtitle() {
    var t = (S.teams || []).map(function (k) { return TEAM_NAMES[k]; });
    var who = t.length === 1 ? "Il ne parle qu'aux <i>" + t[0] + "</i>" : "Pour les <i>" + t.join(", ") + "</i>";
    return who + " · " + (S.restock > 0 ? "stock remis toutes les " + S.restock + " min" : "stock remis à chaque manche");
  }

  function card(it) {
    var b = blocked(it), poor = it.price > S.money;
    var h = '<button class="card' + (it.id === sel ? " on" : "") + (b ? " no" : "") + (poor && !b ? " poor" : "") + '" data-sel="' + esc(it.id) + '">';
    if (b) h += '<span class="why">' + esc(b) + '</span>';
    else if (it.left != null) h += '<span class="stk">' + it.left + ' en stock</span>';
    h += '<div class="pic">' + pic(it.pic) + '</div><div class="nm">' + esc(it.name) + '</div><div class="ft"><span class="pr">' + money(it.price) + '</span><span class="tag">' + tagOf(it) + '</span></div></button>';
    return h;
  }

  function detail() {
    var it = byId(sel);
    if (!it) return '<aside class="det"></aside>';
    var b = blocked(it), poor = it.price > S.money;
    var h = '<aside class="det"><div class="hero">' + pic(it.pic) + '</div><div class="in"><h3>' + esc(it.name) + '</h3><div class="k">' + esc(it.grp) + '</div><p>' + esc(it.desc) + '</p>';
    if (it.stats) {
      h += '<div class="stats">';
      it.stats.forEach(function (v, i) {
        var s = ""; for (var k = 0; k < 10; k++) s += '<i class="' + (k < v ? "f" : "") + '"></i>';
        h += '<div class="st"><span>' + STAT_NAMES[i] + '</span><div class="seg">' + s + '</div></div>';
      });
      h += '</div>';
    }
    if (it.cat === "atts") {
      h += '<div class="chips">';
      (it.fits || []).forEach(function (f) { h += '<span class="chip' + (hasGun(f.class) ? " yes" : "") + '">' + esc(f.name) + '</span>'; });
      h += '</div>';
      var owned = S.owned[it.id] | 0;
      if (owned) h += '<div class="info">Tu en as déjà <b>' + owned + '</b> dans ton inventaire</div>';
      if (!fitsMine(it)) h += '<div class="info warn">Aucune de tes armes ne l\'accepte pour l\'instant. Tu peux l\'acheter quand même.</div>';
      h += '<div class="info">Pose-le sur ton arme avec <b>C</b>.</div>';
    }
    if (it.cat === "tools" && it.uses) h += '<div class="info">Usure : <b>' + esc(it.uses) + '</b></div>';
    if (it.left != null) h += '<div class="info' + (it.left === 0 ? " bad" : " warn") + '">' + (it.left === 0 ? "Plus en stock pour l'instant" : "Plus que " + it.left + " en stock") + '</div>';
    else if (b) h += '<div class="info bad">' + esc(b) + '</div>';
    h += '</div><div class="buy"><div class="pl"><span>Prix</span><b class="' + (poor ? "poor" : "") + '">' + money(it.price) + '</b></div>';
    if (b) h += '<button class="x">' + esc(b) + '</button>';
    else if (poor) h += '<button class="x">Il te manque ' + money(it.price - S.money) + '</button>';
    else h += '<button class="go" data-buy="' + esc(it.id) + '">Acheter</button>';
    return h + '</div></aside>';
  }

  function render() {
    if (!S) return;
    var cats = S.cats.filter(function (c) { return inCat(c.id).length > 0; });
    if (!cats.some(function (c) { return c.id === cat; })) cat = cats.length ? cats[0].id : null;
    var list = cat ? inCat(cat) : [];
    var cur = byId(sel);
    if (!cur || cur.cat !== cat) sel = list.length ? list[0].id : null;

    var h = '<div class="dim"></div><div id="dealer" class="' + esc(S.role) + '">';
    h += '<div class="dh"><div class="who">' + ico("dealer") + '</div><div><h2>' + esc(S.name) + '</h2><div class="sub">' + subtitle() + '</div></div>';
    h += '<div class="wallet">' + ico("money") + '<b>' + money(S.money) + '</b></div></div><div class="db"><nav class="cats">';
    cats.forEach(function (c) { h += '<button class="cat' + (c.id === cat ? " on" : "") + '" data-cat="' + c.id + '">' + ico(c.icon) + esc(c.name) + '<span class="n">' + inCat(c.id).length + '</span></button>'; });
    var c = S.carry;
    h += '<div class="carry"><div class="lbl">Sur toi</div>' + cr("Arme lourde", c.heavy, c.maxHeavy) + cr("Pistolets", c.pistol, c.maxPistol) + cr("Outils", c.tools, c.maxTools) + '</div></nav><div class="list">';
    var grps = [];
    list.forEach(function (it) { if (grps.indexOf(it.grp) < 0) grps.push(it.grp); });
    grps.forEach(function (g) {
      h += '<div class="grp">' + esc(g) + '</div><div class="grid">';
      list.forEach(function (it) { if (it.grp === g) h += card(it); });
      h += '</div>';
    });
    if (!list.length) h += '<div class="empty">Ce marchand n\'a rien à vendre.</div>';
    h += '</div>' + detail() + '</div>';
    h += '<div class="df"><span><span class="key">E</span>ou <span class="key">Échap</span>fermer</span><span><span class="key">Clic</span>choisir</span><span><span class="key">Double clic</span>acheter</span><span class="r">Les armes arrivent en main · attachments dans ton inventaire (touche C)</span></div></div>';
    if (toastMsg) h += '<div class="toast' + (toastBad ? " bad" : "") + '">' + esc(toastMsg) + '</div>';
    var root = document.getElementById("root"), sc = root.querySelector(".list"), top = sc ? sc.scrollTop : 0;
    root.innerHTML = h;
    sc = root.querySelector(".list"); if (sc) sc.scrollTop = top;
  }

  function buy(id) { var it = byId(id); if (it && !blocked(it) && it.price <= S.money) jb.buy(id); }

  document.addEventListener("click", function (e) {
    var t = e.target.closest("[data-cat],[data-sel],[data-buy]");
    if (!t) { if (!e.target.closest("#dealer")) jb.close(); return; }
    if (t.hasAttribute("data-cat")) { cat = t.getAttribute("data-cat"); sel = null; render(); return; }
    if (t.hasAttribute("data-sel")) { sel = t.getAttribute("data-sel"); render(); return; }
    if (t.hasAttribute("data-buy")) buy(t.getAttribute("data-buy"));
  });
  document.addEventListener("dblclick", function (e) { var t = e.target.closest("[data-sel]"); if (t) buy(t.getAttribute("data-sel")); });

  JB.on("dealer", function (d) { S = d; render(); });
  JB.on("result", function (r) {
    toastMsg = r.text; toastBad = !r.ok; render();
    clearTimeout(toastT); toastT = setTimeout(function () { toastMsg = null; render(); }, 1800);
  });

  // Same layout as the 1080p mockup on every resolution
  function fit() {
    var z = window.innerHeight / 1080, r = document.getElementById("root");
    document.body.style.zoom = z.toFixed(4);
    r.style.width = Math.round(window.innerWidth / z) + "px"; r.style.height = "1080px";
  }
  window.addEventListener("resize", fit); fit();
})();
]==]

