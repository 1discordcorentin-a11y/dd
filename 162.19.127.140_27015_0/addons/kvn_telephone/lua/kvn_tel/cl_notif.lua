-- oink.industries
-- lua source: addons/kvn_telephone/lua/kvn_tel/cl_notif.lua






local T = KvnTel
local file_ = {}
local actuelle

local function polices()
    local k = math.max(0.75, ScrH() / 1080)
    surface.CreateFont("KvnTel.BanTitre", { font = "Kaven Texte Fort", size = math.floor(17 * k), weight = 400, antialias = true, extended = true })
    surface.CreateFont("KvnTel.BanTexte", { font = "Kaven Texte Moyen", size = math.floor(16 * k), weight = 400, antialias = true, extended = true })
    surface.CreateFont("KvnTel.BanHeure", { font = "Kaven Texte Moyen", size = math.floor(13 * k), weight = 400, antialias = true, extended = true })
    surface.CreateFont("KvnTel.Ban17", { font = "Kaven Titre", size = math.floor(19 * k), weight = 400, antialias = true, extended = true })
    return k
end
local K = polices()
hook.Add("OnScreenSizeChanged", "KvnTel_BanPolices", function() K = polices() end)

local APPS = {
    messages = { fond = Color(29, 190, 174), nom = "Messages" },
    contacts = { fond = Color(142, 150, 157), nom = "Contacts" },
    pressing = { fond = Color(243, 237, 226), nom = "Pressing Delorme" },
    plans = { fond = Color(226, 236, 229), nom = "Plans" },
    urssaf = { fond = Color(61, 88, 214), nom = "URSSAF" },
    police = { fond = Color(93, 161, 255), nom = "Police" },
    primes = { fond = Color(255, 181, 71), nom = "Primes" },
    combat = { fond = Color(29, 50, 61), nom = "Le Ring" },
    presse = { fond = Color(236, 112, 94), nom = "La Presse" },
    telephone = { fond = Color(58, 190, 104), nom = "Téléphone" },
    systeme = { fond = Color(40, 46, 52), nom = "Téléphone" },
}

local COMBINE = { -0.3, -0.1, -0.2, -0.2, 0.2, 0.2, 0.1, 0.3 }
local combineV = { {}, {}, {}, {} }
local ENCRE_PRIMES = Color(43, 22, 0)
local PRESSE_ENCRE, PRESSE_PHOTO = Color(15, 42, 51, 150), Color(240, 106, 90)




local GANT = {
    { Color(15, 42, 51, 77), { 0.267, 0.543, 0.243, 0.443, 0.245, 0.351, 0.271, 0.268, 0.318, 0.199, 0.383, 0.145, 0.463, 0.110, 0.548, 0.097, 0.625, 0.109, 0.692, 0.143, 0.748, 0.196, 0.790, 0.265, 0.815, 0.348, 0.817, 0.450, 0.791, 0.537, 0.743, 0.605, 0.676, 0.652, 0.414, 0.727, 0.350, 0.704, 0.302, 0.638 } },
    { Color(15, 42, 51, 77), { 0.383, 0.717, 0.697, 0.627, 0.762, 0.788, 0.764, 0.818, 0.752, 0.841, 0.724, 0.855, 0.498, 0.920, 0.467, 0.922, 0.445, 0.910, 0.431, 0.883 } },
    { Color(217, 80, 63), { 0.370, 0.672, 0.684, 0.582, 0.749, 0.742, 0.751, 0.773, 0.739, 0.796, 0.711, 0.810, 0.485, 0.875, 0.454, 0.877, 0.432, 0.865, 0.418, 0.837 } },
    { Color(244, 241, 232), { 0.398, 0.743, 0.717, 0.652, 0.736, 0.718, 0.417, 0.809 } },
    { Color(240, 106, 90), { 0.254, 0.498, 0.230, 0.398, 0.232, 0.306, 0.258, 0.223, 0.305, 0.153, 0.370, 0.100, 0.450, 0.064, 0.535, 0.052, 0.612, 0.064, 0.679, 0.098, 0.735, 0.150, 0.777, 0.220, 0.802, 0.303, 0.804, 0.405, 0.778, 0.491, 0.730, 0.560, 0.663, 0.607, 0.401, 0.682, 0.337, 0.658, 0.289, 0.592 } },
    { Color(255, 138, 115), { 0.365, 0.462, 0.398, 0.475, 0.419, 0.501, 0.426, 0.535, 0.414, 0.569, 0.377, 0.608, 0.331, 0.634, 0.282, 0.644, 0.235, 0.636, 0.196, 0.609, 0.172, 0.564, 0.169, 0.518, 0.187, 0.475, 0.224, 0.442, 0.280, 0.424 } },
    { Color(255, 255, 255, 140), { 0.570, 0.127, 0.567, 0.155, 0.537, 0.191, 0.488, 0.224, 0.433, 0.246, 0.387, 0.251, 0.362, 0.238, 0.364, 0.210, 0.394, 0.174, 0.443, 0.141, 0.498, 0.119, 0.545, 0.114 } },
    { Color(255, 209, 102), { 0.805, 0.195, 0.825, 0.094, 0.835, 0.151, 0.891, 0.138, 0.857, 0.185, 0.906, 0.216, 0.849, 0.225, 0.862, 0.281, 0.815, 0.248, 0.784, 0.296, 0.775, 0.240, 0.719, 0.252, 0.752, 0.206, 0.704, 0.175, 0.760, 0.165, 0.748, 0.109, 0.794, 0.143, 0.825, 0.094 } },
}

