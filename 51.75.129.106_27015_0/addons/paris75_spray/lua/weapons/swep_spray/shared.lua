-- oink.industries
-- lua source: addons/paris75_spray/lua/weapons/swep_spray/shared.lua
SWEP.PrintName	             =      "Spray"			
SWEP.Author			         =      "SamNx#8010"
SWEP.Instructions		     =      ""
SWEP.Purpose 		         =      ""

SWEP.Spawnable               =      true
SWEP.AdminOnly               =      true

SWEP.UseHands                =      true

SWEP.Category                =      "Paris75 Swep"

SWEP.Primary.ClipSize		 =      -1
SWEP.Primary.DefaultClip	 =      -1
SWEP.Primary.Automatic		 =      false
SWEP.Primary.Ammo		     =      "none"

SWEP.Secondary.ClipSize		 =      -1
SWEP.Secondary.DefaultClip	 =      -1
SWEP.Secondary.Automatic	 =      false
SWEP.Secondary.Ammo		     =      "none"

SWEP.Slot			         =      0
SWEP.SlotPos			     =      1

SWEP.ViewModel = "models/weapons/veeds/sprayparis.mdl"
SWEP.WorldModel = "models/weapons/veeds/sprayparis.mdl"

SWEP.HoldType = "pistol"

sound.Add( {
    name = "spraypchitpchit",
    channel = CHAN_STATIC,
    volume = 1,
    level = 100,
    pitch = {200},
    sound = "player/sprayer.wav"
} )

sound.Add( {
    name = "spray_aie_ca_fait_mal",
    channel = CHAN_STATIC,
    volume = 1,
    level = 100,
    pitch = {100},
    sound = "vo/npc/male01/pain02.wav"
} )

LastClick = LastClick or 0

function SWEP:PrimaryAttack()

    if LastClick + 0.5 < CurTime() then

		LastClick = CurTime()

        local ply = self:GetOwner()

        local victim = ply:GetEyeTrace().Entity

        ply:EmitSound("spraypchitpchit")

        local effectdata = EffectData()
        effectdata:SetOrigin( ply:GetBonePosition(ply:LookupBone("ValveBiped.Bip01_R_Hand")) + self:GetForward() * 40 + self:GetUp() * 2 + self:GetRight() * -1 )
        effectdata:SetScale(0.3)
        util.Effect( "StriderBlood", effectdata )

        if SERVER and victim:IsPlayer() and (victim:GetPos():Distance(ply:GetPos()) < 950) then
            victim:EmitSound("spray_aie_ca_fait_mal")
            victim:ParisSpray()
        end

    end

end

function SWEP:SecondaryAttack()

    self:PrimaryAttack()

end
