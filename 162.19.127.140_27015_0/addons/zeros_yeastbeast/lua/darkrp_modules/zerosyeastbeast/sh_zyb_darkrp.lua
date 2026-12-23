-- oink.industries
-- lua source: addons/zeros_yeastbeast/lua/darkrp_modules/zerosyeastbeast/sh_zyb_darkrp.lua
-- KAVEN (23/09/2026) : ce module ne cree plus rien.
--
-- Il creait le(s) metier(s) « Moonshine Distiller » et « Master Moonshine Distiller », en anglais, dans la
-- categorie « Citizens » de DarkRP (retiree a la demande du fondateur), en
-- double du metier KAVEN qui fait ce travail : Fabricant d'alcool.
--
-- Le metier est dans darkrpmodification (jobs.lua), ou TEAM_ZYB_DISTILLER et TEAM_ZYB_MASTER_DISTILLER
-- pointe(nt) sur lui ; les objets a acheter sont dans entities.lua,
-- categorie « Distillerie ». Ce module passe AVANT jobs.lua : il ne pouvait pas
-- viser nos metiers lui-meme.

