-- oink.industries
-- lua source: addons/ark_core/lua/autorun/sh_fire_setparentatt_guard.lua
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

local m = FindMetaTable("Entity")
if not m then return end
if m._ARK_FireGuarded then return end
m._ARK_FireGuarded = true

local origFire = m.Fire

function m:Fire(input, ...)
    if input == "SetParentAttachment" and not IsValid(self:GetParent()) then
        return
    end
    return origFire(self, input, ...)
end

