-- oink.industries
-- lua source: addons/limule/lua/limule/cmd/sh_console.lua
--[[ Une seule commande console pour toute la lib et ses addons : limule <sous-commande> [arguments].
       limule                       la liste de ce que tu peux lancer (comme limule help)
       limule menu [page]           client : ouvre ou ferme le menu
       limule doctor                serveur : le diagnostic
       limule discord link          commande d'un addon (A.Cmd), sous le nom court de l'addon
     La commande existe des deux côtés : côté client, avec l'autocomplétion, elle lance les sous-commandes client
     et envoie les autres au serveur ; côté serveur (console, rcon), elle les lance directement.
       Limule.Console.Add("doctor", { access = "console", help = "limule.console.doctor", run = function(ply, args, rest) end })
     realm : "server" (défaut) ou "client". access (serveur) : "all", "admin" (perm limule.admin) ou "console"
     (console du serveur, ou l'hôte d'un serveur local). usage : texte des arguments, ex. "[page]".
     forward = true (client) : la sous-commande tourne chez le client, puis aussi au serveur si le joueur y a droit.
     Toutes les sous-commandes de la lib sont déclarées en bas de ce fichier. ]]--

Limule.Console = Limule.Console or {}
local Con = Limule.Console
Con.List = Con.List or {}  -- nom -> définition
-- Sous-commandes client : jamais prises comme nom court d'un addon (le client les lance sans demander au serveur).
Con.ClientNames = { help = true, addons = true, menu = true }

function Con.Add(name, def)
    if not isstring(name) or not string.match(name, "^[%l%d_]+$") then
        error("Limule.Console.Add: invalid name " .. tostring(name), 2)
    end
    if not isfunction(def.run) then error("Limule.Console.Add(" .. name .. "): run is missing", 2) end
    def.name = name
    def.realm = def.realm or "server"
    def.access = def.access or "console"
    Con.List[name] = def
    return def
end

