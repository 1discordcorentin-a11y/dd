-- oink.industries
-- lua source: addons/marnal_vehicules/lua/autorun/client/cl_marnal_t90_driver_episcope.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
-- Keep the Leclerc's original glass and camera. Only the T-90 needs an
-- exterior optical path: its hull lies directly behind the transplanted glass.
MarnalMRPDriverEpiscopeView = nil
local hookName = "MarnalT90DriverEpiscope"
local profile = {
        group = "driver_episcope", bone = "root",
        eye = Vector(49.9541969, 47.2022209, -0.0568290), forward = Vector(1.0000000, 0.0000000, 0.0000000),
        panes = {
            {Vector(58.0176416, 46.0965912, 11.2628081), 0.967940430, 0.545705336},
            {Vector(58.0176430, 48.3240806, 11.2628107), 0.967940430, 0.453623565},
            {Vector(62.6279120, 46.0965108, 6.9875559), 0.685275440, 0.529081425},
            {Vector(62.6279139, 48.3241647, 6.9875577), 0.685275440, 0.470491567},
            {Vector(64.2571718, 46.0964766, 3.6534854), 0.586469548, 0.525769574},
            {Vector(64.2571738, 48.3242016, 3.6534867), 0.586469548, 0.473852047},
            {Vector(64.3571320, 46.0964689, -3.6998610), 0.415687734, 0.525590958},
            {Vector(64.3571340, 48.3242141, -3.6998608), 0.415687734, 0.474033286},
            {Vector(62.4757589, 46.0965155, -7.3651675), 0.305446599, 0.529434797},
            {Vector(62.4757607, 48.3241690, -7.3651679), 0.305446599, 0.470133007},
            {Vector(58.0719555, 46.0965405, -11.8526412), 0.015637649, 0.545401910},
            {Vector(58.0719567, 48.3241465, -11.8526423), 0.015637649, 0.453931446},
        }
    }
local indices = {12,9,11,9,12,10,8,5,7,5,8,6,4,1,3,1,4,2}
local active, rendering, lastFrame, rt, picture, width, height
local DRIVER_OPTIC = Vector(150,0,53.2176)
local driverView = {x=0,y=0,znear=2,drawviewmodel=false,drawhud=false,drawmonitors=false,dopostprocess=true}
local maskMaterial = CreateMaterial("marnal_t90_glass_mask", "UnlitGeneric", {
    ["$basetexture"]="color/white", ["$nocull"]="1"
})

local function station(origin)
    local ply=LocalPlayer()
    if not IsValid(ply) or ply:GetViewEntity()~=ply then return end
    local seat=ply:GetVehicle()
    local tank=IsValid(seat) and ply:lvsGetVehicle()
    if not IsValid(tank) or tank:GetClass()~="marnal_mrp_lvs_wheeldrive_rp_t90m"
        or tank:GetDriver()~=ply or tank:GetDriverSeat()~=seat
        or seat:GetThirdPersonMode() or tank:GetPoseParameter("hatch1")>0.01 then return end
    local eye=tank:GetAttachment(tank:LookupAttachment("driver_eye"))
    if not eye or origin:DistToSqr(eye.Pos)>4 then return end
    return tank
end

hook.Add("RenderScene",hookName,function(origin,angles,fov)
    if rendering then return end
    active=station(origin)
    if not IsValid(active) or lastFrame==FrameNumber() then return end
    lastFrame=FrameNumber()
    if not rt or width~=ScrW() or height~=ScrH() then
        width,height=ScrW(),ScrH()
        rt=GetRenderTargetEx("marnal_t90_optical_view_"..width.."x"..height,width,height,
            RT_SIZE_LITERAL,MATERIAL_RT_DEPTH_SEPARATE,bit.bor(4,8,256,512),0,IMAGE_FORMAT_BGRA8888)
        picture=CreateMaterial("marnal_t90_optical_glass_"..width.."x"..height,"UnlitGeneric",{
            ["$basetexture"]=rt:GetName(),["$ignorez"]="1"
        })
    end
    rendering=true
    render.PushRenderTarget(rt)
    render.Clear(0,0,0,255,true,true)
    driverView.origin=active:LocalToWorld(DRIVER_OPTIC)
    driverView.angles,driverView.w,driverView.h,driverView.fov=angles,width,height,fov
    render.RenderView(driverView)
    render.PopRenderTarget()
    rendering=false
end)

