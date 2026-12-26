-- oink.industries
-- lua source: addons/perfect-hands-3.0.5/lua/mvp/packages/perfecthands/animations/cl_animations.lua
local P = mvp.package.Get()

P.animations = P.animations or {}

local closestBone = nil
local closestBoneDist = 999999
function P.animations.Apply(ply, animationID, targetValue)
    if (not mvp.config.Get("phands.useAnimations")) then
        return
    end

    if (not IsValid(ply)) then
        return
    end
    if (not animationID) then
        return
    end

    if (not P.animations.Get(animationID)) then
        return
    end

    if (ply.mvp_phands_animation_progress ~= targetValue) then
        ply.mvp_phands_animation_progress = Lerp(FrameTime() * (mvp.config.Get("phands.animationSpeed", 5)), ply.mvp_phands_animation_progress, targetValue)
    end

    local oldAnimationID = ply.mvp_phands_animationID_old

    if (oldAnimationID ~= animationID and P.animations.Get(oldAnimationID)) then
       
        for boneName, _ in pairs(P.animations.Get(oldAnimationID)) do
            local bone = ply:LookupBone(boneName)

            if (not bone) then
                continue
            end

            ply:ManipulateBoneAngles(bone, Angle(0, 0, 0))
        end

        if (P.animations.Get(oldAnimationID)["Animation.ZOffset"]) then
            ply:ManipulateBonePosition(P.animations.OsBassin(ply), Vector(0, 0, 0))
        end
    end

    ply.mvp_phands_animationID_old = animationID

    for boneName, angles in pairs(P.animations.Get(animationID)) do
        local bone = ply:LookupBone(boneName)

        if (not bone) then
            continue
        end

        ply:ManipulateBoneAngles(bone, angles * ply.mvp_phands_animation_progress)
    end

    if (P.animations.Get(animationID)["Animation.ZOffset"]) then
        ply:ManipulateBonePosition(P.animations.OsBassin(ply), Vector(0, 0, P.animations.Get(animationID)["Animation.ZOffset"] * ply.mvp_phands_animation_progress))
    end
end

-- LBDH : joueurs ayant un geste en cours ou qui en revient. Le seul endroit ou
-- mvp_phands_animationID est pose cote client est net "mvp.phands.startAnimation"
-- (plus bas) ; la boucle le retire d'elle-meme quand il revient a nil. Avant, le
-- Think parcourait TOUS les joueurs a chaque image (player.GetAll + IsValid +
-- InVehicle + lecture du champ) pour n'en trouver le plus souvent aucun :
-- 0,044 ms par image en moyenne, 0,11 quand il apparait dans le releve.
P.animations.actifs = P.animations.actifs or {}
local actifs = P.animations.actifs

-- rechargement a chaud : reprendre les gestes deja en cours
for _, ply in ipairs(player.GetAll()) do
    if (ply.mvp_phands_animationID ~= nil) then
        actifs[ply] = true
    end
end

hook.Add("Think", "mvp.phands.ApplyAnimations", function()
    if (next(actifs) == nil) then
        return
    end

    if (not mvp.config.Get("phands.useAnimations") or mvp.config.Get("phands.serverAnimations", false)) then
        return
    end

    for ply in pairs(actifs) do
        if (not IsValid(ply) or ply.mvp_phands_animationID == nil) then
            actifs[ply] = nil
            continue
        end
        if (ply:InVehicle()) then
            continue
        end

        local animationID = ply.mvp_phands_animationID

        if (not ply.mvp_phands_animation_progress) then
            ply.mvp_phands_animation_progress = 0
        end

        -- LBDH : verrou des bras sur le buste pendant le geste (cl_verrou.lua)
        if (not ply.mvp_phands_lbdh_verrou) then
            ply.mvp_phands_lbdh_verrou = true
            ply:AddCallback("BuildBonePositions", function(ent)
                P.animations.Verrouiller(ent)
            end)
        end

        if (ply.mvp_phands_animation_playing) then
            P.animations.Apply(ply, animationID, 1)
        else
            P.animations.Apply(ply, animationID, 0)

            -- LBDH : geste termine ET bras revenus au repos -> on lache les os.
            -- Sans ca, tout joueur ayant fait un geste une fois restait traite a
            -- CHAQUE image (angles remis a 0 en boucle, pour toujours). Un autre
            -- addon qui pose les bras, comme le Soldbuch pendant l'ecriture, se
            -- battait avec cette remise a zero : bras qui tremblent en 3e personne.
            if (ply.mvp_phands_animation_progress <= 0.005) then
                ply.mvp_phands_animation_progress = 0
                P.animations.Apply(ply, animationID, 0) -- derniere passe : angles exactement a 0
                ply.mvp_phands_animationID = nil
            end
        end
    end
end)

