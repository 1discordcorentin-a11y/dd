-- oink.industries
-- lua source: addons/ark_jutsu_taijutsu/lua/taijutsu/sh_taijutsu_expert.lua
-- ═══════════════════════════════════════════════════════════════
--  LA VOIE DE L'EXPERT — sept techniques de taijutsu reservees
-- ═══════════════════════════════════════════════════════════════
--
-- Sept techniques de l'arbre ne s'apprennent que si le staff a ouvert la voie
-- au personnage : Bourrasque Exaltante, Tornade de Jade, Appel du Combat, Pied
-- Devastateur, Berserker, Charge Guerriere, Focalisation.
--
-- ELLES RESTENT DANS L'ARBRE. C'est tout le principe : un ninja sans la voie
-- voit ces techniques a leur place, verrouillees, et apprend TOUT LE RESTE
-- normalement. Ce n'est pas un arbre separe comme le kenjutsu expert — c'est
-- une branche du meme arbre, fermee a clef.
--
-- LA VOIE EST PORTEE PAR LE PERSONNAGE, PAS PAR LE COMPTE : elle vit dans une
-- colonne de `ark_characters`, comme le grade ou les points. Un joueur peut donc
-- avoir un expert et un ninja ordinaire.
--
-- CEUX QUI LES POSSEDENT DEJA LA GARDENT. Au demarrage, tout personnage qui
-- porte au moins une de ces sept techniques se voit ouvrir la voie
-- retroactivement (voir sv_taijutsu_expert.lua). On ne retire rien a personne.

ARK_TAI_EXPERT = ARK_TAI_EXPERT or {}
local M = ARK_TAI_EXPERT

M.COLONNE = "ark_tai_expert"
M.NWVAR   = "Ark_TaiExpert"

-- La liste vient de la config, jamais d'une seconde table a tenir a jour :
-- une copie qui derive est un bug qui ne se voit qu'a l'usage.
function M.EstTechniqueExpert(cle)
    if not cle or cle == "" then return false end
    local d = TAIJUTSU_TREE and TAIJUTSU_TREE[cle]
    return istable(d) and d.expert == true
end

-- Toutes les cles marquees expert. Recalculee a la demande : la config peut
-- etre rechargee a chaud, et sept entrees ne coutent rien a parcourir.
function M.Cles()
    local out = {}
    for cle, d in pairs(TAIJUTSU_TREE or {}) do
        if istable(d) and d.expert then out[#out + 1] = cle end
    end
    return out
end

-- LE PERSONNAGE A-T-IL LA VOIE ?
--
-- Cote serveur la fiche fait foi ; cote client on lit la variable reseau. Les
-- deux repondent a la meme question, et le serveur revalide toujours.
function M.Autorise(ply)
    if not IsValid(ply) then return false end
    if SERVER and istable(ply.Ark_CharacterData) then
        return tonumber(ply.Ark_CharacterData[M.COLONNE]) == 1
    end
    return ply:GetNWBool(M.NWVAR, false)
end

-- Peut-on apprendre CETTE technique ? Rend aussi le motif du refus, pour que
-- l'ecran puisse le dire au joueur au lieu de lui laisser un bouton mort.
function M.PeutApprendre(ply, cle)
    if not M.EstTechniqueExpert(cle) then return true end
    if M.Autorise(ply) then return true end
    return false, "Cette technique est réservée aux experts en taijutsu."
end

