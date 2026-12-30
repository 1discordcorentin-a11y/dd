-- oink.industries
-- lua source: addons/ark_personnage/lua/ark_personnage/cl_perso_menu.lua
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

-- Menu Personnage — les cinq arbres de techniques, sur F5.
--
-- L'INVENTAIRE RESTE SUR F4. Les deux ecrans etaient le meme : la fenetre de
-- l'inventaire hebergeait les cinq arbres, dessines par cinq addons qui
-- ecrivaient dans son `Content`. Celui-ci est autonome — il n'emprunte rien a
-- ArkInventory, et l'ancien continue de tourner tant qu'il n'est pas retire.
--
-- LA GEOMETRIE VIENT DE LA MAQUETTE, telle quelle : repere 1920x1080, valeurs
-- lues dans les commentaires Figma. Les PNG sont en x2 et se dessinent a leur
-- taille logique. Rien ici n'est invente, sauf les GRILLES — voir Grille().
--
-- CE QUI N'EST PAS DE LA MAQUETTE
-- ===============================
--  · Les grilles sont GENEREES depuis le nombre reel de techniques. La maquette
--    en pose 9 / 5 / 5 ; la realite va de 1 (clan Nara) a 12 (taijutsu). Les
--    fonds ne portent aucun emplacement, ils sont tous dessines par-dessus :
--    on peut donc en mettre autant qu'il en faut. Quand le compte tombe juste,
--    on reprend les positions exactes de la maquette.
--  · Les boutons de defilement clan/KG de la maquette ont saute : ce sont des
--    outils de demonstration, le vrai clan et le vrai KG viennent du personnage.
if not CLIENT then return end

ARK_PERSO = ARK_PERSO or {}
local ETAT = ARK_PERSO.Etat

local DESIGN_W, DESIGN_H = 1920, 1080

-- ---------- Materiaux (cache inconditionnel, y compris les echecs) ----------
local matCache = {}
local function M(name)
    local m = matCache[name]
    if m == nil then
        m = Material("ark_personnage/" .. name .. ".png", "smooth noclamp")
        matCache[name] = m
    end
    return m
end

-- LE VOLUME, SON PAR SON.
--
-- surface.PlaySound joue a plein et ne se regle pas. Le survol, qui part a
-- chaque case traversee, ecrasait donc tout le reste — clics compris. On passe
-- les sons a doser par EmitSound sur le joueur local, avec un niveau sonore de
-- ZERO : pas d'attenuation par la distance, donc un vrai son d'interface.
--
-- Ceux qui restent a plein gardent surface.PlaySound : c'est le chemin le plus
-- court, et un volume de 1 n'a rien a regler.
local VOLUME = {
    ["ark_perso_hover_button.wav"] = 0.3,   -- traverse en continu : le plus discret
    ["ark_perso_tab_switch_f4.wav"] = 0.7,
    ["ark_perso_page_switch.wav"] = 0.7,
}
local function snd(name)
    local v = VOLUME[name]
    if not v then
        surface.PlaySound("ark_perso/" .. name)
        return
    end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    lp:EmitSound("ark_perso/" .. name, 0, 100, v, CHAN_STATIC)
end

-- L'ICONE DE LA TECHNIQUE.
--
-- La maquette n'en dessine aucune : elle pose le cadre, puis le losange de
-- niveau, et rien entre les deux. Les 204 techniques ont pourtant toutes un
-- champ `icon` en config, sous la forme d'un chemin SANS extension — les anciens
-- menus y ajoutent « .png ». On fait pareil.
--
-- ET ON NE DESSINE JAMAIS UN MATERIAU D'ERREUR. Une icone absente rendrait un
-- damier rose au milieu du cadre ; mieux vaut un cadre nu. Les fichiers vivent
-- dans le contenu workshop, donc leur presence ne se verifie qu'en jeu.
local iconCache = {}
local function Icone(chemin)
    if not chemin or chemin == "" then return nil end
    local m = iconCache[chemin]
    if m == nil then
        -- Les VTF fournissent leurs propres resolutions et reglages de filtrage.
        m = Material(ARK_JutsuIconPath(chemin))
        iconCache[chemin] = m
    end
    if m:IsError() then return nil end
    return m
end

-- Les plaques sont PLEINES (alpha 255 au coeur, mesure faite sur les quatre
-- PNG) : l'icone se pose dessus, centree dans le corps de la plaque, au-dessus
-- du losange de niveau qui occupe le bas.
-- LES TAILLES D'ICONE VIENNENT DE LA MAQUETTE, PAS D'UN CALCUL.
--
-- Elles sont donnees par cercle de slot, et le cercle n'est pas la plaque : la
-- plaque porte en plus le losange de niveau sous le rond. D'ou deux series de
-- nombres qui se ressemblent sans etre les memes.
--
--   arbre            cercle     icone     plaque (RYTHME.w)
--   nature           112,09     107       117
--   art de combat    159,32     153       117   <-- voir plus bas
--   classe           153,44     150       159
--   clan / kekkei    130,52     125       136
--
-- IL N'Y A PAS DE PLAFOND GEOMETRIQUE ICI. On pourrait croire qu'un carre pose
-- dans un rond ne peut pas depasser diametre / racine(2), sinon ses coins
-- sortent de l'anneau. Ca ne vaut que pour un dessin carre : les icones sont
-- des dessins RONDS dans un canevas carre, leurs coins sont transparents. Une
-- icone a 95 % du cercle remplit donc le rond sans rien faire deborder.
--
-- L'ART DE COMBAT EST UNE ANOMALIE ASSUMEE. La maquette lui donne un cercle de
-- 159,32, mais il n'existe que quatre plaques et il reutilise celle de nature,
-- dessinee a 117 de large. On applique donc son RAPPORT (153 / 159,32) a la
-- plaque qu'il a reellement. Lui rendre sa vraie taille demanderait de refaire
-- l'espacement de sa grille, ce qui est un autre chantier.
local ICONE_DEFAUT = { cy = 0.42, part = 125 / 136 }

-- ---------- Geometrie (commentaires Figma) ----------
local TABS = {
    { key = "nature", mat = "ark_perso_nature", x = 393,     w = 129, h = 31 },
    { key = "kg",     mat = "ark_perso_kg",     x = 628.75,  w = 212, h = 27 },
    { key = "clan",   mat = "ark_perso_clan",   x = 947.5,   w = 87,  h = 27 },
    { key = "classe", mat = "ark_perso_classe", x = 1141.25, w = 125, h = 27 },
    { key = "art",    mat = "ark_perso_art",    x = 1373,    w = 236, h = 31 },
}
local TAB_Y, TAB_H = 91, 31
local CLOSE = { x = 1850.25, y = 36, w = 21, h = 21 }
local BACK  = { x = 1842.3,  y = 36, w = 29, h = 21 }
local HINT  = { x = 753, y = 1028 }

local CARD_XS   = { 138.39, 471.17, 803.94, 1136.72, 1469.49 }
local NATURES   = { "katon", "raiton", "futon", "suiton", "doton" }
-- QUATRE CLASSES. « maitre_chakra » etait la cinquieme, sans illustration
-- propre : les trois tables d'assets plus bas la faisaient pointer sur celles de
-- « combattant », et l'ecran de choix affichait donc DEUX bannieres Combattant
-- identiques. La classe est retiree du jeu ; elle sort d'abord d'ici.
local CLASSES   = { "eclaireur", "medecin", "combattant", "defenseur" }
local COMBATS   = { "taijutsu", "kenjutsu" }
local COMBAT_CARD  = { { x = 154.21, y = 168.5 }, { x = 936.6, y = 168.5 } }
local COMBAT_LIGHT = { { x = -35.17, y = 50.5, w = 1103, h = 1080 },
                       { x = 715.1,  y = 76.9, w = 1118, h = 1051 } }
local COMBAT_W, COMBAT_H = 724, 844

-- TROIS ARTS (12/12/2026) : le Bukijutsu (addon ark_bukijutsu) s'ajoute aux deux de la maquette.
-- Les cartes passent aux trois quarts (543 x 633), avec l'ecart de la maquette a la meme echelle, a la
-- hauteur du centre d'origine mais centrees sur l'ECRAN : la paire d'origine est centree a x = 907, ce
-- qui laissait 49 px a gauche et 155 a droite une fois a trois. Chaque halo garde sa place par rapport
-- a sa carte (releve sur la maquette) ; celui du Bukijutsu reprend la geometrie du Kenjutsu. Sans
-- l'addon : la maquette a deux, inchangee.
local COMBATS3, COMBAT_CARD3, COMBAT_LIGHT3 = { "taijutsu", "kenjutsu", "bukijutsu" }, {}, {}
local COMBAT_W3, COMBAT_H3 = 543, 633
do
    local k = COMBAT_W3 / COMBAT_W
    local ecart = (COMBAT_CARD[2].x - COMBAT_CARD[1].x - COMBAT_W) * k
    local cx = DESIGN_W / 2
    local cy = COMBAT_CARD[1].y + COMBAT_H / 2
    local x0 = cx - (3 * COMBAT_W3 + 2 * ecart) / 2
    local y0 = cy - COMBAT_H3 / 2
    local halo = { 1, 2, 2 }
    for i = 1, 3 do
        local x = x0 + (i - 1) * (COMBAT_W3 + ecart)
        local c, l = COMBAT_CARD[halo[i]], COMBAT_LIGHT[halo[i]]
        COMBAT_CARD3[i] = { x = x, y = y0 }
        COMBAT_LIGHT3[i] = { x = x + (l.x - c.x) * k, y = y0 + (l.y - c.y) * k, w = l.w * k, h = l.h * k }
    end
end
-- BUKIJUTSU_TREE est lu a l'appel : l'addon peut se charger apres ce fichier.
local function ArtsCombat()
    if BUKIJUTSU_TREE then return COMBATS3, COMBAT_CARD3, COMBAT_LIGHT3, COMBAT_W3, COMBAT_H3 end
    return COMBATS, COMBAT_CARD, COMBAT_LIGHT, COMBAT_W, COMBAT_H
end
local LIGHTS5 = {
    { x = -51.11,  w = 692 }, { x = 230.17, w = 795 }, { x = 562.44, w = 796 },
    { x = 895.72,  w = 795 }, { x = 1280.49, w = 691 },
}

-- LES CLASSES ONT LEURS PROPRES COLONNES DEPUIS QU'ELLES SONT QUATRE.
--
-- CARD_XS porte les cinq positions de la maquette ; s'en servir a quatre pose
-- les cartes sur les quatre premieres et laisse un vide de 332 px a droite.
-- On garde la largeur (313) et le pas (332.775) de la maquette, et on recentre :
-- 304.34 de marge de chaque cote.
--
-- Les halos sont centres sur leur carte — c'est verifiable sur les cinq de
-- LIGHTS5, dont chaque centre tombe pile sur celui de sa colonne. Les deux
-- extremes y sont rognees a 691/692 parce qu'elles debordaient de l'ecran ; a
-- quatre colonnes tout tient, donc la largeur interieure vaut pour les quatre.
local CLASSE_XS     = { 304.34, 637.11, 969.89, 1302.66 }
local CLASSE_LIGHTS = {
    { x = 63.34, w = 795 }, { x = 396.11, w = 795 },
    { x = 728.89, w = 795 }, { x = 1061.66, w = 795 },
}

-- Les positions EXACTES de la maquette, reprises quand le compte tombe juste.
local MAQUETTE = {
    nature = { { x = 328.57,  y = 439.89 }, { x = 567.63,  y = 439.89 }, { x = 806.73,  y = 439.89 },
               { x = 1045.82, y = 439.89 }, { x = 1284.9,  y = 439.89 },
               { x = 444.61,  y = 578.96 }, { x = 683.71,  y = 578.96 }, { x = 922.79,  y = 578.96 },
               { x = 1161.89, y = 578.96 } },
    classe = { { x = 74.67,  y = 432.46 }, { x = 74.67,  y = 672.6 },
               { x = 743.6,  y = 432.46 }, { x = 743.6,  y = 672.6 },
               { x = 952.78, y = 545.37 } },
    clan   = { { x = 361.79, y = 533.77 }, { x = 556.49, y = 533.77 }, { x = 751.2, y = 533.77 },
               { x = 945.91, y = 533.77 }, { x = 1140.61, y = 533.77 } },
    kg     = { { x = 600.42,  y = 458.77 }, { x = 600.42,  y = 727.29 },
               { x = 1183.43, y = 457.77 }, { x = 1183.43, y = 727.29 },
               { x = 895.0,   y = 269.25 } },
}

