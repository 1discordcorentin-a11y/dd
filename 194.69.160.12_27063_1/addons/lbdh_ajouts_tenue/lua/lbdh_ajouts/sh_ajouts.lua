-- oink.industries
-- lua source: addons/lbdh_ajouts_tenue/lua/lbdh_ajouts/sh_ajouts.lua
--[[
    LBDH - Ajouts de tenue : variante selon ce que porte le modele.
    Une meme piece existe pour plusieurs vetements (3 barrettes sur la vareuse, la chemise OU la veste longue) : le catalogue leur
    donne la meme « cle » et une condition « si ». Le joueur choisit une fois ; ce fichier choisit a l'affichage la variante
    qui va avec ce que porte le modele (bodygroups « upper » et « headwear »), et n'affiche rien si aucune ne va
    (galons de chemise sous la vareuse). Les agrafes de medailles (groupes a `materiau`) ont une condition de groupe
    « porte:<bodygroup>:<valeur> » : visibles seulement quand la tenue porte cette medaille.
    Les choix publies et enregistres restent les choix BRUTS : changer de vetement ne perd rien.
]]

local A = LBDH_Ajouts

-- par modele : id des bodygroups « upper » et « headwear », valeurs qui sont une chemise, un calot kaki ou olive
local infos = {}
local function Infos(ent)
    local m = ent:GetModel() or ""
    local r = infos[m]
    if r then return r end
    r = { chemise = {}, veste = {}, coiffe = {}, rangs = {}, n = ent:GetNumBodyGroups() or 0 }
    for _, g in ipairs(ent:GetBodyGroups() or {}) do
        local n = string.lower(g.name or "")
        if n == "rank" then
            -- grade de la vareuse (bodygroup de la tenue) : nom du sous-modele sans .smd
            r.rang = g.id
            for v, sm in pairs(g.submodels or {}) do
                r.rangs[v] = string.gsub(string.lower(sm), "%.smd$", "")
                if sm == "" and not r.rangVide then r.rangVide = v end
            end
        elseif n == "upper" then
            r.haut = g.id
            for v, sm in pairs(g.submodels or {}) do
                sm = string.lower(sm)
                if string.find(sm, "chemise", 1, true) then r.chemise[v] = true end
                if string.find(sm, "veste_longue", 1, true) then r.veste[v] = true end
            end
        elseif n == "headwear" then
            r.tete = g.id
            for v, sm in pairs(g.submodels or {}) do
                sm = string.lower(sm)
                if string.find(sm, "calot_kaki", 1, true) then r.coiffe[v] = "calot_kaki"
                elseif string.find(sm, "garrisoncap", 1, true) then r.coiffe[v] = "calot_olive" end
            end
        end
    end
    infos[m] = r
    return r
end

-- vetements portes par `ent` : { chemise = bool, coiffe = "calot_kaki" | "calot_olive" | nil, porte = fn(nom, v),
-- sig = toutes les valeurs de bodygroups (l'etat qui change la variante affichee) } ;
-- `bg` ({ [id] = valeur }, facultatif) remplace les bodygroups de l'entite (tenue d'essai de l'armoire)
function A.Contexte(ent, bg)
    local r = Infos(ent)
    local function val(id)
        if not id or id < 0 then return 0 end
        if bg then return bg[id] or 0 end
        return ent:GetBodygroup(id) or 0
    end
    local h, t = val(r.haut), val(r.tete)
    local sig = {}
    for id = 0, r.n - 1 do sig[#sig + 1] = val(id) end
    return { chemise = r.chemise[h] == true, veste = r.veste[h] == true, coiffe = r.coiffe[t], sig = table.concat(sig, ","),
        rang = r.rang and r.rangs[val(r.rang)] or nil,
        porte = function(nom, v) return val(ent:FindBodygroupByName(nom)) == v end }
end

local function VaSi(si, ctx)
    if not si then return true end
    if si == "chemise" then return ctx.chemise end
    if si == "veste_longue" then return ctx.veste end
    if si == "vareuse" then return not ctx.chemise and not ctx.veste end
    local nom, v = string.match(si, "^porte:(.+):(%d+)$")
    if nom then return ctx.porte(nom, tonumber(v)) end
    return ctx.coiffe == si
end
A.VaSi = VaSi

local function Va(e, ctx) return VaSi(e.si, ctx) end
A.Va = Va

-- numero (brut) d'une entree du groupe -> numero de la variante portable avec `ctx` (0 = rien)
function A.Variante(groupe, v, ctx)
    if groupe.si and not VaSi(groupe.si, ctx) then return 0 end
    local e = groupe.entrees[v]
    if not e then return 0 end
    if Va(e, ctx) then return v end
    for k, autre in ipairs(groupe.entrees) do
        if autre.cle == e.cle and Va(autre, ctx) then return k end
    end
    return 0
end

-- grade de la chemise ou de la veste longue sans choix a part : celui de la vareuse (bodygroup « rank » de la tenue ; la
-- cle de l'entree termine le nom de son sous-modele : Insignia_Captain_Jacket, rank_2...) - 27/10 soir, son retour : « grades
-- d'epaules ne s'affichent pas sur la veste longue officier »
local function GradeDeLaVareuse(g, ctx)
    if not ctx.rang or not (ctx.chemise or ctx.veste) then return 0 end
    for k, e in ipairs(g.entrees) do
        local c = string.lower(e.cle or "")
        if c ~= "" and string.sub(ctx.rang, -#c) == c and Va(e, ctx) then return k end
    end
    return 0
end

-- 11/11, son retour : en chemise (classe B), le grade se porte au col SEULEMENT ; les galons d'epaule de la vareuse
-- (bodygroup « rank ») restaient visibles sur les epaules de la chemise. Le bodygroup est retire le temps du dessin
-- (pas sur le serveur : sa valeur donne le grade du col, cf. GradeDeLaVareuse, et l'armoire l'enregistre).
-- Rend l'id et la valeur a remettre avec A.RemettreRang, ou nil. Veste longue non concernee (grades d'epaule portes).
function A.MasquerRang(ent)
    if not IsValid(ent) then return end
    local r = Infos(ent)
    if not r.rang or not r.rangVide or not r.haut then return end
    if not r.chemise[ent:GetBodygroup(r.haut) or 0] then return end
    local v = ent:GetBodygroup(r.rang) or 0
    if v == r.rangVide then return end
    ent:SetBodygroup(r.rang, r.rangVide)
    return r.rang, v
end

function A.RemettreRang(ent, id, v)
    if id and IsValid(ent) then ent:SetBodygroup(id, v) end
end

-- numeros bruts { [i] = v } -> numeros a afficher sur `ent`
function A.Adapter(cat, vals, ent)
    local ctx = A.Contexte(ent)
    local out = {}
    for i, g in ipairs(cat.groupes) do
        local v = vals[i] or 0
        if v == 0 and g.id == "Grade (chemise)" then out[i] = GradeDeLaVareuse(g, ctx)
        else out[i] = A.Variante(g, v, ctx) end
    end
    return out
end

-- CIB affiche ? (le CMB passe alors au-dessus : valeur de bodygroup + g.haut / g.vhaut, 28/10)
function A.CIBPorte(cat, aff)
    for i, g in ipairs(cat.groupes) do
        if g.id == "Combat Infantry Badge" then return (aff[i] or 0) > 0 end
    end
    return false
end