local function dessinerGant(x, y, s)
    draw.NoTexture()
    for _, f in ipairs(GANT) do
        local p, v = f[2], f.v
        if not v then
            v = {}
            for i = 1, #p / 2 do v[i] = {} end
            f.v = v
        end
        for i = 1, #v do
            v[i].x = x + p[2 * i - 1] * s
            v[i].y = y + p[2 * i] * s
        end
        surface.SetDrawColor(f[1])
        surface.DrawPoly(v)
    end
end


local function picto(app, x, y, s)
    local a = APPS[app] or APPS.systeme
    draw.RoundedBox(math.floor(s * 0.24), x, y, s, s, a.fond)
    local cx, cy = x + s / 2, y + s / 2
    if app == "messages" then
        draw.RoundedBox(math.floor(s * 0.22), cx - s * 0.3, cy - s * 0.24, s * 0.6, s * 0.44, color_white)
        draw.NoTexture()
        surface.SetDrawColor(255, 255, 255)
        surface.DrawPoly({ { x = cx - s * 0.2, y = cy + s * 0.12 }, { x = cx - s * 0.06, y = cy + s * 0.18 }, { x = cx - s * 0.24, y = cy + s * 0.3 } })
    elseif app == "contacts" then
        draw.RoundedBox(s * 0.14, cx - s * 0.14, cy - s * 0.3, s * 0.28, s * 0.28, Color(236, 238, 240))
        draw.RoundedBoxEx(s * 0.2, cx - s * 0.28, cy + 0.02 * s, s * 0.56, s * 0.26, Color(236, 238, 240), true, true, false, false)
    elseif app == "pressing" then
        surface.SetDrawColor(168, 67, 44)
        local l = math.max(2, math.floor(s * 0.06))
        for i = 0, l - 1 do
            surface.DrawLine(cx, cy - s * 0.06 + i * 0.5, cx - s * 0.32, cy + s * 0.2 + i * 0.5)
            surface.DrawLine(cx, cy - s * 0.06 + i * 0.5, cx + s * 0.32, cy + s * 0.2 + i * 0.5)
            surface.DrawLine(cx - s * 0.32, cy + s * 0.2 + i, cx + s * 0.32, cy + s * 0.2 + i)
            surface.DrawLine(cx + i * 0.5, cy - s * 0.06, cx + i * 0.5, cy - s * 0.18)
        end
        draw.RoundedBox(s * 0.08, cx - s * 0.02, cy - s * 0.3, s * 0.16, s * 0.14, Color(168, 67, 44))
        draw.RoundedBox(s * 0.05, cx + s * 0.01, cy - s * 0.27, s * 0.1, s * 0.08, a.fond)
    elseif app == "plans" then
        draw.RoundedBox(s * 0.2, cx - s * 0.2, cy - s * 0.32, s * 0.4, s * 0.4, Color(240, 106, 90))
        draw.NoTexture()
        surface.SetDrawColor(240, 106, 90)
        surface.DrawPoly({ { x = cx - s * 0.17, y = cy - s * 0.02 }, { x = cx + s * 0.17, y = cy - s * 0.02 }, { x = cx, y = cy + s * 0.3 } })
        draw.RoundedBox(s * 0.08, cx - s * 0.08, cy - s * 0.2, s * 0.16, s * 0.16, color_white)
    elseif app == "urssaf" then

        draw.RoundedBox(math.max(2, math.floor(s * 0.06)), cx - s * 0.25, cy - s * 0.31, s * 0.42, s * 0.54, color_white)
        surface.SetDrawColor(15, 42, 51, 120)
        local e = math.max(1, math.floor(s * 0.045))
        surface.DrawRect(cx - s * 0.16, cy - s * 0.19, s * 0.24, e)
        surface.DrawRect(cx - s * 0.16, cy - s * 0.09, s * 0.17, e)
        draw.RoundedBox(math.floor(s * 0.15), cx + s * 0.01, cy + s * 0.03, s * 0.3, s * 0.3, Color(240, 106, 90))
        draw.RoundedBox(math.floor(s * 0.07), cx + s * 0.09, cy + s * 0.11, s * 0.14, s * 0.14, color_white)
    elseif app == "police" then

        draw.SimpleTextOutlined("17", "KvnTel.Ban17", cx, cy + s * 0.02, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, math.max(1, math.floor(s * 0.04)), Color(15, 42, 51))
    elseif app == "primes" then

        local e = math.max(2, math.floor(s * 0.07 + 0.5))
        local r = math.floor(s * 0.19 + 0.5)
        draw.RoundedBox(r + e / 2, cx - r - e / 2, cy - r - e / 2, 2 * r + e, 2 * r + e, ENCRE_PRIMES)
        draw.RoundedBox(r - e / 2, cx - r + e / 2, cy - r + e / 2, 2 * r - e, 2 * r - e, a.fond)
        local b1, b2 = s * 0.171, s * 0.329
        surface.SetDrawColor(ENCRE_PRIMES)
        surface.DrawRect(cx - e / 2, cy - b2, e, b2 - b1)
        surface.DrawRect(cx - e / 2, cy + b1, e, b2 - b1)
        surface.DrawRect(cx - b2, cy - e / 2, b2 - b1, e)
        surface.DrawRect(cx + b1, cy - e / 2, b2 - b1, e)
        local p = math.max(2, math.floor(s * 0.058 + 0.5))
        draw.RoundedBox(p, cx - p, cy - p, 2 * p, 2 * p, ENCRE_PRIMES)
    elseif app == "combat" then
        dessinerGant(x, y, s)
    elseif app == "telephone" then
        for i = 1, 4 do
            combineV[i].x = cx + COMBINE[2 * i - 1] * s
            combineV[i].y = cy + COMBINE[2 * i] * s
        end
        draw.NoTexture()
        surface.SetDrawColor(255, 255, 255)
        surface.DrawPoly(combineV)
        local r = math.floor(s * 0.13)
        draw.RoundedBox(r, cx - s * 0.2 - r, cy - s * 0.25 - r, 2 * r, 2 * r, color_white)
        draw.RoundedBox(r, cx + s * 0.25 - r, cy + s * 0.2 - r, 2 * r, 2 * r, color_white)
    elseif app == "presse" then

        draw.RoundedBox(math.max(2, math.floor(s * 0.07)), cx - s * 0.3, cy - s * 0.25, s * 0.6, s * 0.5, color_white)
        local e = math.max(1, math.floor(s * 0.05))
        surface.SetDrawColor(PRESSE_ENCRE)
        surface.DrawRect(cx - s * 0.21, cy - s * 0.16, s * 0.42, e + 1)
        surface.DrawRect(cx + s * 0.02, cy - s * 0.04, s * 0.19, e)
        surface.DrawRect(cx + s * 0.02, cy + s * 0.07, s * 0.14, e)
        draw.RoundedBox(math.max(1, math.floor(s * 0.03)), cx - s * 0.21, cy - s * 0.05, s * 0.17, s * 0.19, PRESSE_PHOTO)
    else
        draw.RoundedBox(s * 0.1, cx - s * 0.16, cy - s * 0.28, s * 0.32, s * 0.56, Color(200, 206, 210))
    end
