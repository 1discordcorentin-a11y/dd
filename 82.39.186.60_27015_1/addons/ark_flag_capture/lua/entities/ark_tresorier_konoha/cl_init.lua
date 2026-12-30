-- oink.industries
-- lua source: addons/ark_flag_capture/lua/entities/ark_tresorier_konoha/cl_init.lua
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

local PORTEE2 = 1000 * 1000

--- La hauteur du panneau : au-dessus de la tête du PNJ (mesurée une fois sur
--- son os de tête), quel que soit son modèle.
local function Hauteur(ent)
    if ent._ArkHaut then return ent._ArkHaut end
    local os_ = ent:LookupBone("ValveBiped.Bip01_Head1")
    local m = os_ and ent:GetBoneMatrix(os_)
    if m then
        -- une matrice lue avant le premier rendu tombe sur l'origine : on l'ignore
        local h = m:GetField(3, 4) - ent:GetPos().z + 16
        if h > 30 then ent._ArkHaut = h return h end
    end
    return ent:OBBMaxs().z + 12
end

function ENT:Draw()
    self:DrawModel()
    local lp = LocalPlayer()
    if not IsValid(lp) or lp:GetPos():DistToSqr(self:GetPos()) > PORTEE2 then return end
    if ARK_FLAGOPS and ARK_FLAGOPS.Panneau then
        local porte = ARK_FLAGOPS.JePorteUnCoffre and ARK_FLAGOPS.JePorteUnCoffre()
        ARK_FLAGOPS.Panneau(self, Hauteur(self), "TRÉSORIER DE KONOHA", porte and "E — livrer le coffre de guerre"
            or "Rapportez-lui les coffres de guerre")
    end
end

