-- oink.industries
-- lua source: addons/lp_immatriculation/lua/lp_immatriculation/cl_glide.lua
-- Adaptation de Glide // License Plate System. Un support client réutilisé
-- par taille, sans entités physiques ni numéros générés côté client.
local I = LPImmat
I.Version = "3.3"
local actifs, supports = {}, {}
local apercu
local blanc, noir = Color(248, 249, 246), Color(15, 20, 26)
local bleu, orLP = Color(25, 61, 136), Color(242, 193, 84)
local police = "LPImmat.Numero"
surface.CreateFont(police, {
    font = file.Exists("resource/fonts/gl-nummernschild-mtl.ttf", "GAME") and "GL-Nummernschild-Mtl" or "Roboto",
    size = 72, weight = 600, antialias = true
})
surface.CreateFont("LPImmat.Bande", { font = "Roboto", size = 24, weight = 800 })

local function liberer()
    for _, ent in pairs(supports) do
        if IsValid(ent) then ent:Remove() end
    end
    supports = {}
end
hook.Add("ShutDown", "LPImmat", liberer)
hook.Add("PreCleanupMap", "LPImmat", liberer)
hook.Add("OnReloaded", "LPImmat", liberer)

local disponible = file.Exists(I.Modele, "GAME")
    and file.Exists(I.Modele:gsub("%.mdl$", ".vvd"), "GAME")
    and file.Exists(I.Modele:gsub("%.mdl$", ".dx90.vtx"), "GAME")
    and file.Exists("materials/blackterios_glide_vehicles/licenseplates/france.vmt", "GAME")
    and file.Exists("materials/blackterios_glide_vehicles/licenseplates/france.vtf", "GAME")

-- Texture française sur le support uniquement. La brume et la teinte de
-- lp_meteo restent appliquées par le moteur après le dessin du modèle.
local fond = disponible and CreateMaterial("lp_immat_france_adaptatif", "UnlitGeneric", {
    ["$basetexture"] = "blackterios_glide_vehicles/licenseplates/france",
    ["$model"] = "1"
})

local function luminosite(fiche, face, pos, normale)
    -- Le support est partagé par taille. La mesure appartient à chaque véhicule.
    local cle = face.id or face
    fiche.lumieres = fiche.lumieres or {}
    local l = fiche.lumieres[cle]
    local t = RealTime()
    if not l then
        l = { prochaine = 0, dernier = t }
        fiche.lumieres[cle] = l
    end
    if t >= l.prochaine then
        local point = pos + normale * 2
        local lumiere = render.ComputeLighting(point, normale) + render.ComputeDynamicLighting(point, normale)
        local intensite = math.Clamp(lumiere.x * 0.21 + lumiere.y * 0.72 + lumiere.z * 0.07, 0, 1)
        local vue = LPMeteo and LPMeteo.Calculer and LPMeteo.Calculer()
        local nuit = vue and vue.nuit or 0
        -- La teinte nocturne assombrit déjà l'image. Garder du contraste
        -- à l'ombre sans rendre les plaques aussi blanches qu'en plein soleil.
        l.cible = 0.72 - 0.09 * nuit + 0.24 * math.sqrt(intensite)
        l.prochaine = t + 0.12
    end
    l.valeur = Lerp(1 - math.exp(-9 * (t - l.dernier)), l.valeur or l.cible, l.cible)
    l.dernier = t
    return l.valeur
end

local function support(taille)
    if not disponible then return end
    local mdl = supports[taille]
    if IsValid(mdl) then return mdl end
    mdl = ClientsideModel(I.Modele, RENDERGROUP_OPAQUE)
    if not IsValid(mdl) then disponible = false return end
    mdl:SetNoDraw(true)
    mdl:DrawShadow(false)
    mdl:SetSkin(7) -- europefrance
    if fond and not fond:IsError() then mdl:SetMaterial("!" .. fond:GetName()) end
    mdl:SetModelScale(taille, 0)
    supports[taille] = mdl
    return mdl
end

