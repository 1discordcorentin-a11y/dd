-- oink.industries
-- lua source: addons/[swep]_russian-roulette/lua/weapons/weapon_xderoulette.lua
if CLIENT then
	local lang = {}
	lang[ "zh-CN" ] = {
		[ "Weapon" ] = "俄罗斯转盘",
		[ "Purpose" ] = "本人自己的俄罗斯转盘版本.",
		[ "Instruct" ] = "左键朝自己开枪\nE+左键旋转弹巢\n右键将武器丢给别人\n按住R在弹巢里装卸一定数量的子弹\n你可以把武器丢给NPC玩\n",
		[ "LastUser" ] = "上个使用者",
		[ "Bullet" ] = "子弹数",
		[ "Loaded" ] = "已装填",
		[ "Empty" ] = "未装填",
		[ "LoadHelp" ] = "点击圆圈装卸子弹",
		[ "Author" ] = "作者",
		[ "Purpose2" ] = "目的",
		[ "Out" ] = "子弹耗尽!",
	}
	lang[ "en" ] = {
		[ "Weapon" ] = "Russian Roulette",
		[ "Purpose" ] = "My own Russian Roulette version.",
		[ "Instruct" ] = "M1 - fire the revolver at yourself\nE+M1 - spin the cylinder\nM2 - throw the revolver to others\nR - load certain amount of bullets into the loader\nYou can also play it with NPCs\n",
		[ "LastUser" ] = "Last User",
		[ "Bullet" ] = "Bullets",
		[ "Loaded" ] = "Loaded",
		[ "Empty" ] = "Empty",
		[ "LoadHelp" ] = "Click the circles to load/unload bullets",
		[ "Author" ] = "Author",
		[ "Purpose2" ] = "Purpose",
		[ "Out" ] = "Out of ammo!",
	}
	local ln, lg = GetConVar( "gmod_language" ):GetString(), "en"
	if ln != nil and istable( lang[ ln ] ) then
		lg = GetConVar( "gmod_language" ):GetString()
	end
	for holder, text in pairs( lang[ lg ] ) do
		language.Add( "xderl."..holder, text )
	end
	language.Add( "weapon_xderoulette", language.GetPhrase( "xderl.Weapon" ) )
	surface.CreateFont( "xde_Select", { font = "Halflife2", size = 128, weight = 1, antialias = true, bold = true } )
	killicon.AddFont( "weapon_xderoulette", "HL2MPTypeDeath", ".", Color( 255, 255, 255, 255 ) )
end

AddCSLuaFile()

SWEP.PrintName		= "#xderl.Weapon"
SWEP.Author 		= "LemonCola3424"
SWEP.Purpose 		= "#xderl.Purpose"
SWEP.Instructions	= "#xderl.Instruct"
SWEP.Category 		= "Other"
SWEP.ViewModelFOV	= 54
SWEP.ViewModelFlip	= false
SWEP.ViewModel		= "models/weapons/c_357.mdl"
SWEP.WorldModel		= "models/weapons/w_357.mdl"
SWEP.Spawnable		= true
SWEP.AdminOnly		= false
SWEP.Primary.ClipSize		= 6
SWEP.Primary.DefaultClip	= 6
SWEP.Primary.Automatic		= false
SWEP.Primary.Ammo			= "None"
SWEP.Secondary.ClipSize		= -1
SWEP.Secondary.DefaultClip	= -1
SWEP.Secondary.Automatic	= false
SWEP.Secondary.Ammo			= "None"
SWEP.Weight					= 0
SWEP.AutoSwitchTo			= false
SWEP.AutoSwitchFrom			= false
SWEP.BulletPool 			= { 0, 0, 0, 0, 0, 0 }
SWEP.BulletOn 				= 1
SWEP.ReloadOnce 			= false

function XDERL_Name( ent )
	if !IsValid( ent ) or ( !ent:IsPlayer() and !ent:IsNPC() ) then return "None" end
	if ent:IsPlayer() then return ent:Nick() end
	local exp = string.Explode( "_", ent:GetClass() )
	for k, v in pairs( exp ) do
		if k == 1 and v == "npc" then
			exp[ k ] = ""
			continue
		end
		local str = exp[ k ]
		if string.len( str ) == 1 then
			exp[ k ] = string.upper( str )
			continue
		end
		exp[ k ] = string.upper( string.Left( str, 1 ) )..string.Right( str, string.len( str ) -1 )
	end
	return table.concat( exp, " " )
