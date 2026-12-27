-- oink.industries
-- lua source: @militaryrp/gamemode/modules/medical/sh_items.lua

local M = ParadoxMRP.Medical
local models = "models/marnal/equipements/"
local BANDAGE_HAND_BONE = "ValveBiped.Bip01_R_Hand"
local BANDAGE_HAND_OFFSET
local BANDAGE_HAND_ANGLES
local BANDAGE_SCALE_MATRIX

if CLIENT then
BANDAGE_HAND_OFFSET = Vector(12.58, -0.82, 0.07)
BANDAGE_HAND_ANGLES = Angle(90, 180, 0)
BANDAGE_SCALE_MATRIX = Matrix()
BANDAGE_SCALE_MATRIX:Scale(Vector(0.62, 0.62, 0.62))
end

M.Classes = {bandage = "marnal_medical_bandage", kit = "marnal_medical_kit", defib = "marnal_medical_defib"}
function M.IsMedicalWeapon(item)
return IsValid(item) and item.MarnalMedicalTool == true
end

local function target(ply)
local entity = ply:GetEyeTrace().Entity
if not IsValid(entity) then return end
if entity:IsPlayer() then return entity end
return entity.MarnalMedicalOwner
end

local function start(item, personal)
item:SetNextPrimaryFire(CurTime() + 0.6)
item:SetNextSecondaryFire(CurTime() + 0.6)
if CLIENT then return end
local ply = item:GetOwner()
if not IsValid(ply) or not ply:IsPlayer() or ply:GetActiveWeapon() ~= item then return end
if personal and item.CareKind == "defib" then return M.Charge(ply, item) end
local patient
if item.CareKind == "defib" then

local body, owner = M.AimedCorpse(ply, M.Config.TreatmentDistance + 20)
local record = owner and M.Records[owner]
if record and record.body == body then patient = owner end
else
patient = personal and ply or target(ply)
end
if not IsValid(patient) then return M.Notice(ply, "Visez un blessé à proximité.") end
M.BeginTreatment(ply, patient, item.CareKind, item)
end

local function cancel(item)
if SERVER then
local ply = item:GetOwner()
local action = M.Actions[ply]
if action and action.item == item then M.CancelTreatment(ply) end
end
return true
end

local function removeBandageModel(item)
if CLIENT and IsValid(item.mrpBandageModel) then
item.mrpBandageModel:Remove()
item.mrpBandageModel = nil
end
end

local function onRemoveBandage(item)
removeBandageModel(item)

return cancel(item)
end

local function drawBandageWorldModel(self)
local owner = self:GetOwner()

if not IsValid(owner) then
self:DrawModel()

return
end

if owner:GetNoDraw() or owner:InVehicle() then
return
end

local cloak = ParadoxMRP and ParadoxMRP.Cloak

if cloak and cloak.IsHidden and cloak.IsHidden(owner) then
return
end

local handBone = owner:LookupBone(BANDAGE_HAND_BONE)

if not handBone or handBone < 0 then
return
end

local handMat = owner:GetBoneMatrix(handBone)

if not handMat then
return
end

local model = self.mrpBandageModel

if not IsValid(model) then
model = ClientsideModel(self.WorldModel, RENDERGROUP_OPAQUE)

if not IsValid(model) then
return
end

model:SetNoDraw(true)
model:EnableMatrix("RenderMultiply", BANDAGE_SCALE_MATRIX)
self.mrpBandageModel = model
end

local pos, ang = LocalToWorld(
BANDAGE_HAND_OFFSET,
BANDAGE_HAND_ANGLES,
handMat:GetTranslation(),
handMat:GetAngles()
)
model:SetPos(pos)
model:SetAngles(ang)
model:SetupBones()
model:DrawModel()
end


local function updateDefibScreen(item, view)
local ready = item:GetNW2Float("MarnalMedical.ChargedAt", 0)
local started = item:GetNW2Float("MarnalMedical.ChargeStart", 0)
local now = CurTime()
local skin = 0
if ready > 0 and now >= ready then
skin = 4
elseif started > 0 and ready > started then
skin = math.Clamp(math.floor(4 * (now - started) / (ready - started)), 0, 3)
end
if view:GetSkin() ~= skin then view:SetSkin(skin) end
end

local function register(kind, title, view, world, fov)
local item = {
Base = "weapon_base", Category = "MilitaryRP", PrintName = title, Spawnable = false,
CareKind = kind, MarnalMedicalTool = true, UseHands = true, DrawAmmo = false, Slot = 5,
ViewModel = models .. view, WorldModel = models .. world, ViewModelFOV = fov,
Primary = {ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none"},
Secondary = {ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none"},
Holster = cancel, OnRemove = kind == "bandage" and onRemoveBandage or cancel,
}
function item:Initialize()
self:SetHoldType(kind == "bandage" and "normal" or (kind == "kit" and "slam" or "duel"))
end
function item:PrimaryAttack() start(self, false) end
function item:SecondaryAttack() start(self, true) end
function item:OnDrop()
if SERVER then self:Remove() end
end

if CLIENT and kind == "bandage" then
item.DrawWorldModel = drawBandageWorldModel
end

if CLIENT and kind == "defib" then
item.PreDrawViewModel = updateDefibScreen
function item:PostDrawViewModel(view)
if view:GetSkin() ~= 0 then view:SetSkin(0) end
end
end
weapons.Register(item, M.Classes[kind])
end

register("bandage", "Bandages", "salewa/71230e8d/v_meds_salewa.mdl", "salewa/71230e8d/w_meds_salewa.mdl", 75)
register("kit", "Trousse de secours", "weapons/dd97b0c2/c_medpack.mdl", "weapons/dd97b0c2/w_medpack.mdl", 85)
register("defib", "Défibrillateur", "weapons/dd97b0c2/c_defibrilator.mdl", "weapons/dd97b0c2/w_defibrilator.mdl", 65)


weapons.Register({
Base = "weapon_base", Category = "MilitaryRP", PrintName = "Kit médical", Spawnable = false,
WorldModel = models .. "weapons/dd97b0c2/w_medpack.mdl",
Primary = {ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none"},
Secondary = {ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none"},
}, ParadoxMRP.Armory.FieldKit)

