-- oink.industries
-- lua source: addons/ark_jutsu_taijutsu/lua/autorun/client/cl_tai_gate_aura_porteur.lua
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
-- Portes célestes : le porteur ne voit plus sa propre grosse aura.
--
-- En troisième personne la caméra est dans l'aura : elle couvre
-- l'écran et on ne voit plus le combat (report joueur, 02/12/2026). Les autres joueurs la voient
-- toujours comme avant (rien ne change côté serveur).
--
-- L'aura est posée par le serveur (sv_tai_gates.lua) et le moteur la
-- renvoie au client à chaque mise à jour complète : un seul arrêt ne
-- suffit pas, on la recoupe donc chez soi toutes les 0,25 s.
-- La couleur de peau et l'aura de chakra des Portes restent visibles.
--
-- ark_portes_aura_perso 1 : remettre l'aura chez soi.
-- ───────────────────────────────────────────────────────────────

local CV = CreateClientConVar("ark_portes_aura_perso", "0", true, false,
    "Voir sa propre grosse aura des Portes célestes (0 = cachée chez soi, les autres la voient)", 0, 1)

local NOMS = {}
for i = 1, 8 do NOMS[i] = "arkaia_aura_porte" .. i .. "_base" end

local function Couper(ent)
    for i = 1, 8 do
        ent:StopParticlesNamed(NOMS[i])
    end
end

-- 19/12 : le serveur pose maintenant l'aura sur un porteur enfant du joueur (ent_ark_porteur_particule, pour ne plus
-- couper ses autres auras) : on la coupe aussi sur ce porteur, sinon le joueur la reverrait chez lui.
timer.Create("Ark_Tai_GateAuraPorteur", 0.25, 0, function()
    if CV:GetBool() then return end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    Couper(ply)
    for _, enfant in ipairs(ply:GetChildren()) do
        if IsValid(enfant) and enfant:GetClass() == "ent_ark_porteur_particule" then
            Couper(enfant)
        end
    end
end)

