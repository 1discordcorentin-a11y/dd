-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_5f0a3972a7ad.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/sunseteasy_ameliorations/lua/","sunseteasy_ameliorations/cl_ameliorations.lua",[=[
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
]=])
A("addons/sunseteasy_ameliorations/lua/","sunseteasy_ameliorations/cl_caisses.lua",[=[
--[[
    Caisses mystère : le panneau de l'onglet « Caisse mystère » du menu F1.

    Un seul panneau en Lua pur (pas de DHTML : il marche aussi en 32 bits), posé :
      - dans le menu F1 HTML (gms_ashop, wasied/cl_menu.lua) : le JS donne le rectangle de la zone
        centrale (SetTiles, champ « caisse ») et le panneau est posé par-dessus, comme les visuels d'articles ;
      - dans l'ancien menu Lua (gms_ashop, panels/cl_main.lua) : un onglet de plus, panneau en Dock(FILL).

    Le panneau n'envoie que des demandes (A.Envoyer) : le serveur paie, tire et répond.
    Les chances ne sont jamais affichées : on montre les raretés et ce que chacune donne.
]]--

local A = SunsetAmelio
local C = A.Config
local ACT = A.ACT

--[[----------------------------------------------------------------------
    Petits outils d'affichage (kit SunsetUI s'il est là)
------------------------------------------------------------------------]]
local FALLBACK = {
    Bg1 = Color(15, 19, 38), CardO = Color(24, 27, 50), Card2O = Color(33, 36, 57), HoverO = Color(34, 37, 58),
    StrokeO = Color(35, 38, 59), Stroke2O = Color(54, 57, 76), Txt = Color(238, 240, 255), Muted = Color(154, 160, 195),
    Muted2 = Color(110, 116, 148), Acc1 = Color(255, 177, 85), Acc2 = Color(255, 122, 72), Green = Color(46, 230, 168),
    Red = Color(255, 93, 108), Gold = Color(255, 194, 75),
}

local function P() return (SunsetUI and SunsetUI.Col) or FALLBACK end

local function R(n)
    if SunsetUI and SunsetUI.R then return SunsetUI.R(n) end
    return math.Round(n * math.min(ScrH() / 52, ScrW() / 82))
end

local polices = {}
local function F(poids, taille)
    if SunsetUI and SunsetUI.Font then return SunsetUI.Font(poids, taille) end
    local k = poids .. taille
    if not polices[k] then
        polices[k] = "SunsetAmelio_" .. k
        surface.CreateFont(polices[k], { font = "Montserrat " .. poids, size = R(taille), weight = 600 })
    end
    return polices[k]
end

local function Son(k)
    if SunsetUI and SunsetUI.Sound then SunsetUI.Sound(k) return end
    surface.PlaySound(k == "hover" and "garrysmod/ui_hover.wav" or "garrysmod/ui_click.wav")
end

local function Txt(s, font, x, y, col, ax, ay)
    return draw.SimpleText(s, font, x, y, col, ax or TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_TOP)
end

local function Boite(r, x, y, w, h, col)
    draw.RoundedBox(r, x, y, w, h, col)
end

-- SUNSET PERF 22/12/2026 : textes déjà coupés (police, largeur, texte), vidés si la résolution change
local tCoupes, nCoupes = {}, 0
local function Garder(cle, v)
    if nCoupes >= 400 then tCoupes, nCoupes = {}, 0 end
    tCoupes[cle], nCoupes = v, nCoupes + 1
    return v
end
hook.Add("OnScreenSizeChanged", "SunsetAmelio_Coupes", function() tCoupes, nCoupes = {}, 0 end)

-- Texte sur plusieurs lignes (coupe aux espaces)
local function Lignes(s, font, wMax)
    surface.SetFont(font)
    local cle = "l|" .. font .. "|" .. wMax .. "|" .. s
    if tCoupes[cle] then return tCoupes[cle] end
    local out, ligne = {}, ""
    for mot in string.gmatch(s, "%S+") do
        local essai = (ligne == "") and mot or (ligne .. " " .. mot)
        if surface.GetTextSize(essai) > wMax and ligne ~= "" then
            out[#out + 1] = ligne
            ligne = mot
        else
            ligne = essai
        end
    end
    if ligne ~= "" then out[#out + 1] = ligne end
    return Garder(cle, out)
end

local function DessinerLignes(lignes, font, x, y, col, hLigne)
    for i, l in ipairs(lignes) do Txt(l, font, x, y + (i - 1) * hLigne, col) end
    return #lignes * hLigne
end

local function Prix(n) return string.Comma(n, " ") .. " Suncoins" end

-- Pastille de couleur (arc-en-ciel / disco / confettis : bandes de couleurs)
local function Pastille(def, x, y, w, h, alpha)
    alpha = alpha or 255
    if def.effet then
        local n = 6
        for i = 0, n - 1 do
            local base = (def.effet == "disco") and (CurTime() * 200) or 0
            local c = HSVToColor((base + i * 60) % 360, 0.85, 1)
            surface.SetDrawColor(c.r, c.g, c.b, alpha)
            surface.DrawRect(x + math.floor(w * i / n), y, math.ceil(w / n), h)
        end
        return
    end
    local c = def.couleur
    surface.SetDrawColor(c.r, c.g, c.b, alpha)
    surface.DrawRect(x, y, w, h)
end

--[[----------------------------------------------------------------------
    Bouton
------------------------------------------------------------------------]]
local function Bouton(parent, texte, fnClic, style)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.Texte = texte
    b.Style = style or "acc"
    b.Police = F("Bold", 0.85)
    b.OnCursorEntered = function(s) if not s.Desactive then Son("hover") end end
    b.DoClick = function(s)
        if s.Desactive then return end
        Son("click")
        fnClic(s)
    end
    b.Paint = function(s, w, h)
        local pal = P()
        local survol = s:IsHovered() and not s.Desactive
        local fond, coul
        if s.Desactive then
            fond, coul = pal.Card2O, pal.Muted2
        elseif s.Style == "acc" then
            fond, coul = survol and pal.Acc1 or pal.Acc2, color_white
        elseif s.Style == "ok" then
            fond, coul = survol and Color(80, 240, 190) or pal.Green, Color(10, 20, 20)
        else
            fond, coul = survol and pal.HoverO or pal.Card2O, pal.Txt
        end
        Boite(R(0.45), 0, 0, w, h, fond)
        Txt(s.Texte, s.Police, w / 2, h / 2, coul, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    return b
end

-- Bouton qui demande un 2e clic pour payer (évite les achats par erreur)
local function BoutonPayer(parent, texte, fnPayer)
    local b
    b = Bouton(parent, texte, function(s)
        if s.Confirmer and CurTime() < s.Confirmer then
            s.Confirmer = nil
            s.Texte = s.TexteBase
            fnPayer(s)
        else
            s.Confirmer = CurTime() + 3
            s.Texte = "Clique encore pour confirmer"
        end
    end, "acc")
    b.TexteBase = texte
    b.Think = function(s)
        if s.Confirmer and CurTime() > s.Confirmer then
            s.Confirmer = nil
            s.Texte = s.TexteBase
        end
    end
    function b:SetTexteBase(t)
        self.TexteBase = t
        if not self.Confirmer then self.Texte = t end
    end
    return b
end

--[[----------------------------------------------------------------------
    Style (couleurs de la boutique v2 : cartes sombres translucides, or, raretés)
------------------------------------------------------------------------]]
local V = {
    Carte = Color(0, 0, 0, 95), Carte2 = Color(0, 0, 0, 150), Survol = Color(255, 255, 255, 16),
    Trait = Color(255, 255, 255, 24), Trait2 = Color(255, 255, 255, 60),
    Or = Color(255, 201, 60), Texte = Color(255, 245, 232), Gris = Color(200, 204, 188), Gris2 = Color(150, 156, 142),
    BtnHaut = Color(255, 217, 95), BtnBas = Color(255, 165, 36), BtnOmbre = Color(181, 95, 0), BtnTexte = Color(59, 26, 0),
}
local matDegL = Material("vgui/gradient-l") -- opaque à gauche -> transparent à droite
local matDegU = Material("vgui/gradient-u") -- opaque en haut  -> transparent en bas
local matDegD = Material("vgui/gradient-d") -- opaque en bas   -> transparent en haut

local function Degrade(mat, x, y, w, h, c, a)
    surface.SetMaterial(mat)
    surface.SetDrawColor(c.r, c.g, c.b, a or 255)
    surface.DrawTexturedRect(x, y, w, h)
end

-- Contour arrondi (fond transparent possible)
local function Contour(r, x, y, w, h, col, ep)
    ep = ep or 1
    if SunsetUI and SunsetUI.BoxStroke then
        SunsetUI.BoxStroke(r, x, y, w, h, Color(0, 0, 0, 0), col, ep)
        return
    end
    surface.SetDrawColor(col)
    for i = 0, ep - 1 do surface.DrawOutlinedRect(x + i, y + i, w - i * 2, h - i * 2) end
end

-- Texte coupé avec « ... » s'il dépasse
local function Raccourcir(s, font, wMax)
    surface.SetFont(font)
    local cle = "r|" .. font .. "|" .. wMax .. "|" .. s
    if tCoupes[cle] then return tCoupes[cle] end
    if surface.GetTextSize(s) <= wMax then return Garder(cle, s) end
    while #s > 1 and surface.GetTextSize(s .. "...") > wMax do s = string.sub(s, 1, -2) end
    return Garder(cle, s .. "...")
end

-- Petite étiquette (rareté...) : fond sombre, point de couleur, texte coloré
local function Etiquette(texte, x, y, col, font)
    font = font or F("Bold", 0.6)
    surface.SetFont(font)
    local tw, th = surface.GetTextSize(texte)
    local h = th + R(0.3)
    local w = tw + h + R(0.4)
    Boite(math.floor(h / 2), x, y, w, h, Color(0, 0, 0, 170))
    Boite(math.floor(h / 4), x + h / 2 - h / 4, y + h / 2 - h / 4, h / 2, h / 2, col)
    Txt(texte, font, x + h, y + h / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    return w, h
end

local function Majuscules(s) return SunsetUI and SunsetUI.Upper and SunsetUI.Upper(s) or string.upper(s) end

--[[----------------------------------------------------------------------
    Image d'une arme : icône du modèle (comme l'onglet Armes du F1), carrée et centrée
------------------------------------------------------------------------]]
local function ModeleArme(classe)
    local sw = weapons.GetStored(classe)
    local m = sw and sw.WorldModel
    if isstring(m) and m ~= "" then return m end
    return "models/weapons/w_rif_ak47.mdl"
end

local function ImageArme(parent, classe)
    local p = vgui.Create("ModelImage", parent)
    p:SetMouseInputEnabled(false)
    p.Modele = ModeleArme(classe)
    -- Place l'image (carré centré dans x, y, w, h) ; le modèle est posé une fois la taille connue
    function p:Poser(x, y, w, h)
        local t = math.max(8, math.floor(math.min(w, h)))
        self:SetPos(math.floor(x + w / 2 - t / 2), math.floor(y + h / 2 - t / 2))
        if self.Taille ~= t then
            self:SetSize(t, t)
            self.Taille = t
            self:SetModel(self.Modele)
        end
    end
    return p
end

--[[----------------------------------------------------------------------
    Bouton principal (doré, comme les boutons de la boutique) : 2e clic pour payer
------------------------------------------------------------------------]]
local function BoutonCTA(parent, texte, fnPayer)
    local b = BoutonPayer(parent, texte, fnPayer)
    b.Police = F("Bold", 0.95)
    b.Paint = function(s, w, h)
        local r, o = R(0.55), R(0.22)
        if s.Desactive then
            Boite(r, 0, 0, w, h, Color(255, 255, 255, 18))
            Txt(s.Texte, s.Police, w / 2, h / 2, V.Gris2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            return
        end
        local hc = h - o
        Boite(r, 0, o, w, hc, V.BtnOmbre)
        Boite(r, 0, 0, w, hc, V.BtnBas)
        Degrade(matDegU, r, 0, w - r * 2, hc * 0.85, V.BtnHaut)
        surface.SetDrawColor(255, 255, 255, 90)
        surface.DrawRect(r, 1, w - r * 2, 1)
        if s:IsHovered() then Boite(r, 0, 0, w, hc, Color(255, 255, 255, 28)) end
        if s.Confirmer then
            local a = 40 + 40 * math.sin(CurTime() * 10)
            Boite(r, 0, 0, w, hc, Color(255, 255, 255, a))
        end
        Txt(s.Texte, s.Police, w / 2, hc / 2, V.BtnTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    return b
end

--[[----------------------------------------------------------------------
    Armes du joueur
------------------------------------------------------------------------]]
local function TrierParNom(l)
    table.sort(l, function(a, b) return string.lower(A.NomArme(a)) < string.lower(A.NomArme(b)) end)
    return l
end

-- Armes que le joueur possède : en main et permanentes (SBuy). avecAmeliorees : + celles qui ont déjà des améliorations
local function MesArmes(avecAmeliorees)
    local vu, l = {}, {}
    local function ajouter(c)
        if isstring(c) and not vu[c] and A.ArmeEligible(c) then vu[c] = true l[#l + 1] = c end
    end

    local ply = LocalPlayer()
    if IsValid(ply) then
        for _, w in ipairs(ply:GetWeapons()) do ajouter(w:GetClass()) end
    end
    for _, t in pairs((SBuy and SBuy.tWeaponsInventory) or {}) do
        if istable(t) then ajouter(t.class) elseif isstring(t) then ajouter(t) end
    end
    if avecAmeliorees then
        for c in pairs(A.Moi.armes) do ajouter(c) end
    end

    return TrierParNom(l), vu
end

-- Arme en main si elle est dans la liste, sinon la première
local function ArmeParDefaut(liste)
    local ply = LocalPlayer()
    local w = IsValid(ply) and ply:GetActiveWeapon()
    local enMain = IsValid(w) and w:GetClass()
    for _, c in ipairs(liste) do if c == enMain then return c end end
    return liste[1]
end

local function Contient(liste, c)
    for _, x in ipairs(liste) do if x == c then return true end end
    return false
end

local function AmeliosStats(classe)
    local a = A.Moi.armes[classe]
    if not a then return nil end
    for typ in pairs(A.TypesStats) do if a[typ] then return a end end
    return nil
end

-- Résumé des améliorations d'une arme : « Chargeur : 55 balles », « Canon : +7 % de dégâts »...
local function Resume(classe)
    local a = A.Moi.armes[classe]
    local t = {}
    for _, typ in ipairs(C.OrdreTypes) do
        if a and a[typ] then t[#t + 1] = { C.Types[typ].nom .. " : " .. A.TexteValeur(typ, a[typ], classe), A.Rarete(A.RareteDe(typ, a[typ])).couleur } end
    end
    return t
end

--[[----------------------------------------------------------------------
    Grille d'armes : une carte par arme (image, nom, étiquette)
      opts.liste       -> classes à montrer
      opts.choisie()   -> classe choisie        opts.choisir(classe)
      opts.badge(c)    -> texte, couleur (étiquette en haut de la carte)
      opts.vide        -> { titre, texte } quand la liste est vide
------------------------------------------------------------------------]]
local function GrilleArmes(parent, opts)
    local sc = vgui.Create("DScrollPanel", parent)
    local barre = sc:GetVBar()
    barre:SetWide(R(0.35))
    barre:SetHideButtons(true)
    barre.Paint = function() end
    barre.btnGrip.Paint = function(_, w, h) Boite(R(0.2), 0, 0, w, h, Color(255, 255, 255, 40)) end

    local grille = sc:Add("EditablePanel")
    grille:Dock(TOP)
    local cartes = {}

    for _, classe in ipairs(opts.liste) do
        local b = vgui.Create("DButton", grille)
        b:SetText("")
        b.Nom = A.NomArme(classe)
        b.Image = ImageArme(b, classe)
        b.OnCursorEntered = function() Son("hover") end
        b.DoClick = function() Son("click") opts.choisir(classe) end
        b.PerformLayout = function(s, w, h)
            s.Image:Poser(R(0.6), R(1.5), w - R(1.2), h - R(1.5) - R(1.9))
        end
        b.Paint = function(s, w, h)
            local choisie = opts.choisie() == classe
            local survol = s:IsHovered()
            local _, cb = nil, nil
            if opts.badge then _, cb = opts.badge(classe) end
            local accent = cb or V.Or
            local r = R(0.6)

            Boite(r, 0, 0, w, h, choisie and V.Carte2 or V.Carte)
            if survol and not choisie then Boite(r, 0, 0, w, h, V.Survol) end
            local aHalo = choisie and 80 or (cb and 34 or 0)
            if aHalo > 0 then Degrade(matDegD, r, h * 0.3, w - r * 2, h * 0.7 - r, accent, aHalo) end
            Contour(r, 0, 0, w, h, choisie and V.Or or (survol and V.Trait2 or V.Trait), choisie and 2 or 1)

            local font = F("Bold", 0.7)
            Txt(Raccourcir(s.Nom, font, w - R(1)), font, w / 2, h - R(0.95), choisie and V.Texte or V.Gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.PaintOver = function(s, w, h)
            if not opts.badge then return end
            local texte, cb = opts.badge(classe)
            if texte then Etiquette(texte, R(0.45), R(0.45), cb or V.Or) end
        end
        cartes[#cartes + 1] = b
    end

    grille.PerformLayout = function(g, w)
        local gap = R(0.6)
        local cols = math.max(2, math.floor((w + gap) / (R(6.8) + gap)))
        local cw = math.floor((w - gap * (cols - 1)) / cols)
        local ch = math.floor(cw * 0.86)
        for i, b in ipairs(cartes) do
            local c, l = (i - 1) % cols, math.floor((i - 1) / cols)
            b:SetPos(c * (cw + gap), l * (ch + gap))
            b:SetSize(cw, ch)
        end
        local n = math.ceil(#cartes / cols)
        local hT = n > 0 and (n * ch + (n - 1) * gap) or 0
        if g:GetTall() ~= hT then g:SetTall(hT) end
    end

    -- Liste vide : un message à la place des cartes
    if #opts.liste == 0 then
        local v = vgui.Create("DPanel", parent)
        v.Paint = function(_, w, h)
            local vide = opts.vide or {}
            Boite(R(0.6), 0, 0, w, h, V.Carte)
            Contour(R(0.6), 0, 0, w, h, V.Trait, 1)
            Txt(vide[1] or "Aucune arme", F("Bold", 1), w / 2, h / 2 - R(0.7), V.Texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            local l = Lignes(vide[2] or "", F("Medium", 0.72), w - R(3))
            for i, s in ipairs(l) do Txt(s, F("Medium", 0.72), w / 2, h / 2 + R(0.5) + (i - 1) * R(1), V.Gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP) end
        end
        sc:Remove()
        return v
    end

    return sc
end

local VIDE_ARMES = { "Tu n'as aucune arme à améliorer", "Prends une arme en main, ou achète une arme permanente dans la boutique : elle apparaîtra ici." }

-- Titre de colonne (« TES ARMES »...)
local function TitreColonne(parent, texte)
    local t = vgui.Create("DPanel", parent)
    t:Dock(TOP)
    t:SetTall(R(1.5))
    t.Paint = function(_, w, h) Txt(Majuscules(texte), F("Bold", 0.62), 0, h / 2, V.Gris2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
    return t
end

-- Lignes « ce que tu peux obtenir » : une barre par rareté, de Mythique à Commun
local function DessinerRaretes(x, y, w, hR, fnTexte, actuelle)
    local gap = math.max(2, math.floor(hR * 0.14))
    for i = #C.Raretes, 1, -1 do
        local rar = C.Raretes[i]
        local c = rar.couleur
        local h = hR - gap
        local r = R(0.35)
        Boite(r, x, y, w, h, Color(0, 0, 0, 105))
        Degrade(matDegL, x + r, y, w * 0.65, h, c, i == actuelle and 90 or 45)
        if i == #C.Raretes then
            -- Mythique : un reflet passe sur la barre
            local t = (CurTime() * 0.45) % 1.6
            local bx = x + (t - 0.3) * w
            Degrade(matDegL, bx, y, w * 0.18, h, color_white, 28)
        end
        Boite(R(0.12), x, y, R(0.28), h, c)
        if i == actuelle then Contour(r, x, y, w, h, c, 2) end
        local fr = F("Bold", 0.78)
        Txt(rar.nom, fr, x + R(0.85), y + h / 2, c, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local fx = x + w - R(0.8)
        if i == actuelle then
            surface.SetFont(fr)
            local nw = surface.GetTextSize(rar.nom)
            Txt("ACTUEL", F("Bold", 0.55), x + R(0.85) + nw + R(0.6), y + h / 2, c, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        if fnTexte then Txt(fnTexte(i), F("Bold", 0.78), fx, y + h / 2, V.Texte, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER) end
        y = y + hR
    end
    return y
end

--[[----------------------------------------------------------------------
    Le panneau
------------------------------------------------------------------------]]
local SECTIONS = {
    { id = "chargeur", type = "chargeur" },
    { id = "canon", type = "canon" },
    { id = "poignee", type = "poignee" },
    { id = "recharge", type = "recharge" },
    { id = "couleurs", nom = "Reroll Couleurs", desc = "Une couleur de traçante ou de flamme, pour toutes tes armes." },
    { id = "compteur", nom = "Compteur d'éliminations", desc = "Compte les joueurs éliminés avec une arme." },
    { id = "echange", nom = "Échange d'améliorations", desc = "Fais passer les améliorations d'une arme à une autre." },
    -- menu Lua (32 bits) seulement : la boutique v2 a son propre encadré (InfosMenu ne l'envoie pas)
    { id = "legendaire", nom = "Légendaire au choix", desc = "Tes points de reroll : choisis l'arme et l'amélioration qui passe Légendaire." },
}

local function PrixSection(id)
    if C.Types[id] then return C.Prix.caisseArme end
    if id == "couleurs" then return C.Prix.caisseCouleurs end
    if id == "compteur" then return C.Prix.compteur end
    if id == "echange" then return C.Prix.echange end
    return 0
end

local function NomSection(s) return s.nom or C.Types[s.type].caisse end

-- Points de reroll (Légendaire au choix)
local function SeuilPoints() return math.max(math.floor(tonumber(C.PointsLegendaire) or 100), 1) end
local function MesPoints() return math.max(math.floor(tonumber(A.Moi.points) or 0), 0) end

-- Prix affiché d'une section : des Suncoins, ou les points pour le Légendaire au choix
local function TextePrix(id)
    if id == "legendaire" then return MesPoints() .. " / " .. SeuilPoints() .. " points" end
    return Prix(PrixSection(id))
end
local function DescSection(s) return s.desc or C.Types[s.type].desc end

local PANEL = {}

function PANEL:Init()
    self.Section = self.Section or "chargeur"
    self.Arme = nil         -- arme choisie (caisses d'arme, compteur, échange : arme de départ)
    self.ArmeVers = nil     -- échange : arme d'arrivée

    -- Colonne des caisses
    self.Gauche = vgui.Create("DScrollPanel", self)
    self.Gauche:GetVBar():SetWide(0)
    for _, s in ipairs(SECTIONS) do self:CarteSection(s) end

    self.Detail = vgui.Create("EditablePanel", self)

    -- Animation d'ouverture, par-dessus tout le panneau
    self.Roue = vgui.Create("EditablePanel", self)
    self.Roue:SetVisible(false)
    self.Roue:SetZPos(100)
    self:PreparerRoue()

    hook.Add("SunsetAmelio_Etat", self, function(s)
        if s.Roue:IsVisible() then s.EtatEnAttente = true return end
        s:Construire()
    end)

    hook.Add("SunsetAmelio_Resultat", self, function(s, r)
        if not s:EstAffiche() then return end
        return s:Resultat(r)
    end)

    -- Armes permanentes (SBuy) : demandées si le menu ne les a pas encore, la grille se refait à leur arrivée
    hook.Add("SBuy_WeaponsInventoryUpdated", self, function(s)
        if s.Roue:IsVisible() then s.EtatEnAttente = true return end
        s:Construire()
    end)
    if SBuy and not SBuy.bWeaponsReceived and SunsetShop and IsValid(SunsetShop.vFrame) and util.NetworkStringToID("SBuy:StoreActions") ~= 0 then
        net.Start("SBuy:StoreActions")
            net.WriteUInt(2, 8)
            net.WriteUInt(0, 12)
        net.SendToServer()
    end

    if not A.Moi.charge then A.Envoyer(ACT.Etat) end
    self:Construire()
end

-- Visible à l'écran (lui et tous ses parents)
function PANEL:EstAffiche()
    local p = self
    while IsValid(p) do
        if not p:IsVisible() then return false end
        p = p:GetParent()
    end
    return true
end

-- Une seule caisse, sans la colonne de gauche (boutique v2 : les cartes sont dans la page HTML)
function PANEL:ChoisirSection(id, unique)
    local ok = false
    for _, x in ipairs(SECTIONS) do if x.id == id then ok = true end end
    if not ok then return end
    unique = unique and true or false
    if self.Section == id and self.Unique == unique then return end

    self.Section = id
    self.Unique = unique
    self.ArmeVers = nil
    if id == "echange" and self.Arme and not AmeliosStats(self.Arme) then self.Arme = nil end
    self.Gauche:SetVisible(not unique)
    self:InvalidateLayout(true)
    self:Construire()
end

function PANEL:PerformLayout(w, h)
    local g = math.Clamp(math.floor(w * 0.3), R(12), R(17))
    self.Gauche:SetPos(0, 0)
    self.Gauche:SetSize(g, h)
    if self.Unique then
        self.Detail:SetPos(0, 0)
        self.Detail:SetSize(w, h)
    else
        self.Detail:SetPos(g + R(1), 0)
        self.Detail:SetSize(w - g - R(1), h)
    end
    self.Roue:SetPos(0, 0)
    self.Roue:SetSize(w, h)
end

function PANEL:CarteSection(s)
    local b = self.Gauche:Add("DButton")
    b:Dock(TOP)
    b:DockMargin(0, 0, 0, R(0.45))
    b:SetTall(R(3.6))
    b:SetText("")
    b.DoClick = function()
        if self.Section == s.id then return end
        Son("click")
        self.Section = s.id
        self.ArmeVers = nil
        if s.id == "echange" and self.Arme and not AmeliosStats(self.Arme) then self.Arme = nil end
        self:Construire()
    end
    b.Paint = function(btn, w, h)
        local pal = P()
        local actif = self.Section == s.id
        Boite(R(0.55), 0, 0, w, h, actif and pal.Card2O or (btn:IsHovered() and pal.HoverO or pal.CardO))
        if actif then Boite(R(0.15), 0, R(0.6), R(0.25), h - R(1.2), pal.Acc1) end
        Txt(NomSection(s), F("Bold", 0.85), R(0.9), R(0.55), pal.Txt)
        Txt(TextePrix(s.id), F("SemiBold", 0.68), R(0.9), h - R(0.55), pal.Acc1, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    end
end

-- Couleur de chaque reroll (la même que le halo de sa carte dans la boutique v2)
local COULEUR_SECTION = {
    chargeur = Color(255, 138, 31), canon = Color(255, 59, 79), poignee = Color(53, 224, 138), recharge = Color(47, 211, 255),
    couleurs = Color(163, 91, 255), compteur = Color(255, 210, 63), echange = Color(91, 140, 255),
}

-- Reconstruit le détail de la section choisie
function PANEL:Construire()
    self.Detail:Clear()
    self.EtatEnAttente = nil

    local s
    for _, x in ipairs(SECTIONS) do if x.id == self.Section then s = x end end
    if not s then return end
    local cs = COULEUR_SECTION[s.id] or V.Or

    -- En-tête : titre, description, prix
    local tete = vgui.Create("DPanel", self.Detail)
    tete:Dock(TOP)
    tete:SetTall(R(3.7))
    tete:DockMargin(0, 0, 0, R(0.7))
    tete.Paint = function(_, w, h)
        Boite(R(0.15), 0, R(0.3), R(0.3), R(2.7), cs)
        Txt(NomSection(s), F("Bold", 1.5), R(0.9), R(0.05), V.Texte)
        Txt(DescSection(s), F("Medium", 0.8), R(0.9), R(2.25), V.Gris)

        local fp = F("Bold", 1)
        local prix = TextePrix(s.id)
        surface.SetFont(fp)
        local tw = surface.GetTextSize(prix)
        local pw, ph = tw + R(2.2), R(2.3)
        local px, py = w - pw, R(0.55)
        Boite(R(0.55), px, py, pw, ph, Color(0, 0, 0, 140))
        Contour(R(0.55), px, py, pw, ph, cs, 2)
        Txt(prix, fp, px + pw / 2, py + ph / 2, V.Or, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        if not A.Moi.charge then
            Txt("Chargement de tes améliorations...", F("SemiBold", 0.66), px - R(0.8), py + ph / 2, V.Gris2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end

    if C.Types[s.id] then
        self:ConstruireCaisseArme(s.id)
    elseif s.id == "couleurs" then
        self:ConstruireCouleurs()
    elseif s.id == "compteur" then
        self:ConstruireCompteur()
    elseif s.id == "echange" then
        self:ConstruireEchange()
    elseif s.id == "legendaire" then
        self:ConstruireLegendaire()
    end
end

-- Bouton de paiement en bas d'une colonne (+ une note dessous) ; désactivé pendant le chargement et l'animation
-- Texte d'un bouton de reroll : « Gratuit » tant qu'il reste des rerolls gratuits (le serveur les prend d'abord)
local function TexteReroll(debut, prix)
    local g = tonumber(A.Moi.gratuits) or 0
    if g > 0 then return debut .. "  -  Gratuit (" .. g .. " restant" .. (g > 1 and "s" or "") .. ")" end
    return debut .. "  -  " .. Prix(prix)
end

function PANEL:BoutonPaiement(parent, texte, note, fnPayer, fnActif, fnTexte)
    local pied = vgui.Create("DPanel", parent)
    pied:Dock(BOTTOM)
    pied:SetTall(note and R(4.1) or R(3))
    pied:DockMargin(0, R(0.6), 0, 0)
    pied.Paint = function(_, w, h)
        if note then Txt(note, F("Medium", 0.64), w / 2, h - R(0.05), V.Gris2, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM) end
    end

    local b = BoutonCTA(pied, texte, fnPayer)
    b:Dock(TOP)
    b:SetTall(R(2.9))
    b.Think2 = b.Think
    b.Think = function(btn)
        btn:Think2()
        if fnTexte then btn:SetTexteBase(fnTexte()) end
        btn.Desactive = not A.Moi.charge or self.Roue:IsVisible() or (fnActif and not fnActif())
    end
    return b
end

-- Fiche d'une arme (colonne de droite) : grande image avec halo, nom, puis le contenu propre au reroll
-- fnDessin(fiche, w, y) dessine la suite et rend le y atteint
function PANEL:FicheArme(parent, couleur, fnDessin)
    local fiche = vgui.Create("DPanel", parent)
    fiche.HautImage = R(7.2)
    fiche.Paint = function(f, w, h)
        Boite(R(0.7), 0, 0, w, h, V.Carte)
        Contour(R(0.7), 0, 0, w, h, V.Trait, 1)
        Degrade(matDegU, R(0.7), 0, w - R(1.4), f.HautImage + R(1.5), couleur, 55)
        if not self.Arme then
            Txt("Choisis une arme", F("Bold", 1), w / 2, f.HautImage / 2 + R(0.6), V.Gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            return
        end
        local font = F("Bold", 1.2)
        Txt(Raccourcir(A.NomArme(self.Arme), font, w - R(2)), font, w / 2, f.HautImage + R(0.75), V.Texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        if fnDessin then fnDessin(f, w, f.HautImage + R(2.6)) end
    end

    function fiche:MettreArme(classe)
        if self.ClasseImage == classe then return end
        self.ClasseImage = classe
        if IsValid(self.Image) then self.Image:Remove() end
        self.Image = classe and ImageArme(self, classe) or nil
        self:InvalidateLayout()
    end

    -- La zone basse (bouton) est dockée en BOTTOM : on garde la mise en page du Dock
    fiche.PerformLayout = function(f, w, h)
        if IsValid(f.Image) then f.Image:Poser(R(1), R(0.5), w - R(2), f.HautImage - R(0.5)) end
    end
    fiche:DockPadding(R(1), 0, R(1), R(1))
    return fiche
end

-- Deux colonnes : grille à gauche (part de la largeur), fiche à droite
local function DeuxColonnes(corps, gauche, droite, part)
    corps.PerformLayout = function(_, w, h)
        local wl = math.floor(w * (part or 0.58))
        gauche:SetPos(0, 0)
        gauche:SetSize(wl, h)
        droite:SetPos(wl + R(0.9), 0)
        droite:SetSize(w - wl - R(0.9), h)
    end
end

--[[------------------------------ Rerolls d'arme ------------------------------]]
function PANEL:ConstruireCaisseArme(typ)
    local def = C.Types[typ]
    local cs = COULEUR_SECTION[typ] or V.Or
    local liste = MesArmes(false)
    if not Contient(liste, self.Arme) then self.Arme = ArmeParDefaut(liste) end

    local corps = vgui.Create("EditablePanel", self.Detail)

    local gauche = vgui.Create("EditablePanel", corps)
    TitreColonne(gauche, "Tes armes")
    local fiche

    local grille = GrilleArmes(gauche, {
        liste = liste,
        vide = VIDE_ARMES,
        choisie = function() return self.Arme end,
        choisir = function(c) self.Arme = c if IsValid(fiche) then fiche:MettreArme(c) end end,
        badge = function(classe)
            local a = A.Moi.armes[classe]
            local v = a and a[typ]
            if not v then return nil end
            local r = A.RareteDe(typ, v)
            return A.Rarete(r).nom, A.Rarete(r).couleur
        end,
    })
    grille:Dock(FILL)

    fiche = self:FicheArme(corps, cs, function(f, w, y)
        local classe = self.Arme
        local a = A.Moi.armes[classe]
        local v = a and a[typ]
        local x0, wi = R(1), w - R(2)

        -- Valeur actuelle
        if v then
            local r = A.RareteDe(typ, v)
            local rar = A.Rarete(r)
            Txt("Actuellement", F("SemiBold", 0.72), w / 2, y, V.Gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            Txt(A.TexteValeur(typ, v, classe), F("Bold", 1.15), w / 2, y + R(1.05), rar.couleur, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            y = y + R(2.8)
        else
            local base = typ == "chargeur" and ("Chargeur d'origine : " .. A.ChargeurOrigine(classe) .. " balles") or ("Pas encore d'amélioration " .. string.lower(def.nom))
            Txt(base, F("SemiBold", 0.8), w / 2, y + R(0.3), V.Gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            y = y + R(2)
        end

        Txt(Majuscules("Ce que tu peux obtenir"), F("Bold", 0.62), x0, y, V.Gris2)
        y = y + R(1.1)
        local dispo = f:GetTall() - y - R(5.5)
        local hR = math.Clamp(math.floor(dispo / #C.Raretes), R(1.3), R(1.9))
        DessinerRaretes(x0, y, wi, hR, function(i) return A.TextePalier(typ, i, classe) end, v and A.RareteDe(typ, v) or nil)
    end)
    fiche:MettreArme(self.Arme)

    self:BoutonPaiement(fiche, "Lancer le reroll  -  " .. Prix(C.Prix.caisseArme),
        "Le nouveau résultat remplace l'ancien, même s'il est moins bon.",
        function() self:Ouvrir(ACT.CaisseArme, typ, self.Arme) end,
        function() return self.Arme ~= nil end,
        function() return TexteReroll("Lancer le reroll", C.Prix.caisseArme) end)

    DeuxColonnes(corps, gauche, fiche, 0.58)
    corps:Dock(FILL)
end

--[[------------------------------ Reroll Couleurs ------------------------------]]
function PANEL:ConstruireCouleurs()
    local cs = COULEUR_SECTION.couleurs
    local corps = vgui.Create("EditablePanel", self.Detail)

    -- Ce que donne chaque rareté : les couleurs de chacune
    local raretes = vgui.Create("DPanel", corps)
    raretes.Paint = function(_, w, h)
        Boite(R(0.7), 0, 0, w, h, V.Carte)
        Contour(R(0.7), 0, 0, w, h, V.Trait, 1)
        local x0, wi, y = R(1), w - R(2), R(0.9)
        Txt(Majuscules("Ce que tu peux obtenir"), F("Bold", 0.62), x0, y, V.Gris2)
        y = y + R(1.2)

        local hR = math.floor((h - y - R(0.8)) / #C.Raretes)
        for i = #C.Raretes, 1, -1 do
            local rar = C.Raretes[i]
            local c = rar.couleur
            local hb = hR - R(0.3)
            Boite(R(0.4), x0, y, wi, hb, Color(0, 0, 0, 105))
            Degrade(matDegL, x0 + R(0.4), y, wi * 0.6, hb, c, 40)
            Boite(R(0.12), x0, y, R(0.28), hb, c)
            Txt(rar.nom, F("Bold", 0.78), x0 + R(0.85), y + R(0.3), c)

            -- les couleurs de cette rareté : pastille + nom
            local cx, cy = x0 + R(0.85), y + R(1.35)
            local fn = F("SemiBold", 0.64)
            surface.SetFont(fn)
            for _, d in ipairs(A.CouleursParRarete[i] or {}) do
                local nom = (d.type == "traceur" and "Traçante " or "Flamme ") .. string.lower(d.nom)
                local tw = surface.GetTextSize(nom)
                if cx + R(1) + tw > x0 + wi - R(0.4) then cx, cy = x0 + R(0.85), cy + R(1) end
                if cy + R(0.8) < y + hb then
                    Pastille(d, cx, cy + R(0.1), R(0.6), R(0.6))
                    Txt(nom, fn, cx + R(0.85), cy, V.Texte)
                end
                cx = cx + R(0.85) + tw + R(0.9)
            end
            y = y + hR
        end
    end

    -- Ta collection : clic sur une couleur débloquée pour la porter, puis le bouton de paiement
    local collection = vgui.Create("DPanel", corps)
    collection:DockPadding(R(1), R(3.4), R(1), R(1))
    collection.Paint = function(_, w, h)
        Boite(R(0.7), 0, 0, w, h, V.Carte)
        Contour(R(0.7), 0, 0, w, h, V.Trait, 1)
        Degrade(matDegU, R(0.7), 0, w - R(1.4), R(5), cs, 45)
        Txt("Ta collection", F("Bold", 1.1), R(1), R(0.8), V.Texte)
        Txt("Clique une couleur débloquée pour la porter sur toutes tes armes.", F("Medium", 0.66), R(1), R(2.25), V.Gris)
    end

    local function Rangee(typ, titre)
        local r = vgui.Create("DPanel", collection)
        r:Dock(TOP)
        r:DockMargin(0, R(0.3), 0, R(0.4))
        r.Paint = function(_, w, h)
            Txt(Majuscules(titre), F("Bold", 0.62), 0, 0, V.Gris2)
        end

        local cases = {}
        local function Case(d)
            local b = vgui.Create("DButton", r)
            b:SetText("")
            b.DoClick = function()
                local id = d and d.id or ""
                if d and not A.Moi.couleurs[d.id] then return end
                if (A.Moi.equipe[typ] or "") == id then return end
                Son("click")
                A.Envoyer(ACT.Porter, typ, id)
            end
            b.Paint = function(s, w, h)
                local possede = (not d) or A.Moi.couleurs[d.id]
                local portee = (A.Moi.equipe[typ] or "") == (d and d.id or "")
                local rr = R(0.45)
                Boite(rr, 0, 0, w, h, Color(0, 0, 0, 130))
                local m = R(0.22)
                if d then
                    Pastille(d, m, m, w - m * 2, h - m * 2, possede and 255 or 28)
                    if not possede then Txt("?", F("Bold", 0.85), w / 2, h / 2, V.Gris2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
                else
                    Txt("Aucune", F("Bold", 0.52), w / 2, h / 2, V.Gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
                if portee then
                    Contour(rr, 0, 0, w, h, V.Or, 3)
                elseif s:IsHovered() and possede then
                    Contour(rr, 0, 0, w, h, V.Trait2, 2)
                else
                    Contour(rr, 0, 0, w, h, V.Trait, 1)
                end
            end
            b:SetTooltip(d and (d.nom .. " (" .. A.Rarete(d.rarete).nom .. ")" .. (A.Moi.couleurs[d.id] and "" or " : pas encore débloquée")) or "Traçante / flamme d'origine")
            cases[#cases + 1] = b
        end

        Case(nil)
        for _, d in ipairs(C.Couleurs) do if d.type == typ then Case(d) end end

        r.PerformLayout = function(p, w, h)
            local t, gap = R(2.2), R(0.35)
            local x, y = 0, R(1.2)
            for _, b in ipairs(cases) do
                if x + t > w then x, y = 0, y + t + gap end
                b:SetPos(x, y)
                b:SetSize(t, t)
                x = x + t + gap
            end
            local hT = y + t
            if p:GetTall() ~= hT then p:SetTall(hT) end
        end
        return r
    end

    Rangee("traceur", "Traçantes")
    Rangee("flamme", "Flammes")

    self:BoutonPaiement(collection, "Lancer le reroll  -  " .. Prix(C.Prix.caisseCouleurs),
        ("Couleur déjà débloquée : %s te sont rendus."):format(Prix(math.floor(C.Prix.caisseCouleurs * (C.RemboursementDoublon or 0)))),
        function() self:Ouvrir(ACT.CaisseCouleurs) end, nil,
        function() return TexteReroll("Lancer le reroll", C.Prix.caisseCouleurs) end)

    DeuxColonnes(corps, raretes, collection, 0.5)
    corps:Dock(FILL)
end

--[[------------------------------ Compteur d'éliminations ------------------------------]]
function PANEL:ConstruireCompteur()
    local cs = COULEUR_SECTION.compteur
    local liste = MesArmes(false)
    if not Contient(liste, self.Arme) then self.Arme = ArmeParDefaut(liste) end

    local corps = vgui.Create("EditablePanel", self.Detail)
    local gauche = vgui.Create("EditablePanel", corps)
    TitreColonne(gauche, "Tes armes")
    local fiche

    local grille = GrilleArmes(gauche, {
        liste = liste,
        vide = VIDE_ARMES,
        choisie = function() return self.Arme end,
        choisir = function(c) self.Arme = c if IsValid(fiche) then fiche:MettreArme(c) end end,
        badge = function(classe)
            local a = A.Moi.armes[classe]
            if a and a.compteur then return string.Comma(a.compteur, " ") .. " kills", cs end
        end,
    })
    grille:Dock(FILL)

    fiche = self:FicheArme(corps, cs, function(f, w, y)
        local a = A.Moi.armes[self.Arme]
        if a and a.compteur then
            Txt(string.Comma(a.compteur, " "), F("Bold", 2.4), w / 2, y, cs, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            y = y + R(2.7)
            Txt(a.compteur > 1 and "éliminations avec cette arme" or "élimination avec cette arme", F("SemiBold", 0.8), w / 2, y, V.Gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            y = y + R(1.8)
        else
            Txt("Pas encore de compteur sur cette arme", F("SemiBold", 0.85), w / 2, y + R(0.3), V.Gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            y = y + R(2.1)
        end
        local font = F("Medium", 0.74)
        local l = Lignes("Le compteur s'installe à vie sur l'arme choisie. Il compte les joueurs que tu élimines avec elle "
            .. "et s'affiche au-dessus de tes munitions quand tu l'as en main.", font, w - R(3))
        for i, s in ipairs(l) do Txt(s, font, w / 2, y + (i - 1) * R(1.05), V.Gris2, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP) end
    end)
    fiche:MettreArme(self.Arme)

    self:BoutonPaiement(fiche, "Installer le compteur  -  " .. Prix(C.Prix.compteur), nil,
        function() self:Ouvrir(ACT.Compteur, self.Arme) end,
        function()
            local a = self.Arme and A.Moi.armes[self.Arme]
            return self.Arme ~= nil and not (a and a.compteur)
        end)

    DeuxColonnes(corps, gauche, fiche, 0.58)
    corps:Dock(FILL)
end

--[[------------------------------ Légendaire au choix (menu Lua) ------------------------------]]
function PANEL:ConstruireLegendaire()
    local cs = A.Rarete(A.LEGENDAIRE).couleur
    local liste = MesArmes(false)
    if not Contient(liste, self.Arme) then self.Arme = ArmeParDefaut(liste) end
    if not C.Types[self.TypeChoix or ""] then self.TypeChoix = C.OrdreTypes[1] end

    local function Rar(classe, typ)
        local a = classe and A.Moi.armes[classe]
        local v = a and a[typ]
        return v and A.RareteDe(typ, v) or 0, v
    end

    local corps = vgui.Create("EditablePanel", self.Detail)
    local gauche = vgui.Create("EditablePanel", corps)
    TitreColonne(gauche, "Tes armes")
    local fiche

    local grille = GrilleArmes(gauche, {
        liste = liste,
        vide = VIDE_ARMES,
        choisie = function() return self.Arme end,
        choisir = function(c) self.Arme = c if IsValid(fiche) then fiche:MettreArme(c) end end,
        badge = function(classe)
            local r = Rar(classe, self.TypeChoix)
            if r > 0 then return A.Rarete(r).nom, A.Rarete(r).couleur end
        end,
    })
    grille:Dock(FILL)

    fiche = self:FicheArme(corps, cs, function(f, w, y)
        local typ, classe = self.TypeChoix, self.Arme
        local r, v = Rar(classe, typ)
        local pts, seuil = MesPoints(), SeuilPoints()
        Txt(pts .. " / " .. seuil .. " points de reroll", F("Bold", 1), w / 2, y, pts >= seuil and cs or V.Gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        y = y + R(1.8)
        Txt(C.Types[typ].nom .. " actuel : " .. (v and (A.TexteValeur(typ, v, classe) .. " (" .. A.Rarete(r).nom .. ")") or "aucun"),
            F("SemiBold", 0.75), w / 2, y, V.Gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        y = y + R(1.3)
        Txt("Légendaire : " .. A.TextePalier(typ, A.LEGENDAIRE, classe), F("Bold", 0.95), w / 2, y, cs, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        y = y + R(1.9)
        local font = F("Medium", 0.7)
        local l = Lignes("Chaque reroll d'arme payé en Suncoins te donne 1 point. Avec " .. seuil .. " points, l'amélioration choisie "
            .. "passe Légendaire (valeur au hasard dans le palier Légendaire) et tout le serveur est prévenu.", font, w - R(3))
        for i, ligne in ipairs(l) do Txt(ligne, font, w / 2, y + (i - 1) * R(1), V.Gris2, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP) end
    end)
    fiche:MettreArme(self.Arme)

    self:BoutonPaiement(fiche, "Prendre mon Légendaire  -  " .. SeuilPoints() .. " points", nil,
        function() self:Ouvrir(ACT.Choix, self.TypeChoix, self.Arme) end,
        function() return self.Arme ~= nil and MesPoints() >= SeuilPoints() and Rar(self.Arme, self.TypeChoix) < A.LEGENDAIRE end,
        function()
            if MesPoints() < SeuilPoints() then return "Encore " .. (SeuilPoints() - MesPoints()) .. " points" end
            if self.Arme and Rar(self.Arme, self.TypeChoix) >= A.LEGENDAIRE then return "Déjà Légendaire ou mieux" end
            return "Prendre mon Légendaire  -  " .. SeuilPoints() .. " points"
        end)

    -- Choix de l'amélioration (au-dessus du bouton)
    local types = vgui.Create("DPanel", fiche)
    types:Dock(BOTTOM)
    types:SetTall(R(2.4))
    types:DockMargin(0, R(0.6), 0, 0)
    types.Paint = nil
    local boutons = {}
    for _, typ in ipairs(C.OrdreTypes) do
        local b = vgui.Create("DButton", types)
        b:SetText("")
        b.DoClick = function()
            Son("click")
            self.TypeChoix = typ -- les badges de la grille se redessinent seuls
        end
        b.Paint = function(btn, w, h)
            local on = self.TypeChoix == typ
            Boite(R(0.45), 0, 0, w, h, on and Color(255, 177, 85, 60) or (btn:IsHovered() and V.Survol or V.Carte2))
            if on then Contour(R(0.45), 0, 0, w, h, cs, 2) end
            local font = F("Bold", 0.72)
            Txt(Raccourcir(C.Types[typ].nom, font, w - R(0.6)), font, w / 2, h / 2, on and V.Texte or V.Gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        boutons[#boutons + 1] = b
    end
    types.PerformLayout = function(_, w, h)
        local n, e = #boutons, R(0.4)
        local bw = (w - e * (n - 1)) / n
        for i, b in ipairs(boutons) do
            b:SetPos(math.floor((i - 1) * (bw + e)), 0)
            b:SetSize(math.floor(bw), h)
        end
    end

    DeuxColonnes(corps, gauche, fiche, 0.58)
    corps:Dock(FILL)
end

--[[------------------------------ Échange ------------------------------]]
function PANEL:ConstruireEchange()
    local cs = COULEUR_SECTION.echange
    local sources = {}
    for _, c in ipairs(MesArmes(true)) do if AmeliosStats(c) then sources[#sources + 1] = c end end
    local cibles = MesArmes(false)
    if not Contient(sources, self.Arme) then self.Arme = sources[1] end
    if self.ArmeVers == self.Arme or not Contient(cibles, self.ArmeVers) then self.ArmeVers = nil end

    local corps = vgui.Create("EditablePanel", self.Detail)

    local function Badge(classe)
        local a = AmeliosStats(classe)
        if not a then return nil end
        local best = 1
        for typ in pairs(A.TypesStats) do if a[typ] then best = math.max(best, A.RareteDe(typ, a[typ])) end end
        return A.Rarete(best).nom, A.Rarete(best).couleur
    end

    local g = vgui.Create("EditablePanel", corps)
    TitreColonne(g, "1. Arme qui donne ses améliorations")
    local d = vgui.Create("EditablePanel", corps)
    TitreColonne(d, "2. Arme qui les reçoit")

    local l2
    local function RemplirCibles()
        if IsValid(l2) then l2:Remove() end
        local l = {}
        for _, c in ipairs(cibles) do if c ~= self.Arme then l[#l + 1] = c end end
        l2 = GrilleArmes(d, {
            liste = l,
            vide = { "Aucune autre arme", "Il te faut une deuxième arme pour y faire passer les améliorations." },
            choisie = function() return self.ArmeVers end,
            choisir = function(c) self.ArmeVers = c end,
            badge = Badge,
        })
        l2:Dock(FILL)
    end

    local l1 = GrilleArmes(g, {
        liste = sources,
        vide = { "Aucune arme améliorée", "Fais d'abord un reroll Chargeur, Canon, Poignée ou Rechargement sur une arme." },
        choisie = function() return self.Arme end,
        choisir = function(c)
            if self.Arme == c then return end
            self.Arme = c
            if self.ArmeVers == c then self.ArmeVers = nil end
            RemplirCibles()
        end,
        badge = Badge,
    })
    l1:Dock(FILL)
    RemplirCibles()

    -- Résumé : ce que chaque arme aura après l'échange, puis le bouton
    local resume = vgui.Create("DPanel", corps)
    resume:DockPadding(R(1), 0, R(1), R(1))
    resume.Paint = function(_, w, h)
        Boite(R(0.7), 0, 0, w, h, V.Carte)
        Contour(R(0.7), 0, 0, w, h, V.Trait, 1)
        Degrade(matDegU, R(0.7), 0, w - R(1.4), R(5), cs, 45)
        local x0, y = R(1), R(0.9)
        Txt("Après l'échange", F("Bold", 1.1), x0, y, V.Texte)
        y = y + R(2)
        if not self.Arme or not self.ArmeVers then
            local l = Lignes("Choisis l'arme qui donne, puis celle qui reçoit : leurs améliorations sont échangées. Le compteur d'éliminations reste sur son arme.", F("Medium", 0.74), w - R(2))
            for i, s in ipairs(l) do Txt(s, F("Medium", 0.74), x0, y + (i - 1) * R(1.05), V.Gris) end
            return
        end
        local function Bloc(classe, autre)
            Txt(Raccourcir(A.NomArme(classe), F("Bold", 0.85), w - R(2)), F("Bold", 0.85), x0, y, V.Texte)
            y = y + R(1.3)
            local t = Resume(autre)
            if #t == 0 then t = { { "aucune amélioration", V.Gris2 } } end
            for _, l in ipairs(t) do
                Boite(R(0.15), x0, y + R(0.3), R(0.4), R(0.4), l[2])
                Txt(l[1], F("SemiBold", 0.72), x0 + R(0.8), y, V.Gris)
                y = y + R(1)
            end
            y = y + R(0.8)
        end
        Bloc(self.ArmeVers, self.Arme)
        Bloc(self.Arme, self.ArmeVers)
    end

    self:BoutonPaiement(resume, "Échanger  -  " .. Prix(C.Prix.echange), nil,
        function() self:Ouvrir(ACT.Echange, self.Arme, self.ArmeVers) end,
        function() return self.Arme ~= nil and self.ArmeVers ~= nil and AmeliosStats(self.Arme) ~= nil end)

    corps.PerformLayout = function(_, w, h)
        local gap = R(0.9)
        local wr = math.floor(w * 0.3)
        local wl = math.floor((w - wr - gap * 2) / 2)
        g:SetPos(0, 0)
        g:SetSize(wl, h)
        d:SetPos(wl + gap, 0)
        d:SetSize(wl, h)
        resume:SetPos(wl * 2 + gap * 2, 0)
        resume:SetSize(w - wl * 2 - gap * 2, h)
    end

    corps:Dock(FILL)
end

--[[----------------------------------------------------------------------
    Ouverture : demande au serveur, puis animation à la réponse
------------------------------------------------------------------------]]
function PANEL:Ouvrir(action, a, b)
    if action == ACT.CaisseArme and not b then return end
    if (action == ACT.Compteur) and not a then return end
    if action == ACT.Echange and not (a and b) then return end
    if action == ACT.Choix and not (a and b) then return end

    self.Demande = { action = action, a = a, b = b, t = CurTime() }

    if action == ACT.CaisseArme or action == ACT.CaisseCouleurs then
        self:AfficherRoue("attente")
    end

    A.Envoyer(action, a, b)
end

function PANEL:Toast(texte, ok)
    self.ToastTexte, self.ToastOk, self.ToastFin = texte, ok, CurTime() + 4.5
end

function PANEL:Resultat(r)
    local dem = self.Demande
    self.Demande = nil

    if not r.ok then
        if self.Roue:IsVisible() and self.Roue.Etape == "attente" then self.Roue:SetVisible(false) end
        self:Toast(r.message ~= "" and r.message or "Impossible pour le moment.", false)
        if self.EtatEnAttente then self:Construire() end
        return true
    end

    if r.action == ACT.CaisseArme or r.action == ACT.CaisseCouleurs then
        self.DerniereDemande = dem
        self:LancerRoue(r)
        return true
    end

    if r.action == ACT.Choix and C.Types[r.typ] then
        surface.PlaySound("buttons/bell1.wav")
        self:Toast(C.Types[r.typ].nom .. " LÉGENDAIRE : " .. A.TexteValeur(r.typ, r.valeur, r.classe) .. " (" .. A.NomArme(r.classe) .. ")", true)
        return true
    end

    if r.message ~= "" then self:Toast(r.message, true) end
    return true
end

--[[----------------------------------------------------------------------
    La roue : une bande de cases qui défile puis s'arrête sur le résultat
------------------------------------------------------------------------]]
-- Proportions des cases de DÉCOR seulement (le résultat vient du serveur) ; pas de Mythique en décor
local DECOR = { 60, 26, 9, 4, 1, 0 }

local function RareteDecor()
    local total = 0
    for _, p in ipairs(DECOR) do total = total + p end
    local r, c = math.random() * total, 0
    for i, p in ipairs(DECOR) do
        c = c + p
        if r < c then return i end
    end
    return 1
end

local NB_CASES, CASE_GAGNANTE = 46, 39

local function CaseArme(typ, classe, rarete, valeur)
    if not valeur then
        local p = C.Types[typ].paliers[rarete]
        valeur = math.random(p[1], p[2])
    end
    local texte = A.TexteValeur(typ, valeur, classe)
    texte = string.gsub(texte, " de temps de recharge", " recharge")
    return { rarete = rarete, texte = texte }
end

local function CaseCouleur(rarete, def)
    if not def then
        local l = A.CouleursParRarete[rarete]
        if not l or #l == 0 then l = A.CouleursParRarete[1] end
        def = l[math.random(#l)]
    end
    return { rarete = rarete, def = def, texte = (def.type == "traceur" and "Traçante " or "Flamme ") .. string.lower(def.nom) }
end

function PANEL:PreparerRoue()
    local roue = self.Roue

    roue.Paint = function(s, w, h)
        local pal = P()
        Boite(R(0.6), 0, 0, w, h, Color(0, 0, 0, 235))

        local tc = R(6.2)            -- taille d'une case
        local ecart = R(0.35)
        local pas = tc + ecart
        local yBande = math.floor(h * 0.36 - tc / 2)
        local cx = w / 2

        if s.Etape == "attente" then
            local a = (CurTime() * 2) % 1
            Txt("Reroll en cours...", F("Bold", 1.1), cx, yBande + tc / 2, ColorAlpha(V.Texte, 150 + 100 * math.sin(a * math.pi * 2)), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            if CurTime() - (s.Debut or 0) > 12 then s:SetVisible(false) self:Toast("Pas de réponse du serveur, réessaie.", false) end
            return
        end

        -- position de la bande
        local t = math.Clamp((CurTime() - s.Debut) / s.Duree, 0, 1)
        local e = 1 - (1 - t) ^ 4
        local decalage = e * s.Cible

        -- tic quand une case passe sous le repère
        local idx = math.floor((decalage + pas / 2) / pas)
        if idx ~= s.DerniereCase and t < 1 then
            s.DerniereCase = idx
            surface.PlaySound("garrysmod/ui_hover.wav")
        end

        local x0 = cx - tc / 2 - decalage
        local sx, sy = s:LocalToScreen(0, 0) -- le rognage se donne en coordonnées d'écran
        render.SetScissorRect(sx + R(1), sy + yBande - R(1), sx + w - R(1), sy + yBande + tc + R(1), true)
        for i, c in ipairs(s.Cases) do
            local x = x0 + (i - 1) * pas
            if x + tc > 0 and x < w then
                local rar = A.Rarete(c.rarete)
                local gagnante = s.Etape == "fini" and i == CASE_GAGNANTE
                Boite(R(0.45), x, yBande, tc, tc, gagnante and Color(255, 255, 255, 34) or Color(255, 255, 255, 12))
                Boite(0, x, yBande + tc - R(0.45), tc, R(0.45), rar.couleur)
                if c.def then
                    Pastille(c.def, x + tc * 0.3, yBande + tc * 0.18, tc * 0.4, tc * 0.4)
                end
                if not c.lignes then c.lignes = Lignes(c.texte, F("Bold", 0.68), tc - R(0.6)) end
                local lignes = c.lignes
                local yT = c.def and (yBande + tc * 0.66) or (yBande + tc * 0.42 - #lignes * R(0.45))
                for j, l in ipairs(lignes) do
                    Txt(l, F("Bold", 0.68), x + tc / 2, yT + (j - 1) * R(0.9), V.Texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
                if gagnante then
                    surface.SetDrawColor(rar.couleur.r, rar.couleur.g, rar.couleur.b, 255)
                    for k = 0, 2 do surface.DrawOutlinedRect(x - k, yBande - k, tc + k * 2, tc + k * 2) end
                end
            end
        end
        render.SetScissorRect(0, 0, 0, 0, false)

        -- repère central
        Boite(0, cx - R(0.1), yBande - R(0.9), R(0.2), tc + R(1.8), V.Or)

        if t >= 1 and s.Etape == "roule" then
            s.Etape = "fini"
            s.Fin = CurTime()
            self:FinRoue()
        end

        if s.Etape == "fini" then
            local r = s.Resultat
            local rar = A.Rarete(r.rarete)
            local f = math.Clamp((CurTime() - s.Fin) / 0.35, 0, 1)
            local y = yBande + tc + R(2)
            Txt(SunsetUI and SunsetUI.Upper and SunsetUI.Upper(rar.nom) or string.upper(rar.nom), F("Bold", 2), cx, y, ColorAlpha(rar.couleur, 255 * f), TEXT_ALIGN_CENTER)
            y = y + R(2.6)
            Txt(s.Titre or "", F("Bold", 1.1), cx, y, ColorAlpha(V.Texte, 255 * f), TEXT_ALIGN_CENTER)
            y = y + R(1.6)
            if s.SousTitre then Txt(s.SousTitre, F("Medium", 0.8), cx, y, ColorAlpha(V.Gris, 255 * f), TEXT_ALIGN_CENTER) end
        end
    end

    roue.OnMousePressed = function() end -- bloque les clics vers le panneau dessous

    -- Boutons de fin : relancer / fermer
    roue.Relancer = Bouton(roue, "", function()
        local dem = self.DerniereDemande
        if not dem then return end
        self:Ouvrir(dem.action, dem.a, dem.b)
    end, "acc")
    roue.Fermer = Bouton(roue, "Fermer", function()
        roue:SetVisible(false)
        if self.EtatEnAttente then self:Construire() end
    end, "sec")

    roue.PerformLayout = function(s, w, h)
        local wb, hb = R(13), R(2.4)
        local y = math.floor(h - R(1.4) - hb)
        s.Relancer:SetSize(wb, hb)
        s.Fermer:SetSize(R(7), hb)
        local total = wb + R(0.8) + R(7)
        s.Relancer:SetPos(math.floor(w / 2 - total / 2), y)
        s.Fermer:SetPos(math.floor(w / 2 - total / 2) + wb + R(0.8), y)
    end
end

function PANEL:AfficherRoue(etape)
    local roue = self.Roue
    roue.Etape = etape
    roue.Debut = CurTime()
    roue.Relancer:SetVisible(false)
    roue.Fermer:SetVisible(false)
    roue:SetVisible(true)
    roue:MoveToFront()
end

function PANEL:LancerRoue(r)
    local roue = self.Roue
    local cases = {}
    local gagnante

    if r.action == ACT.CaisseArme then
        local typ, classe = r.typ, r.classe
        for i = 1, NB_CASES do cases[i] = CaseArme(typ, classe, RareteDecor()) end
        gagnante = CaseArme(typ, classe, r.rarete, r.valeur)
        roue.Titre = C.Types[typ].nom .. " : " .. A.TexteValeur(typ, r.valeur, classe)
        roue.SousTitre = "sur " .. A.NomArme(classe)
        roue.Prix = C.Prix.caisseArme
    else
        local def = A.CouleurParId[r.couleur]
        for i = 1, NB_CASES do cases[i] = CaseCouleur(RareteDecor()) end
        gagnante = CaseCouleur(r.rarete, def)
        roue.Titre = gagnante.texte
        if r.rendu and r.rendu > 0 then
            roue.SousTitre = "Déjà débloquée : " .. Prix(r.rendu) .. " te sont rendus."
        elseif def and (A.Moi.equipe[def.type] == def.id) then
            roue.SousTitre = "Débloquée et portée sur toutes tes armes !"
        else
            roue.SousTitre = "Débloquée ! Choisis-la dans ta collection pour la porter."
        end
        roue.Prix = C.Prix.caisseCouleurs
    end
    cases[CASE_GAGNANTE] = gagnante

    local tc, ecart = R(6.2), R(0.35)
    local pas = tc + ecart

    roue.Cases = cases
    roue.Resultat = r
    roue.Duree = math.max((C.DureeAnimation or 6) - 0.8, 2)
    roue.Cible = (CASE_GAGNANTE - 1) * pas + math.Rand(-0.38, 0.38) * tc
    roue.DerniereCase = nil
    self:AfficherRoue("roule")
end

function PANEL:FinRoue()
    local roue = self.Roue
    local r = roue.Resultat
    surface.PlaySound("garrysmod/content_downloaded.wav")
    if r.rarete >= (C.AnnonceRareteMin or 5) then surface.PlaySound("buttons/bell1.wav") end

    roue.Relancer.Texte = TexteReroll("Relancer", roue.Prix or 0)
    roue.Relancer:SetVisible(true)
    roue.Fermer:SetVisible(true)
end

function PANEL:Paint(w, h) end

function PANEL:PaintOver(w, h)
    if not self.ToastFin or CurTime() > self.ToastFin then return end
    local pal = P()
    local font = F("SemiBold", 0.8)
    surface.SetFont(font)
    local tw = surface.GetTextSize(self.ToastTexte)
    local bw, bh = tw + R(2), R(2.2)
    local x, y = w / 2 - bw / 2, h - bh - R(4.6)
    local a = math.Clamp((self.ToastFin - CurTime()) / 0.4, 0, 1) * 255
    Boite(R(0.5), x, y, bw, bh, ColorAlpha(self.ToastOk and Color(20, 70, 55) or Color(90, 25, 35), a))
    Txt(self.ToastTexte, font, w / 2, y + bh / 2, ColorAlpha(pal.Txt, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

vgui.Register("SunsetAmelio.Caisses", PANEL, "EditablePanel")

--[[----------------------------------------------------------------------
    Branchement dans les menus F1
------------------------------------------------------------------------]]
A.NomOnglet = "Reroll"

-- Boutique v2 (page HTML) : les cartes de la section « Améliorations d'armes » de la page Caisse mystère
local COULEURS_CARTES = {
    chargeur = "#ff8a1f", canon = "#ff3b4f", poignee = "#35e08a", recharge = "#2fd3ff",
    couleurs = "#a35bff", compteur = "#ffd23f", echange = "#5b8cff",
}
function A.InfosMenu()
    local l = {}
    for _, s in ipairs(SECTIONS) do
        if s.id ~= "legendaire" then -- la page v2 a son propre encadré pour le Légendaire au choix
            l[#l + 1] = {
                id = s.id,
                nom = NomSection(s),
                desc = DescSection(s),
                prix = PrixSection(s.id),
                c = COULEURS_CARTES[s.id] or "#ff8a1f",
                caisse = (C.Types[s.id] or s.id == "couleurs") and true or false,
                page = true, -- sa fiche est dans la page v2 (compteur et échange aussi)
            }
        end
    end
    return l
end

-- Ancien menu Lua (AShop_Main, 32 bits) : un onglet de plus
function A.CreerPanneau(parent)
    local p = vgui.Create("SunsetAmelio.Caisses", parent)
    return p
end

-- Menu HTML (SunsetShop) : le JS envoie le rectangle de la zone centrale quand l'onglet est ouvert
-- (zone = nil : autre onglet, on cache le panneau). Le panneau est gardé d'une ouverture à l'autre.
function A.ZoneMenuHTML(vFrame, zone, visible)
    if not IsValid(vFrame) then return end
    if IsValid(vFrame.vHTML) and vFrame.vHTML.bAmelioSale then A.PagePousser(vFrame.vHTML) end -- état changé menu fermé
    local p = vFrame.vSunsetCaisses

    if not istable(zone) then
        if IsValid(p) then p:SetVisible(false) end
        return
    end

    if not IsValid(p) then
        -- même parent que l'aperçu du personnage : le DHTML plein écran (mêmes coordonnées que le JS)
        p = vgui.Create("SunsetAmelio.Caisses", IsValid(vFrame.vHTML) and vFrame.vHTML or vFrame)
        vFrame.vSunsetCaisses = p
    end

    -- Boutique v2 : la page dit quelle caisse est ouverte (zone.s), le panneau n'en montre qu'une
    if isstring(zone.s) and p.ChoisirSection then p:ChoisirSection(zone.s, true) end

    local x, y = math.Round(tonumber(zone.x) or 0), math.Round(tonumber(zone.y) or 0)
    local w, h = math.Round(tonumber(zone.w) or 0), math.Round(tonumber(zone.h) or 0)
    p:SetPos(x, y)
    p:SetSize(w, h)
    p:SetVisible(visible ~= false and w > 10 and h > 10)
    p:MoveToFront()
end

-- Fenêtre HTML cachée (popup du menu, fermeture) : le panneau suit
function A.VisibiliteMenuHTML(vFrame, visible)
    if not IsValid(vFrame) then return end
    local p = vFrame.vSunsetCaisses
    if IsValid(p) and not visible then p:SetVisible(false) end
end

--[[----------------------------------------------------------------------
    Boutique v2 (page HTML, 64 bits) : les fiches des rerolls d'arme et des couleurs sont DANS la page.
    Le Lua lui donne l'état du joueur (AmelioEtat), reçoit ses demandes (gmod.AmelioAction) et lui
    renvoie la réponse du serveur (AmelioResultat) : la page ne fait que la mise en scène du tirage.
    Compteur et Échange aussi (pas de tirage : le serveur répond, la page affiche). En 32 bits : le panneau Lua, pour tout.
------------------------------------------------------------------------]]
local function Hex(c) return string.format("#%02x%02x%02x", c.r, c.g, c.b) end

-- Ce que la page affiche : raretés, ce que donne chaque rareté, armes du joueur avec leurs bonus, couleurs
local ADMIN_GRATUITS = "76561198004563033" -- le gérant (le serveur a sa propre copie, la seule qui compte)
local ADMIN_PAGE = { liste = 1, donner = 2, retirer = 3, tous = 4, hasard = 5 }

-- Derniers gros tirages, prêts à afficher : nom RP, avatar, rareté, ce qui est sorti, arme, heure (horloge du PC)
local function GainsPage()
    local l, dec = {}, tonumber(A.Gains and A.Gains.decalage) or 0
    for _, g in ipairs(A.Gains and A.Gains.l or {}) do
        local x, arme = "", ""
        if g.q == "couleur" then
            local def = A.CouleurParId[tostring(g.ty)]
            x = def and ((def.type == "traceur" and "Traçante " or "Flamme ") .. def.nom) or ""
        elseif C.Types[g.ty] then
            x = C.Types[g.ty].nom .. " " .. A.TexteValeur(g.ty, tonumber(g.v) or 0, g.c)
            arme = A.NomArme(tostring(g.c or ""))
        end
        if x ~= "" then
            l[#l + 1] = {
                n = tostring(g.n or ""), av = tostring(g.av or ""), r = math.Clamp(math.floor(tonumber(g.r) or 1), 1, #C.Raretes),
                x = x, a = arme, ch = g.q == "choix", t = (tonumber(g.t) or 0) + dec,
            }
        end
    end
    return l
end

function A.EtatPage()
    local nbRar = #C.Raretes

    local rar = {}
    for i, r in ipairs(C.Raretes) do rar[i] = { n = r.nom, c = Hex(r.couleur) } end

    local types = {}
    for _, typ in ipairs(C.OrdreTypes) do
        local p = {}
        for i = 1, nbRar do p[i] = A.TextePalier(typ, i) end
        types[typ] = { n = C.Types[typ].nom, p = p }
    end

    -- Armes possédées, puis celles qu'on n'a plus mais qui gardent des améliorations (h : échange seulement)
    local liste, possede = MesArmes(false)
    local toutes = {}
    for _, classe in ipairs(liste) do toutes[#toutes + 1] = classe end
    for _, classe in ipairs(MesArmes(true)) do
        if not possede[classe] and AmeliosStats(classe) then toutes[#toutes + 1] = classe end
    end

    local armes = {}
    for _, classe in ipairs(toutes) do
        local a = A.Moi.armes[classe] or {}
        local base = A.ChargeurOrigine(classe)
        -- k : compteur d'éliminations (absent = pas de compteur) ; b : chargeur d'origine
        local t = { c = classe, n = A.NomArme(classe), pc = {}, k = a.compteur, b = base > 0 and base or C.ChargeurReference }
        if not possede[classe] then t.h = true end
        for _, typ in ipairs(C.OrdreTypes) do
            -- un champ par type (pas de sous-table : vide, elle deviendrait un tableau en JSON)
            if a[typ] then t["a_" .. typ] = { v = a[typ], r = A.RareteDe(typ, a[typ]), t = A.TexteValeur(typ, a[typ], classe) } end
        end
        -- le chargeur dépend de celui d'origine de l'arme : ses paliers sont donnés arme par arme
        for i = 1, nbRar do t.pc[i] = A.TextePalier("chargeur", i, classe) end
        armes[#armes + 1] = t
    end

    local coul = {}
    for i, d in ipairs(C.Couleurs) do
        coul[i] = { id = d.id, t = d.type, n = d.nom, c = Hex(d.couleur), r = d.rarete, e = d.effet, o = A.Moi.couleurs[d.id] and true or false }
    end

    return {
        rar = rar, types = types, ordre = C.OrdreTypes, chMax = C.ChargeurMax or 40,
        armes = armes, main = ArmeParDefaut(liste) or "",
        coul = coul, trEq = A.Moi.equipe.traceur or "", flEq = A.Moi.equipe.flamme or "",
        annonce = C.AnnonceRareteMin or 5,
        rendu = math.floor((C.Prix.caisseCouleurs or 0) * (C.RemboursementDoublon or 0)),
        gratuits = math.max(math.floor(tonumber(A.Moi.gratuits) or 0), 0),
        -- Légendaire au choix : points du joueur, points demandés, numéro de la rareté Légendaire
        points = math.max(math.floor(tonumber(A.Moi.points) or 0), 0),
        seuil = math.max(math.floor(tonumber(C.PointsLegendaire) or 100), 1),
        leg = A.LEGENDAIRE or 5,
        gains = GainsPage(),
        -- bouton Options (dons de rerolls gratuits) : affichage seulement, le serveur revérifie chaque demande
        admin = IsValid(LocalPlayer()) and LocalPlayer():SteamID64() == ADMIN_GRATUITS or false,
        charge = A.Moi.charge and true or false,
        armesOk = (not SBuy) or (SBuy.bWeaponsReceived and true or false),
    }
end

-- Appelle une fonction de la page avec un JSON, par morceaux (RunJavascript a une taille limite)
local function PageJS(vHTML, fn, json)
    if not IsValid(vHTML) then return end
    vHTML:QueueJavascript("window.__amelbuf = '';")
    local i, n = 1, #json
    while i <= n do
        local j = math.min(i + 3999, n)
        -- jamais de coupure au milieu d'un caractère UTF-8 (octets de suite : 10xxxxxx)
        while j < n and j > i and bit.band(string.byte(json, j + 1), 0xC0) == 0x80 do j = j - 1 end
        local part = string.gsub(string.gsub(string.sub(json, i, j), "\\", "\\\\"), "'", "\\'")
        vHTML:QueueJavascript("window.__amelbuf += '" .. part .. "';")
        i = j + 1
    end
    vHTML:QueueJavascript("window." .. fn .. " && " .. fn .. "(JSON.parse(window.__amelbuf));")
end

-- Envoie l'état à la page s'il a changé (force : même s'il n'a pas changé)
function A.PagePousser(vHTML, force)
    if not IsValid(vHTML) or not vHTML.bPageReady then return end

    -- SUNSET PERF 22/12/2026 : menu F1 caché, rien à calculer ; l'état part à la prochaine ouverture (A.ZoneMenuHTML)
    if not force then
        local parent = vHTML:GetParent()
        if not vHTML:IsVisible() or (IsValid(parent) and not parent:IsVisible()) then vHTML.bAmelioSale = true return end
    end
    vHTML.bAmelioSale = nil

    local json = util.TableToJSON(A.EtatPage()) or "{}"
    if not force and json == vHTML.sAmelioEtat then return end
    vHTML.sAmelioEtat = json
    PageJS(vHTML, "AmelioEtat", json)
end

local ACTIONS_PAGE = { arme = ACT.CaisseArme, couleurs = ACT.CaisseCouleurs, porter = ACT.Porter, compteur = ACT.Compteur, echange = ACT.Echange, choix = ACT.Choix }
local NOMS_PAGE = {}
for nom, action in pairs(ACTIONS_PAGE) do NOMS_PAGE[action] = nom end
local SONS_PAGE = {
    tic = "garrysmod/ui_hover.wav",
    fin = "garrysmod/content_downloaded.wav",
    rare = "buttons/bell1.wav",
}

-- Appelé par le menu F1 (gms_ashop, wasied/cl_menu.lua) quand il crée sa page
function A.BrancherPage(vHTML)
    if not IsValid(vHTML) then return end

    -- La page ouvre une fiche : état à jour, et ce qui manque est demandé au serveur
    vHTML:AddFunction("gmod", "AmelioDemande", function()
        if not IsValid(vHTML) then return end
        if not A.Moi.charge then A.Envoyer(ACT.Etat) end
        if SBuy and not SBuy.bWeaponsReceived and util.NetworkStringToID("SBuy:StoreActions") ~= 0 then
            net.Start("SBuy:StoreActions")
                net.WriteUInt(2, 8)
                net.WriteUInt(0, 12)
            net.SendToServer()
        end
        A.PagePousser(vHTML, true)
    end)

    -- quoi : "arme" (a = type, b = classe), "couleurs", "porter" (a = traceur / flamme, b = couleur ou ""),
    --        "compteur" (a = classe), "echange" (a = classe qui donne, b = classe qui reçoit),
    --        "choix" (Légendaire au choix : a = type, b = classe)
    vHTML:AddFunction("gmod", "AmelioAction", function(quoi, a, b)
        local action = ACTIONS_PAGE[quoi]
        if not action then return end
        a, b = isstring(a) and a or "", isstring(b) and b or ""

        if action == ACT.CaisseArme or action == ACT.Choix then
            if not A.TypesStats[a] or b == "" then return end
            A.PageDemande = action
            A.Envoyer(action, a, b)
        elseif action == ACT.CaisseCouleurs then
            A.PageDemande = action
            A.Envoyer(action)
        elseif action == ACT.Compteur then
            if a == "" then return end
            A.PageDemande = action
            A.Envoyer(action, a)
        elseif action == ACT.Echange then
            if a == "" or b == "" or a == b then return end
            A.PageDemande = action
            A.Envoyer(action, a, b)
        else
            if a ~= "traceur" and a ~= "flamme" then return end
            A.PageDemande = action
            A.Envoyer(action, a, b)
        end
    end)

    -- Options du gérant : quoi = liste | donner | retirer | tous | hasard, n = nombre, sid = SteamID64 du joueur
    vHTML:AddFunction("gmod", "AmelioAdmin", function(quoi, n, sid)
        if not IsValid(LocalPlayer()) or LocalPlayer():SteamID64() ~= ADMIN_GRATUITS then return end
        local q = ADMIN_PAGE[quoi]
        if not q then return end
        -- la page envoie « j7656119… » : un texte fait que de chiffres arrive ici changé en nombre, et le SteamID64
        -- était perdu (le don à un joueur ne partait pas, 11/12/2026)
        local s = isstring(sid) and string.match(sid, "^j(7656119%d+)$") or ""
        A.EnvoyerAdmin(q, tonumber(n) or 1, s)
    end)

    vHTML:AddFunction("gmod", "AmelioSon", function(k)
        local s = SONS_PAGE[k]
        if s then surface.PlaySound(s) end
    end)

    -- Crochets au nom de la page : ils partent avec elle
    hook.Add("SunsetAmelio_Etat", vHTML, function(p) A.PagePousser(p) end)
    hook.Add("SunsetAmelio_Gains", vHTML, function(p) A.PagePousser(p) end)
    hook.Add("SBuy_WeaponsInventoryUpdated", vHTML, function(p) A.PagePousser(p) end)
    hook.Add("SunsetAmelio_Admin", vHTML, function(p, t) PageJS(p, "AmelioAdminInfo", util.TableToJSON(t) or "{}") end)
    hook.Add("SunsetAmelio_Resultat", vHTML, function(p, r)
        -- seulement la réponse à une demande de la page (le panneau Lua a les siennes)
        if not A.PageDemande or A.PageDemande ~= r.action then return end
        A.PageDemande = nil

        local t = {
            ok = r.ok and true or false, quoi = NOMS_PAGE[r.action] or "", message = r.message or "",
            rarete = r.rarete or 0, typ = r.typ or "", classe = r.classe or "", valeur = r.valeur or 0,
            couleur = r.couleur or "", rendu = r.rendu or 0, texte = "",
        }
        if r.ok and (r.action == ACT.CaisseArme or r.action == ACT.Choix) and C.Types[t.typ] then
            t.texte = A.TexteValeur(t.typ, t.valeur, t.classe)
        end
        PageJS(p, "AmelioResultat", util.TableToJSON(t) or "{}")
        return true
    end)
end
]=])
A("addons/sunseteasy_ameliorations/lua/","sunseteasy_ameliorations/sh_ameliorations.lua",[=[
--[[
    Caisses mystère : outils partagés et effets sur les armes TFA.

    Les bonus passent par les crochets de la base TFA, rien n'est écrit dans les armes :
      TFA_GetStat        chargeur (Primary.ClipSize), dégâts (Primary.Damage),
                         précision (Primary.Spread / Primary.IronAccuracy),
                         traçantes (TracerName / TracerCount / TracerPCF), flamme (MuzzleFlashEffect)
      TFA_AnimationRate  rechargement rapide (animation ET durée de la recharge, comme le Speed Cola de nZombies)

    Les améliorations sont au JOUEUR et au modèle d'arme : on lit celles du porteur de l'arme.
      serveur : ply.SunsetAmelio.armes[classe]
      client  : SunsetAmelio.Moi.armes[classe], seulement pour ses propres armes (prédiction des tirs
                et de la recharge) ; les dégâts, eux, sont calculés par le serveur.
    Les couleurs portées (traçante, flamme) se voient chez tout le monde : NW2 « SA_Tr » / « SA_Fl » du joueur.
]]--

local A = SunsetAmelio
local C = A.Config

A.NW_TRACEUR = "SA_Tr"
A.NW_FLAMME = "SA_Fl"

A.TypesStats = { chargeur = true, canon = true, poignee = true, recharge = true }

-- Demandes du client au serveur (message SunsetAmelio.Action)
A.ACT = { CaisseArme = 1, CaisseCouleurs = 2, Compteur = 3, Echange = 4, Porter = 5, Etat = 6, Choix = 7 }

-- Numéro de la rareté Légendaire (Légendaire au choix)
A.LEGENDAIRE = 5
for i, r in ipairs(C.Raretes) do if r.id == "legendaire" then A.LEGENDAIRE = i end end

-- Couleurs rangées par id, et par rareté
A.CouleurParId = {}
A.CouleursParRarete = {}
for _, c in ipairs(C.Couleurs) do
    A.CouleurParId[c.id] = c
    A.CouleursParRarete[c.rarete] = A.CouleursParRarete[c.rarete] or {}
    table.insert(A.CouleursParRarete[c.rarete], c)
end

--[[----------------------------------------------------------------------
    Armes
------------------------------------------------------------------------]]
local cacheEligible, cacheChargeur = {}, {}

-- Taille du chargeur d'origine de l'arme (sans accessoire ni amélioration)
function A.ChargeurOrigine(classe)
    local n = cacheChargeur[classe]
    if n then return n end

    -- SUNSET PERF 22/12/2026 : on remonte de base en base jusqu'au chargeur, au lieu de weapons.Get, qui recopie toute l'arme et
    -- toutes ses bases pour lire un seul nombre
    local t = weapons.GetStored(classe)
    if not t then return 0 end

    local nom = classe
    for _ = 1, 20 do
        n = t.Primary and t.Primary.ClipSize
        if n ~= nil then break end

        local base = t.Base or "weapon_base"
        if base == nom then break end
        nom, t = base, weapons.GetStored(base)
        if not t then break end
    end

    n = tonumber(n) or 0
    cacheChargeur[classe] = n

    return n
end

-- Chargeur avec l'amélioration : « points » = balles en plus (au plus C.ChargeurMax)
function A.ChargeurAvec(base, points)
    if not base or base <= 0 or not points or points <= 0 then return base end
    return base + math.min(math.floor(points), C.ChargeurMax or 40)
end

-- L'arme peut-elle recevoir des améliorations ? (arme à feu TFA avec un vrai chargeur)
function A.ArmeEligible(classe)
    if not isstring(classe) or classe == "" then return false end

    local r = cacheEligible[classe]
    if r ~= nil then return r end

    local t = weapons.GetStored(classe)
    if not t then return false end -- pas (encore) enregistrée : pas de cache

    r = false
    if not C.ArmesExclues[classe] and not string.EndsWith(classe, "_base") and weapons.IsBasedOn(classe, "tfa_gun_base") then
        local exclue = false
        for _, b in ipairs(C.BasesExclues) do
            if classe == b or weapons.IsBasedOn(classe, b) then exclue = true break end
        end
        if not exclue and A.ChargeurOrigine(classe) >= 2 then r = true end
    end

    cacheEligible[classe] = r
    return r
end

-- Toutes les armes améliorables du serveur, triées par nom
local listeEligibles
function A.ArmesEligibles()
    if listeEligibles then return listeEligibles end

    local l = {}
    for _, t in ipairs(weapons.GetList()) do
        local classe = t.ClassName
        if classe and A.ArmeEligible(classe) then l[#l + 1] = classe end
    end
    table.sort(l, function(a, b) return string.lower(A.NomArme(a)) < string.lower(A.NomArme(b)) end)

    if #l > 0 then listeEligibles = l end
    return l
end

function A.NomArme(classe)
    local t = weapons.GetStored(classe)
    local nom = t and t.PrintName
    if isstring(nom) and nom ~= "" then
        if string.sub(nom, 1, 1) == "#" and language then nom = language.GetPhrase(string.sub(nom, 2)) end
        return nom
    end
    return tostring(classe)
end

--[[----------------------------------------------------------------------
    Raretés et textes
------------------------------------------------------------------------]]
function A.Rarete(i)
    return C.Raretes[i] or C.Raretes[1]
end

-- Rareté d'une valeur d'amélioration (les paliers se suivent sans trou)
function A.RareteDe(typ, valeur)
    local def = C.Types[typ]
    if not def or not valeur then return 1 end
    for i = #def.paliers, 1, -1 do
        if valeur >= def.paliers[i][1] then return i end
    end
    return 1
end

local function Pct(n) return tostring(n) .. " %" end

-- « 55 balles », « +12 % de dégâts »... (classe : pour le chargeur, la taille d'origine de l'arme)
function A.TexteValeur(typ, valeur, classe)
    if typ == "chargeur" then
        local base = classe and A.ChargeurOrigine(classe) or C.ChargeurReference
        if base <= 0 then base = C.ChargeurReference end
        return A.ChargeurAvec(base, valeur) .. " balles"
    elseif typ == "canon" then
        return "+" .. Pct(valeur) .. " de dégâts"
    elseif typ == "poignee" then
        return "+" .. Pct(valeur) .. " de précision"
    elseif typ == "recharge" then
        return "-" .. Pct(valeur) .. " de temps de recharge"
    end
    return tostring(valeur)
end

-- Ce que donne une rareté : « 71 à 79 balles », « 80 balles », « +13 à +14 % de dégâts »
function A.TextePalier(typ, rarete, classe)
    local def = C.Types[typ]
    local p = def and def.paliers[rarete]
    if not p then return "" end

    if typ == "chargeur" then
        local base = classe and A.ChargeurOrigine(classe) or C.ChargeurReference
        if base <= 0 then base = C.ChargeurReference end
        local a, b = A.ChargeurAvec(base, p[1]), A.ChargeurAvec(base, p[2])
        if a == b then return a .. " balles" end
        return a .. " à " .. b .. " balles"
    end

    local signe = (typ == "recharge") and "-" or "+"
    local fin = (typ == "canon" and " de dégâts") or (typ == "poignee" and " de précision") or " de temps de recharge"
    if p[1] == p[2] then return signe .. Pct(p[1]) .. fin end
    return signe .. p[1] .. " à " .. signe .. Pct(p[2]) .. fin
end

-- Couleur d'une couleur « spéciale » à un instant donné (arc-en-ciel, disco)
function A.CouleurEffet(def, graine)
    if not def then return color_white end
    if def.effet == "disco" then
        return HSVToColor((CurTime() * 720 + (graine or 0)) % 360, 1, 1)
    elseif def.effet == "arcenciel" or def.effet == "confettis" then
        return HSVToColor((graine or math.random(0, 359)) % 360, 0.9, 1)
    end
    return def.couleur or color_white
end

--[[----------------------------------------------------------------------
    Données du porteur d'une arme
------------------------------------------------------------------------]]
local function AmeliosArme(wep)
    local ow = wep:GetOwner()
    if not IsValid(ow) or not ow:IsPlayer() then return nil end

    local d
    if SERVER then
        d = ow.SunsetAmelio
    else
        if ow ~= LocalPlayer() then return nil end
        d = A.Moi
    end

    local armes = d and d.armes
    return armes and armes[wep:GetClass()]
end
A.AmeliosArme = AmeliosArme

--[[----------------------------------------------------------------------
    Crochets TFA
------------------------------------------------------------------------]]
-- Appelé à CHAQUE lecture de stat d'arme : on sort tout de suite pour les autres stats.
local STATS = {
    ["Primary.ClipSize"] = 1,
    ["Primary.Damage"] = 2,
    ["Primary.Spread"] = 3,
    ["Primary.IronAccuracy"] = 3,
    ["TracerName"] = 4,
    ["TracerCount"] = 5,
    ["TracerPCF"] = 6,
    ["MuzzleFlashEffect"] = 7,
}

-- Les stats que ce crochet change : TFA garde les autres en lecture directe
-- (weapons/tfa_gun_base/common/stat.lua). Une stat ajoutée ci-dessus est prise en compte toute seule.
SUNSET_TFA_STATS_HOOK = SUNSET_TFA_STATS_HOOK or {}
SUNSET_TFA_STATS_HOOK["SunsetAmelio"] = STATS

hook.Add("TFA_GetStat", "SunsetAmelio", function(wep, stat, val)
    local k = STATS[stat]
    if not k then return end

    if k <= 3 then
        if not isnumber(val) then return end
        local a = AmeliosArme(wep)
        if not a then return end

        if k == 1 then
            local p = a.chargeur
            if p and val > 0 then return A.ChargeurAvec(val, p) end
        elseif k == 2 then
            local p = a.canon
            if p then return val * (1 + p / 100) end
        else
            local p = a.poignee
            if p then return val * (1 - p / 100) end
        end
        return
    end

    -- Cosmétiques : la couleur que porte le joueur, vue par tout le monde
    local ow = wep:GetOwner()
    if not IsValid(ow) or not ow:IsPlayer() then return end

    if k <= 6 then
        if ow:GetNW2String(A.NW_TRACEUR, "") == "" then return end
        if k == 4 then return "sunset_traceur" end
        if k == 5 then return 1 end
        return false
    end

    if ow:GetNW2String(A.NW_FLAMME, "") == "" then return end
    if not isstring(val) or val == "" or val == "sunset_flamme" then return end
    wep.SA_FlammeOrigine = val -- l'effet coloré reprend la taille de la flamme d'origine
    return "sunset_flamme"
end)

-- Rechargement rapide : l'animation de recharge va plus vite, et TFA raccourcit la recharge d'autant
-- (sa durée = longueur de l'animation / vitesse). Pendant Reload() le statut n'est pas encore
-- « recharge » quand l'animation est choisie : on le marque entre TFA_Reload et TFA_PostReload.
hook.Add("TFA_Reload", "SunsetAmelio", function(wep)
    wep.SA_EnRecharge = CurTime()
end)

hook.Add("TFA_PostReload", "SunsetAmelio", function(wep)
    wep.SA_EnRecharge = nil
end)

hook.Add("TFA_AnimationRate", "SunsetAmelio", function(wep, ani, rate)
    local a = AmeliosArme(wep)
    local p = a and a.recharge
    if not p then return end

    local marque = wep.SA_EnRecharge
    if not (marque and CurTime() - marque < 0.5) then
        local rs = TFA and TFA.Enum and TFA.Enum.ReloadStatus
        if not (rs and wep.GetStatus and rs[wep:GetStatus()]) then return end
    end

    return rate / (1 - math.Clamp(p, 0, 50) / 100)
end)
]=])
A("addons/sunseteasy_ameliorations/lua/","sunseteasy_ameliorations/sh_config.lua",[=[
--[[
    Caisses mystère : réglages partagés (ce fichier est envoyé aux joueurs).
    Les CHANCES de chaque rareté sont dans sv_config.lua, qui reste sur le serveur :
    les joueurs voient les raretés et ce qu'elles donnent, jamais les pourcentages.
]]--

SunsetAmelio = SunsetAmelio or {}
SunsetAmelio.Config = SunsetAmelio.Config or {}
local C = SunsetAmelio.Config

-- Prix en Suncoins. PROVISOIRES : à régler par le gérant.
-- (prix fixés par le gérant le 10/12/2026)
C.Prix = {
    caisseArme = 200,       -- un reroll Chargeur, Canon, Poignée ou Rechargement
    caisseCouleurs = 200,   -- un reroll Couleurs (traçante ou flamme)
    compteur = 500,         -- le compteur d'éliminations, sur une arme (à vie)
    echange = 7500,         -- échange des améliorations de deux armes
}

-- Couleur tirée alors que le joueur l'a déjà : cette part du prix de la caisse lui est rendue
C.RemboursementDoublon = 0.25

-- Raretés, de la plus courante à la plus rare (l'ordre compte : 1 à 6)
C.Raretes = {
    { id = "commun",     nom = "Commun",     couleur = Color(201, 212, 239) },
    { id = "peucommun",  nom = "Peu commun", couleur = Color(46, 230, 168) },
    { id = "rare",       nom = "Rare",       couleur = Color(77, 163, 255) },
    { id = "epique",     nom = "Épique",     couleur = Color(176, 102, 255) },
    { id = "legendaire", nom = "Légendaire", couleur = Color(255, 177, 85) },
    { id = "mythique",   nom = "Mythique",   couleur = Color(255, 77, 109) },
}

-- À partir de cette rareté, le tirage est annoncé à tout le serveur (4 = Épique, demandé par le gérant le 10/12)
C.AnnonceRareteMin = 4

-- Annonce en haut à droite (même affichage que les achats de la boutique)
C.Annonce = {
    texte = "a fait un reroll",
    bas = "Quelle chance !",
    duree = 12,
}

-- Durée de l'animation d'ouverture (secondes) : l'annonce part juste après
C.DureeAnimation = 6

-- Légendaire au choix (demandé par le gérant le 11/12/2026) : chaque reroll d'arme PAYÉ en Suncoins donne 1 point
-- (les rerolls gratuits et les rerolls Couleurs ne comptent pas). Avec C.PointsLegendaire points, le joueur choisit
-- l'arme et l'amélioration, et reçoit un Légendaire (valeur au hasard dans le palier Légendaire). Rétroactif : les
-- points se comptent dans le journal des rerolls, depuis le premier.
C.PointsLegendaire = 100
C.AnnonceChoix = { texte = "a pris un Légendaire au choix", bas = "Avec ses points de reroll" }

-- Derniers gros tirages, montrés dans l'onglet Reroll (à partir de cette rareté : 4 = Épique)
C.GainsRareteMin = 4
C.GainsNombre = 10

--[[ Améliorations d'arme.
     paliers[rareté] = { valeur mini, valeur maxi }, tirée au hasard entre les deux.
       canon, poignee, recharge : pourcentage. Maximum (Mythique) : +15 % de dégâts, +30 % de précision,
                                  -25 % de temps de recharge (précision et recharge fixées par le gérant le 10/12)
       chargeur : des balles EN PLUS du chargeur d'origine, pareil pour toutes les armes
                  (+40 au maximum, demandé par le gérant le 10/12 : une arme de 40 balles monte à 80). ]]
C.ChargeurMax = 40          -- balles en plus, au plus (les anciens tirages au-dessus sont ramenés à 40)
C.ChargeurReference = 30    -- chargeur montré quand on ne connaît pas l'arme

C.Types = {
    chargeur = {
        nom = "Chargeur", caisse = "Reroll Chargeur", icone = "box",
        desc = "Plus de balles dans le chargeur de l'arme choisie.",
        paliers = { { 1, 6 }, { 7, 14 }, { 15, 22 }, { 23, 30 }, { 31, 39 }, { 40, 40 } },
    },
    canon = {
        nom = "Canon", caisse = "Reroll Canon", icone = "zap",
        desc = "Plus de dégâts pour l'arme choisie.",
        paliers = { { 1, 3 }, { 4, 6 }, { 7, 9 }, { 10, 12 }, { 13, 14 }, { 15, 15 } },
    },
    poignee = {
        nom = "Poignée", caisse = "Reroll Poignée", icone = "target",
        desc = "Plus de précision pour l'arme choisie.",
        paliers = { { 1, 6 }, { 7, 12 }, { 13, 18 }, { 19, 24 }, { 25, 29 }, { 30, 30 } },
    },
    recharge = {
        nom = "Rechargement rapide", caisse = "Reroll Vitesse rechargement", icone = "refresh",
        desc = "Recharge plus vite avec l'arme choisie.",
        paliers = { { 1, 5 }, { 6, 10 }, { 11, 15 }, { 16, 20 }, { 21, 24 }, { 25, 25 } },
    },
}
C.OrdreTypes = { "chargeur", "canon", "poignee", "recharge" }

--[[ Couleurs : traçantes (type "traceur") et flamme au bout du canon (type "flamme").
     rarete = 1 à 6. effet : "arcenciel" (chaque balle / tir d'une couleur différente),
     "disco" (la couleur clignote pendant le vol), "confettis" (la flamme crache des confettis).
     Pas de flamme noire : les sprites de flamme s'ajoutent à la lumière, le noir serait invisible. ]]
C.Couleurs = {
    -- Traçantes
    { id = "tr_rouge",     type = "traceur", rarete = 1, nom = "Rouge",                couleur = Color(255, 60, 60) },
    { id = "tr_vert",      type = "traceur", rarete = 1, nom = "Vert",                 couleur = Color(60, 230, 90) },
    { id = "tr_bleu",      type = "traceur", rarete = 1, nom = "Bleu",                 couleur = Color(60, 120, 255) },
    { id = "tr_jaune",     type = "traceur", rarete = 1, nom = "Jaune",                couleur = Color(255, 230, 60) },
    { id = "tr_orange",    type = "traceur", rarete = 2, nom = "Orange",               couleur = Color(255, 140, 30) },
    { id = "tr_cyan",      type = "traceur", rarete = 2, nom = "Cyan",                 couleur = Color(40, 230, 255) },
    { id = "tr_violet",    type = "traceur", rarete = 2, nom = "Violet",               couleur = Color(160, 80, 255) },
    { id = "tr_rose",      type = "traceur", rarete = 3, nom = "Rose bonbon",          couleur = Color(255, 105, 200) },
    { id = "tr_blanc",     type = "traceur", rarete = 3, nom = "Blanc pur",            couleur = Color(255, 255, 255) },
    { id = "tr_or",        type = "traceur", rarete = 4, nom = "Doré",                 couleur = Color(255, 200, 60) },
    { id = "tr_fluo",      type = "traceur", rarete = 4, nom = "Vert fluo radioactif", couleur = Color(150, 255, 30) },
    { id = "tr_arcenciel", type = "traceur", rarete = 5, nom = "Arc-en-ciel",          couleur = Color(255, 120, 200), effet = "arcenciel" },
    { id = "tr_disco",     type = "traceur", rarete = 6, nom = "Disco",                couleur = Color(255, 80, 255), effet = "disco" },
    -- Flammes
    { id = "fl_rouge",     type = "flamme", rarete = 1, nom = "Rouge",                 couleur = Color(255, 50, 40) },
    { id = "fl_jaune",     type = "flamme", rarete = 1, nom = "Jaune",                 couleur = Color(255, 220, 60) },
    { id = "fl_blanche",   type = "flamme", rarete = 1, nom = "Blanche",               couleur = Color(255, 255, 255) },
    { id = "fl_bleue",     type = "flamme", rarete = 2, nom = "Bleue",                 couleur = Color(50, 120, 255) },
    { id = "fl_verte",     type = "flamme", rarete = 2, nom = "Verte",                 couleur = Color(50, 230, 80) },
    { id = "fl_violette",  type = "flamme", rarete = 3, nom = "Violette",              couleur = Color(170, 70, 255) },
    { id = "fl_rose",      type = "flamme", rarete = 3, nom = "Rose",                  couleur = Color(255, 90, 190) },
    { id = "fl_doree",     type = "flamme", rarete = 4, nom = "Dorée",                 couleur = Color(255, 190, 50) },
    { id = "fl_fluo",      type = "flamme", rarete = 4, nom = "Fluo radioactive",      couleur = Color(150, 255, 30) },
    { id = "fl_arcenciel", type = "flamme", rarete = 5, nom = "Arc-en-ciel",           couleur = Color(255, 120, 200), effet = "arcenciel" },
    { id = "fl_confettis", type = "flamme", rarete = 6, nom = "Confettis",             couleur = Color(255, 210, 80), effet = "confettis" },
}

-- Armes jamais améliorables (classe => true), en plus des corps à corps, grenades et arcs
C.ArmesExclues = {
    -- ["tfa_exemple"] = true,
}

-- Bases d'armes TFA exclues (corps à corps, grenades, arcs)
C.BasesExclues = {
    "tfa_melee_base", "tfa_nmrimelee_base", "tfa_ins2_melee_base", "tfa_knife_base",
    "tfa_sword_advanced_base", "tfa_nade_base", "tfa_bow_base",
}
]=])