-- Le rythme de chaque onglet, releve sur la maquette : taille du slot, pas
-- horizontal, hauteur de rangee, centre, et premiere ordonnee.
local RYTHME = {
    nature   = { ic = 107 / 117,     icy = 0.42, w = 117, h = 132, pas = 239.07, rang = 139.07, cx = 865.2, y = 439.89, parRangee = 5, slot = "ark_perso_slot_spell",       badge = { 56.93, 114.45 } },
    combat   = { ic = 153 / 159.32,  icy = 0.42, w = 117, h = 132, pas = 239.07, rang = 139.07, cx = 865.2, y = 439.89, parRangee = 5, slot = "ark_perso_slot_spell",       badge = { 56.93, 114.45 } },
    classe   = { ic = 150 / 159,     icy = 0.45, w = 159, h = 174, pas = 289.0,  rang = 240.14, cx = 785.0, y = 432.46, parRangee = 5, slot = "ark_perso_classe_spellslot", badge = { 77.4,  150.9  } },
    clan     = { ic = 125 / 136,     icy = 0.42, w = 136, h = 156, pas = 194.71, rang = 200.0,  cx = 819.2, y = 533.77, parRangee = 5, slot = "ark_perso_clan_slot_clan",   badge = { 66.2,  135.3  } },
    kg       = { ic = 125 / 136,     icy = 0.42, w = 136, h = 156, pas = 194.71, rang = 200.0,  cx = 819.2, y = 533.77, parRangee = 5, slot = "ark_perso_kg_slot_kg",       badge = { 66.2,  135.3  } },
}
-- L'arbre d'un HERITAGE (ark_heritages) s'affiche dans l'onglet Clan, avec ses
-- plaques et son rythme : un porteur d'heritage n'a pas de clan, l'onglet est a lui.
RYTHME.heritage = RYTHME.clan

-- Ou chaque onglet retombe apres un reset ou un changement. Clan n'y figure
-- pas : son arbre ne disparait pas, le clan reste.
local RETOUR = {
    nature = "natureSelect", combat = "combatSelect",
    classe = "classeSelect", kg = "kgDetail",
}

local POINTS = { x = 76, y = 259, w = 219 }
local BTN1 = { x = 21,  y = 1004.96, w = 219, h = 60 }
local BTN2 = { x = 254, y = 1004.96, w = 219, h = 60 }

local POPUP = {
    w = 403, h = 183,
    titleX = 22, titleY = 34.5,
    descX = 6.28, descY = 78.9, descW = 257.5,
    trackX = 259.3, trackY = 31.2, trackW = 123.5, trackH = 32.25,
    pipY = 31.15, pipW = 28.27, pipH = 30.02,
    pipXs = { 243.98, 272.28, 300.59, 328.9, 357.2 },
    btnX = 262.1, btnY = 99.5, btnW = 120.4, btnH = 42.24,
    -- LA BULLE GRANDIT AVEC SA DESCRIPTION (12/12/2026). Le dessin tient 4 lignes ;
    -- au-dela, le texte sortait sous le cadre (Dragon de feu, Cage de foudre). Chaque
    -- ligne en plus allonge la bande du milieu du dessin (bords seuls, de v 0,35 a 0,65),
    -- le haut et le bas gardent leur trait. La bulle remonte si elle sortirait de l'ecran.
    lignesDessin = 4, interligne = 20.8,
    bandeHaut = 0.35, bandeBas = 0.65,
    bas = 1070,
}
local CONFIRM = {
    x = 681, y = 473, w = 489, h = 164,
    msgX = 70.7, msgY = 20.8, msgW = 354.7,
    btnY = 93.9, btnW = 116.9, btnH = 38.3, refuseX = 91.1, confirmX = 279.3,
}

-- ---------- Fonds ----------
--
-- LE DEPOT ECRIT « Uchiha », LA MAQUETTE « uchiha ». On passe donc toujours par
-- Minuscule() : sans ca, BG.clan[ARK_CLANS_key] rend nil.
--
-- ET UN CLAN SANS DESSIN GARDE UN FOND. Neuf clans jouables n'en ont pas
-- (Shikamatsu, Inuzuka, Sabaku, Kusamaru, Kibutsuji, Salamandre, Shinobu, Jugo,
-- Nara), plus l'etat « aucun clan ». Ils prennent le fond de repli plutot que de
-- laisser un ecran noir.
local BG = {
    natureSelect = "ark_perso_inventaire",
    combatSelect = "ark_perso_art_artdecombat_background",
    nature = { katon = "ark_perso_katon_back", raiton = "ark_perso_nature_raiton_back",
               futon = "ark_perso_futon_back", suiton = "ark_perso_suitonbackground",
               doton = "ark_perso_dotonback" },
    combat = { taijutsu = "ark_perso_art_taiback", kenjutsu = "ark_perso_art_kenback",
               bukijutsu = "ark_perso_art_bukiback" },
    classe = { eclaireur = "ark_perso_classe_back_eclaireurback",
               medecin = "ark_perso_classe_back_medecinback",
               combattant = "ark_perso_classe_back_combattantback",
               defenseur = "ark_perso_classe_back_cuirasseback",
               -- Retiree de l'ecran de choix, pas encore de toutes les fiches :
               -- tant que la commande de remboursement n'est pas passee, un
               -- porteur ouvre encore son arbre par classeDetail, qui lit CETTE
               -- table. Sans l'entree il tomberait sur le fond de l'eclaireur.
               maitre_chakra = "ark_perso_classe_back_combattantback" },
    clan = { uchiha = "ark_perso_clan_uchiha", uzumaki = "ark_perso_clan_uzumaki",
             senju = "ark_perso_clan_senju", hyuga = "ark_perso_clan_hyuga",
             fuma = "ark_perso_clan_fuma", chinoike = "ark_perso_clan_chinoike",
             hoshigaki = "ark_perso_clan_hoshigaki", hozuki = "ark_perso_clan_hozuki",
             kaguya = "ark_perso_clan_kaguya", mugen = "ark_perso_clan_mugen",
             yamanaka = "ark_perso_clan_yamanaka", karatachi = "ark_perso_clan_karatachi",
             aburame = "ark_perso_clan_aburame", kami = "ark_perso_clan_kami",
             -- clan Suiko : seulement une fois le clan ouvert (ARK_SUIKO.MODE 2 declare ARK_CLANS["Suiko"])
             suiko = "ark_perso_clan_suiko" },
    kg = { bakuton = "ark_perso_kg_bakuton", inkuton = "ark_perso_kg_inkuton",
           deiton = "ark_perso_kg_deiton", hyoton = "ark_perso_kg_hyoton",
           jikuton = "ark_perso_kg_jikuton", komyoton = "ark_perso_kg_komyoton",
           kuton = "ark_perso_kg_kuton", meiton = "ark_perso_kg_meiton",
           mokuton = "ark_perso_kg_mokuton", ranton = "ark_perso_kg_ranton",
           sakin = "ark_perso_kg_sakin", shakuton = "ark_perso_kg_shakuton",
           shoton = "ark_perso_kg_shoton", taiton = "ark_perso_kg_taiton",
           yoton = "ark_perso_kg_yoton", sokuton = "ark_perso_kg_sokuton" },
}
local BG_REPLI_CLAN = "ark_perso_clan_senju"
local BG_REPLI_KG   = "ark_perso_kg_hyoton"
-- Fond de l'arbre d'un heritage (05/11/2026 : fonds dedies des ermites). Ils portent deja
-- le nom de l'heritage : le titre ecrit par-dessus ne sert qu'au fond de repli.
local BG_HERITAGE = {
    ermite_limace  = "ark_perso_heritage_ermite_limace",
    ermite_crapaud = "ark_perso_heritage_ermite_crapaud",
    ermite_serpent = "ark_perso_heritage_ermite_serpent",
    ermite_singe   = "ark_perso_heritage_ermite_singe",
}

-- L'ONGLET CLAN D'UN PORTEUR D'HERITAGE PORTE SON NOM (05/11/2026, Slayn) : « ERMITE » pour
-- un ermite, « HERITAGE » pour les autres (Hiraishin). Etiquettes taillees comme « CLAN »
-- (meme icone, police JANSINA, meme hauteur) ; largeur de l'image, centree sur l'ancienne.
local ETIQ_ERMITE   = { mat = "ark_perso_ermite",   w = 117 }
local ETIQ_HERITAGE = { mat = "ark_perso_heritage", w = 144.25 }
local function EtiquetteOnglet(t)
    if t.key == "clan" and not ETAT.SousArbre("clan") then
        local h = ETAT.SousArbre("heritage")
        if h then
            local e = (string.sub(string.lower(h), 1, 7) == "ermite_") and ETIQ_ERMITE or ETIQ_HERITAGE
            return e.mat, t.x + (t.w - e.w) / 2, e.w
        end
    end
    return t.mat, t.x, t.w
end

local CARD_MATS = {
    nature = { katon = "ark_perso_katon", raiton = "ark_perso_raiton", futon = "ark_perso_futon",
               suiton = "ark_perso_suiton", doton = "ark_perso_doton" },
    natureLight = { katon = "ark_perso_light_light_katon", raiton = "ark_perso_light_light_raiton",
                    futon = "ark_perso_light_light_futon", suiton = "ark_perso_light_light_suiton",
                    doton = "ark_perso_light_light_doton" },
    combat = { taijutsu = "ark_perso_art_taijutsu_card", kenjutsu = "ark_perso_art_kenjutsu_card",
               bukijutsu = "ark_perso_art_bukijutsu_card" },
    combatLight = { taijutsu = "ark_perso_art_light_taijutsu", kenjutsu = "ark_perso_art_light_kenjutsu",
                    bukijutsu = "ark_perso_art_light_bukijutsu" },
    classe = { eclaireur = "ark_perso_classe_eclaireur", medecin = "ark_perso_classe_medecin",
               combattant = "ark_perso_classe_combattant", defenseur = "ark_perso_classe_cuirase",
               maitre_chakra = "ark_perso_classe_combattant" },  -- voir BG.classe
    classeLight = { eclaireur = "ark_perso_classe_light_light_eclaireur",
                    medecin = "ark_perso_classe_light_light_medecin",
                    combattant = "ark_perso_classe_light_light_combattant",
                    defenseur = "ark_perso_classe_light_light_cuirasse",
                    maitre_chakra = "ark_perso_classe_light_light_combattant" },
}

local function Minuscule(s) return string.lower(tostring(s or "")) end

-- ---------- Etat runtime ----------
local frame, music
local k, ox, oy = 1, 0, 0
local ui

local function L(v) return v * k end
local function X(v) return ox + v * k end
local function Y(v) return oy + v * k end

local function drawImg(name, x, y, w, h, col)
    surface.SetMaterial(M(name))
    surface.SetDrawColor(col or color_white)
    surface.DrawTexturedRect(X(x), Y(y), L(w), L(h))
end

-- Dessin etire en hauteur par sa bande du milieu (v de vHaut a vBas) : le haut
-- et le bas gardent leur taille d'origine `h`, la bande prend `plus` en plus.
local function drawImgEtire(name, x, y, w, h, plus, vHaut, vBas)
    if plus <= 0 then return drawImg(name, x, y, w, h) end
    surface.SetMaterial(M(name))
    surface.SetDrawColor(color_white)
    -- Bords arrondis a l'entier une seule fois : trois bandes posees par leurs
    -- propres arrondis laisseraient un trait vide entre elles.
    local hHaut, hMilieu = h * vHaut, h * (vBas - vHaut) + plus
    local x0, x1 = math.floor(X(x)), math.floor(X(x + w))
    local y0, y1 = math.floor(Y(y)), math.floor(Y(y + hHaut))
    local y2, y3 = math.floor(Y(y + hHaut + hMilieu)), math.floor(Y(y + h + plus))
    surface.DrawTexturedRectUV(x0, y0, x1 - x0, y1 - y0, 0, 0, 1, vHaut)
    surface.DrawTexturedRectUV(x0, y1, x1 - x0, y2 - y1, 0, vHaut, 1, vBas)
    surface.DrawTexturedRectUV(x0, y2, x1 - x0, y3 - y2, 0, vBas, 1, 1)
end

-- UNE SEULE MATRICE DE TRAVAIL, ET DEUX VECTEURS.
--
-- Cette fonction allouait une Matrix, trois Vector et un Angle A CHAQUE APPEL,
-- trois fois par image quand la bulle est ouverte. OPTIMISATION.md interdit
-- d'allouer sur un chemin de rendu : on hoiste, et on remet la matrice a
-- l'identite avant chaque usage (Scale et Rotate MULTIPLIENT, ils ne posent pas).
--
-- Reutiliser une seule matrice est sur ici parce que chaque push est depile
-- avant le suivant : il n'y a jamais deux transformations vivantes en meme temps.
local mtxRot = Matrix()
local vecA, vecB = Vector(0, 0, 0), Vector(0, 0, 0)
local angRot = Angle(0, 0, 0)
local function pushRot(px, py, deg, echelle)
    mtxRot:Identity()
    vecA.x, vecA.y = px, py
    vecB.x, vecB.y = -px, -py
    angRot.y = deg
    mtxRot:Translate(vecA)
    mtxRot:Rotate(angRot)
    if echelle and echelle ~= 1 then
        vecA.x, vecA.y, vecA.z = echelle, echelle, 1
        mtxRot:Scale(vecA)
        vecA.x, vecA.y, vecA.z = px, py, 0
    end
    mtxRot:Translate(vecB)
    cam.PushModelMatrix(mtxRot, false)
end