end

if CLIENT then
	SWEP.Slot				= 1
	SWEP.SlotPos			= 10
	SWEP.DrawAmmo			= false
	SWEP.DrawCrosshair		= false
	SWEP.UseHands           = true
	SWEP.SwayScale			= 1
	SWEP.BobScale			= 1
	SWEP.BounceWeaponIcon	= false
	SWEP.LerpEffect 		= 0
	SWEP.CLBullet 			= 0
	function SWEP:DrawWeaponSelection( x, y, wide, tall, alpha )
		local col, ler = Color( 255, 255, 255 ), 0
		if IsValid( self ) and self.GetXDE_Bullet and self.GetXDE_Loaded then
			if self:GetXDE_Loaded() <= 0 then
				col = Color( 0, 255, 0 )
			else
				col = Color( 255, 255*( self:GetXDE_Bullet()/6 ), 0 )
				ler = ( 1 -self:GetXDE_Bullet()/6 )*4
			end
		end
		draw.Text( {
			text = "e",
			pos = { x +wide/2 +math.sin( CurTime()*75 )*ler, y +tall/2 +math.cos( CurTime()*75 )*ler },
			font = "xde_Select",
			xalign = TEXT_ALIGN_CENTER,
			yalign = TEXT_ALIGN_CENTER,
			color = col
		} )
		y = y+10  x = x+10  wide = wide-20 self:PrintWeaponInfo( x+wide+20, y +tall*0.95, alpha )
	end
	local Mat = Material( "gui/gradient_up" )
	function SWEP:PrintWeaponInfo( x, y, alpha )
		if self.InfoMarkup == nil then
			local str, title_color, text_color = "", "<color=255,255,255,255>", "<color=200,200,200,255>"
			str = "<font=TargetID>"
			if ( self.Author != "" ) then str = str..title_color..language.GetPhrase( "xderl.Author" )..": </color>"..text_color..self.Author.."</color>\n" end
			if ( self.Purpose != "" ) then str = str..title_color..language.GetPhrase( "xderl.Purpose2" )..": </color>"..text_color..language.GetPhrase( self.Purpose ).."</color>\n" end
			if ( self.Instructions != "" ) then str = str..title_color.."\n</color>"..text_color..language.GetPhrase( self.Instructions ).."</color>\n" end
			if IsValid( self ) and IsEntity( self ) then
				str = str..title_color..language.GetPhrase( "xderl.LastUser" )..":</color> \t"..text_color..XDERL_Name( self:GetXDE_LastOwner() ).."</color>\n"
				str = str..title_color..language.GetPhrase( "xderl.Bullet" )..":</color> \t"..text_color..self:GetXDE_Bullet().." / 6</color>\n"
				str = str..title_color..language.GetPhrase( "xderl.Loaded" )..":</color> \t"..text_color..self:GetXDE_Loaded().."</color>\n"
			end
			self.InfoMarkup = markup.Parse( str, 350 )
		end
		local xx, yy, ww, hh = x-6, y-6, 362, self.InfoMarkup:GetHeight() +24
		draw.RoundedBox( 0, xx, yy, ww, hh, Color( 100, 100, 100, 255, alpha ) )
		surface.SetDrawColor( 55, 55, 55, 255 )
		surface.SetMaterial( Mat )
		surface.DrawTexturedRect( xx, yy, ww, hh )
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.DrawOutlinedRect( xx, yy, ww, hh, 2 )
		surface.SetDrawColor( 0, 0, 0, 255 )
		surface.DrawOutlinedRect( xx, yy, ww, hh, 1 )
		self.InfoMarkup:Draw( x + 5, y + 5, nil, nil, alpha )
		self.InfoMarkup = nil
	end 
	function SWEP:DrawHUD()
		local own = LocalPlayer()
		if !IsValid( own ) or !own:Alive() then return end
		if GetConVar( "cl_drawhud" ):GetInt() <= 0 or IsValid( XDERLMENU ) then self.LerpEffect = 0 return end
		self.LerpEffect = Lerp( 0.2, self.LerpEffect, 1 )
		local tr = util.TraceLine( { start = own:EyePos(), endpos = own:EyePos() +own:GetAimVector()*32, filter = own, mask = MASK_SHOT } )
		local scr = tr.HitPos:ToScreen()  local xx, yy = math.Round( scr.x ), math.Round( scr.y )
		local function FullCircle( x, y, radius, seg, col, alp )
			local cir = {}
			table.insert( cir, { x = x, y = y, u = 0.5, v = 0.5 } )
			for i = 0, seg do
				local a = math.rad( ( i/seg )*-360 )
				table.insert( cir, { x = x +math.sin( a )*radius, y = y +math.cos( a )*radius, u = math.sin( a )/2 +0.5, v = math.cos( a )/2 +0.5 } )
			end
			local a = math.rad( 0 )
			table.insert( cir, { x = x +math.sin( a )*radius, y = y +math.cos( a )*radius, u = math.sin( a )/2 +0.5, v = math.cos( a )/2 +0.5 } )
			draw.NoTexture()
			surface.SetDrawColor( Color( col.r, col.g, col.b, alp ) )
			surface.DrawPoly( cir )
		end
		local per, num = self.LerpEffect, self:GetXDE_Bullet()
		local ler = 0.5 +0.5*( self:GetXDE_StartFire() > 0 and math.Clamp( ( self:GetXDE_StartFire() -CurTime() )/0.5, 0, 1 ) or 1 )
		if num <= 0 then
			local shi = math.abs( math.sin( CurTime()*5 ) )*255
			draw.TextShadow( {
				text = language.GetPhrase( "xderl.Out" ),
				pos = { xx, yy +128*per },
				font = "ScoreboardDefault",
				xalign = TEXT_ALIGN_CENTER,
				yalign = TEXT_ALIGN_CENTER,
				color = Color( 255, shi, shi, per*255 )
			}, 1, per*255 )
		else
			draw.TextShadow( {
				text = language.GetPhrase( "xderl.LastUser" )..": "..XDERL_Name( self:GetXDE_LastOwner() ),
				pos = { xx, yy +78*per -40 +ler*80 },
				font = "ScoreboardDefault",
				xalign = TEXT_ALIGN_CENTER,
				yalign = TEXT_ALIGN_CENTER,
				color = Color( 255, 255, 255, per*255 )
			}, 1, per*255 )
			draw.TextShadow( {
				text = language.GetPhrase( "xderl.Loaded" )..": "..self:GetXDE_Loaded(),
				pos = { xx, yy +108*per -40 +ler*80 },
				font = "ScoreboardDefault",
				xalign = TEXT_ALIGN_CENTER,
				yalign = TEXT_ALIGN_CENTER,
				color = Color( 255, 255, 255, per*255 )
			}, 1, per*255 )
			for i=1, num do
				local ext = per*math.pi*8 +( ler-1 )*4
				local col = ( self:GetXDE_Loaded() <= 0 and Color( 0, 255, 0 ) or Color( 255, ( num/6 )*255, 0 ) )
				FullCircle( math.sin( ext +i*math.pi/(num/2) )*60*ler*per +xx, math.cos( ext +i*math.pi/(num/2) )*60*ler*per +yy, 22*ler, 16, Color( 0, 0, 0 ), per*255 )
				FullCircle( math.sin( ext +i*math.pi/(num/2) )*60*ler*per +xx, math.cos( ext +i*math.pi/(num/2) )*60*ler*per +yy, 20*ler, 16, Color( 255, 255, 255 ), per*255 )
				FullCircle( math.sin( ext +i*math.pi/(num/2) )*60*ler*per +xx, math.cos( ext +i*math.pi/(num/2) )*60*ler*per +yy, 18*ler, 16, Color( 0, 0, 0 ), per*255 )
				FullCircle( math.sin( ext +i*math.pi/(num/2) )*60*ler*per +xx, math.cos( ext +i*math.pi/(num/2) )*60*ler*per +yy, 17*ler, 16, col, per*255 )
			end
		end
	end
