-- oink.industries
-- lua source: lua/zapcf/data/za0058.lua
return {
	["key"] = "za0058",
	["pcf"] = "particles/zapcf_za0058_239193.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0058_239193_cmn_hit_medium__line",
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
		["cmn_impact_tp14_01__shock"] = {
			["system"] = "zapcf_za0058_239193_cmn_impact_tp14_01__shock",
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
		["cmn_impact_tp14_01__grain_01"] = {
			["rays"] = {
				["material"] = "zapcf/za0058/cmn_impact_tp14_01__grain_01_239193",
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
		["cmn_impact_tp14_01__grain_02"] = {
			["system"] = "zapcf_za0058_239193_cmn_impact_tp14_01__grain_02",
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
		["cmn_impact_tp14_01__smoke"] = {
			["system"] = "zapcf_za0058_239193_cmn_impact_tp14_01__smoke",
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
		["cmn_impact_tp14_01__dust"] = {
			["system"] = "zapcf_za0058_239193_cmn_impact_tp14_01__dust",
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
		["cmn_ready_foot_tp14_01__uni"] = {
			["system"] = "zapcf_za0058_239193_cmn_ready_foot_tp14_01__uni",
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
		["cmn_ready_foot_tp14_01__uni_Copy1"] = {
			["system"] = "zapcf_za0058_239193_cmn_ready_foot_tp14_01__uni_Copy1",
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
		["ew0058_charge__glow"] = {
			["system"] = "zapcf_za0058_239193_ew0058_charge__glow",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 0,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0058_charge__dust_spin"] = {
			["system"] = "zapcf_za0058_239193_ew0058_charge__dust_spin",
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
		["ew0058_charge__chill_Copy1"] = {
			["system"] = "zapcf_za0058_239193_ew0058_charge__chill_Copy1",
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
		["ew0058_charge__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0058/ew0058_charge__light_239193",
				["birth"] = 0.0,
				["life"] = 40.0,
				["width"] = 6.0,
				["height"] = 6.0,
				["keys"] = {
					[1] = {
						[1] = 0.39,
						[2] = 1.0,
						[3] = 1.0
					}
				},
				["force"] = {
					[1] = {
						[1] = 0.0,
						[2] = 0.5,
						[3] = 0.5
					},
					[2] = {
						[1] = 0.51,
						[2] = 1.0,
						[3] = 1.0
					},
					[3] = {
						[1] = 1.0,
						[2] = 0.0,
						[3] = 0.0
					}
				},
				["cols"] = 1,
				["rows"] = 1,
				["frames"] = 1,
				["soft"] = 0.0,
				["opacity"] = 1.0,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0058_chill__chill_Copy1"] = {
			["system"] = "zapcf_za0058_239193_ew0058_chill__chill_Copy1",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 1,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0058_chill__dust_Copy1"] = {
			["system"] = "zapcf_za0058_239193_ew0058_chill__dust_Copy1",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 30,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0058_impact__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0058/ew0058_impact__glow_239193",
				["birth"] = 0.0,
				["life"] = 22.0,
				["width"] = 3.05,
				["height"] = 3.05,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 0.5,
						[3] = 0.5
					},
					[2] = {
						[1] = 0.2,
						[2] = 1.8,
						[3] = 1.8
					},
					[3] = {
						[1] = 1.0,
						[2] = 2.5,
						[3] = 2.5
					}
				},
				["cols"] = 4,
				["rows"] = 4,
				["frames"] = 16,
				["soft"] = 1.0,
				["opacity"] = 0.45,
				["near"] = 5.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0058_impact__dust1"] = {
			["system"] = "zapcf_za0058_239193_ew0058_impact__dust1",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 30,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0058_impact__dust3"] = {
			["system"] = "zapcf_za0058_239193_ew0058_impact__dust3",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 30,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0058_muzzle__glow_gensan"] = {
			["halo"] = {
				["material"] = "zapcf/za0058/ew0058_muzzle__glow_gensan_239193",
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
				["cols"] = 8,
				["rows"] = 4,
				["frames"] = 32,
				["soft"] = 0.09999998658895493,
				["opacity"] = 1.0,
				["near"] = 2.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 0,
			["fadeTime"] = 0,
			["scaleFade"] = false
		},
		["ew0058_muzzle__glow_core"] = {
			["halo"] = {
				["material"] = "zapcf/za0058/ew0058_muzzle__glow_core_239193",
				["birth"] = 0.0,
				["life"] = 20.0,
				["width"] = 3.6,
				["height"] = 3.6,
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
				["near"] = 1.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = true
		},
		["ew0058_muzzle__glow_base"] = {
			["halo"] = {
				["material"] = "zapcf/za0058/ew0058_muzzle__glow_base_239193",
				["birth"] = 0.0,
				["life"] = 0.0,
				["width"] = 10.0,
				["height"] = 10.0,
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
				["soft"] = 2.0,
				["opacity"] = 0.35,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = true
		},
		["ew0058_muzzle__dust"] = {
			["system"] = "zapcf_za0058_239193_ew0058_muzzle__dust",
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
		["ew0058_muzzle__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0058/ew0058_muzzle__light_239193",
				["birth"] = 0.0,
				["life"] = 0.0,
				["width"] = 8.0,
				["height"] = 8.0,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 1.0,
						[3] = 1.0
					}
				},
				["force"] = {
					[1] = {
						[1] = 0.58,
						[2] = 1.0,
						[3] = 1.0
					},
					[2] = {
						[1] = 1.0,
						[2] = 0.0,
						[3] = 0.0
					}
				},
				["cols"] = 1,
				["rows"] = 1,
				["frames"] = 1,
				["soft"] = 0.0,
				["opacity"] = 1.0,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		}
	},
	["tweaks"] = {
		["ew0058_charge__core"] = {
			["material"] = "zapcf/za0058/ew0058_charge__core_239193"
		},
		["ew0058_charge__glow"] = {
			["opacity"] = 0.7
		},
		["ew0058_charge__chill_Copy1"] = {
			["opacity"] = 0.35
		},
		["ew0058_charge__dust1"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 3.0,
					["ScaleY"] = 3.0,
					["ScaleZ"] = 3.0
				}
			}
		},
		["ew0058_charge__dust2"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 4.0,
					["ScaleY"] = 4.0,
					["ScaleZ"] = 4.0
				}
			}
		},
		["ew0058_charge__dust_spin"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.02,
					["ScaleY"] = 0.02
				}
			}
		},
		["ew0058_impact__splash"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 3.7,
					["ScaleY"] = 6.6
				}
			},
			["material"] = "zapcf/za0058/ew0058_impact__splash_239193"
		},
		["ew0058_impact__dust2"] = {
			["opacity"] = 1.0
		},
		["ew0058_impact__snowpowder"] = {
			["material"] = "zapcf/za0058/ew0058_impact__snowpowder_239193"
		},
		["ew0058_muzzle__shock1"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.6,
					["ScaleY"] = 2.1
				}
			},
			["material"] = "zapcf/za0058/ew0058_muzzle__shock1_239193"
		},
		["ew0058_muzzle__shock3"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.8,
					["ScaleY"] = 1.9
				}
			},
			["material"] = "zapcf/za0058/ew0058_muzzle__shock3_239193"
		},
		["ew0058_muzzle__glow_core"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 3.6,
					["ScaleY"] = 3.6
				},
				["ParticleData"] = {
					["InfiniteLife"] = 0,
					["Life"] = 20
				}
			},
			["opacity"] = 1.0
		},
		["ew0058_charge__light"] = {
			["opacity"] = 1.0
		},
		["ew0058_muzzle__light"] = {
			["opacity"] = 1.0
		},
		["ew0058_muzzle__shock2"] = {
			["material"] = "zapcf/za0058/ew0058_muzzle__shock2_239193"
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
			["material"] = "zapcf/za0058/cmn_hit_medium__back_239193"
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
		["cmn_impact_tp14_01__grain_01"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 20.0
				}
			}
		},
		["cmn_impact_tp14_01__grain_02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 5.0
				}
			},
			["opacity"] = 0.6
		},
		["ew0058_chill__chill_Copy1"] = {
			["opacity"] = 0.12
		},
		["ew0058_chill__dust_Copy1"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 6.0
				}
			}
		},
		["ew0058_impact__glow"] = {
			["opacity"] = 0.45
		},
		["ew0058_impact__dust1"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 60.0
				}
			}
		},
		["ew0058_muzzle__glow_base"] = {
			["opacity"] = 0.35
		}
	},
	["shots"] = {
		["hitOnTarget"] = true
	}
}

