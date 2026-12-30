-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_inkuton_enfants.lua
--[[
    INKUTON : MEIYUN & MEIYIN — rendu (client). Logique et config : autorun/sub_inkuton_enfants.lua.
    DA d'Enketsu (kenjutsu/lames_ailees) : encre noire, papier blanc, traits a contour, rien d'autre.

    - Sortie : l'enfant (la creature de l'arme, son vrai modele) quitte Tosen et vole au-dessus de la zone ; l'arme
      ne le dessine plus (E.Absente, lu par cl_lames_ailees.lua). Trois jets d'encre partent de sa lame et
      s'engouffrent dans sa gueule : il se gorge par gorgees, tremble.
    - Eclosion : il eclate a sa taille geante dans une gerbe d'encre ; a l'ecran des joueurs proches, l'image se fige
      en lavis (Meiyun) ou flashe en papier (Meiyin) et le kanji 引 / 護 est tamponne.
    - Meiyun : gueule ouverte, gouttes et traits avales, sceau-tourbillon au sol ; chaque ennemi attire est relie a
      la gueule par un fil d'encre, une tache eclate a chaque tick ; quand un ennemi arrive au centre, il claque des
      dents (la camera tremble).
    - Meiyin : ailes rabattues en dome, sceau de papier et ondes au sol, petales de prunier ; chaque soin fait tomber
      un petale sur l'allie, qui s'illumine, et elle tourne la tete vers lui ; un coup de pinceau chasse l'ennemi.
    - Retour : il rapetisse et revient sur l'arme ; les taches (Meiyun) ou les petales (Meiyin) restent au sol.
]]
local E = ARK_INKUTON_ENFANTS
if not E then return end
local DOS = "slayn/arkaia/arkaia_inkuton_enfants/"
local SH = "slayn/arkaia/arkaia_inkuton_shomei/"     -- encre commune avec le Shomei Massatsu (meme DA)

