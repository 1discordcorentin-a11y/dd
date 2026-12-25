-- oink.industries
-- lua source: lua/zph/cl_app_maps.lua
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S

local MAP_SIZE = 768
local mapCache = {}

local function FindMapBounds()
	local limit, step = 16384, 1024
	local bounds = { minX = limit, maxX = -limit, minY = limit, maxY = -limit }
	for x = -limit, limit, step do
		for y = -limit, limit, step do
			local tr = util.TraceLine({
				start = Vector(x, y, 16384), endpos = Vector(x, y, -16384),
				mask = MASK_SOLID_BRUSHONLY,
			})
			if tr.Hit then
				bounds.minX = math.min(bounds.minX, x)
				bounds.maxX = math.max(bounds.maxX, x)
				bounds.minY = math.min(bounds.minY, y)
				bounds.maxY = math.max(bounds.maxY, y)
			end
		end
	end
	if bounds.minX > bounds.maxX then
		bounds.minX, bounds.maxX, bounds.minY, bounds.maxY = -8192, 8192, -8192, 8192
	else
		local padX = math.max(512, (bounds.maxX - bounds.minX) * 0.08)
		local padY = math.max(512, (bounds.maxY - bounds.minY) * 0.08)
		bounds.minX, bounds.maxX = bounds.minX - padX, bounds.maxX + padX
		bounds.minY, bounds.maxY = bounds.minY - padY, bounds.maxY + padY
	end
	return bounds
end

local function BuildMapTexture()
	local name = game.GetMap() or "unknown"
	if mapCache[name] then return mapCache[name] end
	local bounds = FindMapBounds()
	local half = math.max(bounds.maxX - bounds.minX, bounds.maxY - bounds.minY) / 2
	local centerX = (bounds.minX + bounds.maxX) / 2
	local centerY = (bounds.minY + bounds.maxY) / 2
	bounds.minX, bounds.maxX = centerX - half, centerX + half
	bounds.minY, bounds.maxY = centerY - half, centerY + half
	local rtName = "zph_world_map_" .. util.CRC(name)
	local rt = GetRenderTarget(rtName, MAP_SIZE, MAP_SIZE, false)
	local mat = CreateMaterial(rtName .. "_mat", "UnlitGeneric", {
		["$basetexture"] = rtName, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1,
	})
	mat:SetTexture("$basetexture", rt)

	local ply = LocalPlayer()
	local oldLegs = IsValid(ply) and ply.ShouldDisableLegs or nil
	if IsValid(ply) then ply.ShouldDisableLegs = true end
	local pushed = false
	local ok, err = pcall(function()
		render.PushRenderTarget(rt)
		pushed = true
		render.Clear(22, 24, 28, 255, true, true)
		render.SetLightingMode(1)
		render.RenderView({
			x = 0, y = 0, w = MAP_SIZE, h = MAP_SIZE,
			origin = Vector(0, 0, 16384), angles = Angle(90, 0, 0), fov = 90,
			drawhud = false, drawviewmodel = false, dopostprocess = false, drawmonitors = false,
			znear = 16, zfar = 32768, ortho = true,
			ortholeft = -centerY - half, orthoright = -centerY + half,
			orthotop = centerX - half, orthobottom = centerX + half,
		})
		render.SetLightingMode(0)
		render.PopRenderTarget()
		pushed = false
	end)
	if not ok then
		pcall(render.SetLightingMode, 0)
		if pushed then pcall(render.PopRenderTarget) end
		print("[ZPH] Could not render map: " .. tostring(err))
	end
	if IsValid(ply) then ply.ShouldDisableLegs = oldLegs end

	mapCache[name] = { mat = mat, bounds = bounds, ok = ok }
	return mapCache[name]
end

-- Shared with MAC BUCK so its location card can use the same live top-down map.
ZPH.BuildWorldMap = BuildMapTexture

local function PlayerColor(ply)
	local vc = IsValid(ply) and ply:GetPlayerColor() or Vector(0.2, 0.5, 1)
	return Color(math.Clamp(vc.x * 255, 0, 255), math.Clamp(vc.y * 255, 0, 255), math.Clamp(vc.z * 255, 0, 255))
end

