-- oink.industries
-- lua source: addons/sam_modules/lua/sam/modules/sam_module2.lua
local sam, command, language = sam, sam.command, sam.language
local speed = 120

command.set_category("Banderoles")

command.new("tellall")
:SetPermission("tellall", "superadmin")
:AddArg("text", {hint = "reason", default = "Temps sur l'écran"})
:AddArg("number", {hint = "duration", round = true, min = 7, default = 7})
:GetRestArgs()
:Help("Configurer une banderole simple.")
:OnExecute(function(ply, message, duration)
    	TellAll(message, duration)
		sam.player.send_message(nil, "{A} used tellall", { A = ply })
	end)
:End()

command.new("settellallcfg")
:SetPermission("settellallcfg", "superadmin")
:AddArg("text", {hint = "message"})
:AddArg("number", {hint = "duration", round = true, min = 7, default = 7})
:AddArg("number", {hint = "Tout les combiens de temps", round = true, min = 600, max = 14400, default = 600})
:GetRestArgs()
:Help("Commande pour configurer la banderole")
:OnExecute(function(ply, message, duration, delay_between)
    	SetTellAllCfg(message, duration, delay_between)
		sam.player.send_message(nil, "{A} used settellallcfg", { A = ply })
	end)
:End()

command.new("veriftall")
:SetPermission("veriftall", "superadmin")
:Help("Regarder quel banderole est encore en fonctionnement.")
:OnExecute(function(ply)
    	GetTellAllCfg(ply)
		sam.player.send_message(nil, "{A} used Vérifier", { A = ply })
	end)
:End()

command.new("deletetellallcfg")
:SetPermission("deletetellallcfg", "superadmin")
:Help("Désactive toutes les banderoles qui sont actives.")
:OnExecute(function(ply, message, duration, delay_between)
	file.Delete("tellall.json")
	timer.Remove("ulx/tellall/auto")
		sam.player.send_message(nil, "{A} used deletetellallcfg", { A = ply })
	end)
:End()

command.new("tsay")
:SetPermission("tsay", "admin")
:AddArg("text", {hint = "message"})
:GetRestArgs()
:SetCategory("Chat")
:Help("Send a message to everyone in the chat box.")
:OnExecute(function(ply, message)
    	tsay( _, message)
	end)
:End()

function tsay( ply, msg)

	if SERVER and ply and not ply:IsValid() then -- Server console
		Msg( msg .. "\n" )
		return
	end

	if CLIENT then
		LocalPlayer():ChatPrint( msg )
		return
	end

	if ply then
		ply:ChatPrint( msg )
	else
		local players = player.GetAll()
		for _, player in ipairs( players ) do
			player:ChatPrint( msg )
		end
	end
end


if SERVER then
	util.AddNetworkString("ulx/tellall")

	function TellAll(message, duration)
		net.Start("ulx/tellall")
			net.WriteString(message)
			net.WriteUInt(duration, 7)
		net.Broadcast()
	end

	local TellAllData
	if file.Exists("tellall.json", "DATA") then
		TellAllData = util.JSONToTable( file.Read("tellall.json", "DATA") )

		timer.Create("ulx/tellall/auto", TellAllData.duration + TellAllData.delay_between, 0, function()
			net.Start("ulx/tellall")
				net.WriteString(TellAllData.message)
				net.WriteUInt(TellAllData.duration, 7)
			net.Broadcast()
		end)
	end

	function SetTellAllCfg(message, duration, delay_between)
		TellAllData = {
			message 		= message,
			duration 		= duration,
			delay_between 	= delay_between
		}
		file.Write("tellall.json", util.TableToJSON(TellAllData))

		timer.Create("ulx/tellall/auto", duration + delay_between, 0, function()
			net.Start("ulx/tellall")
				net.WriteString(message)
				net.WriteUInt(duration, 7)
			net.Broadcast()
		end)
	end

	function GetTellAllCfg(ply)
		if not TellAllData then
			return ply:ChatPrint("auto tellall is now disabled")
		end

		local data = TellAllData
		ply:ChatPrint("{message=\"".. data.message .."\", duration=".. data.duration ..", delay_between=".. data.delay_between .."}")
	end

	return
end

local function DrawScrollingText(text, y, texwide)
	local w, h = surface.GetTextSize(text)
	w, y = w + 64, y - h / 2

	local x = RealTime() * speed % w * -1

	while x < texwide do
		surface.SetTextColor(0, 0, 0, 255)
		surface.SetTextPos(x + 3, y + 3)
		surface.DrawText(text)

		surface.SetTextColor(255, 255, 255, 255)
		surface.SetTextPos(x, y)
		surface.DrawText(text)

		x = x + w
	end
end

local PANEL, blur = FindMetaTable("Panel"), Material("pp/blurscreen")

function PANEL:Blur(amount)
	local x, y = self:LocalToScreen(0, 0)
	local scrW, scrH = ScrW(), ScrH()
	surface.SetDrawColor(255, 255, 255)
	surface.SetMaterial(blur)
	for i = 1, 3 do
		blur:SetFloat("$blur", (i / 3) * (amount or 6))
		blur:Recompute()
		render.UpdateScreenEffectTexture()
		surface.DrawTexturedRect(x * -1, y * -1, scrW, scrH)
	end
end

surface.CreateFont("ulx/tellall/font", {
	font = "Roboto",
	size = 24,
	extended = true,
	antialias = true
})

local tellall

net.Receive("ulx/tellall", function()
	local message = net.ReadString()
	local duration = net.ReadUInt(7)

	if IsValid(tellall) then tellall:Remove() end

	tellall = vgui.Create("EditablePanel")
	tellall:SetSize(ScrW() * 0.5, 32)
	tellall:Center()
	tellall.Y = ScrH() * 0.3 - tellall:GetTall() * 0.5
	tellall:SetAlpha(0)
	tellall:AlphaTo(255, 0.3)
	tellall.Paint = function(me, w, h)
		me:Blur()
		surface.SetDrawColor(0, 0, 0, 75)
		surface.DrawRect(0, 0, w, h)

		surface.SetDrawColor(255, 255, 255, 75)
		surface.DrawRect(0, 0, w, 2)
		surface.DrawRect(0, h - 2, w, 2)

		surface.SetFont("ulx/tellall/font")
		DrawScrollingText(message, 16, w)
	end

	timer.Create("ulx/tellall/close", duration, 1, function()
		if IsValid(tellall) == false then return end

		tellall:AlphaTo(0, 0.3, 0, function()
			if IsValid(tellall) == false then return end
			tellall:Remove()
		end)
	end)
end)

