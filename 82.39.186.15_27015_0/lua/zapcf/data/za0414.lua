-- oink.industries
-- lua source: lua/zapcf/data/za0414.lua
return {
	["key"] = "za0414",
	["pcf"] = "particles/zapcf_za0414_240847.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0414_240847_cmn_hit_medium__line",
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
			["system"] = "zapcf_za0414_240847_cmn_impact_tp04_00__shock",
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
			["system"] = "zapcf_za0414_240847_cmn_impact_tp04_00__shock02",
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
			["system"] = "zapcf_za0414_240847_cmn_impact_tp04_00__grain",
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
				["lift"] = 1.5,
				["front"] = true,
				["material"] = "zapcf/za0414/cmn_impact_tp04_00__glow_240847",
				["birth"] = 8.0,
				["life"] = 38.0,
				["width"] = 3.4,
				["height"] = 4.2,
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
		["ew0414_bullet__smoke_start"] = {
			["halo"] = {
				["lift"] = 0.6,
				["material"] = "zapcf/za0414/ew0414_bullet__smoke_start_240847",
				["birth"] = 0.0,
				["life"] = 10.0,
				["width"] = 3.6,
				["height"] = 2.8,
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
				["near"] = 1.0
			},
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0414_bullet__hibana01"] = {
			["system"] = "zapcf_za0414_240847_ew0414_bullet__hibana01",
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
		["ew0414_bullet__fire_main01"] = {
			["system"] = "zapcf_za0414_240847_ew0414_bullet__fire_main01",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 0,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false,
			["late"] = true
		},
		["ew0414_bullet__fire_sub01"] = {
			["system"] = "zapcf_za0414_240847_ew0414_bullet__fire_sub01",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 0,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false,
			["late"] = true
		},
		["ew0414_ready__oya_out"] = {
			["system"] = "zapcf_za0414_240847_ew0414_ready__oya_out",
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = true,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0414_ready__oya_in"] = {
			["system"] = "zapcf_za0414_240847_ew0414_ready__oya_in",
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = true,
			["scaleFade"] = false,
			["camCp"] = false
		}
	},
	["tweaks"] = {
		["ew0414_ready__ground"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0
				}
			}
		},
		["ew0414_ready__oya_out"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 2.0
				}
			}
		},
		["ew0414_ready__grain_child"] = {
			["off"] = true
		},
		["ew0414_ready__grain_child_02"] = {
			["off"] = true
		},
		["ew0414_ready__hibana_child"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0,
					["Interval"] = 6.0
				}
			}
		},
		["ew0414_ready__hibana_child_02"] = {
			["off"] = true
		},
		["ew0414_ready__smoke_child"] = {
			["opacity"] = 0.7,
			["maxShapes"] = 4000
		},
		["ew0414_ready__smoke_child_02"] = {
			["opacity"] = 0.7
		},
		["ew0414_bullet__smoke_start"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0,
					["Interval"] = 99,
					["Duration"] = 1,
					["Start"] = 0
				},
				["ShapeInfo"] = {
					["VolumeType"] = 0
				},
				["ParticleData"] = {
					["Life"] = 10,
					["LifeRandom"] = 0
				},
				["ParticleVelocity"] = {
					["AllDirection"] = 0.0,
					["DesignatedDirScale"] = 0.0
				},
				["ParticleScale"] = {
					["ScaleX"] = 3.6,
					["ScaleY"] = 2.8,
					["ScaleRandomX"] = 0,
					["ScaleRandomY"] = 0
				},
				["EmitterInfo"] = {
					["TransY"] = 0.45
				}
			}
		},
		["ew0414_bullet__hibana01"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 18.0
				}
			}
		},
		["ew0414_bullet__smoke_end"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 8.0
				}
			}
		},
		["ew0414_bullet__Emitter1"] = {
			["maxShapes"] = 6000
		},
		["ew0414_ready__oya_in"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0
				}
			}
		},
		["ew0414_ready__core_child"] = {
			["off"] = true
		},
		["ew0414_ready__ground_child_02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0
				}
			}
		},
		["ew0414_bullet__ground_start"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 2.0
				}
			},
			["maxShapes"] = 6000
		},
		["ew0414_bullet__ground_rock01"] = {
			["maxShapes"] = 4000,
			["material"] = "zapcf/za0414/ew0414_bullet__ground_rock01_240847"
		},
		["ew0414_bullet__ground_rock02"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.2,
					["ScaleY"] = 0.95
				}
			},
			["maxShapes"] = 4000,
			["material"] = "zapcf/za0414/ew0414_bullet__ground_rock02_240847"
		},
		["ew0414_bullet__ground_rock03"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.67,
					["ScaleY"] = 2.5
				}
			},
			["maxShapes"] = 4000,
			["material"] = "zapcf/za0414/ew0414_bullet__ground_rock03_240847"
		},
		["ew0414_bullet__rock01_M"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.75,
					["ScaleY"] = 0.75,
					["ScaleZ"] = 0.75
				}
			},
			["material"] = "zapcf/za0414/ew0414_bullet__rock01_m_240847"
		},
		["ew0414_bullet__rock02_S"] = {
			["maxShapes"] = 6000,
			["material"] = "zapcf/za0414/ew0414_bullet__rock02_s_240847"
		},
		["ew0414_bullet__rock03_L"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 5.0
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.85,
					["ScaleY"] = 0.85,
					["ScaleZ"] = 0.85
				}
			},
			["material"] = "zapcf/za0414/ew0414_bullet__rock03_l_240847"
		},
		["ew0414_bullet__fire_main01"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0,
					["Start"] = 1.0,
					["Duration"] = 36
				},
				["ShapeInfo"] = {
					["VolumeRadiusX"] = 0.6,
					["VolumeRadiusY"] = 0.01,
					["VolumeRadiusZ"] = 0.6
				},
				["ParticleVelocity"] = {
					["DesignatedDirScale"] = 0.004
				},
				["ParticleData"] = {
					["Life"] = 24
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.45,
					["ScaleY"] = 1.65
				}
			}
		},
		["ew0414_bullet__fire_sub01"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0,
					["Duration"] = 44
				},
				["ShapeInfo"] = {
					["VolumeRadiusX"] = 1.65,
					["VolumeRadiusZ"] = 1.65
				},
				["ParticleVelocity"] = {
					["DesignatedDirScale"] = 0.002
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.35,
					["ScaleY"] = 1.0
				}
			}
		},
		["cmn_impact_tp04_00__glow"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 8
				},
				["ParticleData"] = {
					["Life"] = 38
				},
				["ParticleScale"] = {
					["ScaleX"] = 3.4,
					["ScaleY"] = 4.2
				},
				["EmitterInfo"] = {
					["TransY"] = 2.3
				}
			}
		}
	},
	["sizeScale"] = 1.0
}

