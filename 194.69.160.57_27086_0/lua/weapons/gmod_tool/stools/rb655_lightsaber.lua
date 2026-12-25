-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/rb655_lightsaber.lua
TOOL.Category = "Robotboy655"
TOOL.Name = "#tool.rb655_lightsaber"

TOOL.ClientConVar["model"] = "models/sgg/starwars/weapons/w_anakin_ep2_saber_hilt.mdl"
TOOL.ClientConVar["red"] = "0"
TOOL.ClientConVar["green"] = "127"
TOOL.ClientConVar["blue"] = "255"
TOOL.ClientConVar["bladew"] = "2"
TOOL.ClientConVar["bladel"] = "42"

TOOL.ClientConVar["dark"] = "0"
TOOL.ClientConVar["starton"] = "1"

TOOL.ClientConVar["humsound"] = "lightsaber/saber_loop1.wav"
TOOL.ClientConVar["swingsound"] = "lightsaber/saber_swing1.wav"
TOOL.ClientConVar["onsound"] = "lightsaber/saber_on1.wav"
TOOL.ClientConVar["offsound"] = "lightsaber/saber_off1.wav"

function TOOL:RightClick(trace)
	if trace.HitSky or not trace.HitPos then return false end
	if CLIENT then return true end

	local ply = self:GetOwner()

	ply:StripWeapon("weapon_lightsaber")
	local w = ply:Give("weapon_lightsaber")

	w:LoadToolValues(ply)

	timer.Simple(0.2, function()
		if not IsValid(w) or not IsValid(ply) then return end

		w:SetEnabled(tobool(ply:GetInfo("rb655_lightsaber_starton")))
		ply:SelectWeapon("weapon_lightsaber")
	end)

	return true
end

list.Set("rb655_LightsaberHumSounds", "#tool.rb655_lightsaber.hum.1", {rb655_lightsaber_humsound = "lightsaber/saber_loop1.wav"})
list.Set("rb655_LightsaberHumSounds", "#tool.rb655_lightsaber.hum.2", {rb655_lightsaber_humsound = "lightsaber/saber_loop2.wav"})
list.Set("rb655_LightsaberHumSounds", "#tool.rb655_lightsaber.hum.3", {rb655_lightsaber_humsound = "lightsaber/saber_loop3.wav"})
list.Set("rb655_LightsaberHumSounds", "#tool.rb655_lightsaber.hum.4", {rb655_lightsaber_humsound = "lightsaber/saber_loop4.wav"})
list.Set("rb655_LightsaberHumSounds", "#tool.rb655_lightsaber.hum.5", {rb655_lightsaber_humsound = "lightsaber/saber_loop5.wav"})
list.Set("rb655_LightsaberHumSounds", "#tool.rb655_lightsaber.hum.6", {rb655_lightsaber_humsound = "lightsaber/saber_loop6.wav"})
list.Set("rb655_LightsaberHumSounds", "#tool.rb655_lightsaber.hum.7", {rb655_lightsaber_humsound = "lightsaber/saber_loop7.wav"})
list.Set("rb655_LightsaberHumSounds", "#tool.rb655_lightsaber.hum.8", {rb655_lightsaber_humsound = "lightsaber/saber_loop8.wav"})
list.Set("rb655_LightsaberHumSounds", "#tool.rb655_lightsaber.dark", {rb655_lightsaber_humsound = "lightsaber/darksaber_loop.wav"})
list.Set("rb655_LightsaberHumSounds", "#tool.rb655_lightsaber.kylo", {rb655_lightsaber_humsound = "lightsaber/saber_loop_kylo.wav"})

list.Set("rb655_LightsaberSwingSounds", "#tool.rb655_lightsaber.jedi", {rb655_lightsaber_swingsound = "lightsaber/saber_swing1.wav"})
list.Set("rb655_LightsaberSwingSounds", "#tool.rb655_lightsaber.sith", {rb655_lightsaber_swingsound = "lightsaber/saber_swing2.wav"})
list.Set("rb655_LightsaberSwingSounds", "#tool.rb655_lightsaber.dark", {rb655_lightsaber_swingsound = "lightsaber/darksaber_swing.wav"})
list.Set("rb655_LightsaberSwingSounds", "#tool.rb655_lightsaber.kylo", {rb655_lightsaber_swingsound = "lightsaber/saber_swing_kylo.wav"})