hook.Add("PostDrawTranslucentRenderables",hookName,function(depth,sky,sky3d)
    if rendering or depth or sky or sky3d or not IsValid(active) or not picture
        or station(EyePos())~=active then return end
    local bone=active:LookupBone("root")
    local matrix=bone and active:GetBoneMatrix(bone)
    if not matrix then return end
    -- Write only the three glass silhouettes, respecting the interior's depth.
    -- Project the full-resolution scene through that mask, so moving the head
    -- behaves like the native Leclerc windows, without a stretched monitor UV.
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(255)
    render.SetStencilTestMask(255)
    render.SetStencilReferenceValue(1)
    render.SetStencilCompareFunction(STENCIL_ALWAYS)
    render.SetStencilPassOperation(STENCIL_REPLACE)
    render.SetStencilFailOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)
    render.OverrideColorWriteEnable(true,false)
    render.OverrideDepthEnable(true,false)
    render.SetMaterial(MarnalPackChemins.Material(maskMaterial))
    mesh.Begin(MATERIAL_TRIANGLES,6)
    for _,index in ipairs(indices) do
        mesh.Position(matrix*profile.panes[index][1])
        mesh.Color(255,255,255,255)
        mesh.AdvanceVertex()
    end
    mesh.End()
    render.OverrideDepthEnable(false,false)
    render.OverrideColorWriteEnable(false,false)
    render.SetStencilCompareFunction(STENCIL_EQUAL)
    render.SetStencilPassOperation(STENCIL_KEEP)
    cam.Start2D()
    surface.SetDrawColor(255,255,255,255)
    surface.SetMaterial(MarnalPackChemins.Material(picture))
    surface.DrawTexturedRect(0,0,ScrW(),ScrH())
    cam.End2D()
    render.SetStencilEnable(false)
    render.SetStencilWriteMask(255)
    render.SetStencilTestMask(255)
    render.SetStencilReferenceValue(0)
    render.SetStencilCompareFunction(STENCIL_ALWAYS)
end)

-- Retain the seven native commander optics.
do
-- Live exterior images on the native T-90M optical glass. The original
-- interior, camera attachments, turret movement and hatch remain in use.
local hookName = "MarnalT90CommanderEpiscope"

