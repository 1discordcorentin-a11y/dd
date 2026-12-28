-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/animation-wheel/client/menu.lua
local FRAME_W = 380
local FRAME_H = 820
local MARGIN = 40
local PADDING = 24
local HEADER_H = 84
local CATEGORY_H = 44
local ROW_H = 46
local ROW_GAP = 6
local STOP_H = 52
local RADIUS = 28
local ROW_RADIUS = 14
local HOVER_SPEED = 10
local INDEX_BITS = 8

local WHITE = Color(255, 255, 255)
local SURFACE = Color(231, 242, 253)
local INK = Color(11, 34, 82)
local TEXT = Color(24, 40, 59)
local BRAND = Color(28, 123, 236)
local STOP = Color(229, 72, 77)
local GRIP = Color(223, 223, 223)
local SHADOW = Color(0, 0, 0, 255 * 0.2)

local CFG = Aeris.AnimationWheel.Config
local frame

local function playAnimation(index)
	net.Start("Aeris:AnimationWheel:Animation")
	net.WriteUInt(index, INDEX_BITS)
	net.SendToServer()
end

local function addButton(parent, label, color, hoverColor, onClick)
	local button = parent:Add("Aeris:Button")
	button:SetText("")
	button.hover = 0
	button.DoClick = onClick
	button.Paint = function(self, w, h)
		local RNDX = Argon.RNDX
		if not RNDX then return end

		self.hover = Lerp(math.min(1, FrameTime() * HOVER_SPEED), self.hover, self:IsHovered() and 1 or 0)
		RNDX.Draw(RY(ROW_RADIUS), 0, 0, w, h, color)
		RNDX.Draw(RY(ROW_RADIUS), 0, 0, w, h, ColorAlpha(hoverColor, 255 * self.hover))
		draw.SimpleText(label, Aeris:Font(20, "SemiBold"), RY(16), h / 2, self:IsHovered() and WHITE or TEXT,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	return button
end

local function addCategory(list, name)
	local title = list:Add("DPanel")
	title:Dock(TOP)
	title:SetTall(RY(CATEGORY_H))
	title.Paint = function(_, _, h)
		draw.SimpleText(name, Aeris:Font(22, "Bold"), 0, h - RY(8), BRAND, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	end
end

local function fillList(list)
	local lastCategory
	for index, animation in ipairs(CFG.MenuAnimations) do
		if animation.category ~= lastCategory then
			lastCategory = animation.category
			addCategory(list, lastCategory)
		end

		local row = addButton(list, animation.name, SURFACE, BRAND, function()
			playAnimation(#CFG.Animations + index)
		end)
		row:Dock(TOP)
		row:DockMargin(0, 0, RY(10), RY(ROW_GAP))
		row:SetTall(RY(ROW_H))
	end
end

local function openMenu()
	if IsValid(frame) then
		frame:Remove()

		return
	end
	if not Aeris:IsAdmin(LocalPlayer()) then return end

	frame = vgui.Create("Aeris:Frame")
	frame:SetSize(RY(FRAME_W), RY(FRAME_H))
	frame:SetPos(ScrW() - RY(FRAME_W + MARGIN), (ScrH() - RY(FRAME_H)) / 2)
	frame:DockPadding(RY(PADDING), RY(HEADER_H), RY(PADDING), RY(PADDING))
	frame:MakePopup()
	frame:SetKeyboardInputEnabled(false)
	frame.Paint = function(_, w, h)
		local RNDX = Argon.RNDX
		if not RNDX then return end

		RNDX.DrawShadows(RY(RADIUS), 0, 0, w, h, SHADOW, RY(10), RY(20))
		RNDX.Draw(RY(RADIUS), 0, 0, w, h, WHITE)
		draw.SimpleText("Animations", Aeris:Font(36, "ExtraBold"), RY(PADDING), RY(HEADER_H) / 2, INK,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	local stop = addButton(frame, "Arrêter l'animation", SURFACE, STOP, function()
		playAnimation(0)
	end)
	stop:Dock(BOTTOM)
	stop:DockMargin(0, RY(12), 0, 0)
	stop:SetTall(RY(STOP_H))

	local list = frame:Add("DScrollPanel")
	list:Dock(FILL)
	local bar = list:GetVBar()
	bar:SetWide(RY(4))
	bar:SetHideButtons(true)
	bar.Paint = nil
	bar.btnGrip.Paint = function(_, w, h)
		if Argon.RNDX then Argon.RNDX.Draw(RY(2), 0, 0, w, h, GRIP) end
	end
	Aeris.SetupSmoothScroll(list, bar)
	fillList(list)
end

concommand.Add("aeris_animations", openMenu)

