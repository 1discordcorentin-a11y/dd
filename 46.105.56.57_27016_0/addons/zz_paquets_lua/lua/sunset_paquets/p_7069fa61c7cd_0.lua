-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_7069fa61c7cd.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_moatweaponskin.lua",[=[
ashop.RegisterPremade("Moat Weapon Skins", {
    requireWorkshop = "",

    objectTypes = {
        {
            "WeaponSkins",
            // {} metadatas,
        }
    },

    items = {
        {
            metadata = {"akulla/weaponskins/animated_101"},
            name = "Electric Marble",
            rendering = 1
        },

        {
            metadata = {"akulla/weaponskins/animated_102"},
            name = "Royal Black",
            rendering = 1
        },

        {
            name = "Extinction",
            metadata = {"akulla/weaponskins/animated_103"},
            rendering = 1
        },

        {
            name = "California Fever",
            metadata = {"akulla/weaponskins/animated_104"},
            rendering = 1
        },

        {
            name = "BOO!",
            metadata = {"akulla/weaponskins/animated_105"},
            rendering = 1
        },

        {
            name = "Splash!",
            metadata = {"akulla/weaponskins/animated_106"},
            rendering = 1
        },

        {
            name = "Fishy",
            metadata = {"akulla/weaponskins/animated_107"},
            rendering = 1
        },

        {
            name = "Geometrical Graffiti",
            metadata = {"akulla/weaponskins/animated_108"},
            rendering = 1
        },

        {
            name = "Crushin Love",
            metadata = {"akulla/weaponskins/animated_109"},
            rendering = 1
        },

        {
            name = "Valorant Is Better",
            metadata = {"akulla/weaponskins/animated_110"},
            rendering = 1
        },

        {
            name = "Hope",
            metadata = {"akulla/weaponskins/animated_112"},
            rendering = 1
        },

        {
            name = "Phasing",
            metadata = {"akulla/weaponskins/animated_113"},
            rendering = 1
        },

        {
            name = "Rainbow Notch",
            metadata = {"akulla/weaponskins/animated_114"},
            rendering = 1
        },

        {
            name = "Air Food",
            metadata = {"akulla/weaponskins/animated_115"},
            rendering = 1
        },

        {
            name = "A Long Snake",
            metadata = {"akulla/weaponskins/animated_116"},
            rendering = 1
        },

        {
            name = "Tsunami",
            metadata = {"akulla/weaponskins/animated_117"},
            rendering = 1
        },

        {
            name = "Fantasy Nature",
            metadata = {"akulla/weaponskins/animated_118"},
            rendering = 1
        },

        {
            name = "Nippon",
            metadata = {"akulla/weaponskins/animated_119"},
            rendering = 1
        },

        {
            name = "Penguin",
            metadata = {"akulla/weaponskins/animated_120"},
            rendering = 1
        },

        {
            name = "Orange Spam",
            metadata = {"akulla/weaponskins/animated_121"},
            rendering = 1
        },

        {
            name = "Lean Waves",
            metadata = {"akulla/weaponskins/static_101"},
            rendering = 1
        },

        {
            name = "Lean Waves",
            metadata = {"akulla/weaponskins/static_101"},
            rendering = 1
        },

        {
            name = "Rainbow Vomit",
            metadata = {"akulla/weaponskins/static_102"},
            rendering = 1
        },

        {
            name = "Colorful",
            metadata = {"akulla/weaponskins/static_103"},
            rendering = 1
        },

        {
            name = "Blue Rock",
            metadata = {"akulla/weaponskins/static_104"},
            rendering = 1
        },

        {
            name = "Red Exhaust",
            metadata = {"akulla/weaponskins/static_105"},
            rendering = 1
        },

        {
            name = "Pastel",
            metadata = {"akulla/weaponskins/static_106"},
            rendering = 1
        },

        {
            name = "Foliages",
            metadata = {"akulla/weaponskins/static_107"},
            rendering = 1
        },

        {
            name = "Pixels",
            metadata = {"akulla/weaponskins/static_108"},
            rendering = 1
        },

        {
            name = "Space Explosion",
            metadata = {"akulla/weaponskins/static_109"},
            rendering = 1
        },

        {
            name = "Feline",
            metadata = {"akulla/weaponskins/static_110"},
            rendering = 1
        },

        {
            name = "Neon",
            metadata = {"akulla/weaponskins/static_111"},
            rendering = 1
        },

        {
            name = "Gaia",
            metadata = {"akulla/weaponskins/static_112"},
            rendering = 1
        },

        {
            name = "Hypno",
            metadata = {"akulla/weaponskins/static_113"},
            rendering = 1
        },

        {
            name = "Chill Bubbles",
            metadata = {"akulla/weaponskins/static_114"},
            rendering = 1
        },

        {
            name = "Lava",
            metadata = {"akulla/weaponskins/static_115"},
            rendering = 1
        },

        {
            name = "Mint",
            metadata = {"akulla/weaponskins/static_116"},
            rendering = 1
        },

        {
            name = "Magikarp",
            metadata = {"akulla/weaponskins/static_117"},
            rendering = 1
        },

        {
            name = "Cosmos",
            metadata = {"akulla/weaponskins/static_118"},
            rendering = 1
        },

        {
            name = "Yellow Flowers",
            metadata = {"akulla/weaponskins/static_119"},
            rendering = 1
        },

        {
            name = "Yellow Bricks",
            metadata = {"akulla/weaponskins/static_120"},
            rendering = 1
        },

        {
            name = "Yellow/Pink",
            metadata = {"akulla/weaponskins/static_121"},
            rendering = 1
        },

        {
            name = "Neon Storm",
            metadata = {"akulla/weaponskins/static_122"},
            rendering = 1
        },

        {
            name = "Purple Interior",
            metadata = {"akulla/weaponskins/static_123"},
            rendering = 1
        },

        {
            name = "Savane Foliage",
            metadata = {"akulla/weaponskins/static_124"},
            rendering = 1
        },

        {
            name = "Neon Impulse",
            metadata = {"akulla/weaponskins/static_125"},
            rendering = 1
        },

        {
            name = "Windy",
            metadata = {"akulla/weaponskins/static_126"},
            rendering = 1
        },

        {
            name = "Window",
            metadata = {"akulla/weaponskins/static_127"},
            rendering = 1
        },

        {
            name = "Yellow Explosion",
            metadata = {"akulla/weaponskins/static_128"},
            rendering = 1
        },

        {
            name = "Rainbow Road",
            metadata = {"akulla/weaponskins/static_129"},
            rendering = 1
        },

        {
            name = "Orange Camo",
            metadata = {"akulla/weaponskins/static_130"},
            rendering = 1
        },

        {
            name = "Crossed Camo",
            metadata = {"akulla/weaponskins/static_131"},
            rendering = 1
        },

        {
            name = "Cold Geometric",
            metadata = {"akulla/weaponskins/static_132"},
            rendering = 1
        },

        {
            name = "Fly",
            metadata = {"akulla/weaponskins/static_133"},
            rendering = 1
        },

        {
            name = "Fire",
            metadata = {"akulla/weaponskins/static_134"},
            rendering = 1
        },

        {
            name = "Green Cut",
            metadata = {"akulla/weaponskins/static_135"},
            rendering = 1
        },

        {
            name = "Cyberpunk",
            metadata = {"akulla/weaponskins/static_136"},
            rendering = 1
        },

        {
            name = "COMING4YOU",
            metadata = {"akulla/weaponskins/static_137"},
            rendering = 1
        },

        {
            name = "Lost",
            metadata = {"akulla/weaponskins/static_138"},
            rendering = 1
        },

        {
            name = "A Orange Camo",
            metadata = {"akulla/weaponskins/static_139"},
            rendering = 1
        },

        {
            name = "Infinite Cos",
            metadata = {"akulla/weaponskins/static_140"},
            rendering = 1
        },

        {
            name = "Squared",
            metadata = {"akulla/weaponskins/static_141"},
            rendering = 1
        },

        {
            name = "Psycho",
            metadata = {"akulla/weaponskins/static_142"},
            rendering = 1
        },

        {
            name = "Cyberware",
            metadata = {"akulla/weaponskins/static_143"},
            rendering = 1
        },
    }
})]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_naruto.lua",[=[
ashop.RegisterPremade("Naruto", {
        requireWorkshop = "114195906",

        objectTypes = {
            {
                "Wearables",
                {"ValveBiped.Bip01_Head1"},
                "Facemask"
            },

            {
                "Wearables",
                {"ValveBiped.Bip01_Head1"},
                "Hat"
            },
        },

        items = {
            {
                name = "Anbu Mask",
                rendering = 1,
                metadata = {
                    [1] = 'models/naruto/props/anbumask.mdl',
                    [3] = Vector(-2.0625, -3.71875, -0.21875),
                    [4] = Angle(180, -0.25, 90.40625),
                },
            },

            {
                name = "Oinin Mask",
                rendering = 1,
                metadata = {
                    [1] = 'models/naruto/props/oininmask.mdl',
                    [3] = Vector(-2.0625, -3.71875, -0.21875),
                    [4] = Angle(180, 89.84375, 89.84375),
                },
            },

            {
                name = "Hokage",
                rendering = 2,
                metadata = {
                    [1] = 'models/naruto/props/kagehat.mdl',
                    [3] = Vector(-2.21875, -1.90625, -0.0625),
                    [4] = Angle(180, 12.1875, 89.84375),
                    [11] = 0,
                },
            },

            {
                name = "Kazekage",
                rendering = 2,
                metadata = {
                    [1] = 'models/naruto/props/kagehat.mdl',
                    [3] = Vector(-2.21875, -1.90625, -0.0625),
                    [4] = Angle(180, 12.1875, 89.84375),
                    [11] = 1,
                },
            },

            {
                name = "Mizukage",
                rendering = 2,
                metadata = {
                    [1] = 'models/naruto/props/kagehat.mdl',
                    [3] = Vector(-2.21875, -1.90625, -0.0625),
                    [4] = Angle(180, 12.1875, 89.84375),
                    [11] = 2,
                },
            },

            {
                name = "Tsuchikage",
                rendering = 2,
                metadata = {
                    [1] = 'models/naruto/props/kagehat.mdl',
                    [3] = Vector(-2.21875, -1.90625, -0.0625),
                    [4] = Angle(180, 12.1875, 89.84375),
                    [11] = 3,
                },
            },

            {
                name = "Raikage",
                rendering = 2,
                metadata = {
                    [1] = 'models/naruto/props/kagehat.mdl',
                    [3] = Vector(-2.21875, -1.90625, -0.0625),
                    [4] = Angle(180, 12.1875, 89.84375),
                    [11] = 4,
                },
            },

            {
                name = "Ninja Headband",
                rendering = 2,
                metadata = {
                    [1] = 'models/naruto/props/headband.mdl',
                    [3] = Vector(3.375, 0.40625, -0.0625),
                    [4] = Angle(180, 103.4375, 90.40625),
                },
            },
        }
    }
)]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_piratehat.lua",[=[
ashop.RegisterPremade("Pirate Hat", {
        requireWorkshop = "351194925",

        objectTypes = {
            {
                "Wearables",
                {"ValveBiped.Bip01_Head1"},
                "Hat"
            },
        },

        items = {
            {
                name = "Pirate Hat",
                rendering = 1,
                metadata = {
                    [1] = 'models/piratehat/piratehat.mdl',
                    [3] = Vector(5.03125, 0.0625, 0.21875),
                    [4] = Angle(180, -70.3125, -90.40625),
                },
            },
        }
    }
)]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_respirator.lua",[=[
ashop.RegisterPremade("Respirator", {
        requireWorkshop = "939706836",

        objectTypes = {
            {
                "Wearables",
                {"ValveBiped.Bip01_Head1"},
                "Facemask"
            },
        },

        items = {
            {
                name = "Respirator",
                rendering = 1,
                metadata = {
                    [1] = 'models/mgsv/gear/venom_respirator.mdl',
                    [3] = Vector(1.40625, -2.875, -0.21875),
                    [4] = Angle(180, 109.9375, 89.84375),
                    [10] = false,
                    [11] = 0,
                },
            },
        }
    }
)]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_rpsafeanims.lua",[=[
ashop.RegisterPremade("wOs RP-Safe Anims", {
    requireWorkshop = "3060662332",

    objectTypes = {
        {
            "Taunts",
        }
    },

    items = {
        {
            metadata={ true, 'timeout', true, nil,nil, 0.65},
            name='Timeout',
            rendering=1,
        },
        {
            metadata={ true, 'laugh', true, nil,nil, 0.65},
            name='Laugh',
            rendering=1,
        },
        {
            metadata={ true, 'regal_wave', true, nil,nil, 0.65},
            name='Shy Hello',
            rendering=1,
        },
        {
            metadata={ true, 'yayexcited', true,nil, 0.65},
            name='Excited',
            rendering=1,
        },
        {
            metadata={ true, 'disagree', true,nil, 0.65},
            name='No',
            rendering=1,
        },
        {
            metadata={ true, 'facepalm', true,nil, 0.65},
            name='Facepalm',
            rendering=1,
        },
        {
            metadata={ true, 'happy_wave', true,nil, 0.65},
            name='Happy Wave',
            rendering=1,
        },
        {
            metadata={ true, 'golfclap', true,nil, 0.65},
            name='Clap',
            rendering=1,
        },
        {
            metadata={ true, 'holdonaminute', true,nil, 0.65},
            name='Hold on a minute',
            rendering=1,
        },
        {
            metadata={ true, 'burpee', true,nil, 0.65},
            name='Burpies',
            rendering=1,
        },
        {
            metadata={ true, 'salute', true,nil, 0.65},
            name='Salute',
            rendering=1,
        },
        {
            metadata={ true, 'jumpingjack', true,nil, 0.65},
            name='Jumping Jack',
            rendering=1,
        },
        {
            metadata={ true, 'wos_jedi_grossbow', true,nil, 0.65},
            name='Respect Salute',
            rendering=1,
        },
        {
            metadata={ true, 'shadowboxer', true,nil, 0.65},
            name='Shadow Boxer',
            rendering=1,
        },
        {
            metadata={ true, 'wos_l4d_incap_onehand', true,nil, 0.65},
            name='Damaged',
            rendering=1,
        },
    }
})]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_simsbob.lua",[=[
ashop.RegisterPremade("Sims Bob", {
        requireWorkshop = "320256431",

        objectTypes = {
            {
                "Wearables",
                {"ValveBiped.Bip01_Head1"},
                "Hat"
            },
        },

        items = {
            {
                name = "Sims Green",
                rendering = 1,
                metadata = {
                    [1] = 'models/griim/sims/plumbob.mdl',
                    [3] = Vector(18.15625, 4.375, -1.0625),
                    [4] = Angle(0.25, -74.65625, -89.84375),
                    [7] = Vector(0.46875, 0.46875, 0.46875),
                    [9] = Color(0, 255, 0),
                },
            },

            {
                name = "Sims Red",
                rendering = 1,
                metadata = {
                    [1] = 'models/griim/sims/plumbob.mdl',
                    [3] = Vector(18.15625, 4.375, -1.0625),
                    [4] = Angle(0.25, -74.65625, -89.84375),
                    [7] = Vector(0.46875, 0.46875, 0.46875),
                    [9] = Color(255, 35, 39),
                },
            },

            {
                name = "Sims Blue",
                rendering = 1,
                metadata = {
                    [1] = 'models/griim/sims/plumbob.mdl',
                    [3] = Vector(18.15625, 4.375, -1.0625),
                    [4] = Angle(0.25, -74.65625, -89.84375),
                    [7] = Vector(0.46875, 0.46875, 0.46875),
                    [9] = Color(41, 57, 198),
                },
            },
    }
})]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_splatoonhead.lua",[=[
ashop.RegisterPremade("Splatoon Hats", {
        requireWorkshop = "889681148",

        objectTypes = {
            {
                "Wearables",
                {"ValveBiped.Bip01_Head1"},
                "Hat"
            }
        },
        items = {
            {
                rendering = 1,
                name = "Power mask",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/amiibo/power_mask/power_mask.mdl',
                }
            },
            {
                rendering = 1,
                name = "Samurai helmet",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/amiibo/samurai_helmet/samurai_helmet.mdl',
                }
            },
            {
                rendering = 1,
                name = "Octopus hairclip female",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/amiibo/squid_hairclip/octopus_hairclip_female.mdl',
                }
            },
            {
                rendering = 1,
                name = "Squid hairclip female",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/amiibo/squid_hairclip/squid_hairclip_female.mdl',
                }
            },
            {
                rendering = 1,
                name = "Squid hairclip female alt",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/amiibo/squid_hairclip/squid_hairclip_female_alt.mdl',
                }
            },
            {
                rendering = 1,
                name = "Squid hairclip male",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/amiibo/squid_hairclip/squid_hairclip_male.mdl',
                }
            },
            {
                rendering = 1,
                name = "Squid hairclip male alt",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/amiibo/squid_hairclip/squid_hairclip_male_alt.mdl',
                }
            },
            {
                rendering = 1,
                name = "Bandanas female",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/bandanas/bandanas_female.mdl',
                }
            },
            {
                rendering = 1,
                name = "Bandanas male",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/bandanas/bandanas_male.mdl',
                }
            },
            {
                rendering = 1,
                name = "Beanies",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/beanies/beanies/beanies.mdl',
                }
            },
            {
                rendering = 1,
                name = "Bobble hats",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/beanies/bobble_hats/bobble_hats.mdl',
                }
            },
            {
                rendering = 1,
                name = "Squid nordic",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/beanies/squid_nordic/squid_nordic.mdl',
                }
            },
            {
                rendering = 1,
                name = "Squid nordic no goggles",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/beanies/squid_nordic/squid_nordic_no_goggles.mdl',
                }
            },
            {
                rendering = 1,
                name = "Baseball caps",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/caps/baseball_caps/baseball_caps.mdl',
                }
            },
            {
                rendering = 1,
                name = "Basketball caps",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/caps/basketball_caps/basketball_caps.mdl',
                }
            },
            {
                rendering = 1,
                name = "Mesh caps",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/caps/mesh_caps/mesh_caps.mdl',
                }
            },
            {
                rendering = 1,
                name = "18k aviators",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/glasses/18k_aviators/18k_aviators.mdl',
                }
            },
            {
                rendering = 1,
                name = "Arrowbands",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/glasses/arrowbands/arrowbands.mdl',
                }
            },
            {
                rendering = 1,
                name = "Full moon glasses",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/glasses/full_moon_glasses/full_moon_glasses.mdl',
                }
            },
            {
                rendering = 1,
                name = "Octoglasses",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/glasses/octoglasses/octoglasses.mdl',
                }
            },
            {
                rendering = 1,
                name = "Retro specs",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/glasses/retro_specs/retro_specs.mdl',
                }
            },
            {
                rendering = 1,
                name = "Shades",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/glasses/shades/shades.mdl',
                }
            },
            {
                rendering = 1,
                name = "Pilot goggles",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/goggles/pilot_goggles/pilot_goggles.mdl',
                }
            },
            {
                rendering = 1,
                name = "Snorkel mask",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/goggles/snorkel_mask/snorkel_mask.mdl',
                }
            },
            {
                rendering = 1,
                name = "Splash goggles",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/goggles/splash_goggles/splash_goggles.mdl',
                }
            },
            {
                rendering = 1,
                name = "Stealth goggles",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/goggles/stealth_goggles/stealth_goggles.mdl',
                }
            },
            {
                rendering = 1,
                name = "Stealth goggles beta",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/goggles/stealth_goggles/stealth_goggles_beta.mdl',
                }
            },
            {
                rendering = 1,
                name = "Soccer headband female",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/headbands/soccer_headband/soccer_headband_female.mdl',
                }
            },
            {
                rendering = 1,
                name = "Soccer headband male",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/headbands/soccer_headband/soccer_headband_male.mdl',
                }
            },
            {
                rendering = 1,
                name = "Sweatbands",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/headbands/sweatbands/sweatbands.mdl',
                }
            },
            {
                rendering = 1,
                name = "Traditional headband female",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/headbands/traditional_headband/traditional_headband_female.mdl',
                }
            },
            {
                rendering = 1,
                name = "Traditional headband male",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/headbands/traditional_headband/traditional_headband_male.mdl',
                }
            },
            {
                rendering = 1,
                name = "Designer headphones",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/headphones/designer_headphones/designer_headphones.mdl',
                }
            },
            {
                rendering = 1,
                name = "Noise cancelers",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/headphones/noise_cancelers/noise_cancelers.mdl',
                }
            },
            {
                rendering = 1,
                name = "Studio headphones",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/headphones/studio_headphones/studio_headphones.mdl',
                }
            },
            {
                rendering = 1,
                name = "Armor helmet",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/octovalley/armor_helmet/armor_helmet.mdl',
                }
            },
            {
                rendering = 1,
                name = "Hero headset",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/octovalley/hero_headset/hero_headset.mdl',
                }
            },
            {
                rendering = 1,
                name = "Legendary cap female",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/octovalley/legendary_cap/legendary_cap_female.mdl',
                }
            },
            {
                rendering = 1,
                name = "Legendary cap male",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/octovalley/legendary_cap/legendary_cap_male.mdl',
                }
            },
            {
                rendering = 1,
                name = "Octoling goggles",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/octovalley/octoling_goggles/octoling_goggles.mdl',
                }
            },
            {
                rendering = 1,
                name = "Seaweed",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/octovalley/octoling_goggles/seaweed.mdl',
                }
            },
            {
                rendering = 1,
                name = "Seaweed jiggle",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/octovalley/octoling_goggles/seaweed_jiggle.mdl',
                }
            },
            {
                rendering = 1,
                name = "Bamboo hat",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/outdoors/bamboo_hat/bamboo_hat.mdl',
                }
            },
            {
                rendering = 1,
                name = "Blowfish bell hat",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/outdoors/blowfish_bell_hat/blowfish_bell_hat.mdl',
                }
            },
            {
                rendering = 1,
                name = "Bucket hats",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/outdoors/bucket_hats/bucket_hats.mdl',
                }
            },
            {
                rendering = 1,
                name = "Straw boaters female",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/outdoors/straw_boater/straw_boaters_female.mdl',
                }
            },
            {
                rendering = 1,
                name = "Straw boaters male",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/outdoors/straw_boater/straw_boaters_male.mdl',
                }
            },
            {
                rendering = 1,
                name = "Treasure hunter",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/outdoors/treasure_hunter/treasure_hunter.mdl',
                }
            },
            {
                rendering = 1,
                name = "Bike helmet",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/sports/bike_helmet/bike_helmet.mdl',
                }
            },
            {
                rendering = 1,
                name = "Cycling caps",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/sports/cycling_caps/cycling_caps.mdl',
                }
            },
            {
                rendering = 1,
                name = "Paintball mask",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/sports/paintball_mask/paintball_mask.mdl',
                }
            },
            {
                rendering = 1,
                name = "Skate helmets",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/sports/skate_helmets/skate_helmets.mdl',
                }
            },
            {
                rendering = 1,
                name = "Tentacles helmet",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/sports/tentacles_helmet/tentacles_helmet.mdl',
                }
            },
            {
                rendering = 1,
                name = "Gas mask",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/unique/gas_mask/gas_mask.mdl',
                }
            },
            {
                rendering = 1,
                name = "Special forces beret",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/unique/special_forces_beret/special_forces_beret.mdl',
                }
            },
            {
                rendering = 1,
                name = "Squid girl hat female",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/unique/squid_girl_hat/squid_girl_hat_female.mdl',
                }
            },
            {
                rendering = 1,
                name = "Squid girl hat male",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/unique/squid_girl_hat/squid_girl_hat_male.mdl',
                }
            },
            {
                rendering = 1,
                name = "Warrior headdress",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/unique/warrior_headdress/warrior_headdress.mdl',
                }
            },
            {
                rendering = 1,
                name = "Sun visor",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/visors/sun_visor/sun_visor.mdl',
                }
            },
            {
                rendering = 1,
                name = "Visors",
                metadata = {
                    [10] = true,
                    [1] = 'models/props_splatoon/gear/headgear/visors/visors/visors.mdl',
                }
            },
            
        }
    })]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_tera_arcticpets.lua",[=[
