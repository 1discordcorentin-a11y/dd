-- oink.industries
-- lua source: @militaryrp/gamemode/modules/gameroom/cl_gameroom.lua


local PAWNS = {
"mrp_leclerc", "mrp_tigre", "mrp_fregate", "mrp_eiffel",
"mrp_t90m", "mrp_mi28", "mrp_bmpt", "mrp_basile",
}

hook.Add("Initialize", "ParadoxMRP:GameRoom", function()
if not istable(MAGNATE) or not istable(MAGNATE.FICHAS) then return end

for i, name in ipairs(PAWNS) do

if MAGNATE.FICHAS[i] and file.Exists("models/magnate_juego/" .. name .. ".mdl", "GAME") then
MAGNATE.FICHAS[i] = name
end
end
end)


local GAMES = {"RULETA", "BLACKJACK", "POKER", "POOLBAR", "AJEDREZ", "LASTCARD", "ISLA", "MAGNATE"}

local function forgetSlot(id)
local view = istable(TRAGA) and TRAGA.C.vistas[id]
if not view then return end


if view.suena then
view.suena:Stop()
end

TRAGA.C.vistas[id] = nil
end



net.Receive("ParadoxMRP:GameRoomLeave", function()
for _ = 1, net.ReadUInt(8) do
local id = net.ReadUInt(16)
forgetSlot(id)

for _, name in ipairs(GAMES) do
if istable(_G[name]) then
_G[name].C.Olvida(id)
end
end
end
end)

