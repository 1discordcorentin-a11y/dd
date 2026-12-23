-- oink.industries
-- lua source: addons/kvn_interface/lua/kaven_menu_c_v2/cl_controller.lua
if SERVER then return end
KAVEN=KAVEN or {}
if KAVEN.MenuC and KAVEN.MenuC.Destroy then KAVEN.MenuC.Destroy()end
local oldClose=(hook.GetTable().OnContextMenuClose or {}).kaven_menuc
if oldClose then oldClose()end
for _,event in ipairs({'OnContextMenuOpen','OnContextMenuClose','ShutDown'})do hook.Remove(event,'kaven_menuc')end
local M={Version='20260923-2',Visible=false,Ready=false,Stats={props=0,maxprops=0},Detail=''}
KAVEN.MenuC=M
local function js(code)if IsValid(M.Panel)then M.Panel:QueueJavascript(code)end end
local function call(name,value)js('KavenMenu.'..name..'('..util.TableToJSON(value)..');')end
local function notify(message)
 if KAVEN.Interface and KAVEN.Interface.Notifier then KAVEN.Interface.Notifier(message,'info')else notification.AddLegacy(message,0,5)end
end
local function request()
 if not util.NetworkStringToID('kvn_menuc_data_request')or util.NetworkStringToID('kvn_menuc_data_request')==0 then return end
 net.Start('kvn_menuc_data_request')net.WriteBool(false)net.SendToServer()
end
function M.Payload()
 local p=LocalPlayer()local cv=GetConVar('simple_thirdperson_enabled')
 local time=IsValid(p)and p.sam_get_play_time and p:sam_get_play_time()or M.Stats.playtime or 0
 return {playtime=time,props=M.Stats.props or 0,maxprops=M.Stats.maxprops or 0,thirdperson=cv and cv:GetBool()or false}
end
function M.Resize()
 M.ScreenW,M.ScreenH=ScrW(),ScrH()M.Scale=math.min(ScrW()/1920,ScrH()/1080)
 if IsValid(M.Host)then M.Host:SetSize(ScrW(),ScrH())end
 if IsValid(M.Panel)then
  M.Panel:SetSize(math.ceil(700*M.Scale),ScrH())M.Panel:SetPos(ScrW()-math.ceil(700*M.Scale),0)
  if M.BrowserReady then js('KavenMenu.resize('..M.Scale..');')end
 end
end
function M.Close()
 M.Pending=false M.Visible=false M.Detail='' M.Latched=false M.BlockAttack=true
 if M.BrowserReady then js('KavenMenu.setVisible(false);')end
 if IsValid(M.Host)then M.Host:SetVisible(false)M.Host:SetMouseInputEnabled(false)M.Host:SetKeyboardInputEnabled(false)end
 if IsValid(M.Panel)then M.Panel:SetKeyboardInputEnabled(false)end
end
function M.Open(latched)
 local p=LocalPlayer()
 if not IsValid(p)or not p:Alive()or gui.IsGameUIVisible()then return false end
 if KAVEN.F4 and IsValid(KAVEN.F4.Panel)and KAVEN.F4.Panel:IsVisible()then return false end
 M.Latched=latched or false
 if not M.Ready then M.Pending=true M.Prepare()return false end
 if KAVEN.Columns and KAVEN.Columns.Cancel then KAVEN.Columns.Cancel(true)end
 M.Visible=true M.Detail='' M.Pending=false M.Resize()
 M.Host:SetVisible(true)M.Host:MakePopup()M.Host:SetKeyboardInputEnabled(false)
 M.Panel:SetVisible(true)M.Panel:SetMouseInputEnabled(true)M.Panel:SetKeyboardInputEnabled(false)
 call('receive',M.Payload())js('KavenMenu.setVisible(true);')request(false)
 M.NextUpdate=RealTime()+1
 return true
end
function M.ShowDetail(kind)
 M.Detail=kind M.Latched=true
 M.Host:SetKeyboardInputEnabled(kind=='ticket')M.Panel:SetKeyboardInputEnabled(kind=='ticket')
 if kind=='ticket'then M.Panel:RequestFocus()end
 js('KavenMenu.showDetail('..string.format('%q',kind)..');')
