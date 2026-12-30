-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_palourde_invis.lua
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

if not CLIENT then return end

hook.Add("PrePlayerDraw", "ARK_Palourde_Invis_Body", function(ply)
    if ply:GetNWBool("Ark_PalourdeInvisible", false) then
        return true
    end
end)

-- (Un PostPlayerDraw « masqueur de tete » vivait ici. Il ne tournait JAMAIS
-- dans son cas : le PrePlayerDraw ci-dessus renvoie true, le moteur ne dessine
-- pas le joueur et n'appelle pas PostPlayerDraw. Il ne coutait que pour tous
-- les autres joueurs, a chaque passage de dessin. Retire le 27/09/2026 ; le
-- hook.Remove nettoie aussi un rechargement a chaud.)
hook.Remove("PostPlayerDraw", "ARK_Palourde_Invis_Extras")

hook.Add("PlayerFootstep", "ARK_Palourde_Invis_Steps", function(ply)
    if ply:GetNWBool("Ark_PalourdeInvisible", false) then
        return true
    end
end)

print("[ARK JUTSU] Clam Invisibility Hooks Loaded (Client)")