list.Set("rb655_LightsaberIgniteSounds", "#tool.rb655_lightsaber.jedi", {rb655_lightsaber_onsound = "lightsaber/saber_on1.wav", rb655_lightsaber_offsound = "lightsaber/saber_off1.wav"})
list.Set("rb655_LightsaberIgniteSounds", "#tool.rb655_lightsaber.jedi_fast", {rb655_lightsaber_onsound = "lightsaber/saber_on1_fast.wav", rb655_lightsaber_offsound = "lightsaber/saber_off1_fast.wav"})
list.Set("rb655_LightsaberIgniteSounds", "#tool.rb655_lightsaber.sith", {rb655_lightsaber_onsound = "lightsaber/saber_on2.wav", rb655_lightsaber_offsound = "lightsaber/saber_off2.wav"})
list.Set("rb655_LightsaberIgniteSounds", "#tool.rb655_lightsaber.sith_fast", {rb655_lightsaber_onsound = "lightsaber/saber_on2_fast.wav", rb655_lightsaber_offsound = "lightsaber/saber_off2_fast.wav"})
list.Set("rb655_LightsaberIgniteSounds", "#tool.rb655_lightsaber.heavy", {rb655_lightsaber_onsound = "lightsaber/saber_on3.wav", rb655_lightsaber_offsound = "lightsaber/saber_off3.wav"})
list.Set("rb655_LightsaberIgniteSounds", "#tool.rb655_lightsaber.heavy_fast", {rb655_lightsaber_onsound = "lightsaber/saber_on3_fast.wav", rb655_lightsaber_offsound = "lightsaber/saber_off3_fast.wav"})
list.Set("rb655_LightsaberIgniteSounds", "#tool.rb655_lightsaber.jedi2", {rb655_lightsaber_onsound = "lightsaber/saber_on4.wav", rb655_lightsaber_offsound = "lightsaber/saber_off4.mp3"})
list.Set("rb655_LightsaberIgniteSounds", "#tool.rb655_lightsaber.jedi2_fast", {rb655_lightsaber_onsound = "lightsaber/saber_on4_fast.wav", rb655_lightsaber_offsound = "lightsaber/saber_off4_fast.wav"})
list.Set("rb655_LightsaberIgniteSounds", "#tool.rb655_lightsaber.dark", {rb655_lightsaber_onsound = "lightsaber/darksaber_on.wav", rb655_lightsaber_offsound = "lightsaber/darksaber_off.wav"})
list.Set("rb655_LightsaberIgniteSounds", "#tool.rb655_lightsaber.kylo", {rb655_lightsaber_onsound = "lightsaber/saber_on_kylo.wav", rb655_lightsaber_offsound = "lightsaber/saber_off_kylo.wav"})

list.Set("LightsaberModels", "models/sgg/starwars/weapons/w_anakin_ep2_saber_hilt.mdl", {})
list.Set("LightsaberModels", "models/sgg/starwars/weapons/w_anakin_ep3_saber_hilt.mdl", {})
list.Set("LightsaberModels", "models/sgg/starwars/weapons/w_common_jedi_saber_hilt.mdl", {})
list.Set("LightsaberModels", "models/sgg/starwars/weapons/w_luke_ep6_saber_hilt.mdl", {})
list.Set("LightsaberModels", "models/sgg/starwars/weapons/w_mace_windu_saber_hilt.mdl", {})
list.Set("LightsaberModels", "models/sgg/starwars/weapons/w_maul_saber_half_hilt.mdl", {})
list.Set("LightsaberModels", "models/sgg/starwars/weapons/w_obiwan_ep1_saber_hilt.mdl", {})
list.Set("LightsaberModels", "models/sgg/starwars/weapons/w_obiwan_ep3_saber_hilt.mdl", {})
list.Set("LightsaberModels", "models/sgg/starwars/weapons/w_quigon_gin_saber_hilt.mdl", {})
list.Set("LightsaberModels", "models/sgg/starwars/weapons/w_sidious_saber_hilt.mdl", {})
list.Set("LightsaberModels", "models/sgg/starwars/weapons/w_vader_saber_hilt.mdl", {})
list.Set("LightsaberModels", "models/sgg/starwars/weapons/w_yoda_saber_hilt.mdl", {})
list.Set("LightsaberModels", "models/weapons/starwars/w_kr_hilt.mdl", {})

