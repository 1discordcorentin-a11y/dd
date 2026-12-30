-- oink.industries
-- lua source: addons/ark_festival/lua/ark_festival/cl_fete.lua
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

-- L'illumination du grand sapin et le feu d'artifice, chez le joueur.
--
-- Deux crochets, posés au début d'un spectacle et retirés à sa fin. Les étincelles sont confiées au
-- moteur (ParticleEmitter) : Lua ne les touche plus après leur naissance. Loin de la place, rien.

if not CLIENT then return end

local F = ARK_FESTIVAL
local DUREE = F.FETE

local LOIN  = 9000                   -- au-delà, on ne joue pas le spectacle
local ETOILE = 14                    -- l'instant de l'étoile dans la musique
local SON   = "slayn/arkaia/arkaia_festival/"
local ETINCELLE = "slayn/arkaia/arkaia_festival/etincelle"

local Mat                            -- la matière d'une étincelle, chargée au premier spectacle
local em                             -- l'émetteur du moment
local sapin, feu                     -- les spectacles en cours
local Emettre

local function Quantite(n)           -- « Ultra extrême » : moitié moins d'étincelles
    local cv = GetConVar("ark_ultra_extreme")
    return cv and cv:GetBool() and math.ceil(n / 2) or n
end

-- ── Les ampoules du modèle, baissées ou remontées ───────────────────────────

