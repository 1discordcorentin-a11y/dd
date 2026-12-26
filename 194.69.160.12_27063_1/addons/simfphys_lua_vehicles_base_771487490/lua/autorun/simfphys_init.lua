-- oink.industries
-- lua source: addons/simfphys_lua_vehicles_base_771487490/lua/autorun/simfphys_init.lua
simfphys = istable( simfphys ) and simfphys or {}

AddCSLuaFile("simfphys/init.lua")
include("simfphys/init.lua")

if CLIENT then return end

-- LBDH : le contenu client de l'item 771487490 (sons, modeles, materiaux) est
-- verse dans Content TFA LBDH (3745630116) depuis le 2026-09-11, pour ne plus
-- faire telecharger un item hors collection a chaque connexion. Voir
-- tfa_at_call_of_duty_ww2_compressed_3401426465/lua/autorun/server/lbdh_tfa_resources.lua.

