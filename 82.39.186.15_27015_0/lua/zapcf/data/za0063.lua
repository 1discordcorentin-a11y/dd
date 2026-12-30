-- oink.industries
-- lua source: lua/zapcf/data/za0063.lua
return {
	["key"] = "za0063",
	["pcf"] = "particles/zapcf_za0063_239436.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0063_239436_cmn_hit_medium__line",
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
		["cmn_impact_tp00_01__shock"] = {
			["system"] = "zapcf_za0063_239436_cmn_impact_tp00_01__shock",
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
		["cmn_impact_tp00_01__grain_01"] = {
			["rays"] = {
				["material"] = "zapcf/za0063/cmn_impact_tp00_01__grain_01_239436",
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
		["cmn_impact_tp00_01__grain_02"] = {
			["system"] = "zapcf_za0063_239436_cmn_impact_tp00_01__grain_02",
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
		["ew0063_charge__flash_toge"] = {
			["system"] = "zapcf_za0063_239436_ew0063_charge__flash_toge",
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 0,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0063_charge__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0063/ew0063_charge__glow_239436",
				["birth"] = 0.0,
				["life"] = 40.0,
				["width"] = 4.8,
				["height"] = 4.8,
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
				["near"] = 3.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = true
		},
		["ew0063_charge__grain_charge"] = {
			["system"] = "zapcf_za0063_239436_ew0063_charge__grain_charge",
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
		["ew0063_charge__grain_01"] = {
			["system"] = "zapcf_za0063_239436_ew0063_charge__grain_01",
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
		["ew0063_muzzle__glow_loop"] = {
			["halo"] = {
				["material"] = "zapcf/za0063/ew0063_muzzle__glow_loop_239436",
				["birth"] = 0.0,
				["life"] = 122.0,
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
				["soft"] = 1.0,
				["opacity"] = 1.0,
				["near"] = 5.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = true
		},
		["ew0063_muzzle__yoko"] = {
			["halo"] = {
				["material"] = "zapcf/za0063/ew0063_muzzle__yoko_239436",
				["birth"] = 15.0,
				["life"] = 0.0,
				["width"] = 15.0,
				["height"] = 3.0,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 1.0,
						[3] = 1.0
					},
					[2] = {
						[1] = 0.68,
						[2] = 1.0,
						[3] = 1.0
					},
					[3] = {
						[1] = 1.0,
						[2] = 1.0,
						[3] = 0.0
					}
				},
				["cols"] = 4,
				["rows"] = 4,
				["frames"] = 16,
				["soft"] = 1.0,
				["opacity"] = 1.0,
				["near"] = 3.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = true
		},
		["ew0063_muzzle__splash"] = {
			["system"] = "zapcf_za0063_239436_ew0063_muzzle__splash",
			["follow"] = 1,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0063_muzzle__glow_in"] = {
			["halo"] = {
				["lift"] = 2.0,
				["material"] = "zapcf/za0063/ew0063_muzzle__glow_in_239436",
				["birth"] = 0.0,
				["life"] = 10.0,
				["width"] = 15.0,
				["height"] = 15.0,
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
				["near"] = 5.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0063_muzzle__grain_in"] = {
			["system"] = "zapcf_za0063_239436_ew0063_muzzle__grain_in",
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
		["ew0063_muzzle__yoko_in"] = {
			["halo"] = {
				["material"] = "zapcf/za0063/ew0063_muzzle__yoko_in_239436",
				["birth"] = 0.0,
				["life"] = 10.0,
				["width"] = 15.0,
				["height"] = 0.1,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 0.0,
						[3] = 1.0
					},
					[2] = {
						[1] = 0.5,
						[2] = 1.0,
						[3] = 1.0
					},
					[3] = {
						[1] = 1.0,
						[2] = 1.0,
						[3] = 0.0
					}
				},
				["cols"] = 1,
				["rows"] = 1,
				["frames"] = 1,
				["soft"] = 1.0,
				["opacity"] = 1.0,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = true
		},
		["ew0063_muzzle__glow_in_Copy1"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0063/ew0063_muzzle__glow_in_copy1_239436",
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
						[1] = 0.0,
						[2] = 1.0,
						[3] = 1.0
					}
				},
				["cols"] = 1,
				["rows"] = 1,
				["frames"] = 1,
				["soft"] = 0.0,
				["opacity"] = 0.8,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 15,
			["scaleFade"] = false
		},
		["ew0063_muzzle_wind__splash_wind"] = {
			["system"] = "zapcf_za0063_239436_ew0063_muzzle_wind__splash_wind",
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
		["ew0063_wind__smoke_00"] = {
			["system"] = "zapcf_za0063_239436_ew0063_wind__smoke_00",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 1,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		}
	},
	["tweaks"] = {
		["ew0063_charge__trail_01"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 5.0,
					["Interval"] = 8,
					["Duration"] = 10
				}
			}
		},
		["ew0063_charge__core"] = {
			["material"] = "zapcf/za0063/ew0063_charge__core_239436"
		},
		["ew0063_charge__glow"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 4.8,
					["ScaleY"] = 4.8
				},
				["ParticleData"] = {
					["InfiniteLife"] = 0,
					["Life"] = 40
				}
			},
			["opacity"] = 1.0
		},
		["ew0063_muzzle__glow_in"] = {
			["fields"] = {
				["EmitterInfo"] = {
					["TransY"] = 1.0
				}
			}
		},
		["ew0063_muzzle__glow_loop"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 4.2,
					["ScaleY"] = 4.2
				},
				["ParticleData"] = {
					["InfiniteLife"] = 0,
					["Life"] = 122
				}
			}
		},
		["ew0063_muzzle__ring"] = {
			["material"] = "zapcf/za0063/ew0063_muzzle__ring_239436"
		},
		["ew0063_muzzle__ring_omote"] = {
			["material"] = "zapcf/za0063/ew0063_muzzle__ring_omote_239436"
		},
		["ew0063_muzzle__shock_02"] = {

		},
		["ew0063_muzzle__shock_03"] = {

		},
		["ew0063_muzzle__shock_01_b"] = {

		},
		["ew0063_muzzle__grain_in"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 3.0
				},
				["ParticleData"] = {
					["Life"] = 26
				}
			}
		},
		["ew0063_beam__core_ura"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.82,
					["ScaleZ"] = 1.82
				}
			}
		},
		["ew0063_beam__core"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.82,
					["ScaleZ"] = 1.82
				}
			}
		},
		["ew0063_beam__tubu"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 2.29,
					["ScaleZ"] = 2.29
				}
			}
		},
		["ew0063_beam__add"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 2.43,
					["ScaleZ"] = 2.43
				}
			}
		},
		["ew0063_beam__denki"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 3.1,
					["ScaleZ"] = 3.1
				}
			}
		},
		["ew0063_beam__shell_dark"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 2.5,
					["ScaleZ"] = 2.5
				}
			}
		},
		["ew0063_beam__sentan"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 2.7,
					["ScaleZ"] = 2.7
				}
			}
		},
		["ew0063_end__core_ura"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.68,
					["ScaleZ"] = 0.68
				}
			}
		},
		["ew0063_end__core"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.68,
					["ScaleZ"] = 0.68
				}
			}
		},
		["ew0063_end__tubu"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.35,
					["ScaleZ"] = 1.35
				}
			}
		},
		["ew0063_end__add"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.01,
					["ScaleZ"] = 1.01
				}
			}
		},
		["ew0063_end__core_glow"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.62,
					["ScaleZ"] = 1.62
				}
			}
		},
		["ew0063_muzzle__glow_in_Copy1"] = {
			["opacity"] = 0.8
		},
		["ew0063_charge__trail_charge"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 6.0,
					["Interval"] = 4,
					["Duration"] = 11
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.36,
					["ScaleZ"] = 0.36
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
			["material"] = "zapcf/za0063/cmn_hit_medium__back_239436"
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
		["cmn_impact_tp00_01__grain_01"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 20.0
				}
			}
		},
		["cmn_impact_tp00_01__grain_02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 5.0
				}
			},
			["opacity"] = 0.6
		},
		["ew0063_wind__smoke_00"] = {
			["opacity"] = 0.12
		}
	},
	["shots"] = {
		["hitOnTarget"] = true
	}
}

