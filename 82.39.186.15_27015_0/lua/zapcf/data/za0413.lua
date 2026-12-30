-- oink.industries
-- lua source: lua/zapcf/data/za0413.lua
return {
	["key"] = "za0413",
	["pcf"] = "particles/zapcf_za0413_430727.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0413_430727_cmn_hit_medium__line",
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
		["ew0413_bullet__bird_base"] = {
			["halo"] = {
				["material"] = "zapcf/za0413/ew0413_bullet__bird_base_430727",
				["birth"] = 3.0,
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
				["cols"] = 4,
				["rows"] = 4,
				["frames"] = 16,
				["soft"] = 0.5,
				["opacity"] = 1.0,
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 1,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0413_bullet__smoke"] = {
			["system"] = "zapcf_za0413_430727_ew0413_bullet__smoke",
			["follow"] = 1,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 1,
			["premult"] = true,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0413_bullet__grain03"] = {
			["system"] = "zapcf_za0413_430727_ew0413_bullet__grain03",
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
		["ew0413_bullet__ware_01"] = {
			["system"] = "zapcf_za0413_430727_ew0413_bullet__ware_01",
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
		["ew0413_bullet__grain02"] = {
			["system"] = "zapcf_za0413_430727_ew0413_bullet__grain02",
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["continuous"] = 1,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = false
		},
		["ew0413_bullet__grain03_Copy1"] = {
			["system"] = "zapcf_za0413_430727_ew0413_bullet__grain03_Copy1",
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
		["ew0413_impact__shock"] = {
			["system"] = "zapcf_za0413_430727_ew0413_impact__shock",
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
		["ew0413_impact__grain_01"] = {
			["system"] = "zapcf_za0413_430727_ew0413_impact__grain_01",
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
		["ew0413_impact__grain_02"] = {
			["system"] = "zapcf_za0413_430727_ew0413_impact__grain_02",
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
		["ew0413_impact__glow"] = {
			["halo"] = {
				["front"] = true,
				["material"] = "zapcf/za0413/ew0413_impact__glow_430727",
				["birth"] = 0.0,
				["life"] = 30.0,
				["width"] = 9.0,
				["height"] = 9.0,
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
				["soft"] = 0.2,
				["opacity"] = 1.0,
				["near"] = 5.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0413_muzzle__core"] = {
			["system"] = "zapcf_za0413_430727_ew0413_muzzle__core",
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
		["ew0413_muzzle__grain"] = {
			["system"] = "zapcf_za0413_430727_ew0413_muzzle__grain",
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
		["ew0413_muzzle__shock_behind"] = {
			["system"] = "zapcf_za0413_430727_ew0413_muzzle__shock_behind",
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
		["ew0413_muzzle__T15_glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0413/ew0413_muzzle__t15_glow_430727",
				["birth"] = 0.0,
				["life"] = 20.0,
				["width"] = 6.3,
				["height"] = 6.3,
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
				["soft"] = 3.0,
				["opacity"] = 1.0,
				["near"] = 5.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0413_muzzle__T15_ray"] = {
			["system"] = "zapcf_za0413_430727_ew0413_muzzle__T15_ray",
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
		["ew0413_muzzle__T15_tubu_s"] = {
			["system"] = "zapcf_za0413_430727_ew0413_muzzle__T15_tubu_s",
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
		["ew0413_muzzle__cross"] = {
			["system"] = "zapcf_za0413_430727_ew0413_muzzle__cross",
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
		["ew0413_muzzle__ring_Copy1"] = {
			["system"] = "zapcf_za0413_430727_ew0413_muzzle__ring_Copy1",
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
		["ew0413_muzzle__line"] = {
			["system"] = "zapcf_za0413_430727_ew0413_muzzle__line",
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
		["ew0413_start__dust"] = {
			["system"] = "zapcf_za0413_430727_ew0413_start__dust",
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
		["ew0413_start__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0413/ew0413_start__glow_430727",
				["birth"] = 0.0,
				["life"] = 20.0,
				["width"] = 6.3,
				["height"] = 6.3,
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
				["soft"] = 3.0,
				["opacity"] = 1.0,
				["near"] = 5.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		}
	},
	["tweaks"] = {
		["ew0413_bullet__bird_rim"] = {
			["off"] = true
		},
		["ew0413_bullet__bird_add"] = {
			["fields"] = {
				["EmitterInfo"] = {
					["RotateX"] = 0.5
				}
			},
			["opacity"] = 0.6
		},
		["ew0413_bullet__bird_rim_2"] = {
			["fields"] = {
				["EmitterInfo"] = {
					["RotateX"] = 0.5
				}
			}
		},
		["ew0413_bullet__bird_base"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 3,
					["ScaleY"] = 3,
					["ScaleZ"] = 3
				},
				["ParticleData"] = {
					["Life"] = 36
				},
				["Emission"] = {
					["Start"] = 3
				}
			}
		},
		["ew0413_impact__glow"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 9,
					["ScaleY"] = 9
				},
				["ParticleData"] = {
					["Life"] = 30
				}
			}
		},
		["ew0413_bullet__side"] = {
			["fields"] = {
				["EmitterInfo"] = {
					["TransY"] = 1.6
				}
			}
		},
		["ew0413_start__side_start"] = {
			["fields"] = {
				["EmitterInfo"] = {
					["TransY"] = 1.6
				}
			}
		},
		["ew0413_impact__grain_01"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 14
				}
			}
		},
		["ew0413_end__line"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 10
				}
			}
		},
		["ew0413_end__grain"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 30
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
			["material"] = "zapcf/za0413/cmn_hit_medium__back_430727"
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

