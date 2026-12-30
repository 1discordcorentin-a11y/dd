-- oink.industries
-- lua source: lua/zapcf/data/za0076.lua
return {
	["key"] = "za0076",
	["pcf"] = "particles/zapcf_za0076_431645.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0076_431645_cmn_hit_medium__line",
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
		["cmn_impact_tp11_01__shock"] = {
			["system"] = "zapcf_za0076_431645_cmn_impact_tp11_01__shock",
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
		["cmn_impact_tp11_01__grain_02"] = {
			["system"] = "zapcf_za0076_431645_cmn_impact_tp11_01__grain_02",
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
		["cmn_impact_tp11_01__leaf"] = {
			["system"] = "zapcf_za0076_431645_cmn_impact_tp11_01__leaf",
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
		["ew0076_charge__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0076/ew0076_charge__glow_431645",
				["birth"] = 0.0,
				["life"] = 0.0,
				["width"] = 10.0,
				["height"] = 10.0,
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
				["soft"] = 2.0,
				["opacity"] = 1.0,
				["near"] = 5.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = true
		},
		["ew0076_charge__charge"] = {
			["system"] = "zapcf_za0076_431645_ew0076_charge__charge",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0076_charge__tubu_kira"] = {
			["system"] = "zapcf_za0076_431645_ew0076_charge__tubu_kira",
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
		["ew0076_muzzle__yoko"] = {
			["halo"] = {
				["material"] = "zapcf/za0076/ew0076_muzzle__yoko_431645",
				["birth"] = 0.0,
				["life"] = 0.0,
				["width"] = 15.0,
				["height"] = 3.0,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 1.0,
						[3] = 1.0
					},
					[2] = {
						[1] = 0.68,
						[2] = 1.0,
						[3] = 1.0
					},
					[3] = {
						[1] = 1.0,
						[2] = 1.0,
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
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0076_muzzle__shock"] = {
			["system"] = "zapcf_za0076_431645_ew0076_muzzle__shock",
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
		["ew0076_muzzle__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0076/ew0076_muzzle__glow_431645",
				["birth"] = 0.0,
				["life"] = 0.0,
				["width"] = 5.2,
				["height"] = 5.2,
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
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0076_muzzle__glow_Copy1"] = {
			["halo"] = {
				["material"] = "zapcf/za0076/ew0076_muzzle__glow_copy1_431645",
				["birth"] = 0.0,
				["life"] = 10.0,
				["width"] = 8.0,
				["height"] = 8.0,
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
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0076_muzzle__glow_in_Copy1"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0076/ew0076_muzzle__glow_in_copy1_431645",
				["birth"] = 0.0,
				["life"] = 0.0,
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
						[2] = 1.0,
						[3] = 1.0
					}
				},
				["cols"] = 1,
				["rows"] = 1,
				["frames"] = 1,
				["soft"] = 0.0,
				["opacity"] = 0.45,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 15,
			["scaleFade"] = false
		},
		["ew0076_wind__smoke_00"] = {
			["system"] = "zapcf_za0076_431645_ew0076_wind__smoke_00",
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 1,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		}
	},
	["tweaks"] = {
		["ew0076_charge__aura03"] = {
			["opacity"] = 0.35
		},
		["ew0076_charge__niji"] = {
			["opacity"] = 0.7
		},
		["ew0076_charge__trail_01"] = {
			["material"] = "zapcf/za0076/ew0076_charge__trail_01_431645"
		},
		["ew0076_charge__core"] = {
			["opacity"] = 0.9
		},
		["ew0076_charge__charge"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 4.0
				}
			}
		},
		["ew0076_charge__tubu_kira"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 6.0
				}
			}
		},
		["ew0076_muzzle__glow"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 5.2,
					["ScaleY"] = 5.2
				},
				["ParticleData"] = {
					["Life"] = 66
				},
				["EmitterInfo"] = {
					["TransZ"] = 0.7
				}
			}
		},
		["ew0076_muzzle__shock"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 3.0
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.5,
					["ScaleY"] = 4.0
				}
			},
			["opacity"] = 0.75
		},
		["ew0076_muzzle__shock_02"] = {
			["off"] = true
		},
		["ew0076_muzzle__aura03"] = {
			["opacity"] = 0.35
		},
		["ew0076_muzzle__niji"] = {
			["opacity"] = 0.6
		},
		["ew0076_muzzle__wind2"] = {
			["opacity"] = 0.6
		},
		["ew0076_muzzle__wind"] = {
			["opacity"] = 0.6
		},
		["ew0076_wind__smoke_00"] = {
			["opacity"] = 0.2
		},
		["ew0076_muzzle__muzzle_01"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 6.2,
					["ScaleZ"] = 6.2
				}
			}
		},
		["ew0076_muzzle__muzzle_02"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 7.2,
					["ScaleZ"] = 7.2
				}
			}
		},
		["ew0076_beam__core"] = {
			["material"] = "zapcf/za0076/ew0076_beam__core_431645"
		},
		["ew0076_beam__core_add"] = {
			["material"] = "zapcf/za0076/ew0076_beam__core_add_431645"
		},
		["ew0076_muzzle__glow_in_Copy1"] = {
			["opacity"] = 0.45
		},
		["cmn_hit_medium__back"] = {
			["off"] = true
		},
		["cmn_hit_medium__front"] = {
			["off"] = true
		},
		["cmn_impact_tp11_01__wind_01"] = {
			["off"] = true
		},
		["cmn_impact_tp11_01__wind_02"] = {
			["off"] = true
		},
		["cmn_impact_tp11_01__hit_02"] = {
			["off"] = true
		},
		["cmn_impact_tp11_01__sen"] = {
			["off"] = true
		},
		["cmn_impact_tp11_01__grain_01"] = {
			["off"] = true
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
		["cmn_impact_tp11_01__grain_02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 5.0
				}
			},
			["opacity"] = 0.6
		}
	},
	["shots"] = {
		["hitOnTarget"] = true,
		["trueAxes"] = true
	}
}

