-- oink.industries
-- lua source: @militaryrp/gamemode/modules/spectate/sh_spectate.lua
ParadoxMRP.Spectate = ParadoxMRP.Spectate or {}

local Spectate = ParadoxMRP.Spectate

Spectate.NET_ACTION = "ParadoxMRP:SpectateAction"
Spectate.NET_STATE = "ParadoxMRP:SpectateState"
Spectate.NET_ESP = "ParadoxMRP:SpectateESP"

Spectate.Action = {
STOP = 1,
FREE_CAM = 2,
RELOCK = 3,
CYCLE_MODE = 4,
SELECT_TARGET = 5,
UPDATE_POS = 6,
TELEPORT_HERE = 7,
}

Spectate.ActionBits = 3

Spectate.Mode = {
NONE = 0,
CHASE = 1,
IN_EYE = 2,
ROAMING = 3,
}

Spectate.ModeBits = 2

Spectate.ESPFlag = {
ALIVE = 1,
IN_CHAR = 2,
CLOAKED = 4,
DOWNED = 8,
}

Spectate.ESPFlagBits = 4

Spectate.ESPFaction = {
NONE = 0,
FRANCE = 1,
RUSSIE = 2,
}

Spectate.ESPFactionBits = 2

