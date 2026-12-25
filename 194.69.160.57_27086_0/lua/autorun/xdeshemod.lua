-- oink.industries
-- lua source: lua/autorun/xdeshemod.lua
--[[
	Some Handy Entities by LemonCola3424(XDE).
	All thirdparty content belongs to their respective owners
--]]

if SERVER then
	util.AddNetworkString( "xdeshe_S2C_BroadEffect" )
	util.AddNetworkString( "xdeshe_S2C_ChatMessage" )

    function xdeshe_BecomeRagdoll( tar, ppp, wel ) --变布娃娃(杀死)
		if !IsValid( tar ) then return end
		local rag = ents.Create( "prop_ragdoll" )
        rag:SetModel( tar:GetModel() )
        rag:SetPos( ppp or tar:GetPos() )
        rag:SetAngles( tar:GetAngles() )
		rag:Spawn()
        rag:SetCollisionGroup( tar:GetShouldServerRagdoll() and COLLISION_GROUP_NONE or COLLISION_GROUP_DEBRIS )
		local phy = rag:GetPhysicsObjectCount()
		if !IsValid( rag:GetPhysicsObject() ) then
            rag:Remove()
            rag = ents.Create( "prop_physics" )
            rag:SetModel( "models/props_junk/watermelon01.mdl" )
			rag:SetPos( ppp or tar:GetPos() )
            rag:SetAngles( tar:GetAngles() )
            rag:Spawn()
            rag:SetCollisionGroup( tar:GetShouldServerRagdoll() and COLLISION_GROUP_NONE or COLLISION_GROUP_DEBRIS )
            rag:GetPhysicsObject():SetVelocity( IsValid( tar:GetPhysicsObject() ) and tar:GetPhysicsObject():GetVelocity() or tar:GetVelocity() )
		elseif phy <= 1 then
            rag:Remove()
            rag = ents.Create( "prop_physics" )
            rag:SetModel( tar:GetModel() )
			rag:SetPos( ppp or tar:GetPos() )
            rag:SetAngles( tar:GetAngles() )
            rag:Spawn()
            rag:SetCollisionGroup( tar:GetShouldServerRagdoll() and COLLISION_GROUP_NONE or COLLISION_GROUP_DEBRIS )
            rag:GetPhysicsObject():SetVelocity( IsValid( tar:GetPhysicsObject() ) and tar:GetPhysicsObject():GetVelocity() or tar:GetVelocity() )
        else
            for i=0, phy -1 do
                if i < 0 then continue end
                local num = rag:GetPhysicsObjectNum( i )
                if IsValid( num ) then
                    pos, ang = tar:GetBonePosition( tar:TranslatePhysBoneToBone( i ) )
                    if pos == nil or ang == nil then continue end
                    num:SetPos( pos +( ppp and ( ppp-tar:GetPos() ) or Vector( 0, 0, 0 ) ) )
                    num:SetAngles( ang )
					num:AddGameFlag( FVPHYSICS_NO_SELF_COLLISIONS )
                end
                if wel then constraint.Weld( rag, rag, 0, i, 0 ) end
            end
            rag:GetPhysicsObject():SetVelocity( tar:GetVelocity() )
        end
		if tar:GetSkin() != nil then
			rag:SetSkin( tar:GetSkin() )
		end
		if tar:GetNumBodyGroups() != nil then
			for i=0, tar:GetNumBodyGroups() -1 do rag:SetBodygroup( i, tar:GetBodygroup( i ) ) end
		end
        rag:SetColor( tar:GetColor() )
        rag:SetMaterial( tar:GetMaterial() )
       if tar:IsPlayer() then
            tar:KillSilent()
            tar:Spectate( OBS_MODE_CHASE )
            tar:SpectateEntity( rag )
            tar:DeleteOnRemove( rag )
        else tar:Remove() end
        return rag
    end
