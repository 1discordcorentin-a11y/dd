-- oink.industries
-- lua source: addons/ark_missions/lua/ark_missions/cl_mission_jeux.lua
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

if SERVER then return end

-- ============================================================================
--  MINI-JEUX DE MISSION, COTE CLIENT : le registre et le fil.
--
--  Un jeu s'inscrit par ARK_MISSIONS.Jeux.Enregistrer(nom, { Ouvrir = f }) ;
--  f(params, finir) ouvre son panneau et appelle finir(reussi, score) UNE fois
--  (fin de partie, Echap, fermeture). Le resultat part avec le jeton recu.
-- ============================================================================

ARK_MISSIONS = ARK_MISSIONS or {}
local J = ARK_MISSIONS.Jeux or {}
ARK_MISSIONS.Jeux = J
J.Types = J.Types or {}

J.NET_DEMANDE = "ARK_Mission_Jeu"
J.NET_FIN = "ARK_Mission_JeuFin"

function J.Enregistrer(nom, def)
    J.Types[nom] = def
end

net.Receive(J.NET_DEMANDE, function()
    local jeton = net.ReadUInt(32)
    local nom = net.ReadString()
    local params = {
        niveau = net.ReadUInt(2),
        variante = net.ReadUInt(4),
        mode = net.ReadUInt(4),
        graine = net.ReadUInt(16),
        depart = net.ReadUInt(7),
        max = net.ReadUInt(8),
        min = net.ReadUInt(8) / 10,
        titre = net.ReadString(),
        sous_titre = net.ReadString(),
    }

    local fini = false
    local function Finir(reussi, score)
        if fini then return end
        fini = true
        net.Start(J.NET_FIN)
        net.WriteUInt(jeton, 32)
        net.WriteBool(reussi == true)
        net.WriteUInt(math.Clamp(math.floor(tonumber(score) or 0), 0, 100), 7)
        net.SendToServer()
    end

    local def = J.Types[nom]
    if not def or not def.Ouvrir then Finir(false, 0) return end
    local ok, err = pcall(def.Ouvrir, params, Finir)
    if not ok then
        ErrorNoHalt("[ARK MISSIONS] jeu « " .. nom .. " » : " .. tostring(err) .. "\n")
        Finir(false, 0)
    end
end)

