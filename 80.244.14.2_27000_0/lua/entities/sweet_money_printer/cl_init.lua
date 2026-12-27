-- oink.industries
-- lua source: lua/entities/sweet_money_printer/cl_init.lua
include("shared.lua")

surface.CreateFont ( "sweet_groovy_i", {
size = 14,
weight = 1,
antialias = true,
shadow = true,
outline = false,
font = "Roboto CN"})

surface.CreateFont ( "sweet_groovy_i_alt", {
size = 18,
weight = 1,
antialias = true,
shadow = true,
outline = false,
font = "Roboto CN"})

surface.CreateFont ( "sweet_groovy_i_alt_2", {
size = 21,
weight = 1,
antialias = true,
shadow = false,
outline = false,
font = "Roboto CN"})

surface.CreateFont ( "sweet_groovy_i_4", {
size = 22,
weight = 1,
antialias = true,
shadow = false,
outline = false,
font = "Roboto CN"})

surface.CreateFont ( "sweet_groovy_i_2", {
size = 38,
weight = 1,
antialias = true,
shadow = false,
outline = false,
font = "Roboto CN"})

surface.CreateFont ( "sweet_groovy_i_3", {
size = 28,
weight = 1,
antialias = true,
shadow = true,
outline = false,
font = "Roboto CN"})


surface.CreateFont ( "roboto1234", {
size = 28,
weight = 1,
antialias = true,
shadow = true,
outline = false,
font = "Roboto CN"})

local function formatNumber(n)
  n = tonumber(n)
  if (!n) then
    return 0
  end
  if n >= 1e14 then return tostring(n) end
    n = tostring(n)
    sep = sep or ","
    local dp = string.find(n, "%.") or #n+1
  for i=dp-4, 1, -3 do
    n = n:sub(1, i) .. sep .. n:sub(i+1)
    end
    return n
end


