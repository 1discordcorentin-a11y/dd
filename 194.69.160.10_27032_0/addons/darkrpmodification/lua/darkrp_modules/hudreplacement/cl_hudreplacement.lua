-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_modules/hudreplacement/cl_hudreplacement.lua
--[[---------------------------------------------------------------------------
	LockDown HUD — remplace DarkRP_LocalPlayerHUD (bas-gauche)
	UI: LDUI (.cursor/DESIGN.md)

	VARIANT:
	  "classic" — carte biseautée (défaut)
	  "dossier" — glass toast (essai)
---------------------------------------------------------------------------]]

local VARIANT = "classic"

local hideHUDElements = {
	["DarkRP_LocalPlayerHUD"] = true,
	["DarkRP_Hungermod"] = true,
	["DarkRP_Agenda"] = true, -- Cantine / agenda haut-gauche
	["DarkRP_VoiceChat"] = true,
}

hook.Add("HUDShouldDraw", "HideDefaultDarkRPHud", function(name)
	if hideHUDElements[name] then return false end
end)

local UI = _G.LDUI
if not UI then
	ErrorNoHalt("[LD HUD] LDUI manquant - activez l'addon ld_ui.\n")
	return
end

-- Convertit une dimension de reference (number) en pixels entiers agrandis (number).
local function S(value)
	return math.floor(UI.S(value) * UI.HUDScale + 0.5)
end
local C = UI.C

-- Indicateur de transmission : sept barres animées indépendamment.
hook.Add("HUDPaint", "LD_DarkRP_VoiceIcon", function()
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply.DRPIsTalking then return end

	local barCount = 7
	local barWidth, barGap = S(9), S(4)
	local maxHeight, minHeight = S(44), S(10)
	local totalWidth = barCount * barWidth + (barCount - 1) * barGap
	local _, chatY = chat.GetChatBoxPos()
	local x = math.floor(ScrW() - S(100) - totalWidth * 0.5)
	local baseline = math.floor(chatY + maxHeight * 0.5)

	local time = RealTime()
	local barX = x
	for i = 1, barCount do
		local level = 0.5 + 0.34 * math.sin(time * (9 + i * 0.7) + i * 2.35)
			+ 0.16 * math.sin(time * 17 - i * 1.6)
		local height = math.floor(Lerp(level, minHeight, maxHeight) + 0.5)
		local capHeight = math.max(S(2), math.floor(height * 0.13 + 0.5))
		local barY = baseline - height

		surface.SetDrawColor(64, 64, 64, 255)
		surface.DrawRect(barX, barY, barWidth, height)
		surface.SetDrawColor(C.red)
		surface.DrawRect(barX, barY, barWidth, capHeight)
		barX = barX + barWidth + barGap
	end
end)

local COL_HP = C.red
local COL_ARM = C.info
local COL_HUN = C.gold
local COL_TRACK = C.inset
local COL_WANTED = C.err
local COL_OK = C.ok
local COL_SOFT = C.redSoft

-- Couleurs NIV. ACCÈS (stripe) — prealloc, pas de Color() en Paint
local CLEAR_COLS = {
	[0] = Color(236, 234, 230), -- blanc
	[1] = Color(212, 160, 23),  -- jaune
	[2] = Color(186, 120, 55),  -- orange-bronze
	[3] = Color(63, 158, 110),  -- vert
	[4] = Color(210, 110, 36),  -- orange
	[5] = Color(194, 59, 59),   -- rouge
}
local CLEAR_OMNI = Color(59, 111, 160) -- bleu

local healthSmooth, armorSmooth, hungerSmooth = 0, 0, 100

local BODY = {
	{x = 0, y = 0}, {x = 0, y = 0}, {x = 0, y = 0},
	{x = 0, y = 0}, {x = 0, y = 0}, {x = 0, y = 0},
}
local ACCENT = {
	{x = 0, y = 0}, {x = 0, y = 0}, {x = 0, y = 0}, {x = 0, y = 0},
}
local CHIP = {
	{x = 0, y = 0}, {x = 0, y = 0}, {x = 0, y = 0},
	{x = 0, y = 0}, {x = 0, y = 0}, {x = 0, y = 0},
}

local function formatMoney(amount)
	if DarkRP and DarkRP.formatMoney then
		return DarkRP.formatMoney(amount or 0)
	end
	return "$" .. tostring(amount or 0)
end

