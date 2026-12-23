-- oink.industries
-- lua source: addons/weapon_holster/lua/sirtsilah/sh_holster.lua
LDHolster = LDHolster or {}
local H = LDHolster
if not H.RegisterSavePermission then include("sam/modules/sh_ld_holster.lua") end

-- Verifie le droit SAM utilise par le bouton et par le serveur.
-- @param ply Player @return boolean
function H.CanSave(ply)
    return IsValid(ply) and _G.sam ~= nil and ply.HasPermission ~= nil and ply:HasPermission(H.SavePermission) == true
end

H.Net = {
    sync = "ld_holster_sync",
    inventory = "ld_holster_inventory",
    appearance = "ld_holster_arc9_appearance",
    poses = "ld_holster_poses",
    save = "ld_holster_save"
}
H.MaxClassLength = 96
H.MaxModelLength = 192
H.MaxWeapons = 128
H.MaxArc9Bytes = 8192
H.Bones = {"ValveBiped.Bip01_Spine2", "ValveBiped.Bip01_Pelvis"}
H.PoseFields = {
    {"x", "Avant / arrière", -40, 40},
    {"y", "Droite / gauche", -40, 40},
    {"z", "Haut / bas", -40, 40},
    {"pitch", "Inclinaison", -180, 180},
    {"yaw", "Orientation", -180, 180},
    {"roll", "Roulis", -180, 180},
    {"scale", "Échelle", 0.1, 4}
}
H.DefaultPose = {x = -5, y = -6, z = 2, pitch = 45, yaw = 90, roll = 0, scale = 1, bone = 1, visible = false}

-- Valide une pose et arrondit les valeurs a la precision de l'editeur.
-- @param values table
-- @return table|nil
function H.ValidatePose(values)
    local bone = tonumber(values.bone)
    if not bone or not H.Bones[bone] then return end

    local visible = values.visible
    if visible == nil then
        visible = H.DefaultPose.visible
    elseif not isbool(visible) then
        local stored = tonumber(visible)
        if stored ~= 0 and stored ~= 1 then return end
        visible = stored == 1
    end

    local pose = {bone = bone, visible = visible}
    for _, field in ipairs(H.PoseFields) do
        local key, min, max = field[1], field[3], field[4]
        local value = tonumber(values[key])
        if not value or value ~= value or value < min or value > max then return end
        pose[key] = math.Round(value, 2)
    end
    return pose
end

-- Encode les deplacements, les angles, l'echelle, l'os et la visibilite.
-- @param pose table Pose validee.
function H.WritePose(pose)
    for _, field in ipairs(H.PoseFields) do
        net.WriteInt(math.Round(pose[field[1]] * 100), 16)
    end
    net.WriteBool(pose.bone == 2)
    net.WriteBool(pose.visible)
end

-- Lit une pose encodee par WritePose.
-- @return table
function H.ReadPose()
    local pose = {}
    for _, field in ipairs(H.PoseFields) do
        pose[field[1]] = net.ReadInt(16) / 100
    end
    pose.bone = net.ReadBool() and 2 or 1
    pose.visible = net.ReadBool()
    return pose
end

-- Choisit le modele visible de l'arme. ARC9 peut reutiliser son viewmodel dans le monde.
-- @param wep Weapon|table Entite valide ou definition SWEP avec heritage.
-- @return string|nil
function H.WeaponModel(wep)
    local model
    if istable(wep) then
        model = wep.WorldModel
    else
        model = wep:GetWeaponWorldModel()
    end
    if wep.ARC9 then
        if isstring(wep.WorldModelMirror) and wep.WorldModelMirror ~= "" then
            model = wep.WorldModelMirror
        elseif isstring(wep.ViewModel) and wep.ViewModel ~= ""
            and (wep.MirrorVMWM or string.find(wep.ViewModel, "darsu_eft", 1, true)) then
            model = wep.ViewModel
        end
    end
    if isstring(model) and #model <= H.MaxModelLength and model ~= "models/error.mdl"
        and string.match(model, "^models/[^%c]+%.mdl$") then
        return model
    end
end

