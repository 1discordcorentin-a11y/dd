-- oink.industries
-- lua source: addons/ld_identity/lua/ld_identity/client/cl_scp.lua
-- LD_Identity · SCP classification brief + wiki link
LD_Identity = LD_Identity or {}

local T = LD_Identity.Theme
local S = function(v) return LD_Identity.S(v) end

--[[ OpenScp(data) — data.scp, data.url, data.brief
	@return overlay
]]
function LD_Identity.OpenScp(data)
	data = data or {}
	LD_Identity.EnsureFonts()
	LD_Identity.CloseFrame()

	local scp = tostring(data.scp or "???")
	local url = tostring(data.url or "")
	local brief = tostring(data.brief or LD_Identity.Config.ScpDefaultBrief)

	local overlay = vgui.Create("DPanel")
	overlay:SetSize(ScrW(), ScrH())
	overlay:SetPos(0, 0)
	overlay:MakePopup()
	overlay.Paint = function(_, w, h)
		surface.SetDrawColor(0, 0, 0, 180)
		surface.DrawRect(0, 0, w, h)
	end

	local fw, fh = LD_Identity.PaperSize({ height = 520, ratio = 1.35 })
	local fr = vgui.Create("DPanel", overlay)
	fr:SetSize(fw, fh)
	fr:SetPos((ScrW() - fw) * 0.5, (ScrH() - fh) * 0.5)
	LD_Identity._frame = overlay
	LD_Identity._paper = fr

	local padL = S(28)
	local contentW = fw - padL * 2

	fr.Paint = function(self, w, h)
		surface.SetDrawColor(T.ScpPaper)
		surface.DrawRect(0, 0, w, h)
		LD_Identity.DrawOutlined(0, 0, w, h, T.ScpRed, 2)

		draw.SimpleText("CONFIDENTIEL", "LD_Identity.Small", w - padL, S(16), T.ScpRed, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
		draw.SimpleText("Objet n°", "LD_Identity.Small", padL, S(28), Color(180, 160, 150), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("SCP-" .. scp, "LD_Identity.ScpTitle", padL, S(48), T.ScpInk, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

		surface.SetDrawColor(T.ScpRed)
		surface.DrawRect(padL, S(88), S(64), S(2))

		draw.SimpleText("Briefing / contexte RP", "LD_Identity.Small", padL, S(108), Color(180, 140, 130), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		LD_Identity.DrawWrapped(brief, "LD_Identity.Body", padL, S(132), contentW, T.ScpInk, S(17), LD_Identity.TEXT_JUSTIFY)

		draw.SimpleText("Rapport Fondation (FR)", "LD_Identity.Small", padL, h - S(118), Color(160, 140, 130), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("LockDown Directive", "LD_Identity.Small", w * 0.5, h - S(16), Color(160, 140, 130, 140), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end

	local openBtn = LD_Identity.Button(fr, "OUVRIR LE RAPPORT", {
		variant = "danger",
		onClick = function()
			if url ~= "" then
				gui.OpenURL(url)
			end
		end,
	})
	openBtn:SetPos(padL, fh - S(98))
	openBtn:SetSize(contentW, S(34))
	if url == "" then
		openBtn:SetEnabledState(false)
	end

	local readBtn = LD_Identity.Button(fr, "J'AI LU", {
		bg = Color(60, 50, 48),
		bgHover = Color(80, 68, 64),
		onClick = function()
			net.Start(LD_Identity.Net.AckRead)
			net.SendToServer()
			LD_Identity.CloseFrame()
		end,
	})
	readBtn:SetPos(padL, fh - S(52))
	readBtn:SetSize(contentW, S(34))

	LD_Identity._setError = function() end

	LD_Identity.OpenWithPaperAnim(fr, {
		chunks = 5,
		feedTime = 0.10,
		holdTime = 0.26,
	})

	return overlay
end

