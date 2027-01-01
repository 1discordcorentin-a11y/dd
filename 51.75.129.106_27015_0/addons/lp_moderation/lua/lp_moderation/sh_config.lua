-- oink.industries
-- lua source: addons/lp_moderation/lua/lp_moderation/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_moderation : configuration partagée
---------------------------------------------------------------------------]]
LPMod.Config = {
    Touche = KEY_F6,                  -- ouvre le panneau staff
    CommandeChat = "!staff",
    Police = 1.2,                     -- taille des textes du panneau et des fenêtres staff (1.0 = petite)
    Besoins = { RayonMin = 50, RayonMax = 1000 }, -- unités Source

    -- Groupes ULX qui reçoivent par défaut les nouvelles permissions (modifiables ensuite dans XGUI)
    -- 1.9.1 : « supermodo » (affiché Superadmin) entre admin et resp_staff
    Staff       = { "modo_test", "moderateur", "resp_modo", "admin", "supermodo", "resp_staff", "superadmin" },
    Responsables = { "resp_modo", "admin", "supermodo", "resp_staff", "superadmin" },
    Direction   = { "supermodo", "resp_staff", "superadmin" },
    Admins      = { "admin", "supermodo", "resp_staff", "superadmin" },

    -- 1.9.0 : droits du panneau par grade (demande du 07/11), appliqués une fois par version (lp_mod_grille)
    --   pages : Joueurs = panel · Logs = logs · Remboursements = rembourser · Casiers = casier · Tickets = tickets ·
    --           Zones admin = zones_tp · Statistiques = stats · Économie = economie ·
    --           Banque d'armes = coffres · Annonce staff = annonces
    Grille = {
        Version = 3,              -- 2 : + supermodo (07/11) · 3 : Économie + Banque d'armes pour tout le staff, Zones admin au fondateur seul (06/12)
        -- « tout » = tous les accès LP Modération ; « -cle » retire un accès (ex. « -zones »)
        -- coffres = page « Banque d'armes » (lp_inventaire) · zones = créer les zones admin · zones_tp = page « Zones admin »
        Grades = {
            modo_test  = { "panel", "annonces", "logs", "rembourser", "casier", "avertir", "tickets", "service", "revive", "besoins", "metier", "tuto", "code_tel", "economie", "coffres" },
            moderateur = { "panel", "annonces", "logs", "rembourser", "casier", "avertir", "tickets", "service", "revive", "besoins", "metier", "tuto", "code_tel", "economie", "coffres" },
            resp_modo  = { "panel", "annonces", "logs", "rembourser", "casier", "avertir", "tickets", "service", "revive", "besoins", "metier", "tuto", "code_tel",
                           "stats", "economie", "coffres", "logs_staff", "valider", "casier_retirer" },
            admin      = { "tout", "-zones", "-zones_tp" },
            supermodo  = { "tout", "-zones", "-zones_tp" },
            resp_staff = { "tout", "-zones", "-zones_tp" },
            superadmin = { "tout" },  -- fondateur
        },
    },

    -- 1.9.6 (06/12) : accès réservés à des groupes précis, même si XGUI ou l'héritage ULX les donne à un autre groupe.
    -- Zones admin (la page et la création des zones) : Fondateur seul.
    Reserves = {
        lp_mod_zones    = { superadmin = true },
        lp_mod_zones_tp = { superadmin = true },
    },

    Logs = {
        DureeJours  = 30,             -- les logs plus anciens sont supprimés (sauf staff)
        GardesToujours = { staff = true },
        ParPage     = 60,
        Intervalle  = 5,              -- secondes entre deux écritures groupées en base
    },

    -- Types de logs : libellé et couleur dans le panneau
    Types = {
        connexion = { "Connexion",  { 70, 190, 110 } },
        chat      = { "Chat",       { 152, 163, 184 } },
        commande  = { "Commande",   { 152, 163, 184 } },
        mort      = { "Mort",       { 229, 72, 77 } },
        degats    = { "Dégâts",     { 224, 130, 90 } },
        argent    = { "Argent",     { 224, 162, 74 } },
        achat     = { "Achat",      { 224, 162, 74 } },
        prometheus = { "Prometheus", { 151, 113, 222 } },
        metier    = { "Métier",     { 91, 141, 239 } },
        police    = { "Police",     { 91, 141, 239 } },
        amendes   = { "Amendes",    { 219, 152, 64 } },
        props     = { "Props",      { 140, 120, 220 } },
        personnage= { "Personnage", { 70, 190, 110 } },
        -- 1.7.0 : journaux des systèmes Liberty Paris (pont LPCore.Journal → logs)
        illegal   = { "Illégal",    { 200, 90, 160 } },
        services  = { "Services",   { 236, 120, 60 } },
        vehicule  = { "Véhicules",  { 110, 170, 200 } },
        inventaire= { "Inventaire", { 140, 150, 175 } },
        telephone = { "Téléphone",  { 120, 190, 230 } },
        evenement = { "Événement",  { 198, 163, 94 } },
        staff     = { "Staff",      { 229, 72, 77 } },
    },
    OrdreTypes = { "chat", "commande", "mort", "degats", "argent", "achat", "prometheus", "metier", "police", "amendes", "illegal", "services", "vehicule",
        "inventaire", "telephone", "evenement", "props", "connexion", "personnage", "staff" },

    -- Mode service du staff
    Service = {
        Noclip = true, Invisible = true, Invincible = true,   -- activés automatiquement en entrant en service
        BloquerDegats = true,     -- un staff en service ne peut blesser personne
        JoueursParStaff = 10,     -- « staffs nécessaires » = joueurs connectés / ce nombre (arrondi en dessous)
        InfosDistance = 50000,   -- repères en service sur toute la carte
        InfosMetier = 945,       -- ~18 m : ajouter le métier si la place le permet
        InfosDetail = 315,       -- ~6 m : détails pour une seule personne, priorité à la visée
        NomsRP = { supermodo = true, resp_staff = true, superadmin = true }, -- Superadmin affiché et grades supérieurs
        CommandeChat = "!service",
        -- 1.8.0 : le service = le métier DarkRP « Staff en service » (jobs.lua). Prendre le métier met en service,
        -- le quitter fait sortir du service ; !service / bouton du menu C changent de métier. Vide ("") = ancien
        -- fonctionnement (service sans métier).
        Metier = "Staff en service",
        OutilPortee = 4000,       -- outil staff : portée de visée
    },

    -- Tickets
    Tickets = {
        Categories = { "Question", "Signaler un joueur", "Bug", "Remboursement", "Autre" },
        Delai = 60,               -- secondes minimum entre deux tickets d'un même joueur
        CartesHorsService = true, -- 1.9.3 : cartes des tickets en haut à droite même hors service staff (false = en service seulement)
        CommandeChat = "!ticket",
    },

    -- Remboursements (sans give : argent et armes de la liste du serveur)
    Remboursement = {
        -- valeur maximale (argent + prix des armes) remboursable SANS validation, par grade.
        -- Grade absent = sans limite. Au-delà : demande envoyée aux responsables (lp_mod_rembourser_valider).
        Max = { modo_test = 5000, moderateur = 15000, resp_modo = 50000 },
        MaxArmes = 5,             -- armes par remboursement
        ArgentMax = 1000000,      -- plafond absolu d'une demande
        -- Armes remboursables : toutes les armes installées (SWEP « Spawnable ») sauf les outils ci-dessous.
        -- Prix de référence : prix DarkRP (F4) s'il existe, sinon ArmesSupp[classe], sinon PrixDefaut.
        PrixDefaut = 2000,
        ArmesSupp = {},           -- ex. { ["m9k_ak47"] = 6000 } : prix de référence d'une arme
        ArmesExclues = {
            weapon_physgun = true, weapon_physcannon = true, gmod_tool = true, gmod_camera = true,
            keys = true, pocket = true, weapon_fists = true, weapon_keypadchecker = true,
            arrest_stick = true, unarrest_stick = true, stunstick = true, door_ram = true,
            weaponchecker = true, lockpick = true, keypad_cracker = true, med_kit = true, manhack_welder = true,
        },
    },

    -- Casier administratif (historique simple, aucune sanction automatique)
    Casier = {
        Types = {
            avert = { "Avertissement", { 224, 162, 74 } },
            kick  = { "Expulsion",     { 224, 130, 90 } },
            ban   = { "Bannissement",  { 229, 72, 77 } },
            unban = { "Débannissement",{ 70, 190, 110 } },
            note  = { "Note interne",  { 120, 132, 156 } },
        },
        DansFiche = 6,            -- entrées affichées dans la fiche (le reste : page « Casiers »)
        JoueurVoitStaff = true,   -- menu C « Mon casier » : afficher le nom du staff (false = anonyme)
    },

    -- Durée maximale d'un bannissement par grade (minutes). Grade absent = illimité (définitif autorisé).
    BanMax = {
        modo_test  = 20160,       -- 2 semaines
        moderateur = 151200,      -- 15 semaines
    },

    -- Durées proposées pour un bannissement (minutes, 0 = définitif)
    DureesBan = { { "1 heure", 60 }, { "1 jour", 1440 }, { "3 jours", 4320 }, { "1 semaine", 10080 }, { "2 semaines", 20160 }, { "1 mois", 43200 }, { "Définitif", 0 } },
}

