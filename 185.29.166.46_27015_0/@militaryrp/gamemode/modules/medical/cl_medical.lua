-- oink.industries
-- lua source: @militaryrp/gamemode/modules/medical/cl_medical.lua

local MRP, UI = ParadoxMRP, Paradox.UI
local M, HUD, T, R = MRP.Medical, MRP.HUD, MRP.UI, UI.Renderer
local K = HUD.Colors
local shade, fade = T.ThemeSwatch("canvas", 205), T.ThemeSwatch("canvas", 0)
local actions = {
cpr = "MASSAGE CARDIAQUE", bandage = "BANDAGE", kit = "SOINS DE TERRAIN", defib = "RÉANIMATION",
hospital = "SOINS HOSPITALIERS", lift = "RELÈVE DU BLESSÉ",
}
local useHints = {
defib = "E · Déclencher la décharge",
lift = "Appuyez sur E pour le relever",
cpr = "Maintenez MAJ + E · Massage 10 s",
drag = "E · Traîner le corps",
}
local repeated = {
["Arrêt cardio-respiratoire. Un médecin peut tenter une réanimation."] = true,
["Réanimation réussie. Rendez-vous à l’hôpital pour récupérer complètement."] = true,
}

net.Receive("MarnalMedical.Notice", function()
local text = net.ReadString()
if text == "" or repeated[text] then return end
MRP.Notify("Santé", text, "info", 5)
end)

local function remainingLock(ply, now)
local since = ply:GetNW2Float("MarnalMedical.StateSince", now)
return math.ceil(M.Config.RespawnUnlockSeconds - (now - since))
end

local function itemInfo(ply, item, now)
if item.CareKind == "defib" then
local ready = item:GetNW2Float("MarnalMedical.ChargedAt", 0)
if ready == 0 then return nil, nil, "Clic droit · Charger" end
if ready > now then return "CHARGE", math.ceil(ready - now) .. " s" end
return nil, nil, "Visez le torse du patient · E pour réanimer"
end
local hint = "Clic droit · Soi     /     Clic gauche · Blessé"
if item.CareKind ~= "bandage" then return nil, nil, hint end
local stock = M.Bandages(ply)
return "BANDAGES", stock and (stock .. " / " .. M.BandageLimit(ply)) or "—", hint
end

local function suicideHint()
local binds = MRP.Binds
local key = binds and binds.GetKey and binds.GetKey("suicide")
if not key or key <= 0 then return end
return "Maintenir " .. binds.GetKeyName(key) .. " · Mettre fin à ses jours"
end

function M.DrawHUD(ply, sw, sh, S)
local now, state = CurTime(), M.State(ply)
local ending = ply:GetNW2Float("MarnalMedical.ActionEnd", 0)
local label, value, hint, progress, hint2
local suicideEnd = ply:GetNW2Float("MarnalMedical.SuicideEnd", 0)
if suicideEnd > now and state == M.DOWNED then
local start = ply:GetNW2Float("MarnalMedical.SuicideStart", now)
label, value = "METTRE FIN À SES JOURS", math.ceil(suicideEnd - now) .. " s"
progress = math.Clamp((now - start) / math.max(suicideEnd - start, 0.01), 0, 1)
hint = "Relâchez la touche pour annuler"
elseif ending > now then
local start = ply:GetNW2Float("MarnalMedical.ActionStart", now)
label = actions[ply:GetNW2String("MarnalMedical.Action", "")] or "SOINS"
value = math.ceil(ending - now) .. " s"
progress = math.Clamp((now - start) / math.max(ending - start, 0.01), 0, 1)
elseif state == M.DOWNED and ply:GetNW2Float("MarnalMedical.LiftEnd", 0) > now then
local liftEnd = ply:GetNW2Float("MarnalMedical.LiftEnd", 0)
local start = ply:GetNW2Float("MarnalMedical.LiftStart", now)
label, value = "ON VOUS RELÈVE", math.ceil(liftEnd - now) .. " s"
progress = math.Clamp((now - start) / math.max(liftEnd - start, 0.01), 0, 1)
hint = "Ne bougez pas"
elseif state ~= M.ARREST then
local item = ply:GetActiveWeapon()
if M.IsMedicalWeapon(item) then label, value, hint = itemInfo(ply, item, now) end
if state == M.DOWNED then
if now >= ply:GetNW2Float("MarnalMedical.FallUntil", 0) then
hint, hint2 = "Appuyez sur E pour vous appliquer un bandage", suicideHint()
end
else
local use, _, patient = M.UseTarget(ply)
if use == "release" then
label, value, hint = "TRAÎNAGE", "", "E ou R · Lâcher le corps"
elseif use then
hint = useHints[use]
if IsValid(patient) then
local left = patient:GetNW2Float("MarnalMedical.PauseUntil", 0) - now
hint2 = left > 0 and ("Stabilisé · " .. math.ceil(left) .. " s") or "MAJ + E · Massage cardiaque"
end
end
end
end
if state == M.NORMAL and not label and not hint then return end

