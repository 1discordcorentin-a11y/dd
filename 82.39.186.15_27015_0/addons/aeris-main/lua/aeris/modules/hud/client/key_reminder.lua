-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/hud/client/key_reminder.lua
local KEY_HEIGHT, KEY_RADIUS = 16, 5
local MARGIN_RIGHT, CENTER_BOTTOM = 40, 20
local KEY_PAD, KEY_GAP, HINT_GAP = 8, 5, 12
local REFRESH_DELAY = 0.5

local COLOR_KEY = Color(0, 0, 0, 255 * 0.35)
local COLOR_KEY_LINE = Color(255, 255, 255, 255 * 0.35)
local COLOR_TEXT = Color(255, 255, 255, 255 * 0.8)
local COLOR_SHADOW = Color(0, 0, 0, 255 * 0.35)

local HINTS = {
	trainer = {
		{convar = "aeris_inventory_menu_key", text = "Inventaire"},
		{convar = "aeris_world_map_key", text = "Carte"},
		{convar = "aeris_phone_key", text = "Téléphone"},
		{convar = "aeris_trainer_roll", text = "Roulade"},
		{convar = "aeris_animation_wheel", text = "Animations"},
		{convar = "aeris_bind_menu_key", text = "Touches"},
	},
	pokemon = {
		{convar = "aeris_inventory_menu_key", text = "Inventaire"},
		{convar = "aeris_world_map_key", text = "Carte"},
		{convar = "aeris_stats_menu_key", text = "Stats"},
		{convar = "aeris_fly_toggle_key", text = "Vol", flyOnly = true},
		{convar = "aeris_animation_wheel", text = "Émotions"},
		{convar = "aeris_bind_menu_key", text = "Touches"},
	},
}

local cvEnabled = CreateClientConVar("aeris_rappel_touches", "1", true, false, "Affiche le rappel des touches")

local tShown = {}
local iLineW = 0
local flNextRefresh = 0
local sKeyFont, sTextFont

local function Refresh(pLocal)
	sKeyFont, sTextFont = Aeris.HUD.Font(9, "Bold"), Aeris.HUD.Font(10, "Bold")

	local bCanFly = Aeris.Fight:PlayerCanFly(pLocal)
	tShown, iLineW = {}, -RY(HINT_GAP)

	for _, tHint in ipairs(HINTS[pLocal:GetCharacterType()] or {}) do
		local sKey = Aeris.Bind:GetKeyLabel(tHint.convar)
		if sKey == "" or tHint.flyOnly and not bCanFly then continue end

		local iKeyW = math.max(RY(KEY_HEIGHT), Argon:GetTextWidth(sKey, sKeyFont) + RY(KEY_PAD))
		local iWidth = iKeyW + RY(KEY_GAP) + Argon:GetTextWidth(tHint.text, sTextFont) + RY(HINT_GAP)
		table.insert(tShown, {key = sKey, text = tHint.text, keyW = iKeyW, width = iWidth})
		iLineW = iLineW + iWidth
	end
end

hook.Add("HUDPaint", "aeris/hud/key-reminder", function()
	if not cvEnabled:GetBool() or not Aeris.HUD.ShouldDraw() then return end
	if vgui.CursorVisible() or IsValid(Aeris.NPC.vDialog) then return end

	local RNDX, pLocal = Argon.RNDX, LocalPlayer()
	if not RNDX or not pLocal:Alive() then return end

	if RealTime() >= flNextRefresh then
		flNextRefresh = RealTime() + REFRESH_DELAY
		Refresh(pLocal)
	end

	local iKeyH, iRadius = RY(KEY_HEIGHT), RY(KEY_RADIUS)
	local iX, iCY = ScrW() - RY(MARGIN_RIGHT) - iLineW, ScrH() - RY(CENTER_BOTTOM)

	for _, tHint in ipairs(tShown) do
		local iKeyY, iTextX = iCY - iKeyH / 2, iX + tHint.keyW + RY(KEY_GAP)
		RNDX.Draw(iRadius, iX, iKeyY, tHint.keyW, iKeyH, COLOR_KEY)
		RNDX.DrawOutlined(iRadius, iX, iKeyY, tHint.keyW, iKeyH, COLOR_KEY_LINE, 1)
		draw.SimpleText(tHint.key, sKeyFont, iX + tHint.keyW / 2, iCY, COLOR_TEXT, TEXT_ALIGN_CENTER,
			TEXT_ALIGN_CENTER)
		draw.SimpleTextOutlined(tHint.text, sTextFont, iTextX, iCY, COLOR_TEXT, TEXT_ALIGN_LEFT,
			TEXT_ALIGN_CENTER, 1, COLOR_SHADOW)
		iX = iX + tHint.width
	end
end)

