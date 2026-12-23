-- oink.industries
-- lua source: addons/kvn_balance/lua/autorun/kvn_balance.lua










KvnBalance = KvnBalance or {}

local D = "kvn_balance/"


local PARTAGES = { "sh_config.lua", "sh_voix.lua", "sh_reseau.lua", "sh_web.lua" }
local SERVEUR = { "sv_donnees.lua", "sv_lieux.lua", "sv_equipes.lua", "sv_missions.lua", "sv_balance.lua", "sv_scene.lua", "sv_admin.lua" }
local CLIENT = { "cl_reseau.lua", "cl_voix.lua", "cl_hud.lua", "cl_page.lua", "cl_camera.lua" }

local function estMorceauWeb(f)
	return string.match(f, "^cl_web_%d+%.lua$") ~= nil
end


local function inclure(f)
	if not file.Exists(D .. f, "LUA") then return end
	local ok, err = pcall(include, D .. f)
	if not ok then ErrorNoHalt("[Kaven Balance] " .. f .. " : " .. tostring(err) .. "\n") end
end

if SERVER then
	for _, f in ipairs(PARTAGES) do AddCSLuaFile(D .. f) end
	for _, f in ipairs(CLIENT) do AddCSLuaFile(D .. f) end
end

for _, f in ipairs(PARTAGES) do inclure(f) end

if SERVER then



	for n = 1, tonumber(KvnBalance.WebMorceaux) or 0 do
		local f = D .. "cl_web_" .. n .. ".lua"
		if file.Exists(f, "LUA") then AddCSLuaFile(f) else ErrorNoHalt("[Kaven Balance] morceau absent : " .. f .. "\n") end
	end
	for _, f in ipairs(SERVEUR) do inclure(f) end
else
	for _, f in ipairs(CLIENT) do
		if not estMorceauWeb(f) then inclure(f) end
	end
end