else
	xdeshe_mats = {}
	list.Set( "ContentCategoryIcons", "Some Handy Entities", "icon16/lemon.png" )
	surface.CreateFont( "xdeshe_Font1", { font = "CSD", size = 96, weight = 1, antialias = true } )
	surface.CreateFont( "xdeshe_Font2", { font = "keifont", size = 24, weight = 1, antialias = true } )
	surface.CreateFont( "xdeshe_Font3", { font = "keifont", size = 32, weight = 1, antialias = true } )
	surface.CreateFont( "xdeshe_Font4", { font = "keifont", size = 16, weight = 1, antialias = true } )
	surface.CreateFont( "xdeshe_Font5", { font = "keifont", size = 12, weight = 1, antialias = true } )
	surface.CreateFont( "xdeshe_Font6", { font = "keifont", size = 160, weight = 1, antialias = true } )
	surface.CreateFont( "xdeshe_Font7", { font = "keifont", size = 120, weight = 1, antialias = true } )
	surface.CreateFont( "xdeshe_Font8", { font = "keifont", size = 192, weight = 1, antialias = true } )
	surface.CreateFont( "xdeshe_Font9", { font = "keifont", size = 64, weight = 1, antialias = true } )
	surface.CreateFont( "xdeshe_Font10", { font = "keifont", size = 48, weight = 1, antialias = true } )
	surface.CreateFont( "xdeshe_Font11", { font = "HalfLife2", size = 64, weight = 1, antialias = true } )
	surface.CreateFont( "xdeshe_Font12", { font = "CSD", size = 36, weight = 1, antialias = true } )

	function xdeshe_OnceMat( str ) --Material只跑一次
		if !xdeshe_mats[ str ] then xdeshe_mats[ str ] = Material( str ) end
		return xdeshe_mats[ str ]
	end
	net.Receive( "xdeshe_S2C_BroadEffect", function()
		local nam, dat = net.ReadString(), util.JSONToTable( net.ReadString() )
		if !istable( dat ) then return end
        xdeshe_BroadEffect( nam, dat, net.ReadEntity() )
    end )
	net.Receive( "xdeshe_S2C_ChatMessage", function()
		xdeshe_ChatMessage( LocalPlayer(), net.ReadString(), net.ReadString() )
	end )
end

function xdeshe_BroadEffect( nam, dat, ent ) --硬核特效过渡,很抽象
	if !isstring( nam ) or !istable( dat ) then return end
	if SERVER then
		net.Start( "xdeshe_S2C_BroadEffect" )
		net.WriteString( nam )
		net.WriteString( util.TableToJSON( dat ) )
		net.WriteEntity( IsEntity( ent ) and ent or Entity( 0 ) )
		net.Broadcast()
	else
		local eff = EffectData()
		if isangle( dat.Angles ) then eff:SetAngles( dat.Angles ) end
		if isnumber( dat.Attachment ) then eff:SetAttachment( dat.Attachment ) end
		if isnumber( dat.Color ) then eff:SetColor( dat.Color ) end
		if isnumber( dat.DamageType ) then eff:SetDamageType( dat.DamageType ) end
		if isnumber( dat.EntIndex ) then eff:SetEntIndex( dat.EntIndex ) end
		if isnumber( dat.Flags ) then eff:SetFlags( dat.Flags ) end
		if isnumber( dat.HitBox ) then eff:SetHitBox( dat.HitBox ) end
		if isnumber( dat.Magnitude ) then eff:SetMagnitude( dat.Magnitude ) end
		if isnumber( dat.Scale ) then eff:SetScale( dat.Scale ) end
		if isnumber( dat.Radius ) then eff:SetRadius( dat.Radius ) end
		if isnumber( dat.MaterialIndex ) then eff:SetMaterialIndex( dat.MaterialIndex ) end
		if isvector( dat.Normal ) then eff:SetNormal( dat.Normal ) end
		if isvector( dat.Origin ) then eff:SetOrigin( dat.Origin ) end
		if isvector( dat.Start ) then eff:SetStart( dat.Start ) end
		if isnumber( dat.SurfaceProp ) then eff:SetSurfaceProp( dat.SurfaceProp ) end
		eff:SetEntity( ent or Entity( 0 ) )
		util.Effect( nam, eff )
	end
end

function xdeshe_NoTool( ent ) --保护一个实体
	if !IsValid( ent ) then return end
	ent:SetUnFreezable( true )
	if IsValid( ent:GetPhysicsObject() ) then
		ent:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_PLAYER_PICKUP )
	end
end

function xdeshe_ChatMessage( ply, message, hintsound ) --聊天信息
	if !IsValid( ply ) then return end
	if !isstring( hintsound ) or hintsound == "" then hintsound = "!V" end
	if !isstring( message ) or message == "" then message = "!V" end
	if SERVER then
		net.Start( "xdeshe_S2C_ChatMessage" )
		net.WriteString( message )
		net.WriteString( hintsound )
		net.Send( ply )
	else
		if message != "!V" then chat.AddText( Color( 255, 255, 255 ), message ) end
		if hintsound != "!V" then surface.PlaySound( hintsound ) end
	end
end
