-- oink.industries
-- lua source: addons/ark_hdv/lua/ark_hdv/cl_hdv_tooltip.lua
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

-- ═══════════════════════════════════════════════════════════════════════════
-- INFOBULLE DE L'HÔTEL DES VENTES
-- ═══════════════════════════════════════════════════════════════════════════
--
-- Elle délègue entièrement à ArkInventory.ItemCard, la fiche partagée avec
-- l'inventaire et les coffres, et n'ajoute que ce qui est propre à une
-- annonce : prix demandé, vendeur, expiration, références de marché.
--
-- L'ancienne version était un second affichage complet, avec ses propres
-- polices, sa mise en page et ses libellés. Trois défauts en découlaient :
--
--  · les icônes ne s'affichaient JAMAIS — Material("materials/" .. cfg.icon)
--    alors que Material() préfixe déjà « materials/ » ;
--  · le halo de rareté appelait surface.DrawRect, qui REMPLIT : cinq passes
--    empilées noyaient la fiche sous 38 % d'aplat coloré, illisible (et sur
--    les quatre raretés, pas seulement le doré) ;
--  · vgui.Create + MakePopup() rallumait la souris désactivée juste avant, si
--    bien que l'infobulle volait le curseur à la carte qui l'avait ouverte,
--    la faisant clignoter sans fin sur la dernière colonne.
--
-- La fiche partagée n'a aucun de ces défauts : elle se dessine dans
-- PostRenderVGUI, sans panneau, donc sans vol de curseur ni découpage.

ArkHDV = ArkHDV or {}

local function Carte()
    return ArkInventory and ArkInventory.ItemCard
end

-- Ce que l'infobulle affiche en plus quand elle est ouverte depuis une annonce.
local function BlocAnnonce(annonce, itemID)
    return function(fiche, CARD)
        local C = CARD.Couleurs
        local P = CARD.Polices
        local cfg = ArkItemConfig and ArkItemConfig[itemID]

        if annonce and annonce.price then
            CARD.Trait(fiche)

            local col, suffixe = C.TEXTE, ""
            if cfg and cfg.price and cfg.price > 0 then
                -- Comparer le prix demandé à la valeur de référence évite d'aller
                -- ouvrir la boutique dans un autre menu pour savoir si l'annonce
                -- est correcte.
                local ecart = math.Round((annonce.price / cfg.price - 1) * 100)
                if ecart > 0 then
                    col, suffixe = C.MALUS, string.format("  (+%d %%)", ecart)
                elseif ecart < 0 then
                    col, suffixe = C.BONUS, string.format("  (%d %%)", ecart)
                else
                    col, suffixe = C.BONUS, "  (au prix)"
                end
            end

            CARD.Paire(fiche, "Prix demandé",
                CARD.Ryos(annonce.price) .. " ryos" .. suffixe, C.GRIS, col, P.TEXTE)

            if annonce.amount and annonce.amount > 1 then
                CARD.Paire(fiche, "Quantité", "x" .. annonce.amount, C.GRIS, C.TEXTE, P.PETIT)
                CARD.Paire(fiche, "Prix unitaire",
                    CARD.Ryos(math.floor(annonce.price / annonce.amount)) .. " ryos",
                    C.GRIS, C.TEXTE, P.PETIT)
            end
            if annonce.char_name and annonce.char_name ~= "" then
                CARD.Paire(fiche, "Vendeur", annonce.char_name, C.GRIS, C.TEXTE, P.PETIT)
            end
            if annonce.expires_at and annonce.expires_at > 0 then
                CARD.Paire(fiche, "Expire dans",
                    ArkHDV.FormatTimeRemaining(annonce.expires_at - os.time()),
                    C.GRIS, C.GRIS, P.PETIT)
            end
        end

        -- Références de marché. Demandées au survol, elles arrivent après coup :
        -- ArkHDV.RafraichirInfobulle reconstruit alors la fiche.
        local marche = ArkHDV.ClientData and ArkHDV.ClientData.Stats
            and ArkHDV.ClientData.Stats[itemID]
        if marche and marche.avg_price and marche.avg_price > 0 then
            CARD.Trait(fiche)
            CARD.Paire(fiche, "Moyenne hôtel des ventes",
                CARD.Ryos(marche.avg_price) .. " ryos", C.GRIS, C.SLOT, P.PETIT)
            CARD.Paire(fiche, "Ventes (7 jours)",
                tostring(marche.total_sales or 0), C.GRIS, C.TEXTE, P.PETIT)
        end
    end
end

-- État de l'infobulle en cours, pour pouvoir la reconstruire quand les
-- statistiques de marché arrivent du serveur.
local courant = nil

function ArkHDV.ShowTooltip(source, itemID, posX, posY, annonce)
    if not ArkHDV.Config.TOOLTIP_ENABLED then return end

    local CARD = Carte()
    if not CARD or not CARD.Afficher then return end
    if not (ArkItemConfig and ArkItemConfig[itemID]) then return end

    courant = { source = source, itemID = itemID, annonce = annonce }

    CARD.Afficher(itemID, (annonce and annonce.amount) or 1, source, BlocAnnonce(annonce, itemID))
end

function ArkHDV.HideTooltip(source)
    local CARD = Carte()
    if CARD and CARD.Cacher then CARD.Cacher(source) end
    if not source or (courant and courant.source == source) then courant = nil end
end

-- Appelée à la réception des statistiques de marché : seule la fiche est
-- reconstruite, pas le panneau. Reconstruire toute la vue faisait disparaître
-- l'infobulle sous le curseur au moment précis où elle allait s'enrichir.
function ArkHDV.RafraichirInfobulle(itemID)
    if not courant then return end
    if itemID and courant.itemID ~= itemID then return end
    if courant.source and not IsValid(courant.source) then courant = nil return end

    ArkHDV.ShowTooltip(courant.source, courant.itemID, nil, nil, courant.annonce)
end

