-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_aburame_calvaire.lua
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

-- HIJUTSU ABURAME : LE CALVAIRE DES KIKAICHU, RENDU (client).
-- Tout le monde : un flot d'insectes part du lanceur vers la victime, puis un essaim lui couvre la tete.
-- La victime : les insectes envahissent son regard, puis TOUTE sa vue est remplacee (RenderScene) par l'illusion :
-- ciel rouge sang, lune noire, sol sombre, une croix ou elle se voit attachee (en noir et blanc, comme le Tsukuyomi),
-- des doubles du lanceur faits d'insectes qui la clouent de lances de chitine, des essaims partout ; quatre plans
-- coupes ; a la fin les insectes lui couvrent le visage et l'ecran, et elle revient.
-- Les essaims sont ceux du clan (ARK_ESSAIM, ark_clan_aburame/cl_essaim.lua), dessines ici a la main dans la scene.
local C = ARK_ABURAME_CALVAIRE

local UP = Vector(0, 0, 1)
local MAT_PLAT = CreateMaterial("arkaia_calvaire_plat", "UnlitGeneric", {
    ["$basetexture"] = "vgui/white", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$nocull"] = 1,
})
local MAT_BLANC = Material("models/debug/debugwhite")
local MAT_DEGRADE = Material("vgui/gradient-d")
local MAT_FUMEE = Material("particle/particle_smokegrenade")
local MAT_SANG = Material("effects/blood_core")
local MAT_DISQUE = Material("sgm/playercircle")

local ENTREE = 0.32       -- s : les insectes envahissent le regard avant la bascule
local SORTIE = 0.25       -- s : retour a la realite (flash)

local function Lisse(k) k = math.Clamp(k, 0, 1) return k * k * (3 - 2 * k) end
local function Num(v, d) return tonumber(v) or d end
local function Cfg() return C.Config and C.Config(1) or {} end

-- ── ce que voient les autres ─────────────────────────────────────────────────────────────────────────────────
local OS_TETE = { "ValveBiped.Bip01_Head1", "ValveBiped.Bip01_Neck1", "ValveBiped.Bip01_Spine4" }
local tetes = {}           -- [victime] = l'essaim autour de sa tete (dissipe plus tot si l'illusion est coupee)
local function Exterieur(cible, lanceur, duree)
    local ES = ARK_ESSAIM
    if not ES or not IsValid(cible) then return end
    local tete = ES.Creer({ pos = cible:EyePos(), ancre = cible, forme = "corps", grappes = 10, voile = 0.35,
        naissance = 0.5, params = { os = OS_TETE, epaisseur = 12, ramper = 0.8 } })
    tetes[cible] = tete
    timer.Simple(duree, function()
        if tetes[cible] ~= tete then return end
        tetes[cible] = nil
        tete:Dissiper(0.6)
    end)
    if IsValid(lanceur) then
        local flot = ES.Creer({ pos = lanceur:WorldSpaceCenter(), ancre = lanceur, cible = cible, forme = "flot",
            grappes = 14, voile = 0.3, naissance = 0.15, params = { aller = true, defile = 1.2, cambrure = 50, largeur = 16 } })
        timer.Simple(0.9, function() flot:Dissiper(0.4) end)
    end
end

-- ── l'illusion (la victime seule) ────────────────────────────────────────────────────────────────────────────
local V                    -- l'illusion en cours sur le joueur local

