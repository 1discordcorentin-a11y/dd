-- oink.industries
-- lua source: addons/lp_hud/lua/lp_hud/cl_f4_data.lua
--[[-------------------------------------------------------------------------
    LP HUD : données du menu F4 (client)
    Lecture des tables DarkRP (RPExtraTeams, DarkRPEntities, CustomShipments,
    DarkRP.getCategories) et actions via les commandes DarkRP officielles.
    Le serveur DarkRP reste seul juge : prix, places, restrictions, votes.
---------------------------------------------------------------------------]]

LPHud.F4Data = LPHud.F4Data or {}
local D   = LPHud.F4Data
local cfg = LPHud.Config

local function money(n) return LPHud.Argent(n) end

function D.Money(ply)
    return tonumber(ply.getDarkRPVar and ply:getDarkRPVar("money")) or 0
end

function D.CanAfford(ply, price)
    if ply.canAfford then return ply:canAfford(price) end
    return D.Money(ply) >= price
end

local function safe(fn, ...)
    if not isfunction(fn) then return nil end
    local ok, res = pcall(fn, ...)
    if ok then return res end
    return nil
end

local function matches(query, ...)
    if not query or query == "" then return true end
    for _, s in ipairs({ ... }) do
        if isstring(s) and string.find(string.lower(s), query, 1, true) then return true end
    end
    return false
end

local function firstModel(m)
    if istable(m) then return m[1] end
    return m
end
D.FirstModel = firstModel

---------------------------------------------------------------- catégories DarkRP (ordre, couleur, visibilité)
local function catInfo(kind, name)
    if DarkRP and DarkRP.getCategories then
        local all = DarkRP.getCategories()
        for _, c in ipairs((all and all[kind]) or {}) do
            if c.name == name then return c end
        end
    end
    return nil
end

local function colorOf(c)
    if c and c.color then return { c.color.r or 198, c.color.g or 168, c.color.b or 117 } end
    return { 140, 141, 146 }
end

