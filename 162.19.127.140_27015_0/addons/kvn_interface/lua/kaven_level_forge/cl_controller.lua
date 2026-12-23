-- oink.industries
-- lua source: addons/kvn_interface/lua/kaven_level_forge/cl_controller.lua
if SERVER then return end
KAVEN=KAVEN or {}
if KAVEN.Forge and KAVEN.Forge.Destroy then KAVEN.Forge.Destroy() end
local F={Version="20261026-1",Ready=false,NextPoll=0}
KAVEN.Forge=F
local enabled=CreateClientConVar("kaven_level_forge","1",true,false,"Afficher le niveau et la forge Kaven",0,1)
local function wantsHUD()
 local drawHUD=GetConVar("cl_drawhud")
 return enabled:GetBool() and (not drawHUD or drawHUD:GetBool()) and not gui.IsGameUIVisible()
  and hook.Run("HUDShouldDraw","KavenLevelForge")~=false
end
local function run(code)
 if IsValid(F.HTML) then F.HTML:QueueJavascript(code) end
end












local DEUX=CreateClientConVar("kaven_forge_deux","1",false,false,"Montee de niveau sans a-coup : un 2e navigateur plein ecran pret d'avance (0 : comme avant)",0,1)
local JEU_32=jit~=nil and jit.arch=="x86"
local B={Ready=false,BrowserReady=false}
F.Plein=B
local function runPlein(code)
 if IsValid(B.HTML) and B.BrowserReady then B.HTML:QueueJavascript(code) end
end
local function runTous(code) run(code) runPlein(code) end
local function deuxPret() return B.Ready and IsValid(B.HTML) and IsValid(B.Panel) and DEUX:GetBool() and not JEU_32 end


local function viewport()
 if not F.Ready or not IsValid(F.HTML) then return end
 local full=F.Phase=="charging" or F.Phase=="burst"
 local scale=math.min(ScrW()/1920,ScrH()/1080)
 local cw=math.min(ScrW(),F.CompactW or math.ceil(520*scale))
 local ch=math.min(ScrH(),F.CompactH or math.ceil(190*scale))

 if not full or F.DeuxEnCours==nil then F.DeuxEnCours=deuxPret() end
 if F.DeuxEnCours and deuxPret() then
  if F.HTML:GetWide()~=cw or F.HTML:GetTall()~=ch then F.HTML:SetSize(cw,ch) end
  local plein=full and F.Shown==true




  if B.Panel:IsVisible()~=plein then
   B.Panel:SetVisible(plein)
   if IsValid(B.HTML) then B.HTML:RunJavascript("window.kvCache="..tostring(not plein)..";") end
  end
  if not plein then B.PleinDepuis=nil elseif not B.PleinDepuis then B.PleinDepuis=RealTime() end
  if IsValid(F.Panel) and not F.Warming then
   local petit=F.Shown==true and not plein
   if F.Panel:IsVisible()~=petit then F.Panel:SetVisible(petit) end
  end
  return
 end
 if IsValid(B.Panel) and B.Panel:IsVisible() then B.Panel:SetVisible(false) end
 B.PleinDepuis=nil
 if IsValid(F.Panel) and not F.Warming and F.Panel:IsVisible()~=(F.Shown==true) then F.Panel:SetVisible(F.Shown==true) end
 local w=full and ScrW() or cw
 local h=full and ScrH() or ch
 if F.HTML:GetWide()~=w or F.HTML:GetTall()~=h then F.HTML:SetSize(w,h) end
end
function F.DetruirePlein()
 hook.Remove("PostRenderVGUI","KavenForge.WarmupPlein")
 if IsValid(B.Panel) then B.Panel:Remove() end
 B.Panel,B.HTML,B.Ready,B.BrowserReady,B.Warming,B.PleinDepuis=nil,nil,false,false,false,nil
end
function F.Destroy()
 hook.Remove("Think","KavenForge.Update")
 hook.Remove("PostRenderVGUI","KavenForge.Warmup")
 F.DetruirePlein()
 if IsValid(F.Panel) then F.Panel:Remove() end
 F.Demo,F.DemoSnapshot=nil,nil
 F.Panel,F.HTML,F.Ready=nil,nil,false
end
local function send(snapshot,reset)
 if not snapshot then return end
 local encoded=util.TableToJSON(snapshot)
 if reset or encoded~=F.LastSent then
  runTous("window.KavenForge && KavenForge.receive("..encoded..","..(reset and "true" or "false")..");")
  F.LastSent=encoded
 end
