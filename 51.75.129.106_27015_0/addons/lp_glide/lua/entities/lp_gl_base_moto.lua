-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_base_moto.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base des MOTOS Glide construites sur nos modèles « jeep »
    Même fonctionnement que lp_gl_base (physique du modèle tournée, modèle
    client affiché, os des roues placés sur les roues Glide, accessoires
    Photon), mais héritée de la moto Glide : 2 roues, inclinaison dans les
    virages, maintien debout, roue arrière motrice, chute en cas de choc.
    Les champs ENT.LP* sont les mêmes que pour lp_gl_base.
---------------------------------------------------------------------------]]
AddCSLuaFile()
AddCSLuaFile("lp_glide/sh_base_vehicule.lua")

ENT.Type = "anim"
ENT.Base = "base_glide_motorcycle"
ENT.PrintName = "Liberty Paris (base moto)"
ENT.Author = "Liberty Paris"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH

DEFINE_BASECLASS("base_glide_motorcycle")
include("lp_glide/sh_base_vehicule.lua")(ENT, BaseClass)

if SERVER then
    -- Béquille : la moto Glide d'origine ne se tient debout qu'avec un pilote
    -- (sinon elle tombe dès l'apparition ou quand sa physique s'endort).
    -- Nos motos de service restent debout à l'arrêt ; elles tombent seulement
    -- après un vrai choc (penchées à plus de ~30°). « Utiliser » les relève (Glide).
    local UP = Vector(0, 0, 1)
    local initCommun = ENT.OnPostInitialize

    function ENT:OnPostInitialize()
        initCommun(self)
        self:SetStaySpright(true, true)
    end

    function ENT:UpdateSteering(dt, selfTbl)
        BaseClass.UpdateSteering(self, dt, selfTbl)
        if not selfTbl.stayUpright and not IsValid(self:GetDriver())
            and selfTbl.totalSpeed < 50 and UP:Dot(self:GetUp()) > 0.85 then
            selfTbl.stayUpright = true
        end
    end
end

