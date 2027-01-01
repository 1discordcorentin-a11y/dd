-- oink.industries
-- lua source: addons/lp_tenues/lua/lp_tenues/sh_pn.lua
--[[-------------------------------------------------------------------------
    lp_tenues 1.6.0 : tenue modulable de la Police nationale (pack « pn_tenues », partagé)

    Le pack (models/pn_tenues/, addon du serveur) a un modèle par visage ; le haut, le pantalon, le gilet…
    sont des pièces du modèle AUXQUELLES le pack pose une texture (polo bleu / noir / blanc sur la même forme),
    plus des accessoires accrochés (ceinturon, holster, gilets équipés). Tout cela est fait par sa fonction
    PNTenues.Appliquer(ent, tenue) : on ne refait rien, on lui donne les choix du vestiaire.

    Ici : un adaptateur (voir sh_tenues.lua) qui présente les listes du pack comme des groupes de lp_tenues.
      - identifiants FIXES par rubrique (ce sont eux qui sont enregistrés en base) : 1 haut, 2 pantalon,
        3 coiffe, 4 gilet, 5 chaussures, 6 ceinturon, 7 holster, 8 cuisse gauche ;
      - valeur enregistrée = rang du choix dans la liste du pack, moins 1 (0 = premier choix) ;
      - 1.6.5 : le GRADE (rubrique 10) et l'ÉCUSSON (rubrique 9) se choisissent comme le reste, sans restriction.
        LPTenues.Config.PN.Automatique = { grade = true } remet une rubrique en automatique (lp_police) ;
      - le skin du modèle (« Variante ») est la version du visage (barbe, cheveux).
    Aucun fichier du pack n'est modifié. Sans le pack, ce fichier ne fait rien.
---------------------------------------------------------------------------]]
local cfg = LPTenues.Config.PN or {}
local DOSSIER = "models/pn_tenues/"

local RUBRIQUES = {
    { id = 1, cle = "haut",      libelle = "Haut",          liste = "Hauts" },
    { id = 10, cle = "grade",    libelle = "Grade",         liste = "Grades" },      -- 1.6.5
    { id = 9, cle = "ecusson",   libelle = "Écusson",       liste = "Ecussons" },    -- 1.6.5
    { id = 2, cle = "pantalon",  libelle = "Pantalon",      liste = "Pantalons" },
    { id = 3, cle = "coiffe",    libelle = "Coiffe",        liste = "Coiffes" },
    { id = 4, cle = "gilet",     libelle = "Gilet",         liste = "Gilets" },
    { id = 5, cle = "rangers",   libelle = "Chaussures",    liste = "Rangers" },
    { id = 6, cle = "ceinturon", libelle = "Ceinturon",     liste = "Ceinturons", accessoire = true },
    { id = 7, cle = "holster",   libelle = "Holster",       liste = "Holsters",   accessoire = true },
    { id = 8, cle = "cuisse",    libelle = "Cuisse gauche", liste = "CuisseGauche", accessoire = true },
}

local PN = {}
LPTenues.PN = PN
PN.Rubriques = RUBRIQUES

-- 1.6.5 : rubrique remise en automatique par la configuration (grade, écusson) ?
local function automatique(cle)
    return istable(cfg.Automatique) and cfg.Automatique[cle] == true
end
PN.Automatique = automatique

local function pret()
    return PNTenues ~= nil and PNTenues.Appliquer ~= nil and PNTenues.EstTenue ~= nil
end

function PN.Concerne(ent)
    return pret() and PNTenues.EstTenue(ent) == true
end

local function pack(ent)
    return PNTenues.Pack and PNTenues.Pack(ent) or ""
end

-- un choix du pack est-il proposé pour ce modèle ? (choix retiré, ou propre à un autre pack de tenues)
local function propose(choix, p)
    if not istable(choix) then return true end
    if choix.retire then return false end
    if choix.pack ~= nil and choix.pack ~= p then return false end
    return true
end

