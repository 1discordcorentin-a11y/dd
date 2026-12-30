-- oink.industries
-- lua source: lua/zapcf/data/za0094.lua
return {
	["key"] = "za0094",
	["pcf"] = "particles/zapcf_za0094_239285.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0094_239285_cmn_hit_medium__line",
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
		["cmn_impact_tp13_00__shock"] = {
			["system"] = "zapcf_za0094_239285_cmn_impact_tp13_00__shock",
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
		["cmn_impact_tp13_00__shock02"] = {
			["system"] = "zapcf_za0094_239285_cmn_impact_tp13_00__shock02",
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
		["cmn_impact_tp13_00__grain"] = {
			["system"] = "zapcf_za0094_239285_cmn_impact_tp13_00__grain",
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
		["cmn_impact_tp13_00__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0094/cmn_impact_tp13_00__glow_239285",
				["birth"] = 0.0,
				["life"] = 21.0,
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
			["scaleFade"] = false
		},
		["cmn_ready_foot_tp13_01__uni"] = {
			["system"] = "zapcf_za0094_239285_cmn_ready_foot_tp13_01__uni",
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
				["material"] = "zapcf/za0094/cmn_ready_foot_tp13_01__light_239285",
				["birth"] = 0.0,
				["life"] = 0.0,
				["width"] = 2.8,
				["height"] = 2.8,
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
				["opacity"] = 1.0,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 15,
			["scaleFade"] = false
		},
		["ew0094_bullet__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0094/ew0094_bullet__glow_239285",
				["birth"] = 10.0,
				["life"] = 70.0,
				["width"] = 5.5,
				["height"] = 5.5,
				["keys"] = {
					[1] = {
						[1] = 0.05,
						[2] = 1.0,
						[3] = 1.0
					}
				},
				["cols"] = 8,
				["rows"] = 4,
				["frames"] = 32,
				["soft"] = 0.6000000238418579,
				["opacity"] = 1.0,
				["near"] = 0.0
			},
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 0,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0094_bullet__root"] = {
			["system"] = "zapcf_za0094_239285_ew0094_bullet__root",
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
		["ew0094_bullet__in_root"] = {
			["system"] = "zapcf_za0094_239285_ew0094_bullet__in_root",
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
		["ew0094_charge__glow"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0094/ew0094_charge__glow_239285",
				["birth"] = 0.0,
				["life"] = 40.0,
				["width"] = 6.0,
				["height"] = 6.0,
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
						[2] = 0.0,
						[3] = 0.0
					},
					[2] = {
						[1] = 0.32,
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
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0094_charge__in_root"] = {
			["system"] = "zapcf_za0094_239285_ew0094_charge__in_root",
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0094_charge__charge_par_01"] = {
			["system"] = "zapcf_za0094_239285_ew0094_charge__charge_par_01",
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
		["ew0094_charge__core_glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0094/ew0094_charge__core_glow_239285",
				["birth"] = 10.0,
				["life"] = 38.0,
				["width"] = 5.0,
				["height"] = 5.0,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 0.0,
						[3] = 0.0
					},
					[2] = {
						[1] = 0.65,
						[2] = 1.0,
						[3] = 1.0
					},
					[3] = {
						[1] = 1.0,
						[2] = 0.0,
						[3] = 0.0
					}
				},
				["cols"] = 8,
				["rows"] = 4,
				["frames"] = 32,
				["soft"] = 1.0,
				["opacity"] = 1.0,
				["near"] = 2.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = true
		},
		["ew0094_charge__charge_par_02"] = {
			["system"] = "zapcf_za0094_239285_ew0094_charge__charge_par_02",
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
		["ew0094_muzzle__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0094/ew0094_muzzle__glow_239285",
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
				["soft"] = 0.5,
				["opacity"] = 1.0,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0094_muzzle__flash"] = {
			["halo"] = {
				["material"] = "zapcf/za0094/ew0094_muzzle__flash_239285",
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
		["ew0094_muzzle__grain"] = {
			["system"] = "zapcf_za0094_239285_ew0094_muzzle__grain",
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
		["ew0094_charge__aura"] = {
			["material"] = "zapcf/za0094/ew0094_charge__aura_239285"
		},
		["ew0094_charge__glow"] = {

		},
		["cmn_ready_foot_tp13_01__light"] = {

		},
		["cmn_ready_foot_tp13_01__main"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 2.0
				}
			}
		},
		["ew0094_charge__charge_par_01"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 4.0
				}
			}
		},
		["ew0094_charge__charge_par_02"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.035,
					["ScaleY"] = 0.9
				}
			}
		},
		["ew0094_bullet__in_main_circle_Copy1"] = {
			["off"] = true
		},
		["ew0094_bullet__root"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 6
				}
			}
		},
		["cmn_impact_tp13_00__glow"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 4.2,
					["ScaleY"] = 4.2
				},
				["ParticleData"] = {
					["Life"] = 21
				},
				["EmitterInfo"] = {
					["TransY"] = 0.1,
					["TransZ"] = 0.8
				}
			},
			["opacity"] = 1.0
		},
		["ew0094_charge__ring"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleY"] = 0.8
				}
			},
			["material"] = "zapcf/za0094/ew0094_charge__ring_239285"
		},
		["ew0094_bullet__ring_02"] = {
			["material"] = "zapcf/za0094/ew0094_bullet__ring_02_239285"
		},
		["ew0094_bullet__glow"] = {

		},
		["ew0094_bullet__ring_02_Copy1"] = {
			["material"] = "zapcf/za0094/ew0094_bullet__ring_02_copy1_239285"
		},
		["ew0094_bullet__in_main_circle"] = {
			["material"] = "zapcf/za0094/ew0094_bullet__in_main_circle_239285"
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
			["material"] = "zapcf/za0094/cmn_hit_medium__back_239285"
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
		["cmn_impact_tp13_00__shock"] = {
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
		["cmn_impact_tp13_00__shock02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0
				}
			},
			["opacity"] = 0.45
		},
		["cmn_impact_tp13_00__grain"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 30
				}
			}
		}
	}
}

