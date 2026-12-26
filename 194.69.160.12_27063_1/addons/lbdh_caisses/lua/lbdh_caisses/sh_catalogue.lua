-- oink.industries
-- lua source: addons/lbdh_caisses/lua/lbdh_caisses/sh_catalogue.lua
--[[
    LBDH - Intendance : catalogue des objets, construit depuis la configuration.
    Meme ordre et memes identifiants sur le serveur et le client.

    Identifiants :
      skin:<famille>:<accessoire ARC9>   ex. skin:k98:lbdh_finition_neuve
      extra:<id lbdh_extras>             ex. extra:tenue
      lot:<id>                           lots repetables (argent, xp)
]]

local C = LBDH_Caisses.Config

function LBDH_Caisses.IdSkin(famille, att)
    return "skin:" .. famille .. ":" .. att
end

-- Camp et style d'un skin (28/09) : ce que trient les caisses de la gamme (types, camp, styles).
-- Armes americaines ; toutes les autres familles sont allemandes.
local FAMILLES_US = {
    garand = true, springfield = true, m1a1 = true, m1a1para = true, ithaca = true, bar = true, bazooka = true,
    waw_bazooka = true, m1919 = true, waw_m1919 = true, thompson = true, tommy = true, m3 = true,
    m1911 = true, browninghp = true, sw1917 = true,
}
local CAMOS = {
    automne = true, bruyere = true, epicea = true, feuillage = true, filet = true, fougere = true, herbes = true,
    jute = true, lierre = true, tarnnetz = true, toile_od = true, vertgris = true, zeltbahn = true,
}
local HIVER = { f_chaux = true, chaulage = true, hiver = true, neige = true }
-- chars : habillages (filets, branches, sacs) et chars du depot (usine, convoi, prises)
local HABILLAGES = {
    enl_branchages = true, filet_garni = true, fortune = true, bocage = true, enl_paquetage = true, enl_maillons = true,
    enl_arrimage = true, enl_jupes = true, enl_sacs = true, enl_m24_paquetage = true, enl_p3_bricole = true, enl_bomb = true,
}
local DEPOT = { usine = true, convoi = true, rescape = true, enl_prise_us = true, atelier = true, pinceau = true }

