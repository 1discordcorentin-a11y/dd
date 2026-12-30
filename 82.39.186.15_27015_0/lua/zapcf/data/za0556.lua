-- oink.industries
-- lua source: lua/zapcf/data/za0556.lua
return {
	["key"] = "za0556",
	["pcf"] = "particles/zapcf_za0556_431637.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0556_431637_cmn_hit_medium__line",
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
		["cmn_ready_foot_tp14_01__uni"] = {
			["system"] = "zapcf_za0556_431637_cmn_ready_foot_tp14_01__uni",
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
		["cmn_ready_foot_tp14_01__uni_Copy1"] = {
			["system"] = "zapcf_za0556_431637_cmn_ready_foot_tp14_01__uni_Copy1",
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
		["ew0556_bullet__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0556/ew0556_bullet__glow_431637",
				["birth"] = 0.0,
				["life"] = 22.0,
				["width"] = 2.013,
				["height"] = 2.013,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 0.5,
						[3] = 0.5
					},
					[2] = {
						[1] = 0.2,
						[2] = 1.8,
						[3] = 1.8
					},
					[3] = {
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
				["near"] = 5.0
			},
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0556_bullet__snow_muzzle"] = {
			["system"] = "zapcf_za0556_431637_ew0556_bullet__snow_muzzle",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 30,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0556_impact__glow"] = {
			["halo"] = {
				["lift"] = 0.6,
				["front"] = true,
				["material"] = "zapcf/za0556/ew0556_impact__glow_431637",
				["birth"] = 0.0,
				["life"] = 24.0,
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
				["soft"] = 1.0,
				["opacity"] = 1.0,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0556_impact__tubu_col"] = {
			["system"] = "zapcf_za0556_431637_ew0556_impact__tubu_col",
			["follow"] = 1,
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
		["ew0556_sign__pillar"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 20
				}
			}
		},
		["ew0556_impact__tubu"] = {
			["off"] = true
		},
		["ew0556_impact__shock01"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["VolumeType"] = 7
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.6,
					["ScaleY"] = 1.9
				},
				["Emission"] = {
					["Rate"] = 3
				}
			},
			["material"] = "zapcf/za0556/ew0556_impact__shock01_431637"
		},
		["ew0556_impact__glow"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 4.5,
					["ScaleY"] = 4.5
				}
			}
		},
		["ew0556_end__ice_1"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["ParticleVelocity"] = {
					["AllDirection"] = 0.24
				}
			}
		},
		["ew0556_end__ice_2"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["VolumeType"] = 7,
					["DivideEmit"] = 1
				},
				["Emission"] = {
					["Rate"] = 6
				},
				["ParticleScale"] = {
					["ScaleX"] = 1.0,
					["ScaleY"] = 1.0,
					["ScaleZ"] = 1.0
				},
				["ParticleVelocity"] = {
					["AllDirection"] = 0.2,
					["VelRandom"] = 50
				}
			}
		},
		["ew0556_end__ice_3"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["VolumeType"] = 7,
					["DivideEmit"] = 1
				},
				["Emission"] = {
					["Rate"] = 3
				},
				["ParticleScale"] = {
					["ScaleX"] = 1.25,
					["ScaleY"] = 1.25,
					["ScaleZ"] = 1.25
				},
				["ParticleVelocity"] = {
					["AllDirection"] = 0.26,
					["VelRandom"] = 50
				}
			}
		},
		["ew0556_bullet__smoke"] = {
			["opacity"] = 0.08
		},
		["ew0556_sign__rock_child_01"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 7
				}
			}
		},
		["ew0556_sign__rock_child_02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 12
				},
				["ParticleData"] = {
					["Life"] = 16
				}
			}
		},
		["ew0556_sign__rock_child_03"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 16
				},
				["ParticleData"] = {
					["Life"] = 8
				}
			}
		},
		["ew0556_sign__rock_child_04"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 20
				},
				["ParticleData"] = {
					["Life"] = 5
				}
			}
		},
		["ew0556_impact__tubu_col"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 12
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
			["material"] = "zapcf/za0556/cmn_hit_medium__back_431637"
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
		["childCount"] = 1
	}
}

