-- oink.industries
-- lua source: addons/ld_collier049/lua/collier049/cl_collier.lua
-- Collier de confinement SCP-049 : rendu du modèle 3D, longe, effets, HUD épuré et écran de la télécommande
-- Les hooks et messages réseau de ce fichier passent par COL049.Wrap (erreurs consignées)
local hook = setmetatable({ Add = function(e, i, f) return _G.hook.Add(e, i, COL049.Wrap(i, f)) end }, { __index = _G.hook })
local net = setmetatable({ Receive = function(n, f) return _G.net.Receive(n, COL049.Wrap(n, f)) end }, { __index = _G.net })

local cfg = COL049.Config

------------------------------------------------------------
-- Style : cartes sombres arrondies, liseré de couleur, typographie propre
------------------------------------------------------------
local function Font(name, size, weight) surface.CreateFont(name, { font = "Roboto", size = size, weight = weight or 500, extended = true }) end
Font("COL_Label", 13, 800)
Font("COL_Text", 18, 500)
Font("COL_TextB", 18, 700)
Font("COL_Big", 24, 700)
Font("COL_Key", 13, 800)
-- Écran de la télécommande (rendu en 512 x 361 puis plaqué sur le modèle)
Font("COLS_Head", 38, 800)
Font("COLS_Huge", 80, 900)
Font("COLS_Name", 52, 800)
Font("COLS_Chip", 36, 900)
Font("COLS_Small", 32, 700)

local C = {
    card = Color(16, 18, 22, 228), card2 = Color(30, 33, 40, 255), line = Color(255, 255, 255, 18),
    red = Color(232, 64, 56), redDk = Color(80, 18, 14), amber = Color(245, 176, 40),
    green = Color(72, 214, 120), blue = Color(84, 164, 245),
    text = Color(240, 241, 244), dim = Color(150, 156, 166), faint = Color(92, 98, 108),
}
COL049.C = C

local function Card(x, y, w, h, accent)
    draw.RoundedBox(8, x, y, w, h, C.card)
    if accent then draw.RoundedBoxEx(8, x, y, 4, h, accent, true, false, true, false) end
end
local function Bar(x, y, w, h, frac, col)
    draw.RoundedBox(math.floor(h / 2), x, y, w, h, C.line)
    frac = math.Clamp(frac, 0, 1)
    if frac > 0 then draw.RoundedBox(math.floor(h / 2), x, y, math.max(h, w * frac), h, col) end
end
local function Dot(cx, cy, r, col, blink)
    local on = not blink or math.floor(CurTime() * blink) % 2 == 0
    if not on then col = Color(col.r * 0.3, col.g * 0.3, col.b * 0.3) end
    draw.RoundedBox(r, cx - r, cy - r, r * 2, r * 2, col)
end
local function Fit(text, font, maxw)
    surface.SetFont(font)
    if surface.GetTextSize(text) <= maxw then return text end
    while #text > 1 and surface.GetTextSize(text .. "…") > maxw do text = string.sub(text, 1, -2) end
    return text .. "…"
end
-- État d'un sujet : texte, couleur, clignotement
local function SubjectState(p)
    local force = p:GetNWFloat("COL_Force")
    if force > 0.02 then return COL049.Bi("FORÇAGE ", "FORCING ") .. math.floor(force * 100) .. " %", C.red, 5 end
    if COL049.IsSedated(p) then return COL049.Bi("SÉDATÉ", "SEDATED"), C.amber, nil end
    return COL049.Bi("VERROUILLÉ", "LOCKED"), C.green, nil
end

------------------------------------------------------------
-- Modèle 3D du collier (données de cl_model.lua)
------------------------------------------------------------
local MATS = { collier = Material("collier049/collier"), inscriptions = Material("collier049/inscriptions") }
local parts

