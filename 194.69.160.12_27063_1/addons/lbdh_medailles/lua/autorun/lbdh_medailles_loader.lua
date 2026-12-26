-- oink.industries
-- lua source: addons/lbdh_medailles/lua/autorun/lbdh_medailles_loader.lua
--[[
    LBDH - Medailles : chargeur
    Attribue des medailles (PNG) a cote du pseudo dans le chat (echat) et le tab.
]]

-- Catalogue partage (toujours en premier)
include("lbdh_medailles/sh_catalog.lua")

if SERVER then
    AddCSLuaFile("lbdh_medailles/sh_catalog.lua")
    AddCSLuaFile("lbdh_medailles/cl_medailles.lua")
    AddCSLuaFile("lbdh_medailles/cl_medailles_menu.lua")
    AddCSLuaFile("lbdh_medailles/cl_medailles_form.lua")
    AddCSLuaFile("lbdh_medailles/cl_mamedaille.lua")

    -- Envoi des PNG du catalogue aux clients (FastDL / content pack).
    -- Si un PNG n'est pas encore servi par le FastDL, l'icone tombe sur "error"
    -- cote client sans casser le reste (meme logique que money.png du scoreboard).
    for _, m in ipairs(LBDH_Medailles.Catalog) do
        resource.AddFile("materials/" .. LBDH_Medailles.MatPath(m))
    end

    include("lbdh_medailles/sv_medailles.lua")
    include("lbdh_medailles/sv_demandes.lua")
else
    include("lbdh_medailles/cl_medailles.lua")
    include("lbdh_medailles/cl_medailles_menu.lua")
    include("lbdh_medailles/cl_medailles_form.lua")
    include("lbdh_medailles/cl_mamedaille.lua")
end

