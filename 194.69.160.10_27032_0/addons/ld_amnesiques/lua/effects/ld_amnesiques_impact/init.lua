-- oink.industries
-- lua source: addons/ld_amnesiques/lua/effects/ld_amnesiques_impact/init.lua
local blood = Material(util.DecalMaterial("Blood"))

-- Pose une petite tache sur le modèle touché, au point d’impact de la capsule.
function EFFECT:Init(data)
    local target = data:GetEntity()
    if not IsValid(target) or not target:IsPlayer() then return end
    util.DecalEx(blood, target, data:GetOrigin(), data:GetNormal(), color_white, 0.35, 0.35)
end

-- La tache est gérée par le moteur après sa projection.
function EFFECT:Think() return false end
function EFFECT:Render() end

