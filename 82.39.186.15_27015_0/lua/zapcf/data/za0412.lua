-- oink.industries
-- lua source: lua/zapcf/data/za0412.lua
return {
	["key"] = "za0412",
	["pcf"] = "particles/zapcf_za0412_239823.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0412_239823_cmn_hit_medium__line",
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
		["cmn_impact_tp11_00__shock"] = {
			["system"] = "zapcf_za0412_239823_cmn_impact_tp11_00__shock",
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
		["cmn_impact_tp11_00__shock02"] = {
			["system"] = "zapcf_za0412_239823_cmn_impact_tp11_00__shock02",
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
		["cmn_impact_tp11_00__grain"] = {
			["system"] = "zapcf_za0412_239823_cmn_impact_tp11_00__grain",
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
		["cmn_impact_tp11_00__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0412/cmn_impact_tp11_00__glow_239823",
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
		["cmn_ready_foot_tp11_01__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0412/cmn_ready_foot_tp11_01__light_239823",
				["birth"] = 0.0,
				["life"] = 0.0,
				["width"] = 3.0,
				["height"] = 3.0,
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
		["ew0412_bullet__core_main"] = {
			["halo"] = {
				["lift"] = 0.9,
				["material"] = "zapcf/za0412/ew0412_bullet__core_main_239823",
				["birth"] = 0.0,
				["life"] = 0.0,
				["width"] = 2.0,
				["height"] = 2.0,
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
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0412_bullet__aura_02_moya"] = {
			["system"] = "zapcf_za0412_239823_ew0412_bullet__aura_02_moya",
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
		["ew0412_bullet__aura_02_moya_start"] = {
			["system"] = "zapcf_za0412_239823_ew0412_bullet__aura_02_moya_start",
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
		["ew0412_bullet__bright"] = {
			["system"] = "zapcf_za0412_239823_ew0412_bullet__bright",
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 1,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0412_bullet__dust"] = {
			["system"] = "zapcf_za0412_239823_ew0412_bullet__dust",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 20,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0412_bullet__fire_spark"] = {
			["system"] = "zapcf_za0412_239823_ew0412_bullet__fire_spark",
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
		["ew0412_charge__core_main"] = {
			["system"] = "zapcf_za0412_239823_ew0412_charge__core_main",
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0412_charge__aura_02_moya"] = {
			["system"] = "zapcf_za0412_239823_ew0412_charge__aura_02_moya",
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
		["ew0412_charge__bright"] = {
			["system"] = "zapcf_za0412_239823_ew0412_charge__bright",
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0412_charge__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0412/ew0412_charge__glow_239823",
				["birth"] = 0.0,
				["life"] = 40.0,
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
		["ew0412_charge__grain_01"] = {
			["system"] = "zapcf_za0412_239823_ew0412_charge__grain_01",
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
		["ew0412_end__core_main"] = {
			["system"] = "zapcf_za0412_239823_ew0412_end__core_main",
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = true,
			["camCp"] = false
		},
		["ew0412_end__aura_02_moya"] = {
			["system"] = "zapcf_za0412_239823_ew0412_end__aura_02_moya",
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
		["ew0412_end__dust"] = {
			["system"] = "zapcf_za0412_239823_ew0412_end__dust",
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
		["ew0412_impact__glow"] = {
			["halo"] = {
				["lift"] = 0.6,
				["material"] = "zapcf/za0412/ew0412_impact__glow_239823",
				["birth"] = 0.0,
				["life"] = 20.0,
				["width"] = 4.6,
				["height"] = 4.6,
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
		["ew0412_impact__grain_Copy1"] = {
			["system"] = "zapcf_za0412_239823_ew0412_impact__grain_Copy1",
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
		["ew0412_impact__core"] = {
			["halo"] = {
				["material"] = "zapcf/za0412/ew0412_impact__core_239823",
				["birth"] = 0.0,
				["life"] = 10.0,
				["width"] = 3.0,
				["height"] = 3.0,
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
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = true
		},
		["ew0412_impact__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0412/ew0412_impact__light_239823",
				["birth"] = 0.0,
				["life"] = 16.0,
				["width"] = 8.0,
				["height"] = 8.0,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 1.0,
						[3] = 1.0
					},
					[2] = {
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
					},
					[2] = {
						[1] = 1.0,
						[2] = 0.0,
						[3] = 0.0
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
		}
	},
	["tweaks"] = {
		["ew0412_charge__trail_charge"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.28,
					["ScaleY"] = 1.0,
					["ScaleZ"] = 0.28
				}
			}
		},
		["ew0412_charge__trail_02"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.7,
					["ScaleY"] = 6.0,
					["ScaleZ"] = 1.7
				}
			}
		},
		["ew0412_charge__glow"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 3.4,
					["ScaleY"] = 3.4
				}
			},
			["opacity"] = 1.0
		},
		["ew0412_impact__light"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 32
				}
			},
			["opacity"] = 1.0
		},
		["cmn_ready_foot_tp11_01__light"] = {
			["opacity"] = 0.6
		},
		["ew0412_impact__glow"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 4.6,
					["ScaleY"] = 4.6
				}
			},
			["opacity"] = 1.0
		},
		["ew0412_impact__shock"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 2.0
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.45,
					["ScaleY"] = 1.15
				}
			}
		},
		["ew0412_impact__happa"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0
				},
				["ParticleData"] = {
					["Life"] = 26
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.25,
					["ScaleY"] = 0.24
				}
			}
		},
		["ew0412_bullet__dust"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 2.0
				},
				["ParticleData"] = {
					["Life"] = 26
				}
			}
		},
		["ew0412_charge__base"] = {
			["material"] = "zapcf/za0412/ew0412_charge__base_239823"
		},
		["ew0412_bullet__base"] = {
			["material"] = "zapcf/za0412/ew0412_bullet__base_239823"
		},
		["ew0412_end__base"] = {
			["material"] = "zapcf/za0412/ew0412_end__base_239823"
		},
		["ew0412_bullet__core_main"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 2.0,
					["ScaleY"] = 2.0
				}
			}
		},
		["ew0412_bullet__happa_lit_Copy1"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 2.0,
					["Interval"] = 2
				}
			}
		},
		["ew0412_charge__happa_lit"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 3.0
				}
			}
		},
		["ew0412_end__happa_lit"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 6.0
				}
			}
		},
		["cmn_ready_foot_tp11_01__uni"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0,
					["Interval"] = 2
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
			["material"] = "zapcf/za0412/cmn_hit_medium__back_239823"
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
		["cmn_impact_tp11_00__shock"] = {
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
		["cmn_impact_tp11_00__shock02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0
				}
			},
			["opacity"] = 0.45
		},
		["cmn_impact_tp11_00__grain"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 30
				}
			}
		},
		["cmn_impact_tp11_00__grain_leaf"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 8.0
				}
			}
		},
		["cmn_impact_tp11_00__glow"] = {
			["opacity"] = 0.6
		},
		["ew0412_end__dust"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 5.0
				}
			}
		},
		["ew0412_impact__grain_Copy1"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 12.0
				}
			}
		}
	}
}

