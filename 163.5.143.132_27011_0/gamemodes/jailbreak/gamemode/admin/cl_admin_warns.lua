-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/admin/cl_admin_warns.lua
-- Warning notice shown to the warned player (and his own list with !warns). Server: sv_admin_warns.lua
JailBreak.UI:CloseMenus() -- Lua refresh: close cleanly before this file forgets its panel (!lib/cl_ui.lua)
local panel

local CSS = [==[
.dim{position:fixed;inset:0;background:rgba(6,8,10,.6)}
.card{position:fixed;left:50%;top:50%;transform:translate(-50%,-50%);width:560px;max-width:92vw;max-height:88vh;overflow-y:auto;
  background:rgba(14,18,22,.98);border:1px solid var(--line);border-top:4px solid var(--gc);border-radius:4px;padding:20px 22px}
.k{font:700 15px var(--font-display);color:var(--gc);text-transform:uppercase}
h1{margin:2px 0 12px;font:700 34px/1.05 var(--font-display)}
dl{display:grid;grid-template-columns:120px 1fr;gap:6px 12px;margin:0 0 14px;font-size:15px}
dt{color:var(--ink-muted)}dd{margin:0}
.box{background:var(--bg-800);border:1px solid var(--line);border-radius:3px;padding:10px 12px;margin-bottom:14px}
.box p{margin:8px 0 0;font-size:14px}
.gl{display:flex;justify-content:space-between;font:600 15px var(--font-display);margin-bottom:4px}.gl b{font-size:22px}
.gt{position:relative;height:12px;background:var(--bg-900);border:1px solid var(--line);border-radius:2px}
.gt .f{position:absolute;left:0;top:0;bottom:0}
.gt .tk{position:absolute;top:-4px;bottom:-4px;width:2px;background:var(--ink);opacity:.55}
.gk{position:relative;height:18px;font:600 12px var(--font-display);color:var(--ink-muted)}
.gk span{position:absolute;transform:translateX(-50%);white-space:nowrap;top:3px}.gk span.hit{color:var(--ink)}
button{width:100%;min-height:44px;font:600 18px var(--font-display);color:var(--ink);background:var(--bg-700);border:1px solid var(--line);border-radius:3px;cursor:pointer}
button:hover{border-color:#4a5866}
.list{display:flex;flex-direction:column;gap:6px;margin-bottom:14px}
.w{display:grid;grid-template-columns:76px 1fr auto;gap:4px 12px;align-items:center;background:var(--bg-800);border:1px solid var(--line);border-left:4px solid var(--c);border-radius:3px;padding:8px 10px}
.w .g{font:700 16px/1 var(--font-display);color:var(--c)}
.w .r b{font:600 16px var(--font-display)}.w .r span{display:block;font-size:13px;color:var(--ink-muted)}
.w .s{font:600 14px var(--font-display);text-align:right}
.w.dead{opacity:.5;border-left-color:var(--line)}.w.dead .g{color:var(--ink-muted)}
.w.rev .r b{text-decoration:line-through}
.empty{color:var(--ink-muted);margin:0 0 14px}
]==]

local JS = [==[
function esc(s){return String(s==null?'':s).replace(/[&<>"']/g,function(c){return{'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c];});}
function dur(m){return m>=1440?Math.floor(m/1440)+(m>=2880?' jours':' jour'):m>=60?Math.floor(m/60)+' h':m+' min';}
function sname(t){return t.kind==='kick'?'Kick':'Ban '+(t.minutes>=1440?Math.floor(t.minutes/1440)+' j':Math.floor(t.minutes/60)+' h');}
function col(d,n){var c='var(--ink-muted)';d.thresholds.forEach(function(t){if(n>=t.at)c=t.kind==='kick'?'var(--warning)':'var(--alert)';});return c;}
function left(s){return s>=86400?Math.floor(s/86400)+' jours':Math.max(1,Math.floor(s/3600))+' h';}
function gauge(d){
  var th=d.thresholds,n=d.points,M=Math.max(th.length?th[th.length-1].at+3:10,18),pc=function(v){return Math.min(100,v/M*100);},nx=null;
  th.forEach(function(t){if(!nx&&n<t.at)nx=t;});
  return '<div class="box"><div class="gl"><span>Points actifs</span><b>'+n+'</b></div><div class="gt"><div class="f" style="width:'+pc(n)+'%;background:'+col(d,n)+'"></div>'+
    th.map(function(t){return '<div class="tk" style="left:'+pc(t.at)+'%"></div>';}).join('')+'</div><div class="gk">'+
    th.map(function(t){return '<span class="'+(n>=t.at?'hit':'')+'" style="left:'+pc(t.at)+'%">'+t.at+' · '+sname(t)+'</span>';}).join('')+'</div>'+
    '<p>'+(nx?'Encore <b>'+(nx.at-n)+' point'+(nx.at-n>1?'s':'')+'</b> et c’est <b>'+(nx.kind==='kick'?'un kick':'un ban de '+dur(nx.minutes))+'</b>.':'Tu es au dernier palier.')+' Revois ton casier avec <b>!warns</b>.</p></div>';
}
JB.on('show',function(d){
  var h='';
  if(d.mode==='notice'&&d.warn){
    var w=d.warn,L=d.levels[w.g]||{name:w.g,color:'var(--warning)'};
    h='<div class="dim"></div><div class="card" style="--gc:'+L.color+'"><div class="k">Avertissement '+esc(L.name.toLowerCase())+'</div><h1>Tu as reçu un avertissement</h1>'+
      '<dl><dt>Motif</dt><dd>'+esc(w.r)+'</dd>'+(w.note?'<dt>Détail</dt><dd>'+esc(w.note)+'</dd>':'')+'<dt>Par</dt><dd>'+esc(w.by)+'</dd><dt>Expire dans</dt><dd>'+left(w.exp-d.now)+'</dd></dl>'+
      gauge(d)+'<button id="ok">J’ai compris</button></div>';
  }else{
    var list=d.list||[];
    h='<div class="dim"></div><div class="card" style="--gc:var(--ink)"><div class="k">Casier</div><h1>Tes avertissements</h1>'+gauge(d)+
      (list.length?'<div class="list">'+list.map(function(w){var L=d.levels[w.g]||{name:w.g,color:'var(--ink-muted)'};
        return '<div class="w'+(w.active?'':' dead')+(w.rev?' rev':'')+'" style="--c:'+L.color+'"><div class="g">'+esc(L.name)+'</div><div class="r"><b>'+esc(w.r)+'</b><span>Par '+esc(w.by)+'</span></div><div class="s">'+
          (w.rev?'Annulé':w.active?'Expire dans '+left(w.exp-d.now):'Expiré')+'</div></div>';}).join('')+'</div>':'<p class="empty">Aucun avertissement. Casier vierge.</p>')+
      '<button id="ok">Fermer</button></div>';
  }
  document.body.innerHTML=h;
  document.getElementById('ok').addEventListener('click',function(){if(window.jb&&jb.ok)jb.ok();});
});
]==]

local function Close()
    if IsValid(panel) then panel:Remove() end
    panel = nil
end

local function Open(data)
    Close()
    panel = vgui.Create("DHTML")
    JailBreak.UI:Track("warns", panel, Close)
    panel:SetPos(0, 0)
    panel:SetSize(ScrW(), ScrH())
    panel:SetAllowLua(false)
    panel:MakePopup()
    panel:SetKeyboardInputEnabled(false)
    panel.OnDocumentReady = function(s)
        s:AddFunction("jb", "ok", function()
            net.Start("JailBreak:Warn_Seen")
            net.SendToServer()
            Close()
        end)
        JailBreak.UI:Push(s, "show", data)
    end
    panel:SetHTML(JailBreak.UI:Document("", CSS, JS))
end

net.Receive("JailBreak:Warn_Notice", function()
    local len = net.ReadUInt(32)
    local raw = util.Decompress(net.ReadData(len) or "")
    local data = raw and util.JSONToTable(raw)
    if data then Open(data) end
end)

-- Escape closes it like "J'ai compris"
JailBreak.AddHook("OnPauseMenuShow", function(self)
    if IsValid(panel) then
        net.Start("JailBreak:Warn_Seen")
        net.SendToServer()
        Close()
        return false
    end
end, "Warn_Escape")

