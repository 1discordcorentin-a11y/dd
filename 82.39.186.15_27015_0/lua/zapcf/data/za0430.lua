-- oink.industries
-- lua source: lua/zapcf/data/za0430.lua
return {
	["key"] = "za0430",
	["pcf"] = "particles/zapcf_za0430_239704.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0430_239704_cmn_hit_medium__line",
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
		["cmn_hit_strong__line_big"] = {
			["system"] = "zapcf_za0430_239704_cmn_hit_strong__line_big",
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
		["cmn_hit_strong__line"] = {
			["system"] = "zapcf_za0430_239704_cmn_hit_strong__line",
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
		["cmn_impact_tp08_00__shock"] = {
			["system"] = "zapcf_za0430_239704_cmn_impact_tp08_00__shock",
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
		["cmn_impact_tp08_00__shock02"] = {
			["system"] = "zapcf_za0430_239704_cmn_impact_tp08_00__shock02",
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
		["cmn_impact_tp08_00__grain"] = {
			["system"] = "zapcf_za0430_239704_cmn_impact_tp08_00__grain",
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
		["cmn_impact_tp08_00__glow"] = {
			["halo"] = {
				["lift"] = 1.5,
				["material"] = "zapcf/za0430/cmn_impact_tp08_00__glow_239704",
				["birth"] = 0.0,
				["life"] = 26.0,
				["width"] = 4.0,
				["height"] = 4.0,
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
		["cmn_ready_foot_tp08_01__uni_Copy1"] = {
			["system"] = "zapcf_za0430_239704_cmn_ready_foot_tp08_01__uni_Copy1",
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
		["ew0430_bullet__core"] = {
			["halo"] = {
				["material"] = "zapcf/za0430/ew0430_bullet__core_239704",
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
		["ew0430_bullet__grain_01"] = {
			["system"] = "zapcf_za0430_239704_ew0430_bullet__grain_01",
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
		["ew0430_bullet__grain_02"] = {
			["system"] = "zapcf_za0430_239704_ew0430_bullet__grain_02",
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
		["ew0430_charge__glow"] = {
			["halo"] = {
				["lift"] = 1.6,
				["material"] = "zapcf/za0430/ew0430_charge__glow_239704",
				["birth"] = 0.0,
				["life"] = 40.0,
				["width"] = 3.4,
				["height"] = 3.4,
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
		["ew0430_charge__core_02"] = {
			["halo"] = {
				["material"] = "zapcf/za0430/ew0430_charge__core_02_239704",
				["birth"] = 0.0,
				["life"] = 40.0,
				["width"] = 3.0,
				["height"] = 3.0,
				["keys"] = {
					[1] = {
						[1] = 0.0,
						[2] = 0.0,
						[3] = 0.0
					},
					[2] = {
						[1] = 0.8,
						[2] = 1.75,
						[3] = 1.75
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
				["near"] = 0.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = true
		},
		["ew0430_charge__grain_01"] = {
			["system"] = "zapcf_za0430_239704_ew0430_charge__grain_01",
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
		["ew0430_charge__grain_02"] = {
			["system"] = "zapcf_za0430_239704_ew0430_charge__grain_02",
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
		["ew0430_charge__ray"] = {
			["system"] = "zapcf_za0430_239704_ew0430_charge__ray",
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
		["ew0430_charge__line"] = {
			["system"] = "zapcf_za0430_239704_ew0430_charge__line",
			["follow"] = 2,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 0,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		},
		["ew0430_end__spark"] = {
			["system"] = "zapcf_za0430_239704_ew0430_end__spark",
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
		["ew0430_end__grain"] = {
			["system"] = "zapcf_za0430_239704_ew0430_end__grain",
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
		["ew0430_muzzle__glow"] = {
			["halo"] = {
				["lift"] = 0.6,
				["material"] = "zapcf/za0430/ew0430_muzzle__glow_239704",
				["birth"] = 0.0,
				["life"] = 20.0,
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
				["near"] = 3.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["ew0430_muzzle__shock"] = {
			["system"] = "zapcf_za0430_239704_ew0430_muzzle__shock",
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
		["ew0430_muzzle__core"] = {
			["halo"] = {
				["material"] = "zapcf/za0430/ew0430_muzzle__core_239704",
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
				["opacity"] = 1.0,
				["near"] = 5.0
			},
			["follow"] = 0,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = true
		},
		["ew0430_muzzle__grain"] = {
			["system"] = "zapcf_za0430_239704_ew0430_muzzle__grain",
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
		["ew0430_muzzle__line"] = {
			["system"] = "zapcf_za0430_239704_ew0430_muzzle__line",
			["follow"] = 2,
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 0,
			["continuous"] = 0,
			["premult"] = false,
			["infinite"] = false,
			["scaleFade"] = false,
			["camCp"] = true
		}
	},
	["tweaks"] = {
		["ew0430_charge__glow"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 3.4,
					["ScaleY"] = 3.4
				}
			},
			["opacity"] = 1.0
		},
		["ew0430_charge__ray"] = {
			["opacity"] = 1.0
		},
		["ew0430_muzzle__glow"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 4.2,
					["ScaleY"] = 4.2
				}
			}
		},
		["cmn_impact_tp08_00__glow"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 4.0,
					["ScaleY"] = 4.0
				},
				["ParticleData"] = {
					["Life"] = 26
				}
			},
			["opacity"] = 1.0
		},
		["cmn_hit_strong__line"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.28
				}
			}
		},
		["ew0430_end__grain"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 4.0
				},
				["ParticleData"] = {
					["Life"] = 20
				}
			}
		},
		["ew0430_muzzle__grain"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 5.0
				},
				["ParticleData"] = {
					["Life"] = 30
				}
			}
		},
		["cmn_impact_tp08_00__grain"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 5.0
				},
				["ParticleData"] = {
					["Life"] = 22
				}
			}
		},
		["cmn_hit_strong__main_impact"] = {
			["material"] = "zapcf/za0430/cmn_hit_strong__main_impact_239704"
		},
		["cmn_hit_strong__back"] = {
			["off"] = true
		},
		["cmn_hit_strong__main_back"] = {
			["material"] = "zapcf/za0430/cmn_hit_strong__main_back_239704"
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
			["material"] = "zapcf/za0430/cmn_hit_medium__back_239704"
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
		["cmn_impact_tp08_00__shock"] = {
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
		["cmn_impact_tp08_00__shock02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0
				}
			},
			["opacity"] = 0.45
		},
		["ew0430_bullet__glow"] = {
			["opacity"] = 0.45
		},
		["ew0430_bullet__grain_01"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 4.0
				}
			}
		},
		["ew0430_bullet__grain_02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 4.0
				}
			}
		},
		["ew0430_charge__grain_01"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 6.0
				}
			}
		},
		["ew0430_charge__grain_02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 6.0
				}
			}
		},
		["ew0430_end__glow"] = {
			["opacity"] = 0.45
		}
	},
	["shots"] = {
		["hitOnTarget"] = true
	}
}

