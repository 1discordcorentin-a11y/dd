-- oink.industries
-- lua source: addons/permaprops-master/lua/weapons/gmod_tool/stools/permaprops.lua
/*
	PermaProps
	Created by Entoros, June 2010
	Facepunch: http://www.facepunch.com/member.php?u=180808
	Modified By Malboro 28 / 12 / 2012

	Ideas:
		Make permaprops cleanup-able

	Errors:
		Errors on die

	Remake:
		By Malboro the 28/12/2012

	Features from PermaAll (constrained USE, HUD, halos):
		Ported carefully without changing SQLite storage.
*/

TOOL.Category		=	"Props Tool"
TOOL.Name			=	"PermaProps"
TOOL.Command		=	nil
TOOL.ConfigName		=	""

if CLIENT then
	language.Add("Tool.permaprops.name", "PermaProps")
	language.Add("Tool.permaprops.desc", "Save a props permanently")
	language.Add("Tool.permaprops.0", "LeftClick: Add RightClick: Remove Reload: Update")
	language.Add("Tool.permaprops.left", "Save entity")
	language.Add("Tool.permaprops.left_use", "Save entity and all constrained entities")
	language.Add("Tool.permaprops.right", "Remove entity")
	language.Add("Tool.permaprops.right_use", "Remove entity and all constrained entities")
	language.Add("Tool.permaprops.reload", "Update entity (or reload all if no target)")

	surface.CreateFont("PermaPropsToolScreenFont", { font = "Arial", size = 40, weight = 1000, antialias = true, additive = false })
	surface.CreateFont("PermaPropsToolScreenSubFont", { font = "Arial", size = 30, weight = 1000, antialias = true, additive = false })
end

TOOL.Information = {
	{ name = "left" },
	{ name = "left_use", icon2 = "gui/e.png" },
	{ name = "right" },
	{ name = "right_use", icon2 = "gui/e.png" },
	{ name = "reload" },
}

TOOL.ClientConVar["crosshair_hud"] = "1"

--- Traite une liste d'entites avec delai (contraintes).
-- @param ply Player
-- @param targets table
-- @param action string "save"|"delete"|"update"
-- @param tool any|nil
local function PermaProps_ProcessTargets(ply, targets, action, tool)

	if not IsValid(ply) or not istable(targets) then return end

	local timerName = "permaprops.constrained." .. ply:SteamID64()
	if timer.Exists(timerName) then
		local timeLeft = math.Round(timer.TimeLeft(timerName) or 0)
		ply:ChatPrint("[PermaProps] Still processing, please wait (" .. timeLeft .. "s)")
		return
	end

	local count = #targets
	if count < 1 then return end

	local delay = count > 1 and 0.05 or 0
	if delay > 0 then
		timer.Create(timerName, count * delay, 1, function() end)
	end

	local done = 0
	for i, ent in ipairs(targets) do
		timer.Simple((i - 1) * delay, function()
			if not IsValid(ent) or not IsValid(ply) then return end

			local ok = false
			if action == "save" then
				ok = PermaProps.SaveEntity(ply, ent, tool)
			elseif action == "delete" then
				ok = PermaProps.DeleteEntity(ply, ent)
			elseif action == "update" then
				ok = PermaProps.UpdateEntity(ply, ent)
			end

			if ok then done = done + 1 end

			if i == count and count > 1 and IsValid(ply) then
				ply:ChatPrint("[PermaProps] Done: " .. done .. " / " .. count .. " (" .. action .. ")")
			end
		end)
	end

end

