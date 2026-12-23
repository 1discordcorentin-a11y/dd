-- oink.industries
-- lua source: addons/ld_netui/lua/ld_netui/client/cl_home.lua
-- LDNet kit · HomeRadial (accueil A.R.O.S.) · .cursor/DESIGN_NET.md
LDNet = LDNet or {}

local S = function(v) return LDNet.S(v) end
local C = LDNet.C
local floor = math.floor
local min = math.min
local cos, sin, rad = math.cos, math.sin, math.rad

local ICON_CACHE = {}

--[[
LDNet.IconMat — Material PNG ld_content/icons/<name>.png (cache).
@param name string  sans extension
@return IMaterial|nil
]]
function LDNet.IconMat(name)
	if not name or name == "" then return nil end
	local cached = ICON_CACHE[name]
	if cached ~= nil then
		return cached ~= false and cached or nil
	end
	local path = "ld_content/icons/" .. name .. ".png"
	local mat = Material(path, "smooth noclamp")
	if not mat or mat:IsError() then
		ICON_CACHE[name] = false
		return nil
	end
	ICON_CACHE[name] = mat
	return mat
end

-- Branches defaut A.R.O.S. (pas de noeud haut)
-- Angles ecran : 0=droite, 90=bas, 180=gauche
local DEFAULT_NODES = {
	{ id = "admin", label = "Administration", icon = "suitcase", ang = 180 },
	{ id = "secu", label = "Sécurité", icon = "lock", ang = 0 },
	{ id = "rech", label = "Recherche", icon = "atomic-nuclear-radiation", ang = 135 },
	{ id = "ops", label = "Opérations", icon = "setting", ang = 45 },
}

--[[
LDNet.HomeRadial — menu hub radial (4 depts).
@param parent Panel
@param opts table?
  nodes table?  override DEFAULT_NODES
  onSelect function(id, node)
@return Panel
]]
function LDNet.HomeRadial(parent, opts)
	opts = opts or {}
	LDNet.CreateFonts()
	local nodes = opts.nodes or DEFAULT_NODES

	local root = vgui.Create("DPanel", parent)
	root:Dock(FILL)
	root:SetPaintBackground(false)
	root._nodes = nodes
	root._btns = {}

	LDNet.PlaySfx("appear", 0.28)

	local logoMat = LDNet.IconMat("aros")

	root.Paint = function(self, w, h)
		local cx, cy = w * 0.5, h * 0.46
		local span = min(w, h)
		local ray = span * 0.38
		local nodeR = S(58)

		-- Spokes 3px (gap hub → avant bord des cercles)
		local hubGap = S(64)
		local thick = 3
		local tipInset = S(14)
		for _, n in ipairs(self._nodes) do
			local a = rad(n.ang or 0)
			local sx = cx + cos(a) * hubGap
			local sy = cy + sin(a) * hubGap
			local ex = cx + cos(a) * (ray - nodeR - tipInset)
			local ey = cy + sin(a) * (ray - nodeR - tipInset)
			local nx, ny = -sin(a), cos(a)
			surface.SetDrawColor(C.sep.r, C.sep.g, C.sep.b, 170)
			for o = 0, thick - 1 do
				local ox, oy = nx * (o - (thick - 1) * 0.5), ny * (o - (thick - 1) * 0.5)
				surface.DrawLine(
					floor(sx + ox), floor(sy + oy),
					floor(ex + ox), floor(ey + oy)
				)
			end
		end

		-- Logo AROS (haut) ; titre aligne sur l'axe des spokes horizontaux
		local logoSize = S(168)
		local logoY = cy - S(110)
		if logoMat then
			surface.SetMaterial(logoMat)
			surface.SetDrawColor(255, 255, 255, 245)
			surface.DrawTexturedRect(floor(cx - logoSize * 0.5), floor(logoY - logoSize * 0.5), logoSize, logoSize)
		end
		draw.SimpleText(LDNet.Brand.wordmark, "LDN.BrandHero", cx, cy, C.tealBright, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText("INTRANET", "LDN.CaptionB", cx, cy + S(28), C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	local function layoutNodes()
		if not IsValid(root) then return end
		local w, h = root:GetWide(), root:GetTall()
		if w < 8 or h < 8 then return end
		local cx, cy = w * 0.5, h * 0.46
		local ray = min(w, h) * 0.38
		local btnSize = S(116)
		local half = floor(btnSize * 0.5)
		local labelH = S(24)

		for i, n in ipairs(root._nodes) do
			local btn = root._btns[i]
			if IsValid(btn) then
				local a = rad(n.ang or 0)
				local x = floor(cx + cos(a) * ray - half)
				local y = floor(cy + sin(a) * ray - half)
				btn:SetSize(btnSize, btnSize + labelH)
				btn:SetPos(x, y)
			end
		end
	end

	for i, n in ipairs(nodes) do
		local btn = vgui.Create("DButton", root)
		btn:SetText("")
		btn:SetCursor("hand")
		btn:SetTooltip(n.label or n.id)
		btn._node = n
		btn._hover = 0
		btn._mat = LDNet.IconMat(n.icon)

		btn.Think = function(self)
			local t = self:IsHovered() and 1 or 0
			self._hover = Lerp(FrameTime() * 14, self._hover or 0, t)
		end

		btn.Paint = function(self, w, h)
			local hv = self._hover or 0
			local iconBox = w
			local r = floor(iconBox * 0.5)
			local bg = Color(
				floor(C.card.r + (C.teal.r - C.card.r) * hv * 0.18),
				floor(C.card.g + (C.teal.g - C.card.g) * hv * 0.18),
				floor(C.card.b + (C.teal.b - C.card.b) * hv * 0.18),
				255
			)
			draw.RoundedBox(r, 0, 0, iconBox, iconBox, bg)

			local mat = self._mat
			local pad = S(22)
			if mat then
				surface.SetMaterial(mat)
				surface.SetDrawColor(255, 255, 255, floor(210 + hv * 45))
				surface.DrawTexturedRect(pad, pad, iconBox - pad * 2, iconBox - pad * 2)
			else
				draw.SimpleText("?", "LDN.Headline", iconBox * 0.5, iconBox * 0.5, C.tealBright, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end

			draw.SimpleText(n.label or "", "LDN.CaptionB", w * 0.5, iconBox + S(4), C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
			return true
		end

		btn.DoClick = function(self)
			LDNet.PlaySfx("click")
			if opts.onSelect then
				opts.onSelect(self._node.id, self._node)
			end
		end

		root._btns[i] = btn
	end

	root.PerformLayout = function()
		layoutNodes()
	end

	root.OnSizeChanged = function()
		layoutNodes()
	end

	timer.Simple(0, function()
		if IsValid(root) then layoutNodes() end
	end)

	return root
end

