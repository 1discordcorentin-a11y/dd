-- oink.industries
-- lua source: addons/lp_incendies/lua/lp_incendies/cl_vfire.lua
--[[-------------------------------------------------------------------------
    lp_incendies 2.1 : ce qu'on ajoute chez le joueur quand vFire fait les flammes

    Avec vFire installé, les flammes, la lueur, la lumière, le souffle et les traces de brûlé sont les
    siens : ce fichier n'y touche pas et ne dessine aucune flamme. Il fait quatre choses, sans aucun
    échange réseau de plus (sauf la vapeur : un petit message non fiable quand un foyer est éteint à l'eau) :

      1. niveau de détail : lp_feu_qualite 0 passe vFire en flammes simplifiées partout (trois fois moins
         de particules, ni lueur ni lumière) ; 1 le laisse tel quel ; 2 garde le détail plus loin. Ce sont
         les réglages que vFire prévoit lui-même (vfire_lod et sa distance), on ne fait que les choisir ;
      2. fumée : vFire n'en fait pas au-dessus d'un feu. Elle monte des foyers proches (taille 2 et plus),
         part au vent dehors, s'étale sous le plafond dedans, avec un nombre de particules par seconde
         fixe pour TOUS les feux confondus (les plus gros foyers en reçoivent le plus) ;
      3. son : vFire joue une boucle par groupe de foyers et ne règle son volume que tout près (≈ 330 u).
         Pour les autres, on ne garde audibles que les plus proches, le volume baissant avec la distance ;
         de temps en temps un craquement près d'un gros feu ;
      4. vapeur et sifflement quand un foyer est éteint à l'eau.

    Coût : un test par seconde quand le jeu ne connaît aucun foyer. Sinon une passe par seconde (quelques
    lectures par foyer proche, une trace vers le plafond par foyer toutes les 5 s) et, seulement s'il y a de
    la fumée à faire, quatre petites passes par seconde.
    Images et sons : ceux du jeu de base. Diagnostic : lp_feu_client.
---------------------------------------------------------------------------]]
local cfg = LPInc.Config.Client
local C = cfg.VFire
if not C then return end

local qualite = GetConVar("lp_feu_qualite") or CreateClientConVar("lp_feu_qualite", "1", true, false, "Feux : 0 léger, 1 normal, 2 détaillé", 0, 2)
local actif = true                  -- coupé à la première erreur : vFire continue alors seul, tel quel
local etat = { groupes = 0, proches = 0, entendus = 0, sources = 0, fumees = 0, vapeurs = 0, craquements = 0, emetteurs = 0 }

local function niveau() return math.Clamp(math.floor(qualite:GetInt()), 0, 2) end

---------------------------------------------------------------- 1. niveau de détail de vFire
local seuilOrigine          -- la distance de vFire, telle qu'il l'a réglée
local regle                 -- qualité appliquée en dernier
local function reglerDetail()
    if seuilOrigine == nil then seuilOrigine = vFireLODMedDetailThreshold or 3 end
    local q = niveau()
    regle = q
    if q == 0 then
        vFireLODs = 2       -- « tout simplifié » de vFire : ses foyers ne dessinent alors ni lueur ni lumière
    else
        -- on rend la main au réglage propre de ce joueur (vfire_lod)
        local lod = GetConVar("vfire_lod")
        vFireLODs = lod and math.Clamp(lod:GetInt(), 0, 2) or 1
    end
    -- vFire simplifie un foyer quand 1e9 / (distance² × champ de vision) passe sous ce seuil (champ de vision pris à 75°)
    local d = C.DistanceDetail and C.DistanceDetail[q]
    if isnumber(d) and d > 0 then
        d = math.max(d, 400)
        vFireLODMedDetailThreshold = 1e9 / (d * d * 75)
    else
        vFireLODMedDetailThreshold = seuilOrigine
    end
end
local function rendreDetail()
    if seuilOrigine == nil then return end
    vFireLODMedDetailThreshold = seuilOrigine
    local lod = GetConVar("vfire_lod")
    vFireLODs = lod and math.Clamp(lod:GetInt(), 0, 2) or 1
    regle = nil
end

---------------------------------------------------------------- images et sons du jeu de base
local FUMEES = { "particle/smokesprites_0001", "particle/smokesprites_0002", "particle/smokesprites_0003", "particle/smokesprites_0004",
    "particle/smokesprites_0005", "particle/smokesprites_0006", "particle/smokesprites_0007", "particle/smokesprites_0008",
    "particle/smokesprites_0009" }

-- seulement les sons que ce joueur possède
local function existants(liste)
    local t = {}
    for _, nom in ipairs(liste) do
        if file.Exists("sound/" .. nom, "GAME") then t[#t + 1] = nom end
    end
    return t
end
local SIFFLEMENTS, CRAQUEMENTS
local function sons()
    SIFFLEMENTS = existants({ "ambient/levels/canals/toxic_slime_sizzle2.wav", "ambient/levels/canals/toxic_slime_sizzle3.wav",
        "ambient/levels/canals/toxic_slime_sizzle4.wav" })
    CRAQUEMENTS = existants({ "physics/wood/wood_strain2.wav", "physics/wood/wood_strain3.wav", "physics/wood/wood_strain4.wav",
        "physics/wood/wood_strain5.wav", "physics/wood/wood_strain7.wav", "ambient/materials/wood_creak1.wav",
        "ambient/materials/wood_creak2.wav", "ambient/materials/wood_creak4.wav", "ambient/materials/wood_creak6.wav",
        "physics/wood/wood_plank_break1.wav", "physics/wood/wood_plank_break3.wav" })
end

---------------------------------------------------------------- fumée
-- foyers proches qui fument : tableaux réutilisés d'une passe à l'autre ; un émetteur par case, gardé tant qu'elle sert
local sources, nbSources, poidsTotal = {}, 0, 0
local emetteurs = {}
local DEGAGE = 520              -- rien au-dessus à cette hauteur : le foyer est dehors

local function lacher(depuis)
    for i = #emetteurs, depuis, -1 do
        local e = emetteurs[i]
        if e and e:IsValid() then e:Finish() end       -- l'émetteur disparaît quand ses particules ont fini
        emetteurs[i] = nil
    end
end

local function emetteur(i, pos)
    local e = emetteurs[i]
    if not e or not e:IsValid() then
        e = ParticleEmitter(pos)
        emetteurs[i] = e
        etat.emetteurs = etat.emetteurs + 1
    else
        e:SetPos(pos)
    end
    return e
end

local reste = 0
local function fumee()
    if nbSources == 0 then return end
    local budget = (C.FumeeParSeconde and C.FumeeParSeconde[niveau()]) or 8
    reste = reste + budget * 0.25
    local k = math.floor(reste)
    reste = reste - k
    if k <= 0 then return end
    local vent = isfunction(vFireGetWindVector) and vFireGetWindVector() or vector_origin
    for _ = 1, k do
        -- une source tirée au sort, les gros foyers bien plus souvent (poids : taille²)
        local tirage, i = math.Rand(0, poidsTotal), 1
        while i < nbSources and tirage > sources[i].poids do
            tirage = tirage - sources[i].poids
            i = i + 1
        end
        local s = sources[i]
        local taille, haut = s.taille, s.haut
        local e = emetteur(i, s.pos)
        if not e then return end
        local z0 = math.min(10 + taille * 10, haut * 0.4)
        local pos = s.pos + Vector(math.Rand(-9, 9) * taille, math.Rand(-9, 9) * taille, z0)
        local p = e:Add(FUMEES[math.random(#FUMEES)], pos)
        if p then
            local gris = math.random(60, 115)
            p:SetColor(gris, gris, gris)
            p:SetLighting(true)                 -- éclairée par la carte, comme la fumée de vFire : sombre la nuit
            p:SetCollide(false)
            p:SetRoll(math.Rand(0, 360))
            p:SetRollDelta(math.Rand(-0.35, 0.35))
            p:SetEndAlpha(0)
            if haut >= DEGAGE then
                -- dehors : une colonne qui monte, grossit et part au vent
                local v = s.vent
                p:SetVelocity(Vector(vent.x * 34 * v + math.Rand(-10, 10), vent.y * 34 * v + math.Rand(-10, 10), math.Rand(55, 90) + taille * 9))
                p:SetGravity(Vector(vent.x * 14 * v, vent.y * 14 * v, 16))
                p:SetAirResistance(12)
                p:SetDieTime(math.Rand(3, 5.2))
                p:SetStartAlpha(95 + taille * 6)
                p:SetStartSize(14 + taille * 8)
                p:SetEndSize(90 + taille * 38)
            else
                -- dedans : elle monte jusque sous le plafond et s'y étale, sans le traverser
                local vie = math.Rand(2.6, 4.2)
                p:SetVelocity(Vector(math.Rand(-16, 16), math.Rand(-16, 16), math.max(haut - z0 - 16, 4) / vie))
                p:SetGravity(vector_origin)
                p:SetAirResistance(0)
                p:SetDieTime(vie)
                p:SetStartAlpha(110 + taille * 6)
                p:SetStartSize(12 + taille * 6)
                p:SetEndSize(math.min(90 + taille * 38, math.max(haut * 0.9, 60)))
            end
            etat.fumees = etat.fumees + 1
        end
    end
end

---------------------------------------------------------------- 2 et 3. passe d'ambiance (une par seconde)
local proches, distances = {}, {}               -- groupes de foyers à portée de son, les plus proches d'abord
local trace, vu = { mask = MASK_SOLID_BRUSHONLY }, {}
trace.output = vu
local prochainCraquement, numero = 0, 0
local proteger

local function passe()
    nbSources, poidsTotal = 0, 0
    etat.groupes, etat.proches, etat.entendus, etat.sources = 0, 0, 0, 0
    numero = numero + 1
    -- aucun foyer connu de vFire : rien à faire (une vérification toutes les 5 s, au cas où son compteur serait faux)
    if not LPInc.VFirePresent() or ((vFiresCount or 0) <= 0 and numero % 5 ~= 0) then
        lacher(1)
        timer.Remove("LPInc.VFire.Fumee")
        return
    end
    local q = niveau()
    if q ~= regle or (q == 0 and vFireLODs ~= 2) then reglerDetail() end

    local oeil = LPInc.OeilJoueur()
    local now = RealTime()
    local dSon2, dFumee2 = C.DistanceSon * C.DistanceSon, C.DistanceFumee * C.DistanceFumee
    local fumer = C.Fumee and vFireEnableSmoke ~= false
    local n = 0
    for _, g in ipairs(ents.FindByClass("vfire_cluster")) do
        etat.groupes = etat.groupes + 1
        local patch = g.sound
        if g:IsDormant() then
            if patch and g.LPVol ~= 0 then patch:ChangeVolume(0, 0.5) g.LPVol = 0 end
        else
            local d2 = oeil:DistToSqr(g:GetPos())
            if patch then
                if g.LOD == false then
                    -- tout proche : c'est vFire qui règle ce volume, on n'y touche pas
                    etat.proches = etat.proches + 1
                    g.LPVol = nil
                elseif d2 < dSon2 then
                    n = n + 1
                    local i = n
                    while i > 1 and distances[i - 1] > d2 do proches[i], distances[i] = proches[i - 1], distances[i - 1] i = i - 1 end
                    proches[i], distances[i] = g, d2
                elseif g.LPVol ~= 0 then
                    patch:ChangeVolume(0, 1)
                    g.LPVol = 0
                end
            end
            -- fumée et craquements : les foyers de ce groupe, taille 2 et plus
            if fumer and nbSources < 32 and d2 < dFumee2 * 2.25 and istable(g.fires) then
                local expose = g.windExposure or 0
                for _, f in pairs(g.fires) do
                    if nbSources >= 32 then break end
                    if IsValid(f) and f.GetFireState and not f:IsDormant() then
                        local taille = f:GetFireState()
                        if taille >= 2 then
                            local pos = f:GetPos()
                            if oeil:DistToSqr(pos) < dFumee2 then
                                local dessus = pos + f:GetForward() * 12       -- décollé de la surface qui brûle
                                -- hauteur libre au-dessus du foyer : une trace toutes les 5 s (la carte seulement)
                                if now >= (f.LPPlafondT or 0) then
                                    trace.start = dessus
                                    trace.endpos = dessus + Vector(0, 0, DEGAGE)
                                    util.TraceLine(trace)
                                    f.LPPlafond = vu.Hit and (vu.HitPos.z - dessus.z) or DEGAGE
                                    f.LPPlafondT = now + 5
                                end
                                nbSources = nbSources + 1
                                local s = sources[nbSources]
                                if not s then s = {} sources[nbSources] = s end
                                s.pos, s.taille, s.haut, s.vent, s.poids = dessus, taille, f.LPPlafond, expose, taille * taille
                                poidsTotal = poidsTotal + s.poids
                            end
                        end
                    end
                end
            end
        end
    end
    for i = n + 1, #proches do proches[i], distances[i] = nil, nil end
    etat.sources = nbSources
    lacher(nbSources + 1)
    if nbSources > 0 then
        if not timer.Exists("LPInc.VFire.Fumee") then timer.Create("LPInc.VFire.Fumee", 0.25, 0, proteger("fumée", fumee)) end
    else
        timer.Remove("LPInc.VFire.Fumee")
    end

    -- son : au plus C.Sons groupes audibles, ceux que vFire règle déjà compris ; volume selon la taille et la distance
    local places = math.max((C.Sons or 5) - etat.proches, 0)
    for i = 1, n do
        local g = proches[i]
        local v = 0
        if i <= places then
            local force = g.GetClusterMagnitude and g:GetClusterMagnitude() or 0.5
            v = math.Clamp(force * (1 - distances[i] / dSon2), 0, 1)
            etat.entendus = etat.entendus + 1
        end
        if math.abs((g.LPVol or -1) - v) > 0.04 then
            g.sound:ChangeVolume(v, 1)
            g.LPVol = v
        end
    end

    -- un craquement de temps en temps près d'un gros feu
    if C.Craquements and nbSources > 0 and now >= prochainCraquement then
        prochainCraquement = now + math.Rand(4, 11)
        if not CRAQUEMENTS then sons() end
        local s = sources[math.random(nbSources)]
        if #CRAQUEMENTS > 0 and s.taille >= 3 and oeil:DistToSqr(s.pos) < C.DistanceCraquements * C.DistanceCraquements then
            sound.Play(CRAQUEMENTS[math.random(#CRAQUEMENTS)], s.pos, 72, math.random(70, 100), math.Rand(0.3, 0.55))
            etat.craquements = etat.craquements + 1
        end
    end
end

-- à la première erreur tout s'arrête et vFire reprend ses propres réglages : il continue seul, tel quel
function proteger(nom, f)
    return function()
        if not actif then return end
        local ok, err = pcall(f)
        if ok then return end
        actif = false
        pcall(lacher, 1)
        pcall(rendreDetail)
        timer.Remove("LPInc.VFire.Fumee")
        timer.Remove("LPInc.VFire.Ambiance")
        ErrorNoHalt("[lp_incendies] ambiance des feux coupée après une erreur (" .. nom .. ") : " .. tostring(err) .. "\n")
    end
end
timer.Remove("LPInc.VFire.Fumee")
timer.Create("LPInc.VFire.Ambiance", 1, 0, proteger("ambiance", passe))

---------------------------------------------------------------- 4. vapeur quand un foyer est éteint à l'eau
local vapeurT, vapeurN = 0, 0
net.Receive("LPInc.Vapeur", function()
    local pos = net.ReadVector()
    local taille = net.ReadUInt(3)
    if not actif or not C.Vapeur or not LPInc.Vapeur then return end
    local now = RealTime()
    if now - vapeurT >= 1 then vapeurT, vapeurN = now, 0 end
    if vapeurN >= 6 then return end                     -- six bouffées par seconde au plus
    if LPInc.OeilJoueur():DistToSqr(pos) > 2600 * 2600 then return end
    vapeurN = vapeurN + 1
    etat.vapeurs = etat.vapeurs + 1
    if not pcall(LPInc.Vapeur, pos, math.Clamp(taille, 1, 5)) then return end
    if not SIFFLEMENTS then sons() end
    if #SIFFLEMENTS > 0 then sound.Play(SIFFLEMENTS[math.random(#SIFFLEMENTS)], pos, 72, math.random(95, 115), 0.55) end
end)

---------------------------------------------------------------- diagnostic (appelé par lp_feu_client, cl_feu.lua)
function LPInc.DiagVFire()
    if not LPInc.VFirePresent() then
        print("  vFire : non installé sur ce serveur (flammes maison de lp_incendies)")
        return
    end
    if not CRAQUEMENTS then sons() end
    local seuil = vFireLODMedDetailThreshold or 3
    print(string.format("  vFire : installé · %d foyer(s) connus de ton jeu, %d groupe(s) · qualité %d : %s",
        vFiresCount or 0, etat.groupes, niveau(),
        vFireLODs == 2 and "flammes simplifiées partout" or (vFireLODs == 0 and "détail complet partout (ton réglage vfire_lod 0)"
            or ("flammes simplifiées au-delà de " .. math.Round(math.sqrt(1e9 / (seuil * 75))) .. " u"))))
    print(string.format("  ambiance lp_incendies : %s · groupes dont vFire règle le son %d, réglés par nous %d (au plus %d audibles en tout) · foyers qui fument %d",
        actif and "active" or "COUPÉE (erreur, voir plus haut dans la console)", etat.proches, etat.entendus, C.Sons or 5, etat.sources))
    print(string.format("  depuis ta connexion : %d fumée(s), %d émetteur(s) créés, %d vapeur(s), %d craquement(s) · sons trouvés : %d sifflement(s), %d craquement(s)",
        etat.fumees, etat.emetteurs, etat.vapeurs, etat.craquements, #SIFFLEMENTS, #CRAQUEMENTS))
end

-- pour les bancs
LPInc.PasseVFire, LPInc.FumeeVFire, LPInc.EtatVFire, LPInc.ReglerDetailVFire = passe, fumee, etat, reglerDetail