function PN.Groupes(ent)
    local out = {}
    if not pret() then return out end
    local p = pack(ent)
    for _, r in ipairs(RUBRIQUES) do
        local liste = PNTenues[r.liste]
        if istable(liste) and #liste > 1 and not automatique(r.cle) then
            local g = { id = r.id, nom = r.cle, libelle = r.libelle, num = math.min(#liste, 256), options = {}, court = {} }
            for n = 1, g.num do
                local c = liste[n]
                local nom = istable(c) and c.nom or tostring(c)
                local fam = istable(c) and c.famille or nil
                -- dans la ligne de l'éditeur : « SIG · GK » ; dans la liste par famille : « GK »
                g.options[n - 1] = (fam and r.accessoire) and (fam .. " · " .. nom) or nom
                g.court[n - 1] = nom
                if fam then g.familles = g.familles or {} g.familles[n - 1] = fam end
                if not propose(c, p) then g.saute = g.saute or {} g.saute[n - 1] = true end
            end
            out[#out + 1] = g
        end
    end
    local g, e = automatique("grade"), automatique("ecusson")
    if g and e then out.note = "Grade et écusson : automatiques (ton grade, ta spécialité)."
    elseif g then out.note = "Grade : automatique (ton grade dans la police)."
    elseif e then out.note = "Écusson : automatique (ta spécialité)." end
    return out
end

---------------------------------------------------------------- grade et écusson automatiques
-- joueur dont on lit le grade : le joueur habillé, ou soi-même pour un aperçu
local function porteur(ent)
    if IsValid(ent) and ent:IsPlayer() then return ent end
    if CLIENT then return LocalPlayer() end
end

function PN.Grade(ply)
    if not IsValid(ply) or not LPPolice or not LPPolice.Corps then return nil end
    local l = (cfg.Grades or {})[LPPolice.Corps(ply) or ""]
    local g = l and l[ply:GetNW2Int("LPPol_GradeNum", 0)]
    if g and PNTenues.Grades and PNTenues.Grades[g] then return g end
end

function PN.Ecusson(ply)
    local e = cfg.Ecussons or {}
    local n = e.defaut
    if IsValid(ply) and LPPolice and LPPolice.Corps then
        if LPPolice.Corps(ply) == "raid" and e.raid then
            n = e.raid
        elseif LPPolice.Specialites then
            local spes = LPPolice.Specialites(ply)
            for _, id in ipairs(cfg.OrdreEcussons or {}) do
                if spes[id] and e[id] then n = e[id] break end
            end
        end
    end
    if n and PNTenues.Ecussons and PNTenues.Ecussons[n] then return n end
end

-- valeurs de lp_tenues (0 = premier choix) → table « tenue » du pack
function PN.Tenue(ent, skin, t)
    local tenue = {}
    for _, r in ipairs(RUBRIQUES) do
        local liste = PNTenues[r.liste]
        local n = math.floor(tonumber(t and t[r.id]) or 0) + 1
        if istable(liste) and liste[n] and not automatique(r.cle) then tenue[r.cle] = n end
    end
    local ply = porteur(ent)
    local haut = PNTenues.Hauts and PNTenues.Hauts[tenue.haut or 0]
    -- 1.6.5 : grade et écusson viennent des choix du joueur, sauf rubrique remise en automatique
    if automatique("grade") then tenue.grade = PN.Grade(ply) end
    if automatique("ecusson") then
        tenue.ecusson = PN.Ecusson(ply)
        if istable(haut) and haut.ecusson then tenue.ecusson = haut.ecusson end   -- polo CRS : son écusson
    end
    -- la combinaison est une seule pièce : son bas vient avec elle (forme du modèle, pas un réglage)
    if istable(haut) then
        if haut.pantalon then
            for n, pant in ipairs(PNTenues.Pantalons or {}) do
                if pant.piece == haut.pantalon then tenue.pantalon = n break end
            end
        end
    end
    tenue.version = (tonumber(skin) or 0) + 1
    return tenue
end

---------------------------------------------------------------- aperçu (client) : accessoires accrochés
local function retirerExtras(ent)
    for _, e in pairs(ent.LPTenuesExtras or {}) do
        if IsValid(e) then e:Remove() end
    end
    ent.LPTenuesExtras = nil
end

local function poserMatiere(e, piece, matiere)
    for i, nom in ipairs(e:GetMaterials() or {}) do
        if string.GetFileFromFilename(string.lower(nom)) == piece then e:SetSubMaterial(i - 1, matiere) return end
    end
end

local function extrasApercu(ent, tenue)
    retirerExtras(ent)
    local extras = {}
    local function accrocher(cle, modele)
        local e = ClientsideModel(DOSSIER .. "acc/" .. modele .. ".mdl")
        if not IsValid(e) then return end
        e:SetNoDraw(true)
        e:SetParent(ent)
        e:AddEffects(EF_BONEMERGE)
        extras[cle] = e
        return e
    end
    for _, r in ipairs(RUBRIQUES) do
        local c = r.accessoire and PNTenues[r.liste] and PNTenues[r.liste][tenue[r.cle] or 1]
        if istable(c) and c.modele then accrocher(r.cle, c.modele) end
    end
    local gilet = PNTenues.Gilets and PNTenues.Gilets[tenue.gilet or 0]
    if istable(gilet) and gilet.modele then
        local e = accrocher("gilet", gilet.modele)
        if e then
            if gilet.matiere then poserMatiere(e, gilet.modele, DOSSIER .. "acc/" .. gilet.matiere) end
            if tenue.grade then poserMatiere(e, "pn_grade", DOSSIER .. "pn_grade_" .. tenue.grade) end
        end
    end
    if next(extras) then
        ent.LPTenuesExtras = extras
        ent:CallOnRemove("LPTenues.PN.Extras", retirerExtras)
    end
end

---------------------------------------------------------------- pose
local function appliquer(ent, tenue)
    -- autre modèle qu'à la pose précédente : les textures posées ne correspondent plus (même règle que le pack)
    if ent.pnModele ~= ent:GetModel() then ent:SetSubMaterial() end
    if SERVER and ent:IsPlayer() then
        ent.pnTenue, ent.pnHautAvant = tenue, nil
    end
    PNTenues.Appliquer(ent, tenue)
    if CLIENT then extrasApercu(ent, tenue) end
end

function PN.Appliquer(ent, skin, t)
    if not pret() then return end
    appliquer(ent, PN.Tenue(ent, skin, t))
end

if CLIENT then
    function PN.AppliquerApercu(ent, tenue)
        appliquer(ent, tenue)
    end
end

-- choix portés par un joueur : le pack les publie (« haut=3 gilet=2 … »)
function PN.Lire(ent)
    local t = {}
    local publie = " " .. (ent.GetNWString and ent:GetNWString("pnChoix", "") or "")
    for _, r in ipairs(RUBRIQUES) do
        if not automatique(r.cle) then
            local n = tonumber(string.match(publie, " " .. r.cle .. "=(%d+)"))
            t[r.id] = n and math.max(n - 1, 0) or 0
        end
    end
    return t
end

-- enregistré une seule fois (rechargement du fichier compris)
for i = #LPTenues.Adaptateurs, 1, -1 do
    if LPTenues.Adaptateurs[i].nom == "pn_tenues" then table.remove(LPTenues.Adaptateurs, i) end
end
table.insert(LPTenues.Adaptateurs, { nom = "pn_tenues", Concerne = PN.Concerne, Groupes = PN.Groupes, Appliquer = PN.Appliquer, Lire = PN.Lire })

