-- oink.industries
-- lua source: lua/zapcf/data/za0584.lua
return {
	["key"] = "za0584",
	["pcf"] = "particles/zapcf_za0584_461375.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0584_461375_cmn_hit_medium__line",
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
		["cmn_impact_tp17_00__shock"] = {
			["system"] = "zapcf_za0584_461375_cmn_impact_tp17_00__shock",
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
		["cmn_impact_tp17_00__shock02"] = {
			["system"] = "zapcf_za0584_461375_cmn_impact_tp17_00__shock02",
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
		["cmn_impact_tp17_00__grain_pink"] = {
			["system"] = "zapcf_za0584_461375_cmn_impact_tp17_00__grain_pink",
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
		["cmn_impact_tp17_00__glow"] = {
			["halo"] = {
				["lift"] = 0.8,
				["front"] = true,
				["material"] = "zapcf/za0584/cmn_impact_tp17_00__glow_461375",
				["birth"] = 0.0,
				["life"] = 16.0,
				["width"] = 3.4,
				["height"] = 3.4,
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
		["cmn_ready_foot_tp17_01__uni_Copy1"] = {
			["system"] = "zapcf_za0584_461375_cmn_ready_foot_tp17_01__uni_Copy1",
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
		["cmn_ready_foot_tp17_01__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0584/cmn_ready_foot_tp17_01__light_461375",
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
				["opacity"] = 0.6,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 15,
			["scaleFade"] = false
		},
		["ew0584_whirlpool__smoke_remain"] = {
			["system"] = "zapcf_za0584_461375_ew0584_whirlpool__smoke_remain",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 0,
			["continuous"] = 1,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0584_whirlpool__smoke"] = {
			["system"] = "zapcf_za0584_461375_ew0584_whirlpool__smoke",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 0,
			["continuous"] = 1,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0584_whirlpool__grain"] = {
			["system"] = "zapcf_za0584_461375_ew0584_whirlpool__grain",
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
		["ew0584_whirlpool__kira"] = {
			["system"] = "zapcf_za0584_461375_ew0584_whirlpool__kira",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		}
	},
	["tweaks"] = {
		["cmn_ready_foot_tp17_01__light"] = {
			["opacity"] = 0.6
		},
		["cmn_impact_tp17_00__glow"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 3.4,
					["ScaleY"] = 3.4
				}
			}
		},
		["ew0584_whirlpool__vortex_op"] = {
			["fields"] = {
				["Emission"] = {
					["Duration"] = 34
				}
			},
			["material"] = "zapcf/za0584/ew0584_whirlpool__vortex_op_461375"
		},
		["ew0584_whirlpool__vortex_op_Copy1"] = {
			["fields"] = {
				["Emission"] = {
					["Duration"] = 34
				}
			},
			["material"] = "zapcf/za0584/ew0584_whirlpool__vortex_op_copy1_461375"
		},
		["ew0584_whirlpool__vortex_glow"] = {
			["fields"] = {
				["Emission"] = {
					["Duration"] = 34
				}
			},
			["material"] = "zapcf/za0584/ew0584_whirlpool__vortex_glow_461375"
		},
		["ew0584_whirlpool__burst_Copy1"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1
				}
			},
			["material"] = "zapcf/za0584/ew0584_whirlpool__burst_copy1_461375"
		},
		["ew0584_whirlpool__kira"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 3
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.16,
					["ScaleY"] = 0.16
				}
			},
			["opacity"] = 0.5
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
			["material"] = "zapcf/za0584/cmn_hit_medium__back_461375"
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
		["cmn_impact_tp17_00__shock"] = {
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
		["cmn_impact_tp17_00__shock02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0
				}
			},
			["opacity"] = 0.45
		}
	},
	["shots"] = {
		["areaScale"] = 1.6
	}
}

