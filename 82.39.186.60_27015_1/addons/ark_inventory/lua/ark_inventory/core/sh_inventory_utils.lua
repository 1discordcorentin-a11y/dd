-- oink.industries
-- lua source: addons/ark_inventory/lua/ark_inventory/core/sh_inventory_utils.lua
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

ITEMS_TABLE      = "ark_items"
INVENTORY_TABLE  = "ark_inventory"

ArkInventoryUtils = {}

function ArkInventoryUtils.IsStackable(itemData)
    if isstring(itemData) and ArkItemConfig then
        itemData = ArkItemConfig[itemData]
    end
    return itemData and itemData.stackable == true
end

-- Moitie PARTAGEE du verrou « objet de boutique ». Elle ne lit que le catalogue,
-- disponible des deux cotes ; le serveur y ajoute les proprietes posees par les
-- panneaux (ArkInventory.IsBoutiqueItem), que le client ne connait pas.
--
-- Elle existe pour qu'une case d'interface cesse de relire `cfg.boutique` a la
-- main : ce champ statique est PLUS ETROIT que la regle reelle, et les 37
-- animaux de compagnie — vendus en gemmes, donc objets de boutique — n'en
-- portent aucun. Une interface qui interroge le mauvais champ propose un geste
-- que le serveur refuse.
function ArkInventoryUtils.IsBoutiqueItemBase(itemID)
    local cfg = isstring(itemID) and ArkItemConfig and ArkItemConfig[itemID]
    if not cfg then return false end
    if cfg.equipable == "animal" then return true end
    -- Exclusivite gemmes du site : posee cote client par la synchro des objets
    -- boutique (ArkShop_SendBoutiqueItems). Cote serveur, le drapeau vit dans les
    -- proprietes et IsBoutiqueItem le lit directement.
    if cfg.lieParNature == true then return true end
    return cfg.boutique == true
end

-- L'ECRAN POSE LA MEME QUESTION QUE LE SERVEUR : cet exemplaire peut-il sortir ?
-- Le filet par objet d'abord, puis la reserve liee du personnage joue, que le
-- serveur envoie (ArkBoutique_Liens) avec son mode : en observation il ne
-- refuse rien, l'ecran ne grise donc rien. `qtySortie` : combien d'exemplaires
-- le geste ferait partir (1 par defaut).
function ArkInventoryUtils.EstLieLocal(itemID, qtySortie)
    if ArkInventoryUtils.IsBoutiqueItemBase(itemID) then return true end
    if not CLIENT then return false end
    local L = ArkBoutique and ArkBoutique.LiensLocaux
    if not (istable(L) and L.actif and istable(L.items) and L.items[itemID]) then return false end
    local inv = ArkInventory and ArkInventory.ClientData
    if not istable(inv) then return true end
    local n = 0
    for _, e in pairs(inv.bag or {}) do
        if istable(e) and e.item == itemID then n = n + (tonumber(e.qty) or 1) end
    end
    for _, id in pairs(inv.equipment or {}) do
        if id == itemID then n = n + 1 end
    end
    if inv.main == itemID then n = n + 1 end
    return n - (tonumber(qtySortie) or 1) < 1
end

-- ON NE RETIRE PAS SON EQUIPEMENT EN COMBAT (demande de Toshi, 18/11/2026).
--
-- « En combat », c'est l'etat que le serveur tient deja : `Ark_InCombat`, pose a
-- chaque coup donne ou recu (EnterCombatMode, sv_damage.lua) et retombe 25 s
-- apres le dernier. Pas de deuxieme etat ici.
--
-- CE QUI EST VERROUILLE : tout ce qui se PORTE. La main (arme, canne) et chaque
-- emplacement d'equipement, cosmetiques compris : un emplacement ajoute plus tard
-- est verrouille d'office. Une seule exception, le KUNAI : c'est une reserve de
-- projectiles que le lancer consomme (ARK_KunaiLaunch), un objet a UTILISER au
-- meme titre qu'une potion, pas une piece qu'on enleve.
--
-- CE QUI NE L'EST PAS : le sac. Les potions et tous les consommables se boivent
-- depuis une case du sac (ArkInventory_ConsumeItem) ; il n'existe pas de barre
-- rapide d'objets dans l'inventaire.
--
-- Le client s'en sert pour griser, le serveur pour refuser
-- (ArkInventory.RefusRetraitEnCombat, sv_inventory_net.lua).
ArkInventoryUtils.LIBRES_EN_COMBAT = { kunai = true }

--- Cet emplacement porte-t-il une piece qu'on ne retire pas en combat ?
--- `typ` : "main", "equip" ou "bag" (la trame de ArkInventory_MoveItem).
function ArkInventoryUtils.SlotVerrouilleEnCombat(typ, slot)
    if typ == "main" then return true end
    if typ ~= "equip" or not isstring(slot) or slot == "" then return false end
    return not ArkInventoryUtils.LIBRES_EN_COMBAT[slot]
end

--- Le verrou s'applique-t-il a ce joueur maintenant ?
--- Cle du panneau `equipement_verrou_combat` : 0 = coupe, 1 = actif (defaut).
function ArkInventoryUtils.VerrouCombatActif(ply)
    if not IsValid(ply) then return false end
    -- Le personnage d'equilibrage s'equipe a tout moment (Slayn, 06/12/2026). Le
    -- serveur decide sur son propre etat (ark_equilibreur) ; le client lit le NWBool
    -- pose par le serveur, seulement pour ne pas griser l'ecran.
    if SERVER then
        if ARK_EquilibrageLibre and ARK_EquilibrageLibre(ply) == true then return false end
    elseif ply:GetNWBool("Ark_PersoEquilibrage", false) then
        return false
    end
    local cle = ARK_E and ARK_E("equipement_verrou_combat")
    if cle ~= nil and (tonumber(cle) or 1) == 0 then return false end
    if ply:GetNWBool("Ark_InCombat", false) == true then return true end
    -- Serveur : le verrou dure `equipement_verrou_duree` (60 s) apres le dernier
    -- coup, au-dela des 25 s du mode combat. Le client ne connait que le mode
    -- combat : entre 25 et 60 s il laisse faire le geste, et le serveur le refuse
    -- avec le temps restant.
    return ArkInventoryUtils.SecondesVerrouRestantes(ply) > 0
end

--- Secondes de verrou restantes apres le dernier coup (serveur ; 0 cote client).
function ArkInventoryUtils.SecondesVerrouRestantes(ply)
    local t = IsValid(ply) and ply.Ark_DernierCoupCombat
    if not t then return 0 end
    local duree = tonumber(ARK_E and ARK_E("equipement_verrou_duree")) or 60
    return math.max(0, t + duree - CurTime())
end

function ArkInventoryUtils.GetStackWeight(itemData, quantity)
    if not itemData or not itemData.weight then return 0 end
    return itemData.weight * (quantity or 1)
end

function ArkInventoryUtils.EmptyItem()
    return {
        item_id = 0,
        name = "Unknown",
        description = "",
        type = "misc",
        weight = 0,
        stackable = true,
        max_stack = 99,
        rarity = "common"
    }
end

