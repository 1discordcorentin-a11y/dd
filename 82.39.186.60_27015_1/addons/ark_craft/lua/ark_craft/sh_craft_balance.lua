-- oink.industries
-- lua source: addons/ark_craft/lua/ark_craft/sh_craft_balance.lua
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

-- ============================================================================
--  ARK_CRAFT — LES RÉGLAGES
--
--  Tout ce qui décide de la difficulté de l'artisanat se règle depuis le
--  panneau d'équilibrage, en jeu, sans redémarrer.
--
--  C'EST UNE EXIGENCE DE LA SPEC, PAS UN CONFORT. Le §12 dit « configurable »
--  au sujet des taux d'échec, et le §13 laisse la place à un ajustement des
--  chances. Un taux d'échec qui oblige à ouvrir un fichier et à relancer le
--  serveur n'est jamais ajusté : on le règle une fois, mal, et on n'y revient
--  pas parce que c'est trop cher à essayer.
--
--  Les valeurs par défaut vivent dans `sh_craft_stations.lua` ; ici on ne fait
--  que les présenter au panneau, avec leurs bornes.
-- ============================================================================

ARK_CRAFT = ARK_CRAFT or {}

local function Declarer()
    if not ARK_EQ or not ARK_EQ.Definitions or not ARK_EQ.Categories then return end
    if ARK_CRAFT.__reglagesDeclares then return end
    ARK_CRAFT.__reglagesDeclares = true

    -- L'onglet, s'il n'existe pas déjà.
    local trouve = false
    for _, c in ipairs(ARK_EQ.Categories) do
        if c.id == "craft" then trouve = true break end
    end
    if not trouve then
        table.insert(ARK_EQ.Categories, {
            id = "craft", name = "Artisanat",
            icon = "icon16/wrench.png", color = Color(220, 170, 90),
        })
    end

    local R = ARK_CRAFT.REGLES

    --  clé interne          défaut          min  max  pas  libellé
    local T = {
        -- Plus de reglage de reussite pour la fabrication : elle ne rate plus
        -- (30/09/2026, voir ARK_CRAFT.REGLES). Seules les ameliorations tirent.
        { "amelioration_t2", R.amelioration[2], 1, 100, 1,
          "Amélioration T1→T2 — réussite (%)" },
        { "amelioration_t3", R.amelioration[3], 1, 100, 1,
          "Amélioration T2→T3 — réussite (%)" },
        { "amelioration_t4", R.amelioration[4], 1, 100, 1,
          "Amélioration T3→T4 — réussite (%)" },

        { "ame_perte_t2",    R.ame_perte[2],  0, 100, 5,
          "Amélioration T2 — ressources perdues sur échec (%)" },
        { "ame_perte_t3",    R.ame_perte[3],  0, 100, 5,
          "Amélioration T3 — ressources perdues sur échec (%)" },
        { "ame_perte_t4",    R.ame_perte[4],  0, 100, 5,
          "Amélioration T4 — ressources perdues sur échec (%)" },

        { "maitrise_pas",    R.maitrise_pas,  1,  50,  1,
          "Maîtrise — niveaux par palier" },
        { "maitrise_max",    R.maitrise_max,  0,  20,  1,
          "Maîtrise — paliers maximum" },
        { "maitrise_gain",   R.maitrise_gain, 0,  20,  1,
          "Maîtrise — réussite gagnée par palier (points)" },
        { "maitrise_perte",  R.maitrise_perte, 0, 20,  1,
          "Maîtrise — perte évitée par palier (points)" },

        { "xp_fabrication",  R.xp_fabrication, 0, 500, 5,
          "Expérience — par fabrication" },
        { "xp_amelioration", R.xp_amelioration, 0, 500, 5,
          "Expérience — par amélioration réussie" },
        { "xp_base",         R.xp_base,      50, 5000, 50,
          "Expérience — seuil du premier niveau" },
        { "xp_croissance",   R.xp_croissance, 0, 2000, 10,
          "Expérience — seuil ajouté à chaque niveau" },

        -- PLUS DE PLAFOND D'INVENTAIRE. Les ressources vivent dans le sac F4,
        -- qui n'a pas de limite de cases ni de pile : le poids ralentit le
        -- joueur, il ne lui refuse rien. Le réglage existait encore ici alors
        -- que plus aucun code ne le lisait — un bouton qu'on tourne et qui ne
        -- fait rien coûte plus cher qu'un bouton absent.
    }

    for _, d in ipairs(T) do
        local cle = "craft_" .. d[1] .. "_lv1"
        if not ARK_EQ.Definitions[cle] then
            ARK_EQ.Definitions[cle] = { d[2], "craft", d[6], d[3], d[4], d[5] }
        end
    end
end

-- Le panneau se construit après les addons : on déclare au chargement si tout
-- est déjà là, et sinon dès qu'il se manifeste.
Declarer()
hook.Add("Initialize", "ARK_Craft_Reglages", Declarer)
hook.Add("InitPostEntity", "ARK_Craft_Reglages", Declarer)

