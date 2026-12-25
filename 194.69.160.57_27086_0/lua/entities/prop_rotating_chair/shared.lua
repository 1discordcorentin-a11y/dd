-- oink.industries
-- lua source: lua/entities/prop_rotating_chair/shared.lua
ENT.Type = "anim"

ENT.PrintName = "#ukdev.prop_rotating_chair.name"
ENT.Editable = true

list.Set("Vehicles", "Unknown Developer & DenDi85: prop_rotating_chair", {
    Name = "#ukdev.prop_rotating_chair.name",
	Model = "models/dendi85/chairs/bases/hl_01.mdl",
	Class = "prop_rotating_chair",
	Category = "#spawnmenu.category.chairs",
	Author = "Unknown Developer & DenDi85",
	Information = "A rotating chair that can be used for various purposes.",
})

local seats = file.Find("models/dendi85/chairs/seats/*.mdl", "GAME")
local seat_count = #seats

for i = 1, seat_count, 1 do
	seats[i] = "models/dendi85/chairs/seats/" .. seats[i]
end

ENT.SeatModels = seats

local bases = file.Find("models/dendi85/chairs/bases/*.mdl", "GAME")
local base_count = #bases

for i = 1, base_count, 1 do
	bases[i] = "models/dendi85/chairs/bases/" .. bases[i]
end

ENT.BaseModels = bases

local base_model_extended_values = {}

for i = 1, base_count, 1 do
	local model_path = bases[i]
	base_model_extended_values["#ukdev.prop_rotating_chair." .. string.match(model_path, "([^/\\.]+).mdl$")] = model_path
end

local base_model_extended = {
	KeyName = "base_model",
	Edit = {
		type = "Combo",
		values = base_model_extended_values
	}
}

local seat_model_extended_values = {}

for i = 1, seat_count, 1 do
	local model_path = seats[i]
	seat_model_extended_values["#ukdev.prop_rotating_chair." .. string.match(model_path, "([^/\\.]+).mdl$")] = model_path
end

local seat_model_extended = {
	KeyName = "seat_model",
	Edit = {
		type = "Combo",
		values = seat_model_extended_values
	}
}

local view_limit_extended = {
	KeyName = "viewlimit",
	Edit = {
		type = "Int",
		min = 0,
		max = 360
	}
}

local wheels_extended = {
	KeyName = "wheels",
	Edit = {
		type = "Bool"
	}
}

local function update_model(self, _, old, new)
	if old == new then return end -- what the fuck garry?

	timer.Simple(0, function()
		if self:IsValid() then
			self:Initialize()
		end
	end)
end

local view_update, wheels_update

if SERVER then

	function view_update(self, _, old, new)
		if old == new then return end -- what the fuck garry?

		timer.Simple(0, function()
			if not self:IsValid() then return end

			local seat_entity = self.m_eSeat
			if seat_entity ~= nil and seat_entity:IsValid() then
				self:UpdateViewLimit(seat_entity)
			end
		end)
	end

	function wheels_update(self, _, old, new)
		if old == new then return end -- what the fuck garry?

		timer.Simple(0, function()
			if self:IsValid() then
				self:UpdateWheels()
			end
		end)
	end

end

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "BaseModel", base_model_extended)
	self:NetworkVar("String", 1, "SeatModel", seat_model_extended)
	self:NetworkVar("Int", 0, "ViewLimit", view_limit_extended)
	self:NetworkVar("Bool", 0, "Wheels", wheels_extended)

	if SERVER then
		---@diagnostic disable-next-line: undefined-field
		self:SetBaseModel(bases[math.random(1, base_count)])

		---@diagnostic disable-next-line: undefined-field
		self:SetSeatModel(seats[math.random(1, seat_count)])

		---@diagnostic disable-next-line: undefined-field
		self:SetViewLimit(-1)

		---@diagnostic disable-next-line: undefined-field
		self:SetWheels(false)

		self:NetworkVarNotify("ViewLimit", view_update)
		self:NetworkVarNotify("Wheels", wheels_update)
	end

	self:NetworkVarNotify("BaseModel", update_model)
	self:NetworkVarNotify("SeatModel", update_model)
end