// Pleae, don't make errors
DPets = DPets or {}
DPets.List = DPets.List or {}

ashop.RegisterPremade("Tera Arctic Pets", {
    requireWorkshop = "2658304756",

    objectTypes = {
        {
            "Pets",
        }
    },

    items = {
        {
            name = "Arctic Fox",
            rendering = 1,
            metadata = {
                [1] = 'models/defcongaming/pets/arcticfox.mdl',
                [3] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 0.5,
                    },
                    [2] = {
                        [1] = 'roll',
                        [2] = 0.5,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 0.25,
                    },
                    [2] = {
                        [1] = 'spin',
                        [2] = 0.25,
                    },
                },
                [6] = {
                },
                [7] = {
                    {
                        [1] = 'jump',
                        [2] = 0.20000000298023,
                    }
                },
            },
        },

        {
            name = "Walrus",
            rendering = 1,
            metadata = {
                [1] = 'models/defcongaming/pets/walrus.mdl',
                [3] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 0.5,
                    },
                    [2] = {
                        [1] = 'roll',
                        [2] = 0.5,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 0.25,
                    },
                    [2] = {
                        [1] = 'spin',
                        [2] = 0.25,
                    },
                },
                [6] = {
                },
                [7] = {
                    {
                        [1] = 'jump',
                        [2] = 0.20000000298023,
                    }
                },
            },
        },

        {
            name = "Lynx",
            rendering = 1,
            metadata = {
                [1] = 'models/defcongaming/pets/lynx.mdl',
                [3] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 0.5,
                    },
                    [2] = {
                        [1] = 'roll',
                        [2] = 0.5,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 0.25,
                    },
                    [2] = {
                        [1] = 'spin',
                        [2] = 0.25,
                    },
                },
                [6] = {
                },
                [7] = {
                    {
                        [1] = 'jump',
                        [2] = 0.20000000298023,
                    }
                },
            },
        },

        {
            name = "Moose",
            rendering = 1,
            metadata = {
                [1] = 'models/defcongaming/pets/moose.mdl',
                [3] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 0.5,
                    },
                    [2] = {
                        [1] = 'roll',
                        [2] = 0.5,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 0.25,
                    },
                    [2] = {
                        [1] = 'spin',
                        [2] = 0.25,
                    },
                },
                [6] = {
                },
                [7] = {
                    {
                        [1] = 'jump',
                        [2] = 0.20000000298023,
                    }
                },
            },
        },

        {
            name = "Penguin",
            rendering = 1,
            metadata = {
                [1] = 'models/defcongaming/pets/penguin.mdl',
                [3] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 0.5,
                    },
                    [2] = {
                        [1] = 'roll',
                        [2] = 0.5,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 0.25,
                    },
                    [2] = {
                        [1] = 'spin',
                        [2] = 0.25,
                    },
                },
                [6] = {
                },
                [7] = {
                    {
                        [1] = 'jump',
                        [2] = 0.20000000298023,
                    }
                },
            },
        },

        
        {
            name = "Polar Bear",
            rendering = 1,
            metadata = {
                [1] = 'models/defcongaming/pets/polarbear.mdl',
                [3] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 0.5,
                    },
                    [2] = {
                        [1] = 'roll',
                        [2] = 0.5,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 0.25,
                    },
                    [2] = {
                        [1] = 'spin',
                        [2] = 0.25,
                    },
                },
                [6] = {
                },
                [7] = {
                    {
                        [1] = 'jump',
                        [2] = 0.20000000298023,
                    }
                },
            },
        },

        {
            name = "Puffin",
            rendering = 1,
            metadata = {
                [1] = 'models/defcongaming/pets/puffin.mdl',
                [3] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 0.5,
                    },
                    [2] = {
                        [1] = 'roll',
                        [2] = 0.5,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 0.25,
                    },
                    [2] = {
                        [1] = 'spin',
                        [2] = 0.25,
                    },
                },
                [6] = {
                },
                [7] = {
                    {
                        [1] = 'jump',
                        [2] = 0.20000000298023,
                    }
                },
            },
        },

        {
            name = "Snow Leopard",
            rendering = 1,
            metadata = {
                [1] = 'models/defcongaming/pets/snowleopard.mdl',
                [3] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 0.5,
                    },
                    [2] = {
                        [1] = 'roll',
                        [2] = 0.5,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 0.25,
                    },
                    [2] = {
                        [1] = 'spin',
                        [2] = 0.25,
                    },
                },
                [6] = {
                },
                [7] = {
                    {
                        [1] = 'jump',
                        [2] = 0.20000000298023,
                    }
                },
            },
        },

        {
            name = "Snow Owl",
            rendering = 1,
            metadata = {
                [1] = 'models/defcongaming/pets/snowowl.mdl',
                [3] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 0.5,
                    },
                    [2] = {
                        [1] = 'roll',
                        [2] = 0.5,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 0.25,
                    },
                    [2] = {
                        [1] = 'spin',
                        [2] = 0.25,
                    },
                },
                [6] = {
                },
                [7] = {
                    {
                        [1] = 'jump',
                        [2] = 0.20000000298023,
                    }
                },
            },
        },
    }
})]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_tera_pets.lua",[=[
ashop.RegisterPremade("Tera Pets", {
    requireWorkshop = "2590529696",

    objectTypes = {
        {
            "Pets",
        }
    },

    items = {
        {
            name = "Tortoise",
            rendering = 1,
            metadata = {
                [1] = 'models/defcongaming/pets/tortoise.mdl',
                [3] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 0.5,
                    },
                    [2] = {
                        [1] = 'roll',
                        [2] = 0.5,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 0.25,
                    },
                    [2] = {
                        [1] = 'spin',
                        [2] = 0.25,
                    },
                },
                [6] = {
                },
                [7] = {
                    {
                        [1] = 'jump',
                        [2] = 0.20000000298023,
                    }
                },
            },
        },

        {
            name = "Rabbit",
            rendering = 1,
            metadata = {
                [1] = 'models/defcongaming/pets/rabbit.mdl',
                [3] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 0.5,
                    },
                    [2] = {
                        [1] = 'roll',
                        [2] = 0.5,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 0.25,
                    },
                    [2] = {
                        [1] = 'spin',
                        [2] = 0.25,
                    },
                },
                [6] = {
                },
                [7] = {
                    {
                        [1] = 'jump',
                        [2] = 0.20000000298023,
                    }
                },
            },
        },

        {
            name = "Parrot",
            rendering = 1,
            metadata = {
                [1] = 'models/defcongaming/pets/parrot.mdl',
                [3] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 0.5,
                    },
                    [2] = {
                        [1] = 'roll',
                        [2] = 0.5,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 0.25,
                    },
                    [2] = {
                        [1] = 'spin',
                        [2] = 0.25,
                    },
                },
                [6] = {
                },
                [7] = {
                    {
                        [1] = 'jump',
                        [2] = 0.20000000298023,
                    }
                },
            },
        },

        {
            name = "Pigeon",
            rendering = 1,
            metadata = {
                [1] = 'models/defcongaming/pets/pigeon.mdl',
                [3] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 0.5,
                    },
                    [2] = {
                        [1] = 'roll',
                        [2] = 0.5,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 0.20000000298023,
                    },
                    [2] = {
                        [1] = 'fear',
                        [2] = 0.5,
                    },
                    [3] = {
                        [1] = 'spin',
                        [2] = 0.5,
                    },
                },
                [6] = {
                },
                [7] = {
                    {
                        [1] = 'jump',
                        [2] = 0.20000000298023,
                    }
                },
            },
        },

        {
            name = "Mice",
            rendering = 1,
            metadata = {
                [1] = 'models/defcongaming/pets/mice.mdl',
                [3] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 0.5,
                    },
                    [2] = {
                        [1] = 'roll',
                        [2] = 0.5,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 0.25,
                    },
                    [2] = {
                        [1] = 'spin',
                        [2] = 0.25,
                    },
                },
                [6] = {
                },
                [7] = {
                    {
                        [1] = 'jump',
                        [2] = 0.20000000298023,
                    }
                },
            },
        },

        {
            name = "Dove",
            rendering = 1,
            metadata = {
                [1] = 'models/defcongaming/pets/dove.mdl',
                [3] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 0.5,
                    },
                    [2] = {
                        [1] = 'roll',
                        [2] = 0.5,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 0.20000000298023,
                    },
                    [2] = {
                        [1] = 'spin',
                        [2] = 0.20000000298023,
                    },
                    [3] = {
                        [1] = 'fear',
                        [2] = 0.20000000298023,
                    },
                },
                [6] = {
                },
                [7] = {
                    {
                        [1] = 'jump',
                        [2] = 0.20000000298023,
                    }
                },
            },
        },

        {
            name = "Goldfish",
            rendering = 1,
            metadata = {
                [1] = 'models/defcongaming/pets/goldfish.mdl',
                [3] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 0.5,
                    },
                    [2] = {
                        [1] = 'roll',
                        [2] = 0.5,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 0.20000000298023,
                    },
                },
                [6] = {
                },
                [7] = {
                    {
                        [1] = 'jump',
                        [2] = 0.20000000298023,
                    }
                },
            },
        },

        {
            name = "Goldfish",
            rendering = 1,
            metadata = {
                [1] = 'models/defcongaming/pets/goldfish.mdl',
                [3] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 0.5,
                    },
                    [2] = {
                        [1] = 'roll',
                        [2] = 0.5,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 0.20000000298023,
                    },
                },
                [6] = {
                },
                [7] = {
                    {
                        [1] = 'jump',
                        [2] = 0.20000000298023,
                    }
                },
            },
        },

        {
            name = "Dog",
            rendering = 1,
            metadata = {
                [1] = 'models/defcongaming/pets/dog.mdl',
                [3] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 0.5,
                    },
                    [2] = {
                        [1] = 'roll',
                        [2] = 0.5,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 0.20000000298023,
                    },
                    [2] = {
                        [1] = 'splash',
                        [2] = 0.5,
                    },
                    [3] = {
                        [1] = 'fear',
                        [2] = 0.5,
                    },
                },
                [6] = {
                },
                [7] = {
                    {
                        [1] = 'jump',
                        [2] = 0.20000000298023,
                    }
                },
            },
        },
        {
            name = "Cat",
            rendering = 1,
            metadata = {
                [1] = 'models/defcongaming/pets/cat.mdl',
                [3] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 0.5,
                    },
                    [2] = {
                        [1] = 'roll',
                        [2] = 0.5,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 0.25,
                    },
                    [2] = {
                        [1] = 'spin',
                        [2] = 0.25,
                    },
                },
                [6] = {
                },
                [7] = {
                    {
                        [1] = 'jump',
                        [2] = 0.20000000298023,
                    }
                },
            },
        },
    }
})]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_tf2anims.lua",[=[
ashop.RegisterPremade("wOs TF2 Taunts", {
    requireWorkshop = "3060662332",

    objectTypes = {
        {
            "Taunts",
        }
    },

    items = {
        {
            metadata={ true, 'wos_tf2_demo_taunt_conga', true, 'https://akulla.dev/ashop/conga.mp3', 0.65},
            name='Conga',
            rendering=1,
        },
        {
            metadata={ true, 'wos_tf2_demo_taunt_mannrobics_start2',true, 'https://akulla.dev/ashop/mannrobics.mp3', 0.65},
            name='Mannrobics',
            rendering=1,
        },
        {
            metadata={ true, 'wos_tf2_demo_taunt_russian',true, 'https://akulla.dev/ashop/rasputin.mp3', 0.65},
            name='Russian',
            rendering=1,
        },
    }
})]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_theatermask.lua",[=[
local t = {}

