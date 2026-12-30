-- oink.industries
-- lua source: addons/ark_permaprops/lua/weapons/gmod_tool/stools/permaprops.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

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
*/

TOOL.Category		=	"Props Tool"
TOOL.Name			=	"PermaProps"
TOOL.Command		=	nil
TOOL.ConfigName		=	""

if CLIENT then
	language.Add("Tool.permaprops.name", "PermaProps")
	language.Add("Tool.permaprops.desc", "Save a props permanently")
	language.Add("Tool.permaprops.0", "LeftClick: Add RightClick: Remove Reload: Update")

	surface.CreateFont("PermaPropsToolScreenFont", { font = "Arial", size = 40, weight = 1000, antialias = true, additive = false })
	surface.CreateFont("PermaPropsToolScreenSubFont", { font = "Arial", size = 30, weight = 1000, antialias = true, additive = false })
end

-- LE MOBILIER TRAVERSABLE NE SE LAISSE PAS VISER.
--
-- Une entite SOLID_NONE (le mobilier invisible de l'academie : tableaux,
-- affiches, bureaux, places assises) ne renvoie AUCUN trace : le rayon du
-- toolgun passe au travers et rend le mur derriere. L'outil repondait donc
-- « That is not a valid entity ! » sur un tableau parfaitement valide, et il
-- etait impossible de le rendre permanent.
--
-- On rattrape avec le meme viseur que le E du jeu (distance a l'axe du regard),
-- et seulement quand le trace n'a rien donne d'utile : le comportement normal
-- de l'outil sur tout le reste ne change pas d'un pouce.
-- UNE ENTITE DE COMBAT COLLEE A LA CIBLE NE LA MASQUE PAS (15/11/2026).
--
-- Un kunai plante, une marque, des insectes ou tout objet de technique pose SUR
-- un mannequin d'entrainement est touche AVANT lui par le rayon de l'outil : on
-- tombait sur le refus « invocation/pet de combat » alors que le staff visait le
-- mannequin. Quand le rayon touche une classe interdite, on prend son support
-- (parent) s'il est permis, sinon ce que le rayon rencontre derriere elle.
local function DerriereLesInterdites(ply, trace, ent)
	local interdite = PermaProps and PermaProps.IsBlacklistedClass
	if not interdite or not interdite(ent:GetClass()) then return ent end
	local parent = ent:GetParent()
	if IsValid(parent) and not parent:IsPlayer() and not interdite(parent:GetClass()) then return parent end
	local filtre = { ply, ent }
	local fin = trace.StartPos + (trace.HitPos - trace.StartPos):GetNormalized() * 4096
	for _ = 1, 4 do
		local tr = util.TraceLine({ start = trace.StartPos, endpos = fin, filter = filtre, mask = MASK_SHOT })
		local e = tr.Entity
		if not IsValid(e) or e:IsWorld() then break end
		if not interdite(e:GetClass()) then return e end
		filtre[#filtre + 1] = e
	end
	return ent
end

local function CibleUtile(ply, trace)
	local ent = trace.Entity

	if IsValid(ent) and not ent:IsWorld() then return DerriereLesInterdites(ply, trace, ent) end

	if ARK_ACADEMY and ARK_ACADEMY.MeubleVise then
		local meuble = ARK_ACADEMY.MeubleVise(ply)
		if IsValid(meuble) then return meuble end
	end

	return ent
end

function TOOL:LeftClick(trace)

	if CLIENT then return true end

	local ply = self:GetOwner()
	local ent = CibleUtile(ply, trace)

	if not PermaProps then ply:ChatPrint( "ERROR: Lib not found" ) return end

	if !PermaProps.HasPermission( ply, "Save") then return end

	if not ent:IsValid() then ply:ChatPrint( "That is not a valid entity !" ) return end
	if ent:IsPlayer() then ply:ChatPrint( "That is a player !" ) return end
	if ent.PermaProps then ply:ChatPrint( "That entity is already permanent !" ) return end
	if PermaProps.IsBlacklistedClass and PermaProps.IsBlacklistedClass( ent:GetClass() )
		or ( PermaProps.EstEntiteDeCombat and PermaProps.EstEntiteDeCombat( ent:GetClass() ) ) then
		ply:ChatPrint( "[PermaProps] Cette entite (" .. ent:GetClass() .. " : invocation/pet de combat) ne peut pas etre rendue permanente." )
		return
	end

	local content = PermaProps.PPGetEntTable(ent)
	if not content then return end

	local max = tonumber(sql.QueryValue("SELECT MAX(id) FROM permaprops;"))
	if not max then max = 1 else max = max + 1 end

	local new_ent = PermaProps.PPEntityFromTable(content, max)
	if !new_ent or !new_ent:IsValid() then return end

	PermaProps.SparksEffect( ent )

	PermaProps.SQL.Query("INSERT INTO permaprops (id, map, content) VALUES(NULL, ".. sql.SQLStr(game.GetMap()) ..", ".. sql.SQLStr(util.TableToJSON(content)) ..");")

	if PermaProps.StreamData then
		PermaProps.StreamData[max] = {
			data = content,
			pos = content.Pos or Vector(0, 0, 0),
			ent = new_ent
		}
	end

	ply:ChatPrint("You saved " .. ent:GetClass() .. " with model ".. ent:GetModel() .. " to the database.")

	ent:Remove()

	return true

end

function TOOL:RightClick(trace)

	if CLIENT then return true end

	local ply = self:GetOwner()
	local ent = CibleUtile(ply, trace)

	if not PermaProps then ply:ChatPrint( "ERROR: Lib not found" ) return end

	if !PermaProps.HasPermission( ply, "Delete") then return end

	if not ent:IsValid() then ply:ChatPrint( "That is not a valid entity !" ) return end
	if ent:IsPlayer() then ply:ChatPrint( "That is a player !" ) return end
	if not ent.PermaProps then ply:ChatPrint( "That is not a PermaProp !" ) return end
	if not ent.PermaProps_ID then ply:ChatPrint( "ERROR: ID not found" ) return end

	PermaProps.SQL.Query("DELETE FROM permaprops WHERE id = ".. ent.PermaProps_ID ..";")

	if PermaProps.StreamData then
		PermaProps.StreamData[ent.PermaProps_ID] = nil
	end

	ply:ChatPrint("You erased " .. ent:GetClass() .. " with a model of " .. ent:GetModel() .. " from the database.")

	ent:Remove()

	return true

end

function TOOL:Reload(trace)

	if CLIENT then return true end

	if not PermaProps then self:GetOwner():ChatPrint( "ERROR: Lib not found" ) return end

	-- Vers le sol, R rechargeait TOUS les permaprops du serveur, en pleine partie. Des centaines de decors sont passes
	-- dans la map (sv_statiques.lua) : ils se visent comme le sol, et le staff l'aurait fait sans le vouloir.
	-- Tout recharger passe par la commande ark_pp_recharger (sv_commands.lua).
	if not IsValid(trace.Entity) or not trace.Entity.PermaProps then

		if PermaProps.HasPermission( self:GetOwner(), "Update") then
			self:GetOwner():ChatPrint( "[PermaProps] Sol ou décor de la map : rien à mettre à jour ici." )
		end

		return false

	end

	if trace.Entity.PermaProps then

		local ent = trace.Entity
		local ply = self:GetOwner()

		if !PermaProps.HasPermission( ply, "Update") then return end

		if ent:IsPlayer() then ply:ChatPrint( "That is a player !" ) return end

		local content = PermaProps.PPGetEntTable(ent)
		if not content then return end

		PermaProps.SQL.Query("UPDATE permaprops set content = ".. sql.SQLStr(util.TableToJSON(content)) .." WHERE id = ".. ent.PermaProps_ID .." AND map = ".. sql.SQLStr(game.GetMap()) .. ";")

		local ppID = ent.PermaProps_ID
		local new_ent = PermaProps.PPEntityFromTable(content, ppID)
		if !new_ent or !new_ent:IsValid() then return end

		if PermaProps.StreamData then
			PermaProps.StreamData[ppID] = {
				data = content,
				pos = content.Pos or Vector(0, 0, 0),
				ent = new_ent
			}
		end

		PermaProps.SparksEffect( ent )

		ply:ChatPrint("You updated the " .. ent:GetClass() .. " in the database.")

		ent:Remove()

	else

		return false

	end

	return true

end

-- Rayon des actions de masse. ConVar client : sa valeur part avec la commande,
-- pas besoin de message reseau propre.
if CLIENT then
	CreateClientConVar("ark_pp_mass_radius", "2000", true, false,
		"Rayon des actions PermaProps de masse (0 = toute la map)")
end

function TOOL.BuildCPanel(panel)

	panel:AddControl("Header",{Text = "PermaProps", Description = "PermaProps\n\nSaves entities across map changes\n"})
	panel:AddControl("Button",{Label = "Open Configuration Menu", Command = "pp_cfg_open"})

	-- Actions de masse : l'outil ne prend qu'un prop par clic, ce qui est
	-- inutilisable sur un collage Advanced Duplicator de plusieurs centaines
	-- d'entites. Ces boutons ne sont qu'un raccourci vers les commandes -- le
	-- serveur revalide permission ET propriete a chaque appel, rien n'est
	-- accorde ici.
	panel:AddControl("Label", { Text = "" })
	panel:AddControl("Header", {
		Text = "Actions de masse",
		Description = "Pour les collages Advanced Duplicator.\n" ..
			"Commencez TOUJOURS par l'apercu : il compte sans rien ecrire.\n" ..
			"Le detail par modele sort dans la console serveur.",
	})

	panel:AddControl("Slider", {
		Label = "Rayon (0 = toute la map)",
		Command = "ark_pp_mass_radius",
		Type = "Integer", Min = 0, Max = 20000,
	})

	panel:AddControl("Button", {
		Label = "1. Apercu (n'ecrit rien)",
		Command = "ark_pp_mass_preview_tool",
	})
	panel:AddControl("Button", {
		Label = "2. Rendre permanents MES props",
		Command = "ark_pp_mass_save_tool",
	})
	panel:AddControl("Button", {
		Label = "2b. ... y compris ceux des autres (superadmin)",
		Command = "ark_pp_mass_save_all_tool",
	})

	panel:AddControl("Label", { Text = "" })
	panel:AddControl("Label", {
		Text = "Annulation : ark_pp_mass_undo <combien>  en console.",
	})

end

-- Relais console -> commandes de masse, en injectant le rayon du slider.
-- Trois commandes distinctes plutot qu'un argument : un bouton de panneau ne
-- peut pas passer de parametre, et surtout la variante « tous les
-- proprietaires » doit rester un geste separe et explicite.
if CLIENT then

	local function MassRadius()
		local cv = GetConVar("ark_pp_mass_radius")
		return math.max(0, math.floor(cv and cv:GetInt() or 0))
	end

	local function Portee(r)
		if r > 0 then return "dans un rayon de " .. r .. " unites" end
		return "sur TOUTE la map"
	end

	concommand.Add("ark_pp_mass_preview_tool", function()
		RunConsoleCommand("ark_pp_mass_preview", tostring(MassRadius()))
	end)

	concommand.Add("ark_pp_mass_save_tool", function()
		local r = MassRadius()
		Derma_Query(
			"Rendre permanents tous VOS props " .. Portee(r) .. " ?\n\n" ..
				"Lancez l'apercu d'abord si ce n'est pas deja fait.",
			"PermaProps - action de masse",
			"Appliquer", function() RunConsoleCommand("ark_pp_mass_save", tostring(r)) end,
			"Annuler", function() end
		)
	end)

	concommand.Add("ark_pp_mass_save_all_tool", function()
		local r = MassRadius()
		Derma_Query(
			"Rendre permanents les props de TOUS LES JOUEURS " .. Portee(r) .. " ?\n\n" ..
				"Cela fige aussi le travail en cours des autres builders.",
			"PermaProps - action de masse (tous)",
			"Appliquer", function() RunConsoleCommand("ark_pp_mass_save_all", tostring(r)) end,
			"Annuler", function() end
		)
	end)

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

