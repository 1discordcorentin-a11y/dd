-- oink.industries
-- lua source: lua/melon_commander/shared/utility/render.lua
-- Rendering utilities
MelonCommander.Utility.Render = {
	DeferredDrawCalls = {},
	
 	CircleL = {},
 	CircleR = {},
 	CircleLMask = {},
	CircleRMask = {},
	CirclesSetUp = false,

	ColorMaterial = Material("color")
}

function MelonCommander.Utility.Render.DeferDrawCall(f)
	table.insert(MelonCommander.Utility.Render.DeferredDrawCalls, f)
end

function MelonCommander.Utility.Render.ClearDeferredDrawCalls()
	MelonCommander.Utility.Render.DeferredDrawCalls = {}
end

function MelonCommander.Utility.Render.DrawWorldCircle(center, radius, color, ignoreZ)
	local circle = {}
	MelonCommander.Utility.Render.DefineCircle(circle, center.x, center.y, radius, 32)

	local z = center.z + 1

	MelonCommander.Utility.Render.DrawDefinedWorldCircle(circle, z, color, ignoreZ)
end

function MelonCommander.Utility.Render.DrawDefinedWorldCircle(circle, z, color, ignoreZ)
	local prevI = 2
	for i = 3, #circle do
		local first = circle[i]
		local second = circle[prevI]

		local firstZ = z
		local secondZ = z

		if istable(z) then
			firstZ = z[i]
			secondZ = z[prevI]
		end

		render.DrawLine(
			Vector(first.x, first.y, firstZ), 
			Vector(second.x, second.y, secondZ), 
			color, 
			not ignoreZ
		)

		prevI = i
	end
end

function MelonCommander.BeginWorldRender(pos, size)
  size = size or 0.15

	pos = pos + Vector(0.0, 0.0, math.cos(CurTime() / 2.0))

	local angle = (pos - EyePos()):GetNormalized():Angle()
	angle = Angle(0.0, angle.y, 0.0)
	angle.y = angle.y + math.sin(CurTime()) * 10.0

	angle:RotateAroundAxis(angle:Up(), -90.0)
	angle:RotateAroundAxis(angle:Forward(), 90.0)

	cam.Start3D2D(pos, angle, size)
  cam.IgnoreZ(true)
end

function MelonCommander.EndWorldRender()
	cam.IgnoreZ(false)
	cam.End3D2D()
end

function MelonCommander.Utility.Render.DrawWorldText(pos, text, size)
	MelonCommander.BeginWorldRender(pos, size)
		surface.SetFont(MelonCommander.FontBig)
		local tW, tH = surface.GetTextSize(text)

		local padX = 20
		local padY = 5

		surface.SetDrawColor(0, 0, 0, 100)
		surface.DrawRect(-tW / 2 - padX, -padY, tW + padX * 2, tH + padY * 2)

		draw.SimpleText(text, MelonCommander.FontBig, -tW / 2, 0, color_white)
	MelonCommander.EndWorldRender()
end

function MelonCommander.Utility.Render.DrawWorldBar(pos, current, max, color, size)
	local ratio = math.Clamp(current / max, 0.0, 1.0)
	
  MelonCommander.BeginWorldRender(pos, size)
		local padX = 10
		local padY = 5

    local tW = 90.0
    local tH = 16

		surface.SetDrawColor(0, 0, 0, 100)
		surface.DrawRect(-tW / 2 - padX, -padY, tW + padX * 2, tH + padY * 2)

		surface.SetDrawColor(color)
    surface.DrawRect(-tW / 2, 0, tW * ratio, tH)
  MelonCommander.EndWorldRender()
end

function MelonCommander.Utility.Render.DrawWorldRectangle(pos, color, size)
  MelonCommander.BeginWorldRender(pos, size)
		local padX = 10
		local padY = 5

    local tW = 32.0
    local tH = 32.0

		surface.SetDrawColor(0, 0, 0, 100)
		surface.DrawRect(-tW / 2 - padX, -padY, tW + padX * 2, tH + padY * 2)

		surface.SetDrawColor(color)
    surface.DrawRect(-tW / 2, 0, tW, tH)
  MelonCommander.EndWorldRender()
