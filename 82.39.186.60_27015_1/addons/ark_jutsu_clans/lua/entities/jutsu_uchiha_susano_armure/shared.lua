-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/jutsu_uchiha_susano_armure/shared.lua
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

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Susanoo Armor"

-- Deux morphologies selon la maîtrise : un seul bras d'abord, le buste
-- ensuite. Le niveau charnière est ARM_MAX_LEVEL.
ENT.MDL_ARM  = "models/slayn/arkaia/arkaia_susano_1_arm/arkaia_susano_1_arm.mdl"
ENT.MDL_FULL = "models/slayn/arkaia/arkaia_susano/arkaia_susano.mdl"

-- Niveaux 1 à 3 = bras seul, 4 et 5 = buste complet.
ENT.ARM_MAX_LEVEL = 3

-- Hauteur du modèle. Répliquée : le SetPos serveur et le SetRenderOrigin
-- client doivent lire LA MÊME valeur, sinon le porteur voit son armure à une
-- hauteur et les autres joueurs à une autre.
if SERVER then
    -- ATTENTION, `FCVAR_ARCHIVE` : sur un serveur qui a deja une valeur en
    -- base, ce defaut est IGNORE. Changer le chiffre ici ne suffit donc pas —
    -- il faut aussi taper `ark_susano_armure_z -16` en console une fois.
    CreateConVar("ark_susano_armure_z", "-16",
        bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED),
        "Decalage vertical de l'armure de Susano, en unites", -64, 64)
end

-- Lu à chaque frame, sans cache : le réglage se voit en direct.
function ENT:ArkZOffset()
    local cv = GetConVar("ark_susano_armure_z")
    return cv and cv:GetFloat() or -16
end

if SERVER then
    util.PrecacheModel(ENT.MDL_ARM)
    util.PrecacheModel(ENT.MDL_FULL)
end

-- Séquences. Aucune n'a d'activité déclarée dans les modèles : elles se
-- jouent par NOM, jamais par ACT_*.
--
-- Le partage n'est pas symétrique. Le buste a les trois attaques gauche que
-- le bras seul n'a pas ; le bras seul a la saisie (la seule séquence bouclée
-- des deux modèles) que le buste n'a pas. Communes : right1, right2, heavy.
ENT.SEQ = {
    arm = {
        combo = { "nr_Mangekyo_sussano_right1", "nr_Mangekyo_sussano_right2", "nr_Mangekyo_sussano_heavy" },
        heavy = "nr_Mangekyo_sussano_heavy",
        grab      = "Susanoo_Grab",
        grabLoop  = "Susanoo_Grab_Loop",
    },
    full = {
        combo = {
            "nr_Mangekyo_sussano_right1", "nr_Mangekyo_sussano_left1",
            "nr_Mangekyo_sussano_right2", "nr_Mangekyo_sussano_left2",
            "nr_Mangekyo_sussano_left3",
        },
        heavy = "nr_Mangekyo_sussano_heavy",
    },
}

-- L'idle des deux modèles s'appelle « ragdoll » (séquence 0, 3,33 s). Elle
-- n'est pas marquée bouclante : ARK_SUSANO la relance à la fin, sinon elle
-- se fige sur sa dernière image.
ENT.IDLE_CAND = { "ragdoll" }
ENT.IDLE_LOOP = true

-- Repli si le modèle chargé n'expose pas « ragdoll » : on fige la première
-- image de right1, qui est la garde, plutôt que le bras tendu du coup passé.
ENT.REST_SEQ   = "nr_Mangekyo_sussano_right1"
ENT.REST_CYCLE = 0

