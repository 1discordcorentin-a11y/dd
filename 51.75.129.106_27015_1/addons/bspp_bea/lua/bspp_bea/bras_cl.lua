-- oink.industries
-- lua source: addons/bspp_bea/lua/bspp_bea/bras_cl.lua
if not ENT then return end

local BEA = BSPP_BEA
local BaseGlide = baseclass.Get( "base_glide" )
local Base = baseclass.Get( "base_glide_car" )

local CAMERA = { offset = Vector( -340, 0, 75 ), centre = Vector( 0, 0, 50 ) }
local CAMERA_NACELLE = Vector( -170, 0, 55 )
local LISSAGE = 0.1
local VEILLE = 0.2

local NIVEAUX = { { 1000 ^ 2, 0 }, { 3000 ^ 2, 1 } }

local function NiveauDetail( ent )
    local distance = ent:GetPos():DistToSqr( EyePos() )

    for _, niveau in ipairs( NIVEAUX ) do
        if distance < niveau[1] then return niveau[2] end
    end

    return 2
end

local OS = {
    "bras_tourelle", "bras_fleche", "bras_tele1", "bras_tele2", "bras_tele3",
    "bras_jib", "bras_nacelle", "bras_lance", "bras_verin_corps", "bras_verin_tige"
}

local SECTIONS = {
    bras_tele1 = 1,
    bras_tele2 = 2,
    bras_tele3 = 3,
    bras_jib = 3,
    bras_nacelle = 3,
    bras_lance = 3
}

ENT.CameraOffset = CAMERA.offset
ENT.CameraCenterOffset = CAMERA.centre

function ENT:ChercherOs()
    local os = {}

    for _, nom in ipairs( OS ) do
        os[nom] = self:LookupBone( nom )
        if not os[nom] then return end
    end

    for i, stab in ipairs( BEA.STABS ) do
        os[i] = {
            poutre = self:LookupBone( "stab_poutre_" .. stab.nom ),
            tube = self:LookupBone( "stab_tube_" .. stab.nom ),
            pied = self:LookupBone( "stab_pied_" .. stab.nom )
        }

        if not os[i].poutre or not os[i].tube or not os[i].pied then return end
    end

    return os
end

function ENT:LireBras()
    local a, b = self:GetBrasA(), self:GetBrasB()
    local g, d = self:GetVerinsG(), self:GetVerinsD()

    return {
        rot = a[1], levage = a[2], tele = a[3], jib = b[1], poutre = b[2],
        v1 = g[1], v2 = g[2], v3 = d[1], v4 = d[2]
    }
end

local function AngleVerin( levage )
    local a = math.rad( levage )
    local tete = BEA.VERIN_TETE - BEA.FLECHE
    local x = BEA.FLECHE[1] + tete[1] * math.cos( a ) - tete[3] * math.sin( a )
    local z = BEA.FLECHE[3] + tete[1] * math.sin( a ) + tete[3] * math.cos( a )

    return math.deg( math.atan2( z - BEA.VERIN_PIED[3], x - BEA.VERIN_PIED[1] ) )
end

local VERIN_REPOS = AngleVerin( 0 )

function ENT:AppliquerBras( p )
    local os = self.osBras
    local t = BEA.Telescopes( p.tele )
    local verin = AngleVerin( p.levage ) - VERIN_REPOS

    self:ManipulateBoneAngles( os.bras_tourelle, Angle( 0, p.rot, 0 ), false )
    self:ManipulateBoneAngles( os.bras_fleche, Angle( 0, 0, -p.levage ), false )
    self:ManipulateBoneAngles( os.bras_jib, Angle( 0, 0, -p.jib ), false )
    self:ManipulateBoneAngles( os.bras_nacelle, Angle( 0, 0, p.levage + p.jib ), false )
    self:ManipulateBoneAngles( os.bras_verin_corps, Angle( 0, 0, -verin ), false )
    self:ManipulateBoneAngles( os.bras_verin_tige, Angle( 0, 0, p.levage - verin ), false )

    self.courses = { t[1], t[1] + t[2], p.tele }

    if not self.rappelBras then
        self.rappelBras = self:AddCallback( "BuildBonePositions", function( ent )
            if ent.DecalerTelescopes then ent:DecalerTelescopes() end
        end )
    end

    for i, stab in ipairs( BEA.STABS ) do
        local demi = Vector( 0, 0, -p["v" .. i] * 0.5 )

        self:ManipulateBonePosition( os[i].poutre, Vector( stab.cote * p.poutre * BEA.POUTRE, 0, 0 ), false )
        self:ManipulateBonePosition( os[i].tube, demi, false )
        self:ManipulateBonePosition( os[i].pied, demi, false )
    end

    self:InvalidateBoneCache()
