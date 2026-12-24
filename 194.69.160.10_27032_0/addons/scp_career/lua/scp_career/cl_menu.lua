-- oink.industries
-- lua source: addons/scp_career/lua/scp_career/cl_menu.lua
-- SCPC Career · menu · LockDown UI · dépend ld_ui (LDUI) · .cursor/DESIGN.md
if not LDUI then
	ErrorNoHalt("[scp_career] LDUI manquant — activez l'addon ld_ui.\n")
	return
end

local Cfg = SCPC.Config
local UI = LDUI
local S = function(v) return UI.S(v) end
local C = UI.C

local function EnsureNodeFonts()
	surface.CreateFont("SCPC.Node", {
		font = "Tahoma", size = S(13), weight = 500, extended = true, antialias = true,
	})
	surface.CreateFont("SCPC.NodeB", {
		font = "Tahoma", size = S(13), weight = 800, extended = true, antialias = true,
	})
end

local NODE_R = 30
local MIN_ZOOM, MAX_ZOOM = 0.3, 2.5
local sin, abs, floor, sqrt, atan2, deg = math.sin, math.abs, math.floor, math.sqrt, math.atan2, math.deg
local Lerp, FrameTime = Lerp, FrameTime

local menu
local State = {
	edit = false, tool = "move", zoom = 1, panX = 0, panY = 0,
	animBG = cookie.GetNumber("scpc_animbg", 1) == 1,
}

local function Tree() return State.edit and State.work or SCPC.Tree end
local function Idx() return State.edit and State.widx or SCPC.Idx end
local function IsAdmin() return Cfg.IsAdmin(LocalPlayer()) end

local function Notify(typ, msg)
	notification.AddLegacy(msg, typ, 3)
	surface.PlaySound(typ == NOTIFY_ERROR and "buttons/button10.wav" or "buttons/button14.wav")
end

local function ToWorld(sx, sy) return (sx - State.panX) / State.zoom, (sy - State.panY) / State.zoom end
local function Snap(v) return math.Round(v / Cfg.Snap) * Cfg.Snap end

--[[-------------------------------------------------------------------------
	Caches (aucune allocation par frame)
---------------------------------------------------------------------------]]
local scratch = Color(0, 0, 0)
local function A(c, a)
	scratch.r, scratch.g, scratch.b, scratch.a = c.r, c.g, c.b, a
	return scratch
end
local function RGBA(r, g, b, a)
	scratch.r, scratch.g, scratch.b, scratch.a = r, g, b, a
	return scratch
end

local icons = {}
local function Icon(path)
	local bundled = SCPC.ScienceIcons and SCPC.ScienceIcons[path]
	if bundled then return bundled end
	local m = icons[path]
	if m == nil then
		m = Material(path)
		if m:IsError() then m = false end
		icons[path] = m
	end
	return m
end

--[[-------------------------------------------------------------------------
	Visages jobs : ClientsideModel préchargés 1 / frame (hors Paint).
	Paint = rendu 3D d’origine si prêt, sinon icône — pas de RT (alpha cassé).
---------------------------------------------------------------------------]]
hook.Remove("PostRender", "SCPC_FaceBake")
hook.Remove("Think", "SCPC_FaceLoad")
hook.Remove("PostRender", "SCPC_Patterns")

local pmCache = {}      -- path -> Entity | false
local loadQueue = {}
local loadQueued = {}
local loading = false

--[[ Chemin playermodel DarkRP (index 1-based si table de modeles).
	@param jobKey string
	@param modelIdx number|nil
	@return string|nil ]]
