-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/phone/client/apps/clicker.lua
local Phone = Aeris.Phone
local Clicker = Phone.Clicker
local CFG = Phone.Config.Clicker
local Screen = Phone.Screen
local D = Phone.Draw
local C = D.Colors

local CENTER = Screen.W / 2
local BALL_Y, BALL_SIZE = 292, 164
local ORBIT_W, ORBIT_H, ORBIT_SPEED = 152, 84, 0.35
local SHOP_Y = 416
local LIST_Y = SHOP_Y + 12
local LIST_HEIGHT = Screen.H - Screen.Bottom - LIST_Y
local ROW_HEIGHT, ROW_STEP, TITLE_HEIGHT = 64, 72, 34
local BURST_TIME = 0.8
local GAIN_TIME = 6

local SKY_TOP, SKY_BOTTOM = Color(96, 176, 255), Color(40, 78, 190)
local OUTLINE = Color(28, 34, 62)
local SILHOUETTE = Color(40, 48, 72)
local CANDY = "items/evolution/rare-candy"
local SUFFIXES = {"k", "M", "Md", "Bn", "Bd", "Tn"}
local COMMA_LIMIT = 100000

local SECTIONS = {
	{title = "Mon équipe", field = "rate"},
	{title = "Entraînement", field = "click"},
}

local tBursts = {}

local function Decimal(flValue)
	local sValue = string.format("%.1f", math.floor(flValue * 10 + 0.001) / 10)

	return (string.gsub(string.gsub(sValue, "%.0$", ""), "%.", ","))
end

local function FormatAmount(flValue)
	if flValue < COMMA_LIMIT then return string.Comma(math.floor(flValue), " ") end

	local iPower = math.floor(math.log10(flValue) / 3)
	if not SUFFIXES[iPower] then return string.format("%.2e", flValue) end

	return Decimal(flValue / 1000 ^ iPower) .. " " .. SUFFIXES[iPower]
end

local function FormatRate(flValue)
	return flValue < 100 and flValue % 1 > 0.001 and Decimal(flValue) or FormatAmount(flValue)
end

local function Picture(sName, x, y, iSize, cColor)
	D.Image(Argon:Material("aeris/" .. sName .. ".png"), x - iSize / 2, y - iSize / 2, iSize, iSize, cColor)
end

