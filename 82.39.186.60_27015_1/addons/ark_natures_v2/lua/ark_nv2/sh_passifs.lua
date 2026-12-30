-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_nv2/sh_passifs.lua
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

-- NATURES V2 : LES PASSIFS DE NATURE, CE QUI SE REGLE (06/12/2026).
--
-- Demande de l'equilibrage, transmise par Slayn : chaque nature a un passif, et
-- l'equilibrage le regle lui-meme au panel. Valeurs de depart de leur recapitulatif :
--   Katon   au toucher  brulure de la cible ;
--   Raiton  au toucher  chance d'etourdir la cible ;
--   Suiton  au toucher  vol de chakra sur la cible (rien rendu au lanceur depuis le 22/12) ;
--   Doton   au lancer   resistances du lanceur pendant une duree (comme la V1) ;
--   Futon   au lancer   vitesse fixe du lanceur pendant une duree (comme la V1).
--
-- DEUX ETAGES DE REGLAGES :
--   · la NATURE (onglet de la nature au panel) : `nv2_passif_<nature>_actif` (1 = oui,
--     0 = coupe pour toutes ses techniques) et une valeur par defaut par champ,
--     `nv2_passif_<nature>_<champ>` (declares par sv_passifs.lua) ;
--   · la TECHNIQUE, niveau par niveau : `passif_<effet>_<champ>` dans ses `levels`
--     (seme ici sur chaque technique V2 de la nature, AVANT l'enregistrement ARK_EQ :
--     il parait de lui-meme au panel, sous la technique). -1 = la valeur de la
--     nature ; 0 = passif coupe pour ce niveau ; au-dessus = la valeur du niveau.
--
-- Charge des deux cotes par autorun/!sh_ark_natures_v2_passifs.lua (modes 1 et 2).

local N = ARK_NV2
if not N then return end

-- { champ, defaut de la nature, min, max, pas, libelle, optionnel }
-- `optionnel` : un 0 n'y coupe que sa part (Doton : une resistance a 0 laisse l'autre).
N.PASSIFS = {
    Katon = {
        effet = "brulure", moment = "touche", nom = "brûlure",
        champs = {
            { "chance", 100, 0, 100, 1,   "chance de brûler la cible touchée (%)" },
            { "duree",  3,   0, 15,  0.5, "durée de la brûlure (s)" },
            { "degats", 8,   0, 500, 1,   "dégâts par tic de brûlure" },
        },
        nature = {
            { "intervalle", 1, 0.2, 5, 0.1, "intervalle entre deux tics de brûlure (s)" },
        },
    },
    Raiton = {
        effet = "stun", moment = "touche", nom = "étourdissement",
        champs = {
            { "chance", 25,  0, 100, 1,   "chance d'étourdir la cible touchée (%)" },
            { "duree",  0.5, 0, 5,   0.1, "durée de l'étourdissement (s, avant ténacité)" },
        },
    },
    -- 22/12 : demande de l'equilibreur (« une valeur fixe pour le vol de chakra du Suiton plutot que du
    -- pourcentage »), Slayn : « met leur en place et fait en sorte qu'il puisse choisir dans le panel
    -- equilibrage ». Le mode se choisit sur la nature (nv2_passif_suiton_mode : 1 = fixe, defaut ; 0 = % du max),
    -- la valeur fixe niveau par niveau (passif_chakra_fixe, semee 10/15/20/25/30). pct et fixe ne coupent pas le
    -- passif a 0 (7e champ) : seul celui du mode choisi compte.
    Suiton = {
        effet = "chakra", moment = "touche", nom = "vol de chakra",
        champs = {
            { "chance", 100, 0, 100, 1,   "chance de retirer du chakra à la cible touchée (%)" },
            { "pct",    5,   0, 100, 0.5, "chakra retiré à la cible, en % de son chakra max (mode 0 = pourcentage ; rien rendu au lanceur)", true },
            { "fixe",   15,  0, 2000, 1,  "chakra retiré par cible touchée, valeur fixe (mode 1 = fixe ; rien rendu au lanceur)", true,
              { 10, 15, 20, 25, 30 } },
        },
        nature = {
            { "mode", 1, 0, 1, 1, "vol de chakra du passif, mode (1 = valeur fixe, 0 = % du chakra max de la cible)" },
        },
    },
    Doton = {
        effet = "resistance", moment = "lancer", nom = "résistance",
        champs = {
            { "physique", 10, 0, 90, 1,   "résistance aux dégâts physiques du lanceur (%)", true },
            { "jutsu",    10, 0, 90, 1,   "résistance aux techniques du lanceur (%)", true },
            { "duree",    5,  0, 60, 0.5, "durée de la résistance après le lancer (s)" },
        },
    },
    Futon = {
        effet = "vitesse", moment = "lancer", nom = "vitesse",
        champs = {
            { "valeur", 60, 0, 500, 5,   "vitesse ajoutée au lanceur (unités/s, 5 au moins)" },
            { "duree",  3,  0, 30,  0.5, "durée du bonus de vitesse après le lancer (s)" },
        },
    },
}

