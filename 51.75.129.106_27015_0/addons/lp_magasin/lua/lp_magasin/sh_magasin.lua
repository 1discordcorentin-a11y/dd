-- oink.industries
-- lua source: addons/lp_magasin/lua/lp_magasin/sh_magasin.lua
--[[-------------------------------------------------------------------------
    lp_magasin : fonctions partagées (catalogue indexé, braqueur possible)
---------------------------------------------------------------------------]]
local M = LPMagasin
local cfg = M.Config

-- durée lisible : 300 → « 5 min », 90 → « 1 min 30 s », 40 → « 40 s »
function M.Duree(s)
    s = math.max(0, math.ceil(s))
    local m, r = math.floor(s / 60), s % 60
    if m == 0 then return r .. " s" end
    if r == 0 then return m .. " min" end
    return m .. " min " .. r .. " s"
end

-- article n° i → { classe, nom, prix, rubrique, desc, serflex, delai }
function M.Article(i)
    local l = cfg.Catalogue[i]
    if not l then return nil end
    local nom = l[2]
    if not nom and not l.ticket then
        local w = weapons.GetStored(l[1])
        nom = (w and isstring(w.PrintName) and w.PrintName ~= "" and w.PrintName) or l[1]
    end
    -- 1.0.9 : délai entre deux achats du même article par un même joueur (s) ; annoncé à la fin de la description
    local delai = tonumber(l.delai)
    if delai and delai <= 0 then delai = nil end
    local desc = l[5] or ""
    if delai then desc = desc .. (desc ~= "" and " " or "") .. "Un achat toutes les " .. M.Duree(delai) .. "." end
    return { i = i, classe = l[1], nom = nom, prix = math.floor(l[3]), rubrique = l[4], desc = desc, serflex = l.serflex == true, modele = l.modele, ticket = l.ticket, cigarettes = l.cigarettes == true, delai = delai }
end

-- métier autorisé à braquer
function M.MetierBraqueur(ply)
    return IsValid(ply) and ply:IsPlayer() and cfg.Braquage.Metiers[team.GetName(ply:Team())] == true
end

-- arme à feu en main : même règle que la mise en joue (lp_reddition) ; sans lp_reddition, toute arme hors mains / outils
local OUTILS = { lp_mains = true, keys = true, pocket = true, weapon_physgun = true, gmod_tool = true, weapon_physcannon = true }
function M.ArmeEnMain(ply)
    if LPReddition and LPReddition.ArmeEnMain then return LPReddition.ArmeEnMain(ply) end
    local w = IsValid(ply) and ply:GetActiveWeapon()
    return IsValid(w) and not OUTILS[w:GetClass()]
end

function M.EnBraquage(pnj) return IsValid(pnj) and pnj:GetNW2Float("LPMag_Fin", 0) > CurTime() end

