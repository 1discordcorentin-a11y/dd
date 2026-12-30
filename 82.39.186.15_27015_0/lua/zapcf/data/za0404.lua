-- oink.industries
-- lua source: lua/zapcf/data/za0404.lua
return {
	["key"] = "za0404",
	["pcf"] = "particles/zapcf_za0404_430876.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0404_430876_cmn_hit_medium__line",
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
			["system"] = "zapcf_za0404_430876_cmn_impact_tp06_00__shock",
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
			["system"] = "zapcf_za0404_430876_cmn_impact_tp06_00__shock02",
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
			["system"] = "zapcf_za0404_430876_cmn_impact_tp06_00__grain",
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
				["lift"] = 0.5,
				["front"] = true,
				["material"] = "zapcf/za0404/cmn_impact_tp06_00__glow_430876",
				["birth"] = 7.0,
				["life"] = 7.0,
				["width"] = 2.6,
				["height"] = 2.6,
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
				["soft"] = 0.15,
				["opacity"] = 1.0,
				["near"] = 5.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["cmn_ready_foot_tp06_01__uni_Copy1"] = {
			["system"] = "zapcf_za0404_430876_cmn_ready_foot_tp06_01__uni_Copy1",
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
		["ew0404_slash__grain_L"] = {
			["system"] = "zapcf_za0404_430876_ew0404_slash__grain_L",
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
		["ew0404_slash__grain_R"] = {
			["system"] = "zapcf_za0404_430876_ew0404_slash__grain_R",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		}
	},
	["tweaks"] = {
		["cmn_impact_tp06_00__shock"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 2.0
				},
				["ShapeInfo"] = {
					["VolumeSurfacePosRand"] = 0.14
				},
				["ParticleVelocity"] = {
					["VelRandom"] = 15.0
				},
				["ParticleData"] = {
					["Life"] = 12,
					["LifeRandom"] = 15
				},
				["ParticleScale"] = {

				}
			},
			["opacity"] = 0.88
		},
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
			["material"] = "zapcf/za0404/cmn_hit_medium__back_430876"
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
			["material"] = "zapcf/za0404/cmn_hit_medium__front_430876"
		},
		["ew0404_slash__grain_L"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 24
				},
				["Emission"] = {
					["Rate"] = 8.0
				}
			}
		},
		["ew0404_slash__grain_R"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 24
				},
				["Emission"] = {
					["Rate"] = 8.0
				}
			}
		},
		["cmn_impact_tp06_00__glow"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 7
				},
				["ParticleData"] = {
					["Life"] = 7
				},
				["ParticleScale"] = {
					["ScaleX"] = 2.6,
					["ScaleY"] = 2.6,
					["ScaleZ"] = 2.6
				}
			},
			["opacity"] = 1.0
		},
		["ew0404_slash__slash_glow_L"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.95,
					["ScaleY"] = 1.3,
					["ScaleZ"] = 0.95
				}
			}
		},
		["ew0404_slash__slash_glow_R"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.95,
					["ScaleY"] = 1.3,
					["ScaleZ"] = 0.95
				}
			}
		},
		["cmn_hit_medium__line"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.05,
					["ScaleY"] = 1.3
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
		}
	},
	["shots"] = {
		["center"] = {0, 0, 0.7},
		["hitOnTarget"] = true
	}
}

