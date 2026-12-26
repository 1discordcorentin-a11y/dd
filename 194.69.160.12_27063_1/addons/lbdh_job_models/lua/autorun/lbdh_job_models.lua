-- oink.industries
-- lua source: addons/lbdh_job_models/lua/autorun/lbdh_job_models.lua
--[[---------------------------------------------------------------------------
    LBDH — Playermodels des jobs · chargeur
    ---------------------------------------------------------------------------
    Rend les playermodels de chaque job éditables in-game au lieu d'exiger un
    passage par jobs.lua + redémarrage.

    Deux entrées :
      · limule_menu_v2 (ou limule_menu -> Réglages v2) -> Addons -> Playermodels -> CONFIGURER   (éditeur générique
        LimuleLib, à côté des Kits, des Réglages LBDH et du Courrier)
      · lbdh_jobmodels  /  !pmjobs                            (sélecteur visuel
        avec aperçu 3D de chaque tenue)

    Les deux écrivent dans la MÊME config serveur (LimuleLib.ServerConfig
    « jobmodels »), persistée dans data/limulelib/config/jobmodels.json.

    Les défauts sont un instantané de jobs.lua pris au démarrage : tant que
    personne n'a rien édité, le serveur se comporte exactement comme avant.

    ── Ordre de chargement ──────────────────────────────────────────────────
    GMod exécute lua/autorun/*.lua par ordre alphabétique de NOM DE FICHIER,
    tous addons confondus. « lbdh_job_models.lua » passe donc avant
    « limulelib_loader.lua » : au moment où ce fichier s'exécute, LimuleLib
    n'existe pas encore. On attend son signal de disponibilité avant d'INCLURE
    quoi que ce soit, comme le fait limkits_loader.lua.

    AddCSLuaFile, lui, N'ATTEND PAS : il n'a pas besoin de LimuleLib et doit
    tourner au chargement du fichier. C'est lui qui inscrit sh_catalog/sh_config/
    cl_picker dans la liste envoyée aux clients (GMod n'auto-envoie que
    lua/autorun/, pas lua/lbdh_job_models/). Différé dans le hook, un client qui
    se connecte échouait à les inclure — « File not found or is empty ».
-----------------------------------------------------------------------------]]

LBDH = LBDH or {}
LBDH.JobModels = LBDH.JobModels or {}

-- Inscription des fichiers client, au chargement (jamais dans un hook différé).
if SERVER then
    AddCSLuaFile("lbdh_job_models/sh_catalog.lua")
    AddCSLuaFile("lbdh_job_models/sh_config.lua")
    AddCSLuaFile("lbdh_job_models/cl_picker.lua")
end

-- Mains de vue assorties au playermodel : serveur seul, sans LimuleLib (le modèle des mains est réseau).
if SERVER then include("lbdh_job_models/sv_mains.lua") end

-- Les include(), eux, dépendent de LimuleLib : différés jusqu'à sa disponibilité.
local loaded = false

local function LoadJobModels()
    if loaded or not (LimuleLib and LimuleLib.Loaded) then return end
    loaded = true

    if SERVER then
        include("lbdh_job_models/sh_catalog.lua")
        include("lbdh_job_models/sh_config.lua")
        include("lbdh_job_models/sv_open.lua")
    else
        include("lbdh_job_models/sh_catalog.lua")
        include("lbdh_job_models/sh_config.lua")
        include("lbdh_job_models/cl_picker.lua")
    end
end

if LimuleLib and LimuleLib.Loaded then
    LoadJobModels()
else
    hook.Add("LimuleLib.Ready", "LBDH.JobModels.Load", LoadJobModels)

    -- Filets indépendants de LimuleLib.Ready. Un autre abonné de ce hook qui
    -- retourne une valeur (ou plante) arrête hook.Call, et les abonnés suivants
    -- ne sont JAMAIS appelés — l'ordre de parcours diffère entre serveur et
    -- client. C'est ce qui a privé le serveur de cet addon à partir du
    -- 07/09 (écran de mort, `return true`) : menu visible côté client, mais
    -- serveur qui n'avait ni la config ni les messages net.
    hook.Add("InitPostEntity", "LBDH.JobModels.Load", LoadJobModels)
    timer.Simple(0, LoadJobModels)
end

