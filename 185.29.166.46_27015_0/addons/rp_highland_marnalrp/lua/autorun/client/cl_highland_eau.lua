-- oink.industries
-- lua source: addons/rp_highland_marnalrp/lua/autorun/client/cl_highland_eau.lua
-- Highland : vrai reflet du lac, du marais et de la mare, seulement quand on en est près et qu'on les regarde.
-- Pour un vrai reflet, le moteur redessine tout le décor une seconde fois à chaque image (1,2 à 2,1 ms, mesuré le 23/12/2026). Ce script évite ce travail quand il ne se voit pas :
--   * loin de l'eau, l'eau repasse en version simple ;
--   * quand aucune eau n'est dans le champ, le reflet n'est pas redessiné ;
--   * près de l'eau, il est redessiné 40 fois par seconde, et plus souvent si la vue bouge : entre deux, l'eau garde le reflet de l'image d'avant ;
--   * si le jeu tourne trop lentement près de l'eau, le reflet suit la vue de moins près, puis passe au reflet simplifié, jusqu'à ce que le joueur s'éloigne.
-- Reflet simplifié (V3) : le ciel et la ligne des arbres, peints dans une petite image à la bonne hauteur et dans la bonne direction. Le décor n'est pas redessiné. Sans lui, l'eau restait d'un bleu uni sur les PC lents.
-- Depuis la V2 de la carte, le moteur prend sa décision sur une copie de la matière (« ..._passe », outil passe_eau.py) que rien ne dessine : l'eau visible ne change donc jamais d'aspect d'une image à l'autre.
-- Réglage du joueur : marnal_eau_reflet 0 = jamais de vrai reflet, 1 = automatique, 2 = toujours complet.
if game.GetMap() == "rp_highland_marnalrp" or not string.StartWith(game.GetMap(), "rp_highland_marnalrp") then return end      -- jamais sur la V1
local EAUX = {
    { nom = "marnal/eau_lac", z = -178, p = { 11497,-3900, 11241,-3516, 11625,-3516, 10857,-3260, 11241,-3132, 10601,-3004, 10985,-2876, 11369,-2748, 10473,-2620, 10857,-2492, 11241,-2364, 10601,-2236, 10985,-2108, 10601,-1852, 11241,-1852, 10857,-1596, 11241,-1468, 10601,-1340, 10985,-1212, 10601,-956, 10985,-828, 10729,-572, 10985,-316 } },
    { nom = "marnal/eau_surface001", z = -64, p = { 10304,-14336, 10688,-14208, 11840,-14080, 13120,-14080, 5440,-13952, 5824,-13952, 10048,-13952, 10432,-13952, 7872,-13824, 8256,-13824, 13376,-13824, 5184,-13696, 6080,-13696, 6720,-13696, 11968,-13696, 12992,-13696, 5568,-13568, 7616,-13568, 8512,-13568, 10048,-13568, 6336,-13440, 8000,-13440, 8896,-13440, 13248,-13440, 6848,-13312, 7232,-13312, 9280,-13312, 7616,-13184, 13504,-13184, 6208,-13056, 6592,-13056, 9024,-13056, 9536,-13056, 13120,-13056, 6976,-12928, 7872,-12928, 9920,-12928, 9280,-12800, 7232,-12672, 8896,-12672, 12992,-12672, 7616,-12544, 8000,-12544, 9920,-12544, 8384,-12416, 9152,-12416, 7360,-12288, 8768,-12288, 9536,-12288, 8000,-12160, 8384,-12032, 9152,-12032, 9792,-12032, 8128,-11776, 9536,-11776, 13120,-11776, 8512,-11648, 9920,-11648, 8128,-11392, 12992,-11392, 13376,-11392, 8512,-11264, 9152,-11264, 8768,-11008, 9408,-11008, 12480,-11008, 13376,-11008, 10048,-10880, 10688,-10880, 11072,-10880, 11456,-10880, 9024,-10752, 12736,-10752, 9408,-10624, 9792,-10624, 13120,-10624, 13504,-10624, 10176,-10496, 10944,-10496, 11328,-10496, 11712,-10496, 9024,-10368, 12864,-10368, 9408,-10240, 9792,-10240, 11968,-10240, 13248,-10240, 10944,-10112, 11328,-10112, 11712,-9984, 13504,-9984, 11200,-9728, 11968,-9728, 13248,-9728, 11584,-9600, 12352,-9600, 13504,-9472, 11328,-9344, 13120,-9216, 11584,-9088, 12864,-8960, 11840,-8832, 12224,-8832, 12608,-8704 } },
    { nom = "marnal/mare_olive", z = -38, p = { 10752,-13344, 11136,-13344, 11520,-13344, 12544,-12448, 12544,-12064, 12544,-11680 } }
}
local TEINTE = { ["marnal/eau_lac"] = Vector(.84, .90, .95), ["marnal/eau_surface001"] = Vector(.80, .88, .93), ["marnal/mare_olive"] = Vector(.80, .88, .93) }
local PRES, LOIN, FONDU = 1650, 1900, 1200      -- distances à l'eau : le reflet s'allume sous PRES, s'éteint au-delà de LOIN, et pâlit à partir de FONDU (la carte simplifie l'eau à 2 000)
local CADENCE, ANGLE, PAS = 1 / 40, .35, 4      -- le reflet est refait au bout de ce temps, ou dès que la vue a tourné de ANGLE degrés ou avancé de PAS unités
local reglage = CreateClientConVar("marnal_eau_reflet", "1", true, false, "Vrai reflet du décor dans l'eau de Highland (0 : jamais, 1 : automatique, 2 : toujours complet)", 0, 2)
MARNAL_EAU = { eaux = EAUX }                    -- lu par les relevés de mesure ; MARNAL_EAU.impose fige l'état
MARNAL_EAU_ETAT = "0"