local function Decode()
    parts = {}
    local byte = string.byte
    for _, part in ipairs(COL049.ModelData or {}) do
        local vb, ib = util.Base64Decode(part.v), util.Base64Decode(part.i)
        local function s16(p) local a, b = byte(vb, p, p + 1); local v = a + b * 256; return v >= 32768 and v - 65536 or v end
        local function u16(s, p) local a, b = byte(s, p, p + 1); return a + b * 256 end
        local function s8(p) local a = byte(vb, p); return a >= 128 and a - 256 or a end
        local verts = {}
        for i = 0, part.nv - 1 do
            local o = i * 13 + 1
            verts[i] = {
                pos = Vector(s16(o) / 4000, s16(o + 2) / 4000, s16(o + 4) / 4000),
                normal = Vector(s8(o + 6) / 127, s8(o + 7) / 127, s8(o + 8) / 127),
                u = u16(vb, o + 9) / 65535, v = u16(vb, o + 11) / 65535,
            }
        end
        local tris = {}
        for i = 0, part.ni - 1 do tris[i + 1] = verts[u16(ib, i * 2 + 1)] end
        local m = Mesh(); m:BuildFromTriangles(tris)
        parts[#parts + 1] = { mesh = m, mat = MATS[part.mat] or MATS.collier }
    end
end

-- Repère du collier : X = axe du cou, Z = vers l'avant du joueur (le boîtier)
local function CollarMatrix(ply)
    local bone = ply:LookupBone(cfg.NeckBone)
    if not bone then return end
    local bm = ply:GetBoneMatrix(bone)
    if not bm then return end
    local pos, ang = bm:GetTranslation(), bm:GetAngles()
    -- Axe du cou = axe "avant" du bone de la tête (il remonte le long du cou sur le squelette
    -- ValveBiped) ; le bone du cou, lui, se plie avec la posture et n'est pas fiable
    local hb = ply:LookupBone("ValveBiped.Bip01_Head1")
    local hm = hb and ply:GetBoneMatrix(hb)
    local xAxis = Vector(0, 0, 1)
    if hm then
        xAxis = hm:GetAngles():Forward()
        pos = hm:GetTranslation() -- base du crâne : le collier se place juste dessous (CollarOffset)
    end
    xAxis:Normalize()
    -- Avant du cou : vers les yeux (suit la rotation de la tête, pas celle du corps)
    local fwd
    local ea = ply:LookupAttachment("eyes")
    local eyes = ea and ea > 0 and ply:GetAttachment(ea)
    if eyes then fwd = eyes.Pos - pos else fwd = ply:GetAngles():Forward() end
    local zAxis = fwd - xAxis * fwd:Dot(xAxis)
    if zAxis:LengthSqr() < 0.001 then zAxis = ang:Up() end
    zAxis:Normalize()
    -- Réglages fins (config) : décalage le long du cou / vers l'avant / sur le côté, puis rotations
    local side = zAxis:Cross(xAxis)
    pos = pos + xAxis * cfg.CollarOffset.x + zAxis * cfg.CollarOffset.y + side * cfg.CollarOffset.z
    local a = xAxis:AngleEx(zAxis)
    a:RotateAroundAxis(xAxis, cfg.CollarAngle.r)
    a:RotateAroundAxis(a:Up(), cfg.CollarAngle.y)
    a:RotateAroundAxis(a:Right(), cfg.CollarAngle.p)
    xAxis, zAxis = a:Forward(), a:Up()
    local yAxis = zAxis:Cross(xAxis)
    local m = Matrix()
    m:SetForward(xAxis); m:SetRight(-yAxis); m:SetUp(zAxis); m:SetTranslation(pos)
    local sc = cfg.CollarScale
    m:Scale(Vector(sc, sc, sc))
    return m, pos
end
COL049.CollarMatrix = CollarMatrix

local GLOW = Material("sprites/light_glow02_add")
local LED_DARK_GREEN = Color(30, 80, 40)
local LED_DARK_AMBER = Color(60, 40, 0)
local LED_PULSE_GREEN = Color(25, 90, 45)

local function DrawCollar(ply, mtx, pos)
    if not parts then Decode() end
    local lc = render.GetLightColor(pos)
    local lum = math.Clamp((lc.x + lc.y + lc.z) / 3 * 1.4, 0.08, 1.3)
    render.SuppressEngineLighting(true)
    render.ResetModelLighting(lum * 0.5, lum * 0.5, lum * 0.55)
    render.SetModelLighting(BOX_TOP, lum * 1.4, lum * 1.4, lum * 1.45)
    render.SetModelLighting(BOX_FRONT, lum * 1.1, lum * 1.1, lum * 1.1)
    cam.PushModelMatrix(mtx)
    for _, p in ipairs(parts) do
        render.SetMaterial(p.mat)
        p.mesh:Draw()
    end
    cam.PopModelMatrix()
    render.SuppressEngineLighting(false)

    -- Voyants : vert = verrouillé, ambre = sédation, rouge rapide = forçage
    local force = ply:GetNWFloat("COL_Force")
    local col1, col2 = C.green, LED_DARK_GREEN
    if force > 0.02 then
        local on = math.floor(CurTime() * (3 + force * 12)) % 2 == 0
        col1, col2 = on and C.red or C.redDk, on and C.redDk or C.red
    elseif COL049.IsSedated(ply) then
        col1 = math.floor(CurTime() * 2) % 2 == 0 and C.amber or LED_DARK_AMBER
    elseif math.floor(CurTime() * 1.2) % 2 == 1 then
        col1 = LED_PULSE_GREEN
    end
    local P = COL049.ModelPoints or {}
    render.SetMaterial(GLOW)
    if P.led1 then render.DrawSprite(mtx * P.led1, 1.6, 1.6, col1) end
    if P.led2 then render.DrawSprite(mtx * P.led2, 1.6, 1.6, col2) end
end

------------------------------------------------------------
-- Longe : câble qui pend entre l'anneau du collier et la main de l'escorte
------------------------------------------------------------
local CABLE = Material("cable/cable2")
local CABLE_COLOR = Color(70, 70, 75)
local function DrawLeash(esc, mtx, pos)
    local a = (COL049.ModelPoints and COL049.ModelPoints.ring) and (mtx * COL049.ModelPoints.ring) or pos
    local b
    if esc == LocalPlayer() and not esc:ShouldDrawLocalPlayer() then
        -- 1re personne : la longe arrive sous la télécommande tenue devant soi
        local ep, ea = EyePos(), EyeAngles()
        b = ep + ea:Forward() * 16 - ea:Up() * 11.5 - ea:Right() * 0.5
    else
        local hb = esc:LookupBone("ValveBiped.Bip01_R_Hand")
        local hm = hb and esc:GetBoneMatrix(hb)
        b = hm and hm:GetTranslation() or esc:GetPos() + Vector(0, 0, 40)
    end
    local sag = math.max(0, cfg.LeashLength - a:Distance(b)) * 0.35 + 6
    local mid = (a + b) / 2 - Vector(0, 0, sag)
    render.SetMaterial(CABLE)
    render.StartBeam(13)
    for i = 0, 12 do
        local t = i / 12
        render.AddBeam(a * (1 - t) ^ 2 + mid * 2 * (1 - t) * t + b * t * t, 0.9, t * 6, CABLE_COLOR)
    end
    render.EndBeam()
end

hook.Add("PostDrawTranslucentRenderables", "COL049.Draw", function(depth, sky)
    if depth or sky then return end
    local viewer = LocalPlayer()
    for _, ply in player.Iterator() do
        if COL049.IsCollared(ply) and ply:Alive() and not ply:IsDormant() then
            local drawCollar = ply ~= viewer or ply:ShouldDrawLocalPlayer()
            local esc = COL049.GetEscort(ply)
            local drawLeash = esc and not esc:IsDormant()
            if drawCollar or drawLeash then
                local mtx, pos = CollarMatrix(ply)
                if mtx then
                    if drawCollar then DrawCollar(ply, mtx, pos) end
                    if drawLeash then DrawLeash(esc, mtx, pos) end
                end
            end
        end
    end
end)

------------------------------------------------------------
-- Sédation : vue trouble et vacillante
------------------------------------------------------------
local sedateUntil = 0
net.Receive("COL049.Effect", function() sedateUntil = CurTime() + net.ReadFloat() end)

hook.Add("RenderScreenspaceEffects", "COL049.Sedate", function()
    local left = sedateUntil - CurTime()
    if left <= 0 then return end
    local k = math.min(1, left / 2)
    DrawMotionBlur(0.08, 0.9 * k, 0.02)
    DrawToyTown(math.floor(6 * k), ScrH() * 0.6)
    DrawColorModify({
        ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
        ["$pp_colour_brightness"] = -0.08 * k, ["$pp_colour_contrast"] = 1 - 0.15 * k,
        ["$pp_colour_colour"] = 1 - 0.6 * k, ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
    })
end)

hook.Add("CalcView", "COL049.Sway", function(ply, pos, ang)
    local left = sedateUntil - CurTime()
    if left <= 0 then return end
    local k = math.min(1, left / 2)
    ang.r = ang.r + math.sin(CurTime() * 1.3) * 6 * k
    ang.p = ang.p + math.sin(CurTime() * 0.9) * 2 * k
end)

------------------------------------------------------------
-- ALERTES : cartes empilées en haut de l'écran
------------------------------------------------------------
local alerts = {}
COL049.LastAlarm = COL049.LastAlarm or 0
net.Receive("COL049.Alert", function()
    local a = { text = COL049.Tr(net.ReadString()), level = net.ReadUInt(2), born = CurTime() }
    table.insert(alerts, 1, a)
    while #alerts > 4 do table.remove(alerts) end
    if a.level == 2 then COL049.LastAlarm = CurTime() end
    surface.PlaySound(a.level == 2 and "collier049/alarm.wav" or (a.level == 1 and "collier049/beep.wav" or "buttons/blip1.wav"))
    chat.AddText(a.level == 2 and Color(232, 60, 50) or (a.level == 1 and Color(240, 170, 40) or Color(110, 170, 240)), "[Collier 049] ", Color(235, 235, 235), a.text)
end)

local TITLES = { [0] = COL049.Bi("PROTOCOLE 049", "PROTOCOL 049"), [1] = "AVERTISSEMENT", [2] = COL049.Bi("ALERTE DE CONFINEMENT", "CONTAINMENT ALERT") }

------------------------------------------------------------
-- Balises de suivi pour la Sécurité
------------------------------------------------------------

------------------------------------------------------------
-- HUD DU SUJET (049) : état du collier et forçage
------------------------------------------------------------

------------------------------------------------------------
-- ÉCRAN DE LA TÉLÉCOMMANDE (render target plaqué sur le modèle de vue)
------------------------------------------------------------
local SW, SH = 512, 361
local RT = GetRenderTarget("col049_ecran_rt", 512, 512)
CreateMaterial("col049_ecran", "UnlitGeneric", { ["$basetexture"] = RT:GetName(), ["$model"] = "1" })
COL049.ScreenMaterialName = "col049_ecran"

local function Chip(text, x, y, col)
    surface.SetFont("COLS_Chip")
    local tw, th = surface.GetTextSize(text)
    draw.RoundedBox(8, x, y, tw + 22, th + 8, Color(col.r, col.g, col.b, 40))
    draw.SimpleText(text, "COLS_Chip", x + 11, y + 4, col)
    return tw + 22
end

local function Screen(wep)
    local me = LocalPlayer()
    local now = CurTime()
    surface.SetDrawColor(10, 13, 18, 255); surface.DrawRect(0, 0, SW, SH)
    -- bandeau : état général + heure (rouge clignotant en cas d'alerte)
    local alarm = now - (COL049.LastAlarm or 0) < 5
    local hc = alarm and (math.floor(now * 3) % 2 == 0 and C.red or C.redDk) or Color(26, 31, 40)
    surface.SetDrawColor(hc); surface.DrawRect(0, 0, SW, 68)
    Dot(34, 34, 10, alarm and C.text or C.green, alarm and nil or 1)
    draw.SimpleText(alarm and "ALERTE" or COL049.Bi("COLLIER 049", "COLLAR 049"), "COLS_Head", 58, 34, C.text, 0, 1)
    draw.SimpleText(os.date("%H:%M"), "COLS_Head", SW - 20, 34, alarm and C.text or C.dim, TEXT_ALIGN_RIGHT, 1)

    local kind = wep:GetActKind()
    if kind ~= 0 then
        local frac = math.Clamp((now - wep:GetActStart()) / math.max(0.01, wep:GetActEnd() - wep:GetActStart()), 0, 1)
        local col = kind == 1 and C.amber or C.blue
        draw.SimpleText(kind == 1 and "VERROUILLAGE" or "OUVERTURE", "COLS_Head", 24, 110, col, 0, 1)
        draw.SimpleText(math.floor(frac * 100) .. "%", "COLS_Huge", SW - 24, 112, C.text, TEXT_ALIGN_RIGHT, 1)
        local t = IsValid(wep:GetActTarget()) and wep:GetActTarget():Nick() or ""
        draw.SimpleText(Fit(t, "COLS_Small", SW - 48), "COLS_Small", 24, 178, C.dim, 0, 1)
        Bar(24, 214, SW - 48, 34, frac, col)
    else
        local rows = {}
        for _, p in ipairs(player.GetAll()) do if COL049.IsCollared(p) then rows[#rows + 1] = p end end
        if #rows == 0 then
            draw.SimpleText(COL049.Bi("AUCUN SUJET", "NO SUBJECT"), "COLS_Name", SW / 2, 172, C.faint, TEXT_ALIGN_CENTER, 1)
        else
            -- sujet le plus proche en grand
            table.sort(rows, function(a, b) return a:GetPos():DistToSqr(me:GetPos()) < b:GetPos():DistToSqr(me:GetPos()) end)
            local p = rows[1]
            local st, col, blink = SubjectState(p)
            local dist = math.Round(me:GetPos():Distance(p:GetPos()) * 0.01905)
            draw.SimpleText(Fit(p:Nick(), "COLS_Name", SW - 150), "COLS_Name", 24, 118, C.text, 0, 1)
            draw.SimpleText(dist .. " m", "COLS_Head", SW - 24, 118, C.dim, TEXT_ALIGN_RIGHT, 1)
            -- état en grand bandeau coloré
            local on = not blink or math.floor(now * blink) % 2 == 0
            draw.RoundedBox(12, 20, 160, SW - 40, 70, Color(col.r, col.g, col.b, on and 60 or 25))
            draw.SimpleText(st, "COLS_Chip", 40, 195, col, 0, 1)
            if COL049.GetEscort(p) == me then draw.SimpleText("LONGE", "COLS_Chip", SW - 40, 195, C.blue, TEXT_ALIGN_RIGHT, 1) end
            if #rows > 1 then draw.SimpleText("+" .. (#rows - 1), "COLS_Small", SW / 2, 258, C.dim, TEXT_ALIGN_CENTER, 1) end
        end
    end

    -- pied : injecteur de sédatif
    surface.SetDrawColor(26, 31, 40); surface.DrawRect(0, SH - 68, SW, 68)
    local left = me:GetNWFloat("COL_NextSedate") - now
    if left > 0 then
        draw.SimpleText(COL049.Bi("SÉDATIF ", "SEDATIVE ") .. math.ceil(left) .. "s", "COLS_Chip", 20, SH - 34, C.amber, 0, 1)
        Bar(270, SH - 42, SW - 290, 16, 1 - left / cfg.SedateCooldown, C.amber)
    else
        draw.SimpleText(COL049.Bi("SÉDATIF PRÊT", "SEDATIVE READY"), "COLS_Chip", 20, SH - 34, C.green, 0, 1)
    end
    -- léger reflet du verre
    draw.NoTexture()
    surface.SetDrawColor(255, 255, 255, 4)
    surface.DrawPoly({ { x = SW * 0.6, y = 0 }, { x = SW, y = 0 }, { x = SW, y = SH * 0.2 }, { x = SW * 0.35, y = SH }, { x = 0, y = SH }, { x = 0, y = SH * 0.95 } })
end

function COL049.DrawScreen(wep)
    render.PushRenderTarget(RT)
    render.Clear(0, 0, 0, 255, true, true)
    cam.Start2D()
        local ok, err = pcall(Screen, wep)
        if not ok then COL049.LogError("écran", err) end
    cam.End2D()
    render.PopRenderTarget()
end

------------------------------------------------------------
-- HUD DU KIT : jauge discrète sous le viseur + rappel des commandes
------------------------------------------------------------
local function Key(x, y, key, label)
    surface.SetFont("COL_Key")
    local kw = surface.GetTextSize(key) + 14
    draw.RoundedBox(4, x, y - 10, kw, 20, C.card2)
    draw.SimpleText(key, "COL_Key", x + kw / 2, y, C.text, TEXT_ALIGN_CENTER, 1)
    surface.SetFont("COL_Label")
    local lw = surface.GetTextSize(label)
    draw.SimpleText(label, "COL_Label", x + kw + 7, y, C.text, 0, 1)
    return kw + 7 + lw + 18
end

function COL049.DrawKitHUD(wep)
    -- pas de HUD : la progression se voit sur l'écran de la tablette
end

