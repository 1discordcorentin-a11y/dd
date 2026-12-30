-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_katon_kt/cl_feu.lua
-- cl_feu.lua (25/11/2026) : moteur de FLAMMES DESSINEES (base : feu8 des PCF de Toshi). Une flamme = une masse de bouffees (planches 16 images) dessinees
-- BANDE PAR BANDE (rouge sombre, rouge-orange, orange, jaune, jaune pale) : les bouffees fusionnent, jamais de bouts colles. Pas de boule, pas de texture qui defile.
ARK_KATON_KT = ARK_KATON_KT or {}
local S = ARK_KATON_KT
S.EVT = S.EVT or {}
local sin, cos, sqrt, floor, ceil, max, min, exp, pi = math.sin, math.cos, math.sqrt, math.floor, math.ceil, math.max, math.min, math.exp, math.pi
local B = "slayn/arkaia/arkaia_katon/kt/"
-- Arkaia 04/12 (optimisation) : matieres chargees au PREMIER DESSIN, plus au chargement du fichier. S.DessinerFeu, S.Halos,
-- S.BraisesQ et S.Brule n'ont aucun appelant : les 20 planches kt_f (107 Mo) et les 4 matieres du sol etaient lues par chaque
-- client pour rien. Meme rendu si un sort les rappelle un jour.
local MAT = setmetatable({}, { __index = function(t, f)
    local r = setmetatable({}, { __index = function(u, b)
        local m = Material(B .. "kt_f" .. f .. "_" .. b)
        rawset(u, b, m)
        return m
    end })
    rawset(t, f, r)
    return r
end })
local MATS_SOL = {}
local function MatSol(n)
    local m = MATS_SOL[n]
    if not m then m = Material(B .. n) MATS_SOL[n] = m end
    return m
end
S.PAL = {
    feu = { { 132, 10, 4 }, { 230, 44, 6 }, { 255, 106, 10 }, { 255, 182, 36 }, { 255, 240, 156 } },
    braise = { { 110, 8, 4 }, { 196, 30, 6 }, { 246, 84, 10 }, { 255, 150, 30 }, { 255, 206, 90 } },
    vapeur = { { 92, 66, 58 }, { 132, 104, 92 } },
    fumee = { { 40, 20, 17 }, { 64, 33, 26 }, { 88, 46, 34 } },
}
local function H(i, k)
    local x = sin(i * 12.9898 + (k or 0) * 78.233 + 3.1) * 43758.5453
    return x - floor(x)
end
S.H = H
local function L(a, b, x)
    local t = (x - a) / (b - a)
    if t < 0 then t = 0 elseif t > 1 then t = 1 end
    return t * t * (3 - 2 * t)
end
S.L = L