list.Set("LightsaberModels", "models/weapons/starwars/w_maul_saber_staff_hilt.mdl", {})

list.Set("LightsaberModels", "models/weapons/starwars/w_dooku_saber_hilt.mdl", {})

if SERVER then return end

TOOL.Information = {
	{name = "right"}
}

language.Add("tool.rb655_lightsaber", "Lightsabers")
language.Add("tool.rb655_lightsaber.name", "Lightsabers")
language.Add("tool.rb655_lightsaber.desc", "Spawn customized lightsabers")
language.Add("tool.rb655_lightsaber.right", "Give yourself a Lightsaber Weapon")

language.Add("tool.rb655_lightsaber.model", "Hilt")
language.Add("tool.rb655_lightsaber.color", "Crystal Color")

language.Add("tool.rb655_lightsaber.DarkInner", "Dark inner blade")
language.Add("tool.rb655_lightsaber.StartEnabled", "Enabled on spawn")

language.Add("tool.rb655_lightsaber.HumSound", "Hum Sound")
language.Add("tool.rb655_lightsaber.SwingSound", "Swing Sound")
language.Add("tool.rb655_lightsaber.IgniteSound", "Ignition Sound")

language.Add("tool.rb655_lightsaber.HudBlur", "Enable HUD Blur ( may reduce performance )")
language.Add("tool.rb655_lightsaber.DynamicLight", "Blades light up surroundings ( disable for better performance )")

language.Add("tool.rb655_lightsaber.bladew", "Blade Width")
language.Add("tool.rb655_lightsaber.bladel", "Blade Length")

language.Add("tool.rb655_lightsaber.jedi", "Jedi")
language.Add("tool.rb655_lightsaber.jedi_fast", "Jedi - Fast")
language.Add("tool.rb655_lightsaber.sith", "Sith")
language.Add("tool.rb655_lightsaber.sith_fast", "Sith - Fast")
language.Add("tool.rb655_lightsaber.heavy", "Heavy")
language.Add("tool.rb655_lightsaber.heavy_fast", "Heavy - Fast")
language.Add("tool.rb655_lightsaber.jedi2", "Jedi - Original")
language.Add("tool.rb655_lightsaber.jedi2_fast", "Jedi - Original Fast")
language.Add("tool.rb655_lightsaber.dark", "Dark Saber")
language.Add("tool.rb655_lightsaber.kylo", "Kylo Ren")

language.Add("tool.rb655_lightsaber.hum.1", "Default")
language.Add("tool.rb655_lightsaber.hum.2", "Sith Heavy")
language.Add("tool.rb655_lightsaber.hum.3", "Medium")
language.Add("tool.rb655_lightsaber.hum.4", "Heavish")
language.Add("tool.rb655_lightsaber.hum.5", "Sith Assassin Light")
language.Add("tool.rb655_lightsaber.hum.6", "Darth Vader")
language.Add("tool.rb655_lightsaber.hum.7", "Heavy")
language.Add("tool.rb655_lightsaber.hum.8", "Dooku")

language.Add("Hint_LightsaberCustomizationHint", "You can customize your Lightsaber in the Lightsabers tool")

language.Add("tool.rb655_lightsaber.preset1", "Darth Maul's Saberstaff")
language.Add("tool.rb655_lightsaber.preset2", "Darth Maul's Lightsaber")
language.Add("tool.rb655_lightsaber.preset3", "Darth Tyrannus's Lightsaber (Count Dooku)")
language.Add("tool.rb655_lightsaber.preset4", "Darth Sidious's Lightsaber")
language.Add("tool.rb655_lightsaber.preset5", "Darth Vader's Lightsaber")