local function Sprite(chemin, additif, alias)
    local p = { ["$basetexture"] = chemin, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$nocull"] = 1 }
    if additif then p["$additive"] = 1 else p["$translucent"] = 1 end
    return CreateMaterial("ark_enfants_" .. alias, "UnlitGeneric", p)
end
local M = {
    trait = Sprite(SH .. "encre_trait", false, "trait"),
    papier_trait = Sprite(SH .. "encre_trait_halo", false, "papier_trait"),
    goutte = { Sprite(SH .. "goutte_1", false, "goutte1"), Sprite(SH .. "goutte_2", false, "goutte2"),
               Sprite(SH .. "goutte_3", false, "goutte3") },
    brume = Sprite(SH .. "goutte_4", false, "brume"),
    tache = Sprite(SH .. "tache", false, "tache"),
    lueur = Sprite(SH .. "lueur", true, "lueur"),
    sceau = { yun = Sprite(DOS .. "sceau_yun", false, "sceau_yun"), yin = Sprite(DOS .. "sceau_yin", false, "sceau_yin") },
    kanji = { yun = Sprite(DOS .. "kanji_yun", false, "kanji_yun"), yin = Sprite(DOS .. "kanji_yin", false, "kanji_yin") },
    petale = Sprite(DOS .. "petale", false, "petale"),
    goutte_papier = Sprite(DOS .. "goutte_papier", false, "goutte_papier"),
    onde = Sprite(DOS .. "onde", false, "onde"),
    plein = CreateMaterial("ark_enfants_plein", "UnlitGeneric", { ["$basetexture"] = "color/white",
        ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$translucent"] = 1, ["$nocull"] = 1 }),
}
E.M = M

local NOIR = Color(12, 12, 16)
local PAPIER = Color(246, 244, 238)
local HAUT = Vector(0, 0, 1)
local cTmp = Color(255, 255, 255, 255)
local function Col(r, g, b, a) cTmp.r, cTmp.g, cTmp.b, cTmp.a = r, g, b, math.Clamp(a, 0, 255) return cTmp end
local function Lisse(x) x = math.Clamp(x, 0, 1) return x * x * (3 - 2 * x) end
local function Pas(a, b, x) return Lisse((x - a) / (b - a)) end
local function Ease(x) x = math.Clamp(x, 0, 1) return x < 0.5 and 4 * x * x * x or 1 - (-2 * x + 2) ^ 3 / 2 end

local T_VOL = 0.6                  -- s : de l'arme jusqu'au-dessus de la zone (0,9 avant : cast accelere)
local ECLOSION = 0.25              -- s : il prend sa taille geante
local Effets = {}                  -- [lanceur] = effet en cours (un seul par lanceur)
E.Effets = Effets
local Sceaux = {}                  -- [joueur] = { fin, t } : jutsus scelles par Meiyun (anneau d'encre)
local SolSous                      -- (plus bas, section « au sol » ; utilise par le reseau et Penser)

-- valeur interne du sort ; `cle_yun` / `cle_yin` d'abord (sons propres a chaque enfant)
local function Interne(fx, cle, defaut)
    local entry = SUB_JUTSU_TREE and SUB_JUTSU_TREE[E.JID]
    local t = entry and entry.interne
    local v = t and (t[cle .. "_" .. fx.mode] or t[cle])
    return v ~= nil and v or defaut
end

local function Son(fx, cle, pos, niveau, vol, ton)
    local s = Interne(fx, cle)
    if s then sound.Play(s, pos, niveau or 80, ton or 100, vol or 1) end
end

--- l'enfant n'est plus sur l'arme (lu par le rendu d'Enketsu, cl_lames_ailees.lua)
function E.Absente(ply, i)
    local fx = Effets[ply]
    return fx ~= nil and fx.idx == i and not fx.rentre
end

-- ou est l'enfant sur l'arme (la creature d'Enketsu), et le milieu de sa lame
local function Rig(ply)
    local LA = ARK_LAMES_AILEES
    local r = LA and LA.Rigs and LA.Rigs[ply]
    if r and r.vu and FrameNumber() - r.vu < 4 then return r end
end
local function PosEnfant(ply, idx)
    local r = Rig(ply)
    local c = r and r.cr and r.cr[idx]
    if c and c.pret then return Vector(c.pos) end
    local a = ply:EyeAngles()
    a.p = 0
    return ply:GetPos() + a:Right() * (idx == 1 and -26 or 26) + Vector(0, 0, 64)
end
local function PosLame(ply, idx)
    local r = Rig(ply)
    local mw = r and r.monde and r.monde[idx]
    if mw then return mw.g + mw.t * 30 end
    local a = ply:EyeAngles()
    a.p = 0
    return ply:GetPos() + a:Right() * (idx == 1 and -22 or 22) + Vector(0, 0, 58)
end

-- ── reseau ─────────────────────────────────────────────────────────────────────────────────────────────
local function Liberer(fx)
    if IsValid(fx.geant) then fx.geant:Remove() end
    if fx.boucle then fx.boucle:Stop() fx.boucle = nil end
    if fx.em then fx.em:Finish() fx.em = nil end
end

net.Receive("ArkEnfants_Debut", function()
    local ply = net.ReadEntity()
    local mode = E.MODE[net.ReadUInt(1)] or "yun"
    local centre = net.ReadVector()
    local yaw = net.ReadFloat()
    local rayon = net.ReadUInt(10)
    local t0 = net.ReadFloat()
    local eclo = net.ReadFloat()
    local duree = net.ReadFloat()
    local hauteur = net.ReadUInt(10)
    local echelle = net.ReadFloat()
    if not IsValid(ply) then return end
    if Effets[ply] then Liberer(Effets[ply]) end
    local fx = { lanceur = ply, mode = mode, idx = E.CREATURE[mode], centre = centre, rayon = rayon,
                 fwd = Vector(math.cos(yaw), math.sin(yaw), 0), t0 = math.min(t0, CurTime()), eclo = eclo,
                 finPrevue = math.min(t0, CurTime()) + eclo + duree + 0.6, liens = {}, soins = {}, pousses = {},
                 traces = {}, taches = {}, claqueT = -10, tete = 0, teteCible = 0, fait = {} }
    fx.depart = PosEnfant(ply, fx.idx)
    fx.echelle = echelle > 0 and echelle or 24
    fx.hauteur = hauteur > 0 and hauteur or 220
    fx.k = rayon / 300                 -- les decors etaient regles pour une zone de 300 u
    fx.retour = Interne(fx, "retour", 1.0)
    -- Meiyun plane la GUEULE au-dessus du centre (il claque des dents sur qui y arrive) ; Meiyin, le corps au-dessus.
    -- Bas, pour rester dans la vue de Tosen et sous les ramures et les toits (banc 28/11, Kiri : a 250 u il se perdait
    -- dans les arbres ; en vue d'epaule il sortait du cadre par le haut)
    fx.G = centre + HAUT * fx.hauteur - (mode == "yun" and fx.fwd * (4.2 * fx.echelle) or Vector())
    fx.droite = fx.fwd:Cross(HAUT)
    local LA = ARK_LAMES_AILEES
    local mdl = LA and LA.AILEES and LA.AILEES[fx.idx]
    if mdl then
        local m = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
        if IsValid(m) then
            m:SetNoDraw(true)
            fx.geant = m
            fx.os = { ailes = {} }
            local AILES = { "wing_base_", "wing_uparm_", "wing_elbow1", "wing_lowarm1" }
            for j, a in ipairs(AILES) do
                local g, d = a .. "L", a .. "R"
                fx.os.ailes[j] = { m:LookupBone(g), m:LookupBone(d) }
            end
            fx.os.machoire = m:LookupBone("head_atk_low")
            fx.os.haut = m:LookupBone("head_atk_up")
        end
    end
    fx.em = ParticleEmitter(centre, false)
    Son(fx, "son_sortie", fx.depart, 78, 0.9)
    Effets[ply] = fx
end)

net.Receive("ArkEnfants_Fin", function()
    local ply = net.ReadEntity()
    local t = net.ReadFloat()
    local fx = Effets[ply]
    if fx and not fx.tRet then fx.tRet = math.min(t, CurTime()) end
end)

net.Receive("ArkEnfants_Ev", function()
    local ply = net.ReadEntity()
    local kind = net.ReadUInt(3)
    local e = net.ReadEntity()
    local f = net.ReadFloat()
    local fx = Effets[ply]
    if not fx or not IsValid(e) then return end
    local now = CurTime()
    local p = e:WorldSpaceCenter()
    -- le sceau (claquement) vit sur la victime, meme si l'enfant rentre avant la fin
    if kind == 1 and f > 0 then Sceaux[e] = { fin = now + f, t = now } end
    if kind == 0 then
        fx.liens[e] = now
        -- une tache eclate sur lui, une autre reste au sol
        if fx.em then
            for _ = 1, 7 do
                local q = fx.em:Add(M.goutte[math.random(1, 3)], p + VectorRand() * 6)
                if q then
                    q:SetVelocity(VectorRand() * 90 + Vector(0, 0, 40)) q:SetGravity(Vector(0, 0, -500))
                    q:SetDieTime(math.Rand(0.4, 0.8)) q:SetStartAlpha(240) q:SetEndAlpha(0)
                    q:SetStartSize(math.Rand(1.5, 3.5)) q:SetEndSize(0.6) q:SetRoll(math.Rand(0, 6.28))
                    q:SetCollide(true)
                end
            end
            local c = fx.em:Add(M.goutte[3], p + (EyePos() - p):GetNormalized() * 8)
            if c then c:SetDieTime(0.3) c:SetStartAlpha(255) c:SetEndAlpha(0) c:SetStartSize(8) c:SetEndSize(26) c:SetRoll(math.Rand(0, 6.28)) end
        end
        if #fx.taches < 26 then
            local b = e:GetPos()
            local sp, sn = SolSous(Vector(b.x + math.Rand(-24, 24), b.y + math.Rand(-24, 24), 0), b.z)
            fx.taches[#fx.taches + 1] = { p = sp, n = sn, s = math.Rand(14, 30), rot = math.Rand(0, 360), t = now }
        end
        Son(fx, "son_tick", p, 70, 0.55, math.random(92, 110))
    elseif kind == 1 then
        fx.claqueT = now
        Son(fx, "son_claque", fx.G, 90, 1)
        util.ScreenShake(fx.centre, 7, 22, 0.45, fx.rayon + 400)
    elseif kind == 2 then
        fx.soins[e] = now
        local d = e:GetPos() - fx.centre
        fx.teteCible = math.Clamp(math.deg(math.atan2(d:Dot(fx.droite) * -1, d:Dot(fx.fwd) + 60)), -55, 55)
        if fx.em then
            local q = fx.em:Add(M.petale, p + Vector(math.Rand(-8, 8), math.Rand(-8, 8), 62))
            if q then
                q:SetVelocity(Vector(0, 0, -70)) q:SetDieTime(1.0) q:SetStartAlpha(255) q:SetEndAlpha(0)
                q:SetStartSize(5) q:SetEndSize(4) q:SetRoll(math.Rand(0, 6.28)) q:SetRollDelta(math.Rand(-3, 3))
            end
        end
        Son(fx, "son_soin", p, 66, 0.5, math.random(96, 108))
    elseif kind == 3 then
        local d = e:GetPos() - fx.centre
        d.z = 0
        if d:LengthSqr() < 1 then d = Vector(fx.fwd) end
        d:Normalize()
        fx.pousses[e] = { t = now, d = d, p = e:GetPos() + Vector(0, 0, 36) }
        Son(fx, "son_repousse", p, 78, 0.9)
    end
end)

-- ── geometrie de l'enfant ──────────────────────────────────────────────────────────────────────────────
--- position du centre du corps et taille de l'enfant au temps te (s depuis le lancer) ; rentre = phase de retour
local function Etat(fx, now, avantRetour)
    local te = now - fx.t0
    local Gs = fx.echelle
    local s, pos, ouvert, gorge = 1.2, fx.G, 0, 0
    if fx.tRet and not avantRetour then
        local u = math.Clamp((now - fx.tRet) / fx.retour, 0, 1)
        local s0 = fx.sRet or Gs
        s = s0 + (1.2 - s0) * Pas(0, 0.6, u)
        local maison = PosEnfant(fx.lanceur, fx.idx)
        local k = Pas(0.35, 1, u)
        pos = LerpVector(k, fx.posRet or fx.G, maison) + HAUT * (math.sin(math.pi * k) * 50)
        ouvert = (fx.ouvRet or 0) * (1 - Pas(0, 0.3, u))
        return pos, s, ouvert, 0, u >= 1
    end
    if te < T_VOL then
        -- il quitte l'arme et grossit deja en volant vers la zone
        local e = Ease(te / T_VOL)
        pos = LerpVector(e, fx.depart, fx.G) + HAUT * (math.sin(math.pi * e) * 60)
        s = 1.2 + (Gs * 0.22 - 1.2) * e
    elseif te < fx.eclo then
        local gt = te - T_VOL
        local dur = math.max(0.3, fx.eclo - T_VOL)
        local g = Pas(0, dur, gt)
        local gulp = math.max(0, math.sin(gt * 8.7)) ^ 6 * 0.12
        s = Gs * 0.22 + (Gs * 0.62 - Gs * 0.22) * g + Gs * 0.6 * gulp * g
        gorge = g
        pos = fx.G + fx.droite * (math.sin(now * 50) * 1.5 * g)
    else
        local h = math.Clamp((te - fx.eclo) / ECLOSION, 0, 1)
        s = Gs * (0.62 + 0.38 * (1 - (1 - h) ^ 3) + 0.1 * math.sin(math.pi * h))
        pos = fx.G + HAUT * (math.sin(now * 0.8) * 5)
        if fx.mode == "yun" then ouvert = Pas(fx.eclo + 0.2, fx.eclo + 0.8, te) end
    end
    return pos, s, ouvert, gorge, false
end

-- la gueule : devant le corps (la face suit l'axe Right du modele), un peu sous son centre
local function Gueule(fx, pos, s, face)
    return pos + face * (4.2 * s) - HAUT * (0.5 * s)
end

local function Face(fx)
    local a = math.rad(fx.tete)
    local f = fx.fwd * math.cos(a) + fx.droite * -math.sin(a)
    f:Normalize()
    return f
end

local fwdV = Vector()
local function Orienter(e, pos, droite, haut)
    fwdV.x = haut.y * droite.z - haut.z * droite.y
    fwdV.y = haut.z * droite.x - haut.x * droite.z
    fwdV.z = haut.x * droite.y - haut.y * droite.x
    e:SetPos(pos)
    e:SetAngles(fwdV:AngleEx(haut))
    e:InvalidateBoneCache()
end

local aileA, machA = Angle(), Angle()
local function Poser(fx, flap, amp, repli, ouvert)
    local e, o = fx.geant, fx.os
    local AMP = { 35, 15, 12, 10 }
    for j, ids in ipairs(o.ailes) do
        aileA.p, aileA.y, aileA.r = 0, 0, math.sin(flap - (j - 1) * 0.5) * AMP[j] * amp + (j == 1 and repli or repli * 0.4)
        if ids[1] then e:ManipulateBoneAngles(ids[1], aileA) end
        if ids[2] then e:ManipulateBoneAngles(ids[2], aileA) end
    end
    machA.p, machA.y, machA.r = 0, 0, 6 + ouvert * 34
    if o.machoire then e:ManipulateBoneAngles(o.machoire, machA) end
end

-- ── rubans (traits d'encre face camera) ────────────────────────────────────────────────────────────────
local function Ruban(mat, pts, n, largeur, r, g, b, a, u0, u1)
    if n < 2 then return end
    local oeil = EyePos()
    render.SetMaterial(mat)
    mesh.Begin(MATERIAL_QUADS, n - 1)
    for i = 1, n - 1 do
        local p0, p1 = pts[i], pts[i + 1]
        local c0 = (p1 - p0):Cross(oeil - p0)
        c0:Normalize()
        local s0, s1 = (i - 1) / (n - 1), i / (n - 1)
        local w0, w1 = largeur(s0) * 0.5, largeur(s1) * 0.5
        local ua, ub = Lerp(s0, u0, u1), Lerp(s1, u0, u1)
        mesh.Position(p0 - c0 * w0) mesh.TexCoord(0, ua, 1) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
        mesh.Position(p0 + c0 * w0) mesh.TexCoord(0, ua, 0) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
        mesh.Position(p1 + c0 * w1) mesh.TexCoord(0, ub, 0) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
        mesh.Position(p1 - c0 * w1) mesh.TexCoord(0, ub, 1) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
    end
    mesh.End()
end

-- un trait d'encre : noir (texture du pinceau) sur un lisere de papier (Meiyun), ou papier cerne de noir (Meiyin)
local function TraitEncre(fx, pts, n, larg, a, u0, u1)
    if fx.mode == "yun" then
        Ruban(M.papier_trait, pts, n, function(s) return larg(s) * 1.7 end, PAPIER.r, PAPIER.g, PAPIER.b, 150 * a, u0, u1)
        Ruban(M.trait, pts, n, larg, 255, 255, 255, 255 * a, u0, u1)
    else
        Ruban(M.plein, pts, n, function(s) return larg(s) * 1.45 + 1.2 end, NOIR.r, NOIR.g, NOIR.b, 255 * a, 0, 1)
        Ruban(M.plein, pts, n, larg, PAPIER.r, PAPIER.g, PAPIER.b, 255 * a, 0, 1)
    end
end

local pts = {}
for i = 1, 24 do pts[i] = Vector() end

local function Courbe(A, B, n, bosse, ondule, t, ph)
    local mil = (A + B) * 0.5 + HAUT * bosse
    local cote = (B - A):Cross(HAUT)
    cote:Normalize()
    for i = 1, n do
        local s = (i - 1) / (n - 1)
        local p = pts[i]
        p:Set(A * ((1 - s) * (1 - s)) + mil * (2 * (1 - s) * s) + B * (s * s))
        local w = math.sin(s * math.pi) * ondule * math.sin(t * 9 + s * 7 + ph)
        p.x, p.y, p.z = p.x + cote.x * w, p.y + cote.y * w, p.z + w * 0.4
    end
end

-- ── eclosion a l'ecran (joueurs proches) ───────────────────────────────────────────────────────────────
local rupture
local function Rupture(fx)
    if EyePos():DistToSqr(fx.centre) > 1600 * 1600 then return end
    rupture = { t = CurTime(), mode = fx.mode }
end

-- dans le rendu de l'image (pas le HUD) : le voile et le kanji font partie de la scene, comme l'encre
hook.Add("RenderScreenspaceEffects", "ArkEnfants_Rupture", function()
    if not rupture then return end
    local dt = CurTime() - rupture.t
    if dt > 1.1 then rupture = nil return end
    if dt < 0.5 then
        local k = 1 - Lisse(dt / 0.5)
        if rupture.mode == "yun" then
            -- lavis : l'image perd sa couleur et se creuse en encre
            DrawColorModify({ ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
                ["$pp_colour_brightness"] = -0.06 * k, ["$pp_colour_contrast"] = 1 + 0.35 * k, ["$pp_colour_colour"] = 1 - k,
                ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0 })
        else
            DrawColorModify({ ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
                ["$pp_colour_brightness"] = 0.06 * k, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1 - 0.8 * k,
                ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0 })
        end
    end
    cam.Start2D()
    local W, H = ScrW(), ScrH()
    -- voile : lavis noir ou papier, tres bref
    local v = 1 - Lisse(dt / 0.35)
    if rupture.mode == "yun" then surface.SetDrawColor(NOIR.r, NOIR.g, NOIR.b, 150 * v) else surface.SetDrawColor(PAPIER.r, PAPIER.g, PAPIER.b, 110 * v) end
    surface.DrawRect(0, 0, W, H)
    -- le kanji tombe comme un tampon (de 1,3 a 1 en 0,08 s), tient, puis s'efface
    local ech = 1 + 0.3 * (1 - Lisse(dt / 0.08))
    local a = (1 - Pas(0.55, 1.1, dt)) * 235
    local s = H * 0.5 * ech
    surface.SetMaterial(M.kanji[rupture.mode])
    surface.SetDrawColor(255, 255, 255, a)
    surface.DrawTexturedRect(W * 0.5 - s * 0.5, H * 0.42 - s * 0.5, s, s)
    cam.End2D()
end)

-- ── particules ─────────────────────────────────────────────────────────────────────────────────────────
local function Gerbe(fx, pos, n)
    if not fx.em then return end
    local noir = fx.mode == "yun"
    for _ = 1, n do
        local q = fx.em:Add(noir and M.goutte[math.random(1, 3)] or M.goutte_papier, pos + VectorRand() * 40)
        if q then
            local v = VectorRand()
            v.z = math.abs(v.z) * 0.7 + 0.2
            q:SetVelocity(v * math.Rand(250, 650)) q:SetGravity(Vector(0, 0, -520))
            q:SetDieTime(math.Rand(0.9, 1.7)) q:SetStartAlpha(250) q:SetEndAlpha(0)
            q:SetStartSize(math.Rand(3, 9)) q:SetEndSize(1.5) q:SetRoll(math.Rand(0, 6.28))
            q:SetCollide(true) q:SetBounce(0.05)
        end
    end
    for _ = 1, 10 do
        local q = fx.em:Add(M.brume, pos + VectorRand() * 50)
        if q then
            q:SetVelocity(VectorRand() * 120) q:SetAirResistance(90) q:SetDieTime(math.Rand(1, 1.8))
            q:SetStartAlpha(noir and 170 or 0) q:SetEndAlpha(0) q:SetStartSize(40) q:SetEndSize(110)
        end
    end
end

-- Meiyun : gouttes aspirees vers la gueule ; Meiyin : petales qui tombent dans la zone
local function Ambiance(fx, now, dt, gueule)
    if not fx.em then return end
    fx.reste = (fx.reste or 0) + dt * (fx.mode == "yun" and 70 or 9) * math.min(fx.k, 1.6)
    while fx.reste >= 1 do
        fx.reste = fx.reste - 1
        if fx.mode == "yun" then
            local d = VectorRand()
            d.z = -math.abs(d.z) * 0.6
            d = d + fx.fwd * 0.6
            d:Normalize()
            local r = math.Rand(180, 300) * fx.k
            local p0 = gueule + d * r
            -- jamais sous le sol (elles traversaient le sable avant d'etre avalees)
            p0.z = math.max(p0.z, fx.centre.z + 24)
            local vie = math.Rand(0.55, 0.85)
            local q = fx.em:Add(M.goutte[math.random(1, 3)], p0)
            if q then
                q:SetVelocity((gueule - p0) / vie) q:SetDieTime(vie) q:SetStartAlpha(0) q:SetEndAlpha(255)
                q:SetStartSize(math.Rand(2, 5)) q:SetEndSize(0.5) q:SetRoll(math.Rand(0, 6.28))
            end
        else
            local a, r = math.Rand(0, 6.283), math.sqrt(math.Rand(0, 1)) * fx.rayon * 0.92
            local q = fx.em:Add(M.petale, fx.centre + Vector(math.cos(a) * r, math.sin(a) * r, math.Rand(150, 260)))
            if q then
                q:SetVelocity(Vector(math.Rand(-18, 18), math.Rand(-18, 18), -math.Rand(40, 60)))
                q:SetDieTime(math.Rand(3.5, 5)) q:SetStartAlpha(255) q:SetEndAlpha(200)
                q:SetStartSize(math.Rand(2.5, 4)) q:SetEndSize(3) q:SetRoll(math.Rand(0, 6.28)) q:SetRollDelta(math.Rand(-2, 2))
                q:SetCollide(true) q:SetBounce(0)
            end
        end
    end
end

-- ── image par image ────────────────────────────────────────────────────────────────────────────────────
local function Penser(fx, now, dt)
    local te = now - fx.t0
    local f = fx.fait
    if not fx.tRet and now >= fx.finPrevue then fx.tRet = now end
    if fx.tRet and not f.retour then
        f.retour = true
        local pos, s, ouvert = Etat(fx, fx.tRet, true)
        fx.posRet, fx.sRet, fx.ouvRet = pos, s, ouvert
        if fx.boucle then fx.boucle:FadeOut(0.5) end
        Son(fx, "son_retour", pos, 80, 0.9)
        -- les traces restent au sol quelques secondes
        for k = 1, 22 do
            local a, r = math.Rand(0, 6.283), math.sqrt(math.Rand(0, 1)) * fx.rayon * 0.85
            local sp, sn = SolSous(fx.centre + Vector(math.cos(a) * r, math.sin(a) * r, 0), fx.centre.z)
            fx.traces[k] = { p = sp, n = sn, s = fx.mode == "yun" and math.Rand(16, 46) or math.Rand(5, 8),
                             rot = math.Rand(0, 360) }
        end
        fx.finTraces = fx.tRet + fx.retour + 8
    end
    if not f.gorge and te >= T_VOL then
        f.gorge = true
        Son(fx, "son_gorge", fx.G, 82, 1)
    end
    if not f.eclo and te >= fx.eclo and not fx.tRet then
        f.eclo = true
        Gerbe(fx, fx.G, 70)
        Rupture(fx)
        Son(fx, "son_eclosion", fx.G, 95, 1)
        local s = Interne(fx, "son_boucle")
        if s and IsValid(fx.geant) then
            fx.boucle = CreateSound(fx.geant, s)
            if fx.boucle then fx.boucle:SetSoundLevel(80) fx.boucle:PlayEx(0.75, 100) end
        end
    end
    -- la tete se tourne lentement (Meiyun balaie la zone ; Meiyin regarde qui elle soigne)
    if fx.mode == "yun" then fx.teteCible = math.sin(now * 0.3) * 14 end
    fx.tete = fx.tete + (fx.teteCible - fx.tete) * math.min(1, dt * 3)
    if f.eclo and not fx.tRet then
        local pos, s = Etat(fx, now)
        Ambiance(fx, now, dt, Gueule(fx, pos, s, Face(fx)))
    end
    if fx.em then fx.em:SetPos(fx.centre) end
end

hook.Add("Think", "ArkEnfants_Effets", function()
    if not next(Effets) then return end
    local now = CurTime()
    local dt = FrameTime()
    for ply, fx in pairs(Effets) do
        if not IsValid(ply) or (fx.finTraces and now > fx.finTraces) then
            Liberer(fx)
            Effets[ply] = nil
        else
            Penser(fx, now, dt)
        end
    end
end)

-- l'enfant (opaque, son vrai modele, sans l'ombre du decor comme sur l'arme)
-- 3e argument : seule la passe de la skybox 3D est sautee. Le 2e (« dessine la skybox ») est VRAI dans la vue
-- principale la ou le ciel 2D se voit : a Kiri, l'enfant et tous les effets n'etaient JAMAIS dessines (banc 28/11 :
-- 90 appels sur 90 en false/true/false ; Konoha : false/false/false + la passe 3D false/true/true). Retour du joueur.
-- ARK_KIRI_RENDU : la passe qui rend la salle du ciel de Kiri (ark_cycle_map.lua, « ark_kiri_ciel ») ; rien a y dessiner.
hook.Add("PostDrawOpaqueRenderables", "ArkEnfants_Geant", function(bDepth, _, b3DSky)
    if bDepth or b3DSky or ARK_KIRI_RENDU or not next(Effets) then return end
    local now = CurTime()
    for _, fx in pairs(Effets) do
        local m = fx.geant
        if IsValid(m) and not fx.rentre then
            local pos, s, ouvert, gorge, fini = Etat(fx, now)
            if fini then
                fx.rentre = true
            else
                local te = now - fx.t0
                -- claquement : la gueule se ferme d'un coup puis se rouvre
                local dc = now - fx.claqueT
                if dc < 0.35 then
                    -- il plonge sur sa proie et referme la gueule d'un coup
                    local k = math.sin(math.pi * dc / 0.35)
                    ouvert = ouvert * (1 - k)
                    pos = pos - HAUT * (0.9 * s * k) + fx.fwd * (1.2 * s * k)
                end
                local face = Face(fx)
                local flap, amp, repli
                if fx.tRet or te < fx.eclo then
                    flap, amp, repli = now * 14, 1, 0
                elseif fx.mode == "yun" then
                    flap, amp, repli = now * 3.2, 0.8, 0
                else
                    -- Meiyin : ailes rabattues en dome au-dessus des allies, battement lent. Banc d'axes
                    -- (banc/essais/ailes.lua) : roulis negatif de wing_base = ailes rabattues vers le bas ; a -24
                    -- elles restaient presque a plat et disparaissaient de profil
                    -- (rabattues a -55 puis -32, vues d'en bas par les joueurs elles faisaient deux pattes ou deux
                    -- echasses : deployees au-dessus des allies, leur dessous se voit du sol)
                    flap, amp, repli = now * 1.4, 0.45, -10 * Pas(fx.eclo, fx.eclo + 0.8, te)
                end
                m:SetModelScale(s, 0)
                Orienter(m, pos - HAUT * (3.75 * s), face, HAUT)
                Poser(fx, flap, amp, repli, ouvert)
                render.SuppressEngineLighting(true)
                render.ResetModelLighting(1, 1, 1)
                m:DrawModel()
                render.SuppressEngineLighting(false)
                fx.vu = { pos = pos, s = s, ouvert = ouvert, gorge = gorge, face = face }
            end
        end
    end
end)

-- ── au sol : tout epouse le relief ─────────────────────────────────────────────────────────────────────
-- Un quad plat a la hauteur du centre s'enfonce dans un sol en relief (le sable de Konoha est un deplacement :
-- Slayn a vu l'anneau du sceau disparaitre dans le sol). Les sceaux et les ondes sont donc dessines sur une grille
-- dont chaque sommet est pose sur le sol (traces faites UNE fois par effet) ; chaque tache ou petale est pose sur
-- le sol sous lui, dans sa pente.
-- Le sol, c'est le monde, les modeles, les clips de joueur ET la surface de l'eau (en mode combat on marche sur
-- l'eau : une trace qui la traversait dessinait tout au fond du lac). Retour du joueur, 25/11.
local function PasUnCorps(e)
    return not (e:IsPlayer() or e:IsNPC() or e:IsWeapon() or e:GetClass() == "prop_ragdoll")
end
local MASQUE_SOL = bit.bor(MASK_PLAYERSOLID, MASK_WATER)
local function TraceSol(x, y, z0, z1)
    return util.TraceLine({ start = Vector(x, y, z0), endpos = Vector(x, y, z1), mask = MASQUE_SOL, filter = PasUnCorps })
end
--- le sol en (x, y) le plus proche de `ref` : celui de notre niveau d'abord (un pont ou un toit au-dessus n'est pas
--- le sol) ; sinon le terrain qui monte au-dessus de nous (pente, marche) ; sinon ce qu'il y a plus bas.
local function SolPres(x, y, ref)
    local bas = TraceSol(x, y, ref + 40, ref - 320)
    local okBas = bas.Hit and not bas.StartSolid
    if okBas and bas.HitPos.z > ref - 60 then return bas.HitPos, bas.HitNormal end
    local haut = TraceSol(x, y, ref + 240, ref + 40)
    if haut.Hit and not haut.StartSolid then return haut.HitPos, haut.HitNormal end
    if okBas then return bas.HitPos, bas.HitNormal end
end

local GRILLE = 17
local function Relief(fx)
    local g = {}
    local R = fx.rayon * 1.04
    local c = fx.centre
    for i = 0, GRILLE - 1 do
        for j = 0, GRILLE - 1 do
            local x, y = c.x + (i / (GRILLE - 1) * 2 - 1) * R, c.y + (j / (GRILLE - 1) * 2 - 1) * R
            local sp = SolPres(x, y, c.z)
            g[i * GRILLE + j + 1] = Vector(x, y, (sp and sp.z or c.z) + 1.5)
        end
    end
    fx.relief = g
end

--- le sol sous `p` (position et normale), pour une tache ou un petale
SolSous = function(p, ref)
    local sp, sn = SolPres(p.x, p.y, ref)
    if sp then return sp, sn end
    return Vector(p.x, p.y, ref), HAUT
end

--- une texture ronde de rayon `rt` (u), tournee de `rot` (rad), centree sur la zone, plaquee sur le relief
local function SurSol(fx, mat, rt, rot, r, g, b, a, dz)
    local grid = fx.relief
    if not grid or rt < 1 or a < 1 then return end
    local c = fx.centre
    local co, si = math.cos(rot), math.sin(rot)
    local k = 1 / (2 * rt)
    render.SetMaterial(mat)
    mesh.Begin(MATERIAL_QUADS, (GRILLE - 1) * (GRILLE - 1))
    for i = 0, GRILLE - 2 do
        for j = 0, GRILLE - 2 do
            for q = 1, 4 do
                local ii = i + ((q == 2 or q == 3) and 1 or 0)
                local jj = j + ((q >= 3) and 1 or 0)
                local p = grid[ii * GRILLE + jj + 1]
                local x, y = p.x - c.x, p.y - c.y
                mesh.Position(Vector(p.x, p.y, p.z + dz))
                mesh.TexCoord(0, (x * co - y * si) * k + 0.5, (x * si + y * co) * k + 0.5)
                mesh.Color(r, g, b, a)
                mesh.AdvanceVertex()
            end
        end
    end
    mesh.End()
end

local function DessinerZone(fx, now, te)
    local actif = fx.fait.eclo and 1 or 0
    local a = actif
    if fx.tRet then a = 1 - Pas(0, 0.6, now - fx.tRet) end
    if a > 0.01 then
        if not fx.relief then Relief(fx) end
        local k = Ease(Pas(fx.eclo, fx.eclo + 0.5, te))
        local R = fx.rayon * (0.1 + 0.9 * k)
        if fx.mode == "yun" then
            SurSol(fx, M.sceau.yun, R, -now * 0.38, 255, 255, 255, 245 * a, 0)
            SurSol(fx, M.sceau.yun, R * 0.55, now * 0.87, 255, 255, 255, 170 * a, 0.3)
        else
            SurSol(fx, M.sceau.yin, R, now * 0.14, 255, 255, 255, 245 * a, 0)
            for i = 0, 3 do
                local u = (now * 0.42 + i / 4) % 1
                SurSol(fx, M.onde, fx.rayon * (0.15 + 0.85 * u), i * 0.7, 255, 255, 255, 230 * math.sin(math.pi * u) * a, 0.3 + i * 0.1)
            end
        end
    end
    -- traces : taches des ticks et taches d'encre (Meiyun) ; petales (Meiyin) ; chacune dans la pente du sol
    local aT = fx.finTraces and (1 - Pas(fx.finTraces - 2, fx.finTraces, now)) or 1
    if fx.mode == "yun" then
        render.SetMaterial(M.tache)
        for _, tc in ipairs(fx.taches) do
            local s = tc.s * Lisse((now - tc.t) / 0.12)
            render.DrawQuadEasy(tc.p + tc.n * 0.8, tc.n, s, s, Col(255, 255, 255, 230 * aT), tc.rot)
        end
        for _, tc in ipairs(fx.traces) do
            render.DrawQuadEasy(tc.p + tc.n * 0.6, tc.n, tc.s, tc.s, Col(255, 255, 255, 225 * aT), tc.rot)
        end
    elseif fx.traces[1] then
        render.SetMaterial(M.petale)
        for _, tc in ipairs(fx.traces) do
            render.DrawQuadEasy(tc.p + tc.n * 0.8, tc.n, tc.s, tc.s * 1.3, Col(255, 255, 255, 255 * aT), tc.rot)
        end
    end
end

local function DessinerEffet(fx, now)
    local te = now - fx.t0
    DessinerZone(fx, now, te)
    local v = fx.vu
    if not v or fx.rentre then return end
    local gueule = Gueule(fx, v.pos, v.s, v.face)
    -- jets d'encre : de la lame de l'enfant jusqu'a sa gueule, pendant qu'il se gorge
    local aJ = Pas(T_VOL - 0.1, T_VOL + 0.2, te) * (1 - Pas(fx.eclo - 0.2, fx.eclo, te))
    if aJ > 0.01 and not fx.tRet then
        local lame = PosLame(fx.lanceur, fx.idx)
        for j = 1, 3 do
            Courbe(lame + HAUT * ((j - 2) * 8), gueule, 16, 40 + j * 12, 10, now, j * 2)
            -- (texture du trait en CLAMP : u reste dans la partie dense, 0,02 -> 0,6)
            TraitEncre(fx, pts, 16, function(s) return (7 - 3 * s) * (0.8 + 0.2 * j) end, aJ, 0.02, 0.6)
        end
    end
    if not fx.fait.eclo or fx.tRet then return end
    local a = Pas(fx.eclo, fx.eclo + 0.4, te)
    if fx.mode == "yun" then
        -- fils d'encre : la gueule tient chaque ennemi qu'elle aspire
        for e, t in pairs(fx.liens) do
            if not IsValid(e) or now - t > 0.8 then
                fx.liens[e] = nil
            else
                local al = a * (1 - Pas(0.5, 0.8, now - t))
                Courbe(gueule, e:WorldSpaceCenter(), 14, -30, 8, now, e:EntIndex())
                TraitEncre(fx, pts, 14, function(s) return 6 - 3 * s end, al, 0.02, 0.6)
            end
        end
        -- traits avales : six coups de pinceau qui s'enroulent vers la gueule
        for j = 1, 6 do
            local u = (now * 0.9 + j / 6) % 1
            local r0 = fx.rayon * (1 - u) + 30
            local a0 = j * 1.047 + now * 1.3
            for i = 1, 10 do
                local s = (i - 1) / 9
                local r = r0 * (1 - 0.35 * s) + 20
                local ang = a0 + s * 1.2
                local p = pts[i]
                local dirc = fx.fwd * math.cos(ang) + fx.droite * math.sin(ang)
                p:Set(gueule + dirc * r + fx.fwd * (r * 0.5) - HAUT * (r * 0.25))
            end
            TraitEncre(fx, pts, 10, function(s) return 5 * math.sin(math.pi * s) + 0.5 end, a * math.sin(math.pi * u), 0.1, 0.7)
        end
    else
        -- l'allie soigne s'illumine, un anneau de papier monte de ses pieds
        for e, t in pairs(fx.soins) do
            if not IsValid(e) or now - t > 0.6 then
                fx.soins[e] = nil
            else
                local k = 1 - (now - t) / 0.6
                local s = 90 * (0.6 + 0.4 * k)
                render.SetMaterial(M.lueur)
                render.DrawSprite(e:WorldSpaceCenter(), s, s * 1.7, Col(PAPIER.r, PAPIER.g, PAPIER.b, 235 * k * a))
                local u = 1 - k
                local r = 18 + 30 * Ease(u)
                render.SetMaterial(M.onde)
                render.DrawQuadEasy(e:GetPos() + HAUT * (2 + 40 * u), HAUT, r * 2, r * 2, Col(255, 255, 255, 255 * k * a), now * 90)
            end
        end
        -- coup de pinceau qui chasse l'ennemi : un arc qui balaie derriere lui dans le sens de la poussee
        for e, ps in pairs(fx.pousses) do
            local k = (now - ps.t) / 0.4
            if k > 1 then
                fx.pousses[e] = nil
            else
                local cote = ps.d:Cross(HAUT)
                for i = 1, 12 do
                    local s = (i - 1) / 11
                    local ang = (s - 0.5) * 2.2
                    pts[i]:Set(ps.p - ps.d * 40 + ps.d * (math.cos(ang) * 55 + 50 * Ease(k)) + cote * (math.sin(ang) * 65) + HAUT * (10 + (s - 0.5) * 30))
                end
                TraitEncre(fx, pts, 12, function(s) return 11 * math.sin(math.pi * s) ^ 0.8 + 0.8 end, (1 - Lisse((k - 0.6) / 0.4)) * a, 0, 1)
            end
        end
    end
end

hook.Add("PostDrawTranslucentRenderables", "ArkEnfants_Dessin", function(bDepth, _, b3DSky)
    if bDepth or b3DSky or ARK_KIRI_RENDU or not next(Effets) then return end
    local now = CurTime()
    for _, fx in pairs(Effets) do DessinerEffet(fx, now) end
end)

hook.Add("EntityRemoved", "ArkEnfants_Oubli", function(e)
    local fx = Effets[e]
    if fx then Liberer(fx) Effets[e] = nil end
    Sceaux[e] = nil
end)

-- ── le sceau de Meiyun sur la victime : un anneau d'encre qui lui serre la poitrine, un sceau a ses pieds ──
local anneau = {}
for i = 1, 25 do anneau[i] = Vector() end
hook.Add("PostDrawTranslucentRenderables", "ArkEnfants_Sceaux", function(bDepth, _, b3DSky)
    if bDepth or b3DSky or ARK_KIRI_RENDU or not next(Sceaux) then return end
    local now = CurTime()
    for e, s in pairs(Sceaux) do
        if not IsValid(e) or now >= s.fin or (e:IsPlayer() and not e:Alive()) then
            Sceaux[e] = nil
        elseif not (e == LocalPlayer() and not e:ShouldDrawLocalPlayer()) then
            local a = Lisse((now - s.t) / 0.15) * (1 - Pas(s.fin - 0.35, s.fin, now))
            local pied = e:GetPos()
            render.SetMaterial(M.sceau.yun)
            render.DrawQuadEasy(pied + HAUT * 2, HAUT, 92, 92, Col(255, 255, 255, 235 * a), now * 140)
            -- l'anneau se resserre en tombant sur lui, puis tourne
            local serre = 1 + 1.6 * (1 - Lisse((now - s.t) / 0.2))
            local c = pied + HAUT * 44
            local rot = now * 2.2
            for i = 1, 25 do
                local ang = rot + (i - 1) / 24 * 6.2832
                local r = 21 * serre
                anneau[i]:SetUnpacked(c.x + math.cos(ang) * r, c.y + math.sin(ang) * r, c.z + math.sin(ang * 2 + now * 4) * 2)
            end
            Ruban(M.papier_trait, anneau, 25, function() return 7 end, PAPIER.r, PAPIER.g, PAPIER.b, 150 * a, 0.02, 0.6)
            Ruban(M.trait, anneau, 25, function() return 4 end, 255, 255, 255, 255 * a, 0.02, 0.6)
        end
    end
end)

-- a la victime : ses jutsus sont scelles (petit cartouche sous le viseur)
function E.DessinerSceauHUD()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local fin = lp:GetNWFloat("ArkEnfants_Sceau", 0)
    local reste = fin - CurTime()
    if reste <= 0 then return end
    local W, H = ScrW(), ScrH()
    local k = H / 1080
    local s = math.floor(40 * k)
    local x, y = W * 0.5, H * 0.5 + 70 * k
    -- le sceau d'encre noire sur un disque de papier (lisible sur un decor sombre)
    local d = math.floor(s * 1.08)
    draw.RoundedBox(math.floor(d / 2), x - 58 * k - d / 2, y - d / 2, d, d, Color(PAPIER.r, PAPIER.g, PAPIER.b, 225))
    surface.SetMaterial(M.sceau.yun)
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawTexturedRectRotated(x - 58 * k, y, s, s, CurTime() * 90)
    draw.SimpleText("Jutsus scellés", "DermaDefaultBold", x - 30 * k, y - 7 * k, Color(246, 244, 238, 240), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText(string.format("%.1f s", reste), "DermaDefault", x - 30 * k, y + 9 * k, Color(200, 198, 192, 220), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
hook.Add("HUDPaint", "ArkEnfants_SceauHUD", function() E.DessinerSceauHUD() end)

-- ── le mode : clic molette (court) pour choisir l'enfant ───────────────────────────────────────────────
-- Enketsu porte, sort possede (drapeau du serveur), en mode combat : un clic COURT change d'enfant ; la molette
-- TENUE reste le ping d'escouade (cl_escouade_ping.lua attend alors 0,35 s).
local MOLETTE_COURT = 0.35
local function Prise(lp)
    return IsValid(lp) and lp:Alive() and lp:GetNWBool("ArkEnfants_Porteur", false) and lp:GetNWBool("InCombatMode", false)
end
E.Prise = Prise
hook.Add("ARK_Escouade_MoletteCourtePrise", "ArkEnfants_Mode", function(lp)
    if Prise(lp) then return true end
end)

local moletteT, modeVu, modeT = nil, nil, -10
hook.Add("Think", "ArkEnfants_Molette", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    -- le changement de mode (vu du serveur) : un trait de pinceau et l'indicateur qui s'eclaire
    local mode = E.ModeDe(lp)
    if modeVu and mode ~= modeVu then
        modeT = CurTime()
        local s = Interne({ mode = mode }, "son_mode")
        if s then surface.PlaySound(s) end
    end
    modeVu = mode
    if not Prise(lp) or vgui.CursorVisible() or gui.IsGameUIVisible() then moletteT = nil return end
    local enfonce = input.IsMouseDown(MOUSE_MIDDLE)
    if enfonce then
        moletteT = moletteT or CurTime()
    elseif moletteT then
        local tenu = CurTime() - moletteT
        moletteT = nil
        if tenu < MOLETTE_COURT then
            net.Start("ArkEnfants_Mode")
            net.SendToServer()
        end
    end
end)

-- l'indicateur, a gauche de la vitesse au-dessus de la barre de combat : les deux enfants, celui choisi en clair
local ICONE = { yun = Material("ark_kg_hd/inkuton_meiyun", "smooth"), yin = Material("ark_kg_hd/inkuton_meiyin", "smooth") }
local NOM = { yun = "Meiyun", yin = "Meiyin" }
hook.Add("ArkCombat_AfterSpeedText", "ArkEnfants_ModeHUD", function(ply, cx, yBas, vitesse)
    if ply ~= LocalPlayer() or not Prise(ply) then return end
    local k = ScrH() / 1080
    surface.SetFont("ArkCombat_HUD_Speed")
    local tw, th = surface.GetTextSize("Vitesse : " .. tostring(vitesse))
    local s = math.floor(30 * k)
    local mode = E.ModeDe(ply)
    local flash = 1 - Lisse((CurTime() - modeT) / 0.4)
    local x = cx - tw * 0.5 - 14 * k - s * 2 - 6 * k
    local y = yBas - th * 0.5 - s * 0.5
    for i, m in ipairs({ "yun", "yin" }) do
        local on = m == mode
        local xi = x + (i - 1) * (s + 6 * k)
        local g = on and math.floor(s * (1 + 0.15 * flash)) or s
        local d = (g - s) * 0.5
        surface.SetMaterial(ICONE[m])
        surface.SetDrawColor(255, 255, 255, on and 255 or 70)
        surface.DrawTexturedRect(xi - d, y - d, g, g)
        if on then
            surface.SetDrawColor(246, 244, 238, 220)
            surface.DrawRect(xi + 3 * k, y + s + 3 * k, s - 6 * k, math.max(2, math.floor(2 * k)))
        end
    end
    draw.SimpleText(NOM[mode], "DermaDefaultBold", x + s + 3 * k, y - 4 * k, Color(246, 244, 238, 230), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
end)

