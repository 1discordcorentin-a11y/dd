-- oink.industries
-- lua source: addons/kvn_physique/lua/autorun/kaven_prop_blacklist.lua



if CLIENT then return end
KavenPropBlacklist = KavenPropBlacklist or {}
local B = KavenPropBlacklist
B.Version = "20261012.1"
B.Cache = {}
B.Exact = {
    ["models/cranes/crane_frame.mdl"]=true,
    ["models/items/item_item_crate.mdl"]=true,
    ["models/oveo/propper_jewer3.mdl"]=true,
    ["models/props/cs_militia/silo_01.mdl"]=true,
    ["models/props/cs_office/microwave.mdl"]=true,
    ["models/props/de_train/biohazardtank.mdl"]=true,
    ["models/props_buildings/building_002a.mdl"]=true,
    ["models/props_buildings/collapsedbuilding01a.mdl"]=true,
    ["models/props_buildings/project_building01.mdl"]=true,
    ["models/props_buildings/project_building02.mdl"]=true,
    ["models/props_buildings/project_building03.mdl"]=true,
    ["models/props_buildings/project_destroyedbuildings01.mdl"]=true,
    ["models/props_buildings/row_church_fullscale.mdl"]=true,
    ["models/props_buildings/row_corner_1_fullscale.mdl"]=true,
    ["models/props_buildings/row_res_1_fullscale.mdl"]=true,
    ["models/props_buildings/row_res_2_ascend_fullscale.mdl"]=true,
    ["models/props_buildings/row_res_2_fullscale.mdl"]=true,
    ["models/props_c17/consolebox01a.mdl"]=true,
    ["models/props_c17/oildrum001_explosive.mdl"]=true,
    ["models/props_c17/paper01.mdl"]=true,
    ["models/props_c17/trappropeller_engine.mdl"]=true,
    ["models/props_canal/canal_bridge01.mdl"]=true,
    ["models/props_canal/canal_bridge02.mdl"]=true,
    ["models/props_canal/canal_bridge03a.mdl"]=true,
    ["models/props_canal/canal_bridge03b.mdl"]=true,
    ["models/props_combine/combine_citadel001.mdl"]=true,
    ["models/props_combine/combine_mine01.mdl"]=true,
    ["models/props_combine/combinetrain01.mdl"]=true,
    ["models/props_combine/combinetrain02a.mdl"]=true,
    ["models/props_combine/combinetrain02b.mdl"]=true,
    ["models/props_combine/prison01.mdl"]=true,
    ["models/props_combine/prison01b.mdl"]=true,
    ["models/props_combine/prison01c.mdl"]=true,
    ["models/props_industrial/bridge.mdl"]=true,
    ["models/props_junk/garbage_takeoutcarton001a.mdl"]=true,
    ["models/props_junk/gascan001a.mdl"]=true,
    ["models/props_junk/glassjug01.mdl"]=true,
    ["models/props_junk/trashdumpster02.mdl"]=true,
    ["models/props_phx/amraam.mdl"]=true,
    ["models/props_phx/ball.mdl"]=true,
    ["models/props_phx/cannonball.mdl"]=true,
    ["models/props_phx/huge/evildisc_corp.mdl"]=true,
    ["models/props_phx/misc/flakshell_big.mdl"]=true,
    ["models/props_phx/misc/potato_launcher_explosive.mdl"]=true,
    ["models/props_phx/mk-82.mdl"]=true,
    ["models/props_phx/oildrum001_explosive.mdl"]=true,
    ["models/props_phx/torpedo.mdl"]=true,
    ["models/props_phx/ww2bomb.mdl"]=true,
    ["models/props_wasteland/cargo_container01.mdl"]=true,
    ["models/props_wasteland/cargo_container01b.mdl"]=true,
    ["models/props_wasteland/cargo_container01c.mdl"]=true,
    ["models/props_wasteland/depot.mdl"]=true,
    ["models/xqm/coastertrack/special_full_corkscrew_left_4.mdl"]=true,
}
local prefixes = {
    "models/props_buildings/", "models/props_skybox/", "models/skybox/",
    "models/props_vehicles/", "models/vehicles/", "models/tdmcars/",
    "models/lonewolfie/", "models/sentry/", "models/simfphys/",
    "models/player/", "models/humans/", "models/weapons/",
    "models/props_phx/huge/", "models/props_phx/trains/",
    "models/xqm/coastertrack/", "models/props_phx/construct/metal_wire",
}
local propClasses = {prop_physics=true, prop_physics_multiplayer=true,
    prop_physics_override=true, prop_dynamic=true, prop_dynamic_override=true, prop_effect=true, prop_ragdoll=true}
function B.Normalize(model)
    if not isstring(model) or #model > 260 then return nil end
    model = string.lower(string.Replace(model, "\\", "/"))
    if not string.StartWith(model,"models/") or not string.EndsWith(model,".mdl")
        or string.find(model,"..",1,true) or string.find(model,"//",1,true) then return nil end
    return model
end


function B.ModelSize(model)
    local f=file.Open(model,"rb","GAME")
    if not f then return nil end
    if f:Size()<156 or f:Read(4)~="IDST" then f:Close() return nil end
    local version=f:ReadLong()
    if version<44 or version>49 then f:Close() return nil end
    f:Seek(104)
    local extent=0
    for _=1,2 do
        local x,y,z=f:ReadFloat(),f:ReadFloat(),f:ReadFloat()
        local a,b,c=f:ReadFloat(),f:ReadFloat(),f:ReadFloat()
        if x~=x or y~=y or z~=z or a~=a or b~=b or c~=c then f:Close() return nil end
        extent=math.max(extent,math.abs(a-x),math.abs(b-y),math.abs(c-z))
    end
    f:Close()
    return extent
