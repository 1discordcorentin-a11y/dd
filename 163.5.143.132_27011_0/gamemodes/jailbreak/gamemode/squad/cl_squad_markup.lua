-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/squad/cl_squad_markup.lua
-- HTML / CSS / JS of the squad menu (validated mockup 2026-12-14). Data from cl_squad.lua via JB.emit("squad", data).
-- Calls back jb.action(action, entIndex) with action = invite / accept / decline / kick / leave, and jb.close().
JailBreak.SquadMarkup = {}

JailBreak.SquadMarkup.body = [==[
<div class="menu" id="menu">
  <div class="m-head"><h3>Escouade</h3><div class="cnt"><b id="cnt">1</b> / <span id="max">3</span> joueurs</div></div>
  <div class="m-body">
    <div class="m-left">
      <div id="invites"></div>
      <div class="lbl">Mon escouade</div>
      <div id="slots"></div>
      <div class="foot-l"><button class="sbtn no" id="leave">Quitter l'escouade</button></div>
    </div>
    <div class="m-right">
      <div class="lbl">Inviter des joueurs</div>
      <input class="search" id="q" placeholder="Rechercher un joueur" autocomplete="off" spellcheck="false">
      <div class="list" id="list"></div>
    </div>
  </div>
  <div class="m-foot"><span><span class="key">F3</span><span class="key">Échap</span>Fermer</span><span>Changer de camp fait quitter l'escouade</span></div>
</div>
]==]

