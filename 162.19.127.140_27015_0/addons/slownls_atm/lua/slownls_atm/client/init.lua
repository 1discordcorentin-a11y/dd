-- oink.industries
-- lua source: addons/slownls_atm/lua/slownls_atm/client/init.lua
--[[  
    Addon: ATM
    By: SlownLS
]]

local intBtnDelay = 0
local matMouse = Material("slownls/atm/click_16.png")

SlownLS.ATM.HideCrosshair = false
SlownLS.ATM.CurrentGroup = SlownLS.ATM.CurrentGroup or 1
SlownLS.ATM.Groups = SlownLS.ATM.Groups or {}
SlownLS.ATM.Account = SlownLS.ATM.Account or {
	balance = 0
}
SlownLS.ATM.Frame = SlownLS.ATM.Frame or nil

-- Fonts
surface.CreateFont("SlownLS:ATM:75", { font = "Rajdhani", extended = false, size = 75, weight = 500, })
surface.CreateFont("SlownLS:ATM:45", { font = "Rajdhani", extended = false, size = 45, weight = 500, })
surface.CreateFont("SlownLS:ATM:35", { font = "Rajdhani", extended = false, size = 35, weight = 500, })
surface.CreateFont("SlownLS:ATM:32", { font = "Rajdhani", extended = false, size = 32, weight = 500, })

surface.CreateFont("SlownLS:ATM:24:B", { font = "Rajdhani", extended = false, size = 24, weight = 1000, })
surface.CreateFont("SlownLS:ATM:24", { font = "Rajdhani", extended = false, size = 24, weight = 500, })
surface.CreateFont("SlownLS:ATM:20", { font = "Rajdhani", extended = false, size = 20, weight = 500, })
surface.CreateFont("SlownLS:ATM:18", { font = "Rajdhani", extended = false, size = 18, weight = 500, })
surface.CreateFont("SlownLS:ATM:16", { font = "Rajdhani", extended = false, size = 16, weight = 500, })

SlownLS.ATM.Net:Receive("update_scene", function(tblInfos)
    local strScene = tblInfos.scene
    local ent = tblInfos.ent

    if ( not IsValid(ent) ) then return end
    
    if ( ent.SetScene ) then
        ent:SetScene(strScene, true)
    end
end)

SlownLS.ATM.Net:Receive("sync", function(tblInfos)
    local tblAccount = tblInfos.account
    local boolIsGroup = tblInfos.isGroup
	local strGroup = tblInfos.group


	if ( not boolIsGroup ) then
		SlownLS.ATM.Account = tblAccount
		return
	end

	if ( strGroup ) then
		local intKey = false

		for k,v in pairs(SlownLS.ATM.Groups or {}) do
			if ( v.steamid == strGroup ) then
				intKey = k
				break 
			end	
		end
		
		if ( not intKey ) then
			SlownLS.ATM.Groups[#SlownLS.ATM.Groups + 1] = tblAccount
		else
			SlownLS.ATM.Groups[intKey] = tblAccount
		end

		return
	end

	SlownLS.ATM.Groups = tblAccount
end)

SlownLS.ATM.Net:Receive("anim", function(tblInfos)
	local ent = Entity(tblInfos.parent)

	if ( ent and IsValid(ent) ) then
		ent:ClientAnim(tblInfos.anim, tblInfos.speed)
	end
end)

SlownLS.ATM.Net:Receive("voice", function(tblInfos)
	local ent = tblInfos.ent
	local str = tblInfos.msg

	sound.PlayURL("" .. str .. "&tl=" .. SlownLS.ATM.Config.Language, "3d", function(station)
		if ( IsValid(station) ) then
			station:SetPos(ent:GetPos())
			station:Play()
		end
	end)
end)

SlownLS.ATM.Net:Receive("admin_menu", function(tblInfos)
	local frame = vgui.Create("SlownLS:ATM:DFrame")
		frame:SetSize(800,600)
		frame:Center()
		frame:MakePopup()
		frame:FadeIn()
		frame:SetHeader({ h = 50, text = "SlownLS | ATM"})
		frame:Load()

	SlownLS.ATM.Frame = frame
end)

SlownLS.ATM.Net:Receive("account_getinfos", function(tblInfos)
	if ( not IsValid(SlownLS.ATM.Frame) ) then return end
	SlownLS.ATM.Frame:Content_Player(tblInfos.player, tblInfos.account, tblInfos.groups)
end)

--[[
	desc: HUDPaint
	return: nil
]]--

hook.Add("HUDPaint", "SlownLS:ATM:HUDPaint", function()
	SlownLS.ATM.HideCrosshair = false

	local tr = LocalPlayer():GetEyeTrace()
	local ent = tr.Entity

	if ( not IsValid(ent) ) then return end
	if ( ent:GetClass() != "slownls_atm" ) then return end

	if ( ent:TooFar() ) then return end

	if( SlownLS.ATM:IsInScreen(ent) ) then return end

	local w = 16
	local x, y = ScrW() / 2, ScrH() / 2

	surface.SetDrawColor(color_white)
	surface.SetMaterial(matMouse)
	surface.DrawTexturedRect( x, y, w, w)

	SlownLS.ATM.HideCrosshair = true
end)

--[[
	desc: Should Draw
	return: bool
]]--

hook.Add("HUDShouldDraw", "SlownLS:ATM:HUDShouldDraw", function(strName)
	if ( strName == "CHudCrosshair" and SlownLS.ATM.HideCrosshair ) then
		return false
	end
end)

--[[
	desc: On player key press
	return: nil
]]--

local function useATM()
    if CurTime() <= intBtnDelay then return false end
    local ply=LocalPlayer()
    if not IsValid(ply) then return false end
    local ent=ply:GetEyeTrace().Entity
    if not IsValid(ent) or ent:GetClass()~="slownls_atm" or ent:TooFar() then return false end
    ent:PressButton()
    intBtnDelay=CurTime()+.2
    return true
end
hook.Add("KeyPress","SlownLS:ATM:Use",function(ply,key)
    if ply==LocalPlayer() and key==IN_USE and IsFirstTimePredicted() then useATM() end
end)
hook.Add("PlayerBindPress","SlownLS:ATM:Click",function(ply,bind,pressed)
    if ply~=LocalPlayer() or not pressed or bind~="+attack" then return end
    local ent=ply:GetEyeTrace().Entity
    if not IsValid(ent) or ent:GetClass()~="slownls_atm" or ent:TooFar() then return end
    useATM()
    return true -- A click on the ATM must not fire the equipped weapon.
end)

