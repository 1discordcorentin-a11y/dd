-- oink.industries
-- lua source: lua/zapcf/data/za0304.lua
return {
	["key"] = "za0304",
	["pcf"] = "particles/zapcf_za0304_238141.pcf",
	["systems"] = {
		["cmn_hit_medium__line"] = {
			["system"] = "zapcf_za0304_238141_cmn_hit_medium__line",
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
		["cmn_impact_tp00_00__shock"] = {
			["system"] = "zapcf_za0304_238141_cmn_impact_tp00_00__shock",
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
		["cmn_impact_tp00_00__shock02"] = {
			["system"] = "zapcf_za0304_238141_cmn_impact_tp00_00__shock02",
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
		["cmn_impact_tp00_00__grain"] = {
			["system"] = "zapcf_za0304_238141_cmn_impact_tp00_00__grain",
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
		["cmn_impact_tp00_00__glow"] = {
			["halo"] = {
				["material"] = "zapcf/za0304/cmn_impact_tp00_00__glow_238141",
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
		["ew0304_impact__shock05_burst"] = {
			["system"] = "zapcf_za0304_238141_ew0304_impact__shock05_burst",
			["follow"] = 1,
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
		["ew0304_impact__flow01"] = {
			["opacity"] = 0.2
		},
		["ew0304_bullet__ring01"] = {
			["fields"] = {
				["Emission"] = {
					["Duration"] = 88
				}
			},
			["material"] = "zapcf/za0304/ew0304_bullet__ring01_238141"
		},
		["ew0304_bullet__ring01_s"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleY"] = 0.7
				},
				["Emission"] = {
					["Duration"] = 82
				}
			}
		},
		["ew0304_bullet__shock02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 0.7,
					["Duration"] = 92
				},
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.33,
					["ScaleY"] = 1.7,
					["ScaleZ"] = 0.33
				}
			},
			["material"] = "zapcf/za0304/ew0304_bullet__shock02_238141"
		},
		["ew0304_bullet__shock03_white"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 0.9,
					["Duration"] = 92
				},
				["ShapeInfo"] = {
					["DivideEmit"] = 1
				},
				["ParticleScale"] = {
					["ScaleX"] = 0.06,
					["ScaleY"] = 1.7
				}
			}
		},
		["ew0304_impact__shockring01"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 3.2,
					["ScaleY"] = 1.8,
					["ScaleZ"] = 3.2
				}
			},
			["material"] = "zapcf/za0304/ew0304_impact__shockring01_238141"
		},
		["ew0304_impact__shock05_burst"] = {
			["fields"] = {
				["ParticleScale"] = {
					["ScaleX"] = 0.35,
					["ScaleY"] = 1.2,
					["ScaleZ"] = 0.35
				}
			},
			["material"] = "zapcf/za0304/ew0304_impact__shock05_burst_238141"
		},
		["ew0304_impact__shock06_white"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 0.5
				},
				["ShapeInfo"] = {
					["DivideEmit"] = 1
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
			["material"] = "zapcf/za0304/cmn_hit_medium__back_238141"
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
		["cmn_impact_tp00_00__shock"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 2.0
				},
				["ShapeInfo"] = {
					["VolumeSurfacePosRand"] = 0.14
				},
				["ParticleVelocity"] = {
					["VelRandom"] = 15.0,
					["XZDiffusion"] = 0.1
				},
				["ParticleData"] = {
					["Life"] = 12,
					["LifeRandom"] = 15
				}
			}
		},
		["cmn_impact_tp00_00__shock02"] = {
			["fields"] = {
				["Emission"] = {
					["Rate"] = 1.0
				}
			},
			["opacity"] = 0.45
		},
		["cmn_impact_tp00_00__grain"] = {
			["fields"] = {
				["ParticleData"] = {
					["Life"] = 30
				}
			}
		},
		["cmn_impact_tp00_00__glow"] = {
			["opacity"] = 0.6
		}
	},
	["shots"] = {
		["hitOnTarget"] = true
	}
}

