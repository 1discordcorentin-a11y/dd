-- oink.industries
-- lua source: addons/lbdh_chien_police/lua/lbdh_chien/cl_chien.lua
--[[----------------------------------------------------------------------------
    Chien de police : vue, expressions et port de tête (client)
------------------------------------------------------------------------------]]

local C = LBDH_Chien
local EstChien = C.EstChien
local CurTime, Clamp, sin, abs = CurTime, math.Clamp, math.sin, math.abs

-- Boîte de collision du joueur local (la prédiction doit connaître la même
-- que le serveur).
timer.Create("LBDH_Chien_Corps", 0.5, 0, function()
    local lp = LocalPlayer()
    if IsValid(lp) then C.Corps(lp, EstChien(lp) and lp:Alive()) end
end)

-- Vue à la première personne : les yeux sont au bout du museau, pas au milieu
-- du dos. On avance la caméra tant qu'aucun mur ne s'y oppose.
local AVANCE = 12
hook.Add("CalcView", "LBDH_Chien_Vue", function(ply, origine, angles, fov)
    if ply ~= LocalPlayer() or not EstChien(ply) or not ply:Alive() then return end
    if ply:InVehicle() or ply:ShouldDrawLocalPlayer() then return end
    local avant = Angle(0, angles.y, 0):Forward()
    local tr = util.TraceHull({
        start = origine, endpos = origine + avant * AVANCE,
        mins = Vector(-4, -4, -4), maxs = Vector(4, 4, 4),
        filter = ply, mask = MASK_SOLID,
    })
    return { origin = tr.HitPos, angles = angles, fov = fov }
end)

--[[ Expressions (flexes du modèle) et tête qui suit le regard. Calculées
     seulement pour les chiens dessinés. ]]
local FLEX = { "jaw_down", "showing_teeth", "eyebrows_mad", "ear_down_left", "ear_down_right",
               "nose_flat", "tongue_hang_right", "tongue_bend" }

local function Flexes(ply)
    local mdl = ply:GetModel()
    if ply.LBDH_ChienFlexMdl ~= mdl then
        ply.LBDH_ChienFlexMdl = mdl
        ply.LBDH_ChienFlexId = {}
        for _, nom in ipairs(FLEX) do
            ply.LBDH_ChienFlexId[nom] = ply:GetFlexIDByName(nom)
        end
        ply.LBDH_ChienCou = ply:LookupBone("valvebiped.bip01_neck1")
        ply.LBDH_ChienTete = ply:LookupBone("valvebiped.bip01_head1")
    end
    return ply.LBDH_ChienFlexId
end

local function Poser(ply, ids, nom, v)
    local id = ids[nom]
    if id then ply:SetFlexWeight(id, Clamp(v, 0, 1)) end
end

local ZERO = Angle(0, 0, 0)

hook.Add("PrePlayerDraw", "LBDH_Chien_Expressions", function(ply)
    if not EstChien(ply) then
        if ply.LBDH_ChienManip then
            -- ancien chien : on rend la tête au modèle humain
            if ply.LBDH_ChienCou then ply:ManipulateBoneAngles(ply.LBDH_ChienCou, ZERO) end
            if ply.LBDH_ChienTete then ply:ManipulateBoneAngles(ply.LBDH_ChienTete, ZERO) end
            ply.LBDH_ChienManip = nil
            ply.LBDH_ChienFlexMdl = nil
        end
        return
    end
    if ply:GetModel() ~= C.Modele then return end
    local ids = Flexes(ply)
    local t = CurTime()

    -- aboiement : la gueule s'ouvre d'un coup puis se referme (0,35 s)
    local dA = t - ply:GetNW2Float("LBDH_ChienAboi", -10)
    local aboi = dA < 0.35 and sin(dA / 0.35 * math.pi) or 0

    -- grognement : crocs, sourcils, oreilles couchées (2,5 s)
    local dG = t - ply:GetNW2Float("LBDH_ChienGrogne", -10)
    local grogne = dG < 2.5 and Clamp(math.min(dG / 0.2, (2.5 - dG) / 0.4), 0, 1) or 0

    -- halètement : après une course, puis s'apaise en 8 s
    local v = ply:GetVelocity():Length2D()
    if v > C.SeuilTrot then ply.LBDH_ChienCourse = t end
    local dC = t - (ply.LBDH_ChienCourse or -100)
    local halete = dC < 8 and (1 - dC / 8) or 0.15
    if grogne > 0 then halete = 0 end
    local souffle = (0.5 + 0.5 * sin(t * 14)) * halete

    Poser(ply, ids, "jaw_down", math.max(aboi, 0.25 * halete + 0.15 * souffle, grogne * 0.1))
    Poser(ply, ids, "tongue_hang_right", halete * 0.9)
    Poser(ply, ids, "tongue_bend", souffle * 0.4)
    Poser(ply, ids, "showing_teeth", grogne)
    Poser(ply, ids, "nose_flat", grogne * 0.6)
    Poser(ply, ids, "eyebrows_mad", grogne)
    Poser(ply, ids, "ear_down_left", grogne * 0.7)
    Poser(ply, ids, "ear_down_right", grogne * 0.7)

    -- port de tête : suit l'inclinaison du regard (yaw > 0 = tête basse)
    local p = ply:EyeAngles().p
    p = (p > 180) and (p - 360) or p
    p = Clamp(p, -45, 45)
    if ply.LBDH_ChienCou then ply:ManipulateBoneAngles(ply.LBDH_ChienCou, Angle(0, p * 0.35, 0)) end
    if ply.LBDH_ChienTete then ply:ManipulateBoneAngles(ply.LBDH_ChienTete, Angle(0, p * 0.4, 0)) end
    ply.LBDH_ChienManip = true
end)

