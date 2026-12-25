-- oink.industries
-- lua source: lua/entities/sent_xdeft.lua
AddCSLuaFile()

ENT.PrintName 		= "#xdeft.Title"
ENT.Author 			= "LemonCola3424"
ENT.Category 		= "#spawnmenu.category.fun_games"

ENT.Spawnable 		= true
ENT.Base 			= "base_gmodentity"
ENT.RenderGroup 	= RENDERGROUP_BOTH

ENT.TankData  	= { -- 鱼缸参数
	Pos     = Vector( 0, 0, 0 ),
	Space   = { Vector( -7, -17, -8 ), Vector( 7, 17, 5 ) },
	Water 	= { Vector( -7.3, -17.4, -11.3 ), Vector( 7.3, 17.4, 6.2 ) },
}

if CLIENT then
	ENT.Status 		= 0 -- 同步标记
	ENT.Fishes 		= {} -- 鱼
	ENT.Feeds 		= {} -- 饲料
	ENT.Bubbles 	= {} -- 气泡
	ENT.NextBub 	= 0 -- 下次冒泡
else
	ENT.UIDStart 	= 0 -- 排序标记
	ENT.FishData 	= {} -- 鱼数量
	ENT.NextKnock 	= 0 -- 下次敲打
end

function ENT:SetupDataTables()
	self:NetworkVar( "Bool", 0, "Broken" ) -- 是否损坏
	self:NetworkVar( "Entity", 0, "User" ) -- 使用者
	self:NetworkVar( "String", 0, "Tag" ) -- 鱼缸命名
	self:NetworkVar( "Float", 0, "Status" ) -- 同步标记

	if CLIENT then return end

	self:NetworkVarNotify( "Broken", function( ent, nam, old, new )
		if !new or old == new then return end
		net.Start( "xdeft_broken" )
		net.WriteFloat( self:EntIndex() )
		net.SendPVS( self:GetPos() )

		timer.Simple( 0, function()
			self:SetBodygroup( 2, 1 )
			self:SetSubMaterial( 2, "ft_mat/nothing" )
			self:SetSubMaterial( 3, "ft_mat/nothing" )
			self:SetSubMaterial( 4, "ft_mat/nothing" )
			self:SetSubMaterial( 5, "ft_mat/nothing" )
			self:SetSubMaterial( 8, "ft_mat/nothing" )

			for k, v in ipairs( ents.FindInSphere( self:GetPos(), 32 ) ) do
				if !IsValid( v ) then continue end
				if v:GetClass() == "env_fire" then v:Remove() continue end
				if v:IsOnFire() then v:Extinguish() end
			end

			self:SetCollisionGroup( COLLISION_GROUP_WEAPON )
			self:CollisionRulesChanged()
		end )
	end )

	self:NetworkVarNotify( "User", function( ent, nam, old, new )
		if old == new then return end

		if IsValid( new ) and new:IsPlayer() then new.xdeft_use = self
		elseif IsValid( old ) and old:IsPlayer() then old.xdeft_use = nil end
	end )
end

function ENT:SpawnFunction( ply, tr, ClassName )
	if !tr.Hit then return end

	local ent = ents.Create( ClassName )
	ent:SetPos( tr.HitPos +tr.HitNormal +Vector( 0, 0, 4 ) )
	ent:SetAngles( Angle( 0, ply:EyeAngles().yaw, 0 ) )
	ent:Spawn()
	ent:Activate()
	ent:PhysWake()

	return ent
end

function ENT:Initialize()
	if !SERVER then return end

	self:SetModel( "models/fishtank/fishtank.mdl" )
	self:PhysicsInit( SOLID_VPHYSICS )
	self:SetMoveType( MOVETYPE_VPHYSICS )
	self:SetSolid( SOLID_VPHYSICS )
	self:SetUseType( SIMPLE_USE )

	self:SetMaxHealth( 30 )
	self:SetHealth( self:GetMaxHealth() )

	local phys = self:GetPhysicsObject()
	phys:SetMaterial( "glass" )

	self:SetRenderMode( RENDERMODE_TRANSCOLOR )
	self:SetBodygroup( 3, 1 )
	self:SetBodygroup( 4, 1 )
	self:SetBodygroup( 5, 1 )
	self:SetBodygroup( 10, 1 )
