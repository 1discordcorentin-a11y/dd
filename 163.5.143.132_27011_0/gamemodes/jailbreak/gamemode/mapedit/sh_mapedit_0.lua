-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/mapedit/sh_mapedit.lua
-- Map edit mode (superadmins): places rocks, resource spawns, wall attachments, item and weapon spawners,
-- vending machines. One JSON file per map in data/jailbreak/mapedit/<map>.json.
-- Open with !jbedit in the chat or jb_edit in the console (no key on purpose).
JailBreak.MapEdit = JailBreak.MapEdit or {}
local ME = JailBreak.MapEdit

ME.NET_REQUEST = "JailBreak:MapEdit"        -- client -> server, JSON action
ME.NET_STATE = "JailBreak:MapEdit_State"    -- server -> editors, compressed JSON of the working copy
ME.MAX_POINTS = 600
ME.MAX_POOLS = 80
ME.MAX_ENTRIES = 40

-- Point types. pool = kind of pool it draws from (nil = none). Order = order in the menu.
--   fields: which settings the inspector shows for this type
--   wall: put on the wall aimed at (gap = distance to it, 6 by default); turn: R turns it against the wall (ang.r)
ME.Types = {
    { id = "rock",  name = "Rochers",           one = "Rocher",          color = "#8F9CA9", pool = "rock",   fields = { "hits", "respawn" },
      desc = "Se casse à la pioche et donne de l'argent (montants dans mining/sv_config.lua)." },
    { id = "res",   name = "Ressources",        one = "Ressource",       color = "#7CD652", pool = "res",    fields = { "respawn" },
      desc = "Une ressource tirée au sort à chaque apparition." },
    { id = "att",   name = "Attachments",       one = "Attachment",      color = "#B07CFF", pool = "att",    fields = { "respawn" }, wall = true,
      desc = "Posé contre le mur visé. Seuls les attachments autorisés par le filtre ArcCW." },
    { id = "item",  name = "Objets aléatoires", one = "Objet aléatoire", color = "#36C5D6", pool = "item",   fields = { "respawn", "mode" },
      desc = "Un objet tiré au sort dans le pool : soin, Kevlar, arme." },
    { id = "wfix",  name = "Arme fixe",         one = "Arme fixe",       color = "#F5C542", pool = nil,      fields = { "weapon", "respawn", "mode" }, wall = true, gap = 0.2, turn = true,
      desc = "Toujours la même arme à cet endroit. Vise un mur pour l'accrocher dessus, le sol pour la poser. R la fait tourner." },
    { id = "wrand", name = "Arme aléatoire",    one = "Arme aléatoire",  color = "#FF6FAE", pool = "weapon", fields = { "respawn", "mode" }, wall = true, gap = 0.2, turn = true,
      desc = "Une arme tirée au sort dans le pool à chaque apparition. Vise un mur pour l'accrocher dessus, le sol pour la poser. R la fait tourner." },
    { id = "bench", name = "Établis",           one = "Établi",          color = "#E0A86E", pool = nil,      fields = { "bench" },
      desc = "Établi de craft. Coche ce qu'on peut y fabriquer. Sans choix, il garde les recettes de son type." },
    { id = "vend",  name = "Distributeur",      one = "Distributeur",    color = "#4C94FF", pool = nil,      fields = { "teams", "shop" },
      desc = "Choisis qui peut l'utiliser et ce qu'il vend, avec ses propres prix." },
    -- VIP machine (gamemode/coins, user 2026-12-22): gifts for the whole server, kill messages and sounds, paid in coins
    { id = "vip",   name = "Cantine VIP",       one = "Cantine VIP",     color = "#FFC94A", pool = nil,      fields = {},
      desc = "Distributeur doré : cadeaux pour tout le serveur, messages et sons de kill, payés en coins (prix dans coins/sh_coins.lua)." },
    -- Vote NPC (gamemode/vote, user 2026-12-24): opens the Top-Serveurs vote page, paid in coins
    { id = "voter", name = "Bureau de vote",    one = "Bureau de vote",  color = "#FFE08A", pool = nil,      fields = {},
      desc = "PNJ qui ouvre le vote Top-Serveurs et donne des coins (réglages dans vote/sh_vote.lua)." },
    -- Warehouse crates (gamemode/warehouse, user 2026-12-19): escaped players carry crates from shelves to docks
    { id = "shelf", name = "Étagères à caisses", one = "Étagère",        color = "#C08A4E", pool = nil,      fields = { "respawn" },
      desc = "Une caisse apparaît ici. Un évadé la prend avec E et la porte jusqu'à un quai (montants dans warehouse/sh_warehouse.lua)." },
    { id = "dock",  name = "Quais de livraison", one = "Quai",           color = "#7CD652", pool = nil,      fields = {},
      desc = "Zone de dépôt des caisses : l'évadé appuie sur E à côté pour livrer et toucher l'argent." },
    -- Weapon dealer (gamemode/dealer, user 2026-12-19): NPC that sells weapons, attachments, tools and ammo
    { id = "dealer", name = "Marchands d'armes", one = "Marchand d'armes",   color = "#E5383B", pool = nil,      fields = { "dname", "dmodel", "teams", "restock", "dealer" },
      desc = "PNJ dehors. Vend armes, attachments, outils et munitions. Chaque marchand a ses articles, ses prix et son stock (catalogue par défaut dans dealer/sh_dealer.lua)." },
    -- Prison rules poster (gamemode/rules, user 2026-12-24). wallOnly: refused anywhere but on a wall; gap: distance to the wall
    { id = "poster", name = "Affiches du règlement", one = "Affiche",      color = "#F28C28", pool = nil,      fields = { "psize" }, wall = true, wallOnly = true, gap = 1.2,
      desc = "Affiche des règles, à poser sur un mur. Vise l'endroit où tu veux son centre (texte dans rules/sh_rules_poster.lua)." },
    -- Wall for the guards only (mapedit/sh_guard_zone.lua, user 2026-12-27)
    { id = "gzone", name = "Zones gardiens", one = "Zone gardiens", color = "#3F7BFF", pool = nil, fields = { "zone" },
      desc = "Mur invisible pour les gardiens seulement. Prisonniers, évadés et balles passent. Actif après Sauvegarder." },
    -- Painted line, only visual (entity jb_line, user 2026-12-27). Placed with two clicks: start, end
    { id = "line", name = "Lignes de couleur", one = "Ligne", color = "#DCE6F0", pool = nil, fields = { "line" },
      desc = "Ligne bleue ou rouge peinte au sol ou sur un mur, juste visuelle. Clic gauche au départ, puis clic gauche à l'arrivée." },
    -- Note of an editor (user 2026-12-27): never spawned, only sent to the editors
    { id = "note", name = "Notes", one = "Note", color = "#FFF04D", pool = nil, fields = { "note" }, wall = true, gap = 1,
      desc = "Un texte pour signaler un problème ou te rappeler un truc. Visible seulement dans le mode édition, jamais par les joueurs." },
}
ME.TypeById = {}
for _, t in ipairs(ME.Types) do ME.TypeById[t.id] = t end

