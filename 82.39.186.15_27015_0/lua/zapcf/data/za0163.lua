-- oink.industries
-- lua source: lua/zapcf/data/za0163.lua
return {
	["key"] = "za0163",
	["pcf"] = "particles/zapcf_za0163_461867.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0163_461867_cmn_hit_medium__line",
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
		["cmn_impact_tp00_00__shock02"] = {
			["system"] = "zapcf_za0163_461867_cmn_impact_tp00_00__shock02",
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
		["cmn_impact_tp00_00__grain"] = {
			["system"] = "zapcf_za0163_461867_cmn_impact_tp00_00__grain",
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
		["cmn_impact_tp00_00__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0163/cmn_impact_tp00_00__glow_461867",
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
				["opacity"] = 0.0,
				["near"] = 5.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["cmn_ready_foot_tp00_01__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0163/cmn_ready_foot_tp00_01__light_461867",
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
		["ew0163_claw__grain"] = {
			["system"] = "zapcf_za0163_461867_ew0163_claw__grain",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0163_claw__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0163/ew0163_claw__light_461867",
				["birth"] = 0.0,
				["life"] = 23.0,
				["width"] = 6.0,
				["height"] = 6.0,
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
						[1] = 0.11,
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
				["opacity"] = 0.5,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["scaleFade"] = false
		}
	},
	["tweaks"] = {
		["cmn_hit_medium__back"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 6
				},
				["ParticleData"] = {
					["Life"] = 10
				},
				["ParticleScale"] = {
					["ScaleX"] = 1.8,
					["ScaleY"] = 1.8,
					["ScaleZ"] = 1.8
				}
			},
			["material"] = "zapcf/za0163/cmn_hit_medium__back_461867"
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
					["ScaleX"] = 1.3,
					["ScaleY"] = 1.3,
					["ScaleZ"] = 1.3
				}
			},
			["material"] = "zapcf/za0163/cmn_hit_medium__front_461867"
		},
		["cmn_hit_medium__line"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.05,
					["ScaleY"] = 1.3
				}
			}
		},
		["cmn_impact_tp00_00__glow"] = {
			["opacity"] = 0.0
		},
		["ew0163_claw__slash_main"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.65,
					["ScaleY"] = 1.75,
					["ScaleZ"] = 1.65
				},
				["EmitterInfo"] = {
					["TransX"] = 0.65
				}
			}
		},
		["ew0163_claw__light"] = {
			["opacity"] = 0.5
		},
		["ew0163_claw__grain"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 16
				}
			}
		},
		["cmn_impact_tp00_00__shock"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 13
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.18,
					["ScaleY"] = 0.4
				}
			},
			["strict"] = true
		},
		["cmn_impact_tp00_00__shock02"] = {
			["opacity"] = 0.0
		},
		["cmn_ready_foot_tp00_01__light"] = {
			["opacity"] = 0.6
		},
		["cmn_ready_foot_tp00_01__main"] = {
			["material"] = "zapcf/za0163/cmn_ready_foot_tp00_01__main_461867"
		},
		["cmn_impact_tp00_00__grain"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 30
				}
			}
		}
	},
	["shots"] = {
		["hitOnTarget"] = true,
		["center"] = {0, 0, 0.85}
	}
}

