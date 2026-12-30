-- oink.industries
-- lua source: lua/zapcf/data/za0087.lua
return {
	["key"] = "za0087",
	["pcf"] = "particles/zapcf_za0087_238003.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0087_238003_cmn_hit_medium__line",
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
		["ew0087_bullet__spark"] = {
			["system"] = "zapcf_za0087_238003_ew0087_bullet__spark",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0087_hit__grain01"] = {
			["system"] = "zapcf_za0087_238003_ew0087_hit__grain01",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0087_hit__grain02"] = {
			["system"] = "zapcf_za0087_238003_ew0087_hit__grain02",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0087_hit__spark"] = {
			["system"] = "zapcf_za0087_238003_ew0087_hit__spark",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 20,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0087_hit__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0087/ew0087_hit__glow_238003",
				["birth"] = 0.0,
				["life"] = 15.0,
				["width"] = 3.6,
				["height"] = 3.6,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 0.95,
						[3] = 0.95
					},
					[2] = {
						[1] = 0.07,
						[2] = 1.51,
						[3] = 1.51
					},
					[3] = {
						[1] = 0.21,
						[2] = 1.95,
						[3] = 1.95
					},
					[4] = {
						[1] = 1.0,
						[2] = 2.5,
						[3] = 2.5
					}
				},
				["cols"] = 4,
				["rows"] = 4,
				["frames"] = 16,
				["soft"] = 2.0,
				["opacity"] = 1.0,
				["near"] = 3.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0087_sign__glow"] = {
			["system"] = "zapcf_za0087_238003_ew0087_sign__glow",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 0,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0087_sign__spark_s_start"] = {
			["system"] = "zapcf_za0087_238003_ew0087_sign__spark_s_start",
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
		["ew0087_sign__spark_s"] = {
			["system"] = "zapcf_za0087_238003_ew0087_sign__spark_s",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0087_sign__spark_s_Copy1"] = {
			["system"] = "zapcf_za0087_238003_ew0087_sign__spark_s_Copy1",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		}
	},
	["tweaks"] = {
		["ew0087_bullet__lightning_main"] = {
			["fields"] = {
				["EmitterInfo"] = {
					["ScaleX"] = 1.15
				}
			}
		},
		["ew0087_bullet__lightning_main_2nd"] = {

		},
		["ew0087_bullet__hit"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.5,
					["ScaleY"] = 1.5,
					["ScaleZ"] = 1.5
				},
				["EmitterInfo"] = {
					["TransY"] = 0.35,
					["TransZ"] = 0.35
				}
			}
		},
		["ew0087_hit__wind_back01"] = {
			["opacity"] = 0.35
		},
		["ew0087_hit__glow"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 3.6,
					["ScaleY"] = 3.6
				},
				["EmitterInfo"] = {
					["TransY"] = -0.3
				}
			}
		},
		["ew0087_sign__glow"] = {
			["fields"] = {
				["Emission"] = {
					["IsOneTime"] = 1,
					["Start"] = 4,
					["Duration"] = 1,
					["Interval"] = 99
				},
				["ParticleData"] = {
					["Life"] = 58,
					["LifeRandom"] = 0
				},
				["ParticleScale"] = {
					["ScaleX"] = 3.8,
					["ScaleY"] = 2.6
				}
			}
		},
		["ew0087_sign__thunder_ring"] = {
			["fields"] = {
				["EmitterInfo"] = {
					["TransY"] = 0.12,
					["ScaleX"] = 1.3,
					["ScaleZ"] = 1.3,
					["ScaleY"] = 1.3
				}
			}
		},
		["ew0087_sign__thunder_ring02"] = {
			["fields"] = {
				["EmitterInfo"] = {
					["TransY"] = 0.12,
					["ScaleX"] = 1.3,
					["ScaleZ"] = 1.3
				}
			}
		},
		["cmn_hit_medium__back"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 6
				},
				["ParticleData"] = {
					["Life"] = 9
				},
				["ParticleScale"] = {
					["ScaleX"] = 1.7,
					["ScaleY"] = 1.7,
					["ScaleZ"] = 1.7
				}
			},
			["material"] = "zapcf/za0087/cmn_hit_medium__back_238003"
		},
		["cmn_hit_medium__front"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 6
				},
				["ParticleData"] = {
					["Life"] = 9
				},
				["ParticleScale"] = {
					["ScaleX"] = 1.6,
					["ScaleY"] = 1.6,
					["ScaleZ"] = 1.6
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
		}
	}
}