end
function F.StopDemo()
 if not F.Demo then return end
 F.Demo,F.DemoSnapshot=nil,nil
 runTous("KavenForge.demo(false);")
 send(F.Current,true)
 MsgN("[Kaven Forge] Demonstration terminee. Progression reelle restauree a l'affichage.")
end
function F.StartDemo()
 local ply=LocalPlayer()
 if not IsValid(ply) or not ply:IsSuperAdmin() or not F.Ready or not F.Current then return false end
 if F.Demo then F.StopDemo() end
 local max=F.Current.max
 local first=math.max(1,math.min(F.Current.level,max-11))
 local count=math.max(0,math.min(10,max-first-1))
 local steps={{at=0,level=first,ratio=0,reset=true}}
 for i=0,count-1 do
  for j,ratio in ipairs({.2,.48,.76,.99}) do steps[#steps+1]={at=i*9.2+j*.75,level=first+i,ratio=ratio} end
  steps[#steps+1]={at=i*9.2+4,level=first+i+1,ratio=0}
 end
 steps[#steps+1]={at=count*9.2+2,level=max,ratio=0}
 steps[#steps+1]={at=count*9.2+9.5,stop=true}
 F.Demo={elapsed=0,last=RealTime(),next=1,steps=steps,started=false}
 runTous("KavenForge.demo(true);")
 MsgN("[Kaven Forge] Apercu uniquement : gains d'XP, niveaux, paliers et maximum. Aucun niveau reel ajoute. Arret : kaven_level_demo_stop")
 return true
end
local function updateDemo(active)
 local demo=F.Demo if not demo then return end
 local now=RealTime() local delta=math.max(0,now-demo.last) demo.last=now
 if not active or not system.HasFocus() then return end
 if demo.started then demo.elapsed=demo.elapsed+delta else demo.started=true end
 while F.Demo==demo do
  local step=demo.steps[demo.next]
  if not step or step.at>demo.elapsed then break end
  demo.next=demo.next+1
  if step.stop then F.StopDemo() return end

  local need=KAVEN.XP and KAVEN.XP.Seuil and KAVEN.XP.Seuil(step.level) or (10+step.level*(step.level+1)*90)*LevelSystemConfiguration.XPMult
  local previous=F.DemoSnapshot
  local reward=previous and previous.level<step.level and KAVEN.ForgeData.Milestone(previous.level,step.level) or ""

  F.DemoSnapshot={level=step.level,xp=math.floor(step.ratio*need),need=need,max=F.Current.max,reward=reward,cadre=F.Current.cadre or 0,attente=0}
  send(F.DemoSnapshot,step.reset)
 end
end
local function prime()
 if not F.BrowserReady or not F.Current then return end
 send(F.DemoSnapshot or F.Current,true)
 run("KavenForge.resize("..ScrW()..","..ScrH()..");KavenForge.setVisible(true);requestAnimationFrame(function(){requestAnimationFrame(function(){kavenforge.presentable(innerWidth,innerHeight);});});")
end
local function warmup()
 local frame,html=F.Panel,F.HTML
 F.Ready=false F.Warming=true F.Presentable=false F.WarmPaints=0 F.WarmDeadline=RealTime()+30
 frame:SetPaintedManually(true)
 frame:SetSize(ScrW(),ScrH()) html:SetSize(ScrW(),ScrH())
 frame:SetVisible(true)
 prime()
 hook.Add("PostRenderVGUI","KavenForge.Warmup",function()
  if not IsValid(frame) or not IsValid(html) then hook.Remove("PostRenderVGUI","KavenForge.Warmup") return end


  if not system.HasFocus() then F.WarmDeadline=RealTime()+30 end
  if RealTime()>F.WarmDeadline then
   F.Destroy() F.Failed=true



   MsgN("[Kaven Forge] Le navigateur n'a pas termine son chargement.")
   return
  end
  html:Think() html:UpdateHTMLTexture()
  local target=GetRenderTargetEx("kaven_forge_prepare_v1",1,1,RT_SIZE_FULL_FRAME_BUFFER,MATERIAL_RT_DEPTH_SEPARATE,256,0,IMAGE_FORMAT_BGRA8888)
  render.PushRenderTarget(target,0,0,ScrW(),ScrH()) render.Clear(0,0,0,0,true,true)
  cam.Start2D() local ok,err=pcall(frame.PaintManual,frame) cam.End2D() render.PopRenderTarget()
  if not ok then F.Destroy() F.Failed=true ErrorNoHalt("[Kaven Forge] "..tostring(err).."\n") return end
  if F.Presentable and html:GetHTMLMaterial() then
   F.WarmPaints=F.WarmPaints+1
   if F.WarmPaints>=3 then
    F.Warming=false F.Ready=true F.Shown=wantsHUD()
    frame:SetPaintedManually(false) frame:SetVisible(F.Shown)
    frame:MoveToBack()
    viewport()
    run("KavenForge.setVisible("..(F.Shown and "true" or "false")..");")
    hook.Remove("PostRenderVGUI","KavenForge.Warmup")
   end
  end
 end)
end









local BRILLANCE=[[(function(){
 if(window.kavenBrillance)return;window.kavenBrillance=true;
 var SEL='[style*="fg-glint"],.fc.c4,.fc-halo,.fc-reflet>div,.fc-eclat';
 var s=document.createElement('style');
 s.textContent='@keyframes kv-glint{0%{transform:translateX(-140%) skewX(-18deg);opacity:0}2%{opacity:1}98%{opacity:1}'
  +'100%{transform:translateX(420%) skewX(-18deg);opacity:0}}'
  +'[style*="fg-glint"]{animation:kv-glint 2.8s 1s ease-in-out 1 both!important}'
  +'.fc.c4,.fc-halo,.fc-reflet>div,.fc-eclat{animation-iteration-count:1!important;animation-fill-mode:both!important}';
 document.head.appendChild(s);
 // un navigateur sans getAnimations garde une seule passe, sans erreur (chaque erreur de page remonte au serveur)
 if(!window.Element||!Element.prototype.getAnimations)return;
 setInterval(function(){
  try{
   if(document.documentElement.classList.contains('forge-paused')||window.kvCache)return;
   var l=document.querySelectorAll(SEL);
   for(var i=0;i<l.length;i++){var a=l[i].getAnimations();for(var j=0;j<a.length;j++){if(a[j].animationName!=='kv-in')a[j].play();}}
  }catch(e){}
 },15000);
})();]]
local finArrivee=-math.huge
function F.ArriveeEnCours()
 local A=KvnAccueil and KvnAccueil.Ecran
 local P=KvnPerso and KvnPerso.Ecran
 if (A and A.Actif and A.Actif()) or (P and P.Actif and P.Actif()) then finArrivee=RealTime() return true end
 return RealTime()-finArrivee<4
end
local function create()
 if not KAVEN.ForgeWeb or #KAVEN.ForgeWeb==0 then F.Failed=true ErrorNoHalt("[Kaven Forge] Fichiers HTML manquants.\n") return end
 local frame=vgui.Create("DPanel") F.Panel=frame
 frame:SetSize(ScrW(),ScrH()) frame:SetPos(0,0)
 frame:SetPaintBackground(false) frame:SetMouseInputEnabled(false) frame:SetKeyboardInputEnabled(false)
 frame:SetZPos(-50)
 function frame:Paint() end
 local html=vgui.Create("DHTML",frame) F.HTML=html
 html:SetSize(ScrW(),ScrH()) html:SetPos(0,0)
 html:SetAllowLua(false) html:SetMouseInputEnabled(false) html:SetKeyboardInputEnabled(false)
 function html:OnDocumentReady()
  self:AddFunction("kavenforge","ready",function(w,h)
   if not IsValid(frame) or w~=ScrW() or h~=ScrH() then return end
   F.BrowserReady=true prime()
  end)
  self:AddFunction("kavenforge","presentable",function(w,h)
   if F.Warming and w==ScrW() and h==ScrH() then F.Presentable=true end
  end)
  self:AddFunction("kavenforge","phase",function(phase)
   if phase=="idle" or phase=="charging" or phase=="burst" then F.Phase=phase viewport() end
  end)
  self:AddFunction("kavenforge","compact",function(w,h)
   if not isnumber(w) or not isnumber(h) or w~=w or h~=h then return end
   F.CompactW=math.Clamp(math.ceil(w),1,ScrW()) F.CompactH=math.Clamp(math.ceil(h),1,ScrH())
   viewport()
  end)
  self:QueueJavascript(BRILLANCE)
  run("window.KavenForge && KavenForge.ready();")
 end
 function html:ConsoleMessage(message)
  if tostring(message):find("Error",1,true) then ErrorNoHalt("[Kaven Forge HTML] "..tostring(message).."\n") end
 end

 html:SetHTML(KAVEN.PolicesWeb and KAVEN.PolicesWeb.Page and KAVEN.PolicesWeb.Page(KAVEN.ForgeWeb) or table.concat(KAVEN.ForgeWeb))
 warmup()
end

local function primePlein()
 if not B.BrowserReady or not F.Current then return end
 runPlein("window.KavenForge && KavenForge.receive("..util.TableToJSON(F.DemoSnapshot or F.Current)..",true);")
 runPlein("KavenForge.resize("..ScrW()..","..ScrH()..");KavenForge.setVisible(true);requestAnimationFrame(function(){requestAnimationFrame(function(){kavenforge.presentable(innerWidth,innerHeight);});});")
end
local function warmupPlein()
 local frame,html=B.Panel,B.HTML
 B.Ready=false B.Warming=true B.Presentable=false B.WarmPaints=0 B.WarmDeadline=RealTime()+30
 frame:SetPaintedManually(true)
 frame:SetSize(ScrW(),ScrH()) html:SetSize(ScrW(),ScrH())
 frame:SetVisible(true)
 hook.Add("PostRenderVGUI","KavenForge.WarmupPlein",function()
  if not IsValid(frame) or not IsValid(html) then hook.Remove("PostRenderVGUI","KavenForge.WarmupPlein") return end
  if not system.HasFocus() then B.WarmDeadline=RealTime()+30 end
  if RealTime()>B.WarmDeadline then
   F.DetruirePlein() B.Echec=true
   MsgN("[Kaven Forge] 2e navigateur pas pret : montee de niveau avec un seul navigateur, comme avant.")
   return
  end
  html:Think() html:UpdateHTMLTexture()
  local target=GetRenderTargetEx("kaven_forge_prepare_v1",1,1,RT_SIZE_FULL_FRAME_BUFFER,MATERIAL_RT_DEPTH_SEPARATE,256,0,IMAGE_FORMAT_BGRA8888)
  render.PushRenderTarget(target,0,0,ScrW(),ScrH()) render.Clear(0,0,0,0,true,true)
  cam.Start2D() local ok=pcall(frame.PaintManual,frame) cam.End2D() render.PopRenderTarget()
  if not ok then F.DetruirePlein() B.Echec=true return end
  if B.Presentable and html:GetHTMLMaterial() then
   B.WarmPaints=B.WarmPaints+1
   if B.WarmPaints>=3 then
    B.Warming=false B.Ready=true
    frame:SetPaintedManually(false) frame:SetVisible(false)
    frame:MoveToBack()
    runPlein("KavenForge.setVisible("..(F.Shown and "true" or "false")..");")
    html:RunJavascript("window.kvCache=true;")
    hook.Remove("PostRenderVGUI","KavenForge.WarmupPlein")
    viewport()
   end
  end
 end)
end
local function creerPlein()
 if B.Echec or JEU_32 or not DEUX:GetBool() or IsValid(B.Panel) or not KAVEN.ForgeWeb or #KAVEN.ForgeWeb==0 then return end
 local frame=vgui.Create("DPanel") B.Panel=frame
 frame:SetSize(ScrW(),ScrH()) frame:SetPos(0,0)
 frame:SetPaintBackground(false) frame:SetMouseInputEnabled(false) frame:SetKeyboardInputEnabled(false)
 frame:SetZPos(-50)
 function frame:Paint() end
 local html=vgui.Create("DHTML",frame) B.HTML=html
 html:SetSize(ScrW(),ScrH()) html:SetPos(0,0)
 html:SetAllowLua(false) html:SetMouseInputEnabled(false) html:SetKeyboardInputEnabled(false)
 function html:OnDocumentReady()
  self:AddFunction("kavenforge","ready",function(w,h)
   if not IsValid(frame) or w~=ScrW() or h~=ScrH() then return end
   B.BrowserReady=true primePlein()
  end)
  self:AddFunction("kavenforge","presentable",function(w,h)
   if B.Warming and w==ScrW() and h==ScrH() then B.Presentable=true end
  end)

  self:AddFunction("kavenforge","phase",function(phase)
   B.Phase=phase
   if phase=="idle" and IsValid(B.Panel) and B.Panel:IsVisible() and (F.Phase=="charging" or F.Phase=="burst") then
    F.Phase="idle" viewport()
   end
  end)
  self:AddFunction("kavenforge","compact",function() end)
  self:QueueJavascript(BRILLANCE)
  self:QueueJavascript("window.KavenForge && KavenForge.ready();")
 end
 function html:ConsoleMessage(message)
  if tostring(message):find("Error",1,true) then ErrorNoHalt("[Kaven Forge HTML] "..tostring(message).."\n") end
 end

 html:SetHTML(KAVEN.PolicesWeb and KAVEN.PolicesWeb.Page and KAVEN.PolicesWeb.Page(KAVEN.ForgeWeb) or table.concat(KAVEN.ForgeWeb))
 warmupPlein()
end
function F.Update()
 if F.Failed then return end
 local polled=false
 if RealTime()>=F.NextPoll then
  polled=true
  F.NextPoll=RealTime()+.2
  local ok,snapshot=pcall(KAVEN.ForgeData.Snapshot)
  if not ok then
   if not F.DataError then ErrorNoHalt("[Kaven Forge] Donnees de niveau indisponibles : "..tostring(snapshot).."\n") F.DataError=true end
   snapshot=nil
  else F.DataError=nil end
  if snapshot then
   if F.Current and snapshot.level>F.Current.level then
    snapshot.reward=KAVEN.ForgeData.Milestone(F.Current.level,snapshot.level)
   elseif F.Current and snapshot.level==F.Current.level then snapshot.reward=F.Current.reward end
   F.Current=snapshot
  else F.Current=nil end
 end
 if not F.Current then
  if IsValid(F.Panel) and not F.Warming then F.Panel:SetVisible(false) F.Shown=false end
  if IsValid(B.Panel) and not B.Warming then B.Panel:SetVisible(false) end
  return
 end



 if not IsValid(F.Panel) then
  local file=KvnAccueil and KvnAccueil.ApresArrivee
  if file then
   if not F.Permis then
    if not F.EnFile then F.EnFile=true file("forge",function() F.EnFile=false F.Permis=true end) end
    return
   end
  elseif F.ArriveeEnCours() then return end
  create() return
 end
 if F.Panel:GetWide()~=ScrW() or F.Panel:GetTall()~=ScrH() then warmup() end
 if not F.Ready then return end

 if IsValid(B.Panel) and not B.Warming and (B.Panel:GetWide()~=ScrW() or B.Panel:GetTall()~=ScrH()) then
  F.DetruirePlein() B.Apres=RealTime()+5
 end
 if not IsValid(B.Panel) and not B.Echec and DEUX:GetBool() and not JEU_32 and F.Phase~="charging" and F.Phase~="burst" then
  B.Apres=B.Apres or RealTime()+10
  if RealTime()>=B.Apres then creerPlein() end
 end


 if not F.Panel:IsVisible() and IsValid(F.HTML) then F.HTML:Think() end
 if IsValid(B.Panel) and B.Ready and not B.Panel:IsVisible() and IsValid(B.HTML) then B.HTML:Think() end

 if B.PleinDepuis and RealTime()-B.PleinDepuis>8 then F.Phase="idle" viewport() end
 local show=wantsHUD()
 if show~=F.Shown then
  F.Shown=show
  F.Panel:SetVisible(show)
  runTous("KavenForge.setVisible("..(show and "true" or "false")..");")
  if show then send(F.DemoSnapshot or F.Current,true) end
  viewport()
 end
 updateDemo(show)
 if show and polled then send(F.DemoSnapshot or F.Current,false) end
end
hook.Add("Think","KavenForge.Update",F.Update)
hook.Add("ShutDown","KavenForge.Cleanup",F.Destroy)


hook.Remove("HUDPaint","manolis:MVLevels:HUDPaintA")
concommand.Add("kaven_level_version",function() MsgN("[Kaven Forge] "..F.Version.." ready="..tostring(F.Ready)) end)
concommand.Add("kaven_level_test",function()
 local ply=LocalPlayer()
 if not IsValid(ply) or not ply:IsSuperAdmin() or not F.Ready or not F.Shown then return end
 runTous("KavenForge.preview();")
end)
concommand.Add("kaven_level_demo",function() F.StartDemo() end)
concommand.Add("kaven_level_demo_stop",function() F.StopDemo() end)

