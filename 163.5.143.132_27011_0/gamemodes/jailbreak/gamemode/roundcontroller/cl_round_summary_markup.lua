-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/roundcontroller/cl_round_summary_markup.lua
-- HTML / CSS / JS of the end of round board. Data: JB.emit("summary", data) from cl_round_summary.lua.
JailBreak.RoundSummaryMarkup = {}

JailBreak.RoundSummaryMarkup.body = [==[
<div id="board" class="board"></div>
]==]

JailBreak.RoundSummaryMarkup.css = [==[
.board{position:absolute;top:0;left:0;right:0;bottom:0;padding:6vh 4vw 4vh;background:rgba(9,11,14,.86);
  font-family:var(--font-display);--win:var(--ink-muted);overflow:hidden}
.board.prisoners{--win:var(--escaped)} .board.guards{--win:var(--guard)}
.banner{text-align:center;animation:rise .4s ease-out both}
.kicker{font-weight:600;font-size:2vh;color:var(--ink-muted)}
.title{font-weight:700;font-size:6.4vh;line-height:1.02;color:var(--win);text-transform:uppercase;margin:0.5vh 0 1vh}
.facts{display:flex;justify-content:center;flex-wrap:wrap;font-weight:600;font-size:2.2vh;color:var(--ink-muted)}
.facts span{margin:0 1.4vh}
.facts b{color:var(--ink)}
/* Fireworks in the sky first (cl_fireworks.lua): only the title, then the dark background, the awards and the tables */
.board.solo{animation:scrim .7s linear both;animation-delay:var(--solo)}
.board.solo .banner{text-shadow:0 0 1vh rgba(0,0,0,.75),0 0.2vh 0.3vh rgba(0,0,0,.8)}
.board.solo .awards,.board.solo .teams{animation:rise .5s ease-out both;animation-delay:var(--solo)}
@keyframes scrim{from{background:rgba(9,11,14,0)}to{background:rgba(9,11,14,.86)}}
.coins{display:flex;justify-content:center;align-items:baseline;flex-wrap:wrap;margin-top:1.4vh;font-weight:600;font-size:1.9vh;color:var(--ink-muted);animation:rise .4s ease-out both}
.coins b{font-size:3vh;color:var(--gold-text,#FFC94A);margin-right:1.2vh} .coins span{margin:0 1vh} .coins i{font-style:normal;color:var(--ink)}
@keyframes rise{from{opacity:0;transform:translateY(1.4vh)}to{opacity:1;transform:none}}
.awards{display:flex;justify-content:center;margin:3.2vh auto 2.6vh;max-width:120vh}
.aw{flex:1 1 0;max-width:38vh;margin:0 0.7vh;background:var(--bg-800);border-radius:2px;padding:1.6vh 1.8vh;display:flex;align-items:center;
  border-top:0.35vh solid var(--c);animation:rise .4s ease-out both}
.aw:nth-child(2){animation-delay:.1s} .aw:nth-child(3){animation-delay:.2s}
.av{flex:none;width:5.6vh;height:5.6vh;border-radius:2px;background:var(--c);color:var(--on-role);display:flex;align-items:center;
  justify-content:center;font-weight:700;font-size:2.8vh;margin-right:1.4vh;overflow:hidden}
.av img,.mini img{width:100%;height:100%;object-fit:cover;display:block}
.aw small{display:block;font-weight:600;font-size:1.6vh;color:var(--c)}
.aw b{display:block;font-size:2.6vh;line-height:1.1;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;max-width:24vh}
.aw span{font-family:var(--font-sans);font-size:1.6vh;color:var(--ink-muted)}
.teams{display:flex;max-width:132vh;margin:0 auto}
.team{flex:1 1 0;margin:0 1vh}
.th{display:flex;justify-content:space-between;align-items:baseline;border-bottom:0.25vh solid var(--c);padding-bottom:0.5vh;margin-bottom:0.5vh}
.th b{font-size:2.6vh;color:var(--c);text-transform:uppercase} .th span{color:var(--ink-muted);font-weight:600;font-size:1.8vh}
table{width:100%;border-collapse:collapse;font-size:2vh}
th{font-weight:600;font-size:1.6vh;color:var(--ink-muted);text-align:right;padding:0.5vh 0.7vh}
th:first-child,td:first-child{text-align:left}
td{padding:0.8vh 0.7vh;text-align:right;font-weight:600;border-bottom:1px solid rgba(46,56,66,.6);font-variant-numeric:tabular-nums;white-space:nowrap}
td.n{display:flex;align-items:center;font-weight:700;max-width:26vh;overflow:hidden}
.mini{flex:none;width:3vh;height:3vh;border-radius:2px;background:var(--line);display:inline-flex;align-items:center;justify-content:center;
  font-size:1.6vh;margin-right:1vh;overflow:hidden}
.nm{overflow:hidden;text-overflow:ellipsis}
tr.me td{background:rgba(255,255,255,.05)}
.tag{font-size:1.5vh;font-weight:600;color:var(--success);margin-left:0.6vh}
.kd.hi{color:var(--success)} .kd.lo{color:var(--ink-muted)}
.next{margin:3vh auto 0;max-width:50vh;text-align:center;font-weight:600;font-size:1.9vh;color:var(--ink-muted)}
.bar{height:0.45vh;background:var(--line);margin-top:0.7vh} .bar i{display:block;height:100%;background:var(--win);width:100%;transition:width 1s linear}
]==]

JailBreak.RoundSummaryMarkup.js = [==[
(function () {
  var TITLES = { prisoners: "Les prisonniers se sont évadés", guards: "Les gardiens ont tenu la prison", none: "Round interrompu" };

  function esc(v) {
    return String(v == null ? "" : v).replace(/[&<>"']/g, function (c) {
      return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c];
    });
  }
  // Steam photo when known, initial otherwise (also if the image fails to load)
  function face(name, url) {
    var initial = esc((name || "?").charAt(0).toUpperCase());
    if (url && /^https:\/\//.test(url))
      return '<img src="' + esc(url) + '" data-i="' + initial + '" onerror="this.parentNode.textContent=this.dataset.i">';
    return initial;
  }
  function kd(p) {
    var r = p.d ? p.k / p.d : p.k;
    return '<td class="kd ' + (r >= 2 ? "hi" : r < 1 ? "lo" : "") + '">' + r.toFixed(1) + "</td>";
  }
  function rows(list, me) {
    list.sort(function (a, b) { return b.k - a.k || a.d - b.d; });
    return list.map(function (p) {
      return '<tr' + (p.uid === me ? ' class="me"' : "") + '><td class="n"><span class="mini">' + face(p.name, p.avatar) + '</span><span class="nm">' +
        esc(p.name) + "</span>" + (p.uid === me ? '<span class="tag">toi</span>' : "") + "</td><td>" + p.k + "</td><td>" + p.d + "</td>" + kd(p) +
        "<td>" + esc(p.extra) + "</td><td>" + (p.money ? p.money + " $" : "—") + "</td></tr>";
    }).join("");
  }
  function team(list, name, color, last, me) {
    return '<div class="team" style="--c:var(--' + color + ')"><div class="th"><b>' + name + "</b><span>" + list.length + " joueur" + (list.length > 1 ? "s" : "") +
      '</span></div><table><thead><tr><th>Joueur</th><th>Élim.</th><th>Morts</th><th>Ratio</th><th>' + last + "</th><th>Argent</th></tr></thead><tbody>" +
      rows(list, me) + "</tbody></table></div>";
  }

  // Coins of this round: total, where they come from, new balance. Sent after "summary".
  JB.on("coins", function (c) {
    var box = document.getElementById("coins");
    if (!box) return;
    box.innerHTML = '<div class="coins"><b>+' + c.total + " coins</b>" + (c.lines || []).map(function (l) {
      return "<span>" + esc(l.t) + " <i>" + (l.n > 0 ? "+" : "") + l.n + "</i></span>";
    }).join("") + "<span>Solde <i>" + c.coins + "</i></span></div>";
  });

  JB.on("summary", function (d) {
    var board = document.getElementById("board");
    board.className = "board " + d.winner + (d.solo ? " solo" : "");
    board.style.setProperty("--solo", (d.solo || 0) + "s");
    var pris = d.players.filter(function (p) { return p.team === "p"; });
    var guards = d.players.filter(function (p) { return p.team === "g"; });

    board.innerHTML =
      '<div class="banner"><div class="kicker">Round ' + d.round + ' terminé</div><div class="title">' + (TITLES[d.winner] || TITLES.none) + "</div>" +
      '<div class="facts"><span>Durée <b>' + esc(d.duration) + "</b></span><span>Évadés <b>" + d.escaped + " / " + d.prisoners + "</b></span>" +
      "<span>Menottés <b>" + d.disarms + '</b></span></div><div id="coins"></div></div>' +
      '<div class="awards">' + (d.awards || []).map(function (a) {
        return '<div class="aw" style="--c:var(--' + esc(a.color) + ')"><div class="av">' + face(a.name, a.avatar) + "</div><div><small>" + esc(a.title) +
          "</small><b>" + esc(a.name) + "</b><span>" + esc(a.text) + "</span></div></div>";
      }).join("") + "</div>" +
      '<div class="teams">' + team(pris, "Prisonniers", "prisoner", "Évasion", d.me) + team(guards, "Gardiens", "guard", "Menottés", d.me) + "</div>" +
      '<div class="next">Prochain round dans <b id="cd">' + d.showFor + '</b> s<div class="bar"><i id="cb"></i></div></div>';

    var left = d.showFor;
    var timer = setInterval(function () {
      left = Math.max(0, left - 1);
      document.getElementById("cd").textContent = left;
      document.getElementById("cb").style.width = (left / d.showFor * 100) + "%";
      if (!left) clearInterval(timer);
    }, 1000);
  });
})();
]==]

