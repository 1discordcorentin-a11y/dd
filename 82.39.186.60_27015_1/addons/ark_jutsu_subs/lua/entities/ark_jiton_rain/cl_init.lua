-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ark_jiton_rain/cl_init.lua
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

function ENT:Initialize()
    self.Model = ClientsideModel("models/hunter/blocks/cube075x075x075.mdl")
    if IsValid(self.Model) then
        self.Model:SetNoDraw(true)
    end

end

function ENT:Draw()
end

function ENT:OnRemove()
    if IsValid(self.Model) then
        self.Model:Remove()
    end
end