end


local function lignes(txt, police, w)
    surface.SetFont(police)
    local out, cur = {}, ""
    for mot in string.gmatch(txt, "%S+") do
        local essai = cur == "" and mot or (cur .. " " .. mot)
        if surface.GetTextSize(essai) > w and cur ~= "" then
            out[#out + 1] = cur
            cur = mot
            if #out == 2 then break end
        else
            cur = essai
        end
    end
    if #out < 2 and cur ~= "" then out[#out + 1] = cur end
    if #out == 2 then

        while surface.GetTextSize(out[2] .. "…") > w and #out[2] > 1 do
            out[2] = (string.gsub(out[2], "[%z\1-\127\194-\244][\128-\191]*$", ""))
        end
        if #txt > #(out[1] .. " " .. out[2]) + 1 then out[2] = string.TrimRight(out[2]) .. "…" end
    end
    return out
end

local function dessiner()
    local n = actuelle
    if not n then return end
    local t = RealTime() - n.debut
    local entree, sortie = math.Clamp(t / 0.35, 0, 1), math.Clamp((t - n.duree) / 0.3, 0, 1)
    local ease = function(x) return 1 - (1 - x) ^ 3 end
    local p = ease(entree) - ease(sortie)
    if t > n.duree + 0.3 then
        actuelle = table.remove(file_, 1)
        if actuelle then actuelle.debut = RealTime() else hook.Remove("HUDPaint", "KvnTel_Bandeau") end
        return
    end
    local w = math.floor(430 * K)
    local pad = math.floor(14 * K)
    local icone = math.floor(38 * K)
    local lg = lignes(n.texte or "", "KvnTel.BanTexte", w - pad * 3 - icone)
    local lh = math.floor(20 * K)
    local h = pad * 2 + math.floor(22 * K) + #lg * lh
    local x = ScrW() / 2 - w / 2

    local haut = 18 * K
    if KvnFx and KvnFx.MaCouverture then haut = haut + 36 * K end
    if T.Etat and T.Etat.dest then haut = haut + 46 * K end
    local Z = KAVEN and KAVEN.Zones
    if Z and Z.Sous then
        T.PoseSaZone = true
        haut = Z.Sous("tel_bandeau", x, haut, w, h, Z.RANG.fixe + 1, 8 * K)
        Z.Poser("tel_bandeau", x, haut, w, h, Z.RANG.fixe + 1)
    end
    local y = math.floor(-h - 10 + (h + 10 + haut) * p)

    draw.RoundedBox(math.floor(22 * K), x, y + 3, w, h, Color(0, 0, 0, 60 * p))
    draw.RoundedBox(math.floor(22 * K), x, y, w, h, Color(20, 30, 36, 232 * p))
    surface.SetDrawColor(255, 255, 255, 22 * p)
    surface.DrawRect(x + 22 * K, y, w - 44 * K, 1)
    picto(n.app, x + pad, y + pad, icone)
    local tx = x + pad * 2 + icone
    local titre = n.titre ~= "" and n.titre or (APPS[n.app] or APPS.systeme).nom
    draw.SimpleText(titre, "KvnTel.BanTitre", tx, y + pad - 2, Color(244, 247, 243, 255 * p))
    draw.SimpleText("maintenant", "KvnTel.BanHeure", x + w - pad, y + pad, Color(244, 247, 243, 140 * p), TEXT_ALIGN_RIGHT)
    for i, l in ipairs(lg) do
        draw.SimpleText(l, "KvnTel.BanTexte", tx, y + pad + math.floor(21 * K) + (i - 1) * lh, Color(226, 232, 234, 235 * p))
    end
end

function T.Bandeau(app, titre, texte)
    local n = { app = APPS[app] and app or "systeme", titre = tostring(titre or ""), texte = tostring(texte or ""), duree = 4.5 }
    if actuelle then
        if #file_ < 4 then file_[#file_ + 1] = n end
        return
    end
    n.debut = RealTime()
    actuelle = n
    hook.Add("HUDPaint", "KvnTel_Bandeau", dessiner)
end

