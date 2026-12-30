-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/jutsu_uchiha_susano_armure/cl_init.lua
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

include('shared.lua')

function ENT:Draw()
	self:DrawModel()
end

function ENT:Think()
	local owner = self:GetOwner()

	if owner == LocalPlayer() and IsValid(owner) then
		local ownerPos = owner:GetPos()
		local ownerAng = owner:GetAngles()

		-- Même décalage que le SetPos serveur, sinon le porteur verrait son
		-- armure plus haut que ne la voient les autres.
		self:SetRenderOrigin(ownerPos + Vector(0, 0, self:ArkZOffset()))
		self:SetRenderAngles(Angle(0, ownerAng.y, 0))
	end
end

