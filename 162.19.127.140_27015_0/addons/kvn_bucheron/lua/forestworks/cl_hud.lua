-- oink.industries
-- lua source: addons/kvn_bucheron/lua/forestworks/cl_hud.lua





local FW = ForestWorks

FW.HUD = FW.HUD or {}
local HUD = FW.HUD

local TARGETS = {
	fw_tree = true,
	fw_fallen_tree = true,
	fw_log = true,
	fw_plank_bundle = true,
	fw_log_cart = true,
	fw_sawmill = true,
	fw_workbench = true,
	fw_sapling_station = true,
	fw_wood_buyer = true,
	fw_log_buyer = true,
	fw_sapling = true,
	fw_product = true,
	fw_generator = true,
	fw_refiner = true,
	fw_conveyor = true,
	fw_log_deck = true,
	fw_sawline = true,
	fw_planter = true,
	fw_trailer = true,
}

local focus, focusDistance, focusNext = nil, math.huge, 0
local cut, cutDistance = nil, math.huge

local function isCutTarget(ent)
	if not IsValid(ent) then return false end

	local class = ent:GetClass()

	return class == "fw_tree" or class == "fw_fallen_tree"
end

function HUD.Focus()
	local now = RealTime()
	if now < focusNext then return focus, focusDistance end

	focusNext = now + 0.1
	focus, focusDistance = nil, math.huge
	cut, cutDistance = nil, math.huge

	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() then return focus, focusDistance end

	if not FW.CanHandleWood(ply) then return focus, focusDistance end

	local cfg = FW.Config.Harvest
	local start = EyePos()
	local range = math.max(cfg.HaloDistance, cfg.InfoDistance)

	local tr = util.TraceLine({
		start = start, endpos = start + EyeAngles():Forward() * range,
		filter = ply, mask = MASK_SHOT_HULL,
	})

	if IsValid(tr.Entity) and TARGETS[tr.Entity:GetClass()] then
		focus, focusDistance = tr.Entity, start:Distance(tr.HitPos)
	end

	local wep = ply:GetActiveWeapon()


	if not IsValid(focus) or FW.HandLogOver[focus:GetClass()] then
		local log = FW.AimedHandLog(ply)
		if IsValid(log) then focus, focusDistance = log, start:Distance(log:NearestPoint(start)) end
	end

	if IsValid(wep) and wep.IsForestWorksTool then

		if IsValid(tr.Entity) and not isCutTarget(tr.Entity) then
			tr = util.TraceLine({
				start = start, endpos = start + EyeAngles():Forward() * range,
				filter = FW.CutFilter(ply), mask = MASK_SHOT_HULL,
			})
		end

		if isCutTarget(tr.Entity) then cut, cutDistance = tr.Entity, start:Distance(tr.HitPos) end
	end

	return focus, focusDistance
end


function HUD.CutTarget()
	HUD.Focus()

	return cut, cutDistance
end




hook.Add("PreDrawHalos", "ForestWorks.Halo", function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local wep = ply:GetActiveWeapon()
	if not IsValid(wep) or not wep.IsForestWorksTool then return end

	local ent, distance = HUD.CutTarget()
	if not IsValid(ent) or distance > FW.Config.Harvest.HaloDistance then return end

	local pieces = ent.HaloEntities and ent:HaloEntities()
	if not pieces or #pieces == 0 then return end

	local near = distance <= FW.Config.Harvest.HitRange + 15

	halo.Add(pieces, FW.UI.Color(near and "Accent" or "Wood"), 1, 1, 1, true, false)
end)







local hints = {}

function hints.fw_tree(ent, key)
	local species = ent:GetSpecies()
	if not FW.SpeciesData(species) then return end

	return {
		icon = "ui_tree",
		title = FW.SpeciesName(species),
		sub = FW.L("hud_tree_detail", ent:GetQuality(), FW.L("state_" .. math.Clamp(ent:GetStage(), 1, 3))),
		progress = ent:GetTreeHealth() / math.max(1, ent:GetMaxTreeHealth()),

		keys = {},
	}
end

function hints.fw_fallen_tree(ent)
	if not ent:GetLanded() then return end

	return {
		icon = "ui_axe",
		title = FW.L("hud_fallen", FW.SpeciesName(ent:GetSpecies()), ent:ZonesLeft()),
		sub = FW.L("hud_use_fallen"),
	}
end

function hints.fw_log(ent, key)
	local species = ent:GetSpecies()
	if not FW.SpeciesData(species) then return end

	return {
		icon = "item_log_" .. species,

		title = FW.L("hud_log_title"),
		sub = ent:GetDefect() ~= "" and FW.L("hud_quality_defect", ent:GetQuality(), FW.L("defect_" .. ent:GetDefect())) or FW.L("hud_quality", ent:GetQuality()),
		keys = FW.HandLog(ent) and not FW.IsCarrying(LocalPlayer()) and { { key, FW.L("hud_use_log") } } or nil,
	}
end

function hints.fw_plank_bundle(ent, key)
	local item = ent:GetItemID()

	return {
		icon = FW.UI.ItemIcon(item),

		title = FW.L(FW.Items[item] and FW.Items[item].kind == "plank_refined" and "hud_refined_title" or "hud_planks_title"),

		sub = FW.L(ent:GetPlankCount() < FW.Config.Limits.BundleSize and "hud_quality_started" or "hud_quality", ent:GetQuality()),
		keys = FW.HandLog(ent) and not FW.IsCarrying(LocalPlayer()) and { { key, FW.L("hud_use_log") } } or nil,
	}
end

function hints.fw_log_cart(ent, key, ply)
	local hint = {
		icon = "ui_cart",
		title = FW.L("ent_cart"),
		sub = FW.L("cart_contents", ent:GetLoadCount(), ent:GetMaxCount(), ent:GetLoadWeight(), ent:GetMaxWeight()),
	}


	if FW.IsPulling(ply) then
		return nil
	elseif FW.IsCarrying(ply) then
		hint.keys = { { key, FW.L("hud_use_cart_load") } }
	elseif ent:HandleAimed(ply) then
		hint.keys = { { key, FW.L("hud_cart_pull") } }
	elseif ent:GetLoadCount() > 0 then
		hint.keys = { { key, FW.L("hud_cart_unload_cap") }, { key .. " · " .. FW.L("hud_cart_handle"), FW.L("hud_cart_pull") } }
	else
		hint.keys = { { key .. " · " .. FW.L("hud_cart_handle"), FW.L("hud_cart_pull") } }
	end

	return hint