language.Add("tool.rb655_lightsaber.preset6", "Master Yoda's Lightsaber")
language.Add("tool.rb655_lightsaber.preset7", "Qui-Gon Jinn's Lightsaber")
language.Add("tool.rb655_lightsaber.preset8", "Mace Windu's Lightsaber")
language.Add("tool.rb655_lightsaber.preset9", "[EP3] Obi-Wan Kenobi's Lightsaber")
language.Add("tool.rb655_lightsaber.preset10", "[EP1] Obi-Wan Kenobi's Lightsaber")
language.Add("tool.rb655_lightsaber.preset11", "[EP6] Luke Skywalker's Lightsaber")
language.Add("tool.rb655_lightsaber.preset12", "[EP2] Anakin Skywalker's Lightsaber")
language.Add("tool.rb655_lightsaber.preset13", "[EP3] Anakin Skywalker's Lightsaber")
language.Add("tool.rb655_lightsaber.preset14", "Common Jedi Lightsaber")
language.Add("tool.rb655_lightsaber.preset15", "Dark Saber")
language.Add("tool.rb655_lightsaber.preset_kylo", "Kylo Ren's Crossguard Lightsaber")

local ConVarsDefault = TOOL:BuildConVarList()

local PresetPresets = {
	["#preset.default"] = ConVarsDefault,

	["#tool.rb655_lightsaber.preset1"] = {
		rb655_lightsaber_model = "models/weapons/starwars/w_maul_saber_staff_hilt.mdl",
		rb655_lightsaber_red = "255",
		rb655_lightsaber_green = "0",
		rb655_lightsaber_blue = "0",
		rb655_lightsaber_dark = "0",
		rb655_lightsaber_bladew = "2.4",
		rb655_lightsaber_bladel = "45",
		rb655_lightsaber_humsound = "lightsaber/saber_loop7.wav",
		rb655_lightsaber_swingsound = "lightsaber/saber_swing2.wav",
		rb655_lightsaber_onsound = "lightsaber/saber_on2.wav",
		rb655_lightsaber_offsound = "lightsaber/saber_off2.wav"
	},
	["#tool.rb655_lightsaber.preset2"] = {
		rb655_lightsaber_model = "models/sgg/starwars/weapons/w_maul_saber_half_hilt.mdl",
		rb655_lightsaber_red = "255",
		rb655_lightsaber_green = "0",
		rb655_lightsaber_blue = "0",
		rb655_lightsaber_dark = "0",
		rb655_lightsaber_bladew = "2.4",
		rb655_lightsaber_bladel = "45",
		rb655_lightsaber_humsound = "lightsaber/saber_loop7.wav",
		rb655_lightsaber_swingsound = "lightsaber/saber_swing2.wav",
		rb655_lightsaber_onsound = "lightsaber/saber_on2.wav",
		rb655_lightsaber_offsound = "lightsaber/saber_off2.wav"
	},
	["#tool.rb655_lightsaber.preset3"] = {
		rb655_lightsaber_model = "models/weapons/starwars/w_dooku_saber_hilt.mdl",
		rb655_lightsaber_red = "255",
		rb655_lightsaber_green = "0",
		rb655_lightsaber_blue = "0",
		rb655_lightsaber_dark = "0",
		rb655_lightsaber_bladew = "2",
		rb655_lightsaber_bladel = "42",
		rb655_lightsaber_humsound = "lightsaber/saber_loop8.wav",
		rb655_lightsaber_swingsound = "lightsaber/saber_swing2.wav",
		rb655_lightsaber_onsound = "lightsaber/saber_on2.wav",
		rb655_lightsaber_offsound = "lightsaber/saber_off2.wav"
	},
	["#tool.rb655_lightsaber.preset4"] = {
		rb655_lightsaber_model = "models/sgg/starwars/weapons/w_sidious_saber_hilt.mdl",
		rb655_lightsaber_red = "255",
		rb655_lightsaber_green = "0",
		rb655_lightsaber_blue = "0",
		rb655_lightsaber_dark = "0",
		rb655_lightsaber_bladew = "2.2",
		rb655_lightsaber_bladel = "43",
		rb655_lightsaber_humsound = "lightsaber/saber_loop5.wav",
		rb655_lightsaber_swingsound = "lightsaber/saber_swing2.wav",
		rb655_lightsaber_onsound = "lightsaber/saber_on2.wav",
		rb655_lightsaber_offsound = "lightsaber/saber_off2.wav"
	},
	["#tool.rb655_lightsaber.preset5"] = {
		rb655_lightsaber_model = "models/sgg/starwars/weapons/w_vader_saber_hilt.mdl",
		rb655_lightsaber_red = "255",
		rb655_lightsaber_green = "0",
		rb655_lightsaber_blue = "0",
		rb655_lightsaber_dark = "0",
		rb655_lightsaber_bladew = "2.25",
		rb655_lightsaber_bladel = "43",
		rb655_lightsaber_humsound = "lightsaber/saber_loop6.wav",
		rb655_lightsaber_swingsound = "lightsaber/saber_swing2.wav",
		rb655_lightsaber_onsound = "lightsaber/saber_on2.wav",
		rb655_lightsaber_offsound = "lightsaber/saber_off2.wav"
	},

	["#tool.rb655_lightsaber.preset6"] = {
		rb655_lightsaber_model = "models/sgg/starwars/weapons/w_yoda_saber_hilt.mdl",
		rb655_lightsaber_red = "64",
		rb655_lightsaber_green = "255",
		rb655_lightsaber_blue = "64",
		rb655_lightsaber_dark = "0",
		rb655_lightsaber_bladew = "2.3",
		rb655_lightsaber_bladel = "40",
		rb655_lightsaber_humsound = "lightsaber/saber_loop3.wav",
		rb655_lightsaber_swingsound = "lightsaber/saber_swing1.wav",
		rb655_lightsaber_onsound = "lightsaber/saber_on1.wav",
		rb655_lightsaber_offsound = "lightsaber/saber_off1.wav"
	},
	["#tool.rb655_lightsaber.preset7"] = {
		rb655_lightsaber_model = "models/sgg/starwars/weapons/w_quigon_gin_saber_hilt.mdl",
		rb655_lightsaber_red = "32",
		rb655_lightsaber_green = "255",
		rb655_lightsaber_blue = "32",
		rb655_lightsaber_dark = "0",
		rb655_lightsaber_bladew = "2.2",
		rb655_lightsaber_bladel = "42",
		rb655_lightsaber_humsound = "lightsaber/saber_loop1.wav",
		rb655_lightsaber_swingsound = "lightsaber/saber_swing1.wav",
		rb655_lightsaber_onsound = "lightsaber/saber_on1.wav",
		rb655_lightsaber_offsound = "lightsaber/saber_off1.wav"
	},
	["#tool.rb655_lightsaber.preset8"] = {
		rb655_lightsaber_model = "models/sgg/starwars/weapons/w_mace_windu_saber_hilt.mdl",
		rb655_lightsaber_red = "127",
		rb655_lightsaber_green = "0",
		rb655_lightsaber_blue = "255",
		rb655_lightsaber_dark = "0",
		rb655_lightsaber_bladew = "2",
		rb655_lightsaber_bladel = "42",
		rb655_lightsaber_humsound = "lightsaber/saber_loop1.wav",
		rb655_lightsaber_swingsound = "lightsaber/saber_swing1.wav",
		rb655_lightsaber_onsound = "lightsaber/saber_on1.wav",
		rb655_lightsaber_offsound = "lightsaber/saber_off1.wav"
	},
	["#tool.rb655_lightsaber.preset9"] = {
		rb655_lightsaber_model = "models/sgg/starwars/weapons/w_obiwan_ep3_saber_hilt.mdl",
		rb655_lightsaber_red = "48",
		rb655_lightsaber_green = "48",
		rb655_lightsaber_blue = "255",
		rb655_lightsaber_dark = "0",
		rb655_lightsaber_bladew = "2.1",
		rb655_lightsaber_bladel = "42",
		rb655_lightsaber_humsound = "lightsaber/saber_loop1.wav",
		rb655_lightsaber_swingsound = "lightsaber/saber_swing1.wav",
		rb655_lightsaber_onsound = "lightsaber/saber_on1.wav",
		rb655_lightsaber_offsound = "lightsaber/saber_off1.wav"
	},
	["#tool.rb655_lightsaber.preset10"] = {
		rb655_lightsaber_model = "models/sgg/starwars/weapons/w_obiwan_ep1_saber_hilt.mdl",
		rb655_lightsaber_red = "48",
		rb655_lightsaber_green = "48",
		rb655_lightsaber_blue = "255",
		rb655_lightsaber_dark = "0",
		rb655_lightsaber_bladew = "2.1",
		rb655_lightsaber_bladel = "42",
		rb655_lightsaber_humsound = "lightsaber/saber_loop1.wav",
		rb655_lightsaber_swingsound = "lightsaber/saber_swing1.wav",
		rb655_lightsaber_onsound = "lightsaber/saber_on1.wav",
		rb655_lightsaber_offsound = "lightsaber/saber_off1.wav"
	},
	["#tool.rb655_lightsaber.preset11"] = {
		rb655_lightsaber_model = "models/sgg/starwars/weapons/w_luke_ep6_saber_hilt.mdl",
		rb655_lightsaber_red = "32",
		rb655_lightsaber_green = "255",
		rb655_lightsaber_blue = "32",
		rb655_lightsaber_dark = "0",
		rb655_lightsaber_bladew = "2.1",
		rb655_lightsaber_bladel = "42",
		rb655_lightsaber_humsound = "lightsaber/saber_loop1.wav",
		rb655_lightsaber_swingsound = "lightsaber/saber_swing1.wav",
		rb655_lightsaber_onsound = "lightsaber/saber_on1.wav",
		rb655_lightsaber_offsound = "lightsaber/saber_off1.wav"
	},
	["#tool.rb655_lightsaber.preset12"] = {
		rb655_lightsaber_model = "models/sgg/starwars/weapons/w_anakin_ep2_saber_hilt.mdl",
		rb655_lightsaber_red = "0",
		rb655_lightsaber_green = "100",
		rb655_lightsaber_blue = "255",
		rb655_lightsaber_dark = "0",
		rb655_lightsaber_bladew = "2.1",
		rb655_lightsaber_bladel = "42",
		rb655_lightsaber_humsound = "lightsaber/saber_loop1.wav",
		rb655_lightsaber_swingsound = "lightsaber/saber_swing1.wav",
		rb655_lightsaber_onsound = "lightsaber/saber_on1.wav",
		rb655_lightsaber_offsound = "lightsaber/saber_off1.wav"
	},
	["#tool.rb655_lightsaber.preset13"] = {
		rb655_lightsaber_model = "models/sgg/starwars/weapons/w_anakin_ep3_saber_hilt.mdl",
		rb655_lightsaber_red = "0",
		rb655_lightsaber_green = "100",
		rb655_lightsaber_blue = "255",
		rb655_lightsaber_dark = "0",
		rb655_lightsaber_bladew = "2.1",
		rb655_lightsaber_bladel = "42",
		rb655_lightsaber_humsound = "lightsaber/saber_loop1.wav",
		rb655_lightsaber_swingsound = "lightsaber/saber_swing1.wav",
		rb655_lightsaber_onsound = "lightsaber/saber_on1.wav",
		rb655_lightsaber_offsound = "lightsaber/saber_off1.wav"
	},
	["#tool.rb655_lightsaber.preset14"] = {
		rb655_lightsaber_model = "models/sgg/starwars/weapons/w_common_jedi_saber_hilt.mdl",
		rb655_lightsaber_dark = "0",
		rb655_lightsaber_bladew = "2.2",
		rb655_lightsaber_bladel = "42",
		rb655_lightsaber_humsound = "lightsaber/saber_loop1.wav",
		rb655_lightsaber_swingsound = "lightsaber/saber_swing1.wav",
		rb655_lightsaber_onsound = "lightsaber/saber_on1.wav",
		rb655_lightsaber_offsound = "lightsaber/saber_off1.wav"
	},

	["#tool.rb655_lightsaber.preset_kylo"] = {
		rb655_lightsaber_model = "models/weapons/starwars/w_kr_hilt.mdl",
		rb655_lightsaber_red = "255",
		rb655_lightsaber_green = "0",
		rb655_lightsaber_blue = "0",
		rb655_lightsaber_dark = "0",
		rb655_lightsaber_bladew = "2.1",
		rb655_lightsaber_bladel = "40",
		rb655_lightsaber_humsound = "lightsaber/saber_loop_kylo.wav",
		rb655_lightsaber_swingsound = "lightsaber/saber_swing_kylo.wav",
		rb655_lightsaber_onsound = "lightsaber/saber_on_kylo.wav",
		rb655_lightsaber_offsound = "lightsaber/saber_off_kylo.wav"
	},

	["#tool.rb655_lightsaber.preset15"] = {
		rb655_lightsaber_red = "255",
		rb655_lightsaber_green = "255",
		rb655_lightsaber_blue = "255",
		rb655_lightsaber_dark = "1",
		rb655_lightsaber_humsound = "lightsaber/darksaber_loop.wav",
		rb655_lightsaber_swingsound = "lightsaber/darksaber_swing.wav",
		rb655_lightsaber_onsound = "lightsaber/darksaber_on.wav",
		rb655_lightsaber_offsound = "lightsaber/darksaber_off.wav"
	},
}

