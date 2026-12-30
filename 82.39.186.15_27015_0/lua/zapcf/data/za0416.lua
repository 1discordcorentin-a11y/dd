-- oink.industries
-- lua source: lua/zapcf/data/za0416.lua
return {
	["key"] = "za0416",
	["pcf"] = "particles/zapcf_za0416_431798.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0416_431798_cmn_hit_medium__line",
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
		["ew0416_bullet__grain_nokosi"] = {
			["system"] = "zapcf_za0416_431798_ew0416_bullet__grain_nokosi",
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
		["ew0416_bullet__fire"] = {
			["system"] = "zapcf_za0416_431798_ew0416_bullet__fire",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 30,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0416_bullet__base"] = {
			["system"] = "zapcf_za0416_431798_ew0416_bullet__base",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 40,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0416_bullet__glow"] = {
			["system"] = "zapcf_za0416_431798_ew0416_bullet__glow",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 40,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0416_bullet__belt"] = {
			["system"] = "zapcf_za0416_431798_ew0416_bullet__belt",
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
		["ew0416_bullet__tubu"] = {
			["system"] = "zapcf_za0416_431798_ew0416_bullet__tubu",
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
		["ew0416_bullet__flash"] = {
			["halo"] = {
				["front"] = true,
				["material"] = "zapcf/za0416/ew0416_bullet__flash_431798",
				["birth"] = 0.0,
				["life"] = 24.0,
				["width"] = 6.0,
				["height"] = 6.0,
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
				["soft"] = 0.25,
				["opacity"] = 1.0,
				["near"] = 10.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 0,
			["scaleFade"] = false
		}
	},
	["tweaks"] = {
		["cmn_warp_main__C_shockwave01"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["Emission"] = {
					["Rate"] = 3,
					["Start"] = 3
				}
			}
		},
		["cmn_warp_main__C_shockwave02"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["Emission"] = {
					["Rate"] = 2
				}
			}
		},
		["cmn_warp_main__sand01"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["Emission"] = {
					["Rate"] = 2
				}
			}
		},
		["cmn_warp_main__sand02"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["Emission"] = {
					["Rate"] = 2
				}
			}
		},
		["cmn_warp_main__durt"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["Emission"] = {
					["Rate"] = 2
				}
			}
		},
		["cmn_warp_main__C_shock_main01"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["Emission"] = {
					["Rate"] = 3,
					["Start"] = 3
				}
			}
		},
		["cmn_warp_body__line_random"] = {

		},
		["cmn_warp_body__line_main"] = {

		},
		["cmn_warp_body__line_main_Copy1"] = {

		},
		["cmn_warp_main__rock"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 4
				}
			},
			["material"] = "zapcf/za0416/cmn_warp_main__rock_431798"
		},
		["cmn_warp_main__C_shock_main02"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 0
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
			["material"] = "zapcf/za0416/cmn_warp_main__c_shock_main02_431798"
		},
		["cmn_warp_main__firesmoke_Copy1"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["Emission"] = {
					["Start"] = 8
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.45,
					["ScaleY"] = 0.62,
					["ScaleZ"] = 0.45
				},
				["EmitterInfo"] = {
					["TransY"] = 0.25
				}
			}
		},
		["ew0416_bullet__glow"] = {
			["fields"] = {
				["EmitterStatic"] = {
					["RotateInitRandX"] = 0.0,
					["RotateInitRandZ"] = 0.0
				}
			}
		},
		["ew0416_bullet__flash"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 6,
					["ScaleY"] = 6
				},
				["ParticleData"] = {
					["Life"] = 24
				}
			}
		},
		["ew0416_bullet__tubu"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 9
				}
			},
			["material"] = "zapcf/za0416/ew0416_bullet__tubu_431798"
		},
		["ew0416_bullet__grain_nokosi"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 5
				}
			},
			["material"] = "zapcf/za0416/ew0416_bullet__grain_nokosi_431798"
		},
		["ew0416_bullet__smoke_mesh_Copy1"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.34,
					["ScaleY"] = 0.45,
					["ScaleZ"] = 0.34
				}
			}
		},
		["ew0416_bullet__base"] = {
			["fields"] = {
				["EmitterStatic"] = {
					["RotateInitRandX"] = 0.0,
					["RotateInitRandZ"] = 0.0
				}
			}
		},
		["ew0416_bullet__smoke_tex"] = {
			["off"] = true
		},
		["ew0416_bullet__fire"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.7,
					["ScaleY"] = 3.0,
					["ScaleZ"] = 1.7
				},
				["EmitterInfo"] = {
					["TransY"] = -0.35
				}
			}
		},
		["ew0416_bullet__belt"] = {
			["opacity"] = 0.35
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
			["material"] = "zapcf/za0416/cmn_hit_medium__back_431798"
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
		["areaScale"] = 0.85
	}
}