JailBreak.SquadMarkup.css = [==[
.menu{position:absolute;left:50%;top:50%;width:110vh;max-width:92vw;height:72vh;margin-left:-55vh;margin-top:-36vh;
  background:rgba(18,23,28,.96);display:flex;flex-direction:column;font-size:1.7vh;box-shadow:0 1vh 4vh rgba(0,0,0,.5)}
@media (max-aspect-ratio:4/3){.menu{margin-left:-46vw}}
.m-head{display:flex;align-items:flex-end;justify-content:space-between;padding:1.6vh 2.2vh 1.1vh;border-bottom:1px solid var(--line)}
.m-head h3{margin:0;font:700 3.6vh/1 var(--font-display);text-transform:uppercase}
.m-head .cnt{font:600 2.2vh var(--font-display);color:var(--ink-muted)} .m-head .cnt b{color:var(--ink)}
.m-body{flex:1;display:flex;min-height:0}
.m-left{width:40%;padding:1.6vh 2.2vh;border-right:1px solid var(--line);display:flex;flex-direction:column}
.m-right{flex:1;padding:1.6vh 2.2vh;display:flex;flex-direction:column;min-height:0}
.lbl{font:600 1.8vh var(--font-display);color:var(--ink-muted);text-transform:uppercase;letter-spacing:.05em;margin:0 0 0.9vh}
.slot{display:flex;align-items:center;background:#1c232a;padding:0.9vh 1.1vh;margin-bottom:0.8vh;min-height:5.4vh}
.av{width:3.6vh;height:3.6vh;border-radius:50%;background:#2e3842;margin-right:1.1vh;flex:none;overflow:hidden;
  display:flex;align-items:center;justify-content:center;font:700 1.7vh var(--font-display);color:var(--bg-900);border:0.25vh solid transparent}
.av img{width:100%;height:100%;display:block}
.who{flex:1;line-height:1.2;min-width:0}
.who b{font:700 2.2vh var(--font-display);display:block;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.who span{color:var(--ink-muted);font-size:1.5vh}
.slot.empty{background:none;border:1px dashed #3a4550;color:var(--ink-muted)}
.slot.empty .av{background:none;border:1px dashed #3a4550;color:var(--ink-muted)}
.sbtn{font:600 1.6vh var(--font-sans);color:var(--ink);min-height:3.8vh;padding:0 1.4vh;border-radius:3px;background:#27303a;border:1px solid #38434e;cursor:pointer;white-space:nowrap}
.sbtn:hover{background:#313b46}
.sbtn.go{background:var(--prisoner);border-color:var(--prisoner);color:var(--bg-900)}
.sbtn.ok{background:var(--success);border-color:var(--success);color:var(--bg-900)}
.sbtn.no{color:var(--alert)}
.sbtn[disabled]{opacity:.45;cursor:default;background:#27303a;border-color:#38434e;color:var(--ink)}
.inv{background:#1c232a;border-left:0.35vh solid var(--squad-2);padding:1vh 1.1vh;margin-bottom:1.4vh}
.inv .act{display:flex;margin-top:0.8vh} .inv .act .sbtn{margin-right:0.8vh}
.foot-l{margin-top:auto}
.search{font:500 1.8vh var(--font-sans);width:100%;background:#0f1418;border:1px solid var(--line);color:var(--ink);padding:0 1.1vh;border-radius:3px;margin-bottom:1vh;height:4.4vh;user-select:text}
.list{overflow-y:auto;flex:1;min-height:0}
.list::-webkit-scrollbar{width:6px} .list::-webkit-scrollbar-thumb{background:#3a444f;border-radius:3px}
.pl{display:flex;align-items:center;padding:0.7vh 0.4vh;border-bottom:1px solid #1f262d}
.pl .av{width:3vh;height:3vh}
.pl .nm{flex:1;font-weight:600;font-size:1.8vh;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.bd{font-size:1.3vh;font-weight:600;padding:0.1vh 0.7vh;border-radius:2px;margin-left:0.8vh;vertical-align:0.2vh}
.bd.fr{background:rgba(124,214,82,.15);color:var(--success)}
.bd.sq{background:rgba(255,255,255,.08);color:var(--ink-muted)}
.pl .rl{font-size:1.4vh;color:var(--ink-muted);width:10vh;flex:none}
.empty-list{color:var(--ink-muted);padding:2vh 0.4vh}
.m-foot{display:flex;justify-content:space-between;align-items:center;padding:1vh 2.2vh;border-top:1px solid var(--line);color:var(--ink-muted);font-size:1.5vh}
.key{display:inline-block;background:#2a333c;color:var(--ink);border-radius:2px;padding:0 0.6vh;margin-right:0.5vh;font-weight:700}
]==]

JailBreak.SquadMarkup.js = [==[
(function () {
  var $ = function (id) { return document.getElementById(id); };
  var data = null, q = "";
  var ROLE = { prisoner: "Prisonnier", guard: "Gardien", escaped: "Évadé" };
  function esc(v) { return String(v == null ? "" : v).replace(/[&<>"']/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]; }); }
  function act(a, id) { if (window.jb) jb.action(a, id || 0); }
  function avatar(p, color) {
    var inner = /^https?:\/\//.test(p.avatar || "") ? '<img src="' + esc(p.avatar) + '">' : esc((p.n || "?").charAt(0).toUpperCase());
    return '<div class="av" style="' + (color ? "background:" + color + ";border-color:" + color : "") + '">' + inner + "</div>";
  }
  function byId(id) { var l = data.players || []; for (var i = 0; i < l.length; i++) if (l[i].id === id) return l[i]; return null; }

  function render() {
    if (!data) return;
    var squad = data.squad || [], sent = data.sent || [], max = data.max || 3;
    $("cnt").textContent = Math.max(1, squad.length);
    $("max").textContent = max;
    $("leave").style.visibility = squad.length ? "visible" : "hidden";

    $("invites").innerHTML = (data.invites || []).map(function (v) {
      return '<div class="inv"><div><b>' + esc(v.n) + "</b> t'invite dans son escouade (" + v.size + "/" + max + ')</div>' +
        '<div class="act"><button class="sbtn ok" data-a="accept" data-id="' + v.id + '">Accepter</button><button class="sbtn" data-a="decline" data-id="' + v.id + '">Refuser</button></div></div>';
    }).join("");

    var rows = [], members = squad.length ? squad : [{ id: data.me, n: data.meName || "Toi", lead: true, slot: 1, avatar: data.meAvatar || "" }];
    for (var i = 0; i < max; i++) {
      var m = members[i];
      if (m) {
        var me = m.id === data.me;
        rows.push('<div class="slot">' + avatar(m, "var(--squad-" + (m.slot || i + 1) + ")") + '<div class="who"><b>' + esc(m.n) + (me ? " (toi)" : "") +
          "</b><span>" + (m.lead ? "Chef d'escouade" : "Membre") + "</span></div>" +
          (data.leader && !me ? '<button class="sbtn no" data-a="kick" data-id="' + m.id + '">Exclure</button>' : "") + "</div>");
      } else {
        var p = byId(sent[i - members.length]);
        rows.push('<div class="slot empty"><div class="av">+</div><div class="who">' +
          (p ? '<b style="color:var(--ink-muted)">' + esc(p.n) + "</b><span>Invitation envoyée…</span>" : "<span>Place libre</span>") + "</div></div>");
      }
    }
    $("slots").innerHTML = rows.join("");

    var full = members.length + sent.length >= max;
    var list = (data.players || []).filter(function (p) { return p.n.toLowerCase().indexOf(q) !== -1; })
      .sort(function (a, b) { return (b.friend ? 1 : 0) - (a.friend ? 1 : 0) || a.n.localeCompare(b.n); });
    var listScroll = $("list").scrollTop; // rebuilt on every update: keep the scroll
    $("list").innerHTML = list.length ? list.map(function (p) {
      var btn;
      if (p.mine) btn = '<button class="sbtn" disabled>Dans l\'escouade</button>';
      else if (p.other) btn = '<button class="sbtn" disabled>Autre camp</button>';
      else if (sent.indexOf(p.id) !== -1) btn = '<button class="sbtn" disabled>En attente</button>';
      else if (p.squad >= max) btn = '<button class="sbtn" disabled>Escouade pleine</button>';
      else if (!data.leader) btn = '<button class="sbtn" disabled>Chef seulement</button>';
      else btn = '<button class="sbtn go" data-a="invite" data-id="' + p.id + '"' + (full ? " disabled" : "") + ">Inviter</button>";
      return '<div class="pl">' + avatar(p) + '<div class="nm">' + esc(p.n) + (p.friend ? '<span class="bd fr">Ami Steam</span>' : "") +
        (p.squad && !p.mine ? '<span class="bd sq">Escouade ' + p.squad + "/" + max + "</span>" : "") + '</div><div class="rl">' + (ROLE[p.role] || "") + "</div>" + btn + "</div>";
    }).join("") : '<div class="empty-list">Aucun joueur</div>';
    $("list").scrollTop = listScroll;
  }

  document.addEventListener("click", function (e) {
    var b = e.target.closest && e.target.closest("[data-a]");
    if (b && !b.disabled) act(b.getAttribute("data-a"), +b.getAttribute("data-id"));
  });
  $("leave").addEventListener("click", function () { act("leave", 0); });
  $("q").addEventListener("input", function () { q = this.value.toLowerCase(); render(); });
  // F3 / Escape close (the page has the keyboard), a click outside the window too
  document.addEventListener("keydown", function (e) { if ((e.keyCode === 114 || e.keyCode === 27) && window.jb) { e.preventDefault(); jb.close(); } });
  document.addEventListener("mousedown", function (e) { if (window.jb && !(e.target.closest && e.target.closest("#menu"))) jb.close(); });

  JB.on("squad", function (d) { data = d; render(); });
})();
]==]

