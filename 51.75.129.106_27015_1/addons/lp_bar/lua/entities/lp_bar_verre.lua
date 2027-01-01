-- oink.industries
-- lua source: addons/lp_bar/lua/entities/lp_bar_verre.lua
--[[-------------------------------------------------------------------------
    lp_bar_verre : verre préparé, posé sur la station au nom du client (ou libre : le premier venu).
    2.0.0 : E = prendre le verre (gratuit : le paiement se fait à la caisse, par ticket). Retiré au bout de Config.AttenteVerre.
---------------------------------------------------------------------------]]
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Verre"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_BOTH

if SERVER then
    function ENT:Initialize()
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
        self:SetUseType(SIMPLE_USE)
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then phys:EnableMotion(false) end
    end
    function ENT:Use(ply)
        if IsValid(ply) and ply:IsPlayer() then LPBar.Prendre(ply, self) end
    end
else
    local P = {}
    local function polices()
        if not LPHud then return end
        P.Nom = LPHud.Police("BarVerreNom", 700, 20)
        P.Txt = LPHud.Police("BarVerreTxt", 600, 16)
    end
    hook.Add("LPHud_Echelle", "LPBar.Verre", polices)
    local OR, IVOIRE, MARINE = { 198, 163, 94 }, { 243, 239, 227 }, { 11, 20, 40 }

    -- 2.3.0 : si le serveur n'a pas le pack du bar, il donne au verre un modèle HL2 de secours (bouteilles couchées) :
    -- le joueur qui a le pack voit alors la vraie boisson, debout, posée à la même place.
    local fantomes = {}
    function ENT:Draw()
        local b = LPBar.Boisson(self:GetNW2Int("lpbar_boisson", 0))
        local m = b and LPBar.ModeleBoisson(b)
        if not m or m == self:GetModel() then return self:DrawModel() end
        local f = fantomes[m]
        if not IsValid(f) then
            f = ClientsideModel(m, RENDERGROUP_OPAQUE)
            if not IsValid(f) then return self:DrawModel() end
            f:SetNoDraw(true)
            fantomes[m] = f
        end
        local mn = self:OBBMins()
        local bas = self:LocalToWorld(Vector((self:OBBMins().x + self:OBBMaxs().x) / 2, (mn.y + self:OBBMaxs().y) / 2, mn.z))
        local _, a = LocalToWorld(Vector(), Angle(), Vector(), self:GetAngles())
        f:SetAngles(Angle(0, a.y, 0))
        f:SetPos(bas - Vector(0, 0, f:OBBMins().z))
        f:SetupBones()
        f:DrawModel()
    end
    function ENT:DrawTranslucent()
        local H = LPHud
        if not H then return end
        if not P.Nom then polices() end
        local eye = EyePos()
        local pos = self:GetPos()
        if eye:DistToSqr(pos) > 250 * 250 then return end
        local b = LPBar.Boisson(self:GetNW2Int("lpbar_boisson", 0))
        if not b then return end
        local client = self:GetNW2Entity("lpbar_client")
        local pour = IsValid(client) and (client == LocalPlayer() and "Pour toi" or ("Pour " .. (H.NomVisible and H.NomVisible(client) or client:Nick()))) or (self:GetNW2Bool("lpbar_sol", false) and "Par terre" or "Au comptoir")   -- 1.2.0 : verre libre ; 2.3.0 : lâché
        local ang = (eye - pos):Angle()
        ang = Angle(0, ang.y + 90, 90)
        cam.Start3D2D(pos + Vector(0, 0, self:OBBMaxs().z + 5), ang, 0.06)
            local nom = LPBar.NomBoisson(b, self:GetNW2Entity("lpbar_comptoir"))
            local w = math.max(H.Largeur(nom, P.Nom), H.Largeur(pour, P.Txt)) + 36
            H.Boite(-w / 2, -30, w, 60, 10, MARINE, 220)
            H.Texte(nom, P.Nom, 0, -24, IVOIRE, 255, 1)
            H.Texte(pour .. " · E pour prendre", P.Txt, 0, 2, OR, 255, 1)
        cam.End3D2D()
    end
end

