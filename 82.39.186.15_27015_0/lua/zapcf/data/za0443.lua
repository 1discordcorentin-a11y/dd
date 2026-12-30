-- oink.industries
-- lua source: lua/zapcf/data/za0443.lua
return {
	["key"] = "za0443",
	["pcf"] = "particles/zapcf_za0443_238659.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0443_238659_cmn_hit_medium__line",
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
			["system"] = "zapcf_za0443_238659_cmn_impact_suimen_00__shock_burst",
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
			["system"] = "zapcf_za0443_238659_cmn_impact_suimen_00__ring",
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
		["cmn_ready_foot_tp08_01__uni_Copy1"] = {
			["system"] = "zapcf_za0443_238659_cmn_ready_foot_tp08_01__uni_Copy1",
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
		["ew0443_1_bullet__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0443/ew0443_1_bullet__light_238659",
				["birth"] = 3.0,
				["life"] = 35.0,
				["width"] = 12.0,
				["height"] = 12.0,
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
						[2] = 0.0,
						[3] = 0.0
					},
					[2] = {
						[1] = 0.15,
						[2] = 1.0,
						[3] = 1.0
					},
					[3] = {
						[1] = 0.55,
						[2] = 0.5,
						[3] = 0.5
					},
					[4] = {
						[1] = 1.0,
						[2] = 0.0,
						[3] = 0.0
					}
				},
				["cols"] = 1,
				["rows"] = 1,
				["frames"] = 1,
				["soft"] = 0.0,
				["opacity"] = 2.0,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0443_1_bullet__flash_core"] = {
			["halo"] = {
				["lift"] = 2.6,
				["material"] = "zapcf/za0443/ew0443_1_bullet__flash_core_238659",
				["birth"] = 0.0,
				["life"] = 13.0,
				["width"] = 7.0,
				["height"] = 7.0,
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
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["scaleFade"] = true
		},
		["ew0443_1_bullet__around_par"] = {
			["system"] = "zapcf_za0443_238659_ew0443_1_bullet__around_par",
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
		["ew0443_bullet__ball"] = {
			["system"] = "zapcf_za0443_238659_ew0443_bullet__ball",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 40,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = true,
			["scaleFade"] = true,
			["camCp"] = false
		},
		["ew0443_bullet__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0443/ew0443_bullet__light_238659",
				["birth"] = 0.0,
				["life"] = 0.0,
				["width"] = 5.0,
				["height"] = 5.0,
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
				["opacity"] = 1.0,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0443_bullet__glow"] = {
			["system"] = "zapcf_za0443_238659_ew0443_bullet__glow",
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = true,
			["scaleFade"] = true,
			["camCp"] = true
		},
		["ew0443_bullet__steam"] = {
			["system"] = "zapcf_za0443_238659_ew0443_bullet__steam",
			["follow"] = 1,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 20,
			["continuous"] = 1,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0443_bullet__spark"] = {
			["system"] = "zapcf_za0443_238659_ew0443_bullet__spark",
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
		["ew0443_muzzle__core"] = {
			["halo"] = {
				["material"] = "zapcf/za0443/ew0443_muzzle__core_238659",
				["birth"] = 0.0,
				["life"] = 40.0,
				["width"] = 6.0,
				["height"] = 6.0,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 1.0,
						[3] = 1.0
					},
					[2] = {
						[1] = 0.17,
						[2] = 0.56,
						[3] = 0.56
					},
					[3] = {
						[1] = 0.39,
						[2] = 0.28,
						[3] = 0.28
					},
					[4] = {
						[1] = 0.72,
						[2] = 0.11,
						[3] = 0.11
					},
					[5] = {
						[1] = 1.0,
						[2] = 0.0,
						[3] = 0.0
					}
				},
				["cols"] = 1,
				["rows"] = 1,
				["frames"] = 1,
				["soft"] = 1.0,
				["opacity"] = 1.0,
				["near"] = 5.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = true
		},
		["ew0443_muzzle__flash"] = {
			["halo"] = {
				["material"] = "zapcf/za0443/ew0443_muzzle__flash_238659",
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
		["ew0443_muzzle__grain"] = {
			["system"] = "zapcf_za0443_238659_ew0443_muzzle__grain",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		}
	},
	["tweaks"] = {
		["ew0443_bullet__ball"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				}
			}
		},
		["ew0443_1_bullet__smoke_core"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.02,
					["ScaleY"] = 1.02,
					["ScaleZ"] = 1.02
				},
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				}
			}
		},
		["ew0443_1_bullet__shock_core"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1,
					["Duration"] = 1
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.65,
					["ScaleY"] = 0.85
				},
				["ParticleData"] = {
					["Life"] = 13
				},
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				}
			}
		},
		["ew0443_1_bullet__shock"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 7
				},
				["ShapeInfo"] = {
					["PrimEmitType"] = 1
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.32,
					["ScaleY"] = 0.44
				},
				["ParticleData"] = {
					["Life"] = 12
				}
			}
		},
		["ew0443_bullet__light"] = {

		},
		["ew0443_1_bullet__light"] = {
			["opacity"] = 2
		},
		["ew0443_bullet__blink_rim"] = {
			["off"] = true
		},
		["ew0443_1_bullet__flash_core"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 7,
					["ScaleY"] = 7,
					["ScaleZ"] = 7
				},
				["ParticleData"] = {
					["Life"] = 13
				}
			}
		},
		["ew0443_1_bullet__flash"] = {
			["opacity"] = 2
		},
		["ew0443_1_bullet__grain_00"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 2,
					["Interval"] = 2
				},
				["ParticleData"] = {
					["Life"] = 60
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.22,
					["ScaleY"] = 0.22,
					["ScaleZ"] = 0.22
				}
			},
			["material"] = "zapcf/za0443/ew0443_1_bullet__grain_00_238659"
		},
		["ew0443_1_bullet__smoke"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.95,
					["ScaleY"] = 1.1,
					["ScaleZ"] = 0.95
				}
			}
		},
		["ew0443_1_bullet__grain_01"] = {
			["off"] = true
		},
		["ew0443_1_bullet__piece"] = {
			["off"] = true
		},
		["ew0443_bullet__base"] = {
			["material"] = "zapcf/za0443/ew0443_bullet__base_238659"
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
			["material"] = "zapcf/za0443/cmn_hit_medium__back_238659"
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
		["areaScale"] = 1
	}
}

