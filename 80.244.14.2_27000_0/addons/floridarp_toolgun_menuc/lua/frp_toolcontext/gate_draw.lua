-- oink.industries
-- lua source: addons/floridarp_toolgun_menuc/lua/frp_toolcontext/gate_draw.lua
local T=FRPToolContext
local metal=Material("frptc_security/steel")
if metal:IsError() then metal=Material("phoenix_storms/metalset_1-2") end
if metal:IsError() then metal=Material("models/debug/debugwhite") end
local steel=Color(225,227,230)
local shade=Color(173,180,185)
local edges=Color(238,240,241)
local function box(ent,x1,y1,z1,x2,y2,z2,c)
    render.DrawBox(ent:GetPos(),ent:GetAngles(),Vector(x1,y1,z1),Vector(x2,y2,z2),c)
end
function T.DrawGate(ent)
    local w,h=ent:GetGateWidth(),ent:GetGateHeight()
    if w<=0 or h<=0 then return end
    render.SetMaterial(metal)
    local l,r,b,t=-w/2,w/2,-h/2,h/2
    box(ent,-2,l,b,2,l+3,t,steel); box(ent,-2,r-3,b,2,r,t,steel)
    box(ent,-2,l,t-3,2,r,t,steel)
    for _,z in ipairs({b+15,t-19}) do
        box(ent,-2.8,l,z,2.8,l+3,z+5,edges)
        if ent:GetGateGarage() then box(ent,-2.8,r-3,z,2.8,r,z+5,edges) end
    end
end
function T.DrawLeaf(ent)
    local w,h=ent:GetLeafWidth(),ent:GetLeafHeight()
    if w<=0 or h<=0 then return end
    render.SetMaterial(metal)
    local b,t=-h/2,h/2
    box(ent,-1.6,0,b,1.6,2.5,t,steel); box(ent,-1.6,w-2.5,b,1.6,w,t,steel)
    box(ent,-1.6,2.5,b,1.6,w-2.5,b+2.5,steel); box(ent,-1.6,2.5,t-2.5,1.6,w-2.5,t,steel)
    for i=1,math.max(2,math.floor((w-5)/6)) do
        local y=2.5+(w-5)*i/(math.max(2,math.floor((w-5)/6))+1)
        box(ent,-0.65,y-0.65,b+2.5,0.65,y+0.65,t-2.5,edges)
    end
    for _,z in ipairs({b+h*0.32,b+h*0.68}) do box(ent,-1.2,2.5,z-0.9,1.2,w-2.5,z+0.9,shade) end
    box(ent,-2.2,w-7,-4,2.2,w-1,4,shade)
    box(ent,2.2,w-6,-1,3.8,w-2,1,edges); box(ent,-3.8,w-6,-1,-2.2,w-2,1,edges)
    for _,z in ipairs({b+12,t-16}) do box(ent,-2.7,0,z,2.7,2.8,z+4,edges) end
end

