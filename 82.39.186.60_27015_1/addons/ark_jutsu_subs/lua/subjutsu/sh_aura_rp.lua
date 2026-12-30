-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/sh_aura_rp.lua
-- ============================================================================
--  PRESSION DE CHAKRA (sub_aura_rp) : UNE AURA RP, UN STYLE PAR CLAN. 19/12/2026.
-- ----------------------------------------------------------------------------
--  Slayn (19/12) : « les auras RP, c'est en gros la pression de chakra. mais selon le clan, etc. Exactement comme le
--  genjutsu en fait. […] C'est un spell qu'on va modifier pour qu'il s'adapte à plusieurs et avec un nouveau
--  changement visuel. »
--
--  Rendu repris du prototype de Toshi (« Auras RP », version 35, 13-14/12) : enveloppe de chakra sur le corps, vent au
--  sol a chaque pulsation, pression vue par les temoins proches (traits, ecran qui se resserre, camera qui tremble).
--  RP PUR : aucun effet de jeu. Rien ne voyage sur le reseau en dehors de trois valeurs NW2 posees par le SERVEUR
--  (debut, fin, style) : un client ne choisit ni son style ni sa duree.
--
--  Un clan de plus : une ligne dans A.PAR_CLAN. Un style de plus : une ligne dans A.PALETTES (nom libre, `style` = un
--  ornement anime de subjutsu/cl_aura_rp_styles.lua, sans `style` = l'enveloppe seule, a la couleur `ton`).
--
--  Logique : autorun/server/sub_aura_rp.lua. Rendu : autorun/client/cl_sub_aura_rp.lua et subjutsu/cl_aura_rp*.lua.
--  Contenu (materiaux ark_aura_rp/*, shaders ark_aurarp_*) : Workshop.
-- ============================================================================

ARK_AURA_RP = ARK_AURA_RP or {}
local A = ARK_AURA_RP

A.JUTSU = "sub_aura_rp"

-- ── Reglages du rendu (prototype v35) ───────────────────────────────────────────────────────────────────────────────
A.DUREE          = 30                        -- s, si la config ne la donne pas (bornes 10-120 cote serveur)
A.RAYON_TEINTE   = 700                       -- u : au-dela, l'ecran n'est plus teinte
A.RAYON_PLEIN    = 260                       -- u : en deca, teinte pleine (fondu entre les deux)
A.COULEUR        = Color(122, 92, 255)       -- violet du clip : la teinte du style neutre
A.ANNEAU_RAYON   = 170                       -- u : rayon final d'un anneau de vent au sol ; battement fort : x 1,22
A.ANNEAU_COULEUR = Color(225, 220, 245)      -- anneaux : blanc-lavande
A.TEINTE_FORCE   = 0.85                      -- force de la teinte d'ecran (0 a 1)
A.TEINTE_LANCEUR = true                      -- l'ecran du lanceur se teinte aussi
A.PERIODE        = 0.74                      -- s entre deux pulsations
A.FONDU_DEBUT    = 0.50                      -- s : apparition
A.FONDU_FIN      = 0.70                      -- s : extinction
A.DIST_MAX       = 3000                      -- u : au-dela, rien n'est dessine pour ce lanceur

-- ── Styles ──────────────────────────────────────────────────────────────────────────────────────────────────────────
-- ton = enveloppe et teinte d'ecran ; vent = anneaux et traits au sol ; lampe = lumiere posee sur la map.
-- Les quatre ornements animes (`style` 1 a 4) ont leurs propres couleurs dans cl_aura_rp_styles.lua.
A.PALETTES = {
    -- prototype v35
    violet    = {ton = A.COULEUR,              vent = A.ANNEAU_COULEUR,         lampe = Color(104, 67, 255)},
    rouge     = {ton = Color(255, 17, 53),     vent = Color(255, 177, 185),     lampe = Color(255, 14, 32)},
    bleu      = {ton = Color(16, 123, 255),    vent = Color(162, 226, 255),     lampe = Color(16, 107, 255)},
    ["or"]    = {ton = Color(255, 176, 22),    vent = Color(255, 229, 149),     lampe = Color(255, 158, 14)},
    orage     = {style = 1, ton = Color(26, 153, 255),  vent = Color(102, 224, 255), lampe = Color(32, 152, 255)},
    sakura    = {style = 2, ton = Color(255, 87, 159),  vent = Color(255, 189, 220), lampe = Color(255, 82, 141)},
    cendre    = {style = 3, ton = Color(235, 37, 11),   vent = Color(255, 111, 42),  lampe = Color(255, 61, 7)},
    aurore    = {style = 4, ton = Color(29, 226, 160),  vent = Color(157, 255, 219), lampe = Color(21, 212, 159)},
    -- 19/12 : six teintes de plus, pour que les clans majeurs ne se confondent pas
    lune      = {ton = Color(196, 206, 255),   vent = Color(240, 244, 255),     lampe = Color(176, 190, 255)},
    maree     = {ton = Color(18, 204, 236),    vent = Color(170, 240, 255),     lampe = Color(14, 190, 230)},
    abysse    = {ton = Color(168, 32, 255),    vent = Color(220, 170, 255),     lampe = Color(150, 24, 255)},
    vermillon = {ton = Color(255, 84, 20),     vent = Color(255, 196, 150),     lampe = Color(255, 70, 12)},
    os        = {ton = Color(236, 222, 190),   vent = Color(250, 244, 228),     lampe = Color(230, 210, 170)},
    fauve     = {ton = Color(214, 130, 40),    vent = Color(245, 210, 160),     lampe = Color(210, 118, 30)},
}

--- Le style de ceux qui n'ont pas de style de clan (autres clans, sans-clan).
A.NEUTRE = "violet"

-- Cles en minuscules : le clan tel qu'il est ecrit en base, passe par string.lower et string.Trim.
A.PAR_CLAN = {
    uchiha = "cendre",      -- le feu du clan, des braises qui montent
    senju = "aurore",       -- la vie, le bois
    jugo = "aurore",        -- la nature qui se rend au corps
    hyuga = "lune",         -- chakra blanc du Byakugan
    kami = "lune",          -- le papier, l'ange
    hozuki = "maree",       -- l'eau, la meme teinte que sa vision de genjutsu
    hoshigaki = "orage",    -- l'enorme reserve d'un requin, la tempete en mer
    karatachi = "bleu",     -- Kiri, l'eau profonde
    suiko = "bleu",
    chinoike = "rouge",     -- le sang
    kibutsuji = "rouge",
    mugen = "abysse",       -- le pourpre de sa vision de genjutsu
    uzumaki = "vermillon",  -- vitalite, le rouge-orange du clan
    sabaku = "or",          -- le sable ; l'aura du Kazekage
    aburame = "or",         -- l'ambre des insectes, comme sa vision de genjutsu
    yamanaka = "sakura",    -- les fleurs du clan
    shinobu = "sakura",
    kaguya = "os",          -- l'os
    inuzuka = "fauve",      -- la bete
}

function A.StyleDe(clan)
    if not isstring(clan) then return A.NEUTRE end
    return A.PAR_CLAN[string.lower(string.Trim(clan))] or A.NEUTRE
end

--- Palette d'un joueur, d'apres le style que le serveur lui a pose.
function A.Palette(ply)
    return A.PALETTES[ply:GetNW2String("ArkAuraRP_Couleur", A.NEUTRE)] or A.PALETTES[A.NEUTRE]
end

--- L'aura de ce joueur est-elle allumee (fondu de sortie exclu) ?
function A.Active(ply)
    if not IsValid(ply) then return false end
    if ply:GetNW2Float("ArkAuraRP_T0", 0) <= 0 then return false end
    return CurTime() < ply:GetNW2Float("ArkAuraRP_Fin", 0)
end

--- Une aura (ou son fondu de sortie) est-elle a dessiner quelque part ? Lu par le client a chaque image : rien ne
--- tourne tant que personne ne l'a allumee.
function A.AuMoinsUne()
    return GetGlobal2Int("ArkAuraRP_N", 0) > 0
end