end
function SWEP:SetupDataTables()
	self:NetworkVar( "Entity", 0, "XDE_LastOwner" )
	self:NetworkVar( "Int", 0, "XDE_Bullet" )
	self:NetworkVar( "Int", 1, "XDE_Loaded" )
	self:NetworkVar( "Float", 0, "XDE_StartFire" )
end
function SWEP:Initialize()
	self:SetHoldType( "revolver" )
end
function SWEP:OnDrop() self:Remove() end
function SWEP:Deploy() local own = self.Owner
	self:SetHoldType( "revolver" )
	if CLIENT then
		self.CLBullet = self:GetXDE_Bullet()
		self.LerpEffect = 0
	else
		self.ReloadOnce = false
	end
	self:SetNextPrimaryFire( CurTime() +0.25 )
	return true
end
function SWEP:PrimaryAttack() local own = self.Owner
	if !IsValid( own ) or self:GetXDE_StartFire() > 0 then return end
	if self:GetNextPrimaryFire() > CurTime() then return end
	if own:IsPlayer() and own:KeyDown( IN_USE ) then
		if SERVER then
			local vm = own:GetViewModel()
			vm:SendViewModelMatchingSequence( vm:LookupSequence( "draw" ) )
			vm:SetPlaybackRate( 1 )
			self:SetXDE_Bullet( 6 )
			self.BulletOn = math.random( 1, 6 )
			net.Start( "NET_xderl_Spin" )
			net.Send( own )
			sound.Play( "Weapon_357.Spin", self:GetPos() )
		end
		self:SetNextPrimaryFire( CurTime() +0.5 )
		return
	end
	if self:GetXDE_Bullet() <= 0 then
		self:SetNextPrimaryFire( CurTime() +0.1 )
		self:EmitSound( "Weapon_Pistol.Empty" )
		return
	end
	if SERVER and own:IsPlayer() then
		local vm = own:GetViewModel()
		vm:SendViewModelMatchingSequence( vm:LookupSequence( "holster" ) )
		vm:SetPlaybackRate( 1 )
	end
	self:SetHoldType( "camera" )
	self:SetXDE_StartFire( CurTime() +0.5 )
	self:SetNextPrimaryFire( CurTime() +0.5 )
