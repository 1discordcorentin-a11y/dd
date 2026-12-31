-- oink.industries
-- lua source: addons/lp_bar/lua/lp_bar/cl_preparation.lua
--[[-------------------------------------------------------------------------
    lp_bar 1.3.0 : station du bar et PRÉPARATION animée (client)
    Appelé par la station (lp_bar_station, ENT:Draw ; 2.0.0). Rien n'est envoyé en continu : chaque client rejoue la recette (sh_recettes.lua)
    à partir de 4 valeurs NW2 du comptoir (boisson, fin, durée, place de service).
    - Station : tireuse (+ levier), machine à café, seau à glaçons, dessinés à côté de la caisse.
    - Objets : modèles client réutilisés (un par chemin), placés puis dessinés à chaque image ; ce qui monte de sous le
      comptoir est coupé au niveau du plateau (plan de coupe).
    - Liquides : volume du verre coupé à la hauteur du liquide (plan de coupe) + disque de surface à la bonne largeur
      (profils de sh_profils.lua) ; mousse de bière = second volume un peu plus étroit.
    - Jets : faisceau courbe (matériau lp_bar/jet) du goulot / bec jusqu'à la surface du liquide.
    - Sons, gestes du barman, vapeur, pschitt : déclenchés une fois par préparation.
    Coût : seulement près d'un comptoir (Config.Station.Distance) ; ~4 modèles pour la station, ~6 à 12 pendant une préparation.
---------------------------------------------------------------------------]]
local B = LPBar
local cfg = B.Config
local ST = cfg.Station
local CT = CurTime

---------------------------------------------------------------- modèles et matériaux
local dispo, modeles = {}, {}
local function modele(cle)
    local chemin = B.MPrep[cle] or cle
    if dispo[chemin] == nil then dispo[chemin] = file.Exists(chemin, "GAME") end
    if not dispo[chemin] then return nil end
    local m = modeles[chemin]
    if not IsValid(m) then
        m = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
        if not IsValid(m) then dispo[chemin] = false return nil end
        m:SetNoDraw(true)
        modeles[chemin] = m
    end
    return m
end
-- le pack ≥ 1.3.0 est-il là ? (sinon : pas d'animation, l'enseigne garde sa barre de préparation)
function B.PrepDisponible() return modele("pinte") ~= nil and modele("vol_pinte") ~= nil end

local mats = {}
local function mat(nom)
    local m = mats[nom]
    if not m then m = Material("models/libertyparis/bar/" .. nom) mats[nom] = m end
    return m
end
local JET = Material("lp_bar/jet")

local function dessiner(cle, pos, ang, materiau, echelle)
    local m = modele(cle)
    if not m then return end
    m:SetPos(pos)
    m:SetAngles(ang)
    if echelle then
        local mx = Matrix()
        mx:Scale(echelle)
        m:EnableMatrix("RenderMultiply", mx)
    end
    m:SetupBones()
    if materiau then render.MaterialOverride(materiau) end
    m:DrawModel()
    if materiau then render.MaterialOverride(nil) end
    if echelle then m:DisableMatrix("RenderMultiply") end
end

---------------------------------------------------------------- interpolation
local function lisse(k) return k * k * (3 - 2 * k) end
local function evaluer(cles, t, lineaire)
    local n = #cles
    if t <= cles[1][1] then return cles[1][2], cles[1][3] end
    for i = 1, n - 1 do
        local a, b = cles[i], cles[i + 1]
        if t <= b[1] then
            local k = (t - a[1]) / math.max(b[1] - a[1], 1e-4)
            if not lineaire then k = lisse(k) end
            return LerpVector(k, a[2], b[2]), LerpAngle(k, a[3], b[3])
        end
    end
    return cles[n][2], cles[n][3]
