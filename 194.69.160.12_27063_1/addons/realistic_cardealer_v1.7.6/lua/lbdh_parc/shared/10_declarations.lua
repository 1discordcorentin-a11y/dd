-- oink.industries
-- lua source: addons/realistic_cardealer_v1.7.6/lua/lbdh_parc/shared/10_declarations.lua
--[[ LBDH : déclarations du parc automobile auprès de la lib (lots 8 et 10 du plan de migration, 11/11).

     Permission : une seule (décision du 11/11 : superadmin seul), « lbdh_parc.gestion » : gérer les parcs (!parc,
     outil « Setup NPC », réglages). Elle passe par CAMI, donc SAM peut la donner à un autre rang. Lue partout par
     RCD.EstGestionnaire (realistic_cardealer/shared/sh_functions.lua).

     Réglages : les sept réglages qui ont encore un effet (ceux de l'ancienne fenêtre RCD.Settings) sont une config de
     la lib, éditable dans limule_menu (page « Parc automobile », onglet des réglages), gardée par la même permission.
     Données : la table rcd_settings du RCD reste lue et tenue à jour.
       - Valeurs par défaut des champs = les lignes de rcd_settings (lues ici, côté serveur) : au premier démarrage, la
         config de la lib reprend les réglages en place, rien n'est perdu ; sinon les valeurs d'usine du RCD.
       - Chaque changement fait dans limule_menu est recopié dans rcd_settings et chez les joueurs par RCD.SetSettings
         (server/40_reglages.lua) : le RCD, le patch lbdh_cardealer_reinit et un retour arrière lisent toujours la base. ]]

local A = Limule.GetAddon("lbdh_parc")

-- Lignes de rcd_settings, typées comme le fait RCD.InitializeSettings (serveur seulement ; client : rien)
local function Enregistres()
    local out = {}
    if not SERVER or not sql or not sql.TableExists("rcd_settings") then return out end
    local lignes = sql.Query("SELECT keyName, value FROM rcd_settings")
    for _, l in ipairs(istable(lignes) and lignes or {}) do
        local v = l.value
        if v == "true" or v == "false" then v = tobool(v)
        elseif isnumber(tonumber(v)) then v = tonumber(v) end
        if isstring(l.keyName) then out[l.keyName] = v end
    end
    return out
end
local base = Enregistres()
local D = RCD.DefaultSettings or {}

-- Valeur de départ d'un réglage : celle de la base, sinon celle d'usine (sh_advanced_config.lua), du bon type
local function Defaut(cle, type, repli)
    local v = base[cle]
    if v == nil then v = D[cle] end
    if type == "bool" then
        if isbool(v) then return v end
        return repli
    end
    return tonumber(v) or repli
end

local function Metres(v) return string.format("%d m", math.Round((tonumber(v) or 0) * 0.01905)) end
local function KmH(v) return string.format("%d km/h", math.Round(tonumber(v) or 0)) end

A.Config({
    name = "lbdh_parc.config.nom",
    perm = "lbdh_parc.gestion",
    fields = {
        { key = "enterVehicle", type = "bool", default = Defaut("enterVehicle", "bool", true),
            name = "lbdh_parc.config.enterVehicle", desc = "lbdh_parc.config.enterVehicle_aide" },
        { key = "lockVehicle", type = "bool", default = Defaut("lockVehicle", "bool", true),
            name = "lbdh_parc.config.lockVehicle", desc = "lbdh_parc.config.lockVehicle_aide" },
        { key = "cantExitModule", type = "bool", default = Defaut("cantExitModule", "bool", true),
            name = "lbdh_parc.config.cantExitModule", desc = "lbdh_parc.config.cantExitModule_aide" },
        { key = "exitKMH", type = "float", min = 0, max = 120, decimals = 0, format = KmH,
            default = math.Clamp(math.Round(Defaut("exitKMH", "number", 20)), 0, 120), name = "lbdh_parc.config.exitKMH" },
        { key = "distToReturn", type = "float", min = 1000, max = 100000, decimals = 0, format = Metres,
            default = math.Clamp(math.Round(Defaut("distToReturn", "number", 50000)), 1000, 100000), name = "lbdh_parc.config.distToReturn" },
        { key = "cantReturnVehicleDestroyed", type = "bool", default = Defaut("cantReturnVehicleDestroyed", "bool", false),
            name = "lbdh_parc.config.cantReturnVehicleDestroyed", desc = "lbdh_parc.config.cantReturnVehicleDestroyed_aide" },
        { key = "precacheModels", type = "bool", default = Defaut("precacheModels", "bool", false),
            name = "lbdh_parc.config.precacheModels", desc = "lbdh_parc.config.precacheModels_aide" },
    },
    -- Serveur : un changement fait dans limule_menu (ou par limule_config_set) part dans rcd_settings et chez les
    -- joueurs ; au chargement, la base est remise d'accord avec la config si elles diffèrent.
    onApply = function(values)
        if SERVER and RCD.LBDH_AppliquerReglages then RCD.LBDH_AppliquerReglages(values) end
    end,
})

-- Nom du parc, posé sur son PNJ (pancarte au-dessus de lui, entities/rcd_cardealer/cl_init.lua) : vu par tous
A.Vars.Define("nom_parc", { type = "str(64)", to = "all", default = "" })

-- Déclarée après la config : A.Config enregistre sa permission avec une description générique
A.Perm.Register("gestion", { min = "superadmin", desc = "lbdh_parc.perm.gestion" })

