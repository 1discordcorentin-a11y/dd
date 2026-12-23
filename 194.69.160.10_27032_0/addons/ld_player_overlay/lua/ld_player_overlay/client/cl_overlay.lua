-- oink.industries
-- lua source: addons/ld_player_overlay/lua/ld_player_overlay/client/cl_overlay.lua
-- LD Player Overlay · RP name + job (HUD + 3D2D, rendered camera cache)
LD_PlayerOverlay = LD_PlayerOverlay or {}

local plyMeta = FindMetaTable("Player")

--- Replace stock DarkRP player info (including the gun license paper icon).
--- Names and jobs are rendered by this overlay; wanted and ownable info stay separate.
function plyMeta:drawPlayerInfo()
end

local alpha = 0
local targetPly = nil
local shownName = ""
local shownJob = ""

-- Cached render view (EyePos ignores CalcView)
local viewOrigin = Vector(0, 0, 0)
local viewAng = Angle(0, 0, 0)
local viewValid = false
local targetTrace = {mask = MASK_SOLID}

local bevelPoly = {
	{x = 0, y = 0}, {x = 0, y = 0}, {x = 0, y = 0}, {x = 0, y = 0},
	{x = 0, y = 0}, {x = 0, y = 0}, {x = 0, y = 0}, {x = 0, y = 0},
}

local function getEscMenu()
	local escape = _G.LD_3DEscape
	local esc = escape and escape.Menu
	if esc and esc.IsOpen and esc:IsOpen() then
		return esc
	end
	return nil
end

local function isEscThirdPerson()
	local esc = getEscMenu()
	return esc ~= nil and (esc.CameraLerp or 0) > 0.2
end

local function getRPName(ply)
	if not IsValid(ply) then return "" end
	if ply.getDarkRPVar then
		local rp = ply:getDarkRPVar("rpname")
		if isstring(rp) and rp ~= "" then return rp end
	end
	local nick = ply:Nick()
	if isstring(nick) and nick ~= "" then return nick end
	if ply.SteamName then return ply:SteamName() end
	return "Unknown"
end

--- Return the job label shown in the overlay for a Player.
local function getJobName(ply)
	if not IsValid(ply) then return "" end
	local teamId = ply:Team()
	if teamId == TEAM_CLASSED or teamId == TEAM_CLASSEDC then return "Classe D" end
	if teamId == TEAM_GardeC then return "Garde" end
	local job = ply.getDarkRPVar and ply:getDarkRPVar("job")
	if not isstring(job) or job == "" then
		job = team.GetName(teamId) or ""
	end
	if job == "Classe-D Contrebandier" or job == "Classe D Contrebandier" then
		return "Classe D"
	end
	return job
end

local function getViewRay()
	if viewValid then
		return viewOrigin, viewAng:Forward()
	end
	local me = LocalPlayer()
	if IsValid(me) then
		return me:EyePos(), me:EyeAngles():Forward()
	end
	return EyePos(), EyeAngles():Forward()
end

-- Cache the final camera after all CalcView hooks (Vector, Angle -> nil).
hook.Remove("CalcView", "LD.PlayerOverlay.CacheView")
hook.Add("RenderScene", "LD.PlayerOverlay.CacheView", function(pos, ang)
	viewOrigin = pos
	viewAng = ang
	viewValid = true
end)

local function getLookPlayer()
	local me = LocalPlayer()
	if not IsValid(me) or not me:Alive() then return nil end

	local maxDist = LD_PlayerOverlay.MaxDist or 400
	local origin, dir = getViewRay()
	local escMode = isEscThirdPerson()
	local allowSelf = escMode
	-- Esc camera faces the local player — looser cone
	local minDot = escMode and (LD_PlayerOverlay.EscAimDot or 0.55) or (LD_PlayerOverlay.AimDot or 0.92)

	targetTrace.start = origin
	targetTrace.endpos = origin + dir * maxDist
	targetTrace.filter = not allowSelf and me or nil
	local tr = util.TraceLine(targetTrace)

	local ent = tr.Entity
	if IsValid(ent) and ent:IsPlayer() and ent:Alive() and not ent:GetNoDraw() then
		if ent ~= me or allowSelf then
			return ent
		end
	end

	if not LD_PlayerOverlay.UseAimFallback and not escMode then return nil end

	local maxDistSqr = maxDist * maxDist
	local best, bestDot = nil, minDot
	for _, ply in player.Iterator() do
		if (ply == me and not allowSelf) or not ply:Alive() or ply:GetNoDraw() or ply:IsDormant() then
			continue
		end
		local his = ply:EyePos()
		if origin:DistToSqr(his) > maxDistSqr then continue end

		local to = his - origin
		local len = to:Length()
		if len < 1 then continue end
		local dot = dir:Dot(to / len)
		if dot < bestDot then continue end

		bestDot = dot
		best = ply
	end

	-- Esc: camera is built around local player — always fall back to self
	if not best and escMode then
		return me
	end

	return best
end

local function headWorldPos(ply)
	local bone = ply:LookupBone("ValveBiped.Bip01_Head1")
	if bone then
		local m = ply:GetBoneMatrix(bone)
		if m then
			return m:GetTranslation()
		end
	end
	return ply:EyePos()
end

