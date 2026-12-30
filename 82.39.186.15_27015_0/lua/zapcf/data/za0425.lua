-- oink.industries
-- lua source: lua/zapcf/data/za0425.lua
return {
	["key"] = "za0425",
	["pcf"] = "particles/zapcf_za0425_461742.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0425_461742_cmn_hit_medium__line",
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
		["cmn_impact_tp07_00__shock"] = {
			["system"] = "zapcf_za0425_461742_cmn_impact_tp07_00__shock",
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
		["cmn_impact_tp07_00__shock02"] = {
			["system"] = "zapcf_za0425_461742_cmn_impact_tp07_00__shock02",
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
		["cmn_impact_tp07_00__grain"] = {
			["system"] = "zapcf_za0425_461742_cmn_impact_tp07_00__grain",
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
		["cmn_impact_tp07_00__glow"] = {
			["halo"] = {
				["lift"] = 0.5,
				["front"] = true,
				["material"] = "zapcf/za0425/cmn_impact_tp07_00__glow_461742",
				["birth"] = 3.0,
				["life"] = 7.0,
				["width"] = 1.7,
				["height"] = 1.7,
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
		["cmn_ready_foot_tp07_01__uni"] = {
			["system"] = "zapcf_za0425_461742_cmn_ready_foot_tp07_01__uni",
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
		["ew0425_attack__fire_Copy1"] = {
			["system"] = "zapcf_za0425_461742_ew0425_attack__fire_Copy1",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0425_attack__fire_Copy1_Copy1"] = {
			["system"] = "zapcf_za0425_461742_ew0425_attack__fire_Copy1_Copy1",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0425_attack__fire"] = {
			["system"] = "zapcf_za0425_461742_ew0425_attack__fire",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0425_attack__dust_Copy1"] = {
			["system"] = "zapcf_za0425_461742_ew0425_attack__dust_Copy1",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 40,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0425_attack__dust"] = {
			["system"] = "zapcf_za0425_461742_ew0425_attack__dust",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 40,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0425_attack__shock_ground01"] = {
			["system"] = "zapcf_za0425_461742_ew0425_attack__shock_ground01",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 0,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0425_attack__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0425/ew0425_attack__light_461742",
				["birth"] = 0.0,
				["life"] = 40.0,
				["width"] = 4.0,
				["height"] = 4.0,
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
						[1] = 0.32,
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
				["opacity"] = 0.35,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 15,
			["scaleFade"] = false
		},
		["ew0425_warp_main__shock01"] = {
			["system"] = "zapcf_za0425_461742_ew0425_warp_main__shock01",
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
		["ew0425_warp_main__dust"] = {
			["system"] = "zapcf_za0425_461742_ew0425_warp_main__dust",
			["follow"] = 1,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 40,
			["continuous"] = 1,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		}
	},
	["tweaks"] = {
		["cmn_hit_medium__back"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 3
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
			["material"] = "zapcf/za0425/cmn_hit_medium__back_461742"
		},
		["cmn_hit_medium__front"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 3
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
			["material"] = "zapcf/za0425/cmn_hit_medium__front_461742"
		},
		["cmn_hit_medium__line"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.05,
					["ScaleY"] = 1.3
				}
			}
		},
		["cmn_impact_tp07_00__glow"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 3
				},
				["ParticleData"] = {
					["Life"] = 7
				},
				["ParticleScale"] = {
					["ScaleX"] = 1.7,
					["ScaleY"] = 1.7,
					["ScaleZ"] = 1.7
				}
			},
			["opacity"] = 1.0
		},
		["ew0425_attack__fire"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 2.9,
					["ScaleY"] = 3.2,
					["ScaleZ"] = 2.9
				},
				["ParticleData"] = {
					["Life"] = 19
				},
				["EmitterInfo"] = {
					["TransZ"] = 0.6,
					["TransY"] = -0.2
				},
				["Emission"] = {
					["Rate"] = 2
				}
			}
		},
		["ew0425_attack__fire_Copy1"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.05,
					["ScaleY"] = 3.0,
					["ScaleZ"] = 1.05
				},
				["ParticleData"] = {
					["Life"] = 27
				},
				["EmitterInfo"] = {
					["TransZ"] = 0.95,
					["TransY"] = -0.2
				}
			}
		},
		["ew0425_attack__fire_Copy1_Copy1"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.5,
					["ScaleY"] = 2.6,
					["ScaleZ"] = 1.5
				},
				["EmitterInfo"] = {
					["TransZ"] = 0.5,
					["TransY"] = -0.2
				}
			}
		},
		["ew0425_warp_main__ground"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.21,
					["ScaleY"] = 0.4,
					["ScaleZ"] = 0.56
				}
			},
			["material"] = "zapcf/za0425/ew0425_warp_main__ground_461742"
		},
		["ew0425_attack__light"] = {
			["opacity"] = 0.35
		},
		["cmn_impact_tp07_00__shock"] = {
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
		["cmn_impact_tp07_00__shock02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0
				}
			},
			["opacity"] = 0.45
		},
		["cmn_impact_tp07_00__grain"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 30
				}
			}
		}
	},
	["shots"] = {
		["hitOnTarget"] = true
	}
}