-- GROUPE de flammes : plans (0 = arriere, 1 = milieu, 2 = avant), chacun fusionne de son cote
function S.Groupe() return { {}, {}, {} } end
-- bouffee : centre, demi-taille, etirement, direction du haut (nil = haut ecran tourne de rot), u = vie 0..1, forme 1..4, bandes 1..5, miroir
function S.Bouffee(g, plan, x, y, z, t, sy, dx, dy, dz, rot, u, forme, bandes, mir)
    local q = g[plan + 1]
    q[#q + 1] = { x, y, z, t, sy, dx or false, dy or 0, dz or 0, rot or 0, floor(max(0, min(u, 0.9999)) * 16), forme, bandes, mir or false }
end
local V1 = Vector()
function S.Coins(q, cam)
    local x, y, z = q[1], q[2], q[3]
    local fx, fy, fz = x - cam.x, y - cam.y, z - cam.z
    local l = 1 / (sqrt(fx * fx + fy * fy + fz * fz) + 1e-6)
    fx, fy, fz = fx * l, fy * l, fz * l
    local ux, uy, uz
    if q[6] then
        local d = q[6] * fx + q[7] * fy + q[8] * fz
        ux, uy, uz = q[6] - fx * d, q[7] - fy * d, q[8] - fz * d
        l = sqrt(ux * ux + uy * uy + uz * uz)
        if l < 0.05 then ux, uy, uz = 0, 0, 1 else ux, uy, uz = ux / l, uy / l, uz / l end
    else
        ux, uy, uz = -fx * fz, -fy * fz, 1 - fz * fz
        l = 1 / (sqrt(ux * ux + uy * uy + uz * uz) + 1e-6)
        ux, uy, uz = ux * l, uy * l, uz * l
    end
    local rx, ry, rz = fy * uz - fz * uy, fz * ux - fx * uz, fx * uy - fy * ux
    if q[9] ~= 0 then
        local c, s = cos(q[9]), sin(q[9])
        rx, ry, rz, ux, uy, uz = rx * c + ux * s, ry * c + uy * s, rz * c + uz * s, ux * c - rx * s, uy * c - ry * s, uz * c - rz * s
    end
    local t = q[4]
    local b, c2 = t * q[5] * 1.16, t * q[5] * 0.84          -- ancre : la flamme nait a 58 pour cent du haut de la case
    local a = t
    if q[13] then rx, ry, rz = -rx, -ry, -rz end
    q[14], q[15], q[16] = x - rx * a + ux * b, y - ry * a + uy * b, z - rz * a + uz * b
    q[17], q[18], q[19] = x + rx * a + ux * b, y + ry * a + uy * b, z + rz * a + uz * b
    q[20], q[21], q[22] = x + rx * a - ux * c2, y + ry * a - uy * c2, z + rz * a - uz * c2
    q[23], q[24], q[25] = x - rx * a - ux * c2, y - ry * a - uy * c2, z - rz * a - uz * c2
end
local PO, TC, CO, AV = mesh.Position, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex
local function Passe(q, f, b, col, al, n)
    render.SetMaterial(MAT[f][b])
    local fait, i = 0, 1
    local cr, cg, cb = col[1], col[2], col[3]
    while fait < n do
        local nb = min(n - fait, 8000)
        mesh.Begin(MATERIAL_QUADS, nb)
        local m = 0
        while m < nb do
            local s = q[i]
            i = i + 1
            if s[11] == f and s[12] >= b then
                m = m + 1
                local im = s[10]
                local u0, v0 = (im % 4) * 0.25 + 0.001, floor(im / 4) * 0.25 + 0.001
                local u1, v1 = u0 + 0.248, v0 + 0.248
                V1:SetUnpacked(s[14], s[15], s[16]) PO(V1) TC(0, u0, v0) CO(cr, cg, cb, al) AV()
                V1:SetUnpacked(s[17], s[18], s[19]) PO(V1) TC(0, u1, v0) CO(cr, cg, cb, al) AV()
                V1:SetUnpacked(s[20], s[21], s[22]) PO(V1) TC(0, u1, v1) CO(cr, cg, cb, al) AV()
                V1:SetUnpacked(s[23], s[24], s[25]) PO(V1) TC(0, u0, v1) CO(cr, cg, cb, al) AV()
            end
        end
        mesh.End()
        fait = fait + nb
    end
end
function S.DessinerFeu(g, cam, pal, al)
    pal = pal or S.PAL.feu
    al = al or 255
    for plan = 1, 3 do
        local q = g[plan]
        if #q > 0 then
            local nb = { { 0, 0, 0, 0, 0 }, { 0, 0, 0, 0, 0 }, { 0, 0, 0, 0, 0 }, { 0, 0, 0, 0, 0 } }
            for i = 1, #q do
                local s = q[i]
                S.Coins(s, cam)
                local c = nb[s[11]]
                for b = 1, s[12] do c[b] = c[b] + 1 end
            end
            for b = 1, #pal do
                for f = 1, 4 do
                    if nb[f][b] > 0 then Passe(q, f, b, pal[b], al, nb[f][b]) end
                end
            end
        end
    end
end
-- particules vivantes d'un emetteur continu
function S.Flux(t, t0, dur, debit, vie, fn)
    local k0, k1 = max(0, ceil((t - vie - t0) * debit)), min(floor((t - t0) * debit), floor(dur * debit))
    for k = k0, k1 do
        local age = t - t0 - k / debit
        if age >= 0 and age < vie then fn(k, age, age / vie, k / debit) end
    end
end

-- HALOS additifs et BRAISES (listes de quads face camera)
local function Face(mat, liste, cam)
    local n = #liste
    if n == 0 then return end
    render.SetMaterial(mat)
    for d = 0, n - 1, 8000 do
        local nb = min(8000, n - d)
        mesh.Begin(MATERIAL_QUADS, nb)
        for i = d + 1, d + nb do
            local q = liste[i]
            local fx, fy, fz = q[1] - cam.x, q[2] - cam.y, q[3] - cam.z
            local l = 1 / (sqrt(fx * fx + fy * fy + fz * fz) + 1e-6)
            fx, fy, fz = fx * l, fy * l, fz * l
            local rx, ry = fy, -fx
            l = 1 / (sqrt(rx * rx + ry * ry) + 1e-6)
            rx, ry = rx * l, ry * l
            local ux, uy, uz = ry * fz, -rx * fz, rx * fy - ry * fx
            local a, b = q[4], q[5]
            local c, s = cos(q[10] or 0), sin(q[10] or 0)
            local ax, ay, az, bx, by, bz = (rx * c + ux * s) * a, (ry * c + uy * s) * a, uz * s * a, (ux * c - rx * s) * b, (uy * c - ry * s) * b, uz * c * b
            local r, g, bl, al = q[6], q[7], q[8], q[9]
            V1:SetUnpacked(q[1] - ax + bx, q[2] - ay + by, q[3] - az + bz) PO(V1) TC(0, 0, 0) CO(r, g, bl, al) AV()
            V1:SetUnpacked(q[1] + ax + bx, q[2] + ay + by, q[3] + az + bz) PO(V1) TC(0, 1, 0) CO(r, g, bl, al) AV()
            V1:SetUnpacked(q[1] + ax - bx, q[2] + ay - by, q[3] + az - bz) PO(V1) TC(0, 1, 1) CO(r, g, bl, al) AV()
            V1:SetUnpacked(q[1] - ax - bx, q[2] - ay - by, q[3] - az - bz) PO(V1) TC(0, 0, 1) CO(r, g, bl, al) AV()
        end
        mesh.End()
    end
end
function S.Halos(l, cam) Face(MatSol("kt_halo"), l, cam) end
function S.BraisesQ(l, cam)                      -- 26/11 FIRE BALL : petites etincelles rondes (comme le pack)
    Face(MatSol("kt_braise"), l, cam)
end
-- SOL : brulure + fissures incandescentes
local function QuadSol(mat, x, y, z, r, a, al)
    render.SetMaterial(mat)
    local c, s = cos(a) * r, sin(a) * r
    mesh.Begin(MATERIAL_QUADS, 1)
    V1:SetUnpacked(x - c - s, y - s + c, z) PO(V1) TC(0, 0, 0) CO(255, 255, 255, al) AV()
    V1:SetUnpacked(x + c - s, y + s + c, z) PO(V1) TC(0, 1, 0) CO(255, 255, 255, al) AV()
    V1:SetUnpacked(x + c + s, y + s - c, z) PO(V1) TC(0, 1, 1) CO(255, 255, 255, al) AV()
    V1:SetUnpacked(x - c + s, y - s - c, z) PO(V1) TC(0, 0, 1) CO(255, 255, 255, al) AV()
    mesh.End()
end
function S.Brule(x, y, z, r, a, al, chaud)
    if al > 2 then QuadSol(MatSol("kt_brule"), x, y, z + 1.2, r, a, al) end
    if chaud > 2 then QuadSol(MatSol("kt_fissure"), x, y, z + 1.8, r * 0.94, a * 1.7, chaud) end
end

-- LUMIERE + SECOUSSE
function S.Lumiere(id, p, r, k)
    if not DynamicLight then return end
    local d = DynamicLight(id)
    if d then
        d.pos = p
        d.r, d.g, d.b = 255, 112, 26
        d.brightness = k
        d.Decay = 2000
        d.Size = r
        d.DieTime = CurTime() + 0.12
    end
end
S.SEC = {}
function S.Secouer(amp, dur) S.SEC[#S.SEC + 1] = { t0 = CurTime(), amp = amp, dur = dur } end
function S.Secousse()
    local x, y, z, n = 0, 0, 0, CurTime()
    for i = #S.SEC, 1, -1 do
        local s = S.SEC[i]
        local u = (n - s.t0) / s.dur
        if u >= 1 then table.remove(S.SEC, i)
        else
            local k = s.amp * (1 - u) ^ 2
            x, y, z = x + k * sin(n * 71 + i), y + k * sin(n * 83 + 2 * i), z + k * sin(n * 97 + 3 * i)
        end
    end
    return Vector(x, y, z)
end
net.Receive("ArkKatonKT_Evt", function()
    local nom, e, i, pos, dir, sol, val = net.ReadString(), net.ReadEntity(), net.ReadUInt(12), net.ReadVector(), net.ReadVector(), net.ReadFloat(), net.ReadFloat()
    local f = S.EVT[nom]
    if f and IsValid(e) then f(e, i, pos, dir, sol, val) end
end)
net.Receive("ArkKatonKT_Geste", function()
    local p, act, d = net.ReadEntity(), net.ReadUInt(16), net.ReadFloat()
    if IsValid(p) and p:IsPlayer() then p:AnimRestartGesture(GESTURE_SLOT_CUSTOM, act, true) end
end)

-- ================================================================== FEU UNI (25/11) : champ de chaleur puis rampe de couleur unique
local RTH, RTC, MH, MC2, M_CT
-- seuils en valeurs LINEAIRES (le jeu melange en lineaire, mesure au banc kd_k2) : rouge tout de suite, vert a partir de tg, bleu a partir de tb
local RAMPE = { tr = 0.0, tg = 0.46, tb = 0.80, cov = 12, base = { 0, 22, 8 }, n = { { 255, 255, 255 }, { 255, 0, 0 }, { 255, 0, 0 }, { 255, 0, 0 }, { 255, 0, 0 } } }
S.RAMPE = RAMPE
local function InitUni()
    if RTH then return true end
    if not GetRenderTargetEx then return false end
    local dr = bit.bor(4, 8, 256, 512)
    RTH = GetRenderTargetEx("ArkKatonChaleur1", ScrW(), ScrH(), RT_SIZE_FULL_FRAME_BUFFER, MATERIAL_RT_DEPTH_SHARED, dr, 0, IMAGE_FORMAT_RGBA8888)
    RTC = GetRenderTargetEx("ArkKatonRampe1", ScrW(), ScrH(), RT_SIZE_FULL_FRAME_BUFFER, MATERIAL_RT_DEPTH_NONE, dr, 0, IMAGE_FORMAT_RGBA8888)
    MH = CreateMaterial("ArkKatonChaleurM1", "UnlitGeneric", { ["$basetexture"] = RTH:GetName(), ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$ignorez"] = "1", ["$nofog"] = "1", ["$translucent"] = "1" })
    MC2 = CreateMaterial("ArkKatonRampeM1", "UnlitGeneric", { ["$basetexture"] = RTC:GetName(), ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$ignorez"] = "1", ["$nofog"] = "1", ["$translucent"] = "1" })
    MH:SetTexture("$basetexture", RTH)
    MC2:SetTexture("$basetexture", RTC)
    return true
end
local function Plein(r, g, b, a)
    surface.SetDrawColor(r, g, b, a or 255)
    surface.DrawTexturedRect(0, 0, ScrW(), ScrH())
end
-- fn() dessine la chaleur (materiaux additifs, blanc, alpha = poids)
function S.Feu(fn, o)
    if ARK_MOCK_FEU then ARK_MOCK_FEU(fn, o or RAMPE) return end
    if not InitUni() then return end
    o = o or RAMPE
    render.PushRenderTarget(RTH)
    render.Clear(0, 0, 0, 255, false, false)
    local ok, err = pcall(fn)
    render.PopRenderTarget()
    if not ok then print("[ark_katon] feu " .. tostring(err)) return end
    -- rampe : (H - tr, H - tg, H - tb)
    render.PushRenderTarget(RTC)
    render.Clear(0, 0, 0, 255, false, false)
    cam.Start2D()
    render.OverrideBlend(true, BLEND_ONE, BLEND_ONE, BLENDFUNC_ADD)
    surface.SetMaterial(MH)
    Plein(255, 255, 255)
    render.OverrideBlend(true, BLEND_ONE, BLEND_ONE, BLENDFUNC_REVERSE_SUBTRACT)
    draw.NoTexture()
    surface.SetDrawColor(o.tr ^ (1 / 2.2) * 255, o.tg ^ (1 / 2.2) * 255, o.tb ^ (1 / 2.2) * 255, 255)
    surface.DrawRect(0, 0, ScrW(), ScrH())
    render.OverrideBlend(false)
    cam.End2D()
    render.PopRenderTarget()
    -- couverture (le fond s'efface sous le feu) puis couleur
    cam.Start2D()
    surface.SetMaterial(MH)
    render.OverrideBlend(true, BLEND_ZERO, BLEND_ONE_MINUS_SRC_COLOR, BLENDFUNC_ADD)
    for _ = 1, o.cov do Plein(255, 255, 255) end
    surface.SetMaterial(MC2)
    render.OverrideBlend(true, BLEND_ONE, BLEND_ONE, BLENDFUNC_ADD)
    for _, c in ipairs(o.n) do Plein(c[1], c[2], c[3]) end
    if o.base then surface.SetMaterial(MH) Plein(o.base[1], o.base[2], o.base[3]) end
    render.OverrideBlend(false)
    cam.End2D()
end
-- ================================================================== FLAMME CONTINUE (25/11, « on dirais des petit bout assemblee » + « distortion de l air a cause de la chaleur ») : champ de chaleur en union (MAX), shader ark_flamme
local M_FL, M_RB, M_BO
local function InitFl()
    if M_FL ~= nil then return M_FL end
    M_RB, M_BO = Material(B .. "kt_rb"), Material(B .. "kt_bo")
    if ARK_MOCK_FLAMME then M_FL = false return false end
    local m = Material(B .. "kt_flamme")
    if not m or m:IsError() then M_FL = false print("[ark_katon] shader absent") return false end
    m:SetTexture("$texture1", render.GetScreenEffectTexture(1))
    M_FL = m
    return m
end
function S.MatChamp() return MH end
function S.Union() render.OverrideBlend(true, BLEND_ONE, BLEND_ONE, BLENDFUNC_MAX) end
local DEG = {}
local function Degrade(n)
    if not DEG[n] then DEG[n] = Material(B .. n):GetTexture("$basetexture") end
    return DEG[n]
end
local function Px(v, w) local s = v:ToScreen() return s.x, s.y end
-- fn() dessine dans le champ : rouge = chaleur, vert = air chaud
-- o : deg (degrade), a (ancre), d (sens des flammes), u (taille d'un motif), lon (longueur des langues), ero, vit, dis (tremblement), halo, hc, g (graine)
function S.Flamme(fn, o, cam)
    if ARK_MOCK_FLAMME then ARK_MOCK_FLAMME(fn, o) return end
    local m = InitFl()
    if not m then return end
    local sw, sh = ScrW(), ScrH()
    local a = o.a
    local av = EyeAngles():Forward()
    local pf = (a - cam):Dot(av)
    if pf < 40 then a = a + av * (40 - pf) end
    local up = EyeAngles():Up()
    local x0, y0 = Px(a)
    local x1, y1 = Px(a + up * 40)
    local ppu = math.sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2) / 40                        -- pixels par unite
    local x2, y2 = Px(a + o.d * 40)
    local dx, dy = (x2 - x0) / (40 * ppu), (y2 - y0) / (40 * ppu)
    local l = math.sqrt(dx * dx + dy * dy)
    if l < 0.35 then dx, dy = dx, dy - (0.35 - l) l = math.sqrt(dx * dx + dy * dy) end
    dx, dy = dx / l, dy / l
    render.UpdateScreenEffectTexture(0)                      -- fond
    render.Clear(0, 0, 0, 255, false, false)
    S.Union()
    local ok, err = pcall(fn)
    render.OverrideBlend(false)
    if not ok and not S.ErrFl then S.ErrFl = true print("[ark_katon] flamme " .. tostring(err)) end
    render.UpdateScreenEffectTexture(1)                      -- champ
    m:SetFloat("$c0_x", x0 / sw) m:SetFloat("$c0_y", y0 / sh) m:SetFloat("$c0_z", sh / (ppu * o.u)) m:SetFloat("$c0_w", sw / sh)
    m:SetFloat("$c1_x", dx) m:SetFloat("$c1_y", dy) m:SetFloat("$c1_z", (CurTime() % 1000) * (o.vit or 1)) m:SetFloat("$c1_w", o.lon * ppu / sh)
    m:SetFloat("$c2_x", o.ero or 0.8) m:SetFloat("$c2_y", 0) m:SetFloat("$c2_z", (o.dis or 8) * ppu / sh) m:SetFloat("$c2_w", (o.halo or 0.2) * 1.6)   -- 26/11 toon : lueur plus forte (video Fab)
    local hc = o.hc or { 255, 92, 30 }
    m:SetFloat("$c3_x", hc[1] / 255) m:SetFloat("$c3_y", hc[2] / 255) m:SetFloat("$c3_z", hc[3] / 255) m:SetFloat("$c3_w", o.g or 0)
    m:SetTexture("$texture3", Degrade(o.deg or "kt_degr"))
    render.SetMaterial(m)
    -- 4 pixels de debord : sinon les echantillons MSAA du bord restent noirs
    local ex, ey, u0, v0, u1, v1 = 1 + 8 / sw, 1 + 8 / sh, -3.5 / sw, -3.5 / sh, 1 + 4.5 / sw, 1 + 4.5 / sh
    mesh.Begin(MATERIAL_QUADS, 1)
    V1:SetUnpacked(-ex, -ey, 0) PO(V1) TC(0, u0, v1) CO(255, 255, 255, 255) AV()
    V1:SetUnpacked(ex, -ey, 0) PO(V1) TC(0, u1, v1) CO(255, 255, 255, 255) AV()
    V1:SetUnpacked(ex, ey, 0) PO(V1) TC(0, u1, v0) CO(255, 255, 255, 255) AV()
    V1:SetUnpacked(-ex, ey, 0) PO(V1) TC(0, u0, v0) CO(255, 255, 255, 255) AV()
    mesh.End()
end
-- RUBAN continu : pts = { x, y, z, rayon, chaleur } ; haz = part d'air chaud
function S.ChRuban(pts, cam, haz)
    local n = #pts
    if n < 2 then return end
    InitFl()
    render.SetMaterial(M_RB)
    local sx, sy, sz = {}, {}, {}
    local ox, oy, oz
    for i = 1, n do
        local a, b, p = pts[max(i - 1, 1)], pts[min(i + 1, n)], pts[i]
        local tx, ty, tz = b[1] - a[1], b[2] - a[2], b[3] - a[3]
        local ex, ey, ez = cam.x - p[1], cam.y - p[2], cam.z - p[3]
        local qx, qy, qz = ty * ez - tz * ey, tz * ex - tx * ez, tx * ey - ty * ex
        local l = sqrt(qx * qx + qy * qy + qz * qz)
        if l < 1e-4 then qx, qy, qz = ox or 0, oy or 0, oz or 1 else qx, qy, qz = qx / l, qy / l, qz / l end
        if ox and qx * ox + qy * oy + qz * oz < 0 then qx, qy, qz = -qx, -qy, -qz end
        ox, oy, oz = qx, qy, qz
        sx[i], sy[i], sz[i] = qx * p[4], qy * p[4], qz * p[4]
    end
    mesh.Begin(MATERIAL_QUADS, n - 1)
    for i = 1, n - 1 do
        local a, b = pts[i], pts[i + 1]
        local ca, cb = 255 * min(a[5], 1), 255 * min(b[5], 1)
        local ha, hb = 255 * (haz or 0) * a[5], 255 * (haz or 0) * b[5]
        V1:SetUnpacked(a[1] - sx[i], a[2] - sy[i], a[3] - sz[i]) PO(V1) TC(0, 0, 0.5) CO(ca, ha, 0, 255) AV()
        V1:SetUnpacked(a[1] + sx[i], a[2] + sy[i], a[3] + sz[i]) PO(V1) TC(0, 1, 0.5) CO(ca, ha, 0, 255) AV()
        V1:SetUnpacked(b[1] + sx[i + 1], b[2] + sy[i + 1], b[3] + sz[i + 1]) PO(V1) TC(0, 1, 0.5) CO(cb, hb, 0, 255) AV()
        V1:SetUnpacked(b[1] - sx[i + 1], b[2] - sy[i + 1], b[3] - sz[i + 1]) PO(V1) TC(0, 0, 0.5) CO(cb, hb, 0, 255) AV()
    end
    mesh.End()
end
-- BOULES douces : { x, y, z, rayon, chaleur, air chaud }
function S.ChBoules(L0, cam)
    local n = #L0
    if n == 0 then return end
    InitFl()
    render.SetMaterial(M_BO)
    mesh.Begin(MATERIAL_QUADS, n)
    for _, p in ipairs(L0) do
        local fx, fy, fz = p[1] - cam.x, p[2] - cam.y, p[3] - cam.z
        local l = 1 / (sqrt(fx * fx + fy * fy + fz * fz) + 1e-6)
        fx, fy, fz = fx * l, fy * l, fz * l
        local rx, ry = fy, -fx
        l = 1 / (sqrt(rx * rx + ry * ry) + 1e-6)
        rx, ry = rx * l, ry * l
        local ux, uy, uz = ry * fz, -rx * fz, rx * fy - ry * fx
        local a, c, h = p[4], 255 * min(p[5], 1), 255 * min(p[6] or 0, 1)
        V1:SetUnpacked(p[1] - rx * a + ux * a, p[2] - ry * a + uy * a, p[3] + uz * a) PO(V1) TC(0, 0, 0) CO(c, h, 0, 255) AV()
        V1:SetUnpacked(p[1] + rx * a + ux * a, p[2] + ry * a + uy * a, p[3] + uz * a) PO(V1) TC(0, 1, 0) CO(c, h, 0, 255) AV()
        V1:SetUnpacked(p[1] + rx * a - ux * a, p[2] + ry * a - uy * a, p[3] - uz * a) PO(V1) TC(0, 1, 1) CO(c, h, 0, 255) AV()
        V1:SetUnpacked(p[1] - rx * a - ux * a, p[2] - ry * a - uy * a, p[3] - uz * a) PO(V1) TC(0, 0, 1) CO(c, h, 0, 255) AV()
    end
    mesh.End()
end