-- copie fidele : modele, peau, groupes, sous-materiaux (peau, yeux, cheveux d'Arkaia), expressions du visage
local function CopieModele(src, mdl)
    local e = ClientsideModel(mdl or src:GetModel(), RENDERGROUP_OPAQUE)
    if not IsValid(e) then return end
    e:SetNoDraw(true)
    if IsValid(src) then
        e:SetSkin(src:GetSkin() or 0)
        for _, bg in ipairs(src:GetBodyGroups() or {}) do e:SetBodygroup(bg.id, src:GetBodygroup(bg.id)) end
        for i = 0, #(src:GetMaterials() or {}) - 1 do
            local s = src:GetSubMaterial(i)
            if s and s ~= "" then e:SetSubMaterial(i, s) end
        end
        for i = 0, (src:GetFlexNum() or 0) - 1 do e:SetFlexWeight(i, src:GetFlexWeight(i)) end
        e:SetFlexScale(src:GetFlexScale())
        -- la pilosite du visage se lit la (ARK_DessinerCheveux)
        e.ARK_Flexes, e._ArkSourcilsTeinte = src.ARK_Flexes, src._ArkSourcilsTeinte
        e:SetColor(src:GetColor())
    end
    return e
end

-- les bras sur la traverse : la pose de reference des modeles est en A (bras a -45°) ; on la leve a l'horizontale
-- (tangage de l'epaule : -45 a gauche, +45 a droite, mesure au banc), la tete tombe un peu
local POSE_CROIX = {
    ["ValveBiped.Bip01_L_UpperArm"] = Angle(-48, 0, 0), ["ValveBiped.Bip01_R_UpperArm"] = Angle(48, 0, 0),
    ["ValveBiped.Bip01_L_Forearm"] = Angle(-6, 0, 0), ["ValveBiped.Bip01_R_Forearm"] = Angle(6, 0, 0),
    ["ValveBiped.Bip01_Head1"] = Angle(0, 0, 18),
}
local function Crucifier(e)
    for nom, a in pairs(POSE_CROIX) do
        local b = e:LookupBone(nom)
        if b then e:ManipulateBoneAngles(b, a) end
    end
end

-- la croix se cale sur le corps (retour de Slayn du 24/11 : « le PM est un peu bugue sur la croix » : le corps flottait
-- devant le poteau, les bras sous la traverse). Les os de la pose sont lus UNE fois, a la creation : la traverse passe
-- derriere les bras, le poteau contre le dos, le repose-pieds sous les pieds.
local function CalerCroix(V)
    local e = V.victime and V.victime.corps
    if not IsValid(e) then return end
    e:InvalidateBoneCache()
    e:SetupBones()
    local function Os(nom)
        local b = e:LookupBone(nom)
        local m = b and e:GetBoneMatrix(b)
        return m and m:GetTranslation()
    end
    local la, ra = Os("ValveBiped.Bip01_L_Forearm"), Os("ValveBiped.Bip01_R_Forearm")
    local dos, pl, pr = Os("ValveBiped.Bip01_Spine2"), Os("ValveBiped.Bip01_L_Foot"), Os("ValveBiped.Bip01_R_Foot")
    local o, F = V.o, V.F
    if la and ra then V.traverseZ = (la.z + ra.z) * 0.5 - o.z - 1 end
    if dos then V.poteauF = (dos - o):Dot(F) - 9 end
    if pl and pr then V.piedZ = math.min(pl.z, pr.z) - o.z - 4 end
end

-- un corps de joueur (et sa tete Arkaia, accrochee par les os) ; `seq` joue a l'arret, le cycle est pose a la main
local function Personnage(ply, seq)
    local corps = CopieModele(ply)
    if not corps then return end
    local id = corps:LookupSequence(seq)
    corps:ResetSequence(id and id >= 0 and id or 0)
    corps:SetPlaybackRate(0)
    local p = { corps = corps }
    if IsValid(ply.ARKHead) then
        local tete = CopieModele(ply.ARKHead, ply.ARKHead:GetModel())
        if tete then
            tete:SetParent(corps)
            tete:AddEffects(EF_BONEMERGE)
            p.tete = tete
        end
    end
    return p
end

local function Retirer(p)
    if not p then return end
    if IsValid(p.tete) then p.tete:Remove() end
    if IsValid(p.corps) then p.corps:Remove() end
end

local function DessinerPerso(p)
    if not p or not IsValid(p.corps) then return end
    p.corps:InvalidateBoneCache()
    p.corps:DrawModel()
    if IsValid(p.tete) then
        p.tete:DrawModel()
        if ARK_DessinerCheveux then pcall(ARK_DessinerCheveux, p.tete) end
    end
end

local function Sang(V, pos, dir, n)
    V.sang = V.sang or {}
    for _ = 1, n do
        local v = (dir + VectorRand() * 0.6):GetNormalized() * math.Rand(80, 320)
        V.sang[#V.sang + 1] = { p = Vector(pos), v = v, t0 = CurTime(), vie = math.Rand(0.4, 0.9), s = math.Rand(4, 11) }
    end
    -- la plaie reste sur le corps et coule
    V.plaies = V.plaies or {}
    V.plaies[#V.plaies + 1] = { p = Vector(pos) + dir * 2, t0 = CurTime(), s = math.Rand(8, 12) }
    V.secousse = CurTime()
end

local function Son(chemin, niveau, ton)
    if isstring(chemin) then LocalPlayer():EmitSound(chemin, niveau or 75, ton or 100, 1, CHAN_AUTO) end
end

local function Commencer(cible, lanceur, t0, duree)
    if V then C.Finir() end
    local cfg = Cfg()
    local o = cible:GetPos()
    local yaw = IsValid(lanceur) and (lanceur:GetPos() - o):Angle().y or cible:EyeAngles().y
    local A = Angle(0, yaw, 0)
    local F, R = A:Forward(), A:Right()
    V = { t0 = t0, duree = duree, o = o, F = F, R = R, yaw = yaw, cible = cible, lanceur = lanceur, coups = {}, sang = {} }

    -- la victime, attachee a la croix : le corps contre la poutre, face au lanceur, les bras sur la traverse
    V.victime = Personnage(cible, "ragdoll")
    if V.victime then
        V.victime.corps:SetPos(o + F * 7 + UP * 26)
        V.victime.corps:SetAngles(A)
        Crucifier(V.victime.corps)
        CalerCroix(V)
    end
    -- les doubles d'insectes du lanceur : trois, en arc devant la croix, lance en avant (fente)
    V.doubles = {}
    local source = IsValid(lanceur) and lanceur or cible
    local places = { { 78, -46, 18 }, { 92, 4, 0 }, { 80, 50, -16 } }
    for i, pl in ipairs(places) do
        local d = Personnage(source, "tcook_frank_rpg_spear_attack03")
        if d then
            local pos = o + F * pl[1] + R * pl[2]
            d.corps:SetPos(pos)
            d.corps:SetAngles(Angle(0, yaw + 180 + pl[3], 0))
            d.phase = (i - 1) * 0.33
            V.doubles[i] = d
        end
    end

    -- essaims de l'illusion : le ciel (galaxie d'insectes), le sol, les doubles, la victime (ils montent sur elle)
    local ES = ARK_ESSAIM
    V.essaims = {}
    if ES then
        local function E(def) local e = ES.Creer(def) V.essaims[#V.essaims + 1] = e return e end
        E({ pos = o + UP * 900, forme = "disque", grappes = 70, voile = 0.15, naissance = 0.2,
            params = { rayon = 2200, rotation = 0.22, epaisseur = 260, houle = 60, echelle = 2.2 } })
        E({ pos = o + UP * 380 - F * 400, forme = "nuage", grappes = 40, voile = 0.25, naissance = 0.2,
            params = { rayon = 700, haut = 0, aplati = 0.35, echelle = 1.3 } })
        E({ pos = o, ancre = o, forme = "tapis", grappes = 26, voile = 0.2, naissance = 0.3,
            params = { rayon = 320, rotation = 0.4 } })
        for _, d in ipairs(V.doubles) do
            E({ pos = d.corps:GetPos() + UP * 40, ancre = d.corps, forme = "corps", grappes = 13, voile = 0.15,
                naissance = 0.15, params = { corps = d.corps, epaisseur = 6, ramper = 1.4, echelle = 0.18 } })
        end
        if V.victime then
            V.montee = E({ pos = o + UP * 40, ancre = V.victime.corps, forme = "corps", grappes = 26, voile = 0.2,
                naissance = 0.4, params = { corps = V.victime.corps, epaisseur = 8, ramper = 0.9, montee = 0.05,
                    echelle = 0.22, os = { "ValveBiped.Bip01_L_Foot", "ValveBiped.Bip01_R_Foot", "ValveBiped.Bip01_L_Calf",
                    "ValveBiped.Bip01_R_Calf", "ValveBiped.Bip01_L_Thigh", "ValveBiped.Bip01_R_Thigh", "ValveBiped.Bip01_Pelvis",
                    "ValveBiped.Bip01_Spine", "ValveBiped.Bip01_Spine2", "ValveBiped.Bip01_L_Hand", "ValveBiped.Bip01_R_Hand",
                    "ValveBiped.Bip01_L_Forearm", "ValveBiped.Bip01_R_Forearm", "ValveBiped.Bip01_Spine4",
                    "ValveBiped.Bip01_Neck1", "ValveBiped.Bip01_Head1" } } })
        end
        -- l'entree : les insectes envahissent le regard (dans le monde reel, avant la bascule)
        V.vue = E({ pos = cible:EyePos(), forme = "vue", grappes = 26, voile = 0, clair = true, naissance = 0.1,
            params = { couverture = 0.2, dmin = 10, dmax = 34, champ = 70 } })
        V.heros = ES.Heros({ n = 10, duree = duree + 0.2, taille = 1.0, dmin = 14, dmax = 46, champ = 55 })
    end

    Son(cfg.son_debut, 80, 90)
    Son(cfg.son_rafale, 80, 80)
    V.boucle = CreateSound(LocalPlayer(), cfg.son_boucle or "")
    if V.boucle then V.boucle:PlayEx(0.9, 85) end
    V.coeur = CreateSound(LocalPlayer(), "player/heartbeat1.wav")
    if V.coeur then V.coeur:PlayEx(1, 100) end
end

C.Commencer = Commencer
function C.Etat() return V end

function C.Finir()
    if not V then return end
    Retirer(V.victime)
    for _, d in ipairs(V.doubles or {}) do Retirer(d) end
    for _, e in ipairs(V.essaims or {}) do e:Dissiper(0.2) end
    if V.heros then V.heros.fin = CurTime() end
    if V.boucle then V.boucle:FadeOut(0.3) end
    if V.coeur then V.coeur:Stop() end
    V = nil
end

-- ── les plans (repere de la croix : o, F vers les doubles, R a droite, UP) ──────────────────────────────────────
local camPos, camAng = Vector(), Angle()
local function Vise(p, cible) camPos:Set(p) camAng:Set((cible - p):Angle()) end
local function Plan(V, k)
    local o, F, R = V.o, V.F, V.R
    if k < 0.27 then
        -- 1. contre-plongee : son visage et ses bras sur la traverse, les insectes qui montent, le ciel rouge
        local t = k / 0.27
        Vise(o + F * (104 - 18 * t) + R * -24 + UP * 56, o + F * 7 + UP * (90 + 3 * t))
        return 56
    elseif k < 0.62 then
        -- 2. large, de cote : les doubles le clouent a la croix
        local t = (k - 0.27) / 0.35
        Vise(o + R * (230 - 25 * t) + F * (130 + 15 * t) + UP * 88, o + F * 38 + UP * (64 + 4 * t))
        return 58
    elseif k < 0.85 then
        -- 3. du sol, derriere les doubles : la croix dressee contre le ciel, les lances
        local t = (k - 0.62) / 0.23
        Vise(o + F * (196 - 10 * t) + R * 26 + UP * 10, o + F * 6 + UP * 96)
        return 72
    end
    -- 4. tres pres : les insectes couvrent son visage
    local t = (k - 0.85) / 0.15
    Vise(o + F * (46 - 12 * t) + UP * 93 + R * 4, o + F * 7 + UP * 93)
    return 46
end

-- ── la lance d'un double : un pique de chitine, des mains vers la victime ──────────────────────────────────────
local cLance, cArete = Color(16, 12, 14, 255), Color(70, 58, 66, 255)
local function Sommet(p, c)
    mesh.Position(p) mesh.Color(c.r, c.g, c.b, c.a) mesh.AdvanceVertex()
end
local function Pique(base, pointe, rayon)
    local axe = pointe - base
    local L = axe:Length()
    if L < 1 then return end
    axe:Div(L)
    local a = axe:Angle()
    local r, u = a:Right(), a:Up()
    local n = 6
    mesh.Begin(MATERIAL_TRIANGLES, n * 2)
    for i = 0, n - 1 do
        local a0, a1 = i / n * 6.2832, (i + 1) / n * 6.2832
        local p0 = base + (r * math.cos(a0) + u * math.sin(a0)) * rayon
        local p1 = base + (r * math.cos(a1) + u * math.sin(a1)) * rayon
        local c = (i == 1 or i == 2) and cArete or cLance
        Sommet(p0, c) Sommet(p1, c) Sommet(pointe, cLance)
        Sommet(p1, cLance) Sommet(p0, cLance) Sommet(base - axe * 30, cLance)
    end
    mesh.End()
end

local function MainsDe(e)
    local r = e:LookupBone("ValveBiped.Bip01_R_Hand")
    local l = e:LookupBone("ValveBiped.Bip01_L_Hand")
    local mr = r and e:GetBoneMatrix(r)
    local ml = l and e:GetBoneMatrix(l)
    if not mr then return end
    local p = mr:GetTranslation()
    if ml then p = (p + ml:GetTranslation()) * 0.5 end
    return p
end

-- ── le dessin de l'illusion ──────────────────────────────────────────────────────────────────────────────────
local cSol = Color(26, 5, 5, 255)
local cCroix, cFil = Color(12, 9, 9, 255), Color(120, 100, 100, 255)
local cNuage = Color(40, 0, 0, 150)
-- le ciel : du pourpre presque noir en haut au rouge sang vif a l'horizon, en bandes calculees (aucune texture de
-- degrade : leur sens varie, et une bande nette se voit)
local BANDES = 48
local function DessinerCiel(w, h, now)
    local bh = math.ceil(h / BANDES) + 1
    for i = 0, BANDES - 1 do
        local k = (i / (BANDES - 1)) ^ 1.3
        surface.SetDrawColor(28 + 180 * k, 2 + 22 * k, 2 + 12 * k, 255)
        surface.DrawRect(0, math.floor(i * h / BANDES), w, bh)
    end
end

local function NuagesCiel(V, now)
    -- trainees sombres dans le ciel (loin derriere, elles ne bougent presque pas d'un plan a l'autre)
    render.SetMaterial(MAT_FUMEE)
    local o = V.o
    for i = 1, 14 do
        local a = math.rad(V.yaw + 140 + i * 24)
        local d = 3200 + (i % 3) * 500
        local p = o + Vector(math.cos(a) * d, math.sin(a) * d, 500 + (i * 137) % 900)
        local s = 900 + (i * 311) % 700
        render.DrawSprite(p, s * 2.4, s * 0.5, cNuage)
    end
    -- la lune noire
    render.SetMaterial(MAT_DISQUE)
    local pl = o - V.F * 4200 + V.R * 1500 + UP * 2300
    render.DrawSprite(pl, 1500, 1500, Color(255, 60, 40, 90))
    render.DrawSprite(pl, 1150, 1150, Color(0, 0, 0, 255))
end

local function DessinerCroix(V)
    local o, A = V.o, Angle(0, V.yaw, 0)
    render.SetColorMaterial()
    local function Poutre(centre, mins, maxs)
        render.DrawBox(centre, A, mins, maxs, cCroix)
        render.DrawWireframeBox(centre, A, mins, maxs, cFil, true)
    end
    local base = o + V.F * (V.poteauF or 0)
    local tz = V.traverseZ or 98
    Poutre(base, Vector(-6, -6, -40), Vector(6, 6, tz + 52))          -- le poteau, plante dans le sol, contre le dos
    Poutre(base + UP * tz + V.F * 1, Vector(-5, -64, -5), Vector(5, 64, 5))   -- la traverse, derriere les bras
    Poutre(base + UP * (V.piedZ or 22) + V.F * 9, Vector(-3, -11, -3), Vector(9, 11, 3))   -- le repose-pieds
end

local function DessinerSol(V)
    render.SetMaterial(MAT_PLAT)
    render.DrawQuadEasy(V.o + UP * 0.5, UP, 16000, 16000, cSol, 0)
end

local function Essaims()
    -- les essaims du clan, dessines dans notre scene (le moteur ne passe plus par ses crochets)
    local h1 = hook.GetTable().PostDrawOpaqueRenderables
    local h2 = hook.GetTable().PostDrawTranslucentRenderables
    if h1 and h1.ArkAburame_Essaims then h1.ArkAburame_Essaims(false, false) end
    if h2 and h2.ArkAburame_Voiles then h2.ArkAburame_Voiles(false, false) end
end

local cPlaie = Color(95, 0, 0, 255)
local function DessinerSang(V, now, dt)
    render.SetMaterial(MAT_SANG)
    for _, pl in ipairs(V.plaies or {}) do
        local a = now - pl.t0
        render.DrawSprite(pl.p, pl.s, pl.s, cPlaie)
        -- la coulure descend lentement
        local c = math.min(a * 22, 30)
        for j = 1, 4 do
            render.DrawSprite(pl.p - UP * (c * j / 4), pl.s * (0.55 - j * 0.08), pl.s * (0.8 - j * 0.1), cPlaie)
        end
    end
    if #V.sang == 0 then return end
    for i = #V.sang, 1, -1 do
        local s = V.sang[i]
        local a = (now - s.t0) / s.vie
        if a >= 1 then table.remove(V.sang, i) else
            s.v.z = s.v.z - 520 * dt
            s.p:Add(s.v * dt)
            render.DrawSprite(s.p, s.s * (1 + a), s.s * (1 + a), Color(110, 0, 0, 255 * (1 - a)))
        end
    end
end

local cCadre = Color(0, 0, 0, 255)
local function Overlays(V, k, w, h, now)
    -- vignette : les bords haut et bas assombris en douceur (bandes calculees)
    local n, haut = 16, h * 0.2
    for i = 0, n - 1 do
        local a = 170 * (1 - i / n) ^ 2
        local y = i * haut / n
        surface.SetDrawColor(0, 0, 0, a)
        surface.DrawRect(0, y, w, haut / n + 1)
        surface.DrawRect(0, h - y - haut / n, w, haut / n + 1)
    end
    -- coupe entre deux plans : un eclair rouge tres bref
    local coupe = math.min(math.abs(k - 0.27), math.abs(k - 0.62), math.abs(k - 0.85))
    if coupe < 0.018 then
        surface.SetDrawColor(255, 40, 30, 60 * (1 - coupe / 0.018))
        surface.DrawRect(0, 0, w, h)
    end
    -- la fin : l'ecran se ferme sur les insectes
    if k > 0.9 then
        cCadre.a = 255 * Lisse((k - 0.9) / 0.1)
        surface.SetDrawColor(cCadre)
        surface.DrawRect(0, 0, w, h)
    end
end

local dernier = 0
local function Dessiner(V, now)
    local a = now - V.t0
    local k = math.Clamp((a - ENTREE) / math.max(0.3, V.duree - ENTREE), 0, 1)
    local dt = math.Clamp(now - dernier, 0, 0.05)
    dernier = now
    local w, h = ScrW(), ScrH()

    -- les insectes montent sur la victime ; l'essaim du regard se referme a la fin
    if V.montee and V.montee.P then V.montee.P.montee = 0.15 + 0.85 * Lisse(k / 0.95) end
    if V.vue and V.vue.P then V.vue.P.couverture = k > 0.8 and Lisse((k - 0.8) / 0.2) or 0.08 end

    -- les doubles frappent : chacun rejoue sa fente, la lance entre dans la victime au plus fort
    local cibleP = V.o + V.F * 7 + UP * 70
    for _, d in ipairs(V.doubles) do
        local c = ((a * 1.35 + d.phase) % 1)
        d.cycle = 0.22 + 0.42 * c
        d.corps:SetCycle(d.cycle)
        local avant = c > 0.42 and c < 0.5
        if avant and not d.touche then
            d.touche = true
            local impact = V.o + V.F * 12 + V.R * math.Rand(-9, 9) + UP * math.Rand(56, 80)
            Sang(V, impact, V.F, 30)
            Son("physics/flesh/flesh_squishy_impact_hard" .. math.random(1, 4) .. ".wav", 70, math.random(90, 110))
        elseif not avant then d.touche = false end
    end

    -- la victime tressaille a chaque coup (le corps recule contre le poteau puis revient)
    if V.victime and IsValid(V.victime.corps) then
        local s = V.secousse and math.max(0, 1 - (now - V.secousse) / 0.18) or 0
        V.victime.corps:SetPos(V.o + V.F * (7 - 3 * s) + UP * (26 + 1.5 * s))
    end

    render.Clear(150, 14, 10, 255, true, true)
    cam.Start2D()
        DessinerCiel(w, h, now)
    cam.End2D()
    render.ClearDepth()

    local fov = Plan(V, k)
    cam.Start3D(camPos, camAng, fov, 0, 0, w, h, 4, 40000)
        NuagesCiel(V, now)
        DessinerSol(V)
        DessinerCroix(V)

        -- les personnages, eclaires durement (le noir et blanc du Tsukuyomi), marques au pochoir
        render.SetStencilWriteMask(0xFF) render.SetStencilTestMask(0xFF) render.SetStencilReferenceValue(1)
        render.SetStencilCompareFunction(STENCIL_ALWAYS) render.SetStencilPassOperation(STENCIL_REPLACE)
        render.SetStencilFailOperation(STENCIL_KEEP) render.SetStencilZFailOperation(STENCIL_KEEP)
        render.ClearStencil()
        render.SetStencilEnable(true)
        render.SuppressEngineLighting(true)
        render.SetLightingOrigin(V.o + UP * 60)
        render.ResetModelLighting(0.02, 0.02, 0.02)
        local cle = (camAng:Right() * -0.7 + UP * 0.6 + camAng:Forward() * -0.4)
        local function Lumiere(dir, k)
            if dir.x > 0.2 then render.SetModelLighting(BOX_FRONT, k, k, k) elseif dir.x < -0.2 then render.SetModelLighting(BOX_BACK, k, k, k) end
            if dir.y > 0.2 then render.SetModelLighting(BOX_LEFT, k, k, k) elseif dir.y < -0.2 then render.SetModelLighting(BOX_RIGHT, k, k, k) end
            if dir.z > 0.2 then render.SetModelLighting(BOX_TOP, k, k, k) elseif dir.z < -0.2 then render.SetModelLighting(BOX_BOTTOM, k, k, k) end
        end
        Lumiere(cle, 2.2)
        DessinerPerso(V.victime)
        -- les doubles : des silhouettes noires (le liseré clair vient de la lumiere de contre-jour)
        render.ResetModelLighting(0, 0, 0)
        Lumiere(-camAng:Forward() + UP * 0.3, 1.1)
        render.MaterialOverride(MAT_BLANC)
        render.SetColorModulation(0.05, 0.045, 0.05)
        for _, d in ipairs(V.doubles) do DessinerPerso(d) end
        render.SetColorModulation(1, 1, 1)
        render.MaterialOverride(nil)
        render.SuppressEngineLighting(false)
        render.SetStencilEnable(false)

        -- les lances (apres les doubles : leurs mains sont posees)
        render.SetMaterial(MAT_PLAT)
        for _, d in ipairs(V.doubles) do
            local m = MainsDe(d.corps)
            if m then
                local dir = (cibleP - m):GetNormalized()
                Pique(m - dir * 30, m + dir * 92, 2.2)
            end
        end
    cam.End3D()

    -- le noir et blanc : seulement sur les personnages (pochoir), le ciel reste rouge
    render.SetStencilEnable(true)
    render.SetStencilCompareFunction(STENCIL_EQUAL)
    render.SetStencilPassOperation(STENCIL_KEEP)
    DrawColorModify({ ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
        ["$pp_colour_brightness"] = -0.04, ["$pp_colour_contrast"] = 1.9, ["$pp_colour_colour"] = 0,
        ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0 })
    render.SetStencilEnable(false)

    cam.Start3D(camPos, camAng, fov, 0, 0, w, h, 4, 40000)
        Essaims()
        DessinerSang(V, now, dt)
    cam.End3D()

    cam.Start2D()
        Overlays(V, k, w, h, now)
    cam.End2D()
end

hook.Add("RenderScene", "ArkCalvaire_Illusion", function()
    if not V then return end
    local now = CurTime()
    local a = now - V.t0
    if a >= V.duree + SORTIE or not IsValid(V.cible) or not V.cible:Alive() then C.Finir() return end
    if a < ENTREE or a > V.duree then return end
    Dessiner(V, now)
    return true
end)

-- entree et sortie, dans le monde reel : voile rouge, flash au retour
hook.Add("HUDPaint", "ArkCalvaire_Voile", function()
    if not V then return end
    local a = CurTime() - V.t0
    local w, h = ScrW(), ScrH()
    if a < ENTREE then
        surface.SetDrawColor(120, 0, 0, 200 * Lisse(a / ENTREE))
        surface.DrawRect(0, 0, w, h)
    elseif a > V.duree then
        local k = (a - V.duree) / SORTIE
        surface.SetDrawColor(255, 230, 230, 255 * (1 - Lisse(k)))
        surface.DrawRect(0, 0, w, h)
    end
end)

net.Receive("ArkCalvaire", function()
    local cible = net.ReadEntity()
    local lanceur = net.ReadEntity()
    local t0 = net.ReadFloat()
    local duree = net.ReadFloat()
    if not IsValid(cible) then return end
    local moi = LocalPlayer()
    if cible ~= moi then Exterieur(cible, lanceur, duree) end
    local cfg = Cfg()
    sound.Play(cfg.son_ailes or "", cible:EyePos(), 75, 90, 1)
    if cible == moi then Commencer(cible, lanceur, t0, duree) end
end)

-- ── le reveil etourdi (02/12/2026) : la tete tourne encore ──────────────────────────────────────────────────────
-- Les autres : quelques kikaichu tournent au-dessus de sa tete. La victime : le vertige du catalogue d'effets
-- (ARK_FX), attenue. Sobre : rien d'autre ne change au rendu de l'illusion.
local reveils = {}         -- [victime] = { es, ancre, fin }
local VERTIGE_FORCE = 0.6
local HAUT_TETE = Vector(0, 0, 16)

local function FinReveil(cible, vite)
    local r = reveils[cible]
    if not r then return end
    reveils[cible] = nil
    if r.es then r.es:Dissiper(vite and 0.3 or 0.6) end
end

hook.Add("Think", "ArkCalvaire_Reveil", function()
    if next(reveils) == nil then return end
    local now = CurTime()
    for cible, r in pairs(reveils) do
        if not IsValid(cible) or not cible:Alive() or now >= r.fin then
            FinReveil(cible, true)
        else
            r.ancre:Set(cible:EyePos())
            r.ancre:Add(HAUT_TETE)
        end
    end
end)

net.Receive("ArkCalvaireReveil", function()
    local cible = net.ReadEntity()
    local duree = net.ReadFloat()
    if not IsValid(cible) or duree <= 0 then return end
    if cible == LocalPlayer() then
        if ARK_FX and ARK_FX.JouerLocal then ARK_FX.JouerLocal("vertige", VERTIGE_FORCE, duree) end
        return
    end
    local ES = ARK_ESSAIM
    if not ES then return end
    FinReveil(cible, true)
    local ancre = cible:EyePos() + HAUT_TETE
    local es = ES.Creer({ pos = ancre, ancre = ancre, forme = "disque", grappes = 6, voile = 0, naissance = 0.3,
        params = { rayon = 15, rotation = 2.2, houle = 2, epaisseur = 3, echelle = 0.16 } })
    reveils[cible] = { es = es, ancre = ancre, fin = CurTime() + duree }
end)

-- coupee avant son terme (mort, depart ou changement de personnage d'un des deux) : l'essaim de la tete se dissipe,
-- la victime revient tout de suite (le flash de sortie joue) ; un reveil etourdi en cours s'arrete aussi
net.Receive("ArkCalvaireFin", function()
    local cible = net.ReadEntity()
    local tete = tetes[cible]
    if tete then
        tetes[cible] = nil
        tete:Dissiper(0.4)
    end
    FinReveil(cible, true)
    if cible == LocalPlayer() and ARK_FX and ARK_FX.CouperLocal then ARK_FX.CouperLocal("vertige") end
    if V and V.cible == cible then V.duree = math.max(0, math.min(V.duree, CurTime() - V.t0)) end
end)

hook.Add("ShutDown", "ArkCalvaire_Fin", function() C.Finir() end)

