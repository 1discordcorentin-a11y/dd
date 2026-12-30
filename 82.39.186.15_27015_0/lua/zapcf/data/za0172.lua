-- oink.industries
-- lua source: lua/zapcf/data/za0172.lua
return {
	["key"] = "za0172",
	["pcf"] = "particles/zapcf_za0172_462730.pcf",
	["systems"] = {
		["cmn_hit_medium__front"] = {
			["halo"] = {
				["front"] = true,
				["material"] = "zapcf/za0172/cmn_hit_medium__front_462730",
				["birth"] = 2.0,
				["life"] = 16.0,
				["width"] = 4.2,
				["height"] = 4.2,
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
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0172_462730_cmn_hit_medium__line",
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
		["cmn_impact_tp09_01__shock"] = {
			["system"] = "zapcf_za0172_462730_cmn_impact_tp09_01__shock",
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
		["cmn_impact_tp09_01__grain_01"] = {
			["rays"] = {
				["material"] = "zapcf/za0172/cmn_impact_tp09_01__grain_01_462730",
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
		["cmn_impact_tp09_01__grain_02"] = {
			["system"] = "zapcf_za0172_462730_cmn_impact_tp09_01__grain_02",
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
		["cmn_impact_tp09_01__fire01"] = {
			["system"] = "zapcf_za0172_462730_cmn_impact_tp09_01__fire01",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 0,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["cmn_ready_foot_tp09_01__uni"] = {
			["system"] = "zapcf_za0172_462730_cmn_ready_foot_tp09_01__uni",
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
		["cmn_ready_foot_tp09_01__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0172/cmn_ready_foot_tp09_01__light_462730",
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
				["opacity"] = 0.7,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 15,
			["scaleFade"] = false
		},
		["ew0172_bullet__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0172/ew0172_bullet__light_462730",
				["birth"] = 0.0,
				["life"] = 0.0,
				["width"] = 9.0,
				["height"] = 9.0,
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
				["opacity"] = 0.9,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 20,
			["scaleFade"] = false
		},
		["ew0172_bullet__ground_fire01"] = {
			["system"] = "zapcf_za0172_462730_ew0172_bullet__ground_fire01",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 200,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0172_bullet__ground_fire_center01"] = {
			["halo"] = {
				["front"] = true,
				["material"] = "zapcf/za0172/ew0172_bullet__ground_fire_center01_462730",
				["birth"] = 0.0,
				["life"] = 26.0,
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
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 30,
			["scaleFade"] = false
		},
		["ew0172_bullet__ground_fire02"] = {
			["system"] = "zapcf_za0172_462730_ew0172_bullet__ground_fire02",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 200,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0172_bullet__grain"] = {
			["system"] = "zapcf_za0172_462730_ew0172_bullet__grain",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 200,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0172_bullet__fire_ring"] = {
			["system"] = "zapcf_za0172_462730_ew0172_bullet__fire_ring",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 25,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0172_bullet__spark01"] = {
			["system"] = "zapcf_za0172_462730_ew0172_bullet__spark01",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 50,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0172_bullet__fire_ring_Copy1"] = {
			["system"] = "zapcf_za0172_462730_ew0172_bullet__fire_ring_Copy1",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 25,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0172_charge__sparks"] = {
			["system"] = "zapcf_za0172_462730_ew0172_charge__sparks",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 50,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0172_charge__fire01"] = {
			["system"] = "zapcf_za0172_462730_ew0172_charge__fire01",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 200,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0172_charge__fire02"] = {
			["system"] = "zapcf_za0172_462730_ew0172_charge__fire02",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 200,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0172_charge__grain"] = {
			["system"] = "zapcf_za0172_462730_ew0172_charge__grain",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 200,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0172_muzzle__grain"] = {
			["system"] = "zapcf_za0172_462730_ew0172_muzzle__grain",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0172_muzzle__grain_Copy1"] = {
			["system"] = "zapcf_za0172_462730_ew0172_muzzle__grain_Copy1",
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
		["ew0172_muzzle__start_up"] = {
			["system"] = "zapcf_za0172_462730_ew0172_muzzle__start_up",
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
		["ew0172_muzzle__start_down"] = {
			["system"] = "zapcf_za0172_462730_ew0172_muzzle__start_down",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 0,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		}
	},
	["tweaks"] = {
		["ew0172_charge__fire01"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.7,
					["ScaleY"] = 0.75
				},
				["Emission"] = {
					["Rate"] = 1.0
				},
				["EmitterInfo"] = {
					["TransY"] = -0.2
				},
				["ParticleVelocity"] = {
					["DesignatedDirScale"] = 0.02
				},
				["ParticleData"] = {
					["Life"] = 26
				}
			}
		},
		["ew0172_charge__fire02"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.8,
					["ScaleY"] = 0.9
				},
				["Emission"] = {
					["Rate"] = 1.0
				},
				["EmitterInfo"] = {
					["TransY"] = -0.2
				},
				["ParticleVelocity"] = {
					["DesignatedDirScale"] = 0.012
				},
				["ParticleData"] = {
					["Life"] = 34
				}
			}
		},
		["ew0172_bullet__ground_fire01"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.5,
					["ScaleY"] = 1.4
				},
				["Emission"] = {
					["Rate"] = 1.0
				},
				["EmitterInfo"] = {
					["TransY"] = -0.15
				},
				["ParticleVelocity"] = {
					["DesignatedDirScale"] = 0.02
				},
				["ParticleData"] = {
					["Life"] = 20
				}
			}
		},
		["ew0172_bullet__ground_fire02"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.8,
					["ScaleY"] = 1.6
				},
				["Emission"] = {
					["Rate"] = 1.0
				},
				["EmitterInfo"] = {
					["TransY"] = -0.15
				},
				["ParticleVelocity"] = {
					["DesignatedDirScale"] = 0.015
				},
				["ParticleData"] = {
					["Life"] = 23
				}
			}
		},
		["ew0172_bullet__ground_fire_center01"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 6,
					["ScaleY"] = 6
				},
				["ParticleData"] = {
					["Life"] = 26,
					["InfiniteLife"] = 0
				},
				["EmitterInfo"] = {
					["TransY"] = 0.4,
					["TransZ"] = 0.0
				}
			}
		},
		["ew0172_charge__ring_main"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleY"] = 7.0
				}
			}
		},
		["ew0172_muzzle__ring"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleY"] = 7.0
				}
			}
		},
		["ew0172_bullet__ring_main_start"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleY"] = 7.0
				}
			}
		},
		["ew0172_bullet__ring_main"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleY"] = 7.0
				}
			}
		},
		["ew0172_bullet__fire_ring"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.3,
					["ScaleY"] = 0.5
				},
				["ParticleData"] = {
					["Life"] = 18
				}
			}
		},
		["ew0172_bullet__ring"] = {
			["material"] = "zapcf/za0172/ew0172_bullet__ring_462730"
		},
		["ew0172_bullet__ring_start"] = {
			["material"] = "zapcf/za0172/ew0172_bullet__ring_start_462730"
		},
		["cmn_impact_tp09_01__wind_01"] = {
			["opacity"] = 0.45
		},
		["cmn_impact_tp09_01__wind_02"] = {
			["opacity"] = 0.45
		},
		["cmn_hit_medium__front"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 4.2,
					["ScaleY"] = 4.2
				},
				["ParticleData"] = {
					["Life"] = 16,
					["InfiniteLife"] = 0
				},
				["EmitterInfo"] = {
					["TransY"] = 0.0,
					["TransZ"] = 0.0
				}
			}
		},
		["cmn_ready_foot_tp09_01__light"] = {
			["opacity"] = 0.7
		},
		["ew0172_bullet__light"] = {
			["opacity"] = 0.9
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
			["material"] = "zapcf/za0172/cmn_hit_medium__back_462730"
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
		["cmn_impact_tp09_01__grain_01"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 20.0
				}
			}
		},
		["cmn_impact_tp09_01__grain_02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 5.0
				}
			},
			["opacity"] = 0.6
		}
	},
	["shots"] = {
		["trueAxes"] = true
	}
}

