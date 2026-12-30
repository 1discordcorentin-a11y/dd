-- oink.industries
-- lua source: lua/zapcf/data/za0141.lua
return {
	["key"] = "za0141",
	["pcf"] = "particles/zapcf_za0141_431247.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0141_431247_cmn_hit_medium__line",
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
		["cmn_ready_foot_tp06_01__uni_Copy1"] = {
			["system"] = "zapcf_za0141_431247_cmn_ready_foot_tp06_01__uni_Copy1",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0141_bullet__grain"] = {
			["system"] = "zapcf_za0141_431247_ew0141_bullet__grain",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0141_hit__move01"] = {
			["system"] = "zapcf_za0141_431247_ew0141_hit__move01",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0141_hit__glow01"] = {
			["halo"] = {
				["material"] = "zapcf/za0141/ew0141_hit__glow01_431247",
				["birth"] = 0.0,
				["life"] = 7.0,
				["width"] = 2.0,
				["height"] = 2.0,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 0.74,
						[3] = 0.74
					},
					[2] = {
						[1] = 0.15,
						[2] = 1.17,
						[3] = 1.17
					},
					[3] = {
						[1] = 0.3,
						[2] = 1.25,
						[3] = 1.25
					},
					[4] = {
						[1] = 0.56,
						[2] = 0.89,
						[3] = 0.89
					},
					[5] = {
						[1] = 1.0,
						[2] = 0.55,
						[3] = 0.55
					}
				},
				["cols"] = 4,
				["rows"] = 4,
				["frames"] = 16,
				["soft"] = 0.5,
				["opacity"] = 1.0,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0141_hit__shock01"] = {
			["system"] = "zapcf_za0141_431247_ew0141_hit__shock01",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0141_hit__shock03"] = {
			["system"] = "zapcf_za0141_431247_ew0141_hit__shock03",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0141_user__grain_s"] = {
			["system"] = "zapcf_za0141_431247_ew0141_user__grain_s",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0141_user__glow"] = {
			["halo"] = {
				["front"] = true,
				["material"] = "zapcf/za0141/ew0141_user__glow_431247",
				["birth"] = 10.0,
				["life"] = 60.0,
				["width"] = 2.5,
				["height"] = 2.5,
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
				["opacity"] = 1.0,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = true
		}
	},
	["tweaks"] = {
		["cmn_hit_medium__back"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 6
				},
				["ParticleData"] = {
					["Life"] = 12
				},
				["ParticleScale"] = {
					["ScaleX"] = 2.6,
					["ScaleY"] = 2.6,
					["ScaleZ"] = 2.6
				}
			},
			["material"] = "zapcf/za0141/cmn_hit_medium__back_431247"
		},
		["cmn_hit_medium__front"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 6
				},
				["ParticleData"] = {
					["Life"] = 11
				},
				["ParticleScale"] = {
					["ScaleX"] = 2.1,
					["ScaleY"] = 2.1,
					["ScaleZ"] = 2.1
				}
			},
			["material"] = "zapcf/za0141/cmn_hit_medium__front_431247"
		},
		["cmn_hit_medium__line"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.05,
					["ScaleY"] = 1.3
				}
			}
		},
		["ew0141_bullet__kiba_ue_rim"] = {
			["material"] = "zapcf/za0141/ew0141_bullet__kiba_ue_rim_431247"
		},
		["ew0141_bullet__kiba_shita_rim"] = {
			["material"] = "zapcf/za0141/ew0141_bullet__kiba_shita_rim_431247"
		},
		["ew0141_bullet__splash_glow_l"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.8,
					["ScaleY"] = 1.4,
					["ScaleZ"] = 1.0
				}
			}
		},
		["ew0141_bullet__splash_glow_r"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.8,
					["ScaleY"] = 1.4,
					["ScaleZ"] = 1.0
				}
			}
		},
		["ew0141_user__glow"] = {

		},
		["ew0141_user__glow01"] = {
			["off"] = true
		},
		["ew0141_bullet__splash_2_l"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.9,
					["ScaleY"] = 1.1,
					["ScaleZ"] = 1.0
				}
			}
		},
		["ew0141_bullet__splash_2_r"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.9,
					["ScaleY"] = 1.1,
					["ScaleZ"] = 1.0
				}
			}
		}
	},
	["shots"] = {
		["center"] = {0, 0, 1.15},
		["hitOnTarget"] = true
	}
}

