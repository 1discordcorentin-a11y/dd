-- oink.industries
-- lua source: lua/zapcf/data/za0420.lua
return {
	["key"] = "za0420",
	["pcf"] = "particles/zapcf_za0420_461166.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0420_461166_cmn_hit_medium__line",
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
			["system"] = "zapcf_za0420_461166_cmn_impact_suimen_00__shock_burst",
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
			["system"] = "zapcf_za0420_461166_cmn_impact_suimen_00__ring",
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
		["cmn_muzzle_tp14_00__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0420/cmn_muzzle_tp14_00__glow_461166",
				["birth"] = 0.0,
				["life"] = 24.0,
				["width"] = 3.0,
				["height"] = 3.0,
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
		["cmn_muzzle_tp14_00__flash"] = {
			["system"] = "zapcf_za0420_461166_cmn_muzzle_tp14_00__flash",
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
		["cmn_muzzle_tp14_00__shock"] = {
			["system"] = "zapcf_za0420_461166_cmn_muzzle_tp14_00__shock",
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
		["cmn_muzzle_tp14_00__grain_dust"] = {
			["system"] = "zapcf_za0420_461166_cmn_muzzle_tp14_00__grain_dust",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 40,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["cmn_ready_foot_tp14_01__uni"] = {
			["system"] = "zapcf_za0420_461166_cmn_ready_foot_tp14_01__uni",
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
			["system"] = "zapcf_za0420_461166_cmn_ready_foot_tp14_01__uni_Copy1",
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
		["ew0420_bullet__ice_dust"] = {
			["system"] = "zapcf_za0420_461166_ew0420_bullet__ice_dust",
			["follow"] = 1,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0420_impact__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0420/ew0420_impact__glow_461166",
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
				["opacity"] = 1.0,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0420_impact__tubu_col"] = {
			["system"] = "zapcf_za0420_461166_ew0420_impact__tubu_col",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		}
	},
	["tweaks"] = {
		["cmn_muzzle_tp14_00__grain_ice"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["ParticleData"] = {
					["Life"] = 18
				}
			}
		},
		["cmn_muzzle_tp14_00__grain_dust"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 24
				}
			}
		},
		["cmn_muzzle_tp14_00__ring"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 16
				}
			},
			["opacity"] = 0.65,
			["material"] = "zapcf/za0420/cmn_muzzle_tp14_00__ring_461166"
		},
		["ew0420_bullet__ice_ushiro_Copy1"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 22
				}
			}
		},
		["ew0420_impact__shock"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 4
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.4,
					["ScaleY"] = 0.7
				}
			},
			["opacity"] = 0.85
		},
		["ew0420_impact__shock02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.22,
					["ScaleY"] = 0.8
				}
			},
			["opacity"] = 0.85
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
			["material"] = "zapcf/za0420/cmn_hit_medium__back_461166"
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
		["trueAxes"] = true
	}
}

