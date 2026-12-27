-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/admin/cl_admin_markup.lua
-- HTML / CSS / JS of the admin menu (built from the mockup sources, edit here directly if needed).
JailBreak.AdminMarkup = {
body = [==[
<div class="panel">
 <div class="ph"><h1>Administration</h1><div class="meta" id="meta"></div>
  <div class="tabs" id="tabs"><button data-t="players" class="on">Joueurs</button><button data-t="stats">Statistiques</button><button data-t="server">Serveur</button><button data-t="warns" id="tabw">Avertissements</button><button data-t="badges" id="tabb">Badges</button><button data-t="titles" id="tabt">Titres</button><button data-t="logs">Logs</button><button data-t="detect" id="tabd">Détections</button><button data-t="guns" id="tabgun">Armes</button><button data-t="gifts" id="tabgift">Cadeaux</button></div>
  <button class="x" data-close="1">×</button></div>
 <div class="body" id="body"><div class="view empty">Chargement…</div></div>
</div>
<div class="toast" id="toast"></div>
<div class="tip" id="tip"></div>
]==],
css = [==[
:root{--mut:var(--ink-muted);--fd:var(--font-display);--fs:var(--font-sans)}
body{background:rgba(6,8,10,.55)}
button{font:600 15px var(--fd);color:var(--ink);background:var(--bg-700);border:1px solid var(--line);border-radius:3px;min-height:36px;padding:0 13px;cursor:pointer}
button:hover:not(:disabled){border-color:#4a5866}
button:disabled{opacity:.4;cursor:default}
.panel{position:absolute;left:50%;top:50%;transform:translate(-50%,-50%);width:min(1240px,94vw);height:88vh;background:rgba(14,18,22,.97);border:1px solid var(--line);border-radius:4px;display:flex;flex-direction:column;overflow:hidden}
.ph{display:flex;align-items:center;gap:16px;padding:10px 14px;border-bottom:1px solid var(--line);flex:none}
.ph h1{font:700 26px/1 var(--fd);margin:0;text-transform:uppercase}
.ph .meta{color:var(--mut);font:600 15px var(--fd);margin-right:auto}
.ph .meta b{color:var(--ink)}
.tabs{display:flex;gap:2px}
.tabs button,.sub button{background:transparent;border:0;border-bottom:2px solid transparent;border-radius:0;color:var(--mut);font-size:17px}
.tabs button.on{color:var(--ink);border-bottom-color:var(--ink)}
.x{width:36px;padding:0;font-size:20px}
.body{display:flex;flex:1;min-height:0}
.list{flex:0 0 260px;border-right:1px solid var(--line);display:flex;flex-direction:column;min-height:0}
.search{margin:10px 10px 6px;height:36px;background:var(--bg-800);border:1px solid var(--line);border-radius:3px;color:var(--ink);font:500 15px var(--fs);padding:0 10px;user-select:text}
.chips{display:flex;flex-wrap:wrap;gap:4px;padding:0 10px 8px}
.chips button{min-height:28px;padding:0 8px;font-size:14px;background:transparent}
.chips button.on{background:var(--bg-700);border-color:#58697a}
.rows{overflow-y:auto;flex:1}
.pr{display:flex;align-items:center;gap:9px;padding:7px 12px;border-left:3px solid transparent;width:100%;background:none;border-top:0;border-right:0;border-bottom:1px solid rgba(46,56,66,.5);border-radius:0;text-align:left;min-height:46px}
.pr:hover{background:rgba(255,255,255,.03)}
.pr.on{background:rgba(255,255,255,.06);border-left-color:var(--c)}
.dot{flex:none;width:9px;height:9px;border-radius:50%;background:var(--c)}
.pr .n{flex:1;font:600 16px/1.15 var(--fd);overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.pr .n small{display:block;font:500 12px var(--fs);color:var(--mut)}
.pr .st{font:600 13px var(--fd);color:var(--mut)}
.pr .st.dead{color:var(--alert)}
.flag{font:700 12px var(--fd);color:var(--on-role);background:var(--warning);border-radius:2px;padding:0 5px}
.main{flex:1;display:flex;flex-direction:column;min-width:0;min-height:0}
.who{display:flex;align-items:center;gap:14px;padding:12px 18px;border-bottom:1px solid var(--line);flex-wrap:wrap}
.av{flex:none;width:44px;height:44px;border-radius:50%;background:var(--bg-700);display:flex;align-items:center;justify-content:center;font:700 20px var(--fd);border:2px solid var(--c)}
.who h2{margin:0;font:700 24px/1.05 var(--fd)}
.who h2 small{font:500 13px var(--fs);color:var(--mut);margin-left:6px}
.tag{display:inline-block;font:700 13px/20px var(--fd);text-transform:uppercase;padding:0 7px;border-radius:2px;background:var(--c);color:var(--on-role)}
.bars{display:flex;gap:14px;margin-left:auto;font:600 14px var(--fd);color:var(--mut)}
.bar{width:110px}.bar i{display:block;height:6px;background:var(--bg-700);margin-top:3px}.bar i b{display:block;height:100%}
.sub{display:flex;gap:2px;padding:0 14px;border-bottom:1px solid var(--line)}
.sub button.on{color:var(--ink);border-bottom-color:var(--c)}
.view{padding:14px 18px;overflow-y:auto;flex:1;min-height:0}
.perm{font:500 12px var(--fs);color:var(--mut)}
.perm.no{color:var(--warning)}
.rf{display:flex;gap:16px;align-items:flex-start}
.deaths{flex:0 0 240px;display:flex;flex-direction:column;gap:6px}
.dc{text-align:left;padding:8px 10px;min-height:0;display:block;width:100%;background:var(--bg-800);font-family:var(--fs)}
.dc.on{border-color:var(--ink);background:var(--bg-700)}
.dc b{font:700 16px var(--fd)}
.dc span{display:block;font-size:13px;color:var(--mut);font-weight:500}
.dc .s{font:700 12px var(--fd);text-transform:uppercase;float:right;color:var(--mut)}
.dc .s.ok{color:var(--success)}.dc .s.todo{color:var(--warning)}
.dc.old{opacity:.6}
.snap{flex:1;min-width:0}
.sec{border:1px solid var(--line);border-radius:3px;margin-bottom:10px;background:rgba(22,28,34,.6)}
.sec>label{display:flex;align-items:center;gap:9px;padding:8px 12px;font:700 17px var(--fd);text-transform:uppercase;cursor:pointer}
.sec>label em{font:500 13px var(--fs);color:var(--mut);text-transform:none;margin-left:auto;font-style:normal}
.sec.off .in{opacity:.35}
.in{padding:0 12px 12px;display:flex;flex-wrap:wrap;gap:8px}
input[type=checkbox],input[type=radio]{width:17px;height:17px;margin:0}
.it{display:flex;align-items:center;gap:9px;background:var(--bg-800);border:1px solid var(--line);border-radius:3px;padding:7px 10px;flex:1 1 220px}
.it .ico{width:26px;height:26px;flex:none}
.it b{font:700 16px/1.1 var(--fd);display:block}
.it span{font-size:12px;color:var(--mut)}
.pips{display:inline-flex;gap:3px;margin-left:auto}
.pips i{width:12px;height:6px;background:var(--bg-700)}
.pips i.f{background:var(--ink)}
.atts{display:flex;flex-wrap:wrap;gap:4px;margin-top:4px}
.att{font:600 12px var(--fd);padding:0 6px;border:1px solid var(--line);border-radius:2px;color:var(--ink)}
.mat{display:flex;align-items:center;gap:6px;background:var(--bg-800);border:1px solid var(--line);border-radius:3px;padding:5px 9px;font:600 15px var(--fd)}
.mat .ico{width:20px;height:20px}
.mat b{font-size:17px}
.kv{display:flex;gap:8px;flex-wrap:wrap;width:100%}
.kv label{flex:1 1 180px;display:flex;align-items:center;gap:9px;background:var(--bg-800);border:1px solid var(--line);border-radius:3px;padding:8px 10px;cursor:pointer}
.kv label b{font:700 22px var(--fd);color:var(--armor)}
.kv label span{font-size:13px;color:var(--mut);line-height:1.2}
.kv label.sel{border-color:var(--armor)}
.go{display:flex;align-items:center;gap:12px;flex-wrap:wrap;padding-top:6px}
.mode{display:flex;gap:14px;font-size:14px;color:var(--mut)}
.mode label{display:flex;gap:6px;align-items:center;cursor:pointer}
.primary{background:var(--ink);color:var(--on-role);border-color:var(--ink);font-size:17px;min-height:42px;padding:0 22px;margin-left:auto}
.done{color:var(--success);font:600 15px var(--fd)}
.ctx{font-size:13px;color:var(--mut);margin:0 0 10px}
.ctx b{color:var(--ink)}.ctx .k{color:var(--alert)}
.grp{margin-bottom:18px}
.grp h3{font:700 16px var(--fd);text-transform:uppercase;margin:0 0 6px;color:var(--mut);display:flex;gap:10px;align-items:baseline}
.btns{display:flex;flex-wrap:wrap;gap:6px}
.btns button.r{border-color:var(--c)}
.btns button.cur{background:var(--c);color:var(--on-role);border-color:var(--c)}
.btns button.danger{color:var(--alert)}
.hint{font-size:13px;color:var(--mut);margin:6px 0 0}
.give{display:grid;grid-template-columns:repeat(auto-fill,minmax(170px,1fr));gap:6px}
.step{display:flex;align-items:center;gap:6px;background:var(--bg-800);border:1px solid var(--line);border-radius:3px;padding:4px 6px 4px 9px}
.step .ico{width:20px;height:20px;flex:none}
.step span{flex:1;font:600 15px var(--fd)}
.step button{min-height:28px;width:28px;padding:0}
.step b{width:22px;text-align:center;font:700 17px var(--fd)}
.log{list-style:none;margin:0;padding:0}
.log li{display:flex;gap:12px;padding:7px 0;border-bottom:1px solid rgba(46,56,66,.6);font-size:14px}
.log time{color:var(--mut);font:600 14px var(--fd);flex:none;width:44px}
.toast{position:absolute;left:50%;bottom:7vh;transform:translateX(-50%);background:var(--bg-800);border:1px solid var(--success);font:600 16px var(--fd);padding:9px 18px;border-radius:3px;opacity:0;transition:opacity .2s;pointer-events:none;max-width:80vw}
.toast.bad{border-color:var(--alert)}
.toast.show{opacity:1}
.ico{width:22px;height:22px}
.empty{color:var(--mut);font-size:14px}
/* stats */
.sh{display:flex;align-items:baseline;gap:14px;margin:0 0 12px;flex-wrap:wrap}
.sh h2{margin:0;font:700 24px var(--fd)}
.sh span{color:var(--mut);font:600 15px var(--fd)}
.tiles{display:grid;grid-template-columns:repeat(6,minmax(0,1fr));gap:8px;margin-bottom:14px}
.tile{background:var(--bg-800);border:1px solid var(--line);border-radius:3px;padding:10px 12px}
.tile small{display:block;font:600 14px var(--fd);color:var(--mut)}
.tile b{display:block;font:700 34px/1.05 var(--fd);font-variant-numeric:tabular-nums}
.tile span{display:block;font-size:12px;color:var(--mut);line-height:1.35}
.tile span i{display:inline-block;width:8px;height:8px;border-radius:50%;margin-right:4px;background:var(--c)}
.cols{display:grid;grid-template-columns:minmax(0,3fr) minmax(0,2fr);gap:14px}
.card{background:rgba(22,28,34,.6);border:1px solid var(--line);border-radius:3px;padding:12px 14px;margin-bottom:14px}
.card h3{margin:0 0 2px;font:700 17px var(--fd);text-transform:uppercase}
.card p.d{margin:0 0 10px;font-size:13px;color:var(--mut)}
.sm{display:grid;grid-template-columns:96px minmax(0,1fr) 34px;align-items:end;gap:8px;margin-bottom:8px}
.sm>span{font:600 14px var(--fd);color:var(--mut);align-self:center}
.sm>em{font:700 16px var(--fd);font-style:normal;text-align:right;align-self:center}
.cl{display:flex;align-items:flex-end;gap:2px;height:46px;border-bottom:1px solid var(--line)}
.cl i{flex:1;min-width:1px;background:var(--ink-muted);border-radius:2px 2px 0 0;position:relative}
.cl i.z{background:transparent}
.cl i.now{background:var(--ink)}
.cl i:hover{background:var(--warning)}
.ax{display:grid;grid-template-columns:96px minmax(0,1fr) 34px;gap:8px;font:600 12px var(--fd);color:var(--mut)}
.ax div{display:flex;justify-content:space-between}
.split{display:flex;height:26px;gap:2px;margin:6px 0}
.split div{background:var(--c);border-radius:2px;min-width:2px}
.splitl{display:flex;justify-content:space-between;font:600 15px var(--fd)}
.splitl b{font-size:20px}
.hb{display:grid;grid-template-columns:90px minmax(0,1fr) 34px;align-items:center;gap:8px;margin:4px 0;font:600 14px var(--fd)}
.hb div{height:12px;background:var(--bg-700);border-radius:2px}
.hb div i{display:block;height:100%;background:var(--prisoner);border-radius:2px}
.hb em{font-style:normal;text-align:right;color:var(--ink)}
table.pt{width:100%;border-collapse:collapse;font:600 15px var(--fd)}
.pt th{font-size:13px;color:var(--mut);text-align:right;padding:4px 6px;font-weight:600}
.pt td{padding:5px 6px;text-align:right;border-top:1px solid rgba(46,56,66,.6);font-variant-numeric:tabular-nums}
.pt th:first-child,.pt td:first-child{text-align:left}
.pt td:first-child{display:flex;align-items:center;gap:7px}
.ev{list-style:none;margin:0;padding:0;max-height:300px;overflow-y:auto}
.ev li{display:flex;gap:8px;align-items:center;padding:4px 0;font-size:14px;border-top:1px solid rgba(46,56,66,.4)}
.ev time{font:600 13px var(--fd);color:var(--mut);width:40px;flex:none}
.tip{position:absolute;pointer-events:none;background:var(--bg-900);border:1px solid var(--line);padding:4px 8px;font:600 14px var(--fd);border-radius:3px;display:none;z-index:5;white-space:nowrap}
.rl{border:1px solid var(--line);background:var(--bg-800);border-radius:3px;padding:9px 12px;margin-bottom:8px}
.rlh{display:flex;gap:6px;align-items:baseline;font-size:15px}
.rlh time{margin-left:auto;font:600 13px var(--fd);color:var(--mut)}
.rl p{margin:3px 0 6px;font-size:13px;color:var(--mut)}
.rl .ok{color:var(--success)}.rl .wait{color:var(--warning)}
.it .fate{display:block;color:var(--mut)}.it .fate.no{color:var(--warning)}.it.gone{opacity:.55}
/* warnings tab */
.dot.w-off{background:transparent;border:2px solid var(--ink-muted)}
.w-pts{font:700 14px var(--fd);border-radius:2px;padding:1px 6px;color:var(--on-role);background:var(--pc)}
.w-pts.zero{background:transparent;color:var(--mut);border:1px solid var(--line)}
.w-find{display:flex;gap:6px;padding:8px 10px 10px;border-top:1px solid var(--line)}
.w-find input{flex:1;min-width:0;height:36px;background:var(--bg-800);border:1px solid var(--line);border-radius:3px;color:var(--ink);font:500 13px var(--fs);padding:0 8px;user-select:text}
.w-gauge{flex:1 1 360px;margin-left:auto;min-width:280px}
.w-gl{display:flex;justify-content:space-between;font:600 15px var(--fd);margin-bottom:4px}
.w-gl b{font-size:22px}
.w-mut{color:var(--mut)}
.w-gt{position:relative;height:12px;background:var(--bg-800);border:1px solid var(--line);border-radius:2px}
.w-gt .w-f{position:absolute;left:0;top:0;bottom:0}
.w-gt .w-add{position:absolute;top:0;bottom:0;background:repeating-linear-gradient(45deg,var(--pc) 0 4px,transparent 4px 8px)}
.w-gt .w-tk{position:absolute;top:-4px;bottom:-4px;width:2px;background:var(--ink);opacity:.55}
.w-gk{position:relative;height:18px;font:600 12px var(--fd);color:var(--mut)}
.w-gk span{position:absolute;transform:translateX(-50%);white-space:nowrap;top:3px}
.w-gk span.hit{color:var(--ink)}
.w-sec{padding:0 0 16px;margin-bottom:14px;border-bottom:1px solid var(--line)}
.w-sec:last-child{border-bottom:0}
.w-sec h3{margin:0 0 10px;font:700 18px var(--fd);text-transform:uppercase;display:flex;gap:10px;align-items:baseline;flex-wrap:wrap}
.w-sec h3 em{font:500 13px var(--fs);color:var(--mut);text-transform:none;font-style:normal}
.w-grav{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:8px}
.w-gv{text-align:left;padding:10px 12px;min-height:66px;background:var(--bg-800);border-left:4px solid var(--gc)}
.w-gv b{display:block;font:700 20px/1 var(--fd);color:var(--gc)}
.w-gv span{font:500 13px var(--fs);color:var(--mut)}
.w-gv.on{background:var(--bg-700);border-color:var(--gc);box-shadow:inset 0 0 0 1px var(--gc)}
.w-gv.lock{opacity:.4}
.w-reasons{display:flex;flex-wrap:wrap;gap:5px;margin:10px 0 8px}
.w-reasons button{min-height:32px;font-size:14px;background:transparent}
.w-reasons button.on{background:var(--bg-700);border-color:var(--gc)}
#wnote{width:100%;height:58px;resize:vertical;background:var(--bg-800);border:1px solid var(--line);border-radius:3px;color:var(--ink);font:500 15px var(--fs);padding:7px 10px;user-select:text}
.w-cons{display:flex;align-items:center;gap:12px;margin-top:10px;flex-wrap:wrap}
.w-cons p{margin:0;flex:1 1 300px;font-size:14px}
.w-go{min-width:150px;min-height:42px;font-size:17px;background:var(--gc);color:var(--on-role);border-color:var(--gc)}
.w-hist{display:flex;flex-direction:column;gap:6px}
.w-hw{display:grid;grid-template-columns:86px minmax(0,1fr) auto;gap:4px 14px;align-items:center;background:var(--bg-800);border:1px solid var(--line);border-left:4px solid var(--gc);border-radius:3px;padding:8px 12px}
.w-hw .g{font:700 16px/1 var(--fd);color:var(--gc)}
.w-hw .g small{display:block;font:600 13px var(--fd);color:var(--mut);margin-top:3px}
.w-hw .r b{font:600 16px var(--fd)}
.w-hw .r span{display:block;font-size:13px;color:var(--mut)}
.w-hw .r i{display:block;font-size:13px;font-style:normal;opacity:.85}
.w-hw .s{text-align:right;font:600 14px var(--fd)}
.w-hw .s button{min-height:30px;font-size:13px;margin-top:4px}
.w-hw.dead{opacity:.5;border-left-color:var(--line)}
.w-hw.dead .g{color:var(--mut)}
.w-hw.rev .r b{text-decoration:line-through}
.w-auto{font:700 12px var(--fd);font-style:normal;background:var(--alert);color:var(--on-role);border-radius:2px;padding:0 5px;margin-left:6px}
.w-auto.k{background:var(--warning)}
.w-revbox{grid-column:1/-1;display:flex;gap:6px;margin-top:4px}
.w-revbox input{flex:1;height:34px;background:var(--bg-900);border:1px solid var(--line);border-radius:3px;color:var(--ink);font:500 14px var(--fs);padding:0 8px;user-select:text}
/* badges tab (badges/sv_badges.lua); chip style: badges/cl_badges.lua */
.b-new{margin:10px 10px 6px;min-height:38px;background:var(--bg-800)}
.b-slb{margin-top:0}.b-slb.on{border-color:var(--ink-muted);color:var(--ink)}
.b-slr{display:flex;flex-direction:column;gap:6px}
.b-sl{display:grid;grid-template-columns:140px 1fr;align-items:center;gap:10px}
.b-sl b{font:600 15px var(--fd);color:var(--ink);overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.b-row{--bs:26px}
.b-row .bd{cursor:pointer}
.b-who{--bs:56px;align-items:center}
.b-big{flex:none}
.b-pv{flex:1;min-width:0}
.b-pvn{font:700 24px/1.05 var(--fd);text-transform:uppercase}
.b-pvn small{margin-left:10px;font:600 13px var(--fd);color:var(--mut);letter-spacing:.06em}
.b-pvd{margin-top:4px;font-size:14px;color:var(--mut)}
.b-pvh{margin-top:4px;font:600 12px var(--fd);text-transform:uppercase;letter-spacing:.06em;color:var(--mut)}
.b-full{--bs:30px;flex:none}
.b-grid{display:grid;grid-template-columns:minmax(0,1fr) minmax(0,1.4fr);gap:10px}
.b-grid3{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:12px;margin-top:10px}
.b-grid label,.b-lab{display:flex;flex-direction:column;gap:4px;font:600 13px var(--fd);text-transform:uppercase;letter-spacing:.06em;color:var(--mut);margin-top:6px}
.b-grid label i,.b-lab i{font-style:normal;text-transform:none;letter-spacing:0;font-weight:500}
.b-grid input,.b-lab input,.b-lab textarea,.b-sw input{height:36px;background:var(--bg-800);border:1px solid var(--line);border-radius:3px;color:var(--ink);font:500 15px var(--fs);padding:0 10px;user-select:text;text-transform:none;letter-spacing:0}
.b-lab textarea{height:58px;padding:7px 10px;resize:vertical}
.b-small input{width:160px}
.b-k{display:block;margin:12px 0 6px;font:600 13px var(--fd);text-transform:uppercase;letter-spacing:.06em;color:var(--mut)}
.b-chips{display:flex;flex-wrap:wrap;gap:5px}
.b-chips button{min-height:32px;font-size:14px;background:transparent}
.b-chips button.on{background:var(--bg-700);border-color:var(--ink)}
.b-sw{display:flex;flex-wrap:wrap;gap:6px;align-items:center}
.b-sw button{width:30px;min-height:30px;height:30px;padding:0;background:var(--c);border:2px solid transparent}
.b-sw button.on{border-color:var(--ink);box-shadow:0 0 0 2px var(--bg-900) inset}
.b-sw input{width:110px;margin-left:6px;font-family:var(--fd)}
.b-ic{display:flex;flex-wrap:wrap;gap:6px}
.b-ic button{width:40px;height:40px;min-height:40px;padding:0;display:flex;align-items:center;justify-content:center;background:var(--bg-800);color:var(--mut)}
.b-ic button svg{width:22px;height:22px}
.b-ic button.on{color:var(--c);border-color:var(--c);background:var(--bg-700)}
.b-check{display:flex;align-items:center;gap:8px;margin-top:12px;font-size:14px}
.b-bar{display:flex;flex-wrap:wrap;gap:8px;padding:0 0 16px;margin-bottom:14px;border-bottom:1px solid var(--line)}
.b-danger{background:var(--alert);border-color:var(--alert);color:var(--on-role)}
.b-give{display:flex;gap:6px;align-items:center}
.b-give .search{margin:0;flex:1}
.b-pls{display:flex;flex-wrap:wrap;gap:5px;margin:8px 0 12px}
.b-pl{display:flex;align-items:center;gap:7px;min-height:32px;font-size:14px;background:transparent}
.b-pl b{color:var(--success);font-size:16px}
.b-own{display:flex;flex-direction:column;gap:4px}
.b-ow{display:flex;align-items:center;gap:10px;background:var(--bg-800);border:1px solid var(--line);border-radius:3px;padding:6px 10px}
.b-ow b{font:600 16px var(--fd)}
.b-ow span:not(.dot){flex:1;font-size:13px;color:var(--mut)}
.b-ow button{min-height:30px;font-size:13px}
/* logs tab */
.lg{flex:1;display:flex;min-width:0;min-height:0}
.lg-side{flex:0 0 218px;border-right:1px solid var(--line);overflow-y:auto;padding:10px 0}
.lg-cat{display:flex;align-items:center;gap:9px;width:100%;min-height:38px;padding:0 12px;background:none;border:0;border-left:3px solid transparent;border-radius:0;color:var(--mut);font-size:17px;text-align:left}
.lg-cat:hover{color:var(--ink);background:rgba(255,255,255,.03)}
.lg-cat.on{color:var(--ink);background:rgba(255,255,255,.06);border-left-color:var(--lc)}
.lg-cat i{flex:none;width:9px;height:9px;border-radius:2px;background:var(--lc)}
.lg-cat span{flex:1}
.lg-cat em{font:600 14px var(--fd);font-style:normal;color:var(--mut);font-variant-numeric:tabular-nums}
.lg-cat.warn em{color:var(--on-role);background:var(--warning);border-radius:2px;padding:0 6px}
.lg-types{padding:2px 0 8px}
.lg-types button{display:flex;width:100%;min-height:27px;padding:0 12px 0 33px;background:none;border:0;border-radius:0;color:var(--mut);font:500 13px var(--fs);text-align:left;justify-content:space-between;align-items:center;gap:8px}
.lg-types button:hover{color:var(--ink)}
.lg-types button.on{color:var(--ink);background:var(--bg-700)}
.lg-types button.z{opacity:.45}
.lg-types em{font-style:normal;font-variant-numeric:tabular-nums}
.lg-sep{height:1px;background:var(--line);margin:8px 12px}
.lg-mid{flex:1;display:flex;flex-direction:column;min-width:0;min-height:0;position:relative}
.lg-top{padding:10px 14px 0;flex:none}
.lg-find{display:flex;gap:6px}
.lg-find input{flex:1;min-width:0;height:36px;background:var(--bg-800);border:1px solid var(--line);border-radius:3px;color:var(--ink);font:500 15px var(--fs);padding:0 10px;user-select:text}
.lg-per{display:flex}
.lg-per button{border-radius:0;margin-left:-1px;font-size:14px;padding:0 10px;color:var(--mut);background:transparent}
.lg-per button.on{color:var(--ink);background:var(--bg-700)}
.lg-chips{display:flex;flex-wrap:wrap;gap:5px;padding-top:7px;min-height:33px;align-items:center;font-size:13px;color:var(--mut)}
.lg-chips button{min-height:26px;padding:0 8px;font-size:14px}
.lg-chips button b{color:var(--mut);margin-left:6px}
.lg-strip{display:flex;align-items:flex-end;gap:2px;height:38px;margin-top:6px;border-bottom:1px solid var(--line)}
.lg-strip button{flex:1;min-width:2px;height:100%;min-height:0;padding:0;background:none;border:0;border-radius:0;display:flex;flex-direction:column-reverse;gap:1px}
.lg-strip button:hover{background:rgba(255,255,255,.08)}
.lg-strip button.on{background:rgba(255,255,255,.16)}
.lg-strip u{display:block;background:var(--lc);min-height:2px}
.lg-ax{display:flex;justify-content:space-between;font:600 12px var(--fd);color:var(--mut);padding:2px 0 6px}
.lg-rows{flex:1;overflow-y:auto;min-height:0;border-top:1px solid var(--line)}
.lg-r{display:flex;gap:10px;align-items:flex-start;padding:7px 14px 7px 11px;border-left:3px solid transparent;border-bottom:1px solid rgba(46,56,66,.5);cursor:pointer;font-size:14px;line-height:1.35}
.lg-r:hover{background:rgba(255,255,255,.03)}
.lg-r.on{background:rgba(255,255,255,.07);border-left-color:var(--lc)}
.lg-r time{flex:none;width:40px;font:600 14px/19px var(--fd);color:var(--mut);font-variant-numeric:tabular-nums}
.lg-r>.ico{flex:none;width:19px;height:19px;color:var(--lc)}
.lg-r p{margin:0;flex:1;min-width:0;overflow-wrap:anywhere}
.lg-r small{display:block;font-size:13px;color:var(--mut)}
.lg-r .fl{color:var(--warning)}
.lg-n{font-weight:700;color:var(--c);cursor:pointer}
.lg-n:hover{text-decoration:underline}
.lg-round{padding:6px 14px;font:700 14px var(--fd);color:var(--mut);background:var(--bg-800);border-bottom:1px solid var(--line)}
.lg-new{position:absolute;left:50%;transform:translateX(-50%);bottom:14px;background:var(--ink);color:var(--on-role);border-color:var(--ink);box-shadow:0 4px 14px rgba(0,0,0,.5)}
.lg-live{color:var(--mut)}
.lg-live.on{color:var(--success)}
.lg-det{flex:0 0 400px;border-left:1px solid var(--line);overflow-y:auto;padding:14px 16px}
.lg-det h2{margin:0 0 2px;font:700 23px/1.1 var(--fd)}
.lg-det .d0{margin:0 0 12px;color:var(--mut);font-size:13px}
.lg-det h3{margin:16px 0 6px;font:700 16px var(--fd);color:var(--mut)}
.lg-key{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:1px;background:var(--line);border:1px solid var(--line);border-radius:3px;overflow:hidden}
.lg-key div{background:var(--bg-800);padding:7px 9px}
.lg-key b{display:block;font:700 22px/1.05 var(--fd);white-space:nowrap}
.lg-key span{font-size:12px;color:var(--mut);line-height:1.2;display:block}
.lg-fight{display:flex;gap:12px}
.lg-fight svg{flex:none;width:92px;height:200px}
.lg-hits{flex:1;min-width:0}
.lg-h{display:grid;grid-template-columns:42px minmax(0,1fr) 34px;gap:8px;align-items:center;font-size:13px;padding:3px 0}
.lg-h time{font:600 13px var(--fd);color:var(--mut)}
.lg-h .z b{font-weight:700}
.lg-h .z span{color:var(--mut)}
.lg-h em{font:700 15px var(--fd);font-style:normal;text-align:right}
.lg-bar{grid-column:2/4;height:6px;background:var(--bg-700);display:flex;border-radius:1px;overflow:hidden}
.lg-bar u{background:var(--success)}.lg-bar i{background:var(--armor)}
.lg-bar .l1{background:repeating-linear-gradient(45deg,var(--alert) 0 3px,transparent 3px 5px)}
.lg-facts{list-style:none;margin:0;padding:0;font-size:14px}
.lg-facts li{display:flex;gap:10px;justify-content:space-between;padding:5px 0;border-bottom:1px solid rgba(46,56,66,.6)}
.lg-facts li span:first-child{color:var(--mut);flex:none}
.lg-facts li span:last-child{text-align:right;overflow-wrap:anywhere}
.lg-do{display:flex;flex-wrap:wrap;gap:6px;margin-top:14px}
.lg-do button{min-height:34px}
.lg-do .lg-p{background:var(--ink);color:var(--on-role);border-color:var(--ink)}
.lg-ctx{border-top:1px solid var(--line);margin-top:4px}
.lg-ctx .lg-r{padding:5px 0;font-size:13px;border-left:0}
.lg-ctx .lg-r time{width:44px}
.lg-warnbox{border:1px solid var(--warning);border-radius:3px;padding:8px 10px;margin:12px 0 0;font-size:14px}
.lg-warnbox b{display:block;font:700 16px var(--fd);color:var(--warning)}
.lg-lock{padding:28px;max-width:560px;font-size:15px;line-height:1.5}
.lg-lock h2{font:700 24px var(--fd);margin:0 0 6px}
.lg-doss{display:flex;gap:18px;flex-wrap:wrap;padding:8px 0 4px;font:600 14px var(--fd);color:var(--mut)}
.lg-doss b{color:var(--ink);font-size:20px;margin-right:4px}
/* detections tab */
.dt .lg-side{flex-basis:264px}
.dt-n{display:inline-block;margin-left:7px;padding:0 6px;border-radius:2px;background:var(--alert);color:var(--on-role);font:700 13px/18px var(--fd)}
.dt-pad{padding:4px 14px}
.dt-cls{display:flex;gap:4px;padding:2px 12px 8px}
.dt-cls button{flex:1;min-height:30px;padding:0 4px;font-size:14px;color:var(--mut);background:transparent}
.dt-cls button.on{color:var(--on-role);background:var(--dc);border-color:var(--dc)}
.dt-p{display:grid;grid-template-columns:minmax(0,1fr) auto;gap:0 8px;width:100%;padding:8px 12px 8px 11px;background:none;border:0;border-left:3px solid transparent;border-bottom:1px solid rgba(46,56,66,.5);border-radius:0;text-align:left}
.dt-p:hover{background:rgba(255,255,255,.03)}
.dt-p.on{background:rgba(255,255,255,.07);border-left-color:var(--dc)}
.dt-p b{font:700 17px/1.2 var(--fd);overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.dt-p small{font:500 12px var(--fs);color:var(--mut)}
.dt-p span{grid-row:2;grid-column:1/3;font:500 13px/1.35 var(--fs);color:var(--dc)}
.dt-p time{font:600 13px/20px var(--fd);color:var(--mut)}
.dt-main{flex:1;min-width:0;overflow-y:auto;padding:16px 22px 22px}
.dt-top h2{margin:0;font:700 28px/1.1 var(--fd);overflow-wrap:anywhere}
.dt-top h2 small{font:500 13px var(--fs);color:var(--mut);margin-left:6px}
.dt-top p{margin:3px 0 0;font-size:14px;color:var(--mut)}
.dt-say{margin:14px 0 0;font:600 18px/1.3 var(--fd);color:var(--dc)}
.dt-done{margin:6px 0 0;font-size:14px;color:var(--mut)}
.dt-do{align-items:center;padding-bottom:16px;border-bottom:1px solid var(--line)}
.dt-gap{flex:1}
.dt-ban{color:var(--alert)}
.dt-f{padding:14px 0;border-bottom:1px solid var(--line)}
.dt-fh{display:flex;align-items:center;gap:10px;flex-wrap:wrap}
.dt-fh h3{margin:0;font:700 19px/1.2 var(--fd)}
.dt-fh em{font:700 15px var(--fd);font-style:normal}
.dt-fh time{margin-left:auto;font:600 14px var(--fd);color:var(--mut)}
.dt-tag{font:700 13px/19px var(--fd);padding:0 7px;border-radius:2px;color:var(--on-role);background:var(--dc)}
.dt-f p{margin:5px 0 0;font-size:15px;line-height:1.45;max-width:760px;overflow-wrap:anywhere}
.dt-f .dt-else{font-size:13px;color:var(--mut)}
.dt-f button{min-height:30px;margin-top:9px;font-size:14px}
.dt-none{max-width:480px;padding:20px 0}
.dt-none h2{margin:0 0 6px;font:700 24px var(--fd)}
.dt-g{margin:22px 0 4px;font:700 19px var(--fd);color:var(--dc)}
.dt-g small{margin-left:8px;font:500 13px var(--fs);color:var(--mut)}
.dt-c{display:flex;align-items:center;gap:8px 16px;flex-wrap:wrap;padding:8px 0;border-bottom:1px solid rgba(46,56,66,.6)}
.dt-c>div:first-child{flex:1 1 240px}
.dt-c b{display:block;font:700 17px/1.2 var(--fd)}
.dt-c span{font-size:13px;color:var(--mut)}
.dt-seg{display:flex;flex-wrap:wrap}
.dt-seg button{min-height:32px;padding:0 11px;margin-left:-1px;border-radius:0;font-size:14px;color:var(--mut);background:transparent}
.dt-seg button.on{color:var(--on-role);background:var(--ink);border-color:var(--ink);opacity:1}
.dt-seg button.on.r-kick,.dt-seg button.on.r-ban{background:var(--alert);border-color:var(--alert)}
.dt-p.on:hover:not(:disabled){border-left-color:var(--dc);border-bottom-color:rgba(46,56,66,.5)}
.tabs button{white-space:nowrap;padding:0 10px}
.ph .x{flex:none}
.dt-bans{display:flex;flex-wrap:wrap;gap:6px;align-items:center;padding:12px 0;border-bottom:1px solid var(--line);font-size:14px}
.dt-gp{display:block}
.dt-gp b{display:block;color:var(--dc)}
.dt-shots{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:18px 14px;padding-top:16px}
.dt-res{display:flex;flex-wrap:wrap;gap:8px 12px;align-items:center;padding:12px 0;border-bottom:1px solid var(--line);font-size:14px}
.dt-hint{font-size:13px;color:var(--mut)}
.dt-full{position:fixed;top:0;left:0;right:0;bottom:0;z-index:99;display:flex;align-items:center;justify-content:center;background:rgba(0,0,0,.92);cursor:pointer}
.dt-full img{max-width:100%;max-height:100%}
.dt-img{display:flex;align-items:center;justify-content:center;min-height:130px;margin-bottom:7px;background:var(--bg-800);border:1px solid var(--line);border-radius:3px;overflow:hidden}
.dt-img[data-dt]{cursor:pointer}
.dt-img img{display:block;width:100%}
.dt-img span{padding:12px;font-size:13px;color:var(--mut);text-align:center}
.dt-shot b{font:700 17px var(--fd)}
.dt-shot time{font:600 14px var(--fd);color:var(--mut)}
.dt-shot p{margin:2px 0 0;font-size:13px;color:var(--mut)}
.dt-shot p.fl{color:var(--warning)}
.dt-shot button{min-height:30px;margin-top:7px;font-size:14px}
/* titles tab (class titles, classes/sv_classes.lua) */
.t-row .n em{font-style:normal;color:var(--ink)}
.t-row .n em.au{color:var(--warning)}
.t-row .t-ed{font:700 12px var(--fd);color:var(--squad-1);border:1px solid var(--squad-1);border-radius:2px;padding:0 5px}
.t-seen{margin-left:auto;display:flex;gap:10px;align-items:flex-end}
.t-pl{min-width:150px;padding:5px 14px 7px;text-align:center;background:var(--bg-900);border-bottom:3px solid var(--c);border-radius:2px;opacity:.55}
.t-pl.on{opacity:1}
.t-pl small{display:block;font:600 13px/1.1 var(--fd);color:var(--mut);text-transform:uppercase}
.t-pl b{display:block;font:700 21px/1.1 var(--fd);color:var(--c);white-space:nowrap}
.t-pl span{display:block;font:600 14px/1.25 var(--fd);color:var(--ink);white-space:nowrap}
.t-pl span.au{color:var(--warning)}
.t-pl span.no{color:var(--mut)}
.t-line{margin:8px 0 0;font-size:13px;color:var(--mut)}
.t-pick{margin-top:10px}
.t-pick button.au{color:var(--warning)}
.t-cus{display:flex;gap:8px;align-items:center;margin-top:10px;flex-wrap:wrap}
.t-cus input{flex:1 1 220px;min-width:0;max-width:340px;height:36px;background:var(--bg-800);border:1px solid var(--line);border-radius:3px;color:var(--ink);font:500 15px var(--fs);padding:0 10px;user-select:text}
.t-side{font:700 15px var(--fd);color:var(--c);margin:14px 0 6px}
.t-side:first-of-type{margin-top:0}
.t-cl{display:grid;grid-template-columns:minmax(150px,1fr) minmax(0,1.25fr) minmax(0,1.25fr);gap:6px;margin-bottom:6px}
.t-pg{padding:7px 10px 7px 0}
.t-pg b{font:700 17px/1.1 var(--fd)}
.t-pg b i{font:600 12px var(--fd);color:var(--mut);margin-left:6px}
.t-pg span{display:block;font-size:12px;color:var(--mut);margin-top:3px}
.t-bar{position:relative;height:6px;background:var(--bg-700);margin-top:5px}
.t-bar i{position:absolute;left:0;top:0;bottom:0;background:var(--c)}
.t-bar u{position:absolute;top:-2px;bottom:-2px;width:2px;background:var(--bg-900)}
.t-tt{display:flex;align-items:center;gap:8px;background:var(--bg-800);border:1px solid var(--line);border-radius:3px;padding:6px 7px 6px 10px}
.t-tt div{flex:1;min-width:0}
.t-tt b{display:block;font:700 16px/1.15 var(--fd);color:var(--mut)}
.t-tt span{display:block;font-size:12px;line-height:1.3;color:var(--mut)}
.t-tt.own b{color:var(--ink)}.t-tt.own.au b{color:var(--warning)}
.t-tt.give,.t-tt.take{border-color:var(--squad-1)}
.t-tt.give span,.t-tt.take span{color:var(--squad-1)}
.t-tt.take b{text-decoration:line-through}
.t-tt button{min-height:30px;font-size:14px;padding:0 10px;flex:none}
/* guns tab (arccw/sv_gun_damage.lua) */
.gd{display:flex;flex-direction:column;flex:1;min-width:0;min-height:0}
.gd .view{padding-top:12px}
.gd-top{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:10px}
.gd-k{background:var(--bg-800);border:1px solid var(--line);border-radius:3px;padding:9px 12px 10px}
.gd-k.ch{border-color:var(--warning)}
.gd-k b{display:flex;justify-content:space-between;font:700 18px/1.1 var(--fd)}
.gd-k span{display:block;font-size:12px;color:var(--mut);margin:2px 0 6px}
.gd input[type=range]{width:100%;margin:0;height:20px;accent-color:var(--ink);cursor:pointer}
.gd input[type=range]:disabled{opacity:.4;cursor:default}
.gd-row{display:flex;align-items:center;gap:8px 18px;flex-wrap:wrap;margin:12px 0}
.gd-row .dt-seg{margin-left:1px}
.gd-row>div{display:flex;align-items:center;gap:8px;font:600 15px var(--fd);color:var(--mut)}
.gd-row label{display:flex;align-items:center;gap:8px;font:600 15px var(--fd);cursor:pointer}
.gd table{width:100%;border-collapse:collapse;table-layout:fixed}
.gd th{font:600 13px/1.15 var(--fd);color:var(--mut);text-align:center;padding:4px 6px;vertical-align:bottom}
.gd th:first-child,.gd td:first-child{text-align:left;padding-left:0}
.gd thead tr:first-child th{color:var(--ink);font-size:15px}
.gd td{border-top:1px solid rgba(46,56,66,.6);padding:7px 6px;text-align:center;font:700 18px var(--fd);white-space:nowrap}
.gd td small{font:600 13px var(--fd);color:var(--mut)}
.gd td .was{color:var(--mut);font-size:15px}
.gd td .now{color:var(--warning)}
.gd .sl{display:flex;align-items:center;gap:10px}
.gd .sl i{flex:none;width:52px;text-align:right;font:700 17px var(--fd);font-style:normal}
.gd .sl.ch i{color:var(--warning)}
.gd .use{border-left:1px solid var(--line)}
.gd-foot{display:flex;align-items:center;gap:10px;padding:10px 18px;border-top:1px solid var(--line);flex:none}
.gd-foot p{margin:0;font-size:13px;color:var(--mut);flex:1}
/* gifts tab (coins/sv_coins_gifts.lua) */
.gf{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:12px;align-items:start}
.gf-c{background:var(--bg-800);border:1px solid var(--line);border-radius:3px;padding:12px 14px 14px}
.gf-c h3{margin:0 0 10px;font:700 21px/1.1 var(--fd)}
.gf-now{min-height:104px;padding-bottom:12px}
.gf-now b{display:block;font:700 30px/1.05 var(--fd);font-variant-numeric:tabular-nums}
.gf-now b small{font:600 16px var(--fd);color:var(--mut)}
.gf-now p{margin:3px 0 0;font-size:14px;line-height:1.4;color:var(--mut);overflow-wrap:anywhere}
.gf-now p.w{color:var(--warning)}
.gf-now.off b{color:var(--mut);font-size:20px}
.gf-now button{margin-top:9px}
.gf h4{margin:0;padding:11px 0 8px;border-top:1px solid var(--line);font:700 16px/1.1 var(--fd)}
.gf h4 small{margin-left:6px;font:500 13px var(--fs);color:var(--mut)}
.gf-o{display:flex;flex-wrap:wrap;gap:5px;margin-bottom:8px}
.gf-o button{min-height:32px;padding:0 10px;font-size:14px;color:var(--mut);background:transparent}
.gf-o button.on{color:var(--on-role);background:var(--ink);border-color:var(--ink)}
.gf-go{margin-bottom:14px}
.gf-q{display:flex;align-items:center;gap:8px;padding:7px 0;border-top:1px solid rgba(46,56,66,.6)}
.gf-q div{flex:1;min-width:0}
.gf-q b{display:block;font:700 16px/1.2 var(--fd);overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.gf-q span{display:block;font-size:13px;color:var(--mut)}
.gf-q button{flex:none;min-height:30px;padding:0 10px;font-size:14px}
.gf button.sure{color:var(--alert);border-color:var(--alert)}
.gf-no{margin:0;font-size:14px;color:var(--mut)}
]==],
js = [==[
(function () {
var TEAM = { prisoner: ['Prisonnier', 'var(--prisoner)'], guard: ['Gardien', 'var(--guard)'], escaped: ['Évadé', 'var(--escaped)'], spectator: ['Spectateur', 'var(--ink-muted)'] };
var RES = [['wood', 'Bois'], ['plastic', 'Plastique'], ['metal', 'Métal'], ['hinge', 'Charnière'], ['gunpowder', 'Poudre'], ['glue', 'Colle'], ['cloth', 'Tissu'], ['wepkits', "Kit d'arme"], ['base', 'Base']];
var RN = {}; RES.forEach(function (r) { RN[r[0]] = r[1]; });
var TOOLS = [['weapon_jb_crowbar', 'Pied-de-biche'], ['weapon_jb_cutter', 'Grosse pince'], ['weapon_jb_hammer', 'Marteau'], ['weapon_jb_lockpick', 'Crochet'], ['weapon_jb_bomb', 'Bombe'], ['weapon_jb_keycard', "Carte d'accès"], ['weapon_jb_painkillers', 'Antidouleurs'], ['weapon_jb_cigarettes', 'Cigarettes']];
var GUNS = [['arccw_ur_deagle', 'Deagle'], ['arccw_ur_m1911', 'M1911'], ['arccw_ur_329', '329'], ['arccw_ur_ak', 'AK-47'], ['arccw_ur_g3', 'G3'], ['arccw_ur_mp5', 'MP5'], ['arccw_ur_aw', 'AW'], ['arccw_ur_spas12', 'SPAS-12'], ['arccw_ur_db', 'Double canon']];

var S = null, DEATHS = {}, STATS = null;
var tab = 'players', filter = 'all', q = '', sel = null, sub = 'refund', death = null, kev = 'start', mode = 'replace', give = {};
var off = {};

function $(s) { return document.querySelector(s); }
function esc(s) { return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]; }); }
function ico(k, c) { return window.jbIcon && window.JB_ICONS && JB_ICONS[k] ? jbIcon(k, c || 'ico') : '<svg class="' + (c || 'ico') + '" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><rect x="5" y="5" width="14" height="14" rx="2"/></svg>'; }
function can(p) { return !!(S && S.perms && S.perms[p]); }
function lock(p) { return can(p) ? '' : ' disabled'; }
function permLine(p) { return '<span class="perm' + (can(p) ? '' : ' no') + '">' + (can(p) ? 'Permission SAM ' : 'Il te manque la permission SAM ') + p + '</span>'; }
function mmss(s) { s = Math.max(0, Math.floor(s)); return Math.floor(s / 60) + ':' + ('0' + s % 60).slice(-2); }
function ago(s) { return s < 60 ? 'il y a ' + s + ' s' : s < 3600 ? 'il y a ' + Math.floor(s / 60) + ' min' : 'il y a ' + Math.floor(s / 3600) + ' h'; }
function req(o) { if (window.jb && jb.req) jb.req(JSON.stringify(o)); }
function act(o) { o.what = 'act'; req(o); }
function toast(m, ok) { var t = $('#toast'); t.textContent = m; t.className = 'toast show' + (ok === false ? ' bad' : ''); clearTimeout(toast.h); toast.h = setTimeout(function () { t.className = 'toast'; }, 2600); }
function pips(u, m) { var h = ''; for (var i = 0; i < m; i++) h += '<i class="' + (i < u ? 'f' : '') + '"></i>'; return '<span class="pips">' + h + '</span>'; }
function player() { if (!S) return null; for (var i = 0; i < S.players.length; i++) if (S.players[i].uid === sel) return S.players[i]; return null; }

// ---------- players ----------
function listHTML() {
  var ps = S.players.filter(function (p) { return (filter === 'all' || (filter === 'dead' ? !p.alive : p.t === filter)) && p.n.toLowerCase().indexOf(q.toLowerCase()) >= 0; });
  return '<div class="list"><input class="search" id="q" placeholder="Chercher un joueur" value="' + esc(q) + '">' +
    '<div class="chips">' + [['all', 'Tous'], ['prisoner', 'Prisonniers'], ['guard', 'Gardiens'], ['escaped', 'Évadés'], ['dead', 'Morts']].map(function (f) { return '<button data-f="' + f[0] + '" class="' + (filter === f[0] ? 'on' : '') + '">' + f[1] + '</button>'; }).join('') + '</div>' +
    '<div class="rows">' + ps.map(function (p) {
      return '<button class="pr' + (p.uid === sel ? ' on' : '') + '" data-p="' + p.uid + '" style="--c:' + TEAM[p.t][1] + '"><span class="dot"></span><span class="n">' + esc(p.n) + '<small>' + TEAM[p.t][0] + '</small></span>' +
        (p.pending ? '<span class="flag" title="Mort(s) à rembourser ce round">' + p.pending + '</span>' : '') +
        '<span class="st' + (p.alive ? '' : ' dead') + '">' + (p.alive ? p.hp + ' PV' : 'Mort') + '</span></button>';
    }).join('') + (ps.length ? '' : '<p class="empty" style="padding:0 12px">Aucun joueur.</p>') + '</div></div>';
}

function whoHTML(p) {
  var n = DEATHS[p.key] ? DEATHS[p.key].length : 0;
  return '<div class="who" style="--c:' + TEAM[p.t][1] + '"><div class="av">' + esc(p.n.charAt(0).toUpperCase()) + '</div><div><h2>' + esc(p.n) + '<small>' + esc(p.sid) + '</small></h2><span class="tag">' + TEAM[p.t][0] + '</span> <span class="perm">' + (p.alive ? 'En vie' : 'Mort') + ' · ' + p.money + ' $</span></div>' +
    '<div class="bars"><div class="bar">Vie ' + p.hp + '<i><b style="width:' + Math.min(100, p.hp) + '%;background:var(--success)"></b></i></div><div class="bar">Kevlar ' + p.ar + '<i><b style="width:' + Math.min(100, p.ar) + '%;background:var(--armor)"></b></i></div></div></div>' +
    '<div class="sub" style="--c:' + TEAM[p.t][1] + '">' + [['refund', 'Remboursement' + (n ? ' (' + n + ')' : '')], ['actions', 'Actions'], ['give', 'Donner']].map(function (s) { return '<button data-s="' + s[0] + '" class="' + (sub === s[0] ? 'on' : '') + '">' + s[1] + '</button>'; }).join('') + '</div>';
}

function refundHTML(p) {
  var list = DEATHS[p.key];
  if (!list) return '<p class="empty">Chargement des morts…</p>';
  if (!list.length) return '<p class="empty">Aucune mort enregistrée pour ce joueur depuis le changement de map. Les 5 dernières morts de chaque joueur sont gardées.</p>';
  var d = null;
  list.forEach(function (x) { if (x.id === death) d = x; });
  if (!d) { d = list[0]; death = d.id; }
  var done = !!d.refunded;
  function sec(key, title, extra, inner, forceOff) {
    var isOff = forceOff || off[d.id + key];
    return '<div class="sec' + (isOff ? ' off' : '') + '"><label><input type="checkbox" data-sec="' + key + '"' + (isOff ? '' : ' checked') + (done || forceOff ? ' disabled' : '') + '>' + title + '<em>' + extra + '</em></label><div class="in">' + inner + '</div></div>';
  }
  var h = '<div class="rf"><div class="deaths">' + list.map(function (x) {
    var st = x.refunded ? '<span class="s ok">Remboursé</span>' : !x.current ? '<span class="s">Round ' + x.round + '</span>' : '<span class="s todo">À traiter</span>';
    return '<button class="dc' + (x.id === d.id ? ' on' : '') + (x.current ? '' : ' old') + '" data-d="' + x.id + '">' + st + '<b>' + esc(x.clock.slice(0, 5)) + ' · ' + esc(x.killer) + '</b><span>' + ago(x.ago) + (x.how ? ' · ' + esc(x.how) : '') + '</span></button>';
  }).join('') + '<p class="perm">5 dernières morts par joueur, effacées au changement de map.</p></div>';

  h += '<div class="snap"><p class="ctx">Mort à <b>' + esc(d.clock) + '</b>, round ' + d.round + ', tué par <b' + (d.killerTeam ? ' style="color:' + TEAM[d.killerTeam][1] + '"' : '') + '>' + esc(d.killer) + '</b>' + (d.how ? ' (' + esc(d.how) + ')' : '') + '.' +
    (d.current ? '' : ' <span class="k">Autre round : son équipement a déjà été remis à zéro depuis.</span>') + '</p>';
  var w = d.weapons.map(function (x) {
    var fate = x.fate === 'floor' ? '<span class="fate">Au sol : retiré du sol si tu le rends</span>' :
      x.fate === 'taken' ? '<span class="fate no">Ramassé par ' + esc(x.by) + ' : pas rendu</span>' :
      x.fate === 'self' ? '<span class="fate">Il l’a déjà récupéré</span>' : '';
    return '<div class="it' + (x.fate === 'taken' ? ' gone' : '') + '">' + ico(x.icon) + '<div><b>' + esc(x.name) + '</b>' + (x.uses != null ? '<span>' + x.uses + ' / ' + x.max + ' utilisations</span>' : '') + fate +
      (x.atts.length ? '<div class="atts">' + x.atts.map(function (a) { return '<span class="att">' + esc(a) + '</span>'; }).join('') + '</div>' : '') + '</div>' + (x.uses != null ? pips(x.uses, x.max) : '') + '</div>';
  }).join('');
  h += w ? sec('weap', 'Armes et outils', d.weapons.length + ' objet(s), usure et attachements montés compris', w) : '<p class="hint">Aucune arme ni outil sur lui.</p>';
  function matChips(m) { return Object.keys(m || {}).filter(function (k) { return m[k] > 0; }).map(function (k) { return '<span class="mat">' + ico(k) + esc(RN[k] || k) + ' <b>×' + m[k] + '</b></span>'; }).join(''); }
  var lost = matChips(d.matsLost), kept = matChips(d.matsKept);
  if (lost) h += sec('mats', 'Matériaux perdus', 'pris par la mort (tué par un gardien)', lost);
  if (kept) h += sec('kept', 'Matériaux gardés', 'il les a encore (team kill) : rien à rendre', kept, true);
  if (d.pocket.length) h += sec('pocket', 'Attachements en poche', 'pas montés sur une arme', d.pocket.map(function (a) { return '<span class="att" style="font-size:14px;padding:2px 8px">' + esc(a) + '</span>'; }).join(''));
  h += sec('kev', 'Kevlar', 'au moment de la mort il vaut souvent 0',
    '<div class="kv"><label class="' + (kev === 'start' ? 'sel' : '') + '"><input type="radio" name="kev" value="start"' + (kev === 'start' ? ' checked' : '') + (done ? ' disabled' : '') + '><b>' + d.armorStart + '</b><span>Début du combat<br>avant le premier tir reçu</span></label>' +
    '<label class="' + (kev === 'fatal' ? 'sel' : '') + '"><input type="radio" name="kev" value="fatal"' + (kev === 'fatal' ? ' checked' : '') + (done ? ' disabled' : '') + '><b>' + d.armorFatal + '</b><span>Juste avant le coup fatal</span></label></div>');
  if (d.money) h += sec('money', 'Argent', 'perdu à la mort', '<span class="mat">' + ico('money') + '<b>' + d.money + ' $</b></span>');
  var perm = d.current ? 'jb_refund' : 'jb_refund_old';
  h += '<div class="go">' + (done ? '<span class="done">Remboursé par ' + esc(d.refunded.by) + ' à ' + esc(d.refunded.at) + '. Une mort ne se rembourse qu’une fois.</span>' :
    '<div class="mode"><label><input type="radio" name="mode" value="replace"' + (mode === 'replace' ? ' checked' : '') + '>Remplacer ce qu’il porte</label><label><input type="radio" name="mode" value="add"' + (mode === 'add' ? ' checked' : '') + '>Ajouter par-dessus</label></div>' +
    '<button class="primary" id="refund"' + lock(perm) + '>' + (p.alive ? 'Rembourser' : 'Rembourser à la réapparition') + '</button>') + '</div>' + permLine(perm) + '</div></div>';
  return h;
}

function actionsHTML(p) {
  function r(t) { return '<button class="r' + (p.t === t ? ' cur' : '') + '" style="--c:' + TEAM[t][1] + '" data-a="setteam" data-team="' + t + '"' + lock('jb_setteam') + '>' + TEAM[t][0] + '</button>'; }
  function b(a, label, perm, cls) { return '<button data-a="' + a + '"' + (cls ? ' class="' + cls + '"' : '') + lock(perm) + '>' + label + '</button>'; }
  return '<div class="grp"><h3>Rôle ' + permLine('jb_setteam') + '</h3><div class="btns">' + r('prisoner') + r('guard') + r('escaped') + '</div><p class="hint">' +
    (S.hasExit ? 'Évadé = téléporté au point de sortie puis compté comme une vraie évasion (victoire « Dehors »).' : 'Évadé = compté comme une vraie évasion, sur place : aucun point de sortie configuré (commande jb_admin_exitpos).') +
    ' Un changement de camp le fait réapparaître avec l’équipement de son nouveau rôle.</p></div>' +
    '<div class="grp"><h3>Téléportation ' + permLine('jb_teleport') + '</h3><div class="btns">' + b('tp_goto', 'Aller vers lui', 'jb_teleport') + b('tp_bring', 'L’amener à moi', 'jb_teleport') + b('tp_cell', 'Renvoyer à son spawn', 'jb_teleport') + b('tp_return', 'Retour à sa position d’avant', 'jb_teleport') + '</div></div>' +
    '<div class="grp"><h3>État ' + permLine('jb_give') + '</h3><div class="btns">' + b('heal', 'Soigner', 'jb_give') + b('armor', 'Kevlar 100', 'jb_give') + b('disarm', 'Désarmer', 'jb_give') + b('kill', 'Tuer', 'jb_kill', 'danger') + '</div><p class="hint">Désarmer = même effet que les menottes : armes et outils tombent au sol, il garde ses matériaux. Tuer demande la permission jb_kill.</p></div>';
}

function giveHTML(p) {
  var total = 0; Object.keys(give).forEach(function (k) { total += give[k]; });
  return '<div class="grp"><h3>Matériaux ' + permLine('jb_give') + '</h3><div class="give">' + RES.map(function (r) {
    return '<div class="step">' + ico(r[0]) + '<span>' + r[1] + '</span><button data-g="' + r[0] + '" data-v="-1">−</button><b>' + (give[r[0]] || 0) + '</b><button data-g="' + r[0] + '" data-v="1">+</button></div>';
  }).join('') + '</div><div class="btns" style="margin-top:8px"><button id="givemats"' + (total && can('jb_give') ? '' : ' disabled') + '>Donner' + (total ? ' ' + total + ' matériau' + (total > 1 ? 'x' : '') : '') + '</button><button id="clrmats">Vider</button></div></div>' +
    '<div class="grp"><h3>Outils et objets</h3><div class="btns">' + TOOLS.map(function (t) { return '<button data-w="' + t[0] + '"' + lock('jb_give') + '>' + t[1] + '</button>'; }).join('') + '</div><p class="hint">Outils neufs (usure pleine). Si sa limite est atteinte, l’objet est posé à ses pieds.</p></div>' +
    '<div class="grp"><h3>Armes</h3><div class="btns">' + GUNS.map(function (t) { return '<button data-w="' + t[0] + '"' + lock('jb_give') + '>' + t[1] + '</button>'; }).join('') + '</div></div>' +
    '<div class="grp"><h3>Argent</h3><div class="btns">' + [50, 100, 500, 1000].map(function (v) { return '<button data-m="' + v + '"' + lock('jb_give') + '>+' + v + ' $</button>'; }).join('') + '</div><p class="hint">Ne compte pas dans les quêtes ni dans les statistiques.</p></div>' +
    '<div class="grp"><h3>Coins ' + permLine('jb_coins') + '</h3>' + (p.coins == null ? '<p class="hint">Un bot n’a pas de coins.</p></div>' :
      '<div class="btns">' + [50, 100, 500, 1000, -100, -500].map(function (v) { return '<button data-c="' + v + '"' + (v < 0 && p.coins < -v ? ' disabled' : lock('jb_coins')) + '>' + (v > 0 ? '+' : '−') + Math.abs(v) + '</button>'; }).join('') +
      '</div><p class="hint">Solde : <b>' + p.coins + '</b>. Gardés pour toujours. Un autre montant : /jbcoins pseudo montant.</p></div>') + xpHTML(p);
}
var xpn = ''; // free amount being typed
function xpHTML(p) {
  function b(at, v, off, unit) { return '<button ' + at + '="' + v + '"' + (off ? ' disabled' : lock('jb_xp')) + '>' + (v > 0 ? '+' : '−') + tnum(Math.abs(v)) + (unit || '') + '</button>'; }
  var x = p.xp, c = p.cls;
  var h = '<div class="grp"><h3>XP du joueur ' + permLine('jb_xp') + '</h3>';
  if (!x) h += '<p class="hint">Sa progression n’est pas encore chargée.</p></div>';
  else h += '<div class="btns">' + [100, 500, 1000, 5000, -100, -500, -1000, -5000].map(function (v) { return b('data-xp', v, v < 0 && !x.n); }).join('') + '</div>' +
    '<div class="b-give" style="margin-top:8px;max-width:420px"><input class="search" id="xpn" maxlength="7" placeholder="Autre montant" value="' + esc(xpn) + '"' + lock('jb_xp') + '>' +
    '<button data-xpn="1"' + lock('jb_xp') + '>Donner</button><button data-xpn="-1"' + (x.n ? lock('jb_xp') : ' disabled') + '>Retirer</button></div>' +
    '<p class="hint">Niveau <b>' + x.lv + '</b>, ' + tnum(x.i) + ' / ' + tnum(x.need) + ' XP avant le suivant. Total : <b>' + tnum(x.n) + '</b> XP. Le Double XP ne s’applique pas ici.</p></div>';
  h += '<div class="grp"><h3>Niveau de classe ' + permLine('jb_xp') + '</h3>';
  if (!c) return h + '<p class="hint">Il ne joue aucune classe en ce moment.</p></div>';
  return h + '<div class="btns">' + [1, 5, -1, -5].map(function (v) { return b('data-xc', v, v > 0 ? c.lv >= c.max : !c.n, Math.abs(v) > 1 ? ' niveaux' : ' niveau'); }).join('') + '</div>' +
    '<p class="hint"><b>' + esc(c.name) + '</b>, niveau <b>' + c.lv + '</b> (' + tnum(c.n) + ' ' + esc(c.unit) + '). Donner un niveau donne aussi ses titres et ses coins. Le retirer les laisse au joueur.</p></div>';
}

// ---------- server ----------
function serverHTML() {
  var w = S.world;
  function b(a, label, perm, st) { return '<button data-a="' + a + '"' + (st ? ' class="r" style="--c:' + st + '"' : '') + lock(perm) + '>' + label + '</button>'; }
  return '<div class="view"><div class="grp"><h3>Round ' + permLine('jb_round') + '</h3><div class="btns">' + b('end_prisoners', 'Finir : prisonniers gagnent', 'jb_round', 'var(--prisoner)') + b('end_guards', 'Finir : gardiens gagnent', 'jb_round', 'var(--guard)') + b('restart', 'Relancer le round', 'jb_round') + b('add_time', '+5 min', 'jb_round') +
    '</div><p class="hint">Relancer = nouveau round tout de suite : équipes retirées au sort, équipement et carte remis à zéro.</p></div>' +
    '<div class="grp"><h3>Carte ' + permLine('jb_world') + '</h3><div class="btns">' + b('repair_all', 'Réparer les obstacles (' + w.broken + ' cassé' + (w.broken > 1 ? 's' : '') + ')', 'jb_world') + b('remove_bombs', 'Retirer les bombes posées (' + w.bombs + ')', 'jb_world') + b('clean_floor', 'Nettoyer le sol (' + w.floor + ' objet' + (w.floor > 1 ? 's' : '') + ')', 'jb_world') + '</div></div>' +
    '<div class="grp"><h3>Outils de test</h3><div class="btns">' + b('respawn_rocks', 'Faire réapparaître les rochers', 'jb_world') + '</div><p class="hint">Les rochers reviennent seuls 60 s après avoir été cassés : utile seulement pour tester.</p></div></div>';
}

// ---------- stats ----------
function statsHTML() {
  var s = STATS;
  if (!s) return '<div class="view empty">Chargement des statistiques…</div>';
  var t = s.totals, p = s.prev, kills = t.killsGuards + t.killsPrisoners;
  function tile(label, v, sub, pv) { return '<div class="tile"><small>' + label + '</small><b>' + v + '</b>' + (sub ? '<span>' + sub + '</span>' : '') + (p && pv != null ? '<span>Round préc. : ' + pv + '</span>' : '') + '</div>'; }
  var h = '<div class="view"><div class="sh"><h2>Round ' + s.id + '</h2><span>' + (s.active ? mmss(s.elapsed) + ' écoulées sur ' + mmss(s.duration) : 'entre deux rounds') + ' · ' + t.prisoners + ' prisonniers contre ' + t.guards + ' gardiens</span></div>';
  h += '<div class="tiles">' +
    tile('Éliminations', kills, '<i style="--c:var(--guard)"></i>Gardiens ' + t.killsGuards + ' · <i style="--c:var(--prisoner)"></i>Prisonniers ' + t.killsPrisoners, p && p.kills) +
    tile('Matériaux ramassés', t.mats, 'sur la carte', p && p.mats) +
    tile('Obstacles cassés', t.broken, t.repaired + ' réparé' + (t.repaired > 1 ? 's' : '') + ' par les gardiens', p && p.broken) +
    tile('Évasions', t.escapes, 'Dehors en ce moment : ' + (S ? S.round.outside + ' / ' + S.round.need : '—'), p && p.escapes) +
    tile('Argent gagné', t.moneyEarned + ' $', t.moneySpent + ' $ dépensés au distributeur', p && (p.moneyEarned + ' $')) +
    tile('Fabrications', t.crafts, t.disarms + ' désarmement' + (t.disarms > 1 ? 's' : '') + ' · ' + t.tased + ' tasés', p && p.crafts) + '</div>';

  // small multiples, one shared minute axis
  var per = s.perMin || [];
  function row(label, idx) {
    var max = 1, sum = 0; per.forEach(function (b) { max = Math.max(max, b[idx]); sum += b[idx]; });
    return '<div class="sm"><span>' + label + '</span><div class="cl">' + per.map(function (b, i) {
      var v = b[idx];
      return '<i class="' + (v ? '' : 'z') + (i === per.length - 1 ? ' now' : '') + '" style="height:' + (v ? Math.max(4, v / max * 100) : 100) + '%" data-tip="Minute ' + (i + 1) + ' : ' + v + ' ' + label.toLowerCase() + '"></i>';
    }).join('') + '</div><em>' + sum + '</em></div>';
  }
  h += '<div class="cols"><div><div class="card"><h3>Rythme du round</h3><p class="d">Une barre par minute, survole pour le détail.</p>' +
    (per.length ? row('Matériaux', 0) + row('Éliminations', 1) + row('Obstacles', 2) + '<div class="ax"><span></span><div><span>min 1</span><span>min ' + per.length + '</span></div><span></span></div>' : '<p class="empty">Pas encore de données.</p>') + '</div>';

  // players table
  h += '<div class="card"><h3>Joueurs du round</h3><p class="d">Classés par activité : éliminations, obstacles, matériaux.</p>' + (s.players.length ?
    '<table class="pt"><tr><th>Joueur</th><th>Élim.</th><th>Morts</th><th>Matériaux</th><th>Obstacles</th><th>Argent</th></tr>' + s.players.slice(0, 12).map(function (r) {
      return '<tr><td><span class="dot" style="--c:' + TEAM[r.t][1] + '"></span>' + esc(r.n) + '</td><td>' + r.k + '</td><td>' + r.d + '</td><td>' + r.mats + '</td><td>' + (r.t === 'guard' ? r.repaired + ' rép.' : r.broken) + '</td><td>' + r.money + ' $</td></tr>';
    }).join('') + '</table>' : '<p class="empty">Personne n’a encore rien fait.</p>') + '</div></div>';

  // right column
  h += '<div><div class="card"><h3>Qui tue qui</h3><p class="d">Éliminations de ce round par camp du tueur.</p>' + (kills ?
    '<div class="splitl"><span style="color:var(--guard)">Gardiens <b>' + t.killsGuards + '</b></span><span style="color:var(--prisoner)"><b>' + t.killsPrisoners + '</b> Prisonniers</span></div>' +
    '<div class="split">' + (t.killsGuards ? '<div style="--c:var(--guard);flex:' + t.killsGuards + '" data-tip="Tués par les gardiens : ' + t.killsGuards + '"></div>' : '') + (t.killsPrisoners ? '<div style="--c:var(--prisoner);flex:' + t.killsPrisoners + '" data-tip="Tués par les prisonniers : ' + t.killsPrisoners + '"></div>' : '') + '</div>' +
    '<p class="d">' + t.otherDeaths + ' autre' + (t.otherDeaths > 1 ? 's' : '') + ' mort' + (t.otherDeaths > 1 ? 's' : '') + ' (chute, bombe, suicide).</p>' : '<p class="empty">Aucune élimination.</p>') + '</div>';
  var mmax = 1; s.mats.forEach(function (m) { mmax = Math.max(mmax, m.n); });
  h += '<div class="card"><h3>Matériaux par type</h3><p class="d">Ramassés sur la carte ce round.</p>' + s.mats.slice().sort(function (a, b) { return b.n - a.n; }).map(function (m) {
    return '<div class="hb"><span>' + esc(m.name) + '</span><div><i style="width:' + (m.n / mmax * 100) + '%"></i></div><em>' + m.n + '</em></div>';
  }).join('') + '</div>';
  h += '<div class="card"><h3>Ce qui se passe</h3><p class="d">Derniers événements du round.</p>' + (s.events.length ? '<ul class="ev">' + s.events.map(function (e) {
    var c = e.kind === 'guard' ? 'var(--guard)' : e.kind === 'prisoner' ? 'var(--prisoner)' : e.kind === 'escaped' ? 'var(--escaped)' : e.kind === 'success' ? 'var(--success)' : 'var(--ink-muted)';
    return '<li><time>' + mmss(e.t) + '</time><span class="dot" style="--c:' + c + '"></span>' + esc(e.text) + '</li>';
  }).join('') + '</ul>' : '<p class="empty">Rien pour l’instant.</p>') + '</div></div></div></div>';
  return h;
}

// ---------- warnings (server: sv_admin_warns.lua) ----------
var W = null, WH = {}, wsel = null, wfilter = 'all', wq = '', wg = 'major', wr = null, wnote = '', wrev = null;
var WTYPING = { wnote: 1, wq: 1, wsid: 1, wrevr: 1 };

function wcan(p) { return !!(W && W.perms && W.perms[p]); }
function wlvl(k) { return W.levels[k] || { name: k, pts: 0, days: 0, color: 'var(--ink-muted)', reasons: [] }; }
function wthColor(t) { return t.kind === 'kick' ? 'var(--warning)' : 'var(--alert)'; }
function wdur(m) { return m >= 1440 ? Math.floor(m / 1440) + (m >= 2880 ? ' jours' : ' jour') : m >= 60 ? Math.floor(m / 60) + ' h' : m + ' min'; }
function wsname(t) { return t.kind === 'kick' ? 'Kick' : 'Ban ' + (t.minutes >= 1440 ? Math.floor(t.minutes / 1440) + ' j' : Math.floor(t.minutes / 60) + ' h'); }
function wpcol(n) { var c = 'var(--ink-muted)'; W.thresholds.forEach(function (t) { if (n >= t.at) c = wthColor(t); }); return n ? c : 'var(--line)'; }
function wnext(n) { for (var i = 0; i < W.thresholds.length; i++) if (n < W.thresholds[i].at) return W.thresholds[i]; return null; }
function wsanction(before, after) {
  var hit = null, th = W.thresholds;
  th.forEach(function (t) { if (before < t.at && after >= t.at) hit = t; });
  if (!hit && th.length && after >= th[0].at) hit = th[0];
  return hit;
}
function wago(s) { return s < 60 ? 'à l’instant' : s < 86400 ? ago(s) : 'il y a ' + Math.floor(s / 86400) + ' j'; }
function wleft(s) { return s >= 86400 ? Math.floor(s / 86400) + ' j' : Math.max(1, Math.floor(s / 3600)) + ' h'; }
function wplayer() { if (!W) return null; for (var i = 0; i < W.players.length; i++) if (W.players[i].key === wsel) return W.players[i]; return null; }
function wcanLevel(k) { return wcan(wlvl(k).perm); }

function wgauge(n, add) {
  var th = W.thresholds, M = Math.max(th.length ? th[th.length - 1].at + 3 : 10, 18), after = n + add;
  var pc = function (v) { return Math.min(100, v / M * 100); };
  return '<div class="w-gauge"><div class="w-gl"><span>Points actifs</span><span><b>' + n + '</b>' + (add ? ' <span class="w-mut">→ ' + after + '</span>' : '') + '</span></div>' +
    '<div class="w-gt"><div class="w-f" style="width:' + pc(n) + '%;background:' + wpcol(n) + '"></div>' +
    (add ? '<div class="w-add" style="left:' + pc(n) + '%;width:' + Math.max(0, pc(after) - pc(n)) + '%;--pc:' + wpcol(after) + '"></div>' : '') +
    th.map(function (t) { return '<div class="w-tk" style="left:' + pc(t.at) + '%"></div>'; }).join('') + '</div>' +
    '<div class="w-gk">' + th.map(function (t) { return '<span class="' + (after >= t.at ? 'hit' : '') + '" style="left:' + pc(t.at) + '%">' + t.at + ' · ' + wsname(t) + '</span>'; }).join('') + '</div></div>';
}

function wlistRows() {
  var ps = W.players.filter(function (p) {
    var nx = wnext(p.pts);
    if (wq && p.n.toLowerCase().indexOf(wq.toLowerCase()) < 0 && p.sid.indexOf(wq) < 0) return false;
    if (wfilter === 'warned') return p.total > 0;
    if (wfilter === 'risk') return p.pts > 0 && nx && nx.at - p.pts <= 3;
    if (wfilter === 'off') return !p.on;
    return true;
  });
  return ps.map(function (p) {
    var tm = TEAM[p.t] || ['Hors ligne', 'var(--ink-muted)'];
    return '<button class="pr' + (p.key === wsel ? ' on' : '') + '" data-wp="' + esc(p.key) + '" style="--c:' + tm[1] + '"><span class="dot' + (p.on ? '' : ' w-off') + '"></span><span class="n">' + esc(p.n) +
      '<small>' + (p.on ? tm[0] : 'Hors ligne') + ' · ' + p.total + ' avert.</small></span><span class="w-pts' + (p.pts ? '' : ' zero') + '" style="--pc:' + wpcol(p.pts) + '">' + p.pts + ' pt' + (p.pts > 1 ? 's' : '') + '</span></button>';
  }).join('') || '<p class="empty" style="padding:0 12px">Aucun joueur.</p>';
}

function warnsHTML() {
  if (!W) return '<div class="view empty">Chargement…</div>';
  var h = '<div class="list"><input class="search" id="wq" placeholder="Chercher un joueur" value="' + esc(wq) + '">' +
    '<div class="chips">' + [['all', 'Tous'], ['warned', 'Avertis'], ['risk', 'Proches d’un palier'], ['off', 'Hors ligne']].map(function (f) {
      return '<button data-wf="' + f[0] + '" class="' + (wfilter === f[0] ? 'on' : '') + '">' + f[1] + '</button>'; }).join('') + '</div>' +
    '<div class="rows">' + wlistRows() + '</div>' +
    '<div class="w-find"><input id="wsid" placeholder="SteamID d’un joueur hors ligne"><button id="wfind">Ouvrir</button></div></div>';
  var p = wplayer();
  if (!p) return h + '<div class="main"><div class="view empty">Choisis un joueur dans la liste, ou ouvre le casier d’un joueur hors ligne avec son SteamID.</div></div>';
  var hist = WH[p.key], n = hist ? hist.points : p.pts, L = wlvl(wg), ok = wcanLevel(wg), add = ok ? L.pts : 0, s = wsanction(n, n + add);
  var tm = TEAM[p.t] || ['Hors ligne', 'var(--ink-muted)'];
  if (wr && wr !== '__other' && L.reasons.indexOf(wr) < 0) wr = null;
  var list = hist ? hist.list : null, act = list ? list.filter(function (w) { return w.active; }).length : 0;
  h += '<div class="main"><div class="who" style="--c:' + tm[1] + '"><div class="av">' + esc(p.n.charAt(0).toUpperCase()) + '</div><div><h2>' + esc(p.n) + '<small>' + esc(p.sid) + '</small></h2>' +
    '<span class="tag">' + (p.on ? tm[0] : 'Hors ligne') + '</span> <span class="perm">' + (list ? list.length + ' avertissement(s) au total, ' + act + ' actif(s)' : '') + '</span></div>' + wgauge(n, add) + '</div><div class="view">';

  // new warning
  h += '<div class="w-sec"><h3>Nouvel avertissement <em>' + (p.on ? 'Le joueur le voit en plein écran.' : 'Hors ligne : il le verra à sa prochaine connexion. Pas de kick, mais un ban s’applique.') + '</em></h3>';
  if (!wcan('jb_warn') && !wcan('jb_warn_severe')) {
    h += '<p class="perm no">Il te manque la permission SAM jb_warn.</p></div>';
  } else {
    h += '<div class="w-grav">' + W.order.map(function (k) {
      var x = wlvl(k), lk = !wcanLevel(k);
      return '<button class="w-gv' + (wg === k ? ' on' : '') + (lk ? ' lock' : '') + '" data-wg="' + k + '" style="--gc:' + x.color + '"><b>' + esc(x.name) + '</b><span>+' + x.pts + ' pt' + (x.pts > 1 ? 's' : '') + ' · expire après ' + x.days + ' j' + (lk ? ' · permission ' + esc(x.perm) : '') + '</span></button>';
    }).join('') + '</div>';
    h += '<div class="w-reasons" style="--gc:' + L.color + '">' + L.reasons.map(function (r) { return '<button data-wr="' + esc(r) + '" class="' + (wr === r ? 'on' : '') + '">' + esc(r) + '</button>'; }).join('') +
      '<button data-wr="__other" class="' + (wr === '__other' ? 'on' : '') + '">Autre…</button></div>';
    h += '<textarea id="wnote" maxlength="200" placeholder="' + (wr === '__other' ? 'Motif (obligatoire)' : 'Détail pour le staff et le joueur (facultatif) : où, quand, preuve') + '">' + esc(wnote) + '</textarea>';
    var txt;
    if (!ok) txt = '<span class="perm no">Il te manque la permission SAM ' + esc(L.perm) + ' pour un avertissement ' + esc(L.name.toLowerCase()) + '.</span>';
    else {
      txt = esc(p.n) + ' passe de <b>' + n + '</b> à <b>' + (n + add) + ' points</b>. ';
      if (s) {
        if (s.kind === 'kick' && !p.on) txt += 'Kick prévu, mais il est hors ligne : rien ne se passe.';
        else txt += '<b style="color:' + wthColor(s) + '">' + (s.kind === 'kick' ? 'Kick automatique' : 'Ban automatique de ' + wdur(s.minutes)) + (s.examine ? ', marqué à examiner' : '') + '</b> dès la validation.';
      } else { var nx = wnext(n + add); txt += 'Pas de sanction automatique' + (nx ? ' ; prochain palier à ' + nx.at + ' pts (' + wsname(nx) + ')' : '') + '.'; }
    }
    h += '<div class="w-cons"><p>' + txt + '</p><button class="w-go" id="wgo" style="--gc:' + L.color + '"' + (wready() ? '' : ' disabled') + '>Avertir ' + esc(p.n) + '</button></div></div>';
  }

  // history
  h += '<div class="w-sec"><h3>Historique <em>Les points expirés ou annulés ne comptent plus mais restent visibles.</em></h3>';
  if (!list) h += '<p class="empty">Chargement…</p>';
  else if (!list.length) h += '<p class="empty">Aucun avertissement. Casier vierge.</p>';
  else h += '<div class="w-hist">' + list.map(function (w) {
    var x = wlvl(w.g), st = w.rev ? 'Annulé' : w.active ? 'Actif · expire dans ' + wleft(w.exp - hist.now) : 'Expiré';
    return '<div class="w-hw' + (w.active ? '' : ' dead') + (w.rev ? ' rev' : '') + '" style="--gc:' + x.color + '"><div class="g">' + esc(x.name) + '<small>+' + w.pts + ' pt' + (w.pts > 1 ? 's' : '') + '</small></div>' +
      '<div class="r"><b>' + esc(w.r) + '</b>' + (w.auto ? '<em class="w-auto' + (w.auto.indexOf('Kick') === 0 ? ' k' : '') + '">' + esc(w.auto) + '</em>' : '') + (w.note ? '<i>' + esc(w.note) + '</i>' : '') +
      '<span>Par ' + esc(w.by) + ', ' + wago(hist.now - w.at) + (w.rev ? ' · annulé par ' + esc(w.revBy || '?') + ' : ' + esc(w.revR || '') : '') + '</span></div>' +
      '<div class="s">' + st + (w.active && wcan('jb_warn_revoke') ? '<br><button data-wrev="' + w.id + '">Annuler</button>' : '') + '</div>' +
      (wrev === w.id ? '<div class="w-revbox"><input id="wrevr" maxlength="80" placeholder="Pourquoi tu l’annules ? (obligatoire, va au journal)"><button id="wrevok">Confirmer</button></div>' : '') + '</div>';
  }).join('') + '</div>';
  h += '</div></div></div>';
  return h;
}

function wready() { return wcanLevel(wg) && wr && (wr !== '__other' || wnote.trim()); }

function wselect(key) {
  wsel = key; wrev = null; wnote = ''; wr = null;
  req({ what: 'warnhist', key: key });
  render();
}

// returns true when the click was for the warnings tab
function warnClick(b) {
  var g = function (k) { return b.getAttribute('data-' + k); };
  if (g('wf')) { wfilter = g('wf'); render(); return true; }
  if (g('wp')) { wselect(g('wp')); return true; }
  if (g('wg')) { wg = g('wg'); if (!wcanLevel(wg)) toast('Il te manque la permission ' + wlvl(wg).perm, false); render(); return true; }
  if (g('wr')) { wr = g('wr'); render(); if (wr === '__other') { var t = $('#wnote'); if (t) t.focus(); } return true; }
  if (g('wrev')) { var id = +g('wrev'); wrev = wrev === id ? null : id; render(); var r = $('#wrevr'); if (r) r.focus(); return true; }
  if (b.id === 'wrevok') {
    var why = ($('#wrevr').value || '').trim();
    if (!why) { toast('Écris la raison de l’annulation', false); return true; }
    req({ what: 'warn_revoke', id: wrev, why: why, key: wsel }); wrev = null; return true;
  }
  if (b.id === 'wfind') { var v = ($('#wsid').value || '').trim(); if (v) req({ what: 'warnfind', sid: v }); return true; }
  if (b.id === 'wgo') {
    var p = wplayer(); if (!p || !wready()) return true;
    req({ what: 'warn_add', key: p.key, name: p.n, level: wg, reason: wr === '__other' ? wnote.trim() : wr, note: wr === '__other' ? '' : wnote.trim() });
    wnote = ''; wr = null; b.disabled = true; return true;
  }
  return false;
}

function warnInput(e) {
  var id = e.target.id;
  if (id === 'wq') { wq = e.target.value; var rw = document.querySelector('#body .rows'); if (rw) rw.innerHTML = wlistRows(); return true; }
  if (id === 'wnote') { wnote = e.target.value; var go = $('#wgo'); if (go) go.disabled = !wready(); return true; }
  return id === 'wsid' || id === 'wrevr';
}

function warnTyping() { var a = document.activeElement; return tab === 'warns' && a && WTYPING[a.id]; }

JB.on('warns', function (d) { W = d; if (tab === 'warns' && !warnTyping()) render(); });
JB.on('warnhist', function (d) { WH[d.key] = d; if (tab === 'warns' && !warnTyping()) render(); });
JB.on('warnfound', function (d) {
  if (W) {
    var has = false; W.players.forEach(function (p) { if (p.key === d.key) has = true; });
    if (!has) W.players.push({ key: d.key, n: d.n, sid: d.sid, t: d.t, on: d.on, pts: 0, total: 0 });
  }
  var s = $('#wsid'); if (s) s.value = '';
  wselect(d.key);
});

// ---------- badges (server: badges/sv_badges.lua) ----------
var B = null, BO = {}, bsel = null, E = null, bdirty = false, bq = '', bfound = null, bdel = false, SL = null;
var BTYPING = { bname: 1, bhow: 1, bdesc: 1, bcolor: 1, branks: 1, bn: 1, bdate: 1, bq: 1, bsid: 1 };
var BSWATCH = ['#F5C542', '#E8C07A', '#FF7A59', '#D9785A', '#FF5A5F', '#FF6FAE', '#B07CFF', '#4C94FF', '#36C5D6', '#7CD652', '#C7D2DC', '#E8EDF2', '#9FB3C8'];

function bcan(p) { return !!(B && B.perms && B.perms[p]); }
function bdef(id) { if (!B) return null; for (var i = 0; i < B.list.length; i++) if (B.list[i].id === id) return B.list[i]; return null; }
function bname(list, id) { for (var i = 0; i < (list || []).length; i++) if (list[i].id === id) return list[i].name; return id; }
function bcopy(o) { return JSON.parse(JSON.stringify(o)); }
function bblank() { return { id: '', name: 'Nouveau badge', desc: '', how: '', group: 'com', rarity: 'common', style: 'outline', color: '#36C5D6', icon: 'star', mode: 'manual', ranks: '', stat: 'playtime', n: 10, date: '', soon: false }; }
function bpick(id) {
  bsel = id; bdirty = false; bdel = false; bfound = null;
  E = id === '__new' ? bblank() : bcopy(bdef(id) || bblank());
  if (!E.stat) E.stat = 'playtime'; if (!E.n) E.n = 10; if (!E.ranks) E.ranks = ''; if (!E.date) E.date = '';
  if (id !== '__new') req({ what: 'badgeowners', id: id });
  render();
}
function bchips(field, list) {
  return '<div class="b-chips">' + list.map(function (x) {
    return '<button data-bset="' + field + '" data-bv="' + esc(x.id) + '" class="' + (E[field] === x.id ? 'on' : '') + '">' + esc(x.name) + '</button>';
  }).join('') + '</div>';
}
function bhowAuto() {
  if (E.mode === 'rank') return 'Automatique pour les grades : ' + (E.ranks || '…');
  if (E.mode === 'stat') { var st = null; (B.stats || []).forEach(function (s) { if (s.id === E.stat) st = s; }); return 'Automatique à ' + E.n + (st && st.unit ? ' ' + st.unit : '') + ' · ' + (st ? st.name.toLowerCase() : ''); }
  if (E.mode === 'date') return 'Automatique pour qui joue jusqu’au ' + (E.date || '…');
  return 'Donné par un admin';
}
function bpreview() {
  var b = E, r = bname(B.rarities, b.rarity);
  return '<span class="b-big">' + jbBadge(b) + '</span><div class="b-pv"><div class="b-pvn" style="color:' + esc(b.color) + '">' + esc(b.name || 'Sans nom') + '<small>' + esc(r) + ' · ' + esc(bname(B.groups, b.group)) + '</small></div>' +
    '<div class="b-pvd">' + esc(b.desc || 'Pas encore de description.') + '</div><div class="b-pvh">' + esc(b.how || bhowAuto()) + '</div></div>' +
    '<span class="b-full">' + jbBadge(b, true) + '</span>';
}
function bgiveRows() {
  if (!E || !E.id) return '';
  var ps = (B.players || []).filter(function (p) { return p.owned.indexOf(E.id) < 0 && (!bq || p.n.toLowerCase().indexOf(bq.toLowerCase()) >= 0); });
  var h = ps.map(function (p) { var tm = TEAM[p.t] || ['', 'var(--ink-muted)']; return '<button class="b-pl" data-bgive="' + esc(p.key) + '" data-bn="' + esc(p.n) + '" style="--c:' + tm[1] + '"><span class="dot"></span>' + esc(p.n) + '<b>+</b></button>'; }).join('');
  if (bfound) h = '<button class="b-pl" data-bgive="' + esc(bfound.key) + '" data-bn="' + esc(bfound.n) + '" style="--c:var(--ink-muted)"><span class="dot w-off"></span>' + esc(bfound.n) + ' (hors ligne)<b>+</b></button>' + h;
  return h || '<p class="empty">Tous les joueurs connectés l’ont déjà' + (bq ? ' (ou personne ne correspond)' : '') + '.</p>';
}
// Badges shown at once in the TAB, per rank (server: H.badge_slots). SL = draft { def, ranks: { rank: n } }.
// an empty Lua table arrives as [], and JSON.stringify drops named keys of an array
function bslcopy() { var r = B.slots.ranks, o = {}; if (r && !Array.isArray(r)) for (var k in r) o[k] = r[k]; return { def: B.slots.def, ranks: o }; }
function bslopen() { bsel = '__slots'; E = null; bdirty = false; SL = bslcopy(); render(); }
function bslnums(rank, cur, withDef) {
  var h = '';
  if (withDef) h += '<button data-bsl="' + esc(rank) + '" data-bv="" class="' + (cur === undefined ? 'on' : '') + '">Par défaut (' + SL.def + ')</button>';
  for (var n = 0; n <= B.slots.max; n++) h += '<button data-bsl="' + esc(rank) + '" data-bv="' + n + '" class="' + (cur === n ? 'on' : '') + '">' + n + '</button>';
  return '<div class="b-chips">' + h + '</div>';
}
function bslotsHTML() {
  var h = '<div class="main"><div class="who b-who"><div class="b-pv"><div class="b-pvn">Limite par grade<small>Badges affichés en même temps dans le TAB</small></div>' +
    '<div class="b-pvd">Un joueur choisit ses badges dans son profil, jusqu’à ce nombre. La colonne du TAB en tient ' + B.slots.max + ' au plus.</div></div></div><div class="view">';
  h += '<div class="w-sec"><h3>Tout le monde <em>Les grades réglés sur « Par défaut » ont ce nombre.</em></h3>' + bslnums('__def', SL.def, false) + '</div>';
  h += '<div class="w-sec"><h3>Par grade <em>Grades SAM du serveur.</em></h3><div class="b-slr">' + B.slots.all.map(function (r) {
    return '<div class="b-sl"><b>' + esc(r) + '</b>' + bslnums(r, SL.ranks[r], true) + '</div>';
  }).join('') + '</div></div>';
  h += '<div class="b-bar"><button class="w-go" id="bslsave" style="--gc:var(--success)"' + (bdirty ? '' : ' disabled') + '>Enregistrer</button>' +
    (bdirty ? '<button id="bslreset">Annuler les changements</button>' : '') + '</div>';
  return h + '</div></div>';
}
function badgesHTML() {
  if (!B) return '<div class="view empty">Chargement…</div>';
  var h = '<div class="list">' + (bcan('jb_badges') ? '<button class="b-new" data-bnew="1">+ Nouveau badge</button><button class="b-new b-slb' + (bsel === '__slots' ? ' on' : '') + '" data-bslots="1">Limite par grade</button>' : '') + '<div class="rows">' +
    B.list.map(function (b) {
      return '<button class="pr b-row' + (b.id === bsel ? ' on' : '') + '" data-bsel="' + esc(b.id) + '" style="--c:' + esc(b.color) + '">' + jbBadge(b) +
        '<span class="n">' + esc(b.name) + '<small>' + esc(bname(B.groups, b.group)) + ' · ' + (b.mode === 'rank' ? 'grade' : (B.counts[b.id] || 0) + ' joueur' + ((B.counts[b.id] || 0) > 1 ? 's' : '')) + (b.soon ? ' · bientôt' : '') + '</small></span></button>';
    }).join('') + '</div></div>';
  if (bsel === '__slots' && SL) return h + bslotsHTML();
  if (!E) return h + '<div class="main"><div class="view empty">Choisis un badge à gauche' + (bcan('jb_badges') ? ', ou crée-en un nouveau.' : '.') + '</div></div>';
  var edit = bcan('jb_badges'), dis = edit ? '' : ' disabled';
  h += '<div class="main"><div class="who b-who" id="bprev">' + bpreview() + '</div><div class="view">';
  if (!edit) h += '<p class="perm no">Il te manque la permission SAM jb_badges pour modifier les badges. Tu peux les donner et les retirer.</p>';

  h += '<div class="w-sec"><h3>Fiche <em>Ce que les joueurs voient au survol et dans le profil.</em></h3>' +
    '<div class="b-grid"><label>Nom<input id="bname" maxlength="24" value="' + esc(E.name) + '"' + dis + '></label>' +
    '<label>Comment l’obtenir<input id="bhow" maxlength="60" value="' + esc(E.how) + '" placeholder="' + esc(bhowAuto()) + '"' + dis + '></label></div>' +
    '<label class="b-lab">Description<textarea id="bdesc" maxlength="140"' + dis + '>' + esc(E.desc) + '</textarea></label>' +
    '<div class="b-grid3"><div><span class="b-k">Catégorie</span>' + bchips('group', B.groups) + '</div><div><span class="b-k">Rareté</span>' + bchips('rarity', B.rarities) + '</div><div><span class="b-k">Style</span>' + bchips('style', B.styles) + '</div></div>' +
    '<span class="b-k">Couleur</span><div class="b-sw">' + BSWATCH.map(function (c) { return '<button data-bset="color" data-bv="' + c + '" class="' + (E.color.toUpperCase() === c ? 'on' : '') + '" style="--c:' + c + '"></button>'; }).join('') +
    '<input id="bcolor" maxlength="7" value="' + esc(E.color) + '"' + dis + '></div>' +
    '<span class="b-k">Icône</span><div class="b-ic">' + B.icons.map(function (k) { return '<button data-bset="icon" data-bv="' + k + '" class="' + (E.icon === k ? 'on' : '') + '" style="--c:' + esc(E.color) + '" title="' + k + '">' + jbBadgeSvg(k) + '</button>'; }).join('') + '</div></div>';

  h += '<div class="w-sec"><h3>Obtention</h3>' + bchips('mode', B.modes);
  if (E.mode === 'rank') h += '<label class="b-lab">Grades SAM, séparés par des virgules<input id="branks" value="' + esc(E.ranks) + '" placeholder="vip, admin"' + dis + '></label><p class="perm">Le badge apparaît tant que le joueur a le grade et disparaît s’il le perd.</p>';
  else if (E.mode === 'stat') {
    h += '<span class="b-k">Statistique comptée</span>' + bchips('stat', B.stats) + '<label class="b-lab b-small">Seuil<input id="bn" type="number" min="1" value="' + esc(E.n) + '"' + dis + '></label>' +
      '<p class="perm">Débloqué pour de bon dès que le joueur atteint le seuil. Les stats se comptent depuis l’installation des badges.</p>';
  } else if (E.mode === 'date') h += '<label class="b-lab b-small">Jusqu’au (inclus)<input id="bdate" maxlength="10" value="' + esc(E.date) + '" placeholder="AAAA-MM-JJ"' + dis + '></label><p class="perm">Tous ceux qui se connectent jusqu’à ce jour l’ont pour de bon. Après, plus personne.</p>';
  else h += '<p class="perm">Un admin le donne dans la partie Joueurs ci-dessous.</p>';
  h += '<label class="b-check"><input type="checkbox" id="bsoon"' + (E.soon ? ' checked' : '') + dis + '> Bientôt : visible grisé dans les profils, personne ne peut l’avoir</label></div>';

  if (edit) {
    h += '<div class="b-bar"><button class="w-go" id="bsave" style="--gc:var(--success)"' + (bdirty || !E.id ? '' : ' disabled') + '>' + (E.id ? 'Enregistrer' : 'Créer le badge') + '</button>' +
      (bdirty && E.id ? '<button id="breset">Annuler les changements</button>' : '') +
      (E.id ? '<button data-bmove="-1">Monter</button><button data-bmove="1">Descendre</button><button id="bdel" class="' + (bdel ? 'b-danger' : '') + '">' + (bdel ? 'Confirmer : supprimer pour tous' : 'Supprimer') + '</button>' : '') + '</div>';
  }

  if (E.id && bdef(E.id)) {
    var o = BO[E.id];
    h += '<div class="w-sec"><h3>Joueurs <em>' + (E.mode === 'rank' ? 'Badge de grade : il se donne avec le grade dans SAM.' : 'Ceux qui l’ont pour de bon.') + '</em></h3>';
    if (E.mode !== 'rank' && bcan('jb_badge_give')) {
      h += '<div class="b-give"><input class="search" id="bq" placeholder="Chercher un joueur connecté" value="' + esc(bq) + '"><input class="search" id="bsid" placeholder="SteamID hors ligne"><button id="bfind">Trouver</button></div>' +
        '<div class="b-pls" id="bgive">' + bgiveRows() + '</div>';
    }
    if (!o) h += '<p class="empty">Chargement…</p>';
    else if (!o.list.length) h += '<p class="empty">Personne ne l’a encore.</p>';
    else h += '<div class="b-own">' + o.list.map(function (r) {
      return '<div class="b-ow"><span class="dot' + (r.on ? '' : ' w-off') + '" style="--c:var(--success)"></span><b>' + esc(r.n) + '</b><span>' + (r.by === 'auto' ? 'débloqué' : 'donné par ' + esc(r.by)) + ' ' + wago(o.now - r.at) + '</span>' +
        (bcan('jb_badge_give') ? '<button data-btake="' + esc(r.key) + '">Retirer</button>' : '') + '</div>';
    }).join('') + '</div>';
    h += '</div>';
  }
  return h + '</div></div>';
}

function badgeTyping() { var a = document.activeElement; return tab === 'badges' && a && BTYPING[a.id]; }

// returns true when the click was for the badges tab
function badgeClick(b) {
  var g = function (k) { return b.getAttribute('data-' + k); };
  if (g('bsel')) { bpick(g('bsel')); return true; }
  if (g('bnew')) { bpick('__new'); return true; }
  if (g('bslots') || b.id === 'bslreset') { bslopen(); return true; }
  if (bsel === '__slots' && SL) {
    if (g('bsl') !== null) {
      if (!bcan('jb_badges')) return true;
      var r = g('bsl'), v = g('bv');
      if (r === '__def') SL.def = +v; else if (v === '') delete SL.ranks[r]; else SL.ranks[r] = +v;
      bdirty = true; render(); return true;
    }
    if (b.id === 'bslsave') { req({ what: 'badge_slots', slots: SL.def, ranks: SL.ranks }); bdirty = false; return true; }
  }
  if (!E) return false;
  if (g('bset')) { if (!bcan('jb_badges')) return true; E[g('bset')] = g('bv'); bdirty = true; render(); return true; }
  if (b.id === 'bsoon') { E.soon = b.checked; bdirty = true; render(); return true; }
  if (b.id === 'bsave') { req({ what: 'badge_save', badge: E }); return true; }
  if (b.id === 'breset') { bpick(bsel); return true; }
  if (g('bmove')) { req({ what: 'badge_move', id: E.id, dir: +g('bmove') }); return true; }
  if (b.id === 'bdel') { if (!bdel) { bdel = true; render(); } else { req({ what: 'badge_delete', id: E.id }); bsel = null; E = null; bdel = false; } return true; }
  if (g('bgive')) { req({ what: 'badge_give', key: g('bgive'), id: E.id, name: g('bn') }); bfound = null; return true; }
  if (g('btake')) { req({ what: 'badge_take', key: g('btake'), id: E.id }); return true; }
  if (b.id === 'bfind') { var v = ($('#bsid').value || '').trim(); if (v) req({ what: 'badgefind', sid: v }); return true; }
  return false;
}

function badgeInput(e) {
  var id = e.target.id, v = e.target.value;
  var F = { bname: 'name', bhow: 'how', bdesc: 'desc', bcolor: 'color', branks: 'ranks', bn: 'n', bdate: 'date' };
  if (F[id] && E) {
    E[F[id]] = id === 'bn' ? Math.max(0, Math.floor(+v || 0)) : v;
    bdirty = true;
    var p = $('#bprev'); if (p) p.innerHTML = bpreview();
    var s = $('#bsave'); if (s) s.disabled = false;
    return true;
  }
  if (id === 'bq') { bq = v; var g = $('#bgive'); if (g) g.innerHTML = bgiveRows(); return true; }
  return id === 'bsid';
}

JB.on('badges', function (d) {
  B = d;
  if (bsel === '__slots') { if (!bdirty) SL = bslcopy(); if (tab === 'badges' && !badgeTyping()) render(); return; }
  if (bsel && bsel !== '__new' && !bdef(bsel)) { bsel = null; E = null; }
  if (bsel && bsel !== '__new' && !bdirty) E = bcopy(bdef(bsel));
  if (tab === 'badges' && !badgeTyping()) render();
});
JB.on('badgeowners', function (d) { BO[d.id] = d; if (tab === 'badges' && !badgeTyping()) render(); });
JB.on('badgesaved', function (d) { bdirty = false; bsel = d.id; E = null; req({ what: 'badgeowners', id: d.id }); });
JB.on('badgefound', function (d) { bfound = d; var s = $('#bsid'); if (s) s.value = ''; if (tab === 'badges') render(); });

// ---------- titles of the classes (server: classes/sv_titles.lua) ----------
// The server sends the online players and the latest offline ones; the search is done there for the others.
// T.players[]: counts = real progress, never changed here; ov = decisions of the staff { "<class>:<1|2>": { v: give|take, by, at } };
// show = { m: auto|fixed|custom|none, id, text, gold }
var T = null, tsel = null, tfilter = 'all', tq = '', tmode = null, tgold = false, ttext = '';
var TTYPING = { ttext: 1, tq: 1 };

function titlesAsk() { req({ what: 'titles', q: tq.trim(), f: tfilter, sel: tsel || '' }); }
// no accents, no capitals: same rule as the server
function tfold(s) { return s.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase(); }
function tcls(id) { for (var i = 0; i < T.classes.length; i++) if (T.classes[i].id === id) return T.classes[i]; return null; }
function tplayer() { if (T) for (var i = 0; i < T.players.length; i++) if (T.players[i].key === tsel) return T.players[i]; return null; }
function tnum(n) { return String(Math.floor(n)).replace(/\B(?=(\d{3})+$)/g, '\u202f'); }
function tearned(p, c, k) { return (p.counts[c.id] || 0) >= c.steps[k === 1 ? 0 : 2]; }
function towns(p, c, k) { var o = p.ov[c.id + ':' + k]; return o ? o.v === 'give' : tearned(p, c, k); }
function tedits(p) { return Object.keys(p.ov).length + (p.show.m === 'auto' ? 0 : 1); }
function tcount(p) { var n = 0; T.classes.forEach(function (c) { n += (towns(p, c, 1) ? 1 : 0) + (towns(p, c, 2) ? 1 : 0); }); return n; }
// what the others read on this side: { t: text, au: gold } or null
function tshown(p, side) {
  var s = p.show, a, c;
  if (s.m === 'none') return null;
  if (s.m === 'custom') return { t: s.text, au: s.gold };
  if (s.m === 'fixed') { a = s.id.split(':'); c = tcls(a[0]); if (c && towns(p, c, +a[1])) return { t: c.titles[a[1] - 1], au: a[1] === '2' }; }
  c = tcls(p.cls[side]);
  if (!c) return null;
  return towns(p, c, 2) ? { t: c.titles[1], au: true } : towns(p, c, 1) ? { t: c.titles[0], au: false } : null;
}
function tside(p) { return (p.on ? p.t : p.last) === 'guard' ? 'guard' : 'prisoner'; }

function tlistRows() {
  var s = tfold(tq.trim());
  return T.players.filter(function (p) {
    if (s && tfold(p.n).indexOf(s) < 0 && p.sid.toLowerCase().indexOf(s) < 0 && p.key !== s) return false;
    return tfilter === 'on' ? p.on : tfilter === 'off' ? !p.on : tfilter === 'edit' ? tedits(p) > 0 : true;
  }).map(function (p) {
    var x = tshown(p, tside(p)), tm = p.on ? TEAM[p.t] : ['Hors ligne', 'var(--ink-muted)'];
    return '<button class="pr t-row' + (p.key === tsel ? ' on' : '') + '" data-tp="' + esc(p.key) + '" style="--c:' + tm[1] + '"><span class="dot' + (p.on ? '' : ' w-off') + '"></span><span class="n">' + esc(p.n) +
      '<small>' + (x ? '<em class="' + (x.au ? 'au' : '') + '">' + esc(x.t) + '</em>' : 'Aucun titre') + (p.on ? '' : p.seen ? ' · ' + wago(T.now - p.seen) : ' · hors ligne') + '</small></span>' +
      (tedits(p) ? '<span class="t-ed" title="Réglé à la main">Modifié</span>' : '') + '<span class="st" title="Titres obtenus">' + tcount(p) + '</span></button>';
  }).join('') + (T.more ? '<p class="empty" style="padding:0 12px">D’autres joueurs sont plus anciens : cherche leur pseudo.</p>' : '') || '<p class="empty" style="padding:0 12px">Aucun joueur.</p>';
}

function tplate(p, side) {
  var x = tshown(p, side), tm = TEAM[side];
  return '<div class="t-pl' + (tside(p) === side ? ' on' : '') + '" style="--c:' + tm[1] + '"><small>' + tm[0] + '</small><b>' + esc(p.n) + '</b><span class="' + (x ? (x.au ? 'au' : '') : 'no') + '">' + (x ? esc(x.t) : 'Pas de titre') + '</span></div>';
}

function ttitle(p, c, k) {
  var id = c.id + ':' + k, o = p.ov[id], own = towns(p, c, k), real = tearned(p, c, k), need = c.steps[k === 1 ? 0 : 2], st, btn;
  if (o) { st = (o.v === 'give' ? 'Donné' : 'Retiré') + ' par ' + esc(o.by) + ', ' + wago(T.now - o.at); btn = ['', 'Annuler']; }
  else if (real) { st = 'Obtenu en jouant'; btn = ['take', 'Retirer']; }
  else { st = 'À ' + tnum(need) + ' ' + esc(c.unit); btn = ['give', 'Donner']; }
  return '<div class="t-tt' + (own ? ' own' : '') + (k === 2 ? ' au' : '') + (o ? ' ' + o.v : '') + '"><div><b>' + esc(c.titles[k - 1]) + '</b><span>' + st + '</span></div>' +
    '<button data-tset="' + id + '" data-tv="' + btn[0] + '">' + btn[1] + '</button></div>';
}

function tclass(p, c) {
  var n = p.counts[c.id] || 0, next = null;
  c.steps.forEach(function (s) { if (next === null && n < s) next = s; });
  // each step takes a third of the bar: 50, 250 and 1000 stay readable
  var w = 0, prev = 0;
  c.steps.forEach(function (s) { w += Math.max(0, Math.min(1, (n - prev) / (s - prev))) / 3 * 100; prev = s; });
  return '<div class="t-cl"><div class="t-pg"><b>' + esc(c.name) + (p.cls[c.side] === c.id ? '<i>sa classe</i>' : '') + '</b><div class="t-bar"><i style="width:' + w + '%"></i><u style="left:33.3%"></u><u style="left:66.6%"></u></div>' +
    '<span>' + tnum(n) + (next ? ' / ' + tnum(next) : '') + ' ' + esc(c.unit) + '</span></div>' + ttitle(p, c, 1) + ttitle(p, c, 2) + '</div>';
}

function titlesHTML() {
  if (!T) return '<div class="view empty">Chargement…</div>';
  var h = '<div class="list"><input class="search" id="tq" placeholder="Pseudo ou SteamID" value="' + esc(tq) + '">' +
    '<div class="chips">' + [['all', 'Tous'], ['on', 'Connectés'], ['off', 'Hors ligne'], ['edit', 'Modifiés']].map(function (f) {
      return '<button data-tf="' + f[0] + '" class="' + (tfilter === f[0] ? 'on' : '') + '">' + f[1] + '</button>'; }).join('') + '</div><div class="rows">' + tlistRows() + '</div></div>';
  var p = tplayer();
  if (!p) return h + '<div class="main"><div class="view empty">Choisis un joueur dans la liste, connecté ou non.</div></div>';
  var tm = p.on ? TEAM[p.t] : ['Hors ligne', 'var(--ink-muted)'], m = tmode || p.show.m, ne = tedits(p);
  h += '<div class="main"><div class="who" style="--c:' + tm[1] + '"><div class="av">' + esc(p.n.charAt(0).toUpperCase()) + '</div><div><h2>' + esc(p.n) + '<small>' + esc(p.sid) + '</small></h2><span class="tag">' + tm[0] + '</span> <span class="perm">' +
    (p.on || !p.seen ? '' : 'Vu ' + wago(T.now - p.seen) + ' · ') + tcount(p) + ' titre' + (tcount(p) > 1 ? 's' : '') + ' sur ' + T.classes.length * 2 + '</span></div>' +
    '<div class="t-seen">' + tplate(p, 'prisoner') + tplate(p, 'guard') + '</div></div><div class="view">';

  h += '<div class="w-sec"><h3>Titre affiché <em>Sous son pseudo et dans le TAB.</em></h3><div class="b-chips">' +
    [['auto', 'Selon sa classe'], ['fixed', 'Toujours le même'], ['custom', 'Personnalisé'], ['none', 'Aucun']].map(function (x) { return '<button data-tm="' + x[0] + '" class="' + (m === x[0] ? 'on' : '') + '">' + x[1] + '</button>'; }).join('') + '</div>';
  if (m === 'auto') h += '<p class="t-line">Le titre suit la classe qu’il joue. C’est le fonctionnement normal.</p>';
  if (m === 'none') h += '<p class="t-line">Personne ne voit de titre, mais il garde ceux qu’il a.</p>';
  if (m === 'fixed') {
    var own = '';
    T.classes.forEach(function (c) { [1, 2].forEach(function (k) {
      var id = c.id + ':' + k;
      if (towns(p, c, k)) own += '<button data-tfix="' + id + '" class="' + (k === 2 ? 'au' : '') + (p.show.m === 'fixed' && p.show.id === id ? ' on' : '') + '">' + esc(c.titles[k - 1]) + '</button>'; }); });
    h += own ? '<div class="b-chips t-pick">' + own + '</div><p class="t-line">Choisis parmi ses titres. Il l’affiche avec toutes ses classes, dans les deux camps.</p>' : '<p class="t-line">Il n’a encore aucun titre. Donne-lui en un plus bas.</p>';
  }
  if (m === 'custom') h += '<div class="t-cus"><input id="ttext" maxlength="24" placeholder="Titre écrit par toi, 24 caractères max" value="' + esc(ttext) + '"><div class="b-chips"><button data-tgold="0" class="' + (tgold ? '' : 'on') + '">Blanc</button><button data-tgold="1" class="' + (tgold ? 'on' : '') + '" style="color:var(--warning)">Or</button></div>' +
    '<button class="w-go" id="tcus" style="--gc:var(--success);min-height:36px"' + (ttext.trim() ? '' : ' disabled') + '>Afficher</button></div><p class="t-line">Remplace le titre de classe tant que tu ne reviens pas à « Selon sa classe ».</p>';
  h += '</div>';

  h += '<div class="w-sec"><h3>Titres par classe <em>Donner ou retirer un titre ne touche pas à sa progression.</em></h3>';
  [['prisoner', 'Classes de prisonnier'], ['guard', 'Classes de gardien']].forEach(function (s) {
    h += '<div style="--c:' + TEAM[s[0]][1] + '"><div class="t-side">' + s[1] + '</div>' + T.classes.filter(function (c) { return c.side === s[0]; }).map(function (c) { return tclass(p, c); }).join('') + '</div>';
  });
  h += '</div>';
  if (ne) h += '<div class="b-bar"><button id="treset">Tout remettre comme en jouant</button><span class="perm" style="align-self:center">Annule ' + (ne > 1 ? 'les ' + ne + ' réglages faits' : 'le réglage fait') + ' à la main sur ce joueur.</span></div>';
  return h + '</div></div>';
}

function titlesTyping() { var a = document.activeElement; return tab === 'titles' && a && TTYPING[a.id]; }
function tdraft(p) { tmode = null; ttext = p && p.show.m === 'custom' ? p.show.text : ''; tgold = !!(p && p.show.m === 'custom' && p.show.gold); }

// returns true when the click was for the titles tab
function titlesClick(b) {
  var g = function (k) { return b.getAttribute('data-' + k); }, p = tplayer();
  if (g('tf')) { tfilter = g('tf'); titlesAsk(); render(); return true; }
  if (g('tp')) { tsel = g('tp'); tdraft(tplayer()); render(); var v = $('#body .view'); if (v) v.scrollTop = 0; return true; }
  if (!p) return b.id === 'tq';
  if (g('tset')) { req({ what: 'title_set', key: p.key, id: g('tset'), v: g('tv') }); return true; }
  if (g('tm')) {
    tmode = g('tm');
    if (tmode === 'auto' || tmode === 'none') { req({ what: 'title_show', key: p.key, m: tmode }); tmode = null; } else { render(); var i = $('#ttext'); if (i) i.focus(); }
    return true;
  }
  if (g('tfix')) { req({ what: 'title_show', key: p.key, m: 'fixed', id: g('tfix') }); tmode = null; return true; }
  if (g('tgold')) { tgold = g('tgold') === '1'; render(); return true; }
  if (b.id === 'tcus') { req({ what: 'title_show', key: p.key, m: 'custom', text: ttext.trim(), gold: tgold }); tmode = null; return true; }
  if (b.id === 'treset') { req({ what: 'title_reset', key: p.key }); tdraft(null); return true; }
  return b.id === 'ttext' || b.id === 'tq';
}
function titlesInput(e) {
  if (e.target.id === 'tq') { tq = e.target.value; var r = $('#body .rows'); if (r) r.innerHTML = tlistRows(); clearTimeout(titlesInput.h); titlesInput.h = setTimeout(titlesAsk, 250); return true; }
  if (e.target.id === 'ttext') { ttext = e.target.value; var c = $('#tcus'); if (c) c.disabled = !ttext.trim(); return true; }
  return false;
}
JB.on('titles', function (d) {
  T = d;
  if (tab !== 'titles') return;
  if (!titlesTyping()) { render(); return; }
  if (document.activeElement.id === 'tq') { var r = $('#body .rows'); if (r) r.innerHTML = tlistRows(); } // answer to the search
});

// ---------- logs (server: gamemode/logs/) ----------
// The server sends raw facts ({ id, t, r, a, p: [players], d: {numbers} }); the sentences are written here.
// Rule: this tab is never rebuilt by the 2 s refresh, only its parts change, so scroll and typing are kept.
var LCAT = [
  ['fight', 'Combats', 'var(--alert)'], ['escape', 'Évasion', 'var(--prisoner)'], ['guard', 'Gardiens', 'var(--guard)'],
  ['eco', 'Argent et achats', 'var(--success)'], ['item', 'Objets', 'var(--armor)'], ['chat', 'Chat', 'var(--ink-muted)'],
  ['conn', 'Connexions', 'var(--squad-1)'], ['staff', 'Staff', 'var(--warning)'], ['round', 'Round', 'var(--squad-2)']];
var LC = {}; LCAT.forEach(function (c) { LC[c[0]] = c; });
function lz(n, a, b) { return n + ' ' + (n > 1 ? b : a); }
function lmats(m) { return Object.keys(m || {}).map(function (k) { return m[k] + ' ' + (RN[k] || k).toLowerCase(); }).join(', '); }
function lsec(v) { return String(Math.round((v || 0) * 10) / 10).replace('.', ',') + ' s'; }
function ldur(s) { s = Math.floor(s || 0); return s < 60 ? s + ' s' : s < 3600 ? Math.floor(s / 60) + ' min ' + ('0' + s % 60).slice(-2) + ' s' : Math.floor(s / 3600) + ' h ' + ('0' + Math.floor(s % 3600 / 60)).slice(-2) + ' min'; }
function lshots(d) { return d.shots ? lz(d.nh || 0, 'balle', 'balles') + ' sur ' + d.shots : lz(d.nh || 0, 'coup', 'coups'); }
function lgun(d) { return [d.w, d.dist != null ? d.dist + ' m' : '', d.nh ? lshots(d) : '', d.hd ? lz(d.hd, 'tête', 'têtes') : ''].filter(Boolean).join(' · '); }
function lxp(d) { return d.xp == null ? '' : d.xp ? '+' + d.xp + ' XP' : '0 XP'; } // XP of the kill, missing on the old lines
function lnear(d) { return d.near != null ? ' · gardien le plus proche à ' + d.near + ' m' : ''; }
function ltext(p, d) { // "a soigné Volt : détail" -> sentence with the name clickable, the detail goes on the second line
  var t = esc(String(d.text || '').split(' : ')[0]); if (p[1]) { var n = p[1].replace(/<[^>]+>/g, ''); t = t.replace(n, function () { return p[1]; }); }
  return p[0] + ' ' + t;
}
function lrest(d) { return String(d.text || '').split(' : ').slice(1).join(' : '); }

// type: [category, label, icon, sentence(names, d), second line(d)]
var LT = {
  kill: ['fight', 'Kill', 'pistol', function (p, d) { return p[0] + ' a tué ' + p[1]; }, function (d) { return lgun(d) + (d.dur ? ' · ' + lsec(d.dur) : '') + (lxp(d) && ' · ' + lxp(d)); }],
  tk: ['fight', 'Kill dans le même camp', 'pistol', function (p, d) { return p[0] + ' a tué ' + p[1] + ', <span class="fl">même camp</span>'; }, function (d) { return lgun(d) + (d.dur ? ' · ' + lsec(d.dur) : ''); }],
  hurt: ['fight', 'Combat sans mort', 'pistol', function (p, d) { return p[0] + ' a blessé ' + p[1]; }, function (d) { return lgun(d) + ' · ' + d.dmg + ' dégâts'; }],
  bombkill: ['fight', 'Mort par bombe', 'bomb', function (p) { return !p[1] || p[1] === p[0] ? p[0] + ' est mort dans sa propre bombe' : p[1] + ' est mort dans la bombe de ' + p[0]; }, lxp],
  fall: ['fight', 'Chute', 'fists', function (p, d) { return p[0] + ' est mort d’une chute'; }, function (d) { return d.dmg ? d.dmg + ' dégâts d’un coup' : ''; }],
  suicide: ['fight', 'Suicide', 'fists', function (p) { return p[0] + ' s’est suicidé'; }],
  died: ['fight', 'Autre mort', 'fists', function (p) { return p[0] + ' est mort'; }, function (d) { return d.how; }],
  helmet: ['fight', 'Casque cassé', 'helmet', function (p) { return p[0] + ' a cassé le casque de ' + p[1]; }, function (d) { return d.w + ' · ' + d.dist + ' m' + (d.through ? ' · la balle a traversé' : ''); }],

  pick: ['escape', 'Crochetage réussi', 'lockpick', function (p, d) { return p[0] + ' a crocheté la ' + d.door; }, function (d) { return (d.tries > 1 ? d.tries + 'ᵉ essai' : '1ᵉʳ essai') + ' · ' + lsec(d.dur) + lnear(d); }],
  pickfail: ['escape', 'Crochetage raté', 'lockpick', function (p, d) { return p[0] + ' a raté le crochetage de la ' + d.door; }, function (d) { return d.why + (d.dur ? ' après ' + lsec(d.dur) : ' : elle ne se crochète pas') + lnear(d); }],
  card: ['escape', 'Porte ouverte au badge', 'keycard', function (p, d) { return p[0] + ' a ouvert la ' + d.door + ' avec une carte'; }],
  brk: ['escape', 'Obstacle cassé', 'crowbar', function (p, d) { return p[0] + ' a cassé : ' + d.what; }, function (d) { return d.tool + (d.hits ? ' · ' + lz(d.hits, 'coup', 'coups') + ' en ' + ldur(d.dur) : '') + (d.left != null ? ' · outil à ' + d.left + ' / 3' : ''); }],
  bomb: ['escape', 'Bombe posée', 'bomb', function (p, d) { return p[0] + ' a posé une bombe sur : ' + d.what; }],
  esc: ['escape', 'Évasion', 'hands', function (p) { return p[0] + ' s’est évadé'; }, function (d) { return 'Après ' + ldur(d.at) + ' de round · dehors ' + d.out + ' / ' + d.need; }],
  caught: ['escape', 'Évadé rattrapé', 'cuffs', function (p) { return p[1] + ' a rattrapé ' + p[0]; }, function (d) { return 'Dehors pendant ' + ldur(d.dur); }],

  taser: ['guard', 'Taser', 'taser', function (p) { return p[0] + ' a tasé ' + p[1]; }, function (d) { return d.dist + ' m'; }],
  cuff: ['guard', 'Menottes', 'cuffs', function (p) { return p[0] + ' a menotté ' + p[1]; }, function (d) { return 'Perdu : ' + d.lost; }],
  repair: ['guard', 'Réparation', 'wrench', function (p, d) { return p[0] + ' a réparé : ' + d.what; }, function (d) { return 'Resté cassé ' + ldur(d.open) + (d.kit ? ' · avec un kit' : ''); }],
  defuse: ['guard', 'Bombe désamorcée', 'bomb', function (p) { return p[0] + ' a désamorcé ' + (p[1] ? 'la bombe de ' + p[1] : 'une bombe'); }, function (d) { return 'Il restait ' + lsec(d.left); }],

  shop: ['eco', 'Achat au distributeur', 'money', function (p, d) { return p[0] + ' a acheté : ' + esc(d.what); }, function (d) { return d.price + ' $ · reste ' + d.left + ' $'; }],
  dealer: ['eco', 'Achat au marchand', 'money', function (p, d) { return p[0] + ' a acheté au marchand : ' + esc(d.what); }, function (d) { return d.price + ' $ · reste ' + d.left + ' $'; }],
  mine: ['eco', 'Minage', 'pickaxe', function (p, d) { return p[0] + ' a miné ' + lz(d.n, 'coup', 'coups'); }, function (d) { return d.money + ' $ en ' + ldur(d.dur) + (d.gold ? ' · ' + lz(d.gold, 'lingot d’or', 'lingots d’or') : ''); }],
  crate: ['eco', 'Caisse livrée', 'wepkits', function (p, d) { return p[0] + ' a livré ' + (d.sealed ? 'une caisse scellée' : 'une caisse'); }, function (d) { return d.money + ' $'; }],
  coins: ['eco', 'Achat en coins', 'money', function (p, d) { return p[0] + (d.all ? ' a offert au serveur : ' : ' a acheté en coins : ') + esc(d.what); }, function (d) { return d.price + ' coins'; }],

  craft: ['item', 'Fabrication', 'hammer', function (p, d) { return p[0] + ' a fabriqué : ' + esc(d.what); }, function (d) { return (d.bad ? 'Établi illégal' : 'Établi légal') + ' · ' + lmats(d.cost); }],
  mats: ['item', 'Matériaux ramassés', 'metal', function (p, d) { return p[0] + ' a ramassé ' + lmats(d.m); }, function (d) { return d.dur ? 'En ' + ldur(d.dur) : ''; }],
  matdrop: ['item', 'Matériaux jetés', 'metal', function (p, d) { return p[0] + ' a jeté ' + lmats(d.m); }],
  get: ['item', 'Arme ramassée', 'weapon', function (p, d) { return p[0] + ' a ramassé : ' + esc(d.what); }, function (d) { return d.from; }],
  drop: ['item', 'Arme jetée', 'weapon', function (p, d) { return p[0] + ' a jeté : ' + esc(d.what); }],
  att: ['item', 'Accessoire trouvé', 'wrench', function (p, d) { return p[0] + ' a trouvé : ' + esc(d.what); }],
  heal: ['item', 'Soin utilisé', 'painkillers', function (p, d) { return p[0] + ' a pris : ' + esc(d.what); }, function (d) { return 'Il avait ' + d.from + ' PV · +' + d.gain + ' PV'; }],

  say: ['chat', 'Chat global', 'cloth', function (p, d) { return p[0] + ' : ' + esc(d.text); }],
  sayt: ['chat', 'Chat d’équipe', 'cloth', function (p, d) { return p[0] + ' (équipe) : ' + esc(d.text); }],
  sayq: ['chat', 'Chat d’escouade', 'cloth', function (p, d) { return p[0] + ' (escouade) : ' + esc(d.text); }],
  report: ['chat', 'Signalement', 'cloth', function (p, d) { return p[1] ? p[0] + ' a signalé ' + p[1] : p[0] + ' a demandé de l’aide'; }, function (d) { return d.text; }],

  join: ['conn', 'Connexion', 'keycard', function (p) { return p[0] + ' a rejoint'; }, function (d) { return d.info; }],
  leave: ['conn', 'Déconnexion', 'keycard', function (p) { return p[0] + ' est parti'; }, function (d) { return d.info; }],
  team: ['conn', 'Changement de camp', 'hands', function (p, d) { return p[0] + ' est passé ' + d.to; }],
  nick: ['conn', 'Changement de pseudo', 'keycard', function (p, d) { return p[0] + ' s’appelait ' + esc(d.old); }],

  admin: ['staff', 'Action du menu admin', 'wrench', ltext, lrest],
  refund: ['staff', 'Remboursement', 'money', ltext, lrest],
  warn: ['staff', 'Avertissement', 'cuffs', ltext, lrest],
  sam: ['staff', 'Commande SAM', 'cuffs', function (p, d) { return p[0] + ' a utilisé ' + esc(d.cmd) + (p[1] ? ' sur ' + p[1] : ''); }, function (d) { return d.args; }],
  duty: ['staff', 'Prise de service', 'keycard', ltext, lrest],

  start: ['round', 'Début de round', 'hinge', function (p, d, x) { return 'Le round ' + x.n + ' commence'; }, function (d) { return lz(d.p, 'prisonnier', 'prisonniers') + ', ' + lz(d.g, 'gardien', 'gardiens'); }],
  end: ['round', 'Fin de round', 'hinge', function (p, d, x) { return 'Fin du round ' + x.n + ' : ' + ({ prisoners: 'victoire des prisonniers', guards: 'victoire des gardiens' }[d.win] || 'arrêté par le staff'); }, function (d) { return ldur(d.dur) + ' · ' + lz(d.out, 'évadé', 'évadés') + ' sur ' + d.all; }]
};

// L = what the server sent last. The search runs on the server; the page only draws it.
var L = null, lcat = 'all', ltype = null, lq = '', lwho = null, lmin = null, lper = 'round', lsel = null, ldet = null, lfresh = [], llive = true, lview = null;
var lsq = 0, lwait = null, ltypeT = null, lloading = false, lpoll = 0;
function lname(p) { return '<span class="lg-n" data-lgw="' + esc(p.k) + '" style="--c:' + (TEAM[p.t] || TEAM.spectator)[1] + '">' + esc(p.n) + '</span>'; }
function lline(x) { return LT[x.a][3](x.p.map(lname), x.d, x); }
function lsub(x) { var T = LT[x.a]; return T[4] ? esc(T[4](x.d) || '') : ''; }
function lplain(h) { return h.replace(/<[^>]+>/g, '').replace(/&#39;/g, "'").replace(/&quot;/g, '"').replace(/&lt;/g, '<').replace(/&gt;/g, '>').replace(/&amp;/g, '&'); }
function lfold(t) { return t.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/’/g, "'"); }
function lknown(x) { return !!LT[x.a]; }
function lclock(x, sec) { var d = new Date(x.at * 1000); return ('0' + d.getHours()).slice(-2) + ':' + ('0' + d.getMinutes()).slice(-2) + (sec ? ':' + ('0' + d.getSeconds()).slice(-2) : ''); }
function lday(x) { var d = new Date(x.at * 1000); return ('0' + d.getDate()).slice(-2) + '/' + ('0' + (d.getMonth() + 1)).slice(-2); }
function lfind(id) { if (ldet && ldet.row && ldet.id === id) return ldet.row; for (var i = 0; L && L.rows && i < L.rows.length; i++) if (L.rows[i].id === id) return L.rows[i]; return null; }

// ---------- asking the server ----------
// The menu drops a request that comes too close to another one: ask again when nothing came back.
function lask(o, seq) {
  clearTimeout(lwait); var n = 0;
  (function go() { if (tab !== 'logs' || (seq && seq !== lsq) || n++ > 3) return; req(o); lwait = setTimeout(go, 900); })();
}
function lfetch(more) {
  var o = { what: 'logs', per: lper, q: lq.trim(), cat: lcat, sq: ++lsq };
  if (ltype) o.type = ltype;
  if (lwho) o.who = lwho.k;
  if (lmin != null && lper === 'round') o.min = lmin;
  if (more) { var last = L.rows[L.rows.length - 1]; o.before = [last.at, last.id]; }
  lloading = true; lask(o, lsq);
}
function lopen(id) {
  lsel = id; ldet = null; lparts('det');
  var n = 0; (function go() { if (lsel !== id || (ldet && ldet.id === id) || n++ > 3) return; req({ what: 'logdet', id: id }); setTimeout(go, 800); })();
}

// Same rules as the server search, for the lines that arrive live
function lmatch(x, noCat) {
  if (lwho && !x.p.some(function (p) { return p.k === lwho.k; })) return false;
  if (lmin != null && lper === 'round' && Math.floor(x.t / 60) !== lmin) return false;
  var flat = lfold(x.p.map(function (p) { return p.n; }).join(' ') + ' ' + LT[x.a][1] + ' ' + lplain(lline(x) + ' ' + lsub(x)) + (x.d.hd ? ' tete' : ''));
  if (!lfold(lq).split(/\s+/).every(function (w) {
    var m = w.match(/^([<>])(\d+)m?$/);
    if (m) return x.d.dist != null && (m[1] === '>' ? x.d.dist > +m[2] : x.d.dist < +m[2]);
    return !w || flat.indexOf(w) >= 0;
  })) return false;
  if (noCat) return true;
  if (lcat === 'flag') return !!x.f;
  return (lcat === 'all' || LT[x.a][0] === lcat) && (!ltype || x.a === ltype);
}

function lsideHTML() {
  var by = {}, ty = L.types || {};
  Object.keys(ty).forEach(function (a) { if (LT[a]) by[LT[a][0]] = (by[LT[a][0]] || 0) + ty[a]; });
  function row(id, label, col, n, cls) { return '<button class="lg-cat' + (lcat === id ? ' on' : '') + (cls || '') + '" data-lgc="' + id + '" style="--lc:' + col + '"><i></i><span>' + label + '</span><em>' + n + '</em></button>'; }
  var h = row('all', 'Tout', 'var(--ink)', L.all || 0) + row('flag', 'À vérifier', 'var(--warning)', L.flag || 0, L.flag ? ' warn' : '') + '<div class="lg-sep"></div>';
  LCAT.forEach(function (c) {
    h += row(c[0], c[1], c[2], by[c[0]] || 0);
    if (lcat === c[0]) h += '<div class="lg-types">' + Object.keys(LT).filter(function (a) { return LT[a][0] === c[0]; }).map(function (a) {
      return '<button data-lgt="' + a + '" class="' + (ltype === a ? 'on' : '') + (ty[a] ? '' : ' z') + '"><span>' + LT[a][1] + '</span><em>' + (ty[a] || 0) + '</em></button>'; }).join('') + '</div>';
  });
  return h;
}

function lstripHTML() {
  if (lper !== 'round') return '';
  var n = Math.floor(Math.max(0, L.now) / 60) + 1, m = [], max = 1;
  for (var i = 0; i < n; i++) m.push({ n: 0 });
  (L.mins || []).forEach(function (v) { var b = m[v[0]]; if (!b) return; b[v[1]] = v[2]; b.n += v[2]; if (b.n > max) max = b.n; });
  return '<div class="lg-strip">' + m.map(function (b, i) {
    return '<button data-lgm="' + i + '" class="' + (lmin === i ? 'on' : '') + '" data-tip="' + i + ' min : ' + lz(b.n, 'action', 'actions') + '">' + LCAT.map(function (c) { return b[c[0]] ? '<u style="--lc:' + c[2] + ';height:' + (b[c[0]] / max * 88) + '%"></u>' : ''; }).join('') + '</button>';
  }).join('') + '</div><div class="lg-ax"><span>Début du round</span><span>' + (lmin != null ? 'Minute ' + lmin + ' seulement, reclique pour tout revoir' : 'Clique une minute pour ne voir qu’elle') + '</span><span>Maintenant</span></div>';
}

function lchipsHTML() {
  if (lwho) {
    var d = L.doss || {};
    return '<button data-lgx="who">Dossier de ' + esc(lwho.n) + '<b>×</b></button><div class="lg-doss"><span><b>' + (d.k || 0) + '</b>kills</span><span><b>' + (d.d || 0) + '</b>morts</span><span><b>' + (d.tk || 0) + '</b>même camp</span><span><b>' + (d.dm || 0) + '</b>dégâts</span><span><b>' + (d.pk || 0) + '</b>crochetages</span></div>';
  }
  return 'Exemples : <button data-lgq=">20m">&gt;20m</button><button data-lgq="kill tête">kill tête</button><button data-lgq="porte rouge">porte rouge</button><span>ou clique un pseudo pour son dossier</span>';
}

function lrow(x, ctx) {
  var c = LC[LT[x.a][0]], dt = ctx ? x.t - ctx.t : 0;
  return '<div class="lg-r' + (!ctx && x.id === lsel ? ' on' : '') + '" data-lgr="' + x.id + '" style="--lc:' + c[2] + '"><time>' + (ctx ? (dt < 0 ? '−' : '+') + Math.abs(dt) + ' s' : lper === 'round' ? mmss(x.t) : lclock(x)) + '</time>' + ico(LT[x.a][2]) +
    '<p>' + lline(x) + (lsub(x) ? '<small>' + lsub(x) + '</small>' : '') + (x.f && !ctx ? '<small class="fl">' + esc(x.f) + '</small>' : '') + '</p></div>';
}
function lrowsHTML() {
  if (L.locked && lper === 'round') return '';
  var last = null, h = '';
  L.rows.filter(lknown).forEach(function (x) {
    if (lper !== 'round' && x.r !== last) { last = x.r; h += '<div class="lg-round">' + (x.n ? 'Round ' + x.n : 'Avant le premier round') + ' · ' + lday(x) + (x.r === L.round && L.live ? ' · en cours' : '') + '</div>'; }
    h += lrow(x);
  });
  if (!h) return '<p class="empty" style="padding:14px">Rien ne correspond. Enlève un filtre ou élargis la période.</p>';
  if (L.more) h += '<p class="empty" style="padding:14px">Chargement de la suite…</p>';
  else if (L.capped) h += '<p class="empty" style="padding:14px">Recherche limitée aux ' + L.capped + ' dernières actions. Choisis un joueur pour remonter plus loin.</p>';
  return h;
}

// ---------- detail ----------
var ZN = { '': 'Corps',  head: 'Tête', chest: 'Torse', belly: 'Ventre', larm: 'Bras gauche', rarm: 'Bras droit', lleg: 'Jambe gauche', rleg: 'Jambe droite' };
var ZP = { head: [46, 20], chest: [46, 62], belly: [46, 92], larm: [74, 76], rarm: [18, 76], lleg: [57, 145], rleg: [35, 145] };
function lbody(hits) {
  var n = {}; hits.forEach(function (h) { if (h.z) n[h.z] = (n[h.z] || 0) + 1; });
  function f(z) { return n[z] ? 'fill="var(--alert)" fill-opacity="' + Math.min(.75, .3 + n[z] * .15) + '"' : 'fill="var(--bg-700)"'; }
  return '<svg viewBox="0 0 92 200" stroke="#4a5866" stroke-width="1">' +
    '<circle cx="46" cy="20" r="14" ' + f('head') + '/><path d="M28 40h36l-2 40H30z" ' + f('chest') + '/><path d="M30 82h32l2 24H28z" ' + f('belly') + '/>' +
    '<path d="M24 40l-12 14 4 52h8l2-46z" ' + f('rarm') + '/><path d="M68 40l12 14-4 52h-8l-2-46z" ' + f('larm') + '/>' +
    '<path d="M28 108h17l-2 84H31z" ' + f('rleg') + '/><path d="M47 108h17l-3 84H49z" ' + f('lleg') + '/>' +
    Object.keys(n).map(function (z) { return '<text x="' + ZP[z][0] + '" y="' + (ZP[z][1] + 5) + '" text-anchor="middle" stroke="none" fill="var(--ink)" style="font:700 15px var(--fd)">' + n[z] + '</text>'; }).join('') + '</svg>';
}
function lhits(d) {
  var hp = d.hp0, ar = d.ar0;
  return d.hits.map(function (h) {
    hp -= h.hp; ar -= h.ar; var lost = h.hp + h.ar, tot = Math.max(d.hp0 + d.ar0, 100);
    return '<div class="lg-h"><time>+' + lsec(h.t) + '</time><span class="z"><b>' + ZN[h.z || ''] + '</b> <span>' + (h.helmet ? 'casque cassé, ' : '') + (Math.max(0, hp) + ' PV' + (d.ar0 ? ', ' + Math.max(0, ar) + ' Kevlar' : '')) + '</span></span><em>' + (lost ? '−' + lost : '0') + '</em>' +
      '<div class="lg-bar"><u style="width:' + Math.max(0, hp) / tot * 100 + '%"></u><i style="width:' + Math.max(0, ar) / tot * 100 + '%"></i><span class="l1" style="width:' + lost / tot * 100 + '%"></span></div></div>';
  }).join('');
}
function lfacts(list) { return '<ul class="lg-facts">' + list.map(function (f) { return '<li><span>' + esc(f[0]) + '</span><span>' + esc(f[1]) + '</span></li>'; }).join('') + '</ul>'; }
function ldetHTML() {
  var x = lfind(lsel), D = ldet && ldet.id === lsel ? ldet : null;
  if (D && D.gone) return '<p class="empty">Ce log n’est plus lisible.</p>';
  if (!x) return '<p class="empty">' + (lsel ? 'Chargement…' : 'Clique une ligne pour voir le détail.') + '</p>';
  var d = x.d, a = x.p[0], b = x.p[1] && x.p[1].k !== x.p[0].k ? x.p[1] : null, gun = !!d.shots;
  var h = '<h2>' + lline(x) + '</h2><p class="d0">' + LT[x.a][1] + ' · ' + (x.n ? 'round ' + x.n : 'avant le premier round') + ' · ' + lday(x) + ' à ' + lclock(x, true) + '</p>';
  if (lsub(x) && !d.nh) h += '<p class="d0">' + lsub(x) + '</p>';
  if (d.nh && x.a !== 'bombkill') h += '<div class="lg-key"><div><b>' + d.dist + ' m</b><span>distance</span></div><div><b>' + d.nh + (gun ? ' / ' + d.shots : '') + '</b><span>' + (gun ? 'balles touchées / tirées' : 'coups') + '</span></div><div><b>' + (d.hd || 0) + '</b><span>dans la tête</span></div><div><b>' + lsec(d.dur) + '</b><span>' + (x.a !== 'hurt' ? 'du 1ᵉʳ coup à la mort' : 'de combat') + '</span></div></div>';
  if (x.f) h += '<div class="lg-warnbox"><b>À vérifier</b>' + esc(x.f) + '</div>';
  if (D && D.hits && D.hits.length) h += '<h3>' + (gun ? 'Balle par balle' : 'Coup par coup') + '</h3><div class="lg-fight">' + lbody(D.hits) + '<div class="lg-hits">' + lhits({ hits: D.hits, hp0: D.hp0 || 0, ar0: D.ar0 || 0 }) + (d.nh > D.hits.length ? '<p class="empty">Et ' + (d.nh - D.hits.length) + ' de plus.</p>' : '') + '</div></div>';
  if (D && D.facts && D.facts.length) h += '<h3>Ce que le serveur a vu</h3>' + lfacts(D.facts);
  h += '<div class="lg-do">';
  if (D && D.scene) h += '<button class="lg-p" data-lgdo="scene">Voir la scène en jeu</button>';
  if (D && D.place) h += '<button data-lgdo="goto"' + lock('jb_teleport') + '>Aller sur place</button>';
  if (D && D.refund) h += D.refund.by ? '<button disabled>Déjà remboursé par ' + esc(D.refund.by) + '</button>' : '<button data-lgdo="refund"' + lock('jb_refund') + '>Rembourser ' + esc((x.p[1] || a).n) + '</button>';
  if (a && a.k !== 'console' && LT[x.a][0] !== 'staff') h += '<button data-lgdo="warn"' + lock('jb_warn') + '>Avertir ' + esc(a.n) + '</button>';
  h += '<button data-lgdo="copy">Copier</button></div>';
  if (D && a) {
    var near = (D.near || []).filter(lknown);
    h += '<h3>Une minute avant et après, pour ' + esc(a.n) + (b ? ' et ' + esc(b.n) : '') + '</h3><div class="lg-ctx">' + (near.length ? near.map(function (y) { return lrow(y, x); }).join('') : '<p class="empty">Rien d’autre.</p>') + '</div>';
  }
  return h;
}

// One line to paste on Discord
function lcopy(x) {
  return '[' + lday(x) + ' ' + lclock(x, true) + (x.n ? ', round ' + x.n + ' à ' + mmss(x.t) : '') + '] ' + lplain(lline(x)) + (lsub(x) ? ' (' + lplain(lsub(x)) + ')' : '') + (x.f ? ' [À vérifier : ' + x.f + ']' : '');
}
// "Avertir": the Avertissements tab opens on this player with the log in the note, once its data is there
var lwarn = null;
JB.on('warns', function () {
  if (!lwarn || tab !== 'warns') return;
  var o = lwarn; lwarn = null;
  if (!W.players.some(function (p) { return p.key === o.key; })) W.players.push({ key: o.key, n: o.n, sid: '', t: 'off', on: false, pts: 0, total: 0 });
  wselect(o.key); wnote = o.note; render();
});
function lbutton(what) {
  var x = lfind(lsel); if (what === 'duty') { req({ what: 'logdo', a: 'duty' }); setTimeout(function () { lfetch(); }, 400); return; }
  if (!x) return;
  if (what === 'copy') { if (window.jb && jb.copy) jb.copy(lcopy(x)); toast('Copié, colle-le où tu veux', true); return; }
  if (what === 'refund') {
    var v = x.p[1] || x.p[0], id = ldet.refund.id, on = S.players.filter(function (p) { return p.key === v.k; })[0];
    if (!on) { toast(v.n + ' n’est plus connecté', false); return; }
    tab = 'players'; selectPlayer(on.uid, true); death = id; sub = 'refund'; render(); return;
  }
  if (what === 'warn') {
    // the log goes in the note of the warning. A player who left and never had a warning is found by his id.
    lwarn = { key: x.p[0].k, n: x.p[0].n, note: lcopy(x).slice(0, 200) };
    tab = 'warns'; req({ what: 'warns' }); setTimeout(function () { if (lwarn) req({ what: 'warns' }); }, 700); render(); return;
  }
  req({ what: 'logdo', id: lsel, a: what });
}

// ---------- mount and partial updates ----------
function lset(sel, html, keep) { var e = $(sel); if (!e || e._h === html) return; var s = e.scrollTop; e.innerHTML = html; e._h = html; e.scrollTop = keep ? s : 0; }
function lparts(what, keep) {
  if (tab !== 'logs' || !L || !$('.lg-rows')) return;
  lset('.lg-side', lsideHTML(), true); lset('#lgchips', lchipsHTML(), true); lset('#lgstrip', lstripHTML(), true);
  if (what !== 'det') { lset('.lg-rows', lrowsHTML(), keep); lloading = false; lscroll(); }
  [].forEach.call(document.querySelectorAll('.lg-rows .lg-r'), function (e) { e.classList.toggle('on', +e.getAttribute('data-lgr') === lsel); });
  if (what !== 'rows') lset('.lg-det', ldetHTML(), false);
  [].forEach.call(document.querySelectorAll('[data-lgp]'), function (e) { e.classList.toggle('on', e.getAttribute('data-lgp') === lper); });
  var v = $('#lglive'); if (!v) return; v.textContent = llive ? 'En direct' : 'En pause'; v.classList.toggle('on', llive);
  lnew();
}
function lnew() { var b = $('#lgnew'); if (b) { b.textContent = lz(lfresh.length, 'nouvelle action', 'nouvelles actions'); b.style.display = lfresh.length ? '' : 'none'; } }
// Near the bottom: the next page
function lscroll() { var r = $('.lg-rows'); if (r && L.more && !lloading && r.scrollTop + r.clientHeight > r.scrollHeight - 300) lfetch(true); }
function linsert(rows) { // newest first; a fight is written when it ends, so it may belong a few lines lower
  rows.forEach(function (x) {
    var i = 0; while (i < L.rows.length && (L.rows[i].at > x.at || (L.rows[i].at === x.at && L.rows[i].id > x.id))) i++;
    if (!L.rows[i] || L.rows[i].id !== x.id) L.rows.splice(i, 0, x);
  });
}
function lflush() { linsert(lfresh); lfresh = []; }
function logsMount() {
  var m = !L ? 'wait' : L.locked && lper === 'round' ? 'lock' : 'open';
  if ($('.lg:not(.dt)') && lview === m) return;
  var typing = document.activeElement && document.activeElement.id === 'lgq';
  lview = m;
  if (m === 'wait') { $('#body').innerHTML = '<div class="lg"><p class="empty" style="padding:20px">Chargement des logs…</p></div>'; return; }
  if (m === 'lock') {
    $('#body').innerHTML = '<div class="lg"><div class="lg-lock"><h2>Round en cours masqué</h2><p>Tu joues ce round : ces logs te diraient qui crochète quelle porte et où. Prends ton service pour les lire, ou regarde les rounds terminés.</p><div class="lg-do"><button class="lg-p" data-lgdo="duty"' + lock('jb_duty') + '>Prendre mon service</button><button data-lgp="all">Rounds terminés</button></div></div></div>';
    return;
  }
  $('#body').innerHTML = '<div class="lg"><div class="lg-side"></div><div class="lg-mid"><div class="lg-top"><div class="lg-find"><input id="lgq" maxlength="80" placeholder="Pseudo, arme, porte, mot du chat…"><div class="lg-per"><button data-lgp="round">Ce round</button><button data-lgp="all">Avant aussi</button></div><button id="lglive" class="lg-live" data-lgx="live"></button></div><div class="lg-chips" id="lgchips"></div><div id="lgstrip"></div></div><div class="lg-rows"></div><button class="lg-new" id="lgnew" data-lgx="top"></button></div><div class="lg-det"></div></div>';
  $('#lgq').value = lq; if (typing) $('#lgq').focus();
  $('.lg-rows').addEventListener('scroll', function () { if (this.scrollTop < 8 && lfresh.length) { lflush(); lparts('rows', true); } lscroll(); });
  lparts('all');
}
function logsOpen() { lpoll = 0; lfetch(); }
document.addEventListener('click', function (e) {
  if (tab !== 'logs') return;
  var el = e.target.closest('[data-lgw],[data-lgc],[data-lgt],[data-lgm],[data-lgp],[data-lgq],[data-lgx],[data-lgdo],[data-lgr]');
  if (!el || el.disabled) return;
  var g = function (k) { return el.getAttribute('data-lg' + k); };
  if (g('w')) {
    var pool = (L.rows || []).concat(ldet ? [ldet.row].concat(ldet.near || []) : []);
    pool.some(function (x) { return x && x.p.some(function (p) { if (p.k === g('w')) { lwho = p; return true; } }); }); lcat = 'all'; ltype = null; lfetch(); return;
  }
  if (g('c')) { lcat = g('c'); ltype = null; lfetch(); return; }
  if (g('t')) { ltype = ltype === g('t') ? null : g('t'); lfetch(); return; }
  if (g('m')) { lmin = lmin === +g('m') ? null : +g('m'); lfetch(); return; }
  if (g('p')) { lper = g('p'); lmin = null; lfetch(); return; }
  if (g('q')) { lq = g('q'); $('#lgq').value = lq; lfetch(); return; }
  if (g('x') === 'who') { lwho = null; lfetch(); return; }
  if (g('x') === 'live') { llive = !llive; if (llive) lfetch(); lparts('rows', true); return; }
  if (g('x') === 'top') { lflush(); lparts('rows'); return; }
  if (g('do')) { lbutton(g('do')); return; }
  if (g('r')) lopen(+g('r'));
});
document.addEventListener('input', function (e) { if (e.target.id === 'lgq') { lq = e.target.value; clearTimeout(ltypeT); ltypeT = setTimeout(function () { lfetch(); }, 250); } });
JB.on('logs', function (d) {
  if (d.sq !== lsq || d.per !== lper) return; // an older question
  clearTimeout(lwait);
  d.rows = d.rows || [];
  if (d.append) { L.rows = L.rows.concat(d.rows); L.more = d.more; lparts('rows', true); return; }
  L = d; lfresh = [];
  if (tab === 'logs') { if (lview === 'open') lparts('rows'); logsMount(); }
});
JB.on('logdet', function (d) { if (d.id !== lsel) return; ldet = d; lparts('det'); });
JB.on('lognew', function (d) {
  if (!L || tab !== 'logs') return;
  if (d.stale || d.round !== L.round || d.locked !== !!L.locked) { lfetch(); return; } // new round, or duty taken / left
  L.now = d.now; L.last = Math.max(L.last, d.last); L.live = d.live;
  var rows = (d.rows || []).filter(function (x) {
    if (!lknown(x) || (lper === 'round' && x.r !== L.round) || !lmatch(x, true)) return false;
    L.types[x.a] = (L.types[x.a] || 0) + 1; L.all++; if (x.f) L.flag++;
    if (!lmatch(x)) return false;
    if (L.mins) { var m = Math.floor(x.t / 60), c = LT[x.a][0], b = L.mins.filter(function (v) { return v[0] === m && v[1] === c; })[0]; if (b) b[2]++; else L.mins.push([m, c, 1]); }
    return true;
  });
  lfresh = lfresh.concat(rows);
  var r = $('.lg-rows');
  if (r && r.scrollTop <= 8) lflush();
  lparts('rows', true);
});
// live: only what is newer than the last line received. Not together with the 'state' request (see lask).
setInterval(function () { if (tab === 'logs' && L && llive && !(L.locked && lper === 'round' && ++lpoll % 2)) req({ what: 'lognew', last: L.last }); }, 2100);
// ---------- detections ----------
// Three classes, never mixed on screen: what the server saw itself, account facts, and mere suspicions.
var DCLS = {
  sure: ['Constaté', 'var(--alert)', 'Le serveur l’a vu lui-même'],
  info: ['Compte', 'var(--armor)', 'Un fait sur le compte, pas une triche'],
  sus: ['Soupçon', 'var(--warning)', 'Jamais une preuve : à regarder toi-même']
};
var DRESP = { off: 'Désactivée', note: 'Noter', alert: 'Alerter le staff', kick: 'Kick', ban: 'Ban 24 h' };
function dn(v) { return String(v == null ? '?' : v).replace('.', ','); }
function dhits(d) { return dz(d.hits, 'balle touchée', 'balles touchées') + ' sur ' + esc(d.shots) + ' tirs, ' + dz(d.hd, 'tête', 'têtes'); }
function dz(v, a, b) { return esc(dn(v)) + ' ' + (v > 1 ? b : a); }
// type: [class, name, sentence(d), what else it can be, answers allowed]
var DT = {
  admin: ['sure', 'Ordre admin sans permission', function (d) { return d.test ? 'A tapé une commande de test réservée aux superadmins. Refusé.' : 'A envoyé l’ordre « ' + esc(d.what) + ' » ' + (d.edit ? 'à l’éditeur de map' : 'au menu admin') + ' sans en avoir le droit. Refusé.'; },
    'Un staff rétrogradé avec le menu encore ouvert : celui qui a eu le droit pendant sa partie est ignoré. Pour une commande de test : un curieux.', ['off', 'note', 'alert']],
  shop: ['sure', 'Achat ou fabrication impossible', function (d) { return (d.craft ? 'A voulu fabriquer ' : 'A voulu acheter ') + '« ' + esc(d.what) + ' » ' + (d.dist ? 'à ' + dn(d.dist) + ' m ' + esc(d.from) + '. Le menu se ferme à ' + dn(d.max) + ' m.' : esc(d.why) + '.') + ' Refusé.'; },
    'Du lag ou une téléportation : compté seulement à plus de 11 m au-delà de la limite, et jamais juste après une téléportation.', ['off', 'note', 'alert']],
  trap: ['sure', 'Message piège', function (d) { return 'A envoyé « ' + esc(d.what) + ' », un message que rien n’utilise sur ce serveur.'; },
    'Un addon installé plus tard avec le même nom de message.', ['off', 'note', 'alert']],
  oneway: ['sure', 'Message à sens unique', function (d) { return 'A envoyé « ' + esc(d.what) + ' », un message que seul le serveur envoie. Son jeu ne le fait jamais seul.'; },
    'Un joueur connecté pendant une mise à jour du serveur.', ['off', 'note', 'alert']],
  fake: ['sure', 'Capture d’écran falsifiée', function (d) { return 'Son jeu a répondu à une capture (' + esc((DGM[d.m] || ['?'])[0]) + ') avec autre chose qu’une image valable.'; },
    'Une mise à jour du serveur pendant la capture. Refais-en une.', ['off', 'note', 'alert']],
  flood: ['sure', 'Spam de messages', function (d) { return dz(d.n, 'message', 'messages') + ' en une seconde' + (d.what ? ', surtout « ' + esc(d.what) + ' »' : '') + '. La limite est ' + esc(d.max) + '.'; },
    'Un bug d’un menu ou d’un addon : le spam est certain, l’intention non.', ['off', 'note', 'alert']],
  angle: ['sure', 'Angle de vue impossible', function (d) { return 'Regardait à ' + dn(d.deg) + '° vers le ' + (d.up ? 'haut' : 'bas') + '. Le jeu bloque la vue à 89°.'; },
    'Le recul d’une arme : à mesurer en jeu avant de sanctionner quoi que ce soit.', ['off', 'note', 'alert', 'kick', 'ban']],
  ownban: ['info', 'Propriétaire du jeu banni', function (d) { return 'Joue avec le jeu de ' + esc(d.owner) + ', banni du serveur' + (d.why ? ' pour « ' + esc(d.why) + ' »' : '') + '.'; },
    'Un frère ou une sœur du joueur banni, sur le même PC.', ['off', 'note', 'alert', 'kick']],
  evade: ['info', 'Même connexion qu’un banni', function (d) { return 'Joue avec la même connexion que ' + esc(d.n) + ' (' + esc(d.owner) + '), banni du serveur' + (d.why ? ' pour « ' + esc(d.why) + ' »' : '') + '.'; },
    'Un frère, une sœur ou un colocataire. Certaines connexions mobiles sont aussi partagées entre inconnus.', ['off', 'note', 'alert']],
  family: ['info', 'Partage familial', function (d) { return 'Joue avec le jeu de ' + esc(d.owner) + '.'; },
    'Presque toujours légitime. Utile seulement avec un autre fait.', ['off', 'note', 'alert', 'kick']],
  aim: ['sus', 'Flick bizarre', function (d) { return 'Vue tournée de ' + dn(d.deg) + '° d’un seul coup juste avant de toucher' + (d.back ? ', puis revenue aussitôt où elle était' : '') + '. Dans ce combat : ' + dhits(d) + '.'; },
    'Un bon joueur avec une souris très rapide. Le retour immédiat, lui, est très rare à la main.', ['off', 'note', 'alert']],
  far: ['sus', 'Têtes de loin en mouvement', function (d) { return dz(d.n, 'balle', 'balles') + ' dans la tête en 10 min, tirées de loin en bougeant. La dernière à ' + dn(d.dist) + ' m, avec ' + dz(d.turns, 'changement', 'changements') + ' de direction juste avant' + (d.air ? ', en l’air' : '') + '. Dans ce combat : ' + dhits(d) + '.'; },
    'De la chance, surtout avec une arme automatique.', ['off', 'note', 'alert']],
  heads: ['sus', 'Trop de balles dans la tête', function (d) { return esc(d.n) + ' de ses ' + esc(d.all) + ' dernières balles touchées à plus de 10 m, sur des joueurs qui bougeaient, étaient dans la tête.'; },
    'Un très bon joueur, surtout au tir coup par coup.', ['off', 'note', 'alert']],
  walls: ['sus', 'Suit un joueur à travers un mur', function (d) { return dz(d.n, 'fois', 'fois') + ' en 10 min. La dernière : viseur resté sur ' + esc(d.who) + ' pendant ' + dn(d.sec) + ' s derrière un mur, en tournant de ' + dn(d.deg) + '° pour le suivre.'; },
    'Un hasard, ou un décor transparent que le serveur prend pour un mur. Regarde-le jouer, et fais une capture.', ['off', 'note', 'alert']],
  recoil: ['sus', 'Aucun recul', function (d) { return esc(d.n) + ' balles de suite au ' + esc(d.w) + ' sans que sa vue bouge du tout.'; },
    'Un accessoire qui supprime le recul de cette arme.', ['off', 'note', 'alert']],
  trigger: ['sus', 'Tir trop rapide', function (d) { return 'Tire en moyenne ' + esc(d.ms) + ' ms après avoir eu l’ennemi dans le viseur, sur ' + esc(d.n) + ' de ses ' + esc(d.all) + ' derniers tirs.'; },
    'Un joueur qui tient un angle et tire au bon moment.', ['off', 'note', 'alert']],
  bhop: ['sus', 'Bunny hop trop parfait', function (d) { return esc(d.ok) + ' sauts réussis à l’instant exact, sur ' + esc(d.n) + ' à la suite.'; },
    'Le saut à la molette de la souris.', ['off', 'note', 'alert']]
};
var DORDER = ['sure', 'info', 'sus'];
var D = null, dsel = null, dview = 'open', dcls = null, dhurry = null;
function dknown(r) { return DT[r.a]; }
function dhead(c) { var i = 9; c.rows.filter(dknown).forEach(function (r) { i = Math.min(i, DORDER.indexOf(DT[r.a][0])); }); return DORDER[i] || 'info'; }
function dlist() {
  return D.cases.filter(function (c) { return dview === 'done' ? c.done : !c.done; })
    .filter(function (c) { return !dcls || c.rows.some(function (r) { return dknown(r) && DT[r.a][0] === dcls; }); })
    .sort(function (a, b) { return DORDER.indexOf(dhead(a)) - DORDER.indexOf(dhead(b)) || b.last - a.last; });
}
function dcase() { return D.cases.filter(function (c) { return c.k === dsel; })[0]; }
function dago(at) { return ago(Math.max(0, Math.floor(D.now - at))); }
function dtag(cls) { return '<span class="dt-tag" style="--dc:' + DCLS[cls][1] + '">' + DCLS[cls][0] + '</span>'; }

function dsideHTML() {
  var open = D.cases.filter(function (c) { return !c.done; }), done = D.cases.length - open.length;
  var h = '<button class="lg-cat' + (dview === 'open' ? ' on' : '') + '" style="--lc:var(--ink)" data-dt="view:open"><span>À traiter</span><em>' + open.length + '</em></button>';
  h += '<button class="lg-cat' + (dview === 'done' ? ' on' : '') + '" style="--lc:var(--ink)" data-dt="view:done"><span>Classés</span><em>' + done + '</em></button>';
  h += '<button class="lg-cat' + (dview === 'cfg' ? ' on' : '') + '" style="--lc:var(--ink)" data-dt="view:cfg"><span>Réglages</span></button>';
  if (can('jb_grab')) h += '<button class="lg-cat' + (dview === 'grab' ? ' on' : '') + '" style="--lc:var(--ink)" data-dt="view:grab"><span>Captures d’écran</span></button>';
  if (dview === 'cfg') return h;
  if (dview === 'grab') return h + '<div class="lg-sep"></div>' + S.players.map(function (p) { return '<button class="dt-p dt-gp' + (p.key === dgk ? ' on' : '') + '" style="--dc:' + (TEAM[p.t] || TEAM.spectator)[1] + '" data-dt="gsel:' + esc(p.key) + '"><b>' + esc(p.n) + '</b></button>'; }).join('');
  h += '<div class="lg-sep"></div><div class="dt-cls">' + DORDER.map(function (c) { return '<button class="' + (dcls === c ? 'on' : '') + '" style="--dc:' + DCLS[c][1] + '" data-dt="cls:' + c + '">' + DCLS[c][0] + '</button>'; }).join('') + '</div>';
  var list = dlist();
  h += list.map(function (c) {
    var hd = dhead(c), top = c.rows.filter(function (r) { return dknown(r) && DT[r.a][0] === hd; })[0];
    return '<button class="dt-p' + (c.k === dsel ? ' on' : '') + '" style="--dc:' + DCLS[hd][1] + '" data-dt="sel:' + esc(c.k) + '"><b>' + esc(c.n) + (c.on ? '' : ' <small>parti</small>') + '</b><span>' + (top ? DT[top.a][1] : '') + (c.rows.length > 1 ? ' + ' + (c.rows.length - 1) : '') + '</span><time>' + dago(c.last) + '</time></button>';
  }).join('');
  if (!list.length) h += '<p class="empty dt-pad">' + (dview === 'done' ? 'Aucun dossier classé.' : 'Rien à traiter.') + '</p>';
  return h;
}

function drowHTML(r) {
  var T = DT[r.a], c = DCLS[T[0]];
  return '<div class="dt-f" style="--dc:' + c[1] + '"><div class="dt-fh"><h3>' + T[1] + '</h3>' + dtag(T[0]) + (r.n > 1 ? '<em>' + esc(r.n) + ' fois</em>' : '') + '<time>' + dago(r.at) + (r.round ? ' · round ' + esc(r.round) + ' à ' + mmss(r.t) : '') + '</time></div>'
    + '<p>' + T[2](r.d || {}) + '</p><p class="dt-else"><b>Peut aussi être :</b> ' + T[3] + '</p>'
    + (r.log ? '<button data-dt="log:' + (+r.log) + '"' + lock('jb_logs') + '>Voir le combat dans les logs</button>' : '') + '</div>';
}
function dcaseHTML() {
  var c = dcase();
  if (!c) return '<div class="dt-none"><h2>' + (D.cases.length ? 'Choisis un joueur' : 'Aucune détection') + '</h2><p class="empty">Un joueur apparaît ici dès que le serveur remarque quelque chose. Un joueur propre n’apparaît jamais.</p></div>';
  var hd = dhead(c), rows = c.rows.filter(dknown).slice().sort(function (a, b) { return DORDER.indexOf(DT[a.a][0]) - DORDER.indexOf(DT[b.a][0]) || b.at - a.at; });
  var say = hd === 'sure' ? 'Le serveur a vu au moins une chose qu’un jeu normal ne fait pas.' : hd === 'info' ? 'Seulement des faits sur son compte. Rien ne dit qu’il triche.' : 'Seulement des soupçons. Regarde-le jouer avant de décider.';
  var h = '<div class="dt-top"><div><h2>' + esc(c.n) + ' <small>' + esc(c.sid) + '</small></h2><p>' + (c.on ? '<span class="lg-n" style="--c:' + (TEAM[c.t] || TEAM.spectator)[1] + '">' + (TEAM[c.t] || TEAM.spectator)[0] + '</span>, en jeu' : 'Déconnecté') + (c.time != null ? ' depuis ' + (c.time < 60 ? c.time + ' min' : Math.floor(c.time / 60) + ' h') : '') + ' · ' + (c.pts ? esc(c.pts) + ' pts d’avertissement' : 'aucun avertissement') + '</p></div></div>';
  h += '<p class="dt-say" style="--dc:' + DCLS[hd][1] + '">' + say + '</p>';
  if (c.done) h += '<p class="dt-done">' + (c.done.ok ? 'Fausse alerte' : 'Classé') + ' par ' + esc(c.done.by) + ', ' + dago(c.done.at) + '. Une nouvelle détection rouvre le dossier.</p>';
  h += '<div class="lg-do dt-do">';
  if (c.on) h += '<button class="lg-p" data-dt="do:watch"' + lock('jb_duty') + '>Le regarder jouer</button>';
  if (c.on) h += '<button data-dt="do:grab"' + lock('jb_grab') + '>Capturer son écran</button>';
  h += '<button data-dt="do:logs"' + lock('jb_logs') + '>Ses logs</button><button data-dt="do:warn"' + lock('jb_warn') + '>Avertir</button>';
  h += '<button class="dt-ban" data-dt="do:ban"' + lock('jb_ban') + '>Bannir</button>';
  if (!c.done) h += '<span class="dt-gap"></span><button data-dt="do:false">Fausse alerte</button><button data-dt="do:close">Classer</button>';
  else h += '<span class="dt-gap"></span><button data-dt="do:open">Rouvrir</button>';
  h += '</div>';
  if (dhurry === c.k) h += '<div class="dt-bans"><span>Bannir ' + esc(c.n) + ' pour « Cheat » :</span>' + (D.bans || []).map(function (m) { return '<button class="dt-ban" data-dt="do:ban' + (+m) + '">' + (m === 0 ? 'Définitif' : wdur(m)) + '</button>'; }).join('') + '<button data-dt="do:ban">Annuler</button></div>';
  return h + rows.map(drowHTML).join('');
}
function dcfgHTML() {
  var ed = can('jb_detect_cfg');
  var h = '<div class="dt-top"><div><h2>Réglages</h2><p>Ce que le serveur fait tout seul quand il détecte quelque chose. ' + (ed ? 'Chaque sanction automatique est écrite dans les logs.' : 'Seul un superadmin peut les changer.') + '</p></div></div>';
  (D.server || []).forEach(function (w) { h += '<div class="lg-warnbox"><b>' + esc(w.title) + '</b>' + esc(w.text) + '</div>'; });
  DORDER.forEach(function (c) {
    h += '<h3 class="dt-g" style="--dc:' + DCLS[c][1] + '">' + DCLS[c][0] + ' <small>' + DCLS[c][2] + '</small></h3>';
    Object.keys(DT).filter(function (a) { return DT[a][0] === c; }).forEach(function (a) {
      var st = (D.stats || {})[a] || {}, cur = (D.cfg || {})[a] || 'note';
      h += '<div class="dt-c"><div><b>' + DT[a][1] + '</b><span>' + (st.n ? dz(st.n, 'détection', 'détections') + ' en 30 jours' + (st.bad ? ', dont ' + dz(st.bad, 'fausse alerte', 'fausses alertes') : '') : 'Rien en 30 jours') + '</span></div><div class="dt-seg">'
        + Object.keys(DRESP).map(function (r) { return DT[a][4].indexOf(r) < 0 ? '' : '<button class="' + (cur === r ? 'on ' : '') + 'r-' + r + '" data-dt="cfg:' + a + ':' + r + '"' + (ed ? '' : ' disabled') + '>' + DRESP[r] + '</button>'; }).join('') + '</div></div>';
    });
  });
  return h + '<p class="empty">Les tests de messages et les soupçons ne peuvent ni kick ni bannir tout seuls. Le staff n’est jamais sanctionné automatiquement.</p>';
}

// ---------- screen grabs ----------
var DGM = {
  final: ['Image finale', 'Ce que le jeu affiche, en pleine qualité'],
  pixels: ['Pixel par pixel', 'Lue point par point par une autre fonction du jeu, sur la même frame'],
  late: ['Retardée', 'Une seule image, prise à un moment au hasard 2 à 6 s après ta demande : un cheat qui se cache en la recevant s’est peut-être déjà réaffiché']
};
var DGS = {
  wait: 'En cours…', ready: 'Réception…', done: 'Réception…', lost: 'Transfert interrompu.', menu: 'Refusée : son menu Échap est resté ouvert.', empty: 'Vide : son jeu n’a rien renvoyé.',
  error: 'Réponse invalide : son jeu a renvoyé autre chose qu’une image.', silent: 'Aucune réponse. Jeu en arrière-plan, grosse perte de connexion, ou capture bloquée.', left: 'Il a quitté le serveur.'
};
var DGH = [[270, 'rapide'], [540, ''], [720, ''], [1080, 'lent']], dgh = 720;
var dgk = null, dshots = [];
function dgrab(m) { if (dgk) req({ what: 'grab', key: dgk, m: m || 'all', h: dgh }); }
function dgstate(g) { return g.pc ? 'Réception… ' + g.pc + ' %' : g.m === 'late' && g.st === 'wait' ? 'Prise au hasard, 2 à 6 s après la demande…' : DGS[g.st] || ''; }
function dgrabHTML() {
  var p = S.players.filter(function (x) { return x.key === dgk; })[0], own = dshots.filter(function (g) { return g.key === dgk; });
  if (!p && !own.length) return '<div class="dt-none"><h2>Captures d’écran</h2><p class="empty">Choisis un joueur. L’image est celle de son jeu, jamais de son bureau.</p></div>';
  var h = '<div class="dt-top"><div><h2>' + esc(p ? p.n : own[0].n) + '</h2><p>Un cheat peut se cacher d’une méthode, plus rarement des trois. Une image propre ne prouve pas qu’il est propre.</p></div></div>';
  if (p) h += '<div class="lg-do dt-do"><button class="lg-p" data-dt="grab:">Les trois méthodes</button>' + Object.keys(DGM).map(function (m) { return '<button data-dt="grab:' + m + '" data-tip="' + DGM[m][1] + '">' + DGM[m][0] + '</button>'; }).join('') + '</div>'
    + '<div class="dt-res"><span>Résolution du pixel par pixel</span><div class="dt-seg">' + DGH.map(function (r) { return '<button class="' + (dgh === r[0] ? 'on' : '') + '" data-dt="gres:' + r[0] + '">' + r[0] + 'p' + (r[1] ? ' <small>' + r[1] + '</small>' : '') + '</button>'; }).join('') + '</div><span class="dt-hint">Jamais plus que l’écran du joueur. Les deux autres sont toujours en pleine résolution.</span></div>';
  h += '<div class="dt-shots">' + own.map(function (g) {
    var note = g.diff ? 'Ne montre pas la même chose que l’image finale, prise sur la même frame.' : g.dark ? 'Image noire ou unie : capture bloquée, ou écran de chargement.' : '';
    return '<div class="dt-shot"><div class="dt-img"' + (g.img ? ' data-dt="gbig:' + g.id + '"' : '') + '>' + (g.img ? '<img src="' + g.img + '">' : '<span id="dgp' + g.id + '">' + dgstate(g) + '</span>') + '</div><b>' + DGM[g.m][0] + '</b> <time>' + lclock(g, true) + (g.cw && g.img ? ' · ' + g.cw + ' × ' + g.ch : '') + '</time>'
      + (note ? '<p class="fl">' + note + '</p>' : '<p>' + DGM[g.m][1] + '</p>') + (g.img ? '<button data-dt="gsave:' + g.id + '">Enregistrer</button>' : '') + '</div>';
  }).join('') + '</div>';
  return h;
}
// 16 x 9 average colors of a picture, to compare two of them and to spot a black one
function dcells(src) {
  var c = document.createElement('canvas'), x = c.getContext('2d'); c.width = 128; c.height = 72;
  x.drawImage(src, 0, 0, 128, 72);
  var d = x.getImageData(0, 0, 128, 72).data, out = [];
  for (var i = 0; i < 144; i++) out.push([0, 0, 0]);
  for (var y = 0; y < 72; y++) for (var u = 0; u < 128; u++) { var o = out[(y >> 3) * 16 + (u >> 3)], k = (y * 128 + u) * 4; for (var n = 0; n < 3; n++) o[n] += d[k + n] / 64; }
  return out;
}
function dcheck(g, src) {
  g.cells = dcells(src);
  var lo = 255, hi = 0; g.cells.forEach(function (c) { var v = (c[0] + c[1] + c[2]) / 3; lo = Math.min(lo, v); hi = Math.max(hi, v); });
  g.dark = hi - lo < 4;
  if (!g.b) return;
  var f = dshots.filter(function (x) { return x.b === g.b && x.m === 'final' && x.cells; })[0], q = dshots.filter(function (x) { return x.b === g.b && x.m === 'pixels' && x.cells; })[0];
  if (!f || !q) return;
  var bad = 0; f.cells.forEach(function (c, i) { if ((Math.abs(c[0] - q.cells[i][0]) + Math.abs(c[1] - q.cells[i][1]) + Math.abs(c[2] - q.cells[i][2])) / 3 > 40) bad++; });
  q.diff = bad >= 6; // a few blocks may differ: thin lines, text
}
JB.on('grab', function (d) {
  if (!DGM[d.m]) return;
  var g = dshots.filter(function (x) { return x.id === d.id; })[0];
  if (d.st === 'wait') { dshots = dshots.filter(function (x) { return x.id !== d.id; }); dshots.unshift(d); if (dshots.length > 12) dshots.pop(); }
  else if (g) { g.st = d.st; if (d.st !== 'done') g.pc = 0; if (d.st === 'ready' && window.jb && jb.grabfetch) jb.grabfetch(String(d.id)); }
  dparts(true);
});
JB.on('grabimg', function (d) {
  var g = dshots.filter(function (x) { return x.id === d.id; })[0];
  if (!g || !/^[A-Za-z0-9+\/=]+$/.test(d.img)) return;
  var e = new Image();
  e.onload = function () { g.cw = e.naturalWidth; g.ch = e.naturalHeight; dcheck(g, e); g.img = e.src; dparts(true); };
  e.onerror = function () { g.st = 'error'; dparts(true); };
  e.src = 'data:image/jpeg;base64,' + d.img;
});
// pixels: strips of raw red, green, blue, each one minus the point on its left (cl_grab.lua)
JB.on('grabstrip', function (d) {
  var g = dshots.filter(function (x) { return x.id === d.id; })[0];
  if (!g || g.m !== 'pixels') return;
  if (!g.cv) { g.cv = document.createElement('canvas'); g.cv.width = d.w; g.cv.height = d.h; }
  var raw = atob(d.img), rows = raw.length / (d.w * 3), x = g.cv.getContext('2d'), im = x.createImageData(d.w, rows), o = im.data, k = 0, p = 0;
  for (var y = 0; y < rows; y++) for (var u = 0, r = 0, v = 0, b = 0; u < d.w; u++) {
    r = (r + raw.charCodeAt(k++)) & 255; v = (v + raw.charCodeAt(k++)) & 255; b = (b + raw.charCodeAt(k++)) & 255;
    o[p++] = r; o[p++] = v; o[p++] = b; o[p++] = 255;
  }
  x.putImageData(im, 0, (d.i - 1) * d.rows);
  g.pc = Math.round(d.i / d.n * 100);
  if (d.i < d.n) { var e = document.getElementById('dgp' + g.id); if (e) e.textContent = dgstate(g); return; } // the other pictures are not drawn again
  dcheck(g, g.cv); g.cw = d.w; g.ch = d.h; g.img = g.cv.toDataURL('image/png'); g.jpg = g.cv.toDataURL('image/jpeg', .92).split(',')[1]; g.cv = null; dparts(true);
});
function dfull(g) { // the whole window, a click closes it
  var e = document.createElement('div'); e.className = 'dt-full'; e.innerHTML = '<img src="' + g.img + '">';
  e.onclick = function () { e.remove(); }; document.body.appendChild(e);
}
JB.on('detectwatch', function () { if (window.jb && jb.close) jb.close(); });

function dparts(keep) {
  if (tab !== 'detect' || !D) return;
  if (!$('.dt')) $('#body').innerHTML = '<div class="lg dt"><div class="lg-side"></div><div class="dt-main"></div></div>';
  if (dview !== 'cfg' && dview !== 'grab' && !dcase()) { var l = dlist(); dsel = l[0] ? l[0].k : null; }
  lset('.dt .lg-side', dsideHTML(), true);
  lset('.dt-main', dview === 'cfg' ? dcfgHTML() : dview === 'grab' ? dgrabHTML() : dcaseHTML(), keep);
}
function detectMount() {
  if (!D) { if (!$('.dt-wait')) $('#body').innerHTML = '<div class="dt-wait view empty">Chargement des détections…</div>'; return; }
  dparts(true);
}
function detectOpen() { req({ what: 'detect' }); }
function ddo(what) {
  var c = dcase(); if (!c) return;
  if (what === 'ban') { dhurry = dhurry === c.k ? null : c.k; dparts(true); return; }
  dhurry = null;
  if (what.slice(0, 3) === 'ban') { req({ what: 'detectdo', a: 'ban', key: c.k, minutes: +what.slice(3) }); return; }
  if (what === 'grab') { dview = 'grab'; dgk = c.k; dgrab(''); dparts(false); return; }
  if (what === 'logs') { lwho = { k: c.k, n: c.n, t: c.t }; lcat = 'all'; ltype = null; lmin = null; lper = 'all'; tab = 'logs'; render(); lfetch(); return; }
  if (what === 'warn') { lwarn = { key: c.k, n: c.n, note: c.rows.filter(dknown).map(function (r) { return DT[r.a][1]; }).join(', ').slice(0, 200) }; tab = 'warns'; req({ what: 'warns' }); render(); return; }
  req({ what: 'detectdo', a: what, key: c.k });
}
document.addEventListener('click', function (e) {
  if (tab !== 'detect') return;
  var el = e.target.closest('[data-dt]'); if (!el || el.disabled) return;
  var v = el.getAttribute('data-dt'), i = v.indexOf(':'), k = v.slice(0, i), x = v.slice(i + 1);
  if (k === 'view') { dview = x; dhurry = null; dsel = null; dparts(false); }
  else if (k === 'cls') { dcls = dcls === x ? null : x; if (dlist().map(function (c) { return c.k; }).indexOf(dsel) < 0) dsel = null; dparts(false); }
  else if (k === 'sel') { dsel = x; dhurry = null; dparts(false); }
  else if (k === 'gsel') { dgk = x; dparts(false); }
  else if (k === 'grab') dgrab(x);
  else if (k === 'gsave') { var sv = dshots.filter(function (s) { return s.id === +x; })[0]; if (sv && window.jb && jb.grabsave) jb.grabsave(x, sv.jpg || ''); }
  else if (k === 'gres') { dgh = +x; dparts(true); }
  else if (k === 'gbig') { var bg = dshots.filter(function (s) { return s.id === +x; })[0]; if (bg) dfull(bg); }
  else if (k === 'cfg') { x = x.split(':'); req({ what: 'detectcfg', type: x[0], to: x[1] }); }
  else if (k === 'log') { lwho = null; lq = ''; lcat = 'all'; ltype = null; lmin = null; lper = 'all'; tab = 'logs'; render(); lfetch(); lopen(+x); }
  else if (k === 'do') ddo(x);
});
JB.on('detect', function (d) { d.cases = d.cases || []; D = d; if (tab === 'detect') dparts(true); });
setInterval(function () { if (tab === 'detect') detectOpen(); }, 5000);
// ---------- guns (arccw/sv_gun_damage.lua) ----------
// G = last answer of the server, GD = what is being set here, sent with "Appliquer". Nothing is redrawn while a slider moves, only the numbers.
var G = null, GD = null, gdist = 5, guse = 'month';
var GKNOB = [['all', 'Toutes les armes', 'Le réglage général'], ['head', 'Tête', 'En plus du général'], ['limbs', 'Bras et jambes', 'En plus du général']];
var GPRE = [['Origine', 100, 100, 100], ['Plus doux', 75, 100, 100], ['Combats longs', 50, 100, 100], ['Viser la tête', 50, 170, 80]];
function gcopy(c) { return JSON.parse(JSON.stringify(c)); }
function gsame(a, b) { return a.all === b.all && a.head === b.head && a.limbs === b.limbs && a.pierce === b.pierce && G.guns.every(function (g) { return a.w[g.id] === b.w[g.id]; }); }
function gdirty() { return !!(G && GD && !gsame(G.cfg, GD)); }
// Trigger pulls to kill 100 PV, every pellet on target. Same steps as the server: Kevlar first, rounded, what is left goes to health.
function gshots(g, c, zone, armor) {
  var f = gdist < g.r0 ? 0 : Math.max(0, Math.min(1, (gdist - g.r0) / Math.max(.001, g.r1 - g.r0)));
  var d = (g.max + (g.min - g.max) * f) * g[zone] * c.all / 100 * (c.w[g.id] || 100) / 100 * (zone === 'head' ? c.head / 100 : 1);
  var hp = 100, n = 0;
  while (hp > 0 && n < 200) {
    n++;
    for (var i = 0; i < g.num && hp > 0; i++) {
      if (d < armor) armor -= Math.max(1, Math.round(d)); else { hp -= d - armor; armor = 0; }
    }
  }
  return n;
}
function gcell(g, zone, armor) {
  var a = gshots(g, G.cfg, zone, armor), b = gshots(g, GD, zone, armor);
  return a === b ? '' + b : '<span class="was">' + a + ' →</span> <span class="now">' + b + '</span>';
}
function gtime(g, c) { return ((gshots(g, c, 'chest', 100) - 1) * g.delay).toFixed(1).replace('.', ',') + ' s'; }
function gtcell(g) { var a = gtime(g, G.cfg), b = gtime(g, GD); return a === b ? b : '<span class="was">' + a + ' →</span> <span class="now">' + b + '</span>'; }
function gseg(attr, list, cur) { return '<div class="dt-seg">' + list.map(function (x) { return '<button data-gd="' + attr + ':' + x[0] + '" class="' + (x[0] === cur ? 'on' : '') + '">' + x[1] + '</button>'; }).join('') + '</div>'; }
function gslider(k, v) { return '<input type="range" min="' + G.min + '" max="' + Math.max(200, v) + '" step="5" value="' + v + '" data-gk="' + k + '"' + lock('jb_weapons') + '>'; }
function gunsHTML() {
  var U = (guse === 'last' ? G.last : G.month) || {};
  return '<div class="gd"><div class="view"><div class="gd-top">' + GKNOB.map(function (k) {
    return '<div class="gd-k" data-gv="' + k[0] + '"><b>' + k[1] + '<i style="font-style:normal"></i></b><span>' + k[2] + '</span>' + gslider(k[0], GD[k[0]]) + '</div>';
  }).join('') + '</div>' +
  '<div class="gd-row"><div>Réglages tout prêts ' + '<div class="btns">' + GPRE.map(function (p, i) { return '<button data-gd="pre:' + i + '"' + lock('jb_weapons') + '>' + p[0] + '</button>'; }).join('') + '</div></div>' +
  '<label><input type="checkbox" id="gdp"' + (GD.pierce ? ' checked' : '') + lock('jb_weapons') + '>' + esc(G.guns.filter(function (g) { return g.pierce; }).map(function (g) { return g.n; }).join(' et ')) + ' : une balle dans un casque tue toujours</label></div>' +
  '<div class="gd-row"><div>Distance ' + gseg('dist', [[5, '5 m'], [25, '25 m'], [50, '50 m']], gdist) + '</div><div>Kills réels ' + gseg('use', [['month', G.days + ' jours']].concat(G.last ? [['last', 'Depuis le dernier réglage']] : []), guse) + '</div></div>' +
  '<table><colgroup><col style="width:14%"><col style="width:23%"><col><col><col><col><col><col style="width:7%"><col style="width:9%"></colgroup><thead><tr><th></th><th></th><th colspan="2">Tirs au corps</th><th colspan="2">Tirs à la tête</th><th></th><th colspan="2" class="use">Kills réels</th></tr>' +
  '<tr><th>Arme</th><th>Dégâts de cette arme</th><th>Sans Kevlar</th><th>Kevlar 100</th><th>Sans Kevlar</th><th>Kevlar 100</th><th>Temps, corps Kevlar 100</th><th class="use">Kills</th><th>Touches par kill</th></tr></thead><tbody>' +
  G.guns.map(function (g) {
    var u = U[g.n];
    return '<tr data-gr="' + g.id + '"><td>' + esc(g.n) + '</td><td><div class="sl">' + gslider('w:' + g.id, GD.w[g.id]) + '<i></i></div></td><td></td><td></td><td></td><td></td><td></td>' +
      '<td class="use"' + (u ? ' data-tip="' + u.hd + ' avec une balle dans la tête, à ' + u.m + ' m en général"' : '') + '>' + (u ? u.k : '<small>0</small>') + '</td><td>' + (u ? u.h : '<small>–</small>') + '</td></tr>';
  }).join('') + '</tbody></table>' +
  '<p class="hint">Nombre de tirs pour tuer un joueur à 100 PV, sans accessoire sur l’arme et sans compter la recharge. Un casque arrête en plus la première balle dans la tête, sauf celles des armes de la case ci-dessus. Pour les fusils à pompe, tous les plombs touchent. « Touches par kill » : la valeur du milieu, lue dans les logs. Couteau, poings et bombes ne changent pas.</p></div>' +
  '<div class="gd-foot"><p>' + (G.cfg.by ? 'Dernier réglage : ' + esc(G.cfg.by) + ', ' + wago(G.ago) + '. ' : 'Dégâts d’origine des armes. ') + permLine('jb_weapons') + '</p><button data-gd="undo">Annuler</button><button class="primary" style="margin:0" data-gd="save">Appliquer</button></div></div>';
}
function gnums() { // everything that follows the sliders
  GKNOB.forEach(function (k) { var e = $('[data-gv="' + k[0] + '"]'); e.classList.toggle('ch', GD[k[0]] !== G.cfg[k[0]]); e.querySelector('i').textContent = GD[k[0]] + ' %'; });
  G.guns.forEach(function (g) {
    var r = $('[data-gr="' + g.id + '"]'), t = r.children, s = r.querySelector('.sl');
    s.classList.toggle('ch', GD.w[g.id] !== G.cfg.w[g.id]); s.querySelector('i').textContent = GD.w[g.id] + ' %';
    [['chest', 0], ['chest', 100], ['head', 0], ['head', 100]].forEach(function (z, i) { t[2 + i].innerHTML = gcell(g, z[0], z[1]); });
    t[6].innerHTML = gtcell(g);
  });
  [].forEach.call(document.querySelectorAll('.gd-foot button'), function (b) { b.disabled = !gdirty() || !can('jb_weapons'); });
}
function gunsDraw() {
  var v = $('.gd .view'), s = v ? v.scrollTop : 0;
  $('#body').innerHTML = gunsHTML(); gnums();
  $('.gd .view').scrollTop = s;
}
function gunsMount() {
  if (!G) { if (!$('.gd-wait')) $('#body').innerHTML = '<div class="gd-wait view empty">Chargement des armes…</div>'; return; }
  if (!$('.gd')) gunsDraw();
}
function gunsOpen() { req({ what: 'guns' }); }
JB.on('guns', function (d) {
  var keep = gdirty() && !gsame(d.cfg, GD), was = G ? JSON.stringify([G.cfg, G.month, G.last]) : '';
  G = d; if (!keep) GD = gcopy(d.cfg);
  if (guse === 'last' && !G.last) guse = 'month';
  if (tab === 'guns' && (!$('.gd') || was !== JSON.stringify([G.cfg, G.month, G.last]))) gunsDraw();
});
document.addEventListener('input', function (e) {
  var k = tab === 'guns' && e.target.getAttribute('data-gk'); if (!k) return;
  if (k.slice(0, 2) === 'w:') GD.w[k.slice(2)] = +e.target.value; else GD[k] = +e.target.value;
  gnums();
});
document.addEventListener('change', function (e) { if (tab === 'guns' && e.target.id === 'gdp') { GD.pierce = e.target.checked; gnums(); } });
document.addEventListener('click', function (e) {
  if (tab !== 'guns') return;
  var el = e.target.closest('[data-gd]'); if (!el || el.disabled) return;
  var v = el.getAttribute('data-gd').split(':');
  if (v[0] === 'save') { req({ what: 'gunset', cfg: GD }); return; }
  if (v[0] === 'undo') GD = gcopy(G.cfg);
  else if (v[0] === 'pre') { var p = GPRE[+v[1]]; GD.all = p[1]; GD.head = p[2]; GD.limbs = p[3]; if (+v[1] === 0) { GD.pierce = true; G.guns.forEach(function (g) { GD.w[g.id] = 100; }); } }
  else if (v[0] === 'dist') gdist = +v[1];
  else if (v[0] === 'use') guse = v[1];
  gunsDraw();
});
setInterval(function () { if (tab === 'guns') gunsOpen(); }, 5000);
// ---------- gifts (coins/sv_coins_gifts.lua) ----------
// GI = last answer of the server, giat = when it came. Drawn again only when something else than the time changed.
var GI = null, giat = 0, gidrawn = '', gisong = 's1', gih = 1, gisure = null;
function gileft(g) { return g.paused || g.prep != null ? g.left : Math.max(0, g.left - (Date.now() - giat) / 1000); }
function gitime(s) { s = Math.ceil(s); var h = Math.floor(s / 3600); return h ? h + ' h ' + ('0' + Math.floor(s % 3600 / 60)).slice(-2) : mmss(s); }
function gilong(s) { var m = Math.max(1, Math.round(s / 60)), h = Math.floor(m / 60); return s < 60 || s % 60 && s < 600 ? gitime(s) + ' min' : h ? h + ' h' + (m % 60 ? ' ' + ('0' + m % 60).slice(-2) : '') : m + ' min'; }
function gicoins(n) { return n + (n === 1 ? ' coin' : ' coins'); }
function giby(g) { return 'Offert par ' + esc(g.by) + (g.free ? ', gratuit' : ''); }
// Two clicks to stop or remove: it can't be undone
function gibtn(what, e, g, label) {
  var sure = gisure === g.key;
  return '<button data-gi="' + what + ':' + e.id + ':' + g.key + '"' + (sure ? ' class="sure"' : '') + lock('jb_coins') + '>' + (sure ? 'Confirmer' : label) + '</button>';
}
function ginow(e) {
  var g = e.run;
  if (!g) {
    var w = e.wait, why = !w ? '' : w.gap ? 'Le prochain démarre après la pause entre deux cadeaux' : GI.round ? 'La manche finit trop tôt, le prochain attend la suivante' : 'Le prochain attend le début d’une manche';
    return '<div class="gf-now off"><b>Rien en cours</b>' + (why ? '<p>' + why + '</p>' : '') + '</div>';
  }
  return '<div class="gf-now"><b><span data-gl="' + e.id + '"></span> <small>' + (g.prep != null ? 'démarre' : g.paused ? 'en pause' : 'restantes') + '</small></b>' +
    (g.paused ? '<p class="w">Reprend à ' + e.need + ' joueurs (' + GI.players + ' connecté' + (GI.players > 1 ? 's' : '') + '), le temps est gardé</p>' : '') +
    (g.song ? '<p>' + esc(g.song) + '</p>' : '') + '<p>' + giby(g) + ' · ' + g.thanks + ' merci' + (g.thanks > 1 ? 's' : '') + '</p>' + gibtn('stop', e, g, 'Arrêter') +
    (g.free ? '' : '<p>Le temps non utilisé est rendu en coins</p>') + '</div>';
}
function giopts(e) {
  var l = e.id === 'radio' ? GI.songs : e.stack ? [[1, '1 h'], [2, '2 h'], [3, '3 h'], [6, '6 h']] : null, cur = e.id === 'radio' ? gisong : gih;
  return l ? '<div class="gf-o">' + l.map(function (x) { return '<button data-gi="' + (e.id === 'radio' ? 'song' : 'h') + ':' + x[0] + '" class="' + (x[0] === cur ? 'on' : '') + '">' + esc(x[1]) + '</button>'; }).join('') + '</div>' : '';
}
function giftsHTML() {
  return '<div class="view"><div class="gf">' + GI.list.map(function (e) {
    var full = e.q.length >= e.max, wait = e.run || e.round && !GI.round;
    return '<div class="gf-c"><h3>' + esc(e.name) + '</h3>' + ginow(e) +
      '<h4>Offrir gratuitement<small>' + (e.stack ? '' : gilong(e.time)) + '</small></h4>' + giopts(e) +
      '<button class="primary gf-go" style="margin-left:0" data-gi="start:' + e.id + '"' + (full ? ' disabled' : lock('jb_coins')) + '>' + (full ? 'File pleine' : wait ? 'Mettre en file' : 'Lancer') + '</button>' +
      '<h4>En attente<small>' + (e.q.length || '') + '</small></h4>' + (e.q.length ? e.q.map(function (g) {
        return '<div class="gf-q"><div><b>' + esc(g.by) + '</b><span>' + (g.song ? esc(g.song) : gilong(g.left)) + ' · ' + (g.free ? 'gratuit' : 'rend ' + gicoins(g.back)) + '</span></div>' + gibtn('drop', e, g, 'Retirer') + '</div>';
      }).join('') : '<p class="gf-no">Personne n’attend.</p>') + '</div>';
  }).join('') + '</div><p class="hint">Un cadeau lancé ici est annoncé à tout le serveur avec ton pseudo et passe avant ceux qui attendent. Il s’arrête si le serveur redémarre. Un cadeau acheté par un joueur, arrêté ou retiré, lui rend les coins du temps non utilisé, même s’il est déconnecté.</p>' + permLine('jb_coins') + '</div>';
}
function gitick() {
  if (tab !== 'gifts' || !GI) return;
  GI.list.forEach(function (e) {
    var el = $('[data-gl="' + e.id + '"]'); if (!el || !e.run) return;
    el.textContent = e.run.prep != null ? 'Dans ' + Math.max(0, Math.ceil(e.run.prep - (Date.now() - giat) / 1000)) + ' s' : gitime(gileft(e.run));
  });
}
function giftsDraw() {
  if (tab !== 'gifts' || !GI) return;
  var h = giftsHTML(), v = $('.gf') && $('#body .view'), s = v ? v.scrollTop : 0;
  if (!v || h !== gidrawn) { $('#body').innerHTML = gidrawn = h; $('#body .view').scrollTop = s; }
  gitick();
}
function giftsMount() { if (!GI) { if (!$('.gf-wait')) $('#body').innerHTML = '<div class="gf-wait view empty">Chargement des cadeaux…</div>'; } else giftsDraw(); }
function giftsOpen() { req({ what: 'gifts' }); }
JB.on('gifts', function (d) {
  d.list.forEach(function (e) { e.q = e.q || []; });
  GI = d; giat = Date.now(); giftsDraw();
});
document.addEventListener('click', function (e) {
  if (tab !== 'gifts') return;
  var el = e.target.closest('[data-gi]'); if (!el || el.disabled) return;
  var v = el.getAttribute('data-gi').split(':'), key = +v[2];
  if (v[0] === 'song') gisong = v[1];
  else if (v[0] === 'h') gih = +v[1];
  else if (v[0] === 'start') act({ a: 'gift_start', id: v[1], song: gisong, hours: gih });
  else if (gisure !== key) { gisure = key; clearTimeout(gitick.h); gitick.h = setTimeout(function () { gisure = null; giftsDraw(); }, 4000); }
  else { gisure = null; act({ a: v[0] === 'stop' ? 'gift_stop' : 'gift_drop', id: v[1], key: key }); }
  giftsDraw();
});
setInterval(gitick, 500);
// One second away from the 2 s "state" request: the server refuses two requests at the same moment
setTimeout(function () { setInterval(function () { if (tab === 'gifts') giftsOpen(); }, 2000); }, 1000);
// ---------- render ----------
function render() {
  if (!S) return;
  var r = S.round;
  $('#meta').innerHTML = 'Round <b>' + r.id + '</b> · ' + (r.active ? '<b>' + mmss(r.left) + '</b> restantes' : 'entre deux rounds') + ' · <b>' + S.players.length + '</b> joueurs · Dehors <b>' + r.outside + ' / ' + r.need + '</b>';
  [].forEach.call(document.querySelectorAll('#tabs button'), function (b) { b.classList.toggle('on', b.getAttribute('data-t') === tab); });
  var body = $('#body');
  var scroll = body.querySelector('.view') ? body.querySelector('.view').scrollTop : 0;
  var rowsScroll = body.querySelector('.rows') ? body.querySelector('.rows').scrollTop : 0;
  var evScroll = body.querySelector('.ev') ? body.querySelector('.ev').scrollTop : 0;
  var ae = document.activeElement, focused = ae && (ae.id === 'q' || ae.id === 'xpn') ? ae.id : null, caret = focused ? ae.selectionStart : 0;
  var wt = $('#tabw'); if (wt) wt.style.display = (can('jb_warn') || can('jb_warn_revoke')) ? '' : 'none';
  var bt = $('#tabb'); if (bt) bt.style.display = (can('jb_badges') || can('jb_badge_give')) ? '' : 'none';
  var tt = $('#tabt'); if (tt) tt.style.display = can('jb_titles') ? '' : 'none';
  var gt = $('#tabgun'); if (gt) gt.style.display = can('jb_weapons') ? '' : 'none';
  var gf = $('#tabgift'); if (gf) gf.style.display = can('jb_coins') ? '' : 'none';
  var dt = $('#tabd'); if (dt) { dt.style.display = can('jb_detect') ? '' : 'none'; lset('#tabd', 'Détections' + (S.detect ? '<span class="dt-n">' + (+S.detect) + '</span>' : ''), true); }
  if (warnTyping() || badgeTyping() || titlesTyping()) return; // typing: the 2 s refresh must not wipe the field
  if (tab === 'detect') { detectMount(); return; } // updates itself, see the detections part
  if (tab === 'logs') { logsMount(); return; } // updates itself, see the logs part
  if (tab === 'guns') { gunsMount(); return; } // updates itself, see the guns part
  if (tab === 'gifts') { giftsMount(); return; } // updates itself, see the gifts part
  if (tab === 'server') body.innerHTML = serverHTML();
  else if (tab === 'stats') body.innerHTML = statsHTML();
  else if (tab === 'warns') body.innerHTML = warnsHTML();
  else if (tab === 'badges') body.innerHTML = badgesHTML();
  else if (tab === 'titles') body.innerHTML = titlesHTML();
  else {
    var p = player();
    if (!p && S.players.length) { p = S.players[0]; selectPlayer(p.uid, true); }
    body.innerHTML = listHTML() + '<div class="main">' + (p ? whoHTML(p) + '<div class="view">' + (sub === 'refund' ? refundHTML(p) : sub === 'actions' ? actionsHTML(p) : giveHTML(p)) + '</div>' : '<div class="view empty">Aucun joueur.</div>') + '</div>';
  }
  var v = body.querySelector('.view'); if (v) v.scrollTop = scroll;
  var rw = body.querySelector('.rows'); if (rw) rw.scrollTop = rowsScroll;
  var ev = body.querySelector('.ev'); if (ev) ev.scrollTop = evScroll;
  if (focused) { var i = $('#' + focused); if (i) { i.focus(); i.setSelectionRange(caret, caret); } }
}

function selectPlayer(uid, silent) {
  sel = uid; death = null; give = {}; xpn = '';
  var p = player();
  if (p) req({ what: 'deaths', key: p.key });
  if (!silent) render();
}

JB.on('state', function (d) { S = d; render(); });
JB.on('deaths', function (d) { DEATHS[d.key] = d.list || []; render(); });
JB.on('stats', function (d) { STATS = d; if (tab === 'stats') render(); });
JB.on('toast', function (d) {
  toast(d.text, d.ok);
  var p = player();
  if (p) req({ what: 'deaths', key: p.key });
  if (tab === 'stats') req({ what: 'stats' });
});
window.JB.recv = function (m) { JB.emit(m.kind, m.data); };

document.addEventListener('click', function (e) {
  var b = e.target.closest('button,input');
  if (!b || b.disabled) return;
  var g = function (k) { return b.getAttribute('data-' + k); };
  var p = player();
  if (g('close')) { if (window.jb && jb.close) jb.close(); return; }
  if (g('t')) { tab = g('t'); if (tab === 'stats') req({ what: 'stats' }); if (tab === 'titles') titlesAsk(); if (tab === 'logs') logsOpen(); if (tab === 'detect') detectOpen(); if (tab === 'guns') gunsOpen(); if (tab === 'gifts') giftsOpen(); if (tab === 'warns') { req({ what: 'warns' }); if (wsel) req({ what: 'warnhist', key: wsel }); } if (tab === 'badges') { req({ what: 'badges' }); if (bsel && bsel !== '__new' && bsel !== '__slots') req({ what: 'badgeowners', id: bsel }); } render(); return; }
  if (tab === 'warns' && warnClick(b)) return;
  if (tab === 'badges' && badgeClick(b)) return;
  if (tab === 'titles' && titlesClick(b)) return;
  if (g('f')) { filter = g('f'); render(); return; }
  if (g('p')) { selectPlayer(+g('p')); return; }
  if (g('s')) { sub = g('s'); render(); return; }
  if (g('d')) { death = +g('d'); render(); return; }
  if (g('sec')) { off[death + g('sec')] = !b.checked; render(); return; }
  if (b.name === 'kev') { kev = b.value; render(); return; }
  if (b.name === 'mode') { mode = b.value; return; }
  if (g('g')) { give[g('g')] = Math.max(0, Math.min(100, (give[g('g')] || 0) + +g('v'))); render(); return; }
  if (b.id === 'clrmats') { give = {}; render(); return; }
  if (!p && !g('a')) return;
  if (b.id === 'givemats') { act({ a: 'give_mats', uid: p.uid, mats: give }); give = {}; render(); return; }
  if (g('w')) { act({ a: 'give_weapon', uid: p.uid, 'class': g('w') }); return; }
  if (g('m')) { act({ a: 'give_money', uid: p.uid, amount: +g('m') }); return; }
  if (g('c')) { act({ a: 'give_coins', uid: p.uid, amount: +g('c') }); return; }
  if (g('xp')) { act({ a: 'give_xp', uid: p.uid, amount: +g('xp') }); return; }
  if (g('xpn')) { if (+xpn > 0) { act({ a: 'give_xp', uid: p.uid, amount: +xpn * +g('xpn') }); xpn = ''; render(); } else toast('Écris d’abord un montant', false); return; }
  if (g('xc')) { if (p.cls) act({ a: 'give_class_level', uid: p.uid, id: p.cls.id, amount: +g('xc') }); return; }
  if (b.id === 'refund') {
    act({ a: 'refund', uid: p.uid, death: death, kev: kev, mode: mode,
      parts: { weap: !off[death + 'weap'], mats: !off[death + 'mats'], pocket: !off[death + 'pocket'], kev: !off[death + 'kev'], money: !off[death + 'money'] } });
    return;
  }
  if (g('a')) { var o = { a: g('a') }; if (p) o.uid = p.uid; if (g('team')) o.team = g('team'); act(o); }
});
document.addEventListener('input', function (e) { if (tab === 'warns' && warnInput(e)) return; if (tab === 'badges' && badgeInput(e)) return; if (tab === 'titles' && titlesInput(e)) return; if (e.target.id === 'q') { q = e.target.value; render(); } if (e.target.id === 'xpn') { xpn = e.target.value.replace(/\D/g, ''); if (xpn !== e.target.value) e.target.value = xpn; } });
document.addEventListener('mousemove', function (e) {
  var tip = $('#tip'), el = e.target.closest ? e.target.closest('[data-tip]') : null;
  if (!el) { tip.style.display = 'none'; return; }
  tip.textContent = el.getAttribute('data-tip'); tip.style.display = 'block';
  tip.style.left = (e.clientX + 14) + 'px'; tip.style.top = (e.clientY + 14) + 'px';
});
// live refresh while open
setInterval(function () { req({ what: 'state' }); }, 2000);
setInterval(function () { if (tab === 'stats') req({ what: 'stats' }); if (tab === 'warns') req({ what: 'warns' }); if (tab === 'titles') titlesAsk(); if (tab === 'badges' && !bdirty) req({ what: 'badges' }); }, 5000);
})();
]==],
}

