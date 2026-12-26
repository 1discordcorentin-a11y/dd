-- oink.industries
-- lua source: addons/limule/lua/limule/ui/cl_assets.lua
--[[ Préchargement des assets (client) : images, modèles, sons et polices chargés avant qu'un menu en ait besoin,
     quelques-uns par image de jeu, pour que la première ouverture ne fige pas l'écran.

       local mat = Limule.Assets.Material("monaddon/fond.png")     -- image mise en cache ; nil si le fichier manque
       if mat then surface.SetMaterial(mat) ... end

       Limule.Assets.Preload({
           "monaddon/fond.png", "monaddon/carte.png",              -- images (dans materials/)
           "models/player/kleiner.mdl",                            -- modèle
           "monaddon/ding.ogg",                                    -- son (dans sound/)
           { font = 16, weight = 600 },                            -- police de la lib, comme UI.Font(16, 600)
       }, function(ok, info)
           -- ok = rien n'a manqué ; info = { total, loaded, failed = { noms }, time = secondes passées à charger }
       end)

     La lib précharge les siennes à la connexion (logo, cercle, polices courantes). Chaque addon précharge ce dont
     il a besoin, quand il le décide : rien n'est chargé tout seul, et rien n'est libéré avant la déconnexion
     (GMod garde les images en mémoire), donc on ne précharge que ce qui sera vraiment affiché.
     Le temps passé par image de jeu est borné par limule_assets_budget (2 ms) : au moins un asset par image, puis
     d'autres tant que le budget n'est pas dépassé. Un asset seul ne se découpe pas : une très grosse image coûte
     son temps d'un coup, mais plus dix à la fois.
     Diagnostic, en mode dev seulement : limule_assets (ce qui a été préchargé, le temps de chacun, ce qui manque, mémoire estimée). ]]--

Limule.Assets = Limule.Assets or {}
local Assets = Limule.Assets
local log = Limule.Log("limule")

local cvBudget = CreateClientConVar("limule_assets_budget", "2", true, false,
    "LimuleLib: milliseconds per frame spent preloading assets", 0.1, 50)

local MAX_PER_FRAME = 32
local HOOK = "Limule.Assets"

