-- oink.industries
-- lua source: addons/ark_wos/lua/wos/anim_extension/holdtypes/ark_postures_combat.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2028 Arkaïa
-- Hébergé par arkaia-community.com
-- Tous droits réservés. Toute reproduction, distribution ou
-- modification de ce code est strictement interdite sans une
-- autorisation par Slayn écrite préalable.
-- ───────────────────────────────────────────────────────────────
--
-- LES POSTURES DE COMBAT.
--
-- Une posture, c'est QUATRE animations qui vont ensemble : l'attente, la
-- marche, la course, le sprint. Le moteur d'animation les choisit selon l'etat
-- du joueur et fond de l'une a l'autre tout seul — c'est lui qui sait quand la
-- transition a lieu, et il ne remet plus la phase a zero en la faisant.
--
-- CE QUI CLOCHAIT AVANT. La cascade d'animation decidait elle-meme, en dur, et
-- renvoyait une ACTIVITE differente entre l'arret et le mouvement : le passage
-- de l'un a l'autre repartait du debut de l'animation. D'ou une transition
-- cassante entre la garde et le premier pas.
--
-- LA REGLE DE COMPOSITION : marche, course et sprint sont les MEMES pour toutes
-- les classes. Seule l'ATTENTE change. C'est ce qui donne des transitions
-- propres — trois quarts de la posture sont litteralement la meme animation
-- d'une classe a l'autre, seule la pose de garde signe la classe.

if not wOS or not wOS.AnimExtension then return end

-- Le socle de deplacement, partage. Ne pas le differencier par classe : c'est
-- precisement ce partage qui rend les transitions invisibles.
local DEPLACEMENT = {
    walk   = "arkaia_naruto_juk_a_slowwalk_kaesar",
    run    = "arkaia_naruto_juk_a_move_kaesar",
    sprint = "arkaia_naruto_juk_a_stanceb_run_kaesar",
}

-- L'attente, seule signature de la classe.
local POSTURES = {
    ["ark-posture-defaut"]     = "arkaia_naruto_juk_idle03_kaesar",
    ["ark-posture-medecin"]    = "arkaia_naruto_juk_a_stancea_idle_kaesar",
    ["ark-posture-defenseur"]  = "arkaia_naruto_juk_a_stanceb_idle_kaesar",
    ["ark-posture-combattant"] = "arkaia_naruto_juk_idle04_kaesar",
    ["ark-posture-eclaireur"]  = "arkaia_naruto_juk_idle02_kaesar",
}

for nom, idle in pairs(POSTURES) do
    local DATA = {}
    DATA.Name         = nom
    DATA.HoldType     = nom
    DATA.BaseHoldType = "normal"
    DATA.Translations = {}

    DATA.Translations[ACT_MP_WALK]       = { { Sequence = DEPLACEMENT.walk,   Weight = 1 } }
    DATA.Translations[ACT_MP_RUN]        = { { Sequence = DEPLACEMENT.run,    Weight = 1 } }
    DATA.Translations[ACT_MP_SPRINT]     = { { Sequence = DEPLACEMENT.sprint, Weight = 1 } }
    DATA.Translations[ACT_MP_STAND_IDLE] = { { Sequence = idle,               Weight = 1 } }

    wOS.AnimExtension:RegisterHoldtype(DATA)
end

-- Classe du joueur -> posture. Le taijutsuka n'a aucune nature de chakra : sa
-- facon de se battre le definit, donc sa posture prime sur celle de sa classe.
ARK_POSTURES_COMBAT = {
    medecin    = "ark-posture-medecin",
    defenseur  = "ark-posture-defenseur",   -- « Cuirassé » dans le menu
    combattant = "ark-posture-combattant",
    eclaireur  = "ark-posture-eclaireur",
}
ARK_POSTURE_DEFAUT     = "ark-posture-defaut"
ARK_POSTURE_TAIJUTSUKA = "ark-posture-eclaireur"

function ARK_PostureDe(ply)
    if not IsValid(ply) then return ARK_POSTURE_DEFAUT end
    if ply:GetNWString("CharacterChakraNature", "") == "" then
        return ARK_POSTURE_TAIJUTSUKA
    end
    return ARK_POSTURES_COMBAT[ply:GetNWString("Ark_PlayerClass", "")] or ARK_POSTURE_DEFAUT
end

