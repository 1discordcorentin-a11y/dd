-- oink.industries
-- lua source: addons/kvn_hacker/lua/autorun/kvn_hacker.lua





KvnHacker = KvnHacker or {}

local D = "kvn_hacker/"


local PARTAGES = { "sh_config.lua", "sh_bruteforce.lua", "sh_reseau.lua", "sh_touches.lua", "sh_saisie.lua" }
local SERVEUR = { "sv_base.lua", "sv_scan.lua", "sv_issues.lua", "sv_session.lua" }
local CLIENT_ = { "cl_theme.lua", "cl_sons.lua", "cl_jeu.lua", "cl_ui.lua", "cl_police.lua", "cl_victime.lua" }

local function liste(motif)
	local t = file.Find(D .. motif, "LUA") or {}
	table.sort(t)
	return t
end




local function inclure(f)
	if not file.Exists(D .. f, "LUA") then return end
	local ok, err = pcall(include, D .. f)
	if not ok then ErrorNoHalt("[Kaven Hacker] " .. f .. " : " .. tostring(err) .. "\n") end
end


local PC = { sh = liste("pc/sh_*.lua"), sv = liste("pc/sv_*.lua"), cl = liste("pc/cl_*.lua") }

if SERVER then
	for _, f in ipairs(PARTAGES) do AddCSLuaFile(D .. f) end
	for _, f in ipairs(PC.sh) do AddCSLuaFile(D .. "pc/" .. f) end
	for _, f in ipairs(PC.cl) do AddCSLuaFile(D .. "pc/" .. f) end

	for _, f in ipairs(liste("cl_*.lua")) do AddCSLuaFile(D .. f) end
end

for _, f in ipairs(PARTAGES) do inclure(f) end
for _, f in ipairs(PC.sh) do inclure("pc/" .. f) end

if SERVER then
	for _, f in ipairs(PC.sv) do inclure("pc/" .. f) end
	for _, f in ipairs(SERVEUR) do inclure(f) end
else
	for _, f in ipairs(PC.cl) do inclure("pc/" .. f) end
	for _, f in ipairs(CLIENT_) do inclure(f) end
end

