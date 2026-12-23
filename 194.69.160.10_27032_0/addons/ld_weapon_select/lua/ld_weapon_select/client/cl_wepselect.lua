-- oink.industries
-- lua source: addons/ld_weapon_select/lua/ld_weapon_select/client/cl_wepselect.lua
-- LD Weapon Select · client HUD (LDUI tokens, minimal chrome)
-- Role: replace HL2 CHudWeaponSelection with a clean vertical list.

LD_WepSelect = LD_WepSelect or {}

---@type table|nil
local UI = rawget(_G, "LDUI")
if not UI or not UI.S or not UI.C then
	MsgN("[ld_weapon_select] LDUI missing - addon idle")
	return
end

local S = UI.S
local C = UI.C
local MAT_BLUR = Material("pp/blurscreen")

local cvFast = CreateClientConVar("ld_wepselect_fast", "0", true, false, "Immediate weapon switch on select")

local SHOW_TIME = 1.75
local SWITCH_DELAY = 0.03
local FADE_IN = 0.12
local FADE_OUT = 0.18

local state = {
	show = false,
	selected = 1,
	nextSwitch = 0,
	lastInput = 0,
	alpha = 0,
	cache = {},
	nextPaintRefresh = 0,
}

-- Scratch colors mutated in Paint (no Color() alloc per frame)
local colBg = Color(0, 0, 0, 255)
local colBorder = Color(0, 0, 0, 255)
local colText = Color(0, 0, 0, 255)

--- Apply token + alpha into a scratch Color.
-- @param dst Color
-- @param src Color
-- @param a number
-- @return Color
local function tint(dst, src, a)
	dst.r, dst.g, dst.b, dst.a = src.r, src.g, src.b, a
	return dst
end

--- Sort weapons by Slot then SlotPos.
-- @param a Weapon
-- @param b Weapon
-- @return boolean
local function wepSort(a, b)
	if not IsValid(a) or not IsValid(b) then return false end
	local sa, sb = a.Slot or 0, b.Slot or 0
	if sa ~= sb then return sa < sb end
	return (a.SlotPos or 0) < (b.SlotPos or 0)
end

--- Rebuild LocalPlayer weapon cache (valid refs only).
-- @return nil
function LD_WepSelect.UpdateCache()
	local ply = LocalPlayer()
	local out = state.cache
	state.nextPaintRefresh = RealTime() + 0.1
	local count = 0
	if not IsValid(ply) then
		for i = #out, 1, -1 do out[i] = nil end
		return
	end
	for _, wep in ipairs(ply:GetWeapons()) do
		if IsValid(wep) then
			count = count + 1
			out[count] = wep
		end
	end
	for i = #out, count + 1, -1 do out[i] = nil end
	table.sort(out, wepSort)
end

--- Open selector; seed selection to active weapon on first open.
-- @return boolean Whether selection input is allowed.
function LD_WepSelect.Enable()
	if input.IsKeyDown(KEY_E) or input.IsMouseDown(MOUSE_RIGHT) then return false end

	local wasHidden = not state.show
	state.show = true
	state.lastInput = CurTime()

	if not wasHidden then return true end

	LD_WepSelect.UpdateCache()
	local active = LocalPlayer():GetActiveWeapon()
	local idx = 1
	for i, wep in ipairs(state.cache) do
		if wep == active then
			idx = i
			break
		end
	end
	state.selected = idx
	return true
end

--- Hide selector.
-- @return nil
function LD_WepSelect.Disable()
	state.show = false
end

--- Select index and optionally fast-switch.
-- @param idx number
-- @return nil
function LD_WepSelect.DoSelect(idx)
	LD_WepSelect.UpdateCache()
	local n = #state.cache
	if n < 1 then return end
	state.selected = math.Clamp(math.floor(idx), 1, n)
	state.lastInput = CurTime()
	if cvFast:GetBool() then
		LD_WepSelect.Confirm(true)
	end
end

