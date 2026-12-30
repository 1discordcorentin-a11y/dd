-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/autorun/client/cl_suiton_armure_eau.lua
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

local PFX_WATER_ARMOR = "arkaia_water_aura_armure_2"

hook.Add("InitPostEntity", "ARK_SuitonArmure_Precache", function()
    if game.PrecacheParticleSystem then
        game.PrecacheParticleSystem(PFX_WATER_ARMOR)
    end
end)

ARK_FxScan = ARK_FxScan or {}
ARK_FxScan._pending = ARK_FxScan._pending or {}
local function _fxstub(k) return function(...) table.insert(ARK_FxScan._pending, {kind=k, args={...}}) end end
ARK_FxScan.RegisterBool     = ARK_FxScan.RegisterBool     or _fxstub("bool")
ARK_FxScan.RegisterFloatEnd = ARK_FxScan.RegisterFloatEnd or _fxstub("floatEnd")
ARK_FxScan.RegisterCustom   = ARK_FxScan.RegisterCustom   or _fxstub("custom")

local suitonArmor_Active = {}

local function suitonCheck(ply)
    return ply:GetNWBool("SuitonArmorFX", false) or ply:GetNWBool("HoshigakiInstinct_Active", false)
end

local function ensureSuitonPFX(ply)
    if not IsValid(ply) then return end
    if IsValid(ply._SuitonArmorFallbackPFX) then return end
    local ok, p = pcall(CreateParticleSystem, ply, PFX_WATER_ARMOR, PATTACH_ABSORIGIN_FOLLOW, 0)
    if ok and IsValid(p) then
        p:StartEmission()
        ply._SuitonArmorFallbackPFX = p
    end
end

ARK_FxScan.RegisterCustom(suitonCheck, suitonArmor_Active,
    ensureSuitonPFX,
    function(ply)
        if not IsValid(ply) then return end
        if IsValid(ply._SuitonArmorFallbackPFX) then
            ply._SuitonArmorFallbackPFX:StopEmission(false, true)
        end
        ply._SuitonArmorFallbackPFX = nil
    end
)

timer.Create("ARK_SuitonArmure_Repair", 0.5, 0, function()
    for ply in pairs(suitonArmor_Active) do
        if IsValid(ply) and not IsValid(ply._SuitonArmorFallbackPFX) then
            ensureSuitonPFX(ply)
        end
    end
end)

