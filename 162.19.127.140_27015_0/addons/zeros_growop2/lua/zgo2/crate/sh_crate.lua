-- oink.industries
-- lua source: addons/zeros_growop2/lua/zgo2/crate/sh_crate.lua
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
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a8f37760d2bdad129bec4d9806402bda615a4c59389983ebaecffb7abcfbc94e

	[6] = Vector(10,0,10),
	[7] = Vector(0,0,10),
	[8] = Vector(-10,0,10),

	[9] = Vector(5,0,12),
	[10] = Vector(-5,0,12),
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 367b8f45bcaf5440f857b4bf8f020a2edea98a6d183ae4a9560e42564c3461d9

	[11] = Vector(10,0,15),
	[12] = Vector(0,0,15),
	[13] = Vector(-10,0,15),

	[14] = Vector(5,0,17),
	[15] = Vector(-5,0,17),

	[16] = Vector(10,0,20),
	[17] = Vector(0,0,20),
	[18] = Vector(-10,0,20),
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7604e6f927f18ad65b54aa3239acb3b9d86c4ada4dd4affc589de8f95b139392

	[19] = Vector(5,0,22),
	[20] = Vector(-5,0,22),
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7604e6f927f18ad65b54aa3239acb3b9d86c4ada4dd4affc589de8f95b139392

	[21] = Vector(10,0,25),
	[22] = Vector(0,0,25),
	[23] = Vector(-10,0,25),

	[24] = Vector(5,0,27),
	[25] = Vector(-5,0,27),
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768

