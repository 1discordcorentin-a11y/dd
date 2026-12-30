-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/piece/sh_piece.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────
-- LA PIECE D'AVARICE (kenjutsu/piece, 27/11/2026) : une piece d'or frappee au buste de son proprietaire (bandeau de
-- Konoha en biais sur l'oeil, larme sous l'autre), « 1 » et AVARICE au revers. Arme d'un RP de monnaie : elle ne
-- frappe pas.
--   clic gauche   pile ou face : la piece part du pouce, tourne en l'air, retombe a plat dans la paume, le resultat
--                 dessus ; il s'annonce aux joueurs proches (/me du lanceur, ARK_RP_Me)
--   clic droit    on lance une piece a qui l'on vise (il l'attrape au vol) ou au sol, ou elle rebondit et tinte ;
--                 n'importe qui la ramasse avec E. Purement RP : aucune monnaie du jeu ne bouge.
--                 Quand un slot de technique est selectionne, le clic droit le lance (convention des armes).
-- Modele : piece_lab (piece vierge CC-BY 4.0 de plaggy, Sketchfab « CC0 - Gold Coin Blank », regravee). Sons : HL2
-- (physics/metal) et l'article 1 (ark_hdv). Tous les nombres sont au panel (onglet sword_ark_swep_piece_avarice).
ARK_PIECE = ARK_PIECE or {}
local P = ARK_PIECE

P.CLASSE = "ark_swep_piece_avarice"
P.OBJET = "piece_avarice"
P.ENTITE = "ark_piece_avarice"
P.MODELE = "models/slayn/arkaia/arkaia_piece_avarice/arkaia_piece_avarice.mdl"

P.FACE, P.PILE = 1, 2

P.SONS = {
    pichenette = "physics/metal/weapon_impact_soft3.wav",          -- HL2, joue aigu : le pouce fait sonner la piece
    rattrape = "physics/metal/weapon_impact_soft2.wav",            -- HL2, joue sourd : elle tombe dans la paume
    rebond = { "physics/metal/weapon_impact_soft1.wav",            -- HL2, joues aigus : rebonds au sol
               "physics/metal/weapon_impact_soft2.wav",
               "physics/metal/weapon_impact_soft3.wav" },
    bourse = "ark_hdv/ark_hdv_coins.wav",                          -- article 1 : des pieces qui s'entrechoquent
    vent = "weapons/iceaxe/iceaxe_swing1.wav",                     -- HL2 : le jet
}

P.DEFAUT = {
    lancer_leve = 0.3,        -- s : la main monte devant la poitrine avant la pichenette
    lancer_duree = 1.05,      -- s : vol de la piece, du pouce a la paume
    lancer_hauteur = 28,      -- u : hauteur du sommet au-dessus de la main
    lancer_tours = 6,         -- tours complets en l'air (un « pile » y ajoute un demi-tour)
    lancer_montre = 1.8,      -- s : la piece reste a plat dans la paume, le resultat dessus
    lancer_delai = 3.4,       -- s entre deux lancers
    jete_lacher = 0.5,        -- s : instant ou la piece quitte la main dans le geste du jet (lancer par-dessus l'epaule a 1,6x)
    jete_vitesse = 520,        -- u/s : vitesse moyenne d'un jet (le temps de vol en decoule)
    jete_portee = 650,         -- u : portee de visee d'un jet
    jete_delai = 1.2,          -- s entre deux jets
    jete_max = 6,              -- pieces au sol par lanceur au plus (la plus ancienne s'en va)
    jete_duree = 90,           -- s : une piece au sol disparait au bout de ce temps
    attrape_rayon = 26,       -- u : la cible attrape la piece qui passe a cette distance de son torse
    ramasser_portee = 100,    -- u : distance des yeux a la piece pour la ramasser (E)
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

function P.EnMain(ply)
    if not IsValid(ply) then return nil end
    local w = ply:GetActiveWeapon()
    if IsValid(w) and w:GetClass() == P.CLASSE then return w end
    return nil
end

-- duree d'un lancer, du bras qui monte a la piece rendue aux doigts
function P.DureeLancer()
    return P.Num("lancer_leve") + P.Num("lancer_duree") + P.Num("lancer_montre")
end

-- un lancer en cours (on ne relance pas et on ne jette pas pendant)
function P.Occupee(w)
    if not IsValid(w) or not w.GetLancerT then return false end
    local t = w:GetLancerT()
    return t > 0 and CurTime() < t + P.DureeLancer()
end

-- LA POSTURE DU PORTEUR : l'attente STABLE idle_all_01 (bras le long du corps, config `anims`), toujours. Le bras leve
-- du lancer (cl_piece) s'y ajoute ; sur l'attente de repos (29 s de gestes) le meme ajout ne donnerait pas deux fois le
-- meme bras, et basculer de l'une a l'autre au clic arrive 0,5 a 0,75 s en retard (fondu du moteur d'animation, mesure
-- au banc) : la main partait de chant au debut du lancer.

-- LE VOL : u de 0 (pouce) a 1 (paume). Rend la hauteur au-dessus de la main, l'angle de culbute (degres, autour de
-- l'axe droite-gauche du lanceur) et le lacet ajoute (degres). Un « pile » finit la culbute d'un demi-tour ET le lacet
-- d'un demi-tour : la piece retombe le revers dessus avec le « 1 » a l'endroit pour celui qui la tient.
function P.Vol(u, res)
    local H = P.Num("lancer_hauteur")
    local h = 4 * H * u * (1 - u)
    local tours = math.max(1, math.floor(P.Num("lancer_tours")))
    local pile = res == P.PILE
    return h, u * (360 * tours + (pile and 180 or 0)), pile and u * 180 or 0
end

