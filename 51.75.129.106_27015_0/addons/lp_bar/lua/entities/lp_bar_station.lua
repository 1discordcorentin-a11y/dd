-- oink.industries
-- lua source: addons/lp_bar/lua/entities/lp_bar_station.lua
--[[-------------------------------------------------------------------------
    lp_bar_station (2.0.0) : station de préparation du barman, achetée au F4 (catégorie « Bar »), posée où il veut.
    Plan de travail (modèle du pack) ; tireuse, machine à café et seau à glaçons sont dessinés dessus par les clients,
    ainsi que la préparation animée (cl_preparation.lua). E : barman → fenêtre de préparation ; autres → rien.
    Les verres préparés sont posés au bord de la station, côté client. Stock et prix : sur la caisse du même barman.
---------------------------------------------------------------------------]]
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Station de préparation"
ENT.Author = "Liberty Paris"
ENT.Spawnable = false
ENT.DisableDuplicator = true        -- 2.3.4 : jamais copié par le duplicateur (son barman en est maintenant propriétaire)
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "owning_ent")          -- renseigné par DarkRP à l'achat
end

if SERVER then
    function ENT:Initialize()
        local st = LPBar.Config.StationObjet
        self:SetModel(LPBar.Modele(st.Modele, st.Secours))
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetUseType(SIMPLE_USE)
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then phys:Wake() end
        LPBar.InitialiserStation(self)
    end

    function ENT:Use(ply)
        if IsValid(ply) and ply:IsPlayer() then LPBar.Ouvrir(self, ply) end
    end

    function ENT:OnRemove()
        timer.Remove("LPBar.Prep." .. self:EntIndex())
        for v in pairs(self.LPVerres or {}) do if IsValid(v) then v:Remove() end end
    end
else
    -- 2.0.4 : le plateau est toujours dessiné à la taille prévue (Config.StationObjet.Taille), même si le client a
    -- encore l'ancien pack (36 × 56) ou le modèle de secours : mise à l'échelle du rendu seulement (pas de la physique).
    -- Limites de rendu élargies : la tireuse et la machine (24 u de haut) ne disparaissent plus quand le plateau sort de l'écran.
    local function ajuster(self)
        local t = LPBar.Config.StationObjet.Taille
        local mn, mx = self:GetModelBounds()
        if not (t and mn and mx) then return end
        local lx, ly = mx.x - mn.x, mx.y - mn.y
        if lx < 1 or ly < 1 then return end
        local sx, sy = t.x / lx, t.y / ly
        if math.abs(sx - 1) > 0.02 or math.abs(sy - 1) > 0.02 then
            local m = Matrix()
            m:Scale(Vector(sx, sy, 1))
            self:EnableMatrix("RenderMultiply", m)
        else
            self:DisableMatrix("RenderMultiply")
        end
        self:SetRenderBounds(Vector(-t.x / 2 - 4, -t.y / 2 - 4, -2), Vector(t.x / 2 + 4, t.y / 2 + 4, 40))
        self.LPModeleAjuste = self:GetModel()
    end
    function ENT:Draw()
        if self.LPModeleAjuste ~= self:GetModel() then ajuster(self) end
        self:DrawModel()
        if LPBar.DessinerComptoir then LPBar.DessinerComptoir(self) end   -- station + préparation animée
    end
    function ENT:OnRemove()
        if LPBar.NettoyerComptoir then LPBar.NettoyerComptoir(self) end
    end
end

