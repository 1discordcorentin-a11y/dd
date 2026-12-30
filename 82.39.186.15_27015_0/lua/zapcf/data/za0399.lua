-- oink.industries
-- lua source: lua/zapcf/data/za0399.lua
return {
	["key"] = "za0399",
	["pcf"] = "particles/zapcf_za0399_242646.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0399_242646_cmn_hit_medium__line",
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
		["cmn_impact_tp16_00__shock"] = {
			["system"] = "zapcf_za0399_242646_cmn_impact_tp16_00__shock",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 0,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["cmn_impact_tp16_00__shock02"] = {
			["system"] = "zapcf_za0399_242646_cmn_impact_tp16_00__shock02",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 0,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["cmn_impact_tp16_00__grain"] = {
			["system"] = "zapcf_za0399_242646_cmn_impact_tp16_00__grain",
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
		["cmn_impact_tp16_00__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0399/cmn_impact_tp16_00__glow_242646",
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
		["cmn_ready_foot_tp16_01__uni_Copy1"] = {
			["system"] = "zapcf_za0399_242646_cmn_ready_foot_tp16_01__uni_Copy1",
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
		["ew0399_bullet__glow_Copy1"] = {
			["system"] = "zapcf_za0399_242646_ew0399_bullet__glow_Copy1",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = true,
			["scaleFade"] = true,
			["camCp"] = false
		},
		["ew0399_bullet__glow"] = {
			["system"] = "zapcf_za0399_242646_ew0399_bullet__glow",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = true,
			["scaleFade"] = true,
			["camCp"] = false
		},
		["ew0399_bullet__center01"] = {
			["system"] = "zapcf_za0399_242646_ew0399_bullet__center01",
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 15,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = true,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0399_charge__spark_S_Copy1"] = {
			["system"] = "zapcf_za0399_242646_ew0399_charge__spark_S_Copy1",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 5,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0399_charge__glow"] = {
			["system"] = "zapcf_za0399_242646_ew0399_charge__glow",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0399_charge__glow_Copy1"] = {
			["system"] = "zapcf_za0399_242646_ew0399_charge__glow_Copy1",
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 15,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0399_muzzle__spark_S_Copy1"] = {
			["system"] = "zapcf_za0399_242646_ew0399_muzzle__spark_S_Copy1",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0399_muzzle__glow"] = {
			["system"] = "zapcf_za0399_242646_ew0399_muzzle__glow",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0399_muzzle__spark_once"] = {
			["system"] = "zapcf_za0399_242646_ew0399_muzzle__spark_once",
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
		["ew0399_muzzle__glow_Copy1"] = {
			["system"] = "zapcf_za0399_242646_ew0399_muzzle__glow_Copy1",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 15,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0399_muzzle__glow_Copy2"] = {
			["halo"] = {
				["material"] = "zapcf/za0399/ew0399_muzzle__glow_copy2_242646",
				["birth"] = 0.0,
				["life"] = 22.0,
				["width"] = 4.2,
				["height"] = 4.2,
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
				["soft"] = 0.3,
				["opacity"] = 1.0,
				["near"] = 2.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 15,
			["scaleFade"] = false
		},
		["ew0399_muzzle__thunder"] = {
			["system"] = "zapcf_za0399_242646_ew0399_muzzle__thunder",
			["follow"] = 2,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		}
	},
	["tweaks"] = {
		["cmn_hit_medium__back"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 4
				},
				["ParticleData"] = {
					["Life"] = 14
				},
				["ParticleScale"] = {
					["ScaleX"] = 1.4,
					["ScaleY"] = 1.4,
					["ScaleZ"] = 1.4
				}
			},
			["material"] = "zapcf/za0399/cmn_hit_medium__back_242646"
		},
		["cmn_hit_medium__front"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 4
				},
				["ParticleData"] = {
					["Life"] = 14
				},
				["ParticleScale"] = {
					["ScaleX"] = 1.3,
					["ScaleY"] = 1.3,
					["ScaleZ"] = 1.3
				}
			}
		},
		["cmn_hit_medium__line"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 5,
					["Rate"] = 9.0
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.06
				}
			}
		},
		["ew0399_charge__spark_S_Copy1"] = {

		},
		["ew0399_muzzle__spark_S_Copy1"] = {

		},
		["ew0399_muzzle__spark_once"] = {

		},
		["cmn_ready_foot_tp16_01__uni_Copy1"] = {

		},
		["ew0399_muzzle__glow_Copy2"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 22
				},
				["ParticleScale"] = {
					["ScaleX"] = 4.2,
					["ScaleY"] = 4.2,
					["ScaleZ"] = 4.2
				}
			}
		},
		["cmn_impact_tp16_00__shock"] = {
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
		["cmn_impact_tp16_00__shock02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0
				}
			},
			["opacity"] = 0.45
		},
		["cmn_impact_tp16_00__grain"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 30
				}
			}
		},
		["cmn_impact_tp16_00__glow"] = {
			["opacity"] = 0.6
		}
	}
}

