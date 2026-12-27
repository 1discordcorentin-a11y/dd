-- oink.industries
-- lua source: addons/rp_highland_marnalrp/lua/autorun/client/cl_highland_relais.lua
if game.GetMap() ~= "rp_highland_marnalrp" then return end
if not file.Exists("models/marnal_highland/relais/bord_0.mdl", "GAME") then return end

-- Relais de la skybox 3D : la skybox contient une copie miniature de la carte.
-- Seule la partie situee au-dela de la distance de bascule doit etre visible.
-- Correctif du 12/12/2026 : la decoupe n'est plus jamais abandonnee. Si la vue
-- principale n'est pas lisible, on se rabat sur la derniere vue connue, et a
-- defaut on masque toute la copie proche plutot que de l'afficher.

local camera = Vector(0, 0, -7904)
local SKY_SCALE = 16
local FAR_Z = 13700
local MARGIN = 1280
-- Distance minimale (unites du monde) sous laquelle la bordure exterieure n'est
-- jamais dessinee autour du joueur.
local RIM_NEAR = 1536
local segments = {
    {center=Vector(505.053641,543.802135,-7864.177551),extent=Vector(713.008999,673.541805,313.349091),radius=1029.673759},
    {center=Vector(-496.872881,542.518481,-7855.542825),extent=Vector(714.325359,687.006759,40.172995),radius=991.893581},
    {center=Vector(-505.442329,-514.207755,-7872.407067),extent=Vector(712.682451,719.203345,42.966307),radius=1013.417896},
    {center=Vector(502.551007,-520.885192,-7848.891185),extent=Vector(727.139662,705.665518,64.183055),radius=1015.290785},
}
-- Composantes figees une fois : le tri par frame se fait en scalaires, sans Vector.
for i = 1, #segments do
    local s = segments[i]
    s.cx, s.cy, s.cz = s.center:Unpack()
    s.ex, s.ey, s.ez = s.extent:Unpack()
end
local skyEye, forward, right, up, halfWidth, halfHeight, split
local eyeDot -- forward:Dot(skyEye), calcule une fois par frame dans PreDrawSkyBox
local previous, active = false, false
local lastOrigin, lastAngles, lastFov, lastRatio
local eyeScratch, negForward = Vector(), Vector()
local abs = math.abs

local function releasePlane()
    if not active then return end
    render.PopCustomClipPlane()
    render.EnableClipping(previous)
    active = false
end

local function prepareRim()
    for i, s in ipairs(segments) do
        if not IsValid(s.ent) then
            local model = ClientsideModel("models/marnal_highland/relais/bord_"..(i-1)..".mdl", RENDERGROUP_OPAQUE)
            if IsValid(model) then
                model:SetNoDraw(true)
                model:SetPos(s.center)
                model:SetAngles(Angle(0,270,0))
                s.ent = model
            end
        end
    end
end
hook.Add("InitPostEntity", "Marnal.Highland.Bord", prepareRim)
hook.Add("ShutDown", "Marnal.Highland.Bord", function()
    for _, s in ipairs(segments) do if IsValid(s.ent) then s.ent:Remove() end end
end)

-- Vue principale de la frame, connue avant le rendu de la skybox.
hook.Add("RenderScene", "Marnal.Highland.Vue", function(origin, angles, fov)
    if origin and angles and origin.z > -5000 then
        lastOrigin, lastAngles, lastFov = origin, angles, fov
        lastRatio = ScrW() / math.max(1, ScrH())
    end
end)

local function readView()
    local v = render.GetViewSetup(true)
    if not v or not v.origin or v.ortho then v = render.GetViewSetup() end
    if v and v.origin and v.angles and not v.ortho then
        local ratio = v.aspectratio
        if not ratio or ratio <= 0 then ratio = (v.w or v.width or ScrW()) / math.max(1, v.h or v.height or ScrH()) end
        if v.origin.z < -5000 then
            -- Vue deja placee dans la skybox : origine = camera + oeil / 16.
            return v.origin, v.angles, v.fov, ratio, v.zfar
        end
        -- camera + origine / 16 calcule sur place (memes flottants, zero allocation).
        eyeScratch:Set(v.origin)
        eyeScratch:Div(SKY_SCALE)
        eyeScratch:Add(camera)
        return eyeScratch, v.angles, v.fov, ratio, v.zfar
    end
    if lastOrigin then
        eyeScratch:Set(lastOrigin)
        eyeScratch:Div(SKY_SCALE)
        eyeScratch:Add(camera)
        return eyeScratch, lastAngles, lastFov, lastRatio
    end
