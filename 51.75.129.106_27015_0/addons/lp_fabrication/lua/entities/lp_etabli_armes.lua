-- oink.industries
-- lua source: addons/lp_fabrication/lua/entities/lp_etabli_armes.lua
--[[-------------------------------------------------------------------------
    lp_etabli_armes : établi d'armurier (lp_fabrication). Acheté au F4, posé par le joueur.
    État en variables réseau (NW2) : LPFabS1..n (stock), LPFabRecette (n° de recette, 0 = libre), LPFabFin, LPFabPret.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Établi d'armurier"
ENT.Category = "Liberty Paris"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "owning_ent")     -- convention DarkRP (propriétaire de l'entité achetée au F4)
end

if SERVER then
    function ENT:Initialize()
        local E = LPFab.Config.Etabli
        self:SetModel(util.IsValidModel(E.Modele) and E.Modele or E.ModeleSecours)
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetUseType(SIMPLE_USE)
        self.LPFabSante = E.Sante or 0
        local ph = self:GetPhysicsObject()
        if IsValid(ph) then ph:Wake() end
    end

    function ENT:Use(ply)
        if not IsValid(ply) or not ply:IsPlayer() then return end
        if LPFab.Ouvrir then LPFab.Ouvrir(ply, self) end
    end

    function ENT:OnTakeDamage(dmg)
        local s = self.LPFabSante or 0
        if s <= 0 or self.LPFabDetruit then return end
        s = s - dmg:GetDamage()
        self.LPFabSante = s
        if s > 0 then return end
        self.LPFabDetruit = true
        local ed = EffectData()
        ed:SetOrigin(self:WorldSpaceCenter())
        util.Effect("cball_explode", ed, true, true)
        self:EmitSound("physics/wood/wood_crate_break3.wav", 75, 90)
        if LPFab.Detruit then LPFab.Detruit(self, dmg:GetAttacker()) end
        self:Remove()
    end

    function ENT:OnRemove()
        timer.Remove("LPFab.Fab" .. self:EntIndex())
    end
    return
end

---------------------------------------------------------------- client
local POLICE = "LPFab.Etabli3D"
surface.CreateFont(POLICE, { font = "Manrope", size = 44, weight = 800, extended = true, antialias = true })
surface.CreateFont(POLICE .. "P", { font = "Manrope", size = 30, weight = 600, extended = true, antialias = true })
local OR, IVOIRE, VERT, NOIR = Color(216, 178, 110), Color(244, 241, 234), Color(91, 208, 138), Color(14, 17, 22, 200)

function ENT:ArmeAffichee()
    local F = LPFab
    local n = self:GetNW2Int("LPFabRecette", 0)
    local r = n > 0 and self:GetNW2Bool("LPFabPret", false) and F.Recettes[n] or nil
    local classe = r and r.classe or nil
    if classe ~= self.LPFabClasseAff then
        self.LPFabClasseAff = classe
        if IsValid(self.LPFabCS) then self.LPFabCS:Remove() end
        self.LPFabCS = nil
        local sw = classe and weapons.GetStored(classe)
        local mdl = sw and (sw.WorldModel or sw.WM)
        if isstring(mdl) and mdl ~= "" and file.Exists(mdl, "GAME") then
            local cs = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
            if IsValid(cs) then cs:SetNoDraw(true) self.LPFabCS = cs end
        end
    end
    return self.LPFabCS
end

function ENT:Draw()
    self:DrawModel()
    local F = LPFab
    if not F or not F.Config then return end
    local E = F.Config.Etabli
    local d2 = EyePos():DistToSqr(self:GetPos())
    if d2 > 1200 * 1200 then return end
    local cs = self:ArmeAffichee()
    if IsValid(cs) then
        cs:SetRenderOrigin(self:LocalToWorld(E.PosArme))
        cs:SetRenderAngles(self:LocalToWorldAngles(E.AngArme))
        cs:DrawModel()
    end
    if d2 > 260 * 260 then return end
    local n = self:GetNW2Int("LPFabRecette", 0)
    local r = n > 0 and F.Recettes[n] or nil
    local ligne, coul = "E pour ouvrir", IVOIRE
    if r then
        if self:GetNW2Bool("LPFabPret", false) then
            ligne, coul = r.nom .. " : prête", VERT
        else
            local reste = math.max(0, math.ceil(self:GetNW2Float("LPFabFin", 0) - CurTime()))
            ligne, coul = r.nom .. " : " .. reste .. " s", OR
        end
    end
    local ang = Angle(0, EyeAngles().y - 90, 90)
    cam.Start3D2D(self:LocalToWorld(Vector(0, 0, 66)), ang, 0.06)
        surface.SetFont(POLICE)
        local w1 = surface.GetTextSize(E.Nom)
        surface.SetFont(POLICE .. "P")
        local w2 = surface.GetTextSize(ligne)
        local w = math.max(w1, w2) + 48
        draw.RoundedBox(14, -w / 2, -10, w, 104, NOIR)
        draw.SimpleText(E.Nom, POLICE, 0, 0, OR, TEXT_ALIGN_CENTER)
        draw.SimpleText(ligne, POLICE .. "P", 0, 50, coul, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

function ENT:OnRemove()
    if IsValid(self.LPFabCS) then self.LPFabCS:Remove() end
end

