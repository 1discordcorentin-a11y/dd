-- oink.industries
-- lua source: addons/lp_police/lua/entities/lp_herse_pose.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : herse posée (« stop stick » déroulé), créée par lp_police/sv_herse.lua
    Origine = sol au début de la herse ; elle s'étend le long de son axe avant (+X local) sur Batons × Pas.
    Pas de collision (on roule et on marche dessus) ; la crevaison est vérifiée par le serveur (sv_herse.lua).
    Client : les bâtons sont dessinés un par un, chacun posé sur le sol (calculé une fois), et se déroulent
    pendant Config.Herse.Deploiement secondes.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Herse"
ENT.Author = "Liberty Paris"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "Batons")
    self:NetworkVar("Float", 0, "Debut")
end

local function cfg() return LPPolice and LPPolice.Config and LPPolice.Config.Herse end

if SERVER then
    function ENT:Initialize()
        local c = cfg()
        local m = c and c.Modele
        self:SetModel(m and util.IsValidModel(m) and m or "models/hunter/plates/plate025.mdl")
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_NONE)
        self:SetCollisionGroup(COLLISION_GROUP_WORLD)
        self:DrawShadow(false)
    end
    function ENT:Think()
        if LPPolice.Herse and LPPolice.Herse.Verifier then LPPolice.Herse.Verifier(self) end
        self:NextThink(CurTime() + 0.05)
        return true
    end
    function ENT:UpdateTransmitState() return TRANSMIT_PVS end
    return
end

---------------------------------------------------------------- client
local HAUT = Vector(0, 0, 1)

-- position et angle de chaque bâton, posés sur le sol (une fois, ou quand le nombre change)
function ENT:LPPoser()
    local n = self:GetBatons()
    if self.LPPos and self.LPN == n then return self.LPPos end
    local c = cfg()
    if not c or n < 1 then return nil end
    local o, a = self:GetPos(), self:GetAngles()
    local fwd = a:Forward()
    local H = LPPolice.Herse
    local res, z = {}, o.z
    for i = 0, n - 1 do
        local p1 = o + fwd * (i * c.Pas)
        local p2 = p1 + fwd * c.LongueurBaton
        local s1 = H.Sol(p1, z, c.Marche, c.Marche + 8) or Vector(p1.x, p1.y, z)
        local s2 = H.Sol(p2, s1.z, c.Marche, c.Marche + 8) or Vector(p2.x, p2.y, s1.z)
        z = s2.z
        local pente = math.deg(math.atan2(s2.z - s1.z, c.LongueurBaton))
        res[i + 1] = { pos = s1 + HAUT * 0.05, ang = Angle(-pente, a.y, 0) }
    end
    self.LPPos, self.LPN = res, n
    self:SetRenderBounds(Vector(-12, -12, -30), Vector(n * c.Pas + 12, 12, 30))
    return res
end

local function modele(self, c)
    if self.LPModele == false then return nil end
    if IsValid(self.LPModele) then return self.LPModele end
    self.LPModele = false
    if util.IsValidModel(c.Modele) then
        local m = ClientsideModel(c.Modele, RENDERGROUP_OPAQUE)
        if IsValid(m) then m:SetNoDraw(true) self.LPModele = m end
    end
    return self.LPModele or nil
end

local ROUGE, NOIR = Color(200, 30, 36), Color(20, 20, 22)
function ENT:Draw()
    local c = cfg()
    local pos = c and self:LPPoser()
    if not pos then return end
    local k, deroule = LPPolice.Herse.Deroule(self)
    local m = modele(self, c)
    local o, fwd = self:GetPos(), self:GetAngles():Forward()
    for i, b in ipairs(pos) do
        local d = (i - 1) * c.Pas
        local p, ang = b.pos, b.ang
        if d > deroule then
            -- pas encore déroulé : le paquet de bâtons avance avec la tête de la herse
            local j = math.Clamp(math.floor(deroule / c.Pas) + 1, 1, #pos)
            p = pos[j].pos + fwd * (deroule - (j - 1) * c.Pas) + HAUT * (0.6 * (i - j))
            ang = pos[j].ang
        end
        if m then
            m:SetPos(p)
            m:SetAngles(ang)
            m:SetupBones()
            m:DrawModel()
        else
            -- pack de contenu absent : simple boîte rouge et noire, pour que la herse reste visible
            render.SetColorMaterial()
            render.DrawBox(p, ang, Vector(0, -2, 0), Vector(c.LongueurBaton, 2, 3.5), (i % 2 == 0) and ROUGE or NOIR)
        end
    end
end

function ENT:OnRemove()
    if IsValid(self.LPModele) then self.LPModele:Remove() end
    self.LPModele = nil      -- recréé si l'entité revient (mise à jour complète du client)
end

