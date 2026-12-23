-- oink.industries
-- lua source: addons/kvn_interface/lua/kaven_f4_current/40-f4-data.lua


KAVEN = KAVEN or {}
KAVEN.F4Data = KAVEN.F4Data or {}
local F = KAVEN.F4Data
local actions = {}

local function tbl(v) return type(v) == "table" and v or {} end
local function num(v)
    v = tonumber(v)
    if v and v == v and v ~= math.huge and v ~= -math.huge then return v end
end
local function text(v)
    if type(v) ~= "string" then return "" end
    if DarkRP and type(DarkRP.deLocalise) == "function" then
        local ok, result = pcall(DarkRP.deLocalise, v)
        if ok and type(result) == "string" then return result end
    end
    return v
end
local function call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, result = pcall(fn, ...)
    if ok then return result end
end
local function has(list, value)
    for _, entry in pairs(tbl(list)) do if entry == value then return true end end
    return false
end
local function var(ply, key) return call(ply.getDarkRPVar, ply, key) end
local function vip(ply)
    if call(ply.IsSuperAdmin, ply) then return true end
    local roles = KAVEN.Roles
    local grade = roles and call(roles.Grade, ply)
    if type(grade) == "table" then return grade.genre == "vip" or grade.genre == "staff" end
    local group = call(ply.GetUserGroup, ply)
    return group == "vip" or group == "booster"
end
local function reject(row, reason)
    if not row.locked then row.locked, row.lockReason = true, reason end
    row.canBuy = false

    row._raisons = (row._raisons or 0) + 1
end

local function founder(ply)
    return KvnStaff and type(KvnStaff.EstFondateur) == "function" and call(KvnStaff.EstFondateur, ply) == true
end
local function failText(item, ply, fallback)
    local v = item.CustomCheckFailMsg
    if type(v) == "function" then v = call(v, ply, item) end
    return type(v) == "string" and text(v) or fallback
