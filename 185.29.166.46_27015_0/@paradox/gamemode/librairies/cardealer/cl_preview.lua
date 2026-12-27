-- oink.industries
-- lua source: @paradox/gamemode/librairies/cardealer/cl_preview.lua
local CarDealer = Paradox.CarDealer

function CarDealer.CreateModelPreview(resolved, appearance, pos, ang)
local entity = ClientsideModel(resolved.model, RENDERGROUP_OPAQUE)
if not IsValid(entity) then return nil, "Impossible de créer l'aperçu." end
entity:SetNoDraw(true)
entity:SetPos(pos or vector_origin)
entity:SetAngles(ang or angle_zero)
entity:SetSkin(appearance.skin or 0)
if appearance.color then
entity:SetColor(Color(appearance.color.r, appearance.color.g, appearance.color.b))
end

for group, value in pairs(appearance.bodygroups or {}) do entity:SetBodygroup(tonumber(group), value) end

return {entity = entity, parts = {}}
end

function CarDealer.CreatePreview(definition, appearance, pos, ang)
local resolved = CarDealer.Resolve(definition)
if not resolved then return nil, "L'addon de ce véhicule est indisponible." end

return CarDealer.Types[resolved.vehicleType].CreatePreview(resolved, appearance or definition, pos, ang)
end

function CarDealer.DrawPreview(preview)
if not IsValid(preview.entity) then return end
preview.entity:DrawModel()
for _, part in ipairs(preview.parts) do
if IsValid(part) then part:DrawModel() end
end
end

function CarDealer.RemovePreview(preview)
for _, part in ipairs(preview.parts) do
if IsValid(part) then part:Remove() end
end

if IsValid(preview.entity) then preview.entity:Remove() end
end