local profiles={
driver={{bone=0,center=Vector(68.7928391,47.1998329,0.0035063),outside=Vector(75.0000000,59.5000000,0.0000187),forward=Vector(75.9999949,59.5000000,0.0032214),up=Vector(75.0000000,60.5000000,0.0000190),aspect=7.99285934794617,fov=80,vertices={{Vector(68.7528393,46.4266796,6.1830997),1.0000000,1.0000000},{Vector(68.7528393,47.9729863,-6.1763440),-0.0000000,0.0000000},{Vector(68.7528393,47.9729824,6.1831002),1.0000000,0.0000000},{Vector(68.7528393,47.9729863,-6.1763440),-0.0000000,0.0000000},{Vector(68.7528393,46.4266796,6.1830997),1.0000000,1.0000000},{Vector(68.7528393,46.4266835,-6.1763425),0.0000001,1.0000000}}}},
commander={{bone=13,center=Vector(-16.6104779,26.0994626,17.9509969),outside=Vector(-3.9443622,44.4953270,24.9629867),forward=Vector(-4.8192441,44.4953271,24.4786505),up=Vector(-3.9443622,45.4953270,24.9629870),aspect=2.3841792406549382,fov=48,vertices={{Vector(-18.1273873,26.9654213,19.4710992),-0.0000005,0.0000000},{Vector(-15.0235799,26.9654222,16.4696458),0.9999995,0.0000000},{Vector(-15.0235799,25.2335039,16.4696453),0.9999995,1.0000000},{Vector(-15.0235799,25.2335039,16.4696453),0.9999995,1.0000000},{Vector(-18.1273873,25.2335030,19.4710987),-0.0000005,1.0000000},{Vector(-18.1273873,26.9654213,19.4710992),-0.0000005,0.0000000}}},
{bone=13,center=Vector(-16.6389527,26.0994573,34.8385015),outside=Vector(-3.9443622,44.4953270,24.9629867),forward=Vector(-4.7336556,44.4953268,25.5770029),up=Vector(-3.9443622,45.4953270,24.9629870),aspect=2.47176514001002,fov=48,vertices={{Vector(-15.0711662,26.9654160,36.3307219),0.0000004,0.0000000},{Vector(-18.1436015,26.9654169,33.2971602),1.0000004,0.0000000},{Vector(-18.1435996,25.2334986,33.2971597),1.0000001,1.0000000},{Vector(-18.1435996,25.2334986,33.2971597),1.0000001,1.0000000},{Vector(-15.0711662,25.2334977,36.3307214),0.0000004,1.0000000},{Vector(-15.0711662,26.9654160,36.3307219),0.0000004,0.0000000}}},
{bone=13,center=Vector(-6.6561542,26.0994637,14.5047698),outside=Vector(-3.9443622,44.4953270,24.9629867),forward=Vector(-4.1953594,44.4953273,23.9949989),up=Vector(-3.9443622,45.4953270,24.9629870),aspect=2.3100542933514485,fov=48,vertices={{Vector(-8.7862348,26.9654229,14.2598258),0.0000002,0.0000000},{Vector(-4.5059919,26.9654227,14.8271533),1.0000002,0.0000000},{Vector(-4.5059919,25.2335044,14.8271528),1.0000002,1.0000000},{Vector(-4.5059919,25.2335044,14.8271528),1.0000002,1.0000000},{Vector(-8.7862348,25.2335046,14.2598253),0.0000002,1.0000000},{Vector(-8.7862348,26.9654229,14.2598258),0.0000002,0.0000000}}},
{bone=13,center=Vector(-7.6510787,26.0994562,38.2151227),outside=Vector(-3.9443622,44.4953270,24.9629867),forward=Vector(-4.2137304,44.4953267,25.9260240),up=Vector(-3.9443622,45.4953270,24.9629870),aspect=2.3143056545709344,fov=48,vertices={{Vector(-5.4940857,26.9654155,37.9434892),-0.0000002,0.0000000},{Vector(-9.7865204,26.9654153,38.4097138),0.9999998,0.0000000},{Vector(-9.7865204,25.2334970,38.4097133),0.9999998,1.0000000},{Vector(-9.7865204,25.2334970,38.4097133),0.9999998,1.0000000},{Vector(-5.4940857,25.2334972,37.9434886),-0.0000002,1.0000000},{Vector(-5.4940857,26.9654155,37.9434892),-0.0000002,0.0000000}}},
{bone=13,center=Vector(1.1525922,26.0994625,18.2074819),outside=Vector(-3.9443622,44.4953270,24.9629867),forward=Vector(-3.3420709,44.4953272,24.1647103),up=Vector(-3.9443622,45.4953270,24.9629870),aspect=2.438166220603341,fov=48,vertices={{Vector(-0.2857255,26.9654222,16.6082925),-0.0000002,0.0000000},{Vector(2.5427263,26.9654212,19.8705320),0.9999998,0.0000000},{Vector(2.5427263,25.2335028,19.8705314),0.9999998,1.0000000},{Vector(2.5427263,25.2335028,19.8705314),0.9999998,1.0000000},{Vector(-0.2857255,25.2335038,16.6082920),-0.0000002,1.0000000},{Vector(-0.2857255,26.9654222,16.6082925),-0.0000002,0.0000000}}},
{bone=13,center=Vector(1.1071622,26.0994574,34.6332097),outside=Vector(-3.9443622,44.4953270,24.9629867),forward=Vector(-3.4813504,44.4953267,25.8493389),up=Vector(-3.9443622,45.4953270,24.9629870),aspect=2.3194637628800683,fov=48,vertices={{Vector(2.5025195,26.9654170,32.9663319),-0.0000003,0.0000000},{Vector(-0.3252355,26.9654160,36.2291760),0.9999997,0.0000000},{Vector(-0.3252355,25.2334977,36.2291755),0.9999997,1.0000000},{Vector(-0.3252355,25.2334977,36.2291755),0.9999997,1.0000000},{Vector(2.5025195,25.2334987,32.9663314),-0.0000003,1.0000000},{Vector(2.5025195,26.9654170,32.9663319),-0.0000003,0.0000000}}},
{bone=13,center=Vector(4.0650609,26.0994600,26.3655725),outside=Vector(-3.9443622,44.4953270,24.9629867),forward=Vector(-2.9593514,44.4953269,25.1354795),up=Vector(-3.9443622,45.4953270,24.9629870),aspect=2.458067140474025,fov=48,vertices={{Vector(4.0380703,26.9654198,24.1998691),0.0000000,0.0000000},{Vector(4.0132505,26.9654184,28.5174770),1.0000000,0.0000000},{Vector(4.0132505,25.2335001,28.5174764),1.0000000,1.0000000},{Vector(4.0132505,25.2335001,28.5174764),1.0000000,1.0000000},{Vector(4.0380703,25.2335015,24.1998685),0.0000000,1.0000000},{Vector(4.0380703,26.9654198,24.1998691),0.0000000,0.0000000}}}}
}

