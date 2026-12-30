-- oink.industries
-- lua source: lua/zapcf/data/za0042.lua
return {
	["key"] = "za0042",
	["pcf"] = "particles/zapcf_za0042_237416.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0042_237416_cmn_hit_medium__line",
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
			["system"] = "zapcf_za0042_237416_cmn_impact_tp06_00__shock",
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
			["system"] = "zapcf_za0042_237416_cmn_impact_tp06_00__shock02",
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
			["system"] = "zapcf_za0042_237416_cmn_impact_tp06_00__grain",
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
				["material"] = "zapcf/za0042/cmn_impact_tp06_00__glow_237416",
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
			["system"] = "zapcf_za0042_237416_cmn_ready_foot_tp06_01__uni_Copy1",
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
		["ew0042_bullet__fire_spark"] = {
			["system"] = "zapcf_za0042_237416_ew0042_bullet__fire_spark",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 20,
			["continuous"] = 1,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0042_bullet__grain"] = {
			["system"] = "zapcf_za0042_237416_ew0042_bullet__grain",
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
		["ew0042_bullet__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0042/ew0042_bullet__glow_237416",
				["birth"] = 0.0,
				["life"] = 24.0,
				["width"] = 3.0,
				["height"] = 3.0,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 1.0,
						[3] = 1.0
					},
					[2] = {
						[1] = 1.0,
						[2] = 0.0,
						[3] = 0.0
					}
				},
				["cols"] = 4,
				["rows"] = 4,
				["frames"] = 16,
				["soft"] = 0.5,
				["opacity"] = 0.5,
				["near"] = 5.0
			},
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0042_bullet__grain_m"] = {
			["system"] = "zapcf_za0042_237416_ew0042_bullet__grain_m",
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
		["ew0042_bullet__flash"] = {
			["halo"] = {
				["material"] = "zapcf/za0042/ew0042_bullet__flash_237416",
				["birth"] = 0.0,
				["life"] = 12.0,
				["width"] = 2.4,
				["height"] = 2.4,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 1.0,
						[3] = 1.0
					},
					[2] = {
						[1] = 1.0,
						[2] = 0.0,
						[3] = 0.0
					}
				},
				["cols"] = 4,
				["rows"] = 4,
				["frames"] = 16,
				["soft"] = 1.0,
				["opacity"] = 2.5,
				["near"] = 0.0
			},
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		}
	},
	["tweaks"] = {
		["ew0042_bullet__glow"] = {
			["opacity"] = 0.5
		},
		["ew0042_bullet__hari"] = {
			["material"] = "zapcf/za0042/ew0042_bullet__hari_237416"
		},
		["ew0042_bullet__fire_spark"] = {

		},
		["ew0042_bullet__grain"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0
				}
			}
		},
		["ew0042_bullet__grain_m"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 6.0
				}
			}
		},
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
					["ScaleX"] = 2.5,
					["ScaleY"] = 2.5,
					["ScaleZ"] = 2.5
				}
			},
			["material"] = "zapcf/za0042/cmn_hit_medium__back_237416"
		},
		["cmn_hit_medium__front"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 6
				},
				["ParticleData"] = {
					["Life"] = 12
				},
				["ParticleScale"] = {
					["ScaleX"] = 2.3,
					["ScaleY"] = 2.3,
					["ScaleZ"] = 2.3
				}
			}
		},
		["ew0042_bullet__shock"] = {

		},
		["ew0042_bullet__flash"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 2.4,
					["ScaleY"] = 2.4,
					["ScaleZ"] = 2.4
				},
				["ParticleData"] = {
					["Life"] = 12
				}
			},
			["opacity"] = 2.5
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
		}
	},
	["shots"] = {
		["childImpacts"] = true,
		["childCount"] = 5
	}
}

