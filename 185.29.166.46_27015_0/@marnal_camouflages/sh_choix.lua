-- oink.industries
-- lua source: @marnal_camouflages/sh_choix.lua


local C = MarnalCamouflages
local ARMES = include("marnal_camouflages/sh_armes.lua")

C.CategorieStyle, C.CategorieCouleur = 90, 91
C.StyleParDefaut = "feuilles"
C.CouleursParDefaut = {ru = "ru_foret", fr = "fr_bme"}
C.Prix = 0



C.Choix = {}
local styles, couleurs, rangs = {}, {}, {}

local function change(arme, champ, valeur)
if SERVER or not IsValid(arme) then return end
arme[champ] = valeur
C.Applique(arme)
end

local function declare(id, champ, valeur, nom, court, texte)
C.Choix[id] = {champ = champ, valeur = valeur, nom = nom, court = court, texte = texte, def = {
ID = id,
Base = "base",
Name = nom,
ShortName = court,
Icon = "marnal_camouflages/" .. id .. ".png",
Description = {texte},
WeaponTable = {},
Attach = function(_, arme) change(arme, champ, valeur) end,
Detach = function(_, arme) change(arme, champ, nil) end,
}}
end

for i, s in ipairs(C.Styles) do
styles[i] = "marnal_habit_" .. s.id
declare(styles[i], "MarnalStyle", s.id, s.nom, s.court, s.texte)
end

for i, c in ipairs(C.Couleurs) do
couleurs[i] = "marnal_teinte_" .. c.id:gsub("desert", "aride")
rangs[c.id] = i - 1
declare(couleurs[i], "MarnalCouleur", i - 1, c.nom, c.court, c.texte)
end

local function nation(arme)
local registre = MARNAL_WEAPONS and MARNAL_WEAPONS.Registry
local fiche = registre and registre[arme]
return fiche and fiche.nation
end


function C.Complete(classe, style, couleur)
if not style and not couleur then return end
return style or C.StyleParDefaut, couleur or rangs[C.CouleursParDefaut[nation(classe)] or C.CouleursParDefaut.fr]
end

if CLIENT then
function C.Applique(arme)
C.Pose(arme, C.Complete(arme:GetClass(), arme.MarnalStyle, arme.MarnalCouleur))
end


function C.AjouteApercu(pieces, classe, modele, choix, corps)
local style, couleur
for _, id in pairs(choix) do
local c = C.Choix[id]
if c and c.champ == "MarnalStyle" then style = c.valeur elseif c then couleur = c.valeur end
end
style, couleur = C.Complete(classe, style, couleur)
if not style then return end
pieces.mrp_foliage_3d = nil
local ajouts = {}
local function ajoute(cle, support, porteur, groupes)
local chemin = C.Chemin(support, style, groupes)
if chemin then ajouts[cle] = {type = "Model", model = chemin, bonemerge = true, rel = porteur, skin = couleur, active = true} end
end
ajoute("marnal_habit", modele, "", corps)
for nom, e in pairs(pieces) do
if e.type == "Model" and e.active ~= false and not e.hide then ajoute("marnal_habit_" .. nom, e.model, nom) end
end
for cle, e in pairs(ajouts) do pieces[cle] = e end
end
end

local function declare_tfa()
if not TFA or not TFA.Attachments or not TFA.Attachments.RegisterFromTable then return end
for id, c in pairs(C.Choix) do TFA.Attachments.RegisterFromTable(id, c.def) end
end

local function complete_armes()
for classe in pairs(ARMES) do
local arme = weapons.GetStored(classe)
if arme then
arme.Attachments = arme.Attachments or {}
arme.Attachments[C.CategorieStyle] = {header = "Camouflage", atts = styles, order = C.CategorieStyle}
arme.Attachments[C.CategorieCouleur] = {header = "Couleur du camouflage", atts = couleurs, order = C.CategorieCouleur}
end
end
end


local function complete_armurerie()
local mode = ParadoxMRP
local listes = mode and mode.Weapons
if not listes or not listes.Attachments or not listes.SlotMeta then return end
listes.SlotMeta.camouflage = listes.SlotMeta.camouflage or {label = "Camouflage", shortLabel = "Camo", icon = "palette", order = 9}
local armurerie = mode.Armory
for id, c in pairs(C.Choix) do
listes.Attachments[id] = {name = c.nom, short = c.court, slot = "camouflage", desc = {{kind = "=", text = c.texte}}}
if armurerie and armurerie.RegisterAttachment and not (armurerie.Attachments and armurerie.Attachments[id]) then
armurerie.RegisterAttachment(id, {name = c.nom, slot = "other", price = C.Prix})
end
end
end

hook.Add("TFAAttachmentsLoaded", "MarnalCamouflages", declare_tfa)

local fait
local function demarre()
if fait then return end
fait = true
declare_tfa()
complete_armes()
complete_armurerie()
end
hook.Add("Initialize", "MarnalCamouflagesChoix", demarre)
timer.Simple(0, demarre)

