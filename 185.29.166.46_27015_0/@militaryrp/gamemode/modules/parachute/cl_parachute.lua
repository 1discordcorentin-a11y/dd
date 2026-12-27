-- oink.industries
-- lua source: @militaryrp/gamemode/modules/parachute/cl_parachute.lua

local P = ParadoxMRP.Parachute


local STRETCHED = 0.217
local EMERGE = 0.09
local BEHIND = 400


local LINGER = 0.6

P.LowerGroup = 1

local TOGGLE_ABOVE = 4.4
local TOGGLES = {L = "poigneeG", R = "poigneeD"}


local CLOTH = {"npc/combine_soldier/zipline_clothing1.wav", "npc/combine_soldier/zipline_clothing2.wav"}
local OPEN_SOUNDS = {
{at = 0.3, path = CLOTH[1], pitch = 115, volume = 0.6},
{at = 0.52, path = CLOTH[2], pitch = 95, volume = 0.8},
{at = 0.8, path = "physics/body/body_medium_impact_soft7.wav", pitch = 70, volume = 0.8},
{at = 0.85, path = CLOTH[2], pitch = 65, volume = 1},
{at = 1.4, path = CLOTH[1], pitch = 70, volume = 0.8},
{at = 2.3, path = CLOTH[2], pitch = 85, volume = 0.5},
}
local OPEN_SOUND_LATE = 0.3
local WIND_LOOP = "vehicles/fast_windloop1.wav"
local RUMBLE_LOOP = "ambient/wind/wind_rooftop1.wav"

local canopies = {}
local wind, rumble, windPlaying

function P.GetCanopy(ply)
return canopies[ply]
end

local function removeCanopy(ply)
local canopy = canopies[ply]
canopies[ply] = nil

if not IsValid(canopy) then return end
if canopy.mrpWind then canopy.mrpWind:Stop() end

canopy:Remove()
end

local function createCanopy(ply)
local visual = P.Visual()

if not visual then return end

local canopy = ClientsideModel(visual.canopy, RENDERGROUP_OPAQUE)

if not IsValid(canopy) then return end


canopy:SetNoDraw(true)
canopy.mrpVisual = visual
canopies[ply] = canopy
canopy.mrpCue = 1
canopy.mrpNextFlap = CurTime() + 4


if ply ~= LocalPlayer() then
canopy.mrpWind = CreateSound(ply, WIND_LOOP)
canopy.mrpWind:PlayEx(0, 70)
canopy.mrpWind:ChangeVolume(0.2, 2)
end

if visual.animated then
canopy:AddCallback("BuildBonePositions", function(entity)
P.FlexCanopy(entity, entity.mrpOpened or 0)
P.HoldToggles(entity, ply, 1)
end)
end

return canopy
end

local function updateSounds(ply, canopy, open)
local cue = OPEN_SOUNDS[canopy.mrpCue]

if cue and open >= cue.at then
canopy.mrpCue = canopy.mrpCue + 1

if open < cue.at + OPEN_SOUND_LATE then
ply:EmitSound(cue.path, 80, cue.pitch, cue.volume, CHAN_AUTO)
end
end

if CurTime() < canopy.mrpNextFlap then return end

