-- oink.industries
-- lua source: gamemodes/militaryrp/entities/weapons/mrp_gameroom_tool/cl_init.lua
include("shared.lua")

local UI = Paradox.UI
local R = UI.Renderer
local C = UI.Theme.colors
local MRPUI = ParadoxMRP.UI
local Tool = ParadoxMRP.GameRoomTool
local Action = Tool.Action

local BUSY_TIMEOUT = 6
local PANEL_ALPHA = 238
local HOOK_ID = "ParadoxMRP:GameRoomTool"

local colValid = Color(255, 255, 255, 190)
local colInvalid = Color(228, 86, 86, 155)
local colFootprint = Color(87, 220, 171)
local colHighlight = Color(222, 197, 139, 240)
local colPanel = Color(14, 20, 27, PANEL_ALPHA)

local selectedID
local yaw = 0
local movingEnt
local busyUntil = 0
local ghosts = {}
local ghostEntry
local noParts = {}
local menu

local traceResult = {}
local traceFilter = {}
local traceSpec = {
	start = Vector(),
	endpos = Vector(),
	filter = traceFilter,
	output = traceResult,
}
local ghostAng = Angle()

local function notify(ok, message)
	ParadoxMRP.Toast(message, ok and "success" or "error", 4, "Salle de jeu", "gameroom_tool")
end

local function isHoldingTool(ply)
	local wep = IsValid(ply) and ply:GetActiveWeapon()

	return IsValid(wep) and wep:GetClass() == Tool.WEAPON_CLASS
end

local function getSelected()
	local entry = selectedID and Tool.GetEntry(selectedID)
	if entry then return entry end

	for _, candidate in ipairs(Tool.Catalog) do
		if Tool.GetEntry(candidate.id) then
			selectedID = candidate.id

			return candidate
		end
	end
end

local function removeGhost()
	for _, ghost in ipairs(ghosts) do
		if IsValid(ghost) then
			ghost:Remove()
		end
	end

	ghosts = {}
	ghostEntry = nil
end

