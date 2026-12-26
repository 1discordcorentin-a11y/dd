-- oink.industries
-- lua source: addons/lbdh_f4/lua/autorun/lbdh_f4_v4.lua
--[[ Menu F4 de La Bataille des Haies, sur LimuleLib v3 : la lib charge lua/lbdh_f4/{shared,server,client}.
     Remix de mojito_f4 (.Mojito / Oversea, voir LICENCE), réservé au serveur LBDH.

     Sans LimuleLib v3, ou avec une version plus ancienne que la 3.0.3, rien ne démarre : le menu F4 de DarkRP reste
     en place et la console dit pourquoi. Personne ne reste bloqué sans pouvoir changer de poste.

     Écrit pour la 3.0.4. Le serveur LBDH a la 3.0.3 (qui apporte la scène 3D du personnage) : les composants que
     seule la 3.0.4 fournit sont dans client/45_lib304.lua, et s'effacent d'eux-mêmes quand la lib les a. ]]--

-- L'ancien menu (fichiers à plat dans lua/lbdh_f4/, sur LimuleLib v2) est encore installé : deux menus se battraient
-- pour la touche F4 et les changements de poste partiraient en double. Le nouveau s'efface, l'ancien continue.
if file.Exists("lbdh_f4/sh_core.lua", "LUA") then
    MsgC(Color(235, 120, 90), "[LBDH F4] L'ancien menu est encore installé (lua/lbdh_f4/sh_core.lua) : "
        .. "le nouveau ne démarre pas. Range l'ancien dossier dans BACKUP ADDONS puis redémarre.\n")
    return
end

-- Filet si Limule n'est pas encore chargée : l'addon attend la lib.
Limule = Limule or {}
if not Limule.Addon then
    Limule.Pending = Limule.Pending or {}
    function Limule.Addon(def) Limule.Pending[#Limule.Pending + 1] = def end
    hook.Add("Initialize", "LBDH.F4.Missing", function()
        if not Limule.Version then
            MsgC(Color(235, 120, 90), "[LBDH F4] LimuleLib v3 est absente : menu F4 non démarré, celui de DarkRP reste actif.\n")
        end
    end)
end

Limule.Addon({
    id = "lbdh_f4",
    name = "Menu F4 LBDH",
    version = "4.0.0",
    requires = "3.0.3",
    desc = "Choix du camp, du régiment et du poste, entités et onglets Civil, Staff, Événement.",
    author = "Limule, d'après .Mojito",
    icon = "flag",
})