-- Nouveaux véhicules sans fiche : priorité aux coordonnées du constructeur
-- Glide, puis aux limites du châssis si le véhicule n'en définit aucune.
local function montages(e, modele)
    local classe = e:GetClass()
    local config = I.Classes[classe] or I.Modeles[modele]
    if config then return config end
    local fiche = LPGarage and LPGarage.Vehicule and LPGarage.Vehicule(classe)
    local moto = fiche and fiche.cat == "moto"
    local faces = {}
    for _, f in ipairs(e.LicensePlateConfigs or {}) do
        if isvector(f.position) and isangle(f.angles) and (not moto or f.position.x < 0) then
            faces[#faces + 1] = { position = f.position, angles = f.angles, moto = moto, scale = moto and 0.62 or 1 }
        end
    end
    if #faces > 0 then return faces end
    local a, b = e:OBBMins(), e:OBBMaxs()
    if b.x - a.x < 30 then return end
    local arriereSeul = moto or b.y - a.y < 38
    local z = a.z + math.Clamp((b.z - a.z) * 0.30, 10, 25)
    local function extremite(x, sens)
        local tr = util.TraceLine({
            start = e:LocalToWorld(Vector(x + sens * 24, 0, z)),
            endpos = e:LocalToWorld(Vector(0, 0, z)),
            filter = function(hit) return hit == e end, ignoreworld = true
        })
        if tr.Entity == e then x = e:WorldToLocal(tr.HitPos).x end
        faces[#faces + 1] = {
            position = Vector(x + sens * 0.5, 0, z),
            angles = Angle(0, sens > 0 and 0 or 180, 0), moto = moto, scale = arriereSeul and 0.62 or 1
        }
    end
    if not arriereSeul then extremite(b.x, 1) end
    extremite(a.x, -1)
    return faces
end

local function textePlaque(fiche, numero)
    if fiche.numero == numero then return end
    surface.SetFont(police)
    local w, h = surface.GetTextSize(numero)
    fiche.echelle = math.min(15.1 / math.max(w, 1), 3.65 / math.max(h, 1))
    fiche.haut, fiche.bas = numero:match("^(%a%a%-)(.+)$")
    fiche.haut, fiche.bas = fiche.haut or "", fiche.bas or numero
    local largeur = surface.GetTextSize(fiche.bas)
    fiche.zoomMoto = math.min(380 / math.max(largeur, 1), 116 / math.max(h, 1))
    fiche.numero = numero
end

local function detacher(e) actifs[e] = nil end

local profondeurStudio = bit.bor(STUDIO_SHADOWDEPTHTEXTURE or 0x40000000, STUDIO_SSAODEPTHTEXTURE or 0x08000000)
local dessinerVehicule
local function suivre(e, numero)
    if not isstring(numero) or numero == "" or numero == "?" then detacher(e) return end
    local fiche = actifs[e] or {}
    textePlaque(fiche, numero)
    actifs[e] = fiche
    local modele = e:GetModel()
    if modele and modele ~= "" and (not fiche.faces or fiche.modele ~= modele) then
        fiche.modele = modele
        fiche.faces = montages(e, string.lower(modele))
    end
end

-- Le numéro peut arriver après le châssis, notamment pour le parc de service.
local vehicules = {}

-- Glide // License Plate System dessine le support et le texte séparément.
-- Ne pas afficher le support seul pendant une sortie/entrée de zone réseau.
local function chassisPlaque(plaque)
    local v = plaque.GetParentVehicle and plaque:GetParentVehicle()
    if not IsValid(v) or not v.IsGlideVehicle then return nil, "véhicule absent" end
    if v:IsDormant() or v:GetNoDraw() then return nil, "véhicule hors vue" end
    if plaque:GetParent() ~= v then return nil, "support détaché" end
    return v, "attachée"
end

local function protegerPlaque(plaque)
    if not plaque.LPImmatDessin and isfunction(plaque.Draw) then
        plaque.LPImmatDessin = plaque.Draw
    end
    if not plaque.LPImmatDessin then return end
    function plaque:Draw(flags)
        if self:IsDormant() or not chassisPlaque(self) then return end
        return self:LPImmatDessin(flags)
    end
end

for _, plaque in ipairs(ents.FindByClass("glide_license_plate")) do protegerPlaque(plaque) end
local function observer(e)
    if not IsValid(e) then return end
    if e:GetClass() == "glide_license_plate" then return protegerPlaque(e) end
    local numero = e:GetNWString(I.Cle, "")
    if numero == "" and not e.IsGlideVehicle and not (LPGarage and LPGarage.Vehicule and LPGarage.Vehicule(e:GetClass())) then return end
    vehicules[e] = true
    suivre(e, numero)
end
hook.Add("NetworkEntityCreated", "LPImmat", observer)
hook.Add("NotifyShouldTransmit", "LPImmat", function(e, visible)
    if visible then
        if actifs[e] then actifs[e].faces = nil end
        observer(e)
    end
end)
hook.Add("EntityNetworkedVarChanged", "LPImmat", function(e, cle, _, valeur)
    if cle ~= I.Cle or not IsValid(e) then return end
    vehicules[e] = true
    suivre(e, valeur)
end)
hook.Add("EntityRemoved", "LPImmat", function(e)
    vehicules[e] = nil
    detacher(e)
    if apercu and apercu.ent == e then apercu = nil end
end)
timer.Create("LPImmat.Numeros", 0.5, 0, function()
    for e in pairs(vehicules) do
        if not IsValid(e) then vehicules[e], actifs[e] = nil, nil
        elseif not e:IsDormant() then suivre(e, e:GetNWString(I.Cle, "")) end
    end
end)
-- Un véhicule peut être créé avant que sa classe ou son numéro soit disponible.
-- Ne rechercher que les véhicules proches qui ont échappé aux événements réseau.
timer.Create("LPImmat.Proches", 2, 0, function()
    local p = LocalPlayer()
    if not IsValid(p) then return end
    for _, e in ipairs(ents.FindInSphere(p:EyePos(), I.Distance)) do
        if not vehicules[e] and e.IsGlideVehicle and not e:IsDormant() then observer(e) end
    end
end)

local function diagnostic(p)
    -- Les supports sans collision ne sont pas détectés par GetEyeTrace.
    local origine, direction = p:EyePos(), p:GetAimVector()
    for _, plaque in ipairs(ents.FindByClass("glide_license_plate")) do
        local delta = plaque:GetPos() - origine
        local distance = delta:Dot(direction)
        if distance > 0 and distance < 600 and (delta - direction * distance):LengthSqr() < 24 ^ 2 then
            local v, etat = chassisPlaque(plaque)
            print("[Immat] Support Glide externe", plaque:EntIndex(), plaque:GetModel(), etat,
                v and v:GetClass() or "-", "filtre", plaque.LPImmatDessin ~= nil)
        end
    end
    local e = p:GetEyeTrace().Entity
    for i = 1, 3 do
        if not IsValid(e) or e:IsWorld() then return print("[Immat] Vise la carrosserie.") end
        if actifs[e] or i == 3 or not IsValid(e:GetParent()) then break end
        e = e:GetParent()
    end
    local f = actifs[e] or {}
    print("[Immat " .. I.Version .. "]", e:GetClass(), e:GetModel(), "numéro réseau", e:GetNWString(I.Cle, "(absent)"),
        "numéro suivi", f.numero or "(absent)", "supports", f.faces and #f.faces or 0,
        "rendu", disponible and "modèle" or "secours", "dernière passe", f.passe or "aucune",
        "face", f.face or "aucune", "images depuis dessin", f.image and FrameNumber() - f.image or "-",
        "suivi", vehicules[e] == true, "dormant", e:IsDormant(), "masqué", e:GetNoDraw(),
        "distance", math.Round(e:GetPos():Distance(EyePos())), "limite", I.Distance)
end
concommand.Add("lp_immat_diag", diagnostic)
concommand.Add("lpplaque", diagnostic)

-- Prévisualisation locale uniquement. Aucun changement de plaque ou de base.
concommand.Add("lp_immat_regler", function(p, _, args)
    if not IsValid(p) or not p:IsSuperAdmin() then return end
    if args[1] == "reset" then apercu = nil return end
    local e = p:GetEyeTrace().Entity
    local fiche = actifs[e]
    if not fiche or not fiche.faces then return print("[Immat] Vise un véhicule sorti du garage.") end
    local id = ({ avant = "front_main", arriere = "rear_main" })[args[1]]
    for _, face in ipairs(fiche.faces) do
        if face.id == id and id then
            local x, y, z = tonumber(args[2]), tonumber(args[3]), tonumber(args[4])
            local pitch, taille = tonumber(args[5]), tonumber(args[6])
            if not (x and y and z and pitch and taille) then
                print(e:GetModel(), face.position, face.angles, face.scale)
                break
            end
            if math.abs(x) > 600 or math.abs(y) > 150 or math.abs(z) > 200 or math.abs(pitch) > 90
                or taille < 0.25 or taille > 2 or (x > 0) ~= (id == "front_main") then return end
            liberer()
            apercu = { ent = e, face = face, reglages = {
                position = Vector(x, y, z), angles = Angle(pitch, face.angles.y, 0), scale = taille, moto = face.moto
            } }
            print(e:GetModel(), string.format("face(%g, %g, %g, %g, %g)", x, y, z, pitch, taille))
            return
        end
    end
    print("lp_immat_regler avant|arriere X Y Z inclinaison echelle   /   lp_immat_regler reset")
end)

local function fondSecours()
    draw.RoundedBox(5, -200, -40, 400, 80, bleu)
    surface.SetDrawColor(blanc)
    surface.DrawRect(-162, -40, 324, 80)
    draw.SimpleText("F", "LPImmat.Bande", -181, 8, blanc, 1, 1)
    draw.SimpleText("75", "LPImmat.Bande", 181, 8, blanc, 1, 1)
end

-- Format moto 210 × 130. Les deux cartouches restent sur la ligne haute.
surface.CreateFont("LPImmat.MotoBande", { font = "Roboto", size = 39, weight = 800 })
local etoiles = {}
for i = 1, 12 do
    local a = i * math.pi / 6
    etoiles[i] = { -171 + math.cos(a) * 17, -88 + math.sin(a) * 17 }
end

local function plaqueMoto(signal, niveau)
    local gris = math.floor(248 * niveau)
    local papier = Color(gris, gris, gris)
    draw.RoundedBox(12, -210, -130, 420, 260, noir)
    draw.RoundedBox(9, -205, -125, 410, 250, papier)
    for x = -171, 171, 342 do
        draw.RoundedBox(4, x - 28, -116, 56, 106, bleu)
    end
    surface.SetDrawColor(orLP)
    for _, pt in ipairs(etoiles) do surface.DrawRect(pt[1]-2, pt[2]-2, 4, 4) end
    draw.SimpleText("F", "LPImmat.MotoBande", -171, -36, blanc, 1, 1)
    draw.SimpleText("75", "LPImmat.MotoBande", 171, -36, blanc, 1, 1)
    surface.SetDrawColor(blanc)
    surface.DrawRect(148, -111, 46, 46)
    surface.SetDrawColor(206, 35, 54)
    for i = 0, 3 do
        local a = i * math.pi / 4
        local x, y = math.cos(a)*20, math.sin(a)*20
        for d = -1, 1 do surface.DrawLine(171-x+d, -88-y, 171+x+d, -88+y) end
    end
    if signal then
        draw.RoundedBox(6, -132, -185, 264, 44, noir)
        draw.SimpleText("PLAQUE REPÉRÉE", "LPImmat.Bande", 0, -163, orLP, 1, 1)
        surface.SetDrawColor(orLP)
        surface.DrawOutlinedRect(-215, -135, 430, 270, 4)
    end
end

local function dessiner(e, face, fiche, oeil, signal, repere)
    local masque = face.masquer
    if masque and e:GetBodygroup(masque[1]) == masque[2] then return end
    local pos, ang
    if repere then
        pos, ang = LocalToWorld(face.position, face.angles, e:GetPos(), repere)
    else
        pos, ang = e:LocalToWorld(face.position), e:LocalToWorldAngles(face.angles)
    end
    local normale = ang:Forward()
    if normale:Dot(oeil - pos) <= 0 then return end

    local taille = face.scale or 1
    if face.moto then
        local niveau = repere and 0.94 or luminosite(fiche, face, pos, normale)
        pos = pos + normale * (0.25 * taille)
        ang:RotateAroundAxis(ang:Up(), 90)
        ang:RotateAroundAxis(ang:Forward(), 90)
        local echelle = 0.05 * taille
        cam.Start3D2D(pos, ang, echelle)
            plaqueMoto(signal, niveau)
        cam.End3D2D()
        local zoom = fiche.zoomMoto
        cam.Start3D2D(pos, ang, echelle * zoom)
            draw.SimpleText(fiche.haut, police, 0, -62 / zoom, noir, 1, 1)
            draw.SimpleText(fiche.bas, police, 0, 60 / zoom, noir, 1, 1)
        cam.End3D2D()
        return true
    end
    local mdl = support(taille)
    if mdl then
        mdl:SetPos(pos)
        mdl:SetAngles(ang)
        mdl:SetupBones()
        local niveau = repere and 0.94 or luminosite(fiche, face, pos, normale)
        local r, g, b = render.GetColorModulation()
        render.SetColorModulation(niveau, niveau, niveau)
        mdl:DrawModel()
        render.SetColorModulation(r, g, b)
        pos = pos + (normale * 0.22 - ang:Right() * 0.8 + ang:Up() * 0.1) * taille
    end
    ang:RotateAroundAxis(ang:Up(), 90)
    ang:RotateAroundAxis(ang:Forward(), 90)
    if not mdl or signal then
        cam.Start3D2D(pos, ang, 0.05 * taille)
            if not mdl then fondSecours() end
            if signal then
                draw.RoundedBox(6, -132, -94, 264, 44, noir)
                draw.SimpleText("PLAQUE REPÉRÉE", "LPImmat.Bande", 0, -72, orLP, 1, 1)
                surface.SetDrawColor(orLP)
                surface.DrawOutlinedRect(-205, -45, 410, 90, 4)
            end
        cam.End3D2D()
    end
    cam.Start3D2D(pos, ang, fiche.echelle * taille)
        draw.SimpleText(fiche.numero, police, 0, 0, noir, 1, 1)
    cam.End3D2D()
    return true
end

dessinerVehicule = function(e, fiche, passe)
    local image = FrameNumber()
    if e:IsDormant() or e:GetNoDraw() then return end
    local oeil = EyePos()
    if e:GetPos():DistToSqr(oeil) > I.Distance ^ 2 then return end
    -- Un rétroviseur et la caméra principale partagent le même FrameNumber.
    local cible = render.GetRenderTarget()
    if fiche.image == image and fiche.cible == cible and fiche.oeil == oeil
        and fiche.vue == EyeAngles() then return end
    if not fiche.faces then return end
    local signal = I.Surveillee == fiche.numero and CurTime() < I.Expiration and I.Staff(LocalPlayer())
    for _, face in ipairs(fiche.faces) do
        local reglage = apercu and apercu.ent == e and apercu.face == face and apercu.reglages
        if dessiner(e, reglage or face, fiche, oeil, signal) then
            fiche.image, fiche.passe, fiche.face = image, passe, face.id or "constructeur"
            fiche.cible, fiche.oeil, fiche.vue = cible, oeil, EyeAngles()
        end
    end
end

function I.DessinerChassis(e, flags)
    if flags and bit.band(flags, profondeurStudio) ~= 0 then return end
    local numero = e:GetNWString(I.Cle, "")
    if numero == "" or numero == "?" then return end
    local fiche = actifs[e]
    if not fiche or fiche.numero ~= numero or not fiche.faces or fiche.modele ~= e:GetModel() then
        suivre(e, numero)
        fiche = actifs[e]
    end
    if fiche then dessinerVehicule(e, fiche, "châssis LP") end
end

-- Le panneau affiche le modèle brut, tourné de 90° par rapport à Glide.
local correction = Angle(0, 90, 0)
function I.DessinerApercu(panneau, e, numero)
    if not IsValid(e) or not numero or numero == "" or numero == "?" then return end
    local classe, modele = panneau.classe, e:GetModel()
    if not classe or not modele then return end
    local faces = I.Classes[classe] or I.Modeles[string.lower(modele)]
    if not faces then return end
    local fiche = panneau.LPImmatFiche or {}
    panneau.LPImmatFiche = fiche
    textePlaque(fiche, numero)
    local tourne = classe:sub(1, 6) == "lp_gl_" or classe:sub(1, 9) == "feu_vert_"
    local repere = tourne and e:LocalToWorldAngles(correction) or e:GetAngles()
    local r, g, b = render.GetColorModulation()
    render.SetColorModulation(1, 1, 1)
    for _, face in ipairs(faces) do
        dessiner(e, face, fiche, panneau:GetCamPos(), false, repere)
    end
    render.SetColorModulation(r, g, b)
end

-- Dessiner après les carrosseries, hors du Draw de Glide et de ses passes internes.
local function passeMonde(nom, profondeur, ciel, ciel3D)
    if profondeur or ciel or ciel3D then return end
    for e, fiche in pairs(actifs) do
        if IsValid(e) then dessinerVehicule(e, fiche, nom) else actifs[e] = nil end
    end
end
hook.Add("PostDrawOpaqueRenderables", "LPImmat", function(...)
    passeMonde("opaque", ...)
end)
hook.Add("PostDrawTranslucentRenderables", "LPImmat", function(...)
    passeMonde("translucide", ...)
end)

if LPImmatRetirerRendu then LPImmatRetirerRendu() end
LPImmatRetirerRendu = function()
    for e in pairs(actifs) do detacher(e) end
    liberer()
end
local function initialiser()
    for _, e in ipairs(ents.GetAll()) do observer(e) end
end
hook.Add("InitPostEntity", "LPImmat", initialiser)
if IsValid(LocalPlayer()) then initialiser() end
print("[Immat " .. I.Version .. "] Rendu chargé. Diagnostic : lpplaque")

