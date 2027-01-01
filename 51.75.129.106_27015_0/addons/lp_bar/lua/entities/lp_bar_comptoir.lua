-- oink.industries
-- lua source: addons/lp_bar/lua/entities/lp_bar_comptoir.lua
--[[-------------------------------------------------------------------------
    lp_bar_comptoir : la caisse du barman, achetée au F4, posée où il veut.
    2.0.0 : écran de caisse tactile. E : barman → tickets, réassort, prix, ouverture ; client → son ticket à payer
    (espèces / carte) ou la carte. La préparation se fait sur la station (lp_bar_station). Logique : sv_bar.lua.
    Au-dessus : petite enseigne (ouvert / fermé).
---------------------------------------------------------------------------]]
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Comptoir de bar"
ENT.Author = "Liberty Paris"
ENT.Spawnable = false
ENT.DisableDuplicator = true        -- 2.3.4 : jamais copié par le duplicateur (son barman en est maintenant propriétaire)
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "owning_ent")          -- renseigné par DarkRP à l'achat
end

if SERVER then
    function ENT:Initialize()
        self:SetModel(LPBar.Modele(LPBar.Config.Comptoir.Modele, LPBar.Config.Comptoir.Secours))
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetUseType(SIMPLE_USE)
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then phys:Wake() end
        LPBar.Initialiser(self)
    end

    function ENT:Use(ply)
        if IsValid(ply) and ply:IsPlayer() then LPBar.Ouvrir(self, ply) end
    end

    function ENT:OnRemove() end
else
    local H
    local P = {}
    local function polices()
        H = LPHud
        if not H then return end
        P.Titre = H.Police("BarEnseigne", 800, 30)
        P.Texte = H.Police("BarEnseigneTxt", 600, 18)
    end
    hook.Add("LPHud_Echelle", "LPBar.Comptoir", polices)

    local OR, IVOIRE, MARINE, VERT, ROUGE = { 198, 163, 94 }, { 243, 239, 227 }, { 11, 20, 40 }, { 92, 184, 120 }, { 217, 71, 77 }

    function ENT:Draw() self:DrawModel() end

    function ENT:DrawTranslucent()
        if not LPHud then return end
        if not P.Titre then polices() end
        local eye = EyePos()
        local pos = self:GetPos()
        if eye:DistToSqr(pos) > 600 * 600 then return end
        local ang = (eye - pos):Angle()
        ang = Angle(0, ang.y + 90, 90)
        local ouvert = self:GetNW2Bool("lpbar_ouvert", false)
        local H = LPHud
        cam.Start3D2D(pos + Vector(0, 0, self:OBBMaxs().z + 14), ang, 0.08)
            local w, h = 300, 96
            H.Boite(-w / 2, -h / 2, w, h, 12, MARINE, 225)
            H.Texte("BAR", P.Titre, -w / 2 + 18, -h / 2 + 10, OR, 255)
            H.Rond(w / 2 - 26, -h / 2 + 28, 7, ouvert and VERT or ROUGE, 255)
            H.Texte(ouvert and "Ouvert" or "Fermé", P.Texte, w / 2 - 40, -h / 2 + 17, IVOIRE, 255, 2)
            local ligne = ouvert and "Commandez au barman · E : carte et paiement" or "Revenez plus tard"   -- 2.0.0
            H.Texte(ligne, P.Texte, -w / 2 + 18, h / 2 - 34, IVOIRE, 200)
        cam.End3D2D()
    end
end

