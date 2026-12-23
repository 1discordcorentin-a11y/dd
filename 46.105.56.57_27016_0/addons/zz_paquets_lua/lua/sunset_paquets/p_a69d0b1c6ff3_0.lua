-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_a69d0b1c6ff3.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/sunseteasy_platup/lua/","sunseteasy_platup/sh_core.lua",[=[
--[[
    Sunset EasyRP - PlateUp
    Logique partagee : modeles, objets (serialisation), commandes, plat du jour,
    améliorations (lecture), et surtout la RESOLUTION des interactions : la meme
    fonction sert au client (aide contextuelle du HUD) et au serveur (execution),
    ce qui garantit que l'aide affichee correspond a ce qui va se passer.
]]--

PlateUp = PlateUp or {}
local C = PlateUp.Config
local Items = PlateUp.Items

-- ===========================================================================
--  Modeles (compile de l'addon, sinon repli bloc hunter)
-- ===========================================================================
local tModelCache = {}

function PlateUp.Model(sKey)
    local cached = tModelCache[sKey]
    if cached then return cached end

    local def = C.Models[sKey]
    local res
    if def then
        if file.Exists(def.mdl, "GAME") then
            res = { mdl = def.mdl, zoff = 0, scale = 1, top = def.top or 0 }
        else
            local fb = def.fallback or {}
            res = { mdl = fb.mdl or "models/hunter/blocks/cube025x025x025.mdl", zoff = fb.zoff or 0, scale = fb.scale or 1, top = fb.top or def.top or 0, fallback = true }
        end
    else
        -- objets / garnitures : models/sunseteasy_platup/<cle>.mdl, sinon la petite boite hunter
        local sPath = "models/sunseteasy_platup/" .. sKey .. ".mdl"
        if file.Exists(sPath, "GAME") then
            local info = PlateUp.ModelInfo and PlateUp.ModelInfo[sKey]
            res = { mdl = sPath, zoff = 0, scale = 1, top = info and info.h or 5 }
        else
            res = { mdl = "models/hunter/blocks/cube025x025x025.mdl", zoff = 2.5, scale = 0.42, top = 5, fallback = true }
        end
    end
    tModelCache[sKey] = res
    return res
end

-- ===========================================================================
--  Objets
-- ===========================================================================
function PlateUp.NewItem(sId, tExtras, iPortions, bPlated)
    return { id = sId, extras = tExtras or {}, portions = iPortions, plated = bPlated or false }
end

function PlateUp.ItemDef(vItem)
    if istable(vItem) then return Items[vItem.id] end
    return Items[vItem]
end

function PlateUp.CopyItem(t)
    if not t then return nil end
    return { id = t.id, extras = table.Copy(t.extras or {}), portions = t.portions, plated = t.plated or false }
end

function PlateUp.HasExtra(tItem, sExtra)
    for _, v in ipairs(tItem.extras or {}) do
        if v == sExtra then return true end
    end
    return false
end

function PlateUp.SameExtras(a, b)
    a, b = a or {}, b or {}
    if #a ~= #b then return false end
    local t = {}
    for _, v in ipairs(a) do t[v] = (t[v] or 0) + 1 end
    for _, v in ipairs(b) do
        if not t[v] or t[v] == 0 then return false end
        t[v] = t[v] - 1
    end
    return true
end

function PlateUp.ExtraLabel(sExtra)
    return PlateUp.ExtraNames[sExtra] or sExtra
end

function PlateUp.ExtrasLabel(tExtras)
    local t = {}
    for _, e in ipairs(tExtras or {}) do t[#t + 1] = PlateUp.ExtraLabel(e) end
    return table.concat(t, ", ")
end

-- Nom complet : "Pizza crue (Oignon) x4"
function PlateUp.ItemName(tItem, bNoCount)
    if not tItem then return "" end
    local def = Items[tItem.id]
    local s = def and def.name or tostring(tItem.id)
    if tItem.extras and #tItem.extras > 0 then s = s .. " (" .. PlateUp.ExtrasLabel(tItem.extras) .. ")" end
    if not bNoCount and tItem.portions and tItem.portions > 1 then s = s .. " x" .. tItem.portions end
    return s
end

function PlateUp.ItemToString(tItem)
    if not tItem or not tItem.id then return "" end
    return table.concat({
        tItem.id,
        table.concat(tItem.extras or {}, ","),
        tItem.portions and tostring(tItem.portions) or "",
        tItem.plated and "1" or "0",
    }, "|")
end

function PlateUp.ItemFromString(s)
    if not isstring(s) or s == "" then return nil end
    local id, ex, po, pl = string.match(s, "^([^|]*)|([^|]*)|([^|]*)|([^|]*)$")
    if not id or id == "" or not Items[id] then return nil end
    local extras = {}
    if ex ~= "" then extras = string.Explode(",", ex) end
    return { id = id, extras = extras, portions = tonumber(po), plated = (pl == "1") }
end

-- ===========================================================================
--  Commandes des clients : { base = id du plat dresse, extras = {...} }
-- ===========================================================================
function PlateUp.OrderToString(o)
    if not o then return "" end
    return o.base .. "|" .. table.concat(o.extras or {}, ",")
end

function PlateUp.OrderFromString(s)
    if not isstring(s) or s == "" then return nil end
    local base, ex = string.match(s, "^([^|]*)|([^|]*)$")
    if not base or base == "" then return nil end
    local extras = {}
    if ex and ex ~= "" then extras = string.Explode(",", ex) end
    return { base = base, extras = extras }
end

function PlateUp.OrderName(o)
    if not o then return "" end
    local def = Items[o.base]
    local s = def and def.name or tostring(o.base)
    if o.extras and #o.extras > 0 then s = s .. " + " .. PlateUp.ExtrasLabel(o.extras) end
    return s
end

function PlateUp.ItemMatchesOrder(tItem, o)
    if not tItem or not o then return false end
    return tItem.plated == true and tItem.id == o.base and PlateUp.SameExtras(tItem.extras, o.extras)
end

local function pickWeighted(t)
    local total = 0
    for _, e in ipairs(t) do total = total + (e.w or 1) end
    local r = math.Rand(0, total)
    for _, e in ipairs(t) do
        r = r - (e.w or 1)
        if r <= 0 then return e end
    end
    return t[#t]
end

-- Genere une commande aleatoire pour un plat
function PlateUp.GenerateOrder(tDish)
    local base = pickWeighted(tDish.bases)
    local extras = {}
    local tPool = table.Copy(tDish.extras or {})
    local iMax = tDish.extrasMax or 0
    local iMin = tDish.extrasMin or 0
    if #tPool > 0 and iMax > 0 and (iMin > 0 or math.Rand(0, 1) < (tDish.extrasChance or 0)) then
        local n = math.random(math.max(1, iMin), math.min(iMax, #tPool))
        local iSides, iMaxSides = 0, PlateUp.MaxSides or 2
        for _ = 1, n do
            if #tPool == 0 then break end
            local e = pickWeighted(tPool)
            table.insert(extras, e.id)
            table.RemoveByValue(tPool, e)
            -- au plus MaxSides accompagnements (frites, haricots...) sur une assiette
            if PlateUp.SideExtras and PlateUp.SideExtras[e.id] then
                iSides = iSides + 1
                if iSides >= iMaxSides then
                    for i = #tPool, 1, -1 do
                        if PlateUp.SideExtras[tPool[i].id] then table.remove(tPool, i) end
                    end
                end
            end
        end
        table.sort(extras)
    end
    return { base = base.id, extras = extras }
end

-- ===========================================================================
--  Plat du jour
-- ===========================================================================
-- Numéro du jour (date serveur, décalé par DayOffset)
function PlateUp.GetDayNumber()
    local t = os.date("*t")
    local iDays = math.floor(os.time({ year = t.year, month = t.month, day = t.day, hour = 12 }) / 86400 + 0.5)
    return iDays + (C.DayOffset or 0)
end

-- Ordre des plats d'un cycle : chaque cycle de N jours (N = nombre de plats) passe
-- par TOUS les plats une fois, dans un ordre mélangé propre au cycle (déterministe :
-- même résultat sur le serveur, les clients et après un reboot). Le premier plat
-- d'un cycle n'est jamais le dernier du cycle précédent.
local tOrderCache = {}
local function rawOrder(iCycle)
    local n = #PlateUp.Dishes
    local t = {}
    for i = 1, n do t[i] = i end
    if C.ShuffleRotation then
        local seed = (iCycle * 7919 + 104729) % 2147483647
        if seed <= 0 then seed = seed + 2147483646 end
        local function rnd()
            seed = (seed * 16807) % 2147483647
            return seed
        end
        for i = n, 2, -1 do
            local j = (rnd() % i) + 1
            t[i], t[j] = t[j], t[i]
        end
    end
    return t
end

-- Contrainte d'écart : les plats servis dans les K derniers jours du cycle précédent
-- ne peuvent pas apparaître dans les K premiers jours du nouveau cycle. Avec N = 15
-- et K = 7, un plat revient au plus tôt 8 jours après son dernier passage.
local function arrange(iCycle, tPrev)
    local t = rawOrder(iCycle)
    local n = #t
    if not C.ShuffleRotation or not tPrev or n < 4 then return t end
    local K = math.min(C.RotationMinGap or 7, math.floor(n / 2))
    local tTail = {}
    for i = n - K + 1, n do tTail[tPrev[i]] = true end
    local tHead, tChosen, tOut = {}, {}, {}
    for _, v in ipairs(t) do
        if not tTail[v] and #tHead < K then
            tHead[#tHead + 1] = v
            tChosen[v] = true
        end
    end
    for i = 1, #tHead do tOut[i] = tHead[i] end
    for _, v in ipairs(t) do
        if not tChosen[v] then tOut[#tOut + 1] = v end
    end
    return tOut
end

function PlateUp.GetCycleOrder(iCycle)
    local cached = tOrderCache[iCycle]
    if cached then return cached end
    -- chaque cycle dépend du précédent : on construit depuis le cycle 0 (une seule fois, mis en cache)
    local iStart = 0
    for c = iCycle - 1, 0, -1 do
        if tOrderCache[c] then iStart = c + 1 break end
    end
    for c = math.max(iStart, 0), iCycle do
        if not tOrderCache[c] then
            tOrderCache[c] = arrange(c, tOrderCache[c - 1])
        end
    end
    return tOrderCache[iCycle]
end

-- Index (1..N) du plat pour un numéro de jour donné (défaut : aujourd'hui)
function PlateUp.GetDayIndex(iDay)
    local n = #PlateUp.Dishes
    if n == 0 then return 1 end
    iDay = iDay or PlateUp.GetDayNumber()
    local iCycle = math.floor(iDay / n)
    local iPos = iDay - iCycle * n
    return PlateUp.GetCycleOrder(iCycle)[iPos + 1] or 1
end

-- Les k prochains plats (à partir de demain), pour l'info admin
function PlateUp.GetUpcoming(k)
    local t = {}
    local iDay = PlateUp.GetDayNumber()
    for i = 1, k or 7 do
        local d = PlateUp.Dishes[PlateUp.GetDayIndex(iDay + i)]
        if d then t[#t + 1] = d end
    end
    return t
end

function PlateUp.GetDishOfDay()
    local sId = GetGlobalString("pu_dish", "")
    return PlateUp.DishById[sId] or PlateUp.Dishes[PlateUp.GetDayIndex()]
end

-- Ingredient fourni par la caisse automatique n°N aujourd'hui
function PlateUp.GetAutoIngredient(n)
    local d = PlateUp.GetDishOfDay()
    return d and d.ingredients[n] or nil
end

-- Nom de caisse pour un ingredient
function PlateUp.ProviderName(sId)
    local def = Items[sId]
    if not def then return "?" end
    return def.pname or def.name
end

-- ===========================================================================
--  Joueurs
-- ===========================================================================
function PlateUp.IsAdmin(ply)
    if not IsValid(ply) then return false end
    return ply:IsSuperAdmin() or C.AdminRanks[ply:GetUserGroup()] == true
end

function PlateUp.CanCook(ply)
    if not IsValid(ply) then return false end
    if table.IsEmpty(C.Jobs) then return true end
    if C.Jobs[team.GetName(ply:Team())] == true then return true end
    -- métier DarkRP marqué cook = true (TEAM_COOK du hungermod)
    if C.AllowCookFlag and RPExtraTeams then
        local t = RPExtraTeams[ply:Team()]
        if t and t.cook then return true end
    end
    return false
end

-- Objet en main. Cache par joueur (clé = chaîne réseau) : lu chaque frame par le HUD /
-- le rendu, et chaque tick par le SWEP -> on ne re-parse que quand la chaîne change.
function PlateUp.GetHand(ply)
    if not IsValid(ply) then return nil end
    local s = ply:GetNWString("pu_hand", "")
    if s == "" then return nil end
    local c = ply.PlatupHandCache
    if c and c.s == s then return c.t end
    local t = PlateUp.ItemFromString(s)
    ply.PlatupHandCache = { s = s, t = t }
    return t
end

function PlateUp.IsCookActive(ply)
    return IsValid(ply) and ply:Alive() and PlateUp.CanCook(ply) and IsValid(ply:GetWeapon("platup_hands"))
end

-- Améliorations : la liste des ids possèdes est reseautee en CSV (NWString pu_upg)
function PlateUp.GetUpgrades(ply)
    local t = {}
    if not IsValid(ply) then return t end
    local s = ply:GetNWString("pu_upg", "")
    if s == "" then return t end
    for _, id in ipairs(string.Explode(",", s)) do
        if C.Upgrades[id] then t[#t + 1] = id end
    end
    return t
end

function PlateUp.HasUpgrade(ply, sId)
    if not IsValid(ply) then return false end
    local s = ply:GetNWString("pu_upg", "")
    if s == "" then return false end
    return string.find("," .. s .. ",", "," .. sId .. ",", 1, true) ~= nil
end

-- Meilleure valeur numerique d'un champ parmi les améliorations possèdees
local function upgradeValue(ply, sKey, fDefault)
    local v = fDefault
    for _, id in ipairs(PlateUp.GetUpgrades(ply)) do
        local u = C.Upgrades[id]
        if u and isnumber(u[sKey]) and u[sKey] > v then v = u[sKey] end
    end
    return v
end

local function upgradeFlag(ply, sKey)
    for _, id in ipairs(PlateUp.GetUpgrades(ply)) do
        local u = C.Upgrades[id]
        if u and u[sKey] then return true end
    end
    return false
end

function PlateUp.ActSpeed(ply)     return (C.ActionSpeed or 1) * upgradeValue(ply, "actSpeed", 1) end
function PlateUp.CookSpeed(ply)    return (C.CookSpeed or 1) * upgradeValue(ply, "cookSpeed", 1) end
function PlateUp.NoBurn(ply)       return (not C.BurnEnabled) or upgradeFlag(ply, "noBurn") end
function PlateUp.TipBonus(ply)     return upgradeValue(ply, "tips", 0) end
function PlateUp.PatienceMult(ply) return upgradeValue(ply, "patience", 1) end
function PlateUp.SpawnMult(ply)    return upgradeValue(ply, "spawnSpeed", 1) end
function PlateUp.AutoWash(ply)     return upgradeFlag(ply, "autoWash") end

-- ===========================================================================
--  Etat des entites (lecture partagee)
-- ===========================================================================
-- Objet posé sur un appareil, même cache par entité (les fonctions de combinaison /
-- dressage ne modifient jamais l'objet reçu : elles retournent une copie).
function PlateUp.GetEntItem(ent)
    if not IsValid(ent) or not ent.GetItemStr then return nil end
    local s = ent:GetItemStr()
    if s == "" then return nil end
    local c = ent.PlatupItemCache
    if c and c.s == s then return c.t end
    local t = PlateUp.ItemFromString(s)
    ent.PlatupItemCache = { s = s, t = t }
    return t
end

-- ===========================================================================
--  Combinaisons / dressage (fonctions pures)
-- ===========================================================================

-- Essaie d'ajouter tOther SUR tRecv. Retourne l'objet resultat ou nil, raison.
function PlateUp.TryCombine(tRecv, tOther)
    if not tRecv or not tOther then return nil end
    local defR = Items[tRecv.id]
    if not defR or not defR.add then return nil end
    local rule = defR.add[tOther.id]
    if not rule then return nil end
    if tOther.plated then return nil end
    if rule.plated and not tRecv.plated then return nil, "Dressez d'abord ce plat sur une assiette" end
    if not rule.plated and not rule.any and tRecv.plated then return nil end

    local extras = table.Copy(tRecv.extras or {})
    if rule.extra then
        if PlateUp.HasExtra(tRecv, rule.extra) then return nil, "Déjà ajouté" end
        if #extras >= (rule.max or 3) then return nil, "Plus de place pour une garniture" end
        table.insert(extras, rule.extra)
    end
    for _, e in ipairs(tOther.extras or {}) do
        if not table.HasValue(extras, e) then table.insert(extras, e) end
    end
    table.sort(extras)

    local sResult = rule.result or tRecv.id
    return {
        id = sResult,
        extras = extras,
        portions = (sResult == tRecv.id) and tRecv.portions or nil,
        plated = tRecv.plated or false,
    }
end

-- Combine dans les deux sens. Retourne resultat, bRecvIsA, raison
function PlateUp.Combine(a, b)
    local res, reason = PlateUp.TryCombine(a, b)
    if res then return res, true end
    local res2, reason2 = PlateUp.TryCombine(b, a)
    if res2 then return res2, false end
    return nil, nil, reason or reason2
end

-- Pose de la nourriture sur une assiette propre -> plat dresse
function PlateUp.TryPlate(tPlate, tFood)
    if not tPlate or not tFood then return nil end
    local defP = Items[tPlate.id]
    if not defP or not defP.isPlate then return nil end
    local defF = Items[tFood.id]
    if not defF or tFood.plated then return nil end
    if not (defF.plateable or defF.plate) then return nil end
    return { id = defF.plate or tFood.id, extras = table.Copy(tFood.extras or {}), portions = nil, plated = true }
end

-- Objet rendu quand on vide un contenant (casserole, wok, poêle)
function PlateUp.ContainerOf(tItem)
    local def = tItem and Items[tItem.id]
    if def and def.container then return PlateUp.NewItem(def.container) end
    return nil
end

function PlateUp.CanCookOn(tItem, sKind)
    local def = tItem and Items[tItem.id]
    if not def or not def.cook then return false end
    -- un plat déjà dressé sur une assiette ne se (re)cuit jamais : l'assiette serait perdue
    if tItem.plated then return false end
    return def.cook.on == "any" or def.cook.on == sKind
end

-- ===========================================================================
--  Resolution des interactions (clic gauche des mains ; la touche E ne sert pas)
--  Retourne { type, label, ok } ; ok == false => juste un message d'aide.
-- ===========================================================================
local Resolve = {}
PlateUp.ResolveTable = Resolve
local N = PlateUp.ItemName

local function resolveSlot(ply, ent, hand, sKind)
    local slot = PlateUp.GetEntItem(ent)

    if not hand then
        if slot then return { type = "take", label = "Prendre : " .. N(slot) } end
        return nil
    end

    if not slot then
        if sKind ~= "counter" and not PlateUp.CanCookOn(hand, sKind) then
            local d = Items[hand.id]
            if hand.plated then return { ok = false, label = "Un plat dressé sur une assiette ne va pas " .. (sKind == "oven" and "au four" or "sur la plaque") } end
            if d and d.cook then return { ok = false, label = "Ça se cuit " .. (d.cook.on == "oven" and "au four" or "sur la plaque") } end
            return { ok = false, label = "Ça ne se cuit pas" }
        end
        return { type = "place", label = "Poser : " .. N(hand) }
    end

    -- sur une plaque / un four, pas de combinaison ni de dressage avec une assiette :
    -- le résultat serait cuit et l'assiette perdue
    if sKind ~= "counter" and (hand.plated or (Items[hand.id] and Items[hand.id].isPlate)) then
        return { ok = false, label = "Faites ça sur un plan de travail, pas " .. (sKind == "oven" and "dans le four" or "sur la plaque") }
    end

    local res, bRecvSlot, reason = PlateUp.Combine(slot, hand)
    if res then
        return { type = "combine", label = "Ajouter " .. N(hand, true) .. " -> " .. N(res), result = res, recvSlot = bRecvSlot }
    end

    local plated = PlateUp.TryPlate(hand, slot)
    if plated then return { type = "plate", label = "Dresser : " .. N(plated), result = plated, plateInHand = true } end
    plated = PlateUp.TryPlate(slot, hand)
    if plated then return { type = "plate", label = "Dresser : " .. N(plated), result = plated, plateInHand = false } end

    local ds = Items[slot.id]
    local dh = Items[hand.id]
    if ds and ds.portion and ds.portion.needsPlate and dh and dh.isPlate then
        return { ok = false, label = "Clic droit maintenu pour servir une portion" }
    end
    return { ok = false, label = reason or "Impossible de combiner ces deux objets" }
end

Resolve.counter = function(ply, ent, hand) return resolveSlot(ply, ent, hand, "counter") end
Resolve.hob     = function(ply, ent, hand) return resolveSlot(ply, ent, hand, "hob") end
Resolve.oven    = function(ply, ent, hand) return resolveSlot(ply, ent, hand, "oven") end

Resolve.provider = function(ply, ent, hand)
    local sIng = ent:GetIngredient()
    if not sIng or not Items[sIng] then return { ok = false, label = "Caisse vide aujourd'hui" } end
    if not hand then return { type = "provider_take", label = "Prendre : " .. Items[sIng].name, ingredient = sIng } end
    if hand.id == sIng and not hand.plated then return { type = "provider_return", label = "Remettre : " .. N(hand) } end
    return { ok = false, label = "Mains pleines" }
end

Resolve.sink = function(ply, ent, hand)
    local iDirty = ent:GetDirty()
    local iClean = ent:GetClean()
    if hand then
        local d = Items[hand.id]
        if d.isDirtyPlate then return { type = "sink_deposit", label = "Déposer les assiettes sales (" .. (hand.portions or 1) .. ")" } end
        if d.fill then return { type = "sink_fill", label = "Remplir d'eau" } end
        if d.isPlate then return { ok = false, label = "Cette assiette est déjà propre" } end
        return { ok = false, label = "Seules les assiettes sales vont dans l'évier" }
    end
    if iClean > 0 then return { type = "sink_takeclean", label = "Prendre une assiette propre (" .. iClean .. ")" } end
    if iDirty > 0 then return { ok = false, label = "Clic droit maintenu pour laver (" .. iDirty .. ")" } end
    return nil
end

Resolve.platestack = function(ply, ent, hand)
    local iCount = ent:GetCount()
    if hand then
        local d = Items[hand.id]
        if d.isPlate then
            if iCount >= C.PlateStackMax then return { ok = false, label = "Pile pleine" } end
            return { type = "stack_put", label = "Ranger l'assiette" }
        end
        if d.isDirtyPlate then return { ok = false, label = "Les assiettes sales vont à l'évier" } end
        -- plat tenu en main : on prend une assiette de la pile et on dresse directement
        local plated = PlateUp.TryPlate(PlateUp.NewItem("plate"), hand)
        if plated then
            if iCount <= 0 then return { ok = false, label = "Plus d'assiettes : lavez-en à l'évier" } end
            if d.container then return { ok = false, label = "Posez d'abord " .. d.name:lower() .. " sur un plan de travail, puis dressez avec une assiette" } end
            return { type = "stack_plate", label = "Dresser : " .. N(plated), result = plated }
        end
        if d.portion and d.portion.needsPlate then return { ok = false, label = "Posez-le sur un plan de travail et servez une portion avec une assiette" } end
        return { ok = false, label = "Seules les assiettes propres vont ici" }
    end
    if iCount > 0 then return { type = "stack_take", label = "Prendre une assiette (" .. iCount .. ")" } end
    return { ok = false, label = "Plus d'assiettes : lavez-en à l'évier" }
end

Resolve.bin = function(ply, ent, hand)
    if not hand then return nil end
    local d = Items[hand.id]
    if d.isPlate or d.isDirtyPlate then return { ok = false, label = "On ne jette pas les assiettes" } end
    local sBack = hand.plated and "l'assiette sale" or (d.container and Items[d.container].name:lower() or nil)
    return { type = "bin", label = "Jeter : " .. N(hand) .. (sBack and (" (garde " .. sBack .. ")") or "") }
end

Resolve.table = function(ply, ent, hand)
    local iState = ent:GetTState()
    local iDirty = ent:GetDirty()
    if iState == 2 then return { type = "table_order", label = "Prendre la commande" } end
    if hand then
        if hand.plated then
            if iState == 3 then return { type = "table_serve", label = "Servir : " .. N(hand) } end
            if iState == 1 then return { ok = false, label = "Les clients réfléchissent encore..." } end
            return { ok = false, label = "Personne n'attend de plat à cette table" }
        end
        local d = Items[hand.id]
        if d.isDirtyPlate and iDirty > 0 then return { type = "table_collect", label = "Ramasser les assiettes sales (" .. iDirty .. ")" } end
        return { ok = false, label = "Il faut un plat dressé sur une assiette" }
    end
    if iDirty > 0 then return { type = "table_collect", label = "Ramasser les assiettes sales (" .. iDirty .. ")" } end
    return nil
end

Resolve.customer = function(ply, ent, hand)
    local tbl = ent:GetTableEnt()
    if IsValid(tbl) then return Resolve.table(ply, tbl, hand) end
    return nil
end

Resolve.board = function(ply, ent, hand)
    return { type = "board", label = "Consulter le livre de recettes" }
end

function PlateUp.ResolveUse(ply, ent, hand)
    if not IsValid(ent) or not ent.PlatupKind then return nil end
    -- appareil en feu : la seule action possible est de l'éteindre (à coups de clic gauche)
    if ent.GetFire and ent:GetFire() then
        local n = ent:GetFireHits()
        return { type = "extinguish", label = "Éteindre le feu ! (" .. n .. " coup" .. (n > 1 and "s" or "") .. ")" }
    end
    local fn = Resolve[ent.PlatupKind]
    if not fn then return nil end
    return fn(ply, ent, hand)
end

-- ===========================================================================
--  Resolution de l'action maintenue (clic droit) : decouper, petrir, laver...
-- ===========================================================================
function PlateUp.ResolveAct(ply, ent, hand)
    if not IsValid(ent) or not ent.PlatupKind then return nil end
    if ent.GetFire and ent:GetFire() then return { ok = false, label = "Éteignez d'abord le feu (clic gauche)" } end
    local sKind = ent.PlatupKind

    if sKind == "sink" then
        local iDirty = ent:GetDirty()
        if iDirty <= 0 then return nil end
        if hand then
            local dh = Items[hand.id]
            if dh and dh.isPlate then return { ok = false, label = "Rangez d'abord l'assiette propre sur la pile" } end
            return { ok = false, label = "Mains libres nécessaires pour laver" }
        end
        return { type = "wash", label = "Laver une assiette (" .. iDirty .. " sale" .. (iDirty > 1 and "s" or "") .. ")", time = C.WashTime }
    end

    if sKind ~= "counter" then return nil end
    local slot = PlateUp.GetEntItem(ent)
    if not slot then return nil end
    local d = Items[slot.id]
    if not d then return nil end

    if d.portion then
        local iLeft = slot.portions or d.portion.count
        if d.portion.needsPlate then
            if hand and Items[hand.id].isPlate then
                return { type = "portion", label = "Servir une portion (" .. iLeft .. " restante" .. (iLeft > 1 and "s" or "") .. ")", time = d.portion.time }
            end
            if not hand then return { ok = false, label = "Prenez une assiette pour servir une portion" } end
        else
            if not hand then
                return { type = "portion", label = "Couper une portion (" .. iLeft .. " restante" .. (iLeft > 1 and "s" or "") .. ")", time = d.portion.time }
            end
        end
    end

    if d.act then
        if hand then return { ok = false, label = "Mains libres nécessaires : " .. d.act.verb:lower() } end
        return { type = "act", label = d.act.verb .. " (" .. string.format("%.1f", d.act.time / PlateUp.ActSpeed(ply)) .. " s)", time = d.act.time }
    end

    return nil
end
]=])
A("addons/sunseteasy_platup/lua/","sunseteasy_platup/sh_items.lua",[=[
--[[
    Sunset EasyRP - PlateUp
    Registre des objets (ingrédients, étapes intermédiaires, plats) et de
    leurs transformations. Tout le gameplay est piloté par ces données.

    Champs d'un objet :
      name        nom affiché
      vis         liste de parties 3D { mdl = nom du modèle, col = Color|nil (nil = couleurs
                  cuites dans le modèle), scale, z, after = true (dessiné APRÈS les garnitures,
                  ex. pain du dessus d'un burger) }
      visAlt      { [variante] = vis } : apparence alternative si la variante est présente (toast)
      variantBase nom de base des modèles de variantes cuits "<base>__<extra1>_<extra2>" (défaut :
                  modèle de la 1re partie). Si le fichier existe il remplace vis + garnitures.
      extraMode   "scatter" (garnitures éparpillées sur le dessus, défaut) | "stack" (empilées)
      extraZ      hauteur où poser les garnitures (défaut : sommet du modèle)
      provider    true = peut être fourni par une caisse d'ingrédients (pname = nom de la caisse)
      act         { verb, time, result }              clic droit maintenu sur un plan de travail
      cook        { on = "hob"|"oven"|"any", time, result }   ("burnt" = brûlé)
      add         { [id de l'autre objet] = { result, extra, plated, any, max } }
                  combinaison quand on pose un objet sur un autre. result nil = même objet.
                  extra = ajoute une variante. plated = uniquement sur un plat dressé,
                  any = dressé ou non (défaut : non dressé). max = nb max de variantes (défaut 3).
      plateable   true = peut être posé sur une assiette (devient "dressé"), ou
      plate       id du plat obtenu une fois dressé (défaut : même id)
      portion     { result, count, time, needsPlate, leaves }
      container   id du contenant rendu quand on dresse / jette (casserole, wok, poêle)
      fill        id obtenu en remplissant à l'évier (casserole -> casserole d'eau)
      isPlate / isDirtyPlate
]]--

PlateUp = PlateUp or {}
PlateUp.Items = {}
local Items = PlateUp.Items

local function def(id, t)
    t.id = id
    Items[id] = t
    return t
end

local function P(mdl, col, scale, z, after)
    return { mdl = mdl, col = col, scale = scale or 1, z = z or 0, after = after or nil }
end

-- Couleurs utilisées pour les parties "blanches" colorées en Lua (bol + contenu)
local WHITE  = Color(245, 245, 245)
local RED    = Color(225, 60, 50)

-- Noms des variantes (garnitures) affichés dans les commandes
PlateUp.ExtraNames = {
    tomato = "Tomate", mushroom = "Champignon", onion = "Oignon", olives = "Olives",
    cheese = "Fromage", lettuce = "Laitue", pickles = "Cornichons", toast = "Toast",
    seaweed = "Algue", cranberry = "Canneberge", ketchup = "Ketchup", mustard = "Moutarde",
    pepper = "Poivron", beans = "Haricots", egg = "Oeuf", carrot = "Carotte",
    broccoli = "Brocoli", meat = "Viande", fries = "Frites",
    salad = "Salade", rice = "Riz", ham = "Jambon de dinde",
}

-- Accompagnements ("sides") : posés À CÔTÉ du plat sur l'assiette (pas dessus).
-- UN SEUL par commande (MaxSides) : « hot-dog + frites », jamais « + frites + salade ».
-- Le générateur de modèles applique la même règle (MAX_SIDES).
PlateUp.SideExtras = { fries = true, toast = true, broccoli = true, carrot = true, salad = true, rice = true }
PlateUp.MaxSides = 1

-- Modèle de garniture posé sur le plat (repli si la variante cuite n'existe pas)
PlateUp.ExtraModels = {
    tomato = "top_tomato", mushroom = "top_mushroom", onion = "top_onion", olives = "top_olives",
    cheese = "top_cheese", lettuce = "top_lettuce", pickles = "top_pickles", seaweed = "top_seaweed",
    cranberry = "top_cranberry", ketchup = "top_ketchup", mustard = "top_mustard", pepper = "top_pepper",
    beans = "top_beans", egg = "top_egg", carrot = "top_carrot", broccoli = "top_broccoli", meat = "top_meat",
    fries = "top_fries", toast = "top_toast", salad = "top_salad", rice = "top_rice", ham = "top_ham",
}

-- Couleur de repli d'une variante (petit cube si le modèle manque)
PlateUp.ExtraColors = {
    tomato = RED, mushroom = Color(200, 180, 150), onion = Color(190, 120, 200), olives = Color(60, 80, 50),
    cheese = Color(250, 210, 70), lettuce = Color(110, 190, 70), pickles = Color(60, 140, 60), toast = Color(200, 140, 80),
    seaweed = Color(60, 140, 60), cranberry = Color(170, 30, 60), ketchup = RED, mustard = Color(250, 210, 70),
    pepper = Color(60, 160, 60), beans = Color(200, 120, 80), egg = WHITE, carrot = Color(245, 140, 40),
    broccoli = Color(60, 140, 60), meat = Color(210, 70, 80), fries = Color(240, 190, 90),
    salad = Color(110, 190, 70), rice = Color(250, 245, 220), ham = Color(245, 205, 200),
}

-- ===========================================================================
--  Commun
-- ===========================================================================
def("plate",       { name = "Assiette",      vis = { P("plate") }, isPlate = true })
def("plate_dirty", { name = "Assiette sale", vis = { P("plate_dirty") }, isDirtyPlate = true })
def("burnt",       { name = "Brûlé",         vis = { P("burnt") } })

def("pot",       { name = "Casserole",       vis = { P("pot") }, provider = true, fill = "pot_water", pname = "Casseroles" })
def("pot_water", { name = "Casserole d'eau", vis = { P("pot_water") }, container = "pot",
    add = { spaghetti_raw = { result = "pot_spaghetti_raw" }, rice = { result = "pot_rice_raw" } } })
def("wok", { name = "Wok",   vis = { P("wok") }, provider = true, pname = "Woks",
    add = { rice = { result = "wok_rice_raw" } } })
def("pan", { name = "Poêle", vis = { P("pan") }, provider = true, pname = "Poêles",
    add = { meat_chopped = { result = "pan_fajitas_raw" } } })

-- ===========================================================================
--  Légumes & bases communes
-- ===========================================================================
def("tomato",         { name = "Tomate",        vis = { P("tomato") }, provider = true, act = { verb = "Découper", time = 1.5, result = "tomato_chopped" } })
def("tomato_chopped", { name = "Tomate coupée", vis = { P("tomato_chopped") }, act = { verb = "Réduire en sauce", time = 1.5, result = "tomato_sauce" } })
def("tomato_sauce",   { name = "Sauce tomate",  vis = { P("bowl"), P("fill", RED, 0.9, 2.6) } })

def("mushroom",         { name = "Champignon",       vis = { P("mushroom") }, provider = true, pname = "Champignons", act = { verb = "Découper", time = 1.5, result = "mushroom_chopped" } })
def("mushroom_chopped", { name = "Champignon coupé", vis = { P("mushroom_chopped") } })

def("lettuce",         { name = "Laitue",        vis = { P("lettuce") }, provider = true, act = { verb = "Découper", time = 1.5, result = "lettuce_chopped" } })
def("lettuce_chopped", { name = "Laitue coupée", vis = { P("lettuce_chopped") }, plate = "salad" })

def("onion",         { name = "Oignon",       vis = { P("onion") }, provider = true, act = { verb = "Découper", time = 1.5, result = "onion_chopped" } })
def("onion_chopped", { name = "Oignon coupé", vis = { P("onion_chopped") } })

def("olives", { name = "Olives", vis = { P("olives") }, provider = true })

def("carrot",         { name = "Carotte",        vis = { P("carrot") }, provider = true, act = { verb = "Découper", time = 1.5, result = "carrot_chopped" } })
def("carrot_chopped", { name = "Carotte coupée", vis = { P("carrot_chopped") }, cook = { on = "hob", time = 4, result = "carrot_cooked" } })
def("carrot_cooked",  { name = "Carottes sautées", vis = { P("carrot_cooked") }, cook = { on = "hob", time = 8, result = "burnt" } })

def("broccoli",         { name = "Brocoli",       vis = { P("broccoli") }, provider = true, act = { verb = "Découper", time = 1.5, result = "broccoli_chopped" } })
def("broccoli_chopped", { name = "Brocoli coupé", vis = { P("broccoli_chopped") }, cook = { on = "hob", time = 4, result = "broccoli_cooked" } })
def("broccoli_cooked",  { name = "Brocoli vapeur", vis = { P("broccoli_cooked") }, cook = { on = "hob", time = 8, result = "burnt" } })

def("pepper",         { name = "Poivron",       vis = { P("pepper") }, provider = true, pname = "Poivrons", act = { verb = "Découper", time = 1.5, result = "pepper_chopped" } })
def("pepper_chopped", { name = "Poivron coupé", vis = { P("pepper_chopped") } })

def("cheese",         { name = "Fromage",      vis = { P("cheese") }, provider = true, act = { verb = "Râper", time = 1.5, result = "cheese_chopped" } })
def("cheese_chopped", { name = "Fromage râpé", vis = { P("cheese_chopped") } })

def("flour", { name = "Farine", vis = { P("flour") }, provider = true, act = { verb = "Pétrir", time = 2, result = "dough" } })
def("dough", { name = "Pâte",   vis = { P("dough") },
    act  = { verb = "Façonner un fond de tarte", time = 3, result = "pie_crust" },
    cook = { on = "oven", time = 24, result = "bread" },
    add  = {
        oil            = { result = "pizza_base" },
        meat_chopped   = { result = "dumplings_m" },
        carrot_chopped = { result = "dumplings_c" },
    } })
def("oil",   { name = "Huile", vis = { P("oil") }, provider = true })
def("sugar", { name = "Sucre", vis = { P("sugar") }, provider = true })

def("egg",         { name = "Oeuf",         vis = { P("egg") }, provider = true, pname = "Oeufs", act = { verb = "Casser", time = 0.5, result = "egg_cracked" } })
def("egg_cracked", { name = "Oeuf cassé",   vis = { P("egg_cracked") }, cook = { on = "hob", time = 4, result = "egg_fried" } })
def("egg_fried",   { name = "Oeuf au plat", vis = { P("egg_fried") }, cook = { on = "hob", time = 10, result = "burnt" } })

-- ===========================================================================
--  Viandes
-- ===========================================================================
def("meat", { name = "Viande crue", vis = { P("meat") }, provider = true, pname = "Viande",
    act  = { verb = "Découper", time = 2, result = "meat_chopped" },
    cook = { on = "hob", time = 6, result = "steak_rare" } })
def("meat_chopped", { name = "Viande coupée", vis = { P("meat_chopped") } })

-- Pommes de terre -> bâtonnets -> frites (accompagnement du steak et de la dinde)
def("potato",    { name = "Pomme de terre", vis = { P("potato") }, provider = true, pname = "Pommes de terre", act = { verb = "Découper en bâtonnets", time = 2, result = "fries_raw" } })
def("fries_raw", { name = "Bâtonnets de pomme de terre", vis = { P("fries_raw") }, cook = { on = "hob", time = 6, result = "fries" } })
def("fries",     { name = "Frites", vis = { P("fries") }, cook = { on = "hob", time = 8, result = "burnt" } })

-- Accompagnements : objet à poser sur le plat DRESSÉ -> variante. sideAdds(liste, max) en
-- fabrique les règles ; withSides(règles, liste, max) les fusionne avec celles d'un plat.
local tSideItems = {
    fries = "fries", broccoli = "broccoli_cooked", carrot = "carrot_cooked",
    salad = "lettuce_chopped", rice = "rice_side", toast = "toast",
}
local function sideAdds(tExtras, iMax)
    local t = {}
    for _, e in ipairs(tExtras) do t[tSideItems[e]] = { extra = e, plated = true, max = iMax or 2 } end
    return t
end
local function withSides(tAdd, tExtras, iMax)
    local t = table.Copy(tAdd or {})
    for k, v in pairs(sideAdds(tExtras, iMax)) do t[k] = v end
    return t
end

local tSteakAdds = withSides({
    tomato_chopped   = { extra = "tomato",   plated = true, max = 2 },
    mushroom_chopped = { extra = "mushroom", plated = true, max = 2 },
}, { "fries", "broccoli", "salad" }, 2)
def("steak_rare",     { name = "Steak saignant",  vis = { P("steak_rare") },     plateable = true, add = tSteakAdds, cook = { on = "hob", time = 3, result = "steak_medium" } })
def("steak_medium",   { name = "Steak à point",   vis = { P("steak_medium") },   plateable = true, add = tSteakAdds, cook = { on = "hob", time = 3, result = "steak_welldone" } })
def("steak_welldone", { name = "Steak bien cuit", vis = { P("steak_welldone") }, plateable = true, add = tSteakAdds, cook = { on = "hob", time = 12, result = "burnt" } })

def("patty",        { name = "Steak haché",      vis = { P("patty") }, provider = true, pname = "Steaks hachés", cook = { on = "hob", time = 5, result = "patty_cooked" } })
def("patty_cooked", { name = "Steak haché cuit", vis = { P("patty_cooked") }, cook = { on = "hob", time = 6, result = "burnt" },
    add = { bun = { result = "burger" } } })

def("mince",        { name = "Viande hachée",       vis = { P("mince") }, provider = true, pname = "Viande hachée", cook = { on = "hob", time = 4, result = "mince_cooked" } })
def("mince_cooked", { name = "Viande hachée cuite", vis = { P("mince_cooked") }, cook = { on = "hob", time = 6, result = "burnt" },
    add = {
        tomato_sauce = { result = "bolognese" },
        tortilla     = { result = "taco" },
    } })
def("bolognese", { name = "Sauce bolognaise", vis = { P("bolognese") } })

def("ham", { name = "Jambon", vis = { P("ham") }, provider = true })
def("turkey_ham",       { name = "Jambon de dinde",         vis = { P("turkey_ham") }, provider = true, act = { verb = "Découper en dés", time = 1.5, result = "turkey_ham_diced" } })
def("turkey_ham_diced", { name = "Dés de jambon de dinde", vis = { P("turkey_ham_diced") } })

def("hotdog_raw",    { name = "Saucisse crue",  vis = { P("hotdog_raw") }, provider = true, pname = "Saucisses", cook = { on = "hob", time = 4, result = "hotdog_cooked" } })
def("hotdog_cooked", { name = "Saucisse cuite", vis = { P("hotdog_cooked") }, cook = { on = "hob", time = 5, result = "burnt" },
    add = { hotdog_bun = { result = "hotdog" } } })
def("hotdog_bun", { name = "Pain hot-dog", vis = { P("hotdog_bun") }, provider = true, pname = "Pains hot-dog",
    add = { hotdog_cooked = { result = "hotdog" } } })
def("hotdog", { name = "Hot-dog", vis = { P("hotdog") }, plateable = true, extraZ = 3.5,
    add = withSides({
        ketchup = { extra = "ketchup", any = true, max = 2 },
        mustard = { extra = "mustard", any = true, max = 2 },
    }, { "fries", "salad", "broccoli" }, 2) })
def("ketchup", { name = "Ketchup",  vis = { P("ketchup") }, provider = true })
def("mustard", { name = "Moutarde", vis = { P("mustard") }, provider = true })

def("turkey",        { name = "Dinde crue",  vis = { P("turkey") }, provider = true, pname = "Dinde", cook = { on = "oven", time = 24, result = "turkey_cooked" } })
def("turkey_cooked", { name = "Dinde rôtie", vis = { P("turkey_cooked") }, cook = { on = "oven", time = 12, result = "burnt" },
    portion = { result = "turkey_slice", count = 4, time = 1.2, needsPlate = true } })
def("turkey_slice", { name = "Tranche de dinde", vis = { P("turkey_slice") }, plateable = true,
    add = {
        cranberry_sauce = { extra = "cranberry", plated = true, max = 2 },
        fries           = { extra = "fries",     plated = true, max = 2 },
        toast           = { extra = "toast",     plated = true, max = 2 },
    } })
def("cranberry",         { name = "Canneberges",          vis = { P("cranberry") }, provider = true, act = { verb = "Écraser", time = 1.5, result = "cranberry_chopped" } })
def("cranberry_chopped", { name = "Canneberges écrasées", vis = { P("cranberry_chopped") }, add = { sugar = { result = "cranberry_sauce" } } })
def("cranberry_sauce",   { name = "Sauce canneberge",     vis = { P("cranberry_sauce") } })

-- ===========================================================================
--  Poissons
-- ===========================================================================
def("fish_blue",        { name = "Poisson bleu",      vis = { P("fish_blue") }, provider = true, cook = { on = "hob", time = 8, result = "fish_blue_cooked" } })
local tFishSides = { "fries", "broccoli", "carrot", "salad" }
def("fish_blue_cooked", { name = "Poisson bleu cuit", vis = { P("fish_blue_cooked") }, plateable = true, add = sideAdds(tFishSides, 2), cook = { on = "hob", time = 14, result = "burnt" } })
def("fish_pink",        { name = "Poisson rose",      vis = { P("fish_pink") }, provider = true, cook = { on = "hob", time = 5, result = "fish_pink_cooked" } })
def("fish_pink_cooked", { name = "Poisson rose cuit", vis = { P("fish_pink_cooked") }, plateable = true, add = sideAdds(tFishSides, 2), cook = { on = "hob", time = 6, result = "burnt" } })
def("fish_fillet_raw",     { name = "Filet de poisson cru", vis = { P("fish_fillet_raw") }, provider = true, pname = "Filets de poisson", act = { verb = "Parer", time = 2.5, result = "fish_fillet_chopped" } })
def("fish_fillet_chopped", { name = "Filet paré",           vis = { P("fish_fillet_chopped") }, cook = { on = "hob", time = 4, result = "fish_fillet" } })
def("fish_fillet",         { name = "Filet de poisson",     vis = { P("fish_fillet") }, plateable = true, add = sideAdds(tFishSides, 2), cook = { on = "hob", time = 5, result = "burnt" } })

-- ===========================================================================
--  Salade / Pizza / Burger / Sandwich / Tacos
-- ===========================================================================
def("salad", { name = "Salade", vis = { P("salad") }, plateable = true,
    add = {
        tomato_chopped   = { extra = "tomato",   plated = true, max = 2 },
        onion_chopped    = { extra = "onion",    plated = true, max = 2 },
        olives           = { extra = "olives",   plated = true, max = 2 },
        turkey_ham_diced = { extra = "ham",      plated = true, max = 2 },
        mushroom_chopped = { extra = "mushroom", plated = true, max = 2 },
    } })

def("pizza_base",   { name = "Pâte à pizza",  vis = { P("pizza_base") }, add = { tomato_sauce = { result = "pizza_sauced" } } })
def("pizza_sauced", { name = "Pizza (sauce)", vis = { P("pizza_sauced") }, add = { cheese_chopped = { result = "pizza_raw" } } })
def("pizza_raw", { name = "Pizza crue", vis = { P("pizza_raw") }, extraZ = 2.3, extraSpread = 2.4,
    add = {
        onion_chopped    = { extra = "onion",    max = 1 },
        mushroom_chopped = { extra = "mushroom", max = 1 },
    },
    cook = { on = "oven", time = 12, result = "pizza_cooked" } })
def("pizza_cooked", { name = "Pizza cuite", vis = { P("pizza_cooked") }, extraZ = 2.1, extraSpread = 2.4, cook = { on = "oven", time = 12, result = "burnt" },
    portion = { result = "pizza", count = 4, time = 1, needsPlate = true } })
def("pizza", { name = "Part de pizza", vis = { P("pizza") }, plateable = true, extraZ = 2.1 })

def("bun", { name = "Pain burger", vis = { P("bun") }, provider = true, pname = "Pains burger",
    add = { patty_cooked = { result = "burger" } } })
def("burger", { name = "Burger", vis = { P("bun_bottom"), P("patty_cooked", nil, 1, 1.75), P("bun_top", nil, 1, 3.25, true) },
    variantBase = "burger", plateable = true, extraMode = "stack", extraZ = 3.25,
    add = withSides({
        onion_chopped  = { extra = "onion",  any = true },
        tomato_chopped = { extra = "tomato", any = true },
        cheese_chopped = { extra = "cheese", any = true },
    }, { "fries", "salad" }, 3) })

def("bread", { name = "Pain (miche)", vis = { P("bread") }, portion = { result = "bread_slice", count = 10, time = 0.8, needsPlate = false } })
def("bread_slice", { name = "Tranche de pain", vis = { P("bread_slice") }, cook = { on = "any", time = 4, result = "toast" },
    add = { ham = { result = "sandwich" } } })
def("toast", { name = "Toast", vis = { P("toast") }, plateable = true, cook = { on = "any", time = 4, result = "burnt" },
    add = {
        ham              = { result = "sandwich", extra = "toast" },
        beans_cooked     = { extra = "beans",    plated = true },
        egg_fried        = { extra = "egg",      plated = true },
        tomato_chopped   = { extra = "tomato",   plated = true },
        mushroom_chopped = { extra = "mushroom", plated = true },
    } })
def("sandwich", { name = "Sandwich", vis = { P("sandwich"), P("slice_top", nil, 1, 1.95, true) },
    visAlt = { toast = { P("sandwich_toast"), P("slice_top_toast", nil, 1, 1.95, true) } },
    variantBase = "sandwich", plateable = true, extraMode = "stack", extraZ = 1.95,
    add = {
        lettuce_chopped = { extra = "lettuce", any = true },
        tomato_chopped  = { extra = "tomato",  any = true },
        cheese_chopped  = { extra = "cheese",  any = true },
        pickles         = { extra = "pickles", any = true },
    } })
def("pickles", { name = "Cornichons", vis = { P("bowl"), P("top_pickles", nil, 1.2, 2.4) }, provider = true })

def("tortilla", { name = "Tortilla", vis = { P("tortilla") }, provider = true, pname = "Tortillas",
    add = { mince_cooked = { result = "taco" } } })
def("taco", { name = "Taco", vis = { P("taco") }, plateable = true, extraZ = 3.2, extraSpread = 1.0,
    add = withSides({
        cheese_chopped  = { extra = "cheese",  any = true, max = 2 },
        lettuce_chopped = { extra = "lettuce", any = true, max = 2 },
        onion_chopped   = { extra = "onion",   any = true, max = 2 },
        tomato_chopped  = { extra = "tomato",  any = true, max = 2 },
    }, { "fries" }, 2) })

-- ===========================================================================
--  Raviolis
-- ===========================================================================
def("dumplings_m", { name = "Raviolis (viande)",  vis = { P("dumplings_m") }, add = { carrot_chopped = { result = "dumplings_unwrapped" } } })
def("dumplings_c", { name = "Raviolis (carotte)", vis = { P("dumplings_c") }, add = { meat_chopped = { result = "dumplings_unwrapped" } } })
def("dumplings_unwrapped", { name = "Raviolis à plier", vis = { P("dumplings_unwrapped") }, act = { verb = "Plier", time = 1.5, result = "dumplings_raw" } })
def("dumplings_raw",    { name = "Raviolis crus",  vis = { P("dumplings_raw") }, cook = { on = "hob", time = 4, result = "dumplings_cooked" } })
def("dumplings_cooked", { name = "Raviolis cuits", vis = { P("dumplings_cooked") }, plate = "dumplings", cook = { on = "hob", time = 8, result = "burnt" } })
def("dumplings", { name = "Raviolis", vis = { P("dumplings") }, plateable = true,
    add = withSides({ seaweed_cooked = { extra = "seaweed", plated = true, max = 2 } }, { "rice", "carrot", "broccoli" }, 2) })
def("seaweed",        { name = "Algue",       vis = { P("seaweed") }, provider = true, pname = "Algues", cook = { on = "hob", time = 3, result = "seaweed_cooked" } })
def("seaweed_cooked", { name = "Algue frite", vis = { P("seaweed_cooked") }, cook = { on = "hob", time = 5, result = "burnt" } })

-- ===========================================================================
--  Tourtes
-- ===========================================================================
-- Chaque tourte = fond de tarte + 3 garnitures COUPÉES. La première garniture posée
-- sur le fond choisit la tourte (viande / champignon / carotte ou brocoli = légumes),
-- les deux autres s'ajoutent dans n'importe quel ordre. Un objet (et un modèle
-- "pie_<sorte>_<codes triés>", cf. gen_models.py PIE_DEFS) par état intermédiaire.
def("pie_crust", { name = "Fond de tarte", vis = { P("pie_crust") }, add = {} })
local tPieCodes = { meat_chopped = "m", onion_chopped = "o", carrot_chopped = "c", mushroom_chopped = "h", cheese_chopped = "f", broccoli_chopped = "b" }
local function pieChain(sKind, sName, tFills, tFirst)
    local n = #tFills
    local function codes(t)
        local c = {}
        for _, f in ipairs(t) do c[#c + 1] = tPieCodes[f] end
        table.sort(c)
        return table.concat(c)
    end
    local function stateId(t) return (#t == n) and ("pie_" .. sKind .. "_raw") or ("pie_" .. sKind .. "_" .. codes(t)) end
    for mask = 1, (2 ^ n) - 2 do
        local t, bFirst = {}, false
        for i = 1, n do
            if bit.band(mask, 2 ^ (i - 1)) ~= 0 then
                t[#t + 1] = tFills[i]
                if tFirst[tFills[i]] then bFirst = true end
            end
        end
        if bFirst then
            local add = {}
            for _, f in ipairs(tFills) do
                if not table.HasValue(t, f) then
                    local t2 = table.Copy(t)
                    t2[#t2 + 1] = f
                    add[f] = { result = stateId(t2) }
                end
            end
            local id = stateId(t)
            def(id, { name = sName .. " (" .. #t .. "/" .. n .. ")", vis = { P(id) }, add = add })
        end
    end
    for f in pairs(tFirst) do Items.pie_crust.add[f] = { result = stateId({ f }) } end
end
pieChain("meat",     "Tourte à la viande",      { "meat_chopped", "onion_chopped", "carrot_chopped" },      { meat_chopped = true })
pieChain("mushroom", "Tourte aux champignons",  { "mushroom_chopped", "cheese_chopped", "onion_chopped" },  { mushroom_chopped = true })
pieChain("veg",      "Tourte aux légumes",      { "carrot_chopped", "broccoli_chopped", "onion_chopped" },  { carrot_chopped = true, broccoli_chopped = true })
def("pie_meat_raw",     { name = "Tourte à la viande (crue)",     vis = { P("pie_meat_raw") }, cook = { on = "oven", time = 8, result = "pie_meat" } })
def("pie_meat",         { name = "Tourte à la viande",            vis = { P("pie_meat") }, plateable = true, cook = { on = "oven", time = 20, result = "burnt" } })
def("pie_mushroom_raw", { name = "Tourte aux champignons (crue)", vis = { P("pie_mushroom_raw") }, cook = { on = "oven", time = 8, result = "pie_mushroom" } })
def("pie_mushroom",     { name = "Tourte aux champignons",        vis = { P("pie_mushroom") }, plateable = true, cook = { on = "oven", time = 20, result = "burnt" } })
def("pie_veg_raw", { name = "Tourte aux légumes (crue)",   vis = { P("pie_veg_raw") }, cook = { on = "oven", time = 8, result = "pie_veg" } })
def("pie_veg",     { name = "Tourte aux légumes",          vis = { P("pie_veg") }, plateable = true, cook = { on = "oven", time = 20, result = "burnt" } })

-- ===========================================================================
--  Spaghetti
-- ===========================================================================
def("spaghetti_raw",     { name = "Spaghetti crus",         vis = { P("spaghetti_raw") }, provider = true, pname = "Spaghetti" })
def("pot_spaghetti_raw", { name = "Casserole de spaghetti", vis = { P("pot_spaghetti_raw") }, container = "pot", cook = { on = "hob", time = 4, result = "pot_spaghetti" } })
def("pot_spaghetti",     { name = "Spaghetti cuits",        vis = { P("pot_spaghetti") }, container = "pot",
    portion = { result = "spaghetti_plain", count = 2, time = 1, needsPlate = true, leaves = "pot" } })
local tPastaSides = { "broccoli", "carrot" }
def("spaghetti_plain", { name = "Spaghetti nature", vis = { P("spaghetti_plain") }, plateable = true,
    add = withSides({
        tomato_sauce = { result = "spaghetti",      plated = true, max = 3 },
        bolognese    = { result = "spaghetti_bolo", plated = true, max = 3 },
    }, tPastaSides, 2) })
def("spaghetti",      { name = "Spaghetti à la tomate", vis = { P("spaghetti") }, plateable = true, add = sideAdds(tPastaSides, 2) })
def("spaghetti_bolo", { name = "Spaghetti bolognaise",  vis = { P("spaghetti_bolo") }, plateable = true, add = sideAdds(tPastaSides, 2) })

-- ===========================================================================
--  Fajitas
-- ===========================================================================
local tFajitaAdds = {
    pepper_chopped = { result = "pan_fajitas_raw", extra = "pepper", max = 2 },
    onion_chopped  = { result = "pan_fajitas_raw", extra = "onion",  max = 2 },
}
def("pan_fajitas_raw", { name = "Poêle de fajitas (à cuire)", vis = { P("pan_fajitas_raw") }, extraZ = 1.0, extraSpread = 2.4, container = "pan", cook = { on = "hob", time = 4, result = "pan_fajitas" } })
def("pan_fajitas",     { name = "Fajitas grésillantes",       vis = { P("pan_fajitas") }, extraZ = 1.0, extraSpread = 2.4, container = "pan", plate = "fajitas", add = tFajitaAdds, cook = { on = "hob", time = 10, result = "burnt" } })
def("fajitas", { name = "Fajitas", vis = { P("fajitas") }, plateable = true, extraZ = 0.9, extraSpread = 2.2,
    add = {
        cheese_chopped = { extra = "cheese", plated = true },
        tomato_chopped = { extra = "tomato", plated = true },
    } })

-- ===========================================================================
--  Petit-déjeuner
-- ===========================================================================
def("beans",        { name = "Haricots",       vis = { P("beans") }, provider = true, cook = { on = "hob", time = 8, result = "beans_cooked" } })
def("beans_cooked", { name = "Haricots cuits", vis = { P("beans_cooked") } })

-- ===========================================================================
--  Sauté (wok)
-- ===========================================================================
def("rice",         { name = "Riz",              vis = { P("rice") }, provider = true })
def("pot_rice_raw", { name = "Casserole de riz (à cuire)", vis = { P("pot_rice_raw") }, container = "pot", cook = { on = "hob", time = 5, result = "pot_rice" } })
def("pot_rice",     { name = "Riz cuit",                   vis = { P("pot_rice") }, container = "pot",
    portion = { result = "rice_side", count = 2, time = 1, needsPlate = false, leaves = "pot" } })
def("rice_side",    { name = "Bol de riz",                 vis = { P("rice_side") } })
def("wok_rice_raw", { name = "Wok de riz (cru)", vis = { P("wok_rice_raw") }, container = "wok", cook = { on = "hob", time = 3, result = "wok_rice" } })
local tWokAdds = {
    carrot_chopped   = { result = "wok_stirfry_raw", extra = "carrot",   max = 2 },
    broccoli_chopped = { result = "wok_stirfry_raw", extra = "broccoli", max = 2 },
    mushroom_chopped = { result = "wok_stirfry_raw", extra = "mushroom", max = 2 },
    meat_chopped     = { result = "wok_stirfry_raw", extra = "meat",     max = 2 },
}
def("wok_rice",        { name = "Wok de riz",      vis = { P("wok_rice") }, extraZ = 3.9, extraSpread = 2.2, container = "wok", add = tWokAdds, cook = { on = "hob", time = 10, result = "burnt" } })
def("wok_stirfry_raw", { name = "Sauté (à cuire)", vis = { P("wok_stirfry_raw") }, extraZ = 3.9, extraSpread = 2.2, container = "wok", cook = { on = "hob", time = 3, result = "wok_stirfry" } })
def("wok_stirfry",     { name = "Sauté",           vis = { P("wok_stirfry") }, extraZ = 3.9, extraSpread = 2.2, container = "wok", plate = "stirfry", add = tWokAdds, cook = { on = "hob", time = 10, result = "burnt" } })
def("stirfry", { name = "Sauté au wok", vis = { P("stirfry") }, plateable = true, extraZ = 1.6, extraSpread = 2.0 })

-- ===========================================================================
--  Vérification de cohérence (au chargement) : toutes les références existent
-- ===========================================================================
do
    local function check(sFrom, sId)
        if sId and not Items[sId] then
            print(("[PlateUp] ATTENTION : l'objet '%s' référence '%s' qui n'existe pas"):format(sFrom, sId))
        end
    end
    for id, t in pairs(Items) do
        if t.act then check(id, t.act.result) end
        if t.cook then check(id, t.cook.result) end
        if t.portion then check(id, t.portion.result) check(id, t.portion.leaves) end
        if t.plate then check(id, t.plate) end
        if t.container then check(id, t.container) end
        if t.fill then check(id, t.fill) end
        if t.add then
            for other, rule in pairs(t.add) do
                check(id, other)
                check(id, rule.result)
                if rule.extra and not PlateUp.ExtraNames[rule.extra] then
                    print(("[PlateUp] ATTENTION : variante '%s' sans nom (objet %s)"):format(rule.extra, id))
                end
            end
        end
    end
end
]=])
A("addons/sunseteasy_platup/lua/","sunseteasy_platup/sh_modelinfo.lua",[=[
-- GENERE PAR tools/gen_models.py : ne pas editer a la main.
-- h = hauteur (unites), r = demi-largeur max. Sert aux etiquettes et aux garnitures.
PlateUp = PlateUp or {}
PlateUp.ModelInfo = {
    ["beans"] = { h = 6.50, r = 2.50 },
    ["beans_cooked"] = { h = 4.50, r = 6.40 },
    ["bin"] = { h = 34.00, r = 12.00 },
    ["board"] = { h = 71.25, r = 21.25 },
    ["bolognese"] = { h = 4.50, r = 6.40 },
    ["bowl"] = { h = 4.50, r = 6.40 },
    ["bread"] = { h = 7.60, r = 6.00 },
    ["bread_p1"] = { h = 7.60, r = 6.00 },
    ["bread_p2"] = { h = 7.60, r = 6.00 },
    ["bread_p3"] = { h = 7.60, r = 6.00 },
    ["bread_p4"] = { h = 7.60, r = 6.00 },
    ["bread_p5"] = { h = 7.60, r = 6.00 },
    ["bread_p6"] = { h = 7.60, r = 6.00 },
    ["bread_p7"] = { h = 7.60, r = 6.00 },
    ["bread_p8"] = { h = 7.60, r = 6.00 },
    ["bread_p9"] = { h = 7.60, r = 6.00 },
    ["bread_slice"] = { h = 1.12, r = 3.10 },
    ["broccoli"] = { h = 5.70, r = 2.90 },
    ["broccoli_chopped"] = { h = 1.80, r = 2.76 },
    ["broccoli_cooked"] = { h = 5.40, r = 6.40 },
    ["bun"] = { h = 4.19, r = 4.70 },
    ["bun_bottom"] = { h = 1.75, r = 4.60 },
    ["bun_top"] = { h = 2.89, r = 4.70 },
    ["burger__cheese"] = { h = 6.59, r = 4.70 },
    ["burger__cheese_fries"] = { h = 6.59, r = 7.21 },
    ["burger__cheese_fries_onion"] = { h = 6.99, r = 7.21 },
    ["burger__cheese_fries_tomato"] = { h = 7.04, r = 7.21 },
    ["burger__cheese_onion"] = { h = 6.99, r = 4.70 },
    ["burger__cheese_onion_salad"] = { h = 6.99, r = 6.86 },
    ["burger__cheese_onion_tomato"] = { h = 7.44, r = 4.70 },
    ["burger__cheese_salad"] = { h = 6.59, r = 6.86 },
    ["burger__cheese_salad_tomato"] = { h = 7.04, r = 6.86 },
    ["burger__cheese_tomato"] = { h = 7.04, r = 4.70 },
    ["burger__fries"] = { h = 6.14, r = 7.21 },
    ["burger__fries_onion"] = { h = 6.54, r = 7.21 },
    ["burger__fries_onion_tomato"] = { h = 6.99, r = 7.21 },
    ["burger__fries_tomato"] = { h = 6.59, r = 7.21 },
    ["burger__onion"] = { h = 6.54, r = 4.70 },
    ["burger__onion_salad"] = { h = 6.54, r = 6.86 },
    ["burger__onion_salad_tomato"] = { h = 6.99, r = 6.86 },
    ["burger__onion_tomato"] = { h = 6.99, r = 4.70 },
    ["burger__salad"] = { h = 6.14, r = 6.86 },
    ["burger__salad_tomato"] = { h = 6.59, r = 6.86 },
    ["burger__tomato"] = { h = 6.59, r = 4.70 },
    ["burnt"] = { h = 1.54, r = 4.00 },
    ["carrot"] = { h = 2.54, r = 7.50 },
    ["carrot_chopped"] = { h = 0.70, r = 2.78 },
    ["carrot_cooked"] = { h = 4.50, r = 6.40 },
    ["cheese"] = { h = 3.30, r = 5.00 },
    ["cheese_chopped"] = { h = 1.85, r = 3.30 },
    ["counter"] = { h = 36.00, r = 20.00 },
    ["cranberry"] = { h = 1.70, r = 2.53 },
    ["cranberry_chopped"] = { h = 1.27, r = 2.80 },
    ["cranberry_sauce"] = { h = 4.50, r = 6.40 },
    ["crate"] = { h = 27.00, r = 18.30 },
    ["cube"] = { h = 5.00, r = 2.50 },
    ["disc"] = { h = 1.40, r = 7.00 },
    ["dough"] = { h = 4.60, r = 3.14 },
    ["dumplings"] = { h = 2.45, r = 3.90 },
    ["dumplings__broccoli"] = { h = 2.45, r = 6.68 },
    ["dumplings__broccoli_seaweed"] = { h = 2.60, r = 6.68 },
    ["dumplings__carrot"] = { h = 2.45, r = 6.77 },
    ["dumplings__carrot_seaweed"] = { h = 2.60, r = 6.77 },
    ["dumplings__rice"] = { h = 2.45, r = 6.52 },
    ["dumplings__rice_seaweed"] = { h = 2.60, r = 6.52 },
    ["dumplings__seaweed"] = { h = 2.60, r = 3.90 },
    ["dumplings_c"] = { h = 4.80, r = 3.04 },
    ["dumplings_cooked"] = { h = 2.45, r = 3.90 },
    ["dumplings_m"] = { h = 4.80, r = 3.04 },
    ["dumplings_raw"] = { h = 2.45, r = 3.90 },
    ["dumplings_unwrapped"] = { h = 4.83, r = 3.04 },
    ["egg"] = { h = 4.60, r = 1.80 },
    ["egg_cracked"] = { h = 1.30, r = 2.60 },
    ["egg_fried"] = { h = 1.40, r = 3.40 },
    ["fajitas"] = { h = 1.20, r = 5.60 },
    ["fajitas__cheese"] = { h = 1.67, r = 5.60 },
    ["fajitas__cheese_onion"] = { h = 1.67, r = 5.60 },
    ["fajitas__cheese_pepper"] = { h = 1.67, r = 5.60 },
    ["fajitas__cheese_tomato"] = { h = 1.67, r = 5.60 },
    ["fajitas__onion"] = { h = 1.20, r = 5.60 },
    ["fajitas__onion_pepper"] = { h = 1.20, r = 5.60 },
    ["fajitas__onion_tomato"] = { h = 1.59, r = 5.60 },
    ["fajitas__pepper"] = { h = 1.20, r = 5.60 },
    ["fajitas__pepper_tomato"] = { h = 1.59, r = 5.60 },
    ["fajitas__tomato"] = { h = 1.59, r = 5.60 },
    ["fill"] = { h = 0.60, r = 5.00 },
    ["fish_blue"] = { h = 5.10, r = 7.40 },
    ["fish_blue_cooked"] = { h = 5.10, r = 7.40 },
    ["fish_blue_cooked__broccoli"] = { h = 5.10, r = 7.40 },
    ["fish_blue_cooked__carrot"] = { h = 5.10, r = 7.40 },
    ["fish_blue_cooked__fries"] = { h = 5.10, r = 7.40 },
    ["fish_blue_cooked__salad"] = { h = 5.10, r = 7.40 },
    ["fish_fillet"] = { h = 1.27, r = 3.71 },
    ["fish_fillet__broccoli"] = { h = 1.80, r = 6.48 },
    ["fish_fillet__carrot"] = { h = 1.27, r = 5.88 },
    ["fish_fillet__fries"] = { h = 1.50, r = 6.41 },
    ["fish_fillet__salad"] = { h = 1.27, r = 6.24 },
    ["fish_fillet_chopped"] = { h = 1.20, r = 4.12 },
    ["fish_fillet_raw"] = { h = 1.27, r = 3.71 },
    ["fish_pink"] = { h = 5.10, r = 7.40 },
    ["fish_pink_cooked"] = { h = 5.10, r = 7.40 },
    ["fish_pink_cooked__broccoli"] = { h = 5.10, r = 7.40 },
    ["fish_pink_cooked__carrot"] = { h = 5.10, r = 7.40 },
    ["fish_pink_cooked__fries"] = { h = 5.10, r = 7.40 },
    ["fish_pink_cooked__salad"] = { h = 5.10, r = 7.40 },
    ["flour"] = { h = 8.80, r = 3.10 },
    ["fries"] = { h = 2.20, r = 3.88 },
    ["fries_raw"] = { h = 1.90, r = 3.88 },
    ["glove_act"] = { h = 2.81, r = 13.91 },
    ["glove_carry"] = { h = 2.81, r = 9.89 },
    ["glove_idle"] = { h = 2.81, r = 12.79 },
    ["glow"] = { h = 0.25, r = 13.00 },
    ["ham"] = { h = 1.11, r = 2.97 },
    ["hob"] = { h = 37.20, r = 21.20 },
    ["hotdog"] = { h = 3.90, r = 5.60 },
    ["hotdog__broccoli"] = { h = 3.90, r = 6.68 },
    ["hotdog__broccoli_ketchup"] = { h = 3.90, r = 6.68 },
    ["hotdog__broccoli_mustard"] = { h = 3.90, r = 6.68 },
    ["hotdog__fries"] = { h = 3.90, r = 6.51 },
    ["hotdog__fries_ketchup"] = { h = 3.90, r = 6.51 },
    ["hotdog__fries_mustard"] = { h = 3.90, r = 6.51 },
    ["hotdog__ketchup"] = { h = 3.90, r = 5.60 },
    ["hotdog__ketchup_mustard"] = { h = 3.90, r = 5.60 },
    ["hotdog__ketchup_salad"] = { h = 3.90, r = 6.44 },
    ["hotdog__mustard"] = { h = 3.90, r = 5.60 },
    ["hotdog__mustard_salad"] = { h = 3.90, r = 6.44 },
    ["hotdog__salad"] = { h = 3.90, r = 6.44 },
    ["hotdog_bun"] = { h = 3.10, r = 5.00 },
    ["hotdog_cooked"] = { h = 3.00, r = 5.50 },
    ["hotdog_raw"] = { h = 3.00, r = 5.50 },
    ["ketchup"] = { h = 9.30, r = 1.76 },
    ["lettuce"] = { h = 5.10, r = 3.14 },
    ["lettuce_chopped"] = { h = 1.40, r = 3.60 },
    ["meat"] = { h = 1.93, r = 3.45 },
    ["meat_chopped"] = { h = 1.40, r = 2.65 },
    ["mince"] = { h = 1.46, r = 3.40 },
    ["mince_cooked"] = { h = 1.46, r = 3.40 },
    ["mound"] = { h = 1.80, r = 4.20 },
    ["mushroom"] = { h = 4.60, r = 2.90 },
    ["mushroom_chopped"] = { h = 0.45, r = 3.57 },
    ["mustard"] = { h = 9.30, r = 1.76 },
    ["oil"] = { h = 8.80, r = 1.96 },
    ["olives"] = { h = 4.50, r = 6.40 },
    ["onion"] = { h = 5.90, r = 2.50 },
    ["onion_chopped"] = { h = 1.32, r = 3.07 },
    ["oven_v2"] = { h = 36.00, r = 23.00 },
    ["pan"] = { h = 2.00, r = 16.00 },
    ["pan_fajitas"] = { h = 2.00, r = 16.00 },
    ["pan_fajitas__onion"] = { h = 2.00, r = 16.00 },
    ["pan_fajitas__onion_pepper"] = { h = 2.00, r = 16.00 },
    ["pan_fajitas__pepper"] = { h = 2.00, r = 16.00 },
    ["pan_fajitas_raw"] = { h = 2.00, r = 16.00 },
    ["pan_fajitas_raw__onion"] = { h = 2.00, r = 16.00 },
    ["pan_fajitas_raw__onion_pepper"] = { h = 2.00, r = 16.00 },
    ["pan_fajitas_raw__pepper"] = { h = 2.00, r = 16.00 },
    ["patty"] = { h = 1.40, r = 4.00 },
    ["patty_cooked"] = { h = 1.47, r = 4.00 },
    ["pepper"] = { h = 6.00, r = 2.60 },
    ["pepper_chopped"] = { h = 0.60, r = 3.40 },
    ["pie_crust"] = { h = 2.20, r = 6.40 },
    ["pie_meat"] = { h = 3.60, r = 6.40 },
    ["pie_meat_cm"] = { h = 2.20, r = 6.40 },
    ["pie_meat_m"] = { h = 2.20, r = 6.40 },
    ["pie_meat_mo"] = { h = 2.20, r = 6.40 },
    ["pie_meat_raw"] = { h = 2.20, r = 6.40 },
    ["pie_mushroom"] = { h = 3.60, r = 6.40 },
    ["pie_mushroom_fh"] = { h = 2.20, r = 6.40 },
    ["pie_mushroom_h"] = { h = 2.20, r = 6.40 },
    ["pie_mushroom_ho"] = { h = 2.20, r = 6.40 },
    ["pie_mushroom_raw"] = { h = 2.20, r = 6.40 },
    ["pie_veg"] = { h = 3.60, r = 6.40 },
    ["pie_veg_b"] = { h = 2.20, r = 6.40 },
    ["pie_veg_bc"] = { h = 2.20, r = 6.40 },
    ["pie_veg_bo"] = { h = 2.20, r = 6.40 },
    ["pie_veg_c"] = { h = 2.20, r = 6.40 },
    ["pie_veg_co"] = { h = 2.20, r = 6.40 },
    ["pie_veg_raw"] = { h = 2.20, r = 6.40 },
    ["pizza"] = { h = 2.10, r = 4.86 },
    ["pizza__mushroom"] = { h = 2.43, r = 4.86 },
    ["pizza__onion"] = { h = 2.40, r = 4.86 },
    ["pizza_base"] = { h = 1.90, r = 7.00 },
    ["pizza_cooked"] = { h = 2.10, r = 7.00 },
    ["pizza_cooked__mushroom"] = { h = 2.47, r = 7.00 },
    ["pizza_cooked__mushroom_p1"] = { h = 2.47, r = 7.00 },
    ["pizza_cooked__mushroom_p2"] = { h = 2.47, r = 7.00 },
    ["pizza_cooked__mushroom_p3"] = { h = 2.47, r = 7.00 },
    ["pizza_cooked__onion"] = { h = 2.43, r = 7.00 },
    ["pizza_cooked__onion_p1"] = { h = 2.43, r = 7.00 },
    ["pizza_cooked__onion_p2"] = { h = 2.43, r = 7.00 },
    ["pizza_cooked__onion_p3"] = { h = 2.43, r = 7.00 },
    ["pizza_cooked_p1"] = { h = 2.10, r = 7.00 },
    ["pizza_cooked_p2"] = { h = 2.10, r = 7.00 },
    ["pizza_cooked_p3"] = { h = 2.10, r = 7.00 },
    ["pizza_raw"] = { h = 2.60, r = 7.00 },
    ["pizza_raw__mushroom"] = { h = 2.60, r = 7.00 },
    ["pizza_raw__onion"] = { h = 2.60, r = 7.00 },
    ["pizza_sauced"] = { h = 1.90, r = 7.00 },
    ["plate"] = { h = 1.40, r = 7.60 },
    ["plate_dirty"] = { h = 1.40, r = 7.60 },
    ["platestack"] = { h = 26.00, r = 16.00 },
    ["pot"] = { h = 8.00, r = 8.40 },
    ["pot_rice"] = { h = 8.00, r = 8.40 },
    ["pot_rice_p1"] = { h = 8.00, r = 8.40 },
    ["pot_rice_raw"] = { h = 8.00, r = 8.40 },
    ["pot_spaghetti"] = { h = 8.00, r = 8.40 },
    ["pot_spaghetti_p1"] = { h = 8.00, r = 8.40 },
    ["pot_spaghetti_raw"] = { h = 9.90, r = 8.40 },
    ["pot_water"] = { h = 8.00, r = 8.40 },
    ["potato"] = { h = 4.40, r = 3.14 },
    ["rice"] = { h = 8.80, r = 3.10 },
    ["rice_side"] = { h = 4.60, r = 6.40 },
    ["salad"] = { h = 1.40, r = 3.60 },
    ["salad__ham"] = { h = 1.90, r = 3.60 },
    ["salad__ham_mushroom"] = { h = 1.90, r = 3.60 },
    ["salad__ham_olives"] = { h = 1.90, r = 3.60 },
    ["salad__ham_onion"] = { h = 1.90, r = 3.60 },
    ["salad__ham_tomato"] = { h = 1.90, r = 3.60 },
    ["salad__mushroom"] = { h = 1.47, r = 3.60 },
    ["salad__mushroom_olives"] = { h = 1.48, r = 3.60 },
    ["salad__mushroom_onion"] = { h = 1.47, r = 3.60 },
    ["salad__mushroom_tomato"] = { h = 1.50, r = 3.60 },
    ["salad__olives"] = { h = 1.48, r = 3.60 },
    ["salad__olives_onion"] = { h = 1.48, r = 3.60 },
    ["salad__olives_tomato"] = { h = 1.50, r = 3.60 },
    ["salad__onion"] = { h = 1.44, r = 3.60 },
    ["salad__onion_tomato"] = { h = 1.50, r = 3.60 },
    ["salad__tomato"] = { h = 1.50, r = 3.60 },
    ["sandwich"] = { h = 1.95, r = 3.10 },
    ["sandwich__cheese"] = { h = 3.48, r = 3.39 },
    ["sandwich__cheese_lettuce"] = { h = 3.98, r = 3.80 },
    ["sandwich__cheese_lettuce_pickles"] = { h = 4.38, r = 3.80 },
    ["sandwich__cheese_lettuce_toast"] = { h = 3.98, r = 3.80 },
    ["sandwich__cheese_lettuce_tomato"] = { h = 4.43, r = 3.80 },
    ["sandwich__cheese_pickles"] = { h = 3.88, r = 3.39 },
    ["sandwich__cheese_pickles_toast"] = { h = 3.88, r = 3.39 },
    ["sandwich__cheese_pickles_tomato"] = { h = 4.33, r = 3.39 },
    ["sandwich__cheese_toast"] = { h = 3.48, r = 3.39 },
    ["sandwich__cheese_toast_tomato"] = { h = 3.93, r = 3.39 },
    ["sandwich__cheese_tomato"] = { h = 3.93, r = 3.39 },
    ["sandwich__lettuce"] = { h = 3.58, r = 3.80 },
    ["sandwich__lettuce_pickles"] = { h = 3.98, r = 3.80 },
    ["sandwich__lettuce_pickles_toast"] = { h = 3.98, r = 3.80 },
    ["sandwich__lettuce_pickles_tomato"] = { h = 4.43, r = 3.80 },
    ["sandwich__lettuce_toast"] = { h = 3.58, r = 3.80 },
    ["sandwich__lettuce_toast_tomato"] = { h = 4.03, r = 3.80 },
    ["sandwich__lettuce_tomato"] = { h = 4.03, r = 3.80 },
    ["sandwich__pickles"] = { h = 3.48, r = 3.10 },
    ["sandwich__pickles_toast"] = { h = 3.48, r = 3.10 },
    ["sandwich__pickles_toast_tomato"] = { h = 3.92, r = 3.18 },
    ["sandwich__pickles_tomato"] = { h = 3.92, r = 3.18 },
    ["sandwich__toast"] = { h = 3.08, r = 3.10 },
    ["sandwich__toast_tomato"] = { h = 3.53, r = 3.18 },
    ["sandwich__tomato"] = { h = 3.53, r = 3.18 },
    ["sandwich_toast"] = { h = 1.95, r = 3.10 },
    ["seaweed"] = { h = 0.30, r = 2.60 },
    ["seaweed_cooked"] = { h = 0.65, r = 3.18 },
    ["sink"] = { h = 49.20, r = 20.00 },
    ["slice_top"] = { h = 1.12, r = 3.10 },
    ["slice_top_toast"] = { h = 1.12, r = 3.10 },
    ["spaghetti"] = { h = 2.65, r = 4.60 },
    ["spaghetti__broccoli"] = { h = 2.65, r = 6.87 },
    ["spaghetti__carrot"] = { h = 2.65, r = 6.98 },
    ["spaghetti_bolo"] = { h = 3.06, r = 4.60 },
    ["spaghetti_bolo__broccoli"] = { h = 3.06, r = 6.87 },
    ["spaghetti_bolo__carrot"] = { h = 3.06, r = 6.98 },
    ["spaghetti_plain"] = { h = 2.00, r = 4.60 },
    ["spaghetti_plain__broccoli"] = { h = 2.00, r = 6.87 },
    ["spaghetti_plain__carrot"] = { h = 2.00, r = 6.98 },
    ["spaghetti_raw"] = { h = 9.00, r = 2.50 },
    ["steak_medium"] = { h = 1.67, r = 3.45 },
    ["steak_medium__broccoli"] = { h = 1.91, r = 6.38 },
    ["steak_medium__broccoli_mushroom"] = { h = 2.00, r = 6.38 },
    ["steak_medium__broccoli_tomato"] = { h = 2.03, r = 6.38 },
    ["steak_medium__fries"] = { h = 1.67, r = 6.15 },
    ["steak_medium__fries_mushroom"] = { h = 2.00, r = 6.15 },
    ["steak_medium__fries_tomato"] = { h = 2.03, r = 6.15 },
    ["steak_medium__mushroom"] = { h = 2.00, r = 3.45 },
    ["steak_medium__mushroom_salad"] = { h = 2.00, r = 6.13 },
    ["steak_medium__mushroom_tomato"] = { h = 2.03, r = 3.48 },
    ["steak_medium__salad"] = { h = 1.67, r = 6.13 },
    ["steak_medium__salad_tomato"] = { h = 2.03, r = 6.13 },
    ["steak_medium__tomato"] = { h = 2.03, r = 3.45 },
    ["steak_rare"] = { h = 1.60, r = 3.45 },
    ["steak_rare__broccoli"] = { h = 1.91, r = 6.38 },
    ["steak_rare__broccoli_mushroom"] = { h = 2.00, r = 6.38 },
    ["steak_rare__broccoli_tomato"] = { h = 2.03, r = 6.38 },
    ["steak_rare__fries"] = { h = 1.60, r = 6.15 },
    ["steak_rare__fries_mushroom"] = { h = 2.00, r = 6.15 },
    ["steak_rare__fries_tomato"] = { h = 2.03, r = 6.15 },
    ["steak_rare__mushroom"] = { h = 2.00, r = 3.45 },
    ["steak_rare__mushroom_salad"] = { h = 2.00, r = 6.13 },
    ["steak_rare__mushroom_tomato"] = { h = 2.03, r = 3.48 },
    ["steak_rare__salad"] = { h = 1.60, r = 6.13 },
    ["steak_rare__salad_tomato"] = { h = 2.03, r = 6.13 },
    ["steak_rare__tomato"] = { h = 2.03, r = 3.45 },
    ["steak_welldone"] = { h = 1.67, r = 3.45 },
    ["steak_welldone__broccoli"] = { h = 1.91, r = 6.38 },
    ["steak_welldone__broccoli_mushroom"] = { h = 2.00, r = 6.38 },
    ["steak_welldone__broccoli_tomato"] = { h = 2.03, r = 6.38 },
    ["steak_welldone__fries"] = { h = 1.67, r = 6.15 },
    ["steak_welldone__fries_mushroom"] = { h = 2.00, r = 6.15 },
    ["steak_welldone__fries_tomato"] = { h = 2.03, r = 6.15 },
    ["steak_welldone__mushroom"] = { h = 2.00, r = 3.45 },
    ["steak_welldone__mushroom_salad"] = { h = 2.00, r = 6.13 },
    ["steak_welldone__mushroom_tomato"] = { h = 2.03, r = 3.48 },
    ["steak_welldone__salad"] = { h = 1.67, r = 6.13 },
    ["steak_welldone__salad_tomato"] = { h = 2.03, r = 6.13 },
    ["steak_welldone__tomato"] = { h = 2.03, r = 3.45 },
    ["stirfry"] = { h = 2.13, r = 4.80 },
    ["stirfry__broccoli"] = { h = 2.58, r = 4.80 },
    ["stirfry__broccoli_meat"] = { h = 2.58, r = 4.80 },
    ["stirfry__broccoli_mushroom"] = { h = 2.58, r = 4.80 },
    ["stirfry__carrot"] = { h = 2.17, r = 4.80 },
    ["stirfry__carrot_meat"] = { h = 2.25, r = 4.80 },
    ["stirfry__carrot_mushroom"] = { h = 2.17, r = 4.80 },
    ["stirfry__meat"] = { h = 2.25, r = 4.80 },
    ["stirfry__meat_mushroom"] = { h = 2.25, r = 4.80 },
    ["stirfry__mushroom"] = { h = 2.13, r = 4.80 },
    ["sugar"] = { h = 8.80, r = 3.10 },
    ["table2"] = { h = 35.00, r = 40.00 },
    ["table4"] = { h = 35.00, r = 40.00 },
    ["taco"] = { h = 4.11, r = 3.28 },
    ["taco__cheese"] = { h = 4.11, r = 3.28 },
    ["taco__cheese_fries"] = { h = 4.11, r = 6.51 },
    ["taco__cheese_lettuce"] = { h = 4.11, r = 3.28 },
    ["taco__cheese_onion"] = { h = 4.11, r = 3.28 },
    ["taco__cheese_tomato"] = { h = 4.11, r = 3.28 },
    ["taco__fries"] = { h = 4.11, r = 6.51 },
    ["taco__fries_lettuce"] = { h = 4.11, r = 6.51 },
    ["taco__fries_onion"] = { h = 4.11, r = 6.51 },
    ["taco__fries_tomato"] = { h = 4.11, r = 6.51 },
    ["taco__lettuce"] = { h = 4.11, r = 3.28 },
    ["taco__lettuce_onion"] = { h = 4.11, r = 3.28 },
    ["taco__lettuce_tomato"] = { h = 4.11, r = 3.28 },
    ["taco__onion"] = { h = 4.11, r = 3.28 },
    ["taco__onion_tomato"] = { h = 4.11, r = 3.28 },
    ["taco__tomato"] = { h = 4.11, r = 3.28 },
    ["toast"] = { h = 1.12, r = 3.10 },
    ["toast__beans"] = { h = 1.90, r = 3.10 },
    ["toast__beans_egg"] = { h = 1.85, r = 3.47 },
    ["toast__beans_mushroom"] = { h = 1.73, r = 3.24 },
    ["toast__beans_tomato"] = { h = 1.73, r = 3.51 },
    ["toast__egg"] = { h = 2.05, r = 3.10 },
    ["toast__egg_mushroom"] = { h = 1.85, r = 3.47 },
    ["toast__egg_tomato"] = { h = 1.85, r = 3.51 },
    ["toast__mushroom"] = { h = 1.50, r = 3.10 },
    ["toast__mushroom_tomato"] = { h = 1.44, r = 3.51 },
    ["toast__tomato"] = { h = 1.53, r = 3.10 },
    ["tomato"] = { h = 5.50, r = 2.70 },
    ["tomato_chopped"] = { h = 1.57, r = 3.22 },
    ["top_beans"] = { h = 1.05, r = 2.40 },
    ["top_broccoli"] = { h = 1.40, r = 2.07 },
    ["top_carrot"] = { h = 0.83, r = 2.00 },
    ["top_cheese"] = { h = 1.13, r = 2.68 },
    ["top_cranberry"] = { h = 0.60, r = 1.80 },
    ["top_egg"] = { h = 0.90, r = 2.60 },
    ["top_fries"] = { h = 1.90, r = 2.66 },
    ["top_ham"] = { h = 1.08, r = 2.26 },
    ["top_ketchup"] = { h = 0.30, r = 2.61 },
    ["top_lettuce"] = { h = 0.45, r = 3.30 },
    ["top_meat"] = { h = 1.10, r = 1.93 },
    ["top_mushroom"] = { h = 0.35, r = 2.89 },
    ["top_mustard"] = { h = 0.30, r = 2.61 },
    ["top_olives"] = { h = 0.40, r = 2.40 },
    ["top_onion"] = { h = 0.35, r = 2.90 },
    ["top_pepper"] = { h = 0.50, r = 2.66 },
    ["top_pickles"] = { h = 0.36, r = 2.60 },
    ["top_rice"] = { h = 0.75, r = 2.40 },
    ["top_salad"] = { h = 0.50, r = 3.10 },
    ["top_seaweed"] = { h = 0.24, r = 2.18 },
    ["top_toast"] = { h = 0.93, r = 2.30 },
    ["top_tomato"] = { h = 0.42, r = 3.10 },
    ["tortilla"] = { h = 0.50, r = 5.60 },
    ["turkey"] = { h = 6.80, r = 7.70 },
    ["turkey_cooked"] = { h = 6.80, r = 7.70 },
    ["turkey_cooked_p1"] = { h = 5.20, r = 5.00 },
    ["turkey_cooked_p2"] = { h = 6.80, r = 5.60 },
    ["turkey_cooked_p3"] = { h = 6.80, r = 7.70 },
    ["turkey_ham"] = { h = 4.70, r = 5.70 },
    ["turkey_ham_diced"] = { h = 1.08, r = 2.62 },
    ["turkey_slice"] = { h = 1.40, r = 3.36 },
    ["turkey_slice__cranberry"] = { h = 2.05, r = 3.36 },
    ["turkey_slice__cranberry_fries"] = { h = 2.05, r = 6.15 },
    ["turkey_slice__cranberry_toast"] = { h = 2.05, r = 7.02 },
    ["turkey_slice__fries"] = { h = 1.59, r = 6.15 },
    ["turkey_slice__toast"] = { h = 1.40, r = 7.02 },
    ["wok"] = { h = 4.30, r = 18.50 },
    ["wok_rice"] = { h = 4.30, r = 18.50 },
    ["wok_rice_raw"] = { h = 4.30, r = 18.50 },
    ["wok_stirfry"] = { h = 4.30, r = 18.50 },
    ["wok_stirfry__broccoli"] = { h = 4.70, r = 18.50 },
    ["wok_stirfry__broccoli_meat"] = { h = 4.70, r = 18.50 },
    ["wok_stirfry__broccoli_mushroom"] = { h = 4.70, r = 18.50 },
    ["wok_stirfry__carrot"] = { h = 4.30, r = 18.50 },
    ["wok_stirfry__carrot_meat"] = { h = 4.36, r = 18.50 },
    ["wok_stirfry__carrot_mushroom"] = { h = 4.30, r = 18.50 },
    ["wok_stirfry__meat"] = { h = 4.36, r = 18.50 },
    ["wok_stirfry__meat_mushroom"] = { h = 4.36, r = 18.50 },
    ["wok_stirfry__mushroom"] = { h = 4.30, r = 18.50 },
    ["wok_stirfry_raw"] = { h = 4.30, r = 18.50 },
    ["wok_stirfry_raw__broccoli"] = { h = 4.70, r = 18.50 },
    ["wok_stirfry_raw__broccoli_meat"] = { h = 4.70, r = 18.50 },
    ["wok_stirfry_raw__broccoli_mushroom"] = { h = 4.70, r = 18.50 },
    ["wok_stirfry_raw__carrot"] = { h = 4.30, r = 18.50 },
    ["wok_stirfry_raw__carrot_meat"] = { h = 4.36, r = 18.50 },
    ["wok_stirfry_raw__carrot_mushroom"] = { h = 4.30, r = 18.50 },
    ["wok_stirfry_raw__meat"] = { h = 4.36, r = 18.50 },
    ["wok_stirfry_raw__meat_mushroom"] = { h = 4.36, r = 18.50 },
    ["wok_stirfry_raw__mushroom"] = { h = 4.30, r = 18.50 },
}
]=])
A("addons/sunseteasy_platup/lua/","sunseteasy_platup/sh_recipes.lua",[=[
--[[
    Sunset EasyRP - PlateUp
    Les 15 plats du jour (recettes de base de PlateUp!, version simplifiee).

    Chaque plat :
      id, name, icon        identite
      priceMult             multiplicateur du prix de base (plats longs = mieux payes)
      ingredients           ingredients fournis par les caisses AUTO n°1..n (dans l'ordre, 8 max)
      appliances            appareils nécessaires (info livre de recettes)
      bases                 { {id = objet dresse, w = poids}, ... } : ce que le client peut commander
      extras                { {id = variante, w = poids}, ... } garnitures / accompagnements optionnels
                            (au plus PlateUp.MaxSides accompagnements par commande)
      extrasChance          proba qu'un client demande au moins une variante
      extrasMax             nb max de variantes par commande
      steps                 etapes de la recette de base (livre de recettes)
      variants              { {name, steps = {...}}, ... } explications des variantes
]]--

PlateUp = PlateUp or {}
PlateUp.Dishes = {}
PlateUp.DishById = {}

local function dish(t)
    table.insert(PlateUp.Dishes, t)
    PlateUp.DishById[t.id] = t
end

-- Accompagnements (posés À CÔTÉ du plat dressé, dans l'assiette) : textes du livre
local SIDE = {
    fries    = { name = "Frites (à côté)",           steps = { "Découpez une pomme de terre en bâtonnets (clic droit maintenu sur le plan de travail).", "Faites cuire les bâtonnets 6 s sur la plaque (ils brûlent après 14 s).", "Posez les frites sur le plat dressé : elles se placent à côté." } },
    broccoli = { name = "Brocoli vapeur (à côté)",   steps = { "Découpez un brocoli, faites-le cuire 4 s sur la plaque (brûle après 12 s).", "Posez-le sur le plat dressé : il se place à côté." } },
    carrot   = { name = "Carottes sautées (à côté)", steps = { "Découpez une carotte, faites-la cuire 4 s sur la plaque (brûle après 12 s).", "Posez-la sur le plat dressé : elle se place à côté." } },
    salad    = { name = "Salade (à côté)",           steps = { "Découpez une laitue.", "Posez la laitue coupée sur le plat dressé : elle se place à côté." } },
    rice     = { name = "Riz (à côté)",              steps = { "Remplissez une casserole à l'évier, posez le riz dedans et faites cuire 5 s sur la plaque.", "Posez la casserole sur un plan de travail et servez un bol de riz (clic droit maintenu, mains vides). 2 bols par casserole.", "Posez le bol sur le plat dressé : il se place à côté." } },
}

dish({
    id = "steak", name = "Steak", icon = "🥩", priceMult = 1.0,
    ingredients = { "meat", "potato", "tomato", "mushroom", "broccoli", "lettuce" },
    appliances = { "hob", "counter" },
    bases = { { id = "steak_rare", w = 3 }, { id = "steak_medium", w = 4 }, { id = "steak_welldone", w = 3 } },
    extras = { { id = "fries", w = 3 }, { id = "broccoli", w = 2 }, { id = "salad", w = 2 }, { id = "tomato", w = 1 }, { id = "mushroom", w = 1 } },
    extrasChance = 0.8, extrasMax = 2,
    steps = {
        "Prenez une viande crue dans la caisse et posez-la sur la plaque de cuisson.",
        "Saignant après 6 s, à point après 9 s, bien cuit après 12 s. Au-delà, ça brûle !",
        "Retirez le steak à la cuisson demandée, posez-le sur une assiette, ajoutez l'accompagnement demandé et servez.",
    },
    variants = {
        SIDE.fries, SIDE.broccoli, SIDE.salad,
        { name = "Garniture tomate", steps = { "Découpez une tomate.", "Posez la tomate coupée sur le steak dressé." } },
        { name = "Garniture champignon", steps = { "Découpez un champignon.", "Posez-le sur le steak dressé." } },
    },
})

dish({
    id = "salad", name = "Salade", icon = "🥗", priceMult = 0.8,
    ingredients = { "lettuce", "tomato", "onion", "olives", "turkey_ham", "mushroom" },
    appliances = { "counter" },
    bases = { { id = "salad", w = 1 } },
    extras = { { id = "tomato", w = 3 }, { id = "onion", w = 2 }, { id = "olives", w = 2 }, { id = "ham", w = 2 }, { id = "mushroom", w = 2 } },
    extrasChance = 0.75, extrasMax = 2,
    steps = {
        "Découpez une laitue sur le plan de travail.",
        "Posez la laitue coupée sur une assiette : la salade est prête.",
        "Ajoutez les garnitures demandées puis servez.",
    },
    variants = {
        { name = "Tomate", steps = { "Découpez une tomate et posez-la sur la salade dressée." } },
        { name = "Oignon", steps = { "Découpez un oignon et posez-le sur la salade dressée." } },
        { name = "Olives", steps = { "Prenez des olives dans la caisse et posez-les sur la salade dressée." } },
        { name = "Jambon de dinde", steps = { "Découpez le jambon de dinde en dés (clic droit maintenu) et posez-les sur la salade dressée." } },
        { name = "Champignon", steps = { "Découpez un champignon et posez-le sur la salade dressée." } },
    },
})

dish({
    id = "pizza", name = "Pizza", icon = "🍕", priceMult = 1.0,
    ingredients = { "flour", "oil", "tomato", "cheese", "onion", "mushroom" },
    appliances = { "oven", "counter" },
    bases = { { id = "pizza", w = 1 } },
    extras = { { id = "onion", w = 1 }, { id = "mushroom", w = 1 } }, extrasChance = 0.5, extrasMax = 1,
    steps = {
        "Pétrissez la farine sur le plan de travail pour obtenir une pâte.",
        "Posez l'huile sur la pâte : pâte à pizza.",
        "Découpez une tomate deux fois (tomate coupée puis sauce tomate) et posez la sauce sur la pâte.",
        "Râpez du fromage et posez-le sur la pizza : pizza crue.",
        "Enfournez 12 s. Sortez-la avant qu'elle brûle (24 s).",
        "Posez la pizza cuite sur un plan de travail, prenez une assiette et découpez une part (clic droit). 4 parts par pizza.",
    },
    variants = {
        { name = "Pizza aux oignons", steps = { "Découpez un oignon et posez-le sur la pizza CRUE avant cuisson." } },
        { name = "Pizza aux champignons", steps = { "Découpez un champignon et posez-le sur la pizza CRUE avant cuisson." } },
    },
})

dish({
    id = "dumplings", name = "Raviolis", icon = "🥟", priceMult = 1.5,
    ingredients = { "flour", "meat", "carrot", "seaweed", "broccoli", "pot", "rice" },
    appliances = { "hob", "counter", "sink" },
    bases = { { id = "dumplings", w = 1 } },
    extras = { { id = "rice", w = 3 }, { id = "seaweed", w = 2 }, { id = "carrot", w = 2 }, { id = "broccoli", w = 2 } },
    extrasChance = 0.7, extrasMax = 2,
    steps = {
        "Pétrissez la farine pour obtenir une pâte.",
        "Découpez une viande crue et une carotte.",
        "Posez la viande coupée puis la carotte coupée sur la pâte : raviolis à plier.",
        "Pliez les raviolis (clic droit maintenu) puis faites-les cuire 4 s sur la plaque.",
        "Dressez sur une assiette, ajoutez l'accompagnement demandé et servez.",
    },
    variants = {
        { name = "Algue frite", steps = { "Faites cuire une algue 3 s sur la plaque et posez-la sur les raviolis dressés." } },
        SIDE.rice, SIDE.carrot, SIDE.broccoli,
    },
})

dish({
    id = "burger", name = "Burgers", icon = "🍔", priceMult = 0.8,
    ingredients = { "patty", "bun", "onion", "tomato", "cheese", "potato", "lettuce" },
    appliances = { "hob", "counter" },
    bases = { { id = "burger", w = 1 } },
    extras = { { id = "cheese", w = 3 }, { id = "fries", w = 3 }, { id = "onion", w = 2 }, { id = "tomato", w = 2 }, { id = "salad", w = 2 } },
    extrasChance = 0.8, extrasMax = 3,
    steps = {
        "Faites cuire un steak haché 5 s sur la plaque.",
        "Posez le steak cuit sur un pain burger (ou l'inverse) : burger.",
        "Ajoutez les garnitures demandées, dressez sur une assiette, ajoutez l'accompagnement et servez.",
    },
    variants = {
        { name = "Cheeseburger", steps = { "Râpez du fromage et posez-le sur le burger." } },
        { name = "Oignon / Tomate", steps = { "Découpez l'oignon ou la tomate et posez-les sur le burger." } },
        SIDE.fries, SIDE.salad,
    },
})

dish({
    id = "sandwich", name = "Sandwich", icon = "🥪", priceMult = 0.9,
    ingredients = { "flour", "ham", "lettuce", "tomato", "cheese", "pickles" },
    appliances = { "oven", "counter", "hob" },
    bases = { { id = "sandwich", w = 1 } },
    extras = { { id = "lettuce", w = 3 }, { id = "tomato", w = 3 }, { id = "cheese", w = 2 }, { id = "pickles", w = 1 }, { id = "toast", w = 2 } },
    extrasChance = 0.8, extrasMax = 3,
    steps = {
        "Pétrissez la farine, puis enfournez la pâte 24 s : une miche de pain (10 tranches).",
        "Posez la miche sur un plan de travail et coupez une tranche (clic droit).",
        "Posez du jambon sur la tranche : sandwich.",
        "Ajoutez les garnitures demandées, dressez sur une assiette et servez.",
    },
    variants = {
        { name = "Toast", steps = { "Faites griller la tranche 4 s (plaque ou four) AVANT d'ajouter le jambon." } },
        { name = "Laitue / Tomate / Fromage", steps = { "Découpez l'ingrédient et posez-le sur le sandwich." } },
        { name = "Cornichons", steps = { "Prenez des cornichons dans la caisse et posez-les sur le sandwich." } },
    },
})

dish({
    id = "turkey", name = "Dinde", icon = "🦃", priceMult = 1.2,
    ingredients = { "turkey", "potato", "flour", "cranberry", "sugar" },
    appliances = { "oven", "hob", "counter" },
    bases = { { id = "turkey_slice", w = 1 } },
    extras = { { id = "fries", w = 3 }, { id = "toast", w = 2 }, { id = "cranberry", w = 2 } }, extrasChance = 0.75, extrasMax = 2,
    steps = {
        "Enfournez la dinde crue 24 s (elle brûle après 36 s).",
        "Posez la dinde rôtie sur un plan de travail, prenez une assiette et tranchez (clic droit). 4 tranches par dinde.",
        "Ajoutez l'accompagnement demandé et servez la tranche.",
    },
    variants = {
        SIDE.fries,
        { name = "Toast (à côté)", steps = { "Pétrissez la farine, enfournez la pâte 24 s : une miche (10 tranches).", "Coupez une tranche et faites-la griller 4 s.", "Posez le toast sur la tranche de dinde dressée : il se place à côté." } },
        { name = "Sauce canneberge", steps = { "Écrasez des canneberges sur le plan de travail.", "Posez le sucre dessus : sauce canneberge.", "Posez la sauce sur la tranche de dinde dressée." } },
    },
})

dish({
    id = "pies", name = "Tourtes", icon = "🥧", priceMult = 1.4,
    ingredients = { "flour", "meat", "mushroom", "carrot", "broccoli", "onion", "cheese" },
    appliances = { "oven", "counter" },
    bases = { { id = "pie_meat", w = 4 }, { id = "pie_mushroom", w = 3 }, { id = "pie_veg", w = 3 } },
    extras = {}, extrasChance = 0, extrasMax = 0,
    steps = {
        "Pétrissez la farine (pâte), puis pétrissez encore la pâte : fond de tarte.",
        "Découpez les 3 garnitures de la tourte demandée (clic droit maintenu sur le plan de travail).",
        "La PREMIÈRE garniture posée sur le fond choisit la tourte : viande → tourte à la viande, champignon → aux champignons, carotte ou brocoli → aux légumes.",
        "Ajoutez les deux autres garnitures (dans n'importe quel ordre), enfournez 8 s (brûle après 28 s), dressez sur une assiette et servez.",
    },
    variants = {
        { name = "Tourte à la viande", steps = { "Fond de tarte + viande coupée, puis oignon coupé et carotte coupée." } },
        { name = "Tourte aux champignons", steps = { "Fond de tarte + champignon coupé, puis fromage râpé et oignon coupé." } },
        { name = "Tourte aux légumes", steps = { "Fond de tarte + carotte ou brocoli coupé, puis l'autre légume et un oignon coupé." } },
    },
})

dish({
    id = "spaghetti", name = "Spaghetti", icon = "🍝", priceMult = 1.1,
    ingredients = { "pot", "spaghetti_raw", "tomato", "mince", "broccoli", "carrot" },
    appliances = { "sink", "hob", "counter" },
    bases = { { id = "spaghetti", w = 3 }, { id = "spaghetti_bolo", w = 2 } },
    extras = { { id = "broccoli", w = 2 }, { id = "carrot", w = 2 } }, extrasChance = 0.6, extrasMax = 2,
    steps = {
        "Prenez une casserole et remplissez-la à l'évier.",
        "Posez les spaghetti crus dans la casserole d'eau, puis faites cuire 4 s sur la plaque.",
        "Posez la casserole sur un plan de travail, prenez une assiette et servez une portion (clic droit). 2 portions par casserole.",
        "Découpez une tomate deux fois (sauce tomate) et posez la sauce sur les spaghetti dressés. Ajoutez l'accompagnement demandé.",
    },
    variants = {
        { name = "Bolognaise", steps = { "Faites cuire la viande hachée 4 s.", "Posez la sauce tomate sur la viande cuite : sauce bolognaise.", "Posez la bolognaise sur les spaghetti dressés." } },
        SIDE.broccoli, SIDE.carrot,
    },
})

dish({
    id = "fish", name = "Poisson", icon = "🐟", priceMult = 1.1,
    ingredients = { "fish_blue", "fish_pink", "fish_fillet_raw", "potato", "broccoli", "carrot", "lettuce" },
    appliances = { "hob", "counter" },
    bases = { { id = "fish_blue_cooked", w = 3 }, { id = "fish_pink_cooked", w = 3 }, { id = "fish_fillet", w = 3 } },
    extras = { { id = "fries", w = 3 }, { id = "broccoli", w = 2 }, { id = "carrot", w = 2 }, { id = "salad", w = 2 } },
    extrasChance = 0.7, extrasMax = 2,
    steps = {
        "Poisson bleu : 8 s de cuisson sur la plaque (brûle après 22 s).",
        "Poisson rose : 5 s de cuisson (brûle après 11 s).",
        "Filet : parez le filet cru sur le plan de travail (clic droit), puis 4 s de cuisson.",
        "Dressez sur une assiette, ajoutez l'accompagnement demandé et servez le poisson demandé.",
    },
    variants = { SIDE.fries, SIDE.broccoli, SIDE.carrot, SIDE.salad },
})

dish({
    id = "tacos", name = "Tacos", icon = "🌮", priceMult = 0.8,
    ingredients = { "mince", "tortilla", "cheese", "lettuce", "onion", "tomato", "potato" },
    appliances = { "hob", "counter" },
    bases = { { id = "taco", w = 1 } },
    extras = { { id = "cheese", w = 3 }, { id = "fries", w = 3 }, { id = "lettuce", w = 2 }, { id = "onion", w = 2 }, { id = "tomato", w = 2 } },
    extrasChance = 0.8, extrasMax = 2,
    steps = {
        "Faites cuire la viande hachée 4 s sur la plaque.",
        "Posez la viande cuite sur une tortilla : taco.",
        "Ajoutez les garnitures demandées, dressez sur une assiette, ajoutez l'accompagnement et servez.",
    },
    variants = {
        { name = "Fromage / Laitue / Oignon / Tomate", steps = { "Découpez l'ingrédient et posez-le sur le taco." } },
        SIDE.fries,
    },
})

dish({
    id = "hotdogs", name = "Hot-dogs", icon = "🌭", priceMult = 0.9,
    ingredients = { "hotdog_raw", "hotdog_bun", "ketchup", "mustard", "potato", "lettuce", "broccoli" },
    appliances = { "hob", "counter" },
    bases = { { id = "hotdog", w = 1 } },
    extras = { { id = "fries", w = 3 }, { id = "ketchup", w = 2 }, { id = "mustard", w = 2 }, { id = "salad", w = 2 }, { id = "broccoli", w = 1 } },
    extrasChance = 0.75, extrasMax = 2,
    steps = {
        "Faites cuire une saucisse 4 s sur la plaque (brûle après 9 s).",
        "Posez la saucisse cuite sur un pain hot-dog : hot-dog.",
        "Ajoutez la sauce demandée, dressez sur une assiette, ajoutez l'accompagnement et servez.",
    },
    variants = {
        { name = "Ketchup / Moutarde", steps = { "Prenez la bouteille dans la caisse et posez-la sur le hot-dog." } },
        SIDE.fries, SIDE.salad, SIDE.broccoli,
    },
})

dish({
    id = "fajitas", name = "Fajitas", icon = "🌯", priceMult = 1.3,
    ingredients = { "meat", "pan", "pepper", "onion", "cheese", "tomato" },
    appliances = { "hob", "counter" },
    bases = { { id = "fajitas", w = 1 } },
    extras = { { id = "pepper", w = 3 }, { id = "onion", w = 3 }, { id = "cheese", w = 1 }, { id = "tomato", w = 1 } }, extrasChance = 0.85, extrasMax = 2,
    steps = {
        "Découpez une viande crue et posez-la dans une poêle : poêle de fajitas.",
        "Faites cuire 4 s sur la plaque (brûle après 14 s).",
        "Posez la poêle sur un plan de travail, prenez une assiette et posez-la dessus : fajitas dressées (la poêle est rendue).",
        "Servez.",
    },
    variants = {
        { name = "Poivron / Oignon", steps = { "Découpez le légume et posez-le dans la poêle CUITE : il faut refaire cuire 4 s." } },
        { name = "Fromage / Tomate", steps = { "Découpez l'ingrédient et posez-le sur les fajitas dressées." } },
    },
})

dish({
    id = "breakfast", name = "Petit-déjeuner", icon = "🍳", priceMult = 1.0,
    ingredients = { "flour", "beans", "egg", "tomato", "mushroom" },
    appliances = { "oven", "hob", "counter" },
    bases = { { id = "toast", w = 1 } },
    extras = { { id = "egg", w = 3 }, { id = "beans", w = 3 }, { id = "tomato", w = 2 }, { id = "mushroom", w = 2 } }, extrasChance = 0.85, extrasMax = 2,
    steps = {
        "Pétrissez la farine, enfournez la pâte 24 s : une miche de pain (10 tranches).",
        "Coupez une tranche (clic droit sur la miche posée), puis faites-la griller 4 s : toast.",
        "Dressez le toast sur une assiette, ajoutez les garnitures demandées et servez.",
    },
    variants = {
        { name = "Oeuf au plat", steps = { "Cassez un oeuf sur le plan de travail (clic droit), faites-le cuire 4 s et posez-le sur le toast dressé." } },
        { name = "Haricots", steps = { "Faites cuire les haricots 8 s sur la plaque et posez-les sur le toast dressé." } },
        { name = "Tomate / Champignon", steps = { "Découpez l'ingrédient et posez-le sur le toast dressé." } },
    },
})

dish({
    id = "stirfry", name = "Sauté au wok", icon = "🥡", priceMult = 1.6,
    ingredients = { "wok", "rice", "carrot", "broccoli", "mushroom", "meat" },
    appliances = { "hob", "counter" },
    bases = { { id = "stirfry", w = 1 } },
    extras = { { id = "carrot", w = 3 }, { id = "broccoli", w = 3 }, { id = "mushroom", w = 2 }, { id = "meat", w = 2 } }, extrasChance = 1, extrasMax = 2, extrasMin = 1,
    steps = {
        "Posez le riz dans un wok et faites cuire 3 s sur la plaque.",
        "Découpez le(s) légume(s) demandé(s) et posez-les dans le wok de riz : il faut refaire cuire 3 s après chaque ajout.",
        "Posez le wok sur un plan de travail, prenez une assiette et posez-la dessus : sauté dressé (le wok est rendu).",
        "Servez.",
    },
    variants = {
        { name = "Carotte / Brocoli / Champignon / Viande", steps = { "Chaque ingrédient coupé ajoute une variante ; 2 maximum. Cuisson 3 s après chaque ajout." } },
    },
})

-- Verification des references
for _, d in ipairs(PlateUp.Dishes) do
    for _, b in ipairs(d.bases) do
        if not PlateUp.Items[b.id] then print("[PlateUp] ATTENTION : plat " .. d.id .. " base inconnue " .. tostring(b.id)) end
    end
    for _, e in ipairs(d.extras or {}) do
        if not PlateUp.ExtraNames[e.id] then print("[PlateUp] ATTENTION : plat " .. d.id .. " variante inconnue " .. tostring(e.id)) end
    end
    if #d.ingredients > 8 then print("[PlateUp] ATTENTION : plat " .. d.id .. " a plus de 8 ingrédients (caisses auto n°1 à 8)") end
    for _, i in ipairs(d.ingredients) do
        if not PlateUp.Items[i] or not PlateUp.Items[i].provider then print("[PlateUp] ATTENTION : plat " .. d.id .. " ingredient non fournissable " .. tostring(i)) end
    end
end
]=])
A("addons/sunseteasy_pompier/lua/","sunseteasy_pompier/cl_alertes.lua",[=[
--[[
    SunsetEasyRP - Pompiers
    Client : alertes des pompiers (repere GPS a l'ecran)

    Le serveur n'envoie les alertes qu'aux pompiers. Pour chaque incendie en
    cours : un repere (flamme, cause, distance) au-dessus du lieu, colle au bord
    de l'ecran avec une fleche quand le lieu est hors champ ou derriere soi. Il
    disparait une fois sur place (Config.AlertHideDistance). A l'arrivee d'une
    alerte : sonnerie, bandeau en haut de l'ecran et ligne dans le chat. Un
    mega-feu a son propre bandeau (rouge, "INCENDIE MAJEUR") et une sirene.

    SunsetPompier.DrawMarker sert aussi aux points des rondes de prevention.
]]--

local C = SunsetPompier.Config

local tAlerts = {}          -- [id] = { pos, cause }
local tBanner, fBannerUntil = nil, 0

local matIcon = Material("sunseteasy_pompier/alerte_feu_v2.png", "smooth mips")

-- Polices Montserrat du HUD du serveur (lib Sunset si presente, sinon equivalent local),
-- tailles donnees pour un ecran de 1920 de large
local tPolices = {}
function SunsetPompier.Police(sGraisse, iTaille)
    local sCle = sGraisse .. iTaille
    if tPolices[sCle] then return tPolices[sCle] end
    local sNom
    if Sunset and Sunset.CreateFont then sNom = Sunset:CreateFont(sGraisse, iTaille) end
    if not sNom then
        sNom = "SunsetPompier_" .. sCle
        surface.CreateFont(sNom, { font = "Montserrat " .. sGraisse, size = math.Round(iTaille / 1920 * ScrW()), weight = 600, extended = true })
    end
    tPolices[sCle] = sNom
    return sNom
end
hook.Add("OnScreenSizeChanged", "SunsetPompier:Polices", function() tPolices = {} end)
function SunsetPompier.X(v) return math.Round(v / 1920 * ScrW()) end

surface.CreateFont("SunsetPompier.Alerte", { font = "Roboto", size = 24, weight = 800, extended = true })
surface.CreateFont("SunsetPompier.AlerteInfo", { font = "Roboto", size = 17, weight = 600, extended = true })

local K = C.Couleurs
local colOrange = K.Orange
local colRouge = K.Rouge
local SND_MEGA = "ambient/alarms/klaxon1.wav"
local colText, colShadow = Color(K.Texte.r, K.Texte.g, K.Texte.b), Color(0, 0, 0)

local math_sqrt, math_abs, math_min, math_max, math_sin, math_cos, math_atan2 =
    math.sqrt, math.abs, math.min, math.max, math.sin, math.cos, math.atan2

local function Meters(fUnits)
    return math.floor(fUnits * 0.01905 + 0.5)
end

local function ReadAlert()
    local id, vPos, sCause, bMega = net.ReadUInt(32), net.ReadVector(), net.ReadString(), net.ReadBool()
    local fAge = net.ReadFloat()
    return id, { pos = vPos, cause = sCause ~= "" and sCause or "Incendie", mega = bMega, debut = CurTime() - fAge }
end

net.Receive("SunsetPompier:Alerte", function()
    local iType = net.ReadUInt(2)
    if iType == 0 then
        local id, t = ReadAlert()
        tAlerts[id] = t
        t.recu = CurTime()
        tBanner, fBannerUntil = t, CurTime() + (t.mega and 12 or 7)
        surface.PlaySound(t.mega and SND_MEGA or C.AlertSound)
        local lp = LocalPlayer()
        local sDist = IsValid(lp) and (" à " .. Meters(lp:GetPos():Distance(t.pos)) .. " m") or ""
        chat.AddText(t.mega and colRouge or colOrange, "[Pompiers] ", color_white,
            (t.mega and "Alerte générale, toutes les équipes : " or "Alerte : ") .. t.cause .. sDist .. ". Suivez le repère à l'écran.")
    elseif iType == 1 then
        local id = net.ReadUInt(32)
        if tBanner and tBanner == tAlerts[id] then fBannerUntil = 0 end
        tAlerts[id] = nil
    else
        tAlerts = {}
        fBannerUntil = 0
        for _ = 1, net.ReadUInt(8) do
            local id, t = ReadAlert()
            tAlerts[id] = t
        end
    end
end)

-- ---------------------------------------------------------------------------
-- Dessin
-- ---------------------------------------------------------------------------
local vLift = Vector(0, 0, 70)
local tArrow = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }

local function DrawArrow(x, y, fAng, fSize)
    local c, s = math_cos(fAng), math_sin(fAng)
    local function P(t, fx, fy)
        t.x, t.y = x + fx * c - fy * s, y + fx * s + fy * c
    end
    P(tArrow[1], fSize, 0)
    P(tArrow[2], -fSize * 0.6, fSize * 0.75)
    P(tArrow[3], -fSize * 0.6, -fSize * 0.75)
    draw.NoTexture()
    surface.DrawPoly(tArrow)
end

-- Repere GPS : icone au-dessus de vPos (ou au bord de l'ecran avec une fleche
-- si le lieu est hors champ), titre et distance en dessous
function SunsetPompier.DrawMarker(vPos, sTitre, fDist, mIcon, colAccent, fPulse, fLift)
    local w, h = ScrW(), ScrH()
    local vEye, aEye = EyePos(), EyeAngles()
    local vF, vR, vU = aEye:Forward(), aEye:Right(), aEye:Up()
    local vTarget = vPos + (fLift and Vector(0, 0, fLift) or vLift)
    local vRel = vTarget - vEye
    local fFwd = vRel:Dot(vF)
    local sc = vTarget:ToScreen()
    local x, y = sc.x, sc.y
    local iMargin = 70
    local fArrow

    if fFwd <= 0 or x < iMargin or x > w - iMargin or y < iMargin or y > h - iMargin then
        -- hors champ : le repere glisse sur le bord de l'ecran, dans la direction du lieu
        local dx, dy = vRel:Dot(vR), -vRel:Dot(vU)
        local fLen = math_sqrt(dx * dx + dy * dy)
        if fLen < 0.001 then dx, dy, fLen = 0, 1, 1 end
        dx, dy = dx / fLen, dy / fLen
        local cx, cy = w * 0.5, h * 0.5
        local k = math_min((cx - iMargin) / math_max(math_abs(dx), 0.0001), (cy - iMargin) / math_max(math_abs(dy), 0.0001))
        x, y = cx + dx * k, cy + dy * k
        fArrow = math_atan2(dy, dx)
    end

    -- style "Epure" : icone avec son ombre, textes contoures (outils de la lib Sunset)
    local E = Sunset and Sunset.Epure
    if not E then return end
    local U = E.U

    local iSize = U(40)
    E.Image(mIcon, x - iSize / 2, y - iSize / 2, iSize, iSize, nil, (150 + 105 * fPulse) / 255)

    if fArrow then
        local ax, ay = x + math_cos(fArrow) * U(30), y + math_sin(fArrow) * U(30)
        surface.SetDrawColor(0, 0, 0, 150)
        DrawArrow(ax + 1, ay + 2, fArrow, U(11))
        surface.SetDrawColor(colAccent.r, colAccent.g, colAccent.b, 240)
        DrawArrow(ax, ay, fArrow, U(11))
    end

    -- texte du cote interieur de l'ecran
    local iTextY = y > h - U(120) and (y - iSize / 2 - U(40)) or (y + iSize / 2 + U(2))
    local sPolice = Sunset:CreateFont("Bold", 15)
    E.Texte(sTitre, sPolice, x, iTextY, E.cTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    E.Texte(Meters(fDist) .. " m", sPolice, x, iTextY + U(18), colAccent, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end
SunsetPompier.Meters = Meters

-- Bandeau d'arrivee d'une alerte, style "Epure" : pas de capsule, l'icone qui bat,
-- le titre dans la couleur de l'alerte. Range en haut au centre avec les autres
-- annonces (E.Pile, zone "hc", 6 = alerte de metier).
local function DrawBanner(fNow, w, lp)
    local E = Sunset and Sunset.Epure
    if not E then return end
    local U = E.U
    local t = tBanner
    local a = math_min(1, fBannerUntil - fNow) * math_min(1, (fNow - (t.recu or 0)) / 0.25 + 0.001)
    local sTitle = t.mega and "INCENDIE MAJEUR" or "INCENDIE SIGNALÉ"
    local colAccent = t.mega and colRouge or colOrange
    local sInfo = t.cause .. "  ·  " .. Meters(lp:GetPos():Distance(t.pos)) .. " m"
    local pTitre, pInfo = Sunset:CreateFont("Bold", 22), Sunset:CreateFont("Bold", 16)
    local tw, iw = E.Largeur(sTitle, pTitre), E.Largeur(sInfo, pInfo)
    local hT, hI = U(28), U(22)
    local bh = hT + hI
    local by = E.Pile("hc", "alerte_metier", 6, bh)
    local iIcone = U(40)
    local bx = math.Round((w - (iIcone + U(10) + math_max(tw, iw))) / 2)

    local fPouls = math_abs(math_sin(fNow * (t.mega and 7 or 5)))
    E.Image(matIcon, bx, by + (bh - iIcone) / 2, iIcone, iIcone, nil, a * (0.55 + 0.45 * fPouls))
    local tx = bx + iIcone + U(10)
    E.Texte(sTitle, pTitre, tx, by + hT / 2, colAccent, nil, nil, a)
    E.Texte(sInfo, pInfo, tx, by + hT + hI / 2, E.cTexte, nil, nil, a)
end

hook.Add("HUDPaint", "SunsetPompier:Alertes", function()
    if next(tAlerts) == nil then return end
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() or not SunsetPompier:IsFirefighter(lp) then return end

    local fNow = CurTime()
    local w = ScrW()
    local vMe = lp:GetPos()
    local fHide = C.AlertHideDistance
    local fPulse = math_abs(math_sin(fNow * 3))

    for _, t in pairs(tAlerts) do
        local fDist = vMe:Distance(t.pos)
        if fDist > fHide then
            SunsetPompier.DrawMarker(t.pos, t.cause, fDist, matIcon, t.mega and colRouge or colOrange, fPulse)
        end
    end

    if tBanner and fNow < fBannerUntil then DrawBanner(fNow, w, lp) end
end)

function SunsetPompier:GetAlerts() return tAlerts end
]=])
A("addons/sunseteasy_pompier/lua/","sunseteasy_pompier/cl_eau.lua",[=[
--[[
    SunsetEasyRP - Pompiers
    Client : jet d'eau, tuyau, aides du modele de vue

    Le jet (diffuse) de CHAQUE joueur qui arrose est dessine localement a partir
    de son etat reseau (GetSpraying) et de ses angles de vue : aucun
    message reseau par jet. La trajectoire est recalculee 60 fois/s pour soi,
    30 fois/s pour un joueur proche, 15 fois/s au-dela, et rien au-dela de
    Config.StreamDrawDistance.

    Le tuyau descend du raccord de la lance jusqu'au sol, derriere le porteur,
    et n'y traine que sur Config.HoseGroundLength unites.
]]--

local C = SunsetPompier.Config
local Lances = SunsetPompier.Lances

-- Placement du modele de la lance sur l'os "ValveBiped.base" du modele de vue
-- c_smg1 (calcule a partir de la poignee du SMG, reglable en jeu : pompier_vm)
SunsetPompier.VMPos = SunsetPompier.VMPos or Vector(-1.25, -2.617, -5.008)
SunsetPompier.VMAng = SunsetPompier.VMAng or Angle(-77.521, -90, 180)
-- Points du modele (repere du modele)
SunsetPompier.MUZZLE_LOCAL = Vector(13.342, -1.3, -5.326)
SunsetPompier.HOSE_LOCAL = Vector(-1.616, -1.3, -2.016)
SunsetPompier.HOSE_DIR_LOCAL = Vector(-0.976, 0, 0.216)

local matJet = Material("sunseteasy_pompier/eau_jet")
local matHose = Material("sunseteasy_pompier/tuyau")
local MAT_DROP = Material("particle/water/waterdrop_001a")
local MAT_SPLASH = { Material("effects/splash4"), Material("effects/splash2") }
local MAT_MIST = {}
for i = 1, 9 do MAT_MIST[i] = Material("particle/smokesprites_000" .. i) end

local SND_FLOW = "ambient/water/water_flow_loop1.wav"
local SND_HISS = "ambient/gas/steam_loop1.wav"
local SND_SPLASH = { "ambient/water/water_spray1.wav", "ambient/water/water_spray2.wav", "ambient/water/water_spray3.wav" }

local cvQuality = GetConVar("pompier_qualite")
local QUALITY = { [0] = 0.35, [1] = 0.65, [2] = 1 }

local vGravDrop = Vector(0, 0, -520)
local vGravMist = Vector(0, 0, -60)
local vGravSplash = Vector(0, 0, -300)
local vUp = Vector(0, 0, 1)

local colHalo = Color(200, 220, 255, 70)
local colHose = Color(255, 255, 255, 255)

local math_random, math_Rand, math_min, math_max, math_floor = math.random, math.Rand, math.min, math.max, math.floor

surface.CreateFont("SunsetPompier.HUD", { font = "Roboto", size = 18, weight = 600, extended = true })

-- ---------------------------------------------------------------------------
-- Bout de la lance
-- ---------------------------------------------------------------------------

-- Point du modele de vue (dessine avec son propre FOV) ramene dans le FOV du
-- monde, a partir de ses composantes dans le repere de l'oeil.
local function ViewModelPoint(fF, fR, fU)
    local vs = render.GetViewSetup and render.GetViewSetup()
    local vEye, aEye, fW, fV
    if vs and vs.fov and vs.fovviewmodel then
        vEye, aEye, fW, fV = vs.origin, vs.angles, vs.fov, vs.fovviewmodel
    else
        vEye, aEye, fW, fV = EyePos(), EyeAngles(), LocalPlayer():GetFOV(), 54
    end
    local k = math.tan(math.rad(fW) * 0.5) / math.max(math.tan(math.rad(fV) * 0.5), 0.01)
    return vEye + aEye:Forward() * fF + aEye:Right() * (fR * k) + aEye:Up() * (fU * k)
end

-- Appele par le SWEP en dessinant le modele de vue : memorise le bout de la
-- lance dans le repere de l'oeil (pas de retard quand on tourne la tete)
function SunsetPompier:StoreViewModelMuzzle(w, vMuzzle)
    local vEye, aEye = EyePos(), EyeAngles()
    local vOff = vMuzzle - vEye
    w.fVMF, w.fVMR, w.fVMU = vOff:Dot(aEye:Forward()), vOff:Dot(aEye:Right()), vOff:Dot(aEye:Up())
    w.iVMFrame = FrameNumber()
end

local function GetMuzzle(w, pOwner, bFirstPerson)
    if bFirstPerson and w.iVMFrame and FrameNumber() - w.iVMFrame <= 2 then
        return ViewModelPoint(w.fVMF, w.fVMR, w.fVMU)
    end
    if not bFirstPerson then
        local iAtt = w.iMuzzleAtt
        if iAtt == nil then iAtt = w:LookupAttachment("muzzle") or 0 w.iMuzzleAtt = iAtt end
        if iAtt > 0 then
            local a = w:GetAttachment(iAtt)
            if a then return a.Pos end
        end
    end
    return (SunsetPompier:StreamStart(pOwner))
end

local function IsFirstPerson(pOwner)
    return pOwner == LocalPlayer() and not pOwner:ShouldDrawLocalPlayer()
end

-- ---------------------------------------------------------------------------
-- Particules du jet
-- ---------------------------------------------------------------------------
local function Drop(em, tPath, n, P)
    local i = math_random(math_max(2, math_floor(n * 0.3)), n)
    local a, b = tPath[i - 1], tPath[i]
    local p = em:Add(MAT_DROP, LerpVector(math_random(), a, b))
    if not p then return end
    local vVel = (b - a) * (0.85 / P.dt)
    vVel:Add(VectorRand() * 35)
    p:SetVelocity(vVel)
    p:SetDieTime(math_Rand(0.25, 0.45))
    p:SetStartAlpha(200)
    p:SetEndAlpha(0)
    p:SetStartSize(math_Rand(1.2, 2.2))
    p:SetEndSize(0.6)
    p:SetColor(220, 230, 255)
    p:SetGravity(vGravDrop)
end

local function Mist(em, vFrom, vDir, P)
    local vSpread = VectorRand()
    vSpread:Sub(vDir * vSpread:Dot(vDir))
    local p = em:Add(MAT_MIST[math_random(9)], vFrom + vDir * math_Rand(4, 20))
    if not p then return end
    p:SetVelocity(vDir * math_Rand(450, 750) + vSpread * (math_random() * 750 * (P.cone or 0.3)))
    p:SetDieTime(math_Rand(0.45, 0.8))
    p:SetStartAlpha(45)
    p:SetEndAlpha(0)
    p:SetStartSize(math_Rand(3, 6))
    p:SetEndSize(math_Rand(45, 70))
    p:SetRoll(math_Rand(0, 360))
    p:SetRollDelta(math_Rand(-1, 1))
    p:SetColor(215, 225, 240)
    p:SetAirResistance(220)
    p:SetGravity(vGravMist)
end

local function Splash(em, vHit, vN)
    local p = em:Add(MAT_SPLASH[math_random(2)], vHit + vN * 2)
    if p then
        p:SetVelocity(vN * math_Rand(50, 120) + VectorRand() * 60)
        p:SetDieTime(math_Rand(0.3, 0.55))
        p:SetStartAlpha(140)
        p:SetEndAlpha(0)
        p:SetStartSize(math_Rand(3, 6))
        p:SetEndSize(math_Rand(18, 30))
        p:SetRoll(math_Rand(0, 360))
        p:SetRollDelta(math_Rand(-2, 2))
        p:SetColor(230, 235, 245)
        p:SetAirResistance(30)
        p:SetGravity(vGravSplash)
    end
    if math_random() < 0.5 then
        local d = em:Add(MAT_DROP, vHit + vN * 2)
        if d then
            d:SetVelocity(vN * math_Rand(80, 180) + VectorRand() * 90)
            d:SetDieTime(math_Rand(0.4, 0.7))
            d:SetStartAlpha(200)
            d:SetEndAlpha(0)
            d:SetStartSize(math_Rand(1, 2))
            d:SetEndSize(0.5)
            d:SetColor(220, 230, 255)
            d:SetGravity(vGravDrop)
        end
    end
end

local function Particles(w, pOwner, fDt, fNow, d2)
    if d2 > 2500 * 2500 then return end
    local tPath, n = w.tPath, w.nPath
    if not tPath or not n or n < 2 then return end

    local em = w.emitter
    if not em then
        em = ParticleEmitter(pOwner:GetPos(), false)
        if not em then return end
        w.emitter = em
    end
    em:SetPos(tPath[math_floor((n + 1) / 2)])

    local fQ = QUALITY[cvQuality and cvQuality:GetInt() or 2] or 1
    local fRate = fDt * fQ * (d2 < 1000 * 1000 and 1 or 0.45)
    local P = C.Jet

    local vMz = GetMuzzle(w, pOwner, IsFirstPerson(pOwner))
    w.aMist = (w.aMist or 0) + 45 * fRate
    while w.aMist >= 1 do w.aMist = w.aMist - 1 Mist(em, vMz, w.vDir, P) end
    w.aDrop = (w.aDrop or 0) + 20 * fRate
    while w.aDrop >= 1 do w.aDrop = w.aDrop - 1 Drop(em, tPath, n, P) end

    if w.bHit then
        local vHit = tPath[n]
        w.aSplash = (w.aSplash or 0) + 18 * fRate
        while w.aSplash >= 1 do w.aSplash = w.aSplash - 1 Splash(em, vHit, w.vHitN) end
        if fNow >= (w.fNextSplashSnd or 0) and d2 < 1800 * 1800 then
            w.fNextSplashSnd = fNow + math_Rand(0.3, 0.45)
            sound.Play(SND_SPLASH[math_random(3)], vHit, 70, math_random(90, 110), 0.6)
        end
    end
end

-- ---------------------------------------------------------------------------
-- Sons de la lance
-- ---------------------------------------------------------------------------
local function Sounds(w, bSpray)
    if bSpray then
        if not w.sndFlow then
            w.sndFlow = CreateSound(w, SND_FLOW)
            w.sndFlow:SetSoundLevel(72)
        end
        if not w.sndHiss then
            w.sndHiss = CreateSound(w, SND_HISS)
            w.sndHiss:SetSoundLevel(68)
        end
        if not w.sndFlow:IsPlaying() or not w.sndHiss:IsPlaying() then
            w.sndFlow:PlayEx(0.55, 150)
            w.sndHiss:PlayEx(0.45, 95)
        end
    else
        if w.sndFlow and w.sndFlow:IsPlaying() then w.sndFlow:FadeOut(0.2) end
        if w.sndHiss and w.sndHiss:IsPlaying() then w.sndHiss:FadeOut(0.2) end
    end
end

function SunsetPompier:StopLanceEffects(w)
    if w.sndFlow then w.sndFlow:Stop() w.sndFlow = nil end
    if w.sndHiss then w.sndHiss:Stop() w.sndHiss = nil end
    if w.emitter then w.emitter:Finish() w.emitter = nil end
end

-- ---------------------------------------------------------------------------
-- Boucle : etat, trajectoires, particules, sons
-- ---------------------------------------------------------------------------
hook.Add("Think", "SunsetPompier:Eau", function()
    if next(Lances) == nil then return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local vEye = EyePos()
    local fNow = CurTime()
    local fDt = math_min(FrameTime(), 0.1)
    local fStream2 = C.StreamDrawDistance * C.StreamDrawDistance
    local fHose2 = C.HoseDrawDistance * C.HoseDrawDistance

    for w in pairs(Lances) do
        if not IsValid(w) then
            Lances[w] = nil
        else
            local pOwner = w:GetOwner()
            local bActive = IsValid(pOwner) and not w:IsDormant() and pOwner:Alive() and pOwner:GetActiveWeapon() == w
            local d2 = bActive and vEye:DistToSqr(pOwner:GetPos()) or math.huge
            local bSpray = bActive and w:GetSpraying() and d2 < fStream2

            w.bDrawStream = bSpray
            w.bDrawHose = bActive and C.DrawHose and d2 < fHose2
            Sounds(w, bSpray)

            if bSpray then
                if fNow >= (w.fNextPath or 0) then
                    w.fNextPath = fNow + (pOwner == lp and 1 / 60 or (d2 < 1500 * 1500 and 1 / 30 or 1 / 15))
                    local vOrigin, vDir = SunsetPompier:StreamStart(pOwner)
                    w.tPath = w.tPath or {}
                    w.nPath, w.bHit, w.vHitN = SunsetPompier:WaterPath(vOrigin, vDir, pOwner, w.tPath)
                    w.vDir = vDir
                end
                if fDt > 0 then Particles(w, pOwner, fDt, fNow, d2) end
                w.fLastSpray = fNow
            elseif w.emitter and fNow - (w.fLastSpray or 0) > 3 then
                w.emitter:Finish()
                w.emitter = nil
            end
        end
    end
end)

-- ---------------------------------------------------------------------------
-- Dessin du jet
-- ---------------------------------------------------------------------------
local function DrawFogCone(w, vMz)
    local vDir = w.vDir
    if not vDir then return end
    local fScroll = CurTime() * 6
    render.SetMaterial(matJet)
    render.StartBeam(3)
    colHalo.a = 60 render.AddBeam(vMz, 3, -fScroll, colHalo)
    colHalo.a = 35 render.AddBeam(vMz + vDir * 25, 16, 0.4 - fScroll, colHalo)
    colHalo.a = 0 render.AddBeam(vMz + vDir * 60, 34, 0.9 - fScroll, colHalo)
    render.EndBeam()
end

hook.Add("PostDrawTranslucentRenderables", "SunsetPompier:Eau", function(bDepth, bSky)
    if bDepth or bSky or next(Lances) == nil then return end
    for w in pairs(Lances) do
        if IsValid(w) and w.bDrawStream and w.nPath and w.nPath >= 2 then
            local pOwner = w:GetOwner()
            if IsValid(pOwner) then
                local vMz = GetMuzzle(w, pOwner, IsFirstPerson(pOwner))
                DrawFogCone(w, vMz)
            end
        end
    end
end)

-- ---------------------------------------------------------------------------
-- Dessin du tuyau
-- ---------------------------------------------------------------------------
local tHose = {}
local tHoseRes = {}
local tHoseTrace = { mask = MASK_SOLID_BRUSHONLY, output = tHoseRes }

local function Bezier(t, a, b, c, d, v)
    local u = 1 - t
    local k0, k1, k2, k3 = u * u * u, 3 * u * u * t, 3 * u * t * t, t * t * t
    v:SetUnpacked(a.x * k0 + b.x * k1 + c.x * k2 + d.x * k3,
                  a.y * k0 + b.y * k1 + c.y * k2 + d.y * k3,
                  a.z * k0 + b.z * k1 + c.z * k2 + d.z * k3)
end

local function HoseColor(vPos)
    local lc = render.GetLightColor(vPos)
    colHose.r = math_min(255, 60 + lc.x * 300)
    colHose.g = math_min(255, 60 + lc.y * 300)
    colHose.b = math_min(255, 60 + lc.z * 300)
    return colHose
end

local function DrawBeamList(n, fWidth, col)
    render.SetMaterial(matHose)
    render.StartBeam(n)
    local s = 0
    for i = 1, n do
        if i > 1 then s = s + tHose[i]:Distance(tHose[i - 1]) end
        render.AddBeam(tHose[i], fWidth, s / 8, col)
    end
    render.EndBeam()
end

local function HosePoint(i)
    local v = tHose[i]
    if not v then v = Vector() tHose[i] = v end
    return v
end

-- Tuyau du monde : du raccord de la lance jusqu'au sol derriere les pieds, puis
-- un court bout qui traine (Config.HoseGroundLength)
-- SUNSET PERF 22/12/2026 : les deux points au sol sont gardes sur l'arme et recalcules seulement si le
-- porteur a bouge ou tourne (avant : 2 traces et 2 tables par image, meme a l'arret). Ne pas modifier
-- les vecteurs rendus.
local function AuSol(v)
    tHoseTrace.start = v + vUp * 30
    tHoseTrace.endpos = v - vUp * 60
    util.TraceLine(tHoseTrace)
    if tHoseRes.Hit and not tHoseRes.StartSolid then return tHoseRes.HitPos + vUp * 1.2 end
    return v
end

local function PointsAuSol(w, pOwner, vFeet, vBack, fTail)
    local t = w.tHoseSol
    if not t then t = {} w.tHoseSol = t end
    if t.feet ~= vFeet or t.back ~= vBack or t.tail ~= fTail then
        t.feet, t.back, t.tail = vFeet, vBack, fTail
        local vRight = pOwner:GetRight()
        -- point de contact au sol, un peu derriere et a droite des pieds
        t.ground = AuSol(vFeet + vBack * 18 + vRight * 7)
        t.fin = fTail > 1 and AuSol(t.ground + vBack * fTail + vRight * (fTail * 0.25)) or nil
    end
    return t.ground, t.fin
end

local function DrawHoseWorld(w, pOwner, bFromFeet)
    local vFeet = pOwner:GetPos()
    local vBack = pOwner:GetForward()
    vBack.z = 0
    vBack:Normalize()
    vBack:Mul(-1)

    local fTail = C.HoseGroundLength or 0
    local vGround, vEnd = PointsAuSol(w, pOwner, vFeet, vBack, fTail)

    local n = 0
    if not bFromFeet then
        local iAtt = w.iHoseAtt
        if iAtt == nil then iAtt = w:LookupAttachment("tuyau") or 0 w.iHoseAtt = iAtt end
        local a = iAtt > 0 and w:GetAttachment(iAtt)
        if not a then return end
        local vStart, vOut = a.Pos, a.Ang:Forward()
        local b = vStart + vOut * 14
        local c = vGround + vUp * 22 - vBack * 2
        for i = 0, 8 do
            n = n + 1
            Bezier(i / 8, vStart, b, c, vGround, HosePoint(n))
        end
    else
        n = n + 1
        HosePoint(n):Set(vGround)
    end

    if vEnd then
        n = n + 1
        HosePoint(n):SetUnpacked((vGround.x + vEnd.x) * 0.5, (vGround.y + vEnd.y) * 0.5, (vGround.z + vEnd.z) * 0.5)
        n = n + 1
        HosePoint(n):Set(vEnd)
    end
    if n < 2 then return end
    DrawBeamList(n, 2.4, HoseColor(vGround + vUp * 20))
end

hook.Add("PostDrawOpaqueRenderables", "SunsetPompier:Tuyau", function(bDepth, bSky)
    if bDepth or bSky or next(Lances) == nil then return end
    for w in pairs(Lances) do
        if IsValid(w) and w.bDrawHose then
            local pOwner = w:GetOwner()
            if IsValid(pOwner) then DrawHoseWorld(w, pOwner, IsFirstPerson(pOwner)) end
        end
    end
end)

-- Tuyau en premiere personne : part du raccord et plonge hors de l'ecran.
-- Dessine pendant le rendu du modele de vue, donc dans son repere.
function SunsetPompier:DrawHoseViewModel(cModel)
    if not C.DrawHose then return end
    local vStart = cModel:LocalToWorld(SunsetPompier.HOSE_LOCAL)
    local vOut = cModel:LocalToWorld(SunsetPompier.HOSE_LOCAL + SunsetPompier.HOSE_DIR_LOCAL) - vStart
    local aEye = EyeAngles()
    local vDown = -aEye:Up() * 0.5 - vUp * 0.5
    local b = vStart + vOut * 10
    local c = vStart + vOut * 18 + vDown * 24
    local d = vStart + vOut * 12 - aEye:Forward() * 4 + vDown * 75
    for i = 0, 7 do Bezier(i / 7, vStart, b, c, d, HosePoint(i + 1)) end
    DrawBeamList(8, 2.4, HoseColor(vStart))
end

-- ---------------------------------------------------------------------------
-- Modele de vue : le SMG est masque en ecrasant son os. Filet de securite :
-- si une autre arme utilise le meme modele de vue, on remet l'os a sa taille.
-- ---------------------------------------------------------------------------
local vOne = Vector(1, 1, 1)
hook.Add("PreDrawViewModel", "SunsetPompier:ResetVM", function(vm, pPlayer, wep)
    if vm.SunsetPompierBone and not (IsValid(wep) and wep:GetClass() == SunsetPompier.LANCE_CLASS) then
        vm:ManipulateBoneScale(vm.SunsetPompierBone, vOne)
        vm.SunsetPompierBone = nil
    end
end)

-- Reglage en jeu du placement de la lance en premiere personne
concommand.Add("pompier_vm", function(_, _, tArgs)
    local n = tonumber
    if #tArgs >= 3 then
        SunsetPompier.VMPos = Vector(n(tArgs[1]) or 0, n(tArgs[2]) or 0, n(tArgs[3]) or 0)
    end
    if #tArgs >= 6 then
        SunsetPompier.VMAng = Angle(n(tArgs[4]) or 0, n(tArgs[5]) or 0, n(tArgs[6]) or 0)
    end
    local p, a = SunsetPompier.VMPos, SunsetPompier.VMAng
    print(string.format("pompier_vm %.3f %.3f %.3f %.3f %.3f %.3f", p.x, p.y, p.z, a.p, a.y, a.r))
end)
]=])
A("addons/sunseteasy_pompier/lua/","sunseteasy_pompier/cl_feu.lua",[=[
--[[
    SunsetEasyRP - Pompiers
    Client : rendu des foyers

    Tout est dessine avec des particules Lua et les textures HL2 fournies avec
    GMod (flammes, braises, fumee, vapeur). Pour tenir a 100 joueurs :
      - niveau de detail par distance, recalcule toutes les 0,2 s seulement ;
      - budget global de particules (Config.ParticleBudget), reparti entre les
        foyers visibles ; un foyer hors champ emet 3 fois moins ;
      - au-dela de FireDrawDistance on ne garde que la colonne de fumee ;
      - lumieres dynamiques et sons limites aux foyers les plus proches ;
      - convar client "pompier_qualite" (0 bas, 1 moyen, 2 haut) pour les petites machines.
]]--

local C = SunsetPompier.Config
local FireRadius, FireHeight = SunsetPompier.FireRadius, SunsetPompier.FireHeight

local Fires = {}
SunsetPompier.ClientFires = Fires
local iFireCount = 0

-- nom de l'attaquant des brulures (fil des morts)
if language and language.Add then language.Add("sunseteasy_incendie", "Incendie") end

local cvQuality = CreateClientConVar("pompier_qualite", "2", true, false,
    "Qualite des effets de feu : 0 bas, 1 moyen, 2 haut", 0, 2)
local QUALITY = { [0] = 0.35, [1] = 0.65, [2] = 1 }
local LIGHTS = { [0] = 0, [1] = 1, [2] = C.MaxLights }

-- Textures HL2 (presentes chez tous les joueurs)
local MAT_FLAME = {}
for i = 1, 5 do MAT_FLAME[i] = Material("particles/flamelet" .. i) end
local MAT_SMOKE = {}
for i = 1, 9 do MAT_SMOKE[i] = Material("particle/smokesprites_000" .. i) end
local MAT_CLOUD = { Material("effects/fire_cloud1"), Material("effects/fire_cloud2") }
local MAT_EMBER = Material("particle/particle_glow_04_additive")

local SND_FIRE = "ambient/fire/fire_med_loop1.wav"
local SND_FIRE_BIG = "ambient/fire/fire_big_loop1.wav"
local SND_SIZZLE = {
    "ambient/levels/canals/toxic_slime_sizzle1.wav", "ambient/levels/canals/toxic_slime_sizzle2.wav",
    "ambient/levels/canals/toxic_slime_sizzle3.wav", "ambient/levels/canals/toxic_slime_sizzle4.wav",
}
local SOUND_PROXY = "models/hunter/blocks/cube025x025x025.mdl"

local vFlameGravity = Vector(0, 0, 60)
local vEmberGravity = Vector(0, 0, -15)
local vSmokeGravity = Vector(0, 0, 18)
local vSteamGravity = Vector(0, 0, 40)
local vWind = Vector(0, 0, 0)

local math_random, math_Rand, math_sqrt, math_min, math_max = math.random, math.Rand, math.sqrt, math.min, math.max
local math_cos, math_sin, math_floor = math.cos, math.sin, math.floor

local LIGHT_BASE = 9100           -- index des DynamicLight (hors plage des entites)
local fBudgetScale, fSmokeScale = 1, 1

-- SUNSET PERF 30/10/2026 : capture joueur du 30/10 15h17 : 18 a 38 FPS pres du feu en ville (environ 100
-- ailleurs), alors que le Lua du feu ne coute que 0,04 ms par image : c'est la carte graphique qui
-- redessine les memes pixels a travers des centaines de grosses particules translucides (fumee jusqu'a
-- ~200 unites de large et 4 a 7 s de vie, flammes, vapeur), plus 3 lumieres dynamiques.
-- 1) Fumee : budget global ramene a SMOKE_BUDGET (au lieu de C.SmokeBudget = 150) ; quand le budget
--    reduit la fumee, chaque nuage est un peu plus opaque (SmokeAlphaComp) : la colonne garde son aspect
--    avec moins de couches empilees.
-- 2) Qualite adaptative (fAdapt, de ADAPT_MIN a 1) : si l'image moyenne depasse ADAPT_LENT pendant
--    qu'un foyer est proche, flammes / halos / braises / vapeur / fumee / lumieres baissent pas a pas ;
--    elles remontent quand l'image repasse sous ADAPT_RAPIDE. Un PC qui tient le coup garde le feu
--    comme avant (fAdapt reste a 1).
local SMOKE_BUDGET = math_min(C.SmokeBudget, 60)
local ADAPT_MIN, ADAPT_LENT, ADAPT_RAPIDE = 0.3, 0.025, 0.018   -- secondes par image (40 / 55 FPS)
local fAdapt, fImageMoy, fProchainAdapt, fRapideDepuis = 1, 0.016, 0, 0
local fSmokeAlphaComp = 1
local tSorted, nSorted = {}, 0    -- foyers tries par distance (lumieres, sons)
local tLit = {}

-- ---------------------------------------------------------------------------
-- Creation / destruction cote client
-- ---------------------------------------------------------------------------
local function Tangents(vN)
    local vRef = math.abs(vN.z) < 0.9 and Vector(0, 0, 1) or Vector(1, 0, 0)
    local t1 = vN:Cross(vRef) t1:Normalize()
    local t2 = vN:Cross(t1) t2:Normalize()
    return t1, t2
end

local function NewFire(id, vPos, vN, iLevel, bWet)
    local t1, t2 = Tangents(vN)
    local f = {
        id = id, pos = vPos, normal = vN, t1 = t1, t2 = t2,
        level = iLevel, cur = math_max(iLevel * 0.3, 4),   -- demarre petit : effet d'embrasement
        wetT = bWet and CurTime() or -10,
        seed = math_Rand(0, 100), lod = 0, dist = math.huge, inView = true, shade = 1,
        aF = math_random(), aG = 0, aE = 0, aS = math_random(), aW = 0, nextSizzle = 0,
        base = vPos + vN * 2,
        vLight = vPos + vN * 14 + Vector(0, 0, 18),
    }
    return f
end

local function ReleaseSound(f)
    local s = f.soundSlot
    if s then
        if s.patch then s.patch:FadeOut(0.4) end
        s.fire = nil
        f.soundSlot = nil
    end
end

local function DestroyFire(f)
    if f.emitter then f.emitter:Finish() f.emitter = nil end
    ReleaseSound(f)
    if Fires[f.id] == f then
        Fires[f.id] = nil
        iFireCount = iFireCount - 1
    end
end

-- ---------------------------------------------------------------------------
-- Particules
-- ---------------------------------------------------------------------------
-- SUNSET PERF 22/12/2026 : deux vecteurs de travail reutilises (jusqu'a ~900 particules par seconde, 2 vecteurs
-- neufs chacune) : l'emetteur et SetVelocity recopient la valeur. Ne jamais garder celui de RandInDisk.
local vPosTmp, vVelTmp = Vector(), Vector()

local function RandInDisk(f, fR)
    local a = math_random() * 6.2832
    local d = math_sqrt(math_random()) * fR
    local c, s = math_cos(a) * d, math_sin(a) * d
    local b, t1, t2 = f.base, f.t1, f.t2
    vPosTmp:SetUnpacked(b.x + t1.x * c + t2.x * s, b.y + t1.y * c + t2.y * s, b.z + t1.z * c + t2.z * s)
    return vPosTmp
end

local function Flame(em, f, r, h, fSize)
    local p = em:Add(MAT_FLAME[math_random(5)], RandInDisk(f, r * 0.55))
    if not p then return end
    vVelTmp:SetUnpacked(math_Rand(-10, 10), math_Rand(-10, 10), h * math_Rand(0.65, 1.05))
    p:SetVelocity(vVelTmp)
    p:SetDieTime(math_Rand(0.5, 0.85))
    p:SetStartAlpha(math_random(190, 255))
    p:SetEndAlpha(0)
    p:SetStartSize(r * math_Rand(0.45, 0.75) * fSize)
    p:SetEndSize(r * math_Rand(0.08, 0.2) * fSize)
    p:SetRoll(math_Rand(0, 360))
    p:SetRollDelta(math_Rand(-2, 2))
    local g = math_random(215, 250)
    p:SetColor(255, g, g - 50)
    p:SetAirResistance(35)
    p:SetGravity(vFlameGravity)
end

local function Glow(em, f, r)
    local p = em:Add(MAT_CLOUD[math_random(2)], RandInDisk(f, r * 0.3))
    if not p then return end
    vVelTmp:SetUnpacked(0, 0, math_Rand(10, 25))
    p:SetVelocity(vVelTmp)
    p:SetDieTime(math_Rand(0.7, 1.1))
    p:SetStartAlpha(55)
    p:SetEndAlpha(0)
    p:SetStartSize(r * 0.9)
    p:SetEndSize(r * 1.3)
    p:SetRoll(math_Rand(0, 360))
    p:SetRollDelta(math_Rand(-0.5, 0.5))
    p:SetColor(255, 180, 120)
end

local function Ember(em, f, r, h)
    local v = RandInDisk(f, r * 0.5)
    v.z = v.z + h * 0.2
    local p = em:Add(MAT_EMBER, v)
    if not p then return end
    vVelTmp:SetUnpacked(math_Rand(-35, 35), math_Rand(-35, 35), math_Rand(90, 220))
    p:SetVelocity(vVelTmp)
    p:SetDieTime(math_Rand(1.2, 2.6))
    p:SetStartAlpha(255)
    p:SetEndAlpha(0)
    p:SetStartSize(math_Rand(1.2, 2.4))
    p:SetEndSize(0)
    p:SetColor(255, math_random(120, 170), 40)
    p:SetAirResistance(70)
    p:SetGravity(vEmberGravity)
end

local function Smoke(em, f, r, h, bFar)
    local v = RandInDisk(f, r * 0.3)
    v.z = v.z + h * 0.7
    local p = em:Add(MAT_SMOKE[math_random(9)], v)
    if not p then return end
    local L = f.cur
    vVelTmp:SetUnpacked(vWind.x * math_Rand(0.6, 1.2), vWind.y * math_Rand(0.6, 1.2), math_Rand(45, 85))
    p:SetVelocity(vVelTmp)
    p:SetDieTime(math_Rand(4, 7) * (bFar and 1.3 or 1))
    local g = math_floor((62 - L * 0.32) * f.shade)          -- plus noire pour un gros feu, assombrie la nuit
    p:SetColor(g, g, g)
    p:SetStartAlpha(math_min(255, (math_random(70, 110) + L * 0.4) * fSmokeAlphaComp))
    p:SetEndAlpha(0)
    p:SetStartSize(r * math_Rand(0.6, 0.9))
    p:SetEndSize(r * math_Rand(2.6, 3.6) * (bFar and 1.3 or 1))
    p:SetRoll(math_Rand(0, 360))
    p:SetRollDelta(math_Rand(-0.4, 0.4))
    p:SetAirResistance(12)
    p:SetGravity(vSmokeGravity)
end

local function Steam(em, f, r, fScale)
    local p = em:Add(MAT_SMOKE[math_random(9)], RandInDisk(f, r * 0.6))
    if not p then return end
    vVelTmp:SetUnpacked(math_Rand(-20, 20), math_Rand(-20, 20), math_Rand(90, 160))
    p:SetVelocity(vVelTmp)
    p:SetDieTime(math_Rand(1.0, 2.0) * fScale)
    local g = math_floor(225 * math_max(f.shade, 0.35))
    p:SetColor(g, g, g)
    p:SetStartAlpha(70)
    p:SetEndAlpha(0)
    p:SetStartSize(r * 0.35 * fScale)
    p:SetEndSize(r * math_Rand(1.6, 2.4) * fScale)
    p:SetRoll(math_Rand(0, 360))
    p:SetRollDelta(math_Rand(-1, 1))
    p:SetAirResistance(40)
    p:SetGravity(vSteamGravity)
end

-- Grand nuage de vapeur quand un foyer est eteint par l'eau
local function SteamBurst(f)
    if f.dist > 3000 * 3000 then return end
    local em = f.emitter or ParticleEmitter(f.pos, false)
    if not em then return end
    local r = FireRadius(math_max(f.cur, 30))
    for _ = 1, 10 do Steam(em, f, r, 1.5) end
    if not f.emitter then em:Finish() end
    if f.dist < 1500 * 1500 then
        sound.Play(SND_SIZZLE[math_random(4)], f.vLight, 72, math_random(85, 100), 0.8)
    end
end

-- ---------------------------------------------------------------------------
-- Emission d'un foyer pour cette image
-- ---------------------------------------------------------------------------
local iSizzleBudget, fSizzleRefill = 5, 0

local function Emit(f, fDt, fNow, fQuality)
    local em = f.emitter
    if not em then
        em = ParticleEmitter(f.pos, false)
        if not em then return end
        f.emitter = em
    end

    local L = f.cur
    local r, h = FireRadius(L), FireHeight(L)
    local fVis = f.inView and 1 or 0.3
    local lod = f.lod

    if lod >= 2 then
        local bNear = lod == 3
        -- flammes : moins nombreuses mais plus grosses de loin
        f.aF = f.aF + (10 + 0.26 * L) * fDt * fBudgetScale * fVis * (bNear and 1 or 0.35)
        local n = 0
        while f.aF >= 1 and n < 6 do
            f.aF = f.aF - 1
            n = n + 1
            Flame(em, f, r, h, bNear and 1 or 1.6)
        end
        if f.aF > 1 then f.aF = 1 end

        f.aG = f.aG + (1.5 + 0.025 * L) * fDt * fBudgetScale * fVis
        if f.aG >= 1 then f.aG = f.aG - 1 Glow(em, f, r) end

        if bNear then
            f.aE = f.aE + (1.5 + 0.07 * L) * fDt * fBudgetScale * fVis
            if f.aE >= 1 then f.aE = f.aE - 1 Ember(em, f, r, h) end

            -- vapeur et gresillement tant que le foyer est arrose
            if fNow - f.wetT < 0.9 then
                f.aW = f.aW + 12 * fDt * fQuality * fAdapt
                while f.aW >= 1 do f.aW = f.aW - 1 Steam(em, f, r, 1) end
                if fNow >= f.nextSizzle and iSizzleBudget > 0 and f.dist < 1200 * 1200 then
                    f.nextSizzle = fNow + math_Rand(0.9, 1.6)
                    iSizzleBudget = iSizzleBudget - 1
                    sound.Play(SND_SIZZLE[math_random(4)], f.vLight, 68, math_random(90, 115), 0.5)
                end
            end
        end
    end

    -- fumee : visible de loin, c'est elle qui signale l'incendie
    f.aS = f.aS + (0.8 + 0.028 * L) * fDt * fSmokeScale * (lod == 1 and 0.6 or 1)
    if f.aS >= 1 then
        f.aS = f.aS - 1
        Smoke(em, f, r, h, lod <= 2)
    end
end

-- ---------------------------------------------------------------------------
-- Sons : quelques emplacements reutilises, attribues aux foyers les plus proches
-- ---------------------------------------------------------------------------
local tSlots = {}

local function StopAllSounds()
    for i, s in pairs(tSlots) do
        if s.patch then s.patch:Stop() end
        if IsValid(s.ent) then s.ent:Remove() end
        if s.fire then s.fire.soundSlot = nil end
        tSlots[i] = nil
    end
end

local function AssignSounds()
    local iMax = C.MaxSounds
    local tWant = {}
    for i = 1, math_min(nSorted, iMax) do
        local f = tSorted[i]
        if f.dist < 1500 * 1500 then tWant[f] = true end
    end

    for i = 1, iMax do
        local s = tSlots[i]
        if s and s.fire and not tWant[s.fire] then
            ReleaseSound(s.fire)
        end
    end

    for f in pairs(tWant) do
        if not f.soundSlot then
            for i = 1, iMax do
                local s = tSlots[i]
                if not s then s = {} tSlots[i] = s end
                if not s.fire then
                    if not IsValid(s.ent) then
                        s.ent = ClientsideModel(SOUND_PROXY, RENDERGROUP_OTHER)
                        s.patch = nil
                        if IsValid(s.ent) then s.ent:SetNoDraw(true) end
                    end
                    if IsValid(s.ent) then
                        s.ent:SetPos(f.vLight)
                        local bBig = f.level >= 70
                        if not s.patch or s.big ~= bBig then
                            if s.patch then s.patch:Stop() end
                            s.patch = CreateSound(s.ent, bBig and SND_FIRE_BIG or SND_FIRE)
                            s.patch:SetSoundLevel(bBig and 80 or 75)
                            s.big = bBig
                        end
                        if not s.patch:IsPlaying() then s.patch:PlayEx(0.05, 96 + i * 3) end
                        s.fire = f
                        f.soundSlot = s
                    end
                    break
                end
            end
        end
    end

    for i = 1, iMax do
        local s = tSlots[i]
        if s and s.fire and s.patch then
            s.patch:ChangeVolume(math.Clamp(0.3 + s.fire.cur * 0.007, 0.3, 1), 0.4)
        end
    end
end

-- ---------------------------------------------------------------------------
-- Niveau de detail (toutes les 0,2 s)
-- ---------------------------------------------------------------------------
local function SortByDist(a, b) return a.dist < b.dist end

local function UpdateLOD()
    local vEye, vFwd = EyePos(), EyeVector()
    local ex, ey, ez = vEye.x, vEye.y, vEye.z
    local fQ = QUALITY[cvQuality:GetInt()] or 1
    local fDrawF2, fDrawS2, fNear2 = C.FireDrawDistance ^ 2, C.SmokeDrawDistance ^ 2, 2500 * 2500
    local fDemand, fSmokeDemand = 0, 0
    nSorted = 0

    for _, f in pairs(Fires) do
        local p = f.pos
        local dx, dy, dz = p.x - ex, p.y - ey, p.z - ez
        local d2 = dx * dx + dy * dy + dz * dz
        f.dist = d2

        local lod
        if d2 > fDrawS2 then lod = 0
        elseif d2 > fDrawF2 then lod = 1
        elseif d2 > fNear2 then lod = 2
        else lod = 3 end
        f.lod = lod

        local d = math_sqrt(d2)
        f.inView = d < 350 or (dx * vFwd.x + dy * vFwd.y + dz * vFwd.z) / d > -0.25

        if lod == 0 then
            if f.emitter then f.emitter:Finish() f.emitter = nil end
        else
            if lod >= 2 then
                fDemand = fDemand + (10 + 0.26 * f.cur) * (f.inView and 1 or 0.3) * (lod == 2 and 0.35 or 1)
            end
            fSmokeDemand = fSmokeDemand + (0.8 + 0.028 * f.cur) * (lod == 1 and 0.6 or 1)
            -- eclairage ambiant : la fumee ne doit pas briller en pleine nuit
            local lc = render.GetLightColor(f.vLight)
            f.shade = math.Clamp(0.25 + (lc.x + lc.y + lc.z) * 0.6, 0.25, 1)
        end

        nSorted = nSorted + 1
        tSorted[nSorted] = f
    end
    for i = nSorted + 1, #tSorted do tSorted[i] = nil end

    fBudgetScale = math_min(1, C.ParticleBudget * fQ / math_max(fDemand, 1)) * fAdapt
    fSmokeScale = math_min(1, SMOKE_BUDGET * fQ / math_max(fSmokeDemand, 0.1)) * fAdapt
    -- moins de nuages -> chacun un peu plus opaque (au plus x1,6), pour garder une colonne aussi dense
    fSmokeAlphaComp = math_min(1.6, 1 / math_sqrt(math_max(fSmokeScale, 0.01)))

    table.sort(tSorted, SortByDist)

    -- lumieres : les plus proches, visibles ou tout pres
    local iMax = LIGHTS[cvQuality:GetInt()] or C.MaxLights
    if fAdapt < 1 then iMax = math_floor(iMax * fAdapt + 0.5) end -- 3 lumieres -> 2 puis 1 si ca rame
    local n = 0
    for i = 1, nSorted do
        if n >= iMax then break end
        local f = tSorted[i]
        if f.dist > 2500 * 2500 then break end
        if f.inView or f.dist < 600 * 600 then
            n = n + 1
            tLit[n] = f
        end
    end
    for i = n + 1, #tLit do tLit[i] = nil end

    AssignSounds()
end

local function UpdateLights(fNow)
    for i = 1, #tLit do
        local f = tLit[i]
        if Fires[f.id] == f then
            local dl = DynamicLight(LIGHT_BASE + i)
            if dl then
                local L = f.cur
                local fl = math_sin(fNow * 13 + f.seed) * 0.18 + math_sin(fNow * 31 + f.seed * 3) * 0.12
                dl.pos = f.vLight
                dl.r, dl.g, dl.b = 255, 120 + math_floor(fl * 40), 35
                dl.brightness = (1.2 + L * 0.018) * (1 + fl)
                dl.decay = 2000
                dl.size = 160 + L * 3.4
                dl.dietime = fNow + 0.15
            end
        end
    end
end

-- ---------------------------------------------------------------------------
-- Boucle
-- ---------------------------------------------------------------------------
local fNextLOD = 0
local bSoundsActive = false

hook.Add("Think", "SunsetPompier:Feux", function()
    if iFireCount == 0 then
        if bSoundsActive then StopAllSounds() bSoundsActive = false end
        return
    end
    bSoundsActive = true

    local fNow = CurTime()
    local fDt = math_min(FrameTime(), 0.1)
    if fDt <= 0 then return end   -- jeu en pause

    vWind:SetUnpacked(math_cos(fNow * 0.05) * 22, math_sin(fNow * 0.037) * 22, 0)
    if fNow >= fSizzleRefill then fSizzleRefill = fNow + 1 iSizzleBudget = 5 end

    -- SUNSET PERF 30/10/2026 : qualite adaptative (voir fAdapt en haut). Image moyenne lissee ; un pas
    -- toutes les 0,5 s : -15 % si ca rame avec un foyer proche (lod 2 ou 3) ; +5 % seulement apres 3 s
    -- d'images rapides (la fumee deja emise met plusieurs secondes a disparaitre : remonter trop vite
    -- ferait pomper la qualite). Sans foyer proche : +10 % par pas, retour a 1.
    local fReel = RealFrameTime()
    if fReel > 0 and fReel < 1 then fImageMoy = fImageMoy + (fReel - fImageMoy) * 0.05 end
    local fReelNow = RealTime()
    if fReelNow >= fProchainAdapt then
        fProchainAdapt = fReelNow + 0.5
        local bProche = tSorted[1] ~= nil and tSorted[1].lod >= 2
        if not bProche then
            fAdapt = math_min(1, fAdapt + 0.1)
            fRapideDepuis = fReelNow
        elseif fImageMoy > ADAPT_LENT then
            fAdapt = math_max(ADAPT_MIN, fAdapt * 0.85)
            fRapideDepuis = fReelNow
        elseif fImageMoy >= ADAPT_RAPIDE then
            fRapideDepuis = fReelNow
        elseif fReelNow - fRapideDepuis >= 3 then
            fAdapt = math_min(1, fAdapt + 0.05)
        end
    end

    if fNow >= fNextLOD then
        fNextLOD = fNow + 0.2
        UpdateLOD()
    end

    local fQ = QUALITY[cvQuality:GetInt()] or 1
    for _, f in pairs(Fires) do
        -- l'intensite affichee rejoint doucement celle recue du serveur
        local fTarget = f.level
        if f.cur < fTarget then f.cur = math_min(fTarget, f.cur + fDt * 20)
        elseif f.cur > fTarget then f.cur = math_max(fTarget, f.cur - fDt * 30) end

        if f.lod > 0 then Emit(f, fDt, fNow, fQ) end
    end

    UpdateLights(fNow)
end)

-- ---------------------------------------------------------------------------
-- Reseau
-- ---------------------------------------------------------------------------
net.Receive("SunsetPompier:Feux", function()
    if net.ReadBool() then
        for _, f in pairs(Fires) do DestroyFire(f) end
        iFireCount = 0
    end

    for _ = 1, net.ReadUInt(12) do
        local id = net.ReadUInt(16)
        local vPos = net.ReadVector()
        local vN = net.ReadNormal()
        local iLevel = net.ReadUInt(7)
        local bWet = net.ReadBool()
        local fOld = Fires[id]
        if fOld then DestroyFire(fOld) end
        Fires[id] = NewFire(id, vPos, vN, iLevel, bWet)
        iFireCount = iFireCount + 1
    end

    local fNow = CurTime()
    for _ = 1, net.ReadUInt(12) do
        local id = net.ReadUInt(16)
        local iLevel = net.ReadUInt(7)
        local bWet = net.ReadBool()
        local f = Fires[id]
        if f then
            f.level = iLevel
            if bWet then f.wetT = fNow end
        end
    end

    for _ = 1, net.ReadUInt(12) do
        local id = net.ReadUInt(16)
        local bExtinguished = net.ReadBool()
        local f = Fires[id]
        if f then
            if bExtinguished then SteamBurst(f) end
            DestroyFire(f)
        end
    end
end)

-- Le serveur n'envoie rien tant que le client n'est pas pret
local function Ready()
    net.Start("SunsetPompier:Pret")
    net.SendToServer()
end
hook.Add("InitPostEntity", "SunsetPompier:Pret", Ready)
if IsValid(LocalPlayer()) then timer.Simple(1, Ready) end   -- rechargement du fichier en jeu

function SunsetPompier:GetClientFireCount() return iFireCount end
]=])
A("addons/sunseteasy_pompier/lua/","sunseteasy_pompier/cl_hud.lua",[=[
--[[
    SunsetEasyRP - Pompiers
    Client : recapitulatif en haut a gauche (pompiers en service seulement)

    Style "Epure" du serveur (13/12/2026) : pas de boite, un trait de couleur
    (qui bat quand il y a le feu), du texte contoure (outils Sunset.Epure de la
    lib). Range avec les autres affichages du haut gauche (E.Pile).
      - titre "SAPEURS-POMPIERS" et l'etat en couleur ;
      - incendies en cours : cause, distance, depuis combien de temps (le plus
        proche en premier, les mega-feux en rouge) ;
      - ronde en cours : points a controler (vert une fois controles), temps restant ;
      - rien a faire : touche "!ronde" dessinee comme une touche, avec la paie.
    Masquable : convar client pompier_hud 0.
]]--

local C = SunsetPompier.Config

local cvHud = CreateClientConVar("pompier_hud", "1", true, false, "Récapitulatif des pompiers en haut à gauche (0 = masqué)", 0, 1)

local E     -- Sunset.Epure, pris a la premiere image (la lib peut se charger apres ce fichier)

local function Argent(n)
    local s = tostring(math.floor(n))
    return (s:reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")) .. " $"
end

local function Duree(f)
    f = math.max(0, math.floor(f))
    return string.format("%d:%02d", math.floor(f / 60), f % 60)
end

local function Depuis(f)
    local m = math.floor(math.max(0, f) / 60)
    return m < 1 and "< 1 min" or (m .. " min")
end

-- coupe un texte trop long avec "..." (sans couper un caractere accentue en deux)
local function Couper(s, sPolice, fMax)
    surface.SetFont(sPolice)
    if surface.GetTextSize(s) <= fMax then return s end
    while #s > 3 and surface.GetTextSize(s .. "...") > fMax do
        local iFin = #s - 1
        while iFin > 1 and string.byte(s, iFin + 1) and string.byte(s, iFin + 1) >= 128 and string.byte(s, iFin + 1) < 192 do
            iFin = iFin - 1
        end
        s = string.sub(s, 1, iFin)
    end
    return s .. "..."
end

-- petit carre de couleur devant une ligne (bord sombre pour rester lisible)
local function Carre(x, cy, c)
    local s = math.max(4, E.U(6))
    x, cy = math.Round(x), math.Round(cy - s / 2)
    surface.SetDrawColor(0, 0, 0, 170)
    surface.DrawRect(x - 1, cy - 1, s + 2, s + 2)
    surface.SetDrawColor(c.r, c.g, c.b, 255)
    surface.DrawRect(x, cy, s, s)
end

local tTri = {}
local function ParDistance(a, b) return a.d < b.d end

hook.Add("HUDPaint", "SunsetPompier:HUD", function()
    if not cvHud:GetBool() then return end
    E = E or (Sunset and Sunset.Epure)
    if not E then return end
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() or not SunsetPompier:IsFirefighter(lp) then return end

    local U = E.U
    local fNow = CurTime()
    local vMe = lp:GetPos()
    local tAlerts = SunsetPompier.GetAlerts and SunsetPompier:GetAlerts() or {}
    local tRonde = SunsetPompier.GetRonde and SunsetPompier:GetRonde()

    local n = 0
    for _, a in pairs(tAlerts) do
        n = n + 1
        local t = tTri[n] or {}
        tTri[n] = t
        t.a, t.d = a, vMe:Distance(a.pos)
    end
    for i = n + 1, #tTri do tTri[i] = nil end
    table.sort(tTri, ParDistance)
    local bMega = false
    for i = 1, n do if tTri[i].a.mega then bMega = true end end

    local MAX_FEUX = 5
    local nFeux = math.min(n, MAX_FEUX)
    local pTitre, pPetit, pVal = Sunset:CreateFont("Bold", 15), Sunset:CreateFont("Bold", 13), Sunset:CreateFont("Bold", 14)
    local hTitre, hLigne, hCmd = U(22), U(20), U(24)

    local h = hTitre + nFeux * hLigne + (n > MAX_FEUX and hLigne or 0)
    if tRonde then h = h + hLigne + #tRonde.pts * hLigne end
    if n == 0 and not tRonde then h = h + hCmd + hLigne end

    local colEtat = bMega and E.cRouge or (n > 0 and E.cOrange or (tRonde and E.cAmbre or E.cVert))
    local sEtat = n > 1 and (n .. " INCENDIES") or (n == 1 and "1 INCENDIE") or (tRonde and "RONDE" or "RAS")
    if bMega then sEtat = sEtat .. "  ·  MAJEUR" end

    -- place dans la pile du haut gauche (5 = recapitulatif du metier)
    local x = U(25)
    local y = E.Pile("hg", "pompier", 5, h)

    -- le trait bat quand il y a le feu
    local fTrait = n > 0 and (0.5 + 0.5 * math.abs(math.sin(fNow * (bMega and 6 or 3.5)))) or 1
    local xT = x + E.Trait(x, y + U(2), h - U(4), colEtat, fTrait) + U(9)
    local xTexte = xT + U(13)

    local cy = y + hTitre / 2
    local tw = E.Texte("SAPEURS-POMPIERS", pTitre, xT, cy, E.cTexte)
    E.Texte(sEtat, pPetit, xT + tw + U(9), cy, colEtat)
    local ly = y + hTitre

    -- incendies : cause, puis distance et duree sur une colonne
    local wNom = 0
    for i = 1, nFeux do
        local t = tTri[i]
        t.s = Couper(t.a.cause, pVal, U(240))
        wNom = math.max(wNom, (E.Largeur(t.s, pVal)))
    end
    for i = 1, nFeux do
        local t = tTri[i]
        local my = ly + hLigne / 2
        Carre(xT, my, t.a.mega and E.cRouge or E.cOrange)
        E.Texte(t.s, pVal, xTexte, my, E.cTexte)
        E.Texte(SunsetPompier.Meters(t.d) .. " m  ·  " .. Depuis(fNow - (t.a.debut or fNow)), pPetit, xTexte + wNom + U(14), my, E.cGris)
        ly = ly + hLigne
    end
    if n > MAX_FEUX then
        E.Texte("+ " .. (n - MAX_FEUX) .. " autre(s) incendie(s)", pPetit, xTexte, ly + hLigne / 2, E.cGris)
        ly = ly + hLigne
    end

    -- ronde en cours
    if tRonde then
        local nFaits = 0
        for _, pt in ipairs(tRonde.pts) do if pt.fait then nFaits = nFaits + 1 end end
        local my = ly + hLigne / 2
        local rw = E.Texte("RONDE DE PRÉVENTION", pPetit, xT, my, E.cAmbre)
        E.Texte(nFaits .. "/" .. #tRonde.pts .. "  ·  " .. Duree(tRonde.fin - fNow), pPetit, xT + rw + U(10), my, E.cTexte)
        ly = ly + hLigne

        wNom = 0
        for _, pt in ipairs(tRonde.pts) do wNom = math.max(wNom, (E.Largeur(pt.nom, pVal))) end
        for _, pt in ipairs(tRonde.pts) do
            my = ly + hLigne / 2
            Carre(xT, my, pt.fait and E.cVert or E.cAmbre)
            E.Texte(pt.nom, pVal, xTexte, my, pt.fait and E.cGris or E.cTexte)
            E.Texte(pt.fait and "contrôlé" or (SunsetPompier.Meters(vMe:Distance(pt.pos)) .. " m"), pPetit, xTexte + wNom + U(14), my,
                pt.fait and E.cVert or E.cGris)
            ly = ly + hLigne
        end
    end

    -- rien a faire : la commande dessinee comme une touche
    if n == 0 and not tRonde then
        local my = ly + hCmd / 2
        local kw = E.Touche(xT, my, "!ronde", 12)
        E.Texte("lancer une ronde de prévention", pPetit, xT + kw + U(8), my, E.cTexte)
        E.Texte(Argent(C.Ronde.Total) .. " la ronde complète", pPetit, xT, ly + hCmd + hLigne / 2, E.cAmbre)
    end
end)
]=])
A("addons/sunseteasy_pompier/lua/","sunseteasy_pompier/cl_points.lua",[=[
--[[
    SunsetEasyRP - Pompiers
    Client : affichage des points de la carte pendant qu'on tient l'outil
    "Pompiers : points de la carte" (staff). Rien n'est dessine ni demande
    tant que l'outil n'est pas en main.
]]--

local C = SunsetPompier.Config

local tPoints               -- { d = { {pos, type} }, z = { {nom, min, max} }, r = { {pos, type} } }
local fNextAsk = 0

local matGlow = Material("sprites/light_glow02_add")
local tCouleurs = {
    poubelle = Color(150, 200, 90), court_circuit = Color(255, 220, 60), broussailles = Color(255, 130, 40),
}
local colRonde = Color(60, 150, 255)
local colZone = Color(230, 40, 40)
local colText, colShadow = Color(255, 255, 255), Color(0, 0, 0, 200)

local function V(t) return Vector(t[1], t[2], t[3]) end

-- Zone en cours de trace (etat tenu par le serveur) : { etape = 1|2, a, b }
local tZone
net.Receive("SunsetPompier:ZoneEdit", function()
    local iEtape = net.ReadUInt(2)
    if iEtape == 0 then tZone = nil return end
    tZone = { etape = iEtape, a = net.ReadVector() }
    if iEtape >= 2 then tZone.b = net.ReadVector() end
end)
local colApercu = Color(255, 200, 0)

net.Receive("SunsetPompier:Points", function()
    local n = net.ReadUInt(32)
    local sData = util.Decompress(net.ReadData(n) or "")
    local t = sData and util.JSONToTable(sData)
    if not istable(t) then return end
    tPoints = { d = {}, z = {}, r = {} }
    for _, d in ipairs(t.d or {}) do tPoints.d[#tPoints.d + 1] = { V(d[1]), d[2] } end
    for _, z in ipairs(t.z or {}) do tPoints.z[#tPoints.z + 1] = { z[1], V(z[2]), V(z[3]) } end
    for _, r in ipairs(t.r or {}) do tPoints.r[#tPoints.r + 1] = { V(r[1]), r[2] } end
end)

local function OutilEnMain()
    local lp = LocalPlayer()
    if not IsValid(lp) then return false end
    local w = lp:GetActiveWeapon()
    return IsValid(w) and w:GetClass() == "gmod_tool" and w.GetMode and w:GetMode() == "sunseteasy_pompier"
end

local function Etiquette(vPos, sTexte, col, aFace)
    cam.Start3D2D(vPos, aFace, 0.15)
        draw.SimpleTextOutlined(sTexte, "SunsetPompier.AlerteInfo", 0, 0, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, colShadow)
    cam.End3D2D()
end

hook.Add("PostDrawTranslucentRenderables", "SunsetPompier:Points", function(bDepth, bSky)
    if bDepth or bSky or not OutilEnMain() then return end
    if not tPoints and CurTime() >= fNextAsk then
        fNextAsk = CurTime() + 5
        net.Start("SunsetPompier:PointsDemande")
        net.SendToServer()
    end

    local vEye = EyePos()
    local aFace = Angle(0, EyeAngles().y - 90, 90)
    local fMax2 = 3000 * 3000

    if tPoints then
        render.SetMaterial(matGlow)
        for _, d in ipairs(tPoints.d) do
            if d[1]:DistToSqr(vEye) < fMax2 then
                render.DrawSprite(d[1] + Vector(0, 0, 6), 28, 28, tCouleurs[d[2]] or colText)
            end
        end
        for _, r in ipairs(tPoints.r) do
            if r[1]:DistToSqr(vEye) < fMax2 then render.DrawSprite(r[1], 24, 24, colRonde) end
        end
        for _, d in ipairs(tPoints.d) do
            if d[1]:DistToSqr(vEye) < 1500 * 1500 then
                Etiquette(d[1] + Vector(0, 0, 22), SunsetPompier:DepartType(d[2]).nom, tCouleurs[d[2]] or colText, aFace)
            end
        end
        for _, r in ipairs(tPoints.r) do
            if r[1]:DistToSqr(vEye) < 1500 * 1500 then
                Etiquette(r[1] + Vector(0, 0, 18), "Ronde : " .. SunsetPompier:RondeType(r[2]).nom, colRonde, aFace)
            end
        end
        for _, z in ipairs(tPoints.z) do
            render.DrawWireframeBox(vector_origin, angle_zero, z[2], z[3], colZone, true)
            local vHaut = Vector((z[2].x + z[3].x) * 0.5, (z[2].y + z[3].y) * 0.5, z[3].z + 10)
            if vHaut:DistToSqr(vEye) < 6000 * 6000 then
                cam.Start3D2D(vHaut, aFace, 0.5)
                    draw.SimpleTextOutlined("Méga-feu : " .. z[1], "SunsetPompier.Alerte", 0, 0, colZone, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, colShadow)
                cam.End3D2D()
            end
        end
    end

    -- zone en cours de trace : 1er coin -> point vise, puis hauteur = visee projetee sur la
    -- verticale de la zone (meme calcul que le serveur au 3e clic)
    if tZone then
        local lp = LocalPlayer()
        local a, b = tZone.a, tZone.b or lp:GetEyeTrace().HitPos
        local fZ = tZone.b and SunsetPompier.ZoneAimZ(EyePos(), lp:GetAimVector(), a, b) or nil
        local fBas, fHaut = SunsetPompier.ZoneBornes(a, b, fZ)
        if not tZone.b then fHaut = fHaut + 4 end
        local vMin = Vector(math.min(a.x, b.x), math.min(a.y, b.y), fBas)
        local vMax = Vector(math.max(a.x, b.x), math.max(a.y, b.y), fHaut)
        render.DrawWireframeBox(vector_origin, angle_zero, vMin, vMax, colApercu, true)
    end
end)

hook.Add("HUDPaint", "SunsetPompier:Points", function()
    if not tPoints or not OutilEnMain() then return end
    draw.SimpleTextOutlined(string.format("Départs de feu : %d   |   Zones de méga-feu : %d   |   Points de ronde : %d",
        #tPoints.d, #tPoints.z, #tPoints.r), "SunsetPompier.AlerteInfo", ScrW() / 2, ScrH() - 140, colText,
        TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, colShadow)
    if tZone then
        local s = tZone.etape == 1 and "Zone : cliquez sur le coin opposé  (Recharger pour annuler)"
            or "Zone : montez ou baissez la visée pour régler la hauteur, puis cliquez  (Recharger pour annuler)"
        draw.SimpleTextOutlined(s, "SunsetPompier.AlerteInfo", ScrW() / 2, ScrH() - 118, colApercu,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, colShadow)
    end
end)
]=])
A("addons/sunseteasy_pompier/lua/","sunseteasy_pompier/cl_rondes.lua",[=[
--[[
    SunsetEasyRP - Pompiers
    Client : ronde de prevention en cours

    Repere GPS sur chaque point restant (meme dessin que les alertes, en ambre),
    consigne "E" quand on est sur place, barre fine sous le viseur pendant le
    controle (style "Epure", outils Sunset.Epure de la lib).
    La liste des points et le temps restant sont dans le recapitulatif en haut a
    gauche (cl_hud.lua).
]]--

local C = SunsetPompier.Config

local tRonde                -- { fin, pts = { { pos, nom, fait } } }
local tControle             -- { i, debut, fin }

local K = C.Couleurs
local matRonde = Material("sunseteasy_pompier/ronde_v2.png", "smooth mips")
local colRonde = K.Ambre         -- couleur de la ronde (ambre de la charte Sunset)

net.Receive("SunsetPompier:Ronde", function()
    local iType = net.ReadUInt(2)
    if iType == 0 then
        local t = { fin = net.ReadFloat(), pts = {} }
        for i = 1, net.ReadUInt(4) do
            t.pts[i] = { pos = net.ReadVector(), nom = net.ReadString(), fait = net.ReadBool() }
        end
        if not tRonde then surface.PlaySound("buttons/button9.wav") end
        tRonde, tControle = t, nil
    elseif iType == 1 then
        tRonde, tControle = nil, nil
    else
        local i, fFin = net.ReadUInt(4), net.ReadFloat()
        tControle = i > 0 and { i = i, debut = CurTime(), fin = fFin } or nil
    end
end)

hook.Add("HUDPaint", "SunsetPompier:Ronde", function()
    if not tRonde then return end
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() then return end
    local fNow = CurTime()
    local w, h = ScrW(), ScrH()
    local vMe = lp:GetPos()
    local fPulse = math.abs(math.sin(fNow * 3))

    -- reperes et consigne
    local fNear = C.Ronde.Distance
    for _, pt in ipairs(tRonde.pts) do
        if not pt.fait then
            local fDist = vMe:Distance(pt.pos)
            if fDist > 250 then
                SunsetPompier.DrawMarker(pt.pos, pt.nom, fDist, matRonde, colRonde, fPulse, 40)
            elseif not tControle then
                local sc = (pt.pos + Vector(0, 0, 38)):ToScreen()
                local E = Sunset and Sunset.Epure
                if sc.visible and E then
                    local sPolice = Sunset:CreateFont("Bold", 16)
                    if fDist <= fNear then
                        -- sur place : la touche E puis la consigne, centrees sur le point
                        local s = "Contrôler : " .. pt.nom
                        local kw = E.LargeurTouche("E", 13)
                        local tx = sc.x - (kw + E.U(8) + (E.Largeur(s, sPolice))) / 2
                        E.Touche(tx, sc.y, "E", 13)
                        E.Texte(s, sPolice, tx + kw + E.U(8), sc.y, colRonde)
                    else
                        E.Texte(pt.nom, sPolice, sc.x, sc.y, E.cTexte, TEXT_ALIGN_CENTER)
                    end
                end
            end
        end
    end

    -- controle en cours, style "Epure" : le nom du point et une barre fine sous le viseur
    if tControle and tRonde.pts[tControle.i] then
        local E = Sunset and Sunset.Epure
        if not E then return end
        local k = math.Clamp((fNow - tControle.debut) / math.max(tControle.fin - tControle.debut, 0.01), 0, 1)
        E.Action("CONTRÔLE", tRonde.pts[tControle.i].nom, k, colRonde)
    end
end)

-- Contour ambre sur les objets (extincteur, borne...) des points restants de sa ronde
local tHalo, fNextHalo = {}, 0
local tVus = {}
hook.Add("PreDrawHalos", "SunsetPompier:Ronde", function()
    if not tRonde then return end
    local fNow = CurTime()
    if fNow >= fNextHalo then
        fNextHalo = fNow + 0.5
        tHalo = {}
        for _, pt in ipairs(tRonde.pts) do
            if not pt.fait then
                for _, e in ipairs(ents.FindInSphere(pt.pos, 12)) do
                    if e:GetClass() == "sunseteasy_pompier_controle" then tHalo[#tHalo + 1] = e end
                end
            end
        end
    end
    for i = #tHalo, 1, -1 do
        if not IsValid(tHalo[i]) then table.remove(tHalo, i) end
    end
    -- SUNSET PERF 22/12/2026 : halo.Add declenche une passe plein ecran complete, meme sans rien a l'image :
    -- on ne lui donne que les objets recus et pas derriere la camera (marge de 64 u, objets de moins de 40 u).
    local vOeil, vVue = EyePos(), EyeVector()
    local n = 0
    for i = 1, #tHalo do
        local e = tHalo[i]
        if not e:IsDormant() and (e:GetPos() - vOeil):Dot(vVue) > -64 then
            n = n + 1
            tVus[n] = e
        end
    end
    for i = n + 1, #tVus do tVus[i] = nil end
    if n > 0 then halo.Add(tVus, colRonde, 2, 2, 1, true, false) end
end)

function SunsetPompier:GetRonde() return tRonde end
]=])
A("addons/sunseteasy_pompier/lua/","sunseteasy_pompier/sh_config.lua",[=[
--[[
    SunsetEasyRP - Pompiers
    Configuration (partagee client / serveur)

    Les valeurs d'intensite vont de 0 (eteint) a 100 (brasier).
    Distances en unites Source (1 unite ~ 1,9 cm).
]]--

SunsetPompier = SunsetPompier or {}
local C = {}
SunsetPompier.Config = C

-- ---------------------------------------------------------------------------
-- Feu (serveur)
-- ---------------------------------------------------------------------------
C.MaxFires = 150            -- plafond dur de foyers sur toute la map
C.MaxPerIncident = 25       -- foyers simultanes max pour un meme incendie (depart + propagation)
C.FuelPerIncident = 45      -- foyers crees au total par propagation : au-dela l'incendie n'a plus de combustible
C.TickRate = 0.25           -- frequence de la simulation du feu (secondes)

C.StartIntensity = 35       -- intensite d'un foyer allume a l'allume-feu (clic gauche)
C.BigIntensity = 75         -- intensite des foyers d'un gros incendie (clic droit)
C.GrowthPerSec = 2.5        -- un foyer non arrose grandit de 2,5 points par seconde
C.WetDelay = 1.2            -- secondes sans croissance apres avoir ete arrose

-- Un incendie (normal ou mega-feu) que personne n'a eteint au bout de 20 min
-- s'eteint tout seul (en quelques secondes, sans prime)
C.IncidentMaxLifetime = 20 * 60

-- Propagation (plafonnee par MaxPerIncident / FuelPerIncident / MaxFires)
C.Spread = true
C.SpreadMinIntensity = 60   -- seuls les foyers bien installes se propagent
C.SpreadInterval = { 6, 12 } -- delai aleatoire entre deux tentatives, par foyer
C.SpreadDistance = { 45, 95 }
C.MinFireSpacing = 40       -- distance minimale entre deux foyers

-- Aucun pompier en service (les pompiers AFK ne comptent pas) : un incendie s'eteint tout
-- seul passe ce delai, en secondes depuis son depart (Molotov du pyromane compris)
C.FirefighterTeams = { "TEAM_POMPIER", "TEAM_CHEFPOMPIER" }   -- noms des globales DarkRP, resolues a la lecture
C.NoFirefighterLifetime = 60
C.NoFirefighterBurnOut = 50  -- points d'intensite perdus par seconde une fois le delai passe (2 s max)

-- Ce que l'eau et le feu laissent derriere eux (empeche un foyer eteint de
-- se rallumer aussitot par propagation, comme en vrai)
C.CoolDuration = 25         -- un foyer arrose reste refroidi : croissance x0,3 et aucune propagation
C.CoolGrowth = 0.3
C.WetDuration = 60          -- zone arrosee / foyer eteint : le feu ne peut pas s'y propager
C.WetRadius = 70
C.BurntDuration = 300       -- zone deja brulee : plus de combustible pendant 5 min
C.BurntRadius = 45

-- Chance de propagation selon la surface touchee (MAT_*), 0 = ne prend jamais.
-- Les noms sont resolus en valeurs d'enum (une enum absente est ignoree).
local tFlammability = {
    MAT_WOOD = 1.0, MAT_FOLIAGE = 1.0, MAT_GRASS = 0.9, MAT_PLASTIC = 0.8,
    MAT_DIRT = 0.55, MAT_SAND = 0.3, MAT_CONCRETE = 0.35, MAT_TILE = 0.35,
    MAT_COMPUTER = 0.6, MAT_VENT = 0.4, MAT_METAL = 0.2, MAT_GLASS = 0.1,
    MAT_SNOW = 0.0, MAT_SLOSH = 0.0,
}
C.Flammability = {}
for sEnum, fChance in pairs(tFlammability) do
    if _G[sEnum] then C.Flammability[_G[sEnum]] = fChance end
end
C.DefaultFlammability = 0.5

-- Taille d'un foyer selon son intensite (rayon au sol et hauteur des flammes)
C.RadiusMin, C.RadiusMax = 22, 58
C.HeightMin, C.HeightMax = 35, 125

-- Brulures : proportionnelles a la proximite. Plein effet au coeur du foyer, puis
-- decroissance jusqu'a HeatRange fois le rayon des flammes (chaleur rayonnante).
C.Damage = true
C.DamageInterval = 0.5
C.DamagePerSec = 16         -- a intensite 100, au coeur du foyer
C.HeatRange = 2.4           -- portee de la chaleur, en multiple du rayon du foyer
C.HeatFalloff = 2           -- 1 = lineaire, 2 = chute rapide en s'eloignant
-- Multiplicateur de degats par metier (nom de la globale DarkRP, resolue a la lecture)
C.DamageTeams = {
    TEAM_POMPIER = 0.2,     -- tenue de feu : 5 fois moins de degats
    TEAM_CHEFPOMPIER = 0.2,
}

-- ---------------------------------------------------------------------------
-- Eau (lance)
-- ---------------------------------------------------------------------------
C.NozzleTick = 0.15         -- frequence du calcul serveur du jet (secondes)
-- Jet diffuse (seul mode de la lance) : ~6 m de portee, large, protege du rayonnement.
-- rate = points d'intensite retires par seconde a un foyer arrose (20 : un foyer a 100 tombe
-- en 5 s ; 30 avant le 24/09/2026, extinction 50 % plus lente voulue par le user)
C.Jet = { speed = 900, gravity = 520, drag = 1.5, dt = 0.05, steps = 16,
          radius = 55, impact = 120, rate = 20, cone = 0.35 }
C.ExtinguishEntities = true -- eteint aussi les props / joueurs en feu touches par l'eau
-- La lance ne s'ouvre que si un foyer est a moins de cette distance du porteur
C.NozzleFireRange = 900

-- ---------------------------------------------------------------------------
-- Alertes des pompiers (GPS a l'ecran)
-- ---------------------------------------------------------------------------
C.Alert = true
C.AlertHideDistance = 500   -- le repere disparait une fois arrive sur place
C.AlertSound = "ambient/alarms/warningbell1.wav"

-- Couleurs du HUD (charte Sunset, comme le HUD du PPA : bleu nuit + degrade orange/rose)
C.Couleurs = {
    Fond = Color(13, 16, 36, 225),
    Trait = Color(255, 255, 255, 22),
    Texte = Color(238, 240, 255),
    Gris = Color(154, 160, 195),
    Ambre = Color(255, 177, 85),
    Orange = Color(255, 122, 72),
    Rouge = Color(255, 77, 109),
    Vert = Color(46, 230, 168),
    Vide = Color(52, 55, 72),
}

-- ---------------------------------------------------------------------------
-- Departs de feu automatiques
-- ---------------------------------------------------------------------------
C.PrinterFire = true        -- imprimante (Elegant Printers) qui explose
C.PrinterIntensity = 60
C.PrinterExtraFires = 2
C.VehicleFire = true        -- vehicule SVMod qui prend feu (0 PV)
C.VehicleIntensity = 80
C.VehicleExtraFires = 3

-- ---------------------------------------------------------------------------
-- Points de la carte (poses a l'outil "Pompiers : points de la carte")
-- ---------------------------------------------------------------------------
-- Rangs qui peuvent poser / retirer les points (enregistres pour la carte)
C.EditRanks = { ["superadmin"] = true, ["fondateur"] = true, ["responsablestaff"] = true }
C.PointsFile = "sunseteasy_pompier/points_%s.json"   -- dans data/, %s = nom de la carte

-- Types de depart de feu : cause affichee, intensite, foyers autour, rayon de l'essaimage
C.DepartTypes = {
    { id = "poubelle",      nom = "Feu de poubelle",               intensite = 45, extra = { 0, 1 }, rayon = 60 },
    { id = "court_circuit", nom = "Court-circuit dans un bâtiment", intensite = 60, extra = { 1, 2 }, rayon = 80 },
    { id = "broussailles",  nom = "Feu de broussailles",           intensite = 55, extra = { 3, 4 }, rayon = 150 },
}

-- Types de point de ronde : chaque point fait apparaitre son objet (modeles de l'addon).
-- mur = true : se pose sur un mur (on vise le mur, a hauteur voulue) ; sinon au sol.
C.RondeTypes = {
    { id = "extincteur", nom = "Extincteur",       mur = true,  modele = "models/sunseteasy_pompier/ronde/extincteur.mdl" },
    { id = "borne",      nom = "Borne d'incendie", mur = false, modele = "models/sunseteasy_pompier/ronde/borne_incendie.mdl" },
    { id = "issue",      nom = "Issue de secours", mur = true,  modele = "models/sunseteasy_pompier/ronde/baes.mdl" },
    { id = "alarme",     nom = "Alarme incendie",  mur = true,  modele = "models/sunseteasy_pompier/ronde/alarme.mdl" },
}

-- ---------------------------------------------------------------------------
-- Departs de feu aleatoires : UNIQUEMENT quand des pompiers sont en service
-- (les pompiers AFK ne comptent pas)
-- ---------------------------------------------------------------------------
C.Aleatoire = {
    Actif = true,
    PremierDelai = { 60, 60 },          -- apres la prise de service du premier pompier (1 min)
    -- delai entre deux departs selon le nombre de pompiers en service (1, 2, 3, 4 et plus) :
    -- une seule valeur = le meme rythme quel que soit le nombre ({ min, max } en secondes)
    Intervalle = { { 300, 300 } },      -- toutes les 5 min
    -- a l'heure d'un depart, si un feu (quel qu'il soit) brule deja, ce depart est saute :
    -- le suivant est a l'heure suivante (5 min plus tard)
    SiFeuEnCours = "sauter",
    DistanceMin = 1000,                 -- evite un point juste a cote d'un pompier (si possible)
}

-- Mega-feux : une zone / un batiment entier, seulement avec beaucoup de pompiers
C.Mega = {
    Actif = true,
    MinPompiers = 5,                    -- "plus de 4 pompiers"
    PremierDelai = { 900, 900 },        -- 15 min une fois le nombre de pompiers atteint
    Intervalle = { 900, 900 },          -- puis toutes les 15 min (saute si un mega-feu brule encore)
    Foyers = 22,                        -- foyers allumes d'un coup dans la zone
    MaxFoyers = 40,                     -- plafond de l'incendie (au lieu de MaxPerIncident)
    Combustible = 60,                   -- propagation possible (au lieu de FuelPerIncident)
    Intensite = { 65, 90 },
    Hauteur = 350,                      -- hauteur par defaut d'une zone posee a l'outil
}

-- ---------------------------------------------------------------------------
-- Primes d'intervention (payees a la fin d'un incendie eteint)
-- ---------------------------------------------------------------------------
C.Prime = {
    Actif = true,
    -- incendie normal : entre Participation (minimum) et Plafond (maximum)
    Participation = 2000,               -- des qu'on a eteint au moins un foyer
    ParFoyer = 100,                     -- par foyer eteint soi-meme
    RapideDelai = 180,                  -- incendie eteint en moins de 3 min...
    BonusRapide = 0.5,                  -- ...= +50 %
    Plafond = 4000,                     -- par pompier et par incendie
    Mega = 20000,                       -- mega-feu : prime fixe pour chaque pompier qui a participe
    Exercice = false,                   -- feux de l'allume-feu du staff : pas de prime
}

-- ---------------------------------------------------------------------------
-- Rondes de prevention (!ronde) : controler des points de la carte avec E
-- ---------------------------------------------------------------------------
C.Ronde = {
    Actif = true,
    Points = 4,                         -- points a controler par ronde
    MinPoints = 2,                      -- points poses necessaires pour lancer une ronde
    Duree = 900,                        -- 15 min pour la finir
    DureeControle = 3,                  -- secondes de controle sur place
    Distance = 130,                     -- distance max pour controler un point
    Total = 5000,                       -- paie d'une ronde complete
    PartBonus = 0.2,                    -- part du total versee seulement si la ronde est complete
                                        -- (le reste est reparti entre les points controles)
    Delai = 60,                         -- attente entre deux rondes
}

-- ---------------------------------------------------------------------------
-- Camion de pompiers TDM : livree Sunset EasyRP appliquee a l'apparition (sv_camion.lua).
-- Mettre Actif = false pour garder la livree d'origine.
-- Modeles : _v2 = celui du pack "Sunset EasyRP - Content V2" (workshop 3807772533), tables
-- de LOD reparees le 02/10/2026 (l'original du workshop TDM 847159359 est invisible en
-- detail des modeles moyen/bas, r_rootlod 1 ou 2).
-- ---------------------------------------------------------------------------
C.Camion = {
    Actif = true,
    Modeles = {
        ["models/tdmcars/trucks/scania_firetruck_v2.mdl"] = true,
        ["models/tdmcars/trucks/scania_firetruck.mdl"] = true,
    },
    MateriauOrigine = "models/tdmcars/scania_firetruck/skin",
    Livree = "models/sunseteasy_pompier/camion/skin_sunset",
}

-- ---------------------------------------------------------------------------
-- Cocktail Molotov
-- ---------------------------------------------------------------------------
C.Molotov = {
    ThrowForce = 1000,      -- vitesse de lancer
    BreakSpeed = 90,        -- vitesse d'impact minimale pour briser la bouteille
    Intensity = 65,         -- intensite du foyer central
    ExtraFires = { 3, 5 },  -- foyers autour (essence repandue)
    Spill = 110,            -- rayon de la flaque
    FuseTime = 8,           -- se brise d'elle-meme si elle ne touche rien assez fort
}

-- Metier Pyromane (TEAM_PYROMANE, darkrpmodification/jobs.lua) : son cocktail
-- (weapon_sunseteasy_pyromane) ne s'epuise pas mais ne se relance qu'une fois toutes les
-- Delai secondes. Le delai suit le joueur (SteamID) : mourir, changer de metier ou se
-- reconnecter ne le remet pas a zero (seul un redemarrage du serveur le fait).
C.Pyromane = {
    Delai = 10 * 60,
}

-- ---------------------------------------------------------------------------
-- Affichage (client)
-- ---------------------------------------------------------------------------
C.FireDrawDistance = 7000   -- au-dela, rien n'est dessine
C.SmokeDrawDistance = 9000  -- la colonne de fumee se voit de plus loin que les flammes
C.StreamDrawDistance = 3500 -- jet des autres joueurs
C.HoseDrawDistance = 1500
C.MaxLights = 3             -- lumieres dynamiques simultanees (les plus proches)
C.MaxSounds = 4             -- foyers entendus simultanement (les plus proches)
C.HoseGroundLength = 40     -- longueur du tuyau qui traine au sol (unites)
C.ParticleBudget = 900      -- particules de flammes emises par seconde au maximum, tous foyers confondus
C.SmokeBudget = 150         -- idem pour la fumee (grosses particules translucides : les plus couteuses)
C.DrawHose = true

-- ---------------------------------------------------------------------------
-- Allume-feu de test : reserve au staff
-- ---------------------------------------------------------------------------
C.FireStarterRanks = {
    ["superadmin"] = true, ["responsablestaff"] = true,
    ["adminsnr"] = true, ["admin"] = true, ["adminjnr"] = true,
}
C.FireStarterRange = 600

-- !stopfeu (eteindre tous les feux de la carte) : tout le staff, moderation comprise
C.StopFeuRanks = {
    ["superadmin"] = true, ["responsablestaff"] = true,
    ["adminsnr"] = true, ["admin"] = true, ["adminjnr"] = true,
    ["chefmodo"] = true, ["supermodo"] = true, ["modosnr"] = true,
    ["modo"] = true, ["modojnr"] = true, ["modostg"] = true,
}

-- ---------------------------------------------------------------------------
-- Contenu a envoyer aux clients (modele, textures). Mettre a false si le
-- contenu est publie sur le workshop.
-- ---------------------------------------------------------------------------
C.SendResources = true

C.Debug = false
]=])

