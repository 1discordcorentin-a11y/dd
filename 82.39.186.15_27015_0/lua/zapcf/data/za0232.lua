-- oink.industries
-- lua source: lua/zapcf/data/za0232.lua
return {
	["key"] = "za0232",
	["pcf"] = "particles/zapcf_za0232_461883.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0232_461883_cmn_hit_medium__line",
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
		["cmn_impact_tp08_00__shock02"] = {
			["system"] = "zapcf_za0232_461883_cmn_impact_tp08_00__shock02",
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
		["cmn_impact_tp08_00__grain"] = {
			["system"] = "zapcf_za0232_461883_cmn_impact_tp08_00__grain",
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
		["cmn_impact_tp08_00__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0232/cmn_impact_tp08_00__glow_461883",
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
				["opacity"] = 0.0,
				["near"] = 5.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["cmn_ready_foot_tp08_01__uni_Copy1"] = {
			["system"] = "zapcf_za0232_461883_cmn_ready_foot_tp08_01__uni_Copy1",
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
		["ew0232_claw__grain_0"] = {
			["system"] = "zapcf_za0232_461883_ew0232_claw__grain_0",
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
		["ew0232_claw__grain_1"] = {
			["system"] = "zapcf_za0232_461883_ew0232_claw__grain_1",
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
		["ew0232_claw__grain_2"] = {
			["system"] = "zapcf_za0232_461883_ew0232_claw__grain_2",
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
		["ew0232_claw__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0232/ew0232_claw__light_461883",
				["birth"] = 0.0,
				["life"] = 23.0,
				["width"] = 6.0,
				["height"] = 6.0,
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
						[2] = 0.0,
						[3] = 0.0
					},
					[2] = {
						[1] = 0.11,
						[2] = 1.0,
						[3] = 1.0
					},
					[3] = {
						[1] = 1.0,
						[2] = 0.0,
						[3] = 0.0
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
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["scaleFade"] = false
		}
	},
	["tweaks"] = {
		["cmn_hit_medium__back"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 6
				},
				["ParticleData"] = {
					["Life"] = 10
				},
				["ParticleScale"] = {
					["ScaleX"] = 1.8,
					["ScaleY"] = 1.8,
					["ScaleZ"] = 1.8
				}
			},
			["material"] = "zapcf/za0232/cmn_hit_medium__back_461883"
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
					["ScaleX"] = 1.3,
					["ScaleY"] = 1.3,
					["ScaleZ"] = 1.3
				}
			},
			["material"] = "zapcf/za0232/cmn_hit_medium__front_461883"
		},
		["cmn_hit_medium__line"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.05,
					["ScaleY"] = 1.3
				}
			}
		},
		["cmn_impact_tp08_00__glow"] = {
			["opacity"] = 0.0
		},
		["ew0232_claw__slash_main"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.25,
					["ScaleY"] = 1.9,
					["ScaleZ"] = 1.9
				},
				["ShapeInfo"] = {
					["LineLength"] = 0.95
				},
				["EmitterInfo"] = {
					["TransX"] = 0.4
				}
			}
		},
		["ew0232_claw__light"] = {
			["opacity"] = 0.5
		},
		["cmn_impact_tp08_00__shock"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 2.0
				},
				["ParticleData"] = {
					["Life"] = 10
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.1,
					["ScaleY"] = 0.27
				}
			},
			["strict"] = true,
			["material"] = "zapcf/za0232/cmn_impact_tp08_00__shock_461883"
		},
		["cmn_impact_tp08_00__shock02"] = {
			["opacity"] = 0.0
		},
		["cmn_impact_tp08_00__grain_stone"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 4.0
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.08,
					["ScaleY"] = 0.08
				}
			}
		},
		["ew0232_claw__grain_0"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 16
				}
			}
		},
		["ew0232_claw__grain_1"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 16
				}
			}
		},
		["ew0232_claw__grain_2"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 16
				}
			}
		},
		["cmn_impact_tp08_00__grain"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 30
				}
			}
		}
	},
	["shots"] = {
		["hitOnTarget"] = true,
		["center"] = {0, 0, 0.85}
	}
}

