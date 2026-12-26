-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/client/cl_settings.lua
--[[ LimuleLib v2 — réglages client (registre + persistance). CLIENT.

     Un module/addon enregistre une catégorie d'options ; la lib les persiste
     (convars client → par joueur) et applique chaque valeur à une table de
     config. Le menu in-game (limule_menu) les affiche automatiquement.

       LimuleLib.Settings.Register({
           id = "hud", name = "HUD",
           bind = LimuleLib.HUD.Config,   -- table écrite à chaque changement
           options = {
               { key = "ShowMoney", name = "Afficher l'argent", type = "bool",  default = true },
               { key = "Scale",     name = "Échelle",           type = "float", default = 1, min = .5, max = 1.5, decimals = 2 },
               { key = "Mode",      name = "Mode",              type = "choice",default = "a", choices = { "a", "b" } },
           },
       })

     Types : "bool" · "int" · "float" · "choice". ]]

LimuleLib = LimuleLib or {}
LimuleLib.Settings = LimuleLib.Settings or {}
LimuleLib.Settings.Categories = LimuleLib.Settings.Categories or {} -- liste ordonnée

local byId = {}

local function cvarName(catId, key)
    return "limulelib_" .. string.lower(catId) .. "_" .. string.lower(key)
end

local function readValue(opt)
    local cv = opt._cvar
    if not cv then return opt.default end
    if opt.type == "bool" then return cv:GetBool()
    elseif opt.type == "int" then return cv:GetInt()
    elseif opt.type == "float" then return cv:GetFloat()
    else return cv:GetString() end
end

local function defaultString(opt)
    if opt.type == "bool" then return opt.default and "1" or "0" end
    if opt.default == nil then return "" end
    return tostring(opt.default)
end

-- Applique la valeur courante (convar) à la table liée + callback éventuel.
local function applyValue(cat, opt)
    local v = readValue(opt)
    if cat.bind then cat.bind[opt.key] = v end
    if opt.onChange then opt.onChange(v) end
end

function LimuleLib.Settings.Register(cat)
    if not istable(cat) or not cat.id then return end
    cat.name = cat.name or cat.id
    cat.options = cat.options or {}

    if byId[cat.id] then
        for i, c in ipairs(LimuleLib.Settings.Categories) do
            if c.id == cat.id then LimuleLib.Settings.Categories[i] = cat break end
        end
    else
        LimuleLib.Settings.Categories[#LimuleLib.Settings.Categories + 1] = cat
    end
    byId[cat.id] = cat

    for _, opt in ipairs(cat.options) do
        local name = cvarName(cat.id, opt.key)
        opt._cvar = GetConVar(name) or CreateClientConVar(name, defaultString(opt), true, false, opt.desc or "")
        applyValue(cat, opt)
        cvars.RemoveChangeCallback(name, name) -- pas de doublon si ré-enregistré
        cvars.AddChangeCallback(name, function() applyValue(cat, opt) end, name)
    end
end

function LimuleLib.Settings.GetCategory(catId)
    return byId[catId]
end

function LimuleLib.Settings.Get(catId, key)
    local cat = byId[catId]
    if not cat then return nil end
    for _, opt in ipairs(cat.options) do
        if opt.key == key then return readValue(opt) end
    end
end

function LimuleLib.Settings.Set(catId, key, value)
    local cat = byId[catId]
    if not cat then return end
    for _, opt in ipairs(cat.options) do
        if opt.key == key then
            if opt.type == "bool" then value = value and 1 or 0 end
            RunConsoleCommand(cvarName(catId, key), tostring(value))
            return
        end
    end
end