function P.animations.CreateCamera()
    local ply = LocalPlayer()
    -- LBDH : LocalPlayer() est NULL tant que le client n'a pas fini de charger.
    if (not IsValid(ply)) then return end
    local cameraAng = ply:EyeAngles()
    local savedAng = nil

    local conX = 0
    local conY = -15
    local conZ = 0

    P.animations.cameraActive = true

    hook.Add("Think", "mvp.phands.CameraLook", function()
        if (not ply:Alive()) then
            P.animations.DestroyCamera()
            return
        end

        local weapon = ply:GetActiveWeapon()
        if (IsValid(weapon) and weapon:GetClass() ~= "mvp_perfecthands") then
            P.animations.DestroyCamera()
            return
        end

        local allowFreelook = mvp.config.Get("phands.animationAllowFreelook", true)

        if (allowFreelook and not ply:KeyDown(IN_RELOAD)) then
            if (savedAng) then
                cameraAng = savedAng
            end

            savedAng = nil
            return 
        end

        savedAng = savedAng or ply:EyeAngles()
        ply:SetEyeAngles(savedAng)
    end)
    
    hook.Add("CalcView", "!!!mvp.phands.AnimationView", function(ply, camPos, ang, fov, znear, zfar)
        if (not IsValid(ply) or not cameraAng) then
            return
        end
    
        local camTr = util.TraceLine({
            start = camPos,
            endpos = camPos + (cameraAng:Forward() * 9999),
            filter = ply
        })
    
        local trace = util.TraceHull({
            start = camPos,
            endpos = camPos - cameraAng:Forward() * (100 + conZ) - cameraAng:Right() * conX - cameraAng:Up() * conY,
            filter = { ply:GetActiveWeapon(), ply },
            mins = Vector(-6, -4, -4),
            maxs = Vector(6, 4, 4)
        })

        local pos

        if (trace.Hit) then
            pos = trace.HitPos
        else
            pos = camPos - cameraAng:Forward() * (100 + conZ)
            pos = pos - cameraAng:Right() * (conX)
            pos = pos - cameraAng:Up() * (conY)
        end

        ply:SetEyeAngles( (camTr.HitPos - ply:EyePos()):Angle() )

        return {
            fov = fov,
            drawviewer = true,
            origin = pos,
            angles = cameraAng
        }
    end)

    hook.Add("InputMouseApply", "mvp.phands.ModifyMouseInput", function(cmd, x, y, ang)
        if (not cameraAng) then
            cameraAng = Angle(0, 0, 0)
        end

        cameraAng.p = math.NormalizeAngle(cameraAng.p + y / 50)
        cameraAng.y = math.NormalizeAngle(cameraAng.y - x / 50)

        cameraAng.p = math.Clamp(cameraAng.p, -60, 80)

        return true
    end)
end

function P.animations.DestroyCamera()
    hook.Remove("CalcView", "!!!mvp.phands.AnimationView")
    hook.Remove("Think", "mvp.phands.CameraLook")
    hook.Remove("InputMouseApply", "mvp.phands.ModifyMouseInput")

    P.animations.cameraActive = false
end

net.Receive("mvp.phands.startAnimation", function()
    local anim = net.ReadString()
    local ply = net.ReadEntity()

    -- LBDH : le serveur fait net.Broadcast(), donc un client encore en
    -- chargement le recoit avant d'avoir son propre joueur. ReadEntity et
    -- LocalPlayer() valent alors tous deux NULL, le test d'egalite passait,
    -- et CreateCamera appelait EyeAngles() sur NULL.
    if (not IsValid(ply)) then return end

    ply.mvp_phands_animationID = anim
    ply.mvp_phands_animation_playing = true
    P.animations.actifs[ply] = true -- LBDH : suivi par le Think ci-dessus

    if (ply == LocalPlayer()) then
        P.animations.CreateCamera()
    end
end)

net.Receive("mvp.phands.stopAnimation", function()
    local ply = net.ReadEntity()

    if (not IsValid(ply)) then return end

    ply.mvp_phands_animation_playing = false

    local closestBone = nil
    local closestBoneDist = 999999

    if (ply == LocalPlayer()) then
        P.animations.DestroyCamera()
    end
end)