end
local function niveau(cles, t)
    if not cles or #cles == 0 then return 0 end
    if t <= cles[1][1] then return cles[1][2] end
    for i = 1, #cles - 1 do
        local a, b = cles[i], cles[i + 1]
        if t <= b[1] then return Lerp((t - a[1]) / math.max(b[1] - a[1], 1e-4), a[2], b[2]) end
    end
    return cles[#cles][2]
end
local function rayon(prof, z)
    local p = prof.pts
    if z <= p[1][2] then return p[1][1] end
    for i = 1, #p - 1 do
        if z <= p[i + 1][2] then return Lerp((z - p[i][2]) / math.max(p[i + 1][2] - p[i][2], 1e-4), p[i][1], p[i + 1][1]) end
    end
    return p[#p][1]
end

---------------------------------------------------------------- scène d'un comptoir
-- position / angle monde de chaque objet visible à l'instant t (parents d'abord)
local function placer(sc, t, bp, ba)
    local etat = {}
    local parId = sc.parId
    local function calc(o)
        if etat[o.id] ~= nil then return etat[o.id] end
        local p, a = evaluer(o.cles, t, o.lisse == false)
        local op, oa = bp, ba
        if o.parent then
            local par = parId[o.parent]
            local e = par and calc(par)
            if not e then etat[o.id] = false return false end
            op, oa = e.pos, e.ang
        end
        local wp, wa = LocalToWorld(p, a, op, oa)
        etat[o.id] = { pos = wp, ang = wa, visible = t >= (o.de or 0) and t < (o.a or math.huge), o = o }
        return etat[o.id]
    end
    for _, o in ipairs(sc.objets) do calc(o) end
    return etat
end

local function hauteurLiquide(l, t)
    local prof = B.Profils[l.profil]
    if not prof then return nil end
    local c = l.couches[1]
    local n = math.Clamp(niveau(c.niveaux, t), 0, 1)
    return prof, prof.fond + n * (prof.haut - prof.fond), n
end

local function dessinerLiquide(l, e, t)
    local prof, h, n = hauteurLiquide(l, t)
    if not prof or n <= 0.002 then return end
    local c = l.couches[1]
    local materiau = (c.bascule and t >= c.bascule[1]) and c.bascule[2] or c.mat
    local up = e.ang:Up()
    local volume = "vol_" .. l.profil
    -- mousse (bière) : volume un peu plus étroit, de la surface du liquide jusqu'au haut de la mousse
    local hMousse = h
    if l.mousse then
        local f = math.max(0, niveau(l.mousse.niveaux, t))
        hMousse = math.min(prof.haut, h + f * (prof.haut - prof.fond))
        if hMousse > h + 0.01 then
            local top = e.pos + up * hMousse
            render.PushCustomClipPlane(-up, -up:Dot(top))
            dessiner(volume, e.pos, e.ang, mat(l.mousse.mat), Vector(0.965, 0.965, 1))
            render.PopCustomClipPlane()
        end
    end
    local top = e.pos + up * h
    render.PushCustomClipPlane(-up, -up:Dot(top))
    dessiner(volume, e.pos, e.ang, mat(materiau))
    render.PopCustomClipPlane()
    -- surface : disque à la largeur intérieure (mousse ou liquide)
    local zs = hMousse > h + 0.01 and hMousse or h
    local r = rayon(prof, zs) * (zs > h + 0.01 and 0.965 or 1)
    local surf = (zs > h + 0.01 and l.mousse.mat) or l.surface or materiau
    dessiner("surface", e.pos + up * zs, e.ang, mat(surf), Vector(r, r, 1))
end

local function dessinerJet(j, etat, sc, t, bp, ba)
    local k = math.min(math.Clamp((t - j.de) / 0.15, 0, 1), math.Clamp((j.a - t) / 0.15, 0, 1))
    if k <= 0 then return end
    local depart, dir
    if j.src then
        local e = etat[j.src]
        if not e or not e.visible then return end
        depart = LocalToWorld(j.bout, Angle(), e.pos, e.ang)
        dir = e.ang:Up()
    else
        depart = LocalToWorld(j.srcpos, Angle(), bp, ba)
        dir = -ba:Up()
    end
    local arrivee
    if j.verre then
        local e = etat[j.verre]
        local l = sc.liqParVerre[j.verre]
        if not e or not l then return end
        local _, h = hauteurLiquide(l, t)
        arrivee = e.pos + e.ang:Up() * (h or 0)
    else
        arrivee = LocalToWorld(j.cible, Angle(), bp, ba)
    end
    -- courbe : sortie dans l'axe du goulot puis chute (Bézier quadratique)
    local ctrl = depart + dir * math.min(2, depart:Distance(arrivee) * 0.3)
    local n = 9
    render.SetMaterial(JET)
    render.StartBeam(n)
    local defil = -RealTime() * 3
    for i = 0, n - 1 do
        local s = i / (n - 1)
        local p = (1 - s) ^ 2 * depart + 2 * (1 - s) * s * ctrl + s * s * arrivee
        local ond = math.sin(RealTime() * 30 + i * 1.7) * 0.03 * s
        render.AddBeam(p + Vector(ond, ond, 0), (j.largeur or 0.4) * k * (1 - 0.35 * s), s * 1.5 + defil, j.couleur)
    end
    render.EndBeam()
end

local function effets(ent, sc, etat, t, bp, ba)
    for i, f in ipairs(sc.effets) do
        if t >= f.de and t < f.a then
            local pos = f.obj and etat[f.obj] and LocalToWorld(f.pos, Angle(), etat[f.obj].pos, etat[f.obj].ang) or LocalToWorld(f.pos, Angle(), bp, ba)
            ent.LPEmetteur = ent.LPEmetteur or ParticleEmitter(pos)
            local em = ent.LPEmetteur
            if f.type == "vapeur" then
                if RealTime() > (ent.LPVapeur or 0) then
                    ent.LPVapeur = RealTime() + 0.05
                    local p = em:Add("particle/particle_smokegrenade", pos + VectorRand() * 0.3)
                    if p then
                        p:SetVelocity(Vector(math.Rand(-1.5, 1.5), math.Rand(-1.5, 1.5), math.Rand(6, 11)))
                        p:SetDieTime(math.Rand(1.0, 1.6)) p:SetStartAlpha(55) p:SetEndAlpha(0)
                        p:SetStartSize(0.5) p:SetEndSize(math.Rand(2.5, 4)) p:SetColor(240, 240, 240) p:SetRoll(math.Rand(0, 360))
                        p:SetAirResistance(30)
                    end
                end
            elseif f.type == "pschitt" and not ent.LPFaits["eff" .. i] then
                ent.LPFaits["eff" .. i] = true
                for _ = 1, 14 do
                    local p = em:Add("particle/particle_smokegrenade", pos)
                    if p then
                        p:SetVelocity(VectorRand() * 6 + Vector(0, 0, 10))
                        p:SetDieTime(math.Rand(0.4, 0.8)) p:SetStartAlpha(90) p:SetEndAlpha(0)
                        p:SetStartSize(0.3) p:SetEndSize(math.Rand(1.2, 2.2)) p:SetColor(250, 250, 250)
                        p:SetAirResistance(60)
                    end
                end
            end
        end
    end
end

-- sons et gestes : une seule fois par préparation (pas rejoués si on arrive en cours de route depuis longtemps)
local function evenements(ent, sc, t)
    for i, s in ipairs(sc.sons) do
        if t >= s[1] and not ent.LPFaits["s" .. i] then
            ent.LPFaits["s" .. i] = true
            if t - s[1] < 0.4 then ent:EmitSound(s[2], 62, s[4] or 100, s[3] or 0.7) end
        end
    end
    local barman = ent.Getowning_ent and ent:Getowning_ent()
    for i, g in ipairs(sc.gestes) do
        if t >= g[1] and not ent.LPFaits["g" .. i] then
            ent.LPFaits["g" .. i] = true
            if t - g[1] < 0.4 and IsValid(barman) and g[2] ~= 0 and barman:GetPos():DistToSqr(ent:GetPos()) < 300 * 300 then
                barman:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, g[2], true)
            end
        end
    end
