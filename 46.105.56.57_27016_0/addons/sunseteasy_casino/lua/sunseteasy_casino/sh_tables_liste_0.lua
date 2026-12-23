-- oink.industries
-- lua source: addons/sunseteasy_casino/lua/sunseteasy_casino/sh_tables_liste.lua
-- Tables jouables : places. Fichier écrit par _outils/casino/jeux_tables.py, ne pas le changer à la main.
AddCSLuaFile()
local V = SunsetCasinoBati
-- x, y, z, direction (0 = les joueurs sont vers +y)
V.TablesBJ = {
    { -1622, 1335, 876, -90 },
    { -938, 1335, 876, 90 },
    { -1622, 1505, 876, -90 },
    { -938, 1505, 876, 90 },
    { -1622, 1675, 876, -90 },
    { -938, 1675, 876, 90 },
}
-- les cinq places, dans l'ordre où la banque sert : angle du cercle de mise, tabouret (repère de la table)
V.PlacesBJ = { { -62, -47.75, 6.29 }, { -31, -28.8, 29.7 }, { 0, 0, 38.5 }, { 31, 28.8, 29.7 }, { 62, 47.75, 6.29 } }
V.TablesRL = {
    { -1395, 1690, 876, -90 },
    { -1165, 1690, 876, 90 },
}
-- roulette : les cinq tabourets (repère de la table)
V.PlacesRL = { { 38, 39 }, { 16, 39.5 }, { -6, 39 }, { -28, 39.5 }, { -68, 6 } }
V.TablesPK = {
    { -1395, 1440, 876, -90 },
    { -1165, 1440, 876, 90 },
}
-- poker : les huit fauteuils dans l'ordre où l'on parle : fauteuil x, y, puis où sont ses cartes x, y et leur rotation (0 = joueur vers +y)
V.PlacesPK = { { -53.18, -36.6, -35.84, -12.36, 144.43 }, { -72, 0, -42.2, 0, 90 }, { -53.18, 36.6, -35.84, 12.36, 35.57 }, { -13, 43.5, -12, 14.6, 0 }, { 13, 43.5, 12, 14.6, 0 }, { 53.18, 36.6, 35.84, 12.36, -35.57 }, { 72, 0, 42.2, 0, -90 }, { 53.18, -36.6, 35.84, -12.36, -144.43 } }
V.TapisZ = 36.4

