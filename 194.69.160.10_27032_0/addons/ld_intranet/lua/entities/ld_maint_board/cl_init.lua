-- oink.industries
-- lua source: addons/ld_intranet/lua/entities/ld_maint_board/cl_init.lua
include("shared.lua")

LD_Intranet = LD_Intranet or {}
if not LD_Intranet.BoardTVStart then
	include("ld_intranet/client/cl_board_tv.lua")
end
LD_Intranet.MaintBoardCache = LD_Intranet.MaintBoardCache or { tickets = {} }

net.Receive(LD_Intranet.NET_MAINT_BOARD, function()
	local len = net.ReadUInt(16)
	LD_Intranet.MaintBoardCache = LD_Intranet.NetUnpack(net.ReadData(len), len)
end)

function ENT:Initialize()
	if LD_Intranet.BoardTVEnsureBounds then LD_Intranet.BoardTVEnsureBounds(self) end
end

function ENT:Draw() end

function ENT:DrawTranslucent()
	if LD_Intranet.IsModuleEnabled and not LD_Intranet.IsModuleEnabled("maint") then return end
	if not LD_Intranet.BoardTVStart then return end

	local accent = Color(212, 160, 23)
	local ox, oy, sw, sh = LD_Intranet.BoardTVStart(self, {
		title = "MAINTENANCE",
		accent = accent,
		led = accent,
	})
	if not ox then return end

	local C = LD_Intranet.BoardTV.COL
	local tickets = (LD_Intranet.MaintBoardCache or {}).tickets or {}
	draw.SimpleText("Tickets ouverts", "LDBoard.Title", ox + 20, oy + 56, accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	local y = oy + 110
	for i, t in ipairs(tickets) do
		if i > 9 then break end
		draw.SimpleText(tostring(t.title or "?"), "LDBoard.Body", ox + 28, y, C.text, TEXT_ALIGN_LEFT)
		draw.SimpleText(string.upper(tostring(t.status or "")), "LDBoard.Body", ox + sw - 28, y, C.muted, TEXT_ALIGN_RIGHT)
		y = y + 36
	end
	if #tickets == 0 then
		draw.SimpleText("Aucun ticket ouvert", "LDBoard.Body", ox + sw * 0.5, oy + sh * 0.55, C.muted, TEXT_ALIGN_CENTER)
	end

	LD_Intranet.BoardTVEnd()
end

if LD_Intranet.BoardTVRegisterPoll then
	LD_Intranet.BoardTVRegisterPoll("maint", "ld_maint_board", 8, function()
		if not LD_Intranet.IsModuleEnabled or not LD_Intranet.IsModuleEnabled("maint") then return end
		if not LD_Intranet.NET_MAINT_BOARD then return end
		net.Start(LD_Intranet.NET_MAINT_BOARD)
		net.SendToServer()
	end)
end

