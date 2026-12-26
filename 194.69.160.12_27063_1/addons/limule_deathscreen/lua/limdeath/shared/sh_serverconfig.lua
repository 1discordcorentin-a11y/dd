-- oink.industries
-- lua source: addons/limule_deathscreen/lua/limdeath/shared/sh_serverconfig.lua
--[[ Réglages en jeu : délai avant réapparition et durée du maintien.

     Seul appel restant à l'ancienne lib (v2), gardé par un test de présence : c'est lui qui fait la page
     « Écran de mort » des réglages du serveur. Le passer à LimuleLib v3 (A.Config) demande un chargeur Limule.Addon
     et la reprise des valeurs déjà enregistrées : à décider pour toutes les pages de réglages en même temps.

     L'addon ne dépend plus de l'ancienne lib pour se charger, et son chargeur passe avant le sien (ordre
     alphabétique des autoruns) : l'inscription est donc retentée une fois tous les autoruns passés. ]]

local C = LimDeath.Config

local function register()
    if not (LimuleLib and LimuleLib.ServerConfig and LimuleLib.ServerConfig.Register) then return false end

    LimuleLib.ServerConfig.Register({
        id = "deathscreen",
        name = "Écran de mort",
        fields = {
            { key = "RespawnTime", name = "Délai avant réapparition (s)", type = "int",
              default = C.RespawnTime, min = 0, max = 120 },
            { key = "HoldTime", name = "Durée du maintien (s)", type = "float",
              default = C.HoldTime, min = 0.2, max = 5, decimals = 1,
              help = "Temps pendant lequel il faut garder la touche de saut enfoncée." },
        },

        onApply = function(cfg)
            C.RespawnTime = cfg.RespawnTime
            C.HoldTime    = cfg.HoldTime
        end,
    })

    return true
end

if not register() then
    -- Jamais `register` branché directement : il renvoie une valeur, et hook.Call s'arrête au premier abonné
    -- qui renvoie autre chose que nil (piège connu du dépôt).
    hook.Add("Initialize", "LimDeath_ServerConfig", function()
        register()
    end)
end