local textures = {}
local function texture(n) textures[n] = textures[n] or CreateMaterial("marnal_" .. n, "UnlitGeneric", { ["$basetexture"] = n }):GetTexture("$basetexture"); return textures[n] end
-- Le moteur vide son image de reflet dès qu'il ne la redessine pas (vu le 23/12/2026) : on garde donc la nôtre, copiée à la fin de chaque passe, et c'est elle que l'eau affiche.
local ALLEGE = true      -- false : reflet du moteur, refait à chaque image. true : reflet gardé d'une image à l'autre, deux fois plus léger ; à allumer quand l'essai en mouvement sera bon sur les deux PC
local copie, prises, demandes, sans_copie = nil, 0, 0, not ALLEGE
local function reflet()
    if copie then return copie end
    local t = texture("_rt_WaterReflection"); copie = GetRenderTargetEx("marnal_reflet_eau", t:GetMappingWidth(), t:GetMappingHeight(), RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_NONE, 4 + 8, CREATERENDERTARGETFLAGS_HDR, IMAGE_FORMAT_BGRA8888); return copie
end
-- 1 : le moteur redessine le reflet à cette image. Avec la copie de décision, l'eau dessinée n'est pas touchée ; sans elle (ancienne carte), le reflet reste refait à chaque image.
local function dessine(e, v)
    if e.dessine == v then return end
    e.dessine = v
    if e.passe then if v == 1 then e.passe:SetTexture("$reflecttexture", texture("_rt_WaterReflection")) else e.passe:SetUndefined("$reflecttexture") end end
