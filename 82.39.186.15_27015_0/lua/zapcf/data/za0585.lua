-- oink.industries
-- lua source: lua/zapcf/data/za0585.lua
return {
	["key"] = "za0585",
	["pcf"] = "particles/zapcf_za0585_239495.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0585_239495_cmn_hit_medium__line",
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
		["cmn_impact_tp17_01__shock"] = {
			["system"] = "zapcf_za0585_239495_cmn_impact_tp17_01__shock",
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
		["cmn_impact_tp17_01__rock00"] = {
			["system"] = "zapcf_za0585_239495_cmn_impact_tp17_01__rock00",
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
		["cmn_impact_tp17_01__rock01"] = {
			["halo"] = {
				["material"] = "zapcf/za0585/cmn_impact_tp17_01__rock01_239495",
				["birth"] = 0.0,
				["life"] = 18.0,
				["width"] = 4.6,
				["height"] = 4.6,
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
				["soft"] = 0.5,
				["opacity"] = 1.0,
				["near"] = 2.0
			},
			["follow"] = 1,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["cmn_impact_tp17_01__grain_02"] = {
			["system"] = "zapcf_za0585_239495_cmn_impact_tp17_01__grain_02",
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
		["cmn_impact_tp17_01__grain"] = {
			["rays"] = {
				["material"] = "zapcf/za0585/cmn_impact_tp17_01__grain_239495",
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
		["cmn_impact_tp17_01__ware_02"] = {
			["system"] = "zapcf_za0585_239495_cmn_impact_tp17_01__ware_02",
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
		["cmn_impact_tp17_01__ware_01a"] = {
			["system"] = "zapcf_za0585_239495_cmn_impact_tp17_01__ware_01a",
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
		["cmn_impact_tp17_01__ware_01b"] = {
			["system"] = "zapcf_za0585_239495_cmn_impact_tp17_01__ware_01b",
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
		["cmn_ready_foot_tp17_01__uni_Copy1"] = {
			["system"] = "zapcf_za0585_239495_cmn_ready_foot_tp17_01__uni_Copy1",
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
		["ew0585_bullet__dust"] = {
			["system"] = "zapcf_za0585_239495_ew0585_bullet__dust",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 20,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0585_charge__dust_under"] = {
			["system"] = "zapcf_za0585_239495_ew0585_charge__dust_under",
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
		["ew0585_charge__dust"] = {
			["system"] = "zapcf_za0585_239495_ew0585_charge__dust",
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
		["ew0585_chargecore__glow_fast"] = {
			["system"] = "zapcf_za0585_239495_ew0585_chargecore__glow_fast",
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 12,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0585_chargecore__core"] = {
			["system"] = "zapcf_za0585_239495_ew0585_chargecore__core",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0585_chargecore__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0585/ew0585_chargecore__glow_239495",
				["birth"] = 0.0,
				["life"] = 40.0,
				["width"] = 5.2,
				["height"] = 8.0,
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
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = true
		},
		["ew0585_chargecore__tubu_kira"] = {
			["system"] = "zapcf_za0585_239495_ew0585_chargecore__tubu_kira",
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
		["ew0585_end__dust"] = {
			["system"] = "zapcf_za0585_239495_ew0585_end__dust",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 20,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0585_muzzle__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0585/ew0585_muzzle__glow_239495",
				["birth"] = 0.0,
				["life"] = 26.0,
				["width"] = 11.0,
				["height"] = 11.0,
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
				["near"] = 3.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = true
		},
		["ew0585_muzzle__core"] = {
			["halo"] = {
				["material"] = "zapcf/za0585/ew0585_muzzle__core_239495",
				["birth"] = 0.0,
				["life"] = 40.0,
				["width"] = 6.0,
				["height"] = 6.0,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 1.0,
						[3] = 1.0
					},
					[2] = {
						[1] = 0.17,
						[2] = 0.56,
						[3] = 0.56
					},
					[3] = {
						[1] = 0.39,
						[2] = 0.28,
						[3] = 0.28
					},
					[4] = {
						[1] = 0.72,
						[2] = 0.11,
						[3] = 0.11
					},
					[5] = {
						[1] = 1.0,
						[2] = 0.0,
						[3] = 0.0
					}
				},
				["cols"] = 1,
				["rows"] = 1,
				["frames"] = 1,
				["soft"] = 1.0,
				["opacity"] = 0.6,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = true
		},
		["ew0585_muzzle__ray"] = {
			["system"] = "zapcf_za0585_239495_ew0585_muzzle__ray",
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
		["ew0585_muzzle__dust1"] = {
			["system"] = "zapcf_za0585_239495_ew0585_muzzle__dust1",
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
		["ew0585_muzzle__dust2"] = {
			["system"] = "zapcf_za0585_239495_ew0585_muzzle__dust2",
			["follow"] = 1,
			["fadeAlpha"] = 0,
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
		["ew0585_charge__moon_light_01"] = {
			["opacity"] = 0.25
		},
		["ew0585_charge__moon_light_02"] = {
			["opacity"] = 0.25
		},
		["ew0585_chargecore__glow"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 5.2,
					["ScaleY"] = 8.0
				},
				["EmitterInfo"] = {
					["TransY"] = 0.0,
					["TransZ"] = 0.0
				}
			},
			["opacity"] = 1.0
		},
		["ew0585_muzzle__glow"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 11.0,
					["ScaleY"] = 11.0
				},
				["ParticleData"] = {
					["Life"] = 26
				}
			},
			["opacity"] = 1.0
		},
		["ew0585_muzzle__dust2"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 75.0
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.15,
					["ScaleY"] = 0.15,
					["ScaleZ"] = 0.15
				}
			}
		},
		["ew0585_bullet__spheremap_aura"] = {
			["material"] = "zapcf/za0585/ew0585_bullet__spheremap_aura_239495"
		},
		["ew0585_bullet__cloud"] = {
			["material"] = "zapcf/za0585/ew0585_bullet__cloud_239495"
		},
		["ew0585_bullet__core_around"] = {
			["material"] = "zapcf/za0585/ew0585_bullet__core_around_239495"
		},
		["ew0585_bullet__base"] = {
			["off"] = true
		},
		["cmn_impact_tp17_01__rock01"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0,
					["Duration"] = 1
				},
				["ParticleScale"] = {
					["ScaleX"] = 4.6,
					["ScaleY"] = 4.6
				},
				["ParticleData"] = {
					["Life"] = 18
				},
				["EmitterInfo"] = {
					["TransY"] = 0.0,
					["TransZ"] = -0.3
				}
			},
			["opacity"] = 1.0
		},
		["cmn_impact_tp17_01__hit_03_Copy1"] = {
			["material"] = "zapcf/za0585/cmn_impact_tp17_01__hit_03_copy1_239495"
		},
		["cmn_impact_tp17_01__hit_01_Copy2"] = {
			["material"] = "zapcf/za0585/cmn_impact_tp17_01__hit_01_copy2_239495"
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
			["material"] = "zapcf/za0585/cmn_hit_medium__back_239495"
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
		["cmn_impact_tp17_01__grain_02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 5.0
				}
			},
			["opacity"] = 0.6
		},
		["ew0585_charge__dust"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 25.0
				}
			}
		},
		["ew0585_end__dust"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 12.0
				}
			}
		},
		["ew0585_muzzle__core"] = {
			["opacity"] = 0.6
		},
		["ew0585_muzzle__dust1"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 20.0
				}
			}
		}
	}
}