local active, station, rendering, lastFrame
-- Reused every RenderScene: emptied in place instead of a new table per frame
-- for every client, in or out of a T-90. Entries are fixed per pane.
local visible, entries = {}, {}
local targets, materials = {}, {}
-- Panes facing the view (same cone as before) no longer all render every frame:
-- the most aligned refreshes at up to 60 Hz, the others take turns (one per frame,
-- up to 20 Hz each). A pane entering the cone (seat taken, head turned) renders at
-- once, so no glass ever shows black or an old view.
local MIN_PANE_DOT = 0.3
local PRIMARY_INTERVAL = 1 / 60
local SECONDARY_INTERVAL = 1 / 20
local cursor = 0
local toPane = Vector()
local paneView = {
    x = 0, y = 0, h = 256, znear = 2,
    drawviewmodel = false, drawhud = false, drawmonitors = false, dopostprocess = false
}

local function stationAt(origin)
    local ply = LocalPlayer()
    if not IsValid(ply) or ply:GetViewEntity() ~= ply then return end
    local seat = ply:GetVehicle()
    local tank = IsValid(seat) and ply.lvsGetVehicle and ply:lvsGetVehicle()
    if not IsValid(tank) or tank:GetClass() ~= "marnal_mrp_lvs_wheeldrive_rp_t90m"
        or seat:GetThirdPersonMode() then return end
    local name, attachment
    if false then
        name, attachment = "driver", "driver_eye"
    elseif tank:GetMGSeat() == seat and not tank:GetHatch() then
        name, attachment = "commander", "comm_eye"
    else return end
    local eye = tank:GetAttachment(tank:LookupAttachment(attachment))
    if not eye or origin:DistToSqr(eye.Pos) > 4 then return end
    return tank, name
end

