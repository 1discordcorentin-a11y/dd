-- oink.industries
-- lua source: addons/feu_vert_complet/lua/entities/fva_banc.lua
AddCSLuaFile()

ENT.Base = "fva_base"
ENT.PrintName = "Banc à rouleaux"
ENT.Category = "Feu Vert"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.IconOverride = "entities/fva_banc.png"
ENT.Modele = "models/feu_vert_atelier/banc_socle.mdl"
ENT.Rendu = { Vector( -95, -60, -5 ), Vector( 95, 60, 30 ) }

local C = FVA.Config.Banc
local MDL = "models/feu_vert_atelier/"
local ROULEAU_X, ROULEAU_Y, ROULEAU_Z, ROULEAU_R = 7.5, 31, 4.9, 5
local CONSOLE_POS, CONSOLE_ANG = Vector( 95, -82, 0 ), Angle( 0, 145, 0 )
local VENTILO_POS = Vector( 150, 0, 0 )
local ZONE_MIN, ZONE_MAX = Vector( -160, -45, -10 ), Vector( 160, 45, 120 )
local KMH = 0.09144
local CH = 0.0254 * 0.0254 / 735.5

function ENT:Etat()
    local e = self:GetNW2Int( "Etat", 0 )
    if e == 1 then return string.format( "Test : %d km/h · %d ch", self:GetNW2Float( "V", 0 ), self:GetNW2Float( "P", 0 ) ) end
    if e == 2 then return "Fin du test, relâchez l'accélérateur" end
    if self:GetNW2Float( "PMax", 0 ) > 0 then return string.format( "Dernier test : %d ch", self:GetNW2Float( "PMax", 0 ) ) end
    return "Prêt"
end

