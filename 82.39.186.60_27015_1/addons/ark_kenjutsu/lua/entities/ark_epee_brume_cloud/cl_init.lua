-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/entities/ark_epee_brume_cloud/cl_init.lua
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

-- LE PORTEUR NE VOIT PAS SA PROPRE BRUME.
--
-- Le nuage est parente au lanceur : sa particule le suit, donc la camera est
-- DEDANS (le dossier de perf le dit deja d'un effet qui suit un joueur : en
-- troisieme personne la camera se retrouve a l'interieur). Le lanceur ne voyait
-- plus rien de ce qu'il attaquait.
--
-- Il ne s'agit PAS de retirer la brume : les adversaires la voient comme avant,
-- c'est elle qui fait la technique. Seul le porteur en est dispense, et il garde
-- son retour d'etat par le compte a rebours "Nuage Toxique" du HUD.
--
-- Historique : une variante premiere personne "smoke_pipe_player" a existe ici.
-- Elle n'etait livree dans aucun .pcf, donc elle ne montrait rien et remplissait
-- la console d'erreurs. On ne la ressuscite pas : on ne cree simplement aucune
-- particule chez le porteur.
local function EstLePorteur(ent)
    local lp = LocalPlayer()
    if not IsValid(lp) then return false end
    -- Deux sources pour la meme reponse : le nuage est a la fois `SetOwner` et
    -- `SetParent` sur son lanceur, et selon l'ordre d'arrivee des donnees l'une
    -- des deux peut ne pas etre encore resolue chez le client.
    return ent:GetOwner() == lp or ent:GetParent() == lp
end

function ENT:Initialize()
    timer.Simple(0.1, function()
        if not IsValid(self) then return end
        if EstLePorteur(self) then return end
        self.Particle = CreateParticleSystem(self, "arkaia_smoke_pipe", PATTACH_ABSORIGIN_FOLLOW)
    end)
end

function ENT:Draw()
end

