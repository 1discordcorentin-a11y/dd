-- oink.industries
-- lua source: addons/lbdh_clerge/lua/lbdh_clerge/sh_core.lua
--[[---------------------------------------------------------------------------
    LBDH Clergé · noyau partagé
    ---------------------------------------------------------------------------
    Grades, droits, paroisse, date RP, nettoyage des textes saisis par les
    joueurs, styles de tombes et motifs de cloche. Rien ici ne suppose que
    DarkRP, LimuleLib v3 ou lbdh_blessures soient chargés : chaque dépendance est
    testée au moment de l'appel.
-----------------------------------------------------------------------------]]

LBDH_Clerge = LBDH_Clerge or {}

local L = LBDH_Clerge
local C = L.Config

--[[---------------------------------------------------------------------------
    MESSAGES RÉSEAU (enregistrés côté serveur par sv_core.lua)
-----------------------------------------------------------------------------]]

L.NetNoms = {
    "lbdh_clerge_annonce",       -- sv -> cl : bannière (messe annoncée…)
    "lbdh_clerge_soustitres",    -- sv -> cl : lecture / messe sous-titrée
    "lbdh_clerge_son",           -- sv -> cl : son synthétisé à une position
    "lbdh_clerge_cloche",        -- sv -> cl : sonnerie d'une cloche
    "lbdh_clerge_cloche_menu",   -- sv -> cl : ouvre le choix de sonnerie
    "lbdh_clerge_cloche_sonner", -- cl -> sv : sonnerie choisie
    "lbdh_clerge_reg_ouvrir",    -- sv -> cl : registre (lignes récentes)
    "lbdh_clerge_reg_maj",       -- sv -> cl : ligne ajoutée / rayée
    "lbdh_clerge_reg_ajout",     -- cl -> sv
    "lbdh_clerge_reg_suppr",     -- cl -> sv
    "lbdh_clerge_reg_fermer",    -- cl -> sv : ne plus recevoir les mises à jour
    "lbdh_clerge_bible_req",     -- cl -> sv : demande d'un chapitre
    "lbdh_clerge_bible_chap",    -- sv -> cl : texte d'un chapitre
    "lbdh_clerge_lire",          -- cl -> sv : lire à voix haute
    "lbdh_clerge_tombe_ouvrir",  -- sv -> cl : fenêtre de gravure
    "lbdh_clerge_tombe_graver",  -- cl -> sv
    "lbdh_clerge_messe_ouvrir",  -- sv -> cl : panneau du célébrant
    "lbdh_clerge_messe_action",  -- cl -> sv : annoncer, commencer, étape, lecture, fin
    "lbdh_clerge_messe_etat",    -- sv -> cl : état de la messe (célébrant)
}

--[[---------------------------------------------------------------------------
    GRADES ET DROITS
-----------------------------------------------------------------------------]]

