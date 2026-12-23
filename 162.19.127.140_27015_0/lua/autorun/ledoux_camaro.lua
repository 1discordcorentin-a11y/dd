-- oink.industries
-- lua source: lua/autorun/ledoux_camaro.lua
-- KAVEN - familles v7 (17/11/2026) : copie auditee de « Famille Ledoux - Camaro ZL1 » (atelier 3840438159). La voiture
-- est declaree par KAVEN sous la classe kvn_camaro_ledoux (commun/23-voitures-police.lua), avec le script du V8 de la
-- Shelby GT500 : le choix du son et le rangement de la Camaro d'origine dans le menu sont retires. Changements KAVEN :
--   * les 3 sieges passagers ne sont ajoutes que si SVMod n'en donne pas deja a ce modele (sinon : deux sieges a la
--     meme place) ;
--   * (v10, 18/11/2026) la mise a jour de l'auteur du 18/11 est reprise : plaques dessinees a chaque image (plus
--     accrochees a la voiture), liste des Camaro relue deux fois par seconde, conduite du script retouchee.
-- Aucun acces reseau, aucun code venu d'ailleurs.
-- [VEHICULE FAMILLE] Famille Ledoux - Chevrolet Camaro ZL1
-- Complete la Camaro ZL1 2017 du Workshop (id 926734864, State Trooper / SGM) sans toucher a son
-- addon ni copier son modele. Sur chaque Camaro ZL1 :
--   - 4 places : la voiture d'origine n'a que le siege du conducteur ; 3 sieges passagers invisibles
--     sont ajoutes (passager avant, deux places arriere). On monte avec la touche "utiliser" pres de
--     la porte : la place libre la plus proche de l'endroit vise ; on descend du bon cote ;
--   - plaques "LEDOUX" noires et dorees a l'avant et a l'arriere (la voiture d'origine n'en a pas) ;
--   - peinte en "Noir Ledoux" a l'apparition (une couleur choisie ensuite est gardee) ;
--   - interieur : sieges en cuir noir matelasse en losanges a surpiqures rouge sang, planche de bord
--     et habillage en cuir noir satine, ciel etoile au plafond (les etoiles scintillent doucement) ;
--   - ecran de la radio anime quand on conduit : demarrage avec le blason, "Bienvenue, <rang>" selon le
--     playermodel Ledoux, puis la vitesse en km/h (ledoux_camaro_ecran 0 cote client pour le couper) ;
--   - son du V8 a compresseur de la Ford Shelby GT500 du pack "TDMCars - Ford" (113999373), si ce
--     pack est installe ; sinon la Camaro garde son son d'origine. La conduite ne change pas.
-- Necessite sur le serveur : la Camaro (926734864) et "SGM Shared Textures" (218869210) ; pour le son,
-- "TDMCars - Ford" (113999373).
-- Reglage serveur : ledoux_camaro_places 0 = pas de sieges ajoutes (si un autre addon gere deja les
-- passagers, comme VCMod).

AddCSLuaFile()

local MODEL = "models/sentry/17camaro.mdl"

