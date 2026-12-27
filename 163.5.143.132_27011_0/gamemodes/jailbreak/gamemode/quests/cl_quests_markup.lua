-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/quests/cl_quests_markup.lua
-- Quest UIs in HTML (validated mockup https://claude.ai/artifact/MUH7NdVkJSnUwauTJodAJM):
--   QuestHUDMarkup     : tracker top right + toast, inside the HUD page (hud/cl_hud.lua), events "quests" and "qtoast"
--   QuestJournalMarkup : the journal (F1), its own page, event "journal"
-- CEF 86: nothing newer than Chrome 86.

JailBreak.QuestHUDMarkup = {}

JailBreak.QuestHUDMarkup.body = [==[
<div id="qt" class="qt hidden"></div>
<div id="qlv" class="qlv"><div class="qlv-row"><span>Niveau <b id="qlv-n">1</b></span><em id="qlv-g"></em></div><div class="qlv-track"><i id="qlv-fill"></i><s id="qlv-gain"></s></div><div class="qlv-sub" id="qlv-sub"></div></div>
<div id="qtoast" class="qtoast"><small id="qtoast-k"></small><b id="qtoast-t"></b><span id="qtoast-x"></span></div>
]==]

JailBreak.QuestHUDMarkup.css = [==[
.qt{position:absolute;top:2.2vh;right:2.2vh;width:31vh;font-family:var(--font-display);transition:opacity .25s}
.qt.fight{opacity:.3}
.qk{background:var(--hud-scrim);border-left:0.3vh solid var(--qc,var(--role,var(--prisoner)));padding:0.7vh 1.1vh 0.9vh;margin-bottom:0.7vh;border-radius:0 2px 2px 0}
.qk.tut{--qc:var(--warning)}
.qk small{display:flex;justify-content:space-between;font-weight:600;font-size:1.25vh;letter-spacing:.05em;text-transform:uppercase;color:var(--qc,var(--prisoner))}
.qk small span{color:var(--ink-muted);text-transform:none;letter-spacing:0}
.qk b{display:block;font-weight:600;font-size:1.9vh;line-height:1.15;text-shadow:0 1px 2px rgba(0,0,0,.6)}
.qk p{margin:0.2vh 0 0;font-family:var(--font-sans);font-weight:500;font-size:1.3vh;line-height:1.35;color:var(--ink-muted)}
.qbar{height:0.45vh;background:rgba(255,255,255,.14);margin-top:0.7vh}
.qbar i{display:block;height:100%;background:var(--qc,var(--prisoner));transition:width .4s}
.qrow{display:flex;justify-content:space-between;font-family:var(--font-sans);font-weight:500;font-size:1.4vh;line-height:1.55}
.qrow i{font-style:normal;color:var(--ink-muted);margin-left:1vh;white-space:nowrap}
.qrow.ok{color:var(--success)} .qrow.ok i{color:var(--success)} .qrow.lk{color:var(--ink-muted)}
.qk.ok b{color:var(--success)}
.qhint{font-family:var(--font-sans);font-weight:500;font-size:1.2vh;color:var(--ink-muted);text-align:right;text-shadow:0 1px 2px #000}
.qoff{font-family:var(--font-sans);font-weight:500;font-size:1.25vh;color:var(--ink-muted);background:var(--hud-scrim);padding:0.5vh 1vh;margin-bottom:0.7vh}

.qlv{position:absolute;top:5.8vh;left:50%;width:30vh;margin-left:-15vh;background:var(--bg-800);border-top:0.3vh solid var(--success);padding:0.6vh 1.2vh 0.9vh;
  font-family:var(--font-display);opacity:0;transform:translateY(-0.8vh);transition:opacity .3s,transform .3s;pointer-events:none}
.qlv.show{opacity:1;transform:none}
.qlv-row{display:flex;justify-content:space-between;align-items:baseline;font-weight:700;font-size:1.7vh}
.qlv-row b{font-size:2vh} .qlv-row em{font-style:normal;color:var(--success)}
.qlv-track{position:relative;height:0.6vh;background:rgba(255,255,255,.14);margin-top:0.5vh}
.qlv-track i,.qlv-track s{position:absolute;top:0;bottom:0;left:0;text-decoration:none}
.qlv-track i{background:var(--success)} .qlv-track s{background:#fff;opacity:.9}
.qlv-sub{font-family:var(--font-sans);font-weight:500;font-size:1.2vh;color:var(--ink-muted);margin-top:0.3vh;text-align:right}
.qlv.up{border-top-color:var(--warning)} .qlv.up .qlv-row b{color:var(--warning)}
.qtoast{position:absolute;top:13.5vh;left:50%;transform:translate(-50%,-1vh);opacity:0;min-width:26vh;text-align:center;pointer-events:none;
  background:var(--bg-800);border-top:0.3vh solid var(--success);padding:0.8vh 2.2vh 1vh;font-family:var(--font-display);transition:opacity .3s,transform .3s}
.qtoast.show{opacity:1;transform:translate(-50%,0)}
.qtoast small{display:block;font-weight:700;font-size:1.3vh;letter-spacing:.06em;text-transform:uppercase;color:var(--success)}
.qtoast b{display:block;font-weight:700;font-size:2.2vh;line-height:1.15}
.qtoast span{display:block;font-family:var(--font-sans);font-weight:500;font-size:1.3vh;color:var(--ink-muted)}
.qtoast.level{border-top-color:var(--warning)} .qtoast.level small{color:var(--warning)}
]==]

JailBreak.QuestHUDMarkup.js = [==[
;(function () {
  function q$(id) { return document.getElementById(id); }
  function qesc(v) { return String(v == null ? "" : v).replace(/[&<>"']/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]; }); }
  function pct(a, b) { return b > 0 ? Math.min(100, Math.round(a / b * 100)) : 0; }
  function mmss(sec) { sec = Math.max(0, Math.floor(sec)); var m = Math.floor(sec / 60), s = sec % 60; return m + ":" + (s < 10 ? "0" : "") + s; }
  var TIER = { easy: "Facile", medium: "Moyen", hard: "Difficile", mid: "Mi-temps" };
  var state = null, midAt = 0;

  function render() {
    var s = state, box = q$("qt");
    if (!s) return;
    box.classList.toggle("hidden", !s.visible);
    box.style.setProperty("--qc", s.side === "guard" ? "var(--guard)" : "var(--prisoner)");
    var h = "";
    var t = s.tut;
    if (t && !t.skipped && t.step <= t.steps.length) {
      var st = t.steps[t.step - 1];
      h += '<div class="qk tut"><small>' + qesc(t.name) + '<span>' + (st.bonus ? "Bonus" : "Étape " + t.step + "/" + (t.steps.length - (t.steps[t.steps.length - 1].bonus ? 1 : 0))) +
        '</span></small><b>' + qesc(st.name) + '</b><p>' + qesc(st.desc) + '</p>' +
        (st.t > 1 ? '<div class="qbar"><i style="width:' + pct(t.p, st.t) + '%"></i></div>' : '') + '</div>';
    }
    if (!s.active && s.reason) h += '<div class="qoff">' + qesc(s.reason) + '</div>';
    if (s.contracts && s.contracts.length) {
      var midIn = (midAt - Date.now()) / 1000;
      var doneN = 0;
      var rows = s.contracts.map(function (c) {
        if (c.done) doneN++;
        var right = c.locked ? "dans " + mmss(midIn) : c.paused ? "en pause" : c.p + "/" + c.t;
        return '<div class="qrow' + (c.locked || c.paused ? " lk" : c.done ? " ok" : "") + '"><span>' + qesc(c.locked ? TIER.mid : c.name) + '</span><i>' + right + '</i></div>';
      }).join("");
      h += '<div class="qk"><small>Contrats du round<span>' + doneN + ' / ' + s.contracts.length + '</span></small>' + rows + '</div>';
    }
    var pin = s.pinned;
    if (pin) {
      h += '<div class="qk' + (pin.done ? " ok" : "") + '"><small>' + qesc(pin.kind) + '<span>' + pin.p + ' / ' + pin.t + '</span></small><b>' + qesc(pin.name) +
        '</b><div class="qbar"><i style="width:' + pct(pin.p, pin.t) + '%"></i></div></div>';
    }
    h += '<div class="qhint">F1 : journal</div>';
    box.innerHTML = h;
  }

  // Staff waiting-tickets pill above the tracker (moderation/cl_duty.lua)
  JB.on("qshift", function (d) { q$("qt").style.marginTop = d.on ? "4.6vh" : "0"; });
  JB.on("quests", function (s) { state = s; midAt = Date.now() + (s.midIn || 0) * 1000; render(); });
  JB.on("qfight", function (on) { q$("qt").classList.toggle("fight", !!on.on); });
  // the half time countdown moves by itself
  setInterval(function () { if (state && state.visible && state.contracts && state.contracts.length) render(); }, 1000);

  // Toasts: one at a time, 3 s each
  var queue = [], busy = false;
  var KIND = { step: "Étape terminée", contract: "Contrat rempli", daily: "Quotidienne terminée", weekly: "Hebdomadaire terminée",
               career: "Succès", level: "Niveau supérieur", "class": "Niveau de classe", cquest: "Quête de classe", rebirth: "Rebirth", done: "Tutoriel terminé", mid: "Mi-temps" };
  function next() {
    if (!queue.length) { busy = false; return; }
    busy = true;
    var t = queue.shift(), node = q$("qtoast");
    q$("qtoast-k").textContent = KIND[t.kind] || "Quête";
    q$("qtoast-t").textContent = t.title + (t.xp > 0 ? "  +" + t.xp + " XP" : "");
    q$("qtoast-x").textContent = t.extra || "";
    node.className = "qtoast show" + (t.kind === "level" || t.kind === "class" || t.kind === "rebirth" ? " level" : "");
    setTimeout(function () { node.className = "qtoast"; setTimeout(next, 350); }, 3000);
  }
  JB.on("qtoast", function (t) { queue.push(t); if (!busy) next(); });

  // Level bar: shown 3 s on each XP gain. A level up fills the bar, then it starts again from zero.
  // A gain that comes during the animation waits for its end (all the waiting ones add up): it must not cut a level up.
  var hideLv = null, lvBusy = false, lvNext = null;
  function bar(from, to, ms) {
    var fill = q$("qlv-fill"), gain = q$("qlv-gain");
    fill.style.transition = "none"; gain.style.transition = "none";
    fill.style.width = from + "%"; gain.style.left = from + "%"; gain.style.width = "0"; gain.style.opacity = "";
    void fill.offsetWidth;
    gain.style.transition = "width " + ms + "ms ease-out, opacity .25s";
    gain.style.width = Math.max(0, to - from) + "%";
    // the white turns green where it is: the green is already full under it, so the end of the bar never moves back
    setTimeout(function () { fill.style.width = to + "%"; gain.style.opacity = "0"; }, ms + 150);
  }
  function showXP(x) {
    var box = q$("qlv"), up = x.toLevel > x.fromLevel;
    lvBusy = true;
    q$("qlv-g").textContent = "+" + x.gain + " XP";
    q$("qlv-n").textContent = x.fromLevel;
    q$("qlv-sub").textContent = "";
    box.className = "qlv show";
    if (up) {
      bar(x.fromPct, 100, 600);
      setTimeout(function () {
        box.className = "qlv show up";
        q$("qlv-n").textContent = x.toLevel;
        q$("qlv-sub").textContent = "Niveau supérieur !";
        bar(0, x.toPct, 500); // the bar starts again from zero
      }, 1000);
    } else {
      bar(x.fromPct, x.toPct, 600);
      setTimeout(function () { q$("qlv-sub").textContent = x.inLevel + " / " + x.need + " XP"; }, 700);
    }
    clearTimeout(hideLv);
    hideLv = setTimeout(function () { box.className = "qlv"; }, up ? 4200 : 3000);
    setTimeout(function () {
      var n = lvNext;
      lvBusy = false; lvNext = null;
      if (n) showXP(n);
    }, up ? 2600 : 1000);
  }
  JB.on("qxp", function (x) {
    if (!lvBusy) { showXP(x); return; }
    if (lvNext) { x.gain += lvNext.gain; x.fromLevel = lvNext.fromLevel; x.fromPct = lvNext.fromPct; }
    lvNext = x;
  });
})();
]==]

-- Journal (F1) ----------------------------------------------------------------------------------
JailBreak.QuestJournalMarkup = {}

JailBreak.QuestJournalMarkup.body = [==[
<div class="jr" id="jr">
  <div class="jh">
    <h1>Journal · <span id="jrole"></span></h1>
    <div class="lvl"><div><span>Niveau <b id="jlvl">1</b></span><span id="jxp"></span></div><div class="jbar"><i id="jxpbar"></i></div></div>
    <button class="btn" onclick="jb.close()">Fermer (F1)</button>
  </div>
  <div class="jb">
    <nav id="jnav"></nav>
    <div class="pane" id="jpane"></div>
  </div>
  <div class="foot" id="jfoot"></div>
</div>
]==]

JailBreak.QuestJournalMarkup.css = [==[
.jr{position:absolute;top:0;left:0;right:0;bottom:0;background:rgba(9,11,14,.92);display:flex;flex-direction:column;padding:4vh 5vh;font-family:var(--font-display);--role:var(--prisoner);user-select:none}
.jr.guard{--role:var(--guard)}
.jh{display:flex;align-items:flex-end;border-bottom:1px solid var(--line);padding-bottom:1.6vh}
.jh h1{margin:0;font-size:4.6vh;line-height:1;text-transform:uppercase;font-weight:700}
.jh h1 span{color:var(--role)}
.lvl{margin-left:auto;margin-right:2.4vh;width:38vh}
.lvl div:first-child{display:flex;justify-content:space-between;font-weight:600;font-size:1.7vh;color:var(--ink-muted)}
.lvl b{color:var(--ink);font-size:2.3vh}
.jbar{height:0.9vh;background:var(--bg-700);margin-top:0.5vh} .jbar i{display:block;height:100%;background:var(--role)}
.btn{font-family:var(--font-sans);font-weight:700;font-size:1.6vh;height:4.4vh;padding:0 1.8vh;border-radius:3px;border:1px solid var(--line);background:var(--bg-800);color:var(--ink);cursor:pointer}
.btn:hover{border-color:var(--role)} .btn[disabled]{opacity:.4;cursor:default;border-color:var(--line)}
.btn.sm{height:3.4vh;font-size:1.4vh;padding:0 1.2vh}
.jb{display:flex;flex:1;margin-top:2vh;min-height:0}
nav{width:24vh;flex:none;margin-right:3.4vh}
nav button{display:flex;justify-content:space-between;align-items:center;width:100%;text-align:left;margin-bottom:0.8vh;height:5vh;padding:0 1.4vh;
  font-family:var(--font-display);font-weight:600;font-size:2.2vh;background:transparent;border:0;border-left:0.35vh solid transparent;color:var(--ink-muted);cursor:pointer}
nav button:hover{color:var(--ink)} nav button.on{color:var(--ink);border-left-color:var(--role);background:var(--bg-800)}
nav button span{font-size:1.6vh;color:var(--role)}
.pane{flex:1;overflow-y:auto;padding-right:1vh}
.pane::-webkit-scrollbar{width:0.6vh} .pane::-webkit-scrollbar-thumb{background:var(--line)}
.sec{display:flex;justify-content:space-between;align-items:baseline;margin:0.6vh 0 1vh;font-weight:700;font-size:2.3vh;text-transform:uppercase}
.sec span{font-family:var(--font-sans);font-weight:500;font-size:1.5vh;color:var(--ink-muted);text-transform:none}
.grid{display:flex;flex-wrap:wrap;margin:0 -0.6vh 2.4vh}
.q{width:calc(25% - 1.2vh);margin:0 0.6vh 1.2vh;background:var(--bg-800);border-top:0.35vh solid var(--qc,var(--role));padding:1.2vh 1.4vh 1.4vh}
.q.other{--qc:var(--ink-muted)} .q.done{opacity:.55} .q.lock{--qc:var(--ink-muted);opacity:.7}
.q small{display:block;font-weight:600;font-size:1.4vh;letter-spacing:.04em;color:var(--qc,var(--role));text-transform:uppercase}
.q b{display:block;font-size:2.3vh;line-height:1.1}
.q.done b:after{content:"  ✓";color:var(--success)}
.q p{margin:0.3vh 0 1vh;font-family:var(--font-sans);font-weight:500;font-size:1.5vh;line-height:1.35;color:var(--ink-muted)}
.q .bar{height:0.5vh;background:var(--bg-700)} .q .bar i{display:block;height:100%;background:var(--qc,var(--role))}
.meta{display:flex;justify-content:space-between;align-items:center;margin-top:1vh;font-weight:600;font-size:1.6vh}
.chip{display:inline-block;background:var(--bg-700);padding:0.1vh 0.9vh;border-radius:2px;margin-right:0.5vh;font-weight:600;font-size:1.4vh}
.chip.x{color:var(--success)}
.acts .btn{margin-left:0.6vh}
.steps{max-width:95vh}
.st{display:flex;align-items:flex-start;padding:1.2vh 1.4vh;background:var(--bg-800);margin-bottom:0.7vh;border-left:0.35vh solid var(--line)}
.st .n{flex:none;width:3.4vh;height:3.4vh;border-radius:50%;background:var(--bg-700);display:flex;align-items:center;justify-content:center;font-weight:700;font-size:1.7vh;margin-right:1.6vh}
.st b{font-size:2.2vh;display:block;line-height:1.15}
.st p{margin:0.2vh 0 0;font-family:var(--font-sans);font-weight:500;font-size:1.55vh;line-height:1.4;color:var(--ink-muted)}
.st .xp{margin-left:auto;padding-left:1.6vh;flex:none;font-weight:700;font-size:1.7vh;color:var(--ink-muted)}
.st.ok{border-left-color:var(--success)} .st.ok .n{background:var(--success);color:var(--bg-900)}
.st.cur{border-left-color:var(--warning);background:var(--bg-700)} .st.cur .n{background:var(--warning);color:var(--bg-900)}
.st.lock{opacity:.45}
.note{font-family:var(--font-sans);font-weight:500;font-size:1.55vh;line-height:1.45;color:var(--ink-muted);max-width:90vh}
.stash{display:flex;flex-wrap:wrap;margin-bottom:1.6vh}
.slot{width:17vh;height:15vh;margin:0 1.2vh 1.2vh 0;background:var(--bg-800);border:1px solid var(--line);display:flex;flex-direction:column;align-items:center;justify-content:center;
  text-align:center;padding:1vh;font-weight:600;font-size:1.8vh}
.slot.empty{color:var(--ink-muted);border-style:dashed}
.slot .btn{margin-top:1vh}
.titles .chip{font-size:1.6vh;margin-bottom:0.6vh}
.foot{margin-top:1.2vh;text-align:right;font-family:var(--font-sans);font-weight:500;font-size:1.5vh;color:var(--ink-muted)}
.off{background:var(--bg-800);border-left:0.35vh solid var(--warning);padding:1vh 1.4vh;margin-bottom:1.6vh;font-family:var(--font-sans);font-weight:500;font-size:1.6vh}
]==]

JailBreak.QuestJournalMarkup.js = [==[
(function () {
  function $(id) { return document.getElementById(id); }
  function esc(v) { return String(v == null ? "" : v).replace(/[&<>"']/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]; }); }
  function pct(a, b) { return b > 0 ? Math.min(100, Math.round(a / b * 100)) : 0; }
  function dur(sec) { var h = Math.floor(sec / 3600), d = Math.floor(h / 24); return d >= 1 ? d + " j" : h >= 1 ? h + " h " + Math.floor(sec % 3600 / 60) : Math.floor(sec / 60) + " min"; }
  var TIER = { easy: "Facile", medium: "Moyen", hard: "Difficile", mid: "Mi-temps" };
  var TABS = [["tuto", "Tutoriel"], ["contracts", "Contrats"], ["career", "Carrière"], ["stash", "Planque"]];
  var s = null, tab = "tuto";

  function card(q, kind, opts) {
    opts = opts || {};
    var cls = "q" + (q.done ? " done" : "") + (opts.other ? " other" : "") + (opts.lock || q.paused ? " lock" : "");
    var right = "";
    if (opts.actions) right = '<span class="acts">' + opts.actions + '</span>';
    else right = "<span>" + q.p + " / " + q.t + "</span>";
    return '<div class="' + cls + '"><small>' + esc(kind) + (q.paused && !opts.lock ? " · en pause" : "") + '</small><b>' + esc(q.name) + '</b><p>' + esc(q.desc || "") + '</p>' +
      '<div class="bar"><i style="width:' + pct(q.p, q.t) + '%"></i></div>' +
      '<div class="meta"><span>' + (q.xp ? '<span class="chip x">' + q.xp + ' XP</span>' : '') + (q.reward ? '<span class="chip">' + esc(q.reward) + '</span>' : '') +
      (q.title ? '<span class="chip">Titre : ' + esc(q.title) + '</span>' : '') + '</span>' + right + '</div></div>';
  }

  function paneTuto() {
    var t = s.tut, total = t.steps.length;
    var h = '<div class="sec">' + esc(t.name) + '<span>' + (t.done ? (t.skipped ? "passé" : "terminé") : "étape " + Math.min(t.step, total) + " / " + total) +
      ' · la progression est gardée si tu meurs</span></div><div class="steps">';
    t.steps.forEach(function (x, j) {
      var i = j + 1, cls = (t.done && !t.skipped) || i < t.step ? "ok" : i === t.step && !t.done ? "cur" : "lock";
      var prog = cls === "cur" && x.t > 1 ? " (" + t.p + "/" + x.t + ")" : "";
      h += '<div class="st ' + cls + '"><div class="n">' + (cls === "ok" ? "✓" : i) + '</div><div><b>' + esc(x.name) + prog + '</b><p>' + esc(x.desc) + '</p></div><div class="xp">+' + x.xp + ' XP</div></div>';
    });
    h += '</div>';
    if (!t.done) h += '<p class="note">Tu connais déjà le jeu ? Tu peux passer le tutoriel : tu gardes le titre « ' + esc(t.title) + ' », pas l\'XP.</p><button class="btn" onclick="jb.action(\'skiptut\',\'' + s.side + '\')">Je connais déjà</button>';
    return h;
  }

  function paneContracts() {
    var h = s.active ? "" : '<div class="off">' + esc(s.reason || "Quêtes en pause") + '</div>';
    if (s.contracts.length) {
      h += '<div class="sec">Contrats du round<span>3 au début, 1 de plus à la mi-temps · expirent à la fin du round</span></div><div class="grid">';
      s.contracts.forEach(function (c) {
        h += card({ name: c.locked ? "Se débloque à la mi-temps" : c.name, desc: c.locked ? "Nouveau contrat pour la 2e moitié du round" : "Ce round seulement", p: c.p, t: c.t, done: c.done, xp: c.xp, paused: c.paused }, "Contrat · " + TIER[c.tier], { lock: c.locked });
      });
      h += '</div>';
    } else {
      h += '<div class="sec">Contrats du round<span>tirés au début du prochain round</span></div>';
    }
    var mine = s.daily.filter(function (q) { return q.side === s.side; }), other = s.daily.filter(function (q) { return q.side !== s.side; });
    h += '<div class="sec">Quotidiennes · ' + (s.side === "guard" ? "Gardien" : "Prisonnier") + '<span>' + s.rerolls + ' relance' + (s.rerolls > 1 ? "s" : "") + ' · nouvelles dans ' + dur(s.dailyReset) + '</span></div><div class="grid">';
    mine.forEach(function (q) {
      var acts = '<button class="btn sm" onclick="jb.pin(\'' + q.id + '\')">' + (s.pin === q.id ? "Épinglée" : "Épingler") + '</button>' +
        (!q.done && s.rerolls > 0 ? '<button class="btn sm" onclick="jb.action(\'reroll\',\'' + q.id + '\')">Relancer</button>' : '');
      h += card(q, "Quotidienne", { actions: acts });
    });
    h += '</div><div class="sec">Quotidiennes · ' + (s.side === "guard" ? "Prisonnier" : "Gardien") + '<span>avancent quand tu joues ce rôle</span></div><div class="grid">';
    other.forEach(function (q) { h += card(q, "Autre rôle", { other: true }); });
    h += '</div><div class="sec">Hebdomadaires<span>nouvelles dans ' + dur(s.weeklyReset) + '</span></div><div class="grid">';
    s.weekly.forEach(function (q) {
      var other = q.side !== s.side;
      var acts = other ? null : '<button class="btn sm" onclick="jb.pin(\'' + q.id + '\')">' + (s.pin === q.id ? "Épinglée" : "Épingler") + '</button>';
      h += card(q, other ? "Hebdo · autre rôle" : "Hebdomadaire", { other: other, actions: acts });
    });
    return h + '</div>';
  }

  function paneCareer() {
    var h = '<div class="sec">Carrière<span>succès permanents · chacun donne un titre</span></div><div class="grid">';
    s.career.forEach(function (q) { h += card(q, "Succès"); });
    h += '</div><div class="sec">Tes titres<span>' + s.titles.length + '</span></div><div class="titles">';
    h += s.titles.length ? s.titles.map(function (t) { return '<span class="chip">' + esc(t) + '</span>'; }).join("") : '<p class="note">Aucun titre pour l\'instant.</p>';
    return h + '</div>';
  }

  function paneStash() {
    var h = '<div class="sec">Planque<span>' + s.stash.length + ' / ' + s.stashSize + ' · 1 retrait au début du round + 1 à la mi-temps</span></div><div class="stash">';
    for (var i = 0; i < s.stashSize; i++) {
      var it = s.stash[i];
      if (it) h += '<div class="slot">' + esc(it.label) + '<button class="btn sm"' + (s.stashWhy ? " disabled" : "") + ' onclick="jb.action(\'withdraw\',\'' + (i + 1) + '\')">Sortir</button></div>';
      else h += '<div class="slot empty">Vide</div>';
    }
    h += '</div><p class="note">' + esc(s.stashWhy || ("Retraits restants ce round : " + s.stashLeft)) + '</p>';
    h += '<p class="note">Les récompenses en objets arrivent ici, jamais directement dans tes mains. Retrait en prisonnier, dans la prison. Une planque pleine fait perdre les récompenses suivantes.</p>';
    return h;
  }

  function render() {
    if (!s) return;
    $("jr").className = "jr" + (s.side === "guard" ? " guard" : "");
    $("jrole").textContent = s.side === "guard" ? "Gardien" : "Prisonnier";
    $("jlvl").textContent = s.level;
    $("jxp").textContent = s.inLevel + " / " + s.need + " XP";
    $("jxpbar").style.width = pct(s.inLevel, s.need) + "%";
    var open = s.contracts.filter(function (c) { return !c.done && !c.locked; }).length;
    $("jnav").innerHTML = TABS.map(function (t) {
      var badge = t[0] === "contracts" && open ? "<span>" + open + "</span>" : t[0] === "stash" && s.stash.length ? "<span>" + s.stash.length + "</span>" : "";
      return '<button class="' + (tab === t[0] ? "on" : "") + '" onclick="jbTab(\'' + t[0] + '\')">' + t[1] + badge + '</button>';
    }).join("");
    var pane = tab === "contracts" ? paneContracts() : tab === "career" ? paneCareer() : tab === "stash" ? paneStash() : paneTuto();
    var keep = $("jpane").scrollTop;
    $("jpane").innerHTML = pane;
    $("jpane").scrollTop = keep;
    $("jfoot").textContent = "Total : " + s.xp + " XP";
  }

  window.jbTab = function (t) { tab = t; $("jpane").scrollTop = 0; render(); };
  JB.on("journal", function (data) {
    if (!s && data.tut && data.tut.done) tab = "contracts"; // tutorial finished: open on the contracts
    s = data; render();
  });
  document.addEventListener("keydown", function (e) { if (e.keyCode === 112 || e.keyCode === 27) jb.close(); });
})();
]==]

