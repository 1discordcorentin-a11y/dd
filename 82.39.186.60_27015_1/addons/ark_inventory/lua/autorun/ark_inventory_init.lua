-- oink.industries
-- lua source: addons/ark_inventory/lua/autorun/ark_inventory_init.lua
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

local originalPrint = _G.print
local function log(message)
    originalPrint(string.format("[ARK - Inventory] %s", message))
end

log("Initialisation...")

-- ===============================================================
-- SELECTION DU MOTEUR COFFRES (ARCHITECTURE-ArkVault §3.6)
-- ===============================================================
-- Moteur coffres : 'legacy' (defaut) ou 'vault'. Basculer = ecrire le fichier
-- data/ark_vault_engine.txt PUIS redemarrage complet. L'entite ark_chest change
-- de forme : un depot a chaud donnerait un etat mixte (piege connu : fichier
-- depose serveur allume = jamais charge -> globals nil).
--
-- POURQUOI un fichier et pas une ConVar : une ConVar n'est pas garantie posee a
-- l'heure de l'autorun (l'addon qui la cree peut charger apres celui-ci), donc
-- sa valeur au moment de ce choix serait un hasard d'ordre de chargement.
--
-- POURQUOI le nom du fichier est ecrit en dur ici alors qu'il vit dans
-- ArkVault.ENGINE_FILE : sh_vault_const.lua n'est pas encore charge — c'est le
-- chargeur qui decide s'il le chargera. Lire la constante ici supposerait de
-- charger le fichier qu'on n'a pas encore choisi de charger. C'est le SEUL
-- endroit du systeme ou dupliquer cette valeur est licite ; partout ailleurs on
-- passe par ArkVault.ENGINE_FILE.
local ENGINE_FILE   = "ark_vault_engine.txt"
local ENGINE_LEGACY = "legacy"
local ENGINE_VAULT  = "vault"

-- Marqueur cote client : premier fichier du bloc vault. Le client ne recoit un
-- .lua que si le SERVEUR a fait AddCSLuaFile dessus. Sa presence dans le cache
-- client EST donc la decision du serveur, transmise sans reseau.
local VAULT_CLIENT_MARKER = "ark_inventory/vault/sh_vault_const.lua"

-- POURQUOI une fonction nommee et pas une expression ternaire : en Lua,
-- `(x == false) and nil or e` ne rend jamais nil et masque les cas faux. Une
-- fonction rend exactement ce qu'elle decide, et chaque branche est visible.
local function resolveEngine()
    if SERVER then
        -- Echec ferme vers le moteur qui tourne : fichier absent, illisible ou
        -- contenu inconnu => on reste sur 'legacy'. On ne bascule JAMAIS vers
        -- 'vault' par accident : la bascule doit etre un acte explicite.
        -- string.lower OBLIGATOIRE, et pas par confort : quatre autres fichiers
        -- relisent ce meme commutateur pour leur propre compte (l'entite
        -- ark_chest shared.lua + init.lua, ark_permaprops/sv_lib.lua,
        -- ark_staff/sv_chest_staff.lua) et le passent tous par string.lower. Sans
        -- lui ici, un fichier contenant « Vault » laisserait CE chargeur en
        -- legacy pendant que l'entite prendrait sa forme vault : etat mixte, le
        -- code legacy appellerait GetChestName() qui n'existerait plus. Les cinq
        -- lecteurs doivent repondre la meme chose au meme fichier.
        local raw = file.Read(ENGINE_FILE, "DATA")
        local wanted = string.lower(string.Trim(raw or ENGINE_LEGACY))
        if wanted ~= ENGINE_VAULT then
            return ENGINE_LEGACY
        end
        return ENGINE_VAULT
    end

    -- PIEGE : file.Read(..., "DATA") cote CLIENT lit le data/ DU CLIENT, pas
    -- celui du serveur. Un client posant ce fichier chez lui choisirait son
    -- propre bloc et se desynchroniserait du serveur (recepteurs net absents ou
    -- en trop). Le client ne decide donc rien : il constate ce que le serveur
    -- lui a envoye.
    if file.Exists(VAULT_CLIENT_MARKER, "LUA") then
        return ENGINE_VAULT
    end
    return ENGINE_LEGACY
end

local engine = resolveEngine()

-- Journalise sur les DEUX realms : une divergence serveur/client (par exemple
-- un AddCSLuaFile manquant) se lit alors directement dans les deux consoles au
-- lieu de se manifester en pannes reseau silencieuses.
log("Moteur coffres : " .. engine)

local InventoryFiles = {

    {path = "ark_inventory/core/sh_inventory_utils.lua", realm = "shared"},
    -- Plafond de potions portees : la porte unique, avant tout ce qui ajoute au sac.
    {path = "ark_inventory/core/sh_inventory_potions.lua", realm = "shared"},
    {path = "ark_inventory/core/sv_inventory_sql.lua", realm = "server"},
    {path = "ark_inventory/core/sv_inventory_core.lua", realm = "server"},
    {path = "ark_inventory/core/cl_inventory_core.lua", realm = "client"},

    {path = "ark_inventory/net/sh_inventory_net.lua", realm = "shared"},
    {path = "ark_inventory/net/sv_inventory_net.lua", realm = "server"},
    {path = "ark_inventory/net/cl_inventory_net.lua", realm = "client"},
    {path = "ark_inventory/net/sv_inventory_view.lua", realm = "server"},

    -- Cadrage des modeles d'objets dans les cases. AVANT les fichiers d'interface :
    -- toutes les cases appellent ARK_ITEMRENDER.Apply pour se dessiner.
    {path = "ark_inventory/render/sh_item_render.lua", realm = "shared"},
    {path = "ark_inventory/render/sv_item_render.lua", realm = "server"},
    {path = "ark_inventory/render/cl_item_render_editor.lua", realm = "client"},

    {path = "ark_inventory/ui/cl_inventory_menu.lua", realm = "client"},
    {path = "ark_inventory/ui/cl_inventory_view.lua", realm = "client"},
    {path = "ark_inventory/ui/cl_inventory_itemdetails.lua", realm = "client"},
    {path = "ark_inventory/ui/cl_item_icon.lua", realm = "client"},
    {path = "ark_inventory/ui/cl_slot_bag.lua", realm = "client"},
    {path = "ark_inventory/ui/cl_slot_main.lua", realm = "client"},
    {path = "ark_inventory/ui/cl_slot_equip.lua", realm = "client"},
    {path = "ark_inventory/ui/cl_render.lua", realm = "client"},

    {path = "ark_inventory/sv_inventory_logs.lua", realm = "server"},

    {path = "ark_inventory/logic/cl_equipment_logic.lua", realm = "client"},
    {path = "ark_inventory/logic/sv_equipment_logic.lua", realm = "server"},

}

-- ---------------------------------------------------------------
-- Bloc 'legacy' : les coffres tels qu'ils tournent aujourd'hui.
-- Les fichiers restent sur le disque tant que le moteur 'vault' n'a pas pris
-- (§3.1 : suppression AU passage en moteur vault, pas avant) — c'est ce qui
-- rend le retour arriere possible par simple reecriture du fichier moteur.
-- ---------------------------------------------------------------
local LegacyChestFiles = {

    {path = "ark_inventory/core/sv_chest_sql.lua", realm = "server"},
    {path = "ark_inventory/core/sv_chest_admin.lua", realm = "server"},
    {path = "ark_inventory/core/sv_chest_core.lua", realm = "server"},
    {path = "ark_inventory/core/sv_chest_persistence.lua", realm = "server"},
    {path = "ark_inventory/core/sv_chest_lifecycle.lua", realm = "server"},
    {path = "ark_inventory/core/sv_chest_roles.lua", realm = "server"},
    {path = "ark_inventory/core/sv_chest_unify.lua", realm = "server"},
    {path = "ark_inventory/net/sh_chest_net.lua", realm = "shared"},
    {path = "ark_inventory/net/sv_chest_net.lua", realm = "server"},
    {path = "ark_inventory/net/cl_chest_net.lua", realm = "client"},
    {path = "ark_inventory/ui/cl_chest_theme.lua", realm = "client"},
    {path = "ark_inventory/ui/cl_chest_menu.lua", realm = "client"},
    {path = "ark_inventory/ui/cl_chest_slot.lua", realm = "client"},

    {path = "ark_inventory/v2/sh_chest_v2_perms.lua", realm = "shared"},
    {path = "ark_inventory/v2/sv_chest_v2_schema.lua", realm = "server"},
    {path = "ark_inventory/v2/sv_chest_v2_meta.lua", realm = "server"},
    {path = "ark_inventory/v2/sv_chest_v2_acl.lua", realm = "server"},
    {path = "ark_inventory/v2/sv_chest_v2_logs.lua", realm = "server"},
    {path = "ark_inventory/v2/sv_chest_v2_snapshots.lua", realm = "server"},
    {path = "ark_inventory/v2/sv_chest_v2_features.lua", realm = "server"},
    {path = "ark_inventory/v2/sv_chest_v2_integration.lua", realm = "server"},
    {path = "ark_inventory/v2/sv_chest_v2_net.lua", realm = "server"},
    {path = "ark_inventory/v2/cl_chest_v2_pin.lua", realm = "client"},
    {path = "ark_inventory/v2/cl_chest_v2_notifications.lua", realm = "client"},
    {path = "ark_inventory/v2/cl_chest_v2_management.lua", realm = "client"},

}

-- ---------------------------------------------------------------
-- Bloc 'vault' : ArkVault. L'ORDRE EST PORTEUR, il ne se reorganise pas par
-- gout. Les dependances qui le fixent :
--
--   * sh_vault_const AVANT TOUT. Sans lui, ArkVault.PERMS et ArkVault.ACTIONS
--     sont nil, Net.Register leve a l'enregistrement et AUCUN recepteur
--     n'existe : les coffres deviennent inutilisables au lieu de s'ouvrir a
--     tous. C'est l'echec ferme structurel du §8.2, l'anti-ChestPermCheck qui
--     rendait true quand V2 manquait.
--   * sh_vault_net AVANT sv_vault_net et sv_vault_manage_net : les deux
--     recepteurs s'enregistrent sur les chaines reseau que ce fichier declare,
--     et partagent son encodeur/decodeur de delta.
--   * sv_vault_persistence AVANT identity et access : c'est lui qui publie
--     ArkVault.DB, .Repo, .State, .Persist et .Pose (les quatre fichiers
--     annonces sv_vault_db / repo / state / pose du document y sont fusionnes,
--     ils n'existent pas separement — ne pas leur inventer d'entree).
--   * sv_vault_access AVANT sv_vault_members : Revalidate appartient aux
--     membres, et access verifie a son chargement que la case est encore vide.
--     Inverse, sv_vault_members.lua:1094 lache un ErrorNoHalt et access efface
--     la fonction deja posee.
--   * cl_vault_toast et cl_vault_slot AVANT cl_vault_menu : le menu construit
--     ses cases et emet ses toasts des sa creation.
-- ---------------------------------------------------------------
local VaultChestFiles = {

    {path = "ark_inventory/vault/sh_vault_const.lua", realm = "shared"},
    {path = "ark_inventory/vault/sh_vault_ref.lua", realm = "shared"},
    {path = "ark_inventory/vault/sh_vault_net.lua", realm = "shared"},

    {path = "ark_inventory/vault/sv_vault_schema.lua", realm = "server"},
    {path = "ark_inventory/vault/sv_vault_persistence.lua", realm = "server"},
    {path = "ark_inventory/vault/sv_vault_identity.lua", realm = "server"},
    {path = "ark_inventory/vault/sv_vault_access.lua", realm = "server"},
    {path = "ark_inventory/vault/sv_vault_members.lua", realm = "server"},
    {path = "ark_inventory/vault/sv_vault_mutate.lua", realm = "server"},
    {path = "ark_inventory/vault/sv_vault_registry.lua", realm = "server"},
    {path = "ark_inventory/vault/sv_vault_entity.lua", realm = "server"},
    {path = "ark_inventory/vault/sv_vault_session.lua", realm = "server"},
    {path = "ark_inventory/vault/sv_vault_journal.lua", realm = "server"},
    {path = "ark_inventory/vault/sv_vault_net.lua", realm = "server"},
    {path = "ark_inventory/vault/sv_vault_manage_net.lua", realm = "server"},
    {path = "ark_inventory/vault/sv_vault_admin.lua", realm = "server"},
    {path = "ark_inventory/vault/sv_vault_compat.lua", realm = "server"},
    {path = "ark_inventory/vault/sv_vault_migrate.lua", realm = "server"},
    -- Le retour arriere se charge AVEC le reste, pas a la demande : c'est
    -- l'argument qui autorise la bascule. Un plan de repli qu'on doit d'abord
    -- installer n'est pas un plan de repli.
    {path = "ark_inventory/vault/sv_vault_downgrade.lua", realm = "server"},
    {path = "ark_inventory/vault/sv_vault_diag.lua", realm = "server"},

    {path = "ark_inventory/vault/cl_vault_toast.lua", realm = "client"},
    {path = "ark_inventory/vault/cl_vault_pin.lua", realm = "client"},
    {path = "ark_inventory/vault/cl_vault_slot.lua", realm = "client"},
    {path = "ark_inventory/vault/cl_vault_menu.lua", realm = "client"},
    {path = "ark_inventory/vault/cl_vault_manage.lua", realm = "client"},

}

-- Le bloc coffres se met a la FIN de la liste : il consomme le sac (mouvement
-- sac <-> coffre en une seule transaction), donc les fichiers d'inventaire
-- doivent etre en place avant lui.
local function selectChestFiles(chosen)
    if chosen == ENGINE_VAULT then
        return VaultChestFiles
    end
    return LegacyChestFiles
end

for _, entry in ipairs(selectChestFiles(engine)) do
    InventoryFiles[#InventoryFiles + 1] = entry
end

local function loadFile(file)
    local ok, err
    if file.realm == "shared" then
        if SERVER then AddCSLuaFile(file.path) end
        ok, err = pcall(include, file.path)
    elseif file.realm == "client" then
        if SERVER then
            AddCSLuaFile(file.path)
        else
            ok, err = pcall(include, file.path)
        end
    elseif file.realm == "server" and SERVER then
        ok, err = pcall(include, file.path)
    end

    if ok == false then
        log(string.format("ERREUR chargement [%s] %s: %s", file.realm, file.path, tostring(err)))
    else
        log(string.format("Chargé : [%s] %s", file.realm, file.path))
    end
end

for _, file in ipairs(InventoryFiles) do
    loadFile(file)
end

if SERVER then
    if not ArkInventory or not ArkInventory.CountItem then
        log("ERREUR CRITIQUE: ArkInventory.CountItem non défini après chargement!")
    else
        log("OK: ArkInventory.CountItem disponible.")
    end
end

log("Addon Inventory initialisé.")

