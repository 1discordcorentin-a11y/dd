-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_bakuton_araignee/cl_init.lua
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

include("shared.lua")

function ENT:Draw()
    self:DrawModel()
    if ArkCam and ArkCam.Propre then return end   -- mode propre de l'outil de tournage (ark_tournage)

    local hp = self:GetNWInt("Ark_SpiderHP", -1)
    if hp == -1 then return end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    if self:GetOwner() ~= ply and not ply:GetNWBool("Ark_Bakuton_ControllingSpider", false) then return end

    local maxHp = self:GetNWInt("Ark_SpiderMaxHP", 150)

    local ang = ply:EyeAngles()
    ang:RotateAroundAxis(ang:Forward(), 90)
    ang:RotateAroundAxis(ang:Right(), 90)

    local pos = self:GetPos() + Vector(0, 0, 30)

    cam.Start3D2D(pos, ang, 0.2)
        local w, h = 170, 18
        local x, y = -w/2, 0

        surface.SetDrawColor(0, 0, 0, 200)
        surface.DrawRect(x, y, w, h)

        local hpRatio = math.Clamp(hp / maxHp, 0, 1)
        surface.SetDrawColor(255 * (1 - hpRatio), 255 * hpRatio, 0, 255)
        surface.DrawRect(x + 1, y + 1, (w - 2) * hpRatio, h - 2)

        draw.SimpleText(math.Round(hp) .. " / " .. maxHp, "DermaDefaultBold", 0, y + h/2 - 1, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        local dist = self:GetNWInt("Ark_SpiderDist", 0)
        local maxDist = self:GetNWInt("Ark_SpiderMaxDist", 1200)
        draw.SimpleText("Distance : " .. dist .. " / " .. maxDist, "DermaDefaultBold", 0, y + h + 18, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

-- 09/12 (FPS, petits PC) : l'explosion de l'araignee (et de la kamikaze) part a TOUS les joueurs (net.Broadcast) et chaque
-- client creait sa PCF arkaia_explo_fire_floor_2 (75 particules, 0,5 s, lu dans le .pcf) quelle que soit la distance. Meme regle
-- et meme API que les Natures V2 (ark_nv2/cl_vue.lua, V.FxTrier) : effet court (<= 2 s) a plus de 3 000 u de la vue principale
-- ET du joueur local, avec une sphere de 1 000 u autour du point entierement derriere le cone prudent de la vue : pas cree
-- (compte dans ARK_NV2_VUE.STATS). Vue absente ou vieille, Natures V2 absentes : tout est cree. Proche ou devant : inchange.
-- Coupe-circuits : ark_kg_fx_loin (replique, cree par shared.lua) et ark_nv2_fx_loin ; 0 = comme avant.
local cvLoin
local function Loin(pos, duree)
    cvLoin = cvLoin or GetConVar("ark_kg_fx_loin")
    if not (cvLoin and cvLoin:GetBool()) then return false end
    local VUE = ARK_NV2_VUE
    return VUE ~= nil and VUE.FxTrier ~= nil and VUE.FxTrier("kg", nil, nil, pos, nil, nil, duree) == true
end

net.Receive("Bakuton_AraigneeExplo", function()
    local pos = net.ReadVector()
    if Loin(pos, 0.5) then return end
    ParticleEffect("arkaia_explo_fire_floor_2", pos, Angle(0, 0, 0))
end)

hook.Add("CalcView", "Ark_Bakuton_SpiderThirdPerson", function(ply, pos, angles, fov)
    if not IsValid(ply) or ply ~= LocalPlayer() then return end
    if not ply:GetNWBool("Ark_Bakuton_ControllingSpider", false) then return end

    local spider = ply:GetNWEntity("Ark_Bakuton_Spider")
    if not IsValid(spider) then

        for _, ent in ipairs(ents.FindByClass("ent_bakuton_araignee")) do
            if IsValid(ent) and ent:GetOwner() == ply then
                spider = ent
                break
            end
        end
    end
    if not IsValid(spider) then return end

    local eye = ply:EyeAngles()
    local camYaw = eye.y
    local pitch = math.Clamp(eye.p, -80, 80)

    local obbTop = math.max(spider:OBBMaxs().z, 18)
    local anchor = spider:WorldSpaceCenter() + Vector(0, 0, obbTop * 0.55 + 12)

    local desired = anchor - Angle(0, camYaw, 0):Forward() * 145 + Vector(0, 0, 18)

    local tr = util.TraceHull({
        start = anchor,
        endpos = desired,
        mins = Vector(-6, -6, -6),
        maxs = Vector(6, 6, 6),
        filter = { ply, spider, ply:GetVehicle() },
        mask = MASK_SOLID,
    })

    local camPos = tr.Hit and (tr.HitPos + tr.HitNormal * 10) or desired
    if tr.StartSolid then
        camPos = anchor + Vector(0, 0, 26)
    end

    return {
        origin = camPos,
        angles = Angle(pitch, camYaw, 0),
        fov = (ARK_CamFov and ARK_CamFov(fov) or fov),
        drawviewer = true
    }
end)

-- table reutilisee (zero alloc par frame)
local bakutonSpiderColorTab = {
    ["$pp_colour_addr"]       = 0.06,
    ["$pp_colour_addg"]       = 0,
    ["$pp_colour_addb"]       = 0,
    ["$pp_colour_brightness"] = -0.05,
    ["$pp_colour_contrast"]   = 1.1,
    ["$pp_colour_colour"]     = 0.8,
    ["$pp_colour_mulr"]       = 0,
    ["$pp_colour_mulg"]       = 0,
    ["$pp_colour_mulb"]       = 0
}

hook.Add("RenderScreenspaceEffects", "Ark_Bakuton_SpiderVisionFX", function()
    local ply = LocalPlayer()
    if not IsValid(ply:GetNWEntity("Ark_Bakuton_Spider")) then return end

    DrawColorModify(bakutonSpiderColorTab)
end)

hook.Add("PlayerFootstep", "Ark_Bakuton_HideFootsteps", function(ply)
    if ply:GetNWBool("Ark_Bakuton_ControllingSpider", false) then
        return true
    end
end)

hook.Add("CreateMove", "Bakuton_Spider_CaptureMove", function(cmd)
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if not ply:GetNWBool("Ark_Bakuton_ControllingSpider", false) then
        return
    end

    cmd:SetForwardMove(0)
    cmd:SetSideMove(0)
    cmd:SetUpMove(0)
end)

hook.Add("Think", "Bakuton_Spider_VisualTurnSync", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if not ply:GetNWBool("Ark_Bakuton_ControllingSpider", false) then return end

    local spider = ply:GetNWEntity("Ark_Bakuton_Spider")
    if not IsValid(spider) then return end

    local a = spider:GetAngles()
    a.y = ply:EyeAngles().y
    spider:SetAngles(a)
end)

