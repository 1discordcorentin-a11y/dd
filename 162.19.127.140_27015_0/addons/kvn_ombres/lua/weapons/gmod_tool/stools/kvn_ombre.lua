-- oink.industries
-- lua source: addons/kvn_ombres/lua/weapons/gmod_tool/stools/kvn_ombre.lua









local O = KvnOmbres
if not O then return end
local C = O.Config

TOOL.Category = "Construction"
TOOL.Name = "#tool.kvn_ombre.name"

TOOL.Information = {
	{ name = "left" },
	{ name = "right" },
	{ name = "reload" },
}

if CLIENT then
	language.Add("tool.kvn_ombre.name", "Shadow remover")
	language.Add("tool.kvn_ombre.desc", "Retire les ombres de la carte sur tes props : ta base garde la même teinte partout.")
	language.Add("tool.kvn_ombre.left", "Retirer les ombres du prop")
	language.Add("tool.kvn_ombre.right", "Remettre les ombres du prop")
	language.Add("tool.kvn_ombre.reload", "Retirer les ombres de toute la construction autour")
end


local function visable(trace)
	local ent = trace and trace.Entity
	return IsValid(ent) and C.Classes[ent:GetClass()] == true
end

function TOOL:LeftClick(trace)
	if CLIENT then return visable(trace) end
	return O.Clic(self:GetOwner(), trace.Entity, true)
end

function TOOL:RightClick(trace)
	if CLIENT then return visable(trace) end
	return O.Clic(self:GetOwner(), trace.Entity, false)
end

function TOOL:Reload(trace)
	if CLIENT then return visable(trace) end
	return O.Recharger(self:GetOwner(), trace.Entity)
end

if CLIENT then
	function TOOL.BuildCPanel(panneau)
		panneau:Help("Un prop posé dans un coin sombre devient presque noir. Cet outil lui donne un éclairage régulier : toute ta base a la même teinte.")
		panneau:Help("Clic gauche : retirer les ombres du prop. Clic droit : les remettre. Recharger : toute la construction autour (tes props soudés ou figés, "
			.. C.ParAppui .. " par appui).")
		panneau:Help("La couleur, le matériau et la transparence du prop sont gardés. Le réglage suit un copier-coller du Duplicateur.")
	end
end