end

local function station(name, icon)
	return function(_, key)
		return { icon = icon, title = FW.L(name), keys = { { key, FW.L("hud_use_station") } } }
	end
end

hints.fw_sawmill = station("ent_sawmill", "ui_blade")
hints.fw_workbench = station("ent_workbench", "ui_hammer")
hints.fw_sapling_station = station("ent_sapling_station", "ui_leaf")
hints.fw_wood_buyer = station("ent_buyer", "ui_coin")
hints.fw_log_buyer = station("ent_log_buyer", "ui_tree")
hints.fw_refiner = station("ent_refiner", "ui_star")

function hints.fw_generator(ent, key)
	local fuel = ent:GetFuel() / math.max(1, FW.Config.Generator.Tank)

	return {
		icon = "ui_bolt",
		title = FW.L("ent_generator"),
		sub = FW.L("hud_generator", math.floor(fuel * 100 + 0.5), ent:GetLinks()),
		progress = fuel,
		keys = { { key, FW.L("hud_use_cable") }, { FW.L("key_shift") .. " + " .. key, FW.L("hud_use_tablet") } },
	}
end

function hints.fw_conveyor(ent, key, ply)
	local count = 0
	for _ in string.gmatch(ent:GetLoad(), "%d+:%d+") do count = count + 1 end

	return {
		icon = "ui_cart",
		title = FW.L("ent_conveyor"),
		sub = FW.L("panel_load", count, FW.Config.Conveyor.Capacity),
		keys = { { key, FW.L(FW.IsCarrying(ply) and "hud_use_conveyor_load" or "hud_use_station") } },
	}
end

