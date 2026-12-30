-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_katsuyu_division.lua
-- Symbiose : separation voilee de brume, reptation au sol, puis ascension du porteur.
-- Presentation uniquement. Deux modeles reutilises par salve au maximum,
-- 3 salves proches, 12 fragments par salve ; aucune entite serveur supplementaire.
if not CLIENT then return end
local K = ARK_KATSUYU
if K.ViderDivisions then K.ViderDivisions() end

local MODEL = "models/slayn/arkaia/arkaia_katsuyu/arkaia_katsuyu.mdl"
local DUREE, DISTANCE2, MAX_SALVES = 20, 1732 * 1732, 3
local SOL_VITESSE, MONTEE_DUREE = 52, 3.1
local salves, masques = {}, {}
local blanc, bleu = Color(227, 249, 250), Color(126, 214, 233)
local filament = CreateMaterial("arkaia_katsuyu_filament", "UnlitGeneric", {
    ["$basetexture"] = "models/debug/debugwhite", ["$vertexcolor"] = "1",
    ["$vertexalpha"] = "1", ["$translucent"] = "1",
})
local halo = Material("sprites/light_glow02_add")
local textureOmbre = Material("particle/particle_smokegrenade"):GetTexture("$basetexture")
local ombre = textureOmbre and CreateMaterial("arkaia_katsuyu_appui", "UnlitGeneric", {
    ["$basetexture"] = textureOmbre:GetName(), ["$vertexcolor"] = "1",
    ["$vertexalpha"] = "1", ["$translucent"] = "1", ["$nocull"] = "1",
})
local couleurOmbre = Color(16, 23, 26, 65)
local osCorps = { "bone03", "bone04", "bone05", "bone07", "bone08", "bone09" }
local sequences = { "repos", "repos_calme", "Katsuyu_Idle_Loop.smd", "Katsuyu_Idle_Loop" }
local sequencesSol = { "ramper", "Katsuyu_Idle_Loop.smd", "Katsuyu_Idle_Loop" }
local haut = Vector(0, 0, 1)
local petitesMins, petitesMaxs = Vector(-1.5, -1.5, 0), Vector(1.5, 1.5, 3)
local osMontee = { "ValveBiped.Bip01_R_Foot", "ValveBiped.Bip01_R_Calf",
    "ValveBiped.Bip01_R_Thigh", "ValveBiped.Bip01_Spine1", "ValveBiped.Bip01_Spine2" }
local hauteursMontee = { 3, 18, 35, 43, 52 }

local function Doux(t)
    t = math.Clamp(t, 0, 1)
    return t * t * (3 - 2 * t)
end

local function Valide(p)
    return IsValid(p) and p:IsPlayer() and p:Alive() and not p:IsDormant()
end

local function OsCourbes(m)
    local pose = m._poseCourbe
    if not pose then return end
    for i, id in ipairs(m._osCourbes) do
        if id then m:SetBoneMatrix(id, pose[i]) end
    end
end

local function CreerModele(mere)
    local I = K.Presentation and K.Presentation()
    local miniature = not mere and I and I.anatomique
    local m = ClientsideModel(miniature and I.modele or MODEL, RENDERGROUP_OPAQUE)
    if not IsValid(m) then return end
    m:SetNoDraw(true)
    m:DrawShadow(false)
    for _, nom in ipairs(sequences) do
        local id = m:LookupSequence(nom)
        if id and id >= 0 and string.lower(m:GetSequenceName(id) or "") == string.lower(nom) then
            m:ResetSequence(id)
            m:SetPlaybackRate(0)
            m._repos = id
            m._ramper = id
            m._miniature = miniature
            if miniature then
                m._osCourbes = {}
                for i = 1, 9 do m._osCourbes[i] = m:LookupBone(string.format("arkaia_corps_%02d", i - 1)) or false end
                m._osCourbes[10] = m:LookupBone("arkaia_antenne_g") or false
                m._osCourbes[11] = m:LookupBone("arkaia_antenne_d") or false
                m:AddCallback("BuildBonePositions", OsCourbes)
                local naissance = m:LookupSequence("bourgeon")
                if naissance and naissance >= 0 and m:GetSequenceName(naissance) == "bourgeon" then m._naissance = naissance end
            end
            for _, marche in ipairs(sequencesSol) do
                local sid = m:LookupSequence(marche)
                if sid and sid >= 0 and string.lower(m:GetSequenceName(sid) or "") == string.lower(marche) then
                    m._ramper = sid
                    break
                end
            end
            return m
        end
    end
    -- Ne jamais laisser jouer l'attaque par defaut si le modele charge mal.
    m:Remove()
