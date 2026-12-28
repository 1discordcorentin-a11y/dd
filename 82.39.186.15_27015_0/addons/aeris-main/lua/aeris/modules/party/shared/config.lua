-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/party/shared/config.lua
Aeris.Party.Config = Aeris.Party.Config or {}

local CFG = Aeris.Party.Config

CFG.MaxMembers = 10

CFG.AnswerTime = 20
CFG.InviteDelay = 3
CFG.RefusalDelay = 30

CFG.SyncDelay = 0.5

CFG.Commands = {
	["!groupe"] = true,
	["/groupe"] = true,
}

Aeris.Party.STATES = {
	Normal = 0,
	Fainted = 1,
	InBall = 2,
}