end
-- ---- reflet simplifié
local LARGE, HAUTE, COL = 64, 64, 16
local SOMBRE, CLAIR = MARNAL_EAU_SOMBRE or Vector(40, 44, 29), MARNAL_EAU_CLAIR or Vector(80, 92, 95)      -- arbres, ciel (relevés dans le vrai reflet)
local simple, peinture, cimes = nil, nil, {}
for i = 0, 71 do cimes[i] = 17 + 6 * math.sin(i * .87) + 4 * math.sin(i * 2.3 + 1) + 2.5 * math.sin(i * 5.1 + 2) end      -- hauteur des arbres vue de l'eau, en degrés, tous les 5 degrés
local function cime(az) az = (az % 360) / 5; local i = math.floor(az); local f = az - i; return cimes[i % 72] * (1 - f) + cimes[(i + 1) % 72] * f end
local function peint(a, fov)
    if not simple then
        simple = GetRenderTargetEx("marnal_reflet_simple", LARGE, HAUTE, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 4 + 8, CREATERENDERTARGETFLAGS_HDR, IMAGE_FORMAT_BGRA8888)
        peinture = CreateMaterial("marnal_reflet_simple_p", "UnlitGeneric", { ["$basetexture"] = "color/white", ["$vertexcolor"] = "1", ["$nocull"] = "1", ["$ignorez"] = "1" })
    end
    local th = math.tan(math.rad(math.Clamp(fov or 90, 5, 160)) * .5) * (ScrW() / math.max(1, ScrH())) * .75; local tv = th * ScrH() / math.max(1, ScrW())
    -- hauteur dans l'image d'un angle au-dessus de l'horizon : la caméra du reflet regarde vers le haut quand le joueur regarde vers le bas
    local function ligne(deg) local d = math.Clamp(deg - a.p, -80, 80); return (1 - math.tan(math.rad(d)) / tv) * .5 * HAUTE end
    local sx, sy, sz, cx, cy, cz = SOMBRE.x, SOMBRE.y, SOMBRE.z, CLAIR.x, CLAIR.y, CLAIR.z
    render.PushRenderTarget(simple); render.Clear(cx, cy, cz, 255); cam.Start2D(); render.SetMaterial(peinture)
    mesh.Begin(MATERIAL_QUADS, COL * 2)
    local x0, h0 = 0, cime(a.y + math.deg(math.atan(th)))
    for i = 1, COL do
        local x1 = i / COL * LARGE; local h1 = cime(a.y - math.deg(math.atan((x1 / LARGE * 2 - 1) * th)))
        local a0, a1, b0, b1 = ligne(h0 + 3), ligne(h1 + 3), ligne(h0 - 3), ligne(h1 - 3)
        local function v(x, y, r, g, b) mesh.Position(Vector(x, y, 0)); mesh.Color(r, g, b, 255); mesh.AdvanceVertex() end
        v(x0, a0, cx, cy, cz); v(x1, a1, cx, cy, cz); v(x1, b1, sx, sy, sz); v(x0, b0, sx, sy, sz)                       -- bord des arbres
        v(x0, b0, sx, sy, sz); v(x1, b1, sx, sy, sz); v(x1, math.max(b1, HAUTE), sx, sy, sz); v(x0, math.max(b0, HAUTE), sx, sy, sz)      -- dessous
        x0, h0 = x1, h1
    end
    mesh.End(); cam.End2D(); render.PopRenderTarget()
end
MARNAL_EAU.peint = peint
local function etat(e, v)      -- 0 : eau simple, 1 : eau claire et reflet simplifié, 2 : eau claire et vrai reflet
    if e.etat == v then return end
    local m = e.mat; e.etat = v; e.dessine, e.force = nil, nil
    for _, q in ipairs({ m, e.passe or nil }) do q:SetInt("$forcecheap", v == 0 and 1 or 0); q:SetInt("$forceexpensive", v == 2 and 1 or 0); q:SetInt("$reflectentities", v == 2 and 1 or 0) end
    if v == 2 then m:SetTexture("$reflecttexture", e.passe and not sans_copie and reflet() or texture("_rt_WaterReflection")) elseif v == 1 and e.passe and simple then m:SetTexture("$reflecttexture", simple); m:SetVector("$reflecttint", TEINTE[e.nom] * .01); e.force = .01      -- la copie de décision reste sans reflet : le moteur ne redessine rien
    else m:SetUndefined("$reflecttexture"); m:SetVector("$reflecttint", TEINTE[e.nom]) end
    m:SetFloat("$reflectamount", (v == 2 or v == 1 and simple) and .25 or .12); m:Recompute(); dessine(e, v == 2 and 1 or 0)
end
MARNAL_EAU.etat, MARNAL_EAU.dessine, MARNAL_EAU.prises = etat, dessine, function() return prises end
local function matieres(e)
    if e.mat ~= nil then return end
    e.mat = Material(e.nom); if e.mat:IsError() or not e.mat:GetTexture("$refracttexture") then e.mat = false; return end
    if file.Exists("materials/" .. e.nom .. "_passe.vmt", "GAME") then e.passe = Material(e.nom .. "_passe"); if e.passe:IsError() then e.passe = nil end end