end

local function Nettoyer(f)
    if IsValid(f.modele) then f.modele:Remove() end
    if IsValid(f.mere) then f.mere:Remove() end
    if masques[f.cible] == f then masques[f.cible] = nil end
    if masques[f.lanceur] == f then masques[f.lanceur] = nil end
end

function K.ViderDivisions()
    for i = #salves, 1, -1 do Nettoyer(salves[i]); salves[i] = nil end
end

function K.DivisionMasque(p)
    local f = masques[p]
    return f ~= nil and CurTime() < f.debut + DUREE
end

local function Brume(pos, taille, nombre)
    local em = ParticleEmitter(pos, false)
    if not em then return end
    for i = 1, nombre do
        local p = em:Add("particle/particle_smokegrenade", pos)
        if p then
            local phase = i * 2.39996
            p:SetVelocity(Vector(math.cos(phase) * 9, math.sin(phase) * 9, 5 + i % 4))
            p:SetDieTime(0.8 + i % 3 * 0.12)
            p:SetStartAlpha(165)
            p:SetEndAlpha(0)
            p:SetStartSize(taille)
            p:SetEndSize(taille * 1.45)
            p:SetRoll(phase)
            p:SetRollDelta(0.1)
            p:SetColor(240, 244, 246)
            p:SetAirResistance(35)
            p:SetLighting(false)
        end
    end
    em:Finish()
end

-- Un diagnostic lisible par le banc local, sans conserver les joueurs partis.
function K.EtatDivisions()
    local modeles, fragments = 0, 0
    for _, f in ipairs(salves) do
        modeles = modeles + (IsValid(f.modele) and 1 or 0) + (IsValid(f.mere) and 1 or 0)
        fragments = fragments + #f.fragments
    end
    return #salves, modeles, fragments
end

local function Gouttes(pos, n, force)
    local em = ParticleEmitter(pos, false)
    if not em then return end
    for i = 1, n do
        local p = em:Add("effects/splash2", pos)
        if p then
            local a = i * 2.39996
            p:SetVelocity(Vector(math.cos(a) * force, math.sin(a) * force, 12 + i % 4 * 7))
            p:SetDieTime(0.32 + i % 4 * 0.08)
            p:SetStartAlpha(135)
            p:SetEndAlpha(0)
            p:SetStartSize(1.3 + i % 3 * 0.6)
            p:SetEndSize(0.2)
            p:SetColor(187, 230, 242)
            p:SetGravity(Vector(0, 0, -100))
            p:SetAirResistance(30)
            p:SetCollide(false)
            p:SetLighting(true)
        end
    end
    em:Finish()
end

local function Source(f)
    if IsValid(f.invocation) and IsValid(f.invocation.VisualEnt) then
        return f.invocation.VisualEnt, f.invocation:GetNWFloat("Ark_KatsuyuScale", 1)
    end
    local animal = f.lanceur.ARK_Animal
    if IsValid(animal) and animal:GetModel() == MODEL and not f.lanceur:GetNWBool("ARK_HideAnimal", false) then
        return animal, animal._ArkRenderScale or 0.6
    end
end

local function Arriver(f, p)
    if masques[p] ~= f then return end
    masques[p] = nil
    if not Valide(p) or not p:GetNWBool("ArkKatsuyuPorte", false) then return end
    local pos = K.Placement(p)
    if pos then
        Gouttes(pos, 12, 17)
        sound.Play("slayn/arkaia/arkaia_ab_battle/water_splash_01.wav", pos, 60, 130, 0.2)
    end
    if K.ParticuleSoin then K.ParticuleSoin(p) end
end

