-- oink.industries
-- lua source: addons/common_computer/lua/common_computer/core/cl_clientdata.lua
local firstLoad = ComComp.ClientData == nil
ComComp.ClientData = ComComp.ClientData or {}
ComComp.ClientData.Path = "common_computer/client_data.json"
ComComp.ClientData.Data = ComComp.ClientData.Data or {}

-- Restore a valid accent color from client preferences, including JSON tables.
-- @param value any Saved color. @return Color
local function NormalizeColor(value)
	if istable(value) and isnumber(value.r) and isnumber(value.g) and isnumber(value.b) then
		return Color(value.r, value.g, value.b, isnumber(value.a) and value.a or 255)
	end

	return Color(133, 200, 255)
end

-- Defaults must be available even when the addon loads after Initialize.
local data = ComComp.ClientData.Data
data.Color = NormalizeColor(data.Color)
data.WallpaperPath = data.WallpaperPath or "common_computer/wallpapers/common_computer.jpg"

function ComComp.ClientData:Save()
	local data = util.TableToJSON(self.Data, true)
	file.Write(self.Path, data)
end

function ComComp.ClientData:Load()
	local data = file.Read(self.Path, "DATA")
	if data then
		data = util.JSONToTable(data)
		if istable(data) then table.Merge(self.Data, data) end
	end
	self.Data.Color = NormalizeColor(self.Data.Color)
end

function ComComp.ClientData:Get(id, default)
	if self.Data[id] == nil then return default end
	return self.Data[id]
end

function ComComp.ClientData:Set(id, value)
	if id == "Color" then
		value = NormalizeColor(value)
	end
	self.Data[id] = value
end

if firstLoad then
	ComComp.ClientData:Load()
end

hook.Add("Initialize", "CC:ClientData:Load", function()
	hook.Run("CC:ClientData:Setup", ComComp.ClientData.Data)
	
	ComComp.ClientData:Load()
end)

hook.Add("ShutDown", "CC:ClientData::Save", function()
	ComComp.ClientData:Save()
end)

