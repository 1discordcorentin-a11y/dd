-- oink.industries
-- lua source: addons/lbdh_perf_patch/lua/autorun/client/lbdh_perf_prechargement.lua
--[[ ============================================================================
    LBDH perf — préchargement aux moments morts                        [CLIENT]

    Charger un modèle ou une image pour la première fois est synchrone dans
    Source : l'image du jeu se fige le temps de lire le disque (20 à 600 ms).
    On ne peut pas l'éviter, seulement le déplacer. Ce fichier le déplace vers
    des moments où le joueur ne joue pas, un élément à la fois :

      * joueur mort (écran de mort, attente de la réapparition) : modèles,
        puis images du F4 ;
      * tableau des scores LBDH ouvert (Tab) : images du F4 seulement. Un
        modèle figerait trop longtemps un joueur encore en vie.

    Jamais en jeu actif, jamais pendant la frappe (chat), jamais F4 ouvert.
    Après chaque chargement, on laisse au moins autant de temps libre qu'il en
    a pris (0,25 s au minimum) : l'écran de mort n'est jamais figé d'un bloc.

    Modèles (mesures lbdh_freeze du 20 au 30/09) :
      * trousse IFAK (fas2_ifak) : SWEP:Initialize crée v_ifak, w_ifak et
        v_m67 pour chaque trousse de chaque joueur (79 gels, 162 ms en moyenne) ;
      * seringue de réanimation ;
      * lunettes ARC9 à réticule (pièces RTScope : 140 chargements, jusqu'à
        476 ms) ;
      * armes rangées (holsters) de tous les joueurs, d'après la liste que le
        serveur envoie déjà (124 chargements, jusqu'à 586 ms).
    Images : celles que le F4 charge d'un coup à sa première ouverture (config
    du F4, icônes des postes), par les fonctions du menu (F4.Material,
    F4.IconMaterial) : elles tombent donc dans son propre cache.

    Aucun contenu en plus : uniquement ce que le jeu aurait chargé plus tard.
    Un modèle chargé reste en mémoire jusqu'au changement de carte (un seul gel
    par modèle et par session dans les journaux), d'où le ClientsideModel
    aussitôt supprimé. Chaque chargement est marqué dans lbdh_freeze.
    État de la file : lbdh_prechargement_etat dans la console.
============================================================================ ]]

if SERVER then return end

-- État gardé dans une globale : un rechargement à chaud du fichier ne fait pas
-- recharger ce qui l'a déjà été.
LBDHPrechargement = LBDHPrechargement or {}
local P = LBDHPrechargement
P.faits = P.faits or {}     -- [genre .. ":" .. chemin en minuscules] = true
P.charges = P.charges or 0  -- nombre de chargements faits (diagnostic)

local PERIODE    = 0.1   -- s entre deux passages du timer
local ECART_MIN  = 0.25  -- s au moins entre deux chargements
local DEBUT      = 5     -- s après l'arrivée en jeu avant le premier chargement
local APRES_MORT = 1     -- s après la mort : on laisse démarrer l'écran de mort

local IFAK = "fas2_ifak"
local GRENADE_IFAK = "models/weapons/v_m67.mdl" -- modèle créé lui aussi par SWEP:Initialize de la trousse

local VIDE = {}

-- Clé d'un élément : genre + chemin en minuscules. Mémorisée par chemin brut,
-- pour ne pas refabriquer les mêmes chaînes à chaque passage pendant la mort.
local clesConnues = { mdl = {}, f4 = {}, icone = {} }

local function cle(genre, chemin)
    local t = clesConnues[genre]
    local k = t[chemin]
    if not k then
        local bas = string.gsub(string.lower(chemin), "\\", "/")
        k = genre .. ":" .. bas
        t[chemin] = k
    end
    return k
end

local function aFaire(genre, chemin)
    return isstring(chemin) and chemin ~= "" and not P.faits[cle(genre, chemin)]
end

----------------------------------------------------------------
-- Modèles
----------------------------------------------------------------

local lunettes -- construite une fois qu'ARC9 a chargé ses pièces

