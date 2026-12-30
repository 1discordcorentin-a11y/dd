-- oink.industries
-- lua source: lua/zapcf/data/za0464.lua
return {
	["key"] = "za0464",
	["pcf"] = "particles/zapcf_za0464_238686.pcf",
	["systems"] = {
		["cmn_impact_suimen_00__shock_burst"] = {
			["system"] = "zapcf_za0464_238686_cmn_impact_suimen_00__shock_burst",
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
			["system"] = "zapcf_za0464_238686_cmn_impact_suimen_00__ring",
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
		["cmn_ready_foot_tp16_01__uni_Copy1"] = {
			["system"] = "zapcf_za0464_238686_cmn_ready_foot_tp16_01__uni_Copy1",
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
		["ew0464_bullet__tubu00"] = {
			["system"] = "zapcf_za0464_238686_ew0464_bullet__tubu00",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0464_bullet__tubu01"] = {
			["system"] = "zapcf_za0464_238686_ew0464_bullet__tubu01",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0464_bullet__core"] = {
			["system"] = "zapcf_za0464_238686_ew0464_bullet__core",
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
		["ew0464_bullet__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0464/ew0464_bullet__light_238686",
				["birth"] = 0.0,
				["life"] = 35.0,
				["width"] = 12.0,
				["height"] = 12.0,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 0.1,
						[3] = 0.1
					},
					[2] = {
						[1] = 0.34,
						[2] = 1.0,
						[3] = 1.0
					}
				},
				["force"] = {
					[1] = {
						[1] = 0.0,
						[2] = 0.0,
						[3] = 0.0
					},
					[2] = {
						[1] = 0.21,
						[2] = 1.0,
						[3] = 1.0
					},
					[3] = {
						[1] = 1.0,
						[2] = 0.0,
						[3] = 0.0
					}
				},
				["cols"] = 1,
				["rows"] = 1,
				["frames"] = 1,
				["soft"] = 0.0,
				["opacity"] = 1.5,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0464_charge__fire"] = {
			["system"] = "zapcf_za0464_238686_ew0464_charge__fire",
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
		["ew0464_charge__base_Copy1"] = {
			["system"] = "zapcf_za0464_238686_ew0464_charge__base_Copy1",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 20,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0464_charge__base"] = {
			["system"] = "zapcf_za0464_238686_ew0464_charge__base",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 20,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0464_charge__shock_line02"] = {
			["system"] = "zapcf_za0464_238686_ew0464_charge__shock_line02",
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
		["ew0464_charge__tubu"] = {
			["system"] = "zapcf_za0464_238686_ew0464_charge__tubu",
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
		["ew0464_charge__core"] = {
			["system"] = "zapcf_za0464_238686_ew0464_charge__core",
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
		["ew0464_end__tubu01"] = {
			["system"] = "zapcf_za0464_238686_ew0464_end__tubu01",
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
		["ew0464_muzzle__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0464/ew0464_muzzle__glow_238686",
				["birth"] = 0.0,
				["life"] = 20.0,
				["width"] = 2.0,
				["height"] = 2.0,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 0.5,
						[3] = 0.5
					},
					[2] = {
						[1] = 0.1,
						[2] = 1.4,
						[3] = 1.4
					},
					[3] = {
						[1] = 0.2,
						[2] = 1.8,
						[3] = 1.8
					},
					[4] = {
						[1] = 0.41,
						[2] = 2.15,
						[3] = 2.15
					},
					[5] = {
						[1] = 1.0,
						[2] = 2.5,
						[3] = 2.5
					}
				},
				["cols"] = 4,
				["rows"] = 4,
				["frames"] = 16,
				["soft"] = 1.0,
				["opacity"] = 1.0,
				["near"] = 3.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0464_muzzle__core"] = {
			["system"] = "zapcf_za0464_238686_ew0464_muzzle__core",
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
		["ew0464_muzzle__tubu"] = {
			["system"] = "zapcf_za0464_238686_ew0464_muzzle__tubu",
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
		["ew0464_shot__oya"] = {
			["system"] = "zapcf_za0464_238686_ew0464_shot__oya",
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = true,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0464_shot__dust"] = {
			["system"] = "zapcf_za0464_238686_ew0464_shot__dust",
			["follow"] = 1,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 40,
			["continuous"] = 1,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		}
	},
	["tweaks"] = {
		["ew0464_charge__trail"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["PrimEmitType"] = 2
				}
			}
		},
		["ew0464_charge__shock_line02"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["PrimEmitType"] = 2
				}
			}
		},
		["ew0464_bullet__ring00"] = {
			["off"] = true
		},
		["ew0464_end__ring"] = {
			["off"] = true
		},
		["ew0464_bullet__dorm00_dist"] = {
			["material"] = "zapcf/za0464/ew0464_bullet__dorm00_dist_238686"
		},
		["ew0464_end__dorm_dist"] = {
			["material"] = "zapcf/za0464/ew0464_end__dorm_dist_238686"
		},
		["ew0464_bullet__core"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 2.6,
					["ScaleY"] = 2.0
				}
			},
			["opacity"] = 0.55
		},
		["ew0464_end__moya_yuka01"] = {
			["opacity"] = 0.4
		},
		["ew0464_bullet__moya_start"] = {
			["off"] = true
		},
		["ew0464_bullet__moya"] = {
			["off"] = true
		},
		["ew0464_bullet__dorm00"] = {
			["opacity"] = 1.0
		},
		["ew0464_bullet__dorm02"] = {
			["material"] = "zapcf/za0464/ew0464_bullet__dorm02_238686"
		},
		["ew0464_bullet__start00"] = {
			["material"] = "zapcf/za0464/ew0464_bullet__start00_238686"
		},
		["ew0464_bullet__aura_ground"] = {
			["fields"] = {
				["Emission"] = {
					["Interval"] = 5
				}
			},
			["material"] = "zapcf/za0464/ew0464_bullet__aura_ground_238686"
		},
		["ew0464_bullet__light"] = {
			["opacity"] = 1.5
		},
		["cmn_hit_medium__back"] = {
			["off"] = true
		},
		["cmn_hit_medium__front"] = {
			["off"] = true
		},
		["cmn_hit_medium__line"] = {
			["off"] = true
		}
	},
	["shots"] = {
		["areaScale"] = 1.35
	},
	["landingOnGround"] = true
}

