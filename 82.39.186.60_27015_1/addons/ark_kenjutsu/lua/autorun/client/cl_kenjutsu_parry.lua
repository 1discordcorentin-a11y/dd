-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/autorun/client/cl_kenjutsu_parry.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

local scaleX, scaleY = ScrW() / 1920, ScrH() / 1080
local function RSX(v) return v * scaleX end
local function RSY(v) return v * scaleY end

surface.CreateFont("ArkParry_HUD", {
    font = "Poppins SemiBold",
    size = RSY(20),
    weight = 600,
    antialias = true
})

local colBg = Color(0, 0, 0, 200)
local colBarBg = Color(50, 50, 50, 150)
local colAbility = Color(180, 50, 255, 255)
local colAbilityText = Color(180, 100, 255, 255)
local colWhite = Color(255, 255, 255, 255)

hook.Add("HUDPaint", "ARK_Kenjutsu_AbilityHUD", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if not ply:GetNWBool("InKenjutsu", false) then return end

    local abilityEnd = ply:GetNWFloat("Ark_Ability_End", 0)
    if abilityEnd <= CurTime() then return end

    local barW, barH = RSX(300), RSY(10)
    local x = (ScrW() - barW) / 2
    local y = ScrH() - RSY(210)

    local total = ply:GetNWFloat("Ark_Ability_Total", 1)
    local remaining = abilityEnd - CurTime()
    local frac = math.Clamp(remaining / total, 0, 1)

    draw.RoundedBox(4, x - 2, y - 2, barW + 4, barH + 4, colBg)
    draw.RoundedBox(4, x, y, barW, barH, colBarBg)
    draw.RoundedBox(4, x, y, barW * (1 - frac), barH, colAbility)

    draw.SimpleText("COMPÉTENCE (E)", "ArkParry_HUD", x + barW/2, y - RSY(25), colAbilityText, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    draw.SimpleText(string.format("%.1fs", remaining), "ArkParry_HUD", x + barW + RSX(10), y + barH/2, colWhite, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end)

