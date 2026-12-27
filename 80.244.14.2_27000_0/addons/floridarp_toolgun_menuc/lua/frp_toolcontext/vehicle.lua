-- oink.industries
-- lua source: addons/floridarp_toolgun_menuc/lua/frp_toolcontext/vehicle.lua
local T=FRPToolContext
local C=T.Config
local function key(s)
    return tostring(s or ""):lower():gsub("é","e"):gsub("è","e"):gsub("ê","e"):gsub("[^%w]","")
end
local function valid(g)
    return type(g)=="table" and type(g.id)=="number" and g.id>=0 and g.id<=255 and g.id%1==0
        and type(g.num)=="number" and g.num>=2 and g.num<=256 and g.num%1==0
end
local function variant(g,i)
    local sn=g.submodels
    if type(sn)~="table" then return "" end
    local name=sn[sn[0]~=nil and i or i+1]
    if type(name)~="string" then return "" end
    return (name:gsub("\\","/"):match("([^/]+)$") or name):gsub("%.[%w]+$","")
end
local function contains(k,words)
    for _,word in ipairs(words) do if k:find(word,1,true) then return true end end
    return false
end
local clear={"untinted","nontinted","notinted","notint","withouttint","tintoff","tint0","nonteinte","sansteinte",
    "clear","transparent","normal","stock","default"}
local tinted={"tinton","tint1","tinted","tint","smoked","smoke","darkened","dark","teinte"}
local unsafeGlass={"blank","empty","none","noglass","nowindow","glassless","windowless","missing","broken","shatter",
    "remove","delete","damage","bodykit","bumper","spoiler","wheel","chassis"}
local ordinaryGlass={glass=true,window=true,windows=true,windshield=true,frontglass=true,rearglass=true,
    frontwindows=true,rearwindows=true,sidewindows=true,sideglass=true,vitres=true}
function T.TintOptions(ent)
    local out={}
    if not IsValid(ent) or not isfunction(ent.GetBodyGroups) then return out end
    for _,g in ipairs(ent:GetBodyGroups() or {}) do
        if valid(g) then
            local name=key(g.name)
            local exact=C.TintGroups[name]
            if exact or C.GlassGroups[name] then
                local off,on,bad
                for i=0,g.num-1 do
                    local k=key(variant(g,i))
                    if contains(k,unsafeGlass) then bad=true
                    elseif contains(k,clear) or ordinaryGlass[k] then if off==nil then off=i end
                    elseif contains(k,tinted) then if on==nil then on=i end end
                end
                -- Only a group whose name explicitly means tint can use a
                -- two-state fallback. General glass requires named choices.
                if exact and g.num==2 and not bad then
                    if off==nil and on==nil then off,on=0,1
                    elseif off==nil then off=1-on elseif on==nil then on=1-off end
                end
                if off~=nil and on~=nil and off~=on then out[g.id]={off=off,on=on} end
            end
        end
    end
    return out
end
local blocked={"police","sheriff","gendarmerie","emergency","lightbar","siren","gyrophare","strobe","weapon","gun",
    "missile","turret","military","army","armor","armour","bodykit","chassis","wheel","rim","tire","tyre","door",
    "hood","bonnet","bumper","headlight","taillight","broken","damage","missing","noglass","nowindow","remove"}
local absent={blank=true,none=true,empty=true,off=true,stock=true,default=true,noaccessory=true}
local structural={"body","carbody","mainbody","roof","frame","trunk","interior","floor"}
local function badAccessory(k)
    if contains(k,blocked) then return true end
    for _,v in ipairs(structural) do if k==v or k:match("^"..v.."%d+$") then return true end end
    return false
end
local function recognized(k)
    for name in pairs(C.Accessories) do
        if k==name or k:match("^"..name.."%d+$") then return true end
    end
    return false
end
function T.AccessoryOptions(ent)
    local out={}
    if not IsValid(ent) or not isfunction(ent.GetBodyGroups) then return out end
    for _,g in ipairs(ent:GetBodyGroups() or {}) do
        if valid(g) then
            local name=key(g.name)
            local label=C.Accessories[name]
            local generic=C.ExtraGroups[name]
            if label or generic then
                local choices,n={},0
                for i=0,g.num-1 do
                    local raw=variant(g,i); local k=key(raw)
                    local isOff=absent[k] or (k:sub(1,2)=="no" and C.Accessories[k:sub(3)]~=nil)
                    if not badAccessory(k) and (isOff or (label and (k~="" or g.num==2)) or (generic and recognized(k))) then
                        choices[i]=isOff and "Origine / sans accessoire" or
                            (raw~="" and ("Variante "..i.." - "..raw) or (i==0 and "Origine" or "Avec accessoire"))
                        n=n+1
                    end
                end
                if n>=2 then out[g.id]={label=label or "Accessoires divers",choices=choices} end
            end
        end
    end
    return out
end
-- All selections are independently resolved on the server.
function T.ApplyTint(ply,ent,on)
    if not T.Paintable(ply,ent) or (on~=0 and on~=1) then return false end
    local options=T.TintOptions(ent)
    if not next(options) then return false end
    for id,pair in pairs(options) do ent:SetBodygroup(id,on==1 and pair.on or pair.off) end
    return true
end
function T.ApplyAccessory(ply,ent,id,value)
    if not T.Paintable(ply,ent) or type(id)~="number" or type(value)~="number" or id%1~=0 or value%1~=0 then return false end
    local group=T.AccessoryOptions(ent)[id]
    if not group or group.choices[value]==nil then return false end
    ent:SetBodygroup(id,value); return true
end

-- Full model-specific bodygroups, independent of the model's naming convention.
-- The client display and server receive resolve the same authoritative options.
function T.BodygroupOptions(ent)
    if not C.AllVehicleBodygroups then return T.AccessoryOptions(ent) end
    local out={}
    if not T.Car(ent) or not isfunction(ent.GetBodyGroups) then return out end
    for _,g in pairs(ent:GetBodyGroups() or {}) do
        if valid(g) then
            local name=tostring(g.name or "")
            local choices={}
            for i=0,g.num-1 do
                local raw=variant(g,i)
                choices[i]="Variante "..i..(raw~="" and (" - "..raw) or "")
            end
            out[g.id]={label=name~="" and name or ("Bodygroup "..g.id),choices=choices}
        end
    end
    return out
end

function T.ApplyBodygroup(ply,ent,id,value)
    if not T.Paintable(ply,ent) or type(id)~="number" or type(value)~="number" or id%1~=0 or value%1~=0 then return false end
    local group=T.BodygroupOptions(ent)[id]
    if not group or group.choices[value]==nil then return false end
    ent:SetBodygroup(id,value)
    return true
end

