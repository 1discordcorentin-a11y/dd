-- oink.industries
-- lua source: addons/sunseteasy_ameliorations/lua/sunseteasy_ameliorations/cl_ameliorations.lua
--[[
    Caisses mystère : client.
    SunsetAmelio.Moi = mes améliorations (envoyées par le serveur), lues par les crochets TFA
    pour prédire chargeur, précision et recharge de MES armes. Au-dessus des munitions
    (cl_munitions.lua de opti_sunset_hud) : les 4 rerolls de l'arme en main et le compteur d'éliminations.
]]--

local A = SunsetAmelio
local C = A.Config

A.Moi = A.Moi or { armes = {}, couleurs = {}, equipe = {}, gratuits = 0, points = 0, charge = false }
-- Derniers gros tirages (Épique et mieux) : { l = { {s, n, r, q, ty, c, v, t, av} }, decalage = horloge du PC - celle du serveur }
A.Gains = A.Gains or { l = {}, decalage = 0 }

local NET = {
    Action = "SunsetAmelio.Action",
    Etat = "SunsetAmelio.Etat",
    Resultat = "SunsetAmelio.Resultat",
    Kills = "SunsetAmelio.Kills",
    Admin = "SunsetAmelio.Admin",
    Gains = "SunsetAmelio.Gains",
}

-- Demande au serveur : action (A.ACT) puis ses textes (type, arme, couleur...)
function A.Envoyer(action, a, b)
    net.Start(NET.Action)
        net.WriteUInt(action, 4)
        if a ~= nil then net.WriteString(tostring(a)) end
        if b ~= nil then net.WriteString(tostring(b)) end
    net.SendToServer()
end

-- Dons de rerolls gratuits (F1 > Reroll > Options) : le serveur n'accepte que le compte du gérant, et revérifie tout.
-- quoi : 1 liste, 2 donner, 3 retirer, 4 tout le serveur, 5 un joueur au hasard
function A.EnvoyerAdmin(quoi, n, sid)
    net.Start(NET.Admin)
        net.WriteUInt(quoi, 3)
        if quoi ~= 1 then
            net.WriteUInt(math.Clamp(math.floor(tonumber(n) or 1), 1, 255), 8)
            if quoi == 2 or quoi == 3 then net.WriteString(tostring(sid or "")) end
        end
    net.SendToServer()
end

net.Receive(NET.Admin, function()
    local n = net.ReadUInt(16)
    local data = n > 0 and net.ReadData(n) or ""
    local json = util.Decompress(data)
    local t = json and util.JSONToTable(json)
    if not istable(t) then return end
    A.AdminInfo = t
    hook.Run("SunsetAmelio_Admin", t)
end)

net.Receive(NET.Etat, function()
    local n = net.ReadUInt(16)
    local data = n > 0 and net.ReadData(n) or ""
    local json = util.Decompress(data)
    local t = json and util.JSONToTable(json)
    if not istable(t) then return end

    local armes = {}
    for classe, a in pairs(t.armes or {}) do
        if istable(a) then armes[tostring(classe)] = a end
    end

    A.Moi = {
        armes = armes,
        couleurs = istable(t.couleurs) and t.couleurs or {},
        equipe = istable(t.equipe) and t.equipe or {},
        gratuits = math.max(math.floor(tonumber(t.gratuits) or 0), 0),
        points = math.max(math.floor(tonumber(t.points) or 0), 0),
        charge = t.charge and true or false,
    }
    hook.Run("SunsetAmelio_Etat")
end)

