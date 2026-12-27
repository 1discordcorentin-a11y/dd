-- oink.industries
-- lua source: addons/floridarp_imprimante/lua/entities/ent_floridarp_bankprinter/cl_init.lua
include("shared.lua")
if not FloridaRPBankPrinter or not FloridaRPBankPrinter.Config then
    include("floridarp_imprimante/config.lua")
    include("floridarp_imprimante/shared.lua")
end

-- Original, opaque, textured 3D geometry. Shared mesh batches across all printers.
local palette = {
    shell=Color(215,218,216), lid=Color(241,242,239), edge=Color(171,180,181),
    dark=Color(54,63,69), black=Color(22,28,32), seam=Color(85,94,99),
    steel=Color(192,202,206), rubber=Color(35,41,43),
    screen=Color(16,42,45), paper=Color(192,216,185),
    paperEdge=Color(146,169,143), band=Color(217,191,126),
    green=Color(84,230,152), amber=Color(245,180,65),
    red=Color(242,100,83), cyan=Color(154,221,214),
    white=Color(243,246,244)
}
local P=palette
local materials={}
for _,name in ipairs({"enamel","abs","metal","rubber","glass","paper","band"}) do
    local mat=Material("floridarp_printer/"..name)
    if mat:IsError() then
        -- A missing FastDL asset must never turn the printer transparent.
        mat=CreateMaterial("frp_printer_opaque_fallback_"..name,"UnlitGeneric",{
            ["$basetexture"]="color/white",["$vertexcolor"]="1",
            ["$vertexalpha"]="0",["$translucent"]="0",["$alphatest"]="0",["$nocull"]="1"
        })
    end
    materials[name]=mat
end

local function shade(col,n)
    -- Baked directional shading gives edges volume even in unlit materials.
    local f=math.Clamp(0.82+n.z*0.17+n.x*0.055-n.y*0.055,0.60,1)
    return Color(math.floor(col.r*f),math.floor(col.g*f),math.floor(col.b*f),255)
end
local function uv(v,n)
    if math.abs(n.z)>0.6 then return v.x/16,v.y/16 end
    if math.abs(n.x)>math.abs(n.y) then return v.y/16,-v.z/16 end
    return v.x/16,-v.z/16
