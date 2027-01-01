-- oink.industries
-- lua source: addons/zeros_growop2_v1.6.5/lua/zgo2/crate/sh_crate.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Crate = zgo2.Crate or {}
zgo2.Crate.List = zgo2.Crate.List or {}

/*

	Players can use crates to easly move multiple weedbranches

*/
zgo2.Crate.Spots = {
	[1] = Vector(10,0,5),
	[2] = Vector(0,0,5),
	[3] = Vector(-10,0,5),

	[4] = Vector(5,0,7),
	[5] = Vector(-5,0,7),
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a0abb05d5bdb8603cb590cbf044402fa68852201f14b99b6f9b5f32e644497d4

	[6] = Vector(10,0,10),
	[7] = Vector(0,0,10),
	[8] = Vector(-10,0,10),

	[9] = Vector(5,0,12),
	[10] = Vector(-5,0,12),
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 928f3356c5eae25411e38e7b1477f227693377a56c52a3d485de35400a57ce7a

	[11] = Vector(10,0,15),
	[12] = Vector(0,0,15),
	[13] = Vector(-10,0,15),

	[14] = Vector(5,0,17),
	[15] = Vector(-5,0,17),

	[16] = Vector(10,0,20),
	[17] = Vector(0,0,20),
	[18] = Vector(-10,0,20),
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9478aecd34313751b9c3c759678f9c2812a750c073795cd99ab38b68b399f0a6

	[19] = Vector(5,0,22),
	[20] = Vector(-5,0,22),
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9478aecd34313751b9c3c759678f9c2812a750c073795cd99ab38b68b399f0a6

	[21] = Vector(10,0,25),
	[22] = Vector(0,0,25),
	[23] = Vector(-10,0,25),

	[24] = Vector(5,0,27),
	[25] = Vector(-5,0,27),
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464

