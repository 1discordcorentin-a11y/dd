-- oink.industries
-- lua source: lua/zapcf/data/za0126.lua
return {
	["key"] = "za0126",
	["pcf"] = "particles/zapcf_za0126_431646.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0126_431646_cmn_hit_medium__line",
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
		["cmn_impact_suimen_00__shock_burst"] = {
			["system"] = "zapcf_za0126_431646_cmn_impact_suimen_00__shock_burst",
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
		["cmn_impact_suimen_00__ring"] = {
			["system"] = "zapcf_za0126_431646_cmn_impact_suimen_00__ring",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 0,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["cmn_impact_tp09_01__shock"] = {
			["system"] = "zapcf_za0126_431646_cmn_impact_tp09_01__shock",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 0,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["cmn_impact_tp09_01__grain_02"] = {
			["system"] = "zapcf_za0126_431646_cmn_impact_tp09_01__grain_02",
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
		["cmn_impact_tp09_01__fire01"] = {
			["system"] = "zapcf_za0126_431646_cmn_impact_tp09_01__fire01",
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
		["cmn_ready_foot_tp09_01__uni"] = {
			["system"] = "zapcf_za0126_431646_cmn_ready_foot_tp09_01__uni",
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
		["ew0126_bullet__fire_01"] = {
			["system"] = "zapcf_za0126_431646_ew0126_bullet__fire_01",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 0,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0126_bullet__fire_02"] = {
			["system"] = "zapcf_za0126_431646_ew0126_bullet__fire_02",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 0,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0126_bullet__spark"] = {
			["system"] = "zapcf_za0126_431646_ew0126_bullet__spark",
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
		["ew0126_bullet__fire_spark"] = {
			["system"] = "zapcf_za0126_431646_ew0126_bullet__fire_spark",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 20,
			["continuous"] = 1,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0126_bullet__fire_03"] = {
			["system"] = "zapcf_za0126_431646_ew0126_bullet__fire_03",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 0,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0126_charge__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0126/ew0126_charge__glow_431646",
				["birth"] = 0.0,
				["life"] = 40.0,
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
		["ew0126_charge__fire_spark"] = {
			["system"] = "zapcf_za0126_431646_ew0126_charge__fire_spark",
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
		["ew0126_charge__grain"] = {
			["system"] = "zapcf_za0126_431646_ew0126_charge__grain",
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
		["ew0126_end__grain"] = {
			["system"] = "zapcf_za0126_431646_ew0126_end__grain",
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
		["ew0126_end__base_color"] = {
			["system"] = "zapcf_za0126_431646_ew0126_end__base_color",
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 40,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0126_end__fire_spark"] = {
			["system"] = "zapcf_za0126_431646_ew0126_end__fire_spark",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 20,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0126_end__gas02"] = {
			["system"] = "zapcf_za0126_431646_ew0126_end__gas02",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 0,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0126_hit__aura"] = {
			["system"] = "zapcf_za0126_431646_ew0126_hit__aura",
			["follow"] = 1,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 0,
			["fadeTime"] = 60,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0126_hit__fire"] = {
			["system"] = "zapcf_za0126_431646_ew0126_hit__fire",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 0,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0126_hit__fire_Copy1"] = {
			["system"] = "zapcf_za0126_431646_ew0126_hit__fire_Copy1",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 0,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0126_hit__fire_core"] = {
			["system"] = "zapcf_za0126_431646_ew0126_hit__fire_core",
			["follow"] = 2,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 0,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0126_hit__grain"] = {
			["system"] = "zapcf_za0126_431646_ew0126_hit__grain",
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
		["ew0126_hit__fire_spark"] = {
			["system"] = "zapcf_za0126_431646_ew0126_hit__fire_spark",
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
		["ew0126_hit__base_color"] = {
			["halo"] = {
				["material"] = "zapcf/za0126/ew0126_hit__base_color_431646",
				["birth"] = 0.0,
				["life"] = 44.0,
				["width"] = 6.5,
				["height"] = 6.5,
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
			["fadeAlpha"] = 1,
			["fadeEmit"] = 0,
			["fadeTime"] = 40,
			["scaleFade"] = false
		},
		["ew0126_impact__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0126/ew0126_impact__glow_431646",
				["birth"] = 0.0,
				["life"] = 46.0,
				["width"] = 7.5,
				["height"] = 7.5,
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
		["ew0126_impact__fire"] = {
			["system"] = "zapcf_za0126_431646_ew0126_impact__fire",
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
		["ew0126_impact__grain"] = {
			["system"] = "zapcf_za0126_431646_ew0126_impact__grain",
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
		["ew0126_impact__fire_spark"] = {
			["system"] = "zapcf_za0126_431646_ew0126_impact__fire_spark",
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
		["ew0126_impact__grain_Copy1"] = {
			["system"] = "zapcf_za0126_431646_ew0126_impact__grain_Copy1",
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
		["ew0126_wind__smoke_00"] = {
			["system"] = "zapcf_za0126_431646_ew0126_wind__smoke_00",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		}
	},
	["tweaks"] = {
		["ew0126_charge__trail_01"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 2.0
				}
			},
			["material"] = "zapcf/za0126/ew0126_charge__trail_01_431646"
		},
		["ew0126_charge__trail_02"] = {
			["material"] = "zapcf/za0126/ew0126_charge__trail_02_431646"
		},
		["ew0126_charge__glow"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 5.0,
					["ScaleY"] = 5.0
				},
				["ParticleData"] = {
					["Life"] = 40
				},
				["EmitterInfo"] = {
					["TransZ"] = 0.3
				}
			}
		},
		["ew0126_impact__glow"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 7.5,
					["ScaleY"] = 7.5
				},
				["ParticleData"] = {
					["Life"] = 46
				},
				["EmitterInfo"] = {
					["TransZ"] = 0.8
				}
			}
		},
		["ew0126_impact__fire_spark"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 26.0
				}
			}
		},
		["ew0126_impact__fire"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.15,
					["ScaleY"] = 1.5
				}
			}
		},
		["ew0126_impact__grain"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 30.0
				}
			}
		},
		["ew0126_impact__grain_Copy1"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 12.0
				}
			}
		},
		["ew0126_muzzle__fire_spark_Copy1"] = {
			["off"] = true
		},
		["ew0126_muzzle__wind2"] = {
			["opacity"] = 0.4
		},
		["ew0126_muzzle__wind"] = {
			["opacity"] = 0.5
		},
		["ew0126_wind__smoke_00"] = {
			["opacity"] = 0.2
		},
		["ew0126_bullet__fire_spark"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 4.0
				}
			}
		},
		["ew0126_bullet__wind"] = {
			["off"] = true
		},
		["ew0126_end__fire_spark"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0
				}
			}
		},
		["ew0126_end__gas02"] = {
			["opacity"] = 0.8
		},
		["ew0126_hit__fire_spark"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 2.0
				}
			}
		},
		["ew0126_hit__grain"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 8.0
				}
			}
		},
		["ew0126_hit__base_color"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 6.5,
					["ScaleY"] = 6.5
				},
				["ParticleData"] = {
					["Life"] = 44
				},
				["EmitterInfo"] = {
					["TransZ"] = 0.0
				}
			}
		},
		["ew0126_hit__fire"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.15,
					["ScaleY"] = 1.65
				}
			},
			["material"] = "zapcf/za0126/ew0126_hit__fire_431646"
		},
		["ew0126_hit__fire_core"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.5,
					["ScaleY"] = 0.68
				},
				["ParticleData"] = {
					["Life"] = 27
				},
				["Emission"] = {
					["Rate"] = 32.0,
					["Start"] = 17,
					["Interval"] = 6,
					["Duration"] = 13
				}
			}
		},
		["ew0126_hit__font_comp_Copy1"] = {
			["off"] = true
		},
		["ew0126_hit__font_a"] = {
			["material"] = "zapcf/za0126/ew0126_hit__font_a_431646"
		},
		["ew0126_hit__font_b"] = {
			["material"] = "zapcf/za0126/ew0126_hit__font_b_431646"
		},
		["ew0126_hit__font_c"] = {
			["material"] = "zapcf/za0126/ew0126_hit__font_c_431646"
		},
		["cmn_hit_medium__back"] = {
			["off"] = true
		},
		["cmn_hit_medium__front"] = {
			["off"] = true
		},
		["cmn_impact_tp09_01__wind_01"] = {
			["off"] = true
		},
		["cmn_impact_tp09_01__wind_02"] = {
			["off"] = true
		},
		["cmn_impact_tp09_01__hit_01"] = {
			["off"] = true
		},
		["cmn_impact_tp09_01__hit_02"] = {
			["off"] = true
		},
		["cmn_impact_tp09_01__sen"] = {
			["off"] = true
		},
		["cmn_impact_tp09_01__fire02"] = {
			["off"] = true
		},
		["cmn_impact_tp09_01__grain_01"] = {
			["off"] = true
		},
		["ew0126_bullet__fire_trail"] = {
			["off"] = true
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
		["cmn_impact_tp09_01__grain_02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 5.0
				}
			},
			["opacity"] = 0.6
		}
	},
	["shots"] = {
		["areaScale"] = 1.5,
		["trueAxes"] = true
	}
}

