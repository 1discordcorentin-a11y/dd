-- oink.industries
-- lua source: addons/ark_persos_animation/lua/ark_persos_animation/cl_kit.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- ============================================================================
--  LE KIT D'UN PERSONNAGE D'ANIMATION : le menu de l'animateur.
--
--  A gauche, le personnage en 3D (il tourne, on le fait pivoter a la souris) :
--  il porte la tenue qu'on vient de choisir, l'animal choisi se tient a cote.
--  Au centre, le catalogue en cartes (tenues, techniques, heritages, objets,
--  animaux), avec recherche et categorie. A droite, le kit demande, ses niveaux
--  et ses quantites, une note pour le RMJ et le bouton d'envoi.
--
--  Kit deja donne (valide, ou personnage d'avant ce systeme) : le meme ecran
--  demande un COMPLEMENT. A droite, ce qu'on demande en plus, puis ce qui est
--  deja donne, en lecture seule. Le personnage se joue pendant ce temps.
--
--  Les modeles 3D sont crees a l'ouverture (et quand on change de tenue) et
--  retires a la fermeture : rien ne tourne quand le menu est ferme. Les
--  Paint n'allouent rien (couleurs fixes, UI.C, materiaux en cache).
--  ARK_UI se charge apres cet addon : il est pris a l'ouverture.
-- ============================================================================

if not CLIENT then return end

ARK_PERSOS_ANIM = ARK_PERSOS_ANIM or {}
local PA = ARK_PERSOS_ANIM
ARK_PERSOS_ANIM_CL = ARK_PERSOS_ANIM_CL or {}
local CL = ARK_PERSOS_ANIM_CL

-- ── Echelle, couleurs, polices ──────────────────────────────────────────────

local function S(v) return math.max(1, math.floor(v * (ScrH() / 1080))) end

-- Charte : l'or agit, le cyan glace (a plat) informe.
local COL = {
    OR      = Color(232, 168, 72),
    GLACE   = Color(143, 208, 255),
    GLACE_C = Color(191, 229, 255),
    TEXTE   = Color(232, 238, 246),
    MUET    = Color(146, 160, 181),
    DIM     = Color(97, 110, 131),
    ROUGE   = Color(226, 84, 84),
    NOIR    = Color(0, 0, 0),
    BLANC   = Color(255, 255, 255),
    VERRE   = Color(13, 17, 25),
    CARTE   = Color(20, 26, 37),
    FILET   = Color(255, 255, 255, 23),
}
CL.COL = COL

-- Une taille de police GMod est la hauteur de la CELLULE Windows : le facteur
-- de la famille rend la taille des maquettes (px web a 1080p).
local CELLULE = { ["Poppins"] = 1.762, ["Chakra Petch"] = 1.814 }
local POLICES = {
    ARK_PA_Sur     = { "Poppins", 12, 700 },
    ARK_PA_Titre   = { "Poppins", 20, 600 },
    ARK_PA_Nom     = { "Poppins", 14, 600 },
    ARK_PA_Corps   = { "Poppins", 13, 500 },
    ARK_PA_CorpsB  = { "Poppins", 13, 700 },
    ARK_PA_Petit   = { "Poppins", 12, 500 },
    ARK_PA_Onglet  = { "Poppins", 13, 700 },
    ARK_PA_Chiffre = { "Chakra Petch", 13, 600 },
}
local function Polices()
    for nom, d in pairs(POLICES) do
        surface.CreateFont(nom, { font = d[1], size = S(d[2] * (CELLULE[d[1]] or 1)), weight = d[3],
            antialias = true, extended = true })
    end
end
Polices()
hook.Add("OnScreenSizeChanged", "ArkPA_Polices", Polices)

local ombre = Color(0, 0, 0, 170)
local scratch = Color(0, 0, 0)
local function Texte(txt, police, x, y, col, ax, ay)
    scratch.r, scratch.g, scratch.b, scratch.a = col.r, col.g, col.b, col.a or 255
    return draw.SimpleText(txt, police, x, y, scratch, ax, ay)
end

local function TexteOmbre(txt, police, x, y, col, ax, ay)
    draw.SimpleText(txt, police, x, y + 1, ombre, ax, ay)
    return Texte(txt, police, x, y, col, ax, ay)
end

--- Comme UI.Clip, sans couper une lettre accentuee en deux (il retire des octets).
local function Clip(txt, police, maxW)
    surface.SetFont(police)
    if surface.GetTextSize(txt) <= maxW then return txt end
    local n = #txt
    while n > 1 do
        local court = PA.Couper(txt, n - 1)
        n = #court
        if surface.GetTextSize(court .. "...") <= maxW then return court .. "..." end
    end
    return txt
end

-- ── Libelles ────────────────────────────────────────────────────────────────

local ONGLETS = {
    { t = "tenue",    nom = "TENUES" },
    { t = "tech",     nom = "TECHNIQUES" },
    { t = "heritage", nom = "HÉRITAGES" },
    { t = "objet",    nom = "OBJETS" },
    { t = "animal",   nom = "ANIMAUX" },
}
local NOM_TYPE = { tenue = "TENUES", tech = "TECHNIQUES", heritage = "HÉRITAGE", objet = "OBJETS", animal = "ANIMAUX" }
local A_NIVEAU = { tech = true, heritage = true }
-- Choix « Boutique » de la liste des categories (aucun groupe ne porte ce nom).
local GROUPE_BOUTIQUE = "*boutique"

local GROUPES = {
    vetement = "Tenues", masque = "Masques", accessoire = "Accessoires", chapeau = "Chapeaux",
    collier = "Colliers", haut = "Hauts", bas = "Bas", bottes = "Bottes", gants = "Gants",
    bague = "Bagues", sac_a_dos = "Sacs", animal = "Animaux", pet = "Compagnons",
    arme = "Armes", kunai = "Kunaï", divers = "Divers",
}
local function Maj(s) return (string.gsub(tostring(s or ""), "^%l", string.upper)) end
local function NomGroupe(g) return GROUPES[g] or Maj(g) end

-- ── Etat ────────────────────────────────────────────────────────────────────

CL.Statuts = CL.Statuts or {}          -- [cid] = { statut, motif, compl }
CL.Validation = CL.Validation or false -- le serveur bloque-t-il les persos sans kit valide ?
local cat = { pret = false, index = {}, parType = {}, groupes = {}, boutique = {} }
local versionCatalogue = nil
local versionAnnoncee = nil
local etats = {}                       -- [cid] = dernier etat recu du serveur
local brouillons = {}                  -- [cid] = { liste, note, sale }
local fen, ouvert = nil, nil
local message, messageFin, messageOk = nil, 0, true

local function Dire(txt, ok)
    message, messageFin, messageOk = txt, RealTime() + 5, ok ~= false
end

-- ── Catalogue ───────────────────────────────────────────────────────────────

local function Indexer(entrees)
    cat.index, cat.parType, cat.groupes, cat.boutique = {}, {}, {}, {}
    local compte = {}
    for _, e in ipairs(entrees or {}) do
        if istable(e) and PA.TYPES[e.t] and isstring(e.c) then
            e.n = tostring(e.n or e.c)
            e.bas = string.lower(e.n)
            e.m = tonumber(e.m) or 1
            e.k = tonumber(e.k) or 0
            e.x = e.x or ""
            e.r = isstring(e.r) and e.r or ""
            e.g = isstring(e.g) and e.g or ""
            e.y = isstring(e.y) and e.y or ""
            e.b = tonumber(e.b) == 1 and 1 or nil
            if e.b then cat.boutique[e.t] = (cat.boutique[e.t] or 0) + 1 end
            e.cle = PA.Cle(e.t, e.c)
            e.lvlTxt = e.m .. (e.m > 1 and " niveaux" or " niveau")
            cat.index[e.cle] = e
            cat.parType[e.t] = cat.parType[e.t] or {}
            table.insert(cat.parType[e.t], e)
            compte[e.t] = compte[e.t] or {}
            compte[e.t][e.g or ""] = (compte[e.t][e.g or ""] or 0) + 1
        end
    end
    for t, g in pairs(compte) do
        local liste = {}
        for nom, n in pairs(g) do liste[#liste + 1] = { g = nom, nom = NomGroupe(nom), n = n } end
        table.sort(liste, function(a, b) return a.nom < b.nom end)
        cat.groupes[t] = liste
    end
    for _, l in pairs(cat.parType) do
        table.sort(l, function(a, b) return a.bas < b.bas end)
    end
    cat.pret = true
end

local Construire, Rafraichir

if ARK_BIGNET and ARK_BIGNET.Receive then
    ARK_BIGNET.Receive(PA.BIGNET_CATALOGUE, function(tbl)
        if not istable(tbl) or not istable(tbl.e) then return end
        Indexer(tbl.e)
        versionCatalogue = versionAnnoncee
        if IsValid(fen) then Construire() end
    end)
end

-- ── Reseau ──────────────────────────────────────────────────────────────────

net.Receive(PA.NET.statuts, function()
    CL.Validation = net.ReadBool()
    local n = net.ReadUInt(7)
    local t = {}
    for _ = 1, n do
        local cid = net.ReadUInt(32)
        local statut = net.ReadString()
        local motif = net.ReadString()
        t[cid] = { statut = PA.StatutPropre(statut), motif = motif, compl = net.ReadString() }
    end
    CL.Statuts = t
end)

-- Kit deja donne : le menu demande des ajouts, il ne refait pas le kit.
local function EnComplement(cid)
    local e = etats[cid]
    return e ~= nil and e.statut == "accepte" and istable(e.compl)
end

-- Le brouillon d'un personnage : la demande du serveur, recopiee UNE fois par
-- etat recu (jamais a chaque image), puis modifiee sur place par le menu. Un kit
-- valide pendant qu'on le modifiait ne devient pas une demande de complement.
local function Brouillon(cid)
    local e = etats[cid]
    local b = brouillons[cid]
    local compl = EnComplement(cid)
    if b and b.source == e then return b end
    if b and b.sale and b.compl == compl then
        b.source = e
        -- donne entre-temps : ca ne se demande plus
        if compl then b.liste = select(2, PA.Completer(e.kit, b.liste)) end
        return b
    end
    local d = compl and e.compl or e
    b = { liste = PA.Normaliser(d and d.demande or {}), note = d and d.note or "", sale = false, source = e, compl = compl }
    brouillons[cid] = b
    return b
end

net.Receive(PA.NET.etat, function()
    local n = net.ReadUInt(16)
    if n <= 0 then return end
    local json = util.Decompress(net.ReadData(n), 256 * 1024)
    local ok, t = pcall(util.JSONToTable, json or "")
    if not ok or not istable(t) then return end
    local cid = tonumber(t.cid)
    if not cid then return end
    t.demande = PA.Normaliser(t.demande)
    t.kit = PA.Normaliser(t.kit)
    -- Sans ligne : personnage d'avant ce systeme, il se joue deja.
    t.statut = t.ligne == false and "accepte" or PA.StatutPropre(t.statut)
    if istable(t.compl) then t.compl.demande = PA.Normaliser(t.compl.demande) end
    t.natureSet = {}
    for _, nat in ipairs(istable(t.natures) and t.natures or {}) do t.natureSet[nat] = true end
    t.absentSet = {}
    for _, k in ipairs(istable(t.absents) and t.absents or {}) do t.absentSet[k] = true end
    etats[cid] = t
    versionAnnoncee = t.version
    CL.Statuts[cid] = { statut = t.statut, motif = t.motif or "", compl = istable(t.compl) and t.compl.statut or "" }
    if IsValid(fen) and ouvert == cid then Construire() end
end)

net.Receive(PA.NET.resultat, function()
    local ok = net.ReadBool()
    local txt = net.ReadString()
    if ok and ouvert and brouillons[ouvert] then brouillons[ouvert].sale = false end
    Dire(txt, ok)
    if IsValid(fen) and Rafraichir then Rafraichir() end
end)

net.Receive(PA.NET.ouvre, function()
    local cid = net.ReadUInt(32)
    -- Apres la creation, la page des personnages d'animation revient : on
    -- attend qu'elle soit la pour ouvrir le kit par-dessus.
    local essais = 0
    timer.Create("ArkPA_OuvrirApresCreation", 0.5, 20, function()
        essais = essais + 1
        local page = _G.ARK_AnimatorMenu
        if (IsValid(page) and not _G.ARK_CreatingAnimationChar) or essais >= 20 then
            timer.Remove("ArkPA_OuvrirApresCreation")
            CL.Ouvrir(cid)
        end
    end)
end)

function CL.DemanderStatuts()
    net.Start(PA.NET.statuts)
    net.SendToServer()
end

--- Le personnage attend-il encore son kit (donc ne se joue pas) ?
function CL.Bloque(cid)
    if not CL.Validation then return false end
    local s = CL.Statuts[tonumber(cid) or 0]
    return s ~= nil and s.statut ~= "accepte"
end

--- Etiquette sous le nom, sur la page des personnages d'animation.
function CL.Etiquette(cid)
    local s = CL.Statuts[tonumber(cid) or 0]
    if not s then return nil end
    if s.statut == "accepte" then
        return PA.LIBELLE_COMPLEMENT[s.compl or ""], s.compl == "refuse" and COL.ROUGE or COL.GLACE
    end
    if not CL.Validation then return nil end
    return PA.LIBELLE_STATUT[s.statut], s.statut == "refuse" and COL.ROUGE or COL.GLACE
end

-- ── Le kit en cours ─────────────────────────────────────────────────────────

local function Contexte(cid)
    local e = etats[cid]
    return { natures = e and e.natureSet or {}, clan = e and e.clan or "" }
end

local function Modifiable(cid)
    local e = etats[cid]
    return e ~= nil and (e.statut ~= "accepte" or EnComplement(cid))
end

-- Tout ce que le personnage aurait : le brouillon ; le kit donne ; ou, en
-- complement, le kit donne et les ajouts demandes.
local function ListeKit(cid)
    local e = etats[cid]
    if not e or e.statut ~= "accepte" then return Brouillon(cid).liste end
    if not EnComplement(cid) then return e.kit end
    return (PA.Completer(e.kit, Brouillon(cid).liste))
end

local function Demande(cid, t, c)
    for _, el in ipairs(Brouillon(cid).liste) do
        if el.t == t and el.c == c then return el end
    end
    return nil
end

-- Libelles mis en cache : un Paint ne fabrique pas de texte neuf a chaque image.
local function Cache(fabrique)
    return setmetatable({}, { __index = function(t, k) local s = fabrique(k) t[k] = s return s end })
end
local NIV = Cache(function(n) return "Niv. " .. n end)
local QTE = Cache(function(n) return "×" .. n end)
local SUR_MAX = Cache(function(n) return n .. " / " .. PA.MAX_ELEMENTS end)

local function Compter(liste, t)
    local n = 0
    for _, el in ipairs(liste) do if el.t == t then n = n + 1 end end
    return n
end

-- ── Les materiaux (en cache : jamais un Material() par image) ───────────────

local mats = {}
local function Mat(chemin)
    if not isstring(chemin) or chemin == "" then return nil end
    local m = mats[chemin]
    if m == nil then
        m = Material(chemin, "smooth mips")
        if m:IsError() then m = false end
        mats[chemin] = m
    end
    return m or nil
end

local function IconeTech(e)
    if e.mat == nil then
        e.mat = Mat(ARK_JutsuIconPath and ARK_JutsuIconPath(e.i) or e.i) or false
    end
    return e.mat or nil
end

--- Dessine l'icone d'un element dans (x, y, w, h). `a` : opacite (techniques et heritages).
local function DessinerIcone(e, x, y, w, h, a)
    if A_NIVEAU[e.t] then
        local m = IconeTech(e)
        if m then
            surface.SetMaterial(m)
            surface.SetDrawColor(255, 255, 255, a or 255)
            surface.DrawTexturedRect(x, y, w, h)
            return
        end
    else
        local cfg = ArkItemConfig and ArkItemConfig[e.c]
        if cfg and ARK_INV and ARK_INV.DessinerVignette and ARK_INV.DessinerVignette(cfg, e.c, x, y, w, h) then
            return
        end
        local m = ArkInventory_GetItemIconMaterial and ArkInventory_GetItemIconMaterial(e.c)
        if m then
            surface.SetMaterial(m)
            surface.SetDrawColor(255, 255, 255, 255)
            surface.DrawTexturedRect(x, y, w, h)
            return
        end
    end
    Texte("•••", "ARK_PA_Petit", x + w / 2, y + h / 2, COL.DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- ── L'apercu 3D ─────────────────────────────────────────────────────────────

local apercu = { corps = nil, tete = nil, animal = nil, tenue = nil, animalId = nil }
local angCorps, angAnimal = Angle(0, 0, 0), Angle(0, 0, 0)
local posAnimal = Vector(0, 0, 0)
local POS_CORPS = Vector(0, 0, 0)
local camPos, camVise, camAng = Vector(0, 0, 0), Vector(0, 0, 0), Angle(0, 0, 0)

local function Retirer(ent) if IsValid(ent) then ent:Remove() end end

local function ViderApercu()
    Retirer(apercu.tete) Retirer(apercu.corps) Retirer(apercu.animal)
    apercu.corps, apercu.tete, apercu.animal = nil, nil, nil
end

local function Modele(mdl)
    -- Pas util.IsValidModel : cote client il rend faux pour un modele que le
    -- serveur n'a pas precache, meme present sur le disque (banc du 12/12 : corps
    -- et tenue refuses, apercu vide). On teste le fichier.
    if not isstring(mdl) or string.sub(mdl, 1, 7) ~= "models/" or not file.Exists(mdl, "GAME") then return nil end
    local e = ClientsideModel(mdl, RENDERGROUP_OTHER)
    if not IsValid(e) then return nil end
    e:SetNoDraw(true)
    e:SetIK(false)
    return e
end

local function Poser(ent)
    for _, nom in ipairs({ "pose_standing_02", "idle_all_01", "idle_unarmed", "idle" }) do
        local s = ent:LookupSequence(nom)
        if s and s >= 0 then
            ent:ResetSequence(s)
            ent:SetCycle(0)
            ent:SetPlaybackRate(1)
            return
        end
    end
end

local function PersoDe(cid)
    for _, c in ipairs(ARK_AnimationCharacters or {}) do
        if tonumber(c.ark_char_id) == cid then return c end
    end
    return nil
end

--- (Re)cree le personnage, habille de `tenue` (un objet vetement) s'il y en a une.
local function HabillerApercu(cid, tenue)
    Retirer(apercu.tete) Retirer(apercu.corps)
    apercu.corps, apercu.tete, apercu.tenue = nil, nil, tenue
    local perso = PersoDe(cid)
    local cfg = tenue and ArkItemConfig and ArkItemConfig[tenue]
    local mdlCorps = (cfg and cfg.model) or (perso and perso.ark_body_model)
    local corps = Modele(mdlCorps)
    if not corps and cfg and perso then
        -- Tenue sans modele chargeable : le corps du perso plutot qu'un apercu vide.
        cfg = nil
        corps = Modele(perso.ark_body_model)
    end
    if not corps then return end
    corps:SetPos(POS_CORPS)
    corps:SetSkin(cfg and (tonumber(cfg.skin) or 0) or (tonumber(perso and perso.ark_body_skin) or 0))
    Poser(corps)
    apercu.corps = corps

    local tete = perso and Modele(perso.ark_head_model)
    if tete then
        tete:SetParent(corps)
        tete:AddEffects(EF_BONEMERGE)
        apercu.tete = tete
        if ApplyDraftToEntities then
            local flex = {}
            if isstring(perso.ark_flex_data) and perso.ark_flex_data ~= "" then
                flex = util.JSONToTable(perso.ark_flex_data) or {}
            end
            pcall(ApplyDraftToEntities, nil, corps, tete, {
                submaterials = {
                    hair = perso.ark_hair_submat, eyes = perso.ark_eye_submat_left,
                    face = "models/ark_characters/6", face_skin = perso.ark_skin_color,
                    body_skin = perso.ark_skin_color, bandeau_base = perso.ark_bandeau_submat,
                },
                bodygroups = { hair = perso.ark_hair_bodygroup },
                marques = ARK_MARQUES and ARK_MARQUES.Decoder and ARK_MARQUES.Decoder(perso.ark_marques) or nil,
                marques_corps = perso.ark_marques_corps,
                flexs = flex, size = 1, faction = perso.ark_faction or "konoha",
            })
        end
    end

    -- Cadrage d'apres la hauteur du modele : le personnage entier, pieds compris.
    local mn, mx = corps:GetRenderBounds()
    apercu.bas = mn.z
    apercu.haut = math.max(40, mx.z - mn.z)
end

--- Place la camera (sans rien allouer) : plus de recul quand un animal est la.
local function Cadrer()
    local haut, bas = apercu.haut or 72, apercu.bas or 0
    local recul = haut * (IsValid(apercu.animal) and 1.85 or 1.4)
    local zVise, zCam = bas + haut * 0.5, bas + haut * 0.56
    camVise:SetUnpacked(0, 0, zVise)
    camPos:SetUnpacked(recul, 0, zCam)
    camAng:SetUnpacked(math.deg(math.atan((zCam - zVise) / recul)), 180, 0)
end

local function AnimalApercu(id)
    if apercu.animalId == id then return end
    Retirer(apercu.animal)
    apercu.animal, apercu.animalId = nil, id
    local cfg = id and ArkItemConfig and ArkItemConfig[id]
    local ent = cfg and Modele(cfg.model)
    if not ent then return end
    ent:SetSkin(tonumber(cfg.skin) or 0)
    Poser(ent)
    local mn, mx = ent:GetRenderBounds()
    local taille = math.max(1, math.max(mx.z - mn.z, mx.x - mn.x, mx.y - mn.y))
    -- un animal plus grand que le personnage est ramene a sa taille
    if taille > 70 then ent:SetModelScale(70 / taille, 0) end
    apercu.animal = ent
end

-- Ce que l'apercu porte par defaut : ce qu'on demande en plus, sinon le kit.
local function Premier(cid, garde)
    for _, liste in ipairs({ EnComplement(cid) and Brouillon(cid).liste or {}, ListeKit(cid) }) do
        for _, el in ipairs(liste) do
            if garde(el) then return el.c end
        end
    end
    return nil
end

--- La premiere tenue complete.
local function TenueDuKit(cid)
    return Premier(cid, function(el)
        local cfg = el.t == "tenue" and ArkItemConfig and ArkItemConfig[el.c]
        return istable(cfg) and cfg.equipable == "vetement"
    end)
end

local function AnimalDuKit(cid)
    return Premier(cid, function(el) return el.t == "animal" end)
end

-- ── L'ecran ─────────────────────────────────────────────────────────────────

local filtre = { t = "tenue", groupe = nil, texte = "", page = 1 }

function CL.Fermer()
    local f = fen
    if IsValid(f) then f:Remove() end
    if fen == f then
        ViderApercu()
        apercu.tenue, apercu.animalId = nil, nil
        fen, ouvert = nil, nil
    end
end

function CL.Ouvrir(cid)
    cid = tonumber(cid)
    if not cid then return end
    local UI = ARK_UI
    if not (UI and UI.Button) then return end
    -- Autre personnage dans le meme ecran : on le rhabille sur place.
    if IsValid(fen) and ouvert ~= cid then
        ouvert = cid
        HabillerApercu(cid, TenueDuKit(cid))
        AnimalApercu(AnimalDuKit(cid))
    end
    ouvert = cid
    net.Start(PA.NET.ouvrir)
    net.WriteUInt(cid, 32)
    net.WriteString(cat.pret and versionCatalogue or "")
    net.SendToServer()
    Construire()
end

-- Panneaux reconstruits a chaque changement (jamais a chaque image).
local refs = {}

-- L'etiquette d'un article de la boutique du site.
local function Etiquette(x, y)
    local w = refs.etiquetteW or S(60)
    ARK_UI.Draw(S(5), x, y, w, S(20), ARK_UI.C(COL.GLACE, 38))
    Texte("Boutique", "ARK_PA_Petit", x + w / 2, y + S(10), COL.GLACE_C, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- « Nom (rang) · Nom (rang) » sur deux lignes au plus, sans couper un nom ; la
-- deuxieme finit par des points s'il en reste.
local function DeuxLignes(txt, police, largeur)
    local l = { "", "" }
    local n = 1
    surface.SetFont(police)
    for _, m in ipairs(string.Explode(" · ", txt)) do
        local essai = l[n] == "" and m or (l[n] .. " · " .. m)
        if n == 1 and l[1] ~= "" and surface.GetTextSize(essai) > largeur then
            n, essai = 2, m
        end
        l[n] = essai
    end
    return Clip(l[1], police, largeur), Clip(l[2], police, largeur)
end

Construire = function()
    local UI = ARK_UI
    local cid = ouvert
    if not (UI and cid) then return end
    local premiere = not IsValid(fen)
    if premiere then
        fen = vgui.Create("EditablePanel")
        fen:SetSize(ScrW(), ScrH())
        fen:SetPos(0, 0)
        fen:MakePopup()
        fen:SetKeyboardInputEnabled(false)
        fen.Accent = UI.GOLD
        fen.Ne = SysTime()
        UI.PrendreEchap(fen, function() CL.Fermer() end)
        fen.Paint = function(self, w, h)
            local k = UI.EaseOut(math.Clamp((SysTime() - self.Ne) / 0.22, 0, 1))
            UI.Blur(0, 0, w, h)
            surface.SetDrawColor(5, 7, 11, 194 * k)
            surface.DrawRect(0, 0, w, h)
        end
        fen.Think = function(self)
            if gui.IsGameUIVisible() then
                gui.HideGameUI()
                if self.UIArmee then CL.Fermer() end
                return
            end
            self.UIArmee = true
            -- les vignettes d'objets se cuisent une a une tant que l'ecran est la
            if ARK_INV and ARK_INV.ChargerVignette then ARK_INV.ChargerVignette() end
            -- Juste apres la creation, la liste des personnages peut arriver
            -- apres l'ecran : on reessaie l'apercu une fois par seconde.
            if not IsValid(apercu.corps) and ouvert and RealTime() > (self.ProchainApercu or 0) then
                self.ProchainApercu = RealTime() + 1
                if PersoDe(ouvert) then HabillerApercu(ouvert, TenueDuKit(ouvert)) end
            end
        end
        fen.OnRemove = function(self)
            if fen ~= self then return end
            ViderApercu()
            apercu.tenue, apercu.animalId, apercu.tenueKit, apercu.animalKit = nil, nil, nil, nil
            fen, ouvert = nil, nil
        end
        filtre.page = 1
    end
    -- Le kit arrive souvent APRES l'ouverture (banc du 12/12 : perso en corps nu) :
    -- a chaque reconstruction, on rhabille si la tenue ou l'animal du kit a change.
    -- Un survol de carte reste en place tant que le kit ne bouge pas.
    local tenueKit, animalKit = TenueDuKit(cid), AnimalDuKit(cid)
    if tenueKit ~= apercu.tenueKit or not IsValid(apercu.corps) then
        apercu.tenueKit = tenueKit
        HabillerApercu(cid, tenueKit)
    end
    if animalKit ~= apercu.animalKit then
        apercu.animalKit = animalKit
        AnimalApercu(animalKit)
    end
    for _, p in ipairs(fen:GetChildren()) do p:Remove() end
    refs = {}
    surface.SetFont("ARK_PA_Petit")
    refs.etiquetteW = surface.GetTextSize("Boutique") + S(14)

    local etat = etats[cid]
    local perso = PersoDe(cid)
    local nomPerso = (etat and etat.nom) or (perso and perso.ark_firstname) or ("#" .. cid)
    local modifiable = Modifiable(cid)
    local compl = EnComplement(cid)
    local ctx = Contexte(cid)
    -- Ce que dit la pastille du haut, et le motif d'un refus.
    local pastille, refuse, motif = nil, false, nil
    if compl then
        pastille = PA.LIBELLE_COMPLEMENT[etat.compl.statut] or (etat.ligne ~= false and PA.LIBELLE_STATUT.accepte or nil)
        refuse = etat.compl.statut == "refuse"
        motif = refuse and etat.compl.motif or nil
    elseif etat then
        pastille = PA.LIBELLE_STATUT[etat.statut]
        refuse = etat.statut == "refuse"
        motif = refuse and etat.motif or nil
    end

    local W = math.min(S(1440), ScrW() - S(60))
    local H = math.min(S(860), ScrH() - S(60))
    local px, py = math.floor((ScrW() - W) / 2), math.floor((ScrH() - H) / 2)
    local MARGE, HAUT, BAS = S(26), S(92), S(22)
    local GW = S(340)                         -- colonne de l'apercu
    local DW = S(350)                         -- colonne du kit
    local GX = MARGE
    local CX = GX + GW + S(22)
    local DX = W - MARGE - DW
    local CW = DX - S(22) - CX
    local CORPS_H = H - HAUT - BAS

    local surtitre = "PERSONNAGE D'ANIMATION › " .. string.upper(nomPerso)
    local p = vgui.Create("EditablePanel", fen)
    p:SetPos(px, py)
    p:SetSize(W, H)
    p.Accent = UI.GOLD
    p.Paint = function(self, w, h)
        local r = S(14)
        UI.Shadow(r, 0, 0, w, h, UI.C(COL.NOIR, 150), S(24), S(34))
        UI.Draw(r, 0, 0, w, h, UI.C(COL.VERRE, 252))
        UI.Out(r, 0, 0, w, h, COL.FILET, 1)
        Texte(surtitre, "ARK_PA_Sur", MARGE, S(26), COL.GLACE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        Texte("Kit du personnage", "ARK_PA_Titre", MARGE, S(44), COL.TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        if pastille then
            local c = refuse and COL.ROUGE or COL.GLACE
            surface.SetFont("ARK_PA_Onglet")
            local tw = surface.GetTextSize(pastille)
            local bx = w - MARGE - S(46) - tw - S(24)
            UI.Draw(S(8), bx, S(40), tw + S(24), S(30), UI.C(c, 26))
            UI.Out(S(8), bx, S(40), tw + S(24), S(30), UI.C(c, 90), 1)
            Texte(pastille, "ARK_PA_Onglet", bx + (tw + S(24)) / 2, S(55), c, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        surface.SetDrawColor(255, 255, 255, 18)
        surface.DrawRect(CX - S(11), HAUT, 1, CORPS_H)
        surface.DrawRect(DX - S(11), HAUT, 1, CORPS_H)
    end

    local fermer = UI.Button(p, "✕", { style = "ghost", h = 34, w = 34, onClick = function() CL.Fermer() end })
    fermer:SetPos(W - MARGE - S(34), S(38))

    -- ── Colonne de gauche : le personnage ──────────────────────────────────
    local VH = math.floor(CORPS_H * 0.62)
    local vue = vgui.Create("DPanel", p)
    vue:SetPos(GX, HAUT)
    vue:SetSize(GW, VH)
    vue.Yaw, vue.Glisse, vue.Dernier = apercu.yaw or 20, nil, RealTime()
    vue.OnMousePressed = function(self, code)
        if code == MOUSE_LEFT then self.Glisse = gui.MouseX() self:MouseCapture(true) end
    end
    vue.OnMouseReleased = function(self, code)
        if code == MOUSE_LEFT then self.Glisse = nil self:MouseCapture(false) end
    end
    vue:SetCursor("sizewe")
    vue.Paint = function(self, w, h)
        UI.Draw(S(12), 0, 0, w, h, UI.C(COL.CARTE, 255))
        UI.Out(S(12), 0, 0, w, h, COL.FILET, 1)
        local corps = apercu.corps
        if not IsValid(corps) then
            Texte("Aperçu indisponible", "ARK_PA_Corps", w / 2, h / 2, COL.MUET, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            return
        end
        local t = RealTime()
        local dt = math.min(0.1, t - self.Dernier)
        self.Dernier = t
        if self.Glisse then
            local mx = gui.MouseX()
            self.Yaw = self.Yaw + (mx - self.Glisse) * 0.6
            self.Glisse = mx
        else
            self.Yaw = self.Yaw + dt * 14
        end
        apercu.yaw = self.Yaw
        angCorps.y = self.Yaw
        corps:SetAngles(angCorps)
        corps:FrameAdvance(dt)
        local animal = apercu.animal
        if IsValid(animal) then
            -- a cote du personnage, tourne avec lui
            local rad = math.rad(self.Yaw + 90)
            posAnimal:SetUnpacked(math.cos(rad) * 34, math.sin(rad) * 34, 0)
            animal:SetPos(posAnimal)
            angAnimal.y = self.Yaw
            animal:SetAngles(angAnimal)
            animal:FrameAdvance(dt)
        end
        Cadrer()
        local x, y = self:LocalToScreen(0, 0)
        cam.Start3D(camPos, camAng, 34, x, y, w, h, 5, 4096)
            render.SuppressEngineLighting(true)
            render.SetLightingOrigin(camVise)
            render.ResetModelLighting(0.42, 0.45, 0.5)
            render.SetModelLighting(BOX_FRONT, 1, 1, 1)
            render.SetModelLighting(BOX_TOP, 0.9, 0.95, 1)
            render.SetColorModulation(1, 1, 1)
            render.SetBlend(1)
            corps:DrawModel()
            if ARK_MARQUES_CORPS then ARK_MARQUES_CORPS.Dessiner(corps) end
            if IsValid(apercu.tete) then apercu.tete:DrawModel() end
            if IsValid(animal) then animal:DrawModel() end
            render.SuppressEngineLighting(false)
        cam.End3D()
        Texte("Glisser pour tourner", "ARK_PA_Petit", w / 2, h - S(16), COL.DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local info = vgui.Create("DPanel", p)
    info:SetPos(GX, HAUT + VH + S(14))
    info:SetSize(GW, CORPS_H - VH - S(14))
    local nats = etat and istable(etat.natures) and table.concat(etat.natures, " · ") or ""
    info.Lignes = {
        { "Natures", nats ~= "" and nats or "Aucune" },
        { "Clan", (etat and etat.clan and etat.clan ~= "" and etat.clan) or "Aucun" },
    }
    info.Paint = function(self, w, h)
        local y = 0
        Texte("CE PERSONNAGE", "ARK_PA_Sur", 0, y, COL.GLACE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        y = y + S(22)
        for _, l in ipairs(self.Lignes) do
            Texte(l[1], "ARK_PA_Corps", 0, y, COL.MUET, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            Texte(l[2], "ARK_PA_CorpsB", w, y, COL.TEXTE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
            y = y + S(24)
        end
        Texte("Éléments du kit", "ARK_PA_Corps", 0, y, COL.MUET, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        Texte(refs.nbKit or "0", "ARK_PA_CorpsB", w, y, COL.TEXTE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        y = y + S(24)
        Texte("Articles de boutique", "ARK_PA_Corps", 0, y, COL.MUET, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        Texte(refs.nbBoutique or "", "ARK_PA_CorpsB", w, y, COL.TEXTE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        y = y + S(24)
        if self.MotifLignes then
            y = y + S(6)
            Texte("MOTIF DU REFUS", "ARK_PA_Sur", 0, y, COL.ROUGE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            y = y + S(20)
            for _, l in ipairs(self.MotifLignes) do
                Texte(l, "ARK_PA_Corps", 0, y, COL.TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                y = y + S(19)
            end
        elseif self.Attente then
            Texte(self.Attente, "ARK_PA_Corps", 0, y + S(6), COL.MUET, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
    end
    if motif and motif ~= "" and UI.Wrap then
        info.MotifLignes = UI.Wrap(motif, "ARK_PA_Corps", GW)
    end
    if compl and etat.compl.statut == "attente" then
        info.Attente = "Jouable pendant que le RMJ décide."
    elseif etat and etat.statut == "attente" then
        info.Attente = "Un RMJ doit valider ce kit sur le hub."
    end

    -- ── Colonne du centre : le catalogue ───────────────────────────────────
    local ongletsH = S(34)
    local x0 = CX
    for _, o in ipairs(ONGLETS) do
        surface.SetFont("ARK_PA_Onglet")
        local tw = surface.GetTextSize(o.nom)
        local b = vgui.Create("DButton", p)
        b:SetText("")
        b:SetPos(x0, HAUT)
        b:SetSize(tw + S(28), ongletsH)
        b.Hover = 0
        b.Paint = function(self, w, h)
            self.Hover = UI.Approach(self.Hover, self:IsHovered() and 1 or 0, FrameTime(), 14)
            local actif = filtre.t == o.t
            if actif then
                UI.Draw(S(8), 0, 0, w, h, UI.C(COL.OR, 255))
                Texte(o.nom, "ARK_PA_Onglet", w / 2, h / 2, COL.NOIR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            else
                UI.Draw(S(8), 0, 0, w, h, UI.C(COL.BLANC, 8 + 14 * self.Hover))
                Texte(o.nom, "ARK_PA_Onglet", w / 2, h / 2, COL.TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
        b.DoClick = function()
            if filtre.t == o.t then return end
            surface.PlaySound("ui/buttonclickrelease.wav")
            filtre.t, filtre.groupe, filtre.page = o.t, nil, 1
            Construire()
        end
        x0 = x0 + tw + S(28) + S(8)
    end

    -- recherche et categorie (pas pour les heritages : ils tiennent sur une page)
    local heritages = filtre.t == "heritage"
    local grilleY = HAUT + ongletsH + S(12)
    if not heritages then
        local ligneY = grilleY
        grilleY = ligneY + S(34) + S(12)
        local recherche = UI.Input(p, "Rechercher…", { host = fen, h = 34 })
        recherche:SetFont("ARK_PA_Corps")
        recherche:SetPos(CX, ligneY)
        recherche:SetSize(math.floor(CW * 0.55), S(34))
        recherche:SetText(filtre.texte or "")
        recherche:SetUpdateOnType(true)
        -- UI.Input se peint lui-meme et ne dessine pas son texte d'attente.
        local peindreRecherche = recherche.Paint
        recherche.Paint = function(self, w, h)
            peindreRecherche(self, w, h)
            if filtre.texte == "" and not self:HasFocus() then
                Texte("Rechercher…", "ARK_PA_Corps", S(10), h / 2, COL.DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
        recherche.OnValueChange = function(self, v)
            v = string.lower(string.Trim(v or ""))
            if v == filtre.texte then return end
            filtre.texte, filtre.page = v, 1
            if refs.RemplirGrille then refs.RemplirGrille() end
        end

        local combo = vgui.Create("DComboBox", p)
        combo:SetPos(CX + math.floor(CW * 0.55) + S(10), ligneY)
        combo:SetSize(CW - math.floor(CW * 0.55) - S(10), S(34))
        combo:SetFont("ARK_PA_Corps")
        combo:SetSortItems(false)
        combo:AddChoice("Toutes les catégories", false, filtre.groupe == nil)
        if cat.boutique[filtre.t] then
            combo:AddChoice("Boutique  (" .. cat.boutique[filtre.t] .. ")", GROUPE_BOUTIQUE, filtre.groupe == GROUPE_BOUTIQUE)
        end
        for _, g in ipairs(cat.groupes[filtre.t] or {}) do
            combo:AddChoice(g.nom .. "  (" .. g.n .. ")", g.g, filtre.groupe == g.g)
        end
        combo.OnSelect = function(_, _, _, data)
            filtre.groupe = data or nil
            filtre.page = 1
            if refs.RemplirGrille then refs.RemplirGrille() end
        end
    end

    local piedH = S(34)
    local grille = vgui.Create("DPanel", p)
    grille:SetPos(CX, grilleY)
    grille:SetSize(CW, CORPS_H - (grilleY - HAUT) - piedH - S(8))
    grille.Paint = function(self, w, h)
        if not cat.pret then
            Texte("Chargement du catalogue…", "ARK_PA_Corps", w / 2, h / 2, COL.MUET, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        elseif self.Vide then
            Texte("Rien ne correspond.", "ARK_PA_Corps", w / 2, h / 2, COL.MUET, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    local pied = vgui.Create("DPanel", p)
    pied:SetPos(CX, grilleY + grille:GetTall() + S(8))
    pied:SetSize(CW, piedH)
    pied.Paint = function(self, w, h)
        Texte(self.Compte or "", "ARK_PA_Chiffre", 0, h / 2, COL.MUET, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        Texte(self.Page or "", "ARK_PA_Chiffre", w - S(84), h / 2, COL.TEXTE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    local function Bouton(parent, txt, x, w, surClic)
        local b = UI.Button(parent, txt, { style = "ghost", h = 30, w = 34, onClick = surClic })
        b:SetPos(x, S(2))
        b:SetSize(w, S(30))
        return b
    end

    local COLS = heritages and 1 or math.max(1, math.floor((CW + S(10)) / (S(214) + S(10))))
    local CARTE_W = math.floor((CW - (COLS - 1) * S(10)) / COLS)
    local CARTE_H = heritages and S(88) or S(78)
    local LIGNES = math.max(1, math.floor((grille:GetTall() + S(10)) / (CARTE_H + S(10))))
    local PAR_PAGE = COLS * LIGNES

    local precedent, suivant
    local Ajouter, Oter

    local function Montre(e)
        -- Un heritage que ce personnage ne peut pas avoir reste visible, avec la raison.
        if heritages then return true end
        if filtre.groupe == GROUPE_BOUTIQUE then
            if not e.b then return false end
        elseif filtre.groupe and e.g ~= filtre.groupe then
            return false
        end
        return (filtre.texte == "" or string.find(e.bas, filtre.texte, 1, true) ~= nil) and PA.ExigenceOK(e.x, ctx)
    end

    -- Le fond d'une carte et son icone ; rend le mot ecrit a droite et sa couleur.
    local function PeindreCarte(self, e, w, h, permis)
        self.Hover = UI.Approach(self.Hover, (permis and self:IsHovered()) and 1 or 0, FrameTime(), 14)
        local demande = refs.kitSet and refs.kitSet[e.cle]
        UI.Draw(S(10), 0, 0, w, h, UI.C(COL.CARTE, 255))
        if self.Hover > 0.01 then UI.Draw(S(10), 0, 0, w, h, UI.C(COL.BLANC, 10 * self.Hover)) end
        if demande then
            UI.Out(S(10), 0, 0, w, h, UI.C(COL.OR, 230), 2)
        else
            UI.Out(S(10), 0, 0, w, h, COL.FILET, 1)
        end
        local m = S(9)
        UI.Draw(S(8), m, m, h - 2 * m, h - 2 * m, UI.C(COL.NOIR, 90))
        DessinerIcone(e, m + S(3), m + S(3), h - 2 * m - S(6), h - 2 * m - S(6), permis and 255 or 70)
        if demande then return compl and "Demandé" or "Dans le kit", COL.OR end
        if refs.donne and refs.donne[e.cle] then return "Dans le kit", COL.MUET end
        if A_NIVEAU[e.t] then return e.lvlTxt, COL.DIM end
        return nil
    end

    refs.RemplirGrille = function()
        if not IsValid(grille) then return end
        grille:Clear()
        local vueListe = {}
        if cat.pret then
            for _, e in ipairs(cat.parType[filtre.t] or {}) do
                if Montre(e) then vueListe[#vueListe + 1] = e end
            end
        end
        local pages = math.max(1, math.ceil(#vueListe / PAR_PAGE))
        filtre.page = math.Clamp(filtre.page, 1, pages)
        grille.Vide = cat.pret and #vueListe == 0
        pied.Compte = cat.pret and (#vueListe .. " résultat" .. (#vueListe > 1 and "s" or "")) or ""
        pied.Page = filtre.page .. " / " .. pages
        if IsValid(precedent) then precedent:SetEnabled2(filtre.page > 1) end
        if IsValid(suivant) then suivant:SetEnabled2(filtre.page < pages) end

        local debut = (filtre.page - 1) * PAR_PAGE
        for i = 1, PAR_PAGE do
            local e = vueListe[debut + i]
            if not e then break end
            local col = (i - 1) % COLS
            local lig = math.floor((i - 1) / COLS)
            local c = vgui.Create("DButton", grille)
            c:SetText("")
            c:SetPos(col * (CARTE_W + S(10)), lig * (CARTE_H + S(10)))
            c:SetSize(CARTE_W, CARTE_H)
            c.Hover = 0
            local permis = PA.ExigenceOK(e.x, ctx)
            local nomCourt = Clip(e.n, "ARK_PA_Nom", CARTE_W - CARTE_H - S(14))
            local sousTitre
            if e.t == "tech" then
                sousTitre = (e.r ~= "" and ("Rang " .. e.r .. " · ") or "") .. NomGroupe(e.g)
            else
                sousTitre = NomGroupe(e.g) .. ((e.r ~= "" and not e.b) and (" · " .. e.r) or "")
            end
            -- Deux lignes seulement (trois se chevauchaient a 78 px) : « Dans le kit »
            -- ou les niveaux se calent a droite de la deuxieme.
            surface.SetFont("ARK_PA_Petit")
            local etiquetteW = surface.GetTextSize("Dans le kit")
            -- Article de boutique : l'etiquette d'abord ; « Dans le kit » remplace alors
            -- la categorie, au lieu de la couper.
            local decale = e.b and (refs.etiquetteW + S(8)) or 0
            sousTitre = Clip(sousTitre, "ARK_PA_Petit", CARTE_W - CARTE_H - S(12) - (e.b and decale or etiquetteW + S(12)))
            c.Paint = function(self, w, h)
                local mot, coul = PeindreCarte(self, e, w, h, true)
                local tx = h + S(2)
                Texte(nomCourt, "ARK_PA_Nom", tx, S(15), COL.TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                if e.b then Etiquette(tx, S(43)) end
                if not (mot and e.b) then Texte(sousTitre, "ARK_PA_Petit", tx + decale, S(42), COL.MUET, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP) end
                if mot then Texte(mot, "ARK_PA_Petit", w - S(10), S(42), coul, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP) end
            end
            if heritages then
                -- Une carte par ligne : le nom, ses techniques, et la raison ecrite
                -- quand ce personnage ne peut pas l'avoir.
                local l1, l2 = DeuxLignes(e.y, "ARK_PA_Petit", CARTE_W - CARTE_H - S(14))
                local raison = not permis and Maj(PA.TexteExigence(e.x)) or nil
                c.Paint = function(self, w, h)
                    local mot, coul = PeindreCarte(self, e, w, h, permis)
                    local tx = h + S(2)
                    Texte(nomCourt, "ARK_PA_Nom", tx, S(8), permis and COL.TEXTE or COL.MUET, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                    Texte(l1, "ARK_PA_Petit", tx, S(36), permis and COL.MUET or COL.DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                    Texte(l2, "ARK_PA_Petit", tx, S(56), permis and COL.MUET or COL.DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                    Texte(raison or mot, "ARK_PA_Petit", w - S(12), S(10), raison and COL.GLACE or coul, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
                end
            end
            c.OnCursorEntered = function()
                if e.t == "tenue" and ArkItemConfig and ArkItemConfig[e.c] and ArkItemConfig[e.c].equipable == "vetement"
                   and apercu.tenue ~= e.c then
                    HabillerApercu(cid, e.c)
                elseif e.t == "animal" then
                    AnimalApercu(e.c)
                end
            end
            c.DoClick = function()
                if not modifiable then return Dire("Kit en lecture seule.", false) end
                if not permis then return Dire(e.n .. " : " .. PA.TexteExigence(e.x) .. ".", false) end
                surface.PlaySound("ui/buttonclickrelease.wav")
                if Demande(cid, e.t, e.c) then Oter(e.t, e.c) else Ajouter(e) end
            end
        end
    end

    precedent = Bouton(pied, "‹", CW - S(76), S(34), function()
        filtre.page = filtre.page - 1
        refs.RemplirGrille()
    end)
    suivant = Bouton(pied, "›", CW - S(34), S(34), function()
        filtre.page = filtre.page + 1
        refs.RemplirGrille()
    end)

    -- ── Colonne de droite : le kit ─────────────────────────────────────────
    local entete = vgui.Create("DPanel", p)
    entete:SetPos(DX, HAUT)
    entete:SetSize(DW, S(34))
    entete.Paint = function(self, w, h)
        Texte("LE KIT", "ARK_PA_Sur", 0, h / 2, COL.GLACE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        Texte(refs.total or "", "ARK_PA_Chiffre", w, h / 2, COL.MUET, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    local basH = modifiable and S(140) or S(56)
    local kitScroll = UI.Scroll(p)
    kitScroll:SetPos(DX, HAUT + S(40))
    kitScroll:SetSize(DW, CORPS_H - S(40) - basH - S(10))

    -- `fixe` : deja donne, en lecture seule.
    local function Ligne(parent, el, e, fixe)
        local reglable = modifiable and not fixe
        local chiffre = A_NIVEAU[el.t] or el.t == "objet"
        local boutique = (e and e.b) or el.b
        local l = vgui.Create("DPanel", parent)
        l:Dock(TOP)
        l:DockMargin(0, 0, S(8), S(6))
        l:SetTall(S(48))
        local nom = e and e.n or el.c
        local absent = not e or (etats[cid] and etats[cid].absentSet[PA.Cle(el.t, el.c)])
        -- Le nom s'arrete avant le niveau ou la quantite (ils se touchaient) ; la
        -- largeur reelle de la ligne dockee n'est connue qu'a sa mise en page.
        local texteNom = Clip(nom, "ARK_PA_Nom", DW - S(48) - S(160))
        local function Rogner(w)
            local reserve = reglable and S(94) or S(12)
            if chiffre then
                surface.SetFont("ARK_PA_Chiffre")
                reserve = reserve + surface.GetTextSize(el.t == "objet" and QTE[PA.MAX_QTE] or NIV[PA.MAX_NIVEAU]) + S(10)
            elseif reglable then
                reserve = S(40)
            end
            if boutique then reserve = reserve + refs.etiquetteW + S(8) end
            texteNom = Clip(nom, "ARK_PA_Nom", math.max(S(40), w - l:GetTall() - S(4) - reserve))
        end
        l.PerformLayout = function(self, w) Rogner(w) end
        l.Paint = function(self, w, h)
            UI.Draw(S(8), 0, 0, w, h, UI.C(COL.CARTE, 255))
            UI.Draw(S(6), S(6), S(6), h - S(12), h - S(12), UI.C(COL.NOIR, 90))
            if e then DessinerIcone(e, S(8), S(8), h - S(16), h - S(16)) end
            Texte(texteNom, "ARK_PA_Nom", h + S(4), h / 2, absent and COL.ROUGE or COL.TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if absent then
                Texte("retiré du jeu", "ARK_PA_Petit", h + S(4), h - S(5), COL.ROUGE, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
            end
            if chiffre then
                Texte(el.t == "objet" and QTE[el.q or 1] or NIV[el.n or 1], "ARK_PA_Chiffre", w - (reglable and S(94) or S(12)),
                    h / 2, COL.TEXTE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            elseif boutique then
                Etiquette(w - (reglable and S(40) or S(12)) - refs.etiquetteW, (h - S(20)) / 2)
            end
        end
        if not reglable then return end
        -- Les boutons se calent sur la largeur REELLE de la ligne (dockee : elle
        -- ne la connait qu'a sa mise en page), a `recul` px du bord droit.
        local boutons = {}
        l.PerformLayout = function(self, w)
            Rogner(w)
            for _, b in ipairs(boutons) do b:SetPos(w - b.Recul, S(12)) end
        end
        local function Petit(txt, recul, surClic, danger)
            local b = vgui.Create("DButton", l)
            b:SetText("")
            b.Recul = recul
            boutons[#boutons + 1] = b
            b:SetSize(S(24), S(24))
            b.Hover = 0
            b.Paint = function(self, w, h)
                self.Hover = UI.Approach(self.Hover, self:IsHovered() and 1 or 0, FrameTime(), 14)
                UI.Draw(S(6), 0, 0, w, h, UI.C(COL.BLANC, 10 + 18 * self.Hover))
                Texte(txt, "ARK_PA_CorpsB", w / 2, h / 2 - 1, (danger and self.Hover > 0.5) and COL.ROUGE
                    or (self.Hover > 0.5 and COL.OR or COL.TEXTE), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            b.DoClick = function()
                surface.PlaySound("ui/buttonclickrelease.wav")
                surClic()
            end
        end
        if chiffre then
            -- En complement : un niveau au-dessus du niveau donne, une quantite en plus.
            local donne = refs.donne[PA.Cle(el.t, el.c)]
            local cle = el.t == "objet" and "q" or "n"
            local min = cle == "n" and donne and math.min((donne.n or 1) + 1, PA.MAX_NIVEAU) or 1
            local max = cle == "n" and ((e and e.m) or 1) or (PA.MAX_QTE - (donne and donne.q or 0))
            Petit("−", S(88), function()
                el[cle] = math.max(min, (el[cle] or 1) - 1)
                Brouillon(cid).sale = true
            end)
            Petit("+", S(60), function()
                el[cle] = math.min(max, (el[cle] or 1) + 1)
                Brouillon(cid).sale = true
            end)
        end
        Petit("✕", S(32), function() Oter(el.t, el.c) end, true)
    end

    refs.RemplirKit = function()
        if not IsValid(kitScroll) then return end
        kitScroll:Clear()
        local tout = ListeKit(cid)
        local liste = compl and Brouillon(cid).liste or tout
        -- ce que les cartes du catalogue lisent a chaque image, calcule ici
        refs.kitSet, refs.donne = {}, {}
        for _, el in ipairs(liste) do refs.kitSet[PA.Cle(el.t, el.c)] = true end
        if compl then
            for _, el in ipairs(etats[cid].kit) do refs.donne[PA.Cle(el.t, el.c)] = el end
        end
        local boutique = 0
        for _, el in ipairs(tout) do
            local e = cat.index[PA.Cle(el.t, el.c)]
            if el.b or (e and e.b) then boutique = boutique + 1 end
        end
        refs.nbKit, refs.total = tostring(#tout), SUR_MAX[#tout]
        refs.nbBoutique = boutique .. " / " .. PA.MAX_BOUTIQUE

        local function Titre(txt, droite, col)
            local titre = vgui.Create("DPanel", kitScroll)
            titre:Dock(TOP)
            titre:DockMargin(0, S(4), S(8), S(6))
            titre:SetTall(S(20))
            titre.Paint = function(_, w, h)
                Texte(txt, "ARK_PA_Sur", 0, h / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                Texte(droite, "ARK_PA_Chiffre", w, h / 2, COL.DIM, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end
        local function Vide(txt)
            local vide = vgui.Create("DPanel", kitScroll)
            vide:Dock(TOP)
            vide:SetTall(S(44))
            vide.Paint = function()
                Texte(txt, "ARK_PA_Corps", 0, S(6), COL.MUET, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            end
        end
        -- Une liste rangee par type ; `titres` : un titre « n / limite » par type.
        local function Lister(l, titres, fixe)
            for _, t in ipairs(PA.ORDRE_TYPES) do
                local n = Compter(l, t)
                if n > 0 then
                    if titres then Titre(NOM_TYPE[t], n .. " / " .. PA.MAX_PAR_TYPE[t], COL.MUET) end
                    for _, el in ipairs(l) do
                        if el.t == t then Ligne(kitScroll, el, cat.index[PA.Cle(el.t, el.c)], fixe) end
                    end
                end
            end
        end

        if compl then
            Titre("À DEMANDER", tostring(#liste), COL.GLACE)
            if #liste == 0 then Vide("Choisis un ajout dans le catalogue.") end
            Lister(liste, false, false)
            local kit = etats[cid].kit
            if #kit > 0 then
                Titre("DÉJÀ DONNÉ", tostring(#kit), COL.GLACE)
                Lister(kit, false, true)
            end
        elseif #liste == 0 then
            Vide(modifiable and "Choisis des éléments dans le catalogue." or "Kit vide.")
        else
            Lister(liste, true, false)
        end
    end

    Ajouter = function(e)
        local b = Brouillon(cid)
        local el = { t = e.t, c = e.c, b = e.b }
        if A_NIVEAU[e.t] then el.n = e.m end
        if e.t == "objet" then el.q = 1 end
        -- Les memes regles que le serveur : place, boutique, un seul heritage.
        local ok, pourquoi
        if compl then
            local _, gardes, rejetes = PA.Completer(ListeKit(cid), { el })
            ok, pourquoi = gardes[1] ~= nil, rejetes[1] and rejetes[1].motif
        else
            ok, pourquoi = PA.Place(b.liste, el)
        end
        if not ok then return Dire(Maj(pourquoi) .. ".", false) end
        b.liste[#b.liste + 1] = el
        b.sale = true
        if e.t == "tenue" and ArkItemConfig and ArkItemConfig[e.c] and ArkItemConfig[e.c].equipable == "vetement" then
            HabillerApercu(cid, e.c)
        elseif e.t == "animal" then
            AnimalApercu(e.c)
        end
        refs.RemplirKit()
    end

    Oter = function(t, c)
        local b = Brouillon(cid)
        for i, el in ipairs(b.liste) do
            if el.t == t and el.c == c then table.remove(b.liste, i) break end
        end
        b.sale = true
        if t == "tenue" and apercu.tenue == c then HabillerApercu(cid, TenueDuKit(cid)) end
        if t == "animal" and apercu.animalId == c then AnimalApercu(AnimalDuKit(cid)) end
        refs.RemplirKit()
    end

    -- ── Bas de la colonne : note et envoi ──────────────────────────────────
    local bas = vgui.Create("DPanel", p)
    bas:SetPos(DX, HAUT + CORPS_H - basH)
    bas:SetSize(DW, basH)
    bas.Paint = function(self, w, h)
        if message and RealTime() < messageFin then
            Texte(message, "ARK_PA_Corps", 0, h - S(10), messageOk and COL.GLACE or COL.ROUGE, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        elseif not modifiable then
            Texte("Kit en lecture seule.", "ARK_PA_Corps", 0, h - S(10), COL.MUET, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        elseif Brouillon(cid).sale then
            Texte("Non envoyé", "ARK_PA_Corps", 0, h - S(10), COL.MUET, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        end
    end

    if modifiable then
        local note = UI.Input(bas, "Note pour le RMJ (facultatif)", { host = fen, h = 36 })
        note:SetFont("ARK_PA_Corps")
        note:SetPos(0, 0)
        note:SetSize(DW, S(36))
        note:SetText(Brouillon(cid).note or "")
        note:SetUpdateOnType(true)
        note.AllowInput = function(self) return (utf8.len(self:GetValue() or "") or 0) >= PA.MAX_NOTE end
        note.OnValueChange = function(self, v)
            local b = Brouillon(cid)
            if (b.note or "") == v then return end
            b.note = v
            b.sale = true
        end

        local function Envoyer(t)
            local data = util.Compress(util.TableToJSON(t) or "{}") or ""
            if #data == 0 or #data > 16 * 1024 then return Dire("Kit trop lourd à envoyer.", false) end
            net.Start(PA.NET.envoyer)
            net.WriteUInt(cid, 32)
            net.WriteUInt(#data, 16)
            net.WriteData(data, #data)
            net.SendToServer()
            Dire("Envoi…", true)
        end
        local envoyer = UI.Button(bas, "ENVOYER AU RMJ", { style = "primary", h = 44, onClick = function()
            local b = Brouillon(cid)
            if compl and #b.liste == 0 then return Dire("Choisis d'abord un ajout dans le catalogue.", false) end
            Envoyer({ kit = PA.Normaliser(b.liste), note = b.note or "", compl = compl or nil })
        end })
        envoyer:SetPos(0, S(46))
        -- Une demande de complement deja envoyee (ou refusee) s'annule.
        local aAnnuler = compl and etat.compl.statut ~= ""
        envoyer:SetSize(DW - (aAnnuler and S(120) or 0), S(44))
        if aAnnuler then
            local annuler = UI.Button(bas, "ANNULER", { style = "ghost", h = 44, onClick = function()
                Envoyer({ compl = true, annuler = true })
            end })
            annuler:SetPos(DW - S(110), S(46))
            annuler:SetSize(S(110), S(44))
        end
    end

    Rafraichir = function()
        if refs.RemplirKit then refs.RemplirKit() end
    end

    refs.RemplirGrille()
    refs.RemplirKit()
end

-- Rien ne reste a la deconnexion du lobby (changement de personnage, menu ferme).
hook.Add("ShutDown", "ArkPA_Vider", function() ViderApercu() end)

