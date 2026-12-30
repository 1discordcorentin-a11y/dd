-- oink.industries
-- lua source: lua/zapcf/data/za0398.lua
return {
	["key"] = "za0398",
	["pcf"] = "particles/zapcf_za0398_431053.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0398_431053_cmn_hit_medium__line",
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
		["cmn_impact_tp03_00__shock"] = {
			["system"] = "zapcf_za0398_431053_cmn_impact_tp03_00__shock",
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
			["system"] = "zapcf_za0398_431053_cmn_impact_tp03_00__shock02",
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
			["system"] = "zapcf_za0398_431053_cmn_impact_tp03_00__grain",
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
				["material"] = "zapcf/za0398/cmn_impact_tp03_00__glow_431053",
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
		["cmn_ready_foot_tp03_01__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0398/cmn_ready_foot_tp03_01__light_431053",
				["birth"] = 0.0,
				["life"] = 0.0,
				["width"] = 3.0,
				["height"] = 3.0,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 1.0,
						[3] = 1.0
					}
				},
				["force"] = {
					[1] = {
						[1] = 0.0,
						[2] = 1.0,
						[3] = 1.0
					}
				},
				["cols"] = 1,
				["rows"] = 1,
				["frames"] = 1,
				["soft"] = 0.0,
				["opacity"] = 0.5,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 15,
			["scaleFade"] = false
		},
		["cmn_ready_foot_tp03_01__bukubuku"] = {
			["system"] = "zapcf_za0398_431053_cmn_ready_foot_tp03_01__bukubuku",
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
		["ew0398_bullet__root"] = {
			["system"] = "zapcf_za0398_431053_ew0398_bullet__root",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		}
	},
	["tweaks"] = {
		["ew0398_bullet__flare_line"] = {
			["opacity"] = 0.12
		},
		["ew0398_bullet__flare_ring"] = {

		},
		["ew0398_bullet__doku_drop"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 2
				}
			}
		},
		["cmn_ready_foot_tp03_01__main"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.95,
					["ScaleY"] = 1.0,
					["ScaleZ"] = 0.95
				},
				["Emission"] = {
					["Rate"] = 2
				}
			}
		},
		["cmn_ready_foot_tp03_01__light"] = {
			["opacity"] = 0.5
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
			["material"] = "zapcf/za0398/cmn_hit_medium__back_431053"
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
		["cmn_impact_tp03_00__shock"] = {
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
					["Life"] = 9,
					["LifeRandom"] = 15
				}
			}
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
		["center"] = {0, 0.5, 0.45}
	}
}