local function addGhost(model, skin, pos, ang)
	local ghost = ClientsideModel(model, RENDERGROUP_TRANSLUCENT)
	if not IsValid(ghost) then return end

	ghost:SetSkin(skin or 0)
	ghost:SetRenderMode(RENDERMODE_TRANSCOLOR)
	ghost:DrawShadow(false)
	ghost.localPos = pos
	ghost.localAng = ang
	ghosts[#ghosts + 1] = ghost
end

local function ensureGhost(entry)
	if ghostEntry == entry then return end

	removeGhost()
	ghostEntry = entry
	addGhost(entry.model, entry.skin, vector_origin, angle_zero)

	for _, part in ipairs(entry.parts or noParts) do
		addGhost(part.model, part.skin, part.pos, part.ang)
	end
end

local function aim(ply)
	local eye = ply:EyePos()

	traceSpec.start:Set(eye)
	traceSpec.endpos:Set(ply:GetAimVector())
	traceSpec.endpos:Mul(Tool.MAX_DIST)
	traceSpec.endpos:Add(eye)
	traceFilter[1] = ply
	traceFilter[2] = IsValid(movingEnt) and movingEnt or nil
	util.TraceLine(traceSpec)

	return traceResult
end

local function getAimed(tr)
	if IsValid(movingEnt) or not IsValid(tr.Entity) then return end

	local entry = Tool.GetEntryForEntity(tr.Entity)
	if entry then return tr.Entity, entry end
end

local function isPlaceable(tr)
	return tr.Hit and not tr.HitSky and tr.HitNormal.z > 0.7
end

local function rotate(delta)
	yaw = math.NormalizeAngle(yaw + delta)
	surface.PlaySound("ui/buttonrollover.wav")
end

local function send(action, writeBody)
	if busyUntil > CurTime() then
		notify(false, "Sauvegarde précédente en cours.")

		return
	end

	busyUntil = CurTime() + BUSY_TIMEOUT
	net.Start(Tool.NET_ACTION)
	net.WriteUInt(action, Tool.ACTION_BITS)
	writeBody()
	net.SendToServer()
end

local function writeTransform(tr)
	net.WriteFloat(tr.HitPos.x)
	net.WriteFloat(tr.HitPos.y)
	net.WriteFloat(tr.HitPos.z)
	net.WriteFloat(yaw)
end

net.Receive(Tool.NET_RESULT, function()
	local ok = net.ReadBool()
	local action = net.ReadUInt(Tool.ACTION_BITS)

	busyUntil = 0

	if ok and action == Action.MOVE then
		movingEnt = nil
	end

	surface.PlaySound(ok and "buttons/button14.wav" or "buttons/button10.wav")
	notify(ok, net.ReadString())
end)

local function stop()
	hook.Remove("PostDrawTranslucentRenderables", HOOK_ID)
	hook.Remove("PlayerBindPress", HOOK_ID)
	movingEnt = nil
	removeGhost()
end

local function drawPreview(isDepth, isSkybox)
	if isDepth or isSkybox then return end

	local ply = LocalPlayer()

	if not isHoldingTool(ply) or not ply:Alive() then
		stop()

		return
	end

	local tr = aim(ply)
	local aimed = getAimed(tr)

	if IsValid(aimed) then
		removeGhost()
		render.SetColorMaterial()
		render.DrawWireframeBox(aimed:GetPos(), aimed:GetAngles(), aimed:OBBMins(), aimed:OBBMaxs(), colHighlight, true)

		return
	end

	local entry = IsValid(movingEnt) and Tool.GetEntryForEntity(movingEnt) or getSelected()

	if not entry or not tr.Hit then
		removeGhost()

		return
	end

	ensureGhost(entry)
	ghostAng.y = yaw

	local valid = isPlaceable(tr)

	for _, ghost in ipairs(ghosts) do
		if IsValid(ghost) then
			local pos, ang = LocalToWorld(ghost.localPos, ghost.localAng, tr.HitPos, ghostAng)

			ghost:SetPos(pos)
			ghost:SetAngles(ang)
			ghost:SetColor(valid and colValid or colInvalid)
		end
	end

	render.SetColorMaterial()
	render.DrawWireframeBox(tr.HitPos, ghostAng, entry.mins, entry.maxs, valid and colFootprint or colInvalid, true)
end

local function onBind(ply, bind, pressed)
	if not pressed or (bind ~= "invprev" and bind ~= "invnext") then return end
	if vgui.CursorVisible() or not isHoldingTool(ply) then return end

	local step = ply:KeyDown(IN_SPEED) and Tool.YAW_FINE_STEP or Tool.YAW_STEP

	rotate(bind == "invprev" and step or -step)

	return true
end

local function start()
	hook.Add("PostDrawTranslucentRenderables", HOOK_ID, drawPreview)
	hook.Add("PlayerBindPress", HOOK_ID, onBind, HOOK_HIGH)
end

local function addRow(scroll, entry)
	local u = UI.Scale
	local row = UI.Create("DButton", scroll)
	row:Dock(TOP)
	row:DockMargin(0, 0, u(8), u(6))
	row:SetTall(u(40))
	row:SetFont(MRPUI.Font("meta"))
	row:SetText(entry.label)
	row.paradoxVariant = entry.id == selectedID and "primary" or "secondary"
	row.DoClick = function()
		selectedID = entry.id
		removeGhost()
		menu:Remove()
	end
end

local function openMenu()
	if IsValid(menu) then
		menu:Remove()
	end

	local u = UI.Scale
	menu = vgui.Create("DFrame")
	menu:SetSize(u(460), math.min(u(720), ScrH() * 0.85))
	menu:Center()
	menu:SetTitle("SALLE DE JEU · CHOISIR UN ÉLÉMENT")
	menu.lblTitle:SetFont(MRPUI.Font("meta"))
	menu:MakePopup()
	menu.Paint = function(_, w, h)
		R.Rect(0, 0, w, h, 0, colPanel)
		R.Outline(0, 0, w, h, 0, C.border, 1)
	end

	local scroll = UI.Create("DScrollPanel", menu)
	scroll:Dock(FILL)
	scroll:DockMargin(u(8), u(8), u(8), u(8))

	local category

	for _, entry in ipairs(Tool.Catalog) do
		if not Tool.GetEntry(entry.id) then continue end

		if entry.category ~= category then
			category = entry.category

			local title = UI.Create("DLabel", scroll)
			title:Dock(TOP)
			title:DockMargin(0, u(8), 0, u(6))
			title:SetFont(MRPUI.Font("section"))
			title:SetTextColor(C.text)
			title:SetText(category)
		end

		addRow(scroll, entry)
	end

	if category then return end

	local empty = UI.Create("DLabel", scroll)
	empty:Dock(TOP)
	empty:SetFont(MRPUI.Font("meta"))
	empty:SetTextColor(C.muted)
	empty:SetText("Aucun jeu n'est installé sur ce serveur.")
end

local function place(ply)
	local tr = aim(ply)
	local aimed = getAimed(tr)

	if IsValid(aimed) then
		send(Action.SAVE, function()
			net.WriteEntity(aimed)
		end)

		return
	end

	if not isPlaceable(tr) then
		notify(false, "Visez un sol plat, à moins de " .. Tool.MAX_DIST .. " unités.")

		return
	end

	if IsValid(movingEnt) then
		send(Action.MOVE, function()
			net.WriteEntity(movingEnt)
			writeTransform(tr)
		end)

		return
	end

	local entry = getSelected()
	if not entry then return end

	send(Action.SPAWN, function()
		net.WriteString(entry.id)
		writeTransform(tr)
	end)
end

local function pickOrChoose(ply)
	if IsValid(movingEnt) then
		movingEnt = nil

		return
	end

	local aimed = getAimed(aim(ply))

	if not IsValid(aimed) then
		openMenu()

		return
	end

	movingEnt = aimed
	yaw = math.NormalizeAngle(aimed:GetAngles().y)
end

local function askDelete(ply)
	local aimed, entry = getAimed(aim(ply))
	if not IsValid(aimed) then return end

	MRPUI.Confirm("Salle de jeu", "Retirer définitivement « " .. entry.label .. " » ?", function()
		if not IsValid(aimed) then return end

		send(Action.DELETE, function()
			net.WriteEntity(aimed)
		end)
	end)
end

local function run(wep, callback)
	local ply = wep:GetOwner()
	if not IsFirstTimePredicted() or ply ~= LocalPlayer() then return end

	if not Tool.CanManage(ply) then
		notify(false, "Permission " .. Tool.PRIVILEGE .. " requise.")

		return
	end

	callback(ply)
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.4)
	run(self, place)
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.4)
	run(self, pickOrChoose)
