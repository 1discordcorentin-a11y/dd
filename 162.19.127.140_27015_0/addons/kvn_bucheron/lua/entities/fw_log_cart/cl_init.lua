-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_log_cart/cl_init.lua
include("shared.lua")

local FW = ForestWorks

ENT.PanelIcon = "ui_cart"
ENT.PanelHeight = 66

local LOAD_MUL = Vector(0.95, 0.56, 0.56)
local BUNDLE_MUL = Vector(1, 0.42, 0.5)
local MAX_SHOWN = 12

function ENT:VisualKey()
	return self:GetUpgraded() and "LogCartUpgraded" or "LogCart"
end








local exp, abs = math.exp, math.abs

function ENT:ViewPose()
	local pos, angles = self:GetPos(), self:GetAngles()
	local ply = LocalPlayer()

	if not IsValid(ply) or self:GetPusher() ~= ply or not ply:Alive() then
		self.FWView = nil

		return pos, angles
	end

	local view = self.FWView
	local frame = FrameNumber()

	if view and view.frame == frame then return view.pos, view.angles end

	if not view then
		view = { pos = Vector(pos), yaw = angles.y }
		self.FWView = view
	end

	local dt = math.Clamp(FrameTime(), 0, 0.1)
	local feet = ply:GetPos()
	local goal, yaw = FW.CartPull.Step({ view.pos.x, view.pos.y }, view.yaw, { feet.x, feet.y }, ply:EyeAngles().y, dt, FW.Config.Cart.Speed * dt)

	view.pos = Vector(goal[1], goal[2], Lerp(1 - exp(-dt * 12), view.pos.z, pos.z))
	view.yaw = yaw


	local error2d = math.sqrt((pos.x - view.pos.x) ^ 2 + (pos.y - view.pos.y) ^ 2)

	if error2d > 90 or abs(math.AngleDifference(angles.y, view.yaw)) > 75 then
		view.pos, view.yaw = Vector(pos), angles.y
	elseif error2d > 40 then
		local k = 1 - exp(-dt * 6)

		view.pos.x, view.pos.y = Lerp(k, view.pos.x, pos.x), Lerp(k, view.pos.y, pos.y)
	end

	view.frame, view.angles = frame, Angle(0, view.yaw, 0)

	return view.pos, view.angles
end

function ENT:Draw()
	local visual = self:GetVisual()
	if not visual then return end

	local pos, angles = self:ViewPose()

	local roll = FW.Visual.Rolling(self, pos, angles, 9.1, "CartRoll")

	local ground, groundAngles = pos, angles
	local dump = FW.Visual.DumpState(self)


	if dump then pos, angles = FW.Visual.DumpTransform(ground, groundAngles, dump, Vector(-34, 0, 9), 26) end

	FW.Visual.Draw(visual, pos, angles, { roll = roll })

	if dump then
		FW.Visual.DrawDumped(self, pos, angles, ground, groundAngles, dump, function(index)
			return Vector(2, (index % 3 - 1) * 8.6, 18 + math.floor(index / 3) * 7.8)
		end, -34, BUNDLE_MUL)
	end

	local cargo = FW.ParseCargo(self:GetLoad())
	local count = math.min(#cargo, MAX_SHOWN)
	if count == 0 then return end


	local fresh = math.min(self:GetAddCount(), count)
	local from, at = self:GetAddFrom(), self:GetAddAt()
	local ply, by = LocalPlayer(), self:GetNWEntity("FW.AddBy", NULL)

	if fresh > 0 and IsValid(ply) and from:DistToSqr(ply:GetPos() + Vector(0, 0, 62)) < 1600 then
		from = FW.Visual.CarryStart(ply, from)
	end


	for index = 0, count - 1 do
		local item = cargo[index + 1]
		local row = math.floor(index / 3)
		local spot = LocalToWorld(Vector(2, (index % 3 - 1) * 8.6, 18 + row * 7.8), angle_zero, pos, angles)
		local drawAngles = angles
		local order = index - (count - fresh)

		local mul = item.kind == "l" and LOAD_MUL or BUNDLE_MUL
		local hidden, placed


		if order == 0 and IsValid(by) then hidden, placed = FW.Carry.Placing(by, at, spot, angles, mul, item.kind == "l" and "log" or "bundle") end
		if order >= 0 and not placed then spot, drawAngles = FW.Visual.Arrival(from, spot, angles, at + order * 0.08) end

		if not hidden then
			local visual = FW.Visual.Shared(item.kind == "l" and "Log" or item.kind == "r" and "PlankRefined" or "PlankBundle")

			FW.Visual.Draw(visual, spot, drawAngles, { mul = mul, species = item.species })
		end
	end
end

function ENT:PanelContent()
	return FW.L("ent_cart"), {
		FW.L("panel_load", self:GetLoadCount(), self:GetMaxCount()) .. " · " .. FW.L("panel_weight", self:GetLoadWeight(), self:GetMaxWeight()),
		FW.L(self:GetLocked() and "panel_locked" or "panel_open"),
	}, self:GetLoadWeight() / math.max(1, self:GetMaxWeight())
end

function ENT:RemovedClient()
end