end

function ENT:RefreshData()
	if self:GetBroken() then
		self:Remove() return
	end

	self:SetUser( nil )
	self:SetStatus( CurTime()%360 )

	for k, v in ipairs( self.FishData ) do
		if istable( v ) then v.U = k end
	end

	self.UIDStart = #self.FishData
	self.NextKnock = 0
end

function ENT:OnDuplicated() self:RefreshData() end
function ENT:OnRestore() if SERVER then self:RefreshData() end end

function ENT:Use( ply ) -- 使用
	if !ply:IsPlayer() or !ply:Alive() or ply:GetUseEntity() != self then return end
	if NADMOD and !NADMOD.PlayerCanTouch( ply, self ) then return end

	local fre = !self:IsPlayerHolding() and !constraint.FindConstraint( self, "Weld" ) and self:GetPhysicsObject():IsMotionEnabled()

	if ply:KeyDown( IN_SPEED ) then
		if fre then
			ply:PickupObject( self )
		end
		return
	end

	if self:GetBroken() then return end

	if !IsValid( self:GetUser() ) then
		self:SetUser( ply )
		net.Start( "xdeft_use" )
		net.WriteBool( fre )
		net.WriteFloat( self:EntIndex() )
		net.Send( ply )
	end
end

function ENT:DoAction( act, dat ) -- 互动
	if SERVER then
		if !IsValid( self:GetUser() ) then return end
		local ply = self:GetUser()

		if act == 1 then -- 敲打
			local tr = ply:GetEyeTrace()
			if tr.Entity == self then
				self:Knock( tr.HitPos )
			else tr = util.QuickTrace( ply:EyePos(), ( self:WorldSpaceCenter() -ply:EyePos() ):GetNormalized(), ply )
				if tr.Entity == self then
					self:Knock( tr.HitPos )
				end
			end
		elseif act == 2 then -- 喂食
			local tr = ply:GetEyeTrace()
			if tr.Entity == self then
				self:Feed( tr.HitPos )
			else tr = util.QuickTrace( ply:EyePos(), ( self:WorldSpaceCenter() -ply:EyePos() ):GetNormalized(), ply )
				if tr.Entity == self then
					self:Feed( tr.HitPos )
				end
			end
		elseif act == 3 then -- 捡起
			if !self:IsPlayerHolding() and !constraint.FindConstraint( self, "Weld" ) and self:GetPhysicsObject():IsMotionEnabled() then
				ply:PickupObject( self )
				net.Start( "xdeft_close" ) net.Send( ply )
				self:SetUser( nil )
			end
		end
	else
		if act == 1 then -- 敲打
			if !isvector( dat.pos ) then return end

			local emit = ParticleEmitter( dat.pos )
			local particle = emit:Add( "particle/particle_ring_wave_additive", dat.pos +VectorRand():GetNormalized() )
			particle:SetVelocity( Vector() )
			particle:SetDieTime( 0.25 )
			particle:SetStartAlpha( 255 )
			particle:SetEndAlpha( 0 )
			particle:SetStartSize( 0 )
			particle:SetEndSize( math.Rand( 2, 4 ) )
			particle:SetGravity( Vector( 0, 0, 0 ) )
			particle:SetRoll( math.Rand( 0, 360 ) )
			particle:SetColor( 255, 255, 255 )
			particle:SetCollide( false )
			particle:SetLighting( false )
			emit:Finish()

			sound.Play( "Glass.ImpactHard", dat.pos )
			self:Knock( dat.pos )

		elseif act == 2 then -- 喂食
			if !isvector( dat.pos ) then return end
			local fdt = self.TankData

			for i=1, math.random( 1, 3 ) do
				local pos = self:WorldToLocal( dat.pos +VectorRand():GetNormalized()*2 )
				pos.x = math.Clamp( pos.x, fdt.Space[ 1 ].x*math.Rand( 0.45, 0.9 ), fdt.Space[ 2 ].x*math.Rand( 0.45, 0.9 ) )
				pos.y = math.Clamp( pos.y, fdt.Space[ 1 ].y*math.Rand( 0.45, 0.9 ), fdt.Space[ 2 ].y*math.Rand( 0.45, 0.9 ) )
				pos.z = fdt.Space[ 2 ].z*math.Rand( 0.9, 1 )
				self:Feed( self:LocalToWorld( pos ) )
			end

			sound.Play( "ambient/water/drip"..math.random( 1, 4 )..".wav", dat.pos )
		end
	end
