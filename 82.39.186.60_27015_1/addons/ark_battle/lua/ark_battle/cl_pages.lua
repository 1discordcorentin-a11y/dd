-- oink.industries
-- lua source: addons/ark_battle/lua/ark_battle/cl_pages.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- LE TABLEAU DES JOUEURS, pour le TAB (cl_tab.lua). 18/12/2026, Slayn : « vu que tu vas faire dans le menu tab
-- directement, retire ça […] quand on appuie sur F4 ». La page F4 est retirée ; il reste la réception du tableau.

if not CLIENT then return end

local BN = ARK_BATTLE
local ACT = BN.ACT

local joueurs = { {}, {} }          -- par camp, du plus haut niveau au plus bas
-- les cartes de chaque joueur, par numéro d'entité : le serveur ne les renvoie que quand elles changent
local cartesDe, SANS = {}, {}

net.Receive(BN.NET.TABLEAU, function()
    joueurs = { {}, {} }
    for rang = 1, net.ReadUInt(7) do
        local ent, v = net.ReadUInt(8), net.ReadUInt(2)
        local l = { rang = rang, ent = ent, nom = BN.NomDe(ent), niv = net.ReadUInt(7), elims = net.ReadUInt(10), aides = net.ReadUInt(10),
            morts = net.ReadUInt(10), la = net.ReadBool(), moi = net.ReadBool() }
        if net.ReadBool() then
            local cs = {}
            for i = 1, net.ReadUInt(5) do cs[i] = net.ReadUInt(7) end
            if ent > 0 then cartesDe[ent] = cs end
            l.cartes = cs
        else
            l.cartes = cartesDe[ent] or SANS
        end
        local t = joueurs[v] or joueurs[1]
        t[#t + 1] = l
    end
    if BN.TabChange then BN.TabChange() end
end)

--- Demande le tableau au serveur (il en répond un toutes les 1,5 s au plus).
function BN.DemanderTableau() BN.Envoyer(ACT.TABLEAU) end

--- Les joueurs par camp (cl_tab.lua) : { [1] = Konoha, [2] = Kiri }, chaque ligne avec `.cartes` (numéros).
function BN.TabJoueurs() return joueurs end

