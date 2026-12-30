-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/client/cl_hozuki_liquefaction.lua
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

hook.Add("PrePlayerDraw", "ARK_Hozuki_Liquefaction_BodyHide", function(ply)
    if ply:GetNWBool("Hozuki_Liquefaction_Active", false) then
        -- LA TETE SE CACHE ICI. Le masqueur vivait dans le PostPlayerDraw juste
        -- en dessous — qui ne tourne JAMAIS, puisque le return true de cette
        -- fonction coupe le rendu du joueur et tout ce qui suit. La tete et la
        -- chevelure flottaient donc dans la flaque.
        if IsValid(ply.ARKHead) then ply.ARKHead:SetNoDraw(true) end
        return true
    end
end)

-- (Un PostPlayerDraw « masqueur de tete » vivait ici. Il ne tournait JAMAIS
-- dans son cas : le PrePlayerDraw ci-dessus renvoie true, le moteur ne dessine
-- pas le joueur et n'appelle pas PostPlayerDraw. Il ne coutait que pour tous
-- les autres joueurs, a chaque passage de dessin. Retire le 27/09/2026 ; le
-- hook.Remove nettoie aussi un rechargement a chaud.)
hook.Remove("PostPlayerDraw", "ARK_Hozuki_Liquefaction_HeadHide")

