-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/pilon/sh_pilon.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- LE PILON DE POULET (27/11/2026), PARTAGE. Un gros pilon de viande facon manga, tenu par l'os d'une main :
--   clic gauche   on tape avec (enchainement court de l'entree ARK_SWORD_CONFIG, degats modestes, son de viande)
--   clic droit    on mange : le pilon monte a la bouche, une bouchee, et on GROSSIT un peu. Il ne s'epuise jamais.
-- Chaque bouchee fait monter le ventre (et la corpulence toutes les quelques bouchees) dans la silhouette du personnage
-- (sh_ark_silhouette.lua), plafonnee a +10. Le gain est ecrit comme le chirurgien et la creation l'ecrivent (colonne
-- ark_silhouette, ARK_SILHOUETTE.Valider, ARK_SQLQuote) : il reste sur le personnage, et le chirurgien le reprend.
-- Une bouchee a son delai (bouchee_delai) : sans lui, un joueur serait au maximum en une seconde.
-- Modele : « Chicken Leg » de Quaternius (Poly Pizza), domaine public (CC0), arrondi et peint pour Arkaia.
ARK_PILON = ARK_PILON or {}
local P = ARK_PILON

P.CLASSE = "ark_swep_pilon"
P.OBJET = "pilon"
P.MODELE = "models/slayn/arkaia/arkaia_pilon/arkaia_pilon.mdl"

-- Sons deja en jeu : HL2 (toujours monte) et articles 5 / 8 (publies). Aucun son neuf.
P.SONS = {
    bouchee = "slayn/arkaia/arkaia_sfx/bite_uzumaki.wav",          -- article 8
    deglutition = "npc/barnacle/barnacle_gulp1.wav",               -- HL2
    vent = "weapons/iceaxe/iceaxe_swing1.wav",                     -- HL2
    impact = { "physics/flesh/flesh_squishy_impact_hard1.wav",     -- HL2
               "physics/flesh/flesh_squishy_impact_hard2.wav",
               "physics/flesh/flesh_squishy_impact_hard4.wav" },
    coup = "ark_aa/S_PL_SE_hit_punch_01.wav",                      -- article 5
}

-- Le geste de la bouchee : l'emote existante « Manger une brochette » (main droite a la bouche), jouee en partie.
P.ANIM_BOUCHEE = "arkaia_lobby_etc_emotion_festivals_type8"

-- Valeurs par defaut ; celles de l'entree ARK_SWORD_CONFIG (panel d'equilibrage) passent devant.
P.DEFAUT = {
    bouchee_delai = 1.6,        -- secondes entre deux bouchees
    bouchee_duree = 1.05,       -- le geste : monter a la bouche, mordre, puis retour a la garde
    bouchee_morsure = 0.75,     -- instant de la morsure dans le geste (son, gonflement)
    bouchee_anim_debut = 0.2,   -- point d'entree dans l'emote (0..1) : la main part vers la bouche
    bouchee_anim_vitesse = 1.5, -- vitesse de lecture de l'emote
    bouchee_penche_y = 35,      -- inclinaison du pilon vers la bouche pendant le geste, autour de la paume (degres)
    bouchee_penche_x = 0,       -- idem, autour de l'axe des doigts (degres) ; reglees au banc (27/11)
    ventre_par_bouchee = 1,     -- crans de ventre par bouchee (sur 10)
    corpulence_toutes = 3,      -- un cran de corpulence toutes les N bouchees
    plafond_silhouette = 10,    -- plafond des deux curseurs (S.MAX)
    deglutition_toutes = 3,     -- la deglutition, une bouchee sur N
}

function P.Cfg()
    return ARK_SWORD_CONFIG and ARK_SWORD_CONFIG.GetConfig and ARK_SWORD_CONFIG:GetConfig(P.CLASSE)
end

function P.Num(k)
    local c = P.Cfg()
    local v = c and tonumber(c[k])
    if v == nil or v ~= v then return P.DEFAUT[k] end
    return v
end

--- le pilon est-il l'arme en main de ce joueur ?
function P.EnMain(ply)
    if not IsValid(ply) then return nil end
    local w = ply:GetActiveWeapon()
    if IsValid(w) and w:GetClass() == P.CLASSE then return w end
    return nil
end

--- Dosage de l'inclinaison du pilon vers la bouche (ark_swep_pilon.lua, DrawWorldModel) : 0 hors bouchee, monte
--- jusqu'a 1 juste avant la morsure, tenu pendant la morsure, redescend a 0 a la fin du geste.
function P.Penche(w)
    if not IsValid(w) or not w.GetBoucheeT then return 0 end
    local t0 = w:GetBoucheeT()
    if t0 <= 0 then return 0 end
    local t = CurTime() - t0
    local duree, m = P.Num("bouchee_duree"), P.Num("bouchee_morsure")
    if t <= 0 or t >= duree then return 0 end
    local a, b = math.max(m - 0.15, 0.05), math.min(m + 0.1, duree - 0.05)
    local x
    if t < a then x = t / a
    elseif t < b then x = 1
    else x = 1 - (t - b) / math.max(duree - b, 0.05) end
    return x * x * (3 - 2 * x)
end

--- le porteur est-il en train de manger (geste de la bouchee en cours) ?
function P.Mange(w)
    if not IsValid(w) or not w.GetBoucheeT then return false end
    local t0 = w:GetBoucheeT()
    return t0 > 0 and CurTime() < t0 + P.Num("bouchee_duree")
end

