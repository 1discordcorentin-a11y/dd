-- oink.industries
-- lua source: lua/entities/kevlar vest/cl_init.lua
include("shared.lua")

function ENT:Draw()

    self:DrawModel()

end

local kevlvest

local function SupleX()
    kevlvest = ClientsideModel( "models/weapons/thenextscp/vest_w.mdl" )
    kevlvest:SetNoDraw( true )
    
    return kevlvest
end

local offsetvec = Vector( -1, 1.8, 0 )
local offsetang = Angle( 0, 91, 90 )

hook.Add( "PostPlayerDraw" , "manual_model_draw_example" , function( ply )


    if ply:Armor() > 0 then


        local boneid = ply:LookupBone( "ValveBiped.Bip01_Spine2" )

        if not boneid then
            return
        end

        local matrix = ply:GetBoneMatrix( boneid )

        if not matrix then
            return
        end
       
        if not IsValid(kevlvest) and not IsValid(SupleX()) then
            return
        end

        local newpos, newang = LocalToWorld( offsetvec, offsetang, matrix:GetTranslation(), matrix:GetAngles() )

        kevlvest:SetPos( newpos )
        kevlvest:SetAngles( newang )
        kevlvest:SetupBones()
        kevlvest:DrawModel()
    end

end)
