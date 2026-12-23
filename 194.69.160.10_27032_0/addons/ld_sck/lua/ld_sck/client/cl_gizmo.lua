-- oink.industries
-- lua source: addons/ld_sck/lua/ld_sck/client/cl_gizmo.lua
-- LD SCK Pose · dessin axes + session d'edition live
LDSck = LDSck or {}

LDSck.Session = LDSck.Session or {
	active = false,
	wep = NULL,
	space = "V", -- "V" | "W"
	element = nil,
	mode = "translate", -- translate | rotate | scale
	axis = "x", -- x | y | z | free
}

local COL = {
	x = Color(220, 64, 64),
	y = Color(64, 200, 96),
	z = Color(64, 140, 230),
	sel = Color(255, 220, 80),
	dim = Color(180, 180, 180, 60),
}

--[[
@return table|nil elements, Entity|nil boneEnt
]]
local function resolveTarget(sess)
	local wep = sess.wep
	if not IsValid(wep) then return end

	local owner = wep:GetOwner()
	if not IsValid(owner) then return end

	if sess.space == "V" then
		local vm = owner:GetViewModel()
		if not IsValid(vm) then return end
		return wep.VElements, vm
	end

	return wep.WElements, owner
end

--[[
Element SCK courant.
@return table|nil, table|nil basetab, Entity|nil
]]
function LDSck.GetActiveElement()
	local sess = LDSck.Session
	if not sess.active then return end
	local basetab, ent = resolveTarget(sess)
	if not basetab or not sess.element then return end
	local tab = basetab[sess.element]
	if not istable(tab) then return end
	return tab, basetab, ent
end

--[[
Applique un delta selon mode / axe.
@param dx number mouse X
@param dy number mouse Y
@param shift boolean fine
]]
function LDSck.ApplyMouseDelta(dx, dy, shift)
	local tab = LDSck.GetActiveElement()
	if not tab then return end

	local cfg = LDSck.Config or {}
	local fine = shift and 0.2 or 1
	local sess = LDSck.Session
	local axis = sess.axis
	local amt = (dx + dy) * fine

	if sess.mode == "translate" then
		local sens = (cfg.SensTranslate or 0.04) * fine
		local v = Vector(tab.pos.x, tab.pos.y, tab.pos.z)
		if axis == "x" then
			v.x = v.x + dx * sens
		elseif axis == "y" then
			v.y = v.y + dx * sens
		elseif axis == "z" then
			v.z = v.z - dy * sens
		else
			v.x = v.x + dx * sens
			v.z = v.z - dy * sens
		end
		tab.pos = v
	elseif sess.mode == "rotate" then
		local sens = (cfg.SensRotate or 0.35) * fine
		local a = Angle(tab.angle.p, tab.angle.y, tab.angle.r)
		if axis == "x" then
			a.p = a.p + dx * sens
		elseif axis == "y" then
			a.y = a.y + dx * sens
		elseif axis == "z" then
			a.r = a.r + dx * sens
		else
			a.p = a.p + dy * sens
			a.y = a.y + dx * sens
		end
		tab.angle = a
	else -- scale
		local sens = (cfg.SensScale or 0.002) * fine
		local s = Vector(tab.size.x, tab.size.y, tab.size.z)
		local d = amt * sens
		if axis == "x" then
			s.x = math.max(0.01, s.x + d)
		elseif axis == "y" then
			s.y = math.max(0.01, s.y + d)
		elseif axis == "z" then
			s.z = math.max(0.01, s.z + d)
		else
			local u = math.max(0.01, s.x + d)
			s.x, s.y, s.z = u, u, u
		end
		tab.size = s
	end

	if LDSck.OnElementChanged then
		LDSck.OnElementChanged(tab)
	end
end

--[[
Nudges clavier (pas unitaires).
@param key string "x+"|"x-"|"y+"|"y-"|"z+"|"z-"
@param shift boolean
]]
function LDSck.Nudge(key, shift)
	local tab = LDSck.GetActiveElement()
	if not tab then return end

	local stepT = shift and 0.05 or 0.25
	local stepR = shift and 0.5 or 2
	local stepS = shift and 0.01 or 0.05
	local sess = LDSck.Session
	local sign = string.sub(key, 2, 2) == "+" and 1 or -1
	local ax = string.sub(key, 1, 1)

	if sess.mode == "translate" then
		local v = Vector(tab.pos.x, tab.pos.y, tab.pos.z)
		if ax == "x" then
			v.x = v.x + sign * stepT
		elseif ax == "y" then
			v.y = v.y + sign * stepT
		else
			v.z = v.z + sign * stepT
		end
		tab.pos = v
	elseif sess.mode == "rotate" then
		local a = Angle(tab.angle.p, tab.angle.y, tab.angle.r)
		if ax == "x" then
			a.p = a.p + sign * stepR
		elseif ax == "y" then
			a.y = a.y + sign * stepR
		else
			a.r = a.r + sign * stepR
		end
		tab.angle = a
	else
		local s = Vector(tab.size.x, tab.size.y, tab.size.z)
		if ax == "x" then
			s.x = math.max(0.01, s.x + sign * stepS)
		elseif ax == "y" then
			s.y = math.max(0.01, s.y + sign * stepS)
		else
			s.z = math.max(0.01, s.z + sign * stepS)
		end
		tab.size = s
	end

	if LDSck.OnElementChanged then
		LDSck.OnElementChanged(tab)
	end
end

