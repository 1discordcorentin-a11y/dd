-- oink.industries
-- lua source: addons/feu_vert_complet/lua/weapons/fva_cle_roue.lua
AddCSLuaFile()

SWEP.Base = "fva_outil_base"
SWEP.DansMallette = true
SWEP.PrintName = "Clé à choc"
SWEP.Instructions = "Levez la voiture au cric, puis maintenez le clic gauche sur chaque écrou de la roue crevée · R : ranger dans la mallette"
SWEP.WorldModel = "models/feu_vert_atelier/cle_choc.mdl"
SWEP.HoldType = "pistol"
SWEP.Primary.Automatic = true
SWEP.VuePos = Vector( 17, -8, -11 )
SWEP.VueAng = Angle( -2, 6, 0 )
SWEP.Pointe = true
SWEP.MainPos = Vector( 0, 0, -0.5 )

if CLIENT then return end

function SWEP:Action( ply, tr )
    local veh = FVA.Racine( tr.Entity )
    if not IsValid( veh ) or not veh.wheels or IsValid( veh.FVA_Equip ) or FVA.EstMoto( veh ) then return end
    for _, w in pairs( veh.wheels ) do
        if IsValid( w ) and w.IsBlown and w:IsBlown() and w:GetPos():DistToSqr( tr.HitPos ) < 60 * 60 then
            FVA.Refuser( ply, "Levez d'abord le véhicule (cric rouleur ou pont)." )
            return
        end
    end
end

