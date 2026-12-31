-- oink.industries
-- lua source: addons/zeros_growop2_v1.6.5/lua/weapons/gmod_tool/stools/zgo2_dropzone.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

AddCSLuaFile()
TOOL.Category = "Zeros GrowOP 2"
TOOL.Name = "#DropZone"
TOOL.Command = nil

if (CLIENT) then
	language.Add("tool.zgo2_dropzone.name", "Zeros GrowOP 2 - DropZone")
	language.Add("tool.zgo2_dropzone.desc", "LeftClick: Creates a new DropZone. \nRightClick: Cancels / Removes a DropZone.")
	language.Add("tool.zgo2_dropzone.0", "LeftClick: Creates a new DropZone.")
	language.Add("tool.zgo2_dropzone.1", "RightClick: Removes the DropZone.")
end

function TOOL:LeftClick(trace)
	local trEnt = trace.Entity

	if trEnt:IsPlayer() then return false end
	if IsFirstTimePredicted() == false then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9478aecd34313751b9c3c759678f9c2812a750c073795cd99ab38b68b399f0a6

	if trEnt:IsWorld() then
		zclib.Zone.ToolLeftClick("zgo2_drop_zone", self, self:GetOwner(), trace, {})

		return true
	else
		return false
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a0abb05d5bdb8603cb590cbf044402fa68852201f14b99b6f9b5f32e644497d4

function TOOL:RightClick(trace)
	if trace.Hit and trace.HitPos then
		zclib.Zone.ToolRightClick("zgo2_drop_zone", self, self:GetOwner(), trace)

		return true
	else
		return false
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 928f3356c5eae25411e38e7b1477f227693377a56c52a3d485de35400a57ce7a

function TOOL:Deploy()
	zclib.Zone.ToolDeploy("zgo2_drop_zone", self)
end

function TOOL:Holster()
	zclib.Zone.ToolHolster("zgo2_drop_zone", self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9478aecd34313751b9c3c759678f9c2812a750c073795cd99ab38b68b399f0a6

function TOOL:Think()
	zclib.Zone.ToolThink("zgo2_drop_zone", self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464

