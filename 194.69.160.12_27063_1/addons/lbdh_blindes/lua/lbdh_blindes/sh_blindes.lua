-- oink.industries
-- lua source: addons/lbdh_blindes/lua/lbdh_blindes/sh_blindes.lua
--[[
    LBDH - Blindes : fonctions partagees (vehicule d'une entite, identifiants d'objets,
    catalogue pour l'Intendance).
]]

local B = LBDH_Blindes

-- maj : capitales ecrites a la main (string.upper ne touche pas aux lettres accentuees UTF-8)
B.Raretes = {
    reglementaire = { nom = "Réglementaire", maj = "RÉGLEMENTAIRE", couleur = Color(157, 167, 181) },
    soigne        = { nom = "Soigné",        maj = "SOIGNÉ",        couleur = Color(76, 141, 255) },
    rare          = { nom = "Rare",          maj = "RARE",          couleur = Color(139, 92, 246) },
    distinction   = { nom = "Distinction",   maj = "DISTINCTION",   couleur = Color(200, 70, 225) },  -- violette (22/09)
    legendaire    = { nom = "Légendaire",    maj = "LÉGENDAIRE",    couleur = Color(196, 38, 44) },   -- rouge sang (22/09)
    heroique      = { nom = "Héroïque",      maj = "HÉROÏQUE",      couleur = Color(242, 228, 184) }, -- ivoire dore (22/09)
}

-- Caisse de l'Intendance qui donne les camouflages (ajoutee au catalogue par sh_catalogue.lua).
-- Prix fixe par le proprietaire (17/09) : 250 points, comme la caisse d'etat-major.
B.Caisse = {
    id = "blindes", nom = "Caisse du parc blindé", prix = 250, filtre = "chars",
    etiquette = "Camouflages de chars",
    desc = "Peintures d'époque pour les chars, de la sortie d'usine aux as de Normandie. Un camouflage vaut pour un char.",
    modele = "models/codww2/auto/us_crate_ammo_tank_01.mdl", lueur = Color(150, 120, 60),
    chances = { reglementaire = 45, soigne = 28, rare = 16, distinction = 8, legendaire = 3, heroique = 1 },
}

-- Modele (minuscules) -> identifiant de vehicule
B.ParModele = {}
for vid, v in pairs(B.Vehicules or {}) do
    B.ParModele[string.lower(v.modele)] = vid
end

-- Camouflages historiques propres a chaque char (B.Camos[vid]), par identifiant
B.CamoParId = {}
for vid, liste in pairs(B.Camos or {}) do
    B.CamoParId[vid] = {}
    for _, c in ipairs(liste) do B.CamoParId[vid][c.id] = c end
end

function B.EstChar(ent)
    return IsValid(ent) and ent:GetClass() == "gmod_sent_vehicle_fphysics_base"
end

function B.VehiculeDe(ent)
    if not B.EstChar(ent) then return nil end
    local m = ent:GetModel()
    return m and B.ParModele[string.lower(m)] or nil
end

function B.Camo(vid, camo)
    return B.CamoParId[vid] and B.CamoParId[vid][camo] or nil
end

-- Peintures d'usine (B.Usine[vid] = { { numero de skin, nom }, ... }) : deja dans le .mdl, gratuites, hors caisses.
-- Identifiant « usine:<numero> » pour qu'elles passent par le meme choix que les camouflages.
function B.IdUsine(n)
    return "usine:" .. n
end

function B.NumeroUsine(vid, id)
    if type(id) ~= "string" then return nil end
    local n = string.match(id, "^usine:(%d+)$")
    if not n then return nil end
    n = tonumber(n)
    for _, p in ipairs((B.Usine or {})[vid] or {}) do
        if p[1] == n then return n end
    end
    return nil
end

function B.NomUsine(vid, id)
    local n = B.NumeroUsine(vid, id)
    if not n then return nil end
    for _, p in ipairs((B.Usine or {})[vid] or {}) do
        if p[1] == n then return p[2] end
    end
end

-- Identifiant de l'objet de l'Intendance : un camouflage vaut pour un seul char.
function B.IdObjet(vid, camo)
    return "skin:char_" .. vid .. ":" .. camo
end

-- Habillage 3D (25/09) : objets poses par-dessus la peinture, choisis a part dans le menu !camo
function B.EstHabillage(vid, id)
    local c = B.Camo(vid, id)
    return c ~= nil and c.habillage == true
end

function B.KitDe(vid, camo)
    local c = B.Camo(vid, camo)
    if not c or not c.kit then return nil end
    local kits = B.Kits and B.Kits[vid]
    local kit = kits and kits[c.kit]
    if not kit or #kit == 0 then return nil end
    return kit
end

-- Objets pour le catalogue de lbdh_caisses (sh_catalogue.lua). type « skin » : vendables et
-- echangeables au marche comme les skins d'armes ; genre « char » : apercu et filtre propres.
-- Camouflages des vehicules legers dans les caisses : seulement une fois Vehicule LBDH publie avec leurs
-- materiaux, habillages et modeles (revue du 29/10 : sans eux, le gagnant recoit une piece sans texture ou
-- en ERROR). Passer a true dans la meme MAJ que la publication du pack.
B.LegersDansCaisses = false

-- Vehicules retires a la MAJ de fin octobre (lbdh_gred_patch, simfphys_menu_vehicules.lua, RETIRES), remplaces par des
-- Panpito d'un AUTRE modele : leurs camouflages ne s'appliquent plus a rien. Marques « retire » (hors de toutes les
-- caisses, comme un retrait par la Gestion) mais gardes au catalogue : ceux qui les ont les gardent.
-- Liste fixe : list.Get("simfphys_vehicles") peut etre incomplete quand le catalogue se construit.
B.Retires = { sdkfz251 = true, sdkfz62 = true }

function B.ObjetsCaisses()
    -- 01/10 : plus de Pinceau du peintre dans les caisses (nom peint et logo ouverts a tous, sv_blindes)
    local out = {}
    local ordre = {}
    for vid in pairs(B.Vehicules) do
        if B.LegersDansCaisses or not (B.Legers and B.Legers[vid]) then ordre[#ordre + 1] = vid end
    end
    table.sort(ordre, function(a, b)
        local va, vb = B.Vehicules[a], B.Vehicules[b]
        if va.camp ~= vb.camp then return va.camp < vb.camp end
        return va.nom < vb.nom
    end)
    for _, vid in ipairs(ordre) do
        local v = B.Vehicules[vid]
        for _, c in ipairs(B.Camos[vid] or {}) do
            if B.Materiaux[vid .. ":" .. c.id] then
                out[#out + 1] = {
                    id = B.IdObjet(vid, c.id), type = "skin", genre = "char",
                    famille = "char_" .. vid, att = c.id, vehicule = vid, camo = c.id,
                    nom = c.nom, titre = v.nom, rarete = c.rarete, filtre = "chars",
                    retire = B.Retires[vid] or nil,
                }
            end
        end
    end
    return out
end

-- Pinceau du peintre : objet unique, vaut pour tous les chars du joueur. Le nom est peint au pochoir
-- sur les flancs (B.Plaques), visible par tous.
B.IdPinceau = "skin:char_nom:pinceau"
B.NomMax = 16
-- Mots refuses dans un nom peint (comparaison sans accents ni espaces, en minuscules). A completer en jeu.
B.MotsInterdits = {
    "nazi", "hitler", "adolf", "heil", "sieg", "ss", "reich", "fuhrer", "fuehrer", "shoah", "juif", "jude", "nigg", "negr",
    "bougnoul", "pute", "salope", "encul", "pd", "fdp", "connard", "fuck", "shit", "bitch", "whore", "cunt", "fag", "kkk",
    "88", "1488", "swastika", "gestapo", "auschwitz",
}

local function Replier(t)
    t = string.lower(t)
    local rep = { ["é"] = "e", ["è"] = "e", ["ê"] = "e", ["ë"] = "e", ["à"] = "a", ["â"] = "a", ["ä"] = "a", ["î"] = "i",
        ["ï"] = "i", ["ô"] = "o", ["ö"] = "o", ["ù"] = "u", ["û"] = "u", ["ü"] = "u", ["ç"] = "c", ["ß"] = "ss",
        ["É"] = "e", ["È"] = "e", ["À"] = "a", ["Ä"] = "a", ["Ö"] = "o", ["Ü"] = "u", ["0"] = "o", ["1"] = "i", ["3"] = "e",
        ["4"] = "a", ["5"] = "s", ["7"] = "t", ["@"] = "a", ["%$"] = "s" }
    for a, b in pairs(rep) do t = string.gsub(t, a, b) end
    return (string.gsub(t, "[^%a%d]", ""))
end

-- Nom propose par un joueur -> nom nettoye, ou nil + raison. Lettres (accents compris), chiffres, espace,
-- tiret, apostrophe, point, point d'exclamation ; 2 a B.NomMax caracteres.
function B.NettoyerNom(texte)
    if not isstring(texte) then return nil, "Nom invalide." end
    local t = string.Trim((string.gsub(texte, "%s+", " ")))
    if t == "" then return "", nil end
    if utf8.len(t) == nil then return nil, "Caractères invalides." end
    if utf8.len(t) < 2 or utf8.len(t) > B.NomMax then return nil, "Le nom doit faire de 2 à " .. B.NomMax .. " caractères." end
    for _, code in utf8.codes(t) do
        local ok = (code >= 48 and code <= 57) or (code >= 65 and code <= 90) or (code >= 97 and code <= 122)
            or code == 32 or code == 45 or code == 39 or code == 46 or code == 33 or (code >= 192 and code <= 255)
        if not ok then return nil, "Seuls les lettres, chiffres, espaces et - ' . ! sont permis." end
    end
    local plie = Replier(t)
    for _, mot in ipairs(B.MotsInterdits) do
        if #mot <= 2 then
            -- mots tres courts : refuses seulement s'ils forment un mot entier
            for bout in string.gmatch(string.lower(t), "[%a%d]+") do
                if Replier(bout) == mot then return nil, "Ce nom n'est pas autorisé." end
            end
        elseif string.find(plie, mot, 1, true) then
            return nil, "Ce nom n'est pas autorisé."
        end
    end
    return t, nil
end

-- Logo du Pinceau (25/09 : « un logo au choix, dans la meme categorie, n'importe ou sur le char ») : un logo par char,
-- pris dans ce catalogue d'insignes d'epoque (son choix de 10), du camp du char. Le joueur le pose en cliquant sur
-- l'apercu du menu ; son client projette le logo sur les triangles du modele et envoie ces triangles (coordonnees dans
-- le repere du logo) : les autres clients n'ont rien a calculer (charger la geometrie d'un char coute ~1 s et 100 Mo).
B.Logos = {
    { id = "17ss", camp = "ger", nom = "17. SS « Götz von Berlichingen »" },
    { id = "pzlehr", camp = "ger", nom = "Panzer-Lehr-Division" },
    { id = "2pz", camp = "ger", nom = "2. Panzer-Division" },
    { id = "116pz", camp = "ger", nom = "116. Panzer-Division « Windhund »" },
    { id = "21pz", camp = "ger", nom = "21. Panzer-Division" },
    { id = "9pz", camp = "ger", nom = "9. Panzer-Division" },
    { id = "2ad", camp = "us", nom = "2nd Armored « Hell on Wheels »" },
    { id = "30id", camp = "us", nom = "30th Infantry « Old Hickory »" },
    { id = "29id", camp = "us", nom = "29th Infantry « Blue and Gray »" },
    { id = "1id", camp = "us", nom = "1st Infantry « Big Red One »" },
}
B.LogoParId = {}
for _, l in ipairs(B.Logos) do B.LogoParId[l.id] = l end
B.LogoTaille = { min = 8, max = 36, defaut = 18 } -- cote du carre, en pouces
B.LogoTrisMax = 900

function B.LogoPermis(vid, id)
    local l, v = B.LogoParId[id], B.Vehicules[vid]
    return l ~= nil and v ~= nil and l.camp == v.camp
end

-- profondeur de la boite du logo (demi-epaisseur le long de la normale) : tole bombee de la tourelle comprise
function B.LogoProfondeur(taille)
    return math.max(2, taille * 0.15)
end

-- Placement : « id;os;px;py;pz;nx;ny;nz;ux;uy;uz;taille » dans le repere de l'os (p = centre, n = normale sortante,
-- u = droite du logo). Rend une table ou nil + raison.
function B.EcrireLogo(l)
    return string.format("%s;%s;%.2f;%.2f;%.2f;%.4f;%.4f;%.4f;%.4f;%.4f;%.4f;%.1f", l.id, l.os, l.p.x, l.p.y, l.p.z,
        l.n.x, l.n.y, l.n.z, l.u.x, l.u.y, l.u.z, l.taille)
