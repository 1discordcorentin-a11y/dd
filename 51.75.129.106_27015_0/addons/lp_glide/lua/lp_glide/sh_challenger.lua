-- oink.industries
-- lua source: addons/lp_glide/lua/lp_glide/sh_challenger.lua
-- Workshop 3806765260. Le châssis utilise le slot 0 et les bandes le 29.
-- Les deux skins du MDL réutilisent ces mêmes slots.
local classe = "exid_dodge_challenger_srt8_392"
local modele = "models/glide/exid/dodge_challenger_srt8_392.mdl"
local dossier = "models/glide/exid/dodge_challenger_srt8_392/"
local peinture = "!lp_challenger_peinture_v2"
local noir = "!lp_challenger_noir_v2"

local function attribuer(ent, slot, mat)
    local actuel = ent:GetSubMaterial(slot) or ""
    if actuel == mat then return end
    -- Préserver les livrées personnalisées.
    if actuel == "" or actuel == peinture or actuel == noir or actuel:sub(1,20) == "!lp_challenger_base_" then
        ent:SetSubMaterial(slot, mat)
    end
end

if SERVER then
    -- Le moteur réplique le matériau de caisse avec le véhicule, même pour
    -- les joueurs qui rejoignent la partie après sa sortie du garage.
    local function appliquer(ent)
        if IsValid(ent) and ent:GetClass() == classe and ent:GetModel() == modele then
            attribuer(ent, 0, peinture)
        end
    end
    hook.Add("LPGarage_Sorti", "LPGlide.Challenger", function(_, ent) appliquer(ent) end)
    hook.Add("OnEntityCreated", "LPGlide.Challenger", function(ent)
        if ent:GetClass() == classe then timer.Simple(0, function() appliquer(ent) end) end
    end)
    for _, ent in ipairs(ents.FindByClass(classe)) do appliquer(ent) end
    return
end

-- Créer les matériaux avant la réception des entités. La teinte vient de SetColor.
local function creer(id, sombre)
    CreateMaterial(id:sub(2), "VertexLitGeneric", {
        ["$basetexture"] = "models/debug/debugwhite",
        ["$color2"] = sombre and "[0.025 0.025 0.025]" or "[1 1 1]",
        ["$allowdiffusemodulation"] = sombre and "0" or "1",
        ["$envmap"] = "env_cubemap",
        ["$envmaptint"] = "[0.12 0.12 0.12]",
        ["$phong"] = "1", ["$phongexponent"] = "55", ["$phongboost"] = "0.6"
    })
end
creer(peinture, false)
creer(noir, true)

local verifie = false
local function verifierRelief()
    verifie = true
    if file.Exists("materials/models/glide/exid/blank_normal.vtf", "GAME") then return end
    local vitre = Material("models/glide/gtav/details/vehicle_generic_glasswindows2")
    local normale = not vitre:IsError() and vitre:GetTexture("$bumpmap")
    if not normale or normale:IsError() then return end
    for _, nom in ipairs(file.Find("materials/" .. dossier .. "*.vmt", "GAME")) do
        local mat = Material(dossier .. string.StripExtension(nom))
        if not mat:IsError() then
            local relief = mat:GetTexture("$bumpmap")
            if relief and relief:IsError() then mat:SetTexture("$bumpmap", normale) end
        end
    end
end

function LPGlide.PeintureChallenger(ent, nom)
    if nom ~= classe or not IsValid(ent) or ent:GetModel() ~= modele then return end
    attribuer(ent, 0, peinture)
    attribuer(ent, 29, ent:GetSkin() == 1 and noir or peinture)
    if not verifie then verifierRelief() end
end

local function actualiser(ent)
    if ent:GetClass() ~= classe then return end
    timer.Simple(0, function() LPGlide.PeintureChallenger(ent, classe) end)
end
hook.Add("NetworkEntityCreated", "LPGlide.PeintureChallenger", actualiser)
hook.Add("NotifyShouldTransmit", "LPGlide.PeintureChallenger", function(ent, visible)
    if visible then actualiser(ent) end
end)

-- Modèle reçu tardivement, changement de skin ou remise à zéro par un autre addon.
timer.Create("LPGlide.Challenger", 1, 0, function()
    for _, ent in ipairs(ents.FindByClass(classe)) do
        if not ent:IsDormant() then LPGlide.PeintureChallenger(ent, classe) end
    end
end)

