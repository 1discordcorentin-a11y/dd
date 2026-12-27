-- oink.industries
-- lua source: @militaryrp/gamemode/modules/identity/sh_identity.lua
ParadoxMRP.Identity = ParadoxMRP.Identity or {}

local Identity = ParadoxMRP.Identity

Identity.Config = {
strangerName = "Inconnu",
introduceRange = 120,
drawDistance = 420,
requestTimeout = 15,
forcedInspectHoldTime = 3.5,
forcedInspectDuration = 300,
sameFactionAutoRecognize = true,
nlrWipeOnDeath = false,
}


Identity.RevealLevel = {
NONE = 0,
FIRST_NAME = 1,
FULL_NAME = 2,
RANK_REGIMENT = 3,
FULL = 4,
}

Identity.HealthStates = {
{ ratio = 0.10, label = "À L'AGONIE", color = Color(237, 92, 84) },
{ ratio = 0.25, label = "MOURANT", color = Color(237, 118, 92) },
{ ratio = 0.40, label = "CRITIQUE", color = Color(237, 143, 104) },
{ ratio = 0.60, label = "GRAVEMENT BLESSÉ", color = Color(231, 176, 110) },
{ ratio = 0.80, label = "BLESSÉ", color = Color(231, 197, 114) },
{ ratio = 0.96, label = "ÉGRATIGNÉ", color = Color(186, 212, 150) },
}


Identity._permanent = Identity._permanent or {}
Identity._temporary = Identity._temporary or {}

function Identity.GetHealthState(ply)
local maxHP = math.max(1, ply:GetMaxHealth())
local ratio = ply:Health() / maxHP
if ratio >= 0.96 then return nil end
for _, state in ipairs(Identity.HealthStates) do
if ratio <= state.ratio then
return state
end
end
return nil
end

function Identity.CanInspect(ply)
if not IsValid(ply) then return false end
local job = Paradox.JobsByTeam[ply:Team()]
if job and job.canInspectIdentity == true then return true end
if ParadoxMRP.Access and ParadoxMRP.Access.HasPrivilege(ply, "paradoxmrp.identity_inspect") then
return true
end
if Paragon and Paragon.Can and Paragon.Can(ply, "identity_seeall") then
return true
end
return ply:IsAdmin()
end

function Identity.GetRevealLevel(viewer, subject)
if not IsValid(viewer) or not IsValid(subject) then return 0 end
if viewer == subject then return Identity.RevealLevel.FULL end
if viewer:GetNWBool("ParadoxMRP:IdentityAdminMode", false) then return Identity.RevealLevel.FULL end

local viewerChar = viewer:GetChar()
local subjectChar = subject:GetChar()
if not viewerChar or not subjectChar then return 0 end

if Identity.Config.sameFactionAutoRecognize
and viewerChar:GetFaction() ~= ""
and viewerChar:GetFaction() == subjectChar:GetFaction() then
return Identity.RevealLevel.FULL
end

local viewerID = viewer:GetCharID()
local subjectID = subject:GetCharID()
if viewerID <= 0 or subjectID <= 0 then return 0 end

local level = 0
local perm = Identity._permanent[viewerID]
if perm and perm[subjectID] then
local v = perm[subjectID]
level = isnumber(v) and v or Identity.RevealLevel.FULL
end

local temp = Identity._temporary[viewerID]
local tempEntry = temp and temp[subjectID]
if tempEntry then
local exp = istable(tempEntry) and tempEntry.expiresAt or tempEntry
local tempLevel = istable(tempEntry) and tempEntry.level or Identity.RevealLevel.FULL
if exp > CurTime() and tempLevel > level then
level = tempLevel
end
end

return level
end

function Identity.Knows(viewer, subject)
return Identity.GetRevealLevel(viewer, subject) >= Identity.RevealLevel.FULL_NAME
end

function Identity.GetDisplayName(subject, viewer, omitGrade)
if not IsValid(subject) then return Identity.Config.strangerName end
local character = subject:GetChar()
if not character then return Identity.Config.strangerName end

local resolvedViewer = viewer or (CLIENT and LocalPlayer() or nil)
local level = resolvedViewer and Identity.GetRevealLevel(resolvedViewer, subject) or 0
if level <= 0 then
return Identity.Config.strangerName
end

if level == Identity.RevealLevel.RANK_REGIMENT then
local regiment = ParadoxMRP.JobRegiments[character:GetRegimentID()]
local rank = ParadoxMRP.Ranks and ParadoxMRP.Ranks.GetPlayerRank(subject)
local prefix = rank and rank.short or ""
local reg = regiment and regiment.short or ""
local tag = string.Trim(prefix .. " " .. reg)
return tag ~= "" and tag or Identity.Config.strangerName
end

local rawName = character:GetName()

if not rawName or rawName == "" then return Identity.Config.strangerName end

if level == Identity.RevealLevel.FIRST_NAME then
return string.match(rawName, "^(%S+)") or rawName
end

local displayName = ParadoxMRP.GetCharacterDisplayName(character)

if level == Identity.RevealLevel.FULL_NAME then
return displayName
end

if not omitGrade and ParadoxMRP.Ranks and ParadoxMRP.Ranks.FormatCharacterName then
return ParadoxMRP.Ranks.FormatCharacterName(subject)
end

return displayName
end