end
function SWEP:SecondaryAttack() local own = self.Owner
	if !IsValid( own ) then return end
	if self:GetNextPrimaryFire() > CurTime() then return end
	if own:IsPlayer() and !own:CheckLimit( "sents" ) then return end
	self:SetNextPrimaryFire( CurTime() +1 )
	if CLIENT then return end
	sound.Play( "Weapon_Crowbar.Single", self:GetPos() )
	own.XDE_Clicked = nil
	local ent = ents.Create( "sent_xderoulette" )
	ent:SetPos( own:EyePos() )
	ent:SetAngles( own:EyeAngles() )
	ent:SetOwner( own )
	if NADMOD then NADMOD.PlayerMakePropOwner( own, ent ) end
	ent:Spawn()
	ent:Activate()
	ent:GetPhysicsObject():SetVelocity( own:EyeAngles():Forward()*250 )
	ent:SetXDE_Bullet( self:GetXDE_Bullet() )
	ent:SetXDE_LastOwner( own )
	ent:SetXDE_Loaded( self:GetXDE_Loaded() )
	ent.BulletOn = self.BulletOn
	ent.BulletPool = self.BulletPool
	if own:IsPlayer() then
		own:StripWeapon( self:GetClass() )
		own:AddCount( "sents", ent )
		undo.Create( "#xderl.Weapon" )
		undo.AddEntity( ent )
		undo.SetPlayer( own )
		undo.Finish()
	else
		self:Remove()
		if isstring( own.XDE_LastWeapon ) then
			own:Give( own.XDE_LastWeapon )
			own.XDE_LastWeapon = nil
		end
	end
end
function SWEP:Reload() local own = self.Owner
	if !IsValid( own ) or !own:IsPlayer() or self.ReloadOnce then return end
	if self:GetNextPrimaryFire() > CurTime() then return end
	if SERVER then
		net.Start( "NET_xderl_Menu" )
		net.WriteString( util.TableToJSON( self.BulletPool ) )
		net.Send( own )
		self:SetHoldType( "passive" )
		local vm = own:GetViewModel()
		vm:SendViewModelMatchingSequence( vm:LookupSequence( "idletolow" ) )
		vm:SetPlaybackRate( 1 )
		sound.Play( "Weapon_357.OpenLoader", self:GetPos() )
	end
	self.ReloadOnce = true
	self:SetNextPrimaryFire( CurTime() +0.5 )