function TOOL.BuildCPanel(panel)
	panel:AddControl("ComboBox", {MenuButton = 1, Folder = "rb655_lightsabers", Options = PresetPresets, CVars = table.GetKeys(ConVarsDefault)})

	panel:AddControl("PropSelect", {Label = "#tool.rb655_lightsaber.model", Height = 4, ConVar = "rb655_lightsaber_model", Models = list.Get("LightsaberModels")})
	panel:AddControl("Color", {Label = "#tool.rb655_lightsaber.color", Red = "rb655_lightsaber_red", Green = "rb655_lightsaber_green", Blue = "rb655_lightsaber_blue", ShowAlpha = "0", ShowHSV = "1", ShowRGB = "1"})

	panel:AddControl("Checkbox", {Label = "#tool.rb655_lightsaber.DarkInner", Command = "rb655_lightsaber_dark"})
	panel:AddControl("Checkbox", {Label = "#tool.rb655_lightsaber.StartEnabled", Command = "rb655_lightsaber_starton"})

	panel:AddControl("Slider", {Label = "#tool.rb655_lightsaber.bladeW", Type = "Float", Min = 2, Max = 4, Command = "rb655_lightsaber_bladew"})
	panel:AddControl("Slider", {Label = "#tool.rb655_lightsaber.bladeL", Type = "Float", Min = 32, Max = 64, Command = "rb655_lightsaber_bladel"})

	panel:AddControl("ListBox", {Label = "#tool.rb655_lightsaber.HumSound", Options = list.Get("rb655_LightsaberHumSounds")})
	panel:AddControl("ListBox", {Label = "#tool.rb655_lightsaber.SwingSound", Options = list.Get("rb655_LightsaberSwingSounds")})
	panel:AddControl("ListBox", {Label = "#tool.rb655_lightsaber.IgniteSound", Options = list.Get("rb655_LightsaberIgniteSounds")})

	panel:AddControl("Checkbox", {Label = "#tool.rb655_lightsaber.HudBlur", Command = "rb655_lightsaber_hud_blur"})
	panel:AddControl("Checkbox", {Label = "#tool.rb655_lightsaber.DynamicLight", Command = "rb655_lightsaber_dynamiclight"})
end

