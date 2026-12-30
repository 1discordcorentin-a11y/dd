-- oink.industries
-- lua source: lua/zapcf/data/za0200.lua
return {
	["key"] = "za0200",
	["pcf"] = "particles/zapcf_za0200_432371.pcf",
	["systems"] = {
		["cmn_hit_medium__front"] = {
			["halo"] = {
				["material"] = "zapcf/za0200/cmn_hit_medium__front_432371",
				["birth"] = 10.0,
				["life"] = 16.0,
				["width"] = 5.5,
				["height"] = 5.5,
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
				["soft"] = 0.5,
				["opacity"] = 1.0,
				["near"] = 10.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0200_432371_cmn_hit_medium__line",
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
		["cmn_impact_tp15_01__fire02"] = {
			["system"] = "zapcf_za0200_432371_cmn_impact_tp15_01__fire02",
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
		["cmn_ready_foot_tp15_01__uni"] = {
			["system"] = "zapcf_za0200_432371_cmn_ready_foot_tp15_01__uni",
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
		["ew0200_bullet__slash_main00"] = {
			["system"] = "zapcf_za0200_432371_ew0200_bullet__slash_main00",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0200_bullet__sparks_spin"] = {
			["system"] = "zapcf_za0200_432371_ew0200_bullet__sparks_spin",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 20,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0200_bullet__sparks_fluffy"] = {
			["system"] = "zapcf_za0200_432371_ew0200_bullet__sparks_fluffy",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0200_bullet__aura_follow_nuki"] = {
			["halo"] = {
				["material"] = "zapcf/za0200/ew0200_bullet__aura_follow_nuki_432371",
				["birth"] = 7.0,
				["life"] = 36.0,
				["width"] = 8.0,
				["height"] = 8.0,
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
				["soft"] = 0.5,
				["opacity"] = 1.0,
				["near"] = 0.0
			},
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0200_foot__spike00"] = {
			["system"] = "zapcf_za0200_432371_ew0200_foot__spike00",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 0,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0200_foot__spike01"] = {
			["system"] = "zapcf_za0200_432371_ew0200_foot__spike01",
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
		["ew0200_foot__smoke_shock"] = {
			["system"] = "zapcf_za0200_432371_ew0200_foot__smoke_shock",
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
		["ew0200_foot__tubu"] = {
			["system"] = "zapcf_za0200_432371_ew0200_foot__tubu",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 35,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		}
	},
	["tweaks"] = {
		["ew0200_bullet__slash_main00"] = {
			["fields"] = {
				["ParticleData"] = {
					["BillboardType"] = 5,
					["Life"] = 17
				},
				["ParticleScale"] = {
					["ScaleX"] = 1.5,
					["ScaleY"] = 6.4,
					["ScaleRandomX"] = 25.0,
					["ScaleRandomY"] = 25.0
				},
				["Emission"] = {
					["Rate"] = 7.0,
					["Duration"] = 1
				},
				["EmitterStatic"] = {
					["AirRes"] = 1.0
				},
				["EmitterInfo"] = {
					["RotateX"] = 0.0,
					["RotateY"] = 0.0,
					["RotateZ"] = 0.0
				},
				["ParticleVelocity"] = {
					["AllDirection"] = 0.0001,
					["DesignatedDirScale"] = 0.004,
					["DesignatedDirX"] = 1.0,
					["DesignatedDirY"] = 0.0,
					["DesignatedDirZ"] = 0.0,
					["VelRandom"] = 20.0
				}
			}
		},
		["ew0200_bullet__slash_main_trail"] = {
			["off"] = true
		},
		["ew0200_bullet__slash_glow00"] = {
			["off"] = true
		},
		["ew0200_bullet__slash_glow_trail"] = {
			["off"] = true
		},
		["ew0200_bullet__sparks_impact"] = {
			["off"] = true
		},
		["ew0200_bullet__sparks_fluffy"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 2.1,
					["ScaleY"] = 2.9,
					["ScaleRandomX"] = 30.0,
					["ScaleRandomY"] = 30.0
				},
				["Emission"] = {
					["Rate"] = 10.0,
					["Duration"] = 1,
					["Start"] = 8
				},
				["ParticleData"] = {
					["Life"] = 34
				},
				["EmitterStatic"] = {
					["AirRes"] = 0.95,
					["AddVelToScale"] = 0.0
				},
				["ParticleVelocity"] = {
					["DesignatedDirScale"] = 0.0,
					["AllDirection"] = 0.012,
					["VelRandom"] = 50.0
				}
			}
		},
		["ew0200_bullet__sparks_spin"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.6,
					["ScaleY"] = 1.1,
					["ScaleRandomX"] = 40.0,
					["ScaleRandomY"] = 40.0
				},
				["Emission"] = {
					["Rate"] = 16.0,
					["Duration"] = 1,
					["Start"] = 4
				},
				["ParticleData"] = {
					["Life"] = 48
				},
				["EmitterStatic"] = {
					["AddVelToScale"] = 0.0
				},
				["ParticleVelocity"] = {
					["DesignatedDirScale"] = 0.0,
					["AllDirection"] = 0.15,
					["VelRandom"] = 70.0
				}
			}
		},
		["ew0200_bullet__aura_follow_nuki"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 8.0,
					["ScaleY"] = 8.0
				},
				["ParticleData"] = {
					["Life"] = 36
				},
				["EmitterInfo"] = {
					["TransZ"] = 0.0
				},
				["Emission"] = {
					["Duration"] = 1,
					["Rate"] = 1.0,
					["Start"] = 7
				}
			}
		},
		["ew0200_foot__smoke_shock"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 5.0,
					["ScaleY"] = 8.0,
					["ScaleRandomX"] = 25.0,
					["ScaleRandomY"] = 35.0
				},
				["Emission"] = {
					["Start"] = 1,
					["Rate"] = 2.0
				},
				["ParticleData"] = {
					["Life"] = 34
				},
				["EmitterStatic"] = {
					["AirRes"] = 1.0
				},
				["ParticleVelocity"] = {
					["AllDirection"] = 0.012,
					["DesignatedDirScale"] = 0.005,
					["DesignatedDirZ"] = 0.0,
					["DiffusionY"] = 0.002
				}
			}
		},
		["ew0200_foot__spike00"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.9,
					["ScaleY"] = 3.4
				},
				["Emission"] = {
					["Start"] = 2
				},
				["ParticleData"] = {
					["Life"] = 26
				}
			}
		},
		["ew0200_foot__spike01"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 2
				}
			}
		},
		["cmn_hit_medium__front"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 5.5,
					["ScaleY"] = 5.5
				},
				["ParticleData"] = {
					["Life"] = 16
				},
				["Emission"] = {
					["Start"] = 10
				}
			}
		},
		["cmn_hit_medium__line"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.32,
					["ScaleY"] = 7.0
				},
				["Emission"] = {
					["Rate"] = 1.0,
					["Start"] = 12
				}
			}
		},
		["cmn_impact_tp15_01__fire02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 6.0
				}
			}
		},
		["cmn_impact_tp15_01__grain"] = {
			["off"] = true
		},
		["cmn_impact_tp15_01__wind_01_Copy1"] = {
			["off"] = true
		},
		["ew0200_foot__rock"] = {
			["off"] = true
		},
		["ew0200_foot__ring_smoke01"] = {
			["off"] = true
		},
		["ew0200_foot__smoke"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["NumDivideCircle"] = 7,
					["VolumeRadiusX"] = 1.3,
					["VolumeRadiusZ"] = 1.0
				},
				["Emission"] = {
					["Start"] = 2
				},
				["ParticleData"] = {
					["Life"] = 95
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.75,
					["ScaleY"] = 0.5,
					["ScaleZ"] = 0.75
				}
			}
		},
		["cmn_impact_tp15_01__wind_02"] = {
			["off"] = true
		},
		["cmn_impact_tp15_01__hit_03_Copy1"] = {
			["off"] = true
		},
		["cmn_impact_tp15_01__sen"] = {
			["off"] = true
		},
		["cmn_impact_tp15_01__fire01"] = {
			["off"] = true
		},
		["cmn_impact_tp15_01__shock"] = {
			["off"] = true
		},
		["cmn_hit_medium__back"] = {
			["off"] = true
		},
		["ew0200_foot__ring_smoke00"] = {
			["off"] = true
		},
		["cmn_impact_tp15_01__hit_01_Copy2"] = {
			["off"] = true
		}
	},
	["shots"] = {
		["center"] = {0.2, 1.05, 0.9},
		["stagger"] = true,
		["hitOnTarget"] = true,
		["areaScale"] = 1.4,
		["trueAxes"] = true
	}
}