local function JobModelPath(jobKey, modelIdx)
	local job = SCPC.Job(jobKey)
	if not job then return nil end
	local m = job.model
	if istable(m) then
		local i = math.Clamp(floor(tonumber(modelIdx) or 1), 1, math.max(1, #m))
		m = m[i]
	end
	if not isstring(m) or m == "" then return nil end
	return m
end

--[[ Skin + bodygroups par defaut d'un job DarkRP (1re option de chaque groupe nomme).
	@param job table
	@param ent Entity modele charge (pour FindBodygroupByName)
	@return skin:number, bgs:table<number,number> ]]
local function JobDefaultLook(job, ent)
	local skin = 0
	if istable(job.skins) and job.skins[1] ~= nil then
		skin = tonumber(job.skins[1]) or 0
	end
	local bgs = {}
	if not IsValid(ent) or not istable(job.bodygroups) then return skin, bgs end
	for name, opts in pairs(job.bodygroups) do
		if isstring(name) and istable(opts) and opts[1] ~= nil then
			local id = ent:FindBodygroupByName(name)
			if id and id >= 0 then
				bgs[id] = tonumber(opts[1]) or 0
			end
		end
	end
	return skin, bgs
end

--[[ Apparence resolue pour un noeud (override editeur ou defauts job).
	@param n table noeud
	@param ent Entity|nil modele deja charge
	@return path:string|nil, skin:number, bgs:table<number,number> ]]
local function NodeLook(n, ent)
	local path = JobModelPath(n.job, n.modelIdx)
	local job = SCPC.Job(n.job)
	local skin, bgs = 0, {}
	if n.bodygroups ~= nil or n.skin ~= nil then
		skin = tonumber(n.skin) or 0
		if istable(n.bodygroups) then
			for k, v in pairs(n.bodygroups) do
				local id = tonumber(k)
				if id then bgs[id] = tonumber(v) or 0 end
			end
		end
	elseif job then
		skin, bgs = JobDefaultLook(job, ent)
	end
	return path, skin, bgs
end

--[[ Applique skin + bodygroups (reset des autres a 0 pour le cache partage).
	@param ent Entity
	@param skin number
	@param bgs table<number,number> ]]
local function ApplyModelLook(ent, skin, bgs)
	if not IsValid(ent) then return end
	local n = ent:GetNumBodyGroups() or 0
	for i = 0, n - 1 do
		ent:SetBodygroup(i, (bgs and bgs[i]) or 0)
	end
	ent:SetSkin(tonumber(skin) or 0)
end

local function CreateJobModel(path)
	local e = pmCache[path]
	if e == false then return nil end
	if IsValid(e) then return e end

	util.PrecacheModel(path)
	e = ClientsideModel(path, RENDERGROUP_OTHER)
	if not IsValid(e) then
		pmCache[path] = false
		return nil
	end
	e:SetNoDraw(true)
	e:SetIK(false)
	pmCache[path] = e
	return e
end

-- Lecture seule (Paint) : ne crée jamais de modèle → pas de hitch.
local function GetJobModel(path)
	local e = pmCache[path]
	if e == false then return nil end
	if IsValid(e) then return e end
	if e ~= nil then pmCache[path] = nil end
	return nil
end

local function PumpLoadQueue()
	local path = table.remove(loadQueue, 1)
	if not path then
		hook.Remove("Think", "SCPC_FaceLoad")
		loading = false
		return
	end
	loadQueued[path] = nil
	if GetJobModel(path) == nil and pmCache[path] ~= false then
		CreateJobModel(path)
	end
end

local function QueueFace(path)
	if not path or loadQueued[path] then return end
	local e = pmCache[path]
	if e == false or IsValid(e) then return end
	loadQueued[path] = true
	loadQueue[#loadQueue + 1] = path
	if loading then return end
	loading = true
	hook.Add("Think", "SCPC_FaceLoad", PumpLoadQueue)
end

local function PrefetchDeptFaces(deptId)
	local nodes = Idx().byDept[deptId]
	if not nodes then return end
	for i = 1, #nodes do
		local n = nodes[i]
		local path = JobModelPath(n.job, n.modelIdx)
		if path then QueueFace(path) end
		if n.icon then Icon(n.icon) end
	end
end

-- Visage playermodel (pas de stencil). Caméra DEVANT les yeux.
-- Scissor = intersection nœud ∩ canvas (évite le débord hors fenêtre au pan/drag).
-- node: optionnel — applique skin / bodygroups (override ou defauts job).
local function DrawJobFace(panel, path, cx, cy, size, bright, node)
	local ent = GetJobModel(path)
	if not IsValid(ent) then
		QueueFace(path)
		return false
	end

	size = math.max(10, floor(size * 0.92))
	local pw, ph = panel:GetWide(), panel:GetTall()

	if cx + size < 0 or cy + size < 0 or cx - size > pw or cy - size > ph then
		return true
	end

	local wh = size * 2
	local vx, vy = panel:LocalToScreen(cx - size, cy - size)
	local clipL, clipT = panel:LocalToScreen(0, 0)
	local clipR, clipB = clipL + pw, clipT + ph
	local sx1 = math.max(clipL, vx)
	local sy1 = math.max(clipT, vy)
	local sx2 = math.min(clipR, vx + wh)
	local sy2 = math.min(clipB, vy + wh)
	if sx2 <= sx1 or sy2 <= sy1 then return true end

	bright = bright or 1

	if node then
		local _, skin, bgs = NodeLook(node, ent)
		ApplyModelLook(ent, skin, bgs)
	end

	ent:SetPos(vector_origin)
	ent:SetAngles(Angle(0, 0, 0))
	local seq = ent:LookupSequence("idle_all_01")
	if seq < 0 then seq = ent:LookupSequence("idle") end
	if seq >= 0 then
		ent:ResetSequence(seq)
		ent:SetCycle(0.12)
	end
	ent:SetupBones()

	local lookAt = Vector(0, 0, 66)
	local camPos
	local attId = ent:LookupAttachment("eyes")
	if attId and attId > 0 then
		local att = ent:GetAttachment(attId)
		if att then
			lookAt = att.Pos
			camPos = lookAt + att.Ang:Forward() * 28 + att.Ang:Up() * 1.5
		end
	end
	if not camPos then
		local bone = ent:LookupBone("ValveBiped.Bip01_Head1")
		ent:SetAngles(Angle(0, 0, 0))
		ent:SetupBones()
		if bone then
			local bmat = ent:GetBoneMatrix(bone)
			if bmat then lookAt = bmat:GetTranslation() end
		end
		camPos = lookAt + Vector(0, -28, 1.5)
	end

	local ok = pcall(function()
		render.SetScissorRect(sx1, sy1, sx2, sy2, true)
		cam.Start3D(camPos, (lookAt - camPos):Angle(), 20, vx, vy, wh, wh, 5, 200)
			render.SuppressEngineLighting(true)
			render.ResetModelLighting(bright * 0.55, bright * 0.55, bright * 0.55)
			render.SetModelLighting(BOX_FRONT, bright, bright, bright)
			render.SetModelLighting(BOX_TOP, bright * 0.85, bright * 0.85, bright * 0.85)
			render.SetColorModulation(1, 1, 1)
			render.SetBlend(bright)
			ent:DrawModel()
			render.SetBlend(1)
			render.SuppressEngineLighting(false)
		cam.End3D()
		render.SetScissorRect(0, 0, 0, 0, false)
	end)

	render.SetBlend(1)
	render.SetColorModulation(1, 1, 1)
	render.SuppressEngineLighting(false)
	render.SetScissorRect(0, 0, 0, 0, false)

	return ok
end

local widths = {}
local function TextW(font, text)
	local key = font .. text
	local w = widths[key]
	if not w then
		surface.SetFont(font)
		w = surface.GetTextSize(text)
		widths[key] = w
	end
	return w
end

local wrapCache = {}
local function WrapText(font, text, maxW)
	if not text or text == "" then return nil end
	local key = font .. "\0" .. maxW .. "\0" .. text
	local cached = wrapCache[key]
	if cached then return cached end

	surface.SetFont(font)
	local out = {}
	for _, para in ipairs(string.Explode("\n", text)) do
		if para == "" then
			out[#out + 1] = ""
		else
			local line = ""
			for word in string.gmatch(para, "%S+") do
				local trial = line ~= "" and (line .. " " .. word) or word
				if select(1, surface.GetTextSize(trial)) <= maxW then
					line = trial
				else
					if line ~= "" then out[#out + 1] = line end
					if select(1, surface.GetTextSize(word)) <= maxW then
						line = word
					else
						-- mot trop long : coupe caractère par caractère
						local chunk = ""
						for i = 1, #word do
							local ch = string.sub(word, i, i)
							local t2 = chunk .. ch
							if chunk ~= "" and select(1, surface.GetTextSize(t2)) > maxW then
								out[#out + 1] = chunk
								chunk = ch
							else
								chunk = t2
							end
						end
						line = chunk
					end
				end
			end
			if line ~= "" then out[#out + 1] = line end
		end
	end
	wrapCache[key] = out
	return out
end

local function Ellipsis(font, text, maxW)
	if not text or text == "" or TextW(font, text) <= maxW then return text end
	local ell = "…"
	local lo, hi = 1, #text
	while lo < hi do
		local mid = floor((lo + hi + 1) / 2)
		if TextW(font, string.sub(text, 1, mid) .. ell) <= maxW then
			lo = mid
		else
			hi = mid - 1
		end
	end
	return lo > 0 and (string.sub(text, 1, lo) .. ell) or ell
end

local UNIT, BUF = {}, {}
local function Ngon(n, rot)
	local t = {}
	for i = 0, n - 1 do
		local a = math.rad(rot + 360 * i / n)
		t[#t + 1] = { math.cos(a), math.sin(a) }
	end
	return t
end
UNIT.circle   = Ngon(32, 0)
UNIT.hexagon  = Ngon(6, -30)
UNIT.pentagon = Ngon(5, -90)
UNIT.diamond  = Ngon(4, -90)
UNIT.square   = { { -0.88, -0.88 }, { 0.88, -0.88 }, { 0.88, 0.88 }, { -0.88, 0.88 } }
for k, u in pairs(UNIT) do
	local b = {}
	for i = 1, #u do b[i] = { x = 0, y = 0 } end
	BUF[k] = b
end

local function Shape(shape, cx, cy, r, col)
	local u, b = UNIT[shape], BUF[shape]
	if not u then u, b = UNIT.circle, BUF.circle end
	for i = 1, #u do
		local v, p = u[i], b[i]
		p.x, p.y = cx + v[1] * r, cy + v[2] * r
	end
	surface.SetDrawColor(col)
	surface.DrawPoly(b)
end

local SHAPE_LEGEND = {
	{ "circle", "Normal" },
	{ "square", "Soumis à Whitelist" },
	{ "diamond", "Soumis à restriction" },
	{ "pentagon", "Donateur" },
	{ "hexagon", "Staff" },
}

-- Dessine la légende des formes de métiers, indépendante du zoom de l'arbre.
-- @param self Panel
-- @param w number Largeur du panneau
-- @param h number Hauteur du panneau
local function PaintShapeLegend(self, w, h)
	surface.SetDrawColor(C.border)
	surface.DrawRect(0, 0, w, 1)

	if State.dept == "science" and not State.edit then
		draw.SimpleText("X  ·  Superviseur soumis à Whitelist", "LD.Small", w * 0.5, h * 0.5,
			C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return
	end

	local font = "LD.Small"
	local gap, iconW = S(12), S(24)
	local titleW = TextW("LD.Overline", "LÉGENDE")
	local totalW = titleW
	for _, entry in ipairs(SHAPE_LEGEND) do
		totalW = totalW + gap + iconW + TextW(font, entry[2])
	end

	local x, y = (w - totalW) * 0.5, h * 0.5
	draw.SimpleText("LÉGENDE", "LD.Overline", x, y, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	x = x + titleW + gap
	for _, entry in ipairs(SHAPE_LEGEND) do
		draw.NoTexture()
		Shape(entry[1], x + S(9), y, S(8), C.text)
		x = x + iconW
		x = x + draw.SimpleText(entry[2], font, x, y, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) + gap
	end
end

local function Seg(x1, y1, x2, y2, th)
	local dx, dy = x2 - x1, y2 - y1
	surface.DrawTexturedRectRotated((x1 + x2) * 0.5, (y1 + y2) * 0.5, sqrt(dx * dx + dy * dy), th, -deg(atan2(dy, dx)))
end

local tri = { {}, {}, {} }
local function Link(x1, y1, x2, y2, r, col, lit, dashed, z)
	local dx, dy = x2 - x1, y2 - y1
	local len = sqrt(dx * dx + dy * dy)
	if len <= r * 2 then return end
	local ux, uy = dx / len, dy / len
	local ax, ay, bx, by = x1 + ux * r, y1 + uy * r, x2 - ux * r, y2 - uy * r
	local th = lit and 3 or 2

	surface.SetDrawColor(col.r, col.g, col.b, lit and 26 or 12)
	Seg(ax, ay, bx, by, th + 8)
	surface.SetDrawColor(col.r, col.g, col.b, lit and 230 or 140)
	if dashed then
		local L, d = len - r * 2, 0
		while d < L do
			local e = math.min(d + 10, L)
			Seg(ax + ux * d, ay + uy * d, ax + ux * e, ay + uy * e, th)
			d = d + 17
		end
	else
		Seg(ax, ay, bx, by, th)
	end

	local mx, my = (ax + bx) * 0.5, (ay + by) * 0.5
	local s = math.Clamp(9 * z, 5, 12)
	local px, py = -uy * s * 0.55, ux * s * 0.55
	local a, b, c = tri[1], tri[2], tri[3]
	a.x, a.y = mx + ux * s, my + uy * s
	b.x, b.y = mx - ux * s * 0.45 + px, my - uy * s * 0.45 + py
	c.x, c.y = mx - ux * s * 0.45 - px, my - uy * s * 0.45 - py
	if (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x) < 0 then
		b.x, b.y, c.x, c.y = c.x, c.y, b.x, b.y
	end
	surface.DrawPoly(tri)
end

--[[-------------------------------------------------------------------------
	Fonds animés par département (RT tiles)
---------------------------------------------------------------------------]]
local PATDEF = {
	grid = { w = 272, h = 272, a = 14, sx = 14, sy = 14, draw = function(w, h)
		surface.SetDrawColor(255, 255, 255, 255)
		for i = 0, w - 1, 34 do surface.DrawLine(i, 0, i, h) end
		for i = 0, h - 1, 34 do surface.DrawLine(0, i, w, i) end
	end },
	dots = { w = 260, h = 260, a = 22, sx = 10, sy = 7, draw = function(w, h)
		surface.SetDrawColor(255, 255, 255, 255)
		for x = 13, w, 26 do
			for y = 13, h, 26 do surface.DrawRect(x - 1, y - 1, 3, 3) end
		end
	end },
	lines = { w = 220, h = 220, a = 12, sx = 18, sy = 0, draw = function(w, h)
		surface.SetDrawColor(255, 255, 255, 255)
		for i = 0, w + h, 22 do surface.DrawLine(i, 0, i - h, h) end
	end },
	hex = { w = 260, h = 270, a = 14, sx = 8, sy = 5, draw = function(w, h)
		surface.SetDrawColor(255, 255, 255, 255)
		local r, hx, hy, row = 30, 52, 45, 0
		for cy = -hy, h + hy, hy do
			local off = row % 2 == 0 and 0 or hx / 2
			for cx = -hx, w + hx, hx do
				local x = cx + off
				for k = 0, 5 do
					local a1, a2 = math.rad(60 * k + 30), math.rad(60 * k + 90)
					surface.DrawLine(x + r * math.cos(a1), cy + r * math.sin(a1), x + r * math.cos(a2), cy + r * math.sin(a2))
				end
			end
			row = row + 1
		end
	end },
	circuit = { w = 304, h = 304, a = 28, sx = 12, sy = 12, draw = function()
		local step = 38
		for ix = -1, 8 do
			for iy = -1, 8 do
				local x, y = 19 + ix * step, 19 + iy * step
				local i, j = ix % 8, iy % 8
				surface.SetDrawColor(255, 255, 255, 110)
				surface.DrawLine(x, y, x + step, y)
				if (i * 73 + j * 151 + (i * j) % 7 * 37) % 100 > 45 then
					surface.DrawLine(x, y, x, y + step)
				end
				surface.SetDrawColor(255, 255, 255, 255)
				surface.DrawRect(x - 2, y - 2, 4, 4)
			end
		end
	end },
}

local patMat = {}
local patternsReady = false
local patternsPending = false

local function BuildPatterns()
	if patternsReady then return end
	for name, def in pairs(PATDEF) do
		local rt = GetRenderTargetEx("scpc_pat_" .. name, def.w, def.h, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE,
			bit.bor(1, 4, 8, 256, 512), 0, IMAGE_FORMAT_RGBA8888)
		render.PushRenderTarget(rt)
		render.OverrideAlphaWriteEnable(true, true)
		render.Clear(0, 0, 0, 0)
		cam.Start2D()
			draw.NoTexture()
			def.draw(def.w, def.h)
		cam.End2D()
		render.OverrideAlphaWriteEnable(false)
		render.PopRenderTarget()
		if not patMat[name] then
			patMat[name] = CreateMaterial("scpc_pat_" .. name, "UnlitGeneric", {
				["$basetexture"] = rt:GetName(), ["$translucent"] = 1, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1,
			})
		end
	end
	patternsReady = true
	patternsPending = false
end

local function RequestPatterns()
	if patternsReady or patternsPending then return end
	patternsPending = true
	hook.Add("PostRender", "SCPC_Patterns", function()
		hook.Remove("PostRender", "SCPC_Patterns")
		BuildPatterns()
	end)
end

local noise = {}
do
	local seed = 999
	local function rnd()
		seed = (seed * 1103515245 + 12345) % 2147483648
		return seed / 2147483648
	end
	for f = 1, 8 do
		local pts = {}
		for i = 1, 90 do pts[i] = { rnd(), rnd(), 5 + floor(rnd() * 23), 1 + floor(rnd() * 3), 1 + floor(rnd() * 3) } end
		noise[f] = pts
	end
end

local function DrawPattern(name, w, h, col)
	if name == "noise" then
		local phase = State.animBG and RealTime() / 0.4 or 0
		local f = floor(phase)
		local frac = phase - f
		for pass = 0, 1 do
			local pts, k = noise[(f + pass) % 8 + 1], pass == 0 and 1 - frac or frac
			for i = 1, 90 do
				local p = pts[i]
				surface.SetDrawColor(col.r, col.g, col.b, p[3] * k)
				surface.DrawRect(p[1] * w, p[2] * h, p[4], p[5])
			end
		end
		return
	end
	local def, mat = PATDEF[name], patMat[name]
	if not def or not mat then return end
	local t = State.animBG and RealTime() or 0
	local ox, oy = floor(t * def.sx % def.w), floor(t * def.sy % def.h)
	surface.SetMaterial(mat)
	surface.SetDrawColor(col.r, col.g, col.b, def.a)
	for x = ox - def.w, w, def.w do
		for y = oy - def.h, h, def.h do surface.DrawTexturedRect(x, y, def.w, def.h) end
	end
end

--[[-------------------------------------------------------------------------
	États et rendu des jobs
---------------------------------------------------------------------------]]
-- Description d'un nœud (table), avec repli sur le métier DarkRP. Retourne une chaîne.
local function NodeDescription(n)
	local desc = isstring(n.desc) and string.Trim(n.desc) or ""
	if desc ~= "" then return desc end

	local job = SCPC.Job(n.job)
	return job and isstring(job.description) and string.Trim(job.description) or ""
end

local function NodeState(n, idx)
	if State.edit then return "edit" end
	local me = SCPC.Me
	local job = State.curJob
	if job and (n.job == job.command or n.job == job.name) then return "active" end
	if SCPC.BypassUnlocks(LocalPlayer()) or SCPC.IsUnlocked(n, me.unl) then return "unlocked" end
	if not SCPC.RequirementsMet(n, me.unl, idx) then return "locked" end
	if (me.pts[n.dept] or 0) + me.free < n.cost then return "short" end
	return "available"
end

local STYLE = {
	locked    = { fill = 28,  mul = 0.28, bw = 2 },
	short     = { fill = 28,  mul = 0.45, bw = 2 },
	available = { fill = 85,  mul = 0.80, bw = 2 },
	unlocked  = { fill = 180, mul = 1.00, bw = 3 },
	active    = { fill = 235, mul = 1.00, bw = 4 },
	edit      = { fill = 85,  mul = 0.90, bw = 2 },
}

local STATE_TEXT = {
	locked    = "Verrouillé",
	short     = "Points insuffisants",
	available = "Disponible  —  clic pour débloquer",
	unlocked  = "Débloqué  —  clic pour rejoindre",
	active    = "Job actuel",
	edit      = "Mode édition",
}

local function DrawNode(n, sx, sy, st, col, hov, r)
	draw.NoTexture()
	local t = RealTime()
	if st == "unlocked" then
		local p1, p2 = abs(sin(t * 1.8)), abs(sin(t * 1.8 + 1.2))
		Shape("circle", sx, sy, r + 10 + p1 * 7, A(col, 28 * p1))
		Shape("circle", sx, sy, r + 5 + p2 * 4, A(col, 40 * p2))
	elseif st == "active" then
		Shape("circle", sx, sy, r + 16, A(col, 24))
		Shape("circle", sx, sy, r + 6 + abs(sin(t * 2.2)) * 6, A(col, 28))
	elseif st == "available" then
		Shape("circle", sx, sy, r + 5 + abs(sin(t * 2.4)) * 3, A(col, 22))
	end
	if hov then Shape("circle", sx, sy, r + 10, A(col, 22)) end
	if State.sel == n or State.link == n then Shape("circle", sx, sy, r + 10, A(C.staffAccent, 90)) end

	local sty = STYLE[st]
	Shape(n.shape, sx, sy, r, RGBA(col.r * sty.mul, col.g * sty.mul, col.b * sty.mul, 230))
	Shape(n.shape, sx, sy, r - sty.bw, State.bg)
	Shape(n.shape, sx, sy, r - sty.bw, A(col, sty.fill))

	local dimmed = st == "locked" or st == "short"
	local faceOk = false
	local mdl = n.dept ~= "science" and JobModelPath(n.job, n.modelIdx)
	if mdl and IsValid(menu) and IsValid(menu.canvas) then
		faceOk = DrawJobFace(menu.canvas, mdl, sx, sy, floor(r * 0.88), dimmed and 0.32 or 1, n)
	end
	if not faceOk then
		local mat = Icon(n.icon)
		if mat then
			local is = floor(r * 0.45)
			surface.SetMaterial(mat)
			surface.SetDrawColor(255, 255, 255, dimmed and 50 or 220)
			surface.DrawTexturedRect(sx - is, sy - is, is * 2, is * 2)
			draw.NoTexture()
		end
	end

	if n.cost > 0 and st ~= "unlocked" and st ~= "active" then
		local br = math.max(S(9), floor(r * 0.28))
		local bx, by = sx + r * 0.7, sy - r * 0.7
		local me = SCPC.Me
		local canAfford = ((me.pts[n.dept] or 0) + (me.free or 0)) >= n.cost
		local costCol = canAfford and C.ok or C.err
		if st == "edit" then costCol = C.staffAccent end
		Shape("circle", bx, by, br, A(col, 200))
		Shape("circle", bx, by, br - 1.5, C.void)
		draw.SimpleText(n.cost, "LD.Body", bx, by, costCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	local font = (st == "unlocked" or st == "active") and "SCPC.NodeB" or "SCPC.Node"
	local text = SCPC.NodeLabel(n)
	local lw, ly = TextW(font, text), sy + r + 7
	surface.SetDrawColor(14, 14, 14, dimmed and 120 or 180)
	surface.DrawRect(sx - lw * 0.5 - 4, ly - 1, lw + 8, 17)
	draw.SimpleText(text, font, sx, ly, A(col, dimmed and 110 or 255), TEXT_ALIGN_CENTER)
end

local function ParentNames(n, idx)
	local names = {}
	for _, pid in ipairs(n.parents) do
		local p = idx.byId[pid]
		if p then names[#names + 1] = SCPC.NodeLabel(p) end
	end
	return table.concat(names, n.all and " ET " or " OU ")
end

--[[-------------------------------------------------------------------------
	Départements / vue
---------------------------------------------------------------------------]]
local function IsScpDept(id)
	return id == "scp" or (id and string.find(string.lower(id), "scp", 1, true))
end

local function ApplyColors()
	local col = Idx().color[State.dept] or C.dim
	State.col = col
	if IsScpDept(State.dept) then
		State.bg = Color(C.scpBg.r, C.scpBg.g, C.scpBg.b)
		State.isScp = true
	else
		State.bg = Color(floor(col.r * 0.08 + 10), floor(col.g * 0.08 + 10), floor(col.b * 0.08 + 10))
		State.isScp = false
	end
end

local function FitView()
	if not IsValid(menu) then return end
	local cw, ch = menu.canvas:GetWide(), menu.canvas:GetTall()
	local nodes = Idx().byDept[State.dept]
	if not nodes or #nodes == 0 then
		State.zoom, State.panX, State.panY = 1, cw * 0.5, ch * 0.3
		return
	end
	local minX, maxX, minY, maxY = math.huge, -math.huge, math.huge, -math.huge
	for _, n in ipairs(nodes) do
		minX, maxX = math.min(minX, n.x), math.max(maxX, n.x)
		minY, maxY = math.min(minY, n.y), math.max(maxY, n.y)
	end
	State.zoom = math.Clamp(math.min(cw / (maxX - minX + 220), ch / (maxY - minY + 200), 1), MIN_ZOOM, 1)
	State.panX = cw * 0.5 - (minX + maxX) * 0.5 * State.zoom
	State.panY = ch * 0.5 - (minY + maxY) * 0.5 * State.zoom
end

local RefreshScience

local function IsRetiredScienceNode(node)
	return node.dept == "science" and (node.job == "chercheur" or node.job == "cexp")
end

local function SelectDept(id)
	State.dept, State.sel = id, nil
	ApplyColors()
	State.needFit = true
	if id ~= "science" then PrefetchDeptFaces(id) end
	RefreshScience()
	if IsValid(menu) and menu._levelBar then
		menu._levelBar._fill = State.col
		if IsValid(menu._levelBadge) then menu._levelBadge._accent = State.col end
	end
end

local RefreshSidebar, RefreshHeader, RefreshToolbar, EditNode

local function Reindex()
	State.widx = SCPC.BuildIndex(State.work)
	ApplyColors()
	RefreshSidebar()
end

--[[-------------------------------------------------------------------------
	Popups joueur
---------------------------------------------------------------------------]]
local function Popup(title, col, bodyLines, okText, onOk)
	if not IsValid(menu) then return end
	local lines = bodyLines or {}
	local body = table.concat(lines, "\n")
	local scrim = UI.Confirm(menu, title, body, onOk, nil, okText)
	scrim:Dock(NODOCK)
	scrim:SetPos(0, 0)
	scrim:SetSize(menu:GetSize())
	scrim:MoveToFront()
	scrim.Think = function(self)
		local w, h = self:GetParent():GetSize()
		if self:GetWide() ~= w or self:GetTall() ~= h then self:SetSize(w, h) end
	end
end

local function ConfirmBuy(n, col)
	local me = SCPC.Me
	local dpts = me.pts[n.dept] or 0
	local fromDept = math.min(dpts, n.cost)
	local lines = {
		SCPC.NodeLabel(n),
		"",
		"Coût : " .. n.cost .. " pt(s)  →  solde : " .. (dpts - fromDept) .. " pt(s)"
			.. (n.cost > fromDept and ("  (+" .. (n.cost - fromDept) .. " libres)") or ""),
		"Action irréversible (remboursement admin uniquement).",
	}
	Popup("Débloquer ce rôle ?", col, lines, "CONFIRMER", function()
		SCPC.Send(1)
		net.WriteUInt(n.id, 16)
		net.SendToServer()
	end)
end

local function ConfirmJob(n)
	local job = SCPC.Job(n.job)
	if not job then return Notify(NOTIFY_ERROR, "Job DarkRP introuvable : " .. n.job) end
	Popup("Rejoindre ce rôle ?", nil, { SCPC.NodeLabel(n), "", "→  " .. job.name }, "REJOINDRE", function()
		if LD_Hub and LD_Hub.JoinJob then
			LD_Hub.JoinJob(job)
			return
		end
		RunConsoleCommand("darkrp", (job.vote and "vote" or "") .. job.command)
		SCPC.CloseMenu()
	end)
end

local function NodeClick(n)
	local st = NodeState(n, Idx())
	local col = Idx().ncolor[n.id]
	if st == "active" then
		Notify(NOTIFY_HINT, "Vous exercez déjà ce rôle.")
	elseif st == "unlocked" then
		ConfirmJob(n)
	elseif st == "available" then
		ConfirmBuy(n, col)
	elseif st == "short" then
		local me = SCPC.Me
		Notify(NOTIFY_ERROR, "Points insuffisants : " .. ((me.pts[n.dept] or 0) + me.free) .. " / " .. n.cost)
	else
		Notify(NOTIFY_ERROR, "Prérequis : " .. ParentNames(n, Idx()))
	end
end

--[[-------------------------------------------------------------------------
	Éditeur : dialogues (Derma utilitaires, chrome glass)
---------------------------------------------------------------------------]]
local SHAPE_NAMES = { circle = "Cercle", square = "Carré", diamond = "Losange", hexagon = "Hexagone", pentagon = "Pentagone" }
local PATTERN_NAMES = { grid = "Grille", dots = "Points", lines = "Lignes", hex = "Hexagones", circuit = "Circuit", noise = "Bruit" }

local function Dialog(title, w, h)
	local f = vgui.Create("DFrame")
	f:SetSize(S(w), S(h))
	f:Center()
	f:SetTitle("")
	f:MakePopup()
	f:ShowCloseButton(false)
	f:DockPadding(S(12), S(40), S(12), S(12))
	f.Paint = function(self, ww, hh)
		UI.PaintBlur(self, 1)
		draw.RoundedBox(S(8), 0, 0, ww, hh, C.card)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, ww, hh, 1)
		surface.SetDrawColor(C.staffAccent)
		surface.DrawRect(0, 0, ww, S(3))
		draw.SimpleText(title, "LD.Subhead", S(14), S(14), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
	local close = UI.CloseButton(f, function() f:Close() end)
	close:SetPos(f:GetWide() - S(40), S(8))
	close:SetSize(S(28), S(28))
	f.PerformLayout = function(self, ww)
		if IsValid(close) then close:SetPos(ww - S(40), S(8)) end
	end
	return f
end

local function Label(parent, text)
	local l = parent:Add("DLabel")
	l:Dock(TOP)
	l:DockMargin(0, S(8), 0, S(2))
	l:SetText(text)
	l:SetFont("LD.Caption")
	l:SetTextColor(C.muted)
	return l
end

local function IconPicker(cb)
	local f = Dialog("Choisir une icône", 460, 440)
	local b = f:Add("DIconBrowser")
	b:Dock(FILL)
	b.OnChange = function(s)
		cb(s:GetSelectedIcon())
		f:Close()
	end
end

local function ColorPicker(title, start, cb)
	local f = Dialog(title, 300, 300)
	local mixer = f:Add("DColorMixer")
	mixer:Dock(FILL)
	mixer:SetAlphaBar(false)
	mixer:SetPalette(false)
	mixer:SetColor(Color(start[1], start[2], start[3]))
	local ok = UI.Button(f, "APPLIQUER", "staff", function()
		local c = mixer:GetColor()
		cb({ c.r, c.g, c.b })
		f:Close()
	end)
	ok:Dock(BOTTOM)
	ok:DockMargin(0, S(8), 0, 0)
	ok:SetTall(S(32))
end

function EditNode(n)
	local f = Dialog("Modifier : " .. SCPC.NodeLabel(n), 420,
		math.min(780, math.floor((ScrH() - 40) / (ScrH() / 1080))))

	local ok = UI.Button(f, "APPLIQUER", "staff", function() end)
	ok:Dock(BOTTOM)
	ok:DockMargin(0, S(8), 0, 0)
	ok:SetTall(S(32))

	local scroll = f:Add("DScrollPanel")
	scroll:Dock(FILL)
	UI.StyleScroll(scroll)
	local canvas = scroll:GetCanvas()

	Label(canvas, "Job DarkRP")
	local combo = canvas:Add("DComboBox")
	combo:Dock(TOP)
	combo:SetTall(S(28))
	for _, j in ipairs(RPExtraTeams or {}) do
		combo:AddChoice(j.name .. "  (" .. j.command .. ")", j.command, j.command == n.job or j.name == n.job)
	end

	local divisionPicker
	if n.dept == "science" then
		Label(canvas, "Division scientifique")
		divisionPicker = canvas:Add("DComboBox")
		divisionPicker:Dock(TOP)
		divisionPicker:SetTall(S(28))
		divisionPicker:AddChoice("Automatique", "auto", not n.scienceDivision)
		divisionPicker:AddChoice("Postes communs", "common", n.scienceDivision == "common")
		for _, division in ipairs(SCPC.ScienceDivisions) do
			divisionPicker:AddChoice(division.name, division.id, n.scienceDivision == division.id)
		end
	end

	Label(canvas, "Nom affiché (vide = nom du job)")
	local label = canvas:Add("DTextEntry")
	label:Dock(TOP)
	label:SetTall(S(28))
	label:SetValue(n.label or "")

	Label(canvas, "Description (infobulle)")
	local desc = canvas:Add("DTextEntry")
	desc:Dock(TOP)
	desc:SetTall(S(56))
	desc:SetMultiline(true)
	desc:SetValue(n.desc or "")

	Label(canvas, "Coût en points")
	local cost = canvas:Add("DNumberWang")
	cost:Dock(TOP)
	cost:SetTall(S(28))
	cost:SetMinMax(0, 999)
	cost:SetValue(n.cost)

	Label(canvas, "Icône")
	local row = canvas:Add("Panel")
	row:Dock(TOP)
	row:SetTall(S(28))
	local icon = row:Add("DTextEntry")
	icon:Dock(FILL)
	icon:SetValue(n.icon)
	local pick = UI.Button(row, "CHOISIR", "ghost", function() IconPicker(function(p) icon:SetValue(p) end) end)
	pick:Dock(RIGHT)
	pick:SetWide(S(80))
	pick:DockMargin(S(6), 0, 0, 0)

	Label(canvas, "Forme  ·  Style des liens entrants")
	local row2 = canvas:Add("Panel")
	row2:Dock(TOP)
	row2:SetTall(S(28))
	local shape = row2:Add("DComboBox")
	shape:Dock(LEFT)
	shape:SetWide(S(185))
	for _, s in ipairs(SCPC.Shapes) do shape:AddChoice(SHAPE_NAMES[s], s, s == n.shape) end
	local line = row2:Add("DComboBox")
	line:Dock(FILL)
	line:DockMargin(S(6), 0, 0, 0)
	line:AddChoice("Trait plein", "solid", n.line ~= "dashed")
	line:AddChoice("Pointillés", "dashed", n.line == "dashed")

	Label(canvas, "Couleur")
	local color = n.color and table.Copy(n.color) or nil
	local row3 = canvas:Add("Panel")
	row3:Dock(TOP)
	row3:SetTall(S(28))
	local colorBtn = row3:Add("DButton")
	colorBtn:Dock(FILL)
	colorBtn:SetText("")
	colorBtn.Paint = function(_, w, h)
		local c = color and Color(color[1], color[2], color[3]) or Idx().color[n.dept] or C.dim
		draw.RoundedBox(S(4), 0, 0, w, h, c)
		draw.SimpleText(color and "Couleur personnalisée" or "Couleur du département", "LD.Caption", w * 0.5, h * 0.5, C.void, 1, 1)
	end
	colorBtn.DoClick = function()
		local c = color or Idx().dept[n.dept].color
		ColorPicker("Couleur du job", c, function(nc) color = nc end)
	end
	local reset = UI.Button(row3, "DÉFAUT", "ghost", function() color = nil end)
	reset:Dock(RIGHT)
	reset:SetWide(S(80))
	reset:DockMargin(S(6), 0, 0, 0)

	--[[ Apparence playermodel (apercu arbre) ]]
	local look = {
		modelIdx = tonumber(n.modelIdx) or 1,
		skin = tonumber(n.skin),
		bgs = {},
		custom = n.bodygroups ~= nil or n.skin ~= nil or n.modelIdx ~= nil,
	}
	if istable(n.bodygroups) then
		for k, v in pairs(n.bodygroups) do
			local id = tonumber(k)
			if id then look.bgs[id] = tonumber(v) or 0 end
		end
	end

	Label(canvas, "Apparence playermodel (aperçu)")
	local mdlWrap = canvas:Add("Panel")
	mdlWrap:Dock(TOP)
	mdlWrap:SetTall(S(150))
	mdlWrap:DockMargin(0, 0, 0, S(4))
	mdlWrap.Paint = function(_, w, h)
		draw.RoundedBox(S(4), 0, 0, w, h, C.inset)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
	end
	local mdlPanel = mdlWrap:Add("DModelPanel")
	mdlPanel:Dock(FILL)
	mdlPanel:DockMargin(S(2), S(2), S(2), S(2))
	mdlPanel:SetFOV(22)
	mdlPanel:SetAnimated(false)
	mdlPanel.LayoutEntity = function(self, ent)
		if not IsValid(ent) then return end
		ent:SetAngles(Angle(0, 0, 0))
		local seq = ent:LookupSequence("idle_all_01")
		if seq < 0 then seq = ent:LookupSequence("idle") end
		if seq >= 0 then
			ent:ResetSequence(seq)
			ent:SetCycle(0.12)
		end
		local lookAt = Vector(0, 0, 66)
		local camPos
		local attId = ent:LookupAttachment("eyes")
		if attId and attId > 0 then
			local att = ent:GetAttachment(attId)
			if att then
				lookAt = att.Pos
				camPos = lookAt + att.Ang:Forward() * 28 + att.Ang:Up() * 1.5
			end
		end
		if not camPos then
			local bone = ent:LookupBone("ValveBiped.Bip01_Head1")
			if bone then
				local bmat = ent:GetBoneMatrix(bone)
				if bmat then lookAt = bmat:GetTranslation() end
			end
			camPos = lookAt + Vector(0, -28, 1.5)
		end
		self:SetCamPos(camPos)
		self:SetLookAt(lookAt)
	end

	local modelRow = canvas:Add("Panel")
	modelRow:Dock(TOP)
	modelRow:SetTall(S(28))
	modelRow:DockMargin(0, 0, 0, S(2))
	local modelCombo = modelRow:Add("DComboBox")
	modelCombo:Dock(FILL)

	local skinRow = canvas:Add("Panel")
	skinRow:Dock(TOP)
	skinRow:SetTall(S(28))
	skinRow:DockMargin(0, 0, 0, S(2))
	local skinLbl = skinRow:Add("DLabel")
	skinLbl:Dock(LEFT)
	skinLbl:SetWide(S(120))
	skinLbl:SetText("Skin")
	skinLbl:SetFont("LD.Caption")
	skinLbl:SetTextColor(C.muted)
	local skinWang = skinRow:Add("DNumberWang")
	skinWang:Dock(FILL)
	skinWang:SetMinMax(0, 32)

	local bgHost = canvas:Add("Panel")
	bgHost:Dock(TOP)
	bgHost:SetTall(0)

	local lookBtns = canvas:Add("Panel")
	lookBtns:Dock(TOP)
	lookBtns:SetTall(S(28))
	lookBtns:DockMargin(0, S(4), 0, S(4))

	local bgWangs = {}
	local lookBusy = false -- evite AddChoice/SetValue -> OnSelect/OnValueChanged -> recursion

	local function collectBgs()
		local out = {}
		for id, w in pairs(bgWangs) do
			if IsValid(w) then out[id] = floor(tonumber(w:GetValue()) or 0) end
		end
		return out
	end

	local function syncPreview()
		if lookBusy then return end
		local _, cmd = combo:GetSelected()
		cmd = cmd or n.job
		local path = JobModelPath(cmd, look.modelIdx)
		if not path then
			mdlPanel:SetModel("")
			return
		end
		if mdlPanel:GetModel() ~= path then
			util.PrecacheModel(path)
			mdlPanel:SetModel(path)
		end
		local ent = mdlPanel.Entity
		if not IsValid(ent) then return end
		local skin = look.skin
		local bgs = look.bgs
		if not look.custom then
			local job = SCPC.Job(cmd)
			if job then skin, bgs = JobDefaultLook(job, ent) end
		end
		ApplyModelLook(ent, skin or 0, bgs or {})
	end

	local function rebuildBodygroups(ent, seedBgs)
		bgHost:Clear()
		bgWangs = {}
		if not IsValid(ent) then
			bgHost:SetTall(0)
			return
		end
		local num = ent:GetNumBodyGroups() or 0
		local rows = 0
		for i = 0, num - 1 do
			local count = ent:GetBodygroupCount(i) or 0
			if count <= 1 then continue end
			local name = ent:GetBodygroupName(i) or ("bg" .. i)
			local r = bgHost:Add("Panel")
			r:Dock(TOP)
			r:SetTall(S(26))
			r:DockMargin(0, 0, 0, S(2))
			local lb = r:Add("DLabel")
			lb:Dock(LEFT)
			lb:SetWide(S(160))
			lb:SetText(name)
			lb:SetFont("LD.Caption")
			lb:SetTextColor(C.muted)
			lb:SetTooltip("Bodygroup #" .. i)
			local wang = r:Add("DNumberWang")
			wang:Dock(FILL)
			wang:SetMinMax(0, math.max(0, count - 1))
			wang:SetValue(seedBgs[i] or ent:GetBodygroup(i) or 0)
			wang.OnValueChanged = function(_, val)
				if lookBusy then return end
				look.custom = true
				look.bgs[i] = floor(tonumber(val) or 0)
				syncPreview()
			end
			bgWangs[i] = wang
			rows = rows + 1
		end
		bgHost:SetTall(rows * S(28))
	end

	local function loadLookFromJob(forceDefault)
		if lookBusy then return end
		lookBusy = true

		local _, cmd = combo:GetSelected()
		cmd = cmd or n.job
		local job = SCPC.Job(cmd)
		local path = JobModelPath(cmd, look.modelIdx)
		modelCombo:Clear()
		if job and istable(job.model) then
			for i, p in ipairs(job.model) do
				modelCombo:AddChoice(string.GetFileFromFilename(p) .. "  [" .. i .. "]", i, i == look.modelIdx)
			end
			modelRow:SetVisible(#job.model > 1)
			modelRow:SetTall(#job.model > 1 and S(28) or 0)
		elseif path then
			modelCombo:AddChoice(string.GetFileFromFilename(path), 1, true)
			modelRow:SetVisible(false)
			modelRow:SetTall(0)
		else
			modelRow:SetVisible(false)
			modelRow:SetTall(0)
		end

		if path then
			util.PrecacheModel(path)
			mdlPanel:SetModel(path)
		else
			mdlPanel:SetModel("")
		end
		local ent = mdlPanel.Entity
		local skin, bgs = 0, {}
		if forceDefault or not look.custom then
			look.custom = false
			if job and IsValid(ent) then
				skin, bgs = JobDefaultLook(job, ent)
			end
			look.skin, look.bgs = skin, bgs
		else
			skin, bgs = look.skin or 0, look.bgs
			if job and IsValid(ent) and (not next(bgs)) and n.bodygroups == nil then
				skin, bgs = JobDefaultLook(job, ent)
				look.skin, look.bgs = skin, bgs
			end
		end
		local maxSkin = IsValid(ent) and math.max(0, (ent:SkinCount() or 1) - 1) or 32
		skinWang:SetMinMax(0, maxSkin)
		skinWang:SetValue(skin or 0)
		rebuildBodygroups(ent, bgs or {})
		ApplyModelLook(ent, skin or 0, bgs or {})
		lookBusy = false
	end

	skinWang.OnValueChanged = function(_, val)
		if lookBusy then return end
		look.custom = true
		look.skin = floor(tonumber(val) or 0)
		syncPreview()
	end
	modelCombo.OnSelect = function(_, _, _, idx)
		if lookBusy then return end
		look.modelIdx = tonumber(idx) or 1
		look.custom = true
		look.bgs = {}
		loadLookFromJob(true)
	end

	local btnDefault = UI.Button(lookBtns, "DÉFAUTS JOB", "ghost", function()
		look.custom = false
		look.modelIdx = 1
		loadLookFromJob(true)
	end)
	btnDefault:Dock(LEFT)
	btnDefault:SetWide(S(120))
	local btnHint = lookBtns:Add("DLabel")
	btnHint:Dock(FILL)
	btnHint:DockMargin(S(8), 0, 0, 0)
	btnHint:SetText("Ajuste skin / bodygroups pour le visage dans l'arbre.")
	btnHint:SetFont("LD.Caption")
	btnHint:SetTextColor(C.dim)

	combo.OnSelect = function()
		look.custom = false
		look.modelIdx = 1
		look.bgs = {}
		look.skin = nil
		loadLookFromJob(true)
	end
	timer.Simple(0, function()
		if IsValid(f) then loadLookFromJob(false) end
	end)

	local all = canvas:Add("DCheckBoxLabel")
	all:Dock(TOP)
	all:DockMargin(0, S(10), 0, 0)
	all:SetText("Exiger TOUS les prérequis (sinon un seul suffit)")
	all:SetTextColor(C.text)
	all:SetValue(n.all)

	Label(canvas, "Prérequis (jobs d'avant)")
	local isParent, checks = {}, {}
	for _, pid in ipairs(n.parents) do isParent[pid] = true end
	for _, o in ipairs(State.widx.byDept[n.dept] or {}) do
		if o ~= n then
			local cb = canvas:Add("DCheckBoxLabel")
			cb:Dock(TOP)
			cb:DockMargin(0, 0, 0, S(4))
			cb:SetText(SCPC.NodeLabel(o))
			cb:SetTextColor(C.text)
			cb:SetValue(isParent[o.id] == true)
			checks[o.id] = cb
		end
	end

	ok.DoClick = function()
		local _, cmd = combo:GetSelected()
		local _, shp = shape:GetSelected()
		local _, ln = line:GetSelected()
		n.job = cmd or n.job
		if IsValid(divisionPicker) then
			local _, division = divisionPicker:GetSelected()
			n.scienceDivision = SCPC.ScienceDivisionById[division] and division or nil
		end
		n.label = label:GetValue()
		n.desc = desc:GetValue()
		n.cost = math.Clamp(floor(tonumber(cost:GetValue()) or 0), 0, 999)
		n.icon = icon:GetValue()
		n.shape = shp or n.shape
		n.line = ln or n.line
		n.color = color
		n.all = all:GetChecked()
		n.parents = {}
		for id, cb in pairs(checks) do
			if cb:GetChecked() then n.parents[#n.parents + 1] = id end
		end
		if look.custom then
			n.modelIdx = look.modelIdx
			n.skin = floor(tonumber(skinWang:GetValue()) or look.skin or 0)
			n.bodygroups = collectBgs()
			if n.modelIdx == 1 then n.modelIdx = nil end
		else
			n.modelIdx, n.skin, n.bodygroups = nil, nil, nil
		end
		if n.dept ~= "science" then
			local path = JobModelPath(n.job, n.modelIdx)
			if path then QueueFace(path) end
		end
		Reindex()
		f:Close()
	end
end

local function RemoveNode(n)
	local nodes = State.work.nodes
	for i = #nodes, 1, -1 do
		if nodes[i] == n then table.remove(nodes, i) end
	end
	for _, o in ipairs(nodes) do table.RemoveByValue(o.parents, n.id) end
	if State.sel == n then State.sel = nil end
	Reindex()
end

local function AddNode(cmd, wx, wy, parents, openEditor)
	local w = State.work
	local n = { id = w.nextId, dept = State.dept, job = cmd, label = "", desc = "", x = Snap(wx), y = Snap(wy), cost = 1,
		parents = parents or {}, all = true, icon = "icon16/user.png", shape = "circle", line = "solid" }
	w.nodes[#w.nodes + 1] = n
	w.nextId = w.nextId + 1
	Reindex()
	if openEditor then EditNode(n) end
end

local function IsAncestor(a, b, seen)
	seen = seen or {}
	if seen[b.id] then return false end
	seen[b.id] = true
	for _, pid in ipairs(b.parents) do
		if pid == a.id then return true end
		local p = State.widx.byId[pid]
		if p and IsAncestor(a, p, seen) then return true end
	end
	return false
end

local function Connect(a, b, mode)
	if a == b then return end
	if mode ~= "add" and (table.RemoveByValue(b.parents, a.id) or table.RemoveByValue(a.parents, b.id)) then
		return Reindex()
	end
	if mode == "remove" then return Notify(NOTIFY_ERROR, "Ces deux jobs ne sont pas reliés.") end
	if table.HasValue(b.parents, a.id) then return Notify(NOTIFY_HINT, "Lien déjà existant.") end
	if IsAncestor(b, a) then return Notify(NOTIFY_ERROR, "Lien impossible : cela créerait une boucle.") end
	b.parents[#b.parents + 1] = a.id
	Reindex()
end

-- Menu de choix de job DarkRP : jobs hors arbre en premier, puis par categorie.
-- parent: Panel (DermaMenu / sous-menu) | onPick: fun(command: string)
local function JobMenu(parent, onPick)
	local free, byCat = {}, {}
	for _, j in ipairs(RPExtraTeams or {}) do
		local used = SCPC.NodesForJob(j, State.widx)
		if not used then free[#free + 1] = j end
		local cat = j.category or "Autres"
		local list = byCat[cat]
		if not list then list = {} byCat[cat] = list end
		list[#list + 1] = { j = j, used = used }
	end

	if #free > 0 then
		local fm = parent:AddSubMenu("Non placés (" .. #free .. ")")
		for _, j in ipairs(free) do
			fm:AddOption(j.name, function() onPick(j.command) end)
		end
		parent:AddSpacer()
	end

	local cats = {}
	for cat in pairs(byCat) do cats[#cats + 1] = cat end
	table.sort(cats)
	for _, cat in ipairs(cats) do
		local cm = parent:AddSubMenu(cat)
		for _, e in ipairs(byCat[cat]) do
			local j, used = e.j, e.used
			cm:AddOption(j.name .. (used and "  (déjà dans l'arbre)" or ""), function() onPick(j.command) end)
		end
	end
end

local function AddMenu(wx, wy, openEditor)
	local m = DermaMenu()
	JobMenu(m:AddSubMenu("Ajouter un job ici"), function(cmd) AddNode(cmd, wx, wy, nil, openEditor) end)
	m:Open()
end

local function ShapeMenu(n)
	local m = DermaMenu()
	for _, s in ipairs(SCPC.Shapes) do
		m:AddOption(SHAPE_NAMES[s], function() n.shape = s end)
	end
	m:Open()
end

local function ConfirmRemove(n)
	if not IsValid(menu) then return end
	UI.Confirm(menu, "Supprimer « " .. SCPC.NodeLabel(n) .. " » ?", "Cette action retire le nœud et ses liens.", function()
		RemoveNode(n)
	end, nil, "SUPPRIMER")
end

local function NodeMenu(n)
	local m = DermaMenu()
	local sub, opt = m:AddSubMenu("Ajouter un job suivant (relié)")
	opt:SetIcon("icon16/arrow_down.png")
	JobMenu(sub, function(cmd) AddNode(cmd, n.x, n.y + 180, { n.id }) end)
	m:AddOption("Relier à un job suivant…", function()
		State.tool, State.sel = "connect", n
		RefreshToolbar()
		Notify(NOTIFY_HINT, "Cliquez sur le job suivant.")
	end):SetIcon("icon16/link.png")
	if #n.parents > 0 then
		m:AddOption("Retirer les liens entrants", function() n.parents = {} Reindex() end):SetIcon("icon16/link_break.png")
	end
	local shapes = m:AddSubMenu("Forme")
	for _, s in ipairs(SCPC.Shapes) do shapes:AddOption(SHAPE_NAMES[s], function() n.shape = s end) end
	m:AddSpacer()
	m:AddOption("Modifier…", function() EditNode(n) end):SetIcon("icon16/pencil.png")
	m:AddOption("Supprimer", function() ConfirmRemove(n) end):SetIcon("icon16/delete.png")
	m:Open()
end

local function DeptMenu(i, d)
	local depts = State.work.depts
	local m = DermaMenu()
	m:AddOption("Renommer…", function()
		-- Seul le nom affiché change : d.id reste la clé de progression (pts / dtime).
		Derma_StringRequest("Renommer", "Nom affiché (l'id « " .. d.id .. " » est conservé) :", d.name, function(s) d.name = s Reindex() end)
	end):SetIcon("icon16/textfield_rename.png")
	m:AddOption("Couleur…", function()
		ColorPicker("Couleur du département", d.color, function(c) d.color = c Reindex() end)
	end):SetIcon("icon16/color_wheel.png")
	local pat = m:AddSubMenu("Motif de fond")
	for _, p in ipairs(SCPC.Patterns) do
		pat:AddOption(PATTERN_NAMES[p] .. (d.pattern == p and "  (actuel)" or ""), function() d.pattern = p end)
	end
	m:AddOption("Points de départ… (" .. d.start .. ")", function()
		Derma_StringRequest("Points de départ", "Points offerts à chaque joueur dans ce département :", tostring(d.start), function(s)
			d.start = math.Clamp(floor(tonumber(s) or 0), 0, 999)
		end)
	end):SetIcon("icon16/coins.png")
	if i > 1 then
		m:AddOption("Monter", function() depts[i], depts[i - 1] = depts[i - 1], depts[i] Reindex() end):SetIcon("icon16/arrow_up.png")
	end
	if i < #depts then
		m:AddOption("Descendre", function() depts[i], depts[i + 1] = depts[i + 1], depts[i] Reindex() end):SetIcon("icon16/arrow_down.png")
	end
	m:AddOption("Supprimer…", function()
		if not IsValid(menu) then return end
		UI.Confirm(menu, "Supprimer « " .. d.name .. " » ?", "Tous les jobs du département seront retirés.", function()
			table.remove(depts, i)
			local nodes = State.work.nodes
			for k = #nodes, 1, -1 do
				if nodes[k].dept == d.id then RemoveNode(nodes[k]) end
			end
			if State.dept == d.id then State.dept = depts[1] and depts[1].id end
			Reindex()
			FitView()
		end, nil, "SUPPRIMER")
	end):SetIcon("icon16/delete.png")
	m:Open()
end

local function AddDept()
	Derma_StringRequest("Nouveau département", "Nom :", "", function(name)
		local base = string.lower(name):gsub("[^%w]", ""):sub(1, 16)
		if base == "" then base = "dept" end
		local id, i = base, 2
		while State.widx.dept[id] do id, i = base .. i, i + 1 end
		State.work.depts[#State.work.depts + 1] = { id = id, name = name, color = { 150, 150, 150 }, pattern = "grid", start = 0 }
		Reindex()
		SelectDept(id)
	end)
end

local function SetEdit(on)
	State.edit, State.sel, State.tool = on, nil, "move"
	State.work = on and table.Copy(SCPC.Tree) or nil
	State.widx = on and SCPC.BuildIndex(State.work) or nil
	if not Idx().dept[State.dept] then
		local first = Tree().depts[1]
		State.dept = first and first.id
	end
	ApplyColors()
	if IsValid(menu) then
		menu.tools:SetVisible(on)
		RefreshScience()
		menu:InvalidateLayout()
		RefreshHeader()
		RefreshToolbar()
		RefreshSidebar()
	end
end

local function SaveTree()
	local blob = util.Compress(util.TableToJSON(State.work))
	if not blob or #blob > 60000 then return Notify(NOTIFY_ERROR, "Arbre trop volumineux.") end
	SCPC.Send(2)
	net.WriteUInt(#blob, 16)
	net.WriteData(blob, #blob)
	net.SendToServer()
	SetEdit(false)
end

local function ResetDept()
	local d = State.dept and Idx().dept[State.dept]
	if not d or not IsValid(menu) then return end
	UI.Confirm(menu, "Reset département",
		"Retirer les jobs débloqués de « " .. d.name .. " » pour TOUS les joueurs ?\nLeurs points seront remboursés.",
		function()
			SCPC.Send(3)
			net.WriteString(d.id)
			net.SendToServer()
		end, nil, "CONFIRMER")
end

--[[-------------------------------------------------------------------------
	Canvas
---------------------------------------------------------------------------]]
local function PaintCanvas(self, w, h)
	if State.needFit then
		State.needFit = false
		FitView()
	end

	if State.isScp then
		UI.PaintScpBg(w, h, { chrome = false, glitch = true, intensity = 0.85 })
	else
		surface.SetDrawColor(State.bg)
		surface.DrawRect(0, 0, w, h)
	end

	local idx = Idx()
	local dept = State.dept and idx.dept[State.dept]
	if dept and not State.isScp then
		DrawPattern(dept.pattern, w, h, State.col)
	elseif dept and State.isScp and dept.pattern then
		DrawPattern(dept.pattern, w, h, C.scpBright)
	end

	-- soft vignette (pas #000 pur)
	for i = 0, 7 do
		surface.SetDrawColor(10, 10, 10, 100 * (1 - i / 8) ^ 2)
		local o = i * 5
		surface.DrawRect(0, o, w, 5)
		surface.DrawRect(0, h - o - 5, w, 5)
		surface.DrawRect(o, 0, 5, h)
		surface.DrawRect(w - o - 5, 0, 5, h)
	end

	if not dept then
		draw.SimpleText("Aucun département", "LD.Subhead", w * 0.5, h * 0.5, C.dim, 1, 1)
		return
	end
	local nodes = idx.byDept[State.dept]
	if #nodes == 0 then
		draw.SimpleText(State.edit and "Outil « Ajouter » ou clic droit pour ajouter un job" or "Aucun job dans ce département",
			"LD.Subhead", w * 0.5, h * 0.5, C.dim, 1, 1)
	end

	local me = SCPC.Me
	local pad = S(14)
	draw.SimpleText("CLEARANCE // " .. UI.Upper(dept.name), "LD.Overline", pad, S(10), State.isScp and C.scpBright or State.col)
	local pxPts = pad
	local pyPts = S(26)
	pxPts = pxPts + draw.SimpleText((me.pts[State.dept] or 0) .. " pt(s)", "LD.Body", pxPts, pyPts, C.red)
	pxPts = pxPts + draw.SimpleText("  +  ", "LD.Body", pxPts, pyPts, C.muted)
	draw.SimpleText(me.free .. " libres", "LD.Body", pxPts, pyPts, C.red)

	local px, py, z = State.panX, State.panY, State.zoom
	local r = math.max(12, NODE_R * z)
	local job = RPExtraTeams and RPExtraTeams[LocalPlayer():Team()]
	State.curJob = job

	if not State.drag then
		State.hover = nil
		if self:IsHovered() then
			local mx, my = self:CursorPos()
			local hr = (r + 5) * (r + 5)
			for _, n in ipairs(nodes) do
				local dx, dy = px + n.x * z - mx, py + n.y * z - my
				if dx * dx + dy * dy <= hr then State.hover = n end
			end
		end
	end

	draw.NoTexture()
	local unl = me.unl
	for _, n in ipairs(nodes) do
		for _, pid in ipairs(n.parents) do
			local p = idx.byId[pid]
			if p and p.dept == State.dept then
				Link(px + p.x * z, py + p.y * z, px + n.x * z, py + n.y * z, r, State.col,
					State.edit or SCPC.IsUnlocked(p, unl), n.line == "dashed", z)
			end
		end
	end

	local src = State.link or State.sel
	if src then
		local mx, my = self:CursorPos()
		surface.SetDrawColor(C.staffAccent.r, C.staffAccent.g, C.staffAccent.b, 160)
		Seg(px + src.x * z, py + src.y * z, mx, my, 2)
	end

	for _, n in ipairs(nodes) do
		DrawNode(n, px + n.x * z, py + n.y * z, NodeState(n, idx), idx.ncolor[n.id], n == State.hover, r)
	end

	draw.SimpleText(State.edit
		and "Molette : zoom   ·   Clic droit : menu   ·   Maj + glisser : relier / délier"
		or "Clic : débloquer / rejoindre   ·   Molette : zoom   ·   Glisser : déplacer",
		"LD.Caption", pad, h - S(10), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
end

local function PaintTooltip(self, w, h)
	local n = State.hover
	if not n or State.drag or State.pan then return end
	local idx = Idx()
	local col = idx.ncolor[n.id]
	local st = NodeState(n, idx)

	local padX = S(12)
	local maxBoxW = math.min(S(340), w - S(16))
	local contentW = maxBoxW - padX * 2

	local lines = WrapText("LD.Body", NodeDescription(n), contentW)

	local extra
	if st == "edit" then
		extra = n.job .. "   ·   id " .. n.id .. (#n.parents > 0 and ("   ·   " .. ParentNames(n, idx)) or "")
	elseif st == "locked" then
		extra = "Requiert : " .. ParentNames(n, idx)
	elseif st == "short" then
		extra = "Vos points : " .. ((SCPC.Me.pts[n.dept] or 0) + SCPC.Me.free) .. " / " .. n.cost
	end
	local extraLines = extra and WrapText("LD.Caption", extra, contentW) or nil

	local name = Ellipsis("LD.Subhead", SCPC.NodeLabel(n), contentW)
	local jobName = SCPC.JobName(n.job)
	local sub = idx.dept[n.dept].name .. (jobName ~= SCPC.NodeLabel(n) and ("   ·   " .. jobName) or "")
	sub = Ellipsis("LD.Caption", sub, contentW)

	local W = maxBoxW
	local H = S(52)
		+ (lines and #lines * S(17) + S(8) or 0)
		+ (extraLines and #extraLines * S(16) or 0)
		+ S(34)
	local maxH = h - S(8)
	if H > maxH then H = maxH end

	local mx, my = self:CursorPos()
	local tx, ty = mx + S(20), my + S(8)
	if tx + W > w - 4 then tx = mx - W - S(10) end
	if ty + H > h - 4 then ty = h - H - 4 end
	if tx < 4 then tx = 4 end
	if ty < 4 then ty = 4 end

	draw.RoundedBox(S(6), tx, ty, W, H, C.card)
	surface.SetDrawColor(col.r, col.g, col.b, 200)
	surface.DrawRect(tx, ty, W, S(3))
	surface.SetDrawColor(255, 248, 240, 14)
	surface.DrawOutlinedRect(tx, ty, W, H, 1)

	-- Clip le contenu si la hauteur a été bornée par le canvas
	local clipL, clipT = self:LocalToScreen(tx, ty)
	render.SetScissorRect(clipL, clipT, clipL + W, clipT + H, true)

	draw.SimpleText(name, "LD.Subhead", tx + padX, ty + S(10), col)
	draw.SimpleText(sub, "LD.Caption", tx + padX, ty + S(28), C.muted)
	surface.SetDrawColor(col.r, col.g, col.b, 40)
	surface.DrawRect(tx + S(8), ty + S(45), W - S(16), 1)

	local y = ty + S(52)
	local footerTop = ty + H - S(34)
	if lines then
		for _, l in ipairs(lines) do
			if y + S(17) > footerTop then break end
			draw.SimpleText(l, "LD.Body", tx + padX, y, C.text)
			y = y + S(17)
		end
		y = y + S(8)
	end
	if extraLines then
		for _, l in ipairs(extraLines) do
			if y + S(16) > footerTop then break end
			draw.SimpleText(l, "LD.Caption", tx + padX, y, st == "edit" and C.dim or C.err)
			y = y + S(16)
		end
	end

	local by = footerTop
	surface.SetDrawColor(col.r, col.g, col.b, 28)
	surface.DrawRect(tx + 1, by, W - 2, S(33))
	draw.SimpleText(STATE_TEXT[st], "LD.Body", tx + S(13), by + S(17), col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	if n.cost > 0 then
		draw.SimpleText("Coût : " .. n.cost .. " pt", "LD.Subhead", tx + W - S(12), by + S(17), C.red, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	else
		draw.SimpleText("Gratuit", "LD.Body", tx + W - S(12), by + S(17), C.ok, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	render.SetScissorRect(0, 0, 0, 0, false)
end

local function StartPan(panel)
	State.pan = { gui.MouseX(), gui.MouseY(), State.panX, State.panY }
	panel:MouseCapture(true)
end

local function CanvasPressed(self, code)
	local n = State.hover
	if code == MOUSE_RIGHT then
		State.rpress = { gui.MouseX(), gui.MouseY() }
		return StartPan(self)
	end
	if code ~= MOUSE_LEFT then return end

	if not State.edit then
		if n then return NodeClick(n) end
		return StartPan(self)
	end

	if n and input.IsShiftDown() then
		State.link = n
		return self:MouseCapture(true)
	end

	local tool = State.tool
	if n then
		if tool == "move" then
			State.drag = n
			self:MouseCapture(true)
		elseif tool == "edit" then
			EditNode(n)
		elseif tool == "connect" or tool == "disconnect" then
			if not State.sel then
				State.sel = n
				Notify(NOTIFY_HINT, tool == "connect" and "Cliquez maintenant sur le job suivant." or "Cliquez sur l'autre job relié.")
			else
				Connect(State.sel, n, tool == "connect" and "add" or "remove")
				State.sel = nil
			end
		elseif tool == "remove" then
			ConfirmRemove(n)
		elseif tool == "shape" then
			ShapeMenu(n)
		else
			StartPan(self)
		end
		return
	end

	State.sel = nil
	if tool == "add" then
		local wx, wy = ToWorld(self:CursorPos())
		return AddMenu(wx, wy, true)
	end
	StartPan(self)
end

local function CanvasReleased(self, code)
	if State.link and State.hover then Connect(State.link, State.hover, "toggle") end
	local rp = State.rpress
	State.drag, State.pan, State.link, State.rpress = nil, nil, nil, nil
	self:MouseCapture(false)

	if code == MOUSE_RIGHT and rp and State.edit and State.dept and abs(gui.MouseX() - rp[1]) + abs(gui.MouseY() - rp[2]) < 5 then
		State.sel = nil
		if State.hover then
			NodeMenu(State.hover)
		else
			local wx, wy = ToWorld(self:CursorPos())
			AddMenu(wx, wy)
		end
	end
end

--[[-------------------------------------------------------------------------
	Construction du menu
---------------------------------------------------------------------------]]
function RefreshHeader()
	if not IsValid(menu) then return end
	local bar = menu.buttons
	bar:Clear()

	if not menu._embedded then
		local close = UI.CloseButton(bar, SCPC.CloseMenu)
		close:Dock(RIGHT)
		close:SetWide(S(32))
		close:DockMargin(S(6), S(8), S(4), S(8))
	end

	local anim = UI.GhostButton(bar, State.animBG and "FOND : ON" or "FOND : OFF", function()
		State.animBG = not State.animBG
		cookie.Set("scpc_animbg", State.animBG and 1 or 0)
		RefreshHeader()
	end)
	anim:Dock(RIGHT)
	anim:SetWide(S(88))
	anim:DockMargin(S(6), S(10), 0, S(10))

	if IsAdmin() then
		local ed = UI.GhostButton(bar, State.edit and "QUITTER ÉDITEUR" or "ÉDITEUR [F6]", function()
			SetEdit(not State.edit)
		end)
		ed:Dock(RIGHT)
		ed:SetWide(S(130))
		ed:DockMargin(S(6), S(10), 0, S(10))
	end
end

local TOOLS = {
	{ "move",       "Déplacer",    "Glisser les jobs (aimantés sur la grille)" },
	{ "edit",       "Modifier",    "Clic sur un job : éditer ses propriétés" },
	{ "connect",    "Connecter",   "Clic sur le job d'avant, puis sur le job suivant" },
	{ "disconnect", "Déconnecter", "Clic sur deux jobs reliés pour retirer le lien" },
	{ "add",        "Ajouter",     "Clic sur le fond : ajouter un job à cet endroit" },
	{ "remove",     "Supprimer",   "Clic sur un job pour le supprimer" },
	{ "shape",      "Forme",       "Clic sur un job pour changer sa forme" },
}

function RefreshToolbar()
	if not IsValid(menu) then return end
	local bar = menu.tools
	bar:Clear()
	if not State.edit then return end

	local buttons = {}
	local function Add(text, tip, active, variant, fn)
		local b = UI.Button(bar, text, variant or "staff", fn)
		b:SetTooltip(tip)
		b._activeFn = active
		local oldPaint = b.Paint
		b.Paint = function(self, w, h)
			local act = active and active()
			if act then
				draw.RoundedBox(S(4), 0, 0, w, h, C.staffSoft)
				surface.SetDrawColor(C.staffAccent)
				surface.DrawOutlinedRect(0, 0, w, h, 1)
				draw.SimpleText(self._label, "LD.Caption", w * 0.5, h * 0.5, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				return true
			end
			return oldPaint(self, w, h)
		end
		buttons[#buttons + 1] = b
	end

	for _, t in ipairs(TOOLS) do
		Add(t[2], t[3], function() return State.tool == t[1] end, "ghost", function()
			State.tool, State.sel = t[1], nil
		end)
	end
	Add("Reset dépt", "Retirer et rembourser les jobs débloqués", nil, "secondary", ResetDept)
	Add("Enregistrer", "Sauvegarder l'arbre", nil, "ok", SaveTree)

	bar.PerformLayout = function(_, w, h)
		local n = #buttons
		local gap = S(3)
		local bw = (w - S(8) - (n - 1) * gap) / n
		for i, b in ipairs(buttons) do
			b:SetPos(S(4) + (i - 1) * (bw + gap), S(3))
			b:SetSize(bw, h - S(6))
		end
	end
	bar:InvalidateLayout()
end

function RefreshSidebar()
	if not IsValid(menu) then return end
	local side = menu.side
	side:Clear()

	local top = side:Add("Panel")
	top:Dock(TOP)
	top:SetTall(S(48))
	top.Paint = function(_, w)
		draw.SimpleText(State.edit and "ÉDITEUR // DÉPARTEMENTS" or "DÉPARTEMENTS", "LD.Overline", w * 0.5, S(12), State.edit and C.staffAccent or C.muted, TEXT_ALIGN_CENTER)
		draw.SimpleText("Points libres : " .. SCPC.Me.free, "LD.Body", w * 0.5, S(28), C.red, TEXT_ALIGN_CENTER)
	end

	local idx = Idx()
	for i, d in ipairs(Tree().depts) do
		local b = side:Add("DButton")
		b:Dock(TOP)
		b:DockMargin(S(8), 0, S(8), S(6))
		b:SetTall(S(54))
		b:SetText("")
		b._hover = 0
		local col = idx.color[d.id]
		b.Think = function(self)
			UI.HoverStep(self, 14, self:IsHovered() and 1 or 0)
		end
		b.Paint = function(s, w, h)
			local sel = State.dept == d.id
			local hv = s._hover
			draw.RoundedBox(S(6), 0, 0, w, h, C.card)
			surface.SetDrawColor(255, 248, 240, math.floor(10 + (sel and 18 or hv * 14)))
			surface.DrawOutlinedRect(0, 0, w, h, 1)
			surface.SetDrawColor(col)
			surface.DrawRect(0, S(8), S(3), h - S(16))

			local name = UI.Truncate(d.name, "LD.Subhead", w - S(70))
			draw.SimpleText(name, "LD.Subhead", S(14), S(12), C.text)

			local nodes = idx.byDept[d.id]
			if State.edit then
				draw.SimpleText(#nodes .. " job(s)", "LD.Caption", w - S(10), S(12), C.dim, TEXT_ALIGN_RIGHT)
				draw.SimpleText("id " .. d.id .. "  ·  départ " .. d.start, "LD.Caption", S(14), S(32), C.dim)
				return true
			end
			local done, total, unl = 0, 0, SCPC.Me.unl
			for _, n in ipairs(nodes) do
				if not IsRetiredScienceNode(n) then
					total = total + 1
					if SCPC.IsUnlocked(n, unl) then done = done + 1 end
				end
			end
			local full = done == total and total > 0
			local deptLvl = SCPC.LevelFromTime(SCPC.MyDeptTime(d.id))
			draw.SimpleText(done .. " / " .. total, "LD.Body", w - S(10), S(12), full and C.ok or C.muted, TEXT_ALIGN_RIGHT)
			draw.SimpleText("Nv. " .. deptLvl .. "  ·  " .. done .. " débloqué(s)", "LD.Caption", S(14), S(32), C.muted)
			return true
		end
		b.DoClick = function()
			surface.PlaySound("ui/buttonclick.wav")
			SelectDept(d.id)
		end
		b.DoRightClick = function() if State.edit then DeptMenu(i, d) end end
	end

	if State.edit then
		local add = UI.Button(side, "+ DÉPARTEMENT", "staff", AddDept)
		add:Dock(TOP)
		add:DockMargin(S(8), S(4), S(8), S(6))
		add:SetTall(S(30))

		local hint = side:Add("DLabel")
		hint:Dock(TOP)
		hint:DockMargin(S(10), S(4), S(10), 0)
		hint:SetWrap(true)
		hint:SetAutoStretchVertical(true)
		hint:SetFont("LD.Caption")
		hint:SetTextColor(C.dim)
		hint:SetText("Clic droit : renommer, couleur, motif, points, ordre, supprimer.")
	end
end

local function SyncLevelBar(badge, bar)
	local thr = SCPC.Thresholds
	local deptId = State.dept
	local t = SCPC.MyDeptTime(deptId)
	local lvl = SCPC.LevelFromTime(t)
	local col = State.col or C.red

	if IsValid(badge) then
		badge._accent = col
		badge:SetText("NIVEAU " .. lvl)
	end
	if not IsValid(bar) then return end
	bar._fill = col

	if lvl >= Cfg.MaxLevel then
		bar:SetValue(1)
		bar._right = "NIVEAU MAX"
		return
	end
	local span = thr[lvl + 1] - thr[lvl]
	local frac = span > 0 and math.Clamp((t - thr[lvl]) / span, 0, 1) or 1
	bar:SetValue(frac)
	bar._right = "Prochain : " .. SCPC.FormatTime(thr[lvl + 1] - t)
end

local function playClose(fr)
	if not IsValid(fr) or fr._closing then return end
	fr._closing = true
	fr._openT = 1
	fr.Think = function(self)
		self._openT = math.max(0, self._openT - FrameTime() / 0.12)
		local e = UI.EaseOutCubic(self._openT)
		self:SetAlpha(math.floor(e * 255))
		if self._openT <= 0 then
			if IsValid(self) then self:Remove() end
		end
	end
end

--[[-------------------------------------------------------------------------
	Assemble career UI into root (standalone shell or hub host)
---------------------------------------------------------------------------]]
-- Vue du département scientifique, alimentée par les mêmes nœuds que l'éditeur.
local function ScienceLabel(parent, value, font)
	local label = parent:Add("DLabel")
	label:Dock(TOP)
	label:SetFont(font or "LD.Body")
	label:SetTextColor(C.text)
	label:SetWrap(true)
	label:SetAutoStretchVertical(true)
	label:SetText(value)
	return label
end

local function ScienceNodes()
	local buckets = { common = {}, entry = {}, leadership = {} }
	for _, d in ipairs(SCPC.ScienceDivisions) do buckets[d.id] = {} end
	for _, node in ipairs(Idx().byDept.science or {}) do
		local job = SCPC.Job(node.job)
		local command = job and job.command or node.job
		if not IsRetiredScienceNode(node) then
			local code, suffix = command:match("^sci_(%a+)_(%d+)$")
			code = code or command:match("^sci_(%a+)_")
			local group = node.scienceDivision or code
			if command == "assistant" then group = "entry"
			elseif command == "superviseur" then group = "leadership"
			elseif not buckets[group] then group = "common" end
			local grade = group == code and tonumber(suffix) or nil
			if grade and (grade < 1 or grade > 9) then grade = nil end
			local row = { node = node, grade = grade, division = group }
			table.insert(buckets[group], row)
		end
	end
	for _, rows in pairs(buckets) do
		table.sort(rows, function(a, b)
			if a.grade ~= b.grade then return (a.grade or math.huge) < (b.grade or math.huge) end
			if a.node.y ~= b.node.y then return a.node.y < b.node.y end
			return a.node.id < b.node.id
		end)
	end
	return buckets
end

local romanGrades = { "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX" }
local divisionAccents = {
	bio = Color(119, 218, 154), chm = Color(255, 187, 94), num = Color(108, 192, 249),
	phy = Color(198, 156, 252), eng = Color(255, 150, 122), soc = Color(250, 154, 202),
}
local logoPlate = Color(240, 241, 237)
local plateOutline = Color(51, 58, 64)
local supervisorTint = Color(255, 255, 255)

-- Fait défiler les six teintes avec un palier lisible et un fondu entre elles.
local function SupervisorTint()
	local divisions = SCPC.ScienceDivisions
	local phase = RealTime() / 1.8
	local step = floor(phase)
	local a = divisionAccents[divisions[step % #divisions + 1].id]
	local b = divisionAccents[divisions[(step + 1) % #divisions + 1].id]
	local blend = math.Clamp((phase - step - 0.42) / 0.58, 0, 1)
	blend = blend * blend * (3 - 2 * blend)
	supervisorTint.r = Lerp(blend, a.r, b.r)
	supervisorTint.g = Lerp(blend, a.g, b.g)
	supervisorTint.b = Lerp(blend, a.b, b.b)
	return supervisorTint
end

-- Le socle neutre conserve le contraste du PNG indépendamment de la teinte du domaine.
local function ScienceEmblem(material, x, y, size)
	draw.RoundedBox(S(6), x, y, size, size, logoPlate)
	if material then
		surface.SetMaterial(material)
		surface.SetDrawColor(255, 255, 255)
		local pad = math.max(1, S(3))
		surface.DrawTexturedRect(x + pad, y + pad, size - 2 * pad, size - 2 * pad)
	else
		draw.SimpleText("•", "LD.Headline", x + size / 2, y + size / 2, plateOutline, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

-- Atlas des divisions et fiches de poste. Les droits et les achats restent gérés par l’arbre.
RefreshScience = function()
	if not IsValid(menu) or not IsValid(menu.science) then return end
	local view = menu.science
	local visible = State.dept == "science" and not State.edit
	view:SetVisible(visible)
	menu.canvas:SetVisible(not visible)
	view:Clear()
	view.UpdateDetail = nil
	view.Think = nil
	if not visible then return end

	local buckets = ScienceNodes()
	local division = SCPC.ScienceDivisionById[view.division]
	local scroll = view:Add("DScrollPanel")
	scroll:Dock(FILL)
	UI.StyleScroll(scroll)
	local content = scroll:GetCanvas()
	content:DockPadding(S(16), S(14), S(16), S(14))

	local ink, paper, highlight = Color(19, 38, 43), Color(206, 227, 221), Color(138, 207, 185)
	local accent = division and divisionAccents[division.id] or highlight
	local drawer
	local function CloseOutfit()
		if IsValid(drawer) then drawer:Remove() end
		drawer = nil
		scroll:SetVisible(true)
	end
	local function ShowOutfit(n, path)
		CloseOutfit()
		drawer = view:Add("DPanel")
		drawer:Dock(RIGHT)
		drawer:SetZPos(-1)
		drawer:DockPadding(S(10), S(12), S(10), S(10))
		drawer.Paint = function(_, w, h)
			draw.RoundedBox(S(6), 0, 0, w, h, ink)
			surface.SetDrawColor(accent)
			surface.DrawRect(0, 0, S(2), h)
		end
		local function FitDrawer()
			local w = view:GetWide()
			local compact = w < S(640)
			drawer:SetWide(compact and w or math.min(S(420), floor(w * 0.42)))
			scroll:SetVisible(not compact)
		end
		FitDrawer()
		drawer.Think = FitDrawer
		local close = UI.Button(drawer, "Fermer l’aperçu", "secondary", CloseOutfit)
		close:Dock(BOTTOM)
		close:SetTall(S(34))
		ScienceLabel(drawer, SCPC.NodeLabel(n), "LD.Subhead")
		local model = drawer:Add("DModelPanel")
		model:Dock(FILL)
		model:SetModel(path)
		local ent = model:GetEntity()
		if not IsValid(ent) then
			model:Remove()
			ScienceLabel(drawer, "Modèle de tenue indisponible.")
			return
		end
		local _, skin, groups = NodeLook(n, ent)
		ApplyModelLook(ent, skin, groups)
		local idle = ent:LookupSequence("idle_all_01")
		if idle >= 0 then ent:ResetSequence(idle) end
		local low, high = ent:GetRenderBounds()
		local center = (low + high) * 0.5
		model:SetFOV(35)
		model:SetLookAt(center)
		model.LayoutEntity = function(self, entity)
			entity:SetAngles(Angle(0, 12, 0))
			-- Start3D utilise un champ horizontal. Adapter la distance aux deux dimensions.
			local aspect = self:GetWide() / math.max(1, self:GetTall())
			local span = math.max(high.z - low.z, 48)
			local width = math.max(high.y - low.y, high.x - low.x, 24)
			local distance = math.max(width, span * aspect) * 0.58 / math.tan(math.rad(17.5))
			self:SetCamPos(center + Vector(distance + width * 0.35, 0, 0))
		end
	end
	local updates = {}
	local function Navigate(id)
		view.division, view.selected = id, nil
		RefreshScience()
	end
	if division then
		local back = UI.Button(content, "‹   Tous les domaines", "secondary", function() Navigate(nil) end)
		back.Paint = function(btn, w, h)
			draw.RoundedBox(S(5), 0, 0, w, h, btn:IsHovered() and C.card or ink)
			surface.SetDrawColor(accent)
			surface.DrawRect(0, 0, S(3), h)
			draw.SimpleText("‹   Tous les domaines", "LD.Body", S(12), h / 2, accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		back:Dock(TOP)
		back:SetTall(S(32))
		back:DockMargin(0, 0, 0, S(10))
	end
	local header = ScienceLabel(content, division and division.name or "Domaines de recherche", "LD.Headline")
	header:SetZPos(10)
	header:SetTextColor(accent)
	if division then
		local logo = Icon(division.material)
		header:SetTextInset(S(40), 0)
		header:SetAutoStretchVertical(false)
		header:SetTall(S(36))
		header.Paint = function() ScienceEmblem(logo, 0, 0, S(34)) end
	end
	header:DockMargin(0, 0, 0, S(10))

	if not division then
		local grid = content:Add("Panel")
		grid:Dock(TOP)
		grid:SetZPos(11)
		grid:DockMargin(0, 0, 0, S(18))
		local cards = {}
		for _, d in ipairs(SCPC.ScienceDivisions) do
			local rows, icon = buckets[d.id], Icon(d.material)
			local tile = grid:Add("DButton")
			cards[#cards + 1] = tile
			tile:SetText("")
			tile:SetCursor("hand")
			tile.DoClick = function() Navigate(d.id) end
			updates[#updates + 1] = function()
				local count = 0
				for _, row in ipairs(rows) do
					if SCPC.IsUnlocked(row.node, SCPC.Me.unl) then count = count + 1 end
				end
				tile.progress = count .. " / " .. #rows .. " débloqués"
				tile.fraction = count / math.max(1, #rows)
			end
			tile.Paint = function(btn, w, h)
				local hot = btn:IsHovered() or btn:HasFocus()
				local tint = divisionAccents[d.id]
				draw.RoundedBox(S(6), 0, 0, w, h, hot and ink or C.card)
				surface.SetDrawColor(tint)
				surface.DrawRect(0, S(6), S(3), h - S(12))
				ScienceEmblem(icon, S(12), S(6), S(42))
				draw.SimpleText("›", "LD.Headline", w - S(13), S(11), tint, TEXT_ALIGN_RIGHT)
				draw.SimpleText(d.name, "LD.Subhead", S(12), S(51), tint)
				draw.SimpleText(btn.progress, "LD.Caption", S(12), S(74), paper)
				surface.SetDrawColor(tint)
				surface.DrawRect(0, h - S(3), w * btn.fraction, S(3))
			end
		end
		grid.PerformLayout = function(self, w)
			local gap, height = S(8), S(100)
			local columns = math.Clamp(floor((w + gap) / (S(180) + gap)), 1, 3)
			local width = (w + gap) / columns
			for i, card in ipairs(cards) do
				local col = (i - 1) % columns
				card:SetPos(floor(col * width), floor((i - 1) / columns) * (height + gap))
				card:SetSize(floor((col + 1) * width) - floor(col * width) - gap, height)
			end
			self:SetTall(math.ceil(#cards / columns) * (height + gap) - gap)
		end

	end

	local states = {active = "En poste", unlocked = "Débloqué", available = "À débloquer",
		short = "Points insuffisants", locked = "Prérequis manquants"}
	local rows = buckets[view.division or "common"]
	if division and #rows == 0 then ScienceLabel(content, "Aucun poste dans ce domaine.") end
	local expanded, expandedButton, updateAction
	local function AddPost(row, order)
		local n = row.node
		local title = SCPC.NodeLabel(n)
		local rank = ({ entry = "0", leadership = "X" })[row.division]
		local emblem = not rank and Icon(division and division.material or n.icon or "icon16/user.png")
		if division then
			local prefix = division.name .. " · "
			if title:sub(1, #prefix) == prefix then title = title:sub(#prefix + 1) end
		end
		local btn = content:Add("DButton")
		btn:Dock(TOP)
		btn:SetTall(S(57))
		btn:SetZPos(order)
		btn:DockMargin(0, S(3), 0, 0)
		btn:SetText("")
		local desc = NodeDescription(n)
		local tooltip = SCPC.NodeLabel(n)
		if desc ~= "" then tooltip = tooltip .. "\n\n" .. desc end
		btn:SetTooltip(table.concat(WrapText("Default", tooltip, S(340)), "\n"))
		btn:SetTooltipDelay(0)
		btn:SetCursor("hand")
		local st, stateText
		updates[#updates + 1] = function()
			st = NodeState(n, Idx())
			stateText = states[st]
			if st == "available" then stateText = stateText .. "  ·  " .. n.cost .. " pt" end
			if rank == "X" then stateText = stateText .. "  ·  Soumis à Whitelist" end
		end
		btn.Paint = function(self, w, h)
			local open = self == expandedButton
			draw.RoundedBox(S(4), 0, 0, w, h, (open or self:IsHovered()) and ink or C.card)
			local size, left = S(32), S(10)
			local top = (h - size) / 2
			if rank then
				local tint = rank == "X" and SupervisorTint() or C.text
				draw.RoundedBox(S(5), left, top, size, size, C.void)
				draw.SimpleText(rank, "LD.Headline", left + size / 2, h / 2, tint, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				surface.SetDrawColor(tint)
				surface.DrawRect(left + S(7), top + size - S(2), size - S(14), S(2))
			else
				ScienceEmblem(emblem, left, top, size)
			end
			local x = S(52)
			if row.grade then
				draw.SimpleText(romanGrades[row.grade], "LD.Subhead", x, h / 2, accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				x = x + S(44)
			end
			draw.SimpleText(UI.Truncate(title, "LD.Subhead", w - x - S(30)), "LD.Subhead", x, S(7), C.text)
			draw.SimpleText(stateText, "LD.Caption", x, S(33), st == "active" and highlight or C.muted)
			draw.SimpleText(open and "−" or "+", "LD.Subhead", w - S(14), h / 2, paper, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
		-- Le panneau intercalé garde le bouton d’action immédiatement sous le poste choisi.
		local slot = content:Add("Panel")
		slot:Dock(TOP)
		slot:SetVisible(false)
		slot:SetZPos(order + 1)
		btn.DoClick = function()
			CloseOutfit()
			local closing = expandedButton == btn
			if IsValid(expanded) then expanded:Clear() expanded:SetVisible(false) end
			expanded, expandedButton, updateAction, view.selected = nil, nil, nil, nil
			if closing then return end
			expanded, expandedButton, view.selected = slot, btn, n.id
			slot:SetVisible(true)
			slot:DockPadding(S(12), S(8), S(12), S(10))
			slot.Paint = function(_, w, h) draw.RoundedBox(S(4), 0, 0, w, h, ink) end
			local job = SCPC.Job(n.job)
			if desc ~= "" then ScienceLabel(slot, desc) end
			local reason = ScienceLabel(slot, "", "LD.Caption")
			reason:DockMargin(0, S(4), 0, S(8))
			local action = UI.Button(slot, "", "primary", function() NodeClick(n) end)
			action:Dock(TOP)
			action:SetTall(S(34))
			updateAction = function()
				local balance = (SCPC.Me.pts.science or 0) + SCPC.Me.free
				local detail = "Solde disponible : " .. balance .. " pt"
				if st == "locked" then detail = "Prérequis : " .. ParentNames(n, Idx())
				elseif st == "short" then detail = "Coût : " .. n.cost .. " pt   ·   " .. detail end
				reason:SetText(job and detail or "Ce métier est indisponible.")
				action._label = st == "available" and ("Débloquer pour " .. n.cost .. " pt") or "Rejoindre ce poste"
				action:SetVisible(job ~= nil and (st == "available" or st == "unlocked"))
			end
			updateAction()
			local path = JobModelPath(n.job, n.modelIdx)
			if path then
				local outfit = UI.Button(slot, "Voir la tenue", "secondary", function() ShowOutfit(n, path) end)
				outfit:Dock(TOP)
				outfit:DockMargin(0, S(5), 0, 0)
				outfit:SetTall(S(29))
			end
			slot.PerformLayout = function(self)
				local height = S(18)
				for _, child in ipairs(self:GetChildren()) do
					if child:IsVisible() then
						local _, top, _, bottom = child:GetDockMargin()
						height = height + top + child:GetTall() + bottom
					end
				end
				self:SetTall(height)
			end
			slot:InvalidateLayout(true)
			timer.Simple(0, function()
				if IsValid(btn) and expandedButton == btn then scroll:ScrollToChild(btn) end
			end)
		end
		return btn
	end
	local restore
	local function Section(list, order, title)
		if #list == 0 then return end
		if title then
			local label = ScienceLabel(content, title, "LD.Subhead")
			label:SetZPos(order)
			label:DockMargin(0, S(10), 0, S(3))
		end
		for i, row in ipairs(list) do
			local button = AddPost(row, order + 2 * i)
			if row.node.id == view.selected then restore = button end
		end
	end
	if division then
		Section(rows, 20)
	else
		Section(buckets.entry, -3000, "Entrée au département")
		Section(buckets.leadership, 20, "Supervision")
		Section(buckets.common, 3000, "Fonctions annexes")
	end
	view.UpdateDetail = function()
		local ply = LocalPlayer()
		State.curJob = IsValid(ply) and RPExtraTeams and RPExtraTeams[ply:Team()] or nil
		for _, update in ipairs(updates) do update() end
		if updateAction then updateAction() end
	end
	view.UpdateDetail()
	if restore then restore:DoClick() end
	view.Think = function()
		local ply = LocalPlayer()
		if IsValid(ply) and RPExtraTeams and State.curJob ~= RPExtraTeams[ply:Team()] then view.UpdateDetail() end
	end
end

local function assembleCareerUI(root, embedded)
	local head = root:Add("DPanel")
	head:Dock(TOP)
	head:SetTall(S(48))
	head:DockPadding(S(16), 0, S(8), 0)
	if not embedded then head:SetAlpha(0) end
	head.Paint = function(_, w, h)
		surface.SetDrawColor(C.border)
		surface.DrawRect(0, h - 1, w, 1)
		local over = State.edit and "STAFF // ÉDITEUR" or "CLEARANCE // CAREER"
		local title = State.edit and "Arbre de carrière — Admin" or "Arbre de carrière"
		draw.SimpleText(over, "LD.Overline", S(16), S(10), State.edit and C.staffAccent or C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(title, "LD.Subhead", S(16), S(24), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
	if not embedded then
		head.OnMousePressed = function(self)
			self.drag = { gui.MouseX() - root.x, gui.MouseY() - root.y }
			self:MouseCapture(true)
		end
		head.OnMouseReleased = function(self)
			self.drag = nil
			self:MouseCapture(false)
		end
		head.Think = function(self)
			if self.drag and not root._opening and not root._closing then
				root:SetPos(
					math.Clamp(gui.MouseX() - self.drag[1], 0, ScrW() - root:GetWide()),
					math.Clamp(gui.MouseY() - self.drag[2], 0, ScrH() - root:GetTall())
				)
			end
		end
	end
	root._header = head

	root.buttons = head:Add("Panel")
	root.buttons:Dock(RIGHT)
	root.buttons:SetWide(S(360))
	root.buttons.Paint = function() end

	root.tools = root:Add("Panel")
	root.tools:Dock(TOP)
	root.tools:SetTall(S(36))
	root.tools:SetVisible(State.edit)
	root.tools.Paint = function(_, w, h)
		surface.SetDrawColor(C.staffRaised)
		surface.DrawRect(0, 0, w, h)
		surface.SetDrawColor(C.staffBorder)
		surface.DrawRect(0, h - 1, w, 1)
	end

	local foot = root:Add("Panel")
	foot:Dock(BOTTOM)
	foot:SetTall(S(36))
	if not embedded then foot:SetAlpha(0) end
	foot.Paint = function(_, w, h)
		surface.SetDrawColor(C.border)
		surface.DrawRect(0, 0, w, 1)
	end
	root._footer = foot

	local globalBadge = UI.FooterBadge(foot, "NIVEAU GLOBAL 1")
	globalBadge._accent = C.red
	globalBadge:Dock(RIGHT)
	globalBadge:DockMargin(S(8), 0, S(16), 0)
	root._globalBadge = globalBadge

	local meta = foot:Add("Panel")
	meta:Dock(RIGHT)
	meta:DockMargin(0, 0, 0, 0)
	meta:SetWide(S(110))
	meta.Paint = function(self, w, h)
		local txt = "Total : " .. SCPC.FormatTime(SCPC.MyTime())
		surface.SetFont("LD.Caption")
		local tw = surface.GetTextSize(txt)
		if tw + S(4) > w then self:SetWide(tw + S(4)) end
		draw.SimpleText(txt, "LD.Caption", w, h * 0.5, C.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
	root._metaInfo = meta

	local lvlBadge = UI.FooterBadge(foot, "NIVEAU 1")
	lvlBadge:Dock(LEFT)
	lvlBadge:DockMargin(S(16), 0, 0, 0)
	root._levelBadge = lvlBadge

	local levelBar = UI.Progress(foot, "", 0, State.col)
	levelBar._compact = true
	levelBar._snap = true
	levelBar:Dock(FILL)
	levelBar:DockMargin(S(12), S(8), S(10), S(8))
	root._levelBar = levelBar
	SyncLevelBar(lvlBadge, levelBar)
	foot.Think = function()
		SyncLevelBar(lvlBadge, levelBar)
		if IsValid(globalBadge) then
			globalBadge._accent = C.red
			globalBadge:SetText("NIVEAU GLOBAL " .. (SCPC.Me.level or 1))
		end
	end

	local legend = root:Add("Panel")
	legend:Dock(BOTTOM)
	legend:SetTall(S(32))
	legend.Paint = PaintShapeLegend

	root.side = root:Add("DScrollPanel")
	root.side:Dock(LEFT)
	root.side:SetWide(S(230))
	root.side:DockMargin(S(8), S(8), 0, S(8))
	root.side.Paint = function(_, w, h)
		draw.RoundedBox(S(6), 0, 0, w, h, C.inset)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
	end
	UI.StyleScroll(root.side)

	local body = root:Add("Panel")
	body:Dock(FILL)
	body:DockMargin(S(8), S(8), S(8), S(8))
	if not embedded then body:SetAlpha(0) end
	body.Paint = function(_, w, h)
		draw.RoundedBox(S(6), 0, 0, w, h, C.void)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
	end
	root._content = body

	local canvas = body:Add("Panel")
	canvas:Dock(FILL)
	canvas:DockMargin(1, 1, 1, 1)
	canvas.Paint = PaintCanvas
	canvas.PaintOver = PaintTooltip
	canvas.OnMousePressed = CanvasPressed
	canvas.OnMouseReleased = CanvasReleased
	canvas.OnMouseWheeled = function(self, delta)
		local mx, my = self:CursorPos()
		local old = State.zoom
		State.zoom = math.Clamp(old * (delta > 0 and 1.12 or 1 / 1.12), MIN_ZOOM, MAX_ZOOM)
		local k = State.zoom / old
		State.panX = mx - (mx - State.panX) * k
		State.panY = my - (my - State.panY) * k
		return true
	end
	canvas.Think = function(self)
		if State.pan then
			State.panX = State.pan[3] + gui.MouseX() - State.pan[1]
			State.panY = State.pan[4] + gui.MouseY() - State.pan[2]
		elseif State.drag then
			local wx, wy = ToWorld(self:CursorPos())
			State.drag.x, State.drag.y = Snap(wx), Snap(wy)
		end
	end
	root.canvas = canvas

	root.science = body:Add("Panel")
	root.science:Dock(FILL)
	root.science:SetVisible(false)
	if not Idx().dept[State.dept] then
		local first = Tree().depts[1]
		State.dept = first and first.id
	end
	SelectDept(State.dept)
	RefreshHeader()
	RefreshToolbar()
	RefreshSidebar()
end

local function Build()
	State.hover, State.drag, State.pan, State.link, State.sel, State.rpress = nil, nil, nil, nil, nil, nil
	RequestPatterns()
	UI.CreateFonts()
	EnsureNodeFonts()
	widths = {}
	wrapCache = {}

	local fw = math.Clamp(floor(ScrW() * 0.72), S(860), S(1600))
	local fh = math.Clamp(floor(ScrH() * 0.74), S(560), S(1100))
	local endX = floor((ScrW() - fw) * 0.5)
	local endY = floor((ScrH() - fh) * 0.5)
	local startW, startH = floor(fw * 0.97), floor(fh * 0.97)
	local startY = endY + S(14)

	menu = vgui.Create("EditablePanel")
	menu:SetSize(startW, startH)
	menu:SetPos(floor((ScrW() - startW) * 0.5), startY)
	menu:MakePopup()
	menu:SetKeyboardInputEnabled(true)
	menu:SetAlpha(0)
	menu._lduiFrame = true
	menu._embedded = false
	menu._title = "SCP Career"
	menu._opening = true
	menu._openT = 0
	menu._deptWipe = 0

	UI._LiveFrames = UI._LiveFrames or setmetatable({}, { __mode = "k" })
	UI._LiveFrames[menu] = true

	local glassR = S(8)
	local deptBarH = S(3)

	menu.Paint = function(self, w, h)
		local layers = (self._opening or self._closing) and 1 or 2
		UI.PaintBlur(self, layers)
		UI.PaintGlass(self, w, h, glassR)
		local accent = State.edit and C.staffAccent or C.red
		local wipe = self._deptWipe or 1
		surface.SetDrawColor(accent)
		surface.DrawRect(0, 0, floor(w * wipe), deptBarH)
	end

	menu.OnKeyCodePressed = function(_, key)
		if key == Cfg.OpenKey or key == KEY_ESCAPE then
			if key == KEY_ESCAPE then gui.HideGameUI() end
			SCPC.CloseMenu()
		elseif key == Cfg.AdminKey and IsAdmin() then
			SetEdit(not State.edit)
		end
	end

	assembleCareerUI(menu, false)

	local grip = menu:Add("Panel")
	grip:SetSize(S(14), S(14))
	grip:SetCursor("sizenwse")
	grip.Paint = function(_, w, h)
		surface.SetDrawColor(C.dim)
		for i = 0, 2 do surface.DrawLine(w - 1, S(4) + i * S(4), S(4) + i * S(4), h - 1) end
	end
	grip.OnMousePressed = function(self)
		self.drag = { gui.MouseX() - menu:GetWide(), gui.MouseY() - menu:GetTall() }
		self:MouseCapture(true)
	end
	grip.OnMouseReleased = function(self)
		self.drag = nil
		self:MouseCapture(false)
	end
	grip.Think = function(self)
		if self.drag and not menu._opening then
			menu:SetSize(
				math.Clamp(gui.MouseX() - self.drag[1], S(820), ScrW() - menu.x),
				math.Clamp(gui.MouseY() - self.drag[2], S(520), ScrH() - menu.y)
			)
		end
	end
	menu.PerformLayout = function(_, w, h)
		grip:SetPos(w - S(15), h - S(15))
		grip:MoveToFront()
	end

	menu.Think = function(self)
		if self._closing then return end
		if not self._opening then return end

		self._openT = math.min(1, self._openT + FrameTime() / 0.14)
		local e = UI.EaseOutCubic(self._openT)
		local w = floor(Lerp(e, startW, fw))
		local h = floor(Lerp(e, startH, fh))
		self:SetSize(w, h)
		self:SetPos(floor((ScrW() - w) * 0.5), floor(Lerp(e, startY, endY)))
		self:SetAlpha(floor(Lerp(math.min(1, e * 1.25), 0, 255)))
		self._deptWipe = e

		if self._openT >= 1 then
			self._opening = false
			self:SetSize(fw, fh)
			self:SetPos(endX, endY)
			self:SetAlpha(255)
			self._deptWipe = 1
			self:InvalidateLayout(true)
			self.Think = function(pnl)
				if input.IsKeyDown(KEY_ESCAPE) and not pnl._escLatch then
					pnl._escLatch = true
					gui.HideGameUI()
					SCPC.CloseMenu()
				elseif not input.IsKeyDown(KEY_ESCAPE) then
					pnl._escLatch = false
				end
			end
			if IsValid(self._header) then self._header:AlphaTo(255, 0.08, 0) end
			if IsValid(self._content) then self._content:AlphaTo(255, 0.1, 0) end
			if IsValid(self._footer) then self._footer:AlphaTo(255, 0.08, 0.02) end
		end
	end

	menu.OnRemove = function(self)
		hook.Remove("OnScreenSizeChanged", "SCPC.FrameResize")
		if menu == self then menu = nil end
	end

	hook.Add("OnScreenSizeChanged", "SCPC.FrameResize", function()
		if not IsValid(menu) then
			hook.Remove("OnScreenSizeChanged", "SCPC.FrameResize")
			return
		end
		if menu._embedded or menu._opening or menu._closing then return end
		UI.CreateFonts()
		EnsureNodeFonts()
		widths = {}
		wrapCache = {}
		menu:SetSize(math.Clamp(floor(ScrW() * 0.72), S(860), S(1600)), math.Clamp(floor(ScrH() * 0.74), S(560), S(1100)))
		menu:Center()
	end)

	menu:InvalidateLayout(true)
end

--[[ Embed into LD_Hub content host (no Frame / blur) ]]
function SCPC.BuildPanel(parent, edit)
	if not IsValid(parent) then return nil end

	if IsValid(menu) then
		if menu._embedded then
			menu:Remove()
		else
			playClose(menu)
		end
		menu = nil
	end

	State.hover, State.drag, State.pan, State.link, State.sel, State.rpress = nil, nil, nil, nil, nil, nil
	RequestPatterns()
	UI.CreateFonts()
	EnsureNodeFonts()
	widths = {}
	wrapCache = {}

	if State.edit and not IsAdmin() then State.edit, State.work, State.widx = false, nil, nil end
	if edit and IsAdmin() and not State.edit then
		-- editor stays standalone; BuildPanel is view-only embed
	end

	menu = vgui.Create("DPanel", parent)
	menu:Dock(FILL)
	menu._embedded = true
	menu._lduiFrame = false
	menu.Paint = function() end
	menu.OnRemove = function(self)
		if menu == self then menu = nil end
	end

	assembleCareerUI(menu, true)
	menu:InvalidateLayout(true)
	return menu
end

function SCPC.CloseMenu()
	if not IsValid(menu) then
		menu = nil
		return
	end
	if menu._embedded then
		-- Hub owns lifecycle; navigating away Clears host
		if LD_Hub and LD_Hub.IsOpen and LD_Hub.IsOpen() and LD_Hub.GetRoute and LD_Hub.GetRoute() == "career" then
			LD_Hub.Close()
		elseif IsValid(menu) then
			menu:Remove()
			menu = nil
		end
		return
	end
	playClose(menu)
end

function SCPC.OpenMenu(edit)
	edit = edit and IsAdmin()

	-- Admin editor: always standalone window
	if edit then
		if LD_Hub and LD_Hub.IsOpen and LD_Hub.IsOpen() then
			LD_Hub.Close()
		end
		if IsValid(menu) then
			if menu._embedded then
				menu:Remove()
				menu = nil
			elseif not State.edit then
				return SetEdit(true)
			else
				return SCPC.CloseMenu()
			end
		end
		if State.edit and not IsAdmin() then State.edit, State.work, State.widx = false, nil, nil end
		Build()
		if not State.edit then SetEdit(true) end
		return
	end

	-- Player view: prefer hub route
	if LD_Hub and LD_Hub.Open then
		if IsValid(menu) and not menu._embedded then
			SCPC.CloseMenu()
		end
		if LD_Hub.IsOpen() and LD_Hub.GetRoute() == "career" then
			return LD_Hub.Close()
		end
		return LD_Hub.Open("career")
	end

	if IsValid(menu) then
		return SCPC.CloseMenu()
	end
	if State.edit and not IsAdmin() then State.edit, State.work, State.widx = false, nil, nil end
	Build()
end

function SCPC.ToggleMenu()
	SCPC.OpenMenu(false)
end

hook.Add("SCPC_TreeUpdated", "SCPC_Menu", function()
	if not IsValid(menu) or State.edit then return end
	if not SCPC.Idx.dept[State.dept] then
		local first = SCPC.Tree.depts[1]
		State.dept = first and first.id
		FitView()
	end
	ApplyColors()
	RefreshScience()
	RefreshSidebar()
end)

hook.Add("SCPC_DataUpdated", "SCPC_Menu", function()
	if not IsValid(menu) then return end
	RefreshSidebar()
	if IsValid(menu.science) and menu.science.UpdateDetail then menu.science.UpdateDetail() end
end)

