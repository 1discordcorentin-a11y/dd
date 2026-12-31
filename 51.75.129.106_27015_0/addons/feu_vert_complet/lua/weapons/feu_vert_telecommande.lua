-- oink.industries
-- lua source: addons/feu_vert_complet/lua/weapons/feu_vert_telecommande.lua
AddCSLuaFile()

SWEP.PrintName = "Commande du treuil"
SWEP.Author = "Feu Vert"
SWEP.Instructions = "R : plateau\nClic gauche maintenu : remonter le treuil\nClic droit maintenu : dérouler\nE : attacher / détacher"
SWEP.Category = "Feu Vert"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 5
SWEP.SlotPos = 1

SWEP.ViewModel = "models/weapons/c_slam.mdl"
SWEP.WorldModel = "models/weapons/w_slam.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 60
SWEP.HoldType = "slam"
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = true
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
    self:SetHoldType( self.HoldType )
end

function SWEP:Deploy()
    self:SendWeaponAnim( ACT_SLAM_DETONATOR_DRAW )
    return true
end

function SWEP:PrimaryAttack() end
function SWEP:SecondaryAttack() end

if CLIENT then
    function SWEP:Reload() end
    function SWEP:DrawHUD() FeuVert.DessinerAide( self ) end
    return
end

local C = FeuVert.Config

local function Camion( ply, silencieux )
    local camion = ply.FeuVertSource
    if not FeuVert.EstDepanneuse( camion ) then
        if not silencieux then FeuVert.Refuser( ply, "Cette commande n'est reliée à aucune dépanneuse." ) end
        return nil
    end
    if ply:GetPos():Distance( camion:GetPos() ) > C.DistanceCommande then
        if not silencieux then FeuVert.Refuser( ply, "Rapprochez-vous de la dépanneuse." ) end
        return nil
    end
    return camion
end

local function Repondre( ply, ok, message )
    if not message then return end
    if ok then FeuVert.Notifier( ply, message, "camion" ) else FeuVert.Refuser( ply, message ) end
end

function SWEP:Reload()
    if ( self.FeuVertR or 0 ) > CurTime() then return end
    self.FeuVertR = CurTime() + 0.8
    local ply = self:GetOwner()
    local camion = IsValid( ply ) and Camion( ply )
    if not camion then return end
    local cible = ( camion.FeuVertSCible or 0 ) >= 1 and 0 or 1
    local ok, raison = FeuVert.ManoeuvrerPlateau( ply, camion, cible )
    if ok then
        self:SendWeaponAnim( ACT_SLAM_DETONATOR_DETONATE )
    else
        FeuVert.Refuser( ply, raison )
    end
end

function SWEP:ActionE()
    local ply = self:GetOwner()
    local camion = IsValid( ply ) and Camion( ply )
    if not camion then return end
    self:SendWeaponAnim( ACT_SLAM_DETONATOR_DETONATE )
    Repondre( ply, FeuVert.ActionE( ply, camion ) )
end

function SWEP:Holster()
    local ply = self:GetOwner()
    if IsValid( ply ) and FeuVert.EstDepanneuse( ply.FeuVertSource ) then FeuVert.Treuiller( ply.FeuVertSource, 0 ) end
    return true
end

function SWEP:OnRemove() self:Holster() end

function SWEP:Think()
    local ply = self:GetOwner()
    if not IsValid( ply ) then return end
    local camion = Camion( ply, true )

    local sens = 0

    if ply:KeyDown( IN_ATTACK ) then sens = 1 elseif ply:KeyDown( IN_ATTACK2 ) and not FeuVert.AltRecent( ply ) then sens = -1 end
    if camion and sens ~= ( self.FeuVertSens or 0 ) then
        local ok, raison = FeuVert.Treuiller( camion, sens )
        if ok then
            self.FeuVertSens = sens
        else
            FeuVert.Refuser( ply, raison )
            self.FeuVertSens = 0
        end
    elseif not camion and ( self.FeuVertSens or 0 ) ~= 0 then
        if FeuVert.EstDepanneuse( ply.FeuVertSource ) then FeuVert.Treuiller( ply.FeuVertSource, 0 ) end
        self.FeuVertSens = 0
    end

    if ( self.FeuVertAideT or 0 ) > CurTime() then return end
    self.FeuVertAideT = CurTime() + 0.25
    if not camion then
        FeuVert.Aide( self, { { "!", "rapprochez-vous de la dépanneuse" } } )
        return
    end

    local lignes = {}
    local baisse = FeuVert.PlateauBaisse( camion )
    local charge = camion.FeuVertCharge
    local bouge = FeuVert.Deploiement( camion ) ~= ( camion.FeuVertSCible or 0 )
    if bouge then
        lignes[#lignes + 1] = { "…", ( camion.FeuVertSCible or 0 ) >= 1 and "le plateau descend" or "le plateau remonte" }
    elseif not charge or charge.etat == "arrime" or not charge.chemin or charge.d <= 0.5 then
        lignes[#lignes + 1] = { "R", baisse and "remonter le plateau" or "baisser le plateau" }
    end
    if charge and charge.lache then
        lignes[#lignes + 1] = { "…", "le véhicule redescend du plateau" }
    elseif charge and charge.etat == "accroche" and baisse and not bouge then
        lignes[#lignes + 1] = { "Clic G", "remonter le treuil (maintenir)" }
        if charge.chemin and charge.d > 0 then lignes[#lignes + 1] = { "Clic D", "dérouler le treuil (maintenir)" } end
        if charge.chemin and charge.d >= charge.total - 0.5 then
            lignes[#lignes + 1] = { "E", "attacher le véhicule" }
            lignes[#lignes + 1] = { "Clic D", "puis E : le décrocher" }
        elseif not charge.chemin or charge.d <= 0.5 then
            lignes[#lignes + 1] = { "E", "décrocher le crochet" }
        else
            lignes[#lignes + 1] = { "E", "décrocher (il redescend)" }
        end
    elseif charge and charge.etat == "arrime" and baisse and not bouge then
        lignes[#lignes + 1] = { "E", "détacher le véhicule" }
    elseif not charge and baisse then
        lignes[#lignes + 1] = { "ALT + Clic D", "sur la dépanneuse : prendre le crochet" }
    end
    FeuVert.Aide( self, lignes )
end