---------------------------------------------------------------- fonctions communes
function LPMod.EnService(ply) return IsValid(ply) and ply:GetNW2Bool("LPMod_Service", false) end

function LPMod.PeutNomsRP(ply)
    return IsValid(ply) and LPMod.Config.Service.NomsRP[ply:GetUserGroup()] == true
        and LPMod.Peut(ply, LPMod.Acces.service)
end

function LPMod.VoitNoms(ply)
    if not LPMod.EstStaff(ply) then return false end
    if LPMod.EnService(ply) then return true end
    return ply:GetNW2Bool("LPMod_NomsRP", false) and LPMod.PeutNomsRP(ply)
end

-- 1.8.0 : métier « Staff en service » (index d'équipe ou nil s'il n'existe pas dans jobs.lua)
function LPMod.MetierStaff()
    local nom = LPMod.Config.Service.Metier
    if not nom or nom == "" or not RPExtraTeams then return nil end
    for i, j in pairs(RPExtraTeams) do if j.name == nom then return i end end
    return nil
end
function LPMod.DansMetierStaff(ply)
    local t = LPMod.MetierStaff()
    return t ~= nil and IsValid(ply) and ply:Team() == t
end

-- membre du staff (groupe listé dans Config.Staff, ou superadmin)
local estStaff = {}
for _, g in ipairs(LPMod.Config.Staff) do estStaff[g] = true end
function LPMod.EstStaff(ply)
    return IsValid(ply) and (estStaff[ply:GetUserGroup()] == true or ply:IsSuperAdmin())
end

-- durée maximale de bannissement (minutes) pour ce staff ; nil = illimité
function LPMod.BanMax(ply)
    if not IsValid(ply) then return nil end
    return LPMod.Config.BanMax[ply:GetUserGroup()]
end

function LPMod.DureeTexte(min)
    min = tonumber(min) or 0
    if min == 0 then return "définitif" end
    if min % 10080 == 0 then return (min / 10080) .. " semaine(s)" end
    if min % 1440 == 0 then return (min / 1440) .. " jour(s)" end
    if min % 60 == 0 then return (min / 60) .. " heure(s)" end
    return min .. " minute(s)"
end

-- plafond de remboursement sans validation (nil = sans limite)
function LPMod.RembMax(ply)
    if not IsValid(ply) then return nil end
    return LPMod.Config.Remboursement.Max[ply:GetUserGroup()]
end

-- armes remboursables : classe → { nom, prix } (armes vendues par DarkRP + Remboursement.ArmesSupp)
function LPMod.ArmesRemboursables()
    local R = LPMod.Config.Remboursement
    local exclues = R.ArmesExclues or {}
    local prixF4 = {}
    for _, s in ipairs(CustomShipments or {}) do
        if isstring(s.entity) and s.entity ~= "" then
            local prix = tonumber(s.pricesep) or ((tonumber(s.price) or 0) / math.max(1, tonumber(s.amount) or 10))
            if not prixF4[s.entity] or prix < prixF4[s.entity].prix then prixF4[s.entity] = { nom = s.name, prix = math.floor(prix) } end
        end
    end
    local l = {}
    local function ajouter(classe, nom)
        if not isstring(classe) or classe == "" or exclues[classe] then return end
        local f4 = prixF4[classe]
        local prix = (f4 and f4.prix) or tonumber((R.ArmesSupp or {})[classe]) or (R.PrixDefaut or 2000)
        local n = (f4 and f4.nom) or nom
        if not isstring(n) or n == "" or string.sub(n, 1, 1) == "#" then n = classe end
        l[classe] = { nom = n, prix = math.max(0, math.floor(prix)) }
    end
    for _, w in ipairs(weapons.GetList()) do
        if w.Spawnable and w.ClassName then ajouter(w.ClassName, w.PrintName) end
    end
    for classe in pairs(prixF4) do ajouter(classe, classe) end
    for classe in pairs(R.ArmesSupp or {}) do
        local w = weapons.Get(classe)
        ajouter(classe, w and w.PrintName)
    end
    return l
end

