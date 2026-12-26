-- oink.industries
-- lua source: addons/limule/lua/limule/cmd/sh_menus.lua
--[[ Commandes des addons dans les menus des admin mods : ULX (XGUI, « ulx <addon>_<nom> »), SAM (« sam <addon>_<nom> »,
     menu de SAM) et sAdmin (« sa <addon>_<nom> »), dans une catégorie au nom de l'addon.
     Lancées depuis ces menus, elles passent par Limule.Cmd.Run comme au chat : même perm, même délai, même immunité.
     La perm de l'addon sert aussi de droit chez SAM (même nom, rang minimum de la perm) ; chez ULX, l'accès par défaut
     suit le rang minimum de la perm (ulx groupallow pour le changer) ; chez sAdmin, son propre droit sur la commande.
     Les commandes « console seulement » n'y vont pas. Le serveur envoie la liste aux joueurs (leurs menus en ont besoin).
     Réglage « Commandes dans les menus des admin mods » de la config LimuleLib. ]]--

Limule.Cmd = Limule.Cmd or {}
local Cmd = Limule.Cmd
local N = Limule.Net
local log = Limule.Log("limule.cmd")

local SCHEMA = { cmds = { "list", {
    id = "str(64)", addon = "str(32)", cat = "str(64)", help = "str(255)", perm = "str(96)", min = "str(16)",
    args = { "list", { n = "str(32)", t = "str(8)", o = "bool", d = "str(64)", lo = "f64?", hi = "f64?" }, 12 },
}, 512 } }

N.Message("limule.cmd.menus", { dir = "toClient", schema = SCHEMA })

local registered = { ulx = {}, sam = {}, sadmin = {} }
local menuDefs = {}  -- serveur : [id du menu] = définition de Limule.Cmd

-- === Valeurs reçues d'un menu -> ligne d'arguments de Limule.Cmd ====================

local function word(v)
    if isentity(v) then return IsValid(v) and v:IsPlayer() and (v:SteamID64() or v:Nick()) or nil end
    if istable(v) then return word(v[1]) end   -- SAM : liste de cibles
    if isbool(v) then return v and "1" or "0" end
    if v == nil then return nil end
    return (string.gsub(tostring(v), '"', "'"))
end

