-- oink.industries
-- lua source: addons/rp_highland_marnalrp/lua/autorun/client/cl_highland_cameras.lua
-- Highland : console des deux postes de contrôle, voyants à l'état réel et caméras.
-- Highland : caméras de surveillance des deux postes de contrôle (demande de Mickael, 25/12/2026).
-- Quatre caméras : devant la porte de la base et dans le sas vers l'avant (écran 1), derrière la porte et dans le sas vers l'arrière (écran 2). Le bouton VUE passe des portes au sas sur les deux écrans.
-- Éteintes par défaut. Chaque joueur les allume pour lui avec le bouton CAMÉRAS de la console, et l'image n'est calculée que s'il est devant, une caméra à la fois.
local carte = game.GetMap()
if not string.find(carte, "^rp_highland_marnalrp_v[4-9]") and not string.find(carte, "^rp_highland_marnalrp_ecl") then return end
local permis = CreateClientConVar("mrp_cameras_poste", "1", true, false, "Caméras des postes de contrôle de Highland")
local L, H, PAUSE, VUE, LOIN = 384, 192, 1 / 10, 130, 2600      -- taille de l'image, temps entre deux images (une caméra puis l'autre), distance du joueur, portée des caméras

-- cabine : origine et sens ; oeil et cible des deux caméras
local POSTES = {
    { o = Vector(7110, 13072, 72), yaw = 180, cam = {
        { { Vector(6882, 13180, 212), Vector(6500, 13320, 80) }, { Vector(7180, 13182, 206), Vector(6850, 13330, 90) } },
        { { Vector(7386, 13180, 212), Vector(7768, 13320, 80) }, { Vector(7088, 13182, 206), Vector(7418, 13330, 90) } } } },
    { o = Vector(-10484, -9660, 72), yaw = 90, cam = {
        { { Vector(-10376, -9440, 212), Vector(-10236, -9058, 80) }, { Vector(-10374, -9782, 206), Vector(-10226, -9410, 90) } },
        { { Vector(-10376, -10032, 212), Vector(-10236, -10414, 80) }, { Vector(-10374, -9690, 206), Vector(-10226, -10062, 90) } } } },
}
-- coins des deux écrans et bouton, dans le repère de la cabine (outils/cabine5.py les sort du modèle)
local ECRANS = { { Vector(35.25, -40.13, 53.37), Vector(21.95, -40.13, 53.37), Vector(21.95, -37.75, 47.49), Vector(35.25, -37.75, 47.49) }, { Vector(19.05, -40.13, 53.37), Vector(5.75, -40.13, 53.37), Vector(5.75, -37.75, 47.49), Vector(19.05, -37.75, 47.49) } }
local BOUTONS = { cameras = Vector(45.30, -38.38, 49.27), vue = Vector(39.90, -38.38, 49.27) }