function L.JobDe(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return nil end
    if not istable(RPExtraTeams) then return nil end
    return RPExtraTeams[ply:Team()]
end

-- 0 = pas du clergé.
function L.Rang(ply)
    local job = L.JobDe(ply)
    if not istable(job) then return 0 end

    if job.clergy then
        return math.Clamp(math.floor(tonumber(job.clergyRank) or 1), 1, 9)
    end

    local parCommande = C.JobsParCommande[job.command or ""]
    if parCommande then return parCommande end

    return 0
end

function L.EstClerge(ply)
    return L.Rang(ply) > 0
end

-- Ancien nom, gardé pour tout script qui l'appelait déjà.
L.IsClergy = L.EstClerge

function L.NomRang(rang)
    return C.Rangs[rang] or ("Grade " .. tostring(rang))
end

-- Le joueur a-t-il le grade requis pour `action` (clé de Config.Droits) ?
function L.Peut(ply, action)
    if not IsValid(ply) or not ply:IsPlayer() then return false end

    local requis = C.Droits[action]
    if not requis then return false end
    if L.Rang(ply) >= requis then return true end

    return C.SuperAdminsPassent and ply:IsSuperAdmin() or false
end

-- Gestion des objets fixés sur la carte (sauvegarde, retrait).
function L.EstAdmin(ply)
    return IsValid(ply) and ply:IsPlayer() and ply:IsAdmin()
end

--[[---------------------------------------------------------------------------
    PAROISSE ET DATE RP
-----------------------------------------------------------------------------]]

function L.Paroisse()
    local carte = string.lower(game.GetMap() or "")
    for _, p in ipairs(C.Paroisses) do
        if string.find(carte, p.motif, 1, true) then return p.nom end
    end
    return C.ParoisseParDefaut
end

-- « l'église de Cavigny » -> « L'église de Cavigny » (début de phrase).
function L.Majuscule(s)
    return (string.gsub(s or "", "^%l", string.upper))
end

-- string.upper ne connaît que l'ASCII : « Épître » donnerait « ÉPîTRE ».
local MAJ_ACCENTS = {
    ["à"] = "À", ["â"] = "Â", ["ä"] = "Ä", ["ç"] = "Ç", ["é"] = "É", ["è"] = "È",
    ["ê"] = "Ê", ["ë"] = "Ë", ["î"] = "Î", ["ï"] = "Ï", ["ô"] = "Ô", ["ö"] = "Ö",
    ["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü", ["ÿ"] = "Ÿ", ["œ"] = "Œ", ["æ"] = "Æ",
}

function L.Majuscules(s)
    s = string.upper(s or "")
    return (string.gsub(s, "[\xC3\xC5][\x80-\xBF]", function(c) return MAJ_ACCENTS[c] end))
end

L.Mois = {
    "janvier", "février", "mars", "avril", "mai", "juin",
    "juillet", "août", "septembre", "octobre", "novembre", "décembre",
}

-- `t` : horodatage os.time() (maintenant par défaut).
function L.DateRP(t)
    local d = os.date("*t", t or os.time())
    local jour = d.day == 1 and "1er" or tostring(d.day)
    return jour .. " " .. L.Mois[d.month] .. " " .. tostring(C.AnneeRP)
end

--[[---------------------------------------------------------------------------
    TEXTE SAISI PAR UN JOUEUR
    ---------------------------------------------------------------------------
    Tout ce qui arrive du client passe par ici avant d'être stocké ou affiché :
    UTF-8 valide (sinon rendu cassé chez tout le monde), aucun caractère de
    contrôle, espaces normalisées, longueur bornée SANS couper un caractère.
-----------------------------------------------------------------------------]]

local byte, sub, char = string.byte, string.sub, string.char

-- Longueur d'une séquence UTF-8 valide commençant en i, ou nil.
local function seqLen(s, i, n)
    local c = byte(s, i)
    if c < 0x80 then return 1 end

    local len
    if c >= 0xC2 and c <= 0xDF then len = 2
    elseif c >= 0xE0 and c <= 0xEF then len = 3
    elseif c >= 0xF0 and c <= 0xF4 then len = 4
    else return nil end

    if i + len - 1 > n then return nil end
    for k = i + 1, i + len - 1 do
        local cc = byte(s, k)
        if cc < 0x80 or cc > 0xBF then return nil end
    end
    return len
end

-- `maxOctets` borne la taille en octets (un « é » en compte deux).
function L.Nettoyer(s, maxOctets)
    if not isstring(s) then return "" end

    local out, n, i, taille = {}, #s, 1, 0
    maxOctets = maxOctets or 200

    while i <= n do
        local len = seqLen(s, i, n)
        if not len then
            i = i + 1 -- octet invalide : ignoré
        else
            local morceau = sub(s, i, i + len - 1)
            if len == 1 then
                local c = byte(morceau)
                if c < 32 or c == 127 then morceau = " " end
            end
            if taille + #morceau > maxOctets then break end
            out[#out + 1] = morceau
            taille = taille + #morceau
            i = i + len
        end
    end

    local r = table.concat(out)
    r = string.gsub(r, "%s+", " ")
    r = string.gsub(r, "^%s+", "")
    r = string.gsub(r, "%s+$", "")
    return r
end

-- Coupe pour l'affichage, en caractères, avec « … ».
function L.Couper(s, maxCar)
    s = s or ""
    local n, i, count = #s, 1, 0
    while i <= n do
        if count >= maxCar then return sub(s, 1, i - 1) .. "…" end
        i = i + (seqLen(s, i, n) or 1)
        count = count + 1
    end
    return s
end

--[[---------------------------------------------------------------------------
    BIBLE : RÉFÉRENCES ET STRUCTURE (index généré dans sh_bible_index.lua)
-----------------------------------------------------------------------------]]

L.Bible = L.Bible or {}

-- Nombre de versets de chaque chapitre, décodé une fois.
local versetsCache = {}

function L.Bible.Versets(livre)
    local entree = L.Bible.Livres and L.Bible.Livres[livre]
    if not entree then return nil end

    local t = versetsCache[livre]
    if not t then
        t = {}
        for n in string.gmatch(entree[3], "%d+") do t[#t + 1] = tonumber(n) end
        versetsCache[livre] = t
    end
    return t
end

function L.Bible.NbChapitres(livre)
    local v = L.Bible.Versets(livre)
    return v and #v or 0
end

function L.Bible.NbVersets(livre, chapitre)
    local v = L.Bible.Versets(livre)
    return v and v[chapitre] or 0
end

function L.Bible.Nom(livre)
    local e = L.Bible.Livres and L.Bible.Livres[livre]
    return e and e[1] or "?"
end

function L.Bible.Titre(livre)
    local e = L.Bible.Livres and L.Bible.Livres[livre]
    return e and e[2] or "?"
end

-- Références à la française : « Jean 15, 12-14 ».
function L.Bible.Reference(livre, chapitre, v1, v2)
    local r = L.Bible.Nom(livre) .. " " .. tostring(chapitre)
    if v1 then
        r = r .. ", " .. tostring(v1)
        if v2 and v2 ~= v1 then r = r .. "-" .. tostring(v2) end
    end
    return r
end

function L.Bible.Valide(livre, chapitre, v1, v2)
    if not isnumber(livre) or not isnumber(chapitre) then return false end
    if livre ~= livre or chapitre ~= chapitre then return false end -- NaN
    local nbv = L.Bible.NbVersets(livre, chapitre)
    if nbv <= 0 then return false end
    if v1 == nil then return true end
    if not isnumber(v1) or not isnumber(v2) then return false end
    return v1 >= 1 and v2 >= v1 and v2 <= nbv
end

--[[---------------------------------------------------------------------------
    MODÈLES
-----------------------------------------------------------------------------]]

function L.PremierModele(liste)
    for _, m in ipairs(liste or {}) do
        if util.IsValidModel(m) then return m end
    end
    return liste and liste[#liste] or "models/props_junk/popcan01a.mdl"
end

--[[---------------------------------------------------------------------------
    TOMBES
    ---------------------------------------------------------------------------
    Un style = une liste de modèles (le premier valide gagne) et, pour chacun,
    le plan de la face gravée dans le repère du modèle : `x` = profondeur de la
    face avant (+X), `z` = centre vertical, `l` / `h` = zone utile. Relevés sur
    les sommets (.vvd) de chaque modèle, pas estimés à l'œil.
    `sol` = décalage à ajouter pour poser la base au sol (modèles HL2 centrés).
-----------------------------------------------------------------------------]]

L.StylesTombe = {
    {
        nom = "Stèle",
        modeles = {
            -- sous le motif floral de la texture (z > 34) et au-dessus du rebord (z < 17)
            { m = "models/props_church/headstone02.mdl", x = 2.35, z = 25.5, l = 15.5, h = 16, sol = 0 },
            { m = "models/props_c17/gravestone003a.mdl", x = 2.25, z = 2,  l = 34, h = 36, sol = 22.1 },
        },
    },
    {
        nom = "Croix sur socle",
        modeles = {
            -- plaque en relief du socle (x 10.2, z 27.7 à 41.2, y ±8.3)
            { m = "models/props_church/headstone01.mdl", x = 10.3, z = 34.5, l = 16, h = 13, sol = 0 },
            { m = "models/props_c17/gravestone_cross001a.mdl", x = 15.8, z = -43, l = 26, h = 12, sol = 79.9 },
        },
    },
    {
        nom = "Tombe ancienne",
        modeles = {
            { m = "models/props_c17/gravestone002a.mdl", x = 3.7, z = 4, l = 29, h = 42, sol = 33.6 },
        },
    },
}

-- Première variante valide d'un style, ou nil.
function L.VarianteTombe(style)
    local s = L.StylesTombe[style]
    if not s then return nil end
    for _, v in ipairs(s.modeles) do
        if util.IsValidModel(v.m) then return v end
    end
    return s.modeles[#s.modeles]
end

-- Lettres de l'inscription. `c` = couleur pleine lumière (assombrie à l'ombre
-- chez le client), `o` = ombre portée dans le creux de la lettre.
L.LettresTombe = {
    { nom = "Noires",   c = Color(14, 13, 12),    o = Color(235, 230, 220, 80) },
    { nom = "Dorées",   c = Color(236, 196, 100), o = Color(20, 16, 10, 230) },
    { nom = "Blanches", c = Color(244, 240, 230), o = Color(20, 18, 16, 220) },
}

function L.LettresDe(n)
    return L.LettresTombe[math.Clamp(math.floor(tonumber(n) or 1), 1, #L.LettresTombe)]
end

-- Variante correspondant au modèle réellement posé (côté client, pour le 3D2D).
function L.VarianteParModele(modele)
    modele = string.lower(modele or "")
    for _, s in ipairs(L.StylesTombe) do
        for _, v in ipairs(s.modeles) do
            if v.m == modele then return v end
        end
    end
    return nil
end

--[[---------------------------------------------------------------------------
    CLOCHE : MOTIFS DE SONNERIE
    ---------------------------------------------------------------------------
    Liste de coups { t = secondes depuis le début, p = hauteur, v = volume }.
    Construits ici, partagés : le serveur connaît la durée (balancement de la
    cloche), le client joue exactement la même suite.
-----------------------------------------------------------------------------]]

L.MotifsCloche = {
    angelus = { nom = "Angélus",            aide = "3 × 3 coups, puis la volée" },
    messe   = { nom = "Volée de la messe",  aide = "Deux timbres en alternance" },
    glas    = { nom = "Glas",               aide = "Funérailles : coups lents et graves" },
    tocsin  = { nom = "Tocsin",             aide = "Alerte : coups rapides et répétés" },
    -- Hors menu : déclenché par la consécration pendant la messe.
    elevation = { nom = "Élévation",        aide = "Trois coups tintés" },
}
L.OrdreMotifs = { "angelus", "messe", "glas", "tocsin" }

-- Durée des enregistrements longs (pack de contenu, sound/lbdh_clerge/).
L.DureesEnregistrements = { volee = 51.6, volee_une = 40.0, cloche_grave = 7.4, cloche_moyenne = 7.3 }

-- `reels` = le client a les enregistrements : chaque coup nomme son fichier
-- (`e`), et les volées sont de vraies volées enregistrées. Sinon, coups
-- synthétisés (cl_sons.lua).
function L.CoupsCloche(motif, reels)
    local coups = {}
    local function coup(t, p, v, e) coups[#coups + 1] = { t = t, p = p or 1, v = v or 1, e = e } end

    if reels then
        if motif == "angelus" then
            local t = 0
            for _ = 1, 3 do
                for _ = 1, 3 do coup(t, 1, 0.9, "cloche_moyenne") t = t + 2.6 end
                t = t + 3.4
            end
            coup(t + 1.5, 1, 1, "volee_une")
        elseif motif == "messe" then
            coup(0, 1, 1, "volee")
        elseif motif == "glas" then
            for i = 0, 11 do coup(i * 5.5, 1 - (i % 2) * 0.015, 1, "cloche_grave") end
        elseif motif == "tocsin" then
            for i = 0, 35 do coup(i * 0.55, 1.04, 0.8, "cloche_moyenne") end
        elseif motif == "elevation" then
            for i = 0, 2 do coup(i * 2.4, 1, 0.8, "cloche_moyenne") end
        end
        return coups
    end

    if motif == "angelus" then
        local t = 0
        for serie = 1, 3 do
            for _ = 1, 3 do coup(t, 1, 0.9) t = t + 2.6 end
            t = t + 3.4
        end
        t = t + 1.5
        for i = 1, 9 do coup(t, (i % 2 == 0) and 0.84 or 1, 1) t = t + 1.5 end
    elseif motif == "messe" then
        for i = 0, 23 do coup(i * 1.2, (i % 2 == 0) and 1 or 0.84, 1) end
    elseif motif == "glas" then
        for i = 0, 11 do coup(i * 5.5, 0.75, 1) end
    elseif motif == "tocsin" then
        for i = 0, 35 do coup(i * 0.55, 1.12, 0.95) end
    elseif motif == "elevation" then
        -- Trois coups tintés pendant l'élévation (déclenchés par la messe).
        for i = 0, 2 do coup(i * 2.4, 1, 0.8) end
    end

    return coups
end

-- Durée du balancement : la plus longue des deux versions (le serveur ne sait
-- pas si chaque client a les enregistrements).
local dureesMotifs = {}

function L.DureeMotif(motif)
    if dureesMotifs[motif] then return dureesMotifs[motif] end
    local duree = 0
    for _, reels in ipairs({ false, true }) do
        for _, c in ipairs(L.CoupsCloche(motif, reels)) do
            local volee = c.e == "volee" or c.e == "volee_une"
            duree = math.max(duree, c.t + (volee and L.DureesEnregistrements[c.e] or 6))
        end
    end
    dureesMotifs[motif] = duree
    return duree
end

