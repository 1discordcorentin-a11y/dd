-- oink.industries
-- lua source: lua/zapcf/data/za0053.lua
return {
	["key"] = "za0053",
	["pcf"] = "particles/zapcf_za0053_238593.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0053_238593_cmn_hit_medium__line",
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
			["system"] = "zapcf_za0053_238593_cmn_impact_tp09_00__shock",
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
			["system"] = "zapcf_za0053_238593_cmn_impact_tp09_00__shock02",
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
			["system"] = "zapcf_za0053_238593_cmn_impact_tp09_00__grain",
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
				["material"] = "zapcf/za0053/cmn_impact_tp09_00__glow_238593",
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
			["system"] = "zapcf_za0053_238593_cmn_ready_foot_tp09_01__uni",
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
		["cmn_ready_foot_tp09_01__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0053/cmn_ready_foot_tp09_01__light_238593",
				["birth"] = 0.0,
				["life"] = 0.0,
				["width"] = 3.5,
				["height"] = 3.5,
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
				["opacity"] = 0.7,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 15,
			["scaleFade"] = false
		},
		["ew0053_bullet__pos"] = {
			["system"] = "zapcf_za0053_238593_ew0053_bullet__pos",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 60,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = true,
			["scaleFade"] = true,
			["camCp"] = false
		},
		["ew0053_charge__tubu_col"] = {
			["system"] = "zapcf_za0053_238593_ew0053_charge__tubu_col",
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
		["ew0053_charge__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0053/ew0053_charge__light_238593",
				["birth"] = 0.0,
				["life"] = 60.0,
				["width"] = 7.0,
				["height"] = 7.0,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 0.0,
						[3] = 0.0
					},
					[2] = {
						[1] = 0.2,
						[2] = 0.43880600000000003,
						[3] = 0.43880600000000003
					},
					[3] = {
						[1] = 0.67,
						[2] = 1.0,
						[3] = 1.0
					},
					[4] = {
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
					}
				},
				["cols"] = 1,
				["rows"] = 1,
				["frames"] = 1,
				["soft"] = 0.0,
				["opacity"] = 1.2,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0053_charge__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0053/ew0053_charge__glow_238593",
				["birth"] = 0.0,
				["life"] = 60.0,
				["width"] = 5.0,
				["height"] = 5.0,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 1.0,
						[3] = 1.0
					},
					[2] = {
						[1] = 0.66,
						[2] = 1.0,
						[3] = 1.0
					},
					[3] = {
						[1] = 1.0,
						[2] = 0.0,
						[3] = 0.0
					}
				},
				["cols"] = 8,
				["rows"] = 4,
				["frames"] = 32,
				["soft"] = 1.0,
				["opacity"] = 0.6,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = true
		},
		["ew0053_muzzle__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0053/ew0053_muzzle__glow_238593",
				["birth"] = 0.0,
				["life"] = 0.0,
				["width"] = 5.0,
				["height"] = 5.0,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 1.0,
						[3] = 1.0
					}
				},
				["cols"] = 1,
				["rows"] = 1,
				["frames"] = 1,
				["soft"] = 1.0,
				["opacity"] = 0.7,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 20,
			["scaleFade"] = true
		},
		["ew0053_muzzle__flash"] = {
			["halo"] = {
				["material"] = "zapcf/za0053/ew0053_muzzle__flash_238593",
				["birth"] = 0.0,
				["life"] = 26.0,
				["width"] = 4.6,
				["height"] = 4.6,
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
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0053_muzzle__fire_shock"] = {
			["system"] = "zapcf_za0053_238593_ew0053_muzzle__fire_shock",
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
		["ew0053_muzzle__fire_spark"] = {
			["system"] = "zapcf_za0053_238593_ew0053_muzzle__fire_spark",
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
		["ew0053_muzzle__start_fire"] = {
			["system"] = "zapcf_za0053_238593_ew0053_muzzle__start_fire",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 0,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0053_muzzle__start_fire_spark"] = {
			["system"] = "zapcf_za0053_238593_ew0053_muzzle__start_fire_spark",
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
		["ew0053_muzzle__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0053/ew0053_muzzle__light_238593",
				["birth"] = 0.0,
				["life"] = 20.0,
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
				["opacity"] = 1.2,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0053_muzzle__light_Copy1"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0053/ew0053_muzzle__light_copy1_238593",
				["birth"] = 0.0,
				["life"] = 0.0,
				["width"] = 7.5,
				["height"] = 7.5,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 1.0,
						[3] = 1.0
					}
				},
				["force"] = {
					[1] = {
						[1] = 0.66,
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
				["opacity"] = 1.2,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 24,
			["scaleFade"] = false
		}
	},
	["tweaks"] = {
		["ew0053_bullet__fire_mesh"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.95,
					["ScaleZ"] = 0.95
				},
				["ParticleData"] = {
					["Life"] = 34
				}
			},
			["material"] = "zapcf/za0053/ew0053_bullet__fire_mesh_238593"
		},
		["ew0053_bullet__fire_sprite_tate"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.95,
					["ScaleY"] = 1.35
				},
				["Emission"] = {
					["Interval"] = 8
				}
			},
			["material"] = "zapcf/za0053/ew0053_bullet__fire_sprite_tate_238593"
		},
		["ew0053_bullet__fire_sprite_yoko"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.95,
					["ScaleY"] = 1.35
				},
				["Emission"] = {
					["Interval"] = 12
				}
			},
			["material"] = "zapcf/za0053/ew0053_bullet__fire_sprite_yoko_238593"
		},
		["ew0053_charge__aura_Copy1_Copy1_Copy1"] = {
			["material"] = "zapcf/za0053/ew0053_charge__aura_copy1_copy1_copy1_238593"
		},
		["ew0053_charge__tubu_col"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 10
				}
			}
		},
		["ew0053_muzzle__start_fire"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 10
				},
				["ShapeInfo"] = {
					["NumDivideCircle"] = 1,
					["SweepLongitude"] = 3.141592653589793
				},
				["ParticleVelocity"] = {
					["DesignatedDirY"] = 0.9,
					["DiffusionX"] = 0.02,
					["DiffusionZ"] = 0.0,
					["XZDiffusion"] = 0.018
				},
				["ParticleScale"] = {
					["ScaleX"] = 1.0,
					["ScaleY"] = 1.55
				},
				["ParticleData"] = {
					["Life"] = 18
				},
				["EmitterInfo"] = {
					["TransY"] = 0.25
				}
			}
		},
		["ew0053_muzzle__start_fire_spark"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 70
				}
			}
		},
		["ew0053_muzzle__fire_shock"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 7,
					["Interval"] = 14
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.4,
					["ScaleY"] = 1.0
				},
				["ParticleVelocity"] = {
					["DesignatedDirY"] = 1.6
				},
				["ShapeInfo"] = {
					["NumDivideCircle"] = 1,
					["SweepLongitude"] = 3.455751918948773,
					["SweepStart"] = 3.141592653589793
				}
			}
		},
		["ew0053_charge__glow"] = {
			["opacity"] = 0.6
		},
		["ew0053_muzzle__glow"] = {
			["opacity"] = 0.7
		},
		["ew0053_bullet__tubu_col"] = {
			["off"] = true
		},
		["cmn_ready_foot_tp09_01__light"] = {
			["opacity"] = 0.7
		},
		["ew0053_charge__light"] = {
			["opacity"] = 1.2
		},
		["ew0053_muzzle__light"] = {
			["opacity"] = 1.2
		},
		["ew0053_muzzle__light_Copy1"] = {
			["opacity"] = 1.2
		},
		["ew0053_muzzle__flash"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 4.6,
					["ScaleY"] = 4.6
				},
				["ParticleData"] = {
					["Life"] = 26
				},
				["EmitterInfo"] = {
					["TransZ"] = 0.4
				}
			}
		},
		["ew0053_muzzle__wind"] = {
			["off"] = true
		},
		["ew0053_muzzle__dist"] = {
			["off"] = true
		},
		["ew0053_bullet__fire_0f"] = {
			["material"] = "zapcf/za0053/ew0053_bullet__fire_0f_238593"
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
			["material"] = "zapcf/za0053/cmn_hit_medium__back_238593"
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
		["speedScale"] = 1.35,
		["range"] = 400
	}
}

