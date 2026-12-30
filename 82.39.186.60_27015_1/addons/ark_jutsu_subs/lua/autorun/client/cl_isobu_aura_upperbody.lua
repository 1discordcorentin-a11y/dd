-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_isobu_aura_upperbody.lua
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

-- ───────────────────────────────────────────────────────────────

-- Hébergé par arkaia-community.com
-- Tous droits réservés.
-- ───────────────────────────────────────────────────────────────
-- Bonemerge upperbody Sanbi retiré. Ce fichier reste pour que le
-- lua_refresh nettoie proprement les références encore en mémoire
-- (timer, hook, ClientsideModels orphelins) après la dépréciation.
--
-- Suppressible une fois que tous les serveurs ont redémarré.
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

timer.Remove("Ark_IsobuUpper_Poll")
hook.Remove("EntityRemoved", "Ark_IsobuUpper_EntityRemoved")

local OLD_MODEL = "models/slayn/arkaia/arkaia_aura_sanbi_ks/arkaia_aura_sanbi_ks.mdl"

for _, ent in ipairs(ents.GetAll()) do
    if not IsValid(ent) then continue end
    if ent:GetClass() ~= "class C_ClientModelEntity" and ent:GetClass() ~= "ClientsideModel" then continue end
    if ent:GetModel() == OLD_MODEL then
        ent:Remove()
    end
end