-- Positions mesurees sur le modele, dans le repere de la voiture (avant = +Y, droite = +X, haut = +Z).
-- Siege du conducteur (fourni par le jeu) : a gauche, a l'avant.
local DRIVER = Vector(-20, -12, 18.5)
local SEATS = {
    Vector(20, -12, 18.5),  -- passager avant (a droite)
    Vector(-14, -45, 24),   -- arriere gauche
    Vector(14, -45, 24),    -- arriere droite
}
-- plaques : centre de la face avant de la plaque, et son orientation (elle regarde vers l'exterieur)
local PLATES = {
    { pos = Vector(0, -127.5, 31.4), ang = Angle(-12.2, -90, 0) }, -- arriere, sur le coffre (incline)
    { pos = Vector(0, 125.25, 23.0), ang = Angle(0, 90, 0) },      -- avant, au centre du pare-choc
}

local function isCamaro(ent)
    return IsValid(ent) and ent:GetClass() == "prop_vehicle_jeep" and string.lower(ent:GetModel() or "") == MODEL
end

if SERVER then
    local cvSeats = CreateConVar("ledoux_camaro_places", "1", FCVAR_ARCHIVE,
        "Famille Ledoux : 1 = 4 places dans les Camaro ZL1 (3 sieges passagers ajoutes)", 0, 1)
    -- "Noir Ledoux" (le meme noir que la BMW de la famille). Sur les voitures SGM, la couleur de
    -- l'entite ne teinte que la carrosserie : vitres, phares et interieur ne changent pas.
    local BLACK = Color(16, 14, 16)

    local function addSeats(car)
        car.LedouxSeats = {}
        for i, lp in ipairs(SEATS) do
            local seat = ents.Create("prop_vehicle_prisoner_pod")
            if not IsValid(seat) then return end
            seat:SetModel("models/nova/airboat_seat.mdl")
            seat:SetKeyValue("vehiclescript", "scripts/vehicles/prisoner_pod.txt")
            seat:SetKeyValue("limitview", "0")
            seat:SetPos(car:LocalToWorld(lp))
            seat:SetAngles(car:GetAngles())
            seat:Spawn()
            seat:Activate()
            seat:SetParent(car)
            seat:SetNoDraw(true)
            seat:SetNotSolid(true)
            seat:DrawShadow(false)
            local phys = seat:GetPhysicsObject()
            if IsValid(phys) then
                phys:EnableMotion(false)
                phys:EnableCollisions(false)
            end
            seat.LedouxCar = car
            seat.LedouxSeatIndex = i
            car:DeleteOnRemove(seat)
            car.LedouxSeats[i] = seat
        end
    end

    -- interieur (numero de materiau du modele -> materiau de la famille)
    local INTERIOR = {
        [3] = "models/ledx_cars/camaro/ledoux_camaro_interior", -- cuir noir satine, boutons eclaires
        [5] = "models/ledx_cars/camaro/ledoux_camaro_glass",    -- vraies vitres : verre clair fume, reflets
        [8] = "models/ledx_cars/camaro/ledoux_camaro_seat",     -- inserts des sieges : cuir matelasse
    }

    local function setup(ent)
        if not isCamaro(ent) or ent.LedouxSetup then return end
        ent.LedouxSetup = true
        local c = ent:GetColor()
        if c.r == 255 and c.g == 255 and c.b == 255 then -- pas encore de couleur choisie
            ent:SetColor(Color(BLACK.r, BLACK.g, BLACK.b, c.a))
        end
        for index, mat in pairs(INTERIOR) do
            ent:SetSubMaterial(index, mat)
        end
        -- KAVEN : SVMod (qui prepare la voiture a sa creation, avant ce reglage) a-t-il deja ses places passagers ?
        local sv = ent.SV_Data and ent.SV_Data.Seats
        if cvSeats:GetBool() and not (istable(sv) and #sv > 0) then
            addSeats(ent)
        end
    end

    -- just after the car is created (the gamemode has spawned it and placed it)
    hook.Add("OnEntityCreated", "LedouxCamaro.Setup", function(ent)
        -- only cars: every other entity (bullets, effects, props...) is left alone right away
        if not IsValid(ent) or ent:GetClass() ~= "prop_vehicle_jeep" then return end
        timer.Simple(0.2, function()
            if IsValid(ent) then setup(ent) end
        end)
    end)

    local function locked(car)
        local st = car:GetSaveTable()
        return istable(st) and (st.VehicleLocked == true or st.m_bLocked == true)
    end

    -- monter : la place libre la plus proche de l'endroit vise (le volant si c'est lui le plus proche)
    local nextUse = {}
    hook.Add("PlayerUse", "LedouxCamaro.Enter", function(ply, ent)
        if not isCamaro(ent) or not ent.LedouxSeats or ply:InVehicle() then return end
        local now = CurTime()
        if (nextUse[ply] or 0) > now then return end
        local tr = ply:GetEyeTrace()
        local at = (tr.Entity == ent) and tr.HitPos or ply:GetPos()
        local best, bestD = nil, math.huge
        for i, seat in pairs(ent.LedouxSeats) do
            if IsValid(seat) and not IsValid(seat:GetDriver()) then
                local d = ent:LocalToWorld(SEATS[i]):DistToSqr(at)
                if d < bestD then
                    best, bestD = seat, d
                end
            end
        end
        local driverFree = not IsValid(ent:GetDriver())
        if driverFree and ent:LocalToWorld(DRIVER):DistToSqr(at) <= bestD then return end -- au volant
        if not best or locked(ent) then return end
        nextUse[ply] = now + 1
        ply:EnterVehicle(best)
        return false
    end)

    -- descendre du cote de sa place (sinon de l'autre cote, sinon sur le toit)
    hook.Add("PlayerLeaveVehicle", "LedouxCamaro.Exit", function(ply, veh)
        local car = veh.LedouxCar
        if not IsValid(car) or not veh.LedouxSeatIndex then return end
        local lp = SEATS[veh.LedouxSeatIndex]
        local side = lp.x >= 0 and 1 or -1
        local tries = { Vector(side * 64, lp.y, 8), Vector(-side * 64, lp.y, 8), Vector(side * 64, lp.y - 40, 8), Vector(0, lp.y, 84) }
        for _, off in ipairs(tries) do
            local pos = car:LocalToWorld(off)
            local tr = util.TraceHull({
                start = pos, endpos = pos, mins = ply:OBBMins(), maxs = ply:OBBMaxs(),
                filter = { ply, car, veh }, mask = MASK_PLAYERSOLID,
            })
            if not tr.Hit then
                ply:SetPos(pos)
                ply:SetEyeAngles(Angle(0, (pos - car:GetPos()):Angle().y, 0))
                return
            end
        end
    end)

    hook.Add("PlayerDisconnected", "LedouxCamaro.Cleanup", function(ply)
        nextUse[ply] = nil
    end)

    -- ecran de la radio : le client a besoin de savoir qui conduit et depuis quand (demarrage)
    hook.Add("PlayerEnteredVehicle", "LedouxCamaro.Screen", function(ply, veh)
        if not isCamaro(veh) then return end
        veh:SetNWEntity("LedouxDriver", ply)
        veh:SetNWFloat("LedouxStart", CurTime())
    end)
    hook.Add("PlayerLeaveVehicle", "LedouxCamaro.Screen", function(ply, veh)
        if not isCamaro(veh) then return end
        veh:SetNWEntity("LedouxDriver", NULL)
        veh:SetNWFloat("LedouxStop", CurTime())
    end)
    return
end

-- ---------------------------------------------------------------------------
-- Cote client : plaques LEDOUX (avant et arriere) et ciel etoile du plafond, de petits modeles
-- colles a la voiture
-- ---------------------------------------------------------------------------
local PLATE_MODEL = "models/ledx_cars/ledoux_camaro_plate.mdl"
local PARTS = {}
for _, p in ipairs(PLATES) do
    PARTS[#PARTS + 1] = { model = PLATE_MODEL, pos = p.pos, ang = p.ang }
end
-- kit de l'habitacle : ciel etoile, tapis, blasons, plaque, face interieure des vitres et liseret lumineux
-- (vitres translucides + liseret additif : rendu opaque ET translucide)
PARTS[#PARTS + 1] = { model = "models/ledx_cars/ledoux_camaro_headliner.mdl", pos = Vector(0, 0, 0), ang = Angle(0, 0, 0),
    group = RENDERGROUP_BOTH, dist = 1500 }

-- Les pieces ne sont PAS accrochees a la voiture (un modele accroche pouvait se perdre quand la
-- voiture sortait de la vue d'un joueur puis revenait : plaques disparues chez certains joueurs).
-- Elles sont replacees et dessinees a chaque image, avec la voiture.
local PARTS_OF = {}   -- voiture -> { modeles }
local CAMAROS = {}    -- liste des Camaro connues, mise a jour 2 fois par seconde

local function removePlates(car)
    for _, m in pairs(PARTS_OF[car] or {}) do
        if IsValid(m) then m:Remove() end
    end
    PARTS_OF[car] = nil
end

local function partsOf(car)
    local list = PARTS_OF[car]
    if not list then
        list = {}
        PARTS_OF[car] = list
    end
    for i, p in ipairs(PARTS) do
        if not IsValid(list[i]) then
            local m = ClientsideModel(p.model, p.group or RENDERGROUP_OPAQUE)
            if IsValid(m) then
                m:SetNoDraw(true) -- dessine a la main ci-dessous
                list[i] = m
            end
        end
    end
    return list
end

-- (KAVEN, 18/11/2026) la mise a jour de l'auteur relit elle-meme la liste des Camaro (CAMAROS, deux fois par seconde) :
-- notre liste a nous est retiree, l'ecran et la lumiere lisent la sienne.
local nextCheck = 0
hook.Add("Think", "LedouxCamaro.Plates", function()
    local now = RealTime()
    if now < nextCheck then return end
    nextCheck = now + 0.5
    CAMAROS = {}
    for _, car in ipairs(ents.FindByClass("prop_vehicle_jeep")) do
        if isCamaro(car) then CAMAROS[#CAMAROS + 1] = car end
    end
    for car in pairs(PARTS_OF) do -- voitures disparues : on range leurs pieces
        if not IsValid(car) then removePlates(car) end
    end
end)

hook.Add("PostDrawOpaqueRenderables", "LedouxCamaro.Parts", function(depth, sky)
    if depth or sky then return end
    local eye = EyePos()
    for _, car in ipairs(CAMAROS) do
        if IsValid(car) and not car:IsDormant() and not car:GetNoDraw() then
            local d2 = car:GetPos():DistToSqr(eye)
            if d2 < 4000 * 4000 then
                local list = partsOf(car)
                for i, p in ipairs(PARTS) do
                    local m = list[i]
                    if IsValid(m) and d2 < (p.dist or 4000) ^ 2 then
                        m:SetPos(car:LocalToWorld(p.pos))
                        m:SetAngles(car:LocalToWorldAngles(p.ang))
                        m:SetupBones()
                        m:DrawModel()
                    end
                end
            end
        end
    end
end)

-- ciel etoile : les etoiles scintillent doucement
local STARS = Material("models/ledx_cars/camaro/ledoux_camaro_stars")
local STAR_TINT = Vector(1.4, 1.4, 1.6)
local nextStar = 0
hook.Add("Think", "LedouxCamaro.Stars", function()
    local now = RealTime()
    if now < nextStar or not STARS or STARS:IsError() then return end
    nextStar = now + 0.05
    local k = 0.85 + 0.15 * math.sin(now * 0.9) + 0.05 * math.sin(now * 3.7)
    STARS:SetVector("$selfillumtint", STAR_TINT * k)
end)

-- lumiere d'ambiance cuivree douce sur la planche de bord (voitures proches seulement, 3 au plus)
local cvAmbient = CreateClientConVar("ledoux_camaro_ambiance", "1", true, false,
    "Famille Ledoux : lumiere d'ambiance sur la planche de bord de la Camaro ZL1", 0, 1)
local AMBIENT_POS = Vector(0, 9, 55)          -- au-dessus de la console, face a la planche de bord
local AMBIENT_COLOR = { r = 255, g = 170, b = 110 }
local nextAmbient = 0
hook.Add("Think", "LedouxCamaro.Ambient", function()
    local now = CurTime()
    if now < nextAmbient or not cvAmbient:GetBool() then return end
    nextAmbient = now + 0.1
    local eye = EyePos()
    local lit = 0
    for _, car in ipairs(CAMAROS) do
        if lit >= 3 then break end
        if isCamaro(car) and not car:IsDormant() and car:GetPos():DistToSqr(eye) < 900 * 900 then
            local d = DynamicLight(car:EntIndex())
            if d then
                d.pos = car:LocalToWorld(AMBIENT_POS)
                d.r, d.g, d.b = AMBIENT_COLOR.r, AMBIENT_COLOR.g, AMBIENT_COLOR.b
                d.brightness = 0.7
                d.size = 72
                d.decay = 0
                d.dietime = now + 0.3
            end
            lit = lit + 1
        end
    end
end)

-- ---------------------------------------------------------------------------
-- Ecran de la radio, anime quand quelqu'un conduit :
--   1) demarrage : le blason s'allume dans un halo rouge, puis "Famille Ledoux" ;
--   2) "Bienvenue, Chef / Sous-Chef / Membre" selon le playermodel Ledoux du conducteur ;
--   3) la vitesse en km/h en grand, avec une barre cuivre de 0 a 250 km/h.
-- Sans conducteur l'ecran d'origine de la radio reste visible. Dessine seulement pres de la voiture.
-- ---------------------------------------------------------------------------
local cvScreen = CreateClientConVar("ledoux_camaro_ecran", "1", true, false,
    "Famille Ledoux : ecran anime de la radio de la Camaro ZL1", 0, 1)
-- repere de l'ecran mesure sur le modele (coin haut-gauche, axe vers la droite, normale vers l'habitacle)
local SCR_ORIGIN = Vector(-5.902, 20.269, 46.795)
local SCR_ANG = Vector(0.9995, -0.0331, 0.0005):AngleEx(Vector(-0.0382, -0.9953, -0.0887))
local SCR_SCALE = 0.01
local SCR_W, SCR_H = 1151, 462 -- 11.51 x 4.62 unites
local MAT_CREST = Material("models/ledx_cars/camaro/ledoux_camaro_scr_crest")
local MAT_GLOW = Material("models/ledx_cars/camaro/ledoux_camaro_scr_glow")
local MAT_TITLE = Material("models/ledx_cars/camaro/ledoux_camaro_scr_title")
local MAT_WELCOME = {
    chef = Material("models/ledx_cars/camaro/ledoux_camaro_scr_w_chef"),
    souschef = Material("models/ledx_cars/camaro/ledoux_camaro_scr_w_souschef"),
    membre = Material("models/ledx_cars/camaro/ledoux_camaro_scr_w_membre"),
    invite = Material("models/ledx_cars/camaro/ledoux_camaro_scr_w_invite"),
}
surface.CreateFont("LedouxCamaroSpeed", { font = "Roboto", size = 230, weight = 800, antialias = true })
surface.CreateFont("LedouxCamaroUnit", { font = "Roboto", size = 52, weight = 600, antialias = true })
surface.CreateFont("LedouxCamaroSmall", { font = "Roboto", size = 34, weight = 600, antialias = true })

local T_CREST, T_TITLE, T_WELCOME, T_SPEED = 0.2, 1.6, 2.8, 5.6 -- secondes apres le demarrage
local GOLD = Color(238, 204, 128)
local COPPER = Color(205, 128, 70)

local function rankOf(ply)
    local m = IsValid(ply) and string.lower(ply:GetModel() or "") or ""
    if not string.find(m, "player/ledoux/", 1, true) then return "invite" end
    if string.find(m, "souschef", 1, true) then return "souschef" end
    if string.find(m, "chef", 1, true) then return "chef" end
    return "membre"
end

local function fade(t, a, b) -- 0 avant a, 1 apres b
    return math.Clamp((t - a) / (b - a), 0, 1)
end

local function drawScreen(car, now)
    local driver = car:GetNWEntity("LedouxDriver")
    local on = IsValid(driver)
    local t = now - car:GetNWFloat("LedouxStart", 0)
    local off = on and 1 or (1 - fade(now - car:GetNWFloat("LedouxStop", 0), 0, 0.8))
    if off <= 0 then return end
    -- la vitesse affichee suit doucement la vraie vitesse (1 unite = 1 pouce)
    local kmh = car:GetVelocity():Length() * 0.09144
    car.LedouxKmh = Lerp(math.Clamp(FrameTime() * 8, 0, 1), car.LedouxKmh or 0, kmh)

    cam.Start3D2D(car:LocalToWorld(SCR_ORIGIN), car:LocalToWorldAngles(SCR_ANG), SCR_SCALE)
    surface.SetDrawColor(5, 4, 6, 255 * off)
    surface.DrawRect(0, 0, SCR_W, SCR_H)
    local cx, cy = SCR_W / 2, SCR_H / 2
    if t < T_SPEED then
        -- demarrage et bienvenue : blason au centre puis a gauche
        local slide = fade(t, T_WELCOME - 0.4, T_WELCOME + 0.2)
        local bx, by = Lerp(slide, cx, 250), Lerp(slide, cy - 60, cy)
        local a = fade(t, T_CREST, T_CREST + 1.0) * off * (1 - fade(t, T_SPEED - 0.5, T_SPEED))
        local size = Lerp(slide, 300, 260) * (0.85 + 0.15 * fade(t, T_CREST, T_CREST + 1.0))
        surface.SetMaterial(MAT_GLOW)
        surface.SetDrawColor(255, 255, 255, 255 * a * (0.8 + 0.2 * math.sin(now * 3)))
        surface.DrawTexturedRect(bx - size, by - size * 0.8, size * 2, size * 1.6)
        surface.SetMaterial(MAT_CREST)
        surface.SetDrawColor(255, 255, 255, 255 * a)
        surface.DrawTexturedRect(bx - size / 2, by - size / 2, size, size)
        local ta = fade(t, T_TITLE, T_TITLE + 0.6) * (1 - slide) * off
        if ta > 0 then -- "Famille Ledoux" sous le blason (image 4:1)
            surface.SetMaterial(MAT_TITLE)
            surface.SetDrawColor(255, 255, 255, 255 * ta)
            surface.DrawTexturedRect(cx - 300, cy + 75, 600, 150)
        end
        local wa = fade(t, T_WELCOME, T_WELCOME + 0.6) * (1 - fade(t, T_SPEED - 0.5, T_SPEED)) * off
        if wa > 0 then -- "Bienvenue, <rang>" a droite du blason (image 4:1)
            surface.SetMaterial(MAT_WELCOME[rankOf(driver)] or MAT_WELCOME.invite)
            surface.SetDrawColor(255, 255, 255, 255 * wa)
            surface.DrawTexturedRect(420, cy - 88, 700, 175)
        end
    else
        -- compteur : la vitesse en grand, l'unite, une barre de 0 a 250 km/h, le petit blason
        local a = fade(t, T_SPEED, T_SPEED + 0.5) * off
        surface.SetMaterial(MAT_GLOW)
        surface.SetDrawColor(255, 255, 255, 120 * a)
        surface.DrawTexturedRect(cx - 420, cy - 300, 840, 600)
        surface.SetMaterial(MAT_CREST)
        surface.SetDrawColor(255, 255, 255, 255 * a)
        surface.DrawTexturedRect(28, 22, 92, 92)
        draw.SimpleText("FAMILLE LEDOUX", "LedouxCamaroSmall", 136, 68, ColorAlpha(GOLD, 200 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(string.format("%d", math.Round(car.LedouxKmh)), "LedouxCamaroSpeed", cx, cy - 10,
            ColorAlpha(color_white, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("km/h", "LedouxCamaroUnit", cx, cy + 105, ColorAlpha(GOLD, 230 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        local bw, by = 760, SCR_H - 52
        local fill = math.Clamp(car.LedouxKmh / 250, 0, 1)
        surface.SetDrawColor(60, 30, 24, 200 * a)
        surface.DrawRect(cx - bw / 2, by, bw, 10)
        surface.SetDrawColor(COPPER.r, COPPER.g, COPPER.b, 255 * a)
        surface.DrawRect(cx - bw / 2, by, bw * fill, 10)
    end
    cam.End3D2D()
end

hook.Add("PostDrawOpaqueRenderables", "LedouxCamaro.Screen", function(depth, sky)
    if depth or sky or not cvScreen:GetBool() then return end
    local eye = EyePos()
    local now = CurTime()
    for _, car in ipairs(CAMAROS) do
        if IsValid(car) and not car:IsDormant() and car:GetPos():DistToSqr(eye) < 450 * 450 then
            drawScreen(car, now)
        end
    end
end)

hook.Add("EntityRemoved", "LedouxCamaro.Plates", function(ent, fullUpdate)
    if fullUpdate then return end
    if PARTS_OF[ent] then
        removePlates(ent)
    end
end)

