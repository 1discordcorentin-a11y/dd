-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_d979e8552cc8.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_fortnitebag.lua",[=[
ashop.RegisterPremade("Fortnite Bag", {
        requireWorkshop = "2808525184",

        objectTypes = {
            {
                "Wearables",
                {"ValveBiped.Bip01_Spine2"},
                ashop.L('ClothesDefaultBack')
            },
        },

        items = {
            {
                name = "Adventure Bag",
                rendering = 1,
                metadata = {
                    [1] = 'models/adventure bag/adventure bag.mdl',
                    [3] = Vector(5.375, -0.75, 0),
                    [4] = Angle(0, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Adventure Bag 2",
                rendering = 1,
                metadata = {
                    [1] = 'models/adventure bag/adventure bag.mdl',
                    [3] = Vector(5.375, -0.75, 0),
                    [4] = Angle(0, 90.3125, 89.875),
                    [10] = false,
                    [11] = 0
                },
            },

            {
                name = "Adventure Bag 3",
                rendering = 1,
                metadata = {
                    [1] = 'models/adventure bag/adventure bag.mdl',
                    [3] = Vector(5.375, -0.75, 0),
                    [4] = Angle(0, 90.3125, 89.875),
                    [10] = false,
                    [11] = 2
                },
            },

            {
                name = "Alien Bag",
                rendering = 1,
                metadata = {
                    [1] = 'models/alien backpack/alien backpack.mdl',
                    [4] = Angle(0, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Antidote Bag",
                rendering = 1,
                metadata = {
                    [1] = 'models/antidote/antidote.mdl',
                    [3] = Vector(4.8125, 0, 0),
                    [4] = Angle(0, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Antidote Purple Bag",
                rendering = 1,
                metadata = {
                    [1] = 'models/antidote purple/antidote purple.mdl',
                    [3] = Vector(-5.375, 0, 0),
                    [4] = Angle(0, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Antidote Toxin Bag",
                rendering = 1,
                metadata = {
                    [1] = 'models/antidote toxin/antidote toxin.mdl',
                    [3] = Vector(-5.375, -0.75, 0),
                    [4] = Angle(0, 94.90625, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Basecamp Bag Hazard",
                rendering = 1,
                metadata = {
                    [1] = 'models/basecamp bag hazard/basecamp bag hazard.mdl',
                    [3] = Vector(5.5, 0, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Blade Bag",
                rendering = 1,
                metadata = {
                    [1] = 'models/blade bag/blade bag.mdl',
                    [3] = Vector(5.09375, 0.0625, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Blade Bag Chic",
                rendering = 1,
                metadata = {
                    [1] = 'models/blade bag chic/blade bag chic.mdl',
                    [3] = Vector(5.09375, -0.90625, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Blade Bag Yellow",
                rendering = 1,
                metadata = {
                    [1] = 'models/blade bag yellow/blade bag yellow.mdl',
                    [3] = Vector(5.09375, -0.90625, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Cryo Chamber",
                rendering = 1,
                metadata = {
                    [1] = 'models/cryo chamber/cryo chamber.mdl',
                    [3] = Vector(1.3125, -0.90625, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Double Play",
                rendering = 1,
                metadata = {
                    [1] = 'models/double play/double play.mdl',
                    [3] = Vector(4.375, 0.625, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Foundations Cape",
                rendering = 1,
                metadata = {
                    [1] = 'models/foundations cape/foundations cape.mdl',
                    [3] = Vector(-55, 4.9375, 3.96875),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Foxbow Quivers",
                rendering = 1,
                metadata = {
                    [1] = 'models/foxbow quivers/foxbow quivers.mdl',
                    [3] = Vector(5.65625, -0.46875, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Foxbow Quivers 2",
                rendering = 1,
                metadata = {
                    [1] = 'models/foxbow quivers/foxbow quivers.mdl',
                    [3] = Vector(5.65625, -0.46875, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Hot Wings",
                rendering = 1,
                metadata = {
                    [1] = 'models/hot wings/hot wings.mdl',
                    [3] = Vector(4.375, 0.625, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Hot Wings 2",
                rendering = 1,
                metadata = {
                    [1] = 'models/hot wings/hot wings.mdl',
                    [3] = Vector(4.375, 0.625, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 1,
                },
            },

            {
                name = "Mechafusion Interface",
                rendering = 1,
                metadata = {
                    [1] = 'models/mechafusion interface/mechafusion interface.mdl',
                    [3] = Vector(4.375, 0.625, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Mechafusion Interface 2",
                rendering = 1,
                metadata = {
                    [1] = 'models/mechafusion interface/mechafusion interface.mdl',
                    [3] = Vector(4.375, 0.625, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 1,
                },
            },

            {
                name = "Mechafusion Interface 3",
                rendering = 1,
                metadata = {
                    [1] = 'models/mechafusion interface/mechafusion interface.mdl',
                    [3] = Vector(4.375, 0.625, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 2,
                },
            },

            {
                name = "Jumpkit",
                rendering = 1,
                metadata = {
                    [1] = 'models/mechafusion jumpkit/mechafusion jumpkit.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 2,
                },
            },

            {
                name = "Offworld Rig",
                rendering = 1,
                metadata = {
                    [1] = 'models/offworld rig/offworld rig.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 2,
                },
            },

            {
                name = "Ooze Chamber",
                rendering = 1,
                metadata = {
                    [1] = 'models/ooze chamber/ooze chamber.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Ooze Chamber 2",
                rendering = 1,
                metadata = {
                    [1] = 'models/ooze chamber/ooze chamber.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 1,
                },
            },

            {
                name = "Ooze Chamber 3",
                rendering = 1,
                metadata = {
                    [1] = 'models/ooze chamber/ooze chamber.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 2,
                },
            },

            {
                name = "Prospecte",
                rendering = 1,
                metadata = {
                    [1] = 'models/prospect/prospecte.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Psytronic Bow",
                rendering = 1,
                metadata = {
                    [1] = 'models/psytronic bow/psytronic bow.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Psytronic Bow 2",
                rendering = 1,
                metadata = {
                    [1] = 'models/psytronic bow/psytronic bow.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 1,
                },
            },

            {
                name = "Psytronic Bow 3",
                rendering = 1,
                metadata = {
                    [1] = 'models/psytronic bow/psytronic bow.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 2,
                },
            },

            {
                name = "Ready Ruck",
                rendering = 1,
                metadata = {
                    [1] = 'models/ready ruck/ready ruck.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Ready Ruck Green",
                rendering = 1,
                metadata = {
                    [1] = 'models/ready ruck/ready ruck green.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Ready Ruck White",
                rendering = 1,
                metadata = {
                    [1] = 'models/ready ruck/ready ruck white.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Shattered Wings",
                rendering = 1,
                metadata = {
                    [1] = 'models/shattered wings/shattered wings.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Shots and shells",
                rendering = 1,
                metadata = {
                    [1] = 'models/shots and shells/shots and shells.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 101.3125, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Slashed",
                rendering = 1,
                metadata = {
                    [1] = 'models/slashed/slashed.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 101.3125, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Star Surge",
                rendering = 1,
                metadata = {
                    [1] = 'models/star surge/star surge.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 83.9375, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Star Surge 2",
                rendering = 1,
                metadata = {
                    [1] = 'models/star surge/star surge.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 83.9375, 89.875),
                    [10] = false,
                    [11] = 1,
                },
            },

            {
                name = "Tackle Box",
                rendering = 1,
                metadata = {
                    [1] = 'models/tackle box/tackle box.mdl',
                    [3] = Vector(4.375, -1.1875, 0),
                    [4] = Angle(-0.21875, 83.9375, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Tahna",
                rendering = 1,
                metadata = {
                    [1] = 'models/tahna/tahna.mdl',
                    [3] = Vector(3.125, -1.875, 0),
                    [4] = Angle(-0.21875, 83.9375, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Tackle Box Riptide",
                rendering = 1,
                metadata = {
                    [1] = 'models/tackle box riptide/tackle box riptide.mdl',
                    [3] = Vector(3.125, -1.875, 0),
                    [4] = Angle(-0.21875, 83.9375, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Trendsetter",
                rendering = 1,
                metadata = {
                    [1] = 'models/trendsetter/trendsetter.mdl',
                    [3] = Vector(6.34375, -1.59375, 0),
                    [4] = Angle(-0.21875, 83.9375, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Vintage",
                rendering = 1,
                metadata = {
                    [1] = 'models/vintage/vintage.mdl',
                    [3] = Vector(6.34375, -1.59375, 0),
                    [4] = Angle(-0.21875, 83.9375, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },
        }
    }
)]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_fortnitebag2.lua",[=[
ashop.RegisterPremade("Fortnite Bag 2", {
        requireWorkshop = "2664401004",

        objectTypes = {
            {
                "Wearables",
                {"ValveBiped.Bip01_Spine2"},
                ashop.L('ClothesDefaultBack')
            },
        },

        items = {
            {
                name = "Unicorn",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/summerunicorn.mdl',
                    [3] = Vector(-8.03125, -4.8125, 0),
                    [4] = Angle(-0.21875, 83.9375, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Animal Jacket",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/animaljackets.mdl',
                    [3] = Vector(-8.03125, -4.8125, 0),
                    [4] = Angle(-0.21875, 83.9375, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Animal Jacket",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/animalmale.mdl',
                    [3] = Vector(-8.03125, -4.8125, 0),
                    [4] = Angle(-0.21875, 83.9375, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Arctic Sniper",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/arcticsniper.mdl',
                    [3] = Vector(0.90625, -2.28125, 0),
                    [4] = Angle(-0.21875, 83.9375, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Battle Shroud",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/battleshroud.mdl',
                    [3] = Vector(-29.125, -3.125, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Bear Halloween",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/bearhalloween.mdl',
                    [3] = Vector(-0.0625, -3.125, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Bear Independance",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/bearindependence.mdl',
                    [3] = Vector(-0.0625, -3.125, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Bear Panda",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/bearpanda.mdl',
                    [3] = Vector(-7.3125, -4.65625, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Viking Wings",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/darkviking.mdl',
                    [3] = Vector(-15.5625, -6.46875, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Wukong",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/wukong.mdl',
                    [3] = Vector(-2.28125, -4.8125, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Biker",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/biker.mdl',
                    [3] = Vector(-2.28125, -4.8125, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Biker Male",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/bikermale.mdl',
                    [3] = Vector(-5.375, -4.65625, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Birthday",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/birthday.mdl',
                    [3] = Vector(-5.375, -4.65625, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Black Shield",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/blackshield.mdl',
                    [3] = Vector(-5.375, -4.65625, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Black Widow",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/blackwidow.mdl',
                    [3] = Vector(-17.25, -5.5, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Black Widow Male",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/blackwidowmale.mdl',
                    [3] = Vector(-5.21875, -3, 0),
                    [4] = Angle(-0.21875, 95.8125, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Blue Badass",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/bluebadass.mdl',
                    [3] = Vector(-1.1875, -3.28125, 0),
                    [4] = Angle(-0.21875, 95.8125, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Blue Samurai",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/bluesamurai.mdl',
                    [3] = Vector(-4.25, -6.46875, 0),
                    [4] = Angle(-0.21875, 95.8125, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Brite Bag",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/britebag.mdl',
                    [3] = Vector(-7.46875, -4.8125, 0),
                    [4] = Angle(-0.21875, 95.8125, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Buckles",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/buckles.mdl',
                    [3] = Vector(-7.46875, -4.8125, 0),
                    [4] = Angle(-0.21875, 95.8125, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Burger",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/burger.mdl',
                    [3] = Vector(-7.46875, -4.8125, 0),
                    [4] = Angle(-0.21875, 95.8125, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },
            
            {
                name = "Candy Girl",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/candygirl.mdl',
                    [3] = Vector(-2.71875, -4.8125, 0),
                    [4] = Angle(-0.21875, 95.8125, 89.875),
                    [10] = false,
                    [11] = 0,
                },
            },

            {
                name = "Car Bide",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/carbide.mdl',
                    [3] = Vector(-2.71875, -4.8125, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Clown",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/clown.mdl',
                    [3] = Vector(-2.71875, -4.8125, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Clown Male",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/clownmale.mdl',
                    [3] = Vector(-2.71875, -4.8125, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Crested Cape",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/crestedcape.mdl',
                    [3] = Vector(-10.125, -0.1875, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Dark Bomber",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/darkbomber.mdl',
                    [3] = Vector(-3.5625, -2, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Dark Paint Baller",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/darkpaintballer.mdl',
                    [3] = Vector(-3.5625, -2, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Delos Muertos",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/delosmuertos.mdl',
                    [3] = Vector(-3.5625, -2, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Detective Dark Male",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/detectivedarkmale.mdl',
                    [3] = Vector(-3.5625, -3.28125, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Detective Male",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/detectivemale.mdl',
                    [3] = Vector(-3.8125, -5.375, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Diesel Punk",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/dieselpunk.mdl',
                    [3] = Vector(-3.8125, -5.375, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Diesel Punk Male",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/dieselpunkmale.mdl',
                    [3] = Vector(-3.8125, -5.375, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Egg Shell",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/eggshell.mdl',
                    [3] = Vector(-3.8125, -4.9375, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Evil Cowboy",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/evilcowboy.mdl',
                    [3] = Vector(-3.8125, -4.9375, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Exercise",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/exercise.mdl',
                    [3] = Vector(-3.8125, -4.9375, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Exercise Male",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/exercisemale.mdl',
                    [3] = Vector(-3.8125, -4.9375, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Fighter Pilot",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/fighterpilot.mdl',
                    [3] = Vector(-5.09375, -3.5625, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Garage Band",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/garageband.mdl',
                    [3] = Vector(-5.09375, -3.5625, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Garage Band Male",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/garagebandmale.mdl',
                    [3] = Vector(-3.96875, -4.9375, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Ghost Portal",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/ghostportal.mdl',
                    [3] = Vector(-6.46875, -3.40625, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Ginger Bread",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/gingerbread.mdl',
                    [3] = Vector(-9.40625, -5.09375, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Ginger Man",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/gingerman.mdl',
                    [3] = Vector(-6.34375, -3, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Guanyu",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/guanyu.mdl',
                    [3] = Vector(-2, -2.84375, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Hacivat",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/hacivat.mdl',
                    [3] = Vector(-13.34375, -4.8125, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Hamster",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/hamster.mdl',
                    [3] = Vector(-6.46875, -4.8125, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Hard Boiled",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/hardboiled.mdl',
                    [3] = Vector(-6.46875, -4.8125, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Hatchback",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/hatchback.mdl',
                    [3] = Vector(-6.46875, -4.8125, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Hazmat",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/hazmat.mdl',
                    [3] = Vector(-10.8125, -4.8125, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Heist",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/heist.mdl',
                    [3] = Vector(-5.5, -4.8125, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Heist Briefcase",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/heistbriefcase.mdl',
                    [3] = Vector(-5.5, -4.8125, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Hippie",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/hippie.mdl',
                    [3] = Vector(-5.5, -4.8125, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Hippie Guitar",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/hippieguitar.mdl',
                    [3] = Vector(-5.5, -4.8125, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Horned Mask Male",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/hornedmaskmale.mdl',
                    [3] = Vector(-5.5, -4.8125, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Ice King",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/iceking.mdl',
                    [3] = Vector(-30.9375, -2.84375, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Jailbirds",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/jailbirds.mdl',
                    [3] = Vector(-3.125, -2.84375, 0),
                    [4] = Angle(-0.21875, 90.3125, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Jetpack",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/jetpack.mdl',
                    [3] = Vector(-10.96875, -2.84375, 0),
                    [4] = Angle(-0.21875, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Mad Commander",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/madcommander.mdl',
                    [3] = Vector(-5.09375, -2.84375, 0),
                    [4] = Angle(-0.21875, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Mad Commander Male",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/madcommandermale.mdl',
                    [3] = Vector(-8.3125, -2.84375, 0),
                    [4] = Angle(-0.21875, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Medic",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/medic.mdl',
                    [3] = Vector(-8.3125, -2.84375, 0),
                    [4] = Angle(-0.21875, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Medic Male",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/medicmale.mdl',
                    [3] = Vector(-5.375, -3.6875, 0),
                    [4] = Angle(-0.21875, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Merman",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/merman.mdl',
                    [3] = Vector(-10.53125, -3.6875, 0),
                    [4] = Angle(-0.21875, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Military Fashion",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/militaryfashion.mdl',
                    [3] = Vector(-5.375, -3.6875, 0),
                    [4] = Angle(-0.21875, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Military Modern",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/modernmilitary.mdl',
                    [3] = Vector(-5.375, -3.6875, 0),
                    [4] = Angle(-0.21875, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Moth",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/moth.mdl',
                    [3] = Vector(-27.4375, 0.34375, 0),
                    [4] = Angle(-0.21875, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Nerd",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/nerd.mdl',
                    [3] = Vector(-2.28125, -2.28125, 0),
                    [4] = Angle(-0.21875, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Nerd Male",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/nerdmale.mdl',
                    [3] = Vector(-2.28125, -2.28125, 0),
                    [4] = Angle(-0.21875, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Nut Cracker",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/nutcracker.mdl',
                    [3] = Vector(-3.125, -3.8125, 0),
                    [4] = Angle(-0.21875, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Octoberfest",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/octoberfest.mdl',
                    [3] = Vector(-3.125, -3.8125, 0),
                    [4] = Angle(-0.21875, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Penguin",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/penguin.mdl',
                    [3] = Vector(-3.125, -3.8125, 0),
                    [4] = Angle(-180, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Pet",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/pet.mdl',
                    [3] = Vector(-7.46875, -6.46875, 0),
                    [4] = Angle(-180, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Pizza Pit",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/pizzapit.mdl',
                    [3] = Vector(-4.9375, -5.21875, 0),
                    [4] = Angle(-0.21875, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Plague",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/plague.mdl',
                    [3] = Vector(-4.9375, -5.21875, 0),
                    [4] = Angle(-0.21875, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Raven",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/raven.mdl',
                    [3] = Vector(-11.65625, 0.1875, 0),
                    [4] = Angle(-0.21875, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Raven Quill",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/ravenquill.mdl',
                    [3] = Vector(-11.09375, -2.28125, 0),
                    [4] = Angle(-0.21875, 85.75, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Red Shield",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/redshield.mdl',
                    [3] = Vector(-7.1875, -3, 0),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Samurai Blue",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/samuraiblue.mdl',
                    [3] = Vector(-0.46875, -10.53125, 4.375),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Samurai Blue",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/samuraiblue.mdl',
                    [3] = Vector(-0.46875, -10.53125, 4.375),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Samurai Ultra",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/samuraiultra.mdl',
                    [3] = Vector(-13.1875, -6.34375, 1.3125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Scare Crow",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/scarecrow.mdl',
                    [3] = Vector(0.0625, -5.375, 1.3125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Scuba",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/scuba.mdl',
                    [3] = Vector(-6.0625, -5.375, 1.3125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Scuba Male",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/scubamale.mdl',
                    [3] = Vector(-6.0625, -5.375, 1.3125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Shark",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/shark.mdl',
                    [3] = Vector(-6.0625, -5.375, 1.3125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Sniper Hood",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/sniperhood.mdl',
                    [3] = Vector(-10.96875, -5.375, 1.3125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Snowboard",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/snowboard.mdl',
                    [3] = Vector(-4.9375, -5.375, 1.3125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Snowman",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/snowman.mdl',
                    [3] = Vector(-4.9375, -5.375, 1.3125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Speedy",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/speedy.mdl',
                    [3] = Vector(-4.9375, -5.375, 1.3125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Standard Issue",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/standardissue.mdl',
                    [3] = Vector(-4.9375, -5.375, 1.3125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Street Tracer",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/streetracer.mdl',
                    [3] = Vector(-8.03125, -2.71875, 1.3125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Street Tracer Cobra",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/streetracercobra.mdl',
                    [3] = Vector(-9.96875, -1.4375, 2.15625),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Summer Male",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/summermale.mdl',
                    [3] = Vector(-4.53125, -2.28125, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Sushi Chef",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/sushichef.mdl',
                    [3] = Vector(-6.46875, -4.25, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Sushi Chef Male",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/sushichefmale.mdl',
                    [3] = Vector(-6.46875, -4.25, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Tactical Badass",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/tacticalbadass.mdl',
                    [3] = Vector(-6.46875, -4.25, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Tactical Santa",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/tacticalsanta.mdl',
                    [3] = Vector(-6.46875, -4.25, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Ultra Rare",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/ultrarare.mdl',
                    [3] = Vector(-6.46875, -4.25, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Ultra Rare Male",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/ultrararemale.mdl',
                    [3] = Vector(-10.96875, -4.25, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Vampire",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/vampire.mdl',
                    [3] = Vector(-20.875, -9.28125, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Venturion Cape",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/venturioncape.mdl',
                    [3] = Vector(-37.9375, -6.625, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Waveform",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/waveform.mdl',
                    [3] = Vector(-12.5, -3.8125, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Viking",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/viking.mdl',
                    [3] = Vector(-5.65625, -3.8125, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Wegame",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/wegame.mdl',
                    [3] = Vector(-5.65625, -3.8125, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Winter Ghoul",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/winterghoul.mdl',
                    [3] = Vector(-0.46875, -3.8125, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Winter Holiday",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/winterholiday.mdl',
                    [3] = Vector(-6.46875, -4.53125, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Witch",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/witch.mdl',
                    [3] = Vector(-3.96875, -4.53125, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Wizard",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/wizard.mdl',
                    [3] = Vector(-13.0625, -4.53125, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Wolf",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/wolf.mdl',
                    [3] = Vector(-13.0625, -4.53125, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "WW2 Pilot",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/ww2pilot.mdl',
                    [3] = Vector(-3.8125, -4.53125, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Yellow Zip",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/yellowzip.mdl',
                    [3] = Vector(-3.8125, -4.53125, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },

            {
                name = "Yeti",
                rendering = 1,
                metadata = {
                    [1] = 'models/konnie/asapgaming/fortnite/backpacks/yeti.mdl',
                    [3] = Vector(-3.8125, -4.53125, 1.03125),
                    [4] = Angle(-0.21875, 89.875, 89.875),
                    [10] = false,
                },
            },
        }
        
    }
)]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_gmtower.lua",[=[
ashop.RegisterPremade("GM Tower Accessories", {
        requireWorkshop = "148215278",

        objectTypes = {
            {
                "Wearables",
                {"ValveBiped.Bip01_Head1"},
                "Hat"
            },

            {
                "Wearables",
                {"ValveBiped.Bip01_Head1"},
                "Facemask"
            },

            {
                "Wearables",
                {"ValveBiped.Bip01_Neck1"},
                "Neck"
            },

            {
                "Wearables",
                {"ValveBiped.Bip01_Head1"},
                "Glasses"
            },

            {
                "Wearables",
                {"ValveBiped.Bip01_Spine2"},
                "Back"
            }
        },

        items = {
        {
            name = "Billy Hatcher",
            rendering = 1,
            metadata = {
                [1] = 'models/lordvipes/billyhatcherhat/billyhatcherhat.mdl',
                [3] = Vector(2.0625, -0.90625, 0.71875),
                [4] = Angle(-0.25, -75.1875, -90.40625),
                [12] = 250,
                [13] = Vector(200, 131, 200)
            },
        },

        {
            name = "Black Mage Hat",
            rendering = 1,
            metadata = {
                [1] = 'models/lordvipes/blackmage/blackmage_hat.mdl',
                [3] = Vector(-2.375, -3.0625, -0.0625),
                [4] = Angle(0.25, -62.6875, -90.40625),
                [7] = Vector(0.1875, 0.1875, 0.1875),
            },
        },

        {
            name = "Black Mage Cap",
            rendering = 3,
            metadata = {
                [1] = 'models/lordvipes/blackmage/blackmage_cape.mdl',
                [3] = Vector(-17.5, -20.96875, -0.0625),
                [4] = Angle(0.25, -42.0625, -89.84375),
                [7] = Vector(0.78125, 0.78125, 0.78125),
                [10] = false,
                [11] = 2,
            },
        },

        {
            name = "Cubone Skull",
            rendering = 1,
            metadata = {
                [1] = 'models/lordvipes/cuboneskull/cuboneskull.mdl',
                [3] = Vector(-1.0625, -2.21875, -0.0625),
                [4] = Angle(-0.25, -75.1875, -90.40625),
            },
        },

        {
            name = "Daft Punk",
            rendering = 2,
            metadata = {
                [1] = 'models/lordvipes/daftpunk/thomas.mdl',
                [3] = Vector(3.375, -0.5625, -0.0625),
                [4] = Angle(-0.25, -75.1875, -90.40625),
            },
        },

        {
            name = "General Pepper Hat",
            rendering = 1,
            metadata = {
                [1] = 'models/lordvipes/generalpepperhat/generalpepperhat.mdl',
                [3] = Vector(3.0625, 0.40625, 0.40625),
                [4] = Angle(-0.25, -75.1875, -90.40625),
                [7] = Vector(0.78125, 0.78125, 0.78125),
            },
        },

        {
            name = "Keaton Mask",
            rendering = 2,
            metadata = {
                [1] = 'models/lordvipes/keatonmask/keatonmask.mdl',
                [3] = Vector(2.71875, -0.21875, 0.40625),
                [4] = Angle(-0.25, -70.3125, -90.40625),
                [7] = Vector(0.78125, 0.78125, 0.78125),
            },
        },

        {
            name = "Klonoa Hat",
            rendering = 1,
            metadata = {
                [1] = 'models/lordvipes/klonoahat/klonoahat.mdl',
                [3] = Vector(2.0625, -0.90625, 0.0625),
                [4] = Angle(-0.25, -70.3125, -90.40625),
                [7] = Vector(0.78125, 0.78125, 0.78125),
            },
        },

        {
            name = "Luigi Hat",
            rendering = 1,
            metadata = {
                [1] = 'models/lordvipes/luigihat/luigihat.mdl',
                [3] = Vector(0.5625, 1.21875, 0.0625),
                [4] = Angle(-0.25, -109.9375, -90.40625),
                [7] = Vector(0.78125, 0.78125, 0.78125),
                [12] = 250,
                [13] = Vector(200, 90, 176)
            },
        },

        {
            name = "Majora Mask",
            rendering = 2,
            metadata = {
                [1] = 'models/lordvipes/majoramask/majoramask.mdl',
                [3] = Vector(-2.71875, -6.21875, 0.0625),
                [4] = Angle(-0.25, -74.65625, -90.40625),
                [7] = Vector(0.78125, 0.78125, 0.78125),
                [12] = 200,
                [13] = Vector(200, 105, 200)
            },
        },

        {
            name = "Makar Mask",
            rendering = 2,
            metadata = {
                [1] = 'models/lordvipes/makarmask/makarmask.mdl',
                [3] = Vector(-7.6875, -1.90625, 0.40625),
                [4] = Angle(-0.25, -89.84375, -90.40625),
                [7] = Vector(1.96875, 1.96875, 2.4375),
            },
        },

        {
            name = "Mario Hat",
            rendering = 1,
            metadata = {
                [1] = 'models/lordvipes/mariohat/mariohat.mdl',
                [3] = Vector(1.90625, 0.71875, 0.0625),
                [4] = Angle(-0.25, -90.40625, -90.40625),
                [7] = Vector(0.78125, 0.78125, 0.78125),
            },
        },

        {
            name = "Peach Crown",
            rendering = 1,
            metadata = {
                [1] = 'models/lordvipes/peachcrown/peachcrown.mdl',
                [3] = Vector(5.03125, -1.21875, -0.0625),
                [4] = Angle(-0.25, -73.03125, -90.40625),
                [7] = Vector(0.78125, 0.78125, 0.78125),
            },
        },

        {
            name = "Reds Hat",
            rendering = 1,
            metadata = {
                [1] = 'models/lordvipes/redshat/redshat.mdl',
                [3] = Vector(2.875, 0.71875, -0.21875),
                [4] = Angle(-0.25, -73.03125, -90.40625),
                [7] = Vector(0.78125, 0.78125, 0.78125),
            },
        },

        {
            name = "Serv Bot Head",
            rendering = 2,
            metadata = {
                [1] = 'models/lordvipes/servbothead/servbothead.mdl',
                [3] = Vector(2.875, 0.71875, -0.21875),
                [4] = Angle(-0.25, -73.03125, -90.40625),
                [7] = Vector(0.78125, 0.78125, 0.78125),
            },
        },

        {
            name = "Toad Hat",
            rendering = 1,
            metadata = {
                [1] = 'models/lordvipes/toadhat/toadhat.mdl',
                [3] = Vector(-0.0625, -0.21875, -0.21875),
                [4] = Angle(-0.25, -92.03125, -90.40625),
                [7] = Vector(0.4375, 0.4375, 0.4375),
                [12] = 500,
                [13] = Vector(200, 158, 200)
            },
        },

        {
            name = "Viewtiful Joe Helmet",
            rendering = 2,
            metadata = {
                [1] = 'models/lordvipes/viewtifuljoehelmet/viewtifuljoehelmet.mdl',
                [3] = Vector(2.21875, -0.21875, -0.21875),
                [4] = Angle(-0.25, -83.34375, -90.40625),
                [7] = Vector(0.65625, 0.65625, 0.65625),
                [12] = 300,
                [13] = Vector(200, 107, 41)
            },
        },

        {
            name = "Viewtiful Joe Helmet",
            rendering = 2,
            metadata = {
                [1] = 'models/lordvipes/viewtifuljoehelmet/viewtifuljoehelmet.mdl',
                [3] = Vector(2.21875, -0.21875, -0.21875),
                [4] = Angle(-0.25, -83.34375, -90.40625),
                [7] = Vector(0.65625, 0.65625, 0.65625),
                [12] = 300,
                [13] = Vector(200, 107, 41)
            },
        },

        {
            name = "3D Glasses",
            rendering = 4,
            metadata = {
                [1] = 'models/gmod_tower/3dglasses.mdl',
                [3] = Vector(3.0625, -1.71875, -0.21875),
                [4] = Angle(4.0625, -80.0625, -89.84375),
            },
        },

        {
            name = "Afro",
            rendering = 1,
            metadata = {
                [1] = 'models/gmod_tower/afro.mdl',
                [3] = Vector(5.375, 1.21875, -0.21875),
                [4] = Angle(0.25, -80.0625, -89.84375),
                [12] = 250,
                [13] = Vector(0, 31, 59)
            },
        },

        {
            name = "Aviators",
            rendering = 4,
            metadata = {
                [1] = 'models/gmod_tower/aviators.mdl',
                [3] = Vector(2.5625, -1.40625, 0.0625),
                [4] = Angle(0.25, -80.0625, -89.84375),
                [12] = 110,
                [13] = Vector(200, 119, 96)
            },
        },
    },

    {
        name = "Balloon Icorn",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/balloonicorn_nojiggle.mdl',
            [3] = Vector(17.15625, 2.375, 0.40625),
            [4] = Angle(89.84375, -79.53125, -0.25),
            [7] = Vector(0.78125, 0.78125, 0.78125),
        },
    },

    {
        name = "Baseball Cap",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/baseballcap.mdl',
            [3] = Vector(5.21875, 1.0625, -0.0625),
            [4] = Angle(0, -66.5, -89.84375),
            [7] = Vector(1.09375, 1.09375, 1),
        },
    },

    {
        name = "Batman Mask",
        rendering = 2,
        metadata = {
            [1] = 'models/gmod_tower/batmanmask.mdl',
            [3] = Vector(2.5625, -1.21875, -0.0625),
        },
    },

    {
        name = "Bomberman",
        rendering = 2,
        metadata = {
            [1] = 'models/gmod_tower/bombermanhelmet.mdl',
            [3] = Vector(2.5625, -1.21875, -0.0625),
            [4] = Angle(0, -75.1875, -89.84375),
        },
    },

    {
        name = "Cat ears",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/catears.mdl',
            [3] = Vector(3.71875, -0.5625, -0.0625),
            [4] = Angle(0, -83.875, -89.84375),
        },
    },

    {
        name = "Drink Cap",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/drinkcap.mdl',
            [3] = Vector(3.71875, 0.0625, -0.0625),
            [4] = Angle(0, -77.375, -89.84375),
            [7] = Vector(1, 1.03125, 1),
        },
    },

    {
        name = "Fairy Wings",
        rendering = 5,
        metadata = {
            [1] = 'models/gmod_tower/fairywings.mdl',
            [3] = Vector(4.875, 3.875, -0.3125),
            [4] = Angle(90, 5.15625, -0.25),
        },
    },

    {
        name = "Fedora Hat",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/fedorahat.mdl',
            [3] = Vector(6.03125, 1.0625, -0.0625),
            [4] = Angle(0.25, -69.75, -89.84375),
        },
    },

    {
        name = "Fedora Hat 2",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/fedorahat.mdl',
            [3] = Vector(6.03125, 1.0625, -0.0625),
            [4] = Angle(0.25, -69.75, -89.84375),
            [11] = 1,
        },
    },

    {
        name = "Fedora",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/fedora.mdl',
            [3] = Vector(6.375, 0.0625, 0.0625),
            [4] = Angle(180, -70.3125, -90.40625),
            [10] = false,
            [7] = Vector(0.625, 0.625, 0.625),
        },
    },

    {
        name = "Fedora 2",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/fedora.mdl',
            [3] = Vector(6.375, 0.0625, 0.0625),
            [4] = Angle(180, -70.3125, -90.40625),
            [10] = false,
            [7] = Vector(0.625, 0.625, 0.625),
            [11] = 1,
        },
    },

    {
        name = "Fedora 3",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/fedora.mdl',
            [3] = Vector(6.375, 0.0625, 0.0625),
            [4] = Angle(180, -70.3125, -90.40625),
            [10] = false,
            [7] = Vector(0.625, 0.625, 0.625),
            [11] = 2,
        },
    },

    {
        name = "Fedora 4",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/fedora.mdl',
            [3] = Vector(6.375, 0.0625, 0.0625),
            [4] = Angle(180, -70.3125, -90.40625),
            [10] = false,
            [7] = Vector(0.625, 0.625, 0.625),
            [11] = 3,
        },
    },

    {
        name = "Jason Mask",
        rendering = 2,
        metadata = {
            [1] = 'models/gmod_tower/halloween_jasonmask.mdl',
            [3] = Vector(-4.375, -1.21875, -0.40625),
            [4] = Angle(0.25, -69.75, -89.84375),
        },
    },

    {
        name = "Jason Mask",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/halloween_jasonmask.mdl',
            [3] = Vector(-4.375, -1.21875, -0.40625),
            [4] = Angle(0.25, -69.75, -89.84375),
        },
    },

    {
        name = "Pumpkin Mask",
        rendering = 2,
        metadata = {
            [1] = 'models/gmod_tower/halloween_pumpkinhat.mdl',
            [3] = Vector(-4.375, -1.40625, -0.21875),
            [4] = Angle(-0.25, -75.1875, -89.84375),
            [7] = Vector(0.8125, 0.8125, 0.8125),
        },
    },

    {
        name = "Head Crab",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/headcrabhat.mdl',
            [3] = Vector(7.875, 0.0625, -0.21875),
            [4] = Angle(-0.25, -67.03125, -89.84375),
            [7] = Vector(0.8125, 0.8125, 0.8125),
        },
    },

    {
        name = "Headphones",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/headphones.mdl',
            [3] = Vector(3.375, 0.0625, -0.21875),
            [4] = Angle(-0.25, -74.65625, -89.84375),
            [7] = Vector(0.8125, 0.8125, 0.8125),
        },
    },

    {
        name = "Jetpack",
        rendering = 5,
        metadata = {
            [1] = 'models/gmod_tower/jetpack.mdl',
            [3] = Vector(2.21875, 3.21875, -0.3125),
            [4] = Angle(0.25, 89.84375, 89.84375),
        },
    },

    {
        name = "KFC Bucket",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/kfcbucket.mdl',
            [3] = Vector(3.71875, 0.0625, -0.21875),
            [4] = Angle(-0.25, -58.90625, -89.84375),
            [7] = Vector(0.75, 0.75, 0.75),
        },
    },

    {
        name = "King Boos Crown",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/king_boos_crown.mdl',
            [3] = Vector(6.375, 0.40625, -0.21875),
            [4] = Angle(-0.25, -75.1875, -89.84375),
        },
    },

    {
        name = "Kleiner Glasses",
        rendering = 4,
        metadata = {
            [1] = 'models/gmod_tower/klienerglasses.mdl',
            [3] = Vector(2.5625, -1.40625, 0.0625),
            [4] = Angle(0.25, -80.0625, -89.84375),
        },
    },

    {
        name = "Lego Head",
        rendering = 2,
        metadata = {
            [1] = 'models/gmod_tower/legohead.mdl',
            [3] = Vector(2.875, -0.0625, 0.0625),
            [4] = Angle(-0.25, -82.25, -89.84375),
        },
    },

    {
        name = "Link Hat",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/linkhat.mdl',
            [3] = Vector(2.875, -0.0625, 0.0625),
            [4] = Angle(-0.25, -90.40625, -89.84375),
        },
    },

    {
        name = "Metaknight Mask",
        rendering = 2,
        metadata = {
            [1] = 'models/gmod_tower/metaknight_mask.mdl',
            [3] = Vector(-0.90625, -5.375, 0.0625),
            [4] = Angle(-0.25, -81.15625, -89.84375),
            [7] = Vector(1.09375, 1.09375, 1.09375),
        },
    },

    {
        name = "Midna Hat",
        rendering = 2,
        metadata = {
            [1] = 'models/gmod_tower/midnahat.mdl',
            [3] = Vector(4.0625, 0.71875, 0.0625),
            [4] = Angle(-0.25, -89.84375, -89.84375),
        },
    },

    {
        name = "No Face",
        rendering = 2,
        metadata = {
            [1] = 'models/gmod_tower/noface.mdl',
            [3] = Vector(2.375, -5.03125, 0.0625),
            [4] = Angle(-0.25, -75.71875, -89.84375),
        },
    },

    {
        name = "Party Hat",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/partyhat.mdl',
            [3] = Vector(6.21875, -0.21875, 0.40625),
            [4] = Angle(-0.25, -74.65625, -98),
        },
    },

    {
        name = "Pilgrim Hat",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/pilgrimhat.mdl',
            [3] = Vector(4.5625, 0.21875, 0.0625),
            [4] = Angle(-0.25, -74.65625, -90.40625),
        },
    },

    {
        name = "Rubiks Cube",
        rendering = 2,
        metadata = {
            [1] = 'models/gmod_tower/rubikscube.mdl',
            [3] = Vector(4.5625, 0.21875, 0.0625),
            [4] = Angle(-0.25, -74.65625, -90.40625),
            [7] = Vector(0.71875, 0.71875, 0.71875),
        },
    },

    {
        name = "Samus Helmet",
        rendering = 2,
        metadata = {
            [1] = 'models/gmod_tower/samushelmet.mdl',
            [3] = Vector(2.875, -0.0625, 0.0625),
            [4] = Angle(-0.25, -75, -89.84375),
        },
    },

    {
        name = "Santa Hat",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/santahat.mdl',
            [3] = Vector(5.21875, 0.21875, 0.0625),
            [4] = Angle(-0.25, -75.1875, -74.65625),
        },
    },

    {
        name = "Seuss Hat",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/seusshat.mdl',
            [3] = Vector(4.0625, -0.21875, 0.0625),
            [4] = Angle(-0.25, -74.65625, -79.53125),
            [7] = Vector(0.9375, 0.9375, 0.9375),
        },
    },

    {
        name = "Snowboard Goggles",
        rendering = 4,
        metadata = {
            [1] = 'models/gmod_tower/snowboardgoggles.mdl',
            [3] = Vector(2.71875, 1.21875, -0.21875),
            [4] = Angle(0.25, -80.0625, -89.84375),
            [7] = Vector(1.09375, 1.09375, 1.15625),
        },
    },

    {
        name = "Sombrero",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/sombrero.mdl',
            [3] = Vector(5.71875, 0.21875, -0.125),
            [4] = Angle(0, -75.1875, -90),
            [7] = Vector(0.75, 0.75, 0.8125),
        },
    },

    {
        name = "Star Glasses",
        rendering = 4,
        metadata = {
            [1] = 'models/gmod_tower/starglasses.mdl',
            [3] = Vector(2.875, -1.5625, -0.0625),
            [4] = Angle(0.25, -80.0625, -89.84375),
        },
    },

    {
        name = "Team Rocket",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/teamrockethat.mdl',
            [3] = Vector(3.875, 1.40625, -0.21875),
            [4] = Angle(-0.25, -74.09375, -89.84375),
            [7] = Vector(1, 1.0625, 1.02),
        },
    },

    {
        name = "Toeto Hat",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/toetohat.mdl',
            [3] = Vector(4.875, 0.5625, -0.21875),
            [4] = Angle(-0.25, -75.1875, -89.84375),
        },
    },

    {
        name = "Top Hat",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/tophat.mdl',
            [3] = Vector(3.375, 0.0625, -0.21875),
            [4] = Angle(-0.25, -75.1875, -89.84375),
        },
    },

    {
        name = "Toro Mask",
        rendering = 2,
        metadata = {
            [1] = 'models/gmod_tower/toromask.mdl',
            [3] = Vector(2.375, 1.21875, -0.21875),
            [4] = Angle(-0.25, -75.1875, -89.84375),
        },
    },

    {
        name = "Turkey",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/turkey.mdl',
            [3] = Vector(4.21875, -0.0625, 0.0625),
            [4] = Angle(-0.25, -75.1875, -89.84375),
        },
    },

    {
        name = "Witch Hat",
        rendering = 1,
        metadata = {
            [1] = 'models/gmod_tower/witchhat.mdl',
            [3] = Vector(5.03125, -0.0625, 0.0625),
            [4] = Angle(-0.25, -75.1875, -89.84375),
        },
    },

    {
        name = "Tail Bunny",
        rendering = 5,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/accessories/tail_bunny.mdl',
            [3] = Vector(-10.03125, -2.0625, -3.21875),
            [4] = Angle(0.25, 89.84375, 89.84375),
            [11] = 1,
        },
    },

    {
        name = "Mustache",
        rendering = 2,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/accessories/mustache.mdl',
            [3] = Vector(1.40625, -4.875, -0.0625),
            [4] = Angle(-0.25, -75.1875, -90.40625),
        },
    },

    {
        name = "Glasses 01",
        rendering = 4,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/accessories/glasses01.mdl',
            [3] = Vector(2.875, -1.5625, 0.0625),
            [4] = Angle(-0.25, -75.1875, -90.40625),
        },
    },

    {
        name = "Glasses 02",
        rendering = 4,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/accessories/glasses03.mdl',
            [3] = Vector(2.375, -2.0625, 0.0625),
            [4] = Angle(-0.25, -75.1875, -90.40625),
        },
    },

    {
        name = "Duck Tube",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/accessories/duck_tube.mdl',
            [3] = Vector(6.375, 0.40625, -0.0625),
            [4] = Angle(-0.25, -75.1875, -90.40625),
            [7] = Vector(0.8125, 0.8125, 0.8125),
        },
    },

    {
        name = "Bunny ears",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/bunny_ears.mdl',
            [3] = Vector(3.71875, -0.5625, -0.0625),
            [4] = Angle(0.25, -90.40625, -89.84375),
        },
    },

    {
        name = "Cowboy Hat",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/cowboyhat.mdl',
            [3] = Vector(7.1875, 1.71875, -0.0625),
            [4] = Angle(0.25, -75.1875, -89.84375),
            [7] = Vector(0.75, 0.75, 0.75),
        },
    },

    {
        name = "Deadmau 5",
        rendering = 2,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/deadmau5.mdl',
            [3] = Vector(3.21875, -1.40625, -0.0625),
            [4] = Angle(0.25, -75.1875, -89.84375),
            [7] = Vector(0.75, 0.75, 0.75),
        },
    },

    {
        name = "Dev Hat",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/devhat.mdl',
            [3] = Vector(5.375, -0.0625, -0.0625),
            [4] = Angle(0.25, -75.1875, -89.84375),
        },
    },

    {
        name = "Frog Hat",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/frog_hat.mdl',
            [3] = Vector(6.375, 1.90625, -0.0625),
            [4] = Angle(0.25, -75.1875, -89.84375),
        },
    },

    {
        name = "Cat Hat",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/cat_hat.mdl',
            [3] = Vector(6.375, 1.90625, -0.0625),
            [4] = Angle(0.25, -75.1875, -89.84375),
        },
    },

    {
        name = "Heartband",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/heartband.mdl',
            [3] = Vector(1.71875, -0.5625, -0.0625),
            [4] = Angle(0.25, -75.1875, -89.84375),
        },
    },

    {
        name = "Heartband 2",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/heartband.mdl',
            [3] = Vector(1.71875, -0.5625, -0.0625),
            [4] = Angle(0.25, -75.1875, -89.84375),
            [11] = 1
        },
    },

    {
        name = "Maid Headband",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/maid_headband.mdl',
            [3] = Vector(2.21875, -2.875, -0.0625),
            [4] = Angle(0.25, -75.1875, -89.84375),
            [7] = Vector(0.96875, 0.625, 1),
        },
    },

    {
        name = "Pumpkin",
        rendering = 2,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/pumpkin.mdl',
            [3] = Vector(0.0625, 0.0625, -0.0625),
            [4] = Angle(0.25, -75.1875, -89.84375),
        },
    },

    {
        name = "Starband",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/starband.mdl',
            [3] = Vector(1.71875, -0.5625, -0.0625),
            [4] = Angle(0.25, -75.1875, -89.84375),
            [7] = Vector(1, 1, 1),
        },
    },

    {
        name = "Starband 2",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/starband.mdl',
            [3] = Vector(1.71875, -0.5625, -0.0625),
            [4] = Angle(0.25, -75.1875, -89.84375),
            [7] = Vector(1, 1, 1),
            [11] = 1
        },
    },

    {
        name = "Straw Hat",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/strawhat.mdl',
            [3] = Vector(4.6, -0.0625, -0.0625),
            [4] = Angle(0.25, -75.1875, -89.84375),
        },
    },

    {
        name = "Sun Hat",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/sunhat.mdl',
            [3] = Vector(1.21875, 1.90625, -0.0625),
            [4] = Angle(0.25, -75.1875, -89.84375),
        },
    },

    {
        name = "Top Hat 2",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/tophat02.mdl',
            [3] = Vector(8.1875, 0.0625, -0.71875),
            [4] = Angle(0.25, -74.65625, -89.84375),
        },
    },

    {
        name = "ZHat",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/zhat.mdl',
            [3] = Vector(3.0625, -0.0625, 0.0625),
            [4] = Angle(0.25, -74.65625, -89.84375),
            [11] = 0,
            [7] = Vector(0.84375, 0.84375, 0.84375),
        },
    },

    {
        name = "ZHat 2",
        rendering = 1,
        metadata = {
            [1] = 'models/captainbigbutt/skeyler/hats/zhat.mdl',
            [3] = Vector(3.0625, -0.0625, 0.0625),
            [4] = Angle(0.25, -74.65625, -89.84375),
            [11] = 1,
            [7] = Vector(0.84375, 0.84375, 0.84375),
        },
    },
})]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_gtav_back.lua",[=[
ashop.RegisterPremade("GTAV Backpack", {
    requireWorkshop = "572310302",

    objectTypes = {
        {
            "Wearables",
            {"ValveBiped.Bip01_Spine2"},
            "Back"
        }
    },

    items = {
        {
            name = "Red Backpack",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/backpack_1.mdl',
                [3] = Vector(-0.375, 2, -0.3125),
                [4] = Angle(0.09375, 90, 90),
                [7] = Vector(1, 1, 1),

                [10] = false,
                [12] = 200,
                [13] = Vector(-200, -76, 97)
            },
        },

        {
            name = "Hiking Backpack",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/backpack_2.mdl',
                [3] = Vector(-0.375, 2, -0.3125),
                [4] = Angle(0.09375, 90, 90),
                [7] = Vector(1, 1, 1),
                [12] = 250,
                [13] = Vector(-200, -96, 16)
            },
        },

        {
            name = "Black Backpack",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/backpack_1.mdl',
                [3] = Vector(-0.375, 2, -0.3125),
                [4] = Angle(0.09375, 90, 90),
                [7] = Vector(1, 1, 1),

                [10] = false,
                [11] = 1,
                [12] = 200,
                [13] = Vector(-200, -76, 97)
            },
        },

        {
            name = "Orange Backpack",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/backpack_1.mdl',
                [3] = Vector(-0.375, 2, -0.3125),
                [4] = Angle(0.09375, 90, 90),
                [7] = Vector(1, 1, 1),

                [10] = false,
                [11] = 2,
                [12] = 200,
                [13] = Vector(-200, -76, 97)
            },
        },

        {
            name = "Black Backpack 2",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/backpack_3.mdl',
                [3] = Vector(-0.375, 2, -0.3125),
                [4] = Angle(0.09375, 90, 90),
                [7] = Vector(1, 1, 1),

                [10] = false,
                [11] = 3,
                [12] = 200,
                [13] = Vector(-200, -96, 73)
            },
        },

        {
            name = "Grey Backpack",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/backpack_3.mdl',
                [3] = Vector(-0.375, 2, -0.3125),
                [4] = Angle(0.09375, 90, 90),
                [7] = Vector(1, 1, 1),

                [10] = false,
                [11] = 1,
                [12] = 200,
                [13] = Vector(-200, -96, 73)
            },
        },

        {
            name = "Green Hiking Backpack",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/backpack_2.mdl',
                [3] = Vector(-0.375, 2, -0.3125),
                [4] = Angle(0.09375, 90, 90),
                [7] = Vector(1, 1, 1),

                [11] = 1,
                [12] = 250,
                [13] = Vector(-200, -96, 16)
            },
        },

        {
            name = "Hiking Backpack 2",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/backpack_2.mdl',
                [3] = Vector(-0.375, 2, -0.3125),
                [4] = Angle(0.09375, 90, 90),
                [7] = Vector(1, 1, 1),

                [11] = 2,
                [12] = 250,
                [13] = Vector(-200, -96, 16)
            },
        },
    },
})]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_gtav_facemask.lua",[=[
ashop.RegisterPremade("GTAV Facemask", {
    requireWorkshop = "572310302",

    objectTypes = {
        {
            "Wearables",
            {"ValveBiped.Bip01_Head1"},
            "Facemask"
        }
    },

    items = {
        {
            name = "Bandana",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/bandana.mdl',
                [3] = Vector(-1.125, -0.625, -0.0625),
                [4] = Angle(0, -90.3125, -90.3125),
                [7] = Vector(1, 1, 1),

                [10] = false,
                [12] = 150,
                [13] = Vector(200, 200, 200)
            }
        },

        {
            name = "Mask",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/mask5.mdl',
                [3] = Vector(-0.21875, -0.96875, -0.125),
                [4] = Angle(-3.375, -67, -90.3125),
                [7] = Vector(1, 1, 1),

                [10] = false,
                [12] = 150,
                [13] = Vector(200, 131, 105)
            }
        },

        {
            name = "Mask 2",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/mask6.mdl',
                [3] = Vector(-0.21875, -0.96875, -0.125),
                [4] = Angle(-0.21875, -66.5, -90.3125),
                [7] = Vector(0.875, 0.9375, 0.875),

                [10] = false,
                [12] = 150,
                [13] = Vector(200, 134, 101)
            }
        },

        {
            name = "Mask 3",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/mask6.mdl',
                [3] = Vector(-0.21875, -0.96875, -0.125),
                [4] = Angle(-0.21875, -66.5, -90.3125),
                [7] = Vector(0.875, 0.9375, 0.875),

                [10] = false,
                [11] = 2,
                [12] = 150,
                [13] = Vector(200, 134, 101)
            }
        },

        {
            name = "Mask 4",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/mask6.mdl',
                [3] = Vector(-0.21875, -0.96875, -0.125),
                [4] = Angle(-0.21875, -66.5, -90.3125),
                [7] = Vector(0.875, 0.9375, 0.875),

                [10] = false,
                [11] = 0,
                [12] = 150,
                [13] = Vector(200, 134, 101)
            }
        },

        {
            name = "Mask 5",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/mask6.mdl',
                [3] = Vector(-0.21875, -0.96875, -0.125),
                [4] = Angle(-0.21875, -66.5, -90.3125),
                [7] = Vector(0.875, 0.9375, 0.875),

                [10] = false,
                [11] = 3,
                [12] = 150,
                [13] = Vector(200, 134, 101)
            }
        },

        {
            name = "Bear",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/bear.mdl',
                [3] = Vector(1.46875, 0, 0),
                [4] = Angle(-0.21875, -66.5, -90.3125),
                [7] = Vector(0.96875, 0.96875, 0.96875),
                [10] = false,
                [11] = 3,
                [12] = 190,
                [13] = Vector(200, 132, 44)
            }
        },

        {
            name = "Cat",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/cat.mdl',
                [3] = Vector(1.46875, 0, 0),
                [4] = Angle(-0.21875, -66.5, -90.3125),
                [7] = Vector(0.96875, 0.96875, 0.96875),
                [10] = false,
                [11] = 3,
                [12] = 160,
                [13] = Vector(200, 125, 51)
            }
        },

        {
            name = "Fox",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/fox.mdl',
                [3] = Vector(1.46875, 0, 0),
                [4] = Angle(-0.21875, -66.5, -90.3125),
                [10] = false,
                [11] = 3,
                [12] = 180,
                [13] = Vector(200, 119, 24)
            }
        },

        {
            name = "Gingerbread",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/gingerbread.mdl',
                [3] = Vector(1.46875, 0, 0),
                [4] = Angle(-0.21875, -66.5, -90.3125),
                [10] = false,
                [11] = 3,
                [12] = 150,
                [13] = Vector(200, 130, 115)
            }
        },

        {
            name = "Hawk",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/hawk_1.mdl',
                [3] = Vector(-1.59375, -0.71875, 0),
                [4] = Angle(-0.21875, -66.5, -90.3125),
                [10] = false,
                [11] = 0,
                [12] = 180,
                [13] = Vector(200, 130, 92)
            }
        },

        {
            name = "Hawk 2",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/hawk_2.mdl',
                [3] = Vector(-1.59375, -0.71875, 0),
                [4] = Angle(-0.21875, -66.5, -90.3125),
                [10] = false,
                [11] = 0,
                [12] = 200,
                [13] = Vector(200, 130, 94)
            }
        },

        {
            name = "Owl",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/owl.mdl',
                [3] = Vector(0.3125, -0.65625, 0),
                [4] = Angle(-0.21875, -66.5, -90.3125),
                [10] = false,
                [11] = 0,
                [12] = 160,
                [13] = Vector(200, 139, 52)
            }
        },

        {
            name = "Penguin",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/penguin.mdl',
                [3] = Vector(1.1875, 0.0625, 0),
                [4] = Angle(-0.21875, -66.5, -90.3125),
                [7] = Vector(0.96875, 1.03125, 1),
                [10] = false,
                [11] = 0,
                [12] = 150,
                [13] = Vector(200, 126, 104)
            }
        },

        {
            name = "Pig",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/pig.mdl',
                [3] = Vector(-0.0625, -0.78125, 0),
                [4] = Angle(-0.21875, -66.5, -90.3125),
                [7] = Vector(0.96875, 1.03125, 1),
                [10] = false,
                [11] = 0,
            }
        },

        {
            name = "Pig 2",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/pig.mdl',
                [3] = Vector(-0.0625, -0.78125, 0),
                [4] = Angle(-0.21875, -66.5, -90.3125),
                [7] = Vector(0.96875, 1.03125, 1),
                [10] = false,
                [11] = 1,
                [12] = 150,
                [13] = Vector(200, 81, 100)
            }
        },

        {
            name = "Wolf",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/wolf.mdl',
                [3] = Vector(-0.0625, -0.78125, 0),
                [4] = Angle(-0.21875, -66.5, -90.3125),
                [7] = Vector(0.96875, 0.96875, 1),
                [10] = false,
                [11] = 0,
                [12] = 180,
                [13] = Vector(200, 135, 57)
            }
        },

        {
            name = "Mask 6",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_2.mdl',
                [3] = Vector(-0.125, -0.96875, -0.125),
                [4] = Angle(-3.375, -67, -90.3125),
                [10] = false,
                [11] = 0,
                [12] = 150,
                [13] = Vector(200, 132, 105)
            }
        },

        {
            name = "Mask 7",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_2.mdl',
                [3] = Vector(0.125, -0.9375, -0.125),
                [4] = Angle(-3.375, -67, -90.3125),
                [10] = false,
                [11] = 1,
                [12] = 150,
                [13] = Vector(200, 132, 105)
            }
        },

        {
            name = "Mask 8",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_2.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 2,
                [12] = 150,
                [13] = Vector(200, 132, 105)
            }
        },

        {
            name = "Mask 9",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_2.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 3,
                [12] = 150,
                [13] = Vector(200, 132, 105)
            }
        },

        {
            name = "Mask 10",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_2.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 4,
                [12] = 150,
                [13] = Vector(200, 132, 105)
            }
        },

        {
            name = "Mask 11",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_2.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 5,
                [12] = 150,
                [13] = Vector(200, 132, 105)
            }
        },

        {
            name = "Mask 12",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_2.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 6,
                [12] = 150,
                [13] = Vector(200, 132, 105)
            }
        },

        {
            name = "Mask 13",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_2.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 7,
                [12] = 150,
                [13] = Vector(200, 132, 105)
            }
        },

        {
            name = "Mask 14",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_2.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 8,
                [12] = 150,
                [13] = Vector(200, 132, 105)
            }
        },

        {
            name = "Mask 15",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_2.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 9,
                [12] = 150,
                [13] = Vector(200, 132, 105)
            }
        },

        {
            name = "Mask 16",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_2.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 10,
                [12] = 150,
                [13] = Vector(200, 132, 105)
            }
        },

        {
            name = "Mask 17",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_2.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 11,
                [12] = 150,
                [13] = Vector(200, 132, 105)
            }
        },

        {
            name = "Mask 18",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_2.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 12,
                [12] = 150,
                [13] = Vector(200, 132, 105)
            }
        },

        {
            name = "Mask 19",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_2.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 13,
                [12] = 150,
                [13] = Vector(200, 132, 105)
            }
        },

        {
            name = "Mask 20",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_2.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 14,
                [12] = 150,
                [13] = Vector(200, 132, 105)
            }
        },

        {
            name = "Mask 21",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_4.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 0,
                [12] = 150,
                [13] = Vector(200, 131, 119)
            }
        },

        {
            name = "Mask 22",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_4.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 1,
                [12] = 150,
                [13] = Vector(200, 131, 119)
            }
        },

        {
            name = "Mask 23",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_4.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 2,
                [12] = 150,
                [13] = Vector(200, 131, 119)
            }
        },

        {
            name = "Mask 24",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_4.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 3,
                [12] = 150,
                [13] = Vector(200, 131, 119)
            }
        },

        {
            name = "Mask 25",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_4.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 4,
                [12] = 150,
                [13] = Vector(200, 131, 119)
            }
        },

        {
            name = "Mask 26",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_4.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 5,
                [12] = 150,
                [13] = Vector(200, 131, 119)
            }
        },

        {
            name = "Mask 27",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_4.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 6,
                [12] = 150,
                [13] = Vector(200, 131, 119)
            }
        },

        {
            name = "Mask 28",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_4.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 7,
                [12] = 150,
                [13] = Vector(200, 131, 119)
            }
        },

        {
            name = "Mask 29",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_4.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 8,
                [12] = 150,
                [13] = Vector(200, 131, 119)
            }
        },

        {
            name = "Mask 29",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/mask_4.mdl',
                [3] = Vector(0.0625, -0.78125, -0.15625),
                [4] = Angle(-0.21875, -67, -89.875),
                [10] = false,
                [11] = 8,
                [12] = 150,
                [13] = Vector(200, 131, 119)
            }
        },

        {
            name = "Head Wrap 1",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/headwrap1.mdl',
                [4] = Angle(180, 89.875, 90.3125),
                [10] = false,
            },
        },

        {
            name = "Head Wrap 2",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/headwrap1.mdl',
                [4] = Angle(180, 89.875, 90.3125),
                [10] = false,
                [11] = 4,
            },
        },

        {
            name = "Head Wrap 3",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/headwrap2.mdl',
                [3] = Vector(-0.0625, -1.1875, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
            },
        },

        {
            name = "Head Wrap 4",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/headwrap2.mdl',
                [3] = Vector(-0.0625, -1.1875, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 1,
            },
        },

        {
            name = "Head Wrap 5",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/headwrap2.mdl',
                [3] = Vector(-0.0625, -1.1875, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 2,
            },
        },

        {
            name = "Head Wrap 6",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/headwrap2.mdl',
                [3] = Vector(-0.0625, -1.1875, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 3,
            },
        },

        {
            name = "Monkey",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/monkey.mdl',
                [3] = Vector(0.46875, -1.03125, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
            },
        },

        {
            name = "Monkey 2",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/monkey.mdl',
                [3] = Vector(0.46875, -1.03125, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 1,
            },
        },

        {
            name = "Monkey 3",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/monkey.mdl',
                [3] = Vector(0.46875, -1.03125, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 2,
            },
        },

        {
            name = "Monkey 4",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/monkey.mdl',
                [3] = Vector(0.46875, -1.03125, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 3,
            },
        },

        {
            name = "Ninja",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/ninja.mdl',
                [3] = Vector(-0.0625, -1.1875, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 0,
            },
        },

        {
            name = "Ninja 2",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/ninja.mdl',
                [3] = Vector(-0.0625, -1.1875, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 1,
            },
        },

        {
            name = "Ninja 3",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/ninja.mdl',
                [3] = Vector(-0.0625, -1.1875, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 2,
            },
        },

        {
            name = "Ninja 4",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/ninja.mdl',
                [3] = Vector(-0.0625, -1.1875, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 3,
            },
        },

        {
            name = "Ninja 5",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/ninja.mdl',
                [3] = Vector(-0.0625, -1.1875, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 4,
            },
        },

        {
            name = "Ninja 6",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/ninja.mdl',
                [3] = Vector(-0.0625, -1.1875, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 5,
            },
        },

        {
            name = "Ninja 7",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/ninja.mdl',
                [3] = Vector(-0.0625, -1.1875, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 6,
            },
        },

        {
            name = "Ninja 8",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/ninja.mdl',
                [3] = Vector(-0.0625, -1.1875, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 7,
            },
        },

        {
            name = "Ninja 9",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/ninja.mdl',
                [3] = Vector(-0.0625, -1.1875, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 8,
            },
        },

        {
            name = "Ninja 10",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/ninja.mdl',
                [3] = Vector(-0.0625, -1.1875, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 9,
            },
        },

        {
            name = "Ninja 11",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/ninja.mdl',
                [3] = Vector(-0.0625, -1.1875, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 10,
            },
        },

        {
            name = "Skull",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/skull.mdl',
                [3] = Vector(1.3125, -0.90625, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
            },
        },

        {
            name = "Skull 2",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/skull.mdl',
                [3] = Vector(1.3125, -0.90625, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 1,
            },
        },

        {
            name = "Skull 3",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/skull.mdl',
                [3] = Vector(1.3125, -0.90625, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 2,
            },
        },

        {
            name = "Skull 4",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/skull.mdl',
                [3] = Vector(1.3125, -0.90625, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 3,
            },
        },

        {
            name = "Frankenstein",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/zombie.mdl',
                [3] = Vector(1.3125, -0.90625, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 0,
            },
        },

        {
            name = "Frankenstein 1",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/zombie.mdl',
                [3] = Vector(1.3125, -0.90625, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 1,
            },
        },

        {
            name = "Bag",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/bag.mdl',
                [3] = Vector(1.3125, -0.90625, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
            },
        },

        {
            name = "Bag 2",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/bag.mdl',
                [3] = Vector(1.3125, -0.90625, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 1,
            },
        },

        {
            name = "Bag 3",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/bag.mdl',
                [3] = Vector(1.3125, -0.90625, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 2,
            },
        },

        {
            name = "Bag 4",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/bag.mdl',
                [3] = Vector(1.3125, -0.90625, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 3,
            },
        },

        {
            name = "Bag 5",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/bag.mdl',
                [3] = Vector(1.3125, -0.90625, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 11,
            },
        },

        {
            name = "Bag 6",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/bag.mdl',
                [3] = Vector(1.3125, -0.90625, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 16,
            },
        },

        {
            name = "Bag 7",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/halloween/bag.mdl',
                [3] = Vector(1.3125, -0.90625, 0.0625),
                [4] = Angle(-0.21875, -74.78125, -90.3125),
                [10] = false,
                [11] = 22,
            },
        },
    },
})]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_gtav_glasses.lua",[=[
ashop.RegisterPremade("GTAV Glasses", {
    requireWorkshop = "572310302",

    objectTypes = {
        {
            "Wearables",
            {"ValveBiped.Bip01_Head1"},
            "Glasses"
        }
    },

    items = {
        {
            name = "Glasses 7",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/glasses01.mdl',
                [3] = Vector(2.5, 0.75, -0.125),
                [4] = Angle(-0.21875, -80.25, -89.875),
                [7] = Vector(1, 1, 1),

                [11] = 2,
            }
        },

        {
            name = "Glasses 6",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/glasses02.mdl',
                [3] = Vector(2.25, 0.0625, -0.125),
                [4] = Angle(-0.21875, -80.25, -89.875),
                [7] = Vector(1, 1, 1),

                [11] = 4,
                [12] = 100,
                [13] = Vector(34, 0, 0)
            }
        },

        {
            name = "Glasses 5",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/glasses02.mdl',
                [3] = Vector(2.25, 0.0625, -0.125),
                [4] = Angle(-0.21875, -80.25, -89.875),
                [7] = Vector(1, 1, 1),

                [11] = 3,
                [12] = 100,
                [13] = Vector(34, 0, 0)
            }
        },

        {
            name = "Glasses 4",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/glasses02.mdl',
                [3] = Vector(2.25, 0.0625, -0.125),
                [4] = Angle(-0.21875, -80.25, -89.875),
                [7] = Vector(1, 1, 1),

                [11] = 2,
                [12] = 100,
                [13] = Vector(34, 0, 0)
            }
        },

        {
            name = "Glasses 3",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/glasses02.mdl',
                [3] = Vector(2.25, 0.0625, -0.125),
                [4] = Angle(-0.21875, -80.25, -89.875),
                [7] = Vector(1, 1, 1),

                [11] = 1,
                [12] = 100,
                [13] = Vector(34, 0, 0)
            }
        },

        {
            name = "Glasses 2",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/glasses02.mdl',
                [3] = Vector(2.25, 0.0625, -0.125),
                [4] = Angle(-0.21875, -80.25, -89.875),
                [7] = Vector(1, 1, 1),
                [12] = 100,
                [13] = Vector(34, 0, 0)
            }
        },
    },
})]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_gtav_head.lua",[=[
ashop.RegisterPremade("GTAV Head", {
        requireWorkshop = "572310302",

        objectTypes = {
            {
                "Wearables",
                {"ValveBiped.Bip01_Head1"},
                "Hat"
            }
        },

        items = {
        {
            name = "Grey Hat",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat01_fix.mdl',
                [3] = Vector(4.375, 0.875, -0.0625),
                [4] = Angle(0.21875, -74.3125, -90),
                [7] = Vector(0.875, 0.875, 0.875),
                [12] = 150,
            }
        },

        {
            name = "Beret 2",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat04.mdl',
                [3] = Vector(4.21875, 2.5, -0.375),
                [4] = Angle(0.21875, -56.9375, -90),
                [7] = Vector(0.96875, 0.96875, 1),
            }
        },

        {
            name = "Cap",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat05.mdl',
                [3] = Vector(3.8125, 0.46875, -0.375),
                [4] = Angle(0.21875, -68.8125, -90),
                [7] = Vector(1, 1, 1),
                [11] = 1,
            }
        },

        {
            name = "Cap 2",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat06.mdl',
                [3] = Vector(4.4375, 0.96875, 0.375),
                [4] = Angle(10.71875, -68.8125, -90),
                [7] = Vector(1, 1, 1),
                [11] = 1,
            }
        },

        {
            name = "Cap 3",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat07.mdl',
                [3] = Vector(4.21875, 0.875, 0.125),
                [4] = Angle(-0.21875, -68.8125, -89.875),
                [7] = Vector(1, 1.0625, 1),
                [11] = 1,
            }
        },

        {
            name = "Cap 4",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat08.mdl',
                [3] = Vector(4.21875, 0.875, 0.125),
                [4] = Angle(-0.21875, -68.8125, -89.875),
                [7] = Vector(0.96875, 1, 1),
                [11] = 1,
            }
        },
        
        {
            name = "Cap 5",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat08.mdl',
                [3] = Vector(4.21875, 0.875, 0.125),
                [4] = Angle(-0.21875, -68.8125, -89.875),
                [7] = Vector(0.96875, 1, 1),
                [11] = 0,
            }
        },

        {
            name = "Cap 6",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat07.mdl',
                [3] = Vector(4.21875, 0.875, 0.125),
                [4] = Angle(-0.21875, -68.8125, -89.875),
                [7] = Vector(1, 1, 1),
                [11] = 2,
            }
        },

        {
            name = "Cap 7",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat07.mdl',
                [3] = Vector(4.21875, 0.875, 0.125),
                [4] = Angle(-0.21875, -68.8125, -89.875),
                [7] = Vector(1, 1, 1),
                [11] = 3,
            }
        },

        {
            name = "Cap 8",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat07.mdl',
                [3] = Vector(4.21875, 0.875, 0.125),
                [4] = Angle(-0.21875, -68.8125, -89.875),
                [7] = Vector(1, 1, 1),
                [11] = 4,
            }
        },

        {
            name = "Cap 9",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat07.mdl',
                [3] = Vector(4.21875, 0.875, 0.125),
                [4] = Angle(-0.21875, -68.8125, -89.875),
                [7] = Vector(1, 1, 1),
                [11] = 5,
            }
        },

        {
            name = "Cap 10",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat07.mdl',
                [3] = Vector(4.21875, 0.875, 0.125),
                [4] = Angle(-0.21875, -68.8125, -89.875),
                [7] = Vector(1, 1, 1),
                [11] = 6,
            }
        },

        {
            name = "Cap 11",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat07.mdl',
                [3] = Vector(4.21875, 0.875, 0.125),
                [4] = Angle(-0.21875, -68.8125, -89.875),
                [7] = Vector(1, 1, 1),
                [11] = 7,
            }
        },

        {
            name = "Cap 12",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat07.mdl',
                [3] = Vector(4.21875, 0.875, 0.125),
                [4] = Angle(-0.21875, -68.8125, -89.875),
                [7] = Vector(1, 1, 1),
                [11] = 8,
            }
        },

        {
            name = "Cap 13",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat07.mdl',
                [3] = Vector(4.21875, 0.875, 0.125),
                [4] = Angle(-0.21875, -68.8125, -89.875),
                [7] = Vector(1, 1, 1),
                [11] = 9,
            }
        },

        {
            name = "Cap 14",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat07.mdl',
                [3] = Vector(4.21875, 0.875, 0.125),
                [4] = Angle(-0.21875, -68.8125, -89.875),
                [7] = Vector(1, 1, 1),
                [11] = 10,
            }
        },

        {
            name = "Cap 15",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat07.mdl',
                [3] = Vector(4.21875, 0.875, 0.125),
                [4] = Angle(-0.21875, -68.8125, -89.875),
                [7] = Vector(1, 1, 1),
                [11] = 11,
            }
        },

        {
            name = "Beret 3",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat04.mdl',
                [3] = Vector(4.21875, 2.5, -0.375),
                [4] = Angle(0.21875, -56.9375, -90),
                [7] = Vector(0.96875, 0.96875, 1),
                [11] = 1,
            }
        },

        {
            name = "Beret 4",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat04.mdl',
                [3] = Vector(4.21875, 2.5, -0.375),
                [4] = Angle(0.21875, -56.9375, -90),
                [7] = Vector(0.96875, 0.96875, 1),
                [11] = 2,
            }
        },

        {
            name = "Beret 5",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat04.mdl',
                [3] = Vector(4.21875, 2.5, -0.375),
                [4] = Angle(0.21875, -56.9375, -90),
                [7] = Vector(0.96875, 0.96875, 1),
                [11] = 3,
            }
        },

        {
            name = "Beret 6",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat04.mdl',
                [3] = Vector(4.21875, 2.5, -0.375),
                [4] = Angle(0.21875, -56.9375, -90),
                [7] = Vector(0.96875, 0.96875, 1),
                [11] = 4,
            }
        },

        {
            name = "White Hat",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat01_fix.mdl',
                [3] = Vector(4.375, 0.875, -0.0625),
                [4] = Angle(0.21875, -74.3125, -90),
                [7] = Vector(0.875, 0.875, 0.875),
                [11] = 2,
                [12] = 150,
            }
        },

        {
            name = "Yellow Hat",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat01_fix.mdl',
                [3] = Vector(4.375, 0.875, -0.0625),
                [4] = Angle(0.21875, -74.3125, -90),
                [7] = Vector(0.875, 0.875, 0.875),
                [11] = 3,
                [12] = 150,
            }
        },

        {
            name = "Red Hat",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat01_fix.mdl',
                [3] = Vector(4.375, 0.875, -0.0625),
                [4] = Angle(0.21875, -74.3125, -90),
                [7] = Vector(0.875, 0.875, 0.875),
                [11] = 4,
                [12] = 150,
            }
        },

        {
            name = "Cap 18",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat08.mdl',
                [3] = Vector(4.21875, 0.875, -0.0625),
                [4] = Angle(0.21875, -74.3125, -90),
                [7] = Vector(1, 1, 0.96875),
                [11] = 0,
                [12] = 150,
            }
        },

        {
            name = "Cap 19",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat08.mdl',
                [3] = Vector(4.21875, 0.875, -0.0625),
                [4] = Angle(0.21875, -74.3125, -90),
                [7] = Vector(1, 1, 0.96875),
                [11] = 1,
                [12] = 150,
            }
        },

        {
            name = "Cap 20",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat08.mdl',
                [3] = Vector(4.21875, 0.875, -0.0625),
                [4] = Angle(0.21875, -74.3125, -90),
                [7] = Vector(1, 1, 0.96875),
                [11] = 2,
                [12] = 150,
            }
        },

        {
            name = "Cap 21",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat08.mdl',
                [3] = Vector(4.21875, 0.875, -0.0625),
                [4] = Angle(0.21875, -74.3125, -90),
                [7] = Vector(1, 1, 0.96875),
                [11] = 3,
                [12] = 150,
            }
        },

        {
            name = "Cap 22",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat08.mdl',
                [3] = Vector(4.21875, 0.875, -0.0625),
                [4] = Angle(0.21875, -74.3125, -90),
                [7] = Vector(1, 1, 0.96875),
                [11] = 4,
                [12] = 150,
            }
        },

        {
            name = "Cap 23",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat08.mdl',
                [3] = Vector(4.21875, 0.875, -0.0625),
                [4] = Angle(0.21875, -74.3125, -90),
                [7] = Vector(1, 1, 0.96875),
                [11] = 5,
                [12] = 150,
            }
        },

        {
            name = "Cap 24",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat08.mdl',
                [3] = Vector(4.21875, 0.875, -0.0625),
                [4] = Angle(0.21875, -74.3125, -90),
                [7] = Vector(1, 1, 0.96875),
                [11] = 6,
                [12] = 150,
            }
        },

        {
            name = "Cap 25",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat08.mdl',
                [3] = Vector(4.21875, 0.875, -0.0625),
                [4] = Angle(0.21875, -74.3125, -90),
                [7] = Vector(1, 1, 0.96875),
                [11] = 7,
                [12] = 150,
            }
        },

        {
            name = "Cap 26",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat08.mdl',
                [3] = Vector(4.21875, 0.875, -0.0625),
                [4] = Angle(0.21875, -74.3125, -90),
                [7] = Vector(1, 1, 0.96875),
                [11] = 8,
                [12] = 150,
            }
        },

        {
            name = "Cap 27",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat08.mdl',
                [3] = Vector(4.21875, 0.875, -0.0625),
                [4] = Angle(0.21875, -74.3125, -90),
                [7] = Vector(1, 1, 0.96875),
                [11] = 9,
                [12] = 150,
            }
        },

        {
            name = "Cap 28",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat08.mdl',
                [3] = Vector(4.21875, 0.875, -0.0625),
                [4] = Angle(0.21875, -74.3125, -90),
                [7] = Vector(1, 1, 0.96875),
                [11] = 10,
                [12] = 150,
            }
        },

        {
            name = "Cap 29",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/hat08.mdl',
                [3] = Vector(4.21875, 0.875, -0.0625),
                [4] = Angle(0.21875, -74.3125, -90),
                [7] = Vector(1, 1, 0.96875),
                [11] = 11,
                [12] = 150,
            }
        },

        {
            name = "Headphones",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/headphones.mdl',
                [3] = Vector(2, 0.125, -0.125),
                [4] = Angle(0.21875, -79.8125, -90),
                [7] = Vector(1, 1, 0.96875),
                [11] = 0,
            }
        },

        {
            name = "Headphones 2",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/headphones.mdl',
                [3] = Vector(2, 0.125, -0.125),
                [4] = Angle(0.21875, -79.8125, -90),
                [7] = Vector(1, 1, 0.96875),
                [11] = 2,
            }
        },

        {
            name = "Headphones 3",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/headphones.mdl',
                [3] = Vector(2, 0.125, -0.125),
                [4] = Angle(0.21875, -79.8125, -90),
                [7] = Vector(1, 1, 0.96875),
                [11] = 3,
            }
        },

        {
            name = "Headphones 4",
            rendering = 1,
            metadata = {
                [1] = 'models/modified/headphones.mdl',
                [3] = Vector(2, 0.125, -0.125),
                [4] = Angle(0.21875, -79.8125, -90),
                [7] = Vector(1, 1, 0.96875),
                [11] = 1,
            }
        },

        {
            name = "Beer Hat",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/beerhat.mdl',
                [3] = Vector(2, -0.25, -0.0625),
                [4] = Angle(0.21875, -79.8125, -90),
                [7] = Vector(1.03125, 1, 1),
                [11] = 0,
                [12] = 150,
            }
        },

        {
            name = "Beer Hat 2",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/beerhat.mdl',
                [3] = Vector(2, -0.25, -0.0625),
                [4] = Angle(0.21875, -79.8125, -90),
                [7] = Vector(1.03125, 1, 1),
                [11] = 1,
                [12] = 150,
            }
        },

        {
            name = "Beer Hat 3",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/beerhat.mdl',
                [3] = Vector(2, -0.25, -0.0625),
                [4] = Angle(0.21875, -79.8125, -90),
                [7] = Vector(1.03125, 1, 1),
                [11] = 2,
                [12] = 150,
            }
        },

        {
            name = "Beer Hat 4",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/beerhat.mdl',
                [3] = Vector(2, -0.25, -0.0625),
                [4] = Angle(0.21875, -79.8125, -90),
                [7] = Vector(1.03125, 1, 1),
                [11] = 3,
                [12] = 150,
            }
        },

        {
            name = "Beer Hat 5",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/beerhat.mdl',
                [3] = Vector(2, -0.25, -0.0625),
                [4] = Angle(0.21875, -79.8125, -90),
                [7] = Vector(1.03125, 1, 1),
                [11] = 4,
                [12] = 150,
            }
        },

        {
            name = "Beer Hat 6",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/beerhat.mdl',
                [3] = Vector(2, -0.25, -0.0625),
                [4] = Angle(0.21875, -79.8125, -90),
                [7] = Vector(1.03125, 1, 1),
                [11] = 5,
                [12] = 150,
            }
        },

        {
            name = "Chief Hat",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/cheafhat.mdl',
                [3] = Vector(7.03125, 0.625, 0),
                [4] = Angle(0.21875, -89.875, -90),
                [7] = Vector(1, 0.96875, 1),
                [10] = false,
                [11] = 0,
                [12] = 150,
            }
        },
    }})]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_gtav_neck.lua",[=[
