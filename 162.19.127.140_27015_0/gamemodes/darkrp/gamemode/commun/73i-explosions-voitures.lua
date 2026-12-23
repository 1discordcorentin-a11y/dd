-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/73i-explosions-voitures.lua














KAVEN.ExplosionsVoitures = KAVEN.ExplosionsVoitures or {}
local XV = KAVEN.ExplosionsVoitures


XV.NIVEAU = { explosion = 85, embrasement = 75 }
XV.VOLUME = { explosion = 0.55, embrasement = 0.6 }



if SERVER then
	local SONS = {
		["ambient/explosions/explode_1.wav"] = "explosion",
		["ambient/fire/ignite.wav"] = "embrasement",
	}

	local function vehicule(ent)
		if not IsValid(ent) then return false end
		if SVMOD and SVMOD.IsVehicle then
			local ok, oui = pcall(SVMOD.IsVehicle, SVMOD, ent)
			if ok and oui then return true end
		end
		return ent:IsVehicle()
	end




	hook.Add("EntityEmitSound", "kaven_explosions_voitures", function(d)
		local quoi = SONS[d.SoundName]
		if not quoi or not XV.NIVEAU or not vehicule(d.Entity) then return end
		d.SoundLevel = math.min(d.SoundLevel or 100, XV.NIVEAU[quoi])
		d.Volume = math.min(d.Volume or 1, XV.VOLUME[quoi])
		return true
	end)
	return
end



local AUTRES = { "ambient/explosions/explode_3.wav", "ambient/explosions/explode_8.wav", "ambient/explosions/explode_5.wav" }
local HAUTEUR = { 100, 140, 100 }


function XV.Simfphys()
	if XV.SimfphysFait or not XV.NIVEAU then return end
	local t = effects.Create("simfphys_explosion")
	if not (t and isfunction(t.Explosion)) then return end
	XV.SimfphysFait = true
	t.Init = function(self, data)
		local pos = data:GetOrigin()
		self:Explosion(pos)
		local i = math.random(1, 3)
		sound.Play(AUTRES[i], pos, XV.NIVEAU.explosion, HAUTEUR[i], XV.VOLUME.explosion)
	end
	effects.Register(t, "simfphys_explosion")
end



XV.Simfphys()
hook.Add("InitPostEntity", "kaven_explosions_voitures", function() XV.Simfphys() end)

