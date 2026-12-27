-- oink.industries
-- lua source: addons/floridarp_toolgun_menuc/lua/frp_toolcontext/context.lua
local T=FRPToolContext
local C=T.Config
local function permitted(ply,ent,property)
    if not IsValid(ply) or not T.Car(ent) then return false end
    if SERVER and not T.Paintable(ply,ent) then return false end
    return gamemode.Call("CanProperty",ply,property,ent)~=false
end
local function sendBody(prop,ent,mode,id,value)
    if not IsValid(ent) then return end
    prop:MsgStart(); net.WriteEntity(ent); net.WriteUInt(mode,2)
    if mode==2 then net.WriteUInt(id,8); net.WriteUInt(value,8) end
    prop:MsgEnd()
end
local function buildBody(prop,ent,menu)
    if next(T.TintOptions(ent)) then
        menu:AddOption("Vitres non teintees",function() sendBody(prop,ent,0) end)
        menu:AddOption("Vitres teintees",function() sendBody(prop,ent,1) end)
    end
    local entries=T.BodygroupOptions(ent)
    local ids={} for id in pairs(entries) do ids[#ids+1]=id end; table.sort(ids)
    for _,id in ipairs(ids) do
        local group=entries[id]; local submenu=menu:AddSubMenu(group.label)
        local values={} for v in pairs(group.choices) do values[#values+1]=v end; table.sort(values)
        for _,value in ipairs(values) do
            local g,v=id,value
            local label=group.choices[value]..(ent:GetBodygroup(id)==value and " (actuel)" or "")
            submenu:AddOption(label,function() sendBody(prop,ent,2,g,v) end)
        end
    end
end
local function register()
    if not properties or not isfunction(properties.Add) then return end
    properties.Add(C.ColourProperty,{
        MenuLabel="Couleur du vehicule",MenuIcon="icon16/color_wheel.png",Order=900,
        Filter=function(self,ent,ply) return permitted(ply,ent,C.ColourProperty) end,
        Action=function(self,ent)
            if not CLIENT or not IsValid(ent) then return end
            local frame=vgui.Create("DFrame"); frame:SetTitle("Couleur du vehicule"); frame:SetSize(300,276); frame:Center(); frame:MakePopup()
            local mix=vgui.Create("DColorMixer",frame); mix:Dock(FILL); mix:SetAlphaBar(false); mix:SetColor(ent:GetColor())
            local ok=vgui.Create("DButton",frame); ok:Dock(BOTTOM); ok:SetText("Appliquer")
            ok.DoClick=function()
                if not IsValid(ent) then frame:Close(); return end
                local c=mix:GetColor()
                self:MsgStart(); net.WriteEntity(ent); net.WriteUInt(math.Clamp(math.floor(c.r),0,255),8)
                net.WriteUInt(math.Clamp(math.floor(c.g),0,255),8); net.WriteUInt(math.Clamp(math.floor(c.b),0,255),8)
                self:MsgEnd(); frame:Close()
            end
        end,
        Receive=function(self,_,ply)
            if not SERVER then return end
            local ent=net.ReadEntity(); local r,g,b=net.ReadUInt(8),net.ReadUInt(8),net.ReadUInt(8)
            if not permitted(ply,ent,C.ColourProperty) or not properties.CanBeTargeted(ent,ply) then return end
            ent:SetColor(Color(r,g,b,255))
        end
    })
    properties.Add(C.VehicleProperty,{
        MenuLabel="Bodygroups",MenuIcon="icon16/car.png",Order=901,
        Filter=function(self,ent,ply)
            return permitted(ply,ent,C.VehicleProperty) and (next(T.TintOptions(ent))~=nil or next(T.BodygroupOptions(ent))~=nil)
        end,
        MenuOpen=function(self,option,ent)
            if CLIENT and IsValid(ent) then buildBody(self,ent,option:AddSubMenu()) end
        end,
        Action=function(self,ent)
            if not CLIENT or not IsValid(ent) then return end
            local menu=DermaMenu(); buildBody(self,ent,menu); menu:Open()
        end,
        Receive=function(self,_,ply)
            if not SERVER then return end
            local ent=net.ReadEntity(); local mode=net.ReadUInt(2)
            if not permitted(ply,ent,C.VehicleProperty) or not properties.CanBeTargeted(ent,ply) then return end
            if mode==0 or mode==1 then T.ApplyTint(ply,ent,mode)
            elseif mode==2 then local id,value=net.ReadUInt(8),net.ReadUInt(8); T.ApplyBodygroup(ply,ent,id,value) end
        end
    })
end
register()
if not properties or not isfunction(properties.Add) then hook.Add("InitPostEntity","FRPTC.Properties",register) end