end
function M.Action(index)
 if not M.Visible or M.Detail~=''then return false end
 index=tonumber(index)if not index or index%1~=0 or index<1 or index>6 then return false end
 if RealTime()<(M.NextAction or 0)then return false end M.NextAction=RealTime()+.16
 if index==1 then RunConsoleCommand('stopsound')M.Close()
 elseif index==2 then
  if GetConVar('simple_thirdperson_enabled')then
   RunConsoleCommand('simple_thirdperson_enable_toggle')timer.Simple(.08,function()if KAVEN.MenuC==M then call('receive',M.Payload())end end)
  else notify('La caméra à la troisième personne est indisponible.')end
 elseif index==3 then M.ShowDetail('ticket')
 elseif index==4 then
  if KvnCasier and isfunction(KvnCasier.Ouvrir) then M.Close()KvnCasier.Ouvrir('casier') elseif AWarn and AWarn.OpenMenu then M.Close()AWarn:OpenMenu()else notify('Le casier administratif est indisponible.')end

 elseif index==5 then M.Close()if KAVEN and KAVEN.Boutique and KAVEN.Boutique.Ouvrir then KAVEN.Boutique.Ouvrir({},'menu_c')else gui.OpenURL('https://kavenrp.fr/boutique')end
 elseif index==6 then M.Close()gui.OpenURL('https://discord.gg/kavenrp')end
 return true
end
function M.SendTicket(value)
 if not M.Visible or M.Detail~='ticket'or not isstring(value)then return false end
 local text=string.Trim(value:gsub('[%c]',' '))
 if #text<5 or #text>960 or(utf8 and utf8.len(text)or #text)>240 then js('KavenMenu.error("Décris le problème en 5 à 240 caractères.");')return false end
 if RealTime()<(M.NextTicket or 0)then js('KavenMenu.error("Patiente quelques secondes avant une nouvelle demande.");')return false end
 if not sam then js('KavenMenu.error("Le système de demandes au staff est indisponible.");')return false end
 M.NextTicket=RealTime()+15

 RunConsoleCommand('say','@ '..text)M.Close()
 return true
end
function M.Prepare()
 if IsValid(M.Panel)or M.Failed or not KAVEN.MenuCWeb or #KAVEN.MenuCWeb==0 then return end
 M.Host=vgui.Create('EditablePanel')M.Host:SetVisible(false)M.Host.Paint=function()end
 M.Host.OnMousePressed=function(_,button)if button==MOUSE_LEFT or button==MOUSE_RIGHT then M.Close()end end
 local html=vgui.Create('DHTML')M.Panel=html M.Warming=true M.WarmPaints=0 M.WarmDeadline=RealTime()+30
 html:SetMouseInputEnabled(false)html:SetKeyboardInputEnabled(false)html:SetAllowLua(false)html:SetZPos(-40)html:SetPaintedManually(true)
 M.Resize()
 function html:OnDocumentReady()
  self:AddFunction('kavenmenu','ready',function(version)
   if KAVEN.MenuC~=M or version~=M.Version then return end
   M.BrowserReady=true M.Resize()call('receive',M.Payload())
   js('KavenMenu.setVisible(true);requestAnimationFrame(function(){requestAnimationFrame(function(){kavenmenu.presentable();});});')
  end)
  self:AddFunction('kavenmenu','presentable',function()M.Presentable=true end)
  self:AddFunction('kavenmenu','action',M.Action)
  self:AddFunction('kavenmenu','ticket',M.SendTicket)
  self:AddFunction('kavenmenu','close',M.Close)
  self:AddFunction('kavenmenu','back',function()M.Detail=''M.Host:SetKeyboardInputEnabled(false)html:SetKeyboardInputEnabled(false)end)
  self:QueueJavascript('window.KavenMenu && KavenMenu.ready();')
 end
 function html:ConsoleMessage(message)
  M.LastConsole=tostring(message)
  if M.LastConsole:find('Error',1,true)then ErrorNoHalt('[Kaven Menu C] '..M.LastConsole..'\n')end
 end

 html:SetHTML(KAVEN.PolicesWeb and KAVEN.PolicesWeb.Page and KAVEN.PolicesWeb.Page(KAVEN.MenuCWeb) or table.concat(KAVEN.MenuCWeb))
 hook.Add('PostRenderVGUI','KavenMenuC.Warmup',function()
  if not IsValid(html)then hook.Remove('PostRenderVGUI','KavenMenuC.Warmup')return end
  if not system.HasFocus()then M.WarmDeadline=RealTime()+30 end
  if RealTime()>M.WarmDeadline then M.Destroy()M.Failed=true return end
  html:Think()html:UpdateHTMLTexture()
  local rt=GetRenderTargetEx('kaven_menuc_warm_v1',1,1,RT_SIZE_FULL_FRAME_BUFFER,MATERIAL_RT_DEPTH_SEPARATE,256,0,IMAGE_FORMAT_BGRA8888)
  render.PushRenderTarget(rt,0,0,ScrW(),ScrH())render.Clear(0,0,0,0,true,true)
  cam.Start2D()local ok,err=pcall(html.PaintManual,html)cam.End2D()render.PopRenderTarget()
  if not ok then M.Destroy()M.Failed=true ErrorNoHalt(tostring(err)..'\n')return end
  if M.Presentable and html:GetHTMLMaterial()then
   M.WarmPaints=M.WarmPaints+1
   if M.WarmPaints>=3 then
    M.Warming=false M.Ready=true js('KavenMenu.setVisible(false);')
    html:SetParent(M.Host)html:SetPaintedManually(false)html:SetZPos(1)
    hook.Remove('PostRenderVGUI','KavenMenuC.Warmup')
    if M.Pending then M.Open(M.Latched)end
   end
  end
 end)
