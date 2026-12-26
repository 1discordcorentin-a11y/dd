-- oink.industries
-- lua source: addons/lbdh_workshop_npc/lua/autorun/lbdh_workshop_npc_loader.lua
--[[ PNJ d'accueil LBDH (Collection Workshop, Discord, Règlement, Spécialités) : déclaration de l'addon LimuleLib v3
     (id « lbdh_workshop_npc »). Seul fichier hors de lua/lbdh_workshop_npc/ et de lua/entities/.

     La lib charge lua/lbdh_workshop_npc/shared/, puis server/ ou client/ (tri par nom) et fait elle-même les
     AddCSLuaFile : aucun include ici. « lbdh_... » passe avant le chargeur de la lib dans l'ordre des autorun : le
     filet met la déclaration en attente, Limule.Boot() la reprend (limule/core/sh_loader.lua, fin de Boot).
     requires 3.0.2 : UI.RoundRect.

     Sans LimuleLib v3, rien de lua/lbdh_workshop_npc/ n'est chargé : les PNJ restent posés et répondent par un
     message dans le chat (lua/entities/lbdh_pnj_base). ]]

Limule = Limule or {}
if not Limule.Addon then
    Limule.Pending = Limule.Pending or {}
    function Limule.Addon(def) Limule.Pending[#Limule.Pending + 1] = def end
    hook.Add("Initialize", "lbdh_workshop_npc_lib_absente", function()
        if not Limule.Version then
            ErrorNoHalt("[lbdh_workshop_npc] LimuleLib v3 (addon limule) manquante : étiquettes et liens des PNJ d'accueil désactivés.\n")
        end
    end)
end

Limule.Addon({
    id = "lbdh_workshop_npc",
    name = "lbdh_workshop_npc.nom",
    version = "2.0.0",
    requires = "3.0.2",
    desc = "lbdh_workshop_npc.desc",
    author = "LBDH",
    icon = "signpost",
})

