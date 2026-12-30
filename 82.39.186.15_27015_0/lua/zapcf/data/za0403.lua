-- oink.industries
-- lua source: lua/zapcf/data/za0403.lua
return {
	["key"] = "za0403",
	["pcf"] = "particles/zapcf_za0403_239467.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0403_239467_cmn_hit_medium__line",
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
		["cmn_hit_strong__back"] = {
			["halo"] = {
				["lift"] = 1.0,
				["front"] = true,
				["material"] = "zapcf/za0403/cmn_hit_strong__back_239467",
				["birth"] = 6.0,
				["life"] = 10.0,
				["width"] = 3.2,
				["height"] = 3.2,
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
			["fadeAlpha"] = 0,
			["fadeEmit"] = 1,
			["fadeTime"] = 10,
			["scaleFade"] = false
		},
		["cmn_hit_strong__ring"] = {
			["system"] = "zapcf_za0403_239467_cmn_hit_strong__ring",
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
		["cmn_impact_tp02_00__shock"] = {
			["system"] = "zapcf_za0403_239467_cmn_impact_tp02_00__shock",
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
		["cmn_impact_tp02_00__shock02"] = {
			["system"] = "zapcf_za0403_239467_cmn_impact_tp02_00__shock02",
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
		["cmn_impact_tp02_00__grain"] = {
			["system"] = "zapcf_za0403_239467_cmn_impact_tp02_00__grain",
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
		["cmn_impact_tp02_00__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0403/cmn_impact_tp02_00__glow_239467",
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
		["cmn_muzzle_tp02_00__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0403/cmn_muzzle_tp02_00__glow_239467",
				["birth"] = 0.0,
				["life"] = 24.0,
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
		["cmn_muzzle_tp02_00__flash"] = {
			["system"] = "zapcf_za0403_239467_cmn_muzzle_tp02_00__flash",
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
		["cmn_muzzle_tp02_00__shock"] = {
			["system"] = "zapcf_za0403_239467_cmn_muzzle_tp02_00__shock",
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
		["cmn_muzzle_tp02_00__grain"] = {
			["system"] = "zapcf_za0403_239467_cmn_muzzle_tp02_00__grain",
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
		["ew0403_bullet__move"] = {
			["system"] = "zapcf_za0403_239467_ew0403_bullet__move",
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
		["cmn_hit_strong__line_big"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.9
				}
			}
		},
		["cmn_hit_strong__line"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.55
				}
			}
		},
		["cmn_hit_strong__ring"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 12
				},
				["ParticleData"] = {
					["Life"] = 10,
					["BillboardType"] = 0
				},
				["ParticleScale"] = {
					["ScaleX"] = 4.0,
					["ScaleY"] = 4.0,
					["ScaleZ"] = 4.0
				}
			}
		},
		["cmn_hit_strong__back"] = {
			["fields"] = {
				["Emission"] = {
					["Start"] = 6
				},
				["ParticleData"] = {
					["Life"] = 10
				},
				["ParticleScale"] = {
					["ScaleX"] = 3.2,
					["ScaleY"] = 3.2,
					["ScaleZ"] = 3.2
				}
			}
		},
		["ew0403_bullet__wing_main"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.75,
					["ScaleY"] = 1.75,
					["ScaleZ"] = 1.75
				}
			}
		},
		["ew0403_bullet__wing_main_yoin1"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.75,
					["ScaleY"] = 1.75,
					["ScaleZ"] = 1.75
				},
				["ParticleData"] = {
					["Life"] = 14
				}
			}
		},
		["ew0403_bullet__wing_main_yoin2"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 1.75,
					["ScaleY"] = 1.75,
					["ScaleZ"] = 1.75
				},
				["ParticleData"] = {
					["Life"] = 14
				}
			},
			["material"] = "zapcf/za0403/ew0403_bullet__wing_main_yoin2_239467"
		},
		["ew0403_bullet__wind_line"] = {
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
			["material"] = "zapcf/za0403/cmn_hit_medium__back_239467"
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
		["cmn_impact_tp02_00__shock"] = {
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
		["cmn_impact_tp02_00__shock02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0
				}
			},
			["opacity"] = 0.45
		},
		["cmn_impact_tp02_00__grain"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 30
				}
			}
		},
		["cmn_impact_tp02_00__glow"] = {
			["opacity"] = 0.6
		}
	}
}

