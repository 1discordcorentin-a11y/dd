-- oink.industries
-- lua source: addons/lbdh_config/lua/autorun/lbdh_config.lua
--[[ LBDH — réglages serveur (tuning) lus par les bases tierces patchées
     (Gredwitch, Simfphys, TFA). Ces valeurs vivaient dans le sh_config de la
     LimuleLib v1 ; la v2 étant générique, on les re-fournit ici via LimuleLib.Config.

     Éditable en jeu via LimuleLib.ServerConfig (menu → "Réglages LBDH"), persisté
     + synchronisé ; onApply mute LimuleLib.Config en place. Des défauts statiques
     sont posés tout de suite en filet (si ServerConfig pas dispo / avant 1er apply).

     NB : LimuleLib.Config.ArtilleryRanges est fourni par limule_ww2_artillery_computer. ]]

LimuleLib = LimuleLib or {}
LimuleLib.Config = LimuleLib.Config or {}

local DEFAULTS = {
    RadioEnabled                        = true,
    SimfphysInitialFuelPercent          = 50,
    SimfphysFuelConsumptionMultiplier   = 1,
    TFAUseGredwitchExplosions           = true,
    TFAGredwitchRocketDirectDamage      = 3500,
    TFAGredwitchExplosionMultiplier     = 1.1,
    TFAGredwitchRocketBlastDamage       = 150,
    TFAGredwitchRocketBlastRadius       = 150,
    TFAServerNPCTick                    = false,
    ARC9RecoilPct                       = 80,
    -- 29/11 (audit perf) : ramasse-miettes Lua du serveur. Les journaux lbdh_freeze montrent 24 à 30 gels par jour
    -- de 160 à 340 ms où « le GC a libéré 30 à 86 Mo pendant la frame » : le cycle laisse grossir la mémoire jusqu'au
    -- double (pause 200), puis rattrape son retard d'un coup. Pause plus courte et pas plus gros : cycles plus
    -- fréquents et plus petits. 200 / 200 = réglages d'origine de LuaJIT.
    GCPause                             = 150,
    GCStepMul                           = 300,
}

-- Applique les réglages du ramasse-miettes (serveur seulement : chaque client garde ceux de son jeu).
local function applyGC(pause, stepmul)
    if not SERVER then return end
    pause, stepmul = tonumber(pause), tonumber(stepmul)
    if pause then collectgarbage("setpause", math.Clamp(math.floor(pause), 100, 400)) end
    if stepmul then collectgarbage("setstepmul", math.Clamp(math.floor(stepmul), 100, 1000)) end
end

