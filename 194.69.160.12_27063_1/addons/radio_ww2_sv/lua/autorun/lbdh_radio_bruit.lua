-- oink.industries
-- lua source: addons/radio_ww2_sv/lua/autorun/lbdh_radio_bruit.lua
--[[----------------------------------------------------------------------------
    LBDH : clic et grésillement quand on parle à la radio.

    Marche avec les trois radios : portative (cet addon), poste fixe
    (radio_ww2_fixe_linked) et radio des véhicules (gred_radio_menu).
    Serveur : sv_bruit.lua sait qui entend qui par la radio ;
              sv_tfar.lua filtre la voix si le module gmsv_lbdh_radio est posé.
    Client  : cl_bruit.lua joue les sons.
------------------------------------------------------------------------------]]

LBDH_RadioBruit = LBDH_RadioBruit or {}

if SERVER then
    AddCSLuaFile("lbdh_radio_bruit/cl_bruit.lua")
    include("lbdh_radio_bruit/sv_bruit.lua")
    include("lbdh_radio_bruit/sv_tfar.lua")
else
    include("lbdh_radio_bruit/cl_bruit.lua")
end

