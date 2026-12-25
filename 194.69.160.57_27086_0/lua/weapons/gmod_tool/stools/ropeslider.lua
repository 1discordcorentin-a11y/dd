-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/ropeslider.lua
-- why u looking here D: staph, meh code is ugly
TOOL.Category = "Constraints"
TOOL.Name = "#tool.Ropeslider.listname"
TOOL.ConfigName = nil
TOOL.Command = nil

TOOL.ClientConVar[ "length" ] = "5000"
TOOL.ClientConVar[ "material" ] = "cable/cable2"
TOOL.ClientConVar[ "width" ] = "2"
TOOL.ClientConVar[ "center" ] = "1"
TOOL.ClientConVar[ "select3rd" ] = "1"
TOOL.ClientConVar[ "holster" ] = "1"
TOOL.ClientConVar[ "count" ] = "3"
if CLIENT then
	language.Add("tool.Ropeslider.name","Rope - Slider Constraint")
	language.Add("tool.Ropeslider.listname","Rope - Slider")
	language.Add("tool.Ropeslider.desc", "Slider Recreated using ropes" )
	language.Add("tool.Ropeslider.0", "Left Click: Select Base first prop." )
	language.Add("tool.Ropeslider.1", "Left Click: Select Moving second prop." )
	language.Add("tool.Ropeslider.2", "Left Click: Select third prop to determine slider angle." )
	language.Add("tool.Ropeslider.3rd", "Select Third Prop" )
	language.Add("tool.Ropeslider.3rd.help", "select a third prop for slider axis, otherwise second prop is used" )
	language.Add("tool.Ropeslider.center", "Center" )
	language.Add("tool.Ropeslider.center.help", "0=hitpos | 1=center | 2=mass center" )
	language.Add("tool.Ropeslider.material","Material")
	language.Add("tool.Ropeslider.holster","Clear Objects On Holster")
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
if (iNum==1&&!IsValid( trace.Entity ) ) then return false end
self:SetObject( iNum + 1, trace.Entity, trace.HitPos, Phys, trace.PhysicsBone, trace.HitNormal )
local iNum = self:NumObjects()
self:SetStage(iNum)
if (iNum>(1+self:GetClientNumber( "select3rd" ))) then
self:SetStage(0)

		-- Get client's CVars
		local material = self:GetClientInfo( "material" )
		local width = self:GetClientNumber( "width" )
		local length = self:GetClientNumber( "length" )
		local center = self:GetClientNumber( "center" )
		local select3rd = self:GetClientNumber( "select3rd" )
		local count = self:GetClientNumber( "count" )
		if count>8 then count=8 end
		local Ent1, Ent2, Ent3 = self:GetEnt( 1 ), self:GetEnt( 2 ), self:GetEnt( 2 )
		local Norm = self:GetNormal(2)
			if(select3rd==1)then
		Ent1, Ent2, Ent3 = self:GetEnt( 1 ), self:GetEnt( 2 ), self:GetEnt( 3 )
		Norm = self:GetNormal(3)
		end
		local Bone1, Bone2 = self:GetBone( 1 ), self:GetBone( 2 )
		local LPos1, LPos2 = self:GetLocalPos( 1 ), self:GetLocalPos( 2 )
		self:GetOwner():SendLua( "GAMEMODE:AddNotify('Rope - Slider Created',NOTIFY_GENERIC,7);" )
	if (center==1) then 
	LPos2=Vector(0,0,0)
	elseif (center==2) then
	LPos2=Ent2:GetPhysicsObject():GetMassCenter()
	end

	
	
----------------------
local Norm=Ent3:WorldToLocal(Norm+Ent3:GetPos())
Norm=stabilize(Norm)
Norm:Rotate(Angle(Norm.x,Norm.y,Norm.z)*90)
local Rotation=Angle()
Rotation:RotateAroundAxis(Vector(Norm.z,Norm.x,Norm.y),math.min(360/count,120))



local length1=0
if(select3rd==1)then
local length1=Ent2:WorldToLocal(Ent1:WorldToLocal(Ent2:LocalToWorld(LPos2)+((Ent3:LocalToWorld(Norm)-Ent3:GetPos())*length))):Length()
else 
local length1=(Ent1:WorldToLocal(Ent2:LocalToWorld(LPos2)+((Ent3:LocalToWorld(Norm)-Ent3:GetPos())*length))):Length()
end
local owner=self:GetOwner()
		undo.Create( "Rope - Slider" )
		
		for i=1,count do 
local constraint1 = constraint.Rope( Ent1, Ent2, Bone1, Bone2, Ent1:WorldToLocal(Ent2:LocalToWorld(LPos2)+((Ent3:LocalToWorld(Norm)-Ent3:GetPos())*length)),LPos2, length1, 0, 0, width, material, 1 )
Norm:Rotate(Rotation)
			undo.AddEntity( constraint1 )
end
			undo.SetPlayer( owner )
		undo.Finish()
owner:AddCleanup( "constraints", constraint1 )
owner:AddCleanup( "constraints", constraint2 )
owner:AddCleanup( "constraints", constraint3 )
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
if self:GetClientNumber( "holster" )==1 then
	self:ClearObjects()	
	end
end

function TOOL.BuildCPanel(panel)
 panel:AddControl("Header", { Text = "#tool.Ropeslider.listname", Description = "stronger version of slider, with no rotation restriction, this consists of 3 ropes, right click to reset objects" })
 
 panel:AddControl( "Slider", { Label = "Width", Command = "Ropeslider_width", Type = "Float", Min = 0, Max = 10 } )
 
 panel:AddControl( "Slider", { Label = "Length", Command = "Ropeslider_length", Type = "Float", Min = 1000, Max = 50000 } )
 
  panel:AddControl( "Slider", { Label = "RopeCount", Command = "Ropeslider_count", Type = "Int", Min = 2, Max = 8 } )
 
 panel:AddControl( "Slider", { Label = "#tool.Ropeslider.center", Description = "0=hitpos,1=center,2=mass center", Command = "Ropeslider_center", Help=true,Type = "int", Min = 0, Max = 2 } )
 
 panel:AddControl("CheckBox",{Label = "#tool.Ropeslider.3rd", Description = "select a third prop for slider axis, otherwise second prop is used",Help = true, Command = "Ropeslider_select3rd"})
 
 panel:AddControl("CheckBox",{Label = "#tool.Ropeslider.holster", Description = "", Command = "Ropeslider_holster"})
 
 panel:AddControl( "RopeMaterial", { Label = "#tool.Ropeslider.material", ConVar = "Ropeslider_material" } )
end
 
