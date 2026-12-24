-- oink.industries
-- lua source: addons/ld_hub/lua/ld_hub/client/cl_warns.lua
-- LD Hub · Avertissements (full WarningSystem embed via LDUI)
if not CLIENT then return end
if not LDUI then return end

LD_Hub = LD_Hub or {}

function LD_Hub.BuildWarns(parent)
	if not IsValid(parent) then return nil end

	if not WarningSystem7452em or not WarningSystem7452em.BuildPanel then
		local S = LDUI.S
		local C = LDUI.C
		local root = vgui.Create("DPanel", parent)
		root:Dock(FILL)
		root.Paint = function(_, w, h)
			draw.SimpleText("Système d'avertissements indisponible.", "LD.Body", w * 0.5, h * 0.5, C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		return root
	end

	return WarningSystem7452em.BuildPanel(parent)
end