end

function ENT:EditFish( act, dat, ply ) -- 编辑
	if CLIENT then return end
	local yes = false

	if act == 0 then -- 添加
		if #self.FishData >= 32 or !isstring( dat.class ) then return end
		local fdt = xdeft.getfish( dat.class )
		if !istable( fdt ) then return end
		
		self.UIDStart = self.UIDStart +1
		local new = { T = dat.class, N = "", C = Vector( 1, 1, 1 ), U = self.UIDStart }
		table.insert( self.FishData, new )

		dat.new = self.UIDStart
		yes = true
	elseif act == 1 then -- 命名鱼缸
		if !isstring( dat.name ) or string.len( dat.name ) > 64 then return end

		self:SetTag( dat.name )
	elseif act == 2 then -- 命名鱼
		if !isnumber( dat.id ) or !istable( self.FishData[ dat.id ] ) then return end
		if !isstring( dat.name ) or string.len( dat.name ) > 32 then return end

		self.FishData[ dat.id ].N = dat.name
		yes = true
	elseif act == 3 then -- 染色鱼
		if !isnumber( dat.id ) or !istable( self.FishData[ dat.id ] ) then return end
		if !isvector( dat.color ) then return end
		dat.color.x = math.Clamp( dat.color.x, 0, 1 )
		dat.color.y = math.Clamp( dat.color.y, 0, 1 )
		dat.color.z = math.Clamp( dat.color.z, 0, 1 )

		self.FishData[ dat.id ].C = dat.color
		yes = true
	elseif act == 4 then -- 删除鱼
		if !isnumber( dat.id ) then return end
		
		for k, v in ipairs( self.FishData ) do
			if v.U == dat.id then
				table.remove( self.FishData, k )
				yes = true
				break
			end
		end
	end

	if yes then
		self:SetStatus( CurTime()%360 )
		if IsValid( ply ) then
			net.Start( "xdeft_fish" )
			net.WriteString( util.TableToJSON( dat ) )
			net.Send( ply )
		end
	end
end

function ENT:Knock( pos ) -- 敲击
	if !isvector( pos ) then return end

	local dat = { [ "id" ] = self:EntIndex(), [ "act" ] = 1, [ "pos" ] = pos }
	if SERVER then
		net.Start( "xdeft_act" )
		net.WriteString( util.TableToJSON( dat ) )
		net.SendPVS( self:WorldSpaceCenter() )
		self.NextKnock = CurTime() +0.1
	else
		local po2 = self:WorldToLocal( pos )
		for k, v in ipairs( self.Fishes ) do
			if !IsValid( v ) or po2:Distance( v.xdeft_pos ) > 14 then continue end
			v.xdeft_damn = CurTime() +math.Rand( 2, 4 )
			v.xdeft_knock = po2
			v.xdeft_tar = nil
		end
	end
end