--- Cle d'un champ dans les niveaux d'une technique : passif_<effet>_<champ>.
function N.ClePassifNiveau(nature, champ)
    local def = N.PASSIFS[nature]
    return def and ("passif_" .. def.effet .. "_" .. champ) or nil
end

--- Cle d'un reglage de la nature au panel : nv2_passif_<nature>_<champ> (champ « actif » compris).
function N.ClePassifNature(nature, champ)
    return "nv2_passif_" .. string.lower(nature) .. "_" .. champ
end

-- Libelles et bornes des champs de niveau, pour le panel (lus par ARK_EQ.RegisterTree :
-- ARK_EQ.LibellesStats / ARK_EQ.BornesStats). Ecrits AVANT l'enregistrement des arbres.
ARK_EQ = ARK_EQ or {}
ARK_EQ.LibellesStats = ARK_EQ.LibellesStats or {}
ARK_EQ.BornesStats = ARK_EQ.BornesStats or {}
for nature, def in pairs(N.PASSIFS) do
    for _, c in ipairs(def.champs) do
        local cle = N.ClePassifNiveau(nature, c[1])
        ARK_EQ.LibellesStats[cle] = string.format("Passif %s : %s · -1 = valeur de la nature, 0 = coupé", nature, c[6])
        ARK_EQ.BornesStats[cle] = { -1, c[4], c[5] }
    end
end

-- 08/12 (equipe equilibrage : « le stun sur le panel et en jeu pour le raiton a pas l'air correct ») : la CHUTE du kit
-- Raiton (cible jetee au sol et immobilisee, ARK_CC « root » : elle peut encore frapper et lancer ; 3,3 s a chaque coup
-- qui la renverse) n'avait aucune cle au panel, qui ne montrait que le passif (etourdissement au hasard). La voici, par
-- niveau : -1 = valeur du kit (3,3 s), sinon la duree voulue, bornee a 1,3 .. 6 s (l'anim au sol puis 1 s de releve).
-- Lue par raccords/sv_raiton.lua (E.Config -> cfg.chute) puis par la Reaction de ces 4 techniques. Pas le Filet : sa
-- saisie est une traction de duree fixe, pas une chute.
N.CHUTE_RAITON = { nv2_raiton_eclair = true, nv2_raiton_kirin = true, nv2_raiton_outil = true, nv2_raiton_tonnerre = true }
ARK_EQ.LibellesStats.chute_duree = "Chute : cible au sol et immobilisée (racine : elle peut encore lancer), en s · -1 = valeur du kit (3,3 s), sinon 1,3 à 6"
ARK_EQ.BornesStats.chute_duree = { -1, 6, 0.1 }

--- Seme les champs du passif (-1 = valeur de la nature) dans chaque niveau des
--- techniques V2 de chaque nature. Une valeur deja ecrite dans l'arbre est gardee.
local function Semer(arbres)
    if not istable(arbres) then return end
    for cle in pairs(N.CHUTE_RAITON) do
        local e = istable(arbres.Raiton) and arbres.Raiton[cle]
        if istable(e) and istable(e.levels) then
            for _, niv in pairs(e.levels) do
                if istable(niv) and niv.chute_duree == nil then niv.chute_duree = -1 end
            end
        end
    end
    for nature, def in pairs(N.PASSIFS) do
        for cle, e in pairs(arbres[nature] or {}) do
            if N.EstV2(cle) and istable(e) and istable(e.levels) then
                for lv, niv in pairs(e.levels) do
                    if istable(niv) then
                        for _, c in ipairs(def.champs) do
                            local k = N.ClePassifNiveau(nature, c[1])
                            -- 8e champ : une valeur de depart par niveau (vol fixe du Suiton, 22/12)
                            if niv[k] == nil then niv[k] = (istable(c[8]) and c[8][lv]) or -1 end
                        end
                    end
                end
            end
        end
    end
end
N.SemerPassifs = Semer

-- N.Declarer range les techniques V2 dans les arbres juste avant ARK_EQ.RegisterTree
-- (ark_jutsu_nature/lua/config/sh_jutsu_config.lua) : on seme a sa suite.
if N.Declarer ~= N._DeclarerPassifs then
    local base = N.Declarer
    N._DeclarerPassifs = function(arbres)
        base(arbres)
        if N.MODE >= 1 then Semer(arbres) end
    end
    N.Declarer = N._DeclarerPassifs
end

