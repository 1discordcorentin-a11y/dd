-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/tattoo/client/cl_interface.lua
local CFG = Aeris.Tattoo.Config
local ZA = Aeris.ZA

local TAB_NEW, TAB_MINE = 1, 2
local FRAME_H = 640
local LEFT_W = 548
local TOP_Y = 52
local MOTIF_COLS, MOTIF_SIZE = 9, 53
local MOTIF_GAP = 8
local SWATCH_SIZE = 34
local BUTTON_H = 44
local PREVIEW_FOV = 30
local PREVIEW_ZOOM = 0.6
local LIGHT_CLOTHES = {haut = "upb0020_00", bas = "lwb0006_00", chaussures = "p0_ftw0000_00", jambes = "p0_lgw0000_00",
	gants = "p0_glv0000_00"}
local BELLY_TOP = "upb0018_00"

local UI, COLORS

local function getMotif(sKey)
	return Material(ZA.PATH .. "compo/motif_" .. sKey)
end

local function getSheet()
	local tDraft = LocalPlayer():GetTrainerDraft()

	return tDraft and Aeris.CharacterCreator:GetSheet(tDraft)
end

local function updatePreview(tState)
	tState.base = getSheet()
	if not tState.base then return end

	local tSheet = table.Copy(tState.base)
	local sAnchor = tState.tattoo.ancre
	if tState.tab == TAB_NEW then
		table.insert(tSheet.tatouages, table.Copy(tState.tattoo))
	else
		sAnchor = tState.selected and tSheet.tatouages[tState.selected] and tSheet.tatouages[tState.selected].ancre or sAnchor
	end

	if ZA.ANCHOR_BY_KEY[sAnchor].sheet ~= "visage" then
		tSheet.objets = table.Merge(table.Copy(LIGHT_CLOTHES), {coiffure = tSheet.objets.coiffure})
		if sAnchor == "ventre" then tSheet.objets.haut = BELLY_TOP end
	else
		tSheet.frange = 0
		tSheet.objets.lunettes = nil
	end
	tState.view = ZA.VIEWS[ZA.ANCHOR_VIEWS[sAnchor] or "tete"]
	tState.draft = {za = tSheet, zaSlot = 1}
end

local function addMotifs(vParent, tState)
	for i, tMotif in ipairs(ZA.MOTIFS) do
		local vCard = vParent:Add("Aeris:Button")
		local iStep = RY(MOTIF_SIZE + MOTIF_GAP)
		vCard:SetPos((i - 1) % MOTIF_COLS * iStep, math.floor((i - 1) / MOTIF_COLS) * iStep)
		vCard:SetSize(RY(MOTIF_SIZE), RY(MOTIF_SIZE))
		vCard:SetText("")
		vCard:SetTooltip(tMotif.name)
		vCard.Paint = function(self, w, h)
			local iPad = RY(8)
			UI.DrawCard(self, w, h, tState.tattoo.motif == tMotif.key)
			Argon.RNDX.DrawMaterial(0, iPad, iPad, w - iPad * 2, h - iPad * 2, COLORS.Text, getMotif(tMotif.key))
		end
		vCard.DoClick = function()
			tState.tattoo.motif = tMotif.key
			updatePreview(tState)
		end
	end
end

