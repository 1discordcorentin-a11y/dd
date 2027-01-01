-- oink.industries
-- lua source: addons/lp_incendies/lua/lp_incendies/sh_feu.lua
--[[-------------------------------------------------------------------------
    lp_incendies 2.0 : le foyer, partie commune au serveur et aux joueurs

    Depuis la 2.0 le feu est le nôtre. L'entité garde le nom de classe « fire » de l'addon acheté
    (DarkRP Fire System), exprès : tout ce qui allume ou éteint un « fire » continue de marcher sans
    rien y changer (Molotov et grenades de l'addon, son extincteur et sa lance, les outils du staff,
    le matériel du dev). Les fichiers de l'addon acheté ne sont pas modifiés : sa définition de
    « fire » n'est simplement plus retenue par le jeu, la nôtre prend sa place.

    Un foyer :
      - n'a pas de modèle, ne bloque rien et ne s'attrape pas (ni physgun ni outil) ;
      - porte une boîte à sa taille, rangée dans la partition spatiale du moteur de jeu : c'est
        ce qui le fait trouver par ents.FindInBox et ents.FindInSphere (jets, extincteurs) ;
      - ne publie que deux entiers : sa taille (1 à 5) et sa classe (1 sec, 2 carburant) ;
      - n'a AUCUN traitement par entité côté serveur : le moteur (sv_moteur.lua) fait vivre tous
        les foyers avec un seul minuteur.
---------------------------------------------------------------------------]]
local F = LPInc.Config.Feu

LPInc.CLASSE = { sec = 1, hydro = 2 }
LPInc.NomClasse = { [1] = "sec", [2] = "hydro" }

local ENT = LPInc.ENT or {}
LPInc.ENT = ENT

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Feu"
ENT.Category = "Pompiers et incendies"
ENT.Author = "Liberty Paris"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.PhysgunDisabled = true
ENT.LPFeu = true            -- marque de nos foyers

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "Taille")     -- 1 à 5 : palier de chaleur
    self:NetworkVar("Int", 1, "Classe")     -- 1 feu sec, 2 feu de carburant
end

-- taille (1 à 5) d'un foyer de cette chaleur
local PALIERS = F.Paliers
function LPInc.TailleDe(chaleur)
    for t = 1, #PALIERS do
        if chaleur <= PALIERS[t] then return t end
    end
    return #PALIERS
end

function LPInc.RayonDe(taille)
    return F.Rayons[taille] or F.Rayons[1]
end

-- chance qu'un essai de propagation prenne sur ce sol (TraceResult.MatType)
local matieres
function LPInc.Matiere(matType, interieur)
    if not matieres then
        matieres = {}
        for nom, v in pairs(F.Matieres) do
            local id = _G["MAT_" .. nom]
            if id then matieres[id] = v end
        end
    end
    local v = matType and matieres[matType] or F.MatiereDefaut
    if interieur and v > 0 and v < F.MatiereInterieur then v = F.MatiereInterieur end
    return v
end

---------------------------------------------------------------- vFire (2.1)
-- vFire est-il chargé ? (Workshop 1525218777 ; il pose lui-même « vFireInstalled » pour les autres addons)
function LPInc.VFirePresent()
    if vFireInstalled ~= true or not isfunction(vFireLifeToState) or not isfunction(vFireStateToLife) then return false end
    if CLIENT then return isfunction(vFireGetLOD) end
    return isfunction(CreateVFire) and isfunction(CreateVFireBall) and isfunction(CreateVFireEntFires)
        and isfunction(vFireTakeFuel) and isfunction(vFireSetDamageData) and isfunction(vFireGetFires)
end

---------------------------------------------------------------- inscription sous la classe « fire »
-- Côté serveur, jamais sans le moteur : un foyer sans moteur ne s'éteindrait plus. C'est le cas si lp_core manque,
-- ou si ces fichiers sont déposés sur un serveur en marche sans redémarrage (le moteur n'est alors pas chargé).
local function pret()
    return CLIENT or (LPInc.ServeurCharge == true and LPInc.Moteur ~= nil and ENT.Initialize ~= nil)
end

function LPInc.FeuInscrit()
    local st = scripted_ents.GetStored("fire")
    return st ~= nil and st.t == ENT
end

-- Inscrit notre définition. Ne fait rien quand elle est déjà en place.
function LPInc.EnregistrerFeu()
    if not pret() or LPInc.FeuInscrit() then return false end
    scripted_ents.Register(ENT, "fire")
    return true
end

-- Le jeu charge les entités des addons APRÈS lua/autorun : celle de l'addon acheté repasserait par-dessus la
-- nôtre. scripted_ents.Register demande d'abord l'avis de ce hook, et « false » refuse l'inscription : on ne
-- refuse QUE la classe « fire » venue d'ailleurs, et seulement quand notre feu est prêt à la remplacer.
hook.Add("PreRegisterSENT", "LPInc.Feu", function(t, nom)
    if nom == "fire" and t ~= ENT and pret() then return false end
end)

