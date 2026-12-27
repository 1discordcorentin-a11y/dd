-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/f4/cl_f4_markup.lua
-- Page of the F4 menu. Generated from /mnt/project-files/f4-menu/src/page by build.py: edit there.
JailBreak.F4Markup = {
body = [==[
<header><div><h1>Choisis ton camp</h1><p id="now"></p></div><button id="close"><span>Fermer</span><kbd>F4</kbd></button></header>
<section class="side" id="prisoner"><div class="info"></div></section>
<section class="side" id="guard"><div class="info"></div></section>
<div id="toast" class="off"></div>
<div id="ask" class="hidden"><div><h3 id="askT"></h3><p id="askP"></p><ul class="lose" id="lose"></ul><p class="keep">Tu gardes ton niveau et tes coins.</p><div class="row"><button id="no"></button><button id="yes"></button></div></div></div>
]==],
css = [==[
html{font-size:calc(100vh / 54)} /* 20px at 1080p: the page grows with the screen */
body{font-weight:500;line-height:1.4}
button{font:inherit;color:inherit;background:none;border:0;padding:0;cursor:pointer;text-align:left}
h1,h2,h3{font-family:var(--font-display);margin:0;font-weight:700;line-height:1}
ul{list-style:none;margin:0;padding:0}
header{position:absolute;left:0;right:0;top:0;padding:1.9rem 2.4rem;display:flex;justify-content:space-between;align-items:flex-start;pointer-events:none;z-index:3}
h1{font-size:2.7rem}
header p{margin:.4rem 0 0;color:var(--ink-muted)}header p b{color:var(--mine)}
#close{pointer-events:auto;display:flex;align-items:center;gap:.6rem;min-height:2.6rem;color:var(--ink-muted)}#close:hover{color:var(--ink)}
kbd{font:700 .9rem var(--font-sans);color:var(--ink);background:var(--bg-700);border-radius:4px;padding:.25rem .5rem}
.side{position:absolute;top:0;bottom:0;width:50%;z-index:2;display:flex;align-items:flex-end;padding:0 2.4rem 2.8rem;cursor:pointer}
#prisoner{left:0;--c:var(--prisoner)}#guard{right:0;--c:var(--guard);justify-content:flex-end}
.info{width:20rem;max-width:46%;transition:opacity .25s,transform .25s}
.dim .info{opacity:.65}.on .info{transform:translateY(-.5rem)}
h2{font-size:4rem;color:var(--c)}
.tag{display:inline-block;font-weight:700;font-size:.9rem;background:var(--c);color:var(--on-role);border-radius:4px;padding:.2rem .6rem;margin-bottom:.6rem}
.info>p{margin:.5rem 0 1rem}
.kit{display:flex;flex-wrap:wrap;margin:0 -.4rem .7rem 0}
.kit li{display:flex;align-items:center;background:rgba(34,42,50,.85);border-radius:4px;padding:.3rem .6rem;font-size:.9rem;margin:0 .4rem .4rem 0}
.kit svg{width:1.1rem;height:1.1rem;margin-right:.45rem;fill:none;stroke:var(--c);stroke-width:1.8;stroke-linecap:round;stroke-linejoin:round}
.seats{display:flex;margin:0 -.25rem .4rem 0}.seats i{height:.4rem;flex:1;margin-right:.25rem;background:rgba(143,156,169,.3);border-radius:1px}.seats i.f{background:var(--c)}
.bar{height:.4rem;background:rgba(143,156,169,.3);border-radius:1px;margin-bottom:.4rem}.bar i{display:block;height:100%;background:var(--c)}
.count{display:flex;justify-content:space-between;font-size:.9rem;color:var(--ink-muted);margin-bottom:1rem}.count b{color:var(--ink)}
.go{display:block;width:100%;min-height:3rem;border-radius:4px;background:var(--bg-700);font:700 1.25rem var(--font-display);text-align:center;transition:background .2s,color .2s}
.on .go{background:var(--c);color:var(--on-role)}
.go[disabled]{background:rgba(34,42,50,.7)!important;color:var(--ink-muted)!important;cursor:default}
.full{--c:#8F9CA9!important;cursor:default}.mine{cursor:default}
#ask{position:absolute;left:0;top:0;width:100%;height:100%;z-index:5;display:flex;align-items:center;justify-content:center;background:rgba(9,12,15,.6)}
#ask>div{width:28rem;background:var(--bg-800);border-radius:8px;padding:1.7rem;border:1px solid var(--line);animation:up .22s ease-out}
@keyframes up{from{transform:translateY(14px);opacity:0}}
h3{font-size:2.1rem}
#ask p{margin:.6rem 0 .9rem;color:var(--ink-muted)}
.lose li{display:flex;justify-content:space-between;padding:.5rem 0;border-bottom:1px solid var(--line)}.lose span{white-space:nowrap}.lose b{color:var(--alert);text-align:right;margin-left:1rem}
#ask .keep{color:var(--success);margin-bottom:0}
.row{display:flex;margin-top:1.2rem}
.row button{flex:1;min-height:3rem;border-radius:4px;background:var(--bg-700);font:700 1.2rem var(--font-display);text-align:center}.row button:hover{filter:brightness(1.15)}
.row #yes{background:var(--c);color:var(--on-role);margin-left:.6rem}
#toast{position:absolute;left:50%;top:6.5rem;transform:translateX(-50%);z-index:6;background:var(--c);color:var(--on-role);font-weight:700;border-radius:4px;padding:.55rem 1rem;transition:opacity .3s;white-space:nowrap}
#toast.off{opacity:0;pointer-events:none}
@media(max-aspect-ratio:5/4){.kit{display:none}.info{max-width:86%}}
]==],
js = [==[
(function () {
var $ = function (id) { return document.getElementById(id); };
var ICON = { pick: '<path d="M4 8c5-5 11-5 16 0M12 5v16"/>', cuffs: '<circle cx="7" cy="14" r="4"/><circle cx="17" cy="14" r="4"/><path d="M10 11l1-3h2l1 3"/>', bolt: '<path d="M13 3L5 14h6l-1 7 8-11h-6z"/>', wrench: '<path d="M14 7a4 4 0 015-4l-2 3 1 2 3-1a4 4 0 01-6 4l-8 9-3-3 9-8a4 4 0 011-2z"/>', helmet: '<path d="M4 15a8 8 0 0116 0v2h-6l-2-3H4z"/>' };
var T = {
  prisoner: { name: "Détenu", go: "Devenir détenu", text: "Mine, fabrique, fais le mur. Vous gagnez quand 2/3 des détenus sont dehors.", kit: [["pick", "Pioche"]] },
  guard: { name: "Gardien", go: "Devenir gardien", text: "Garde tout le monde dedans jusqu'à la fin de la manche.", kit: [["cuffs", "Menottes"], ["bolt", "Taser"], ["wrench", "Clé de réparation"], ["helmet", "Casque"]] },
  escaped: { name: "Évadé" }
};
var SIDES = ["prisoner", "guard"], S = null, focus = null, ask = null, wait = false, toastT;
function esc(s) { return String(s).replace(/[&<>"']/g, function (c) { return "&#" + c.charCodeAt(0) + ";"; }); }
function s(n) { return n > 1 ? "s" : ""; }

function seats() {
  var free = Math.max(0, S.max - S.guards), bar = "";
  if (S.max > 0 && S.max <= 16) {
    bar = '<div class="seats">';
    for (var i = 0; i < S.max; i++) bar += '<i class="' + (i < S.guards ? "f" : "") + '"></i>';
    bar += "</div>";
  } else if (S.max > 16) bar = '<div class="bar"><i style="width:' + Math.min(100, S.guards / S.max * 100) + '%"></i></div>';
  return bar + '<div class="count"><span><b>' + S.guards + " sur " + S.max + "</b> gardien" + s(S.max) + "</span><span>" + (free ? free + " place" + s(free) + " libre" + s(free) : "Complet") + "</span></div>";
}
function draw() {
  document.body.style.setProperty("--mine", "var(--" + S.team + ")");
  $("now").innerHTML = S.playing ? "Tu es <b>" + T[S.team].name.toLowerCase() + "</b>" : "Tu ne joues pas en ce moment";
  SIDES.forEach(function (k) {
    var t = T[k], mine = S.playing && S.team === k, full = k === "guard" && S.full, next = mine && S.classes;
    var text = !full ? t.text : S.max < 1 ? "Il faut au moins 2 détenus pour avoir un gardien." : "Complet : il faut 2 détenus pour 1 gardien. Une place se libère si un gardien part ou si des détenus arrivent.";
    $(k).className = "side" + (mine && !next ? " mine" : "") + (full ? " full" : "");
    $(k).firstElementChild.innerHTML = (mine ? '<span class="tag">Ton camp</span>' : "") + "<h2>" + t.name + "</h2><p>" + text + '</p><ul class="kit">' +
      t.kit.map(function (i) { return '<li><svg viewBox="0 0 24 24">' + ICON[i[0]] + "</svg>" + i[1] + "</li>"; }).join("") + "</ul>" +
      (k === "guard" ? seats() : '<div class="count"><span><b>' + S.prisoners + "</b> détenu" + s(S.prisoners) + "</span><span>Toujours ouvert</span></div>") +
      '<button class="go"' + ((mine && !next) || full ? " disabled" : "") + ">" + (next ? "Choisir ta classe" : mine ? "Tu y es déjà" : full ? "Aucune place" : t.go) + "</button>";
  });
  mark();
}
function mark() {
  SIDES.forEach(function (k) { $(k).classList.toggle("on", focus === k); $(k).classList.toggle("dim", !!focus && focus !== k); });
}
function setFocus(k) {
  if (ask || wait || focus === k) return;
  focus = k; mark();
  jb.focus(k || "");
}
function losses() {
  var has = S.lose && S.lose.length;
  $("askP").textContent = (S.team === "escaped" && ask === "prisoner" ? "Tu retournes en prison et tu repars de zéro." : "Tu repars de zéro dans l'autre camp.") + (has ? " Tu perds :" : " Tu n'as rien à perdre.");
  $("lose").innerHTML = has ? S.lose.map(function (l) { return "<li><span>" + esc(l[0]) + "</span><b>" + esc(l[1]) + "</b></li>"; }).join("") : "";
}
function choose(k) {
  if (!S || ask || wait) return;
  if (S.playing && S.team === k) { if (S.classes) jb.classes(); return; }
  if (k === "guard" && S.full) return;
  setFocus(k); ask = k; losses();
  $("ask").style.setProperty("--c", "var(--" + k + ")");
  $("askT").textContent = T[k].go + " ?";
  $("no").textContent = S.playing ? "Rester " + T[S.team].name.toLowerCase() : "Annuler";
  $("yes").textContent = T[k].go;
  $("ask").classList.remove("hidden");
}
function cancel() { ask = null; $("ask").classList.add("hidden"); }
function toast(text, color) {
  $("toast").style.setProperty("--c", "var(--" + color + ")"); $("toast").textContent = text; $("toast").classList.remove("off");
  clearTimeout(toastT); toastT = setTimeout(function () { $("toast").classList.add("off"); }, 3000);
}
SIDES.forEach(function (k) {
  $(k).addEventListener("mouseenter", function () { setFocus(k); });
  $(k).addEventListener("click", function () { choose(k); });
});
document.addEventListener("mouseleave", function () { setFocus(null); });
$("no").onclick = cancel;
$("yes").onclick = function () { var k = ask; cancel(); wait = true; setTimeout(function () { wait = false; }, 1500); jb.join(k); };
$("ask").onclick = function (e) { if (e.target === this) cancel(); };
$("close").onclick = function () { jb.close(); };

JB.on("f4", function (d) {
  S = d;
  if (ask && ((ask === "guard" && S.full) || S.team === ask)) cancel();
  if (ask) losses();
  draw();
});
JB.on("joined", function (d) { wait = true; toast("Tu es maintenant " + T[d.id].name.toLowerCase(), d.id); });
JB.on("refused", function (d) { wait = false; toast(d.text, "alert"); });
})();
]==],
}

