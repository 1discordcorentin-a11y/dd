-- oink.industries
-- lua source: @paradox/gamemode/librairies/optimisation/cl_optimisation.lua
local RAGDOLL_SHADOW_CLASSES = {
hl2mp_ragdoll = true,
["class C_ClientRagdoll"] = true,
}

hook.Add("CreateClientsideRagdoll", "_ClearCorpse", function(o, r)
if IsValid(r) then
r:DrawShadow(false)
end

if not IsValid(o) or not o:IsNPC() then
return
end

timer.Simple(60, function()
if IsValid(r) then
SafeRemoveEntity(r)
end
end)
end)

hook.Add("OnEntityCreated", "Paradox.DisableRagdollShadows", function(ent)
if not IsValid(ent) then return end

if RAGDOLL_SHADOW_CLASSES[ent:GetClass()] then
ent:DrawShadow(false)
end
end)

hook.Add("PreRender", "_NoRenderLostFocus", function()
if not system.HasFocus() and not system.IsWindowed() then
return true
end
end)

hook.Add("NetworkEntityCreated", "light_optimise", function(ent)
if ent:GetClass() ~= "gmod_light" then
return
end

timer.Simple(0.5, function()
if not IsValid(ent) then return end

function ent:Think()
self:SetNextClientThink(CurTime() + 2)

if not self:GetOn() or LocalPlayer():GetPos():DistToSqr(self:GetPos()) > 300000 then
return true
end

local noworld = self:GetLightWorld()
local dlight = DynamicLight(self:EntIndex(), noworld)

if not dlight then return true end

local c = self:GetColor()
local size = self:GetLightSize()
local brightness = self:GetBrightness()


if not game.SinglePlayer() then
size = math.Clamp(size, 0, 1024)
brightness = math.Clamp(brightness, 0, 6)
end

dlight.Pos = self:GetPos()
dlight.r = c.r
dlight.g = c.g
dlight.b = c.b
dlight.Brightness = brightness
dlight.Decay = 0
dlight.Size = size
dlight.DieTime = CurTime() + 3

dlight.noworld = noworld
dlight.nomodel = self:GetLightModels()

return true
end
end)
end)

function render.SupportsPixelShaders_2_0()
return false
end

function render.SupportsPixelShaders_1_4()
return false
end

function render.SupportsVertexShaders_2_0()
return false
end

hook.Add("PreRender", "optimisation", function()
render.SetShadowsDisabled(true)
end)

hook.Add("InitPostEntity", "optimisation", function()
local commands = {
r_shadowmaxrendered = 0,
mat_shadowstate = 0,
cl_phys_props_enable = 0,
cl_phys_props_max = 0,
props_break_max_pieces = 0,
r_propsmaxdist = 500,
r_drawmodeldecals = 0,
cl_threaded_bone_setup = 1,
cl_threaded_client_leaf_system = 1,
r_threaded_client_shadow_manager = 1,
r_threaded_particles = 1,
r_threaded_renderables = 1,
r_queued_ropes = 1,
studio_queue_mode = 1,
mat_queue_mode = -1,
mat_fastspecular = 1,
r_fastzreject = 1,
cl_showhints = 0,
cl_drawworldtooltips = 0,
gmod_mcore_test = 1,
r_3dsky = 1,
drg_geim_healthbars = 0,
vfire_enable_lights = 0,
pp_sunbeams = 0,
cl_drawspawneffect = 0,
easychat_tick_sound = 1,
r_WaterDrawReflection = 1,
r_WaterDrawRefraction = 1,
r_drawdetailprops = 0,
cl_tfa_fx_rtscopeblur_mode = 0,
cl_tfa_legacy_shells = 0,
cl_tfa_inspection_bokeh = 0,
cl_tfa_fx_impact_enabled = 0,
cl_tfa_fx_impact_ricochet_enabled = 0,
cl_tfa_fx_gasblur = 0,
simple_thirdperson_enabled = 0,
M9KGasEffect = 0,
npchp_showbar = 1,
npchp_shownpcname = 0,
npchp_showfirename = 0,
npchp_showweaponnames = 0,
npchp_showweaponnamesadvanced = 0
}

local detours = {}

for command, value in pairs(commands) do
local cv = GetConVar(command)
detours[command] = cv and cv:GetFloat() or 0
RunConsoleCommand(command, value)
end

timer.Create("optimization_commands", 30, 1, function()
for command, value in pairs(commands) do
RunConsoleCommand(command, value)
end
end)

hook.Add("ShutDown", "optimisation", function()
for command, old_value in pairs(detours) do
RunConsoleCommand(command, old_value)
end
end)

timer.Create("clear_junk", 60, 0, function()
for _, v in ipairs(ents.FindByClass("class C_ClientRagdoll")) do
v:Remove()
end

for _, v in ipairs(ents.FindByClass("class C_PhysPropClientside")) do
if not v.mdi and not v.m_sAccOwner then v:Remove() end
end

RunConsoleCommand("r_cleardecals")
end)

halo.Add = function() end
halo.Render = function() end
hook.Remove("RenderScene", "RenderSuperDoF")
hook.Remove("GUIMousePressed", "SuperDOFMouseDown")
hook.Remove("GUIMouseReleased", "SuperDOFMouseUp")
hook.Remove("PreventScreenClicks", "SuperDOFPreventClicks")
hook.Remove("PostRender", "RenderFrameBlend")
hook.Remove("PostDrawEffects", "RenderWidgets")
hook.Remove("Think", "DOFThink")
hook.Remove("NeedsDepthPass", "NeedsDepthPass_Bokeh")

hook.Remove("InitPostEntity", "optimisation")
end)