function Cmd._LineFrom(e, values)
    local parts = {}
    for i, a in ipairs(e.args) do
        local w = word(values[i])
        if w == nil or w == "" then break end
        if a.t == "rest" then
            parts[#parts + 1] = w
            break
        end
        parts[#parts + 1] = string.find(w, "%s") and ('"' .. w .. '"') or w
    end
    return table.concat(parts, " ")
end

local function run(e, caller, values)
    if not SERVER then return end
    local def = menuDefs[e.id]
    if not def then return end
    Cmd.Run(def, IsValid(caller) and caller:IsPlayer() and caller or nil, Cmd._LineFrom(e, values), "adminmod")
end

-- === Enregistrement chez chaque admin mod (les deux côtés) =========================

local ACCESS = { user = "ACCESS_ALL", admin = "ACCESS_ADMIN", superadmin = "ACCESS_SUPERADMIN" }

local function toULX(e)
    if registered.ulx[e.id] or not ulx or not isfunction(ulx.command) or not ULib or not ULib.cmds then return end
    local C = ULib.cmds
    local cmd = ulx.command(e.cat, "ulx " .. e.id, function(caller, ...) run(e, caller, { ... }) end)
    for _, a in ipairs(e.args) do
        local p = { hint = a.n }
        if a.t == "player" then
            p.type = C.PlayerArg
        elseif a.t == "int" or a.t == "number" then
            p.type, p.min, p.max = C.NumArg, a.lo, a.hi
            if a.t == "int" then p[#p + 1] = C.round end
        elseif a.t == "bool" then
            p.type = C.BoolArg
        else
            p.type = C.StringArg
            if a.t == "rest" then p[#p + 1] = C.takeRestOfLine end
        end
        if a.o then
            p[#p + 1] = C.optional
            if a.d ~= "" then p.default = (p.type == C.NumArg) and tonumber(a.d) or a.d end
        end
        cmd:addParam(p)
    end
    cmd:defaultAccess(ULib[ACCESS[e.min] or "ACCESS_SUPERADMIN"])
    if e.help ~= "" then cmd:help(Limule.Text(e.help, "en")) end
    registered.ulx[e.id] = true
end

local function toSAM(e)
    if registered.sam[e.id] or not sam or not sam.command or not isfunction(sam.command.new) then return end
    local c = sam.command.new(e.id):SetCategory(e.cat)
    if e.help ~= "" then c:Help(Limule.Text(e.help, "en")) end
    if e.perm ~= "" then c:SetPermission(e.perm, e.min) end
    for _, a in ipairs(e.args) do
        local opts = { hint = a.n, optional = a.o or nil }
        if a.o and a.d ~= "" then opts.default = a.d end
        if a.t == "player" then
            opts.single_target = true
            c:AddArg("player", opts)
        elseif a.t == "int" or a.t == "number" then
            opts.min, opts.max, opts.round = a.lo, a.hi, a.t == "int" or nil
            if opts.default then opts.default = tonumber(opts.default) end
            c:AddArg("number", opts)
        else
            c:AddArg("text", opts)
        end
    end
    local last = e.args[#e.args]
    if last and last.t == "rest" and isfunction(c.GetRestArgs) then c:GetRestArgs() end
    c:OnExecute(function(caller, ...)
        if sam.isconsole and sam.isconsole(caller) then caller = nil end
        run(e, caller, { ... })
    end)
    c:End()
    registered.sam[e.id] = true
end

local function toSAdmin(e)
    if registered.sadmin[e.id] or not sAdmin or not isfunction(sAdmin.addCommand) then return end
    local inputs = {}
    for _, a in ipairs(e.args) do
        inputs[#inputs + 1] = { a.t == "player" and "player" or "text", a.n }
    end
    sAdmin.addCommand({
        name = e.id,
        category = e.cat,
        inputs = inputs,
        func = function(caller, args) run(e, caller, args or {}) end,
    })
    registered.sadmin[e.id] = true
end

local function register(list)
    for _, e in ipairs(list) do
        for name, fn in pairs({ ulx = toULX, sam = toSAM, sadmin = toSAdmin }) do
            local ok, err = pcall(fn, e)
            if not ok then log.warn("%s: could not add %s to its menu: %s", name, e.id, tostring(err)) end
        end
    end
end

Cmd._RegisterMenus = register

local function anyMod()
    return (ulx ~= nil and ULib ~= nil) or (sam ~= nil and sam.command ~= nil) or (sAdmin ~= nil and sAdmin.addCommand ~= nil)
end

if SERVER then
    local function enabled()
        return Limule.Config.Get("limule", "AdminModCommands") ~= false
    end

    local function describe(def)
        local addon = Limule.Addons[def.addon]
        local label = addon and addon.label or def.addon
        local args = {}
        for i, a in ipairs(def.args or {}) do
            if i > 12 then break end
            args[i] = { n = string.sub(tostring(a.name or ("arg" .. i)), 1, 32), t = string.sub(a.type or "string", 1, 8),
                o = (a.optional or a.default ~= nil) and true or false,
                d = a.default ~= nil and string.sub(tostring(a.default), 1, 64) or "", lo = a.min, hi = a.max }
        end
        local p = def.perm and Limule.Perm.List[def.perm]
        local id = def.addon .. "_" .. def.name
        menuDefs[id] = def
        return { id = id, addon = def.addon,
            cat = string.sub(isstring(label) and label or (Limule.Text(label, "en") or def.addon), 1, 64),
            help = isstring(def.help) and string.sub(def.help, 1, 255) or (def.help and string.sub(Limule.Text(def.help, "en") or "", 1, 255) or ""),
            perm = def.perm or "", min = p and p.min or (def.perm and "superadmin" or "user"), args = args }
    end

    -- Commandes à montrer : une entrée par commande (pas par alias), sans les « console seulement ».
    function Cmd.MenuList()
        local out, seen = {}, {}
        if not enabled() then return out end
        for _, def in SortedPairs(Cmd.List or {}) do
            if not seen[def] and def.console ~= "only" and not def.dev then
                seen[def] = true
                out[#out + 1] = describe(def)
            end
        end
        return out
    end

    local function sendTo(target)
        if not anyMod() then return end
        local list = Cmd.MenuList()
        if #list == 0 then return end
        if target then N.Send("limule.cmd.menus", target, { cmds = list })
        else N.Broadcast("limule.cmd.menus", { cmds = list }) end
    end

    -- Une commande ajoutée en cours de partie : enregistrée et renvoyée à tous (au prochain tick, groupée).
    local later = Limule.Async.Debounce(0, function()
        if not enabled() then return end
        register(Cmd.MenuList())
        sendTo(nil)
    end)

    Limule.OnGameReady(function()
        if enabled() then register(Cmd.MenuList()) end
    end)
    hook.Add("Limule.CmdAdded", "Limule.CmdMenus", function()
        if Limule.Phase.gameReady then later() end
    end)
    hook.Add("Limule.PlayerReady", "Limule.CmdMenus", function(ply) sendTo(ply) end)
else
    N.Receive("limule.cmd.menus", function(data)
        if anyMod() then register(data.cmds or {}) end
    end)
end

