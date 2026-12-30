-- oink.industries
-- lua source: addons/ark_medical/lua/entities/ent_ark_medbed/cl_init.lua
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

include("shared.lua")

-- Le lit passe par ARK_LABEL3D, comme les coffres, les objets au sol, la
-- perche et l'analyseur : même badge « E », même titre, même sous-titre, même
-- arbitrage quand plusieurs cibles se disputent la touche.
--
-- L'étiquette maison qui vivait ici dessinait sa propre boîte, sa propre
-- police et sa propre portée — un panneau de plus qui ne ressemblait à aucun
-- autre, et qui grandissait à la main dès qu'on voulait y ajouter une ligne.
--
-- Priorité 110 : juste derrière les coffres (100), devant la perche et
-- l'analyseur (120) et les objets au sol (200). Debout entre un lit et un
-- objet tombé, c'est le lit qui répond.

local PORTEE = 300

-- La bibliotheque n'exporte pas de palette : on declare la notre. `colSous`
-- teinte AUSSI l'accent de l'etiquette (cl_ark_label3d : `o.accent or
-- o.colSous`), donc un patient qui se vide fait virer tout le panneau au rouge.
local COL_WARN   = Color(238, 178, 62, 255)
local COL_DANGER = Color(232, 84, 84, 255)

function ENT:Initialize()
end

function ENT:Draw()
    self:DrawModel()
end

--- Ce que l'étiquette raconte : qui est allongé, et dans quel état.
local function Remplir(ent, tOut)
    local patient = ent:GetNWEntity("ArkMed_Patient")

    if not IsValid(patient) then
        tOut.titre  = "Lit medical"
        tOut.sous   = "Libre"
        tOut.touche = "E"
        tOut.verbe  = "S'allonger"
        return true
    end

    tOut.titre = patient:GetNWString("CharacterName", "Patient")

    -- La VOLEMIE en sous-titre : c'est ce qui permet de traverser une salle et
    -- de voir tout de suite lequel des blessés se vide, sans ouvrir un dossier.
    local bl = patient:GetNWInt("ArkMed_Blood", 100)
    if bl < 100 then
        tOut.sous = "Sang " .. bl .. " %"
        if bl <= 15 then
            tOut.sous = "IL EN MEURT — sang " .. bl .. " %"
            tOut.colSous = COL_DANGER
        elseif bl < 35 then
            tOut.sous = "HEMORRAGIE — sang " .. bl .. " %"
            tOut.colSous = COL_DANGER
        elseif bl < 60 then
            tOut.colSous = COL_WARN
        end
    else
        tOut.sous = "Patient installe"
    end

    tOut.touche = "E"
    tOut.verbe  = "Examiner"
    return true
end

local function Inscrire()
    if not ARK_LABEL3D then return end
    ARK_LABEL3D.RegisterEntityClass("ent_ark_medbed", 110, PORTEE, Remplir)
end

-- Au démarrage la bibliothèque n'existe pas encore : on attend InitPostEntity.
-- En rechargement à chaud, celui-ci ne refirera jamais : on inscrit tout de
-- suite (RegisterEntityClass REMPLACE la couche, pas de doublon).
hook.Add("InitPostEntity", "ArkMedBed_Label3D", Inscrire)
if ARK_LABEL3D then Inscrire() end