function ENT:Feed( pos ) -- 喂食
	if !isvector( pos ) then return end

	local dat = { [ "id" ] = self:EntIndex(), [ "act" ] = 2, [ "pos" ] = pos }
	if SERVER then
		net.Start( "xdeft_act" )
		net.WriteString( util.TableToJSON( dat ) )
		net.SendPVS( self:WorldSpaceCenter() )
	else
		local ent = ClientsideModel( "models/weapons/w_bugbait.mdl", RENDERGROUP_OPAQUE )
		ent:SetPos( pos )
		ent:SetAngles( AngleRand() )
		ent:SetParent( self )

		ent:SetColor( Color( 128, 128, 64 ) )
		ent:SetMaterial( "models/debug/debugwhite" )
		ent:SetModelScale( math.Rand( 0.05, 0.1 ) )

		ent:SetNoDraw( true )
		ent.xdeft_fall = math.Rand( 0.005, 0.01 )
		
		table.insert( self.Feeds, ent )
	end
end

function ENT:Bubble() -- 气泡
	local mii = self.TankData.Pos +self.TankData.Space[ 1 ]
	local maa = self.TankData.Pos +self.TankData.Space[ 2 ]
	local pos = Vector( math.Rand( mii.x, maa.x ), math.Rand( mii.y, maa.y ), mii.z )
	table.insert( self.Bubbles, { pos, math.Rand( 0.3, 0.6 ), math.Rand( 0.005, 0.015 ), CurTime() +math.Rand( 3, 6 ) } )
end

