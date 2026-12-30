-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/client/cl_inuzuka_beast_mode.lua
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

local PARTICLE_NAME = "arkaia_21_burning_add_3"

local beastFx = {}

local function destroyFx(fx)
    if not IsValid(fx) then return end
    if fx.StopEmissionAndDestroyImmediately then
        fx:StopEmissionAndDestroyImmediately()
    elseif fx.StopEmission then
        fx:StopEmission(true, true)
    end
end

local function clearFxForIndex(eid)
    local fx = beastFx[eid]
    if fx then
        destroyFx(fx)
        beastFx[eid] = nil
    end
end

ARK_FxScan = ARK_FxScan or {}
ARK_FxScan._pending = ARK_FxScan._pending or {}
local function _fxstub(k) return function(...) table.insert(ARK_FxScan._pending, {kind=k, args={...}}) end end
ARK_FxScan.RegisterBool     = ARK_FxScan.RegisterBool     or _fxstub("bool")
ARK_FxScan.RegisterFloatEnd = ARK_FxScan.RegisterFloatEnd or _fxstub("floatEnd")
ARK_FxScan.RegisterCustom   = ARK_FxScan.RegisterCustom   or _fxstub("custom")

local beastActive = {}

local function ensureBeastFx(ply)
    if not CreateParticleSystem then return end
    if not IsValid(ply) then return end
    local eid = ply:EntIndex()
    if beastFx[eid] then return end
    local ok, sys = pcall(CreateParticleSystem, ply, PARTICLE_NAME, PATTACH_ABSORIGIN_FOLLOW, 0, vector_origin)
    if ok and sys and IsValid(sys) then
        beastFx[eid] = sys
    end
end

ARK_FxScan.RegisterBool("InuzukaBeastModeActive", beastActive,
    ensureBeastFx,
    function(ply) clearFxForIndex(ply:EntIndex()) end
)

timer.Create("InuzukaBeastMode_Repair", 0.5, 0, function()
    for ply in pairs(beastActive) do
        if IsValid(ply) and not beastFx[ply:EntIndex()] then
            ensureBeastFx(ply)
        end
    end
end)

hook.Add("EntityRemoved", "InuzukaBeastMode_ClientParticlesCleanup", function(ent)
    if ent:IsPlayer() then
        beastActive[ent] = nil
        clearFxForIndex(ent:EntIndex())
    end
end)

