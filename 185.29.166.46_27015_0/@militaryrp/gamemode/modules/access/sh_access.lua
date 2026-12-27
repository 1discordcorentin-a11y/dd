-- oink.industries
-- lua source: @militaryrp/gamemode/modules/access/sh_access.lua
ParadoxMRP.Access = ParadoxMRP.Access or {}
local Access = ParadoxMRP.Access

Access.Privileges = {
{
Name = "paradoxmrp.staff_mode",
MinAccess = "admin",
Label = "Mode Staff (!staff)",
Category = "Mode Staff & Modération",
Description = "Activer le mode staff (!staff) : cloak, immortalité, "
.. "physgun/freeze joueurs & véhicules, toolgun et accès spectate",
},
{
Name = "paradoxmrp.noclip",
MinAccess = "admin",
Label = "Noclip (vol libre)",
Category = "Mode Staff & Modération",
Description = "Activer le noclip pour se déplacer librement à travers la carte",
},
{
Name = "paradoxmrp.warnings_manage",
MinAccess = "admin",
Label = "Avertissements (Warn & historique)",
Category = "Mode Staff & Modération",
Description = "Ajouter des avertissements (warns) et consulter l'historique de modération",
},
{
Name = "paradoxmrp.warnings_admin",
MinAccess = "superadmin",
Label = "Administration des avertissements",
Category = "Mode Staff & Modération",
Description = "Retirer ou effacer les avertissements (warns) et configurer les seuils",
},
{
Name = "paradoxmrp.warnings_immune",
MinAccess = "superadmin",
Label = "Immunité aux avertissements",
Category = "Mode Staff & Modération",
Description = "Protéger ce rang contre la réception d'avertissements (warns) par le staff",
},
{
Name = "paradoxmrp.tickets_staff",
MinAccess = "admin",
Label = "Gestion des tickets joueurs",
Category = "Mode Staff & Modération",
Description = "Prendre en charge et clôturer les tickets d'aide joueurs et recommander en RP",
},
{
Name = "paradoxmrp.ctf_manage",
MinAccess = "superadmin",
Label = "Gestion des zones CTF",
Category = "CTF & Carte",
Description = "Créer, modifier, neutraliser et supprimer les zones de capture CTF sur la carte",
},
{
Name = "paradoxmrp.spawns_manage",
MinAccess = "superadmin",
Label = "Gestion des points d'apparition (Spawns)",
Category = "CTF & Carte",
Description = "Placer, modifier et supprimer les points d'apparition (spawns) sur la carte",
},
{
Name = "paradoxmrp.armory_admin",
MinAccess = "superadmin",
Label = "Administration de l'armurerie",
Category = "Armurerie & Véhicules",
Description = "Configurer le catalogue d'équipements, les tarifs et placer les PNJ d'armurerie",
},
{
Name = "paradoxmrp.vehicles_admin",
MinAccess = "admin",
Label = "Administration des garages & véhicules",
Category = "Armurerie & Véhicules",
Description = "Placer les garages, gérer le catalogue de véhicules et attribuer les permis",
},
{
Name = "paradoxmrp.logistics_admin",
MinAccess = "admin",
Label = "Administration économique & logistique",
Category = "Économie & Logistique",
Description = "Gérer les trésoreries, budgets régimentaires, banques et réglages logistiques",
},
{
Name = "paradoxmrp.pb_manage",
MinAccess = "superadmin",
Label = "Gestion des Points Boutique (PB)",
Category = "Économie & Logistique",
Description = "Attribuer, retirer et auditer l'historique des Points Boutique (PB) des joueurs",
},
{
Name = "paradoxmrp.supervision_view",
MinAccess = "admin",
Label = "Supervision de l'activité staff",
Category = "Logs & Supervision",
Description = "Consulter le tableau de supervision d'activité et présence de l'équipe staff (Gérant)",
},
{
Name = "paradoxmrp.karma_superadmin",
MinAccess = "superadmin",
Label = "Karma / Honneur caché & audit staff",
Category = "Logs & Supervision",
Description = "Accéder au Karma/Honneur caché, aux avantages et à l'audit anti-copinage",
},
{
Name = "paradoxmrp.identity_inspect",
MinAccess = "admin",
Label = "Contrôle d'identité forcé",
Category = "Identité, Chat & Détention",
Description = "Consulter de force la pièce d'identité d'un joueur (staff / police militaire)",
},
{
Name = "paradoxmrp.chat_format",
MinAccess = "admin",
Label = "Annonces & mise en forme chat staff",
Category = "Identité, Chat & Détention",
Description = "Publier des annonces globales et utiliser la mise en forme staff dans le chat",
},
{
Name = "paradoxmrp.detention_admin",
MinAccess = "admin",
Label = "Gestion des détenus & cellules",
Category = "Identité, Chat & Détention",
Description = "Libérer de cellule, démenotter et administrer les joueurs en détention",
},
{
Name = "paradoxmrp.sandbox_spawn",
MinAccess = "admin",
Label = "Menu Sandbox (Props, Outils, Entités)",
Category = "Sandbox & Outils",
Description = "Faire apparaître des props, entités, armes et utiliser le toolgun Sandbox",
},
{
Name = "paradoxmrp.vip_slots",
MinAccess = "superadmin",
Label = "Emplacements de personnages VIP",
Category = "VIP & Progression",
Description = "Débloquer les emplacements supplémentaires de personnages réservés au statut VIP",
},
}

for _, privilege in ipairs(Access.Privileges) do
CAMI.RegisterPrivilege(privilege)
end

function Access.HasPrivilege(ply, privName)
if ply ~= nil and not IsValid(ply) then return false end


if CLIENT then
return IsValid(ply) and ply == LocalPlayer() and CAMI.PlayerHasAccess(ply, privName) == true
end

if ply ~= nil and game.GetWorld and ply == game.GetWorld() then ply = nil end

if ply ~= nil and not ply:IsPlayer() then return false end

return Paragon.Can(ply, "cami:" .. privName)
end

function Access.CanUseStaffTools(ply)
if not IsValid(ply) or not ply:IsPlayer() or not ply:InChar() then return false end
local det = ParadoxMRP.Detention
return not (det.IsCuffed(ply) or det.IsJailed(ply) or det.IsKnockedOut(ply))
end

function Access.CanNoClip(ply, entering)
if not entering then return true end
if ply:GetObserverMode() ~= OBS_MODE_NONE then return false end
if ParadoxMRP.Spectate and ParadoxMRP.Spectate.IsActive(ply) then return false end
if not Access.CanUseStaffTools(ply) or not ply:Alive() or ply:InVehicle() then return false end

local medical = ParadoxMRP.Medical

if medical and medical.State(ply) ~= medical.NORMAL then return false end

if ParadoxMRP.StaffMode and ParadoxMRP.StaffMode.IsActive(ply) then return true end

return Access.HasPrivilege(ply, "paradoxmrp.noclip") == true
end

hook.Add("PlayerNoClip", "ParadoxMRP:AccessNoClip", Access.CanNoClip)



local gm = GM or GAMEMODE

if gm then
function gm:PlayerNoClip(ply, entering)
return Access.CanNoClip(ply, entering)
end
end

