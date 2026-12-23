-- oink.industries
-- lua source: addons/ld_intranet/lua/entities/ld_posture_board/cl_init.lua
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
	if LD_Intranet.IsModuleEnabled and not LD_Intranet.IsModuleEnabled("posture") then return end
	if not LD_Intranet.BoardTVStart then return end

	local accent = Color(72, 148, 148)
	local ox, oy, sw, sh = LD_Intranet.BoardTVStart(self, {
		title = "POSTURE SITE",
		accent = accent,
	})
	if not ox then return end

	local C = LD_Intranet.BoardTV.COL
	local snap = LD_Intranet.GetPostureSnapshot and LD_Intranet.GetPostureSnapshot()
	local zones = (snap and snap.zones) or ((LD_Intranet.PostureCache or {}).zones) or {}

	draw.SimpleText("Niveaux par zone", "LDBoard.Title", ox + 20, oy + 56, accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	local y = oy + 110
	for _, z in ipairs(zones) do
		local zcol = (LD_Intranet.GetPostureLevelColor and LD_Intranet.GetPostureLevelColor(z.level))
			or C.muted
		local label = tostring(z.zone or "?")
		for _, info in ipairs(LD_Intranet.PostureZones or {}) do
			if info.id == z.zone then label = info.label break end
		end
		local lvl = select(1, LD_Intranet.GetPostureLevelInfo(z.level))
		draw.SimpleText(label, "LDBoard.Body", ox + 28, y, C.text, TEXT_ALIGN_LEFT)
		draw.SimpleText(tostring(lvl), "LDBoard.Body", ox + sw - 28, y, zcol, TEXT_ALIGN_RIGHT)
		y = y + 40
	end
	if #zones == 0 then
		draw.SimpleText("En attente de sync…", "LDBoard.Body", ox + sw * 0.5, oy + sh * 0.55, C.muted, TEXT_ALIGN_CENTER)
	end

	LD_Intranet.BoardTVEnd()
end

if LD_Intranet.BoardTVRegisterPoll then
	LD_Intranet.BoardTVRegisterPoll("posture", "ld_posture_board", 24, function()
		if not LD_Intranet.IsModuleEnabled or not LD_Intranet.IsModuleEnabled("posture") then return end
		if LD_Intranet.RequestPosture then return LD_Intranet.RequestPosture(20) end
	end, 4)
end

