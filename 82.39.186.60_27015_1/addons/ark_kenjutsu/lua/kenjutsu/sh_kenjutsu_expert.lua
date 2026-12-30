-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/sh_kenjutsu_expert.lua
-- ═══════════════════════════════════════════════════════════════
--  LA VOIE DE L'EXPERT — kenjutsu
-- ═══════════════════════════════════════════════════════════════
--
-- Les techniques de KENJUTSU_EXPERT_TREE ne s'apprennent que si le staff a
-- ouvert la voie au personnage. Meme forme que la voie experte du taijutsu
-- (sh_taijutsu_expert.lua) : une colonne sur `ark_characters`, une variable
-- reseau d'affichage, un refus pose dans le receveur serveur.
--
-- LA VOIE EST PORTEE PAR LE PERSONNAGE, PAS PAR LE COMPTE. Un joueur peut avoir
-- un expert et un ninja ordinaire.
--
-- TROIS ETATS, PAS DEUX. La colonne vaut 0 tant que personne n'a rien decide,
-- 1 quand la voie est ouverte, 2 quand le staff l'a fermee a la main. La reprise
-- retroactive du demarrage n'ouvre que les fiches a 0 : sans le 2, une voie
-- fermee a la main sur un porteur de technique experte se rouvrirait toute
-- seule au redemarrage suivant.
--
-- ⚠ ECART VOULU AVEC LE TAIJUTSU. La voie experte du taijutsu n'a que deux
-- etats : la fermer ecrit 0, et sa reprise rouvre donc au redemarrage toute
-- voie retiree a un porteur. C'est SON defaut, pas un modele. Ne jamais
-- « aligner » ce fichier sur sv_taijutsu_expert.lua en ramenant la fermeture a
-- 0 : on reintroduirait ici le meme bug. S'il faut aligner, c'est le taijutsu
-- qui doit passer a trois etats. Le banc banc_kenjutsu_expert.lua le verifie
-- (« reprise rejouee : les voies fermees a la main restent fermees »).

ARK_KEN_EXPERT = ARK_KEN_EXPERT or {}
local M = ARK_KEN_EXPERT

M.COLONNE = "ark_ken_expert"
M.NWVAR   = "Ark_KenExpert"

M.JAMAIS  = 0
M.OUVERTE = 1
M.FERMEE  = 2

M.MOTIF = "Cette technique est réservée aux experts en kenjutsu."

-- Le marquage vit dans l'entree de l'arbre (`expert = true`), jamais dans une
-- seconde liste : une copie qui derive est un bug qui ne se voit qu'a l'usage.
function M.EstTechniqueExpert(cle)
    if not cle or cle == "" then return false end
    local d = ARK_KenjutsuGetTreeEntry and ARK_KenjutsuGetTreeEntry(cle)
    return istable(d) and d.expert == true
end

-- Toutes les cles marquees expert. Recalculee a la demande : la config peut
-- etre rechargee a chaud, et trois entrees ne coutent rien a parcourir.
function M.Cles()
    local out = {}
    for cle, d in pairs(KENJUTSU_EXPERT_TREE or {}) do
        if istable(d) and d.expert == true then out[#out + 1] = cle end
    end
    return out
end

-- LE PERSONNAGE A-T-IL LA VOIE ?
--
-- Cote serveur la fiche fait foi, et seulement elle : une fiche absente ou une
-- colonne pas encore chargee repond « non », sans rien sanctionner. Cote client
-- on lit la variable reseau, qui n'accorde aucun droit.
-- ── LE VERROU PAR COMPTE, LEVE ────────────────────────────────────────────
--
-- Pendant le rodage (28 septembre 2026), le Kenjutsu Expert n'etait ouvert
-- qu'a deux comptes Steam listes ici, par-dessus la voie. Le rodage est fini :
-- la table est vide, et la SEULE porte redevient la voie du personnage, que le
-- staff ouvre avec `kenexpert` depuis le !menu (29 septembre 2026).
--
-- LA TABLE RESTE, VIDE. Vide = aucun filtre, tout le monde repasse. C'est le
-- comportement que M.CompteAutorise decrit juste en dessous, et c'est voulu :
-- remettre un SteamID ici referme instantanement, sans toucher a une seule
-- fiche en base. Ne pas supprimer la table pour « faire propre » — ce serait
-- retirer le seul moyen de refermer en urgence.
--
-- Partage exprès : le serveur refuse, et l'ecran evite d'afficher une branche
-- qui ne menerait a rien. Le serveur reste seul juge.
M.RESERVE = {}

--- Ce compte peut-il se servir de la voie, quelle que soit sa fiche ?
function M.CompteAutorise(ply)
    if not IsValid(ply) then return false end
    if next(M.RESERVE) == nil then return true end
    local sid = ply.ArkSID64
    if not sid then sid = ply:SteamID64(); if sid ~= "0" then ply.ArkSID64 = sid end end   -- un "0" (joueur pas encore authentifie) n'est pas garde : on relit au prochain appel
    return M.RESERVE[tostring(sid)] == true
end

function M.Autorise(ply)
    if not IsValid(ply) then return false end
    if not M.CompteAutorise(ply) then return false end
    if SERVER then
        local fiche = ply.Ark_CharacterData
        return istable(fiche) and tonumber(fiche[M.COLONNE]) == M.OUVERTE
    end
    return ply:GetNWBool(M.NWVAR, false)
end

-- LE VERROU. Appele par le receveur serveur ET par l'ecran : c'est la meme
-- question, posee au meme endroit. Rend le motif du refus pour qu'il soit dit.
function M.PeutApprendre(ply, cle)
    if not M.EstTechniqueExpert(cle) then return true end
    if M.Autorise(ply) then return true end
    return false, M.MOTIF
end

