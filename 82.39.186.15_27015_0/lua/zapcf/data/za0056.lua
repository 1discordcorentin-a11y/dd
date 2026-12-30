-- oink.industries
-- lua source: lua/zapcf/data/za0056.lua
return {
	["key"] = "za0056",
	["pcf"] = "particles/zapcf_za0056_430617.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0056_430617_cmn_hit_medium__line",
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
		["cmn_ready_foot_tp10_01__uni"] = {
			["system"] = "zapcf_za0056_430617_cmn_ready_foot_tp10_01__uni",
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
		["cmn_ready_foot_tp10_01__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0056/cmn_ready_foot_tp10_01__light_430617",
				["birth"] = 0.0,
				["life"] = 0.0,
				["width"] = 3.0,
				["height"] = 3.0,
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
				["opacity"] = 0.5,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 15,
			["scaleFade"] = false
		},
		["ew0056_charge__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0056/ew0056_charge__glow_430617",
				["birth"] = 0.0,
				["life"] = 38.0,
				["width"] = 2.7,
				["height"] = 2.7,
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
				["soft"] = 2.0,
				["opacity"] = 1.0,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = true
		},
		["ew0056_charge__charge_2"] = {
			["system"] = "zapcf_za0056_430617_ew0056_charge__charge_2",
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
		["ew0056_charge__charge_4"] = {
			["system"] = "zapcf_za0056_430617_ew0056_charge__charge_4",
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
		["ew0056_charge__charge_w2"] = {
			["system"] = "zapcf_za0056_430617_ew0056_charge__charge_w2",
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
		["ew0056_charge__charge_3"] = {
			["system"] = "zapcf_za0056_430617_ew0056_charge__charge_3",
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
		["ew0056_impact__glow"] = {
			["halo"] = {
				["front"] = true,
				["material"] = "zapcf/za0056/ew0056_impact__glow_430617",
				["birth"] = 0.0,
				["life"] = 20.0,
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
				["soft"] = 1.0,
				["opacity"] = 1.0,
				["near"] = 5.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0056_impact__shock01"] = {
			["system"] = "zapcf_za0056_430617_ew0056_impact__shock01",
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
		["ew0056_impact__dust"] = {
			["system"] = "zapcf_za0056_430617_ew0056_impact__dust",
			["follow"] = 1,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0056_impact__splash_s"] = {
			["system"] = "zapcf_za0056_430617_ew0056_impact__splash_s",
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
		["ew0056_impact__splash_s2"] = {
			["system"] = "zapcf_za0056_430617_ew0056_impact__splash_s2",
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
		["ew0056_impact_hit__shock"] = {
			["system"] = "zapcf_za0056_430617_ew0056_impact_hit__shock",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 0,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0056_impact_hit__rock"] = {
			["system"] = "zapcf_za0056_430617_ew0056_impact_hit__rock",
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
		["ew0056_impact_hit__grain"] = {
			["rays"] = {
				["material"] = "zapcf/za0056/ew0056_impact_hit__grain_430617",
				["birth"] = 4.0,
				["dirs"] = {
					[1] = {
						[1] = -4.41570656170153e-08,
						[2] = -0.25,
						[3] = -0.2874999999999966
					},
					[2] = {
						[1] = -0.059774651422757744,
						[2] = -0.25,
						[3] = -0.2812174266422474
					},
					[3] = {
						[1] = -0.11693681984518003,
						[2] = -0.25,
						[3] = -0.262644303506655
					},
					[4] = {
						[1] = -0.16898828861313792,
						[2] = -0.25,
						[3] = -0.2325923651188981
					},
					[5] = {
						[1] = -0.21365415899243517,
						[2] = -0.25,
						[3] = -0.19237502526376765
					},
					[6] = {
						[1] = -0.24898231830704667,
						[2] = -0.25,
						[3] = -0.14374997450590557
					},
					[7] = {
						[1] = -0.2734287566220257,
						[2] = -0.25,
						[3] = -0.08884236068527805
					},
					[8] = {
						[1] = -0.28592504738006846,
						[2] = -0.25,
						[3] = -0.03005190976802706
					},
					[9] = {
						[1] = -0.28592504276439845,
						[2] = -0.25,
						[3] = 0.03005195368319561
					},
					[10] = {
						[1] = -0.2734287429767427,
						[2] = -0.25,
						[3] = 0.08884240268114318
					},
					[11] = {
						[1] = -0.2489822962285149,
						[2] = -0.25,
						[3] = 0.14375001274704663
					},
					[12] = {
						[1] = -0.21365412944559226,
						[2] = -0.25,
						[3] = 0.19237505807886354
					},
					[13] = {
						[1] = -0.16898825288932273,
						[2] = -0.25,
						[3] = 0.2325923910737716
					},
					[14] = {
						[1] = -0.11693677950569431,
						[2] = -0.25,
						[3] = 0.26264432146695393
					},
					[15] = {
						[1] = -0.05977460823063069,
						[2] = -0.25,
						[3] = 0.28121743582302045
					},
					[16] = {
						[1] = 0.0,
						[2] = -0.25,
						[3] = 0.28750000000000003
					},
					[17] = {
						[1] = 0.05977460823063056,
						[2] = -0.25,
						[3] = 0.2812174358230205
					},
					[18] = {
						[1] = 0.1169367795056942,
						[2] = -0.25,
						[3] = 0.262644321466954
					},
					[19] = {
						[1] = 0.1689882528893226,
						[2] = -0.25,
						[3] = 0.23259239107377172
					},
					[20] = {
						[1] = 0.21365412944559214,
						[2] = -0.25,
						[3] = 0.1923750580788636
					},
					[21] = {
						[1] = 0.2489822962285148,
						[2] = -0.25,
						[3] = 0.14375001274704682
					},
					[22] = {
						[1] = 0.27342874297674263,
						[2] = -0.25,
						[3] = 0.08884240268114331
					},
					[23] = {
						[1] = 0.2859250427643984,
						[2] = -0.25,
						[3] = 0.030051953683195673
					},
					[24] = {
						[1] = 0.28592504738006846,
						[2] = -0.25,
						[3] = -0.03005190976802706
					},
					[25] = {
						[1] = 0.27342875662202576,
						[2] = -0.25,
						[3] = -0.08884236068527786
					},
					[26] = {
						[1] = 0.24898231830704676,
						[2] = -0.25,
						[3] = -0.14374997450590546
					},
					[27] = {
						[1] = 0.21365415899243517,
						[2] = -0.25,
						[3] = -0.19237502526376765
					},
					[28] = {
						[1] = 0.16898828861313814,
						[2] = -0.25,
						[3] = -0.23259236511889797
					},
					[29] = {
						[1] = 0.11693681984518013,
						[2] = -0.25,
						[3] = -0.26264430350665496
					},
					[30] = {
						[1] = 0.05977465142275787,
						[2] = -0.25,
						[3] = -0.2812174266422474
					}
				},
				["gravity"] = {
					[1] = 0.0,
					[2] = -0.0005,
					[3] = 0.0005
				},
				["air"] = 0.9,
				["life"] = 45.0,
				["width"] = 0.05,
				["ages"] = 16,
				["patterns"] = 8,
				["far"] = 0.0
			},
			["fadeEmit"] = 1
		},
		["ew0056_impact_hit__splash_01"] = {
			["system"] = "zapcf_za0056_430617_ew0056_impact_hit__splash_01",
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
		["ew0056_impact_hit__splash_02"] = {
			["system"] = "zapcf_za0056_430617_ew0056_impact_hit__splash_02",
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
		["ew0056_impact_hit__dust"] = {
			["system"] = "zapcf_za0056_430617_ew0056_impact_hit__dust",
			["follow"] = 1,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0056_muzzle__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0056/ew0056_muzzle__glow_430617",
				["birth"] = 0.0,
				["life"] = 0.0,
				["width"] = 3.3,
				["height"] = 3.3,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 1.0,
						[3] = 1.0
					}
				},
				["cols"] = 8,
				["rows"] = 4,
				["frames"] = 32,
				["soft"] = 1.0,
				["opacity"] = 1.0,
				["near"] = 3.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 0,
			["fadeTime"] = 20,
			["scaleFade"] = false
		},
		["ew0056_muzzle__fire_masked"] = {
			["system"] = "zapcf_za0056_430617_ew0056_muzzle__fire_masked",
			["follow"] = 2,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 0,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0056_muzzle__splash"] = {
			["system"] = "zapcf_za0056_430617_ew0056_muzzle__splash",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0056_muzzle__splash_wind"] = {
			["system"] = "zapcf_za0056_430617_ew0056_muzzle__splash_wind",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 0,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0056_wind__smoke_00"] = {
			["system"] = "zapcf_za0056_430617_ew0056_wind__smoke_00",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 0,
			["continuous"] = 1,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		}
	},
	["tweaks"] = {
		["ew0056_charge__trail_n_4"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				}
			},
			["material"] = "zapcf/za0056/ew0056_charge__trail_n_4_430617"
		},
		["ew0056_charge__trail_n_2"] = {
			["fields"] = {
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				}
			},
			["material"] = "zapcf/za0056/ew0056_charge__trail_n_2_430617"
		},
		["ew0056_charge__trail"] = {
			["material"] = "zapcf/za0056/ew0056_charge__trail_430617"
		},
		["ew0056_charge__glow"] = {

		},
		["ew0056_beam__core"] = {
			["material"] = "zapcf/za0056/ew0056_beam__core_430617"
		},
		["ew0056_beam__core_ura"] = {
			["material"] = "zapcf/za0056/ew0056_beam__core_ura_430617"
		},
		["ew0056_beam__denki"] = {
			["material"] = "zapcf/za0056/ew0056_beam__denki_430617"
		},
		["ew0056_beam__sentan"] = {
			["material"] = "zapcf/za0056/ew0056_beam__sentan_430617"
		},
		["ew0056_muzzle__muzzle"] = {
			["material"] = "zapcf/za0056/ew0056_muzzle__muzzle_430617"
		},
		["ew0056_muzzle__wind2"] = {
			["opacity"] = 0.45
		},
		["ew0056_impact__glow"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 6.0,
					["ScaleY"] = 6.0
				},
				["ParticleData"] = {
					["Life"] = 20
				},
				["EmitterInfo"] = {
					["TransZ"] = 0.9,
					["TransY"] = 0.45
				}
			}
		},
		["cmn_ready_foot_tp10_01__light"] = {
			["opacity"] = 0.5
		},
		["ew0056_impact_hit__wind_01"] = {
			["opacity"] = 0.4
		},
		["ew0056_impact_hit__wind_02"] = {
			["opacity"] = 0.4
		},
		["ew0056_impact__wind"] = {
			["opacity"] = 0.5
		},
		["ew0056_u_beam__core"] = {
			["off"] = true
		},
		["ew0056_u_beam__core_ura"] = {
			["off"] = true
		},
		["ew0056_u_beam__dust_base"] = {
			["off"] = true
		},
		["ew0056_u_beam__core_Copy"] = {
			["off"] = true
		},
		["ew0056_u_beam__wave"] = {
			["off"] = true
		},
		["ew0056_u_beam__sentan"] = {
			["off"] = true
		},
		["ew0056_u_end__core"] = {
			["off"] = true
		},
		["ew0056_u_end__core_Copy1"] = {
			["off"] = true
		},
		["ew0056_u_end__dust"] = {
			["off"] = true
		},
		["ew0056_u_end__denki"] = {
			["off"] = true
		},
		["ew0056_u_end__add"] = {
			["off"] = true
		},
		["ew0056_u_impact_hit__wind_02"] = {
			["off"] = true
		},
		["ew0056_u_impact_hit__wind_01"] = {
			["off"] = true
		},
		["ew0056_u_impact_hit__hit_03"] = {
			["off"] = true
		},
		["ew0056_u_impact_hit__hit_01"] = {
			["off"] = true
		},
		["ew0056_u_impact_hit__shock"] = {
			["off"] = true
		},
		["ew0056_u_impact_hit__sen"] = {
			["off"] = true
		},
		["ew0056_u_impact_hit__rock"] = {
			["off"] = true
		},
		["ew0056_u_impact_hit__grain"] = {
			["off"] = true
		},
		["ew0056_u_impact_hit__light"] = {
			["off"] = true
		},
		["ew0056_u_impact_hit__splash_01"] = {
			["off"] = true
		},
		["ew0056_u_impact_hit__splash_02"] = {
			["off"] = true
		},
		["ew0056_u_impact_hit__dust"] = {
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
			["material"] = "zapcf/za0056/cmn_hit_medium__back_430617"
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
		["hitOnTarget"] = true
	}
}

