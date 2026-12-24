-- oink.industries
-- lua source: addons/ld_armurerie/lua/ld_armurerie/client/cl_armurerie.lua
-- LockDown Armurerie - client: net, locker label, issue menu (LDUI)
if not CLIENT then return end

local NET = LDArmory.NET
local S = function(value) return LDUI.S(value) end
local C = LDUI.C
local floor, max = math.floor, math.max
local noop = function() end

LDArmory.CanEditLocal = LDArmory.CanEditLocal or false
LDArmory.Cooldowns = LDArmory.Cooldowns or {}
LDArmory.ForcedAccess = LDArmory.ForcedAccess or false
LDArmory.BreakInUntil = LDArmory.BreakInUntil or 0

local ACCENTS = {
	secu = C.dept.secu, recherche = C.dept.recherche, logistique = C.dept.logistique, admin = C.dept.admin,
	classd = C.classD, fim = C.fim, ic = C.ic, staff = C.staffAccent,
}

-- Accent color of an armory department key.
-- @param key string|nil
-- @return Color
function LDArmory.Accent(key)
	return ACCENTS[key] or C.dept.secu
end

-- Short French duration ("45 s", "5 min", "1 h 30").
-- @param seconds number
-- @return string
function LDArmory.Duration(seconds)
	seconds = math.floor(seconds)
	if seconds < 60 then return seconds .. " s" end
	if seconds < 3600 then
		local m, s = floor(seconds / 60), seconds % 60
		return s > 0 and string.format("%d min %02d", m, s) or (m .. " min")
	end
	local h, m = floor(seconds / 3600), floor(seconds % 3600 / 60)
	return m > 0 and string.format("%d h %02d", h, m) or (h .. " h")
end

---------------------------------------------------------------------------
-- Net
---------------------------------------------------------------------------

