-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/weapons/csgo_baseknife.lua
AddCSLuaFile()

local TTT = ( GAMEMODE_NAME == "terrortown" or cvars.Bool("csgo_knives_force_ttt", false) )

DEFINE_BASECLASS( TTT and "weapon_tttbase" or "weapon_base" )

if ( SERVER ) then

  SWEP.Weight         = 5
  SWEP.AutoSwitchTo   = false
  SWEP.AutoSwitchFrom = false

  CreateConVar("csgo_knives_oldsounds", 0, FCVAR_ARCHIVE, "Play old sounds when swinging knife or hitting wall")
  CreateConVar("csgo_knives_backstabs", 1, FCVAR_ARCHIVE, "Allow backstabs")
  CreateConVar("csgo_knives_primary", 1, FCVAR_ARCHIVE, "Allow primary attacks")
  CreateConVar("csgo_knives_secondary", 1, FCVAR_ARCHIVE, "Allow secondary attacks")
  CreateConVar("csgo_knives_inspecting", 1, FCVAR_ARCHIVE, "Allow inspecting")
  CreateConVar("csgo_knives_force_ttt", 0, FCVAR_ARCHIVE, "Forces knives to enable TTT mode. For debug purposes. Normally you shouldn't enable it unless you haven't any trouble getting it work in ttt")
  CreateConVar("csgo_knives_decals", 1, FCVAR_ARCHIVE, "Paint wall decals when hit wall" )
  CreateConVar("csgo_knives_hiteffect", 1, FCVAR_ARCHIVE, "Draw effect when hit wall" )
  CreateConVar("csgo_knives_canbuy", 1, FCVAR_ARCHIVE, "Allow buying knives from traitor shop in TTT. May require server restarting if changing" )

  CreateConVar("csgo_knives_dmg_sec_back", 180, FCVAR_ARCHIVE, "How much damage deal when hit with secondary attack from behind")
  CreateConVar("csgo_knives_dmg_sec_front", 65, FCVAR_ARCHIVE, "How much damage deal when hit with secondary attack in front or from side")
  CreateConVar("csgo_knives_dmg_prim_back", 90, FCVAR_ARCHIVE, "How much damage deal when hit with primary attack from behind")
  CreateConVar("csgo_knives_dmg_prim_front1", 40, FCVAR_ARCHIVE, "How much damage deal when firstly hit with primary attack in front or from side")
  CreateConVar("csgo_knives_dmg_prim_front2", 25, FCVAR_ARCHIVE, "How much damage deal when subsequently hit with primary attack in front or from side")
end



if ( CLIENT ) then

  CreateClientConVar( "cl_csgo_knives_lefthanded", "0", true, false, "Flip knives viewmodel and hold knives on left hand" )

  SWEP.PrintName        = "CS:GO baseknife"
  SWEP.Slot             = TTT and 6 or 2
  SWEP.SlotPos          = 0
  SWEP.DrawAmmo         = false
  SWEP.DrawCrosshair    = true
  SWEP.ViewModelFOV     = 65
  SWEP.ViewModelFlip    = false
  SWEP.CSMuzzleFlashes  = true
  SWEP.UseHands         = true
  SWEP.ViewModelFlip    = cvars.Bool("cl_csgo_knives_lefthanded", false)

end

SWEP.Category              = "CS:GO Knives"

SWEP.Spawnable             = false
SWEP.AdminSpawnable        = false




SWEP.DrawWeaponInfoBox     = false

SWEP.Weight                = 5
SWEP.AutoSwitchTo          = false
SWEP.AutoSwitchFrom        = false

SWEP.Primary.ClipSize		  = -1
SWEP.Primary.Damage			  = -1
SWEP.Primary.DefaultClip   = -1
SWEP.Primary.Automatic     = true
SWEP.Primary.Ammo          = "none"


SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Damage      = -1
SWEP.Secondary.Automatic   = true
SWEP.Secondary.Ammo        = "none"






SWEP.Kind = WEAPON_EQUIP



SWEP.AutoSpawnable = false






SWEP.CanBuy = nil



SWEP.InLoadoutFor = nil


SWEP.LimitedStock = false


SWEP.AllowDrop = true


SWEP.IsSilent = true


SWEP.NoSights = true



SWEP.Icon = "vgui/ttt/icon_nades"

function SWEP:SetupDataTables()
  self:NetworkVar( "Float", 0, "InspectTime" )
  self:NetworkVar( "Float", 1, "IdleTime" )
end



function SWEP:Initialize()
  self:SetHoldType( self.AreDaggers and "fist" or "knife" )
end




function SWEP:DrawWorldModel()
  if self.PaintMaterial then
    self:SetMaterial( self.PaintMaterial or nil )
  else
    self:SetSkin( self.SkinIndex or self:GetSkin() or 0 )
  end
  self:DrawModel()
end