end
MARNAL_EAU.matieres = matieres

local function lance()
    if not file.Exists("models/marnal_highland/ruisseau/ru_eau_4.mdl", "GAME") then return end      -- l'ancienne carte n'a pas le ruisseau : ne rien y toucher
    local oeil, oeil_a, prochain, actif, autre, vu = nil, nil, 0, nil, 0, 0
    local dernier, od, ad = 0, Vector(), Angle()
    local palier, lent, compte, sec = 0, 0, 0, 0             -- palier : 0 reflet suivi de près, 1 suivi de plus loin, 2 coupé

    MARNAL_EAU.palier = function(v) if v then palier, sec = v, RealTime() end; return palier end      -- pour les essais

    local function devant(e, o, a, fov)                      -- une étendue de cette eau est-elle dans le champ ?
        local f, d, r = a:Forward(), a:Right(), ScrW() / math.max(1, ScrH())
        local tl = math.tan(math.rad(math.Clamp(fov or 90, 5, 160)) * .5) * r * .75 * 1.08
        local fx, fy, fz, dx, dy, dz, ox, oy, h, p = f.x, f.y, f.z, d.x, d.y, d.z, o.x, o.y, e.z - o.z, e.p
        for i = 1, #p, 2 do
            local x, y = p[i] - ox, p[i + 1] - oy; local z = fx * x + fy * y + fz * h
            if z > -320 then local c = dx * x + dy * y + dz * h; if (c < 0 and -c or c) <= (z > 0 and z or 0) * tl + 320 then return true end end
        end
        return false
    end

    hook.Add("RenderScene", "Marnal.Highland.Eau", function(o, a, fov)
        oeil, oeil_a = o, a
        local e = actif; if not e or MARNAL_EAU.impose then return end
        local t = SysTime()
        if e.etat == 1 then
            if e.passe and devant(e, o, a, fov) and (t - dernier >= .1 or math.abs(math.AngleDifference(a.y, ad.y)) > ANGLE or math.abs(a.p - ad.p) > .1) then dernier = t; ad:Set(a); peint(a, fov) end
            return
        end
        if sans_copie then dessine(e, 1); return end
        if not devant(e, o, a, fov) then dessine(e, 0); return end
        if prises == 0 and e.passe then            -- la copie n'arrive jamais sur ce PC : on revient au reflet complet du moteur
            demandes = demandes + 1; dessine(e, 1)
            if demandes > 90 then sans_copie = true; for _, q in ipairs(EAUX) do if q.etat == 2 then q.etat = nil; etat(q, 2) end end end
            return
        end
        local k = palier == 0 and 1 or 2.5
        if reglage:GetInt() == 2 or t - autre < .5 or t - dernier >= CADENCE * k or o:DistToSqr(od) > PAS * PAS * k * k or math.abs(math.AngleDifference(a.y, ad.y)) > ANGLE * k or math.abs(a.p - ad.p) > ANGLE * k or math.abs(math.AngleDifference(a.r, ad.r)) > ANGLE * k then
            dernier = t; od:Set(o); ad:Set(a); dessine(e, 1)
        else dessine(e, 0) end
    end)
    -- Une autre vue dessinée dans la même image (lunette, caméra, miroir) se sert de la même image de reflet : on la refait alors à chaque fois.
    hook.Add("PreDrawOpaqueRenderables", "Marnal.Highland.Eau", function(profondeur, ciel, ciel3d)
        if not actif or profondeur or ciel or ciel3d then return end
        local rt = render.GetRenderTarget(); if not rt then return end
        local n = string.lower(rt:GetName()); if not string.find(n, "_rt_water", 1, true) then autre = SysTime() end
    end)
    hook.Add("PostDrawTranslucentRenderables", "Marnal.Highland.Eau", function(profondeur, ciel)
        if not copie or profondeur or ciel then return end
        local rt = render.GetRenderTarget(); if rt and string.lower(rt:GetName()) == "_rt_waterreflection" then render.CopyRenderTargetToTexture(copie); prises = prises + 1 end
    end)
    hook.Add("Think", "Marnal.Highland.Eau", function()
        if MARNAL_EAU.impose then return end
        local t = RealTime()
        if actif and palier < 2 and reglage:GetInt() == 1 then        -- PC lent près de l'eau : moyenne sur 2,5 s, sans compter les à-coups de chargement
            local ft = RealFrameTime(); if ft < .1 then lent = lent + ft; compte = compte + 1 end
            if lent > 2.5 then if lent / compte > (palier == 0 and 1 / 90 or 1 / 50) then palier = palier + 1 end; lent, compte = 0, 0 end
        end
        if t < prochain or not oeil then return end
        local pas_t = math.Clamp(t - vu, 0, .2); vu = t; prochain = t + .1
        local r, pres, dpres, bord = reglage:GetInt(), nil, math.huge, false
        for _, e in ipairs(EAUX) do
            matieres(e)
            if e.mat then
                local p, d2, x, y = e.p, math.huge, oeil.x, oeil.y
                for i = 1, #p, 2 do local a, b = p[i] - x, p[i + 1] - y; local c = a * a + b * b; if c < d2 then d2 = c end end
                local d = math.sqrt(d2 + (oeil.z - e.z) ^ 2)
                if d <= LOIN then bord = true end
                local coupe = r == 0 or (r == 1 and palier >= 2)
                if d > LOIN or (d > PRES and (e.etat or 0) == 0) then etat(e, 0); e.fondu = nil
                elseif coupe and (e.fondu or 0) <= 0 then      -- reflet simplifié, allumé en 1,2 s lui aussi
                    if r ~= 0 and e.passe and not simple and oeil_a then peint(oeil_a, 90) end; etat(e, 1)
                    if r ~= 0 and e.passe and simple then e.clair = math.min(1, (e.clair or 0) + pas_t / 1.2); if e.clair < 1 then prochain = t end
                        local k = (1 - .7 * math.Clamp((d - FONDU) / (LOIN - FONDU), 0, 1)) * e.clair; if math.abs(k - (e.force or -1)) > .01 then e.force = k; e.mat:SetVector("$reflecttint", TEINTE[e.nom] * k) end end
                    if d < dpres then pres, dpres = e, d end
                else      -- le reflet s'allume et s'éteint en 1,2 s, jamais d'un coup
                    e.clair = nil
                    if e.etat ~= 2 then e.fondu = e.etat == 1 and 0 or .3 end; etat(e, 2)
                    e.fondu = math.Clamp((e.fondu or 1) + (coupe and -1 or 1) * pas_t / 1.2, 0, 1); if e.fondu > 0 and e.fondu < 1 then prochain = t end
                    local k = (1 - .7 * math.Clamp((d - FONDU) / (LOIN - FONDU), 0, 1)) * e.fondu; if math.abs(k - (e.force or -1)) > .01 then e.force = k; e.mat:SetVector("$reflecttint", TEINTE[e.nom] * k) end
                    if d < dpres then pres, dpres = e, d end
                end
            end
        end
        for _, e in ipairs(EAUX) do if e.mat and e.etat == 2 and e ~= pres then dessine(e, 1) end end      -- deux eaux proches à la fois (marais et mare) : la seconde suit la règle du moteur
        if actif ~= pres then actif = pres; lent, compte, dernier = 0, 0, 0 end
        if bord then sec = t elseif t - sec > 20 then palier = 0 end                                        -- parti depuis 20 s : on redonne sa chance au reflet suivi de près
        MARNAL_EAU_ETAT = pres and ((pres.etat == 1 and "1 simplifié" or palier == 0 and "2" or "2 souple") .. (sans_copie and " complet" or "")) or "0"
    end)
end
-- 24/12 : un autre addon qui rend une valeur sur InitPostEntity empêche les crochets suivants de passer (vu en jeu) ; on vérifie aussi chaque seconde.
local lancee = false
local function une_fois() if not lancee and IsValid(LocalPlayer()) then lancee = true; timer.Remove("Marnal.Highland.Eau.Attente"); lance() end end
hook.Add("InitPostEntity", "Marnal.Highland.Eau", une_fois); timer.Create("Marnal.Highland.Eau.Attente", 1, 0, une_fois); une_fois()

