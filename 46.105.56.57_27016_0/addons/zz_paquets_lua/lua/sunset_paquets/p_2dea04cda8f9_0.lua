-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_2dea04cda8f9.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/sunseteasy_slogs/lua/","slogs/cl_html.lua",[=[
--[[
    Sunset Logs - la page HTML du panneau (clients 64 bits), dans le style des menus Sunset (F4)

    Chargée par cl_menu_html.lua : __PAYLOAD__ est remplacé par l'état de départ (JSON).
    Le JS parle au Lua par l'objet « slogs » (DHTML:AddFunction), le Lua au JS par SL.* :
      SL.recu(nom)   lit window.__sl (JSON envoyé en morceaux) et appelle SL[nom](données)
      SL.t(...)      15 fois par seconde pendant un replay : temps, lecture, vitesse, caméra
      SL.echap()     Échap : ferme le menu ouvert, la recherche avancée ou le replay
    Texte enrichi : les codes \1 à \6 arrivent en caractères U+E001 à U+E006.
]]

SLogs = SLogs or {}
SLogs.HTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<style>
:root{--bg0:#0a0d1c;--bg1:#0f1326;--card:rgba(255,255,255,.035);--card2:rgba(255,255,255,.07);--stroke:rgba(255,255,255,.08);--stroke2:rgba(255,255,255,.16);--txt:#eef0ff;--txt2:#d6daf0;--muted:#9aa0c3;--muted2:#6e7494;--acc1:#ffb155;--acc2:#ff7a48;--acc3:#ff4d6d;--grad:linear-gradient(135deg,#ffb155,#ff7a48 45%,#ff4d6d);--green:#2ee6a8;--red:#ff5d6c;--gold:#ffc24b}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(min(100vh / 52, 100vw / 82))}
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;width:100vw;height:100vh;overflow:hidden;color:var(--txt);background:transparent;font-size:.8rem}
button{font-family:inherit;cursor:pointer;border:none;background:none;color:inherit;font-size:inherit}
input{font-family:inherit;-webkit-user-select:text;user-select:text}
::-webkit-scrollbar{width:.45rem;height:.45rem}::-webkit-scrollbar-track{background:transparent}
::-webkit-scrollbar-thumb{background:rgba(255,255,255,.12);border-radius:1rem}::-webkit-scrollbar-thumb:hover{background:rgba(255,255,255,.25)}
#dim{position:absolute;left:0;top:0;right:0;bottom:0;background:radial-gradient(ellipse at 50% 40%,rgba(10,13,28,.62),rgba(4,6,14,.88));opacity:0;animation:fIn .25s ease forwards}
@keyframes fIn{to{opacity:1}}
#win{position:absolute;left:50%;top:50%;width:80rem;height:47rem;transform:translate(-50%,-50%);display:flex;border-radius:1.2rem;overflow:hidden;background:linear-gradient(160deg,#141a36 0%,#0d1024 55%,#120f22 100%);border:1px solid var(--stroke);box-shadow:0 2.5rem 6rem rgba(0,0,0,.65);animation:pop .3s cubic-bezier(.2,.85,.3,1.1) forwards}
@keyframes pop{0%{opacity:0;transform:translate(-50%,-48%) scale(.95)}100%{opacity:1;transform:translate(-50%,-50%) scale(1)}}
#win:before{content:'';position:absolute;width:30rem;height:30rem;left:-12rem;top:-14rem;background:radial-gradient(circle,rgba(255,122,72,.13),transparent 65%);pointer-events:none}
#win:after{content:'';position:absolute;width:34rem;height:34rem;right:-14rem;bottom:-16rem;background:radial-gradient(circle,rgba(120,80,255,.11),transparent 65%);pointer-events:none}
body.closing #dim{animation:fOut .2s ease forwards}body.closing #win{animation:popOut .2s ease forwards}
@keyframes fOut{to{opacity:0}}@keyframes popOut{to{opacity:0;transform:translate(-50%,-52%) scale(.96)}}
/* ---------- colonne des catégories ---------- */
#side{width:15.5rem;flex-shrink:0;background:rgba(7,9,20,.55);border-right:1px solid var(--stroke);display:flex;flex-direction:column;position:relative;z-index:2}
#brand{display:flex;align-items:center;gap:.7rem;padding:1.15rem 1.1rem .9rem}
#brand .ico{width:2.4rem;height:2.4rem;border-radius:.75rem;background:var(--grad);display:flex;align-items:center;justify-content:center;box-shadow:0 .4rem 1.2rem rgba(255,99,79,.35);flex-shrink:0}
#brand .ico svg{width:1.3rem;height:1.3rem;color:#fff}
#brand b{display:block;font-size:1.05rem;font-weight:800}
#brand span{font-size:.62rem;color:var(--muted);font-weight:800;letter-spacing:.18em;text-transform:uppercase}
#srv{margin-left:auto;font-size:.6rem;font-weight:800;letter-spacing:.08em;padding:.25rem .5rem;border-radius:.45rem;background:rgba(46,230,168,.14);color:var(--green);border:1px solid rgba(46,230,168,.3)}
#srv.dev{background:rgba(255,194,75,.14);color:var(--gold);border-color:rgba(255,194,75,.35)}
#mods{flex:1;overflow-y:auto;padding:.2rem .8rem .8rem}
.grp{font-size:.6rem;font-weight:800;letter-spacing:.14em;text-transform:uppercase;color:var(--muted2);margin:1rem .55rem .4rem}
.mod{display:flex;align-items:center;gap:.6rem;padding:.55rem .65rem;border-radius:.6rem;color:var(--muted);font-weight:700;font-size:.8rem;cursor:pointer;transition:background .12s,color .12s;margin-bottom:.12rem;position:relative}
.mod:hover{color:var(--txt);background:var(--card2)}
.mod .dot{width:.55rem;height:.55rem;border-radius:50%;flex-shrink:0}
.mod .n{margin-left:auto;font-size:.68rem;font-weight:700;color:var(--muted2)}
.mod.on{color:#fff}
.mod.on:before{content:'';position:absolute;left:0;top:.45rem;bottom:.45rem;width:.18rem;border-radius:.2rem;background:var(--c)}
.mod.on .n{color:var(--txt2)}
.mod.all.on{background:var(--grad);box-shadow:0 .4rem 1.3rem rgba(255,99,79,.3)}
.mod.all.on:before{display:none}.mod.all.on .n{color:#fff}
#aide{padding:.8rem 1.1rem 1.1rem;font-size:.66rem;color:var(--muted2);line-height:1.5;border-top:1px solid var(--stroke)}
#aide b{color:var(--muted)}
/* ---------- partie principale ---------- */
#main{flex:1;min-width:0;display:flex;flex-direction:column;position:relative;z-index:1}
#top{height:4.4rem;flex-shrink:0;display:flex;align-items:center;gap:.8rem;padding:0 1.3rem;border-bottom:1px solid var(--stroke);background:rgba(255,255,255,.015)}
#tAv{width:2.3rem;height:2.3rem;border-radius:50%;overflow:hidden;flex-shrink:0;display:none;background:var(--card2);align-items:center;justify-content:center;font-weight:800;font-size:.8rem;border:2px solid rgba(255,177,85,.6)}
#tAv img{width:100%;height:100%;object-fit:cover}
#tTxt{flex:1;min-width:0}
#tTitre{font-size:1.2rem;font-weight:800;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#tSous{font-size:.72rem;color:var(--muted);font-weight:600;margin-top:.1rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.live{display:flex;align-items:center;gap:.5rem;padding:.5rem .85rem;border-radius:.65rem;background:rgba(46,230,168,.1);border:1px solid rgba(46,230,168,.3);color:var(--green);font-weight:800;font-size:.74rem;white-space:nowrap}
.live i{width:.5rem;height:.5rem;border-radius:50%;background:var(--green);box-shadow:0 0 .6rem var(--green);animation:pulse 1.4s ease-in-out infinite}
@keyframes pulse{50%{opacity:.25}}
.btn{display:inline-flex;align-items:center;justify-content:center;gap:.45rem;padding:.55rem .9rem;border-radius:.65rem;background:var(--card2);border:1px solid var(--stroke);font-weight:700;font-size:.76rem;color:var(--txt2);white-space:nowrap;transition:all .12s}
.btn:hover{color:#fff;border-color:var(--stroke2);background:rgba(255,255,255,.1)}
.btn.on{background:var(--grad);border-color:transparent;color:#fff;box-shadow:0 .3rem 1rem rgba(255,99,79,.3)}
.btn.plein{background:var(--grad);border-color:transparent;color:#fff}
.btn svg{width:.95rem;height:.95rem}
.icoBtn{width:2.3rem;height:2.3rem;border-radius:.65rem;background:var(--card2);border:1px solid var(--stroke);color:var(--muted);display:flex;align-items:center;justify-content:center;flex-shrink:0;transition:all .12s}
.icoBtn svg{width:1rem;height:1rem}
#close:hover{background:rgba(255,93,108,.18);color:var(--red);border-color:rgba(255,93,108,.45)}
#bar{display:flex;gap:.6rem;padding:.9rem 1.3rem .5rem;position:relative}
.search{flex:1;display:flex;align-items:center;gap:.55rem;background:var(--card);border:1px solid var(--stroke);border-radius:.7rem;padding:0 .85rem;height:2.5rem;transition:border-color .15s}
.search:focus-within{border-color:rgba(255,177,85,.55)}
.search svg{width:1rem;height:1rem;color:var(--muted);flex-shrink:0}
.search input{flex:1;min-width:0;background:transparent;border:none;outline:none;color:var(--txt);font-size:.82rem;font-weight:600}
.search input::placeholder{color:var(--muted2)}
#per{height:2.5rem;min-width:6.5rem}
#sug{position:absolute;left:1.3rem;top:3.5rem;width:22rem;background:#171c38;border:1px solid var(--stroke2);border-radius:.75rem;padding:.3rem;box-shadow:0 1rem 2.5rem rgba(0,0,0,.55);z-index:20;display:none}
.sg{display:flex;align-items:center;gap:.6rem;padding:.45rem .55rem;border-radius:.55rem;cursor:pointer}
.sg:hover,.sg.sel{background:var(--card2)}
.sg b{font-size:.8rem;flex:1;min-width:0;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.sg span{font-size:.7rem;font-weight:700}
.av{width:1.7rem;height:1.7rem;border-radius:50%;background:var(--card2);display:flex;align-items:center;justify-content:center;font-size:.62rem;font-weight:800;color:var(--muted);overflow:hidden;flex-shrink:0}
.av img{width:100%;height:100%;object-fit:cover}
#chips{display:flex;flex-wrap:wrap;gap:.4rem;padding:0 1.3rem .55rem;min-height:2.1rem;align-items:center}
.chip{display:inline-flex;align-items:center;gap:.45rem;padding:.3rem .45rem .3rem .7rem;border-radius:2rem;font-size:.72rem;font-weight:700;background:var(--cb);border:1px solid var(--cc);cursor:pointer}
.chip i{font-style:normal;width:1.1rem;height:1.1rem;border-radius:50%;display:flex;align-items:center;justify-content:center;font-size:.62rem;background:rgba(0,0,0,.25);color:var(--muted)}
.chip:hover i{background:var(--red);color:#fff}
.hint{font-size:.72rem;color:var(--muted2);font-weight:600}
/* ---------- liste ---------- */
#list{flex:1;min-height:0;overflow-y:auto;padding:0 1rem 0 1.3rem}
.row{display:flex;align-items:flex-start;gap:.8rem;padding:.55rem .7rem;border-radius:.55rem;position:relative}
.row:nth-child(even){background:rgba(255,255,255,.035)}
.row:hover{background:rgba(255,255,255,.075)}
.row.neuf{animation:neuf 3.5s ease-out}
@keyframes neuf{0%{background:rgba(46,230,168,.22)}100%{}}
.tm{width:4.6rem;flex-shrink:0;font-size:.72rem;font-weight:600;color:var(--muted);padding-top:.12rem;font-variant-numeric:tabular-nums}
.tag{width:7.2rem;flex-shrink:0;font-size:.64rem;font-weight:800;padding:.22rem .5rem;border-radius:.4rem;text-align:center;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.tx{flex:1;min-width:0;font-size:.8rem;line-height:1.5;color:var(--txt2);font-weight:500;word-wrap:break-word;-webkit-user-select:text;user-select:text}
.pl{font-weight:800;color:#fff;cursor:pointer;border-radius:.25rem}
.pl:hover{color:var(--acc1);text-decoration:underline}
.jb{color:var(--muted);font-size:.72rem;font-weight:600}
.k4{color:var(--acc1);font-weight:700}.k5{color:var(--green);font-weight:800}.k6{color:var(--red);font-weight:700}
.rv{flex-shrink:0;padding:.3rem .65rem;border-radius:.5rem;background:var(--grad);color:#fff;font-weight:800;font-size:.68rem;white-space:nowrap;box-shadow:0 .2rem .8rem rgba(255,99,79,.25)}
.rv:hover{filter:brightness(1.12)}
#vide{padding:4rem 1rem;text-align:center;color:var(--muted);font-weight:700;font-size:.95rem;display:none}
#vide small{display:block;margin-top:.4rem;font-size:.75rem;color:var(--muted2);font-weight:600}
#foot{height:2.3rem;flex-shrink:0;display:flex;align-items:center;gap:.6rem;padding:0 1.3rem;border-top:1px solid var(--stroke);font-size:.68rem;color:var(--muted2);font-weight:600}
#foot .r{margin-left:auto;color:var(--acc1)}
/* ---------- menu, bulle ---------- */
#menu{position:absolute;z-index:50;min-width:15rem;background:#171c38;border:1px solid var(--stroke2);border-radius:.75rem;padding:.3rem;box-shadow:0 1rem 2.5rem rgba(0,0,0,.6);display:none}
#menu .mh{padding:.45rem .6rem .35rem;font-size:.66rem;font-weight:800;color:var(--muted2);letter-spacing:.08em;text-transform:uppercase;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;max-width:20rem}
#menu .mi{display:flex;align-items:center;gap:.55rem;padding:.5rem .6rem;border-radius:.5rem;font-size:.78rem;font-weight:700;color:var(--txt2);cursor:pointer;white-space:nowrap}
#menu .mi:hover{background:var(--card2);color:#fff}
#menu .mi.fort{color:var(--acc1)}
#menu .ms{height:1px;background:var(--stroke);margin:.3rem .2rem}
#toast{position:absolute;left:50%;bottom:2rem;transform:translateX(-50%);background:#2a1420;border:1px solid rgba(255,93,108,.5);color:#ffd4d8;padding:.7rem 1.1rem;border-radius:.7rem;font-weight:700;font-size:.8rem;z-index:60;display:none;box-shadow:0 1rem 2.5rem rgba(0,0,0,.5)}
/* ---------- recherche avancée ---------- */
#adv{position:absolute;left:0;right:0;top:4.4rem;bottom:0;background:linear-gradient(160deg,#121733,#0d1024);z-index:15;padding:1.4rem 1.6rem;overflow-y:auto;display:none}
#adv h2{font-size:1.15rem;font-weight:800;margin-bottom:1.1rem}
.fl{margin-bottom:1rem;max-width:44rem}
.fl label{display:block;font-size:.78rem;font-weight:800;margin-bottom:.4rem}
.fl label small{color:var(--muted2);font-weight:600;margin-left:.4rem}
.fl .ln{display:flex;gap:.5rem;align-items:center}
.inp{flex:1;height:2.3rem;background:var(--card);border:1px solid var(--stroke);border-radius:.6rem;padding:0 .75rem;color:var(--txt);font-size:.8rem;font-weight:600;outline:none}
.inp:focus{border-color:rgba(255,177,85,.55)}
.inp.err{border-color:var(--red)}
.inp.court{flex:0 0 5.5rem;text-align:center}
select.inp{flex:0 0 13rem;cursor:pointer}
select.inp option{background:#151a33}
.pills{display:flex;flex-wrap:wrap;gap:.4rem}
.pill{padding:.38rem .75rem;border-radius:2rem;background:var(--card);border:1px solid var(--stroke);font-size:.72rem;font-weight:700;color:var(--muted);cursor:pointer;display:inline-flex;align-items:center;gap:.4rem}
.pill .dot{width:.45rem;height:.45rem;border-radius:50%}
.pill.on{color:#fff;border-color:var(--cc,rgba(255,177,85,.7));background:var(--cb,rgba(255,177,85,.18))}
#advBtns{display:flex;gap:.6rem;margin-top:1.4rem}
/* ---------- replay d'un combat ---------- */
#cv{position:absolute;left:0;right:0;top:4.4rem;bottom:0;z-index:10;display:none;flex-direction:column;padding:.8rem 1.1rem 1rem;background:linear-gradient(160deg,#111631,#0d1024)}
#cvTop{display:flex;align-items:center;gap:.8rem;margin-bottom:.7rem}
#cvTitre{font-size:.9rem;font-weight:800;flex:1;min-width:0;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#cvMap{font-size:.7rem;color:var(--red);font-weight:700}
#cvBody{flex:1;min-height:0;display:flex;gap:.9rem}
#cvG{flex:1;min-width:0;display:flex;flex-direction:column}
#vue{flex:1;min-height:0;border-radius:.7rem;background:#05070f;border:1px solid var(--stroke2);display:flex;align-items:center;justify-content:center;color:var(--muted);font-weight:700;font-size:.9rem;text-align:center;padding:1rem}
#vue.err{color:var(--red)}
#ctrl{display:flex;align-items:center;gap:.4rem;margin-top:.6rem;flex-wrap:wrap}
#ctrl .btn{padding:.42rem .7rem;font-size:.7rem}
#bLire{min-width:5.6rem}
#moment{font-size:.7rem;font-weight:800;margin-left:.4rem;white-space:nowrap}
#ctrl .sp{flex:1}
#tl{margin-top:.55rem;cursor:pointer;padding:.9rem 0 .3rem;position:relative}
#tlTr{height:.4rem;border-radius:.3rem;background:rgba(255,255,255,.08);position:relative}
#tlAvant{position:absolute;left:0;top:0;bottom:0;background:rgba(255,194,75,.22);border-radius:.3rem 0 0 .3rem}
#tlProg{position:absolute;left:0;top:0;bottom:0;background:var(--grad);border-radius:.3rem;opacity:.85}
#tlKnob{position:absolute;top:50%;width:.95rem;height:.95rem;border-radius:50%;background:#fff;transform:translate(-50%,-50%);box-shadow:0 0 .6rem rgba(255,177,85,.8)}
.mk{position:absolute;width:2px;transform:translateX(-50%)}
.mk.tir{top:-.45rem;height:.35rem;opacity:.55}
.mk.deg{top:.5rem;height:.45rem}
.mk.mort{top:.45rem;width:auto;color:var(--red);font-size:.75rem;font-weight:800;line-height:1}
.mk.zero{top:-.6rem;height:1.6rem;background:var(--muted)}
#tlInfo{display:flex;justify-content:space-between;font-size:.66rem;font-weight:700;color:var(--muted);margin-top:.85rem}
#tlInfo .a{color:var(--gold)}
#cvD{width:19rem;flex-shrink:0;overflow-y:auto;padding-right:.2rem}
.sec{font-size:.6rem;font-weight:800;letter-spacing:.14em;text-transform:uppercase;color:var(--muted2);margin:.2rem 0 .45rem}
.pc{border-radius:.7rem;background:var(--card);border:1px solid var(--stroke);padding:.6rem .7rem .6rem .85rem;margin-bottom:.45rem;cursor:pointer;position:relative;transition:background .12s}
.pc:before{content:'';position:absolute;left:0;top:.6rem;bottom:.6rem;width:.2rem;border-radius:.2rem;background:var(--c)}
.pc:hover{background:var(--card2)}
.pc.sel{border-color:var(--c);background:rgba(255,255,255,.06)}
.pc.mort{background:rgba(255,93,108,.08)}
.pcH{display:flex;align-items:center;gap:.55rem}
.pcH .av{width:2rem;height:2rem}
.pcN{flex:1;min-width:0}
.pcN b{display:block;font-size:.8rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.pcN span{font-size:.68rem;font-weight:700}
.pcE{font-size:.66rem;font-weight:800;text-align:right;white-space:nowrap}
.hp{height:.3rem;border-radius:.2rem;background:rgba(255,255,255,.08);margin:.5rem 0 .35rem;overflow:hidden}
.hp i{display:block;height:100%;width:100%;background:var(--green);border-radius:.2rem;transition:width .15s}
.pcS{font-size:.68rem;color:var(--txt2);font-weight:600;line-height:1.45}
.pcS2{font-size:.66rem;color:var(--muted);font-weight:600}
.tem{font-size:.72rem;color:var(--txt2);padding:.3rem .5rem;border-radius:.4rem;cursor:pointer;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.tem:hover{background:var(--card2)}
.ev{padding:.4rem .5rem;border-radius:.5rem;cursor:pointer;margin-bottom:.12rem}
.ev:hover{background:var(--card2)}
.ev.now{background:rgba(255,177,85,.14)}
.ev.tue{background:rgba(255,93,108,.12)}
.ev.tue.now{background:rgba(255,93,108,.26)}
.evH{display:flex;align-items:baseline;gap:.4rem;font-size:.72rem;font-weight:800}
.evH .t{color:var(--muted);font-weight:600;font-size:.64rem;width:2.6rem;flex-shrink:0}
.evH .nm{flex:1;min-width:0;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.evH .d{color:var(--red)}
.evB{font-size:.64rem;color:var(--muted);font-weight:600;margin-left:3rem}
.ev.tue .evB{color:var(--red)}
</style>
</head>
<body>
<div id="dim"></div>
<div id="win">
  <div id="side">
    <div id="brand"><div class="ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M14 3H6a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V9z"/><path d="M14 3v6h6M8 13h8M8 17h5"/></svg></div><div><b>Logs</b><span>Staff</span></div><div id="srv"></div></div>
    <div id="mods"></div>
    <div id="aide"><b>Ctrl + clic</b> : plusieurs catégories.<br>Clic sur un nom : ses logs. Clic droit : plus d'options.<br>Les logs sont effacés au bout de 24 h.</div>
  </div>
  <div id="main">
    <div id="top">
      <div id="tAv"></div>
      <div id="tTxt"><div id="tTitre">Tous les logs</div><div id="tSous"></div></div>
      <div class="live" title="Les nouveaux logs arrivent en haut tout seuls"><i></i>En direct</div>
      <button class="btn" id="bAdv"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round"><path d="M4 6h16M7 12h10M10 18h4"/></svg>Recherche avancée</button>
      <button class="icoBtn" id="close" title="Fermer (Échap)"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><path d="M6 6l12 12M18 6L6 18"/></svg></button>
    </div>
    <div id="bar">
      <div class="search"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round"><circle cx="11" cy="11" r="7"/><path d="M20 20l-3.5-3.5"/></svg><input id="q" placeholder="Rechercher : un nom, un mot, un SteamID…" autocomplete="off" spellcheck="false"></div>
      <button class="btn" id="per"></button>
      <div id="sug"></div>
    </div>
    <div id="chips"></div>
    <div id="list"></div>
    <div id="vide">Aucun log ne correspond.<small>Change les filtres ou la période.</small></div>
    <div id="foot"><span id="fL"></span><span class="r" id="fR"></span></div>
    <div id="adv"></div>
    <div id="cv">
      <div id="cvTop"><button class="btn" id="cvRet">‹ Retour aux logs</button><div id="cvTitre"></div><div id="cvMap"></div></div>
      <div id="cvBody">
        <div id="cvG">
          <div id="vue">Chargement de la scène…</div>
          <div id="ctrl">
            <button class="btn plein" id="bLire">▶ Lire</button>
            <button class="btn vit" data-v="0.25">0.25×</button><button class="btn vit" data-v="0.5">0.5×</button><button class="btn vit" data-v="1">1×</button><button class="btn vit" data-v="2">2×</button><button class="btn vit" data-v="4">4×</button>
            <span id="moment"></span><span class="sp"></span>
            <button class="btn opt" data-o="rayons" title="Voir les joueurs à travers les murs">À travers les murs</button><button class="btn opt" data-o="temoins">Témoins</button><button class="btn opt" data-o="traces">Traces</button><button class="btn" id="bRecadrer">Recadrer</button>
          </div>
          <div id="tl"><div id="tlTr"><div id="tlAvant"></div><div id="tlProg"></div><div id="tlMk"></div><div id="tlKnob"></div></div><div id="tlInfo"><span id="tlL"></span><span id="tlR"></span></div></div>
        </div>
        <div id="cvD"></div>
      </div>
    </div>
  </div>
</div>
<div id="menu"></div>
<div id="toast"></div>
<script>
var P=__PAYLOAD__;
var $=function(i){return document.getElementById(i)};
function A(x){return Array.isArray(x)?x:[]}
function appel(n){var a=[].slice.call(arguments,1),G=window.slogs;try{if(G&&G[n])G[n].apply(G,a)}catch(e){}}
var MODS={},ORDRE=[];A(P.mods).forEach(function(m){MODS[m.id]=m;ORDRE.push(m.id)});
var st={f:{mods:[],s1:'',n1:'',s2:'',n2:'',txt:'',depuis:0,jusqua:0,per:''},compte:{},lignes:[],suite:false,charge:true,attente:true,ms:null,
  joueurs:A(P.joueurs),av:{},avDemande:{},cb:null,menu:false,adv:false,sugI:-1,niveau:-1};
A(P.compte).forEach(function(c){st.compte[c[0]]=c[1]});
function E(s){return String(s==null?'':s).replace(/[&<>"']/g,function(c){return{'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]})}
function rgba(h,a){var n=parseInt(h.slice(1),16);return'rgba('+(n>>16&255)+','+(n>>8&255)+','+(n&255)+','+a+')'}
function nb(n){return String(n).replace(/\B(?=(\d{3})+(?!\d))/g,' ')}
function deux(n){return(n<10?'0':'')+n}
function heure(t){var d=new Date(t*1000),now=new Date(),h=deux(d.getHours())+':'+deux(d.getMinutes())+':'+deux(d.getSeconds());
  if(d.toDateString()===now.toDateString())return h;var y=new Date(now.getTime()-864e5);if(d.toDateString()===y.toDateString())return'hier '+h;return deux(d.getDate())+'/'+deux(d.getMonth()+1)+' '+h}
function ilya(t){var n=Math.max(0,Math.floor(Date.now()/1000-t));if(n<60)return"à l'instant";if(n<3600)return'il y a '+Math.floor(n/60)+' min';return'il y a '+Math.floor(n/3600)+' h '+deux(Math.floor(n%3600/60))}
function niveau(){var n=st.menu||st.adv||$('sug').style.display==='block'?1:(st.cb?2:0);if(n!==st.niveau){st.niveau=n;appel('Etat',n)}}
/* ---------- texte enrichi ---------- */
function seg(s){var r=[],i=0,n=s.length;while(i<n){var a=-1;for(var j=i;j<n;j++){var c=s.charCodeAt(j);if(c===0xE001||c===0xE004||c===0xE005||c===0xE006){a=j;break}}
  if(a<0){r.push({k:0,t:s.slice(i)});break}if(a>i)r.push({k:0,t:s.slice(i,a)});var b=s.indexOf('',a+1);if(b<0){r.push({k:0,t:s.slice(a+1)});break}
  var x=s.slice(a+1,b),k=s.charCodeAt(a)-0xE000;if(k===1){var p=x.split('');if(p.length>1)r.push({k:1,sid:p[0],t:p[1],job:p[2]||''});else r.push({k:1,sid:'',t:x,job:''})}else r.push({k:k,t:x});i=b+1}return r}
function brut(s){return seg(s).map(function(g){return g.k===1?g.t+(g.job?' ('+g.job+')':''):g.t}).join('')}
function rendreTexte(s){return seg(s).map(function(g){if(g.k===1){return'<span class="pl" data-sid="'+E(g.sid)+'" data-n="'+E(g.t)+'">'+E(g.t)+'</span>'+(g.job?' <span class="jb">('+E(g.job)+')</span>':'')}
  if(g.k===0)return E(g.t);return'<span class="k'+g.k+'">'+E(g.t)+'</span>'}).join('')}
/* ---------- avatars ---------- */
function initiales(n){n=String(n||'?').trim();var p=n.split(/\s+/);return((p[0]||'?')[0]+(p[1]?p[1][0]:'')).toUpperCase()}
function avatar(sid,nom){if(!sid||sid==='0')return'<div class="av">'+E(initiales(nom))+'</div>';
  if(st.av[sid])return'<div class="av"><img src="'+E(st.av[sid])+'"></div>';if(!st.avDemande[sid]){st.avDemande[sid]=1;appel('Avatar',sid)}
  return'<div class="av" data-av="'+E(sid)+'">'+E(initiales(nom))+'</div>'}
/* ---------- catégories ---------- */
function total(){var n=0;for(var k in st.compte)n+=st.compte[k];return n}
function rendreMods(){var h='',f=st.f;h+='<div class="mod all'+(f.mods.length?'':' on')+'" data-m="0"><span>Tous les logs</span><span class="n">'+nb(total())+'</span></div>';
  A(P.groupes).forEach(function(g){h+='<div class="grp">'+E(g)+'</div>';ORDRE.forEach(function(id){var m=MODS[id];if(m.groupe!==g)return;var on=f.mods.indexOf(id)>=0;
    h+='<div class="mod'+(on?' on':'')+'" data-m="'+id+'" style="--c:'+m.c+(on?';background:'+rgba(m.c,.16):'')+'"><span class="dot" style="background:'+m.c+'"></span><span>'+E(m.nom)+'</span><span class="n">'+nb(st.compte[id]||0)+'</span></div>'})});
  $('mods').innerHTML=h}
$('mods').addEventListener('click',function(e){var el=e.target.closest('.mod');if(!el)return;var id=+el.dataset.m;appel('Son');
  if(!id){st.f.mods=[]}else if(e.ctrlKey){var i=st.f.mods.indexOf(id);if(i>=0)st.f.mods.splice(i,1);else st.f.mods.push(id)}
  else{st.f.mods=(st.f.mods.length===1&&st.f.mods[0]===id)?[]:[id]}chercher()});
/* ---------- en-tête, filtres ---------- */
var PERIODES=[['Tout (24 h)',0],['15 dernières min',900],['Dernière heure',3600],['3 dernières h',10800],['6 dernières h',21600],['12 dernières h',43200]];
function perTexte(){var f=st.f;if(f.per)return f.per;for(var i=0;i<PERIODES.length;i++)if(PERIODES[i][1]===f.depuis&&!f.jusqua)return PERIODES[i][0];return'Période perso'}
function rendreHaut(){var f=st.f,t;if(f.s1){t='Logs de '+(f.n1||'ce joueur')+(f.s2?' avec '+(f.n2||'un joueur'):'')}
  else if(f.mods.length===1)t=MODS[f.mods[0]].nom;else if(f.mods.length>1)t=f.mods.map(function(i){return MODS[i].nom}).join(' + ');else t='Tous les logs';
  $('tTitre').textContent=t;var av=$('tAv');if(f.s1){av.style.display='flex';av.innerHTML=st.av[f.s1]?'<img src="'+E(st.av[f.s1])+'">':E(initiales(f.n1));if(!st.av[f.s1])avatar(f.s1,f.n1)}else av.style.display='none';
  $('tSous').textContent=(P.srv===1?'Serveur DEV':'Serveur principal')+' · '+(f.depuis||f.jusqua?perTexte().toLowerCase():'24 dernières heures')+' · '+nb(total())+' logs en tout';
  $('per').textContent=perTexte()+' ▾';rendreMods();rendreChips()}
function rendreChips(){var f=st.f,h='';function c(txt,col,act){h+='<span class="chip" data-a="'+act+'" style="--cb:'+rgba(col,.16)+';--cc:'+rgba(col,.45)+'">'+E(txt)+'<i>✕</i></span>'}
  if(f.s1)c('Joueur : '+(f.n1||f.s1),'#ffb155','s1');if(f.s2)c('Avec : '+(f.n2||f.s2),'#ff7a48','s2');if(f.txt)c('Texte : « '+f.txt+' »','#6eaaff','txt');
  if(f.depuis||f.jusqua)c('Période : '+perTexte(),'#2ee6a8','per');
  $('chips').innerHTML=h||'<span class="hint">Aucun filtre : tous les logs des 24 dernières heures. Clique sur un nom pour voir ses logs.</span>'}
$('chips').addEventListener('click',function(e){var c=e.target.closest('.chip');if(!c)return;var a=c.dataset.a,f=st.f;appel('Son');
  if(a==='s1'){f.s1=f.s2;f.n1=f.n2;f.s2='';f.n2=''}else if(a==='s2'){f.s2='';f.n2=''}else if(a==='txt'){f.txt='';$('q').value=''}else if(a==='per'){f.depuis=0;f.jusqua=0;f.per=''}chercher()});
function chercher(){st.charge=true;st.attente=true;st.lignes=[];st.suite=false;$('list').innerHTML='';$('vide').style.display='none';rendreHaut();rendreFoot();envFiltres()}
function envFiltres(){
  appel('Filtres',JSON.stringify({mods:st.f.mods,s1:st.f.s1||'',n1:st.f.n1||'',s2:st.f.s2||'',n2:st.f.n2||'',txt:st.f.txt||'',depuis:st.f.depuis||0,jusqua:st.f.jusqua||0,per:st.f.per||''}));
  if(st.cb)fermerCombat(true)}
/* ---------- liste ---------- */
function ligneHTML(l,neuf){var m=MODS[l[2]]||{nom:'?',c:'#9aa0c3'};
  return'<div class="row'+(neuf?' neuf':'')+'" data-k="'+l.k+'"><div class="tm" title="'+E(ilya(l[1]))+'">'+E(heure(l[1]))+'</div><div class="tag" style="background:'+rgba(m.c,.15)+';color:'+m.c+'">'+E(m.nom)+'</div><div class="tx">'+rendreTexte(l[4])+'</div>'+(l[3]>0?'<button class="rv" data-ref="'+l[3]+'">▶ Revoir</button>':'')+'</div>'}
var cle=0;
function rendreListe(){var h='';st.lignes.forEach(function(l){h+=ligneHTML(l)});$('list').innerHTML=h;$('vide').style.display=(!st.charge&&!st.lignes.length)?'block':'none';rendreFoot()}
function rendreFoot(){var n=st.lignes.length,s=nb(n)+' log'+(n>1?'s':'')+' affiché'+(n>1?'s':'');if(st.ms!=null)s+=' · recherche en '+st.ms+' ms';if(st.suite)s+=' · descends pour voir les plus anciens';
  $('fL').textContent=s;$('fR').textContent=st.charge?'Chargement…':''}
function parLigne(k){for(var i=0;i<st.lignes.length;i++)if(st.lignes[i].k==k)return st.lignes[i]}
$('list').addEventListener('scroll',function(){var L=$('list');if(st.suite&&!st.charge&&L.scrollTop+L.clientHeight>=L.scrollHeight-200){st.charge=true;rendreFoot();appel('Suite')}});
$('list').addEventListener('click',function(e){var p=e.target.closest('.pl');if(p&&p.dataset.sid){appel('Son');filtrerJoueur(p.dataset.sid,p.dataset.n,false);return}
  var r=e.target.closest('.rv');if(r){appel('Son');ouvrirCombat(+r.dataset.ref)}});
$('list').addEventListener('contextmenu',function(e){e.preventDefault();var p=e.target.closest('.pl');if(p&&p.dataset.sid){menuJoueur(e.clientX,e.clientY,p.dataset.sid,p.dataset.n);return}
  var row=e.target.closest('.row');if(!row)return;var l=parLigne(row.dataset.k);if(!l)return;var it=[['Copier la ligne',function(){appel('Copier',heure(l[1])+' ['+(MODS[l[2]]||{nom:'?'}).nom+'] '+brut(l[4]))}]];
  if(l[3]>0)it.push(['Revoir le combat en 3D',function(){ouvrirCombat(l[3])},1]);ouvrirMenu(e.clientX,e.clientY,null,it)});
function filtrerJoueur(sid,nom,tous){var f=st.f;if(tous)f.mods=[];f.s1=sid;f.n1=nom||'';f.s2='';f.n2='';f.txt='';$('q').value='';if(tous){f.depuis=0;f.jusqua=0;f.per=''}chercher()}
/* ---------- menu ---------- */
function ouvrirMenu(x,y,titre,items){var h=titre?'<div class="mh">'+E(titre)+'</div>':'';items.forEach(function(it,i){if(!it){h+='<div class="ms"></div>';return}h+='<div class="mi'+(it[2]?' fort':'')+'" data-i="'+i+'">'+E(it[0])+'</div>'});
  var m=$('menu');m.innerHTML=h;m.style.display='block';var W=window.innerWidth,H=window.innerHeight,r=m.getBoundingClientRect();
  m.style.left=Math.min(x,W-r.width-8)+'px';m.style.top=Math.min(y,H-r.height-8)+'px';m._items=items;st.menu=true;niveau();majVue()}
function fermerMenu(){if(!st.menu)return;$('menu').style.display='none';st.menu=false;niveau();majVue()}
$('menu').addEventListener('click',function(e){var it=e.target.closest('.mi');if(!it)return;var f=$('menu')._items[+it.dataset.i];fermerMenu();appel('Son');if(f)f[1]()});
document.addEventListener('mousedown',function(e){if(st.menu&&!e.target.closest('#menu'))fermerMenu();if(!e.target.closest('#bar'))cacherSug()},true);
function sid32(s){try{var n=BigInt(s)-76561197960265728n;return'STEAM_0:'+(n%2n)+':'+(n/2n)}catch(e){return s}}
function menuJoueur(x,y,sid,nom){var f=st.f,it=[['Tous ses logs (toutes catégories)',function(){filtrerJoueur(sid,nom,true)},1],['Ses logs dans les catégories choisies',function(){filtrerJoueur(sid,nom,false)}]];
  if(f.s1&&f.s1!==sid)it.push(['Logs entre lui et '+(f.n1||'le joueur filtré'),function(){f.s2=sid;f.n2=nom||'';chercher()}]);
  it.push(null,['Copier le SteamID64',function(){appel('Copier',sid)}],['Copier le SteamID',function(){appel('Copier',sid32(sid))}]);if(nom)it.push(['Copier le nom',function(){appel('Copier',nom)}]);
  it.push(['Profil Steam',function(){appel('Profil',sid)}]);ouvrirMenu(x,y,nom||sid,it)}
var tToast;function toast(s){var t=$('toast');t.textContent=s;t.style.display='block';clearTimeout(tToast);tToast=setTimeout(function(){t.style.display='none'},4200)}
/* ---------- recherche et suggestions ---------- */
var tQ;function estSid(s){s=s.trim();return/^7656119\d{10}$/.test(s)||/^STEAM_[0-5]:[01]:\d+$/i.test(s)||/^\[?U:1:\d+\]?$/i.test(s)||/steamcommunity\.com\/profiles\/\d+/.test(s)}
$('q').addEventListener('input',function(){var v=this.value;sugg(v);clearTimeout(tQ);tQ=setTimeout(function(){appliquerQ(v)},450)});
$('q').addEventListener('keydown',function(e){var s=$('sug'),items=s.querySelectorAll('.sg');
  if(e.key==='ArrowDown'||e.key==='ArrowUp'){if(!items.length)return;e.preventDefault();st.sugI=(st.sugI+(e.key==='ArrowDown'?1:-1)+items.length)%items.length;items.forEach(function(x,i){x.classList.toggle('sel',i===st.sugI)});return}
  if(e.key==='Enter'){clearTimeout(tQ);if(st.sugI>=0&&items[st.sugI]){items[st.sugI].click();return}cacherSug();appliquerQ(this.value)}});
function appliquerQ(v){v=v.trim();if(estSid(v)){st.f.txt=v;$('q').value='';chercher();return}if(v===st.f.txt)return;st.f.txt=v;chercher()}
function sugg(v){v=v.trim().toLowerCase();var s=$('sug');st.sugI=-1;if(v.length<2||estSid(v)){cacherSug();return}
  var r=st.joueurs.filter(function(j){return j[1].toLowerCase().indexOf(v)>=0}).slice(0,6);if(!r.length){cacherSug();return}
  s.innerHTML=r.map(function(j){return'<div class="sg" data-sid="'+E(j[0])+'" data-n="'+E(j[1])+'">'+avatar(j[0],j[1])+'<b>'+E(j[1])+'</b><span style="color:'+E(j[3])+'">'+E(j[2])+'</span></div>'}).join('');s.style.display='block';niveau()}
function cacherSug(){var s=$('sug');if(s.style.display!=='block')return;s.style.display='none';niveau()}
$('sug').addEventListener('click',function(e){var g=e.target.closest('.sg');if(!g)return;appel('Son');clearTimeout(tQ);$('q').value='';st.f.txt='';cacherSug();filtrerJoueur(g.dataset.sid,g.dataset.n,false)});
$('per').addEventListener('click',function(){var r=this.getBoundingClientRect();ouvrirMenu(r.left,r.bottom+6,'Période',PERIODES.map(function(p){return[p[0],function(){st.f.depuis=p[1];st.f.jusqua=0;st.f.per='';chercher()},p[1]===st.f.depuis&&!st.f.jusqua?1:0]}))});
/* ---------- recherche avancée ---------- */
function optionsJoueurs(){return'<option value="">Choisir un joueur connecté…</option>'+st.joueurs.slice().sort(function(a,b){return a[1].localeCompare(b[1])}).map(function(j){return'<option value="'+E(j[0])+'">'+E(j[1])+' ('+E(j[2])+')</option>'}).join('')}
function hhmm(s){var m=String(s||'').trim().match(/^(\d{1,2})(?:[:hH](\d{2}))?[hH]?$/);if(!m)return null;var h=+m[1],mi=+(m[2]||0);if(h>23||mi>59)return null;
  var d=new Date();d.setHours(h,mi,0,0);var t=d.getTime()/1000,now=Date.now()/1000;if(t>now)t-=86400;return Math.max(0,Math.floor(now-t))}
function ouvrirAdv(){var f=st.f,a=$('adv'),mods=f.mods.slice(),per={d:f.depuis,j:f.jusqua,perso:!!f.jusqua||!!f.per};
  a.innerHTML='<h2>Recherche avancée</h2>'+
  '<div class="fl"><label>Joueur<small>tous les logs qui le concernent</small></label><div class="ln"><input class="inp" id="a1" placeholder="SteamID, SteamID64 ou lien de profil" value="'+E(f.s1||'')+'"><select class="inp" id="a1s">'+optionsJoueurs()+'</select></div></div>'+
  '<div class="fl"><label>Avec le joueur<small>seulement les logs entre les deux</small></label><div class="ln"><input class="inp" id="a2" placeholder="SteamID, SteamID64 ou lien de profil" value="'+E(f.s2||'')+'"><select class="inp" id="a2s">'+optionsJoueurs()+'</select></div></div>'+
  '<div class="fl"><label>Le log contient<small>un mot, un nom RP, une arme, un keypad…</small></label><div class="ln"><input class="inp" id="aT" placeholder="Texte (facultatif)" value="'+E(f.txt||'')+'"></div></div>'+
  '<div class="fl"><label>Catégories<small>aucune choisie = toutes</small></label><div class="pills" id="aM">'+ORDRE.map(function(id){var m=MODS[id];return'<span class="pill'+(mods.indexOf(id)>=0?' on':'')+'" data-m="'+id+'" style="--cc:'+m.c+';--cb:'+rgba(m.c,.2)+'"><span class="dot" style="background:'+m.c+'"></span>'+E(m.nom)+'</span>'}).join('')+'</div></div>'+
  '<div class="fl"><label>Période<small>heures du jour ; si « de » est après maintenant, c\'est la veille</small></label><div class="pills" id="aP">'+PERIODES.map(function(p){return'<span class="pill'+(!per.perso&&per.d===p[1]?' on':'')+'" data-d="'+p[1]+'">'+E(p[0])+'</span>'}).join('')+'</div>'+
  '<div class="ln" style="margin-top:.6rem"><span style="font-weight:700;color:var(--muted)">ou de</span><input class="inp court" id="aDe" placeholder="14:00"><span style="font-weight:700;color:var(--muted)">à</span><input class="inp court" id="aA" placeholder="15:30"></div></div>'+
  '<div id="advBtns"><button class="btn plein" id="aOk">Rechercher</button><button class="btn" id="aRaz">Tout effacer</button><button class="btn" id="aAnn">Annuler</button></div>';
  a.style.display='block';st.adv=true;niveau();majVue();
  $('a1s').onchange=function(){if(this.value)$('a1').value=this.value};$('a2s').onchange=function(){if(this.value)$('a2').value=this.value};
  $('aM').onclick=function(e){var p=e.target.closest('.pill');if(!p)return;var id=+p.dataset.m,i=mods.indexOf(id);if(i>=0)mods.splice(i,1);else mods.push(id);p.classList.toggle('on')};
  $('aP').onclick=function(e){var p=e.target.closest('.pill');if(!p)return;per={d:+p.dataset.d,j:0,perso:false};$('aDe').value='';$('aA').value='';[].forEach.call(this.children,function(x){x.classList.toggle('on',x===p)})};
  $('aDe').oninput=$('aA').oninput=function(){per.perso=true;[].forEach.call($('aP').children,function(x){x.classList.remove('on')})};
  $('aAnn').onclick=fermerAdv;$('aRaz').onclick=function(){st.f={mods:[],s1:'',n1:'',s2:'',n2:'',txt:'',depuis:0,jusqua:0,per:''};$('q').value='';fermerAdv();chercher()};
  $('aOk').onclick=function(){var v1=$('a1').value.trim(),v2=$('a2').value.trim(),ok=true;['a1','a2','aDe','aA'].forEach(function(i){$(i).classList.remove('err')});
    if(v1&&!estSid(v1)){$('a1').classList.add('err');ok=false}if(v2&&!estSid(v2)){$('a2').classList.add('err');ok=false}
    var dDe=$('aDe').value.trim(),dA=$('aA').value.trim(),iDe=dDe?hhmm(dDe):0,iA=dA?hhmm(dA):0;if(dDe&&iDe===null){$('aDe').classList.add('err');ok=false}if(dA&&iA===null){$('aA').classList.add('err');ok=false}
    if(!ok){toast('Vérifie les champs en rouge (SteamID, ou heure écrite comme 14:00).');return}
    var f=st.f;function nom(sid,ancien,ancienNom){if(sid===ancien)return ancienNom;for(var i=0;i<st.joueurs.length;i++)if(st.joueurs[i][0]===sid)return st.joueurs[i][1];return''}
    f.n1=nom(v1,f.s1,f.n1);f.n2=nom(v2,f.s2,f.n2);f.s1=v1;f.s2=v2;f.txt=$('aT').value.trim();$('q').value=f.txt;f.mods=mods;
    if(per.perso&&(dDe||dA)){f.depuis=iDe||0;f.jusqua=iA||0;f.per=(dDe?'de '+dDe:'')+(dA?(dDe?' ':'')+'à '+dA:'')}else{f.depuis=per.d||0;f.jusqua=0;f.per=''}
    fermerAdv();chercher()}}
function fermerAdv(){if(!st.adv)return;$('adv').style.display='none';st.adv=false;niveau();majVue()}
$('bAdv').addEventListener('click',function(){appel('Son');if(st.adv)fermerAdv();else{appel('Joueurs');ouvrirAdv()}});
$('close').addEventListener('click',function(){appel('Fermer')});
/* ---------- replay d'un combat ---------- */
function ouvrirCombat(ref){fermerMenu();fermerAdv();cacherSug();st.cb={ref:ref,d:null,t:0,lec:0,vit:1,sui:0,mode:'libre',o:{rayons:1,temoins:1,traces:1}};
  $('cv').style.display='flex';$('cvTitre').textContent='Combat n° '+ref;$('cvMap').textContent='';$('cvD').innerHTML='';$('tlMk').innerHTML='';
  var v=$('vue');v.className='';v.textContent='Chargement de la scène…';niveau();appel('Combat',ref)}
function fermerCombat(sansLua){if(!st.cb)return;st.cb=null;$('cv').style.display='none';appel('Vue',0,0,0,0);if(!sansLua)appel('FermerCombat');niveau()}
$('cvRet').addEventListener('click',function(){appel('Son');fermerCombat()});
function majVue(){if(!st.cb||!st.cb.d||st.menu||st.adv){appel('Vue',0,0,0,0);return}var r=$('vue').getBoundingClientRect();appel('Vue',Math.round(r.left),Math.round(r.top),Math.round(r.width),Math.round(r.height))}
window.addEventListener('resize',function(){setTimeout(majVue,50)});
function dt(t){return(t<0?'−':'')+Math.abs(t).toFixed(1)+' s'}
function rendreCombat(){var d=st.cb.d,v=$('vue');v.textContent='';
  var dd=new Date(d.t0*1000);$('cvTitre').textContent='Combat du '+deux(dd.getDate())+'/'+deux(dd.getMonth()+1)+' à '+deux(dd.getHours())+':'+deux(dd.getMinutes())+':'+deux(dd.getSeconds())+' · '+d.duree+' s · '+d.j.length+' joueurs · '+d.s.length+' tirs · '+d.e.length+' dégâts';
  $('cvMap').textContent=(d.map&&d.map!==d.mapIci)?'enregistré sur '+d.map:'';
  var span=d.tMax-d.tMin,X=function(t){return((t-d.tMin)/span*100)+'%'},h='';
  d.s.forEach(function(s){var j=d.j[s[1]-1];h+='<div class="mk tir" style="left:'+X(s[0])+';background:'+(j?'rgb('+j.c.join(',')+')':'#9aa0c3')+'"></div>'});
  d.e.forEach(function(e){var j=d.j[e[1]-1];h+='<div class="mk deg" style="left:'+X(e[0])+';background:'+(j?'rgb('+j.c.join(',')+')':'#ff5d6c')+'"></div>';if(e[9])h+='<div class="mk mort" style="left:'+X(e[0])+'">☠</div>'});
  if(d.tMin<0)h+='<div class="mk zero" style="left:'+X(0)+'" title="Premier dégât"></div>';$('tlMk').innerHTML=h;$('tlAvant').style.width=d.tMin<0?X(0):'0';
  var c='<div class="sec">Joueurs (clic : suivre · 2e clic : sa vue)</div>';
  d.j.forEach(function(j,i){var col='rgb('+j.c.join(',')+')',jc='rgb('+j.jc.join(',')+')';
    c+='<div class="pc" data-i="'+(i+1)+'" style="--c:'+col+'"><div class="pcH">'+avatar(j.s,j.n)+'<div class="pcN"><b style="color:'+col+'">'+E(j.n)+'</b><span style="color:'+jc+'">'+E(j.job)+'</span></div><div class="pcE" id="pe'+i+'"></div></div>'+
    '<div class="hp"><i id="ph'+i+'"></i></div><div class="pcS">'+j.donne+' dégâts infligés · '+j.recu+' reçus ('+j.touche+' touche'+(j.touche>1?'s':'')+')</div>'+
    '<div class="pcS2">'+j.coups+' touche'+(j.coups>1?'s':'')+(j.tete?' ('+j.tete+' à la tête)':'')+' · '+j.tirs+' tir'+(j.tirs>1?'s':'')+(j.arme?' · '+E(j.arme):'')+'</div></div>'});
  if(d.w.length){c+='<div class="sec" style="margin-top:.8rem">Témoins (joueurs proches)</div>';d.w.forEach(function(w){c+='<div class="tem" data-sid="'+E(w.s)+'" data-n="'+E(w.n)+'">'+E(w.n)+' · <span style="color:var(--muted)">'+E(w.job)+'</span></div>'})}
  c+='<div class="sec" style="margin-top:.8rem">Déroulé (clic : y aller)</div>';
  d.e.forEach(function(e,k){var a=d.j[e[1]-1],vv=d.j[e[2]-1];var nm=(a&&e[1]!==e[2]?'<span style="color:rgb('+a.c.join(',')+')">'+E(a.n)+'</span> → ':'')+(vv?'<span style="color:rgb('+vv.c.join(',')+')">'+E(vv.n)+'</span>':'');
    var b=E(e[5])+(e[4]?' · '+E(e[4]):'')+(e[8]>0?' · '+e[8]+' m':'')+(e[9]?' · ☠ TUÉ':' · reste '+e[6]+' PV'+(e[7]>0?', '+e[7]+' armure':''));
    c+='<div class="ev'+(e[9]?' tue':'')+'" data-k="'+k+'"><div class="evH"><span class="t">'+dt(e[0])+'</span><span class="nm">'+nm+'</span><span class="d">-'+e[3]+'</span></div><div class="evB">'+b+'</div></div>'});
  if(!d.e.length)c+='<div class="hint">Aucun dégât.</div>';
  $('cvD').innerHTML=c;majCombat();setTimeout(majVue,30)}
function etatJoueur(j,i,t){var d=st.cb.d,hp=null;for(var k=0;k<d.e.length;k++){var e=d.e[k];if(e[0]>t)break;if(e[2]===i+1)hp=e[6]}
  if(j.deco>=0&&t>=j.deco)return{s:'déconnecté',c:'var(--red)',hp:hp,m:1};if(j.mort>=0&&t>=j.mort)return{s:'MORT',c:'var(--red)',hp:0,m:1};
  if(j.mort>=0)return{s:'meurt à '+dt(j.mort),c:'var(--gold)',hp:hp};return{s:j.deco>=0?'se déconnecte à '+dt(j.deco):'en vie',c:'var(--green)',hp:hp}}
function majCombat(){var cb=st.cb;if(!cb||!cb.d)return;var d=cb.d,t=cb.t,span=d.tMax-d.tMin,p=Math.max(0,Math.min(1,(t-d.tMin)/span))*100;
  $('tlProg').style.width=p+'%';$('tlKnob').style.left=p+'%';$('tlL').innerHTML=d.tMin<0?'<span class="a">'+dt(d.tMin)+' : avant le 1er dégât</span>':'';$('tlR').textContent=dt(t)+' / '+dt(d.tMax);
  $('bLire').textContent=cb.lec?'❚❚ Pause':'▶ Lire';document.querySelectorAll('.vit').forEach(function(b){b.classList.toggle('on',+b.dataset.v===cb.vit)});
  document.querySelectorAll('.opt').forEach(function(b){b.classList.toggle('on',!!cb.o[b.dataset.o])});
  var mo=$('moment');if(t<0){mo.textContent='Avant le combat · '+dt(-t);mo.style.color='var(--gold)'}else{mo.textContent='Combat · '+dt(t);mo.style.color='var(--red)'}
  d.j.forEach(function(j,i){var e=etatJoueur(j,i,t),pe=$('pe'+i),ph=$('ph'+i);if(!pe)return;pe.textContent=e.s+(e.hp!=null&&!e.m?' · '+e.hp+' PV':'');pe.style.color=e.c;
    ph.style.width=(e.hp==null?100:Math.max(0,Math.min(100,e.hp)))+'%';ph.style.background=e.m?'var(--red)':(e.hp!=null&&e.hp<35?'var(--gold)':'var(--green)');
    var pc=pe.closest('.pc');pc.classList.toggle('mort',!!e.m);pc.classList.toggle('sel',cb.sui===i+1)});
  document.querySelectorAll('.ev').forEach(function(el){var e=d.e[+el.dataset.k];el.classList.toggle('now',Math.abs(t-e[0])<.6)})}
var SL=window.SL={};
SL.t=function(t,lec,vit,sui,mode,ra,te,tr){var cb=st.cb;if(!cb||!cb.d)return;if(!st.glisse)cb.t=t;cb.lec=lec;cb.vit=vit;cb.sui=sui;cb.mode=mode;cb.o={rayons:ra,temoins:te,traces:tr};majCombat()};
$('bLire').addEventListener('click',function(){appel('Lire',-1)});
document.querySelectorAll('.vit').forEach(function(b){b.addEventListener('click',function(){appel('Vitesse',+b.dataset.v)})});
document.querySelectorAll('.opt').forEach(function(b){b.addEventListener('click',function(){var cb=st.cb;if(!cb)return;appel('Option',b.dataset.o,cb.o[b.dataset.o]?0:1)})});
$('bRecadrer').addEventListener('click',function(){appel('Recadrer')});
$('cvD').addEventListener('click',function(e){var pc=e.target.closest('.pc');if(pc){appel('Son');appel('Suivre',+pc.dataset.i);return}
  var ev=e.target.closest('.ev');if(ev&&st.cb&&st.cb.d){var x=st.cb.d.e[+ev.dataset.k];appel('Aller',x[0]-1.5);appel('Lire',1)}
  var tm=e.target.closest('.tem');if(tm){var r=tm.getBoundingClientRect();menuJoueur(r.left,r.bottom,tm.dataset.sid,tm.dataset.n)}});
$('cvD').addEventListener('contextmenu',function(e){e.preventDefault();var pc=e.target.closest('.pc');if(!pc||!st.cb||!st.cb.d)return;var j=st.cb.d.j[+pc.dataset.i-1];menuJoueur(e.clientX,e.clientY,j.s,j.n)});
var dernierEnvoi=0;function tDe(x){var r=$('tlTr').getBoundingClientRect(),d=st.cb.d;return d.tMin+Math.max(0,Math.min(1,(x-r.left)/r.width))*(d.tMax-d.tMin)}
function glisser(x,fin){if(!st.cb||!st.cb.d)return;var t=tDe(x);st.cb.t=t;majCombat();var n=Date.now();if(fin||n-dernierEnvoi>40){dernierEnvoi=n;appel('Aller',t)}}
$('tl').addEventListener('mousedown',function(e){if(!st.cb||!st.cb.d)return;st.glisse=true;glisser(e.clientX)});
document.addEventListener('mousemove',function(e){if(st.glisse)glisser(e.clientX)});
document.addEventListener('mouseup',function(e){if(st.glisse){st.glisse=false;glisser(e.clientX,true)}});
document.addEventListener('keydown',function(e){if(!st.cb||!st.cb.d||e.target.tagName==='INPUT')return;
  if(e.code==='Space'){e.preventDefault();appel('Lire',-1)}else if(e.key==='ArrowLeft'||e.key==='ArrowRight'){e.preventDefault();appel('Aller',st.cb.t+(e.key==='ArrowLeft'?-1:1)*(e.shiftKey?5:1))}});
/* ---------- messages du Lua ---------- */
SL.recu=function(n){var d;try{d=JSON.parse(window.__sl)}catch(e){window.__sl='';return}window.__sl='';if(SL[n])SL[n](d)};
SL.liste=function(d){var nouv=!!d.neuf,L=A(d.l);L.forEach(function(l){l.k=++cle});if(nouv){st.lignes=L;st.attente=false;$('list').scrollTop=0}else st.lignes=st.lignes.concat(L);
  st.suite=!!d.suite;st.ms=d.ms;st.charge=false;if(nouv)rendreListe();else{var h='';L.forEach(function(l){h+=ligneHTML(l)});$('list').insertAdjacentHTML('beforeend',h);rendreFoot()}
  $('vide').style.display=(!st.lignes.length)?'block':'none'};
SL.nouveaux=function(d){A(d.c).forEach(function(c){st.compte[c[0]]=(st.compte[c[0]]||0)+c[1]});rendreMods();$('tSous').textContent=$('tSous').textContent.replace(/[\d\s]+ logs en tout/,nb(total())+' logs en tout');
  var N=A(d.l);if(!N.length||st.attente)return;var L=$('list'),h0=L.scrollHeight,h='';N.forEach(function(l){l.k=++cle;h+=ligneHTML(l,true)});st.lignes=N.concat(st.lignes);
  L.insertAdjacentHTML('afterbegin',h);if(L.scrollTop>0)L.scrollTop+=L.scrollHeight-h0;$('vide').style.display='none';rendreFoot();
  /* panel laisse ouvert, liste tout en haut : on repart d'une page neuve (jamais pendant un replay ou un menu) */
  if(st.lignes.length>600&&!st.charge&&!st.cb&&!st.menu&&!st.adv&&L.scrollTop<=0){st.charge=true;envFiltres()}};
SL.filtres=function(f){st.f={mods:A(f.mods).map(Number),s1:f.s1||'',n1:f.n1||'',s2:f.s2||'',n2:f.n2||'',txt:f.txt||'',depuis:f.depuis||0,jusqua:f.jusqua||0,per:f.per||''};
  if(document.activeElement!==$('q'))$('q').value=st.f.txt;rendreHaut()};
SL.erreur=function(d){st.charge=false;rendreFoot();toast(d[0])};
SL.combat=function(d){if(!st.cb)return;st.cb.d=d;st.cb.t=d.tMin;rendreCombat()};
SL.combatErreur=function(d){if(!st.cb)return;var v=$('vue');v.className='err';v.textContent=d[0];appel('Vue',0,0,0,0)};
SL.joueurs=function(d){st.joueurs=A(d);if(st.adv){['a1s','a2s'].forEach(function(i){var e=$(i);if(e)e.innerHTML=optionsJoueurs()})}};
SL.fermerCombat=function(){fermerCombat(true)};
SL.avatar=function(sid,url){st.av[sid]=url;document.querySelectorAll('[data-av="'+sid+'"]').forEach(function(el){el.innerHTML='<img src="'+E(url)+'">';el.removeAttribute('data-av')});if(st.f.s1===sid)rendreHaut()};
SL.echap=function(){if(st.menu){fermerMenu();return}if($('sug').style.display==='block'){cacherSug();return}if(st.adv){fermerAdv();return}if(st.cb){fermerCombat();return}appel('Fermer')};
SL.fermer=function(){document.body.className='closing'};
SL.ouvrirCombat=function(ref){ouvrirCombat(ref)};
/* ---------- départ ---------- */
$('srv').textContent=P.srv===1?'DEV':'PROD';if(P.srv===1)$('srv').className='dev';
if(P.f)SL.filtres(P.f);else rendreHaut();rendreFoot();if(!P.pret)toast("La base des logs n'est pas encore prête.");
niveau();appel('Pret');window.addEventListener('load',function(){appel('Pret')});
</script>
</body>
</html>]==]
]=])
A("addons/sunseteasy_slogs/lua/","slogs/cl_menu.lua",[=[
--[[
    Sunset Logs - le panel en jeu (client) : réseau commun + version Lua (clients 32 bits)

    Ouverture : !logs dans le chat, « sunset_logs » dans la console, ou clic droit sur un joueur dans
    le menu C (« Voir ses logs ») - staff seulement, vérifié par le serveur. Échap ferme.
    En 64 bits, c'est le panneau DHTML (cl_menu_html.lua) qui s'ouvre ; ici, la version Lua.
    Le panel ouvert est toujours en direct : les nouveaux logs arrivent en haut tout seuls.

    - À gauche : les modules (clic = un module, Ctrl + clic = plusieurs), avec le nombre de logs des 24 h.
    - En haut : la recherche. Un SteamID (n'importe quel format) filtre sur ce joueur : tous les logs
      qui le concernent. Un nom de joueur connecté propose le joueur. Sinon : recherche du texte.
    - Clic sur un nom dans un log : logs de ce joueur. Clic droit : copier le SteamID, profil...
    - « Revoir » sur un combat, un dégât ou une mort : la scène 3D rejouable (cl_combat.lua).
]]

SLogs = SLogs or {}
local S = SLogs
local U = S.UI
local C = U.C

S.Menu = S.Menu or {}
local M = S.Menu
M.f = M.f or { mods = {}, s1 = nil, n1 = nil, s2 = nil, n2 = nil, txt = "", depuis = 0, jusqua = 0, sPeriode = nil }
M.lignes = M.lignes or {}
M.compte = M.compte or {}
M.iDemande = M.iDemande or 0

local tPeriodes = {
    { "15 min", 900 }, { "1 h", 3600 }, { "3 h", 3 * 3600 }, { "6 h", 6 * 3600 }, { "12 h", 12 * 3600 }, { "24 h", 0 },
}

-- ==========================================================================
-- Petits composants
-- ==========================================================================
local function Bouton(parent, sTexte, fn, sStyle, sIcone)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.sTexte, b.sStyle = sTexte, sStyle or "contour"
    b.DoClick = function(s) U.Son() if fn then fn(s) end end
    b.Paint = function(s, w, h)
        local r = U.R(0.35)
        local bSurvol = s:IsHovered()
        if s.sStyle == "plein" or s.bActif then
            U.Boite(r, 0, 0, w, h, bSurvol and C.Acc2 or C.Acc1)
            U.Texte(s.sTexte, U.F("Bold", 0.62), w / 2, h / 2, C.Fond0, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        elseif s.sStyle == "discret" then
            if bSurvol then U.Boite(r, 0, 0, w, h, C.Survol) end
            U.Texte(s.sTexte, U.F("SemiBold", 0.62), w / 2, h / 2, bSurvol and C.Txt or C.Gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            U.Cadre(r, 0, 0, w, h, bSurvol and C.Survol or C.Carte, bSurvol and C.Trait2 or C.Trait)
            U.Texte(s.sTexte, U.F("SemiBold", 0.62), w / 2, h / 2, C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    b.Largeur = function(s)
        local w = U.Taille(s.sTexte, U.F("Bold", 0.62))
        return w + U.R(1.4)
    end
    return b
end
S.UI.Bouton = Bouton

local function Entree(parent, sIndice)
    local e = vgui.Create("DTextEntry", parent)
    e:SetFont(U.F("Medium", 0.66))
    e:SetPaintBackground(false)
    e:SetTextColor(C.Txt)
    e:SetCursorColor(C.Acc1)
    e:SetHighlightColor(U.A(C.Acc1, 90))
    e:SetUpdateOnType(true)
    e.sIndice = sIndice
    e.Paint = function(s, w, h)
        local r = U.R(0.35)
        U.Cadre(r, 0, 0, w, h, C.Fond1, s:HasFocus() and U.A(C.Acc1, 160) or C.Trait)
        local x = s.iDecal or U.R(0.6)
        if s:GetText() == "" and not s:HasFocus() then
            U.Texte(s.sIndice or "", U.F("Medium", 0.66), x, h / 2, C.Gris2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        s:DrawTextEntryText(C.Txt, U.A(C.Acc1, 90), C.Acc1)
    end
    e:SetTextInset(U.R(0.6), 0)
    return e
end
S.UI.Entree = Entree

-- Puce d'un filtre actif (avec croix)
local function Puce(parent, sTexte, cCoul, fnRetirer)
    local p = vgui.Create("DButton", parent)
    p:SetText("")
    p.sTexte = sTexte
    p:SetTall(U.R(1.35))
    local f = U.F("SemiBold", 0.58)
    p:SetWide(U.Taille(sTexte, f) + U.R(2.1))
    p.DoClick = function() U.Son() fnRetirer() end
    p.Paint = function(s, w, h)
        U.Boite(h / 2, 0, 0, w, h, U.A(cCoul, s:IsHovered() and 70 or 40))
        U.Texte(s.sTexte, f, U.R(0.6), h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        U.Texte("✕", U.F("Bold", 0.56), w - U.R(0.55), h / 2, s:IsHovered() and C.Rouge or C.Gris, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    return p
end

-- Barre de défilement fine
local function Defilement(sp)
    local vb = sp:GetVBar()
    vb:SetWide(U.R(0.35))
    vb:SetHideButtons(true)
    vb.Paint = function() end
    vb.btnGrip.Paint = function(s, w, h) U.Boite(w / 2, 0, 0, w, h, s:IsHovered() and C.Trait2 or C.Trait) end
end
S.UI.Defilement = Defilement

-- ==========================================================================
-- Réseau
-- ==========================================================================
local function EcrireFiltres(f, iAvant)
    local tMods = {}
    for m in pairs(f.mods) do tMods[#tMods + 1] = m end
    net.WriteUInt(#tMods, 6)
    for _, m in ipairs(tMods) do net.WriteUInt(m, 8) end
    net.WriteString(f.s1 or "")
    net.WriteString(f.s2 or "")
    net.WriteString(f.txt or "")
    net.WriteUInt(f.depuis or 0, 32)
    net.WriteUInt(f.jusqua or 0, 32)
    net.WriteUInt(iAvant or 0, 32)
    net.WriteUInt(f.ref or 0, 32)
end

local tModeDemande = {}
function M.Demander(bSuite)
    if bSuite and (not M.bSuite or M.bCharge) then return end
    -- un changement de filtre ou de module quitte la scène d'un combat
    if not bSuite and M.FermerCombat then M.FermerCombat() end
    M.iDemande = (M.iDemande + 1) % 65535
    tModeDemande[M.iDemande] = bSuite and true or false
    net.Start("SLogs.Demande")
    net.WriteUInt(M.iDemande, 16)
    EcrireFiltres(M.f, bSuite and M.iDernierId or 0)
    net.SendToServer()
    M.bCharge = true
    if not bSuite then M.Direct() end
end

-- Le panel ouvert suit toujours les nouveaux logs (filtrés par le serveur)
function M.Ouvert() return IsValid(M.pnl) end
function M.Direct()
    local b = M.Ouvert()
    net.Start("SLogs.Direct")
    net.WriteBool(b)
    if b then EcrireFiltres(M.f, 0) end
    net.SendToServer()
end

net.Receive("SLogs.Liste", function()
    local id = net.ReadUInt(16)
    local bSuite = net.ReadBool()
    local iMs = net.ReadUInt(16)
    local n = net.ReadUInt(8)
    local tRows = {}
    for i = 1, n do
        tRows[i] = { id = net.ReadUInt(32), t = net.ReadUInt(32), m = net.ReadUInt(8), ref = net.ReadUInt(32), txt = net.ReadString() }
    end
    if id ~= M.iDemande then return end -- réponse d'une recherche dépassée
    M.bCharge = false
    M.bSuite = bSuite
    M.iMs = iMs
    if not tModeDemande[id] then M.lignes = {} end
    tModeDemande[id] = nil
    for _, r in ipairs(tRows) do M.lignes[#M.lignes + 1] = r end
    if #tRows > 0 then M.iDernierId = tRows[#tRows].id end
    if M.Remplir then M.Remplir(not (#M.lignes > #tRows)) end
end)

net.Receive("SLogs.Nouveaux", function()
    local tCompte = {}
    for _ = 1, net.ReadUInt(8) do
        local m = net.ReadUInt(8)
        tCompte[m] = net.ReadUInt(16)
    end
    -- le serveur les envoie du plus ancien au plus récent : on les met le plus récent en premier
    local n = net.ReadUInt(8)
    local tNew = {}
    for i = n, 1, -1 do
        tNew[i] = { id = 0, t = net.ReadUInt(32), m = net.ReadUInt(8), ref = net.ReadUInt(32), txt = net.ReadString(), fNouveau = CurTime() }
    end
    if not M.Ouvert() then return end
    for m, c in pairs(tCompte) do M.compte[m] = (M.compte[m] or 0) + c end
    for i = 1, #tNew do table.insert(M.lignes, i, tNew[i]) end
    if M.AjouterEnHaut then M.AjouterEnHaut(tNew, tCompte) end
end)

net.Receive("SLogs.Erreur", function()
    local s = net.ReadString()
    -- en attendant la scène d'un combat : l'erreur s'affiche dans la scène
    if S.Scene and S.Scene.EnAttente and S.Scene.EnAttente() then S.Scene.Erreur(s) return end
    M.bCharge = false
    if M.ErreurUI then M.ErreurUI(s) else notification.AddLegacy("Logs : " .. s, NOTIFY_ERROR, 4) end
end)

net.Receive("SLogs.Ouvrir", function()
    M.bPret = net.ReadBool()
    M.iSrv = net.ReadUInt(2)
    M.compte = {}
    for _ = 1, net.ReadUInt(8) do
        local m = net.ReadUInt(8)
        M.compte[m] = net.ReadUInt(32)
    end
    M.Ouvrir()
end)

concommand.Add("sunset_logs", function()
    net.Start("SLogs.Ouvrir")
    net.SendToServer()
end)

-- Ouvre le panel directement sur tous les logs d'un joueur (menu C, menu d'un joueur)
function M.TousLogs(sid, sNom)
    if not sid or sid == "" or sid == "0" then return end
    M.f = { mods = {}, s1 = sid, n1 = sNom, s2 = nil, n2 = nil, txt = "", depuis = 0, jusqua = 0 }
    if M.Ouvert() then
        if IsValid(M.eRecherche) then M.eRecherche:SetText("") end
        if M.MajPuces then M.MajPuces() end
        M.Demander()
        if M.FiltresUI then M.FiltresUI() end
    else
        net.Start("SLogs.Ouvrir")
        net.SendToServer()
    end
end

-- Menu C (clic droit sur un joueur) : « Voir ses logs », pour le staff
if properties and properties.Add then
    properties.Add("slogs_joueur", {
        MenuLabel = "Voir ses logs",
        Order = 2100,
        MenuIcon = "icon16/report_magnify.png",
        Filter = function(self, ent, ply)
            return IsValid(ent) and ent:IsPlayer() and not ent:IsBot() and S.Acces(ply)
        end,
        Action = function(self, ent)
            if not IsValid(ent) then return end
            M.TousLogs(ent:SteamID64(), ent:Nick())
        end,
    })
end

-- ==========================================================================
-- La fenêtre
-- ==========================================================================
function M.Fermer()
    if IsValid(M.pnl) then
        if M.pnl.Fermer then M.pnl:Fermer()
        elseif M.pnl.Close then M.pnl:Close()
        else M.pnl:Remove() end
    end
end

-- HTML en 64 bits (cl_menu_html.lua), Lua sinon (le Chromium fait planter les clients 32 bits)
function M.Ouvrir()
    local SUI = SunsetUI
    local bLua = (SUI and SUI.UseLua) and SUI.UseLua() or not (jit and jit.arch == "x64")
    if not bLua and M.OuvrirHTML then return M.OuvrirHTML() end
    M.OuvrirLua()
end

-- Version Lua : quitter la scène d'un combat (retour à la liste)
local function FermerCombatLua()
    if S.Scene and IsValid(S.Scene.page) then S.Scene.Retour() end
end

local function Quand()
    local f = M.f
    if f.sPeriode then return f.sPeriode end
    for _, p in ipairs(tPeriodes) do if p[2] == f.depuis and f.jusqua == 0 then return p[1] end end
    return "24 h"
end

function M.OuvrirLua()
    if IsValid(M.pnl) then M.pnl:Remove() end
    M.FermerCombat = FermerCombatLua
    M.ErreurUI, M.FiltresUI, M.vHTML = nil, nil, nil
    local SUI = SunsetUI
    local vMenu, vWin
    if SUI and SUI.CreateMenu then
        vMenu, vWin = SUI.CreateMenu({ w = 78, h = 47, bNotice = false, bCloseOnDim = false })
    else
        vMenu = vgui.Create("EditablePanel")
        vMenu:SetSize(ScrW(), ScrH())
        vMenu:MakePopup()
        vMenu.Paint = function(s, w, h) surface.SetDrawColor(5, 7, 16, 215) surface.DrawRect(0, 0, w, h) end
        vMenu.Close = function(s) if s.OnClose then s:OnClose() end s:Remove() end
        vMenu.OnKeyCodePressed = function(s, k) if k == KEY_ESCAPE then s:Close() end end
        vWin = vMenu:Add("EditablePanel")
        vWin:SetSize(math.min(U.R(78), ScrW() - 20), math.min(U.R(47), ScrH() - 20))
        vWin:Center()
    end
    M.pnl, M.win = vMenu, vWin
    vMenu.OnClose = function()
        M.pnl = nil
        M.Direct()
        if S.Scene and S.Scene.Fermer then S.Scene.Fermer() end
    end
    local r = U.R(0.9)
    vWin.Paint = function(s, w, h)
        U.Fenetre(r, 0, 0, w, h)
        surface.SetDrawColor(C.Trait)
        surface.DrawRect(0, U.R(2.9), w, 1)
    end

    local W, H = vWin:GetWide(), vWin:GetTall()
    local iHaut = U.R(2.9)
    local iCote = U.R(12.5)
    local pad = U.R(0.8)

    -- ---------------- en-tête ----------------
    local haut = vWin:Add("Panel")
    haut:SetPos(0, 0)
    haut:SetSize(W, iHaut)
    haut.Paint = function(s, w, h)
        U.Accent(pad, h / 2 - U.R(0.55), U.R(0.22), U.R(1.1))
        U.Texte("Logs du serveur", U.F("Bold", 0.92), pad + U.R(0.6), h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local wT = U.Taille("Logs du serveur", U.F("Bold", 0.92))
        local nTotal = 0
        for _, n in pairs(M.compte) do nTotal = nTotal + n end
        local sSous = (M.iSrv == 1 and "DEV" or "Prod") .. "  ·  24 dernières heures  ·  " .. string.Comma(nTotal) .. " logs"
        if not M.bPret then sSous = sSous .. "  ·  base pas encore prête" end
        U.Texte(sSous, U.F("Medium", 0.6), pad + U.R(0.6) + wT + U.R(0.8), h / 2, C.Gris, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local bFermer = Bouton(haut, "✕", function() M.Fermer() end, "discret")
    bFermer:SetSize(U.R(1.7), U.R(1.7))
    bFermer:SetPos(W - pad - U.R(1.7), (iHaut - U.R(1.7)) / 2)

    -- toujours en direct : simple témoin
    local bDirect = haut:Add("Panel")
    bDirect:SetSize(U.R(6.2), U.R(1.6))
    bDirect:SetPos(W - pad - U.R(1.7) - U.R(0.5) - U.R(6.2), (iHaut - U.R(1.6)) / 2)
    bDirect:SetTooltip("Les nouveaux logs arrivent en haut tout seuls")
    bDirect.Paint = function(s, w, h)
        local rr = U.R(0.35)
        U.Cadre(rr, 0, 0, w, h, U.A(C.Vert, 30), U.A(C.Vert, 120))
        local a = 150 + math.sin(CurTime() * 5) * 100
        U.Rond(U.R(0.75), h / 2, U.R(0.22), U.A(C.Vert, a))
        U.Texte("En direct", U.F("SemiBold", 0.6), U.R(1.25), h / 2, C.Vert, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local bAvancee = Bouton(haut, "Recherche avancée", function() M.Avancee() end, "contour")
    bAvancee:SetSize(bAvancee:Largeur() + U.R(0.4), U.R(1.6))
    bAvancee:SetPos(W - pad - U.R(1.7) - U.R(0.5) - U.R(6.2) - U.R(0.5) - bAvancee:GetWide(), (iHaut - U.R(1.6)) / 2)

    -- ---------------- modules (à gauche) ----------------
    local cote = vWin:Add("DScrollPanel")
    cote:SetPos(0, iHaut + 1)
    cote:SetSize(iCote, H - iHaut - 1)
    Defilement(cote)
    cote.Paint = function(s, w, h)
        surface.SetDrawColor(C.Trait)
        surface.DrawRect(w - 1, 0, 1, h)
    end
    M.cote = cote

    local function Item(sNom, cCoul, fnActif, fnClic, fnCompte)
        local it = cote:Add("DButton")
        it:SetText("")
        it:Dock(TOP)
        it:DockMargin(U.R(0.4), 0, U.R(0.4), U.R(0.08))
        it:SetTall(U.R(1.55))
        it.DoClick = function() U.Son() fnClic() end
        it.Paint = function(s, w, h)
            local bActif = fnActif()
            if bActif then
                U.Boite(U.R(0.3), 0, 0, w, h, U.A(cCoul or C.Acc1, 38))
                U.Boite(0, 0, U.R(0.25), U.R(0.14), h - U.R(0.5), cCoul or C.Acc1)
            elseif s:IsHovered() then
                U.Boite(U.R(0.3), 0, 0, w, h, C.Survol)
            end
            local x = U.R(0.6)
            if cCoul then
                U.Rond(x + U.R(0.2), h / 2, U.R(0.2), cCoul)
                x = x + U.R(0.75)
            end
            U.Texte(sNom, U.F(bActif and "Bold" or "SemiBold", 0.62), x, h / 2, bActif and C.Txt or C.Txt2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            local n = fnCompte and fnCompte()
            if n then
                U.Texte(string.Comma(n), U.F("Medium", 0.56), w - U.R(0.55), h / 2, C.Gris2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end
        return it
    end
    local function Titre(sNom)
        local t = cote:Add("Panel")
        t:Dock(TOP)
        t:DockMargin(U.R(0.4), U.R(0.55), U.R(0.4), U.R(0.1))
        t:SetTall(U.R(1))
        t.Paint = function(s, w, h)
            U.Texte(string.upper(sNom), U.F("Bold", 0.5), U.R(0.6), h / 2, C.Gris2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    local pEspace = cote:Add("Panel")
    pEspace:Dock(TOP)
    pEspace:SetTall(U.R(0.5))
    pEspace.Paint = nil
    Item("Tous les logs", nil, function() return next(M.f.mods) == nil end, function()
        M.f.mods = {}
        M.Demander()
    end, function()
        local n = 0
        for _, v in pairs(M.compte) do n = n + v end
        return n
    end)
    -- catégories réservées aux superadmins : cachées aux autres (le serveur ne leur envoie rien de toute façon)
    local tMesMods = S.ModulesDe(LocalPlayer())
    for _, sGroupe in ipairs(S.GroupesDe(LocalPlayer())) do
        Titre(sGroupe)
        for _, mod in ipairs(tMesMods) do
            if mod.groupe == sGroupe then
                Item(mod.nom, mod.couleur, function() return M.f.mods[mod.id] == true end, function()
                    if input.IsKeyDown(KEY_LCONTROL) or input.IsKeyDown(KEY_RCONTROL) then
                        M.f.mods[mod.id] = (not M.f.mods[mod.id]) or nil
                    else
                        local bSeul = M.f.mods[mod.id] and table.Count(M.f.mods) == 1
                        M.f.mods = {}
                        if not bSeul then M.f.mods[mod.id] = true end
                    end
                    M.Demander()
                end, function() return M.compte[mod.id] or 0 end)
            end
        end
    end
    local pAide = cote:Add("Panel")
    pAide:Dock(TOP)
    pAide:DockMargin(U.R(0.4), U.R(0.6), U.R(0.4), U.R(0.4))
    pAide:SetTall(U.R(2.6))
    pAide.Paint = function(s, w, h)
        local mp = U.MiseEnPage("Ctrl + clic : plusieurs modules. Les logs sont effacés au bout de 24 h.", w - U.R(1.2), 0.52)
        U.Dessiner(mp, U.R(0.6), 0)
    end

    -- ---------------- contenu ----------------
    local zone = vWin:Add("Panel")
    zone:SetPos(iCote + 1, iHaut + 1)
    zone:SetSize(W - iCote - 1, H - iHaut - 1)
    M.zone = zone
    -- SUNSET PERF 22/12/2026 : le direct a pu accumuler des milliers de lignes a la session
    -- precedente ; on n'en redessine qu'une page, remplacee juste apres par la reponse du serveur
    for i = #M.lignes, S.Config.ParPage + 1, -1 do M.lignes[i] = nil end
    M.ConstruireListe(zone)
    M.Demander()
end

-- ==========================================================================
-- La liste des logs
-- ==========================================================================
local LIGNE = {}

function LIGNE:Init()
    self:SetText("")
    self:SetCursor("arrow")
end

function LIGNE:Preparer(l, wTexte)
    self.l = l
    self.mp = U.MiseEnPage(l.txt, wTexte, 0.66, 8)
    self:SetTall(math.max(U.R(1.75), self.mp.h + U.R(0.7)))
end

function LIGNE:Paint(w, h)
    local l = self.l
    if not l then return end
    local bSurvol = self:IsHovered()
    local mod = S.ParId[l.m]
    local cMod = mod and mod.couleur or C.Gris
    -- une ligne sur deux plus claire
    if self.bImpair then U.Boite(U.R(0.3), 0, 0, w, h, U.A(C.Txt, 9)) end
    if bSurvol then U.Boite(U.R(0.3), 0, 0, w, h, C.Ligne) end
    if l.fNouveau then
        local a = math.Clamp(1 - (CurTime() - l.fNouveau) / 4, 0, 1)
        if a > 0 then U.Boite(U.R(0.3), 0, 0, w, h, U.A(C.Vert, 40 * a)) else l.fNouveau = nil end
    end
    local pad = U.R(0.6)
    local yT = U.R(0.35)
    -- heure
    U.Texte(U.Heure(l.t), U.F("Medium", 0.58), pad, yT + U.R(0.08), C.Gris, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    -- module
    local xMod = pad + U.R(4.9)
    local sMod = mod and mod.nom or "?"
    local fMod = U.F("Bold", 0.52)
    local wMod = U.Taille(sMod, fMod) + U.R(0.8)
    U.Boite(U.R(0.25), xMod, yT, wMod, U.R(1.0), U.A(cMod, 34))
    U.Texte(sMod, fMod, xMod + wMod / 2, yT + U.R(0.5), cMod, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    -- texte
    local mx, my = self:CursorPos()
    if not bSurvol then mx, my = nil, nil end
    self.sSurvol = U.Dessiner(self.mp, self.xTexte, yT, mx, my)
    -- bouton « Revoir » : combats, dégâts et morts rattachés à une scène
    self.bSurBouton = false
    if l.ref > 0 then
        local bw, bh = U.R(4.4), U.R(1.15)
        local bx, by = w - pad - bw, yT - U.R(0.05)
        local bIci = mx and mx >= bx and mx <= bx + bw and my >= by and my <= by + bh
        self.bSurBouton = bIci
        U.Boite(U.R(0.3), bx, by, bw, bh, bIci and C.Acc2 or U.A(C.Acc1, 225))
        U.Texte("▶ Revoir", U.F("Bold", 0.55), bx + bw / 2, by + bh / 2, C.Fond0, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    self:SetCursor((self.sSurvol or self.bSurBouton) and "hand" or "arrow")
end

function LIGNE:OnMousePressed(k)
    local l = self.l
    if not l then return end
    if k == MOUSE_LEFT then
        if self.bSurBouton then
            U.Son()
            M.OuvrirCombat(l.ref, l)
        elseif self.sSurvol then
            U.Son()
            M.FiltrerJoueur(self.sSurvol, M.NomDans(l.txt, self.sSurvol))
        end
    elseif k == MOUSE_RIGHT then
        if self.sSurvol then
            local sid = self.sSurvol
            local sNom = M.NomDans(l.txt, sid)
            U.MenuJoueur(sid, sNom, M.TousLogs, function() M.FiltrerJoueur(sid, sNom) end,
                (M.f.s1 and M.f.s1 ~= sid) and function() M.f.s2, M.f.n2 = sid, sNom M.MajPuces() M.Demander() end or nil)
        else
            local m = DermaMenu()
            m:AddOption("Copier la ligne", function() U.Copier(os.date("%d/%m %H:%M:%S", l.t) .. " [" .. (S.ParId[l.m] and S.ParId[l.m].nom or "?") .. "] " .. S.Brut(l.txt)) end):SetIcon("icon16/page_copy.png")
            if l.ref > 0 then
                m:AddOption("Revoir le combat en 3D", function() M.OuvrirCombat(l.ref, l) end):SetIcon("icon16/control_play.png")
            end
            m:Open()
        end
    end
end
vgui.Register("SLogs.Ligne", LIGNE, "DButton")

function M.NomDans(sTxt, sid)
    for _, g in ipairs(S.Segments(sTxt)) do
        if g[1] == 1 and g[3] == sid then return g[2] end
    end
end

function M.FiltrerJoueur(sid, sNom)
    M.f.s1, M.f.n1 = sid, sNom
    M.f.s2, M.f.n2 = nil, nil
    M.MajPuces()
    M.Demander()
end

function M.ConstruireListe(zone)
    zone:Clear()
    local W, H = zone:GetWide(), zone:GetTall()
    local pad = U.R(0.8)

    local liste = zone:Add("Panel")
    liste:SetSize(W, H)
    M.pListe = liste

    -- barre de recherche
    local e = Entree(liste, "Rechercher : un nom, un mot, un SteamID…")
    e:SetPos(pad, pad)
    e:SetSize(W - pad * 2 - U.R(5.6), U.R(1.75))
    e.iDecal = U.R(0.6)
    M.eRecherche = e
    if M.f.txt ~= "" then e:SetText(M.f.txt) end

    local bPeriode = Bouton(liste, "", function(s)
        local m = DermaMenu()
        for _, p in ipairs(tPeriodes) do
            m:AddOption("Dernières " .. p[1], function()
                M.f.depuis, M.f.jusqua, M.f.sPeriode = p[2], 0, nil
                M.MajPuces()
                M.Demander()
            end)
        end
        m:Open()
    end, "contour")
    bPeriode:SetSize(U.R(5.2), U.R(1.75))
    bPeriode:SetPos(W - pad - U.R(5.2), pad)
    bPeriode.Paint = function(s, w, h)
        U.Cadre(U.R(0.35), 0, 0, w, h, s:IsHovered() and C.Survol or C.Carte, C.Trait)
        U.Texte(Quand() .. "  ▾", U.F("SemiBold", 0.6), w / 2, h / 2, C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    -- suggestions de joueurs connectés
    local sug = liste:Add("DPanel")
    sug:SetVisible(false)
    sug:SetDrawOnTop(true)
    sug.Paint = function(s, w, h) U.Cadre(U.R(0.35), 0, 0, w, h, C.Carte2, C.Trait2) end
    local function Suggestions(sTxt)
        sug:Clear()
        sTxt = string.lower(string.Trim(sTxt or ""))
        if #sTxt < 2 or S.VersSID64(sTxt) then sug:SetVisible(false) return end
        local tTrouve = {}
        for _, p in ipairs(player.GetAll()) do
            local a = string.lower(p:Nick())
            local b = isfunction(p.SteamName) and string.lower(p:SteamName()) or ""
            if string.find(a, sTxt, 1, true) or string.find(b, sTxt, 1, true) then
                tTrouve[#tTrouve + 1] = p
                if #tTrouve >= 6 then break end
            end
        end
        if #tTrouve == 0 then sug:SetVisible(false) return end
        local hL = U.R(1.6)
        sug:SetPos(pad, pad + U.R(1.85))
        sug:SetSize(U.R(18), #tTrouve * hL + U.R(0.4))
        for i, p in ipairs(tTrouve) do
            local b = sug:Add("DButton")
            b:SetText("")
            b:SetPos(U.R(0.2), U.R(0.2) + (i - 1) * hL)
            b:SetSize(U.R(17.6), hL)
            local sid, sNom, sJob = p:SteamID64(), p:Nick(), team.GetName(p:Team())
            local cJob = team.GetColor(p:Team())
            local av = b:Add("AvatarImage")
            av:SetSize(hL - U.R(0.4), hL - U.R(0.4))
            av:SetPos(U.R(0.3), U.R(0.2))
            av:SetSteamID(sid, 32)
            av:SetMouseInputEnabled(false)
            b.Paint = function(s, w, h)
                if s:IsHovered() then U.Boite(U.R(0.25), 0, 0, w, h, C.Survol) end
                U.Texte(sNom, U.F("SemiBold", 0.62), hL + U.R(0.1), h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                U.Texte(sJob, U.F("Medium", 0.55), w - U.R(0.5), h / 2, cJob, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
            b.DoClick = function()
                U.Son()
                e:SetText("")
                M.f.txt = ""
                sug:SetVisible(false)
                M.FiltrerJoueur(sid, sNom)
            end
        end
        sug:SetVisible(true)
        sug:MoveToFront()
    end

    local function Appliquer(sTxt)
        sTxt = string.Trim(sTxt or "")
        local sid = S.VersSID64(sTxt)
        if sid then
            local p = U.JoueurDe(sid)
            e:SetText("")
            M.f.txt = ""
            M.FiltrerJoueur(sid, IsValid(p) and p:Nick() or nil)
            return
        end
        if sTxt == M.f.txt then return end
        M.f.txt = sTxt
        M.MajPuces()
        M.Demander()
    end
    e.OnValueChange = function(s, v)
        Suggestions(v)
        timer.Create("SLogs.Recherche", 0.5, 1, function()
            if IsValid(s) then Appliquer(s:GetText()) end
        end)
    end
    e.OnEnter = function(s)
        timer.Remove("SLogs.Recherche")
        sug:SetVisible(false)
        Appliquer(s:GetText())
    end
    e.OnLoseFocus = function()
        timer.Simple(0.2, function() if IsValid(sug) then sug:SetVisible(false) end end)
    end

    -- puces des filtres
    local puces = liste:Add("Panel")
    puces:SetPos(pad, pad + U.R(1.75) + U.R(0.45))
    puces:SetSize(W - pad * 2, U.R(1.35))
    M.pPuces = puces

    -- la liste
    local yListe = pad + U.R(1.75) + U.R(0.45) + U.R(1.35) + U.R(0.45)
    local hPied = U.R(1.9)
    local sp = liste:Add("DScrollPanel")
    sp:SetPos(pad * 0.5, yListe)
    sp:SetSize(W - pad, H - yListe - hPied)
    Defilement(sp)
    M.sp = sp
    local wLigne = sp:GetWide() - U.R(0.6)
    local xTexte = U.R(0.6) + U.R(4.9) + U.R(6.3)

    local function Creer(l, bEnHaut)
        local r = sp:Add("SLogs.Ligne")
        r:Dock(TOP)
        r:DockMargin(0, 0, U.R(0.15), 1)
        r.xTexte = xTexte
        local wTexte = wLigne - xTexte - U.R(0.6) - ((l.ref > 0) and U.R(5) or 0)
        r:Preparer(l, wTexte)
        if bEnHaut then r:MoveToBack() end
        return r
    end
    -- lignes alternées : la parité suit la place de la ligne dans M.lignes (ordre d'affichage)
    local function Parites()
        local tIdx = {}
        for i, l in ipairs(M.lignes) do tIdx[l] = i end
        for _, r in ipairs(sp:GetCanvas():GetChildren()) do
            if r.l then r.bImpair = (tIdx[r.l] or 1) % 2 == 0 end
        end
    end

    local vide = liste:Add("Panel")
    vide:SetPos(pad, yListe + U.R(3))
    vide:SetSize(W - pad * 2, U.R(4))
    vide:SetMouseInputEnabled(false)
    vide.Paint = function(s, w, h)
        if M.bCharge and #M.lignes == 0 then
            U.Texte("Chargement…", U.F("SemiBold", 0.72), w / 2, h / 2, C.Gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        elseif not M.bCharge and #M.lignes == 0 then
            U.Texte("Aucun log ne correspond.", U.F("SemiBold", 0.72), w / 2, h / 2 - U.R(0.5), C.Gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            U.Texte("Change les filtres ou la période.", U.F("Medium", 0.6), w / 2, h / 2 + U.R(0.6), C.Gris2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    -- pied : compteur + plus anciens
    local pied = liste:Add("Panel")
    pied:SetPos(pad, H - hPied)
    pied:SetSize(W - pad * 2, hPied)
    pied.Paint = function(s, w, h)
        local sTxt = string.Comma(#M.lignes) .. " log" .. (#M.lignes > 1 and "s" or "") .. " affiché" .. (#M.lignes > 1 and "s" or "")
        if M.iMs then sTxt = sTxt .. "  ·  recherche en " .. M.iMs .. " ms" end
        if M.bSuite then sTxt = sTxt .. "  ·  descends pour voir les plus anciens" end
        U.Texte(sTxt, U.F("Medium", 0.56), 0, h / 2, C.Gris2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if M.bCharge and #M.lignes > 0 then
            U.Texte("Chargement…", U.F("SemiBold", 0.56), w, h / 2, C.Acc1, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end

    -- chargement des plus anciens en bas de la liste
    sp.Think = function(s)
        local vb = s:GetVBar()
        if M.bSuite and not M.bCharge and vb.CanvasSize > 0 and vb:GetScroll() >= vb.CanvasSize - U.R(3)
            and RealTime() > (s.fAttente or 0) then
            s.fAttente = RealTime() + 0.5 -- SUNSET 22/12/2026 : pas de demandes en boucle apres une erreur
            M.Demander(true)
        end
    end

    M.Remplir = function(bNouvelle)
        if not IsValid(sp) then return end
        if bNouvelle then
            sp:Clear()
            sp:GetVBar():SetScroll(0)
            for i, l in ipairs(M.lignes) do Creer(l).bImpair = i % 2 == 0 end
        else
            local n = #sp:GetCanvas():GetChildren()
            for i = n + 1, #M.lignes do Creer(M.lignes[i]).bImpair = i % 2 == 0 end
        end
    end
    M.AjouterEnHaut = function(tNew)
        if not IsValid(sp) or #tNew == 0 then return end
        for i = #tNew, 1, -1 do Creer(tNew[i], true) end
        sp:InvalidateLayout(true)
        sp:GetCanvas():InvalidateLayout(true)
        Parites()
        -- SUNSET PERF 22/12/2026 : panel laisse ouvert, liste tout en haut : on repart d'une page
        -- neuve au lieu d'empiler des lignes sans fin (jamais pendant un replay)
        if #M.lignes > 600 and not M.bCharge and liste:IsVisible() and sp:GetVBar():GetScroll() <= 0 then
            M.Demander()
        end
    end

    M.MajPuces()
    if #M.lignes > 0 then M.Remplir(true) end
end

function M.MajPuces()
    local p = M.pPuces
    if not IsValid(p) then return end
    p:Clear()
    local x = 0
    local function Ajout(sTxt, cCoul, fn)
        local b = Puce(p, sTxt, cCoul, fn)
        b:SetPos(x, 0)
        x = x + b:GetWide() + U.R(0.35)
    end
    local f = M.f
    if f.s1 then
        Ajout("Joueur : " .. (f.n1 or util.SteamIDFrom64(f.s1)), C.Acc1, function()
            f.s1, f.n1, f.s2, f.n2 = f.s2, f.n2, nil, nil
            M.MajPuces() M.Demander()
        end)
    end
    if f.s2 then
        Ajout("Avec : " .. (f.n2 or util.SteamIDFrom64(f.s2)), C.Acc2, function()
            f.s2, f.n2 = nil, nil
            M.MajPuces() M.Demander()
        end)
    end
    if f.txt ~= "" then
        Ajout("Texte : « " .. f.txt .. " »", C.Bleu, function()
            f.txt = ""
            if IsValid(M.eRecherche) then M.eRecherche:SetText("") end
            M.MajPuces() M.Demander()
        end)
    end
    if f.depuis > 0 or f.jusqua > 0 then
        Ajout("Période : " .. Quand(), C.Vert, function()
            f.depuis, f.jusqua, f.sPeriode = 0, 0, nil
            M.MajPuces() M.Demander()
        end)
    end
    if x == 0 then
        local t = p:Add("Panel")
        t:SetSize(p:GetWide(), p:GetTall())
        t.Paint = function(s, w, h)
            U.Texte("Aucun filtre : tous les logs des 24 dernières heures. Clique sur un nom pour voir ses logs.",
                U.F("Medium", 0.56), 0, h / 2, C.Gris2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end
end

-- ==========================================================================
-- Combat : on remplace la liste par la fiche du combat
-- ==========================================================================
function M.OuvrirCombat(iRef, l)
    if not IsValid(M.zone) or not S.Scene then return end
    if IsValid(M.pListe) then M.pListe:SetVisible(false) end
    S.Scene.Ouvrir(M.zone, iRef, l, function()
        if IsValid(M.pListe) then M.pListe:SetVisible(true) end
    end)
end

-- ==========================================================================
-- Recherche avancée (fenêtre par-dessus la liste)
-- ==========================================================================
function M.Avancee()
    if not IsValid(M.zone) then return end
    if IsValid(M.pAvancee) then M.pAvancee:Remove() return end
    local f = M.f
    local zone = M.zone
    local W, H = zone:GetWide(), zone:GetTall()
    local p = zone:Add("DPanel")
    p:SetSize(W, H)
    p:MoveToFront()
    M.pAvancee = p
    p.Paint = function(s, w, h)
        surface.SetDrawColor(C.Bas)
        surface.DrawRect(0, 0, w, h)
    end
    local pad = U.R(1.2)
    local x0, wCol = pad, math.min(U.R(36), W - pad * 2)
    local y = pad

    local function Libelle(sTxt, sAide)
        local l = p:Add("Panel")
        l:SetPos(x0, y)
        l:SetSize(wCol, U.R(1.1))
        l.Paint = function(s, w, h)
            U.Texte(sTxt, U.F("Bold", 0.62), 0, h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if sAide then
                local wT = U.Taille(sTxt, U.F("Bold", 0.62))
                U.Texte(sAide, U.F("Medium", 0.55), wT + U.R(0.6), h / 2, C.Gris2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
        y = y + U.R(1.25)
    end

    local tTitre = p:Add("Panel")
    tTitre:SetPos(x0, y)
    tTitre:SetSize(W - pad * 2, U.R(1.6))
    tTitre.Paint = function(s, w, h)
        U.Texte("Recherche avancée", U.F("Bold", 0.9), 0, h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    y = y + U.R(2.3)

    -- joueurs
    local tChoix = {}
    local function ChampJoueur(sTitre, sAide, sid, sNom)
        Libelle(sTitre, sAide)
        local e = Entree(p, "SteamID, SteamID64 ou lien de profil")
        e:SetPos(x0, y)
        e:SetSize(wCol - U.R(6.4), U.R(1.7))
        e:SetText(sid and util.SteamIDFrom64(sid) or "")
        e.sNom = sNom
        local b = Bouton(p, "Choisir ▾", function()
            local m = DermaMenu()
            local tJ = player.GetAll()
            table.sort(tJ, function(a, b2) return string.lower(a:Nick()) < string.lower(b2:Nick()) end)
            for _, pl in ipairs(tJ) do
                m:AddOption(pl:Nick() .. "  (" .. team.GetName(pl:Team()) .. ")", function()
                    e:SetText(pl:SteamID())
                    e.sNom = pl:Nick()
                end)
            end
            m:Open()
        end, "contour")
        b:SetPos(x0 + wCol - U.R(6), y)
        b:SetSize(U.R(6), U.R(1.7))
        y = y + U.R(2.4)
        return e
    end
    local e1 = ChampJoueur("Joueur", "tous les logs qui le concernent", f.s1, f.n1)
    local e2 = ChampJoueur("Avec le joueur", "seulement les logs entre les deux", f.s2, f.n2)

    Libelle("Le log contient", "un mot, un nom RP, une arme, un keypad…")
    local eTxt = Entree(p, "Texte (facultatif)")
    eTxt:SetPos(x0, y)
    eTxt:SetSize(wCol, U.R(1.7))
    eTxt:SetText(f.txt or "")
    y = y + U.R(2.4)

    -- modules
    Libelle("Modules", "aucun coché = tous")
    local tMods = table.Copy(f.mods)
    local xm, ym = x0, y
    local wMax = W - pad * 2
    for _, mod in ipairs(S.ModulesDe(LocalPlayer())) do
        local fM = U.F("SemiBold", 0.58)
        local bw = U.Taille(mod.nom, fM) + U.R(1.6)
        if xm + bw > x0 + wMax then xm, ym = x0, ym + U.R(1.6) end
        local b = vgui.Create("DButton", p)
        b:SetText("")
        b:SetPos(xm, ym)
        b:SetSize(bw, U.R(1.35))
        b.DoClick = function() U.Son() tMods[mod.id] = (not tMods[mod.id]) or nil end
        b.Paint = function(s, w, h)
            local bOn = tMods[mod.id]
            U.Boite(h / 2, 0, 0, w, h, bOn and U.A(mod.couleur, 70) or (s:IsHovered() and C.Survol or C.Carte))
            U.Rond(U.R(0.55), h / 2, U.R(0.18), mod.couleur)
            U.Texte(mod.nom, fM, U.R(0.95), h / 2, bOn and C.Txt or C.Txt2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        xm = xm + bw + U.R(0.35)
    end
    y = ym + U.R(2.2)

    -- période
    Libelle("Période", "heures du jour ; si « de » est après maintenant, c'est la veille")
    local tPer = { depuis = f.depuis, jusqua = f.jusqua }
    local xp = x0
    for _, per in ipairs(tPeriodes) do
        local b = vgui.Create("DButton", p)
        b:SetText("")
        b:SetPos(xp, y)
        b:SetSize(U.R(3.6), U.R(1.35))
        b.DoClick = function() U.Son() tPer.depuis, tPer.jusqua, tPer.bPerso = per[2], 0, false end
        b.Paint = function(s, w, h)
            local bOn = not tPer.bPerso and tPer.depuis == per[2] and tPer.jusqua == 0
            U.Boite(h / 2, 0, 0, w, h, bOn and U.A(C.Vert, 70) or (s:IsHovered() and C.Survol or C.Carte))
            U.Texte(per[1], U.F("SemiBold", 0.58), w / 2, h / 2, bOn and C.Txt or C.Txt2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        xp = xp + U.R(3.95)
    end
    y = y + U.R(1.8)
    local lDe = p:Add("Panel")
    lDe:SetPos(x0, y)
    lDe:SetSize(U.R(2.2), U.R(1.7))
    lDe.Paint = function(s, w, h) U.Texte("ou de", U.F("SemiBold", 0.6), 0, h / 2, C.Txt2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
    local eDe = Entree(p, "14:00")
    eDe:SetPos(x0 + U.R(2.3), y)
    eDe:SetSize(U.R(3.6), U.R(1.7))
    local lA = p:Add("Panel")
    lA:SetPos(x0 + U.R(6.2), y)
    lA:SetSize(U.R(1.2), U.R(1.7))
    lA.Paint = function(s, w, h) U.Texte("à", U.F("SemiBold", 0.6), w / 2, h / 2, C.Txt2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
    local eA = Entree(p, "15:30")
    eA:SetPos(x0 + U.R(7.5), y)
    eA:SetSize(U.R(3.6), U.R(1.7))
    local function Perso() tPer.bPerso = true end
    eDe.OnValueChange, eA.OnValueChange = Perso, Perso
    y = y + U.R(2.6)

    -- « HH:MM » -> secondes écoulées depuis cette heure (aujourd'hui, ou hier si c'est dans le futur)
    local function Ecart(s)
        local h, m = string.match(string.Trim(s or ""), "^(%d%d?)[:hH](%d%d)$")
        if not h then h = string.match(string.Trim(s or ""), "^(%d%d?)[hH]?$") m = "0" end
        h, m = tonumber(h), tonumber(m)
        if not h or h > 23 or m > 59 then return nil end
        local d = os.date("*t")
        d.hour, d.min, d.sec = h, m, 0
        local t = os.time(d)
        if t > os.time() then t = t - 86400 end
        return math.max(0, os.time() - t)
    end

    local bOk = Bouton(p, "Rechercher", function()
        local s1, s2 = S.VersSID64(e1:GetText()), S.VersSID64(e2:GetText())
        if e1:GetText() ~= "" and not s1 then notification.AddLegacy("Le SteamID du joueur n'est pas valide.", NOTIFY_ERROR, 4) return end
        if e2:GetText() ~= "" and not s2 then notification.AddLegacy("Le SteamID du 2e joueur n'est pas valide.", NOTIFY_ERROR, 4) return end
        local function Nom(sid, e)
            if not sid then return nil end
            local pl = U.JoueurDe(sid)
            return IsValid(pl) and pl:Nick() or e.sNom
        end
        f.s1, f.n1 = s1, Nom(s1, e1)
        f.s2, f.n2 = s2, Nom(s2, e2)
        if not f.s1 then f.s1, f.n1, f.s2, f.n2 = f.s2, f.n2, nil, nil end
        f.txt = string.Trim(eTxt:GetText())
        f.mods = tMods
        if tPer.bPerso and (eDe:GetText() ~= "" or eA:GetText() ~= "") then
            local iDe, iA = Ecart(eDe:GetText()), Ecart(eA:GetText())
            if eDe:GetText() ~= "" and not iDe then notification.AddLegacy("Heure de début : écris-la comme 14:00.", NOTIFY_ERROR, 4) return end
            if eA:GetText() ~= "" and not iA then notification.AddLegacy("Heure de fin : écris-la comme 15:30.", NOTIFY_ERROR, 4) return end
            f.depuis, f.jusqua = iDe or 0, iA or 0
            f.sPeriode = (eDe:GetText() ~= "" and ("de " .. eDe:GetText()) or "") .. (eA:GetText() ~= "" and (" à " .. eA:GetText()) or "")
        else
            f.depuis, f.jusqua, f.sPeriode = tPer.depuis or 0, 0, nil
        end
        if IsValid(M.eRecherche) then M.eRecherche:SetText(f.txt) end
        p:Remove()
        M.MajPuces()
        M.Demander()
    end, "plein")
    bOk:SetPos(x0, y)
    bOk:SetSize(U.R(7), U.R(1.8))
    local bRaz = Bouton(p, "Tout effacer", function()
        M.f = { mods = {}, txt = "", depuis = 0, jusqua = 0 }
        if IsValid(M.eRecherche) then M.eRecherche:SetText("") end
        p:Remove()
        M.MajPuces()
        M.Demander()
    end, "contour")
    bRaz:SetPos(x0 + U.R(7.5), y)
    bRaz:SetSize(U.R(6), U.R(1.8))
    local bAnnuler = Bouton(p, "Annuler", function() p:Remove() end, "discret")
    bAnnuler:SetPos(x0 + U.R(14), y)
    bAnnuler:SetSize(U.R(5), U.R(1.8))
end
]=])
A("addons/sunseteasy_slogs/lua/","slogs/cl_menu_html.lua",[=[
--[[
    Sunset Logs - le panneau DHTML (clients 64 bits), dans le style des menus Sunset

    La page (cl_html.lua) dessine tout ; le Lua garde l'état des filtres, parle au serveur
    (cl_menu.lua) et pose la vue 3D du replay (cl_combat.lua) par-dessus la page, à l'endroit
    que le JS lui indique. Les clients 32 bits ont la version Lua (M.OuvrirLua).

    JS -> Lua (objet « slogs ») : Fermer, Filtres(json), Suite, Combat(ref), FermerCombat,
      Vue(x, y, w, h), Lire(b), Vitesse(v), Aller(t), Option(nom, v), Suivre(i), Recadrer,
      Copier(s), Profil(sid), Avatar(sid), Joueurs, Son, Etat(n), Pret
    Lua -> JS : SL.recu(nom) après window.__sl (JSON en morceaux), SL.t(...), SL.echap(),
      SL.fermer(), SL.avatar(sid, url), SL.fermerCombat()
]]

SLogs = SLogs or {}
local S = SLogs
local U = S.UI
S.Menu = S.Menu or {}
local M = S.Menu

-- ==========================================================================
-- Envoi au JS
-- ==========================================================================
local function JS(s)
    if IsValid(M.vHTML) then M.vHTML:QueueJavascript(s) end
end

-- codes du texte enrichi (\1 à \6) -> caractères U+E001 à U+E006 (le JSON garde les octets de contrôle mal)
local function Marques(s)
    return (string.gsub(s or "", "[\1-\6]", function(c) return "\238\128" .. string.char(128 + string.byte(c)) end))
end

local function Echapper(s)
    s = string.gsub(s, "\\", "\\\\")
    s = string.gsub(s, "'", "\\'")
    s = string.gsub(s, "\n", "\\n")
    s = string.gsub(s, "\r", "\\r")
    s = string.gsub(s, "\226\128\168", "\\u2028")
    s = string.gsub(s, "\226\128\169", "\\u2029")
    return s
end

-- Données vers SL[sNom], en morceaux de 4 Ko coupés entre deux caractères UTF-8
local function Envoyer(sNom, t)
    if not IsValid(M.vHTML) then return end
    local sJson = util.TableToJSON(t) or "{}"
    JS("window.__sl='';")
    local i, n = 1, #sJson
    while i <= n do
        local j = math.min(i + 4095, n)
        while j < n and j > i do
            local b = string.byte(sJson, j + 1)
            if b >= 128 and b < 192 then j = j - 1 else break end
        end
        JS("window.__sl+='" .. Echapper(string.sub(sJson, i, j)) .. "';")
        i = j + 1
    end
    JS("window.SL&&SL.recu('" .. sNom .. "');")
end
M.EnvoyerJS = Envoyer

local function Ligne(l)
    return { l.id or 0, l.t or 0, l.m or 0, l.ref or 0, Marques(l.txt) }
end

local function Hex(c)
    if not c then return "#9aa0c3" end
    return string.format("#%02x%02x%02x", c.r or 255, c.g or 255, c.b or 255)
end

local function Joueurs()
    local t = {}
    for _, p in ipairs(player.GetHumans()) do
        local iT = p:Team()
        t[#t + 1] = { p:SteamID64() or "0", p:Nick(), team.GetName(iT) or "", Hex(team.GetColor(iT)) }
    end
    return t
end

local function Compte()
    local t = {}
    for m, n in pairs(M.compte or {}) do t[#t + 1] = { m, n } end
    return t
end

-- Filtres Lua -> forme du JS
local function FiltresJS()
    local f = M.f
    local tMods = {}
    for m in pairs(f.mods or {}) do tMods[#tMods + 1] = m end
    table.sort(tMods)
    return { mods = tMods, s1 = f.s1 or "", n1 = f.n1 or "", s2 = f.s2 or "", n2 = f.n2 or "", txt = f.txt or "",
        depuis = f.depuis or 0, jusqua = f.jusqua or 0, per = f.sPeriode or "" }
end

local function NomConnecte(sid)
    local p = U.JoueurDe and U.JoueurDe(sid)
    return IsValid(p) and p:Nick() or nil
end

-- ==========================================================================
-- Avatars Steam (cache, une requête par joueur)
-- ==========================================================================
local tAv, tAvAttente = {}, {}
local function Avatar(sid, fn)
    if not isstring(sid) or not string.match(sid, "^7656119%d+$") then return end
    if tAv[sid] then fn(tAv[sid]) return end
    if SF4 and isfunction(SF4.GetAvatarURL) then
        SF4:GetAvatarURL(sid, function(_, sUrl) tAv[sid] = sUrl fn(sUrl) end)
        return
    end
    if tAvAttente[sid] then return end
    tAvAttente[sid] = true
    http.Fetch("https://steamcommunity.com/profiles/" .. sid .. "/?xml=1", function(sBody)
        local sUrl = isstring(sBody) and (string.match(sBody, "<avatarMedium><!%[CDATA%[(.-)%]%]></avatarMedium>")
            or string.match(sBody, "<avatarIcon><!%[CDATA%[(.-)%]%]></avatarIcon>"))
        if sUrl and string.find(sUrl, "^https?://") then tAv[sid] = sUrl fn(sUrl) end
    end, function() end)
end

-- ==========================================================================
-- Le replay dans la page
-- ==========================================================================
local function FermerCombatHTML()
    if S.Scene and S.Scene.Fermer then S.Scene.Fermer() end
    JS("window.SL&&SL.fermerCombat&&SL.fermerCombat();")
end

local function EnvoyerTemps()
    local Z = S.Scene
    if not Z or not Z.sc or not Z.cam then return end
    local sMode = Z.cam.mode == "vue" and "vue" or (Z.cam.mode == "suivre" and "suivre" or "libre")
    JS(string.format("window.SL&&SL.t(%.2f,%d,%s,%d,'%s',%d,%d,%d);", Z.t or 0, Z.bLecture and 1 or 0,
        tostring(Z.vitesse or 1), Z.iSuivi or 0, sMode, Z.bRayons and 1 or 0, Z.bTemoins and 1 or 0, Z.bTraces and 1 or 0))
end

-- ==========================================================================
-- Ouverture
-- ==========================================================================
function M.OuvrirHTML()
    if IsValid(M.pnl) then M.pnl:Remove() end
    local Z = S.Scene

    local vFrame = vgui.Create("DPanel")
    vFrame:SetSize(ScrW(), ScrH())
    vFrame:SetPos(0, 0)
    vFrame:MakePopup()
    vFrame.Paint = function() end
    M.pnl = vFrame
    M.nEnvoye = 0

    local vHTML = vgui.Create("DHTML", vFrame)
    vHTML:Dock(FILL)
    vHTML:SetMouseInputEnabled(true)
    vHTML:SetKeyBoardInputEnabled(true)
    M.vHTML = vHTML

    -- Échap : la page ferme d'abord ce qui est ouvert dessus (menu, recherche avancée, replay)
    local fEchap = 0
    local function Echap()
        if RealTime() - fEchap < 0.2 then return end
        fEchap = RealTime()
        JS("window.SL&&SL.echap();")
    end
    -- Fermeture complète (animation de la page puis suppression)
    vFrame.Fermer = function(s)
        if s.bFerme then return end
        s.bFerme = true
        s.bClosing = true
        if M.pnl == s then M.pnl = nil end
        M.Direct()
        FermerCombatHTML()
        JS("window.SL&&SL.fermer();")
        timer.Simple(0.2, function() if IsValid(s) then s:Remove() end end)
    end
    -- Échap qui ouvre le menu pause : SunsetUI.CloseTop appelle Close
    vFrame.Close = function() Echap() end
    vFrame.OnRemove = function(s)
        if SunsetUI and SunsetUI.PopMenu then SunsetUI.PopMenu(s) end
        if M.pnl == s then M.pnl = nil M.Direct() end
        if M.vHTML == vHTML then M.vHTML = nil end
        if S.Scene and S.Scene.Fermer then S.Scene.Fermer() end
    end
    if SunsetUI and SunsetUI.PushMenu then SunsetUI.PushMenu(vFrame) end

    -- Échap quel que soit le panel qui a le focus (on attend le relâchement de la touche d'ouverture)
    vFrame.bEchapArme = false
    local fT = 0
    vFrame.Think = function(s)
        if input.IsKeyDown(KEY_ESCAPE) then
            if s.bEchapArme then
                s.bEchapArme = false
                Echap()
                if gui.IsGameUIVisible() then gui.HideGameUI() end
            end
        else
            s.bEchapArme = true
        end
        -- replay : avance du temps et état envoyé à la page 15 fois par seconde
        if Z and Z.sc then
            Z.Avancer(FrameTime())
            if RealTime() > fT then
                fT = RealTime() + 1 / 15
                EnvoyerTemps()
            end
        end
    end

    -- ---------------- fonctions appelées par la page ----------------
    local function F(sNom, fn) vHTML:AddFunction("slogs", sNom, fn) end

    F("Fermer", function() M.Fermer() end)
    F("Son", function() U.Son() end)
    F("Etat", function(n) vFrame.iNiveau = tonumber(n) or 0 end)
    F("Pret", function() if IsValid(vHTML) then vHTML:RequestFocus() end end)

    F("Filtres", function(sJson)
        local t = isstring(sJson) and util.JSONToTable(sJson)
        if not istable(t) then return end
        local f = { mods = {}, txt = "", depuis = 0, jusqua = 0 }
        for _, m in ipairs(istable(t.mods) and t.mods or {}) do
            m = tonumber(m)
            if m and S.ParId[m] then f.mods[m] = true end
        end
        local function Joueur(s, sNom)
            if not isstring(s) or s == "" then return nil, nil end
            local sid = S.VersSID64(s)
            if not sid then return false end
            return sid, NomConnecte(sid) or (isstring(sNom) and sNom ~= "" and sNom or nil)
        end
        local s1, n1 = Joueur(t.s1, t.n1)
        local s2, n2 = Joueur(t.s2, t.n2)
        if s1 == false or s2 == false then
            Envoyer("erreur", { "Ce SteamID n'est pas valide." })
            return
        end
        f.s1, f.n1, f.s2, f.n2 = s1, n1, s2, n2
        if not f.s1 then f.s1, f.n1, f.s2, f.n2 = f.s2, f.n2, nil, nil end
        local sTxt = string.Trim(isstring(t.txt) and t.txt or "")
        -- un SteamID tapé dans la recherche filtre sur ce joueur
        local sid = sTxt ~= "" and S.VersSID64(sTxt)
        if sid then
            if not f.s1 then f.s1, f.n1 = sid, NomConnecte(sid)
            elseif f.s1 ~= sid then f.s2, f.n2 = sid, NomConnecte(sid) end
            sTxt = ""
        end
        f.txt = string.sub(sTxt, 1, 100)
        f.depuis = math.Clamp(math.floor(tonumber(t.depuis) or 0), 0, 86400)
        f.jusqua = math.Clamp(math.floor(tonumber(t.jusqua) or 0), 0, 86400)
        f.sPeriode = (isstring(t.per) and t.per ~= "") and string.sub(t.per, 1, 40) or nil
        M.f = f
        M.Demander()
        Envoyer("filtres", FiltresJS())
    end)

    F("Suite", function() M.Demander(true) end)

    F("Joueurs", function() Envoyer("joueurs", Joueurs()) end)

    F("Avatar", function(sid)
        Avatar(sid, function(sUrl)
            JS("window.SL&&SL.avatar('" .. Echapper(sid) .. "','" .. Echapper(sUrl) .. "');")
        end)
    end)

    F("Copier", function(s)
        if not isstring(s) then return end
        s = string.gsub(s, "[\238][\128][\129-\134]", "")
        U.Copier(s)
    end)

    F("Profil", function(sid)
        if isstring(sid) and string.match(sid, "^7656119%d+$") then
            gui.OpenURL("https://steamcommunity.com/profiles/" .. sid)
        end
    end)

    -- replay
    F("Combat", function(iRef)
        iRef = math.floor(tonumber(iRef) or 0)
        if iRef <= 0 or not Z then return end
        Z.Demander(iRef, function(sc)
            if not IsValid(vHTML) then return end
            local vue = Z.CreerVue(vHTML, function() if IsValid(vHTML) then vHTML:RequestFocus() end end)
            vue:SetVisible(false)
            Envoyer("combat", Z.Resume(sc))
        end, function(s)
            Envoyer("combatErreur", { s })
        end)
    end)
    F("FermerCombat", function() if Z then Z.Fermer() end end)
    F("Vue", function(x, y, w, h)
        local vue = Z and Z.vue
        if not IsValid(vue) then return end
        x, y, w, h = math.floor(tonumber(x) or 0), math.floor(tonumber(y) or 0), math.floor(tonumber(w) or 0), math.floor(tonumber(h) or 0)
        if w < 10 or h < 10 then vue:SetVisible(false) return end
        vue:SetPos(x, y)
        vue:SetSize(w, h)
        vue:SetVisible(true)
    end)
    F("Lire", function(b)
        if not Z then return end
        b = tonumber(b) or -1
        if b < 0 then Z.Lire() else Z.Lire(b == 1) end
        EnvoyerTemps()
    end)
    F("Vitesse", function(v)
        v = tonumber(v)
        if Z and v and v >= 0.1 and v <= 8 then Z.vitesse = v end
        EnvoyerTemps()
    end)
    F("Aller", function(t) if Z then Z.Aller(t) end EnvoyerTemps() end)
    F("Option", function(sNom, v)
        if not Z then return end
        local b = tonumber(v) == 1
        if sNom == "rayons" then Z.bRayons = b
        elseif sNom == "temoins" then Z.bTemoins = b
        elseif sNom == "traces" then Z.bTraces = b end
        EnvoyerTemps()
    end)
    F("Suivre", function(i) if Z then Z.Suivre(i) end EnvoyerTemps() end)
    F("Recadrer", function() if Z then Z.Recadrer() end EnvoyerTemps() end)

    -- ---------------- liens avec le réseau (cl_menu.lua) ----------------
    M.FermerCombat = FermerCombatHTML
    M.Remplir = function(bNouvelle)
        local t = {}
        for i = bNouvelle and 1 or (M.nEnvoye or 0) + 1, #M.lignes do t[#t + 1] = Ligne(M.lignes[i]) end
        M.nEnvoye = #M.lignes
        Envoyer("liste", { neuf = bNouvelle and true or false, l = t, suite = M.bSuite and true or false, ms = M.iMs or 0 })
    end
    M.AjouterEnHaut = function(tNew, tCompte)
        local c = {}
        for m, n in pairs(tCompte or {}) do c[#c + 1] = { m, n } end
        local l = {}
        for i, x in ipairs(tNew) do l[i] = Ligne(x) end
        M.nEnvoye = (M.nEnvoye or 0) + #tNew
        Envoyer("nouveaux", { c = c, l = l })
    end
    M.ErreurUI = function(s) Envoyer("erreur", { s }) end
    M.FiltresUI = function() Envoyer("filtres", FiltresJS()) end

    -- ---------------- la page ----------------
    local tMods = {}
    for _, m in ipairs(S.ModulesDe(LocalPlayer())) do
        tMods[#tMods + 1] = { id = m.id, nom = m.nom, groupe = m.groupe, c = Hex(m.couleur) }
    end
    local tPayload = { mods = tMods, groupes = S.GroupesDe(LocalPlayer()), compte = Compte(), srv = M.iSrv or 0, pret = M.bPret and true or false,
        f = FiltresJS(), joueurs = Joueurs() }
    local sJson = util.TableToJSON(tPayload) or "{}"
    sJson = string.gsub(sJson, "</", "<\\/")
    local sHtml = string.gsub(S.HTML or "", "__PAYLOAD__", function() return sJson end, 1)
    vHTML:SetHTML(sHtml)
    vHTML:MakePopup()

    M.Demander()
end
]=])

