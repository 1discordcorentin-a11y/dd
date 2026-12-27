-- oink.industries
-- lua source: addons/marnal_physblood/lua/autorun/zzz_marnal_blood.lua
if SERVER then AddCSLuaFile() end
hook.Add("Initialize","MarnalMedical.PhysBlood",function()
    if not MarnalMedical or not GHMPB then
        ErrorNoHalt("[Medical] Chargement incomplet de PhysBlood ou du module médical.\n")
        return
    end
-- GHM PhysBlood 3824094759, version vérifiée 1.26.10.
-- Les dégâts/PV restent gérés par le système médical. Sang = rendu visuel.
MarnalMedical.BloodConfig = {
    OnlyMedicalStates = true, -- Blessés au sol et cadavres uniquement.
    SkipBodyMesh = true, -- Avec GroundOnly : ne lit pas le maillage complet des tenues (gel à la première blessure de chaque modèle).
    GroundOnly = true, -- Sol uniquement : ni tenues, corps, armes, murs, ni écran.
    Enabled = true,
    WorkshopID = "3824094759",
    BleedScale = 0.7,
    InitialPreset = 2, -- 1 Low / 2 Medium / 3 High / 4 Ultra ; première connexion.
    AdaptiveQuality = true,
    VideoMemoryMB = 768,
    StopAfterBandage = true,
    CleanAtHospital = true,
    AutomaticPopups = false,
    BodyTrailWidth = 8,
    BodyTrailSpacing = 3,
    HandTrails = true,
    HandTrailInterval = 0.10,
    HandTrailRange = 1800,
    HandTrailWidth = 1.3,
    HandTrailVolume = 120,
}

if CLIENT then
-- Le solveur GHM conserve les écoulements au sol. Ses passes de modèles et
-- ses dépôts sur les entités sont exclus, quel que soit le preset graphique.
local M, C = MarnalMedical, MarnalMedical.BloodConfig
local function ground(pos, normal, trace)
    if not pos or not normal or normal.z < 0.55 then return false end
    if trace then
        return trace.Hit and not trace.HitSky and not trace.StartSolid
            and (trace.HitWorld or (IsValid(trace.Entity) and trace.Entity:IsWorld()))
    end
    local hit = util.TraceLine({start = pos + normal * 2, endpos = pos - normal * 3, mask = MASK_SOLID_BRUSHONLY})
    return hit.Hit and hit.HitWorld and not hit.HitSky and not hit.StartSolid and hit.HitNormal.z >= 0.55
end
M.BloodGroundSurface = ground

local function install()
    local G = GHMPB
    if not G or not G.Entities or not G.Surfaces then return end
    local function wrap(owner, name, filter)
        if not owner or not isfunction(owner[name]) then return end
        local key = "MarnalGroundOnly_" .. name
        if owner[key] == owner[name] then return end
        local original = owner[name]
        local fn = function(...)
            if C.GroundOnly and (not filter or not filter(...)) then return false end
            return original(...)
        end
        owner[name], owner[key] = fn, fn
    end
    for _, name in ipairs({"Impact", "DrawStatic", "DrawOverlays", "RawDrawStatic", "RawDrawOverlays", "DrawViewModel"}) do
        wrap(G.Entities, name)
    end
    wrap(G.Lite, "BodyImpact")
    for _, name in ipairs({"Add", "FromBullet", "Draw"}) do wrap(G.Holes, name) end
    for _, name in ipairs({"FromHit", "HandsBloodNow", "Splat", "Draw"}) do wrap(G.Screen, name) end
    -- Les soldats debout ne doivent pas ramasser puis répandre du sang.
    for _, owner in ipairs({G.Hands, G.Foot, G.Props, G.Tyres}) do wrap(owner, "Update") end
    -- Pas de jets, gouttes à l'écran ou films en suspension. La simulation
    -- des particules continue pour alimenter les flaques sur le vrai sol.
    for _, owner in ipairs({G.Particles, G.Streams, G.Tendrils, G.Water, G.VAT}) do
        wrap(owner, "Draw") wrap(owner, "DrawPass")
    end
    wrap(G.Dust, "DrawStatic") wrap(G.Dust, "DrawLive")
    wrap(G.Surfaces, "Impact", function(pos, normal, _, _, _, _, _, _, _, trace)
        return ground(pos, normal, trace)
    end)
    wrap(G.Forensic, "CRBDecal", function(pos, normal, _, ent)
        return (not IsValid(ent) or ent:IsWorld()) and ground(pos, normal)
    end)
    wrap(G.SplatMesh, "Lay", function(pos, normal) return ground(pos, normal) end)
    -- À la première blessure de chaque modèle, GHM lit tous ses sommets d'un coup pour coller le sang à la tenue.
    -- Ce sang n'est jamais affiché ici : on garde le point d'impact et l'os, comme GHM le fait quand la lecture échoue.
    local U = G.U
    if U and isfunction(U.SnapToMesh) and U.MarnalSnapToMesh ~= U.SnapToMesh then
        local original, queue = U.SnapToMesh, U.QueueMesh
        local function snap(ent, pos, nrm, bone, force)
            if not (C.GroundOnly and C.SkipBodyMesh) then return original(ent, pos, nrm, bone, force) end
            if IsValid(ent) and pos then bone = bone or U.NearestBone(ent, pos) end
            return pos, nrm, bone
        end
        U.SnapToMesh, U.MarnalSnapToMesh = snap, snap
        if isfunction(queue) then
            U.QueueMesh = function(ent)
                if not (C.GroundOnly and C.SkipBodyMesh) then return queue(ent) end
                -- Garder la préparation légère du squelette que faisait la même file.
                if IsValid(ent) and G.Anatomy and G.Anatomy.GetSkeleton then pcall(G.Anatomy.GetSkeleton, ent) end
            end
        end
    end
    if not C.GroundOnly then return end
    -- Retirer les anciens proxies sans modifier les matériaux/skinnages PM.
    G.Entities.Clear()
    if G.Lite then G.Lite.ClearBodies() end
    if G.Holes then G.Holes.Clear() end
    if G.Screen then G.Screen.Clear() G.Screen.vmQueue = {} end
    hook.Remove("PostDrawViewModel", "ghmpb_vmblood")
    hook.Remove("PostDrawPlayerHands", "ghmpb_vmblood")
    hook.Remove("RenderScreenspaceEffects", "ghmpb_screen")

end
install()
hook.Add("InitPostEntity", "MarnalMedical.BloodGroundOnly", install)

end
-- Adaptateur indépendant : fichiers de GHM PhysBlood conservés sans modification.
local M,C=MarnalMedical,MarnalMedical.BloodConfig
function M.AllowsBlood(ent)
    if not IsValid(ent) then return false end
    if not C.OnlyMedicalStates then return true end
    if ent:IsPlayer() then return M.IsDown(ent) or M.IsArrest(ent) or not ent:Alive() end
    return ent:GetNW2Bool("MarnalMedical.AnimatedCorpse") or ent:IsRagdoll() or ent:GetClass()=="prop_ragdoll"
end
local function scopeBlood()
    local blood=GHMPB if not blood then return end
    if blood.BloodTypeOf and blood.BloodTypeOf~=blood.MarnalMedicalTypeFilter then
        local original=blood.BloodTypeOf
        local wrapper=function(ent) if M.AllowsBlood(ent) then return original(ent) end end
        blood.BloodTypeOf=wrapper blood.MarnalMedicalTypeFilter=wrapper
    end
    if SERVER and blood.HitHookFns then
        local original=blood.HitHookFns.EntityTakeDamage
        if original and original~=blood.MarnalMedicalDamageFilter then
            local wrapper=function(ent,dmg) if M.AllowsBlood(ent) then return original(ent,dmg) end end
            blood.HitHookFns.EntityTakeDamage=wrapper blood.MarnalMedicalDamageFilter=wrapper
            hook.Add("EntityTakeDamage","ghmpb_hit",wrapper)
            if blood.Priority then blood.Priority.Apply() end
        end
    end
end
scopeBlood() hook.Add("InitPostEntity","MarnalMedical.BloodScope",scopeBlood)
if SERVER then
    util.AddNetworkString("MarnalMedical.BloodCare")
    local function configure()
        local G=GHMPB if not G then return end
        G.cv_sv_enable:SetBool(C.Enabled)
        G.cv_sv_players:SetBool(true) G.cv_sv_bleed:SetFloat(C.BleedScale)
        if C.GroundOnly and G.cv_sv_suppress then G.cv_sv_suppress:SetBool(true) end
        G.cv_sv_elecdmg:SetFloat(0) -- Aucun dégât électrique supplémentaire par le sang.
        G.cv_sv_priority:SetBool(true)
        if G.cv_sv_wsid then G.cv_sv_wsid:SetString(C.WorkshopID) end
        if C.Enabled then resource.AddWorkshop(C.WorkshopID) end
    end
    configure() hook.Add("InitPostEntity","MarnalMedical.BloodConfig",configure)
    function M.BloodBeforeDamage(ply,dmg)
        local G=GHMPB
        if C.Enabled and G and G.Priority then G.Priority.RunOnce("EntityTakeDamage",ply,dmg) end
    end
    function M.BloodInterceptedDamage(ply,dmg)
        local G=GHMPB
        if not C.Enabled or not G or not G.HitHookFns or not M.AllowsBlood(ply) then return end
        -- Le premier impact peut avoir été ignoré avant l'entrée à terre.
        -- Rejouer sa collecte dans l'état désormais autorisé, une seule fois.
        if ply.ghmpbPreHealth==nil then G.HitHookFns.EntityTakeDamage(ply,dmg) end
        G.HitHookFns.PostEntityTakeDamage(ply,dmg,true)
    end
    function M.BloodCare(ply,clean)
        if not IsValid(ply) then return end
        local G=GHMPB
        if G and G.Hist then
            G.Hist.bleeders[ply]=nil
            if clean then G.Hist.bodies[ply]=nil ply.ghmpbBH=nil ply.ghmpbBHn=nil end
        end
        ply:SetNW2Float("MarnalMedical.BloodStopped",CurTime())
        net.Start("MarnalMedical.BloodCare") net.WriteEntity(ply) net.WriteBool(clean==true) net.Broadcast()
    end
    hook.Add("MarnalMedicalTreatmentCompleted","MarnalMedical.BloodCare",function(_,patient,kind)
        if kind=="bandage" and C.StopAfterBandage then M.BloodCare(patient,false)
        elseif kind=="hospital" and C.CleanAtHospital then M.BloodCare(patient,true)
        elseif kind=="defib" and not M.IsArrest(patient) then M.BloodCare(patient,false) end
    end)
    hook.Add("PlayerSpawn","MarnalMedical.BloodSpawn",function(ply) M.BloodCare(ply,true) end)
    hook.Add("Paradox:CharacterChanged","MarnalMedical.BloodCharacter",function(ply) M.BloodCare(ply,true) end)
    local nextCleanup=0
    hook.Add("Think","MarnalMedical.BloodScope",function()
        if CurTime()<nextCleanup then return end nextCleanup=CurTime()+0.1
        local history=GHMPB and GHMPB.Hist if not history then return end
        for ent in pairs(history.bleeders or {}) do if not M.AllowsBlood(ent) then history.bleeders[ent]=nil end end
        for ent in pairs(history.bodies or {}) do if not M.AllowsBlood(ent) then history.bodies[ent]=nil end end
    end)
    return
end
local G=GHMPB
if G and not C.AutomaticPopups then
    for _,name in ipairs({"ghmpb_ultra_notice","ghmpb_colour_choice","ghmpb_shadercheck"}) do hook.Remove("InitPostEntity",name) end
end
local initialized=CreateClientConVar("marnal_medical_blood_profile","0",true,false)
hook.Add("InitPostEntity","MarnalMedical.BloodProfile",function()
    if not GHMPB or initialized:GetInt()>=1 then return end
    GHMPB.Menu.ApplyPreset(C.InitialPreset)
    GHMPB.cv.perfadapt:SetBool(C.AdaptiveQuality)
    if GHMPB.cv.vram then RunConsoleCommand(GHMPB.cv.vram:GetName(),tostring(C.VideoMemoryMB)) end
    initialized:SetInt(1)
end)
local corpses=setmetatable({},{__mode="k"})
function M.StopVisualBlood(ply,clean)
    local blood=GHMPB if not blood or not IsValid(ply) then return end
    local b=blood.Wounds.bodies[ply]
    if b then b.emitters={} b.coughUntil=nil b.dead=false b.deathTime=nil end
    if clean then
        local old=corpses[ply]
        if old then blood.Wounds.bodies[old]=nil blood.Entities.Remove(old) corpses[ply]=nil end
        blood.Wounds.bodies[ply]=nil blood.Entities.Remove(ply)
        if blood.Lite and blood.Lite.bodies then blood.Lite.bodies[ply]=nil end
        if ply==LocalPlayer() and blood.Screen then blood.Screen.Clear() end
    end
end
net.Receive("MarnalMedical.BloodCare",function()
    local ply,clean=net.ReadEntity(),net.ReadBool()
    M.StopVisualBlood(ply,clean)
end)
local nextScan=0
local handTrails=setmetatable({},{__mode="k"})
local nextHands=0
M.HandTrailStats=M.HandTrailStats or {prints=0,smears=0}
local function bodyBone(body, name)
    local idx = body:LookupBone("ValveBiped.Bip01_" .. name)
    local mat = idx and body:GetBoneMatrix(idx)
    if mat then return mat:GetTranslation() end
    if idx then return body:GetBonePosition(idx) end
end
local function bodyTrail(blood,ply,body,st,pelvis)
    local chest=bodyBone(body,"Spine2")
    if not chest then st.trailPoint=nil return end
    local center=LerpVector(0.35,pelvis,chest)
    local tr=util.TraceLine({start=center,endpos=center-Vector(0,0,48),filter={ply,body},mask=MASK_SOLID})
    if not M.BloodGroundSurface(tr.HitPos,tr.HitNormal,tr) then st.trailPoint=nil return end
    local previous=st.trailPoint
    if not previous then st.trailPoint=tr.HitPos return end
    local delta=tr.HitPos-previous
    local length=delta:Length()
    if length>38 then st.trailPoint=tr.HitPos return end
    local spacing=math.max(C.BodyTrailSpacing,2)
    local direction=delta:GetNormalized()
    for i=1,math.floor(length/spacing) do
        local point=previous+direction*(i*spacing)
        local ground=util.TraceLine({start=point+Vector(0,0,3),endpos=point-Vector(0,0,4),filter={ply,body},mask=MASK_SOLID})
        if not M.BloodGroundSurface(ground.HitPos,ground.HitNormal,ground) then st.trailPoint=nil return end
        local stroke=direction*(-spacing)
        st.pathLength=(st.pathLength or 0)+spacing
        local width=C.BodyTrailWidth*(0.93+0.12*math.sin(st.pathLength*0.16))
        -- Alternate overlapping wet stains and directional smears. The
        -- handprint stamp has distinct finger grooves and belongs to hands.
        local wet=math.floor(st.pathLength/spacing)%4~=0
        local velocity=wet and (stroke-ground.HitNormal*spacing*0.55) or stroke
        if blood.Surfaces.Impact(ground.HitPos,ground.HitNormal,velocity,width,280,wet and 2 or 3,0,1,0.4,ground,0.6,0) then
            M.HandTrailStats.body=(M.HandTrailStats.body or 0)+1
        end
        st.trailPoint=ground.HitPos
    end
end
hook.Add("Think","MarnalMedical.HandTrails",function()
    if CurTime()<nextHands then return end
    nextHands=CurTime()+math.max(C.HandTrailInterval or 0.1,0.06)
    local blood=GHMPB
    if not C.Enabled or not C.HandTrails or not blood or not blood.Surfaces or not blood.cv.enable:GetBool() then return end
    for _,actor in ipairs(player.GetAll()) do
        local dragged = actor:GetNW2Entity("MarnalMedical.DragBody")
        local pulling = IsValid(dragged)
        local ply = actor
        if pulling then ply = M.CorpsePatient(dragged) end
        local body = pulling and dragged or actor
        if not IsValid(ply) or actor:IsDormant() or body:IsDormant()
            or (pulling and (not M.IsArrest(ply) or ply:GetNW2Entity("MarnalMedical.Corpse") ~= body))
            or (not pulling and (not M.IsDown(ply) or M.IsBusy(ply) or not ply:OnGround()))
            or body:GetPos():DistToSqr(EyePos()) > C.HandTrailRange^2
            or ply:GetNW2Float("MarnalMedical.BloodStopped",0) >= ply:GetNW2Float("MarnalMedical.StateSince",0) then
            handTrails[actor]=nil
            continue
        end
        local st=handTrails[actor]
        if not st or st.body~=body then
            st={body=body,hands={}}
            handTrails[actor]=st
        end
        local pos=body:GetPos()
        if st.origin and pos:DistToSqr(st.origin)<0.25 then continue end
        if st.origin and pos:DistToSqr(st.origin)>38^2 then
            st.hands={}
            st.trailPoint=nil
        end
        local moving=st.origin~=nil
        st.origin=pos
        body:SetupBones()
        local origin=bodyBone(body,"Pelvis")
        if not origin then st.trailPoint=nil continue end
        bodyTrail(blood,ply,body,st,origin)
        if not moving or pulling then continue end
        for _,side in ipairs({"L","R"}) do
            if side=="R" and ply:GetNW2Bool("MarnalMedical.Armed") then st.hands.R=nil continue end
            local pos=bodyBone(body,side.."_Hand")
            if not pos then continue end
            local tr=util.TraceLine({start=pos+Vector(0,0,3),endpos=pos-Vector(0,0,7),filter={ply,body},mask=MASK_SOLID})
            if not tr.Hit or tr.HitSky or tr.StartSolid or tr.HitNormal.z<0.5 then st.hands[side]=nil continue end
            local previous=st.hands[side]
            local segment=previous and previous-tr.HitPos
            if segment and segment:LengthSqr()<1.5^2 then continue end
            st.hands[side]=tr.HitPos
            if segment and segment:LengthSqr()>30^2 then continue end
            local kind=segment and 3 or 5
            local direction=segment or ply:EyeAngles():Forward()
            -- Empreintes et traînées du solveur GHM, au vrai contact du sol.
            -- Pas de plans transparents superposés à la surface.
            local ok=blood.Surfaces.Impact(tr.HitPos,tr.HitNormal,direction,segment and C.HandTrailWidth or 2.8,C.HandTrailVolume,
                kind,segment and 5 or (side=="L" and -2 or 2),1,0.4,tr,0.6,0)
            if ok then local key=segment and "smears" or "prints" M.HandTrailStats[key]=M.HandTrailStats[key]+1 end
        end
    end
end)
hook.Add("Think","MarnalMedical.BloodBodies",function()
    if CurTime()<nextScan then return end nextScan=CurTime()+0.1
    local blood=GHMPB if not C.Enabled or not blood or not blood.Render then return end
    for ent in pairs(blood.Wounds.bodies) do
        if IsValid(ent) and not M.AllowsBlood(ent) then M.StopVisualBlood(ent,true) end
    end
    for _,ply in ipairs(player.GetAll()) do
        local body=ply:GetNW2Entity("MarnalMedical.Corpse")
        if M.IsArrest(ply) and IsValid(body) then
            if corpses[ply]~=body then
                blood.Wounds.OnDeath(ply)
                blood.Render.Transfer(ply,body,false,ply:EntIndex())
                corpses[ply]=body
            end
        elseif not M.IsArrest(ply) and corpses[ply] then
            blood.Render.Transfer(corpses[ply],ply,true)
            M.StopVisualBlood(ply,false) corpses[ply]=nil
        end
    end
end)

end)

