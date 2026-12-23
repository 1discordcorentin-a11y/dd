-- oink.industries
-- lua source: addons/zeros_fruitslicer/lua/entities/zfs_fruit/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.AutomaticFrameAdvance = true
ENT.Spawnable = false
ENT.AdminSpawnable = false
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.PrintName = "Fruit"
ENT.Author = "ClemensProduction aka Zerochain"
ENT.Information = "info"
ENT.Category = "Zeros FruitSlicer"
ENT.Model = "models/zerochain/fruitslicerjob/fs_melon.mdl"
ENT.DisableDuplicator = false
-- How many Knife hits does it take to Finish this Product
ENT.PrepareAmount = 100
-- Here we can set the Bodygroup at which we want to change the color
ENT.ChangeColorAtBodygroup = -1
--Here we set the color we want when the fruit is sliced
ENT.LastBodygroup_Color = nil
ENT.AngleOffset = Angle(0, 0, 0)

