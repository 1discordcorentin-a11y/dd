-- oink.industries
-- lua source: addons/arc9_lbdh/lua/arc9/common/sh_lbdh_finitions.lua
--[[
    LBDH - Finitions d'armes RP, gagnees dans les caisses de l'Intendance

    Qui peut porter une finition : l'addon lbdh_caisses (objet gagne en caisse,
    arme par famille) s'il est charge ; sinon les grades de F.Grades (vide : personne).

    Les accessoires sont declares dans attachments_bulk/lbdh_finitions.lua :
      * FINITION des fusils (K98k, Garand, Springfield, G43 et leurs variantes
        lunette / lance-grenades) : arme neuve, metal neuf, bois neuf. Les
        modeles DoI ont 6 skins (metal neuf/use x bois neuf/use/peint) ; sans
        finition, l'arme garde le skin "use" choisi par son propre fichier.
      * FINITION du Walther PPK : gravure acier, gravure or (skins 1 et 2 de
        c_waltherpp.mdl).
      * PEINTURE (categorie ARC9 universal_camo) : 4 teintes unies sobres,
        appliquees sur le skin "camo" des modeles.

    Ce fichier :
      1) retire du catalogue ARC9 tout ce qui n'est pas RP dans les categories
         cosmetiques (couleurs vives, autocollants, porte-cles). Le hook
         ARC9_LoadAttachment doit exister AVANT que arc9/shared/sh_atts.lua ne
         charge le catalogue : sh_arc9_autorun.lua inclut arc9/common avant
         arc9/shared, d'ou l'emplacement de ce fichier ;
      2) verrouille les finitions reservees : ARC9_Hook_BlockAttachment (cadenas
         dans le menu, pose refusee) et SWEP:BuildSubAttachments
         (arc9_base/sh_subatts.lua) pour les presets, la sauvegarde auto et
         l'arbre d'accessoires recu par le serveur ;
      3) pose le skin : ARC9_Hook_ModifyBodygroups passe APRES le
         Hook_ModifyBodygroups de chaque arme, il a donc le dernier mot ;
      4) retire une finition reservee d'une arme ramassee par un joueur qui n'a
         pas le grade ;
      5) (02/10) finition de base obligatoire : l'« Usure de campagne » (skin
         lbdh_skin_<arme>_etat3) est libre pour tous et posee d'office sur
         l'emplacement FINITION de chaque arme (Integral d'ARC9 : l'emplacement
         ne reste jamais vide, un skin gagne la remplace, l'enlever la remet).

    arc9_free_atts vaut 1 sur le serveur : ARC9:PlayerGetAtts renvoie 999 sans
    jamais consulter son hook ARC9_PlayerGetAtts, d'ou ce verrou a part.
]]

local F = {}
ARC9.LBDH_Finitions = F

-- Verrou. false = tout le monde peut poser les finitions (phase de test).
F.Verrou = true

-- Repli si lbdh_caisses n'est pas charge : grades SAM (ply:GetUserGroup(), en
-- minuscules) autorises. Vide : aucun lien avec les grades (demande du 12/09).
F.Grades = {}

