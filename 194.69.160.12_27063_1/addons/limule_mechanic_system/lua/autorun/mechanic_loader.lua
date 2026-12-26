-- oink.industries
-- lua source: addons/limule_mechanic_system/lua/autorun/mechanic_loader.lua
-- Système de mécanique (clé du mécanicien des équipages de chars).
-- LBDH : porté de LimuleLib v2 vers la v3. L'addon est un Limule.Addon (id « lbdh_mecano », dossier
-- lua/mechanic_system/) : la lib charge elle-même shared/ puis server/ ou client/ et fait les AddCSLuaFile.
-- Plus de dépendance à la v2 : sans la v3, l'arme existe toujours (lua/weapons/) mais ne fait rien et le dit.
-- « mechanic_loader » passe après « limule3_loader » (ordre alphabétique des autorun) : la lib est déjà chargée ;
-- le filet ci-dessous couvre quand même un ordre différent.

Limule = Limule or {}
if not Limule.Addon then
    Limule.Pending = Limule.Pending or {}
    function Limule.Addon(def) Limule.Pending[#Limule.Pending + 1] = def end
    hook.Add("Initialize", "lbdh_mecano_lib_absente", function()
        if not Limule.Version then
            ErrorNoHalt("[limule_mechanic_system] LimuleLib v3 (addon limule) manquante : réparations désactivées.\n")
        end
    end)
end

Limule.Addon({
    id = "lbdh_mecano",
    name = "lbdh_mecano.nom",
    version = "3.0.0",
    requires = "3.0",
    root = "mechanic_system",
    desc = "lbdh_mecano.desc",
    author = "LBDH",
    icon = "wrench",
})