local deadline = ply:GetNW2Float("MarnalMedical.Deadline", 0)
local arrest = state == M.ARREST
local countdown = arrest or (state == M.DOWNED and deadline > 0)
if not countdown and not label and not hint then return end
if arrest then
local lock = remainingLock(ply, now)
hint = lock > 0 and ("Retour disponible dans " .. lock .. " s") or "Espace · Retour à la base"
end


local accent = HUD.GetTheme(ply).accent

local viewport = math.min(sw / 1920, sh / 1080) * MRP.ClientSettings.State.appearance.scale
local scale = math.max(UI.Options.scale, viewport)
local width, row = math.ceil(352 * scale), 30 * scale
local height = math.ceil(16 * scale + (countdown and row or 0) + (label and row or 0)
+ (hint and 24 * scale or 0) + (hint2 and 20 * scale or 0) + (progress and 9 * scale or 0))
local left, top = math.floor((sw - width) / 2), sh - S(132) - height
local edge = math.ceil(50 * scale)
R.Gradient(left - edge, top, edge, height, 0, fade, shade, false)
R.Rect(left, top, width, height, 0, shade)
R.Gradient(left + width, top, edge, height, 0, shade, fade, false)
local y = top + 8 * scale + row * 0.5
if countdown then
local seconds = math.max(0, math.ceil(deadline - math.max(now, ply:GetNW2Float("MarnalMedical.PauseUntil", 0))))
local timerText = string.format("%d:%02d", math.floor(seconds / 60), seconds % 60)
local tint = (arrest or seconds <= 30) and K.lifeWarn or accent
T.DrawText(arrest and "ARRÊT CARDIAQUE" or "ARRÊT CARDIAQUE DANS", "action", left, y, K.text, 0, 1)
T.DrawText(timerText, "data", left + width, y, tint, 2, 1)
y = y + row
end
if label then
T.DrawText(label, "action", left, y, K.text, 0, 1)
T.DrawText(value, "meta", left + width, y, accent, 2, 1)
y = y + row
end
if hint then T.DrawText(hint, "body", sw * 0.5, y - 3 * scale, K.text, 1, 1) end
if hint2 then T.DrawText(hint2, "meta", sw * 0.5, y + 19 * scale, K.text, 1, 1) end
if progress then T.ProgressBar(left, top + height - math.ceil(11 * scale), width, math.ceil(3 * scale), progress, accent) end
end

local held = false
hook.Add("Think", "ParadoxMRP:MedicalReturn", function()
local down = input.IsKeyDown(KEY_SPACE)
local pressed = down and not held
held = down
if not pressed or gui.IsGameUIVisible() or vgui.CursorVisible() then return end
local ply = LocalPlayer()
if not M.IsArrest(ply) or not ply:Alive() or not ply:GetChar() or remainingLock(ply, CurTime()) > 0 then return end
net.Start("MarnalMedical.Respawn")
net.SendToServer()
end)


local firstPerson = CreateClientConVar("marnal_medical_premiere_personne", "0", true, false, "Vue subjective du blessé", 0, 1)
local mins, maxs = Vector(-4, -4, -4), Vector(4, 4, 4)
local groundOffset, shoulderHeight, bodyOffset = Vector(0, 0, 16), Vector(0, 0, 20), Vector(0, 0, 30)

