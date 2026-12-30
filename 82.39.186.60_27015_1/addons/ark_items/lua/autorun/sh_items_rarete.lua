-- oink.industries
-- lua source: addons/ark_items/lua/autorun/sh_items_rarete.lua
-- ============================================================================
--  ARK_ITEMS — la rareté d'une arme se règle depuis le hub
--
--  La rareté vit dans `ArkItemConfig[id].rarity`, écrite dans le code. Demande
--  du 22/12/2026 : la changer au hub et la voir changer en jeu, sans redémarrer.
--
--  Le hub pose un ordre signé `rarete_objet` (ark_hub_actions) : jutsu_key =
--  l'objet, payload = { rarete = "epique" } ou { rarete = "" } pour revenir à
--  celle du code. Le serveur la garde dans `ark_item_rarete`, la pose dans
--  ArkItemConfig, met à jour le catalogue lu par le hub et prévient les joueurs.
--
--  `rarity_code` garde sur la fiche la valeur du code, pour y revenir. Une fiche
--  réécrite par un rechargement n'a plus ce champ : elle est reprise à zéro.
-- ============================================================================

local MSG = "ARK_Items_Rarete"
local reglees = {}   -- [id] = rareté réglée au hub

local function Poser()
    if not istable(ArkItemConfig) then return end
    for id, r in pairs(reglees) do
        local cfg = ArkItemConfig[id]
        if istable(cfg) then
            if cfg.rarity_code == nil then cfg.rarity_code = cfg.rarity or "commun" end
            cfg.rarity = r
        end
    end
end

local function Rendre(id)
    local cfg = istable(ArkItemConfig) and ArkItemConfig[id]
    if istable(cfg) and cfg.rarity_code ~= nil then
        cfg.rarity = cfg.rarity_code
        cfg.rarity_code = nil
    end
end

if CLIENT then
    local recu = false

    local function Redessiner()
        if ARK_ITEMRENDER then ARK_ITEMRENDER.Version = (ARK_ITEMRENDER.Version or 0) + 1 end
        if ArkInventory and ArkInventory.RefreshUI and IsValid(ArkInventory.frame) then ArkInventory.RefreshUI() end
    end

    net.Receive(MSG, function()
        local neuves = {}
        for _ = 1, net.ReadUInt(12) do
            local id = net.ReadString()
            neuves[id] = net.ReadString()
        end
        recu = true
        for id in pairs(reglees) do
            if neuves[id] == nil then Rendre(id) end
        end
        reglees = neuves
        Poser()
        Redessiner()
    end)

    -- Le client demande quand il est prêt, et redemande : un message parti pendant
    -- le téléchargement des ressources tombe (voir cl_items_sync.lua).
    local function Demander()
        if recu then return end
        net.Start(MSG)
        net.SendToServer()
    end
    hook.Add("InitPostEntity", "ARK_Items_Rarete_Ask", function()
        for _, d in ipairs({ 3, 12, 30, 60, 120 }) do timer.Simple(d, Demander) end
    end)
    -- Les fiches livrées par le serveur arrivent après : on repose par-dessus.
    hook.Add("ARK_ItemsCatalogueMerged", "ARK_Items_Rarete_Poser", Poser)
    return
end

util.AddNetworkString(MSG)

local TAG = "[ARK RARETE]"
local pret = false