-- Default settings of a new point of each type
ME.Defaults = {
    rock  = { pool = "rock_default", hits = 4, respawn = 90 },
    res   = { pool = "res_default", respawn = 60 },
    att   = { pool = "att_default", respawn = 90 },
    item  = { pool = "item_default", respawn = 120, mode = "pickup" },
    wfix  = { weapon = "arccw_ur_deagle", respawn = 0, mode = "round" },
    wrand = { pool = "wpn_default", respawn = 300, mode = "pickup" },
    bench = { bench = "legal" },
    -- shop = nil: every product of the catalogue (shop/sh_shop.lua) at its catalogue price
    vend  = { teams = { prisoner = true, escaped = true } },
    vip   = {},
    voter = {},
    shelf = { respawn = 60 },
    dock  = {},
    -- offer = nil: the default catalogue of dealer/sh_dealer.lua; restock in minutes, 0 = each round
    dealer = { teams = { escaped = true }, dmodel = "dealer", restock = 0 },
    poster = { psize = "medium" },
    gzone = { w = 128, d = 16, h = 128 }, -- units: width, depth, height
    line  = { lcolor = "blue", lw = 8 }, -- + b = end, n = direction the surface faces; pos = start
    note  = { note = "" }, -- + by = who wrote it, at = when
}
ME.NoteMax = 300 -- characters (the page has the same limit)