local arrestFilter = {}
local arrestTrace = {mins = mins, maxs = maxs, filter = arrestFilter, mask = MASK_SOLID}
local downedTrace = {mins = mins, maxs = maxs, mask = MASK_SOLID}

hook.Add("CalcView", "ParadoxMRP:MedicalView", function(ply, _, angles, fov)
local state = M.State(ply)

if state == M.NORMAL or ply ~= LocalPlayer() or not ply:Alive() or not ply:GetChar() then return end

if state == M.ARREST then
local body = ply:GetNW2Entity("MarnalMedical.Corpse")

if not IsValid(body) then return end

local focus = body:WorldSpaceCenter() + bodyOffset
arrestFilter[1], arrestFilter[2] = ply, body
arrestTrace.start, arrestTrace.endpos = focus, focus - angles:Forward() * 100
local trace = util.TraceHull(arrestTrace)

return {origin = trace.HitPos, angles = angles, fov = fov, drawviewer = true}
end

if state ~= M.DOWNED or firstPerson:GetBool() then return end


if ply:LookupSequence("marnal_prone_idle") < 0 then return end

local anchor = ply:GetPos() + groundOffset
local orbit = Angle(math.Clamp(angles.p, -58, 73), angles.y, 0)
downedTrace.start = anchor
downedTrace.endpos = anchor - orbit:Forward() * 82 + orbit:Right() * 25 + shoulderHeight
downedTrace.filter = ply
local trace = util.TraceHull(downedTrace)
local origin = trace.StartSolid and anchor or trace.HitPos

if trace.Hit and not trace.StartSolid then origin = origin + trace.HitNormal end

local view = angles

if origin:DistToSqr(anchor) > 64 then view = (anchor + angles:Forward() * 32 - origin):Angle() end

return {origin = origin, angles = view, fov = fov, drawviewer = true, znear = 2}
end)


local beat = "marnal_medical/heartbeat_single.wav"
local hasBeat = file.Exists("sound/" .. beat, "GAME")
local injury = Material("marnal_medical/damageoverlay.png", "smooth")
local vignette, grain
if file.Exists("shaders/fxc/zb_vignette_ps20b.vcs", "GAME") and file.Exists("shaders/fxc/zb_grain_ps20b.vcs", "GAME") then
vignette = Material("marnal/equipements/medical/zcity_vignette")
grain = Material("marnal/equipements/medical/zcity_pain")
end
local strength, severity, nextBeat = 0, 0, 0
local function stopBeat()
if nextBeat == 0 then return end
EmitSound(beat, vector_origin, -2, CHAN_AUTO, 0, 0, SND_STOP, 60)
nextBeat = 0
end
hook.Add("OnReloaded", "ParadoxMRP:MedicalBeat", stopBeat)

hook.Add("Think", "ParadoxMRP:MedicalEffects", function()
local ply = LocalPlayer()
local down = M.IsDown(ply) and ply:Alive() and ply:GetChar()
if not down and strength == 0 and nextBeat == 0 then return end
strength = math.Approach(strength, down and 1 or 0, FrameTime() / 0.6)
if not down then
stopBeat()
return
end
local now = CurTime()
local first = ply:GetNW2Float("MarnalMedical.StateSince", now)
local last = ply:GetNW2Float("MarnalMedical.Deadline", now)
severity = last > first and math.Clamp((now - first) / (last - first), 0, 1) or 0
if hasBeat and now >= nextBeat then
nextBeat = now + 60 / 88
EmitSound(beat, vector_origin, -2, CHAN_AUTO, 0.55, 0, 0, 60)
end
end)