if SERVER then
    function ENT:Creer()
        self:Piece( "console", MDL .. "banc_console.mdl", CONSOLE_POS, CONSOLE_ANG )
        self:Piece( "ventilo", MDL .. "banc_ventilo.mdl", VENTILO_POS, Angle( 0, 180, 0 ) )
    end

    function ENT:Actions( ply, liste )
        local e = self:GetNW2Int( "Etat", 0 )
        if e == 0 then
            liste[#liste + 1] = { id = "lancer", texte = "Lancer le test de puissance" }
        else
            liste[#liste + 1] = { id = "arreter", texte = "Arrêter le test" }
        end
    end

    local function Rouleaux( self, v )
        local sur, moteur = {}, 0
        for _, w in pairs( v.wheels or {} ) do
            if IsValid( w ) and w.state and math.abs( self:WorldToLocal( w:GetPos() ).x ) < 32 then
                sur[#sur + 1] = w
                moteur = moteur + ( w.state.distributionFactor or 0 )
            end
        end
        return sur, moteur
    end

    function ENT:LancerTest( ply )
        local v = FVA.VoitureDans( self, ZONE_MIN, ZONE_MAX )
        if not v then
            FVA.Refuser( ply, "Aucun véhicule sur le banc." )
            return
        end
        local sur, moteur = Rouleaux( self, v )
        if #sur == 0 then
            FVA.Refuser( ply, "Placez un essieu sur les rouleaux." )
            return
        end
        if moteur <= 0 then
            FVA.Refuser( ply, "Cet essieu n'est pas moteur : mettez l'autre sur les rouleaux." )
            return
        end
        if not self:Tenir( v ) then return end
        local x = 0
        for _, w in ipairs( sur ) do x = x + self:WorldToLocal( w:GetPos() ).x end
        v:SetPos( v:GetPos() - self:GetForward() * ( x / #sur ) )
        self.VoiturePos = self:WorldToLocal( v:GetPos() )
        self.Sur, self.Vitesse, self.Echantillon, self.Plateau = sur, 0, CurTime() + 1, 0
        self.VEchantillon = 0
        self.SurSet = {}
        for _, w in ipairs( sur ) do self.SurSet[w] = true end

        local mins, maxs = v:OBBMins(), v:OBBMaxs()
        local avant = self:WorldToLocal( v:LocalToWorld( Vector( maxs.x, 0, 0 ) ) )
        local centre = self:WorldToLocal( v:LocalToWorld( v:OBBCenter() ) )
        local sens = avant.x >= centre.x and 1 or -1
        local x = math.Clamp( avant.x + sens * 30, -260, 260 )
        self:PlacerPiece( "ventilo", Vector( x, 0, 0 ), Angle( 0, sens > 0 and 180 or 0, 0 ) )

        for _, k in ipairs( { "PMax", "RMax", "CMax", "VMax", "V", "R", "P" } ) do self:SetNW2Float( k, 0 ) end
        self:SetNW2Int( "Essai", self:GetNW2Int( "Essai", 0 ) + 1 )
        self:SetNW2Int( "Etat", 1 )
        self:Son( "buttons/button9.wav" )
        FVA.Notifier( ply, "Banc prêt : au volant, accélérez à fond jusqu'à la vitesse maxi." )
    end

    function ENT:Action( ply, id )
        local e = self:GetNW2Int( "Etat", 0 )
        if id == "lancer" and e == 0 then
            self:LancerTest( ply )
        elseif id == "arreter" and e ~= 0 then
            self:SetNW2Int( "Etat", 2 )
        end
    end

    function ENT:Simuler( v, dt )
        local phys = v:GetPhysicsObject()
        local masse = IsValid( phys ) and phys:GetMass() or 1500
        local force, frein = 0, 0
        for _, w in ipairs( self.Sur ) do
            if IsValid( w ) then
                force = force + ( w.state.torque or 0 )
                frein = frein + ( w.state.brake or 0 ) * ( w.params and w.params.brakePower or 0 )
            end
        end
        local tick = engine.TickInterval()
        force, frein = force / tick, frein / tick
        local vit = self.Vitesse
        local a = force / masse - C.Trainee * vit * vit - ( vit > 0 and 6 or 0 )
        vit = math.max( vit + a * dt, 0 )
        vit = math.Approach( vit, 0, frein / masse * dt )
        self.Vitesse = vit

        for _, w in pairs( v.wheels or {} ) do
            if IsValid( w ) and w.state then
                w.state.angularVelocity = self.SurSet[w] and vit / math.max( w.state.radius or 15, 1 ) or 0
            end
        end

        local kmh = vit * KMH
        local ch = math.max( force * vit * CH, 0 )
        local rpm = v.GetEngineRPM and v:GetEngineRPM() or 0
        local lisse = self:GetNW2Float( "P", 0 )
        ch = lisse + ( ch - lisse ) * math.min( dt * 8, 1 )
        self:SetNW2Float( "V", kmh )
        self:SetNW2Float( "R", rpm )
        self:SetNW2Float( "P", ch )
        if ch > self:GetNW2Float( "PMax", 0 ) then
            self:SetNW2Float( "PMax", ch )
            self:SetNW2Float( "RMax", rpm )
        end
        if rpm > 100 then
            local couple = ch * 735.5 / ( rpm * math.pi / 30 )
            if couple > self:GetNW2Float( "CMax", 0 ) then self:SetNW2Float( "CMax", couple ) end
        end
        if kmh > self:GetNW2Float( "VMax", 0 ) then self:SetNW2Float( "VMax", kmh ) end
        return kmh
    end

    function ENT:Think()
        local e = self:GetNW2Int( "Etat", 0 )
        if e ~= 0 then
            local v = self:VoitureTenue()
            if not v then
                self:SetNW2Int( "Etat", 0 )
            else
                local kmh = self:Simuler( v, FrameTime() )
                if e == 1 and CurTime() >= self.Echantillon then
                    self.Echantillon = CurTime() + 1
                    local gaz = v.GetEngineThrottle and v:GetEngineThrottle() or 0
                    if gaz > 0.8 and kmh > 20 and kmh < self.VEchantillon + C.Plateau then
                        self.Plateau = self.Plateau + 1
                    else
                        self.Plateau = 0
                    end
                    self.VEchantillon = kmh
                    if self.Plateau >= 2 then
                        self:SetNW2Int( "Etat", 2 )
                        self:Son( "buttons/bell1.wav", 70, 110 )
                        local d = v:GetDriver()
                        if IsValid( d ) then
                            FVA.Notifier( d, string.format( "Vitesse maxi atteinte : %d ch à %d tr/min, %d km/h.",
                                self:GetNW2Float( "PMax" ), self:GetNW2Float( "RMax" ), self:GetNW2Float( "VMax" ) ) )
                        end
                    end
                elseif e == 2 and kmh < 1 then
                    self:Lacher()
                    self:SetNW2Int( "Etat", 0 )
                    self:SetNW2Float( "V", 0 )
                    self:SetNW2Float( "P", 0 )
                end
            end
        end
        self:NextThink( CurTime() + ( e ~= 0 and 0 or 0.5 ) )
        return true
    end
    return
end

function ENT:Think()
    local essai = self:GetNW2Int( "Essai", 0 )
    local etat = self:GetNW2Int( "Etat", 0 )
    if essai ~= self.Essai or ( etat == 1 and self.EtatPrec ~= 1 ) then
        self.Essai, self.Courbe = essai, {}
    end
    self.EtatPrec = etat
    if etat == 1 then
        local v, p = self:GetNW2Float( "V", 0 ), self:GetNW2Float( "P", 0 )
        local dernier = self.Courbe[#self.Courbe]
        if v > 1 and ( not dernier or ( v - dernier[1] > 1 and p > dernier[2] * 0.75 ) ) and #self.Courbe < 400 then
            self.Courbe[#self.Courbe + 1] = { v, p }
        end
    end
end

function ENT:Animer()
    local vit = self:GetNW2Float( "V", 0 ) / KMH
    self.AngleRouleau = ( ( self.AngleRouleau or 0 ) + math.deg( vit / ROULEAU_R ) * FrameTime() ) % 360
    for _, x in ipairs( { -ROULEAU_X, ROULEAU_X } ) do
        for _, y in ipairs( { -ROULEAU_Y, ROULEAU_Y } ) do
            self:DessinerPartie( "r" .. x .. y, MDL .. "banc_rouleau.mdl", Vector( x, y, ROULEAU_Z ), Angle( -self.AngleRouleau, 0, 0 ) )
        end
    end
    local actif = self:GetNW2Int( "Etat", 0 ) ~= 0
    self:SonBoucle( "ventilo", "vehicles/airboat/fan_blade_fullthrottle_loop1.wav", actif, 70, 0.35 )
    self:SonBoucle( "rouleaux", "vehicles/airboat/fan_motor_idle_loop1.wav", vit > 20, math.Clamp( 60 + vit / 20, 60, 160 ), 0.4 )
end

local function Polices()
    surface.CreateFont( "FVA_Ecran_Titre", { font = "Roboto", size = 22, weight = 800, extended = true } )
    surface.CreateFont( "FVA_Ecran_Grand", { font = "Roboto", size = 64, weight = 700, extended = true } )
    surface.CreateFont( "FVA_Ecran_Moyen", { font = "Roboto", size = 26, weight = 700, extended = true } )
    surface.CreateFont( "FVA_Ecran_Petit", { font = "Roboto", size = 16, weight = 500, extended = true } )
end
Polices()

local VERT, TEXTE, DOUX, FOND = Color( 46, 170, 82 ), Color( 235, 240, 236 ), Color( 140, 150, 145 ), Color( 8, 12, 10 )

function ENT:DessinerEcran( piece )
    local pos = piece:LocalToWorld( Vector( 3.5, -12, 73.5 ) )
    local ang = piece:GetAngles()
    ang:RotateAroundAxis( ang:Up(), 90 )
    ang:RotateAroundAxis( ang:Forward(), 90 )
    if EyePos():DistToSqr( pos ) > 600 * 600 then return end

    local W, H = 480, 300
    cam.Start3D2D( pos, ang, 0.05 )
        surface.SetDrawColor( FOND )
        surface.DrawRect( 0, 0, W, H )
        surface.SetDrawColor( VERT )
        surface.DrawRect( 0, 0, W, 34 )
        local lw = FVA.Logo( 4, 3, 28 )
        draw.SimpleText( "BANC DE PUISSANCE", "FVA_Ecran_Titre", 24 + lw, 17, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
        local etat = self:GetNW2Int( "Etat", 0 )
        draw.SimpleText( etat == 1 and "TEST" or etat == 2 and "FIN" or "PRÊT", "FVA_Ecran_Titre", W - 12, 17, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )

        draw.SimpleText( string.format( "%d", self:GetNW2Float( "V", 0 ) ), "FVA_Ecran_Grand", 20, 44, TEXTE )
        draw.SimpleText( "km/h", "FVA_Ecran_Petit", 22, 108, DOUX )
        draw.SimpleText( string.format( "%d ch", self:GetNW2Float( "P", 0 ) ), "FVA_Ecran_Moyen", 20, 132, VERT )
        draw.SimpleText( string.format( "%d tr/min", self:GetNW2Float( "R", 0 ) ), "FVA_Ecran_Moyen", 20, 162, TEXTE )
        local pmax = self:GetNW2Float( "PMax", 0 )
        draw.SimpleText( string.format( "Max  %d ch @ %d", pmax, self:GetNW2Float( "RMax", 0 ) ), "FVA_Ecran_Petit", 20, 206, DOUX )
        draw.SimpleText( string.format( "Couple  %d N·m", self:GetNW2Float( "CMax", 0 ) ), "FVA_Ecran_Petit", 20, 228, DOUX )
        draw.SimpleText( string.format( "V. maxi  %d km/h", self:GetNW2Float( "VMax", 0 ) ), "FVA_Ecran_Petit", 20, 250, DOUX )

        local gx, gy, gw, gh = 190, 50, 275, 225
        surface.SetDrawColor( 255, 255, 255, 18 )
        for i = 0, 4 do surface.DrawLine( gx, gy + gh * i / 4, gx + gw, gy + gh * i / 4 ) end
        surface.DrawOutlinedRect( gx, gy, gw, gh, 1 )
        local courbe = self.Courbe or {}
        local rmax, pm = 50, math.max( pmax, 50 ) * 1.1
        for _, p in ipairs( courbe ) do rmax = math.max( rmax, p[1] ) end
        rmax = math.ceil( rmax / 50 ) * 50
        surface.SetDrawColor( VERT )
        for i = 2, #courbe do
            local a, b = courbe[i - 1], courbe[i]
            local x1, y1, x2, y2 = gx + gw * a[1] / rmax, gy + gh * ( 1 - a[2] / pm ), gx + gw * b[1] / rmax, gy + gh * ( 1 - b[2] / pm )
            for e = -1, 1 do surface.DrawLine( x1, y1 + e, x2, y2 + e ) end
        end
        draw.SimpleText( "ch", "FVA_Ecran_Petit", gx + 4, gy + 2, DOUX )
        draw.SimpleText( string.format( "%d km/h", rmax ), "FVA_Ecran_Petit", gx + gw - 4, gy + gh - 2, DOUX, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM )
        if #courbe == 0 then
            draw.SimpleText( etat == 0 and "Véhicule sur les rouleaux, puis E → Lancer" or "Accélérez à fond…", "FVA_Ecran_Petit", gx + gw / 2, gy + gh / 2, DOUX, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
        end
    cam.End3D2D()
end

function ENT:DessinPiece( piece, role )
    if role == "console" then
        self:DessinerEcran( piece )
    elseif role == "ventilo" then
        local actif = self:GetNW2Int( "Etat", 0 ) ~= 0
        piece.Vitesse = math.Approach( piece.Vitesse or 0, actif and 1500 or 0, FrameTime() * 600 )
        piece.Angle = ( ( piece.Angle or 0 ) + piece.Vitesse * FrameTime() ) % 360
        local p = self:Partie( "helice", MDL .. "banc_helice.mdl" )
        if not p then return end
        p:SetPos( piece:LocalToWorld( Vector( 0, 0, 22 ) ) )
        local a = piece:GetAngles()
        a:RotateAroundAxis( a:Forward(), piece.Angle )
        p:SetAngles( a )
        p:SetupBones()
        p:DrawModel()
    end
end

