-- oink.industries
-- lua source: addons/kvn_interface/lua/kaven_hud_current/cl_money_r10.lua
if SERVER then return end
KAVEN=KAVEN or {}
if KAVEN.Money and KAVEN.Money.Destroy then KAVEN.Money.Destroy()end
local M={Version='20260923-10',Ready=false,Busy=false}
KAVEN.Money=M
local function js(code)if IsValid(M.Panel)then M.Panel:QueueJavascript(code)end end
function M.Resize()
 M.ScreenW,M.ScreenH=ScrW(),ScrH()
 M.Scale=math.min(ScrW()/1920,ScrH()/1080)

 M.RenderScale=M.Scale*2
 M.Width,M.Height=math.ceil(600*M.RenderScale),math.ceil(200*M.RenderScale)
 if IsValid(M.Panel)then M.Panel:SetSize(M.Width,M.Height)end
 if M.Ready then js('KavenMoney.resize('..M.RenderScale..');')end
 M.KeepUntil=RealTime()+.5
end
function M.Receive(amount,initial)
 if not isnumber(amount)or amount~=amount or amount==math.huge or amount==-math.huge then return end
 amount=math.Clamp(math.floor(amount),0,9007199254740991)
 if M.Amount==amount and not initial then return end
 M.Amount=amount M.Busy=true M.KeepUntil=RealTime()+.5
 js('KavenMoney.receive('..string.format('%.0f',amount)..','..tostring(initial==true)..');')
end
function M.Prepare()
 if IsValid(M.Panel)or not KAVEN.MoneyHTML10 then return end
 M.Ready=false M.Amount=nil M.HadLife=false
 local html=vgui.Create('DHTML')M.Panel=html
 html:SetPos(0,0)html:SetMouseInputEnabled(false)html:SetKeyboardInputEnabled(false)
 html:SetAllowLua(false)html:SetPaintedManually(true)html:SetZPos(-50)
 M.Resize()
 function html:OnDocumentReady()
  self:AddFunction('kavenmoney','ready',function(version)
   if KAVEN.Money~=M or version~=M.Version then return end
   M.Ready=true M.Resize()M.Amount=nil M.NextPoll=0
  end)
  self:AddFunction('kavenmoney','active',function()M.Busy=true end)
  self:AddFunction('kavenmoney','idle',function(amount)M.Busy=false M.Displayed=amount M.KeepUntil=RealTime()+.2 end)
  self:QueueJavascript('window.KavenMoney && KavenMoney.ready();')
 end
 function html:ConsoleMessage(message)
  M.LastConsole=tostring(message)
  if M.LastConsole:find('Error',1,true)then ErrorNoHalt('[Kaven Money] '..M.LastConsole..'\n')end
 end

 html:SetHTML(KAVEN.PolicesWeb and KAVEN.PolicesWeb.Page and KAVEN.PolicesWeb.Page(KAVEN.MoneyHTML10) or KAVEN.MoneyHTML10)
end
function M.Draw()
 if not M.Ready or M.Amount==nil or not IsValid(M.Panel)then return end
 local mat=M.Panel:GetHTMLMaterial()if not mat then return end
 local texture=mat:GetTexture('$basetexture')if not texture then return end
 local w,h=M.Width/2,M.Height/2
 surface.SetDrawColor(255,255,255,255)surface.SetMaterial(mat)

 surface.DrawTexturedRectUV(ScrW()-w,0,w,h,0,0,M.Width/texture:Width(),M.Height/texture:Height())
end
function M.Snapshot()
 return{version=M.Version,ready=M.Ready,amount=M.Amount,displayed=M.Displayed,busy=M.Busy,
  width=M.Width,height=M.Height,scale=M.Scale,lastConsole=M.LastConsole}
end
function M.Destroy()
 for _,event in ipairs({'Think','PreRender','OnScreenSizeChanged','ShutDown'})do hook.Remove(event,'KavenMoney.State')end
 if IsValid(M.Panel)then M.Panel:Remove()end
 M.Ready=false
end
hook.Add('Think','KavenMoney.State',function()
 if not IsValid(M.Panel)then M.Prepare()return end
 if not M.Ready or RealTime()<(M.NextPoll or 0)then return end
 M.NextPoll=RealTime()+.1
 if M.ScreenW~=ScrW()or M.ScreenH~=ScrH()then M.Resize()end
 local p=LocalPlayer()
 if not IsValid(p)or not p:Alive()then M.HadLife=false return end
 if not p.getDarkRPVar then return end
 local amount=p:getDarkRPVar('money')if not isnumber(amount)then return end
 M.Receive(amount,not M.HadLife or M.Amount==nil)M.HadLife=true
end)



hook.Add('PreRender','KavenMoney.State',function()
 if IsValid(M.Panel)and(not M.Ready or M.Busy or RealTime()<(M.KeepUntil or 0))then
  local t=RealTime()
  if M.Ready and t<(M.ProchaineCopie or 0)then return end
  M.ProchaineCopie=t+1/30
  M.Panel:UpdateHTMLTexture()
 end
end)
hook.Add('OnScreenSizeChanged','KavenMoney.State',M.Resize)
hook.Add('ShutDown','KavenMoney.State',M.Destroy)
M.Prepare()