end

hook.Add("PreDrawSkyBox", "Marnal.Highland.Relais", function()
    releasePlane()
    local eye, angles, fov, ratio, zfar = readView()
    if not eye then
        -- Aucune vue lisible : on coupe toute la copie devant comme derriere.
        eye, angles, fov, ratio = camera, EyeAngles(), 90, ScrW() / math.max(1, ScrH())
    end
    skyEye = eye
    forward, right, up = angles:Forward(), angles:Right(), angles:Up()
    eyeDot = forward:Dot(eye)
    halfWidth = math.tan(math.rad(math.Clamp(fov or 90, 10, 165)) * .5)
    halfHeight = halfWidth / ((ratio and ratio > 0) and ratio or 16 / 9)
    -- La skybox prend le relais juste avant le plan lointain de la vue principale.
    local radialDepth = FAR_Z / math.sqrt(1 + halfWidth * halfWidth + halfHeight * halfHeight)
    split = math.max(1, math.min(zfar or FAR_Z, radialDepth) - MARGIN) / SKY_SCALE
end)

local function beginProps(_, sky, sky3d)
    if not (sky3d or sky) then return end
    if not split then return end
    releasePlane()
    previous = render.EnableClipping(true)
    render.PushCustomClipPlane(forward, eyeDot + split)
    active = true
end

local function finishOpaque(depth, sky, sky3d)
    if not active then return end
    releasePlane()
    if depth or not (sky3d or sky) or not split then return end
    -- Bordure exterieure : dessinee entre RIM_NEAR et la bascule, jamais collee au joueur.
    local nearDist = RIM_NEAR / SKY_SCALE
    if nearDist >= split then return end
    -- Tri conservatif en scalaires purs (zero Vector par frame) ; les plans de coupe
    -- recoivent exactement les memes valeurs qu'avant.
    local fx, fy, fz = forward:Unpack()
    local rx, ry, rz = right:Unpack()
    local ux, uy, uz = up:Unpack()
    local ex, ey, ez = skyEye:Unpack()
    local afx, afy, afz = abs(fx), abs(fy), abs(fz)
    negForward:SetUnpacked(-fx, -fy, -fz)
    local previousRim = render.EnableClipping(true)
    render.PushCustomClipPlane(negForward, -eyeDot - split)
    render.PushCustomClipPlane(forward, eyeDot + nearDist)
    for i = 1, #segments do
        local s = segments[i]
        local dx, dy, dz = s.cx - ex, s.cy - ey, s.cz - ez
        local z = fx * dx + fy * dy + fz * dz
        local radius = afx * s.ex + afy * s.ey + afz * s.ez
        local maxZ = z + radius
        if maxZ > 0 and z - radius <= split and
            abs(rx * dx + ry * dy + rz * dz) <= maxZ * halfWidth + s.radius and
            abs(ux * dx + uy * dy + uz * dz) <= maxZ * halfHeight + s.radius and
            IsValid(s.ent) then
            s.ent:DrawModel()
        end
    end
    render.PopCustomClipPlane()
    render.PopCustomClipPlane()
    render.EnableClipping(previousRim)
end
hook.Add("PreDrawOpaqueRenderables", "Marnal.Highland.Distant", beginProps)
hook.Add("PostDrawOpaqueRenderables", "Marnal.Highland.Distant", finishOpaque)
hook.Add("PreDrawTranslucentRenderables", "Marnal.Highland.Distant", beginProps)
hook.Add("PostDrawTranslucentRenderables", "Marnal.Highland.Distant", releasePlane)
local function finishView() releasePlane(); split = nil end
hook.Add("PostDrawSkyBox", "Marnal.Highland.Fin", finishView)
hook.Add("PostRender", "Marnal.Highland.Fin", finishView)

