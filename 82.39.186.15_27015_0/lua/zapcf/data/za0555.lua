-- oink.industries
-- lua source: lua/zapcf/data/za0555.lua
return {
	["key"] = "za0555",
	["pcf"] = "particles/zapcf_za0555_461566.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0555_461566_cmn_hit_medium__line",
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
			["system"] = "zapcf_za0555_461566_cmn_impact_tp16_00__shock",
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
			["system"] = "zapcf_za0555_461566_cmn_impact_tp16_00__shock02",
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
			["system"] = "zapcf_za0555_461566_cmn_impact_tp16_00__grain",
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
				["material"] = "zapcf/za0555/cmn_impact_tp16_00__glow_461566",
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
		["cmn_ready_foot_tp16_01__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0555/cmn_ready_foot_tp16_01__light_461566",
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
				["opacity"] = 0.4,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 15,
			["scaleFade"] = false
		},
		["cmn_ready_foot_tp16_01__uni_Copy1"] = {
			["system"] = "zapcf_za0555_461566_cmn_ready_foot_tp16_01__uni_Copy1",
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
		["ew0555_voice__hit"] = {
			["system"] = "zapcf_za0555_461566_ew0555_voice__hit",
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
		["ew0555_voice__thander_02"] = {
			["system"] = "zapcf_za0555_461566_ew0555_voice__thander_02",
			["follow"] = 0,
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
		["cmn_ready_foot_tp16_01__light"] = {
			["opacity"] = 0.4
		},
		["ew0555_voice__hit"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.5
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.12,
					["ScaleY"] = 0.28
				}
			}
		},
		["ew0555_voice__thander_01"] = {
			["off"] = true
		},
		["ew0555_voice__thander_02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 0.4
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.06,
					["ScaleY"] = 0.12
				}
			},
			["opacity"] = 0.6
		},
		["ew0555_voice__main_in"] = {
			["fields"] = {
				["Emission"] = {
					["Interval"] = 1
				}
			},
			["material"] = "zapcf/za0555/ew0555_voice__main_in_461566"
		},
		["ew0555_voice__main_out"] = {
			["fields"] = {
				["Emission"] = {
					["Interval"] = 1
				}
			},
			["material"] = "zapcf/za0555/ew0555_voice__main_out_461566"
		},
		["ew0555_voice__red_main"] = {
			["fields"] = {
				["Emission"] = {
					["Interval"] = 2
				}
			},
			["material"] = "zapcf/za0555/ew0555_voice__red_main_461566"
		},
		["ew0555_voice__glow"] = {
			["material"] = "zapcf/za0555/ew0555_voice__glow_461566"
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
			["material"] = "zapcf/za0555/cmn_hit_medium__back_461566"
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
		},
		["cmn_impact_tp16_00__glow"] = {
			["opacity"] = 0.6
		}
	},
	["shots"] = {
		["hitOnTarget"] = true,
		["areaScale"] = 1.4,
		["center"] = {0, 0, 0.9}
	}
}

