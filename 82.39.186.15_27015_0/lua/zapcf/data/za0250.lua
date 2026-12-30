-- oink.industries
-- lua source: lua/zapcf/data/za0250.lua
return {
	["key"] = "za0250",
	["pcf"] = "particles/zapcf_za0250_462081.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0250_462081_cmn_hit_medium__line",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["cmn_impact_tp10_00__splash"] = {
			["system"] = "zapcf_za0250_462081_cmn_impact_tp10_00__splash",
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
		["cmn_impact_tp10_00__splash02"] = {
			["system"] = "zapcf_za0250_462081_cmn_impact_tp10_00__splash02",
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
		["cmn_impact_tp10_00__grain"] = {
			["system"] = "zapcf_za0250_462081_cmn_impact_tp10_00__grain",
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
		["cmn_impact_tp10_00__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0250/cmn_impact_tp10_00__glow_462081",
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
		["cmn_ready_foot_tp10_01__uni"] = {
			["system"] = "zapcf_za0250_462081_cmn_ready_foot_tp10_01__uni",
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0250_end__shibuki_Copy1"] = {
			["system"] = "zapcf_za0250_462081_ew0250_end__shibuki_Copy1",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 0,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0250_whirlpool__shibuki_loop"] = {
			["system"] = "zapcf_za0250_462081_ew0250_whirlpool__shibuki_loop",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 0,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0250_whirlpool__shibuki_loop_kiwa"] = {
			["system"] = "zapcf_za0250_462081_ew0250_whirlpool__shibuki_loop_kiwa",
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
		["ew0250_whirlpool__shibuki_start"] = {
			["system"] = "zapcf_za0250_462081_ew0250_whirlpool__shibuki_start",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 0,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		}
	},
	["tweaks"] = {
		["ew0250_whirlpool__soto_usu"] = {
			["material"] = "zapcf/za0250/ew0250_whirlpool__soto_usu_462081"
		},
		["ew0250_end__soto_usu"] = {
			["material"] = "zapcf/za0250/ew0250_end__soto_usu_462081"
		},
		["cmn_impact_tp10_00__splash"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 5,
					["Interval"] = 6
				}
			}
		},
		["cmn_impact_tp10_00__splash02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 4,
					["Interval"] = 8
				}
			}
		},
		["cmn_hit_medium__back"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.7,
					["ScaleY"] = 1.7,
					["ScaleZ"] = 1.7
				}
			},
			["material"] = "zapcf/za0250/cmn_hit_medium__back_462081"
		},
		["cmn_hit_medium__front"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.25,
					["ScaleY"] = 1.25,
					["ScaleZ"] = 1.25
				}
			}
		},
		["ew0250_end__shibuki_Copy1"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 3,
					["Interval"] = 3
				}
			}
		},
		["ew0250_whirlpool__shibuki_start"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 2,
					["Interval"] = 2,
					["Start"] = 4
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.75,
					["ScaleY"] = 0.65
				}
			}
		},
		["cmn_hit_medium__line"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 7,
					["Rate"] = 9.0
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.06
				}
			}
		},
		["cmn_impact_tp10_00__grain"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 30
				}
			}
		},
		["cmn_impact_tp10_00__glow"] = {
			["opacity"] = 0.6
		}
	},
	["shots"] = {
		["hitOnTarget"] = true,
		["areaScale"] = 1.05
	}
}