ZPH.RegisterApp("maps", {
	name = "Maps", icon = "maps", asset = "zph/apps/ios_maps.png",
	c1 = Color(90, 210, 130), c2 = Color(20, 135, 210),
	build = function(root)
		root.MapZoom = root.MapZoom or 1
		-- як на iPhone: карта на весь екран, а все керування на скляному аркуші внизу
		root:DockPadding(0, 0, 0, 0)
		local mapPanel = vgui.Create("DPanel", root)
		mapPanel:Dock(FILL)
		mapPanel.Paint = function(s, w, h)
			surface.SetDrawColor(32, 34, 38)
			surface.DrawRect(0, 0, w, h)
			local state = root.MapState
			if not state then
				draw.SimpleText("Loading map…", "ZPH.md", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				return
			end
			local b = state.bounds
			local dx = math.max(1, b.maxX - b.minX)
			local dy = math.max(1, b.maxY - b.minY)
			local zoom = math.Clamp(root.MapZoom or 1, 1, 6)
			local centerX, centerY = 0.5, 0.5
			local me = LocalPlayer()
			if IsValid(me) then
				local pos = me:GetPos()
				centerX = (b.maxY - pos.y) / dy
				centerY = (b.maxX - pos.x) / dx
			end
			-- екран вищий за квадратну карту: по висоті видно всю, по ширині лише частину навколо гравця
			local halfY = 0.5 / zoom
			local halfX = halfY * w / h
			if w > h then
				halfX = 0.5 / zoom
				halfY = halfX * h / w
			end
			centerX = math.Clamp(centerX, halfX, 1 - halfX)
			centerY = math.Clamp(centerY, halfY, 1 - halfY)
			root.MapCenterX, root.MapCenterY = centerX, centerY
			root.MapHalfX, root.MapHalfY = halfX, halfY
			if state.mat and not state.mat:IsError() then
				surface.SetMaterial(state.mat)
				surface.SetDrawColor(255, 255, 255)
				surface.DrawTexturedRectUV(0, 0, w, h, centerX - halfX, centerY - halfY, centerX + halfX, centerY + halfY)
			end
			for _, p in ipairs(player.GetAll()) do
				local pos = p:GetPos()
				local mx = (b.maxY - pos.y) / dy
				local my = (b.maxX - pos.x) / dx
				local sx, sy = (mx - centerX) / (halfX * 2) + 0.5, (my - centerY) / (halfY * 2) + 0.5
				if sx >= 0 and sx <= 1 and sy >= 0 and sy <= 1 then
					local me2 = p == LocalPlayer()
					-- синя крапка з білим обідцем, як власне місце на картах
					UI.Circle(sx * w, sy * h, me2 and S(11) or S(7), me2 and color_white or Color(0, 0, 0, 150), 24)
					UI.Circle(sx * w, sy * h, me2 and S(8) or S(5), me2 and Color(0, 122, 255) or PlayerColor(p), 24)
				end
			end
			if root.Waypoint then
				local sx = (root.Waypoint.x - centerX) / (halfX * 2) + 0.5
				local sy = (root.Waypoint.y - centerY) / (halfY * 2) + 0.5
				if sx >= 0 and sx <= 1 and sy >= 0 and sy <= 1 then
					UI.Circle(sx * w, sy * h, S(10), color_white, 24)
					UI.Circle(sx * w, sy * h, S(8), C.red, 24)
				end
			end
		end
		mapPanel.ZPH_NoSwipe = true
		mapPanel.OnMousePressed = function(s)
			local x, y = s:CursorPos()
			local halfX, halfY = root.MapHalfX or 0.5, root.MapHalfY or 0.5
			root.Waypoint = {
				x = math.Clamp((root.MapCenterX or 0.5) + (x / s:GetWide() - 0.5) * halfX * 2, 0, 1),
				y = math.Clamp((root.MapCenterY or 0.5) + (y / s:GetTall() - 0.5) * halfY * 2, 0, 1),
			}
		end
		mapPanel.OnZPHWheel = function(_, direction)
			root.MapZoom = math.Clamp((root.MapZoom or 1) + direction * 0.25, 1, 6)
			return true
		end

		local info = vgui.Create("DPanel", root)
		info:SetZPos(10)
		info:SetSize(math.min(root:GetWide() - S(20), S(420)), S(104))
		info:SetPos(S(10), root:GetTall() - S(136))
		info.Paint = function(s, w, h)
			UI.Glass(0, 0, w, h, S(28))
			local hint = root.Waypoint and "Waypoint set. Tap the map to move it." or "Tap the map to place a waypoint."
			local room = s.VoteBtn and s.VoteBtn:IsVisible() and S(150) or S(40)
			draw.SimpleText(UI.Trunc(game.GetMap(), "ZPH.lg", w - room), "ZPH.lg", S(18), S(16), C.text)
			draw.SimpleText(#player.GetAll() .. " players · " .. math.floor((root.MapZoom or 1) * 100) .. "%", "ZPH.xs", S(18), S(48), C.sub)
			draw.SimpleText(UI.Trunc(hint, "ZPH.xs", w - S(40)), "ZPH.xs", S(18), S(70), hintCol)
		end

		-- обновити й наблизити: скляна колонка праворуч
		local tools = vgui.Create("DPanel", root)
		tools:SetZPos(10)
		tools:SetSize(S(48), S(146))
		tools:SetPos(root:GetWide() - S(62), S(70))
		tools.Paint = function(s, w, h)
			UI.Glass(0, 0, w, h, S(24))
			surface.SetDrawColor(C.line)
			surface.DrawRect(S(8), h / 3, w - S(16), 1)
			surface.DrawRect(S(8), h * 2 / 3, w - S(16), 1)
		end
		local function Tool(i, icon, label, fn)
			local b = vgui.Create("DButton", tools)
			b:SetText("")
			b:SetPos(0, (i - 1) * S(48.6))
			b:SetSize(S(48), S(48))
			b.Paint = function(s, w, h)
				if icon then
					UI.Icon(icon, w / 2, h / 2, S(22), C.text, S(2.5))
				else
					draw.SimpleText(label, "ZPH.lg", w / 2, h / 2, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
			end
			b.DoClick = function()
				UI.Click()
				fn()
			end
		end
		Tool(1, nil, "+", function() root.MapZoom = math.min(6, (root.MapZoom or 1) + 0.5) end)
		Tool(2, nil, "−", function() root.MapZoom = math.max(1, (root.MapZoom or 1) - 0.5) end)
		Tool(3, "refresh", nil, function()
			mapCache[game.GetMap()] = nil
			root:RefreshMap()
		end)

		function root:RefreshMap()
			self.MapState = nil
			timer.Simple(0, function()
				if IsValid(root) then root.MapState = BuildMapTexture() end
			end)
		end
		root:RefreshMap()
	end,
})

