-- oink.industries
-- lua source: addons/ark_qte/lua/autorun/client/cl_ark_qte_demo.lua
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
--  ARK_QTE — commandes de démo / test (client, aucun impact gameplay)
--    ark_qte_test [type] [difficulté]   type : ring | bar | sequence | mash | mixed
--    ark_qte_demo_medical               réplique la maquette "antibiotique"
-- ============================================================================

if SERVER then return end

--- Le rapport en console, pour la mise au point.
---
--- UN ABANDON NE S'IMPRIME PLUS. Fermer la fenetre est le geste le plus courant
--- pendant un essai, et il ne dit rien : dix lignes de zeros dans la console
--- pour « j'ai appuye sur ECHAP ». On ne rapporte que les parties JOUEES.
local function printResult(res)
    if res.aborted then return end

    print("[ARK_QTE] ----- RESULTAT -----")
    print("  succes    : " .. tostring(res.success))
    print("  grade     : " .. res.grade)
    print("  precision : " .. math.Round(res.precision * 100) .. "%")
    print(string.format("  detail    : %d parfaits / %d bons / %d rates sur %d",
        res.perfects, res.goods, res.misses, res.rounds))
    print("  score     : " .. res.score .. "   duree : " .. res.duration .. "s")
end

concommand.Add("ark_qte_test", function(_, _, args)
    local ty = args[1] or "mixed"
    ARK_QTE.Start({
        title      = "SYSTEME QTE ARKAIA",
        subtitle   = "MODE ENTRAINEMENT",
        rounds     = 6,
        types      = ty,
        difficulty = tonumber(args[2]) or 2,
        onFinish   = printResult,
    })
end)

local function StartMedicalDemo()
    ARK_QTE.Start({
        title      = "APPLIQUER ANTIBIOTIQUE",
        subtitle   = "CIBLEZ LE MARQUEUR",
        rounds     = 10,
        types      = "ring",
        difficulty = 2,
        passRatio  = 0.6,
        cancelKey  = KEY_F10,   -- F10 referme (le panel a le focus clavier)
        onFinish   = printResult,
    })
end

concommand.Add("ark_qte_demo_medical", StartMedicalDemo)

-- PAS DE RACCOURCI CLAVIER SUR LA DEMO.
--
-- Elle etait sur F10, sans autre garde que « aucun QTE n'est deja ouvert ». Or
-- F10 sert AUSSI a ouvrir le menu du jeu : chaque appui lancait donc une demo
-- medicale par-dessus, aussitot abandonnee, qui recrachait son rapport dans la
-- console. C'est le pave « ----- RESULTAT ----- » a repetition.
--
-- La demo reste accessible par sa commande, `ark_qte_demo_medical` : c'est un
-- outil de mise au point, il se demande, il ne se declenche pas tout seul.

