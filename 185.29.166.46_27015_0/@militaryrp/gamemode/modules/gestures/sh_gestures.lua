-- oink.industries
-- lua source: @militaryrp/gamemode/modules/gestures/sh_gestures.lua

ParadoxMRP.Gestures = ParadoxMRP.Gestures or {}

local Gestures = ParadoxMRP.Gestures

Gestures.NONE = 0
Gestures.ATTENTION = 1
Gestures.SALUTE_FR = 2
Gestures.AT_EASE = 3
Gestures.MAX_ID = 3

Gestures.Order = {
Gestures.ATTENTION,
Gestures.SALUTE_FR,
Gestures.AT_EASE,
}

Gestures.List = {
[Gestures.ATTENTION] = {
id = Gestures.ATTENTION,
key = "ATTENTION",
label = "Garde-à-vous",
upper = "GARDE-À-VOUS",
short = "GARDE-À-VOUS",
},
[Gestures.SALUTE_FR] = {
id = Gestures.SALUTE_FR,
key = "SALUTE_FR",
label = "Salut militaire",
upper = "SALUT MILITAIRE",
short = "SALUT",
},
[Gestures.AT_EASE] = {
id = Gestures.AT_EASE,
key = "AT_EASE",
label = "Repos",
upper = "REPOS",
short = "REPOS",
},
}

Gestures.NET_REQUEST = "ParadoxMRP:GestureRequest"
Gestures.NET_SYNC = "ParadoxMRP:GestureSync"

Gestures.SyncAction = {
SNAPSHOT = 1,
UPDATE = 2,
DENY = 3,
}

Gestures.SyncActionBits = 2
Gestures.SyncCountBits = 8
Gestures.UserIDBits = 32
Gestures.PoseBits = 2

Gestures.HANDS_CLASS = "mrp_hands"
Gestures.REQUEST_COOLDOWN = 0.2
Gestures.MOVE_CANCEL_SPEED_SQR = 25

Gestures._activeByPly = Gestures._activeByPly or {}

function Gestures.IsValidPose(poseID)
return isnumber(poseID)
and poseID >= Gestures.NONE
and poseID <= Gestures.MAX_ID
and math.floor(poseID) == poseID
end

function Gestures.GetPose(ply)
if not IsValid(ply) then return Gestures.NONE end

return Gestures._activeByPly[ply] or Gestures.NONE
end

function Gestures.HasHandsEquipped(ply)
if not IsValid(ply) then return false end

local activeWeapon = ply:GetActiveWeapon()

return IsValid(activeWeapon) and activeWeapon:GetClass() == Gestures.HANDS_CLASS
end

function Gestures.CanHoldPose(ply)
if not IsValid(ply) or not ply:Alive() or ply:InVehicle() then return false end

if ply:GetMoveType() ~= MOVETYPE_WALK or not ply:OnGround() or ply:Crouching() then return false end

if ply:WaterLevel() >= 2 then return false end

if ply.GetObserverMode and ply:GetObserverMode() ~= OBS_MODE_NONE then return false end

if SERVER then
if ply.InChar and not ply:InChar() then return false end
else
if ply.GetChar and ply:GetChar() == nil then return false end
end

if not Gestures.HasHandsEquipped(ply) then return false end

local detention = ParadoxMRP.Detention

if detention then
if detention.IsCuffed and detention.IsCuffed(ply) then return false end

if detention.IsJailed and detention.IsJailed(ply) then return false end

if detention.IsKnockedOut and detention.IsKnockedOut(ply) then return false end

if detention.IsSurrendering and detention.IsSurrendering(ply) then return false end
end

local medical = ParadoxMRP.Medical

if medical then
if medical.State and medical.State(ply) ~= medical.NORMAL then return false end

if medical.IsBusy and medical.IsBusy(ply) then return false end
end

if ply:GetNW2Bool("ParadoxMRP:RadioTx") then return false end

local radio = ParadoxMRP.Radio

if radio and radio.InHand and radio.InHand(ply) then return false end

return true
end

