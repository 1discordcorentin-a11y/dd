-- oink.industries
-- lua source: addons/zeros_growop2_v1.6.5/lua/sh_zgo2_config_mule.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

zgo2 = zgo2 or {}
zgo2.config = zgo2.config or {}
zgo2.config.Mules = {}

local function AddMule(data) return table.insert(zgo2.config.Mules,data) end

AddMule({
	// Name of the transfer service
	name = "Fernando",

	// How much does the transfer of weed cost per g
	cost = 3,

	// How much weed will be lost on the way (This value scales by distance, the further the destination is away the more weed will be lost but never more then this defined value)
	spillage = 10, // 10%

	// How fast is this transfer server
	speed = 1,

	// Thumbnail image of the mule
	img = Material("materials/zerochain/zgo2/mules/Fernando.png", "noclamp smooth"),
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464

	/*
	What job can use this mule
	jobs = {
		[TEAM_OTHER] = true,
	},

	// What rank can use this mule
	ranks = {
		["superadmin"] = true,
	},
	*/
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464

AddMule({
	name = "Emilia",
	cost = 5,
	spillage = 5,
	speed = 1.25,
	img = Material("materials/zerochain/zgo2/mules/Emilia.png", "noclamp smooth")
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513441

// The transporter movie reference
AddMule({
	name = "Frank",
	cost = 15,
	spillage = 1,
	speed = 5,
	img = Material("materials/zerochain/zgo2/mules/Frank.png", "noclamp smooth"),
	jobs = zgo2.config.Jobs.Pro,
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9478aecd34313751b9c3c759678f9c2812a750c073795cd99ab38b68b399f0a6

AddMule({
	name = "High Tony",
	cost = 1,
	spillage = 25,
	speed = 1.25,
	img = Material("materials/zerochain/zgo2/mules/Tony.png", "noclamp smooth")
})


                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e6ae5065f2dfdeeaada46b2f993869a302c8417648485c6d30d21f66e72c7c5a


// NOTE This Mule will be used if mules are disabled, since we need some travel informations
if zgo2.config.Marketplace.DisableMules then
	zgo2.config.Mules[ 6666 ] = {
		name = "Generic",
		cost = 0,
		spillage = 0,
		speed = 15,
	}
end