end
function SWEP:OnDuplicated() SafeRemoveEntity( self ) end
function SWEP:OnRestore() if !IsValid( self.Owner ) and SERVER then SafeRemoveEntity( self ) end end
function SWEP:Think() local own = self.Owner
	if !IsValid( own ) then return end local yes = false
	if own:IsPlayer() and !own:KeyDown( IN_RELOAD ) and self:GetNextPrimaryFire() <= CurTime() then
		self.ReloadOnce = false
	end
	if self:GetXDE_StartFire() > 0 and self:GetXDE_StartFire() <= CurTime() then
		if SERVER and own:IsPlayer() then
			local vm = own:GetViewModel()
			vm:SendViewModelMatchingSequence( vm:LookupSequence( "draw" ) )
			vm:SetPlaybackRate( 1 )
		end
		if CLIENT then self.LerpEffect = 0 else
			self:SetXDE_Bullet( self:GetXDE_Bullet() -1 )
			local bo = self.BulletOn
			if self.BulletPool[ bo ] == 1 then
				self.BulletPool[ bo ] = 0
				sound.Play( "Weapon_357.Single", self:GetPos() )
				own:SetHealth( 0 )
				for i=1, 8 do
					local dmg = DamageInfo()
					dmg:SetDamage( own:Health()*10 )
					dmg:SetAttacker( IsValid( self:GetXDE_LastOwner() ) and self:GetXDE_LastOwner() or self )
					dmg:SetInflictor( self )
					dmg:SetDamageType( bit.bor( DMG_AIRBOAT, DMG_BLAST ) )
					dmg:SetDamageForce( -own:GetAngles():Right()*5000 )
					dmg:SetDamagePosition( own:EyePos() )
					own:TakeDamageInfo( dmg )
				end
				local exp = ents.Create( "env_explosion" )
				exp:SetPos( own:EyePos() )
				exp:SetKeyValue( "SpawnFlags", 1 +4 +8 +16 +32 +64 +256 +512 )
				exp:Spawn()
				exp:Fire( "Explode" )
				if own:IsPlayer() and own:Alive() then own:Kill() end
				yes = true
				self:SetXDE_Loaded( self:GetXDE_Loaded() -1 )
			else
				sound.Play( "Weapon_Pistol.Empty", self:GetPos() )
			end
		end
		self:SetHoldType( "revolver" )
		self.BulletOn = ( self.BulletOn == 6 and 1 or self.BulletOn +1 )
		self:SetXDE_StartFire( 0 )
		if yes then
			local ent = ents.Create( "sent_xderoulette" )
			ent:SetPos( own:EyePos() )
			ent:SetAngles( own:EyeAngles() )
			ent:SetOwner( own )
			if NADMOD then NADMOD.PlayerMakePropOwner( own, ent ) end
			ent:Spawn()
			ent:Activate()
			ent:GetPhysicsObject():Wake()
			ent:SetXDE_Bullet( self:GetXDE_Bullet() )
			ent:SetXDE_Loaded( self:GetXDE_Loaded() )
			ent.BulletOn = self.BulletOn
			ent.BulletPool = self.BulletPool
			if own:IsPlayer() then
				own:StripWeapon( self:GetClass() )
				own:AddCount( "sents", ent )
				undo.Create( "#xderl.Weapon" )
				undo.AddEntity( ent )
				undo.SetPlayer( own )
				undo.Finish()
			else
				self:Remove()
				if isstring( own.XDE_LastWeapon ) then
					own.XDE_LastWeapon = nil
				end
			end
		end
	end
	self:NextThink( CurTime() +0.1 )
	return true
end
function SWEP:Holster()
	if CLIENT then
		self.LerpEffect = 0
		self.CLBullet = self:GetXDE_Bullet()
	else
		self.ReloadOnce = false
	end
	return true
end