-- Tag sits at head height, offset to the camera-facing side
local function tagWorldPos(ply, eye)
	local head = headWorldPos(ply)
	head.z = head.z + (LD_PlayerOverlay.OverlayZ or 0)

	-- Prefer the side opposite the camera (other side of the head)
	local side = ply:EyeAngles():Right()
	local toCam = eye - head
	toCam.z = 0
	if toCam:LengthSqr() > 1 then
		toCam:Normalize()
		if side:Dot(toCam) > 0 then
			side = -side
		end
	end

	return head + side * (LD_PlayerOverlay.OverlaySide or 11)
end

local function paintBevelRect(x, y, w, h, bevel, fill, border)
	local b = math.min(bevel or 6, math.floor(math.min(w, h) * 0.45))
	bevelPoly[1].x, bevelPoly[1].y = x + b, y
	bevelPoly[2].x, bevelPoly[2].y = x + w - b, y
	bevelPoly[3].x, bevelPoly[3].y = x + w, y + b
	bevelPoly[4].x, bevelPoly[4].y = x + w, y + h - b
	bevelPoly[5].x, bevelPoly[5].y = x + w - b, y + h
	bevelPoly[6].x, bevelPoly[6].y = x + b, y + h
	bevelPoly[7].x, bevelPoly[7].y = x, y + h - b
	bevelPoly[8].x, bevelPoly[8].y = x, y + b

	draw.NoTexture()
	surface.SetDrawColor(fill)
	surface.DrawPoly(bevelPoly)

	if border then
		surface.SetDrawColor(border)
		for i = 1, 8 do
			local a = bevelPoly[i]
			local n = bevelPoly[i % 8 + 1]
			surface.DrawLine(a.x, a.y, n.x, n.y)
		end
	end
end

local function paintNameChip(name, job)
	local UI = _G.LDUI
	local C = UI and UI.C
	if not C then return end

	surface.SetFont("LD.Body")
	local tw, th = surface.GetTextSize(name)
	local jw, jh = 0, 0
	if job and job ~= "" then
		surface.SetFont("LD.Caption")
		jw, jh = surface.GetTextSize(job)
	end

	local padX, padY = 12, 7
	local stripe = 3
	local gap = (jh > 0) and 2 or 0
	local bevel = LD_PlayerOverlay.OverlayBevel or 6
	local w = math.max(tw, jw) + padX * 2 + stripe + 4
	local h = th + jh + gap + padY * 2
	-- Anchor on left edge, vertically centered (extends sideways from the head)
	local x, y = 0, -h * 0.5

	paintBevelRect(x, y, w, h, bevel, C.card, C.border)
	surface.SetDrawColor(C.red)
	surface.DrawRect(x + 2, y + 7, stripe, h - 14)

	local textX = x + stripe + padX
	local nameY = y + padY
	draw.SimpleText(name, "LD.Body", textX, nameY, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	if jh > 0 then
		draw.SimpleText(job, "LD.Caption", textX, nameY + th + gap, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
end

--- Return whether the player's DarkRP job hides all overlay elements.
---@param ply Player
---@return boolean
function LD_PlayerOverlay.IsJobHidden(ply)
	local teamId = ply:Team()
	if teamId == TEAM_IA or teamId == TEAM_SCP079 then return true end

	local job = RPExtraTeams and RPExtraTeams[teamId]
	return job ~= nil and job.category == "Staff"
end

--- Return whether the player's DarkRP job hides the identity tag.
---@param ply Player
---@return boolean
local function isIdentityHidden(ply)
	if LD_PlayerOverlay.IsJobHidden(ply) then return true end

	local job = RPExtraTeams and RPExtraTeams[ply:Team()]
	return job ~= nil and job.category == "SCP"
end

local function updateTarget()
	local ply = getLookPlayer()
	if ply and isIdentityHidden(ply) then ply = nil end
	local want = ply and 1 or 0
	alpha = Lerp(FrameTime() * (LD_PlayerOverlay.FadeSpeed or 12), alpha, want)
	if ply then
		targetPly = ply
		shownName = getRPName(ply)
		shownJob = getJobName(ply)
	elseif alpha < 0.05 then
		targetPly = nil
		shownName = ""
		shownJob = ""
	end
end

hook.Add("Think", "LD.PlayerOverlay", function()
	updateTarget()
end)

hook.Add("PostDrawTranslucentRenderables", "LD.PlayerOverlay", function(depth, skybox)
	if LD_Cinematic and LD_Cinematic.IsHUDHidden and LD_Cinematic.IsHUDHidden() then return end
	if depth or skybox then return end
	if alpha < 0.02 or shownName == "" or not IsValid(targetPly) then return end
	if not targetPly:Alive() or isIdentityHidden(targetPly) then return end
	if not _G.LDUI then return end

	local eye = viewValid and viewOrigin or EyePos()
	local pos = tagWorldPos(targetPly, eye)
	local maxDist = (LD_PlayerOverlay.MaxDist or 400) + 120
	if eye:DistToSqr(pos) > maxDist * maxDist then return end

	local ang = (pos - eye):Angle()
	ang:RotateAroundAxis(ang:Up(), -90)
	ang:RotateAroundAxis(ang:Forward(), 90)

	local scale = LD_PlayerOverlay.OverlayScale or 0.055
	local escMode = isEscThirdPerson()

	if escMode then cam.IgnoreZ(true) end
	cam.Start3D2D(pos, ang, scale)
		surface.SetAlphaMultiplier(alpha)
		paintNameChip(shownName, shownJob)
		surface.SetAlphaMultiplier(1)
	cam.End3D2D()
	if escMode then cam.IgnoreZ(false) end
end)

hook.Add("HUDDrawTargetID", "LD.PlayerOverlay", function()
	return false
end)

