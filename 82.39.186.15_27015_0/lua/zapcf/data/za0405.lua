-- oink.industries
-- lua source: lua/zapcf/data/za0405.lua
return {
	["key"] = "za0405",
	["pcf"] = "particles/zapcf_za0405_242088.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0405_242088_cmn_hit_medium__line",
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
		["cmn_impact_tp06_00__shock"] = {
			["system"] = "zapcf_za0405_242088_cmn_impact_tp06_00__shock",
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
		["cmn_impact_tp06_00__shock02"] = {
			["system"] = "zapcf_za0405_242088_cmn_impact_tp06_00__shock02",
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
		["cmn_impact_tp06_00__grain"] = {
			["system"] = "zapcf_za0405_242088_cmn_impact_tp06_00__grain",
			["follow"] = 1,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["cmn_impact_tp06_00__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0405/cmn_impact_tp06_00__glow_242088",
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
		["cmn_ready_foot_tp06_01__uni_Copy1"] = {
			["system"] = "zapcf_za0405_242088_cmn_ready_foot_tp06_01__uni_Copy1",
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
		["ew0405_bullet__noise_ring"] = {
			["system"] = "zapcf_za0405_242088_ew0405_bullet__noise_ring",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 0,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0405_charge__light"] = {
			["system"] = "zapcf_za0405_242088_ew0405_charge__light",
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = true,
			["camCp"] = false
		},
		["ew0405_charge__glow"] = {
			["system"] = "zapcf_za0405_242088_ew0405_charge__glow",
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
		["ew0405_charge__grain"] = {
			["system"] = "zapcf_za0405_242088_ew0405_charge__grain",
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
		["ew0405_muzzle__grain"] = {
			["system"] = "zapcf_za0405_242088_ew0405_muzzle__grain",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 20,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		}
	},
	["tweaks"] = {
		["ew0405_charge__glow"] = {

		},
		["cmn_impact_tp06_00__shock"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 3.0
				},
				["ShapeInfo"] = {
					["VolumeSurfacePosRand"] = 0.14
				},
				["ParticleVelocity"] = {
					["VelRandom"] = 15.0
				},
				["ParticleData"] = {
					["Life"] = 9,
					["LifeRandom"] = 15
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
			["material"] = "zapcf/za0405/cmn_hit_medium__back_242088"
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
		},
		["cmn_impact_tp06_00__shock02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0
				}
			},
			["opacity"] = 0.45
		},
		["cmn_impact_tp06_00__grain"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 30
				}
			}
		},
		["cmn_impact_tp06_00__glow"] = {
			["opacity"] = 0.6
		},
		["ew0405_charge__grain"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 2.0
				}
			}
		},
		["ew0405_muzzle__grain"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 5.0
				}
			}
		}
	}
}

