-- oink.industries
-- lua source: addons/lbdh_perf_patch/lua/autorun/client/lbdh_parachute_console.lua
--[[ ============================================================================
    LBDH — Parachute Z (Workshop 105699464), bruit dans la console [CLIENT]

    CE QU'ON VOYAIT :

        [Parachute-Z] Trying to remove server entity v92_zchute_abandon#2017 on client!
          1. SafeRemoveEntity - lua/includes/util.lua:332
           2. fn - lua/entities/v92_zchute_abandon.lua:26
            3. unknown - addons/lbdh_config/lua/lbdh_freeze/sh_core.lua:474

    POURQUOI : lua/entities/v92_zchute_abandon.lua est un fichier PARTAGÉ. Son
    Initialize se termine par

        timer.Simple(10, function() SafeRemoveEntity(self) end)

    et tourne donc aussi chez le joueur. Dix secondes après chaque parachute
    abandonné, le client essaie de retirer une entité qui appartient au serveur :
    le moteur refuse — à raison — et crie dans la console. Le retrait réel est
    déjà fait par le même timer côté serveur, qui le propage.

    La troisième ligne de la pile est l'enregistreur de gels (lbdh_freeze) : il
    emballe les fonctions de timer pour les chronométrer, il est donc l'appelant
    visible. Il n'est pour rien dans le message.

    CORRECTIF : chez le CLIENT seulement, on rejoue l'Initialize d'origine avec
    timer.Simple neutralisé le temps de l'appel. Modèle, type de déplacement,
    collisions, skin et son de largage sont posés exactement comme avant ; seul
    le timer de retrait reste au serveur, à qui il a toujours appartenu.

    Un addon Workshop ne s'édite pas en place : on remplace la méthode dans la
    table enregistrée, dès qu'elle existe.
============================================================================ ]]

local CLASSE = "v92_zchute_abandon"

local function patcher()
    local stored = scripted_ents.GetStored(CLASSE)
    local ENT = stored and stored.t

    -- l'addon n'est pas (encore) là : on réessaiera
    if not istable(ENT) then return false end
    if ENT.LBDH_SansTimerClient then return true end

    local original = ENT.Initialize

    if not isfunction(original) then return true end

    ENT.LBDH_SansTimerClient = true

    ENT.Initialize = function(self)
        local simple = timer.Simple
        timer.Simple = function() end

        local ok, err = pcall(original, self)

        -- rendu dans tous les cas : une erreur de l'addon ne doit pas laisser
        -- timer.Simple muet pour tout le reste du jeu
        timer.Simple = simple

        if not ok then
            ErrorNoHalt("[LBDH] parachute abandonné : " .. tostring(err) .. "\n")
        end
    end

    return true
end

if not patcher() then
    timer.Simple(0, function() patcher() end)
    -- jamais patcher branché tel quel : son « true » couperait hook.Call
    hook.Add("InitPostEntity", "LBDH.Parachute.Console", function() patcher() end)
end

