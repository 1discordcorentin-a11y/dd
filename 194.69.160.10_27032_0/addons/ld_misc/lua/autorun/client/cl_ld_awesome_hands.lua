-- oink.industries
-- lua source: addons/ld_misc/lua/autorun/client/cl_ld_awesome_hands.lua
local handsClass = "weapon_awesome_hands"
local crosshairVisible = true
local crosshairColor = Color(255, 255, 255, 180)
local hiddenContexts = {
    [""] = true,
    ["None"] = true,
    ["Begin Drag"] = true,
    ["Continue Drag"] = true,
    ["Can't Pocket"] = true,
    ["Shove"] = true,
}

-- Dessine le point de visée et les indications restantes (Weapon).
local function drawHandsHUD(wep)
    local x, h = ScrW() / 2, ScrH()
    local primary = wep:GetPrimaryContextText()
    local secondary = wep:GetSecondaryContextText()

    if crosshairVisible then
        local radius = math.max(1, LDUI.S(1))
        draw.RoundedBox(radius, x - radius, h / 2 - radius, radius * 2, radius * 2, crosshairColor)
    end

    if not hiddenContexts[primary] then
        draw.SimpleText(primary, "LD.HUD.Subhead", x, h / 2 + h / 14, color_white, TEXT_ALIGN_CENTER)
    end
    if not hiddenContexts[secondary] then
        draw.SimpleText(secondary, "LD.HUD.Subhead", x, h / 2 + h / 8, color_white, TEXT_ALIGN_CENTER)
    end
end

-- Bascule le point de visée à chaque appui sur le tir secondaire en mode mains.
---@param ply Player
---@param bind string
---@param pressed boolean
hook.Add("PlayerBindPress", "LD.AwesomeHands.ToggleCrosshair", function(ply, bind, pressed)
    if not pressed or bind ~= "+attack2" or not IsValid(ply) or not ply:Alive() then return end

    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) or wep:GetClass() ~= handsClass or not wep.ModeNames then return end
    if wep.ModeNames[wep:GetCurrentMode()] ~= "hands" then return end

    crosshairVisible = not crosshairVisible
end)

-- Indique au moteur que le viseur des mains (Weapon) est pris en charge.
local function hideCrosshair()
    return true
end

-- Ignore le message (number, Player) qui ouvre la fenêtre « Jeter item » des mains.
local function ignorePocketMenu()
end

hook.Add("PreRegisterSWEP", "LD.AwesomeHands.HUD", function(swep, class)
    if class ~= handsClass then return end

    swep.DrawHUD = drawHandsHUD
    swep.DrawCrosshair = false
    swep.DoDrawCrosshair = hideCrosshair
    net.Receive("PocketMenuAH", ignorePocketMenu)
end)

-- Réapplique le correctif si le SWEP est déjà enregistré (rechargement Lua).
local swep = weapons.GetStored(handsClass)
if swep then weapons.Register(swep, handsClass) end

