-- oink.industries
-- lua source: addons/kvn_bucheron/lua/forestworks/sh_cartpull.lua









ForestWorks = ForestWorks or {}
local FW = ForestWorks
FW.CartPull = FW.CartPull or {}
local M = FW.CartPull

local sqrt, cos, sin, rad, deg = math.sqrt, math.cos, math.sin, math.rad, math.deg
local atan2 = math.atan2 or function(y, x) return math.atan(y, x) end

M.Handle = { -38.6, 0, 40 }
M.BarHalf = 14
M.Grip = 6.5
M.Hold = 15
M.Break = 50
M.Reach = 70


function M.HandleAt(pos, yaw)
	local r = rad(yaw)

	return { pos[1] + cos(r) * M.Handle[1], pos[2] + sin(r) * M.Handle[1] }
end










M.TurnRate = 320

function M.Step(pos, yaw, feet, look, dt, step)
	local turn = ((look - yaw + 180) % 360) - 180
	local most = M.TurnRate * (dt or 0)

	if turn > most then turn = most elseif turn < -most then turn = -most end

	local heading = yaw + turn
	local r = rad(heading)
	local reach = M.Hold - M.Handle[1]
	local goal = { feet[1] + cos(r) * reach, feet[2] + sin(r) * reach }

	local handle = M.HandleAt(pos, yaw)
	local gx, gy = handle[1] - feet[1], handle[2] - feet[2]
	local gap = sqrt(gx * gx + gy * gy)

	local mx, my = goal[1] - pos[1], goal[2] - pos[2]
	local distance = sqrt(mx * mx + my * my)
	local k = 1

	if step and distance > step and distance > 0 then k = step / distance end

	return { pos[1] + mx * k, pos[2] + my * k }, yaw + turn * (step and distance > step and k or 1), gap, k
end


function M.SpeedFactor(base, load)
	return base * (1 - 0.22 * math.min(1, math.max(0, load or 0)))
end


function M.OnHandle(hit)
	return hit[1] < -27 and math.abs(hit[2]) < M.BarHalf + 3
end

