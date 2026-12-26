-- oink.industries
-- lua source: addons/lbdh_langue/lua/lbdh_langue/cl_exclusions.lua
--[[ LBDH Langue — noms propres jamais traduits.

     Les points de capture et les secteurs portent le même nom pour tout le
     monde (c'est le nom du lieu sur la carte, celui qu'on se crie à la radio) :
     dès que le serveur envoie la liste des zones (lbdh_capture), leurs noms
     entrent dans la liste d'exclusions du moteur. ]]

local M = LBDH_Langue

local function ExclureCapture()
    local C = LBDH_Capture
    if not C then return end
    for _, z in pairs(C.Zones or {}) do
        M.Exclure(z.nom)
    end
    local cfg = C.ConfigMap
    for _, s in ipairs(cfg and cfg.secteurs or {}) do
        M.Exclure(s.nom)
    end
end
M.ExclureCapture = ExclureCapture

hook.Add("InitPostEntity", "LBDH_Langue.Exclusions", function()
    timer.Simple(1, function()
        local C = LBDH_Capture
        if C and C.Ecouter and C.EVT then
            C.Ecouter("LBDH_Langue", function(evt)
                if evt and evt.type == C.EVT.SNAPSHOT then ExclureCapture() end
            end)
        end
        ExclureCapture()
    end)
end)

