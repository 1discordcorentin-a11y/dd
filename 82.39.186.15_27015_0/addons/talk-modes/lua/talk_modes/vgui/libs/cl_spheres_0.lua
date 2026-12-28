-- oink.industries
-- lua source: addons/talk-modes/lua/talk_modes/vgui/libs/cl_spheres.lua
-- Rings! Not to be confused with Circles!

function render.StartRings()
	render.SetStencilEnable(true)
	render.ClearStencil()
end

function render.AddRing(pos, radius, thickness, steps)
	local innerRadius = thickness < 0 and radius - thickness or radius
	local outerRadius = thickness > 0 and radius + thickness or radius

	-- Hijack the stencil state back to known defaults, if this somehow gets in your way you probably don't need this library.
	render.SetStencilTestMask(255)
	render.SetStencilWriteMask(255)

	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilPassOperation(STENCIL_KEEP)
	render.SetStencilFailOperation(STENCIL_KEEP)

	render.SetColorMaterial()

	-- 1. Inside-facing sphere, increments the whole area to 1
	render.SetStencilZFailOperation(STENCIL_INCR)
	render.DrawSphere(pos, -outerRadius, steps, steps, Color(0, 255, 0, 0))

	-- 2. Outside-facing sphere, decrements the front-facing zfail to 0
	render.SetStencilZFailOperation(STENCIL_DECR)
	render.DrawSphere(pos, outerRadius, steps, steps, Color(0, 255, 0, 0))

	-- 3. Inside-facing sphere, increments the inner radius by 1 (to 2) and resets parts of what step 2 did back to 1
	render.SetStencilZFailOperation(STENCIL_INCR)
	render.DrawSphere(pos, -innerRadius, steps, steps, Color(0, 255, 0, 0))

	-- 4. Undo step 3 with a smaller radius outside-facing sphere to fix the front-facing zfail again and to fix the border
	render.SetStencilZFailOperation(STENCIL_DECR)
	render.DrawSphere(pos, innerRadius, steps, steps, Color(0, 255, 0, 0))
end

function render.EndRings(color)
	render.SetStencilReferenceValue(1)
	render.SetStencilCompareFunction(STENCIL_EQUAL)

	cam.Start2D()
		surface.SetDrawColor(color)
		surface.DrawRect(0, 0, ScrW(), ScrH())
	cam.End2D()

	render.SetStencilEnable(false)
end

function render.DrawRing(pos, radius, thickness, steps, color)
	render.StartRings()
	render.AddRing(pos, radius, thickness, steps)
	render.EndRings(color)
end
