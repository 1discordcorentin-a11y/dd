-- oink.industries
-- lua source: addons/lp_livraison/lua/entities/lp_livraison_resto.lua
--[[-------------------------------------------------------------------------
    lp_livraison : PNJ d'un restaurant partenaire Liberty Eats (posé par lp_livraison_resto, jamais à la main).
    NW2 : LPRestoId (id du point en base), LPNom (nom du restaurant), posés avant Spawn.
    Vu seulement par les livreurs (et le staff en service) : envoyé aux autres joueurs nulle part (sv : SetPreventTransmit),
    et traversable par eux (ShouldCollide ci-dessous, partagé client / serveur pour la prédiction).
    E par un livreur : prendre une commande au comptoir (déjà récupérée) ou récupérer la commande en attente.
    Animation d'attente ; Think toutes les 0,1 s (comme l'armurier de lp_police).
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Restaurant Liberty Eats"
ENT.Category = "Liberty Paris"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.AutomaticFrameAdvance = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:Animer()
    local s = self:LookupSequence("idle_all_01")
    if not s or s < 0 then s = self:LookupSequence("idle_subtle") end
    if not s or s < 0 then return end
    self:ResetSequence(s)
    self:SetPlaybackRate(1)
end

hook.Add("ShouldCollide", "LPLivraison.Pnj", function(a, b)
    local pnj, ply
    if a:GetClass() == "lp_livraison_resto" then pnj, ply = a, b elseif b:GetClass() == "lp_livraison_resto" then pnj, ply = b, a else return end
    if ply:IsPlayer() and LPLivraison and LPLivraison.VoitPnj and not LPLivraison.VoitPnj(ply) then return false end
end)

if SERVER then
    function ENT:Initialize()
        local c = LPLivraison and LPLivraison.Config or {}
        local mdl = c.ModelePnj
        if not (mdl and util.IsValidModel(mdl)) then mdl = c.ModelePnjSecours or "models/Humans/Group01/Male_07.mdl" end
        self:SetModel(mdl)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_BBOX)
        self:SetCollisionBounds(Vector(-14, -14, 0), Vector(14, 14, 72))
        self:SetUseType(SIMPLE_USE)
        self:SetCustomCollisionCheck(true)
        self:Animer()
    end

    function ENT:Think()
        self:NextThink(CurTime() + 0.1)
        return true
    end

    function ENT:Use(activator)
        if LPLivraison and LPLivraison.UtiliserResto then LPLivraison.UtiliserResto(activator, self) end
    end

    function ENT:CanTool() return false end
    function ENT:CanProperty() return false end
    function ENT:OnTakeDamage() end
else
    local DIST = 220 * 220
    function ENT:Initialize() self:Animer() self:SetCustomCollisionCheck(true) end

    function ENT:Draw()
        self:DrawModel()
        if EyePos():DistToSqr(self:GetPos()) > DIST then return end
        local nom = self:GetNW2String("LPNom", "Restaurant")
        local sous = "Partenaire Liberty Eats · E : commande"
        if LPInv and LPInv.DessinerEtiquette then
            LPInv.DessinerEtiquette(self, nom, sous)
        elseif LPLivraison and LPLivraison.Etiquette then
            LPLivraison.Etiquette(self, nom, sous)
        end
    end
end