end

function ENT:DecalerTelescopes()
    local os, courses = self.osBras, self.courses
    if not os or not courses or courses[3] < 0.01 then return end

    local fleche = self:GetBoneMatrix( os.bras_fleche )
    if not fleche then return end

    local avant = fleche * Vector( 0, -1, 0 ) - fleche:GetTranslation()

    for nom, rang in pairs( SECTIONS ) do
        local m = self:GetBoneMatrix( os[nom] )

        if m then
            m:SetTranslation( m:GetTranslation() + avant * courses[rang] )
            self:SetBoneMatrix( os[nom], m )
        end
    end
end

function ENT:SonBras( nom, fichier, force, hauteur )
    local sons = self.sonsBras
    local son = sons[nom]

    if force < 0.03 then
        if son and son:IsPlaying() then son:FadeOut( 0.25 ) end
        return
    end

    if not son then
        son = CreateSound( self, fichier )
        son:SetSoundLevel( 78 )
        sons[nom] = son
    end

    if son:IsPlaying() then
        son:ChangeVolume( force, 0.1 )
        son:ChangePitch( hauteur, 0.1 )
    else
        son:PlayEx( force, hauteur )
    end
end

function ENT:CouperSonsBras()
    for nom, son in pairs( self.sonsBras or {} ) do
        son:Stop()
        self.sonsBras[nom] = nil
    end
end

function ENT:PenserBras()
    if not self.GetBrasA then return end

    self.osBras = self.osBras or self:ChercherOs()
    if not self.osBras then return end

    local veille = self.brasEnVeille and self.poseBras and not self.isLocalPlayerInVehicle
    if veille and CurTime() < self.brasEnVeille then return end

    self.sonsBras = self.sonsBras or {}

    local voulu = self:LireBras()
    local p = self.poseBras
    local dt = FrameTime()

    if not p then
        self.poseBras = voulu
        self:AppliquerBras( voulu )
        p = voulu
    end

    local part = 1 - math.exp( -dt / LISSAGE )
    local vitesse = {}
    local bouge = false

    for cle, but in pairs( voulu ) do
        local ecart = cle == "rot" and math.AngleDifference( but, p[cle] ) or but - p[cle]
        local pas = ecart

        if math.abs( ecart ) > 0.002 then pas = ecart * part end

        if pas ~= 0 then
            p[cle] = p[cle] + pas
            bouge = true
        end

        vitesse[cle] = dt > 0 and math.abs( pas ) / dt or 0
    end

    if bouge then self:AppliquerBras( p ) end

    local deploye = self:GetCalage() ~= BEA.RENTRE

    if deploye ~= self.brasDeploye then
        self.brasDeploye = deploye
        self.niveauDetail = nil
        if not deploye then self:SetLOD( -1 ) end
        self:DrawShadow( not deploye )

        if deploye then
            self:SetRenderBounds( Vector( -1150, -1150, -900 ), Vector( 1150, 1150, 1200 ) )
        else
            self:SetRenderBounds( self:GetModelBounds() )
        end
    end

    if deploye then
        local niveau = self.isLocalPlayerInVehicle and 0 or NiveauDetail( self )

        if niveau ~= self.niveauDetail then
            self.niveauDetail = niveau
            self:SetLOD( niveau )
        end
    end

    local hydraulique = math.max(
        vitesse.levage / BEA.VITESSE.levage,
        vitesse.tele / BEA.VITESSE.tele,
        vitesse.jib / BEA.VITESSE.jib,
        vitesse.poutre * BEA.POUTRE / BEA.VITESSE_STAB,
        math.max( vitesse.v1, vitesse.v2, vitesse.v3, vitesse.v4 ) / BEA.VITESSE_STAB
    )

    hydraulique = math.min( hydraulique, 1 )

    local rotation = math.min( vitesse.rot / BEA.VITESSE.rot, 1 )

    self:SonBras( "hydraulique", "vehicles/crane/crane_extend_loop1.wav", hydraulique * 0.55, 85 + hydraulique * 20 )
    self:SonBras( "rotation", "vehicles/crane/crane_turn_loop2.wav", rotation * 0.45, 90 + rotation * 15 )

    if self.isLocalPlayerInVehicle then self:CameraBras( p ) end

    local repos = not ( bouge or deploye or self.isLocalPlayerInVehicle )
    self.brasEnVeille = repos and CurTime() + VEILLE or nil
