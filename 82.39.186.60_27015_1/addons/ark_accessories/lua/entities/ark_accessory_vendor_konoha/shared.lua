-- oink.industries
-- lua source: addons/ark_accessories/lua/entities/ark_accessory_vendor_konoha/shared.lua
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

ENT.Type      = "anim"
ENT.Base = 'ark_shop_vendor'
ENT.PrintName = "Vendeur Accessoires Konoha"
ENT.Category  = "Ark Accessory Shop"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Alias de compatibilité : les PNJ déjà placés utilisent le vendeur unique.
ENT.LegacyVendorType = "acc_vendor_konoha"