-- LE TITRE TIENT DANS SA PLACE, QUOI QU'IL ARRIVE.
--
-- La bulle est un dessin de largeur fixe : le titre part a gauche, la jauge de
-- niveau occupe la droite a partir de 259. « TORNADE DE VENT » debordait donc
-- dans les losanges. Un nom de technique peut aller du simple au triple, on ne
-- peut pas choisir une taille et esperer.
--
-- On mesure, puis on retrecit — par la MATRICE, pas par une police de plus :
-- l'echelle est continue, alors qu'une famille de polices ferait des paliers
-- visibles d'une technique a l'autre. En dessous de 55 % le texte deviendrait
-- illisible, alors on coupe.
--
-- La mesure est faite UNE fois par ouverture de bulle et rangee dedans :
-- surface.GetTextSize sur une chaine constante, par image, est dans les
-- interdits d'OPTIMISATION.md.
local TITRE_ECHELLE_MIN = 0.55
local function TitreAjuste(p, texte, budget)
    if p.titre then return p.titre, p.titreEchelle end
    surface.SetFont("ArkPerso_PopupTitle")
    local largeur = select(1, surface.GetTextSize(texte))
    local e = 1
    if largeur > budget then e = math.max(TITRE_ECHELLE_MIN, budget / largeur) end
    if largeur * e > budget then
        -- Toujours trop long a l'echelle plancher : on coupe et on pose des
        -- points de suspension, la mesure se refaisant a chaque retrait.
        local coupe = texte
        while #coupe > 1 and select(1, surface.GetTextSize(coupe .. "...")) * e > budget do
            coupe = string.sub(coupe, 1, -2)
        end
        texte = coupe .. "..."
    end
    p.titre, p.titreEchelle = texte, e
    return texte, e
end

