-- oink.industries
-- lua source: @militaryrp/gamemode/modules/uniforms/sh_native_camo.lua







local U = ParadoxMRP.Uniforms
local C = U.NativeCamo or {}
U.NativeCamo = C

local families = {
{
stem = "models/marnal/tenue_de/pilote_de/", group = 15,
labels = {"Standard", "Désert"},
maps = {
{},
{
[0] = "marnal/tenue_de/pilote_de/jacket_sleeve_b_col",
[1] = "marnal/tenue_de/pilote_de/jacket_b_col",
[2] = "marnal/tenue_de/pilote_de/upperbody_rolled_b_col",
[3] = "marnal/tenue_de/pilote_de/lowerbody_b_col",
},
},
},
{
stem = "models/marnal/tenue_de/de_body_", group = 24,
labels = {"Flecktarn", "Tropentarn", "Schneetarn (neige)"},
maps = {
{},
{
[0] = "marnal/tenues_communes/pm_shared/m/6c6a3105c46ff3bdc5e77c5b",
[1] = "marnal/tenues_communes/pm_shared/m/3cd804516dd0e12fe2d3fc60",
[2] = "marnal/tenues_communes/pm_shared/m/f558edb929f1700dfe4e80eb",
[3] = "marnal/tenues_communes/pm_shared/m/a59addf846faf7728a624ebf",
[4] = "marnal/tenues_communes/pm_shared/m/6712bfc2b8b7e84358e731dd",
},
{
[0] = "marnal/tenues_communes/pm_shared/m/988cad35f7f3570589906c33",
[1] = "marnal/tenues_communes/pm_shared/m/beab8ce365688535b8996547",
[2] = "marnal/tenues_communes/pm_shared/m/753cf16907f461c439d10919",
[3] = "marnal/tenues_communes/pm_shared/m/bc2452c767229d6d383d4afe",
[4] = "marnal/tenues_communes/pm_shared/m/9535a34d60991a8c70d78ea1",
},
},
},
{
stem = "models/marnal/forces_speciales_fr/", group = 24,
labels = {"Sable", "Forêt (CE)", "Chasseur alpin", "Multi-environnement (BME)"},
maps = {
{},
{
[0] = "marnal/forces_speciales_fr/uniforme/ce_upper",
[1] = "marnal/forces_speciales_fr/uniforme/ce_rolled",
[2] = "marnal/forces_speciales_fr/uniforme/ce_kneepads",
[3] = "marnal/forces_speciales_fr/uniforme/ce_lower",
[4] = "marnal/forces_speciales_fr/uniforme/ce_helmet",
},
{
[0] = "marnal/forces_speciales_fr/uniforme/alpin_upper",
[1] = "marnal/forces_speciales_fr/uniforme/alpin_rolled",
[2] = "marnal/forces_speciales_fr/uniforme/alpin_kneepads",
[3] = "marnal/forces_speciales_fr/uniforme/alpin_lower",
[4] = "marnal/forces_speciales_fr/uniforme/alpin_helmet",
},
{
[0] = "marnal/forces_speciales_fr/uniforme/bme_upper",
[1] = "marnal/forces_speciales_fr/uniforme/bme_rolled",
[2] = "marnal/forces_speciales_fr/uniforme/bme_kneepads",
[3] = "marnal/forces_speciales_fr/uniforme/bme_lower",
[4] = "marnal/forces_speciales_fr/uniforme/bme_helmet",
},
},
},
{
stem = "models/marnal/tenue_trfr/fr_alpin_", group = 12,
labels = {"Chasseur alpin", "Forêt (CE)", "Sable", "Multi-environnement (BME)"},
maps = {
{},
{
[1] = "marnal/tenues_communes/pm_shared/m/01a880094fd739f1e50dce3c",
[2] = "marnal/tenues_communes/pm_shared/m/04a106bf5a5cc49fe7844768",
[3] = "marnal/tenues_communes/field_gear/g_044186a07143e06d_ce",
[4] = "marnal/tenues_communes/pm_shared/m/0d45d5356e940d6879d6f312",
[5] = "marnal/tenues_communes/pm_shared/m/a0a44487182bccb8b024a292",
},
{
[0] = "marnal/tenues_communes/pm_shared/m/0cadede414685cc4b5cab649",
[1] = "marnal/tenues_communes/pm_shared/m/327ccf775d82e539b3d60c1a",
[2] = "marnal/tenues_communes/pm_shared/m/e14dc20e492c0ef0b639c0be",
[3] = "marnal/tenues_communes/field_gear/g_044186a07143e06d_daguet",
[4] = "marnal/tenues_communes/pm_shared/m/425fcd41bfc0c9e4ddb75df2",
[5] = "marnal/tenues_communes/pm_shared/m/f9fcf24c2f0801e96af607db",
},
{
[1] = "marnal/tenue_trfr/infanterie/camouflages/bme_bob",
[2] = "marnal/tenue_trfr/infanterie/camouflages/bme_casque",
[3] = "marnal/tenues_communes/field_gear/g_044186a07143e06d_ce",
[4] = "marnal/tenue_trfr/infanterie/camouflages/bme_uniform_1",
[5] = "marnal/tenue_trfr/infanterie/camouflages/bme_uniform_2",
},
},
},
{
stem = "models/marnal/tenue_trfr/infanterie/fr_ce_", group = 12,
labels = {"Forêt (CE)", "Sable", "Chasseur alpin", "Multi-environnement (BME)"},
maps = {
{},
{
[0] = "marnal/tenues_communes/pm_shared/m/425fcd41bfc0c9e4ddb75df2",
[1] = "marnal/tenues_communes/pm_shared/m/0cadede414685cc4b5cab649",
[2] = "marnal/tenues_communes/pm_shared/m/f9fcf24c2f0801e96af607db",
[3] = "marnal/tenues_communes/pm_shared/m/327ccf775d82e539b3d60c1a",
[4] = "marnal/tenues_communes/pm_shared/m/e14dc20e492c0ef0b639c0be",
[5] = "marnal/tenues_communes/field_gear/g_044186a07143e06d_daguet",
},
{
[0] = "marnal/tenue_trfr/infanterie/camouflages/alpin_uniform_1",
[2] = "marnal/tenue_trfr/infanterie/camouflages/alpin_uniform_2",
[3] = "marnal/tenues_communes/pm_shared/m/35600d81f7e1bfb7609c53e4",
[4] = "marnal/tenues_communes/pm_shared/m/7ae8cfe35006235d86c8b06f",
[5] = "marnal/tenues_communes/field_gear/g_044186a07143e06d_alpin",
},
{
[0] = "marnal/tenue_trfr/infanterie/camouflages/bme_uniform_1",
[2] = "marnal/tenue_trfr/infanterie/camouflages/bme_uniform_2",
[3] = "marnal/tenue_trfr/infanterie/camouflages/bme_bob",
[4] = "marnal/tenue_trfr/infanterie/camouflages/bme_casque",
},
},
},
{
stem = "models/marnal/tenue_trfr/infanterie/fr_da_", group = 12,
labels = {"Sable", "Forêt (CE)", "Chasseur alpin", "Multi-environnement (BME)"},
maps = {
{},
{
[0] = "marnal/tenues_communes/pm_shared/m/0d45d5356e940d6879d6f312",
[1] = "marnal/tenues_communes/pm_shared/m/76945afc5f58f7d7e7ba9f65",
[2] = "marnal/tenues_communes/pm_shared/m/a0a44487182bccb8b024a292",
[3] = "marnal/tenues_communes/pm_shared/m/01a880094fd739f1e50dce3c",
[4] = "marnal/tenues_communes/pm_shared/m/04a106bf5a5cc49fe7844768",
[5] = "marnal/tenues_communes/field_gear/g_044186a07143e06d_ce",
},
{
[0] = "marnal/tenue_trfr/infanterie/camouflages/alpin_uniform_1",
[1] = "marnal/tenues_communes/pm_shared/m/76945afc5f58f7d7e7ba9f65",
[2] = "marnal/tenue_trfr/infanterie/camouflages/alpin_uniform_2",
[3] = "marnal/tenues_communes/pm_shared/m/35600d81f7e1bfb7609c53e4",
[4] = "marnal/tenues_communes/pm_shared/m/7ae8cfe35006235d86c8b06f",
[5] = "marnal/tenues_communes/field_gear/g_044186a07143e06d_alpin",
},
{
[0] = "marnal/tenue_trfr/infanterie/camouflages/bme_uniform_1",
[1] = "marnal/tenues_communes/pm_shared/m/76945afc5f58f7d7e7ba9f65",
[2] = "marnal/tenue_trfr/infanterie/camouflages/bme_uniform_2",
[3] = "marnal/tenue_trfr/infanterie/camouflages/bme_bob",
[4] = "marnal/tenue_trfr/infanterie/camouflages/bme_casque",
[5] = "marnal/tenues_communes/field_gear/g_044186a07143e06d_ce",
},
},
},
}