local function readCooldowns()
	local armoryId = net.ReadString()
	local prefix = armoryId .. "/"
	for key in pairs(LDArmory.Cooldowns) do
		if string.sub(key, 1, #prefix) == prefix then LDArmory.Cooldowns[key] = nil end
	end
	for _ = 1, net.ReadUInt(8) do
		local itemId = net.ReadString()
		LDArmory.Cooldowns[LDArmory.Key(armoryId, itemId)] = CurTime() + net.ReadUInt(17)
	end
	local breakin = net.ReadUInt(17)
	LDArmory.BreakInUntil = breakin > 0 and (CurTime() + breakin) or 0
end

net.Receive(NET.CONFIG, function()
	local size = net.ReadUInt(32)
	local data = net.ReadData(size)
	local canEdit = net.ReadBool()
	local json = util.Decompress(data)
	local raw = json and util.JSONToTable(json)
	if not istable(raw) then return end
	LDArmory.Config = LDArmory.Sanitize(raw)
	LDArmory.CanEditLocal = canEdit
	hook.Run("LDArmory.ConfigUpdated")
end)

net.Receive(NET.OPEN, function()
	local ent = net.ReadEntity()
	local editorOnly = net.ReadBool()
	LDArmory.ForcedAccess = net.ReadBool() and not editorOnly
	readCooldowns()
	LDArmory.OpenMenu(ent, editorOnly)
end)

net.Receive(NET.STATE, function()
	LDArmory.ForcedAccess = net.ReadBool()
	readCooldowns()
end)

net.Receive(NET.NOTIFY, function()
	local text = net.ReadString()
	local kind = net.ReadString()
	if LDUI.Toast then LDUI.Toast(text, kind) else chat.AddText(C.text, text) end
end)

local function requestConfig()
	net.Start(NET.REQUEST)
	net.SendToServer()
end

hook.Add("InitPostEntity", "LDArmory.Request", requestConfig)
if IsValid(LocalPlayer()) then timer.Simple(0, requestConfig) end

concommand.Add("ld_armurerie_editor", function()
	net.Start(NET.EDIT)
	net.SendToServer()
end)

---------------------------------------------------------------------------
-- Locker label (3D2D, called by the entity)
---------------------------------------------------------------------------

-- Draw a floating world label; units are 3D2D pixels (not LDUI.S).
-- @param overline string
-- @param name string
-- @param accent Color
-- @param hint string|nil right caption (default [E] ACCEDER)
function LDArmory.PaintWorldLabel(overline, name, accent, hint)
	surface.SetFont("LD.Display")
	local tw = surface.GetTextSize(name)
	local w, h = max(tw + 90, 340), 104
	local x = -floor(w * 0.5)
	LDUI.PaintBevel(x, 0, w, h, 16, C.surface, C.borderHover)
	surface.SetDrawColor(accent)
	surface.DrawRect(x + 18, 22, 4, h - 44)
	draw.SimpleText(overline, "LD.Overline", x + 38, 22, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	draw.SimpleText(hint or "[E]  ACCEDER", "LD.Caption", x + w - 22, 22, C.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
	draw.SimpleText(name, "LD.Display", x + 38, 40, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

-- Label of an armory access point (3D2D plaque). Title is always ARMURERIE (not the dept name).
-- @param ent Entity
function LDArmory.PaintLockerLabel(ent)
	local armory = LDArmory.GetPointArmory()
	local ply = LocalPlayer()
	local hint = "[E]  ACCEDER"
	if IsValid(ply) and not LDArmory.HasAccessCard(ply) and not LDArmory.HasProtocolAccess(ply) then
		hint = LDArmory.HasLockpick(ply) and "[E] / CLIC  LOCKPICK" or "CARTE / LOCKPICK"
	end
	LDArmory.PaintWorldLabel("ACCES", armory and "ARMURERIE" or "NON CONFIGUREE", LDArmory.Accent(armory and armory.dept), hint)
end

---------------------------------------------------------------------------
-- Menu (shop: cl_shop.lua plein ecran, editor: cl_editor.lua LDUI)
---------------------------------------------------------------------------

-- Open the armory editor frame (staff).
-- @param ent Entity|NULL locker
local function openEditorFrame(ent)
	if IsValid(LDArmory._frame) then LDArmory._frame:Close() end
	local armory = IsValid(ent) and LDArmory.GetPointArmory() or nil
	local frame = LDUI.Frame({
		title = "CONFIGURATION // ARMURERIES",
		overline = "ARMURERIE // EDITION",
		accent = LDArmory.Accent(armory and armory.dept),
		wFrac = 0.8, hFrac = 0.8,
		minW = 1100, minH = 640, maxW = 1800, maxH = 1000,
		bevel = true,
		footerH = 0,
	})
	LDArmory._frame = frame
	local body = vgui.Create("DPanel", frame._content)
	body:Dock(FILL)
	body.Paint = noop
	if LDArmory.BuildEditor then
		local page = LDArmory.BuildEditor(body, frame, ent)
		frame._onConfig = function()
			if IsValid(page) and page._onConfig then page._onConfig() end
		end
	end
	return frame
end

-- Open the armory menu (shop fullscreen, or editor only).
-- @param ent Entity|NULL locker (NULL = editor only)
-- @param editorOnly boolean
function LDArmory.OpenMenu(ent, editorOnly)
	local canEdit = LDArmory.CanEditLocal
	if editorOnly then
		LDArmory.ForcedAccess = false
		if not canEdit then return end
		if IsValid(LDArmory._shop) then LDArmory._shop:Remove() end
		return openEditorFrame(ent)
	end

	local armory = IsValid(ent) and LDArmory.GetPointArmory() or nil
	if LDArmory.OpenShop then
		return LDArmory.OpenShop(ent, armory, LDArmory.ForcedAccess)
	end
end

hook.Add("LDArmory.ConfigUpdated", "LDArmory.Menu", function()
	local frame = LDArmory._frame
	if IsValid(frame) and frame._onConfig then frame._onConfig() end

	local shop = LDArmory._shop
	if IsValid(shop) then
		local ent = shop._ent
		local armory = IsValid(ent) and LDArmory.GetPointArmory() or nil
		-- Rebuild shop when config changes while open.
		if LDArmory.OpenShop then LDArmory.OpenShop(ent, armory, shop._forced) end
	end
end)

