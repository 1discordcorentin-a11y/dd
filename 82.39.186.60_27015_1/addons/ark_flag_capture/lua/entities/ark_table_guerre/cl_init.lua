-- oink.industries
-- lua source: addons/ark_flag_capture/lua/entities/ark_table_guerre/cl_init.lua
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

-- Le nom flotte au-dessus de la cloche, de près seulement : à plus de 600 u
-- on ne dessine que le modèle.
local PORTEE2 = 600 * 600

function ENT:Draw()
    self:DrawModel()
    local lp = LocalPlayer()
    if not IsValid(lp) or lp:GetPos():DistToSqr(self:GetPos()) > PORTEE2 then return end
    if ARK_FLAGOPS and ARK_FLAGOPS.Panneau then
        self._ArkHaut = self._ArkHaut or (self:OBBMaxs().z + 22)
        ARK_FLAGOPS.Panneau(self, self._ArkHaut, "CLOCHE DE GUERRE", "E — carte des territoires")
    end
end