end

function B.LireLogo(s)
    if not isstring(s) or #s > 200 then return nil, "Logo invalide." end
    local t = string.Explode(";", s)
    if #t ~= 12 then return nil, "Logo invalide." end
    local id, nom_os = t[1], t[2]
    if not B.LogoParId[id] then return nil, "Logo inconnu." end
    if not string.match(nom_os, "^[%w_%.%- ]+$") or #nom_os > 64 then return nil, "Logo invalide." end
    local v = {}
    for i = 3, 12 do
        v[i] = tonumber(t[i])
        if not v[i] or v[i] ~= v[i] or math.abs(v[i]) > 1000 then return nil, "Logo invalide." end
    end
    local p, n, u = Vector(v[3], v[4], v[5]), Vector(v[6], v[7], v[8]), Vector(v[9], v[10], v[11])
    if p:Length() > 400 or math.abs(n:Length() - 1) > 0.05 or math.abs(u:Length() - 1) > 0.05 or math.abs(n:Dot(u)) > 0.05 then
        return nil, "Logo invalide."
    end
    local taille = v[12]
    if taille < B.LogoTaille.min or taille > B.LogoTaille.max then return nil, "Taille de logo invalide." end
    return { id = id, os = nom_os, p = p, n = n, u = u, taille = taille }
