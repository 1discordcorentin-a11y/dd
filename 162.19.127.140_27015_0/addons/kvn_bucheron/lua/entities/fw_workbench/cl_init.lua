-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_workbench/cl_init.lua
include("shared.lua")

local FW = ForestWorks

ENT.PanelIcon = "ui_hammer"
ENT.PanelHeight = 82
ENT.ViewHeight = 120

function ENT:PanelContent()
	return FW.L("ent_workbench"), { self:StatusLine("crafting", "panel_bench_hint") }, self:GetProgress()
end






local DRAW_DISTANCE, DETAIL_DISTANCE, REST_DISTANCE, SOUND_DISTANCE = 1400, 600, 800, 700
local LINE, KERF = Color(52, 46, 42), Color(38, 26, 17)
local OILED = { 0.9, 0.83, 0.74 }
local SAWDUST, SHAVING = { 230, 205, 165 }, { 236, 214, 172 }

local function vec(p) return Vector(p[1], p[2], p[3]) end
local function ang(a) return Angle(a[1], a[2], a[3]) end

function ENT:WorkAt(localPos, localAngles)
	return LocalToWorld(localPos, localAngles or angle_zero, self:GetPos(), self:GetAngles())
end

function ENT:WorkSound(name, level, pitch, volume)
	local path = FW.SoundFresh(name)

	if path and EyePos():DistToSqr(self:GetPos()) < SOUND_DISTANCE * SOUND_DISTANCE then self:EmitSound(path, level or 58, pitch or math.random(95, 106), volume or 0.4) end
end




local happen = {}

function happen.saw(self, e) self:WorkSound("BenchSaw", 56, math.random(95, 102) + math.floor(e.s * 5), 0.34) end

function happen.sawdust(self, e, at, species)
	FW.Visual.Chips(at, -self:GetUp() + self:GetRight() * 0.3, 3, 1.2, 0.3, species)
	FW.Visual.Dust(at, 1, 3, SAWDUST)
end

function happen.offcut(self) self:WorkSound("BenchOffcut", 58, math.random(96, 108), 0.45) end

function happen.split(self, e, at)
	FW.Visual.Dust(at + self:GetUp() * 3, 3, 5, SAWDUST)
	self:WorkSound("BenchPart", 54, math.random(84, 92), 0.3)
end


function happen.part(self, e, at)
	FW.Visual.Dust(at, 1, 2, SAWDUST)
	self:WorkSound("BenchPart", 56, math.random(112, 118) - math.floor(e.s * 26), 0.3 + e.s * 0.15)
end


function happen.hit(self, e, at, species)
	FW.Visual.Dust(at, 1, 2, SAWDUST)
	if e.s >= 1 then FW.Visual.Chips(at, self:GetUp(), 2, 0.8, 0.35, species) end
	self:WorkSound("BenchHit", 60, 92 + math.floor(e.s * 16) + math.random(-2, 2), 0.3 + e.s * 0.14)
end

function happen.plane(self) self:WorkSound("BenchPlane", 55, math.random(97, 104), 0.32) end

function happen.curl(self, e, at) FW.Visual.Dust(at, 1, 2, SHAVING) end

function happen.rag(self) self:WorkSound("BenchPlane", 50, math.random(124, 132), 0.1) end

function ENT:WorkEvents(plan, t, species)
	local last = self.FWBenchT

	self.FWBenchT = t


	if not last or t <= last or t - last > 0.5 or FW.Quality() == 0 then return end

	for _, e in ipairs(FW.BenchPose.Events(plan, last, t)) do
		if happen[e.kind] then happen[e.kind](self, e, (self:WorkAt(vec(e.pos))), species) end
	end
end




function ENT:DrawItems(items, species, detail)
	local quality = FW.Quality()

	for _, it in ipairs(items) do

		local small = it.nail or it.key == "BenchCurl"

		if not small or detail and (quality > 0 or not it.sunk) then
			local visual = FW.Visual.Shared(it.key)

			if not visual.emergency then
				local pos, angles = self:WorkAt(vec(it.pos), ang(it.ang))

				FW.Visual.Draw(visual, pos, angles, { mul = it.mul and vec(it.mul) or nil, species = it.species and species or nil, tint = it.tint })
			end
		end
	end
end


function ENT:Clipped(alongY, at, above, draw)
	local axis = alongY and -self:GetRight() or self:GetForward()
	if not above then axis = -axis end

	local point = self:WorkAt(alongY and Vector(0, at, 0) or Vector(at, 0, 0))
	local previous = render.EnableClipping(true)

	render.PushCustomClipPlane(axis, axis:Dot(point))
	draw()
	render.PopCustomClipPlane()
	render.EnableClipping(previous)
end

