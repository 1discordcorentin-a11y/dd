-- oink.industries
-- lua source: addons/realistic_cardealer_v1.7.6/lua/realistic_cardealer/client/cl_admin.lua
--[[----------------------------------------------------------------------------
    Realistic Car Dealer, côté client : catalogue reçu du serveur et réglages du concessionnaire.

    LBDH (11/11, lot 6 du plan de migration vers LimuleLib v3) : les fenêtres d'origine (violettes) sont retirées.
      - RCD.AdminMenu, CreateGroup, CreateVehicle, NPCMenu, NPCResellerMenu et ManagePlayers n'existent plus : la
        gestion du parc (!parc, lua/lbdh_parc/client/40_gestion_etat.lua) pose les parcs, leurs listes, leurs
        véhicules et leurs plateformes ; le don d'un véhicule par SteamID ne sert plus (le poste suffit).
      - Lot 10 (11/11) : les réglages sont une config de la lib (« lbdh_parc », lua/lbdh_parc/shared/
        10_declarations.lua), éditée dans limule_menu. RCD.Settings garde son nom (bouton de la gestion, /rcd,
        menu C) et ouvre cette page ; la petite fenêtre faite le 11/11 et l'envoi « RCD:Admin:Configuration » op 10
        sont retirés. Mêmes clés de la table rcd_settings, tenue à jour par le serveur : rien ne change dans la base.
    Le message RCD:Admin:Configuration garde ses opérations de synchronisation du catalogue (1, 2, 3, 5, 6, 7) et
    des réglages (10) ; l'op 4 (/rcd) ouvre les réglages.
------------------------------------------------------------------------------]]

RCD.AdvancedConfiguration = RCD.AdvancedConfiguration or {}

-- Réglages du concessionnaire : page « Parc automobile » de limule_menu, onglet des réglages. Sans la lib : le chat.
function RCD.Settings()
    local L = Limule
    local UI = L and L.Booted and not L.BootError and L.UI
    if UI and UI.OpenAddon and L.Config and L.Config.List and L.Config.List["lbdh_parc"] then
        UI.OpenAddon("lbdh_parc", "config")
        return
    end
    chat.AddText(Color(210, 160, 50), "[Parc] ", color_white, "Interface indisponible : LimuleLib v3 n'est pas chargée.")
end

--------------------------------------------------------------------------------
-- Synchronisation du catalogue et des réglages
--------------------------------------------------------------------------------
local function LireTable()
    local n = net.ReadUInt(32)
    return util.JSONToTable(util.Decompress(net.ReadData(n)) or "")
end

local function LireValeur(valueType)
    local t = RCD.TypeNet[valueType]
    if not t then return nil end
    return net["Read" .. t]((t == "Int") and 32 or nil)
end

net.Receive("RCD:Admin:Configuration", function()
    local uInt = net.ReadUInt(4)
    local AC = RCD.AdvancedConfiguration

    --[[ Tous les groupes ]]
    if uInt == 1 then
        AC["groupsList"] = LireTable() or {}

    --[[ Un groupe créé ou modifié ]]
    elseif uInt == 2 then
        local groupId = net.ReadUInt(32)
        local groupName = net.ReadString()
        local rankAccess, jobAccess = {}, {}
        for _ = 1, net.ReadUInt(8) do rankAccess[net.ReadString()] = true end
        for _ = 1, net.ReadUInt(8) do jobAccess[net.ReadString()] = true end
        AC["groupsList"] = AC["groupsList"] or {}
        AC["groupsList"][groupId] = { ["id"] = groupId, ["name"] = groupName, ["rankAccess"] = rankAccess, ["jobAccess"] = jobAccess }

    --[[ Un groupe supprimé ]]
    elseif uInt == 3 then
        local groupId = net.ReadUInt(32)
        if AC["groupsList"] then AC["groupsList"][groupId] = nil end

    --[[ /rcd : les réglages ]]
    elseif uInt == 4 then
        RCD.Settings()

    --[[ Tous les véhicules ]]
    elseif uInt == 5 then
        AC["vehiclesList"] = LireTable() or {}
        hook.Run("RCD:VehiclesLoaded")

    --[[ Un véhicule créé ou modifié ]]
    elseif uInt == 6 then
        local name = net.ReadString()
        local price = net.ReadUInt(32)
        local class = net.ReadString()
        local options = {}
        for _ = 1, net.ReadUInt(12) do
            local valueType = net.ReadString()
            local key = net.ReadString()
            options[key] = LireValeur(valueType)
        end
        local groupId = net.ReadUInt(32)
        local vehicleId = net.ReadUInt(32)
        AC["vehiclesList"] = AC["vehiclesList"] or {}
        AC["vehiclesList"][vehicleId] = { ["name"] = name, ["price"] = price, ["class"] = class, ["options"] = options,
            ["groupId"] = groupId, ["id"] = vehicleId }

    --[[ Un véhicule retiré ]]
    elseif uInt == 7 then
        local vehicleId = net.ReadUInt(32)
        if AC["vehiclesList"] then AC["vehiclesList"][vehicleId] = nil end

    --[[ Les réglages ]]
    elseif uInt == 10 then
        for _ = 1, net.ReadUInt(12) do
            local valueType = net.ReadString()
            local key = net.ReadString()
            RCD.DefaultSettings[key] = LireValeur(valueType)
        end
        -- comme avant : le compteur de simfphys suit le réglage du concessionnaire (masqué sur LBDH)
        if istable(simfphys) then
            RunConsoleCommand("cl_simfphys_hud", RCD.DefaultSettings["activateSimfphysSpeedometer"] and 1 or 0)
        end
    end
end)

