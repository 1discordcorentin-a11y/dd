-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_nv2/sh_portee_sons.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- NATURES V2 : LA PORTEE DES SONS SUIT LA TAILLE DE LA TECHNIQUE.
--
-- Slayn, 06/12/2026 : « j'espère qu'on entend quand même à une certaine distance
-- certains sons [...] la vue des autres, on a l'impression de plus entendre de son
-- parfois [...] il y a certaines techniques qui sont quand même assez grosses [...]
-- au niveau des sons, il faut que ce soit adapté »
--
-- COMMENT UN SON DU SERVEUR ARRIVE AUX AUTRES JOUEURS (moteur Source) :
--   · sound.Play et EmitSound, cote serveur, partent a tous les joueurs dont
--     l'oreille est a moins de 100 x (niveau - 50) u de la source
--     (CPASAttenuationFilter) : 80 dB = 3 000 u, 90 = 4 000, 100 = 5 000,
--     110 = 6 000, 120 = 7 000, 140 = 9 000. Au-dela, rien n'est envoye ;
--   · le volume baisse en 1/distance : plein volume jusqu'a 36 x 10^((niveau - 60)/20) u
--     (80 dB : 360 u ; 90 : 1 140 ; 100 : 3 600 ; 110 : 11 400), moitie au double.
--     De pres, il reste borne par le volume du son : monter le niveau ne rend pas
--     le son plus fort a cote du lanceur, il le fait porter plus loin ;
--   · une source posee HORS DU MONDE (dans le plafond du ciel, un mur, le sol)
--     n'est envoyee a PERSONNE : le moteur la range dans un groupe de visibilite
--     vide. Les sons poses en hauteur (rugissement du Kirin a +900 u, pluie du
--     Megido a +1 500 u) se taisaient ainsi pres d'un toit ou d'une falaise.
--     N.PosSon les ramene dans le monde.
--
-- LE PLANCHER : chaque son d'une technique porte au moins jusqu'a la distance de
-- son rang. Les niveaux plus hauts deja choisis restent (Kirin 120, Hiden Katon et
-- Hiden Suiton 140). Les signes des mains (mudras) ne sont pas concernes.

local N = ARK_NV2
if not N then return end

-- dB minimum par rang ; H = Hiden (rang S dans l'arbre, mais la plus grosse).
N.SON_PLANCHER = { D = 80, C = 85, B = 90, A = 100, S = 110, H = 120 }

-- [kit/code du sort] = { cle de l'arbre, rang du son }
N.SON_TECHNIQUES = {
    ["katon/d"]            = { "nv2_katon_fil_dragon", "D" },
    ["katon/c"]            = { "nv2_katon_nuee_ardente", "C" },
    ["katon/b"]            = { "nv2_katon_endan", "B" },
    ["katon/a"]            = { "nv2_katon_embrasement", "A" },
    ["katon/s"]            = { "nv2_katon_destruction", "S" },      -- 12/12 : sons du kit deja au-dessus (110 a 120, EmitSound du sort)
    ["katon/hiden"]        = { "nv2_katon_hiden_dragon", "H" },
    ["futon/d"]            = { "nv2_futon_balles_vide", "D" },
    ["futon/c"]            = { "nv2_futon_levitation", "C" },
    ["futon/b"]            = { "nv2_futon_javelot", "B" },
    ["futon/a"]            = { "nv2_futon_point_rupture", "A" },
    ["futon/s"]            = { "nv2_futon_vide_total", "S" },
    ["futon/x"]            = { "nv2_futon_hiden_rasenshuriken", "H" },
    ["raiton/filet"]       = { "nv2_raiton_filet", "D" },
    ["raiton/outil"]       = { "nv2_raiton_outil", "C" },
    ["raiton/eclair"]      = { "nv2_raiton_eclair", "B" },
    ["raiton/tonnerre"]    = { "nv2_raiton_tonnerre", "A" },
    ["raiton/kirin"]       = { "nv2_raiton_kirin", "S" },
    ["suiton/bruine"]      = { "nv2_suiton_bruine", "D" },
    ["suiton/prison"]      = { "nv2_suiton_prison", "C" },
    ["suiton/requin"]      = { "nv2_suiton_requin", "B" },
    ["suiton/miroir"]      = { "nv2_suiton_miroir", "A" },
    ["suiton/megido"]      = { "nv2_suiton_megido", "S" },
    ["suiton/hiden"]       = { "nv2_suiton_hiden_dragon", "H" },
    ["doton/garde"]        = { "nv2_doton_garde", "D" },
    ["doton/pilon"]        = { "nv2_doton_pilon", "C" },
    ["doton/tombes"]       = { "nv2_doton_motte", "B" },
    ["doton/machoires"]    = { "nv2_doton_machoires", "A" },
    ["doton/firmament"]    = { "nv2_doton_firmament", "S" },
    ["doton/hiden"]        = { "nv2_doton_hiden_prison", "H" },
}

-- Distance au-dela de laquelle le moteur n'envoie plus le son (u).
function N.SonPortee(niveau)
    return math.max(0, 100 * ((tonumber(niveau) or 0) - 50))
end

-- Le niveau a jouer : celui demande, releve au plancher du rang de la technique.
function N.NiveauSon(id, niveau)
    niveau = tonumber(niveau) or 75
    local t = N.SON_TECHNIQUES[id]
    local p = t and N.SON_PLANCHER[t[2]]
    if p and niveau < p then return p end
    return niveau
end

-- Une source hors du monde n'est envoyee a personne : on la ramene dans le monde,
-- en descendant d'abord (sources posees haut dans le ciel), puis en montant.
-- util.IsInWorld n'existe que sur le serveur, le seul qui joue ces sons.
function N.PosSon(pos)
    if not (isvector(pos) and util and util.IsInWorld) then return pos end
    if util.IsInWorld(pos) then return pos end
    for k = 1, 40 do
        local p = pos - Vector(0, 0, 100 * k)
        if util.IsInWorld(p) then return p end
    end
    for k = 1, 20 do
        local p = pos + Vector(0, 0, 100 * k)
        if util.IsInWorld(p) then return p end
    end
    return pos
end

-- sound.Play d'une technique : niveau au plancher du rang, source dans le monde.
function N.SonPos(id, chemin, pos, niveau, hauteur, vol)
    sound.Play(chemin, N.PosSon(pos), N.NiveauSon(id, niveau), hauteur or 100, vol or 1)
end

