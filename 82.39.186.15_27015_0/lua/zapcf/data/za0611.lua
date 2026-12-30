-- oink.industries
-- lua source: lua/zapcf/data/za0611.lua
return {
	["key"] = "za0611",
	["pcf"] = "particles/zapcf_za0611_461831.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0611_461831_cmn_hit_medium__line",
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
		["cmn_impact_tp06_00__shock"] = {
			["system"] = "zapcf_za0611_461831_cmn_impact_tp06_00__shock",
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
		["cmn_impact_tp06_00__shock02"] = {
			["system"] = "zapcf_za0611_461831_cmn_impact_tp06_00__shock02",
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
		["cmn_impact_tp06_00__grain"] = {
			["system"] = "zapcf_za0611_461831_cmn_impact_tp06_00__grain",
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
		["cmn_impact_tp06_00__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0611/cmn_impact_tp06_00__glow_461831",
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
				["soft"] = 0.4,
				["opacity"] = 0.6,
				["near"] = 5.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["cmn_ready_foot_tp06_01__uni_Copy1"] = {
			["system"] = "zapcf_za0611_461831_cmn_ready_foot_tp06_01__uni_Copy1",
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
		["ew0611_hit__flash"] = {
			["halo"] = {
				["material"] = "zapcf/za0611/ew0611_hit__flash_461831",
				["birth"] = 0.0,
				["life"] = 70.0,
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
				["soft"] = 0.4,
				["opacity"] = 1.0,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0611_hit__par_light_out"] = {
			["system"] = "zapcf_za0611_461831_ew0611_hit__par_light_out",
			["follow"] = 2,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0611_hit__par_light_in"] = {
			["system"] = "zapcf_za0611_461831_ew0611_hit__par_light_in",
			["follow"] = 2,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0611_hit__par_light_in_green"] = {
			["system"] = "zapcf_za0611_461831_ew0611_hit__par_light_in_green",
			["follow"] = 2,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0611_hit__par_darkgreen"] = {
			["system"] = "zapcf_za0611_461831_ew0611_hit__par_darkgreen",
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
					["Start"] = 3
				},
				["ParticleData"] = {
					["Life"] = 9
				},
				["ParticleScale"] = {
					["ScaleX"] = 1.1,
					["ScaleY"] = 1.1,
					["ScaleZ"] = 1.1
				}
			},
			["material"] = "zapcf/za0611/cmn_hit_medium__back_461831"
		},
		["cmn_hit_medium__front"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 3
				},
				["ParticleData"] = {
					["Life"] = 9
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.9,
					["ScaleY"] = 0.9,
					["ScaleZ"] = 0.9
				}
			},
			["material"] = "zapcf/za0611/cmn_hit_medium__front_461831"
		},
		["cmn_ready_foot_tp06_01__main"] = {
			["fields"] = {
				["Emission"] = {
					["Interval"] = 9
				}
			},
			["material"] = "zapcf/za0611/cmn_ready_foot_tp06_01__main_461831"
		},
		["cmn_impact_tp06_00__glow"] = {

		},
		["cmn_impact_tp06_00__grain"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 8
				}
			},
			["material"] = "zapcf/za0611/cmn_impact_tp06_00__grain_461831"
		},
		["cmn_impact_tp06_00__shock"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1
				},
				["ParticleData"] = {
					["Life"] = 11
				},
				["ParticleVelocity"] = {
					["DesignatedDirScale"] = 0.06,
					["XZDiffusion"] = 0.03
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.3,
					["ScaleY"] = 0.72
				}
			}
		},
		["cmn_impact_tp06_00__shock02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1
				},
				["ParticleData"] = {
					["Life"] = 11
				},
				["ParticleVelocity"] = {
					["DesignatedDirScale"] = 0.06,
					["XZDiffusion"] = 0.03
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.16,
					["ScaleY"] = 0.76
				}
			}
		},
		["ew0611_hit__flash"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 4.5,
					["ScaleY"] = 4.5
				}
			}
		},
		["ew0611_hit__par_light_out"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 16,
					["Start"] = 5
				},
				["ParticleData"] = {
					["BillboardType"] = 5
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.035,
					["ScaleY"] = 0.55
				},
				["EmitterStatic"] = {
					["AirRes"] = 0.97
				},
				["ParticleVelocity"] = {
					["AllDirection"] = 0.04
				}
			},
			["material"] = "zapcf/za0611/ew0611_hit__par_light_out_461831"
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
		["impactRotX"] = -1.5708
	}
}

