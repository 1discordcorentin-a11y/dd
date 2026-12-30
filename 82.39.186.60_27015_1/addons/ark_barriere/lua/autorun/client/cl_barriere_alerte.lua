-- oink.industries
-- lua source: addons/ark_barriere/lua/autorun/client/cl_barriere_alerte.lua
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

-- Affichage de l'alerte de barriere.
--
-- Elle emprunte la feuille et le son de la cloche du village : quand la
-- barriere signale une intrusion, le village l'apprend exactement comme si
-- quelqu'un avait sonne la cloche — pas par une vignette dans un coin.
--
-- Le serveur n'envoie ce message QU'AUX defenseurs (bon village, grade
-- suffisant) : recevoir ce message est deja la preuve d'en avoir le droit.
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

net.Receive("ARK_Barriere_Alerte", function()
    local title   = net.ReadString()
    local label   = net.ReadString()
    local message = net.ReadString()

    -- ark_faction_bell fournit la feuille. S'il manque (addon retire), on ne
    -- laisse pas l'alerte muette : repli sur la notification standard.
    if not (ARK_ANNONCE and ARK_ANNONCE.Push) then
        if ARK_ShowLocalNotification then
            ARK_ShowLocalNotification(title, message, "error", 8)
        end
        return
    end

    ARK_ANNONCE.Push({
        title    = title,
        subtitle = label ~= "" and label or "Intrusion signalée",
        message  = message,
        theme    = ARK_ANNONCE.THEME_ALERTE,
        -- Une barriere n'occupe JAMAIS plus d'une feuille : une nouvelle alerte
        -- remplace la precedente au lieu de s'ajouter dessous. Le regroupement
        -- serveur limite deja la cadence, ceci est le filet cote affichage —
        -- deux villages attaques en meme temps restent lisibles, chacun gardant
        -- sa feuille, mais aucun ne peut recouvrir l'ecran a lui seul.
        key      = "barriere:" .. title,
    })
end)

