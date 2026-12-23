-- oink.industries
-- lua source: addons/zeros_fruitslicer/lua/darkrp_modules/zfs/sh_zfs_darkrp.lua
-- KAVEN (23/09/2026) : ce module ne cree plus rien.
--
-- Il creait le(s) metier(s) « Fruit Slicer », en anglais, dans la
-- categorie « Citizens » de DarkRP (retiree a la demande du fondateur), en
-- double du metier KAVEN qui fait ce travail : Vendeur de smoothies.
--
-- Le metier est dans darkrpmodification (jobs.lua), ou TEAM_ZFRUITSLICER
-- pointe(nt) sur lui ; les objets a acheter sont dans entities.lua,
-- categorie « Smoothies ». Ce module passe AVANT jobs.lua : il ne pouvait pas
-- viser nos metiers lui-meme.

