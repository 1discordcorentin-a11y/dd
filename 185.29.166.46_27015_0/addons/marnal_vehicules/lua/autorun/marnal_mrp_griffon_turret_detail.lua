-- oink.industries
-- lua source: addons/marnal_vehicules/lua/autorun/marnal_mrp_griffon_turret_detail.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
if SERVER then
    AddCSLuaFile()
    util.AddNetworkString("MarnalGriffonShotVisual")
    return
end

local NAME = "MarnalGriffonTurretDetail"
local MODEL = "models/marnal/vehicules/mrp/griffon_hornet_t1_detail.mdl"
local BASE = "models/marnal/vehicules/mrp/griffon_hornet_t1_base.mdl"
local CLASS = "marnal_mrp_lvs_wheeldrive_upd_vbmr"
local UNARMED = "marnal_mrp_lvs_wheeldrive_upd_vbmr_unarmed"
local previous = _G[NAME]
if previous and previous.Clear then previous.Clear() end
local FINISH = "marnal/vehicules/mrp/griffon_hornet_t1/m2_finish"
local api = { tracked = {}, hulls = {}, weapons = {}, suspensions = {}, finishes = {}, recoil = {}, revision = 12, displayWheels = {} }
_G[NAME] = api

-- A small, purely visual stroke on the native recoil animation. Native firing
-- code, damage, cadence, recoil physics and server muzzle traces are unchanged.
function api.RecoilPose(elapsed)
    if elapsed < 0 or elapsed >= .12 then return 0 end
    if elapsed < .018 then return .05 * elapsed / .018 end
    local remaining = 1 - (elapsed - .018) / .102
    return .05 * remaining * remaining
end

function api.StartRecoil(vehicle, now)
    if not IsValid(vehicle) or vehicle:GetModel() ~= BASE then return end
    api.recoil[vehicle] = now or CurTime()
end

function api.ApplyRecoil(vehicle, now)
    local start = api.recoil[vehicle]
    if not start then return end
    if not IsValid(vehicle) or vehicle:GetModel() ~= BASE then api.recoil[vehicle]=nil return end
    local elapsed = (now or CurTime()) - start
    vehicle:SetPoseParameter("mg_shot", api.RecoilPose(elapsed))
    vehicle:InvalidateBoneCache()
    -- Hold the visual rest pose while the legacy server animation settles.
    -- Its final pose 1 and our pose 0 have the same barrel position. Releasing
    -- after .12 alone exposes the old animation's long tail as a second kick.
    if elapsed >= .75 then api.recoil[vehicle] = nil end
end

net.Receive("MarnalGriffonShotVisual", function()
    local vehicle = net.ReadEntity()
    if IsValid(vehicle) and vehicle:GetClass() == CLASS then api.StartRecoil(vehicle) end
end)
hook.Add("PreDrawOpaqueRenderables", NAME..".Recoil", function(depth, sky, sky3d)
    -- A 2D sky can mark the main world pass as sky=true (e.g. rp_highland_doors).
    -- Reject actual 3D skybox/depth passes only; otherwise the whole hull vanishes.
    if depth or sky3d then return end
    for vehicle in pairs(api.recoil) do api.ApplyRecoil(vehicle) end
end)

function api.ReleaseFinish(vehicle)
    local state = api.finishes[vehicle]
    if state and IsValid(vehicle) and vehicle:GetSubMaterial(state.index) == FINISH then
        vehicle:SetSubMaterial(state.index, MarnalPackChemins.Material(state.prior ~= "" and state.prior or nil))
    end
    api.finishes[vehicle] = nil
end

function api.ApplyFinish(vehicle)
    if api.finishes[vehicle] then return end
    for index, name in ipairs(vehicle:GetMaterials()) do
        if name == "marnal/vehicules/autres/ae687a75/m2_co" then
            local prior = vehicle:GetSubMaterial(index-1)
            if prior == "" then
                api.finishes[vehicle] = {index=index-1, prior=prior}
                vehicle:SetSubMaterial(index-1, MarnalPackChemins.Material(FINISH))
            end
            break
        end
    end
end

