-- oink.industries
-- lua source: addons/ark_heritages/lua/autorun/sh_zz_heritages.lua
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

-- LES HERITAGES (26 octobre 2026, demande de Slayn).
--
-- Certains arts ne sont ni un clan ni une suite de sub-jutsu isoles : l'Ermite
-- Limace possede sept techniques liees (Katsuyu, mode ermite...) et n'a pas de
-- clan. Ces techniques etaient des sub-jutsu : limitees en places, montees une a
-- une par des suivis du hub, et transmises rouleau par rouleau.
--
-- Un HERITAGE fonctionne comme un clan pour celui qui le porte :
--   · ses techniques s'apprennent et se montent dans un ARBRE (menu F4, onglet
--     Clan — un porteur d'heritage n'a pas de clan), avec les points de
--     competence et selon le grade, sans suivi ni limite de places ;
--   · il se TRANSMET d'un seul parchemin : le porteur le redige depuis son arbre,
--     le successeur qui le lit recoit l'heritage (techniques a apprendre dans
--     l'arbre) et l'ancien porteur le perd, avec ses techniques.
--
-- LES TECHNIQUES RESTENT DES SUB-JUTSU. Leur definition, leur equilibrage, leur
-- execution et leur place dans la barre de combat ne changent pas : elles vivent
-- toujours dans SUB_JUTSU_TREE et ark_sub_jutsu. L'heritage dit seulement QUI peut
-- les apprendre, et COMMENT. Rien d'autre dans le jeu n'a donc a les connaitre.
--
-- AJOUTER UN HERITAGE : une entree dans ARK_HERITAGES_CONFIG ci-dessous. Chaque
-- technique reprend la fiche de SUB_JUTSU_TREE (nom, rang, icone, niveaux, cout en
-- points) ; la config ne dit que le grade requis et le prerequis dans l'arbre.