function ENT:Think()
	if SERVER then
		self:NextThink( CurTime() +0.1 )

		local ply = self:GetUser()
		if ply:IsPlayer() then
			if self:GetBroken() or !ply:Alive() or ply:GetUseEntity() != self then
				net.Start( "xdeft_close" ) net.Send( ply )
				self:SetUser( nil )
			end
		end
	else
		self:NextThink( CurTime() +0.1 )
		if FrameTime() <= 0 or self:GetBroken() then return true end

		if self.NextBub <= CurTime() then
			self.NextBub = CurTime() +math.Rand( 0.15, 0.3 )
			self:Bubble()
		end

		for k, v in ipairs( self.Fishes ) do
			if !IsValid( v ) then
				table.remove( self.Fishes, k ) continue
			end

			if !v.xdeft_knock and v.xdeft_hung < 100 then
				local tar, dis = nil, -1
				for k2, v2 in ipairs( self.Feeds ) do
					if !IsValid( v2 ) or v2.xdeft_kill then continue end
					local tap = self:WorldToLocal( v2:WorldSpaceCenter() )
					local di2 = v.xdeft_pos:Distance( tap )

					if tar == nil or di2 < dis then
						tar, dis = v2, di2
					end
				end

				if IsValid( tar ) then -- 食饵
					v.xdeft_tar = self:WorldToLocal( tar:WorldSpaceCenter() )
					if ( v.xdeft_pos:Distance( v.xdeft_tar ) <= v.xdeft_size or v.xdeft_pos:Distance( v.xdeft_tar ) <= 1 )
					and !tar.xdeft_kill then
						tar.xdeft_kill = CurTime() +0.2
						v.xdeft_hung = v.xdeft_hung +math.random( 15, 30 )
						v.xdeft_tar = nil
					end
					v.xdeft_spd = ( 1 +0.5*( v.xdeft_hung/100 ) )
				end
			end

			if !v.xdeft_tar or ( ( !isnumber( v.xdeft_next ) or v.xdeft_next <= CurTime() ) and math.random( 1, v.xdeft_damn <= CurTime() and 64 or 128 ) == 1 ) then
				v.xdeft_next = CurTime() +math.Rand( 0.25, 0.5 )
				local ran = VectorRand():GetNormalized()*math.Rand( 4, 8 )
				ran.z = math.Clamp( ran.z/4, -2, 2 )
				if v.xdeft_knock then
					if v.xdeft_damn <= CurTime() or v.xdeft_pos:Distance( v.xdeft_knock ) > 15 then
						v.xdeft_damn, v.xdeft_knock = 0, nil
					else
						local dir = ( v.xdeft_pos -v.xdeft_knock ):GetNormalized()*4
						local tar, blo = self:InBound( v.xdeft_pos +ran +dir, v.xdeft_size, true )

						v.xdeft_tar = tar
						v.xdeft_spd = ( 2 +1*( v.xdeft_hung/100 ) )
					end
				else
					local tar, blo = self:InBound( v.xdeft_pos +ran, v.xdeft_size, true )
					if !blo then
						v.xdeft_hung = math.max( 0, v.xdeft_hung -math.random( 0, 1 ) )
						v.xdeft_tar = tar
						v.xdeft_spd = ( 0.5 +0.5*( v.xdeft_hung/100 ) )*math.Rand( 0.8, 1 )
					end
				end
			end
			
			if v.xdeft_tar then
				if v.xdeft_pos:Distance( v.xdeft_tar ) <= 1 then
					v.xdeft_tar = nil
				else
					local dir = ( v.xdeft_tar -v.xdeft_pos ):GetNormalized()
					local ang = dir:Angle()
					local anp, ana = Angle( ang.pitch, 0, 0 ), Angle( 0, ang.yaw, 0 )
					anp = LerpAngle( math.min( FrameTime()*5, 1 ), v.xdeft_ang, anp )
					ana = LerpAngle( math.min( FrameTime()*2, 1 ), v.xdeft_ang, ana )

					v.xdeft_ang = Angle( anp.pitch, ana.yaw, 0 )
					v.xdeft_pos = v.xdeft_pos +v.xdeft_ang:Forward()*math.min( 1, FrameTime()*3 )*v.xdeft_spd
				end
			end

		end

		for k, v in ipairs( self.Feeds ) do
			if !IsValid( v ) then
				table.remove( self.Feeds, k ) continue
			end

			if v.xdeft_kill and v.xdeft_kill > 0 then
				local alp = math.max( 0, ( v.xdeft_kill -CurTime() )/0.2 )
				local col = v:GetColor()
				v:SetColor( Color( col.r, col.g, col.b, 255*alp ) )
				if v.xdeft_kill <= CurTime() then
					v:Remove()
				end
			else
				local pos, hit = self:BoundPos( v:GetPos() -Vector( 0, 0, v.xdeft_fall ) )
				v:SetPos( pos ) v:SetAngles( v:LocalToWorldAngles( Angle( v.xdeft_fall*16, 0, 0 ) ) )
				if hit then
					v.xdeft_kill = CurTime() +0.2
				end
			end
		end

		for k, v in ipairs( self.Bubbles ) do
			local pos, hit = self:InBound( v[ 1 ] +Vector( 0, 0, v[ 3 ] ), 0, true )
			local alp = math.Clamp( ( v[ 4 ] -CurTime() )/1, 0, 1 )
			
			if hit or alp <= 0 then
				table.remove( self.Bubbles, k )
			else
				self.Bubbles[ k ][ 1 ] = pos
			end
		end

		self:AdjustHit()
	end

	return true
end

function ENT:OnTakeDamage( dmg )
	self:TakePhysicsDamage( dmg )
	if self:GetBroken() then return end

	if dmg:GetDamage() > 1 then
		self:SetHealth( math.max( 0, self:Health() -dmg:GetDamage() ) )
		if self:Health() <= 0 then
			self:SetBroken( true )
		end
		
		sound.Play( self:GetBroken() and "Glass.Break" or "Glass.BulletImpact", self:WorldSpaceCenter() )

		if self.NextKnock <= CurTime() and !self:GetBroken() then
			if dmg:IsBulletDamage() or dmg:IsDamageType( DMG_CLUB ) or dmg:IsDamageType( DMG_SLASH ) or dmg:IsDamageType( DMG_CRUSH ) then
				local pos = dmg:GetDamagePosition() -dmg:GetDamageForce():GetNormalized()
				pos = self:InBound( pos, 0.1 )
				self:Knock( pos )
			end
		end
	end
