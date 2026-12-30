-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ark_invocation_enma/shared.lua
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

AddCSLuaFile()

ENT.Type     = "anim"
ENT.Base     = "base_anim"
ENT.PrintName = "Enma"
ENT.Category = "Arkaia | Invocations"
ENT.Spawnable = false

ENT.PuppetModel  = "models/slayn/arkaia/arkaia_enma/arkaia_enma.mdl"
ENT.PhysicsModel = "models/props_c17/FurnitureBoiler001a.mdl"
ENT.Speed        = 520
ENT.CombatSpeed  = 820
ENT.AttackReach  = 120
ENT.Echelle      = 1.45
-- v2 (29/11/2026) : Enma se deplace par BONDS (geste arkaia_atelier_singe_enma_bond : il se ramasse, decolle a 0,3 s,
-- se recoit a 0,75 s). L'arc est calcule ici, de la meme facon au serveur (position reelle) et au client (dessin).
ENT.BOND = { duree = 1.0, decolle = 0.3, pose = 0.75, portee = 460 }
ENT.ARRIVEE = 1.7       -- il tombe de la fumee, se recoit et rugit : pas d'action avant
-- v3 (30/11) : l'ENMA DU JEU et ses vraies attaques, quand son modele est monte ;
-- sinon le modele publie et les gestes de l'atelier. Instants de frappe des trois attaques (cmb21, cmb11, cmb23),
-- mesures au banc (pic de vitesse des mains).
ENT.ModeleJeu   = "models/slayn/arkaia/arkaia_ermite_singe/arkaia_ermite_singe_enma.mdl"
ENT.ContactsJeu = { 0.43, 0.40, 0.50 }
function ENT:AvecEnmaDuJeu()
    -- cote client, util.IsValidModel rend faux pour un modele pas encore precharge : on teste le fichier
    if self.EnmaJeu == nil then
        self.EnmaJeu = SERVER and util.IsValidModel(self.ModeleJeu) or (CLIENT and file.Exists(self.ModeleJeu, "GAME"))
    end
    return self.EnmaJeu
end

function ENT:SetupDataTables()
    self:NetworkVar("Float",  0, "NextAttack")
    self:NetworkVar("Entity", 0, "Target")
    self:NetworkVar("Bool",   0, "Attached")
    self:NetworkVar("String", 0, "CurrentAnim")
    -- coups du combo : numero (1-3) et instant du dernier coup porte
    self:NetworkVar("Int",    0, "Coup")
    self:NetworkVar("Float",  1, "CoupT")
    -- Kongo Roheki : debut de la barriere (0 = aucune), son centre et son rayon
    self:NetworkVar("Float",  2, "BarriereT")
    self:NetworkVar("Vector", 0, "BarriereCentre")
    self:NetworkVar("Float",  3, "BarriereRayon")
    self:NetworkVar("Int",    1, "PVMax")
    -- bond en cours : instant du depart (0 = aucun), point de depart, point d'arrivee
    self:NetworkVar("Float",  4, "BondT")
    self:NetworkVar("Vector", 1, "BondDe")
    self:NetworkVar("Vector", 2, "BondA")
    -- instant de l'arrivee (invocation, ou retour apres la barriere) : il tombe de la fumee et rugit
    self:NetworkVar("Float",  5, "NeT")

    if SERVER then
        self:SetCurrentAnim("r_idle")
        self:SetAttached(false)
        self:SetNextAttack(0)
        self:SetCoup(0)
        self:SetCoupT(0)
        self:SetBarriereT(0)
        self:SetBondT(0)
        self:SetNeT(CurTime())
    end
end

function ENT:EnBarriere()
    return self:GetBarriereT() > 0
end

function ENT:EnBond(now)
    local t = self:GetBondT()
    return t > 0 and (now or CurTime()) - t < self.BOND.duree
end

function ENT:EnArrivee(now)
    return (now or CurTime()) - self:GetNeT() < self.ARRIVEE
end

--- position sur l'arc du bond a l'instant `now` (et part du vol 0..1)
function ENT:PosBond(now)
    local B = self.BOND
    local u = (now or CurTime()) - self:GetBondT()
    local de, a = self:GetBondDe(), self:GetBondA()
    if u <= B.decolle then return de, 0 end
    if u >= B.pose then return a, 1 end
    local s = (u - B.decolle) / (B.pose - B.decolle)
    local p = LerpVector(s, de, a)
    local h = math.Clamp(de:Distance(a) * 0.32, 40, 170)
    p.z = p.z + 4 * h * s * (1 - s)
    return p, s