end

function ENT:CameraBras( p )
    local place = Glide.currentSeatIndex or 0

    if place < BEA.PLACE_PILOTE then
        self.CameraOffset = CAMERA.offset
        self.CameraCenterOffset = CAMERA.centre
        return
    end

    local pose = BEA.Pose( p.rot, p.levage, p.tele, p.jib )

    self.CameraOffset = CAMERA_NACELLE
    self.CameraCenterOffset = pose.nacelle * ( BEA.PLANCHER - BEA.NACELLE ) + Vector( 0, 0, 55 )
end

function ENT:OnDeactivateMisc()
    if Base.OnDeactivateMisc then Base.OnDeactivateMisc( self ) end

    self:CouperSonsBras()
    self.poseBras = nil
end

function ENT:OnRemove( complet )
    self:CouperSonsBras()
    Base.OnRemove( self, complet )
end

function ENT:YeuxBras( place )
    local p = self.poseBras
    if not p then return end

    local pose = BEA.Pose( p.rot, p.levage, p.tele, p.jib )

    if place == BEA.PLACE_OPERATEUR then
        return pose.tourelle * ( BEA.POSTE_YEUX - BEA.TOURELLE )
    end

    local debout = math.Clamp( ( p.levage + p.jib - 45 ) / 20, 0, 1 )
    local yeux = BEA.PLACES[place] - BEA.NACELLE

    yeux[3] = yeux[3] + Lerp( debout, 34, 64 )

    return pose.nacelle * yeux
end

surface.CreateFont( "BsppBea.Titre", { font = "Roboto", size = 22, weight = 800, extended = true } )
surface.CreateFont( "BsppBea.Texte", { font = "Roboto", size = 18, weight = 500, extended = true } )

local FOND = Color( 14, 16, 20, 225 )
local ROUGE = Color( 200, 32, 40 )
local BLANC = Color( 240, 242, 245 )
local GRIS = Color( 160, 166, 176 )
local VERT = Color( 90, 205, 120 )
local ORANGE = Color( 255, 170, 60 )
local TOUCHE = Color( 44, 48, 56 )

local NOMS = { SPACE = "ESPACE", SHIFT = "MAJ", MOUSE1 = "CLIC GAUCHE", MOUSE2 = "CLIC DROIT" }

local function Touche( commande )
    local nom = string.upper( input.LookupBinding( commande ) or "?" )
    return NOMS[nom] or nom
end

local function LigneTouche( x, y, touche, texte )
    surface.SetFont( "BsppBea.Texte" )
    local l = surface.GetTextSize( touche ) + 14

    draw.RoundedBox( 4, x, y, l, 24, TOUCHE )
    draw.SimpleText( touche, "BsppBea.Texte", x + l * 0.5, y + 12, BLANC, 1, 1 )
    draw.SimpleText( texte, "BsppBea.Texte", x + l + 10, y + 12, GRIS, 0, 1 )
end