end

local function preparer(sc)
    sc.parId, sc.liqParVerre = {}, {}
    for _, o in ipairs(sc.objets) do sc.parId[o.id] = o end
    for _, l in ipairs(sc.liquides) do sc.liqParVerre[l.verre] = l end
    return sc
end

-- la scène en cours (ou la dernière, gardée un instant jusqu'à l'arrivée du vrai verre)
local function sceneCourante(ent)
    local fin, dur = ent:GetNW2Float("lpbar_prepfin", 0), ent:GetNW2Float("lpbar_prepdur", 0)
    if fin <= 0 or dur <= 0 then return nil end
    local maintenant = CT()
    local idx, place = ent:GetNW2Int("lpbar_prepb", 0), ent:GetNW2Int("lpbar_prepslot", 1)
    local service = ST.Service[place] or ST.Service[1]
    if maintenant >= fin then
        -- fini : on garde la dernière image jusqu'à ce que le vrai verre apparaisse (au plus 1 s)
        if maintenant > fin + 1 then return nil end
        for _, v in ipairs(ents.FindInSphere(ent:LocalToWorld(service + Vector(0, 0, ST.Hauteur or 0)), 4)) do
            if v:GetClass() == "lp_bar_verre" then return nil end
        end
    end
    local cle = idx .. ":" .. place .. ":" .. fin
    if ent.LPCle ~= cle then
        local b = B.Boisson(idx)
        local sc = b and B.Scene(b, service)
        ent.LPCle, ent.LPScene, ent.LPFaits = cle, sc and preparer(sc) or nil, {}
    end
    return ent.LPScene, math.min(maintenant - (fin - dur), dur)
