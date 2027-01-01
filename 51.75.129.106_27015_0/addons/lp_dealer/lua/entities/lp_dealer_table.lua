-- oink.industries
-- lua source: addons/lp_dealer/lua/entities/lp_dealer_table.lua
--[[-------------------------------------------------------------------------
    lp_dealer_table : table de conditionnement (partagé). E : ouvrir la séance (un colis du sac est posé si elle est vide).
---------------------------------------------------------------------------]]
AddCSLuaFile()
local D = LPDealer
local cfg = D.Config

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Table de conditionnement"
ENT.Category = "Liberty Paris"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "Produit")       -- 0 = table vide, sinon numéro dans Config.Produits
    self:NetworkVar("Int", 1, "Restant")       -- pochons encore à faire dans le colis ouvert
end

if SERVER then
    function ENT:Initialize()
        self:SetModel(cfg.Modeles.Table)
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetUseType(SIMPLE_USE)
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then phys:SetMass(80) phys:Wake() end
    end
    function ENT:Use(ply)
        if IsValid(ply) and ply:IsPlayer() then D.Ouvrir(ply, self) end
    end
    function ENT:OnRemove()
        if self.LPSeance then D.FermerSeance(self, "La table a disparu.") end
    end
    return
end

-- client : la table, sa balance posée au milieu, et une aide quand on la regarde de près
local AIDE = Color(243, 239, 227)
function ENT:Draw()
    self:DrawModel()
    if D.Atelier and D.Atelier.tbl == self then return end       -- en séance : la scène dessine tout
    local b = self.LPBalance
    if not IsValid(b) then
        b = ClientsideModel(cfg.Modeles.Balance, RENDERGROUP_OPAQUE)
        if not IsValid(b) then return end
        b:SetNoDraw(true)
        self.LPBalance = b
    end
    b:SetPos(self:LocalToWorld(Vector(0, 0, cfg.Table.Hauteur)))
    b:SetAngles(self:GetAngles())
    b:SetupBones()
    b:DrawModel()
end
function ENT:OnRemove()
    if IsValid(self.LPBalance) then self.LPBalance:Remove() end
end

surface.CreateFont("LPDealer.Aide", { font = "Montserrat", size = 18, weight = 600, extended = true })
hook.Add("HUDPaint", "LPDealer.AideTable", function()
    if D.Atelier then return end
    local ply = LocalPlayer()
    local tr = ply:GetEyeTrace()
    local e = tr.Entity
    if not IsValid(e) or e:GetClass() ~= "lp_dealer_table" or tr.HitPos:DistToSqr(ply:EyePos()) > 100 * 100 then return end
    local p = D.Produit(e:GetProduit())
    local txt = p and ("E · continuer (" .. p.nom .. ", " .. e:GetRestant() .. " à faire)") or "E · poser un colis et conditionner"
    surface.SetFont("LPDealer.Aide")
    local w, h = surface.GetTextSize(txt)
    local x, y = ScrW() / 2 - w / 2 - 12, ScrH() * 0.56
    draw.RoundedBox(6, x, y, w + 24, h + 12, Color(11, 20, 40, 215))
    draw.SimpleText(txt, "LPDealer.Aide", ScrW() / 2, y + 6, AIDE, TEXT_ALIGN_CENTER)
end)

