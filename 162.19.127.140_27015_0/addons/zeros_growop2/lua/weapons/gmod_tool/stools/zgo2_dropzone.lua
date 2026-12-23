-- oink.industries
-- lua source: addons/zeros_growop2/lua/weapons/gmod_tool/stools/zgo2_dropzone.lua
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
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7604e6f927f18ad65b54aa3239acb3b9d86c4ada4dd4affc589de8f95b139392

	if trEnt:IsWorld() then
		zclib.Zone.ToolLeftClick("zgo2_drop_zone", self, self:GetOwner(), trace, {})

		return true
	else
		return false
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a8f37760d2bdad129bec4d9806402bda615a4c59389983ebaecffb7abcfbc94e

function TOOL:RightClick(trace)
	if trace.Hit and trace.HitPos then
		zclib.Zone.ToolRightClick("zgo2_drop_zone", self, self:GetOwner(), trace)

		return true
	else
		return false
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 367b8f45bcaf5440f857b4bf8f020a2edea98a6d183ae4a9560e42564c3461d9

function TOOL:Deploy()
	zclib.Zone.ToolDeploy("zgo2_drop_zone", self)
end

function TOOL:Holster()
	zclib.Zone.ToolHolster("zgo2_drop_zone", self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7604e6f927f18ad65b54aa3239acb3b9d86c4ada4dd4affc589de8f95b139392

function TOOL:Think()
	zclib.Zone.ToolThink("zgo2_drop_zone", self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768

