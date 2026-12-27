-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/mapedit/cl_mapedit_markup.lua
-- Map edit mode page (validated mockup 2026-12-15). Fed by cl_mapedit.lua: JB.on("state"), JB.on("dist"), JB.on("cursor").
-- Calls back: jb.act(json) = server action, jb.ui(json) = local UI state, jb.lock(bool) = keep the mouse (text field, list).
JailBreak.MapEditMarkup = {}

JailBreak.MapEditMarkup.css = [==[
:root{--fd:var(--font-display);--fs:var(--font-sans);--mut:var(--ink-muted)}
#root{position:absolute;left:0;top:0;width:100%;height:100%}
.pn{position:absolute;background:rgba(14,18,22,.98);border:1px solid var(--line);border-radius:4px;display:flex;flex-direction:column}
.lbl{font:700 13px/1 var(--fd);letter-spacing:.08em;text-transform:uppercase;color:var(--mut)}
button{font:600 16px var(--fd);color:var(--ink);background:var(--bg-700);border:1px solid var(--line);border-radius:3px;min-height:38px;padding:0 13px;cursor:pointer}
button:hover{border-color:#4a5866}
button:disabled{opacity:.4;cursor:default}
button.pri{background:var(--warning);color:var(--on-role);border-color:var(--warning)}
button.red{color:var(--alert)}
button.sm{min-height:30px;padding:0 8px;font-size:15px}
#top{left:404px;right:404px;top:24px;height:64px;flex-direction:row;align-items:center;gap:16px;padding:0 12px 0 18px}
.badge{font:700 14px/26px var(--fd);letter-spacing:.08em;background:var(--warning);color:var(--on-role);border-radius:2px;padding:0 9px;white-space:nowrap}
.map{font:700 22px var(--fd);white-space:nowrap;overflow:hidden;text-overflow:ellipsis;max-width:260px}
.meta{font:600 16px var(--fd);color:var(--mut);white-space:nowrap}
.meta b{color:var(--warning);font-weight:600}
.tb{margin-left:auto;display:flex;gap:8px}
#left{left:24px;top:24px;bottom:24px;width:356px}
#right{right:24px;top:24px;bottom:24px;width:356px}
.hd{padding:18px 18px 12px}
.hd h1{margin:0;font:700 28px/1 var(--fd);text-transform:uppercase}
.hd p{margin:6px 0 0;font-size:14px;color:var(--mut);line-height:1.4}
.cats{border-top:1px solid var(--line);flex:0 1 auto;min-height:126px;overflow-y:auto}
.cat{flex:none;display:flex;align-items:center;gap:12px;width:100%;min-height:42px;padding:0 10px 0 14px;background:none;border:0;border-left:3px solid transparent;border-radius:0;text-align:left;font:600 19px var(--fd)}
.cat:hover{background:rgba(255,255,255,.03)}
.cat.on{background:var(--bg-700);border-left-color:var(--ink)}
.cat .k{font:600 13px var(--fd);color:var(--mut);width:14px}
.cat .n{flex:1}
.cat .c{font-size:16px;color:var(--mut)}
.dot{flex:none;width:12px;height:12px;border-radius:50%}
.eye{font:500 13px var(--fs);color:var(--mut);border:1px solid var(--line);border-radius:3px;padding:1px 6px;min-height:0}
.eye.off{color:var(--alert);border-color:rgba(255,90,95,.5)}
.sec{padding:16px 18px;border-top:1px solid var(--line)}
.pools{display:flex;flex-direction:column;gap:6px;margin-top:10px;overflow-y:auto;max-height:260px}
.pl{display:flex;justify-content:space-between;align-items:center;background:var(--bg-800);border:1px solid var(--line);border-radius:3px;padding:7px 10px;font:500 15px var(--fs);text-align:left;min-height:36px;width:100%}
.pl.on{border-color:var(--ink)}
.pl span{color:var(--mut);font-size:13px}
.opts{margin-top:auto;flex:none;padding:14px 18px;border-top:1px solid var(--line);display:flex;flex-direction:column;gap:9px}
.ck{display:flex;align-items:center;gap:10px;font-size:15px;background:none;border:0;padding:0;min-height:24px;font-family:var(--fs);font-weight:500;text-align:left}
.ck i{width:18px;height:18px;border:1px solid #58697a;border-radius:3px;flex:none;display:flex;align-items:center;justify-content:center;font-style:normal;font-size:13px}
.ck.on i{background:var(--ink);color:var(--bg-900);border-color:var(--ink)}
.insp{padding:18px 18px 14px;border-bottom:1px solid var(--line);border-top:3px solid var(--c);border-radius:4px 4px 0 0}
.insp h2{margin:8px 0 0;font:700 28px/1.05 var(--fd);text-transform:uppercase}
.insp p{margin:6px 0 0;font-size:14px;color:var(--mut);line-height:1.4}
.scroll{flex:1;overflow-y:auto;min-height:0}
.fields{padding:14px 18px;display:flex;flex-direction:column;gap:10px;border-bottom:1px solid var(--line)}
.f{display:flex;justify-content:space-between;align-items:center;gap:10px;font-size:15px}
.f>span{color:var(--mut)}
.step{display:flex;align-items:center;gap:4px}
.step b{font:600 17px var(--fd);min-width:64px;text-align:center;background:var(--bg-800);border:1px solid var(--line);border-radius:3px;padding:4px 6px}
.step button{min-height:30px;width:30px;padding:0;font-size:18px}
.seg{display:flex}
.seg button{min-height:30px;font-size:15px;padding:0 9px;border-radius:0;background:var(--bg-800)}
.seg button:first-child{border-radius:3px 0 0 3px}.seg button:last-child{border-radius:0 3px 3px 0}
.seg button.on{background:var(--bg-700);border-color:var(--ink)}
.dd{position:relative}
.dd>button{min-height:32px;font-size:16px;max-width:200px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;background:var(--bg-800)}
.ddl{position:absolute;right:0;top:100%;margin-top:4px;z-index:20;background:var(--bg-800);border:1px solid #58697a;border-radius:3px;min-width:220px;max-height:340px;overflow-y:auto;box-shadow:0 8px 24px rgba(0,0,0,.5)}
.ddl button{display:block;width:100%;text-align:left;border:0;border-radius:0;background:none;min-height:34px;font:500 15px var(--fs)}
.ddl button:hover{background:var(--bg-700)}
.ddl.up{top:auto;bottom:100%;margin:0 0 4px}
.pool{padding:14px 18px}
.ph{display:flex;align-items:center;justify-content:space-between;gap:8px;margin-bottom:10px}
.pname{width:100%;height:34px;background:var(--bg-800);border:1px solid var(--line);border-radius:3px;color:var(--ink);font:600 16px var(--fd);padding:0 9px;margin-bottom:10px;user-select:text}
.pname:focus{border-color:var(--ink)}
.en{display:flex;align-items:center;gap:8px;margin-bottom:8px}
.en .nm{flex:0 0 108px;font:600 16px var(--fd);white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.en .bar{flex:1;height:6px;background:var(--bg-700)}
.en .bar i{display:block;height:100%;background:var(--c)}
.en .pc{flex:0 0 40px;text-align:right;font:600 15px var(--fd)}
.en button{min-height:26px;width:26px;padding:0;font-size:15px}
.prow{display:flex;gap:8px;margin-top:10px}
.prow button{flex:1}
.foot{padding:14px 18px;border-top:1px solid var(--line);background:var(--bg-800)}
.foot .t{font:600 17px var(--fd);margin-top:8px}
.foot .xy{font-size:13px;color:var(--mut);margin-top:3px}
.foot .row{display:flex;gap:8px;margin-top:12px}
.foot .row button{flex:1}
#hints{left:404px;right:404px;bottom:24px;height:54px;flex-direction:row;align-items:center;justify-content:center;gap:20px;font-size:15px;color:var(--mut);white-space:nowrap;overflow:hidden}
.key{display:inline-block;min-width:22px;padding:0 6px;border:1px solid #4a5866;border-bottom-width:2px;border-radius:3px;font:700 13px/20px var(--fd);color:var(--ink);text-align:center;margin-right:7px}
#toast{position:absolute;left:50%;bottom:96px;transform:translateX(-50%);background:rgba(14,18,22,.97);border:1px solid var(--line);border-left:3px solid var(--success);border-radius:3px;padding:10px 16px;font:600 17px var(--fd);transition:opacity .2s}
#modal{position:absolute;left:0;top:0;right:0;bottom:0;background:rgba(6,8,10,.6);display:flex;align-items:center;justify-content:center}
.box{background:rgba(14,18,22,.99);border:1px solid var(--line);border-radius:4px;display:flex;flex-direction:column;overflow:hidden}
.box .bh{display:flex;align-items:center;gap:14px;padding:14px 18px;border-bottom:1px solid var(--line)}
.box h1{margin:0;font:700 28px/1 var(--fd);text-transform:uppercase}
.filters{display:flex;align-items:center;gap:8px;padding:12px 18px;border-bottom:1px solid var(--line);flex-wrap:wrap}
.search{width:230px;height:34px;background:var(--bg-800);border:1px solid var(--line);border-radius:3px;color:var(--ink);font:500 15px var(--fs);padding:0 10px;user-select:text}
.chip{min-height:32px;padding:0 10px;background:transparent;display:inline-flex;align-items:center;gap:7px;font-size:15px}
.chip.on{background:var(--bg-700);border-color:#58697a}
.chip .dot{width:9px;height:9px}
table{width:100%;border-collapse:collapse}
th{font:700 13px/1 var(--fd);letter-spacing:.08em;text-transform:uppercase;color:var(--mut);text-align:left;padding:10px 12px;border-bottom:1px solid var(--line);position:sticky;top:0;background:var(--bg-900)}
td{padding:0 12px;height:48px;border-bottom:1px solid rgba(46,56,66,.6);font-size:15px}
td.ty{font:600 17px var(--fd)}
td.ty .dot{display:inline-block;width:10px;height:10px;margin-right:9px}
td.m{color:var(--mut)}
td.r{text-align:right;white-space:nowrap}
td.r button{margin-left:6px}
tr.sel td{background:rgba(255,255,255,.05)}
.cf{width:520px;padding:22px}
.cf h1{font:700 26px var(--fd);margin:0 0 8px;text-transform:uppercase}
.cf p{color:var(--mut);margin:0 0 18px;line-height:1.45}
.cf .row{display:flex;gap:8px;justify-content:flex-end}
.bh{cursor:move}
.bh button{cursor:pointer}
tr.grp td{height:44px;background:var(--bg-800);cursor:pointer;font:700 17px var(--fd);text-transform:uppercase;letter-spacing:.04em}
tr.grp td .dot{display:inline-block;width:10px;height:10px;margin-right:10px}
tr.grp td .cnt{color:var(--mut);font-weight:600;margin-left:8px}
tr.grp td .chev{float:right;color:var(--mut);font-size:15px}
.pk{width:760px;max-height:720px}
.pk .grid{flex:1;overflow-y:auto;padding:12px 18px;display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:8px;align-content:start}
.pk .grid button{text-align:left;min-height:46px;font:600 17px var(--fd);background:var(--bg-800);white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.pk .grid button:hover{background:var(--bg-700);border-color:#58697a}
.pk .grid button.on{border-color:var(--ink)}
::-webkit-scrollbar{width:10px;height:10px}
::-webkit-scrollbar-track{background:transparent}
::-webkit-scrollbar-thumb{background:#3a4652;border-radius:5px;border:2px solid #0E1216}
::-webkit-scrollbar-thumb:hover{background:#58697a}
::-webkit-scrollbar-button,::-webkit-scrollbar-corner{display:none;background:transparent}
.teams{margin-top:-2px}
.teams button{flex:1}
.teams button.on.prisoner{border-color:var(--prisoner);color:var(--prisoner)}
.teams button.on.escaped{border-color:var(--escaped);color:var(--escaped)}
.teams button.on.guard{border-color:var(--guard);color:var(--guard)}
.teams button:not(.on){color:var(--mut)}
.art{display:flex;align-items:center;justify-content:space-between;gap:8px;min-height:36px}
.art:not(.on) .ck{color:var(--mut)}
.price{width:72px;height:30px;text-align:center;background:var(--bg-800);border:1px solid var(--line);border-radius:3px;color:var(--ink);font:600 16px var(--fd);user-select:text}
.price:focus{border-color:var(--ink)}
.dname{width:190px;height:32px;background:var(--bg-800);border:1px solid var(--line);border-radius:3px;color:var(--ink);font:600 16px var(--fd);padding:0 9px;user-select:text}
.dname:focus{border-color:var(--ink)}
.dcat{display:flex;align-items:center;justify-content:space-between;margin-top:8px;font:700 15px var(--fd);letter-spacing:.06em;text-transform:uppercase}
.dcat button{min-height:26px;font-size:14px;padding:0 8px}
.dcol{display:flex;justify-content:flex-end;font:700 12px var(--fd);letter-spacing:.08em;color:var(--mut);text-transform:uppercase}
.dcol span{width:106px;text-align:center}.dcol span.s{width:84px;margin-left:6px}
.dart{display:flex;align-items:center;min-height:34px}
.dart .ck{flex:1;min-width:0;overflow:hidden;white-space:nowrap;text-overflow:ellipsis;display:block;line-height:24px}
.dart .ck i{display:inline-flex;vertical-align:middle;margin-right:8px}
.dart:not(.on) .ck{color:var(--mut)}
.ms{display:flex;align-items:center;margin-left:6px}
.ms button{min-height:26px;width:24px;padding:0;font-size:15px}
.ms input,.ms b{width:54px;height:26px;margin:0 2px;text-align:center;background:var(--bg-800);border:1px solid var(--line);border-radius:3px;color:var(--ink);font:600 15px/24px var(--fd);user-select:text}
.ms b{width:30px}
.ms input:focus{border-color:var(--ink)}
.note{width:100%;height:190px;resize:none;background:var(--bg-800);border:1px solid var(--line);border-radius:3px;color:var(--ink);font:500 16px/1.4 var(--fs);padding:9px 11px;user-select:text}
.note:focus{border-color:var(--ink)}
.tabs{display:flex;border-bottom:1px solid var(--line)}
.tabs button{flex:1;min-height:46px;border:0;border-radius:0;background:none;border-bottom:3px solid transparent;font:700 17px var(--fd);letter-spacing:.06em;text-transform:uppercase;color:var(--mut)}
.tabs button.on{color:var(--ink);border-bottom-color:var(--warning);background:var(--bg-700)}
.shots{flex:1;min-height:0;overflow-y:auto;border-top:1px solid var(--line)}
.sh{display:flex;align-items:center;gap:10px;width:100%;min-height:54px;padding:0 8px 0 14px;background:none;border:0;border-left:3px solid transparent;border-bottom:1px solid rgba(46,56,66,.6);border-radius:0;text-align:left;cursor:pointer}
.sh:hover{background:rgba(255,255,255,.03)}
.sh.on{background:var(--bg-700);border-left-color:var(--warning)}
.sh .i{font:700 15px var(--fd);color:var(--mut);width:22px}
.sh .t{flex:1;min-width:0}
.sh .t b{display:block;font:600 19px/1.1 var(--fd);white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.sh .t span{font-size:13px;color:var(--mut)}
.sh .t span.warn{color:var(--warning)}
.sh button{min-height:28px;width:28px;padding:0;font-size:14px}
.krow{display:flex;align-items:center;gap:8px;min-height:40px;padding:0 4px 0 10px;border:1px solid var(--line);border-radius:3px;background:var(--bg-800);cursor:pointer;margin-bottom:6px}
.krow.on{border-color:var(--ink)}
.krow .kn{font:600 17px var(--fd);width:54px}
.krow .kx{flex:1;font-size:13px;color:var(--mut);white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.krow button{min-height:28px;font-size:14px;padding:0 7px}
.sname{width:200px;height:32px;background:var(--bg-800);border:1px solid var(--line);border-radius:3px;color:var(--ink);font:600 16px var(--fd);padding:0 9px;user-select:text}
.sname:focus{border-color:var(--ink)}
.nocur{position:absolute;left:50%;top:100px;transform:translateX(-50%);font:600 15px var(--fd);color:var(--mut);background:rgba(14,18,22,.85);border:1px solid var(--line);border-radius:3px;padding:5px 12px}
]==]

JailBreak.MapEditMarkup.body = [==[
<div id="root">
  <div class="pn" id="top"></div>
  <div class="pn" id="left"></div>
  <div class="pn" id="right"></div>
  <div class="pn" id="hints"></div>
  <div id="toast" class="hidden"></div>
  <div id="modal" class="hidden"></div>
</div>
]==]

JailBreak.MapEditMarkup.js = [==[
(function () {
  var D = null, M = null, U = {}, DIST = {}, changes = 0, undo = 0;
  var openDD = null, modal = null, listType = "", listSearch = "", draft = null, cursor = false;

  function esc(s) { return String(s == null ? "" : s).replace(/[&<>"']/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]; }); }
  function act(a) { jb.act(JSON.stringify(a)); }
  function ui(a) { jb.ui(JSON.stringify(a)); }
  function $(id) { return document.getElementById(id); }
  function T(id) { for (var i = 0; i < M.types.length; i++) if (M.types[i].id === id) return M.types[i]; return M.types[0]; }
  function shots() { var s = D && D.intro && D.intro.shots; return Array.isArray(s) ? s : []; }
  function keysOf(sh) { return sh && Array.isArray(sh.keys) ? sh.keys : []; }
  function shot(id) { var l = shots(); for (var i = 0; i < l.length; i++) if (l[i].id === id) return l[i]; return null; }
  function IC() { return M.intro || { minDur: 2, maxDur: 60, defaultDur: 8, minFov: 40, maxFov: 110, defaultFov: 75, maxShots: 20, maxKeys: 24 }; }
  function point(id) { if (!D || id == null) return null; for (var i = 0; i < D.points.length; i++) if (D.points[i].id === id) return D.points[i]; return null; }
  function pools(kind) { var out = []; for (var k in D.pools) if (D.pools[k].kind === kind) out.push(D.pools[k]); out.sort(function (a, b) { return a.name < b.name ? -1 : 1; }); return out; }
  function count(type) { var n = 0; D.points.forEach(function (p) { if (p.type === type) n++; }); return n; }
  function uses(poolId) { var n = 0; D.points.forEach(function (p) { if (p.pool === poolId) n++; }); return n; }
  function findIn(list, id) { for (var i = 0; i < list.length; i++) if (list[i].id === id) return list[i]; return null; }
  function weaponName(c) { var w = findIn(M.weapons, c); return w ? w.name : c; }
  function entryName(e) {
    if (e.t === "res") { var r = findIn(M.res, e.id); return r ? r.name : e.id; }
    if (e.t === "att") { if (e.id === "*") return "N'importe lequel"; var a = findIn(M.atts, e.id); return a ? a.name : e.id; }
    if (e.t === "rock") { var k = findIn(M.rocks, e.id); return k ? k.name : e.id; }
    if (e.t === "item") { var it = findIn(M.items, e.id); return it ? it.name : e.id; }
    if (e.t === "weapon") return weaponName(e.id);
    if (e.t === "pool") { var p = D.pools[e.id]; return "Pool " + (p ? p.name : "?"); }
    return e.id;
  }
  function candidates(kind) {
    if (kind === "res") return M.res.map(function (r) { return { t: "res", id: r.id, name: r.name }; });
    if (kind === "rock") return M.rocks.map(function (r) { return { t: "rock", id: r.id, name: r.name }; });
    if (kind === "att") return [{ t: "att", id: "*", name: "N'importe lequel (autorisé)" }].concat(M.atts.map(function (a) { return { t: "att", id: a.id, name: a.name }; }));
    if (kind === "weapon") return M.weapons.map(function (w) { return { t: "weapon", id: w.id, name: w.name }; });
    if (kind === "item") {
      return M.items.map(function (i) { return { t: "item", id: i.id, name: i.name }; })
        .concat(pools("weapon").map(function (p) { return { t: "pool", id: p.id, name: "Pool " + p.name }; }))
        .concat(M.weapons.map(function (w) { return { t: "weapon", id: w.id, name: w.name }; }));
    }
    return [];
  }

  // ---------- settings of the next point, or of the selected point
  function current() { var p = point(U.sel); return p ? p : U.template; }
  function setField(k, v) {
    var s = {}; s[k] = v;
    var p = point(U.sel);
    if (p) act({ a: "update", id: p.id, settings: s }); else ui({ a: "template", settings: s });
  }

  var ddTitles = { weapon: "Choisir une arme", pool: "Choisir un pool", add: "Ajouter au pool", dmodel: "Apparence du marchand" };
  function dd(key, label, items) {
    return '<div class="dd"><button data-c="dd" data-k="' + key + '">' + esc(label) + ' ▾</button></div>';
  }
  var ddItems = {};

  function stepper(k, v, unit, step) {
    return '<div class="step"><button data-c="step" data-k="' + k + '" data-d="' + (-step) + '">−</button><b>' + esc(v) + (unit || "") +
      '</b><button data-c="step" data-k="' + k + '" data-d="' + step + '">+</button></div>';
  }

  function fieldsHTML(t, s) {
    var h = "";
    t.fields.forEach(function (f) {
      if (f === "hits") h += '<div class="f"><span>Coups pour casser</span>' + stepper("hits", s.hits || 4, "", 1) + '</div>';
      if (f === "respawn") {
        var round = s.mode === "round";
        h += '<div class="f"><span>Réapparition</span>' + (round ? '<b style="font:600 16px var(--fd)">Au prochain round</b>' : stepper("respawn", Math.max(5, s.respawn || 0), " s", 15)) + '</div>';
      }
      if (f === "mode") {
        h += '<div class="f"><span>Revient</span><div class="seg"><button data-c="mode" data-v="pickup" class="' + (s.mode !== "round" ? "on" : "") +
          '">Après ramassage</button><button data-c="mode" data-v="round" class="' + (s.mode === "round" ? "on" : "") + '">1 fois par round</button></div></div>';
      }
      if (f === "dname") h += '<div class="f"><span>Nom affiché</span><input class="dname" id="dname" maxlength="32" value="' + esc(s.dname || (M.dealer ? M.dealer.name : "")) + '" aria-label="Nom affiché"></div>';
      if (f === "dmodel" && M.dealer) {
        ddItems.dmodel = M.dealer.models.map(function (m) { return { name: m.name, v: m.id }; });
        var mn = M.dealer.models[0] ? M.dealer.models[0].name : "?";
        M.dealer.models.forEach(function (m) { if (m.id === s.dmodel) mn = m.name; });
        h += '<div class="f"><span>Apparence</span>' + dd("dmodel", mn, ddItems.dmodel) + '</div>';
      }
      if (f === "restock") {
        h += '<div class="f"><span>Stock remis</span><div class="seg">';
        [[0, "Chaque manche"], [5, "5 min"], [10, "10 min"], [20, "20 min"]].forEach(function (r) {
          h += '<button data-c="restock" data-v="' + r[0] + '" class="' + ((s.restock || 0) === r[0] ? "on" : "") + '">' + r[1] + '</button>';
        });
        h += '</div></div>';
      }
      if (f === "psize") {
        h += '<div class="f"><span>Taille</span><div class="seg">';
        [["small", "Petite"], ["medium", "Moyenne"], ["large", "Grande"]].forEach(function (r) {
          h += '<button data-c="psize" data-v="' + r[0] + '" class="' + ((s.psize || "medium") === r[0] ? "on" : "") + '">' + r[1] + '</button>';
        });
        h += '</div></div>';
      }
      if (f === "zone") {
        [["w", "Largeur"], ["d", "Épaisseur"], ["h", "Hauteur"]].forEach(function (r) {
          h += '<div class="f"><span>' + r[1] + '</span><div class="step"><button data-c="zsize" data-k="' + r[0] + '" data-d="-16">−</button><input class="price" id="zsize-' + r[0] + '" value="' + s[r[0]] +
            '" aria-label="' + r[1] + '"><button data-c="zsize" data-k="' + r[0] + '" data-d="16">+</button></div></div>';
        });
        var zp = point(U.sel);
        if (zp) h += '<div class="f"><span>Niveau du haut</span>' + stepper("zup", Math.floor(zp.pos.z) + zp.h, "", 2) + '</div>';
        if (zp) h += '<div class="f"><span>Rotation</span>' + stepper("zrot", Math.round(zp.ang.y), "°", 15) + '</div>';
        h += '<div class="f"><span style="font-size:13px;line-height:1.4">En unités : un joueur fait 32 de large et 72 de haut. Prends une hauteur qui va jusqu\'au plafond, sinon un gardien peut sauter par-dessus. Pour boucher un trou : couvre-le et mets le haut de la boîte au niveau du sol, le gardien marche dessus.</span></div>';
      }
      if (f === "line") {
        h += '<div class="f"><span>Couleur</span><div class="seg">';
        [["blue", "Bleue"], ["red", "Rouge"]].forEach(function (r) {
          h += '<button data-c="lcolor" data-v="' + r[0] + '" class="' + ((s.lcolor || "blue") === r[0] ? "on" : "") + '">' + r[1] + '</button>';
        });
        h += '</div></div><div class="f"><span>Largeur</span>' + stepper("lw", s.lw || 8, "", 2) + '</div>';
        h += '<div class="f"><span style="font-size:13px;line-height:1.4">Clic gauche au départ, puis clic gauche à l\'arrivée. Clic droit annule la ligne en cours. Avec la grille, une ligne presque droite se met toute seule bien droite.</span></div>';
      }
      if (f === "note") {
        var np = point(U.sel);
        if (np) {
          h += '<textarea class="note" id="note" data-id="' + np.id + '" maxlength="' + NOTE_MAX + '" placeholder="Écris ta note ici" aria-label="Texte de la note">' + esc(np.note || "") + '</textarea>';
          h += '<div class="f"><span id="notecount">' + (np.note || "").length + ' / ' + NOTE_MAX + '</span><span class="meta">' + esc(np.by || "") + (np.at ? ' · ' + esc(np.at) : '') + '</span></div>';
          h += '<div class="f"><span style="font-size:13px;line-height:1.4">Entrée pour valider, Maj + Entrée pour aller à la ligne. Pense à sauvegarder la map ensuite.</span></div>';
        } else h += '<div class="f"><span style="line-height:1.4">Vise le sol ou un mur, clic gauche pour poser la note, puis écris directement.</span></div>';
      }
      if (f === "dealer" && M.dealer) {
        var dl = dealerList(s);
        h += '<div class="f" style="margin-top:6px"><span>Articles vendus</span><span class="meta">' + dl.length + ' / ' + M.dealer.items.length + (s.offer ? "" : " · par défaut") + '</span></div>';
        h += '<div class="dcol"><span>Prix</span><span class="s">Stock</span></div>';
        M.dealer.cats.forEach(function (c) {
          var its = M.dealer.items.filter(function (x) { return x.cat === c.id; });
          var on = its.filter(function (x) { return findIn(dl, x.id); }).length;
          h += '<div class="dcat"><span>' + esc(c.name) + ' <span class="meta">' + on + ' / ' + its.length + '</span></span><button data-c="dall" data-v="' + c.id + '">' + (on === its.length ? "Tout retirer" : "Tout cocher") + '</button></div>';
          its.forEach(function (x) {
            var e = findIn(dl, x.id);
            h += '<div class="dart' + (e ? " on" : "") + '"><button class="ck' + (e ? " on" : "") + '" data-c="don" data-v="' + x.id + '" title="' + esc(x.name) + '"><i>' + (e ? "✓" : "") + '</i>' + esc(x.name) + '</button>';
            if (e) {
              h += '<div class="ms"><button data-c="dprice" data-v="' + x.id + '" data-d="-50">−</button><input id="dprice-' + x.id + '" value="' + e.price + '" aria-label="Prix"><button data-c="dprice" data-v="' + x.id + '" data-d="50">+</button></div>';
              h += '<div class="ms"><button data-c="dstock" data-v="' + x.id + '" data-d="-1">−</button><b>' + (e.stock ? e.stock : "∞") + '</b><button data-c="dstock" data-v="' + x.id + '" data-d="1">+</button></div>';
            }
            h += '</div>';
          });
        });
        h += '<div class="f" style="margin-top:8px"><span class="meta">∞ = illimité</span>' + (s.offer ? '<button class="sm" data-c="ddef">Catalogue par défaut</button>' : '') + '</div>';
      }
      if (f === "teams") {
        var tm = s.teams || { prisoner: true, escaped: true, guard: true };
        h += '<div class="f"><span>Utilisable par</span></div><div class="seg teams">';
        ["prisoner", "escaped", "guard"].forEach(function (key) {
          h += '<button data-c="team" data-v="' + key + '" class="' + (tm[key] ? "on " : "") + key + '">' + esc(M.teams[key]) + '</button>';
        });
        h += '</div>';
      }
      if (f === "shop") {
        var list = shopList(s);
        h += '<div class="f" style="margin-top:6px"><span>Articles vendus</span><span class="meta">' + list.length + ' / ' + M.shop.length + '</span></div>';
        M.shop.forEach(function (prod) {
          var it = null; list.forEach(function (x) { if (x.id === prod.id) it = x; });
          h += '<div class="art' + (it ? " on" : "") + '"><button class="ck' + (it ? " on" : "") + '" data-c="shopon" data-v="' + prod.id + '"><i>' + (it ? "✓" : "") + '</i>' + esc(prod.name) + (prod.side === "guard" ? ' <span class="meta">gardiens</span>' : "") + '</button>';
          if (it) h += '<div class="step"><button data-c="price" data-v="' + prod.id + '" data-d="-10">−</button><input class="price" id="price-' + prod.id + '" value="' + it.price +
            '" aria-label="Prix"><button data-c="price" data-v="' + prod.id + '" data-d="10">+</button></div>';
          h += '</div>';
        });
      }
      if (f === "bench") {
        h += '<div class="f"><span>Type d\'établi</span><div class="seg"><button data-c="bench" data-v="legal" class="' + (s.bench !== "illegal" ? "on" : "") +
          '">Légal</button><button data-c="bench" data-v="illegal" class="' + (s.bench === "illegal" ? "on" : "") + '">Illégal</button></div></div>';
        var rl = recipeList(s);
        h += '<div class="f" style="margin-top:6px"><span>Craftable ici</span><span class="meta">' + rl.length + ' / ' + (M.recipes || []).length + (s.recipes ? "" : " · défaut du type") + '</span></div>';
        (M.recipes || []).forEach(function (r) {
          var on = rl.indexOf(r.id) >= 0;
          h += '<div class="art' + (on ? " on" : "") + '"><button class="ck' + (on ? " on" : "") + '" data-c="recon" data-v="' + r.id + '"><i>' + (on ? "✓" : "") + '</i>' + esc(r.name) +
            '</button><span class="meta">' + (r.available ? esc(r.kind || "") : "Bientôt disponible") + '</span></div>';
        });
        if (!rl.length) h += '<div class="f"><span class="meta" style="color:var(--warning)">Aucune recette : l\'établi sera vide</span></div>';
        h += '<div class="f" style="margin-top:6px"><button class="sm" data-c="recall">Tout cocher</button>' + (s.recipes ? '<button class="sm" data-c="recdef">Recettes du type</button>' : '') + '</div>';
      }
      if (f === "weapon") {
        ddItems.weapon = M.weapons.map(function (w) { return { name: w.name, v: w.id }; });
        h += '<div class="f"><span>Arme</span>' + dd("weapon", weaponName(s.weapon), ddItems.weapon) + '</div>';
      }
    });
    if (!point(U.sel) && t.id !== "att" && t.id !== "note") {
      h += '<div class="f"><span>Rotation du prochain point</span>' + stepper("rot", U.rot, "°", 15) + '</div>';
    }
    return h;
  }

  // Text being typed in a note: kept here until the field is left
  var NOTE_MAX = 300, noteDraft = null;
  function commitNote() {
    var d = noteDraft, p = d && point(d.id);
    noteDraft = null;
    if (!p || d.text === (p.note || "")) return;
    p.note = d.text; changes++; // shown at once, the server confirms
    act({ a: "update", id: p.id, settings: { note: d.text } });
  }
  function typingNote() { var a = document.activeElement; return a && a.id === "note" ? a : null; }

  // Recipes of a bench: s.recipes, or the default list of its type (craft_table/init.lua)
  function recipeList(s) {
    if (Array.isArray(s.recipes)) return s.recipes.slice();
    if (s.recipes && typeof s.recipes === "object") return [];
    return ((M.benches || {})[s.bench === "illegal" ? "illegal" : "legal"] || []).slice();
  }

  // Articles of a weapon dealer: s.offer, or the default catalogue (articles "on") when not set yet
  function dealerList(s) {
    if (s.offer) return s.offer.filter(function (x) { return findIn(M.dealer.items, x.id); }).map(function (x) { return { id: x.id, price: x.price, stock: x.stock || 0 }; });
    return M.dealer.items.filter(function (x) { return x.on; }).map(function (x) { return { id: x.id, price: x.price, stock: x.stock }; });
  }
  function setOffer(list) {
    var order = {}; M.dealer.items.forEach(function (x, i) { order[x.id] = i; });
    list.sort(function (a, b) { return order[a.id] - order[b.id]; });
    setField("offer", list);
  }
  function dealerEdit(id, fn) { var l = dealerList(current()); l.forEach(function (x) { if (x.id === id) fn(x); }); setOffer(l); }

  // Products of a machine: s.shop, or the whole catalogue at its prices when not set yet
  function shopList(s) {
    if (s.shop) return s.shop.map(function (x) { return { id: x.id, price: x.price }; });
    return M.shop.map(function (p) { return { id: p.id, price: p.price }; });
  }
  // Size of a guard zone. Same limits as ME.ZoneLimits (sh_mapedit.lua), checked again by the server
  function setZone(k, v) {
    var lim = { w: [16, 4096], d: [8, 4096], h: [16, 2048] }[k];
    v = Math.round(v);
    if (isNaN(v)) { safeRender(); return; }
    setField(k, Math.min(lim[1], Math.max(lim[0], v)));
  }
  function setPrice(id, price) {
    var list = shopList(current());
    list.forEach(function (x) { if (x.id === id) x.price = Math.max(0, Math.min(100000, Math.round(price) || 0)); });
    setField("shop", list);
  }

  function syncDraft(poolId) {
    var pool = D.pools[poolId];
    if (!pool) { draft = null; return; }
    if (draft && draft.id === poolId && draft.dirty) return;
    draft = { id: poolId, name: pool.name, kind: pool.kind, entries: pool.entries.map(function (e) { return { t: e.t, id: e.id, w: e.w }; }), dirty: false };
  }

  function poolHTML(t, s) {
    if (!t.pool) return "";
    var list = pools(t.pool);
    ddItems.pool = list.map(function (p) { return { name: p.name, v: p.id }; });
    syncDraft(s.pool);
    var h = '<div class="pool"><div class="ph"><span class="lbl">Tirage</span>' + dd("pool", D.pools[s.pool] ? D.pools[s.pool].name : "Choisir un pool", ddItems.pool) + '</div>';
    if (!draft) return h + '</div>';
    var total = 0; draft.entries.forEach(function (e) { total += e.w; });
    h += '<input class="pname" id="pname" maxlength="32" value="' + esc(draft.name) + '" aria-label="Nom du pool">';
    draft.entries.forEach(function (e, i) {
      var pc = total > 0 ? Math.round(e.w / total * 100) : 0;
      h += '<div class="en"><span class="nm" title="' + esc(entryName(e)) + '">' + esc(entryName(e)) + '</span><span class="bar"><i style="width:' + pc + '%"></i></span><span class="pc">' + pc +
        ' %</span><button data-c="w" data-i="' + i + '" data-d="-1">−</button><button data-c="w" data-i="' + i + '" data-d="1">+</button><button data-c="rm" data-i="' + i + '" aria-label="Retirer">✕</button></div>';
    });
    ddItems.add = candidates(t.pool).map(function (c) { return { name: c.name, v: c }; });
    h += '<div class="prow">' + dd("add", "+ Ajouter", ddItems.add) + '</div>';
    h += '<div class="prow"><button data-c="psave"' + (draft.dirty ? ' class="pri"' : '') + '>Enregistrer</button><button data-c="pnew">Nouveau</button><button data-c="pdel" class="red">Suppr.</button></div>';
    return h + '</div>';
  }

  // ---------- panels
  function renderTop() {
    $("top").innerHTML = '<span class="badge">MODE ÉDITION</span><span class="map">' + esc(M.map) + '</span><span class="meta">' + D.points.length + ' points' +
      (changes > 0 ? ' · <b>' + changes + ' changement' + (changes > 1 ? "s" : "") + ' non sauvegardé' + (changes > 1 ? "s" : "") + '</b>' : ' · tout est sauvegardé') + '</span>' +
      '<span class="tb">' + (U.mode === "intro" ? '' : '<button data-c="list">Liste</button>') + '<button data-c="undo"' + (undo ? "" : " disabled") + '>Annuler</button>' +
      (U.mode === "intro" ? '' : '<button data-c="test">Faire apparaître pour tester</button>') + '<button data-c="save" class="pri"' + (changes ? "" : " disabled") + '>Sauvegarder</button>' +
      '<button data-c="quit" aria-label="Quitter le mode édition" style="width:38px;padding:0">✕</button></span>';
  }

  function tabsHTML() {
    return '<div class="tabs"><button data-c="view" data-v="points" class="' + (U.mode !== "intro" ? "on" : "") + '">Points</button>' +
      '<button data-c="view" data-v="intro" class="' + (U.mode === "intro" ? "on" : "") + '">Caméra d\'intro</button></div>';
  }

  function totalTime() {
    var t = 0; shots().forEach(function (sh) { if (keysOf(sh).length >= 2) t += sh.dur || IC().defaultDur; }); return Math.round(t);
  }

  function renderLeftIntro() {
    var list = shots();
    var h = tabsHTML() + '<div class="hd"><h1>Caméra d\'intro</h1><p>Tourne en boucle derrière le menu d\'accueil. Chaque plan suit une courbe passant par ses clés. Vole jusqu\'à un endroit, regarde, clic gauche : ta vue devient une clé.</p></div>';
    h += '<div class="shots">';
    list.forEach(function (sh, i) {
      var n = keysOf(sh).length;
      h += '<div class="sh' + (U.shot === sh.id ? " on" : "") + '" data-c="shotsel" data-v="' + esc(sh.id) + '"><span class="i">' + (i + 1) + '</span><span class="t"><b>' + esc(sh.name) + '</b>' +
        '<span class="' + (n < 2 ? "warn" : "") + '">' + n + ' clé' + (n > 1 ? "s" : "") + ' · ' + (sh.dur || IC().defaultDur) + ' s' + (n < 2 ? " · pas encore joué" : "") + '</span></span>' +
        '<button data-c="shotup" data-v="' + esc(sh.id) + '"' + (i === 0 ? " disabled" : "") + ' aria-label="Monter">▲</button>' +
        '<button data-c="shotdown" data-v="' + esc(sh.id) + '"' + (i === list.length - 1 ? " disabled" : "") + ' aria-label="Descendre">▼</button></div>';
    });
    if (!list.length) h += '<div class="sec" style="border:0"><span class="meta">Aucun plan. « Nouveau plan » part de ta vue actuelle.</span></div>';
    h += '</div>';
    h += '<div class="sec" style="display:flex;flex-direction:column;gap:8px"><button data-c="shotnew"' + (list.length >= IC().maxShots ? " disabled" : "") + '>+ Nouveau plan (depuis ma vue)</button>' +
      '<button data-c="prevall"' + (totalTime() ? "" : " disabled") + '>Tout prévisualiser · ' + totalTime() + ' s</button></div>';
    var o = U.opts || {};
    h += '<div class="opts" style="margin-top:0"><button class="ck' + (o.xray ? " on" : "") + '" data-c="opt" data-v="xray"><i>' + (o.xray ? "✓" : "") + '</i>Voir les courbes à travers les murs</button></div>';
    $("left").innerHTML = h;
  }

  function renderRightIntro() {
    var sh = shot(U.shot), h;
    if (!sh) {
      h = '<div class="insp" style="--c:var(--warning)"><div class="lbl">Caméra d\'intro</div><h2>Aucun plan choisi</h2><p>Choisis un plan dans la liste, ou clic droit sur une caméra dans la map. Un plan se joue s\'il a au moins 2 clés.</p></div>';
      h += '<div class="scroll"></div><div class="foot"><div class="lbl">Astuce</div><div class="xy" style="margin-top:6px">Les plans sont joués dans l\'ordre de la liste, avec un fondu au noir entre deux plans.</div></div>';
      $("right").innerHTML = h; return;
    }
    var keys = keysOf(sh), c = IC();
    h = '<div class="insp" style="--c:var(--warning)"><div class="lbl">Plan ' + (shots().indexOf(sh) + 1) + ' / ' + shots().length + '</div><h2>' + esc(sh.name) + '</h2><p>' +
      (keys.length < 2 ? "Ajoute au moins 2 clés pour que ce plan soit joué." : keys.length + " clés · la caméra va à vitesse constante d'une clé à l'autre.") + '</p></div>';
    h += '<div class="scroll"><div class="fields">';
    h += '<div class="f"><span>Nom affiché</span><input class="sname" id="sname" maxlength="40" value="' + esc(sh.name) + '" aria-label="Nom du plan"></div>';
    h += '<div class="f"><span>Durée</span>' + stepper("sdur", sh.dur || c.defaultDur, " s", 1) + '</div>';
    h += '<div class="f"><span>Champ de vision</span>' + stepper("sfov", sh.fov || c.defaultFov, "°", 5) + '</div>';
    h += '<div class="f"><span>Mouvement</span><div class="seg"><button data-c="sease" data-v="smooth" class="' + (sh.ease !== "linear" ? "on" : "") +
      '">Doux</button><button data-c="sease" data-v="linear" class="' + (sh.ease === "linear" ? "on" : "") + '">Constant</button></div></div>';
    h += '</div><div class="pool"><div class="ph"><span class="lbl">Clés · ' + keys.length + ' / ' + c.maxKeys + '</span></div>';
    keys.forEach(function (k, i) {
      var n = i + 1;
      h += '<div class="krow' + (U.key === n ? " on" : "") + '" data-c="keysel" data-v="' + n + '"><span class="kn">Clé ' + n + '</span><span class="kx">' +
        Math.round(k.pos.x) + ' ' + Math.round(k.pos.y) + ' ' + Math.round(k.pos.z) + '</span>' +
        '<button data-c="keytp" data-v="' + n + '">Y aller</button><button data-c="keyset" data-v="' + n + '" title="Remplacer par ta vue actuelle">Ma vue</button>' +
        '<button class="red" data-c="keydel" data-v="' + n + '" aria-label="Supprimer la clé">✕</button></div>';
    });
    if (!keys.length) h += '<span class="meta">Aucune clé. Clic gauche pour ajouter ta vue.</span>';
    h += '</div></div>';
    h += '<div class="foot"><div class="lbl">' + (U.key ? "Clic gauche : nouvelle clé après la clé " + U.key : "Clic gauche : nouvelle clé à la fin") + '</div><div class="row">' +
      '<button data-c="keyadd" class="pri"' + (keys.length >= c.maxKeys ? " disabled" : "") + '>+ Ma vue</button><button data-c="prevshot"' + (keys.length < 2 ? " disabled" : "") + '>Prévisualiser</button>' +
      '<button data-c="shotdel" class="red">Suppr. plan</button></div></div>';
    $("right").innerHTML = h;
  }

  function renderHints() {
    var k = function (key, txt) { return '<span><span class="key">' + key + '</span>' + txt + '</span>'; };
    $("hints").innerHTML = U.mode === "intro"
      ? k("Clic G", "Ajouter ma vue") + k("Clic D", "Choisir une caméra") + k("Suppr", "Supprimer la clé") + k("C", "maintenu : souris sur les menus") + k("Ctrl Z", "Annuler")
      : k("Clic G", "Placer") + k("Clic D", "Sélectionner") + k("R", "Tourner") + k("Molette", "Hauteur") + k("Suppr", "Supprimer") + k("C", "maintenu : souris sur les menus") + k("Ctrl Z", "Annuler");
  }

  function renderLeft() {
    if (U.mode === "intro") { renderLeftIntro(); return; }
    var h = tabsHTML() + '<div class="hd"><h1>Placer</h1><p>Choisis un type (touches 1 à 9 et 0), vise, clic gauche.</p></div><div class="cats">';
    M.types.forEach(function (t, i) {
      var hid = U.hidden && U.hidden[t.id];
      h += '<button class="cat' + (U.cur === t.id ? " on" : "") + '" data-c="type" data-v="' + t.id + '"><span class="k">' + (i < 10 ? (i + 1) % 10 : "") + '</span><span class="dot" style="background:' + t.color +
        '"></span><span class="n">' + esc(t.name) + '</span><span class="c">' + count(t.id) + '</span><span class="eye' + (hid ? " off" : "") + '" data-c="hide" data-v="' + t.id + '">' + (hid ? "caché" : "vu") + '</span></button>';
    });
    h += '</div>';
    var t = T(U.cur);
    if (t.pool) {
      var s = current();
      h += '<div class="sec"><span class="lbl">Pools · ' + esc(t.name) + '</span><div class="pools">';
      pools(t.pool).forEach(function (p) {
        h += '<button class="pl' + (s.pool === p.id ? " on" : "") + '" data-c="usepool" data-v="' + p.id + '">' + esc(p.name) + '<span>' + uses(p.id) + ' point' + (uses(p.id) > 1 ? "s" : "") + '</span></button>';
      });
      h += '</div></div>';
    }
    var o = U.opts || {};
    h += '<div class="opts">' +
      '<button class="ck' + (o.grid ? " on" : "") + '" data-c="opt" data-v="grid"><i>' + (o.grid ? "✓" : "") + '</i>Coller à la grille (8 unités)</button>' +
      '<button class="ck' + (o.xray ? " on" : "") + '" data-c="opt" data-v="xray"><i>' + (o.xray ? "✓" : "") + '</i>Voir les points à travers les murs</button>' +
      '<button class="ck' + (o.only ? " on" : "") + '" data-c="opt" data-v="only"><i>' + (o.only ? "✓" : "") + '</i>Masquer les points d\'autres types</button></div>';
    $("left").innerHTML = h;
  }

  function renderRight() {
    var ta = typingNote();
    if (ta && U.mode !== "intro" && +ta.getAttribute("data-id") === U.sel) return; // never rebuild the text being typed
    commitNote();
    if (U.mode === "intro") { renderRightIntro(); return; }
    var p = point(U.sel), t = T(p ? p.type : U.cur), s = current();
    ddItems = {};
    var h = '<div class="insp" style="--c:' + t.color + '"><div class="lbl">' + (p ? "Point sélectionné #" + p.id : "Réglages du prochain point") + '</div><h2>' + esc(p ? t.one : t.name) + '</h2><p>' + esc(t.desc) + '</p></div>';
    h += '<div class="scroll" style="--c:' + t.color + '"><div class="fields">' + fieldsHTML(t, s) + '</div>' + poolHTML(t, s) + '</div>';
    if (p) {
      h += '<div class="foot"><div class="lbl">' + (U.move ? (p.type === "line" ? "Clic gauche au départ, puis à l\'arrivée" : "Vise le nouvel endroit, clic gauche") : "Point sélectionné") + '</div><div class="t">#' + p.id + ' · ' + esc(t.one) + (DIST[p.id] != null ? ' · ' + DIST[p.id] + ' m' : '') +
        '</div><div class="xy">x ' + p.pos.x.toFixed(1) + ' · y ' + p.pos.y.toFixed(1) + ' · z ' + p.pos.z.toFixed(1) + '</div><div class="row">' +
        '<button data-c="move"' + (U.move ? ' class="pri"' : '') + '>' + (p.type === "line" ? "Refaire" : "Déplacer") + '</button><button data-c="tp">Y aller</button><button data-c="dup">Dupliquer</button><button data-c="del" class="red">Suppr.</button></div></div>';
    } else {
      h += '<div class="foot"><div class="lbl">Clic droit sur un point pour le modifier</div><div class="xy" style="margin-top:6px">Hauteur ajoutée : ' + U.height + ' · molette pour changer</div></div>';
    }
    $("right").innerHTML = h;
  }

  function renderModal() {
    var m = $("modal");
    if (!modal) { m.className = "hidden"; m.innerHTML = ""; return; }
    m.className = "";
    if (modal === "quit") {
      m.innerHTML = '<div class="box cf"><h1>Quitter le mode édition ?</h1><p>' + changes + ' changement' + (changes > 1 ? "s" : "") + ' non sauvegardé' + (changes > 1 ? "s" : "") +
        '. Sans sauvegarde, la map garde son ancienne version.</p><div class="row"><button data-c="close">Rester</button><button data-c="quitdiscard" class="red">Quitter sans sauvegarder</button><button data-c="quitsave" class="pri">Sauvegarder et quitter</button></div></div>';
      return;
    }
    if (modal === "pick") {
      var items = ddItems[pickKey] || [], q = pickSearch.toLowerCase();
      var hp = '<div class="box pk"' + boxStyle() + '><div class="bh"><h1>' + esc(ddTitles[pickKey] || "Choisir") + '</h1><button data-c="close" style="margin-left:auto;width:38px;padding:0" aria-label="Fermer">✕</button></div>' +
        '<div class="filters"><input class="search" id="psearch" placeholder="Rechercher" value="' + esc(pickSearch) + '" aria-label="Rechercher"><span class="meta">' + items.length + ' choix</span></div><div class="grid">';
      items.forEach(function (it, i) {
        if (q && it.name.toLowerCase().indexOf(q) < 0) return;
        hp += '<button data-c="ddpick" data-k="' + pickKey + '" data-i="' + i + '" title="' + esc(it.name) + '">' + esc(it.name) + '</button>';
      });
      m.innerHTML = hp + '</div></div>';
      return;
    }
    var rows = D.points.slice().filter(function (p) {
      if (listType && p.type !== listType) return false;
      if (!listSearch) return true;
      var txt = (T(p.type).one + " #" + p.id + " " + (p.pool && D.pools[p.pool] ? D.pools[p.pool].name : "") + " " + (p.weapon ? weaponName(p.weapon) : "") + " " + (p.note || "")).toLowerCase();
      return txt.indexOf(listSearch.toLowerCase()) >= 0;
    });
    rows.sort(function (a, b) { return (DIST[a.id] || 0) - (DIST[b.id] || 0); });
    var h = '<div class="box"' + boxStyle("width:1240px;height:860px;max-height:960px;max-width:94%") + '><div class="bh"><h1>Points de la map</h1><span class="meta">' + D.points.length + ' points · data/jailbreak/mapedit/' + esc(M.map) +
      '.json</span><button data-c="close" style="margin-left:auto;width:38px;padding:0" aria-label="Fermer">✕</button></div>';
    h += '<div class="filters"><input class="search" id="search" placeholder="Rechercher" value="' + esc(listSearch) + '" aria-label="Rechercher"><button class="chip' + (listType ? "" : " on") + '" data-c="ltype" data-v="">Tous ' + D.points.length + '</button>';
    M.types.forEach(function (t) { h += '<button class="chip' + (listType === t.id ? " on" : "") + '" data-c="ltype" data-v="' + t.id + '"><span class="dot" style="background:' + t.color + '"></span>' + esc(t.name) + ' ' + count(t.id) + '</button>'; });
    h += '</div><div style="flex:1;overflow:auto"><table><thead><tr><th>#</th><th>Type</th><th>Contenu</th><th>Réapparition</th><th>Position</th><th style="text-align:right">Distance</th><th></th></tr></thead><tbody>';
    var open = !!(listType || listSearch); // a filter or a search shows its rows right away
    M.types.forEach(function (gt) {
      var group = rows.filter(function (p) { return p.type === gt.id; });
      if (!group.length) return;
      var shown = open || unfolded[gt.id];
      h += '<tr class="grp" data-c="fold" data-v="' + gt.id + '"><td colspan="7"><span class="dot" style="background:' + gt.color + '"></span>' + esc(gt.name) +
        '<span class="cnt">' + group.length + '</span><span class="chev">' + (shown ? "▲ replier" : "▼ déplier") + '</span></td></tr>';
      if (shown) group.forEach(row);
    });
    function row(p) {
      var t = T(p.type);
      var what = p.type === "note" ? p.note || "Note vide" : p.type === "line" ? (p.lcolor === "red" ? "Rouge" : "Bleue") + ", largeur " + p.lw : p.type === "gzone" ? "Mur gardiens " + p.w + " x " + p.d + " x " + p.h : p.type === "shelf" ? "Caisse" : p.type === "dock" ? "Quai de livraison" : p.type === "vip" ? "Cadeaux et kills, en coins" : p.type === "voter" ? "Vote Top-Serveurs" : p.type === "poster" ? "Affiche " + (p.psize === "small" ? "petite" : p.psize === "large" ? "grande" : "moyenne") : p.type === "dealer" ? (p.dname || M.dealer.name) + ", " + dealerList(p).length + " articles" : p.type === "wfix" ? weaponName(p.weapon) + (p.wall ? " · mur" : "") : p.type === "vend" ? shopList(p).length + " articles" : p.type === "bench" ? "Établi " + (p.bench === "illegal" ? "illégal" : "légal") + ", " + recipeList(p).length + " recettes" : "Pool " + (D.pools[p.pool] ? D.pools[p.pool].name : "?") + (p.wall ? " · mur" : "");
      var re = (p.type === "vend" || p.type === "vip" || p.type === "voter" || p.type === "bench" || p.type === "dock" || p.type === "dealer" || p.type === "poster" || p.type === "gzone" || p.type === "line" || p.type === "note") ? "Fixe" : p.mode === "round" ? "1 fois par round" : Math.max(5, p.respawn || 0) + " s";
      h += '<tr class="' + (p.id === U.sel ? "sel" : "") + '"><td class="m">' + p.id + '</td><td class="ty"><span class="dot" style="background:' + t.color + '"></span>' + esc(t.one) + '</td><td>' + esc(what) + '</td><td class="m">' + re +
        '</td><td class="m">' + Math.round(p.pos.x) + ' ' + Math.round(p.pos.y) + ' ' + Math.round(p.pos.z) + '</td><td class="r">' + (DIST[p.id] != null ? DIST[p.id] + " m" : "") +
        '</td><td class="r"><button class="sm" data-c="ltp" data-v="' + p.id + '">Y aller</button><button class="sm" data-c="lsel" data-v="' + p.id + '">Modifier</button><button class="sm red" data-c="ldel" data-v="' + p.id + '">Suppr.</button></td></tr>';
    }
    if (!rows.length) h += '<tr><td colspan="7" class="m" style="text-align:center">Aucun point</td></tr>';
    h += '</tbody></table></div></div>';
    m.innerHTML = h;
  }

  function render() {
    if (!D || !M) return;
    renderTop(); renderLeft(); renderRight(); renderModal(); renderHints();
    var nc = document.querySelector(".nocur");
    if (!cursor && !modal) { if (!nc) { nc = document.createElement("div"); nc.className = "nocur"; nc.textContent = "Maintiens C pour cliquer dans les menus"; $("root").appendChild(nc); } }
    else if (nc) nc.remove();
  }

  // Keeps typing in a field from being reset by a render
  function focusedId() { var a = document.activeElement; return a && a.id && a.id !== "note" ? { id: a.id, s: a.selectionStart } : null; }
  // Scrolled lists keep their position: render() rebuilds them (every second while a point is selected)
  var SCROLLERS = [".cats", ".scroll", ".pools", ".shots", ".pk .grid", "#modal .box > div[style*='overflow']"];
  function scrollState() { return SCROLLERS.map(function (sel) { var el = document.querySelector(sel); return el ? el.scrollTop : 0; }); }
  function restoreScroll(st) { SCROLLERS.forEach(function (sel, i) { var el = document.querySelector(sel); if (el && st[i]) el.scrollTop = st[i]; }); }
  // Not between the press and the release of a click: the button under the mouse would be replaced and the click lost
  var mouseDown = false, renderLater = false, unlockLater = false;
  function unlock() {
    if (mouseDown) { unlockLater = true; return; }
    var a = document.activeElement;
    if (!modal && !(a && (a.tagName === "INPUT" || a.tagName === "TEXTAREA"))) jb.lock(false);
  }
  document.addEventListener("mousedown", function () { mouseDown = true; }, true);
  document.addEventListener("mouseup", function () { setTimeout(released, 0); }, true); // after the click event
  function released() {
    mouseDown = false;
    if (unlockLater) { unlockLater = false; unlock(); }
    if (renderLater) safeRender();
  }
  function safeRender() {
    if (mouseDown) { renderLater = true; return; }
    renderLater = false;
    var f = focusedId(), sc = scrollState();
    render();
    restoreScroll(sc);
    if (f) { var el = $(f.id); if (el) { el.focus(); try { el.setSelectionRange(f.s, f.s); } catch (e) {} } }
  }

  var toastTimer = null;
  function toast(text) {
    var t = $("toast");
    t.textContent = text; t.className = "";
    clearTimeout(toastTimer);
    toastTimer = setTimeout(function () { t.className = "hidden"; }, 2600);
  }

  function setModal(m) { if (m !== modal) { dragX = 0; dragY = 0; } modal = m; jb.lock(!!m); safeRender(); }
  var unfolded = {}, pickKey = null, pickSearch = "", dragX = 0, dragY = 0, drag = null;
  function boxStyle(extra) { return ' style="' + (extra || "") + ';transform:translate(' + dragX + 'px,' + dragY + 'px)"'; }
  // Drag a window by its title bar. Mouse coordinates ignore the page zoom: divide by it.
  function zoom() { return parseFloat(document.body.style.zoom) || 1; }
  document.addEventListener("mousedown", function (ev) {
    var bh = ev.target.closest(".bh");
    if (!bh || ev.target.closest("button")) return;
    drag = { x: ev.clientX, y: ev.clientY, dx: dragX, dy: dragY };
    ev.preventDefault();
  });
  document.addEventListener("mousemove", function (ev) {
    if (!drag) return;
    dragX = drag.dx + (ev.clientX - drag.x) / zoom(); dragY = drag.dy + (ev.clientY - drag.y) / zoom();
    var b = document.querySelector("#modal .box"); if (b) b.style.transform = "translate(" + dragX + "px," + dragY + "px)";
  });
  document.addEventListener("mouseup", function () { drag = null; });

  // ---------- events
  document.addEventListener("click", function (ev) {
    var el = ev.target.closest("[data-c]");
    if (!el) { if (openDD) { openDD = null; safeRender(); } return; }
    var c = el.getAttribute("data-c"), v = el.getAttribute("data-v"), k = el.getAttribute("data-k");
    var s = current(), p = point(U.sel);
    ev.stopPropagation();
    if (c !== "dd" && c !== "ddpick") openDD = null;
    switch (c) {
      case "dd": pickKey = k; pickSearch = ""; setModal("pick"); return;
      case "fold": unfolded[v] = !unfolded[v]; break;
      case "ddpick": {
        var it = ddItems[k] && ddItems[k][+el.getAttribute("data-i")];
        openDD = null;
        modal = null; jb.lock(false);
        if (!it) break;
        if (k === "weapon") setField("weapon", it.v);
        else if (k === "dmodel") setField("dmodel", it.v);
        else if (k === "pool") { draft = null; setField("pool", it.v); }
        else if (k === "add" && draft) {
          var e = it.v, found = false;
          draft.entries.forEach(function (x) { if (x.t === e.t && x.id === e.id) { x.w += 5; found = true; } });
          if (!found) draft.entries.push({ t: e.t, id: e.id, w: 10 });
          draft.dirty = true;
        }
        break;
      }
      case "type": ui({ a: "type", id: v }); return;
      case "view": ui({ a: "mode", v: v }); return; // tabs; "mode" is the respawn setting of a point
      case "shotsel": ui({ a: "shotsel", id: v }); return;
      case "shotup": act({ a: "intro_shot_order", id: v, d: -1 }); return;
      case "shotdown": act({ a: "intro_shot_order", id: v, d: 1 }); return;
      case "shotnew": ui({ a: "shotnew" }); return;
      case "shotdel": if (U.shot) act({ a: "intro_shot_delete", id: U.shot }); return;
      case "prevall": ui({ a: "preview", all: true }); return;
      case "prevshot": ui({ a: "preview", id: U.shot }); return;
      case "keysel": ui({ a: "keysel", i: +v }); return;
      case "keyadd": ui({ a: "keyadd" }); return;
      case "keyset": ui({ a: "keyset", i: +v }); return;
      case "keytp": if (U.shot) act({ a: "intro_tp", shot: U.shot, i: +v }); ui({ a: "keysel", i: +v }); return;
      case "keydel": if (U.shot) act({ a: "intro_key_delete", shot: U.shot, i: +v }); return;
      case "sease": if (U.shot) act({ a: "intro_shot_update", id: U.shot, settings: { ease: v } }); return;
      case "hide": ui({ a: "hide", id: v }); return;
      case "opt": ui({ a: "opt", k: v, v: !(U.opts && U.opts[v]) }); return;
      case "usepool": draft = null; setField("pool", v); return;
      case "step": {
        var d = +el.getAttribute("data-d");
        if (k === "zup") { if (p) act({ a: "update", id: p.id, up: d }); return; }
        if (k === "zrot") { if (p) act({ a: "update", id: p.id, ang: { p: 0, y: (Math.round(p.ang.y) + d + 360) % 360, r: 0 } }); return; }
        if (k === "rot") { ui({ a: "rot", d: d }); return; }
        if (k === "sdur" || k === "sfov") {
          var sh = shot(U.shot), ic = IC();
          if (!sh) return;
          if (k === "sdur") act({ a: "intro_shot_update", id: sh.id, settings: { dur: Math.min(ic.maxDur, Math.max(ic.minDur, Math.round((sh.dur || ic.defaultDur) + d))) } });
          else act({ a: "intro_shot_update", id: sh.id, settings: { fov: Math.min(ic.maxFov, Math.max(ic.minFov, (sh.fov || ic.defaultFov) + d)) } });
          return;
        }
        var cur = k === "respawn" ? Math.max(5, s.respawn || 0) : (s[k] == null ? 1 : s[k]);
        var lim = { hits: [1, 50], respawn: [5, 3600], lw: [2, 64] }[k];
        setField(k, Math.min(lim[1], Math.max(lim[0], cur + d)));
        return;
      }
      case "mode": setField("mode", v); return;
      case "bench": setField("bench", v); return;
      case "zsize": setZone(k, s[k] + (+el.getAttribute("data-d"))); return;
      case "psize": setField("psize", v); return;
      case "lcolor": setField("lcolor", v); return;
      case "restock": setField("restock", +v); return;
      case "don": {
        var dl = dealerList(s), di = -1;
        dl.forEach(function (x, i) { if (x.id === v) di = i; });
        if (di >= 0) dl.splice(di, 1);
        else M.dealer.items.forEach(function (x) { if (x.id === v) dl.push({ id: v, price: x.price, stock: x.stock }); });
        setOffer(dl); return;
      }
      case "dall": {
        var dl2 = dealerList(s), its = M.dealer.items.filter(function (x) { return x.cat === v; });
        var all = its.every(function (x) { return findIn(dl2, x.id); });
        dl2 = dl2.filter(function (x) { return !its.some(function (y) { return y.id === x.id; }); });
        if (!all) its.forEach(function (x) { dl2.push({ id: x.id, price: x.price, stock: x.stock }); });
        setOffer(dl2); return;
      }
      case "dprice": { var dd1 = +el.getAttribute("data-d"); dealerEdit(v, function (x) { x.price = Math.max(0, x.price + dd1); }); return; }
      case "dstock": { var dd2 = +el.getAttribute("data-d"); dealerEdit(v, function (x) { x.stock = Math.max(0, Math.min(99, (x.stock || 0) + dd2)); }); return; }
      case "ddef": setField("offer", false); return;
      case "recon": {
        var rl = recipeList(s), ri = rl.indexOf(v);
        if (ri >= 0) rl.splice(ri, 1); else rl.push(v);
        setField("recipes", rl); return;
      }
      case "recall": setField("recipes", (M.recipes || []).map(function (r) { return r.id; })); return;
      case "recdef": setField("recipes", false); return;
      case "team": {
        var tm = Object.assign({ prisoner: true, escaped: true, guard: true }, s.teams ? { prisoner: false, escaped: false, guard: false } : {}, s.teams || {});
        tm[v] = !tm[v];
        if (!tm.prisoner && !tm.escaped && !tm.guard) { toast("Il faut au moins un rôle"); return; }
        setField("teams", tm); return;
      }
      case "shopon": {
        var list = shopList(s), idx = -1;
        list.forEach(function (x, i) { if (x.id === v) idx = i; });
        if (idx >= 0) list.splice(idx, 1);
        else M.shop.forEach(function (prod) { if (prod.id === v) list.push({ id: v, price: prod.price }); });
        setField("shop", list); return;
      }
      case "price": {
        var cur = 0; shopList(s).forEach(function (x) { if (x.id === v) cur = x.price; });
        setPrice(v, cur + (+el.getAttribute("data-d"))); return;
      }
      case "w": draft.entries[+el.getAttribute("data-i")].w = Math.max(1, draft.entries[+el.getAttribute("data-i")].w + (+el.getAttribute("data-d")) * 5); draft.dirty = true; break;
      case "rm": draft.entries.splice(+el.getAttribute("data-i"), 1); draft.dirty = true; break;
      case "psave": if (draft) { act({ a: "pool_save", id: draft.id, name: draft.name, kind: draft.kind, entries: draft.entries }); draft.dirty = false; } return;
      case "pnew": if (draft) { act({ a: "pool_save", name: draft.name + " (2)", kind: draft.kind, entries: draft.entries }); draft.dirty = false; } return;
      case "pdel": if (draft) act({ a: "pool_delete", id: draft.id }); return;
      case "list": setModal("list"); return;
      case "close": setModal(null); return;
      case "undo": act({ a: "undo" }); return;
      case "test": act({ a: "test" }); return;
      case "save": act({ a: "save" }); return;
      case "quit": if (changes > 0) setModal("quit"); else act({ a: "quit" }); return;
      case "quitsave": act({ a: "save", quit: true }); return;
      case "quitdiscard": act({ a: "discard", quit: true }); return;
      case "move": ui({ a: "move", on: !U.move }); return;
      case "tp": if (p) act({ a: "tp", id: p.id }); return;
      case "dup": if (p) act({ a: "dup", id: p.id }); return;
      case "del": if (p) act({ a: "delete", id: p.id }); return;
      case "ltype": listType = v; break;
      case "ltp": act({ a: "tp", id: +v }); return;
      case "lsel": ui({ a: "select", id: +v }); setModal(null); return;
      case "ldel": act({ a: "delete", id: +v }); return;
    }
    safeRender();
  }, true);

  document.addEventListener("input", function (ev) {
    if (ev.target.id === "pname" && draft) { draft.name = ev.target.value; draft.dirty = true; var b = document.querySelector('[data-c="psave"]'); if (b) b.className = "pri"; }
    if (ev.target.id === "note") { noteDraft = { id: +ev.target.getAttribute("data-id"), text: ev.target.value }; $("notecount").textContent = ev.target.value.length + " / " + NOTE_MAX; }
    if (ev.target.id === "search") { listSearch = ev.target.value; safeRender(); }
    if (ev.target.id === "psearch") { pickSearch = ev.target.value; safeRender(); }
  });
  document.addEventListener("change", function (ev) {
    var id = ev.target.id || "";
    if (id.indexOf("price-") === 0) setPrice(id.substring(6), parseInt(ev.target.value, 10));
    if (id.indexOf("dprice-") === 0) { var pv = Math.max(0, Math.min(1000000, parseInt(ev.target.value, 10) || 0)); dealerEdit(id.substring(7), function (x) { x.price = pv; }); }
    if (id.indexOf("zsize-") === 0) setZone(id.substring(6), parseInt(ev.target.value, 10));
    if (id === "dname") setField("dname", ev.target.value);
    if (id === "sname" && U.shot) act({ a: "intro_shot_update", id: U.shot, settings: { name: ev.target.value } });
  });
  document.addEventListener("focusin", function (ev) { if (ev.target.tagName === "INPUT" || ev.target.id === "note") jb.lock(true); });
  document.addEventListener("focusout", function (ev) {
    if (ev.target.id === "note") { commitNote(); setTimeout(unlock, 0); }
    else if (ev.target.tagName === "INPUT" && !modal) { if (mouseDown) unlockLater = true; else jb.lock(false); }
  });
  document.addEventListener("keydown", function (ev) {
    if (ev.keyCode === 27) { // Escape
      if (document.activeElement && (document.activeElement.tagName === "INPUT" || typingNote())) document.activeElement.blur();
      else if (modal) setModal(null);
      jb.lock(!!modal);
    }
    if (ev.keyCode === 13 && !ev.shiftKey && typingNote()) { ev.preventDefault(); typingNote().blur(); return; }
    if (ev.keyCode === 13 && document.activeElement && document.activeElement.tagName === "INPUT") document.activeElement.blur();
  });

  JB.on("state", function (st) {
    if (st.meta) M = st.meta;
    D = st.data; U = st.ui || U; changes = st.changes || 0; undo = st.undo || 0;
    if (st.dist) DIST = st.dist;
    if (st.toast && st.toast.text) toast(st.toast.text);
    if (st.toast && typeof st.toast.id === "string" && draft && draft.kind && st.toast.id !== current().pool && D.pools[st.toast.id] && D.pools[st.toast.id].kind === draft.kind) { draft = null; setField("pool", st.toast.id); }
    safeRender();
  });
  JB.on("toast", function (t) { if (t && t.text) toast(t.text); });
  JB.on("dist", function (d) { DIST = d; if (modal === "list" || U.sel != null) safeRender(); });
  JB.on("cursor", function (c) { cursor = !!c.on; if (!cursor) { openDD = null; mouseDown = false; if (typingNote()) typingNote().blur(); } safeRender(); });
  JB.on("notefocus", function () {
    mouseDown = false; safeRender();
    var el = $("note"); if (el) { el.focus(); el.setSelectionRange(el.value.length, el.value.length); }
  });

  // Same layout as the 1080p mockup on every resolution
  function fit() {
    var z = window.innerHeight / 1080, r = $("root");
    document.body.style.zoom = z.toFixed(4);
    r.style.width = Math.round(window.innerWidth / z) + "px"; r.style.height = "1080px";
  }
  window.addEventListener("resize", fit); fit();
})();
]==]