local transform
hook.Add("HUDPaintBackground", "ParadoxMRP:MedicalInjury", function()
if strength <= 0 or injury:IsError() then return end
transform = transform or Matrix()
local t = CurTime() / 6
local a = UI.Options.reducedMotion and 0 or (math.cos(t) + math.sin(t * 3) + math.sin(t * 2)) / 90
local b = UI.Options.reducedMotion and 0 or (math.sin(t) + math.cos(t * 5) + math.sin(t * 6)) / 90
transform:SetField(1, 1, 1 - a)
transform:SetField(1, 2, a)
transform:SetField(1, 4, -b / 2)
transform:SetField(2, 1, b)
transform:SetField(2, 2, 1 - b)
transform:SetField(2, 4, -a / 2)
injury:SetMatrix("$basetexturetransform", transform)
surface.SetMaterial(injury)
surface.SetDrawColor(255, 255, 255, 85 * strength)
local sw, sh = ScrW(), ScrH()
surface.DrawTexturedRect(-0.7 * sw, -0.7 * sh, 2.4 * sw, 2.4 * sh)
end)

hook.Add("RenderScreenspaceEffects", "ParadoxMRP:MedicalDarkness", function()
if strength <= 0 or not vignette or vignette:IsError() or grain:IsError() then return end
local now = CurTime()
local pain = Lerp(severity, 12, 40) * strength
if not UI.Options.reducedMotion then
pain = pain * (1 + math.ease.InOutSine(math.abs(math.cos(now * 2))) / 2)
end
local shock = Lerp(severity, 1, 5) * strength
vignette:SetFloat("$c2_x", now + 10000)
vignette:SetFloat("$c0_z", pain / 40 + shock / 6)
vignette:SetFloat("$c1_y", pain / 40 + shock / 6)
render.UpdateScreenEffectTexture()
render.SetMaterial(vignette)
render.DrawScreenQuad()
if UI.Options.noise == false or UI.Options.reducedMotion then return end
grain:SetFloat("$c2_x", now + 10000)
grain:SetFloat("$c0_y", 0.3)
grain:SetFloat("$c0_z", 1)
grain:SetFloat("$c1_x", pain / 90)
grain:SetFloat("$c1_y", pain / 90)
render.UpdateScreenEffectTexture()
render.SetMaterial(grain)
render.DrawScreenQuad()
end)



hook.Add("PlayerBindPress", "ParadoxMRP:MedicalSelfBandage", function(ply, bind, pressed)
if not pressed or not string.find(bind, "+use", 1, true) or ply ~= LocalPlayer() then return end
if not M.IsDown(ply) or M.IsBusy(ply) or not ply:Alive() then return end
net.Start("MarnalMedical.SelfBandage")
net.SendToServer()
end)



local suicideHeld = false
hook.Add("Think", "ParadoxMRP:MedicalSuicide", function()
local ply = LocalPlayer()
if not suicideHeld and not M.IsDown(ply) then return end
local binds = MRP.Binds
local key = binds and binds.GetKey and binds.GetKey("suicide")
local down = key and key > 0 and M.IsDown(ply) and ply:Alive() and input.IsKeyDown(key)
and binds.CanTriggerShortcut() and not gui.IsGameUIVisible() and not vgui.CursorVisible() or false
if down == suicideHeld then return end
suicideHeld = down
net.Start("MarnalMedical.Suicide")
net.WriteBool(down)
net.SendToServer()
end)





local BONE_NAMES = {
pelvis = "ValveBiped.Bip01_Pelvis", lThigh = "ValveBiped.Bip01_L_Thigh", rThigh = "ValveBiped.Bip01_R_Thigh",
rUpper = "ValveBiped.Bip01_R_UpperArm", rFore = "ValveBiped.Bip01_R_Forearm", rHand = "ValveBiped.Bip01_R_Hand",
lUpper = "ValveBiped.Bip01_L_UpperArm", lFore = "ValveBiped.Bip01_L_Forearm", lHand = "ValveBiped.Bip01_L_Hand",
torso = "ValveBiped.Bip01_Spine", head = "ValveBiped.Bip01_Head1", neck = "ValveBiped.Bip01_Neck1", spine4 = "ValveBiped.Bip01_Spine4",
}
local subtrees, muzzles = {}, {}
local VEST_HANDLE = Vector(13.2, -1.1, 30.7)
local DEFAULT_MUZZLE = {pos = Vector(9, 0, 3), dir = Vector(1, 0, 0), up = Vector(0, 0, 1)}