function ENT:DrawProduct(recipe, plan, product)
	local B, data = FW.BenchPose, plan.data
	local visual = data.model and FW.Visual.Shared(data.model)
	local center = vec(B.CENTER)

	if not visual or visual.emergency then

		local whole = recipe and FW.Visual.Shared(recipe.model)

		if whole and not whole.emergency and product.landed == #plan.landed then
			local pos, angles = self:WorkAt(center)
			FW.Visual.Draw(whole, pos, angles, { mul = data.scale })
		end

		return
	end

	for _, m in ipairs(product.moving) do
		local pos, angles = self:WorkAt(vec(m.pos), ang(m.ang))
		FW.Visual.Draw(visual, pos, angles, { body = m.body, mul = m.mul })
	end

	local pos, angles = self:WorkAt(center)


	if product.blank then
		local board = FW.Visual.Shared("PlankBoard")
		local b = product.blank

		self:Clipped(true, product.reveal, true, function()
			if board.emergency then return end

			local at, turned = self:WorkAt(vec(b.pos), Angle(0, 90, 0))
			FW.Visual.Draw(board, at, turned, { mul = Vector(b.size[2] / B.PLANK, b.size[1] / B.WIDTH, b.size[3] / B.THICK), species = self:GetNWString("FW.Species", "") })
		end)

		if product.reveal > -90 then
			self:Clipped(true, product.reveal, false, function() FW.Visual.Draw(visual, pos, angles, { body = product.mask }) end)
		end

		return
	end

	if not product.visible then return end

	local oil = product.tint and product.oil or 0

	if oil <= 0 or oil >= 1 then
		FW.Visual.Draw(visual, pos, angles, { body = product.mask, tint = oil >= 1 and OILED or nil })
	else

		local middle = product.oilAlongY and B.CENTER[2] or B.CENTER[1]
		local half = (product.oilAlongY and data.size[2] or data.size[1]) / 2 + 0.2
		local at = middle - half + 2 * half * oil

		self:Clipped(product.oilAlongY, at, false, function() FW.Visual.Draw(visual, pos, angles, { body = product.mask, tint = OILED }) end)
		self:Clipped(product.oilAlongY, at, true, function() FW.Visual.Draw(visual, pos, angles, { body = product.mask }) end)
	end
end


function ENT:DrawMarks(frame)
	local angles = self:GetAngles()

	if frame.line or frame.kerf then render.SetColorMaterial() end

	if frame.line then
		local l = frame.line
		render.DrawBox(self:WorkAt(Vector(0, l.y, l.z)), angles, Vector(l.x1, -0.06, -0.1), Vector(l.x0, 0.06, 0.03), LINE)
	end

	if frame.kerf then
		local k = frame.kerf
		render.DrawBox(self:WorkAt(Vector(k.x, k.y, k.z)), angles, Vector(-k.width / 2 - 0.02, -0.16, -k.depth), Vector(k.width / 2 + 0.02, 0.16, 0.03), KERF)
	end
end

function ENT:WorkPlan(recipe, start, finish)
	if self.FWPlanFor ~= start or self.FWPlanRecipe ~= recipe or self.FWPlanEnd ~= finish then
		self.FWPlanFor, self.FWPlanRecipe, self.FWPlanEnd = start, recipe, finish
		self.FWPlan = FW.BenchPose.Plan(finish - start, recipe and FW.BenchProducts[recipe.model])
		self.FWBenchT = nil
	end

	return self.FWPlan
end

function ENT:Draw()
	local visual = self:GetVisual()
	if not visual then return end

	local pos, angles = self:GetPos(), self:GetAngles()

	FW.Visual.Draw(visual, pos, angles)
	if visual.emergency then return end

	local distance = EyePos():DistToSqr(pos)
	if distance > DRAW_DISTANCE * DRAW_DISTANCE then return end

	local start, finish = self:GetStartTime(), self:GetEndTime()


	if not self:GetWorking() or finish <= start then
		self.FWPlan, self.FWPlanFor = nil, nil
		if distance > REST_DISTANCE * REST_DISTANCE then return end

		FW.BenchRest = FW.BenchRest or FW.BenchPose.RestItems()
		self:DrawItems(FW.BenchRest)

		return
	end

	local recipe = FW.Recipes[self:GetNWString("FW.Recipe", "")]
	local species = self:GetNWString("FW.Species", "")
	if species == "" then species = nil end

	local plan = self:WorkPlan(recipe, start, finish)
	local t = math.Clamp(CurTime() - start, 0, plan.duration)
	local frame = FW.BenchPose.Frame(plan, t)

	self:DrawItems(frame.items, species, distance < DETAIL_DISTANCE * DETAIL_DISTANCE)
	self:DrawMarks(frame)
	self:DrawProduct(recipe, plan, frame.product)
	self:WorkEvents(plan, t, species)
end

