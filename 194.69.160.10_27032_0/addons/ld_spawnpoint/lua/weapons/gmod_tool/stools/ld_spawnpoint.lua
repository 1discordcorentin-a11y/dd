-- oink.industries
-- lua source: addons/ld_spawnpoint/lua/weapons/gmod_tool/stools/ld_spawnpoint.lua
-- Outil SpawnPointManager (SPM) — placement / suppression de spawns
TOOL.Category = "LockDown"
TOOL.Name = "#tool.ld_spawnpoint.name"
TOOL.Command = nil
TOOL.ConfigName = ""

TOOL.ClientConVar["kind"] = "job"
TOOL.ClientConVar["target"] = ""

if CLIENT then
	language.Add("tool.ld_spawnpoint.name", "Spawn Points")
	language.Add("tool.ld_spawnpoint.desc", "Ajouter et gerer les points de spawn DarkRP / monde.")
	language.Add("tool.ld_spawnpoint.0", "Clic gauche: placer  |  Clic droit: supprimer proche  |  Recharger: menu")
end

local function canUse(ply)
	return LD_SpawnPoint and LD_SpawnPoint.CanManage and LD_SpawnPoint.CanManage(ply)
end

--- Place un spawn a la position visee (serveur uniquement).
-- @param ply Player
-- @param tr TraceResult
-- @param kind string
-- @param target string
local function placeSpawn(ply, tr, kind, target)
	if CLIENT then return end
	if not canUse(ply) then return end
	if not tr or not tr.Hit then return end

	local pos = tr.HitPos
	local ang = Angle(0, ply:EyeAngles().y, 0)
	local pt, err, created = LD_SpawnPoint.Add(kind, target, pos, ang)
	if not pt then
		ply:ChatPrint("[SPM] " .. (err or "Échec de l’ajout."))
		return
	end
	ply:ChatPrint(string.format(created and "[SPM] Spawn #%d ajouté (%s)." or "[SPM] Spawn #%d déjà enregistré (%s).",
		pt.id, LD_SpawnPoint.FormatTarget(pt.kind, pt.target)))
	LD_SpawnPoint.SyncManagers()
end

--- Supprime le spawn le plus proche du hit (serveur uniquement).
-- @param ply Player
-- @param tr TraceResult
local function removeNearest(ply, tr)
	if CLIENT then return end
	if not canUse(ply) then return end
	if not tr or not tr.Hit then return end

	local pt = LD_SpawnPoint.FindNearest(tr.HitPos)
	if not pt then
		ply:ChatPrint("[SPM] Aucun spawn à proximité.")
		return
	end
	local removed, err = LD_SpawnPoint.Remove(pt.id)
	if not removed then
		ply:ChatPrint("[SPM] " .. err)
		return
	end
	ply:ChatPrint(string.format("[SPM] Spawn #%d supprimé.", pt.id))
	LD_SpawnPoint.SyncManagers()
end

function TOOL:LeftClick(tr)
	local ply = self:GetOwner()
	if not canUse(ply) then return false end
	if CLIENT then return true end

	local kind = self:GetClientInfo("kind")
	local target = self:GetClientInfo("target")
	placeSpawn(ply, tr, kind, target)
	return true
end

function TOOL:RightClick(tr)
	local ply = self:GetOwner()
	if not canUse(ply) then return false end
	if CLIENT then return true end

	removeNearest(ply, tr)
	return true
end

function TOOL:Reload(_tr)
	local ply = self:GetOwner()
	if not canUse(ply) then return false end
	if SERVER then return true end

	if LD_SpawnPoint and LD_SpawnPoint.OpenMenu then
		LD_SpawnPoint.OpenMenu()
	end
	return true
end

function TOOL:Deploy()
	if CLIENT and LD_SpawnPoint and LD_SpawnPoint.RequestSync then
		LD_SpawnPoint.RequestSync()
	end
	return true
end