for k, v in ipairs({"his", "her"}) do
    for acc, j in pairs({"", "_eye"}) do
        for i = 0, 4 do
            table.insert(t, {
                name = "Theater Mask" .. (k == 1 and " Male" or " Female") .. (acc == 1 and "" or " Eye") .. (i == 0 and "" or (" " .. i)),
                rendering = INSERT,
                metadata = {
                    [1] = 'models/mask/mask_' .. v .. j .. '.mdl',
                    [3] = Vector(-1.71875, -4.71875, -0.0625),
                    [4] = Angle(-0.25, -74.65625, -90.40625),
                    [10] = false,
                    [11] = i,
                },
            })
        end
    end
end

ashop.RegisterPremade("Theater Mask", {
        requireWorkshop = "173676413",

        objectTypes = {
            {
                "Wearables",
                {"ValveBiped.Bip01_Head1"},
                "Facemask"
            },
        },

        items = t
    }
)]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_trails.lua",[=[
local t = {
    {'Weed', "trails/weed"},
    {'Colors', "trails/colors"},
    {'Skull', "trails/skull"},
    {'Ghost', "trails/ghost"},
    {'Sweets', "trails/sweets"},
    {'Hand', "trails/hand"},
    {'Cloud', "trails/cloud"},
    {'Burger', "trails/burger"},
    {'Bucket', "trails/bucket"},
    {'Ball', "trails/ball"},
    {'Fire', "trails/fire"},
    {'Toxic', "trails/toxic"},
    {'Batman', "trails/flagabatmana"},
    {"Dat Boi", 'trails/boi'},
    {"Gabe", 'trails/gabe'},
    {'Xmas Tree', 'trails/tree.vmt'},
    {'Sword', 'trails/sword.vmt'},
    {'Railways', 'trails/railways.vmt'},
    {'Paws', 'trails/paws.vmt'},
    {'Music Note', 'trails/note.vmt'},
    {'Light', 'trails/light.vmt'},
    {'Kappa', 'trails/kappa.vmt'},
    {'Uganda Knuckles', 'trails/ugandaknuckles.vmt'},
    {'Vader', 'trails/vader'},
    {'White Music', 'trails/whitemusic'},
    {'Xbox', 'trails/xboxv2'},
    {'Yellow Pacman', 'trails/yellowpacman'},
    {'Zodiac', 'trails/zodiac'},
    {'Zoidberg', 'trails/zoidberg'},
    {'Ace', 'trails/ace'},
    {'Alche', 'trails/alche'},
    {'America', 'trails/america'},
    {'Android', 'trails/android'},
    {'Angry', 'trails/angry'},
    {'Anime', 'trails/anime'},
    {'Apple', 'trails/apple'},
    {'Arrow', 'trails/arrow'},
    {'b1', 'trails/b1'},
    {'Bender', 'trails/bender'},
    {'Blood', 'trails/blood'},
    {'Blue Pacman', 'trails/bluepacman'},
    {'Bubbles', 'trails/bubbles'},
    {'Bunchocreeps', 'trails/bunchocreeps'},
    {'Canada', 'trails/canada'},
    {'Carebear', 'trails/carebear'},
    {'Chrome', 'trails/chromev2'},
    {'Coolsun', 'trails/coolsun'},
    {'Creeper', 'trails/creeper'},
    {'Cursor', 'trails/cursor'},
    {'Dennis', 'trails/dennis'},
    {'Doge', 'trails/doge'},
    {'Dog paws', 'trails/dogpaws'},
    {'Dollar', 'trails/dollar'},
    {'England', 'trails/england'},
    {'Epiclulz', 'trails/epiclulz'},
    {'Fairy Tail', 'trails/fairy-tail'},
    {'Fish', 'trails/fishinthesea'},
    {'Footprints', 'trails/footprints'},
    {'France', 'trails/france'},
    {'Fry', 'trails/fry'},
    {'Ger', 'trails/ger'},
    {'Germany', 'trails/germany'},
    {'Girl power', 'trails/girlpower'},
    {'Goku', 'trails/goku'},
    {'Ha', 'trails/ha'},
    {'Handy', 'trails/handy'},
    {'Happy', 'trails/happy'},
    {'Heart', 'trails/heartk'},
    {'Ironman', 'trails/ironman'},
    {'Jim Jam', 'trails/jimjam'},
    {'Hitty cat chat', 'trails/kittycatchat'},
    {'Litfuse', 'trails/litfuse'},
    {'Luffy', 'trails/luffy'},
    {'Maletrail', 'trails/maletrail'},
    {'Minecraft', 'trails/minecraft'},
    {'Money', 'trails/money'},
    {'Muffin', 'trails/muffin'},
    {'Muffin Kawaii', 'trails/muffinkawaii'},
    {'Notes', 'trails/musicalnotes'},
    {'Naruto', 'trails/naruto'},
    {'Nibbler', 'trails/nibbler'},
    {'Pacman', 'trails/pacman'},
    {'Pink Pacman', 'trails/pinkpacman'},
    {'Pirateship', 'trails/pirateship'},
    {'Playstation', 'trails/playstation'},
    {'Pokeball', 'trails/pokeballv2'},
    {'Portal', 'trails/portal'},
    {'Gift', 'trails/present'},
    {'PSV2', 'trails/psv2'},
    {'Question', 'trails/question'},
    {'Rabbit', 'trails/rabbit'},
    {'Rainbow', 'trails/rainbow'},
    {'Rainbow Wave 2', 'trails/rainbowwave2'},
    {'Red Arrow', 'trails/redarrow'},
    {'Red Pacman', 'trails/redpacman'},
    {'Red Stars', 'trails/redstars'},
    {'Rubber Ducks', 'trails/rubberducks'},
    {'Rubiks Cube', 'trails/rubiks'},
    {'Sasuke', 'trails/sasuke'},
    {'Shoes', 'trails/shoes'},
    {'Smiley', 'trails/smiley'},
    {'Smouch', 'trails/smouch'},
    {'Snowflake', 'trails/snowflake'},
    {'Spooky Black', 'trails/spookyblack'},
    {'Spooky', 'trails/spookyerd'},
    {'Star', 'trails/star'},
    {'Stars And Moon', 'trails/starsnmoons'},
    {'Suit', 'trails/suit'},
    {'Sun and Clouds', 'trails/sunsnclouds'},
    {'Trains', 'trails/trains'},
    {'Twisted Rainbow', 'trails/twistedrainbow'}
}