local function boneIds(ent)
local ids = ent.mrpPoseBones
if ids and ids.model == ent:GetModel() then return ids end
ids = {model = ent:GetModel()}
for key, name in pairs(BONE_NAMES) do ids[key] = ent:LookupBone(name) end
ent.mrpPoseBones = ids
return ids
end

local function subtree(ent, root)
local key = ent:GetModel() .. "#" .. root
local list = subtrees[key]
if list then return list end
list = {}
local stack = {root}
while #stack > 0 do
local bone = table.remove(stack)
list[#list + 1] = bone
for _, child in ipairs(ent:GetChildBones(bone)) do stack[#stack + 1] = child end
end
subtrees[key] = list
return list
end

local function turn(from, to, weight)
local a, b = from:GetNormalized(), to:GetNormalized()
local axis = a:Cross(b)
local s = axis:Length()
if s < 1e-4 then return end
axis:Mul(1 / s)
local rotation = Angle(0, 0, 0)
rotation:RotateAroundAxis(axis, math.deg(math.atan2(s, a:Dot(b))) * weight)
return rotation
end

local function rotateSubtree(ent, root, pivot, rotation)
for _, bone in ipairs(subtree(ent, root)) do
local matrix = ent:GetBoneMatrix(bone)
if matrix then
local offset = matrix:GetTranslation() - pivot
offset:Rotate(rotation)
local _, angles = LocalToWorld(vector_origin, matrix:GetAngles(), vector_origin, rotation)
matrix:SetTranslation(pivot + offset)
matrix:SetAngles(angles)
ent:SetBoneMatrix(bone, matrix)
end
end
end

local function bonePos(ent, id)
local matrix = id and ent:GetBoneMatrix(id)
return matrix and matrix:GetTranslation()
end

local function localToWorldDir(dir, angles)
return (LocalToWorld(dir, angle_zero, vector_origin, angles))
end


local function armIK(ent, upper, fore, hand, target, pole)
local shoulder, elbow, wrist = bonePos(ent, upper), bonePos(ent, fore), bonePos(ent, hand)
if not (shoulder and elbow and wrist) then return false end
local upperLength, foreLength = elbow:Distance(shoulder), wrist:Distance(elbow)
local toTarget = target - shoulder
local distance = math.Clamp(toTarget:Length(), 0.5, upperLength + foreLength - 0.2)
local direction = toTarget:GetNormalized()
local along = (upperLength ^ 2 - foreLength ^ 2 + distance ^ 2) / (2 * distance)
local height = math.sqrt(math.max(upperLength ^ 2 - along ^ 2, 0))
local bend = pole - shoulder
bend = bend - direction * bend:Dot(direction)
if bend:LengthSqr() < 1e-4 then return false end
bend:Normalize()
local first = turn(elbow - shoulder, direction * along + bend * height, 1)
if first then rotateSubtree(ent, upper, shoulder, first) end
elbow, wrist = bonePos(ent, fore), bonePos(ent, hand)
local second = turn(wrist - elbow, shoulder + direction * distance - elbow, 1)
if second then rotateSubtree(ent, fore, elbow, second) end
return true
end

local function poseWeight(ent, key, active, seconds)
local now = CurTime()
if not active then
ent[key] = nil
return 0
end
ent[key] = ent[key] or now
return math.ease.InOutSine(math.Clamp((now - ent[key]) / seconds, 0, 1))
end


hook.Add("PreRender", "ParadoxMRP:VestPose", function()
for _, p in player.Iterator() do
local body = p:GetNW2Entity("MarnalMedical.DragBody")
if IsValid(body) and not body:IsDormant() and body:GetNW2Bool("MarnalMedical.AnimatedCorpse") then
local t = body:GetNW2Float("MarnalMedical.LiftTime", 0)
local w = math.Clamp((CurTime()-t)*2,0,1)
body:SetPoseParameter("marnal_drag_lift",w*w*(3-2*w))
body:InvalidateBoneCache()
end
end
end)

local function dragPose(ent, ids)
local body = ent:GetNW2Entity("MarnalMedical.DragBody")
local weight = poseWeight(ent, "mrpDragPoseSince", IsValid(body) and not body:IsDormant(), 0.3)
if weight <= 0 then return end

local grip = body:GetNW2Bool("MarnalMedical.AnimatedCorpse") and body:LocalToWorld(VEST_HANDLE)
if not grip then
if body.mrpPoseFrame ~= FrameNumber() then
body.mrpPoseFrame = FrameNumber()
body:SetupBones()
end
grip = bonePos(body, body:LookupBone(BONE_NAMES.spine4) or body:LookupBone("ValveBiped.Bip01_Spine2"))
end
local right, left = bonePos(ent, ids.rUpper), bonePos(ent, ids.lUpper)
if not (grip and right and left) then return end
local pivot = bonePos(ent, ids.torso)
local f = Angle(0, ent:EyeAngles().y, 0)
local forward, side = f:Forward(), f:Right()
local hips = bonePos(ent, ids.pelvis)
local l, r = bonePos(ent, ids.lThigh), bonePos(ent, ids.rThigh)
if hips and l and r then
local span = r - l
span.z = 0
local yaw = turn(span, side, weight)
if yaw then rotateSubtree(ent, ids.pelvis, hips, yaw) end
pivot = bonePos(ent, ids.torso)
right, left = bonePos(ent, ids.rUpper), bonePos(ent, ids.lUpper)
end
if pivot then
local lean = math.Clamp(0.57 + (31 - (grip.z - ent:GetPos().z)) * 0.070, 0.42, 1.65)
local axis = (vector_up + forward * lean):GetNormalized()
local rot = turn((right + left) * 0.5 - pivot, axis, weight)
if rot then rotateSubtree(ent, ids.torso, pivot, rot) end
local span = bonePos(ent, ids.rUpper) - bonePos(ent, ids.lUpper)
span = span - axis * span:Dot(axis)
local twist = turn(span, side, weight)
if twist then rotateSubtree(ent, ids.torso, pivot, twist) end
end
for _, arm in ipairs({{ids.lUpper, ids.lFore, ids.lHand, -1}, {ids.rUpper, ids.rFore, ids.rHand, 1}}) do
local wrist = bonePos(ent, arm[3])
if wrist then
local target = grip + side * (6 * arm[4]) + vector_up * 2 + forward * 0.8
armIK(ent, arm[1], arm[2], arm[3], LerpVector(weight, wrist, target),
target + side * (12 * arm[4]) - forward * 7 - vector_up * 8)
end
end
end





local function matrixAngles(angles)
local matrix = Matrix()
matrix:SetAngles(angles)
return matrix
end

local function handGoalAngles(muzzle, into, up)
local gunLocal = muzzle.dir:AngleEx(muzzle.up)
local _, handInGun = WorldToLocal(vector_origin, angle_zero, vector_origin, gunLocal)
local target = into:AngleEx(up)
local _, angles = LocalToWorld(vector_origin, handInGun, vector_origin, target)
return angles
end

local function templeFrame(ent, ids, weight)
local head, neck = bonePos(ent, ids.head), bonePos(ent, ids.neck)
local right, left = bonePos(ent, ids.rUpper), bonePos(ent, ids.lUpper)
if not (head and neck and right and left) then return end
local up, side = (head - neck):GetNormalized(), (right - left):GetNormalized()
local tilt = turn(up, up + side * 0.3, weight)
if tilt then rotateSubtree(ent, ids.head, neck, tilt) end
local matrix = ent:GetBoneMatrix(ids.head)
if not matrix then return end
head = matrix:GetTranslation()
up = (head - neck):GetNormalized()
side = (side - up * side:Dot(up)):GetNormalized()
local forward = up:Cross(side)
local center = head + up * 3.5 + forward * 1.5
return center, side, up, forward
end

local function templePose(ent, ids)
local active = ent:GetNW2Float("MarnalMedical.SuicideEnd", 0) > CurTime()
local weight = poseWeight(ent, "mrpTemplePoseSince", active, M.Config.SuicideRaiseSeconds)
if weight <= 0 or not ids.head or not ids.neck then return end

if M.HasTempleSequence(ent) then return end
local center, side, up, forward = templeFrame(ent, ids, weight)
if not center then return end
local temple = center + side * 4.6
local into = -side
local weapon = ent:GetActiveWeapon()
local muzzle = IsValid(weapon) and muzzles[weapon:GetClass()] or DEFAULT_MUZZLE
local wanted = handGoalAngles(muzzle, into, up)

local wristGoal = temple + side * 1.5 - localToWorldDir(muzzle.pos, wanted)
local hand = ent:GetBoneMatrix(ids.rHand)
if not hand then return end
armIK(ent, ids.rUpper, ids.rFore, ids.rHand, LerpVector(weight, hand:GetTranslation(), wristGoal),
wristGoal + side * 14 - up * 5 - forward * 3)
hand = ent:GetBoneMatrix(ids.rHand)
if not hand then return end
local delta = matrixAngles(wanted) * matrixAngles(hand:GetAngles()):GetInverseTR()
local rotation = LerpAngle(weight, angle_zero, delta:GetAngles())
rotateSubtree(ent, ids.rHand, hand:GetTranslation(), rotation)
ent.mrpTempleDebug = {into = into, up = up, wanted = wanted}
end

local function posePlayer(ent)
if ent:IsDormant() then return end
local ids = boneIds(ent)
if not (ids.rUpper and ids.rFore and ids.rHand and ids.lUpper and ids.lFore and ids.lHand) then return end
dragPose(ent, ids)
templePose(ent, ids)
end

local nextScan = 0
hook.Add("Think", "ParadoxMRP:MedicalTemplePose", function()
if CurTime() < nextScan then return end
nextScan = CurTime() + 0.1
for _, ply in player.Iterator() do
local posed = M.IsDragging(ply) or ply:GetNW2Float("MarnalMedical.SuicideEnd", 0) > CurTime()
if not ply.mrpPoseCallback and posed then
ply.mrpPoseCallback = ply:AddCallback("BuildBonePositions", posePlayer)
end
end
end)


hook.Add("PostPlayerDraw", "ParadoxMRP:MedicalTempleMuzzle", function(ply)
if ply:GetNW2Float("MarnalMedical.SuicideEnd", 0) <= CurTime() then return end
local weapon, ids = ply:GetActiveWeapon(), boneIds(ply)
local hand = IsValid(weapon) and ids.rHand and ply:GetBoneMatrix(ids.rHand)
if not hand then return end
local id = weapon:LookupAttachment("muzzle")
if id <= 0 then id = weapon:LookupAttachment("muzzle_flash") end
if id <= 0 then id = 1 end
local attachment = weapon:GetAttachment(id)
if not attachment then return end
local pos, angles = WorldToLocal(attachment.Pos, attachment.Ang, hand:GetTranslation(), hand:GetAngles())
if pos:LengthSqr() > 40 ^ 2 or pos:LengthSqr() < 1 then return end

local dir = angles:Forward()
if dir:Dot(pos:GetNormalized()) < 0.3 then dir = pos:GetNormalized() end

local up = pos - dir * pos:Dot(dir)
if up:LengthSqr() < 0.25 then up = angles:Up() - dir * angles:Up():Dot(dir) end
if up:LengthSqr() < 1e-4 then return end
up:Normalize()
muzzles[weapon:GetClass()] = {pos = pos, dir = dir, up = up}
end)


local function templeProgress(ply)
local start = ply:GetNW2Float("MarnalMedical.SuicideStart", 0)
if start <= 0 or ply:GetNW2Float("MarnalMedical.SuicideEnd", 0) <= CurTime() then return 0 end
return math.ease.InOutSine(math.Clamp((CurTime() - start) / M.Config.SuicideRaiseSeconds, 0, 1))
end

hook.Add("CalcViewModelView", "ParadoxMRP:MedicalTemple", function(_, _, _, _, pos, ang)
local w = templeProgress(LocalPlayer())
if w <= 0 then return end


local angles = Angle(ang)
angles:RotateAroundAxis(ang:Up(), 90 * w)
local origin = pos + ang:Right() * (20 * w) + ang:Forward() * (1 * w) + ang:Up() * (2 * w)
return origin, angles
end)