-- La Challenger est une Glide native. Elle ne passe pas par LPReglerCamera.
-- Relever le départ de la trace hors du sol sans déplacer son point d’arrivée.
local function preparerVue(ent)
    local centre, recul = ent.CameraCenterOffset, ent.CameraOffset
    if not centre or not recul or centre.z >= 15 then return end
    local dz = 28 - centre.z
    ent.CameraCenterOffset = centre + Vector(0, 0, dz)
    ent.CameraOffset = recul - Vector(0, 0, dz)
end

local function valide(v)
    return v and math.abs(v[1]) < 65536 and math.abs(v[2]) < 65536 and math.abs(v[3]) < 65536
end

local function libre(pos)
    return bit.band(util.PointContents(pos), CONTENTS_SOLID) == 0
end

local function libererCamera()
    local cam = Glide and Glide.Camera
    if cam and cam.CalcView == LPGlide.VueChallenger and LPGlide.VueOrigine then
        cam.CalcView = LPGlide.VueOrigine
    end
    LPGlide.VueOrigine, LPGlide.VueChallenger = nil, nil
end
libererCamera()
hook.Add("Glide_OnLocalExitVehicle", "LPGlide.Challenger", libererCamera)

local function securiserCamera()
    local cam = Glide and Glide.Camera
    if not cam or not isfunction(cam.CalcView) or cam.CalcView == LPGlide.VueChallenger then return end
    local origine = cam.CalcView
    local function calculer(self, ...)
        local v = self.vehicle
        if not self.isActive or not IsValid(v) or v:GetClass() ~= classe then return origine(self, ...) end
        local vue = origine(self, ...)
        if not vue then return end
        local pos = v:GetPos()
        if not valide(pos) then return end
        if valide(vue.origin) and vue.origin:DistToSqr(pos) < 1200^2 and libre(vue.origin)
            and valide(vue.angles) and vue.fov and vue.fov > 0 and vue.fov < 180 then
            return vue
        end

        -- Ne jamais changer la position physique du véhicule, ni traverser les murs.
        local angle = Angle(8, v:GetAngles().y, 0)
        if not valide(angle) then return end
        local depart = v:WorldSpaceCenter()
        if not valide(depart) or not libre(depart) then return end
        local tr = util.TraceHull({
            start = depart, endpos = depart - angle:Forward() * 240 + Vector(0,0,36),
            mins = Vector(-5,-5,-5), maxs = Vector(5,5,5), mask = MASK_SOLID_BRUSHONLY, filter = v
        })
        if tr.StartSolid or not valide(tr.HitPos) then return end
        if not v.lpVueSecours then
            print("[LP Glide] Challenger : vue de secours", vue.origin, vue.angles, vue.fov, pos)
            v.lpVueSecours = true
        end
        self.position, self.distanceFraction = tr.HitPos, 1
        if not valide(self.angles) then self.angles = angle end
        if not valide(self.punchAngle) then self.punchAngle = Angle() end
        if not valide(self.shakeOffset) then self.shakeOffset = Vector() end
        self.fov = 80
        return { origin = tr.HitPos, angles = angle, fov = 80, drawviewer = true }
    end
    LPGlide.VueOrigine, LPGlide.VueChallenger = origine, calculer
    cam.CalcView = calculer
end

hook.Add("Glide_OnLocalEnterVehicle", "LPGlide.Challenger", function(ent)
    if not IsValid(ent) or ent:GetClass() ~= classe then return end
    preparerVue(ent)
    securiserCamera()
    LPGlide.PeintureChallenger(ent, classe)
end)

concommand.Add("lp_glide_dodge_diag", function()
    local cam = Glide and Glide.Camera
    local p = LocalPlayer()
    print("[LP Glide] Joueur", p:GetPos(), "Yeux", p:EyePos(), "Caméra", cam and cam.position,
        "Première personne", cam and cam.isInFirstPerson, "Siège", p:GetVehicle())
    for _, v in ipairs(ents.FindByClass(classe)) do
        print("[LP Glide] Dodge", v:EntIndex(), v:GetModel(), v:GetPos(), v:GetAngles(),
            "Dormante", v:IsDormant(), "Masquée", v:GetNoDraw(), "Teinte", v:GetColor(),
            "Matériaux", v:GetSubMaterial(0), v:GetSubMaterial(29), "Secours utilisé", v.lpVueSecours or false)
    end
end)