function ENT:TouchesBras( place )
    local phase = self:GetCalage()
    local lignes = {}

    local function Ajouter( touche, texte )
        lignes[#lignes + 1] = { touche, texte }
    end

    if place > BEA.PLACE_PILOTE then
        Ajouter( Touche( "+use" ), "Descendre" )
        return lignes
    end

    if place == BEA.PLACE_OPERATEUR and phase ~= BEA.CALE then
        Ajouter( "O", phase == BEA.RENTRE and "Sortir les stabilisateurs" or "Inverser le mouvement" )
        Ajouter( Touche( "+use" ), "Descendre" )
        return lignes
    end

    Ajouter( Touche( "+forward" ) .. " / " .. Touche( "+back" ), "Lever / baisser" )
    Ajouter( Touche( "+moveleft" ) .. " / " .. Touche( "+moveright" ), "Tourner" )
    Ajouter( Touche( "+jump" ) .. " / " .. Touche( "+speed" ), "Sortir / rentrer" )
    Ajouter( Touche( "+attack" ), "Déplier le bras de nacelle" )
    Ajouter( Touche( "+attack2" ), "Replier le bras de nacelle" )
    Ajouter( Touche( "+reload" ), self:GetRetourBras() and "Arrêter le repli" or "Repli automatique" )

    if place == BEA.PLACE_OPERATEUR then Ajouter( "O", "Rentrer les stabilisateurs" ) end

    Ajouter( Touche( "+use" ), "Descendre" )

    return lignes
end

function ENT:PanneauConducteur( largeur )
    local phase = self:GetCalage()
    if phase == BEA.RENTRE and self:GetVelocity():Length() > 16 then return end

    local texte = "O : sortir les stabilisateurs"

    if phase == BEA.CALE then
        texte = "Camion calé   -   O : rentrer les stabilisateurs"
    elseif phase ~= BEA.RENTRE then
        texte = BEA.PHASES[phase] .. "..."
    end

    surface.SetFont( "BsppBea.Texte" )
    local l = surface.GetTextSize( texte ) + 32
    local x = ( largeur - l ) * 0.5

    draw.RoundedBox( 6, x, 24, l, 34, FOND )
    draw.SimpleText( texte, "BsppBea.Texte", largeur * 0.5, 41, phase == BEA.RENTRE and GRIS or ORANGE, 1, 1 )
end

function ENT:PanneauBras( place, hauteur )
    local p = self.poseBras
    if not p then return end

    local phase = self:GetCalage()
    local lignes = self:TouchesBras( place )
    local alerte = BEA.ALERTES[self:GetAlerteBras()]
    local l, h = 380, 182 + #lignes * 29
    local x, y = 24, math.floor( ( hauteur - h ) * 0.5 )

    draw.RoundedBox( 8, x, y, l, h, FOND )
    draw.RoundedBoxEx( 8, x, y, l, 38, ROUGE, true, true, false, false )
    draw.SimpleText( place == BEA.PLACE_OPERATEUR and "BEA - POSTE DE COMMANDE" or "BEA - NACELLE", "BsppBea.Titre", x + 14, y + 19, BLANC, 0, 1 )

    local etat = BEA.PHASES[phase]
    local couleur = phase == BEA.CALE and VERT or ORANGE

    if alerte then
        etat, couleur = alerte, ORANGE
    elseif self:GetRetourBras() then
        etat = "Repli automatique en cours"
        couleur = ORANGE
    end

    draw.SimpleText( etat, "BsppBea.Texte", x + 14, y + 56, couleur, 0, 1 )

    local pose = BEA.Pose( p.rot, p.levage, p.tele, p.jib )
    local sol = pose.nacelle * ( BEA.PLANCHER - BEA.NACELLE )
    local mesures = {
        { "Flèche", string.format( "%d°", math.Round( p.levage ) ) },
        { "Rotation", string.format( "%d°", math.Round( math.abs( math.NormalizeAngle( p.rot ) ) ) ) },
        { "Télescope", string.format( "%.1f m", p.tele / 39.37 ) },
        { "Hauteur", string.format( "%.1f m", math.max( 0, ( sol[3] + 50 ) / 39.37 ) ) }
    }

    for i, mesure in ipairs( mesures ) do
        local cx = x + 14 + ( i - 1 ) * 90

        draw.SimpleText( mesure[1], "BsppBea.Texte", cx, y + 88, GRIS, 0, 1 )
        draw.SimpleText( mesure[2], "BsppBea.Titre", cx, y + 112, BLANC, 0, 1 )
    end

    surface.SetDrawColor( 255, 255, 255, 20 )
    surface.DrawRect( x + 14, y + 134, l - 28, 1 )

    for i, ligne in ipairs( lignes ) do
        LigneTouche( x + 14, y + 148 + ( i - 1 ) * 29, ligne[1], ligne[2] )
    end
end

function ENT:DrawVehicleHUD( largeur, hauteur )
    local place = Glide.currentSeatIndex or 1

    if place < BEA.PLACE_OPERATEUR or not self.GetBrasA then
        Base.DrawVehicleHUD( self, largeur, hauteur )
        if place == 1 and self.GetBrasA then self:PanneauConducteur( largeur ) end

        return
    end

    BaseGlide.DrawVehicleHUD( self, largeur, hauteur )
    self:PanneauBras( place, hauteur )
end