function TOOL:LeftClick(trace)

	if CLIENT then return true end

	local ent = trace.Entity
	local ply = self:GetOwner()

	if not PermaProps then ply:ChatPrint("ERROR: Lib not found") return end
	if not PermaProps.HasPermission(ply, "Save") then return end
	if not IsValid(ent) then ply:ChatPrint("That is not a valid entity !") return end
	if ent:IsPlayer() then ply:ChatPrint("That is a player !") return end

	local targets = PermaProps.GetToolTargets(ply, ent)
	if #targets < 1 then return end

	if #targets == 1 then
		if ent.PermaProps then ply:ChatPrint("That entity is already permanent !") return end

		local class = ent:GetClass()
		local mdl = ent:GetModel()
		local ok = PermaProps.SaveEntity(ply, ent, self)
		if ok then
			ply:ChatPrint("You saved " .. class .. " with model " .. mdl .. " to the database.")
		end
		return true
	end

	ply:ChatPrint("[PermaProps] Saving " .. #targets .. " constrained entities...")
	PermaProps_ProcessTargets(ply, targets, "save", self)
	return true

end

function TOOL:RightClick(trace)

	if CLIENT then return true end

	local ent = trace.Entity
	local ply = self:GetOwner()

	if not PermaProps then ply:ChatPrint("ERROR: Lib not found") return end
	if not PermaProps.HasPermission(ply, "Delete") then return end
	if not IsValid(ent) then ply:ChatPrint("That is not a valid entity !") return end
	if ent:IsPlayer() then ply:ChatPrint("That is a player !") return end

	local targets = PermaProps.GetToolTargets(ply, ent)
	if #targets < 1 then return end

	if #targets == 1 then
		if not ent.PermaProps then ply:ChatPrint("That is not a PermaProp !") return end
		if not ent.PermaProps_ID then ply:ChatPrint("ERROR: ID not found") return end

		local mdl = ent:GetModel()
		local class = ent:GetClass()
		local ok = PermaProps.DeleteEntity(ply, ent)
		if ok then
			ply:ChatPrint("You erased " .. class .. " with a model of " .. mdl .. " from the database.")
		end
		return true
	end

	ply:ChatPrint("[PermaProps] Removing " .. #targets .. " constrained entities...")
	PermaProps_ProcessTargets(ply, targets, "delete")
	return true

end

function TOOL:Reload(trace)

	if CLIENT then return true end

	if not PermaProps then self:GetOwner():ChatPrint("ERROR: Lib not found") return end

	if (not IsValid(trace.Entity) and PermaProps.HasPermission(self:GetOwner(), "Update")) then
		self:GetOwner():ChatPrint("You have reload all PermaProps !")
		PermaProps.ReloadPermaProps()
		return false
	end

	if IsValid(trace.Entity) and trace.Entity.PermaProps then

		local ent = trace.Entity
		local ply = self:GetOwner()

		if not PermaProps.HasPermission(ply, "Update") then return end
		if ent:IsPlayer() then ply:ChatPrint("That is a player !") return end

		local class = ent:GetClass()
		local ok = PermaProps.UpdateEntity(ply, ent)
		if ok then
			ply:ChatPrint("You updated the " .. class .. " in the database.")
		end

	else

		return false

	end

	return true

end

function TOOL.BuildCPanel(panel)

	panel:AddControl("Header", { Text = "PermaProps", Description = "PermaProps\n\nSaves entities across map changes\nLeft+E / Right+E: constrained entities\n" })
	panel:AddControl("Checkbox", { Label = "Crosshair HUD", Command = "permaprops_crosshair_hud" })
	panel:AddControl("Button", { Label = "Open Configuration Menu", Command = "pp_cfg_open" })

end

function TOOL:DrawToolScreen(width, height)

	if SERVER then return end

	surface.SetDrawColor(17, 148, 240, 255)
	surface.DrawRect(0, 0, 256, 256)

	surface.SetFont("PermaPropsToolScreenFont")
	local w, h = surface.GetTextSize(" ")
	surface.SetFont("PermaPropsToolScreenSubFont")
	local w2, h2 = surface.GetTextSize(" ")

	draw.SimpleText("PermaProps", "PermaPropsToolScreenFont", 128, 100, Color(224, 224, 224, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, Color(17, 148, 240, 255), 4)
	draw.SimpleText("By Malboro", "PermaPropsToolScreenSubFont", 128, 128 + (h + h2) / 2 - 4, Color(224, 224, 224, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, Color(17, 148, 240, 255), 4)

end

function TOOL:DrawHUD()

	if SERVER then return end
	if GetConVarNumber("permaprops_crosshair_hud") < 1 then return end

	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local tr = ply:GetEyeTrace()
	local ent = tr.Entity
	if not IsValid(ent) then return end

	local isPerma = ent:GetNWBool("PermaProps", false)
	local w, h = ScrW(), ScrH()

	draw.RoundedBoxEx(h * 0.024, w * 0.525, h * 0.46, w * 0.12, h * 0.08, Color(0, 0, 0, 200), false, true, false, true)
	draw.SimpleTextOutlined("PERMAPROPS", "DermaLarge", w * 0.53, h * 0.485, Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2, Color(0, 0, 0, 100))

	local label = isPerma and "YES" or "NO"
	local col = isPerma and Color(100, 255, 100) or Color(255, 100, 100)
	draw.SimpleTextOutlined(label, "DermaLarge", w * 0.53, h * 0.515, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2, Color(0, 0, 0, 100))

	if isPerma then
		local id = ent:GetNWInt("PermaProps_ID", 0)
		if id > 0 then
			draw.SimpleTextOutlined("ID " .. id, "DermaDefault", w * 0.53, h * 0.545, Color(200, 200, 200), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, 100))
		end
	end

end

