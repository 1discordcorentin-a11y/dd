-- oink.industries
-- lua source: lua/zapcf/data/za0092.lua
return {
	["key"] = "za0092",
	["pcf"] = "particles/zapcf_za0092_238699.pcf",
	["systems"] = {
		["cmn_impact_tp03_00__shock"] = {
			["system"] = "zapcf_za0092_238699_cmn_impact_tp03_00__shock",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["cmn_impact_tp03_00__shock02"] = {
			["system"] = "zapcf_za0092_238699_cmn_impact_tp03_00__shock02",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["cmn_impact_tp03_00__grain"] = {
			["system"] = "zapcf_za0092_238699_cmn_impact_tp03_00__grain",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["cmn_impact_tp03_00__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0092/cmn_impact_tp03_00__glow_238699",
				["birth"] = 0.0,
				["life"] = 16.0,
				["width"] = 5.0,
				["height"] = 5.0,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 1.0,
						[3] = 1.0
					}
				},
				["cols"] = 4,
				["rows"] = 4,
				["frames"] = 16,
				["soft"] = 1.0,
				["opacity"] = 0.6,
				["near"] = 5.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["cmn_ready_foot_tp03_01__bukubuku"] = {
			["system"] = "zapcf_za0092_238699_cmn_ready_foot_tp03_01__bukubuku",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0092_bullet__shibuki_loop"] = {
			["system"] = "zapcf_za0092_238699_ew0092_bullet__shibuki_loop",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 0,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0092_bullet__bukubuku"] = {
			["system"] = "zapcf_za0092_238699_ew0092_bullet__bukubuku",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0092_bullet__shibuki_burst"] = {
			["system"] = "zapcf_za0092_238699_ew0092_bullet__shibuki_burst",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 0,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0092_end__shibuki_loop"] = {
			["system"] = "zapcf_za0092_238699_ew0092_end__shibuki_loop",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 0,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0092_end__bukubuku"] = {
			["system"] = "zapcf_za0092_238699_ew0092_end__bukubuku",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		}
	},
	["tweaks"] = {
		["cmn_impact_tp03_00__shock"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.198,
					["ScaleY"] = 0.372
				},
				["ParticleData"] = {
					["Life"] = 13
				}
			}
		},
		["ew0092_bullet__usui_Copy1"] = {
			["material"] = "zapcf/za0092/ew0092_bullet__usui_copy1_238699"
		},
		["ew0092_end__usui_Copy1"] = {
			["material"] = "zapcf/za0092/ew0092_end__usui_copy1_238699"
		},
		["ew0092_bullet__glow"] = {
			["opacity"] = 0.6
		},
		["cmn_hit_medium__back"] = {
			["off"] = true
		},
		["cmn_hit_medium__front"] = {
			["off"] = true
		},
		["cmn_hit_medium__line"] = {
			["off"] = true
		},
		["cmn_impact_tp03_00__shock02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0
				}
			},
			["opacity"] = 0.45
		},
		["cmn_impact_tp03_00__grain"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 30
				}
			}
		},
		["cmn_impact_tp03_00__glow"] = {
			["opacity"] = 0.6
		}
	},
	["shots"] = {
		["areaScale"] = 1.8
	}
}