local items = {}

for k, v in pairs(t) do
    table.insert(items, {
        name = v[1],
        rendering = 1,
        metadata = {
            true,
            v[2],
            false
        }
    })
end

ashop.RegisterPremade("AShop Trails", {
    requireWorkshop = "",

    objectTypes = {
        {
            "Trails",
        }
    },

    items = items
})]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_ura_titlecolors.lua",[=[
local t = {
    requireWorkshop = "",
    objectTypes = {{"TitleColor"}},
    items = {}
}

for k, v in pairs(ashop.titles.colors) do
    table.insert(t.items, {
        name = v.name,
        rendering = 1,
        metadata = {color_black, k}
    })
end

ashop.RegisterPremade("Uranium Colors", t)]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_ura_titleeffects.lua",[=[

ashop.RegisterPremade("Title Effects", {
        requireWorkshop = "",

        objectTypes = {
            {"TitleEffect"},
        },

        items = {
            // Effects
            {
                rendering = 1,
                name = "Shiny",
                metadata = {2},
            },

            {
                rendering = 1,
                name = "Waves",
                metadata = {3},
            },

            {
                rendering = 1,
                name = "Reverse",
                metadata = {4},
            },

            {
                rendering = 1,
                name = "Pixel Wave",
                metadata = {5},
            },

            {
                rendering = 1,
                name = "Hypnotic",
                metadata = {6},
            },

            {
                rendering = 1,
                name = "Hypnotic 2",
                metadata = {7},
            },
        }
    })]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_urafinisher.lua",[=[
