-- oink.industries
-- lua source: lua/zapcf/data/za0033.lua
return {
	["key"] = "za0033",
	["pcf"] = "particles/zapcf_za0033_243350.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0033_243350_cmn_hit_medium__line",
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
		["cmn_impact_tp00_00__shock"] = {
			["system"] = "zapcf_za0033_243350_cmn_impact_tp00_00__shock",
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
		["cmn_impact_tp00_00__shock02"] = {
			["system"] = "zapcf_za0033_243350_cmn_impact_tp00_00__shock02",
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
			["system"] = "zapcf_za0033_243350_cmn_impact_tp00_00__grain",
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
				["lift"] = 0.8,
				["front"] = true,
				["material"] = "zapcf/za0033/cmn_impact_tp00_00__glow_243350",
				["birth"] = 7.0,
				["life"] = 13.0,
				["width"] = 2.2,
				["height"] = 2.2,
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
				["soft"] = 0.15,
				["opacity"] = 0.6,
				["near"] = 5.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0033_bullet__sen"] = {
			["system"] = "zapcf_za0033_243350_ew0033_bullet__sen",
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
		["ew0033_bullet__sen_black"] = {
			["system"] = "zapcf_za0033_243350_ew0033_bullet__sen_black",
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
		["ew0033_bullet__wind_shock"] = {
			["system"] = "zapcf_za0033_243350_ew0033_bullet__wind_shock",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0033_bullet__spark_direct"] = {
			["system"] = "zapcf_za0033_243350_ew0033_bullet__spark_direct",
			["follow"] = 1,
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
					["Start"] = 7
				},
				["ParticleData"] = {
					["Life"] = 16
				},
				["ParticleScale"] = {
					["ScaleX"] = 1.5,
					["ScaleY"] = 1.5,
					["ScaleZ"] = 1.5
				}
			},
			["material"] = "zapcf/za0033/cmn_hit_medium__back_243350"
		},
		["cmn_hit_medium__front"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 7
				},
				["ParticleData"] = {
					["Life"] = 16
				},
				["ParticleScale"] = {
					["ScaleX"] = 1.4,
					["ScaleY"] = 1.4,
					["ScaleZ"] = 1.4
				}
			}
		},
		["cmn_hit_medium__line"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 10,
					["Rate"] = 9.0
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.06
				}
			}
		},
		["cmn_impact_tp00_00__glow"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 7
				},
				["ParticleData"] = {
					["Life"] = 13
				},
				["ParticleScale"] = {
					["ScaleX"] = 2.2,
					["ScaleY"] = 2.2,
					["ScaleZ"] = 2.2
				}
			}
		},
		["cmn_impact_tp00_00__shock"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 2.0
				},
				["ShapeInfo"] = {
					["VolumeSurfacePosRand"] = 0.14
				},
				["ParticleVelocity"] = {
					["VelRandom"] = 15.0,
					["XZDiffusion"] = 0.1
				},
				["ParticleData"] = {
					["Life"] = 12,
					["LifeRandom"] = 15
				}
			}
		},
		["cmn_impact_tp00_00__shock02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0
				}
			},
			["opacity"] = 0.45
		},
		["cmn_impact_tp00_00__grain"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 30
				}
			}
		},
		["ew0033_bullet__sen"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 3.0
				}
			}
		},
		["ew0033_bullet__sen_black"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0
				}
			}
		},
		["ew0033_bullet__wind_shock"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0
				}
			},
			["opacity"] = 0.5
		}
	},
	["shots"] = {
		["impactRotX"] = 3.14159
	}
}