local function Envoyer(dest)
    local ids = {}
    for id in pairs(reglees) do ids[#ids + 1] = id end
    net.Start(MSG)
    net.WriteUInt(#ids, 12)
    for _, id in ipairs(ids) do
        net.WriteString(id)
        net.WriteString(reglees[id])
    end
    if dest then net.Send(dest) else net.Broadcast() end
end

ARK_NET_ANTISPAM.Receive(MSG, function(_, ply)
    -- Avant la lecture de la base, on se tait : le client redemande.
    if not pret or not IsValid(ply) or (ply.ArkRarete_Prochaine or 0) > CurTime() then return end
    ply.ArkRarete_Prochaine = CurTime() + 5
    Envoyer(ply)
end)

local function EstArme(id)
    local cfg = istable(ArkItemConfig) and ArkItemConfig[id]
    return istable(cfg) and (cfg.isSword or cfg.equipable == "arme") and true or false
end

local function Valide(r)
    return isstring(r) and ARK_RARITY ~= nil and ARK_RARITY.ordre[r] ~= nil
end

-- Le hub lit la rareté dans `ark_subjutsu_catalog.rang`, publié au démarrage.
local function MajCatalogue(id)
    ArkaiaDB:ArkaiaRunQuery(string.format(
        "UPDATE `ark_subjutsu_catalog` SET `rang` = '%s' WHERE `jutsu_key` = '%s' AND `origine` = 'arme';",
        ARK_SQLEscape(tostring(ArkItemConfig[id].rarity or "commun")), ARK_SQLEscape(id)))
end

local function Charger()
    ArkaiaDB:ArkaiaRunQuery([[
        CREATE TABLE IF NOT EXISTS `ark_item_rarete` (
            `item_id` VARCHAR(64) NOT NULL PRIMARY KEY,
            `rarete`  VARCHAR(16) NOT NULL,
            `par`     VARCHAR(64) NULL,
            `maj`     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]], function()
        ArkaiaDB:ArkaiaRunQuery("SELECT `item_id`, `rarete` FROM `ark_item_rarete`;", function(lignes, err)
            if err then
                ErrorNoHalt(TAG .. " lecture refusee, nouvel essai dans 30 s : " .. tostring(err) .. "\n")
                return timer.Simple(30, Charger)
            end
            local n = 0
            for _, l in ipairs(lignes or {}) do
                if Valide(l.rarete) and EstArme(l.item_id) then
                    reglees[l.item_id] = l.rarete
                    n = n + 1
                end
            end
            Poser()
            for id in pairs(reglees) do MajCatalogue(id) end
            pret = true
            if player.GetCount() > 0 then Envoyer() end
            print(string.format("%s %d arme(s) reglee(s) au hub", TAG, n))
        end)
    end)
end

timer.Create("ARK_Items_Rarete_Charger", 5, 0, function()
    if not (ArkaiaDB and ArkaiaDB.ArkaiaRunQuery and ArkaiaDB.connection and istable(ArkItemConfig)) then return end
    timer.Remove("ARK_Items_Rarete_Charger")
    Charger()
end)

ARK_HUB_BRIDGE_EXT = ARK_HUB_BRIDGE_EXT or {}
ARK_HUB_BRIDGE_EXT["rarete_objet"] = function(row, O)
    local id, cle = tonumber(row.id), tostring(row.jutsu_key or "")
    if not pret then return O.Attendre(id) end

    local p = O.Payload(row) or {}
    local r = p.rarete
    if not EstArme(cle) then return O.Rejete(id, "arme inconnue du jeu : " .. cle) end
    if r ~= "" and not Valide(r) then return O.Rejete(id, "rarete inconnue") end
    local par = O.Texte(istable(p.staff) and p.staff.nom or "hub", 60)

    local sql = r == ""
        and string.format("DELETE FROM `ark_item_rarete` WHERE `item_id` = '%s';", ARK_SQLEscape(cle))
        or string.format("REPLACE INTO `ark_item_rarete` (`item_id`, `rarete`, `par`) VALUES ('%s', '%s', '%s');",
            ARK_SQLEscape(cle), ARK_SQLEscape(r), ARK_SQLEscape(par))
    ArkaiaDB:ArkaiaRunQuery(sql, function(_, err)
        if err then return O.Rejete(id, "ecriture refusee par la base, rien n'a change") end
        local avant = ArkItemConfig[cle].rarity
        if r == "" then
            reglees[cle] = nil
            Rendre(cle)
        else
            reglees[cle] = r
            Poser()
        end
        MajCatalogue(cle)
        Envoyer()
        local texte = string.format("%s : %s -> %s", tostring(ArkItemConfig[cle].name or cle),
            tostring(avant), tostring(ArkItemConfig[cle].rarity))
        print(string.format("%s %s (par %s)", TAG, texte, par))
        O.Fait(id, texte)
    end)
end