function hints.fw_log_deck(ent, key, ply)
	return {
		icon = "ui_cart",
		title = FW.L("ent_log_deck"),
		sub = FW.L("panel_load", #ent:LoadList(), ent:ClientCapacity()),
		progress = #ent:LoadList() / math.max(1, ent:ClientCapacity()),
		keys = { { key, FW.L(FW.IsCarrying(ply) and "hud_use_deck_load" or "hud_use_station") } },
	}
end

function hints.fw_sawline(ent, key, ply)
	local count = 0
	for _ in string.gmatch(ent:GetLoad(), "%d+:%d+:l:%d+") do count = count + 1 end

	return {
		icon = "ui_blade",
		title = FW.L("ent_sawline"),
		sub = FW.L("panel_load", count, ent:ClientCapacity()),
		progress = count / math.max(1, ent:ClientCapacity()),
		keys = { { key, FW.L(FW.IsCarrying(ply) and "hud_use_deck_load" or "hud_use_station") } },
	}
end

function hints.fw_trailer(ent, key, ply)
	local hint = {
		icon = "ui_cart",
		title = FW.L("ent_trailer"),
		sub = FW.L("cart_contents", ent:GetLoadCount(), ent:GetMaxCount(), ent:GetLoadWeight(), ent:GetMaxWeight()),
	}

	if FW.IsCarrying(ply) then
		hint.keys = { { key, FW.L("hud_use_cart_load") } }
	else

		if ent:IsLoose() then hint.sub = hint.sub .. " · " .. FW.L("trailer_loose") end

		hint.keys = {
			{ key, FW.L("trailer_" .. ent:NextStep()) },
			{ FW.L("key_shift") .. " + " .. key, FW.L("hud_use_cart_menu") },
		}
	end

	return hint
end

function hints.fw_planter(ent, key)
	local near, _, marked = FW.Plant.MarkNear(LocalPlayer())

	if near == ent then
		return { icon = "item_tree_" .. marked, title = FW.L("plant_mark_title", FW.SpeciesName(marked)), keys = { { key, FW.L("plant_action") } } }
	end

	local growing, trees = ent:Summary()

	return {
		icon = "ui_leaf",
		title = FW.L("ent_planter"),
		sub = FW.L("panel_planter", growing, trees),
		keys = { { key, FW.L("hud_use_station") } },
	}
end

function hints.fw_sapling(ent, key)
	local percent = ent:GetGrowthPercent()

	return {
		icon = "ui_leaf",
		title = FW.L("hud_sapling", FW.SpeciesName(ent:GetSpecies()), percent),
		progress = percent / 100,
		keys = { { key, FW.L("hud_use_sapling") } },
	}
end

function hints.fw_product(ent, key, ply)
	local recipe = FW.Recipes[ent:GetRecipeID()]
	local hint = { icon = recipe and recipe.icon, title = FW.L("recipe_" .. ent:GetRecipeID()) }

	if ent:GetFWOwner() == ply then hint.keys = { { key, FW.L("hud_use_product") } } end

	return hint
end


local CARD_MAX = 560

local function drawCard(hint, top)
	local UI = FW.UI
	local D = FW.D
	local s = UI.Scale
	local keys = hint.keys or {}
	local iconSpace = hint.icon and s(54) or 0
	local maxWidth = math.min(s(CARD_MAX), ScrW() - s(40))

	local textWidth = UI.TextWidth(hint.title, "FW.HUD")
	if hint.sub then textWidth = math.max(textWidth, UI.TextWidth(hint.sub, "FW.Small")) end

	local keysWidth = 0


	local orWidth = UI.TextWidth(FW.L("key_or"), "FW.Small") + s(12)

	for _, pair in ipairs(keys) do
		local caps = istable(pair[1]) and pair[1] or nil
		if caps then
			for i, cap in ipairs(caps) do keysWidth = keysWidth + math.max(s(26), UI.TextWidth(cap, "FW.Num") + s(14)) + (i > 1 and orWidth or 0) end
		else
			keysWidth = keysWidth + math.max(s(26), UI.TextWidth(pair[1], "FW.Num") + s(14))
		end
		keysWidth = keysWidth + s(8) + UI.TextWidth(pair[2], "FW.Small") + s(18)
	end

	local width = math.min(maxWidth, math.max(s(240), textWidth + iconSpace + s(32), keysWidth + s(12)))
	local head = s(hint.sub and 64 or 52)
	local height = head + (#keys > 0 and s(42) or 0) + (hint.progress and s(12) or 0)
	local x = math.floor((ScrW() - width) / 2)
	local textX = x + s(16) + iconSpace
	local room = x + width - s(16) - textX

	D.Ombre(x, top, width, height, "carte", 130)
	D.Boite(x, top, width, height, s(UI.R_CARD), D.PROFOND, 250)
	D.Filet(x, top, width, height, s(UI.R_CARD), D.MENTHE, 40)

	if hint.icon then
		local size = s(40)
		local glyph = UI.IsGlyph(hint.icon)

		UI.Tile(x + s(12), top + (head - size) / 2, size, size, D.SARCELLE, glyph and 30 or 60)
		if glyph then
			UI.Icon(hint.icon, x + s(12) + s(11), top + (head - s(18)) / 2, s(18), UI.Color("Accent"))
		else
			UI.Icon(hint.icon, x + s(14), top + (head - s(36)) / 2, s(36))
		end
	end

	if hint.sub then
		UI.Text(UI.Fit(hint.title, "FW.HUD", room), "FW.HUD", textX, top + s(24), nil, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		UI.Text(UI.Fit(hint.sub, "FW.Small", room), "FW.Small", textX, top + s(45), UI.Color("Text", D.T2), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	else
		UI.Text(UI.Fit(hint.title, "FW.HUD", room), "FW.HUD", textX, top + head / 2, nil, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	local y = top + head

	if hint.progress then
		D.Barre(x + s(14), y - s(2), width - s(28), s(6), hint.progress, D.SARCELLE)
		y = y + s(12)
	end

	if #keys > 0 then
		D.Rect(x + s(14), y, width - s(28), math.max(1, s(1)), D.CRAIE, 16)

		local keyX = x + s(14)
		local limit = x + width - s(14)

		for _, pair in ipairs(keys) do
			local caps = istable(pair[1]) and pair[1] or nil
			local first = caps and caps[1] or pair[1]
			local capW = math.max(s(26), UI.TextWidth(first, "FW.Num") + s(14))
			if keyX + capW > limit then break end

			if caps then
				for i, cap in ipairs(caps) do
					if i > 1 then
						UI.Text(FW.L("key_or"), "FW.Small", keyX + s(6), y + s(21), UI.Color("Text", D.T2), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
						keyX = keyX + orWidth
					end
					keyX = keyX + UI.KeyCap(cap, keyX, y + s(9))
				end
				keyX = keyX + s(8)
			else
				keyX = keyX + UI.KeyCap(pair[1], keyX, y + s(9)) + s(8)
			end

			local label = UI.Fit(pair[2], "FW.Small", limit - keyX)
			UI.Text(label, "FW.Small", keyX, y + s(21), nil, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			keyX = keyX + UI.TextWidth(label, "FW.Small") + s(18)
		end
	end

	return width, height
end

local function drawHint(ply)
	if ply:GetNWFloat("FW.PlantAt", 0) > 0 then return end

	if FW.MenuUI and FW.MenuUI.AnyOpen and FW.MenuUI.AnyOpen() then return end

	local ent, distance = HUD.Focus()
	if not IsValid(ent) or distance > FW.Config.Harvest.InfoDistance then return end


	local wep = ply:GetActiveWeapon()
	if IsValid(wep) and wep.ToolKey and (ent:GetClass() == "fw_tree" or ent:GetClass() == "fw_fallen_tree") then return end

	local make = hints[ent:GetClass()]
	local hint = make and make(ent, FW.UseKey(), ply)

	if hint then drawCard(hint, ScrH() / 2 + FW.UI.Scale(48)) end
end










function HUD.SpotState()
	local frame = FrameNumber()
	if HUD.SpotFrame == frame then return HUD.SpotEnt, HUD.SpotOn, HUD.SpotPos end

	HUD.SpotFrame, HUD.SpotEnt, HUD.SpotOn, HUD.SpotPos = frame, nil, false, nil

	local ply = LocalPlayer()
	local wep = IsValid(ply) and ply:GetActiveWeapon()
	if not IsValid(wep) or not wep.ToolKey or FW.IsCarrying(ply) then return end

	local ent, distance = HUD.CutTarget()
	if not IsValid(ent) or distance > FW.Config.Harvest.HitRange + 15 then return end

	local start = EyePos()
	local tr = util.TraceLine({ start = start, endpos = start + EyeAngles():Forward() * (FW.Config.Harvest.HitRange + 40), filter = FW.CutFilter(ply) })
	local pos = tr.Entity == ent and tr.HitPos or nil

	HUD.SpotEnt, HUD.SpotPos = ent, pos
	HUD.SpotOn = pos ~= nil and FW.OnCutSpot(ent, pos)

	return HUD.SpotEnt, HUD.SpotOn, HUD.SpotPos
end


local function drawReticle()
	local UI = FW.UI
	local w = math.max(2, UI.Scale(2))

	FW.D.Boite(ScrW() / 2 - w - 1, ScrH() / 2 - w - 1, w * 2 + 2, w * 2 + 2, w + 1, FW.D.ENCRE0, 150)
	FW.D.Boite(ScrW() / 2 - w, ScrH() / 2 - w, w * 2, w * 2, w, FW.D.CRAIE, 230)
end









local DOCK_W, DOCK_BASE, DOCK_CUT = 560, 86, 82

local function meter(UI, s, x, y, w, icon, text, value, tone)
	local D = FW.D

	UI.Icon(icon, x, y + s(1), s(13), UI.Color(tone))
	UI.Text(UI.Fit(text, "FW.Tiny", w - s(22)), "FW.Tiny", x + s(20), y, UI.Color("Text", D.T2))
	D.Barre(x + s(20), y + s(18), w - s(20), s(4), value, UI.Color(tone))
end


local function rhythmPips(UI, s, x, y, wep, right)
	local D = FW.D
	local rhythm = FW.Config.Chopping.Rhythm
	local result = wep:GetResultTime()

	if result ~= HUD.RhythmSeen then
		if HUD.RhythmSeen ~= nil and result > 0 then HUD.RhythmAt = RealTime() end
		HUD.RhythmSeen = result
	end

	local live = result > 0 and CurTime() - result <= wep:AttackDelay() + rhythm.Window
	local streak = live and math.Clamp(wep:GetStreak(), 1, rhythm.Max) or 0
	local hit = RealTime() - (HUD.RhythmAt or -10)
	local full = streak >= rhythm.Max
	local pip, gap = s(14), s(6)

	for k = 1, rhythm.Max do
		local lit = k <= streak
		local size = s(9) * ((lit and k == streak and hit < 0.25) and 1 + (0.25 - hit) * 2.4 or 1)
		local cx = x + (k - 1) * (pip + gap) + pip / 2

		if lit then
			D.Boite(cx - size / 2, y + pip / 2 - size / 2, size, size, size / 2, full and D.OR or D.SARCELLE)
		else
			D.Boite(cx - size / 2, y + pip / 2 - size / 2, size, size, size / 2, D.CRAIE, 46)
		end
	end

	local bonus = math.floor((math.max(1, streak) - 1) * rhythm.Bonus * 100 + 0.5)


	if HUD.RhythmKey ~= bonus then
		HUD.RhythmKey = bonus
		HUD.RhythmLabel = FW.L("hud_rhythm") .. " · " .. (bonus > 0 and FW.L("hud_rhythm_bonus", bonus) or FW.L("hud_rhythm_hint"))
	end

	UI.Text(HUD.RhythmLabel, "FW.Tiny", right, y + s(26),
		full and UI.Color("Gold") or (streak > 1 and UI.Color("Good") or UI.Color("Text", D.T3)), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end


local function drawCutSection(UI, s, wep, ent, x, y, w, alpha)
	local D = FW.D
	local isTree = ent:GetClass() == "fw_tree"
	local species = ent.GetSpecies and ent:GetSpecies() or ""
	local value, action

	if isTree then
		value = FW.FellProgress(ent)
		action = FW.L(FW.Config.Felling.Simple and "fell_title_simple" or "fell_title")
	else
		local zone = ent:NearestZone(HUD.SpotPos or LocalPlayer():GetShootPos())
		value = zone and ent:GetZoneProgress(zone) or 0
		action = FW.L("buck_step", ent:ZonesLeft())
	end

	local danger = isTree and ent:GetBackCut() >= 0.82
	local _, rarity = UI.Rarity(species ~= "" and species or "pine")


	UI.Tile(x + s(12), y + s(10), s(46), s(46), species ~= "" and rarity or nil, 70)
	if species ~= "" then UI.Icon("item_tree_" .. species, x + s(13), y + s(11), s(44)) end

	local name = species ~= "" and FW.SpeciesName(species) or ""
	local nameW = UI.TextWidth(name, "FW.Body")
	UI.Text(name, "FW.Body", x + s(66), y + s(22), UI.Color("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	if species ~= "" then UI.RarityTag(species, x + s(74) + nameW, y + s(12), true) end
	UI.Text(UI.Fit(action, "FW.Tiny", s(150)), "FW.Tiny", x + w - s(16), y + s(22), UI.Color("Text", D.T3), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)


	local barX, barY, barW, barH = x + s(66), y + s(44), w - s(66) - s(196), s(10)
	D.Barre(barX, barY, barW, barH, value, danger and D.CORAIL or D.SARCELLE)
	UI.Text(math.floor(math.Clamp(value, 0, 1) * 100 + 0.5) .. " %", "FW.Num", barX + barW + s(10), barY + barH / 2, UI.Color("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	rhythmPips(UI, s, x + w - s(124), y + s(42), wep, x + w - s(16))

	D.Rect(x + s(16), y + s(DOCK_CUT) - math.max(1, s(1)), w - s(32), math.max(1, s(1)), D.CRAIE, 16)
end


function HUD.DrawTool(wep)
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() or FW.IsCarrying(ply) or FW.IsPlanting(ply) then return end

	local UI = FW.UI
	local D = FW.D
	local s = UI.Scale
	local profile = FW.Local
	local tier = wep:TierDef()
	local centerX = ScrW() / 2


	local ent, distance = HUD.CutTarget()
	local aimed = IsValid(ent) and distance <= FW.Config.Harvest.HitRange + 15

	if aimed then HUD.DockEnt = ent end
	HUD.DockOpen = math.Approach(HUD.DockOpen or 0, aimed and 1 or 0, FrameTime() * 7)

	local open = HUD.DockOpen
	local shown = IsValid(HUD.DockEnt) and not HUD.DockEnt.FWTaken and open > 0.01
	local eased = open * open * (3 - 2 * open)
	local width = math.min(s(DOCK_W), ScrW() - s(40))
	local cutH = shown and s(DOCK_CUT) * eased or 0
	local height = s(DOCK_BASE) + cutH
	local x, y = math.floor(centerX - width / 2), ScrH() - height - s(22)
	local Z = KAVEN and KAVEN.Zones

	if Z and Z.Poser then Z.Poser("fw_outil", x, y, width, height, Z.RANG and Z.RANG.fixe or 10) end

	D.Ombre(x, y, width, height, "carte", 130)
	D.Boite(x, y, width, height, s(UI.R_WINDOW), D.PROFOND, 250)
	D.Filet(x, y, width, height, s(UI.R_WINDOW), D.MENTHE, 40)

	if shown then
		render.SetScissorRect(x, y, x + width, y + cutH, true)
		drawCutSection(UI, s, wep, HUD.DockEnt, x, y - s(DOCK_CUT) * (1 - eased), width, 255 * eased)
		render.SetScissorRect(0, 0, 0, 0, false)
	end


	local base = y + cutH
	local level = profile.axeLevel
	local xp, need = profile.axeXP or 0, FW.AxeXPToNext(profile.axeLevel)
	local part = need > 0 and math.Clamp(xp / need, 0, 1) or 1
	local textX, right = x + s(104), x + width - s(18)

	UI.Tile(x + s(12), base + s(11), s(64), s(64), D.SARCELLE, 50)
	UI.Icon(tier.icon, x + s(16), base + s(15), s(56))


	UI.Medal(x + s(74), base + s(64), s(15), level, part, "FW.Num")

	UI.Text(UI.Fit(FW.L("axe_tier_" .. tier.id), "FW.HUD", right - textX - s(130)), "FW.HUD", textX, base + s(22), nil, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	UI.Text(need > 0 and FW.L("tool_xp_line", math.floor(xp), need) or FW.L("axe_max"), "FW.Tiny", right, base + s(22), UI.Color("Text", D.T3), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	local barY, barH = base + s(38), s(7)
	D.Barre(textX, barY, right - textX, barH, part, D.SARCELLE)


	local key = "axe" .. level
	if HUD.XPKey == key and xp > (HUD.XPLast or xp) then HUD.XPGain, HUD.XPGainAt = math.floor(xp - HUD.XPLast + 0.5), RealTime() end
	if HUD.XPKey ~= key then HUD.XPKey = key end
	HUD.XPLast = xp

	local gainAge = RealTime() - (HUD.XPGainAt or -10)
	if gainAge < 1.4 and (HUD.XPGain or 0) > 0 then
		local alpha = math.Clamp((1.4 - gainAge) * 2, 0, 1) * 255
		UI.Text(FW.L("tool_xp_gain", HUD.XPGain), "FW.Num", math.Clamp(textX + (right - textX) * part, textX + s(30), right - s(30)), barY - s(4) - gainAge * s(14), UI.Color("Gold", alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
	end

	local jobNeed = FW.XPToNext(profile.level)
	local half = (right - textX - s(18)) / 2

	meter(UI, s, textX, base + s(54), half, "ui_hammer", FW.L("hud_wear_value", math.floor(profile.axe)), profile.axe / 100, profile.axe > 20 and "Good" or "Bad")
	meter(UI, s, textX + half + s(18), base + s(54), half, "ui_star", FW.L("hud_job_level", profile.level), jobNeed > 0 and profile.xp / jobNeed or 1, "Forest")

	if not aimed then return end


	if ent:GetClass() == "fw_tree" then
		if not FW.FellSideOK(ent, ply:GetPos()) then
			local blink = 0.6 + 0.4 * math.abs(math.sin(RealTime() * 4))
			UI.TextShadow(FW.L(FW.FellPhase(ent) == 1 and "fell_notch_side" or "fell_go_behind"), "FW.Body", centerX, y - s(12), UI.Color("Gold", 255 * blink), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 255 * blink)
		elseif ent:GetBackCut() >= 0.82 then
			local blink = math.abs(math.sin(RealTime() * 6))
			UI.TextShadow(FW.L("fell_warning"), "FW.Heading", centerX, y - s(12), UI.Color("Bad", 140 + 115 * blink), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 140 + 115 * blink)
		end
	end

	drawReticle()

	if FW.Config.Felling.Simple and FW.Config.Felling.FreeAim then return end


	local resultAge = CurTime() - wep:GetResultTime()

	if wep:GetResultTime() > 0 and resultAge < 0.7 then
		local good = wep:GetResultCritical()
		local alpha = math.Clamp((0.7 - resultAge) * 4, 0, 1) * 255
		local label = FW.L(good and "critical" or "weak_hit")
		local font = good and "FW.Body" or "FW.Small"
		local tw = UI.TextWidth(label, font) + s(24)
		local tx, ty = centerX + s(30), ScrH() / 2 - s(40) - resultAge * s(22)
		local tone = good and D.VALIDE or D.CORAIL

		D.Boite(tx, ty - s(14), tw, s(28), s(UI.R_CONTROL), D.PROFOND, alpha * 0.9)
		D.Boite(tx, ty - s(14), tw, s(28), s(UI.R_CONTROL), tone, alpha * 0.22)
		UI.Text(label, font, tx + tw / 2, ty, UI.Color(good and "Good" or "Bad", alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end



local function drawState(ply)
	if FW.MenuUI and FW.MenuUI.AnyOpen and FW.MenuUI.AnyOpen() then return end

	local top = ScrH() - FW.UI.Scale(260)

	if FW.IsCarrying(ply) then
		local species = ply:GetNWString("FW.Carry", "")
		local sub = FW.L("hud_log_detail", ply:GetNWInt("FW.CarryQuality", 0), ply:GetNWInt("FW.CarryWeight", 0))

		if ply:GetNWBool("FW.NoSprint", false) then sub = sub .. " · " .. FW.L("hud_carry_no_sprint") end

		local kind = ply:GetNWString("FW.CarryKind", "l")
		local item = (kind == "r" and "plank_refined." or kind == "b" and "plank." or "log.") .. species
		local title = FW.ItemName(item)

		if kind ~= "l" then title = FW.L("hud_carry_bundle", title, ply:GetNWInt("FW.CarryCount", 0)) end

		drawCard({
			icon = kind == "l" and "item_log_" .. species or FW.UI.ItemIcon(item),
			title = title,
			sub = sub,
			keys = {
				{ { FW.L("key_right"), FW.KeyName("fw_key_drop", FW.Config.Keys.Drop) }, FW.L("hud_drop") },
			},
		}, top)
	elseif FW.IsPlanting(ply) then
		drawCard({
			icon = "ui_leaf",
			title = FW.L("hud_planting", FW.SpeciesName(ply:GetNWString("FW.Plant", ""))),
			sub = FW.L("hud_planting_hint"),
			keys = { { FW.L("key_left"), FW.L("plant") }, { FW.L("key_right"), FW.L("cancel") } },
		}, top)
	elseif IsValid(ply:GetNWEntity("FW.Moving")) then
		local held = ply:GetNWEntity("FW.Moving")
		local best = FW.Visual.ChainSnapOf(held)

		drawCard({
			icon = "ui_bolt",
			title = FW.L(best and "hud_chain_snap" or "hud_chain_move"),
			sub = best and FW.L("hud_chain_snap_hint", FW.L("ent_" .. best.other:GetClass():sub(4))) or FW.L("hud_chain_move_hint"),
		}, top)
	elseif IsValid(ply:GetNWEntity("FW.Cable")) then
		drawCard({
			icon = "ui_bolt",
			title = FW.L("hud_cable"),
			sub = FW.L("hud_cable_hint"),
			keys = { { FW.UseKey(), FW.L("hud_cable_plug") } },
		}, top)
	elseif FW.IsPulling(ply) then
		drawCard({ icon = "ui_cart", title = FW.L("hud_cart_pulling"), keys = { { FW.UseKey(), FW.L("hud_cart_release") } } }, top)
	end
end




local tutoTarget, tutoTargetStep, tutoTargetAt = nil, nil, 0
local tutoShown, tutoSince, tutoDoneAt, tutoDoneStep = 0, 0, 0, 0

local function tutorialText(id)
	local use = FW.UseKey()
	local menu = FW.KeyName("fw_key_menu", FW.Config.Keys.Menu)

	if id == "plot" or id == "generator" then return FW.L("tuto_" .. id, menu) end
	if id == "carry" or id == "sawmill" or id == "saw" then return FW.L("tuto_" .. id, use) end

	return FW.L("tuto_" .. id)
end


local function mine(class)
	local ply, best, bestDistance = LocalPlayer(), nil, nil

	for _, ent in ipairs(ents.FindByClass(class)) do
		if ent:GetFWOwner() == ply then
			local distance = ent:GetPos():DistToSqr(ply:GetPos())
			if not bestDistance or distance < bestDistance then best, bestDistance = ent, distance end
		end
	end

	return best
end

local function nearest(class, range)
	local ply, best, bestDistance = LocalPlayer(), nil, range * range

	for _, ent in ipairs(ents.FindByClass(class)) do
		local distance = ent:GetPos():DistToSqr(ply:GetPos())
		if distance < bestDistance then best, bestDistance = ent, distance end
	end

	return best
end

local TARGETS = {
	plant = function() return mine("fw_planter") end,
	water = function() return mine("fw_planter") end,
	fell = function() return nearest("fw_tree", 4000) end,
	carry = function() return nearest("fw_log", 1500) or nearest("fw_fallen_tree", 1500) end,
	sawmill = function() return mine("fw_generator") end,
	stock = function() return mine("fw_sawmill") end,
	belt = function() return mine("fw_sawmill") end,
	refiner = function() return mine("fw_conveyor") end,
	line = function() return mine("fw_generator") end,
	store = function() return mine("fw_sawline") or mine("fw_log_deck") end,
	refine = function() return mine("fw_refiner") or mine("fw_sawline") end,
	load = function() return mine("fw_trailer") or mine("fw_log_cart") end,
	sell = function() return nearest("fw_log_buyer", 20000) end,
}


local function drawMarker(ent, label)
	local UI = FW.UI
	local D = FW.D
	local s = UI.Scale
	local top = ent:LocalToWorld(Vector(0, 0, ent:OBBMaxs().z + 18))
	local screen = top:ToScreen()
	local margin = s(60)
	local x, y = screen.x, screen.y
	local inside = screen.visible and x > margin and x < ScrW() - margin and y > margin and y < ScrH() - margin



	if not inside then
		x, y = math.Clamp(x, ScrW() * 0.3, ScrW() * 0.7), math.Clamp(y, ScrH() * 0.2, ScrH() * 0.66)
		if not screen.visible then y = ScrH() * 0.66 end
	end


	local pulse = s(14) + math.sin(RealTime() * 3) * s(2)
	local distance = math.floor(LocalPlayer():GetPos():Distance(ent:GetPos()) / 52.5)

	D.Boite(x - pulse, y - pulse, pulse * 2, pulse * 2, pulse, D.SARCELLE, 46)
	D.Boite(x - s(8), y - s(8), s(16), s(16), s(8), D.SARCELLE)
	D.Boite(x - s(3), y - s(3), s(6), s(6), s(3), D.CRAIE)
	UI.TextShadow(label, "FW.Small", x, y - pulse - s(6), UI.Color("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
	UI.TextShadow(FW.L("tuto_distance", distance), "FW.Tiny", x, y + pulse + s(4), UI.Color("Text", D.T2), TEXT_ALIGN_CENTER)
end


local markSpot, markAt, markName = nil, 0, nil

local function drawPlantMarks(ply)
	if ply:GetNWFloat("FW.PlantAt", 0) > 0 or (FW.MenuUI and FW.MenuUI.AnyOpen()) then return end

	if RealTime() >= markAt then
		markSpot, markAt = nil, RealTime() + 0.25

		local best




		for _, ent in ipairs(ents.FindByClass("fw_planter")) do
			if IsValid(ent) and ent.SlotCount then
				for slot = 1, ent:SlotCount() do
					local species = ent:GetNWString("FW.Mark" .. slot, "")

					if species ~= "" and ent:GetNWEntity("FW.MarkBy" .. slot) == ply then
						local hole = ent:LocalToWorld(ent:SlotOffset(slot))
						local distance = hole:DistToSqr(ply:GetPos())

						if not best or distance < best then best, markSpot, markName = distance, hole, species end
					end
				end
			end
		end
	end

	if not markSpot then return end

	local distance = markSpot:Distance(ply:GetPos())
	if distance < 190 then return end

	local UI = FW.UI
	local D = FW.D
	local s = UI.Scale
	local screen = (markSpot + Vector(0, 0, 46)):ToScreen()
	local margin = s(56)
	local x, y = screen.x, screen.y
	local inside = screen.visible and x > margin and x < ScrW() - margin and y > margin and y < ScrH() - margin


	if not inside then
		x, y = math.Clamp(x, ScrW() * 0.3, ScrW() * 0.7), math.Clamp(y, ScrH() * 0.2, ScrH() * 0.66)
		if not screen.visible then y = ScrH() * 0.66 end
	end

	local _, rarity = UI.Rarity(markName)
	local r = s(20)

	D.Boite(x - r - s(3), y - r - s(3), (r + s(3)) * 2, (r + s(3)) * 2, r + s(3), rarity, 90)
	D.Boite(x - r, y - r, r * 2, r * 2, r, D.PROFOND, 235)
	UI.Icon("item_tree_" .. markName, x - s(16), y - s(17), s(32))
	UI.TextShadow(FW.L("plant_mark_title", FW.SpeciesName(markName)), "FW.Tiny", x, y + r + s(6), UI.Color("Text"), TEXT_ALIGN_CENTER)
	UI.TextShadow(FW.L("tuto_distance", math.floor(distance / 52.5)), "FW.Tiny", x, y + r + s(22), UI.Color("Text", D.T2), TEXT_ALIGN_CENTER)
end

local function drawTutorial(ply)
	local cfg = FW.Config.Tutorial
	local step = FW.Local.tutorial or 0

	if not cfg or not cfg.Enabled or not FW.Local.loaded then return end


	if step ~= tutoShown then
		if tutoShown > 0 and (step > tutoShown or step == 0) then tutoDoneAt, tutoDoneStep = RealTime(), tutoShown end

		tutoShown, tutoSince = step, RealTime() + (tutoDoneStep > 0 and 1.6 or 0)
	end

	local confirming = RealTime() - tutoDoneAt < 1.6 and tutoDoneStep > 0
	if not confirming and (step < 1 or step > #cfg.Steps) then return end
	if not FW.IsLumberjack(ply) or (FW.MenuUI and FW.MenuUI.AnyOpen and FW.MenuUI.AnyOpen()) then return end

	local UI = FW.UI
	local D = FW.D
	local s = UI.Scale
	local shownStep = confirming and tutoDoneStep or step
	local id = cfg.Steps[shownStep]
	if not id then return end


	local width = s(340)
	local lines = UI.Wrap(confirming and FW.L("tuto_done_step") or tutorialText(id), "FW.Small", width - s(36), 4)
	local height = s(128) + #lines * s(20)
	local appear = confirming and 1 or math.Clamp((RealTime() - tutoSince) / 0.24, 0, 1)
	appear = 1 - (1 - appear) ^ 3
	local x = s(24) - (1 - appear) * s(24)
	local y = s(210)
	local accent = confirming and D.VALIDE or D.SARCELLE
	local Z = KAVEN and KAVEN.Zones

	if Z and Z.Sous then
		y = Z.Sous("fw_didacticiel", x, y, width, height, 27, s(10))
		Z.Poser("fw_didacticiel", x, y, width, height, 27)
	end

	D.Fondu = appear
	D.Ombre(x, y, width, height, "carte", 130)
	D.Boite(x, y, width, height, s(UI.R_CARD), D.PROFOND, 250)
	D.Filet(x, y, width, height, s(UI.R_CARD), D.MENTHE, 40)

	UI.Icon(confirming and "ui_check" or "ui_leaf", x + s(18), y + s(17), s(16), accent)
	UI.Text(FW.L("tuto_header"), "FW.Tiny", x + s(42), y + s(25), accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	UI.Text(FW.L("tuto_count", shownStep, #cfg.Steps), "FW.Tiny", x + width - s(18), y + s(25), UI.Color("Text", D.T3), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	local gap = s(5)
	local pip = (width - s(36) - gap * (#cfg.Steps - 1)) / #cfg.Steps

	for index = 1, #cfg.Steps do
		local done = index < shownStep or (confirming and index == shownStep)

		if done then
			D.Boite(x + s(18) + (index - 1) * (pip + gap), y + s(44), pip, s(5), s(2), D.VALIDE)
		elseif index == shownStep then
			D.Boite(x + s(18) + (index - 1) * (pip + gap), y + s(44), pip, s(5), s(2), D.SARCELLE)
		else
			D.Boite(x + s(18) + (index - 1) * (pip + gap), y + s(44), pip, s(5), s(2), D.CRAIE, 28)
		end
	end

	UI.Text(UI.Fit(FW.L("tuto_" .. id .. "_title"), "FW.Body", width - s(36)), "FW.Body", x + s(18), y + s(72), confirming and UI.Color("Good") or UI.Color("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	for index, line in ipairs(lines) do
		UI.Text(line, "FW.Small", x + s(18), y + s(70) + index * s(20), UI.Color("Text", D.T2))
	end

	UI.Text(UI.Fit(FW.L("tuto_skip_hint"), "FW.Tiny", width - s(36)), "FW.Tiny", x + s(18), y + height - s(20), UI.Color("Text", D.T3), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	D.Fondu = 1

	if confirming then return end


	if tutoTargetStep ~= id or RealTime() >= tutoTargetAt or not IsValid(tutoTarget) then
		local find = TARGETS[id]

		tutoTarget, tutoTargetStep, tutoTargetAt = find and find() or nil, id, RealTime() + 0.25
	end

	local target = tutoTarget

	if IsValid(target) then drawMarker(target, FW.L("tuto_target_" .. id)) end
end




local xpUntil, xpAmount = 0, 0

function HUD.ShowXP(amount)
	local now = RealTime()

	xpAmount = now < xpUntil and xpAmount + amount or amount
	xpUntil = now + FW.Config.UI.XPBarTime
end

local function drawXP(top)
	local remaining = xpUntil - RealTime()
	if remaining <= 0 then return end

	local UI = FW.UI
	local D = FW.D
	local s = UI.Scale
	local visible = math.Clamp(remaining * 2, 0, 1)
	local profile = FW.Local
	local need = FW.XPToNext(profile.level)
	local width, height = s(350), s(58)
	local x, y = math.floor(ScrW() / 2 - width / 2), top or s(22)
	local Z = KAVEN and KAVEN.Zones

	if Z and Z.Sous then
		y = Z.Sous("fw_xp", x, y, width, height, 27, s(8))
		Z.Poser("fw_xp", x, y, width, height, 27)
	end

	D.Fondu = visible
	D.Ombre(x, y, width, height, "carte", 120)
	D.Boite(x, y, width, height, s(UI.R_CARD), D.PROFOND, 250)
	D.Filet(x, y, width, height, s(UI.R_CARD), D.MENTHE, 40)


	UI.Medal(x + s(30), y + height / 2, s(19), profile.level, need > 0 and profile.xp / need or 1, "FW.Num")

	local title = FW.HasUnlock(profile.level, "Master") and FW.L("master_title") or FW.L("job_title")

	UI.Text(UI.Fit(title, "FW.Body", width - s(160)), "FW.Body", x + s(60), y + s(21), UI.Color("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	UI.Text(FW.L("xp_gain", xpAmount), "FW.Num", x + width - s(16), y + s(21), UI.Color("Gold"), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	D.Barre(x + s(60), y + s(37), width - s(76), s(6), need > 0 and profile.xp / need or 1, D.SARCELLE)
	D.Fondu = 1

	return y + height
end

local BANNER_TIME = 4
local banner


net.Receive("ForestWorks.Banner", function()
	local title, sub, icon = net.ReadString(), net.ReadString(), net.ReadString()

	HUD.Banner(title, sub, icon ~= "" and icon or nil)

	local path = FW.Sound("Notify")
	if path then surface.PlaySound(path) end
end)

function HUD.Banner(title, sub, icon)
	banner = { title = title, sub = sub, icon = icon, born = RealTime() }
end

local function drawBanner()
	if not banner then return end

	local age = RealTime() - banner.born

	if age > BANNER_TIME then
		banner = nil

		return
	end

	local UI = FW.UI
	local D = FW.D
	local s = UI.Scale
	local visible = math.Clamp(math.min(age / 0.24, (BANNER_TIME - age) / 0.33), 0, 1)
	local e = 1 - (1 - visible) ^ 3
	local glyph = UI.IsGlyph(banner.icon)



	local height = s(58)
	local width = math.min(s(350), ScrW() - s(40))
	local x, y = math.floor((ScrW() - width) / 2), s(22) - math.floor((1 - e) * s(10))
	local Z = KAVEN and KAVEN.Zones

	if Z and Z.Sous then
		y = Z.Sous("fw_bandeau", x, y, width, height, 26, s(8))
		Z.Poser("fw_bandeau", x, y, width, height, 26)
	end

	D.Fondu = e
	D.Ombre(x, y, width, height, "carte", 120)
	D.Boite(x, y, width, height, s(UI.R_CARD), D.PROFOND, 250)
	D.Filet(x, y, width, height, s(UI.R_CARD), D.MENTHE, 40)

	local r = s(19)
	local rondelle = D.Mat("rondelle")
	if rondelle then
		D.Image(rondelle, x + s(30) - r, y + height / 2 - r, r * 2, r * 2)
	elseif banner.icon then
		UI.Icon(banner.icon, x + s(30) - s(12), y + height / 2 - s(12), s(24), glyph and UI.Color("Accent") or nil)
	end

	local tx = x + s(60)
	UI.Text(UI.Fit(banner.title, "FW.Body", width - s(76)), "FW.Body", tx, y + s(21), UI.Color("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	if banner.sub and banner.sub ~= "" then UI.Text(UI.Fit(banner.sub, "FW.Small", width - s(76)), "FW.Small", tx, y + s(40), UI.Color("Text", D.T2), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
	D.Fondu = 1

	return y + height + s(8)
end

local function drawNodeLabels()
	local visual = FW.Visual
	if RealTime() >= visual.NodesUntil then return end

	local eye = EyePos()

	for _, node in ipairs(visual.Nodes) do
		local pos = Vector(node.x, node.y, node.z + 80)

		if eye:DistToSqr(pos) < 4000 * 4000 then
			local screen = pos:ToScreen()

			if screen.visible then
				local label = FW.L(node.temporary and "admin_node_temp" or "admin_node_label", node.id, FW.L("admin_kind_" .. node.kind))

				FW.UI.TextShadow(label, "FW.Small", screen.x, screen.y, FW.UI.Color("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
			end
		end
	end
end


local masterTarget, masterAt = nil, 0

local function drawMasterTitle(ply)
	if RealTime() >= masterAt then
		masterTarget, masterAt = ply:GetEyeTrace().Entity, RealTime() + 0.15
	end

	local target = masterTarget
	if not IsValid(target) or not target:IsPlayer() then return end
	if target:GetPos():DistToSqr(ply:GetPos()) > 250 * 250 then return end
	if not FW.IsLumberjack(target) or not FW.HasUnlock(FW.GetLevel(target), "Master") then return end

	local screen = (target:EyePos() + Vector(0, 0, 18)):ToScreen()

	if screen.visible then
		FW.UI.TextShadow(FW.L("master_title"), "FW.Small", screen.x, screen.y, FW.UI.Color("Accent"), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
	end
end

local rappelEtait = false
local function drawRappelMenu(ply)
	local bucheron = FW.IsLumberjack(ply)
	local touche = FW.MenuKeyName and FW.MenuKeyName() or "F2"
	if bucheron and not rappelEtait then
		HUD.Banner("Bûcheron", "Appuie sur " .. touche .. " pour ouvrir le menu Bûcheron")
		chat.AddText(Color(120, 220, 170), "[Bûcheron] ", Color(235, 235, 235), "Appuie sur " .. touche .. " pour ouvrir le menu Bûcheron.")
	end
	rappelEtait = bucheron
	if not bucheron or not ply:Alive() or (FW.MenuUI and FW.MenuUI.AnyOpen and FW.MenuUI.AnyOpen()) then return end
	local UI, D = FW.UI, FW.D
	local s = UI.Scale
	local texte = touche .. " : Menu Bûcheron"
	surface.SetFont("FW.Body")
	local tw = surface.GetTextSize(texte)
	local w, h = tw + s(28), s(34)
	local x, y = ScrW() - w - s(22), math.floor(ScrH() * 0.42)
	local Z = KAVEN and KAVEN.Zones
	if Z and Z.Sous then
		y = Z.Sous("fw_rappel_menu", x, y, w, h, 20, s(8))
		Z.Poser("fw_rappel_menu", x, y, w, h, 20)
	end
	D.Fondu = 1
	D.Boite(x, y, w, h, s(UI.R_CARD), D.PROFOND, 200)
	D.Filet(x, y, w, h, s(UI.R_CARD), D.MENTHE, 40)
	UI.Text(texte, "FW.Body", x + w / 2, y + h / 2, UI.Color("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

hook.Add("HUDPaint", "ForestWorks.HUD", function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	drawRappelMenu(ply)

	drawNodeLabels()


	local under = drawBanner()

	if not ply:Alive() then return end

	drawHint(ply)
	drawState(ply)
	drawTutorial(ply)
	drawPlantMarks(ply)
	drawXP(under)
	drawMasterTitle(ply)
end)

