-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/hud/client/discovery.lua
local Discovery = Aeris.HUD.Discovery
local FLOOR_BITS = 3
local CELL_BITS = 12
local CLAMP_NO_MIPS = 4 + 8 + 256
local REDRAW_INTERVAL = 1

local tCells = Discovery.New()
local tFogs = {}
local fNextRedraw = 0
local vQuery = Vector()

local function getFog(iFloor)
	if tFogs[iFloor] then return tFogs[iFloor] end

	local sName = "aeris_map_fog_" .. iFloor
	local tTexture = GetRenderTargetEx(sName, Discovery.GRID, Discovery.GRID, RT_SIZE_NO_CHANGE,
		MATERIAL_RT_DEPTH_NONE, CLAMP_NO_MIPS, 0, IMAGE_FORMAT_RGBA8888)
	tFogs[iFloor] = {
		texture = tTexture,
		material = CreateMaterial(sName, "UnlitGeneric", {
			["$basetexture"] = tTexture:GetName(),
			["$translucent"] = 1,
			["$vertexcolor"] = 1,
			["$vertexalpha"] = 1
		})
	}

	return tFogs[iFloor]
end

local function eraseDiscovered(tFloorCells)
	local iGrid = Discovery.GRID

	draw.NoTexture()
	surface.SetDrawColor(color_white)
	render.OverrideBlend(true, BLEND_ZERO, BLEND_ZERO, BLENDFUNC_ADD)
	for iRow = 0, iGrid - 1 do
		local iStart
		for iColumn = 0, iGrid do
			local bKnown = iColumn < iGrid and tFloorCells[iRow * iGrid + iColumn]
			if bKnown then
				iStart = iStart or iColumn
			elseif iStart then
				surface.DrawRect(iStart, iRow, iColumn - iStart, 1)
				iStart = nil
			end
		end
	end
	render.OverrideBlend(false)
end

local function redraw(iFloor)
	local fAlpha = surface.GetAlphaMultiplier()

	render.PushRenderTarget(getFog(iFloor).texture)
	render.OverrideAlphaWriteEnable(false)
	render.OverrideAlphaWriteEnable(true, true)
	render.Clear(0, 0, 0, 255)
	surface.SetAlphaMultiplier(1)
	cam.Start2D()
		eraseDiscovered(tCells[iFloor])
	cam.End2D()
	surface.SetAlphaMultiplier(fAlpha)
	render.OverrideAlphaWriteEnable(false)
	render.PopRenderTarget()
end

hook.Add("HUDPaint", "aeris/hud/redraw-map-fog", function()
	if RealTime() < fNextRedraw then return end

	fNextRedraw = RealTime() + REDRAW_INTERVAL
	for iFloor = 1, #tCells do redraw(iFloor) end
end)

function Aeris.HUD.GetMapFogMaterial(tFloor)
	for iFloor, tConfig in ipairs(Aeris.HUD.Config.MapFloors) do
		if tConfig == tFloor then return getFog(iFloor).material end
	end
end

function Aeris.HUD.IsDiscovered(vPos)
	local fZ = math.max(vPos.z, Discovery.LOWEST_Z)
	vQuery:SetUnpacked(vPos.x, vPos.y, fZ)
	local iFloor, iCell = Discovery.CellAt(vQuery)

	return iFloor ~= nil and tCells[iFloor][iCell] == true
end

net.Receive("Aeris.HUD:DiscoverySync", function()
	tCells = Discovery.Decode(net.ReadString())
	fNextRedraw = 0
end)

net.Receive("Aeris.HUD:DiscoveryReveal", function()
	local iFloor = net.ReadUInt(FLOOR_BITS)
	Discovery.Reveal(tCells, iFloor, net.ReadUInt(CELL_BITS))
	fNextRedraw = 0
end)

