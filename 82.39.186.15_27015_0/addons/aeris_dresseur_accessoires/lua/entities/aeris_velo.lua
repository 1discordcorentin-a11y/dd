-- oink.industries
-- lua source: addons/aeris_dresseur_accessoires/lua/entities/aeris_velo.lua
-- Vélo Motismart (Pokémon Épée) pilotable : E pour monter / descendre, ZQSD (ou WASD) pour rouler, Sprint = turbo
-- (poussée courte puis recharge, jauge à l'écran), Saut = petit saut, clic gauche = sonnette.
-- Sur l'eau, le vélo flotte et sort ses flotteurs (comme dans le jeu) ; les vélos avec ENT.CanFloat = false coulent.
-- Le vélo est tenu droit par un contrôleur de mouvement (ComputeShadowControl) : pas de vraie physique de roues.
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Vélo Motismart"
ENT.Category = "Aeris"
ENT.Spawnable = true
ENT.Model = "models/aeris/velo/velo_motismart.mdl"
ENT.IsAerisVelo = true
ENT.CanFloat = true

local SPEED_RIDE = 460   -- unités/s (course à pied de GMod : ~320)
local SPEED_TURBO = 650 -- pendant le turbo
local SPEED_BACK = 100
local SPEED_UNDERWATER = 60 -- vélo qui ne flotte pas, au fond de l'eau
local ACCEL = 600
local TURBO_ACCEL = 1200
local TURBO_TIME = 1.5   -- secondes de poussée
local TURBO_COOLDOWN = 5 -- secondes de recharge après la poussée
ENT.TurboTime = TURBO_TIME
ENT.TurboCooldown = TURBO_COOLDOWN
local BRAKE = 600
local TURN_RATE = 110    -- degrés/s
local JUMP_SPEED = 230
local GRAVITY = 600
local STEP_HEIGHT = 18   -- marche franchie sans sauter
local ARRIVE = 0.05      -- secondes pour rejoindre la position visée
local WHEEL_RADIUS = 11  -- rayon des roues du modèle (unités)
local RAD_TO_DEG = 57.2958

-- sons du jeu (événements Wwise Play_PL_Foley_Bicycle_* et Play_PL_Cycling_*)
local SND = {}
for _, name in ipairs({"monter", "descendre", "sonnette", "turbo_charge", "turbo", "turbo_eau", "arret", "arret_eau",
                       "reception", "terre_eau", "eau_terre"}) do
    SND[name] = "aeris/velo/" .. name .. ".wav"
end

-- position du siège (repère du vélo) : à régler en jeu selon le playermodel
local seatX = CreateConVar("aeris_velo_siege_x", "-5", {FCVAR_ARCHIVE, FCVAR_REPLICATED}, "Siège du vélo : avant / arrière")
local debugVar = CreateConVar("aeris_velo_debug", "0", FCVAR_NONE, "Affiche l'état du vélo dans la console (serveur)")
local seatZ = CreateConVar("aeris_velo_siege_z", "26", {FCVAR_ARCHIVE, FCVAR_REPLICATED}, "Siège du vélo : hauteur")

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "Speed")
    self:NetworkVar("Float", 1, "Steer")
    self:NetworkVar("Entity", 0, "Seat")
    self:NetworkVar("Float", 2, "TurboEnd")   -- CurTime de fin de la poussée
    self:NetworkVar("Float", 3, "TurboReady") -- CurTime où le turbo est rechargé
end

