-- oink.industries
-- lua source: addons/kvn_interface/lua/kaven_weapon_columns_v5/cl_web_002.lua
KAVEN=KAVEN or {}
KAVEN.ColumnsWeb=KAVEN.ColumnsWeb or {}
KAVEN.ColumnsWeb[2]=[====[
") format('woff2');
  unicode-range: U+0000-00FF, U+0131, U+0152-0153, U+02BB-02BC, U+02C6, U+02DA, U+02DC, U+0304, U+0308, U+0329, U+2000-206F, U+20AC, U+2122, U+2191, U+2193, U+2212, U+2215, U+FEFF, U+FFFD;
}
@font-face{
  font-family: 'Titan One';
  font-style: normal;
  font-weight:400;
  font-display: swap;
  src: url("data:font/woff2;base64,@@KVN_POLICE_titan_one_2374b0f71c@@") format('woff2');
  unicode-range: U+0100-02BA, U+02BD-02C5, U+02C7-02CC, U+02CE-02D7, U+02DD-02FF, U+0304, U+0308, U+0329, U+1D00-1DBF, U+1E00-1E9F, U+1EF2-1EFF, U+2020, U+20A0-20AB, U+20AD-20C0, U+2113, U+2C60-2C7F, U+A720-A7FF;
}
@font-face{
  font-family: 'Titan One';
  font-style: normal;
  font-weight:400;
  font-display: swap;
  src: url("data:font/woff2;base64,@@KVN_POLICE_titan_one_df14cf8959@@") format('woff2');
  unicode-range: U+0000-00FF, U+0131, U+0152-0153, U+02BB-02BC, U+02C6, U+02DA, U+02DC, U+0304, U+0308, U+0329, U+2000-206F, U+20AC, U+2122, U+2191, U+2193, U+2212, U+2215, U+FEFF, U+FFFD;
}html,body{margin:0;width:100%;height:100%;overflow:hidden;background:transparent;color:#F4F7F3;font-family:'Fredoka',sans-serif}#stage{position:absolute;left:50%;top:0;width:1000px;height:1080px;transform-origin:top center}#columns{position:absolute;left:0;right:0;top:22px;display:flex;justify-content:center;align-items:flex-start;gap:6px;pointer-events:none;opacity:0;transition:opacity .06s ease-out}#columns.visible{opacity:1;transition:none}#aide{position:absolute;left:0;right:0;top:120px;display:flex;justify-content:center;pointer-events:none;opacity:0;transition:opacity .06s ease-out}#columns.visible+#aide.on{opacity:1;transition:none}#aide>div{display:flex;align-items:center;gap:7px;height:26px;box-sizing:border-box;padding:0 12px 0 3px;border-radius:13px;background:rgba(11,26,32,.86);border:2px solid rgba(127,232,220,.16);box-shadow:0 6px 16px rgba(4,10,12,.28);font-size:14px;font-weight:600;line-height:1;color:rgba(244,247,243,.72);white-space:nowrap;transition:border-color .15s ease-out,color .15s ease-out}#aide b{font-family:'Titan One';font-weight:400;font-size:12px;line-height:1;padding:3px 8px;border-radius:10px;background:rgba(127,232,220,.14);color:#7FE8DC;transition:background .15s ease-out,color .15s ease-out}#aide i{font-style:normal;opacity:.45;margin:0 3px}#aide.fort>div{border-color:#22C9BE;color:#F4F7F3}#aide.fort b.prendre{background:linear-gradient(135deg,#7FE8DC,#22C9BE);color:#0F2A33}#columns [data-row]:hover{background:rgba(127,232,220,.07)}html.reset *{transition:none!important}#columns [data-items]{position:relative}#columns [data-row].selected{background:linear-gradient(100deg,var(--accent-light),var(--accent));box-shadow:inset 0 0 0 2px var(--accent-border),0 0 10px rgba(var(--accent-rgb),.32)}#columns [data-row].selected span{color:#0F2A33!important}#columns [data-row].selected>span:nth-child(2){font-weight:700!important}#columns [data-row].selected>span:first-child{background:#0F2A33!important;border-radius:0!important;clip-path:polygon(0 0,100% 50%,0 100%);height:9px!important}#columns [data-row].selected.low-ammo [data-if]>span{color:#85251E!important}</style></head><body><div id="stage"><div id="columns"></div><div id="aide"><div><b class="prendre">CLIC GAUCHE</b>pour prendre<i>·</i><b>CLIC DROIT</b>annuler</div></div></div><script>(function(){'use strict';
const config={"templates":{"column":"\n          <div style=\"display:flex;flex-direction:column;gap:6px;pointer-events:auto;transition:width  .08s cubic-bezier(.2,.9,.2,1),opacity .07s;width:{{ c.w }};opacity:{{ c.op }}\">\n\n            <div style=\"height:40px;box-sizing:border-box;border-radius:13px;display:flex;align-items:center;justify-content:center;cursor:pointer;backdrop-filter:blur(16px);transition:background .07s ease-out,box-shadow .07s ease-out;background:{{ c.hbg }};border:{{ c.hbd }};box-shadow:{{ c.hsh }}\">\n              <span style=\"font-family:'Titan One';font-size:20px;line-height:1;transition:color .07s;color:{{ c.ink }}\">{{ c.n }}</span>\n            </div>\n\n            <span data-if=\"c.hasItems\" style=\"display:contents\">\n              <div style=\"position:relative;padding:4px;display:flex;flex-direction:column;gap:2px;b]====]

