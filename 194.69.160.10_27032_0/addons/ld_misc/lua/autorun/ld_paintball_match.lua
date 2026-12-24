-- oink.industries
-- lua source: addons/ld_misc/lua/autorun/ld_paintball_match.lua
LD_Paintball = LD_Paintball or {}

-- Etat partage de neutralisation (Player) ; retourne boolean.
function LD_Paintball.IsNeutralized(ply)
    if not IsValid(ply) then return false end
    local expires = ply:GetNW2Float("LD_PaintballProtectedUntil", 0)
    return expires > 0 and expires > CurTime()
end

-- Duree configuree, repliquee aux clients (aucun parametre) ; retourne number.
function LD_Paintball.GetProtectionDuration()
    local cvar = GetConVar("ld_paintball_protection_duration")
    return cvar and cvar:GetFloat() or 5
end

-- Retire les commandes de tir pendant la neutralisation, meme apres changement d'arme.
hook.Add("StartCommand", "LD_PaintballNeutralizedInput", function(ply, command)
    if not LD_Paintball.IsNeutralized(ply) then return end
    command:RemoveKey(IN_ATTACK)
    command:RemoveKey(IN_ATTACK2)
end)

if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("ld_paintball/cl_match.lua")
    include("ld_paintball/sv_match.lua")
else
    include("ld_paintball/cl_match.lua")
end

