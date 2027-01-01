-- oink.industries
-- lua source: addons/lp_incendies/lua/lp_incendies/cl_feu.lua
--[[-------------------------------------------------------------------------
    lp_incendies 2.0 : rendu des foyers (joueur)

    Le serveur n'envoie que la taille (1 à 5) et la classe (sec, carburant) de chaque foyer ; tout
    ce qui se voit et s'entend est fabriqué ici, sans aucun échange réseau de plus.

    Une seule boucle pour tous les foyers, 20 fois par seconde, et un BUDGET :
      - particules : un nombre par seconde pour TOUS les foyers visibles (Config.Client.Budget, réglé par
        lp_feu_qualite 0, 1 ou 2). Dix foyers à l'écran se partagent le budget d'un seul ;
      - niveau de détail selon la distance ; rien au-delà de DistanceMax ; un foyer lointain caché
        derrière un mur ne fabrique rien (test refait au plus une fois par seconde) ;
      - quand le budget est dépassé, les flammes sont moins nombreuses mais plus grosses : le volume du feu reste ;
      - lumière pour les 3 foyers les plus proches, son pour les 4 plus proches ;
      - une bouffée de vapeur quand un foyer baisse d'une taille ou s'éteint (on voit l'effet de la lance) ;
      - quand le jeu ne connaît aucun foyer, la boucle se résume à un test.
    Images et sons : ceux du jeu de base (aucun contenu à télécharger). Diagnostic : lp_feu_client.
---------------------------------------------------------------------------]]
local cfg = LPInc.Config.Client
local ENT = LPInc.ENT

LPInc.FoyersClient = LPInc.FoyersClient or {}
local foyers = LPInc.FoyersClient

-- affichage des feux à travers les murs de l'addon acheté : retiré (les pompiers sont appelés au 18)
hook.Remove("HUDPaint", "CH_FireSystem.DrawActiveFires")
hook.Add("Initialize", "LPInc.HUD", function() timer.Simple(0, function() hook.Remove("HUDPaint", "CH_FireSystem.DrawActiveFires") end) end)

local qualite = CreateClientConVar("lp_feu_qualite", "1", true, false, "Feux : 0 léger, 1 normal, 2 détaillé", 0, 2)

local DMAX2, DMOY2, DPROCHE2 = cfg.DistanceMax ^ 2, cfg.DistanceMoyenne ^ 2, cfg.DistanceProche ^ 2
local DLUM2, DSON2 = cfg.DistanceLumiere ^ 2, cfg.DistanceSon ^ 2

---------------------------------------------------------------- images
-- Le premier jeu d'images que ce joueur possède est retenu (au premier feu) ; le dernier est celui de la 1.x.
local JEUX_FLAMMES = {
    { "particles/flamelet1", "particles/flamelet2", "particles/flamelet3", "particles/flamelet4", "particles/flamelet5" },
    { "glide/effects/flamelet1", "glide/effects/flamelet2", "glide/effects/flamelet3", "glide/effects/flamelet4", "glide/effects/flamelet5" },
    { "effects/flame" },
}
local JEUX_FUMEE = {
    { "particle/smokesprites_0001", "particle/smokesprites_0002", "particle/smokesprites_0003", "particle/smokesprites_0004",
      "particle/smokesprites_0005", "particle/smokesprites_0006", "particle/smokesprites_0007", "particle/smokesprites_0008",
      "particle/smokesprites_0009" },
    { "particle/smokestack" },
}
local IMG_FLAMME, IMG_FUMEE, NB_FLAMME, NB_FUMEE

local function choisir(jeux)
    for _, jeu in ipairs(jeux) do
        local m = Material(jeu[1])
        if m and not m:IsError() then return jeu end
    end
    return jeux[#jeux]
end

local function images()
    IMG_FLAMME, IMG_FUMEE = choisir(JEUX_FLAMMES), choisir(JEUX_FUMEE)
    NB_FLAMME, NB_FUMEE = #IMG_FLAMME, #IMG_FUMEE
end

---------------------------------------------------------------- le foyer (joueur)
local function couper(f)
    if f.LPSon then f.LPSon:Stop() f.LPSon = nil f.LPSonNom = nil end
    if f.LPEmetteur then
        if f.LPEmetteur:IsValid() then f.LPEmetteur:Finish() end
        f.LPEmetteur = nil
    end
end

function ENT:Initialize()
    foyers[self] = true
end

-- rien à dessiner : le modèle ne sert qu'à l'envoi par le serveur, les flammes sont des particules
function ENT:Draw() end
function ENT:DrawTranslucent() end

-- le jeu appelle Think à chaque image sur toute entité scriptée : on le repousse, la boucle commune fait le travail
function ENT:Think()
    self:SetNextClientThink(CurTime() + 60)
    return true
end

-- fullUpdate : le jeu refait toutes ses entités (le foyer existe toujours), pas de vapeur dans ce cas
function ENT:OnRemove(fullUpdate)
    foyers[self] = nil
    couper(self)
    if fullUpdate or not cfg.Vapeur or self:IsDormant() then return end
    local pos = self:GetPos()
    if LPInc.OeilJoueur():DistToSqr(pos) < DMOY2 then LPInc.Vapeur(pos, self.LPTailleVue or 2) end
end

---------------------------------------------------------------- particules
local function emetteur(f, pos)
    local e = f.LPEmetteur
    if not e or not e:IsValid() then
        e = ParticleEmitter(pos)
        f.LPEmetteur = e
    end
    return e
end

local function flamme(e, pos, taille, classe, grossi)
    local r = LPInc.RayonDe(taille) * 0.55
    local p = e:Add(IMG_FLAMME[math.random(NB_FLAMME)], pos + Vector(math.Rand(-r, r), math.Rand(-r, r), math.Rand(0, 8)))
    if not p then return end
    local h = 34 + taille * 24
    p:SetVelocity(Vector(math.Rand(-10, 10), math.Rand(-10, 10), math.Rand(h * 0.6, h * 1.2)))
    p:SetDieTime(math.Rand(0.55, 1.05))
    p:SetStartAlpha(255)
    p:SetEndAlpha(0)
    p:SetStartSize((math.Rand(14, 22) + taille * 6) * grossi)
    p:SetEndSize(math.Rand(2, 6))
    p:SetRoll(math.Rand(0, 360))
    p:SetRollDelta(math.Rand(-2, 2))
    p:SetAirResistance(22)
    p:SetGravity(Vector(0, 0, 45))
    if classe == 2 then p:SetColor(255, 150, 70) else p:SetColor(255, 200, 120) end
end

local function fumee(e, pos, taille, classe)
    local r = LPInc.RayonDe(taille) * 0.4
    local p = e:Add(IMG_FUMEE[math.random(NB_FUMEE)], pos + Vector(math.Rand(-r, r), math.Rand(-r, r), 40 + taille * 16))
    if not p then return end
    p:SetVelocity(Vector(math.Rand(-14, 14), math.Rand(-14, 14), math.Rand(55, 95) + taille * 8))
    p:SetDieTime(math.Rand(2.6, 4.6))
    p:SetStartAlpha(classe == 2 and 180 or 115)
    p:SetEndAlpha(0)
    p:SetStartSize(22 + taille * 9)
    p:SetEndSize(95 + taille * 32)
    p:SetRoll(math.Rand(0, 360))
    p:SetRollDelta(math.Rand(-0.4, 0.4))
    p:SetAirResistance(12)
    p:SetGravity(Vector(0, 0, 18))
    local g = classe == 2 and 20 or 62          -- un feu de carburant fume noir, un feu sec fume gris
    p:SetColor(g, g, g)
end

-- vapeur : quelques bouffées claires, une seule fois (émetteur rendu aussitôt)
local mesureVapeur = 0
function LPInc.Vapeur(pos, taille)
    if not IMG_FUMEE then images() end
    local e = ParticleEmitter(pos)
    if not e then return end
    mesureVapeur = mesureVapeur + 1
    for _ = 1, 4 + taille * 2 do
        local p = e:Add(IMG_FUMEE[math.random(NB_FUMEE)], pos + Vector(math.Rand(-20, 20), math.Rand(-20, 20), math.Rand(4, 30)))
        if p then
            p:SetVelocity(Vector(math.Rand(-25, 25), math.Rand(-25, 25), math.Rand(70, 130)))
            p:SetDieTime(math.Rand(1.2, 2.2))
            p:SetStartAlpha(140)
            p:SetEndAlpha(0)
            p:SetStartSize(18 + taille * 5)
            p:SetEndSize(70 + taille * 20)
            p:SetRoll(math.Rand(0, 360))
            p:SetRollDelta(math.Rand(-0.6, 0.6))
            p:SetAirResistance(40)
            p:SetGravity(Vector(0, 0, 30))
            p:SetColor(225, 225, 225)
        end
    end
    e:Finish()
end
function LPInc.NbVapeurs() return mesureVapeur end

---------------------------------------------------------------- son
local function son(f, taille, volume)
    local nom = taille >= 5 and cfg.SonGrand or (taille >= 3 and cfg.SonMoyen or cfg.SonPetit)
    if f.LPSonNom ~= nom then
        if f.LPSon then f.LPSon:Stop() end
        f.LPSon = CreateSound(f, nom)
        f.LPSon:SetSoundLevel(78)
        f.LPSonNom = nom
    end
    if not f.LPSon:IsPlaying() then f.LPSon:PlayEx(volume, math.random(96, 104)) else f.LPSon:ChangeVolume(volume, 0.3) end
end

---------------------------------------------------------------- la boucle
-- position de l'œil du joueur (EyePos() seul n'est fiable que pendant le rendu : correctif 1.1.1)
local function oeilJoueur()
    local lp = LocalPlayer()
    if IsValid(lp) then
        local v = lp:GetViewEntity()
        if IsValid(v) and v ~= lp then return v:GetPos() end
        return lp:EyePos()
    end
    return EyePos()
end
LPInc.OeilJoueur = oeilJoueur

-- garde les k plus proches : idx et dist sont deux petits tableaux de k cases
local function retenir(idx, dist, k, i, d)
    for j = 1, k do
        if d < dist[j] then
            for m = k, j + 1, -1 do idx[m], dist[m] = idx[m - 1], dist[m - 1] end
            idx[j], dist[j] = i, d
            return
        end
    end
end

local tF, tD, tT, tC, tN, tP = {}, {}, {}, {}, {}, {}      -- tableaux réutilisés : aucune allocation par passe
local lumI, lumD, sonI, sonD = {}, {}, {}, {}
local PAS = 0.05
local prochaine, derniere, numero, recensement = 0, 0, 0, 0
local mesure = { passes = 0, flammes = 0, fumees = 0, lumieres = 0, visibles = 0 }
LPInc.MesureClient = mesure

-- Recensement, toutes les 2 s : la liste des foyers est refaite d'après le jeu lui-même. Elle ne dépend donc pas
-- du seul appel d'Initialize et d'OnRemove (mise à jour complète du jeu, rechargement de fichier à chaud…).
local function recenser()
    for f in pairs(foyers) do
        if not IsValid(f) then foyers[f] = nil end
    end
    for _, f in ipairs(ents.FindByClass("fire")) do
        foyers[f] = true
    end
end

local function passe(now)
    local dt = now - derniere
    if dt > 0.25 then dt = 0.25 end
    derniere = now
    numero = numero + 1
    if not IMG_FLAMME then images() end

    local q = math.Clamp(math.floor(qualite:GetInt()), 0, 2)
    local oeil = oeilJoueur()
    local lp = LocalPlayer()
    local n, somme = 0, 0

    for f in pairs(foyers) do
        if not IsValid(f) then
            foyers[f] = nil
        elseif f:IsDormant() then
            couper(f)
        else
            local pos = f:GetPos()
            local d2 = oeil:DistToSqr(pos)
            if d2 > DMAX2 then
                couper(f)
            else
                local taille = f.GetTaille and f:GetTaille() or 2
                if taille < 1 then taille = 1 elseif taille > 5 then taille = 5 end
                local niveau = d2 < DPROCHE2 and 1 or (d2 < DMOY2 and 2 or 3)
                -- de loin, un foyer caché par un mur ne fabrique rien (une trace par seconde au plus)
                if niveau > 1 and now > (f.LPVisibleT or 0) then
                    f.LPVisibleT = now + 1
                    f.LPVisible = not util.TraceLine({ start = oeil, endpos = pos + Vector(0, 0, 40), mask = MASK_OPAQUE, filter = lp }).Hit
                end
                if niveau == 1 or f.LPVisible ~= false then
                    n = n + 1
                    tF[n], tD[n], tT[n], tN[n], tP[n] = f, d2, taille, niveau, pos
                    tC[n] = f.GetClasse and f:GetClasse() or 1
                    local debit = (10 + taille * 6) * (niveau == 1 and 1 or (niveau == 2 and 0.4 or 0.15))
                    if cfg.Fumee and niveau < 3 then debit = debit + (2 + taille) * (niveau == 1 and 1 or 0.5) end
                    somme = somme + debit
                elseif f.LPSon then
                    f.LPSon:Stop() f.LPSon, f.LPSonNom = nil, nil
                end
            end
        end
    end
    for i = n + 1, #tF do tF[i], tP[i] = nil, nil end
    mesure.passes, mesure.visibles = mesure.passes + 1, n
    if n == 0 then return end

    local budget = cfg.Budget[q] or cfg.Budget[1]
    local facteur = somme > budget and budget / somme or 1
    local grossi = 1 + (1 - facteur) * 0.7      -- moins de flammes, mais plus grosses
    local nLum = q == 0 and 0 or math.min(cfg.Lumieres, 4)
    local nSon = math.min(cfg.Sons, 6)
    for j = 1, nLum do lumI[j], lumD[j] = 0, DLUM2 end
    for j = 1, nSon do sonI[j], sonD[j] = 0, DSON2 end

    for i = 1, n do
        local f, taille, niveau, classe, pos = tF[i], tT[i], tN[i], tC[i], tP[i]
        -- le foyer vient de baisser d'une taille (lance, extincteur, fin du combustible) : bouffée de vapeur
        local avant = f.LPTailleVue
        if avant and taille < avant and niveau < 3 and cfg.Vapeur then LPInc.Vapeur(pos, taille) end
        f.LPTailleVue = taille
        local e = emetteur(f, pos)
        local acc = (f.LPAccF or 0) + (10 + taille * 6) * (niveau == 1 and 1 or (niveau == 2 and 0.4 or 0.15)) * facteur * dt
        local k = math.floor(acc)
        f.LPAccF = acc - k
        for _ = 1, k do flamme(e, pos, taille, classe, niveau == 3 and grossi * 1.5 or grossi) end
        mesure.flammes = mesure.flammes + k
        if cfg.Fumee and niveau < 3 then
            acc = (f.LPAccS or 0) + (2 + taille) * (niveau == 1 and 1 or 0.5) * facteur * dt
            k = math.floor(acc)
            f.LPAccS = acc - k
            for _ = 1, k do fumee(e, pos, taille, classe) end
            mesure.fumees = mesure.fumees + k
        end
        if nLum > 0 then retenir(lumI, lumD, nLum, i, tD[i]) end
        retenir(sonI, sonD, nSon, i, tD[i])
    end

    for j = 1, nLum do
        local i = lumI[j]
        if i > 0 then
            local f, taille = tF[i], tT[i]
            local l = DynamicLight(f:EntIndex())
            if l then
                l.pos = tP[i] + Vector(0, 0, 30 + taille * 6)
                l.r, l.g, l.b = 255, 150, 50
                l.brightness = 1 + taille * 0.5
                l.size = (160 + taille * 50) * math.Rand(0.92, 1.08)
                l.decay = 1000
                l.dietime = CurTime() + 0.25
                mesure.lumieres = mesure.lumieres + 1
            end
        end
    end

    for j = 1, nSon do
        local i = sonI[j]
        if i > 0 then
            local f = tF[i]
            f.LPSonPasse = numero
            son(f, tT[i], 0.35 + tT[i] * 0.12)
        end
    end
    for i = 1, n do
        local f = tF[i]
        if f.LPSon and f.LPSonPasse ~= numero then f.LPSon:Stop() f.LPSon, f.LPSonNom = nil, nil end
    end
end

hook.Add("Think", "LPInc.Rendu", function()
    local now = RealTime()
    if now < prochaine then return end
    prochaine = now + PAS
    if now >= recensement then
        recensement = now + 2
        recenser()
    end
    if next(foyers) == nil then return end
    passe(now)
end)

-- pour les bancs
LPInc.PasseRendu = passe
LPInc.Recenser = recenser

---------------------------------------------------------------- diagnostic (tout joueur)
concommand.Add("lp_feu_client", function()
    local lp = LocalPlayer()
    if not IMG_FLAMME then images() end
    local nb = 0
    for _ in pairs(foyers) do nb = nb + 1 end
    print(string.format("[lp_incendies %s] entité « fire » : %s · foyers connus de ton jeu : %d, affichés : %d · qualité %d (lp_feu_qualite 0, 1 ou 2)",
        LPInc.Version, LPInc.FeuInscrit() and "la nôtre" or "PAS LA NÔTRE", nb, mesure.visibles, qualite:GetInt()))
    print("  images : flammes « " .. IMG_FLAMME[1] .. " », fumée « " .. IMG_FUMEE[1] .. " »")
    if LPInc.DiagVFire then LPInc.DiagVFire() end      -- 2.1 : avec vFire, les flammes sont les siennes (cl_vfire.lua)
    local i = 0
    for f in pairs(foyers) do
        i = i + 1
        if i > 12 then break end
        if IsValid(f) then
            print(string.format("  foyer %d : taille %d, %s, à %d u%s", f:EntIndex(), f.GetTaille and f:GetTaille() or 0,
                (f.GetClasse and f:GetClasse() == 2) and "carburant" or "sec", math.Round(f:GetPos():Distance(lp:GetPos())),
                f:IsDormant() and " (hors de vue)" or ""))
        end
    end
end)