function api.Remove(vehicle)
    for _, wheel in ipairs(api.displayWheels[vehicle] or {}) do if IsValid(wheel) then wheel:Remove() end end
    api.displayWheels[vehicle] = nil
    if IsValid(api.suspensions[vehicle]) then api.suspensions[vehicle]:Remove() end
    api.suspensions[vehicle]=nil
    if IsValid(api.weapons[vehicle]) then api.weapons[vehicle]:Remove() end
    api.weapons[vehicle]=nil
    if IsValid(api.hulls[vehicle]) then api.hulls[vehicle]:Remove() end
    api.hulls[vehicle]=nil
    local overlay = api.tracked[vehicle]
    if IsValid(overlay) then overlay:Remove() end
    api.tracked[vehicle] = nil
    api.ReleaseFinish(vehicle)
    if api.recoil[vehicle] and IsValid(vehicle) and vehicle:GetModel()==BASE then vehicle:SetPoseParameter("mg_shot",0) end
    api.recoil[vehicle] = nil
end

function api.Clear()
    for vehicle in pairs(api.suspensions) do api.Remove(vehicle) end
    for vehicle in pairs(api.tracked) do api.Remove(vehicle) end
    for vehicle in pairs(api.hulls) do api.Remove(vehicle) end
    for vehicle in pairs(api.weapons) do api.Remove(vehicle) end
    for vehicle in pairs(api.recoil) do api.Remove(vehicle) end
end

function api.CreateSuspension(vehicle)
    if not IsValid(vehicle) or vehicle:GetModel()~=BASE then return end
    local suspension=api.suspensions[vehicle]
    if not IsValid(suspension) then
        suspension=ClientsideModel("models/marnal/vehicules/mrp/griffon_hornet_suspension.mdl",RENDERGROUP_OPAQUE)
        if not IsValid(suspension) then return end
        suspension:SetNoDraw(true);suspension:SetParent(vehicle);suspension:AddEffects(EF_BONEMERGE)
        suspension:SetLocalPos(vector_origin);suspension:SetLocalAngles(angle_zero)
        api.suspensions[vehicle]=suspension
    end
    return suspension
end

function api.CreateHull(vehicle)
    if not IsValid(vehicle) or vehicle:GetModel()~=BASE then return end
    local hull=api.hulls[vehicle]
    if not IsValid(hull) then
        hull=ClientsideModel("models/marnal/vehicules/mrp/griffon_hornet_hull.mdl",RENDERGROUP_OPAQUE)
        if not IsValid(hull) then return end
        hull:SetNoDraw(true);hull:SetParent(vehicle);hull:AddEffects(EF_BONEMERGE)
        hull:SetLocalPos(vector_origin);hull:SetLocalAngles(angle_zero)
        api.hulls[vehicle]=hull
    end
    hull:SetSkin(vehicle:GetSkin())
    return hull
end

function api.CreateM2(vehicle)
    if not IsValid(vehicle) or vehicle:GetModel()~=BASE or vehicle:GetBodygroup(1)~=0 then return end
    local weapon=api.weapons[vehicle]
    if IsValid(weapon) then return weapon end
    weapon=ClientsideModel("models/marnal/vehicules/mrp/griffon_hornet_m2.mdl",RENDERGROUP_OPAQUE)
    if not IsValid(weapon) then return end
    weapon:SetNoDraw(true);weapon:SetParent(vehicle);weapon:AddEffects(EF_BONEMERGE)
    weapon:SetLocalPos(vector_origin);weapon:SetLocalAngles(angle_zero)
    api.weapons[vehicle]=weapon
    return weapon
end

function api.Create(vehicle)
    if not IsValid(vehicle) or vehicle:GetModel() ~= BASE or vehicle:GetBodygroup(1) ~= 0 then return end
    api.ApplyFinish(vehicle)
    local overlay = api.tracked[vehicle]
    if IsValid(overlay) then overlay:SetSkin(vehicle:GetSkin());return overlay end
    overlay = ClientsideModel(MarnalPackChemins.Model(MODEL), RENDERGROUP_OPAQUE)
    if not IsValid(overlay) then return end
    overlay:SetNoDraw(true)
    overlay:SetParent(vehicle)
    overlay:AddEffects(EF_BONEMERGE)
    overlay:SetLocalPos(vector_origin)
    overlay:SetLocalAngles(angle_zero)
    overlay:SetSkin(vehicle:GetSkin())
    api.tracked[vehicle] = overlay
    return overlay
end