end

function ENT:PhysicsCollide( dat, phy )
	if dat.Speed >= 30 and dat.DeltaTime > 0.2 then
		self:EmitSound( dat.Speed > 120 and "Glass.ImpactHard" or "Glass.ImpactSoft" )
		if !self:IsPlayerHolding() and dat.Speed > 240 then
			local dmg = DamageInfo()
			dmg:SetAttacker( dat.HitEntity or self )
			dmg:SetInflictor( self )
			dmg:SetDamage( math.max( dat.Speed/30 ) )
			dmg:SetDamagePosition( dat.HitPos )
			dmg:SetDamageForce( Vector( 0, 0, 1 ) )
			dmg:SetDamageType( DMG_CLUB )
			self:TakeDamageInfo( dmg )
		end
	end
end

function ENT:InBound( pos, siz, loc )
	pos = loc and pos or self:WorldToLocal( pos )
	local mii = self.TankData.Pos +self.TankData.Space[ 1 ]
	local maa = self.TankData.Pos +self.TankData.Space[ 2 ]

	if pos.x < mii.x +siz or pos.x > maa.x -siz or
	pos.y < mii.y +siz or pos.y > maa.y -siz or
	pos.z < mii.z +siz or pos.z > maa.z -siz then
		pos.x = math.Clamp( pos.x, mii.x +siz, maa.x -siz )
		pos.y = math.Clamp( pos.y, mii.y +siz, maa.y -siz )
		pos.z = math.Clamp( pos.z, mii.z +siz, maa.z -siz )
		return loc and pos or self:LocalToWorld( pos ), true
	end

	return loc and pos or self:LocalToWorld( pos ), false
end

function ENT:BoundPos( pos )
	local fdt, pos = self.TankData, self:WorldToLocal( pos )
	pos.x = math.Clamp( pos.x, fdt.Space[ 1 ].x, fdt.Space[ 2 ].x )
	pos.y = math.Clamp( pos.y, fdt.Space[ 1 ].y, fdt.Space[ 2 ].y )
	pos.z = math.Clamp( pos.z, fdt.Space[ 1 ].z, fdt.Space[ 2 ].z )
	return self:LocalToWorld( pos ), pos.z <= fdt.Space[ 1 ].z or pos.z >= fdt.Space[ 2 ].z
end

if !CLIENT then return end