local function DrawCounter(tGame)
	local sAmount = FormatAmount(Screen:Anim("clicker-candies", tGame.candies, 14))
	local flWidth = D.TextWidth(sAmount, 42, "Bold")
	Picture(CANDY, CENTER - flWidth / 2 - 6, 130, 42)
	D.Text(sAmount, 42, "Bold", CENTER + 20, 130, C.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	local sRate, sPower = FormatRate(Clicker:GetRate(tGame)), FormatAmount(Clicker:GetClickPower(tGame))
	D.Text(sRate .. " / s   •   " .. sPower .. " / clic", 15, "SemiBold", CENTER, 166, ColorAlpha(C.white, 220),
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function DrawTeam(tGame, bFront)
	local tTeam = {}
	for i, tUpgrade in ipairs(CFG.Upgrades) do
		if tUpgrade.rate and tGame.levels[i] > 0 then tTeam[#tTeam + 1] = tUpgrade end
	end

	for i, tUpgrade in ipairs(tTeam) do
		local flAngle = RealTime() * ORBIT_SPEED + i / #tTeam * math.pi * 2
		local flDepth = math.sin(flAngle)
		if flDepth > 0 == bFront then
			local flHop = math.abs(math.sin(RealTime() * 4 + i)) * 5
			Picture(tUpgrade.icon, CENTER + math.cos(flAngle) * ORBIT_W, BALL_Y + flDepth * ORBIT_H - flHop,
				50 + flDepth * 10)
		end
	end
end

local function DrawBall(tBall, iSize)
	local iInner = iSize * 0.93
	local iLeft = CENTER - iInner / 2
	D.Circle(CENTER, BALL_Y + iSize * 0.05, iSize * 1.02, C.shadow)
	D.Circle(CENTER, BALL_Y, iSize, OUTLINE)
	D.Circle(CENTER, BALL_Y, iInner, C.white)
	D.PushClip(iLeft, BALL_Y - iInner / 2, iInner, iInner / 2)
	D.Circle(CENTER, BALL_Y, iInner, tBall.color)
	D.PopClip()
	if tBall.accent then
		D.Circle(CENTER - iSize * 0.25, BALL_Y - iSize * 0.22, iSize * 0.17, tBall.accent)
		D.Circle(CENTER + iSize * 0.25, BALL_Y - iSize * 0.22, iSize * 0.17, tBall.accent)
	end

	D.Box(0, iLeft, BALL_Y - iSize * 0.04, iInner, iSize * 0.08, OUTLINE)
	D.Circle(CENTER, BALL_Y, iSize * 0.3, OUTLINE)
	D.Circle(CENTER, BALL_Y, iSize * 0.19, C.white)
end

local function AddBurst(sText)
	tBursts[#tBursts + 1] = {
		text = sText,
		at = RealTime(),
		x = CENTER + math.Rand(-50, 50),
		side = math.Rand(-130, 130),
		jump = math.Rand(130, 210),
	}
end

local function DrawBursts()
	while tBursts[1] and RealTime() - tBursts[1].at > BURST_TIME do
		table.remove(tBursts, 1)
	end

	for _, tBurst in ipairs(tBursts) do
		local flTime = (RealTime() - tBurst.at) / BURST_TIME
		local cColor = ColorAlpha(C.white, 255 * (1 - flTime ^ 2))
		Picture(CANDY, tBurst.x + tBurst.side * flTime, BALL_Y - tBurst.jump * flTime + 220 * flTime ^ 2, 28, cColor)
		D.Text(tBurst.text, 26, "Bold", tBurst.x, BALL_Y - 50 - 80 * flTime, cColor, TEXT_ALIGN_CENTER,
			TEXT_ALIGN_CENTER)
	end
end

local function DrawStage(tGame)
	DrawCounter(tGame)
	DrawTeam(tGame, false)

	local bClicked, bHovered, bHeld = Screen:Button("clicker-ball", CENTER - BALL_SIZE / 2, BALL_Y - BALL_SIZE / 2,
		BALL_SIZE, BALL_SIZE)
	if bClicked then
		AddBurst("+" .. FormatAmount(Clicker:GetClickPower(tGame)))
		Clicker:Click()
		Screen.tAnims["clicker-pulse"] = 1
	end

	local flPulse = Screen:Anim("clicker-pulse", 0, 9)
	local flPress = Screen:Anim("clicker-press", bHeld and 0.08 or bHovered and -0.03 or 0, 24)
	if flPulse > 0.02 then
		D.Ring(CENTER, BALL_Y, BALL_SIZE * (1.45 - flPulse * 0.45), ColorAlpha(C.white, 170 * flPulse), 5)
	end

	DrawBall(Clicker:GetBall(tGame), BALL_SIZE * (1 - flPress + flPulse * 0.07))
	DrawTeam(tGame, true)
	DrawBursts()
end

local function IsUnknown(tGame, iUpgrade)
	local tPrevious = CFG.Upgrades[iUpgrade - 1]

	return CFG.Upgrades[iUpgrade].rate and tPrevious.rate and tGame.levels[iUpgrade] == 0
		and tGame.levels[iUpgrade - 1] == 0
end

local function Describe(tGame, iUpgrade)
	local tUpgrade, iLevel = CFG.Upgrades[iUpgrade], tGame.levels[iUpgrade]
	if tUpgrade.prices then
		local tBall = CFG.Balls[iLevel + 2] or CFG.Balls[iLevel + 1]
		local sIcon = tUpgrade.icons[math.min(iLevel + 1, #tUpgrade.icons)]
		return tBall.name, "Clics x" .. tBall.multiplier, sIcon
	end

	if IsUnknown(tGame, iUpgrade) then return "???", "Pokémon inconnu", tUpgrade.icon, SILHOUETTE end

	local sGain = tUpgrade.click and "+" .. FormatAmount(tUpgrade.click) .. " / clic"
		or "+" .. FormatRate(tUpgrade.rate) .. " / s"

	return tUpgrade.name, sGain .. "   •   Niv. " .. iLevel, tUpgrade.icon
end

local function DrawPrice(iPrice, bAffordable, y)
	local cText = bAffordable and C.white or C.muted
	D.Box(13, 276, y + 14, 100, 36, bAffordable and C.green or C.line)
	if not iPrice then
		D.Text("Max", 15, "Bold", 326, y + 32, cText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return
	end

	Picture(CANDY, 292, y + 32, 22)
	D.Text(FormatAmount(iPrice), 15, "Bold", 337, y + 32, cText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function DrawUpgrade(tGame, iUpgrade, y)
	local sId = "clicker-upgrade" .. iUpgrade
	local sName, sDetail, sIcon, cIcon = Describe(tGame, iUpgrade)
	local iPrice = Clicker:GetPrice(tGame, iUpgrade)
	local bAffordable = iPrice ~= nil and tGame.candies >= iPrice and not cIcon
	local bClicked, bHovered, bHeld = Screen:Button(sId, 14, y, 372, ROW_HEIGHT)

	D.Card(16, 14, y, 372, ROW_HEIGHT)
	if bHovered and bAffordable then D.Box(16, 14, y, 372, ROW_HEIGHT, bHeld and C.shadow or C.press) end

	local flBought = Screen:Anim(sId, 0, 6)
	if flBought > 0.02 then D.Box(16, 14, y, 372, ROW_HEIGHT, ColorAlpha(C.green, 110 * flBought)) end

	Picture(sIcon, 48, y + ROW_HEIGHT / 2, 50 + flBought * 10, cIcon)
	D.Text(sName, 17, "Bold", 82, y + 13, C.text)
	D.Text(sDetail, 13, "Medium", 82, y + 36, C.muted)
	DrawPrice(iPrice, bAffordable, y)

	if not bClicked or not bAffordable or not Clicker:Buy(iUpgrade) then return end

	Screen.tAnims[sId] = 1
	Phone:PlaySound("Message", 0.3, 140)
end

local function DrawShop(tGame)
	D.Box(24, 0, SHOP_Y, Screen.W, Screen.H - SHOP_Y, C.background, Argon.RNDX.NO_BL + Argon.RNDX.NO_BR)

	local flContent = #CFG.Upgrades * ROW_STEP + #SECTIONS * TITLE_HEIGHT
	local y = LIST_Y - Screen:Scroll("clicker-shop", 0, LIST_Y, Screen.W, LIST_HEIGHT, flContent)
	D.PushClip(0, LIST_Y, Screen.W, LIST_HEIGHT)
	for _, tSection in ipairs(SECTIONS) do
		D.Text(tSection.title, 16, "Bold", 18, y + 6, C.text)
		y = y + TITLE_HEIGHT
		for i, tUpgrade in ipairs(CFG.Upgrades) do
			if tUpgrade[tSection.field] or tUpgrade.prices and tSection.field == "click" then
				DrawUpgrade(tGame, i, y)
				y = y + ROW_STEP
			end
		end
	end
	D.PopClip()
end

local function DrawGain()
	local tGain = Clicker.tGain
	if not tGain then return end

	local flLeft = GAIN_TIME - (RealTime() - tGain.at)
	if flLeft <= 0 then
		Clicker.tGain = nil
		return
	end

	local iAlpha = 255 * math.min(flLeft, 1)
	D.Box(18, 20, 708, 360, 60, ColorAlpha(OUTLINE, iAlpha * 0.92))
	Picture(CANDY, 52, 738, 34, ColorAlpha(C.white, iAlpha))
	D.Text("+" .. FormatAmount(tGain.amount) .. " bonbons", 17, "Bold", 82, 719, ColorAlpha(C.white, iAlpha))
	D.Text("récoltés par votre équipe en votre absence", 13, "Medium", 82, 742, ColorAlpha(C.white, iAlpha))
end

Phone:RegisterApp("clicker", {
	Draw = function(tPage)
		if not tPage.synced then
			tPage.synced = true
			Clicker:Sync()
		end

		D.Gradient(0, 0, Screen.W, Screen.H, SKY_TOP, SKY_BOTTOM)
		D.Circle(CENTER, BALL_Y, 330, ColorAlpha(C.white, 18))
		D.Circle(CENTER, BALL_Y, 240, ColorAlpha(C.white, 22))

		local tGame = Clicker.tGame
		if tGame then
			Clicker:Advance(tGame)
			DrawStage(tGame)
			DrawShop(tGame)
			DrawGain()
		else
			D.Text("Chargement…", 17, "Medium", CENTER, BALL_Y, C.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		D.Header("PokemonClicker")
	end,
})

