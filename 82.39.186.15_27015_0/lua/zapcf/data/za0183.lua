-- oink.industries
-- lua source: lua/zapcf/data/za0183.lua
return {
	["key"] = "za0183",
	["pcf"] = "particles/zapcf_za0183_241611.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0183_241611_cmn_hit_medium__line",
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
		["ew0183_attack__Emitter1"] = {
			["system"] = "zapcf_za0183_241611_ew0183_attack__Emitter1",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		}
	},
	["tweaks"] = {
		["cmn_ready_foot_tp01_01__main"] = {
			["off"] = true
		},
		["cmn_ready_foot_tp01_01__uni"] = {
			["off"] = true
		},
		["cmn_warp_body__line_random"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 5
				},
				["ParticleScale"] = {
					["ScaleX"] = 1.1
				},
				["ShapeInfo"] = {
					["VolumeRadiusX"] = 0.8,
					["VolumeRadiusY"] = 0.6
				},
				["EmitterInfo"] = {
					["TransZ"] = 1.6
				}
			},
			["material"] = "zapcf/za0183/cmn_warp_body__line_random_241611"
		},
		["ew0183_warp_main__C_shockwave01"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["ParticleScale"] = {
					["ScaleX"] = 1.4,
					["ScaleY"] = 2.3,
					["ScaleZ"] = 1.4
				},
				["Emission"] = {
					["Start"] = 9,
					["Rate"] = 3
				},
				["ParticleData"] = {
					["Life"] = 27
				}
			},
			["material"] = "zapcf/za0183/ew0183_warp_main__c_shockwave01_241611"
		},
		["ew0183_warp_main__C_shockwave02"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["ParticleScale"] = {
					["ScaleX"] = 1.1,
					["ScaleY"] = 1.8,
					["ScaleZ"] = 1.1
				},
				["Emission"] = {
					["Rate"] = 2
				}
			},
			["material"] = "zapcf/za0183/ew0183_warp_main__c_shockwave02_241611"
		},
		["ew0183_warp_main__sand01"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["Emission"] = {
					["Start"] = 10,
					["Rate"] = 2
				}
			}
		},
		["ew0183_warp_main__sand02"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["Emission"] = {
					["Start"] = 10,
					["Rate"] = 2
				}
			}
		},
		["ew0183_warp_main__durt"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["Emission"] = {
					["Start"] = 9,
					["Rate"] = 2
				}
			}
		},
		["ew0183_warp_main__C_shock_main01"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["ParticleScale"] = {
					["ScaleX"] = 2,
					["ScaleY"] = 1,
					["ScaleZ"] = 2
				}
			}
		},
		["ew0183_warp_main__rock"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 9,
					["Rate"] = 4
				}
			},
			["material"] = "zapcf/za0183/ew0183_warp_main__rock_241611"
		},
		["ew0183_attack__Emitter1"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["EmitterInfo"] = {
					["RotateY"] = 3.14159,
					["RotateZ"] = 1.0472
				}
			}
		},
		["ew0183_attack__hando_Copy1"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.55,
					["ScaleY"] = 0.55
				},
				["EmitterInfo"] = {
					["RotateY"] = 3.14159,
					["RotateZ"] = 1.0472
				}
			},
			["material"] = "zapcf/za0183/ew0183_attack__hando_copy1_241611"
		},
		["ew0183_attack__spark"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				}
			}
		},
		["ew0183_attack__shock"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["Emission"] = {
					["Rate"] = 5
				}
			}
		},
		["ew0183_attack__shock_Copy3"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["Emission"] = {
					["Rate"] = 5
				}
			}
		},
		["ew0183_attack__hit"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				}
			}
		},
		["ew0183_warp_main__firesmoke_Copy1"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["Emission"] = {
					["Start"] = 12
				}
			},
			["material"] = "zapcf/za0183/ew0183_warp_main__firesmoke_copy1_241611"
		},
		["ew0183_warp_main__C_shock_main02"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 24
				}
			},
			["material"] = "zapcf/za0183/ew0183_warp_main__c_shock_main02_241611"
		},
		["ew0183_warp_main__foot_smoke03_Copy1"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 10
				}
			}
		},
		["ew0183_warp_main__foot_smoke04_Copy1"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 10
				}
			}
		},
		["cmn_warp_body__line_main"] = {

		},
		["cmn_warp_body__line_main_Copy1"] = {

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
			["material"] = "zapcf/za0183/cmn_hit_medium__back_241611"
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

