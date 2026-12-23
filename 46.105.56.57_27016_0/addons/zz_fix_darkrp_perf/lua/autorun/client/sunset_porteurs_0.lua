-- oink.industries
-- lua source: addons/zz_fix_darkrp_perf/lua/autorun/client/sunset_porteurs.lua
-- =====================================================================
--  Sunset EasyRP — Qui tient telle arme en main ? Une seule liste pour tous les addons
--
--  SUNSET PERF 21/12/2026 : capture client du 21/12 a 21h32 (114 joueurs) : la carte de
--  police, la carte du permis de port d'arme et la carte des jobs perso parcouraient
--  chacune tous les joueurs a CHAQUE image pour en trouver un qui tient la bonne carte
--  (0,32 ms par image a elles trois, presque toujours pour ne rien trouver).
--
--  Ici : un seul tour des joueurs, 5 fois par seconde au plus, range par classe d'arme
--  demandee. L'appelant reverifie a chaque image les quelques joueurs rendus (arme toujours
--  en main, vivant, distance...) : une carte rangee disparait donc tout de suite, une carte
--  sortie apparait au plus 0,2 s apres.
--
--  Emploi :
--      for _, ply in ipairs(SunsetPorteurs.De("weapon_x")) do
--          local w = ply:GetActiveWeapon()
--          if IsValid(w) and w:GetClass() == "weapon_x" and ... then
--  La table rendue est commune : ne pas la garder ni la modifier. Elle peut contenir un
--  joueur parti depuis (tester IsValid).
-- =====================================================================

SunsetPorteurs = SunsetPorteurs or {}
local S = SunsetPorteurs

local DELAI = 0.2
local tListes = {}     -- [classe] = { joueur, joueur... }
local fProchain = 0

local function rafraichir()
    for _, t in pairs(tListes) do
        for i = #t, 1, -1 do t[i] = nil end
    end
    for _, ply in player.Iterator() do
        if IsValid(ply) then
            local w = ply:GetActiveWeapon()
            if IsValid(w) then
                local t = tListes[w:GetClass()]
                if t then t[#t + 1] = ply end
            end
        end
    end
end

function S.De(sClasse)
    local f = RealTime()
    if not tListes[sClasse] then
        tListes[sClasse] = {}
        fProchain = 0 -- premiere demande de cette arme : tour refait tout de suite
    end
    if f >= fProchain then
        fProchain = f + DELAI
        rafraichir()
    end
    return tListes[sClasse]
end

