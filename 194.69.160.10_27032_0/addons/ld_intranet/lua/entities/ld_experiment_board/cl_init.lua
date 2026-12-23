-- oink.industries
-- lua source: addons/ld_intranet/lua/entities/ld_experiment_board/cl_init.lua
include("shared.lua")

LD_Intranet = LD_Intranet or {}
if not LD_Intranet.BoardTVStart then
	include("ld_intranet/client/cl_board_tv.lua")
end

local carouselIdx = 1
local carouselNext = 0

local function requestBoard()
	if not LD_Intranet or not LD_Intranet.NET_EXP_BOARD then return end
	if LD_Intranet.ExpBoardSynced then return end
	net.Start(LD_Intranet.NET_EXP_BOARD)
	net.SendToServer()
end

function ENT:Initialize()
	self:DrawShadow(false)
	if LD_Intranet and LD_Intranet.BoardTVEnsureBounds then
		LD_Intranet.BoardTVEnsureBounds(self)
	end
end

function ENT:Draw() end

function ENT:DrawTranslucent()
	if not LD_Intranet or not LD_Intranet.BoardTVStart then return end

	local accent = Color(72, 148, 148)
	local ox, oy, sw, sh = LD_Intranet.BoardTVStart(self, {
		title = "FILE CLASSE D",
		accent = accent,
	})
	if not ox then return end

	local C = LD_Intranet.BoardTV.COL
	local cache = LD_Intranet.ExpBoardCache or { experiences = {}, waitlist = {} }
	local exps = cache.experiences or {}
	local wait = cache.waitlist or {}
	local carSec = 10
	if LD_Intranet.Config then
		carSec = tonumber(LD_Intranet.Config.ExperienceBoardCarouselSec) or 10
	end
	if #exps > 0 and CurTime() >= carouselNext then
		carouselNext = CurTime() + carSec
		carouselIdx = (carouselIdx % #exps) + 1
	end
	if carouselIdx > #exps then carouselIdx = 1 end

	draw.SimpleText(os.date("%H:%M:%S"), "LDBoard.Cap", ox + sw - 20, oy + 48, C.dim, TEXT_ALIGN_RIGHT)

	local mid = ox + sw * 0.58
	surface.SetDrawColor(255, 255, 255, 18)
	surface.DrawRect(mid, oy + 56, 2, sh - 90)

	local headL = "EXPÉRIENCES · CLASSE-D"
	if #exps > 1 then
		headL = string.format("EXPÉRIENCES · CLASSE-D  %d/%d", carouselIdx, #exps)
	end
	draw.SimpleText(headL, "LDBoard.Cap", ox + 20, oy + 56, C.muted)
	if #exps == 0 then
		draw.SimpleText("Aucune expérience n'attend de Classe-D", "LDBoard.Body", ox + 20, oy + 92, C.dim)
	else
		local e = exps[carouselIdx] or exps[1]
		local need = tonumber(e.dNeeded) or 0
		local have = #(e.validated or {})
		local remaining = math.max(0, need - have)
		local domInfo = LD_Intranet.GetResearchDomain and LD_Intranet.GetResearchDomain(e.domain)
		local domLabel = (domInfo and domInfo.label) or tostring(e.domain or "?")
		local domCol = LD_Intranet.GetResearchDomainColor and LD_Intranet.GetResearchDomainColor(e.domain) or accent

		draw.SimpleText(tostring(e.title or "?"), "LDBoard.Body", ox + 20, oy + 82, C.text)
		draw.SimpleText(domLabel, "LDBoard.Cap", ox + 20, oy + 108, domCol)
		surface.SetFont("LDBoard.Cap")
		local dw = select(1, surface.GetTextSize(domLabel))
		local dLine = remaining > 0
			and string.format("  ·  Classe-D %d/%d  (reste %d)", have, need, remaining)
			or string.format("  ·  Classe-D %d/%d  complet", have, need)
		draw.SimpleText(dLine, "LDBoard.Cap", ox + 20 + dw, oy + 108,
			have >= need and C.ok or C.warn)

		local y = oy + 140
		draw.SimpleText("CLASSE-D VALIDÉES", "LDBoard.Cap", ox + 20, y, C.ok)
		y = y + 22
		if have == 0 then
			draw.SimpleText("—", "LDBoard.Mono", ox + 20, y, C.dim)
			y = y + 22
		else
			for _, name in ipairs(e.validated or {}) do
				draw.SimpleText(tostring(name), "LDBoard.Mono", ox + 20, y, C.text)
				y = y + 22
				if y > oy + sh - 90 then break end
			end
		end
		if e.called and #e.called > 0 then
			y = y + 4
			local flash = math.floor(CurTime() * 2) % 2 == 0
			draw.SimpleText("CLASSE-D APPELÉES", "LDBoard.Cap", ox + 20, y, flash and C.warn or C.dim)
			y = y + 22
			for _, name in ipairs(e.called) do
				draw.SimpleText(tostring(name), "LDBoard.Mono", ox + 20, y, C.warn)
				y = y + 22
				if y > oy + sh - 50 then break end
			end
		end
	end

	draw.SimpleText("FILE CLASSE-D", "LDBoard.Cap", mid + 20, oy + 56, C.muted)
	local wy = oy + 92
	for i, row in ipairs(wait) do
		if i > 10 then break end
		draw.SimpleText(string.format("%02d  %s", i, tostring(row.name or "?")),
			"LDBoard.Mono", mid + 20, wy, i <= 3 and C.text or C.muted)
		wy = wy + 28
		if wy > oy + sh - 50 then break end
	end
	if #wait == 0 then
		draw.SimpleText("File vide", "LDBoard.Body", mid + 20, oy + 92, C.dim)
	end

	draw.SimpleText("E · rejoindre / quitter la file (Classe D)", "LDBoard.Cap", ox + 20, oy + sh - 28, C.dim)

	LD_Intranet.BoardTVEnd()
end

-- Le serveur diffuse ensuite les changements à tous les clients.
if LD_Intranet.BoardTVRegisterPoll and not LD_Intranet.ExpBoardSynced then
	LD_Intranet.BoardTVRegisterPoll("exp", "ld_experiment_board", 8, requestBoard)
end

