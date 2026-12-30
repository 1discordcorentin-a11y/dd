-- oink.industries
-- lua source: addons/ark_inventory/lua/ark_inventory/core/sh_inventory_potions.lua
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
--  POTIONS SUR SOI : DIX MINEURES, DIX SUPERIEURES (demande de Toshi, 18/11)
--
--  « Sur soi », c'est ce que le personnage PORTE : le sac, l'equipement et la
--  main (la barre rapide du HUD lit le sac, elle n'a pas de stock a elle). Les
--  coffres, le coffre du village, la banque et le depot ne comptent pas : ils
--  ne sont pas dans cet inventaire, et cette fonction ne les lit jamais.
--
--  Deux plafonds independants, au panneau d'equilibrage (onglet Alchimie) :
--      potions_max_mineures     soin + chakra mineures additionnees
--      potions_max_superieures  soin + chakra superieures additionnees
--  0 = pas de limite.
--
--  UNE SEULE PORTE. Toute entree dans le sac qui peut porter une potion pose la
--  meme question ici (`Place`) : prise dans un coffre, ramassage, fabrication,
--  achat, HDV, encheres, et `ArkInventory.AddItem` lui-meme en dernier filet.
--  Une regle recopiee a la main dans chaque chemin finit toujours par diverger.
--
--  PERSONNE NE PERD RIEN. Un joueur deja au-dessus garde tout ; il ne peut
--  simplement plus en ajouter tant qu'il l'est. La porte rend une PLACE, jamais
--  un ordre de retrait.
--
--  DEUX FAMILLES D'IDENTIFIANTS. Le sac contient `ark_potion_*` : c'est le seul
--  nom qui ait une entree `ArkItemConfig` (sh_craft_f4.lua), et `AddItem`
--  refuse tout objet absent du catalogue. `potion_*` est le nom d'ARTISANAT
--  (recettes, sorties d'etabli), traduit par `ARK_CRAFT.ResVersF4` au moment de
--  l'ajout. On compte quand meme les deux : un sac qui en garderait un sous
--  l'ancien nom serait compte juste au lieu d'offrir dix places de plus.
-- ============================================================================

ArkInventory = ArkInventory or {}

local P = {}
ArkInventory.Potions = P

P.PALIERS = {
    ark_potion_soin_mineure      = "mineure",
    ark_potion_chakra_mineure    = "mineure",
    ark_potion_soin_superieure   = "superieure",
    ark_potion_chakra_superieure = "superieure",

    potion_soin_mineure          = "mineure",
    potion_chakra_mineure        = "mineure",
    potion_soin_superieure       = "superieure",
    potion_chakra_superieure     = "superieure",
}

local CLE = { mineure = "potions_max_mineures", superieure = "potions_max_superieures" }
local NOM = { mineure = "mineures",             superieure = "supérieures" }

--- "mineure", "superieure", ou nil si ce n'est pas une potion plafonnee.
function P.Palier(itemID)
    return P.PALIERS[itemID]
end

--- Le plafond du palier, lu au panneau. 0 = pas de limite.
---
--- SANS PANNEAU, PAS DE LIMITE. Inventer ici un nombre de repli serait une
--- valeur d'equilibrage en dur ; la cle est declaree dans sh_equilibrage, donc
--- ARK_E rend toujours au moins son defaut des que le coeur est charge.
function P.Plafond(palier)
    local cle = CLE[palier]
    if not cle or not isfunction(ARK_E) then return 0 end
    local v = math.floor(tonumber(ARK_E(cle)) or 0)
    if v < 0 then v = 0 end
    return v
end

--- Combien de potions de ce palier le personnage porte : sac + equipement +
--- main. `inv` est la table d'inventaire ({ bag, equipment, main }), celle du
--- serveur comme celle que le client recoit.
function P.Compter(inv, palier)
    if not istable(inv) then return 0 end
    local n = 0
    if istable(inv.bag) then
        for _, e in pairs(inv.bag) do
            if istable(e) and P.PALIERS[e.item] == palier then
                local q = math.floor(tonumber(e.qty) or 1)
                if q > 0 then n = n + q end
            end
        end
    end
    if istable(inv.equipment) then
        for _, id in pairs(inv.equipment) do
            if isstring(id) and P.PALIERS[id] == palier then n = n + 1 end
        end
    end
    if isstring(inv.main) and P.PALIERS[inv.main] == palier then n = n + 1 end
    return n
end

--- La ligne que le joueur lit quand la porte se ferme.
function P.Message(palier)
    return string.format("Tu portes déjà %d potions %s.", P.Plafond(palier), NOM[palier] or palier)
end

--- LA PORTE. Combien des `qty` exemplaires de `itemID` peuvent entrer sur ce
--- personnage, dont l'inventaire porte est `inv`.
---
--- Rend `place` (0..qty) et, seulement si `place < qty`, le message a afficher.
--- Tout ce qui n'est pas une potion plafonnee passe en entier.
function P.Place(inv, itemID, qty)
    qty = math.floor(tonumber(qty) or 0)
    if qty < 0 then qty = 0 end
    local palier = P.PALIERS[itemID]
    if not palier then return qty end

    local max = P.Plafond(palier)
    if max <= 0 then return qty end

    local libre = max - P.Compter(inv, palier)
    if libre >= qty then return qty end
    if libre < 0 then libre = 0 end   -- deja au-dessus : rien n'entre, rien ne sort
    return libre, P.Message(palier)
end

if not SERVER then return end

-- ── Cote serveur : l'inventaire vivant d'un personnage ──────────────────────

--- `ArkInventory.PlacePotions(cid, itemID, qty)` -> place, message
---
--- La meme porte, sur l'inventaire en memoire du personnage. Inventaire pas
--- encore charge : place nulle pour une potion (echec ferme) — les appelants
--- refusent deja ce cas avec leur propre message, d'ou l'absence de texte.
function ArkInventory.PlacePotions(cid, itemID, qty)
    qty = math.floor(tonumber(qty) or 0)
    if qty < 0 then qty = 0 end
    if not P.PALIERS[itemID] then return qty end

    local id = tonumber(cid)
    local inv = id and ArkInventory.Data and ArkInventory.Data[id]
    if not inv or not (ArkInventory.Loaded and ArkInventory.Loaded[id]) then return 0 end
    return P.Place(inv, itemID, qty)
end

-- Une ligne par seconde au plus : « Tout retirer » sur un coffre qui contient
-- six piles de potions ne doit pas en ecrire six.
local dernierMot = setmetatable({}, { __mode = "k" })

--- Dit au joueur pourquoi ses potions sont restees ou elles etaient.
function ArkInventory.DirePotions(ply, message)
    if not message or not IsValid(ply) or not ply.ChatPrint then return end
    local t = CurTime()
    if (dernierMot[ply] or 0) > t then return end
    dernierMot[ply] = t + 1
    ply:ChatPrint("❌ " .. message)
end

--- Le staff peut forcer un don au-dessus du plafond : on ne l'en empeche pas,
--- on le lui SIGNALE, une fois le don fait.
function ArkInventory.SignalerPotionsForcees(staff, cid, itemID)
    local palier = P.PALIERS[itemID]
    if not palier then return end
    local max = P.Plafond(palier)
    if max <= 0 then return end
    local id = tonumber(cid)
    local inv = id and ArkInventory.Data and ArkInventory.Data[id]
    local n = P.Compter(inv, palier)
    if n <= max then return end
    local texte = string.format("⚠ Don force : le personnage %s porte maintenant %d potions %s (plafond %d).",
        tostring(cid), n, NOM[palier], max)
    if IsValid(staff) and staff.ChatPrint then staff:ChatPrint(texte) else print("[ArkInventory] " .. texte) end
end