end
function B.Reason(model)
    model = B.Normalize(model)
    if not model then return "chemin de modele invalide" end
    if B.Exact[model] or (KAVEN and KAVEN.ListeNoire and KAVEN.ListeNoire.Modeles[model]) then
        return "modele interdit"
    end
    if B.PhysicsCache and B.PhysicsCache[model] then return B.PhysicsCache[model] end
    if B.Cache[model] ~= nil then return B.Cache[model] or nil end
    local reason
    for _,prefix in ipairs(prefixes) do
        if string.StartWith(model,prefix) then reason="modele hors construction" break end
    end
    if not reason then
        local name=string.GetFileFromFilename(model)
        for _,word in ipairs({"explosive", "missile", "torpedo", "bomb", "grenade", "rocket"}) do
            if string.find(name,word,1,true) then reason="explosif ou projectile" break end
        end
    end
    if not reason then
        local extent=B.ModelSize(model)
        if not extent then reason="dimensions inconnues"
        elseif extent>600 then reason="prop trop grand (600 unites maximum)" end
    end
    if not reason and (not util.IsValidModel(model) or not util.IsValidProp(model)) then reason="modele sans physique de prop valide" end
    if not reason then
        local info=util.GetModelInfo(model)
        local kv=info and info.ModelKeyValues or ""
        local lower=string.lower(kv)
        if string.find(lower,"explosive",1,true)
            or string.find(lower,'"explodedamage"%s*"?[1-9]')
            or string.find(lower,'"exploderadius"%s*"?[1-9]') then reason="proprietes explosives" end
    end
    B.Cache[model]=reason or false
    return reason
end




function B.DecorLibre(model)
    return KAVEN and KAVEN.Props and KAVEN.Props.DecorLibre and KAVEN.Props.DecorLibre(model) or false
end
function B.Check(ply,model,scale)
    local reason
    if not B.DecorLibre(model) then reason=B.Reason(model) end
    if not reason and scale ~= nil and (not isnumber(scale) or scale ~= scale or scale <= 0 or scale > 1) then
        reason="agrandissement de prop interdit"
    end
    if not reason then return end
    if IsValid(ply) and (ply.KavenPropRejectAt or 0)<CurTime() then
        ply.KavenPropRejectAt=CurTime()+2
        ply:ChatPrint("[KAVEN] Prop bloque : "..reason..".")
    end
    return false
end
function B.CheckDupe(ply,data)
    if istable(data) and propClasses[data.Class] then return B.Check(ply,data.Model,data.ModelScale) end
end
for _,event in ipairs({"PlayerSpawnProp","PlayerSpawnEffect","PlayerSpawnRagdoll"}) do
    hook.Add(event,"KavenPropBlacklist",function(ply,model) return B.Check(ply,model) end)
end

hook.Add("PlayerSpawnObject","KavenPropBlacklist",function(ply,model) return B.Check(ply,model) end)

function B.Install()
    if gProtect and gProtect.HandleSpawnPermission ~= B.GProtectWrapper then
        local previous=gProtect.HandleSpawnPermission
        if isfunction(previous) then
            B.GProtectWrapper=function(ply,model,kind,...)
                if kind=="propSpawnPermission" or kind=="effectSpawnPermission" or kind=="ragdollSpawnPermission" then
                    if B.Check(ply,model)==false then return false end
                end
                return previous(ply,model,kind,...)
            end
            gProtect.HandleSpawnPermission=B.GProtectWrapper
        end
    end
    if duplicator and duplicator.CreateEntityFromTable ~= B.DupeWrapper then
        local previous=duplicator.CreateEntityFromTable
        if isfunction(previous) then
            B.DupeWrapper=function(ply,data,...)
                if B.CheckDupe(ply,data)==false then return end
                return previous(ply,data,...)
            end
            duplicator.CreateEntityFromTable=B.DupeWrapper
        end
    end
end
hook.Add("InitPostEntity","KavenPropBlacklist",B.Install)
timer.Create("KavenPropBlacklistIntegration",5,0,B.Install)
B.Install()

B.PhysicsCache=B.PhysicsCache or {}
hook.Add("PlayerSpawnedProp","KavenPropBlacklistPhysics",function(ply,model,ent)
    if not IsValid(ent) then return end
    if B.Check(ply,model,ent:GetModelScale())==false then ent:Remove() return end
    if B.DecorLibre(model) then return end
    local key=B.Normalize(model)
    local reason=B.PhysicsCache[key]
    if reason==nil then
        local phys=ent:GetPhysicsObject()
        if not IsValid(phys) then reason="physique invalide"
        else
            local meshes=phys:GetMeshConvexes() or {}
            local vertices=0
            for _,mesh in ipairs(meshes) do vertices=vertices+#mesh end
            reason=(#meshes>64 or vertices>12000) and "physique trop complexe" or false
        end
        B.PhysicsCache[key]=reason
        if reason then B.Cache[key]=reason end
    end
    if reason then
        local phys=ent:GetPhysicsObject()
        if IsValid(phys) then phys:EnableMotion(false) end
        ent:Remove()
        B.Check(ply,model)
    end
end)
concommand.Add("kaven_props_blacklist",function(ply)
    if IsValid(ply) and not ply:IsSuperAdmin() then return end
    local denied=0
    for _,reason in pairs(B.Cache) do if reason then denied=denied+1 end end
    local msg="[KAVEN] Blacklist "..B.Version.." : "..table.Count(B.Exact).." modeles explicites, "..#prefixes.." familles, "..denied.." refus en cache."
    if IsValid(ply) then ply:PrintMessage(HUD_PRINTCONSOLE,msg) else print(msg) end
end)