if SERVER then
	util.AddNetworkString( "NET_xdedl_SendData" )
	util.AddNetworkString( "NET_xderl_Menu" )
	util.AddNetworkString( "NET_xderl_Spin" )

	net.Receive( "NET_xdedl_SendData", function( len, ply )
		if len <= 0 or !IsValid( ply ) or !IsValid( ply:GetActiveWeapon() ) or ply:GetActiveWeapon():GetClass() != "weapon_xderoulette" then return end
		if isnumber( ply.xderl_Cool ) and ply.xderl_Cool > CurTime() then return end
		local tab = util.JSONToTable( net.ReadString() )
		ply.xderl_Cool = CurTime() +0.25
		if !istable( tab ) or #tab != 6 then return end
		local loa = 0
		for k, v in pairs( tab ) do
			if v != 0 and v != 1 then return end
			loa = loa +v
		end
		local wep = ply:GetActiveWeapon()
		wep:SetXDE_Bullet( 6 )
		wep:SetXDE_Loaded( loa )
		wep.BulletPool = tab
		wep.BulletOn = math.random( 1, 6 )
		wep:SetNextPrimaryFire( CurTime() +0.5 )
		wep:SetHoldType( "revolver" )
		local vm = ply:GetViewModel()
		vm:SendViewModelMatchingSequence( vm:LookupSequence( "draw" ) )
		vm:SetPlaybackRate( 1 )
		sound.Play( "Weapon_357.Spin", wep:GetPos() )
	end )
end
if CLIENT then
	if IsValid( XDERLMENU ) then XDERLMENU:Remove() end
	net.Receive( "NET_xderl_Menu", function()
		local tab = util.JSONToTable( net.ReadString() )
		if IsValid( XDERLMENU ) then return end
		XDERLMENU = vgui.Create( "DFrame" )  local pan = XDERLMENU
		pan:SetSize( 400, 400 )
		pan:Center()
		pan:MakePopup()
		pan:SetBackgroundBlur( true )
		pan:ShowCloseButton( false )
		pan:SetTitle( "" )
		pan.N_Close = CurTime() +0.5
		pan.N_Lerp = 0
		pan.T_Bullets = tab
		pan.T_Hover1 = { false, false, false, false, false }
		pan.T_Hover2 = { 0, 0, 0, 0, 0, 0 }
		pan:SetPaintShadow( true )
		local function FullCircle( x, y, radius, seg, col, alp )
			local cir = {}
			table.insert( cir, { x = x, y = y, u = 0.5, v = 0.5 } )
			for i = 0, seg do
				local a = math.rad( ( i/seg )*-360 )
				table.insert( cir, { x = x +math.sin( a )*radius, y = y +math.cos( a )*radius, u = math.sin( a )/2 +0.5, v = math.cos( a )/2 +0.5 } )
			end
			local a = math.rad( 0 )
			table.insert( cir, { x = x +math.sin( a )*radius, y = y +math.cos( a )*radius, u = math.sin( a )/2 +0.5, v = math.cos( a )/2 +0.5 } )
			draw.NoTexture()
			surface.SetDrawColor( Color( col.r, col.g, col.b, alp ) )
			surface.DrawPoly( cir )
		end
		function pan:Paint( w, h )
			pan.N_Lerp = Lerp( 0.2, pan.N_Lerp, 1 )
			local x, y = pan:GetPos()
			local xx, yy, per, ext = w/2, h/2, pan.N_Lerp, 0
			for i=1, 6 do
				pan.T_Hover2[ i ] = Lerp( 0.2, pan.T_Hover2[ i ], pan.T_Hover1[ i ] and 1 or 0 )
				local yes, xxx = ( pan.T_Bullets[ i ] == 1 ), ( pan.T_Hover2[ i ] +1 )
				local col = Color( 125*xxx, ( yes and 0 or 125 )*xxx, ( yes and 0 or 125 )*xxx )
				FullCircle( math.sin( ext +i*math.pi/(6/2) )*60*per +xx, math.cos( ext +i*math.pi/(6/2) )*60*per +yy, 22, 16, Color( 0, 0, 0 ), per*255 )
				FullCircle( math.sin( ext +i*math.pi/(6/2) )*60*per +xx, math.cos( ext +i*math.pi/(6/2) )*60*per +yy, 20, 16, Color( 255, 255, 255 ), per*255 )
				FullCircle( math.sin( ext +i*math.pi/(6/2) )*60*per +xx, math.cos( ext +i*math.pi/(6/2) )*60*per +yy, 18, 16, Color( 0, 0, 0 ), per*255 )
				FullCircle( math.sin( ext +i*math.pi/(6/2) )*60*per +xx, math.cos( ext +i*math.pi/(6/2) )*60*per +yy, 17, 16, col, per*255 )
			end
			draw.TextShadow( {
				text = language.GetPhrase( "xderl.LoadHelp" ),
				pos = { xx, yy +128*per },
				font = "ScoreboardDefault",
				xalign = TEXT_ALIGN_CENTER,
				yalign = TEXT_ALIGN_CENTER,
				color = Color( 255, 255, 255, per*255 )
			}, 1, per*255 )
		end
		for i=1, 6 do
			local but = pan:Add( "DButton" )
			but:SetPos( math.sin( i*math.pi/3 )*60 +180, math.cos( i*math.pi/3 )*60 +180 )
			but:SetSize( 40, 40 )
			but:SetText( "" )
			but:SetToolTip( language.GetPhrase( "xderl."..( pan.T_Bullets[ i ] == 1 and "Loaded" or "Empty" ) ) )
			function but:Paint( w, h ) end
			function but:OnCursorEntered() pan.T_Hover1[ i ] = true end
			function but:OnCursorExited() pan.T_Hover1[ i ] = false end
			function but:DoClick()
				pan.T_Hover2[ i ] = -1
				surface.PlaySound( pan.T_Bullets[ i ] == 0 and ")weapons/shotgun/shotgun_reload1.wav" or ")weapons/shotgun/shotgun_reload3.wav" )
				pan.T_Bullets[ i ] = ( pan.T_Bullets[ i ] == 0 and 1 or 0 )
				but:SetToolTip( language.GetPhrase( "xderl."..( pan.T_Bullets[ i ] == 1 and "Loaded" or "Empty" ) ) )
				pan.N_Close = CurTime() +0.5
			end
		end
		function pan:Think()
			local ply = LocalPlayer()
			if ( !IsValid( ply ) or !input.IsButtonDown( KEY_R ) ) and pan.N_Close <= CurTime() then
				net.Start( "NET_xdedl_SendData" )
				net.WriteString( util.TableToJSON( pan.T_Bullets ) )
				net.SendToServer()
				pan:Remove()
			end
		end
	end )
	net.Receive( "NET_xderl_Spin", function()
		local ply = LocalPlayer()
		if IsValid( ply ) and IsValid( ply:GetActiveWeapon() ) and ply:GetActiveWeapon():GetClass() == "weapon_xderoulette" then
			ply:GetActiveWeapon().LerpEffect = 0
		end
	end )
