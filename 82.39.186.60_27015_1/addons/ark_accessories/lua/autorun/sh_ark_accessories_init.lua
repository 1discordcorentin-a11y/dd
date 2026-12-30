-- oink.industries
-- lua source: addons/ark_accessories/lua/autorun/sh_ark_accessories_init.lua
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
    originalPrint(string.format("[ARK - Accessories] %s", message))
end

log("Initialisation...")

ArkAccessories = ArkAccessories or {}

local PLAYER = FindMetaTable("Player")
if PLAYER and not PLAYER.GetNetworkVar then
    function PLAYER:GetNetworkVar(key, default)
        if default ~= nil then
            if type(default) == "boolean" then
                return self:GetNW2Bool(key, default)
            elseif type(default) == "string" then
                return self:GetNW2String(key, default)
            elseif type(default) == "number" then
                return self:GetNW2Int(key, default)
            end
        end
        local c1 = key:sub(1, 1)
        local c2 = key:sub(2, 2)
        if c1 == "b" and c2 == c2:upper() and c2 ~= c2:lower() then
            return self:GetNW2Bool(key, false)
        elseif c1 == "s" and c2 == c2:upper() and c2 ~= c2:lower() then
            return self:GetNW2String(key, "")
        end
        return self:GetNW2Var(key)
    end
end

if CLIENT then
    if not InFirstPerson then
        function InFirstPerson()
            local ply = LocalPlayer()
            if not IsValid(ply) then return true end
            return not ply:ShouldDrawLocalPlayer()
        end
    end

    local _accFontCache = {}
    function ArkAccessories.AbsFont(size, weight)
        local px = math.Round((size or 16) * (ScrH() / 1080))
        local w = weight or 3
        local key = px .. "_" .. w
        if not _accFontCache[key] then
            local fontWeight = ({[1]=300,[2]=400,[3]=500,[4]=600,[5]=700,[6]=800,[7]=900})[w] or 500
            surface.CreateFont("ArkAccFont_" .. key, {
                font = "Montserrat",
                size = px,
                weight = fontWeight,
                antialias = true,
            })
            _accFontCache[key] = "ArkAccFont_" .. key
        end
        return _accFontCache[key]
    end
end

local AccessoriesFiles = {

    -- AVANT sh_accessories : il y lit ArkAccessories.FrozenIDs pour numeroter
    -- les accessoires. Fichier VERSIONNE et partage — la meme numerotation doit
    -- valoir serveur et client, sinon un identifiant designerait deux objets
    -- differents selon le realm.
    {path = "ark_accessories/sh_accessory_ids.lua", realm = "shared", optional = true},

    {path = "ark_accessories/sh_accessories.lua", realm = "shared"},
    {path = "ark_accessories/sh_accessory_offsets.lua", realm = "shared"},
    {path = "ark_accessories/sh_brassard_equipes.lua", realm = "shared"},

    {path = "ark_accessories/cl_accessories.lua", realm = "client"},
    {path = "ark_accessories/cl_accessory_shop.lua", realm = "client"},
    {path = "ark_accessories/cl_accessory_offsets.lua", realm = "client"},

    {path = "ark_accessories/sv_accessories.lua", realm = "server"},
    {path = "ark_accessories/sv_accessory_data.lua", realm = "server"},
    {path = "ark_accessories/sv_accessory_shop.lua", realm = "server"},
    {path = "ark_accessories/sv_accessory_offsets.lua", realm = "server"},
}

local function loadFile(file)
    if not file.path then return end

    -- Entree `optional` : le fichier peut ne pas exister encore (table
    -- d'identifiants gelee, produite par ark_accessoires_dump_ids puis
    -- versionnee). include() sur un fichier absent est une erreur Lua qui
    -- interromprait tout le chargement de l'addon.
    if file.optional and not _G.file.Exists(file.path, "LUA") then return end

    if file.realm == "shared" then
        if SERVER then AddCSLuaFile(file.path) end
        include(file.path)
    elseif file.realm == "client" then
        if SERVER then
            AddCSLuaFile(file.path)
        else
            include(file.path)
        end
    elseif file.realm == "server" and SERVER then
        include(file.path)
    end
    log(string.format("Charge : [%s] %s", file.realm, file.path))
end

for _, file in ipairs(AccessoriesFiles) do
    loadFile(file)
end

log("Addon Accessories initialise avec succes.")

