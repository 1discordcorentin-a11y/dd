-- oink.industries
-- lua source: addons/ld_spawnpoint/lua/ld_spawnpoint/client/cl_hud.lua
-- LD_SpawnPoint · cache client + HUD markers (outil)
LD_SpawnPoint = LD_SpawnPoint or {}

local NET = LD_SpawnPoint.NET
local CFG = LD_SpawnPoint.Config

--- Liste locale des spawns (synchronisee a la demande).
LD_SpawnPoint.ClientCache = LD_SpawnPoint.ClientCache or {}

net.Receive(NET.Sync, function()
	local n = net.ReadUInt(16)
	local list = {}
	for i = 1, n do
		list[i] = LD_SpawnPoint.ReadPoint()
	end
	LD_SpawnPoint.ClientCache = list
	if LD_SpawnPoint._OnSync then
		LD_SpawnPoint._OnSync(list)
	end
end)

net.Receive(NET.Notify, function()
	local text = net.ReadString()
	local kind = net.ReadUInt(3)
	notification.AddLegacy(text, kind, 4)
	surface.PlaySound(kind == 0 and "buttons/button14.wav" or "buttons/button10.wav")
end)

--- Demande sync au serveur.
function LD_SpawnPoint.RequestSync()
	net.Start(NET.Request)
	net.SendToServer()
end

--------------------------------------------------------------------
-- Modele wireframe partage (1 ClientsideModel recycle)
--------------------------------------------------------------------
local preview
local MAT_WIRE = Material("models/wireframe")
local PREVIEW_FALLBACKS = {
	"models/player/gman_high.mdl",
	"models/gman.mdl",
	"models/player/kleiner.mdl",
}

--- Resolve le chemin modele preview (config + fallbacks si invalide).
-- @return string
local function resolvePreviewModel()
	local wanted = (CFG and CFG.PreviewModel) or PREVIEW_FALLBACKS[1]
	if isfunction(util.IsValidModel) and util.IsValidModel(wanted) then return wanted end
	for i = 1, #PREVIEW_FALLBACKS do
		local m = PREVIEW_FALLBACKS[i]
		if not isfunction(util.IsValidModel) or util.IsValidModel(m) then return m end
	end
	return wanted
end

--- Obtient / cree le modele preview (G-Man).
-- @return CSEntity|nil
local function getPreview()
	local model = resolvePreviewModel()
	util.PrecacheModel(model)

	if IsValid(preview) then
		local cur = string.lower(preview:GetModel() or "")
		if cur ~= string.lower(model) then
			preview:SetModel(model)
		end
		return preview
	end

	preview = ClientsideModel(model, RENDERGROUP_OTHER)
	if not IsValid(preview) then return nil end
	preview:SetNoDraw(true)
	preview:DrawShadow(false)
	return preview
end

hook.Add("ShutDown", "LD_SpawnPoint.PreviewCleanup", function()
	if IsValid(preview) then
		preview:Remove()
		preview = nil
	end
end)

--- Dessine le G-Man wireframe a une pose (doit etre dans cam.Start3D).
-- @param ent CSEntity
-- @param pos Vector
-- @param yaw number
-- @param r number
-- @param g number
-- @param b number
local function drawWirePlayer(ent, pos, yaw, r, g, b)
	ent:SetPos(pos)
	ent:SetAngles(Angle(0, yaw or 0, 0))
	ent:SetupBones()
	render.SetColorModulation(r / 255, g / 255, b / 255)
	render.MaterialOverride(MAT_WIRE)
	ent:DrawModel()
	render.MaterialOverride()
	render.SetColorModulation(1, 1, 1)
end

--- Affiche le playermodel wireframe a la visee (avant placement).
-- @param pos Vector HitPos sol
-- @param ang Angle
function LD_SpawnPoint.DrawPreview(pos, ang)
	local ent = getPreview()
	if not IsValid(ent) then return end

	local zOff = CFG.SpawnZOffset or 8
	local kind, target = "job", ""
	if LD_SpawnPoint.GetToolSelection then
		kind, target = LD_SpawnPoint.GetToolSelection()
	end
	local r, g, b = LD_SpawnPoint.GetTargetRGB(kind, target)

	cam.Start3D()
		render.SuppressEngineLighting(true)
		drawWirePlayer(ent, pos + Vector(0, 0, zOff), ang and ang.y or 0, r, g, b)
		render.SuppressEngineLighting(false)
	cam.End3D()
end

--- Dessine les markers 3D des spawns places (G-Man wireframe, pas de sphere).
function LD_SpawnPoint.DrawMarkers()
	local UI = _G.LDUI
	local C = UI and UI.C
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local cache = LD_SpawnPoint.ClientCache
	local n = #cache
	if n == 0 then return end

	local maxDist = CFG.HudDrawDistance or 2048
	local maxDistSqr = maxDist * maxDist
	local eye = ply:EyePos()
	local ent = getPreview()

	-- G-Man wireframe a chaque spawn (pt.pos deja offset a l'enregistrement)
	if IsValid(ent) then
		cam.Start3D()
			render.SuppressEngineLighting(true)
			for i = 1, n do
				local pt = cache[i]
				if eye:DistToSqr(pt.pos) <= maxDistSqr then
					local r, g, b = LD_SpawnPoint.GetTargetRGB(pt.kind, pt.target)
					drawWirePlayer(ent, pt.pos, pt.ang and pt.ang.y or 0, r, g, b)
				end
			end
			render.SuppressEngineLighting(false)
		cam.End3D()
	end

	-- Labels 2D
	for i = 1, n do
		local pt = cache[i]
		if eye:DistToSqr(pt.pos) <= maxDistSqr then
			local scr = pt.pos:ToScreen()
			if scr.visible then
				local r, g, b = LD_SpawnPoint.GetTargetRGB(pt.kind, pt.target)
				local label = string.format("#%d  %s", pt.id, LD_SpawnPoint.KindLabel[pt.kind] or pt.kind)
				local sub = LD_SpawnPoint.FormatTarget(pt.kind, pt.target)

				surface.SetFont("LD.Caption")
				local w1 = surface.GetTextSize(label)
				surface.SetFont("LD.Overline")
				local w2 = surface.GetTextSize(sub)
				local tw = math.max(w1, w2) + 24
				local th = 36
				local x, y = scr.x - tw * 0.5, scr.y - th - 8

				if C then
					draw.RoundedBox(4, x, y, tw, th, C.surface)
					surface.SetDrawColor(C.border)
					surface.DrawOutlinedRect(x, y, tw, th, 1)
					surface.SetDrawColor(r, g, b, 255)
					surface.DrawRect(x, y, 3, th)
				else
					draw.RoundedBox(4, x, y, tw, th, Color(20, 20, 22, 200))
					surface.SetDrawColor(r, g, b, 255)
					surface.DrawRect(x, y, 3, th)
				end

				local textCol = C and C.text or color_white
				local muted = C and C.muted or Color(160, 160, 160)
				draw.SimpleText(label, "LD.Caption", x + 10, y + 6, textCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
				draw.SimpleText(sub, "LD.Overline", x + 10, y + 20, muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			end
		end
	end
end