ARK_HERITAGES_CONFIG = {
    ermite_limace = {
        name        = "Ermite Limace",
        description = "L'art des ermites de Shikkotsu : Katsuyu, ses invocations et le mode ermite.",
        -- Un heritage tient la place du clan : un ninja de clan ne peut pas le recevoir.
        sans_clan   = true,
        -- Porteurs vivants hors personnages d'animation. A la lecture du parchemin,
        -- au-dela de ce nombre, les anciens porteurs perdent l'heritage.
        places      = 1,
        -- Grade requis pour debloquer (meme regle que les arbres de clan) et
        -- prerequis dans l'arbre. Les quatre techniques qui portaient deja un grade
        -- au lancer (talon, bave, Katsuyu, Katsuyu geante) gardent EXACTEMENT ce
        -- grade : sinon on apprendrait une technique impossible a lancer.
        techniques = {
            sub_ermite_limace_talon          = { prereq_grade = "genin" },
            sub_mode_ermite_limace           = { prereq_grade = "chunin",          prereq_jutsu = "sub_ermite_limace_talon" },
            sub_ermite_limace_bave           = { prereq_grade = "chunin",          prereq_jutsu = "sub_ermite_limace_talon" },
            sub_invocation_limace            = { prereq_grade = "kakunin",         prereq_jutsu = "sub_mode_ermite_limace" },
            sub_ermite_limace_katsuyu        = { prereq_grade = "kakunin",         prereq_jutsu = "sub_ermite_limace_bave" },
            sub_katsuyu_symbiose             = { prereq_grade = "tokubetsu_jonin", prereq_jutsu = "sub_invocation_limace" },
            sub_ermite_limace_katsuyu_geante = { prereq_grade = "jonin",           prereq_jutsu = "sub_ermite_limace_katsuyu" },
        },
    },
    -- Ermite Crapaud (27/10/2026) : les cinq techniques du Mont Myoboku, meme regle que
    -- l'Ermite Limace, aux grades qu'elles portent deja au lancer. Le Mode Ermite Crapaud n'en
    -- fait PAS partie : 32 personnages l'avaient deja, il reste une technique ordinaire.
    ermite_crapaud = {
        name        = "Ermite Crapaud",
        description = "L'art des ermites du Mont Myoboku : les crapauds, leurs invocations et le mode ermite.",
        sans_clan   = true,
        places      = 1,
        techniques = {
            sub_ermite_crapaud_huile    = { prereq_grade = "genin" },
            sub_ermite_crapaud_bain     = { prereq_grade = "chunin",          prereq_jutsu = "sub_ermite_crapaud_huile" },
            sub_ermite_crapaud_gamachu  = { prereq_grade = "kakunin",         prereq_jutsu = "sub_ermite_crapaud_bain" },
            sub_ermite_crapaud_chant    = { prereq_grade = "tokubetsu_jonin", prereq_jutsu = "sub_ermite_crapaud_gamachu" },
            sub_ermite_crapaud_gamabunta = { prereq_grade = "jonin",          prereq_jutsu = "sub_ermite_crapaud_gamachu" },
        },
    },
    -- Hiraishin (28/10/2026) : les six techniques du rework Minato, aux grades qu'elles portent
    -- deja au lancer. L'ancienne technique « Hiraishin » (sub_hiraishin) n'en fait PAS partie :
    -- 52 personnages l'avaient deja, elle reste une technique ordinaire.
    hiraishin = {
        name        = "Hiraishin",
        description = "L'art du Dieu de la Foudre : les kunai marques, la teleportation et ses enchainements.",
        sans_clan   = true,
        places      = 1,
        techniques = {
            sub_minato_kunai     = { prereq_grade = "genin" },
            sub_minato_kunai_tp  = { prereq_grade = "genin",           prereq_jutsu = "sub_minato_kunai" },
            sub_minato_eclair    = { prereq_grade = "chunin",          prereq_jutsu = "sub_minato_kunai_tp" },
            sub_minato_etoile    = { prereq_grade = "kakunin",         prereq_jutsu = "sub_minato_eclair" },
            sub_minato_ascension = { prereq_grade = "tokubetsu_jonin", prereq_jutsu = "sub_minato_etoile" },
            sub_minato_tempete   = { prereq_grade = "jonin",           prereq_jutsu = "sub_minato_etoile" },
        },
    },
    -- Ermite Serpent (01/11/2026) : les cinq techniques de la grotte de Ryuchi, aux grades qu'elles portent
    -- deja au lancer. Le Mode Ermite Serpent et la Transformation en serpent geant n'en font PAS partie :
    -- deja portes par des personnages, ils restent des techniques ordinaires.
    ermite_serpent = {
        name        = "Ermite Serpent",
        description = "L'art des ermites de la grotte de Ryuchi : les serpents du corps, Aoda et le senpo des serpents blancs.",
        sans_clan   = true,
        places      = 1,
        techniques = {
            sub_ermite_serpent_bras       = { prereq_grade = "genin" },
            sub_ermite_serpent_aoda       = { prereq_grade = "chunin",          prereq_jutsu = "sub_ermite_serpent_bras" },
            sub_ermite_serpent_puits      = { prereq_grade = "kakunin",         prereq_jutsu = "sub_ermite_serpent_aoda" },
            sub_ermite_serpent_pluie      = { prereq_grade = "tokubetsu_jonin", prereq_jutsu = "sub_ermite_serpent_puits" },
            sub_ermite_serpent_aoda_geant = { prereq_grade = "jonin",           prereq_jutsu = "sub_ermite_serpent_aoda" },
        },
    },
    -- 03/11/2026 (Slayn) : un seul heritier. La transformation est la forme colossale
    -- d'Enma (barre de vie diffusee a tout le serveur) ; elle s'ouvre des tokubetsu jonin, a la demande, pour
    -- que l'heritier (tokubetsu jonin) puisse tout apprendre. Les ~30 porteurs d'avant gardent leurs techniques.
    -- 29/11/2026 (rework d'Enma, demande d'un joueur relayee par Slayn) : cinq techniques, du rang E au rang S. Le
    -- Mode Ermite Singe (E) ouvre l'arbre, puis l'Invocation d'Enma (D, refaite) et l'Enchainement du Singe (C). Le
    -- rang B reste la Poigne du Singe d'origine (02/12 : l'Allonge du Kongonyoi y a ete retiree par Slayn) ; la
    -- Transformation (S) reste telle quelle. Une technique deja apprise le reste : un prerequis ne se lit qu'en apprenant
    -- ou en montant un niveau.
    ermite_singe = {
        name        = "Ermite Singe",
        description = "L'art du Roi des Singes : le mode ermite, l'invocation d'Enma au sommet de sa puissance, l'enchaînement du bâton Adamantin, la poigne du singe et la transformation.",
        sans_clan   = true,
        places      = 1,
        techniques = {
            sub_ermite_singe_mode         = { prereq_grade = "genin" },
            sub_invocation_enma           = { prereq_grade = "genin_confirme",  prereq_jutsu = "sub_ermite_singe_mode" },
            sub_ermite_singe_enchainement = { prereq_grade = "chunin",          prereq_jutsu = "sub_invocation_enma" },
            sub_poigne_singe              = { prereq_grade = "kakunin",         prereq_jutsu = "sub_ermite_singe_enchainement" },
            sub_transformation_enma       = { prereq_grade = "tokubetsu_jonin", prereq_jutsu = "sub_poigne_singe" },
        },
    },
    -- 05/11/2026 (Slayn) : Matatabi, les techniques « trame » (sub_trame_*, arbre des sous-jutsus du 05/11).
    -- Memes grades que dans l'arbre, sans chaine de prerequis.
    matatabi = {
        name        = "Matatabi",
        description = "Le chakra du chat a deux queues : souris de feu bleu, queue de chakra, eveil, assaut, chute ecrasante et forme.",
        sans_clan   = true,
        places      = 1,
        techniques = {
            sub_trame_souris = { prereq_grade = "genin" },
            sub_trame_queue  = { prereq_grade = "genin_confirme" },
            sub_trame_eveil  = { prereq_grade = "genin_confirme" },
            sub_trame_assaut = { prereq_grade = "chunin" },
            sub_trame_chute  = { prereq_grade = "tokubetsu_jonin" },
            sub_trame_forme  = { prereq_grade = "jonin" },
        },
    },
    -- 19/11/2026 (Slayn : « c'est mal trié, on va transformer ça en héritage ») : le clan Jugo n'avait AUCUN arbre,
    -- ses trois techniques étaient des sub-jutsu réservés au clan. Elles deviennent un héritage. Héritier :
    -- un seul porteur, clan retiré pour porter l'héritage. Les anciens porteurs gardent leurs
    -- techniques, et les membres du clan Jugo gardent le droit de les lancer (ARK_CLAN_JUGO.IsWhitelisted).
    jugo = {
        name        = "Jûgo",
        description = "L'énergie naturelle du clan Jûgo : transfert de cellules de régénération, poing hache et propulseurs de chakra.",
        sans_clan   = true,
        places      = 1,
        techniques = {
            sub_transfert_cellules_regen = { prereq_grade = "genin" },
            sub_poing_hache_destructeur  = { prereq_grade = "chunin",  prereq_jutsu = "sub_transfert_cellules_regen" },
            sub_propulseurs_chakra       = { prereq_grade = "kakunin", prereq_jutsu = "sub_poing_hache_destructeur" },
        },
    },
    -- 05/12/2026 : Saiken, le bijū a six queues (kit de Toshi, addon ark_saiken). Memes regles que Matatabi : grades
    -- seuls, sans chaine. `transmission = "fuinjutsu"` : il ne passe PAS au parchemin ; un bijū change d'hote par
    -- le scellement (ark_fuinjutsu/sv_arkaia.lua), qui retire l'heritage a l'ancien porteur et le donne au nouveau.
    saiken = {
        name         = "Saiken",
        description  = "Le chakra de la limace a six queues : manteau de bave, bulles explosives, bulle-prison, corps liquide, gueule de Saiken et forme complète.",
        sans_clan    = true,
        places       = 1,
        transmission = "fuinjutsu",
        techniques = {
            sub_saiken_manteau = { prereq_grade = "genin_confirme" },
            sub_saiken_bulles  = { prereq_grade = "genin" },
            sub_saiken_prison  = { prereq_grade = "chunin" },
            sub_saiken_liquide = { prereq_grade = "kakunin" },
            sub_saiken_gueule  = { prereq_grade = "tokubetsu_jonin" },
            sub_saiken_forme   = { prereq_grade = "jonin" },
        },
    },
    -- 20/12/2026 (Toshi : « fais en sorte que ça devienne des héritages ») : Shukaku, Isobu et Kurama n'avaient pas
    -- d'heritage, leurs techniques se donnaient par le staff, et le sceau classique ne pouvait pas les sceller dans un
    -- joueur (seule la statue les prenait). Memes regles que Saiken : un seul hote, transmis par le scellement. Grades
    -- tires du rang (reglables au panel, `<technique>_prereq_grade`). Hors heritage : les auras PvP (meme technique,
    -- version PvP) et le Chakra Supplementaire de Kurama (cache de l'arbre).
    shukaku = {
        name         = "Shukaku",
        description  = "Le chakra du tanuki a une queue : aura bestiale, griffe, rugissement, bras de chakra, transformation partielle, main de sable et forme complète.",
        sans_clan    = true,
        places       = 1,
        transmission = "fuinjutsu",
        techniques = {
            sub_shukaku_aura_bestiale            = { prereq_grade = "genin" },
            sub_shukaku_griffe_chakra            = { prereq_grade = "genin_confirme" },
            sub_shukaku_rugissement              = { prereq_grade = "chunin" },
            sub_shukaku_bras_biju                = { prereq_grade = "kakunin" },
            sub_shukaku_transformation_partielle = { prereq_grade = "tokubetsu_jonin" },
            sub_shukaku_hand                     = { prereq_grade = "jonin" },
            sub_shukaku_invoc                    = { prereq_grade = "jonin" },
        },
    },
    isobu = {
        name         = "Isobu",
        description  = "Le chakra de la tortue a trois queues : aura, bulle protectrice, chute de la carapace, transformation partielle et forme complète.",
        sans_clan    = true,
        places       = 1,
        transmission = "fuinjutsu",
        techniques = {
            sub_isobu_aura_chakra              = { prereq_grade = "genin" },
            sub_isobu_bulle_protectrice        = { prereq_grade = "chunin" },
            sub_sanbi_carapace_abyssale        = { prereq_grade = "kakunin" },
            sub_isobu_transformation_partielle = { prereq_grade = "tokubetsu_jonin" },
            sub_isobu_invoc                    = { prereq_grade = "jonin" },
        },
    },
    kurama = {
        name         = "Kurama",
        description  = "Le chakra du renard a neuf queues : la transformation complète.",
        sans_clan    = true,
        places       = 1,
        transmission = "fuinjutsu",
        techniques = {
            sub_kurama_transformation = { prereq_grade = "jonin" },
        },
    },
}

ARK_HERITAGE = ARK_HERITAGE or {}
local H = ARK_HERITAGE

-- L'item du parchemin de transmission. Il porte le prefixe des rouleaux : il en a
-- toutes les protections (ni jete, ni detruit, ni vendu), il part au coffre du
-- village a la mort RP de son porteur, et le hub le voit comme un rouleau.
function H.ItemDe(cle) return "ark_scroll_heritage_" .. tostring(cle) end

-- 05/12/2026 : un heritage a `transmission = "fuinjutsu"` (un bijū) ne se redige ni ne se lit au parchemin.
function H.ParParchemin(cle)
    local h = ARK_HERITAGES_CONFIG[cle]
    return h ~= nil and h.transmission ~= "fuinjutsu"
end

-- LA CLE DE TECHNIQUE → SON HERITAGE (ou nil).
local parTechnique
function H.DeTechnique(jutsuKey)
    if not parTechnique then
        parTechnique = {}
        for cle, h in pairs(ARK_HERITAGES_CONFIG) do
            for k in pairs(h.techniques or {}) do parTechnique[k] = cle end
        end
    end
    local cle = parTechnique[jutsuKey]
    return cle and ARK_HERITAGES_CONFIG[cle] or nil, cle
end

-- LE PANEL D'EQUILIBRAGE PRIME SUR LA REGLE (06/12/2026).
--
-- Haki : « Shuriken demon rang S fuma pas modifiable de rang ». En cherchant les
-- autres cas : le grade d'une technique d'heritage se reglait au panel
-- (`<technique>_prereq_grade`, 34 cles), mais l'arbre prenait TOUJOURS celui de la
-- regle ci-dessus — le reglage ne changeait rien en jeu. Et 9 techniques n'avaient
-- pas de cle du tout (leur fiche de sub-jutsu ne porte pas de grade).
--
-- Desormais : la valeur posee au panel d'abord, la regle ensuite, la fiche en repli.
-- Les memes cles pilotent le cout en points. ARK_EQ.Values n'a que les valeurs
-- POSEES (pas les defauts) ; elle est synchronisee chez le client (ARK_EQ_SyncValues),
-- l'arbre du menu F4 suit donc le serveur.
local function ValeurPanel(k, champ)
    local V = ARK_EQ and ARK_EQ.Values
    return V and V[k .. "_" .. champ]
end

-- Le grade qui s'applique a une technique d'heritage : celui de l'apprentissage
-- (sv_heritages), du lancer (Saiken, Matatabi : ils lisent l'arbre) et du catalogue du hub.
function H.GradeDe(k, regle, s)
    if not regle then
        local h = H.DeTechnique(k)
        regle = h and h.techniques[k] or {}
    end
    s = s or (istable(SUB_JUTSU_TREE) and SUB_JUTSU_TREE[k]) or {}
    local g = ValeurPanel(k, "prereq_grade")
    if isstring(g) and g ~= "" then return g end
    return regle.prereq_grade or s.prereq_grade
end

-- L'ARBRE, AU FORMAT DES ARBRES DE CLAN (name, rank, max_level, prereq_*, cout,
-- icon, levels), batI a la demande depuis SUB_JUTSU_TREE.
--
-- A LA DEMANDE, ET PAS AU CHARGEMENT : ce fichier peut se charger avant les
-- sub-jutsu (ordre alphabetique des autorun, tous addons confondus). Tant que
-- SUB_JUTSU_TREE manque, on rend nil SANS memoriser : la lecture suivante reessaie.
local function Remplir(e, k, regle, s, h)
    e.name             = s.name
    e.rank             = s.rank
    e.max_level        = s.max_level or 1
    e.icon             = s.icon
    e.levels           = s.levels
    e.description      = s.description
    e.category         = h.name
    e.skill_point_cost = tonumber(ValeurPanel(k, "skill_point_cost")) or regle.skill_point_cost or s.skill_point_cost or 1
    e.prereq_grade     = H.GradeDe(k, regle, s)
    e.prereq_jutsu     = regle.prereq_jutsu
    return e
end

local function Construire(cle)
    local h = ARK_HERITAGES_CONFIG[cle]
    if not h or not istable(SUB_JUTSU_TREE) then return nil end
    local arbre, n = {}, 0
    for k, regle in pairs(h.techniques or {}) do
        local s = SUB_JUTSU_TREE[k]
        if istable(s) then
            arbre[k] = Remplir({}, k, regle, s, h)
            n = n + 1
        end
    end
    if n == 0 then return nil end
    return arbre
end

-- ARK_HERITAGES[cle].jutsu_tree : la forme que lit le menu F4 (voir
-- ark_personnage/sh_perso_arbres.lua, SOURCES.heritage).
ARK_HERITAGES = ARK_HERITAGES or {}
for cle, h in pairs(ARK_HERITAGES_CONFIG) do
    ARK_HERITAGES[cle] = setmetatable({ name = h.name, description = h.description, cle = cle }, {
        __index = function(t, champ)
            if champ ~= "jutsu_tree" then return nil end
            local arbre = Construire(cle)
            if arbre then rawset(t, "jutsu_tree", arbre) end
            return arbre
        end,
    })
end

function H.Arbre(cle)
    local h = ARK_HERITAGES[cle]
    return h and h.jutsu_tree or nil
end

-- L'ARBRE SUIT LE PANEL A CHAUD (06/12/2026). Une fois bati, il restait tel quel
-- jusqu'au redemarrage : un grade, un rang, un cout ou un niveau max regle au
-- panel n'y entrait jamais. A chaque rechargement des reglages, on remet ses
-- entrees a jour EN PLACE : le menu F4 (ARK_ARBRES) garde des references vers
-- elles, une table neuve lui resterait invisible. Puis on vide le cache du menu
-- (l'ordre des noeuds depend du rang).
function H.Actualiser()
    if not istable(SUB_JUTSU_TREE) then return end
    for cle, t in pairs(ARK_HERITAGES) do
        local arbre, h = rawget(t, "jutsu_tree"), ARK_HERITAGES_CONFIG[cle]
        if arbre and h then
            for k, e in pairs(arbre) do
                local regle, s = h.techniques[k], SUB_JUTSU_TREE[k]
                if regle and istable(s) then Remplir(e, k, regle, s, h) end
            end
        end
    end
    if ARK_ARBRES and ARK_ARBRES.Oublier then ARK_ARBRES.Oublier() end
end

-- LES 9 TECHNIQUES SANS REGLAGE DE GRADE (06/12/2026). Leur fiche de sub-jutsu n'a
-- pas de grade, donc le panel n'en proposait pas. On ne lui en ajoute pas : ce
-- serait un grade exige AU LANCER pour quiconque l'a hors heritage. On declare
-- plutot au panel une cle `<technique>_prereq_grade` sans reference d'arbre, lue
-- seulement par H.GradeDe ; son defaut est le grade de la regle. Avant l'export
-- (InitPostEntity + 30 s, ark_balance).
local function DeclarerGrades()
    if not (ARK_EQ and ARK_EQ.Definitions and ARK_EQ.GRADE_OPTIONS and istable(SUB_JUTSU_TREE)) then return end
    for _, h in pairs(ARK_HERITAGES_CONFIG) do
        for k, regle in pairs(h.techniques or {}) do
            local s, cleEq = SUB_JUTSU_TREE[k], k .. "_prereq_grade"
            if istable(s) and isstring(regle.prereq_grade) and not ARK_EQ.Definitions[cleEq] then
                -- La categorie des autres reglages de la technique : le panel la range sur sa fiche.
                local voisine = ARK_EQ.Definitions[k .. "_rank"] or ARK_EQ.Definitions[k .. "_max_level"]
                local cat = (voisine and voisine[2]) or "sub_jutsu"
                ARK_EQ.Definitions[cleEq] = { regle.prereq_grade, cat, tostring(s.name or k) .. " — Grade requis", 0, 0, 0, ARK_EQ.GRADE_OPTIONS }
            end
        end
    end
end

if SERVER then
    hook.Add("InitPostEntity", "ARK_Heritage_DeclarerGrades", DeclarerGrades)
    hook.Add("ARK_EQ_Refreshed", "ARK_Heritage_DeclarerGrades", function() DeclarerGrades() H.Actualiser() end)
    hook.Add("ARK_BalanceReloaded", "ARK_Heritage_Actualiser", function() H.Actualiser() end)
    hook.Add("ARK_EQ_ServerValueChanged", "ARK_Heritage_Actualiser", function() H.Actualiser() end)
else
    hook.Add("ARK_EQ_ValuesSynced", "ARK_Heritage_Actualiser", function() H.Actualiser() end)
end

-- « aucun », « none », « Aucun clan » : autant d'ecritures d'un personnage sans clan.
function H.SansClan(clan)
    clan = string.lower(string.Trim(tostring(clan or "")))
    return clan == "" or clan == "aucun" or clan == "aucun clan" or clan == "none" or clan == "sans clan"
end

-- ── L'ITEM DU PARCHEMIN ────────────────────────────────────────────────────
local function DeclarerItems()
    if not ArkItemConfig then return end
    for cle, h in pairs(ARK_HERITAGES_CONFIG) do
        local id = H.ItemDe(cle)
        if not ArkItemConfig[id] then
            ArkItemConfig[id] = {
                name            = "Parchemin de l'héritage — " .. h.name,
                description     = "Le parchemin de transmission de l'héritage " .. h.name
                    .. ". Celui qui le lit en devient l'héritier : il en apprend les techniques dans son arbre (F4, onglet Clan), "
                    .. "et l'ancien porteur le perd.",
                weight          = 0.5,
                rarity          = "legendaire",
                equipable       = false,
                stackable       = false,
                consommable     = false,
                scroll          = true,
                scroll_heritage = cle,
                no_drop         = true,
                no_destroy      = true,
                no_sell         = true,
                model           = "models/arkaia/slayn/687/scrolls/heaven scroll/heaven scroll.mdl",
                price           = 0,
            }
        end
    end
end
DeclarerItems()
hook.Add("InitPostEntity", "ARK_Heritage_Items", DeclarerItems)