-- One drawing path shared by real vehicles, Sandbox props and explicit menu
-- previews. The stripped base is not a complete renderable on its own.
function api.DrawParts(vehicle, displayWheels)
    if not IsValid(vehicle) or vehicle:GetModel() ~= BASE then return end
    vehicle:SetupBones()
    local hull=api.CreateHull(vehicle)
    if IsValid(hull) then hull:SetupBones();hull:DrawModel() end
    local suspension=api.CreateSuspension(vehicle)
    if IsValid(suspension) then suspension:SetupBones();suspension:DrawModel() end
    if vehicle:GetBodygroup(1)==0 then
        local detail=api.Create(vehicle)
        if IsValid(detail) then
            local spent=vehicle:GetNW2Int("GriffonSmokePairsSpent",0)
            if detail.GriffonSmokeSpent~=spent then
                for i=1,4 do
                    local group=detail:FindBodygroupByName("smoke_pair_"..i)
                    if group>=0 then detail:SetBodygroup(group,i<=spent and 1 or 0) end
                end
                detail.GriffonSmokeSpent=spent
            end
            detail:SetupBones()
            detail:DrawModel()
        end
        local weapon=api.CreateM2(vehicle)
        if IsValid(weapon) then weapon:SetupBones();weapon:DrawModel() end
    else
        if IsValid(api.weapons[vehicle]) then api.weapons[vehicle]:Remove() end
        api.weapons[vehicle]=nil
        if IsValid(api.tracked[vehicle]) then api.tracked[vehicle]:Remove() end
        api.tracked[vehicle]=false
        api.ReleaseFinish(vehicle)
    end
    if not displayWheels then return end
    -- Real LVS vehicles own their wheels. Only bare Sandbox props need these.
    local wheels=api.displayWheels[vehicle]
    if not wheels then
        wheels={};api.displayWheels[vehicle]=wheels
        for i=1,6 do
            local wheel=ClientsideModel("models/marnal/vehicules/mrp/493d5e8031ce42ede1bdd8ad.mdl",RENDERGROUP_OPAQUE)
            if IsValid(wheel) then wheel:SetNoDraw(true);wheels[i]=wheel end
        end
    end
    local scale=vehicle:GetModelScale()
    for i,wheel in pairs(wheels) do
        if IsValid(wheel) then
            local axle=math.ceil(i/2);local side=i%2==1 and 1 or -1
            local x=({86,-30,-95})[axle]
            wheel:SetPos(vehicle:LocalToWorld(Vector(x,42*side,31)*scale))
            wheel:SetAngles(vehicle:LocalToWorldAngles(Angle(0,90*side-90,0)))
            wheel:SetModelScale(scale);wheel:SetupBones();wheel:DrawModel()
        end
    end
end

local function track(vehicle)
    if not IsValid(vehicle) then return end
    if vehicle:GetClass()==CLASS or vehicle:GetClass()==UNARMED or vehicle:GetModel()==BASE then
        api.tracked[vehicle]=api.tracked[vehicle] or false
    end
end
local function discover()
    for _,vehicle in ipairs(ents.FindByModel(BASE)) do track(vehicle) end
    for _,vehicle in ipairs(ents.FindByClass(CLASS)) do track(vehicle) end
    for _,vehicle in ipairs(ents.FindByClass(UNARMED)) do track(vehicle) end
end
hook.Add("InitPostEntity",NAME,discover)
hook.Add("NetworkEntityCreated",NAME,track)
hook.Add("OnEntityCreated",NAME,function(vehicle) timer.Simple(0,function() track(vehicle) end) end)
hook.Add("EntityRemoved",NAME,api.Remove)
hook.Add("PostCleanupMap",NAME,function() api.Clear();timer.Simple(0,discover) end)
hook.Add("ShutDown",NAME,api.Clear)
-- Handles SetModel after creation and entities restored by map cleanup/fullupdate.
timer.Create(NAME..".Discover",1,0,discover)
hook.Add("PostDrawOpaqueRenderables",NAME,function(depth,sky,sky3d)
    -- A 2D sky can mark the main world pass as sky=true (e.g. rp_highland_doors).
    -- Reject actual 3D skybox/depth passes only; otherwise the whole hull vanishes.
    if depth or sky3d then return end
    for vehicle in pairs(api.tracked) do
        if not IsValid(vehicle) or vehicle:GetModel()~=BASE then api.Remove(vehicle)
        elseif not vehicle:IsDormant() and not vehicle:GetNoDraw() then
            api.DrawParts(vehicle,vehicle:GetClass()~=CLASS and vehicle:GetClass()~=UNARMED)
        end
    end
end)
discover()