ashop.RegisterPremade("Uranium Finishers", {
    requireWorkshop = "",

    objectTypes = {
        {
            "Finishers",
        }
    },

    items = {
        {
            metadata = {"menacing", "particles/menacing.pcf"},
            name = "Menacing",
            rendering = 1
        },

        {
            metadata = {"ssb4_ring_out_blue", "particles/ssb4u_ring_out_explosion.pcf"},
            name = "Ring Out Blue",
            rendering = 1
        },

        {
            metadata = {"ssb4_ring_out_red", "particles/ssb4u_ring_out_explosion.pcf"},
            name = "Ring Out Red",
            rendering = 1
        },

        {
            metadata = {"ssb4_ring_out_green", "particles/ssb4u_ring_out_explosion.pcf"},
            name = "Ring Out Green",
            rendering = 1
        },

        {
            metadata = {"ssb4_ring_out_yellow", "particles/ssb4u_ring_out_explosion.pcf"},
            name = "Ring Out Yellow",
            rendering = 1
        },

        {
            metadata = {"sleep", "particles/sleeping.pcf"},
            name = "Sleeping",
            rendering = 1
        },

        {
            metadata = {"kh_key_impact_stars", "particles/kingdomhearts.pcf", true, nil, nil, 15, 0.2, true},
            name = "Stars",
            rendering = 1
        },

        {
            metadata = {"umbra_succumb", "particles/umbra_fx.pcf", true, nil, nil, nil, nil, true},
            name = "Tentacules",
            rendering = 1
        },

        {
            metadata = {"_leech_kuva", "particles/underscore_fx.pcf", true, Vector(0, 0, 10), nil, nil, nil, true},
            name = "Pixel Blow",
            rendering = 1
        },

        {
            metadata = {"_ghost_fireblast", "particles/underscore_fx.pcf", true, Vector(0, 0, 10), nil, nil, nil, true},
            name = "Blue Smoke",
            rendering = 1
        },

        {
            metadata = {3},
            name = "Ignite",
            rendering = 1
        },

        {
            metadata = {4},
            name = "Electric Dissolve - Small",
            rendering = 1
        },

        {
            metadata = {5},
            name = "Electric Dissolve - Big",
            rendering = 1
        },

        {
            metadata = {6},
            name = "Electric Dissolve - Love",
            rendering = 1
        },

        {
            metadata = {7},
            name = "Hot dog",
            rendering = 1
        },

        {
            metadata = {8},
            name = "Big Head",
            rendering = 1
        },

        {
            metadata = {9},
            name = "Rock",
            rendering = 1
        },

        {
            metadata = {10},
            name = "Puppet",
            rendering = 1
        },

        {
            metadata = {11},
            name = "White Halo",
            rendering = 1
        },

        {
            metadata = {12},
            name = "Red Halo",
            rendering = 1
        },

        {
            metadata = {13},
            name = "Blue Halo",
            rendering = 1
        },

        {
            metadata = {14},
            name = "Yellow Halo",
            rendering = 1
        },

        {
            metadata = {15},
            name = "Green Halo",
            rendering = 1
        },

        {
            metadata = {16},
            name = "Purple Halo",
            rendering = 1
        },

        {
            metadata = {17},
            name = "Ghost",
            rendering = 1
        },

        {
            metadata = {18},
            name = "Glitch",
            rendering = 1
        },

        {
            metadata = {19},
            name = "Cubemap",
            rendering = 1
        },

        {
            metadata = {20},
            name = "Rip Bozo",
            rendering = 1
        },
    }
})]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_xyzweaponskin.lua",[=[
ashop.RegisterPremade("XYZ Weapon Skins", {
    requireWorkshop = "",

    objectTypes = {
        {
            "WeaponSkins",
            // {} metadatas,
        }
    },

    items = {
        {
            metadata = {"xyz/skins/camo_purple"},
            name = "Purple",
            rendering = 1
        },

        {
            metadata = {"xyz/skins/animal_print"},
            name = "Animal Print",
            rendering = 1
        },

        {
            name = "Carbon",
            metadata = {"xyz/skins/carbon"},
            rendering = 1
        },

        {
            name = "Blackice",
            metadata = {"xyz/skins/blackice"},
            rendering = 1
        },

        {
            name = "Turtle Shell",
            metadata = {"xyz/skins/turtle_shell"},
            rendering = 1
        },

        {
            name = "Sunset",
            metadata = {"xyz/skins/sunset"},
            rendering = 1
        },

        {
            name = "Emoji",
            metadata = {"xyz/skins/emoji"},
            rendering = 1
        },

        {
            name = "Bloodbath",
            metadata = {"xyz/skins/bloodbath"},
            rendering = 1
        },

        {
            name = "Pear",
            metadata = {"xyz/skins/pear"},
            rendering = 1
        },

        {
            name = "Anarchy",
            metadata = {"xyz/skins/anarchy"},
            rendering = 1
        },

        {
            name = "Green Slime",
            metadata = {"xyz/skins/green_slime"},
            rendering = 1
        },

        {
            name = "Burger",
            metadata = {"xyz/skins/burger"},
            rendering = 1
        },

        {
            name = "Lost Souls",
            metadata = {"xyz/skins/lostsouls"},
            rendering = 1
        },

        {
            name = "Fiore Souls",
            metadata = {"xyz/skins/firesouls"},
            rendering = 1
        },

        {
            name = "Tokyo",
            metadata = {"xyz/skins/tokyo"},
            rendering = 1
        },

        {
            name = "Paintball",
            metadata = {"xyz/skins/paintball"},
            rendering = 1
        },

        {
            name = "Neon Charge",
            metadata = {"xyz/skins/neoncharge"},
            rendering = 1
        },

        {
            name = "Anime Sin",
            metadata = {"xyz/skins/anime_sin"},
            rendering = 1
        },

        {
            name = "Snacks",
            metadata = {"xyz/skins/snacks"},
            rendering = 1
        },

        {
            name = "Among Us",
            metadata = {"xyz/skins/amongus"},
            rendering = 1
        },
            
        {
            name = "Matrix",
            metadata = {"xyz/skins/matrix"},
            rendering = 1
        },

        {
            name = "Orange Loop",
            metadata = {"xyz/skins/orange_triangle"},
            rendering = 1
        },

        {
            name = "Crazy Shapes",
            metadata = {"xyz/skins/shapes"},
            rendering = 1
        },

        {
            name = "Lego",
            metadata = {"xyz/skins/lego"},
            rendering = 1
        },

        {
            name = "Dirt",
            metadata = {"xyz/skins/mcdirt"},
            rendering = 1
        },

        {
            name = "Plasma",
            metadata = {"xyz/skins/plasma"},
            rendering = 1
        },
    }
})]=])
A("addons/gms_ashop/lua/","ashop/config/sh_config.lua",[=[
local l = ashop.Config or {} // don't touch that

l.Language = "english"
l.create_money = 0
l.create_premiummoney = 0
l.modelPanelDisplayWeapon = "tfa_l85"
l.PetSnapAngle = true // Instantly teleport the pet to the good pos, this avoid the shaking
l.UnequipOnMissingRanks = false // Unequip + Block equip if the player does not have the rank anymore
l.OpenKey = KEY_F1
l.OpenTauntMenuKey = KEY_F7 // Open Taunt Menu
l.PS2Compatibility = true // Add PS2 functions AND SH, for easy compatibility
l.PetDistanceBeforeMoving = 256 // The distance before the pet start moving
l.TitleVerticalPosAdd = 0 // Do we add value to the verical position of the title ?

// NPC
l.NPCName = "Boutique"
l.NPCModel = "models/Humans/Group03/Female_01.mdl"

// Size of the displayed title
// If you are using AHud, a recommended value is 20 or 25
l.FontSizeTitle = 120

// Can people sell items they obtained/bought ?
// If this is less or equal to 0 OR more than 1, it will hide the option
l.SellPrice = 0

// Restrict some jobs/team to have accessories/wearables
// Examples are commented, to make them works, remove the "//" at the front of the line
// Follow the format of the examples, [TEAM_SOMETHING] = true. Replace TEAM_SOMETHING by the variable for your team/job.

l.jobsBlockEquipAccessories = {
    // [TEAM_UNDEAD or -100] = true, // Zombie survival zombie team
    // [TEAM_POLICE or -101] = true, // Darkrp, police team for example
}

// Unboxing notification parameters
l.notif_holdDiv = 5 // How much parts we have in the notification
l.notif_holdPart = 3 // How much parts are used to keep the notification at the middle
l.notif_time = 5 // How much time the notification will stay
l.UnboxChatPrint = true // Print the unbox in the chat, rather than a popup

// UI
l.colors = {
    Separator = Color(47, 73, 109),

    // 25, 30, 62
    Grad1_0 = Color(26, 24, 16),

    // 33, 38, 70
    Grad1_1 = Color(43, 35, 23),
    Grad1_12 = Color(33, 38, 70),

    // 31, 47, 81
    Grad2_0 = Color(36, 33, 22),

    // 34, 53, 89
    Grad2_1 = Color(56, 45, 29),

    // 29, 44, 75
    ItemBg = Color(35,48,76,255),

    // 71, 108, 184
    StateOn = Color(233, 139, 25),
    StateOff = Color(49, 49, 49),

    // 30 35 67
    Good = Color(50, 203, 113),
    entryColor = Color(43, 39, 28),

    badInput = Color(230, 77, 62),
    badInputBg = Color(64, 31, 36),
    badInputBg2 = Color(64, 31, 36),

    White = Color(231, 240, 241),
    White50 = Color(231, 240, 241, 255*0.5),
    White25 = Color(231, 240, 241, 255*0.15),
    White5 = Color(231, 240, 241, 255*0.05),
    BlurpleWrite = Color(193, 186, 237),

    blurple = Color(115, 97, 230),
    blurpleBg = Color(65, 53, 53),

    normalMoneyBg = Color(40, 186, 189, 255*0.4),
    normalMoney = Color(40, 186, 189),

    pink = Color(50, 121, 215, 255*0.4),
    premiumMoneyLogo = Color(50, 121, 215),
}

l.round = 8
l.StoreLink = "https://sunsetgames.fr/boutique-easyrp/"

// Ranks that can access to the parameters of the addon completely.
l.fullEdit = {
	["superadmin"] = true,
}

// Modify it only if your TFA skins doesn't apply on your weapon
// for some reasons.
// This will apply the skin on every "elements" that is a model with bone merging
// Use the weapon class
l.aggressiveTFASkinDetection = {
    ["at_sw_dc15s_all"] = true,
    ["at_sw_dc15s_base1"] = true,
    ["at_sw_dc15s_base2"] = true,
    ["at_sw_dc15s_base3"] = true,
    ["at_sw_dc15s_heavy1"] = true,
    ["at_sw_dc15s_heavy2"] = true,
    ["at_sw_dc15s_heavy3"] = true,
    ["at_sw_dc15s_recon1"] = true,
    ["at_sw_dc15s_recon2"] = true,
    ["at_sw_dc15s_recon3"] = true,
    ["at_sw_dc15s_security1"] = true,
    ["at_sw_dc15s_security2"] = true,
    ["at_sw_dc15s_security3"] = true,
    ["at_sw_dc15a_all"] = true,
    ["at_sw_dc15a_base1"] = true,
    ["at_sw_dc15a_base2"] = true,
    ["at_sw_dc15a_base3"] = true,
    ["at_sw_dc15a_heavy1"] = true,
    ["at_sw_dc15a_heavy2"] = true,
    ["at_sw_dc15a_heavy3"] = true,
    ["at_sw_dc15a_recon1"] = true,
    ["at_sw_dc15a_recon2"] = true,
    ["at_sw_dc15a_recon3"] = true,
    ["at_sw_dc15a_security1"] = true,
    ["at_sw_dc15a_security2"] = true,
    ["at_sw_dc15a_security3"] = true,
}








// DON'T TOUCH BELOW !
// DON'T TOUCH BELOW !
// DON'T TOUCH BELOW !
// DON'T TOUCH BELOW !
// DON'T TOUCH BELOW !
// DON'T TOUCH BELOW !
// DON'T TOUCH BELOW !
// DON'T TOUCH BELOW !
// DON'T TOUCH BELOW !
// DON'T TOUCH BELOW !
// DON'T TOUCH BELOW !

l.SendItemsChunkSeconds = 0.2
l.BitsRender = 8
l.BitsObjectType = 8
l.BitsPac3 = 10
l.BitsRarity = 8
l.BitsItemID = 20
l.BitsPlyItemID = 20
l.BitsRankPromotion = 7
l.BitsGroupRank = 10
l.BitsSubObjectType = 8

ashop.Config = l // and also don't touch that]=])
A("addons/gms_ashop/lua/","ashop/lang/sh_english.lua",[=[
return {
    SubCategory = "Sous-catégorie",
    Rarity = "Rareté",
    Name = "Nom",
    FilterBy = "Boutique",
    Buyable = "Achetable",
    ObjectType_Clothes = "Clothes",
    Render = "Renders",
    Categories = "Categories",
    WeaponSetting = "Weapon Settings",
    Premade = "Premade Items",
    OrderBy = "Order By",
    Pac3 = "Pac3",
    Pos = "Pos",
    Ang = "Ang",
    Scale = "Scale",
    Color = "Color",
    Bone = "Bone",
    Add = "Add",
    Remove = "Remove",
    MaterialID = "Material ID",
    Duplicate = "Duplicate",
    ClickTaunt = "Clique pour lancer l'animation",
    Obtained = "Tu as obtenu",

    Price = "Prix",
    BestPrice = "Plus cher",
    LowestPrice = "Moins cher",
    Inspect = "Inspecter",
    Unbox = "%s unbox",

    Others = "Autres",
    CantBuyRank = "Tu n'as pas le bon rank pour acheter cet objet",

    PreviewPos = "Position of the preview",
    PreviewDistance = "Distance of the preview/Zoom",

    TradeSent = "You sent the trade offer to %s",

    Log_1 = "{1} received the item {2}",
    Log_2 = "{1} received the item {2} while being offline",
    Log_3 = "{1} has changed attribute {2} on object {3}",
    Log_4 = "{1}'s money has been updated: {2}",
    Log_7 = "The money of the player with the steamid {1} has been modified by : {2}",
    Log_5 = "The rank group {1} has been created by {2}",
    Log_6 = "The rank group {1} has been edited by {2}",
    Log_8 = "The rank group {1} has been deleted by {2}",
    Log_9 = "The rarity {1} has been deleted by {2}",
    Log_10 = "The rarity {1} has been created by {2}",
    Log_11 = "The item {1} has been deleted by {2}",
    Log_12 = "The item {1} has been modified by {2}",
    Log_36 = "{1} has created item {2}",

    Log_13 = "The object type {1} has been created by {2}",
    Log_14 = "The object type {1} has been updated by {2}",
    Log_15 = "The object type {1} has been deleted by {2}",

    Log_16 = "Render {1} has been edited by {2}",
    Log_17 = "Render {1} has been created by {2}",
    Log_18 = "Render {1} has been deleted by {2}",

    Log_19 = "The pac3 {1} has been created by {2}",
    Log_20 = "The pac3 {1} has been updated by {2}",
    Log_21 = "The pac3 {1} has been deleted by {2}",

    Log_22 = "{1} has used currency exchange {2} for {3}",
    Log_23 = "{1} to create currency exchange {2}",
    Log_24 = "{1} has modified currency exchange {2}",
    Log_25 = "{1} deleted currency exchange {2}",

    Log_26 = "{1} has read {2}'s inventory",
    Log_27 = "{1} changed {2} normal money of {2}",
    Log_37 = "{1} has modified {2} premium money of {2}",
    Log_28 = "{1} has added item {2} to {2}'s inventory",
    Log_29 = "{1} has deleted item {2} from {2}'s inventory",
    Log_38 = "{1} has deleted an item from {2}'s inventory",

    Log_30 = "{1} modified {2} weapon settings",
    Log_31 = "{1} deleted weapon setting {2}",
    Log_32 = "{1} created weapon setting {2}",

    Log_33 = "{1} created a rank promotion on {2}",
    Log_34 = "{1} has modified a rank promotion on {2}",
    Log_35 = "{1} has deleted a grade promotion on {2}",

    Log_39 = "{1} modified a car configuration {2}",
    Log_40 = "{1} deleted a car configuration {2}",
    Log_41 = "{1} created a car configuration {2}",

    Log_BuyItem = "Items bought",
    Log_BuyItemOffline = "Given items",

    ExpireItem = "This item will expire %s after buy",
    ExpireItemIn = "This item will expire in %s",
    Months = "Month(s)",
    week = "w",
    day = "d",
    hour = 'h',
    minutes = 'min',
    seconds = "sec",

    NotEnoughMoney = "You don't have enough money",
    Search = "Search",
    Date = "Date",
    Logs = "Logs",
    SteamIDInClipboard = "SteamID in clipboard !",
    SendTradeInvitation = "Send trade invitation to %s",
    NeedsToAcceptAfterward = "He need to accept it afterwards",
    Name = "Recherche",
    SetPlayerMoney = 'Set player\'s money',
    MoneyToSet = 'Money to set',
    GiveItemToPlayer = 'Give a item to player',
    ItemToGive = 'Item to give',


    Input_MissingValue = "Missing a value",
    Input_MoreThan0 = "Must be more than 0",
    Input_LessThanX = "Must be less than %s",
    Input_MoreThanX = "Must be superior than %s",
    Input_NotExistingItem = "Item ID in invalid/missing",
    Input_TooShortText = "Text is too short (Should be %s characters)",

    Open = "Ouvrir la caisse",
    Close = "Fermer",
    CloseMenu = "Close the menu",
    Ready = "Ready",
    Trade = "Trade",
    TradeReady = "Trade is ready, you can't modify your offer",

    ListOfObjects = "List of objects",
    CarDealer_1 = "Car/Class to give (Related to your cardealer addon)",
    CarDealer_2 = "Class of vehicle (If the first parameter is not a vehicle class)",

    Commandes_1 = "Command",
    Commandes_2 = "Execute when...",
    Commandes_2_0 = 'On every spawn',
    Commandes_2_1 = 'On first spawn',
    Commandes_2_2 = 'One-time only',
    Commandes_3 = "Lua Code",

    Entities_1 = "Entity Class",
    Entities_2 = "Model override, to display (Recommended)",
    EntitiesClass = "Entities",

    FinishersClass = "Finishers",
    Finisher_0 = "Particle name or FinisherID",
    Finisher_1 = "Particle filename",
    Finisher_2 = "Hide Ragdoll on execute",
    Finisher_3 = "Offset",
    Finisher_4 = "AttachmentID",
    Finisher_5 = "Repeat Count",
    Finisher_6 = "Seconds between each repeat",
    Finisher_7 = "Follow ragdoll",
    Finisher_8 = "Shop Display Size",

    KillCardClass = "Kill Cards",
    KillCard_1 = "Picture Link (Item)",
    KillCard_2 = "Color on the card top",

    PlayerModelClass = "Player Models",
    PlayerModel1 = "Model path",
    PlayerModel2 = "Default Bodygroups",
    PlayerModel3 = "Skin ID",

    Bundles = "Bundles",
    CarSkin_1 = "Material (Material name or link)",
    CarSkin_2 = "Vehicle restricted",

    Skin = "Skin",
    Scale = "Scale",
    PetClass = "Pets",
    Pet_4 = "Walk Sequence",
    Pet_5 = "Idle Sequence",
    Pet_6 = "Swim Sequence",
    Pet_7 = "Jump Sequence",
    Pet_8 = "Modifier le nom",
    Pet_Alt = 'Sequence Name',
    Pet_Alt2 = 'Speed Mult',

    CarSkins = "Car Skins",
    CarSkins_AlreadyExist = 'This car class already exist',
    CarSkins_Create = 'Create a car skin',
    DeleteCarClassSkin = "Delete this car skin preset",

    TauntsClass = "Animations",
    Taunts_2 = "Act name OR wOs anim name",
    Taunts_3 = "Should loop ? (wOs only)",
    Taunts_4 = "Song Link",
    Taunts_5 = "Seq speed ( 0.5 = Half-Speed, 1 = Normal)",
    Taunts_6 = "Percentage on anim, for display",

    ColorClass = "Color",
    Color_1 = "Color By RGB",
    Color_2 = "Color By Style",

    EffectClass = "Effect",
    Style = "Style",
    TextClass = "Text",

    TrailsClass = "Trails",
    Trails_1 = "Particle-based (Unchecked) Or trail-based",
    Trails_2 = "Effect Data (Texture, or particle name)",
    Trails_3 = "Using bone or Attachment to follow ( Bone allows offset )",
    Trails_4 = "Attachment or Bone Name",
    Trails_5 = "If Particles + Bone: Offset",
    Trails_6 = "If Particles: File Dir",
    Trails_7 = "If Trail: Color",
    Trails_8 = "If Trail: Is Additive",
    Trails_9 = "If Trail: Start Width",
    Trails_10 = "If Trail: End Width",
    Trails_11 = "If Trail: Lifetime",

    TempWeaponClass = "Temporary Weapons",
    TempWeapon_1 = "Weapon Class",
    TempWeapon_2 = "Number of primary ammo to give on equip",
    TempWeapon_3 = "Number of secondary ammo to give on equip",
    TempWeapon_4 = "Render Vector, to fix wrong positions",

    PermWeaponClass = "Permanent Weapons",

    WeaponSkinClass = "Weapon Skins",

    ClothesClass = "Accessories",
    ClothesDefaultHat = "Hat",
    ClothesDefaultBack = "Back",
    ClothesDefaultFacemask = "Facemask",
    ClothesDefaultGlasses = "Glasses",
    ClothesDefaultNeck = "Neck",
    Clothes_1 = "Model",
    Clothes_5 = "Régler l'angle",
    Clothes_6 = "Régler la position",
    Bonemergable = "Bonemergable",
    UserScale = "Régler la taille",
    SkinID = "Skin ID",
    Accept = "Accept",
    Cancel = "Cancel",
    Save = "Sauvegarder",
    Reset = "Reset",
    Send = "Send",
    AddNewValue = 'Add a new value',
    RemoveThisValue = "Remove this entry",
    Actions = "Actions",
    Parameters = "Parameters",
    Unequip = "Déséquiper",
    Equip = "Équiper",
    Use = 'Utiliser',
    BuyWithPremiumMoney = "Acheter avec des Suncoins",
    BuyWithClassicMoney = "Buy with classic money",
    ThisItemCost = "This item costs %s",
    BuyFormat = "Achète : %s",
    YouCantAfford = "You can't afford this item",
    OnPromotion = "On promotion",

    ACoinsPremium = "ACoins Premium",
    ACoinsClassic = "ACoins Classic",
    ExchangeType = 'Exchange Type',


    SureToDeleteTrade = "Are you sure to delete this trade",
    CurrencyType = 'Currency type',
    CreateNewCurrencyType = 'Create a new currency trade',
    OrderCurrencyCoins = 'Order: Currency -> coins',
    RatioCurrency = 'How much value for the output currency',
    IsPremiumCoins = 'Premium coins ?',
    ParentContainer = 'Parent Container',
    HowMuchItemAreEquipable = 'How much items are equipable',
    ItemList = "Item list",
    Create = 'Create',
    PremiumPrice = "Premium price",
    DeleteOnDeathWhenEquipped = 'Delete on death, when equipped',
    PromotionStart = 'Promotion start',
    PromotionEnd = 'Promotion end',
    PromotionAmount = 'Promotion amount',
    PictureLink = "Picture link ( Override render )",
    PictureLinkNotOverride = "Picture link or text-icon",
    GroupRestrained = 'Group restrained',
    ExpireTime = 'Expire Time ( In seconds )',
    ModifyAItem = 'Modify a Item',
    AreYouSureToDeleteThis = "Are you sure to delete this",

    AreYouSureToSellThis = "Are you sure to sell this item ?",
    SellThisItemFor = "Sell this item for %s",

    WarningDeleteItem = "Delete the item and refund players",
    WarningDeleteItemRefund = "Delete the item without any refunding",
    WarningDeleteItem2 = "This will give money back to players, are you sure ?",
    WarningDeleteItemRefund2 = "This won't give money back to players ! Are you sure ?",
    ExportAsPremade = 'Export as premade',
    CreateAObjectCategory = 'Create a object category',
    Parent = "Parent",
    SelectAParentType = 'Select a parent type',
    HowMuchItemsAreEquipable = 'How much items are equipable',
    CanOnlyDeleteSubCat = "You can only delete sub-categories",
    NeedToBeEmpty = "You can only delete empty sub-categories",
    DeleteThisSubCategory = "Delete the sub-category %s",
    ID = "ID",
    ModelAttached = 'Player or model (checked) attached',
    Pac3Code = "Pac3 code",
    CreateAPac3 = 'Create a Pac3',
    ClickHereToSaveSelection = "Click here to save selected items",
    CreateMissingSubCat = "Create missing sub categories",
    NeededToCreateProperly = "They are needed to create properly the items",
    SelectItemsToImport = 'Select items you want to import',
    ObjectTypeXIsMissing = "The object_type %s is missing",
    XItemsCouldntBeLoaded = "%s items could not be loaded",
    WhichExistingCat = "Which existing categories we use ( Left = Premade category, Right = The one you want to put items in)",
    UsedCatForX = "Used category for \'%s\'",
    RequireWorkshop = "This content require a workshop addon",
    AcceptToOpenPopup = "Accept to open the workshop page",
    GroupName = "Group Name",
    Description = "Description",
    MissingRankFailMsg = "Message when trying to buy without required ranks",
    FreeCoinsEvery5Min = 'How much free coins we give every 5min ?',
    PremiumCoinsEvery5Min = 'How much premium coins we give every 5min ?',
    RankName = "Rank name",
    AllowedRanks = 'Allowed ranks',
    RankGroups = 'Rank Groups',
    CreateRankGroup = "Create a rank group",
    WarningDeleteRankGroup = "Are you sure to delete %s, %s items use it.",
    WarningDeleteRankGroupEmpty = "Delete the rank %s",
    CantUndoOperation = "You can't undo this operation",
    SureToDeletePromotionRank = "Are you sure to delete this promotion rank",
    RankAlreadyExistWithThatName = "A rank already exist with this name",
    RankPromo = 'Rank Promotion',
    CreatePromoBasedOnRank = 'Create a promotion based on ranks',
    Rank = "Rank",
    CreateARarity = 'Create a rarity',
    DeleteTheRarity = "Delete the rarity %s",
    DrawObjectTypeInShopCategory = "Draw '%s' objects in this shop category",
    Renders = "Renders",
    CreateARender = 'Create a Render',
    CantDeleteNotEmptyRender = "You can't delete without emptying the render first",
    DeleteRender = "Delete the render %s",
    WeaponSkins = "Weapon Skins",
    CreateAWepClassSkin = 'Create a Weapon Class Skin',
    AWeaponWithThisClass = "A weapon with this class already exists",
    DeleteWeaponClassSkin = "Are you sure to delete the weapon %s",
    WrongEquipRank = "You need a specific rank to equip that",

    WinnerIs = "Winner is %s!",
    RestrictedTo = "Restricted to %s",
    TradeOffers = "Trades Offers",
    TradeCreate = 'Trades Create',
    PlayerInventory = 'Players Inventory',
    Currencies = 'Currencies',
    Giveaway = "Giveaway",
    CreateGiveaway = "Make a giveaway",
    TooLongText = "Too long text (Should be %s caracters)",
    ObjectType = "Object Types"
}]=])
A("addons/gms_bkeypads-cracker/lua/","bkeypads/cl_cracker.lua",[=[
--## Materials/Colors ##--

local matRadial = Material("bkeypads/radial_gradient.png", "smooth")
local matKeypadCracker = Material("bkeypads/keypad_cracker_selection")

local RT
local RTMat = CreateMaterial("bKeypads_CrackerESP", "UnlitGeneric", {
	["$vertexalpha"] = 1,
	["$translucent"] = 1
})

--## Data ##--

bKeypads.Cracker.Dropped = bKeypads.Cracker.Dropped or {}
bKeypads.Cracker.DroppedDict = bKeypads.Cracker.DroppedDict or {}
-- lua_run_cl table.insert(bKeypads.Cracker.Dropped, TRACE_ENT()) bKeypads.Cracker.DroppedDict[TRACE_ENT()] = true

--## Config ##--

local fadeDist = 200000
local fade2DDist = 100
local circleRadius = 40

local mins, maxs = Vector(-1.5, -4.0125, -0.075), Vector(2.25, 2.85, 3.3)
local pivot = (mins + maxs) / 2

--## Circle ##--

local circlePoly = (function(seggs)
	local x, y = circleRadius, circleRadius

	local cir = {}

	table.insert(cir, { x = x, y = y, u = 0.5, v = 0.5 })

	for i = 0, seggs do
		local a = math.rad((i / seggs) * -360)
		table.insert(cir, { x = x + math.sin(a) * circleRadius, y = y + math.cos(a) * circleRadius, u = math.sin(a) / 2 + 0.5, v = math.cos(a) / 2 + 0.5 })
	end

	local a = math.rad(0)
	table.insert(cir, { x = x + math.sin(a) * circleRadius, y = y + math.cos(a) * circleRadius, u = math.sin(a) / 2 + 0.5, v = math.cos(a) / 2 + 0.5 })

	return cir
end)(64)

local circleTranslation = Matrix()
circleTranslation:SetTranslation(Vector(-circleRadius, -circleRadius))

local circleDiameter = circleRadius * 2

--## Drawing ##--

local animStart
local distFrac
local dist2DFrac
local fadeFrac
local scaleFrac = 0
local HUDCracker
local x, y

local prevCracker, prevOptimizing
local scaleMatrix = Matrix()
local nextCheck
function bKeypads.Cracker:PostDrawTranslucentRenderables(bDrawingDepth, bDrawingSkybox)
	if bDrawingDepth or bDrawingSkybox or render.GetRenderTarget() ~= nil then return end
	if not bKeypads.Cracker.Config.SeeDroppedCrackerThroughWalls then return end

	if not nextCheck or SysTime() > nextCheck then
		nextCheck = SysTime() + .25

		HUDCracker = nil

		local HUDCrackerDist = math.huge
		for _, cracker in ipairs(bKeypads.Cracker.Dropped) do
			if not IsValid(cracker) or cracker.m_iAnimationStage ~= cracker.ANIM.FINISHED or cracker:GetDestroyed() then continue end
			
			local center = cracker:LocalToWorld(pivot)
			local screenPos = center:ToScreen()
			if not screenPos.visible then continue end

			local dist3D = center:DistToSqr(EyePos())
			local xDist = math.abs((ScrW() / 2) - screenPos.x)
			local yDist = math.abs((ScrH() / 2) - screenPos.y)

			local dist = (xDist + yDist) * dist3D
			if dist < HUDCrackerDist then
				HUDCracker, HUDCrackerDist = cracker, dist
			end
		end
	end

	if not IsValid(HUDCracker) or HUDCracker.m_iAnimationStage ~= HUDCracker.ANIM.FINISHED or HUDCracker:GetDestroyed() then
		HUDCracker = nil
		return
	end

	local needsRedraw = prevCracker ~= HUDCracker or prevOptimizing ~= bKeypads.Performance:Optimizing()
	if prevCracker ~= HUDCracker then
		animStart = CurTime()
	end
	
	local screenPos = HUDCracker:LocalToWorld(pivot):ToScreen()
	x, y = screenPos.x, screenPos.y

	local xDist = math.abs((ScrW() / 2) - screenPos.x)
	local yDist = math.abs((ScrH() / 2) - screenPos.y)
	dist2DFrac = ((xDist + yDist) - (fade2DDist / 2)) / fade2DDist

	local EyePos, WorldSpaceCenter = EyePos(), HUDCracker:WorldSpaceCenter()
	distFrac = math.Clamp((EyePos:DistToSqr(WorldSpaceCenter) - (fadeDist / 2)) / fadeDist, 0, 1)
	scaleFrac = math.min(bKeypads.ease.InOutSine(math.Clamp(math.TimeFraction(animStart, animStart + .5, CurTime()), 0, 1)), distFrac)
	fadeFrac = math.min(scaleFrac, dist2DFrac)

	if not needsRedraw or distFrac <= 0 then return end
	prevCracker = HUDCracker
	prevOptimizing = bKeypads.Performance:Optimizing()

	if distFrac == 1 and not HUDCracker.m_bESPSeen then
		HUDCracker:EmitSound(bKeypads.Cracker.Sounds["warning"].path, 511)
	end
	HUDCracker.m_bESPSeen = true

	if not RT then
		RT = GetRenderTarget("bKeypads_CrackerESPxxxxxxxxxxx", circleDiameter, circleDiameter)
		RTMat:SetTexture("$basetexture", RT:GetName())
		RTMat:Recompute()
	end

	local ang = (EyePos - WorldSpaceCenter):Angle()
	ang:RotateAroundAxis(ang:Right(), -90)
	ang:RotateAroundAxis(ang:Up(), 90)
	
	render.PushRenderTarget(RT)

		render.Clear(0, 0, 0, 0, true)
		render.OverrideAlphaWriteEnable(true, true)
		render.SetWriteDepthToDestAlpha(false)

		cam.Start2D()
			draw.NoTexture()
			surface.SetDrawColor(255, 255, 255)
			surface.DrawPoly(circlePoly)

			surface.SetMaterial(matRadial)
			surface.SetDrawColor(0, 0, 0, 200)
			surface.DrawPoly(circlePoly)

			if bKeypads.Performance:Optimizing() then
				local imgW, imgH = circleDiameter, (128 / 256) * circleDiameter
				surface.SetMaterial(matKeypadCracker)
				surface.SetDrawColor(255, 255, 255)
				surface.DrawTexturedRect((circleDiameter - imgW) / 2, circleRadius - ((128 / 256) * circleDiameter) / 1.5, imgW, imgH)
			end
		cam.End2D()

		if not bKeypads.Performance:Optimizing() then
			if not IsValid(bKeypads_ClientsideESPCracker) then
				bKeypads_ClientsideESPCracker = ClientsideModel("models/bkeypads/cracker.mdl", RENDERGROUP_OTHER)
				bKeypads_ClientsideESPCracker:SetNoDraw(true)
			end

			local FOV = 60
			local camPos = WorldSpaceCenter + HUDCracker:GetUp() * 10
			local camAng = HUDCracker:GetAngles()
			camAng:RotateAroundAxis(camAng:Right(), -90)

			cam.Start3D(camPos, camAng, FOV, 0, 0, circleDiameter, circleDiameter, 5, 4096)
				render.SuppressEngineLighting(true)
					bKeypads_ClientsideESPCracker:SetModelScale(HUDCracker:GetModelScale())
					bKeypads_ClientsideESPCracker:SetPos(HUDCracker:GetPos())
					bKeypads_ClientsideESPCracker:SetAngles(HUDCracker:GetAngles())
					bKeypads_ClientsideESPCracker:SetupBones()
					bKeypads_ClientsideESPCracker:DrawModel()
					HUDCracker.DrawWorldScreen(bKeypads_ClientsideESPCracker)
				render.SuppressEngineLighting(false)
			cam.End3D()
		end

		render.OverrideAlphaWriteEnable(false)

	render.PopRenderTarget()
end

function bKeypads.Cracker:PreDrawViewModel()
	if not RTMat or not IsValid(HUDCracker) then return end

	scaleMatrix:SetUnpacked(
		scaleFrac, 0, 0, (1 - scaleFrac) * x,
		0, scaleFrac, 0, (1 - scaleFrac) * y,
		0, 0, 0, 0,
		0, 0, 0, 1
	)
	
	cam.Start2D()
		cam.PushModelMatrix(scaleMatrix)
			surface.SetDrawColor(255, 255, 255, fadeFrac * 255)
			bKeypads:DrawSubpixelClippedMaterial(RTMat, x - (circleRadius), y - (circleRadius), circleDiameter, circleDiameter)
		cam.PopModelMatrix()
	cam.End2D()
end

if bKeypads.Cracker.Config and bKeypads.Cracker.Config.SeeDroppedCrackerThroughWalls then
	hook.Add("PreDrawViewModel", "bKeypads.Cracker.PreDrawViewModel", bKeypads.Cracker.PreDrawViewModel)
	hook.Add("PostDrawTranslucentRenderables", "bKeypads.Cracker.PostDrawTranslucentRenderables", bKeypads.Cracker.PostDrawTranslucentRenderables)
else
	hook.Remove("PreDrawViewModel", "bKeypads.Cracker.PreDrawViewModel")
	hook.Remove("PostDrawTranslucentRenderables", "bKeypads.Cracker.PostDrawTranslucentRenderables")
end

if IsValid(bKeypads_ClientsideESPCracker) then bKeypads_ClientsideESPCracker:Remove() end]=])
A("addons/gms_bkeypads-cracker/lua/","bkeypads/sh_cracker.lua",[=[
bKeypads.Cracker = {}

if SERVER then
	bKeypads.Cracker.License = include("bkeypads/cracker_license.lua")
	if not bKeypads.Cracker.License then return end
	bKeypads:print("Version " .. bKeypads.Cracker.License.Version, bKeypads.PRINT_TYPE_SPECIAL, "CRACKER")
	bKeypads:print("Licensed to " .. util.SteamIDFrom64(bKeypads.Cracker.License.SteamID64), bKeypads.PRINT_TYPE_SPECIAL, "CRACKER")
	
	-- resource.AddWorkshop("2328355906")

	include("bkeypads/sv_cracker_drm.lua")
	include("bkeypads/sv_permissions.lua")

	AddCSLuaFile("bkeypads/cl_cracker.lua")
	AddCSLuaFile("bkeypads_cracker_config.lua")
else
	include("bkeypads/cl_cracker.lua")
end

--## Fonts ##--

if CLIENT then
	surface.CreateFont("bKeypads.Cracker", {
		size = 48,
		font = "8BIT WONDER"
	})

	surface.CreateFont("bKeypads.Cracker.Small", {
		size = 32,
		font = "8BIT WONDER"
	})
end

--## Materials ##--

if CLIENT then
	bKeypads.Cracker.Materials = {}
	bKeypads.Cracker.Materials.SCREEN_BLUE  = Material("bkeypads/keypad_cracker_screen_blue.png", "smooth")
	bKeypads.Cracker.Materials.SCREEN_RED   = Material("bkeypads/keypad_cracker_screen_red.png", "smooth")
	bKeypads.Cracker.Materials.SCREEN_GREEN = Material("bkeypads/keypad_cracker_screen_green.png", "smooth")

	bKeypads.Cracker.CrackingEmotes = { "neutral", "default", "happy", "surprised", "success", "confused", "sorry" }
end

--## Load Config ##--

bKeypads_Cracker_ConfigAutoRefresh = nil
function bKeypads.Cracker:SetConfig(conf)
	bKeypads.Cracker.Config = conf
	bKeypads.Cracker:ProcessConfig()

	if bKeypads_Cracker_ConfigAutoRefresh then
		hook.Run("bKeypads.Cracker.ConfigUpdated")
		bKeypads:print("Config was updated", bKeypads.PRINT_TYPE_SPECIAL, "CRACKER")
	else
		bKeypads_Cracker_ConfigAutoRefresh = true
		bKeypads:print("Config loaded successfully", bKeypads.PRINT_TYPE_SPECIAL, "CRACKER")
	end
end

function bKeypads.Cracker:LoadConfig()
	bKeypads.Cracker.Config = nil

	if SERVER and bKeypads.simplerr then
		local succ, err = bKeypads.simplerr.runFile("bkeypads_cracker_config.lua")
		if not succ then
			MsgC("\n")
			ErrorNoHalt(err or "[ERROR] UNKNOWN error in \"bkeypads_cracker_config.lua\"")
		end
	end
	include("bkeypads_cracker_config.lua")
end

function bKeypads.Cracker:ProcessConfig()
	bKeypads.Cracker.Settings = {}

	if isnumber(bKeypads.Cracker.Config.CrackTime) then
		bKeypads.Cracker.Settings.CrackTime = {bKeypads.Cracker.Config.CrackTime, bKeypads.Cracker.Config.CrackTime}
	elseif istable(bKeypads.Cracker.Config.CrackTime) and #bKeypads.Cracker.Config.CrackTime == 1 then
		bKeypads.Cracker.Settings.CrackTime = {bKeypads.Cracker.Config.CrackTime[1], bKeypads.Cracker.Config.CrackTime[1]}
	elseif istable(bKeypads.Cracker.Config.CrackTime) and #bKeypads.Cracker.Config.CrackTime == 2 and isnumber(bKeypads.Cracker.Config.CrackTime[1]) and isnumber(bKeypads.Cracker.Config.CrackTime[2]) then
		bKeypads.Cracker.Settings.CrackTime = {math.min(unpack(bKeypads.Cracker.Config.CrackTime)), math.max(unpack(bKeypads.Cracker.Config.CrackTime))}
	else
		bKeypads.Cracker.Settings.CrackTime = {20, 30}
	end

	bKeypads.Cracker.Settings.SpecialCrackTimes = {
		Teams = {},
		Usergroups = {},
		Functions = {}
	}
	for _, specialCrackTime in pairs(bKeypads.Cracker.Config.SpecialCrackTimes) do
		if #specialCrackTime ~= 2 then continue end

		local tbl
		if isstring(specialCrackTime[1]) then
			tbl = bKeypads.Cracker.Settings.SpecialCrackTimes.Usergroups
		elseif isnumber(specialCrackTime[1]) then
			tbl = bKeypads.Cracker.Settings.SpecialCrackTimes.Teams
		elseif isfunction(specialCrackTime[1]) then
			tbl = bKeypads.Cracker.Settings.SpecialCrackTimes.Functions
		else
			continue
		end

		local bounds = specialCrackTime[2]
		if isnumber(bounds) then
			bounds = {bounds, bounds}
		elseif istable(bounds) then
			if #bounds == 0 then continue end
			if #bounds == 1 then bounds[2] = bounds[1] end
			if not isnumber(bounds[1]) or not isnumber(bounds[2]) then continue end
			bounds = { math.min(unpack(bounds)), math.max(unpack(bounds)) }
		elseif not isfunction(bounds) then
			continue
		end
		
		if tbl == bKeypads.Cracker.Settings.SpecialCrackTimes.Functions then
			table.insert(tbl, bounds)
		else
			tbl[specialCrackTime[1]] = bounds
		end
	end

	if bKeypads.Cracker.Config.Damage.Enable and not table.IsEmpty(bKeypads.Cracker.Config.Damage.DamageTypeWhitelist) then
		bKeypads.Cracker.Settings.DamageTypeWhitelist = {}
		for _, dmg in pairs(bKeypads.Cracker.Config.Damage.DamageTypeWhitelist) do
			if isnumber(dmg) then
				table.insert(bKeypads.Cracker.Settings.DamageTypeWhitelist, dmg)
			end
		end
		bKeypads.Cracker.Settings.DamageTypeWhitelist = not table.IsEmpty(bKeypads.Cracker.Settings.DamageTypeWhitelist) and bit.bor(unpack(bKeypads.Cracker.Settings.DamageTypeWhitelist)) or nil

		bKeypads.Cracker.Settings.DamageTypeBlacklist = {}
		for _, dmg in pairs(bKeypads.Cracker.Config.Damage.DamageTypeBlacklist) do
			if isnumber(dmg) then
				table.insert(bKeypads.Cracker.Settings.DamageTypeBlacklist, dmg)
			end
		end
		bKeypads.Cracker.Settings.DamageTypeBlacklist = not table.IsEmpty(bKeypads.Cracker.Settings.DamageTypeBlacklist) and bit.bor(unpack(bKeypads.Cracker.Settings.DamageTypeBlacklist)) or nil
	end

	if not table.IsEmpty(bKeypads.Cracker.Config.CrackerPhrases) then
		bKeypads.Cracker.Settings.CrackerPhrases = {}
		for _, phrase in pairs(bKeypads.Cracker.Config.CrackerPhrases) do
			if not isstring(phrase) then continue end
			phrase = phrase:gsub("[^A-Za-z0-9 ]", "")
			if #phrase > 0 then
				table.insert(bKeypads.Cracker.Settings.CrackerPhrases, phrase)
			end
		end
	end
	if not bKeypads.Cracker.Settings.CrackerPhrases or table.IsEmpty(bKeypads.Cracker.Settings.CrackerPhrases) then
		bKeypads.Cracker.Settings.CrackerPhrases = { "CRACKING" }
	end

	bKeypads.Cracker.Settings.FailChance = 0
	if isnumber(bKeypads.Cracker.Config.FailChance) then
		bKeypads.Cracker.Settings.FailChance = math.Clamp(bKeypads.Cracker.Config.FailChance, 0, 1)
	end

	bKeypads.Cracker.Settings.CrackDistance = 2500
	if isnumber(bKeypads.Cracker.Config.FailChance) then
		bKeypads.Cracker.Settings.FailChance = math.max(bKeypads.Cracker.Config.FailChance, 0)
	end

	if CLIENT then
		if bKeypads.Cracker.Config.SeeDroppedCrackerThroughWalls then
			hook.Add("PreDrawViewModel", "bKeypads.Cracker.PreDrawViewModel", bKeypads.Cracker.PreDrawViewModel)
			hook.Add("PostDrawTranslucentRenderables", "bKeypads.Cracker.PostDrawTranslucentRenderables", bKeypads.Cracker.PostDrawTranslucentRenderables)
		else
			hook.Remove("PreDrawViewModel", "bKeypads.Cracker.PreDrawViewModel")
			hook.Remove("PostDrawTranslucentRenderables", "bKeypads.Cracker.PostDrawTranslucentRenderables")
		end
	end

	if DarkRP and DarkRP.createShipment and not bKeypads_Cracker_InitF4 then
		bKeypads_Cracker_InitF4 = true
		if bKeypads.Cracker.Config.F4Cracker.EnableShipment then
			local conf = table.Copy(bKeypads.Cracker.Config.F4Cracker.Shipment)
			conf.entity = "bkeypads_cracker"
			conf.model = "models/bkeypads/cracker.mdl"
			conf.separate = false
			conf.pricesep = nil
			conf.noship = nil

			conf.label = conf.label or "Keypad Cracker"
			DarkRP.createShipment("Keypad Cracker (Shipment)", conf)
		end
		if bKeypads.Cracker.Config.F4Cracker.EnableSingle then
			local conf = table.Copy(bKeypads.Cracker.Config.F4Cracker.Single)
			conf.entity = "bkeypads_cracker"
			conf.model = "models/bkeypads/cracker.mdl"
			conf.noship = true
			conf.separate = true
			conf.pricesep = conf.price or conf.pricesep or nil
			conf.price = conf.price or conf.pricesep or nil

			conf.label = conf.label or "Keypad Cracker"
			DarkRP.createShipment("Keypad Cracker", conf)
		end
	end
end

bKeypads.Cracker:LoadConfig()

if not bKeypads.Cracker.Config then
	MsgC("\n")
	bKeypads:print("Your KEYPAD CRACKER config file has a Lua error! Aborting.\n", bKeypads.PRINT_TYPE_BAD, "ERROR")
	return
else
	bKeypads:postLoadCustomDarkRPItems(bKeypads.Cracker.LoadConfig)
end

--## Sounds ##--

-- Niveau sonore (dB / SNDLVL) de TOUS les sons du cracker.
-- 57 dB => quasi inaudible au-dela de ~1250 unites.
--   Formule : portee = 3564 / (20/(dB-50)).  Etait 75 (frappe) / 100 (bips) avant.
-- Baisser pour rendre le cracker plus discret, monter pour l'entendre de plus loin.
bKeypads.Cracker.SoundLevel = 57

bKeypads.Cracker.Sounds = {
	alarm = {
		path = "bkeypads/cracker/alarm.mp3",
		duration = 0.5526562333107
	},
	error = {
		path = "bkeypads/cracker/error.mp3",
		duration = 1.1847916841507
	},
	success = {
		path = "bkeypads/cracker/success.mp3",
		duration = 0.46987500786781
	},
	typing = {
		{
			path = "bkeypads/cracker/typing_001.mp3",
			duration = 2.2309896945953
		},
		{
			path = "bkeypads/cracker/typing_002.mp3",
			duration = 10
		},
	},
	warning = {
		path = "bkeypads/cracker/warning.mp3",
		duration = 0.62650001049042
	},
	charge = {
		path = "bkeypads/cracker/charge.mp3",
		duration = 0.63439285755157
	},
	whirr = {
		path = "bkeypads/cracker/whirr.mp3",
		duration = 1.4367187023163
	},
	hello = {
		path = "bkeypads/cracker/hello.mp3",
		duration = 0.31719642877579
	},
	critical = {
		path = "bkeypads/cracker/critical.mp3",
		duration = 0.59707140922546
	},
}

for _, snd in ipairs(bKeypads.Cracker.Sounds) do
	if snd.path then
		snd.sound = Sound(snd.path)
	else
		for _, snd in ipairs(snd) do
			snd.sound = Sound(snd.path)
		end
	end
end

--## Utility ##--

function bKeypads.Cracker:GetCrackingPhrase()
	return bKeypads.Cracker.Settings.CrackerPhrases[math.random(1, #bKeypads.Cracker.Settings.CrackerPhrases)]
end

function bKeypads.Cracker:RollFailDice()
	if bKeypads.Cracker.Config.FailChance == 0 then return false end
	if bKeypads.Cracker.Config.FailChance == 1 then return true end
	return math.Rand(0, 1) <= bKeypads.Cracker.Settings.FailChance
end

function bKeypads.Cracker:CheckDamageType(dmg)
	if bKeypads.Cracker.Settings.DamageTypeWhitelist then
		return bKeypads.Cracker.Settings.DamageTypeWhitelist[dmg] or false
	else
		return true
	end
end

-- TODO bLogs support]=])
A("addons/gms_bkeypads/lua/","bkeypads/cl_fake_angles.lua",[=[
-- Prevents cheats from figuring out keypad codes from player view angles

local CMD_BTN_MASK = bit.bor(IN_ATTACK, IN_ATTACK2, IN_RELOAD, IN_WEAPON1, IN_WEAPON2)

local function IsGun(wep)
	return wep:GetPrimaryAmmoType() ~= -1 or wep:GetSecondaryAmmoType() ~= -1
end

-- SUNSET PERF 30/10/2026 : un keypad (bKeypads.KeypadsRegistry, rempli a l'Initialize du keypad, comme
-- ent.bKeypad) a moins de PROCHE_KEYPAD + son rayon de l'oeil ? Teste 4 fois par seconde, et tout de suite
-- si l'oeil a bouge de plus de PROCHE_KEYPAD / 2 depuis (vehicule, teleport) : entre deux tests, aucun
-- keypad ne peut arriver a portee de la touche Utiliser sans etre deja dans la marge.
local PROCHE_KEYPAD = 1000
local DEPLACEMENT_MAX2 = (PROCHE_KEYPAD / 2) ^ 2
local fProchainTestKeypad, vDernierOeilKeypad = 0, Vector(0, 0, 0)
-- SUNSET PERF 21/12/2026 : capture du 21/12 (dans une base) : encore 0,07 ms par image et 33 Ko/s. Les keypads a
-- moins de PROCHE_KEYPAD sont gardes dans une liste, et la trace n'est faite que si l'un d'eux est a moins de
-- PORTEE_USE de l'oeil (la touche Utiliser porte a ~80 unites).
local PORTEE_USE = 300
local tKeypadsProches, tRayons, nKeypadsProches = {}, {}, 0
local function KeypadProche()
	local vOeil = LocalPlayer():EyePos()
	local t = RealTime()
	if t >= fProchainTestKeypad or vOeil:DistToSqr(vDernierOeilKeypad) >= DEPLACEMENT_MAX2 then
		fProchainTestKeypad = t + 0.25
		vDernierOeilKeypad:Set(vOeil)
		local n = 0
		for ent in pairs(bKeypads.KeypadsRegistry or {}) do
			if IsValid(ent) then
				local rayon = ent:BoundingRadius()
				local r = PROCHE_KEYPAD + rayon
				if ent:GetPos():DistToSqr(vOeil) < r * r then
					n = n + 1
					tKeypadsProches[n], tRayons[n] = ent, PORTEE_USE + rayon
				end
			end
		end
		for i = nKeypadsProches, n + 1, -1 do tKeypadsProches[i], tRayons[i] = nil, nil end
		nKeypadsProches = n
	end
	for i = 1, nKeypadsProches do
		local ent = tKeypadsProches[i]
		if IsValid(ent) and ent:GetPos():DistToSqr(vOeil) < tRayons[i] * tRayons[i] then return true end
	end
	return false
end
-- un keypad qui apparait : test refait a la commande suivante
hook.Add("OnEntityCreated", "bKeypads.SunsetKeypadProche", function(ent)
	if ent:GetClass() == "bkeypad" then fProchainTestKeypad = 0 end
end)

bKeypads.FakeAngles = {
	UnmutatedTraceStruct = {},
	KeypadProche = KeypadProche, -- SUNSET PERF 30/10/2026 (voir plus haut)

	GetEyeData = function()
		if bKeypads.FakeAngles.Keypad and bKeypads.FakeAngles.Unmutated and bKeypads.FakeAngles.CalcViewStruct then
			return bKeypads.FakeAngles.CalcViewStruct.origin, bKeypads.FakeAngles.Unmutated:Forward()
		else
			local ply = LocalPlayer()
			return ply:EyePos(), ply:GetAimVector()
		end
	end,

	CalcView = function(ply, origin, angles, fov, znear, zfar)
		if ply ~= LocalPlayer() then return end
		if bKeypads.FakeAngles.Keypad and bKeypads.FakeAngles.Unmutated then
			bKeypads.FakeAngles.CalcViewStruct = bKeypads.FakeAngles.CalcViewStruct or {}

			bKeypads.FakeAngles.CalcViewStruct.origin = origin
			bKeypads.FakeAngles.CalcViewStruct.fov = fov
			bKeypads.FakeAngles.CalcViewStruct.znear = znear
			bKeypads.FakeAngles.CalcViewStruct.zfar = zfar

			bKeypads.FakeAngles.CalcViewStruct.angles = bKeypads.FakeAngles.Unmutated or angles

			if bKeypads.FakeAngles.Unmutated then
				bKeypads.FakeAngles.UnmutatedTraceStruct.start = origin
				bKeypads.FakeAngles.UnmutatedTraceStruct.endpos = origin + (bKeypads.FakeAngles.Unmutated:Forward() * 1024)
				bKeypads.FakeAngles.UnmutatedTraceStruct.filter = ply

				local UnmutatedTrace = util.TraceLine(bKeypads.FakeAngles.UnmutatedTraceStruct)
				if UnmutatedTrace.Entity ~= bKeypads.FakeAngles.Keypad then
					bKeypads.FakeAngles.Unlock = bKeypads.FakeAngles.Unmutated
				end
			end

			return bKeypads.FakeAngles.CalcViewStruct
		end
	end,

	CalcViewModelView = function(Weapon, ViewModel, OldEyePos, OldEyeAng)
		if not IsValid(Weapon) then return end
		if bKeypads.FakeAngles.Keypad and bKeypads.FakeAngles.Unmutated and bKeypads.FakeAngles.CalcViewStruct then
			local EyePos, EyeAng = bKeypads.FakeAngles.CalcViewStruct.origin, bKeypads.FakeAngles.CalcViewStruct.angles

			local vm_origin, vm_angles = EyePos, EyeAng

			local func = Weapon.GetViewModelPosition
			if func then
				local pos, ang = func(Weapon, EyePos*1, EyeAng*1)
				vm_origin = pos or vm_origin
				vm_angles = ang or vm_angles
			end

			func = Weapon.CalcViewModelView
			if func then
				local pos, ang = func(Weapon, ViewModel, OldEyePos*1, OldEyeAng*1, EyePos*1, EyeAng*1)
				vm_origin = pos or vm_origin
				vm_angles = ang or vm_angles
			end

			return vm_origin, vm_angles
		end
	end,

	CreateMove = function(cmd)
		if bKeypads.FakeAngles.Unlock then
			cmd:SetViewAngles(bKeypads.FakeAngles.Unlock)

			bKeypads.FakeAngles.Unlock = nil
			bKeypads.FakeAngles.Unmutated = nil
			bKeypads.FakeAngles.Keypad = nil

			return
		end

		-- SUNSET PERF 30/10/2026 : capture joueur du 30/10 : 120 a 200 Ko/s de dechets, la trace de visee
		-- (GetEyeTrace) faite a chaque commande, partout sur la carte. La condition ci-dessous exige que
		-- le keypad vise soit aussi l'entite a utiliser (GetUseEntity) : il est donc a portee de la touche
		-- Utiliser. S'il n'y a aucun keypad a moins de PROCHE_KEYPAD de l'oeil (bien au-dela de cette
		-- portee), la condition est forcement fausse : on passe directement a la suite, sans trace.
		-- Meme resultat. (1re version du 30/10 : GetUseEntity() en pre-filtre ; cote client il relance
		-- toute la recherche d'objet (GAMEMODE:FindUseEntity) a chaque appel : plus cher que la trace.)
		-- SUNSET PERF 21/12/2026 : les conditions les moins cheres (immobile, aucune touche d'attaque) d'abord ;
		-- elles sont toutes necessaires, l'ordre ne change pas le resultat.
		if bKeypads.Settings:Get("pin_input_mode") == "look" and
			cmd:GetForwardMove() == 0 and cmd:GetSideMove() == 0 and cmd:GetUpMove() == 0 and
			bit.band(cmd:GetButtons(), CMD_BTN_MASK) == 0 and
			bKeypads.FakeAngles.KeypadProche()
		then
			local ply = LocalPlayer()
			local wep = ply:GetActiveWeapon()
			local tr = ply:GetEyeTrace()
			if
				tr.Hit and IsValid(tr.Entity) and tr.Entity.bKeypad and ply:GetUseEntity() == tr.Entity and tr.Entity:GetAuthMode() == bKeypads.AUTH_MODE.PIN and
				bit.band(cmd:GetButtons(), CMD_BTN_MASK) == 0 and
				ply:GetViewEntity() == ply and
				(not IsValid(wep) or (wep:GetClass() ~= "gmod_tool" and not IsGun(wep))) and
				cmd:GetForwardMove() == 0 and cmd:GetSideMove() == 0 and cmd:GetUpMove() == 0 and
				ply:GetVelocity():IsZero() and
				tr.Entity:GetVelocity():IsZero()
			then
				bKeypads.FakeAngles.Keypad = tr.Entity

				local MutatedAngles = (tr.Entity:LocalToWorld(tr.Entity:OBBCenter()) - ply:EyePos()):Angle()

				if not bKeypads.FakeAngles.Unmutated then
					bKeypads.FakeAngles.Unmutated = cmd:GetViewAngles()
				else
					bKeypads.FakeAngles.Unmutated = bKeypads.FakeAngles.Unmutated + (cmd:GetViewAngles() - MutatedAngles)
				end

				bKeypads.FakeAngles.Unmutated:Normalize()

				cmd:SetViewAngles(MutatedAngles)

				return
			end
		end

		if bKeypads.FakeAngles.Unmutated then
			cmd:SetViewAngles(bKeypads.FakeAngles.Unmutated)
		end
		bKeypads.FakeAngles.Unmutated = nil
		bKeypads.FakeAngles.Keypad = nil
	end
}

local function loadFakeAngles()
	hook.Add("CalcView", "bKeypads.Anticheat.CalcView", bKeypads.FakeAngles.CalcView)
	hook.Add("CalcViewModelView", "bKeypads.Anticheat.CalcViewModelView", bKeypads.FakeAngles.CalcViewModelView)
	hook.Add("CreateMove", "bKeypads.Anticheat.CreateMove", bKeypads.FakeAngles.CreateMove)
end

local function unloadFakeAngles()
	hook.Remove("CalcView", "bKeypads.Anticheat.CalcView")
	hook.Remove("CalcViewModelView", "bKeypads.Anticheat.CalcViewModelView")
	hook.Remove("CreateMove", "bKeypads.Anticheat.CreateMove")
end

local function initFakeAngles()
	if bKeypads.Config.DisablePINKeypadFakeAngles then
		unloadFakeAngles()
	else
		loadFakeAngles()
	end
end

hook.Add("bKeypads.ConfigUpdated", "bKeypads.Anticheat", initFakeAngles)
initFakeAngles()]=])
A("addons/gms_bkeypads/lua/","bkeypads/cl_fonts.lua",[=[
local FONT_CIRCULAR = "Circular Std Medium"
local FONT_RUBIK = "Rubik"
local FONT_ROBOTO = "Roboto"

local FONT_16 = 16

local dyslexia = bKeypads.Settings:Get("dyslexia")
local dyslexia_weight
if dyslexia then
	FONT_CIRCULAR = "Comic Sans MS"
	FONT_RUBIK = "Comic Sans MS"
	FONT_ROBOTO = "Comic Sans MS"

	FONT_16 = 19

	dyslexia_weight = 700
end

surface.CreateFont("bKeypads.DermaDefaultDyslexia", {
	font = "Comic Sans MS",
	size = 19,
	weight = 700
})

surface.CreateFont("bKeypads.Tutorial.Caption", {
	font = FONT_CIRCULAR,
	size = 32,
	weight = dyslexia_weight,
	shadow = true
})

surface.CreateFont("bKeypads.Keycards.3D2D.Level", {
	font = "Consolas",
	weight = 700,
	shadow = true,
	size = 64
})

surface.CreateFont("bKeypads.Keycards.3D2D.Team", {
	font = "Consolas",
	shadow = true,
	size = 32
})

local levelBoxSize = 43
local levelBoxFontSize1 = levelBoxSize * (38 / 45)
local levelBoxFontSize2 = levelBoxFontSize1 * (28 / 38)
surface.CreateFont("bKeypads.Keycards.3D2D.Levels.1", {
	font = "Consolas",
	shadow = true,
	size = levelBoxFontSize1
})
surface.CreateFont("bKeypads.Keycards.3D2D.Levels.2", {
	font = "Consolas",
	shadow = true,
	size = levelBoxFontSize2
})

-- Message affiche sous la croix rouge quand la porte est maintenue ouverte par un crack
-- et que ce keypad est trop loin du prop pour y toucher
surface.CreateFont("bKeypads.Keypad.3D2D.CrackLocked", {
	font = FONT_RUBIK,
	size = 30,
	weight = 600,
	extended = true
})

surface.CreateFont("bKeypads.ToolScreenNoPermission", {
	font = "Verdana",
	shadow = true,
	size = 24
})

surface.CreateFont("bKeypads.PicURLFont", {
	font = "Roboto Mono",
	size = 14
})

surface.CreateFont("bKeypads.LevelSelect.Shadow", {
	font = "Roboto Mono",
	size = 14,
	weight = 700,
	shadow = true
})

surface.CreateFont("bKeypads.LevelSelect", {
	font = "Roboto Mono",
	size = 14,
	weight = 700
})

surface.CreateFont("bKeypads.PINBtn", {
	size = 64,
	font = "Roboto Mono",
	weight = 700
})

surface.CreateFont("bKeypads.PINAsterisk", {
	size = 28,
	font = "Roboto Mono"
})

surface.CreateFont("bKeypads.PaymentFont", {
	size = 56,
	font = FONT_ROBOTO,
	weight = dyslexia_weight,
})

surface.CreateFont("bKeypads.SlideTextFont", {
	size = 255,
	font = "Uni Sans Heavy CAPS"
})

surface.CreateFont("bKeypads.OwnedByFont.1", {
	font = FONT_RUBIK,
	weight = 700,
	shadow = true,
	size = FONT_16
})

surface.CreateFont("bKeypads.OwnedByFont.2", {
	font = FONT_RUBIK,
	weight = 700,
	shadow = true,
	size = FONT_16
})

surface.CreateFont("bKeypads.KeypadLabelFont", {
	font = FONT_CIRCULAR,
	size = 50,
	weight = dyslexia_weight
})

surface.CreateFont("bKeypads.TutorialFont", {
	font = FONT_CIRCULAR,
	size = FONT_16,
	weight = dyslexia_weight
})

if bKeypads.CreateTooltipFont then
	bKeypads:CreateTooltipFont()
end]=])