canopy.mrpNextFlap = CurTime() + math.Rand(2, 4)
ply:EmitSound(CLOTH[math.random(#CLOTH)], 70, math.random(70, 90), math.Rand(0.2, 0.35), CHAN_AUTO)
end


function P.Shoulders(ply)
local pos = ply:GetPos()

if ply ~= LocalPlayer() or ply:ShouldDrawLocalPlayer() then
local rig = P.GetRig(ply)

if rig and rig.shoulders then return pos + rig.shoulders, rig, pos end
end

return pos + vector_up * P.Visuals[P.Config.visual].height
end


function P.HoldToggles(canopy, ply, weight)
if not IsValid(ply) or weight <= 0 then return end

local _, rig, pos = P.Shoulders(ply)

if not rig or rig.held <= 0 then return end

for side, name in pairs(TOGGLES) do
local bone = canopy:LookupBone(name)
local matrix = bone and canopy:GetBoneMatrix(bone)

if matrix then
local grip = pos + rig.grips[side]
grip.z = grip.z + TOGGLE_ABOVE
matrix:SetTranslation(LerpVector(rig.held * weight, matrix:GetTranslation(), grip))
canopy:SetBoneMatrix(bone, matrix)
end
end
end


local function openedShare(open)
local C = P.Config

if open < C.stretchTime then
return math.max((open - C.pullTime) / (C.stretchTime - C.pullTime), 0) * STRETCHED
end

return math.min(STRETCHED + (open - C.stretchTime) / C.inflateTime * (1 - STRETCHED), 1)
end

local function updateCanopy(ply, wep)

if (ply.mrpChuteLanded or 0) > wep:GetChuteStateAt() then return end

local canopy = canopies[ply]

if not IsValid(canopy) then canopy = createCanopy(ply) end
if not canopy then return end

local open = P.OpenProgress(wep)
updateSounds(ply, canopy, open)

local visual = canopy.mrpVisual
local opened = openedShare(open)
local scale = visual.scale

if visual.animated then
local sequence = canopy:LookupSequence(opened < 1 and "open" or "idle")

if canopy:GetSequence() ~= sequence then canopy:ResetSequence(sequence) end


scale = scale * Lerp(math.ease.OutCubic(math.Clamp(opened / EMERGE, 0, 1)), 0.2, 1)
canopy:SetCycle(opened < 1 and opened or CurTime() * 0.4 % 1)
canopy:SetPoseParameter("turn", math.Clamp(wep:GetTurnRate() / P.Config.turnRate, -1, 1))
canopy:SetPoseParameter("brake", P.Brake(ply))
else
scale = scale * Lerp(math.ease.OutCubic(opened), 0.25, 1)
end

canopy.mrpHeading = P.SmoothYaw(canopy.mrpHeading or wep:GetHeading(), wep:GetHeading(), wep:GetTurnRate())
P.UpdateSway(ply, wep, canopy, open)
scale = scale * P.CanopyStretch(canopy.mrpSway)
canopy.mrpScale, canopy.mrpOpened = scale, opened
canopy:SetSkin(wep:GetMotif())
canopy:SetModelScale(scale)
end

local function drawCanopy(ply, canopy)
local visual = canopy.mrpVisual
local firstPerson = ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer()

if not canopy.mrpOpened or canopy.mrpOpened <= 0 or ply:GetNoDraw() or (firstPerson and not visual.animated) then return end


if firstPerson and canopy.mrpOpened < EMERGE then return end

local shoulders = P.Shoulders(ply)
local angles = P.CanopyAngles(canopy.mrpSway, canopy.mrpHeading)
canopy:SetPos(shoulders - angles:Up() * (visual.base * canopy.mrpScale))
angles:RotateAroundAxis(angles:Up(), visual.yaw)
canopy:SetAngles(angles)


if (shoulders - EyePos()):Dot(EyeVector()) < -BEHIND then return end

canopy:SetupBones()

if visual.animated then canopy:SetBodygroup(P.LowerGroup, firstPerson and 1 or 0) end

canopy:DrawModel()
end

hook.Add("PostDrawOpaqueRenderables", "ParadoxMRP:ParachuteCanopy", function(depth, skybox, skybox3d)
if depth or skybox or skybox3d then return end

for ply, canopy in pairs(canopies) do
if IsValid(ply) and IsValid(canopy) then drawCanopy(ply, canopy) end
end
end)


function P.TakeCanopy(ply, landedAt)
ply.mrpChuteLanded = landedAt
local canopy = canopies[ply]

if not IsValid(canopy) then return end

local heading, sway = canopy.mrpHeading, canopy.mrpSway
removeCanopy(ply)

if not heading or not sway then return end

return heading + sway.yaw, sway.roll, sway.lean
end


local function updateWind(ply, state)
if state == P.NONE then
if windPlaying then
wind:FadeOut(0.4)
rumble:FadeOut(0.4)
windPlaying = false
end

return
end

if not wind then
wind, rumble = CreateSound(ply, WIND_LOOP), CreateSound(ply, RUMBLE_LOOP)
end

local speed = math.Clamp(ply:GetVelocity():Length() / P.Config.diveSpeed, 0, 1)

if not windPlaying then
wind:PlayEx(0, 90)
rumble:PlayEx(0, 100)
windPlaying = true
end

if state == P.CANOPY then

local turn = math.abs(P.Get(ply):GetTurnRate()) / P.Config.turnRate
wind:ChangeVolume(math.max(0.05 + 0.8 * speed, 0.14 + 0.12 * turn + 0.10 * P.Gust(CurTime())), 0.3)
wind:ChangePitch(82 + 35 * speed + 8 * turn, 0.3)
else

wind:ChangeVolume(0.05 + 0.9 * speed * speed, 0.2)
wind:ChangePitch(80 + 55 * speed, 0.2)
end

rumble:ChangeVolume(0.3 * speed, 0.2)
end

hook.Add("Think", "ParadoxMRP:Parachute", function()
local localPlayer = LocalPlayer()

if not IsValid(localPlayer) then return end

P.CommitSteer(localPlayer, P.Get(localPlayer))

for ply, canopy in pairs(canopies) do
if not IsValid(ply) or ply:IsDormant() or not ply:Alive() then
removeCanopy(ply)
elseif P.State(ply) == P.CANOPY then
canopy.mrpEndAt = nil
else
canopy.mrpEndAt = canopy.mrpEndAt or CurTime() + LINGER

if CurTime() > canopy.mrpEndAt or not ply:OnGround() or ply:InVehicle() then removeCanopy(ply) end
end
end

for _, ply in player.Iterator() do
if not ply:IsDormant() and ply:Alive() then
local state, wep = P.State(ply)

if wep then P.UpdateRig(ply, wep, state) else P.RemoveRig(ply) end
if state == P.CANOPY then updateCanopy(ply, wep) end
else
P.RemoveRig(ply)
end
end

updateWind(localPlayer, localPlayer:Alive() and P.State(localPlayer) or P.NONE)
end)


P.EffectsEnabled = CreateClientConVar("mrp_parachute_effets", "1", true, false, "Tremblement et flou en chute libre", 0, 1)

hook.Add("RenderScreenspaceEffects", "ParadoxMRP:Parachute", function()
if not P.EffectsEnabled:GetBool() then return end

local state, wep = P.State(LocalPlayer())

if state ~= P.FREEFALL then return end

local speed = math.Clamp(-LocalPlayer():GetVelocity().z / P.Config.terminalSpeed, 0, 1)

DrawToyTown(2, ScrH() * speed * (0.08 + 0.12 * math.max(wep:GetDive(), 0)))
end)

