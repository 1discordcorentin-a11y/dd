-- oink.industries
-- lua source: addons/ark_permaprops/lua/autorun/cl_pp_halo.lua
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

CreateClientConVar("arkaia_pp_radius", "200", true, false,
    "Radius (units) pour arkaia_pp_unperma_radius et la viz", 10, 5000)

local _haloOn = false
local _positions = {}
local _count = 0
local C_HALO       = Color(0, 255, 100, 220)
local C_HALO_INNER = Color(0, 255, 100, 90)
local ANGLE_ZERO   = Angle(0, 0, 0)
local BOX_HALF     = Vector(8, 8, 8)
local BOX_HALF_NEG = Vector(-8, -8, -8)

net.Receive("ARK_PP_Halo_Sync", function()
    local count = net.ReadUInt(16)
    if count == 0 then
        _haloOn = false
        _positions = {}
        _count = 0
        chat.AddText(Color(150, 200, 255), "[PP Halo] OFF")
        return
    end
    _positions = {}
    for i = 1, count do
        _positions[i] = net.ReadVector()
    end
    _count = count
    _haloOn = true
end)

local _radiusViz = false
local C_RADIUS = Color(255, 80, 80, 180)

local function ToggleRadiusViz()
    _radiusViz = not _radiusViz
    if _radiusViz then
        chat.AddText(Color(255, 200, 100),
            string.format("[PP Radius] Viz ON (radius=%d, change avec arkaia_pp_radius <val>)",
                GetConVar("arkaia_pp_radius"):GetInt()))
    else
        chat.AddText(Color(150, 200, 255), "[PP Radius] Viz OFF")
    end
end
concommand.Add("arkaia_pp_radius_show", ToggleRadiusViz, nil, "Toggle viz du radius")

hook.Add("PostDrawTranslucentRenderables", "ARK_PP_Halo_Render", function(_, skybox)
    if skybox then return end
    -- early-out AVANT de toucher aux etats de rendu (hook actif en
    -- permanence pour tout le monde, halos actifs quasi jamais)
    if not _radiusViz and not (_haloOn and _count > 0) then return end

    cam.IgnoreZ(true)
    render.SetColorMaterial()

    if _haloOn and _count > 0 then
        for i = 1, _count do
            local p = _positions[i]
            render.DrawWireframeSphere(p, 18, 8, 6, C_HALO, false)
            render.DrawBox(p, ANGLE_ZERO, BOX_HALF_NEG, BOX_HALF, C_HALO_INNER, false)
        end
    end

    if _radiusViz then
        local lp = LocalPlayer()
        if IsValid(lp) then
            local tr = lp:GetEyeTrace()
            if tr and tr.HitPos then
                local r = GetConVar("arkaia_pp_radius"):GetInt()
                render.DrawWireframeSphere(tr.HitPos, r, 24, 16, C_RADIUS, false)
            end
        end
    end

    cam.IgnoreZ(false)
end)

concommand.Add("arkaia_pp_unperma_radius", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local tr = lp:GetEyeTrace()
    if not tr or not tr.HitPos then
        chat.AddText(Color(255,180,180), "[PP] Aucun hit point.")
        return
    end
    local r = GetConVar("arkaia_pp_radius"):GetInt()
    net.Start("ARK_PP_UnpermaRadius")
    net.WriteVector(tr.HitPos)
    net.WriteFloat(r)
    net.SendToServer()
    chat.AddText(Color(255, 200, 100),
        string.format("[PP] Demande unperma envoyee (center=%.0f,%.0f,%.0f, r=%d)",
            tr.HitPos.x, tr.HitPos.y, tr.HitPos.z, r))
end, nil, "Unperma les permaprops dans le radius autour de ton aim")

