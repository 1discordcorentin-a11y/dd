-- oink.industries
-- lua source: addons/soldbuch/lua/autorun/sb_hand.lua
-- sb_hand.lua — Les papiers militaires tenus en main (3e personne), et la petite remontée au dégainage (1re).
-- Valeurs FIGÉES depuis la calibration in-game (2026-07-03). Chargé shared ; le rendu est client.
-- Refonte 30/11/2026 : plus de porte-documents ni de papier + stylo pendant l'écriture, donc plus de pose des bras
-- (celle du livret était vide : le holdtype « slam » suffit).
AddCSLuaFile()
WW2_SB = WW2_SB or {}

WW2_SB.HAND = {
    world = {
        soldbuch = { f = 0.75, r = 0, u = 0.25, pitch = -64, yaw = 174, roll = 52, scale = 0.95 },
    },
}

if not CLIENT then return end

local MDL = { soldbuch = "models/7ac/soldbuch.mdl" }

-- Repère de la main droite : point d'attache (comme une arme), repli sur l'os.
local function handFrame(owner)
    local aid = owner:LookupAttachment("anim_attachment_RH")
    if aid and aid > 0 then local a = owner:GetAttachment(aid); if a and a.Pos then return a.Pos, a.Ang end end
    local b = owner:LookupBone("ValveBiped.Bip01_R_Hand")
    if b then local m = owner:GetBoneMatrix(b); if m then return m:GetTranslation(), m:GetAngles() end end
    return nil, nil
end

-- Dessine le modèle `key` dans la main de `owner` (depuis SWEP:DrawWorldModel). bgName/bgValue : bodygroup.
function WW2_SB.DrawHandModel(swep, key, owner, bgName, bgValue, skinSide)
    local cfg = WW2_SB.HAND.world[key]; if not cfg then return end
    swep._hcsm = swep._hcsm or {}
    local ent = swep._hcsm[key]
    if not IsValid(ent) then
        ent = ClientsideModel(MDL[key], RENDER_GROUP_OPAQUE_ENTITY)
        if IsValid(ent) then ent:SetNoDraw(true) end
        swep._hcsm[key] = ent
    end
    if not IsValid(ent) then return end
    local pos, ang = handFrame(owner)
    if not pos then return end
    ang = Angle(ang.p, ang.y, ang.r)
    pos = pos + ang:Forward() * cfg.f + ang:Right() * cfg.r + ang:Up() * cfg.u
    ang:RotateAroundAxis(ang:Up(), cfg.yaw); ang:RotateAroundAxis(ang:Right(), cfg.pitch); ang:RotateAroundAxis(ang:Forward(), cfg.roll)
    ent:SetPos(pos); ent:SetAngles(ang)
    if bgName ~= nil then
        local bg = isnumber(bgName) and bgName or ent:FindBodygroupByName(bgName)
        if bg and bg >= 0 then ent:SetBodygroup(bg, bgValue or 0) end
    end
    local m = Matrix(); m:Scale(Vector(1, 1, 1) * cfg.scale)
    ent:EnableMatrix("RenderMultiply", m)
    -- skin 1 = couverture US, skin 0 = Axe
    local sSide = skinSide or (WW2_SB.SkinSide and WW2_SB.SkinSide(owner))
    ent:SetSkin(sSide == "us" and 1 or 0)
    ent:SetupBones(); ent:DrawModel()
end

function WW2_SB.CleanHandModels(swep)
    if swep._hcsm then for _, e in pairs(swep._hcsm) do if IsValid(e) then e:Remove() end end swep._hcsm = nil end
end

-- Petite remontée au dégainage (1re personne) : offset à ajouter au placement. swep.sb_anim = CurTime() au Deploy.
function WW2_SB.SwitchDip(swep, ang)
    local t = swep.sb_anim
    if not t then return vector_origin end
    local a = (CurTime() - t) / 0.28
    if a >= 1 then return vector_origin end
    local e = (1 - a) * (1 - a)
    return ang:Up() * (-9 * e)
end

