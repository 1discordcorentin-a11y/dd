-- oink.industries
-- lua source: lua/zapcf/data/za0225.lua
return {
	["key"] = "za0225",
	["pcf"] = "particles/zapcf_za0225_463341.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0225_463341_cmn_hit_medium__line",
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
			["system"] = "zapcf_za0225_463341_cmn_impact_tp15_00__shock",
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
			["system"] = "zapcf_za0225_463341_cmn_impact_tp15_00__shock02",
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
				["material"] = "zapcf/za0225/cmn_impact_tp15_00__glow_463341",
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
			["system"] = "zapcf_za0225_463341_cmn_impact_tp15_00__grain",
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
			["system"] = "zapcf_za0225_463341_cmn_ready_foot_tp15_01__uni",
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
				["material"] = "zapcf/za0225/cmn_ready_foot_tp15_01__light_463341",
				["birth"] = 0.0,
				["life"] = 0.0,
				["width"] = 2.8,
				["height"] = 2.8,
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
		["ew0225_bullet__pos"] = {
			["system"] = "zapcf_za0225_463341_ew0225_bullet__pos",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 60,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = true,
			["scaleFade"] = true,
			["camCp"] = false
		},
		["ew0225_muzzle__tubu_first"] = {
			["system"] = "zapcf_za0225_463341_ew0225_muzzle__tubu_first",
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
		["ew0225_muzzle__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0225/ew0225_muzzle__glow_463341",
				["birth"] = 0.0,
				["life"] = 60.0,
				["width"] = 3.0,
				["height"] = 3.0,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 1.0,
						[3] = 1.0
					}
				},
				["cols"] = 8,
				["rows"] = 4,
				["frames"] = 32,
				["soft"] = 1.0,
				["opacity"] = 0.6,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = true
		},
		["ew0225_muzzle__tubu_col_Copy1"] = {
			["system"] = "zapcf_za0225_463341_ew0225_muzzle__tubu_col_Copy1",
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
		["cmn_ready_foot_tp15_01__light"] = {
			["opacity"] = 0.5
		},
		["ew0225_bullet__smoke01"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.95,
					["ScaleY"] = 0.95,
					["ScaleZ"] = 0.95
				},
				["ParticleVelocity"] = {
					["DesignatedDirScale"] = 0.06
				},
				["EmitterInfo"] = {
					["TransZ"] = 0.3
				}
			},
			["opacity"] = 0.21,
			["material"] = "zapcf/za0225/ew0225_bullet__smoke01_463341"
		},
		["ew0225_bullet__smoke02"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.6,
					["ScaleY"] = 0.6,
					["ScaleZ"] = 0.6
				}
			},
			["opacity"] = 0.21,
			["material"] = "zapcf/za0225/ew0225_bullet__smoke02_463341"
		},
		["ew0225_bullet__smoke03"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.95,
					["ScaleY"] = 0.95,
					["ScaleZ"] = 0.95
				},
				["ParticleVelocity"] = {
					["DesignatedDirScale"] = 0.06
				},
				["EmitterInfo"] = {
					["TransZ"] = 0.3
				}
			},
			["opacity"] = 0.21,
			["material"] = "zapcf/za0225/ew0225_bullet__smoke03_463341"
		},
		["ew0225_muzzle__glow"] = {
			["opacity"] = 0.6
		},
		["ew0225_bullet__white"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.14,
					["ScaleY"] = 1.15,
					["ScaleZ"] = 0.14
				}
			},
			["material"] = "zapcf/za0225/ew0225_bullet__white_463341"
		},
		["cmn_impact_tp15_00__shock"] = {

		},
		["ew0225_bullet__usu"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.14,
					["ScaleY"] = 1.14,
					["ScaleZ"] = 1.14
				},
				["ParticleVelocity"] = {
					["DesignatedDirScale"] = 0.06
				},
				["EmitterInfo"] = {
					["TransZ"] = 0.3
				}
			},
			["opacity"] = 0.24,
			["material"] = "zapcf/za0225/ew0225_bullet__usu_463341"
		},
		["ew0225_bullet__fire_mesh_"] = {
			["opacity"] = 0.5,
			["material"] = "zapcf/za0225/ew0225_bullet__fire_mesh__463341"
		},
		["ew0225_bullet__fire_mesh_glow"] = {
			["off"] = true
		},
		["ew0225_bullet__fire_mesh_light"] = {
			["off"] = true
		},
		["ew0225_bullet__tubu_col"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 0.6
				},
				["ParticleData"] = {
					["Life"] = 36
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
			["material"] = "zapcf/za0225/cmn_hit_medium__back_463341"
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
		["hitOnTarget"] = true
	}
}

