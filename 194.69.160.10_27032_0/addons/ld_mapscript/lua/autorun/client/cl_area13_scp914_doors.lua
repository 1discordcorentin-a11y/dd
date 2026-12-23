-- oink.industries
-- lua source: addons/ld_mapscript/lua/autorun/client/cl_area13_scp914_doors.lua
-- Dessine le modèle de porte (Entity) à la pose répliquée par le serveur.
local function DrawDoor(door)
    door:SetRenderOrigin(door:GetNW2Vector("SCP914_DoorOrigin", door:GetPos()))
    door:SetRenderAngles(door:GetNW2Angle("SCP914_DoorAngles", door:GetAngles()))
    door:InvalidateBoneCache()
    door:DrawModel()
    door:SetRenderOrigin()
    door:SetRenderAngles()
    door:InvalidateBoneCache()
end

hook.Add("EntityNetworkedVarChanged", "SCP914_SyncDoorModels", function(ent, name)
    if name ~= "SCP914_DoorOrigin" or not IsValid(ent) then return end
    ent.RenderOverride = DrawDoor
end)