end

local ENT = {}
ENT.RenderGroup 	= RENDERGROUP_BOTH
ENT.PrintName 		= "Russian Roulette"
ENT.Base 			= "base_gmodentity"
ENT.Spawnable 		= false
ENT.XDE_Delay 		= 0
ENT.XDE_Used 		= false
ENT.XDE_BulletPool 	= { 0, 0, 0, 0, 0, 0 }
ENT.BulletOn 		= 1

function ENT:SetupDataTables()
	self:NetworkVar( "Int", 0, "XDE_Bullet" )
	self:NetworkVar( "Int", 1, "XDE_Loaded" )
	self:NetworkVar( "Entity", 0, "XDE_LastOwner" )
end
function ENT:Initialize()
	if !SERVER then return end
	self:SetModel( "models/weapons/w_357.mdl" )
	self:PhysicsInit( SOLID_VPHYSICS )
	self:SetMoveType( MOVETYPE_VPHYSICS )
	self:SetCollisionGroup( COLLISION_GROUP_WEAPON )
	self:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_IMPACT_DMG )
	self:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_NPC_IMPACT_DMG )
	self:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_PLAYER_PICKUP )
	self:SetUseType( SIMPLE_USE )
	self:SetTrigger( true )
	self:UseTriggerBounds( true, 24 )
	SafeRemoveEntityDelayed( self, 30 )
	self.XDE_Delay = CurTime() +0.5
end
function ENT:PhysicsCollide( dat, phy )
	if dat.Speed >= 60 and dat.DeltaTime > 0.2 then
		self:EmitSound( dat.Speed >= 300 and "weapon.ImpactHard" or "weapon.ImpactSoft" )
	end
end
function ENT:OnTakeDamage( dmg )
	if dmg:GetDamage() <= 0 then return end
	self:TakePhysicsDamage( dmg )
end
function ENT:Use( ent )
	if !IsValid( ent ) or !ent:IsPlayer() or self.XDE_Used or self:IsPlayerHolding() then return end
	ent:PickupObject( self )
