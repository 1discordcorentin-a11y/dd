-- oink.industries
-- lua source: addons/ark_bukijutsu/lua/autorun/sh_ark_bukijutsu_s.lua
-- BUKIJUTSU RANG S de TenTen : enregistrement, convars.
AddCSLuaFile()
ARK_BUKIJUTSU = ARK_BUKIJUTSU or {}
local B = ARK_BUKIJUTSU
B.SORTS = B.SORTS or {}
B.ANIMS = B.ANIMS or {}
B.RANGS = B.RANGS or {}
B.RANGS.s = "S"

B.CVAR_S = CreateConVar("ark_bukijutsu_s", "0", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED, FCVAR_NOTIFY), "Bukijutsu rang S (pluie de kunai sortie du rouleau) : 1 = actif, 0 = refuse")
B.CVAR_S_DEG = CreateConVar("ark_bukijutsu_s_degats", "8", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED), "Bukijutsu rang S : degats par kunai de la pluie (a moins de 100 u)")
B.CVAR_S_DEGMAX = CreateConVar("ark_bukijutsu_s_degats_max", "130", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED), "Bukijutsu rang S : degats au plus par cible et par lancer")
B.CVAR_S_REAC = CreateConVar("ark_bukijutsu_s_reaction", "1", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED), "Bukijutsu rang S : anim de la victime touchee (1) ou non (0)")

if SERVER then util.AddNetworkString("ArkBukijutsu_S_Zone") end
AddCSLuaFile("ark_bukijutsu/sorts/s.lua")
include("ark_bukijutsu/sorts/s.lua")

