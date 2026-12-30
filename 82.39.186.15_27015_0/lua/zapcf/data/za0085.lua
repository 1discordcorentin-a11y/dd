-- oink.industries
-- lua source: lua/zapcf/data/za0085.lua
return {
	["key"] = "za0085",
	["pcf"] = "particles/zapcf_za0085_239824.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0085_239824_cmn_hit_medium__line",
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
		["cmn_impact_tp12_00__shock"] = {
			["system"] = "zapcf_za0085_239824_cmn_impact_tp12_00__shock",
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
		["cmn_impact_tp12_00__shock02"] = {
			["system"] = "zapcf_za0085_239824_cmn_impact_tp12_00__shock02",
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
		["cmn_impact_tp12_00__grain"] = {
			["system"] = "zapcf_za0085_239824_cmn_impact_tp12_00__grain",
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
		["cmn_impact_tp12_00__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0085/cmn_impact_tp12_00__glow_239824",
				["birth"] = 0.0,
				["life"] = 44.0,
				["width"] = 6.0,
				["height"] = 6.0,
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
		["cmn_ready_foot_tp12_01__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0085/cmn_ready_foot_tp12_01__light_239824",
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
				["opacity"] = 1.0,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 15,
			["scaleFade"] = false
		},
		["ew0085_bullet__core01"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0085/ew0085_bullet__core01_239824",
				["birth"] = 0.0,
				["life"] = 10.0,
				["width"] = 5.0,
				["height"] = 5.0,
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
			["follow"] = 2,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 0,
			["scaleFade"] = false
		},
		["ew0085_bullet__giza_out"] = {
			["system"] = "zapcf_za0085_239824_ew0085_bullet__giza_out",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 0,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0085_bullet__hibana01"] = {
			["system"] = "zapcf_za0085_239824_ew0085_bullet__hibana01",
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
		["ew0085_bullet__hibana02"] = {
			["system"] = "zapcf_za0085_239824_ew0085_bullet__hibana02",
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
		["ew0085_bullet__grain_start"] = {
			["system"] = "zapcf_za0085_239824_ew0085_bullet__grain_start",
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
		["ew0085_charge__core"] = {
			["system"] = "zapcf_za0085_239824_ew0085_charge__core",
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
		["ew0085_charge__thunder"] = {
			["system"] = "zapcf_za0085_239824_ew0085_charge__thunder",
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
		["ew0085_charge__particle"] = {
			["system"] = "zapcf_za0085_239824_ew0085_charge__particle",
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
		["ew0085_muzzle__shock"] = {
			["system"] = "zapcf_za0085_239824_ew0085_muzzle__shock",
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
		["ew0085_muzzle__core"] = {
			["halo"] = {
				["material"] = "zapcf/za0085/ew0085_muzzle__core_239824",
				["birth"] = 0.0,
				["life"] = 60.0,
				["width"] = 1.5,
				["height"] = 1.5,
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
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0085_muzzle__hibana"] = {
			["system"] = "zapcf_za0085_239824_ew0085_muzzle__hibana",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		}
	},
	["tweaks"] = {
		["ew0085_bullet__lightning_main"] = {
			["fields"] = {
				["EmitterInfo"] = {
					["RotateX"] = 0.0,
					["RotateZ"] = 0.0
				},
				["ShapeInfo"] = {
					["SweepStart"] = 0.35,
					["SweepStartRandom"] = 1,
					["DivideEmit"] = true
				},
				["ParticleVelocity"] = {
					["DesignatedDirX"] = 0.0,
					["DesignatedDirY"] = 1.0,
					["DesignatedDirZ"] = 0.0,
					["DesignatedDirScale"] = 0.04,
					["AllDirection"] = 0.05,
					["VelRandom"] = 25.0
				},
				["ParticleScale"] = {
					["ScaleX"] = 2.3,
					["ScaleY"] = 10.0,
					["ScaleZ"] = 2.3
				},
				["Emission"] = {
					["Duration"] = 28
				},
				["ParticleData"] = {
					["Life"] = 18
				}
			}
		},
		["ew0085_bullet__lightning_main_start"] = {
			["fields"] = {
				["EmitterInfo"] = {
					["RotateX"] = 0.0,
					["RotateZ"] = 0.0
				},
				["ShapeInfo"] = {
					["SweepStart"] = 0.35,
					["SweepStartRandom"] = 1
				},
				["ParticleVelocity"] = {
					["DesignatedDirX"] = 0.0,
					["DesignatedDirY"] = 1.0,
					["DesignatedDirZ"] = 0.0,
					["DesignatedDirScale"] = 0.04,
					["AllDirection"] = 0.05,
					["VelRandom"] = 25.0
				},
				["ParticleScale"] = {
					["ScaleX"] = 4.5,
					["ScaleY"] = 13.0,
					["ScaleZ"] = 4.5
				}
			}
		},
		["ew0085_bullet__lightning_skiny01"] = {
			["fields"] = {
				["EmitterInfo"] = {
					["RotateX"] = 0.0,
					["RotateZ"] = 0.0
				},
				["ShapeInfo"] = {
					["SweepStart"] = 0.35,
					["SweepStartRandom"] = 1,
					["DivideEmit"] = true
				},
				["ParticleVelocity"] = {
					["DesignatedDirX"] = 0.0,
					["DesignatedDirY"] = 1.0,
					["DesignatedDirZ"] = 0.0,
					["DesignatedDirScale"] = 0.04,
					["AllDirection"] = 0.05,
					["VelRandom"] = 25.0
				},
				["ParticleScale"] = {
					["ScaleX"] = 1.5,
					["ScaleY"] = 5.5,
					["ScaleZ"] = 1.5
				},
				["Emission"] = {
					["Duration"] = 28
				},
				["ParticleData"] = {
					["Life"] = 18
				}
			}
		},
		["ew0085_bullet__lightning_skiny02"] = {
			["fields"] = {
				["EmitterInfo"] = {
					["RotateX"] = 0.0,
					["RotateZ"] = 0.0
				},
				["ShapeInfo"] = {
					["SweepStart"] = 0.35,
					["SweepStartRandom"] = 1,
					["DivideEmit"] = true
				},
				["ParticleVelocity"] = {
					["DesignatedDirX"] = 0.0,
					["DesignatedDirY"] = 1.0,
					["DesignatedDirZ"] = 0.0,
					["DesignatedDirScale"] = 0.04,
					["AllDirection"] = 0.05,
					["VelRandom"] = 25.0
				},
				["ParticleScale"] = {
					["ScaleX"] = 2.6,
					["ScaleY"] = 5.5,
					["ScaleZ"] = 1.3
				},
				["Emission"] = {
					["Duration"] = 28
				},
				["ParticleData"] = {
					["Life"] = 18
				}
			}
		},
		["ew0085_bullet__thunder_sphere01"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 6.2,
					["ScaleY"] = 5.4,
					["ScaleZ"] = 6.2
				},
				["Emission"] = {
					["Start"] = 2
				}
			}
		},
		["ew0085_bullet__thunder_sphere02"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 6.2,
					["ScaleY"] = 5.4,
					["ScaleZ"] = 6.2
				}
			}
		},
		["ew0085_bullet__giza_out"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.7,
					["ScaleY"] = 1.35
				},
				["Emission"] = {
					["Rate"] = 3.0,
					["Start"] = 1
				}
			}
		},
		["cmn_impact_tp12_00__glow"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 6.0,
					["ScaleY"] = 6.0
				},
				["ParticleData"] = {
					["Life"] = 44
				},
				["EmitterInfo"] = {
					["TransZ"] = 0.0
				}
			},
			["opacity"] = 1.0
		},
		["ew0085_muzzle__core"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.5,
					["ScaleY"] = 1.5
				}
			},
			["opacity"] = 1.0
		},
		["cmn_ready_foot_tp12_01__light"] = {

		},
		["cmn_ready_foot_tp12_01__main"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 2.0
				}
			}
		},
		["ew0085_bullet__core01"] = {

		},
		["ew0085_muzzle__core_shock_start"] = {
			["off"] = true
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
			["material"] = "zapcf/za0085/cmn_hit_medium__back_239824"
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
		["cmn_impact_tp12_00__shock"] = {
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
		["cmn_impact_tp12_00__shock02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0
				}
			},
			["opacity"] = 0.45
		},
		["cmn_impact_tp12_00__grain"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 30
				}
			}
		}
	}
}