if SERVER then
    function ENT:SpawnFunction(ply, tr, className)
        if not tr.Hit then return end
        local ent = ents.Create(className)
        ent:SetPos(tr.HitPos)
        ent:SetAngles(Angle(0, ply:EyeAngles().y, 0))
        ent:Spawn()
        ent:Activate()
        return ent
    end

    function ENT:Initialize()
        self:SetModel(self.Model)
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetUseType(SIMPLE_USE)
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then phys:Wake() end
        self:StartMotionController()
        self.yaw = self:GetAngles().y
        self.vz = 0
        self.aquaGroup = self:FindBodygroupByName("aqua")

        local seat = ents.Create("prop_vehicle_prisoner_pod")
        seat:SetModel("models/nova/airboat_seat.mdl")
        seat:SetKeyValue("vehiclescript", "scripts/vehicles/prisoner_pod.txt")
        seat:SetKeyValue("limitview", "0")
        seat:SetPos(self:LocalToWorld(Vector(seatX:GetFloat(), 0, seatZ:GetFloat())))
        -- un siège Source regarde son +Y : à -90 le pilote regarde l'avant du vélo (+X de l'entité, depuis que le
        -- modèle est compilé avec $origin ... -90 ; avant, studiomdl le tournait de 90° et tout partait de travers)
        seat:SetAngles(self:LocalToWorldAngles(Angle(0, -90, 0)))
        seat:Spawn()
        seat:Activate()
        local seatPhys = seat:GetPhysicsObject()
        if IsValid(seatPhys) then seatPhys:EnableMotion(false) end -- le siège suit le vélo par le parentage seulement
        seat:SetParent(self)
        seat:SetNoDraw(true)
        seat:SetNotSolid(true)
        seat:DrawShadow(false)
        seat.aerisVelo = self
        self:SetSeat(seat)
        self:DeleteOnRemove(seat)
    end

    hook.Add("EntityTakeDamage", "AerisVeloNoDamage", function(target, dmg)
        local inflictor, attacker = dmg:GetInflictor(), dmg:GetAttacker()
        if (IsValid(inflictor) and (inflictor.IsAerisVelo or inflictor.aerisVelo))
            or (IsValid(attacker) and (attacker.IsAerisVelo or attacker.aerisVelo)) then
            return true
        end
    end)

    function ENT:Use(ply)
        local seat = self:GetSeat()
        if IsValid(seat) and IsValid(ply) and ply:IsPlayer() and not IsValid(seat:GetDriver()) then
            ply:EnterVehicle(seat)
            ply:SetNWEntity("aerisVelo", self)
            self:EmitSound(SND.monter)
        end
    end

    -- sons : PhysicsSimulate note l'état (self.now), Think compare à l'état précédent (pas d'EmitSound dans la physique)
    function ENT:Think()
        local seat = self:GetSeat()
        if IsValid(seat) then seat:SetLocalPos(Vector(seatX:GetFloat(), 0, seatZ:GetFloat())) end
        -- un objet physique endormi n'appelle plus PhysicsSimulate : on le réveille ici, sinon le vélo reste figé
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then phys:Wake() end
        if debugVar:GetBool() and self.now and CurTime() > (self.nextDebug or 0) then
            self.nextDebug = CurTime() + 0.5
            local drv = IsValid(seat) and seat:GetDriver() or NULL
            print(string.format("[aeris_velo] pilote=%s vitesse=%.0f virage=%d avant/cote=%s/%s sol=%s eau=%s yaw=%.0f",
                tostring(drv), self.now.speed, self:GetSteer(), tostring(IsValid(drv) and drv.aerisFwd),
                tostring(IsValid(drv) and drv.aerisSide), tostring(self.now.grounded), tostring(self.now.aqua), self.yaw or 0))
        end
        local now, prev = self.now, self.prev
        if now and prev then
            if now.bell and not prev.bell then self:EmitSound(SND.sonnette) end
            if now.turbo and not prev.turbo then
                self:EmitSound(SND.turbo_charge)
                self:EmitSound(now.aqua and SND.turbo_eau or SND.turbo)
            end
            if now.aqua ~= prev.aqua and now.grounded then self:EmitSound(now.aqua and SND.terre_eau or SND.eau_terre) end
            if now.grounded and not prev.grounded and (self.fallSpeed or 0) < -150 then self:EmitSound(SND.reception) end
            if math.abs(prev.speed) > 150 and math.abs(now.speed) < 20 then self:EmitSound(now.aqua and SND.arret_eau or SND.arret) end
        end
        self.prev = now
        self:NextThink(CurTime())
        return true
    end

    local function groundTrace(self, from, driver)
        return util.TraceLine({
            start = from + Vector(0, 0, STEP_HEIGHT + 2),
            endpos = from - Vector(0, 0, 60),
            filter = {self, self:GetSeat(), driver},
            mask = self.CanFloat and bit.bor(MASK_SOLID, MASK_WATER) or MASK_SOLID,
        })
    end

    function ENT:PhysicsSimulate(phys, dt)
        if self:IsPlayerHolding() then
            self.yaw = self:GetAngles().y
            self.goal = nil
            return SIM_NOTHING
        end
        local seat = self:GetSeat()
        local driver = IsValid(seat) and seat:GetDriver() or NULL
        local fwdKey, steer, turbo, jump, bell = 0, 0, false, false, false
        if IsValid(driver) then
            bell = driver:KeyDown(IN_ATTACK)
            local fm, sm = driver.aerisFwd or 0, driver.aerisSide or 0
            if driver:KeyDown(IN_FORWARD) or fm > 0 then fwdKey = fwdKey + 1 end
            if driver:KeyDown(IN_BACK) or fm < 0 then fwdKey = fwdKey - 1 end
            if driver:KeyDown(IN_MOVELEFT) or sm < 0 then steer = steer + 1 end
            if driver:KeyDown(IN_MOVERIGHT) or sm > 0 then steer = steer - 1 end
            turbo = driver:KeyDown(IN_SPEED) or driver.aerisTurbo
            jump = driver:KeyDown(IN_JUMP)
        end

        -- turbo : appui sur Sprint en avançant, si rechargé -> poussée de TURBO_TIME s, puis TURBO_COOLDOWN s de recharge
        local now = CurTime()
        local press = IsValid(driver) and driver.aerisTurboPress
        if IsValid(driver) then driver.aerisTurboPress = nil end
        if (press or turbo and not self.turboHeld) and fwdKey > 0 and now >= self:GetTurboReady()
            and not (Aeris.Hunger and Aeris.Hunger:IsStarving(driver)) then
            self:SetTurboEnd(now + TURBO_TIME)
            self:SetTurboReady(now + TURBO_TIME + TURBO_COOLDOWN)
        end
        self.turboHeld = turbo
        local boosting = now < self:GetTurboEnd()

        -- vitesse et direction ; après la poussée, le vélo redescend doucement à sa vitesse normale
        local speed = self:GetSpeed()
        local target = 0
        if fwdKey > 0 then target = boosting and SPEED_TURBO or SPEED_RIDE elseif fwdKey < 0 then target = -SPEED_BACK end
        local rate = (target == 0 or target * speed < 0) and BRAKE or (boosting and TURBO_ACCEL or ACCEL)
        speed = math.Approach(speed, target, rate * dt)
        self.yaw = self.yaw + steer * TURN_RATE * dt * (speed < -1 and -1 or 1)
        local flatFwd = Angle(0, self.yaw, 0):Forward()

        -- le vélo suit un point but qui avance exactement à la vitesse voulue (viser « position + vitesse » plafonnait
        -- la vitesse réelle : en jeu, 27 km/h quoi qu'il arrive). Bloqué par un mur : le but revient au vélo.
        local pos = self:GetPos()
        self.goal = self.goal or pos
        local lag = self.goal - pos
        lag.z = 0
        local real = phys:GetVelocity():Dot(flatFwd)
        if lag:Length() > 40 and math.abs(real) <= math.abs(speed) * 0.3 then
            self.goal = pos
            speed = real
        end

        -- vélo qui ne flotte pas, sous l'eau : il roule au pas sur le fond
        if not self.CanFloat and bit.band(util.PointContents(pos + Vector(0, 0, 15)), CONTENTS_WATER) ~= 0 then
            speed = math.Clamp(speed, -SPEED_UNDERWATER, SPEED_UNDERWATER)
        end
        self.goal = self.goal + flatFwd * speed * dt

        -- sol (ou surface de l'eau pour un vélo qui flotte) sous le vélo et sous la roue avant : on monte les marches
        local tr = groundTrace(self, pos, driver)
        local trFront = groundTrace(self, pos + flatFwd * 25 * (speed < 0 and -1 or 1), driver)
        local groundZ = tr.Hit and tr.HitPos.z or nil
        if trFront.Hit and (not groundZ or trFront.HitPos.z > groundZ) and trFront.HitPos.z - pos.z < STEP_HEIGHT then
            groundZ = trFront.HitPos.z
        end
        local grounded = groundZ ~= nil and pos.z <= groundZ + 3 and self.vz <= 0
        local z
        if grounded then
            self.vz = jump and JUMP_SPEED or 0
            z = groundZ + self.vz * ARRIVE
        else
            self.fallSpeed = self.vz
            self.vz = self.vz - GRAVITY * dt
            z = pos.z + self.vz * ARRIVE
            if groundZ and z < groundZ then z = groundZ; self.vz = 0 end
        end

        -- sur l'eau : flotteurs sortis
        local aqua = tr.Hit and bit.band(util.PointContents(tr.HitPos - Vector(0, 0, 2)), CONTENTS_WATER) ~= 0
        if self.aquaGroup >= 0 and self:GetBodygroup(self.aquaGroup) ~= (aqua and 1 or 0) then
            self:SetBodygroup(self.aquaGroup, aqua and 1 or 0)
        end

        -- pente du sol, inclinaison dans les virages
        local pitch = grounded and tr.Hit and math.deg(math.asin(math.Clamp(tr.HitNormal:Dot(flatFwd), -1, 1))) or 0
        local roll = -steer * math.Clamp(math.abs(speed) / SPEED_RIDE, 0, 1) * 12

        phys:Wake()
        phys:ComputeShadowControl({
            secondstoarrive = ARRIVE,
            pos = Vector(self.goal.x, self.goal.y, z),
            angle = Angle(pitch, self.yaw, roll),
            maxangular = 5000, maxangulardamp = 10000,
            maxspeed = 100000, maxspeeddamp = 10000,
            dampfactor = 0.8, teleportdistance = 300,
            deltatime = dt,
        })
        self:SetSpeed(speed)
        self.now = {bell = bell, turbo = boosting, aqua = aqua, grounded = grounded, speed = speed}
        self:SetSteer(steer)
        return SIM_NOTHING
    end

    -- touches du pilote lues dans sa commande : KeyDown ne remonte pas toujours Q / D dans un siège
    hook.Add("StartCommand", "AerisVeloInput", function(ply, cmd)
        local veh = ply:GetVehicle()
        if not IsValid(veh) or not IsValid(veh.aerisVelo) then return end
        ply.aerisFwd, ply.aerisSide, ply.aerisTurbo = cmd:GetForwardMove(), cmd:GetSideMove(), cmd:KeyDown(IN_SPEED)
    end)

    -- Sprint n'arrive pas dans un siège : on lit la touche Shift elle-même (appui mémorisé jusqu'au tick physique)
    hook.Add("PlayerButtonDown", "AerisVeloTurbo", function(ply, button)
        if button == KEY_LSHIFT or button == KEY_RSHIFT then ply.aerisTurboPress = true end
    end)

    -- descendre à côté du vélo, pas dedans
    hook.Add("PlayerLeaveVehicle", "AerisVeloExit", function(ply, veh)
        local velo = veh.aerisVelo
        if not IsValid(velo) then return end
        ply:SetNWEntity("aerisVelo", NULL)
        ply:SetPos(velo:LocalToWorld(Vector(0, 30, 4)))
        ply:SetEyeAngles(Angle(0, velo:GetAngles().y, 0))
        velo:EmitSound(SND.descendre)
    end)
end

if CLIENT then
    -- jauge du turbo (pilote seulement) : orange qui se vide pendant la poussée, bleue qui se remplit pendant la
    -- recharge, verte quand le turbo est prêt
    hook.Add("HUDPaint", "AerisVeloTurbo", function()
        if Aeris and Aeris.VeloSeller then return end -- HUD Aeris : velo_seller/client/cl_hud.lua
        local veh = LocalPlayer():GetVehicle()
        local velo = IsValid(veh) and veh:GetParent() or NULL
        if not IsValid(velo) or not velo.IsAerisVelo then return end
        local now, w, h = CurTime(), 260, 14
        local x, y = (ScrW() - w) / 2, ScrH() - 90
        local fill, col, label
        if now < velo:GetTurboEnd() then
            fill, col, label = (velo:GetTurboEnd() - now) / TURBO_TIME, Color(255, 140, 30), "TURBO !"
        elseif now < velo:GetTurboReady() then
            fill, col = 1 - (velo:GetTurboReady() - now) / TURBO_COOLDOWN, Color(80, 150, 230)
            label = string.format("Turbo : recharge %.1f s", velo:GetTurboReady() - now)
        else
            fill, col, label = 1, Color(90, 210, 90), "Turbo prêt (Sprint)"
        end
        draw.RoundedBox(4, x - 2, y - 2, w + 4, h + 4, Color(0, 0, 0, 170))
        draw.RoundedBox(3, x, y, w * math.Clamp(fill, 0, 1), h, col)
        label = label .. string.format("   |   %d km/h", math.abs(velo:GetSpeed()) * 0.068)  -- 1 unité ≈ 1,9 cm
        draw.SimpleTextOutlined(label, "DermaDefaultBold", ScrW() / 2, y - 4, color_white, TEXT_ALIGN_CENTER,
            TEXT_ALIGN_BOTTOM, 1, color_black)
    end)

    -- caméra du pilote toujours dans l'axe du vélo (les angles de vue d'un siège n'ont pas le repère attendu :
    -- en jeu, Z faisait avancer le vélo vers la droite de l'écran). 3e personne : derrière le vélo ; 1re : depuis
    -- les yeux, vers l'avant du vélo (la souris garde le haut / bas).
    hook.Add("CalcVehicleView", "AerisVeloView", function(veh, ply, view)
        local velo = veh:GetParent()
        if not IsValid(velo) or not velo.IsAerisVelo then return end
        local yaw = velo:GetAngles().y
        if veh:GetThirdPersonMode() then
            local target = velo:GetPos() + Vector(0, 0, 35)
            local wanted = target - Angle(15, yaw, 0):Forward() * 110
            local tr = util.TraceHull({start = target, endpos = wanted, mins = Vector(-4, -4, -4), maxs = Vector(4, 4, 4),
                filter = {velo, veh, ply}, mask = MASK_SOLID_BRUSHONLY})
            view.origin = tr.HitPos
            view.angles = Angle(15, yaw, 0)
        else
            view.angles = Angle(view.angles.p, yaw, 0)
        end
        -- poussée du turbo : champ de vision élargi, proportionnel à la vitesse au-dessus de la normale
        view.fov = (view.fov or 75) + math.Clamp((math.abs(velo:GetSpeed()) - SPEED_RIDE) / (SPEED_TURBO - SPEED_RIDE), 0, 1) * 20
        view.drawviewer = veh:GetThirdPersonMode()
        return view
    end)

    local function convar(name, default, help)
        return CreateClientConVar("aeris_velo_" .. name, default, true, false, help)
    end

    local footUp = convar("pied_z", "4", "Pédale : hauteur de la cheville")
    local footFwd = convar("pied_x", "0", "Pédale : décalage avant / arrière de la cheville")
    local hipUp = convar("bassin_z", "10", "Bassin : hauteur au-dessus de la selle")
    local hipBack = convar("bassin_x", "0", "Bassin : recul par rapport à la selle")
    local lean = convar("buste", "35", "Inclinaison du buste vers l'avant (degrés)")
    local kneeOut = convar("genou_ext", "0.25", "Genoux écartés vers l'extérieur")
    local elbowOut = convar("coude_ext", "0.6", "Coudes écartés vers l'extérieur")
    local handUp = convar("main_z", "5", "Main : hauteur par rapport à la poignée")
    local handFwd = convar("main_x", "-5", "Main : décalage avant / arrière par rapport à la poignée")

    local function arc(a, b)
        local axis = a:Cross(b)
        local s = axis:Length()
        if s < 1e-5 then return axis, 0 end
        return axis / s, math.deg(math.atan2(s, a:Dot(b)))
    end

    local function rotVec(v, axis, deg)
        local r = math.rad(deg)
        local c, s = math.cos(r), math.sin(r)
        return v * c + axis:Cross(v) * s + axis * (axis:Dot(v) * (1 - c))
    end

    local function turn(m, axis, deg)
        local ang = m:GetAngles()
        ang:RotateAroundAxis(axis, deg)
        m:SetAngles(ang)
    end

    local descendantsCache = {}

    local function descendants(ply, root)
        local key = ply:GetModel() .. root
        local list = descendantsCache[key]
        if list then return list end
        list = {}
        local inTree = {[root] = true}
        for i = 0, ply:GetBoneCount() - 1 do
            local parent = ply:GetBoneParent(i)
            if parent and inTree[parent] then
                inTree[i] = true
                list[#list + 1] = i
            end
        end
        descendantsCache[key] = list
        return list
    end

    local function solveLimb(ply, bones, target, pole)
        local mA, mB, mC = ply:GetBoneMatrix(bones[1]), ply:GetBoneMatrix(bones[2]), ply:GetBoneMatrix(bones[3])
        if not mA or not mB or not mC then return end

        local H, K0, F0 = mA:GetTranslation(), mB:GetTranslation(), mC:GetTranslation()
        local l1, l2 = (K0 - H):Length(), (F0 - K0):Length()
        local toTarget = target - H
        local d = math.Clamp(toTarget:Length(), 0.01, l1 + l2 - 0.05)
        local u = toTarget:GetNormalized()
        local a = (l1 * l1 - l2 * l2 + d * d) / (2 * d)
        local h = math.sqrt(math.max(l1 * l1 - a * a, 0))
        local p = pole - u * pole:Dot(u)
        p:Normalize()
        local K = H + u * a + p * h
        local F = H + u * d

        local ax1, d1 = arc((K0 - H):GetNormalized(), (K - H):GetNormalized())
        local lowerDir = rotVec((F0 - K0):GetNormalized(), ax1, d1)
        local ax2, d2 = arc(lowerDir, (F - K):GetNormalized())

        local kids = {}
        for _, i in ipairs(descendants(ply, bones[3])) do
            local m = ply:GetBoneMatrix(i)
            if m then kids[#kids + 1] = {i, m} end
        end

        turn(mA, ax1, d1)
        turn(mB, ax1, d1)
        turn(mB, ax2, d2)
        mB:SetTranslation(K)
        turn(mC, ax1, d1)
        turn(mC, ax2, d2)
        mC:SetTranslation(F)

        ply:SetBoneMatrix(bones[1], mA)
        ply:SetBoneMatrix(bones[2], mB)
        ply:SetBoneMatrix(bones[3], mC)

        for _, kid in ipairs(kids) do
            local i, m = kid[1], kid[2]
            local off = rotVec(rotVec(m:GetTranslation() - F0, ax1, d1), ax2, d2)
            turn(m, ax1, d1)
            turn(m, ax2, d2)
            m:SetTranslation(F + off)
            ply:SetBoneMatrix(i, m)
        end
    end

    local LIMBS = {
        legL = {"ValveBiped.Bip01_L_Thigh", "ValveBiped.Bip01_L_Calf", "ValveBiped.Bip01_L_Foot"},
        legR = {"ValveBiped.Bip01_R_Thigh", "ValveBiped.Bip01_R_Calf", "ValveBiped.Bip01_R_Foot"},
        armL = {"ValveBiped.Bip01_L_UpperArm", "ValveBiped.Bip01_L_Forearm", "ValveBiped.Bip01_L_Hand"},
        armR = {"ValveBiped.Bip01_R_UpperArm", "ValveBiped.Bip01_R_Forearm", "ValveBiped.Bip01_R_Hand"}
    }

    local function boneWorld(ent, name)
        local bone = ent:LookupBone(name)
        local m = bone and ent:GetBoneMatrix(bone)
        return m and m:GetTranslation()
    end

    local function limbBones(ply, names)
        local ids = {}
        for i, name in ipairs(names) do
            ids[i] = ply:LookupBone(name)
            if not ids[i] then return end
        end
        return ids
    end

    local function assign(ply, ids, right, p1, p2)
        local m1, m2 = ply:GetBoneMatrix(ids.L[1]), ply:GetBoneMatrix(ids.R[1])
        if not m1 or not m2 then return end
        if (m1:GetTranslation() - m2:GetTranslation()):Dot(right) * (p1 - p2):Dot(right) < 0 then
            return p2, p1
        end
        return p1, p2
    end

    local frameCache = {frame = -1}

    local function bikePoints(velo)
        if frameCache.frame == FrameNumber() and frameCache.velo == velo then return frameCache end

        velo:SetupBones()
        local right, fwd, up = velo:GetRight(), velo:GetForward(), velo:GetUp()
        local pedalL, pedalR = boneWorld(velo, "LPedal2"), boneWorld(velo, "RPedal2")
        if pedalL and pedalR and math.abs((pedalL - pedalR):Dot(right)) < 2 then
            pedalL, pedalR = pedalL - right * 4.3, pedalR + right * 4.3
        end
        local saddle = boneWorld(velo, "Saddle")
        local gripL, gripR = boneWorld(velo, "LHandle2"), boneWorld(velo, "RHandle2")
        if not saddle then
            local gear = boneWorld(velo, "Gear")
            saddle = gear and gear - fwd * 5.2 + up * 12.2
        end
        if not (gripL and gripR) then
            local handle = boneWorld(velo, "Handle")
            if handle then
                local base = handle - fwd * 3 + up * 16.3
                gripL, gripR = base - right * 7.5, base + right * 7.5
            end
        end

        frameCache.frame, frameCache.velo = FrameNumber(), velo
        frameCache.right, frameCache.fwd, frameCache.up = right, fwd, up
        frameCache.pedalL, frameCache.pedalR, frameCache.saddle = pedalL, pedalR, saddle
        frameCache.gripL, frameCache.gripR = gripL, gripR
        frameCache.ok = pedalL and pedalR and saddle and gripL and gripR
        return frameCache
    end

    local function ridingBike(ply)
        local veh = ply:GetVehicle()
        local velo = IsValid(veh) and veh:GetParent() or ply:GetNWEntity("aerisVelo")
        if IsValid(velo) and velo.IsAerisVelo then return velo end
    end

    local limbCache = {}

    local function riderBones(ply)
        local model = ply:GetModel()
        local ids = limbCache[model]
        if ids then return ids end
        ids = {
            pelvis = ply:LookupBone("ValveBiped.Bip01_Pelvis"),
            spine = ply:LookupBone("ValveBiped.Bip01_Spine"),
            legs = {L = limbBones(ply, LIMBS.legL), R = limbBones(ply, LIMBS.legR)},
            arms = {L = limbBones(ply, LIMBS.armL), R = limbBones(ply, LIMBS.armR)}
        }
        limbCache[model] = ids
        return ids
    end

    local function shiftAll(ply, offset)
        for i = 0, ply:GetBoneCount() - 1 do
            local m = ply:GetBoneMatrix(i)
            if m then
                m:SetTranslation(m:GetTranslation() + offset)
                ply:SetBoneMatrix(i, m)
            end
        end
    end

    local function tiltSpine(ply, spine, pivot, axis, tilt)
        local m = ply:GetBoneMatrix(spine)
        if m then
            turn(m, axis, tilt)
            m:SetTranslation(pivot + rotVec(m:GetTranslation() - pivot, axis, tilt))
            ply:SetBoneMatrix(spine, m)
        end
        for _, i in ipairs(descendants(ply, spine)) do
            m = ply:GetBoneMatrix(i)
            if m then
                turn(m, axis, tilt)
                m:SetTranslation(pivot + rotVec(m:GetTranslation() - pivot, axis, tilt))
                ply:SetBoneMatrix(i, m)
            end
        end
    end

    local function solvePair(ply, pair, right, targetL, targetR, center, offset, poleBase, spread)
        if not pair.L or not pair.R then return end
        local tL, tR = assign(ply, pair, right, targetL, targetR)
        if not tL then return end
        local out = right * spread
        local outL = (tL - center):Dot(right) >= 0 and out or -out
        local outR = (tR - center):Dot(right) >= 0 and out or -out
        solveLimb(ply, pair.L, tL + offset, poleBase + outL)
        solveLimb(ply, pair.R, tR + offset, poleBase + outR)
    end

    local MIN_SHIFT_SQR = 0.01

    local function poseRider(ply)
        local velo = ridingBike(ply)
        if not velo then return end

        local pts = bikePoints(velo)
        if not pts.ok then return end
        local right, fwd, up = pts.right, pts.fwd, pts.up

        local ids = riderBones(ply)
        local mPelvis = ids.pelvis and ply:GetBoneMatrix(ids.pelvis)
        if not mPelvis or not ids.spine then return end

        local wanted = pts.saddle + up * hipUp:GetFloat() - fwd * hipBack:GetFloat()
        local residual = wanted - mPelvis:GetTranslation()
        if residual:LengthSqr() > MIN_SHIFT_SQR then shiftAll(ply, residual) end

        local tilt = lean:GetFloat()
        if tilt ~= 0 then
            local axis = up:Cross(fwd)
            axis:Normalize()
            tiltSpine(ply, ids.spine, wanted, axis, tilt)
        end

        local center = velo:GetPos()
        local lift = up * footUp:GetFloat() + fwd * footFwd:GetFloat()
        local hold = up * handUp:GetFloat() + fwd * handFwd:GetFloat()
        solvePair(ply, ids.legs, right, pts.pedalL, pts.pedalR, center, lift, fwd, kneeOut:GetFloat())
        solvePair(ply, ids.arms, right, pts.gripL, pts.gripR, center, hold, -up, elbowOut:GetFloat())
    end

    AerisVelo = AerisVelo or {}
    AerisVelo.PoseRider = poseRider

    local function boneCallback(ent)
        AerisVelo.PoseRider(ent)
    end

    local CALLBACK_VERSION = 7

    hook.Add("PrePlayerDraw", "AerisVeloPedalLegs", function(ply)
        if not ridingBike(ply) then
            ply.aerisVeloCbKey = nil
            return
        end

        local key = ply:GetModel() .. CALLBACK_VERSION
        if ply.aerisVeloCbKey == key then return end
        if ply.aerisVeloLegsCallback then ply:RemoveCallback("BuildBonePositions", ply.aerisVeloLegsCallback) end
        ply.aerisVeloCbKey = key
        ply.aerisVeloLegsCallback = ply:AddCallback("BuildBonePositions", boneCallback)
    end)

    -- roues, pédalier et guidon animés d'après la vitesse (os alignés sur le repère du modèle)
    function ENT:Think()
        local dt = FrameTime()
        -- les os ne sont pas toujours trouvés à la première image (modèle pas encore chargé) : on recherche tant qu'il en manque
        if not self.bones or (not self.bones.FTire and self:GetBoneCount() > 4) then
            self.bones = {}
            for _, name in ipairs({"FTire", "BTire", "Gear", "LPedal2", "RPedal2", "Handle"}) do
                self.bones[name] = self:LookupBone(name)
            end
            self.wheel, self.crank, self.steer = self.wheel or 0, self.crank or 0, self.steer or 0
        end
        local b = self.bones
        local turn = self:GetSpeed() * dt / WHEEL_RADIUS * RAD_TO_DEG
        self.wheel = (self.wheel + turn) % 360
        self.crank = (self.crank + turn * 0.5) % 360
        self.steer = Lerp(math.min(dt * 8, 1), self.steer, self:GetSteer() * 25)
        if b.FTire then self:ManipulateBoneAngles(b.FTire, Angle(self.wheel, 0, 0)) end
        if b.BTire then self:ManipulateBoneAngles(b.BTire, Angle(self.wheel, 0, 0)) end
        if b.Gear then self:ManipulateBoneAngles(b.Gear, Angle(self.crank, 0, 0)) end
        if b.LPedal2 then self:ManipulateBoneAngles(b.LPedal2, Angle(-self.crank, 0, 0)) end -- pédales à plat
        if b.RPedal2 then self:ManipulateBoneAngles(b.RPedal2, Angle(-self.crank, 0, 0)) end
        if b.Handle then self:ManipulateBoneAngles(b.Handle, Angle(0, self.steer, 0)) end
        self:SetNextClientThink(CurTime())
        return true
    end
end

