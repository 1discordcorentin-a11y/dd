-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/client/cl_map_plan.lua
local I = LD_Intranet
local faces, bsp
local level, geometry, worker
local cameraCache, projected, projectedCount
local floorColor = Color(39, 58, 64)
local wallLight = Color(78, 120, 126)
local wallDark = Color(49, 81, 91)
local edge = Color(127, 167, 172, 100)

-- Charge les surfaces BSP statiques, avec les brushes moteur en secours.
local function loadFaces()
	if faces then return end
	if not NikNaks and file.Exists("includes/modules/niknaks.lua", "LUA") then pcall(require, "niknaks") end
	local map = NikNaks and NikNaks.CurrentMap
	if map then
		local ok, result = pcall(map.GetFaces, map)
		if ok and istable(result) and next(result) then bsp, faces = true, result end
	end
	faces = faces or game.GetWorld():GetBrushSurfaces() or {}
end

-- Coupe les polygones convexes aux limites verticales du niveau.
local function clip(vertices, height, sign)
	local result = {}
	local last = vertices[#vertices]
	for _, v in ipairs(vertices) do
		local inside, wasInside = sign * (v.z-height) >= 0, sign * (last.z-height) >= 0
		if inside ~= wasInside then
			result[#result + 1] = LerpVector((height-last.z)/(v.z-last.z), last, v)
		end
		if inside then result[#result + 1] = v end
		last = v
	end
	return result
end

-- Conserve les sols et les murs du niveau, en retirant les faces de plafond.
local function addFace(vertices, normal, height)
	if not vertices or #vertices < 3 then return end
	normal = normal or (vertices[2]-vertices[1]):Cross(vertices[3]-vertices[1]):GetNormalized()
	if normal.z < -0.6 or (normal.z > 0.65 and vertices[1].z > height + 40) then return end
	local parts = clip(vertices, height-80, 1)
	if #parts < 3 then return end
	parts = clip(parts, height+116, -1)
	if #parts < 3 then return end
	local x1,y1,x2,y2 = math.huge,math.huge,-math.huge,-math.huge
	for _, pos in ipairs(parts) do
		x1,y1 = math.min(x1,pos.x),math.min(y1,pos.y)
		x2,y2 = math.max(x2,pos.x),math.max(y2,pos.y)
	end
	local color = normal.z > 0.65 and floorColor or (math.abs(normal.x) > 0.6 and wallLight or wallDark)
	geometry[#geometry+1] = {vertices = parts, color = color, x1 = x1, x2 = x2, y1 = y1, y2 = y2}
end

-- Transforme un point du monde en pixels dans la caméra de la tablette.
function I.MapProject(camera, pos)
	if camera.projector then
		local x, y, visible, depth = camera.project(camera.projector, pos)
		if not visible or depth < camera.znear then return end
		return (x-camera.left)*camera.scale, (y-camera.top)*camera.scale, depth
	end
	local delta = pos - camera.origin
	local depth = delta:Dot(camera.forward)
	if depth <= 8 then return end
	local scale = camera.focal / depth
	return camera.w/2 + delta:Dot(camera.right)*scale, camera.h/2 - delta:Dot(camera.up)*scale, depth
end

-- Dessine le même maillage et les mêmes matériaux que la minimap Workshop.
local function drawMinimap(center, angles, distance, w, h, background)
	local dm = DynamicMinimap
	if not dm or not dm.Renderer or not dm.Renderer.DrawToTexture or not dm.Camera
		or not dm.Bake then return nil, "Dynamic 3D Minimap non chargé · rendu de secours" end
	if not dm.Bake.IsReady() then return nil, "Préparation de Dynamic 3D Minimap…" end

	-- Le moteur expose une cible carrée. Recadrer sans étirer conserve la perspective.
	local size = 1024
	local scale = math.max(w,h) / size
	local left, top = (size-w/scale)/2, (size-h/scale)/2
	local ortho = dm.Config.Get("dm_sv_ortho")
	local halfFov = math.rad(dm.Config.Get("dm_sv_camera_fov") or 70)/2
	local fov = math.deg(2*math.atan(math.tan(halfFov)*math.max(w,h)/(ortho and h or w)))
	local topDown = dm.Config.Get("dm_sv_topdown_lock") or dm.Config.Get("dm_sv_worldmap_lock")
	local view = dm.Camera.BuildOrbitView({
		focus = center + Vector(0,0,16), yaw = angles.y, pitch = topDown and 89.9 or angles.p,
		distance = distance, fov = fov, ortho = ortho, w = size, h = size,
	})
	local unclipped = DisableClipping(true)
	local _, material = dm.Renderer.DrawToTexture("ld_intranet_map", size, view, {
		clipZ = dm.Indoor.GetViewClipZ(view),
		zoneFilter = dm.RenderZones and dm.RenderZones.Filter,
		props = true,
		zoneVolumes = true,
		zoneLabels = dm.Config.Get("dm_cl_labels") and {maxDistance = 60000, minPixels = 14, maxPixels = 96} or nil,
		marker = false,
		npcs = false,
		navigation = false,
	})
	DisableClipping(unclipped)
	surface.SetMaterial(material)
	surface.SetDrawColor(color_white)
	surface.DrawTexturedRectUV(0, 0, w, h, left/size, top/size, 1-left/size, 1-top/size)
	return {projector = view.projector, project = dm.Util.Project, znear = view.znear,
		left = left, top = top, scale = scale}
end

-- Prépare la caméra et réutilise les polygones projetés tant que la vue est stable.
function I.DrawMapVolume(center, angles, distance, w, h)
	local minimapCamera, rendererStatus = drawMinimap(center, angles, distance, w, h)
	if minimapCamera then return minimapCamera, false, true end
	local height = math.Round(center.z / 24) * 24
	if height ~= level then
		level, geometry, cameraCache = height, {}, nil
		worker = coroutine.create(function()
			loadFaces()
			local deadline = SysTime() + 0.002
			for _, face in pairs(faces) do
				if bsp then
					local tex = string.lower(face:GetTexture() or "")
					if (face:GetBModel() or 0) == 0 and not face:IsSkyBox() and not face:IsSkyBox3D()
						and not string.StartWith(tex, "tools/") then
						addFace(face:GetVertexs(), face:GetNormal(), height)
					end
				elseif not face:IsNoDraw() and not face:IsSky() then
					addFace(face:GetVertices(), nil, height)
				end
				if SysTime() >= deadline then
					coroutine.yield()
					deadline = SysTime() + 0.002
				end
			end
		end)
	end
	local waiting = worker ~= nil
	if worker then
		local ok = coroutine.resume(worker)
		if not ok and bsp then
			bsp, faces, level = false, game.GetWorld():GetBrushSurfaces() or {}, nil
		end
		if coroutine.status(worker) == "dead" then worker = nil end
	end
	local camera = cameraCache
	if not camera or camera.center ~= center or camera.angles ~= angles or camera.distance ~= distance
		or camera.w ~= w or camera.h ~= h or projectedCount ~= #geometry then
		local forward = angles:Forward()
		camera = {center = Vector(center.x,center.y,center.z), angles = Angle(angles.p,angles.y,0),
			distance = distance, w = w, h = h, forward = forward, right = angles:Right(), up = angles:Up(),
			focal = h*0.94, origin = center + Vector(0,0,40) - forward*distance}
		cameraCache, projected, projectedCount = camera, {}, #geometry
		local reach = distance * math.max(1.65, w/h)
		for _, face in ipairs(geometry) do
			if face.x2 >= center.x-reach and face.x1 <= center.x+reach
				and face.y2 >= center.y-reach and face.y1 <= center.y+reach then
				local poly, total = {}, 0
				local left, right, top, bottom = math.huge,-math.huge,math.huge,-math.huge
				for _, pos in ipairs(face.vertices) do
					local x,y,depth = I.MapProject(camera, pos)
					if not x then break end
					poly[#poly+1] = {x=x,y=y}
					total = total + depth
					left,right,top,bottom = math.min(left,x),math.max(right,x),math.min(top,y),math.max(bottom,y)
				end
				if #poly == #face.vertices and right >= 0 and bottom >= 0 and left <= w and top <= h
					and (right-left)*(bottom-top) > 3 then
					local area, last = 0, poly[#poly]
					for _, p in ipairs(poly) do
						area = area + last.x*p.y - p.x*last.y
						last = p
					end
					if area < 0 then
						for i = 1, math.floor(#poly/2) do
							local j = #poly-i+1
							poly[i], poly[j] = poly[j], poly[i]
						end
					end
					if math.abs(area) > 3 then
						projected[#projected+1] = {poly = poly, color = face.color, depth = total/#poly}
					end
				end
			end
		end
		table.sort(projected, function(a,b) return a.depth > b.depth end)
	end
	draw.NoTexture()
	for _, face in ipairs(projected) do
		surface.SetDrawColor(face.color)
		surface.DrawPoly(face.poly)
		if face.color ~= floorColor then
			surface.SetDrawColor(edge)
			local last = face.poly[#face.poly]
			for _, p in ipairs(face.poly) do
				surface.DrawLine(last.x,last.y,p.x,p.y)
				last = p
			end
		end
	end
	return camera, waiting, #projected > 0, rendererStatus
end

