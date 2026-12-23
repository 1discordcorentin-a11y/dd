-- oink.industries
-- lua source: addons/zeros_oilrush/lua/zrush/sh/zrush_vfx.lua
if SERVER then
	// Animation
	util.AddNetworkString( "zrush_AnimEvent" )
	local function ServerAnim(prop,anim,speed)
		local sequence = prop:LookupSequence(anim)
		prop:SetCycle( 0 )
		prop:ResetSequence(sequence)
		prop:SetPlaybackRate(speed)
		prop:SetCycle( 0 )
	end
	function zrush_CreateAnimTable(prop,anim,speed)
		ServerAnim(prop,anim,speed)
		net.Start("zrush_AnimEvent")
		local animInfo = {}
		animInfo.anim = anim
		animInfo.speed = speed
		animInfo.parent = prop
		net.WriteTable(animInfo)
		net.SendPVS(prop:GetPos())
	end

	//Effects
	util.AddNetworkString( "zrush_FX" )
	function zrush_CreateEffectTable(effect,sound,parent,angle,position,attach)
		net.Start("zrush_FX")
		local effectInfo = {}
		effectInfo.effect = effect
		effectInfo.pos = position
		effectInfo.ang = angle
		effectInfo.parent = parent
		effectInfo.attach = attach

		effectInfo.sound = sound
		net.WriteTable(effectInfo)
		net.Broadcast()
	end

	util.AddNetworkString( "zrush_remove_FX" )
	function zrush_RemoveEffectNamed(prop,effect,sound)
		net.Start("zrush_remove_FX")
		local effectInfo = {}
		effectInfo.effect = effect
		effectInfo.parent = prop
		effectInfo.sound = sound
		net.WriteTable(effectInfo)
		net.SendPVS(prop:GetPos())
	end
end

if CLIENT then

	// Animation
	local function ClientAnim(prop,anim,speed)
		local sequence = prop:LookupSequence(anim)
		prop:SetCycle( 0 )
		prop:ResetSequence(sequence)
		prop:SetPlaybackRate(speed)
		prop:SetCycle( 0 )
	end
	net.Receive( "zrush_AnimEvent", function( len, ply )
		local animInfo = net.ReadTable()
		if(animInfo)then
			if(IsValid(animInfo.parent) && animInfo.parent ~= nil)then
				if(animInfo.anim)then
					timer.Simple(0.1,function()
						if(IsValid(animInfo.parent))then
							ClientAnim(animInfo.parent,animInfo.anim,animInfo.speed)
						end
					end)
				end
			end
		end
	end)

	// Effects
	net.Receive( "zrush_FX", function( len, ply )
		local effectInfo = net.ReadTable()
		if(effectInfo)then
			if(effectInfo.parent == nil)then return end
			if(IsValid(effectInfo.parent))then

				if(effectInfo.sound)then
					effectInfo.parent:EmitSound(effectInfo.sound)
				end

				if(effectInfo.effect)then
					if(effectInfo.attach)then
						ParticleEffectAttach( effectInfo.effect, PATTACH_POINT_FOLLOW , effectInfo.parent, effectInfo.attach )
					else
						ParticleEffect( effectInfo.effect, effectInfo.pos, effectInfo.ang, effectInfo.parent )
					end
				end
			end
		end
	end)
	net.Receive( "zrush_remove_FX", function( len, ply )
		local effectInfo = net.ReadTable()
		if(effectInfo)then
			if(effectInfo.parent == nil)then return end
			if(IsValid(effectInfo.parent))then
				if(effectInfo.sound)then
					effectInfo.parent:StopSound( effectInfo.sound )
				end
				if(effectInfo.effect)then
					effectInfo.parent:StopParticlesNamed( effectInfo.effect )
				end
			end
		end
	end)
end

