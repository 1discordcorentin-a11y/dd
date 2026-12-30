-- oink.industries
-- lua source: lua/zapcf/data/za0223.lua
return {
	["key"] = "za0223",
	["pcf"] = "particles/zapcf_za0223_461438.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0223_461438_cmn_hit_medium__line",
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
		["cmn_impact_tp01_00__grain"] = {
			["system"] = "zapcf_za0223_461438_cmn_impact_tp01_00__grain",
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
		["cmn_impact_tp01_00__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0223/cmn_impact_tp01_00__glow_461438",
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
		["cmn_ready_foot_tp01_01__uni"] = {
			["system"] = "zapcf_za0223_461438_cmn_ready_foot_tp01_01__uni",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0223_bullet__root"] = {
			["system"] = "zapcf_za0223_461438_ew0223_bullet__root",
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
		["ew0223_bullet__root_Copy1"] = {
			["system"] = "zapcf_za0223_461438_ew0223_bullet__root_Copy1",
			["follow"] = 0,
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
		["ew0223_bullet__hand"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.0055,
					["ScaleY"] = 0.0082
				}
			},
			["material"] = "zapcf/za0223/ew0223_bullet__hand_461438"
		},
		["ew0223_bullet__ring_Copy1"] = {
			["material"] = "zapcf/za0223/ew0223_bullet__ring_copy1_461438"
		},
		["ew0223_bullet__shock"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.15
				}
			},
			["opacity"] = 0.85,
			["strict"] = true
		},
		["ew0223_bullet__shock_glow"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.15
				}
			},
			["opacity"] = 0.85,
			["strict"] = true
		},
		["ew0223_bullet__spark"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 8
				}
			}
		},
		["cmn_impact_tp01_00__shock"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 3
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.4,
					["ScaleY"] = 0.7
				}
			},
			["strict"] = true
		},
		["cmn_impact_tp01_00__shock02"] = {
			["off"] = true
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
			["material"] = "zapcf/za0223/cmn_hit_medium__back_461438"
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
		["cmn_impact_tp01_00__grain"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 30
				}
			}
		},
		["cmn_impact_tp01_00__glow"] = {
			["opacity"] = 0.6
		}
	},
	["shots"] = {
		["trueAxes"] = true,
		["hitOnTarget"] = true,
		["center"] = {0, 0.2, 0.3}
	}
}