-- Les guirlandes de la place partagent ces matières : elles s'éteignent et s'embrasent avec le sapin.
local TEINTES = {}
for _, r in ipairs({ "slayn/arkaia/arkaia_fete/fete_", "slayn/arkaia/arkaia_fete/fete_sapin_" }) do
    TEINTES[#TEINTES + 1] = { r .. "ampoule", "$color2", 0.07 }
    TEINTES[#TEINTES + 1] = { r .. "halo", "$color2", 0 }
    TEINTES[#TEINTES + 1] = { r .. "etoile", "$selfillumtint", 0.02 }
end
-- Le sapin immense : petites lumières des branches, lanternes et temari, étoile dorée. Ces deux-là gardent leur
-- couleur de jour : on coupe leur lumière propre, jamais la matière.
TEINTES[#TEINTES + 1] = { "slayn/arkaia/arkaia_fete/fete_sapin_lueurs", "$color2", 0 }
TEINTES[#TEINTES + 1] = { "slayn/arkaia/arkaia_fete/fete_sapin_decor", "$selfillumtint", 0 }
TEINTES[#TEINTES + 1] = { "slayn/arkaia/arkaia_fete/fete_sapin_etoile_or", "$selfillumtint", 0 }
local clarte = 1

local function Clarte(k)
    if k == clarte then return end
    clarte = k
    for _, t in ipairs(TEINTES) do
        if t.mat == nil then
            local m = Material(t[1])
            t.mat = not m:IsError() and m or false
            t.plein = t.mat and t.mat:GetVector(t[2]) or Vector(1, 1, 1)
        end
        if t.mat then t.mat:SetVector(t[2], t.plein * Lerp(k, t[3], 1)) end
    end
end

local function GlisserClarte(vers, duree)
    local de, t0 = clarte, RealTime()
    hook.Add("Think", "ARK_Fest_Clarte", function()
        local k = math.min((RealTime() - t0) / duree, 1)
        Clarte(Lerp(k, de, vers))
        if k >= 1 then hook.Remove("Think", "ARK_Fest_Clarte") end
    end)
end

-- ── Étincelles ──────────────────────────────────────────────────────────────

--- Une étincelle : place, élan, couleur, vie, taille, longueur de traîne, pesanteur, frein de l'air.
local function Etincelle(pos, vel, c, vie, taille, long, g, air)
    local p = em and em:Add(ETINCELLE, pos)
    if not p then return end
    p:SetVelocity(vel)
    p:SetColor(c.r, c.g, c.b)
    p:SetDieTime(vie)
    p:SetStartAlpha(255)
    p:SetEndAlpha(120)               -- elle rapetisse plus qu'elle ne pâlit : vive jusqu'au bout
    p:SetStartSize(taille)
    p:SetEndSize(taille * 0.25)
    if long > 0 then
        p:SetStartLength(long)
        p:SetEndLength(long * 0.25)
    end
    p:SetGravity(Vector(0, 0, -g))
    p:SetAirResistance(air)
    p:SetLighting(false)
end

local function Entendre(nom, pos, niveau, haut, vol)
    local d = EyePos():Distance(pos)
    timer.Simple(d / 13500, function() sound.Play(SON .. nom .. ".wav", pos, niveau, haut, vol) end)   -- le son met son temps
end

-- ── L'illumination ──────────────────────────────────────────────────────────

local OR_CHAUD, BLANC, GLACE = Color(255, 186, 92), Color(255, 240, 214), Color(150, 214, 255)
local couleur = Color(255, 255, 255)
local lieu = Vector()

local function FinSapin()
    if not sapin then return end
    if IsValid(sapin.canal) then sapin.canal:Stop() end
    sapin = nil
    hook.Remove("PostDrawTranslucentRenderables", "ARK_Fest_Sapin")
    Emettre()
end

--- Le sapin de la map, reconnu à sa hauteur : ses ampoules, l'échelle qui les pose sur lui (`e`) et la
--- grosseur des lueurs (`g`, selon l'écart entre deux ampoules).
local function Reconnaitre(haut)
    local le, mieux
    for _, a in ipairs(F.SAPINS) do
        local ecart = math.abs(math.log(haut / a.haut))
        if not mieux or ecart < mieux then le, mieux = a, ecart end
    end
    local e = haut / le.haut
    return le, e, e * le.pas / F.SAPINS[1].pas
end

--- D'où l'on voit et entend le spectacle : un sapin plus grand se regarde de plus loin.
local function Portee(base, ech) return base * math.Clamp(ech, 1, 2) end

local function Volume(s)
    local O = ARK_OST or {}
    if O.OptOut then return 0 end
    return (O.LocalVolume or 1) * math.Clamp(math.Remap(EyePos():Distance(s.pos), Portee(1300, s.ech), Portee(5200, s.ech), 1, 0), 0, 1)
end

--- Où en est la lumière sur la guirlande, en ampoules (la musique la porte : elle part lentement).
local function Front(s, t)
    local k = math.Clamp(t / ETOILE, 0, 1)
    return s.nb * (0.35 * k + 0.65 * k * k)
end

local function Place(s, i)
    local A, o, e = s.arbre.a, s.pos, s.e
    local a = math.Clamp(math.floor(i), 1, s.nb)
    local b, k = math.min(a + 1, s.nb), i - a
    a, b = a * 3, b * 3
    lieu:SetUnpacked(o.x + Lerp(k, A[a - 2], A[b - 2]) * e, o.y + Lerp(k, A[a - 1], A[b - 1]) * e, o.z + Lerp(k, A[a], A[b]) * e)
    return lieu
end

local function DessinerSapin(profondeur, ciel)
    local s = sapin
    if not s or profondeur or ciel then return end
    local o, e, g, A = s.pos, s.e, s.g, s.arbre.a
    if EyePos():DistToSqr(o) > Portee(6000, s.ech) ^ 2 then return end
    local t = CurTime() - s.t0
    if t < 0 then return end
    local fin = math.Clamp((DUREE.SAPIN - t) / 3.5, 0, 1)            -- mes lueurs s'effacent derrière celles du modèle
    local eclat = t > ETOILE and math.exp(-(t - ETOILE) * 1.5) or 0
    local front = Front(s, t)
    render.SetMaterial(Mat)
    for i = 1, math.min(math.floor(front), s.nb) do
        local neuf = math.Clamp(1 - (front - i) / 7, 0, 1)
        local bat = 0.86 + 0.14 * math.sin(t * 5 + i * 1.7)
        local k = fin * bat
        couleur:SetUnpacked(255 * k, math.min(OR_CHAUD.g * k + 60 * neuf, 255), math.min(OR_CHAUD.b * k + 110 * neuf, 255), 255)
        local j = i * 3
        lieu:SetUnpacked(o.x + A[j - 2] * e, o.y + A[j - 1] * e, o.z + A[j] * e)
        local d = (78 + 70 * neuf + 60 * eclat) * g
        render.DrawSprite(lieu, d, d, couleur)
    end
    if t < ETOILE then
        local p = Place(s, math.max(front, 1))
        render.DrawSprite(p, 190 * g, 190 * g, BLANC)
        render.DrawSprite(p, 480 * g, 480 * g, OR_CHAUD)
    else
        lieu:SetUnpacked(o.x, o.y, o.z + s.arbre.etoile * e)
        local k = math.min((t - ETOILE) * 9, 1) * fin
        couleur:SetUnpacked(255 * k, 214 * k, 140 * k, 255)
        local d = (420 + 1500 * eclat) * (1 + s.ech) / 2              -- on ne recule pas pour un sapin plus grand : éclat retenu
        render.DrawSprite(lieu, d, d, couleur)
        render.DrawSprite(lieu, d * 2.6, d * 0.16, couleur)          -- l'éclair couché de l'étoile
        render.DrawSprite(lieu, d * 0.12, d * 1.5, couleur)
    end
end

local function PenserSapin(now)
    local s = sapin
    local t, e, g = now - s.t0, s.ech, s.g
    if t > DUREE.SAPIN then FinSapin() return end
    if IsValid(s.canal) and RealTime() > (s.vol or 0) then
        s.vol = RealTime() + 0.2
        s.canal:SetVolume(Volume(s))
    end
    if t < 0 or EyePos():DistToSqr(s.pos) > Portee(6000, e) ^ 2 then return end
    if t < ETOILE then
        if now < (s.semer or 0) then return end
        s.semer = now + 0.03
        local p = Place(s, math.max(Front(s, t), 1))
        for _ = 1, Quantite(3) do
            Etincelle(p + VectorRand(-12, 12) * g, VectorRand(-55, 55) * g, math.random() < 0.3 and BLANC or OR_CHAUD,
                math.Rand(1.2, 2.6), math.Rand(9, 20) * g, 0, 80 * g, 40)
        end
        return
    end
    if not s.etoile then
        s.etoile = true
        GlisserClarte(1, 0.5)
        local h = s.pos + Vector(0, 0, s.arbre.etoile * s.e)
        for _ = 1, Quantite(150) do                                   -- l'étoile s'ouvre, puis retombe le long du sapin
            local a = math.Rand(0, math.pi * 2)
            local v = Vector(math.cos(a), math.sin(a), 0) * math.Rand(120, 620)
            v.z = math.Rand(-60, 420)
            Etincelle(h, v * e, math.random() < 0.25 and BLANC or OR_CHAUD, math.Rand(2.4, 4.6), math.Rand(14, 26) * e,
                math.Rand(50, 110) * e, 200 * e, 70)
        end
    end
    if now < (s.semer or 0) or t > DUREE.SAPIN - 2 then return end
    s.semer = now + 0.06                                              -- une poudre claire descend autour des branches
    for _ = 1, s.nb > 300 and 2 or 1 do
        local p = Place(s, math.Rand(1, s.nb)) - s.pos
        local r = math.Rand(1.04, 1.22)
        p:SetUnpacked(s.pos.x + p.x * r, s.pos.y + p.y * r, s.pos.z + p.z + math.Rand(-40, 40) * g)
        Etincelle(p, VectorRand(-12, 12) * g, math.random() < 0.5 and GLACE or BLANC, math.Rand(1.6, 2.8), math.Rand(8, 16) * g, 0, 34 * g, 10)
    end
end

-- ── Le feu d'artifice ───────────────────────────────────────────────────────

local TEINTE = { Color(255, 190, 92), Color(150, 214, 255), Color(255, 74, 62), Color(255, 246, 226), Color(104, 236, 150), Color(206, 130, 255) }
local MONTEE = 1.25                  -- la durée du son de départ

--- Les fusées, dans l'ordre. La même graine donne le même ciel à tout le monde. `plus` : ce que le sapin
--- dépasse du premier, pour que le bouquet reste au-dessus de sa cime.
local function Composer(graine, n, plus)
    local e = graine
    local function Au(a, b) e = (e * 1103 + 12345) % 65536 return a + (b - a) * e / 65535 end
    local L = {}
    local function Fusee(t, ou, genre, c, h)
        ou = (ou - 1) % n + 1
        L[#L + 1] = { t = t, ou = ou, genre = genre, c = c, c2 = math.floor(Au(1, 6.99)), h = (h or Au(1700, 2300)) + (ou < n and plus or 0),
            dx = Au(-190, 190), dy = Au(-190, 190) }
    end
    local sol = math.max(n - 1, 1)                                    -- le dernier point : au-dessus du sapin
    for i = 1, 3 do Fusee((i - 1) * 1.5, i * 2 - 1, "boule", i == 2 and 2 or 1) end
    for i = 0, 8 do
        local t = 5 + i * 1.15
        local genre = ({ "boule", "anneau", "palme" })[i % 3 + 1]
        Fusee(t, i % sol + 1, genre, math.floor(Au(1, 6.99)))
        if i % 2 == 1 then Fusee(t + 0.35, (i + 2) % sol + 1, "boule", math.floor(Au(1, 6.99))) end
    end
    for i = 0, 3 do Fusee(16 + i * 0.9, i * 2 % sol + 1, "saule", 1, Au(2200, 2500)) end
    for i = 0, 11 do Fusee(21 + i * 0.27, i * 3 % sol + 1, i % 4 == 3 and "anneau" or "boule", i % 2 == 0 and 1 or math.floor(Au(2, 5.99))) end
    Fusee(25, n, "saule", 1, 1300)
    Fusee(25.1, n, "boule", 4, 1300)
    table.sort(L, function(a, b) return a.t < b.t end)
    return L
end

local function Sphere()              -- direction au hasard, répartie sur la sphère
    local z, a = math.Rand(-1, 1), math.Rand(0, math.pi * 2)
    local r = math.sqrt(1 - z * z)
    return Vector(math.cos(a) * r, math.sin(a) * r, z)
end

-- Vues de la place, les fusées éclatent à deux ou trois mille unités : tout est taillé pour cette distance.
local OUVRIR = {
    boule = function(p, c, c2)
        for i = 1, Quantite(96) do
            Etincelle(p, Sphere() * math.Rand(2500, 2800), c, math.Rand(1.8, 2.7), 84, 420, 190, 170)
            if i % 3 == 0 then Etincelle(p, Sphere() * math.Rand(850, 1200), c2, math.Rand(1.4, 2.1), 74, 170, 150, 150) end
        end
    end,
    anneau = function(p, c, c2)
        local u = Sphere()
        local v = u:Cross(math.abs(u.z) < 0.8 and vector_up or Vector(1, 0, 0)):GetNormalized()
        local w = u:Cross(v)
        local n = Quantite(60)
        for i = 1, n do
            local a = i / n * math.pi * 2
            Etincelle(p, (v * math.cos(a) + w * math.sin(a)) * 2550, c, math.Rand(1.9, 2.4), 92, 190, 130, 160)
        end
        for _ = 1, Quantite(44) do Etincelle(p, Sphere() * math.Rand(700, 1000), c2, math.Rand(1.5, 2.1), 76, 120, 140, 140) end
    end,
    palme = function(p, c)
        for _ = 1, 14 do
            local d = Sphere()
            d.z = math.abs(d.z) * 0.9 + 0.1
            local n = Quantite(10)
            for k = 1, n do
                Etincelle(p, d * (2700 - k * 1500 / n), c, 1.8 + k * 0.1, 94 - k * 4, 460, 320, 140)
            end
        end
    end,
    saule = function(p, c)
        for _ = 1, Quantite(130) do
            local v = Sphere() * math.Rand(1500, 2200)
            v.z = v.z * 0.75 + 260
            Etincelle(p, v, math.random() < 0.18 and BLANC or c, math.Rand(3.2, 4.8), 72, 620, 330, 110)
        end
    end,
}

local function FinFeu()
    if not feu then return end
    feu = nil
    Emettre()
end

local function PenserFeu(now)
    local f = feu
    local t = now - f.t0
    if t > DUREE.ARTIFICE then FinFeu() return end
    while f.L[f.i] and f.L[f.i].t <= t do
        local s = f.L[f.i]
        f.i = f.i + 1
        s.bas = f.pts[s.ou]
        if t - s.t < 0.6 and s.bas and EyePos():DistToSqr(s.bas) < f.loin then
            s.haut = s.bas + Vector(s.dx, s.dy, s.h)
            local de, tr = s.bas, nil
            for _ = 1, 2 do                                           -- un objet suspendu ne plafonne pas la fusée, le ciel si
                tr = util.TraceLine({ start = de, endpos = s.haut + Vector(0, 0, 400), mask = MASK_SOLID_BRUSHONLY })
                if not tr.Hit or tr.HitSky then break end
                de = tr.HitPos + Vector(0, 0, 200)
            end
            if tr.HitSky then s.haut.z = math.max(tr.HitPos.z - 400, s.bas.z + 600) end
            f.vol[#f.vol + 1] = s
            Entendre("artifice_depart_" .. (f.i % 2 + 1), s.bas, 92, math.random(94, 108), 0.7)
        end
    end
    for i = #f.vol, 1, -1 do
        local s = f.vol[i]
        local k = (t - s.t) / MONTEE
        if k >= 1 then
            table.remove(f.vol, i)
            OUVRIR[s.genre](s.haut, TEINTE[s.c], TEINTE[s.c2])
            local p = em and em:Add(ETINCELLE, s.haut)                -- l'éclair de l'ouverture
            if p then
                local c = TEINTE[s.c]
                p:SetColor(c.r, c.g, c.b)
                p:SetDieTime(0.32)
                p:SetStartAlpha(255)
                p:SetEndAlpha(0)
                p:SetStartSize(1500)
                p:SetEndSize(500)
            end
            Entendre("artifice_eclat_" .. (i + f.i) % 3 + 1, s.haut, 105, math.random(90, 110), 1)
            if s.genre == "saule" or s.c2 % 3 == 0 then Entendre("artifice_crepite", s.haut, 95, math.random(94, 106), 0.7) end
        elseif now >= (s.semer or 0) then
            s.semer = now + 0.02
            local m = 1 - (1 - k) * (1 - k)                           -- elle monte vite puis s'essouffle
            local p = LerpVector(m, s.bas, s.haut)
            Etincelle(p, VectorRand(-30, 30), OR_CHAUD, math.Rand(0.5, 0.95), 30, 0, 70, 20)
            Etincelle(p, (s.haut - s.bas) * (1 - k) * 0.4, BLANC, 0.1, 40, 110, 0, 0)
        end
    end
end

-- ── Le chef d'orchestre ─────────────────────────────────────────────────────

--- Pose ou retire l'émetteur et le battement selon ce qui joue encore.
function Emettre(pos)
    if sapin or feu then
        Mat = Mat or Material(ETINCELLE)
        if not em then
            em = ParticleEmitter(pos or EyePos(), false)
            if em then em:SetNearClip(24, 60) end
        end
        hook.Add("Think", "ARK_Fest_Fete", function()
            local now = CurTime()
            if sapin then PenserSapin(now) end
            if feu then PenserFeu(now) end
        end)
        return
    end
    hook.Remove("Think", "ARK_Fest_Fete")
    if em then em:Finish() em = nil end
end

net.Receive(F.NET.FETE, function()
    local genre = net.ReadUInt(2)
    if genre == 0 then
        local oui = net.ReadBool()
        if sapin then FinSapin() end
        GlisserClarte(oui and 1 or 0, 1.4)
    elseif genre == 1 then
        FinSapin()
        local s = { pos = net.ReadVector(), haut = net.ReadUInt(14), t0 = net.ReadFloat() }
        s.ech = s.haut / F.SAPIN
        s.arbre, s.e, s.g = Reconnaitre(s.haut)
        s.nb = #s.arbre.a / 3
        if EyePos():DistToSqr(s.pos) > Portee(LOIN, s.ech) ^ 2 then GlisserClarte(1, 0.5) return end
        sapin = s
        hook.Remove("Think", "ARK_Fest_Clarte")
        Clarte(0)
        Emettre(s.pos)
        hook.Add("PostDrawTranslucentRenderables", "ARK_Fest_Sapin", DessinerSapin)
        sound.PlayFile("sound/" .. SON .. "sapin_musique.ogg", "noplay", function(canal)
            if not IsValid(canal) then return end
            if sapin ~= s then canal:Stop() return end
            s.canal = canal
            canal:SetVolume(Volume(s))
            canal:Play()
        end)
    elseif genre == 2 then
        FinFeu()
        local haut = net.ReadUInt(14)
        local f = { t0 = net.ReadFloat(), i = 1, vol = {}, pts = {} }
        local graine = net.ReadUInt(16)
        for i = 1, net.ReadUInt(4) do f.pts[i] = net.ReadVector() end
        f.loin = Portee(LOIN, haut / F.SAPIN) ^ 2
        if not f.pts[1] or EyePos():DistToSqr(f.pts[1]) > f.loin then return end
        f.L = Composer(graine, #f.pts, math.max(haut - F.SAPIN, 0))
        for _, n in ipairs({ "depart_1", "depart_2", "eclat_1", "eclat_2", "eclat_3", "crepite" }) do
            util.PrecacheSound(SON .. "artifice_" .. n .. ".wav")      -- lus avant la première fusée
        end
        feu = f
        Emettre(f.pts[1])
    else
        FinSapin()
        FinFeu()
        GlisserClarte(1, 0.5)
    end
end)