end
function SWEP:GetCapabilities() return nil end
function ENT:Touch( ent )
	if !IsValid( ent ) or ( !ent:IsNPC() and !ent:IsPlayer() ) or self.XDE_Used then return end
	if self.XDE_Delay > CurTime() and ent == self:GetXDE_LastOwner() then return end
	if ent:IsPlayer() and ent:HasWeapon( "weapon_xderoulette" ) then return end
	if ent:IsNPC() and IsValid( ent:GetActiveWeapon() ) and ent:GetActiveWeapon():GetClass() == "weapon_xderoulette" then return end
	if ent:IsNPC() and IsValid( ent:GetActiveWeapon() ) then ent.XDE_LastWeapon = ent:GetActiveWeapon():GetClass() end
	ent:Give( "weapon_xderoulette" ) local wep = ent:GetWeapon( "weapon_xderoulette" )
	if IsValid( wep ) then
		wep.BulletPool = self.BulletPool
		wep.BulletOn = self.BulletOn
		wep:SetXDE_LastOwner( self:GetXDE_LastOwner() )
		wep:SetXDE_Bullet( self:GetXDE_Bullet() )
		wep:SetXDE_Loaded( self:GetXDE_Loaded() )
		self.XDE_Used = true
		self:Remove()
		if ent:IsNPC() then
			local tname = "["..ent:EntIndex().."]xderl_npctk"
			timer.Create( tname, 0.1, 0, function()
				if !IsValid( ent ) or !ent:IsNPC() or !IsValid( ent:GetActiveWeapon() ) or ent:GetActiveWeapon():GetClass() != "weapon_xderoulette" then
					timer.Remove( tname )
					return
				end
				local wep = ent:GetActiveWeapon()
				if !isnumber( ent.XDE_NPCTK ) then
					ent.XDE_NPCTK = CurTime() +0.5
				elseif ent.XDE_NPCTK <= CurTime() then
					if wep:GetXDE_Bullet() <= 0 or wep:GetXDE_Loaded() <= 0 or wep:GetXDE_Loaded() >= 6 then
						ent.XDE_NPCTK = CurTime() +math.Rand( 1, 2 )
						wep:SetXDE_Bullet( 6 )
						wep:SetXDE_Loaded( 1 )
						wep.BulletOn = math.random( 1, 6 )
						wep.BulletPool = { 0, 0, 0, 0, 0, 0 }
						wep.BulletPool[ math.random( 1, 6 ) ] = 1
						wep:EmitSound( "Weapon_357.Spin" )
						ent:ClearSchedule()
						return
					elseif ent.XDE_NPCTK <= CurTime() then
						ent.XDE_NPCTK = CurTime() +math.Rand( 0.6, 1 )
						if ( math.random( 1, 2 ) == 1 or !ent.XDE_Clicked ) and IsValid( wep:GetXDE_LastOwner() ) and wep:GetXDE_LastOwner() != ent then
							if ent.XDE_Clicked and wep:GetXDE_Loaded() >= wep:GetXDE_Bullet() then
								wep:SecondaryAttack()
								ent.XDE_Clicked = nil
								timer.Remove( tname )
								return
							else
								wep:PrimaryAttack()
								ent.XDE_Clicked = true
								ent:ClearSchedule()
								return
							end
						else
							wep:SecondaryAttack()
							ent.XDE_Clicked = nil
							timer.Remove( tname )
							return
						end
					end
				end
				wep:Think()
			end )
		end
	end
end
function ENT:Think()
	if SERVER then return end
	self:NextThink( CurTime() +0.1 )
	if self:BeingLookedAtByLocalPlayer() then
		halo.Add( { self }, Color( 255, 255*( self:GetXDE_Bullet()/6 ), 0 ), 1, 1, 1 )
		local text = language.GetPhrase( "xderl.Weapon" ).."\n"..language.GetPhrase( "xderl.LastUser" )..": "
		..XDERL_Name( self:GetXDE_LastOwner() ).."\n"..language.GetPhrase( "xderl.Bullet" )
		..": "..self:GetXDE_Bullet().." / 6\n"..language.GetPhrase( "xderl.Loaded" )..": "..self:GetXDE_Loaded()
		AddWorldTip( self:EntIndex(), text, 0.5, self:GetPos(), self )
	end
	return true
end
function ENT:OnDuplicated() SafeRemoveEntity( self ) end
function ENT:OnRestore() if SERVER then SafeRemoveEntity( self ) end end

scripted_ents.Register( ENT, "sent_xderoulette" )
