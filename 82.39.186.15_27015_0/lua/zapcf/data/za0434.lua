-- oink.industries
-- lua source: lua/zapcf/data/za0434.lua
return {
	["key"] = "za0434",
	["pcf"] = "particles/zapcf_za0434_432800.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0434_432800_cmn_hit_medium__line",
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
		["cmn_ready_foot_tp15_01__uni"] = {
			["system"] = "zapcf_za0434_432800_cmn_ready_foot_tp15_01__uni",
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
		["ew0434_bullet__shippo"] = {
			["system"] = "zapcf_za0434_432800_ew0434_bullet__shippo",
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 24,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = true,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0434_bullet__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0434/ew0434_bullet__glow_432800",
				["birth"] = 0.0,
				["life"] = 0.0,
				["width"] = 4.0,
				["height"] = 4.0,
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
				["soft"] = 2.0,
				["opacity"] = 1.0,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = true
		},
		["ew0434_bullet__ao"] = {
			["halo"] = {
				["material"] = "zapcf/za0434/ew0434_bullet__ao_432800",
				["birth"] = 0.0,
				["life"] = 0.0,
				["width"] = 4.0,
				["height"] = 4.0,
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
				["opacity"] = 1.0,
				["near"] = 3.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = true
		},
		["ew0434_bullet__yoko"] = {
			["system"] = "zapcf_za0434_432800_ew0434_bullet__yoko",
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
		["ew0434_charge__fire_spark"] = {
			["system"] = "zapcf_za0434_432800_ew0434_charge__fire_spark",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 20,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0434_charge__grain_m_Copy1"] = {
			["system"] = "zapcf_za0434_432800_ew0434_charge__grain_m_Copy1",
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
		["ew0434_charge__grain_m_Copy1_Copy1"] = {
			["system"] = "zapcf_za0434_432800_ew0434_charge__grain_m_Copy1_Copy1",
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
		["ew0434_impact__fire_Copy1"] = {
			["system"] = "zapcf_za0434_432800_ew0434_impact__fire_Copy1",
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
		["ew0434_impact__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0434/ew0434_impact__glow_432800",
				["birth"] = 0.0,
				["life"] = 34.0,
				["width"] = 7.0,
				["height"] = 7.0,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 1.0,
						[3] = 1.0
					},
					[2] = {
						[1] = 0.15,
						[2] = 1.19,
						[3] = 1.19
					},
					[3] = {
						[1] = 1.0,
						[2] = 0.7,
						[3] = 0.7
					}
				},
				["cols"] = 8,
				["rows"] = 4,
				["frames"] = 32,
				["soft"] = 2.0,
				["opacity"] = 1.0,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = true
		},
		["ew0434_impact__grain00"] = {
			["system"] = "zapcf_za0434_432800_ew0434_impact__grain00",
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
		["ew0434_sign__grain_m_Copy1"] = {
			["system"] = "zapcf_za0434_432800_ew0434_sign__grain_m_Copy1",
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
		["ew0434_sign__fire_spark"] = {
			["system"] = "zapcf_za0434_432800_ew0434_sign__fire_spark",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 20,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		}
	},
	["tweaks"] = {
		["ew0434_charge__dist_Copy1"] = {
			["off"] = true
		},
		["ew0434_sign__dist"] = {
			["off"] = true
		},
		["ew0434_impact__fire_Copy1"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["Emission"] = {
					["Rate"] = 5
				},
				["ParticleScale"] = {
					["ScaleX"] = 1.9,
					["ScaleY"] = 2.4
				},
				["EmitterInfo"] = {
					["TransY"] = 0.3,
					["TransZ"] = -0.52
				}
			},
			["material"] = "zapcf/za0434/ew0434_impact__fire_copy1_432800"
		},
		["ew0434_impact__Emitter1"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1,
					["VolumeRadiusX"] = 0.5,
					["VolumeRadiusZ"] = 0.5
				},
				["Emission"] = {
					["Rate"] = 2
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.6,
					["ScaleY"] = 0.68,
					["ScaleZ"] = 0.6
				}
			},
			["material"] = "zapcf/za0434/ew0434_impact__emitter1_432800"
		},
		["ew0434_impact__toge"] = {
			["fields"] = {
				["ParticleVelocity"] = {
					["AllDirection"] = 0.2,
					["DesignatedDirScale"] = 0.04
				},
				["ParticleData"] = {
					["Life"] = 9
				},
				["Emission"] = {
					["Rate"] = 2
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.42,
					["ScaleY"] = 5.5
				},
				["ShapeInfo"] = {
					["NumDivideCircle"] = 3
				}
			},
			["material"] = "zapcf/za0434/ew0434_impact__toge_432800"
		},
		["ew0434_impact__rock_l"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["Emission"] = {
					["Rate"] = 1
				},
				["ParticleData"] = {
					["Life"] = 55
				},
				["ParticleScale"] = {
					["ScaleX"] = 1.2,
					["ScaleY"] = 1.2,
					["ScaleZ"] = 0.9
				}
			}
		},
		["ew0434_impact__glow"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 7,
					["ScaleY"] = 7
				},
				["EmitterInfo"] = {
					["TransY"] = 0.45,
					["TransZ"] = -0.78
				}
			},
			["material"] = "zapcf/za0434/ew0434_impact__glow_432800"
		},
		["ew0434_charge__wind_Copy2_Copy1_Copy1_Copy1_Copy1"] = {
			["material"] = "zapcf/za0434/ew0434_charge__wind_copy2_copy1_copy1_copy1_copy1_432800"
		},
		["ew0434_sign__wind_Copy1"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleY"] = 2.2
				}
			},
			["material"] = "zapcf/za0434/ew0434_sign__wind_copy1_432800"
		},
		["ew0434_impact__rock_m"] = {
			["off"] = true
		},
		["ew0434_line__enjou_Copy1_Copy1"] = {
			["off"] = true
		},
		["ew0434_impact__rock_s"] = {
			["off"] = true
		},
		["ew0434_impact__grain00"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 12
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.07,
					["ScaleY"] = 0.12
				}
			}
		},
		["ew0434_line__enjou_Copy1"] = {
			["off"] = true
		},
		["ew0434_line__oya"] = {
			["off"] = true
		},
		["ew0434_line__oya_Copy1"] = {
			["off"] = true
		},
		["ew0434_line__coretrail_Copy1"] = {
			["off"] = true
		},
		["ew0434_bullet__netsu"] = {
			["off"] = true
		},
		["ew0434_bullet__iwa"] = {
			["material"] = "zapcf/za0434/ew0434_bullet__iwa_432800"
		},
		["ew0434_bullet__fire"] = {
			["material"] = "zapcf/za0434/ew0434_bullet__fire_432800"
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
			["material"] = "zapcf/za0434/cmn_hit_medium__back_432800"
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
		}
	},
	["shots"] = {
		["stagger"] = true
	}
}