function SWEP:PreDrawViewModel( vm, weapon, ply )
  if not ( IsValid( vm ) and IsValid( weapon ) ) then

    return
  end







  if weapon.PaintMaterial then
    vm:SetMaterial( weapon.PaintMaterial or nil )
    vm:SetSkin( 0 )
  elseif weapon.SkinIndex then
    vm:SetMaterial( nil )
    vm:SetSkin( weapon.SkinIndex or vm:GetSkin() or 0 )
  else
    vm:SetMaterial( vm:GetMaterial() or nil )
    vm:SetSkin( vm:GetSkin() or 0 )
  end
end



function SWEP:Think()
  self.ViewModelFlip = cvars.Bool("cl_csgo_knives_lefthanded", false)
  if CurTime() >= self:GetIdleTime() then
    self:SendWeaponAnim( ACT_VM_IDLE )
    self:SetIdleTime( CurTime() + self.Owner:GetViewModel():SequenceDuration() )
  end
end



function SWEP:Deploy()
  self:SetInspectTime( 0 )
  self:SetIdleTime( CurTime() + self.Owner:GetViewModel():SequenceDuration() )
  self:SendWeaponAnim( ACT_VM_DRAW )
  self:SetNextPrimaryFire( CurTime() + 1 )
  self:SetNextSecondaryFire( CurTime() + 1 )
  return true
end



function SWEP:EntityFaceBack(ent)
  local angle = self.Owner:GetAngles().y -ent:GetAngles().y
  if angle < -180 then angle = 360 + angle end
  if angle <= 90 and angle >= -90 then return true end
  return false
end



function SWEP:FindHullIntersection(VecSrc, tr, Mins, Maxs, pEntity)

  local VecHullEnd = VecSrc + ((tr.HitPos - VecSrc) * 2)

  local tracedata = {}

  tracedata.start  = VecSrc
  tracedata.endpos = VecHullEnd
  tracedata.filter = pEntity
  tracedata.mask   = MASK_SOLID
  tracedata.mins   = Mins
  tracedata.maxs   = Maxs

  local tmpTrace = util.TraceLine( tracedata )

  if tmpTrace.Hit then
    tr = tmpTrace
    return tr
  end

  local Distance = 999999

  for i = 0, 1 do
    for j = 0, 1 do
      for k = 0, 1 do

        local VecEnd = Vector()

        VecEnd.x = VecHullEnd.x + (i > 0 and Maxs.x or Mins.x)
        VecEnd.y = VecHullEnd.y + (j > 0 and Maxs.y or Mins.y)
        VecEnd.z = VecHullEnd.z + (k > 0 and Maxs.z or Mins.z)

        tracedata.endpos = VecEnd

        tmpTrace = util.TraceLine( tracedata )

        if tmpTrace.Hit then
          local ThisDistance = (tmpTrace.HitPos - VecSrc):Length()
          if (ThisDistance < Distance) then
            tr = tmpTrace
            Distance = ThisDistance
          end
        end
      end
    end
  end

  return tr
end



function SWEP:PrimaryAttack()
  local prim = cvars.Bool("csgo_knives_primary", true)
  local sec  = cvars.Bool("csgo_knives_secondary", true)
  if not ( prim or sec ) or ( CurTime() < self:GetNextPrimaryFire() ) then return end
  self:DoAttack( not prim )
end



function SWEP:SecondaryAttack()
  local prim = cvars.Bool("csgo_knives_primary", true)
  local sec  = cvars.Bool("csgo_knives_secondary", true)
  if not ( prim or sec ) or ( CurTime() < self:GetNextSecondaryFire() ) then return end
  self:DoAttack( sec )
end



