-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/ropecrank.lua
-- why u looking here D: staph, meh code is ugly
TOOL.Category = "Constraints"
TOOL.Name = "#tool.Ropecrank.listname"
TOOL.ConfigName = nil
TOOL.Command = nil


TOOL.ClientConVar[ "material" ] = "cable/cable2"
TOOL.ClientConVar[ "width" ] = "2"
TOOL.ClientConVar[ "center" ] = "1"
TOOL.ClientConVar[ "angle" ] = "0"
TOOL.ClientConVar[ "crankwidth" ] = "1.5"
TOOL.ClientConVar[ "addlength" ] = "0"
TOOL.ClientConVar[ "addrotation" ] = "0"
TOOL.ClientConVar[ "norm" ] = "0"

if CLIENT then
	language.Add("tool.Ropecrank.name","Rope - Prop Engine Roper")
	language.Add("tool.Ropecrank.listname","Rope - Prop Engine Roper")
	language.Add("tool.Ropecrank.desc", "Creates A Rope From Piston To CrankShaft, Hit Flatside Of Crankshaft" )
	language.Add("tool.Ropecrank.0", "Left Click: Select Crankshaft, flat side." )
	language.Add("tool.Ropecrank.1", "Left Click: Select Piston." )
	language.Add("tool.Ropecrank.material","Material")
	language.Add("tool.Ropecrank.center","Center")
	language.Add("tool.Ropecrank.center.help","0=hitpos | 1=center | 2=mass center")
	language.Add("tool.Ropecrank.norm","Rope Normal Direction")
	language.Add("tool.Ropecrank.norm.help","-1=negative relative dir | 0=either or | 1=positive relative dir")
	language.Add("tool.Ropecrank.angle","Rope Placement Angle")
end


local function stabilize(V)
local number=0
local vector=Vector(0,0,0)
if(math.abs(V.x)>math.abs(number))then
number=V.x
vector=Vector(number/math.abs(number),0,0)
end
if(math.abs(V.y)>math.abs(number))then
number=V.y
vector=Vector(0,number/math.abs(number),0)
end
if(math.abs(V.z)>math.abs(number))then
number=V.z
vector=Vector(0,0,number/math.abs(number))
end
return vector
end

function TOOL:LeftClick( trace )
if ( IsValid( trace.Entity ) && trace.Entity:IsPlayer() ) then return end
	if ( SERVER && !util.IsValidPhysicsObject( trace.Entity, trace.PhysicsBone ) ) then return false end
local Phys = trace.Entity:GetPhysicsObjectNum( trace.PhysicsBone )
local iNum = self:NumObjects()
if (!IsValid( trace.Entity ) ) then return false end
self:SetObject( iNum + 1, trace.Entity, trace.HitPos, Phys, trace.PhysicsBone, trace.HitNormal )
local iNum = self:NumObjects()
self:SetStage(iNum)

	
	 
