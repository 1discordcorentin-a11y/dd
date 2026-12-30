-- oink.industries
-- lua source: lua/zapcf/data/za0583.lua
return {
	["key"] = "za0583",
	["pcf"] = "particles/zapcf_za0583_431481.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0583_431481_cmn_hit_medium__line",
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
		["cmn_ready_foot_tp17_01__uni_Copy1"] = {
			["system"] = "zapcf_za0583_431481_cmn_ready_foot_tp17_01__uni_Copy1",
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
		["ew0583_bullet_up__smoke_tex_last"] = {
			["system"] = "zapcf_za0583_431481_ew0583_bullet_up__smoke_tex_last",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 40,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0583_bullet_up__star_mi"] = {
			["system"] = "zapcf_za0583_431481_ew0583_bullet_up__star_mi",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 30,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0583_bullet_up__star_sen"] = {
			["system"] = "zapcf_za0583_431481_ew0583_bullet_up__star_sen",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 30,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		}
	},
	["tweaks"] = {
		["ew0583_warp_main__C_shockwave01"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["Emission"] = {
					["Rate"] = 3,
					["Start"] = 13
				}
			}
		},
		["ew0583_warp_main__C_shockwave02"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["Emission"] = {
					["Rate"] = 2
				}
			}
		},
		["ew0583_warp_main__sand01"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["Emission"] = {
					["Rate"] = 2,
					["Start"] = 15
				}
			}
		},
		["ew0583_warp_main__sand02"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["Emission"] = {
					["Rate"] = 2,
					["Start"] = 15
				}
			}
		},
		["ew0583_warp_main__durt"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["Emission"] = {
					["Rate"] = 2
				}
			}
		},
		["ew0583_warp_main__C_shock_main01"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["Emission"] = {
					["Rate"] = 3,
					["Start"] = 13
				}
			}
		},
		["ew0583_warp_body__line_random"] = {

		},
		["ew0583_warp_body__line_main"] = {

		},
		["ew0583_warp_body__line_main_Copy1"] = {

		},
		["ew0583_warp_main__rock"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 4
				}
			},
			["material"] = "zapcf/za0583/ew0583_warp_main__rock_431481"
		},
		["ew0583_warp_main__C_shock_main02"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 6
				},
				["ParticleScale"] = {
					["ScaleX"] = 2.6,
					["ScaleY"] = 2.6,
					["ScaleZ"] = 2.6
				},
				["EmitterInfo"] = {
					["TransY"] = 0.2
				},
				["ParticleData"] = {
					["Life"] = 22
				}
			},
			["material"] = "zapcf/za0583/ew0583_warp_main__c_shock_main02_431481"
		},
		["ew0583_warp_main__firesmoke_Copy1"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["Emission"] = {
					["Start"] = 18
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.55,
					["ScaleY"] = 0.85,
					["ScaleZ"] = 0.55
				},
				["EmitterInfo"] = {
					["TransY"] = 0.25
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
			["material"] = "zapcf/za0583/cmn_hit_medium__back_431481"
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
		["areaScale"] = 0.62
	}
}