families[#families + 1] = {
stem = "models/marnal/gendarmerie/gp/gp_", group = 13,
labels = {"Forêt (CE)", "Sable", "Chasseur alpin", "Multi-environnement (BME)"},
maps = {
{},
{
[3] = "marnal/tenues_communes/pm_shared/m/425fcd41bfc0c9e4ddb75df2",
[5] = "marnal/tenues_communes/pm_shared/m/f9fcf24c2f0801e96af607db",
[14] = "marnal/tenues_communes/pm_shared/m/e14dc20e492c0ef0b639c0be",
},
{
[3] = "marnal/tenue_trfr/infanterie/camouflages/alpin_uniform_1",
[5] = "marnal/tenue_trfr/infanterie/camouflages/alpin_uniform_2",
[14] = "marnal/tenues_communes/pm_shared/m/7ae8cfe35006235d86c8b06f",
},
{
[3] = "marnal/tenue_trfr/infanterie/camouflages/bme_uniform_1",
[5] = "marnal/tenue_trfr/infanterie/camouflages/bme_uniform_2",
[14] = "marnal/tenue_trfr/infanterie/camouflages/bme_casque",
},
},
}

local faces = {"african", "asian", "greek", "persian", "white_01", "white_02"}
local byModel = {}
for _, family in ipairs(families) do
for _, face in ipairs(faces) do byModel[family.stem .. face .. ".mdl"] = family end
end

