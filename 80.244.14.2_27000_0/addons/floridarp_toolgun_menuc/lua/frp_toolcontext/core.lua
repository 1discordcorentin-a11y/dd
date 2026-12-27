-- oink.industries
-- lua source: addons/floridarp_toolgun_menuc/lua/frp_toolcontext/core.lua
local T=FRPToolContext
local C=T.Config
local ID="FRPTC"
local propClasses={prop_physics=true,prop_physics_multiplayer=true,prop_physics_override=true}
local modelClasses={prop_effect=true,prop_ragdoll=true}
local function norm(v) return tostring(v or ""):lower():gsub("^%s+",""):gsub("%s+$","") end
function T.Staff(ply)
    return IsValid(ply) and ply:IsPlayer() and C.Staff[norm(ply:GetUserGroup())]==true
end
function T.Limited(ply)
    return IsValid(ply) and ply:IsPlayer() and not T.Staff(ply)
end
function T.ToolAllowed(mode) return C.Tools[norm(mode)]==true end
function T.Notify(ply,message)
    if not IsValid(ply) then return end
    if DarkRP and isfunction(DarkRP.notify) then DarkRP.notify(ply,0,4,message) else ply:ChatPrint("[Florida RP] "..message) end
end
-- Explicit type/attachment checks, independent of the GProtect owner check.
function T.VehiclePart(ent)
    local seen={}
    for _=1,16 do
        if not IsValid(ent) or seen[ent] then return false end
        seen[ent]=true
        local c=norm(ent:GetClass())
        if ent:IsVehicle() or c:find("prop_vehicle",1,true) or c:find("simfphys",1,true) or c:find("fphysics",1,true)
            or c:find("glide",1,true) or c:find("vcmod",1,true) or c:find("svmod",1,true) then return true end
        local parent=ent:GetParent()
        if not IsValid(parent) and IsValid(ent.AttachedEntity) then parent=ent.AttachedEntity end
        ent=parent
    end
    return true -- unknown long/complex attachment chain: fail closed
end
function T.Car(ent)
    if not IsValid(ent) or IsValid(ent:GetParent()) or IsValid(ent.AttachedEntity) then return false end
    local c=norm(ent:GetClass())
    if c=="prop_vehicle_jeep" or c=="prop_vehicle_jeep_old" or c=="gmod_sent_vehicle_fphysics_base" then return true end
    if not scripted_ents or not isfunction(scripted_ents.IsBasedOn) then return false end
    for _,base in ipairs({"gmod_sent_vehicle_fphysics_base","base_glide_car","base_glide_motorcycle","base_glide_bike","base_glide_truck"}) do
        if c==base or scripted_ents.IsBasedOn(c,base) then return true end
    end
    return false
end
function T.Owns(ply,ent)
    if not IsValid(ply) or not ply:IsPlayer() or not IsValid(ent) then return false end
    -- CPPI (GProtect) takes priority over all creator/owner fallbacks.
    local methods=T.Car(ent) and {"CPPIGetOwner","Getowning_ent","GetOwner","GetCreator"}
        or {"CPPIGetOwner","GetCreator","GetOwner"}
    for _,method in ipairs(methods) do
        if isfunction(ent[method]) then
            local owner=ent[method](ent)
            if IsValid(owner) and owner:IsPlayer() then return owner==ply end
        end
    end
    return false
end
local function tiedToCar(ent)
    if not SERVER or not constraint or not isfunction(constraint.GetAllConstrainedEntities) then return false end
    if isfunction(constraint.HasConstraints) and not constraint.HasConstraints(ent) then return false end
    for _,linked in pairs(constraint.GetAllConstrainedEntities(ent) or {}) do
        if T.VehiclePart(linked) then return true end
    end
    return false