local function Debut(s, p) return string.sub(s, 1, #p) == p end

-- Styles d'arme : usure, finition, camo, hiver, us, de, histoire, apparat.
-- Styles de char : draps, legende, habil, depot, peint.
function LBDH_Caisses.StyleDe(o)
    local a = tostring(o.att or "")
    if o.filtre == "chars" then
        if Debut(a, "drap_") then return "draps" end
        if o.rareteBase == "heroique" or o.rareteBase == "legendaire" then return "legende" end
        if HABILLAGES[a] then return "habil" end
        if DEPOT[a] or Debut(a, "normandie") then return "depot" end
        return "peint"
    end
    local prefixe = "lbdh_skin_" .. tostring(o.famille or "") .. "_"
    if Debut(a, prefixe) then a = string.sub(a, #prefixe + 1) end
    if Debut(a, "lbdh_finition_") then a = "f_" .. string.sub(a, 15) end
    if Debut(a, "etat") then return "usure" end
    if HIVER[a] then return "hiver" end
    if Debut(a, "gravure") or Debut(a, "h_") then return "apparat" end
    if Debut(a, "f_") then return "finition" end
    if Debut(a, "m_us") or Debut(a, "m_baz") then return "us" end
    if Debut(a, "m_de") or Debut(a, "m_pf") or a == "kriegsmarine" then return "de" end
    if Debut(a, "p_") or Debut(a, "m_red") then return "histoire" end
    if CAMOS[(string.gsub(a, "%d+$", ""))] then return "camo" end
    return "autre"
end

-- Rayon de l'accueil d'une caisse (C.Categories).
function LBDH_Caisses.CategorieDe(c)
    return c.categorie or (c.filtre == "chars" and "chars") or "toutes"
end

-- Volatilite d'une caisse, 1 (reguliere) a 5 (extreme) : de combien un tirage s'ecarte de la cote moyenne de
-- la caisse (ecart-type / moyenne des cotes C.Valeurs, ponderees par ses chances). Calculee, jamais fixee :
-- le 29/09 il ne comprenait pas qu'une caisse chere soit « extreme » (valeur posee a la main). Ainsi
-- l'Ecrin (que du Legendaire) est reguliere, la Caisse du fantassin (souvent peu, parfois un Legendaire)
-- la plus volatile. Seuils poses sur les 28 caisses du 28/09 (0,00 a 1,54).
function LBDH_Caisses.Volatilite(c)
    local total, somme, carres = 0, 0, 0
    for rid, poids in pairs(c.chances or {}) do
        local v = (C.Valeurs or {})[rid] or 0
        if poids > 0 then
            total = total + poids
            somme = somme + poids * v
            carres = carres + poids * v * v
        end
    end
    if total <= 0 or somme <= 0 then return 1 end
    local moy = somme / total
    local cv = math.sqrt(math.max(0, carres / total - moy * moy)) / moy
    return cv < 0.4 and 1 or cv < 0.75 and 2 or cv < 1.05 and 3 or cv < 1.35 and 4 or 5
end

-- Reconstruit tout le catalogue depuis la configuration (aussi apres un reglage de l'onglet Gestion,
-- sh_gestion.lua). silencieux : une rarete inconnue n'est pas signalee (la Gestion a pu la supprimer et
-- reclasser l'objet juste apres).
local function Construire(silencieux)
    local objets, parId, parRarete, familleDeClasse, familles = {}, {}, {}, {}, {}
    local rangRarete = {}

    for i, r in ipairs(C.Raretes) do
        rangRarete[r.id] = i
        parRarete[r.id] = {}
    end

    local function Ajouter(o)
        if not rangRarete[o.rarete] and not silencieux then
            ErrorNoHalt("[LBDH Caisses] rarete inconnue « " .. tostring(o.rarete) .. " » pour " .. o.id .. "\n")
        end
        o.poids = o.poids or 1
        o.rareteBase = o.rarete   -- rarete de la configuration (la Gestion peut la changer)
        if o.type == "skin" then
            -- camp : « us » / « de » pour les armes, celui du vehicule (« us » / « ger ») pour les chars
            if o.filtre == "chars" then
                local v = LBDH_Blindes and LBDH_Blindes.Vehicules and LBDH_Blindes.Vehicules[o.vehicule or ""]
                o.camp = v and v.camp or nil
            else
                o.camp = FAMILLES_US[o.famille] and "us" or "de"
            end
            o.style = LBDH_Caisses.StyleDe(o)
        end
        objets[#objets + 1] = o
        parId[o.id] = o
        if parRarete[o.rarete] then table.insert(parRarete[o.rarete], o) end
    end

    for _, fam in ipairs(C.Familles) do
        familles[fam.id] = fam
        for _, cls in ipairs(fam.classes) do familleDeClasse[cls] = fam.id end

        for _, f in ipairs(C.Finitions[fam.finitions or ""] or {}) do
            Ajouter({ id = LBDH_Caisses.IdSkin(fam.id, f.att), type = "skin", genre = "finition",
                famille = fam.id, att = f.att, nom = f.nom, titre = fam.nom, rarete = f.rarete, filtre = fam.type })
        end
        -- Skins realistes propres a l'arme (feuillage, crosse gravee, gravure, finitions
        -- historiques) : memes regles que les finitions (emplacement FINITION, skin du modele).
        -- la finition de base (usure de campagne, 02/10) est a tout le monde : pas dans les caisses
        local base = C.FinitionDeBase and ("lbdh_skin_" .. fam.id .. "_" .. C.FinitionDeBase)
        for _, f in ipairs((C.Skins or {})[fam.id] or {}) do
            if f.att ~= base then
                Ajouter({ id = LBDH_Caisses.IdSkin(fam.id, f.att), type = "skin", genre = "finition",
                    famille = fam.id, att = f.att, nom = f.nom, titre = fam.nom, rarete = f.rarete, filtre = fam.type })
            end
        end
        if fam.peintures then
            for _, p in ipairs(C.Peintures) do
                Ajouter({ id = LBDH_Caisses.IdSkin(fam.id, p.att), type = "skin", genre = "peinture",
                    famille = fam.id, att = p.att, nom = p.nom, titre = fam.nom, rarete = p.rarete, filtre = fam.type })
            end
        end
    end

    -- Camouflages de chars (addon lbdh_blindes, charge avant l'Intendance) : un objet par char et
    -- par camouflage, tires seulement par la caisse du parc blinde (caisse.filtre = "chars").
    if LBDH_Blindes and LBDH_Blindes.ObjetsCaisses then
        for _, o in ipairs(LBDH_Blindes.ObjetsCaisses()) do Ajouter(o) end
        local c = LBDH_Blindes.Caisse
        local deja = false
        for _, x in ipairs(C.Caisses) do
            if c and x.id == c.id then deja = true end
        end
        -- reglages de lbdh_caisses par-dessus (prix, chances, volatilite du 28/09)
        local sur = c and (C.Surcharges or {})[c.id]
        if sur then for k, v in pairs(sur) do c[k] = table.Copy and istable(v) and table.Copy(v) or v end end
        -- (01/10 : gamme a 5 caisses, C.CaisseParcBlinde = false : ses camouflages sortent des autres caisses)
        if c and not deja and C.CaisseParcBlinde ~= false then
            -- avant les caisses de prestige des chars (25/09 : le parc blinde ouvre la serie des chars) et
            -- avant les tuiles « bientot »
            local pos = #C.Caisses + 1
            for i, x in ipairs(C.Caisses) do
                if x.bientot or x.filtre == "chars" then pos = i break end
            end
            table.insert(C.Caisses, pos, c)
        end
    end

    for _, e in ipairs(C.Extras) do
        Ajouter({ id = "extra:" .. e.extra, type = "extra", extra = e.extra, nom = e.nom, titre = "Extra",
            rarete = e.rarete, filtre = "extras", arme = e.arme, poids = e.poids, caisses = e.caisses })
    end

    for _, l in ipairs(C.Lots) do
        Ajouter({ id = "lot:" .. l.id, type = "lot", lot = l.type, valeur = l.valeur, nom = l.nom, titre = "Lot",
            rarete = l.rarete, poids = l.poids, repetable = true, filtre = "lots", arme = l.arme, caisses = l.caisses })
    end

    LBDH_Caisses.Objets = objets
    LBDH_Caisses.ObjetParId = parId
    LBDH_Caisses.ParRarete = parRarete
    LBDH_Caisses.FamilleDeClasse = familleDeClasse
    LBDH_Caisses.Familles = familles
    LBDH_Caisses.RangRarete = rangRarete
end
LBDH_Caisses.ConstruireCatalogue = Construire
Construire()

function LBDH_Caisses.RareteInfo(id)
    return C.Raretes[LBDH_Caisses.RangRarete[id] or 0]
end

function LBDH_Caisses.CaisseInfo(id)
    for _, c in ipairs(C.Caisses) do
        if c.id == id then return c end
    end
end

-- Un extra ne sort d'une caisse que si lbdh_extras est charge : c'est lui qui le livre
-- (retire du serveur le 12/09 jusqu'a la mise a jour). Lu a l'execution : lbdh_caisses
-- charge avant lbdh_extras (ordre alphabetique des autorun).
-- caisse (facultatif) : une caisse a filtre ne donne que ses objets (parc blinde -> chars),
-- les autres ne donnent de camouflage de char qu'avec chars = true. Gamme du 28/09 : types, camp et
-- styles restreignent encore (tous les criteres a la fois).
-- Genre d'objets qu'une caisse vise (armes, chars, extras), retraits et exclusions mis a part : l'onglet
-- Gestion s'en sert pour lister les caisses d'un objet et compter leur contenu.
function LBDH_Caisses.CaisseVise(c, o)
    -- caisses (18/12) : objet reserve a certaines caisses (biere et cigarettes : la Valise du permissionnaire)
    if o.caisses and not o.caisses[c.id] then return false end
    local gain = o.type == "extra" or o.type == "lot"
    if c.seulementGains then return gain end
    if c.sansGains and gain then return false end
    if c.filtre == "chars" then return o.filtre == "chars" end
    if o.filtre == "chars" then return c.chars == true end
    return true
end

-- « ger » (lbdh_blindes) et « de » (armes) désignent le même camp.
local function MemeCamp(c) return c == "ger" and "de" or c end

function LBDH_Caisses.ObjetDisponible(o, caisse)
    -- retire par la Gestion (de toutes les caisses, ou de celle-ci) : ceux qui l'ont le gardent
    if o.retire then return false end
    if caisse and caisse.exclus and caisse.exclus[o.id] then return false end
    -- caisses (18/12) : objet reserve a certaines caisses (biere et cigarettes : la Valise du permissionnaire)
    if caisse and o.caisses and not o.caisses[caisse.id] then return false end
    -- caisse a gains (28/09) : guitare, niveaux, affichage de medaille et extras passent ses criteres
    local gain = o.type == "extra" or o.type == "lot"
    -- caisse d'extras (01/10) : rien que les gains ; sansGains : rien que des skins
    if caisse and caisse.seulementGains and not gain then return false end
    if caisse and caisse.sansGains and gain then return false end
    if caisse and not (gain and caisse.gains) then
        if caisse.filtre and o.filtre ~= caisse.filtre then return false end
        -- chars = true (01/10) : une caisse d'armes donne aussi les camouflages de chars
        if not caisse.filtre and o.filtre == "chars" and not caisse.chars then return false end
        if caisse.types and not caisse.types[o.filtre] then return false end
        -- camp : les armes disent « de », les chars « ger » (lbdh_blindes). Sans ce repli,
        -- l'Arsenal allemand (« de ») ne tirerait AUCUN char allemand -- vu le 03/10 en
        -- ouvrant les chars aux deux Arsenaux.
        if caisse.camp and MemeCamp(o.camp) ~= MemeCamp(caisse.camp) then return false end
        if caisse.styles and not caisse.styles[o.style or ""] then return false end
    end
    if o.type == "lot" then
        -- affichage de medaille : credite une demande de !mamedaille (lbdh_medailles, pack du 18/09)
        -- (serveur : seulement si les demandes de sv_demandes.lua sont chargees, sinon le credit se perdrait)
        if o.lot == "medaille" then
            if SERVER then return LBDH_Medailles ~= nil and LBDH_Medailles.EnvoyerMesDemandes ~= nil end
            return LBDH_Medailles ~= nil
        end
        -- niveaux : systeme de niveaux DarkRP (darkrp_leveling_system_fixed)
        if o.lot == "niveaux" and SERVER then
            local meta = FindMetaTable and FindMetaTable("Player")
            return meta ~= nil and meta.addLevels ~= nil
        end
        -- biere (18/12) : seulement si l'addon lbdh_biere_cigarettes est charge (sa classe de base existe)
        if o.lot == "biere" then
            return o.arme ~= nil and weapons ~= nil and weapons.GetStored ~= nil and weapons.GetStored(o.arme) ~= nil
        end
        return true
    end
    if o.type ~= "extra" then return true end
    -- guitare : seulement si l'arme existe (item Workshop monte sur le serveur)
    if o.arme and not (weapons and weapons.GetStored and weapons.GetStored(o.arme)) then return false end
    if SERVER then return LBDH_Extras ~= nil and LBDH_Extras.Grant ~= nil end
    return LBDH_Extras ~= nil
end

-- Objets a collectionner (ni lots ni repli) : ce que compte « Ma collection ».
function LBDH_Caisses.Collectionnables()
    local out = {}
    for _, o in ipairs(LBDH_Caisses.Objets) do
        if not o.repetable then out[#out + 1] = o end
    end
    return out
end

-- Seuls les skins se vendent (a l'Intendance ou entre joueurs) : un extra est livre
-- par lbdh_extras et un lot est consomme a l'ouverture.
function LBDH_Caisses.Vendable(o)
    return istable(o) and o.type == "skin" and not o.repetable
end

-- Ce que l'Intendance paie pour un objet (0 : invendable).
function LBDH_Caisses.ValeurObjet(o)
    if not LBDH_Caisses.Vendable(o) then return 0 end
    return C.Valeurs[o.rarete] or 0
end

function LBDH_Caisses.EstProprietaire(ply)
    return IsValid(ply) and ply:IsPlayer() and C.Proprietaires[ply:SteamID64() or ""] == true
end

-- « STEAM_0:1:123 » ou « 7656119... » -> SteamID64 (chaine), nil si illisible.
function LBDH_Caisses.NormaliserSid(str)
    str = string.Trim(tostring(str or ""))
    if string.match(str, "^%d+$") and #str >= 15 and #str <= 20 then return str end
    if string.match(str, "^STEAM_%d:%d:%d+$") then
        local s64 = util.SteamIDTo64(str)
        if s64 and s64 ~= "0" then return s64 end
    end
    return nil
end

-- Le joueur a-t-il gagne le skin `att` pour l'arme `wep` ? Appele par le verrou des
-- finitions ARC9 (arc9_lbdh/lua/arc9/common/sh_lbdh_finitions.lua).
function LBDH_Caisses.PossedeFinition(ply, att, wep)
    local fam = IsValid(wep) and LBDH_Caisses.FamilleDeClasse[wep:GetClass()]
    if not fam then return false end
    local id = LBDH_Caisses.IdSkin(fam, att)
    if not LBDH_Caisses.ObjetParId[id] then return false end -- combinaison hors catalogue
    return LBDH_Caisses.Possede(ply, id)
end