function C.Family(model)
if not isstring(model) then return nil end
return byModel[model] or byModel[string.lower(model)]
end


function C.Group(model)
local family = C.Family(model)
return family and family.group or nil
end


function C.Label(model, value)
local family = C.Family(model)
return family and family.labels[(tonumber(value) or 0) + 1] or nil
end

function C.Count(model)
local family = C.Family(model)
return family and #family.maps or 0
end

local empty = {}
local states = setmetatable({}, {__mode = "k"})



function C.Apply(ent)
if not IsValid(ent) then return end
local model = ent:GetModel()
local family = byModel[model]
local last = states[ent]
if not family and not last then return end
local value = family and ent:GetBodygroup(family.group) or 0

if last and last.model == model and last.value == value
and (not last.probe or (ent:GetSubMaterial(last.probe) or "") == last.slots[last.probe]) then
return
end

local wanted = family and family.maps[value + 1] or empty
if last then
for index, path in pairs(last.slots) do
if wanted[index] == nil then
local current = ent:GetSubMaterial(index) or ""
if current == path or current == "" then ent:SetSubMaterial(index) end
end
end
end

local slots, probe = {}, nil
for index, path in pairs(wanted) do
local current = ent:GetSubMaterial(index) or ""
if current == "" or (last and current == last.slots[index]) then
if current ~= path then ent:SetSubMaterial(index, path) end
slots[index] = path
probe = probe or index
end
end
states[ent] = family and {model = model, value = value, slots = slots, probe = probe} or nil
end

if SERVER then


local due = 0
hook.Add("Think", "ParadoxMRP.NativeCamo", function()
local now = CurTime()

if now < due then return end

due = now + 0.5

for _, ply in player.Iterator() do C.Apply(ply) end
end)


hook.Add("CreateEntityRagdoll", "ParadoxMRP.NativeCamo", function(owner, ragdoll)
if not IsValid(owner) or not IsValid(ragdoll) then return end
local family = C.Family(owner:GetModel())
if family and C.Family(ragdoll:GetModel()) == family then
ragdoll:SetBodygroup(family.group, owner:GetBodygroup(family.group))
C.Apply(ragdoll)
end
end)
return
end


local meta = FindMetaTable("Entity")
local originalDraw = meta.ParadoxNativeCamoDraw or meta.DrawModel
meta.ParadoxNativeCamoDraw = originalDraw
function meta:DrawModel(...)

if (byModel[self:GetModel()] or states[self]) and not self:IsPlayer() then C.Apply(self) end
return originalDraw(self, ...)
end


local watched = setmetatable({}, {__mode = "k"})
hook.Add("CreateClientsideRagdoll", "ParadoxMRP.NativeCamo", function(owner, ragdoll)
if not IsValid(owner) or not IsValid(ragdoll) then return end
local family = C.Family(owner:GetModel())
if family and C.Family(ragdoll:GetModel()) == family then
ragdoll:SetBodygroup(family.group, owner:GetBodygroup(family.group))
end
watched[ragdoll] = true
C.Apply(ragdoll)
end)

hook.Add("OnEntityCreated", "ParadoxMRP.NativeCamo", function(ent)
if ent:IsPlayer() then return end

watched[ent] = true
end)

local due = 0
hook.Add("Think", "ParadoxMRP.NativeCamo", function()
local now = RealTime()

if now < due then return end

due = now + 0.25

for ent in pairs(watched) do
if not IsValid(ent) then
watched[ent] = nil
elseif byModel[ent:GetModel()] or states[ent] then
C.Apply(ent)
else
local class = ent:GetClass()

if class ~= "prop_ragdoll" and class ~= "class C_ClientRagdoll" then
watched[ent] = nil
end
end
end
end)