-- Regroupe une liste d'objets par nom de catégorie, triés comme DarkRP les trie
local function group(kind, list, catName)
    local byName, order = {}, {}
    for _, item in ipairs(list) do
        local cn = catName(item) or "Autres"
        if not byName[cn] then
            local info = catInfo(kind, cn)
            byName[cn] = { title = cn, color = colorOf(info), sort = info and info.sortOrder or 100, info = info, items = {} }
            order[#order + 1] = byName[cn]
        end
        table.insert(byName[cn].items, item)
    end
    table.sort(order, function(a, b) if a.sort ~= b.sort then return a.sort < b.sort end return a.title < b.title end)
    return order
end

local function catVisible(sec, ply)
    if sec.info and sec.info.canSee then
        local r = safe(sec.info.canSee, ply)
        if r == false then return false end
    end
    return true
end

---------------------------------------------------------------- métiers
local fichierFavoris = "lp_hud/f4_metiers_favoris.json"
local favoris

local function favorisMetiers()
    if favoris then return favoris end
    local brut = file.Read(fichierFavoris, "DATA")
    local donnees = brut and util.JSONToTable(brut)
    favoris = istable(donnees) and donnees or {}
    return favoris
end

function D.JobCanFavorite(job)
    return isstring(job.command) and job.command ~= ""
end

function D.JobIsFavorite(job)
    return D.JobCanFavorite(job) and favorisMetiers()["job:" .. job.command] == true
end

function D.ToggleJobFavorite(job)
    if not D.JobCanFavorite(job) then return end
    local liste = favorisMetiers()
    local cle = "job:" .. job.command
    if liste[cle] == true then liste[cle] = nil else liste[cle] = true end
    file.CreateDir("lp_hud")
    file.Write(fichierFavoris, util.TableToJSON(liste))
end

function D.JobStatus(job, ply)
    if ply:Team() == job.team then return false, "C'est ton métier actuel", "current" end
    if job.admin == 1 and not ply:IsAdmin() then return false, "Réservé au staff", "restricted" end
    if job.admin and job.admin > 1 and not ply:IsSuperAdmin() then return false, "Réservé à la direction", "restricted" end
    local need = job.NeedToChangeFrom
    if need then
        local okFrom = istable(need) and table.HasValue(need, ply:Team()) or (need == ply:Team())
        if not okFrom then
            local first = istable(need) and need[1] or need
            return false, "Accessible depuis : " .. (team.GetName(first) or "un autre métier"), "restricted"
        end
    end
    if job.customCheck then
        local r = safe(job.customCheck, ply)
        if r == false then
            local msg = job.CustomCheckFailMsg
            if isfunction(msg) then msg = safe(msg, ply, job) end
            return false, isstring(msg) and msg or "Conditions non remplies", "restricted"
        end
    end
    local maxp = tonumber(job.max) or 0
    if maxp > 0 and team.NumPlayers(job.team) >= maxp then return false, "Complet", "full" end
    return true
end

function D.JobAccess(job)
    if job.admin and job.admin > 0 then return "Staff" end
    if job.vote or job.RequiresVote then return "Vote" end
    return "Libre"
end

function D.Jobs(ply, query)
    local list = {}
    for _, job in ipairs(RPExtraTeams or {}) do
        -- lp_cacheF4 (jobs.lua) : métier obtenu autrement (ex. Maire, par élection) ; visible seulement si c'est le sien
        local cache = job.lp_cacheF4 and ply:Team() ~= job.team
        if not cache and matches(query, job.name, job.category) then list[#list + 1] = job end
    end
    local out = {}
    for _, sec in ipairs(group("jobs", list, function(j) return j.category end)) do
        if catVisible(sec, ply) then
            local items = {}
            for _, job in ipairs(sec.items) do
                local ok, reason, kind = D.JobStatus(job, ply)
                if not (cfg.F4.MasquerIndisponibles and kind == "restricted") then
                    local n, maxp = team.NumPlayers(job.team), tonumber(job.max) or 0
                    items[#items + 1] = {
                        kind = "job", id = "job" .. tostring(job.team), name = job.name or "?",
                        model = firstModel(job.model),
                        line1 = money(job.salary or 0) .. " / paie",
                        line2 = n .. " / " .. (maxp > 0 and maxp or "∞"),
                        badge = (kind == "current") and "ACTUEL" or (isstring(job.lp_badge) and job.lp_badge or nil),
                        current = kind == "current",
                        disabled = (not ok) and kind ~= "current",
                        reason = reason, data = job,
                    }
                end
            end
            if #items > 0 then out[#out + 1] = { title = sec.title, color = sec.color, items = items } end
        end
    end
    return out
end

function D.BecomeJob(job)
    local ply = LocalPlayer()
    local needVote = job.vote or (isfunction(job.RequiresVote) and safe(job.RequiresVote, ply, job.team))
    if needVote then RunConsoleCommand("DarkRP", "vote" .. job.command)
    else RunConsoleCommand("DarkRP", job.command) end
end

function D.JobModels(job)
    if istable(job.model) then return job.model end
    return { job.model }
end

function D.PreferredModelIndex(job)
    local models = D.JobModels(job)
    if DarkRP and DarkRP.getPreferredJobModel then
        local pref = safe(DarkRP.getPreferredJobModel, job.team)
        for i, m in ipairs(models) do if m == pref then return i end end
    end
    return 1
end

function D.SetPreferredModel(job, model)
    if DarkRP and DarkRP.setPreferredJobModel then safe(DarkRP.setPreferredJobModel, job.team, model) end
end

function D.WeaponName(class)
    local w = weapons.Get(class)
    local n = (w and w.PrintName) or class
    if language and language.GetPhrase then n = language.GetPhrase(n) end
    return n
end

---------------------------------------------------------------- entités
-- objet réservé à d'autres métiers (champ « allowed » de DarkRP) : le joueur n'est pas concerné
-- 2.3.5 : une liste vide = réservé à personne (objets neutralisés, ex. lp_secours) → masqué aussi
local function autreMetier(item, ply)
    return istable(item.allowed) and not table.HasValue(item.allowed, ply:Team())
end

-- 2.3.5 : catégorie masquée (Config.F4.CategoriesMasquees) ou réservée à certains métiers (Config.F4.CategoriesReservees)
local function categorieCachee(sec, ply)
    local nom = sec.title
    if (cfg.F4.CategoriesMasquees or {})[nom] then return true end
    local f = (cfg.F4.CategoriesReservees or {})[nom]
    if isfunction(f) then return safe(f, ply) ~= true end
    return false
end
local function masquer(item, ply)
    return cfg.F4.MasquerAutresMetiers ~= false and autreMetier(item, ply)
end

local function allowedFor(item, ply)
    if istable(item.allowed) and #item.allowed > 0 and not table.HasValue(item.allowed, ply:Team()) then
        return false, "Réservé à certains métiers"
    end
    if item.customCheck then
        local r = safe(item.customCheck, ply)
        if r == false then
            local msg = item.CustomCheckFailMsg
            if isfunction(msg) then msg = safe(msg, ply, item) end
            return false, isstring(msg) and msg or "Indisponible"
        end
    end
    return true
end

local function priceOf(item, ply, base)
    if isfunction(item.getPrice) then
        local p = safe(item.getPrice, ply, base)
        if tonumber(p) then return tonumber(p) end
    end
    return tonumber(base) or 0
end

function D.Entities(ply, query)
    local list = {}
    for _, e in ipairs(DarkRPEntities or {}) do
        if matches(query, e.name, e.category) then list[#list + 1] = e end
    end
    local out = {}
    for _, sec in ipairs(group("entities", list, function(e) return e.category end)) do
        if catVisible(sec, ply) and not categorieCachee(sec, ply) then
            local items = {}
            for _, e in ipairs(sec.items) do
                if masquer(e, ply) then goto suivant end
                local ok, reason = allowedFor(e, ply)
                local price = priceOf(e, ply, e.price)
                items[#items + 1] = {
                    kind = "buy", id = "ent" .. tostring(e.cmd), name = e.name or "?", model = firstModel(e.model),
                    classe = e.ent,
                    line1 = money(price), line2 = (tonumber(e.max) and e.max > 0) and ("max " .. e.max) or "",
                    price = price, disabled = not ok, reason = reason,
                    action = function() RunConsoleCommand("DarkRP", e.cmd) end,
                }
                ::suivant::
            end
            if #items > 0 then out[#out + 1] = { title = sec.title, color = sec.color, items = items } end
        end
    end
    -- 2.1.4 : munitions DarkRP (GAMEMODE.AmmoTypes, catégories « ammo »), ex. pièces détachées du dépanneur.
    -- Achat comme le F4 de DarkRP : « DarkRP buyammo <id> » (cl_entitiestab.lua) ; le serveur revérifie (canBuyAmmo).
    local munitions = {}
    for _, a in ipairs((GAMEMODE and GAMEMODE.AmmoTypes) or {}) do
        if matches(query, a.name, a.category) then munitions[#munitions + 1] = a end
    end
    for _, sec in ipairs(group("ammo", munitions, function(a) return a.category end)) do
        if catVisible(sec, ply) and not categorieCachee(sec, ply) then
            local items = {}
            for _, a in ipairs(sec.items) do
                if masquer(a, ply) then goto suivantMun end
                local ok, reason = allowedFor(a, ply)
                local price = priceOf(a, ply, a.price)
                items[#items + 1] = {
                    kind = "buy", id = "ammo" .. tostring(a.id), name = a.name or "?", model = firstModel(a.model),
                    line1 = money(price), line2 = (tonumber(a.amountGiven) or 0) > 0 and ("x" .. a.amountGiven) or "",
                    price = price, disabled = not ok, reason = reason,
                    action = function() RunConsoleCommand("DarkRP", "buyammo", tostring(a.id)) end,
                }
                ::suivantMun::
            end
            if #items > 0 then out[#out + 1] = { title = sec.title, color = sec.color, items = items } end
        end
    end
    return out
end

---------------------------------------------------------------- armement (armes à l'unité + cargaisons)
function D.Weapons(ply, query)
    local singles, ships = {}, {}
    for _, s in ipairs(CustomShipments or {}) do
        if matches(query, s.name, s.category) then
            if s.separate then singles[#singles + 1] = s end
            if not s.noship then ships[#ships + 1] = s end
        end
    end
    local out = {}
    local function add(kind, list, suffix, single)
        for _, sec in ipairs(group(kind, list, function(s) return s.category end)) do
            if catVisible(sec, ply) then
                local items = {}
                for _, s in ipairs(sec.items) do
                    if masquer(s, ply) then goto suivant end
                    local ok, reason = allowedFor(s, ply)
                    local price = single and priceOf(s, ply, s.pricesep) or priceOf(s, ply, s.price)
                    items[#items + 1] = {
                        kind = "buy", id = (single and "w" or "s") .. tostring(s.name), name = s.name or "?", model = firstModel(s.model),
                        line1 = money(price), line2 = single and "à l'unité" or ("lot de " .. (s.amount or 10)),
                        price = price, disabled = not ok, reason = reason,
                        action = single and function() RunConsoleCommand("DarkRP", "buy", s.name) end
                                         or function() RunConsoleCommand("DarkRP", "buyshipment", s.name) end,
                    }
                    ::suivant::
                end
                if #items > 0 then out[#out + 1] = { title = sec.title .. suffix, color = sec.color, items = items } end
            end
        end
    end
    add("weapons", singles, "", true)
    add("shipments", ships, " · cargaisons", false)
    return out
end

