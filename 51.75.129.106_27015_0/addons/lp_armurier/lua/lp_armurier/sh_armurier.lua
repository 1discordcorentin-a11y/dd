-- oink.industries
-- lua source: addons/lp_armurier/lua/lp_armurier/sh_armurier.lua
--[[-------------------------------------------------------------------------
    lp_armurier : partagé — état du passage (Global2), qui est policier, catalogue (armes + munitions)
---------------------------------------------------------------------------]]
local A = LPArm
local cfg = A.Config

A.CLASSE_PNJ = "lp_armurier_pnj"
A.ACCES_STAFF = "lp_mod_armurier"      -- Gestion des PNJ dans F6, réservée à la direction.
-- 1.1.4 : aide du fondateur (groupe ULX « superadmin », affiché « Fondateur ») : positions des points et du vendeur
-- dans la page F6, repères à travers les murs, téléportation sur un point
A.GROUPE_FONDATEUR = "superadmin"
function A.EstFondateur(ply) return IsValid(ply) and ply:IsPlayer() and ply:GetUserGroup() == A.GROUPE_FONDATEUR end

-- passage en cours (répliqué à tous : annonce, pastille, fenêtre)
function A.Actif() return GetGlobal2Bool("LPArm_Actif", false) and GetGlobal2Float("LPArm_Fin", 0) > CurTime() end
function A.Fin() return GetGlobal2Float("LPArm_Fin", 0) end
function A.Zone() return GetGlobal2String("LPArm_Zone", cfg.ZoneDefaut) end

function A.EstPolice(ply)
    return IsValid(ply) and LPPolice ~= nil and LPPolice.EstAgent ~= nil and LPPolice.EstAgent(ply) == true
end

function A.NomRubrique(id)
    for _, r in ipairs(cfg.Rubriques) do if r.id == id then return r.nom end end
    return id
end

-- Catalogue : liste ordonnée d'articles
--   arme  : { i, type = "arme", cle = classe, nom, rubrique, base, stock }
--   gilet : { i, type = "gilet", cle = classe d'entité, nom, rubrique = "protection", base, stock, quantite = kevlar }
-- Construit au premier passage (armes et entités enregistrées) ; les articles absents du serveur sont ignorés.
-- 1.0.5 : plus de munitions (F4). 1.0.9 : objet = { type = "objet", cle = classe d'entité, rubrique = "materiel" }.
function A.ObjetConfig(cle) for _, d in ipairs(cfg.Objets or {}) do if d[1] == cle then return d end end end
A.TYPES = { arme = 1, objet = 2, gilet = 3 }      -- 1.0.9 : 2 = objet (matériel posé au sol ; plus de munitions)

function A.Catalogue(forcer)
    if A.CatalogueCache and not forcer then return A.CatalogueCache end
    local l, absentes = {}, {}
    for _, d in ipairs(cfg.Armes) do
        if not weapons.GetStored(d[1]) then
            absentes[#absentes + 1] = d[1]
        else
            l[#l + 1] = { type = "arme", cle = d[1], nom = d[2], rubrique = d[3], base = math.floor(d[4]),
                stock = d.stock or cfg.Stock[d[3]] or 1 }
        end
    end
    for _, d in ipairs(cfg.Gilets or {}) do
        local idx = LPInv and LPInv.GiletParEntite and LPInv.GiletParEntite[d[1]]
        local t = idx and LPInv.Gilets[idx]
        if not t or not scripted_ents.GetStored(d[1]) then
            absentes[#absentes + 1] = d[1]
        else
            l[#l + 1] = { type = "gilet", cle = d[1], nom = d[2] or t.nom, rubrique = "protection", base = math.floor(d[3]),
                stock = d.stock or cfg.Stock.protection or 1, quantite = t.kevlar }
        end
    end
    for _, d in ipairs(cfg.Objets or {}) do
        if scripted_ents.GetStored(d[1]) then
            l[#l + 1] = { type = "objet", cle = d[1], nom = d[2], rubrique = "materiel", base = math.floor(d[3]),
                stock = d.stock or cfg.Stock.materiel or 1, fixe = d.fixe == true, quantite = 1 }
        else
            absentes[#absentes + 1] = d[1]
        end
    end
    for i, a in ipairs(l) do a.i = i end
    A.CatalogueCache, A.Absentes = l, absentes
    return l
end