local function listeLunettes()
    if lunettes then return lunettes end

    -- ARC9 pas encore prêt : on ne fige pas une liste vide, on réessaiera
    local A = ARC9
    if not (istable(A) and istable(A.Attachments) and next(A.Attachments) ~= nil) then return VIDE end

    local liste, vu = {}, {}

    local function ajouter(chemin)
        if isstring(chemin) and chemin ~= "" and not vu[chemin] then
            vu[chemin] = true
            liste[#liste + 1] = chemin
        end
    end

    for _, att in pairs(A.Attachments) do
        if istable(att) and att.RTScope then
            ajouter(att.Model)
            ajouter(att.WorldModel)
        end
    end

    lunettes = liste
    return lunettes
end

-- Appelle visite(chemin) pour chaque modèle candidat, dans l'ordre de priorité.
-- S'arrête et renvoie le chemin dès que visite renvoie vrai.
local function parcourirModeles(visite)
    -- trousse de soins : les trois modèles de SWEP:Initialize
    local swep = weapons.GetStored(IFAK)
    if istable(swep) then
        if visite(swep.VM) then return swep.VM end
        if visite(swep.WM) then return swep.WM end
        if visite(GRENADE_IFAK) then return GRENADE_IFAK end
    end

    -- seringue de réanimation
    local rea = LBDH_REA
    if istable(rea) and visite(rea.ModeleSeringue) then return rea.ModeleSeringue end

    -- lunettes ARC9
    for _, chemin in ipairs(listeLunettes()) do
        if visite(chemin) then return chemin end
    end

    -- armes rangées de tous les joueurs (liste du serveur, connue même hors de
    -- vue : ce sont les modèles que le holster créera quand ils approcheront)
    local WH = WepHolster
    if istable(WH) and istable(WH.PlayerWeps) and istable(WH.wepInfo) then
        for _, entree in pairs(WH.PlayerWeps) do
            if istable(entree) and istable(entree.list) then
                for _, classe in ipairs(entree.list) do
                    local data = WH.wepInfo[classe]
                    local chemin = istable(data) and data.Model or nil
                    if visite(chemin) then return chemin end
                end
            end
        end
    end
end

local function modeleAFaire(chemin)
    return aFaire("mdl", chemin)
end

----------------------------------------------------------------
-- Images du F4
----------------------------------------------------------------

local images -- { {genre, chemin, cle}, ... } construite une fois le F4 prêt

local function estImage(chemin)
    local bas = string.lower(chemin)
    local ext = string.sub(bas, -4)
    return string.sub(bas, 1, 10) == "materials/" and (ext == ".png" or ext == ".jpg")
end

-- Chemins d'images de la config du F4 (fonds, diaporamas, logos, insignes).
local function scanF4(t, profondeur, vus, ajouter)
    if profondeur > 5 or vus[t] then return end
    vus[t] = true

    for k, v in pairs(t) do
        if isstring(v) then
            if estImage(v) then
                -- les icônes (clé "icon") passent par F4.IconMaterial (mipmaps),
                -- le reste par F4.Material : les mêmes appels que le menu
                ajouter(k == "icon" and "icone" or "f4", v)
            end
        elseif istable(v) then
            scanF4(v, profondeur + 1, vus, ajouter)
        end
    end
end

local function listeImages()
    if images then return images end

    local F4 = istable(LBDH) and LBDH.F4 or nil
    if not (istable(F4) and F4.Ready and isfunction(F4.Material) and isfunction(F4.IconMaterial) and istable(F4.Config)) then
        return VIDE
    end

    local liste, vu = {}, {}

    local function ajouter(genre, chemin)
        if not isstring(chemin) or chemin == "" then return end

        local k = cle(genre, chemin)
        if vu[k] then return end

        vu[k] = true
        liste[#liste + 1] = { genre, chemin, k }
    end

    scanF4(F4.Config, 1, {}, ajouter)

    if istable(RPExtraTeams) then
        for _, job in ipairs(RPExtraTeams) do
            if istable(job) then ajouter("icone", job.icon) end
        end
    end

    ajouter("f4", "materials/f4/circle.png")            -- icône par défaut d'une ligne de poste
    ajouter("icone", "materials/f4/grades/grenade.png") -- groupe « Spécialités d'escouade » (vgui/cl_jobs.lua)

    images = liste
    return images
end

local function premiereImage()
    for _, it in ipairs(listeImages()) do
        if not P.faits[it[3]] then return it[1], it[2] end
    end
end

----------------------------------------------------------------
-- Moment et chargement
----------------------------------------------------------------

-- "mort", "tab" ou nil (ne rien charger).
local function moment(maintenant)
    local lp = LocalPlayer()
    if not IsValid(lp) then return nil end

    P.arrivee = P.arrivee or maintenant

    local mort = not lp:Alive()
    if mort then
        P.mortDepuis = P.mortDepuis or maintenant
    else
        P.mortDepuis = nil
    end

    if maintenant - P.arrivee < DEBUT then return nil end

    -- frappe en cours (chat, champ de recherche) : un gel mangerait des lettres
    if IsValid(vgui.GetKeyboardFocus()) then return nil end

    local F4 = istable(LBDH) and LBDH.F4 or nil
    if istable(F4) and isfunction(F4.IsOpen) and F4.IsOpen() then return nil end

    if mort then
        if maintenant - P.mortDepuis >= APRES_MORT then return "mort" end
        return nil
    end

    local sb = istable(LBDHScoreboard) and LBDHScoreboard.Frame or nil
    if IsValid(sb) and sb:IsVisible() then return "tab" end

    return nil
end

local function charger(genre, chemin)
    if genre == "mdl" then
        -- même chemin de chargement que le holster, ARC9 et la trousse
        local mdl = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
        if IsValid(mdl) then mdl:Remove() end
        return
    end

    local F4 = istable(LBDH) and LBDH.F4 or nil
    if not istable(F4) then return end

    local fn = genre == "icone" and F4.IconMaterial or F4.Material
    if isfunction(fn) then fn(chemin) end
end

local function etape()
    local maintenant = SysTime()
    local m = moment(maintenant)
    if not m then return end
    if maintenant < (P.prochain or 0) then return end

    local genre, chemin
    if m == "mort" then
        chemin = parcourirModeles(modeleAFaire)
        if chemin then genre = "mdl" end
    end
    if not genre then genre, chemin = premiereImage() end
    if not genre then return end

    -- noté avant le chargement : une erreur ne le fera pas recommencer
    P.faits[cle(genre, chemin)] = true

    -- modèle absent du disque (contenu pas téléchargé) : rien à charger
    if genre == "mdl" and not file.Exists(chemin, "GAME") then return end

    if istable(LBDHFreeze) and isfunction(LBDHFreeze.Mark) then
        LBDHFreeze.Mark("prechargement " .. chemin)
    end

    local t0 = SysTime()
    charger(genre, chemin)
    local fin = SysTime()

    -- gel voulu : lbdh_freeze ne le compte pas comme un gel subi
    if istable(LBDHFreeze) and istable(LBDHFreeze.S) then
        LBDHFreeze.S.volontaireA = fin
    end

    P.charges = P.charges + 1
    P.prochain = fin + math.max(ECART_MIN, fin - t0)
end

timer.Create("lbdh_perf_prechargement", PERIODE, 0, function()
    local ok, err = pcall(etape)
    if not ok then
        timer.Remove("lbdh_perf_prechargement")
        ErrorNoHalt("[lbdh_perf_prechargement] arrêté : " .. tostring(err) .. "\n")
    end
end)

concommand.Add("lbdh_prechargement_etat", function()
    local modeles, vus = 0, {}
    parcourirModeles(function(chemin)
        if modeleAFaire(chemin) and not vus[chemin] then
            vus[chemin] = true
            modeles = modeles + 1
        end
        return false
    end)

    local restantes = 0
    for _, it in ipairs(listeImages()) do
        if not P.faits[it[3]] then restantes = restantes + 1 end
    end

    print(string.format("[LBDH] préchargement : %d chargés, restent %d modèles et %d images du F4",
        P.charges, modeles, restantes))
end)

