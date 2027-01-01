-- oink.industries
-- lua source: addons/feu_vert_complet/lua/weapons/fva_trousse.lua
AddCSLuaFile()

SWEP.Base = "fva_outil_base"
SWEP.PrintName = "Mallette de mécano"
SWEP.Instructions = "Clic droit : ouvrir la mallette et prendre un outil · Clic gauche maintenu sur l'avant du véhicule : réparer le moteur à l'écran, ou sur un feu ou une vitre cassée : les remplacer"
SWEP.WorldModel = "models/mark2580/gtav/mp_apa_hi_garage/garage_stuff/tool_box_02.mdl"
if not file.Exists( SWEP.WorldModel, "GAME" ) then SWEP.WorldModel = "models/weapons/w_suitcase_passenger.mdl" end
SWEP.HoldType = "normal"
SWEP.VuePos = Vector( 20, -11, -27 )
SWEP.VueAng = Angle( 0, 80, 0 )
SWEP.Suspendu = 17.5

if CLIENT then return end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire( CurTime() + 0.5 )
    local ply = self:GetOwner()
    if not IsValid( ply ) then return end
    net.Start( "fva/mallette" )
    net.Send( ply )
end

function SWEP:Action( ply, tr )
    local veh = FVA.Racine( tr.Entity )
    if not FVA.EstReparable( veh ) or not veh.GetEngineHealth or veh:GetNW2Bool( "FVA_Capot", false ) or FVA.EstCasse( veh ) then return end
    if veh:GetEngineHealth() >= 0.99 then FVA.Refuser( ply, "Le moteur est en bon état." ) end
end

