-- oink.industries
-- lua source: addons/aeris-main/lua/sam/modules/aeris-weather.lua
if SAM_LOADED then return end

local command = sam.command

local function BiomeList()
	return table.concat(table.GetKeys(Aeris.Weather.Config.Biomes), ", ")
end

command.set_category("Aeris")

command.new("meteo")
	:SetPermission("meteo", "superadmin")

	:AddArg("text", {
		hint = "type",
		check = function(sType)
			return Aeris.Weather.Config.Types[sType] ~= nil
		end
	})
	:AddArg("text", {
		hint = "biome",
		optional = true,
		default = "ici",
		check = function(sBiome)
			return sBiome == "ici" or Aeris.Weather.Config.Biomes[sBiome] ~= nil
		end
	})
	:AddArg("number", {
		hint = "minutes (0 = permanent)",
		optional = true,
		default = 20,
		min = 0,
		max = 1440,
		round = true
	})

	:Help("Force un évènement météo : clair, nuageux, bruine, pluie, orage, neige, blizzard, brouillard.")

	:OnExecute(function(ply, sType, sBiome, iMinutes)
		if sBiome == "ici" then
			if sam.isconsole(ply) then return print("Précise un biome : " .. BiomeList()) end

			sBiome = Aeris.Weather.GetBiome(ply:EyePos())
		end

		Aeris.Weather.Set(sBiome, sType, iMinutes * 60)

		sam.player.send_message(nil, "{A} a forcé la météo {V} ({V_2}).", {
			A = ply, V = sType, V_2 = sBiome
		})
	end)
:End()

command.new("meteoreset")
	:SetPermission("meteoreset", "superadmin")

	:Help("Relance la rotation des évènements météo (nouvel ordre aléatoire).")

	:OnExecute(function(ply)
		Aeris.Weather.Reset()

		sam.player.send_message(nil, "{A} a relancé la rotation météo.", {A = ply})
	end)
:End()

command.new("heure")
	:SetPermission("heure", "superadmin")

	:AddArg("number", {
		hint = "heure (0-24)",
		min = 0,
		max = 24
	})

	:Help("Règle l'heure du cycle jour/nuit.")

	:OnExecute(function(ply, fHour)
		Aeris.Weather.SetHour(fHour)

		sam.player.send_message(nil, "{A} a réglé l'heure sur {V}h.", {A = ply, V = fHour})
	end)
:End()

command.new("meteoinfo")
	:SetPermission("meteoinfo", "superadmin")

	:Help("Affiche l'heure et l'évènement météo en cours.")

	:OnExecute(function(ply)
		local hour = Aeris.Weather.GetHour()
		local biome, eventEnd = Aeris.Weather.GetActive()
		if not biome then return end

		local minutesLeft = math.max(math.ceil((eventEnd - CurTime()) / 60), 0)
		local remaining = eventEnd == math.huge and "permanent" or minutesLeft .. " min"
		local lines = {
			string.format("Heure : %02d:%02d", hour, hour % 1 * 60),
			string.format("Évènement : %s en %s (%s)", Aeris.Weather.Get(biome), biome, remaining)
		}

		local message = table.concat(lines, " | ") .. " (biomes : " .. BiomeList() .. ")"

		if sam.isconsole(ply) then return print(message) end

		ply:sam_send_message(message)
	end)
:End()

