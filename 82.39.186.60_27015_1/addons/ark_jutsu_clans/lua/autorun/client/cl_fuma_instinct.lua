-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/client/cl_fuma_instinct.lua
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

local ActiveCasters = {}

net.Receive("ARK_FumaInstinctState", function()
    local ent       = net.ReadEntity()
    local active    = net.ReadBool()
    local hpThr     = net.ReadFloat()

    if not IsValid(ent) then return end

    if active then
        ActiveCasters[ent:EntIndex()] = hpThr
    else
        ActiveCasters[ent:EntIndex()] = nil
    end
end)

local HALO_COLOR = Color(220, 40, 40)
local WALLHACK_DIST_SQR = 3000 * 3000
local WALLHACK_MAX = 12

-- Cache par frame : getInstinctTargets etait appele 2x/frame (PreDrawHalos
-- + PostDrawOpaqueRenderables). On calcule une seule fois par FrameNumber.
local _cachedTargets = {}
local _cachedFrame = -1

local function getInstinctTargets()
    local fn = FrameNumber()
    if fn == _cachedFrame then return _cachedTargets end
    _cachedFrame = fn

    local out = _cachedTargets
    for i = #out, 1, -1 do out[i] = nil end

    local lp = LocalPlayer()
    if not IsValid(lp) then return out end

    local hpThr = ActiveCasters[lp:EntIndex()]
    if not hpThr then return out end

    local eye = lp:GetPos()
    for _, p in ipairs(player.GetAll()) do
        if p ~= lp and p:Alive() and not (ARK_MondeCache and ARK_MondeCache(p, lp)) and eye:DistToSqr(p:GetPos()) <= WALLHACK_DIST_SQR then
            local maxHp = p:GetMaxHealth() > 0 and p:GetMaxHealth() or 100
            if (p:Health() / maxHp) <= hpThr then
                out[#out + 1] = p
                if #out >= WALLHACK_MAX then break end
            end
        end
    end
    return out
end

hook.Add("PreDrawHalos", "ARK_FumaInstinctHalos", function()
    local targets = getInstinctTargets()
    if #targets == 0 then return end
    -- ARK.HaloAdd : herite du cap distance/nombre + blur 2/2 standard projet
    if ARK and ARK.HaloAdd then
        ARK.HaloAdd(targets, HALO_COLOR, 2, 2, 1, true, true)
    else
        halo.Add(targets, HALO_COLOR, 2, 2, 1, true, true)
    end
end)

-- Le ciel 3D se reconnait au TROISIEME argument : le deuxieme vaut vrai dans la
-- vue principale des qu'elle dessine le ciel 2D (constate le 30/09 sur notre
-- carte), et le tester ne dessinait jamais rien.
hook.Add("PostDrawOpaqueRenderables", "ARK_FumaInstinctWallhack", function(bDrawingDepth, _, bDraw3DSkybox)
    if bDraw3DSkybox then return end

    local targets = getInstinctTargets()
    if #targets == 0 then return end

    cam.IgnoreZ(true)
    render.SetColorModulation(1.5, 0.2, 0.2)
    render.SetBlend(0.4)
    for _, p in ipairs(targets) do
        if IsValid(p) then p:DrawModel() end
    end
    render.SetBlend(1)
    render.SetColorModulation(1, 1, 1)
    cam.IgnoreZ(false)
end)

