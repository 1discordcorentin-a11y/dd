-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/party/client/cl_menu.lua
local MENU_W, LIST_H = 620, 430
local HEADER_H, FOOTER_H = 112, 92
local PAD = 28
local ROW_H = 72
local MAT_HEADER = "aeris/police/team.png"

local vMenu

local function getDescription(tMember)
	local sType = tMember.pokemon ~= "" and "Pokémon" or "Dresseur"

	return sType .. ", niveau " .. tMember.level .. (tMember.leader and " - Chef du groupe" or "")
end

local function addMember(vList, tMember, bCanKick)
	local UI = Aeris.Police.UI
	local sDescription = getDescription(tMember)
	local vRow = UI.Row(vList, ROW_H, function(_, w, h)
		local sName = UI.Fit(tMember.name, UI.Font(20, "Bold"), w - RY(200))
		draw.SimpleText(sName, UI.Font(20, "Bold"), RY(22), h / 2 + RY(1), UI.Colors.ink, TEXT_ALIGN_LEFT,
			TEXT_ALIGN_BOTTOM)
		draw.SimpleText(sDescription, UI.Font(15, "Medium"), RY(22), h / 2 + RY(3), UI.Colors.muted)
	end)
	if not bCanKick then return end

	local vKick = UI.Button(vRow, "Exclure", "danger", function()
		net.Start("Aeris.Party:Kick")
		net.WriteUInt(tMember.index, 8)
		net.SendToServer()
	end)
	vKick:Dock(RIGHT)
	vKick:SetWide(RY(130))
	vKick:DockMargin(0, RY(13), RY(16), RY(13))
end

local function fillMembers()
	local bLeader = Aeris.Party:IsLeader()
	local iLocal = LocalPlayer():EntIndex()
	vMenu.vList:Clear()
	for _, tMember in ipairs(Aeris.Party.Members) do
		addMember(vMenu.vList, tMember, bLeader and tMember.index ~= iLocal)
	end
end

local function paintMenu(self, w, h)
	local UI = Aeris.Police.UI
	local bClipping = DisableClipping(true)
	surface.SetDrawColor(0, 0, 0, 110)
	surface.DrawRect(-self:GetX(), -self:GetY(), ScrW(), ScrH())
	DisableClipping(bClipping)

	UI.Card(RY(28), 0, 0, w, h, UI.Colors.white)
	Argon.RNDX.DrawCircle(RY(PAD + 30), RY(HEADER_H / 2), RY(60), UI.Colors.brand)
	Argon.RNDX.DrawMaterial(0, RY(PAD + 12), RY(HEADER_H / 2 - 18), RY(36), RY(36), color_white,
		Argon:Material(MAT_HEADER))
	draw.SimpleText("Mon groupe", UI.Font(27, "Bold"), RY(PAD + 78), RY(HEADER_H / 2 + 3), UI.Colors.ink,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	draw.SimpleText(#Aeris.Party.Members .. " / " .. Aeris.Party.Config.MaxMembers .. " membres",
		UI.Font(17, "Medium"), RY(PAD + 78), RY(HEADER_H / 2 + 5), UI.Colors.muted)
	surface.SetDrawColor(UI.Colors.surface)
	surface.DrawRect(RY(PAD), RY(HEADER_H), w - RY(PAD * 2), RY(2))
end

local function openMenu()
	if IsValid(vMenu) then return vMenu:Remove() end
	if #Aeris.Party.Members == 0 then
		return notification.AddLegacy("Tu n'as pas de groupe : invite un joueur en interagissant avec lui.", NOTIFY_ERROR, 5)
	end

	local UI = Aeris.Police.UI
	vMenu = vgui.Create("Aeris:Frame")
	vMenu:SetSize(RY(MENU_W), RY(HEADER_H + LIST_H + FOOTER_H))
	vMenu:Center()
	vMenu:MakePopup()
	vMenu.Paint = paintMenu

	vMenu.vList = UI.Scroll(vMenu)
	vMenu.vList:SetPos(RY(PAD), RY(HEADER_H + 18))
	vMenu.vList:SetSize(RY(MENU_W - PAD * 2), RY(LIST_H - 18))
	fillMembers()

	local vClose = UI.CloseButton(vMenu, function() vMenu:Remove() end)
	vClose:SetPos(RY(MENU_W - PAD - 48), RY(HEADER_H / 2 - 24))

	local vLeave = UI.Button(vMenu, "Quitter le groupe", "danger", function()
		net.Start("Aeris.Party:Leave")
		net.SendToServer()
	end)
	vLeave:SetPos((vMenu:GetWide() - vLeave:GetWide()) / 2, RY(HEADER_H + LIST_H + 18))
end

hook.Add("Aeris:Party:RosterChanged", "aeris/party/refresh-menu", function()
	if IsValid(vMenu) == false then return end
	if #Aeris.Party.Members == 0 then return vMenu:Remove() end

	fillMembers()
end)

net.Receive("Aeris.Party:Menu", openMenu)

hook.Add("Aeris:Loaded", "aeris/party/register-bind", function()
	Aeris.Bind:RegisterAction("aeris_party_menu", openMenu)
end)