net.Receive("sw_mp_menu",function(s)
  if(s > 0) then
    local tab = net.ReadTable()
    if!(tab) then return end
    if!(tab.owner) then return end
    if!(tab.upg) then return end
    PrintTable(net.ReadTable())
    local SW_MP_MENU_P = vgui.Create( "DFrame" )
    SW_MP_MENU_P:SetSize( 400, 360 )
    SW_MP_MENU_P:SetTitle( "" )
    SW_MP_MENU_P:SetSkin("DarkRP")
    SW_MP_MENU_P:SetVisible( true )
    SW_MP_MENU_P:SetDraggable( true )
    SW_MP_MENU_P:ShowCloseButton( true )
    SW_MP_MENU_P:MakePopup()
    SW_MP_MENU_P:Center()
    SW_MP_MENU_P.MENU = {}
    SW_MP_MENU_P.Paint = function(self)
    local x, y = self:GetSize()
    surface.SetDrawColor(30, 30, 30, 100)
    surface.DrawRect(0, 0, x, y)
    --
    surface.SetDrawColor( 25,25, 25, 255 );
    surface.SetMaterial( Material("gui/gradient") )
    surface.DrawTexturedRect(-200,0,x+400,y);
    --
    surface.SetDrawColor( 25,25, 25, 255 );
    surface.SetMaterial( Material("gui/gradient_up") )
    surface.DrawTexturedRect(-200,0,x+400,y);
    --
    surface.SetDrawColor( 25,25, 25, 255 );
    surface.SetMaterial( Material("gui/gradient_down") )
    surface.DrawTexturedRect(-200,0,x+400,y);
    --
    surface.SetDrawColor(65, 65, 65, 255)
    surface.DrawOutlinedRect(0, 0, x, y)
    --

end   

    local SW_MP_MENU_P_SHEET = vgui.Create( "DPropertySheet" , SW_MP_MENU_P)
    SW_MP_MENU_P_SHEET:SetSize( 365, 305 )
    SW_MP_MENU_P_SHEET:SetSkin("DarkRP")
    SW_MP_MENU_P_SHEET:SetVisible( true )
    SW_MP_MENU_P_SHEET:SetPos(15, 30)
    SW_MP_MENU_P_SHEET:Dock( FILL )
    SW_MP_MENU_P_SHEET.Paint = function(self)
    local x, y = self:GetSize()
    surface.SetDrawColor(25, 25, 25, 25)
    surface.DrawRect(0, 0, x, y)
end


local SW_MP_MENU_P_SHEET_MAIN = vgui.Create( "DPropertySheet")
SW_MP_MENU_P_SHEET_MAIN:SetSkin("DarkRP")
SW_MP_MENU_P_SHEET_MAIN.Paint = function(self)
local x, y = self:GetSize()
surface.SetDrawColor(55, 55, 55, 125)
surface.DrawRect(0, 0, x, y)
surface.SetDrawColor(65, 65, 65, 255)
surface.DrawOutlinedRect(0, 0, x, y)
draw.SimpleTextOutlined(formatNumber(math.floor(tab.ent.dt.amount)).." $ Available", "roboto1234", 365/2,220, Color(52, 255, 0, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1.0, Color(15,15,15))
draw.SimpleTextOutlined("Press Left SHIFT + E to withdraw money", "defaultsmall", 365/2,250, Color(52, 255, 0, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1.0, Color(15,15,15))
end

local PrinterMenu_Icon = vgui.Create( "DModelPanel", SW_MP_MENU_P_SHEET_MAIN )
PrinterMenu_Icon:SetModel( "models/props_c17/consolebox01a.mdl" )
PrinterMenu_Icon:SetSize( 254, 150)
PrinterMenu_Icon:SetFOV(29)
PrinterMenu_Icon:SetPos(55,75)
PrinterMenu_Icon.pr = false
PrinterMenu_Icon:SetCamPos( Vector( 100, 25, 35 ) )
PrinterMenu_Icon:SetLookAt( Vector( 0, 0, 0 ) )
PrinterMenu_Icon.LayoutEntity = function(p , ent) ent:SetAngles(ent:GetAngles()) end


local Printer_Info_Status = vgui.Create( "DLabel", SW_MP_MENU_P_SHEET_MAIN )
Printer_Info_Status:SetPos( 60,20)
Printer_Info_Status:SetText( "Money printer Status" )
Printer_Info_Status:SetTextColor(Color(0,255,0))
Printer_Info_Status:SetFont("sweet_groovy_i_2")
Printer_Info_Status:SetExpensiveShadow( 1.5, Color( 0, 0, 0, 255 ) )
Printer_Info_Status:SizeToContents()


local Printer_Info = vgui.Create( "DLabel", SW_MP_MENU_P_SHEET_MAIN )
Printer_Info:SetPos( 65,55)
Printer_Info:SetText( "Printing" )
Printer_Info:SetTextColor(Color(255,255,255))
Printer_Info:SetFont("sweet_groovy_i_3")
Printer_Info:SetExpensiveShadow( 0.8, Color( 0, 0, 0, 255 ) )
Printer_Info:SizeToContents()
local sec = CurTime() + 1
Printer_Info.Think = function()
if(CurTime() >= sec) then

  if(Printer_Info:GetValue() == "Printing") then
      Printer_Info:SetText("Printing.")
      Printer_Info:SizeToContents()
      sec = CurTime() + 1
      return
  end
  if(Printer_Info:GetValue() == "Printing.") then
      Printer_Info:SetText("Printing..")
      Printer_Info:SizeToContents()
      sec = CurTime() + 1
      return
  end
  if(Printer_Info:GetValue() == "Printing..") then
      Printer_Info:SetText("Printing...")
      Printer_Info:SizeToContents()
      sec = CurTime() + 1
      return
  end
  if(Printer_Info:GetValue() == "Printing...") then
      Printer_Info:SetText("Printing")
      Printer_Info:SizeToContents()
      sec = CurTime() + 1
      return
  end
end
end



local status = "Printing"
if(tonumber(math.floor(tab.ent.dt.energy)) <= 0) then
  status = "Out of Batteries"
end

local tab1 = SW_MP_MENU_P_SHEET:AddSheet( "Status: "..status.." -  ("..tab.ent.dt.energy.."%)", SW_MP_MENU_P_SHEET_MAIN, "icon16/cog.png", false, false, nil )
tab1.Tab.Paint = function(self)
local x, y = self:GetSize()
surface.SetDrawColor(76, 76, 76, 255)
surface.DrawRect(0, 0, x, y)


end

tab1.Tab:SetFont("sweet_groovy_i_alt")
tab1.Tab:SetColor(Color(255, 255, 255))


local SW_MP_MENU_P_SHEET_UPGRADES = vgui.Create( "DPropertySheet")
SW_MP_MENU_P_SHEET_UPGRADES:SetSkin("DarkRP")
SW_MP_MENU_P_SHEET_UPGRADES.Paint = function(self)
local x, y = self:GetSize()
surface.SetDrawColor(55, 55, 55, 125)
surface.DrawRect(0, 0, x, y)
surface.SetDrawColor(65, 65, 65, 255)
surface.DrawOutlinedRect(0, 0, x, y)
draw.SimpleTextOutlined("Money Printer Upgrades", "sweet_groovy_i_2", 185, 18, Color(204, 102, 0, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1.0, Color(15,15,15))
if(tonumber(tab.ent.dt.upgp) > 0) then
draw.SimpleTextOutlined("Upgrades Available: " .. tonumber(tab.ent.dt.upgp), "sweet_groovy_i_4", 185, 45, Color(1, 255, 1, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1.0, Color(15,15,15))
else
draw.SimpleTextOutlined("Upgrades Available: " .. tonumber(tab.ent.dt.upgp), "sweet_groovy_i_4", 185, 45, Color(255, 255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1.0, Color(15,15,15))
end
end


local tab2 = SW_MP_MENU_P_SHEET:AddSheet( "Upgrades", SW_MP_MENU_P_SHEET_UPGRADES, "icon16/star.png", false, false, nil )
tab2.Tab.Paint = function(self)
local x, y = self:GetSize()
surface.SetDrawColor(76, 76, 76, 255)
surface.DrawRect(0, 0, x, y)
end

local upg = {}
local upg_cor = {["f"] = "Faster Printing +(10%)", ["m"] = "More Money +(10%)", ["d"] = "Lower Explosion Chance -(10%)"}
for k,v in pairs(SWRP_MP_UPGRADE_TABLE) do
if(v.max && v.def && v.id) then

local upg_sheet = vgui.Create( "DPropertySheet", SW_MP_MENU_P_SHEET_UPGRADES)
upg_sheet:SetSkin("DarkRP")
upg_sheet:SetPos(25,-15 + 72 * k)
upg_sheet:SetSize(330, 55)
upg_sheet.Paint = function(self)
local x, y = self:GetSize()
surface.SetDrawColor(55, 55, 55, 125)
surface.DrawRect(0, 0, x, y)
surface.SetDrawColor(65, 65, 65, 255)
surface.DrawOutlinedRect(0, 0, x, y)
end


local upg_l = vgui.Create( "DLabel", upg_sheet )
upg_l:SetPos(8, 8)
upg_l:SetText( upg_cor[v.id] )
upg_l:SetTextColor(Color(1,255,1))
upg_l:SetFont("sweet_groovy_i_alt_2")
upg_l:SetExpensiveShadow(1, Color( 0, 0, 0, 255 ) )
upg_l:SizeToContents()    

local upg_l = vgui.Create( "DLabel", upg_sheet )
upg_l:SetPos(8, 30)

upg_l:SetText( "Rank: "..tab.upg[1][v.id].."/"..v.max )
upg_l:SetTextColor(Color(255,255,255))
upg_l:SetFont("sweet_groovy_i_alt")
upg_l:SetExpensiveShadow(0.5, Color( 0, 0, 0, 255 ) )
upg_l:SizeToContents()  

if(tonumber(tab.ent.dt.upgp) > 0 and tonumber(tab.upg[1][v.id]) < tonumber(v.max)) then

local upg_b = vgui.Create("DButton", upg_sheet)
upg_b:SetSize(16, 16)
upg_b:SetPos(68, 30)
upg_b:SetText("")
upg_b.OnMousePressed = function(fc)
  LocalPlayer():ConCommand("_upg_swmp " .. v.id )
  tab.upg[1][v.id] = tab.upg[1][v.id] + 1
  upg_l:SetText( "Rank: "..tab.upg[1][v.id].."/"..v.max )
  upg_l:SizeToContents()
end

upg_b.Think = function(self)
  if(tonumber(tab.ent.dt.upgp) < 1) then
    self:Remove()
  end
end

upg_b.Paint = function(self)
local x, y = self:GetSize()
surface.SetDrawColor( 255,255, 255, 125 );
surface.SetMaterial( Material( "icon16/add.png") )
surface.DrawTexturedRect(0, 0, 16, 16);
end

end




end
end

tab2.Tab:SetFont("sweet_groovy_i_alt")
tab2.Tab:SetColor(Color(255, 255, 255))



end
end)

local vm = FindMetaTable("Vector")

function vm:isInSight(filter, ply)
    ply = ply or LocalPlayer()
    local trace = {}
    trace.start = ply:EyePos()
    trace.endpos = self
    trace.filter = filter
    trace.mask = -1
    local TheTrace = util.TraceLine(trace)

    return not TheTrace.Hit, TheTrace.HitPos
end

  
function ENT:Draw()
self:DrawModel()

if(LocalPlayer():IsValid() and LocalPlayer():Alive() and LocalPlayer():GetEyeTrace()) then
if(LocalPlayer():GetEyeTrace().HitPos:Distance(self:GetPos()) < 50) then
local Pos = self:GetPos()
local Ang = LocalPlayer():EyeAngles()

surface.SetFont("HUDNumber5")
local TextWidth = surface.GetTextSize("test")
local TextWidth2 = surface.GetTextSize("test2")

    
local ang = EyeAngles()+Angle(0,-80,0)
local offset = Vector( 0, 0, 45 )
local pos = self:GetPos() + offset + ang:Up()
local dist = LocalPlayer():GetPos():Distance(EyePos())

ang:RotateAroundAxis( ang:Forward(), 25 )
ang:RotateAroundAxis( ang:Right(), 25 )

  
cam.Start3D2D( pos, Angle( 0, ang.y, 90 ), 0.15 )      
    draw.SimpleTextOutlined("Money Printer", "sweet_groovy_i_2", 0, 0, Color(204, 102, 0, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1.0, Color(15,15,15))
    draw.SimpleTextOutlined("Level: "..self.dt.lvl, "sweet_groovy_i_3", 0, 30, Color(125, 200, 0, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1.0, Color(15,15,15))
        if(self.dt.owning_ent) then
        if(self.dt.owning_ent == LocalPlayer()) then
    local xpsize = 130
    local ensize = 100
    local curxp = tonumber(math.floor(self.dt.xp))
    local xp = math.floor(curxp * 100 / tonumber(math.floor(SWRP_MP_XP_TABLE[tonumber(self.dt.lvl)])))

    surface.SetDrawColor(2, 50, 1, 255)
    surface.DrawRect(-xpsize/2, 75, xpsize, 11)

    surface.SetDrawColor(1, 255, 1, 255)
    surface.DrawRect(0-xpsize/2, 75, xp*1.30, 11)

    -- energy
    local en = 100
    if(self.dt.energy and tonumber(self.dt.energy)) then
    local en = math.floor(tonumber(math.floor(self.dt.energy)) * 100 / 100)
    
    if(en > 0) then
      surface.SetDrawColor(2, 50, 1, 255)
      surface.DrawRect(-ensize/2, 105, ensize, 11)

      surface.SetDrawColor(204, 175, 51, 255)
      surface.DrawRect(0-ensize/2, 105, en, 11)

      draw.SimpleTextOutlined("Battery Level: " .. tonumber(en) .. "%", "sweet_groovy_i", 0, 96, Color(255, 128, 55, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 0.8, Color(1,1,1))
    else


      draw.SimpleTextOutlined("Out of batteries", "sweet_groovy_i", 0, 98, Color(255, 1, 1, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1.2, Color(1,1,1))
        end
    end
    --
    surface.SetDrawColor(125, 125, 125, 235)
    surface.DrawOutlinedRect(-xpsize/2, 75, xpsize, 11)
    local req = 300

    if(self.dt.lvl) then
      if(SWRP_MP_XP_TABLE[tonumber(self.dt.lvl)]) then
          req = math.floor(SWRP_MP_XP_TABLE[tonumber(self.dt.lvl)])
      end
    end
    draw.SimpleTextOutlined("XP: "..curxp.. "/"..tonumber(req).." ("..xp.."%)", "sweet_groovy_i_3", 0, 60, Color(52, 255, 0, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1.0, Color(15,15,15))
    draw.SimpleTextOutlined(formatNumber(math.floor(self.dt.amount)).." $ Available", "roboto1234", 0, 157, Color(52, 255, 0, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1.0, Color(15,15,15))
    draw.SimpleTextOutlined("E: Moneyprinter Menu" , "sweet_groovy_i_4", 0, 180, Color(255, 255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(1,1,1))
      if!(tonumber(self.dt.amount) <= 0) then
          draw.SimpleTextOutlined("Press LSHIFT+E to withdraw " .. "$".. formatNumber(math.floor(tonumber(self.dt.amount))) , "sweet_groovy_i_4", 0, 200, Color(255, 255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(1,1,1))
        end
          else
            draw.SimpleTextOutlined("Owned by: " .. self.dt.owning_ent:Nick(), "roboto1234", 0, 70, Color(255, 1, 0, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1.0, Color(15,15,15))
        end
    end
cam.End3D2D() 
end
end
end