end

---------------------------------------------------------------- entrée : appelée par le comptoir à chaque image
function B.DessinerComptoir(ent)
    if not ST then return end
    -- 2.0.0 : repère = dessus du plan de travail de la station
    local bp, ba = ent:LocalToWorld(Vector(0, 0, ST.Hauteur or 0)), ent:GetAngles()
    if EyePos():DistToSqr(bp) > ST.Distance ^ 2 then return end
    local sc, t = sceneCourante(ent)
    if sc and not B.PrepDisponible() then sc = nil end

    -- station
    if ST.Afficher then
        local tp, ta = LocalToWorld(ST.Tireuse.Pos, ST.Tireuse.Ang, bp, ba)
        dessiner("tireuse", tp, ta)
        local angLevier = sc and #sc.levier > 0 and niveau(sc.levier, t) or 0
        local pivot = B.Tireuse and B.Tireuse.Pivot or Vector(2.6, 0, 17.3)
        local lp, la = LocalToWorld(pivot, Angle(angLevier, 0, 0), tp, ta)
        dessiner("levier", lp, la)
        local cp, ca = LocalToWorld(ST.Cafe.Pos, ST.Cafe.Ang, bp, ba)
        dessiner("machine", cp, ca)
        dessiner("seau", LocalToWorld(ST.Seau, Angle(), bp, ba), ba)
    end
    if not sc then return end

    evenements(ent, sc, t)
    local etat = placer(sc, t, bp, ba)

    -- objets (coupés au niveau du plateau : ils « montent de derrière le comptoir »)
    local up = ba:Up()
    local ancien = render.EnableClipping(true)
    render.PushCustomClipPlane(up, up:Dot(bp) - 0.05)
    local verres = {}
    for _, o in ipairs(sc.objets) do
        local e = etat[o.id]
        if e and e.visible then
            if sc.liqParVerre[o.id] then verres[#verres + 1] = e      -- les verres après leur liquide (transparents)
            else dessiner(o.mdl, e.pos, e.ang) end
        end
    end
    render.PopCustomClipPlane()
    for _, l in ipairs(sc.liquides) do
        local e = etat[l.verre]
        if e and e.visible then dessinerLiquide(l, e, t) end
    end
    render.PushCustomClipPlane(up, up:Dot(bp) - 0.05)
    for _, e in ipairs(verres) do dessiner(e.o.mdl, e.pos, e.ang) end
    render.PopCustomClipPlane()
    render.EnableClipping(ancien)

    for _, j in ipairs(sc.jets) do
        if t >= j.de and t <= j.a then dessinerJet(j, etat, sc, t, bp, ba) end
    end
    effets(ent, sc, etat, t, bp, ba)
end

function B.NettoyerComptoir(ent)
    if ent.LPEmetteur then ent.LPEmetteur:Finish() ent.LPEmetteur = nil end
end

