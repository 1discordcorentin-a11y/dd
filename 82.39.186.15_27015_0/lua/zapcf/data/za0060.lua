-- oink.industries
-- lua source: lua/zapcf/data/za0060.lua
return {
	["key"] = "za0060",
	["pcf"] = "particles/zapcf_za0060_238617.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0060_238617_cmn_hit_medium__line",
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
		["cmn_impact_tp13_01__shock"] = {
			["system"] = "zapcf_za0060_238617_cmn_impact_tp13_01__shock",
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
		["cmn_impact_tp13_01__grain_01"] = {
			["rays"] = {
				["material"] = "zapcf/za0060/cmn_impact_tp13_01__grain_01_238617",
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
				["far"] = 10.0
			},
			["fadeEmit"] = 1
		},
		["cmn_impact_tp13_01__grain_02"] = {
			["system"] = "zapcf_za0060_238617_cmn_impact_tp13_01__grain_02",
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
		["cmn_ready_foot_tp13_01__uni"] = {
			["system"] = "zapcf_za0060_238617_cmn_ready_foot_tp13_01__uni",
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
				["material"] = "zapcf/za0060/cmn_ready_foot_tp13_01__light_238617",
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
				["opacity"] = 0.6,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 15,
			["scaleFade"] = false
		},
		["ew0060_muzzle__debris"] = {
			["system"] = "zapcf_za0060_238617_ew0060_muzzle__debris",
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
		["ew0060_muzzle__debris_disolve"] = {
			["system"] = "zapcf_za0060_238617_ew0060_muzzle__debris_disolve",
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
		["ew0060_muzzle__core"] = {
			["system"] = "zapcf_za0060_238617_ew0060_muzzle__core",
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 13,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0060_muzzle__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0060/ew0060_muzzle__light_238617",
				["birth"] = 0.0,
				["life"] = 0.0,
				["width"] = 4.0,
				["height"] = 4.0,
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
				["opacity"] = 0.6,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 20,
			["scaleFade"] = false
		},
		["ew0060_muzzle_impact__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0060/ew0060_muzzle_impact__glow_238617",
				["birth"] = 0.0,
				["life"] = 24.0,
				["width"] = 6.0,
				["height"] = 6.0,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 1.0,
						[3] = 1.0
					},
					[2] = {
						[1] = 1.0,
						[2] = 0.0,
						[3] = 0.0
					}
				},
				["cols"] = 4,
				["rows"] = 4,
				["frames"] = 16,
				["soft"] = 1.0,
				["opacity"] = 1.0,
				["near"] = 2.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0060_muzzle_impact__flash"] = {
			["halo"] = {
				["material"] = "zapcf/za0060/ew0060_muzzle_impact__flash_238617",
				["birth"] = 0.0,
				["life"] = 8.0,
				["width"] = 3.0,
				["height"] = 3.0,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 1.0,
						[3] = 1.0
					},
					[2] = {
						[1] = 1.0,
						[2] = 0.0,
						[3] = 0.0
					}
				},
				["cols"] = 4,
				["rows"] = 4,
				["frames"] = 16,
				["soft"] = 1.0,
				["opacity"] = 1.0,
				["near"] = 4.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0060_muzzle_impact__grain"] = {
			["system"] = "zapcf_za0060_238617_ew0060_muzzle_impact__grain",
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
			["opacity"] = 0.6
		},
		["ew0060_muzzle__light"] = {
			["opacity"] = 0.6
		},
		["ew0060_beam__roll"] = {
			["material"] = "zapcf/za0060/ew0060_beam__roll_238617"
		},
		["ew0060_beam__core"] = {
			["material"] = "zapcf/za0060/ew0060_beam__core_238617"
		},
		["ew0060_beam__core_ura"] = {
			["material"] = "zapcf/za0060/ew0060_beam__core_ura_238617"
		},
		["ew0060_end__roll"] = {
			["material"] = "zapcf/za0060/ew0060_end__roll_238617"
		},
		["ew0060_muzzle__muzzle"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.3,
					["ScaleY"] = 5.0,
					["ScaleZ"] = 1.3
				}
			}
		},
		["ew0060_muzzle__ring"] = {
			["material"] = "zapcf/za0060/ew0060_muzzle__ring_238617"
		},
		["cmn_impact_tp13_01__wind_01"] = {
			["off"] = true
		},
		["cmn_impact_tp13_01__wind_02"] = {
			["off"] = true
		},
		["cmn_impact_tp13_01__JustOne_Copy1_Copy2"] = {
			["off"] = true
		},
		["ew0060_muzzle_impact__glow"] = {

		},
		["cmn_impact_tp13_01__JustOne_Copy1_Copy1"] = {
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
			["material"] = "zapcf/za0060/cmn_hit_medium__back_238617"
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
		["cmn_impact_tp13_01__grain_01"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 20.0
				}
			}
		},
		["cmn_impact_tp13_01__grain_02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 5.0
				}
			},
			["opacity"] = 0.6
		}
	},
	["shots"] = {
		["hitOnTarget"] = true
	}
}

