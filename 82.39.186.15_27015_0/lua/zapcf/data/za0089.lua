-- oink.industries
-- lua source: lua/zapcf/data/za0089.lua
return {
	["key"] = "za0089",
	["pcf"] = "particles/zapcf_za0089_238605.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0089_238605_cmn_hit_medium__line",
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
		["cmn_impact_tp04_00__shock"] = {
			["system"] = "zapcf_za0089_238605_cmn_impact_tp04_00__shock",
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
		["cmn_impact_tp04_00__shock02"] = {
			["system"] = "zapcf_za0089_238605_cmn_impact_tp04_00__shock02",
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
		["cmn_impact_tp04_00__grain"] = {
			["system"] = "zapcf_za0089_238605_cmn_impact_tp04_00__grain",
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
		["cmn_impact_tp04_00__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0089/cmn_impact_tp04_00__glow_238605",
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
		["ew0089_bullet__C_shockwave01"] = {
			["system"] = "zapcf_za0089_238605_ew0089_bullet__C_shockwave01",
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
		["ew0089_bullet__C_shockwave01_Copy1"] = {
			["system"] = "zapcf_za0089_238605_ew0089_bullet__C_shockwave01_Copy1",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0089_bullet__smoke"] = {
			["system"] = "zapcf_za0089_238605_ew0089_bullet__smoke",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0089_bullet__shock_oneshot"] = {
			["system"] = "zapcf_za0089_238605_ew0089_bullet__shock_oneshot",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0089_bullet__durt_Copy1"] = {
			["system"] = "zapcf_za0089_238605_ew0089_bullet__durt_Copy1",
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
		["ew0089_bullet__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0089/ew0089_bullet__light_238605",
				["birth"] = 0.0,
				["life"] = 52.0,
				["width"] = 11.0,
				["height"] = 11.0,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 1.0,
						[3] = 1.0
					},
					[2] = {
						[1] = 0.82,
						[2] = 1.0,
						[3] = 1.0
					},
					[3] = {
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
				["opacity"] = 0.3,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0089_bullet__tubu_s"] = {
			["system"] = "zapcf_za0089_238605_ew0089_bullet__tubu_s",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0089_charge__smoke02_Copy1"] = {
			["system"] = "zapcf_za0089_238605_ew0089_charge__smoke02_Copy1",
			["follow"] = 1,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 32,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0089_charge__durt"] = {
			["system"] = "zapcf_za0089_238605_ew0089_charge__durt",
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
		["ew0089_charge__C_shockwave01_Copy1_Copy1"] = {
			["system"] = "zapcf_za0089_238605_ew0089_charge__C_shockwave01_Copy1_Copy1",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		}
	},
	["tweaks"] = {
		["cmn_ready_foot_tp04_01__main"] = {
			["fields"] = {
				["Emission"] = {
					["IsOneTime"] = 1,
					["Duration"] = 60
				},
				["ParticleData"] = {
					["Life"] = 30
				}
			}
		},
		["cmn_ready_foot_tp04_01__uni"] = {
			["fields"] = {
				["Emission"] = {
					["IsOneTime"] = 1,
					["Duration"] = 50
				},
				["ParticleData"] = {
					["Life"] = 36
				}
			}
		},
		["ew0089_charge__smoke02_Copy1"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["NumDivideCircle"] = 1
				},
				["EmitterInfo"] = {
					["TransY"] = 0.45
				},
				["EmitterStatic"] = {
					["RotateInitRandZ"] = 0.0
				}
			},
			["opacity"] = 0.35
		},
		["ew0089_charge__C_shockwave01_Copy1_Copy1"] = {
			["fields"] = {
				["EmitterInfo"] = {
					["TransY"] = 0.0
				},
				["ShapeInfo"] = {
					["NumDivideCircle"] = 3
				},
				["ParticleData"] = {
					["Life"] = 18
				}
			}
		},
		["ew0089_bullet__C_shockwave01"] = {
			["fields"] = {
				["EmitterInfo"] = {
					["TransY"] = 0.3
				},
				["ShapeInfo"] = {
					["NumDivideCircle"] = 4
				},
				["ParticleScale"] = {
					["ScaleY"] = 2.6
				}
			}
		},
		["ew0089_bullet__C_shockwave01_Copy1"] = {
			["fields"] = {
				["EmitterInfo"] = {
					["TransY"] = 0.3
				},
				["ShapeInfo"] = {
					["NumDivideCircle"] = 4
				},
				["ParticleScale"] = {
					["ScaleY"] = 2.6
				}
			}
		},
		["ew0089_bullet__shock_oneshot"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 24
				},
				["ShapeInfo"] = {
					["NumDivideCircle"] = 1
				},
				["ParticleData"] = {
					["Life"] = 10
				},
				["ParticleScale"] = {
					["ScaleY"] = 1.85
				}
			}
		},
		["ew0089_bullet__ring_main"] = {
			["fields"] = {
				["Emission"] = {
					["Interval"] = 6,
					["Duration"] = 37
				},
				["ParticleScale"] = {
					["ScaleX"] = 7.3,
					["ScaleZ"] = 7.3
				}
			}
		},
		["ew0089_bullet__ring_main2"] = {
			["fields"] = {
				["Emission"] = {
					["Interval"] = 6,
					["Duration"] = 37
				}
			}
		},
		["ew0089_bullet__glow"] = {
			["material"] = "zapcf/za0089/ew0089_bullet__glow_238605"
		},
		["ew0089_bullet__ring_wave"] = {
			["material"] = "zapcf/za0089/ew0089_bullet__ring_wave_238605"
		},
		["ew0089_bullet__smoke"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 5.0
				},
				["EmitterInfo"] = {
					["TransY"] = 0.15
				}
			},
			["opacity"] = 0.85
		},
		["ew0089_bullet__light"] = {
			["opacity"] = 0.3
		},
		["ew0089_bullet__foot_smoke"] = {
			["fields"] = {
				["EmitterInfo"] = {
					["TransY"] = 0.12
				},
				["ParticleScale"] = {
					["ScaleX"] = 5.0,
					["ScaleY"] = 1.0,
					["ScaleZ"] = 5.0
				}
			}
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
			["material"] = "zapcf/za0089/cmn_hit_medium__back_238605"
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
		["cmn_impact_tp04_00__shock"] = {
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
		["cmn_impact_tp04_00__shock02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0
				}
			},
			["opacity"] = 0.45
		},
		["cmn_impact_tp04_00__grain"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 30
				}
			}
		},
		["cmn_impact_tp04_00__glow"] = {
			["opacity"] = 0.6
		}
	},
	["shots"] = {
		["areaScale"] = 1.47
	}
}

