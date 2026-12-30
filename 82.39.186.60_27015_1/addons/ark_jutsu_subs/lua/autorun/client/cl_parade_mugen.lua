-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_parade_mugen.lua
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

-- ─── Blocage mouvement côté client (prédiction) ───────────────

hook.Add("SetupMove", "Ark_ParadeMugen_LockMove", function(ply, mv)
    if not IsValid(ply) or ply ~= LocalPlayer() then return end
    if not ply:GetNWBool("Ark_ParadeMugen_Active", false) then return end
    mv:SetForwardSpeed(0)
    mv:SetSideSpeed(0)
    mv:SetUpSpeed(0)
end)

-- ─── HUD : barre d'énergie absorbée ──────────────────────────

local scaleX, scaleY = 1, 1
local function UpdateScale()
    scaleX = ScrW() / 1920
    scaleY = ScrH() / 1080
end
UpdateScale()
hook.Add("OnScreenSizeChanged", "Ark_ParadeMugen_HUD_Scale", UpdateScale)

local function RSX(v) return v * scaleX end
local function RSY(v) return v * scaleY end

local matBehind = Material("ark_hud/ark_cd_behind.png", "noclamp smooth")
local matTop    = Material("ark_hud/ark_cd_top.png",    "noclamp smooth")

local IMG_W = 484
local IMG_H = 38

surface.CreateFont("ARK_ParadeMugen_Font", {
    font      = "Acme",
    size      = 20,
    weight    = 500,
    antialias = true,
})

hook.Add("HUDPaint", "Ark_ParadeMugen_AbsorptionBar", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end
    if not ply:GetNWBool("Ark_ParadeMugen_Active", false) then return end

    local stored    = ply:GetNWFloat("Ark_ParadeMugen_Stored",    0)
    local maxStored = ply:GetNWFloat("Ark_ParadeMugen_MaxStored", 2000)
    if maxStored <= 0 then return end

    local ratio = math.Clamp(stored / maxStored, 0, 1)

    local barW = RSX(IMG_W)
    local barH = RSY(IMG_H)
    -- Positionnée juste sous la zone des duration bars (baseY = ScrH - 250, barre = 38px)
    local x = (ScrW() - barW) / 2
    local y = ScrH() - RSY(200)

    -- Fond
    surface.SetDrawColor(255, 255, 255, 210)
    surface.SetMaterial(matBehind)
    surface.DrawTexturedRect(x, y, barW, barH)

    -- Remplissage : bleu → violet → rouge selon l'énergie stockée
    if ratio > 0 then
        local r = math.floor(Lerp(ratio, 80,  255))
        local g = math.floor(Lerp(ratio, 120,  50))
        local b = math.floor(Lerp(ratio, 255,  80))
        surface.SetDrawColor(r, g, b, 220)
        surface.SetMaterial(matTop)
        surface.DrawTexturedRectUV(x, y, barW * ratio, barH, 0, 0, ratio, 1)
    end

    -- Label gauche
    local shadow = Color(0, 0, 0, 180)
    local white  = Color(255, 255, 255, 220)
    local cx     = x + RSX(12)
    local cy     = y + barH * 0.5

    draw.SimpleText("Énergie Absorbée", "ARK_ParadeMugen_Font", cx + 1, cy + 1, shadow, TEXT_ALIGN_LEFT,  TEXT_ALIGN_CENTER)
    draw.SimpleText("Énergie Absorbée", "ARK_ParadeMugen_Font", cx,     cy,     white,  TEXT_ALIGN_LEFT,  TEXT_ALIGN_CENTER)

    -- Valeur droite
    local valStr = string.format("%.0f / %.0f", stored, maxStored)
    local rx     = x + barW - RSX(12)

    draw.SimpleText(valStr, "ARK_ParadeMugen_Font", rx + 1, cy + 1, shadow, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    draw.SimpleText(valStr, "ARK_ParadeMugen_Font", rx,     cy,     white,  TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end)

