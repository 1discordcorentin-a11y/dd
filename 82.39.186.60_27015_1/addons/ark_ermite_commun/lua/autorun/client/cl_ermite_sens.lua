-- oink.industries
-- lua source: addons/ark_ermite_commun/lua/autorun/client/cl_ermite_sens.lua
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

-- ============================================================================
--  MODE ERMITE — DÉTECTION SENJUTSU (dessin)
--
--  Ce que voit l'ermite : une LUEUR de chakra là où se trouve chaque ninja
--  proche, même derrière un mur. Pas le personnage, pas sa silhouette, pas son
--  camp : la pupille garde l'avantage (le Sharingan montre les corps et
--  distingue alliés et ennemis, le Byakugan voit plus loin et perce les
--  invisibilités). Ici, une présence, qui s'estompe avec la distance.
--
--  Reprend les règles du halo des pupilles (cl_sharingan_aura.lua) : état et
--  portée relus à 5 Hz, liste des cibles bâtie à 5 Hz, staff, Kamui et toute
--  invisibilité exclus (ARK_IsPlayerInvisible). Le dessin de chaque image ne
--  fait que poser deux sprites par cible, sans rien allouer hors GetPos.
-- ============================================================================
if SERVER then return end

local NW      = "Ark_Ermite_VisionRange"
local MAX     = 12          -- lueurs au plus, les plus proches
local TAILLE  = 46          -- diametre de la lueur (unites du monde) au plus pres
local HAUTEUR = 40          -- au niveau du torse

-- Energie naturelle : un ambre doux, le meme pour tous (la detection ne dit pas
-- qui est allie ou ennemi).
local LUEUR = { 255, 196, 110 }
local COEUR = { 255, 236, 190 }

local MAT = CreateMaterial("ArkErmiteSensLueur", "UnlitGeneric", {
    ["$basetexture"]  = "sprites/light_glow02",
    ["$additive"]     = "1",
    ["$vertexcolor"]  = "1",
    ["$vertexalpha"]  = "1",
    ["$translucent"]  = "1",
    ["$ignorez"]      = "1",
    ["$nocull"]       = "1",
})

local portee, actif = 0, false
local cibles, nb = {}, 0
local distances = {}

local function Exclu(t, lp)
    if t == lp or not t:Alive() then return true end
    if t:GetNWBool("Ark_KamuiActive", false) then return true end
    if ARK_IsPlayerInvisible and ARK_IsPlayerInvisible(t) then return true end
    if t:GetNWBool("ARK_InStaffMode", false) then return true end
    return false
end

-- 5 Hz : etat, portee, et la liste des plus proches.
timer.Create("Ark_ErmiteSens_Scan", 0.2, 0, function()
    local lp = LocalPlayer()
    if not IsValid(lp) then actif = false return end
    portee = tonumber(lp:GetNWFloat(NW, 0)) or 0
    actif = portee > 0
    if not actif then
        for i = 1, nb do cibles[i] = nil end
        nb = 0
        return
    end
    local moi = lp:GetPos()
    local maxi = portee * portee
    local n = 0
    for k in pairs(distances) do distances[k] = nil end
    for _, t in ipairs(player.GetAll()) do
        if IsValid(t) and not Exclu(t, lp) then
            local d = moi:DistToSqr(t:GetPos())
            if d <= maxi then
                n = n + 1
                cibles[n] = t
                distances[t] = d
            end
        end
    end
    for i = n + 1, nb do cibles[i] = nil end
    if n > MAX then
        table.sort(cibles, function(a, b) return (distances[a] or 0) < (distances[b] or 0) end)
        for i = MAX + 1, n do cibles[i] = nil end
        n = MAX
    end
    nb = n
end)

local cL = Color(LUEUR[1], LUEUR[2], LUEUR[3], 0)
local cC = Color(COEUR[1], COEUR[2], COEUR[3], 0)
local centre = Vector()

hook.Add("PostDrawTranslucentRenderables", "Ark_ErmiteSens", function(bDepth, bSky)
    if bDepth or bSky or not actif or nb == 0 then return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local moi = lp:GetPos()
    local t0 = RealTime()

    render.SetMaterial(MAT)
    for i = 1, nb do
        local t = cibles[i]
        if IsValid(t) and t:Alive() then
            local p = t:GetPos()
            centre.x, centre.y, centre.z = p.x, p.y, p.z + HAUTEUR * (t:GetModelScale() or 1)
            -- Plus loin, plus pale : pleine a moins d'un tiers de la portee, au
            -- quart a la limite. On sent une presence, on ne la detaille pas.
            local k = math.Clamp(math.sqrt(moi:DistToSqr(p)) / portee, 0, 1)
            local f = 1 - 0.75 * math.max(0, (k - 0.33) / 0.67)
            -- Une respiration lente, decalee d'un ninja a l'autre.
            local souffle = 1 + 0.12 * math.sin(t0 * 2.2 + i * 1.7)
            local s = TAILLE * souffle

            cL.a = 150 * f
            render.DrawSprite(centre, s, s * 1.35, cL)
            cC.a = 110 * f
            render.DrawSprite(centre, s * 0.38, s * 0.5, cC)
        end
    end
end)

