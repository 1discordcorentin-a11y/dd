-- oink.industries
-- lua source: addons/ark_clan_aburame/lua/ark_aburame/cl_parasites.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- CLAN ABURAME : COLONIE PARASITE (client).
--   * Les kikaichu SUR le corps de l'infeste : de vraies mouches, une a une, qui rampent sur ses membres (le long de
--     ses os, a la surface), changent de place en volant, et piquent (la mouche se tasse, un point rouge). Leur nombre
--     suit les charges du serveur (5 insectes par charge). Un bourdonnement le suit.
--   * Le LINCEUL : la coulee qui part de Shino, la couche qui grimpe des pieds a la tete, la coque, l'eclatement.
--   * La PURGE : chez l'infeste, loin du combat, le geste qui les arrache un a un SUR SON PROPRE CORPS, a la premiere
--     personne (viser, pincer, arracher d'un geste, faire sortir ceux qui sont passes sous les vetements).
--   * Le RAPPEL (15/11/2026) : la meme touche, chez un Aburame qui n'en porte pas, rappelle ses kikaichu de tous ceux
--     qui en portent. Points rouges des piqures plus vifs, geste de purge plus facile.
ARK_ABURAME = ARK_ABURAME or {}
local AB = ARK_ABURAME

local sin, cos, sqrt, min, max, floor, abs, random, Clamp, atan2 = math.sin, math.cos, math.sqrt, math.min, math.max,
    math.floor, math.abs, math.random, math.Clamp, math.atan2
local PI = math.pi
local CurTime, FrameNumber, IsValid = CurTime, FrameNumber, IsValid

local MAT_INSECTE = CreateMaterial("arkaia_aburame_parasite", "UnlitGeneric", {
    ["$basetexture"] = "slayn/arkaia/arkaia_kikaichu/kikaichu_planche", ["$vertexcolor"] = 1, ["$alphatest"] = 1,
    ["$alphatestreference"] = 0.35, ["$nocull"] = 1,
})
local MAT_LUEUR = CreateMaterial("arkaia_aburame_parasite_lueur", "UnlitGeneric", {
    ["$basetexture"] = "sprites/light_glow02", ["$additive"] = 1, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$nocull"] = 1,
})
local BOURDON = "slayn/arkaia/arkaia_ermite_01/aburame_commun/boucle_essaim.wav"
local SON_PIQURE = "slayn/arkaia/arkaia_ermite_01/aburame_commun/morsure.wav"
local SON_AILES = "slayn/arkaia/arkaia_ermite_01/aburame_commun/ailes_1.wav"

local PAR = {}          -- [joueur] = { n, par, purgeable, maj, ins = {}, os = {} }
AB.ParasitesClient = PAR
local PG                -- la purge en cours (plus bas), nil sinon
local CANAL             -- la purge par canal en cours chez soi (18/11 : une charge par seconde), nil sinon
local RAYON_VISEE = 90  -- pixels (1080p) autour du centre de l'ecran pour viser un insecte

-- ── LES INSECTES SUR LE CORPS ───────────────────────────────────────────
-- segments du corps : os de depart, os d'arrivee, rayon du membre (les insectes marchent a la surface)
local SEGMENTS = {
    { "ValveBiped.Bip01_Pelvis", "ValveBiped.Bip01_Spine2", 8.5 },
    { "ValveBiped.Bip01_Spine2", "ValveBiped.Bip01_Spine4", 9 },
    { "ValveBiped.Bip01_Spine4", "ValveBiped.Bip01_Neck1", 6.5 },
    { "ValveBiped.Bip01_Neck1", "ValveBiped.Bip01_Head1", 4 },
    { "ValveBiped.Bip01_L_UpperArm", "ValveBiped.Bip01_L_Forearm", 3.4 },
    { "ValveBiped.Bip01_L_Forearm", "ValveBiped.Bip01_L_Hand", 2.8 },
    { "ValveBiped.Bip01_R_UpperArm", "ValveBiped.Bip01_R_Forearm", 3.4 },
    { "ValveBiped.Bip01_R_Forearm", "ValveBiped.Bip01_R_Hand", 2.8 },
    { "ValveBiped.Bip01_L_Thigh", "ValveBiped.Bip01_L_Calf", 5 },
    { "ValveBiped.Bip01_L_Calf", "ValveBiped.Bip01_L_Foot", 3.8 },
    { "ValveBiped.Bip01_R_Thigh", "ValveBiped.Bip01_R_Calf", 5 },
    { "ValveBiped.Bip01_R_Calf", "ValveBiped.Bip01_R_Foot", 3.8 },
}
-- poids du tirage : le tronc et les cuisses portent plus d'insectes que les mains
local POIDS = { 3, 3, 1.5, 0.8, 1.4, 1, 1.4, 1, 2, 1.4, 2, 1.4 }
local POIDS_T = 0
for _, p in ipairs(POIDS) do POIDS_T = POIDS_T + p end
local function TirerSegment()
    local r = random() * POIDS_T
    for i, p in ipairs(POIDS) do
        r = r - p
        if r <= 0 then return i end
    end
    return 1
end

local INSECTES_PAR_CHARGE, INSECTES_MAX = 5, 110

local function NouvelInsecte(now, arrive)
    local i = { s = TirerSegment(), f = random(), a = random() * PI * 2, vf = (random() - 0.5) * 1.2,
        va = (random() - 0.5) * 2.4, taille = 1.8 + random() * 0.8, ph = random() * 8, change = now + random() * 1.5,
        saut = now + 3 + random() * 6, pique = -10 }
    -- il arrive en volant depuis l'air, un peu au-dessus et a cote
    if arrive then i.vol = { t0 = now, d = 0.45, ox = (random() - 0.5) * 90, oy = (random() - 0.5) * 90, oz = 40 + random() * 30 } end
    return i
end

-- os du joueur lus une fois par image
local ids = setmetatable({}, { __mode = "k" })
local function OsJoueur(ply, e)
    local mdl = ply:GetModel()
    local c = ids[ply]
    if not c or c.mdl ~= mdl then
        c = { mdl = mdl }
        for i, sg in ipairs(SEGMENTS) do c[i] = { ply:LookupBone(sg[1]), ply:LookupBone(sg[2]) } end
        ids[ply] = c
    end
    e.os = e.os or {}
    for i = 1, #SEGMENTS do
        local o = e.os[i]
        if not o then o = { a = Vector(), b = Vector(), ok = false } e.os[i] = o end
        local ia, ib = c[i][1], c[i][2]
        local ma, mb = ia and ply:GetBoneMatrix(ia), ib and ply:GetBoneMatrix(ib)
        o.ok = ma ~= nil and mb ~= nil
        if o.ok then o.a:Set(ma:GetTranslation()) o.b:Set(mb:GetTranslation()) end
    end
end

-- point a la surface du segment s (fraction f, angle a) -> P0 ; normale N0, axe D0
local P0, N0, D0, U0, W0 = Vector(), Vector(), Vector(), Vector(), Vector()
local function Surface(e, s, f, a)
    local o = e.os and e.os[s]
    if not o or not o.ok then return false end
    D0.x, D0.y, D0.z = o.b.x - o.a.x, o.b.y - o.a.y, o.b.z - o.a.z
    local l = D0:Length()
    if l < 0.01 then return false end
    D0:Mul(1 / l)
    U0.x, U0.y, U0.z = D0.y, -D0.x, 0
    if U0:LengthSqr() < 1e-4 then U0.x, U0.y, U0.z = 1, 0, 0 end
    U0:Normalize()
    W0.x = D0.y * U0.z - D0.z * U0.y
    W0.y = D0.z * U0.x - D0.x * U0.z
    W0.z = D0.x * U0.y - D0.y * U0.x
    local ca, sa = cos(a), sin(a)
    N0.x, N0.y, N0.z = U0.x * ca + W0.x * sa, U0.y * ca + W0.y * sa, U0.z * ca + W0.z * sa
    local r = SEGMENTS[s][3] + 0.8
    P0.x = o.a.x + D0.x * l * f + N0.x * r
    P0.y = o.a.y + D0.y * l * f + N0.y * r
    P0.z = o.a.z + D0.z * l * f + N0.z * r
    return true
end

-- les insectes d'un infeste vivent (une fois par image)
local function Animer(e, now, dt, moi)
    local voulu = min(max(0, e.n - (moi and PG and PG.arraches or 0)) * INSECTES_PAR_CHARGE, INSECTES_MAX)
    local pp = moi and ARK_CORPS_PP and ARK_CORPS_PP.Actif()
    local ins = e.ins
    local vivants = 0
    for _, i in ipairs(ins) do if not i.part then vivants = vivants + 1 end end
    -- arrivees (en volant, une par image au plus) et departs (ils s'envolent)
    if vivants < voulu then
        ins[#ins + 1] = NouvelInsecte(now, true)
    elseif vivants > voulu then
        for _, i in ipairs(ins) do if not i.part and not i.pince then i.part = now break end end
    end
    for k = #ins, 1, -1 do
        local i = ins[k]
        if i.part and now - i.part > 0.6 then
            table.remove(ins, k)
        elseif i.vol then
            if now - i.vol.t0 >= i.vol.d then i.vol = nil end
        else
            if pp and i.s == 4 then i.s, i.f = 2, random() end
            if now >= i.change then
                i.change = now + 0.6 + random() * 1.4
                i.vf = (random() - 0.5) * 1.4
                i.va = (random() - 0.5) * 3
            end
            -- il s'arrete pour piquer
            if now - i.pique > 0.45 and not i.pince then
                local lent = i.enfoui and 0.35 or 1
                i.f = i.f + i.vf * dt * 0.5 * lent
                i.a = i.a + i.va * dt * lent
                if i.f > 1 then i.f, i.vf = 1, -abs(i.vf) elseif i.f < 0 then i.f, i.vf = 0, abs(i.vf) end
            end
            if now >= i.saut and not i.part and not i.pince and not i.enfoui then
                -- il change de place en volant
                i.saut = now + 4 + random() * 7
                i.vol = { t0 = now, d = 0.35 + random() * 0.2, s = i.s, f = i.f, a = i.a }
                i.s, i.f, i.a = TirerSegment(), random(), random() * PI * 2
            end
        end
    end
end

-- ── RENDU DES INSECTES ──────────────────────────────────────────────────

local Q1, Q2, Q3, Q4, POS, H, S, DEP = Vector(), Vector(), Vector(), Vector(), Vector(), Vector(), Vector(), Vector()
local VR, VU = Vector(), Vector()
local function Quad(c, t, frame, lum)
    local u0, v0 = (frame % 4) * 0.25, floor(frame / 4) * 0.5
    local u1, v1 = u0 + 0.25, v0 + 0.5
    -- a la marche, la mouche est plus longue que large (ailes rabattues) ; en vol, ailes ouvertes
    local w = lum < 190 and t * 0.7 or t
    Q1.x, Q1.y, Q1.z = c.x - H.x * t - S.x * w, c.y - H.y * t - S.y * w, c.z - H.z * t - S.z * w
    Q2.x, Q2.y, Q2.z = c.x + H.x * t - S.x * w, c.y + H.y * t - S.y * w, c.z + H.z * t - S.z * w
    Q3.x, Q3.y, Q3.z = c.x + H.x * t + S.x * w, c.y + H.y * t + S.y * w, c.z + H.z * t + S.z * w
    Q4.x, Q4.y, Q4.z = c.x - H.x * t + S.x * w, c.y - H.y * t + S.y * w, c.z - H.z * t + S.z * w
    mesh.Position(Q1) mesh.TexCoord(0, u0, v1) mesh.Color(lum, lum, lum, 255) mesh.AdvanceVertex()
    mesh.Position(Q2) mesh.TexCoord(0, u1, v1) mesh.Color(lum, lum, lum, 255) mesh.AdvanceVertex()
    mesh.Position(Q3) mesh.TexCoord(0, u1, v0) mesh.Color(lum, lum, lum, 255) mesh.AdvanceVertex()
    mesh.Position(Q4) mesh.TexCoord(0, u0, v0) mesh.Color(lum, lum, lum, 255) mesh.AdvanceVertex()
end

local OEIL = Vector()
local function Visible(ply)
    if not IsValid(ply) or not ply:Alive() or ply:IsDormant() or ply:GetNoDraw() then return false end
    if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then return false end
    return OEIL:DistToSqr(ply:GetPos()) < 2200 * 2200
end

local piqures = {}      -- points rouges des piqures (monde)
local liste = {}
local calcule = -1
hook.Add("PostDrawOpaqueRenderables", "ArkAburame_Parasites", function(bDepth, bSky, ciel3d)
    if next(PAR) == nil or bDepth or ciel3d or (bSky and render.GetRenderTarget()) then return end
    local now = CurTime()
    local img = FrameNumber()
    local maj = calcule ~= img
    calcule = img
    OEIL:Set(EyePos())
    local lp = LocalPlayer()
    local n = 0
    for ply, e in pairs(PAR) do
        if e.ins and Visible(ply) then
            if maj then
                OsJoueur(ply, e)
                Animer(e, now, min(FrameTime(), 0.1), ply == lp)
            end
            n = n + 1
            liste[n] = ply
        end
    end
    if n == 0 then return end
    local total = 0
    for k = 1, n do total = total + #PAR[liste[k]].ins end
    if total == 0 then return end
    -- en vol, les insectes font face au regard (une seule lecture des angles de vue par image)
    local ea = EyeAngles()
    VR:Set(ea:Right())
    VU:Set(ea:Up())
    -- (purge) la visee se cherche ici, la ou les positions sont exactes
    local cxE, cyE = ScrW() * 0.5, ScrH() * 0.5
    local meilleur = (RAYON_VISEE * ScrH() / 1080) ^ 2
    local vise
    if PG then
        PG.oeil = PG.oeil or Vector()
        PG.oeil:Set(OEIL)
    end
    render.SetMaterial(MAT_INSECTE)
    mesh.Begin(MATERIAL_QUADS, total)
    for k = 1, n do
        local ply = liste[k]
        local e = PAR[ply]
        local suivi = PG ~= nil and ply == lp
        for _, i in ipairs(e.ins) do
            if Surface(e, i.s, i.f, i.a) then POS:Set(P0)
            else POS:Set(ply:WorldSpaceCenter()) N0.x, N0.y, N0.z = 0, 0, 1 D0.x, D0.y, D0.z = 1, 0, 0 end
            local enVol = false
            if i.vol then
                -- vol en arc d'une place a l'autre, ou arrivee depuis l'air
                local kv = Clamp((now - i.vol.t0) / i.vol.d, 0, 1)
                if i.vol.s and Surface(e, i.vol.s, i.vol.f, i.vol.a) then DEP:Set(P0)
                else DEP.x, DEP.y, DEP.z = POS.x + (i.vol.ox or 0), POS.y + (i.vol.oy or 0), POS.z + (i.vol.oz or 40) end
                local arc = (i.vol.s and 16 or 0) * sin(kv * PI)
                POS.x = DEP.x + (POS.x - DEP.x) * kv
                POS.y = DEP.y + (POS.y - DEP.y) * kv
                POS.z = DEP.z + (POS.z - DEP.z) * kv + arc
                enVol = true
            elseif i.part then
                local kp = (now - i.part) / 0.6
                POS.x, POS.y, POS.z = POS.x + N0.x * kp * 50, POS.y + N0.y * kp * 50, POS.z + N0.z * kp * 50 + kp * 40
                enVol = true
            end
            if enVol then
                H:Set(VR) S:Set(VU)
            else
                -- a plat sur la peau, la tete dans le sens de sa marche, deviee par sa rotation autour du membre
                local sg = i.vf >= 0 and 1 or -1
                local tx, ty, tz = N0.y * D0.z - N0.z * D0.y, N0.z * D0.x - N0.x * D0.z, N0.x * D0.y - N0.y * D0.x
                local m = Clamp(i.va * 0.4, -0.8, 0.8)
                H.x, H.y, H.z = D0.x * sg + tx * m, D0.y * sg + ty * m, D0.z * sg + tz * m
                H:Normalize()
                S.x = N0.y * H.z - N0.z * H.y
                S.y = N0.z * H.x - N0.x * H.z
                S.z = N0.x * H.y - N0.y * H.x
            end
            local lum, ailes = enVol and 200 or 150, enVol and 40 or 6
            if not enVol and i.enfoui then
                -- passe sous les vetements : un dos sombre au ras du tissu
                POS.x, POS.y, POS.z = POS.x - N0.x * 1.1, POS.y - N0.y * 1.1, POS.z - N0.z * 1.1
                lum = 70
            elseif not enVol and i.pince then
                -- pince : il se debat, souleve du tissu, ailes ouvertes
                local h = 1.6 + sin(now * 50) * 0.4
                POS.x, POS.y, POS.z = POS.x + N0.x * h, POS.y + N0.y * h, POS.z + N0.z * h
                lum, ailes = 195, 45
            end
            if suivi and not enVol then
                local sc = POS:ToScreen()
                i.wp = i.wp or Vector()
                i.wp:Set(POS)
                i.sx, i.sy = sc.x, sc.y
                i.vu = sc.visible and (OEIL.x - POS.x) * N0.x + (OEIL.y - POS.y) * N0.y + (OEIL.z - POS.z) * N0.z > 0
                if i.vu then
                    local d2 = (sc.x - cxE) ^ 2 + (sc.y - cyE) ^ 2
                    if d2 < meilleur then meilleur, vise = d2, i end
                end
            end
            local t = i.taille * (i.enfoui and 0.6 or 1)
            local pq = now - i.pique
            -- piqure : la mouche se tasse, un point rouge reste un instant
            if pq < 0.35 then t = t * (1 - 0.3 * sin(pq / 0.35 * PI)) end
            if i.point then
                i.point = nil
                piqures[#piqures + 1] = { x = POS.x, y = POS.y, z = POS.z, t0 = now }
            end
            if i.part then t = t * (1 - Clamp((now - i.part) / 0.6, 0, 1) * 0.3) end
            local frame = (floor(now * ailes + i.ph) % 4) * 2
            Quad(POS, t, frame, lum)
        end
    end
    mesh.End()
    if PG then
        local c = PG.pinceSur
        if c and c.vu and c.sx and (c.sx - cxE) ^ 2 + (c.sy - cyE) ^ 2 < (RAYON_VISEE * 1.6 * ScrH() / 1080) ^ 2 then
            vise = c
        end
        PG.vise = vise
    end
end)

-- un halo rouge large puis un coeur clair par-dessus (additif) : le point se voit de loin et en plein jour
local cP, cC, vP = Color(255, 20, 30), Color(255, 150, 140), Vector()
local DUREE_POINT = 0.8
hook.Add("PostDrawTranslucentRenderables", "ArkAburame_Parasites", function(bDepth, bSky)
    if bDepth or bSky or #piqures == 0 then return end
    local now = CurTime()
    render.SetMaterial(MAT_LUEUR)
    for k = #piqures, 1, -1 do
        local p = piqures[k]
        local a = 1 - (now - p.t0) / DUREE_POINT
        if a <= 0 then
            table.remove(piqures, k)
        else
            vP.x, vP.y, vP.z = p.x, p.y, p.z
            cP.a = 255 * a
            cC.a = 255 * a
            local s = 14 * (1.4 - a * 0.4)
            render.DrawSprite(vP, s, s, cP)
            render.DrawSprite(vP, s, s, cP)
            render.DrawSprite(vP, s * 0.4, s * 0.4, cC)
        end
    end
end)

-- ── ETAT, PIQURES, BOURDON ──────────────────────────────────────────────

local function Etat(v, n, par, purgeable, nettoie)
    local e = PAR[v]
    if v == LocalPlayer() and (n <= 0 or not nettoie) then CANAL = nil end
    -- il s'en arrache une poignee : le geste se voit chez tous
    if e and nettoie and n < e.n and v:Alive() then
        pcall(v.AnimRestartGesture, v, GESTURE_SLOT_CUSTOM, ACT_GMOD_GESTURE_ITEM_THROW, true)
        -- 23/12/2026 : surface.PlaySound jouait a plein volume chez tous ceux qui recoivent l'etat (tout le PVS), une fois par
        -- seconde. Chez soi : son direct ; pour les autres : sur le joueur, il s'eteint avec la distance.
        if v == LocalPlayer() then
            surface.PlaySound(SON_AILES)
        else
            sound.Play(SON_AILES, v:WorldSpaceCenter(), 60, 100, 0.6)
        end
    end
    if n <= 0 then
        if e then
            -- ils s'envolent tous
            for _, i in ipairs(e.ins) do i.part = i.part or CurTime() end
            e.n, e.purgeable = 0, false
            e.fin = CurTime() + 0.7
            if e.son then e.son:FadeOut(0.5) e.son = nil end
        end
        return
    end
    if not e then e = { ins = {}, n = 0 } PAR[v] = e end
    e.n, e.par, e.purgeable, e.maj, e.fin = n, par, purgeable, CurTime(), nil
    -- le bourdonnement colle a lui, plus fort quand ils sont nombreux
    local vol = Clamp(0.12 + n * 0.025, 0.12, 0.55)
    if not e.son then
        e.son = CreateSound(v, BOURDON)
        if e.son then e.son:SetSoundLevel(v == LocalPlayer() and 75 or 62) e.son:PlayEx(vol, 135) end
    else
        e.son:ChangeVolume(vol, 0.4)
    end
end

-- un etat qui n'est plus rediffuse (hors de portee, message perdu) s'eteint seul
timer.Create("ArkAburame_ParasitesTTL", 1, 0, function()
    local now = CurTime()
    for v, e in pairs(PAR) do
        if not IsValid(v) or (e.fin and now > e.fin) or (not e.fin and now - (e.maj or 0) > 5) then
            if e.son then e.son:Stop() end
            PAR[v] = nil
        end
    end
end)

local function Piqure(v, k)
    local e = PAR[v]
    if not e or #e.ins == 0 then return end
    local now = CurTime()
    for _ = 1, min(k, #e.ins) do
        local i = e.ins[random(1, #e.ins)]
        if not i.vol and not i.part then i.pique, i.point = now, true end
    end
    if v == LocalPlayer() then
        surface.PlaySound(SON_PIQURE)
        util.ScreenShake(EyePos(), 1.2, 12, 0.18, 30)
    end
end

-- ── LE LINCEUL ──────────────────────────────────────────────────────────

local HAUT = Vector(0, 0, 1)
-- des pieds a la tete : la couche grimpe dans cet ordre
local OS_MONTEE = { "ValveBiped.Bip01_L_Foot", "ValveBiped.Bip01_R_Foot", "ValveBiped.Bip01_L_Calf", "ValveBiped.Bip01_R_Calf",
    "ValveBiped.Bip01_L_Thigh", "ValveBiped.Bip01_R_Thigh", "ValveBiped.Bip01_Pelvis", "ValveBiped.Bip01_Spine",
    "ValveBiped.Bip01_L_Hand", "ValveBiped.Bip01_R_Hand", "ValveBiped.Bip01_Spine2", "ValveBiped.Bip01_L_Forearm",
    "ValveBiped.Bip01_R_Forearm", "ValveBiped.Bip01_Spine4", "ValveBiped.Bip01_L_UpperArm", "ValveBiped.Bip01_R_UpperArm",
    "ValveBiped.Bip01_Neck1", "ValveBiped.Bip01_Head1" }

local linceuls = {}       -- [victime] = { es = {...}, fin }
local animes = {}         -- parametres d'essaim animes

local function Borne(es, fin) if es then es.fin, es.dureeFin = fin, 0.7 end return es end
local function AnimerParam(es, cle, d, de, a)
    if es then animes[#animes + 1] = { es = es, cle = cle, t0 = CurTime(), d = d, de = de or 0, a = a or 1 } end
end

hook.Add("Think", "ArkAburame_ParasitesAnim", function()
    if #animes == 0 then return end
    local now = CurTime()
    for k = #animes, 1, -1 do
        local m = animes[k]
        local x = Clamp((now - m.t0) / m.d, 0, 1)
        x = x * x * (3 - 2 * x)
        if m.es and m.es.P then m.es.P[m.cle] = m.de + (m.a - m.de) * x end
        if x >= 1 then table.remove(animes, k) end
    end
end)

-- op 10 : la coulee, de Shino a la cible, au ras du sol
local function Coulee(lanceur, cible, trajet)
    local ES = ARK_ESSAIM
    if not ES or not IsValid(lanceur) or not IsValid(cible) then return end
    local o = lanceur:GetPos()
    local fin = CurTime() + trajet + 0.5
    -- le ruban epais : une seule traversee, la queue suit
    Borne(ES.Creer({ pos = o, ancre = lanceur, cible = cible, depart = o + HAUT * 30, grappes = 80, forme = "flot",
        params = { aller = true, defile = 1 / trajet, etalement = 0.55, largeur = 34, cambrure = 14, dz = 6, echelle = 0.42 },
        voile = 0.4, naissance = 0.05, eclats = 0.4, nerveux = 1.4 }), fin)
    -- et une nappe plus fine au sol, qui deborde du ruban
    Borne(ES.Creer({ pos = o, ancre = lanceur, cible = cible, depart = o + HAUT * 10, grappes = 40, forme = "flot", clair = true,
        params = { aller = true, defile = 1 / trajet, etalement = 0.75, largeur = 58, cambrure = 4, dz = 2, echelle = 0.3 },
        voile = 0, naissance = 0.1 }), fin)
    sound.Play(SON_AILES, o, 75, 90, 0.8)
end

-- op 11 : la couche grimpe des pieds a la tete et l'enferme : une masse serree qui epouse son corps (on devine
-- encore sa silhouette), de gros insectes qui rampent par-dessus, d'autres qui tombent et remontent
local function Envelopper(cible, montee, tenue)
    local ES = ARK_ESSAIM
    if not ES or not IsValid(cible) then return end
    local o = cible:GetPos()
    local fin = CurTime() + montee + tenue
    local l = { fin = fin, es = {} }
    linceuls[cible] = l
    local m = ES.Creer({ pos = o, ancre = cible, depart = o + HAUT * 4, grappes = 160, forme = "corps",
        params = { corps = cible, os = OS_MONTEE, montee = 0, epaisseur = 3.5, ramper = 1.1, echelle = 0.24 },
        voile = 0.22, naissance = 0.12, eclats = 0.45 })
    AnimerParam(m, "montee", montee)
    AnimerParam(m, "epaisseur", montee + tenue * 0.6, 3.5, 6)
    l.es[#l.es + 1] = Borne(m, fin + 0.15)
    local r = ES.Creer({ pos = o, ancre = cible, depart = o + HAUT * 4, grappes = 40, forme = "corps", clair = true,
        params = { corps = cible, os = OS_MONTEE, montee = 0, epaisseur = 7, ramper = 2, echelle = 0.24 }, voile = 0, naissance = 0.3 })
    AnimerParam(r, "montee", montee * 1.1)
    l.es[#l.es + 1] = Borne(r, fin + 0.15)
    timer.Simple(montee * 0.8, function()
        if not IsValid(cible) or linceuls[cible] ~= l then return end
        local c = cible:GetPos()
        l.es[#l.es + 1] = Borne(ES.Creer({ pos = c, ancre = cible, depart = c + HAUT * 40, grappes = 16, forme = "ruisselle",
            params = { corps = cible, chute = 90, cadence = 0.6, echelle = 0.18 }, voile = 0, naissance = 0.4 }), fin + 0.15)
        -- chez la victime seulement : sa propre vue envahie d'insectes en 3D, le bourdon, elle se debat (cl_effets)
        if cible == LocalPlayer() and AB.Assaut then AB.Assaut(cible, max(0.3, fin - CurTime()), true) end
    end)
end

-- op 12 : la coque se defait ; les insectes s'ouvrent en gerbe puis retombent sur lui (ils restent)
local function Eclater(cible)
    local l = linceuls[cible]
    linceuls[cible] = nil
    if l then for _, es in ipairs(l.es) do if es and es.Dissiper then es:Dissiper(0.5) end end end
    local ES = ARK_ESSAIM
    if not ES or not IsValid(cible) then return end
    local c = cible:GetPos()
    local g = ES.Creer({ pos = c, ancre = cible, depart = c + HAUT * 40, grappes = 44, forme = "nuage",
        params = { rayon = 30, haut = 40, aplati = 0.8, echelle = 0.3 }, voile = 0.3, naissance = 0.02, eclats = 0.8 })
    if g then
        g:Forme("nuage", { ancre = cible, rayon = 120, haut = 46, aplati = 0.6, echelle = 0.28 }, 0.3)
        timer.Simple(0.45, function()
            if g.Forme and IsValid(cible) then g:Forme("corps", { corps = cible, epaisseur = 4, ramper = 1.6, echelle = 0.22 }, 0.5) end
        end)
        Borne(g, CurTime() + 1.4)
    end
    sound.Play(SON_AILES, c, 80, 100, 1)
end

-- ── RESEAU ──────────────────────────────────────────────────────────────

local Purge = {}
net.Receive("ArkAburame_Parasites", function()
    local op = net.ReadUInt(4)
    if op == 1 then
        local v, n, par, purgeable, nettoie = net.ReadEntity(), net.ReadUInt(6), net.ReadEntity(), net.ReadBool(), net.ReadBool()
        -- 19/12/2026 : `nettoie` etait lu mais pas passe : la barre de purge par canal tombait au premier etat recu
        -- (~1 s) et le geste + le son d'arrachage ne se jouaient jamais (bug depuis le 18/11).
        if IsValid(v) then Etat(v, n, par, purgeable, nettoie) end
    elseif op == 2 then
        local v, k = net.ReadEntity(), net.ReadUInt(4)
        if IsValid(v) then Piqure(v, k) end
    elseif op == 3 then
        Purge.Accord(net.ReadUInt(5))
    elseif op == 4 then
        Purge.Refus(net.ReadUInt(3))
    elseif op == 5 then
        Purge.Interrompre()
    elseif op == 6 then
        Purge.Rappel(net.ReadUInt(7))
    elseif op == 7 then
        Purge.Canal(net.ReadFloat())
    elseif op == 10 then
        Coulee(net.ReadEntity(), net.ReadEntity(), net.ReadFloat())
    elseif op == 11 then
        Envelopper(net.ReadEntity(), net.ReadFloat(), net.ReadFloat())
    elseif op == 12 then
        Eclater(net.ReadEntity())
    end
end)

-- ── LA PURGE : S'EN DEBARRASSER SUR SON PROPRE CORPS ────────────────────
-- Loin du combat, l'infeste baisse les yeux sur lui-meme : premiere personne, son corps dessine
-- (ark_core/cam/cl_ark_corps_pp.lua). Ce sont les vrais insectes, sur ses bras, son torse, ses jambes. Il en VISE un,
-- le PINCE (clic gauche tenu : l'insecte se debat, souleve du tissu), puis l'ARRACHE d'un geste (un coup de souris
-- qui detourne le regard) : son bras part, l'insecte s'envole, ses voisins s'affolent et partent avec (une charge).
-- Lache trop tot, l'insecte pique (la vue sursaute, on perd un instant). Certains se sont glisses SOUS les
-- vetements : on n'en voit qu'un dos sombre qui palpite au ras du tissu ; un clic droit appuye dessus le fait sortir.
-- Il ne bouge plus pendant le geste ; un coup recu l'interrompt (serveur). Le temps est compte.
local DUREE_PURGE = 30
local PINCE = 0.15                 -- secondes de pincement avant de tenir l'insecte
local ARRACHE = math.cos(math.rad(8))    -- detourner le regard de plus de 8 degres l'arrache
local MOTIFS = { [1] = "Encore en plein combat", [2] = "Le maitre des insectes est trop pres",
    [3] = "Plus aucun insecte", [4] = "Impossible pour l'instant" }

local function Notifier(txt)
    if notification and notification.AddLegacy then notification.AddLegacy(txt, NOTIFY_GENERIC, 3) end
end

--- la touche des kikaichu (menu des touches) : l'infeste demande a les arracher ; un Aburame qui n'en porte pas
--- rappelle les siens (le serveur ne retire que ceux de celui qui demande)
local prochainRappel = 0
function AB.DemanderPurge()
    if PG then return end
    local lp = LocalPlayer()
    local e = PAR[lp]
    if e and e.n > 0 then
        net.Start("ArkAburame_Purge")
            net.WriteUInt(1, 2)
        net.SendToServer()
        return
    end
    if not IsValid(lp) or lp:GetNWString("Ark_Clan", "") ~= "Aburame" or CurTime() < prochainRappel then return end
    prochainRappel = CurTime() + 1
    net.Start("ArkAburame_Purge")
        net.WriteUInt(3, 2)
    net.SendToServer()
end

function AB.Infeste()
    local e = PAR[LocalPlayer()]
    return e ~= nil and e.n > 0
end

--- la touche se montre a l'infeste et aux Aburame (rappel)
function AB.ToucheKikaichu()
    local lp = LocalPlayer()
    return AB.Infeste() or (IsValid(lp) and lp:GetNWString("Ark_Clan", "") == "Aburame")
end

--- la purge en cours (nil sinon) : le pilote du labo et l'aide a l'ecran la lisent
function AB.PurgeEtat() return PG end

-- l'entree : la vraie souris, ou le pilote du labo (ARK_ABURAME_PURGE_PILOTE(PG) -> gauche, droit)
local function Entree()
    if ARK_ABURAME_PURGE_PILOTE then return ARK_ABURAME_PURGE_PILOTE(PG) end
    return input.IsMouseDown(MOUSE_LEFT), input.IsMouseDown(MOUSE_RIGHT)
end

local function Lacher(i)
    if i then i.pince = nil end
end

local function Terminer(interrompu)
    if not PG then return end
    local n = PG.arraches
    Lacher(PG.pinceSur)
    PG = nil
    net.Start("ArkAburame_Purge")
        net.WriteUInt(2, 2)
        net.WriteUInt(math.min(n, 31), 5)
    net.SendToServer()
    if interrompu then Notifier("Le combat reprend : ils restent")
    elseif n > 0 then Notifier(string.format("%d kikaichu arraches", n)) end
    ARK_QTE = ARK_QTE or {}
    ARK_QTE.EchapT = CurTime()
end

function Purge.Refus(m) Notifier(MOTIFS[m] or MOTIFS[4]) end
function Purge.Interrompre()
    Terminer(true)
    if CANAL then CANAL = nil Notifier("Interrompu : ils restent") end
end
--- (18/11) la purge par canal commence : une charge arrachee toutes les `rythme` secondes
function Purge.Canal(rythme)
    CANAL = { t0 = CurTime(), rythme = math.max(0.1, rythme) }
end
-- le rappel se voit (les insectes s'envolent) et s'entend : plus de notification (Slayn, 15/11/2026 : « trop moche »)
function Purge.Rappel(n)
    if n > 0 then surface.PlaySound(SON_AILES) end
end

function Purge.Accord(n)
    if PG or n <= 0 then return end
    local lp = LocalPlayer()
    PG = { total = n, arraches = 0, t0 = CurTime(), fin = CurTime() + DUREE_PURGE, gene = 0, pouls = 0 }
    -- la premiere personne s'impose le temps du geste (ark_core charge apres ce clan : inscrit ici, a l'usage)
    if ARK_CORPS_PP and ARK_CORPS_PP.Forcer then
        ARK_CORPS_PP.Forcer.aburame_purge = function() return PG ~= nil end
    end
    -- il baisse les yeux sur lui-meme
    local a = lp:EyeAngles()
    lp:SetEyeAngles(Angle(55, a.y, 0))
    -- un sur cinq est passe sous les vetements
    local e = PAR[lp]
    if e then
        for k, i in ipairs(e.ins) do
            if k % 5 == 0 and not i.part then i.enfoui = true end
        end
    end
    surface.PlaySound(SON_AILES)
end

-- le geste : pincer, tenir, arracher (ou se faire piquer), faire sortir ceux qui sont dessous
hook.Add("Think", "ArkAburame_Purge", function()
    if not PG then return end
    local lp = LocalPlayer()
    local now = CurTime()
    local e = PAR[lp]
    if now >= PG.fin or not IsValid(lp) or not lp:Alive() or not e or input.IsKeyDown(KEY_ESCAPE) then Terminer() return end
    local gauche, droit = Entree()
    local v = PG.vise
    local tenu = PG.tenu
    if tenu then
        if tenu.part or not gauche then
            -- lache trop tot : il pique, la vue sursaute
            PG.tenu = nil
            Lacher(tenu)
            PG.pinceSur = nil
            if not tenu.part then
                PG.gene = now + 0.7
                tenu.pique, tenu.point = now, true
                surface.PlaySound(SON_PIQURE)
                util.ScreenShake(EyePos(), 2, 14, 0.25, 30)
                local a = lp:EyeAngles()
                lp:SetEyeAngles(Angle(a.p - 4, a.y + math.Rand(-3, 3), 0))
            end
        elseif lp:GetAimVector():Dot(PG.regard) < ARRACHE then
            -- arrache d'un geste : il s'envole, ses voisins s'affolent (une charge part)
            PG.tenu = nil
            PG.pinceSur = nil
            tenu.pince = nil
            tenu.part = now
            PG.arraches = PG.arraches + 1
            surface.PlaySound(SON_AILES)
            pcall(lp.AnimRestartGesture, lp, GESTURE_SLOT_CUSTOM, ACT_GMOD_GESTURE_ITEM_THROW, true)
            if PG.arraches >= PG.total then
                PG.fin = math.min(PG.fin, now + 0.6)
            end
        end
    elseif gauche and v and not v.enfoui and not v.part and now >= PG.gene then
        -- pincer celui qu'on vise ; il faut le tenir un instant
        if PG.pinceSur ~= v then
            Lacher(PG.pinceSur)
            PG.pinceSur, PG.pinceT = v, now
            v.pince = true
        elseif now - PG.pinceT >= PINCE then
            PG.tenu = v
            PG.regard = lp:GetAimVector()
        end
    elseif PG.pinceSur then
        Lacher(PG.pinceSur)
        PG.pinceSur = nil
    end
    -- clic droit appuye sur un dos qui palpite : il ressort
    if droit and not PG.droitAvant and v and v.enfoui then
        v.enfoui = nil
        v.pique = now
        surface.PlaySound(SON_AILES)
    end
    PG.droitAvant = droit
    -- ceux qui sont dessous palpitent et piquent par moments (un point rouge les trahit)
    if now >= PG.pouls then
        PG.pouls = now + 0.9
        local caches = {}
        for _, i in ipairs(e.ins) do if i.enfoui and not i.part then caches[#caches + 1] = i end end
        local i = caches[random(1, math.max(1, #caches))]
        if i then i.pique, i.point = now, true end
    end
end)

-- il ne bouge plus, ne frappe plus : la souris sert au regard, ses boutons au geste
hook.Add("CreateMove", "ArkAburame_Purge", function(cmd)
    if not PG then return end
    cmd:ClearMovement()
    cmd:ClearButtons()
end)

-- un QTE ouvert doit se lire : les effets d'ecran infliges attendent sa fermeture (ARK_QTE.IsActive)
ARK_QTE = ARK_QTE or {}
ARK_QTE.Externes = ARK_QTE.Externes or {}
ARK_QTE.Externes.aburame_purge = function() return PG ~= nil end

-- ce qu'il faut savoir pendant le geste : la visee au centre, une ligne d'aide, le compte, le temps
local C_TEXTE, C_AIDE, C_OR, C_VIOLET, C_ROUGE, C_FOND = Color(240, 236, 228), Color(215, 208, 225, 230),
    Color(232, 196, 120), Color(196, 150, 255), Color(255, 120, 120), Color(20, 16, 28, 200)
hook.Add("HUDPaint", "ArkAburame_PurgeGeste", function()
    if not PG then return end
    local now = CurTime()
    local w, h = ScrW(), ScrH()
    local S = h / 1080
    local cx, cy = w * 0.5, h * 0.5
    local v = PG.vise
    -- la visee : un petit cercle, dore sur un insecte, violet sur un dos cache ; le pincement le referme
    local col = (v and (v.enfoui and C_VIOLET or C_OR)) or C_AIDE
    local r = 11 * S
    if PG.pinceSur and not PG.tenu then r = r * (1 - 0.45 * Clamp((now - PG.pinceT) / PINCE, 0, 1)) end
    if PG.tenu then r = 5 * S col = C_OR end
    surface.DrawCircle(cx, cy, r, col.r, col.g, col.b, 230)
    surface.DrawCircle(cx, cy, r + 1, 0, 0, 0, 90)
    -- la ligne d'aide
    local aide
    if PG.tenu then aide = "Arrachez-le d'un geste (detournez le regard)"
    elseif v and v.enfoui then aide = "Clic droit : le faire sortir"
    else aide = "Visez un kikaichu  ·  clic gauche tenu pour le pincer" end
    draw.SimpleText(aide, "ArkUI_Small", cx, h * 0.74, C_TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    if now < PG.gene then
        draw.SimpleText("Il vous a pique !", "ArkUI_Small", cx, h * 0.78, C_ROUGE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    -- le compte et le temps
    draw.SimpleText(string.format("%d / %d", PG.arraches, PG.total), "ArkUI_H2", cx, h * 0.9, C_OR, TEXT_ALIGN_CENTER,
        TEXT_ALIGN_CENTER)
    local k = Clamp((PG.fin - now) / DUREE_PURGE, 0, 1)
    local bw = w * 0.22
    surface.SetDrawColor(C_FOND)
    surface.DrawRect(cx - bw / 2, h * 0.935, bw, 4 * S)
    surface.SetDrawColor(C_OR)
    surface.DrawRect(cx - bw / 2, h * 0.935, bw * k, 4 * S)
end)

-- ── L'AIDE A L'ECRAN DE L'INFESTE ───────────────────────────────────────
local C_AIDE1, C_AIDE2 = Color(220, 205, 240, 230), Color(180, 170, 195, 200)
local function NomTouche()
    local code = Ark_GetKeyCodeForAction and Ark_GetKeyCodeForAction("aburame_purger")
    local nom = code and code > 0 and input.GetKeyName(code)
    return nom and string.upper(nom) or "U"
end
hook.Add("HUDPaint", "ArkAburame_ParasitesAide", function()
    if next(PAR) == nil then return end   -- 19/12/2026 : aucun parasite nulle part, rien a dire
    local lp = LocalPlayer()
    local e = IsValid(lp) and PAR[lp]
    -- l'Aburame dont des kikaichu sont sur quelqu'un : la touche pour les rappeler (15/11 au soir : toujours montree)
    if (not e or e.n <= 0) and IsValid(lp) and lp:Alive() and not PG then
        local n = 0
        for v, ep in pairs(PAR) do
            if IsValid(v) and ep.par == lp and (ep.n or 0) > 0 then n = n + 1 end
        end
        if n > 0 then
            draw.SimpleText(string.format("[%s] Rappeler vos kikaichu (%d)", NomTouche(), n), "ArkUI_Small", ScrW() * 0.5,
                ScrH() * 0.8, C_AIDE1, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        return
    end
    if not e or e.n <= 0 or PG or not lp:Alive() then return end
    if ARK_QTE and ARK_QTE.IsActive and ARK_QTE.IsActive() then return end
    local y = ScrH() * 0.8
    -- 18/11 : il se les arrache un a un ; un coup ou une attaque l'arrete
    if CANAL then
        draw.SimpleText(string.format("Vous arrachez les kikaichu : %d restants  ·  un coup ou une attaque vous arrete", e.n),
            "ArkUI_Small", ScrW() * 0.5, y, C_AIDE1, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        local k = ((CurTime() - CANAL.t0) % CANAL.rythme) / CANAL.rythme
        local bw, S = ScrW() * 0.14, ScrH() / 1080
        surface.SetDrawColor(20, 16, 28, 200)
        surface.DrawRect(ScrW() * 0.5 - bw / 2, y + 16 * S, bw, 3 * S)
        surface.SetDrawColor(C_AIDE1)
        surface.DrawRect(ScrW() * 0.5 - bw / 2, y + 16 * S, bw * k, 3 * S)
        return
    end
    -- 15/11 au soir : la touche les enleve tous d'un coup, hors combat (3 s sans coup echange)
    if e.purgeable then
        draw.SimpleText(string.format("[%s] Enlever les kikaichu (%d)", NomTouche(), e.n), "ArkUI_Small", ScrW() * 0.5, y, C_AIDE1,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    else
        draw.SimpleText(string.format("Kikaichu sur vous : %d  ·  4 s hors combat pour les enlever", e.n), "ArkUI_Small", ScrW() * 0.5, y, C_AIDE2,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end)

