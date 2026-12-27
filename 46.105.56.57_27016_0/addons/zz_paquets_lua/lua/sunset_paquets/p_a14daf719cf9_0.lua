-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_a14daf719cf9.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/sunseteasy_iphone/lua/","sunseteasy_iphone/cl_html_style.lua",[=[
--[[
    SunsetEasyRP - iPhone
    Interface DHTML (HTML/CSS/JS en long-string), style iPhone recent : Dynamic
    Island, coins tres arrondis, effets verre.

    L'interface est decoupee en TROIS fichiers, parce que GMod refuse d'envoyer
    aux clients un .lua de plus de 64 Ko compresse (elle en faisait 80) :
      cl_html_style.lua  <head>, CSS et squelette HTML     (HTMLParts[1])
      cl_html_core.lua   JS : mecanique du telephone       (HTMLParts[2])
      cl_html_apps.lua   JS : apps recentes, puis recollage (HTMLParts[3])
    Les trois morceaux sont concatenes a la fin de cl_html_apps.lua dans
    SunsetPhone.HTML. Une coupe est un simple saut de ligne : le contenu ne
    change pas, seul le fichier ou l'on edite change.

    Pont JS -> Lua : objet global "gmod" (AddFunction dans cl_phone.lua)
    Pont Lua -> JS : window.SP.<fonction>(table)  (SunsetPhone:Push)

    __ASSETS__ est remplace par asset://garrysmod/materials/sunseteasy_iphone/
    (icones dans apps/, fonds dans wallpapers/ du pack content).

    Ouvert dans un navigateur normal (sans "gmod"), la page recollee charge des
    donnees de demonstration : pratique pour retoucher le design.
]]--

SunsetPhone = SunsetPhone or {}
SunsetPhone.HTMLParts = {}

