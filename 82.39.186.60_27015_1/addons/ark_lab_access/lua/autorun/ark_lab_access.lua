-- oink.industries
-- lua source: addons/ark_lab_access/lua/autorun/ark_lab_access.lua
ARK_LAB_ACCESS = ARK_LAB_ACCESS or {}
local A = ARK_LAB_ACCESS
A.DoorClasses = {func_door = true, func_door_rotating = true, prop_door_rotating = true}
A.Cards = {ark_carte_labo_1 = 1, ark_carte_labo_2 = 2, ark_carte_labo_3 = 3}
A.CardsByHospital = {
    konoha = A.Cards,
    kiri = {ark_carte_labo_kiri_1 = 1, ark_carte_labo_kiri_2 = 2, ark_carte_labo_kiri_3 = 3},
}
A.HospitalNames = {konoha = "Konoha", kiri = "Kiri"}
A.Distance = 160
if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("ark_lab_access/cl_access.lua")
    include("ark_lab_access/sv_access.lua")
else
    include("ark_lab_access/cl_access.lua")
end