ME.ZoneLimits = { w = { 16, 4096 }, d = { 8, 4096 }, h = { 16, 2048 } }

ME.LineColors = {
    blue = { name = "Bleue", color = Color(76, 148, 255) },
    red  = { name = "Rouge", color = Color(229, 56, 59) },
}
ME.LineWidths = { 2, 64 }
ME.LineMin, ME.LineMax = 4, 8192 -- length, units
if CLIENT then
    -- $decal: drawn over the surface it lies on, without flickering
    ME.LineMaterial = CreateMaterial("jb_line_paint", "UnlitGeneric", {
        ["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$nocull"] = 1, ["$decal"] = 1 })
end

-- Flat strip of a line: its two ends, half its width as a vector, and the direction it faces.
-- Half a width longer at each end, so two lines that share an end make a full corner. nil = no shape.
function ME:LineShape(from, to, normal, width, lift)
    local dir = to - from
    if dir:LengthSqr() < 1 then return end
    dir:Normalize()
    local side = dir:Cross(normal)
    if side:LengthSqr() < 0.01 then return end -- goes straight out of the surface
    side:Normalize()
    local face = side:Cross(dir)
    if face:Dot(normal) < 0 then face = -face end
    local half = width / 2
    local up = face * (lift or 0.3)
    return from - dir * half + up, to + dir * half + up, side * half, face
end

-- Things a random item pool can give besides weapons
ME.Items = {
    { id = "painkillers", name = "Antidouleurs", class = "weapon_jb_painkillers" },
    { id = "cigarettes",  name = "Cigarettes",   class = "weapon_jb_cigarettes" },
    { id = "kevlar",      name = "Kevlar +50" },
}
ME.ItemById = {}
for _, it in ipairs(ME.Items) do ME.ItemById[it.id] = it end

ME.BenchModel = "models/jailbreak_workbench.mdl" -- same model as the benches placed in Hammer
ME.BenchNames = { legal = "Légal", illegal = "Illégal" }

ME.TeamNames = { prisoner = "Prisonniers", escaped = "Évadés", guard = "Gardiens" }

ME.ResourceNames = {
    wood = "Bois", plastic = "Plastique", metal = "Métal", hinge = "Charnière",
    gunpowder = "Poudre", glue = "Colle", cloth = "Tissu", wepkits = "Kit d'arme",
}

-- Weapons offered in the weapon lists: ArcCW guns of the packs + the gamemode's own SWEPs worth placing
function ME:WeaponChoices()
    local out = {}
    for _, w in ipairs(weapons.GetList()) do
        local class = w.ClassName or ""
        local own = class:StartWith("weapon_jb_") and not class:find("_%d$") -- not the numbered tool copies
            and class ~= "weapon_jb_hands" and class ~= "weapon_jb_cuffed" and class ~= "weapon_jb_tray" and not class:find("_base$")
        if class:StartWith("arccw_ur_") or own then
            out[#out + 1] = { id = class, name = w.PrintName or class }
        end
    end
    table.sort(out, function(a, b) return a.name < b.name end)
    return out
end

function ME:WeaponName(class)
    local w = weapons.GetStored(class)
    return w and w.PrintName or class
end

-- Where the weapon of a point really goes: entity position and angles (server spawn and preview of the editor)
function ME:WeaponPlace(class, pos, ang, wall)
    if wall then return JailBreak:WeaponOnWall(class, pos, ang.y, ang.r) end
    local swep = weapons.Get(class)
    if swep and swep.JBLayFlat then return JailBreak:WeaponOnFloor(class, pos, ang.y) end
    return pos + Vector(0, 0, 6), Angle(0, ang.y, 90) -- lying flat
end

