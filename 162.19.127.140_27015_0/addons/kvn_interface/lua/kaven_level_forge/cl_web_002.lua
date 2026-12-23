-- oink.industries
-- lua source: addons/kvn_interface/lua/kaven_level_forge/cl_web_002.lua

KAVEN=KAVEN or {}
KAVEN.ForgeWeb=KAVEN.ForgeWeb or {}
KAVEN.ForgeWeb[2]=[=[
") format('woff2');
  unicode-range: U+0000-00FF, U+0131, U+0152-0153, U+02BB-02BC, U+02C6, U+02DA, U+02DC, U+0304, U+0308, U+0329, U+2000-206F, U+20AC, U+2122, U+2191, U+2193, U+2212, U+2215, U+FEFF, U+FFFD;
}
@font-face{
  font-family: 'Titan One';
  font-style: normal;
  font-weight:400;
  font-display: block;
  src: url("data:font/woff2;base64,@@KVN_POLICE_titan_one_2374b0f71c@@") format('woff2');
  unicode-range: U+0100-02BA, U+02BD-02C5, U+02C7-02CC, U+02CE-02D7, U+02DD-02FF, U+0304, U+0308, U+0329, U+1D00-1DBF, U+1E00-1E9F, U+1EF2-1EFF, U+2020, U+20A0-20AB, U+20AD-20C0, U+2113, U+2C60-2C7F, U+A720-A7FF;
}
@font-face{
  font-family: 'Titan One';
  font-style: normal;
  font-weight:400;
  font-display: block;
  src: url("data:font/woff2;base64,@@KVN_POLICE_titan_one_df14cf8959@@") format('woff2');
  unicode-range: U+0000-00FF, U+0131, U+0152-0153, U+02BB-02BC, U+02C6, U+02DA, U+02DC, U+0304, U+0308, U+0329, U+2000-206F, U+20AC, U+2122, U+2191, U+2193, U+2212, U+2215, U+FEFF, U+FFFD;
}
@keyframes kv-in{0%{opacity:0;transform:translateY(-10px) scale(.96)}100%{opacity:1;transform:translateY(0) scale(1)}}
@keyframes kv-hold{0%{opacity:0}5%{opacity:1}88%{opacity:1}100%{opacity:0}}
@keyframes fg-shake-s{0%,100%{transform:translate(0,0)}14%{transform:translate(-6px,3px)}31%{transform:translate(5px,-3px)}52%{transform:translate(-3px,-2px)}74%{transform:translate(2px,1px)}}
@keyframes fg-shake-m{0%,100%{transform:translate(0,0)}9%{transform:translate(-13px,6px)}21%{transform:translate(11px,-7px)}34%{transform:translate(-8px,-4px)}49%{transform:translate(6px,4px)}66%{transform:translate(-4px,2px)}83%{transform:translate(2px,-1px)}}
@keyframes fg-shake-l{0%,100%{transform:translate(0,0)}8%{transform:translate(-20px,9px)}19%{transform:translate(17px,-11px)}31%{transform:translate(-12px,-6px)}45%{transform:translate(9px,7px)}62%{transform:translate(-6px,3px)}80%{transform:translate(3px,-2px)}}
@keyframes fg-flash{0%{opacity:0}6%{opacity:.85}100%{opacity:0}}
@keyframes fg-ring{0%{transform:translate(-50%,-50%) scale(.05);opacity:0}12%{opacity:1}100%{transform:translate(-50%,-50%) scale(1);opacity:0}}
@keyframes fg-spark{0%{transform:translateX(0) scaleX(.15);opacity:0}10%{opacity:1}100%{transform:translateX(150%) scaleX(1);opacity:0}}
@keyframes fg-pour{0%{height:0%}100%{height:108%}}
@keyframes fg-cooled{0%{opacity:0;filter:brightness(2.4) saturate(.4)}100%{opacity:1;filter:brightness(1) saturate(1)}}
@keyframes fg-heat{0%{opacity:0}18%{opacity:1}100%{opacity:0}}
@keyframes fg-seal{0%{transform:translate(-40px,-120px) scale(.14) rotate(-38deg);opacity:0}5%{opacity:1}12%{transform:translate(0,0) scale(1.12) rotate(0deg)}17%{transform:translate(0,0) scale(.95) rotate(0deg)}22%{transform:translate(0,0) scale(1.02) rotate(0deg)}26%{transform:translate(0,0) scale(1) rotate(0deg)}86%{transform:translate(0,0) scale(1) rotate(0deg);opacity:1}100%{transform:translate(-78px,-146px) scale(.11) rotate(26deg);opacity:0}}
@keyframes fg-stamp{0%{transform:scale(2.9) rotate(-18deg);opacity:0;filter:blur(8px)}45%{opacity:1}64%{transform:scale(.93) rotate(-7deg);filter:blur(0)}80%{transform:scale(1.03) rotate(-7deg)}100%{transform:scale(1) rotate(-7deg);opacity:1;filter:blur(0)}}
@keyframes fg-rise{0%{transform:translateY(24px);opacity:0}100%{transform:translateY(0);opacity:1}}
@keyframes fg-crack{0%{transform:scaleX(0);opacity:0}30%{opacity:1}100%{transform:scaleX(1);opacity:0}}
@keyframes fg-conf{0%{transform:translateX(0) scale(.2) rotate(0deg);opacity:0}12%{opacity:1}100%{transform:translateX(var(--d)) scale(1) rotate(320deg);opacity:0}}
@keyframes fg-ember{0%{transform:translateY(0) scale(1);opacity:0}20%{opacity:.9}100%{transform:translateY(-230px) scale(.15);opacity:0}}
@keyframes fg-glint{0%{transform:translateX(-140%) skewX(-18deg)}100%{transform:translateX(420%) skewX(-18deg)}}
@keyframes fg-pulse{0%,100%{opacity:.5;transform:scale(1)}50%{opacity:1;transform:scale(1.08)}}

html,body{margin:0;padding:0;width:100%;height:100%;overflow:hidden;background:transparent;font-family:'Fredoka',sans-serif;color:#F4F7F3;pointer-events:none}
#forge-stage{position:absolute;left:0;top:0;width:1920px;height:1080px;transform-origin:0 0;visibility:hidden}
#forge-idle,#forge-shake{position:absolute;left:0;top:0;right:0;bottom:0}
#forge-burst{display:none;position:absolute;left:0;top:0;right:0;bottom:0}
#forge-demo{display:none;position:absolute;left:40px;top:126px;font:600 14px 'Fredoka';color:#FFE9B0;background:#0B2028;padding:4px 9px;border-radius:7px;white-space:nowrap}
html.forge-paused *{animation-play-state:paused!important}

.fc{position:relative;border:4px solid #05151B;border-radius:19px;background:linear-gradient(#05151B,#05151B);box-shadow:0 5px 0 #05151B,0 16px 34px rgba(0,0,0,.45);animation:kv-in .45s cubic-bezier(.2,.9,.25,1) both}
.fc-in{display:flex;align-items:center;gap:13px;background:linear-gradient(180deg,#245767,#153A46);border-radius:15px;padding:8px 20px 8px 8px;box-shadow:inset 0 2px 0 rgba(255,255,255,.13)}
.fc.c1,.fc.c2,.fc.c3,.fc.c4{padding:3px}
.fc.c1 .fc-in,.fc.c2 .fc-in,.fc.c3 .fc-in,.fc.c4 .fc-in{border-radius:13px}
.fc.c1{background:linear-gradient(160deg,#F6C08F,#CD7F48 45%,#8E4F24)}
.fc.c2{background:linear-gradient(160deg,#FFFFFF,#C8D6DE 45%,#8A9DA8)}
.fc.c3{background:linear-gradient(160deg,#FFF3CC,#FFD166 40%,#C98A1C)}
.fc.c4{background:linear-gradient(120deg,#BDF6FF,#8FE8FF,#E3D4FF,#FFFFFF,#8FE8FF,#BDF6FF);background-size:200% 100%;animation:kv-in .45s cubic-bezier(.2,.9,.25,1) both,fc-irise 4s linear infinite}
.fc-halo,.fc-reflet,.fc-eclat{display:none}
.fc-halo{position:absolute;top:-4px;right:-4px;bottom:-4px;left:-4px;border-radius:19px;pointer-events:none}
.fc.c3 .fc-halo{display:block;animation:fc-halo-or 3s ease-in-out infinite}
.fc.c4 .fc-halo{display:block;animation:fc-halo-diamant 3s ease-in-out infinite}
.fc-reflet{position:absolute;top:0;right:0;bottom:0;left:0;border-radius:15px;overflow:hidden;pointer-events:none}
.fc-reflet>div{position:absolute;top:0;bottom:0;left:0;width:100%}
.fc-reflet>div>div{position:absolute;top:-12px;bottom:-12px;left:-70px;width:40px;background:linear-gradient(90deg,rgba(255,255,255,0),rgba(255,255,255,.85),rgba(255,255,255,0));transform:skewX(-22deg)}
.fc.c2 .fc-reflet,.fc.c3 .fc-reflet,.fc.c4 .fc-reflet{display:block}
.fc.c2 .fc-reflet>div{animation:fc-reflet 6s ease-in-out infinite}
.fc.c3 .fc-reflet>div{animation:fc-reflet 4s ease-in-out infinite}
.fc.c4 .fc-reflet>div{animation:fc-reflet 3.2s ease-in-out infinite}
.fc-eclat{position:absolute;pointer-events:none;opacity:0}
.fc-eclat.e1{top:-11px;right:24px;width:16px;height:16px}
.fc-eclat.e2{top:-8px;left:-8px;width:12px;height:12px}
.fc-eclat.e3{bottom:-9px;right:-9px;width:14px;height:14px}
.fc.c4 .fc-eclat{display:block;animation:fc-scintille 2.2s ease-in-out infinite}
.fc.c4 .fc-eclat.e2{animation-delay:.73s}
.fc.c4 .fc-eclat.e3{animation-delay:1.47s}
@keyframes fc-irise{0%{background-position:0% 0}100%{background-position:200% 0}}
@keyframes fc-halo-or{0%,100%{box-shadow:0 0 14px rgba(255,209,102,.25)}50%{box-shadow:0 0 26px rgba(255,209,102,.5)}}
@keyframes fc-halo-diamant{0%,100%{box-shadow:0 0 14px rgba(143,232,255,.35)}50%{box-shadow:0 0 26px rgba(143,232,255,.65)}}
@keyframes fc-reflet{0%,70%{transform:translateX(0);opacity:0}74%{opacity:1}92%{transform:translateX(calc(100% + 110px));opacity:1}100%{transform:translateX(calc(100% + 110px));opacity:0}}
@keyframes fc-scintille{0%,100%{transform:scale(.2) rotate(0deg);opacity:0}25%{transform:scale(1) rotate(45deg);opacity:1}50%{transform:scale(.2) rotate(90deg);opacity:0}}

.fp{display:none;align-items:center;box-sizing:border-box;height:30px;padding:0 12px;background:linear-gradient(#FFD166,#FFD166);border:3px solid #05151B;border-radius:10px;box-shadow:0 3px 0 #05151B;font-family:'Titan One';font-size:13px;line-height:1;color:#0F2A33;white-space:nowrap;animation:kv-in .45s cubic-bezier(.2,.9,.25,1) both}

.fb-forme{clip-path:polygon(57.8% 0.73%,66.23% 13.55%,81.39% 11.24%,82.28% 26.55%,96.57% 32.12%,89.69% 45.83%,99.27% 57.8%,86.45% 66.23%,88.76% 81.39%,73.45% 82.28%,67.88% 96.57%,54.17% 89.69%,42.2% 99.27%,33.77% 86.45%,18.61% 88.76%,17.72% 73.45%,3.43% 67.88%,10.31% 54.17%,0.73% 42.2%,13.55% 33.77%,11.24% 18.61%,26.55% 17.72%,32.12% 3.43%,45.83% 10.31%)}

]=]

