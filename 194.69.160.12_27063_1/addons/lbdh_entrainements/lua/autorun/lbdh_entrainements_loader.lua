-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/autorun/lbdh_entrainements_loader.lua
-- Entraînements LBDH : déclaration de l'addon LimuleLib v3 (id « lbdh_entr »). Seul fichier hors de lua/lbdh_entrainements/.
-- « lbdh_... » passe avant « limule3_loader » (ordre alphabétique des autorun) : si la lib n'est pas encore là,
-- le filet met la déclaration en attente et Limule.Boot() la reprend (limule/core/sh_loader.lua, fin de Boot).
-- La lib fait elle-même les AddCSLuaFile de shared/ et client/ : aucun include ici.

Limule = Limule or {}
if not Limule.Addon then
    Limule.Pending = Limule.Pending or {}
    function Limule.Addon(def) Limule.Pending[#Limule.Pending + 1] = def end
    hook.Add("Initialize", "lbdh_entr_lib_absente", function()
        if not Limule.Version then
            ErrorNoHalt("[lbdh_entrainements] LimuleLib v3 (addon limule) manquante : entraînements désactivés.\n")
        end
    end)
end

Limule.Addon({
    id = "lbdh_entr",
    name = "lbdh_entr.nom",
    version = "1.0.0",
    requires = "3.0",
    root = "lbdh_entrainements",
    desc = "lbdh_entr.desc",
    author = "LBDH",
    icon = "target",
})

