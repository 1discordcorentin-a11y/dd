-- oink.industries
-- lua source: lua/zapcf/data/za0473.lua
return {
	["key"] = "za0473",
	["pcf"] = "particles/zapcf_za0473_431421.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0473_431421_cmn_hit_medium__line",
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
		["cmn_impact_tp13_00__shock"] = {
			["system"] = "zapcf_za0473_431421_cmn_impact_tp13_00__shock",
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
		["cmn_impact_tp13_00__shock02"] = {
			["system"] = "zapcf_za0473_431421_cmn_impact_tp13_00__shock02",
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
		["cmn_impact_tp13_00__grain"] = {
			["system"] = "zapcf_za0473_431421_cmn_impact_tp13_00__grain",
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
		["cmn_impact_tp13_00__glow"] = {
			["halo"] = {
				["lift"] = 0.5,
				["front"] = true,
				["material"] = "zapcf/za0473/cmn_impact_tp13_00__glow_431421",
				["birth"] = 0.0,
				["life"] = 30.0,
				["width"] = 3.8,
				["height"] = 3.8,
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
				["opacity"] = 0.6,
				["near"] = 5.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["cmn_ready_foot_tp13_01__uni"] = {
			["system"] = "zapcf_za0473_431421_cmn_ready_foot_tp13_01__uni",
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
		["cmn_ready_foot_tp13_01__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0473/cmn_ready_foot_tp13_01__light_431421",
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
				["opacity"] = 0.85,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 15,
			["scaleFade"] = false
		},
		["ew0473_bullet__oya"] = {
			["system"] = "zapcf_za0473_431421_ew0473_bullet__oya",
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
		["ew0473_charge__grain"] = {
			["system"] = "zapcf_za0473_431421_ew0473_charge__grain",
			["follow"] = 1,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		}
	},
	["tweaks"] = {
		["cmn_ready_foot_tp13_01__light"] = {
			["opacity"] = 0.85
		},
		["cmn_ready_foot_tp13_01__main"] = {
			["material"] = "zapcf/za0473/cmn_ready_foot_tp13_01__main_431421"
		},
		["ew0473_charge__stone"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1
				}
			}
		},
		["ew0473_bullet__rock"] = {
			["material"] = "zapcf/za0473/ew0473_bullet__rock_431421"
		},
		["ew0473_bullet__main"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.6,
					["ScaleY"] = 0.8
				}
			},
			["material"] = "zapcf/za0473/ew0473_bullet__main_431421"
		},
		["ew0473_bullet__ring_child"] = {
			["material"] = "zapcf/za0473/ew0473_bullet__ring_child_431421"
		},
		["ew0473_bullet__last_ring_light"] = {
			["material"] = "zapcf/za0473/ew0473_bullet__last_ring_light_431421"
		},
		["ew0473_bullet__spark"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1,
					["Duration"] = 2
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.12,
					["ScaleY"] = 0.12
				}
			}
		},
		["ew0473_bullet__tubu"] = {

		},
		["ew0473_bullet__shock"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.3,
					["ScaleY"] = 1.1
				}
			}
		},
		["cmn_impact_tp13_00__glow"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 3.8,
					["ScaleY"] = 3.8
				},
				["ParticleData"] = {
					["Life"] = 30
				}
			}
		},
		["cmn_impact_tp13_00__shock"] = {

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
			["material"] = "zapcf/za0473/cmn_hit_medium__back_431421"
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
		["cmn_impact_tp13_00__shock02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0
				}
			},
			["opacity"] = 0.45
		},
		["cmn_impact_tp13_00__grain"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 30
				}
			}
		}
	}
}

