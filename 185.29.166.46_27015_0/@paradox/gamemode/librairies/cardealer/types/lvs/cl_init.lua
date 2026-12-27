-- oink.industries
-- lua source: @paradox/gamemode/librairies/cardealer/types/lvs/cl_init.lua
local CarDealer = Paradox.CarDealer
local adapter = CarDealer.Types[CarDealer.Type.LVS]

function adapter.CreatePreview(resolved, appearance, pos, ang)
local preview, err = CarDealer.CreateModelPreview(resolved, appearance, pos, ang)
if not preview then return nil, err end
for _, data in ipairs(resolved.wheels) do
local wheel = ClientsideModel(data.model, RENDERGROUP_OPAQUE)
if IsValid(wheel) then
wheel:SetNoDraw(true)
wheel:SetParent(preview.entity)
wheel:SetLocalPos(data.pos)
wheel:SetLocalAngles(data.ang or angle_zero)
wheel:SetModelScale(data.scale or 1, 0)
preview.parts[#preview.parts + 1] = wheel
end
end

return preview
end

