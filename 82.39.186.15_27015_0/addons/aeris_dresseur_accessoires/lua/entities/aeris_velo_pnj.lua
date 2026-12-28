-- oink.industries
-- lua source: addons/aeris_dresseur_accessoires/lua/entities/aeris_velo_pnj.lua
-- Vélo des PNJ (Pokémon Épée) : même conduite que le Motismart, mais il ne flotte pas (il coule et roule au pas
-- sur le fond). Roues, pédalier et guidon : os ajoutés par velo_smd.py (option « roues »).
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "aeris_velo"
ENT.PrintName = "Vélo (PNJ)"
ENT.Category = "Aeris"
ENT.Spawnable = true
ENT.Model = "models/aeris/velo/velo_pnj.mdl"
ENT.CanFloat = false

