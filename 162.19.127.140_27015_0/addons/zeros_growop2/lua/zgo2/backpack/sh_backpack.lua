-- oink.industries
-- lua source: addons/zeros_growop2/lua/zgo2/backpack/sh_backpack.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Backpack = zgo2.Backpack or {}
zgo2.Backpack.List = zgo2.Backpack.List or {}

/*

	The backpack swep can be used to transport weed

*/
zgo2.Backpack.Offsets = {}
zgo2.Backpack.Offsets["default"] = {	Vector(-2,-7.2,-3.2),	Angle(-8,0,0),	0.9}
zgo2.Backpack.Offsets["models/player/corpse1.mdl"] = Vector(-2,-7,0)
zgo2.Backpack.Offsets["models/player/monk.mdl"] = Vector(-2,-7,-1)
zgo2.Backpack.Offsets["models/player/police_fem.mdl"] = Vector(-2,-8,0)
zgo2.Backpack.Offsets["models/player/gman_high.mdl"] = {	Vector(-2,-8,-1),	Angle(0,0,0),	1}
zgo2.Backpack.Offsets["models/player/alyx.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group01/female_01.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group01/female_02.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group01/female_03.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group01/female_04.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group01/female_05.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group01/female_06.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group03m/female_06.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group03/female_01.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group03/female_02.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group03/female_03.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group03/female_04.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group03/female_05.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group03/female_06.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group03m/female_01.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group03m/female_02.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group03m/female_03.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group03m/female_04.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group03m/female_05.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group03m/female_06.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/police_fem.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/mossman.mdl"] = {	Vector(-2,-6.7,-1),	Angle(4,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/mossman_arctic.mdl"] = {	Vector(-2,-6.7,-1),	Angle(4,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/p2_chell.mdl"] = {	Vector(-2,-5.7,-0.3),	Angle(0,0,0),	0.75}
zgo2.Backpack.Offsets["models/player/arctic.mdl"] = {	Vector(-2,-7,-1),	Angle(-10,0,0),	0.9}
zgo2.Backpack.Offsets["models/player/barney.mdl"] = {	Vector(-2,-7,-2),	Angle(-10,0,0),	0.9}
zgo2.Backpack.Offsets["models/player/breen.mdl"] = {	Vector(-2,-6,-2),	Angle(-10,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/barney.mdl"] = {	Vector(-2,-7,-2),	Angle(-10,0,0),	0.9}
zgo2.Backpack.Offsets["models/player/barney.mdl"] = {	Vector(-2,-7,-2),	Angle(-10,0,0),	0.9}
zgo2.Backpack.Offsets["models/player/barney.mdl"] = {	Vector(-2,-7,-2),	Angle(-10,0,0),	0.9}
zgo2.Backpack.Offsets["models/player/barney.mdl"] = {	Vector(-2,-7,-2),	Angle(-10,0,0),	0.9}
zgo2.Backpack.Offsets["models/player/barney.mdl"] = {	Vector(-2,-7,-2),	Angle(-10,0,0),	0.9}
zgo2.Backpack.Offsets["models/player/barney.mdl"] = {	Vector(-2,-7,-2),	Angle(-10,0,0),	0.9}
zgo2.Backpack.Offsets["models/player/phoenix.mdl"] = {	Vector(-2,-7,0),	Angle(-12,0,0),	0.9}
zgo2.Backpack.Offsets["models/player/combine_super_soldier.mdl"] = {	Vector(-2,-7,0),	Angle(-12,0,0),	0.9}
zgo2.Backpack.Offsets["models/player/combine_soldier_prisonguard.mdl"] = {	Vector(-2,-7,0),	Angle(-12,0,0),	0.9}
zgo2.Backpack.Offsets["models/player/combine_soldier.mdl"] = {	Vector(-2,-7,0),	Angle(-12,0,0),	0.9}



/*
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 367b8f45bcaf5440f857b4bf8f020a2edea98a6d183ae4a9560e42564c3461d9

	Here we can register custom items for the Backpack, this serves as a method to overwrite certain checks

*/
zgo2.Backpack.Items = {}
function zgo2.Backpack.RegisterItem(id, data) zgo2.Backpack.Items[ id ] = data end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 736221d25f202915ecf2e4abdfa1e20dbcb0eff7d9b39b8ca65b6db222851832

/*
zgo2.Backpack.RegisterItem("entity_class",{
	CanPickUp = function(ent) return true end,

	CanDrop = function(ply, data)
		return true
	end,

	GetData = function(slot_data)
		return { key = val, otherkey = val }
	end,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7604e6f927f18ad65b54aa3239acb3b9d86c4ada4dd4affc589de8f95b139392

	DisplayOverwrite = function(itm,SlotData)
		local CustomImagePanel = vgui.Create("Panel")
		return CustomImagePanel
	end
})
*/

/*
zgo2.Backpack.RegisterItem("prop_physics",{
	CanPickUp = function(ent) return true end,
	CanDrop = function(ply, data) return true end
})
*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a8f37760d2bdad129bec4d9806402bda615a4c59389983ebaecffb7abcfbc94e

