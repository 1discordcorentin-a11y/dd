-- oink.industries
-- lua source: addons/realistic-police_v1.10.0/lua/entities/realistic_police_camera/cl_init.lua
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.10.0 (stable)
*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198308379546

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 3351b62fbaac881757a12a8cadc7385fd818a17f56ab9dc17e5a1fde70022873

function ENT:SetupDataTables()
	self:NetworkVar( "Bool", 0, "RptCam" )
    self:NetworkVar( "String", 1, "RptRotate" )
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198308379523
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- bc4204b147d6bb71ba6a9b733bc1da9726b03905583ed036460097f25123eff4

function ENT:Draw()
    self:DrawModel()   
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198308379523

