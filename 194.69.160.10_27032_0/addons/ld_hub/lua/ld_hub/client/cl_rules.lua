-- oink.industries
-- lua source: addons/ld_hub/lua/ld_hub/client/cl_rules.lua
-- LD Hub · Règles (LD_Docs viewer + edit superadmin)
if not CLIENT then return end
if not LDUI then return end

LD_Hub = LD_Hub or {}

local S = function(v) return LDUI.S(v) end
local C = LDUI.C

function LD_Hub.BuildRules(parent)
	---@type table|nil
	local Docs = rawget(_G, "LD_Docs")

	if Docs and Docs.RequestSync then
		Docs.RequestSync()
	end

	local root = vgui.Create("DPanel", parent)
	root:Dock(FILL)
	root.Paint = function(_, w, h)
		draw.RoundedBox(S(4), 0, 0, w, h, C.inset)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
	end

	local bar = vgui.Create("DPanel", root)
	bar:Dock(TOP)
	bar:SetTall(S(40))
	bar:DockPadding(S(12), S(6), S(12), S(6))
	bar.Paint = function(_, w, h)
		surface.SetDrawColor(C.border)
		surface.DrawRect(0, h - 1, w, 1)
		draw.SimpleText("RULES // SITE", "LD.Overline", S(12), h * 0.5, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	if Docs and Docs.IsEditor and Docs.IsEditor() then
		local edit = LDUI.Button(bar, "Éditer", "staff", function()
			Docs = rawget(_G, "LD_Docs")
			if not Docs then return end
			local doc = Docs.GetRules() or Docs.DefaultRules()
			Docs.OpenEditor(doc, {
				title = "Éditeur règles",
				overline = "RULES // EDIT",
				onSave = function(d)
					return Docs.SaveRules(d)
				end,
			})
		end)
		edit:Dock(RIGHT)
		edit:SetWide(S(100))
	end

	local host = vgui.Create("DPanel", root)
	host:Dock(FILL)
	host:DockPadding(S(12), S(8), S(8), S(8))
	host.Paint = function() end

	local function rebuild()
		host:Clear()
		Docs = rawget(_G, "LD_Docs")
		if not Docs or not Docs.Render then
			local miss = vgui.Create("DLabel", host)
			miss:Dock(TOP)
			miss:SetFont("LD.Body")
			miss:SetTextColor(C.muted)
			miss:SetText("Module ld_docs indisponible.")
			miss:SetTall(S(24))
			return
		end
		local doc = Docs.GetRules()
		if not doc then
			local wait = vgui.Create("DLabel", host)
			wait:Dock(TOP)
			wait:SetFont("LD.Mono")
			wait:SetTextColor(C.dim)
			wait:SetText("chargement…")
			wait:SetTall(S(20))
			return
		end
		Docs.Render(host, doc, { showMeta = true })
	end

	rebuild()
	hook.Add("LD_Docs.Synced", "LD_Hub.Rules." .. tostring(root), function()
		if not IsValid(root) then
			hook.Remove("LD_Docs.Synced", "LD_Hub.Rules." .. tostring(root))
			return
		end
		rebuild()
	end)
	root.OnRemove = function()
		hook.Remove("LD_Docs.Synced", "LD_Hub.Rules." .. tostring(root))
	end

	return root
end