-- « a "b c" d » -> { "a", "b c", "d" } ; rests[i] = texte brut à partir du mot i.
function Con.Split(line)
    local words, rests = {}, {}
    local i, n = 1, #line
    while i <= n do
        local c = string.sub(line, i, i)
        if c == " " or c == "\t" then
            i = i + 1
        else
            local start = i
            local word
            if c == '"' then
                local close = string.find(line, '"', i + 1, true)
                word = string.sub(line, i + 1, (close or n + 1) - 1)
                i = (close or n) + 1
            else
                local sp = string.find(line, "[ \t]", i)
                word = string.sub(line, i, (sp or n + 1) - 1)
                i = (sp or n + 1)
            end
            words[#words + 1] = word
            rests[#rests + 1] = string.sub(line, start)
        end
    end
    return words, rests
end

-- Mots après la sous-commande, et le texte brut qui les porte.
local function tail(words, rests)
    local args = {}
    for i = 2, #words do args[#args + 1] = words[i] end
    return args, rests[2] or ""
end

function Con.Line(def)
    return "limule " .. def.name .. ((def.usage and def.usage ~= "") and (" " .. def.usage) or "")
end

-- Le client envoie au serveur ce qu'il ne lance pas lui-même, et demande la liste pour l'autocomplétion.
local N = Limule.Net
N.Message("limule.console.run", { dir = "toServer", rate = 4, maxBytes = 1100, public = true, schema = { line = "str(1024)" } })
N.Message("limule.console.ask", { dir = "toServer", rate = 1, maxBytes = 8, public = true, schema = { v = "u8" } })
N.Message("limule.console.list", { dir = "toClient", schema = { list = { "list", "str(160)", 512 } } })

if SERVER then
    local L = function(...) return Limule.L(...) end

    -- Sortie vers la console de celui qui a lancé la commande (l'hôte d'un serveur local partage celle du serveur).
    function Con.Print(ply, line)
        if IsValid(ply) and not ply:IsListenServerHost() then
            ply:PrintMessage(HUD_PRINTCONSOLE, tostring(line) .. "\n")
        else
            print(line)
        end
    end

    function Con.Allowed(ply, def)
        if not IsValid(ply) then return true end
        if def.access == "all" then return true end
        if def.access == "admin" then return Limule.Perm.Has(ply, "limule.admin") end
        return ply:IsListenServerHost()
    end

    -- Sous-commandes de la lib que ply peut lancer, par nom.
    function Con.Available(ply)
        local out = {}
        for _, def in SortedPairs(Con.List) do
            if def.realm == "server" and Con.Allowed(ply, def) then out[#out + 1] = def end
        end
        return out
    end

    function Con.Run(ply, line)
        local words, rests = Con.Split(line or "")
        local sub = string.lower(words[1] or "")
        if sub == "" then sub = "help" end
        local def = Con.List[sub]
        if def and def.realm == "server" then
            if not Con.Allowed(ply, def) then
                return Con.Print(ply, L(def.access == "admin" and "limule.console.need_admin" or "limule.console.need_console",
                    { cmd = "limule " .. sub }, ply))
            end
            local args, rest = tail(words, rests)
            Limule.Try("limule " .. sub, def.run, ply, args, rest)
            return
        end
        -- Commande d'un addon : limule <addon> <nom> [arguments].
        if Limule.Cmd and Limule.Cmd.RunConsole(ply, words, rests) then return end
        Con.Print(ply, L("limule.console.unknown", { cmd = sub }, ply))
    end

    concommand.Add("limule", function(ply, _, _, argStr) Con.Run(ply, argStr or "") end)
    N.Receive("limule.console.run", function(data, ply) Con.Run(ply, data.line) end)
    N.Receive("limule.console.ask", function(_, ply) N.Send("limule.console.list", ply, { list = Con.Completions(ply) }) end)

    -- Lignes de l'autocomplétion pour ply : « sous-commande<TAB>arguments ».
    function Con.Completions(ply)
        local out = {}
        for _, def in ipairs(Con.Available(ply)) do
            out[#out + 1] = def.name .. "\t" .. (def.usage or "")
            for _, more in ipairs(def.more or {}) do out[#out + 1] = def.name .. " " .. more[1] .. "\t" .. (more[2] or "") end
        end
        if Limule.Cmd then
            for _, c in ipairs(Limule.Cmd.Completions(ply)) do out[#out + 1] = c end
        end
        return out
    end

    -- limule / limule help : les sous-commandes de la lib, puis celles des addons.
    Con.Add("help", { access = "all", help = "limule.console.help", run = function(ply)
        Con.Print(ply, L("limule.console.help_title", nil, ply))
        for _, def in ipairs(Con.Available(ply)) do
            Con.Print(ply, "  " .. Con.Line(def) .. "  -  " .. (Limule.Text(def.help, ply) or ""))
        end
        if Limule.Cmd then Limule.Cmd.Help(ply, "console") end
    end })

    Con.Add("addons", { access = "console", help = "limule.console.addons", run = function() Limule.PrintAddons() end })

    Con.Add("doctor", { access = "console", help = "limule.console.doctor", run = function() Limule.Doctor.PrintConsole() end })

    -- limule config [id] ; limule config set <config> <clé> <valeur> ; limule config history <config>
    Con.Add("config", { access = "console", usage = "[config]", help = "limule.console.config",
        more = { { "set", "<config> <key> <value>" }, { "history", "<config>" } },
        run = function(ply, args, rest)
            local C = Limule.Config
            if args[1] == "set" then
                -- Valeur prise telle quelle (une liste en JSON garde ses guillemets).
                local _, rests = Con.Split(rest)
                return C.ConsoleSet(ply, args[2], args[3], rests[4] or "")
            end
            if args[1] == "history" then return C.ConsoleHistory(args[2]) end
            C.ConsoleShow(args[1])
        end })

    Con.Add("secrets", { access = "console", usage = "reload", help = "limule.console.secrets", run = function(ply, args)
        if args[1] ~= "reload" then return Con.Print(ply, L("limule.cmd.usage", { usage = "limule secrets reload" }, ply)) end
        Limule.Secrets.Reload()
    end })

    Con.Add("online", { access = "admin", usage = "[check]", help = "limule.console.online", run = function(ply, args)
        Limule.Online.Console(ply, args[1] == "check")
    end })

    Con.Add("perf", { access = "admin", usage = "[seconds|stop]", help = "limule.console.perf", run = function(ply, args)
        Limule.Perf.Console(ply, args[1])
    end })
else
    -- Sous-commandes du serveur permises au joueur (« nom<TAB>arguments »), reçues à la demande.
    local asked -- heure de la dernière demande de liste

    local function ask()
        if asked and SysTime() - asked < 20 then return end
        asked = SysTime()
        N.SendToServer("limule.console.ask", { v = 1 })
    end

    N.Receive("limule.console.list", function(data) Con.Remote = data.list end)

    local function remoteHas(name)
        if not Con.Remote then return nil end
        for _, line in ipairs(Con.Remote) do
            if string.match(line, "^([^\t]+)") == name then return true end
        end
        return false
    end

    local function forward(line)
        N.SendToServer("limule.console.run", { line = string.sub(line, 1, 1024) })
    end

    local function run(_, _, _, argStr)
        argStr = argStr or ""
        local words, rests = Con.Split(argStr)
        local sub = string.lower(words[1] or "")
        if sub == "" then sub = "help" end
        local def = Con.List[sub]
        if def and def.realm == "client" then
            local args, rest = tail(words, rests)
            Limule.Try("limule " .. sub, def.run, args, rest)
            -- Partie serveur seulement si le joueur y a droit (inconnu tant que la liste n'est pas arrivée : on tente).
            if def.forward and remoteHas(sub) ~= false then forward(argStr) end
            ask()
            return
        end
        forward(argStr)
        ask()
    end

    -- Propositions : sous-commandes client, puis celles du serveur et des addons permises au joueur.
    local function complete(cmd, argStr)
        ask()
        local typed = string.lower(string.match(argStr or "", "^%s*(.-)$"))
        local out, seen = {}, {}
        local function add(path, usage)
            local line = cmd .. " " .. path .. ((usage and usage ~= "") and (" " .. usage) or "")
            if seen[line] or string.sub(string.lower(path), 1, #typed) ~= string.sub(typed, 1, #path) then return end
            if #typed > #path and string.sub(typed, 1, #path + 1) ~= string.lower(path) .. " " then return end
            seen[line] = true
            out[#out + 1] = line
        end
        for _, def in SortedPairs(Con.List) do
            if def.realm == "client" then add(def.name, def.usage) end
        end
        for _, line in ipairs(Con.Remote or {}) do
            local path, usage = string.match(line, "^([^\t]+)\t?(.*)$")
            if path then add(path, usage) end
        end
        table.sort(out)
        return out
    end

    concommand.Add("limule", run, complete, "LimuleLib: limule help lists the commands")

    Con.Add("help", { realm = "client", forward = true, help = "limule.console.help", run = function()
        local L = Limule.L
        print(L("limule.console.help_client"))
        for _, def in SortedPairs(Con.List) do
            if def.realm == "client" then print("  " .. Con.Line(def) .. "  -  " .. (Limule.Text(def.help) or "")) end
        end
    end })

    Con.Add("addons", { realm = "client", forward = true, help = "limule.console.addons", run = function()
        Limule.PrintAddons()
    end })

    -- limule menu : ouvre le menu, ou le ferme s'il est ouvert ; limule menu <page> : ouvre à cette page.
    Con.Add("menu", { realm = "client", usage = "[page]", help = "limule.console.menu", run = function(args)
        local UI = Limule.UI
        if IsValid(UI.Menu) and not UI.Menu.closing and not args[1] then return UI.CloseMenu() end
        UI.OpenMenu(args[1])
    end })
end

