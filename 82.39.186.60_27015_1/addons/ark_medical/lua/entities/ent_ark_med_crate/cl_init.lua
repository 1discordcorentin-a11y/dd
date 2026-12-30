-- oink.industries
-- lua source: addons/ark_medical/lua/entities/ent_ark_med_crate/cl_init.lua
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

-- L'étiquette du carton passe par ARK_LABEL3D : le MÊME rendu que les objets
-- au sol et les coffres (badge E, verbe, titre, sous-titre), pas un panneau
-- 3D2D maison qui jure à côté. Priorité 150 : devant les objets au sol (200),
-- derrière les coffres (100).

local PORTEE = 400

function ENT:Initialize()
end

function ENT:Draw()
    self:DrawModel()
end

--- Nom du contenu, mis en cache par carton : le catalogue est partagé, et une
--- étiquette se relit à chaque image.
function ENT:ArkContenu()
    local id  = self:GetItemID()
    local qte = self:GetQuantite()
    if id == self.CacheID and qte == self.CacheQte and self.CacheTxt then
        return self.CacheTxt
    end

    local m = ARK_MEDICAL and ARK_MEDICAL.Pharmacie
        and ARK_MEDICAL.Pharmacie.Par and ARK_MEDICAL.Pharmacie.Par[id]
    local nom = m and m.nom or "Fourniture medicale"

    self.CacheID  = id
    self.CacheQte = qte
    self.CacheTxt = qte > 1 and (nom .. "  ×" .. qte) or nom
    return self.CacheTxt
end

local function Inscrire()
    if not ARK_LABEL3D then return end

    ARK_LABEL3D.RegisterEntityClass("ent_ark_med_crate", 150, PORTEE, function(ent, tOut)
        tOut.titre  = ent:ArkContenu()
        tOut.sous   = "Livraison pharmacie"
        tOut.touche = "E"
        tOut.verbe  = "Ramasser"
        return true
    end)
end

-- Au demarrage la bibliotheque n'existe pas encore : on attend InitPostEntity.
-- En rechargement a chaud, InitPostEntity ne refirera jamais : on inscrit tout
-- de suite (RegisterEntityClass REMPLACE la couche, pas de doublon).
hook.Add("InitPostEntity", "ArkMedCrate_Label3D", Inscrire)
if ARK_LABEL3D then Inscrire() end

