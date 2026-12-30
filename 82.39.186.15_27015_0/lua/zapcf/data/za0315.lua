-- oink.industries
-- lua source: lua/zapcf/data/za0315.lua
return {
	["key"] = "za0315",
	["pcf"] = "particles/zapcf_za0315_432066.pcf",
	["systems"] = {
		["cmn_hit_medium__front"] = {
			["halo"] = {
				["material"] = "zapcf/za0315/cmn_hit_medium__front_432066",
				["birth"] = 2.0,
				["life"] = 16.0,
				["width"] = 4.0,
				["height"] = 4.0,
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
			["system"] = "zapcf_za0315_432066_cmn_hit_medium__line",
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
		["cmn_impact_tp09_00__shock"] = {
			["system"] = "zapcf_za0315_432066_cmn_impact_tp09_00__shock",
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
		["cmn_impact_tp09_00__shock02"] = {
			["system"] = "zapcf_za0315_432066_cmn_impact_tp09_00__shock02",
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
		["cmn_impact_tp09_00__grain"] = {
			["system"] = "zapcf_za0315_432066_cmn_impact_tp09_00__grain",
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
		["cmn_impact_tp09_00__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0315/cmn_impact_tp09_00__glow_432066",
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
		["cmn_ready_foot_tp09_01__uni"] = {
			["system"] = "zapcf_za0315_432066_cmn_ready_foot_tp09_01__uni",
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
		["ew0315_bullet__fireimpact01"] = {
			["system"] = "zapcf_za0315_432066_ew0315_bullet__fireimpact01",
			["follow"] = 2,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 20,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0315_bullet__fireimpact03"] = {
			["system"] = "zapcf_za0315_432066_ew0315_bullet__fireimpact03",
			["follow"] = 2,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 20,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0315_bullet__meshfire_red_01"] = {
			["system"] = "zapcf_za0315_432066_ew0315_bullet__meshfire_red_01",
			["follow"] = 2,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0315_bullet__meshfire_red_04"] = {
			["system"] = "zapcf_za0315_432066_ew0315_bullet__meshfire_red_04",
			["follow"] = 2,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0315_bullet__grain_01"] = {
			["system"] = "zapcf_za0315_432066_ew0315_bullet__grain_01",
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
		["ew0315_bullet__fire01_bk"] = {
			["system"] = "zapcf_za0315_432066_ew0315_bullet__fire01_bk",
			["follow"] = 2,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0315_ground__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0315/ew0315_ground__light_432066",
				["birth"] = 0.0,
				["life"] = 80.0,
				["width"] = 8.0,
				["height"] = 8.0,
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
					},
					[2] = {
						[1] = 1.0,
						[2] = 0.0,
						[3] = 0.0
					}
				},
				["cols"] = 1,
				["rows"] = 1,
				["frames"] = 1,
				["soft"] = 0.0,
				["opacity"] = 0.7,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0315_ground__shock01"] = {
			["system"] = "zapcf_za0315_432066_ew0315_ground__shock01",
			["follow"] = 2,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 0,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0315_ground__grain01"] = {
			["system"] = "zapcf_za0315_432066_ew0315_ground__grain01",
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
		["ew0315_ground__fire_spark01_bk"] = {
			["system"] = "zapcf_za0315_432066_ew0315_ground__fire_spark01_bk",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 20,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0315_ground__firesub02"] = {
			["system"] = "zapcf_za0315_432066_ew0315_ground__firesub02",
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
		["ew0315_ground__fire_spark01"] = {
			["system"] = "zapcf_za0315_432066_ew0315_ground__fire_spark01",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 20,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		}
	},
	["tweaks"] = {
		["ew0315_bullet__fireimpact01"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 2,
					["Duration"] = 10
				},
				["ParticleScale"] = {
					["ScaleX"] = 1.9500000000000002,
					["ScaleY"] = 2.0,
					["ScaleRandomY"] = 60.0
				},
				["EmitterStatic"] = {
					["AirRes"] = 1.0
				},
				["ParticleVelocity"] = {
					["AllDirection"] = 0.0006,
					["DesignatedDirScale"] = 0.0008,
					["DiffusionX"] = 0.0004,
					["DiffusionY"] = 0.0004,
					["DiffusionZ"] = 0.0004
				},
				["ParticleData"] = {
					["Life"] = 12
				}
			}
		},
		["ew0315_bullet__fireimpact02"] = {
			["off"] = true
		},
		["ew0315_bullet__fireimpact03"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 2,
					["Duration"] = 10
				},
				["ParticleScale"] = {
					["ScaleX"] = 2.6,
					["ScaleY"] = 3.2,
					["ScaleRandomY"] = 60.0
				},
				["EmitterStatic"] = {
					["AirRes"] = 1.0
				},
				["ParticleVelocity"] = {
					["AllDirection"] = 0.0015,
					["DesignatedDirScale"] = 0.0006,
					["DiffusionX"] = 0.0004,
					["DiffusionY"] = 0.0004,
					["DiffusionZ"] = 0.0004
				},
				["ParticleData"] = {
					["Life"] = 13
				}
			}
		},
		["ew0315_bullet__meshfire_red_01"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1,
					["Duration"] = 10
				},
				["ParticleScale"] = {
					["ScaleX"] = 1.3,
					["ScaleY"] = 1.8,
					["ScaleRandomY"] = 60.0
				},
				["EmitterStatic"] = {
					["AirRes"] = 1.0
				},
				["ParticleVelocity"] = {
					["AllDirection"] = 0.0008,
					["DesignatedDirScale"] = 0.0008,
					["DiffusionX"] = 0.0004,
					["DiffusionY"] = 0.0004,
					["DiffusionZ"] = 0.0004
				},
				["ParticleData"] = {
					["Life"] = 42
				}
			}
		},
		["ew0315_bullet__meshfire_red_04"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 2,
					["Duration"] = 10
				},
				["ParticleScale"] = {
					["ScaleX"] = 3.9000000000000004,
					["ScaleY"] = 4.2,
					["ScaleRandomY"] = 60.0
				},
				["EmitterStatic"] = {
					["AirRes"] = 1.0
				},
				["ParticleVelocity"] = {
					["AllDirection"] = 0.0015,
					["DesignatedDirScale"] = 0.0006,
					["DiffusionX"] = 0.0004,
					["DiffusionY"] = 0.0004,
					["DiffusionZ"] = 0.0004
				},
				["ParticleData"] = {
					["Life"] = 48
				}
			}
		},
		["ew0315_bullet__glow01"] = {
			["off"] = true
		},
		["ew0315_ground__light"] = {
			["opacity"] = 0.7
		},
		["ew0315_bullet__grain_01"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 3.0
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.18,
					["ScaleY"] = 0.1
				}
			}
		},
		["cmn_hit_medium__back"] = {
			["off"] = true
		},
		["cmn_hit_medium__front"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 4.0,
					["ScaleY"] = 4.0,
					["ScaleZ"] = 4.0
				},
				["ParticleData"] = {
					["Life"] = 16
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
		["cmn_impact_tp09_00__shock"] = {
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
		["cmn_impact_tp09_00__shock02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0
				}
			},
			["opacity"] = 0.45
		},
		["cmn_impact_tp09_00__grain"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 30
				}
			}
		},
		["cmn_impact_tp09_00__glow"] = {
			["opacity"] = 0.6
		}
	},
	["shots"] = {
		["hitOnTarget"] = true,
		["trueAxes"] = true,
		["areaScale"] = 1.0
	}
}