end
function M.Destroy()
 M.Close()
 for event,id in pairs({OnContextMenuOpen='Open',OnContextMenuClose='Close',PlayerBindPress='Keys',CreateMove='Clicks',Think='State',InitPostEntity='Init',PostRenderVGUI='Warmup',ShutDown='Shutdown'})do hook.Remove(event,'KavenMenuC.'..id)end
 timer.Remove('KavenMenuC.Prepare')
 if IsValid(M.Panel)then M.Panel:Remove()end
 if IsValid(M.Host)then M.Host:Remove()end
 M.Ready=false
end
net.Receive('kvn_menuc_data',function()
 local count=net.ReadUInt(16)if count>50000 then return end
 local data=util.JSONToTable(net.ReadData(count))if not istable(data)then return end
 M.Stats=data
 if M.Visible then call('receive',M.Payload()) end
end)
hook.Add('OnContextMenuOpen','KavenMenuC.Open',function()if M.Visible then M.Close()else M.Open(false)end return true end)
hook.Add('OnContextMenuClose','KavenMenuC.Close',function()if not M.Latched and M.Detail==''then M.Close()end return true end)
hook.Add('PlayerBindPress','KavenMenuC.Keys',function(_,bind,pressed)
 if not M.Visible or not pressed or M.Detail~=''then return end
 bind=string.Trim(string.lower(input.TranslateAlias(bind)or bind))
 local slot=tonumber(bind:match('^slot([1-6])$'))
 if slot then M.Action(slot)return true end
 if bind=='invnext'or bind=='invprev'then return true end
end)
hook.Add('CreateMove','KavenMenuC.Clicks',function(cmd)
 if M.Visible or M.BlockAttack then
  if not cmd:KeyDown(IN_ATTACK)and not cmd:KeyDown(IN_ATTACK2)then M.BlockAttack=false end
  cmd:RemoveKey(IN_ATTACK)cmd:RemoveKey(IN_ATTACK2)
 end
end)
hook.Add('Think','KavenMenuC.State',function()
 if not M.Visible then return end
 local p=LocalPlayer()
 if not IsValid(p)or not p:Alive()or gui.IsGameUIVisible()then M.Close()return end
 if KAVEN.F4 and IsValid(KAVEN.F4.Panel)and KAVEN.F4.Panel:IsVisible()then M.Close()return end
 if M.ScreenW~=ScrW()or M.ScreenH~=ScrH()then M.Resize()end
 if RealTime()>=(M.NextUpdate or 0)then call('receive',M.Payload())request()M.NextUpdate=RealTime()+1 end
end)

hook.Add('InitPostEntity','KavenMenuC.Init',function()timer.Simple(1,function()(KvnAccueil and KvnAccueil.ApresArrivee or function(_, f) f() end)('menu C',M.Prepare)end)end)
hook.Add('ShutDown','KavenMenuC.Shutdown',M.Destroy)
timer.Create('KavenMenuC.Prepare',1,1,function()if IsValid(LocalPlayer())then (KvnAccueil and KvnAccueil.ApresArrivee or function(_, f) f() end)('menu C',M.Prepare)end end)
concommand.Add('kaven_menuc',function()if M.Visible then M.Close()else M.Open(true)end end)
concommand.Add('kaven_menuc_version',function()MsgN('[Kaven Menu C] '..M.Version..' ready='..tostring(M.Ready))end)


