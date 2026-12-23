-- oink.industries
-- lua source: addons/ld_intranet/lua/entities/ld_detention_board/cl_init.lua
include("shared.lua")

LD_Intranet = LD_Intranet or {}
if not LD_Intranet.BoardTVStart then
	include("ld_intranet/client/cl_board_tv.lua")
end
LD_Intranet.DetentionBoardCache = LD_Intranet.DetentionBoardCache or { cells = {} }

net.Receive(LD_Intranet.NET_DETENTION_BOARD, function()
	local len = net.ReadUInt(16)
	LD_Intranet.DetentionBoardCache = LD_Intranet.NetUnpack(net.ReadData(len), len)
end)

function ENT:Initialize()
	if LD_Intranet.BoardTVEnsureBounds then LD_Intranet.BoardTVEnsureBounds(self) end
end

function ENT:Draw() end

function ENT:DrawTranslucent()
	if LD_Intranet.IsModuleEnabled and not LD_Intranet.IsModuleEnabled("detention") then return end
	if not LD_Intranet.IsSquadEligible(LocalPlayer()) then return end
	if not LD_Intranet.BoardTVStart then return end

	local accent = Color(194, 59, 59)
	local ox, oy, sw, sh = LD_Intranet.BoardTVStart(self, {
		title = "DÉTENTION",
		accent = accent,
		led = accent,
	})
	if not ox then return end

	local C = LD_Intranet.BoardTV.COL
	local cells = (LD_Intranet.DetentionBoardCache or {}).cells or {}
	draw.SimpleText("Casiers / occupants", "LDBoard.Title", ox + 20, oy + 56, accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	local y = oy + 110
	for i, c in ipairs(cells) do
		if i > 9 then break end
		local occ = c.occupants or {}
		local who = #occ > 0 and ((occ[1].matricule ~= "" and occ[1].matricule) or occ[1].steamid) or "libre"
		draw.SimpleText(tostring(c.label or "?"), "LDBoard.Body", ox + 28, y, C.text, TEXT_ALIGN_LEFT)
		draw.SimpleText(tostring(who), "LDBoard.Body", ox + sw - 28, y, #occ > 0 and accent or C.muted, TEXT_ALIGN_RIGHT)
		y = y + 36
	end
	if #cells == 0 then
		draw.SimpleText("Aucun casier configuré", "LDBoard.Body", ox + sw * 0.5, oy + sh * 0.55, C.muted, TEXT_ALIGN_CENTER)
	end

	LD_Intranet.BoardTVEnd()
end

if LD_Intranet.BoardTVRegisterPoll then
	LD_Intranet.BoardTVRegisterPoll("detention", "ld_detention_board", 8, function()
		if not LD_Intranet.IsModuleEnabled or not LD_Intranet.IsModuleEnabled("detention") then return end
		if not LD_Intranet.NET_DETENTION_BOARD or not LD_Intranet.IsSquadEligible(LocalPlayer()) then return end
		net.Start(LD_Intranet.NET_DETENTION_BOARD)
		net.SendToServer()
	end)
end

