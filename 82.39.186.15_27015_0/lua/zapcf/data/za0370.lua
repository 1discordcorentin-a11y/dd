-- oink.industries
-- lua source: lua/zapcf/data/za0370.lua
return {
	["key"] = "za0370",
	["pcf"] = "particles/zapcf_za0370_430822.pcf",
	["systems"] = {
		["cmn_hit_medium__back"] = {
			["halo"] = {
				["lift"] = 1.0,
				["front"] = true,
				["material"] = "zapcf/za0370/cmn_hit_medium__back_430822",
				["birth"] = 2.0,
				["life"] = 40.0,
				["width"] = 6.0,
				["height"] = 6.0,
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
				["near"] = 10.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0370_430822_cmn_hit_medium__line",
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
		["cmn_ready_foot_tp01_01__uni"] = {
			["system"] = "zapcf_za0370_430822_cmn_ready_foot_tp01_01__uni",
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
		["ew0370_bullet__spark_aka"] = {
			["system"] = "zapcf_za0370_430822_ew0370_bullet__spark_aka",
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
		["ew0370_bullet__spark_ao"] = {
			["system"] = "zapcf_za0370_430822_ew0370_bullet__spark_ao",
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
		["ew0370_bullet__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0370/ew0370_bullet__light_430822",
				["birth"] = 0.0,
				["life"] = 50.0,
				["width"] = 2.6,
				["height"] = 2.6,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 0.0,
						[3] = 0.0
					},
					[2] = {
						[1] = 0.09,
						[2] = 1.0,
						[3] = 1.0
					},
					[3] = {
						[1] = 0.66,
						[2] = 1.0,
						[3] = 1.0
					},
					[4] = {
						[1] = 1.0,
						[2] = 0.0,
						[3] = 0.0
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
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0370_bullet__shock_deco_Copy1"] = {
			["system"] = "zapcf_za0370_430822_ew0370_bullet__shock_deco_Copy1",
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
		["ew0370_bullet__base"] = {
			["system"] = "zapcf_za0370_430822_ew0370_bullet__base",
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 6,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		}
	},
	["tweaks"] = {
		["ew0370_warp_main__C_shockwave01"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["Emission"] = {
					["Rate"] = 2
				}
			}
		},
		["ew0370_warp_main__C_shockwave02"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["Emission"] = {
					["Rate"] = 2
				}
			}
		},
		["ew0370_warp_main__sand01"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["Emission"] = {
					["Rate"] = 2
				}
			}
		},
		["ew0370_warp_main__sand02"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["Emission"] = {
					["Rate"] = 2
				}
			}
		},
		["ew0370_warp_main__durt"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["Emission"] = {
					["Rate"] = 2
				}
			}
		},
		["ew0370_warp_main__C_shock_main01"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["Emission"] = {
					["Rate"] = 2
				}
			}
		},
		["cmn_warp_body__line_random"] = {

		},
		["cmn_warp_body__line_main"] = {

		},
		["cmn_warp_body__line_main_Copy1"] = {

		},
		["ew0370_warp_main__rock"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 4
				}
			},
			["material"] = "zapcf/za0370/ew0370_warp_main__rock_430822"
		},
		["ew0370_warp_main__C_shock_main02_Copy1_Copy1"] = {
			["material"] = "zapcf/za0370/ew0370_warp_main__c_shock_main02_copy1_copy1_430822"
		},
		["ew0370_bullet__trail_aka"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleY"] = 2.0
				}
			}
		},
		["ew0370_bullet__spark_aka"] = {

		},
		["cmn_hit_medium__back"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 40
				},
				["ParticleScale"] = {
					["ScaleX"] = 6,
					["ScaleY"] = 6,
					["ScaleZ"] = 6
				}
			},
			["material"] = "zapcf/za0370/cmn_hit_medium__back_430822"
		},
		["ew0370_bullet__trail_ao"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.5,
					["ScaleZ"] = 1.5
				}
			}
		},
		["ew0370_bullet__shock_core"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1
				},
				["ParticleScale"] = {
					["ScaleX"] = 2.4,
					["ScaleY"] = 2.4
				}
			}
		},
		["ew0370_bullet__shock_core_Copy1"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.7,
					["ScaleY"] = 1.7
				}
			}
		},
		["ew0370_bullet__shock_deco"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.3,
					["ScaleY"] = 1.1
				}
			}
		},
		["ew0370_bullet__shock_deco_Copy1_Copy1"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.3,
					["ScaleY"] = 1.1
				}
			}
		},
		["ew0370_bullet__light"] = {
			["opacity"] = 0.8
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
		["areaScale"] = 0.6
	}
}

