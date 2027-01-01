-- oink.industries
-- lua source: addons/feu_vert_complet/lua/entities/fva_lampe.lua
AddCSLuaFile()

ENT.Base = "fva_base"
ENT.PrintName = "Lampe d'atelier"
ENT.Category = "Feu Vert"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.IconOverride = "entities/fva_lampe.png"
ENT.Modele = "models/feu_vert_atelier/lampe_pied.mdl"
ENT.Rendu = { Vector( -25, -25, -2 ), Vector( 25, 25, 100 ) }
ENT.RenderGroup = RENDERGROUP_BOTH

local C = FVA.Config.Lampe
local MDL = "models/feu_vert_atelier/"
local VITESSE = 0.7
local LED = { Vector( 1.5, -8.2, 6.4 ), Vector( 1.5, 8.2, 6.4 ) }

function ENT:Depli() return self:Mouvement( "D", VITESSE ) end

function ENT:Etat()
    local d = self:Depli()
    if d <= 0 then return "Repliée" end
    if d < 1 then return "Dépliage…" end
    return self:GetNW2Bool( "Allume" ) and "Allumée" or "Éteinte"
end

if SERVER then
    function ENT:Actions( ply, liste )
        local d, cible = self:Depli(), self:GetNW2Float( "DC", 0 )
        liste[#liste + 1] = { id = "plier", texte = cible > 0 and "Replier les projecteurs" or "Déplier les projecteurs" }
        liste[#liste + 1] = { id = "allumer", texte = self:GetNW2Bool( "Allume" ) and "Éteindre" or "Allumer" }
        liste[#liste + 1] = { id = "cl_ombres", texte = "Ombres des projecteurs", detail = "réglage perso" }
    end

    function ENT:Action( ply, id )
        if id == "plier" then
            local deplier = self:GetNW2Float( "DC", 0 ) <= 0
            self:Lancer( "D", deplier and 1 or 0, VITESSE )
            if not deplier then self:SetNW2Bool( "Allume", false ) end
            self:Son( "doors/door_metal_thin_open1.wav", 60, 130 )
        elseif id == "allumer" then
            local allume = not self:GetNW2Bool( "Allume" )
            if allume and self:GetNW2Float( "DC", 0 ) <= 0 then self:Lancer( "D", 1, VITESSE ) end
            self:SetNW2Bool( "Allume", allume )
            self:Son( "buttons/lightswitch2.wav", 60 )
        end
    end
    return
end

local ombres = CreateClientConVar( "fva_lampe_ombres", "0", true, false, "Ombres des lampes d'atelier Feu Vert (plus joli, plus lourd)." )

function ENT:Tete()
    local d = self:Depli()
    local k = d * d * ( 3 - 2 * d )
    local zMat = 6 + 34 * math.Clamp( k * 1.4, 0, 1 )
    local tangage = Lerp( math.Clamp( k * 1.6 - 0.6, 0, 1 ), 88, 12 )
    return zMat, Vector( 0, 0, zMat + 41.2 ), Angle( tangage, 0, 0 )
end

function ENT:Animer()
    local zMat, pos, ang = self:Tete()
    self:DessinerPartie( "mat", MDL .. "lampe_mat.mdl", Vector( 0, 0, zMat ), angle_zero )
    self:DessinerPartie( "tete", MDL .. "lampe_tete.mdl", pos, ang )
end

local halo = Material( "sprites/light_glow02_add" )

function ENT:Allumee()
    return self:GetNW2Bool( "Allume" ) and self:Depli() >= 0.95
end

local couleurHalo = Color( 255, 250, 235 )

function ENT:DrawTranslucent()
    if not self:Allumee() then return end
    local _, pos, ang = self:Tete()
    local mpos, mang = LocalToWorld( pos, ang, self:GetPos(), self:GetAngles() )
    local avant, oeil = mang:Forward(), EyePos()
    render.SetMaterial( halo )
    for _, l in ipairs( LED ) do
        local p = LocalToWorld( l, angle_zero, mpos, mang )
        local vue = ( oeil - p ):GetNormalized():Dot( avant )
        if vue > 0 then
            couleurHalo.a = 200 * vue
            render.DrawSprite( p + avant * 0.5, 26 * vue, 22 * vue, couleurHalo )
        end
    end
end

local DIST_LUMIERE = 3000 * 3000

function ENT:Eteindre()
    if not self.Lumieres then return end
    for _, l in pairs( self.Lumieres ) do
        if IsValid( l ) then l:Remove() end
    end
    self.Lumieres = nil
end

function ENT:Think()
    if not self:Allumee() or EyePos():DistToSqr( self:GetPos() ) > DIST_LUMIERE then
        self:Eteindre()
        return
    end
    local _, pos, ang = self:Tete()
    local mpos, mang = LocalToWorld( pos, ang, self:GetPos(), self:GetAngles() )
    local ombre = ombres:GetBool()
    local l = self.Lumieres
    if l and IsValid( l[1] ) and IsValid( l[2] ) and self.PosLum == mpos and self.AngLum == mang and self.OmbreLum == ombre then return end
    self.PosLum, self.AngLum, self.OmbreLum = mpos, mang, ombre
    l = l or {}
    self.Lumieres = l
    local avant = mang:Forward()
    for i, led in ipairs( LED ) do
        local pt = l[i]
        if not IsValid( pt ) then
            pt = ProjectedTexture()
            pt:SetTexture( "effects/flashlight001" )
            pt:SetFOV( C.Angle )
            pt:SetFarZ( C.Portee )
            pt:SetNearZ( 4 )
            pt:SetBrightness( C.Luminosite )
            pt:SetColor( C.Couleur )
            l[i] = pt
        end
        pt:SetPos( LocalToWorld( led, angle_zero, mpos, mang ) + avant )
        pt:SetAngles( mang )
        pt:SetEnableShadows( ombre )
        pt:Update()
    end
end

function ENT:OnRemove()
    self:Eteindre()
    baseclass.Get( "fva_base" ).OnRemove( self )
end

