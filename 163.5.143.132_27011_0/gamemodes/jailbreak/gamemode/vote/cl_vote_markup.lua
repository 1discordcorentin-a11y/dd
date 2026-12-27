-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/vote/cl_vote_markup.lua
-- HTML / CSS / JS of the vote window. Data and actions: cl_vote.lua
JailBreak.VoteMarkup = {
body = [==[
<header><h1>Vote pour BUSTED</h1><div id="purse"><span>Tes coins</span><b id="coins">0</b></div><button id="close">Fermer</button></header>
<aside>
  <div id="reward"><b id="gain"></b><span>par vote, toutes les 2 heures</span></div>
  <ol>
    <li>Résous la vérification, puis clique sur «&nbsp;Voter&nbsp;».</li>
    <li>Reviens ici et clique sur «&nbsp;J'ai voté&nbsp;».</li>
  </ol>
  <button id="claim">J'ai voté</button>
  <p id="msg"></p>
  <section id="rank"><h2>Meilleurs voteurs du mois</h2><div id="top"></div><p id="mine"></p></section>
  <p id="help">«&nbsp;Votre pseudo&nbsp;» doit contenir ton SteamID, il est déjà rempli. S'il est vide, colle-le :</p>
  <button id="copy"><span id="sid"></span><em id="copied">Copier</em></button>
  <p id="cmd">Pour rouvrir ce menu : <b>/vote</b> dans le chat</p>
  <button id="steam">La page ne marche pas ? Ouvrir dans Steam</button>
</aside>
<div id="site">Chargement de Top-Serveurs…</div>
]==],
css = [==[
html{font-size:calc(100vh / 48)}
body{background:var(--bg-900);border:1px solid var(--line);border-radius:6px;font-weight:500;font-size:1rem}
button{font:700 1.1rem var(--font-display);color:var(--ink);background:var(--bg-700);border:0;border-radius:4px;cursor:pointer}
button:hover{background:var(--line)}
header{position:absolute;top:0;left:0;right:0;height:10%;padding:0 1%;display:flex;align-items:center}
h1{font:700 2.2rem var(--font-display);margin:0 auto 0 0}
#purse{display:flex;align-items:baseline;margin-right:1.6rem;color:var(--ink-muted)}
#purse b{font:700 1.7rem var(--font-display);color:var(--warning);margin-left:.6rem}
#close{height:2.4rem;padding:0 1.1rem}
aside{position:absolute;top:10%;left:1%;width:25%;height:88%;display:flex;flex-direction:column}
#site{position:absolute;top:10%;left:27%;width:72%;height:88%;background:var(--bg-800);color:var(--ink-muted);display:flex;align-items:center;justify-content:center}
#reward{background:var(--bg-800);border-radius:4px;padding:.8rem 1rem}
#reward b{display:block;font:700 2.4rem/1.1 var(--font-display);color:var(--warning)}
#reward span{color:var(--ink-muted)}
ol{list-style:none;counter-reset:n;margin:1.2rem 0;padding:0}
li{counter-increment:n;position:relative;padding-left:2.2rem;margin-bottom:1rem;line-height:1.4}
li:before{content:counter(n);position:absolute;left:0;top:-.1rem;font:700 1.5rem/1.2 var(--font-display);color:var(--warning)}
#copy{display:flex;justify-content:space-between;align-items:center;flex:none;width:100%;height:2.4rem;padding:0 .8rem}
#help,#cmd{flex:none;margin:.8rem 0 .5rem;line-height:1.4;color:var(--ink-muted)}
#cmd{margin-bottom:0}#cmd b{color:var(--warning)}
#copy span{font:700 .95rem var(--font-sans)}
#copy em{font-style:normal;color:var(--warning)}
#claim{flex:none;height:3.2rem;font-size:1.4rem;background:var(--warning);color:var(--on-role)}
#claim:hover{background:#ffd76a}
#claim:disabled{background:var(--bg-700);color:var(--ink-muted);cursor:default}
#msg{flex:none;min-height:2.8rem;margin:.7rem 0;line-height:1.4;color:var(--ink-muted)}
#msg.ok{color:var(--success)}#msg.bad{color:var(--alert)}
#rank{flex:1;min-height:0;overflow-y:auto}
h2{font:700 1.2rem var(--font-display);margin:0 0 .4rem}
.row{display:flex;padding:.35rem 0;border-top:1px solid var(--line)}
.row span{flex:1;min-width:0;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.row b{font:700 1.1rem var(--font-display);margin-left:.8rem}
#mine{margin:.5rem 0 0;color:var(--ink-muted)}
#steam{flex:none;height:2.4rem;margin-top:.8rem;font-size:1rem;color:var(--ink-muted)}
]==],
js = [==[
(function () {
  function $(id) { return document.getElementById(id); }
  function esc(t) { return String(t == null ? "" : t).replace(/[&<>"']/g, function (c) { return "&#" + c.charCodeAt(0) + ";"; }); }
  function pad(n) { return (n < 10 ? "0" : "") + n; }
  var until = 0, ready = true, busy = 0, topSig = "";

  function button() {
    var now = Date.now(), left = Math.ceil((until - now) / 1000), b = $("claim");
    var text = "J'ai voté", off = false;
    if (!ready) { text = "Bientôt disponible"; off = true; }
    else if (left > 0) { text = "Prochain vote dans " + Math.floor(left / 3600) + ":" + pad(Math.floor(left / 60) % 60) + ":" + pad(left % 60); off = true; }
    else if (busy > now) { text = "Vérification…"; off = true; }
    if (b.textContent !== text) b.textContent = text;
    b.disabled = off;
  }
  setInterval(button, 500);

  $("close").onclick = function () { jb.close(); };
  $("steam").onclick = function () { jb.steam(); };
  $("copy").onclick = function () {
    jb.copy();
    $("copied").textContent = "Copié";
    setTimeout(function () { $("copied").textContent = "Copier"; }, 2000);
  };
  $("claim").onclick = function () {
    busy = Date.now() + 45000; // the server always answers, this only frees the button if the answer is lost
    $("msg").textContent = "";
    button();
    jb.claim();
  };

  JB.on("vote", function (s) {
    $("coins").textContent = s.coins;
    $("gain").textContent = "+" + s.reward + " coins";
    $("sid").textContent = s.sid;
    until = Date.now() + s.next * 1000;
    ready = s.ready;
    if (s.msg) {
      busy = 0;
      $("msg").textContent = s.msg;
      $("msg").className = s.ok ? "ok" : "bad";
    }
    var sig = JSON.stringify(s.top);
    if (sig !== topSig) {
      topSig = sig;
      $("top").innerHTML = (Array.isArray(s.top) ? s.top : []).map(function (r) { return '<div class="row"><span>' + esc(r.name) + "</span><b>" + esc(r.n) + "</b></div>"; }).join("") ||
        '<div class="row"><span>Personne pour l\'instant</span></div>';
    }
    $("mine").textContent = s.mine ? "Toi : " + s.mine + (s.mine > 1 ? " votes" : " vote") + " ce mois-ci" : "";
    button();
  });
})();
]==],
}

