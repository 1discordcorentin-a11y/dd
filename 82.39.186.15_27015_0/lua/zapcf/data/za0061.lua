-- oink.industries
-- lua source: lua/zapcf/data/za0061.lua
return {
	["key"] = "za0061",
	["pcf"] = "particles/zapcf_za0061_238473.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0061_238473_cmn_hit_medium__line",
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
		["cmn_impact_tp10_00__splash"] = {
			["system"] = "zapcf_za0061_238473_cmn_impact_tp10_00__splash",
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
		["cmn_impact_tp10_00__splash02"] = {
			["system"] = "zapcf_za0061_238473_cmn_impact_tp10_00__splash02",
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
		["cmn_impact_tp10_00__grain"] = {
			["system"] = "zapcf_za0061_238473_cmn_impact_tp10_00__grain",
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
		["cmn_impact_tp10_00__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0061/cmn_impact_tp10_00__glow_238473",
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
		["cmn_muzzle_tp10_00__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0061/cmn_muzzle_tp10_00__glow_238473",
				["birth"] = 0.0,
				["life"] = 11.0,
				["width"] = 1.75,
				["height"] = 1.75,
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
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["cmn_muzzle_tp10_00__flash"] = {
			["system"] = "zapcf_za0061_238473_cmn_muzzle_tp10_00__flash",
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
		["cmn_muzzle_tp10_00__shock"] = {
			["system"] = "zapcf_za0061_238473_cmn_muzzle_tp10_00__shock",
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
		["cmn_muzzle_tp10_00__grain"] = {
			["system"] = "zapcf_za0061_238473_cmn_muzzle_tp10_00__grain",
			["follow"] = 1,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["cmn_ready_foot_tp10_01__uni"] = {
			["system"] = "zapcf_za0061_238473_cmn_ready_foot_tp10_01__uni",
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["cmn_ready_foot_tp10_01__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0061/cmn_ready_foot_tp10_01__light_238473",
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
				["opacity"] = 0.5,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 15,
			["scaleFade"] = false
		},
		["ew0061_bubble__bubble_s_4567"] = {
			["system"] = "zapcf_za0061_238473_ew0061_bubble__bubble_s_4567",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 5,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0061_bubble__bubble_core2"] = {
			["system"] = "zapcf_za0061_238473_ew0061_bubble__bubble_core2",
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 5,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0061_bubble__bubble_core_out"] = {
			["system"] = "zapcf_za0061_238473_ew0061_bubble__bubble_core_out",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 20,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0061_bubble__bubble_hed_plus"] = {
			["system"] = "zapcf_za0061_238473_ew0061_bubble__bubble_hed_plus",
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
		["ew0061_charge__awa_naka"] = {
			["system"] = "zapcf_za0061_238473_ew0061_charge__awa_naka",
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
		["ew0061_charge__bubble_core_out"] = {
			["system"] = "zapcf_za0061_238473_ew0061_charge__bubble_core_out",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 20,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0061_charge__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0061/ew0061_charge__light_238473",
				["birth"] = 0.0,
				["life"] = 60.0,
				["width"] = 5.0,
				["height"] = 5.0,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 0.0,
						[3] = 0.0
					},
					[2] = {
						[1] = 0.2,
						[2] = 1.0,
						[3] = 1.0
					},
					[3] = {
						[1] = 0.67,
						[2] = 0.75,
						[3] = 0.75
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
				["opacity"] = 0.9,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0061_charge__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0061/ew0061_charge__glow_238473",
				["birth"] = 0.0,
				["life"] = 40.0,
				["width"] = 2.8,
				["height"] = 2.8,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 1.0,
						[3] = 1.0
					},
					[2] = {
						[1] = 0.66,
						[2] = 1.0,
						[3] = 1.0
					},
					[3] = {
						[1] = 1.0,
						[2] = 0.0,
						[3] = 0.0
					}
				},
				["cols"] = 8,
				["rows"] = 4,
				["frames"] = 32,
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
		["ew0061_charge__awa_soto_Copy1"] = {
			["system"] = "zapcf_za0061_238473_ew0061_charge__awa_soto_Copy1",
			["follow"] = 1,
			["fadeAlpha"] = 1,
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
		["ew0061_bubble__bubble_core2"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.29,
					["ScaleY"] = 0.29
				}
			}
		},
		["ew0061_bubble__bubble_core_out"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.26,
					["ScaleY"] = 0.26
				}
			}
		},
		["ew0061_bubble__bubble_hed_plus"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.36,
					["ScaleY"] = 0.36
				}
			}
		},
		["ew0061_bubble__bubble_s_4567"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.42,
					["ScaleY"] = 0.42
				}
			}
		},
		["ew0061_charge__bubble_core_out"] = {

		},
		["cmn_impact_tp10_00__splash"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 14
				},
				["Emission"] = {
					["Rate"] = 4
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.26,
					["ScaleY"] = 0.45
				}
			}
		},
		["cmn_muzzle_tp10_00__shock"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 5
				},
				["ParticleData"] = {
					["Life"] = 16
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.1,
					["ScaleY"] = 0.14
				}
			}
		},
		["cmn_ready_foot_tp10_01__light"] = {
			["opacity"] = 0.5
		},
		["ew0061_charge__light"] = {
			["opacity"] = 0.9
		},
		["cmn_muzzle_tp10_00__grain"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 8
				},
				["EmitterStatic"] = {
					["AddVelToScale"] = 1.0
				}
			}
		},
		["cmn_muzzle_tp10_00__glow"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.75,
					["ScaleY"] = 1.75
				},
				["ParticleData"] = {
					["Life"] = 11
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
			["material"] = "zapcf/za0061/cmn_hit_medium__back_238473"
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
		["cmn_impact_tp10_00__grain"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 30
				}
			}
		},
		["cmn_impact_tp10_00__glow"] = {
			["opacity"] = 0.6
		}
	},
	["shots"] = {
		["speedScale"] = 1.4,
		["range"] = 550
	}
}

