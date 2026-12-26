-- oink.industries
-- lua source: addons/lbdh_icones/lua/icones/client/10_recette.lua
--[[ Ce qu'il faut dessiner pour une classe : ses modèles (« recette »), la vue, la teinte du fond et un glyphe de
     secours quand aucun modèle n'est trouvé.
       recette = { view = "arme" | "objet", parts = { { m = modèle, p = Vector, seq = séquence, skin, bg } } }
     Ordre : config (Modèles imposés), cas connus (ARC9, emplacements Gredwitch), Icones.ModelesConnus, modèles
     relevés sur la carte par le serveur (entités), puis les champs du tableau ENT / SWEP. ]]--

local I = Icones

I.Learned = I.Learned or {}

-- Mains et modèles de remplacement : jamais dessinés (le glyphe est plus parlant).
local SKIP = { "c_arms", "c_hands", "v_hands", "arms/", "/hands", "w_toolgun.mdl", "mm1/box.mdl" }

local function valid(m)
    if not isstring(m) or m == "" then return false end
    m = string.lower(m)
    if not string.EndsWith(m, ".mdl") or string.find(m, "error.mdl", 1, true) then return false end
    for _, h in ipairs(SKIP) do
        if string.find(m, h, 1, true) then return false end
    end
    return file.Exists(m, "GAME")
end

-- Premier modèle présent parmi les arguments (textes ou listes de textes).
local function pick(...)
    for i = 1, select("#", ...) do
        local v = select(i, ...)
        if istable(v) then
            for _, m in ipairs(v) do
                if valid(m) then return string.lower(m) end
            end
        elseif valid(v) then
            return string.lower(v)
        end
    end
end

local function one(m, view, extra)
    local part = { m = m, p = Vector(0, 0, 0) }
    if extra then table.Merge(part, extra) end
    return { view = view, parts = { part } }
end

-- Séquence « idle » d'une arme ARC9 (son tableau Animations peut la renommer), comme le fait la scène de LimuleLib.
local function arc9Idle(t)
    local ae = istable(t.Animations) and t.Animations.idle
    local src = istable(ae) and ae.Source
    if istable(src) then src = src[1] end
    return (isstring(src) or isnumber(src)) and src or "idle"
end

