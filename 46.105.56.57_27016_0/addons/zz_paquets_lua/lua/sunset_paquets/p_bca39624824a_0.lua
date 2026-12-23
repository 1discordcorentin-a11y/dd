-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_bca39624824a.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_realistic_cardealer/lua/","realistic_cardealer/sh_gt_config.lua",[=[
/*
    Refonte "Gran Turismo" du concessionnaire (Sunset)
    - Fusible du menu joueur DHTML
    - Listes de la fiche véhicule (marque, pays, catégorie, transmission, aspiration)
    - Onglet "Fiche véhicule" du menu admin (stocké dans options du véhicule, JSON libre :
      aucun changement de schéma SQL, rétroactif sur les véhicules déjà créés)
*/

--[[ true = menu joueur DHTML (grille photos façon GT7). false = ancien menu VGUI d'origine, intact. ]]
RCD.UseHTMLMenu = true

--[[ Pays : { code, libellé }. Le code sert au drapeau dans le menu. ]]
RCD.GTCountries = {
    {"FR", "France"}, {"DE", "Allemagne"}, {"IT", "Italie"}, {"JP", "Japon"}, {"US", "États-Unis"},
    {"GB", "Royaume-Uni"}, {"KR", "Corée du Sud"}, {"SE", "Suède"}, {"ES", "Espagne"}, {"NL", "Pays-Bas"},
    {"PL", "Pologne"}, {"RU", "Russie"}, {"CZ", "Tchéquie"}, {"CN", "Chine"}, {"IN", "Inde"},
    {"AU", "Australie"}, {"BR", "Brésil"}, {"AT", "Autriche"}, {"CH", "Suisse"}, {"BE", "Belgique"},
    {"CA", "Canada"}, {"MX", "Mexique"}, {"RO", "Roumanie"}, {"MY", "Malaisie"}, {"XX", "Autre"},
}

RCD.GTCategories = {
    "Citadine", "Compacte", "Berline", "Break", "Coupé", "Cabriolet", "Sportive", "Supercar", "Hypercar",
    "Muscle", "Rallye", "SUV", "4x4", "Pick-up", "Utilitaire", "Camion", "Bus", "Moto", "Scooter",
    "Bateau", "Aérien", "Micro-voiture", "Autre",
}

RCD.GTDrivetrains = { "FF", "FR", "MR", "RR", "4WD" }

RCD.GTAspirations = { "NA", "Turbo", "Compresseur", "Hybride", "Électrique", "Diesel" }

--[[
    Paiement en Suncoins.
    - Véhicule "exclusif Suncoins" (coinsEnabled + coinsPrice en admin) : achat UNIQUEMENT en Suncoins, prix fixé.
    - Tout autre véhicule payant : achat en argent OU en Suncoins, converti au taux ci-dessous
      (arrondi au Suncoin supérieur). 1000 => 1 000 000 d'argent = 1 000 Suncoins.
]]
RCD.GTCoinsAlternative = true
RCD.GTCoinsRate = 1000

--[[ Prix minimum en Suncoins d'un véhicule (converti ou fixé) : tout ce qui coûterait moins est ramené à ce prix. ]]
RCD.GTCoinsMin = 250

--[[ Lien "Acheter des Suncoins" (bandeau du menu + solde insuffisant). nil = lien boutique de SBuy (ashop.Config.StoreLink). ]]
RCD.GTCoinsStoreURL = nil

--[[ Valeurs possiblement stockées en texte selon la version du menu admin qui les a écrites ]]
function RCD.GTTruthy(x)
    if x == true or x == 1 then return true end
    if isstring(x) then
        local s = string.Trim(x:lower())
        return s == "true" or s == "1" or s == "yes" or s == "oui"
    end
    return false
end

function RCD.GTNumLoose(x, default)
    if isnumber(x) then return x end
    if isstring(x) then
        local clean = x:gsub("[^%d%.%-]", "")
        return tonumber(clean) or (default or 0)
    end
    return default or 0
end

--[[
    Prix en Suncoins d'un véhicule (partagé client/serveur, source unique).
    Retourne : prix, exclusif   (exclusif = true : pas d'achat en argent possible)
    Retourne nil si le véhicule n'est pas achetable en Suncoins.
]]
function RCD.GTCoinsPrice(vehicleTable)
    if not istable(vehicleTable) then return nil end
    local o = istable(vehicleTable["options"]) and vehicleTable["options"] or {}

    local min = math.max(1, tonumber(RCD.GTCoinsMin) or 1)

    local fixed = RCD.GTNumLoose(o["coinsPrice"])
    if RCD.GTTruthy(o["coinsEnabled"]) and fixed > 0 then
        return math.max(min, math.ceil(fixed)), true
    end

    if not RCD.GTCoinsAlternative then return nil end
    if o["cantBuyVehicle"] then return nil end

    local price = tonumber(vehicleTable["price"]) or 0
    local rate = tonumber(RCD.GTCoinsRate) or 0
    if price <= 0 or rate <= 0 then return nil end

    return math.max(min, math.ceil(price / rate)), false
end

--[[ Traductions (les autres langues retombent automatiquement sur "en") ]]
RCD.Language = RCD.Language or {}
RCD.Language["fr"] = RCD.Language["fr"] or {}
RCD.Language["en"] = RCD.Language["en"] or {}

local tFR = {
    ["vehicleIdentity"] = "FICHE VEHICULE (GRAN TURISMO)",
    ["gtNotSet"] = "N/C - non configuré",
    ["gt_brand"] = "Marque",
    ["gt_country"] = "Pays",
    ["gt_year"] = "Année",
    ["gt_category"] = "Catégorie",
    ["gt_drivetrain"] = "Transmission",
    ["gt_aspiration"] = "Aspiration",
    ["gt_image1"] = "Photo principale (URL imgur)",
    ["gt_image2"] = "Photo arrière (URL imgur)",
    ["gt_image3"] = "Photo de côté (URL imgur)",
}
local tEN = {
    ["vehicleIdentity"] = "VEHICLE SHEET (GRAN TURISMO)",
    ["gtNotSet"] = "N/A - not set",
    ["gt_brand"] = "Brand",
    ["gt_country"] = "Country",
    ["gt_year"] = "Year",
    ["gt_category"] = "Category",
    ["gt_drivetrain"] = "Drivetrain",
    ["gt_aspiration"] = "Aspiration",
    ["gt_image1"] = "Main photo (imgur URL)",
    ["gt_image2"] = "Rear photo (imgur URL)",
    ["gt_image3"] = "Side photo (imgur URL)",
}
for k, v in pairs(tFR) do RCD.Language["fr"][k] = RCD.Language["fr"][k] or v end
for k, v in pairs(tEN) do RCD.Language["en"][k] = RCD.Language["en"][k] or v end

--[[
    Onglet "Fiche véhicule" du formulaire admin (RCD.CreateVehicle).
    Même mécanique que les widgets SunCoins : chaque champ écrit RCD.vehicleConfig[clé],
    et le formulaire renvoie toutes les clés au serveur (édition = valeurs existantes rechargées).
]]
RCD.ParametersConfig = RCD.ParametersConfig or {}

local function ReadOption(editVehicle, key)
    if not editVehicle or not istable(editVehicle["options"]) then return "" end
    local val = editVehicle["options"][key]
    if val == nil then return "" end
    return tostring(val)
end

local function TextField(key, sizeX)
    return {
        ["class"] = "RCD:TextEntry",
        ["text"] = "gt_" .. key,
        ["sizeX"] = sizeX or 0.3,
        ["sizeY"] = 0.03,
        ["posX"] = 0.2,
        ["posY"] = 0.012,
        ["func"] = function(pnl, panelLink, editVehicle)
            pnl:SetRounded(6)
            pnl:SetPlaceHolder("")

            local val = ReadOption(editVehicle, key)
            RCD.vehicleConfig[key] = val
            pnl:SetText(val)

            pnl.entry.OnChange = function()
                RCD.vehicleConfig[key] = string.Trim(tostring(pnl:GetText() or ""))
            end
        end,
    }
end

local function ComboField(key, choices)
    return {
        ["class"] = "RCD:DComboBox",
        ["text"] = "gt_" .. key,
        ["sizeX"] = 0.2,
        ["sizeY"] = 0.03,
        ["posX"] = 0.2,
        ["posY"] = 0.012,
        ["func"] = function(pnl, panelLink, editVehicle)
            pnl:SetRounded(6)

            local cur = ReadOption(editVehicle, key)
            RCD.vehicleConfig[key] = cur

            local notSet = RCD.GetSentence("gtNotSet")
            pnl:SetText(notSet)
            pnl:AddChoice(notSet, "")

            local index = 1
            for _, c in ipairs(choices) do
                index = index + 1

                local code, name = c, c
                if istable(c) then code, name = c[1], c[2] end

                pnl:AddChoice(name, code)
                if cur ~= "" and code == cur then
                    pnl:ChooseOption(name, index)
                end
            end

            pnl.OnSelect = function(_, _, _, data)
                RCD.vehicleConfig[key] = tostring(data or "")
            end
        end,
    }
end

RCD.ParametersConfig["vehicleIdentity"] = {
    { TextField("brand", 0.25) },
    { ComboField("country", RCD.GTCountries) },
    { TextField("year", 0.08) },
    { ComboField("category", RCD.GTCategories) },
    { ComboField("drivetrain", RCD.GTDrivetrains) },
    { ComboField("aspiration", RCD.GTAspirations) },
    { TextField("image1", 0.3) },
    { TextField("image2", 0.3) },
    { TextField("image3", 0.3) },
}

--[[ Menu admin (/rcd) en DHTML. false = anciens menus VGUI d'origine, intacts. ]]
RCD.UseHTMLAdmin = true

--[[ Sous-titres des étiquettes 3D2D au-dessus des PNJ (le titre = nom du PNJ configuré en admin) ]]
RCD.GTNPCSubtitle = "Achète, sors et personnalise tes véhicules"
RCD.GTResellerSubtitle = "Assurance & récupération de véhicules"
]=])
A("addons/gms_realistic_cardealer/lua/","realistic_cardealer/sh_materials.lua",[=[
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.6.9 (stable)z
*/

RCD = RCD or {}
RCD.Materials = RCD.Materials or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f35ce2e7e52ac1f514ef42555b4662aeee05dfdbb3225ab43d7c10e841d36c43
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

RCD.Materials["background"] = Material("rcd_materials/background.png", "smooth")
RCD.Materials["icon_car"] = Material("rcd_materials/icon_car.png", "smooth")
RCD.Materials["icon_money"] = Material("rcd_materials/icon_money.png", "smooth")
RCD.Materials["icon_paint"] = Material("rcd_materials/icon_paint.png", "smooth")
RCD.Materials["icon_close"] = Material("rcd_materials/icon_close.png", "smooth")
RCD.Materials["icon_leave"] = Material("rcd_materials/icon_leave.png", "smooth")
RCD.Materials["icon_delete"] = Material("rcd_materials/icon_delete.png", "smooth")
RCD.Materials["icon_edit"] = Material("rcd_materials/icon_edit.png", "smooth")
RCD.Materials["icon_validate"] = Material("rcd_materials/icon_validate.png", "smooth")
RCD.Materials["icon_prenium"] = Material("rcd_materials/icon_premium.png", "smooth")
RCD.Materials["icon_check"] = Material("rcd_materials/check.png", "smooth")
RCD.Materials["left_vehicle"] = Material("rcd_materials/arrow_left.png", "smooth")
RCD.Materials["right_vehicle"] = Material("rcd_materials/arrow_right.png", "smooth")
RCD.Materials["needle"] = Material("rcd_materials/needle_opac.png", "smooth")
RCD.Materials["gradient"] = Material("rcd_materials/shadow.png", "smooth")
RCD.Materials["engine"] = Material("rcd_materials/icon_engine.png", "smooth")
RCD.Materials["belt"] = Material("rcd_materials/icon_belt.png", "smooth")
RCD.Materials["colorsBar"] = Material("rcd_materials/colors_reverse.png", "smooth")
RCD.Materials["logo"] = Material("rcd_materials/logo.png", "smooth")
RCD.Materials["toolgun"] = Material("rcd_materials/tool_gun.png", "$ignorez")
RCD.Materials["notify_bell"] = Material("rcd_materials/bell.png", "smooth")
RCD.Materials["test_drive"] = Material("rcd_materials/gradient_drive_test.png", "smooth")
RCD.Materials["lock"] = Material("rcd_materials/lock.png", "smooth")
RCD.Materials["icon_star"] = Material("rcd_materials/star.png", "smooth")
RCD.Materials["color_circle"] = Material("rcd_materials/color_circle.png", "smooth")
RCD.Materials["invoice"] = Material("rcd_materials/invoice.png", "smooth")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

RCD.Materials["blur"] = Material("pp/blurscreen")
RCD.Materials["gratientBar"] = Material("vgui/gradient-r")
]=])
A("addons/gms_realistic_cardealer/lua/","realistic_cardealer/shared/sh_functions.lua",[=[
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.6.9 (stable)
*/

--[[ Make sure sentence exist and also langage exist]]
function RCD.GetSentence(key)
    local result = "Lang Problem"
    local lang = RCD.GetSetting("lang", "string")

    if istable(RCD.Language) && RCD.Language[lang] && RCD.Language[lang][key] then
        result = RCD.Language[lang][key]
    elseif istable(RCD.Language) && RCD.Language["en"] && RCD.Language["en"][key] then
        result = RCD.Language["en"][key]
    end

    return result
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

--[[ Convert a number to a format number ]]
function RCD.formatMoney(moneyValue)
    moneyValue = tonumber(moneyValue)
    if not isnumber(moneyValue) then return 0 end

    local money = string.Comma(math.Round(moneyValue))
    return isfunction(RCD.Currencies[RCD.GetSetting("currency", "string")]) and RCD.Currencies[RCD.GetSetting("currency", "string")](money) or money
end

--[[ Get the vehicle spawn function ]]
function RCD.GetVehicleAddon(class)
    for k,v in pairs(list.Get("simfphys_vehicles") or {}) do
        if k != class then continue end

        return "simfphys"
    end

    return "default"
end

--[[ Get all vehicle groups ]]
function RCD.GetAllVehicleGroups()
    return (RCD.AdvancedConfiguration["groupsList"] or {})
end

function RCD.GetVariablesWithoutEntities(key)
    RCD.NWVariables = RCD.NWVariables or {}
    RCD.NWVariables["variablesWithoutEntities"] = RCD.NWVariables["variablesWithoutEntities"] or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

    return RCD.NWVariables["variablesWithoutEntities"][key] or ""
end

-- [[ Get all vehicles list ]]
function RCD.GetAllVehicles()
    local vehicles = {}

    for k, v in ipairs(RCD.VehiclesListNames) do
        local tableToStore = {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f35ce2e7e52ac1f514ef42555b4662aeee05dfdbb3225ab43d7c10e841d36c43
        
        if isfunction(RCD.VehiclesListFunction[v]) then
            tableToStore = RCD.VehiclesListFunction[v](list.Get(v)) or {}
        else
            tableToStore = list.Get(v)
        end

        table.Merge(vehicles, tableToStore)
    end
    
    for k, v in pairs(list.Get("SWVehicles")) do
        if not isstring(v["EntModel"]) or not isstring(v["ClassName"]) or not isstring(v["PrintName"]) then continue end
        
        vehicles[v["ClassName"]] = {
            ["Model"] = v["EntModel"],
            ["Class"] = v["ClassName"],
            ["Name"] = v["PrintName"],
        }
    end

    for k, v in pairs(scripted_ents.GetList()) do
        local tableTest = v["t"]

        local model
        if isstring(tableTest["MDL"]) then
            model = tableTest["MDL"]
        elseif isstring(tableTest["Model"]) then
            model = tableTest["Model"]
        end
        if not isstring(model) then continue end
        
        local class
        if isstring(tableTest["ClassName"]) then
            class = tableTest["ClassName"]
        elseif isstring(tableTest["Class"]) then
            class = tableTest["Class"]
        end

        if not isstring(class) then continue end
        
        vehicles[class] = {
            ["Model"] = model,
            ["Class"] = class,
            ["Name"] = class,
        }
    end

    return vehicles
end

--[[ Get all vehicles ]]
function RCD.GetVehicles()
    return RCD.AdvancedConfiguration["vehiclesList"] or {}
end

function RCD.GetVehicleParams(vehicleId, key)
    local vehicleTable = RCD.GetVehicles()[vehicleId]
    if not istable(vehicleTable) then return end

    local options = vehicleTable["options"] or {}

    return (options[key] or false)
end

--[[ Get networked variables ]]
function RCD.GetNWVariables(key, ent)
    return (IsValid(ent) and (ent.RCDNWVariables or {}) or (RCD.NWVariables or {}))[key]
end

--[[ Get the vehicle speed with the unit conversion ]]
function RCD.GetSpeedVehicle(ent, unitName)
    if not IsValid(ent) then return end

    local vehc = RCD.GetVehicle(ent)
    
    local speed = 0
    if IsValid(vehc) then
        speed = vehc:GetVelocity():Length()
    else
        speed = ent:GetVelocity():Length()
    end
    
    local mult = RCD.UnitConvertion[unitName]
    if not isnumber(mult) then mult = 0.09144 end

	local unit = math.Round(speed * mult)

    return unit
end

--[[ Made a function compatible with all vehicles addons]]
function RCD.GetVehicle(ent)
    if not IsValid(ent) then return end
    
    --[[ Check if the player drive the vehicle or is on a passenger seat ]]
    local vehc = ent:GetParent()
    ent = (IsValid(vehc) and vehc or ent)

    if RCD.VehicleBlacklisted[ent:GetClass()] or not RCD.IsVehicle(ent) then return end

    return ent
end

--[[ Format a number ]]
function RCD.FormatNumber(time)
    if not isnumber(time) then return end
    local dateString = "%Ss"

    if time/60 >= 1 then
        dateString = "%Mm %Ss"

        if time/3600 >= 1 then
            dateString = "%Hh %Mm %Ss"

            if time/86400 >= 1 then
                dateString = "%dd %Hh %Mm %Ss"
            end
        end
    end
    return dateString
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

local PLAYER = FindMetaTable("Player")

--[[ This function permite to add compatibility with other gamemode ]]
function PLAYER:RCDGetMoney()
    if DarkRP then
        return self:getDarkRPVar("money")
    elseif ix then
        return (self:GetCharacter() != nil and self:GetCharacter():GetMoney() or 0)
    elseif nut then
        return (self:getChar() != nil and self:getChar():getMoney() or 0)
    end

    return 0
end

function PLAYER:RCDIsVehicleSpawned(vehicleId)  
    if SERVER then
        self.RCD = self.RCD or {}

        self.RCD["vehicleSpawned"] = self.RCD["vehicleSpawned"] or {}
        return self.RCD["vehicleSpawned"][vehicleId]
    else
        RCD.ClientTable["vehicleSpawned"] = RCD.ClientTable["vehicleSpawned"] or {}
        return RCD.ClientTable["vehicleSpawned"][vehicleId]
    end
end

function PLAYER:RCDGetAllVehiclesSpawned()  
    if SERVER then
        self.RCD = self.RCD or {}

        self.RCD["vehicleSpawned"] = self.RCD["vehicleSpawned"] or {}
        return self.RCD["vehicleSpawned"]
    else
        RCD.ClientTable["vehicleSpawned"] = RCD.ClientTable["vehicleSpawned"] or {}
        return RCD.ClientTable["vehicleSpawned"]
    end
end

--[[ Get vehicle with his unique id ]]
function RCD.GetVehicleInfo(vehicleId)
    vehicleId = tonumber(vehicleId)
    local vehicleTable = (SERVER and RCD.AdvancedConfiguration["vehiclesList"] or RCD.ClientTable["vehiclesTable"]) or {}

    return vehicleTable[vehicleId] or {}
end

--[[ Get vehicle group with his unique id ]]
function RCD.GetVehicleGroupInfo(groupId)
    RCD.AdvancedConfiguration["groupsList"] = RCD.AdvancedConfiguration["groupsList"] or {}
    RCD.AdvancedConfiguration["groupsList"][groupId] = RCD.AdvancedConfiguration["groupsList"][groupId] or {}
    
    return RCD.AdvancedConfiguration["groupsList"][groupId]
end

--[[ Check if the player can buy the vehicle ]]
function PLAYER:RCDCanAccessVehicle(vehicleId)
    local vehicleTable = RCD.GetVehicleInfo(vehicleId)
    if not istable(vehicleTable) then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c672389c86b1912275f46066ae2f6658af865cf4cfd22393cd9e4f56bbd9b8fd
    
    local groupId = vehicleTable["groupId"]
    if not isnumber(groupId) then return false end

    if SERVER && not self:RCDCheckNPCInfo(groupId) then return end

    local groupTable = RCD.GetVehicleGroupInfo(groupId)
    local rankAccess = groupTable["rankAccess"] or {}
    local jobAccess = groupTable["jobAccess"] or {}

    if not rankAccess["*"] then
        local rank = self:GetUserGroup()

        if not rankAccess[rank] then if SERVER then self:RCDNotification(5, RCD.GetSentence("invalidUsergroup")) end return false end
    end
    
    if not jobAccess["*"] then
        local job = team.GetName(self:Team())

        if not jobAccess[job] then if SERVER then self:RCDNotification(5, RCD.GetSentence("invalidJob")) end return false end
    end
    
    local canAccess = hook.Run("RCD:CanAccessVehicle", self, vehicleTable, vehicleId)
    if canAccess == false then return end

    return true, vehicleTable
end

function PLAYER:RCDCalculateSellPrice(vehiclesTable, vehicleId)
    local vehicleTable = vehiclesTable[vehicleId]
    if not istable(vehicleTable) then return end

    local discount = 0
    if SERVER then
        local boughTable = self.RCD["vehicleBought"] or {}
        discount = self.RCD["vehicleBought"][vehicleId] and tonumber(self.RCD["vehicleBought"][vehicleId]["discount"]) or 0
    else
        local boughTable = RCD.ClientTable["vehiclesBought"] or {}
        discount = RCD.ClientTable["vehiclesBought"][vehicleId] and tonumber(RCD.ClientTable["vehiclesBought"][vehicleId]["discount"]) or 0
    end

    local price = 0
    if discount > 0 then
        price = discount*(RCD.GetSetting("generalPourcentSell", "number")/100)
    else
        price = (vehicleTable["price"] or 0)*(RCD.GetSetting("generalPourcentSell", "number")/100)
    end

    return price
end

function RCD.GetSetting(key, settingType)
    if settingType == "number" then
        return tonumber(RCD.DefaultSettings[key]) or 0
    elseif settingType == "string" then
        return tostring(RCD.DefaultSettings[key]) or ""
    elseif settingType == "boolean" then
        return tobool(RCD.DefaultSettings[key]) or false
    elseif settingType == "table" then
        return RCD.DefaultSettings[key] or {}
    end

    return RCD.DefaultSettings[key]
end

--[[ Get name of the group vehicle ]]
function RCD.VehicleGroupGetName(id)
    RCD.AdvancedConfiguration["groupsList"] = RCD.AdvancedConfiguration["groupsList"] or {}
    if not istable(RCD.AdvancedConfiguration["groupsList"][id]) then return end

    return RCD.AdvancedConfiguration["groupsList"][id]["name"]
end

--[[ Calcul the price of all customizations ]]
function RCD.GetPriceCustomization(vehicleOptions, oldCustomization, customization)
    if not istable(vehicleOptions) then return 0 end

    local priceBodygroup = vehicleOptions["priceBodygroup"] or 0
    local priceColor = vehicleOptions["priceColor"] or 0
    local priceNitro = vehicleOptions["priceNitro"] or 0
    local priceSkin = vehicleOptions["priceSkin"] or 0
    local priceUnderglow = vehicleOptions["priceUnderglow"] or 0

    local price = 0
    if istable(customization["vehicleColor"]) then
        local oldVehicleColor = oldCustomization["vehicleColor"] or {}

        if istable(oldVehicleColor) && (customization["vehicleColor"].r != oldVehicleColor.r or customization["vehicleColor"].g != oldVehicleColor.g or customization["vehicleColor"].b != oldVehicleColor.b) then
            price = price + vehicleOptions["priceColor"]
        end
    end

    if isnumber(customization["vehicleSkin"]) then
        if customization["vehicleSkin"] != 0 && customization["vehicleSkin"] != oldCustomization["vehicleSkin"] then
            price = price + vehicleOptions["priceSkin"]
        end
    end
    
    if istable(customization["vehicleUnderglow"]) then
        local oldUngerGlow = oldCustomization["vehicleUnderglow"] or {}

        if istable(oldUngerGlow) && (customization["vehicleUnderglow"].r != oldUngerGlow.r or customization["vehicleUnderglow"].g != oldUngerGlow.g or customization["vehicleUnderglow"].b != oldUngerGlow.b) then
            price = price + vehicleOptions["priceUnderglow"]
        end
    end
    
    if istable(customization["vehicleBodygroups"]) then
        local oldBodygroup = oldCustomization["vehicleBodygroups"] or {}
        
        for k,v in pairs(customization["vehicleBodygroups"]) do
            if customization["vehicleBodygroups"][k] != 0 && customization["vehicleBodygroups"][k] != oldBodygroup[k] then
                price = price + vehicleOptions["priceBodygroup"]
            end
        end
    end
    
    if isnumber(customization["vehicleNitro"]) then
        if customization["vehicleNitro"] != oldCustomization["vehicleNitro"] then
            price = price + (priceNitro*customization["vehicleNitro"])
        end
    end
    
    return price
end

function RCD.IsVehicle(ent)
    if not IsValid(ent) then return false end
    if not isnumber(RCD.GetNWVariables("RCDVehicleId", ent)) && not ent:IsVehicle() then return false end

    return true
end

hook.Add("RCD:CanAccessVehicle", "RCD:Compatibility:CanAccessVehicle", function(ply, vehcTable, vehicleId)
    if RCD.CustomCheck && isfunction(RCD.CustomCheck[vehicleId]) then
        local customCheck = RCD.CustomCheck[vehicleId](ply, vehcTable, vehicleId)

        if isfunction(RCD.CustomCheck["*"]) then
            customCheck = RCD.CustomCheck["*"](ply, vehcTable, vehicleId)
        end
        
        return customCheck
    end
end)

hook.Add("VC_canChangeState", "RCD:VCMOD:Compatibility:VC_canChangeState", function(ent, id, new, old, ply)
    if not IsValid(ent) then return end

    if id == "CruiseOn" then
        local engineStatus = RCD.GetNWVariables("RCDEngine", ent)

        if not engineStatus then 
            return false
        end
    end
end)
]=])
A("addons/gms_realistic_cardealer/lua/","realistic_cardealer/vgui/cl_accordion.lua",[=[
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.7.6 (stable)
*/

local PANEL = {}

function PANEL:Init()
    self:SetButtonTall(RCD.ScrH*0.05)
    self:SetTextFont("RCD:Font:18")
    self:SetRightTextFont("RCD:Font:18")
    self:SetArrowFont("RCD:Font:17")
    self.RCDText = RCD.GetSentence("noText")
    self.RCDDeploy = false
    self.RCDSizeY = RCD.ScrH*0.15
    self.RCDParams = {}
    self.RCDSizeYPanel = 0
    self.RCDHoveredAlpha = 0
    self.RCDHoveredAlpha2 = 0
    self.RCDCanInteract = true

    timer.Simple(0.1, function()
        if not IsValid(self) then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- bf9a344aa27114bd3c721daeecc896aa47f304ffda46ef16622647d7032038e1
    
        self.Button = vgui.Create("DButton", self)
        self.Button:SetSize(self:GetWide(), self.RCDButtonSizeY)
        self.Button:SetText("")
        self.Button.Paint = function() end
        self.Button.DoClick = function()
            if not self.RCDCanInteract then return end

            self:Deploy(self.RCDSizeY)
        end
    end)
end

function PANEL:SetSizeY(number, notDeploy, bool)
    self.RCDBase = bool
    self.RCDSizeY = self.RCDSizeY - self.RCDSizeYPanel + number
    self.RCDSizeYPanel = number

    if not notDeploy then
        self:Deploy(self.RCDSizeY)
    end
end

function PANEL:Paint(w,h)
    self.RCDHoveredAlpha = Lerp(FrameTime()*3, self.RCDHoveredAlpha, 20)
    self.RCDHoveredAlpha2 = Lerp(FrameTime()*3, self.RCDHoveredAlpha2, 245)

    draw.RoundedBox(0, 0, 0, w, self.RCDButtonSizeY, ColorAlpha(RCD.Colors["white20"], self.RCDHoveredAlpha))
    draw.RoundedBox(0, 0, self.RCDButtonSizeY, w, h, RCD.Colors["white2"])
    
    if IsValid(self.Button) then
        local white = ColorAlpha(RCD.Colors["white"], self.RCDHoveredAlpha2)
        draw.DrawText(RCD.GetSentence(self.RCDText), self.RCDTextFont, RCD.ScrW*0.007, (self.RCDButtonSizeY - self.RCDTextFontSizeY)/2, white, TEXT_ALIGN_LEFT)
    
        draw.DrawText("▼", self.RCDArrowFont, w-RCD.ScrW*0.016, (self.RCDButtonSizeY - self.SetArrowFontSizeY)/2, RCD.Colors["grey30"], TEXT_ALIGN_LEFT)
    
        if isstring(self.RCDRightText) then
            draw.DrawText(self.RCDRightText, self.RCDRightTextFont, w-RCD.ScrW*0.017-self.RCDRightTextSizeX, (self.RCDButtonSizeY - self.SetRightTextFontSizeY)/2, white, TEXT_ALIGN_LEFT)
        end
    end
end

function PANEL:SetText(text)
    self.RCDText = text
end

function PANEL:SetInteract(bool)
    self.RCDCanInteract = bool
end

function PANEL:SetRightText(text)
    surface.SetFont("RCD:Font:17")
    self.RCDRightText, self.RCDRightTextSizeX, self.RCDRightTextSizeY = text, surface.GetTextSize(text)
end

function PANEL:SetTextFont(fontName)
    self.RCDTextFont = fontName

    surface.SetFont(fontName)
    self.RCDTextFontSizeY = select(2, surface.GetTextSize("AAA"))
end

function PANEL:SetRightTextFont(fontName)
    self.RCDRightTextFont = fontName

    surface.SetFont(fontName)
    self.SetRightTextFontSizeY = select(2, surface.GetTextSize("AAA"))
end

function PANEL:SetArrowFont(fontName)
    self.RCDArrowFont = fontName

    surface.SetFont(fontName)
    self.SetArrowFontSizeY = select(2, surface.GetTextSize("▼"))
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 62b7440abd9cee197e0e6087b748ef8266a27118b45c36c949a7b37a23938c4f

function PANEL:SetButtonTall(y)

    if IsValid(self.Button) then
        self.Button:SetTall(y)
    end
    self.RCDButtonSizeY = y
end

function PANEL:InitializeCategory(name, panelLink, letOpen, editVehicle)
    if not istable(RCD.ParametersConfig[name]) then return end

    local borderX, borderY = RCD.ScrW*0.0034, RCD.ScrH*0.005
    local sizeToSet = 0
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 1931d1305bee1ba9150637ec74769e631f9ad8c25598ff949dda213e93ea7401

    if istable(self.RCDParams) && #self.RCDParams != 0 then
        for k,v in ipairs(self.RCDParams) do
            if not IsValid(v) then continue end

            v:Remove()
        end
    end
    
    for line, elements in ipairs(RCD.ParametersConfig[name]) do
        local numberElements = #elements
        if not isnumber(numberElements) or not isnumber(self.RCDButtonSizeY) then continue end

        local sizeYUp = 0
        for k, v in ipairs(elements) do
            local sizeX = math.Round(self:GetWide()/numberElements - borderX - borderX/numberElements)
            local sizeY = self.RCDButtonSizeY+borderY*(line==1 and 1 or line)+((line-1)*self.RCDButtonSizeY)

            local posX = math.Round(sizeX*(k-1) + (borderX*k))
            
            local dPanel = vgui.Create("DPanel", self)
            dPanel:SetPos(posX-RCD.ScrW*0.00001, sizeY)
            dPanel.Paint = function(_,w,h)
                dPanel:SetSize(sizeX, v.sizeYPanel and RCD.ScrH*v.sizeYPanel + self.RCDSizeYPanel or self.RCDButtonSizeY)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 1931d1305bee1ba9150637ec74769e631f9ad8c25598ff949dda213e93ea7401
            
                local text = RCD.GetSentence(v.text)
                if text != "Lang Problem" then
                    draw.DrawText(text, "RCD:Font:13", RCD.ScrW*0.01, h*0.25, RCD.Colors["white100"], TEXT_ALIGN_LEFT)
                end

                if not v.disableBackgroundColor then
                    draw.RoundedBox(4,0,0,w,h,RCD.Colors["white2"])
                end
            end

            local params = vgui.Create(v.class, dPanel)
            params:SetSize(RCD.ScrW*v.sizeX, RCD.ScrH*v.sizeY)
            params:SetPos(RCD.ScrW*v.posX, RCD.ScrH*v.posY)
            if isfunction(v.func) then
                v.func(params, panelLink, editVehicle, self)
            end

            sizeYUp = sizeYUp + (v.sizeYPanel and RCD.ScrH*v.sizeYPanel + self.RCDSizeYPanel or self.RCDSizeYPanel )

            self.RCDParams[#self.RCDParams + 1] = dPanel
        end

        sizeToSet = sizeToSet + (sizeYUp == 0 and self.RCDButtonSizeY or sizeYUp) + borderY
    end
    
    self.RCDSizeY = sizeToSet + borderY

    if not letOpen then
        self:Deploy(sizeToSet + borderY)
    end
end

function PANEL:Deploy(size, force, noAnim)
    self.RCDDeploy = (force and force or !self.RCDDeploy)
    
    self:SizeTo(-1, self.RCDButtonSizeY + (self.RCDDeploy and (self.RCDBase and self.RCDSizeYPanel or size) or 0), (noAnim and 0 or 0.5))
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

derma.DefineControl("RCD:Accordion", "RCD Accordion", PANEL)
]=])
A("addons/gms_realistic_cardealer/lua/","realistic_cardealer/vgui/cl_button.lua",[=[
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.6.9 (stable)
*/

local PANEL = {}

function PANEL:Init()
    self:SetSize(RCD.ScrH*0.03, RCD.ScrH*0.03)
    self:SetText("")
    self.RCDBackgroundColor = RCD.Colors["white100"]
    self.RCDHoveredAlpha = 0
    self.RCDIcon = nil
    self.RCDAlignement = TEXT_ALIGN_LEFT
    self.RCDTextPos = 0
    self.RCDMinMaxLerp = {60, 0}
    self.RCDValue = RCD.GetSentence("invalidText")

    self:SetFont("RCD:Font:09")
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 92a5b9c8d5eedd14f055c620b3ac6527f3377b9ad3153a80c4693b96a3c2fe1a

function PANEL:SetValue(value)
    self.RCDValue = value
end

function PANEL:GetValue()
    return self.RCDValue or ""
end

function PANEL:SetBackgroundColor(color)
    self.RCDBackgroundColor = color
end

function PANEL:SetHoveredColor(color)
    self.RCDHoveredColor = color
end

function PANEL:SetIconMaterial(mat)
    self.RCDIcon = mat
end

function PANEL:SetTextAlignement(align) 
    self.RCDAlignement = align
end

function PANEL:Paint(w, h)
    self.RCDHoveredAlpha = Lerp(FrameTime()*3, self.RCDHoveredAlpha, (self:IsHovered() and self.RCDMinMaxLerp[1] or self.RCDMinMaxLerp[2]))
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f016ebd3c6ef6b95525bb945e04b45acfd75f7f84fcdee25932e2d0c0c947646

    surface.SetDrawColor(ColorAlpha(self.RCDBackgroundColor, self.RCDHoveredAlpha))
    surface.DrawRect(0, 0, w, h)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

    if self.RCDIcon then
        self.RCDTextPos = RCD.ScrW*0.025
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c672389c86b1912275f46066ae2f6658af865cf4cfd22393cd9e4f56bbd9b8fd

        RCD.DrawCircle(RCD.ScrW*0.012, h/2, h*0.4, 0, 360, RCD.Colors["white30"])
        
        surface.SetMaterial(self.RCDIcon)
        surface.SetDrawColor(RCD.Colors["white100"])
        surface.DrawTexturedRect(RCD.ScrW*0.012 - h*0.18, h/2-h*0.4/2, h*0.4, h*0.4)
    else
        self.RCDTextPos = self.RCDAlignement == TEXT_ALIGN_CENTER and w/2 or RCD.ScrW*0.005
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

    draw.SimpleText(self.RCDValue, self:GetFont(), self.RCDTextPos, h/2, RCD.Colors["white"], self.RCDAlignement, TEXT_ALIGN_CENTER)
end

derma.DefineControl("RCD:Button", "RCD Button", PANEL, "DButton")
]=])
A("addons/gms_realistic_cardealer/lua/","realistic_cardealer/vgui/cl_checkbox.lua",[=[
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.6.9 (stable)
*/

local PANEL = {}

function PANEL:Init()
    self:SetText("")
    self:SetSize(RCD.ScrW*0.1949, RCD.ScrH*0.05)
    self.RCDLerp = 0
    self.RCDActivate = false
    self.RCDLerpColor = RCD.Colors["white0"]
end

function PANEL:Paint(w,h)
    self.RCDLerp = Lerp(FrameTime()*12, self.RCDLerp, self.RCDActivate and h/2 or 0)

    RCD.DrawCircle(w/2, h/2, h/2, 0, 360, RCD.Colors["grey84"])
    RCD.DrawCircle(w/2, h/2, self.RCDLerp, 0, 360, RCD.Colors["purple"])
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

    local scale = math.floor(self.RCDLerp)*1.2
    local divisedScale = math.floor(scale/2)

    self.RCDLerpColor = RCD.LerpColor(FrameTime()*12, self.RCDLerpColor, (self.RCDActivate and RCD.Colors["white200"] or RCD.Colors["white0"]))
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f016ebd3c6ef6b95525bb945e04b45acfd75f7f84fcdee25932e2d0c0c947646

    surface.SetDrawColor(self.RCDLerpColor)
	surface.SetMaterial(RCD.Materials["icon_check"])
	surface.DrawTexturedRect(w/2-h*0.3, h/2-h*0.3, h*0.6, h*0.6)
end

function PANEL:DoClick()
    self.RCDActivate = !self.RCDActivate
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f016ebd3c6ef6b95525bb945e04b45acfd75f7f84fcdee25932e2d0c0c947646

    self:OnChange(self.RCDActivate)
end

function PANEL:GetActive()
    return self.RCDActivate
end

function PANEL:SetActive(bool)
    self.RCDActivate = bool
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

derma.DefineControl("RCD:CheckBox", "RCD CheckBox", PANEL, "DButton")
]=])
A("addons/gms_realistic_cardealer/lua/","realistic_cardealer/vgui/cl_circular_avatar.lua",[=[
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.6.9 (stable)
*/

local PANEL = {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 92a5b9c8d5eedd14f055c620b3ac6527f3377b9ad3153a80c4693b96a3c2fe1a

function PANEL:Init()
    self.RCDAvatar = vgui.Create("AvatarImage", self)
    self.RCDAvatar:Dock(FILL)
    self.RCDAvatar:SetPaintedManually(true)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f35ce2e7e52ac1f514ef42555b4662aeee05dfdbb3225ab43d7c10e841d36c43
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

function PANEL:Paint(w, h)
    render.ClearStencil()
    render.SetStencilEnable(true)

    render.SetStencilWriteMask(1)
    render.SetStencilTestMask(1)

    render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
    render.SetStencilPassOperation(STENCILOPERATION_ZERO)
    render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
    render.SetStencilReferenceValue(1)

    RCD.DrawCircle(w/2, h/2, w/2, 0, 380, RCD.Colors["white"])

    render.SetStencilFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
    render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
    render.SetStencilReferenceValue(1)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

    self.RCDAvatar:PaintManual()

    render.SetStencilEnable(false)
    render.ClearStencil()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

vgui.Register("RCD:CircularAvatar", PANEL)
]=])
A("addons/gms_realistic_cardealer/lua/","realistic_cardealer/vgui/cl_colormixer.lua",[=[
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.6.9 (stable)
*/

local PANEL = {}
  
local function slider()
    local slider = vgui.Create("Panel")
    slider.BarX = 0
    slider.Material = RCD.Materials["colorsBar"]

    function slider:PrePaint(w, h)
        RCD.RoundedTextureRect(4, 0, 0, w, h, self.Material, RCD.Colors["white"])
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 92a5b9c8d5eedd14f055c620b3ac6527f3377b9ad3153a80c4693b96a3c2fe1a
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f35ce2e7e52ac1f514ef42555b4662aeee05dfdbb3225ab43d7c10e841d36c43

    function slider:Paint(w, h)
        self:PrePaint(w, h)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
        
        RCD.MaskStencil(function()
            RCD.DrawCircle(self.BarX-h/2, h/2, h*0.3, h*0.3, 360, RCD.Colors["white"])
        end, function()
            RCD.DrawCircle(self.BarX-h/2, h/2, h*0.4, h*0.4, 360, RCD.Colors["white"])
        end, true)
    end

    function slider:OnCursorMoved(x, y)
        if not input.IsMouseDown(MOUSE_LEFT) then return end

        local color = self:GetPosColor(x, y)
        if color then
            self.Color = color
            self:OnChange(color)
        end

        self.BarX = math.Clamp(x, 0, self:GetWide()-2)
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 2adf29fddf4d2b7a5e0cb5b4bc7814dc9325cc2f08ad5b20ef4e533567ffec9e

    function slider:GetBarX()
        return self.BarX/self:GetWide()
    end

    function slider:SetBarX(x)
        self.BarX = math.Clamp(self:GetWide()*x, 0, self:GetWide()-2)
    end

    function slider:OnMousePressed(code)
        self:MouseCapture(true)
        self:OnCursorMoved(self:CursorPos())
    end

    function slider:OnMouseReleased(code)
        self:MouseCapture(false)
        self:OnCursorMoved(self:CursorPos())
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

    function slider:GetPosColor(x, y)
        local w = x/self:GetWide()*self.Material:Width()
        local h = y/self:GetTall()*self.Material:Height()

        w = math.Clamp(w, 0, self.Material:Width()-1)
        h = math.Clamp(h, 0, self.Material:Height()-1)

        return self.Material:GetColor(w, h), w, h
    end

    return slider
end

function PANEL:Init()
    self:SetSize(RCD.ScrW*0.2, RCD.ScrH*0.35)

    self.colorCube = vgui.Create("DColorCube", self)
    self.colorCube:Dock(FILL)
    self.colorCube.PaintOver = nil
    self.colorCube.Knob:SetSize(10, 10)
    self.colorCube.Knob.Paint = function(panel, w, h)
        RCD.MaskStencil(function()
            RCD.DrawCircle(w/2, h/2, w/2.5, 0, 360, RCD.Colors["white"])
        end, function()
            RCD.DrawCircle(w/2, h/2, w/2, 0, 360, RCD.Colors["white"])
        end, true)
    end

    local colorCube = self.colorCube
    
    function colorCube.BGValue:Paint(w, h)
        RCD.MaskStencil(function()
            RCD.DrawRoundedRect(4, 0, 0, w, h)
        end, function()
            self:PaintAt(0, 0, w, h)
        end)
    end

    function colorCube.BGSaturation:Paint(w, h)
        RCD.MaskStencil(function()
            RCD.DrawRoundedRect(4, 0, 0, w, h)
        end, function()
            self:PaintAt(0, 0, w, h)
        end)
    end
    
    function colorCube:Paint(w, h)
        RCD.MaskStencil(function()
            RCD.DrawRoundedRect(4, 0, 0, w, h)
        end, function()
            surface.SetDrawColor(self.m_BaseRGB.r, self.m_BaseRGB.g, self.m_BaseRGB.b, 255)
            self:DrawFilledRect()
        end)
    end
    
    local barsContainer = vgui.Create("Panel", self)
    barsContainer:Dock(BOTTOM)
    barsContainer:DockMargin(0, 0, 0, -RCD.ScrH*0.004)
    barsContainer:SetZPos(1)
    barsContainer:InvalidateParent(true)
    barsContainer:SetTall(RCD.ScrH*0.026)

    local colorBar = slider()
    colorBar:SetParent(barsContainer)
    colorBar:Dock(TOP)
    colorBar:InvalidateParent(true)
    colorBar:DockMargin(0, RCD.ScrH*0.004, 0, -RCD.ScrH*0.004)
    colorBar:SetTall(barsContainer:GetTall()*0.4)

    function colorBar:OnChange(color)
        local sX, sY = colorCube:GetSlideX(), colorCube:GetSlideY()
        colorCube:SetColor(color)

        colorCube:SetSlideX(sX)
        colorCube:SetSlideY(sY)
    end

    local saturationBar = slider()
    saturationBar:SetParent(barsContainer)
    saturationBar:Dock(BOTTOM)
    saturationBar:InvalidateParent(true)
    saturationBar:SetTall(barsContainer:GetTall()*0.3)
    saturationBar.Material = RCD.Materials["gratientBar"]
    
    function colorCube:GetColorAt(x, y)
        x = x or self:GetSlideX()
        y = y or self:GetSlideY()
        return HSVToColor(ColorToHSV(self.m_BaseRGB), 1-x, 1-y)
    end

    function saturationBar:PrePaint(w, h)
        RCD.DrawRoundedRect(4, 0, 0, w, h, RCD.Colors["white"])
        RCD.RoundedTextureRect(4, 0, 0, w, h, self.Material, colorCube:GetColorAt(0))
    end
    
    function saturationBar:OnChange(color)
        colorCube:SetSlideX(1-saturationBar:GetBarX())
    end

    function colorCube:OnUserChanged(color)
        saturationBar:SetBarX(1-self:GetSlideX())
    end
    
    function colorCube:SetColorG(color)
        self:SetColor(color)
        saturationBar:SetBarX(1-self:GetSlideX())
    end
    
    local colorsContainer = vgui.Create("Panel", self)
    colorsContainer:Dock(BOTTOM)
    colorsContainer:DockMargin(0, RCD.ScrW*0.007, 0, RCD.ScrW*0.004)
    colorsContainer:SetTall(RCD.ScrH*0.1225)
    colorsContainer:InvalidateParent(true)  

    local layout = vgui.Create("DIconLayout", colorsContainer)
    layout:Dock(FILL)
    layout:InvalidateParent(true)
    layout:SetSpaceX(RCD.ScrW*0.0024)
    layout:SetSpaceY(RCD.ScrH*0.004)
    layout.Items = {}

    local cols = 10
    local rows = math.ceil(#RCD.ColorPaletteColors/cols)

    for i, v in ipairs(RCD.ColorPaletteColors) do
        local item = vgui.Create("DButton", layout)
        item:SetSize(RCD.ScrH*0.021, RCD.ScrH*0.021)
        item:SetText("")
        function item:DoClick()
            colorCube:SetColorG(v)
            colorCube.OnUserChanged(colorCube, v)
        end

        function item:Paint(w, h)
            RCD.DrawCircle(w/2, h/2, h*0.5, 0, 360, v)
        end
        layout.Items[#layout.Items + 1] = item
    end

    self:SetColor(RCD.Colors["white"])

    return frame
end

function PANEL:GetColor()
    return (self.colorCube:GetRGB() or RCD.Colors["white"])
end

function PANEL:SetColor(color)
    self.colorCube:SetRGB(color or RCD.Colors["white"])
    self.colorCube:SetColor(color or RCD.Colors["white"])
    self.colorCube.OnUserChanged(self.colorCube, color or RCD.Colors["white"])
end

function PANEL:Paint() end

derma.DefineControl("RCD:ColorPicker", "RCD ColorPicker", PANEL, "DPanel")
]=])
A("addons/gms_realistic_cardealer/lua/","realistic_cardealer/vgui/cl_dcombobox.lua",[=[
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.6.9 (stable)
*/

local PANEL = {}

function PANEL:Init()
    self:SetText("")
    self:SetSize(RCD.ScrW*0.1949, RCD.ScrH*0.05)
    self:SetFont("RCD:Font:13")
    self:SetTextColor(RCD.Colors["white100"])
    self.RCDRounded = 0
end

function PANEL:SetRounded(number)
    self.RCDRounded = (number or 0)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 92a5b9c8d5eedd14f055c620b3ac6527f3377b9ad3153a80c4693b96a3c2fe1a

function PANEL:Paint(w,h)
    draw.RoundedBox(self.RCDRounded, 0, 0, w, h, RCD.Colors["white5"])
    self:DrawTextEntryText(RCD.Colors["white100"], RCD.Colors["white100"], RCD.Colors["white100"])
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c672389c86b1912275f46066ae2f6658af865cf4cfd22393cd9e4f56bbd9b8fd

derma.DefineControl("RCD:DComboBox", "RCD DComboBox", PANEL, "DComboBox")
]=])
A("addons/gms_realistic_cardealer/lua/","realistic_cardealer/vgui/cl_dmodel.lua",[=[
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.6.9 (stable)
*/

local PANEL = {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c672389c86b1912275f46066ae2f6658af865cf4cfd22393cd9e4f56bbd9b8fd

function PANEL:Init()
    self:SetSize(RCD.ScrW*0.4, RCD.ScrH*0.525)
    self:SetModel("models/airboat.mdl")
    self.RCDZoom = true
    self.RCDCanRotate = true
    self.RCDFocusEnt = nil
    self.RCDLerpFOV = 43
    self.RCDFOVBase = 43
    self.RCDLerpScale = 1
    self.RCDScale = 1
    self.RCDLerpVector = RCD.Constants["vectorOrigin"]
    self.RCDVector = RCD.Constants["vectorOrigin"]
    self.RCDStartAng = 0
    self.MinMaxLerp = {0, 0}
    
    if IsValid(self.Entity) then
        local mn, mx = self.Entity:GetRenderBounds()
        local size = 0
        size = math.max(size, math.abs(mn.x)+math.abs(mx.x))
        size = math.max(size, math.abs(mn.y)+math.abs(mx.y))
        size = math.max(size, math.abs(mn.z)+math.abs(mx.z))
    
        self:SetFOV(43)
        self:SetCamPos(Vector(size, size, 100))
        self:SetLookAt((mn+mx) * 0.3)
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f35ce2e7e52ac1f514ef42555b4662aeee05dfdbb3225ab43d7c10e841d36c43

function PANEL:Zoom()
    self.RCDZoom = !self.RCDZoom
end

function PANEL:CanRotateCamera(bool)
    self.RCDCanRotate = bool
end

function PANEL:SetFocusEntity(ent)
    self.RCDFocusEnt = ent
end

function PANEL:RCDSetFOV(number)
    self.RCDFOV = number
end

function PANEL:RCDSetFOVBase(number)
    self.RCDFOVBase = number
end

function PANEL:RCDSetScale(number)
    self.RCDScale = number
    self.RCDScale = number
end

function PANEL:Think()
    -- if isnumber(self.RCDFOV) then
    --     self.RCDLerpFOV = Lerp(FrameTime()*3, self.RCDLerpFOV, self.RCDFOV)
    --     self:SetFOV(self.RCDLerpFOV)
    -- end

    if isnumber(self.RCDScale) then
        self.RCDLerpScale = Lerp(FrameTime()*3, self.RCDLerpScale, self.RCDScale)
    
        if IsValid(self.Entity) then
            self.Entity:SetModelScale(self.RCDLerpScale)
        end
    end

    if isvector(self.RCDVector) then
        self.RCDLerpVector = LerpVector(FrameTime()*3, self.RCDLerpVector, self.RCDVector)
    end

    if not self:IsHovered() && not isnumber(self.RCDStartAng) or not IsValid(self.RCDFocusEnt) then return end

    local CurX, CurY = self:ScreenToLocal(gui.MouseX(), gui.MouseY())

    if input.IsMouseDown(MOUSE_LEFT) && self.RCDCanRotate then
        if not self.forceRotate then
            if not LocalPlayer():RCDCanAccessVehicle(RCD.ClientTable["vehicleId"]) then return end
        end

        if not isnumber(self.RCDStartAng) then self.RCDStartAng = CurX end
        
        local ang = self.RCDFocusEnt:GetAngles()
        local newAng = ang.yaw-((self.RCDStartAng-CurX)/self:GetWide())*2
        
        self.RCDFocusEnt:SetAngles(Angle(ang.pitch, newAng, ang.roll))

    else
        self.RCDStartAng = nil
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f016ebd3c6ef6b95525bb945e04b45acfd75f7f84fcdee25932e2d0c0c947646

function PANEL:DrawModel()
    if not IsValid(self.Entity) then return end
    
    self.Entity:DrawModel()

    for k, wheel in ipairs(self.Entity["wheels"] or {}) do
        if not IsValid(wheel) then continue end

        wheel:DrawModel()
    end
end

function PANEL:RemoveWheels()
    for k, wheel in ipairs(self.Entity["wheels"] or {}) do
        if not IsValid(wheel) then continue end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c672389c86b1912275f46066ae2f6658af865cf4cfd22393cd9e4f56bbd9b8fd

        wheel:Remove()
    end
end

function PANEL:SetParams(paramsTbl, ent, bool, withoutLerp)
    if not IsValid(ent) then return end
    if not istable(paramsTbl) then return end

    -- if isnumber(paramsTbl["fov"]) then
    --     if withoutLerp then
    --         self:SetFOV(self.RCDFOVBase + paramsTbl["fov"])
    --     else
    --         self:RCDSetFOV(self.RCDFOVBase + paramsTbl["fov"])
    --     end
    -- end

    if isnumber(paramsTbl["scale"]) then
        if withoutLerp then
            ent:SetModelScale(paramsTbl["scale"])
            self.RCDLerpScale = paramsTbl["scale"]
            self.RCDScale = paramsTbl["scale"]
        else
            self:RCDSetScale(paramsTbl["scale"])
        end
    end
    if isangle(paramsTbl["angle"]) then
        ent:SetAngles(paramsTbl["angle"]+(!bool and RCD.Constants["angleParams"] or RCD.Constants["angleOrigin"]))
    end
    if isvector(paramsTbl["vector"]) then
        local vector = (paramsTbl["addon"] == "simfphys") and Vector(0, paramsTbl["vector"].y, paramsTbl["vector"].z) or paramsTbl["vector"]

        if withoutLerp then
            self:SetLookAt(vector)
        else
            self.RCDVector = vector
        end
    end
    if istable(paramsTbl["defaultColor"]) then
        ent.RCDColor = paramsTbl["defaultColor"]
        if IsValid(panel) then panel:SetColor(paramsTbl["defaultColor"]) end
    end
    if isnumber(paramsTbl["skin"]) then
        ent:SetSkin(paramsTbl["skin"])
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

    timer.Simple(0, function()
        if not IsValid(ent) then return end
        ent.RCDVisible = true
    end)
end

function PANEL:LayoutEntity()
    return
end

function PANEL:DoClick()
    if not IsValid(self.Entity) then return end
    
    self.RCDStartAng = self.Entity:GetAngles().yaw
end

derma.DefineControl("RCD:DModel", "RCD DModel", PANEL, "DModelPanel")
]=])
A("addons/gms_realistic_cardealer/lua/","realistic_cardealer/vgui/cl_dscroll.lua",[=[
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.6.9 (stable)
*/

local PANEL = {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

function PANEL:Init()
    local sbar = self:GetVBar()
    sbar:SetWide(RCD.ScrW*0.003)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f016ebd3c6ef6b95525bb945e04b45acfd75f7f84fcdee25932e2d0c0c947646

    function sbar:Paint(w, h)
        draw.RoundedBox(0, 0, 0, w, h, RCD.Colors["grey30"])
    end
    function sbar.btnUp:Paint(w, h)
        draw.RoundedBox(0, 0, 0, w, h, RCD.Colors["grey30"])
    end
    function sbar.btnDown:Paint(w, h)
        draw.RoundedBox(0, 0, 0, w, h, RCD.Colors["grey30"])
    end
    function sbar.btnGrip:Paint(w, h)
        draw.RoundedBox(0, 0, 0, w, h, RCD.Colors["grey30"])
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c672389c86b1912275f46066ae2f6658af865cf4cfd22393cd9e4f56bbd9b8fd
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f35ce2e7e52ac1f514ef42555b4662aeee05dfdbb3225ab43d7c10e841d36c43
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 92a5b9c8d5eedd14f055c620b3ac6527f3377b9ad3153a80c4693b96a3c2fe1a

derma.DefineControl("RCD:DScroll", "RCD DScroll", PANEL, "DScrollPanel")
]=])
A("addons/gms_realistic_cardealer/lua/","realistic_cardealer/vgui/cl_dtextentry.lua",[=[
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.6.9 (stable)
*/

local PANEL = {}

function PANEL:Init()
    self.entry = vgui.Create("DTextEntry", self)
    self.entry:Dock(FILL)
    self.entry:DockMargin(RCD.ScrW*0.0035, 0, 0, 0)
    self.entry:SetText("")
    self.entry:SetDrawLanguageID(false)
    self.entry:SetFont("RCD:Font:13")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 92a5b9c8d5eedd14f055c620b3ac6527f3377b9ad3153a80c4693b96a3c2fe1a
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
    
    self.entry.RCDPlaceHolder = ""
    self.entry.RCDBackgroundColor = RCD.Colors["white5"]
    self.entry.RCDRounded = 0
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

    self.entry.Paint = function(pnl,w,h)
        pnl:DrawTextEntryText(RCD.Colors["white100"], RCD.Colors["white100"], RCD.Colors["white100"])
    end

    self.entry.OnGetFocus = function()
        if string.Trim(self.entry:GetValue()) == "" or tostring(self.entry:GetValue()) == tostring(self.entry.RCDPlaceHolder) then
            self.entry:SetValue("")
        end
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f016ebd3c6ef6b95525bb945e04b45acfd75f7f84fcdee25932e2d0c0c947646
    
    self.entry.OnLoseFocus = function()
        if string.Trim(self.entry:GetValue()) == "" then
            self.entry:SetText(self.entry.RCDPlaceHolder)
        end
    end
end

function PANEL:BackGroundColor(color)
    self.entry.RCDBackgroundColor = color
end

function PANEL:SetPlaceHolder(text)
    self.entry.RCDPlaceHolder = text
    self.entry:SetText(self.entry.RCDPlaceHolder)
end

function PANEL:SetNumeric()
    self.entry:SetNumeric(true)
end

function PANEL:SetRounded(number)
    self.entry.RCDRounded = (number or 0)
end

function PANEL:GetText()
    return self.entry:GetText()
end

function PANEL:SetText(text)
    return self.entry:SetText(text)
end

function PANEL:Paint(w,h) 
    draw.RoundedBox(self.entry.RCDRounded, 0, 0, w, h, self.entry.RCDBackgroundColor)
end

derma.DefineControl("RCD:TextEntry", "RCD TextEntry", PANEL, "DPanel")
]=])
A("addons/gms_realistic_cardealer/lua/","realistic_cardealer/vgui/cl_slider.lua",[=[
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.6.9 (stable)
*/

local PANEL = {}

function PANEL:Init()
    self:SetSize(RCD.ScrW*0.1949, RCD.ScrH*0.5)
    self:SetMinMax(0, 1)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 2adf29fddf4d2b7a5e0cb5b4bc7814dc9325cc2f08ad5b20ef4e533567ffec9e
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

    function self.Slider.Knob:Paint(w, h)
	    draw.NoTexture()
        RCD.DrawCircle(w/2, h/2, h/3.5, 0, 360, RCD.Colors["white"])
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 92a5b9c8d5eedd14f055c620b3ac6527f3377b9ad3153a80c4693b96a3c2fe1a

    function self.Slider:Paint() end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
    
    function self:Paint(w,h)
        local coef = math.Remap(self:GetValue(), self:GetMin(), self:GetMax(), 0, 1)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

        draw.RoundedBox(0, 0, h*0.5-RCD.ScrH*0.005/2, w*0.99, RCD.ScrH*0.005, RCD.Colors["grey"])
        draw.RoundedBox(0, 0, h*0.5-RCD.ScrH*0.005/2, w*coef*0.99, RCD.ScrH*0.005, RCD.Colors["purple"])
    end

    self.TextArea:SetVisible(false)
    self.Label:SetVisible(false)
end

derma.DefineControl("RCD:Slider", "RCD Slider", PANEL, "DNumSlider")
]=])
A("addons/gms_realistic_cardealer/lua/","realistic_cardealer/vgui/cl_slider_button.lua",[=[
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.6.9 (stable)
*/

local PANEL = {}

function PANEL:Init()
    self.Incline = 0
    self.RCDPoly = {}
    self.RCDColor = RCD.Colors["white"]
    self.RCDIcon = RCD.Materials["icon_car"]
    self.RCDIconColor = RCD.Colors["white"]
    self.RCDIconPosX = nil
    self.RCDValue = nil
    self.ColorLerp = 5
    self.MinMaxLerp = {0, 0}
    self:SetText("")
    self:SetSize(RCD.ScrH*0.1, RCD.ScrH*0.1)
end

function PANEL:InclineButton(number)
    self.Incline = (number or 0)
    self:ReloadPoly()
end

function PANEL:SetButtonColor(color)
    self.RCDColor = (color or RCD.Colors["white"])
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 92a5b9c8d5eedd14f055c620b3ac6527f3377b9ad3153a80c4693b96a3c2fe1a

function PANEL:SetIconColor(color)
    self.RCDIconColor = (color or RCD.Colors["white"])
end

function PANEL:SetCustomIconPos(value)
    self.RCDIconPosX = value
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

function PANEL:SetValue(value)
    self.RCDValue = value
end

function PANEL:SetIconMaterial(mat)
    self.RCDIcon = mat
end

function PANEL:ReloadPoly()
    local w, h = self:GetSize()

    self.RCDPoly = {
        {x = self.Incline, y = 0},
        {x = w, y = 0},
        {x = w-self.Incline, y = h},
        {x = 0, y = h},
    }
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f016ebd3c6ef6b95525bb945e04b45acfd75f7f84fcdee25932e2d0c0c947646

function PANEL:OnSizeChanged(newWidth, newHeight)
    self:ReloadPoly()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f016ebd3c6ef6b95525bb945e04b45acfd75f7f84fcdee25932e2d0c0c947646

function PANEL:Paint(w,h)
    self.ColorLerp = Lerp(FrameTime()*2, self.ColorLerp, (self:IsHovered() and self.MinMaxLerp[1] or self.MinMaxLerp[2]))

	surface.SetDrawColor(ColorAlpha(self.RCDColor, self.ColorLerp))
	draw.NoTexture()
	surface.DrawPoly(self.RCDPoly)
    
    local iconSizeX, iconSizeY, iconPosX, iconPosY
    if self.RCDIcon != nil then
        iconSizeX, iconSizeY = RCD.ScrH*0.02, RCD.ScrH*0.02
        iconPosX, iconPosY = (self.RCDIconPosX != nil and self.RCDIconPosX or (w/1.9-iconSizeX/2)), (h/2-iconSizeY/2)

        surface.SetDrawColor(self.RCDIconColor)
        surface.SetMaterial(self.RCDIcon)
        surface.DrawTexturedRect(iconPosX, iconPosY, iconSizeX, iconSizeY)
    end

    if self.RCDValue != nil then
        draw.SimpleText(self.RCDValue, "RCD:Font:04", (iconPosX or 0)+(iconSizeX or 0)+w*0.055, h/2, RCD.Colors["white"], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 92a5b9c8d5eedd14f055c620b3ac6527f3377b9ad3153a80c4693b96a3c2fe1a

derma.DefineControl("RCD:SlideButton", "RCD SlideButton", PANEL, "DButton")
]=])
A("addons/gms_realistic_cardealer/lua/","realistic_cardealer/vgui/cl_slider_vehc.lua",[=[
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.6.9 (stable)
*/

local PANEL = {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 2adf29fddf4d2b7a5e0cb5b4bc7814dc9325cc2f08ad5b20ef4e533567ffec9e

function PANEL:Init()
    self:SetSize(RCD.ScrH*0.3, RCD.ScrH*0.027)
    self.RCDText = RCD.GetSentence("invalidText")
    self.RCDMax = 170
    self.RCDValue = 165
    self.RCDLerp = 0
end

function PANEL:SetMaxValue(value)
    self.RCDMax = value
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f35ce2e7e52ac1f514ef42555b4662aeee05dfdbb3225ab43d7c10e841d36c43

function PANEL:SetActualValue(value)
    self.RCDValue = value
end

function PANEL:Paint(w,h)
    draw.DrawText(self.RCDText, "RCD:Font:06", 0, 0, RCD.Colors["white"], TEXT_ALIGN_LEFT)
    draw.SimpleText(self.RCDValue, "RCD:Font:07", w-(h/2), h/2, RCD.Colors["white80"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 92a5b9c8d5eedd14f055c620b3ac6527f3377b9ad3153a80c4693b96a3c2fe1a

    local pourcent = math.Clamp(self.RCDValue*100/self.RCDMax/100, 0, 1)
    
    self.RCDLerp = Lerp(FrameTime()*5, self.RCDLerp, (pourcent*(w-h*1.2)))
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f016ebd3c6ef6b95525bb945e04b45acfd75f7f84fcdee25932e2d0c0c947646

    draw.RoundedBox(0, 0, h-RCD.ScrH*0.0055, w-h*1.2, RCD.ScrH*0.0055, RCD.Colors["white30"])
    draw.RoundedBox(0, 0, h-RCD.ScrH*0.0055, self.RCDLerp, RCD.ScrH*0.0055, RCD.Colors["purple"])
    draw.RoundedBox(0, w-h, 0, h, h, RCD.Colors["white30"])
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

function PANEL:SetText(text)
    self.RCDText = text
end

derma.DefineControl("RCD:SlideVehicle", "RCD SlideVehicle", PANEL, "DPanel")
]=])
A("addons/gms_realistic_cardealer/lua/","realistic_cardealer/vgui/cl_toggle.lua",[=[
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.6.9 (stable)
*/

local PANEL = {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 2adf29fddf4d2b7a5e0cb5b4bc7814dc9325cc2f08ad5b20ef4e533567ffec9e
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f35ce2e7e52ac1f514ef42555b4662aeee05dfdbb3225ab43d7c10e841d36c43
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

function PANEL:Init()
    self:SetSize(RCD.ScrW*0.023, RCD.ScrH*0.019)
    self:SetText("")
    self.RCDLerp = 0
    self.RCDActivate = true
    self.RCDLerpColor = RCD.Colors["purple"]
    self.RCDCanChange = true
end

function PANEL:ChangeStatut(bool)
    self.RCDActivate = bool
end

function PANEL:GetStatut()
    return self.RCDActivate
end

function PANEL:CanChange(bool)
    self.RCDCanChange = bool
end

function PANEL:Paint(w,h)
    self.RCDLerp = Lerp(FrameTime()*5, self.RCDLerp, (self.RCDActivate and w*0.44 or 0))
    self.RCDLerpColor = RCD.LerpColor(FrameTime()*5, self.RCDLerpColor, (self.RCDActivate && self.RCDCanChange and RCD.Colors["purple"] or RCD.Colors["grey"]))

    RCD.DrawElipse(0, 0, w, h, self.RCDLerpColor, false, false)
    -- SUNSET PERF 22/12/2026 : x au demi-pixel, DrawCircle garde un cercle par position (un neuf par image sinon)
    RCD.DrawCircle(math.Round((w*0.28 + self.RCDLerp)*2)/2, h*0.5, h*0.4, 0, 360, RCD.Colors["white"])
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 92a5b9c8d5eedd14f055c620b3ac6527f3377b9ad3153a80c4693b96a3c2fe1a
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

function PANEL:DoClick()
    if not self.RCDCanChange then return end

    self.RCDActivate = !self.RCDActivate
    self:OnChange()
end

derma.DefineControl("RCD:Toggle", "RCD Toggle", PANEL, "DButton")
]=])
A("addons/gms_realistic_cardealer/lua/","realistic_cardealer/vgui/cl_vehicle_button.lua",[=[
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.7.6 (stable)
*/

local PANEL = {}

function PANEL:Init()
    self:SetSize(RCD.ScrW*0.1949, RCD.ScrH*0.05)
    self:InclineButton(RCD.ScrW*0.055)
    self:SetText("")
    self:SetIconMaterial(nil)
    self.MinMaxLerp = {15, 5}
    self.VehicleName = RCD.GetSentence("invalidText")
    self.VehiclePrice = 0
    self.RCDSelected = nil
    self.RCDUniqueId = nil
    self.RCDCustomText = nil
    self.Fake = false
end

function PANEL:SetName(name)
    self.VehicleName = (name or RCD.GetSentence("undefined"))
end

function PANEL:SetPrice(price)
    self.VehiclePrice = (tonumber(price) or 0)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

function PANEL:SetCustomText(text)
    self.RCDCustomText = text
end

function PANEL:SetFake(bool)
    self.Fake = bool
end

function PANEL:SetUniqueId(uniqueId)
    self.RCDUniqueId = uniqueId
end

function PANEL:PaintOver(w,h)
    if self.Fake then return end
    
    local money = LocalPlayer():RCDGetMoney()
    local bought = RCD.ClientTable["vehiclesBought"][self.RCDUniqueId]

    draw.SimpleText(self.VehicleName, "RCD:Font:06", w/2.3, h*0.78, RCD.Colors["white"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- bf9a344aa27114bd3c721daeecc896aa47f304ffda46ef16622647d7032038e1
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 1931d1305bee1ba9150637ec74769e631f9ad8c25598ff949dda213e93ea7401

    if bought then
        draw.SimpleText(RCD.GetSentence("owned"), "RCD:Font:08", w/2.3, h*0.9, RCD.Colors["green97"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    else
        local textUnder
        if isstring(self.RCDCustomText) then
            textUnder = self.RCDCustomText
        else
            textUnder = self.VehiclePrice <= 0 and RCD.GetSentence("free") or RCD.formatMoney(self.VehiclePrice)
        end

        draw.SimpleText(textUnder, "RCD:Font:08", w/2.3, h*0.9, ((money < self.VehiclePrice) or isstring(self.RCDCustomText)) and RCD.Colors["red202"] or RCD.Colors["green97"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local bought = RCD.ClientTable["vehiclesBought"][self.RCDUniqueId]
    
    if bought then
        RCD.DrawCircle(w*0.91, h*0.1, h*0.06, 0, 360, RCD.Colors["purple"])

        surface.SetDrawColor(RCD.Colors["white"])
        surface.SetMaterial(RCD.Materials["icon_check"])
        surface.DrawTexturedRect(w*0.91-h*0.07/2, h*0.1-h*0.07/2, h*0.07, h*0.07)
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 84e90a8c49a6cc20013a6c91ac1f0df888213cf58c0015b4f8a5edb4ba00fca8

    if not LocalPlayer():RCDCanAccessVehicle(self.RCDUniqueId) then
        if not bought then
            RCD.DrawCircle(w*0.91, h*0.1, h*0.06, 0, 360, RCD.Colors["yellow"])

            surface.SetDrawColor(RCD.Colors["white"])
            surface.SetMaterial(RCD.Materials["icon_star"])
            surface.DrawTexturedRect(w*0.91-h*0.07/2, h*0.1-h*0.07/2, h*0.07, h*0.07)
        end

        surface.SetDrawColor(RCD.Colors["white100"])
        surface.SetMaterial(RCD.Materials["lock"])
        surface.DrawTexturedRect(w*0.845, h*0.07, h*0.07, h*0.07)
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

    if not IsValid(self.vehicleModel) then return end

    local bool = self.vehicleModel:IsHovered()
    self.ColorLerp = Lerp(FrameTime()*3, self.ColorLerp, (bool or self.RCDSelected) and self.MinMaxLerp[1] or self.MinMaxLerp[2])
        
    local model = self.vehicleModel:GetModel()

    if isstring(model) then
        if IsValid(self.vehicleModel) && isstring(self.vehicleTextModel) && self.vehicleModel:GetModel():lower() != self.vehicleTextModel:lower() then
            self.vehicleModel:SetModel(self.vehicleTextModel)  
        end
    end
end

function PANEL:SetSelectedButton(bool)
    self.RCDSelected = bool
end

function PANEL:SetModel(mdl)
    self.vehicleTextModel = mdl

    self.vehicleModel = vgui.Create("RCD:DModel", self)
    self.vehicleModel:Dock(FILL)
    self.vehicleModel:DockMargin(RCD.ScrW*0.025,0,RCD.ScrW*0.03,RCD.ScrH*0.025)
    self.vehicleModel:SetFOV(55)
    self.vehicleModel:SetModel("models/hunter/blocks/cube025x025x025.mdl")
    self.vehicleModel:CanRotateCamera(false)
end

derma.DefineControl("RCD:VehicleButton", "RCD VehicleButton", PANEL, "RCD:SlideButton")
]=])
A("addons/gms_sam/lua/","sam/cl_adverts.lua",[=[
if SAM_LOADED then return end

local sam = sam
local config = sam.config

local times = {}

local entry_OnValueChange = function(s)
	s:SetTall(s:GetNumLines() * (sam.SUI.Scale(16) --[[font size]] + 1) + 1 + 2)
end

local entry_OnEnter = function(s)
	local ads = config.get("Adverts")
	local txt = s:GetText()
	if txt == "" then
		s:Remove()
		if s.i then
			table.remove(ads, s.i)
		end
	else
		if txt == s.ad then return end
		ads[s.i] = txt
		s.ad = txt
	end
	config.set("Adverts", ads, true)
end

local entry_OnKeyCodeTyped = function(s, code)
	if code == KEY_ENTER then
		s:old_OnKeyCodeTyped(code)
		return true
	else
		return s:old_OnKeyCodeTyped(code)
	end
end

config.add_menu_setting("Adverts", function(body)
	local adverts_body

	local adverts = body:Add("SAM.LabelPanel")
	adverts:Dock(TOP)
	adverts:DockMargin(8, 6, 8, 0)
	adverts:SetLabel("Adverts\n- Random adverts print every 60 seconds\n- Timed adverts can be done like this: {1m} This advert prints every 1 minute")

	local add_advert = adverts:Add("SAM.Button")
	add_advert:SetText("+")
	add_advert:SetSize(25, 25)

	local zpos = 0
	local add_func = function(ad, ad_i)
		zpos = zpos + 1

		local entry = adverts_body:Add("SAM.TextEntry")
		entry:SetPlaceholder("")
		entry:SetMultiline(true)
		entry:SetNoBar(true)
		entry:Dock(TOP)
		entry:DockMargin(8, 6, 8, 0)
		entry:SetZPos(zpos)
		entry.ad = ad
		entry.no_scale = true

		if not sam.ispanel(ad) then
			entry.i = ad_i
			entry:SetValue(ad)
		else
			entry.i = #config.get("Adverts") + 1
		end

		entry.OnValueChange = entry_OnValueChange
		entry.OnEnter = entry_OnEnter
		entry.old_OnKeyCodeTyped = entry.OnKeyCodeTyped
		entry.OnKeyCodeTyped = entry_OnKeyCodeTyped
	end
	add_advert:On("DoClick", add_func)

	adverts_body = body:Add("Panel")
	adverts_body:Dock(TOP)

	function adverts_body:PerformLayout(w, h)
		for k, v in ipairs(self:GetChildren()) do
			entry_OnValueChange(v)
		end
		self:SizeToChildren(false, true)
	end

	sam.config.hook({"Adverts"}, function()
		if not IsValid(adverts_body) then return end
		adverts_body:Clear()

		for k, v in ipairs(config.get("Adverts")) do
			add_func(v, k)
		end
	end)
end)

local random = {}

timer.Create("SAM.Advert.RandomAdverts", 60, 0, function()
	local ad = random[math.random(1, #random)]
	if not ad then return end
	sam.player.send_message(nil, ad)
end)

sam.config.hook({"Adverts"}, function()
	for i = #times, 1, -1 do
		times[i] = nil
		timer.Remove("SAM.Adverts." .. i)
	end

	random = {}
	for k, v in ipairs(config.get("Adverts")) do
		if v:sub(1, 1) == "{" then
			local time, message = v:match("(%b{}) *(.*)")
			time = sam.parse_length(time)
			if time then
				timer.Create("SAM.Adverts." .. table.insert(times, true), time * 60, 0, function()
					sam.player.send_message(nil, message)
				end)
			else
				table.insert(random, v)
			end
		else
			table.insert(random, v)
		end
	end
end)
]=])
A("addons/gms_sam/lua/","sam/command/arguments/dropdown.lua",[=[
if SAM_LOADED then return end

local sam, command = sam, sam.command

command.new_argument("dropdown")
    :OnExecute(function(arg, input, ply, _, result)
        if not arg.options or table.Empty(arg.options) then
            ply:sam_send_message("no data", {S = "dropdown", S_2 = input})
            return
        end

        table.insert(result, input)
    end)
    :Menu(function(set_result, body, buttons, arg)
        local default = arg.hint or "select"

        local cbo = buttons:Add("SAM.ComboBox")
        cbo:SetValue(default)
		cbo:SetTall(25)

        function cbo:OnSelect(_, value)
            set_result(value)
            default = value
        end

        function cbo:DoClick()
            if self:IsMenuOpen() then
                return self:CloseMenu()
            end

            self:Clear()
            self:SetValue(default)

            if not arg.options then
                LocalPlayer():sam_send_message("dropdown has no options data")
                return
            end

            for k, v in pairs(arg.options) do
                self:AddChoice(v)
            end

            self:OpenMenu()
        end

        return cbo
    end)
:End()]=])
A("addons/gms_sam/lua/","sam/command/arguments/length.lua",[=[
if SAM_LOADED then return end

local sam, command = sam, sam.command

local get_length = function(arg, input)
	if (input == "" or input == nil) and arg.optional then
		if arg.default ~= nil then
			return arg.default
		end

		return ""
	end

	return sam.parse_length(input)
end

command.new_argument("length")
	:OnExecute(function(arg, input, ply, _, result, i)
		local length = get_length(arg, input)
		if length == "" then
			result[i] = nil
		elseif not length then
			ply:sam_send_message("invalid", {
				S = "length", S_2 = input
			})
			return false
		else
			if arg.min and length ~= 0 then
				length = math.max(length, arg.min)
			end

			if arg.max then
				if length == 0 then
					length = arg.max
				else
					length = math.min(length, arg.max)
				end
			end

			result[i] = length
		end
	end)

	:Menu(function(set_result, body, buttons, argument)
		local length_input = buttons:Add("SAM.TextEntry")
		length_input:SetTall(25)

		length_input:SetCheck(function(new_limit)
			new_limit = get_length(argument, new_limit) or nil
			set_result(new_limit)
			return new_limit or false
		end)

		local hint = argument.hint or "length"
		if argument.default then
			hint = hint .. " = " .. tostring(argument.default)
		end

		length_input:SetPlaceholder(hint)
		return length_input
	end)
:End()]=])
A("addons/gms_sam/lua/","sam/command/arguments/map.lua",[=[
if SAM_LOADED then return end

local sam, command = sam, sam.command

command.new_argument("map")
	:OnExecute(function(argument, input, ply, _, result)
		local map_name = sam.is_valid_map(input)
		if not map_name and not (argument.optional and input == "None") then
			ply:sam_send_message("invalid", {
				S = "map", S_2 = input
			})
			return false
		end

		table.insert(result, map_name)
	end)

	:Menu(function(set_result, _, buttons, argument)
		local maps = buttons:Add("SAM.ComboBox")
		maps:SetTall(25)

		if argument.optional then
			maps:AddChoice("None", nil, true)
		end

		for _, map_name in ipairs(sam.get_global("Maps", {})) do
			if not (argument.exclude_current and map_name == game.GetMap()) then
				maps:AddChoice(map_name)
			end
		end

		function maps:OnSelect(_, value)
			set_result(value)
		end

		local value = argument.optional and "None" or maps:GetOptionText(1)
		maps:SetValue(value)
		maps:OnSelect(nil, value)

		return maps
	end)

	:AutoComplete(function(_, result, name)
		for _, map_name in ipairs(sam.get_global("Maps", {})) do
			if map_name:lower():find(name, 1, true) then
				table.insert(result, map_name)
			end
		end
	end)
:End()
]=])
A("addons/gms_sam/lua/","sam/command/arguments/number.lua",[=[
if SAM_LOADED then return end

local sam, command = sam, sam.command

local get_number = function(argument, input, gsub)
	if (input == "" or input == nil) and argument.optional then
		if argument.default ~= nil then
			return argument.default
		end
		return ""
	end

	local number = tonumber(input)
	if gsub ~= false and not isnumber(number) then
		number = tonumber(input:gsub("%D", ""), 10 /*gsub returns two args*/)
	end

	return number
end

command.new_argument("number")
	:OnExecute(function(argument, input, ply, _, result, i)
		local number = get_number(argument, input)
		if number == "" then
			result[i] = nil
		elseif not number then
			ply:sam_send_message("invalid", {
				S = argument.hint or "number", S_2 = input
			})
			return false
		else
			if argument.min then
				number = math.max(number, argument.min)
			end

			if argument.max then
				number = math.min(number, argument.max)
			end

			if argument.round then
				number = math.Round(number)
			end

			result[i] = number
		end
	end)
	:Menu(function(set_result, body, buttons, argument)
		local number_entry = buttons:Add("SAM.TextEntry")
		number_entry:SetUpdateOnType(true)
		number_entry:SetNumeric(true)
		number_entry:SetTall(25)

		number_entry:SetCheck(function(number)
			number = get_number(argument, number, false)
			set_result(number)
			return number or false
		end)

		local hint = argument.hint or "number"
		if argument.default then
			hint = hint .. " = " .. tostring(argument.default)
		end
		number_entry:SetPlaceholder(hint)

		return number_entry
	end)
:End()]=])
A("addons/gms_sam/lua/","sam/command/arguments/player.lua",[=[
if SAM_LOADED then return end

local sam, command = sam, sam.command

local can_target_player = function(arg, admin, target, cmd, input)
	if not IsValid(target) or not target:IsPlayer() or not target:sam_get_nwvar("is_authed") then
		if input then
			admin:sam_send_message("cant_find_target", {
				S = input
			})
		end
		return false
	end

	if not arg.allow_higher_target and not admin:CanTarget(target) then
		if cmd then
			admin:sam_send_message("cant_target_player", {
				S = target:Name()
			})
		end
		return false
	end

	if arg.cant_target_self and admin == target then
		if cmd then
			admin:sam_send_message("cant_target_self", {
				S = cmd.name
			})
		end
		return false
	end

	return true
end

local check_text_match = function(text, ply)
	if ply:Name():lower():find(text, 1, true) then return true end
	if ply:GetUserGroup():lower():find(text, 1, true) then return true end
	if team.GetName(ply:Team()):lower():find(text, 1, true) then return true end

	if not ply:IsBot() then
		return ply:SteamID():lower():find(text, 1, true) or ply:SteamID64():lower():find(text, 1, true)
	end

	return false
end

command.new_argument("player")
	:OnExecute(function(arg, input, ply, cmd, result, n)
		if input == nil and arg.optional then
			if sam.isconsole(ply) then
				ply:sam_send_message("cant_target_self", {
					S = cmd.name
				})
				return false
			end
			result[n] = {ply, admin = ply, input = input}
			return
		end

		local single_target = arg.single_target
		local targets = {admin = ply, input = input}

		if input == "*" then
			if single_target then
				ply:sam_send_message("cant_target_multi_players")
				return false
			end
			local players = player.GetAll()
			for i = 1, #players do
				local v = players[i]
				if can_target_player(arg, ply, v) then
					table.insert(targets, v)
				end
			end
		elseif input:sub(1, 1) == "#" and not single_target then
			local tmp = {}
			for _, v in ipairs(input:sub(2):Trim():Split(",")) do
				v = tonumber(v)
				if not sam.isnumber(v) then continue end
				local target = Entity(v)
				if not tmp[target] and IsValid(target) and target:IsPlayer() then
					tmp[target] = true
					if can_target_player(arg, ply, target) then
						table.insert(targets, target)
					end
				end
			end
		else
			local target
			if input == "^" then
				target = ply
			elseif input == "@" and not sam.isconsole(ply) then
				target = ply:GetEyeTrace().Entity
			elseif sam.is_steamid(input) then
				target = player.GetBySteamID(input)
			elseif sam.is_steamid64(input) then
				target = player.GetBySteamID64(input)
			elseif input:sub(1, 1) == "#" then
				local index = input:sub(2):Trim()
				index = tonumber(index)

				if not isnumber(index) then
					ply:sam_send_message("invalid_id", {
						S = input
					})
					return false
				end

				target = Entity(index)

				if not IsValid(target) or not target:IsPlayer() then
					ply:sam_send_message("player_id_not_found", {
						S = index
					})
					return false
				end
			else
				if input:sub(1, 1) == "%" and #input > 1 then
					input = input:sub(2)
				end

				target = sam.player.find_by_name(input)
				if sam.istable(target) then
					if single_target then
						ply:sam_send_message("found_multi_players", {T = target})
						return false
					else
						for k, v in ipairs(target) do
							if can_target_player(arg, ply, v) then
								table.insert(targets, v)
							end
						end
						goto _end
					end
				end
			end

			if not can_target_player(arg, ply, target, cmd, input) then
				return false
			end

			table.insert(targets, target)
		end

		::_end::

		if #targets == 0 then
			ply:sam_send_message("cant_find_target", {
				S = input
			})
			return false
		end
		result[n] = targets
	end)

	-- Do NOT ask me about this code at all please because I feel shit about it but I'm not gonna make
	-- a file specially for this one
	:Menu(function(set_result, body, buttons, argument, childs)
		if body.ply_list then
			local ply_list = body.ply_list
			ply_list.argument = argument
			ply_list.set_result = set_result
			ply_list.multi_select = argument.single_target ~= true

			if argument.single_target == true and #ply_list:GetSelected() > 1 then
				ply_list:ClearSelection()
			end

			ply_list:OnRowSelected()
			ply_list:GetParent():Show()

			return
		end

		local SUI = sam.SUI

		local SetVisible = FindMetaTable("Panel").SetVisible

		local left_body = body:Add("SAM.Panel")
		left_body:Dock(LEFT)
		left_body:DockMargin(0, 0, 5, 0)
		left_body:SetWide(0)
		left_body.no_remove = true
		left_body.no_change = "player"

		SetVisible(left_body, false)
		left_body.SetVisible = function(s, visible)
			if visible == s:IsVisible() or visible == s.visible_state then return end

			if visible then
				SetVisible(s, true)
				s:InvalidateLayout(true)
			end

			s.visible_state = visible
			s:Stop()

			s:SizeTo(visible and SUI.Scale(320) or 0, -1, 0.2, 0, 0, function()
				SetVisible(s, visible)
				s:InvalidateParent(true)
			end)
		end
		left_body:Show()

		table.insert(childs, left_body)

		local ply_list = left_body:Add("SAM.ScrollPanel")
		ply_list:Dock(FILL)
		ply_list:Background(Color(34, 34, 34), 3)
		ply_list.argument = argument
		ply_list.set_result = set_result
		ply_list.multi_select = argument.single_target ~= true
		ply_list.Paint = function(s, w, h)
			s:RoundedBox("Background", 3, 0, 0, w, h, SUI.GetColor("text_entry_bg"))
		end

		local lines = {}
		function ply_list:OnClickLine(line, clear)
			local multi_select = ply_list.multi_select
			if not multi_select and not clear then return end

			if multi_select and input.IsKeyDown(KEY_LCONTROL) then
				if line.Selected then
					line.Selected = false
					self.main_selected_line = nil
					self:OnRowSelected()
					return
				end
				clear = false
			end

			if multi_select and input.IsKeyDown(KEY_LSHIFT) then
				local selected = self:GetSelectedLine()
				if selected then
					self.main_selected_line = self.main_selected_line or selected

					if clear then
						self:ClearSelection()
					end

					local first = math.min(self.main_selected_line.id, line.id)
					local last = math.max(self.main_selected_line.id, line.id)

					for id = first, last do
						local line_2 = lines[id]
						local was_selected = line_2.Selected

						line_2.Selected = true

						if not was_selected then
							self:OnRowSelected(line_2.id, line_2)
						end
					end

					return
				end
			end

			if not multi_select or clear then
				self:ClearSelection()
			end

			line.Selected = true

			self.main_selected_line = line
			self:OnRowSelected(line.id, line)
		end

		function ply_list:GetSelected()
			local ret = {}
			for _, v in ipairs(lines) do
				if v.Selected then
					table.insert(ret, v)
				end
			end
			return ret
		end

		function ply_list:GetSelectedLine()
			for _, line in ipairs(lines) do
				if line.Selected then return line end
			end
		end

		function ply_list:ClearSelection()
			for _, line in ipairs(lines) do
				line.Selected = false
			end
			self:OnRowSelected()
		end

		function ply_list:OnRowSelected()
			local plys = {}
			for k, v in ipairs(ply_list:GetSelected()) do
				plys[k] = v.ply:EntIndex()
			end
			if #plys == 0 then
				self.set_result(nil)
			else
				self.set_result("#" .. table.concat(plys, ","))
			end
		end

		function ply_list:OnRowRightClick(_, line)
			local dmenu = vgui.Create("SAM.Menu")
			dmenu:SetInternal(line)

			local name = line.ply:Name()
			dmenu:AddOption("Copy Name", function()
				SetClipboardText(name)
			end)

			dmenu:AddSpacer()

			local steamid = line.ply:SteamID()
			dmenu:AddOption("Copy SteamID", function()
				SetClipboardText(steamid)
			end)

			dmenu:AddOption("Copy SteamID64", function()
				SetClipboardText(util.SteamIDTo64(steamid))
			end)

			dmenu:Open()
			dmenu:SetPos(input.GetCursorPos())
		end

		local item_click = function(s)
			ply_list:OnClickLine(s, true)
		end

		local item_rightclick = function(s)
			if not s.Selected then
				ply_list:OnClickLine(s, true)
			end
			ply_list:OnRowRightClick(s.id, s)
		end

		local item_cursor = function(s)
			if input.IsMouseDown(MOUSE_LEFT) then
				ply_list:OnClickLine(s)
			end
		end

		local added_players = {}
		local lines_added = false

		local add_player = function(ply, i)
			if can_target_player(ply_list.argument, LocalPlayer(), ply) then
				local player_button = ply_list:Add("SAM.Button")
				player_button:Dock(TOP)
				player_button:DockMargin(0, 0, 0, 2)
				player_button:DockPadding(4, 4, 4, 4)
				player_button:SetContained(false)
				player_button:SetText("")
				player_button:SetZPos(i)
				player_button.DoClick = item_click
				player_button.DoRightClick = item_rightclick
				player_button.OnCursorMoved = item_cursor

				local line = player_button:Add("SAM.PlayerLine")
				line:SetMouseInputEnabled(false)
				line:SetInfo({
					steamid = ply:IsBot() and "BOT" or ply:SteamID(),
					name = ply:Name(),
					rank = ply:GetUserGroup()
				})

				player_button:InvalidateLayout(true)
				player_button:SizeToChildren(false, true)

				player_button.ply = ply
				player_button.line = line
				player_button.id = table.insert(lines, player_button)
				lines_added = true

				added_players[ply] = true
			end
		end

		ply_list:On("Think", function()
			local players = player.GetAll()
			for i = 1, #players do
				local ply = players[i]
				if not added_players[ply] then
					add_player(ply, i)
				end
			end

			-- SUNSET PERF 22/12/2026 : filtre et mise en page une fois après toutes les lignes, plus après chacune
			if lines_added then
				lines_added = false
				body.search_entry:OnValueChange()
			end

			local argument = ply_list.argument
			for i = 1, #lines do
				local line = lines[i]
				local ply = line.ply

				if not can_target_player(argument, LocalPlayer(), ply) then
					line:Remove()
					table.remove(lines, i)
					added_players[ply] = nil
					ply_list:OnRowSelected()
					break
				end

				line = line.line
				local name, rank = ply:Name(), ply:GetUserGroup()
				if line.last_name ~= name then
					line.last_name = name
					line:SetName(name)
				end
				if line.last_rank ~= rank then
					line.last_rank = rank
					line:SetRank(rank)
				end
			end
		end)

		local search_entry = left_body:Add("SAM.TextEntry")
		search_entry:Dock(TOP)
		search_entry:DockMargin(0, 0, 0, 5)
		search_entry:SetPlaceholder("Search... (name/steamid/rank/job)")
		search_entry:SetBackground(Color(34, 34, 34))
		search_entry:SetTall(25)
		search_entry:SetNoBar(true)

		function search_entry:OnValueChange(text)
			if text == nil then
				text = self:GetValue()
			end
			if text ~= "" then
				ply_list:ClearSelection()
			end
			text = text:lower()
			for i, line in ipairs(lines) do
				local ply = line.ply
				if IsValid(ply) then
					line:SetVisible(check_text_match(text, ply))
				end
			end
			ply_list:GetCanvas():InvalidateLayout(true)
		end

		body.ply_list = ply_list
		body.search_entry = search_entry
	end)

	:AutoComplete(function(arg, result, name)
		local ply = LocalPlayer()
		for k, v in ipairs(player.GetAll()) do
			if can_target_player(arg, ply, v) and v:Name():lower():find(name, 1, true) then
				table.insert(result, "%" .. v:Name())
			end
		end
	end)
:End()
]=])
A("addons/gms_sam/lua/","sam/command/arguments/rank.lua",[=[
if SAM_LOADED then return end

local sam, command = sam, sam.command

local is_good_rank = function(rank, arg, ply)
	if arg.check and not arg.check(rank, ply) then
		return false
	end
	return true
end

command.new_argument("rank")
	:OnExecute(function(arg, input, ply, _, result, i)
		if not input and arg.optional then
			result[i] = nil
			return
		end

		if not sam.ranks.is_rank(input) or not is_good_rank(input, arg, ply) then
			ply:sam_send_message("invalid", {
				S = arg.hint or "rank", S_2 = input
			})
			return false
		end

		result[i] = input
	end)

	:Menu(function(set_result, body, buttons, arg)
		local current_rank = arg.hint or "select rank"

		local ranks = buttons:Add("SAM.ComboBox")
		ranks:SetValue(current_rank)
		ranks:SetTall(25)

		function ranks:OnSelect(_, value)
			set_result(value)
			current_rank = value
		end

		function ranks:DoClick()
			if self:IsMenuOpen() then
				return self:CloseMenu()
			end

			self:Clear()
			self:SetValue(current_rank)

			for rank_name in SortedPairsByMemberValue(sam.ranks.get_ranks(), "immunity", true) do
				if is_good_rank(rank_name, arg, LocalPlayer()) then
					self:AddChoice(rank_name)
				end
			end

			self:OpenMenu()
		end

		return ranks
	end)

	:AutoComplete(function(arg, result, name)
		for rank_name in SortedPairsByMemberValue(sam.ranks.get_ranks(), "immunity", true) do
			if rank_name:lower():find(name, 1, true) and is_good_rank(rank_name, arg, LocalPlayer()) then
				table.insert(result, rank_name)
			end
		end
	end)
:End()]=])