net.Receive(NET.Gains, function()
    local n = net.ReadUInt(16)
    local data = n > 0 and net.ReadData(n) or ""
    local json = util.Decompress(data)
    local t = json and util.JSONToTable(json)
    if not istable(t) then return end
    local l = {}
    for _, g in ipairs(istable(t.l) and t.l or {}) do
        if istable(g) then l[#l + 1] = g end
    end
    A.Gains = { l = l, decalage = os.time() - (tonumber(t.now) or os.time()) }
    hook.Run("SunsetAmelio_Gains")
end)

net.Receive(NET.Resultat, function()
    local r = {
        ok = net.ReadBool(),
        action = net.ReadUInt(4),
        message = net.ReadString(),
        rarete = net.ReadUInt(4),
        typ = net.ReadString(),
        classe = net.ReadString(),
        valeur = net.ReadInt(32),
        couleur = net.ReadString(),
        rendu = net.ReadUInt(20),
    }

    -- Le panneau « Caisse mystère » s'en occupe (animation) ; sinon, simple notification
    if hook.Run("SunsetAmelio_Resultat", r) then return end
    if r.message ~= "" then
        notification.AddLegacy(r.message, r.ok and NOTIFY_GENERIC or NOTIFY_ERROR, 5)
    end
end)

net.Receive(NET.Kills, function()
    local classe, n = net.ReadString(), net.ReadUInt(32)
    A.Moi.armes[classe] = A.Moi.armes[classe] or {}
    A.Moi.armes[classe].compteur = n
    A.DernierKill = CurTime()
end)

-- Au cas où l'état arrive avant que le client soit prêt : on le redemande une fois
hook.Add("InitPostEntity", "SunsetAmelio", function()
    timer.Simple(20, function()
        if not A.Moi.charge then A.Envoyer(A.ACT.Etat) end
    end)
end)

--[[----------------------------------------------------------------------
    En bas à droite, pour l'arme en main :
      - tout en bas, les 4 rerolls (Chargeur, Canon, Poignée, Vitesse rechargement) : icône + valeur
        dans la couleur de la rareté, « 0 » grisé tant que l'arme n'a pas ce reroll ;
      - au-dessus, la boîte des munitions (opti_sunset_hud, cl_munitions.lua), remontée de A.HUDDecalage(wep) ;
      - à gauche des munitions, le compteur d'éliminations s'il est installé sur l'arme, en tuiles
        comme la fiche du compteur dans la boutique (zéros éteints, chiffres dorés, ils défilent à
        chaque kill) : cl_munitions.lua appelle A.HUDCompteur avec la place de sa boîte.
    Demandé par le gérant le 10/12 : rerolls tout en bas, balles au-dessus, compteur à gauche des balles.
    Seulement pour les armes améliorables. Positions et icônes : calculées au changement de
    résolution ; textes et couleurs : quand une valeur change.
------------------------------------------------------------------------]]
local L = {}
local orange = Color(255, 177, 85)
local ORDRE = { "chargeur", "canon", "poignee", "recharge" }
local colEteint = Color(255, 255, 255, 55)
local colTexteEteint = Color(255, 255, 255, 85)
local colSepare = Color(255, 255, 255, 18)

-- Compteur d'éliminations en tuiles
local OR = Color(255, 201, 60)
local colLueur = Color(255, 176, 30, 210)
local colChiffreEteint = Color(255, 255, 255, 36)
local colTuile = Color(21, 23, 29, 245)
local colTuileHaut = Color(255, 255, 255, 8)
local colOmbre = Color(0, 0, 0, 110)
local colFente = Color(0, 0, 0, 160)
local CHIFFRES_MIN = 4

-- SUNSET 13/12/2026 : avec un HUD sans boîte (Épuré ou Anneaux, convar sunset_hud_style), les rerolls
-- et le compteur n'ont plus de fond non plus : icônes et chiffres avec contour (Sunset.Epure).
-- Avec les autres HUD (Capsules, Tuiles, Dock, Ancien), rien ne change.
local cvStyleHUD
local function SansBoite()
    if not (Sunset and Sunset.Epure) then return false end
    cvStyleHUD = cvStyleHUD or GetConVar("sunset_hud_style")
    if not cvStyleHUD then return false end
    local i = cvStyleHUD:GetInt()
    return i == 0 or i == 2
end
local colOmbreIcone = Color(0, 0, 0, 170)
local DUREE_ROULE = 0.3

-- Polygone remis dans le sens des aiguilles d'une montre (sinon surface.DrawPoly ne l'affiche pas)
local function Poly(pts)
    local aire = 0
    for i = 1, #pts do
        local a, b = pts[i], pts[i % #pts + 1]
        aire = aire + a.x * b.y - b.x * a.y
    end
    if aire >= 0 then return pts end
    local r = {}
    for i = #pts, 1, -1 do r[#r + 1] = pts[i] end
    return r
end

local function Rect(t, x, y, w, h)
    t[#t + 1] = Poly({ { x = x, y = y }, { x = x + w, y = y }, { x = x + w, y = y + h }, { x = x, y = y + h } })
end

-- Trait épais de (x1, y1) à (x2, y2)
local function Trait(t, x1, y1, x2, y2, ep)
    local dx, dy = x2 - x1, y2 - y1
    local l = math.sqrt(dx * dx + dy * dy)
    if l <= 0 then return end
    local nx, ny = -dy / l * ep / 2, dx / l * ep / 2
    t[#t + 1] = Poly({ { x = x1 + nx, y = y1 + ny }, { x = x2 + nx, y = y2 + ny }, { x = x2 - nx, y = y2 - ny }, { x = x1 - nx, y = y1 - ny } })
end

local function Disque(t, cx, cy, r, n)
    local p = {}
    for i = 0, n - 1 do
        local a = i / n * math.pi * 2
        p[#p + 1] = { x = cx + math.cos(a) * r, y = cy + math.sin(a) * r }
    end
    t[#t + 1] = Poly(p)
end

-- Cercle épais, en petits quadrilatères
local function Anneau(t, cx, cy, r, ep)
    local n, ri = 16, r - ep -- SUNSET PERF 22/12/2026 : 28 -> 16 côtés, écart au cercle sous 0,2 pixel
    for i = 0, n - 1 do
        local a1, a2 = i / n * math.pi * 2, (i + 1) / n * math.pi * 2
        local c1, s1, c2, s2 = math.cos(a1), math.sin(a1), math.cos(a2), math.sin(a2)
        t[#t + 1] = Poly({
            { x = cx + c1 * r, y = cy + s1 * r }, { x = cx + c2 * r, y = cy + s2 * r },
            { x = cx + c2 * ri, y = cy + s2 * ri }, { x = cx + c1 * ri, y = cy + s1 * ri },
        })
    end
end

-- Les icônes, dans un carré (x, y, s) : une liste de polygones
local ICONES = {
    -- Chargeur : trois balles debout
    chargeur = function(x, y, s)
        local t, w = {}, s * 0.24
        for k = 0, 2 do
            local bx = x + s * (0.03 + k * 0.355)
            t[#t + 1] = Poly({
                { x = bx, y = y + s * 0.40 }, { x = bx, y = y + s * 0.24 }, { x = bx + w / 2, y = y + s * 0.02 },
                { x = bx + w, y = y + s * 0.24 }, { x = bx + w, y = y + s * 0.40 },
            })
            Rect(t, bx, y + s * 0.47, w, s * 0.51)
        end
        return t
    end,
    -- Canon (dégâts) : une explosion
    canon = function(x, y, s)
        local t, cx, cy = {}, x + s / 2, y + s / 2
        local r = s * 0.2
        for i = 0, 7 do
            local a = i / 8 * math.pi * 2 - math.pi / 2
            local R = (i % 2 == 0) and s * 0.5 or s * 0.36
            local a1, a2 = a - math.pi / 8, a + math.pi / 8
            t[#t + 1] = Poly({
                { x = cx, y = cy }, { x = cx + math.cos(a1) * r, y = cy + math.sin(a1) * r },
                { x = cx + math.cos(a) * R, y = cy + math.sin(a) * R }, { x = cx + math.cos(a2) * r, y = cy + math.sin(a2) * r },
            })
        end
        return t
    end,
    -- Poignée (précision) : un viseur
    poignee = function(x, y, s)
        local t, cx, cy = {}, x + s / 2, y + s / 2
        local ep, l = math.max(2, s * 0.11), s * 0.27
        Anneau(t, cx, cy, s * 0.36, ep)
        Rect(t, cx - ep / 2, y, ep, l)
        Rect(t, cx - ep / 2, y + s - l, ep, l)
        Rect(t, x, cy - ep / 2, l, ep)
        Rect(t, x + s - l, cy - ep / 2, l, ep)
        Disque(t, cx, cy, ep * 0.8, 10)
        return t
    end,
    -- Vitesse de rechargement : un chrono
    recharge = function(x, y, s)
        local t = {}
        local ep, r = math.max(2, s * 0.11), s * 0.4
        local cx, cy = x + s / 2, y + s - r
        Anneau(t, cx, cy, r, ep)
        Rect(t, cx - s * 0.12, y, s * 0.24, ep)
        Rect(t, cx - ep / 2, y + ep * 0.5, ep, (cy - r) - y)
        Trait(t, cx + r * 0.7, cy - r * 0.7, cx + r * 0.95, cy - r * 0.95, ep)
        Trait(t, cx, cy, cx + r * 0.42, cy - r * 0.48, ep)
        Disque(t, cx, cy, ep * 0.75, 10)
        return t
    end,
}

local function Mise()
    L.sw, L.sh = ScrW(), ScrH()
    L.fontC = Sunset:CreateFont("Bold", 40)
    L.fontLueur = "SunsetAmelio:Lueur"
    surface.CreateFont(L.fontLueur, { font = "Montserrat Bold", size = Sunset:RX(40), weight = Sunset:RY(600),
        blursize = math.max(2, math.Round(Sunset:RX(7))) })
    L.fontR = Sunset:CreateFont("Bold", 18)
    L.fond = ColorAlpha(Sunset:GetColor("black_bg1") or Color(15, 15, 20), 240)

    -- même géométrie que la boîte des munitions (opti_sunset_hud, cl_munitions.lua)
    surface.SetFont(Sunset:CreateFont("Bold", 46))
    local _, hGros = surface.GetTextSize("0")
    L.margeX, L.margeY = Sunset:RX(20), Sunset:RY(20)
    L.ecart = Sunset:RY(8)
    L.yMunitions = L.sh - L.margeY - (hGros + Sunset:RY(6) * 2)
    L.droite = L.sw - L.margeX

    -- compteur d'éliminations : tuiles aussi hautes que la boîte des munitions
    L.ecartX = Sunset:RX(8)
    L.tEcart = Sunset:RX(5)
    L.tOmbre = math.max(2, math.Round(Sunset:RY(3)))
    L.tFente = math.max(2, math.Round(Sunset:RY(2)))

    -- rerolls : une boîte de 4 cases de même largeur (rien ne bouge quand une valeur change)
    surface.SetFont(L.fontR)
    local wTxt, hTxt = 0, 0
    for _, s in ipairs({ "+30%", "-25%", "+40", "0%" }) do
        local w, h = surface.GetTextSize(s)
        wTxt, hTxt = math.max(wTxt, w), math.max(hTxt, h)
    end
    L.rPad = Sunset:RX(8)
    L.rIco = math.Round(hTxt * 0.86)
    L.rGap = Sunset:RX(5)
    L.rCase = L.rPad * 2 + L.rIco + L.rGap + wTxt
    L.rW = L.rCase * #ORDRE
    L.rH = math.max(hTxt, L.rIco) + Sunset:RY(7) * 2
    L.rX = L.droite - L.rW
    L.rY = L.sh - L.margeY - L.rH
    L.decalage = L.rH + L.ecart -- la boîte des munitions monte d'autant au-dessus des rerolls
    L.rTrait = math.max(2, math.Round(Sunset:RY(2)))
    L.rIcones, L.rOmbres = {}, {}
    local o1, o2 = math.max(1, math.Round(Sunset:RX(1))), math.max(1, math.Round(Sunset:RX(2)))
    for i, typ in ipairs(ORDRE) do
        L.rIcones[i] = ICONES[typ](L.rX + (i - 1) * L.rCase + L.rPad, L.rY + (L.rH - L.rIco) / 2, L.rIco)
        L.rOmbres[i] = ICONES[typ](L.rX + (i - 1) * L.rCase + L.rPad + o1, L.rY + (L.rH - L.rIco) / 2 + o2, L.rIco)
    end

    L.rCache = nil
end

-- Textes et couleurs des 4 cases, refaits seulement quand l'arme ou une valeur change
local function Rerolls(classe, a)
    local c = L.rCache
    if c and c.classe == classe then
        local pareil = true
        for i, typ in ipairs(ORDRE) do
            if c.v[i] ~= (a and a[typ]) then pareil = false break end
        end
        if pareil then return c end
    end

    c = { classe = classe, v = {}, cases = {} }
    for i, typ in ipairs(ORDRE) do
        local brut = a and a[typ]
        c.v[i] = brut
        local v, k = tonumber(brut), {}
        if v and v > 0 then
            v = math.floor(v)
            if typ == "chargeur" then v = math.min(v, C.ChargeurMax or 40) end
            k.rar = A.RareteDe(typ, v)
            k.col = A.Rarete(k.rar).couleur
            k.teinte = ColorAlpha(k.col, 24)
            k.txt = (typ == "chargeur" and "+" .. v) or ((typ == "recharge" and "-" or "+") .. v .. "%")
        else
            k.txt = typ == "chargeur" and "+0" or "0%"
        end
        c.cases[i] = k
    end
    L.rCache = c
    return c
end

-- Les 4 rerolls sans fond : icône (avec son ombre) et valeur de la couleur de la rareté, grisés à zéro
local function DessinerRerollsEpure(c)
    local E = Sunset.Epure
    local y, h, n = L.rY, L.rH, #ORDRE
    local pouls = 0.6 + 0.4 * math.abs(math.sin(CurTime() * 3))

    for i = 1, n do
        local k, x = c.cases[i], L.rX + (i - 1) * L.rCase
        if k.col then
            -- trait de la rareté ; il pulse à partir de Légendaire
            surface.SetDrawColor(0, 0, 0, 150)
            surface.DrawRect(x + L.rPad, y + h - L.rTrait, L.rCase - L.rPad * 2, L.rTrait)
            surface.SetDrawColor(k.col.r, k.col.g, k.col.b, k.rar >= (C.AnnonceRareteMin or 5) and 255 * pouls or 255)
            surface.DrawRect(x + L.rPad, y + h - L.rTrait, L.rCase - L.rPad * 2, L.rTrait)
        end

        draw.NoTexture()
        surface.SetDrawColor(colOmbreIcone)
        for _, p in ipairs(L.rOmbres[i]) do surface.DrawPoly(p) end
        if k.col then surface.SetDrawColor(k.col) else surface.SetDrawColor(204, 209, 232, 150) end
        for _, p in ipairs(L.rIcones[i]) do surface.DrawPoly(p) end
        E.Texte(k.txt, L.fontR, x + L.rPad + L.rIco + L.rGap, y + h / 2, k.col or E.cGris, nil, nil, k.col and 1 or 0.6)
    end
end

local function DessinerRerolls(c)
    if SansBoite() then return DessinerRerollsEpure(c) end
    local y, h, n = L.rY, L.rH, #ORDRE
    draw.RoundedBox(6, L.rX, y, L.rW, h, L.fond)
    local pouls = 0.6 + 0.4 * math.abs(math.sin(CurTime() * 3))

    for i = 1, n do
        local k, x = c.cases[i], L.rX + (i - 1) * L.rCase
        if k.col then
            draw.RoundedBoxEx(6, x, y, L.rCase, h, k.teinte, i == 1, i == n, i == 1, i == n)
            -- trait de la rareté ; il pulse à partir de Légendaire
            surface.SetDrawColor(k.col.r, k.col.g, k.col.b, k.rar >= (C.AnnonceRareteMin or 5) and 255 * pouls or 255)
            surface.DrawRect(x + L.rPad, y + h - L.rTrait, L.rCase - L.rPad * 2, L.rTrait)
        end
        if i > 1 then
            surface.SetDrawColor(colSepare)
            surface.DrawRect(x, y + L.rTrait * 3, 1, h - L.rTrait * 6)
        end

        draw.NoTexture()
        surface.SetDrawColor(k.col or colEteint)
        for _, p in ipairs(L.rIcones[i]) do surface.DrawPoly(p) end
        draw.SimpleText(k.txt, L.fontR, x + L.rPad + L.rIco + L.rGap, y + h / 2, k.col or colTexteEteint, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
end

-- Combien remonter la boîte des munitions (lu par opti_sunset_hud, cl_munitions.lua, à chaque image)
function A.HUDDecalage(wep)
    if not Sunset or not Sunset.CreateFont or not A.Moi.charge then return 0 end
    if not IsValid(wep) or not A.ArmeEligible(wep:GetClass()) then return 0 end
    if L.sw ~= ScrW() or L.sh ~= ScrH() then Mise() end
    return L.decalage or 0
end

-- Compteur d'éliminations, à gauche de la boîte des munitions (appelé par cl_munitions.lua après l'avoir dessinée).
-- Tuiles de droite à gauche : i = 1 pour les unités. Un chiffre qui change défile vers le haut.
local K = { t = {}, anciens = {}, chiffres = {} }

local function Chiffre(c, x, y, allume, fort, epure)
    if epure then
        -- sans tuile : chiffre doré avec contour, zéros de tête grisés
        Sunset.Epure.Texte(c, L.fontC, x, y, allume and OR or Sunset.Epure.cGris, TEXT_ALIGN_CENTER, nil, allume and 1 or 0.45)
    elseif allume then
        draw.SimpleText(c, L.fontLueur, x, y, colLueur, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        if fort then draw.SimpleText(c, L.fontLueur, x, y, colLueur, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
        draw.SimpleText(c, L.fontC, x, y, OR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    else
        draw.SimpleText(c, L.fontC, x, y, colChiffreEteint, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

function A.HUDCompteur(wep, xBoite, yBoite, hBoite)
    if not Sunset or not Sunset.CreateFont or not IsValid(wep) then return end
    local classe = wep:GetClass()
    local a = A.Moi.armes[classe]
    local n = a and tonumber(a.compteur)
    if not n then return end

    if L.sw ~= ScrW() or L.sh ~= ScrH() then Mise() end

    local s = tostring(math.max(0, math.floor(n)))
    if K.s ~= s or K.classe ~= classe then
        local roule = K.classe == classe and K.s ~= nil -- pas d'animation en changeant d'arme
        local avant, maintenant = K.s, CurTime()
        K.nb = math.max(CHIFFRES_MIN, #s)
        for i = 1, K.nb do
            local c = i <= #s and string.sub(s, -i, -i) or "0"
            local o = (avant and i <= #avant) and string.sub(avant, -i, -i) or "0"
            if roule and o ~= c then
                K.t[i], K.anciens[i], K.ancienAllume = maintenant, o, avant and #avant or 1
            elseif not roule then
                K.t[i] = nil
            end
            K.chiffres[i] = c
        end
        K.s, K.classe, K.allumes = s, classe, #s
    end

    local h = hBoite
    local w = math.Round(h * 0.64)
    local x0 = xBoite - L.ecartX - (K.nb * w + (K.nb - 1) * L.tEcart)
    local maintenant = CurTime()
    local flash = math.Clamp(1 - (maintenant - (A.DernierKill or 0)) / 1.2, 0, 1)
    local cy = yBoite + h / 2
    local epure = SansBoite()

    for i = K.nb, 1, -1 do
        local x = x0 + (K.nb - i) * (w + L.tEcart)
        local cx = x + w / 2
        local allume = i <= K.allumes

        if not epure then
            draw.RoundedBox(8, x, yBoite + L.tOmbre, w, h, colOmbre)
            draw.RoundedBox(8, x, yBoite, w, h, colTuile)
            draw.RoundedBoxEx(8, x, yBoite, w, h / 2, colTuileHaut, true, true, false, false)
            if allume and flash > 0 then draw.RoundedBox(8, x, yBoite, w, h, ColorAlpha(OR, 45 * flash)) end
        end

        render.SetScissorRect(x, yBoite, x + w, yBoite + h, true)
        local p = K.t[i] and (maintenant - K.t[i]) / DUREE_ROULE or 1
        if p < 1 then
            local dy = (1 - (1 - p) ^ 3) * h
            Chiffre(K.anciens[i], cx, cy - dy, i <= (K.ancienAllume or 1), false, epure)
            Chiffre(K.chiffres[i], cx, cy + h - dy, allume, true, epure)
        else
            K.t[i] = nil
            Chiffre(K.chiffres[i], cx, cy, allume, flash > 0, epure)
        end
        render.SetScissorRect(0, 0, 0, 0, false)

        -- la fente du milieu, comme un compteur à volets
        if not epure then
            surface.SetDrawColor(colFente)
            surface.DrawRect(x, cy - L.tFente / 2, w, L.tFente)
        end
    end
end

-- Les rerolls, tout en bas (le compteur est dessiné par A.HUDCompteur, appelé depuis cl_munitions.lua)
hook.Add("HUDPaint", "SunsetAmelio_Compteur", function()
    if not Sunset or not Sunset.CreateFont or not A.Moi.charge then return end

    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end
    if ply:InVehicle() and not ply:GetAllowWeaponsInVehicle() then return end

    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) then return end

    local classe = wep:GetClass()
    if not A.ArmeEligible(classe) then return end

    if L.sw ~= ScrW() or L.sh ~= ScrH() then Mise() end
    DessinerRerolls(Rerolls(classe, A.Moi.armes[classe]))
end)

--[[----------------------------------------------------------------------
    Week-end x2 (18/12/2026) : bandeau en haut au centre, sous la barre du HUD, dans le style Épuré (sans fond).
    « Commence dans » avant l'évènement, « Se termine dans » pendant, puis plus rien. Les dates viennent du serveur
    (C.Evenement, sv_config.lua), ramenées au temps de la partie : l'horloge du PC du joueur ne compte pas.
    Il prend sa place dans la pile du haut (Sunset.Epure.Pile) : les annonces et les appels se rangent dessous.
------------------------------------------------------------------------]]
local X = {}
local colX2 = Color(255, 213, 74)
local colX2Lueur = Color(255, 150, 20)
local colViolet = Color(206, 160, 255)
local colToucheFond, colToucheBord, colToucheTexte = Color(255, 154, 46), Color(255, 192, 122), Color(26, 16, 0)

-- Mesures : refaites quand la résolution, l'état (avant / pendant) ou la touche changent
local function MiseX2(pendant, mult, touche)
    local E = Sunset.Epure
    local U = E.U
    -- la police de la lueur seulement au changement de résolution : chaque CreateFont fait refaire tous les textes au jeu
    if X.sw ~= ScrW() or X.sh ~= ScrH() then
        X.fLueur = "SunsetAmelio:LueurX2"
        surface.CreateFont(X.fLueur, { font = "Montserrat Bold", size = Sunset:RX(62), weight = Sunset:RY(600),
            blursize = math.max(3, U(9)) })
    end
    X.sw, X.sh, X.pendant, X.mult, X.touche = ScrW(), ScrH(), pendant, mult, touche

    X.fGros = Sunset:CreateFont("Bold", 62)
    X.fTitre = Sunset:CreateFont("Bold", 20)
    X.fPetit = Sunset:CreateFont("Bold", 17)
    X.fChrono = Sunset:CreateFont("Bold", 23)
    X.fTouche = Sunset:CreateFont("Bold", 17)
    X.gros = "x" .. mult
    X.titre, X.titre2 = "CHANCES DE REROLL", "CE WEEK-END"
    X.sous = pendant and "Se termine dans" or "Commence dans"

    X.h = U(48)
    X.wGros = E.Largeur(X.gros, X.fGros)
    X.wSous = E.Largeur(X.sous, X.fPetit)
    surface.SetFont(X.fChrono)
    X.wChiffre = 0
    for c = 0, 9 do X.wChiffre = math.max(X.wChiffre, (surface.GetTextSize(tostring(c)))) end
    X.wTitre1 = E.Largeur(X.titre, X.fTitre) + U(8)
    X.wTitre = X.wTitre1 + E.Largeur(X.titre2, X.fTitre)
    X.hTouche = U(32)
    X.wTouche = math.max(X.hTouche, E.Largeur(touche, X.fTouche) + U(18))
    X.texte = nil
end

-- Temps restant : « 1 j 12:03:22 », « 12:03:22 » ; chaque chiffre dans une case de même largeur (rien ne tremble)
local function TexteChrono(n)
    n = math.max(0, math.ceil(n))
    local j = math.floor(n / 86400)
    local s = string.format("%02d:%02d:%02d", math.floor(n / 3600) % 24, math.floor(n / 60) % 60, n % 60)
    return j > 0 and (j .. " j " .. s) or s
end

local function MesurerChrono(s)
    surface.SetFont(X.fChrono)
    X.texte, X.cases = s, {}
    local x = 0
    for i = 1, #s do
        local c = string.sub(s, i, i)
        local w = surface.GetTextSize(c)
        local chiffre = string.find(c, "%d") ~= nil
        local case = chiffre and X.wChiffre or w
        X.cases[i] = { c = c, x = x + (case - w) / 2 }
        x = x + case
    end
    X.wChrono = x
end

local function ToucheBoutique()
    local k = (ashop and ashop.Config and ashop.Config.OpenKey) or (SBuy and SBuy.Config and SBuy.Config.KeyOpenMenu)
    local s = isnumber(k) and input.GetKeyName(k)
    return isstring(s) and s ~= "" and string.upper(s) or "F1"
end

-- Sous le bandeau : le reroll offert aux joueurs vérifiés sur le Discord (C.Offert, sv_config.lua). Le serveur dit où en
-- est le joueur : 1 jamais vérifié, 2 parti du Discord, 3 vérifié et l'offre pas encore ouverte, 4 reçu.
local O = {}
local colDiscord = Color(88, 101, 242) -- la pastille « !discord », couleur du Discord

local function LigneOffert(ply, pendant)
    local etat = ply:GetNW2Int("SunsetAmelio.Offert", 0)
    if etat == 1 then return "1 REROLL OFFERT", "si tu vérifies ton Discord, tape", "!discord" end
    if etat == 2 then return "1 REROLL OFFERT", "si tu reviens sur le Discord, tape", "!discord" end
    if etat == 3 and not pendant then return "1 REROLL OFFERT", "pour toi au début du week-end x2", "" end
    local n = A.Moi.charge and tonumber(A.Moi.gratuits) or 0
    if etat == 4 and n > 0 then
        return n == 1 and "1 REROLL GRATUIT" or (n .. " REROLLS GRATUITS"), "à utiliser dans l'onglet Reroll", ""
    end
end

local function MiseOffert(gras, suite, commande)
    local E = Sunset.Epure
    O.sw, O.sh, O.gras, O.suite, O.commande = ScrW(), ScrH(), gras, suite, commande
    O.fGras, O.fSuite = Sunset:CreateFont("Bold", 17), Sunset:CreateFont("Bold", 16)
    O.ecart = E.U(7)
    O.wGras = E.Largeur(gras, O.fGras)
    O.wSuite = E.Largeur(suite, O.fSuite)
    O.hCommande = E.U(22)
    O.wCommande = commande ~= "" and E.Largeur(commande, O.fSuite) + E.U(16) or 0
    O.w = O.wGras + O.ecart + O.wSuite + (commande ~= "" and O.ecart + O.wCommande or 0)
end

hook.Add("HUDPaint", "SunsetAmelio_WeekendX2", function()
    local mult = GetGlobalInt("SunsetAmelio.EvtMult", 0)
    if mult <= 1 then return end

    local t = CurTime()
    local debut, fin = GetGlobalInt("SunsetAmelio.EvtDebut", 0), GetGlobalInt("SunsetAmelio.EvtFin", 0)
    if t >= fin then return end

    local E = Sunset and Sunset.Epure
    if not E or not E.Pile or not Sunset.CreateFont then return end
    if SF5Menu and SF5Menu.GlobalVars and SF5Menu.GlobalVars.bShowLocalHUD == false then return end -- HUD coupé dans le F6
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end
    if SunsetPurge and SunsetPurge.Phase and SunsetPurge:Phase() ~= SunsetPurge.PHASE_RIEN then return end -- la purge prend le haut de l'écran

    local U = E.U
    local pendant = t >= debut
    if X.sw ~= ScrW() or X.sh ~= ScrH() or X.pendant ~= pendant or X.mult ~= mult then
        MiseX2(pendant, mult, ToucheBoutique())
    end
    local s = TexteChrono((pendant and fin or debut) - t)
    if X.texte ~= s then MesurerChrono(s) end

    local wLigne2 = X.wSous + U(8) + X.wChrono
    local wTexte = math.max(X.wTitre, wLigne2)
    local wTrait = math.max(3, U(3))
    local w = X.wGros + U(14) + wTrait + U(12) + wTexte + U(18) + X.wTouche
    local h = X.h
    local gras, suite, commande = LigneOffert(ply, pendant)
    local hOffert = gras and U(30) or 0
    local x = math.Round((ScrW() - w) / 2)
    local y = math.Round(E.Pile("hc", "reroll_x2", 0, h + hOffert))
    local cy = y + h / 2

    if gras then
        if O.sw ~= ScrW() or O.sh ~= ScrH() or O.gras ~= gras or O.suite ~= suite then MiseOffert(gras, suite, commande) end
        local xo, yo = math.Round((ScrW() - O.w) / 2), y + h + hOffert * 0.6
        E.Texte(gras, O.fGras, xo, yo, colX2)
        xo = xo + O.wGras + O.ecart
        E.Texte(suite, O.fSuite, xo, yo, E.cTexte)
        if commande ~= "" then
            xo = xo + O.wSuite + O.ecart
            draw.RoundedBox(math.max(3, U(6)), xo, math.Round(yo - O.hCommande / 2), O.wCommande, O.hCommande, colDiscord)
            draw.SimpleText(commande, O.fSuite, xo + O.wCommande / 2, yo - 1, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    -- « x2 » doré, avec une lueur qui respire (plus forte pendant l'évènement)
    local pouls = 0.5 + 0.5 * math.sin(RealTime() * (pendant and 3.2 or 1.8))
    colX2Lueur.a = (pendant and 150 or 70) + (pendant and 105 or 60) * pouls
    draw.SimpleText(X.gros, X.fLueur, x + X.wGros / 2, cy, colX2Lueur, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    E.Texte(X.gros, X.fGros, x, cy, colX2)
    x = x + X.wGros + U(14)

    E.Trait(x, y + U(3), h - U(6), colViolet)
    x = x + wTrait + U(12)

    -- titre, puis le décompte
    local y1, y2 = y + h * 0.27, y + h * 0.75
    E.Texte(X.titre, X.fTitre, x, y1, E.cTexte)
    E.Texte(X.titre2, X.fTitre, x + X.wTitre1, y1, colViolet)
    E.Texte(X.sous, X.fPetit, x, y2, E.cGris)
    local xc = x + X.wSous + U(8)
    for _, c in ipairs(X.cases) do
        if c.c ~= " " then E.Texte(c.c, X.fChrono, xc + c.x, y2, colX2) end
    end
    x = x + wTexte + U(18)

    -- la touche de la boutique, orange comme dans le rappel des touches
    local yT, r = math.Round(cy - X.hTouche / 2), math.max(3, U(6))
    draw.RoundedBox(r, x, yT + math.max(1, U(3)), X.wTouche, X.hTouche, colOmbre)
    draw.RoundedBox(r, x, yT, X.wTouche, X.hTouche, colToucheBord)
    draw.RoundedBox(math.max(2, r - 1), x + 1, yT + 1, X.wTouche - 2, X.hTouche - math.max(3, U(3)), colToucheFond)
    draw.SimpleText(X.touche, X.fTouche, x + X.wTouche / 2, cy - 1, colToucheTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

