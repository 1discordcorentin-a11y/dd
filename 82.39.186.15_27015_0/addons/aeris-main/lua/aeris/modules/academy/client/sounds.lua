-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/academy/client/sounds.lua
Aeris.Academy.Sounds = {}

local Sounds = Aeris.Academy.Sounds
local Academy = Aeris.Academy

local SOUND_LEVEL = 62
local CHALK_VARIANTS, TAP_VARIANTS, BRUSH_VARIANTS = 6, 4, 4
local CHALK_INTERVAL, BRUSH_INTERVAL, WRITE_INTERVAL = 0.09, 0.16, 0.07
local FAST_STROKE = 90

local nextSound = {}

local function play(tCanvas, sName, iVariants, fX, fY, iPitch, fVolume)
	local sPath = "aeris/academie/" .. sName .. math.random(iVariants) .. ".wav"
	sound.Play(sPath, tCanvas:ToWorld(fX, fY, 2), SOUND_LEVEL, iPitch, fVolume)
end

local function canPlay(xKey, fInterval)
	if (nextSound[xKey] or 0) > RealTime() then return false end

	nextSound[xKey] = RealTime() + fInterval

	return true
end

function Sounds:OnStroke(tCanvas, tOp, iBefore)
	local tPoints = tOp.points
	local iCount = #tPoints
	local fX, fY = tPoints[iCount - 1], tPoints[iCount]
	local bBrush = tOp.kind == Academy.KIND_BRUSH

	if iBefore == 0 and not bBrush then
		return play(tCanvas, "tape", TAP_VARIANTS, fX, fY, math.random(94, 108), 0.6)
	end

	if not canPlay(tCanvas, bBrush and BRUSH_INTERVAL or CHALK_INTERVAL) then return end

	local iFrom = math.max(iBefore - 1, 1)
	local fSpeed = math.min(math.Distance(tPoints[iFrom], tPoints[iFrom + 1], fX, fY) / FAST_STROKE, 1)
	if bBrush then
		play(tCanvas, "brosse", BRUSH_VARIANTS, fX, fY, 88 + fSpeed * 22, 0.45 + fSpeed * 0.4)
	else
		play(tCanvas, "craie", CHALK_VARIANTS, fX, fY, 90 + fSpeed * 24, 0.3 + fSpeed * 0.5)
	end
end

function Sounds:OnWriting(tCanvas, fX, fY)
	if not canPlay(tCanvas, WRITE_INTERVAL) then return end

	local bTap = math.random(3) == 1
	play(tCanvas, bTap and "tape" or "craie", bTap and TAP_VARIANTS or CHALK_VARIANTS, fX, fY, math.random(96, 112), 0.45)
end

function Sounds:OnWipe(tCanvas, fX, fY)
	if not canPlay(tCanvas, BRUSH_INTERVAL) then return end

	play(tCanvas, "brosse", BRUSH_VARIANTS, fX or 0, fY or 0, math.random(86, 98), 0.8)
end

hook.Add("EntityRemoved", "aeris/academy/forget-sounds", function(eRemoved)
	local tCanvas = Academy.Canvases[eRemoved]
	if tCanvas then nextSound[tCanvas] = nil end
end)

