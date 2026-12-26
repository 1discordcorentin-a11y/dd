-- oink.industries
-- lua source: addons/limule_kits/lua/autorun/limkits_loader.lua
--[[ limule_kits (armurerie LBDH) : déclaration de l'addon LimuleLib v3 (id « limkits »). Seul fichier hors de
     lua/limkits/ et lua/entities/.
     Passé sur LimuleLib v3 le 11/11 : les réglages des kits et de la vitesse sont dans le menu de la lib
     (limule_menu > Armurerie > Configuration, A.Config dans limkits/shared/sh_serverconfig.lua) au lieu de la page
     « Réglages LBDH » de l'ancienne lib. La lib charge elle-même lua/limkits/shared puis server ou client (fichiers
     triés par nom) et fait les AddCSLuaFile : aucun include ici. Plus aucune dépendance à LimuleLib v2.
     « limkits_loader » passe avant « limule3_loader » (ordre alphabétique des autorun) : si la lib n'est pas encore
     là, le filet met la déclaration en attente et Limule.Boot() la reprend (limule/core/sh_loader.lua, fin de Boot).
     Le global LimKits (lu par ww2_squads, limule_mechanic_system, mojito_f4) est posé ici, avant tout. ]]

LimKits = LimKits or {}
LimKits.Config = LimKits.Config or {}

Limule = Limule or {}
if not Limule.Addon then
    Limule.Pending = Limule.Pending or {}
    function Limule.Addon(def) Limule.Pending[#Limule.Pending + 1] = def end
    hook.Add("Initialize", "limkits_lib_absente", function()
        if not Limule.Version then
            ErrorNoHalt("[limule_kits] LimuleLib v3 (addon limule) manquante : armurerie désactivée.\n")
        end
    end)
end

Limule.Addon({
    id = "limkits",
    name = "limkits.nom",
    version = "2.0.0",
    requires = "3.0.2", -- UI.RoundRect et UI.MaskBegin (menu)
    root = "limkits",
    desc = "limkits.desc",
    author = "LBDH",
    icon = "backpack",
})

