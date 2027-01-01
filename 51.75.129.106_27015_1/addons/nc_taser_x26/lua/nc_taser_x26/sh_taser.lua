-- oink.industries
-- lua source: addons/nc_taser_x26/lua/nc_taser_x26/sh_taser.lua
local CONFIG = NcTaser.Config

-- Valeur d'os des sondes : SUR_MONDE = position dans le monde, SUR_ENTITE = repère de l'entité, >= 0 = os
NcTaser.SUR_MONDE = -2
NcTaser.SUR_ENTITE = -1

game.AddAmmoType({
	name = "nc_taser_cartouche",
	dmgtype = DMG_SHOCK,
	maxcarry = CONFIG.CartouchesMax,
})

if CLIENT then
	language.Add("nc_taser_cartouche_ammo", "Cartouches Taser")
end

sound.Add({name = "NcTaser.Tir", channel = CHAN_WEAPON, volume = 1, level = 85, sound = "nc_taser/tir.wav"})
sound.Add({name = "NcTaser.Cycle", channel = CHAN_WEAPON, volume = 1, level = 80, sound = "nc_taser/cycle.wav"})
sound.Add({name = "NcTaser.Arc", channel = CHAN_WEAPON, volume = 1, level = 85, sound = "nc_taser/arc.wav"})
sound.Add({name = "NcTaser.Surete", channel = CHAN_ITEM, volume = 0.8, level = 60, sound = "nc_taser/surete.wav"})
sound.Add({name = "NcTaser.Cartouche", channel = CHAN_ITEM, volume = 0.9, level = 65, sound = "nc_taser/cartouche.wav"})
sound.Add({name = "NcTaser.Vide", channel = CHAN_ITEM, volume = 0.6, level = 60, sound = "weapons/pistol/pistol_empty.wav"})

function NcTaser.EstNeutralise(ply)
	return ply:GetNWFloat("nc_taser_fin", 0) > CurTime()
end

-- Corps à l'écran : le ragdoll pendant la neutralisation, sinon l'entité elle-même
function NcTaser.Corps(ent)
	local ragdoll = ent:GetNWEntity("nc_taser_ragdoll")
	if IsValid(ragdoll) then return ragdoll end

	return ent
end

function NcTaser.PositionSonde(ent, os, pos)
	if os == NcTaser.SUR_MONDE then return pos end
	if not IsValid(ent) then return end
	local corps = NcTaser.Corps(ent)
	if os == NcTaser.SUR_ENTITE then return corps:LocalToWorld(pos) end
	local matrice = corps:GetBoneMatrix(os)
	if not matrice then return corps:LocalToWorld(pos) end

	return LocalToWorld(pos, angle_zero, matrice:GetTranslation(), matrice:GetAngles())
end

hook.Add("StartCommand", "nc/taser-x26/bloquer-neutralise", function(ply, cmd)
	if not NcTaser.EstNeutralise(ply) then return end
	cmd:ClearMovement()
	cmd:ClearButtons()
end)

hook.Add("PlayerSwitchWeapon", "nc/taser-x26/bloquer-neutralise", function(ply)
	if NcTaser.EstNeutralise(ply) then return true end
end)

-- Le corps au sol ne se prend pas au physgun / gravity gun et ne se modifie pas à l'outil
local function corpsProtege(_, ent)
	if IsValid(ent) and ent:GetNWBool("nc_taser_corps") then return false end
end

hook.Add("PhysgunPickup", "nc/taser-x26/proteger-corps", corpsProtege)
hook.Add("GravGunPickupAllowed", "nc/taser-x26/proteger-corps", corpsProtege)
hook.Add("GravGunPunt", "nc/taser-x26/proteger-corps", corpsProtege)
hook.Add("CanProperty", "nc/taser-x26/proteger-corps", function(_, _, ent) return corpsProtege(nil, ent) end)
hook.Add("CanTool", "nc/taser-x26/proteger-corps", function(_, tr) return corpsProtege(nil, tr.Entity) end)

hook.Add("SetupMove", "nc/taser-x26/ralentir-contact", function(ply, mv)
	if ply:GetNWFloat("nc_taser_douleur", 0) <= CurTime() then return end
	mv:SetMaxClientSpeed(mv:GetMaxClientSpeed() * CONFIG.ContactVitesse)
end)

