-- oink.industries
-- lua source: addons/[core][security]_!!!_patches/lua/autorun/3d_stream_radio_think_slowdown_sh.lua
local CurTime = CurTime

_3DStreamRadio_ThinkSlowdown_oThink = _3DStreamRadio_ThinkSlowdown_oThink or nil

local INTERVAL = 0.15

local lastThink = 0

local function think()
	if (lastThink + INTERVAL) > CurTime() then
		return
	end

	lastThink = CurTime()

	_3DStreamRadio_ThinkSlowdown_oThink()
end

local function init()
	if not _3DStreamRadio_ThinkSlowdown_oThink then
		_3DStreamRadio_ThinkSlowdown_oThink = hook.GetTable().Think["3DStreamRadio_mainHook_Think"]
	end

	assert(_3DStreamRadio_ThinkSlowdown_oThink, "no stream radio")

	hook.Add("Think", "3DStreamRadio_mainHook_Think", think)
end

if GAMEMODE then
	init()
else
	hook.Add("Initialize", "3dStreamRadio_ThinkSlowdown", init)
end

