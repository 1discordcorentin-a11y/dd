-- oink.industries
-- lua source: lua/zapcf/data/za0442.lua
return {
	["key"] = "za0442",
	["pcf"] = "particles/zapcf_za0442_432626.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0442_432626_cmn_hit_medium__line",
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
		["cmn_impact_tp08_00__shock"] = {
			["system"] = "zapcf_za0442_432626_cmn_impact_tp08_00__shock",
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
		["cmn_impact_tp08_00__shock02"] = {
			["system"] = "zapcf_za0442_432626_cmn_impact_tp08_00__shock02",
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
		["cmn_impact_tp08_00__grain"] = {
			["system"] = "zapcf_za0442_432626_cmn_impact_tp08_00__grain",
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
		["cmn_impact_tp08_00__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0442/cmn_impact_tp08_00__glow_432626",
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
				["opacity"] = 0.45,
				["near"] = 5.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["cmn_ready_foot_tp08_01__uni_Copy1"] = {
			["system"] = "zapcf_za0442_432626_cmn_ready_foot_tp08_01__uni_Copy1",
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
		["ew0442_head__shock_Long00"] = {
			["system"] = "zapcf_za0442_432626_ew0442_head__shock_Long00",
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
		["ew0442_head__shock_Long01"] = {
			["system"] = "zapcf_za0442_432626_ew0442_head__shock_Long01",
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
		["ew0442_head__shock_Long02"] = {
			["system"] = "zapcf_za0442_432626_ew0442_head__shock_Long02",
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
		["ew0442_head__shock_Long00_alpha"] = {
			["system"] = "zapcf_za0442_432626_ew0442_head__shock_Long00_alpha",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 0,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0442_head__sen"] = {
			["system"] = "zapcf_za0442_432626_ew0442_head__sen",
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
		["ew0442_head__spark_direct"] = {
			["system"] = "zapcf_za0442_432626_ew0442_head__spark_direct",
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
		["ew0442_head__kirakira"] = {
			["system"] = "zapcf_za0442_432626_ew0442_head__kirakira",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		}
	},
	["tweaks"] = {
		["cmn_impact_tp08_00__glow"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 2.6,
					["ScaleY"] = 2.6
				},
				["ParticleData"] = {
					["Life"] = 16
				}
			},
			["opacity"] = 0.45
		},
		["cmn_impact_tp08_00__grain"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 5.0
				},
				["ParticleData"] = {
					["Life"] = 22
				}
			}
		},
		["ew0442_head__shock_Long_first"] = {
			["off"] = true
		},
		["ew0442_head__shock_Long00"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 2
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.55,
					["ScaleY"] = 4.6
				}
			},
			["opacity"] = 0.55,
			["material"] = "zapcf/za0442/ew0442_head__shock_long00_432626"
		},
		["ew0442_head__shock_Long01"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 4
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.22,
					["ScaleY"] = 4.9
				}
			},
			["opacity"] = 0.7,
			["material"] = "zapcf/za0442/ew0442_head__shock_long01_432626"
		},
		["ew0442_head__shock_Long02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.5
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.2,
					["ScaleY"] = 3.4
				}
			},
			["opacity"] = 0.55,
			["material"] = "zapcf/za0442/ew0442_head__shock_long02_432626"
		},
		["cmn_ready_foot_tp08_01__main"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.3,
					["ScaleY"] = 1.0,
					["ScaleZ"] = 1.1
				}
			},
			["opacity"] = 1.0
		},
		["cmn_ready_foot_tp08_01__uni_Copy1"] = {
			["fields"] = {
				["EmitterStatic"] = {
					["RotateInitRandX"] = 0,
					["RotateInitRandY"] = 0,
					["RotateInitRandZ"] = 0,
					["RotateInitX"] = 0,
					["RotateInitY"] = 0,
					["RotateInitZ"] = 0,
					["RotateAddX"] = 0,
					["RotateAddY"] = 0,
					["RotateAddZ"] = 0,
					["RotateAddRandX"] = 0,
					["RotateAddRandY"] = 0,
					["RotateAddRandZ"] = 0
				},
				["ParticleData"] = {
					["IsRotateX"] = 0,
					["IsRotateY"] = 0,
					["IsRotateZ"] = 0
				},
				["EmitterInfo"] = {
					["TransY"] = 0.22
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.075,
					["ScaleY"] = 1.5,
					["ScaleZ"] = 0.075
				},
				["Emission"] = {
					["Rate"] = 2
				}
			}
		},
		["ew0442_head__spark_direct"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 24
				}
			}
		},
		["ew0442_head__sen_black"] = {
			["off"] = true
		},
		["cmn_impact_tp08_00__shock"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 3
				}
			},
			["opacity"] = 0.6,
			["material"] = "zapcf/za0442/cmn_impact_tp08_00__shock_432626"
		},
		["ew0442_head__ring_wind"] = {
			["opacity"] = 0.25
		},
		["ew0442_head__shock_Long00_alpha"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 4
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.7,
					["ScaleY"] = 4.5
				}
			},
			["opacity"] = 0.8
		},
		["ew0442_head__rock01"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 9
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
			["material"] = "zapcf/za0442/cmn_hit_medium__back_432626"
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
		["cmn_impact_tp08_00__shock02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0
				}
			},
			["opacity"] = 0.45
		}
	},
	["shots"] = {
		["center"] = {0, 1.15, 0},
		["areaScale"] = 1.6
	}
}

