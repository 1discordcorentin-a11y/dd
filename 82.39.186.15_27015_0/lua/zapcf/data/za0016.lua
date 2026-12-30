-- oink.industries
-- lua source: lua/zapcf/data/za0016.lua
return {
	["key"] = "za0016",
	["pcf"] = "particles/zapcf_za0016_461702.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0016_461702_cmn_hit_medium__line",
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
		["cmn_impact_tp02_00__grain"] = {
			["system"] = "zapcf_za0016_461702_cmn_impact_tp02_00__grain",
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
		["cmn_impact_tp02_00__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0016/cmn_impact_tp02_00__glow_461702",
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
		["ew0016_bullet__smoke_remain"] = {
			["system"] = "zapcf_za0016_461702_ew0016_bullet__smoke_remain",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 0,
			["continuous"] = 1,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0016_bullet__smoke"] = {
			["system"] = "zapcf_za0016_461702_ew0016_bullet__smoke",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 0,
			["continuous"] = 1,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0016_bullet__grain_remain"] = {
			["system"] = "zapcf_za0016_461702_ew0016_bullet__grain_remain",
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
		["ew0016_bullet__burst_Copy1"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1
				},
				["ParticleScale"] = {
					["ScaleX"] = 1.68,
					["ScaleZ"] = 1.68
				}
			},
			["opacity"] = 0.55,
			["material"] = "zapcf/za0016/ew0016_bullet__burst_copy1_461702"
		},
		["ew0016_bullet__vortex_op"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.216,
					["ScaleY"] = 0.19,
					["ScaleZ"] = 0.216
				}
			},
			["opacity"] = 0.6,
			["material"] = "zapcf/za0016/ew0016_bullet__vortex_op_461702"
		},
		["ew0016_bullet__vortex_op_Copy2"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.264,
					["ScaleY"] = 0.19,
					["ScaleZ"] = 0.264
				}
			},
			["opacity"] = 0.6,
			["material"] = "zapcf/za0016/ew0016_bullet__vortex_op_copy2_461702"
		},
		["ew0016_bullet__grain_remain"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 4
				},
				["ParticleData"] = {
					["Life"] = 40
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.05,
					["ScaleY"] = 0.05
				}
			}
		},
		["cmn_impact_tp02_00__shock"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.16,
					["ScaleY"] = 0.25
				}
			},
			["opacity"] = 0.25,
			["strict"] = true,
			["material"] = "zapcf/za0016/cmn_impact_tp02_00__shock_461702"
		},
		["cmn_impact_tp02_00__shock02"] = {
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
			["material"] = "zapcf/za0016/cmn_hit_medium__back_461702"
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
		["cmn_impact_tp02_00__grain"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 30
				}
			}
		},
		["cmn_impact_tp02_00__glow"] = {
			["opacity"] = 0.6
		}
	},
	["shots"] = {
		["trueAxes"] = true,
		["hitOnTarget"] = true
	}
}