end

-- Triangles du logo : sommets (x, y, z) dans le repere du logo (x le long de u, y le long de n x u, z le long de n),
-- codes au 1/32 de pouce sur 16 bits signes, 6 octets par sommet, puis compresses (util.Compress).
local ECHELLE = 32

local function Octets16(q)
    q = math.Clamp(math.Round(q), -32767, 32767)
    if q < 0 then q = q + 65536 end
    return string.char(q % 256, math.floor(q / 256))
end

local function Lire16(s, i)
    local a, b = string.byte(s, i, i + 1)
    local q = a + b * 256
    if q >= 32768 then q = q - 65536 end
    return q
end

function B.CoderMaille(sommets)
    local morceaux = {}
    for i, v in ipairs(sommets) do
        morceaux[i] = Octets16(v[1] * ECHELLE) .. Octets16(v[2] * ECHELLE) .. Octets16(v[3] * ECHELLE)
    end
    return util.Compress(table.concat(morceaux)) or ""
end

-- Rend la liste de sommets, ou nil si les donnees sont abimees ou sortent de la boite du logo.
function B.DecoderMaille(donnees, taille)
    if not isstring(donnees) or #donnees == 0 or #donnees > 60000 then return nil end
    local brut = util.Decompress(donnees, 6 * 3 * B.LogoTrisMax + 16)
    if not brut or #brut == 0 or #brut % 18 ~= 0 or #brut > 18 * B.LogoTrisMax then return nil end
    local demi, prof = taille / 2 + 0.5, B.LogoProfondeur(taille) + 0.5
    local out = {}
    for i = 1, #brut, 6 do
        local x, y, z = Lire16(brut, i) / ECHELLE, Lire16(brut, i + 2) / ECHELLE, Lire16(brut, i + 4) / ECHELLE
        if math.abs(x) > demi or math.abs(y) > demi or math.abs(z) > prof then return nil end
        out[#out + 1] = { x, y, z }
    end
    return out
end

-- 26/09 : « enlever la possibilite de changer son skin autrement qu'avec le !camo ». La propriete « skin » du menu
-- contextuel (C + clic droit, « Apparence ») est rendue au proprietaire par lbdh_config/lbdh_prop_bodygroups.lua :
-- refusee ici sur les chars du !camo. Hook partage : cote client, l'entree disparait aussi du menu. Un refus (false)
-- arrete hook.Call comme celui de FPP, donc l'ordre des abonnes ne change rien.
hook.Add("CanProperty", "lbdh_blindes_skin", function(_, propriete, ent)
    if propriete == "skin" and B.VehiculeDe(ent) then return false end
end)

-- Proprietaire d'un char : concessionnaire, CPPI, puis simfphys.
function B.Proprietaire(ent)
    if not IsValid(ent) then return NULL end
    if IsValid(ent.RCDOwner) then return ent.RCDOwner end
    if ent.CPPIGetOwner then
        local ok, p = pcall(ent.CPPIGetOwner, ent)
        if ok and IsValid(p) then return p end
    end
    if IsValid(ent.EntityOwner) then return ent.EntityOwner end
    return NULL
end