if (iNum>1) then
self:SetStage(0)
	 
		-- Get client's CVars
		local material = self:GetClientInfo( "material" )
		local width = self:GetClientNumber( "width" )
		local length = self:GetClientNumber( "length" )
		local center = self:GetClientNumber( "center" )
		local CrankWidth = self:GetClientNumber( "crankwidth" )
		local AddLength = self:GetClientNumber( "addlength" )
		local N1 = self:GetClientNumber( "norm" )
		local rot = self:GetClientNumber( "angle" ) + 90
		local Ent1, Ent2 = self:GetEnt( 1 ), self:GetEnt( 2 )
		local Pos=Vector(0,0,0)
		local AddSet = self:GetClientNumber( "addrotation" )
		local newAng = AddSet + rot - 90
		if newAng>360 then newAng = newAng - 360 end
		if newAng==360 then newAng = 0 end
		
		if(center==0) then Pos=self:GetLocalPos( 2 ) end
		if(center==1) then Pos=Vector(0,0,0) end
		if(center==2) then Pos=Ent2:GetPhysicsObject():GetMassCenter() end
		
		local Norm = self:GetNormal(1)
		local Norm = Ent1:WorldToLocal(Norm+Ent1:GetPos())
		local Norm = stabilize(Norm)
		local Bone1, Bone2 = self:GetBone( 1 ), self:GetBone( 2 )
		local LPos1, LPos2 = Vector(0,0,0), Pos
		local CrankMc = Ent1:GetPhysicsObject():GetMassCenter() 
		local NormOut=(Vector(1,1,1)-Vector(math.abs(Norm.x),math.abs(Norm.y),math.abs(Norm.z)))
		local Offset = Ent1:LocalToWorld(Ent1:WorldToLocal(Ent2:LocalToWorld(LPos2))*NormOut)-Ent1:GetPos()
		local CrankRot1=Vector(0,0,0)
		
		if N1==0 then
		
		if(Norm.x==1||Norm.x==-1)then
		CrankRot1=Vector(math.cos(math.rad(rot)),math.sin(math.rad(rot)),0)*CrankWidth*Norm.x
		end
		if(Norm.y==1||Norm.y==-1)then
		CrankRot1=Vector(math.cos(math.rad(rot)),0,math.sin(math.rad(rot)))*CrankWidth*Norm.y
		end
		if(Norm.z==1||Norm.z==-1)then
		CrankRot1=Vector(math.cos(math.rad(rot)),0,math.sin(math.rad(rot)))*CrankWidth*Norm.z
		end
		
		else

		if(Norm.x==1||Norm.x==-1)then
		CrankRot1=Vector(math.cos(math.rad(rot)),math.sin(math.rad(rot)),0)*CrankWidth*math.abs(Norm.x)*N1
		end
		if(Norm.y==1||Norm.y==-1)then
		CrankRot1=Vector(math.cos(math.rad(rot)),0,math.sin(math.rad(rot)))*CrankWidth*math.abs(Norm.y)*N1
		end
		if(Norm.z==1||Norm.z==-1)then
		CrankRot1=Vector(math.cos(math.rad(rot)),0,math.sin(math.rad(rot)))*CrankWidth*math.abs(Norm.z)*N1
		end
		
		end
		
		
		
		local LPos1=Ent1:WorldToLocal(Ent2:LocalToWorld(LPos2)-Offset+CrankRot1)+CrankMc

		

local Length=((Ent2:LocalToWorld(LPos2)-Offset)-Ent2:LocalToWorld(LPos2)+CrankMc):Length()

local constraint1 = constraint.Rope( Ent1, Ent2, Bone1, Bone2,LPos1,LPos2, Length+AddLength, 0, 0, width, material, 1 )
self:GetOwner():SendLua( "GAMEMODE:AddNotify('Rope Made',NOTIFY_GENERIC,7);" )
local owner=self:GetOwner()
owner:ConCommand("ropecrank_angle "..newAng)
		undo.Create( "Rope - Ballsocket" )
			undo.AddEntity( constraint1 )
			undo.SetPlayer( owner )
		undo.Finish()
owner:AddCleanup( "constraints", constraint1 )
self:ClearObjects()	
	
end


return true
end

function TOOL:Reload( trace )

	if ( !IsValid( trace.Entity ) || trace.Entity:IsPlayer() ) then return false end
	if ( CLIENT ) then return true end
	self:SetStage(0)
	self:ClearObjects()	
	return constraint.RemoveConstraints( trace.Entity, "Rope" )

end

function TOOL:RightClick( trace )
end

function TOOL:Holster( trace )
self:ClearObjects()	
end

function TOOL.BuildCPanel(panel)
 panel:AddControl("Header", { Text = "#tool.Ropecrank.listname", Description = "ropes a piston to a engine's crankshaft" })
 
 panel:AddControl( "Slider", { Label = "#tool.Ropecrank.angle", Description = "", Command = "Ropecrank_angle",Type = "float", Min = 0, Max = 360 } )
 
 panel:AddControl( "Slider", { Label = "Crankshaft Width", Description = "", Command = "Ropecrank_crankwidth",Type = "float", Min = 0.5, Max = 12 } )
  
 panel:AddControl( "Slider", { Label = "Addlength", Description = "", Command = "Ropecrank_addlength",Type = "float", Min = 0, Max = 20 } )
 
  panel:AddControl( "Slider", { Label = "AddRotation", Description = "", Command = "Ropecrank_addrotation",Type = "float", Min = 0, Max = 180 } )
 
 panel:AddControl( "Slider", { Label = "Width", Command = "Ropecrank_width", Type = "Float", Min = 0, Max = 10 } )
 
 panel:AddControl( "Slider", { Label = "#tool.Ropecrank.center", Description = "", Command = "Ropecrank_center", Help=true,Type = "int", Min = 0, Max = 2 } )
 
 panel:AddControl( "Slider", { Label = "#tool.Ropecrank.norm", Description = "", Command = "Ropecrank_norm", Help=true,Type = "int", Min = -1, Max = 1 } )
 
 panel:AddControl( "RopeMaterial", { Label = "#tool.RopeCrank.material", ConVar = "Ropecrank_material" } )
end
 