-- Niveau de carte MAX detenue dans l'inventaire (toutes armes, jamais "en main seul")
local function cardLevelOf(wep)
	if not IsValid(wep) then return nil, false end

	local meta = wep.SCPKC
	local stored
	if not meta then
		stored = weapons.GetStored(wep:GetClass())
		meta = stored and stored.SCPKC
	end
	if meta and (meta.Cosmetic or meta.Hacker) then return nil, false end
	if meta and meta.Omni then return nil, true end

	if isnumber(wep.GuthSCPLVL) then return wep.GuthSCPLVL, false end
	if meta and isnumber(meta.Level) then return meta.Level, false end

	stored = stored or weapons.GetStored(wep:GetClass())
	if stored and isnumber(stored.GuthSCPLVL) then return stored.GuthSCPLVL, false end
	if stored and stored.SCPKC and isnumber(stored.SCPKC.Level) then
		return stored.SCPKC.Level, false
	end
	return nil, false
end

local function getClearance(ply)
	local best = -1
	for _, wep in ipairs(ply:GetWeapons()) do
		local lvl, isOmni = cardLevelOf(wep)
		if isOmni then return "OMNI", true, nil end
		if lvl ~= nil and lvl > best then best = lvl end
	end
	if best < 0 then return nil, false, nil end
	return tostring(best), false, best
end

local function clearanceStripeCol(clearOmni, clearLevel)
	if clearOmni then return CLEAR_OMNI end
	if clearLevel == nil then return C.dim end
	return CLEAR_COLS[clearLevel] or C.muted
end

-- Département carrière SCP (+ couleur), sinon catégorie DarkRP
local function getDepartment(ply)
	local jobTable = ply.getJobTable and ply:getJobTable()
	local scpc = _G.SCPC
	if scpc and scpc.Idx and jobTable and scpc.NodesForJob then
		local nodes = scpc.NodesForJob(jobTable)
		if nodes then
			for _, n in ipairs(nodes) do
				local d = scpc.Idx.dept[n.dept]
				if d and d.name and d.name ~= "" then
					return d.name, scpc.Idx.color[n.dept] or C.muted
				end
			end
		end
	end
	if jobTable and isstring(jobTable.category) and jobTable.category ~= "" then
		local col = team.GetColor(ply:Team())
		return jobTable.category, col or C.muted
	end
	return nil, C.muted
end

-- Lit la jauge synchronisee de GuthSCP 173 (Player -> number|nil, de 0 a 1).
local function getBlinkProgress(ply)
	local guth = _G.guthscp
	local module = guth and guth.modules and guth.modules.guthscp173
	local config = guth and guth.configs and guth.configs.guthscp173
	if not module or not config or not ply:Alive() then return nil end
	if module.is_scp_173(ply) then return nil end
	local scps = module.get_scps_173()
	if config.blink_need_scp_173 and #scps == 0 then return nil end

	-- Meme portee que l'effet de clignement serveur ; 0 desactive la limite.
	local distance = tonumber(config.blink_distance_unit) or 0
	if distance > 0 then
		local inRange = false
		local pos = ply:GetPos()
		for _, scp in ipairs(scps) do
			if IsValid(scp) and pos:DistToSqr(scp:GetPos()) <= distance * distance then
				inRange = true
				break
			end
		end
		if not inRange then return nil end
	end

	local shouldBlink = hook.Run("guthscp173:should_blink", ply)
	if shouldBlink == false then return nil end
	if shouldBlink == nil and not config.blink_enable_scps and guth.is_scp(ply) then return nil end

	-- Ne pas appeler get_blink_counter : il genere une valeur aleatoire avant le premier sync.
	local count = ply:GetNWInt("guthscp173:blink_counter", -1)
	if count < 0 then return nil end
	local maximum = math.max(1, math.floor(tonumber(config.blink_maximum_count) or 10) - 1)
	return math.Clamp(count / maximum, 0, 1)
end

local hudState = {}
local lastStatePlayer, lastStateTeam
local nextIdentityRefresh = 0

