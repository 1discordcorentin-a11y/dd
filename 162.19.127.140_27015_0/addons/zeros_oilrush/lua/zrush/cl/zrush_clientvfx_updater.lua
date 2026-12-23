-- oink.industries
-- lua source: addons/zeros_oilrush/lua/zrush/cl/zrush_clientvfx_updater.lua
if SERVER then return end
-- Use the engine's cached entity iterator when available. The fallback keeps
-- this compatibility patch safe on an older Garry's Mod branch.
local iterateEntities = ents.Iterator or function() return ipairs(ents.GetAll()) end

-- These flags are written only by the two helpers in this addon version.
-- Seed existing flags once for hot reloads, including flags on other classes.
-- Thereafter visit only active effects/client props for the far cleanup.
local active = setmetatable({}, { __mode = "k" })
local function UpdateActive(ent)
	if ent._zrushParticle or ent._zrushUpdateClientProp then
		active[ent] = true
	else
		active[ent] = nil
	end
end
for _, ent in iterateEntities() do
	if IsValid(ent) then UpdateActive(ent) end
end
hook.Add("EntityRemoved", "ZRUSH.Optimization.ActiveVFX", function(ent, fullUpdate)
	-- Client full updates can preserve/recreate an entity with active flags.
	-- Keep tracking until the regular validity/flag cleanup handles it.
	if fullUpdate then return end
	active[ent] = nil
end)

local function ClientPropsUpdate(ent)
	local GotUpdated = (ent._zrushUpdateClientProp or false)

	if (GotUpdated == false && ent.ReadyForClientUpdates) then
		ent:Rebuild_ClientPipes()
		ent._zrushUpdateClientProp = true
	end
	UpdateActive(ent)
end
local function LoopedVFXUpdate(ent)
	local HasLoopedParticle = (ent._zrushParticle or false)
	local ExpectedLoopedParticle = ent:ReturnLoopVFX()

	if (ExpectedLoopedParticle) then

		if (ExpectedLoopedParticle != HasLoopedParticle) then
			ent:StopAndDestroyParticles()
			ent:CreateLoopVFX(ExpectedLoopedParticle)
			ent._zrushParticle = ExpectedLoopedParticle
		end
	else

		ent:StopAndDestroyParticles()
		ent._zrushParticle = false
	end
	UpdateActive(ent)
end

local zursh_pCheckEnts = {
	["zrush_drillhole"] = {VFX = true, CLProp = false},
	["zrush_drilltower"] = {VFX = false, CLProp = true},
	["zrush_drillpipe_holder"] = {VFX = false, CLProp = true},
	["zrush_burner"] = {VFX = true, CLProp = false},
	["zrush_refinery"] = {VFX = true, CLProp = false},
}


// This handels the looped VFX
hook.Add("Think", "ZRUSH.Think.VFX.UPDATER",
function()

	local maxVisDist = GetConVarNumber("zrush_cl_vfx_updatedistance")

	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	local pos = ply:GetPos()
	local EntsInSphere = ents.FindInSphere(pos, maxVisDist)

	for i=1,#EntsInSphere do
		local ent = EntsInSphere[i]

		if IsValid(ent) then

			local entUpdateData = zursh_pCheckEnts[ent:GetClass()]

			if(entUpdateData)then

				if(entUpdateData.CLProp)then
					ClientPropsUpdate(ent)
				end

				if(entUpdateData.VFX)then
					LoopedVFXUpdate(ent)
				end
			end
		end
	end

	-- Remove particles that are far away. Per-entity operations are unchanged;
	-- unrelated world entities no longer participate in this cleanup pass.
	for v in pairs(active) do
		if not IsValid(v) or not (v._zrushParticle or v._zrushUpdateClientProp) then
			active[v] = nil
		elseif (v:GetPos():Distance(pos) > maxVisDist) then
			if(v._zrushParticle)then
				v:StopAndDestroyParticles()
				v._zrushParticle = false
			end
			if(v._zrushUpdateClientProp)then
				v._zrushUpdateClientProp = false
			end
			active[v] = nil
		end
	end
end)