local function Demarrer(lanceur, cible, invocation, propre, debut)
    if not Valide(lanceur) or not Valide(cible) or not K.Placement then return end
    local age = CurTime() - debut
    if age > 1 or age < -0.5 then return end
    local eye = EyePos()
    if eye:DistToSqr(lanceur:GetPos()) > DISTANCE2 and eye:DistToSqr(cible:GetPos()) > DISTANCE2 then return end
    -- Le trop-plein retrouve immediatement son rendu permanent, jamais une epaule vide.
    if #salves >= MAX_SALVES then Nettoyer(salves[1]); table.remove(salves, 1) end
    local m = CreerModele()
    if not m then return end
    local f = { lanceur = lanceur, cible = cible, invocation = invocation, propre = propre,
        debut = debut, modele = m, fragments = {}, prochainCull = 0, dernierTemps = CurTime(),
        restant = {}, chemins = {}, filtre = { lanceur, cible },
        persoA = lanceur:GetNWInt("CharacterId", 0), persoB = cible:GetNWInt("CharacterId", 0) }
    if IsValid(invocation) then f.filtre[#f.filtre + 1] = invocation end
    local source, echelle = Source(f)
    if not IsValid(source) then
        f.mere = CreerModele(true)
        if not IsValid(f.mere) then m:Remove(); return end
        local a = Angle(0, lanceur:EyeAngles().y, 0)
        local p = lanceur:GetPos() + a:Forward() * 38 + a:Right() * 28
        local tr = util.TraceLine({ start = p + Vector(0, 0, 40), endpos = p - Vector(0, 0, 100),
            filter = { lanceur, cible }, mask = MASK_SOLID_BRUSHONLY })
        f.origine, f.angle = tr.Hit and tr.HitPos or p, a
        source, echelle = f.mere, 0.28
        source:SetPos(f.origine)
        source:SetAngles(a)
    end
    f.source, f.echelle = source, echelle
    f.os = {}
    for i, nom in ipairs(osCorps) do f.os[i] = source:LookupBone(nom) or 0 end
    local n = eye:DistToSqr(source:GetPos()) < 700 * 700 and 12 or 6
    for i = 1, n do
        local phase = i * 2.39996
        local soi = propre and i > n - 3
        local dernier = (soi and i == n) or (not soi and i == (propre and n - 3 or n))
        f.fragments[i] = { p = Vector(), a = Angle(), mtx = Matrix(), taille = Vector(),
            ancre = Vector(), depart = Vector(), cote = Vector(math.cos(phase), math.sin(phase), 0),
            os = f.os[(i - 1) % #f.os + 1], retard = 0.08 + i * 0.055 + (i % 3) * 0.08,
            echelle = m._miniature and (0.044 + i % 4 * 0.004) or (0.055 + i % 4 * 0.006), destination = soi and lanceur or cible,
            dernier = dernier, etat = "naissance", prochainSol = 0,
            sol = Vector(), ombre = Vector(), normale = Vector(0, 0, 1), cycle = (i * 0.381966) % 1,
            periode = 1.18 + (i % 5) * 0.09, vitesse = 0.9 + (i % 4) * 0.07,
            pose = {}, tangente = Vector(), surface = Vector(), point = Vector(), antenne = Matrix() }
        if m._miniature then
            for j = 1, 11 do f.fragments[i].pose[j] = Matrix() end
        end
        local p = soi and lanceur or cible
        f.restant[p] = (f.restant[p] or 0) + 1
    end
    f.mtx, f.taille = Matrix(), Vector()
    salves[#salves + 1] = f
    masques[cible] = f
    if propre then masques[lanceur] = f end
    local I = K.Interne() or {}
    sound.Play(I.son_pose or "slayn/arkaia/arkaia_ermites_limace/limace_split.wav",
        source:GetPos(), I.son_niveau or 70, 103, 0.7)
end

-- Courbe continue du pied a l'epaule. Les extremites ont des tangentes
-- explicites ; la petite se couche progressivement en haut du torse.
local function Courbe(c, v, pos, dir, normale)
    local u = math.Clamp(v, 0, 1) * 5
    local i = math.min(5, math.floor(u) + 1)
    local t = u - i + 1
    local p0, p1, p2, p3 = c.points[i - 1], c.points[i], c.points[i + 1], c.points[i + 2]
    local t2, t3 = t * t, t * t * t
    local a, b, d, e = (-t + 2*t2 - t3)*0.5, (2 - 5*t2 + 3*t3)*0.5, (t + 4*t2 - 3*t3)*0.5, (-t2 + t3)*0.5
    pos:SetUnpacked(p0.x*a + p1.x*b + p2.x*d + p3.x*e, p0.y*a + p1.y*b + p2.y*d + p3.y*e, p0.z*a + p1.z*b + p2.z*d + p3.z*e)
    a, b, d, e = -1+4*t-3*t2, -10*t+9*t2, 1+8*t-9*t2, -2*t+3*t2
    dir:SetUnpacked(p0.x*a + p1.x*b + p2.x*d + p3.x*e, p0.y*a + p1.y*b + p2.y*d + p3.y*e, p0.z*a + p1.z*b + p2.z*d + p3.z*e)
    dir:Normalize()
    local f = Doux((v - 0.72) / 0.28)
    normale:SetUnpacked(Lerp(f,c.normale.x,c.haut.x),Lerp(f,c.normale.y,c.haut.y),Lerp(f,c.normale.z,c.haut.z))
    -- Une normale orthogonale au trajet evite les roulis brusques.
    local produit = normale:Dot(dir)
    normale:SetUnpacked(normale.x-dir.x*produit,normale.y-dir.y*produit,normale.z-dir.z*produit); normale:Normalize()
end

local function Parametre(c, distance)
    local d = math.Clamp(distance, 0, 1) * c.longueur
    for i = 2, #c.longueurs do
        if d <= c.longueurs[i] then
            return ((i - 2) + (d - c.longueurs[i - 1]) / math.max(0.001, c.longueurs[i] - c.longueurs[i - 1])) / 25
        end
    end
    return 1
end

net.Receive("ArkKatsuyuDivision", function()
    local lanceur, cible, invocation = net.ReadEntity(), net.ReadEntity(), net.ReadEntity()
    local propre, debut = net.ReadBool(), net.ReadFloat()
    Demarrer(lanceur, cible, invocation, propre, debut)
end)

local function Annulee(f, t)
    if not IsValid(f.modele) then return true end
    if not Valide(f.lanceur) or not Valide(f.cible) then return true end
    if f.lanceur:GetPos():DistToSqr(f.cible:GetPos()) > 1200 * 1200 then return true end
    if f.lanceur:GetNWInt("CharacterId", 0) ~= f.persoA or f.cible:GetNWInt("CharacterId", 0) ~= f.persoB then return true end
    local porte = f.cible:GetNWBool("ArkKatsuyuPorte", false)
    if porte then f.drapeauVu = true end
    return not porte and (f.drapeauVu or t > 0.6)
end

-- Les os sont resolus une seule fois par modele de porteur, puis suivis en monde.
local function Chemin(f, p)
    local c = f.chemins[p]
    if not c or c.modele ~= p:GetModel() then
        c = { modele = p:GetModel(), os = {}, points = {}, longueurs = {}, sonde = Vector(), precedent = Vector(), direction = Vector(), surface = Vector() }
        for i, nom in ipairs(osMontee) do c.os[i] = p:LookupBone(nom) or false end
        f.chemins[p] = c
    end
    local fin, angle, scale = K.Placement(p)
    if not fin then return end
    local ratio = p:GetModelScale()
    local droite = p:GetAngles():Right()
    local racine = p:GetPos()
    for i = 1, #osMontee do
        local matrice = c.os[i] and p:GetBoneMatrix(c.os[i])
        local pos = matrice and matrice:GetTranslation() or racine + haut * (hauteursMontee[i] * ratio)
        c.points[i] = pos + droite * ((i < 4 and 3.6 or 9.5) * ratio)
    end
    c.points[6], c.angle, c.scale, c.normale, c.haut = fin, angle, scale, droite, angle:Up()
    c.points[0] = c.points[1] - haut * (5 * ratio)
    c.points[7] = c.points[5] + angle:Forward() * (12 * ratio)
    c.longueurs[1], c.longueur = 0, 0
    c.precedent:Set(c.points[1])
    for i = 1, 25 do
        Courbe(c, i / 25, c.sonde, c.direction, c.surface)
        c.longueur = c.longueur + c.sonde:Distance(c.precedent)
        c.longueurs[i + 1] = c.longueur
        c.precedent:Set(c.sonde)
    end
    return c
end

local function Sol(f, pos, dessus, dessous)
    local tr = util.TraceLine({ start = pos + haut * dessus, endpos = pos - haut * dessous,
        filter = f.filtre, mask = MASK_SOLID })
    if tr.Hit and not tr.StartSolid and tr.HitNormal.z > 0.55 then return tr end
end

local function FinFragment(f, b)
    if b.fini then return end
    b.fini = true
    f.restant[b.destination] = f.restant[b.destination] - 1
    if f.restant[b.destination] == 0 then Arriver(f, b.destination) end
end

-- Petits pas traces a 10 Hz : suivre les pentes, contourner un obstacle proche,
-- attendre devant un mur ou un vide au lieu de traverser ou de voler.
local function PasSol(f, b, pied, t)
    if t < b.prochainSol then return end
    b.prochainSol = t + 0.1
    local direction = pied - b.p
    direction.z = 0
    local distance = direction:Length()
    if distance < 3 then
        if math.abs(pied.z - b.p.z) < 18 * b.destination:GetModelScale() then
            b.etat, b.montee = "montee", t
            b.depart:Set(b.p)
            b.departLocal = b.destination:WorldToLocal(b.p)
        end
        return
    end
    direction:Normalize()
    local longueur = math.min(distance, SOL_VITESSE * 0.22)
    local cote = direction:Cross(haut)
    local signe = b.cote.x < 0 and -1 or 1
    for essai = 0, 2 do
        local dir = direction + cote * (essai == 0 and 0 or (essai == 1 and signe or -signe) * 1.6)
        dir:Normalize()
        local prochain = b.p + dir * longueur
        local tr = Sol(f, prochain, 6, 9)
        if tr and math.abs(tr.HitPos.z - b.p.z) <= 6 then
            local destination = tr.HitPos + tr.HitNormal * (f.modele._miniature and 0.035 or (1.8 * b.echelle + 0.04))
            local mur = util.TraceHull({ start = b.p + haut * 2, endpos = destination + haut * 2,
                mins = petitesMins, maxs = petitesMaxs, filter = f.filtre, mask = MASK_SOLID })
            if not mur.Hit and not mur.StartSolid then
                b.sol:Set(destination)
                b.normale:Set(tr.HitNormal)
                return
            end
        end
    end
    b.sol:Set(b.p)
end

local antennes = { Vector(1.1912997, -16.6258254, 18.9612425), Vector(2.5320142, -0.5572239, 19.0200413) }
local antenneAngle = Angle()
local function PreparerCourbure(b, c, v, scale)
    for i = 1, 9 do
        local s = (i - 1) / 8
        local phase = b.cycle * math.pi * 2 - s * 3.8
        local x = -90 + (i - 1) * 22.5 + (8 - 3 * s) * math.sin(phase)
        local distance = v + x * scale / math.max(c.longueur, 1)
        Courbe(c, Parametre(c, distance), b.point, b.tangente, b.surface)
        local excedent = distance - math.Clamp(distance, 0, 1)
        local ext = excedent * c.longueur
        local hauteur = (24 + 1.6 * (1 - math.cos(phase)) * (1 - 0.5 * s)) * scale
        b.point:SetUnpacked(b.point.x+b.tangente.x*ext+b.surface.x*hauteur, b.point.y+b.tangente.y*ext+b.surface.y*hauteur, b.point.z+b.tangente.z*ext+b.surface.z*hauteur)
        local m = b.pose[i]
        m:Identity(); m:SetTranslation(b.point); m:SetAngles(b.tangente:AngleEx(b.surface)); m:Scale(b.taille)
    end
    for i = 1, 2 do
        b.antenne:Identity(); b.antenne:Translate(antennes[i])
        antenneAngle:SetUnpacked(0, math.sin(b.cycle * math.pi * 2 + i) * 2.5, 0)
        b.antenne:Rotate(antenneAngle)
        b.pose[9 + i]:Set(b.pose[9]); b.pose[9 + i]:Mul(b.antenne)
    end
end

local function MettreAJour(f, t)
    local maintenant = CurTime()
    local dt = math.Clamp(maintenant - f.dernierTemps, 0, 0.1)
    f.dernierTemps = maintenant
    local chemins = f.chemins
    if not Chemin(f, f.cible) then return false end
    if f.propre and not Chemin(f, f.lanceur) then return false end
    if IsValid(f.mere) then
        f.mereScale = 0.28 * Doux(t / 0.2) * (1 - Doux((t - 1.4) / 0.8))
        f.taille:SetUnpacked(f.mereScale, f.mereScale, f.mereScale)
        f.mtx:Identity(); f.mtx:Scale(f.taille)
        f.mere:EnableMatrix("RenderMultiply", f.mtx)
        f.mere:SetCycle((t * 0.17) % 1)
        f.mere:InvalidateBoneCache(); f.mere:SetupBones()
    end
    local actifs = 0
    for i, b in ipairs(f.fragments) do
        local u = t - b.retard
        if t > 0.6 and not b.destination:GetNWBool("ArkKatsuyuPorte", false) and masques[b.destination] == f then
            masques[b.destination] = nil
        end
        b.visible = u > 0 and masques[b.destination] == f
        b.lien = 0
        b.courbe = false
        if b.visible then
            actifs = actifs + 1
            local c = chemins[b.destination]
            local scale = b.echelle
            if b.etat == "naissance" then
                if not IsValid(f.source) then return false end
                local pos = f.source:GetBonePosition(b.os)
                if not pos then return false end
                b.ancre:Set(pos)
                b.ancre:Add(b.cote * (32 * f.echelle + 4))
                if not b.brume then
                    b.brume = true
                    Brume(b.ancre, 15 * f.echelle + 5, 5)
                end
                local croissance = Doux(u / 1.05)
                b.p:Set(b.ancre + b.cote * (7 * croissance))
                b.a:Set((c.points[1] - b.p):Angle()); b.a.p = 0
                scale = scale * Doux(u / 0.42)
                b.cycle = math.min(0.999, u / 1.05)
                b.lien = croissance * (1 - Doux((u - 0.6) / 0.45))
                if u >= 1.05 then
                    Brume(b.ancre, 5, 2)
                    local tr = Sol(f, b.p, 2, 512)
                    if not tr then b.etat = "efface"; b.efface = t
                    else
                        b.etat, b.chute = "descente", t
                        b.depart:Set(b.p)
                        b.sol:Set(tr.HitPos + tr.HitNormal * (f.modele._miniature and 0.035 or (1.8 * b.echelle + 0.04)))
                        b.normale:Set(tr.HitNormal)
                        b.tempsChute = math.Clamp(math.sqrt(math.max(0, b.p.z - b.sol.z) / 65), 0.35, 1.15)
                    end
                end
            elseif b.etat == "descente" then
                local v = math.Clamp((t - b.chute) / b.tempsChute, 0, 1)
                b.p:Set(LerpVector(Doux(v), b.depart, b.sol))
                b.cycle = (b.cycle + dt / b.periode) % 1
                if v >= 1 then
                    b.etat = "sol"
                    if i % 3 == 0 then Gouttes(b.p, 3, 6) end
                end
            elseif b.etat == "sol" then
                PasSol(f, b, c.points[1], t)
                local delta = b.sol - b.p
                local distance = delta:Length()
                local onde = 0.25 + 1.5 * math.sin(b.cycle * math.pi * 2) ^ 2
                local pas = math.min(distance, SOL_VITESSE * b.vitesse * dt * onde)
                if distance > 0.001 then
                    delta:Normalize()
                    b.p:Add(delta * pas)
                    b.a:Set(LerpAngle(math.min(1, dt * 12), b.a, delta:AngleEx(b.normale)))
                    b.cycle = (b.cycle + dt / b.periode) % 1
                end
            elseif b.etat == "montee" then
                local v = math.Clamp((t - b.montee) * b.vitesse / MONTEE_DUREE, 0, 1)
                Courbe(c, Parametre(c, v), b.p, b.tangente, b.surface)
                -- Raccord avec le dernier appui au sol, sans saut vers l'os du pied.
                b.p:Set(LerpVector(Doux(v / 0.12), b.destination:LocalToWorld(b.departLocal), b.p))
                b.a:Set(LerpAngle(Doux((v - 0.87) / 0.13), b.tangente:AngleEx(b.surface), c.angle))
                local reunion = Doux((v - 0.8) / 0.2)
                scale = Lerp(reunion, b.echelle, b.dernier and c.scale or 0.001)
                b.cycle = (b.cycle + dt / b.periode) % 1
                b.courbe = f.modele._miniature and v > 0.12 and v < 0.96
                b.progression = v
                if v >= 1 then b.etat = "pose"; FinFragment(f, b) end
            elseif b.etat == "pose" then
                b.p:Set(c.points[6]); b.a:Set(c.angle)
                scale = b.dernier and c.scale or 0.001
            elseif b.etat == "efface" then
                scale = scale * (1 - Doux((t - b.efface) / 0.35))
                if t - b.efface >= 0.35 then FinFragment(f, b) end
            end
            -- Une cible trop rapide ou inaccessible : fin douce sur place, jamais de vol de rattrapage.
            if t > DUREE - 0.5 and not b.fini then
                scale = scale * (1 - Doux((t - DUREE + 0.5) / 0.5))
            end
            b.taille:SetUnpacked(scale, scale, scale)
            b.mtx:Identity(); b.mtx:Scale(b.taille)
            b.ombre:SetUnpacked(b.p.x-b.normale.x*0.02, b.p.y-b.normale.y*0.02, b.p.z-b.normale.z*0.02)
            if b.courbe then PreparerCourbure(b, c, b.progression, scale) end
        end
    end
    return actifs > 0 or t < 0.8
end

-- La simulation n'avance qu'une fois par image. Les vues secondaires redessinent
-- le meme etat ; aucun scan global, trace ni allocation de modele dans le rendu.
hook.Add("Think", "KatsuyuDivision_Avance", function()
    for i = #salves, 1, -1 do
        local f = salves[i]
        local t = CurTime() - f.debut
        local retirer = t >= DUREE or Annulee(f, t)
        if not retirer and CurTime() >= f.prochainCull then
            f.prochainCull = CurTime() + 0.2
            local eye = EyePos()
            retirer = eye:DistToSqr(f.lanceur:GetPos()) > DISTANCE2 and eye:DistToSqr(f.cible:GetPos()) > DISTANCE2
        end
        if not retirer then retirer = not MettreAJour(f, t) end
        if retirer then Nettoyer(f); table.remove(salves, i) end
    end
end)

hook.Add("PostDrawTranslucentRenderables", "KatsuyuDivision_Dessin", function(depth, _, sky3D)
    if depth or sky3D or ARK_PasseRefraction or #salves == 0 then return end
    for _, f in ipairs(salves) do
        if IsValid(f.mere) and (f.mereScale or 0) > 0.002 then f.mere:DrawModel() end
        local m = f.modele
        if IsValid(m) then
            for _, b in ipairs(f.fragments) do
                if b.visible then
                    if ombre and b.etat == "sol" then
                        render.SetMaterial(ombre)
                        render.DrawQuadEasy(b.ombre, b.normale, 215*b.taille.x, 68*b.taille.x, couleurOmbre, b.a.y)
                    end
                    m:SetPos(b.p); m:SetAngles(b.a)
                    m:EnableMatrix("RenderMultiply", b.mtx)
                    local seq = b.etat == "naissance" and m._naissance or ((b.etat == "sol" or b.etat == "montee" or b.etat == "descente") and m._ramper or m._repos)
                    seq = seq or m._repos
                    if m:GetSequence() ~= seq then m:ResetSequence(seq) end
                    m:SetCycle(b.cycle)
                    m._poseCourbe = b.courbe and b.pose or nil
                    m:InvalidateBoneCache(); m:SetupBones(); m:DrawModel()
                    if b.lien > 0.01 then
                        render.SetMaterial(filament)
                        render.DrawBeam(b.ancre, b.p, 3.5 * b.lien, 0, 1, blanc)
                        render.DrawBeam(b.ancre, b.p, 1.2 * b.lien, 0, 1, bleu)
                        render.SetMaterial(halo)
                        render.DrawSprite(b.ancre, 5 * b.lien, 5 * b.lien, bleu)
                    end
                end
            end
        end
    end
end)

hook.Add("EntityRemoved", "KatsuyuDivision_Retire", function(ent)
    for i = #salves, 1, -1 do
        local f = salves[i]
        if ent == f.lanceur or ent == f.cible then Nettoyer(f); table.remove(salves, i) end
    end
end)
hook.Add("PostCleanupMap", "KatsuyuDivision_Carte", K.ViderDivisions)
hook.Add("ShutDown", "KatsuyuDivision_Fin", K.ViderDivisions)

