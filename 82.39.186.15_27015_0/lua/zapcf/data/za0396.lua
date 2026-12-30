-- oink.industries
-- lua source: lua/zapcf/data/za0396.lua
return {
	["key"] = "za0396",
	["pcf"] = "particles/zapcf_za0396_240993.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0396_240993_cmn_hit_medium__line",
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
		["cmn_impact_tp01_00__shock"] = {
			["system"] = "zapcf_za0396_240993_cmn_impact_tp01_00__shock",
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
		["cmn_impact_tp01_00__shock02"] = {
			["system"] = "zapcf_za0396_240993_cmn_impact_tp01_00__shock02",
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
		["cmn_impact_tp01_00__grain"] = {
			["system"] = "zapcf_za0396_240993_cmn_impact_tp01_00__grain",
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
		["cmn_impact_tp01_00__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0396/cmn_impact_tp01_00__glow_240993",
				["birth"] = 0.0,
				["life"] = 16.0,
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
				["soft"] = 1.0,
				["opacity"] = 1.0,
				["near"] = 5.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["cmn_ready_foot_tp01_01__uni"] = {
			["system"] = "zapcf_za0396_240993_cmn_ready_foot_tp01_01__uni",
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
		["cmn_ready_foot_tp01_01__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0396/cmn_ready_foot_tp01_01__light_240993",
				["birth"] = 0.0,
				["life"] = 0.0,
				["width"] = 2.4,
				["height"] = 2.4,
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
				["opacity"] = 1.0,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 15,
			["scaleFade"] = false
		},
		["ew0396_bullet__piece_of_energy"] = {
			["system"] = "zapcf_za0396_240993_ew0396_bullet__piece_of_energy",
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
		["ew0396_charge__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0396/ew0396_charge__glow_240993",
				["birth"] = 0.0,
				["life"] = 30.0,
				["width"] = 6.5,
				["height"] = 6.5,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 1.0,
						[3] = 1.0
					},
					[2] = {
						[1] = 0.8,
						[2] = 1.25,
						[3] = 1.25
					},
					[3] = {
						[1] = 0.9,
						[2] = 1.51,
						[3] = 1.51
					},
					[4] = {
						[1] = 1.0,
						[2] = 0.0,
						[3] = 0.0
					}
				},
				["cols"] = 4,
				["rows"] = 4,
				["frames"] = 16,
				["soft"] = 2.0,
				["opacity"] = 0.5,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = true
		},
		["ew0396_charge__grain"] = {
			["system"] = "zapcf_za0396_240993_ew0396_charge__grain",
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
		["ew0396_impact__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0396/ew0396_impact__glow_240993",
				["birth"] = 0.0,
				["life"] = 18.0,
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
				["soft"] = 1.0,
				["opacity"] = 1.0,
				["near"] = 5.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0396_impact__shock"] = {
			["system"] = "zapcf_za0396_240993_ew0396_impact__shock",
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
		["ew0396_impact__grain_Copy1"] = {
			["system"] = "zapcf_za0396_240993_ew0396_impact__grain_Copy1",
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
		["ew0396_impact__core"] = {
			["halo"] = {
				["material"] = "zapcf/za0396/ew0396_impact__core_240993",
				["birth"] = 0.0,
				["life"] = 10.0,
				["width"] = 3.0,
				["height"] = 3.0,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 1.0,
						[3] = 1.0
					},
					[2] = {
						[1] = 0.17,
						[2] = 0.56,
						[3] = 0.56
					},
					[3] = {
						[1] = 0.39,
						[2] = 0.28,
						[3] = 0.28
					},
					[4] = {
						[1] = 0.72,
						[2] = 0.11,
						[3] = 0.11
					},
					[5] = {
						[1] = 1.0,
						[2] = 0.0,
						[3] = 0.0
					}
				},
				["cols"] = 1,
				["rows"] = 1,
				["frames"] = 1,
				["soft"] = 1.0,
				["opacity"] = 1.0,
				["near"] = 4.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = true
		},
		["ew0396_impact__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0396/ew0396_impact__light_240993",
				["birth"] = 0.0,
				["life"] = 16.0,
				["width"] = 6.0,
				["height"] = 6.0,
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
				["opacity"] = 1.0,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		}
	},
	["tweaks"] = {
		["ew0396_charge__flash"] = {
			["opacity"] = 0.12
		},
		["ew0396_charge__trail_01"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 2.6,
					["ScaleY"] = 1.3,
					["ScaleZ"] = 4.0
				}
			}
		},
		["ew0396_charge__trail_02"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 2.1,
					["ScaleY"] = 1.05,
					["ScaleZ"] = 3.2
				}
			}
		},
		["ew0396_charge__trail_03"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 2.1,
					["ScaleY"] = 1.05,
					["ScaleZ"] = 3.2
				}
			}
		},
		["ew0396_charge__core"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 26
				}
			},
			["material"] = "zapcf/za0396/ew0396_charge__core_240993"
		},
		["cmn_ready_foot_tp01_01__light"] = {

		},
		["cmn_ready_foot_tp01_01__main"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 2.0
				}
			}
		},
		["ew0396_impact__light"] = {

		},
		["ew0396_impact__glow"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 4.0,
					["ScaleY"] = 4.0
				},
				["ParticleData"] = {
					["Life"] = 18
				}
			},
			["opacity"] = 1.0
		},
		["ew0396_impact__shock"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 2.0
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.4,
					["ScaleY"] = 1.2
				},
				["ParticleData"] = {
					["Life"] = 11
				}
			}
		},
		["cmn_impact_tp01_00__shock"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0
				},
				["ShapeInfo"] = {
					["VolumeSurfacePosRand"] = 0.3
				},
				["ParticleVelocity"] = {
					["VelRandom"] = 45.0
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.15,
					["ScaleY"] = 0.5
				},
				["ParticleData"] = {
					["Life"] = 9,
					["LifeRandom"] = 15
				}
			}
		},
		["cmn_impact_tp01_00__glow"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 2.6,
					["ScaleY"] = 2.6
				},
				["ParticleData"] = {
					["Life"] = 16
				}
			},
			["opacity"] = 1.0
		},
		["ew0396_charge__core_start"] = {
			["material"] = "zapcf/za0396/ew0396_charge__core_start_240993"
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
			["material"] = "zapcf/za0396/cmn_hit_medium__back_240993"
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
		["cmn_impact_tp01_00__shock02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0
				}
			},
			["opacity"] = 0.45
		},
		["cmn_impact_tp01_00__grain"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 30
				}
			}
		},
		["ew0396_charge__glow"] = {
			["opacity"] = 0.5
		},
		["ew0396_charge__grain"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0
				},
				["ParticleData"] = {
					["Life"] = 16
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.04
				}
			}
		},
		["ew0396_impact__grain_Copy1"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 12.0
				}
			}
		}
	}
}