end

function ENT:IsNPC() return true end

function ENT:GetPuppetPos()
    return self:GetPos()
end

-- ── KONGO ROHEKI RETIENT SON LANCEUR (02/12/2026, Slayn : « qu'il soit bloque dedans, une physique juste pour lui ;
-- sinon il peut etre sorti de la cage ») ───────────────────────────────────────────────────────────────────────
-- Un mur que LUI SEUL touche : un cylindre entre les montants (ils penchent vers le centre : rayon pris a hauteur
-- de tete), sous la ceinture du haut. Pose par le serveur sur le lanceur (init.lua, BasculerBarriere) en NW2 et lu
-- des deux cotes : le mouvement est predit, le client bute contre le meme mur que le serveur.
--   ArkEnma_CageR  rayon du mur (0 = pas de cage)   ArkEnma_CageC  centre (z = ses pieds a la pose)
--   ArkEnma_CageH  hauteur que ses pieds ne depassent pas
function ENT.MurCage(R)
    R = tonumber(R) or 105
    return math.max(24, R * 0.85 - 16), math.max(40, R * 1.9 - 80)
end

local function Cage(ply)
    local r = ply:GetNW2Float("ArkEnma_CageR", 0)
    if r <= 0 or ply:GetMoveType() == MOVETYPE_NOCLIP or ply:InVehicle() then return nil end
    return ply:GetNW2Vector("ArkEnma_CageC", vector_origin), r, ply:GetNW2Float("ArkEnma_CageH", 0)
end

-- Entre la fin d'un mouvement et le debut du suivant, sa place ne change que si quelqu'un l'ecrit de dehors (SetPos
-- d'une technique : prise, echange de place, portail, levage) : il repart d'ou son dernier mouvement l'a laisse.
-- Serveur seul : ces SetPos viennent du serveur, et le client qui re-predit depuis un etat plus ancien verrait un
-- faux saut (il se corrige sur le serveur).
local SAUT2 = 16 * 16
hook.Add("SetupMove", "ArkEnma_CageLanceur", function(ply, mv)
    local c = Cage(ply)
    if not c then
        if ply.ArkEnma_CageFin then ply.ArkEnma_CageFin, ply.ArkEnma_CageT = nil, nil end
        return
    end
    if not SERVER then return end
    local fin = ply.ArkEnma_CageFin
    if fin and CurTime() - (ply.ArkEnma_CageT or 0) < 0.5 and mv:GetOrigin():DistToSqr(fin) > SAUT2 then
        mv:SetOrigin(fin)
        mv:SetVelocity(vector_origin)
    end
end)

-- En fin de mouvement : un pas qui passe le mur est ramene contre lui (il glisse le long des montants), la vitesse
-- qui sort est retiree ; un saut s'arrete sous la ceinture du haut. Si la place contre le mur est prise (un mur de la
-- map traverse la cage), il reste ou il etait.
hook.Add("FinishMove", "ArkEnma_CageLanceur", function(ply, mv)
    local c, r, h = Cage(ply)
    if not c then return end
    local o = mv:GetOrigin()
    local dx, dy = o.x - c.x, o.y - c.y
    local d2 = dx * dx + dy * dy
    local ramene = false
    if d2 > r * r then
        local d = math.sqrt(d2)
        local nx, ny = dx / d, dy / d
        o.x, o.y = c.x + nx * r, c.y + ny * r
        local v = mv:GetVelocity()
        local sort = v.x * nx + v.y * ny
        if sort > 0 then
            v.x, v.y = v.x - nx * sort, v.y - ny * sort
            mv:SetVelocity(v)
        end
        ramene = true
    end
    if h > 0 and o.z > c.z + h then
        o.z = c.z + h
        local v = mv:GetVelocity()
        if v.z > 0 then
            v.z = 0
            mv:SetVelocity(v)
        end
        ramene = true
    end
    if ramene then
        local mn, mx = ply:GetHull()
        if ply:Crouching() then mn, mx = ply:GetHullDuck() end
        local tr = util.TraceHull({ start = o, endpos = o, mins = mn, maxs = mx, filter = ply, mask = MASK_PLAYERSOLID,
            collisiongroup = COLLISION_GROUP_PLAYER_MOVEMENT })
        if tr.StartSolid and ply.ArkEnma_CageFin then o = Vector(ply.ArkEnma_CageFin) end
        mv:SetOrigin(o)
    end
    ply.ArkEnma_CageFin, ply.ArkEnma_CageT = Vector(o), CurTime()
end)