SunsetPhone.HTMLParts[1] = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
<style>
:root{--blue:#0a84ff;--green:#30d158;--red:#ff453a;--orange:#ff9f0a;--yellow:#ffd60a;--grey:#8e8e93;--grey2:#636366;--card:#1c1c1e;--card2:#2c2c2e;--sep:rgba(255,255,255,.09);--glass:rgba(255,255,255,.16);--gstroke:rgba(255,255,255,.18)}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none;-webkit-tap-highlight-color:transparent}
html{font-size:calc(100vw / 24.4)}
body{width:100vw;height:100vh;overflow:hidden;background:transparent;font-family:'Inter','SF Pro Text','Segoe UI',system-ui,sans-serif;color:#fff}
input,textarea{font-family:inherit;color:inherit;-webkit-user-select:text;user-select:text}
button{font-family:inherit;border:0;background:none;color:inherit;cursor:pointer}
svg{flex-shrink:0;width:1.1rem;height:1.1rem}
::-webkit-scrollbar{width:0;height:0}

/* ---------- Chassis ---------- */
#phone{position:absolute;left:.35rem;top:0;right:.35rem;bottom:0;border-radius:3.6rem;background:linear-gradient(160deg,#3b3b40,#151517);padding:.55rem;box-shadow:inset 0 0 0 .12rem rgba(255,255,255,.10)}
#power{position:absolute;right:-.3rem;top:11.5rem;width:.3rem;height:5.4rem;border-radius:0 .22rem .22rem 0;background:#2b2b2f;cursor:pointer}
.vol{position:absolute;left:-.3rem;width:.3rem;height:3rem;border-radius:.22rem 0 0 .22rem;background:#2b2b2f}
#screen{position:relative;width:100%;height:100%;border-radius:3.05rem;overflow:hidden;background:#000}
#wall{position:absolute;left:0;top:0;right:0;bottom:0;background:#0b0c1c center/cover no-repeat;transition:transform .45s ease,filter .45s ease}
body.inapp #wall{transform:scale(1.08);filter:blur(4px)}
body.hblur:not(.locked):not(.inapp) #wall{transform:scale(1.04);filter:blur(3px) brightness(.82)}

/* ---------- Dynamic Island + barre d'etat ---------- */
#island{position:absolute;left:50%;top:.72rem;transform:translateX(-50%);height:2.2rem;min-width:6.4rem;border-radius:1.5rem;background:#000;z-index:70;display:flex;align-items:center;gap:.55rem;padding:0 .8rem;transition:all .38s cubic-bezier(.3,1.25,.4,1);overflow:hidden;white-space:nowrap;font-size:.8rem;font-weight:600;box-shadow:0 0 0 .05rem rgba(255,255,255,.06)}
#island .cam{position:absolute;right:.7rem;top:50%;transform:translateY(-50%);width:.85rem;height:.85rem;border-radius:50%;background:radial-gradient(circle at 40% 40%,#2c3a5e,#080a12 70%)}
#island .ic{width:0;height:1.75rem;border-radius:.5rem;opacity:0;overflow:hidden;transition:opacity .2s ease .15s,width .3s ease;flex-shrink:0}
#island .txt{opacity:0;max-width:0;transition:opacity .2s ease .15s,max-width .3s ease;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;font-size:.76rem}
#island .txt b{white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#island.big .ic{width:1.9rem;height:1.9rem}
#island:not(.big){gap:0;padding:0 .6rem}
#island .txt b{display:block;font-size:.72rem;opacity:.7;font-weight:600}
#island.big{min-width:10.4rem;max-width:13.2rem;height:3.6rem;top:.62rem;padding:0 .65rem}
#island.big .ic,#island.big .txt{opacity:1}
#island.big .txt{max-width:9.6rem}
#island.big .cam{display:none}
#island .call{width:.55rem;height:.55rem;border-radius:50%;background:var(--green);margin-left:.2rem;animation:pulse 1.1s ease-in-out infinite}
@keyframes pulse{0%,100%{opacity:1}50%{opacity:.35}}
#status{position:absolute;left:0;right:0;top:0;height:3.4rem;display:flex;align-items:center;justify-content:space-between;padding:.15rem 1.9rem 0 2.1rem;z-index:60;font-size:1.02rem;font-weight:600}
#status .r{display:flex;align-items:center;gap:.42rem}
#status .l{cursor:default;padding:.3rem .5rem;margin-left:-.5rem;border-radius:.6rem;-webkit-user-select:none;user-select:none}
.sig{display:flex;align-items:flex-end;gap:.12rem;height:.82rem}.sig i{width:.21rem;background:#fff;border-radius:.06rem}
#status .net{font-size:.78rem;font-weight:700}
.bat{width:1.7rem;height:.86rem;border:.12rem solid rgba(255,255,255,.55);border-radius:.3rem;position:relative;padding:.09rem}.bat i{display:block;height:100%;background:#fff;border-radius:.12rem}
.bat:after{content:'';position:absolute;right:-.3rem;top:.2rem;width:.14rem;height:.32rem;background:rgba(255,255,255,.55);border-radius:0 .1rem .1rem 0}
#hbar{position:absolute;left:50%;bottom:0;transform:translateX(-50%);width:12rem;height:1.7rem;z-index:65;cursor:pointer}
#hbar:after{content:'';position:absolute;left:50%;bottom:.55rem;transform:translateX(-50%);width:8.6rem;height:.34rem;border-radius:.2rem;background:#fff;opacity:.9}
body.locked #hbar{display:none}

/* ---------- Ecran verrouille ---------- */
#lock{position:absolute;left:0;top:0;right:0;bottom:0;z-index:30;display:flex;flex-direction:column;align-items:center;padding-top:5.3rem;cursor:pointer;transition:opacity .35s ease,transform .35s ease}
#lock.hide{opacity:0;transform:translateY(-5%) scale(1.03);pointer-events:none}
#lock .date{font-size:1.15rem;font-weight:600;text-shadow:0 .1rem .6rem rgba(0,0,0,.35)}
#lock .time{font-size:6.2rem;font-weight:700;letter-spacing:-.035em;line-height:1;margin-top:.25rem;text-shadow:0 .2rem 1.2rem rgba(0,0,0,.35)}
#lock .notifs{width:100%;padding:1.5rem .9rem 0;display:flex;flex-direction:column;gap:.5rem;max-height:24rem;overflow:hidden}
.notif{display:flex;gap:.7rem;align-items:center;padding:.7rem .8rem;border-radius:1.25rem;background:var(--glass);backdrop-filter:blur(26px) saturate(170%);-webkit-backdrop-filter:blur(26px) saturate(170%);border:1px solid var(--gstroke);box-shadow:0 .4rem 1.2rem rgba(0,0,0,.18);animation:pop .3s ease}
@keyframes pop{from{opacity:0;transform:translateY(-.6rem) scale(.96)}to{opacity:1;transform:none}}
.notif img{width:2.3rem;height:2.3rem;border-radius:.62rem;flex-shrink:0}
.notif .t{flex:1;min-width:0}.notif b{display:block;font-size:.86rem;font-weight:700}
.notif span{display:block;font-size:.82rem;opacity:.92;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.notif em{font-style:normal;font-size:.7rem;opacity:.7;align-self:flex-start;margin-top:.1rem}
#lock .bottom{margin-top:auto;width:100%;display:flex;justify-content:space-between;padding:0 2.9rem 2.9rem}
.circ{cursor:pointer;transition:background .15s ease}
.circ:active{background:rgba(255,255,255,.32)}
.circ{width:3.3rem;height:3.3rem;border-radius:50%;background:var(--glass);backdrop-filter:blur(20px);-webkit-backdrop-filter:blur(20px);border:1px solid rgba(255,255,255,.14);display:flex;align-items:center;justify-content:center}
.circ svg{width:1.4rem;height:1.4rem;fill:#fff}
#lock .hint{position:absolute;bottom:1.35rem;left:0;right:0;text-align:center;font-size:.76rem;font-weight:600;opacity:.8;animation:breathe 2.4s ease-in-out infinite}
@keyframes breathe{0%,100%{opacity:.45}50%{opacity:.95}}
/* SUNSET PERF 24/09/2026 : telephone range : toutes les animations en pause (Chromium ne redessine plus en continu) */
body.spsleep *{animation-play-state:paused!important}

/* ---------- Accueil ---------- */
#home{position:absolute;left:0;top:0;right:0;bottom:0;z-index:20;padding:5.4rem 1.1rem 0;opacity:0;transform:scale(1.12);transition:opacity .3s ease,transform .3s ease;pointer-events:none}
#home.show{opacity:1;transform:none;pointer-events:auto}
.grid{display:grid;grid-template-columns:repeat(4,1fr);gap:1.35rem .5rem}
.app{display:flex;flex-direction:column;align-items:center;gap:.4rem;cursor:pointer;position:relative;min-width:0}
.app .ic{width:3.75rem;height:3.75rem;border-radius:1.07rem;background:#2c2c2e;overflow:hidden;box-shadow:0 .35rem .9rem rgba(0,0,0,.28);transition:transform .12s ease;position:relative}
.app:active .ic{transform:scale(.9)}
.app .ic img{width:100%;height:100%;display:block}
.app .ic.fb{display:flex;align-items:center;justify-content:center;font-size:1.6rem;font-weight:800;background:linear-gradient(160deg,#6b7280,#374151)}
.app .ic.fb:before{content:attr(data-l)}
.app span{font-size:.7rem;font-weight:500;text-shadow:0 .05rem .45rem rgba(0,0,0,.6);white-space:nowrap;overflow:hidden;text-overflow:ellipsis;max-width:100%}
.badge{position:absolute;top:-.4rem;right:-.4rem;min-width:1.35rem;height:1.35rem;padding:0 .38rem;border-radius:.7rem;background:#ff3b30;color:#fff;font-size:.72rem;font-weight:700;display:flex;align-items:center;justify-content:center;box-shadow:0 .1rem .4rem rgba(0,0,0,.35)}
#dots{position:absolute;left:0;right:0;bottom:7.9rem;display:flex;justify-content:center;gap:.42rem}
#dots i{width:.42rem;height:.42rem;border-radius:50%;background:rgba(255,255,255,.4)}#dots i.on{background:#fff}
#dock{position:absolute;left:.85rem;right:.85rem;bottom:1.05rem;height:6.1rem;border-radius:2.3rem;background:var(--glass);backdrop-filter:blur(30px) saturate(180%);-webkit-backdrop-filter:blur(30px) saturate(180%);border:1px solid var(--gstroke);display:flex;align-items:center;justify-content:space-around;padding:0 .7rem}
#dock .app span{display:none}

/* ---------- Apps ---------- */
#app{position:absolute;left:0;top:0;right:0;bottom:0;z-index:25;background:#000;opacity:0;transform:scale(.55);transition:opacity .22s ease,transform .3s cubic-bezier(.2,.9,.3,1.08);pointer-events:none;display:flex;flex-direction:column}
#app.show{opacity:1;transform:none;pointer-events:auto}
#ahead{height:6.1rem;flex-shrink:0;display:flex;align-items:flex-end;padding:0 1rem .65rem;gap:.55rem}
#ahead .back{display:flex;align-items:center;gap:.1rem;color:var(--blue);font-size:1rem;font-weight:500;cursor:pointer;margin-left:-.3rem;min-width:5.6rem;flex-shrink:0}
#ahead .back svg{width:1.2rem;height:1.2rem;fill:none;stroke:var(--blue);stroke-width:2.6;stroke-linecap:round;stroke-linejoin:round}
#ahead h1{font-size:1.2rem;font-weight:700;letter-spacing:-.02em;flex:1;min-width:0;text-align:center;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#ahead .act{color:var(--blue);font-size:1rem;font-weight:600;cursor:pointer;white-space:nowrap;min-width:5.6rem;display:flex;align-items:center;justify-content:flex-end;gap:.3rem;flex-shrink:0}
#ahead .act:empty{visibility:hidden}
#ahead .act svg{width:1.5rem;height:1.5rem;fill:var(--blue)}
#ahead .act:active{opacity:.55}
#ahead .act.red{color:var(--red)}
#abody{flex:1;min-height:0;overflow-y:auto;overflow-x:hidden;padding:0 1rem 2.6rem;position:relative}
#app.hastabs #abody{padding-bottom:6.2rem}
.fade{animation:fade .22s ease}
@keyframes fade{from{opacity:0;transform:translateY(.4rem)}to{opacity:1;transform:none}}
.sec{font-size:.72rem;font-weight:600;letter-spacing:.06em;text-transform:uppercase;color:var(--grey);margin:1.1rem .9rem .45rem}
.list{background:var(--card);border-radius:1rem;overflow:hidden}
.row{display:flex;align-items:center;gap:.75rem;padding:.72rem .9rem;min-height:3.1rem;border-bottom:1px solid var(--sep);cursor:pointer;position:relative}
.row:last-child{border-bottom:0}
.row:active{background:var(--card2)}
.row .t{flex:1;min-width:0}.row b{display:block;font-size:.98rem;font-weight:600;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.row span{display:block;font-size:.8rem;color:var(--grey);white-space:nowrap;overflow:hidden;text-overflow:ellipsis;margin-top:.08rem}
.chev{width:.85rem;height:.85rem;flex-shrink:0;fill:none;stroke:var(--grey2);stroke-width:2.4;stroke-linecap:round;stroke-linejoin:round}
.row .time{font-size:.78rem;color:var(--grey);white-space:nowrap}
.row .ico{width:2.1rem;height:2.1rem;border-radius:.55rem;display:flex;align-items:center;justify-content:center;flex-shrink:0}
.row .ico svg{width:1.15rem;height:1.15rem;fill:#fff}
.row .ico img{width:100%;height:100%;border-radius:.55rem}
.av{width:2.6rem;height:2.6rem;border-radius:50%;background:linear-gradient(160deg,#8e8e93,#48484a);display:flex;align-items:center;justify-content:center;font-weight:700;font-size:1rem;flex-shrink:0;text-transform:uppercase}
.av.big{width:5.6rem;height:5.6rem;font-size:2.1rem}
.dot{width:.62rem;height:.62rem;border-radius:50%;flex-shrink:0}
.empty{display:flex;flex-direction:column;align-items:center;justify-content:center;gap:.6rem;color:var(--grey);text-align:center;padding:3.4rem 1rem;font-size:.9rem;font-weight:500}
.empty svg{width:2.6rem;height:2.6rem;fill:var(--grey2)}
.empty img{width:5rem;height:5rem;border-radius:1.4rem;box-shadow:0 .5rem 1.2rem rgba(0,0,0,.35)}
.empty h2{color:#fff;font-size:1.25rem;font-weight:700;margin-top:.4rem}
.search{display:flex;align-items:center;gap:.5rem;background:var(--card);border-radius:.75rem;padding:.55rem .8rem;margin:.2rem 0 .8rem}
.search svg{width:1rem;height:1rem;fill:var(--grey)}
.search input{flex:1;min-width:0;background:none;border:0;outline:0;font-size:.95rem;color:#fff}
.search input::placeholder{color:var(--grey)}
#atabs{position:absolute;left:0;right:0;bottom:0;height:5.5rem;background:rgba(18,18,20,.88);backdrop-filter:blur(22px);-webkit-backdrop-filter:blur(22px);border-top:1px solid rgba(255,255,255,.08);display:none;justify-content:space-around;padding:.55rem .4rem 1.5rem;z-index:5}
#app.hastabs #atabs{display:flex}
.tab{display:flex;flex-direction:column;align-items:center;gap:.28rem;font-size:.64rem;font-weight:500;color:var(--grey);cursor:pointer;min-width:4rem}
.tab.on{color:var(--blue)}.tab svg{width:1.55rem;height:1.55rem;fill:currentColor}
.btn{display:flex;align-items:center;justify-content:center;gap:.5rem;padding:.85rem 1rem;border-radius:.9rem;background:var(--card);font-size:.98rem;font-weight:600;cursor:pointer;width:100%}
.btn.blue{background:var(--blue)}.btn.green{background:var(--green)}.btn.red{color:var(--red)}.btn.grey{color:var(--blue)}
.btn svg{width:1.1rem;height:1.1rem;fill:currentColor}
.btn:active{filter:brightness(1.2)}
.field{display:flex;align-items:center;gap:.7rem;padding:.6rem .9rem;border-bottom:1px solid var(--sep)}
.field:last-child{border-bottom:0}
.field label{font-size:.95rem;color:#fff;width:5.2rem;flex-shrink:0}
.field input{flex:1;min-width:0;background:none;border:0;outline:0;font-size:.98rem;color:#fff;text-align:left}
.field input::placeholder{color:var(--grey2)}
.actions{display:flex;gap:.7rem;margin:1rem 0}
.actions .btn{flex:1;flex-direction:column;gap:.35rem;padding:.7rem .4rem;font-size:.7rem;font-weight:600;color:var(--blue)}
.actions .btn svg{width:1.35rem;height:1.35rem}
.actions .btn.red{color:var(--red)}
.hero{display:flex;flex-direction:column;align-items:center;gap:.6rem;padding:.6rem 0 1rem}
.hero h2{font-size:1.5rem;font-weight:700;text-align:center}
.hero p{color:var(--grey);font-size:.9rem}
.note{font-size:.76rem;color:var(--grey);margin:.55rem .9rem 0;line-height:1.35}
.err{color:var(--red);font-size:.8rem;font-weight:600;margin:.5rem .9rem 0;min-height:1rem}

/* Telephone : clavier */
.numdisp{height:4.2rem;display:flex;align-items:center;justify-content:center;font-size:2.15rem;font-weight:400;letter-spacing:.02em;margin:.5rem 0 .3rem;white-space:nowrap;overflow:hidden}
.numdisp.ph{color:var(--grey2);font-size:1.1rem;font-weight:500}
.numname{text-align:center;color:var(--blue);font-size:.9rem;font-weight:600;height:1.2rem;margin-bottom:.6rem}
.pad{display:grid;grid-template-columns:repeat(3,4.7rem);gap:.85rem 1.35rem;justify-content:center}
.key{width:4.7rem;height:4.7rem;border-radius:50%;background:var(--card2);display:flex;flex-direction:column;align-items:center;justify-content:center;font-size:2rem;font-weight:400;line-height:1;cursor:pointer;transition:background .1s ease}
.key small{font-size:.5rem;letter-spacing:.16em;font-weight:700;opacity:.7;margin-top:.15rem;height:.6rem}
.key:active{background:#5a5a5e}
.key.call{background:var(--green)}.key.call svg{width:2rem;height:2rem;fill:#fff}
.key.del{background:none}.key.del svg{width:1.9rem;height:1.9rem;fill:var(--grey)}
.key.blank{background:none;cursor:default}

/* Messages */
.conv{display:flex;flex-direction:column;gap:.28rem;padding:.6rem 0 1rem}
.bub{max-width:76%;padding:.55rem .8rem;border-radius:1.15rem;font-size:.95rem;line-height:1.3;word-wrap:break-word;-webkit-user-select:text;user-select:text}
.bub.me{align-self:flex-end;background:var(--blue);border-bottom-right-radius:.3rem}
.bub.them{align-self:flex-start;background:var(--card2);border-bottom-left-radius:.3rem}
.bub time{display:block;font-size:.62rem;opacity:.6;margin-top:.2rem;text-align:right}
.dayline{align-self:center;font-size:.68rem;color:var(--grey);font-weight:600;margin:.6rem 0 .3rem}
.compose{position:absolute;left:0;right:0;bottom:0;padding:.6rem .8rem 1.5rem;background:rgba(0,0,0,.85);backdrop-filter:blur(20px);-webkit-backdrop-filter:blur(20px);display:flex;align-items:flex-end;gap:.5rem;z-index:5}
#app.hastabs .compose.intabs{bottom:5.5rem;padding-bottom:.6rem}
.compose input{flex:1;min-width:0;background:var(--card);border:1px solid rgba(255,255,255,.12);border-radius:1.2rem;padding:.6rem .9rem;font-size:.95rem;outline:0;color:#fff}
.compose input::placeholder{color:var(--grey2)}
.compose .send{width:2.35rem;height:2.35rem;border-radius:50%;background:var(--blue);display:flex;align-items:center;justify-content:center;flex-shrink:0;cursor:pointer}
.compose .send svg{width:1.1rem;height:1.1rem;fill:#fff}
.compose .send.off{background:var(--card2)}

/* Calculatrice */
#abody.calcfull{padding:0 1rem 1rem;overflow:hidden;display:flex;flex-direction:column}
#abody.calcfull>div{flex:1;min-height:0;display:flex;flex-direction:column}
.calc{display:flex;flex-direction:column;flex:1;min-height:0;justify-content:flex-end}
.cdisp{flex:1;display:flex;align-items:flex-end;justify-content:flex-end;font-size:4.4rem;font-weight:300;padding:0 .6rem .5rem;overflow:hidden;white-space:nowrap;letter-spacing:-.02em}
.cdisp.sm{font-size:2.9rem}
.cgrid{display:grid;grid-template-columns:repeat(4,1fr);gap:.62rem;padding:0 .1rem .4rem}
.ck{height:4.75rem;border-radius:50%;background:#333336;display:flex;align-items:center;justify-content:center;font-size:1.95rem;font-weight:500;cursor:pointer}
.ck:active{filter:brightness(1.35)}
.ck.g{background:#a5a5a5;color:#000}.ck.o{background:var(--orange)}.ck.o.on{background:#fff;color:var(--orange)}
.ck.z{grid-column:span 2;border-radius:3rem;justify-content:flex-start;padding-left:1.85rem}

/* Notes */
.noteed{width:100%;height:100%;min-height:26rem;background:none;border:0;outline:0;resize:none;font-size:1rem;line-height:1.45;color:#fff;padding:.2rem .2rem 2rem}
.noteed::placeholder{color:var(--grey2)}

/* Reglages */
.sw{width:3.1rem;height:1.9rem;border-radius:1rem;background:#39393d;position:relative;flex-shrink:0;transition:background .2s ease}
.sw:after{content:'';position:absolute;top:.15rem;left:.15rem;width:1.6rem;height:1.6rem;border-radius:50%;background:#fff;box-shadow:0 .1rem .4rem rgba(0,0,0,.4);transition:left .2s ease}
.sw.on{background:var(--green)}.sw.on:after{left:1.35rem}
.walls{display:grid;grid-template-columns:repeat(3,1fr);gap:.6rem;padding:.2rem 0 .6rem}
.wall{height:10.4rem;border-radius:.9rem;background:#222 center/cover;cursor:pointer;border:.18rem solid transparent;position:relative}
.wall .ck{position:absolute;right:.4rem;top:.4rem;width:1.3rem;height:1.3rem;border-radius:50%;background:var(--blue);display:none;align-items:center;justify-content:center}
.wall.on .ck{display:flex}
.wall .ck svg{width:.75rem;height:.75rem;fill:#fff}
.wall .tag{position:absolute;left:.4rem;top:.4rem;font-size:.55rem;font-weight:800;letter-spacing:.06em;text-transform:uppercase;background:rgba(0,0,0,.55);border-radius:.35rem;padding:.12rem .32rem}
.wall.on{border-color:var(--blue)}
.wall span{position:absolute;left:0;right:0;bottom:.35rem;text-align:center;font-size:.62rem;font-weight:700;text-shadow:0 0 .4rem #000}
.row .val{color:var(--grey);font-size:.9rem;white-space:nowrap}

/* ---------- Photos ---------- */
.pgrid{display:grid;grid-template-columns:repeat(3,1fr);gap:.2rem;margin:0 -.8rem}
.pgrid .ph{position:relative;padding-top:100%;background:#151517;cursor:pointer;overflow:hidden}
.pgrid .ph img{position:absolute;left:0;top:0;width:100%;height:100%;object-fit:cover}
.pgrid .ph.up{background:var(--card2);cursor:default}
.pgrid .ph.up span{position:absolute;left:0;top:50%;width:100%;transform:translateY(-50%);text-align:center;font-size:.64rem;font-weight:700;letter-spacing:.06em;text-transform:uppercase;color:var(--grey);animation:breathe 1.6s ease-in-out infinite}
.pview{position:absolute;left:0;top:0;right:0;bottom:0;display:flex;align-items:center;justify-content:center;background:#000}
.pview img{max-width:100%;max-height:100%;object-fit:contain}
.ptools{position:absolute;left:0;right:0;bottom:0;padding:.9rem 1rem 2.3rem;background:linear-gradient(0deg,rgba(0,0,0,.9),rgba(0,0,0,0));display:flex;justify-content:space-around}
.ptools .btn{background:none;width:auto;flex-direction:column;gap:.3rem;font-size:.66rem;color:var(--blue);padding:.4rem .6rem}
.ptools .btn svg{width:1.4rem;height:1.4rem}
.ptools .btn.red{color:var(--red)}
.bub img.pimg{display:block;max-width:100%;min-width:9rem;min-height:5rem;border-radius:.6rem;background:#111;margin:.1rem 0}

/* ---------- Application X ---------- */
.xhead{display:flex;align-items:center;gap:.7rem;padding:.1rem .2rem .7rem}
.xhead .av{width:2.2rem;height:2.2rem;font-size:.8rem;cursor:pointer}
.xhead .logo{flex:1;display:flex;justify-content:center}
.xhead .logo svg{width:1.5rem;height:1.5rem;fill:#fff}
.xtabs{display:flex;border-bottom:1px solid var(--sep);margin:0 -1rem .2rem}
.xtabs div{flex:1;text-align:center;padding:.75rem 0;font-size:.88rem;font-weight:700;color:var(--grey);cursor:pointer;position:relative}
.xtabs div.on{color:#fff}
.xtabs div.on:after{content:'';position:absolute;left:50%;transform:translateX(-50%);bottom:0;width:3.4rem;height:.2rem;border-radius:.2rem;background:var(--blue)}
.xpost{display:flex;gap:.7rem;padding:.8rem .2rem;border-bottom:1px solid var(--sep);cursor:pointer}
.xpost .av{width:2.6rem;height:2.6rem;font-size:.95rem;flex-shrink:0}
.xpost .body{flex:1;min-width:0}
.xpost .who{display:flex;align-items:baseline;gap:.3rem;font-size:.9rem;min-width:0}
.xpost .who b{font-weight:700;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;max-width:8.5rem}
.xpost .who span{color:var(--grey);font-size:.82rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.xpost .who .more{margin-left:auto;color:var(--grey);font-weight:700;padding:0 .2rem}
.xpost .who .more + .more{margin-left:.2rem}
.xpost .who .shield{color:var(--orange)}
.xpost .who .shield svg{width:1rem;height:1rem;fill:currentColor;vertical-align:-.15rem}
.xpost .txt{font-size:.93rem;line-height:1.35;margin-top:.15rem;word-wrap:break-word;-webkit-user-select:text;user-select:text}
.xpost .img{margin-top:.55rem;border-radius:.9rem;overflow:hidden;background:#111;border:1px solid var(--sep)}
.xpost .img img{display:block;width:100%;max-height:16rem;object-fit:cover}
.xacts{display:flex;justify-content:space-between;margin-top:.6rem;padding-right:2rem}
.xacts div{display:flex;align-items:center;gap:.35rem;color:var(--grey);font-size:.78rem;font-weight:600}
.xacts svg{width:1rem;height:1rem;fill:currentColor}
.xacts .on.like{color:#f91880}
.xacts .on.rt{color:#00ba7c}
.xfab{position:absolute;right:1.1rem;bottom:6.6rem;width:3.4rem;height:3.4rem;border-radius:50%;background:var(--blue);display:flex;align-items:center;justify-content:center;box-shadow:0 .5rem 1.2rem rgba(10,132,255,.45);z-index:6;cursor:pointer}
.xfab svg{width:1.4rem;height:1.4rem;fill:#fff}
.xcomp{display:flex;gap:.7rem;padding:.5rem .2rem}
.xcomp .av{width:2.6rem;height:2.6rem;font-size:.95rem;flex-shrink:0}
.xcomp textarea{flex:1;min-height:7rem;background:none;border:0;outline:0;resize:none;font-size:1.05rem;line-height:1.4;color:#fff;font-family:inherit}
.xcomp textarea::placeholder{color:var(--grey2)}
.xbottom{display:flex;align-items:center;gap:.8rem;padding:.7rem .2rem;border-top:1px solid var(--sep)}
.xbottom .pick{display:flex;align-items:center;gap:.4rem;color:var(--blue);font-size:.82rem;font-weight:700;cursor:pointer}
.xbottom .count{margin-left:auto;font-size:.8rem;font-weight:700;color:var(--grey)}
.xbottom .count.bad{color:var(--red)}
.xprev{position:relative;margin:.2rem .2rem .6rem;border-radius:.9rem;overflow:hidden;border:1px solid var(--sep)}
.xprev img{display:block;width:100%;max-height:12rem;object-fit:cover}
.xprev .rm{position:absolute;right:.5rem;top:.5rem;width:1.8rem;height:1.8rem;border-radius:50%;background:rgba(0,0,0,.65);display:flex;align-items:center;justify-content:center;color:#fff;font-weight:700}
.xsetup{display:flex;flex-direction:column;align-items:center;gap:.6rem;padding:1.4rem 0 .6rem}
.xsetup .av{width:6rem;height:6rem;font-size:2.2rem;cursor:pointer;position:relative}
.xsetup h2{font-size:1.3rem;font-weight:800}
.xsetup p{font-size:.85rem;color:var(--grey);text-align:center;padding:0 1rem}
.xtrend{padding:.75rem .2rem;border-bottom:1px solid var(--sep);cursor:pointer}
.xtrend b{display:block;font-size:.95rem;font-weight:700;color:var(--blue)}
.xtrend span{display:block;font-size:.76rem;color:var(--grey);margin-top:.1rem}
.xnotif{display:flex;gap:.7rem;padding:.8rem .2rem;border-bottom:1px solid var(--sep);cursor:pointer}
.xnotif .ic{width:1.6rem;flex-shrink:0;display:flex;justify-content:center;padding-top:.15rem}
.xnotif .ic svg{width:1.3rem;height:1.3rem;fill:currentColor}
.xnotif .av{width:2rem;height:2rem;font-size:.78rem;margin-bottom:.35rem}
.xnotif .t{flex:1;min-width:0;font-size:.88rem}
.xnotif .t b{font-weight:700}
.xnotif .t span{color:var(--grey);display:block;font-size:.82rem;margin-top:.15rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.xprofhead{padding:.2rem .2rem 1rem;border-bottom:1px solid var(--sep)}
.xprofhead .av{width:5rem;height:5rem;font-size:1.9rem}
.xprofhead h2{font-size:1.25rem;font-weight:800;margin-top:.5rem}
.xprofhead .at{color:var(--grey);font-size:.88rem}
.xprofhead .btn{width:auto;padding:.5rem 1.2rem;border-radius:1.2rem;font-size:.85rem;margin-top:.6rem;display:inline-flex;background:#fff;color:#000}
.xprofhead .btn.following{background:transparent;color:#fff;border:1px solid var(--stroke2)}

.cert{display:inline-block;font-style:normal;width:.85rem;height:.85rem;vertical-align:-.1rem;margin-left:.22rem;flex-shrink:0}
.cert svg{width:100%;height:100%;fill:#1d9bf0;display:block}
.cert.snap svg{fill:#f5c518}

/* ---------- Application Marley ---------- */
#abody.mkfull{padding:0;overflow:hidden;display:flex;flex-direction:column}
#abody.mkfull>div{flex:1;min-height:0;display:flex;flex-direction:column}
.mkroom{flex:1;min-height:0;position:relative;overflow:hidden;background:linear-gradient(180deg,#ffe6cc 0%,#ffd2ad 100%);-webkit-user-select:none;user-select:none}
.mkroom .floor{position:absolute;left:0;right:0;bottom:0;height:36%;background:repeating-linear-gradient(90deg,#d9964f 0 3.1rem,#c6813f 3.1rem 3.25rem);box-shadow:inset 0 .4rem .8rem rgba(0,0,0,.14)}
.mkroom .skirt{position:absolute;left:0;right:0;bottom:36%;height:.55rem;background:#fff4e8;box-shadow:0 .15rem .3rem rgba(0,0,0,.12)}
.mkroom .window{position:absolute;left:50%;top:1.1rem;width:9.4rem;height:7rem;margin-left:-3.6rem;border-radius:2.2rem 2.2rem .7rem .7rem;background:linear-gradient(180deg,#8fd3ff 0%,#d8f1ff 58%,#9fdc7a 58%,#78c35a 100%);border:.42rem solid #fff;box-shadow:0 .3rem .8rem rgba(0,0,0,.12)}
.mkroom .window:before{content:'';position:absolute;left:50%;top:0;bottom:0;width:.3rem;margin-left:-.15rem;background:#fff}
.mkroom .window:after{content:'';position:absolute;left:1.3rem;top:1.1rem;width:2.4rem;height:1rem;border-radius:1rem;background:#fff;opacity:.9;box-shadow:1.7rem .5rem 0 -.1rem #fff}
.mkroom .plant{position:absolute;left:.9rem;bottom:33%;width:2.4rem;height:3.9rem}
.mkroom .frame{position:absolute;right:1.2rem;top:9.6rem;width:3.4rem;height:2.8rem;border:.32rem solid #fff;border-radius:.4rem;background:linear-gradient(180deg,#ffd6e0,#ffb3c6);box-shadow:0 .2rem .5rem rgba(0,0,0,.12)}
.mkroom .frame svg{width:100%;height:100%;fill:#ff5c8a}
.mkroom .plant svg{width:100%;height:100%}
.mkroom .rug{position:absolute;left:50%;bottom:9%;width:17rem;height:5.2rem;margin-left:-8.5rem;border-radius:50%;background:radial-gradient(ellipse at center,#dcbdff 0%,#c49bff 55%,#a97bf2 100%);box-shadow:0 .2rem .4rem rgba(0,0,0,.14)}
.mkroom .rug:after{content:'';position:absolute;left:12%;top:16%;right:12%;bottom:16%;border-radius:50%;border:.22rem solid rgba(255,255,255,.38)}
.mkhud{position:absolute;left:.55rem;top:.55rem;display:flex;flex-direction:column;gap:.32rem;z-index:3}
.mkring{display:flex;align-items:center;gap:.35rem;background:rgba(255,255,255,.92);border-radius:2rem;padding:.2rem .6rem .2rem .22rem;color:#3c2a1f;box-shadow:0 .15rem .4rem rgba(0,0,0,.15)}
.mkring svg{width:1.6rem;height:1.6rem}
.mkring circle{fill:none;stroke-width:3.2}
.mkring .bg{stroke:rgba(0,0,0,.1)}
.mkring .fg{stroke-linecap:round}
.mkring b{font-size:.76rem;font-weight:800;min-width:1.4rem;text-align:right}
.mkring span{font-size:.62rem;font-weight:700;color:#7a6357}
.mkring.food .fg{stroke:#ff9f43}.mkring.happy .fg{stroke:#3fbf5f}.mkring.love .fg{stroke:#ff5c8a}.mkring.life .fg{stroke:#3b8dff}
.mkring.low{animation:mklow 1.2s ease-in-out infinite}
.mkring{position:relative}
.mkring .cap{font-size:.56rem;font-weight:700;color:#a99287;margin-left:.1rem;font-style:normal}
.mkring .cap.down{color:#e0483f}
.mkgain{position:absolute;left:100%;top:0;margin-left:.3rem;font-size:.8rem;font-weight:900;color:#ff5c8a;white-space:nowrap;animation:fxfloat 1.6s ease-out forwards;pointer-events:none}
@keyframes mklow{0%,100%{box-shadow:0 .15rem .4rem rgba(0,0,0,.15)}50%{box-shadow:0 0 0 .3rem rgba(255,69,58,.4)}}
.mkbadges{position:absolute;right:.55rem;top:.55rem;display:flex;flex-direction:column;gap:.32rem;align-items:flex-end;z-index:3}
.mkbadge{background:rgba(255,255,255,.92);color:#3c2a1f;border-radius:2rem;padding:.3rem .6rem;font-size:.72rem;font-weight:800;box-shadow:0 .15rem .4rem rgba(0,0,0,.15)}
.mkbadge.k{background:#3b8dff;color:#fff}
.mkbadge.love{background:#ff5c8a;color:#fff}
.mkbubble{position:absolute;left:50%;bottom:calc(9.5% + 16.4rem);width:80%;margin-left:-40%;opacity:0;background:#fff;color:#3c2a1f;border-radius:1.1rem;padding:.5rem .8rem;font-size:.8rem;font-weight:700;text-align:center;box-shadow:0 .3rem .8rem rgba(0,0,0,.18);transition:opacity .25s ease,bottom .25s ease;z-index:4;pointer-events:none}
.mkbubble:after{content:'';position:absolute;left:50%;bottom:-.45rem;margin-left:-.45rem;border:.45rem solid transparent;border-top-color:#fff;border-bottom:0}
.mkbubble.show{opacity:1;bottom:calc(9.5% + 16.8rem)}
.mkbubble.bad{background:#ffe1e1;color:#a11}
.mkbubble.bad:after{border-top-color:#ffe1e1}
.mkdogwrap{position:absolute;left:50%;bottom:9.5%;width:15.6rem;height:16.8rem;margin-left:-7.8rem;z-index:2;cursor:pointer;transition:bottom .32s cubic-bezier(.2,1,.3,1)}
.mkroom.trayopen .mkdogwrap{bottom:38%}
.mkroom .rug{transition:bottom .32s cubic-bezier(.2,1,.3,1)}
.mkroom.trayopen .rug{bottom:37%}
.mkroom.trayopen .mkbowl{bottom:39%}
.mkroom.trayopen .mkbubble{bottom:calc(38% + 16.4rem)}
.mkroom.trayopen .mkbubble.show{bottom:calc(38% + 16.8rem)}
.mkdogwrap .mkdog{width:100%;height:100%;display:block}
.mkfx{position:absolute;left:0;top:0;right:0;bottom:0;pointer-events:none;z-index:5;overflow:hidden}
.fxheart{position:absolute;width:1.15rem;height:1.15rem;animation:fxfloat 1.4s ease-out forwards}
.fxheart svg{width:100%;height:100%;fill:#ff5c8a}
.fxheart.mini{width:.75rem;height:.75rem;animation-duration:1s}
@keyframes fxfloat{0%{margin-top:0;opacity:0}15%{opacity:1}100%{margin-top:-4rem;opacity:0}}
.fxstar{position:absolute;width:.9rem;height:.9rem;animation:fxpop .9s ease-out forwards}
.fxstar svg{width:100%;height:100%;fill:#ffd23f}
@keyframes fxpop{0%{opacity:0;margin-top:.4rem}30%{opacity:1;margin-top:0}100%{opacity:0;margin-top:-1.6rem}}
.fxz{position:absolute;font-weight:900;color:#5b6b8a;font-size:1rem;animation:fxfloat 2.2s ease-out forwards}
.mkbowl{position:absolute;left:50%;bottom:10.5%;margin-left:-9.4rem;width:4.8rem;height:2.7rem;z-index:3;opacity:0;transition:opacity .3s,margin-left .35s ease}
.mkbowl.show{opacity:1;margin-left:-8.2rem}
.mkbowl svg{width:100%;height:100%}
.mkball{position:absolute;left:78%;bottom:12%;width:2rem;height:2rem;z-index:3;opacity:0}
.mkball.go{animation:mkballgo 1.7s cubic-bezier(.35,.9,.6,1) forwards}
.mkball svg{width:100%;height:100%}
@keyframes mkballgo{0%{opacity:1;left:78%;bottom:12%}30%{left:60%;bottom:36%}55%{left:44%;bottom:12%}72%{left:36%;bottom:20%}88%{left:30%;bottom:12%;opacity:1}100%{left:29%;bottom:12%;opacity:0}}
.mkbar{flex-shrink:0;display:flex;gap:.4rem;padding:.6rem .55rem 1.3rem;background:#111116;border-top:1px solid rgba(255,255,255,.08)}
.mkbtn{flex:1;background:var(--card);border-radius:1rem;padding:.55rem .15rem .45rem;text-align:center;cursor:pointer;border:1px solid rgba(255,255,255,.06)}
.mkbtn:active{background:var(--card2)}
.mkbtn .ic{width:2.2rem;height:2.2rem;border-radius:.7rem;margin:0 auto .28rem;display:flex;align-items:center;justify-content:center}
.mkbtn .ic svg{width:1.25rem;height:1.25rem;fill:#fff}
.mkbtn b{display:block;font-size:.66rem;font-weight:750}
.mkbtn span{display:block;font-size:.56rem;color:var(--grey);margin-top:.08rem;min-height:.7rem;white-space:nowrap}
.mkbtn.off{opacity:.45;cursor:default}
.mkbtn.feed .ic{background:#ff9f43}.mkbtn.pet .ic{background:#ff5c8a}.mkbtn.play .ic{background:#3fbf5f}.mkbtn.kennel .ic{background:#3b8dff}.mkbtn.more .ic{background:#8e8e93}
.mktray{position:absolute;left:0;right:0;bottom:-100%;z-index:8;background:#1c1c1e;border-radius:1.4rem 1.4rem 0 0;padding:.8rem .8rem 1.4rem;transition:bottom .32s cubic-bezier(.2,1,.3,1);box-shadow:0 -.5rem 1.5rem rgba(0,0,0,.5)}
.mktray.show{bottom:0}
.mktray .hd{display:flex;align-items:center;margin-bottom:.6rem}
.mktray .hd b{flex:1;font-size:1rem;font-weight:800}
.mktray .hd span{font-size:.78rem;color:var(--grey);margin-right:.6rem}
.mktray .x{width:1.8rem;height:1.8rem;border-radius:50%;background:var(--card2);display:flex;align-items:center;justify-content:center;font-size:1.1rem;cursor:pointer}
.mkcards{display:grid;grid-template-columns:repeat(3,1fr);gap:.45rem}
.mkcard{background:var(--card2);border-radius:.9rem;padding:.55rem .3rem .5rem;text-align:center;cursor:pointer;border:1px solid rgba(255,255,255,.06);min-width:0}
.mkcard:active{filter:brightness(1.15)}
.mkcard .ic{width:2.1rem;height:2.1rem;border-radius:.65rem;margin:0 auto .3rem;display:flex;align-items:center;justify-content:center}
.mkcard .ic svg{width:1.2rem;height:1.2rem;fill:#fff}
.mkcard b{display:block;font-size:.7rem;font-weight:750;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.mkcard .st{display:block;font-size:.54rem;line-height:1.25;color:var(--grey);margin:.1rem 0 .3rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.mkcard .pr{display:inline-block;font-size:.66rem;font-weight:800;color:var(--green);background:rgba(48,209,88,.14);border-radius:.45rem;padding:.14rem .38rem}
.mkcard.off{opacity:.4;cursor:default}
.mkcard.off .pr{color:var(--red);background:rgba(255,69,58,.14)}
.mkroom.adopting .mkdogwrap{bottom:auto;top:.4rem;width:9.6rem;height:10.3rem;margin-left:-4.8rem}
.mkadopt p .bn{font-weight:800;color:#3c2a1f}
.mkbreeds{display:flex;gap:.3rem;margin:.45rem 0 .35rem}
.mkbr{flex:1;min-width:0;background:#f3e6dc;border-radius:.75rem;padding:.2rem 0 .25rem;text-align:center;cursor:pointer;border:.13rem solid transparent;transition:background .15s,border-color .15s}
.mkbr.on{background:#fff;border-color:var(--blue)}
.mkbr .pic{height:3rem}
.mkbr .pic svg{width:100%;height:100%;display:block}
.mkbr span{display:block;font-size:.6rem;font-weight:800;color:#3c2a1f;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.mkadopt{position:absolute;left:.7rem;right:.7rem;bottom:.7rem;z-index:4;background:rgba(255,255,255,.95);border-radius:1.2rem;padding:.8rem;color:#3c2a1f;box-shadow:0 .4rem 1rem rgba(0,0,0,.2)}
.mkadopt b{display:block;font-size:1rem;font-weight:800}
.mkadopt p{font-size:.72rem;line-height:1.35;color:#7a6357;margin:.25rem 0 .55rem}
.mkadopt input{width:100%;box-sizing:border-box;background:#f3e6dc;border:0;outline:0;border-radius:.7rem;padding:.55rem .75rem;font-size:1rem;color:#3c2a1f;margin-bottom:.55rem}
.mkadopt .go{background:var(--blue);color:#fff;border-radius:.8rem;padding:.65rem;text-align:center;font-weight:800;cursor:pointer}
.mksheet{position:absolute;left:0;right:0;top:0;bottom:0;z-index:9;background:rgba(0,0,0,.55);display:none;align-items:flex-end}
.mksheet.show{display:flex}
.mksheet .in{width:100%;background:#1c1c1e;border-radius:1.4rem 1.4rem 0 0;padding:.8rem .8rem 1.4rem;max-height:70%;overflow-y:auto}
.mkgrave{display:flex;align-items:center;gap:.7rem;padding:.6rem .85rem;border-bottom:1px solid var(--sep)}
.mkgrave:last-child{border-bottom:0}
.mkgrave .st{width:2rem;height:2rem;flex-shrink:0;fill:var(--grey2)}
.mkgrave b{display:block;font-size:.92rem;font-weight:650}
.mkgrave span{display:block;font-size:.72rem;color:var(--grey);margin-top:.05rem}

/* ---------- Application Police ---------- */
.plhero{border-radius:1.2rem;padding:1rem;background:linear-gradient(135deg,#4d6fe8,#16267a);margin-bottom:.9rem}
.plhero .lv{display:inline-block;font-size:.64rem;font-weight:800;letter-spacing:.09em;text-transform:uppercase;background:rgba(255,255,255,.22);border-radius:.4rem;padding:.2rem .45rem;margin-bottom:.35rem}
.plhero h2{font-size:1.3rem;font-weight:800;letter-spacing:-.02em;line-height:1.2}
.plhero .pf{font-size:.78rem;color:rgba(255,255,255,.78);margin-top:.1rem}
.plbar{height:.4rem;border-radius:.25rem;background:rgba(0,0,0,.3);overflow:hidden;margin:.75rem 0 .3rem}
.plbar i{display:block;height:100%;border-radius:.25rem;background:#fff}
.plxp{display:flex;justify-content:space-between;font-size:.68rem;font-weight:700;color:rgba(255,255,255,.85)}
.plrank{display:flex;align-items:center;gap:.7rem;padding:.55rem .9rem;border-bottom:1px solid var(--sep)}
.plrank:last-child{border-bottom:0}
.plrank .n{width:1.6rem;font-weight:800;font-size:.8rem;color:var(--grey2)}
.plrank .t{flex:1;min-width:0}
.plrank b{display:block;font-size:.92rem;font-weight:600;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.plrank span{display:block;font-size:.72rem;color:var(--grey);margin-top:.05rem}
.plrank.done b{color:var(--grey)}
.plrank.now{background:rgba(77,111,232,.16)}
.plrank.now b{color:#8fa9ff;font-weight:750}
.plrank .ck{width:1.1rem;height:1.1rem;fill:var(--green);flex-shrink:0}
.plfile{display:flex;flex-direction:column;gap:.5rem}
.pltag{display:inline-block;font-size:.62rem;font-weight:800;letter-spacing:.05em;text-transform:uppercase;border-radius:.38rem;padding:.16rem .4rem;margin-right:.3rem}
.pltag.red{background:var(--red);color:#fff}
.pltag.orange{background:var(--orange);color:#3d2500}
.pltag.grey{background:var(--card2);color:var(--grey)}
.pltag.blue{background:var(--blue);color:#fff}
.plident{background:var(--card);border-radius:1rem;padding:.9rem;margin-bottom:.8rem}
.plident h2{font-size:1.2rem;font-weight:750}
.plident .sub{font-size:.8rem;color:var(--grey);margin:.15rem 0 .5rem}
.plent{padding:.6rem .9rem;border-bottom:1px solid var(--sep)}
.plent:last-child{border-bottom:0}
.plent b{display:block;font-size:.9rem;font-weight:600;line-height:1.35;word-break:break-word}
.plent span{display:block;font-size:.72rem;color:var(--grey);margin-top:.15rem}

/* ---------- Application Gouvernement ---------- */
.gvban{display:flex;align-items:center;gap:.75rem;padding:.85rem .95rem;border-radius:1rem;margin-bottom:.85rem}
.gvban svg{width:1.5rem;height:1.5rem;fill:#fff;flex-shrink:0}
.gvban b{display:block;font-size:1rem;font-weight:750}
.gvban span{display:block;font-size:.76rem;color:rgba(255,255,255,.85);margin-top:.05rem}
.gvban.on{background:linear-gradient(135deg,#ff5f52,#a91409);animation:secpulse 1.3s ease-in-out infinite}
.gvban.off{background:linear-gradient(135deg,#3f8cf5,#1c48c4)}
.gvmayor{display:flex;align-items:center;gap:.8rem;padding:.85rem;border-radius:1rem;background:linear-gradient(135deg,#4c566f,#242a38);margin-bottom:.85rem}
.gvmayor .av{width:3rem;height:3rem;font-size:1.1rem;background:linear-gradient(160deg,#ffd15c,#e8890c);color:#3d2500}
.gvmayor .t{flex:1;min-width:0}
.gvmayor b{display:block;font-size:1.05rem;font-weight:750;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.gvmayor span{display:block;font-size:.76rem;color:rgba(255,255,255,.72);margin-top:.08rem}
.gvnews{border-left:.2rem solid var(--yellow);background:var(--card);border-radius:.3rem 1rem 1rem .3rem;padding:.7rem .85rem;margin-bottom:.85rem}
.gvnews span{display:block;font-size:.62rem;font-weight:800;letter-spacing:.12em;text-transform:uppercase;color:var(--yellow)}
.gvnews p{font-size:.92rem;line-height:1.4;margin-top:.22rem;word-break:break-word}
.gvlaw{display:flex;gap:.7rem;padding:.65rem .9rem;border-bottom:1px solid var(--sep);align-items:flex-start}
.gvlaw:last-child{border-bottom:0}
.gvlaw i{font-style:normal;font-weight:800;font-size:.78rem;color:var(--grey2);min-width:1.3rem;padding-top:.1rem}
.gvlaw p{flex:1;font-size:.92rem;line-height:1.4;word-break:break-word}
.gvtax{display:flex;align-items:center;gap:.7rem;padding:.6rem .9rem;border-bottom:1px solid var(--sep)}
.gvtax:last-child{border-bottom:0}
.gvtax b{flex:1;font-size:.92rem;font-weight:600;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.gvtax .p{font-size:1rem;font-weight:800;color:var(--orange)}
.gvtax.mine{background:rgba(10,132,255,.1)}
.gvtax.mine b{color:var(--blue)}
.gvvote{display:flex;align-items:center;gap:.7rem;padding:.6rem .9rem;border-bottom:1px solid var(--sep)}
.gvvote:last-child{border-bottom:0}
.gvvote .n{width:1.5rem;font-weight:800;color:var(--grey2);font-size:.85rem}
.gvvote b{flex:1;font-size:.94rem;font-weight:650}
.gvvote .v{font-size:.8rem;font-weight:800;color:var(--green)}

/* ---------- Application Store ---------- */
.stcoins{display:flex;align-items:center;gap:.8rem;padding:.85rem 1rem;border-radius:1rem;background:linear-gradient(135deg,#ffd15c,#f0932b);margin-bottom:.9rem;color:#3d2500}
.stcoins .ic{width:2.5rem;height:2.5rem;border-radius:50%;background:rgba(255,255,255,.35);display:flex;align-items:center;justify-content:center;flex-shrink:0}
.stcoins .ic svg{width:1.3rem;height:1.3rem;fill:#3d2500}
.stcoins span{display:block;font-size:.66rem;font-weight:800;letter-spacing:.12em;text-transform:uppercase;opacity:.75}
.stcoins b{display:block;font-size:1.4rem;font-weight:800;letter-spacing:-.02em}
.stitem{background:var(--card);border-radius:1rem;padding:.75rem .85rem;margin-bottom:.55rem;display:flex;align-items:center;gap:.75rem}
.stitem .th{width:3rem;height:3rem;border-radius:.6rem;background:var(--card2);flex-shrink:0;background-size:cover;background-position:center;display:flex;align-items:center;justify-content:center}
.stitem .th svg{width:1.3rem;height:1.3rem;fill:var(--grey)}
.stitem .t{flex:1;min-width:0}
.stitem .t b{display:block;font-size:.95rem;font-weight:650;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.stitem .t span{display:block;font-size:.74rem;color:var(--grey);margin-top:.1rem}
.stitem .th img{width:100%;height:100%;border-radius:.6rem;display:block}
.stbuy{flex-shrink:0;padding:.42rem .7rem;border-radius:.7rem;background:var(--blue);font-size:.8rem;font-weight:700;cursor:pointer;white-space:nowrap}
.stbuy:active{filter:brightness(1.2)}
.stbuy.off{background:var(--card2);color:var(--grey);cursor:default}
.stbuy.ok{background:rgba(48,209,88,.18);color:var(--green);cursor:default}
.stbuy.use{background:var(--card2);color:var(--blue)}
.stbuy.on{background:var(--green);color:#06340f}
.stbuy.play{background:var(--card2);color:#fff;padding:.42rem .55rem}
.stnum{background:var(--card);border-radius:1rem;padding:.85rem;margin-bottom:.55rem}
.stnum b{display:block;font-size:.95rem;font-weight:650}
.stnum p{font-size:.76rem;color:var(--grey);margin:.2rem 0 .6rem;line-height:1.35}
.stnum .row2{display:flex;gap:.5rem;align-items:center}
.stnum input{flex:1;min-width:0;background:var(--card2);border:0;outline:0;border-radius:.7rem;padding:.55rem .75rem;font-size:1rem;letter-spacing:.06em;color:#fff}
.stadm{background:var(--card);border-radius:1rem;padding:.6rem .85rem;margin-bottom:.55rem}
.stadm .hd{display:flex;align-items:center;gap:.5rem}
.stadm .hd b{flex:1;font-size:.92rem;font-weight:650;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.stadm .hd .k{font-size:.6rem;font-weight:800;letter-spacing:.06em;text-transform:uppercase;color:var(--grey);border:1px solid var(--sep);border-radius:.35rem;padding:.12rem .32rem}
.stadm .hd .x{color:var(--red);font-size:1.2rem;cursor:pointer;padding:0 .2rem}
.stadm .hd .e{color:var(--blue);font-size:.78rem;font-weight:700;cursor:pointer}
.stadm .fl{font-size:.7rem;color:var(--grey2);margin-top:.2rem;word-break:break-all}
.sttypes{display:flex;gap:.4rem;margin:.2rem 0 .7rem}
.sttype{flex:1;text-align:center;padding:.45rem;border-radius:.7rem;background:var(--card);font-size:.8rem;font-weight:650;color:var(--grey);cursor:pointer}
.sttype.on{background:var(--blue);color:#fff}

/* ---------- Application Jeux ---------- */
.gmgrid{display:grid;grid-template-columns:repeat(2,1fr);gap:.6rem}
.gmcard{background:var(--card);border-radius:1rem;padding:.9rem .8rem;cursor:pointer;display:flex;flex-direction:column;gap:.5rem}
.gmcard:active{background:var(--card2)}
.gmcard .ic{width:2.8rem;height:2.8rem;border-radius:.8rem;display:flex;align-items:center;justify-content:center}
.gmcard .ic svg{width:1.5rem;height:1.5rem;fill:#fff}
.gmcard b{font-size:.95rem;font-weight:700}
.gmcard span{font-size:.7rem;color:var(--grey);line-height:1.3}
.gmcard .best{font-size:.64rem;font-weight:800;letter-spacing:.05em;text-transform:uppercase;color:var(--yellow)}
.gmbar{display:flex;gap:.5rem;margin-bottom:.8rem}
.gmstat{flex:1;background:var(--card);border-radius:.8rem;padding:.5rem .7rem;text-align:center}
.gmstat span{display:block;font-size:.6rem;font-weight:800;letter-spacing:.1em;text-transform:uppercase;color:var(--grey)}
.gmstat b{display:block;font-size:1.15rem;font-weight:800;letter-spacing:-.02em}
.gmmsg{text-align:center;font-size:.95rem;font-weight:700;margin:.7rem 0;min-height:1.2rem}
.gmmsg.win{color:var(--green)}.gmmsg.lose{color:var(--red)}

/* 2048 */
.g2{display:grid;grid-template-columns:repeat(4,1fr);gap:.4rem;background:var(--card);border-radius:.9rem;padding:.4rem;-webkit-user-select:none;user-select:none}
.g2 i{height:3.7rem;border-radius:.6rem;background:rgba(255,255,255,.05);display:flex;align-items:center;justify-content:center;font-style:normal;font-weight:800;font-size:1.25rem;color:#1c1c1e}
.g2 i.v2{background:#efe4da;}.g2 i.v4{background:#ece0c8}
.g2 i.v8{background:#f2b179;color:#fff}.g2 i.v16{background:#f59563;color:#fff}
.g2 i.v32{background:#f67c5f;color:#fff}.g2 i.v64{background:#f65e3b;color:#fff}
.g2 i.v128{background:#edcf72;color:#fff;font-size:1.05rem}.g2 i.v256{background:#edcc61;color:#fff;font-size:1.05rem}
.g2 i.v512{background:#edc850;color:#fff;font-size:1.05rem}.g2 i.v1024{background:#edc53f;color:#fff;font-size:.85rem}
.g2 i.v2048{background:#edc22e;color:#fff;font-size:.85rem}.g2 i.big{background:#3c3a32;color:#fff;font-size:.85rem}
.gpad{display:grid;grid-template-columns:repeat(3,3.2rem);grid-template-rows:repeat(2,3.2rem);gap:.4rem;justify-content:center;margin-top:.9rem}
.gpad div{background:var(--card2);border-radius:.7rem;display:flex;align-items:center;justify-content:center;cursor:pointer}
.gpad div:active{background:#5a5a5e}
.gpad svg{width:1.3rem;height:1.3rem;fill:#fff}

/* Démineur */
.gm8{display:grid;grid-template-columns:repeat(8,1fr);gap:.22rem;-webkit-user-select:none;user-select:none}
.gm8 i{aspect-ratio:auto;height:2.5rem;border-radius:.35rem;background:#3a3a3c;display:flex;align-items:center;justify-content:center;font-style:normal;font-weight:800;font-size:.95rem;cursor:pointer;box-shadow:inset 0 1px 0 rgba(255,255,255,.07)}
.gm8 i.op{background:rgba(255,255,255,.03);cursor:default;box-shadow:none}
.gm8 i.fl{background:#3a2a2a;color:var(--red)}
.gm8 i.bo{background:var(--red);color:#fff}
.gm8 i.n1{color:#5aa9ff}.gm8 i.n2{color:#4fd06a}.gm8 i.n3{color:#ff6b6b}.gm8 i.n4{color:#b388ff}
.gm8 i.n5{color:#ffa94d}.gm8 i.n6{color:#4dd0e1}.gm8 i.n7{color:#e0e0e0}.gm8 i.n8{color:#9e9e9e}

/* Snake */
.gsn{display:grid;grid-template-columns:repeat(13,1fr);gap:1px;background:var(--card);border-radius:.7rem;padding:.35rem}
.gsn i{height:1.42rem;border-radius:.15rem;background:rgba(255,255,255,.04)}
.gsn i.s{background:var(--green)}
.gsn i.h{background:#8affa8}
.gsn i.f{background:var(--red);border-radius:50%}

/* Morpion */
.gtt{display:grid;grid-template-columns:repeat(3,1fr);gap:.45rem;-webkit-user-select:none;user-select:none}
.gtt i{height:5.4rem;border-radius:.8rem;background:var(--card);display:flex;align-items:center;justify-content:center;font-style:normal;font-weight:800;font-size:2.6rem;cursor:pointer}
.gtt i.x{color:var(--blue)}.gtt i.o{color:var(--orange)}
.gtt i.win{background:rgba(48,209,88,.22)}

/* Memory */
.gmem{display:grid;grid-template-columns:repeat(4,1fr);gap:.45rem;-webkit-user-select:none;user-select:none}
.gmem i{height:4.2rem;border-radius:.7rem;background:var(--card2);display:flex;align-items:center;justify-content:center;cursor:pointer}
.gmem i svg{width:1.7rem;height:1.7rem;fill:rgba(255,255,255,.12)}
.gmem i.up{background:var(--card)}
.gmem i.up svg{fill:currentColor}
.gmem i.done{background:rgba(48,209,88,.18)}
.gmem i.done svg{fill:var(--green)}
.gmem i.back{font-style:normal;font-weight:800;font-size:1.5rem;color:rgba(255,255,255,.18)}

/* ---------- Application Sécurité ---------- */
.secalarm{display:flex;align-items:center;gap:.7rem;padding:.8rem .9rem;border-radius:1rem;background:linear-gradient(135deg,#ff5f52,#c81e10);margin-bottom:.8rem;animation:secpulse 1.3s ease-in-out infinite}
@keyframes secpulse{0%,100%{box-shadow:0 0 0 0 rgba(255,69,58,.45)}50%{box-shadow:0 0 0 .55rem rgba(255,69,58,0)}}
.secalarm svg{width:1.5rem;height:1.5rem;fill:#fff;flex-shrink:0}
.secalarm b{display:block;font-size:.98rem;font-weight:700}
.secalarm span{display:block;font-size:.76rem;color:rgba(255,255,255,.85);margin-top:.05rem}
.seccalm{display:flex;align-items:center;gap:.7rem;padding:.8rem .9rem;border-radius:1rem;background:linear-gradient(135deg,#3f8cf5,#1c48c4);margin-bottom:.8rem}
.seccalm svg{width:1.5rem;height:1.5rem;fill:#fff;flex-shrink:0}
.seccalm b{display:block;font-size:.98rem;font-weight:700}
.seccalm span{display:block;font-size:.76rem;color:rgba(255,255,255,.82);margin-top:.05rem}
.sectag{font-size:.62rem;font-weight:800;letter-spacing:.06em;text-transform:uppercase;border-radius:.4rem;padding:.2rem .42rem;flex-shrink:0;color:#fff;background:var(--green)}
.sectag.warn{background:var(--red)}
.sectag.open{background:var(--orange)}
.sectag.safe{background:var(--blue)}
.seclog .row b{font-weight:600;font-size:.92rem}

/* ---------- Application Famille ---------- */
.famhero{border-radius:1.2rem;padding:1rem;background:linear-gradient(135deg,#a855f7,#6d28d9);margin-bottom:.9rem}
.famhero h2{font-size:1.4rem;font-weight:800;letter-spacing:-.02em}
.famhero .lv{display:inline-block;font-size:.66rem;font-weight:800;letter-spacing:.08em;text-transform:uppercase;background:rgba(255,255,255,.22);border-radius:.4rem;padding:.2rem .45rem;margin-bottom:.35rem}
.fambar{height:.4rem;border-radius:.25rem;background:rgba(0,0,0,.28);overflow:hidden;margin:.7rem 0 .3rem}
.fambar i{display:block;height:100%;border-radius:.25rem;background:#fff}
.famxp{display:flex;justify-content:space-between;font-size:.68rem;font-weight:700;color:rgba(255,255,255,.82)}
.famstats{display:grid;grid-template-columns:repeat(2,1fr);gap:.55rem;margin-bottom:.9rem}
.famstat{background:var(--card);border-radius:.9rem;padding:.7rem .8rem}
.famstat span{display:block;font-size:.64rem;font-weight:800;letter-spacing:.1em;text-transform:uppercase;color:var(--grey)}
.famstat b{display:block;font-size:1.15rem;font-weight:800;letter-spacing:-.02em;margin-top:.15rem}
.famrole{font-size:.62rem;font-weight:800;letter-spacing:.05em;text-transform:uppercase;color:#c4a2fb;border:1px solid rgba(168,85,247,.55);border-radius:.4rem;padding:.16rem .38rem;flex-shrink:0}
.famrole.boss{color:#fff;background:#8b5cf6;border-color:#8b5cf6}

.fambub{max-width:80%;padding:.5rem .75rem;border-radius:1.1rem;font-size:.92rem;line-height:1.3;word-wrap:break-word}
.fambub.me{align-self:flex-end;background:#7c3aed;border-bottom-right-radius:.3rem}
.fambub.them{align-self:flex-start;background:var(--card2);border-bottom-left-radius:.3rem}
.fambub b{display:block;font-size:.7rem;font-weight:700;color:#c4a2fb;margin-bottom:.1rem}
.fambub time{display:block;font-size:.6rem;opacity:.6;margin-top:.18rem;text-align:right}

/* ---------- Infobulles ---------- */
#tip{position:absolute;z-index:120;max-width:15rem;background:rgba(20,20,24,.96);color:#fff;border:1px solid rgba(255,255,255,.14);border-radius:.7rem;padding:.5rem .65rem;font-size:.72rem;line-height:1.4;font-weight:500;box-shadow:0 .4rem 1rem rgba(0,0,0,.45);pointer-events:none;opacity:0;transition:opacity .15s ease}
#tip.show{opacity:1}
#tip:after{content:'';position:absolute;left:var(--ax,50%);bottom:-.4rem;margin-left:-.4rem;border:.4rem solid transparent;border-top-color:rgba(20,20,24,.96);border-bottom:0}
#tip.below:after{bottom:auto;top:-.4rem;border-top:0;border-bottom:.4rem solid rgba(20,20,24,.96)}

/* ---------- Darknet ---------- */
#dkhack{position:absolute;left:0;top:0;right:0;bottom:0;z-index:95;background:#000;color:#fff;font-family:'Courier New',Consolas,monospace;display:none;flex-direction:column;overflow:hidden;padding:3.6rem 1rem 1rem}
#dkhack.show{display:flex}
#dkhack .term{flex:1;min-height:0;overflow:hidden;font-size:.72rem;line-height:1.45;white-space:pre-wrap;word-break:break-all}
#dkhack .term div{opacity:0;animation:dkline .12s steps(1) forwards}
@keyframes dkline{to{opacity:1}}
#dkhack .term .ok{color:#7dff9a}
#dkhack .term .warn{color:#ffd23f}
#dkhack .term .bad{color:#ff5c5c}
#dkhack .cur{display:inline-block;width:.55rem;height:.9rem;background:#fff;vertical-align:-.1rem;animation:dkblink .7s steps(1) infinite}
@keyframes dkblink{50%{opacity:0}}
#dkhack .skull{display:none;flex-direction:column;align-items:center;justify-content:center;flex:1}
#dkhack.reveal .term{display:none}
#dkhack.reveal .skull{display:flex}
#dkhack .skull svg{width:11rem;height:11rem}
#dkhack .ha{font-size:.95rem;font-weight:700;letter-spacing:.3em;margin-top:.4rem;color:#ccc;animation:dkflick .35s steps(1) infinite}
@keyframes dkflick{0%{opacity:1}50%{opacity:.35}}
#dkhack .title{font-size:2.6rem;font-weight:900;letter-spacing:.32em;margin-top:.8rem;padding-left:.32em;animation:dkglitch 1.1s steps(1) infinite}
@keyframes dkglitch{0%,100%{text-shadow:0 0 0 #fff}20%{text-shadow:.12rem 0 #f33,-.12rem 0 #3ff}40%{text-shadow:-.1rem 0 #f33,.1rem 0 #3ff}60%{text-shadow:0 0 .6rem #fff}80%{text-shadow:.06rem .06rem #f33}}
#dkhack .sub{font-size:.66rem;letter-spacing:.2em;color:#888;margin-top:.5rem}

#abody.dark{background:#050505;padding-bottom:5.2rem}
#abody.dark .search{background:#111;border:1px solid #222}
#abody.dark .adchip{background:#141414;color:#8a8a8a;border:1px solid #232323}
#abody.dark .adchip.on{background:#fff;color:#000}
#abody.dark .adcard{background:#0e0e0e;border:1px solid #1e1e1e}
#abody.dark .adcard .t .pr{color:#7dff9a}
#abody.dark .adcard .th{background:#161616}
#abody.dark .adcard .mine{color:#7dff9a;border-color:#7dff9a}
#abody.dark .adprice{color:#7dff9a}
#abody.dark .list{background:#0e0e0e;border:1px solid #1e1e1e}
#abody.dark .sec{color:#6f6f6f}
#abody.dark .btn.blue{background:#fff;color:#000}
#abody.dark .btn.grey{background:#141414;color:#fff}
#abody.dark .btn.red{background:#1a0a0a;color:#ff5c5c}
#abody.dark .field input,#abody.dark .adform textarea{background:#101010}
#abody.dark .note{color:#6f6f6f}
.dkhead{display:flex;align-items:center;gap:.6rem;padding:.7rem .85rem;border-radius:.9rem;background:#0e0e0e;border:1px solid #1e1e1e;margin-bottom:.8rem;font-family:'Courier New',Consolas,monospace}
.dkhead svg{width:1.5rem;height:1.5rem;fill:#fff;flex-shrink:0}
.dkhead b{display:block;font-size:.82rem;letter-spacing:.14em}
.dkhead span{display:block;font-size:.66rem;color:#7dff9a;margin-top:.1rem}
.dkhead .ed{margin-left:auto;font-size:.66rem;color:#8a8a8a;cursor:pointer;letter-spacing:.06em}
.dkmod{font-size:.66rem;color:#ff5c5c;font-family:'Courier New',Consolas,monospace;margin-top:.2rem;word-break:break-all}
.dkexit{position:absolute;left:0;right:0;bottom:0;height:4.6rem;display:flex;align-items:center;justify-content:center;gap:.5rem;background:#000;border-top:1px solid #1e1e1e;color:#8a8a8a;font-family:'Courier New',Consolas,monospace;font-size:.72rem;letter-spacing:.22em;cursor:pointer;z-index:6}
.dkexit:active{color:#fff}
.dkexit svg{width:.9rem;height:.9rem;fill:currentColor}
.dksetup{padding:1.4rem .2rem 0;text-align:center;font-family:'Courier New',Consolas,monospace}
.dksetup svg{width:5.4rem;height:5.4rem;margin-bottom:.6rem}
.dksetup h2{font-size:1.3rem;letter-spacing:.3em;font-weight:900;padding-left:.3em}
.dksetup p{font-size:.72rem;color:#8a8a8a;line-height:1.5;margin:.5rem 0 1rem}
.dksetup input{width:100%;box-sizing:border-box;background:#101010;border:1px solid #2a2a2a;color:#7dff9a;font-family:inherit;font-size:1.05rem;letter-spacing:.1em;padding:.7rem .9rem;border-radius:.6rem;outline:0;text-align:center;margin-bottom:.7rem}

/* ---------- Application Annonces ---------- */
.adcats{display:flex;gap:.4rem;overflow-x:auto;padding:.1rem .1rem .7rem;-ms-overflow-style:none;scrollbar-width:none}
.adcats::-webkit-scrollbar{display:none}
.adchip{flex-shrink:0;padding:.38rem .7rem;border-radius:1rem;background:var(--card);font-size:.78rem;font-weight:600;color:var(--grey);cursor:pointer;white-space:nowrap}
.adchip.on{background:#e8590c;color:#fff}
.adlist{display:flex;flex-direction:column;gap:.55rem}
.adcard{display:flex;gap:.7rem;background:var(--card);border-radius:.9rem;padding:.6rem;cursor:pointer;align-items:center}
.adcard:active{background:var(--card2)}
.adcard .th{width:4.1rem;height:4.1rem;border-radius:.6rem;background:var(--card2);flex-shrink:0;overflow:hidden;display:flex;align-items:center;justify-content:center}
.adcard .th img{width:100%;height:100%;object-fit:cover}
.adcard .th svg{width:1.5rem;height:1.5rem;fill:var(--grey2)}
.adcard .t{flex:1;min-width:0}
.adcard .t b{display:block;font-size:.92rem;font-weight:650;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.adcard .t .pr{display:block;font-style:normal;font-size:1.02rem;font-weight:800;color:#ff9f43;margin:.12rem 0}
.adcard .t span{display:block;font-size:.72rem;color:var(--grey);white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.adcard .mine{font-size:.6rem;font-weight:800;letter-spacing:.06em;text-transform:uppercase;color:#ff9f43;border:1px solid #ff9f43;border-radius:.35rem;padding:.08rem .3rem;display:inline-block;margin-top:.2rem}
.adbig{width:100%;border-radius:1rem;display:block;margin-bottom:.8rem;background:var(--card2)}
.adprice{font-size:1.9rem;font-weight:800;letter-spacing:-.02em;color:#ff9f43}
.adtitle{font-size:1.2rem;font-weight:700;margin:.15rem 0 .35rem;line-height:1.25}
.addesc{font-size:.92rem;line-height:1.45;color:#e6e6ea;white-space:pre-wrap;word-break:break-word;margin:.7rem 0}
.admeta{font-size:.76rem;color:var(--grey);margin-bottom:.6rem}
.adform textarea{width:100%;background:var(--card);border:0;outline:0;border-radius:.9rem;padding:.75rem .9rem;font:inherit;font-size:.95rem;color:#fff;resize:none;height:7.5rem;line-height:1.4}
.adform textarea::placeholder{color:var(--grey2)}
.adprev{position:relative;margin:.7rem 0}
.adprev img{width:100%;border-radius:.9rem;display:block}
.adprev .rm{position:absolute;right:.5rem;top:.5rem;width:1.7rem;height:1.7rem;border-radius:50%;background:rgba(0,0,0,.65);display:flex;align-items:center;justify-content:center;font-size:1.1rem;cursor:pointer}

.wtag{font-size:.64rem;font-weight:800;letter-spacing:.06em;text-transform:uppercase;color:#fff;background:var(--red);border-radius:.45rem;padding:.22rem .45rem;flex-shrink:0}
.wtag.jail{background:var(--grey2)}

/* ---------- Application Printers ---------- */
.prtot{display:flex;align-items:center;gap:.8rem;padding:.9rem 1rem;border-radius:1rem;background:linear-gradient(135deg,#1d9c4a,#12703a);margin-bottom:.9rem}
.prtot .ic{width:2.6rem;height:2.6rem;border-radius:.8rem;background:rgba(255,255,255,.18);display:flex;align-items:center;justify-content:center;flex-shrink:0}
.prtot .ic svg{width:1.4rem;height:1.4rem;fill:#fff}
.prtot .t{flex:1;min-width:0}
.prtot span{display:block;font-size:.68rem;font-weight:800;letter-spacing:.12em;text-transform:uppercase;color:rgba(255,255,255,.75)}
.prtot b{display:block;font-size:1.45rem;font-weight:800;letter-spacing:-.02em;margin-top:.1rem}
.prgrid{display:grid;grid-template-columns:repeat(2,1fr);gap:.6rem}
.prt{background:var(--card);border:1px solid var(--sep);border-radius:1rem;padding:.85rem;display:flex;flex-direction:column;gap:.45rem;position:relative;overflow:hidden}
.prt:before{content:'';position:absolute;left:0;top:0;bottom:0;width:.24rem;background:var(--green)}
.prt.full:before{background:var(--yellow)}
.prt.broken:before,.prt.exploding:before{background:var(--red)}
.prt.empty:before{background:var(--grey)}
.prt .top{display:flex;align-items:center;gap:.4rem}
.prt .top b{font-size:.82rem;font-weight:700;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;flex:1;min-width:0}
.prt .dot{width:.5rem;height:.5rem;border-radius:50%;background:var(--green);flex-shrink:0}
.prt.full .dot{background:var(--yellow)}
.prt.broken .dot,.prt.exploding .dot{background:var(--red)}
.prt.empty .dot{background:var(--grey)}
.prt .money{font-size:1.22rem;font-weight:800;letter-spacing:-.02em;color:var(--green)}
.prt.full .money{color:var(--yellow)}
.prt .sub{font-size:.7rem;color:var(--grey);font-weight:600}
.prbar{height:.32rem;border-radius:.2rem;background:rgba(255,255,255,.1);overflow:hidden}
.prbar i{display:block;height:100%;border-radius:.2rem;background:var(--green)}
.prbar.wear i{background:var(--blue)}
.prbar.wear.low i{background:var(--red)}
.prfoot{display:flex;justify-content:space-between;font-size:.64rem;font-weight:700;letter-spacing:.04em;text-transform:uppercase;color:var(--grey2)}

/* ---------- Application Snap ---------- */
.sn{display:flex;align-items:center;gap:.7rem;padding:.1rem .2rem .8rem}
.sn .av{width:2.2rem;height:2.2rem;font-size:.8rem;cursor:pointer}
.sn .logo{flex:1;text-align:center;font-size:1.15rem;font-weight:800;letter-spacing:-.02em}
.sn .add{color:var(--blue);font-weight:700;font-size:.85rem;cursor:pointer}
.snrow{display:flex;align-items:center;gap:.75rem;padding:.75rem .2rem;border-bottom:1px solid var(--sep);cursor:pointer}
.snrow .av{width:2.8rem;height:2.8rem;font-size:1rem;flex-shrink:0}
.snrow .t{flex:1;min-width:0}
.snrow b{display:block;font-size:.95rem;font-weight:700;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.snrow span{display:block;font-size:.8rem;color:var(--grey);margin-top:.1rem;display:flex;align-items:center;gap:.3rem}
.snrow .new{color:var(--red);font-weight:700}
.snrow .dotnew{width:.62rem;height:.62rem;border-radius:.14rem;background:var(--red);flex-shrink:0}
.snrow .dotopen{width:.62rem;height:.62rem;border-radius:.14rem;border:1.5px solid var(--grey2);flex-shrink:0}
.snrow .fire{margin-left:auto;font-size:.85rem;font-weight:800;color:var(--orange);white-space:nowrap}
.snrow .snlost{margin-left:auto;display:flex;flex-direction:column;align-items:center;gap:.2rem;flex-shrink:0}
.snrow .snlost b{font-size:.78rem;font-weight:800;color:var(--grey);text-decoration:line-through;filter:grayscale(1)}
.snrow .snlost span{display:block;margin:0;padding:.28rem .6rem;border-radius:1rem;background:var(--orange);color:#fff;font-size:.68rem;font-weight:800}
.snrow .act{margin-left:auto;display:flex;gap:.4rem}
.snrow .act .btnAct{padding:.4rem .7rem;font-size:.7rem}
.snbig{display:flex;flex-direction:column;align-items:center;gap:.5rem;padding:2rem 1rem;text-align:center;color:var(--grey);font-size:.9rem;font-weight:600}
.snbig .fire{font-size:2.4rem}
.snbig b{color:#fff;font-size:1.05rem}
.sncam{position:absolute;left:0;right:0;bottom:6.2rem;display:flex;justify-content:center;z-index:6}
.sncam .shoot{width:4.4rem;height:4.4rem;border-radius:50%;border:.3rem solid #fff;background:var(--yellow);display:flex;align-items:center;justify-content:center;cursor:pointer;box-shadow:0 .5rem 1.4rem rgba(0,0,0,.45)}
.sncam .shoot svg{width:1.7rem;height:1.7rem;fill:#000}
.snmsg{display:flex;flex-direction:column;gap:.3rem;padding:.6rem 0 1rem}
.snbub{max-width:76%;padding:.5rem .8rem;border-radius:1.1rem;font-size:.93rem}
.snbub.me{align-self:flex-end;background:var(--card2);border-bottom-right-radius:.3rem}
.snbub.them{align-self:flex-start;background:rgba(255,230,0,.14);border:1px solid rgba(255,230,0,.3);border-bottom-left-radius:.3rem}
.snbub.snap{display:flex;align-items:center;gap:.5rem;font-weight:700;cursor:pointer}
.snbub.snap.done{opacity:.55;font-weight:500;cursor:default}
.snbub.snap svg{width:1rem;height:1rem;fill:currentColor}
.snbub time{display:block;font-size:.62rem;opacity:.6;margin-top:.2rem;text-align:right}
#snview{position:absolute;left:0;top:0;right:0;bottom:0;z-index:60;background:#000;display:none;align-items:center;justify-content:center}
#snview.show{display:flex}
#snview img{max-width:100%;max-height:100%;object-fit:contain}
#snview .close{position:absolute;left:1rem;top:4.2rem;font-size:1.6rem;font-weight:700;color:#fff;cursor:pointer}
#snview .timer{position:absolute;right:1rem;top:4.2rem;font-size:1rem;font-weight:800;color:#fff;background:rgba(0,0,0,.5);border-radius:1rem;padding:.2rem .7rem}

/* ---------- Appel ---------- */
#callov{position:absolute;left:0;top:0;right:0;bottom:0;z-index:55;display:none;flex-direction:column;align-items:center;padding-top:7.2rem;background:rgba(10,10,14,.72);backdrop-filter:blur(30px) saturate(150%);-webkit-backdrop-filter:blur(30px) saturate(150%)}
#callov.show{display:flex;animation:fade .25s ease}
#callov .who{font-size:1.9rem;font-weight:700;letter-spacing:-.02em;margin-top:1rem;text-align:center;padding:0 1rem;max-width:100%;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
#callov .st{font-size:1rem;color:rgba(255,255,255,.75);margin-top:.35rem;font-weight:500}
#callov .btns{margin-top:auto;width:100%;display:flex;justify-content:space-around;padding:0 2.4rem 4.2rem}
.cbtn{display:flex;flex-direction:column;align-items:center;gap:.6rem;font-size:.76rem;font-weight:500;cursor:pointer}
.cbtn i{width:4.4rem;height:4.4rem;border-radius:50%;display:flex;align-items:center;justify-content:center;box-shadow:0 .5rem 1.4rem rgba(0,0,0,.35)}
.cbtn i svg{width:2.1rem;height:2.1rem;fill:#fff}
.cbtn.red i{background:var(--red)}.cbtn.green i{background:var(--green);animation:ringpulse 1.2s ease-in-out infinite}
@keyframes ringpulse{0%,100%{transform:scale(1)}50%{transform:scale(1.08)}}
#callov .mini{display:flex;gap:1.6rem;margin-top:2.4rem}
#callov .mini .circ{width:3.6rem;height:3.6rem;opacity:.7}

/* ---------- Centre de controle ---------- */
#grab{position:absolute;right:1.15rem;top:.35rem;width:3.6rem;height:2.9rem;z-index:82;cursor:pointer;display:flex;align-items:flex-start;justify-content:center;padding-top:.28rem}
#grab i{width:2.1rem;height:.28rem;border-radius:.2rem;background:rgba(255,255,255,.55);transition:all .15s ease}
#grab:hover i{background:#fff;width:2.4rem}
body.locked #grab{display:none}
#cc{position:absolute;left:0;top:0;right:0;bottom:0;z-index:78;display:none}
#cc.show{display:block}
#cc .ccdim{position:absolute;left:0;top:0;right:0;bottom:0;background:rgba(0,0,0,.45);animation:fade .2s ease}
#cc .ccpanel{position:absolute;left:.7rem;right:.7rem;top:.7rem;border-radius:2rem;padding:1rem;background:rgba(40,40,46,.72);backdrop-filter:blur(34px) saturate(180%);-webkit-backdrop-filter:blur(34px) saturate(180%);border:1px solid var(--gstroke);box-shadow:0 1rem 2.4rem rgba(0,0,0,.45);animation:ccIn .28s cubic-bezier(.2,.9,.3,1.08)}
@keyframes ccIn{from{opacity:0;transform:translateY(-1.2rem)}to{opacity:1;transform:none}}
#cc h4{font-size:.68rem;font-weight:800;letter-spacing:.14em;text-transform:uppercase;color:rgba(255,255,255,.55);margin:.2rem .3rem .7rem}
.cctiles{display:grid;grid-template-columns:repeat(2,1fr);gap:.6rem}
.cctile{display:flex;align-items:center;gap:.6rem;padding:.8rem .8rem;border-radius:1.1rem;background:rgba(255,255,255,.10);cursor:pointer;transition:background .15s ease}
.cctile:active{background:rgba(255,255,255,.2)}
.cctile.on{background:var(--blue)}
.cctile .ci{width:2.2rem;height:2.2rem;border-radius:50%;background:rgba(255,255,255,.16);display:flex;align-items:center;justify-content:center;flex-shrink:0}
.cctile.on .ci{background:rgba(255,255,255,.22)}
.cctile .ci svg{width:1.1rem;height:1.1rem;fill:#fff}
.cctile b{display:block;font-size:.8rem;font-weight:700}
.cctile span{display:block;font-size:.68rem;color:rgba(255,255,255,.65)}
.cctile.wide{grid-column:span 2}
#cc .ccdrop{margin-top:.6rem;background:rgba(0,0,0,.28);border-radius:1.1rem;padding:.7rem;max-height:20rem;overflow-y:auto}
.ccrow{display:flex;align-items:center;gap:.7rem;padding:.55rem .6rem;border-radius:.8rem;cursor:pointer}
.ccrow:active{background:rgba(255,255,255,.12)}
.ccrow .av{width:2.2rem;height:2.2rem;font-size:.85rem}
.ccrow .t{flex:1;min-width:0}
.ccrow b{display:block;font-size:.88rem;font-weight:700;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.ccrow span{display:block;font-size:.7rem;color:rgba(255,255,255,.6)}
.ccnone{padding:1.2rem .6rem;text-align:center;font-size:.8rem;color:rgba(255,255,255,.6);font-weight:600}

/* ---------- Carte de visite et avatars ---------- */
.av img{width:100%;height:100%;border-radius:50%;object-fit:cover;display:block}
.mecard{display:flex;align-items:center;gap:.8rem;padding:.8rem .9rem;background:var(--card);border-radius:1rem;cursor:pointer;margin-bottom:.2rem}
.mecard:active{background:var(--card2)}
.mecard .av{width:3.2rem;height:3.2rem;font-size:1.2rem;background:linear-gradient(160deg,#ffb155,#ff4d6d)}
.mecard .t{flex:1;min-width:0}
.mecard b{display:block;font-size:1.05rem;font-weight:700;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.mecard span{display:block;font-size:.78rem;color:var(--grey)}
.cardhero{display:flex;flex-direction:column;align-items:center;gap:.55rem;padding:1rem 0 .4rem}
.cardhero .av{width:7rem;height:7rem;font-size:2.6rem;background:linear-gradient(160deg,#8e8e93,#48484a)}
.cardhero .edit{font-size:.82rem;color:var(--blue);font-weight:600;cursor:pointer}
.avedit{position:absolute;right:0;bottom:.15rem;width:2.1rem;height:2.1rem;border-radius:50%;background:var(--blue);border:.18rem solid #000;display:flex;align-items:center;justify-content:center}
.avedit svg{width:1rem;height:1rem;fill:#fff}
.pickgrid{display:grid;grid-template-columns:repeat(4,1fr);gap:.3rem;margin-top:.5rem}
.pickgrid .ph{position:relative;padding-top:100%;border-radius:.5rem;overflow:hidden;background:#151517;cursor:pointer}
.pickgrid .ph img{position:absolute;left:0;top:0;width:100%;height:100%;object-fit:cover}
.pickgrid .ph.on{outline:.18rem solid var(--blue);outline-offset:-.18rem}
.pickgrid .ph.none{background:var(--card2)}
.pickgrid .ph.none span{position:absolute;left:0;top:50%;width:100%;transform:translateY(-50%);text-align:center;font-size:.6rem;font-weight:700;letter-spacing:.06em;color:var(--grey)}

/* ---------- Banniere ---------- */
#banner{position:absolute;left:.7rem;right:.7rem;top:.55rem;z-index:75;transform:translateY(-130%);transition:transform .35s cubic-bezier(.3,1.1,.4,1);cursor:pointer}
#banner.show{transform:none}
#banner .notif{background:rgba(40,40,44,.72)}

/* ---------- Pop-up ---------- */
#alert{position:absolute;left:0;top:0;right:0;bottom:0;z-index:90;display:none;align-items:center;justify-content:center;background:rgba(0,0,0,.45)}
#alert.show{display:flex;animation:fade .2s ease}
#alert .box{width:16.5rem;background:rgba(40,40,44,.92);backdrop-filter:blur(30px);-webkit-backdrop-filter:blur(30px);border-radius:1.2rem;overflow:hidden;text-align:center;animation:pop .2s ease}
#alert .box .m{padding:1.2rem 1rem .9rem}
#alert .box h3{font-size:1.05rem;font-weight:700}#alert .box p{font-size:.82rem;color:rgba(255,255,255,.75);margin-top:.35rem;line-height:1.35}
#alert .box input{width:100%;margin-top:.8rem;background:rgba(0,0,0,.35);border:1px solid rgba(255,255,255,.14);border-radius:.55rem;padding:.5rem .6rem;font-size:1rem;outline:0;color:#fff;text-align:center;letter-spacing:.02em}
#alert .box input.bad{border-color:var(--red)}
#alert .box .alerr{min-height:1.1rem;margin-top:.45rem;font-size:.76rem;font-weight:700;color:var(--red)}
#alert .box .prev{display:flex;align-items:center;gap:.7rem;margin-top:.9rem;padding:.6rem;background:rgba(255,255,255,.07);border-radius:.7rem;text-align:left}
#alert .box .prev img{width:3.2rem;height:3.2rem;border-radius:.5rem;object-fit:cover;flex-shrink:0}
#alert .box .prev .av{width:3.2rem;height:3.2rem}
#alert .box .prev b{display:block;font-size:.9rem}
#alert .box .modinfo{margin-top:.8rem;text-align:left}
#alert .box .modline{display:flex;align-items:center;gap:.5rem;padding:.5rem .6rem;border-radius:.6rem;background:rgba(255,255,255,.07);margin-bottom:.35rem}
#alert .box .modline[data-act]{cursor:pointer}
#alert .box .modline[data-act]:active{background:rgba(255,255,255,.16)}
#alert .box .modline span{font-size:.68rem;font-weight:700;letter-spacing:.06em;text-transform:uppercase;color:rgba(255,255,255,.5);width:4.6rem;flex-shrink:0}
#alert .box .modline b{flex:1;min-width:0;font-size:.8rem;font-weight:600;word-break:break-all;display:block}
#alert .box .modline svg{width:.9rem;height:.9rem;fill:rgba(255,255,255,.45);flex-shrink:0}
#alert .box .prev span{display:block;font-size:.75rem;color:rgba(255,255,255,.7)}
#alert .box .bb{display:flex;border-top:1px solid rgba(255,255,255,.12)}
#alert .box .bb button{flex:1;padding:.8rem;font-size:1rem;color:var(--blue);border-right:1px solid rgba(255,255,255,.12)}
#alert .box .bb button:last-child{border-right:0;font-weight:700}
#alert .box .bb button.red{color:var(--red)}
.app .icw{position:relative}
.badge{z-index:2}
.notif .nx{width:1.45rem;height:1.45rem;border-radius:50%;background:rgba(255,255,255,.22);display:flex;align-items:center;justify-content:center;flex-shrink:0;align-self:center;cursor:pointer;font-style:normal}
.notif .nx svg{width:.72rem;height:.72rem;stroke:#fff;stroke-width:2.6;fill:none;stroke-linecap:round}
#banner .notif .nx{display:none}
.tab{position:relative}
.tab .tn{position:absolute;top:-.2rem;left:calc(50% + .35rem);min-width:1.1rem;height:1.1rem;padding:0 .3rem;border-radius:.55rem;background:#ff3b30;color:#fff;font-size:.62rem;font-weight:700;display:flex;align-items:center;justify-content:center;font-style:normal}
.compose .attach{width:2.35rem;height:2.35rem;border-radius:50%;background:var(--card2);display:flex;align-items:center;justify-content:center;flex-shrink:0;cursor:pointer}
.compose .attach svg{width:1.15rem;height:1.15rem;fill:var(--blue)}
.compose .attach.on{background:var(--blue)}.compose .attach.on svg{fill:#fff}
.pickstrip{position:absolute;left:0;right:0;bottom:4.55rem;padding:.55rem .8rem;background:rgba(0,0,0,.85);display:flex;gap:.5rem;overflow-x:auto;z-index:6;border-top:1px solid var(--sep)}
.pickstrip .ph{width:4.4rem;height:4.4rem;border-radius:.7rem;overflow:hidden;flex-shrink:0;background:#222;cursor:pointer}
.pickstrip .ph img{width:100%;height:100%;object-fit:cover;display:block}
.pickstrip .none{font-size:.8rem;color:var(--grey);padding:.4rem .2rem}
.snrow .newchat{color:var(--blue);font-weight:700}
.snrow .dotchat{width:.62rem;height:.62rem;border-radius:.14rem;background:var(--blue);flex-shrink:0}
#callov .mini .circ.on{background:#fff;opacity:1}
#callov .mini .circ.on svg{fill:#111}
#abody.convfull{padding:0 1rem;overflow:hidden;display:flex;flex-direction:column}
#abody.convfull>div{flex:1;min-height:0;display:flex;flex-direction:column}
.convscroll{flex:1;min-height:0;overflow-y:auto;overflow-x:hidden}
#abody.convfull .compose{position:static;margin:0 -1rem;flex-shrink:0}
.stitem .th[data-act]{cursor:pointer}
#wprev{position:absolute;left:0;top:0;right:0;bottom:0;z-index:80;background:#000 center/cover no-repeat;display:none}
#wprev.show{display:block}
#wprev .wpdate{position:absolute;left:0;right:0;top:3.7rem;text-align:center;font-size:1rem;font-weight:600;text-shadow:0 .1rem .5rem rgba(0,0,0,.45)}
#wprev .wpclock{position:absolute;left:0;right:0;top:5rem;text-align:center;font-size:4.6rem;font-weight:700;letter-spacing:-.05em;text-shadow:0 .2rem 1rem rgba(0,0,0,.45)}
#wprev .wpname{position:absolute;left:1rem;right:1rem;bottom:8.4rem;text-align:center;font-size:.9rem;font-weight:600;background:rgba(0,0,0,.5);border-radius:1rem;padding:.55rem .8rem}
#wprev .wpbtns{position:absolute;left:1rem;right:1rem;bottom:3rem;display:flex;gap:.6rem}
#wprev .wpbtns .btn{flex:1;text-align:center;padding:.85rem;border-radius:1rem;font-weight:700;cursor:pointer}
.picksheet{flex-shrink:0;margin:0 -1rem;max-height:52%;display:flex;flex-direction:column;background:#0d0d0f;border-top:1px solid var(--sep)}
.pkhead{display:flex;align-items:center;gap:.5rem;padding:.6rem .85rem .45rem;flex-shrink:0}
.pkhead svg{width:1rem;height:1rem;fill:var(--blue);flex-shrink:0}
.pkhead b{font-size:.88rem;font-weight:700}
.pkhead span{flex:1;min-width:0;font-size:.7rem;color:var(--grey);white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.pkhead i{width:1.6rem;height:1.6rem;border-radius:50%;background:var(--card2);display:flex;align-items:center;justify-content:center;flex-shrink:0;cursor:pointer;font-style:normal}
.pkhead i svg{width:.7rem;height:.7rem;fill:none;stroke:#fff;stroke-width:2.4;stroke-linecap:round}
.pkgrid{flex:1;min-height:0;overflow-y:auto;overflow-x:hidden;display:grid;grid-template-columns:repeat(3,1fr);gap:.22rem;padding:0 .22rem .5rem}
.pkgrid .ph{position:relative;padding-top:100%;overflow:hidden;background:#151517;cursor:pointer}
.pkgrid .ph img{position:absolute;left:0;top:0;width:100%;height:100%;object-fit:cover}
.pkgrid .ph:active img{opacity:.6}
.pknone{padding:1.4rem 1rem;text-align:center;font-size:.85rem;color:var(--grey)}
.pknone small{font-weight:400;opacity:.8}
.bub{position:relative}
.reacts{position:absolute;top:-.72rem;right:.35rem;display:flex;align-items:center;gap:.04rem;
  background:var(--card2);border:1px solid rgba(255,255,255,.16);border-radius:1rem;
  padding:.04rem .3rem;font-size:.72rem;line-height:1.45;white-space:nowrap}
.bub.me .reacts{right:auto;left:.35rem}
.reacts.mine{background:var(--blue);border-color:transparent}
.reacts i{font-style:normal}
.reacts b{font-size:.6rem;font-weight:700;margin-left:.12rem;opacity:.85}
#reactbar{position:absolute;z-index:90;display:none;gap:.1rem;padding:.3rem .45rem;border-radius:1.5rem;
  background:rgba(44,44,48,.97);border:1px solid var(--gstroke);box-shadow:0 .5rem 1.5rem rgba(0,0,0,.5)}
#reactbar.show{display:flex}
#reactbar i{font-style:normal;font-size:1.2rem;line-height:1;padding:.18rem .22rem;border-radius:50%;cursor:pointer}
#reactbar i.on{background:var(--blue)}
</style>
</head>
<body class="locked">
<div id="phone">
  <div class="vol" style="top:9rem;height:1.6rem"></div>
  <div class="vol" style="top:11.6rem"></div>
  <div class="vol" style="top:15.2rem"></div>
  <div id="power" data-act="power" title="Ranger le téléphone"></div>
  <div id="screen">
    <div id="wall"></div>

    <div id="status"><div class="l" id="stTime" data-act="clocktap">--:--</div><div class="r"><div class="sig" id="stSig"><i style="height:30%"></i><i style="height:50%"></i><i style="height:75%"></i><i style="height:100%"></i></div><span class="net" id="stNet">5G</span><div class="bat"><i id="batFill" style="width:100%"></i></div></div></div>
    <div id="island"><img class="ic" id="islIco" alt=""><div class="txt" id="islTxt"></div><div class="cam"></div></div>

    <div id="lock" data-act="unlock">
      <div class="date" id="lkDate"></div>
      <div class="time" id="lkTime">--:--</div>
      <div class="notifs" id="lkNotifs"></div>
      <div class="bottom">
        <div class="circ" data-act="flash" title="Lampe torche"><svg viewBox="0 0 384 512"><path d="M96 24C96 10.7 106.7 0 120 0h144c13.3 0 24 10.7 24 24v56H96V24zm0 104h192v24c0 11.3 3.9 22.2 11.1 30.9L320 208v264c0 22.1-17.9 40-40 40H104c-22.1 0-40-17.9-40-40V208l20.9-25.1c7.2-8.7 11.1-19.6 11.1-30.9v-24zm96 112a40 40 0 1 0 0 80 40 40 0 1 0 0-80z"/></svg></div>
        <div class="circ" data-act="lockcam" title="Appareil photo"><svg viewBox="0 0 512 512"><path d="M149.1 64.8 138.7 96H64c-35.3 0-64 28.7-64 64v256c0 35.3 28.7 64 64 64h384c35.3 0 64-28.7 64-64V160c0-35.3-28.7-64-64-64h-74.7l-10.4-31.2C356.4 45.2 338.1 32 317.4 32H194.6c-20.7 0-39 13.2-45.5 32.8zM256 192a96 96 0 1 1 0 192 96 96 0 1 1 0-192z"/></svg></div>
      </div>
      <div class="hint">Appuyez pour déverrouiller</div>
    </div>

    <div id="home">
      <div class="grid" id="grid"></div>
      <div id="dots"><i class="on"></i><i></i></div>
      <div id="dock"></div>
    </div>

    <div id="app">
      <div id="ahead"></div>
      <div id="abody"></div>
      <div id="atabs"></div>
    </div>

    <div id="callov">
      <div class="av big" id="cvAv"></div>
      <div class="who" id="cvWho"></div>
      <div class="st" id="cvSt"></div>
      <div class="mini"><div class="circ" id="cvMute" data-act="cmute" data-tip="Couper le micro"><svg viewBox="0 0 384 512"><path d="M192 0C139 0 96 43 96 96v160c0 53 43 96 96 96s96-43 96-96V96c0-53-43-96-96-96zM64 216c0-13.3-10.7-24-24-24s-24 10.7-24 24v40c0 89.1 66.2 162.7 152 174.4V464H120c-13.3 0-24 10.7-24 24s10.7 24 24 24h144c13.3 0 24-10.7 24-24s-10.7-24-24-24h-48v-33.6c85.8-11.7 152-85.3 152-174.4v-40c0-13.3-10.7-24-24-24s-24 10.7-24 24v40c0 70.7-57.3 128-128 128S64 326.7 64 256v-40z"/></svg></div><div class="circ" id="cvSpk" data-act="cspk" data-tip="Haut-parleur"><svg viewBox="0 0 640 512"><path d="M533.6 32.5C598.5 85.3 640 165.8 640 256s-41.5 170.8-106.4 223.5c-10.3 8.4-25.4 6.8-33.8-3.5s-6.8-25.4 3.5-33.8C557.5 398.2 592 331.2 592 256s-34.5-142.2-88.7-186.3c-10.3-8.4-11.8-23.5-3.5-33.8s23.5-11.8 33.8-3.5zM473.1 107c43.2 35.2 70.9 88.9 70.9 149s-27.7 113.8-70.9 149c-10.3 8.4-25.4 6.8-33.8-3.5s-6.8-25.4 3.5-33.8C475.3 341.3 496 301.1 496 256s-20.7-85.3-53.2-111.8c-10.3-8.4-11.8-23.5-3.5-33.8s23.5-11.8 33.8-3.5zm-60.5 74.5C434.1 199.1 448 225.9 448 256s-13.9 56.9-35.4 74.5c-10.3 8.4-25.4 6.8-33.8-3.5s-6.8-25.4 3.5-33.8C393.1 284.4 400 271 400 256s-6.9-28.4-17.7-37.3c-10.3-8.4-11.8-23.5-3.5-33.8s23.5-11.8 33.8-3.5zM301.1 34.8C312.6 40 320 51.4 320 64v384c0 12.6-7.4 24-18.9 29.2s-25 3.1-34.4-5.3L131.8 352H64c-35.3 0-64-28.7-64-64v-64c0-35.3 28.7-64 64-64h67.8L266.7 40.1c9.4-8.4 22.9-10.4 34.4-5.3z"/></svg></div></div>
      <div class="btns" id="cvBtns"></div>
    </div>

    <div id="grab" data-act="cc"><i></i></div>
    <div id="cc"><div class="ccdim" data-act="ccclose"></div><div class="ccpanel" id="ccBody"></div></div>
    <div id="snview"></div>
    <div id="banner" data-act="banner"></div>
    <div id="alert"></div>
    <div id="hbar" data-act="home"></div>
  </div>
</div>

]==]
]=])
A("addons/sunseteasy_iphone/lua/","sunseteasy_iphone/cl_phone.lua",[=[
--[[
    SunsetEasyRP - iPhone
    Client : panneau DHTML (bas droite), pont Lua <-> JS, sons, toasts HUD,
             mode photo (viseur plein ecran) et cache disque des photos

    Clients 32 bits (SunsetUI.UseLua) : AUCUNE page DHTML, le telephone est
    dessine en Lua par cl_phone_lua.lua (meme glissement, memes donnees via
    Push -> SunsetPhone.LuaSP, memes actions via SunsetPhone.Bridge).

    Le DHTML est cree UNE fois et glisse selon l'etat
      - arme rangee        : cache sous le bord de l'ecran
      - telephone en main  : depasse du bas de l'ecran (Config.PeekFraction), verrouille
      - ouvert (clic)      : remonte entierement, devient cliquable (popup)
      - mode photo         : entierement cache, seul le viseur HUD est affiche
    Il n'est un popup avec entrees souris/clavier QUE lorsqu'il est ouvert ; ferme, les
    entrees sont coupees (le curseur disparait) mais la page reste affichee.

    Reglages et notes sont stockes cote client dans data/sunseteasy_iphone/,
    les photos deja vues dans data/sunseteasy_iphone/photos/ (voir plus bas).
]]--

SunsetPhone = SunsetPhone or {}
local C = SunsetPhone.Config

SunsetPhone.ASSETS = "asset://garrysmod/materials/sunseteasy_iphone/"
SunsetPhone.Toasts = SunsetPhone.Toasts or {}
SunsetPhone.Downloading = SunsetPhone.Downloading or {}

local tDefaultSettings = {
    wallpaper = C.DefaultWallpaper,
    silent    = false,
    sounds    = true,
    blur      = true,     -- leger flou du fond sur l'accueil, pour lire les icones
    streamer  = false,
    airplane  = false,
    notifs    = {},       -- [app] = false pour couper les notifications de cette app
}

-- =====================================================================
-- Fichiers client

file.CreateDir("sunseteasy_iphone")
file.CreateDir("sunseteasy_iphone/photos")

local function LoadJSON(sName, tDefault)
    local sData = file.Read("sunseteasy_iphone/" .. sName, "DATA")
    local tData = sData and util.JSONToTable(sData)
    if not istable(tData) then return table.Copy(tDefault) end
    return tData
end

local function SaveJSON(sName, tData)
    file.Write("sunseteasy_iphone/" .. sName, util.TableToJSON(tData or {}))
end

SunsetPhone.Settings = SunsetPhone.Settings or LoadJSON("settings.json", tDefaultSettings)
SunsetPhone.Notes = SunsetPhone.Notes or LoadJSON("notes.json", {})

-- =====================================================================
-- Cache disque
--
-- Par defaut on ne stocke RIEN chez le joueur : les photos sont affichees
-- directement depuis Discord, et le serveur redemande un lien frais quand
-- l'ancien a expire (sv_photos.lua). Inutile d'accumuler des milliers de
-- fichiers dans data/ pour des images qu'on ne regarde qu'une fois.
--
-- Deux exceptions reglables :
--   Config.PhotoCacheMax  > 0 : garde les N dernieres photos vues
--   Config.AvatarCacheMax > 0 : garde les avatars de contacts (petits, peu nombreux,
--                               affiches en permanence dans les listes)

local CACHE_DIR = "sunseteasy_iphone/photos"

-- Une cle "av<numero>" designe l'avatar d'un contact, un nombre une photo
local function IsAvatarKey(vKey)
    return isstring(vKey) and vKey:sub(1, 2) == "av"
end

function SunsetPhone:CacheAllowed(vKey)
    if IsAvatarKey(vKey) then return (C.AvatarCacheMax or 0) > 0 end
    return (C.PhotoCacheMax or 0) > 0
end

-- La cle est l'id d'une photo, ou "av<numero>" pour l'avatar d'un contact
function SunsetPhone:PhotoPath(vKey)
    local sKey = tostring(vKey or "0"):gsub("[^%w_]", "")
    if sKey == "" then sKey = "0" end
    return CACHE_DIR .. "/" .. sKey .. ".jpg"
end

function SunsetPhone:PhotoLocalUrl(vKey)
    return "asset://garrysmod/data/" .. self:PhotoPath(vKey)
end

function SunsetPhone:HasPhoto(vKey)
    return file.Exists(self:PhotoPath(vKey), "DATA")
end

-- Applique les limites : efface ce qui depasse, et tout ce qui n'est plus autorise
function SunsetPhone:PurgePhotoCache()
    local tFiles = file.Find(CACHE_DIR .. "/*.jpg", "DATA", "datedesc")
    if not istable(tFiles) then return end

    local iPhotos, iAvatars = 0, 0
    local iMaxPhotos = C.PhotoCacheMax or 0
    local iMaxAvatars = C.AvatarCacheMax or 0

    for _, sFile in ipairs(tFiles) do
        local bAvatar = sFile:sub(1, 2) == "av"
        local bKeep
        if bAvatar then
            iAvatars = iAvatars + 1
            bKeep = iAvatars <= iMaxAvatars
        else
            iPhotos = iPhotos + 1
            bKeep = iPhotos <= iMaxPhotos
        end
        if not bKeep then file.Delete(CACHE_DIR .. "/" .. sFile) end
    end
end

-- Telecharge la photo pour la garder en local, puis dit au JS d'utiliser le fichier
function SunsetPhone:DownloadPhoto(iId, sUrl)
    if iId == nil or not isstring(sUrl) or sUrl == "" then return end
    if not self:CacheAllowed(iId) then return end
    if self.Downloading[iId] or self:HasPhoto(iId) then return end
    self.Downloading[iId] = true

    http.Fetch(sUrl, function(sBody, iSize, tHeaders, iCode)
        SunsetPhone.Downloading[iId] = nil
        if iCode ~= 200 or not isstring(sBody) then return end
        if sBody:sub(1, 3) ~= "\255\216\255" then return end -- pas un JPEG
        if #sBody > 8 * 1024 * 1024 then return end

        file.Write(SunsetPhone:PhotoPath(iId), sBody)
        SunsetPhone:PurgePhotoCache()
        SunsetPhone:Push("photoUrl", { id = iId, url = SunsetPhone:PhotoLocalUrl(iId) })
    end, function()
        SunsetPhone.Downloading[iId] = nil
    end)
end

-- URL a afficher maintenant : le fichier local s'il existe, sinon le lien Discord
-- (et on lance le telechargement en fond pour la prochaine fois)
function SunsetPhone:ResolvePhoto(iId, sUrl)
    if self:CacheAllowed(iId) and self:HasPhoto(iId) then
        return self:PhotoLocalUrl(iId), sUrl
    end
    self:DownloadPhoto(iId, sUrl)
    return sUrl or "", sUrl
end

-- =====================================================================
-- Sons

local function CanPlay(sKey)
    local tSettings = SunsetPhone.Settings
    if tSettings.sounds == false then return false end
    if tSettings.airplane and (sKey == "ring" or sKey == "sms" or sKey == "dial") then return false end
    if tSettings.silent and (sKey == "ring" or sKey == "sms") then return false end
    return true
end

function SunsetPhone:PlaySound(sKey)
    local sPath = C.Sounds[sKey]
    -- Sonnerie achetee dans la boutique : elle prend la place de la sonnerie livree
    if sKey == "ring" and isstring(self.Settings.ringtone) and self.Settings.ringtone ~= "" then
        sPath = self.Settings.ringtone
    end
    if not sPath or not CanPlay(sKey) then return end
    surface.PlaySound(sPath)
end

-- Boucle de sonnerie (appel entrant) ou de tonalite (appel sortant)
function SunsetPhone:StartLoop(sKey)
    self:StopLoop()
    if not CanPlay(sKey) then return end
    local iInterval = (sKey == "ring") and C.RingLoop or C.DialLoop
    if sKey == "ring" and (tonumber(self.Settings.ringsecs) or 0) > 0 then
        iInterval = tonumber(self.Settings.ringsecs)
    end
    self:PlaySound(sKey)
    timer.Create("SunsetPhone:Loop", iInterval, 0, function()
        SunsetPhone:PlaySound(sKey)
    end)
end

function SunsetPhone:StopLoop()
    timer.Remove("SunsetPhone:Loop")
end

-- =====================================================================
-- Etat et position du telephone

function SunsetPhone:GetScreenSize()
    local iHeight = math.floor(ScrH() * C.ScreenHeight)
    local iWidth = math.floor(iHeight * 0.462)
    return iWidth, iHeight
end

function SunsetPhone:IsOpen()
    return IsValid(self.vFrame)
end

-- Client 32 bits (SunsetUI) : la page du telephone est un gros navigateur
-- Chromium qui epuise l'espace memoire du jeu et le fait planter. Le
-- telephone est alors dessine en Lua pur (cl_phone_lua.lua) et AUCUNE page
-- DHTML n'est creee. Meme protocole : Push -> SunsetPhone.LuaSP, actions ->
-- SunsetPhone.Bridge. Les clients 64 bits gardent la page HTML.
function SunsetPhone:UseLuaPhone()
    return SunsetUI ~= nil and SunsetUI.UseLua ~= nil and SunsetUI.UseLua() == true
        and self.LuaPhone ~= nil and self.LuaPhone.Ensure ~= nil
end

-- Le joueur a-t-il le telephone en main ?
function SunsetPhone:IsDeployed()
    local pPlayer = LocalPlayer()
    if not IsValid(pPlayer) or not pPlayer:Alive() then return false end
    local eWeapon = pPlayer:GetActiveWeapon()
    return IsValid(eWeapon) and eWeapon:GetClass() == C.WeaponClass
end

function SunsetPhone:GetScreenX()
    local iWidth = self:GetScreenSize()
    return ScrW() - iWidth - math.floor(ScrH() * C.ScreenMargin)
end

-- Ordonnee cible : ouvert = entierement visible, en main = depasse du bas, sinon cache.
-- Un autre menu ouvert (curseur visible) ou le mode photo cachent le telephone.
function SunsetPhone:GetTargetY()
    if self:IsOpen() then
        local _, iHeight = self:GetScreenSize()
        return ScrH() - iHeight - math.floor(ScrH() * C.ScreenMargin)
    end
    if self.bCameraMode then
        return ScrH() + 8
    end
    if self:IsDeployed() and not vgui.CursorVisible() and not self:IsBlocked32() then
        local _, iHeight = self:GetScreenSize()
        return ScrH() - math.floor(iHeight * C.PeekFraction)
    end
    return ScrH() + 8
end

-- Client 32 bits (SunsetUI) : telephone Lua, construit seulement a
-- l'ouverture, donc pas d'ecran "en main" qui depasse du bas.
function SunsetPhone:IsBlocked32()
    return SunsetUI and SunsetUI.UseLua() or false
end

function SunsetPhone:NotifyBlocked32()
    if (self.fNextBlockMsg or 0) > RealTime() then return end
    self.fNextBlockMsg = RealTime() + 3
    surface.PlaySound("buttons/button10.wav")
    chat.AddText(Color(255, 122, 72), "[Téléphone] ", color_white, "Ton jeu est lancé en 32 bits : le téléphone n'est disponible qu'en 64 bits.")
    chat.AddText(Color(255, 194, 75), "Quitte le jeu, lance Garry's Mod depuis Steam et choisis \"Play Garry's Mod (64-bit)\".")
    notification.AddLegacy("Téléphone disponible uniquement en 64 bits", NOTIFY_ERROR, 5)
end

-- Glissement du telephone (chaque frame)
hook.Add("Think", "SunsetPhone:Slide", function()
    -- Le mode photo s'arrete si le telephone n'est plus en main
    if SunsetPhone.bCameraMode and not SunsetPhone:IsDeployed() then
        SunsetPhone:ExitCamera(false)
    end

    local bLua = SunsetPhone:UseLuaPhone()
    local tLua = SunsetPhone.LuaPhone
    local iTarget = SunsetPhone:GetTargetY()
    local vPanel
    if bLua then
        -- Telephone Lua : une page DHTML ne doit jamais exister (convar basculee en jeu)
        if IsValid(SunsetPhone.vHTML) and not SunsetPhone:IsOpen() then SunsetPhone:DestroyPanel() end
        -- le panneau n'est cree que lorsqu'il doit se montrer (ouvert ou en main)
        vPanel = tLua.GetPanel(iTarget < ScrH())
    else
        if tLua and IsValid(tLua.vPhone) and not SunsetPhone:IsOpen() then tLua.Destroy() end
        vPanel = SunsetPhone.vHTML
    end
    if not IsValid(vPanel) then return end

    -- Changement de metier : la grille d'accueil doit suivre
    local iTeam = LocalPlayer():Team()
    if (bLua or SunsetPhone.bReady) and SunsetPhone.iLastTeam ~= iTeam then
        SunsetPhone.iLastTeam = iTeam
        SunsetPhone:Push("apps", { apps = SunsetPhone:GetApps(iTeam) })
    end

    local fY = SunsetPhone.fY or iTarget
    if math.abs(iTarget - fY) < 0.5 then
        fY = iTarget
    else
        fY = Lerp(math.min(1, FrameTime() * C.SlideSpeed), fY, iTarget)
    end
    SunsetPhone.fY = fY

    -- SUNSET PERF 22/12/2026 : range, immobile et deja en veille : rien a replacer
    if not bLua and SunsetPhone.bSleeping and SunsetPhone.bReady and fY == iTarget and fY >= ScrH() then return end

    vPanel:SetPos(SunsetPhone:GetScreenX(), math.Round(fY))

    -- Reste au-dessus des notifications et autres panneaux crees apres lui
    if fY < ScrH() then vPanel:MoveToFront() end

    -- Telephone Lua range hors de l'ecran : plus rien a dessiner
    if bLua then
        tLua.SetHidden(not SunsetPhone:IsOpen() and fY >= ScrH())
        return
    end

    -- SUNSET PERF 24/09/2026 : telephone range (glissement fini, hors ecran, ecran ferme) :
    -- panneau cache et page en pause (animations CSS, horloge). Sons, sonnerie, toasts et
    -- donnees poussees restent geres cote Lua / QueueJavascript : rien ne se perd.
    SunsetPhone:SetSleeping(SunsetPhone.bReady and not SunsetPhone:IsOpen() and fY >= ScrH())
end)

-- SUNSET PERF 24/09/2026 : met en veille / reveille la page DHTML (un seul appel par changement)
function SunsetPhone:SetSleeping(bSleep)
    bSleep = bSleep == true
    if bSleep == (self.bSleeping == true) then return end
    local vHTML = self.vHTML
    if not IsValid(vHTML) then return end
    self.bSleeping = bSleep
    if bSleep then
        self:JS("window.SP&&SP.sleep&&SP.sleep();")
        vHTML:SetVisible(false)
    else
        vHTML:SetVisible(true)
        self:JS("window.SP&&SP.wake&&SP.wake();")
    end
end

-- =====================================================================
-- Pont JS

function SunsetPhone:JS(sCode)
    if not IsValid(self.vHTML) then return end
    self.vHTML:QueueJavascript(sCode)
end

-- Pousse une table au JS : window.SP.<fonction>(table), en morceaux (limite de QueueJavascript)
-- Telephone Lua : la fonction SunsetPhone.LuaSP.<fonction> equivalente est appelee
-- directement (les fonctions sans equivalent Lua sont ignorees)
function SunsetPhone:Push(sFunction, tData)
    if self:UseLuaPhone() then
        local fcLua = self.LuaSP and self.LuaSP[sFunction]
        if fcLua then
            local bOk, sErr = pcall(fcLua, tData or {})
            if not bOk then ErrorNoHalt("[SunsetPhone] LuaSP." .. tostring(sFunction) .. " : " .. tostring(sErr) .. "\n") end
        end
        return
    end
    if not IsValid(self.vHTML) then return end
    local sJson = util.TableToJSON(tData or {})
    self:JS("window.__spbuf='';")
    local iChunk = 4096
    local i, iLen = 1, #sJson
    while i <= iLen do
        -- SUNSET 22/12/2026 : ne jamais couper un caractere accentue (UTF-8) entre deux morceaux
        local j = math.min(i + iChunk - 1, iLen)
        for _ = 1, 3 do
            local iNext = sJson:byte(j + 1)
            if not iNext or iNext < 128 or iNext > 191 then break end
            j = j - 1
        end
        local sPart = sJson:sub(i, j):gsub("\\", "\\\\"):gsub("'", "\\'")
        self:JS("window.__spbuf+='" .. sPart .. "';")
        i = j + 1
    end
    self:JS(("window.SP&&SP.%s&&SP.%s(JSON.parse(window.__spbuf));"):format(sFunction, sFunction))
end

function SunsetPhone:BuildHTML()
    local sAssets = self.ASSETS
    return (self.HTML:gsub("__ASSETS__", function() return sAssets end))
end

-- Donnees d'initialisation (apps, fonds, reglages, notes, services)
function SunsetPhone:GetInitData()
    local tServices = {}
    if istable(CONFIG_SERVICES) and istable(CONFIG_SERVICES.Settings) then
        for sName, tService in pairs(CONFIG_SERVICES.Settings) do
            tServices[#tServices + 1] = { id = sName, name = sName, desc = tService.Description or "", price = tService.price or 0 }
        end
        table.sort(tServices, function(a, b) return a.name < b.name end)
    end

    return {
        apps       = self:GetApps(LocalPlayer():Team()),
        wallpapers = C.Wallpapers,
        settings   = self.Settings,
        notes      = self.Notes,
        services   = tServices,
        carrier    = C.Carrier,
        version    = C.Version,
        prRefresh  = C.PrinterRefresh or 4,
        me         = { name = LocalPlayer():Nick(), number = LocalPlayer():GetNWString("SunsetPhoneNumber", "") },
    }
end

-- Annuaire : joueurs connectes avec leur numero
function SunsetPhone:GetDirectory()
    if not C.PublicDirectory then return {} end
    local tList = {}
    for _, pPlayer in ipairs(player.GetAll()) do
        local sNumber = pPlayer:GetNWString("SunsetPhoneNumber", "")
        if sNumber ~= "" and pPlayer ~= LocalPlayer() then
            tList[#tList + 1] = { name = pPlayer:Nick(), number = sNumber, job = team.GetName(pPlayer:Team()) }
        end
    end
    table.sort(tList, function(a, b) return string.lower(a.name) < string.lower(b.name) end)
    return tList
end

local TellAirplane   -- defini juste apres

local function RequestSync()
    net.Start("SunsetPhone:Action")
        net.WriteUInt(SunsetPhone.ACT_SYNC, 8)
    net.SendToServer()
    -- Chaque synchro rappelle l'etat de la ligne : une reconnexion ne doit pas
    -- rouvrir le telephone d'un joueur qui l'avait coupe.
    TellAirplane()
end

-- Copie des reglages en base, pour que le telephone web les retrouve
local function SendPrefs()
    net.Start("SunsetPhone:Action")
        net.WriteUInt(SunsetPhone.ACT_PREFS, 8)
        net.WriteString(util.TableToJSON(SunsetPhone.Settings or {}))
    net.SendToServer()
end

-- Annonce le mode avion au serveur : sans ca il continuerait a faire sonner
function TellAirplane()
    net.Start("SunsetPhone:Action")
        net.WriteUInt(SunsetPhone.ACT_AIRPLANE, 8)
        net.WriteString(SunsetPhone.Settings.airplane and "1" or "0")
    net.SendToServer()
end
SunsetPhone.TellAirplane = TellAirplane

local function SendAction(iAction, ...)
    net.Start("SunsetPhone:Action")
        net.WriteUInt(iAction, 8)
        for _, sArg in ipairs({ ... }) do
            net.WriteString(tostring(sArg))
        end
    net.SendToServer()
end

-- =====================================================================
-- Pont commun : actions de la page (gmod.*) et du telephone Lua
--
-- Chaque fonction porte le nom de la fonction gmod.* appelee par le JS : la page
-- DHTML les enregistre telles quelles (EnsurePanel), le telephone Lua
-- (cl_phone_lua.lua) les appelle directement. Le protocole serveur est donc
-- identique dans les deux versions.

SunsetPhone.Bridge = SunsetPhone.Bridge or {}
local Bridge = SunsetPhone.Bridge

function Bridge.Close()
    SunsetPhone:Close()
end

function Bridge.PlaySound(sKey)
    SunsetPhone:PlaySound(tostring(sKey))
end

function Bridge.Sync()
    RequestSync()
end

function Bridge.SmsReact(sId, sKind)
    SendAction(SunsetPhone.ACT_SMS_REACT, tostring(sId), tostring(sKind or ""))
end

function Bridge.SendSMS(sNumber, sText)
    SendAction(SunsetPhone.ACT_SMS, sNumber, sText)
end

function Bridge.AddContact(sNumber, sName)
    SendAction(SunsetPhone.ACT_CONTACT_ADD, sNumber, sName)
end

function Bridge.RemoveContact(sNumber)
    SendAction(SunsetPhone.ACT_CONTACT_DEL, sNumber)
end

function Bridge.Call(sNumber)
    SendAction(SunsetPhone.ACT_CALL, sNumber)
end

function Bridge.Answer()
    SendAction(SunsetPhone.ACT_ANSWER)
end
function Bridge.Hangup()
    SendAction(SunsetPhone.ACT_HANGUP)
end

-- Apps "command" : seule la commande declaree dans le registre est executee
function Bridge.RunApp(sAppId)
    for _, tApp in ipairs(SunsetPhone.Apps) do
        if tApp.id == sAppId and tApp.kind == "command" and isstring(tApp.command) then
            SunsetPhone:Close()
            timer.Simple(0.1, function() RunConsoleCommand(tApp.command) end)
            return
        end
    end
end

function Bridge.SaveSettings(sJson)
    local tData = util.JSONToTable(tostring(sJson))
    if not istable(tData) then return end
    local tNotifs = {}
    if istable(tData.notifs) then
        for sApp, bOn in pairs(tData.notifs) do
            if isstring(sApp) and bOn == false then tNotifs[sApp] = false end
        end
    end
    -- Records des jeux : uniquement des entiers positifs, cles courtes
    local tScores = {}
    if istable(tData.scores) then
        for sGame, iValue in pairs(tData.scores) do
            if isstring(sGame) and #sGame <= 16 and isnumber(iValue) then
                tScores[sGame] = math.Clamp(math.floor(iValue), 0, 10000000)
            end
        end
    end
    SunsetPhone.Settings = {
        wallpaper = isstring(tData.wallpaper) and tData.wallpaper or C.DefaultWallpaper,
        scores    = tScores,
        ringtone  = isstring(tData.ringtone) and tData.ringtone:sub(1, 120) or "",
        ringsecs  = isnumber(tData.ringsecs) and math.Clamp(math.floor(tData.ringsecs), 0, 120) or 0,
        silent    = tData.silent == true,
        sounds    = tData.sounds ~= false,
        blur      = tData.blur ~= false,
        streamer  = tData.streamer == true,
        airplane  = tData.airplane == true,
        notifs    = tNotifs,
    }
    SunsetPhone.Settings.updated = os.time()
    SaveJSON("settings.json", SunsetPhone.Settings)
    TellAirplane()
    SendPrefs()
end

-- La page demande le clavier quand elle en a besoin (champ de texte, jeu) ;
-- le reste du temps il reste au jeu : touche « parler », deplacements
function Bridge.Keyboard(bWant)
    SunsetPhone:WantKeyboard(bWant == true or bWant == "true")
end
function Bridge.CallOpt(sWhat, sOn)
    SendAction(SunsetPhone.ACT_CALL_OPT, tostring(sWhat), tostring(sOn))
end

function Bridge.SaveNotes(sJson)
    local tData = util.JSONToTable(tostring(sJson))
    if not istable(tData) then return end
    SunsetPhone.Notes = tData
    SaveJSON("notes.json", tData)
end

-- App Services : branche sur l'addon 911 (net "services_request")
function Bridge.ServiceCall(sGroup, sMessage)
    sGroup = tostring(sGroup)
    local tService = istable(CONFIG_SERVICES) and istable(CONFIG_SERVICES.Settings) and CONFIG_SERVICES.Settings[sGroup]
    if not tService or util.NetworkStringToID("services_request") == 0 then
        SunsetPhone:LocalNotify("services", "Services", "Service indisponible.")
        return
    end
    net.Start("services_request")
        net.WriteVector(LocalPlayer():GetPos())
        net.WriteString(sGroup)
        net.WriteString(string.sub(tostring(sMessage or ""), 1, 80))
        net.WriteString(tService.icon or "")
    net.SendToServer()
end

function Bridge.CopyText(sText)
    SetClipboardText(tostring(sText))
end

-- Lampe torche du joueur (meme commande que la touche F)
function Bridge.Flashlight()
    RunConsoleCommand("impulse", "100")
end

-- Numeros bloques
function Bridge.Block(sNumber, sOn)
    SendAction(SunsetPhone.ACT_BLOCK, sNumber, sOn)
end

-- Application X
function Bridge.XProfile(sHandle, sName, sPhotoId)
    SendAction(SunsetPhone.ACT_X_PROFILE, sHandle, sName, sPhotoId or "0")
end
function Bridge.XFeed(sView, sParam)
    SendAction(SunsetPhone.ACT_X_FEED, sView, sParam or "")
end
function Bridge.XPost(sText, sPhotoId, sReplyTo)
    SendAction(SunsetPhone.ACT_X_POST, sText, sPhotoId or "0", sReplyTo or "0")
end
function Bridge.XAction(sKind, sValue)
    SendAction(SunsetPhone.ACT_X_ACTION, sKind, sValue)
end
function Bridge.XThread(sId)
    SendAction(SunsetPhone.ACT_X_THREAD, sId)
end
function Bridge.XMod(sKind, sId)
    SendAction(SunsetPhone.ACT_X_MOD, sKind, sId)
end

-- Application Snap
function Bridge.SnapProfile(sHandle, sName, sPhotoId)
    SendAction(SunsetPhone.ACT_SNAP_PROFILE, sHandle, sName, sPhotoId or "0")
end
function Bridge.SnapList()
    SendAction(SunsetPhone.ACT_SNAP_LIST)
end
function Bridge.SnapFriend(sKind, sValue)
    SendAction(SunsetPhone.ACT_SNAP_FRIEND, sKind, sValue)
end
function Bridge.SnapSend(sKind, sTargets, sText)
    SendAction(SunsetPhone.ACT_SNAP_SEND, sKind, sTargets or "", sText or "")
end
function Bridge.SnapOpen(sId)
    SendAction(SunsetPhone.ACT_SNAP_OPEN, sId)
end
function Bridge.SnapChat(sTarget)
    SendAction(SunsetPhone.ACT_SNAP_CHAT, sTarget)
end

-- Application Printers
function Bridge.Printers()
    SendAction(SunsetPhone.ACT_PRINTERS)
end

-- Avis de recherche, securite, annonces, famille
function Bridge.Wanted()
    SendAction(SunsetPhone.ACT_WANTED)
end
function Bridge.Security()
    SendAction(SunsetPhone.ACT_SECURITY)
end
function Bridge.Ads(sCat, sQuery)
    SendAction(SunsetPhone.ACT_ADS, sCat or "", sQuery or "")
end
function Bridge.AdPost(sTitle, sText, sPrice, sCat, sPhoto)
    SendAction(SunsetPhone.ACT_AD_POST, sTitle, sText, sPrice, sCat, sPhoto or "0")
end
function Bridge.AdDelete(sId)
    SendAction(SunsetPhone.ACT_AD_DEL, sId)
end
function Bridge.Family()
    SendAction(SunsetPhone.ACT_FAMILY)
end
function Bridge.FamChat(sText)
    SendAction(SunsetPhone.ACT_FAM_CHAT, sText)
end

-- Boutique
function Bridge.Gov()
    SendAction(SunsetPhone.ACT_GOV)
end
function Bridge.GovRun()
    SendAction(SunsetPhone.ACT_GOV_RUN)
end
-- Darknet
function Bridge.Dark(sCat, sQuery)
    SendAction(SunsetPhone.ACT_DARK, sCat or "", sQuery or "")
end
function Bridge.DarkHandle(sHandle)
    SendAction(SunsetPhone.ACT_DARK_HANDLE, sHandle)
end
function Bridge.DarkPost(sTitle, sText, sPrice, sCat, sPhoto)
    SendAction(SunsetPhone.ACT_DARK_POST, sTitle, sText, sPrice, sCat, sPhoto or "0")
end
function Bridge.DarkDelete(sId)
    SendAction(SunsetPhone.ACT_DARK_DEL, sId)
end
function Bridge.DarkContact(sId)
    SendAction(SunsetPhone.ACT_DARK_MSG, sId)
end
function Bridge.GovVote(sIndex)
    SendAction(SunsetPhone.ACT_GOV_VOTE, sIndex)
end
function Bridge.Marley()
    SendAction(SunsetPhone.ACT_MARLEY)
end
function Bridge.MarleyAdopt(sName, sBreed)
    SendAction(SunsetPhone.ACT_MARLEY_ADOPT, sName, sBreed or "")
end
function Bridge.MarleyAct(sWhat, sArg)
    SendAction(SunsetPhone.ACT_MARLEY_ACT, sWhat, sArg or "")
end
function Bridge.Police()
    SendAction(SunsetPhone.ACT_POLICE)
end
function Bridge.PoliceFile(sId)
    SendAction(SunsetPhone.ACT_POLICE_FILE, sId)
end
function Bridge.Store()
    SendAction(SunsetPhone.ACT_STORE)
end
function Bridge.StoreBuy(sId, sArg)
    SendAction(SunsetPhone.ACT_STORE_BUY, sId, sArg or "")
end
function Bridge.StoreAdmin(sWhat, sId, sType, sName, sFile, sPrice, sSecs)
    SendAction(SunsetPhone.ACT_STORE_ADMIN, sWhat, sId, sType, sName, sFile, sPrice, sSecs or "0")
end
-- Ecouter une sonnerie avant de la choisir (purement local)
function Bridge.PlayRing(sPath)
    sPath = tostring(sPath or "")
    if sPath == "" then sPath = C.Sounds.ring end
    if sPath:find("%.%.") then return end
    surface.PlaySound(sPath)
end
-- Prise de vue reservee a Snap : la photo ne va pas dans la pellicule
function Bridge.SnapCamera(sSelfie)
    SunsetPhone:EnterCamera("snap", sSelfie)
end

-- Camera / Photos
function Bridge.Camera(sSelfie)
    SunsetPhone:EnterCamera(nil, sSelfie)
end
function Bridge.LoadPhotos()
    SendAction(SunsetPhone.ACT_PHOTOS)
end
function Bridge.DeletePhoto(sId)
    local iId = tonumber(sId)
    if iId and SunsetPhone:HasPhoto(iId) then file.Delete(SunsetPhone:PhotoPath(iId)) end
    SendAction(SunsetPhone.ACT_PHOTO_DEL, sId)
end
-- Carte de visite et AirDrop
function Bridge.SetCard(sName, sPhotoId)
    SendAction(SunsetPhone.ACT_CARD, sName, sPhotoId or "0")
end
function Bridge.AirdropNear()
    SendAction(SunsetPhone.ACT_AIRDROP_NEAR)
end
function Bridge.AirdropSend(sSteamID, sKind, sValue)
    SendAction(SunsetPhone.ACT_AIRDROP_SEND, sSteamID, sKind, sValue or "")
end
function Bridge.AirdropAnswer(sId, sAccept)
    SendAction(SunsetPhone.ACT_AIRDROP_ANS, sId, sAccept)
end

-- sIds : un ou plusieurs identifiants separes par des virgules (la page groupe
-- ses demandes, le serveur n'en accepte qu'une par 0,05 s)
function Bridge.PhotoUrl(sIds, sForce)
    local bForce = (sForce == true or sForce == "1" or sForce == "true")
    local tWanted = {}
    for sId in tostring(sIds or ""):gmatch("%d+") do
        local iId = tonumber(sId)
        if iId then
            -- Deja en cache : pas besoin de deranger le serveur (sauf si la
            -- page dit que l'image n'a pas pu etre chargee)
            if not bForce and SunsetPhone:HasPhoto(iId) then
                SunsetPhone:Push("photoUrl", { id = iId, url = SunsetPhone:PhotoLocalUrl(iId) })
            else
                tWanted[#tWanted + 1] = tostring(iId)
            end
        end
        if #tWanted >= 10 then break end
    end
    if #tWanted == 0 then return end
    SendAction(SunsetPhone.ACT_PHOTO_URL, table.concat(tWanted, ","), bForce and "1" or "0")
end

-- =====================================================================
-- Panneau

function SunsetPhone:EnsurePanel()
    if IsValid(self.vHTML) then return end
    -- 32 bits : telephone Lua, jamais de page DHTML
    if self:UseLuaPhone() then return end

    local iWidth, iHeight = self:GetScreenSize()

    -- Support plein ecran, transparent, sans aucune entree : il ne gene rien
    local vHolder = vgui.Create("DPanel")
    vHolder:SetSize(ScrW(), ScrH())
    vHolder:SetPos(0, 0)
    vHolder:SetMouseInputEnabled(false)
    vHolder:SetKeyboardInputEnabled(false)
    vHolder:SetZPos(32700)
    function vHolder:Paint() end
    self.vHolder = vHolder

    local vHTML = vgui.Create("DHTML", vHolder)
    vHTML:SetSize(iWidth, iHeight)
    vHTML:SetPos(self:GetScreenX(), ScrH() + 8)
    vHTML:SetMouseInputEnabled(false)
    vHTML:SetKeyboardInputEnabled(false)
    vHTML:SetAllowLua(false)
    self.vHTML = vHTML
    self.fY = ScrH() + 8
    self.bReady = false
    self.bSleeping = false -- SUNSET PERF 24/09/2026 : nouveau panneau = visible, page active

    function vHTML:ConsoleMessage(sMessage)
        if C.Debug then print("[SunsetPhone JS] " .. tostring(sMessage)) end
    end

    vHTML:AddFunction("gmod", "Ready", function()
        SunsetPhone.bReady = true
        SunsetPhone:Push("init", SunsetPhone:GetInitData())
        if SunsetPhone:IsOpen() then
            SunsetPhone:JS("window.SP&&SP.open();")
            RequestSync()
        end
    end)

    -- Toutes les autres fonctions gmod.* : le pont commun (voir plus haut)
    for sName, fcBridge in pairs(Bridge) do
        vHTML:AddFunction("gmod", sName, fcBridge)
    end

    vHTML:SetHTML(self:BuildHTML())
end

function SunsetPhone:Open()
    if self:IsOpen() then return end
    local pPlayer = LocalPlayer()
    if not IsValid(pPlayer) or not pPlayer:Alive() then return end

    -- Ouvrir l'ecran quitte le mode photo (sinon le telephone resterait cache)
    self.bCameraMode = false

    if C.RequireWeapon then
        local eWeapon = pPlayer:GetWeapon(C.WeaponClass)
        if not IsValid(eWeapon) then
            notification.AddLegacy("Vous n'avez pas de téléphone.", NOTIFY_ERROR, 4) -- DarkRP.notify n'existe que cote serveur
            return
        end
        if pPlayer:GetActiveWeapon() ~= eWeapon then
            -- On sort d'abord le telephone (les autres le voient), puis on ouvre l'ecran
            input.SelectWeapon(eWeapon)
            self.iSelectTries = (self.iSelectTries or 0) + 1
            if self.iSelectTries <= 4 then
                timer.Simple(0.25, function() SunsetPhone:Open() end)
            else
                self.iSelectTries = 0
            end
            return
        end
    end
    self.iSelectTries = 0

    -- 32 bits : telephone Lua (cl_phone_lua.lua), aucune page DHTML
    local bLua = self:UseLuaPhone()
    if bLua then
        if IsValid(self.vHTML) then self:DestroyPanel() end
        if not self.LuaPhone.Ensure() then return end
    else
        self:EnsurePanel()
        self:SetSleeping(false) -- SUNSET PERF 24/09/2026 : reveil de la page avant l'ouverture
    end

    local iWidth, iHeight = self:GetScreenSize()

    -- Popup plein ecran transparent : clic en dehors du telephone = fermer
    local vFrame = vgui.Create("DPanel")
    vFrame:SetSize(ScrW(), ScrH())
    vFrame:SetPos(0, 0)
    vFrame:SetZPos(32767)
    vFrame:MakePopup()
    vFrame:SetKeyboardInputEnabled(false) -- le clavier reste au jeu
    function vFrame:Paint() end
    function vFrame:OnMousePressed() SunsetPhone:Close() end
    function vFrame:OnKeyCodePressed(iKey)
        if iKey == KEY_ESCAPE then SunsetPhone:Close() end
    end
    function vFrame:Think()
        local pLocal = LocalPlayer()
        if not IsValid(pLocal) or not pLocal:Alive() then SunsetPhone:Close() return end
        if C.RequireWeapon and not SunsetPhone:IsDeployed() then SunsetPhone:Close() end
    end
    self.vFrame = vFrame
    -- Avertissement "menu 32 bits" (kit SunsetUI), téléphone Lua seulement
    if self:UseLuaPhone() and SunsetUI and SunsetUI.Notice32 then SunsetUI.Notice32(vFrame) end

    -- Telephone Lua : il passe dans le popup, recoit les donnees d'init et la
    -- synchro (ce que fait la page sur Ready / open)
    if bLua then
        self.LuaPhone.Attach(vFrame)
        self.LuaPhone.OnOpen()
        RequestSync()
        return
    end

    -- Le DHTML devient un popup cliquable, avec le clavier (zones de texte)
    self.vHTML:SetParent(vFrame)
    self.vHTML:SetSize(iWidth, iHeight)
    self.vHTML:SetPos(self:GetScreenX(), math.Round(self.fY or ScrH()))
    self.vHTML:SetMouseInputEnabled(true)
    self.vHTML:MakePopup()
    -- Le clavier ne va a la page que si elle l'a demande (gmod.Keyboard) : sinon
    -- la touche « parler » et les deplacements restent au jeu, telephone en main
    self.vHTML:SetKeyboardInputEnabled(self.bWantKeyboard == true)

    if self.bReady then
        self:JS("window.SP&&SP.open();")
        RequestSync()
    end
end

function SunsetPhone:Close()
    if not self:IsOpen() then return end

    self:JS("window.SP&&SP.close();")

    -- Telephone Lua : retour sur son support, sans entree (il glisse vers le bas)
    local tLua = self.LuaPhone
    if tLua and (self:UseLuaPhone() or IsValid(tLua.vPhone)) then
        tLua.Detach()
        self.bWantKeyboard = false
    end

    -- Plus aucune entree : le curseur disparait, la page reste affichee (glisse vers le bas)
    if IsValid(self.vHTML) then
        self.vHTML:SetMouseInputEnabled(false)
        self.vHTML:SetKeyboardInputEnabled(false)
        self.vHTML:KillFocus()
        self.bWantKeyboard = false
        if IsValid(self.vHolder) then
            self.vHTML:SetParent(self.vHolder)
            self.vHTML:SetPos(self:GetScreenX(), math.Round(self.fY or ScrH()))
        end
    end

    local vFrame = self.vFrame
    self.vFrame = nil
    if IsValid(vFrame) then vFrame:Remove() end
end

function SunsetPhone:Toggle()
    if self:IsOpen() then self:Close() else self:Open() end
end

-- Detruit la page (recreee a la prochaine ouverture)
function SunsetPhone:DestroyPanel()
    if IsValid(self.vHolder) then self.vHolder:Remove() end
    self.vHolder = nil
    self.vHTML = nil
    self.fY = nil
    self.bReady = false
    self.bSleeping = false -- SUNSET PERF 24/09/2026 : le panneau sera recree
end

-- Recree tout si la resolution change
hook.Add("OnScreenSizeChanged", "SunsetPhone:Resize", function()
    SunsetPhone:ExitCamera(false)
    SunsetPhone:Close()
    SunsetPhone:DestroyPanel()
    if SunsetPhone.LuaPhone and SunsetPhone.LuaPhone.Destroy then SunsetPhone.LuaPhone.Destroy() end
end)

-- Pre-creation du panneau apres la connexion : premiere ouverture instantanee
hook.Add("InitPostEntity", "SunsetPhone:Precreate", function()
    timer.Simple(8, function() SunsetPhone:EnsurePanel() end)
end)

-- =====================================================================
-- Mode photo : le telephone disparait, un viseur s'affiche en plein ecran
--
-- Le joueur garde la souris pour viser (aucun curseur, aucun popup) :
--   clic gauche  -> photo, puis retour automatique a l'app Photos
--   clic droit   -> retour au telephone sans photo
-- Les deux clics passent par le SWEP (weapon_sunset_iphone).

-- sMode = nil (pellicule), "snap" (la photo part dans l'app Snap)
-- bSelfie = la camera se place devant le joueur, bras tendu
function SunsetPhone:EnterCamera(sMode, bSelfie)
    if self.bCameraMode then return end
    if not self:IsDeployed() then
        self:LocalNotify("camera", "Caméra", "Sortez votre téléphone.")
        return
    end
    self.bCameraMode = true
    self.sCameraMode = sMode
    self.bSelfie = bSelfie == true or bSelfie == "1"
    self.fZoom = 1
    self.fNextSelfie = 0
    self.fCameraSince = CurTime()
    self:Close()
end

-- La touche de rechargement est maintenue plusieurs ticks : sans ce delai,
-- le mode selfie s'activait et se coupait dans la foulee.
function SunsetPhone:ToggleSelfie()
    if not self.bCameraMode then return end
    if (self.fNextSelfie or 0) > CurTime() then return end
    self.fNextSelfie = CurTime() + 0.35
    self.bSelfie = not self.bSelfie
end

-- Zoom de l'appareil photo (molette)
function SunsetPhone:Zoom(iDir)
    if not self.bCameraMode then return end
    local fStep = (C.ZoomStep or 0.15) * iDir
    self.fZoom = math.Clamp((self.fZoom or 1) + fStep, C.ZoomMin or 1, C.ZoomMax or 3.2)
end

function SunsetPhone:ExitCamera(bOpenApp)
    if not self.bCameraMode then return end
    local sMode = self.sCameraMode
    self.bCameraMode = false
    self.sCameraMode = nil
    self.bSelfie = false

    if bOpenApp and self:IsDeployed() then
        self:Open()
        local sApp = (sMode == "snap") and "snap" or "photos"
        if self:UseLuaPhone() then
            self:Push("openApp", { app = sApp })
        else
            self:JS(("window.SP&&SP.openApp&&SP.openApp({app:'%s'});"):format(sApp))
        end
    end
end

-- Capture : le HUD et le telephone ne sont pas dessines sur la frame capturee
function SunsetPhone:TakePhoto()
    if self.bCapturing then return end
    if (self.iNextPhoto or 0) > CurTime() then return end
    self.iNextPhoto = CurTime() + (C.PhotoCooldown or 4)
    self.bCapturing = true

    local vHUD = GetHUDPanel and GetHUDPanel() or nil
    local bHUDVisible = IsValid(vHUD) and vHUD:IsVisible()
    if bHUDVisible then vHUD:SetVisible(false) end

    local function Restore()
        if bHUDVisible and IsValid(vHUD) then vHUD:SetVisible(true) end
        SunsetPhone.bCapturing = false
    end

    -- On laisse passer une frame complete sans HUD avant de lire l'image
    local iSkip = 1
    hook.Add("PostRender", "SunsetPhone:Capture", function()
        if iSkip > 0 then iSkip = iSkip - 1 return end
        hook.Remove("PostRender", "SunsetPhone:Capture")

        local bOk, sData = pcall(render.Capture, {
            format  = "jpeg",
            quality = math.Clamp(C.PhotoQuality or 80, 1, 100),
            x = 0, y = 0,
            w = ScrW(), h = ScrH(),
            alpha = false,
        })

        Restore()

        if bOk and isstring(sData) and #sData > 0 then
            SunsetPhone.fFlash = CurTime()
            SunsetPhone:PlaySound("tap")

            local bSnap = SunsetPhone.sCameraMode == "snap"
            if bSnap then
                -- on previent le serveur que la capture qui arrive est un snap
                SendAction(SunsetPhone.ACT_SNAP_SEND, "prepare", "", "")
                timer.Simple(0.15, function() SunsetPhone:SendPhoto(sData) end)
            else
                SunsetPhone:SendPhoto(sData)
            end

            SunsetPhone:ExitCamera(true)
            SunsetPhone:Push(bSnap and "snapCapturing" or "uploading", { on = true })
        else
            SunsetPhone:LocalNotify("camera", "Photo", "La capture a échoué.")
            print("[SunsetPhone] render.Capture a echoue : " .. tostring(sData))
        end
    end)

    -- Filet de securite : si PostRender ne se declenche pas, on remet tout en place
    timer.Simple(1, function()
        if SunsetPhone.bCapturing then
            hook.Remove("PostRender", "SunsetPhone:Capture")
            Restore()
        end
    end)
end

function SunsetPhone:SendPhoto(sData)
    local iChunk = C.PhotoChunk or 30000
    local iTotal = math.ceil(#sData / iChunk)
    local iIndex = 0

    timer.Create("SunsetPhone:PhotoSend", C.PhotoChunkDelay or 0.04, iTotal, function()
        iIndex = iIndex + 1
        local sPart = string.sub(sData, (iIndex - 1) * iChunk + 1, iIndex * iChunk)
        net.Start("SunsetPhone:Photo")
            net.WriteUInt(iIndex, 16)
            net.WriteUInt(iTotal, 16)
            net.WriteUInt(#sPart, 16)
            net.WriteData(sPart, #sPart)
        net.SendToServer()
    end)
end

-- Rien du HUD standard pendant la capture
hook.Add("HUDShouldDraw", "SunsetPhone:Capture", function()
    if SunsetPhone.bCapturing then return false end
end)

local vCamMins, vCamMaxs = Vector(-4, -4, -4), Vector(4, 4, 4)

-- Selfie : la vue part devant le joueur et le regarde. Le modele du joueur doit
-- donc etre dessine, sinon on photographierait le vide.
hook.Add("CalcView", "SunsetPhone:Selfie", function(pPlayer, vOrigin, aAngles, iFov)
    if not SunsetPhone.bCameraMode then return end

    local fZoom = SunsetPhone.fZoom or 1

    -- Vue normale : seul le zoom change
    if not SunsetPhone.bSelfie then
        if fZoom <= 1.001 then return end
        return { origin = vOrigin, angles = aAngles, fov = iFov / fZoom, drawviewer = false }
    end

    local vEyes = pPlayer:EyePos()
    local aEye = aAngles or pPlayer:EyeAngles()
    local iDist = C.SelfieDistance or 55

    -- On evite de traverser un mur : la camera s'arrete avant
    local tTrace = util.TraceHull({
        start  = vEyes,
        endpos = vEyes + aEye:Forward() * iDist + aEye:Up() * (C.SelfieHeight or 4),
        mins   = vCamMins,
        maxs   = vCamMaxs,
        filter = pPlayer,
    })

    local vPos = tTrace.HitPos - aEye:Forward() * 4
    return {
        origin = vPos,
        angles = (vEyes - vPos):Angle(),
        fov    = iFov / fZoom,
        drawviewer = true,
    }
end)

-- La molette zoome au lieu de changer d'arme, et les touches de slot sont
-- neutralisees pour ne pas ranger le telephone par accident.
hook.Add("PlayerBindPress", "SunsetPhone:CameraKeys", function(pPlayer, sBind, bPressed)
    if not SunsetPhone.bCameraMode then return end
    if not bPressed then return end

    if sBind == "invnext" then SunsetPhone:Zoom(1) return true end
    if sBind == "invprev" then SunsetPhone:Zoom(-1) return true end
    if sBind:sub(1, 4) == "slot" then return true end
end)

hook.Add("ShouldDrawLocalPlayer", "SunsetPhone:Selfie", function()
    if SunsetPhone.bCameraMode and SunsetPhone.bSelfie then return true end
end)

-- ---------------------------------------------------------------------
-- Viseur

surface.CreateFont("SunsetPhone_CamTitle", { font = "Roboto", size = math.max(15, ScreenScale(6)), weight = 800, extended = true })
surface.CreateFont("SunsetPhone_CamHint",  { font = "Roboto", size = math.max(13, ScreenScale(4.8)), weight = 600, extended = true })

local function DrawCorners(x, y, w, h, iLen, iThick, cColor)
    surface.SetDrawColor(cColor)
    -- haut gauche
    surface.DrawRect(x, y, iLen, iThick)
    surface.DrawRect(x, y, iThick, iLen)
    -- haut droit
    surface.DrawRect(x + w - iLen, y, iLen, iThick)
    surface.DrawRect(x + w - iThick, y, iThick, iLen)
    -- bas gauche
    surface.DrawRect(x, y + h - iThick, iLen, iThick)
    surface.DrawRect(x, y + h - iLen, iThick, iLen)
    -- bas droit
    surface.DrawRect(x + w - iLen, y + h - iThick, iLen, iThick)
    surface.DrawRect(x + w - iThick, y + h - iLen, iThick, iLen)
end

local tPoly, iPolyX, iPolyY, iPolyR -- disque du declencheur, refait si sa place ou sa taille change

hook.Add("HUDPaint", "SunsetPhone:Camera", function()
    if SunsetPhone.bCapturing then return end

    if SunsetPhone.bCameraMode then
        local iW, iH = ScrW(), ScrH()
        local iMargin = math.floor(iH * 0.06)
        local fAlpha = math.Clamp((CurTime() - (SunsetPhone.fCameraSince or 0)) * 6, 0, 1)
        local iA = math.floor(255 * fAlpha)

        -- Cadre du viseur
        DrawCorners(iMargin, iMargin, iW - iMargin * 2, iH - iMargin * 2,
            math.floor(iH * 0.05), math.max(2, math.floor(iH * 0.004)), Color(255, 255, 255, math.floor(iA * 0.85)))

        draw.SimpleText("MODE PHOTO", "SunsetPhone_CamTitle", iW * 0.5, iMargin * 0.55,
            Color(255, 255, 255, iA), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        -- Declencheur : anneau + disque, il se retrecit quand on ne peut pas encore tirer
        local iCX, iCY = iW * 0.5, iH - iMargin * 1.5
        local iRing = math.floor(iH * 0.045)
        local bReady = (SunsetPhone.iNextPhoto or 0) <= CurTime()
        local iInner = math.floor(iRing * (bReady and 0.78 or 0.55))

        surface.DrawCircle(iCX, iCY, iRing, 255, 255, 255, iA)
        surface.DrawCircle(iCX, iCY, iRing - 1, 255, 255, 255, iA)
        surface.DrawCircle(iCX, iCY, iRing - 2, 255, 255, 255, math.floor(iA * 0.7))

        if iPolyX ~= iCX or iPolyY ~= iCY or iPolyR ~= iInner then
            iPolyX, iPolyY, iPolyR = iCX, iCY, iInner
            local iSteps = 32
            tPoly = {}
            for i = 0, iSteps do
                local fA = math.rad((i / iSteps) * 360)
                tPoly[#tPoly + 1] = { x = iCX + math.cos(fA) * iInner, y = iCY + math.sin(fA) * iInner }
            end
        end
        draw.NoTexture()
        surface.SetDrawColor(255, 255, 255, bReady and iA or math.floor(iA * 0.45))
        surface.DrawPoly(tPoly)

        draw.SimpleText("Clic gauche : photographier", "SunsetPhone_CamHint", iCX, iCY - iRing - math.floor(iH * 0.035),
            Color(255, 255, 255, iA), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Recharger : " .. (SunsetPhone.bSelfie and "vue normale" or "selfie") .. "   ·   Molette : zoom   ·   Clic droit : retour",
            "SunsetPhone_CamHint", iCX, iCY - iRing - math.floor(iH * 0.013),
            Color(220, 220, 230, math.floor(iA * 0.8)), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        local sMode = SunsetPhone.bSelfie and "SELFIE" or ""
        local fZoom = SunsetPhone.fZoom or 1
        if fZoom > 1.001 then
            sMode = (sMode ~= "" and (sMode .. "  ·  ") or "") .. ("x%.1f"):format(fZoom)
        end
        if sMode ~= "" then
            draw.SimpleText(sMode, "SunsetPhone_CamHint", iW * 0.5, iMargin * 0.55 + math.floor(iH * 0.03),
                Color(255, 200, 80, iA), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    -- Flash de prise de vue
    local fFlash = SunsetPhone.fFlash or 0
    if fFlash > 0 then
        local fDelta = CurTime() - fFlash
        if fDelta > 0.35 then
            SunsetPhone.fFlash = 0
        else
            surface.SetDrawColor(255, 255, 255, math.floor(255 * (1 - fDelta / 0.35)))
            surface.DrawRect(0, 0, ScrW(), ScrH())
        end
    end
end)

-- =====================================================================
-- Reception des donnees serveur

-- Toast HUD seulement quand le telephone n'est pas visible (range)
local function ShouldToast()
    return not SunsetPhone:IsOpen() and not SunsetPhone:IsDeployed()
end

-- L'app a-t-elle le droit de notifier ? (mode avion et reglage par application)
function SunsetPhone:NotifyAllowed(sApp)
    local tSettings = self.Settings
    if tSettings.airplane then return false end
    return (tSettings.notifs or {})[tostring(sApp or "")] ~= false
end

-- Notification locale (banniere JS + toast HUD si le telephone est range)
function SunsetPhone:LocalNotify(sApp, sTitle, sText)
    self:EnsurePanel()
    self:Push("notify", { app = sApp, title = sTitle, text = sText })
    if ShouldToast() then
        self:Toast(sApp, sTitle, sText)
    end
end

local tHandlers = {}

-- (definie plus bas, utilisee des la synchronisation)
local ResolveAvatarSync

tHandlers[SunsetPhone.DATA_SYNC] = function(tData)
    for _, tContact in ipairs(tData.contacts or {}) do
        ResolveAvatarSync(tContact)
    end
    tData.directory = SunsetPhone:GetDirectory()
    tData.me = { name = LocalPlayer():Nick(), number = tData.number or LocalPlayer():GetNWString("SunsetPhoneNumber", "") }
    -- Un appel deja en cours (reconnexion, premiere ouverture) alimente le bandeau HUD
    if istable(tData.call) and tData.call.state and tData.call.state ~= "ended" then
        SunsetPhone.Call = {
            state   = tData.call.state,
            name    = tData.call.name or SunsetPhone:ShowNumber(tData.call.number),
            started = CurTime() - (tonumber(tData.call.duration) or 0),
        }
    end
    SunsetPhone:Push("sync", tData)
end

tHandlers[SunsetPhone.DATA_SMS] = function(tData)
    SunsetPhone:Push("sms", tData)
    local sMine = LocalPlayer():GetNWString("SunsetPhoneNumber", "")
    if tData.msg and tData.msg.from ~= sMine and SunsetPhone:NotifyAllowed("sms") then
        SunsetPhone:PlaySound("sms")
        if ShouldToast() then
            SunsetPhone:Toast("sms", tData.name or SunsetPhone:ShowNumber(tData.other), tData.msg.text)
        end
    end
end

tHandlers[SunsetPhone.DATA_CALL] = function(tData)
    SunsetPhone:Push("call", tData)
    local sState = tData.state

    -- Garde pour le bandeau HUD : l'appel reste visible telephone rangé
    if not sState or sState == "ended" then
        SunsetPhone.Call = nil
    else
        SunsetPhone.Call = {
            state   = sState,
            name    = tData.name or SunsetPhone:ShowNumber(tData.number),
            started = CurTime() - (tonumber(tData.duration) or 0),
        }
    end
    if sState == "incoming" then
        SunsetPhone:StartLoop("ring")
        if ShouldToast() then
            SunsetPhone:Toast("phone", "Appel entrant", (tData.name or SunsetPhone:ShowNumber(tData.number)) .. " vous appelle", 8)
        end
    elseif sState == "outgoing" then
        SunsetPhone:StartLoop("dial")
    else
        SunsetPhone:StopLoop()
    end
end

tHandlers[SunsetPhone.DATA_NOTIFY] = function(tData)
    if not SunsetPhone:NotifyAllowed(tData.app) then return end
    SunsetPhone:Push("notify", tData)
    -- Le son part que le telephone soit sorti ou range : surface.PlaySound est
    -- en 2D et ne depend pas de l'arme en main.
    SunsetPhone:PlaySound("sms")
    if ShouldToast() then
        SunsetPhone:Toast(tData.app, tData.title, tData.text)
    end
end

-- Avatars : meme cache disque que les photos, cle "av<numero>"
local function ResolveAvatar(tEntry, sKey)
    if not istable(tEntry) or not isstring(tEntry.url) or tEntry.url == "" then return end
    local sShow, sRemote = SunsetPhone:ResolvePhoto(sKey, tEntry.url)
    tEntry.url = sShow
    tEntry.remote = sRemote
end

tHandlers[SunsetPhone.DATA_CONTACTS] = function(tData)
    for _, tContact in ipairs(tData.contacts or {}) do
        ResolveAvatar(tContact, "av" .. tostring(tContact.number))
    end
    SunsetPhone:Push("contacts", tData)
end

ResolveAvatarSync = function(tContact)
    ResolveAvatar(tContact, "av" .. tostring(tContact.number))
end

tHandlers[SunsetPhone.DATA_CARD] = function(tData)
    if istable(tData.card) and tData.card.photo and tData.card.photo ~= 0 then
        ResolveAvatar(tData.card, tData.card.photo)
    end
    SunsetPhone:Push("card", tData)
end

tHandlers[SunsetPhone.DATA_PREFS] = function(tData)
    local tRemote = util.JSONToTable(tostring(tData.settings or ""))
    if not istable(tRemote) then return end

    local iRemote = tonumber(tData.updated) or 0
    local iLocal = tonumber(SunsetPhone.Settings.updated) or 0
    if iRemote <= iLocal then return end   -- le telephone en main est plus a jour

    -- Les notes ne voyagent pas : trop lourdes pour le reseau du jeu
    tRemote.updated = iRemote
    SunsetPhone.Settings = tRemote
    SaveJSON("settings.json", SunsetPhone.Settings)
    SunsetPhone:Push("prefs", { settings = SunsetPhone.Settings })
end

tHandlers[SunsetPhone.DATA_SMS_REACT] = function(tData)
    SunsetPhone:Push("smsReact", tData)
end

tHandlers[SunsetPhone.DATA_BLOCKED] = function(tData)
    SunsetPhone:Push("blocked", tData)
end

tHandlers[SunsetPhone.DATA_X] = function(tData)
    SunsetPhone:Push("x", tData)
end

tHandlers[SunsetPhone.DATA_SNAP] = function(tData)
    SunsetPhone:Push("snap", tData)
end

tHandlers[SunsetPhone.DATA_PRINTERS] = function(tData)
    SunsetPhone:Push("printers", tData)
end

tHandlers[SunsetPhone.DATA_WANTED] = function(tData)
    SunsetPhone:Push("wanted", tData)
end

tHandlers[SunsetPhone.DATA_SECURITY] = function(tData)
    SunsetPhone:Push("security", tData)
end

tHandlers[SunsetPhone.DATA_ADS] = function(tData)
    SunsetPhone:Push("ads", tData)
end

tHandlers[SunsetPhone.DATA_FAMILY] = function(tData)
    SunsetPhone:Push("family", tData)
end

tHandlers[SunsetPhone.DATA_FAM_MSG] = function(tData)
    SunsetPhone:Push("fammsg", tData)
end

tHandlers[SunsetPhone.DATA_STORE] = function(tData)
    SunsetPhone:Push("store", tData)
end

tHandlers[SunsetPhone.DATA_GOV] = function(tData)
    SunsetPhone:Push("gov", tData)
end

tHandlers[SunsetPhone.DATA_POLICE] = function(tData)
    SunsetPhone:Push("police", tData)
end

tHandlers[SunsetPhone.DATA_POLICE_FILE] = function(tData)
    SunsetPhone:Push("policefile", tData)
end

tHandlers[SunsetPhone.DATA_MARLEY] = function(tData)
    SunsetPhone:Push("marley", tData)
end

tHandlers[SunsetPhone.DATA_DARK] = function(tData)
    SunsetPhone:Push("dark", tData)
end

tHandlers[SunsetPhone.DATA_NEARBY] = function(tData)
    SunsetPhone:Push("nearby", tData)
end

tHandlers[SunsetPhone.DATA_AIRDROP] = function(tData)
    -- Aperçu de ce qu'on nous propose (carte ou photo)
    if istable(tData.payload) then
        local sKey = (tData.kind == "card") and ("av" .. tostring(tData.payload.number)) or tData.payload.id
        ResolveAvatar(tData.payload, sKey)
    end
    SunsetPhone:Push("airdrop", tData)

    if tData.state == "incoming" then
        SunsetPhone:PlaySound("unlock")
        if not SunsetPhone:IsOpen() then
            SunsetPhone:Toast("settings", "AirDrop", (tData.from or "Quelqu'un") .. " vous envoie quelque chose", 8)
        end
    end
end

tHandlers[SunsetPhone.DATA_PHOTO] = function(tData)
    if tData.error then
        SunsetPhone:Push("uploading", { on = false })
        SunsetPhone:LocalNotify("camera", "Photo non enregistrée", tostring(tData.error))
        return
    end
    if not istable(tData.photo) then return end

    local sShow, sRemote = SunsetPhone:ResolvePhoto(tData.photo.id, tData.photo.url)
    tData.photo.remote = sRemote
    tData.photo.url = sShow
    SunsetPhone:Push("photo", tData)
end

tHandlers[SunsetPhone.DATA_PHOTOS] = function(tData)
    for _, tPhoto in ipairs(tData.list or {}) do
        local sShow, sRemote = SunsetPhone:ResolvePhoto(tPhoto.id, tPhoto.url)
        tPhoto.remote = sRemote
        tPhoto.url = sShow
    end
    SunsetPhone:Push("photos", tData)
end

tHandlers[SunsetPhone.DATA_PHOTO_DEL] = function(tData)
    local iId = tonumber(tData.id)
    if iId and SunsetPhone:HasPhoto(iId) then file.Delete(SunsetPhone:PhotoPath(iId)) end
    SunsetPhone:Push("photoDeleted", tData)
end

tHandlers[SunsetPhone.DATA_PHOTO_URL] = function(tData)
    local sShow, sRemote = SunsetPhone:ResolvePhoto(tData.id, tData.url)
    tData.remote = sRemote
    tData.url = sShow
    SunsetPhone:Push("photoUrl", tData)
end

net.Receive("SunsetPhone:Data", function()
    local iType = net.ReadUInt(8)
    local tData = SunsetPhone:ReadTable()
    SunsetPhone:EnsurePanel()
    local fcHandler = tHandlers[iType]
    if fcHandler then fcHandler(tData) end
end)

net.Receive("SunsetPhone:Open", function()
    SunsetPhone:Open()
end)

-- Caler le telephone dans la main (modele vu par les AUTRES joueurs), en jeu :
--   sunsetphone_hand                       affiche les valeurs courantes
--   sunsetphone_hand 3.4 -1.6 0.2          position : avant, gauche, haut
--   sunsetphone_hand 3.4 -1.6 0.2 0 90 0   + angles : pitch, yaw, roll
-- L'effet est immediat (le SWEP relit la config a chaque image). Une fois content,
-- recopier les valeurs dans sh_config.lua (C.WorldModelPos / C.WorldModelAng).
concommand.Add("sunsetphone_hand", function(_, _, tArgs)
    if #tArgs >= 3 then
        C.WorldModelPos = Vector(tonumber(tArgs[1]) or 0, tonumber(tArgs[2]) or 0, tonumber(tArgs[3]) or 0)
    end
    if #tArgs >= 6 then
        C.WorldModelAng = Angle(tonumber(tArgs[4]) or 0, tonumber(tArgs[5]) or 0, tonumber(tArgs[6]) or 0)
    end
    local v, a = C.WorldModelPos or Vector(0, 0, 0), C.WorldModelAng or Angle(0, 0, 0)
    print(("[SunsetPhone] Main : C.WorldModelPos = Vector(%s, %s, %s)   C.WorldModelAng = Angle(%s, %s, %s)"):format(v.x, v.y, v.z, a.p, a.y, a.r))
end)

concommand.Add(C.OpenCommand, function()
    SunsetPhone:Toggle()
end)

if (C.OpenKey or 0) > 0 then
    hook.Add("PlayerButtonDown", "SunsetPhone:OpenKey", function(pPlayer, iButton)
        if not IsFirstTimePredicted() or pPlayer ~= LocalPlayer() then return end
        if iButton ~= C.OpenKey then return end
        if vgui.GetKeyboardFocus() then return end
        SunsetPhone:Toggle()
    end)
end

-- =====================================================================
-- Toasts HUD (quand le telephone est range)

surface.CreateFont("SunsetPhone_ToastTitle", { font = "Roboto", size = math.max(14, ScreenScale(5.2)), weight = 700, extended = true })
surface.CreateFont("SunsetPhone_ToastText",  { font = "Roboto", size = math.max(13, ScreenScale(4.6)), weight = 500, extended = true })

-- Haut des bandeaux du telephone (notifications, appel en cours) : juste sous la
-- barre du HUD, ou sous l'avis de recherche du HUD (opti_sunset_hud) quand le
-- joueur est recherche — ils tombaient au meme endroit et il les cachait.
local function HudTop()
    local iTop = math.floor(ScrH() * 0.075)
    if SHUD and SHUD.GetWantedHUDBottom then
        local bOk, iBottom = pcall(SHUD.GetWantedHUDBottom, SHUD, LocalPlayer())
        if bOk and isnumber(iBottom) and iBottom > 0 then
            iTop = math.max(iTop, math.floor(iBottom + ScrH() * 0.012))
        end
    end
    return iTop
end

local tIconCache = {}
local function GetAppIcon(sApp)
    sApp = tostring(sApp or "settings")
    if tIconCache[sApp] == nil then
        local mIcon = Material("sunseteasy_iphone/apps/" .. sApp .. ".png", "smooth")
        tIconCache[sApp] = (not mIcon:IsError()) and mIcon or false
    end
    return tIconCache[sApp]
end

-- Numero tel qu'on l'affiche a l'ecran (mode streamer = chiffres masques)
function SunsetPhone:ShowNumber(sNumber)
    local sClean = tostring(sNumber or ""):gsub("%D", "")
    if sClean == "" then return "" end
    if self.Settings.streamer then return sClean:sub(1, 2) .. " •• •• •• ••" end
    return self:FormatNumber(sClean)
end

function SunsetPhone:Toast(sApp, sTitle, sText, iDuration)
    table.insert(self.Toasts, 1, {
        app   = sApp,
        title = tostring(sTitle or ""),
        text  = tostring(sText or ""),
        born  = CurTime(),
        die   = CurTime() + (iDuration or 5),
    })
    while #self.Toasts > 4 do table.remove(self.Toasts) end
end

-- SUNSET 13/12/2026 : style « Épuré » (outils communs Sunset.Epure de la lib Sunset) : plus de
-- boîte sombre, l'icône de l'appli, le titre et le texte sans fond. En haut au centre, sous la
-- barre du HUD : Sunset.Epure.Pile range l'appel, ces notifications et les annonces du serveur.
local function ToastCourt(s)
    if utf8.len(s) and utf8.len(s) > 64 then return utf8.sub(s, 1, 62) .. "…" end
    return s
end

hook.Add("HUDPaint", "SunsetPhone:Toasts", function()
    local tToasts = SunsetPhone.Toasts
    if #tToasts == 0 or SunsetPhone.bCameraMode then return end

    local E = Sunset and Sunset.Epure
    if not E then return end

    local iNow = CurTime()
    for i = #tToasts, 1, -1 do
        local tToast = tToasts[i]
        if tToast.die < iNow then
            table.remove(tToasts, i)
        end
    end
    if #tToasts == 0 then return end

    local U = E.U
    local fTitre, fTexte = Sunset:CreateFont("Bold", 16), Sunset:CreateFont("Bold", 15)
    local iIcon, iLigne, iEcart = U(34), U(38), U(8)

    -- un seul bloc centré : toutes les notifications alignées à gauche sur la plus large
    local iW = 0
    for _, tToast in ipairs(tToasts) do
        tToast.court = tToast.court or ToastCourt(tToast.text)
        iW = math.max(iW, (E.Largeur(tToast.title, fTitre)), (E.Largeur(tToast.court, fTexte)))
    end
    local iX = math.floor((ScrW() - (iIcon + U(10) + iW)) / 2)
    local iY = E.Pile("hc", "tel_notifs", 4, #tToasts * iLigne + (#tToasts - 1) * iEcart)

    for _, tToast in ipairs(tToasts) do
        local fAlpha = math.Clamp(math.min(1, (iNow - tToast.born) * 4, (tToast.die - iNow) * 2), 0, 1)

        local mIcon = GetAppIcon(tToast.app)
        if mIcon then
            E.Image(mIcon, iX, iY + (iLigne - iIcon) / 2, iIcon, iIcon, nil, fAlpha)
        else
            E.Trait(iX + iIcon - U(3), iY, iLigne, E.cAmbre, fAlpha)
        end

        local iTextX = iX + iIcon + U(10)
        E.Texte(tToast.title, fTitre, iTextX, iY + U(10), E.cTexte, nil, nil, fAlpha)
        E.Texte(tToast.court, fTexte, iTextX, iY + U(28), E.cGris, nil, nil, fAlpha)

        iY = iY + iLigne + iEcart
    end
end)

-- =====================================================================
-- Appel en cours, affiche en HUD
--
-- Le telephone peut etre rangé (une autre arme en main) pendant un appel : sans
-- ce rappel, plus rien ne dit qu'on est en ligne ni depuis combien de temps.
-- Il s'efface des que l'ecran du telephone est ouvert, qui le montre deja.
-- SUNSET 13/12/2026 : style « Épuré » : trait vert (orange tant que ça sonne),
-- icône, nom et durée, sans fond.

SunsetPhone.iCallHudH = 0 -- l'empilement est fait par Sunset.Epure.Pile

local cAppelActif, cAppelSonne = Color(46, 230, 168), Color(255, 177, 85)

local function CallHudText(tCall)
    if tCall.state == "incoming" then return "Appel entrant" end
    if tCall.state == "outgoing" then return "Appel en cours…" end
    local iSecs = math.max(0, math.floor(CurTime() - (tCall.started or CurTime())))
    return ("%02d:%02d"):format(math.floor(iSecs / 60), iSecs % 60)
end

hook.Add("HUDPaint", "SunsetPhone:CallHud", function()
    local tCall = SunsetPhone.Call
    if not tCall or SunsetPhone.bCameraMode or SunsetPhone:IsOpen() then return end

    local E = Sunset and Sunset.Epure
    if not E then return end

    local U = E.U
    local sName = tostring(tCall.name or "")
    local sTime = CallHudText(tCall)
    local fNom = Sunset:CreateFont("Bold", 17)

    local iH, iIcon = U(26), U(24)
    local iTrait = math.max(3, U(3))
    local iNameW = E.Largeur(sName, fNom)
    local iTimeW = E.Largeur(sTime, fNom)
    local mIcon = GetAppIcon("phone")

    local iW = iTrait + U(10) + (mIcon and (iIcon + U(9)) or 0) + iNameW + U(14) + iTimeW
    local iX = math.floor((ScrW() - iW) / 2)
    local iY = E.Pile("hc", "tel_appel", 3, iH)
    local iCy = iY + iH / 2

    -- Un appel qui sonne clignote doucement, un appel en cours reste stable
    local bActif = tCall.state == "active"
    local cAccent = bActif and cAppelActif or cAppelSonne
    local fA = bActif and 1 or (0.6 + 0.4 * math.abs(math.sin(CurTime() * 2.2)))

    iX = iX + E.Trait(iX, iY, iH, cAccent, fA) + U(10)
    if mIcon then
        E.Image(mIcon, iX, iCy - iIcon / 2, iIcon, iIcon, nil, fA)
        iX = iX + iIcon + U(9)
    end
    E.Texte(sName, fNom, iX, iCy, E.cTexte, nil, nil, fA)
    E.Texte(sTime, fNom, iX + iNameW + U(14), iCy, cAccent, nil, nil, fA)
end)

-- Nettoyage du cache au chargement
SunsetPhone:PurgePhotoCache()

-- =====================================================================
-- Clavier : au jeu par defaut, a la page sur demande
--
-- Un popup VGUI capte tout le clavier : la touche de la voix n'arrivait plus au
-- jeu et il fallait ranger le telephone pour parler. RunConsoleCommand
-- ("+voicerecord") est bloque par GMod, donc on fait l'inverse : le panneau ne
-- prend le clavier que quand la page le demande (champ de texte, jeu).

function SunsetPhone:WantKeyboard(bWant)
    bWant = bWant == true
    local bChanged = self.bWantKeyboard ~= bWant
    self.bWantKeyboard = bWant
    if not self:IsOpen() then return end

    -- Telephone Lua : seul le popup bascule ; le champ actif reprend le focus
    if self:UseLuaPhone() then
        if bChanged and IsValid(self.vFrame) then self.vFrame:SetKeyboardInputEnabled(bWant) end
        -- le telephone est lui-meme un popup (comme la page DHTML) : il bascule aussi
        local vPhone = self.LuaPhone and self.LuaPhone.vPhone
        if bChanged and IsValid(vPhone) then vPhone:SetKeyboardInputEnabled(bWant) end
        if bWant and not self.bGameChat and not gui.IsGameUIVisible() and self.LuaPhone then
            self.LuaPhone.KeepFocus()
        end
        return
    end
    if not IsValid(self.vHTML) then return end

    -- Les deux panneaux basculent ensemble : quand la page veut le clavier, c'est
    -- exactement la configuration d'origine (popup + page avec clavier)
    if bChanged then
        if IsValid(self.vFrame) then self.vFrame:SetKeyboardInputEnabled(bWant) end
        self.vHTML:SetKeyboardInputEnabled(bWant)
    end

    -- Le clavier peut nous echapper sans que la page le sache (un panneau ouvert
    -- par-dessus, le chat du jeu qui se ferme) : on le reprend des qu'il manque,
    -- mais jamais au chat du jeu ni au menu Echap, qui sont prioritaires.
    if bWant and not self.bGameChat and not gui.IsGameUIVisible() and vgui.GetKeyboardFocus() ~= self.vHTML then
        self.vHTML:SetKeyboardInputEnabled(true)
        self.vHTML:RequestFocus()
    end
end

-- Securite : on demande regulierement a la page si elle a besoin du clavier (un
-- champ actif, un jeu ouvert). Les evenements focus de la page ne suffisent pas :
-- quand un SMS arrive pendant qu'on ecrit, l'ecran est redessine et le champ
-- recree, et l'aller-retour « focus perdu / focus repris » pouvait laisser le
-- clavier coupe. Cette reconciliation remet tout d'aplomb en moins d'une seconde.
-- Le joueur ecrit dans le chat du jeu : on ne lui prend pas le clavier
hook.Add("StartChat", "SunsetPhone:GameChat", function() SunsetPhone.bGameChat = true end)
hook.Add("FinishChat", "SunsetPhone:GameChat", function()
    SunsetPhone.bGameChat = false
    -- le champ du telephone reprend la main s'il en avait besoin
    if SunsetPhone.bWantKeyboard then SunsetPhone:WantKeyboard(true) end
end)

hook.Add("Think", "SunsetPhone:KeyboardProbe", function()
    if not SunsetPhone:IsOpen() or SunsetPhone.bGameChat then return end
    if (SunsetPhone.fKeyboardProbe or 0) > RealTime() then return end
    SunsetPhone.fKeyboardProbe = RealTime() + 0.35
    if SunsetPhone:UseLuaPhone() then
        SunsetPhone:WantKeyboard(SunsetPhone.LuaPhone.NeedsKeyboard())
        return
    end
    SunsetPhone:JS("try{gmod.Keyboard(!!(window.SP&&SP.needsKeyboard&&SP.needsKeyboard()))}catch(e){}")
end)

-- Echap ferme le telephone (le panneau n'a plus le clavier pour le voir passer)
hook.Add("OnPauseMenuShow", "SunsetPhone:Escape", function()
    -- Telephone Lua : ferme la fenetre ouverte, sinon rend le clavier, sinon range
    if SunsetPhone:IsOpen() and SunsetPhone:UseLuaPhone() then
        SunsetPhone.LuaPhone.Escape()
        return false
    end
    if SunsetPhone:IsOpen() and not SunsetPhone.bWantKeyboard then
        SunsetPhone:Close()
        return false
    end
end)
]=])