-- Finition de base (02/10, sa demande : « les armes de campagne en finition de base obligatoire au lieu du
-- skin d'arme actuel ») : suffixe du skin d'usure pose d'office sur toutes les armes. nil : aucune.
F.Base = "etat3"
F.TexteBase = "La finition de base de toutes les armes : des mois de campagne, bleuissage parti par plaques, arêtes à nu, bois terni et usé aux mains. Les caisses (!caisses) donnent les autres."

function F.EstBase(att)
    return F.Base ~= nil and isstring(att) and string.match(att, "^lbdh_skin_.+_" .. F.Base .. "$") ~= nil
end

-- Pose la finition de base comme accessoire Integral de l'emplacement FINITION d'une arme (table SWEP).
function F.PoserBase(swep)
    if not F.Base or not istable(swep) or not istable(swep.Attachments) then return end
    for _, slot in ipairs(swep.Attachments) do
        local cats = slot.Category
        if not istable(cats) then cats = { cats } end
        for _, cat in ipairs(cats) do
            local base = isstring(cat) and string.match(cat, "^lbdh_skin_") and (cat .. "_" .. F.Base)
            if base and ARC9.Attachments[base] then
                slot.Integral = base
                break
            end
        end
    end
end

-- Categories cosmetiques ARC9 dont on ne garde QUE nos accessoires (ATT.LBDH).
F.CategoriesFiltrees = {
    ["universal_camo"] = true,
    ["stickers"] = true,
    ["charm"] = true,
}

function F.AutoriseGrade(ply)
    return F.Grades[string.lower(ply:GetUserGroup() or "")] == true
end

-- `ply` a-t-il gagne l'accessoire `att` pour l'arme `wep` ?
function F.Autorise(ply, att, wep)
    if LBDH_Caisses and LBDH_Caisses.PossedeFinition then
        return LBDH_Caisses.PossedeFinition(ply, att, wep)
    end
    return F.AutoriseGrade(ply)
end

-- Vrai si `ply` n'a pas le droit de porter l'accessoire `att` (nom court) sur `wep`.
-- Sans proprietaire joueur (arme au sol), on ne tranche pas : le serveur a deja
-- valide l'arme, et le ramassage repasse par F.Nettoyer.
function F.Refusee(ply, att, wep)
    if not F.Verrou or not att then return false end

    local atttbl = ARC9.Attachments[att]
    if not atttbl or not atttbl.LBDH_Reserve then return false end
    if not IsValid(ply) or not ply:IsPlayer() then return false end

    return not F.Autorise(ply, att, wep)
end

hook.Add("ARC9_LoadAttachment", "LBDH_Finitions_Filtre", function(atttbl, shortname)
    -- finition de base : libre pour tous, plus « a gagner dans les caisses »
    if atttbl.LBDH and F.EstBase(shortname) then
        atttbl.LBDH_Reserve = nil
        atttbl.LBDH_Base = true
        atttbl.Description = F.TexteBase
        atttbl.SortOrder = 0
    end
    if atttbl.LBDH then return end

    local cats = atttbl.Category
    if not istable(cats) then cats = {cats} end

    for _, cat in ipairs(cats) do
        -- true = ARC9 n'enregistre pas l'accessoire
        if F.CategoriesFiltrees[cat] then return true end
    end
end)

hook.Add("ARC9_Hook_BlockAttachment", "LBDH_Finitions_Verrou", function(wep, data)
    -- data vaut false si un autre hook a deja bloque
    if istable(data) and F.Refusee(wep:GetOwner(), data.att, wep) then return false end
end)

hook.Add("ARC9_Hook_ModifyBodygroups", "LBDH_Finitions_Skin", function(wep, data)
    if not istable(data) or not IsValid(data.model) then return end

    local elements = istable(data.elements) and data.elements or {}

    local function appliquerSkin(atttbl)
        if not atttbl or not atttbl.LBDH_Skin then return false end

        local skin = atttbl.LBDH_Skin
        if atttbl.LBDH_SkinPeint and elements["camo"] then
            skin = atttbl.LBDH_SkinPeint
        end

        data.model:SetSkin(skin)
        return true
    end

    -- Les elements d'une arme contiennent le nom court de chaque accessoire pose.
    for nom in pairs(elements) do
        if appliquerSkin(ARC9.Attachments[nom]) then return end
    end

    -- L'aperçu ARC9 peut appeler ce hook avant que le cache d'éléments soit
    -- reconstruit. Les slots restent toutefois à jour : on les utilise comme
    -- repli pour que les finitions fonctionnent aussi sur les variantes scoped
    -- et lance-grenades.
    if not isfunction(wep.GetSubSlotList) then return end

    for _, slot in ipairs(wep:GetSubSlotList()) do
        local installed = slot.Installed
        local atttbl = ARC9.Attachments[installed]

        if not atttbl and istable(installed) then
            atttbl = installed
        end

        if appliquerSkin(atttbl) then return end
    end
end)

-- Finition de base sur chaque arme : a l'enregistrement des armes (PreRegisterSWEP), puis sur celles deja
-- enregistrees (rechargement de ce fichier) et une derniere fois a InitPostEntity, avant le premier joueur.
hook.Add("PreRegisterSWEP", "LBDH_Finitions_Base", function(swep) F.PoserBase(swep) end)
function F.PoserBaseTout()
    if not weapons or not weapons.GetList then return end
    for _, w in ipairs(weapons.GetList()) do
        local t = w.ClassName and weapons.GetStored(w.ClassName)
        if t then F.PoserBase(t) end
    end
end
F.PoserBaseTout()
hook.Add("InitPostEntity", "LBDH_Finitions_Base", F.PoserBaseTout)

if SERVER then
    function F.Nettoyer(wep)
        if not IsValid(wep) or not wep.ARC9 or not wep.GetSubSlotList then return end

        local owner = wep:GetOwner()
        local change = false

        for _, slot in ipairs(wep:GetSubSlotList()) do
            if slot.Installed and F.Refusee(owner, slot.Installed, wep) then
                slot.Installed = nil
                change = true
            end
        end

        if change then
            wep:PruneAttachments()
            wep:PostModify()
            wep:SendWeapon()
        end
    end

    -- Le proprietaire n'est pas encore pose pendant WeaponEquip.
    hook.Add("WeaponEquip", "LBDH_Finitions_Ramassage", function(wep)
        timer.Simple(0, function() F.Nettoyer(wep) end)
    end)
end