ashop.RegisterPremade("GTAV Neck", {
    requireWorkshop = "572310302",

    objectTypes = {
        {
            "Wearables",
            {"ValveBiped.Bip01_Neck1"},
            "Neck"
        }
    },

    items = {
        {
            name = "White Scarf",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/scarf01.mdl',
                [3] = Vector(-16, -17.375, -0.1875),
                [4] = Angle(0.65625, -51, -90.3125),
                [10] = false,
                [12] = 100,
                [13] = Vector(22, 10, -200)
            },
        },

        {
            name = "Black Scarf",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/scarf01.mdl',
                [3] = Vector(-16, -17.375, -0.1875),
                [4] = Angle(0.65625, -51, -90.3125),
                [9] = Color(40, 40, 40),
                [10] = false,
                [12] = 100,
                [13] = Vector(22, 10, -200)
            },
        },

        {
            name = "Blue Scarf",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/scarf01.mdl',
                [3] = Vector(-16, -17.375, -0.1875),
                [4] = Angle(0.65625, -51, -90.3125),
                [9] = Color(40, 162, 232),
                [10] = false,
                [12] = 100,
                [13] = Vector(22, 10, -200)
            },
        },

        {
            name = "Red Scarf",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/scarf01.mdl',
                [3] = Vector(-16, -17.375, -0.1875),
                [4] = Angle(0.65625, -51, -90.3125),
                [9] = Color(163, 83, 115),
                [10] = false,
                [12] = 100,
                [13] = Vector(22, 10, -200)
            },
        },

        {
            name = "Green Scarf",
            rendering = 1,
            metadata = {
                [1] = 'models/sal/acc/fix/scarf01.mdl',
                [3] = Vector(-16, -17.375, -0.1875),
                [4] = Angle(0.65625, -51, -90.3125),
                [10] = false,
                [9] = Color(86, 162, 84),
                [12] = 100,
                [13] = Vector(22, 10, -200)
            },
        },
    },
})]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_hatpack.lua",[=[
ashop.RegisterPremade("Random Hat Pack", {
        requireWorkshop = "358462651",

        objectTypes = {
            {
                "Wearables",
                {"ValveBiped.Bip01_Head1"},
                "Facemask"
            },
        },

        items = {
            {
                name = "Skimask",
                rendering = 1,
                metadata = {
                    [1] = 'models/hats/skimask.mdl',
                    [3] = Vector(5.03125, 0.0625, 0.21875),
                    [4] = Angle(180, -70.3125, -90.40625),
                },
            },

            {
                name = "Cig",
                rendering = 1,
                metadata = {
                    [1] = 'models/hats/cig/cig.mdl',
                    [3] = Vector(0.21875, -5.71875, -0.90625),
                    [4] = Angle(-150.125, -122.4375, -19.25),
                },
            },

            {
                name = "Cigar",
                rendering = 1,
                metadata = {
                    [1] = 'models/hats/cigar/cigar.mdl',
                    [3] = Vector(0.0625, -6.03125, -0.71875),
                    [4] = Angle(-142.53125, -122.4375, -19.25),
                },
            },

            {
                name = "Bandana",
                rendering = 1,
                metadata = {
                    [1] = 'models/hats/bandana/bandana.mdl',
                    [3] = Vector(-15, -3.5625, -0.0625),
                    [4] = Angle(0.25, -79.53125, -89.84375),
                },
            },
        }
    }
)]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_horsemask.lua",[=[
ashop.RegisterPremade("Horse Mask", {
        requireWorkshop = "166177187",

        objectTypes = {
            {
                "Wearables",
                {"ValveBiped.Bip01_Head1"},
                "Facemask"
            },
        },

        items = {
            {
                name = "Brown White Horse",
                rendering = 1,
                metadata = {
                    [1] = 'models/horsie/horsiemask.mdl',
                    [3] = Vector(3.21875, -3.375, -0.0625),
                    [4] = Angle(89.84375, 119.71875, 89.84375),
                },
            },

            {
                name = "Black Horse",
                rendering = 1,
                metadata = {
                    [1] = 'models/horsie/horsiemask.mdl',
                    [3] = Vector(3.21875, -3.375, -0.0625),
                    [4] = Angle(89.84375, 119.71875, 89.84375),
                    [11] = 1,
                },
            },

            {
                name = "Brown Horse",
                rendering = 1,
                metadata = {
                    [1] = 'models/horsie/horsiemask.mdl',
                    [3] = Vector(3.21875, -3.375, -0.0625),
                    [4] = Angle(89.84375, 119.71875, 89.84375),
                    [11] = 2,
                },
            },
        }
    }
)]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_kf2_hats.lua",[=[
ashop.RegisterPremade("KF2 Hats", {
        requireWorkshop = "438680332",

        objectTypes = {
            {
                "Wearables",
                {"ValveBiped.Bip01_Head1"},
                "Hat"
            },

            {
                "Wearables",
                {"ValveBiped.Bip01_Head1"},
                "Facemask"
            },
        },

        items = {
        {
            name = "Scully Beanie",
            rendering = 1,
            metadata = {
                [1] = 'models/splinks/kf2/cosmetics/scully_beanie.mdl',
                [10] = true,
            },
        },

        {
            name = "Scully Beanie 2",
            rendering = 1,
            metadata = {
                [1] = 'models/splinks/kf2/cosmetics/scully_beanie.mdl',
                [10] = true,
                [11] = 1
            },
        },

        {
            name = "Scully Beanie 3",
            rendering = 1,
            metadata = {
                [1] = 'models/splinks/kf2/cosmetics/scully_beanie.mdl',
                [10] = true,
                [11] = 2
            },
        },

        {
            name = "Scully Beanie 4",
            rendering = 1,
            metadata = {
                [1] = 'models/splinks/kf2/cosmetics/scully_beanie.mdl',
                [10] = true,
                [11] = 3
            },
        },

        {
            name = "Scully Beanie 5",
            rendering = 1,
            metadata = {
                [1] = 'models/splinks/kf2/cosmetics/scully_beanie.mdl',
                [10] = true,
                [11] = 4
            },
        },

        {
            name = "Scully Headphones",
            rendering = 1,
            metadata = {
                [1] = 'models/splinks/kf2/cosmetics/scullyphones.mdl',
                [10] = true,
            },
        },

        {
            name = "Scully Headphones 2",
            rendering = 1,
            metadata = {
                [1] = 'models/splinks/kf2/cosmetics/scullyphones.mdl',
                [10] = true,
                [11] = 1
            },
        },

        {
            name = "Scully Headphones 3",
            rendering = 1,
            metadata = {
                [1] = 'models/splinks/kf2/cosmetics/scullyphones.mdl',
                [10] = true,
                [11] = 2
            },
        },

        {
            name = "Scully Headphones 4",
            rendering = 1,
            metadata = {
                [1] = 'models/splinks/kf2/cosmetics/scullyphones.mdl',
                [10] = true,
                [11] = 3
            },
        },

        {
            name = "Scully Headphones 5",
            rendering = 1,
            metadata = {
                [1] = 'models/splinks/kf2/cosmetics/scullyphones.mdl',
                [10] = true,
                [11] = 4
            },
        },

        {
            name = "Scully Headphones 6",
            rendering = 1,
            metadata = {
                [1] = 'models/splinks/kf2/cosmetics/scullyphones.mdl',
                [10] = true,
                [11] = 5
            },
        },

        {
            name = "Tanaka Bandana",
            rendering = 2,
            metadata = {
                [1] = 'models/splinks/kf2/cosmetics/tanaka_bandana.mdl',
                [10] = true,
            },
        },

        {
            name = "Tanaka Bandana 2",
            rendering = 2,
            metadata = {
                [1] = 'models/splinks/kf2/cosmetics/tanaka_bandana.mdl',
                [10] = true,
                [11] = 1
            },
        },

        {
            name = "Tanaka Bandana 3",
            rendering = 2,
            metadata = {
                [1] = 'models/splinks/kf2/cosmetics/tanaka_bandana.mdl',
                [10] = true,
                [11] = 2
            },
        },

        {
            name = "Tanaka Bandana 4",
            rendering = 2,
            metadata = {
                [1] = 'models/splinks/kf2/cosmetics/tanaka_bandana.mdl',
                [10] = true,
                [11] = 3
            },
        },

        {
            name = "Gaz Mask",
            rendering = 2,
            metadata = {
                [1] = 'models/splinks/kf2/cosmetics/gas_mask.mdl',
                [10] = true,
            },
        },

        {
            name = "Gaz Mask 2",
            rendering = 2,
            metadata = {
                [1] = 'models/splinks/kf2/cosmetics/gas_mask.mdl',
                [10] = true,
                [11] = 1,
            },
        },

        {
            name = "Gaz Mask 3",
            rendering = 2,
            metadata = {
                [1] = 'models/splinks/kf2/cosmetics/gas_mask.mdl',
                [10] = true,
                [11] = 2,
            },
        },

        {
            name = "Gaz Mask 4",
            rendering = 2,
            metadata = {
                [1] = 'models/splinks/kf2/cosmetics/gas_mask.mdl',
                [10] = true,
                [11] = 3,
            },
        },

        {
            name = "Coleman Hat",
            rendering = 1,
            metadata = {
                [1] = 'models/splinks/kf2/cosmetics/coleman_hat.mdl',
                [10] = true,
            },
        },

        {
            name = "Coleman Hat 2",
            rendering = 1,
            metadata = {
                [1] = 'models/splinks/kf2/cosmetics/coleman_hat.mdl',
                [10] = true,
                [11] = 1,
            },
        },

        {
            name = "Coleman Hat 3",
            rendering = 1,
            metadata = {
                [1] = 'models/splinks/kf2/cosmetics/coleman_hat.mdl',
                [10] = true,
                [11] = 2,
            },
        },

        {
            name = "Coleman Hat 4",
            rendering = 1,
            metadata = {
                [1] = 'models/splinks/kf2/cosmetics/coleman_hat.mdl',
                [10] = true,
                [11] = 3,
            },
        },

        {
            name = "Police Helmet",
            rendering = 1,
            metadata = {
                [1] = 'models/splinks/kf2/cosmetics/briars_helmet.mdl',
                [10] = true,
            },
        },

        {
            name = "Briars Helmet",
            rendering = 2,
            metadata = {
                [1] = 'models/splinks/kf2/cosmetics/briars_helmet.mdl',
                [10] = true,
            },
        },

        {
            name = "Briars Helmet 2",
            rendering = 2,
            metadata = {
                [1] = 'models/splinks/kf2/cosmetics/briars_helmet.mdl',
                [10] = true,
                [11] = 1
            },
        },

        {
            name = "Briars Helmet 3",
            rendering = 2,
            metadata = {
                [1] = 'models/splinks/kf2/cosmetics/briars_helmet.mdl',
                [10] = true,
                [11] = 2
            },
        },

        {
            name = "Briars Helmet 4",
            rendering = 2,
            metadata = {
                [1] = 'models/splinks/kf2/cosmetics/briars_helmet.mdl',
                [10] = true,
                [11] = 3
            },
        },

        {
            name = "Briars Helmet 5",
            rendering = 2,
            metadata = {
                [1] = 'models/splinks/kf2/cosmetics/briars_helmet.mdl',
                [10] = true,
                [11] = 4
            },
        },

        {
            name = "Briars Helmet 6",
            rendering = 2,
            metadata = {
                [1] = 'models/splinks/kf2/cosmetics/briars_helmet.mdl',
                [10] = true,
                [11] = 5
            },
        },

        {
            name = "Albert\'s Hat",
            rendering = 1,
            metadata = {
                [1] = 'models/splinks/kf2/cosmetics/albert_hat.mdl',
                [10] = true,
            },
        },

        {
            name = "Albert\'s Hat 2",
            rendering = 1,
            metadata = {
                [1] = 'models/splinks/kf2/cosmetics/albert_hat.mdl',
                [10] = true,
                [11] = 1
            },
        },

        {
            name = "Albert\'s Hat 3",
            rendering = 1,
            metadata = {
                [1] = 'models/splinks/kf2/cosmetics/albert_hat.mdl',
                [10] = true,
                [11] = 2
            },
        },

        {
            name = "Albert\'s Hat 4",
            rendering = 1,
            metadata = {
                [1] = 'models/splinks/kf2/cosmetics/albert_hat.mdl',
                [10] = true,
                [11] = 3
            },
        },
    }
})]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_lol_pets.lua",[=[
ashop.RegisterPremade("LoL Pets", {
    requireWorkshop = "2051999464",

    objectTypes = {
        {
            "Pets",
        }
    },

    items = {
        {
            name = "Green Fox",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/fox_pet.mdl',
                [2] = 0,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "Blue Fox",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/fox_pet.mdl',
                [2] = 1,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "Pink Fox",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/fox_pet.mdl',
                [2] = 2,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "Red Fox",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/fox_pet.mdl',
                [2] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "White Fox",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/fox_pet.mdl',
                [2] = 4,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "Autumn Fox",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/fox_pet.mdl',
                [2] = 5,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "Purple Fox",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/fox_pet.mdl',
                [2] = 6,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "Blue Gargoyle",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/gargoyle_pet.mdl',
                [2] = 0,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "White-Orange Gargoyle",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/gargoyle_pet.mdl',
                [2] = 1,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "Ghost Gargoyle",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/gargoyle_pet.mdl',
                [2] = 2,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "Red Gargoyle",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/gargoyle_pet.mdl',
                [2] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "Gold Gargoyle",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/gargoyle_pet.mdl',
                [2] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "Light blue Gargoyle",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/gargoyle_pet.mdl',
                [2] = 4,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "Orange Tiger",
            rendering = 0,
            metadata = {
                [1] = 'models/gonzo/tiger_pet.mdl',
                [2] = 0,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "Red Tiger",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/tiger_pet.mdl',
                [2] = 1,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "Red/Gold Tiger",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/tiger_pet.mdl',
                [2] = 2,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "Light Tiger",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/tiger_pet.mdl',
                [2] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "Dark Tiger",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/tiger_pet.mdl',
                [2] = 4,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "Griffin",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/griffin_pet.mdl',
                [2] = 0,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "Yellow Griffin",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/griffin_pet.mdl',
                [2] = 1,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "Macao Griffin",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/griffin_pet.mdl',
                [2] = 2,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "Red/White Griffin",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/griffin_pet.mdl',
                [2] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "Pink Griffin",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/griffin_pet.mdl',
                [2] = 4,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "Dark Griffin",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/griffin_pet.mdl',
                [2] = 5,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "Blue Buglet",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/buglet_pet.mdl',
                [2] = 0,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "Sand Buglet",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/buglet_pet.mdl',
                [2] = 1,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "Red Buglet",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/buglet_pet.mdl',
                [2] = 2,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "Green Buglet",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/buglet_pet.mdl',
                [2] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "Yellow Buglet",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/buglet_pet.mdl',
                [2] = 4,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "Purple Buglet",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/buglet_pet.mdl',
                [2] = 5,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "Akalid",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/akalid_pet.mdl',
                [2] = 0,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "Red Akalid",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/akalid_pet.mdl',
                [2] = 1,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "White Akalid",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/akalid_pet.mdl',
                [2] = 2,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "Blue Akalid",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/akalid_pet.mdl',
                [2] = 3,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "Yellow Akalid",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/akalid_pet.mdl',
                [2] = 4,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },

        {
            name = "Night Akalid",
            rendering = 1,
            metadata = {
                [1] = 'models/gonzo/akalid_pet.mdl',
                [2] = 5,
                [4] = {
                    [1] = {
                        [1] = 'run',
                        [2] = 1,
                    },
                },
                [5] = {
                    [1] = {
                        [1] = 'idle',
                        [2] = 1,
                    },
                },
                [6] = {
                },
                [7] = {
                },
                [9] = 0.40000000596046,
            },
        },
    }
})]=])