end
local function models(item, ply)
    local list, seen = {}, {}
    local forced = call(item.PlayerSetModel, ply)
    local original = type(forced) == "string" and forced or item.model
    for _, m in ipairs(type(original) == "table" and original or { original }) do
        if type(m) == "string" and #m <= 260 and m:lower():match("%.mdl$") and not seen[m] then
            list[#list + 1], seen[m] = m, true
        end
    end
    return list
end
local function weaponNames(list)
    local out = {}
    for _, class in ipairs(tbl(list)) do
        if type(class) == "string" then


            local stored = weapons and call(weapons.GetStored, class)
            local name = stored and stored.PrintName or class
            if type(name) ~= "string" or name == "" then name = class end
            if language and language.GetPhrase then name = call(language.GetPhrase, name) or name end
            out[#out + 1] = text(name)
        end
    end
    return out
end


local function details(l)
    local out = {}
    if type(l) ~= "table" then return out end
    for i, v in ipairs(l) do
        if i > 6 then break end
        if type(v) == "string" and v ~= "" then out[#out + 1] = text(v) end
    end
    return out
end
local function base(id, item, category, ply)
    local ms = models(item, ply)
    local displayLevel, enforcedLevel = num(item.kaven_niveau), num(item.level)
    local requiredLevel = displayLevel and enforcedLevel and math.max(displayLevel, enforcedLevel) or displayLevel or enforcedLevel

    return { id = id, g = text(category == "Other" and "Divers" or category), n = text(item.name),
        d = text(item.description or item.desc), w = details(item.kvnDetails), tags = {},
        vip = item.kaven_vip == true, l = requiredLevel,
        model = ms[1], models = ms, locked = false, lockReason = "", canBuy = true }
end
local function common(row, item, ply, applyAllowed, isJob)
    if applyAllowed and type(item.allowed) == "table" and not has(item.allowed, ply:Team()) then




        local vitrine = item.kvnVitrine
        if vitrine == true or (type(vitrine) == "table" and has(vitrine, ply:Team()))
            or (type(vitrine) == "function" and call(vitrine, ply) == true) then
            reject(row, "Pas en " .. text(team.GetName(ply:Team())) .. " : " .. text(item.kvnVitrineRaison or "réservé à un autre métier"))
        else
            row._otherJob = true
            reject(row, "Réservé à un autre métier")
        end
    end




    if row.vip then
        local V = KAVEN.VIP
        local module = isJob and V and V.MetiersModules and V.MetiersModules[item.name] or "socle"
        local id = V and V.CarteDuModule and V.CarteDuModule[module]
        row.carte = id and V.Cartes[id] and V.Cartes[id].nom or "Carte Gold"
        local ok
        if isJob and V and V.MetierVIP then ok = call(V.MetierVIP, ply, item.name) == true else ok = vip(ply) end
        if not ok and not call(ply.IsSuperAdmin, ply) then
            row.vipLock = true
            reject(row, (isJob and "Métier de la " or "Avec la ") .. row.carte)
        end
    end
    if row.l and not (isJob and founder(ply)) then
        local level = num(var(ply, "level"))
        if not level then reject(row, "Niveau en cours de chargement")
        elseif level < row.l then reject(row, "Niveau " .. row.l .. " requis") end
    end
    if type(item.customCheck) == "function" then
        local ok, allowed = pcall(item.customCheck, ply)
        if not ok then reject(row, "Disponibilité à vérifier")
        elseif not allowed then reject(row, failText(item, ply, "Conditions non remplies")) end
    end
    if call(ply.isArrested, ply) then reject(row, "Indisponible pendant une arrestation") end
end
local function needsVote(item, ply, teamId)
    if type(item.RequiresVote) == "function" then
        local ok, required = pcall(item.RequiresVote, ply, teamId)
        if not ok then return nil end
        return required == true
    end
    return item.vote == true
end
local function validCommand(cmd)
    return type(cmd) == "string" and #cmd > 0 and #cmd <= 128 and cmd:match("^[%w_%-]+$") ~= nil
end







local FAVORIS_MAX = 100
local favoris, favorisFichier = {}, nil
local function fichierFavoris(ply)
    local id = IsValid(ply) and call(ply.SteamID64, ply)
    return "kaven_f4/favoris_" .. (type(id) == "string" and id:match("^%d+$") and id or "local") .. ".txt"
end
local function nettoyerFavoris(liste)
    local propre, vus = {}, {}
    for _, id in ipairs(tbl(liste)) do
        if #propre >= FAVORIS_MAX then break end
        if type(id) == "string" and validCommand(id:match("^job:(.+)$")) and not vus[id] then
            vus[id] = true
            propre[#propre + 1] = id
        end
    end
    return propre
end
function F.Favoris(ply)
    local chemin = fichierFavoris(ply)
    if chemin ~= favorisFichier then
        favorisFichier = chemin
        local brut = file.Read(chemin, "DATA")
        favoris = nettoyerFavoris(brut and brut ~= "" and util.JSONToTable(brut) or {})
    end
    return favoris
end
function F.EcrireFavoris(liste)
    local ply = LocalPlayer()
    if not IsValid(ply) then return false end
    favorisFichier, favoris = fichierFavoris(ply), nettoyerFavoris(liste)
    file.CreateDir("kaven_f4")
    file.Write(favorisFichier, util.TableToJSON(favoris))
    return true
end





local RULES_VERSION = "v2.25"
local RULES = {
    { g = "Fondamentaux", n = "Pas de freekill", o = "art. 2.1", d = "Tu ne tues personne sans raison RP. Son métier, son apparence ou le fait qu'il soit criminel ne sont pas des raisons. Tirer dans le tas pendant une fusillade non plus.", w = { "1 warn" } },
    { g = "Fondamentaux", n = "FearRP · 10 mètres", o = "art. 2.2", d = "Une arme pointée sur toi à moins de dix mètres : tu obéis. Tu ne dégaines pas, tu ne fuis pas, tu ne montes pas en voiture.", w = { "1 warn", "10 mètres" } },
    { g = "Fondamentaux", n = "NLR", o = "art. 2.3 et 2.4", d = "Quand tu meurs, tu oublies toute la scène. Tu ne reviens pas sur place tant qu'un de ses participants y est encore. Et tu ne te venges pas.", w = { "1 warn" } },
    { g = "Fondamentaux", n = "Pas de metagame", o = "art. 2.5", d = "Ton personnage ne sait que ce qu'il a vécu en jeu. Discord, stream, tableau des scores, nom au-dessus de la tête : tout ça n'existe pas pour lui.", w = { "1 warn" } },
    { g = "Fondamentaux", n = "Métiers légaux", o = "art. 9.1 et 9.12", d = "En Citoyen, rien d'illégal. Les métiers légaux et de farm légal ne braquent personne : pour ça, prends un métier criminel. Te défendre reste permis.", w = { "1 warn" } },
    { g = "Combat", n = "Sommations · 3 secondes", o = "art. 3.1", d = "Trois sommations claires avant de tirer, avec 3 secondes entre chaque. Tu ne tires que si ta demande n'est pas respectée. Pas de sommations si on te tire dessus, ni chez toi pendant un cambriolage.", w = { "1 warn", "3 sommations", "3 secondes" } },
    { g = "Combat", n = "Courses-poursuites", o = "art. 3.9", d = "Poursuivi, tu ne te réfugies pas en zone sûre. La poursuite s'arrête quand le véhicule est immobilisé, ou perdu de vue pendant 2 minutes. Le PIT est réservé aux forces de l'ordre. On ne tire pas depuis un véhicule en marche, sauf pour riposter.", w = { "1 warn", "2 minutes" } },
    { g = "Cambriolages et braquages", n = "Cambriolage · 10 minutes", o = "art. 4.2 à 4.4", d = "Il faut 1 policier en service. Un cambriolage dure dix minutes au plus. La personne cambriolée est ensuite tranquille 20 minutes.", w = { "1 warn", "1 policier", "20 minutes" } },
    { g = "Cambriolages et braquages", n = "Braquage · 2 policiers", o = "art. 5.1 et 5.3", d = "Il faut 2 policiers en service, et 3 pour la banque. Sans eux, le braquage n'a pas lieu. Un braquage se négocie avec la police, même sans otage.", w = { "1 warn", "2 policiers", "3 pour la banque" } },
    { g = "Cambriolages et braquages", n = "Otage · 15 minutes", o = "art. 7.1 à 7.4", d = "Un otage est retenu 15 minutes au plus, à partir des menottes. Trois otages au plus par scène, et 20 minutes entre deux prises d'otage.", w = { "1 warn", "15 minutes" } },


    { g = "Cambriolages et braquages", n = "Prise d'otage · 2 gendarmes", o = "en service", d = "Pas de prise d'otage sans au moins deux gendarmes connectés et en service. Sans eux, la scène n'a pas lieu.", w = { "2 gendarmes" } },
    { g = "Police", n = "Taser et otage", o = "art. 7.8", d = "On ne tase pas quelqu'un qui tient un otage en joue. La police négocie, ou donne l'assaut.", w = { "1 warn" } },
    { g = "Police", n = "Prison · 5 minutes", o = "art. 9.2", d = "Pas d'arrestation sans infraction constatée, sauf le maire en dictature. Les peines s'additionnent : 5 minutes au plus.", w = { "1 warn", "5 minutes" } },


    { g = "Police", n = "GIGN · pas de patrouille", o = "intervention seulement", d = "Le GIGN ne patrouille pas. Il ne sort que pour une intervention : braquage, prise d'otage, appel de la police. Le reste du temps, il reste au commissariat.", w = { "Avertissement" } },
    { g = "Construction", n = "Props", o = "art. 3.5 et 8.3", d = "Pas de prop kill, de prop push, de prop block, de prop surf ni de prop climb. Dans ta base, deux joueurs debout côte à côte passent partout.", w = { "1 warn" } },
    { g = "Construction", n = "Lois du maire", o = "art. 9.4", d = "Ses lois restent RP. Il ne peut légaliser ni le meurtre, ni le vol, ni les imprimantes, ni la drogue, ni les braquages.", w = { "1 warn" } },
    { g = "Sanctions", n = "Warns · ban dès 3", o = "chapitre 11", d = "Chaque faute coûte 1 warn, et mentir au staff en est une. À 3 warns, c'est 5 heures de ban. Un warn s'efface après 2 mois sans sanction. Triche ou script : ban définitif.", w = { "Ban 5 h", "2 mois" } },
}





local CHARTE = { ["#22C9BE"] = true, ["#FFD166"] = true, ["#F8907F"] = true, ["#F06A5A"] = true,
    ["#4EA8F0"] = true, ["#B78CF2"] = true, ["#8CC8FF"] = true, ["#7FE8DC"] = true }
local function hexColor(c)
    if type(c) ~= "table" or not num(c.r) or not num(c.g) or not num(c.b) then return nil end
    local hex = string.format("#%02X%02X%02X", math.Clamp(math.floor(c.r), 0, 255),
        math.Clamp(math.floor(c.g), 0, 255), math.Clamp(math.floor(c.b), 0, 255))
    return CHARTE[hex] and hex or nil
end

local KIND_ORDER = { shipments = 1, weapons = 2, ammo = 3 }



local function hexLibre(c)
    if type(c) ~= "table" or not num(c.r) or not num(c.g) or not num(c.b) then return nil end
    return string.format("#%02X%02X%02X", math.Clamp(math.floor(c.r), 0, 255),
        math.Clamp(math.floor(c.g), 0, 255), math.Clamp(math.floor(c.b), 0, 255))
end

local MAQUETTE = { ["Légal"] = true, ["Criminels"] = true, ["Police"] = true, ["Gouvernement"] = true,
    ["Farm légal"] = true, ["Farm illégal"] = true, ["Service public"] = true }

local function categoryData(ply)
    local all = DarkRP and call(DarkRP.getCategories) or {}
    local out = {}
    for kind, list in pairs(tbl(all)) do
        out[kind] = {}
        for _, cat in ipairs(tbl(list)) do
            local visible = true
            if type(cat.canSee) == "function" then visible = call(cat.canSee, ply) == true end
            out[kind][cat.name] = { order = num(cat.sortOrder) or 100, visible = visible, color = hexColor(cat.color), couleur = hexLibre(cat.color) }
        end
    end
    return out
end
local function visible(categories, kind, item, ply)
    local cat = tbl(categories[kind])[item.category]
    if cat and not cat.visible then return false end
    if type(item.canSee) == "function" and not call(item.canSee, ply) then return false end
    return true
end
local function insert(rows, row, item, kind, key, categories, action)
    local cat = tbl(categories[kind])[item.category]
    row._categoryOrder = cat and cat.order or 100
    row._order = num(item.sortOrder) or num(key) or 100
    row._kindOrder = KIND_ORDER[kind] or 0
    if kind ~= "jobs" and cat and cat.color then row.color = cat.color end
    rows[#rows + 1] = row
    actions[row.id] = { row = row, kind = action.kind, item = item, teamId = action.teamId, ammoId = action.ammoId }
end
local function finish(rows)
    table.sort(rows, function(a, b)
        if a._kindOrder ~= b._kindOrder then return a._kindOrder < b._kindOrder end
        if a._categoryOrder ~= b._categoryOrder then return a._categoryOrder < b._categoryOrder end
        if a.g ~= b.g then return a.g < b.g end
        if a._order ~= b._order then return a._order < b._order end
        return a.id < b.id
    end)
    for _, row in ipairs(rows) do row._categoryOrder, row._order, row._kindOrder, row._otherJob, row._raisons = nil, nil, nil, nil, nil end
end





local PREFER_ARC9 = true
local weaponPreview = {}
local function weaponModel(item)
    local class = item.entity
    if not PREFER_ARC9 or type(class) ~= "string" then return item.model end
    local found = weaponPreview[class]
    if found == nil then
        local swep = weapons and call(weapons.GetStored, class)


        local mirror = type(swep) == "table" and (swep.WorldModelMirror or (swep.MirrorVMWM and swep.ViewModel))
        found = type(mirror) == "string" and mirror:lower():match("^models/.+%.mdl$") ~= nil


            and (call(util.IsValidModel, mirror) == true or call(file.Exists, mirror, "GAME") == true) and mirror or false
        weaponPreview[class] = found
    end
    return found or item.model
end

local function setPreview(row, path)
    if type(path) == "string" and path ~= "" then row.model, row.models = path, { path } end
end

local BUYHOOK = { entity = "canBuyCustomEntity", gun = "canBuyPistol", shipment = "canBuyShipment", ammo = "canBuyAmmo" }
local function purchase(row, item, kind, ply)
    local cfg = tbl(GAMEMODE and GAMEMODE.Config)
    local applyAllowed = kind ~= "gun" or cfg.restrictbuypistol == true


    if kind == "gun" and type(item.allowed) == "table" and next(item.allowed) == nil then applyAllowed = false end
    common(row, item, ply, applyAllowed)
    if kind == "shipment" and not has(item.allowed, ply:Team()) then
        row._otherJob = true
        reject(row, "Réservé à un autre métier")
    end
    if (kind == "gun" or kind == "ammo") and cfg.noguns then reject(row, "Armement désactivé sur le serveur") end
    if kind == "gun" and cfg.enablebuypistol == false then reject(row, "Achat à l’unité désactivé") end
    if (kind == "entity" or kind == "shipment") and not item.allowPurchaseWhileDead and call(ply.Alive, ply) == false then reject(row, "Vous devez être en vie") end
    local price = kind == "gun" and item.pricesep or item.price
    if type(item.getPrice) == "function" then price = call(item.getPrice, ply, price) end
    if hook and type(hook.Run) == "function" then
        local ok, allowed, suppress, message, override = pcall(hook.Run, BUYHOOK[kind], ply, item)
        if not ok then reject(row, "Disponibilité à vérifier")
        else
            if allowed == false then reject(row, text(message) ~= "" and text(message) or "Achat indisponible") end
            if num(override) then price = override end
        end
    end
    row.p = num(price)
    if not row.p or row.p < 0 then reject(row, "Prix indisponible")
    else
        local money = num(var(ply, "money"))
        if not money then reject(row, "Solde en cours de chargement")
        elseif money < row.p then reject(row, "Fonds insuffisants") end
    end
    if kind == "entity" then
        local maximum = item.max
        if type(item.getMax) == "function" then maximum = call(item.getMax, ply) end
        row.m = num(maximum)
        row.o = row.m and (row.m == 0 and "Illimité" or tostring(row.m) .. " maximum") or "Limite vérifiée par le serveur"

        if type(ply.customEntityLimitReached) == "function" and call(ply.customEntityLimitReached, ply, item) then
            reject(row, "Limite d’objets atteinte")
        end
    elseif kind == "shipment" then
        row.o = num(item.amount) and tostring(item.amount) .. " unités" or "Cargaison"
        row.tags = { "Cargaison" }
    elseif kind == "ammo" then

        local amount = num(item.amountGiven) or num(item.amount)
        row.o = amount and tostring(amount) .. " munitions" or "Munitions"
        row.tags = { "Munitions" }
    else row.o, row.tags = "À l’unité", { "À l’unité" } end
    row.cta = row.locked and row.lockReason or "Acheter"


    local R = KAVEN.Rachats
    if R and type(R.LigneF4) == "function" then
        local ligne = call(R.LigneF4, kind, item)
        if type(ligne) == "string" and ligne ~= "" then row.d = ligne .. (row.d ~= "" and (" " .. row.d) or "") end
    end
end

function F.Snapshot()
    actions = {}
    local sections = { metiers = {}, entites = {}, armement = {}, boutique = {}, regles = {} }
    local payload = { player = {}, players = player.GetCount(), maxPlayers = game.MaxPlayers(), sections = sections, ruleVersion = RULES_VERSION,
        links = { discord = "https://discord.gg/kavenrp", workshop = "https://steamcommunity.com/sharedfiles/filedetails/?id=3805709067", boutique = "https://kavenrp.fr/boutique", regles = "https://kavenrp.fr/reglement" },
        shop = { available = false, url = "https://kavenrp.fr/boutique", message = "La boutique est accessible sur kavenrp.fr." } }
    for i, rule in ipairs(RULES) do
        sections.regles[i] = { id = "rule:" .. i, g = rule.g, n = rule.n, o = rule.o, d = rule.d,
            w = rule.w, tags = {}, models = {}, vip = false, locked = false, canBuy = false, cta = "Compris" }
    end
    local ply = LocalPlayer()
    if not IsValid(ply) then return payload end
    local myJob = tbl(tbl(RPExtraTeams)[ply:Team()])
    local myLevel = num(var(ply, "level"))
    local xpNext = num(call(ply.getMaxXP, ply))
    local mult = num(tbl(LevelSystemConfiguration).XPMult)

    if not xpNext and myLevel and KAVEN.XP and KAVEN.XP.Seuil then xpNext = KAVEN.XP.Seuil(myLevel) end
    if not xpNext and myLevel and mult then xpNext = (10 + myLevel * (myLevel + 1) * 90) * mult end
    payload.player = { name = text(ply:Nick()), job = text(var(ply, "job") or myJob.name or team.GetName(ply:Team())),
        jobId = validCommand(myJob.command) and "job:" .. myJob.command or nil,
        model = call(ply.GetModel, ply), salary = num(var(ply, "salary")) or num(myJob.salary), money = num(var(ply, "money")),
        level = myLevel, xp = num(var(ply, "xp")), xpNext = xpNext, vip = vip(ply) }
    payload.favoris = F.Favoris(ply)


    local MS = KAVEN.MetierSemaine
    local semaineCmd, semaineFin = "", 0
    if MS and MS.Courant then semaineCmd, semaineFin = MS.Courant() end
    if validCommand(semaineCmd) then
        payload.semaine = { id = "job:" .. semaineCmd, fin = semaineFin, ligne = text(MS.Ligne(semaineCmd)), bonus = 50 }
    end


    local categories = categoryData(ply)
    for key, item in pairs(tbl(RPExtraTeams)) do
        local teamId = item.team or key
        if validCommand(item.command) and visible(categories, "jobs", item, ply) then
            local row = base("job:" .. item.command, item, item.category or "Autres métiers", ply)

            local cj = tbl(categories.jobs)[item.category]
            if cj and cj.couleur and not MAQUETTE[item.category] then row.color = cj.couleur end



            if item.kaven_bientot then
                row.g, row.color, row.vip, row.l = "Bientôt disponible", "#9AA9A7", false, nil
                reject(row, "Bientôt disponible")
            end
            row.s, row.u = num(item.salary), team.NumPlayers(teamId)
            if payload.semaine and payload.semaine.id == row.id then
                row.semaine = true
                row.d = payload.semaine.ligne .. (row.d ~= "" and (" " .. row.d) or "")
            end
            local maximum = num(item.max) or 0
            row.unlimited = maximum == 0
            row.m = maximum % 1 ~= 0 and math.floor(maximum * payload.players) or maximum
            row.w = weaponNames(item.weapons)
            common(row, item, ply, true, true)
            if ply:Team() == teamId then reject(row, "Métier actuel") end
            if maximum ~= 0 and row.u >= row.m and not founder(ply) then reject(row, "Métier complet") end
            if item.admin == 1 and not call(ply.IsAdmin, ply) then reject(row, "Réservé aux administrateurs") end
            if (num(item.admin) or 0) > 1 and not call(ply.IsSuperAdmin, ply) then reject(row, "Réservé aux superadministrateurs") end
            local from = item.NeedToChangeFrom
            if type(from) == "number" and ply:Team() ~= from or type(from) == "table" and not has(from, ply:Team()) then
                reject(row, "Un autre métier est requis")
            end


            if hook and type(hook.Run) == "function" then
                local ok, allowed, reason = pcall(hook.Run, "playerCanChangeTeam", ply, teamId, false)
                if not ok then reject(row, "Disponibilité du métier à vérifier")
                elseif allowed == false then
                    reject(row, text(reason) ~= "" and text(reason) or "Changement de métier indisponible")
                end
            end
            local vote = needsVote(item, ply, teamId)
            if vote == nil then reject(row, "Disponibilité du vote à vérifier") end
            if vote and type(item.canStartVote) == "function" and not call(item.canStartVote, ply) then reject(row, "Vote indisponible") end
            row.vote = vote == true
            row.cta = row.locked and row.lockReason or row.vote and "Lancer un vote" or "Prendre ce métier"








            if row.locked and row._raisons == 1 and type(row.lockReason) == "string"
                and string.sub(row.lockReason, 1, #"Test d'entrée") == "Test d'entrée" then
                row.clic = true
            end
            row._raisons = nil
            local preferred = DarkRP and call(DarkRP.getPreferredJobModel, teamId)
            if has(row.models, preferred) then row.model = preferred end
            insert(sections.metiers, row, item, "jobs", key, categories, { kind = "job", teamId = teamId })
            if item.kaven_bientot then row._categoryOrder = math.huge end
        end
    end




    for key, item in pairs(tbl(DarkRPEntities)) do
        if validCommand(item.cmd) and visible(categories, "entities", item, ply) then
            local row = base("entity:" .. item.cmd, item, item.category or "Entités", ply)
            purchase(row, item, "entity", ply)
            if not row._otherJob then
                insert(sections.entites, row, item, "entities", key, categories, { kind = "entity" })
            end
        end
    end
    for key, item in pairs(tbl(CustomShipments)) do
        if type(item.name) == "string" and item.name ~= "" then
            local preview = weaponModel(item)
            if item.separate and visible(categories, "weapons", item, ply) then
                local row = base("gun:" .. item.name, item, item.category or "À l’unité", ply)
                setPreview(row, preview)
                purchase(row, item, "gun", ply)
                if not row._otherJob then
                    insert(sections.armement, row, item, "weapons", key, categories, { kind = "gun" })
                end
            end
            if not item.noship and visible(categories, "shipments", item, ply) then
                local row = base("shipment:" .. item.name, item, item.category or "Cargaisons", ply)
                setPreview(row, preview)
                purchase(row, item, "shipment", ply)
                if not row._otherJob then
                    insert(sections.armement, row, item, "shipments", key, categories, { kind = "shipment" })
                end
            end
        end
    end
    for key, item in pairs(tbl(GAMEMODE and GAMEMODE.AmmoTypes)) do
        local ammoId = item.id or key
        if (type(ammoId) == "number" or type(ammoId) == "string") and visible(categories, "ammo", item, ply) then
            local row = base("ammo:" .. tostring(ammoId), item, item.category or "Munitions", ply)
            purchase(row, item, "ammo", ply)
            if not row._otherJob then
                insert(sections.armement, row, item, "ammo", key, categories, { kind = "ammo", ammoId = ammoId })
            end
        end
    end
    finish(sections.metiers); finish(sections.entites); finish(sections.armement)
    return payload
end

function F.Act(id, selectedModel)
    if type(id) ~= "string" or #id > 512 then return false, "Action invalide" end


    F.Snapshot()
    local action = actions[id]



    if action and action.kind == "job" then
        local pris, message = hook.Run("KavenF4_ClicMetier", action.teamId, action.item, action.row)
        if pris == true then return true, isstring(message) and message or "" end
    end
    if not action or not action.row.canBuy then
        return false, action and action.row.lockReason or "Cette action n’est plus disponible"
    end
    local item, row = action.item, action.row
    if action.kind == "job" then
        if selectedModel ~= nil and selectedModel ~= "" then
            if type(selectedModel) ~= "string" or not has(row.models, selectedModel) then return false, "Modèle non autorisé pour ce métier" end
            if not DarkRP or type(DarkRP.setPreferredJobModel) ~= "function" then return false, "Sélection de modèle indisponible" end
            local ok = pcall(DarkRP.setPreferredJobModel, action.teamId, selectedModel)
            if not ok then return false, "Le modèle n’a pas pu être sélectionné" end
        end
        RunConsoleCommand("darkrp", (row.vote and "vote" or "") .. item.command)
    elseif action.kind == "entity" then RunConsoleCommand("darkrp", item.cmd)
    elseif action.kind == "gun" then RunConsoleCommand("darkrp", "buy", item.name)
    elseif action.kind == "shipment" then RunConsoleCommand("darkrp", "buyshipment", item.name)
    elseif action.kind == "ammo" then RunConsoleCommand("darkrp", "buyammo", tostring(action.ammoId))
    else return false, "Action inconnue" end
    return true, "Demande envoyée au serveur"
end