end
function T.ModelProp(ent,physicalOnly)
    if not IsValid(ent) or ent:IsWorld() or ent:IsPlayer() or ent:IsNPC() or ent:IsNextBot()
        or T.VehiclePart(ent) or IsValid(ent:GetParent()) or ent.DarkRPItem
        or (isfunction(ent.CreatedByMap) and ent:CreatedByMap()) then return false end
    if SERVER and isfunction(ent.Getowning_ent) and IsValid(ent:Getowning_ent()) then return false end
    local class=ent:GetClass()
    if propClasses[class] then return not IsValid(ent.AttachedEntity) end
    if physicalOnly or not modelClasses[class] then return false end
    -- A corpse created by the gamemode is not a Q-menu ragdoll. Native
    -- Sandbox sets the creator on models it spawns. No spawn hook needed.
    if SERVER then return isfunction(ent.GetCreator) and IsValid(ent:GetCreator()) and ent:GetCreator():IsPlayer() end
    return true
end
function T.Removable(ply,ent)
    return T.ModelProp(ent,false) and T.Owns(ply,ent) and not tiedToCar(ent)
end
function T.Texturable(ply,ent)
    return T.ModelProp(ent,true) and (T.Staff(ply) or T.Owns(ply,ent)) and not tiedToCar(ent)
end
function T.Paintable(ply,ent)
    return T.Car(ent) and (T.Staff(ply) or T.Owns(ply,ent))
end
local materials={}
for _,mat in ipairs(C.Materials) do materials[mat:lower()]=mat end
function T.Material(value)
    if value=="" then return "" end
    if not isstring(value) then return nil end
    return materials[value:lower()]
end

-- Only three subject areas: Tool Gun permission, context menu property
-- permission, and input from the currently equipped Tool Gun. No Q spawn,
-- player movement, ordinary physics/gravity gun, or duplication hooks.
local guards={}
local function guard(event,fn)
    guards[event]=fn
    hook.Add(event,ID.."."..event,fn,rawget(_G,"HOOK_HIGH"))
end
guard("CanTool",function(ply,tr,mode,tool,button)
    if not T.Limited(ply) then return end
    if not T.ToolAllowed(mode) then return false end
    mode=norm(mode)
    if button==4 then return end -- menu probe
    if mode=="floridarp_securitygate" or mode=="floridarp_garagegate" then return end -- tool has own checks
    if mode=="floridarp_propremover" and button==3 then return end
    local ent=tr and tr.Entity
    if mode=="floridarp_vehiclecolour" then
        if SERVER and not T.Paintable(ply,ent) or CLIENT and not T.Car(ent) then return false end
    elseif mode=="floridarp_propmaterial" then
        if SERVER and not T.Texturable(ply,ent) or CLIENT and not T.ModelProp(ent,true) then return false end
    elseif mode=="floridarp_propremover" then
        if SERVER and not T.Removable(ply,ent) or CLIENT and not T.ModelProp(ent,false) then return false end
    end
end)
guard("CanProperty",function(ply,property,ent)
    if not T.Limited(ply) then return end
    if property==C.ColourProperty or property==C.VehicleProperty then
        if SERVER and not T.Paintable(ply,ent) or CLIENT and not T.Car(ent) then return false end
        return
    end
    if property=="remove" or property=="remover" then
        if SERVER and not T.Removable(ply,ent) or CLIENT and not T.ModelProp(ent,false) then return false end
        return
    end
    return false
end)
guard("StartCommand",function(ply,cmd)
    if not T.Limited(ply) then return end
    local wep=ply:GetActiveWeapon()
    if not IsValid(wep) or wep:GetClass()~="gmod_tool" then return end
    local wanted=ply:GetInfo("gmod_toolmode")
    local active=isfunction(wep.GetMode) and wep:GetMode() or wanted
    if not T.ToolAllowed(wanted) or not T.ToolAllowed(active) then
        cmd:RemoveKey(IN_ATTACK); cmd:RemoveKey(IN_ATTACK2); cmd:RemoveKey(IN_RELOAD)
    end
end)
hook.Add("InitPostEntity",ID..".Priority",function()
    for event,fn in pairs(guards) do guard(event,fn) end
end)