-- Emplacement Gredwitch : le socle, la partie qui pivote puis le canon, posés comme le fait gred_emp_base.
local function gredwitch(t)
    local parts = {}
    local yawPos = isvector(t.YawPos) and t.YawPos or Vector(0, 0, 0)
    local turretPos = isvector(t.TurretPos) and t.TurretPos or Vector(0, 0, 0)
    local hull, yaw, turret = pick(t.HullModel), pick(t.YawModel), pick(t.TurretModel)
    if hull then parts[#parts + 1] = { m = hull, p = Vector(0, 0, 0) } end
    if yaw then
        parts[#parts + 1] = { m = yaw, p = Vector(yawPos) }
        turretPos = yawPos + turretPos
    end
    if turret then parts[#parts + 1] = { m = turret, p = Vector(turretPos) } end
    local wheels = pick(t.WheelsModel)
    if wheels and isvector(t.WheelsPos) then parts[#parts + 1] = { m = wheels, p = Vector(t.WheelsPos) } end
    if #parts > 0 then return { view = "objet", parts = parts } end
end

function I.Recipe(kind, class)
    local forced = pick((Limule.Config.Get("icones", "Modeles") or {})[class])
    local view = kind == "weapon" and "arme" or "objet"
    if forced then return one(forced, view) end
    if I.ModelesConnus[class] == false then return end

    local t = (kind == "weapon" and weapons.Get(class) or scripted_ents.Get(class)) or {}

    if kind == "weapon" then
        -- ARC9 dessine son modèle de vue en main (MirrorVMWM) : son WorldModel n'est qu'un modèle de remplacement.
        if t.ARC9 and t.MirrorVMWM then
            local m = pick(t.WorldModelMirror, t.ViewModel)
            if m then
                return one(m, view, { seq = arc9Idle(t), skin = tonumber(t.DefaultSkin),
                    bg = isstring(t.DefaultBodygroups) and t.DefaultBodygroups or nil })
            end
        end
        local m = pick(I.ModelesConnus[class], t.WorldModel, t.ViewModel)
        if m then return one(m, view) end
        return
    end

    if t.HullModel or t.TurretModel then
        local r = gredwitch(t)
        if r then return r end
    end
    local m = pick(I.ModelesConnus[class], I.Learned[class], t.Model, t.MDL, t.WorldModel, t.model)
    if m then return one(m, view) end
end

-- Modèles relevés sur la carte par le serveur ; une icône déjà dessinée est refaite si son modèle change.
function I.Learn(list)
    for _, it in ipairs(list or {}) do
        if isstring(it.c) and isstring(it.m) then
            I.Learned[it.c] = it.m
            local e = I.Mats and I.Mats[it.c]
            if e and I.Update then I.Update(e) end
        end
    end
end

-- Nom et catégorie affichés au menu Q.
function I.Info(kind, class)
    local src = list.GetForEdit or list.Get
    local entry = src(kind == "weapon" and "Weapon" or "SpawnableEntities")[class] or {}
    local cat = entry.Category
    if not isstring(cat) then cat = cat and tostring(cat) or "Other" end
    return { name = tostring(entry.PrintName or class), cat = cat }
end

-- Teinte du fond : la même pour toute une catégorie.
function I.Hue(cat)
    return (tonumber(util.CRC(string.lower(cat or ""))) or 0) % 360
end

-- Glyphe Phosphor de secours (aucun modèle), choisi sur la classe, le nom et la catégorie. Le premier qui colle gagne.
local GLYPHS = {
    { "radio", "radio" }, { "siren", "siren" }, { "sirène", "siren" }, { "piano", "piano-keys" },
    { "guitar", "guitar" }, { "cloche", "bell" }, { "bell", "bell" }, { "cierge", "fire" }, { "encens", "fire" },
    { "tombe", "cross" }, { "grave", "cross" }, { "bible", "book-open" }, { "missel", "book-open" },
    { "registre", "notebook" }, { "benedic", "hands-praying" }, { "bénédic", "hands-praying" },
    { "courrier", "envelope" }, { "lettre", "mailbox" }, { "mail", "mailbox" },
    { "strat", "map-trifold" }, { "carte", "map-trifold" }, { "tableau", "chalkboard" }, { "board", "chalkboard" },
    { "appel", "clipboard-text" }, { "seringue", "syringe" }, { "syringe", "syringe" }, { "bandage", "bandaids" },
    { "medic", "first-aid-kit" }, { "médic", "first-aid-kit" }, { "secours", "first-aid-kit" },
    { "health", "first-aid-kit" }, { "jumelle", "binoculars" }, { "binocular", "binoculars" },
    { "boutique", "storefront" }, { "shop", "storefront" }, { "dealer", "storefront" }, { "resell", "storefront" },
    { "discord", "discord-logo" }, { "reglement", "scroll" }, { "règlement", "scroll" }, { "workshop", "package" },
    { "intendant", "user" }, { "npc", "user" }, { "pnj", "user" },
    { "gisement", "mountains" }, { "construction", "hammer" }, { "chantier", "hammer" },
    { "repar", "wrench" }, { "répar", "wrench" }, { "wrench", "wrench" }, { "tool", "wrench" }, { "outil", "wrench" },
    { "armur", "lockers" }, { "armory", "lockers" },
    { "caisse", "package" }, { "crate", "package" }, { "ammo", "package" }, { "munition", "package" },
    { "avion", "airplane" }, { "lfs", "airplane" }, { "lvs", "airplane" }, { "plane", "airplane" },
    { "parachut", "parachute" }, { "bomb", "bomb" }, { "rocket", "rocket" }, { "missile", "rocket" },
    { "knife", "knife" }, { "couteau", "knife" }, { "dague", "knife" }, { "axe", "axe" }, { "hache", "axe" },
    { "ciga", "cigarette" }, { "menotte", "lock" }, { "cuff", "lock" },
    { "pass", "identification-card" }, { "soldbuch", "identification-card" }, { "papier", "file-text" },
    { "paper", "file-text" }, { "printer", "printer" }, { "whistle", "megaphone" }, { "sifflet", "megaphone" },
    { "voice", "megaphone" }, { "flag", "flag" }, { "drapeau", "flag" }, { "ctf", "flag" },
    { "gas", "gas-pump" }, { "pocket", "backpack" }, { "poche", "backpack" }, { "hands", "hand" },
    { "mains", "hand" },
}

function I.Glyph(kind, class, info)
    local hay = string.lower(class .. " " .. (info.name or "") .. " " .. (info.cat or ""))
    for _, g in ipairs(GLYPHS) do
        if string.find(hay, g[1], 1, true) then return g[2] end
    end
    return kind == "weapon" and "crosshair" or "cube"
end

