-- oink.industries
-- lua source: lua/zapcf/data/za0088.lua
return {
	["key"] = "za0088",
	["pcf"] = "particles/zapcf_za0088_461568.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0088_461568_cmn_hit_medium__line",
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
			["system"] = "zapcf_za0088_461568_cmn_impact_suimen_00__shock_burst",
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
			["system"] = "zapcf_za0088_461568_cmn_impact_suimen_00__ring",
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
		["cmn_ready_foot_tp05_01__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0088/cmn_ready_foot_tp05_01__light_461568",
				["birth"] = 0.0,
				["life"] = 0.0,
				["width"] = 2.6,
				["height"] = 2.6,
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
				["opacity"] = 0.8,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 15,
			["scaleFade"] = false
		},
		["ew0088_impact__rockDebris_small01up"] = {
			["system"] = "zapcf_za0088_461568_ew0088_impact__rockDebris_small01up",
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
		["ew0088_impact__rockDebris_small02"] = {
			["system"] = "zapcf_za0088_461568_ew0088_impact__rockDebris_small02",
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
		["ew0088_impact__smoke_sprite"] = {
			["system"] = "zapcf_za0088_461568_ew0088_impact__smoke_sprite",
			["follow"] = 1,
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
		["ew0088_bullet__smoke_follow_tr"] = {
			["fields"] = {
				["Emission"] = {
					["Interval"] = 4
				}
			},
			["opacity"] = 0.35,
			["material"] = "zapcf/za0088/ew0088_bullet__smoke_follow_tr_461568"
		},
		["ew0088_bullet__rock"] = {
			["material"] = "zapcf/za0088/ew0088_bullet__rock_461568"
		},
		["ew0088_impact__meshsmoke"] = {
			["material"] = "zapcf/za0088/ew0088_impact__meshsmoke_461568"
		},
		["ew0088_impact__rockdebris_large_Copy1_Copy1"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 2
				},
				["ParticleVelocity"] = {
					["DesignatedDirScale"] = 0.19
				}
			},
			["material"] = "zapcf/za0088/ew0088_impact__rockdebris_large_copy1_copy1_461568"
		},
		["ew0088_impact__rockDebris_mideam"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 2
				},
				["ShapeInfo"] = {
					["NumDivideCircle"] = 2
				},
				["ParticleVelocity"] = {
					["DesignatedDirScale"] = 0.13
				}
			},
			["material"] = "zapcf/za0088/ew0088_impact__rockdebris_mideam_461568"
		},
		["ew0088_impact__rockDebris_mid_up"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1
				},
				["ParticleVelocity"] = {
					["DesignatedDirScale"] = 0.19
				}
			},
			["material"] = "zapcf/za0088/ew0088_impact__rockdebris_mid_up_461568"
		},
		["ew0088_impact__rockDebris_small01up"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 3
				}
			}
		},
		["ew0088_impact__rockDebris_small02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 3
				}
			}
		},
		["cmn_ready_foot_tp05_01__light"] = {
			["opacity"] = 0.8
		},
		["cmn_hit_medium__back"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 7
				},
				["ParticleData"] = {
					["Life"] = 12
				},
				["ParticleScale"] = {
					["ScaleX"] = 2.4,
					["ScaleY"] = 2.4,
					["ScaleZ"] = 2.4
				}
			},
			["material"] = "zapcf/za0088/cmn_hit_medium__back_461568"
		},
		["cmn_hit_medium__front"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 7
				},
				["ParticleData"] = {
					["Life"] = 12
				},
				["ParticleScale"] = {
					["ScaleX"] = 1.9,
					["ScaleY"] = 1.9,
					["ScaleZ"] = 1.9
				}
			},
			["material"] = "zapcf/za0088/cmn_hit_medium__front_461568"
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
		["impactRotX"] = -1.5708
	}
}

