-- oink.industries
-- lua source: addons/zeros_oilrush/lua/darkrp_modules/zrush/sh_zrush_darkrp.lua
-- KAVEN (23/09/2026) : ce module ne cree plus rien.
--
-- Il creait le(s) metier(s) « Fuel Refiner », en anglais, dans la
-- categorie « Citizens » de DarkRP (retiree a la demande du fondateur), en
-- double du metier KAVEN qui fait ce travail : Foreur de petrole.
--
-- Le metier est dans darkrpmodification (jobs.lua), ou TEAM_ZRUSH_FUELPRODUCER
-- pointe(nt) sur lui ; les objets a acheter sont dans entities.lua,
-- categorie « Pétrole ». Ce module passe AVANT jobs.lua : il ne pouvait pas
-- viser nos metiers lui-meme.

