-- oink.industries
-- lua source: addons/ark_clan_suiko/lua/entities/ent_ark_suiko_ronces/shared.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- Haie de ronces du clan Suiko (Ronces du Renouveau, rang D). Un arc de 14 m, cinq segments de 2,8 m poses chacun sur
-- son sol, creux tourne vers la lanceuse. Plantee au milieu de l'arc ; aucune collision : la haie arrete par la saisie,
-- jamais par un mur. Le serveur decide de tout (ark_suiko/sv_ronces.lua), le client dessine (ark_suiko/cl_ronces.lua).
-- La geometrie de l'arc est ici, la meme des deux cotes : les traces du sol sont les memes, les segments aussi.
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Ronces Suiko"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

-- l'arc (unites) : rayon, demi-angle (rad), segments ; le milieu de l'arc est a l'origine, son creux du cote -y local
ENT.ARC_R, ENT.ARC_DEMI, ENT.NB = 380, 0.75, 5
ENT.PAS = 2 * ENT.ARC_DEMI / ENT.NB
-- temps (s) : fissures, pousse d'un segment (sequence « pousse »), retard par segment du milieu vers les bouts,
-- delai avant que les epines saisissent, effondrement (sequence « effondre »)
ENT.ANNONCE, ENT.POUSSE, ENT.ECART, ENT.PRISE, ENT.EFFONDRE = 0.4, 1.5, 0.1, 0.6, 1.4
-- saisie : demi-epaisseur de la haie au contact, hauteur ; un allie a moins de OUVRE_LARGE de la ligne l'ouvre
ENT.CONTACT, ENT.HAUT, ENT.BAS, ENT.OUVRE_LARGE = 60, 180, -40, 150
-- personne au-dela de ce rayon (a plat, au carre) autour du milieu de l'arc ne touche la haie
ENT.LOIN2 = (2 * ENT.ARC_R * math.sin(ENT.ARC_DEMI / 2) + ENT.OUVRE_LARGE + 24) ^ 2

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "Lanceur")
    self:NetworkVar("Float", 0, "Debut")    -- les fissures partent
    self:NetworkVar("Float", 1, "Fin")      -- la haie commence a tomber
    self:NetworkVar("Float", 2, "Lacet")    -- degres : local +y = vers ou visait la lanceuse
    self:NetworkVar("Int", 0, "Ouvertes")   -- un bit par segment ouvert en arche
    self:NetworkVar("Bool", 0, "Brulee")    -- le Katon l'a prise : seche, elle tombe deux fois plus vite
end

function ENT:Montee() return self:GetDebut() + self.ANNONCE end
--- le segment k (1 a 5) sort de terre a cette heure : du milieu vers les bouts
function ENT:SortieSegment(k) return self:Montee() + self.ECART * math.abs(k - (self.NB + 1) / 2) end

--- Les cinq segments dans le monde : { x, y, z (sol), lacet du modele en degres, angle sur l'arc, retourne }.
--- Un segment pose ses pieds sur son propre sol (trace vers le bas, monde seul) : aucun tronc ne flotte sur une pente.
local trSeg = { mask = MASK_SOLID_BRUSHONLY }
function ENT:Segments()
    if self.ArkSegs then return self.ArkSegs end
    local o, lacet = self:GetPos(), self:GetLacet()
    local r = math.rad(lacet)
    local c, s = math.cos(r), math.sin(r)
    local segs = {}
    for k = 1, self.NB do
        local a = (k - (self.NB + 1) / 2) * self.PAS
        local lx, ly = math.sin(a) * self.ARC_R, math.cos(a) * self.ARC_R - self.ARC_R
        local x, y = o.x + lx * c - ly * s, o.y + lx * s + ly * c
        trSeg.start = Vector(x, y, o.z + 96)
        trSeg.endpos = Vector(x, y, o.z - 200)
        local tr = util.TraceLine(trSeg)
        local z = tr.Hit and not tr.StartSolid and tr.HitPos.z or o.z
        -- le modele suit la haie par son +y (studiomdl le tourne de 90 degres) : la tangente de l'arc est a -a
        local retourne = k > (self.NB + 1) / 2
        segs[k] = { x, y, z, lacet - math.deg(a) - 90 + (retourne and 180 or 0), a, retourne }
    end
    self.ArkSegs = segs
    return segs
end

--- Ou est le point p par rapport a la haie : segment (1 a 5, ou nil hors des bouts), ecart a la ligne de l'arc (u, signe :
--- positif = cote dehors), hauteur au-dessus du sol de ce segment.
function ENT:Situer(p)
    local o = self:GetPos()
    local r = math.rad(self:GetLacet())
    local c, s = math.cos(r), math.sin(r)
    local dx, dy = p.x - o.x, p.y - o.y
    local x, y = dx * c + dy * s, -dx * s + dy * c + self.ARC_R
    local a = math.atan2(x, y)
    local ecart = math.sqrt(x * x + y * y) - self.ARC_R
    if math.abs(a) > self.ARC_DEMI then return nil, ecart, 0 end
    local k = math.min(self.NB, math.floor((a + self.ARC_DEMI) / self.PAS) + 1)
    return k, ecart, p.z - self:Segments()[k][3], a
end