local function paneEntry(index, pane)
    local list = entries[station]

    if not list then
        list = {}
        entries[station] = list
    end

    local entry = list[index]

    if not entry then
        entry = {pane = pane, key = station .. index, index = index, seen = -1, renderedAt = 0}
        entry.width = station == "driver" and 1024 or 512
        list[index] = entry
    end

    return entry
end

local function paneDot(matrix, pane, origin, forward)
    toPane:Set(matrix * pane.center)
    toPane:Sub(origin)
    toPane:Normalize()

    return toPane:Dot(forward)
end

local function renderPane(entry, now)
    local key, pane, matrix = entry.key, entry.pane, entry.matrix

    if not targets[key] then
        targets[key] = GetRenderTarget("marnal_t90_native_20261129_" .. key, entry.width, 256)
        materials[key] = CreateMaterial("marnal_t90_native_20261129_" .. key, "UnlitGeneric", {
            ["$basetexture"] = targets[key]:GetName(), ["$nocull"] = "1"
        })
    end

    local exterior = matrix * pane.outside
    paneView.origin = exterior
    paneView.angles = (matrix * pane.forward - exterior):AngleEx(matrix * pane.up - exterior)
    paneView.w, paneView.aspectratio, paneView.fov = entry.width, pane.aspect, pane.fov
    rendering = true
    render.PushRenderTarget(targets[key])
    render.Clear(0, 0, 0, 255, true, true)
    render.RenderView(paneView)
    render.PopRenderTarget()
    rendering = false
    entry.renderedAt = now
end

hook.Add("RenderScene", hookName, function(origin, angles)
    if rendering then return end

    local frame = FrameNumber()

    if lastFrame == frame then return end

    active, station = stationAt(origin)
    for i = #visible, 1, -1 do visible[i] = nil end

    if not IsValid(active) then return end

    lastFrame = frame
    -- Panes sharing a bone (all seven commander ones) share its matrix this frame.
    local forward = angles:Forward()
    local best, bestDot, matrix, matrixBone = nil, -2, nil, nil
    for index, pane in ipairs(profiles[station]) do
        if pane.bone ~= matrixBone then
            matrix, matrixBone = active:GetBoneMatrix(pane.bone), pane.bone
        end

        local dot = matrix and paneDot(matrix, pane, origin, forward) or -2

        if dot >= MIN_PANE_DOT then
            local entry = paneEntry(index, pane)
            entry.matrix = matrix
            entry.entering = entry.seen ~= frame - 1
            entry.seen = frame
            visible[#visible + 1] = entry

            if dot > bestDot then best, bestDot = entry, dot end
        end
    end

    local now = RealTime()
    local first, nextInTurn
    for _, entry in ipairs(visible) do
        local age = now - entry.renderedAt

        if entry.entering or entry == best and age >= PRIMARY_INTERVAL then
            renderPane(entry, now)
        elseif age >= SECONDARY_INTERVAL then
            first = first or entry

            if not nextInTurn and entry.index > cursor then nextInTurn = entry end
        end
    end

    local secondary = nextInTurn or first

    if not secondary then return end

    cursor = secondary.index
    renderPane(secondary, now)
end)

hook.Add("PostDrawTranslucentRenderables", hookName, function(depth, sky, sky3d)
    if rendering or depth or sky or sky3d or not IsValid(active) or stationAt(EyePos()) ~= active then return end
    for _, item in ipairs(visible) do
        local matrix = active:GetBoneMatrix(item.pane.bone)
        if not matrix then continue end
        render.SetMaterial(MarnalPackChemins.Material(materials[item.key]))
        mesh.Begin(MATERIAL_TRIANGLES, 2)
        for _, vertex in ipairs(item.pane.vertices) do
            mesh.Position(matrix * vertex[1])
            mesh.TexCoord(0, vertex[2], vertex[3])
            mesh.Color(255, 255, 255, 255)
            mesh.AdvanceVertex()
        end
        mesh.End()
    end
end)

end