if CLIENT then
	--- HUD outil : markers + wireframe visee.
	function TOOL:DrawHUD()
		if not LD_SpawnPoint then return end
		if not canUse(LocalPlayer()) then return end

		if LD_SpawnPoint.DrawMarkers then
			LD_SpawnPoint.DrawMarkers()
		end

		local tr = LocalPlayer():GetEyeTrace()
		if tr and tr.Hit then
			local ang = Angle(0, LocalPlayer():EyeAngles().y, 0)
			if LD_SpawnPoint.DrawPreview then
				LD_SpawnPoint.DrawPreview(tr.HitPos, ang)
			end
		end

		-- Bandeau bas (selection locale = maj immediate)
		local UI = _G.LDUI
		local C = UI and UI.C
		local kind, target = "job", ""
		if LD_SpawnPoint.GetToolSelection then
			kind, target = LD_SpawnPoint.GetToolSelection()
		end
		local kindLbl = (LD_SpawnPoint.KindLabel and LD_SpawnPoint.KindLabel[kind]) or kind
		local tgtLbl = target
		if LD_SpawnPoint.FormatTarget then
			tgtLbl = LD_SpawnPoint.FormatTarget(kind, target)
		end
		local tip = string.format("SPM  ·  %s  ·  %s  |  R = menu", kindLbl, tgtLbl ~= "" and tgtLbl or "—")
		local r, g, b = 194, 59, 59
		if LD_SpawnPoint.GetTargetRGB then
			r, g, b = LD_SpawnPoint.GetTargetRGB(kind, target)
		end

		local font = "LD.Caption"
		surface.SetFont(font)
		local tw = surface.GetTextSize(tip)
		local tipW, tipH = tw + 28, 26
		local tx, ty = ScrW() * 0.5 - tipW * 0.5, ScrH() - 96

		if C then
			draw.RoundedBox(4, tx, ty, tipW, tipH, C.surface)
			surface.SetDrawColor(C.border)
			surface.DrawOutlinedRect(tx, ty, tipW, tipH, 1)
			surface.SetDrawColor(r, g, b, 255)
			surface.DrawRect(tx, ty, tipW, 2)
			draw.SimpleText(tip, font, ScrW() * 0.5, ty + tipH * 0.5, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		else
			draw.RoundedBox(4, tx, ty, tipW, tipH, Color(20, 20, 22, 210))
			surface.SetDrawColor(r, g, b, 255)
			surface.DrawRect(tx, ty, tipW, 2)
			draw.SimpleText(tip, font, ScrW() * 0.5, ty + tipH * 0.5, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end

	function TOOL.BuildCPanel(panel)
		panel:Help("SpawnPointManager — points de spawn par metier, categorie ou monde.")
		panel:Help("Priorite: Metier > Categorie > Monde > Carte")
		panel:Help("Astuce: selection aussi disponible dans le menu R (ld_spm).")

		local kindCombo = panel:ComboBox("Type de spawn", "ld_spawnpoint_kind")
		kindCombo:AddChoice("Metier (job)", "job")
		kindCombo:AddChoice("Categorie", "category")
		kindCombo:AddChoice("Spawn monde (default)", "default")
		kindCombo:AddChoice("Spawn carte (map / Sandbox)", "map")

		local targetCombo = panel:ComboBox("Cible (metier / categorie)", "ld_spawnpoint_target")

		local function refillTargets()
			targetCombo:Clear()
			local kind, target = LD_SpawnPoint.GetToolSelection()
			if kind == "job" then
				for _, group in ipairs(LD_SpawnPoint.ListJobsByCategory()) do
					for _, j in ipairs(group.jobs) do
						local n = LD_SpawnPoint.CountSpawns("job", j.command)
						local label = n <= 0
							and string.format("[%s] %s  —  AUCUN", group.name, j.name)
							or string.format("[%s] %s  (%d)", group.name, j.name, n)
						targetCombo:AddChoice(label, j.command, target == j.command)
					end
				end
			elseif kind == "category" then
				for _, name in ipairs(LD_SpawnPoint.ListCategories()) do
					local n = LD_SpawnPoint.CountSpawns("category", name)
					local label = n <= 0
						and string.format("%s  —  AUCUN", name)
						or string.format("%s  (%d)", name, n)
					targetCombo:AddChoice(label, name, target == name)
				end
			else
				targetCombo:AddChoice("(aucune cible)", "", true)
			end
		end

		kindCombo.OnSelect = function(_, _, _, data)
			local kind = LD_SpawnPoint.GetToolSelection()
			if data ~= kind then LD_SpawnPoint.SetToolSelection(data, "") end
			refillTargets()
		end
		targetCombo.OnSelect = function(_, _, _, data)
			local kind = LD_SpawnPoint.GetToolSelection()
			LD_SpawnPoint.SetToolSelection(kind, data)
		end

		refillTargets()

		panel:Button("Ouvrir le menu SPM", "ld_spm")
		panel:Button("Recharger les spawns (serveur)", "ld_spm_reload")
	end
end