--[[ État gardé au rechargement à chaud.
     entries : clé -> { key, kind, name, state = "queued" | "done" | "failed", ms, bytes, waiters = { handle } }
     queue : entrées à charger, dans l'ordre ; mats : "chemin|options" -> IMaterial ou false (manquant). ]]--
Assets._entries = Assets._entries or {}
Assets._queue = Assets._queue or {}
Assets._mats = Assets._mats or {}
local entries, queue, mats = Assets._entries, Assets._queue, Assets._mats

local IMAGE_EXT = { png = true, jpg = true, jpeg = true, vtf = true, vmt = true }
local SOUND_EXT = { wav = true, mp3 = true, ogg = true }
local DEFAULT_FLAGS = "smooth"

local function cleanPath(path)
    path = string.gsub(path, "\\", "/")
    return path
end

-- "materials/x.png" -> "x.png" : Material() part déjà de materials/.
local function materialPath(path)
    path = cleanPath(path)
    if string.sub(string.lower(path), 1, 10) == "materials/" then path = string.sub(path, 11) end
    return path
end

local function soundPath(path)
    path = cleanPath(path)
    if string.sub(string.lower(path), 1, 6) == "sound/" then path = string.sub(path, 7) end
    return path
end

-- === Images ===================================================================

local function loadMaterial(path, flags)
    local key = path .. "|" .. flags
    local cached = mats[key]
    if cached ~= nil then return cached or nil, key end
    local mat = Material(path, flags)
    if not mat or mat:IsError() then
        mats[key] = false
        log.debug("assets: image %s is missing", path)
        return nil, key
    end
    mats[key] = mat
    return mat, key
end

--[[ Image prête à dessiner, ou nil si le fichier manque (jamais le damier rose). Le résultat est gardé : l'appeler
     dans un Paint ne coûte rien après la première fois. flags : ceux de Material(), "smooth" par défaut
     ("smooth mips" pour une icône affichée bien plus petite que son fichier). ]]--
function Assets.Material(path, flags)
    if not isstring(path) or path == "" then return nil end
    local mat = loadMaterial(materialPath(path), isstring(flags) and flags or DEFAULT_FLAGS)
    return mat
end

-- === Chargement d'un asset ====================================================

-- Mémoire d'une image une fois chargée : 4 octets par pixel, un tiers de plus avec les mipmaps. Une estimation.
local function imageBytes(mat, flags)
    if not mat.Width or not mat.Height then return 0 end
    local w, h = tonumber(mat:Width()) or 0, tonumber(mat:Height()) or 0
    local bytes = w * h * 4
    if string.find(flags, "mips", 1, true) then bytes = bytes * 4 / 3 end
    return bytes
end

local LOADERS = {}

--[[ Material() lit et décode le fichier ; un premier dessin (un pixel presque transparent, en haut à gauche) finit
     le travail pour les .vmt, dont les textures n'arrivent qu'au premier usage. ]]--
function LOADERS.material(e)
    local mat = loadMaterial(e.name, e.flags)
    if not mat then return false end
    surface.SetDrawColor(255, 255, 255, 1)
    surface.SetMaterial(mat)
    surface.DrawTexturedRect(0, 0, 1, 1)
    e.bytes = imageBytes(mat, e.flags)
    return true
end

-- Le modèle est créé puis retiré : le moteur garde ses données, le prochain ClientsideModel est immédiat.
function LOADERS.model(e)
    if file.Exists and not file.Exists(e.name, "GAME") then return false end
    util.PrecacheModel(e.name)
    local ent = ClientsideModel(e.name, RENDERGROUP_OTHER)
    if not IsValid(ent) then return false end
    ent:SetNoDraw(true)
    ent:Remove()
    return true
end

function LOADERS.sound(e)
    if file.Exists and not file.Exists("sound/" .. e.name, "GAME") then return false end
    util.PrecacheSound(e.name)
    return true
end

-- Police de la lib : créée, puis mesurée une fois pour que GMod la charge vraiment.
function LOADERS.font(e)
    local UI = Limule.UI
    local name
    if e.icon then name = UI.IconFont(e.size, e.style) else name = UI.Font(e.size, e.weight, e.opts) end
    surface.SetFont(name)
    surface.GetTextSize("Aa0")
    return true
end

-- === Demandes =================================================================

local HANDLE = {}
HANDLE.__index = HANDLE

-- Nombre d'assets finis (chargés ou manquants), puis le total.
function HANDLE:Progress() return self.finished, self.total end
function HANDLE:IsDone() return self.done == true end
-- La fonction de fin ne sera pas appelée. Ce qui est déjà dans la file se charge quand même.
function HANDLE:Cancel() self.cancelled = true end

local function finish(h)
    if h.done then return end
    h.done = true
    if h.cancelled or not h.fn then return end
    local info = { total = h.total, loaded = h.total - #h.failed, failed = h.failed, time = h.time }
    Limule.Try("Assets.Preload", h.fn, #h.failed == 0, info)
end

local function settle(h, e)
    h.finished = h.finished + 1
    h.time = h.time + (e.ms or 0) / 1000
    if e.state == "failed" then h.failed[#h.failed + 1] = e.label end
    if h.finished >= h.total then finish(h) end
end

local function describe(item)
    if isstring(item) then
        local ext = string.lower(string.match(item, "%.(%w+)$") or "")
        if ext == "mdl" then return { kind = "model", name = cleanPath(item) } end
        if SOUND_EXT[ext] then return { kind = "sound", name = soundPath(item) } end
        if IMAGE_EXT[ext] or ext == "" then return { kind = "material", name = materialPath(item), flags = DEFAULT_FLAGS } end
        return nil
    end
    if not istable(item) then return nil end
    if isstring(item.material) then
        return { kind = "material", name = materialPath(item.material), flags = isstring(item.flags) and item.flags or DEFAULT_FLAGS }
    end
    if isstring(item.model) then return { kind = "model", name = cleanPath(item.model) } end
    if isstring(item.sound) then return { kind = "sound", name = soundPath(item.sound) } end
    if isnumber(item.font) then
        local weight = tonumber(item.weight) or 400
        local opts = (item.mono or item.italic) and { mono = item.mono, italic = item.italic } or nil
        return { kind = "font", size = item.font, weight = weight, opts = opts,
                 name = string.format("%s%s %d/%d", item.mono and "mono" or "text", item.italic and " italic" or "", item.font, weight) }
    end
    if isnumber(item.iconfont) then
        local style = isstring(item.style) and item.style or "regular"
        return { kind = "font", icon = true, size = item.iconfont, style = style,
                 name = string.format("icon %s %d", style, item.iconfont) }
    end
    return nil
end

local function entryKey(d)
    if d.kind == "material" then return "material:" .. d.name .. "|" .. d.flags end
    return d.kind .. ":" .. d.name
end

-- Entrée de cet asset, mise dans la file si elle est nouvelle. front = { at } : placée (ou déplacée) en tête.
local function enqueue(d, key, front)
    local e = entries[key]
    if e and (e.state ~= "queued" or not front) then return e end
    if e then
        for i, q in ipairs(queue) do
            if q == e then table.remove(queue, i) break end
        end
    else
        e = d
        e.key, e.label, e.state, e.waiters = key, d.name, "queued", {}
        entries[key] = e
    end
    if front then
        table.insert(queue, front.at, e)
        front.at = front.at + 1
    else
        queue[#queue + 1] = e
    end
    return e
end

local pump

local function run(e)
    local t0 = SysTime()
    local ok, res = pcall(LOADERS[e.kind], e)
    e.ms = (SysTime() - t0) * 1000
    e.state = (ok and res) and "done" or "failed"
    if not ok then log.warn("assets: %s failed: %s", e.label, tostring(res)) end
    local waiters = e.waiters
    e.waiters = nil
    if waiters then
        for _, h in ipairs(waiters) do settle(h, e) end
    end
end

--[[ Dans PostRenderVGUI : il faut un contexte de dessin pour le premier dessin des images. Le hook n'existe que
     tant que la file n'est pas vide. ]]--
pump = Limule.Perf.Wrap("assets", "Preload", function()
    local budget = cvBudget:GetFloat() / 1000
    local t0, n = SysTime(), 0
    while queue[1] do
        run(table.remove(queue, 1))
        n = n + 1
        if n >= MAX_PER_FRAME or SysTime() - t0 >= budget then break end
    end
    if not queue[1] then hook.Remove("PostRenderVGUI", HOOK) end
end, "limule")

--[[ Précharge une liste d'assets, quelques-uns par image de jeu, et appelle fn(ok, info) à la fin (jamais dans
     l'appel lui-même). Un asset déjà chargé ne l'est pas deux fois. Un élément de la liste :
       "dossier/image.png"                 image, chemin depuis materials/ (comme Material) ; .jpg, .vtf, .vmt aussi
       "models/x.mdl"                      modèle
       "dossier/son.ogg"                   son, chemin depuis sound/ (.wav, .mp3) : pour surface.PlaySound / EmitSound
       { material = "x.png", flags = "smooth mips" }      image avec ses options de Material()
       { font = 16, weight = 600, mono = false }          police de la lib (UI.Font)
       { iconfont = 20, style = "fill" }                  police d'icônes (UI.IconFont)
     opts (à la place de fn) : { done = fn, first = true } ; first passe devant ce qui attend déjà (un menu qui
     s'ouvre maintenant). Renvoie un suivi : h:Progress() -> finis, total ; h:IsDone() ; h:Cancel(). ]]--
function Assets.Preload(list, opts)
    if not istable(list) then error("Limule.Assets.Preload: list expected", 2) end
    local fn, first
    if isfunction(opts) then fn = opts elseif istable(opts) then fn, first = opts.done, opts.first == true end

    local h = setmetatable({ fn = fn, total = 0, finished = 0, failed = {}, time = 0 }, HANDLE)
    local seen, ready, front = {}, {}, { at = 1 }
    for _, item in ipairs(list) do
        local d = describe(item)
        local key = d and entryKey(d)
        if not d then
            log.warn("assets: don't know how to preload %s", istable(item) and "this table" or tostring(item))
        elseif not seen[key] then
            seen[key] = true
            h.total = h.total + 1
            local e = enqueue(d, key, first and front)
            if e.state == "queued" then e.waiters[#e.waiters + 1] = h else ready[#ready + 1] = e end
        end
    end

    -- Déjà chargés (ou liste vide) : la fin arrive quand même au tick suivant, comme pour les autres.
    if #ready > 0 or h.total == 0 then
        Limule.Async.Next(function()
            for _, e in ipairs(ready) do settle(h, e) end
            if h.total == 0 then finish(h) end
        end)
    end
    if queue[1] then hook.Add("PostRenderVGUI", HOOK, pump) end
    return h
end

-- true si cet asset (même écriture que dans Preload) a déjà été chargé ; false s'il manque ou attend encore.
function Assets.IsLoaded(item)
    local d = describe(item)
    if not d then return false end
    local e = entries[entryKey(d)]
    if e then return e.state == "done" end
    if d.kind == "material" then return mats[d.name .. "|" .. d.flags] and true or false end
    return false
end

--[[ Ce qui a été préchargé : { queued, done, failed, time (s), bytes (images, estimation),
     items = { { kind, name, state, ms, bytes }, ... } } du plus long au plus court. ]]--
function Assets.Stats()
    local out = { queued = 0, done = 0, failed = 0, time = 0, bytes = 0, items = {} }
    for _, e in pairs(entries) do
        out[e.state] = out[e.state] + 1
        out.time = out.time + (e.ms or 0) / 1000
        out.bytes = out.bytes + (e.bytes or 0)
        out.items[#out.items + 1] = { kind = e.kind, name = e.label, state = e.state, ms = e.ms or 0, bytes = e.bytes or 0 }
    end
    table.sort(out.items, function(a, b)
        if a.ms ~= b.ms then return a.ms > b.ms end
        return a.name < b.name
    end)
    return out
end

-- limule_assets [all] (mode dev seulement) : les 15 plus longs (tout avec « all »), puis ce qui manque.
Limule.Dev.Command("limule_assets", function(_, _, args)
    local s = Assets.Stats()
    local all = args[1] == "all"
    log.info("assets: %d loaded, %d missing, %d waiting, %.0f ms in total, about %.1f MB of images",
        s.done, s.failed, s.queued, s.time * 1000, s.bytes / 1048576)
    local shown = 0
    for _, it in ipairs(s.items) do
        if it.state == "done" and (all or shown < 15) then
            shown = shown + 1
            if it.bytes > 0 then
                log.info("  %6.1f ms  %-8s %s (%.1f MB)", it.ms, it.kind, it.name, it.bytes / 1048576)
            else
                log.info("  %6.1f ms  %-8s %s", it.ms, it.kind, it.name)
            end
        end
    end
    if not all and s.done > shown then log.info("  ... %d more: limule_assets all", s.done - shown) end
    for _, it in ipairs(s.items) do
        if it.state == "failed" then log.warn("  missing   %-8s %s", it.kind, it.name) end
    end
end)

-- === Les assets de la lib, à la connexion =====================================

-- Les polices les plus dessinées par les widgets et le menu ; les sons passent par sound.PlayFile, déjà sans à-coup.
local LIB_ASSETS = {
    { material = "limule/circle.png", flags = "smooth mips" },
    { material = "limule/logo.png", flags = "smooth mips" },
    { font = 11, weight = 700 }, { font = 12, weight = 400 }, { font = 12, weight = 500 }, { font = 12, weight = 600 },
    { font = 12, weight = 700 }, { font = 13, weight = 400 }, { font = 13, weight = 500 }, { font = 13, weight = 600 },
    { font = 14, weight = 500 }, { font = 14, weight = 600 }, { font = 14, weight = 700 }, { font = 16, weight = 700 },
    { font = 12, weight = 500, mono = true },
    { iconfont = 16 }, { iconfont = 20 }, { iconfont = 20, style = "fill" },
}

local function preloadLib()
    Assets.Preload(LIB_ASSETS, function(_, info)
        log.debug("assets: library ready (%d loaded, %d missing, %.0f ms)", info.loaded, #info.failed, info.time * 1000)
    end)
end

hook.Add("InitPostEntity", HOOK, preloadLib)