-- voyant rond des caméras (elles s'allument pour chaque joueur) ; les voyants des portes sont dans les boutons, allumés par la carte
local VOYANT = Vector(42.60, -39.71, 51.65)

local images = {}
for i = 1, 2 do
    local rt = GetRenderTargetEx("mrp_poste_cam" .. i, L, H, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_SEPARATE, 4 + 8, 0, IMAGE_FORMAT_BGR888)
    images[i] = { rt = rt, mat = CreateMaterial("mrp_poste_cam" .. i, "UnlitGeneric", { ["$basetexture"] = rt:GetName(), ["$nocull"] = 1, ["$nofog"] = 1 }) }
end
surface.CreateFont("MRPPosteCam", { font = "Consolas", size = 15, weight = 700 })
for n, p in ipairs(POSTES) do
    p.id = n; local a = Angle(0, p.yaw, 0); p.q = {}
    for i, e in ipairs(ECRANS) do p.q[i] = {}; for k, v in ipairs(e) do p.q[i][k] = LocalToWorld(v, angle_zero, p.o, a) end end
    p.v = LocalToWorld(VOYANT, angle_zero, p.o, a)
    p.bt = {}; for n, v in pairs(BOUTONS) do p.bt[n] = LocalToWorld(v, angle_zero, p.o, a) end; p.b = p.bt.cameras; p.n = a:Forward():Angle(); p.face = -a:Right()
    p.vue = 1; for _, e in ipairs(p.cam) do for _, c in ipairs(e) do c.ang = (c[2] - c[1]):Angle() end end
end

local ici, tour, suite, dedans = nil, 1, 0, false
local function poste()
    local ply = LocalPlayer(); if not IsValid(ply) then return end
    local e = ply:EyePos()
    for _, p in ipairs(POSTES) do if e:DistToSqr(p.b) < VUE * VUE then return p end end
end
-- exposition : la carte éclaircit l'image quand on est dans la cabine sombre ; les caméras gardent la leur, celle du plein jour, et l'écran compense
local EXPO, REND = 1, 1.5
local TITRE = { { "EXTÉRIEUR", "SAS AVANT" }, { "INTÉRIEUR", "SAS ARRIÈRE" } }
hook.Add("PreRender", "HighlandCameras", function()
    if dedans then return end
    ici = permis:GetBool() and poste() or nil
    if not ici or not ici.on or RealTime() < suite then return end
    suite = RealTime() + PAUSE; tour = 3 - tour
    local c = ici.cam[tour][ici.vue]; dedans = true; MRP_CAMERA_POSTE = true
    local avant = render.GetToneMappingScaleLinear()
    render.PushRenderTarget(images[tour].rt); render.SetToneMappingScaleLinear(Vector(EXPO, EXPO, EXPO))
    local ok = pcall(render.RenderView, { origin = c[1], angles = c.ang, x = 0, y = 0, w = L, h = H, aspect = L / H, fov = 82, zfar = LOIN, drawviewmodel = false, drawhud = false, drawmonitors = false, dopostprocess = false, bloomtone = false })
    cam.Start2D() draw.SimpleText(TITRE[tour][ici.vue], "MRPPosteCam", 8, 6, color_white) draw.SimpleText("DIRECT", "MRPPosteCam", L - 8, H - 22, color_white, TEXT_ALIGN_RIGHT) cam.End2D()
    render.PopRenderTarget(); render.SetToneMappingScaleLinear(avant); dedans = false; MRP_CAMERA_POSTE = nil
    if not ok then ici.on = false end
end)
hook.Add("PostDrawOpaqueRenderables", "HighlandCameras", function(_, ciel)
    if ciel or dedans then return end
    local p = poste(); if not p then return end
    local s = REND / math.max(render.GetToneMappingScaleLinear().x, .05); s = Vector(s, s, s)
    if not p.on then return end
    render.SetColorMaterial(); render.DrawSphere(p.v, .38, 10, 8, Color(70 * math.min(s.x, 1), 255 * math.min(s.x, 1), 110 * math.min(s.x, 1)))
    if not ici then return end
    for i, q in ipairs(p.q) do images[i].mat:SetVector("$color", s); render.SetMaterial(images[i].mat); render.DrawQuad(q[1], q[2], q[3], q[4]) end
end)
-- [E] sur un bouton de la console : ON / OFF allume ou coupe les écrans, VUE passe des portes au sas. Pour soi seulement.
local function vise(ply, p)
    local o, d, choix, ecart = ply:EyePos(), ply:GetAimVector(), nil, 2.2
    for n, b in pairs(p.bt) do local v = b - o; local l = v:Dot(d); if l > 0 and l < 82 then local e = (v - d * l):Length(); if e < ecart then choix, ecart = n, e end end end
    return choix
end
hook.Add("PlayerBindPress", "HighlandCameras", function(ply, touche, appui)
    if not appui or not string.find(touche, "+use", 1, true) then return end
    local p = poste(); local n = p and vise(ply, p); if not n then return end
    if n == "cameras" then p.on = not p.on else p.vue = 3 - p.vue; p.on = true; suite = 0 end
    surface.PlaySound("buttons/lightswitch2.wav")
end)
MRP_CamerasPoste = { postes = POSTES, images = images, regle = function(a, b) EXPO, REND = a, b end }      -- pour l'étiquette [E] et le banc d'essai

