-- oink.industries
-- lua source: lua/zapcf/data/za0523.lua
return {
	["key"] = "za0523",
	["pcf"] = "particles/zapcf_za0523_431152.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0523_431152_cmn_hit_medium__line",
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
		["cmn_impact_tp04_00__shock"] = {
			["system"] = "zapcf_za0523_431152_cmn_impact_tp04_00__shock",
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
		["cmn_impact_tp04_00__shock02"] = {
			["system"] = "zapcf_za0523_431152_cmn_impact_tp04_00__shock02",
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
		["cmn_impact_tp04_00__grain"] = {
			["system"] = "zapcf_za0523_431152_cmn_impact_tp04_00__grain",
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
		["cmn_impact_tp04_00__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0523/cmn_impact_tp04_00__glow_431152",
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
		["ew0523_bullet__shockwave01"] = {
			["system"] = "zapcf_za0523_431152_ew0523_bullet__shockwave01",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0523_bullet__smoke"] = {
			["system"] = "zapcf_za0523_431152_ew0523_bullet__smoke",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0523_bullet__shock_oneshot"] = {
			["system"] = "zapcf_za0523_431152_ew0523_bullet__shock_oneshot",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0523_bullet__dirt"] = {
			["system"] = "zapcf_za0523_431152_ew0523_bullet__dirt",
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
		["ew0523_bullet__tubu_s"] = {
			["system"] = "zapcf_za0523_431152_ew0523_bullet__tubu_s",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		}
	},
	["tweaks"] = {
		["ew0523_bullet__shadow"] = {
			["off"] = true
		},
		["ew0523_bullet__smoke"] = {
			["opacity"] = 0.55
		},
		["ew0523_bullet__tubu_s"] = {
			["material"] = "zapcf/za0523/ew0523_bullet__tubu_s_431152"
		},
		["ew0523_bullet__shockwave01"] = {
			["fields"] = {
				["Emission"] = {
					["Duration"] = 30
				},
				["ParticleScale"] = {
					["ScaleX"] = 1.9,
					["ScaleY"] = 2.0
				}
			}
		},
		["ew0523_bullet__shock_oneshot"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.4,
					["ScaleY"] = 1.7
				}
			}
		},
		["ew0523_bullet__ring_main_outside"] = {
			["fields"] = {
				["Emission"] = {
					["Duration"] = 26
				}
			}
		},
		["ew0523_bullet__ring_main_center"] = {
			["fields"] = {
				["Emission"] = {
					["Duration"] = 26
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
			["material"] = "zapcf/za0523/cmn_hit_medium__back_431152"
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
		["cmn_impact_tp04_00__shock"] = {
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
		["cmn_impact_tp04_00__shock02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0
				}
			},
			["opacity"] = 0.45
		},
		["cmn_impact_tp04_00__grain"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 30
				}
			}
		},
		["cmn_impact_tp04_00__glow"] = {
			["opacity"] = 0.6
		}
	}
}

