-- oink.industries
-- lua source: lua/zapcf/data/za0400.lua
return {
	["key"] = "za0400",
	["pcf"] = "particles/zapcf_za0400_431459.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0400_431459_cmn_hit_medium__line",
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
		["cmn_impact_tp16_00__shock"] = {
			["system"] = "zapcf_za0400_431459_cmn_impact_tp16_00__shock",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 0,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["cmn_impact_tp16_00__shock02"] = {
			["system"] = "zapcf_za0400_431459_cmn_impact_tp16_00__shock02",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 0,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["cmn_impact_tp16_00__grain"] = {
			["system"] = "zapcf_za0400_431459_cmn_impact_tp16_00__grain",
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
		["cmn_impact_tp16_00__glow"] = {
			["halo"] = {
				["lift"] = 0.5,
				["front"] = true,
				["material"] = "zapcf/za0400/cmn_impact_tp16_00__glow_431459",
				["birth"] = 7.0,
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
		["cmn_ready_foot_tp16_01__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0400/cmn_ready_foot_tp16_01__light_431459",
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
				["opacity"] = 0.6,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 15,
			["scaleFade"] = false
		},
		["cmn_ready_foot_tp16_01__uni_Copy1"] = {
			["system"] = "zapcf_za0400_431459_cmn_ready_foot_tp16_01__uni_Copy1",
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
		["ew0400_claw__grain_0"] = {
			["system"] = "zapcf_za0400_431459_ew0400_claw__grain_0",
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
		["ew0400_claw__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0400/ew0400_claw__light_431459",
				["birth"] = 0.0,
				["life"] = 23.0,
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
				["opacity"] = 0.45,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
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
					["Life"] = 12
				},
				["ParticleScale"] = {
					["ScaleX"] = 2.6,
					["ScaleY"] = 2.6,
					["ScaleZ"] = 2.6
				}
			},
			["material"] = "zapcf/za0400/cmn_hit_medium__back_431459"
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
			["material"] = "zapcf/za0400/cmn_hit_medium__front_431459"
		},
		["cmn_hit_medium__line"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.05,
					["ScaleY"] = 1.3
				}
			}
		},
		["cmn_impact_tp16_00__glow"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 7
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
		["ew0400_claw__light"] = {
			["opacity"] = 0.45
		},
		["ew0400_claw__slash_main"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.0,
					["ScaleY"] = 0.8,
					["ScaleZ"] = 1.0
				}
			},
			["material"] = "zapcf/za0400/ew0400_claw__slash_main_431459"
		},
		["ew0400_claw__slash_main_Copy1"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.96,
					["ScaleY"] = 0.95,
					["ScaleZ"] = 0.96
				}
			}
		},
		["cmn_ready_foot_tp16_01__light"] = {
			["opacity"] = 0.6
		},
		["ew0400_claw__grain_0"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 16
				}
			}
		},
		["cmn_impact_tp16_00__shock"] = {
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
		["cmn_impact_tp16_00__shock02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0
				}
			},
			["opacity"] = 0.45
		},
		["cmn_impact_tp16_00__grain"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 30
				}
			}
		}
	},
	["shots"] = {
		["center"] = {0, 0, 0.9},
		["hitOnTarget"] = true
	}
}