local function textSpaced(text, font, x, y, col, spacingEm, fontSize)
    surface.SetFont(font)
    local cx = x
    local sp = spacingEm * fontSize * k
    for _, code in utf8.codes(tostring(text)) do
        local ch = utf8.char(code)
        draw.SimpleText(ch, font, cx, y, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        cx = cx + select(1, surface.GetTextSize(ch)) + sp
    end
    return cx - x
end

local function textSpacedW(text, font, spacingEm, fontSize)
    surface.SetFont(font)
    local w, n = 0, 0
    local sp = spacingEm * fontSize * k
    for _, code in utf8.codes(tostring(text)) do
        w = w + select(1, surface.GetTextSize(utf8.char(code))) + sp
        n = n + 1
    end
    if n > 0 then w = w - sp end
    return w
end

-- « card_katon », « node_katon_boule_feu »... Ces chaines etaient reconstruites
-- a chaque image, pour chaque carte et chaque noeud dessine, uniquement pour
-- etre comparees au survol. On les memorise : elles ne changent jamais.
local idCarte, idNoeud, idOnglet = {}, {}, {}
setmetatable(idOnglet, { __index = function(t, k) local v = "tab_" .. k t[k] = v return v end })
setmetatable(idCarte, { __index = function(t, k) local v = "card_" .. k t[k] = v return v end })
setmetatable(idNoeud, { __index = function(t, k) local v = "node_" .. k t[k] = v return v end })

local function inZone(mx, my, z)
    return mx >= z.x and mx <= z.x + z.w and my >= z.y and my <= z.y + z.h
end

-- ---------- La grille ----------
--
-- Rangees centrees sur l'ancre de l'onglet, au pas de la maquette, la rangee
-- suivante decalee d'un DEMI-PAS. Ce decalage n'est pas une invention : la
-- grille nature de la maquette a cinq slots en haut et quatre en bas, decales
-- d'exactement 116 pour un pas de 239. On applique la meme regle a n'importe
-- quel effectif.
--
-- Quand le compte tombe sur celui de la maquette, on rend ses positions exactes
-- plutot que de les recalculer : c'est le cas de la nature (9), de la classe
-- (5), du clan et du KG (5).
local grilleCache = {}
local function Grille(vue, n)
    local ck = vue .. "\1" .. n
    local hit = grilleCache[ck]
    if hit then return hit end

    local r = RYTHME[vue]
    local exact = MAQUETTE[vue == "combat" and "nature" or vue]
    if exact and #exact == n then
        grilleCache[ck] = exact
        return exact
    end

    local out = {}
    local rangees = math.ceil(n / r.parRangee)
    local reste = n
    for ligne = 1, rangees do
        local combien = math.min(reste, r.parRangee)
        reste = reste - combien
        -- Une rangee de `combien` slots, centree : le premier part a gauche de
        -- la moitie de sa largeur totale.
        local largeur = (combien - 1) * r.pas
        local x0 = r.cx - largeur / 2 - r.w / 2
        if ligne % 2 == 0 then x0 = x0 + r.pas / 2 end
        for i = 1, combien do
            out[#out + 1] = { x = x0 + (i - 1) * r.pas, y = r.y + (ligne - 1) * r.rang }
        end
    end
    grilleCache[ck] = out
    return out
end

-- ---------- Ce que l'onglet regarde ----------
--
-- `vue` est l'onglet (nature/kg/clan/classe/combat), `sous` le sous-arbre porte
-- par le personnage. Pour l'art de combat, le sous-arbre EST la vue d'arbre :
-- taijutsu et kenjutsu sont deux arbres distincts.
local function ArbreDe(vueEcran)
    if vueEcran == "combat" then
        -- L'ART PORTE FAIT FOI, ui.artChoisi n'est qu'une intention.
        --
        -- L'intention passait avant : apres un clic, l'ecran montrait l'arbre
        -- demande meme si le serveur avait refuse, et rien ne l'en sortait.
        -- Elle ne sert plus qu'a couvrir l'aller-retour reseau, et elle PERIME
        -- (voir cl_perso_etat : tout etat client diffuse porte une echeance).
        local art = LocalPlayer():GetNWString("Ark_CombatArt", "")
        if art == "" and ui.artChoisi
           and (ui.artChoisiFin or 0) > CurTime() then
            art = ui.artChoisi
        end
        art = (art ~= "" and art) or "taijutsu"
        return art, nil
    end
    return vueEcran, ETAT.SousArbre(vueEcran)
end

local function OrdreDe(vueEcran)
    local vue, sous = ArbreDe(vueEcran)
    return ARK_ARBRES and ARK_ARBRES.Ordre(vue, sous) or nil, vue, sous
end

-- Le nom affiche d'un heritage (« Ermite Limace ») plutot que sa cle
-- (« ermite_limace ») : la confirmation de reset le cite. nil hors heritage.
local function NomHeritage(vueEcran)
    if vueEcran ~= "heritage" then return nil end
    local h = ETAT.SousArbre("heritage")
    local e = h and ARK_HERITAGES and ARK_HERITAGES[h]
    return e and e.name or nil
end

local function EntreeDe(vue, sous, cle)
    local es = ARK_ARBRES and ARK_ARBRES.Entrees(vue, sous)
    return es and es[cle] or nil
end

-- La description montree dans la bulle : celle du PROCHAIN niveau, parce que
-- c'est ce que le bouton propose d'acheter. Au maximum, celle du niveau atteint.
local function DescriptionDe(e, niveau)
    if not istable(e) then return "" end
    if e.description and not istable(e.levels) then return tostring(e.description) end
    local lv = istable(e.levels) and e.levels
    if not lv then return tostring(e.description or "") end
    local cible = math.min((tonumber(niveau) or 0) + 1, tonumber(e.max_level) or 1)
    local d = lv[cible] and lv[cible].description
    return tostring(d or (lv[1] and lv[1].description) or e.description or "")
end

-- ---------- Zones cliquables ----------
--
-- Reconstruites UNIQUEMENT quand la signature change : sinon une quarantaine de
-- fermetures seraient recreees par image (OPTIMISATION.md interdit d'allouer
-- sur ce chemin).
local zoneCache, zoneSig

local function zonesFor()
    local z = {}
    local function add(id, x, y, w, h, fn)
        z[#z + 1] = { id = id, x = X(x), y = Y(y), w = L(w), h = L(h), click = fn }
    end

    if ui.confirm then
        add("confirmRefuse", CONFIRM.x + CONFIRM.refuseX, CONFIRM.y + CONFIRM.btnY, CONFIRM.btnW, CONFIRM.btnH, function()
            snd("ark_perso_confirm_btn_click.wav") ui.confirm = nil
        end)
        add("confirmYes", CONFIRM.x + CONFIRM.confirmX, CONFIRM.y + CONFIRM.btnY, CONFIRM.btnW, CONFIRM.btnH, function()
            snd("ark_perso_confirm_btn_click.wav")
            local fn = ui.confirm.onYes
            ui.confirm = nil
            if fn then fn() end
        end)
        add("confirmBackdrop", -ox / k, -oy / k, ScrW() / k, ScrH() / k, function() end)
        return z
    end

    if ui.popup then
        local p = ui.popup
        add("upgrade", p.gx + POPUP.btnX, p.gy + POPUP.btnY, POPUP.btnW, POPUP.btnH, function()
            snd("ark_perso_skill_upgrade_click.wav")
            if ETAT.Ameliorer(p.vue, p.sous, p.cle) then
                snd("ark_perso_skill_upgrade_success.wav")
                -- La description montre le prochain niveau : elle se remesure.
                -- Le titre, lui, ne bouge pas — on garde sa mesure.
                p.lines, p.lineW = nil, nil
            end
        end)
        add("popupBody", p.gx, p.gy, POPUP.w, POPUP.h + (p.plus or 0), function() end)
    end

    local v = ui.view

    for _, t in ipairs(TABS) do
        local _, tx, tw = EtiquetteOnglet(t)
        add(idOnglet[t.key], tx, TAB_Y, tw, TAB_H, function()
            snd("ark_perso_tab_switch_f4.wav")
            ui.popup = nil
            ui.view = ARK_PERSO.VueParDefaut(t.key)
            ui.fadeT = CurTime()
        end)
    end

    local detail = (v == "natureDetail" or v == "combatDetail" or v == "classeDetail")
    if detail then
        add("back", BACK.x - 8, BACK.y - 11.5, 45, 44, function()
            snd("ark_perso_tab_switch_f4.wav")
            ui.popup = nil
            ui.view = (v == "natureDetail") and "natureSelect"
                or (v == "combatDetail") and "combatSelect" or "classeSelect"
            ui.fadeT = CurTime()
        end)
    else
        add("close", CLOSE.x - 11.5, CLOSE.y - 11.5, 44, 44, function() ARK_PERSO.Fermer() end)
    end

    -- Cartes de choix. Elles n'ENGAGENT rien : le choix reel passe par le
    -- serveur (nature, classe, art), on ne fait qu'ouvrir l'arbre correspondant.
    local function cartes(keys, xs, cardW, cardH, porte, vueDetail, poser, possedees)
        for i, key in ipairs(keys) do
            local cx = istable(xs[i]) and xs[i].x or xs[i]
            local cy = istable(xs[i]) and xs[i].y or 168.5
            -- UNE CHAINE VIDE VAUT « PAS ENCORE CHOISI ». La NWString de l'art
            -- de combat rend "" tant que rien n'est pris : le test d'egalite
            -- echouait sur les deux cartes, et plus rien n'etait cliquable.
            if porte == nil or porte == "" or porte == key
               or (possedees and possedees[key]) then
                add(idCarte[key], cx, cy, cardW, cardH, function()
                    snd(porte == key and "ark_perso_tab_switch_f4.wav" or "ark_perso_nature_select.wav")
                    -- LE POSEUR PEUT DIRE « NE NAVIGUE PAS ».
                    --
                    -- La navigation etait inconditionnelle et s'executait APRES
                    -- lui : ouvrir une confirmation depuis le poseur affichait
                    -- donc la fenetre par-dessus l'arbre de la nature qu'on
                    -- possede deja, au lieu de l'ecran de choix ou on vient de
                    -- cliquer. On demande a l'utilisateur de confirmer sur une
                    -- page qui n'a rien a voir avec sa question.
                    if poser and poser(key) then return end
                    ui.view = vueDetail
                    ui.fadeT = CurTime()
                end)
            end
        end
    end
    if v == "natureSelect" then
        local porte = Minuscule(ETAT.SousArbre("nature"))
        if porte == "" then porte = nil end
        -- UN JOUEUR A PLUSIEURS NATURES DOIT POUVOIR PASSER DE L'UNE A L'AUTRE.
        -- Le filtre ne gardait que celle affichee : un jonin Katon + Raiton ne
        -- pouvait jamais ouvrir son arbre Raiton, sa carte etait grisee et sans
        -- zone. Toutes les natures POSSEDEES sont cliquables.
        local mesNatures = {}
        for _, n in ipairs(istable(LocalPlayer().Ark_Natures) and LocalPlayer().Ark_Natures or {}) do
            mesNatures[string.lower(n)] = true
        end
        -- ET UNE NATURE DE PLUS QUAND LE GRADE L'AUTORISE.
        --
        -- Le filtre ne laissait cliquer que les natures POSSEDEES : un jonin a
        -- une nature ne pouvait pas en prendre une seconde, alors que son grade
        -- lui en ouvre deux. Des que le plafond n'est pas atteint, toutes les
        -- cartes redeviennent cliquables — et cessent d'etre grisees.
        --
        -- DEUX PIEGES LUA ONT FAIT ECHOUER LA PREMIERE VERSION DE CE BLOC, et
        -- ils meritent d'etre nommes parce qu'ils ne levent aucune erreur :
        --
        --  1. `cond and nil or x` vaut TOUJOURS x. Le `and nil` rend le cote
        --     gauche faux, donc le `or` l'emporte quoi qu'il arrive. Le filtre
        --     n'etait jamais leve. On ecrit donc un vrai `if`.
        --  2. `f and f()` est ajuste a UNE seule valeur : les retours suivants
        --     sont perdus. `local a, b, c = f and f()` ne remplit que `a`. On
        --     appelle donc la fonction dans un `if`, pas dans une expression.
        local combien, plafond
        if ARK_PERSO.ModeNature then
            local _
            _, _, combien, plafond = ARK_PERSO.ModeNature()
        end
        local peutEnPrendre = (tonumber(combien) or 0) < (tonumber(plafond) or 1)

        local filtre = porte
        if peutEnPrendre or not next(mesNatures) then filtre = nil end
        ui.natureFiltre = filtre
        -- LE DESSIN SUIT LE MEME FILTRE QUE LES ZONES. Sans ca, un jonin a une
        -- seule nature voyait ses quatre autres cartes grisees et sans survol,
        -- alors qu'elles etaient parfaitement cliquables : un bouton dont
        -- personne ne devine qu'il marche.
        ui.naturesPossedees = (filtre and next(mesNatures)) and mesNatures or nil

        cartes(NATURES, CARD_XS, 313, 820, filtre, "natureDetail", function(key)
            -- UNE NATURE QU'IL POSSEDE : on ouvre simplement son arbre.
            if mesNatures[key] then
                ETAT.natureAffichee = key
                return false
            end
            -- UNE AUTRE : on demande au serveur, et on ne prejuge PAS du
            -- resultat. natureAffichee ne se pose qu'a partir de ce que le
            -- joueur possede vraiment (voir Etat.SousArbre) : le tirage donne ce
            -- qu'il donne, l'ecran suivra.
            local mode = ARK_PERSO.ModeNature and ARK_PERSO.ModeNature() or "choix"
            ui.view = "natureSelect"
            ui.confirm = {
                msg = (mode == "tirage")
                    and "Ta première nature est TIRÉE AU SORT : tu ne la choisis pas. Lancer le tirage ?"
                    or ("Es-tu sûr de vouloir apprendre la nature " .. string.upper(key) .. " ? Ce choix est définitif."),
                onYes = function()
                    -- ON N'ATTEND QUE CE QUI EST REELLEMENT PARTI.
                    --
                    -- ChoisirNature sort sans emettre un octet quand les
                    -- natures ne sont pas encore synchronisees. La confirmation
                    -- « definitif » avait pourtant ete validee, et l'attente
                    -- restait posee : plus tard, l'ecran sautait tout seul sur
                    -- une page sans qu'on comprenne pourquoi.
                    local envoye = ARK_PERSO.ChoisirNature and ARK_PERSO.ChoisirNature(key)
                    if not envoye then return end
                    -- ON OUVRE LA PAGE DE CE QU'ON VIENT D'APPRENDRE, mais pas
                    -- tout de suite : le serveur n'a pas encore repondu, et sur
                    -- un TIRAGE il peut rendre un autre element. On note ce
                    -- qu'on attend, et Reconstruire ouvrira la bonne page des
                    -- que la nature apparaitra dans celles qu'on possede.
                    ui.natureAttendue = (envoye == "tirage") and true or key
                    -- Comme toute intention (voir cl_perso_etat), elle porte une
                    -- echeance : aucun refus serveur ne l'efface de lui-meme.
                    ui.natureAttendueFin = CurTime() + 8
                end,
            }
            snd("ark_perso_popup_alert.wav")
            -- On reste sur l'ecran de choix : la question s'y pose, elle doit
            -- s'y repondre.
            return true
        end, mesNatures)
    elseif v == "combatSelect" then
        local artPorte = ARK_PERSO.ArtCourant and ARK_PERSO.ArtCourant() or nil
        local arts, cartesArt, _, cw, ch = ArtsCombat()
        cartes(arts, cartesArt, cw, ch, artPorte, "combatDetail", function(key)
            -- L'ART QU'ON PORTE DEJA : on ouvre simplement son arbre.
            if artPorte == key then return false end
            -- L'AUTRE : c'est un engagement, et il se confirme. Meme forme que
            -- les natures, parce que c'est la meme irreversibilite -- il faut
            -- un jeton de reset pour en sortir.
            -- DEUX LIGNES AU PLUS : la modale (CONFIRM, msgW 354.7, ArkPerso_Confirm 24) pose ses boutons sous la
            -- 2e ligne ; l'ancienne phrase en faisait trois et la derniere passait sous les boutons. Mesure : 336 px
            -- au plus pour les trois arts.
            ui.view = "combatSelect"
            ui.confirm = {
                msg = "Suivre la voie du " .. string.upper(key)
                    .. ((#arts > 2) and " ? Choix définitif, les autres arts seront fermés."
                        or " ? Choix définitif, l'autre art sera fermé."),
                onYes = function()
                    if not (ARK_PERSO.ChoisirArt and ARK_PERSO.ChoisirArt(key)) then return end
                    -- On ouvre l'arbre demande sans attendre la NWString, mais
                    -- l'intention porte une echeance : un refus serveur ne
                    -- laisse pas l'ecran sur un art qu'on n'a pas.
                    ui.artChoisi    = key
                    ui.artChoisiFin = CurTime() + 8
                    ui.view  = "combatDetail"
                    ui.fadeT = CurTime()
                end,
            }
            snd("ark_perso_popup_alert.wav")
            -- La question se pose ici, elle doit s'y repondre.
            return true
        end)
    elseif v == "classeSelect" then
        local porte = ETAT.SousArbre("classe")
        cartes(CLASSES, CLASSE_XS, 313, 828, porte, "classeDetail", function(key)
            if key ~= porte and ARK_PERSO.ChoisirClasse then ARK_PERSO.ChoisirClasse(key) end
        end)
    end

    -- Les noeuds
    local ecran = (v == "natureDetail" and "nature") or (v == "combatDetail" and "combat")
        or (v == "classeDetail" and "classe") or (v == "clanDetail" and "clan")
        or (v == "kgDetail" and "kg") or (v == "heritageDetail" and "heritage")
    if ecran then
        local ordre, vue, sous = OrdreDe(ecran)
        if ordre then
            local r = RYTHME[ecran]
            local g = Grille(ecran, #ordre)
            for i, cle in ipairs(ordre) do
                local pos = g[i]
                if pos then
                    add(idNoeud[cle], pos.x, pos.y, r.w, r.h, function()
                        if ui.popup and ui.popup.cle == cle then
                            ui.popup = nil
                            snd("ark_perso_select_confirm.wav")
                            return
                        end
                        snd("ark_perso_popup_alert.wav")
                        ui.popup = { vue = vue, sous = sous, cle = cle,
                                     gx = pos.x + r.w * 0.7577, gy = pos.y + r.h * 0.5004 }
                    end)
                end
            end
        end
        -- LE BOUTON RESET NE VIT QUE SI L'ARBRE EXISTE.
        --
        -- Sans ca, un joueur sans clan ouvrait l'onglet Clan — ecran vide, fond
        -- de repli — et trouvait un « Reset points » parfaitement cliquable. Il
        -- payait 200 gemmes pour reinitialiser un arbre qu'il n'a pas.
        --
        -- Le Reroll de kekkei genkai, lui, reste offert meme sans KG : c'est
        -- justement ce qui sert a en obtenir un.
        local aUnArbre = OrdreDe(ecran) ~= nil
        -- UN HERITAGE SE TRANSMET (bouton de gauche) ET SES POINTS SE
        -- REINITIALISENT (bouton de droite, 18/11/2026). Transmettre fait perdre
        -- l'heritage ; le reset le laisse porte et ne rend que les points.
        if ecran == "heritage" and aUnArbre then
            add("btnTransmettre", BTN1.x, BTN1.y, BTN1.w, BTN1.h, function()
                snd("ark_perso_select_confirm.wav")
                ui.confirm = {
                    msg = "Rédiger le parchemin de transmission de ton héritage ? Celui qui le lira deviendra ton héritier : tu perdras l'héritage et ses techniques.",
                    onYes = function() if ARK_PERSO.RedigerHeritage then ARK_PERSO.RedigerHeritage() end end,
                }
                snd("ark_perso_popup_alert.wav")
            end)
        end
        if aUnArbre then
        add("btnReset", (ecran == "clan") and BTN1.x or BTN2.x, BTN2.y, BTN2.w, BTN2.h, function()
            snd("ark_perso_select_confirm.wav")
            -- UN SEUL DIALOGUE : la confirmation EST l'ecran de paiement, ou le
            -- joueur choisit ses gemmes, bleues ou jaunes (ARK_GEMS.Demander).
            ARK_GEMS.Demander{
                titre = "Réinitialisation",
                -- Le reset ne porte que sur l'arbre affiche : on le nomme,
                -- plutot que de laisser croire qu'on efface tout.
                texte = "Es-tu sûr de vouloir réinitialiser tes points de "
                    .. string.upper(NomHeritage(ecran) or ETAT.SousArbre(ecran)
                        or (ecran == "combat" and (ARK_PERSO.ArtCourant() or "combat"))
                        or ecran) .. " ?"
                    -- Le bouton voisin, lui, fait perdre l'heritage : on dit
                    -- que celui-ci le laisse.
                    .. ((ecran == "heritage") and " Tu gardes l'héritage." or ""),
                prix = ARK_GEMS.PRIX_RESET,
                onChoix = function(devise)
                    -- Le menu a pu se refermer derriere le dialogue.
                    if ui then
                        ui.popup = nil
                        ui.retour = RETOUR[ecran]
                    end
                    -- On passe l'arbre DEJA resolu par l'ecran : sur l'onglet
                    -- Art, le clic de carte pose ui.artChoisi et l'affichage le
                    -- suit, mais Reset ne lisait que la variable reseau et
                    -- retombait en dur sur le taijutsu. 200 gemmes sur l'arbre
                    -- qu'on ne regardait pas.
                    if ARK_PERSO.Reset then ARK_PERSO.Reset(ecran, vue, devise) end
                end,
            }
            snd("ark_perso_popup_alert.wav")
        end)
        end
        if ecran ~= "clan" and ecran ~= "heritage" and (aUnArbre or ecran == "kg") then
            local libelle, evt = "changer de nature", "nature"
            if ecran == "combat" then libelle, evt = "changer d'art de combat", "art"
            elseif ecran == "classe" then libelle, evt = "changer de classe", "classe"
            elseif ecran == "kg" then libelle, evt = nil, "kg" end
            add("btnChange", BTN1.x, BTN1.y, BTN1.w, BTN1.h, function()
                snd("ark_perso_select_confirm.wav")
                if ecran == "kg" then
                    ui.retour = RETOUR[ecran]
                    if not (ARK_PERSO.RerollKG and ARK_PERSO.RerollKG()) then
                        ui.confirm = { msg = "La boutique de reroll n'est pas disponible pour le moment." }
                    end
                    return
                end
                ARK_GEMS.Demander{
                    titre = "Changement",
                    -- LE MESSAGE DIT CE QUI PART VRAIMENT, ET RIEN DE PLUS.
                    --
                    -- Il annoncait la perte du clan, du kekkei genkai, de la
                    -- classe et des arts de combat : c'etait vrai avant que le
                    -- reroll soit ramene a sa portee, ca ne l'est plus. Un
                    -- avertissement faux fait renoncer a une action sans danger.
                    texte = (evt == "nature")
                        and ("Abandonner " .. string.upper(tostring(ETAT.SousArbre("nature") or ""))
                             .. " ? Les points de cet arbre te seront rendus, tes autres natures ne bougent pas.")
                        or ("Es-tu sûr de vouloir " .. libelle .. " ?"),
                    prix = ARK_GEMS.PRIX_RESET,
                    onChoix = function(devise)
                        if ui then
                            ui.popup = nil
                            ui.retour = RETOUR[ecran]
                        end
                        if ARK_PERSO.Changer then ARK_PERSO.Changer(evt == "art" and "combat" or evt, devise) end
                    end,
                }
                snd("ark_perso_popup_alert.wav")
            end)
        end
    end

    if ui.popup then
        add("voidCloser", -ox / k, -oy / k, ScrW() / k, ScrH() / k, function() ui.popup = nil end)
    end
    return z
end

local function getZones()
    -- Le NOMBRE de natures possedees change ce qui est cliquable : il doit
    -- figurer dans la signature, sinon les zones restent celles d'avant l'achat.
    local lp = LocalPlayer()
    local sig = table.concat({
        ui.view or "", tostring(ETAT.SousArbre("nature")), tostring(ETAT.SousArbre("clan")),
        tostring(ETAT.SousArbre("heritage")),
        tostring(istable(lp.Ark_Natures) and #lp.Ark_Natures or 0),
        lp:GetNWString("Ark_CombatArt", ""),
        tostring(ETAT.SousArbre("kg")), tostring(ETAT.SousArbre("classe")),
        tostring(ui.artChoisi), ui.popup and ui.popup.cle or "", ui.confirm and "c" or "",
        -- La bulle remonte et s'allonge au premier dessin (description longue) :
        -- sans sa place ici, le bouton AMELIORER restait cliquable a l'ancienne.
        ui.popup and tostring(ui.popup.gy) or "", ui.popup and tostring(ui.popup.plus or 0) or "",
    }, "|")
    if sig ~= zoneSig then
        zoneSig = sig
        zoneCache = zonesFor()
    end
    return zoneCache
end

-- ---------- Dessin ----------
local C_WHITE73 = Color(255, 255, 255, 186)
local C_WHITE80 = Color(255, 255, 255, 204)
local C_DIM     = Color(255, 255, 255, 97)
local C_ICONE_ETEINTE = Color(255, 255, 255, 110)
-- Scratch mutee sur place : un Color() par image dans un chemin de rendu est
-- dans les interdits d'OPTIMISATION.md, et celle-ci n'a qu'un seul site d'usage.
local C_CROIX = Color(255, 255, 255, 217)

-- `possedees`, quand il est fourni, remplace `porte` pour decider ce qui est
-- allume : un joueur a deux natures les voyait toutes les deux grisees sauf
-- celle affichee, et croyait n'en avoir qu'une.
-- ── LA ROULETTE DU PREMIER TIRAGE ─────────────────────────────────────────
--
-- La premiere nature ne se choisit pas, elle se tire. Une attribution muette
-- suivie d'un ecran qui change, c'etait un des rares moments forts du
-- personnage reduit a rien : la lumiere passe donc de carte en carte, ralentit,
-- et s'arrete sur celle qui est tombee.
--
-- ELLE NE MENT PAS. Elle tourne a vide tant que le serveur n'a pas repondu ;
-- quand la reponse arrive on lui donne sa cible et le nombre de pas est calcule
-- pour finir EXACTEMENT dessus. Rien n'est decide ici.
local ROUE_PAS_MIN, ROUE_PAS_MAX = 0.055, 0.34

local function RoueAvance()
    local r = ui.roue
    -- ELLE NE TOURNE PAS INDEFINIMENT. Un message perdu, ou l'anti-spam qui
    -- refuse en silence, et la reponse n'arrive jamais : sans echeance la roue
    -- bipe pour toujours. On rend la main a l'ecran, qui affichera l'etat reel
    -- des que la synchronisation passera.
    if not r.restant and CurTime() > r.echeance then
        ui.roue = nil
        return
    end
    if r.fini or CurTime() < r.prochain then return end

    r.i = (r.i % #NATURES) + 1
    snd("ark_perso_hover_button.wav")

    if r.restant then
        r.restant = r.restant - 1
        if r.restant <= 0 then
            -- Arrivee. On tient la carte allumee une seconde avant d'ouvrir son
            -- arbre : sans ce temps, le resultat passe inapercu.
            r.fini = CurTime() + 1
            snd("ark_perso_select_confirm.wav")
            return
        end
        -- Le pas s'allonge a mesure qu'il reste peu de tours.
        local t = 1 - (r.restant / r.total)
        r.pas = ROUE_PAS_MIN + (ROUE_PAS_MAX - ROUE_PAS_MIN) * t * t
    end
    r.prochain = CurTime() + r.pas
end

function ARK_PERSO.RoueDemarre()
    if not ui then return end
    ui.roue = { i = 1, pas = ROUE_PAS_MIN, prochain = CurTime(), echeance = CurTime() + 8 }
end

function ARK_PERSO.RoueStop()
    if not ui then return end
    ui.roue = nil
    ui.natureAttendueFin = nil
    -- Le tirage est refuse : l'attente n'a plus d'objet. Sans ca elle reste
    -- posee et s'ouvrirait toute seule a la prochaine nature acquise, des mois
    -- plus tard.
    ui.natureAttendue = nil
end

-- Le serveur refuse le choix et dit pourquoi : plus rien n'est attendu, on revient aux cartes, la raison dessus.
function ARK_PERSO.Refus(texte)
    if not (ui and IsValid(frame)) then return end
    ARK_PERSO.RoueStop()
    ui.artChoisi, ui.artChoisiFin, ui.retour = nil, nil, nil
    if ui.view == "combatDetail" and not ARK_PERSO.ArtCourant() then ui.view = "combatSelect" end
    ui.popup, ui.confirm = nil, { msg = texte }
    ui.fadeT = CurTime()
    snd("ark_perso_popup_alert.wav")
end

-- Le serveur a repondu : on plante la cible et on compte les pas qui restent.
function ARK_PERSO.RoueArrivee(nature)
    local r = ui and ui.roue
    if not r or r.restant then return end
    local cible
    for i, k in ipairs(NATURES) do
        if string.lower(k) == string.lower(tostring(nature)) then cible = i end
    end
    -- Une nature hors des cinq cartes : on ne peut pas l'atteindre, on rend la
    -- main a la navigation normale plutot que de tourner pour rien.
    if not cible then ui.roue = nil return end
    -- Deux tours pleins, puis ce qu'il faut pour finir sur la cible.
    r.total = #NATURES * 2 + ((cible - r.i) % #NATURES)
    r.restant = r.total
end

-- UNE CARTE DONT L'IMAGE MANQUE RESTE UNE CARTE (12/12/2026). Le Bukijutsu arrive avec ses images
-- dans l'article Workshop ; entre le code et l'article, sa carte aurait ete un damier violet. Repli
-- plat : fond sombre, filet de la teinte de l'art, son nom. Couleurs posees une fois (rien par image).
local C_REPLI_FOND, C_REPLI_BORD, C_REPLI_BORD_DIM = Color(20, 17, 14, 250), Color(214, 160, 92), Color(107, 80, 46)
local function carteDeRepli(key, x, y, w, h, dim)
    surface.SetDrawColor(C_REPLI_FOND)
    surface.DrawRect(X(x), Y(y), L(w), L(h))
    surface.SetDrawColor(dim and C_REPLI_BORD_DIM or C_REPLI_BORD)
    surface.DrawOutlinedRect(X(x), Y(y), L(w), L(h), math.max(1, L(2)))
    local d = ARK_ART and ARK_ART.List and ARK_ART.List[key]
    draw.SimpleText(string.upper(d and d.name or key), "ArkUI_H1", X(x + w / 2), Y(y + h / 2),
        dim and C_REPLI_BORD_DIM or C_REPLI_BORD, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function drawCardSet(keys, mats, lights, xs, cardW, cardH, porte, lightGeo, possedees)
    -- Pendant le tirage, c'est la roue qui decide quelle carte est allumee.
    local roue = ui.roue and ui.roue.i
    for i, key in ipairs(keys) do
        if (roue == i or ui.hoverId == idCarte[key]) and lights[key] and not M(lights[key]):IsError() then
            local lg = lightGeo and lightGeo[i] or LIGHTS5[i]
            drawImg(lights[key], lg.x, lg.y or 0, lg.w, lg.h or 1080)
        end
    end
    for i, key in ipairs(keys) do
        local cx = istable(xs[i]) and xs[i].x or xs[i]
        local cy = istable(xs[i]) and xs[i].y or 168.5
        local dim
        if roue then
            dim = (roue ~= i)
        elseif possedees then
            dim = not possedees[key]
        else
            dim = (porte ~= nil and porte ~= "" and porte ~= key)
        end
        local s = ((roue == i or ui.hoverId == idCarte[key]) and not dim) and 1.03 or 1
        local w2, h2 = cardW * s, cardH * s
        if M(mats[key]):IsError() then
            carteDeRepli(key, cx - (w2 - cardW) / 2, cy - (h2 - cardH) / 2, w2, h2, dim)
        else
            drawImg(mats[key], cx - (w2 - cardW) / 2, cy - (h2 - cardH) / 2, w2, h2, dim and C_DIM or color_white)
        end
    end
end

local function drawNodes(ecran)
    local ordre, vue, sous = OrdreDe(ecran)
    if not ordre then return end
    local r = RYTHME[ecran]
    local g = Grille(ecran, #ordre)
    for i, cle in ipairs(ordre) do
        local pos = g[i]
        if pos then
            local s = (ui.hoverId == idNoeud[cle]) and 1.06 or 1
            local w2, h2 = r.w * s, r.h * s
            local px, py = pos.x - (w2 - r.w) / 2, pos.y - (h2 - r.h) / 2
            drawImg(r.slot, px, py, w2, h2)

            -- L'icone suit le cadre, y compris son agrandissement au survol.
            -- Elle est PALIE tant que la technique n'est pas apprise : c'est ce
            -- qui distingue d'un coup d'oeil ce qu'on possede de ce qui reste a
            -- prendre, sans un pixel de plus a dessiner.
            local e = EntreeDe(vue, sous, cle)
            local mi = e and Icone(e.icon)
            if mi then
                local ic = w2 * (r.ic or ICONE_DEFAUT.part)
                surface.SetMaterial(mi)
                surface.SetDrawColor(ETAT.Niveau(vue, cle) > 0 and color_white or C_ICONE_ETEINTE)
                surface.DrawTexturedRect(X(px + w2 * 0.5 - ic / 2),
                    Y(py + h2 * (r.icy or ICONE_DEFAUT.cy) - ic / 2), L(ic), L(ic))
            end

            local bx, by = pos.x + r.badge[1], pos.y + r.badge[2]
            drawImg("ark_perso_lvl", bx - 20, by - 20, 40, 40)
            draw.SimpleText(tostring(ETAT.Niveau(vue, cle)), "ArkPerso_Badge",
                X(bx), Y(by), color_black, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
end

-- MESURER UNE CHAINE CONSTANTE A CHAQUE IMAGE EST INTERDIT.
--
-- Ces deux lignes se mesuraient caractere par caractere — l'espacement Figma
-- l'exige — soit une quarantaine de surface.GetTextSize et autant
-- d'allocations de chaines courtes par image. La reserve ne change qu'a
-- l'achat : on garde la mesure et on ne la refait qu'au changement.
local ptsCache = { n = -1 }
local function drawPoints()
    local n = ETAT.Points()
    if ptsCache.n ~= n or ptsCache.k ~= k then
        ptsCache.n, ptsCache.k = n, k
        ptsCache.l1 = n .. " points"
        ptsCache.w1 = textSpacedW(ptsCache.l1, "ArkPerso_Points", 0.58, 24)
        ptsCache.w2 = textSpacedW("disponible", "ArkPerso_Points", 0.58, 24)
    end
    local cx = POINTS.x + POINTS.w / 2
    textSpaced(ptsCache.l1, "ArkPerso_Points", X(cx) - ptsCache.w1 / 2, Y(POINTS.y), color_white, 0.58, 24)
    textSpaced("disponible", "ArkPerso_Points", X(cx) - ptsCache.w2 / 2, Y(POINTS.y + 29), color_white, 0.58, 24)
end

local function drawBottomBtn(id, geo, mat)
    local s = (ui.hoverId == id) and 1.04 or 1
    local w2, h2 = geo.w * s, geo.h * s
    drawImg(mat, geo.x - (w2 - geo.w) / 2, geo.y - (h2 - geo.h) / 2, w2, h2)
end

-- UN ARBRE ABSENT SE DIT.
--
-- L'ecran montrait le fond de repli d'un clan qu'on n'a pas, vide, avec une
-- reserve de points et un bouton Reset — et rien qui explique. Un joueur sans
-- clan ne pouvait pas savoir que c'etait normal.
local VIDE = {
    clan   = "Tu n'appartiens à aucun clan.",
    kg     = "Tu ne possèdes aucun kekkei genkai.",
    nature = "Tu n'as pas encore de nature de chakra.",
    classe = "Tu n'as pas encore choisi de classe.",
    combat = "Tu n'as pas encore d'art de combat.",
    heritage = "Tu ne portes aucun héritage.",
}
local function drawVide(ecran)
    local txt = VIDE[ecran]
    if not txt then return end
    draw.SimpleText(txt, "ArkPerso_PopupTitle", X(960), Y(520), C_WHITE80,
        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- report-bug #30 (Kanban absent), 22/12 : en mode tirage, la premiere nature est
-- TIREE AU SORT ; « Faites votre choix » contredisait la fenetre de confirmation.
local HINT_CHOIX  = "Faites votre choix. Attention celui-ci sera définitif"
local HINT_TIRAGE = "Ta nature est tirée au sort. Attention celle-ci sera définitive"
local function drawHint(texte)
    draw.SimpleText(texte or HINT_CHOIX, "ArkPerso_Hint",
        X(HINT.x), Y(HINT.y), C_WHITE73, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

-- Hoistee, meme raison que CONFIRM_BTNS : huit paires reconstruites a chaque
-- image, pour une seule lecture, dans le chemin de rendu.
local ONGLET_ACTIF = {
    natureSelect = "nature", natureDetail = "nature",
    combatSelect = "art",    combatDetail = "art",
    classeSelect = "classe", classeDetail = "classe",
    clanDetail   = "clan",   kgDetail     = "kg",
    heritageDetail = "clan",
}

local function drawTabs()
    local active = ONGLET_ACTIF[ui.view]
    for _, t in ipairs(TABS) do
        local mat, tx, tw = EtiquetteOnglet(t)
        local iy = TAB_Y + (TAB_H - t.h) / 2
        if t.key == active then
            drawImg("ark_perso_f3_fondjaune", tx - tw * 0.06, TAB_Y - TAB_H * 0.14, tw * 1.12, TAB_H * 1.28)
            drawImg(mat, tx, iy, tw, t.h)
        else
            local s = (ui.hoverId == idOnglet[t.key]) and 1.12 or 1
            drawImg(mat, tx - tw * (s - 1) / 2, iy - t.h * (s - 1) / 2, tw * s, t.h * s, C_WHITE73)
        end
    end
end

local function drawPopup()
    local p = ui.popup
    if not p then return end
    local e = EntreeDe(p.vue, p.sous, p.cle)
    if not e then return end
    local niveau = ETAT.Niveau(p.vue, p.cle)
    local maxi = tonumber(e.max_level) or 1

    -- UN HIDEN REFUSE DIT POURQUOI, a la place de la description : le rang exige
    -- et celui du joueur (10/12/2026, un Expert Doton y voyait un bug).
    local peut, motif = ETAT.PeutAmeliorer(p.vue, p.sous, p.cle)
    local maitre = motif == "maitre"
    if p.maitre ~= maitre then p.maitre, p.lines, p.lineW = maitre, nil, nil end

    -- Les lignes se mesurent AVANT le dessin de la bulle : sa hauteur en depend.
    if not p.lines then
        local lines, cur = {}, ""
        local texte = maitre and (ARK_NV2.HidenTexte(ARK_NV2.HidenNature(p.cle)) .. ". Le passif se monte par un suivi.")
            or DescriptionDe(e, niveau)
        for word in string.gmatch(texte, "%S+") do
            local trial = cur == "" and word or (cur .. " " .. word)
            if textSpacedW(trial, "ArkPerso_PopupDesc", 0.14, 16) > L(POPUP.descW) and cur ~= "" then
                lines[#lines + 1] = cur
                cur = word
            else
                cur = trial
            end
        end
        if cur ~= "" then lines[#lines + 1] = cur end
        p.lines, p.lineW = lines, {}
        for li, line in ipairs(lines) do
            p.lineW[li] = textSpacedW(line, "ArkPerso_PopupDesc", 0.14, 16)
        end
        -- Hauteur en plus pour les lignes au-dela du dessin, et la bulle remonte
        -- (jamais ne redescend) si son bas passerait sous l'ecran.
        p.plus = math.max(0, #lines - POPUP.lignesDessin) * POPUP.interligne
        p.gy = math.min(p.gy, POPUP.bas - POPUP.h - p.plus)
    end

    drawImgEtire("ark_perso_pop_up_upgrade", p.gx, p.gy, POPUP.w, POPUP.h, p.plus or 0,
        POPUP.bandeHaut, POPUP.bandeBas)

    -- Le budget va du bord gauche du titre au debut de la jauge, moins une
    -- gouttiere : c'est la place reelle, pas la largeur de la bulle.
    local budget = L(POPUP.trackX - POPUP.titleX - 12)
    local titre, echelle = TitreAjuste(p, string.upper(tostring(e.name or p.cle)), budget)
    pushRot(X(p.gx + POPUP.titleX), Y(p.gy + POPUP.titleY), -2.45, echelle)
    draw.SimpleText(titre, "ArkPerso_PopupTitle",
        X(p.gx + POPUP.titleX), Y(p.gy + POPUP.titleY), color_black, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    cam.PopModelMatrix()

    pushRot(X(p.gx + POPUP.descX), Y(p.gy + POPUP.descY), -2.88)
    for li, line in ipairs(p.lines) do
        textSpaced(line, "ArkPerso_PopupDesc",
            X(p.gx + POPUP.descX + POPUP.descW / 2) - p.lineW[li] / 2,
            Y(p.gy + POPUP.descY + (li - 1) * POPUP.interligne), color_black, 0.14, 16)
    end
    cam.PopModelMatrix()

    -- La jauge ne montre que les paliers QUI EXISTENT : max_level va de 1 a 5
    -- selon la technique, et cinq pastilles sur une technique a trois niveaux
    -- feraient croire a deux achats impossibles.
    drawImg("ark_perso_popup_ameliorer_vector_1", p.gx + POPUP.trackX, p.gy + POPUP.trackY, POPUP.trackW, POPUP.trackH)
    for i = 1, math.min(maxi, 5) do
        if i <= niveau then
            drawImg("ark_perso_popup_ameliorer_rectangle_95", p.gx + POPUP.pipXs[i], p.gy + POPUP.pipY, POPUP.pipW, POPUP.pipH)
        end
    end

    local s = (ui.hoverId == "upgrade" and peut) and 1.05 or 1
    drawImg("ark_perso_popup_ameliorer_rectangle_97",
        p.gx + POPUP.btnX - POPUP.btnW * (s - 1) / 2, p.gy + POPUP.btnY - POPUP.btnH * (s - 1) / 2,
        POPUP.btnW * s, POPUP.btnH * s, peut and color_white or C_DIM)
    local tcx, tcy = X(p.gx + POPUP.btnX + POPUP.btnW / 2), Y(p.gy + POPUP.btnY + POPUP.btnH / 2)
    pushRot(tcx, tcy, -2.03)
    -- UN BOUTON GRISE QUI NE DIT PAS POURQUOI ENVOIE OUVRIR UN TICKET. La
    -- technique est visible, a sa place dans l'arbre : il faut dire qu'elle est
    -- reservee, pas seulement la rendre morte.
    -- Le grade manquant se dit aussi. Le nom du grade ne tient pas dans le
    -- bouton (« TOKUBETSU JONIN REQUIS » ~206 px pour 120) : le libelle seul.
    local libelle = "AMELIORER"
    if niveau >= maxi then
        libelle = "MAXIMUM"
    elseif motif == "expert" or maitre then
        libelle = "RESERVE"
    elseif motif == "grade" then
        libelle = "GRADE REQUIS"
    end
    draw.SimpleText(libelle, "ArkPerso_Upgrade",
        tcx, tcy, color_black, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.PopModelMatrix()
end

-- Hoistee : reconstruire ces deux tables a chaque image pendant toute la duree
-- d'affichage de la modale, pour deux boutons qui ne bougent jamais.
local CONFIRM_BTNS = {
    { id = "confirmRefuse", x = CONFIRM.refuseX, mat = "ark_perso_popup_ameliorer_rouge", txt = "Refuser" },
    { id = "confirmYes",    x = CONFIRM.confirmX, mat = "ark_perso_popup_ameliorer_vert",  txt = "Confirmer" },
}

local function drawConfirm()
    local c = ui.confirm
    if not c then return end
    surface.SetDrawColor(0, 0, 0, 153)
    surface.DrawRect(0, 0, ScrW(), ScrH())
    drawImg("ark_perso_popup", CONFIRM.x, CONFIRM.y, CONFIRM.w, CONFIRM.h)
    if not c.lines then
        surface.SetFont("ArkPerso_Confirm")
        local lines, cur = {}, ""
        for word in string.gmatch(c.msg, "%S+") do
            local trial = cur == "" and word or (cur .. " " .. word)
            if select(1, surface.GetTextSize(trial)) > L(CONFIRM.msgW) and cur ~= "" then
                lines[#lines + 1] = cur
                cur = word
            else
                cur = trial
            end
        end
        if cur ~= "" then lines[#lines + 1] = cur end
        c.lines = lines
    end
    for li, line in ipairs(c.lines) do
        draw.SimpleText(line, "ArkPerso_Confirm", X(CONFIRM.x + CONFIRM.msgX + CONFIRM.msgW / 2),
            Y(CONFIRM.y + CONFIRM.msgY + (li - 1) * 27), C_WHITE80, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end
    for _, b in ipairs(CONFIRM_BTNS) do
        local s = (ui.hoverId == b.id) and 1.05 or 1
        drawImg(b.mat, CONFIRM.x + b.x - CONFIRM.btnW * (s - 1) / 2,
            CONFIRM.y + CONFIRM.btnY - CONFIRM.btnH * (s - 1) / 2, CONFIRM.btnW * s, CONFIRM.btnH * s)
        draw.SimpleText(b.txt, "ArkPerso_Confirm", X(CONFIRM.x + b.x + CONFIRM.btnW / 2),
            Y(CONFIRM.y + CONFIRM.btnY + CONFIRM.btnH / 2), C_WHITE80, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

local function drawCloseOrBack()
    local v = ui.view
    local detail = (v == "natureDetail" or v == "combatDetail" or v == "classeDetail")
    local id = detail and "back" or "close"
    local geo = detail and BACK or CLOSE
    local mat = detail and "ark_perso_back" or "ark_perso_inventaire_exit"
    local s = (ui.hoverId == id) and 1.15 or 1
    C_CROIX.a = (ui.hoverId == id) and 255 or 217
    drawImg(mat, geo.x - geo.w * (s - 1) / 2, geo.y - geo.h * (s - 1) / 2, geo.w * s, geo.h * s, C_CROIX)
end

-- Le prix se lit dans les deux devises. Compose une fois, au premier dessin :
-- ARK_GEMS (ark_boutique) n'est pas forcement charge quand ce fichier est lu.
local coutTexte
local function drawBtnTexts(changeLabel, gauche)
    if not coutTexte and ARK_GEMS and ARK_GEMS.Court then
        coutTexte = ARK_GEMS.Court(ARK_GEMS.PRIX_RESET or 200)
    end
    local cout = coutTexte or "coût : 200 gemmes"
    if changeLabel then
        draw.SimpleText(changeLabel, "ArkPerso_BtnLabel", X(64), Y(1018), C_WHITE80, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(cout, "ArkPerso_BtnCost", X(91), Y(1041), C_WHITE80, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end
    local lx, cx = gauche and 88 or 321, gauche and 94 or 327
    draw.SimpleText("Reset points", "ArkPerso_BtnLabel", X(lx), Y(1018), C_WHITE80, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText(cout, "ArkPerso_BtnCost", X(cx), Y(1041), C_WHITE80, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

-- LE FOND COUVRE L'ECRAN, IL NE S'Y CONTIENT PAS.
--
-- L'interface, elle, est LETTERBOXEE : son echelle prend le plus PETIT des deux
-- rapports, ce qui garantit qu'aucun bouton ne sort du cadre, quel que soit le
-- format. Mais appliquer la meme echelle au fond laissait des bandes noires —
-- sur les cotes en 21/9, en haut et en bas en 4/3.
--
-- Le fond prend donc le plus GRAND des deux rapports : il deborde, et le
-- debordement est rogne. Rien n'est deforme, rien n'est vide. C'est la
-- difference entre « contain » et « cover », et un decor n'a aucune raison de
-- se contenir.
local function fond(nom)
    local kf = math.max(ScrW() / DESIGN_W, ScrH() / DESIGN_H)
    local w, h = DESIGN_W * kf, DESIGN_H * kf
    surface.SetMaterial(M(nom))
    surface.SetDrawColor(color_white)
    surface.DrawTexturedRect((ScrW() - w) * 0.5, (ScrH() - h) * 0.5, w, h)
end

local function paintMenu()
    local v = ui.view
    surface.SetDrawColor(0, 0, 0, 255)
    surface.DrawRect(0, 0, ScrW(), ScrH())

    if v == "natureSelect" then
        fond(BG.natureSelect)
        if not ui.roue then
            local mode = ARK_PERSO.ModeNature and ARK_PERSO.ModeNature() or "choix"
            drawHint(mode == "tirage" and HINT_TIRAGE or nil)
        end
        -- Le dessin suit le MEME filtre que les zones : une carte cliquable qui
        -- s'affiche grisee, c'est un bouton dont personne ne devine qu'il marche.
        drawCardSet(NATURES, CARD_MATS.nature, CARD_MATS.natureLight, CARD_XS, 313, 820,
            ui.natureFiltre, nil, ui.naturesPossedees)
    elseif v == "combatSelect" then
        fond(BG.combatSelect)
        drawHint()
        local arts, cartesArt, halos, cw, ch = ArtsCombat()
        drawCardSet(arts, CARD_MATS.combat, CARD_MATS.combatLight, cartesArt, cw, ch,
            LocalPlayer():GetNWString("Ark_CombatArt", ""), halos)
    elseif v == "classeSelect" then
        drawHint()
        drawCardSet(CLASSES, CARD_MATS.classe, CARD_MATS.classeLight, CLASSE_XS, 313, 828,
            ETAT.SousArbre("classe"), CLASSE_LIGHTS)
    elseif v == "natureDetail" then
        fond(BG.nature[Minuscule(ETAT.SousArbre("nature"))] or BG.nature.katon)
        if OrdreDe("nature") then drawPoints() drawNodes("nature") else drawVide("nature") end
        drawBottomBtn("btnChange", BTN1, "ark_perso_nature_change")
        drawBottomBtn("btnReset", BTN2, "ark_perso_reset")
        drawBtnTexts("Changer de nature")
    elseif v == "combatDetail" then
        local art = (ArbreDe("combat"))
        local bg = BG.combat[art] or BG.combat.taijutsu
        -- fond absent des contenus (Bukijutsu avant son article) : le fond neutre du choix d'art
        if M(bg):IsError() then bg = BG.combatSelect end
        fond(bg)
        if OrdreDe("combat") then drawPoints() drawNodes("combat") else drawVide("combat") end
        drawBottomBtn("btnChange", BTN1, "ark_perso_nature_change")
        drawBottomBtn("btnReset", BTN2, "ark_perso_reset")
        drawBtnTexts("Changer d'art")
    elseif v == "classeDetail" then
        fond(BG.classe[ETAT.SousArbre("classe") or ""] or BG.classe.eclaireur)
        if OrdreDe("classe") then drawPoints() drawNodes("classe") else drawVide("classe") end
        drawBottomBtn("btnChange", BTN1, "ark_perso_nature_change")
        drawBottomBtn("btnReset", BTN2, "ark_perso_reset")
        drawBtnTexts("Changer de classe")
    elseif v == "clanDetail" then
        fond(BG.clan[Minuscule(ETAT.SousArbre("clan"))] or BG_REPLI_CLAN)
        if OrdreDe("clan") then drawPoints() drawNodes("clan") else drawVide("clan") end
        drawBottomBtn("btnReset", BTN1, "ark_perso_reset")
        drawBtnTexts(nil, true)
    elseif v == "heritageDetail" then
        local h = ETAT.SousArbre("heritage")
        local dedie = BG_HERITAGE[Minuscule(h)]
        fond(dedie or BG_REPLI_CLAN)
        if OrdreDe("heritage") then
            drawPoints() drawNodes("heritage")
            if not dedie then
                local nom = h and ARK_HERITAGES and ARK_HERITAGES[h] and ARK_HERITAGES[h].name or ""
                draw.SimpleText("HÉRITAGE : " .. string.upper(nom), "ArkPerso_PopupTitle", X(960), Y(185), C_WHITE80,
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            drawBottomBtn("btnTransmettre", BTN1, "ark_perso_bouton")
            draw.SimpleText("Transmettre", "ArkPerso_BtnLabel", X(BTN1.x + BTN1.w / 2), Y(1018), C_WHITE80, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            draw.SimpleText("rédiger le parchemin", "ArkPerso_BtnCost", X(BTN1.x + BTN1.w / 2), Y(1041), C_WHITE80, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            drawBottomBtn("btnReset", BTN2, "ark_perso_reset")
            drawBtnTexts(nil)
        else
            drawVide("heritage")
        end
    elseif v == "kgDetail" then
        fond(BG.kg[Minuscule(ETAT.SousArbre("kg"))] or BG_REPLI_KG)
        if OrdreDe("kg") then drawPoints() drawNodes("kg") else drawVide("kg") end
        drawBottomBtn("btnChange", BTN1, "ark_perso_bouton")
        local rw = 18 + 6 + textSpacedW("Reroll", "ArkPerso_BtnLabel", 0, 24) / k
        local rx = BTN1.x + (BTN1.w - rw) / 2
        drawImg("ark_perso_chakra", rx, 1018, 18, 19)
        draw.SimpleText("Reroll", "ArkPerso_BtnLabel", X(rx + 24), Y(1018), C_WHITE80, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("redirection boutique", "ArkPerso_BtnCost", X(BTN1.x + BTN1.w / 2), Y(1041), C_WHITE80, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        drawBottomBtn("btnReset", BTN2, "ark_perso_reset")
        drawBtnTexts(nil)
    end

    -- La roue avance ici : c'est le seul endroit qui passe a coup sur tant que
    -- l'ecran est ouvert, et elle ne coute rien quand elle n'existe pas.
    if ui.roue then
        RoueAvance()
        -- 06/12/2026 : RoueAvance rend la main (ui.roue = nil) quand le serveur n'a pas repondu dans les 8 s ;
        -- sans ce test, ui.roue.fini plantait le dessin du menu (cl_perso_menu.lua:1360, « index field 'roue' »).
        if ui.roue and ui.roue.fini and CurTime() >= ui.roue.fini then
            ui.roue = nil
            -- La roue a pu tourner plus longtemps que l'echeance de l'attente :
            -- on la repousse, sinon Reconstruire la perime dans la seconde meme
            -- ou elle devait servir.
            if ui.natureAttendue then ui.natureAttendueFin = CurTime() + 2 end
            -- On ne navigue pas soi-meme : Reconstruire ouvre la page a partir
            -- des natures REELLEMENT possedees (voir ui.natureAttendue).
            ARK_PERSO.Reconstruire()
        end
    end

    drawTabs()
    drawPopup()
    drawCloseOrBack()
    drawConfirm()

    if ui.fadeT then
        local t = (CurTime() - ui.fadeT) / 0.35
        if t < 1 then
            surface.SetDrawColor(0, 0, 0, 255 * (1 - t))
            surface.DrawRect(0, 0, ScrW(), ScrH())
        else
            ui.fadeT = nil
        end
    end
end

-- ---------- Ouverture / fermeture ----------
--
-- OU S'OUVRE UN ONGLET : SUR LES CARTES SEULEMENT S'IL Y A QUELQUE CHOSE A
-- CHOISIR.
--
-- La regle depend du nombre de choses qu'on peut porter, et elle differe donc
-- d'un onglet a l'autre :
--
--  * NATURE : de une a trois selon le grade. Meme en portant deja une nature,
--    un joueur peut vouloir ouvrir l'arbre d'une AUTRE, ou en prendre une de
--    plus. Les cartes sont la seule page qui pose la question, donc on y arrive
--    toujours. Ouvrir directement sur une branche, c'est s'echouer dans l'une
--    d'elles sans avoir demande laquelle.
--
--  * CLASSE et ART DE COMBAT : UN SEUL, et il ne change qu'avec un jeton de
--    reset. Une fois le choix pose, les cartes n'ont plus rien a demander --
--    elles reaffichaient quatre classes et deux arts pour un joueur qui n'en
--    prendra aucun autre. On ouvre son arbre, et le bouton retour ramene aux
--    cartes pour qui veut changer.
--
--  * CLAN et KEKKEI GENKAI : pas d'ecran de choix du tout, on n'en porte qu'un
--    et il est attribue. Leur arbre est le seul endroit ou aller.
--
-- TANT QUE RIEN N'EST PORTE, on retombe sur les cartes : c'est la que le choix
-- se pose. C'est aussi le repli si la valeur n'est pas encore arrivee du serveur
-- -- cas du tout premier tick apres une selection de personnage. On ne saute PAS
-- sur l'arbre quand elle arrive : le joueur est deja sur les cartes, sa propre
-- classe y est cliquable, et un ecran qui change tout seul sous le curseur est
-- pire que le detour.
--
-- Ce qui suit une ACTION garde son enchainement : apres un tirage ou un choix
-- de nature, l'ecran ouvre l'arbre qu'on vient d'obtenir. C'est une reponse a
-- un geste, pas une ouverture de menu.
function ARK_PERSO.VueParDefaut(onglet)
    if onglet == "clan" then
        -- Un porteur d'heritage n'a pas de clan : l'onglet montre son heritage.
        if not ETAT.SousArbre("clan") and ETAT.SousArbre("heritage") then return "heritageDetail" end
        return "clanDetail"
    end
    if onglet == "kg" then return "kgDetail" end
    if onglet == "classe" then
        return ETAT.SousArbre("classe") and "classeDetail" or "classeSelect"
    end
    if onglet == "art" then
        local porte = ARK_PERSO.ArtCourant and ARK_PERSO.ArtCourant()
        return porte and "combatDetail" or "combatSelect"
    end
    return "natureSelect"
end

-- LA GRILLE ET LES ZONES DEPENDENT DU NOMBRE DE NOEUDS ET DU SOUS-ARBRE PORTE.
-- Un changement de nature, de classe ou d'art les perime : la couche reseau
-- appelle ceci quand le serveur a repondu.
function ARK_PERSO.Reconstruire()
    grilleCache = {}
    zoneSig = nil
    if not ui then return end

    -- LA BULLE NE SE FERME PAS PARCE QUE LE SERVEUR A REPONDU.
    --
    -- Elle se fermait, et c'etait le pire endroit possible : on cliquait
    -- « ameliorer », la reponse arrivait une seconde plus tard, le rafraichis-
    -- sement passait par ici et refermait la bulle. Il fallait recliquer la
    -- technique entre CHAQUE niveau. Or debloquer puis monter une technique doit
    -- s'enchainer sans lever le doigt.
    --
    -- On ne la ferme donc que si sa technique n'existe plus — un reset d'arbre,
    -- un changement de nature. Sinon on invalide juste son texte : la descrip-
    -- tion montre le PROCHAIN niveau, elle doit suivre celui qu'on vient de
    -- prendre.
    local p = ui.popup
    if p then
        if EntreeDe(p.vue, p.sous, p.cle) then
            p.lines, p.lineW = nil, nil
        else
            ui.popup = nil
        end
    end

    -- LA NATURE ATTENDUE EST-ELLE ARRIVEE ?
    --
    -- Posee au moment de confirmer, elle est honoree ici, quand le serveur a
    -- repondu. `true` veut dire « un tirage, je ne sais pas encore laquelle » :
    -- on ouvre alors la derniere acquise.
    -- Tant que la roue tourne, on ne saute pas : elle rappellera cette fonction
    -- une fois arretee.
    -- L'attente se perime. Sans ca, un refus la laissait en vol pour toute
    -- l'ouverture du menu.
    if ui.natureAttendue and not ui.roue and CurTime() > (ui.natureAttendueFin or 0) then
        ui.natureAttendue, ui.natureAttendueFin = nil, nil
    end

    if ui.natureAttendue and not ui.roue then
        local lp = LocalPlayer()
        local possedees = istable(lp.Ark_Natures) and lp.Ark_Natures or {}
        local vise = ui.natureAttendue
        for _, n in ipairs(possedees) do
            if vise == true or string.lower(n) == string.lower(vise) then
                if vise ~= true or n == possedees[#possedees] then
                    ETAT.natureAffichee = n
                    ui.view = "natureDetail"
                    ui.fadeT = CurTime()
                    ui.natureAttendue, ui.natureAttendueFin = nil, nil
                    break
                end
            end
        end
    end

    -- ON REVIENT AUX CARTES QUAND L'ACTION A REPONDU.
    --
    -- Un reset ou un changement laissait le joueur DANS l'arbre qu'il venait de
    -- vider : plus un point, plus une technique, et le meme ecran. Il fallait
    -- fermer le menu et le rouvrir pour voir l'effet.
    --
    -- Le retour est DEMANDE par le bouton (ui.retour) et honore ICI, quand la
    -- synchronisation arrive. Pas de surveillance, pas de minuterie : ca ne
    -- coute rien tant que personne ne clique.
    if ui.retour then
        local vers = ui.retour
        ui.retour = nil
        -- L'art choisi a la carte survit a tout, y compris a la liberation de
        -- l'art par le reset : sans cet oubli, l'ecran rouvrirait le meme arbre.
        ui.artChoisi, ui.artChoisiFin = nil, nil
        -- Le fondu et le son partent MEME si la vue ne change pas : sur le
        -- kekkei genkai on retombe sur le meme ecran, avec un autre heritage.
        -- C'est un rafraichissement, pas seulement une navigation, et il doit se
        -- voir — sinon rien ne dit au joueur que son action a abouti.
        ui.view = vers
        ui.popup, ui.confirm = nil, nil
        ui.fadeT = CurTime()
        snd("ark_perso_tab_switch_f4.wav")
    end

    -- Filet : la vue peut aussi disparaitre sans qu'on l'ait demande (action
    -- staff, reroll depuis un autre ecran).
    if ui.view == "natureDetail" and not ETAT.SousArbre("nature") then
        ui.view = "natureSelect"
        ui.popup = nil
    elseif ui.view == "classeDetail" and not ETAT.SousArbre("classe") then
        ui.view = "classeSelect"
        ui.popup = nil
    elseif ui.view == "combatDetail"
           and not (ARK_PERSO.ArtCourant and ARK_PERSO.ArtCourant())
           and (ui.artChoisiFin or 0) <= CurTime() then
        -- L'ART A DISPARU, ou n'est jamais arrive. On ne ramene aux cartes
        -- qu'une fois l'intention perimee : sinon l'aller-retour reseau du
        -- choix ejecterait le joueur de l'arbre qu'il vient de demander.
        ui.view = "combatSelect"
        ui.popup = nil
    elseif ui.view == "kgDetail" and not ETAT.SousArbre("kg") then
        ui.view = ARK_PERSO.VueParDefaut("kg")
        ui.popup = nil
    elseif (ui.view == "heritageDetail" and not ETAT.SousArbre("heritage"))
        or (ui.view == "clanDetail" and not ETAT.SousArbre("clan") and ETAT.SousArbre("heritage")) then
        -- L'heritage vient d'etre transmis, ou recu, pendant que le menu est ouvert.
        ui.view = ARK_PERSO.VueParDefaut("clan")
        ui.popup = nil
    end
end

-- Lu par les bandeaux de notification : ils cachent la maquette, et une
-- confirmation de reset n'a rien a faire par-dessus l'ecran d'ou elle part.
function ARK_PERSO.Ouvert()
    return IsValid(frame)
end

-- Lus par le guide des nouveaux (ark_accueil) : ou un onglet est dessine a
-- l'ecran, et lequel est montre. Rien d'autre ne sort d'ici.
function ARK_PERSO.ZoneOnglet(cle)
    if not IsValid(frame) then return nil end
    for _, t in ipairs(TABS) do
        if t.key == cle then
            local _, tx, tw = EtiquetteOnglet(t)
            return X(tx), Y(TAB_Y), L(tw), L(TAB_H)
        end
    end
end

function ARK_PERSO.OngletActif()
    return IsValid(frame) and ui and ONGLET_ACTIF[ui.view] or nil
end

function ARK_PERSO.Fermer()
    if IsValid(frame) then
        snd("ark_perso_menu_close.wav")
        frame:Remove()
    end
    frame = nil
    if music and music.Stop then pcall(function() music:Stop() end) end
    music = nil
end

-- L'ECHELLE, EN UN SEUL ENDROIT.
--
-- Elle prend le plus PETIT des deux rapports : l'interface se contient, donc
-- aucun bouton ne sort du cadre, quel que soit le format d'ecran. Le decor, lui,
-- couvre (voir `fond`).
--
-- Tout ce qui en depend se refait ici : les polices, dont la taille suit
-- l'echelle et que draw.SimpleText ROGNE au lieu de retrecir ; les grilles, dont
-- les positions sont en unites de maquette ; les zones cliquables ; et les
-- mesures de texte memoisees dans la bulle et la modale.
local function Rescale()
    k = math.min(ScrW() / DESIGN_W, ScrH() / DESIGN_H)
    ox = (ScrW() - DESIGN_W * k) / 2
    oy = (ScrH() - DESIGN_H * k) / 2
    ARK_PERSO.ConstruirePolices(k)
    grilleCache = {}
    zoneSig = nil
    if IsValid(frame) then frame:SetSize(ScrW(), ScrH()) end
    if ui then
        if ui.popup then ui.popup.lines, ui.popup.lineW, ui.popup.titre = nil, nil, nil end
        if ui.confirm then ui.confirm.lines = nil end
    end
end

-- Passer en fenetre, changer d'ecran ou brancher un second moniteur laissait
-- tout fausse jusqu'a la prochaine ouverture : texte rogne, zones cliquables a
-- cote des boutons. Le hook du moteur est fait pour ca, et ne coute rien.
hook.Add("OnScreenSizeChanged", "ArkPerso_Rescale", Rescale)

function ARK_PERSO.Ouvrir()
    if IsValid(frame) then ARK_PERSO.Fermer() return end

    -- SANS LICENCE CONFIRMEE PAR LE SERVEUR, L'ECRAN NE S'OUVRE PAS (hors mode
    -- observation, ou le refus est seulement signale). Regle : cl_perso_garde.lua.
    if ARK_PERSO.GardeDRM_Bloque() then return end

    Rescale()

    if ARK_PERSO.DemanderSync then ARK_PERSO.DemanderSync() end
    ui = { view = ARK_PERSO.VueParDefaut("nature"), fadeT = CurTime() }

    frame = vgui.Create("DPanel")
    frame:SetSize(ScrW(), ScrH())
    frame:SetPos(0, 0)
    frame:MakePopup()
    frame:SetKeyboardInputEnabled(false)

    -- ON SE DECLARE COMME LE PLEIN-ECRAN COURANT.
    --
    -- Sans ca, ARK_MENU.Current reste vide : F4, F3, F7 et F12 s'ouvrent
    -- PAR-DESSUS celui-ci — deux panneaux opaques qui se disputent la souris —
    -- et ouvrir cet ecran ne ferme pas celui qui est deja la. C'est le seul
    -- plein-ecran du depot qui ne passait pas par la.
    --
    -- NoOpenFade : on garde le fondu de 0,15 s d'en dessous plutot que d'en
    -- lancer un second de 0,3 s par-dessus.
    -- OnRemove : ARK_MENU peut retirer le panneau sans passer par Fermer(),
    -- et la musique tournerait alors sans fin.
    frame.NoOpenFade = true
    frame.OnRemove = function()
        frame = nil
        if music and music.Stop then pcall(function() music:Stop() end) end
        music = nil
    end
    if ARK_MENU and ARK_MENU.Set and not ARK_MENU:Set(frame) then
        frame:Remove()
        frame = nil
        return
    end

    frame:SetAlpha(0)
    frame:AlphaTo(255, 0.15, 0)
    gui.HideGameUI()
    frame.bornAt = RealTime()
    frame.Paint = function() paintMenu() end

    frame.OnMousePressed = function(self, mc)
        if mc ~= MOUSE_LEFT then return end
        local mx, my = self:CursorPos()
        for _, z in ipairs(getZones()) do
            if inZone(mx, my, z) then z.click() return end
        end
    end

    local lastHover
    local prochaineGarde = 0
    frame.Think = function(self)
        -- LA LICENCE PEUT TOMBER PENDANT QUE L'ECRAN EST OUVERT (revocation,
        -- diffusion du noyau perdue) : il se ferme. Deux lectures par seconde,
        -- aucune allocation.
        if RealTime() >= prochaineGarde then
            prochaineGarde = RealTime() + 0.5
            if ARK_PERSO.GardeDRM_Bloque() then
                ARK_PERSO.Fermer()
                return
            end
        end

        if gui.IsGameUIVisible() and not gui.IsConsoleVisible()
           and RealTime() - (self.bornAt or 0) > 0.5 then
            gui.HideGameUI()
            ARK_PERSO.Fermer()
            return
        end

        -- L'ECHEANCE DE L'ART SE RELIT ICI, PAS SEULEMENT DANS Reconstruire.
        --
        -- Un refus serveur est SILENCIEUX par construction : sh_combat_art.lua
        -- sort sans repondre quand un art est deja pose. Aucun message ne part
        -- donc, et Reconstruire -- qui ne tourne que sur evenement reseau --
        -- n'est jamais appelee. Le meme filet ecrit la-bas ne s'armait pas, et
        -- le joueur restait dans l'arbre d'un art qu'il n'a pas jusqu'au
        -- prochain evenement quelconque.
        --
        -- Deux comparaisons par image, aucune allocation : le prix d'un etat
        -- client qui ne peut pas rester coince.
        if ui and ui.view == "combatDetail"
           and not (ARK_PERSO.ArtCourant and ARK_PERSO.ArtCourant())
           and (ui.artChoisiFin or 0) <= CurTime() then
            ui.artChoisi, ui.artChoisiFin = nil, nil
            ui.view  = "combatSelect"
            ui.popup = nil
            ui.fadeT = CurTime()
        end

        local mx, my = self:CursorPos()
        ui.hoverId = nil
        for _, z in ipairs(getZones()) do
            if inZone(mx, my, z) then ui.hoverId = z.id break end
        end
        self:SetCursor((ui.hoverId and ui.hoverId ~= "popupBody" and ui.hoverId ~= "confirmBackdrop"
            and ui.hoverId ~= "voidCloser") and "hand" or "arrow")
        if ui.hoverId ~= lastHover then
            local h = ui.hoverId
            if h and h ~= "popupBody" and h ~= "confirmBackdrop" and h ~= "voidCloser" then
                snd("ark_perso_hover_button.wav")
            end
            lastHover = h
        end
        if input.IsKeyDown(KEY_ESCAPE) and not self.escDown then
            self.escDown = true
            if ui.confirm then ui.confirm = nil
            elseif ui.popup then ui.popup = nil
            else ARK_PERSO.Fermer() end
            if gui.IsGameUIVisible() then gui.HideGameUI() end
        elseif not input.IsKeyDown(KEY_ESCAPE) then
            self.escDown = false
        end
    end

    sound.PlayFile("sound/ark_perso/ark_perso_bg_music_nature.mp3", "noplay", function(ch)
        if IsValid(frame) and ch then
            music = ch
            ch:EnableLooping(true)
            -- 0,18 se perdait sous les effets. La musique doit se sentir
            -- sans couvrir les clics.
            ch:SetVolume(0.42)
            ch:Play()
        elseif ch then
            ch:Stop()
        end
    end)
end

-- ---------- Prechauffage ----------
--
-- Le decodage PNG est SYNCHRONE dans GMod : sans etalement, la premiere
-- ouverture decode une dizaine de gros fichiers d'un coup et l'image se fige.
-- Les 39 fonds plein ecran restent a la demande — ils pesent 105 Mo a eux seuls.
-- CE QUI SE SURVOLE DOIT ETRE DECODE AVANT D'ETRE SURVOLE.
--
-- J'avais raccourci cette liste en portant l'ecran, et les LUMIERES de survol
-- en etaient tombees. Elles ne se decodaient donc qu'au premier passage de la
-- souris sur une carte — un a-coup par carte, les cinq premieres fois. Meme
-- chose pour les cartes de classe et d'art de combat, absentes elles aussi.
--
-- Elles sont grosses (jusqu'a 796 x 1080), mais ce sont exactement les images
-- que le joueur rencontre EN PREMIER : les trois ecrans de choix. Les 39 fonds
-- plein ecran, eux, restent a la demande — c'est 105 Mo qu'on ne charge pas
-- pour rien.
local WARM = {
    "ark_perso_inventaire", "ark_perso_f3_fondjaune",
    "ark_perso_nature", "ark_perso_kg", "ark_perso_clan", "ark_perso_classe", "ark_perso_art",
    "ark_perso_ermite", "ark_perso_heritage",
    "ark_perso_inventaire_exit", "ark_perso_back", "ark_perso_slot_spell", "ark_perso_lvl",
    "ark_perso_nature_change", "ark_perso_reset", "ark_perso_bouton", "ark_perso_chakra",
    "ark_perso_pop_up_upgrade", "ark_perso_popup_ameliorer_vector_1",
    "ark_perso_popup_ameliorer_rectangle_95", "ark_perso_popup_ameliorer_rectangle_97",
    "ark_perso_popup", "ark_perso_popup_ameliorer_rouge", "ark_perso_popup_ameliorer_vert",
    "ark_perso_classe_spellslot", "ark_perso_clan_slot_clan", "ark_perso_kg_slot_kg",
    -- les cartes de nature, et leur lumiere de survol
    "ark_perso_katon", "ark_perso_raiton", "ark_perso_futon", "ark_perso_suiton", "ark_perso_doton",
    "ark_perso_light_light_katon", "ark_perso_light_light_raiton", "ark_perso_light_light_futon",
    "ark_perso_light_light_suiton", "ark_perso_light_light_doton",
    -- les cartes de classe, et leur lumiere
    "ark_perso_classe_eclaireur", "ark_perso_classe_medecin",
    "ark_perso_classe_combattant", "ark_perso_classe_cuirase",
    "ark_perso_classe_light_light_eclaireur", "ark_perso_classe_light_light_medecin",
    "ark_perso_classe_light_light_combattant", "ark_perso_classe_light_light_cuirasse",
    -- l'art de combat : son fond de choix, ses deux cartes, ses deux lumieres
    "ark_perso_art_artdecombat_background",
    "ark_perso_art_taijutsu_card", "ark_perso_art_kenjutsu_card",
    "ark_perso_art_light_taijutsu", "ark_perso_art_light_kenjutsu",
    -- le Bukijutsu (12/12/2026), troisieme art
    "ark_perso_art_bukijutsu_card", "ark_perso_art_light_bukijutsu",
}
hook.Add("InitPostEntity", "ArkPerso_Warm", function()
    -- LES POLICES SE BATISSENT AU CHARGEMENT, PAS A L'OUVERTURE.
    --
    -- surface.CreateFont sur dix polices au moment ou l'ecran apparait, c'est
    -- l'a-coup de la premiere image. Le createur le fait deja au chargement ;
    -- on s'aligne. Le hook de redimensionnement les refait ensuite tout seul.
    Rescale()

    timer.Simple(6, function()
        local i = 0
        timer.Create("ArkPerso_WarmQueue", 0.15, math.ceil(#WARM / 2), function()
            for _ = 1, 2 do
                i = i + 1
                if WARM[i] then M(WARM[i]) end
            end
        end)
    end)
end)

concommand.Add("ark_personnage", function() ARK_PERSO.Ouvrir() end)

-- LA TOUCHE PASSE PAR LE REGISTRE DU DEPOT, PAS PAR UN HOOK A NOUS.
--
-- ark_keybindings tient la liste des actions et leur touche, et donne au joueur
-- l'ecran pour les changer. S'y declarer, c'est heriter de tout ca ; poser un
-- PlayerBindPress a cote, c'est une touche que personne ne peut reassigner.
--
-- F4 PARCE QUE C'EST LA TOUCHE DE CES ONGLETS. Ils vivaient dans le menu F4
-- avant d'avoir leur ecran : les joueurs y vont deja par reflexe. L'inventaire,
-- lui, part sur I — la lettre qu'il porte partout ailleurs.
local function Declarer()
    if not (ARK_KEYBINDINGS and istable(ARK_KEYBINDINGS.Binds)) then return false end
    for _, b in ipairs(ARK_KEYBINDINGS.Binds) do
        if b.id == "perso_menu" then return true end
    end
    table.insert(ARK_KEYBINDINGS.Binds, {
        id = "perso_menu",
        name = "Ouvrir/Fermer les arbres de techniques",
        default = "f4",
        bypass_focus = true,
        func = function() ARK_PERSO.Ouvrir() end,
    })
    return true
end

-- On ne parie pas sur l'ordre de chargement : si le registre n'est pas encore
-- la, on repasse au demarrage de la carte (lecon de CLAUDE.md sur les tables
-- globales remplies par un autre addon).
if not Declarer() then
    hook.Add("InitPostEntity", "ArkPerso_Touche", function() Declarer() end)
end