-- Filet : valeurs disponibles immédiatement (n'écrase pas si déjà défini).
for k, v in pairs(DEFAULTS) do
    if LimuleLib.Config[k] == nil then LimuleLib.Config[k] = v end
end
applyGC(LimuleLib.Config.GCPause, LimuleLib.Config.GCStepMul)

-- Détection des bases tierces (masque les réglages d'un addon absent du serveur).
local function hasGredwitch() return istable(gred) end
local function hasSimfphys() return istable(simfphys) end
local function hasTFA() return istable(TFA) end
local function hasTFAGredwitch() return hasTFA() and hasGredwitch() end
local function hasARC9() return istable(ARC9) end

-- Version éditable en jeu (persistée + synchro) si la lib expose ServerConfig.
local function register()
    if not (LimuleLib.ServerConfig and LimuleLib.ServerConfig.Register) then return false end

    LimuleLib.ServerConfig.Register({
        id = "lbdh",
        name = "Réglages LBDH",
        -- Regroupe cette config et "Limites de props" (limule_propslimit) sous un
        -- seul onglet "Réglages LBDH" dans limule_menu (deux boutons Configurer).
        group = "reglages_lbdh",
        groupName = "Réglages LBDH",
        order = 1,
        fields = {
            { key = "RadioEnabled", name = "Radio activée", type = "bool", default = DEFAULTS.RadioEnabled, header = "Radio", requires = hasGredwitch,
              help = "Active le système radio Gredwitch (menu radio + radios sur véhicules/emplacements).",
              reboot = "Politique appliquée aux véhicules qui apparaissent ensuite ; les véhicules déjà là gardent leur état." },

            { key = "SimfphysInitialFuelPercent", name = "Carburant initial (%)", type = "int", header = "Véhicules (Simfphys)", requires = hasSimfphys,
              default = DEFAULTS.SimfphysInitialFuelPercent, min = 0, max = 100,
              help = "Niveau de carburant des véhicules au spawn, en % du réservoir.",
              reboot = "S'applique aux véhicules qui spawnent après le changement, pas à ceux déjà en jeu." },
            { key = "SimfphysFuelConsumptionMultiplier", name = "Multiplicateur conso carburant", type = "float", requires = hasSimfphys,
              default = DEFAULTS.SimfphysFuelConsumptionMultiplier, min = 0, max = 10, decimals = 2,
              help = "Multiplie la vitesse de consommation (1 = normal, 2 = deux fois plus rapide)." },

            { key = "TFAUseGredwitchExplosions", name = "Explosions Gredwitch (TFA)", type = "bool", default = DEFAULTS.TFAUseGredwitchExplosions, header = "Explosifs (TFA / Gredwitch)", requires = hasTFAGredwitch,
              help = "Utilise les explosions Gredwitch pour les munitions explosives TFA (roquettes, dynamite, satchels, mines…) au lieu des explosions vanilla." },
            { key = "TFAGredwitchRocketDirectDamage", name = "Dégâts directs roquette", type = "int", requires = hasTFAGredwitch,
              default = DEFAULTS.TFAGredwitchRocketDirectDamage, min = 0, max = 10000,
              help = "Dégâts d'un impact direct de munition explosive TFA sur une cible." },
            { key = "TFAGredwitchExplosionMultiplier", name = "Multiplicateur explosion", type = "float", requires = hasTFAGredwitch,
              default = DEFAULTS.TFAGredwitchExplosionMultiplier, min = 0, max = 5, decimals = 2,
              help = "Multiplicateur global appliqué aux dégâts d'explosion." },
            { key = "TFAGredwitchRocketBlastDamage", name = "Dégâts de souffle", type = "int", requires = hasTFAGredwitch,
              default = DEFAULTS.TFAGredwitchRocketBlastDamage, min = 0, max = 5000,
              help = "Dégâts de la zone de souffle autour du point d'impact." },
            { key = "TFAGredwitchRocketBlastRadius", name = "Rayon de souffle", type = "int", requires = hasTFAGredwitch,
              default = DEFAULTS.TFAGredwitchRocketBlastRadius, min = 0, max = 2000,
              help = "Rayon de la zone de souffle, en unités source." },

            { key = "TFAServerNPCTick", name = "NPC tick serveur", type = "bool", default = DEFAULTS.TFAServerNPCTick, requires = hasTFA,
              help = "Fait tourner la logique d'arme TFA pour les NPC (hook Think). Coûteux ; à activer seulement si des NPC utilisent des armes TFA.",
              reboot = true },

            { key = "ARC9RecoilPct", name = "Recul des armes (%)", type = "int", header = "Armes (ARC9)", requires = hasARC9,
              default = DEFAULTS.ARC9RecoilPct, min = 10, max = 300,
              help = "Multiplie le recul de TOUTES les armes ARC9 : 100 = valeur d'origine de chaque arme, 80 = un cinquième de recul en moins. "
                  .. "Écrit le ConVar serveur arc9_mod_recoil (répliqué aux clients), que la base ARC9 applique sur la statistique Recoil. "
                  .. "Ce réglage prime sur le curseur « recul » du menu ARC9 en jeu : il est réappliqué à chaque démarrage." },

            { key = "GCPause", name = "Ramasse-miettes : pause (%)", type = "int", header = "Performances (serveur)",
              default = DEFAULTS.GCPause, min = 100, max = 400,
              help = "Le ramasse-miettes Lua repart quand la mémoire atteint ce pourcentage de celle du cycle précédent. "
                  .. "Plus bas = cycles plus fréquents et plus courts (moins de gros gels), un peu plus de calcul. 200 = réglage d'origine." },
            { key = "GCStepMul", name = "Ramasse-miettes : vitesse (%)", type = "int",
              default = DEFAULTS.GCStepMul, min = 100, max = 1000,
              help = "Travail du ramasse-miettes à chaque pas. Plus haut = il suit mieux les allocations et rattrape moins de retard d'un coup. "
                  .. "200 = réglage d'origine. Effet à lire dans les journaux lbdh_freeze (lignes « le GC a libéré »)." },
        },
        onApply = function(cfg)
            -- MUTE LimuleLib.Config en place (les bases patchées gardent la référence).
            for k in pairs(DEFAULTS) do
                if cfg[k] ~= nil then LimuleLib.Config[k] = cfg[k] end
            end

            -- arc9_mod_recoil est FCVAR_REPLICATED : seul le serveur l'écrit,
            -- les clients le reçoivent. Un SetFloat côté client serait refusé,
            -- et onApply tourne dans les DEUX réalms (cf. sh_serverconfig.lua).
            if SERVER then
                local cv = GetConVar("arc9_mod_recoil")
                local pct = tonumber(cfg.ARC9RecoilPct)
                if cv and pct then cv:SetFloat(pct / 100) end
            end

            applyGC(cfg.GCPause, cfg.GCStepMul)
        end,
    })
    return true
end

if not register() then
    -- Ne JAMAIS brancher `register` directement : il renvoie true, or hook.Call
    -- s'arrete au premier hook qui renvoie non-nil et prive TOUS les suivants
    -- (ordre pairs(), donc au petit bonheur). C'est ce qui a coupe la chaine
    -- "Initialize" en prod : plus de PNJ ni de reglages cardealer (le RCD
    -- s'initialise dans un hook Initialize) et munitions de mines jamais
    -- enregistrees. On avale le retour.
    hook.Add("Initialize", "lbdh_config_register", function()
        register()
    end)
end

-- register() peut s'exécuter pendant les autorun, avant que sh_0_convar.lua
-- d'ARC9 n'ait créé arc9_mod_recoil : GetConVar renverrait nil et le réglage
-- serait perdu jusqu'au prochain enregistrement dans le menu. On repasse une
-- fois tout chargé (idempotent : SetFloat sur la même valeur ne coûte rien).
if SERVER then
    hook.Add("InitPostEntity", "lbdh_config_arc9_recoil", function()
        local cv = GetConVar("arc9_mod_recoil")
        local pct = tonumber(LimuleLib.Config.ARC9RecoilPct)
        if cv and pct then cv:SetFloat(pct / 100) end
    end)
end