local function drawAxisLine(origin, dir, len, col, thick)
	local a = origin
	local b = origin + dir * len
	render.DrawLine(a, b, col, true)
	-- Pointe
	local tip = b
	local side = dir:Angle():Right()
	render.DrawLine(tip, tip - dir * (len * 0.12) + side * (len * 0.06), col, true)
	render.DrawLine(tip, tip - dir * (len * 0.12) - side * (len * 0.06), col, true)
	if thick then
		render.DrawLine(a + side * 0.15, b + side * 0.15, col, true)
		render.DrawLine(a - side * 0.15, b - side * 0.15, col, true)
	end
end

--[[
Dessine le gizmo pour l'element actif.
]]
function LDSck.DrawActiveGizmo()
	local sess = LDSck.Session
	if not sess.active then return end

	local tab, basetab, ent = LDSck.GetActiveElement()
	if not tab then return end

	local pos, _ang, boneAng = LDSck.GetElementTransform(basetab, tab, ent)
	if not pos or not boneAng then return end

	local cfg = LDSck.Config or {}
	local len = sess.space == "V" and (cfg.AxisLenView or 8) or (cfg.AxisLenWorld or 12)
	local axis = sess.axis

	local axes = {
		{ id = "x", dir = boneAng:Forward(), col = COL.x },
		{ id = "y", dir = boneAng:Right(), col = COL.y },
		{ id = "z", dir = boneAng:Up(), col = COL.z },
	}

	render.SetColorMaterial()
	for _, ax in ipairs(axes) do
		local col = ax.col
		local selected = (axis == ax.id) or (axis == "free")
		if axis ~= "free" and axis ~= ax.id then
			col = Color(col.r, col.g, col.b, 70)
		elseif axis == ax.id then
			col = COL.sel
		end
		drawAxisLine(pos, ax.dir, len, col, selected and axis == ax.id)
	end

	-- Centre
	render.DrawWireframeSphere(pos, len * 0.06, 6, 6, Color(255, 255, 255, 180), true)
end

-- Viewmodel : apres le draw arme
hook.Add("PostDrawViewModel", "LDSck.GizmoVM", function(vm, ply, wep)
	local sess = LDSck.Session
	if not sess.active or sess.space ~= "V" then return end
	if not IsValid(wep) or wep ~= sess.wep then return end
	if not IsValid(vm) then return end

	cam.IgnoreZ(true)
	LDSck.DrawActiveGizmo()
	cam.IgnoreZ(false)
end)

-- World / 3e personne
hook.Add("PostDrawOpaqueRenderables", "LDSck.GizmoWM", function()
	local sess = LDSck.Session
	if not sess.active or sess.space ~= "W" then return end
	if not IsValid(sess.wep) then return end
	LDSck.DrawActiveGizmo()
end)

-- Cam 3e personne legere en mode World (voir WElements local)
hook.Add("CalcView", "LDSck.WorldCam", function(ply, origin, angles, fov)
	local sess = LDSck.Session
	if not sess.active or sess.space ~= "W" then return end
	if not IsValid(ply) or ply ~= LocalPlayer() then return end

	return {
		origin = origin - angles:Forward() * 55 + angles:Right() * 18 + angles:Up() * 8,
		angles = angles,
		fov = fov,
		drawviewer = true,
	}
end)

-- ALT + souris = drag gizmo (sans bloquer le look hors ALT)
hook.Add("CreateMove", "LDSck.GizmoDrag", function(cmd)
	local sess = LDSck.Session
	if not sess.active then return end
	if not input.IsKeyDown(KEY_LALT) and not input.IsKeyDown(KEY_RALT) then
		sess._lastMx, sess._lastMy = nil, nil
		return
	end

	-- Delta souris moteur (ALT maintenu) — bloque le look le temps du drag
	local dx = cmd:GetMouseX()
	local dy = cmd:GetMouseY()
	if dx == 0 and dy == 0 then return end

	cmd:SetMouseX(0)
	cmd:SetMouseY(0)
	LDSck.ApplyMouseDelta(dx, -dy, input.IsKeyDown(KEY_LSHIFT) or input.IsKeyDown(KEY_RSHIFT))
end)

hook.Add("PlayerButtonDown", "LDSck.Hotkeys", function(ply, btn)
	if ply ~= LocalPlayer() then return end
	local sess = LDSck.Session
	if not sess.active then return end

	-- Ne pas manger les touches si un TextEntry a le focus
	local focus = vgui.GetKeyboardFocus()
	if IsValid(focus) and (focus:GetName() == "DTextEntry" or focus.IsEditing) then
		return
	end

	local shift = input.IsKeyDown(KEY_LSHIFT) or input.IsKeyDown(KEY_RSHIFT)

	if btn == KEY_1 then
		sess.mode = "translate"
	elseif btn == KEY_2 then
		sess.mode = "rotate"
	elseif btn == KEY_3 then
		sess.mode = "scale"
	elseif btn == KEY_X then
		sess.axis = "x"
	elseif btn == KEY_Y then
		sess.axis = "y"
	elseif btn == KEY_Z then
		sess.axis = "z"
	elseif btn == KEY_F then
		sess.axis = "free"
	elseif btn == KEY_TAB then
		sess.space = (sess.space == "V") and "W" or "V"
	elseif btn == KEY_LEFT then
		LDSck.Nudge("x-", shift)
	elseif btn == KEY_RIGHT then
		LDSck.Nudge("x+", shift)
	elseif btn == KEY_UP then
		LDSck.Nudge("z+", shift)
	elseif btn == KEY_DOWN then
		LDSck.Nudge("z-", shift)
	elseif btn == KEY_COMMA then
		LDSck.Nudge("y-", shift)
	elseif btn == KEY_PERIOD then
		LDSck.Nudge("y+", shift)
	end

	if LDSck.RefreshPanel then
		LDSck.RefreshPanel()
	end
end)

