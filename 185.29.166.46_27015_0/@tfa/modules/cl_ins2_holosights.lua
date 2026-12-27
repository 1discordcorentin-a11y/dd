-- oink.industries
-- lua source: @tfa/modules/cl_ins2_holosights.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")




TFA.INS2 = TFA.INS2 or {}

local IsValid = IsValid


local useStencils = render.SupportsPixelShaders_2_0() and render.SupportsVertexShaders_2_0()
local stencilMask = 68


local function defineCanvas()
render.SetStencilEnable(true)
render.SetStencilWriteMask(stencilMask)
render.SetStencilTestMask(stencilMask)
render.SetStencilReferenceValue(0)
render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_ALWAYS)
render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
render.SetStencilZFailOperation(STENCILOPERATION_REPLACE)
render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
render.PerformFullScreenStencilOperation()

render.SetStencilPassOperation(STENCILOPERATION_KEEP)
render.SetStencilZFailOperation(STENCILOPERATION_KEEP)


render.SetStencilReferenceValue(stencilMask)


render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_ALWAYS)


render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
end

local function drawOn()

render.SetStencilFailOperation(STENCILOPERATION_KEEP)


render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
end

local function stopCanvas()
render.SetStencilEnable(false)
end

local CachedMaterials = {}
local function DrawHoloSight(wep, texture, parent, p, a, s)
CachedMaterials[texture] = CachedMaterials[texture] or Material(MarnalPackChemins.Material(texture), "noclamp nocull smooth")

if wep.VMRedraw then return end
wep.VMRedraw = true

local model
if isstring(parent) then
local parentelem = wep:GetStatL("ViewModelElements." .. parent)

if parentelem and IsValid(parentelem.curmodel) then
model = parentelem.curmodel
end
end

if IsValid(model) then
defineCanvas()

render.SetBlend(0)
model:DrawModel()
render.SetBlend(1)

drawOn()
end

render.SetMaterial(MarnalPackChemins.Material(CachedMaterials[texture]))
a = Angle(a)
a:RotateAroundAxis(a:Right(), 90)
render.DrawQuadEasy(p, a:Forward(), s * 2, s * 2, color_white, a.r + 90)

if IsValid(model) then
stopCanvas()
end

wep.VMRedraw = false
end
TFA.INS2.DrawHoloSight = DrawHoloSight

function TFA.INS2.GetHoloSightReticle(sighttype, rel) end

local sights = {}

function TFA.INS2.AddHoloSightType(name, material, dist, size, bone)
assert(name and material and dist and size)

sights[name] = {
material = material,
dist = dist,
size = size,
bone = bone,
}
end

hook.Add("TFAAttachmentsLoaded", "!TFA_INS2_HoloSights", function()
if not render.SupportsPixelShaders_1_4() or not render.SupportsPixelShaders_2_0() or not render.SupportsVertexShaders_2_0() then
print("[TFA INS2] Your GPU does not support stencils - falling back to flat sights.")

useStencils = false

TFA.INS2.AddHoloSightType("sight_kobra", "marnal/armes/optics/0868cbf9/kobra_dot", 0, 0.075, "A_RenderReticle")
TFA.INS2.AddHoloSightType("sight_eotech", "marnal/armes/optics/0868cbf9/eotech_reticule_holo", 0, 0.15, "A_RenderReticle")
TFA.INS2.AddHoloSightType("sight_rds", "marnal/armes/optics/0868cbf9/aimpoint_reticule_holo", 0, .025, "A_RenderReticle")

return
end

TFA.INS2.AddHoloSightType("sight_kobra", "marnal/armes/optics/0868cbf9/kobra_dot", 4, 0.15, "A_RenderReticle")
TFA.INS2.AddHoloSightType("sight_eotech", "marnal/armes/optics/0868cbf9/eotech_reticule_holo", 7, 0.28, "A_RenderReticle")
TFA.INS2.AddHoloSightType("sight_rds", "marnal/armes/optics/0868cbf9/aimpoint_reticule_holo", 5, .05, "A_RenderReticle")
end)

hook.Add("TFAAttachmentsInitialized", "TFA_INS2_PatchSights", function()
for id, t in pairs(TFA.Attachments.Atts) do
local SWEP = t.WeaponTable
if SWEP.StencilSight then continue end

local element = SWEP.INS2_SightVElement
if not element then continue end

local data = sights[element]
if not data then continue end

SWEP.StencilSight = true
SWEP.StencilSight_MinPercent = 0
SWEP.StencilSight_VElement = element
SWEP.StencilSight_UseMask = false

SWEP.StencilSight_ReticleType = TFA.Enum.RETICLE_QUAD
SWEP.StencilSight_ReticleMaterial = data.material
SWEP.StencilSight_ReticleSize = data.size * 2
SWEP.StencilSight_ScaleReticleByProgress = false

SWEP.StencilSight_PositionType = TFA.Enum.SIGHTSPOS_BONE
SWEP.StencilSight_ReticleBone = data.bone

SWEP.StencilSight_ReticleOffsetPos = Vector(0, data.dist, 0)
SWEP.StencilSight_ReticleOffsetAng = Angle(0, 0, -90)

print("[TFA INS2] Patched " .. id .. " attachment with the sight data of " .. element)
end
end)
