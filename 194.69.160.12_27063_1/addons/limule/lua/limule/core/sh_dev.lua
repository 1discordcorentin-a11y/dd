-- oink.industries
-- lua source: addons/limule/lua/limule/core/sh_dev.lua
--[[ Commandes de dev : elles n'existent qu'en mode dev (limule_dev 1). Hors mode dev, elles ne sont pas
     enregistrées : ni lancées, ni proposées par l'autocomplétion, ni listées dans l'aide.
       Limule.Dev.Command("monaddon_test", function(ply, cmd, args, argStr) end, autocomplete, "aide")
     Mêmes arguments que concommand.Add, côté serveur comme côté client (limule_dev est répliquée).
     Un changement de limule_dev compte tout de suite pour ces commandes (relu chaque seconde) ; le mode de
     chargement des fichiers, lui, attend la map suivante (Limule.DevActive).
     Un autorun qui peut passer avant la lib les met en attente quand Limule.Dev n'existe pas encore :
       local function devCommand(...)
           if Limule and Limule.Dev then return Limule.Dev.Command(...) end
           Limule = Limule or {}
           Limule.DevPending = Limule.DevPending or {}
           Limule.DevPending[#Limule.DevPending + 1] = { ... }
       end
     A.Cmd("nom", { dev = true, ... }) : la même règle pour une commande d'addon (console et chat). ]]--

Limule.Dev = Limule.Dev or {}
local Dev = Limule.Dev
Dev.Commands = Dev.Commands or {}     -- nom -> { fn, autocomplete, aide }
Dev.Registered = Dev.Registered or {} -- nom -> true quand la commande est enregistrée

local cv = GetConVar("limule_dev") -- créée par core/sh_loader.lua, chargé avant

-- Mode dev demandé en ce moment (la convar), pas celui du chargement.
function Dev.On()
    return cv ~= nil and cv:GetBool()
end

local function apply(name, def, on)
    if on then
        concommand.Add(name, def[1], def[2], def[3])
        Dev.Registered[name] = true
    elseif Dev.Registered[name] then
        concommand.Remove(name)
        Dev.Registered[name] = nil
    end
end

function Dev.Command(name, fn, complete, help)
    if not isstring(name) or name == "" or not isfunction(fn) then
        error("Limule.Dev.Command: a name and a function are expected", 2)
    end
    local def = { fn, complete, help }
    Dev.Commands[name] = def
    apply(name, def, Dev.On())
end

-- Rend les commandes conformes à limule_dev ; Limule.DevChanged(on) quand ça bascule.
local last = Dev.On()
local function sync()
    local on = Dev.On()
    if on == last then return end
    last = on
    for name, def in pairs(Dev.Commands) do apply(name, def, on) end
    if Limule.Hooks then Limule.Hooks.Run("Limule.DevChanged", on) end
end
Dev._Sync = sync

-- Rechargement du fichier (mode dev) : remet chaque commande dans l'état voulu.
for name, def in pairs(Dev.Commands) do apply(name, def, last) end

timer.Create("Limule.Dev.Watch", 1, 0, sync)
if SERVER then
    cvars.AddChangeCallback("limule_dev", function() timer.Simple(0, sync) end, "Limule.Dev")
end

-- Commandes mises en attente avant le chargement de la lib.
local pending = Limule.DevPending
Limule.DevPending = nil
for _, p in ipairs(istable(pending) and pending or {}) do
    if istable(p) then
        local ok, err = pcall(Dev.Command, p[1], p[2], p[3], p[4])
        if not ok then ErrorNoHalt("[LimuleLib] " .. tostring(err) .. "\n") end
    end
end

