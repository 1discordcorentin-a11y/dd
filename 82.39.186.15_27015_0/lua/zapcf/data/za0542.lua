-- oink.industries
-- lua source: lua/zapcf/data/za0542.lua
return {
	["key"] = "za0542",
	["pcf"] = "particles/zapcf_za0542_238672.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0542_238672_cmn_hit_medium__line",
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
		["cmn_impact_tp02_00__shock"] = {
			["system"] = "zapcf_za0542_238672_cmn_impact_tp02_00__shock",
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
		["cmn_impact_tp02_00__shock02"] = {
			["system"] = "zapcf_za0542_238672_cmn_impact_tp02_00__shock02",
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
		["cmn_impact_tp02_00__grain"] = {
			["system"] = "zapcf_za0542_238672_cmn_impact_tp02_00__grain",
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
				["material"] = "zapcf/za0542/cmn_impact_tp02_00__glow_238672",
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
		["ew0542_bullet__oya"] = {
			["system"] = "zapcf_za0542_238672_ew0542_bullet__oya",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0542_bullet__rock01_Copy2"] = {
			["system"] = "zapcf_za0542_238672_ew0542_bullet__rock01_Copy2",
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
		["ew0542_bullet__rock01"] = {
			["system"] = "zapcf_za0542_238672_ew0542_bullet__rock01",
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
		["ew0542_bullet__rock01_Copy1"] = {
			["system"] = "zapcf_za0542_238672_ew0542_bullet__rock01_Copy1",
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
		["ew0542_charge__core_Copy1"] = {
			["system"] = "zapcf_za0542_238672_ew0542_charge__core_Copy1",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0542_charge__core"] = {
			["system"] = "zapcf_za0542_238672_ew0542_charge__core",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0542_charge__tubu01"] = {
			["system"] = "zapcf_za0542_238672_ew0542_charge__tubu01",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0542_charge__tubu01_Copy1"] = {
			["system"] = "zapcf_za0542_238672_ew0542_charge__tubu01_Copy1",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0542_charge__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0542/ew0542_charge__glow_238672",
				["birth"] = 0.0,
				["life"] = 75.0,
				["width"] = 3.0,
				["height"] = 3.0,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 0.0,
						[3] = 0.0
					},
					[2] = {
						[1] = 0.21,
						[2] = 0.2544,
						[3] = 0.2544
					},
					[3] = {
						[1] = 0.46,
						[2] = 0.57613,
						[3] = 0.57613
					},
					[4] = {
						[1] = 0.6,
						[2] = 1.00636,
						[3] = 1.00636
					},
					[5] = {
						[1] = 0.65,
						[2] = 1.00636,
						[3] = 1.00636
					},
					[6] = {
						[1] = 0.74,
						[2] = 0.1,
						[3] = 0.1
					},
					[7] = {
						[1] = 1.0,
						[2] = 0.0,
						[3] = 0.0
					}
				},
				["cols"] = 8,
				["rows"] = 4,
				["frames"] = 32,
				["soft"] = 0.25,
				["opacity"] = 1.0,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0542_sign__rock01_Copy1"] = {
			["system"] = "zapcf_za0542_238672_ew0542_sign__rock01_Copy1",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		}
	},
	["tweaks"] = {
		["ew0542_bullet__FB_omote"] = {
			["material"] = "zapcf/za0542/ew0542_bullet__fb_omote_238672"
		},
		["ew0542_bullet__FB_ura"] = {
			["material"] = "zapcf/za0542/ew0542_bullet__fb_ura_238672"
		},
		["ew0542_bullet__burst"] = {
			["material"] = "zapcf/za0542/ew0542_bullet__burst_238672"
		},
		["ew0542_bullet__wind_mini_01"] = {
			["material"] = "zapcf/za0542/ew0542_bullet__wind_mini_01_238672"
		},
		["ew0542_bullet__wind_mini_02"] = {
			["material"] = "zapcf/za0542/ew0542_bullet__wind_mini_02_238672"
		},
		["ew0542_charge__vortex01"] = {
			["material"] = "zapcf/za0542/ew0542_charge__vortex01_238672"
		},
		["ew0542_charge__Emitter1"] = {
			["material"] = "zapcf/za0542/ew0542_charge__emitter1_238672"
		},
		["ew0542_bullet__child_wind_bk"] = {
			["fields"] = {
				["Emission"] = {
					["Interval"] = 13
				}
			},
			["material"] = "zapcf/za0542/ew0542_bullet__child_wind_bk_238672"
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
			["material"] = "zapcf/za0542/cmn_hit_medium__back_238672"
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
		["cmn_impact_tp02_00__shock"] = {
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
		["cmn_impact_tp02_00__shock02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0
				}
			},
			["opacity"] = 0.45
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
		["areaScale"] = 1.65
	}
}