function ENT:UpdateTank( dat )
	local uid_ot, uid_in = {}, {}
	for k, v in ipairs( dat ) do -- 标记新列表中的鱼
		if !istable( v ) then continue end
		uid_ot[ v.U ] = k
	end

	for k, v in ipairs( self.Fishes ) do -- 删除UID不存在的鱼
		if !IsValid( v ) then continue end

		if !uid_ot[ v.xdeft_id ] then
			v:Remove()
			continue
		else
			local d = dat[ uid_ot[ v.xdeft_id ] ]
			v:SetColor( Color( d.C.x*255, d.C.y*255, d.C.z*255 ) )
			v.xdeft_name = d.N
			v.xdeft_id = d.U
		end

		uid_in[ v.xdeft_id ] = k
	end

	for k, v in ipairs( dat ) do -- 添加新UID的鱼
		if !istable( v ) or uid_in[ v.U ] then continue end
		local dat = xdeft.getfish( v.T )
		if !istable( dat ) then continue end

		local ent = ClientsideModel( dat.Model, RENDERGROUP_OPAQUE )
		ent:SetColor( Color( v.C.x*255, v.C.y*255, v.C.z*255 ) )

		local rx = math.Rand( self.TankData.Space[ 1 ].x, self.TankData.Space[ 2 ].x )
		local ry = math.Rand( self.TankData.Space[ 1 ].y, self.TankData.Space[ 2 ].y )
		local rz = math.Rand( self.TankData.Space[ 1 ].z, self.TankData.Space[ 2 ].z )

		local pos = self:LocalToWorld( self.TankData.Pos +Vector( rx, ry, rz ) )
		pos = self:InBound( pos, dat.Size )
		local ang = Angle( 0, math.random( 0, 360 ), 0 )

		ent:SetPos( pos )
		ent:SetAngles( ang )
		ent:SetParent( self )

		ent:SetModelScale( dat.Scale )
		ent:SetNoDraw( true )

		ent.xdeft_pos 	= self:WorldToLocal( ent:WorldSpaceCenter() )
		ent.xdeft_ang 	= ang
		ent.xdeft_angf 	= dat.FixAng or Angle()

		ent.xdeft_name 	= v.N
		ent.xdeft_class = v.T
		ent.xdeft_id 	= v.U
		ent.xdeft_size 	= dat.Size
		ent.xdeft_hit 	= 0
		ent.xdeft_spd 	= 1

		ent.xdeft_hung 	= math.random( 60, 100 )
		ent.xdeft_damn 	= 0
		ent.xdeft_knock = nil

		table.insert( self.Fishes, ent )
	end

	for k, v in pairs( self.Fishes ) do
		if !IsValid( v ) then table.remove( self.Fishes, k ) end
	end
end

function ENT:OnRemove()
	for k, v in ipairs( self.Fishes ) do
		if IsValid( v ) then v:Remove() end
	end
	for k, v in ipairs( self.Feeds ) do
		if IsValid( v ) then v:Remove() end
	end
end

function ENT:AdjustHit() -- 处理碰撞
    for k, v in ipairs( self.Fishes ) do -- 边界碰撞
		if !IsValid( v ) then continue end
		local pos = v.xdeft_pos
		local siz = v.xdeft_size
		local pp, ii = self:InBound( pos, siz, true )
		v.xdeft_hit = ii

		for k2, v2 in ipairs( self.Fishes ) do -- 鱼碰撞
			if !IsValid( v2 ) or v2 == v then continue end
			local po2 = v2.xdeft_pos
			local si2 = v2.xdeft_size

			local si3 = math.max( siz, si2 )
			if po2:Distance( pos ) < si3 then
				local dir = ( po2 -pos ):GetNormalized()
				if !v.xdeft_hit then
					v.xdeft_pos = self:InBound( v.xdeft_pos -dir*si3/2, siz, true )
					v2.xdeft_pos = self:InBound( v2.xdeft_pos +dir*si3/2, si2, true )
				else
					v2.xdeft_pos = self:InBound( v2.xdeft_pos +dir*si3, si2, true )
				end
			end
		end
    end

	for k, v in ipairs( self.Fishes ) do -- 鱼移动
		if !IsValid( v ) then continue end
		if v:GetParent() != self then v:SetParent( self ) end

		local pos = LerpVector( math.min( 1, FrameTime()*10 ), v:WorldSpaceCenter(), self:LocalToWorld( v.xdeft_pos ) )
		v:SetPos( self:InBound( pos, v.xdeft_size ) +v:GetPos() -v:WorldSpaceCenter() )

		local dis = math.min( 6, v:WorldSpaceCenter():Distance( self:LocalToWorld( v.xdeft_pos ) ) )
		local ang = v.xdeft_ang
		local rot = math.sin( CurTime()*15 +v:EntIndex()*5 )
		v:SetAngles( self:LocalToWorldAngles( ang +Angle( 0, rot*3*v.xdeft_spd, rot*dis*9 ) ) )
	end
end

local BubbleMat = Material( "effects/bubble" )
local WaterMat = Material( "ft_mat/water2" )