function SWEP:DoAttack( Altfire )
  local Attacker  = self:GetOwner()
  local Range     = Altfire and 48 or 64

  Attacker:LagCompensation(true)

  local Forward   = Attacker:GetAimVector()
  local AttackSrc = Attacker:GetShootPos()
  local AttackEnd = AttackSrc + Forward * Range

  local tracedata = {}

  tracedata.start   = AttackSrc
  tracedata.endpos  = AttackEnd
  tracedata.filter  = Attacker
  tracedata.mask    = MASK_SOLID
  tracedata.mins    = Vector( -16, -16, -18 )
  tracedata.maxs    = Vector( 16, 16, 18 )

  local tr = util.TraceLine( tracedata )
  if not tr.Hit then tr = util.TraceHull( tracedata ) end
  if tr.Hit and ( not (IsValid(tr.Entity) and tr.Entity) or tr.HitWorld ) then


    local HullDuckMins, HullDuckMaxs = Attacker:GetHullDuck()
    tr = self:FindHullIntersection(AttackSrc, tr, HullDuckMins, HullDuckMaxs, Attacker)
    AttackEnd = tr.HitPos
  end

  local DidHit = tr.Hit and not tr.HitSky
  local HitEntity = IsValid(tr.Entity) and tr.Entity or Entity(0)
  local DidHitPlrOrNPC = HitEntity and ( HitEntity:IsPlayer() or HitEntity:IsNPC() ) and IsValid( HitEntity )

  local FirstHit = not Altfire and ( ( self:GetNextPrimaryFire() + 0.4 ) < CurTime() )

  tr.HitGroup = HITGROUP_GENERIC


  local Backstab   = cvars.Bool("csgo_knives_backstabs", true) and DidHitPlrOrNPC and self:EntityFaceBack( HitEntity )
  local RMB_BACK   = cvars.Number("csgo_knives_dmg_sec_back", 180)
  local RMB_FRONT  = cvars.Number("csgo_knives_dmg_sec_front", 65)
  local LMB_BACK   = cvars.Number("csgo_knives_dmg_prim_back", 90)
  local LMB_FRONT1 = cvars.Number("csgo_knives_dmg_prim_front1", 40)
  local LMB_FRONT2 = cvars.Number("csgo_knives_dmg_prim_front2", 25)

  local Damage = ( Altfire and ( Backstab and RMB_BACK or RMB_FRONT ) ) or ( Backstab and LMB_BACK ) or ( FirstHit and LMB_FRONT1 ) or LMB_FRONT2

  local Force = Forward:GetNormalized() * 300 * cvars.Number("phys_pushscale", 1)

  local damageinfo = DamageInfo()

  damageinfo:SetAttacker( Attacker )
  damageinfo:SetInflictor( self )
  damageinfo:SetDamage( Damage )
  damageinfo:SetDamageType( bit.bor( DMG_BULLET , DMG_NEVERGIB ) )
  damageinfo:SetDamageForce( Force )
  damageinfo:SetDamagePosition( AttackEnd )

  HitEntity:DispatchTraceAttack( damageinfo, tr, Forward )

  if tr.HitWorld and not tr.HitSky then

    if cvars.Bool("csgo_knives_decals", true) then util.Decal( "ManhackCut", AttackSrc - Forward, AttackEnd + Forward, true ) end

    if cvars.Bool("csgo_knives_hiteffect", true) then
      local effectdata = EffectData()
      effectdata:SetOrigin( tr.HitPos + tr.HitNormal )
      effectdata:SetStart( tr.StartPos )
      effectdata:SetSurfaceProp( tr.SurfaceProps )
      effectdata:SetDamageType( DMG_SLASH )
      effectdata:SetHitBox( tr.HitBox )
      effectdata:SetNormal( tr.HitNormal )
      effectdata:SetEntity( tr.Entity )
      effectdata:SetAngles( Forward:Angle() )
      util.Effect( "csgo_knifeimpact", effectdata )
    end
  end


  local NextAttack = CurTime() + ( Altfire and 1.0 or DidHit and 0.5 or 0.4 )
  self:SetNextPrimaryFire( NextAttack )
  self:SetNextSecondaryFire( NextAttack )


  Attacker:SetAnimation( PLAYER_ATTACK1 )


  local Act = DidHit and ( Altfire and ( Backstab and ACT_VM_SWINGHARD or ACT_VM_HITCENTER2 ) or ( Backstab and ACT_VM_SWINGHIT or ACT_VM_HITCENTER ) ) or ( Altfire and ACT_VM_MISSCENTER2 or ACT_VM_MISSCENTER )
  if Act then
    self:SendWeaponAnim( Act )
    self:SetIdleTime( CurTime() + self.Owner:GetViewModel():SequenceDuration() )
  end



  local Oldsounds   = cvars.Bool("csgo_knives_oldsounds", false)
  local StabSnd     = Sound("csgo_knife.Stab")
  local HitSnd      = Sound("csgo_knife.Hit")
  local HitwallSnd  = Oldsounds and Sound("csgo_knife.HitWall_old") or Sound("csgo_knife.HitWall")
  local SlashSnd    = Oldsounds and Sound("csgo_knife.Slash_old") or Sound("csgo_knife.Slash")

  local Snd = DidHitPlrOrNPC and ( Altfire and StabSnd or HitSnd ) or DidHit and HitwallSnd or SlashSnd
  self:EmitSound( Snd )

  Attacker:LagCompensation(false)
end



function SWEP:Reload()
  if self.Owner:IsNPC() then return end

  local keydown = self.Owner:KeyDown(IN_ATTACK) or self.Owner:KeyDown(IN_ATTACK2) or self.Owner:KeyDown(IN_ZOOM)
  if not cvars.Bool("csgo_knives_inspecting", true) or keydown then return end

  local getseq = self:GetSequence()
  local act = self:GetSequenceActivity(getseq)
  if ( act == ACT_VM_IDLE_LOWERED and CurTime() < self:GetInspectTime() ) then
    self:SetInspectTime( CurTime() + 0.1 )
    return end

  self:SendWeaponAnim(ACT_VM_IDLE_LOWERED)
  self:SetIdleTime( CurTime() + self.Owner:GetViewModel():SequenceDuration() )
  self:SetInspectTime( CurTime() + 0.1 )
end



function SWEP:Holster( wep )
  return true
end



function SWEP:OnRemove()
end



function SWEP:OwnerChanged()
end



