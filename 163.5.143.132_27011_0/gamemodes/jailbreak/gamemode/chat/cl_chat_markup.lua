-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/chat/cl_chat_markup.lua
-- HTML / CSS / JS of the chat. Events from cl_chat.lua: setup, msg, open, close. Calls back jb.send(text, "all" | "team" | "squad") / jb.close().
JailBreak.ChatMarkup = {}

JailBreak.ChatMarkup.body = [==[
<div class="chat" id="chat">
  <div class="grab" id="grab"><span>Chat</span><span class="tip">Glisser pour déplacer · double-clic pour remettre en place</span></div>
  <div class="log" id="log"></div>
  <div class="ac" id="ac"></div>
  <div class="bar"><span class="chan" id="chan">GLOBAL</span><input id="in" autocomplete="off" spellcheck="false"><span class="count" id="count"></span></div>
  <div class="resize" id="resize"></div>
</div>
]==]

JailBreak.ChatMarkup.css = [==[
html{font-size:16px}
.chat{position:absolute;display:flex;flex-direction:column;font-family:var(--font-sans);--c:var(--prisoner)}
.grab{display:none;flex:none;height:1.5rem;align-items:center;justify-content:space-between;padding:0 0.5rem;cursor:move;
  background:rgba(14,18,22,.9);border:1px solid var(--line);border-bottom:0;border-radius:2px 2px 0 0;
  font-family:var(--font-display);font-weight:700;font-size:0.8rem;color:var(--ink-muted);text-transform:uppercase;letter-spacing:.06em}
.grab .tip{font-family:var(--font-sans);font-weight:500;font-size:0.7rem;text-transform:none;letter-spacing:0}
.chat.open .grab{display:flex}
.log{flex:1 1 auto;min-height:0;display:flex;flex-direction:column;overflow-y:auto;padding:0.4rem 0.5rem;border-radius:2px;transition:background .15s}
.log .msg:first-child{margin-top:auto}
.resize{display:none;position:absolute;right:-2px;bottom:-2px;width:14px;height:14px;cursor:nwse-resize;
  background:linear-gradient(135deg,transparent 50%,var(--ink-muted) 50%,var(--ink-muted) 60%,transparent 60%,transparent 70%,var(--ink-muted) 70%,var(--ink-muted) 80%,transparent 80%)}
.chat.open .resize{display:block}
.log::-webkit-scrollbar{width:6px} .log::-webkit-scrollbar-thumb{background:#3a444f;border-radius:3px}
.chat.open .log{background:var(--hud-scrim)}
.chat:not(.open) .log{overflow:hidden}
/* Open chat: text can be selected (Ctrl+C) and links clicked, like Discord */
.chat.open .log{user-select:text;cursor:text}
.log ::selection{background:rgba(76,148,255,.45)}
.lk{color:#7fb6ff;text-decoration:underline;cursor:pointer;word-break:break-all}
.chat:not(.open) .lk{text-decoration:none}
.msg{font-size:0.95rem;line-height:1.35;padding:0.12rem 0;text-shadow:0 1px 2px rgba(0,0,0,.9);transition:opacity .6s;word-wrap:break-word}
.chat:not(.open) .msg.old{opacity:0}
.ch{font-family:var(--font-display);font-weight:700;font-size:0.75rem;padding:0 0.25rem;border-radius:2px;margin-right:0.3rem;
  vertical-align:1px;background:var(--c);color:var(--on-role)}
.dot{display:inline-block;width:0.45rem;height:0.45rem;background:var(--c);margin-right:0.3rem;vertical-align:1px}
.nm{font-weight:700;color:var(--c)}
.badge{font-family:var(--font-display);font-weight:700;font-size:0.7rem;padding:0 0.2rem;border:1px solid currentColor;border-radius:2px;
  margin-left:0.25rem;color:var(--warning);vertical-align:1px}
.dead{color:var(--ink-muted);font-weight:600;margin-right:0.25rem}
.msg.me .tx{font-style:italic;color:var(--c)}
.msg.pm .tx{color:#d7b8ff} .msg.pm .lbl{color:#d7b8ff;font-weight:700;margin-right:0.25rem}
.msg.sys{font-weight:600;color:var(--ink-muted)}
.msg.sys:before{content:"";display:inline-block;width:3px;height:0.9rem;background:var(--c);margin-right:0.45rem;vertical-align:-2px}
.msg.sys b{color:var(--c)}
.msg.hl{background:linear-gradient(90deg,rgba(245,197,66,.22),transparent);box-shadow:inset 3px 0 0 var(--warning);padding-left:0.4rem}
.mention{color:var(--warning);font-weight:700}
.bar{display:none;flex:none;margin-top:0.25rem;background:rgba(14,18,22,.9);border-radius:2px;align-items:center;padding:0 0.5rem;height:2.4rem;border:1px solid var(--line)}
.chat.open .bar{display:flex}
.chan{flex:none;font-family:var(--font-display);font-weight:700;font-size:0.9rem;padding:0.1rem 0.45rem;border-radius:2px;margin-right:0.5rem;
  background:var(--line);color:var(--ink)}
.chan.team{background:var(--c);color:var(--on-role)}
.bar input{flex:1;min-width:0;background:transparent;border:0;outline:0;color:var(--ink);font-family:var(--font-sans);font-weight:500;font-size:0.95rem;user-select:text}
.count{flex:none;font-size:0.75rem;color:var(--ink-muted);margin-left:0.4rem}
.count.warn{color:var(--alert)}
.ac{position:absolute;left:0;bottom:2.8rem;min-width:16rem;background:var(--bg-800);border:1px solid var(--line);border-radius:2px;display:none;max-height:24.5rem;overflow-y:auto}
.ac.on{display:block}
.ac div{cursor:pointer;padding:0.35rem 0.6rem;font-size:0.88rem;display:flex;justify-content:space-between}
.ac div span{color:var(--ink-muted);margin-left:0.9rem}
.ac div.on{background:var(--bg-700);box-shadow:inset 3px 0 0 var(--c)}
]==]

JailBreak.ChatMarkup.js = [==[
(function () {
  var $ = function (id) { return document.getElementById(id); };
  var chat = $("chat"), log = $("log"), input = $("in");
  var cfg = { fade: 8, history: 100, maxLength: 120 };
  var state = { open: false, chan: "all", squad: 0, role: "prisoner", me: "", players: [], cmds: [] };
  var acList = [], acIdx = 0;
  var sent = [], sentIdx = -1, draft = ""; // messages already sent, browsed with up / down
  var box = null; // chat box in px: { x, y, w, h }
  var ROLE_NAME = { prisoner: "prisonnier", guard: "gardien", escaped: "évadé" };

  function esc(v) {
    return String(v == null ? "" : v).replace(/[&<>"']/g, function (c) {
      return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c];
    });
  }
  function col(key) { return /^#[0-9a-f]{6}$/i.test(key || "") ? key : "var(--" + (key || "ink").replace(/[^a-z0-9-]/g, "") + ")"; }
  // Mentions and links: http(s) links become clickable (opened by the game through jb.openurl)
  var URL_RE = /\b(https?:\/\/[^\s<>"']+[^\s<>"'.,;:!?)\]])/gi;
  function fmt(t) {
    var out = "", last = 0, m;
    t = String(t == null ? "" : t);
    URL_RE.lastIndex = 0;
    while ((m = URL_RE.exec(t))) {
      out += mentions(t.slice(last, m.index)) + '<span class="lk" data-url="' + esc(m[1]) + '">' + esc(m[1]) + "</span>";
      last = m.index + m[1].length;
    }
    return out + mentions(t.slice(last));
  }
  function mentions(t) { return esc(t).replace(/@([^\s@]+)/g, '<span class="mention">@$1</span>'); }
  function mentioned(t) { return state.me && t.toLowerCase().indexOf("@" + state.me.toLowerCase()) !== -1; }

  function append(html, cls, color, hl, old) {
    var d = document.createElement("div");
    d.className = "msg " + (cls || "") + (hl ? " hl" : "") + (old ? " old" : "");
    d.style.setProperty("--c", color || "var(--ink-muted)");
    d.innerHTML = html;
    var atBottom = log.scrollTop + log.clientHeight >= log.scrollHeight - 4;
    log.appendChild(d);
    while (log.children.length > cfg.history) log.removeChild(log.firstChild);
    if (atBottom || !state.open) log.scrollTop = log.scrollHeight;
    if (!old) setTimeout(function () { d.classList.add("old"); }, cfg.fade * 1000);
  }

  function render(m, old) {
    if (m.kind === "say") {
      var tag = m.squad ? '<span class="ch" style="background:' + col("squad-" + m.squad) + '">SQUAD</span>'
        : m.team ? '<span class="ch">' + (m.role === "guard" ? "RADIO" : "ÉQUIPE") + "</span>" : "";
      var pre = tag + (m.dead ? '<span class="dead">*MORT*</span>' : "");
      append(pre + '<span class="dot"></span><span class="nm">' + esc(m.name) + "</span>" + (m.badge ? '<span class="badge">' + esc(m.badge) + "</span>" : "") +
        ' : <span class="tx">' + fmt(m.text) + "</span>", "", col(m.role), !m.self && mentioned(m.text), old);
    } else if (m.kind === "me") {
      append('<span class="tx">* ' + esc(m.name) + " " + esc(m.text) + "</span>", "me", col(m.role), false, old);
    } else if (m.kind === "pm") {
      append('<span class="lbl">' + (m.dir === "to" ? "MP → " : "MP de ") + esc(m.other) + '</span><span class="tx">' + fmt(m.text) + "</span>", "pm", null, false, old);
    } else if (m.kind === "sys") {
      append((m.parts || []).map(function (p) { return p.b ? "<b>" + esc(p.t) + "</b>" : esc(p.t); }).join(""), "sys", col(m.color), false, old);
    } else {
      append((m.segs || []).map(function (s) { return s.c ? '<span style="color:' + col(s.c) + '">' + esc(s.t) + "</span>" : esc(s.t); }).join(""), "raw", null, false, old);
    }
  }

  function setChan() {
    var c = $("chan");
    c.textContent = state.chan === "squad" ? "SQUAD" : state.chan === "team" ? (state.role === "guard" ? "RADIO" : "ÉQUIPE") : "GLOBAL";
    c.classList.toggle("team", state.chan !== "all");
    c.style.background = state.chan === "squad" ? col("squad-" + state.squad) : ""; // same color as in the squad HUD
    chat.style.setProperty("--c", col(state.role));
  }
  // Tab: Global, Équipe, Escouade (skipped without a squad), then Global again
  function nextChan() {
    state.chan = state.chan === "all" ? "team" : state.chan === "team" && state.squad ? "squad" : "all";
    setChan();
  }
  function count() {
    var n = input.value.length;
    $("count").textContent = n + "/" + cfg.maxLength;
    $("count").classList.toggle("warn", n > cfg.maxLength - 15);
  }
  function ac(list) {
    acList = list; acIdx = 0;
    var box = $("ac");
    box.classList.toggle("on", list.length > 0);
    box.innerHTML = list.map(function (l, i) { return '<div class="' + (i === 0 ? "on" : "") + '">' + esc(l[0]) + "<span>" + esc(l[1]) + "</span></div>"; }).join("");
  }
  function moveAc(d) {
    acIdx = (acIdx + d + acList.length) % acList.length;
    Array.prototype.forEach.call($("ac").children, function (el, i) { el.classList.toggle("on", i === acIdx); });
    $("ac").children[acIdx].scrollIntoView({ block: "nearest" });
  }
  function players(prefix, build) {
    prefix = prefix.toLowerCase();
    return state.players.filter(function (p) { return p.n.toLowerCase().indexOf(prefix) === 0; })
      .map(function (p) { return build(p); });
  }
  function suggest() {
    var v = input.value, m;
    if (/^\/\S*$/.test(v)) {
      return ac(state.cmds.filter(function (c) { return c.c.indexOf(v.toLowerCase()) === 0; }).map(function (c) { return [c.c, c.d, c.c + (c.a ? " " : "")]; }));
    }
    if ((m = v.match(/^(\/\S+) (.*)$/))) {
      var cmd = state.cmds.filter(function (c) { return c.c === m[1].toLowerCase(); })[0], typed = m[2], list = [];
      if (cmd && cmd.a === "player") {
        list = players(typed, function (p) { return [p.n, ROLE_NAME[p.r] || "", cmd.c + " " + p.n + " "]; });
        if (cmd.n && "moi".indexOf(typed.toLowerCase()) === 0) list.unshift(["moi", "toi", cmd.c + " moi "]);
        if (cmd.n && !list.length && /\S $/.test(typed)) list = cmd.n.map(function (x) { return [x, "", cmd.c + " " + typed + x]; });
      } else if (cmd && cmd.a && cmd.a !== "text") {
        list = cmd.a.filter(function (x) { return x.indexOf(typed.toLowerCase()) === 0 && x !== typed; }).map(function (x) { return [x, "", cmd.c + " " + x]; });
      }
      if (list.length) return ac(list);
    }
    if ((m = v.match(/@([^\s@]*)$/))) {
      var base = v.slice(0, v.length - m[0].length);
      return ac(players(m[1], function (p) { return ["@" + p.n, ROLE_NAME[p.r] || "", base + "@" + p.n + " "]; }));
    }
    ac([]);
  }
  function pick() {
    var l = acList[acIdx];
    if (!l) return;
    input.value = l[2]; ac([]); count(); suggest();
  }
  // Click on a proposal: same as Tab
  $("ac").addEventListener("mousedown", function (e) {
    var row = e.target.closest("#ac > div");
    if (!row) return;
    e.preventDefault();
    acIdx = Array.prototype.indexOf.call($("ac").children, row);
    pick();
  });

  input.addEventListener("keydown", function (e) {
    if (e.keyCode === 27) { e.preventDefault(); if (window.jb) jb.close(); }
    else if (e.keyCode === 9) { e.preventDefault(); if (acList.length) pick(); else nextChan(); }
    else if (e.keyCode === 40 && acList.length) { e.preventDefault(); moveAc(1); }
    else if (e.keyCode === 38 && acList.length) { e.preventDefault(); moveAc(-1); }
    else if (e.keyCode === 38 && sent.length) { // up: older message
      e.preventDefault();
      if (sentIdx === -1) draft = input.value;
      sentIdx = Math.min(sent.length - 1, sentIdx + 1);
      input.value = sent[sent.length - 1 - sentIdx]; count();
    }
    else if (e.keyCode === 40 && sentIdx !== -1) { // down: newer message, then what was being typed
      e.preventDefault();
      sentIdx--;
      input.value = sentIdx === -1 ? draft : sent[sent.length - 1 - sentIdx]; count();
    }
    else if (e.keyCode === 13) {
      e.preventDefault();
      // Enter completes the command first; a command already complete is sent
      if (acList.length && /^\/\S*$/.test(input.value) && acList[acIdx][2] !== input.value.toLowerCase()) { pick(); return; }
      var text = input.value;
      input.value = "";
      if (text.replace(/\s/g, "") !== "" && sent[sent.length - 1] !== text) { sent.push(text); if (sent.length > 30) sent.shift(); }
      sentIdx = -1; draft = "";
      if (window.jb) jb.send(text, state.chan);
    }
  }, true);
  input.addEventListener("input", function () { count(); suggest(); });

  // ---- position / size: px on screen, saved as fractions so a new resolution keeps the layout ----
  function defaults() {
    var H = window.innerHeight;
    return { x: H * 0.022, y: H * (1 - 0.17 - 0.40), w: H * 0.46, h: H * 0.40 };
  }
  function clamp() {
    var W = window.innerWidth, H = window.innerHeight;
    box.w = Math.max(260, Math.min(box.w, W)); box.h = Math.max(150, Math.min(box.h, H));
    box.x = Math.max(0, Math.min(box.x, W - box.w)); box.y = Math.max(0, Math.min(box.y, H - box.h));
  }
  function place() {
    clamp();
    chat.style.left = box.x + "px"; chat.style.top = box.y + "px";
    chat.style.width = box.w + "px"; chat.style.height = box.h + "px";
  }
  function save() {
    var W = window.innerWidth, H = window.innerHeight;
    if (window.jb) jb.layout(JSON.stringify({ x: box.x / W, y: box.y / H, w: box.w / W, h: box.h / H }));
  }
  function drag(handle, apply) {
    handle.addEventListener("mousedown", function (e) {
      if (!state.open || e.button !== 0) return;
      e.preventDefault();
      var sx = e.clientX, sy = e.clientY, start = { x: box.x, y: box.y, w: box.w, h: box.h };
      function move(ev) { apply(start, ev.clientX - sx, ev.clientY - sy); place(); }
      function up() { document.removeEventListener("mousemove", move); document.removeEventListener("mouseup", up); save(); input.focus(); }
      document.addEventListener("mousemove", move);
      document.addEventListener("mouseup", up);
    });
  }
  drag($("grab"), function (s, dx, dy) { box.x = s.x + dx; box.y = s.y + dy; });
  drag($("resize"), function (s, dx, dy) { box.w = s.w + dx; box.h = s.h + dy; });
  $("grab").addEventListener("dblclick", function () { box = defaults(); place(); save(); });
  // clicks in the chat keep the text field focused
  // (except while some text is selected: focusing the field would clear the selection)
  function selected() { var sel = window.getSelection(); return sel && !sel.isCollapsed ? String(sel) : ""; }
  chat.addEventListener("mouseup", function () {
    if (state.open && !selected()) setTimeout(function () { if (state.open && !selected()) input.focus(); }, 250); // after a double click too
  });
  // Click on a link: the game opens it (Steam overlay asks for confirmation)
  log.addEventListener("click", function (e) {
    var t = e.target;
    if (t && t.classList && t.classList.contains("lk") && !selected() && window.jb && jb.openurl) jb.openurl(t.getAttribute("data-url"));
  });
  // Ctrl+C on selected chat text: copied to the clipboard by the game (works even if the web view has no clipboard)
  document.addEventListener("keydown", function (e) {
    if (!state.open || !(e.ctrlKey && e.keyCode === 67)) return;
    var text = selected();
    if (!text || document.activeElement === input && input.selectionStart !== input.selectionEnd) return;
    e.preventDefault();
    if (window.jb && jb.copy) jb.copy(text);
    window.getSelection().removeAllRanges();
    input.focus();
  });

  JB.on("setup", function (d) {
    cfg = d;
    var W = window.innerWidth, H = window.innerHeight, l = d.layout;
    box = (l && l.w) ? { x: l.x * W, y: l.y * H, w: l.w * W, h: l.h * H } : defaults();
    place();
    state.me = d.me || "";
    document.documentElement.style.fontSize = (16 * d.scale) + "px";
    input.maxLength = d.maxLength;
  });
  JB.on("msg", function (m) { render(m, m.replay); });
  JB.on("open", function (d) {
    state.open = true; state.chan = d.team ? "team" : "all"; state.squad = d.squad || 0; state.role = d.role; state.me = d.me; state.players = d.players || []; state.cmds = d.cmds || [];
    chat.classList.add("open"); setChan(); count(); ac([]);
    log.scrollTop = log.scrollHeight;
    input.value = "";
    setTimeout(function () { input.focus(); }, 0);
  });
  JB.on("close", function () {
    state.open = false; chat.classList.remove("open"); input.value = ""; input.blur(); ac([]);
    log.scrollTop = log.scrollHeight;
  });
})();
]==]

