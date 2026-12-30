-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/movement_cd/cl_movement_cd.lua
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

if SERVER then return end

local scaleX, scaleY = 1, 1

local function InitScaling()
    scaleX = ScrW() / 1920
    scaleY = ScrH() / 1080
end
InitScaling()
hook.Add("OnScreenSizeChanged", "ARK_MovementCD_Scale", InitScaling)

local function RSX(v) return v * scaleX end
local function RSY(v) return v * scaleY end

local matBehind = Material("slayn/arkaia/arkaia_autres/ark_timer_behind.png", "noclamp smooth")
local matTop    = Material("slayn/arkaia/arkaia_autres/ark_timer_top.png",    "noclamp smooth")

local IMG_W = 151
local IMG_H = 11

surface.CreateFont("ARK_MovementCD_Name", {
    font = "Acme",
    size = 14,
    weight = 500,
    antialias = true,
})

local BASE_X = 1750
local BASE_Y = 643

local SPACING = 18

local FADE_IN  = 0.2
local FADE_OUT = 0.3

local ActiveCooldowns = {}

-- LES BARRES QUI SUIVENT UNE ECHEANCE MOUVANTE. Le passif de l'eclaireur
-- revient « fin du combat + delai » : le serveur la renvoie quand le combat se
-- prolonge. On PROLONGE alors la barre en place (meme debut, nouvelle fin) au
-- lieu d'en recreer une pleine qui clignoterait a chaque renvoi. Elle porte
-- aussi les secondes restantes, recalculees une fois par seconde (pas par image).
local PROLONGEABLES = { eclaireur_sens_aiguise = true }

local function Libelle(cd, now)
    if not cd.base then return end
    local s = math.max(0, math.ceil(cd.endTime - now))
    if s ~= cd.sec then
        cd.sec = s
        cd.name = cd.base .. "  " .. s .. "s"
    end
end

net.Receive("ARK_MovementCD", function()
    local id       = net.ReadString()
    local name     = net.ReadString()
    local duration = net.ReadFloat()

    if PROLONGEABLES[id] and duration > 0 then
        for _, cd in ipairs(ActiveCooldowns) do
            if cd.id == id and not cd.removing then
                cd.endTime  = CurTime() + duration
                cd.duration = math.max(0.01, cd.endTime - cd.startTime)
                cd.base, cd.sec = name, nil
                Libelle(cd, CurTime())
                return
            end
        end
    end

    for i, cd in ipairs(ActiveCooldowns) do
        if cd.id == id then
            table.remove(ActiveCooldowns, i)
            break
        end
    end

    table.insert(ActiveCooldowns, {
        id         = id,
        name       = name,
        duration   = duration,
        startTime  = CurTime(),
        endTime    = CurTime() + duration,
        fadeIn     = CurTime(),
        removing   = false,
        alwaysShow = (id == "eclaireur_sens_aiguise"),
        -- 22/11 : double saut, saut chakra et dash se font aussi hors mode combat (deplacements_hors_combat) : leur
        -- recharge s'affiche alors elle aussi
        deplacement = (id == "double_jump" or id == "chakra_jump" or string.sub(id, 1, 5) == "dash_"),
        base       = PROLONGEABLES[id] and duration > 0 and name or nil,
    })
    local cd = ActiveCooldowns[#ActiveCooldowns]
    Libelle(cd, CurTime())
end)

hook.Add("HUDPaint", "ARK_DrawMovementCD", function()
    if #ActiveCooldowns == 0 then return end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    -- Les formes qui sortent du mode combat (Taureau, golems) gardent leurs
    -- recharges a l'ecran : leur E/R en a une, le joueur doit la voir.
    local showBars = ply:GetNWBool("InCombatMode", false) or ply:GetNWBool("Ark_IsTaureauTransform", false)
        or ply:GetNWBool("Ark_IsGolem", false)
    -- hors mode combat : les recharges des deplacements permis hors combat restent visibles (ARK_DeplacementsLibres)
    local showDeplacements = showBars or (ARK_DeplacementsLibres ~= nil and ARK_DeplacementsLibres(ply) == true)

    local now = CurTime()

    local barW = RSX(IMG_W)
    local barH = RSY(IMG_H)
    local spacing = RSY(SPACING)

    local drawIndex = 0

    for i = #ActiveCooldowns, 1, -1 do
        local cd = ActiveCooldowns[i]
        local remaining = cd.endTime - now
        local elapsed = now - cd.startTime

        if remaining <= 0 and not cd.removing then
            cd.removing    = true
            cd.removeStart = now
        end

        if not showBars and not cd.alwaysShow and not (cd.deplacement and showDeplacements) then goto next_cd end
        Libelle(cd, now)

        local alpha = 255
        local fadeInElapsed = now - cd.fadeIn

        if fadeInElapsed < FADE_IN then
            local frac = fadeInElapsed / FADE_IN
            frac = frac * frac * (3 - 2 * frac)
            alpha = frac * 255
        end

        if cd.removing then
            local fadeOutElapsed = now - cd.removeStart
            if fadeOutElapsed >= FADE_OUT then
                table.remove(ActiveCooldowns, i)
                goto next_cd
            end
            local frac = 1 - (fadeOutElapsed / FADE_OUT)
            frac = frac * frac * (3 - 2 * frac)
            alpha = math.min(alpha, frac * 255)
        end

        alpha = math.Clamp(math.floor(alpha), 0, 255)
        if alpha <= 0 then goto next_cd end

        local x = RSX(BASE_X)
        local y = RSY(BASE_Y) + drawIndex * (barH + spacing)

        local ratio = math.Clamp(math.max(remaining, 0) / cd.duration, 0, 1)

        if ArkHUD and ArkHUD.IsEnabled and ArkHUD.IsEnabled() then
            ArkHUD.DrawMovement(cd, drawIndex, alpha)
            drawIndex = drawIndex + 1
            goto next_cd
        end
        surface.SetDrawColor(255, 255, 255, alpha)
        surface.SetMaterial(matBehind)
        surface.DrawTexturedRect(x, y, barW, barH)

        local fillW = barW * ratio
        if fillW > 0 then
            surface.SetDrawColor(255, 255, 255, alpha)
            surface.SetMaterial(matTop)
            surface.DrawTexturedRectUV(x, y, fillW, barH, 0, 0, ratio, 1)
        end

        draw.SimpleText(cd.name, "ARK_MovementCD_Name",
            x - RSX(5) + 1, y + barH / 2 + 1,
            Color(0, 0, 0, alpha * 0.8),
            TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        draw.SimpleText(cd.name, "ARK_MovementCD_Name",
            x - RSX(5), y + barH / 2,
            Color(255, 255, 255, alpha),
            TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

        drawIndex = drawIndex + 1
        ::next_cd::
    end
end)

print("[Arkaia Movement CD] Client-side loaded.")

