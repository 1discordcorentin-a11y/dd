-- oink.industries
-- lua source: lua/zapcf/data/za0157.lua
return {
	["key"] = "za0157",
	["pcf"] = "particles/zapcf_za0157_239803.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0157_239803_cmn_hit_medium__line",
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
		["ew0157_impact__rockDebris_small01"] = {
			["system"] = "zapcf_za0157_239803_ew0157_impact__rockDebris_small01",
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
		["ew0157_impact__rockDebris_small02"] = {
			["system"] = "zapcf_za0157_239803_ew0157_impact__rockDebris_small02",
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
		["ew0157_impact__smoke_sprite"] = {
			["system"] = "zapcf_za0157_239803_ew0157_impact__smoke_sprite",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		}
	},
	["tweaks"] = {
		["ew0157_fall__rock_debris_fall_sprite01"] = {
			["off"] = true
		},
		["ew0157_fall__rockDebris_small01"] = {
			["off"] = true
		},
		["ew0157_fall__rockDebris_small02"] = {
			["off"] = true
		},
		["cmn_ready_foot_tp05_01__main"] = {
			["fields"] = {
				["Emission"] = {
					["IsOneTime"] = 1,
					["Duration"] = 78
				}
			}
		},
		["cmn_ready_foot_tp05_01__uni"] = {
			["fields"] = {
				["Emission"] = {
					["IsOneTime"] = 1,
					["Duration"] = 78
				},
				["ParticleData"] = {
					["Life"] = 36
				}
			}
		},
		["ew0157_fall__smoke_follow_tr"] = {
			["fields"] = {
				["Emission"] = {
					["Interval"] = 8,
					["IntervalRandom"] = 3,
					["PositionRandom"] = 0.3
				}
			},
			["opacity"] = 0.6
		},
		["ew0157_fall__rock_debris_fall_sprite02"] = {
			["fields"] = {
				["Emission"] = {
					["Interval"] = 7
				},
				["ParticleData"] = {
					["Life"] = 42
				}
			}
		},
		["ew0157_fall__rock_debris_fall_sprite02_Copy1"] = {
			["off"] = true
		},
		["ew0157_fall__rockdebris_large"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 2.0
				}
			}
		},
		["ew0157_fall__rockDebris_mideam"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 2.0
				},
				["ShapeInfo"] = {
					["NumDivideCircle"] = 1
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.48,
					["ScaleY"] = 0.48,
					["ScaleZ"] = 0.48
				}
			}
		},
		["ew0157_fall__smoke_sprite"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0
				},
				["EmitterInfo"] = {
					["TransY"] = 0.35
				}
			}
		},
		["ew0157_fall__meshsmoke"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.25,
					["ScaleY"] = 0.25,
					["ScaleZ"] = 0.25
				}
			},
			["material"] = "zapcf/za0157/ew0157_fall__meshsmoke_239803"
		},
		["ew0157_line__smoke_follow_tr"] = {
			["fields"] = {
				["Emission"] = {
					["Interval"] = 14
				},
				["ParticleData"] = {
					["Life"] = 60
				}
			}
		},
		["ew0157_line__rockdebris_fall_mesh_m"] = {
			["off"] = true
		},
		["ew0157_line__smoke_follow_tr_Copy1"] = {
			["off"] = true
		},
		["ew0157_sign__rockdebris_fall_sprite_S_01"] = {
			["off"] = true
		},
		["ew0157_sign__rockdebris_fall_sprite_S_01_Copy1"] = {
			["off"] = true
		},
		["ew0157_sign__rockdebris_fall_sprite_S_01_Copy2"] = {
			["off"] = true
		},
		["ew0157_sign__rockdebris_fall_sprite_S_02"] = {
			["off"] = true
		},
		["ew0157_sign__rockdebris_fall_sprite_S_02_Copy1"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0,
					["Interval"] = 4
				}
			}
		},
		["ew0157_sign__rockdebris_fall_sprite_S_02_Copy2"] = {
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
			["material"] = "zapcf/za0157/cmn_hit_medium__back_239803"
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
		["areaScale"] = 1.3
	}
}

