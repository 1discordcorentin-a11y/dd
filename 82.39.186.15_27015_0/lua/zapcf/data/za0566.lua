-- oink.industries
-- lua source: lua/zapcf/data/za0566.lua
return {
	["key"] = "za0566",
	["pcf"] = "particles/zapcf_za0566_238716.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0566_238716_cmn_hit_medium__line",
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
		["cmn_ready_foot_tp07_01__uni"] = {
			["system"] = "zapcf_za0566_238716_cmn_ready_foot_tp07_01__uni",
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0566_deru__glow"] = {
			["system"] = "zapcf_za0566_238716_ew0566_deru__glow",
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
		["ew0566_deru__fire_spark"] = {
			["system"] = "zapcf_za0566_238716_ew0566_deru__fire_spark",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 20,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0566_deru__fire_spark_Copy1"] = {
			["system"] = "zapcf_za0566_238716_ew0566_deru__fire_spark_Copy1",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 20,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0566_moguru__glow"] = {
			["system"] = "zapcf_za0566_238716_ew0566_moguru__glow",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = true,
			["camCp"] = false
		},
		["ew0566_moguru__fire_spark"] = {
			["system"] = "zapcf_za0566_238716_ew0566_moguru__fire_spark",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 20,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		}
	},
	["tweaks"] = {
		["ew0566_deru__JustOne"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 72
				},
				["EmitterInfo"] = {
					["TransY"] = 0.06
				}
			}
		},
		["ew0566_deru__JustOne_Copy1"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 72
				},
				["EmitterInfo"] = {
					["TransY"] = 0.06
				}
			}
		},
		["ew0566_deru__shock_burst_Copy1"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 22,
					["Rate"] = 2
				},
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				}
			},
			["material"] = "zapcf/za0566/ew0566_deru__shock_burst_copy1_238716"
		},
		["ew0566_deru__shock_burst_Copy1_Copy2"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 22,
					["Rate"] = 2
				},
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				}
			},
			["material"] = "zapcf/za0566/ew0566_deru__shock_burst_copy1_copy2_238716"
		},
		["ew0566_deru__shock_burst_Copy1_Copy1"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 22,
					["Rate"] = 2
				},
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				}
			},
			["material"] = "zapcf/za0566/ew0566_deru__shock_burst_copy1_copy1_238716"
		},
		["ew0566_deru__wind_Copy2_Copy1_Copy1_Copy1_Copy1"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 18
				}
			}
		},
		["ew0566_deru__glow"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 18
				}
			}
		},
		["ew0566_deru__glow_Copy1"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 18
				},
				["ParticleData"] = {
					["BillboardType"] = 3
				},
				["EmitterInfo"] = {
					["TransY"] = 0.04
				},
				["ParticleScale"] = {
					["ScaleX"] = 7,
					["ScaleY"] = 7,
					["ScaleZ"] = 7
				}
			}
		},
		["ew0566_deru__fire_spark"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 24
				}
			}
		},
		["ew0566_deru__fire_spark_Copy1"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 24
				}
			}
		},
		["ew0566_moguru__JustOne"] = {
			["fields"] = {
				["EmitterInfo"] = {
					["TransY"] = 0.06
				}
			}
		},
		["ew0566_moguru__JustOne_Copy1"] = {
			["fields"] = {
				["EmitterInfo"] = {
					["TransY"] = 0.06
				}
			}
		},
		["ew0566_moguru__shock_burst_Copy1"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["Emission"] = {
					["Rate"] = 2
				}
			},
			["material"] = "zapcf/za0566/ew0566_moguru__shock_burst_copy1_238716"
		},
		["ew0566_moguru__shock_burst_Copy1_Copy2"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["Emission"] = {
					["Rate"] = 2
				}
			},
			["material"] = "zapcf/za0566/ew0566_moguru__shock_burst_copy1_copy2_238716"
		},
		["ew0566_moguru__line_random"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["ParticleData"] = {
					["Life"] = 20
				},
				["ParticleScale"] = {
					["ScaleX"] = 1.1
				},
				["Emission"] = {
					["Start"] = 24
				}
			},
			["material"] = "zapcf/za0566/ew0566_moguru__line_random_238716"
		},
		["ew0566_moguru__line_random_Copy1"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["ParticleData"] = {
					["Life"] = 22
				},
				["ParticleScale"] = {
					["ScaleX"] = 1.6
				},
				["Emission"] = {
					["Start"] = 26
				}
			},
			["material"] = "zapcf/za0566/ew0566_moguru__line_random_copy1_238716"
		},
		["ew0566_moguru__glow_Copy1"] = {
			["fields"] = {
				["ParticleData"] = {
					["BillboardType"] = 3
				},
				["EmitterInfo"] = {
					["TransY"] = 0.05,
					["TransZ"] = -2.6
				},
				["ParticleScale"] = {
					["ScaleX"] = 9.5,
					["ScaleY"] = 9.5,
					["ScaleZ"] = 9.5
				},
				["Emission"] = {
					["Rate"] = 2
				}
			},
			["material"] = "zapcf/za0566/ew0566_moguru__glow_copy1_238716"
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
			["material"] = "zapcf/za0566/cmn_hit_medium__back_238716"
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
	}
}

