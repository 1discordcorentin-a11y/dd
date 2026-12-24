-- oink.industries
-- lua source: addons/ld_intranet/lua/entities/ld_research_board/cl_init.lua
include("shared.lua")

LD_Intranet = LD_Intranet or {}
if not LD_Intranet.BoardTVStart then
	include("ld_intranet/client/cl_board_tv.lua")
end

function ENT:Initialize()
	if LD_Intranet.BoardTVEnsureBounds then LD_Intranet.BoardTVEnsureBounds(self) end
end

function ENT:Draw() end

function ENT:DrawTranslucent()
	if LD_Intranet.IsModuleEnabled and not LD_Intranet.IsModuleEnabled("research_board") then return end
	if not LD_Intranet.BoardTVStart then return end

	local cache = LD_Intranet.ResearchBoardTVCache or {}
	local domains = cache.domains or LD_Intranet.ResearchDomains or {}
	local byDomain = cache.byDomain or {}
	local idx = math.floor(CurTime() / 5) % math.max(1, #domains) + 1
	local dom = domains[idx]
	local entries = (dom and byDomain[dom.id]) or {}
	local col = (dom and LD_Intranet.GetResearchDomainColor and LD_Intranet.GetResearchDomainColor(dom.id))
		or Color(72, 148, 148)
	local title = "DOMAINES · " .. (dom and dom.label or "Recherche")

	local ox, oy, sw, sh = LD_Intranet.BoardTVStart(self, {
		title = title,
		accent = col,
		led = col,
	})
	if not ox then return end

	local C = LD_Intranet.BoardTV.COL
	local y = oy + 56
	draw.SimpleText(dom and dom.label or "Recherche", "LDBoard.Title", ox + 20, y, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	draw.SimpleText("Specialites scientifiques", "LDBoard.Body", ox + 20, y + 40, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	y = oy + 120
	for i, e in ipairs(entries) do
		if i > 6 then break end
		draw.SimpleText(tostring(i) .. ". " .. tostring(e.name or "?"), "LDBoard.Body", ox + 28, y, C.text, TEXT_ALIGN_LEFT)
		draw.SimpleText("grade " .. tostring(e.level or 0), "LDBoard.Body", ox + sw - 28, y, col, TEXT_ALIGN_RIGHT)
		y = y + 34
	end
	if #entries == 0 then
		draw.SimpleText("Aucun profil enregistre", "LDBoard.Body", ox + sw * 0.5, oy + sh * 0.55, C.muted, TEXT_ALIGN_CENTER)
	end

	LD_Intranet.BoardTVEnd()
end

if LD_Intranet.BoardTVRegisterPoll then
	LD_Intranet.BoardTVRegisterPoll("research", "ld_research_board", 8, function()
		if not LD_Intranet.IsModuleEnabled or not LD_Intranet.IsModuleEnabled("research_board") then return end
		if not LD_Intranet.NET_RESEARCH_BOARD then return end
		net.Start(LD_Intranet.NET_RESEARCH_BOARD)
		net.WriteString("board")
		net.SendToServer()
	end)
end