local function addInks(vParent, tState, iX, iY, iW)
	local tInks = ZA.PALETTES.encre
	local iSize = RY(SWATCH_SIZE)
	for i, cInk in ipairs(tInks) do
		local vSwatch = vParent:Add("Aeris:Button")
		vSwatch:SetPos(iX + (i - 1) * (iW - iSize) / (#tInks - 1), iY)
		vSwatch:SetSize(iSize, iSize)
		vSwatch:SetText("")
		vSwatch.Paint = function(self, w, h)
			local tColor = tState.tattoo.couleur
			local bSelected = tColor[1] == cInk.r and tColor[2] == cInk.g and tColor[3] == cInk.b
			Argon.RNDX.DrawCircle(w / 2, h / 2, w - RY(4), cInk)
			Argon.RNDX.DrawCircleOutlined(w / 2, h / 2, w, (bSelected or self:IsHovered()) and COLORS.Brand or COLORS.Line,
				bSelected and RY(3) or RY(1))
		end
		vSwatch.DoClick = function()
			tState.tattoo.couleur = {cInk.r, cInk.g, cInk.b}
			updatePreview(tState)
		end
	end
end

local function addSliders(vParent, tState, iY, iW)
	local iGap = RY(24)
	local tColumns = {}
	for i = 1, 2 do
		tColumns[i] = vParent:Add("DPanel")
		tColumns[i]:SetPos((i - 1) * (iW + iGap) / 2, iY)
		tColumns[i]:SetSize((iW - iGap) / 2 + RY(14), RY(160))
		tColumns[i].Paint = nil
	end

	local tSliders = {
		{key = "taille", name = "Taille", min = 1, max = 16, format = function(fl) return string.format("%.1f cm", fl) end},
		{key = "x", name = "Position horizontale", min = -6, max = 6, default = 0},
		{key = "angle", name = "Rotation", min = -180, max = 180, default = 0,
			format = function(fl) return math.Round(fl) .. "°" end},
		{key = "y", name = "Position verticale", min = -6, max = 6, default = 0},
		{key = "force", name = "Opacité", min = 0.1, max = 1, format = function(fl) return math.Round(fl * 100) .. " %" end}
	}
	for i, tSlider in ipairs(tSliders) do
		tSlider.get = function() return tState.tattoo[tSlider.key] end
		tSlider.set = function(fl)
			tState.tattoo[tSlider.key] = fl
			updatePreview(tState)
		end
		tSlider.commit = function() end
		ZA.UI.Slider(tColumns[(i - 1) % 2 + 1], tSlider)
	end
end

local function getAnchorOptions()
	local tOptions = {}
	for i, tAnchor in ipairs(ZA.ANCHORS) do tOptions[i] = {id = tAnchor.key, label = tAnchor.name} end

	return tOptions
end

local function buildNew(vPanel, tState)
	local iW = vPanel:GetWide()
	addMotifs(vPanel, tState)

	local iY = RY((MOTIF_SIZE + MOTIF_GAP) * 2 + 10)
	local iDropW = RY(190)
	addInks(vPanel, tState, iDropW + RY(16), iY + RY(3), iW - iDropW - RY(16))
	addSliders(vPanel, tState, iY + RY(UI.BAR_H + 14), iW)
	UI.CreateDropdown(vPanel, 0, iY, iDropW, RY(UI.BAR_H), getAnchorOptions(), function(sId)
		tState.tattoo.ancre, tState.tattoo.x, tState.tattoo.y = sId, 0, 0
		updatePreview(tState)
	end)
end

local function addRow(vPanel, tState, iIndex, tTattoo)
	local iH = RY(58)
	local vRow = vPanel:Add("Aeris:Button")
	vRow:SetPos(0, (iIndex - 1) * (iH + RY(8)))
	vRow:SetSize(vPanel:GetWide(), iH)
	vRow:SetText("")
	vRow.Paint = function(self, w, h)
		local tInk = tTattoo.couleur
		UI.DrawCard(self, w, h, tState.selected == iIndex)
		Argon.RNDX.DrawMaterial(0, RY(12), RY(9), RY(40), RY(40), Color(tInk[1], tInk[2], tInk[3]), getMotif(tTattoo.motif))
		draw.SimpleText(ZA.MOTIF_BY_KEY[tTattoo.motif].name, Aeris:Font(21, "Bold"), RY(66), h / 2, COLORS.Text,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(ZA.ANCHOR_BY_KEY[tTattoo.ancre].name, Aeris:Font(19, "Medium"), w - RY(16), h / 2, COLORS.Soft,
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
	vRow.DoClick = function()
		tState.selected = iIndex
		updatePreview(tState)
	end
end

local function buildMine(vPanel, tState)
	local tTattoos = tState.base.tatouages
	if not tTattoos[1] then
		local vEmpty = UI.CreateText(vPanel, "Vous n'avez aucun tatouage.")
		vEmpty:SetPos(0, RY(60))
		vEmpty:SetSize(vPanel:GetWide(), RY(40))
	end
	for i, tTattoo in ipairs(tTattoos) do addRow(vPanel, tState, i, tTattoo) end
end

local function getAction(tState)
	local iMoney = LocalPlayer():getDarkRPVar("money") or 0
	if tState.tab == TAB_MINE then
		if not tState.selected or not tState.base.tatouages[tState.selected] then return {label = "Choisissez un tatouage"} end

		return {
			label = "Retirer",
			danger = true,
			price = CFG.Prices.remove,
			run = iMoney >= CFG.Prices.remove and function()
				net.Start("Aeris:Tattoo:Remove")
				net.WriteEntity(tState.npc)
				net.WriteUInt(tState.selected, 4)
				net.SendToServer()
			end or nil
		}
	end
	if #tState.base.tatouages >= ZA.Config.MaxTattoos then return {label = ZA.Config.MaxTattoos .. " tatouages au plus"} end

	return {
		label = "Tatouer",
		price = CFG.Prices.add,
		run = iMoney >= CFG.Prices.add and function()
			net.Start("Aeris:Tattoo:Buy")
			net.WriteEntity(tState.npc)
			Aeris.Tattoo:Write(tState.tattoo)
			net.SendToServer()
		end or nil
	}
end

local function addPreview(vContent, tState, iX, iW, iH)
	local iStageH = iH - RY(BUTTON_H + 10)
	local vStage = UI.CreateStage(vContent, iX, 0, iW, iStageH, {
		model = ZA.Sheet.GetHeadModel(tState.draft.za),
		settings = {yaw = 0, interactive = true}
	})
	local vModel = vStage.vModel
	Aeris.CharacterCreator.BodyParts:HookModelPanel(vModel, function() return tState.draft end)

	local fnLayout = vModel.LayoutEntity
	vModel.LayoutEntity = function(self, ent)
		local tView = tState.view
		if self.tLastView ~= tView then
			self.tLastView = tView
			Aeris.ModelView:ResetOrbit(self)
		end
		self.tModelViewSettings.yaw = tView.yaw or 0
		fnLayout(self, ent)

		local vBone = ent:GetBonePosition(ent:LookupBone(tView.bone) or 0) or ent:GetPos()
		local vLookAt = vBone + Vector(0, 0, tView.up)
		local vCamPos = vLookAt + Vector(tView.distance * PREVIEW_ZOOM, 0, tView.distance * PREVIEW_ZOOM * math.sin(math.rad(tView.pitch)))
		self:SetFOV(PREVIEW_FOV)
		Aeris.ModelView:StoreBaseCamera(self, vLookAt, vCamPos, PREVIEW_FOV)
		Aeris.ModelView:ApplyOrbitCamera(self)
	end

	local vAction = UI.CreateButton(vContent, function() return getAction(tState) end)
	vAction:SetSize(iW, RY(BUTTON_H))
	vAction:SetPos(iX, iH - RY(BUTTON_H))
end

function Aeris.Tattoo:OpenInterface(eNPC)
	if not getSheet() then
		notification.AddLegacy("Seuls les dresseurs peuvent se faire tatouer.", NOTIFY_ERROR, 4)
		surface.PlaySound("buttons/button10.wav")
		return
	end

	UI = Aeris.NPC.UI
	COLORS = UI.Colors

	local cInk = ZA.PALETTES.encre[1]
	local tState = {
		npc = eNPC,
		tab = TAB_NEW,
		tattoo = {motif = ZA.MOTIFS[1].key, ancre = ZA.ANCHORS[1].key, taille = 4, angle = 0, x = 0, y = 0, force = 0.9,
			couleur = {cInk.r, cInk.g, cInk.b}}
	}
	updatePreview(tState)

	local vFrame = UI.CreateFrame(self, FRAME_H, CFG.UI.title)
	local vPanel

	local function build()
		if IsValid(vPanel) then vPanel:Remove() end

		vPanel = vFrame:Add("DPanel")
		vPanel:SetPos(RY(UI.MAIN_X), RY(UI.CONTENT_Y + TOP_Y))
		vPanel:SetSize(RY(LEFT_W), RY(FRAME_H - UI.PADDING - UI.CONTENT_Y - TOP_Y))
		vPanel.Paint = nil
		local fnBuild = tState.tab == TAB_NEW and buildNew or buildMine
		fnBuild(vPanel, tState)
	end

	vFrame.Tick = function()
		local tSheet = getSheet()
		if not tSheet or tSheet == tState.base then return end

		tState.selected = nil
		updatePreview(tState)
		if tState.tab == TAB_MINE then build() end
	end

	UI.CreateSidebar(vFrame, eNPC, CFG.UI.npc_model)
	local iX, iH = LEFT_W + 16, FRAME_H - UI.PADDING - UI.CONTENT_Y
	local vContent = vFrame:Add("DPanel")
	vContent:SetPos(RY(UI.MAIN_X + iX), RY(UI.CONTENT_Y))
	vContent:SetSize(RY(UI.MAIN_W - iX), RY(iH))
	vContent.Paint = nil
	UI.SlideIn(vContent, vFrame, 0.08, 0, 0.6)
	addPreview(vContent, tState, 0, RY(UI.MAIN_W - iX), RY(iH))
	UI.CreateTabBar(vFrame, {"Nouveau", "Mes tatouages"}, function() return tState.tab end, function(iTab)
		tState.tab, tState.selected = iTab, nil
		updatePreview(tState)
		build()
	end)
	build()
end

