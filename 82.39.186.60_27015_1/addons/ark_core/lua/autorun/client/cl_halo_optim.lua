-- oink.industries
-- lua source: addons/ark_core/lua/autorun/client/cl_halo_optim.lua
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

ARK = ARK or {}

local DEFAULT_MAX_DIST = 1500

local DEFAULT_MAX_COUNT = 12

local distCvar = CreateClientConVar("ark_halo_max_dist", tostring(DEFAULT_MAX_DIST), true, false,
    "Distance max (units) pour qu'un halo ARK soit rendu. 0 = illimite.", 0, 8192)
local countCvar = CreateClientConVar("ark_halo_max_count", tostring(DEFAULT_MAX_COUNT), true, false,
    "Nombre max d'entites haloees par appel (top N plus proches). 0 = illimite.", 0, 64)

local function CurrentMaxDistSq()
    local d = distCvar:GetFloat()
    if d <= 0 then return nil end
    return d * d
end

local function CurrentMaxCount()
    local c = countCvar:GetInt()
    if c <= 0 then return nil end
    return c
end

local function FilterHaloList(ents, maxDistSq, maxCount)
    local lp = LocalPlayer()
    if not IsValid(lp) then return ents, #ents end

    local camPos = EyePos()
    maxDistSq = maxDistSq or CurrentMaxDistSq()
    maxCount = maxCount or CurrentMaxCount()

    local candidates, n = {}, 0
    for i = 1, #ents do
        local e = ents[i]
        if IsValid(e) then
            local ok = true
            -- mort, ou tombe pendant un convoi (cache la ou il se relevera) : plus de halo
            if e:IsPlayer() and (not e:Alive() or e:GetNWBool("Ark_ConvoiTombe", false)) then ok = false end
            local dsq
            if ok then
                dsq = camPos:DistToSqr(e:GetPos())
                if maxDistSq and dsq > maxDistSq then ok = false end
            end
            if ok then
                n = n + 1
                candidates[n] = { e, dsq }
            end
        end
    end

    if maxCount and n > maxCount then
        table.sort(candidates, function(a, b) return a[2] < b[2] end)
        n = maxCount
    end

    local out = {}
    for i = 1, n do
        out[i] = candidates[i][1]
    end
    return out, n
end

function ARK.HaloAdd(ents, color, blurX, blurY, passes, additive, ignoreZ, maxDistOverride, maxCountOverride)
    if not ents or #ents == 0 then return end

    local maxSq
    if maxDistOverride == nil then
        maxSq = nil
    elseif maxDistOverride <= 0 then
        maxSq = math.huge
    else
        maxSq = maxDistOverride * maxDistOverride
    end

    local maxCount
    if maxCountOverride == nil then
        maxCount = nil
    elseif maxCountOverride <= 0 then
        maxCount = nil
    else
        maxCount = maxCountOverride
    end

    local filtered, n = FilterHaloList(ents, maxSq, maxCount)
    if n == 0 then return end
    halo.Add(filtered, color, blurX, blurY, passes, additive, ignoreZ)
end

-- ── La passe de halo est une passe de CONTOUR, elle le dit aux hooks ────────
--
-- halo.Render (module stock) redessine chaque entite haloee par DrawModel pour
-- ecrire sa silhouette dans le stencil ; la couleur vient d'un quad plein
-- ecran. Or chaque DrawModel d'un joueur rejoue TOUS les hooks Pre/PostPlayerDraw
-- du projet — peau, flexes, sous-materiaux, lectures reseau — pour une forme
-- unie ou aucun de ces effets n'est visible. Les halos de barriere (intrus),
-- du mode staff et des techniques passaient par la sans lever ARK_OutlinePass,
-- alors que la passe de contour des pupilles (custom_outline_cl) le fait
-- depuis juillet : les hooks purement materiaux/flexes sortent tout de suite
-- quand il est leve, ceux qui dessinent de la geometrie l'ignorent (leur forme
-- fait partie du contour).
--
-- Le hook RenderHalos du module appelle `Render` par son nom dans la table du
-- module, pas par reference capturee : remplacer halo.Render suffit. L'original
-- est garde une seule fois, un rechargement du fichier ne l'empile pas.
local function DetournerHalo()
    if not (halo and isfunction(halo.Render)) then return false end
    if halo._ArkRenderDetour and halo.Render == halo._ArkRenderDetour then return true end
    halo._ArkRenderOriginal = halo._ArkRenderOriginal or halo.Render
    local origine = halo._ArkRenderOriginal
    local detour = function(entry)
        ARK_OutlinePass = true
        local ok, err = pcall(origine, entry)
        ARK_OutlinePass = false
        if not ok then ErrorNoHalt(tostring(err) .. "\n") end
    end
    halo._ArkRenderDetour = detour
    halo.Render = detour
    return true
end

-- Tout de suite si le module est deja la, sinon des que le monde est charge.
if not DetournerHalo() then
    hook.Add("InitPostEntity", "ARK_HaloOutlinePass", function()
        if not DetournerHalo() then
            print("[ARK] halo.Render introuvable : les halos rejouent tous les hooks de dessin")
        end
    end)
end