-- Reuse the HUD state and refresh inventory/department at 10 Hz (Player -> table).
local function readState(ply)
	local hp = math.max(0, ply:Health())
	local maxHp = math.max(1, ply:GetMaxHealth())
	local arm = math.Clamp(ply:Armor(), 0, 100)
	local energy = ply.getDarkRPVar and ply:getDarkRPVar("Energy")
	local ft = FrameTime()

	healthSmooth = Lerp(ft * 10, healthSmooth, hp)
	armorSmooth = Lerp(ft * 10, armorSmooth, arm)
	if energy ~= nil then
		hungerSmooth = Lerp(ft * 10, hungerSmooth, math.Clamp(energy, 0, 100))
	end

	local now, jobTeam = RealTime(), ply:Team()
	if now >= nextIdentityRefresh or ply ~= lastStatePlayer or jobTeam ~= lastStateTeam then
		nextIdentityRefresh = now + 0.1
		lastStatePlayer, lastStateTeam = ply, jobTeam
		hudState.clearance, hudState.clearOmni, hudState.clearLevel = getClearance(ply)
		hudState.dept, hudState.deptCol = getDepartment(ply)
		hudState.deptCol = hudState.deptCol or C.muted
	end

	hudState.hp, hudState.maxHp, hudState.arm = hp, maxHp, arm
	hudState.energy, hudState.hasHunger = energy, energy ~= nil
	hudState.blink = getBlinkProgress(ply)
	hudState.job = (ply.getDarkRPVar and ply:getDarkRPVar("job")) or team.GetName(jobTeam) or "—"
	hudState.money = ply.getDarkRPVar and ply:getDarkRPVar("money") or 0
	hudState.salary = ply.getDarkRPVar and ply:getDarkRPVar("salary") or 0
	hudState.wanted = ply.getDarkRPVar and ply:getDarkRPVar("wanted")
	hudState.arrested = ply.getDarkRPVar and ply:getDarkRPVar("Arrested")
	hudState.licensed = ply.getDarkRPVar and ply:getDarkRPVar("HasGunlicense")
	hudState.nick = ply:Nick() or "?"
	return hudState
end