--- Cycle to next weapon in cache.
-- @return nil
function LD_WepSelect.SelectNext()
	if state.nextSwitch > CurTime() then return end
	if not LD_WepSelect.Enable() then return end
	LD_WepSelect.UpdateCache()
	local n = #state.cache
	if n < 1 then return end
	local s = state.selected + 1
	if s > n then s = 1 end
	LD_WepSelect.DoSelect(s)
	state.nextSwitch = CurTime() + SWITCH_DELAY
end

--- Cycle to previous weapon in cache.
-- @return nil
function LD_WepSelect.SelectPrev()
	if state.nextSwitch > CurTime() then return end
	if not LD_WepSelect.Enable() then return end
	LD_WepSelect.UpdateCache()
	local n = #state.cache
	if n < 1 then return end
	local s = state.selected - 1
	if s < 1 then s = n end
	LD_WepSelect.DoSelect(s)
	state.nextSwitch = CurTime() + SWITCH_DELAY
end

--- Jump to first weapon in HL2 slot (1-based bind -> 0-based Slot).
-- Cycles within slot if already on that slot.
-- @param slot number 1..6+
-- @return nil
function LD_WepSelect.SelectSlot(slot)
	if not slot then return end
	if not LD_WepSelect.Enable() then return end
	LD_WepSelect.UpdateCache()
	local targetSlot = slot - 1
	local indices = {}
	for i, wep in ipairs(state.cache) do
		if (wep.Slot or 0) == targetSlot then
			indices[#indices + 1] = i
		end
	end
	if #indices < 1 then return end

	local cur = state.selected
	local pick = indices[1]
	for j, i in ipairs(indices) do
		if i == cur then
			pick = indices[j + 1] or indices[1]
			break
		elseif i > cur then
			pick = i
			break
		end
	end

	LD_WepSelect.DoSelect(pick)
	state.nextSwitch = CurTime() + SWITCH_DELAY
end

--- Confirm selection via input.SelectWeapon.
-- @param keepOpen boolean|nil
-- @return nil
function LD_WepSelect.Confirm(keepOpen)
	if not keepOpen then
		LD_WepSelect.Disable()
	end
	local wep = state.cache[state.selected]
	if IsValid(wep) then
		input.SelectWeapon(wep)
	end
end

--- Whether +attack should be swallowed (confirm instead of fire).
-- @return boolean
function LD_WepSelect.PreventAttack()
	return state.show and not cvFast:GetBool()
end

--- Resolve display name for a weapon.
-- @param wep Weapon
-- @return string
local function wepName(wep)
	if not IsValid(wep) then return "..." end
	local name = wep:GetPrintName()
	if not isstring(name) or name == "" then
		name = wep.PrintName
	end
	if isstring(name) and name ~= "" then
		local phrase = language.GetPhrase(name)
		if isstring(phrase) and phrase ~= "" then return phrase end
		return name
	end
	return wep:GetClass() or "..."
end

--- Format primary ammo; nil if ammo data is unavailable or has no clip.
-- @param wep Weapon
-- @return string|nil
-- @return boolean|nil empty
local function wepAmmo(wep)
	if not IsValid(wep) then return nil end
	if not isfunction(wep.Clip1) or not isfunction(wep.GetPrimaryAmmoType)
		or not isfunction(wep.GetOwner) then return nil end
	local clip = wep:Clip1()
	if not isnumber(clip) or clip ~= clip or clip < 0 or clip == math.huge then return nil end
	local ammoType = wep:GetPrimaryAmmoType()
	if not isnumber(ammoType) or ammoType ~= ammoType or ammoType < 0
		or ammoType == math.huge then return nil end
	local owner = wep:GetOwner()
	if not IsValid(owner) or not isfunction(owner.GetAmmoCount) then return nil end
	local reserve = owner:GetAmmoCount(ammoType)
	if not isnumber(reserve) or reserve ~= reserve or reserve < 0
		or reserve == math.huge then return nil end
	return string.format("%i + %02i", clip, reserve), clip == 0 and reserve == 0
end

--- Paint blur clipped to a screen rect (single pass).
-- @param x number
-- @param y number
-- @param w number
-- @param h number
-- @return nil
local function paintBlurRect(x, y, w, h)
	local sw, sh = ScrW(), ScrH()
	render.SetScissorRect(x, y, x + w, y + h, true)
	surface.SetMaterial(MAT_BLUR)
	surface.SetDrawColor(255, 255, 255, 255)
	MAT_BLUR:SetFloat("$blur", 1.15)
	MAT_BLUR:Recompute()
	render.UpdateScreenEffectTexture()
	surface.DrawTexturedRect(0, 0, sw, sh)
	render.SetScissorRect(0, 0, 0, 0, false)
end

--- Draw one weapon row.
-- @param x number
-- @param y number
-- @param w number
-- @param h number
-- @param wep Weapon
-- @param active boolean
-- @param alpha number 0-255
-- @return nil
local function paintRow(x, y, w, h, wep, active, alpha)
	local bg = active and C.raised or C.card
	local border = active and C.borderHover or C.border
	local r = S(4)
	local ba = math.floor((bg.a or 210) * alpha / 255)
	local boa = math.floor((border.a or 14) * alpha / 255)

	draw.RoundedBox(r, x, y, w, h, tint(colBg, bg, ba))

	surface.SetDrawColor(border.r, border.g, border.b, boa)
	surface.DrawOutlinedRect(x, y, w, h, 1)

	if active then
		local barW = S(2)
		surface.SetDrawColor(C.red.r, C.red.g, C.red.b, alpha)
		surface.DrawRect(x, y + S(4), barW, h - S(8))
	end

	local pad = S(10)
	local slotStr = tostring((wep.Slot or 0) + 1)
	local ta = alpha
	local slotX = x + pad + (active and S(6) or 0)

	draw.SimpleText(slotStr, "LD.Caption", slotX, y + h * 0.5, tint(colText, C.muted, ta), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local nameX = x + pad + S(18) + (active and S(6) or 0)
	local iconSize = S(28)
	local icon = wep.WepSelectIcon
	local iconIsMaterial = type(icon) == "IMaterial"
	if isnumber(icon) or iconIsMaterial then
		surface.SetDrawColor(255, 255, 255, ta)
		if iconIsMaterial then
			surface.SetMaterial(icon)
		else
			surface.SetTexture(icon)
		end
		surface.DrawTexturedRect(nameX, y + (h - iconSize * 0.5) * 0.5, iconSize, iconSize * 0.5)
		nameX = nameX + iconSize + S(6)
	end

	draw.SimpleText(wepName(wep), "LD.Body", nameX, y + h * 0.5, tint(colText, C.text, ta), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local ammo, empty = wepAmmo(wep)
	if ammo then
		local ac = empty and C.red or C.muted
		draw.SimpleText(ammo, "LD.Mono", x + w - pad, y + h * 0.5, tint(colBorder, ac, ta), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
end

--- Max visible rows that fit in ~half screen height.
-- @param rowH number
-- @param gap number
-- @return number at least 1
local function maxVisibleRows(rowH, gap)
	local budget = math.floor(ScrH() * 0.55) - S(48) - S(32)
	local step = rowH + gap
	if step < 1 then return 1 end
	return math.max(1, math.floor((budget + gap) / step))
end

--- Compute first visible index so selection stays in view (prefer middle).
-- @param n number total weapons
-- @param selected number
-- @param visible number max rows on screen
-- @return number firstIndex 1-based
local function windowStart(n, selected, visible)
	if n <= visible then return 1 end
	local half = math.floor((visible - 1) * 0.5)
	local start = selected - half
	if start < 1 then start = 1 end
	if start + visible - 1 > n then
		start = n - visible + 1
	end
	return start
end

--- Paint full selector (bottom-right stack, clipped window if overflow).
-- @return nil
local function paint()
	local a = state.alpha
	if a < 1 then return end

	-- Selection inputs still refresh immediately; the visible inventory is polled at 10 Hz.
	if RealTime() >= state.nextPaintRefresh then LD_WepSelect.UpdateCache() end
	local weps = state.cache
	local n = #weps
	if n < 1 then return end

	if state.selected > n then state.selected = n end

	local rowH = S(36)
	local gap = S(6)
	local width = math.Clamp(S(300), 220, math.floor(ScrW() * 0.35))
	local margin = S(16)
	local visible = maxVisibleRows(rowH, gap)
	local start = windowStart(n, state.selected, visible)
	local count = math.min(visible, n - start + 1)
	local totalH = count * rowH + math.max(0, count - 1) * gap
	local aboveN = start - 1
	local belowN = n - (start + count - 1)
	local topHint = aboveN > 0 and S(14) or 0
	local botHint = belowN > 0 and S(14) or 0
	local shellH = totalH + topHint + botHint
	local x = ScrW() - width - margin
	local y = ScrH() - shellH - margin - S(48)
	local pad = S(4)

	paintBlurRect(x - pad, y - pad, width + pad * 2, shellH + pad * 2)

	draw.RoundedBox(S(6), x - pad, y - pad, width + pad * 2, shellH + pad * 2, tint(colBg, C.surface, math.floor(180 * a / 255)))

	surface.SetDrawColor(C.border.r, C.border.g, C.border.b, math.floor((C.border.a or 14) * a / 255))
	surface.DrawOutlinedRect(x - pad, y - pad, width + pad * 2, shellH + pad * 2, 1)

	if aboveN > 0 then
		draw.SimpleText(
			string.format("+%d", aboveN),
			"LD.Caption",
			x + width * 0.5,
			y + topHint * 0.5,
			tint(colText, C.dim, a),
			TEXT_ALIGN_CENTER,
			TEXT_ALIGN_CENTER
		)
	end

	local cy = y + topHint
	for i = start, start + count - 1 do
		local wep = weps[i]
		if IsValid(wep) then
			paintRow(x, cy, width, rowH, wep, i == state.selected, a)
		end
		cy = cy + rowH + gap
	end

	if belowN > 0 then
		draw.SimpleText(
			string.format("+%d", belowN),
			"LD.Caption",
			x + width * 0.5,
			y + topHint + totalH + botHint * 0.5,
			tint(colText, C.dim, a),
			TEXT_ALIGN_CENTER,
			TEXT_ALIGN_CENTER
		)
	end
end

hook.Add("HUDShouldDraw", "LD_WepSelect.HideStock", function(name)
	if name == "CHudWeaponSelection" then return false end
end)

hook.Add("PlayerBindPress", "LD_WepSelect.Binds", function(ply, bind, pressed)
	if not IsValid(ply) or ply ~= LocalPlayer() then return end
	if ply:IsTyping() then return end
	if gui.IsConsoleVisible() or gui.IsGameUIVisible() then return end

	if bind == "invnext" and pressed then
		LD_WepSelect.SelectNext()
		return true
	elseif bind == "invprev" and pressed then
		LD_WepSelect.SelectPrev()
		return true
	elseif bind == "+attack" then
		if LD_WepSelect.PreventAttack() then
			if not pressed then
				LD_WepSelect.Confirm(false)
			end
			return true
		end
	elseif string.sub(bind, 1, 4) == "slot" and pressed then
		local idx = tonumber(string.sub(bind, 5))
		if idx then
			LD_WepSelect.SelectSlot(idx)
			return true
		end
	end
end)

hook.Add("Think", "LD_WepSelect.Think", function()
	local target = state.show and 255 or 0
	local rate = state.show and (255 / FADE_IN) or (255 / FADE_OUT)
	local ft = FrameTime()
	if state.alpha < target then
		state.alpha = math.min(target, state.alpha + rate * ft)
	elseif state.alpha > target then
		state.alpha = math.max(target, state.alpha - rate * ft)
	end

	if state.show and (CurTime() - state.lastInput) > SHOW_TIME then
		LD_WepSelect.Disable()
	end
end)

hook.Add("HUDPaint", "LD_WepSelect.Paint", function()
	paint()
end)

