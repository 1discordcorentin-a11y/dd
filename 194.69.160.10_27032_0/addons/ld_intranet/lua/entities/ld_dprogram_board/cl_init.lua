-- oink.industries
-- lua source: addons/ld_intranet/lua/entities/ld_dprogram_board/cl_init.lua
include("shared.lua")

LD_Intranet = LD_Intranet or {}
if not LD_Intranet.BoardTVStart then
	include("ld_intranet/client/cl_board_tv.lua")
end
LD_Intranet.DProgramBoardCache = LD_Intranet.DProgramBoardCache or {}

net.Receive(LD_Intranet.NET_DPROGRAM_BOARD, function()
	local len = net.ReadUInt(16)
	LD_Intranet.DProgramBoardCache = LD_Intranet.NetUnpack(net.ReadData(len), len) or {}
	LD_Intranet.DProgramBoardSyncedAt = CurTime()
end)

function ENT:Initialize()
	if LD_Intranet.BoardTVEnsureBounds then LD_Intranet.BoardTVEnsureBounds(self) end
end

function ENT:Draw() end

local function fmtMin(m, per)
	if LD_Intranet.DProgramFormatMin then return LD_Intranet.DProgramFormatMin(m, per) end
	return string.format("+%dm", math.floor(tonumber(m) or 0))
end

function ENT:DrawTranslucent()
	if LD_Intranet.IsModuleEnabled and not LD_Intranet.IsModuleEnabled("dprogram") then return end
	if not LD_Intranet.BoardTVStart then return end

	local accent = Color(52, 118, 210)
	local cache = LD_Intranet.DProgramBoardCache or {}
	local cur = cache.current
	local nxt = cache.next
	local per = tonumber(cache.periodMin) or 20
	if cur and LD_Intranet.GetDProgramKindColor then
		accent = LD_Intranet.GetDProgramKindColor(cur.kind, false)
	end

	local ox, oy, sw, sh = LD_Intranet.BoardTVStart(self, {
		title = "PENITENCIER · boucle " .. tostring(per) .. " min",
		accent = accent,
		led = accent,
	})
	if not ox then return end

	local C = LD_Intranet.BoardTV.COL
	local nowMin = tonumber(cache.nowMin) or 0
	local wall = tostring(cache.wallClock or os.date("%H:%M"))
	draw.SimpleText(
		string.format("EN COURS · %d/%d min  ·  %s", nowMin, per, wall),
		"LDBoard.Cap", ox + 20, oy + 52, C.dim
	)
	if cur then
		local title = tostring(cur.label ~= "" and cur.label or (LD_Intranet.GetDProgramKindLabel and LD_Intranet.GetDProgramKindLabel(cur.kind) or cur.kind))
		draw.SimpleText(title, "LDBoard.Title", ox + 20, oy + 78, accent)
		draw.SimpleText(fmtMin(cur.startMin, per) .. "  →  " .. fmtMin(cur.endMin, per), "LDBoard.Body", ox + 20, oy + 120, C.muted)
	else
		draw.SimpleText("Hors creneau", "LDBoard.Title", ox + 20, oy + 78, C.muted)
	end

	if nxt then
		local nt = tostring(nxt.label ~= "" and nxt.label or (LD_Intranet.GetDProgramKindLabel and LD_Intranet.GetDProgramKindLabel(nxt.kind) or nxt.kind))
		draw.SimpleText("ENSUITE", "LDBoard.Cap", ox + 20, oy + 170, C.dim)
		draw.SimpleText(nt .. "  ·  " .. fmtMin(nxt.startMin, per), "LDBoard.Body", ox + 20, oy + 194, C.text)
	end

	-- Exceptions
	draw.SimpleText("EXCEPTIONS", "LDBoard.Cap", ox + 20, oy + 250, C.dim)
	local y = oy + 278
	local excs = cache.exceptions or {}
	if #excs == 0 then
		draw.SimpleText("Aucune", "LDBoard.Body", ox + 20, y, C.muted)
	else
		for i, e in ipairs(excs) do
			if i > 5 then break end
			local col = LD_Intranet.GetDProgramKindColor and LD_Intranet.GetDProgramKindColor(e.kind, true) or C.warn
			local lab = LD_Intranet.GetDProgramKindLabel and LD_Intranet.GetDProgramKindLabel(e.kind, true) or e.kind
			draw.SimpleText(tostring(e.name or "?"), "LDBoard.Body", ox + 20, y, C.text)
			draw.SimpleText(tostring(lab), "LDBoard.Body", ox + sw - 20, y, col, TEXT_ALIGN_RIGHT)
			y = y + 32
		end
	end

	LD_Intranet.BoardTVEnd()
end

if LD_Intranet.BoardTVRegisterPoll then
	LD_Intranet.BoardTVRegisterPoll("dprogram", "ld_dprogram_board", 20, function()
		if not LD_Intranet.IsModuleEnabled or not LD_Intranet.IsModuleEnabled("dprogram") then return end
		if not LD_Intranet.NET_DPROGRAM_BOARD then return end
		local syncedAt = LD_Intranet.DProgramBoardSyncedAt
		if syncedAt and CurTime() - syncedAt < 16 then return false end
		net.Start(LD_Intranet.NET_DPROGRAM_BOARD)
		net.SendToServer()
	end, 4)
end

