-- oink.industries
-- lua source: @marnal_caesar/cl_himars_panel.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
local W,H=768,588
local scale=11.6*1.12/W
local modelPath="models/marnal/vehicules/mrp/ba18ceb4f103064497041dca.mdl"
local consoleModel
local Panel={Width=W,Height=H,Scale=scale,Model=modelPath}
local glow=Material("sprites/light_glow02_add")
local lamps={
pwr={y=4.44,color=Color(94,255,116)}, gps={y=3.08,color=Color(94,255,116)},
llm={y=1.72,color=Color(255,184,50)}, fault={y=.36,color=Color(255,72,54)}
}
for name,lamp in pairs(lamps) do
for _,on in ipairs({false,true}) do
lamp[on and "on" or "off"]=CreateMaterial("marnal_console_lamp_"..name..tostring(on),"VertexLitGeneric",{
["$basetexture"]="marnal_caesar/himars_console_led_"..name,["$model"]="1",
["$selfillum"]=on and "1" or "0",["$color2"]=on and "[1 1 1]" or "[.12 .12 .12]",
["$phong"]="1",["$phongboost"]=".2",["$phongexponent"]="48"
})
end
end
local function keyDepth(s,button)
local age=RealTime()-(s and s.pressed and s.pressed[button] or 0)
return age<.17 and .16*math.sin(math.pi*math.Clamp(age/.17,0,1)) or 0
end
function Panel.Draw(origin,angle,s,options)
if not IsValid(consoleModel) then
consoleModel=ClientsideModel(MarnalPackChemins.Model(modelPath),RENDERGROUP_OPAQUE)
if not IsValid(consoleModel) then return end
consoleModel:SetNoDraw(true)
consoleModel.MarnalKeys={}
consoleModel.MarnalSlots={}
for i,path in ipairs(consoleModel:GetMaterials()) do
local name=path:match("himars_console_led_(%w+)")
if name and lamps[name] then consoleModel.MarnalSlots[name]=i-1 end
if path:find("himars_screen",1,true) then consoleModel.MarnalScreen=i-1 end
end
end
consoleModel:SetPos(origin)
local modelAngle=Angle(angle.p,angle.y,angle.r)
modelAngle:RotateAroundAxis(angle:Up(),-90)
consoleModel:SetAngles(modelAngle)
local function bone(name)
if consoleModel.MarnalKeys[name]==nil then consoleModel.MarnalKeys[name]=consoleModel:LookupBone(name) or false end
return consoleModel.MarnalKeys[name]
end
local tone=options.tone
local waiting=options.power and tone.r>200 and tone.g>150
local fault=options.power and tone.r>200 and tone.g<150
local enabled={pwr=options.power,gps=options.power,llm=waiting,fault=fault}
for _,button in ipairs(options.buttons) do
local id=bone(button.bone)
if id and not button.toggle then consoleModel:ManipulateBonePosition(id,Vector(0,0,-keyDepth(s,button))) end
end
for name,on in pairs({key_power=options.power,key_arm=options.power,key_interlock=options.power and not waiting and not fault}) do
local id=bone(name)
if id then
local vehicle=options.vehicle
vehicle.MarnalPanelLevers=vehicle.MarnalPanelLevers or {}
local current=vehicle.MarnalPanelLevers[name] or 32
local roll=math.Approach(current,on and -32 or 32,RealFrameTime()*210)
vehicle.MarnalPanelLevers[name]=roll

consoleModel:ManipulateBoneAngles(id,Angle(0,0,roll))
end
end
consoleModel:SetupBones()
local screenSlot=consoleModel.MarnalScreen
if screenSlot and options.screenMaterial then render.MaterialOverrideByIndex(screenSlot,options.screenMaterial) end
for name,slot in pairs(consoleModel.MarnalSlots) do render.MaterialOverrideByIndex(slot,lamps[name][enabled[name] and "on" or "off"]) end
consoleModel:DrawModel()
if screenSlot then render.MaterialOverrideByIndex(screenSlot,nil) end
for _,slot in pairs(consoleModel.MarnalSlots) do render.MaterialOverrideByIndex(slot,nil) end
render.SetMaterial(MarnalPackChemins.Material(glow))
for name,lamp in pairs(lamps) do
if enabled[name] then
local point=origin-angle:Forward()*(8.6*1.12)-angle:Right()*(lamp.y*1.12)+angle:Up()*.82
render.DrawSprite(point,.42,.42,lamp.color)
end
end
if s and s.open then
local tl=origin-angle:Forward()*W*scale/2-angle:Right()*H*scale/2+angle:Up()*(.38*1.12)
return {tl=tl:ToScreen(),tr=(tl+angle:Forward()*W*scale):ToScreen(),bl=(tl+angle:Right()*H*scale):ToScreen(),
origin=tl,right=angle:Forward(),down=angle:Right(),normal=angle:Up(),scale=scale}
end
end
function Panel.Remove()
if IsValid(consoleModel) then consoleModel:Remove() end
end
return Panel