end

function SWEP:Reload()
	local ply = self:GetOwner()
	if not IsValid(ply) or not ply:KeyPressed(IN_RELOAD) then return end

	run(self, askDelete)
end

function SWEP:Deploy()
	if self:GetOwner() == LocalPlayer() then
		start()
	end

	return true
end

function SWEP:Holster()
	stop()

	return true
end

function SWEP:OnRemove()
	stop()
end

local HINT_AIM = "Clic G : Sauvegarder les réglages · Clic D : Déplacer · R : Retirer"
local HINT_MOVE = "Clic G : Reposer · Molette : Pivoter · Clic D : Annuler"
local HINT_PLACE = "Clic G : Poser · Molette : Pivoter (Maj : 1°) · Clic D : Choisir"

function SWEP:DrawHUD()
	if IsValid(menu) then return end

	local aimed, entry = getAimed(aim(LocalPlayer()))
	local hint = HINT_PLACE

	if aimed then
		hint = HINT_AIM
	elseif IsValid(movingEnt) then
		entry, hint = Tool.GetEntryForEntity(movingEnt), HINT_MOVE
	else
		entry = getSelected()
	end

	local u = UI.Scale
	local w, h = u(580), u(70)
	local x, y = (ScrW() - w) * 0.5, ScrH() - h - u(104)

	R.Rect(x, y, w, h, 0, colPanel)
	R.Outline(x, y, w, h, 0, C.border, 1)
	draw.SimpleText(entry and entry.label or "Aucun jeu installé", MRPUI.Font("action"), x + u(16), y + u(10), C.text)
	draw.SimpleText(yaw, MRPUI.Font("meta"), x + w - u(16), y + u(12), C.muted, TEXT_ALIGN_RIGHT)
	draw.SimpleText(hint, MRPUI.Font("meta"), x + u(16), y + u(42), C.muted)
end