end

function MelonCommander.Utility.Render.DefineCircle(circleTable, x, y, radius, seg)
	table.insert(circleTable, { 
		x = x, 
		y = y, 
		u = 0.5, 
		v = 0.5 
	})

	for i = 0, seg do
		local a = math.rad((i / seg) * -360)
		table.insert(circleTable, { 
			x = x + math.sin(a) * radius, 
			y = y + math.cos(a) * radius, 
			u = math.sin(a) / 2 + 0.5, 
			v = math.cos(a) / 2 + 0.5 
		})
	end

	local a = math.rad(0)  -- This is needed for non absolute segment counts

	table.insert(circleTable, { 
		x = x + math.sin(a) * radius, 
		y = y + math.cos(a) * radius, 
		u = math.sin(a) / 2 + 0.5, 
		v = math.cos(a) / 2 + 0.5 
	})
end

local function setupCircles(pad, originY, radius, border)
  local w = ScrW()-pad
  local segments = 16 -- resolution, best kept at multiples of 2

  MelonCommander.Utility.Render.DefineCircle(
  	MelonCommander.Utility.Render.CircleL, 
  	pad,
  	originY,
  	radius+border,
  	segments
	)

  MelonCommander.Utility.Render.DefineCircle(
  	MelonCommander.Utility.Render.CircleLMask, 
  	pad, 
  	originY, 
  	radius, 
  	segments
	)
  
  MelonCommander.Utility.Render.DefineCircle(
  	MelonCommander.Utility.Render.CircleR, 
  	w, 
  	originY, 
  	radius+border, 
  	segments
	)

  MelonCommander.Utility.Render.DefineCircle(
  	MelonCommander.Utility.Render.CircleRMask, 
  	w, 
  	originY, 
  	radius, 
  	segments
	)
end

/*
Draws round box but hollow
TODO: uhhhh its always centered maybe we should'nt do that
x is x 
y is y 
w is width (from x to end of screen) 
h is height (from y to bottom of screen)
border is border in pixels
padding - in pixels how much you cut off x and w
color is color
*/
function MelonCommander.Utility.Render.DrawRoundBoxBorder(x, y, w, h, border, padding, color)
	if not MelonCommander.Utility.Render.CirclesSetUp then
		setupCircles(x+padding, h, h/2, border)
		MelonCommander.Utility.Render.CirclesSetUp = true
	end
	surface.SetMaterial(MelonCommander.Utility.Render.ColorMaterial)
	
	--stencil setup, fully stolen from https://wiki.facepunch.com/gmod/render_stencils
	render.SetStencilEnable(true)
	render.ClearStencil()
	render.SetStencilTestMask(255)
	render.SetStencilWriteMask(255)
	render.SetStencilPassOperation(STENCILOPERATION_KEEP)
	render.SetStencilZFailOperation(STENCILOPERATION_KEEP)
	render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
	render.SetStencilReferenceValue(9)
	render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
	
	-- draw mask
	surface.SetDrawColor(0, 0, 0, 255)
	surface.DrawRect(x+padding, y, w - (padding*2), h)
	surface.DrawPoly(MelonCommander.Utility.Render.CircleLMask)
	surface.DrawPoly(MelonCommander.Utility.Render.CircleRMask)
	
	-- stencil can start its job now
	render.SetStencilFailOperation(STENCILOPERATION_KEEP)
	render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NOTEQUAL)
	
	-- finally draw rounded box
	surface.SetDrawColor(color)
	surface.DrawPoly(MelonCommander.Utility.Render.CircleL)
	surface.DrawPoly(MelonCommander.Utility.Render.CircleR)
	surface.DrawRect(x+padding, y-border, w - (padding*2), h+(border*2))
	
	render.SetStencilEnable(false)
end

