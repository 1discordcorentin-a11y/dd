-- oink.industries
-- lua source: addons/ld_misc/lua/autorun/ld_misc_init.lua
-- LD Misc · pack ServerPart (armes / entites / playermodel)
-- Onyx exclus : voir addon onyx_framework_2

LD_Misc = LD_Misc or {}
LD_Misc.Version = "1.0"

if SERVER then
	local models = {
		-- Morrowind broadswords / sabers
		"models/morrowind/ebony/broadsword/v_ebony_broadsword.mdl",
		"models/morrowind/ebony/broadsword/w_ebony_broadsword.mdl",
		"models/morrowind/imperial/broadsword/v_imperial_broadsword.mdl",
		"models/morrowind/imperial/broadsword/w_imperial_broadsword.mdl",
		"models/morrowind/iron/broadsword/v_iron_broadsword.mdl",
		"models/morrowind/iron/broadsword/w_iron_broadsword.mdl",
		"models/morrowind/iron/saber/v_iron_saber.mdl",
		"models/morrowind/iron/saber/w_iron_saber.mdl",
		"models/morrowind/nordic/broadsword/v_nordic_broadsword.mdl",
		"models/morrowind/nordic/broadsword/w_nordic_broadsword.mdl",
		"models/morrowind/steel/saber/v_steel_saber.mdl",
		"models/morrowind/steel/saber/w_steel_saber.mdl",
		-- SCP-049
		"models/scp049/scp049.mdl",
	}

	for _, path in ipairs(models) do
		resource.AddFile(path)
	end

	MsgN("[LD_Misc] Loaded (Morrowind blades, stungun, SCP-049).")
end

