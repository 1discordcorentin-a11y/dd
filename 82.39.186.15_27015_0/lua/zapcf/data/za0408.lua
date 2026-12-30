-- oink.industries
-- lua source: lua/zapcf/data/za0408.lua
return {
	["key"] = "za0408",
	["pcf"] = "particles/zapcf_za0408_431275.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0408_431275_cmn_hit_medium__line",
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
		["cmn_impact_tp05_00__shock"] = {
			["system"] = "zapcf_za0408_431275_cmn_impact_tp05_00__shock",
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
		["cmn_impact_tp05_00__shock02"] = {
			["system"] = "zapcf_za0408_431275_cmn_impact_tp05_00__shock02",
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
		["cmn_impact_tp05_00__grain"] = {
			["system"] = "zapcf_za0408_431275_cmn_impact_tp05_00__grain",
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
		["cmn_impact_tp05_00__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0408/cmn_impact_tp05_00__glow_431275",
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
		["cmn_ready_foot_tp05_01__light"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0408/cmn_ready_foot_tp05_01__light_431275",
				["birth"] = 0.0,
				["life"] = 0.0,
				["width"] = 2.5,
				["height"] = 2.5,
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
				["opacity"] = 0.4,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 15,
			["scaleFade"] = false
		},
		["ew0408_charge__flash_core"] = {
			["system"] = "zapcf_za0408_431275_ew0408_charge__flash_core",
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
		["ew0408_charge__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0408/ew0408_charge__glow_431275",
				["birth"] = 0.0,
				["life"] = 45.0,
				["width"] = 6.0,
				["height"] = 6.0,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 1.0,
						[3] = 1.0
					},
					[2] = {
						[1] = 0.75,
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
				["soft"] = 2.0,
				["opacity"] = 1.0,
				["near"] = 5.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = true
		},
		["ew0408_charge__grain00"] = {
			["system"] = "zapcf_za0408_431275_ew0408_charge__grain00",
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
		["ew0408_charge__grain01"] = {
			["system"] = "zapcf_za0408_431275_ew0408_charge__grain01",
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
		["ew0408_impact__glow_in"] = {
			["halo"] = {
				["material"] = "zapcf/za0408/ew0408_impact__glow_in_431275",
				["birth"] = 0.0,
				["life"] = 10.0,
				["width"] = 7.5,
				["height"] = 7.5,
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
				["soft"] = 2.0,
				["opacity"] = 0.7,
				["near"] = 5.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0408_impact__grain_in"] = {
			["system"] = "zapcf_za0408_431275_ew0408_impact__grain_in",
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
		["ew0408_impact__yoko_in"] = {
			["halo"] = {
				["material"] = "zapcf/za0408/ew0408_impact__yoko_in_431275",
				["birth"] = 0.0,
				["life"] = 10.0,
				["width"] = 7.0,
				["height"] = 0.05,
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
			["scaleFade"] = false
		},
		["ew0408_impact__glow_in_Copy1"] = {
			["halo"] = {
				["flat"] = true,
				["material"] = "zapcf/za0408/ew0408_impact__glow_in_copy1_431275",
				["birth"] = 0.0,
				["life"] = 40.0,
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
						[1] = 0.23,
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
				["opacity"] = 0.7,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0408_impact__Flash_core"] = {
			["halo"] = {
				["material"] = "zapcf/za0408/ew0408_impact__flash_core_431275",
				["birth"] = 0.0,
				["life"] = 15.0,
				["width"] = 2.6,
				["height"] = 2.6,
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
		["ew0408_muzzle__yoko"] = {
			["halo"] = {
				["material"] = "zapcf/za0408/ew0408_muzzle__yoko_431275",
				["birth"] = 15.0,
				["life"] = 0.0,
				["width"] = 7.0,
				["height"] = 1.5,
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
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = true
		},
		["ew0408_muzzle__flash_cross"] = {
			["system"] = "zapcf_za0408_431275_ew0408_muzzle__flash_cross",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0408_muzzle__Flash_core"] = {
			["system"] = "zapcf_za0408_431275_ew0408_muzzle__Flash_core",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0408_muzzle__cross00"] = {
			["system"] = "zapcf_za0408_431275_ew0408_muzzle__cross00",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0408_muzzle__grain00"] = {
			["system"] = "zapcf_za0408_431275_ew0408_muzzle__grain00",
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
		["ew408_rock__flash_glow"] = {
			["halo"] = {
				["lift"] = 0.7,
				["front"] = true,
				["material"] = "zapcf/za0408/ew408_rock__flash_glow_431275",
				["birth"] = 0.0,
				["life"] = 0.0,
				["width"] = 1.9,
				["height"] = 1.9,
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
				["soft"] = 0.3,
				["opacity"] = 1.0,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 15,
			["scaleFade"] = true
		},
		["ew408_rock__first_flash"] = {
			["system"] = "zapcf_za0408_431275_ew408_rock__first_flash",
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 15,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew408_rock__kira_line"] = {
			["system"] = "zapcf_za0408_431275_ew408_rock__kira_line",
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
		["ew408_rock__sub_rock"] = {
			["system"] = "zapcf_za0408_431275_ew408_rock__sub_rock",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = true,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew408_rock__sub_kira"] = {
			["system"] = "zapcf_za0408_431275_ew408_rock__sub_kira",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 0,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		}
	},
	["tweaks"] = {
		["ew408_rock__sub_rock_base"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.27,
					["ScaleY"] = 0.18,
					["ScaleZ"] = 0.18
				}
			},
			["material"] = "zapcf/za0408/ew408_rock__sub_rock_base_431275"
		},
		["ew408_rock__sub_rock_fresnal"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.27,
					["ScaleY"] = 0.18,
					["ScaleZ"] = 0.18
				}
			},
			["opacity"] = 0.3
		},
		["ew408_rock__sub_glow"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.3,
					["ScaleY"] = 0.85,
					["ScaleZ"] = 0.85
				}
			}
		},
		["ew408_rock__rock_fresnel00"] = {
			["opacity"] = 0.45
		},
		["ew408_rock__rock_red"] = {
			["material"] = "zapcf/za0408/ew408_rock__rock_red_431275"
		},
		["ew408_rock__first_flash"] = {
			["opacity"] = 0.6
		},
		["ew408_rock__sub_first_flash"] = {
			["opacity"] = 0.25
		},
		["ew408_rock__flash_glow"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.9,
					["ScaleY"] = 1.9
				},
				["EmitterInfo"] = {
					["IsFadeAlphaFade"] = 1
				}
			}
		},
		["ew0408_charge__flash_core"] = {
			["opacity"] = 0.35
		},
		["ew0408_charge__trail_01"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 4,
					["Duration"] = 12
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.6
				},
				["ParticleData"] = {
					["Life"] = 24
				}
			},
			["material"] = "zapcf/za0408/ew0408_charge__trail_01_431275"
		},
		["ew0408_charge__trail_02"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 24
				}
			},
			["material"] = "zapcf/za0408/ew0408_charge__trail_02_431275"
		},
		["ew0408_charge__trail_03"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 4
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.6
				},
				["ParticleData"] = {
					["Life"] = 24
				}
			},
			["material"] = "zapcf/za0408/ew0408_charge__trail_03_431275"
		},
		["ew0408_impact__ring_omote"] = {
			["material"] = "zapcf/za0408/ew0408_impact__ring_omote_431275"
		},
		["ew0408_impact__ring"] = {
			["material"] = "zapcf/za0408/ew0408_impact__ring_431275"
		},
		["ew0408_impact__glow_in"] = {
			["opacity"] = 0.7
		},
		["ew0408_impact__Flash_core"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 2.6,
					["ScaleY"] = 2.6
				}
			}
		},
		["ew0408_impact__grain_in"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 2
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.06,
					["ScaleY"] = 0.06
				},
				["ParticleData"] = {
					["Life"] = 45
				}
			}
		},
		["ew0408_impact__glow_in_Copy1"] = {
			["opacity"] = 0.7
		},
		["cmn_ready_foot_tp05_01__light"] = {
			["opacity"] = 0.4
		},
		["ew408_rock__rock_grow"] = {
			["off"] = true
		},
		["ew0408_end__dust01"] = {
			["off"] = true
		},
		["ew0408_end__glow_dark"] = {
			["off"] = true
		},
		["ew0408_bullet__core_glow"] = {
			["off"] = true
		},
		["ew0408_bullet__shell_glow00"] = {
			["off"] = true
		},
		["ew408_rock__kira_kira"] = {
			["off"] = true
		},
		["ew408_rock__sub_kira_kira"] = {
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
			["material"] = "zapcf/za0408/cmn_hit_medium__back_431275"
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
		["cmn_impact_tp05_00__shock"] = {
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
		["cmn_impact_tp05_00__shock02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0
				}
			},
			["opacity"] = 0.45
		},
		["cmn_impact_tp05_00__grain"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 30
				}
			}
		},
		["cmn_impact_tp05_00__glow"] = {
			["opacity"] = 0.6
		}
	},
	["shots"] = {
		["hitOnTarget"] = true
	}
}