function ENT:Draw()
	local fdt = self.TankData
	local pos = self:LocalToWorld( fdt.Pos )
	self:DrawModel()

	if self:GetBroken() then return end

	render.SetMaterial( BubbleMat )
	for k, v in ipairs( self.Bubbles ) do
		if !istable( v ) then continue end
		local alp = math.Clamp( ( v[ 4 ] -CurTime() )/1, 0, 1 )
		render.DrawSprite( self:LocalToWorld( v[ 1 ] ), v[ 2 ], v[ 2 ], Color( 255, 255, 255, 128*alp ) )
	end

	for k, v in ipairs( self.Feeds ) do
		if !IsValid( v ) then continue end
		if v:GetParent() != self then v:SetParent( self ) end
		local col = v:GetColor()
		render.SetColorModulation( col.r/255, col.g/255, col.b/255 )
		render.SetBlend( col.a/255 )
		v:DrawModel()
	end

	for k, v in ipairs( self.Fishes ) do
		if !IsValid( v ) then continue end
		local dat = xdeft.getfish( v.xdeft_class )
		if !istable( dat ) then continue end

		local col = v:GetColor()
		render.SetColorModulation( col.r/255, col.g/255, col.b/255 )
		render.SetBlend( col.a/255 )
		v:DrawModel()

		if GetConVar( "developer" ):GetInt() > 0 then
			render.DrawWireframeSphere( v:WorldSpaceCenter(), dat.Size, 8, 8, Color( 255, 255, 255, 32 ), false )

			render.SetColorMaterial()
			if v.xdeft_tar then
				render.DrawBeam( self:LocalToWorld( v.xdeft_pos ), self:LocalToWorld( v.xdeft_tar ), 0.05, 0, 1, Color( 255, 255, 255, 128 ) )
			end
			if v.xdeft_knock then
				render.DrawBeam( self:LocalToWorld( v.xdeft_pos ), self:LocalToWorld( v.xdeft_knock ), 0.05, 0, 1, Color( 255, 255, 0, 128 ) )
			end
		end
	end

	render.SetBlend( 1 )
	render.SetColorModulation( 1, 1, 1 )

	if self.Status != self:GetStatus() then
		self.Status = self:GetStatus()
		net.Start( "xdeft_info" )
		net.WriteFloat( self:EntIndex() )
		net.SendToServer()
	end
end

function ENT:DrawTranslucent()
	if self:GetBroken() or halo.RenderedEntity() == self then return end
	local dat = self.TankData
	local pos = self:LocalToWorld( dat.Pos )

	self:DrawModel()
	render.SetMaterial( WaterMat )
	render.DrawBox( pos, self:GetAngles(), dat.Water[ 1 ], dat.Water[ 2 ], Color( 255, 255, 255 ) )
	
	if IsValid( LocalPlayer() ) and self:GetUser() == LocalPlayer() then
		halo.Add( { self }, self:GetColor(), 2, 2, 1, true, true )
	end

	local alp = math.Clamp( 1 -( EyePos():DistToSqr( self:GetPos() ) )/16384, 0, 1 )
	if alp <= 0 then return end

	for k, v in ipairs( self.Fishes ) do
		if !IsValid( v ) or !v.xdeft_name or v.xdeft_name == "" then continue end

		local p1, a1 = v:WorldSpaceCenter(), v:GetAngles()
		local yy = ( p1 -EyePos() ):Angle().yaw
		local p2, a2 = LocalToWorld( Vector( 0, 0, 38 ), Angle( 0, yy -90, 90 ), p1, Angle( 0, 0, 0 ) )
		local col = v:GetColor()
		local zz = 60*( v:OBBMaxs().z -v:OBBMins().z )

		cam.Start3D2D( p2, a2, 0.01 )
			draw.SimpleTextOutlined( v.xdeft_name, "xdeft_Font5", 0, 3800 -zz,
			Color( col.r, col.g, col.b, 255*alp ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color( 0, 0, 0, 128*alp ) )
		cam.End3D2D()
	end

end
