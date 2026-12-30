-- oink.industries
-- lua source: lua/zapcf/data/za0406.lua
return {
	["key"] = "za0406",
	["pcf"] = "particles/zapcf_za0406_238540.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0406_238540_cmn_hit_medium__line",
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
		["cmn_impact_tp15_00__shock"] = {
			["system"] = "zapcf_za0406_238540_cmn_impact_tp15_00__shock",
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
		["cmn_impact_tp15_00__shock02"] = {
			["system"] = "zapcf_za0406_238540_cmn_impact_tp15_00__shock02",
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
		["cmn_impact_tp15_00__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0406/cmn_impact_tp15_00__glow_238540",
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
		["cmn_impact_tp15_00__grain"] = {
			["system"] = "zapcf_za0406_238540_cmn_impact_tp15_00__grain",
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
		["cmn_ready_foot_tp15_01__uni"] = {
			["system"] = "zapcf_za0406_238540_cmn_ready_foot_tp15_01__uni",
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
		["cmn_ready_foot_tp15_01__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0406/cmn_ready_foot_tp15_01__light_238540",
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
		["ew0406_charge__tubu_col"] = {
			["system"] = "zapcf_za0406_238540_ew0406_charge__tubu_col",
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
		["ew0406_charge__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0406/ew0406_charge__light_238540",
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
						[2] = 0.43880600000000003,
						[3] = 0.43880600000000003
					},
					[3] = {
						[1] = 0.67,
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
				["opacity"] = 0.65,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0406_charge__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0406/ew0406_charge__glow_238540",
				["birth"] = 0.0,
				["life"] = 60.0,
				["width"] = 5.0,
				["height"] = 5.0,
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
				["opacity"] = 0.45,
				["near"] = 3.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = true
		},
		["ew0406_muzzle__tubu_col"] = {
			["system"] = "zapcf_za0406_238540_ew0406_muzzle__tubu_col",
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
		["ew0406_muzzle__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0406/ew0406_muzzle__glow_238540",
				["birth"] = 0.0,
				["life"] = 40.0,
				["width"] = 2.3,
				["height"] = 2.3,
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
				["near"] = 3.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = true
		},
		["ew0406_muzzle__tubu_col_Copy1"] = {
			["system"] = "zapcf_za0406_238540_ew0406_muzzle__tubu_col_Copy1",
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
		["ew0406_muzzle__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0406/ew0406_muzzle__light_238540",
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
				["opacity"] = 0.65,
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
		["ew0406_bullet__main"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.0,
					["ScaleZ"] = 1.0
				}
			},
			["material"] = "zapcf/za0406/ew0406_bullet__main_238540"
		},
		["ew0406_bullet__main_glow"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.0,
					["ScaleZ"] = 1.0
				}
			}
		},
		["ew0406_bullet__outline"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.35,
					["ScaleZ"] = 1.35
				}
			},
			["material"] = "zapcf/za0406/ew0406_bullet__outline_238540"
		},
		["ew0406_bullet__par"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 3
				}
			}
		},
		["ew0406_bullet__par_Copy1"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 3
				}
			}
		},
		["ew0406_end__main"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.0,
					["ScaleZ"] = 1.0
				}
			},
			["material"] = "zapcf/za0406/ew0406_end__main_238540"
		},
		["ew0406_end__main_glow"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.0,
					["ScaleZ"] = 1.0
				}
			}
		},
		["ew0406_end__outline"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.35,
					["ScaleZ"] = 1.35
				}
			},
			["material"] = "zapcf/za0406/ew0406_end__outline_238540"
		},
		["ew0406_end__par"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 3
				}
			}
		},
		["ew0406_end__par_Copy1"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 3
				}
			}
		},
		["ew0406_charge__glow"] = {
			["opacity"] = 0.45
		},
		["ew0406_muzzle__glow"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 2.3,
					["ScaleY"] = 2.3
				},
				["ParticleData"] = {
					["Life"] = 40
				},
				["EmitterInfo"] = {
					["TransZ"] = 0.5
				}
			}
		},
		["ew0406_muzzle__tubu_col"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 130
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.13,
					["ScaleY"] = 0.13
				},
				["ParticleVelocity"] = {
					["DesignatedDirY"] = 2.5,
					["DesignatedDirZ"] = 2.0
				}
			}
		},
		["ew0406_muzzle__tubu_col_Copy1"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 3
				}
			}
		},
		["ew0406_charge__tubu_col"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 10
				}
			}
		},
		["cmn_ready_foot_tp15_01__light"] = {
			["opacity"] = 0.5
		},
		["ew0406_charge__light"] = {
			["opacity"] = 0.65
		},
		["ew0406_muzzle__light"] = {
			["opacity"] = 0.65
		},
		["cmn_hit_medium__back"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.7,
					["ScaleY"] = 1.7
				}
			},
			["material"] = "zapcf/za0406/cmn_hit_medium__back_238540"
		},
		["cmn_hit_medium__front"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.25,
					["ScaleY"] = 1.25
				}
			}
		},
		["ew0406_muzzle__outline"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 2.0,
					["ScaleZ"] = 2.0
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
		["cmn_impact_tp15_00__shock"] = {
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
		["cmn_impact_tp15_00__shock02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0
				}
			},
			["opacity"] = 0.45
		},
		["cmn_impact_tp15_00__glow"] = {
			["opacity"] = 0.6
		},
		["cmn_impact_tp15_00__grain"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 30
				}
			}
		}
	},
	["shots"] = {
		["speedScale"] = 1.4,
		["range"] = 600
	}
}

