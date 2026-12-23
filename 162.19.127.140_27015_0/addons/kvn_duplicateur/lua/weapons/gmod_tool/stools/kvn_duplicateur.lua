-- oink.industries
-- lua source: addons/kvn_duplicateur/lua/weapons/gmod_tool/stools/kvn_duplicateur.lua













local D = KvnDupe
if not D then return end
local C = D.Config
local F = D.Format

TOOL.Category = "Construction"
TOOL.Name = "#tool.kvn_duplicateur.name"

TOOL.ClientConVar["mode"] = "0"
TOOL.ClientConVar["rayon"] = tostring(C.RayonDefaut)
TOOL.ClientConVar["hauteur"] = "0"
TOOL.ClientConVar["rotation"] = "0"
TOOL.ClientConVar["tangage"] = "0"
TOOL.ClientConVar["roulis"] = "0"
TOOL.ClientConVar["origine"] = "0"
TOOL.ClientConVar["liaisons"] = "1"

TOOL.Information = {
	{ name = "left" },
	{ name = "right" },
	{ name = "reload" },
}

if CLIENT then
	language.Add("tool.kvn_duplicateur.name", "Duplicateur")
	language.Add("tool.kvn_duplicateur.desc", "Copie tes constructions, enregistre-les et recolle-les.")
	language.Add("tool.kvn_duplicateur.left", "Coller la construction là où tu vises")
	language.Add("tool.kvn_duplicateur.right", "Copier (Maj + clic droit : copier une zone)")
	language.Add("tool.kvn_duplicateur.reload", "Tourner l'aperçu")
	language.Add("Undone_kvn_duplicateur", "Collage annulé")
	language.Add("Cleanup_kvn_duplicateur", "Constructions collées")
	language.Add("Cleaned_kvn_duplicateur", "Constructions collées supprimées")
end
cleanup.Register("kvn_duplicateur")



function TOOL:LeftClick(trace)
	if CLIENT then return D.Presse ~= nil end

	local ply = self:GetOwner()
	local e = D.Etat(ply)
	if not e.presse then
		D.Dire(ply, "Rien à coller : copie une construction (clic droit) ou ouvre-en une dans le menu.", true)
		return false
	end
	local r = D.LireReglages(function(nom) return self:GetClientInfo(nom) end)
	local base, ang, origine = D.PointDeCollage(e.presse, trace.HitPos, r)
	if not origine and not trace.Hit then
		D.Dire(ply, "Vise le sol ou un mur pour coller.", true)
		return false
	end
	return D.Coller(ply, base, ang, r.liaisons)
end



function TOOL:RightClick(trace)
	if CLIENT then return true end

	local ply = self:GetOwner()
	if self:GetClientNumber("mode") == 1 then
		if not trace.Hit then
			D.Dire(ply, "Vise le sol au centre de ta construction.", true)
			return false
		end
		return D.Copier(ply, "zone", nil, trace.HitPos, F.Rayon(self:GetClientNumber("rayon")))
	end

	local ent = trace.Entity
	if IsValid(ent) and not ent:IsWorld() then
		return D.Copier(ply, ply:KeyDown(IN_WALK) and "ajout" or "relies", ent)
	end
	D.Dire(ply, "Vise un de tes objets. Pour copier toute une zone : Maj + clic droit.", true)
	return false
end


function TOOL:Reload()
	return false
end

function TOOL:Deploy()
	if SERVER then D.EnvoyerEtat(self:GetOwner()) end
end



if CLIENT then
	function TOOL.BuildCPanel(panneau)
		if D.Panneau then D.Panneau(panneau) end
	end

	function TOOL:DrawHUD()
		if D.DessinerAide then D.DessinerAide(self) end
	end

	function TOOL:DrawToolScreen(l, h)
		if D.DessinerEcranOutil then D.DessinerEcranOutil(l, h) end
	end
end

