-- oink.industries
-- lua source: lua/zapcf/data/za0605.lua
return {
	["key"] = "za0605",
	["pcf"] = "particles/zapcf_za0605_239576.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0605_239576_cmn_hit_medium__line",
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
			["system"] = "zapcf_za0605_239576_cmn_impact_tp17_00__shock",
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
			["system"] = "zapcf_za0605_239576_cmn_impact_tp17_00__shock02",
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
			["system"] = "zapcf_za0605_239576_cmn_impact_tp17_00__grain_pink",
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
				["material"] = "zapcf/za0605/cmn_impact_tp17_00__glow_239576",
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
		["cmn_ready_foot_tp17_01__uni_Copy1"] = {
			["system"] = "zapcf_za0605_239576_cmn_ready_foot_tp17_01__uni_Copy1",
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
		["ew0605_bullet__base_color"] = {
			["halo"] = {
				["lift"] = 1.2,
				["material"] = "zapcf/za0605/ew0605_bullet__base_color_239576",
				["birth"] = 0.0,
				["life"] = 42.0,
				["width"] = 4.5,
				["height"] = 4.5,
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
			["follow"] = 2,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 40,
			["scaleFade"] = false
		},
		["ew0605_bullet__spark"] = {
			["system"] = "zapcf_za0605_239576_ew0605_bullet__spark",
			["follow"] = 2,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0605_bullet__ray"] = {
			["system"] = "zapcf_za0605_239576_ew0605_bullet__ray",
			["follow"] = 2,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0605_bullet__ray_hoso"] = {
			["system"] = "zapcf_za0605_239576_ew0605_bullet__ray_hoso",
			["follow"] = 2,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		}
	},
	["tweaks"] = {
		["cmn_ready_foot_tp17_01__main"] = {

		},
		["ew0605_bullet__emit_line"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 2
				}
			}
		},
		["ew0605_bullet__sub_kira"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 3,
					["Interval"] = 7
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.9,
					["ScaleY"] = 0.9
				}
			},
			["material"] = "zapcf/za0605/ew0605_bullet__sub_kira_239576"
		},
		["ew0605_bullet__sub_grain"] = {
			["fields"] = {
				["Emission"] = {
					["Interval"] = 9
				}
			}
		},
		["ew0605_bullet__emit_line_near"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 2,
					["Interval"] = 0,
					["Duration"] = 21
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.075,
					["ScaleY"] = 0.9
				}
			},
			["material"] = "zapcf/za0605/ew0605_bullet__emit_line_near_239576"
		},
		["ew0605_bullet__ray"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 9
				},
				["ShapeInfo"] = {
					["VolumeType"] = 4,
					["ArcType"] = 1,
					["VolumeLatitudeDir"] = 2,
					["SweepLatitude"] = 1.5707,
					["PrimEmitType"] = 0,
					["NumDivideCircle"] = 1
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.1,
					["ScaleY"] = 8
				}
			}
		},
		["ew0605_bullet__ray_hoso"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 8
				},
				["ShapeInfo"] = {
					["VolumeType"] = 4,
					["ArcType"] = 1,
					["VolumeLatitudeDir"] = 2,
					["SweepLatitude"] = 1.5707,
					["PrimEmitType"] = 0,
					["NumDivideCircle"] = 1
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.13,
					["ScaleY"] = 9
				}
			}
		},
		["ew0605_bullet__emit_aura_rainbow"] = {
			["fields"] = {
				["Emission"] = {
					["Duration"] = 10,
					["Interval"] = 8
				},
				["ParticleScale"] = {
					["ScaleX"] = 3.8,
					["ScaleZ"] = 3.8
				}
			},
			["material"] = "zapcf/za0605/ew0605_bullet__emit_aura_rainbow_239576"
		},
		["ew0605_bullet__first_emit_aura_rainbow"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 3.4,
					["ScaleZ"] = 3.4
				}
			},
			["material"] = "zapcf/za0605/ew0605_bullet__first_emit_aura_rainbow_239576"
		},
		["ew0605_bullet__base_color"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 42
				},
				["ParticleScale"] = {
					["ScaleX"] = 4.5,
					["ScaleY"] = 4.5
				}
			}
		},
		["ew0605_bullet__spark"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.24,
					["ScaleY"] = 0.24
				}
			},
			["material"] = "zapcf/za0605/ew0605_bullet__spark_239576"
		},
		["cmn_hit_medium__back"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.56,
					["ScaleY"] = 1.56,
					["ScaleZ"] = 1.56
				}
			},
			["material"] = "zapcf/za0605/cmn_hit_medium__back_239576"
		},
		["cmn_hit_medium__front"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.1700000000000002,
					["ScaleY"] = 1.1700000000000002,
					["ScaleZ"] = 1.1700000000000002
				}
			},
			["material"] = "zapcf/za0605/cmn_hit_medium__front_239576"
		},
		["cmn_hit_medium__line"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.065,
					["ScaleY"] = 1.3,
					["ScaleZ"] = 0.65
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
		},
		["cmn_impact_tp17_00__glow"] = {
			["opacity"] = 0.6
		}
	},
	["shots"] = {
		["hitOnTarget"] = true,
		["areaScale"] = 1.6
	}
}

