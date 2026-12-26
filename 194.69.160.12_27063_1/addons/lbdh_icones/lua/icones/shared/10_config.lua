-- oink.industries
-- lua source: addons/lbdh_icones/lua/icones/shared/10_config.lua
-- Config (superadmin) : limule_menu > Icônes > Configuration.
Icones = Icones or {}
local A = Limule.GetAddon("icones")

A.Config({
    name = "icones.cfg.title",
    fields = {
        { key = "Modeles", type = "map", default = {}, client = true, maxItems = 300,
          name = "icones.cfg.modeles", desc = "icones.cfg.modeles_desc" },
        { key = "Ignorer", type = "strlist", default = {}, client = true, maxItems = 300, itemMax = 64,
          name = "icones.cfg.ignorer", desc = "icones.cfg.ignorer_desc" },
        { key = "Apprendre", type = "bool", default = true,
          name = "icones.cfg.apprendre", desc = "icones.cfg.apprendre_desc" },
    },
})

-- Serveur -> joueur : modèles relevés sur la carte (server/10_apprendre.lua), par paquets de 100.
A.Net.Message("modeles", {
    dir = "toClient",
    schema = { list = { "list", { c = "str(64)", m = "str(200)" }, 100 } },
    receive = function(data)
        if Icones.Learn then Icones.Learn(data.list) end
    end,
})