local function drawVital(x, y, w, label, value, frac, fill)
	frac = math.Clamp(frac or 0, 0, 1)
	local barH = S(4)
	local labelW = S(28)

	draw.SimpleText(label, "LD.HUD.Overline", x, y, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	draw.SimpleText(tostring(value), "LD.HUD.Caption", x + w, y, C.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

	local bx = x + labelW
	local bw = w - labelW - S(34)
	local by = y + S(3)

	surface.SetDrawColor(COL_TRACK)
	surface.DrawRect(bx, by, bw, barH)
	if frac > 0 then
		surface.SetDrawColor(fill)
		surface.DrawRect(bx, by, math.floor(bw * frac), barH)
	end
	surface.SetDrawColor(fill.r, fill.g, fill.b, 160)
	surface.DrawRect(bx, by, S(2), barH)
end

local function drawVitalsBlock(ix, cy, iw, st, rowH)
	-- Limite l'affichage a quatre chiffres pour rester dans l'espace reserve.
	drawVital(ix, cy, iw, "VIE", math.Clamp(math.floor(st.hp), 0, 9999), healthSmooth / st.maxHp, COL_HP)
	cy = cy + rowH
	drawVital(ix, cy, iw, "ARM", math.floor(st.arm), armorSmooth / 100, COL_ARM)
	cy = cy + rowH
	if st.hasHunger then
		drawVital(ix, cy, iw, "ENR", math.floor(st.energy or 0), hungerSmooth / 100, COL_HUN)
		cy = cy + rowH
	end
	if st.blink ~= nil then
		local fill = st.blink <= 0.25 and C.red or C.muted
		drawVital(ix, cy, iw, "YEUX", tostring(math.floor(st.blink * 100)) .. "%", st.blink, fill)
	end
end

-- Progression scp_career (temps → niveau) — nil si addon absent
local function getCareerProgress()
	local scpc = _G.SCPC
	if not scpc or not scpc.Me or not scpc.Thresholds or not scpc.MyTime then return nil end
	local me, thr = scpc.Me, scpc.Thresholds
	local lvl = me.level or 1
	local maxLvl = (scpc.Config and scpc.Config.MaxLevel) or 100
	if lvl >= maxLvl then return 1, true end
	local t = scpc.MyTime()
	local cur, nxt = thr[lvl], thr[lvl + 1]
	if not cur or not nxt then return 0, false end
	local span = nxt - cur
	local frac = span > 0 and math.Clamp((t - cur) / span, 0, 1) or 1
	return frac, false
end

--------------------------------------------------------------------
-- dossier: glass toast style
--------------------------------------------------------------------
local function drawDossier(st)
	local pad = S(12)
	local stripe = S(3)
	local w = S(268)
	local vitals = 2 + (st.hasHunger and 1 or 0) + (st.blink ~= nil and 1 or 0)
	local gap = S(8)
	local vitalH = S(13)

	local h = pad + S(18) + S(14) + gap + vitals * vitalH + pad
	local x = UI.S(16)
	local y = ScrH() - h - UI.S(16)
	local r = S(6)

	draw.RoundedBox(r, x, y, w, h, C.surface)
	draw.RoundedBox(r, x, y, w, h, COL_SOFT)

	surface.SetDrawColor(st.wanted and COL_WANTED or C.red)
	surface.DrawRect(x, y, stripe, h)

	surface.SetDrawColor(C.red.r, C.red.g, C.red.b, 70)
	surface.DrawRect(x + stripe, y, w - stripe, 1)

	surface.SetDrawColor(C.border)
	surface.DrawOutlinedRect(x, y, w, h, 1)

	local ix = x + stripe + pad
	local iw = w - stripe - pad * 2
	local cy = y + pad

	local jobCol = st.wanted and COL_WANTED or (st.arrested and C.warn or C.text)
	draw.SimpleText(UI.Truncate(tostring(st.job), "LD.HUD.Subhead", iw), "LD.HUD.Subhead", ix, cy, jobCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	cy = cy + S(18)

	draw.SimpleText(formatMoney(st.money), "LD.HUD.Body", ix, cy, C.gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	local metaParts = { "+" .. formatMoney(st.salary) }
	if st.clearance then
		metaParts[#metaParts + 1] = st.clearOmni and "NIV. ACCÈS OMNI" or ("NIV. ACCÈS " .. st.clearance)
	end
	if st.dept then
		metaParts[#metaParts + 1] = UI.Truncate(st.dept, "LD.HUD.Caption", S(56))
	end
	if st.licensed then
		metaParts[#metaParts + 1] = "LIC"
	end
	local meta = table.concat(metaParts, "  ·  ")
	draw.SimpleText(UI.Truncate(meta, "LD.HUD.Caption", iw * 0.62), "LD.HUD.Caption", ix + iw, cy + S(2), st.licensed and COL_OK or C.dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
	cy = cy + S(14) + gap

	drawVitalsBlock(ix, cy, iw, st, vitalH)
end

--------------------------------------------------------------------
-- classic: bevel card (fallback)
--------------------------------------------------------------------
local function setBodyPoly(x, y, w, h, bevel)
	BODY[1].x, BODY[1].y = x + bevel, y
	BODY[2].x, BODY[2].y = x + w, y
	BODY[3].x, BODY[3].y = x + w, y + h - bevel
	BODY[4].x, BODY[4].y = x + w - bevel, y + h
	BODY[5].x, BODY[5].y = x, y + h
	BODY[6].x, BODY[6].y = x, y + bevel
end

-- Ligne XP integree au bas de la carte (bord horizontal, sans deborder le biseau)
local function drawBottomXPLine(x, y, w, h, bevel, frac, isMax)
	if frac == nil then return end
	frac = math.Clamp(frac, 0, 1)

	local lineH = math.max(2, S(2))
	local trackY = y + h - lineH
	local trackX = x + 1
	local trackW = w - bevel - 2
	if trackW < S(8) then return end

	surface.SetDrawColor(C.void.r, C.void.g, C.void.b, 160)
	surface.DrawRect(trackX, trackY, trackW, lineH)

	local fillW = math.min(trackW, math.floor(trackW * frac + 0.5))
	if fillW > 0 then
		-- gris / blanc discret
		local a = isMax and 70 or 110
		surface.SetDrawColor(C.text.r, C.text.g, C.text.b, a)
		surface.DrawRect(trackX, trackY, fillW, lineH)
	end
end

local function drawBevelCard(x, y, w, h, bevel, xpFrac, xpMax)
	setBodyPoly(x, y, w, h, bevel)
	draw.NoTexture()
	surface.SetDrawColor(C.surface)
	surface.DrawPoly(BODY)

	local aw = S(3)
	ACCENT[1].x, ACCENT[1].y = x, y + bevel
	ACCENT[2].x, ACCENT[2].y = x + bevel, y
	ACCENT[3].x, ACCENT[3].y = x + bevel + aw, y
	ACCENT[4].x, ACCENT[4].y = x + aw, y + bevel
	surface.SetDrawColor(C.red)
	surface.DrawPoly(ACCENT)
	surface.DrawRect(x, y + bevel, aw, h - bevel - S(4))

	drawBottomXPLine(x, y, w, h, bevel, xpFrac, xpMax)

	surface.SetDrawColor(C.border)
	for i = 1, #BODY do
		local a = BODY[i]
		local b = BODY[i % #BODY + 1]
		surface.DrawLine(a.x, a.y, b.x, b.y)
	end
end

-- Pastille inset sombre biseautee (dept / niv. acces)
local function measureBevelChip(text, font, maxW)
	local padX = S(7)
	local stripe = S(2)
	surface.SetFont(font)
	local tw = select(1, surface.GetTextSize(text))
	return math.min(maxW, tw + padX * 2 + stripe + S(2))
end

local function drawBevelChip(x, y, w, h, text, font, textCol, stripeCol)
	local padX = S(7)
	local bevel = S(4)
	local stripe = stripeCol and S(2) or 0
	local label = UI.Truncate(text, font, w - padX * 2 - stripe - S(2))

	CHIP[1].x, CHIP[1].y = x + bevel, y
	CHIP[2].x, CHIP[2].y = x + w, y
	CHIP[3].x, CHIP[3].y = x + w, y + h - bevel
	CHIP[4].x, CHIP[4].y = x + w - bevel, y + h
	CHIP[5].x, CHIP[5].y = x, y + h
	CHIP[6].x, CHIP[6].y = x, y + bevel

	draw.NoTexture()
	surface.SetDrawColor(C.void)
	surface.DrawPoly(CHIP)

	if stripeCol then
		surface.SetDrawColor(stripeCol.r, stripeCol.g, stripeCol.b, stripeCol.a or 220)
		surface.DrawRect(x, y + bevel, stripe, h - bevel - S(2))
	end

	surface.SetDrawColor(C.border)
	for i = 1, #CHIP do
		local a = CHIP[i]
		local b = CHIP[i % #CHIP + 1]
		surface.DrawLine(a.x, a.y, b.x, b.y)
	end

	draw.SimpleText(label, font, x + stripe + math.floor((w - stripe) * 0.5), y + math.floor(h * 0.5), textCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function drawClassic(st)
	local pad = S(10)
	local w = S(260)
	local bevel = S(10)
	local rowH = S(14)
	local chipH = S(16)
	local barRows = 2 + (st.hasHunger and 1 or 0) + (st.blink ~= nil and 1 or 0)
	local h = pad + chipH + S(4) + chipH + S(4) + S(14) + S(6) + barRows * rowH + pad

	local x = UI.S(14)
	local y = ScrH() - h - UI.S(14)
	local innerX = x + S(10)
	local innerW = w - S(20)

	local xpFrac, xpMax = getCareerProgress()
	drawBevelCard(x, y, w, h, bevel, xpFrac, xpMax)

	local cy = y + pad
	local over = "PERSONNEL // STATUT"
	local overCol = C.muted
	if st.wanted then
		over, overCol = "ALERTE // RECHERCHÉ", COL_WANTED
	elseif st.arrested then
		over, overCol = "STATUT // ARRÊTÉ", C.warn
	end

	surface.SetFont("LD.HUD.Overline")
	local overW = select(1, surface.GetTextSize(over))
	local gap = S(8)
	draw.SimpleText(over, "LD.HUD.Overline", innerX, cy + math.floor(chipH * 0.5), overCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	-- Dept : pastille sombre + ligne couleur + titre neutre (pas colore)
	if st.dept then
		local deptMax = math.max(S(48), innerW - overW - gap)
		local chipW = measureBevelChip(st.dept, "LD.HUD.Overline", deptMax)
		drawBevelChip(innerX + innerW - chipW, cy, chipW, chipH, st.dept, "LD.HUD.Overline", C.muted, st.deptCol)
	end
	cy = cy + chipH + S(4)

	local clearTxt = nil
	if st.clearance then
		clearTxt = st.clearOmni and "NIV. ACCÈS OMNI" or ("NIV. ACCÈS " .. st.clearance)
	end

	local clearCol = clearanceStripeCol(st.clearOmni, st.clearLevel)
	local clearChipW = 0
	if clearTxt then
		clearChipW = measureBevelChip(clearTxt, "LD.HUD.Caption", math.floor(innerW * 0.58))
	end
	local nickMax = math.max(S(48), innerW - clearChipW - gap)
	draw.SimpleText(UI.Truncate(st.nick, "LD.HUD.Body", nickMax), "LD.HUD.Body", innerX, cy + math.floor(chipH * 0.5), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	if clearTxt then
		drawBevelChip(
			innerX + innerW - clearChipW, cy, clearChipW, chipH,
			clearTxt, "LD.HUD.Caption", C.muted, clearCol
		)
	end
	cy = cy + chipH + S(4)

	local meta = tostring(st.job) .. "  ·  " .. formatMoney(st.money) .. "  ·  +" .. formatMoney(st.salary)
	draw.SimpleText(UI.Truncate(meta, "LD.HUD.Caption", innerW), "LD.HUD.Caption", innerX, cy, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	cy = cy + S(16)

	drawVitalsBlock(innerX, cy, innerW, st, rowH)
end

local function drawHud()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	if ply:GetObserverMode() ~= OBS_MODE_NONE then return end

	local st = readState(ply)
	if VARIANT == "classic" then
		drawClassic(st)
	else
		drawDossier(st)
	end
end

hook.Add("HUDPaint", "LD_DarkRP_HUD", drawHud)

