-- oink.industries
-- lua source: @militaryrp/gamemode/modules/detention/sh_detention.lua
ParadoxMRP.Detention = ParadoxMRP.Detention or {}

local Detention = ParadoxMRP.Detention

Detention.Config = {
interactRange = 130,
bailRange = 150,
knockoutDuration = 12,
knockoutCooldown = 45,
escapeClicksNeeded = 18,
defaultJailSeconds = 300,
maxJailSeconds = 1800,
surrenderEnabled = false,
}

function Detention.IsCuffed(ply)
return IsValid(ply) and ply:GetNWString("ParadoxMRP:CuffType", "") ~= ""
end

function Detention.GetCuffType(ply)
return IsValid(ply) and ply:GetNWString("ParadoxMRP:CuffType", "") or ""
end

function Detention.IsBlindfolded(ply)
return IsValid(ply) and ply:GetNWBool("ParadoxMRP:Blindfolded", false)
end

function Detention.IsGagged(ply)
return IsValid(ply) and ply:GetNWBool("ParadoxMRP:Gagged", false)
end

function Detention.IsSurrendering(ply)
if not Detention.Config.surrenderEnabled then return false end

return IsValid(ply) and ply:GetNWBool("ParadoxMRP:Surrender", false)
end

function Detention.IsKnockedOut(ply)
return IsValid(ply) and ply:GetNWFloat("ParadoxMRP:KnockedUntil", 0) > CurTime()
end

function Detention.IsJailed(ply)
return IsValid(ply) and ply:GetNWFloat("ParadoxMRP:JailedUntil", 0) > CurTime()
end

function Detention.IsIncapacitated(ply)
return Detention.IsCuffed(ply) or Detention.IsJailed(ply) or Detention.IsKnockedOut(ply)
end