end
local function triangle(batch,mat,col,n,a,b,c)
    batch[mat]=batch[mat] or {}
    local t=batch[mat]
    local tint=shade(col,n)
    for _,v in ipairs({a,b,c}) do
        local u,w=uv(v,n)
        t[#t+1]={v=v,n=n,u=u,w=w,col=tint}
    end
end
local function quad(batch,mat,col,n,a,b,c,d)
    triangle(batch,mat,col,n,a,b,c)
    triangle(batch,mat,col,n,a,c,d)
end
local function V(x,y,z) return Vector(x,y,z) end
local function box(b,m,c,x1,y1,z1,x2,y2,z2)
    local a,d,e,f=V(x1,y1,z1),V(x1,y2,z1),V(x2,y1,z1),V(x2,y2,z1)
    local A,D,E,F=V(x1,y1,z2),V(x1,y2,z2),V(x2,y1,z2),V(x2,y2,z2)
    quad(b,m,c,V(0,0,-1),a,d,f,e)
    quad(b,m,c,V(0,0,1),A,E,F,D)
    quad(b,m,c,V(-1,0,0),a,A,D,d)
    quad(b,m,c,V(1,0,0),e,f,F,E)
    quad(b,m,c,V(0,-1,0),a,e,E,A)
    quad(b,m,c,V(0,1,0),d,D,F,f)
end
local function ring(x1,y1,x2,y2,z,ch)
    return {
        V(x1+ch,y1,z),V(x2-ch,y1,z),V(x2,y1+ch,z),V(x2,y2-ch,z),
        V(x2-ch,y2,z),V(x1+ch,y2,z),V(x1,y2-ch,z),V(x1,y1+ch,z)
    }
end
local function beveled(b,m,c,x1,y1,z1,x2,y2,z2,ch,bevel)
    local rings={
        ring(x1+bevel,y1+bevel,x2-bevel,y2-bevel,z1,ch),
        ring(x1,y1,x2,y2,z1+bevel,ch),
        ring(x1,y1,x2,y2,z2-bevel,ch),
        ring(x1+bevel,y1+bevel,x2-bevel,y2-bevel,z2,ch)
    }
    for j=1,3 do
        for i=1,8 do
            local k=i%8+1
            local a,d,e,f=rings[j][i],rings[j][k],rings[j+1][k],rings[j+1][i]
            local n=(d-a):Cross(f-a):GetNormalized()
            quad(b,m,c,n,a,d,e,f)
        end
    end
    for i=2,7 do
        triangle(b,m,c,V(0,0,1),rings[4][1],rings[4][i],rings[4][i+1])
        triangle(b,m,c,V(0,0,-1),rings[1][1],rings[1][i+1],rings[1][i])
    end
end
local function cylinderY(b,m,c,x,z,y1,y2,r)
    for i=0,15 do
        local a,d=i*math.pi/8,(i+1)*math.pi/8
        local x1,z1=x+math.cos(a)*r,z+math.sin(a)*r
        local x2,z2=x+math.cos(d)*r,z+math.sin(d)*r
        local mid=(a+d)/2
        quad(b,m,c,V(math.cos(mid),0,math.sin(mid)),V(x1,y1,z1),V(x1,y2,z1),V(x2,y2,z2),V(x2,y1,z2))
        triangle(b,m,c,V(0,-1,0),V(x,y1,z),V(x1,y1,z1),V(x2,y1,z2))
        triangle(b,m,c,V(0,1,0),V(x,y2,z),V(x2,y2,z2),V(x1,y2,z1))
    end
end
local function compile(batch)
    local result={}
    for name,verts in pairs(batch) do
        local mat=materials[name]
        local object=Mesh(mat)
        mesh.Begin(object,MATERIAL_TRIANGLES,#verts/3)
        for _,p in ipairs(verts) do
            mesh.Position(p.v)
            mesh.Normal(p.n)
            mesh.TexCoord(0,p.u,p.w)
            mesh.Color(p.col.r,p.col.g,p.col.b,255)
            mesh.AdvanceVertex()
        end
        mesh.End()
        result[#result+1]={mat=mat,object=object}
    end
    return result
end
local function drawBatch(batch)
    for _,part in ipairs(batch) do
        render.SetMaterial(part.mat)
        part.object:Draw()
    end
end

local storage={}
-- Four feet, inset underside and rounded industrial chassis.
for _,x in ipairs({-16,12}) do
    for _,y in ipairs({-19,13}) do
        beveled(storage,"rubber",P.rubber,x,y,-0.5,x+5,y+6,1.7,0.6,0.35)
    end
end
beveled(storage,"abs",P.black,-19,-22,1,19,22,4.2,1.9,0.55)
beveled(storage,"enamel",P.shell,-18.7,-21.7,4.2,16.0,21.7,21.4,1.8,0.8)
-- The output recess is a real cavity: separate side cheeks and upper bridge.
beveled(storage,"enamel",P.shell,15.4,-21.7,4.4,19.1,-13.7,21.4,0.65,0.35)
beveled(storage,"enamel",P.shell,15.4,13.7,4.4,19.1,21.7,21.4,0.65,0.35)
beveled(storage,"enamel",P.lid,15.4,-14.5,15.3,19.1,14.5,21.4,0.65,0.35)
box(storage,"abs",P.black,16.05,-13.65,4.5,16.9,13.65,15.3)
box(storage,"abs",P.dark,16.8,-13.7,14.6,19.2,13.7,15.2)
box(storage,"abs",P.dark,16.8,-13.7,4.5,19.3,13.7,5.5)
cylinderY(storage,"metal",P.steel,18,12.9,-12.4,12.4,0.86)
cylinderY(storage,"rubber",P.rubber,18.3,10.9,-12.4,12.4,0.67)
for _,y in ipairs({-12,-6,0,6,12}) do
    cylinderY(storage,"rubber",P.rubber,18,12.9,y-0.65,y+0.65,1.05)
end
-- Raised output tray with lip, guides and visible reinforced ridges.
beveled(storage,"abs",P.dark,16.7,-16.3,3,27.7,16.3,5.2,1.0,0.38)
box(storage,"abs",P.black,18.4,-14.7,5.2,26.8,14.7,5.38)
for _,y in ipairs({-12,-8,-4,0,4,8,12}) do
    box(storage,"rubber",P.seam,20,y-0.25,5.38,26.6,y+0.25,5.55)
end
beveled(storage,"abs",P.dark,19,-16.3,5.2,27.5,-14.7,7.6,0.3,0.2)
beveled(storage,"abs",P.dark,19,14.7,5.2,27.5,16.3,7.6,0.3,0.2)
beveled(storage,"abs",P.dark,26.65,-14.7,5.2,27.7,14.7,6.65,0.2,0.15)
-- Layered top cover, seams and chamfered bezel.
beveled(storage,"abs",P.seam,-18.9,-21.8,20.9,19.2,21.8,21.9,2,0.25)
beveled(storage,"enamel",P.lid,-19,-22,21.8,19.2,22,24.3,2,0.65)
beveled(storage,"abs",P.dark,4,-20,24.15,18,20,25.02,0.8,0.22)
box(storage,"glass",P.screen,5,-18.5,25.02,15.6,12,25.12)
-- Paper feed slot and brushed steel guide.
beveled(storage,"abs",P.dark,-15.3,-18,24.15,-1.7,18,25.04,0.75,0.25)
box(storage,"rubber",P.black,-14.1,-16.7,25.04,-3,16.7,25.21)
beveled(storage,"metal",P.steel,-13.7,-15.4,25.12,-6.8,15.4,25.58,0.5,0.15)
box(storage,"rubber",P.black,-6.75,-14.8,25.12,-3.6,14.8,25.31)
-- Side vent panels: recessed-looking grille and raised ribs, fasteners, rear connector.
for _,sgn in ipairs({-1,1}) do
    local y1,y2=sgn==-1 and -21.88 or 21.64,sgn==-1 and -21.64 or 21.88
    box(storage,"abs",P.seam,-15,y1,8,1,y2,18.9)
    for i=0,9 do
        local x=-14.4+i*1.48
        local a,b=sgn==-1 and -22.04 or 21.88,sgn==-1 and -21.88 or 22.04
        box(storage,"abs",P.black,x,a,9,x+0.75,b,18)
        box(storage,"enamel",P.edge,x+0.76,a,8.9,x+1.05,b,18.1)
    end
    for _,x in ipairs({-16.5,13.2}) do
        local a,b=sgn==-1 and -22.04 or 21.8,sgn==-1 and -21.8 or 22.04
        box(storage,"metal",P.steel,x,a,19,x+0.75,b,19.75)
    end
end
box(storage,"abs",P.black,-18.95,-5,6,-18.65,5,11)
box(storage,"metal",P.steel,-19.05,-3.8,7.3,-18.95,3.8,9.7)
box(storage,"rubber",P.black,-19.11,-2.8,7.65,-19.05,2.8,9.35)
-- Small physical buttons.
for i=0,2 do
    beveled(storage,"abs",P.black,15.8,12.7+i*2.2,25.02,17.4,14.4+i*2.2,25.46,0.2,0.1)
end
local machine=compile(storage)

-- Separate opaque batches for LEDs and fictitious paper stacks.
local leds={}
for key,col in pairs({off=P.seam,on=P.green,warning=P.amber,error=P.red}) do
    local b={}
    beveled(b,"glass",col,16,13.05,25.46,17.2,14.05,25.57,0.12,0.03)
    leds[key]=compile(b)
end
local power={}
for key,col in pairs({off=P.seam,on=P.green}) do
    local b={}
    beveled(b,"glass",col,16,17.45,25.46,17.2,18.45,25.57,0.12,0.03)
    power[key]=compile(b)
end
local bundles={}
for i=1,5 do
    local b={}
    local z=5.56+(i-1)*0.86
    box(b,"paper",P.paperEdge,20.15,-11.6,z,26.25,11.6,z+0.72)
    for line=1,3 do
        local zz=z+line*0.17
        box(b,"paper",P.paper,20.12,-11.63,zz,26.28,11.63,zz+0.045)
    end
    box(b,"paper",P.paper,20.12,-11.63,z+0.7,26.28,11.63,z+0.82)
    box(b,"band",P.band,20.08,-1.2,z+0.82,26.32,1.2,z+0.87)
    bundles[i]=compile(b)
end
local printSheet={}
box(printSheet,"paper",P.paper,17.4,-10.9,10.1,21.4,10.9,10.24)
local sheet=compile(printSheet)

surface.CreateFont("FRPPrinter_MachineValue",{font="Roboto",size=34,weight=700,antialias=true})
surface.CreateFont("FRPPrinter_MachineLabel",{font="Roboto",size=15,weight=700,antialias=true})
surface.CreateFont("FRPPrinter_MachineSmall",{font="Roboto",size=13,weight=500,antialias=true})

function ENT:Initialize()
    self:SetRenderBounds(Vector(-20,-23,-1),Vector(29,23,27))
end

function ENT:Draw()
    local cfg=FloridaRPBankPrinter.Config
    local pos=self:GetPos()
    local state=self:GetStateCode()
    local statusKey=state==1 and "on" or (state==0 and "off" or (state==6 and "warning" or "error"))
    local statusColor=state==1 and P.green or (state==0 and P.seam or (state==6 and P.amber or P.red))

    -- Depth writes and full opacity: hidden faces cannot show through the casing.
    render.OverrideDepthEnable(true,true)
    render.SetBlend(1)
    render.SetColorModulation(1,1,1)
    local matrix=Matrix()
    matrix:SetTranslation(pos)
    matrix:SetAngles(self:GetAngles())
    cam.PushModelMatrix(matrix)
    drawBatch(machine)
    drawBatch(leds[statusKey])
    drawBatch(power[self:GetPowerOn() and "on" or "off"])
    local count=math.Clamp(math.ceil(self:GetStoredCash()/math.max(1,cfg.StorageCapacity)*5),0,5)
    for i=1,count do drawBatch(bundles[i]) end
    if state==1 and self:GetProgress()>cfg.CycleSeconds*0.72 then
        local slide=Matrix()
        slide:SetTranslation(Vector(((CurTime()*1.8)%1)*4.7,0,0))
        cam.PushModelMatrix(slide,true)
        drawBatch(sheet)
        cam.PopModelMatrix()
    end
    cam.PopModelMatrix()
    render.OverrideDepthEnable(false,false)

    local lp=LocalPlayer()
    if not IsValid(lp) or lp:EyePos():DistToSqr(pos)>500*500 then return end
    -- Screen sits slightly above its physical opaque glass, no z-fighting.
    cam.Start3D2D(self:LocalToWorld(Vector(10.3,-3.25,25.18)),self:LocalToWorldAngles(Angle(0,90,0)),0.10)
        draw.RoundedBox(3,-151,-48,302,96,P.screen)
        draw.SimpleText("FLORIDA RP  •  BANC-01","FRPPrinter_MachineLabel",-139,-39,P.cyan)
        draw.SimpleText(FloridaRPBankPrinter.Money(self:GetStoredCash()),"FRPPrinter_MachineValue",-139,-21,P.white)
        draw.SimpleText(FloridaRPBankPrinter.Status[state] or "Indisponible","FRPPrinter_MachineSmall",-139,17,statusColor)
        draw.SimpleText(self:GetTemperature().." °C","FRPPrinter_MachineSmall",139,17,P.cyan,TEXT_ALIGN_RIGHT)
        draw.RoundedBox(2,-139,35,278,5,Color(53,78,73))
        draw.RoundedBox(2,-139,35,278*math.Clamp(self:GetProgress()/math.max(1,cfg.CycleSeconds),0,1),5,P.green)
    cam.End3D2D()
end

