-- oink.industries
-- lua source: lua/zapcf/data/za0452.lua
return {
	["key"] = "za0452",
	["pcf"] = "particles/zapcf_za0452_461540.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0452_461540_cmn_hit_medium__line",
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
			["system"] = "zapcf_za0452_461540_cmn_impact_tp11_00__shock",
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
			["system"] = "zapcf_za0452_461540_cmn_impact_tp11_00__shock02",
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
			["system"] = "zapcf_za0452_461540_cmn_impact_tp11_00__grain",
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
				["material"] = "zapcf/za0452/cmn_impact_tp11_00__glow_461540",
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
		["ew0452_bullet__hammer_ctrl"] = {
			["system"] = "zapcf_za0452_461540_ew0452_bullet__hammer_ctrl",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 30,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0452_bullet__sand"] = {
			["halo"] = {
				["material"] = "zapcf/za0452/ew0452_bullet__sand_461540",
				["birth"] = 31.0,
				["life"] = 11.0,
				["width"] = 3.2,
				["height"] = 3.2,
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
				["soft"] = 0.2,
				["opacity"] = 1.0,
				["near"] = 0.0
			},
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 40,
			["scaleFade"] = false
		},
		["ew0452_bullet__wood_piece"] = {
			["system"] = "zapcf_za0452_461540_ew0452_bullet__wood_piece",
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
		["ew0452_bullet__dust"] = {
			["system"] = "zapcf_za0452_461540_ew0452_bullet__dust",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 0,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		}
	},
	["tweaks"] = {
		["ew0452_bullet__hammer_ctrl"] = {
			["opacity"] = 0.0
		},
		["ew0452_bullet__hammer_main"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.00998,
					["ScaleY"] = 0.00998,
					["ScaleZ"] = 0.00998
				}
			}
		},
		["ew0452_bullet__hammer_rim"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.00998,
					["ScaleY"] = 0.00998,
					["ScaleZ"] = 0.00998
				},
				["EmitterStatic"] = {
					["RotateInitX"] = 0.0,
					["RotateInitY"] = 0.0,
					["RotateInitZ"] = 0.0
				}
			}
		},
		["ew0452_bullet__mesh_smoke_s"] = {
			["material"] = "zapcf/za0452/ew0452_bullet__mesh_smoke_s_461540"
		},
		["ew0452_bullet__mesh_smoke_l"] = {
			["material"] = "zapcf/za0452/ew0452_bullet__mesh_smoke_l_461540"
		},
		["ew0452_bullet__shock"] = {
			["strict"] = true
		},
		["ew0452_bullet__shock_center"] = {
			["strict"] = true
		},
		["ew0452_bullet__sand"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["VolumeType"] = 0
				},
				["EmitterInfo"] = {
					["TransY"] = 0.35
				},
				["Emission"] = {
					["Start"] = 31,
					["Duration"] = 1,
					["Rate"] = 1.0
				},
				["ParticleData"] = {
					["Life"] = 11,
					["LifeRandom"] = 0
				},
				["ParticleVelocity"] = {
					["AllDirection"] = 0.0
				},
				["ParticleScale"] = {
					["ScaleX"] = 3.2,
					["ScaleY"] = 3.2,
					["ScaleRandomX"] = 0.0,
					["ScaleRandomY"] = 0.0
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
			["material"] = "zapcf/za0452/cmn_hit_medium__back_461540"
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
		}
	},
	["shots"] = {
		["hitOnTarget"] = true
	}
}

