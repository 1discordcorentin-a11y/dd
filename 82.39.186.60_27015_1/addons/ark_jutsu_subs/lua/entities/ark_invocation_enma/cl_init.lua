-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ark_invocation_enma/cl_init.lua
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

-- ENMA, RENDU (v2 du 29/11/2026). Enma en chair, plus jamais en esprit : il tombe de la fumee d'invocation, se recoit
-- et rugit (baton brandi), garde son baton Adamantin en main, se deplace par bonds de grand singe, frappe en trois
-- coups (trainee d'or, ondes, le dernier fend le sol). Sa criniere et sa queue sont simulees (cl_enma_crins.lua).
-- KONGO ROHEKI : il se ramasse, disparait dans la fumee, et des batons d'adamantin jaillissent du sol pour fermer une
-- cage autour du lanceur ; chaque coup recu y sonne et la secoue ; quand elle tombe, les batons volent en eclats.
-- Gestes : atelier d'animations (arkaia_atelier_singe_*). Rien en plein ecran ; crochets de dessin proteges.

include("shared.lua")

ENT.RenderGroup = RENDERGROUP_BOTH

local sin, cos, min, max, Clamp, pi = math.sin, math.cos, math.min, math.max, math.Clamp, math.pi
local Rand = math.Rand
local UP = Vector(0, 0, 1)

local SEQ = {
    garde    = "arkaia_atelier_singe_enma_garde",
    bond     = "arkaia_atelier_singe_enma_bond",
    rugit    = "arkaia_atelier_singe_enma_rugit",
    barriere = "arkaia_atelier_singe_barriere",
    coups    = { "arkaia_atelier_singe_baton_coup_1", "arkaia_atelier_singe_baton_coup_2", "arkaia_atelier_singe_baton_coup_3" },
}
local CONTACTS = { 0.25, 0.25, 0.27 }
local T_CAGE = 0.45     -- le corps d'Enma devient la cage (s apres la relance)

-- ── L'ENMA DU JEU (v3, 30/11) ─────────────────────────────────────────────────────────────────────────────────
-- Ses sequences sont ses attaques dans les combos de Hiruzen : elles se deplacent (racine du jeu = sol sous Hiruzen).
-- On lit le trajet de son bassin (releve au banc, 21 points par sequence, modele a l'origine, lacet 0) pour le poser :
-- garde = fin accroupie de cmb14 ; bond = cmb23 (il decolle, plane, se recoit) ; coups = cmb21, cmb11, cmb23.
local JEU = {
    echelle = 1.15,
    garde = { seq = "cmb14", cycle = 0.97 },
    coups = { { seq = "cmb21", contact = 0.43 }, { seq = "cmb11", contact = 0.40 }, { seq = "cmb23", contact = 0.50 } },
    bond = "cmb23",
    barriere = "cmb14",
    trajets = {
        cmb11 = { {-40.1,-86.6,24.5},{-37.4,-84.7,24.4},{-34.7,-82.8,25.6},{-29.7,-78.4,34.1},{-19.4,-68.7,38.8},{-6.8,-56.3,38.7},
            {5.4,-44.5,37.2},{18.8,-33.3,34.0},{30.1,-21.6,30.2},{35.0,-14.4,29.1},{36.9,-11.3,29.0},{37.9,-9.5,28.7},{38.6,-8.4,28.4},
            {39.0,-7.7,28.2},{39.2,-7.3,28.1},{39.3,-7.1,28.0},{39.5,-6.8,28.0},{39.7,-6.2,28.1},{40.0,-5.5,28.4},{40.3,-4.9,29.0},
            {40.5,-4.6,29.7} },
        cmb14 = { {-1.3,-86.7,25.3},{-0.7,-90.9,29.4},{1.2,-98.1,32.9},{3.2,-104.6,33.7},{4.4,-108.9,33.5},{5.2,-112.2,32.9},
            {5.8,-114.8,31.9},{6.2,-116.9,30.7},{6.4,-118.1,29.5},{6.5,-118.9,27.3},{6.9,-120.0,24.5},{6.9,-120.3,23.8},{7.0,-120.4,23.5},
            {7.0,-120.4,23.4},{7.0,-120.3,23.4},{7.0,-120.3,23.4},{7.0,-120.2,23.4},{6.9,-120.2,23.5},{6.9,-120.1,23.5},{6.9,-120.1,23.6},
            {6.9,-120.1,23.6} },
        cmb21 = { {-72.1,56.7,26.8},{-72.2,57.9,25.2},{-72.1,57.4,25.0},{-55.8,51.9,31.6},{-34.5,46.2,37.7},{-12.9,40.4,42.4},
            {6.0,35.0,44.8},{17.0,30.7,41.2},{25.5,26.4,34.7},{33.2,20.6,28.2},{32.7,21.4,29.7},{31.5,22.8,32.0},{30.5,23.9,33.7},
            {29.9,24.2,34.2},{29.4,24.5,34.4},{28.9,24.5,34.4},{28.5,24.6,34.3},{28.0,24.7,34.1},{27.5,24.8,33.7},{26.9,25.0,32.8},
            {26.8,25.1,32.6} },
        cmb23 = { {-98.5,9.6,19.6},{-82.8,14.0,63.0},{-62.0,14.3,97.7},{-48.6,11.6,118.2},{-35.9,8.9,128.3},{-23.8,6.6,133.6},
            {-11.8,4.7,135.4},{0.2,3.2,133.1},{13.2,2.2,122.4},{26.8,1.6,103.7},{39.8,1.1,79.4},{50.0,0.5,51.8},{57.5,0.2,31.9},
            {62.6,-0.0,27.7},{63.0,-0.0,27.9},{62.8,-0.0,28.6},{62.5,0.0,29.1},{62.2,0.0,29.3},{61.9,0.0,29.3},{61.4,0.0,29.4},
            {61.1,0.0,29.4} },
    },
}
-- position du bassin (repere de la sequence) au cycle c
local function Trajet(seq, c)
    local t = JEU.trajets[seq]
    if not t then return Vector() end
    local n = #t - 1
    local f = Clamp(c, 0, 1) * n
    local i = math.floor(f)
    local k = f - i
    local a, b = t[i + 1], t[math.min(i + 2, n + 1)]
    return Vector(a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k, 0)
end
local angY = Angle()
local function Monde(v, yaw, e)
    local w = Vector(v.x * e, v.y * e, 0)
    angY:SetUnpacked(0, yaw, 0)
    w:Rotate(angY)
    return w
end
local MAT_GRIFFE = CreateMaterial("ArkEnma_Griffe", "UnlitGeneric", {
    ["$basetexture"] = "trails/laser", ["$additive"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
})

local MAT_LUEUR = Material("sprites/light_glow02_add")
local CB = Color(255, 255, 255, 255)
local function Col(r, g, b, a) CB.r, CB.g, CB.b, CB.a = r, g, b, Clamp(a, 0, 255) return CB end
local function Sortie(x) x = Clamp(x, 0, 1) return 1 - (1 - x) ^ 3 end

local function Jouer(m, nom, vitesse, relancer)
    local s = m:LookupSequence(nom)
    if not s or s < 0 then return false end
    if m:GetSequence() ~= s or relancer then m:ResetSequence(s) m:SetCycle(0) end
    m:SetPlaybackRate(vitesse or 1)
    return true
end

-- ── cycle de vie ──────────────────────────────────────────────────────────────────────────────────────────────
function ENT:Initialize()
    local S = ARK_SINGE
    self.Jeu = self:AvecEnmaDuJeu()
    local m = ClientsideModel(self.Jeu and self.ModeleJeu or self.PuppetModel, RENDERGROUP_OPAQUE)
    self.Enma = m
    if IsValid(m) then
        m:SetNoDraw(true)
        m:SetModelScale(self.Jeu and JEU.echelle or (self.Echelle or 1.45), 0)
        if S and S.ChainesEnma then S.ChainesEnma(m) end
        self.OsSpine = m:LookupBone(self.Jeu and "spine1" or "ValveBiped.Bip01_Spine2")
        self.OsMains = self.Jeu and { m:LookupBone("r hand"), m:LookupBone("l hand") } or {}
    end
    self.Mains = { {}, {} }
    -- bornes de rendu a la taille d'Enma, de ses bonds et de la cage
    self:SetRenderBounds(Vector(-480, -480, -20), Vector(480, 480, 420))
    self.DernierCoupT = self:GetCoupT()
    self.Trainee = S and S.NouvelleTrainee and S.NouvelleTrainee() or { pts = {} }
end

function ENT:OnRemove()
    local S = ARK_SINGE
    local now = CurTime()
    if S then
        if self:EnBarriere() and now - self:GetBarriereT() > T_CAGE then
            -- la cage tombe : les batons volent en eclats (dessines par un crochet : l'entite n'existe plus)
            local c, R = self:GetBarriereCentre(), self:GetBarriereRayon()
            ARK_ENMA_ECLATS = ARK_ENMA_ECLATS or {}
            ARK_ENMA_ECLATS[#ARK_ENMA_ECLATS + 1] = { c = Vector(c), R = R, t0 = now }
            S.Fumee(c + UP * 30, 1.6, 40, 30)
            S.Anneau(c + UP * 4, UP, 60, 520, 0.6, 255, 190, 90, 255)
            S.Eclair(c + UP * 80, 260, 0.3)
            local em = S.Em(c)
            if em then for _ = 1, 30 do S.Etincelle(em, c + UP * 70, VectorRand(), 460, 0.6) end end
        elseif IsValid(self.Enma) then
            -- il disparait dans la fumee (fin de l'invocation, ou vaincu)
            S.Fumee(self.Enma:GetPos() + UP * 20, 1.2, 34, 24)
        end
    end
    if IsValid(self.Enma) then self.Enma:Remove() end
end

-- un coup recu par la cage : onde, eclair, etincelles, la cage tremble
net.Receive("ArkEnma_Choc", function()
    local e = net.ReadEntity()
    local d = net.ReadNormal()
    local n = net.ReadUInt(16)
    local S = ARK_SINGE
    if not IsValid(e) or not S then return end
    local R = e:GetBarriereRayon()
    local c = e:GetBarriereCentre()
    local pos = c + Vector(d.x * R, d.y * R, 50 + Clamp(d.z, 0, 1) * R * 0.6)
    local f = Clamp(n / 200, 0.4, 1.6)
    e.EclatCage = 1
    -- v4 : l'impact du jeu sur les barreaux
    if S.FxPret and S.FxPos then S.FxPos(S.FX.impact, pos, Vector(d.x, d.y, 0):Angle(), 0.6 + 0.4 * f) return end
    S.Anneau(pos, Vector(d.x, d.y, 0.2):GetNormalized(), 20 * f, 120 * f, 0.4, 255, 200, 110, 255, true)
    S.Eclair(pos, 80 * f, 0.18)
    local em = S.Em(pos)
    if em then for _ = 1, 12 do S.Etincelle(em, pos, d, 320, 0.45) end end
    e.EclatCage = 1
end)

-- ── animation ─────────────────────────────────────────────────────────────────────────────────────────────────
function ENT:Animer(m, now)
    -- Kongo Roheki : il se ramasse et referme les bras, puis se change en cage
    if self:GetBarriereT() > 0 then
        if not self.EnRempart then
            self.EnRempart = true
            Jouer(m, SEQ.barriere, 1, true)
        end
        return
    end
    self.EnRempart = nil
    -- l'arrivee : il tombe de la fumee (fin du bond : reception a 0,2 s), puis rugit
    local xa = now - self:GetNeT()
    if xa < self.ARRIVEE then
        if xa < 0.45 then
            if Jouer(m, SEQ.bond, 0, false) then m:SetCycle(Clamp(0.55 + xa, 0, 0.99)) end
            self.Rugi = nil
        elseif not self.Rugi then
            self.Rugi = true
            Jouer(m, SEQ.rugit, 1, true)
        end
        return
    end
    -- un bond : le geste suit exactement l'arc (meme horloge que le serveur)
    if self:EnBond(now) then
        if Jouer(m, SEQ.bond, 0, false) then m:SetCycle(Clamp((now - self:GetBondT()) / self.BOND.duree, 0, 0.99)) end
        return
    end
    -- un coup du combo : le serveur pose le numero et l'instant
    local ct = self:GetCoupT()
    if ct > (self.DernierCoupT or 0) + 0.01 then
        self.DernierCoupT = ct
        local i = Clamp(self:GetCoup(), 1, 3)
        Jouer(m, SEQ.coups[i], 1, true)
        self.CoupI, self.CoupDebut = i, now
        self.CoupFin = now + m:SequenceDuration()
        self.Touche = now + CONTACTS[i]
        self.ToucheCible = self:GetTarget()
    end
    if now < (self.CoupFin or 0) then return end
    Jouer(m, SEQ.garde, 1, false)
end

-- L'ENMA DU JEU : sequence, cycle et decalage de bassin a annuler (repere de la sequence), et `direct` = suivre ce
-- decalage sans lissage (bonds et arrivee : la racine du jeu est remplacee par notre arc)
function ENT:EtatJeu(m, now)
    local bt = self:GetBarriereT()
    if bt > 0 then
        local c = Clamp((now - bt) / T_CAGE, 0, 1) * 0.3
        return JEU.barriere, c, Trajet(JEU.barriere, c), true
    end
    local xa = now - self:GetNeT()
    if xa < self.ARRIVEE then
        -- il tombe de la fumee : fin du plongeon de cmb23, reception (cycle 0,75) a 0,2 s
        if xa < 0.37 then
            local c = 0.45 + xa * 1.5
            return JEU.bond, c, Trajet(JEU.bond, c), true
        end
        return JEU.garde.seq, JEU.garde.cycle, Trajet(JEU.garde.seq, JEU.garde.cycle), false
    end
    if self:EnBond(now) then
        -- cmb23 cale sur l'arc : elan (cycles 0-0,08), vol (0,08-0,6), reception (0,6-1)
        local u = (now - self:GetBondT()) / self.BOND.duree
        local c
        if u < 0.3 then c = u / 0.3 * 0.08
        elseif u < 0.75 then c = 0.08 + (u - 0.3) / 0.45 * 0.52
        else c = 0.6 + (u - 0.75) / 0.25 * 0.4 end
        return JEU.bond, c, Trajet(JEU.bond, c), true
    end
    local ct = self:GetCoupT()
    if ct > (self.DernierCoupT or 0) + 0.01 then
        self.DernierCoupT = ct
        local i = Clamp(self:GetCoup(), 1, 3)
        local C = JEU.coups[i]
        local d = m:SequenceDuration(m:LookupSequence(C.seq))
        self.CoupI, self.CoupDebut, self.CoupDuree = i, now, d
        self.CoupFin = now + d
        self.Touche = now + C.contact
        self.ToucheCible = self:GetTarget()
        -- ancre a mi-chemin entre le depart et la frappe : il arrive de derriere et finit un peu devant
        self.CoupAncre = (Trajet(C.seq, 0) + Trajet(C.seq, C.contact / d)) * 0.5
    end
    if self.CoupDebut and now < (self.CoupFin or 0) then
        local C = JEU.coups[self.CoupI]
        return C.seq, (now - self.CoupDebut) / self.CoupDuree, self.CoupAncre, false
    end
    return JEU.garde.seq, JEU.garde.cycle, Trajet(JEU.garde.seq, JEU.garde.cycle), false
end

-- poussiere et onde quand il retombe d'un bond
local function Reception(S, p, fort)
    local em = S.Em(p)
    if em then
        for _ = 1, fort and 18 or 9 do S.Poussiere(em, p + Vector(Rand(-14, 14), Rand(-14, 14), 4), fort and 30 or 20, fort and 280 or 170, 1.0, 70, Rand(5, 30)) end
        if fort then for _ = 1, 12 do S.Eclat(em, p + Vector(Rand(-12, 12), Rand(-12, 12), 4), 200, 1.2) end end
    end
    S.Anneau(p + UP * 3, UP, 20, fort and 320 or 170, fort and 0.5 or 0.35, 255, 225, 180, fort and 200 or 120)
end

-- l'impact d'un coup sur la cible
local function Impact(self, S, m, i)
    local c = self.ToucheCible
    if not IsValid(c) or c:GetPos():DistToSqr(m:GetPos()) > 280 * 280 then return end
    local p = c:WorldSpaceCenter()
    local d = p - m:GetPos() d.z = 0 d:Normalize()
    -- v4 : l'impact du jeu (le 3e coup, le plongeon, en fort) ; sans les PCF, nos anneaux et etincelles
    if S.FxPret and S.FxPos then
        S.FxPos(i == 3 and S.FX.impact_fort or S.FX.impact, p - d * 8, (-d):Angle(), 1)
        if i == 3 then util.Decal("Scorch", c:GetPos() + UP * 8, c:GetPos() - UP * 20, { c, self }) end
        return
    end
    local em = S.Em(p)
    if em then for _ = 1, 12 + i * 6 do S.Etincelle(em, p, d, 300 + 60 * i, 0.5) end end
    S.Anneau(p, d, 20, 110 + 40 * i, 0.28, 255, 205, 120, 255, true)
    S.Eclair(p, 80 + 30 * i, 0.16)
    if i == 3 then
        -- le dernier coup fend le sol devant Enma
        local sol = c:GetPos()
        if em then
            for _ = 1, 16 do S.Poussiere(em, sol + Vector(Rand(-20, 20), Rand(-20, 20), 4), 30, 260, 1.3, 90, Rand(10, 60)) end
            for _ = 1, 16 do S.Eclat(em, sol + Vector(Rand(-14, 14), Rand(-14, 14), 6), 240, 1.3) end
        end
        S.Anneau(sol + UP * 3, UP, 30, 300, 0.45, 255, 190, 90, 255)
        S.Lumiere(sol + UP * 30, 280, 0.35, 2)
        util.Decal("Scorch", sol + UP * 8, sol - UP * 20, { c, self })
    end
end

function ENT:MettreAJour(m, now)
    local S = ARK_SINGE
    local ft = FrameTime()
    local ne = self:GetNeT()
    -- une nouvelle arrivee (retour apres la barriere) : il reapparait d'un coup, dans la fumee
    if self.NeVu ~= ne then
        local deja = self.NeVu ~= nil
        self.NeVu = ne
        self.OriginPos = Vector(self:GetPos())
        if deja and S and now - ne < 0.4 then S.Fumee(self:GetPos() + UP * 20, 1.2, 36, 26) end
        self.ArriveeRecue = nil
    end
    local pos, yaw
    if self:EnBond(now) then
        local s
        pos, s = self:PosBond(now)
        -- l'Enma du jeu saute avec son propre geste (cmb23 monte de 115 u) : l'arc ne garde que l'horizontale
        if self.Jeu then local de, a = self:GetBondDe(), self:GetBondA() pos.z = de.z + (a.z - de.z) * s end
        local v = self:GetBondA() - self:GetBondDe()
        yaw = v:Angle().y
        self.OriginPos = Vector(pos)
        -- reception : poussiere a l'instant ou les pieds touchent
        local bt = self:GetBondT()
        if now - bt >= self.BOND.pose and self.BondRecu ~= bt and S then
            self.BondRecu = bt
            Reception(S, self:GetBondA(), false)
        end
    else
        local ideal = self:GetPos()
        self.OriginPos = self.OriginPos and LerpVector(Clamp(ft * 14, 0, 1), self.OriginPos, ideal) or Vector(ideal)
        pos = Vector(self.OriginPos)
        yaw = self:GetAngles().y
    end
    -- l'arrivee : il tombe de haut dans la fumee et se recoit a 0,2 s
    local xa = now - ne
    if not self.Jeu and xa >= 0 and xa < 0.2 then pos.z = pos.z + 160 * (1 - (xa / 0.2) ^ 2) end
    if xa >= 0.2 and not self.ArriveeRecue and S then
        self.ArriveeRecue = true
        if xa < 0.6 then Reception(S, self:GetPos(), true) end
    end
    self.LerpedYaw = self.LerpedYaw and math.ApproachAngle(self.LerpedYaw, yaw, ft * 600) or yaw
    if self.Jeu then
        -- l'Enma du jeu : sequence pilotee image par image, bassin replace sur notre position
        local seq, c, decal, direct = self:EtatJeu(m, now)
        local sid = m:LookupSequence(seq)
        if sid and sid >= 0 and m:GetSequence() ~= sid then m:ResetSequence(sid) end
        m:SetPlaybackRate(0)
        m:SetCycle(Clamp(c, 0, 0.999))
        local cible = Monde(decal, self.LerpedYaw, JEU.echelle)
        self.Decal = (direct or not self.Decal) and cible or LerpVector(Clamp(ft * 12, 0, 1), self.Decal, cible)
        m:SetPos(pos - self.Decal)
        m:SetAngles(Angle(0, self.LerpedYaw, 0))
        -- en garde, il respire (le buste monte et descend)
        if self.OsSpine and self.OsSpine >= 0 then
            local garde = seq == JEU.garde.seq and c >= JEU.garde.cycle - 0.01
            m:ManipulateBoneAngles(self.OsSpine, garde and Angle(0, 0, 2.5 * sin(now * 2.4)) or angle_zero)
        end
    else
        m:SetPos(pos)
        m:SetAngles(Angle(0, self.LerpedYaw, 0))
        self:Animer(m, now)
    end
    m:FrameAdvance()
    -- les mains (trainees des griffes pendant les coups de l'Enma du jeu)
    for k, id in ipairs(self.OsMains or {}) do
        local mt = id and id >= 0 and m:GetBoneMatrix(id)
        if mt then
            local T = self.Mains[k]
            T[#T + 1] = { p = mt:GetTranslation(), t = now }
            while #T > 10 do table.remove(T, 1) end
        end
    end
    -- le coup touche
    if self.Touche and now >= self.Touche then
        self.Touche = nil
        if S then Impact(self, S, m, self.CoupI or 1) end
    end
    -- la transformation en cage : il disparait dans la fumee, les batons jaillissent (poussiere a chaque pied)
    local bt = self:GetBarriereT()
    if bt > 0 and now - bt >= T_CAGE and self.CageVue ~= bt and S then
        self.CageVue = bt
        if now - bt < T_CAGE + 0.5 then
            S.Fumee(m:GetPos() + UP * 20, 1.2, 36, 26)
            local c, R = self:GetBarriereCentre(), self:GetBarriereRayon()
            local em = S.Em(c)
            for k = 1, 12 do
                local a = (k - 1) / 12 * 2 * pi
                local b = c + Vector(cos(a) * R, sin(a) * R, 4)
                if em then
                    for _ = 1, 3 do S.Poussiere(em, b, 22, 120, 1.1, 90, Rand(20, 80)) end
                    for _ = 1, 2 do S.Eclat(em, b, 180, 1.4) end
                end
            end
            S.Anneau(c + UP * 3, UP, R * 1.6, R * 2.6, 0.5, 255, 190, 90, 220)
            S.Lumiere(c + UP * 60, 420, 0.5, 3)
        end
    end
    self.EclatCage = max(0, (self.EclatCage or 0) - ft * 4)
    -- la trainee du baton, notee a chaque image
    if S and S.PoseBatonEnMain then
        local c, ang, L = S.PoseBatonEnMain(m, self.Echelle)
        if c then S.TraineeNoter(self.Trainee, c, ang:Forward(), L, now) end
    end
end

-- ── la cage de batons (Kongo Roheki) ──────────────────────────────────────────────────────────────────────────
local NB = 12
local function CageGeometrie(R) return R * 1.9, Clamp(R * 0.028, 2.4, 5) end

local function DessinerCage(S, c, R, t, eclat, eclate)
    local H, rad = CageGeometrie(R)
    -- 1. les montants : ils sortent du sol l'un apres l'autre, penches vers le centre
    for k = 1, NB do
        local a = (k - 1) / NB * 2 * pi
        local dk = Vector(cos(a), sin(a), 0)
        local u = eclate and 1 or Sortie((t - (k % 4) * 0.03) / 0.28)
        if u > 0 then
            -- le pied est enterre (l'embout d'or du bas reste sous le sol : le baton SORT de terre)
            local base = c + dk * (R * 1.02) - UP * (rad * 7)
            local haut = c + dk * (R * 0.62) + UP * H
            local ax = haut - base
            local Lp = ax:Length()
            ax:Normalize()
            local mid = base + ax * (Lp * 0.5 - (1 - u) * Lp)
            local ang = ax:Angle()
            local Ld, rd = Lp, rad
            if eclate then
                -- ils volent en eclats : projetes vers l'exterieur en tournant, et retrecissent
                mid = mid + dk * (R * 2.2 * eclate) + UP * (160 * eclate - 300 * eclate * eclate)
                ang:RotateAroundAxis(dk:Cross(UP), eclate * (240 + k * 11))
                Ld, rd = Lp * (1 - eclate * 0.7), rad * (1 - eclate * 0.6)
            elseif eclat > 0 then
                mid = mid + VectorRand() * eclat * 1.6
            end
            S.DessinerBaton(mid, ang, Ld, rd, eclate and 0.3 or (0.12 + 0.55 * eclat))
        end
    end
    if eclate then return end
    -- 2. deux ceintures de batons couches, qui glissent de l'exterieur
    for j, hh in ipairs({ 0.33, 0.7 }) do
        local u = Sortie((t - 0.2 - j * 0.08) / 0.25)
        if u > 0 then
            local h = H * hh
            local r = R * (1 - 0.38 * hh) + rad
            for k = 1, NB do
                local a0, a1 = (k - 1) / NB * 2 * pi, k / NB * 2 * pi
                local p0 = c + Vector(cos(a0) * r, sin(a0) * r, h)
                local p1 = c + Vector(cos(a1) * r, sin(a1) * r, h)
                local mid = (p0 + p1) * 0.5
                local dehors = Vector(mid.x - c.x, mid.y - c.y, 0) dehors:Normalize()
                mid = mid + dehors * (70 * (1 - u))
                if eclat > 0 then mid = mid + VectorRand() * eclat * 1.2 end
                local ax = p1 - p0
                local Lc = ax:Length() * 1.2
                ax:Normalize()
                S.DessinerBaton(mid, ax:Angle(), Lc, rad * 0.8, 0.1 + 0.5 * eclat)
            end
        end
    end
    -- 3. le sommet : deux batons croises qui descendent se poser
    local u = Sortie((t - 0.4) / 0.22)
    if u > 0 then
        local rt = R * 0.62 + rad
        for j = 0, 1 do
            local a = j * pi * 0.5 + pi / 12
            local ax = Vector(cos(a), sin(a), 0)
            S.DessinerBaton(c + UP * (H + rad + 70 * (1 - u)), ax:Angle(), rt * 2.3, rad, 0.2 + 0.5 * eclat)
        end
    end
end

-- ── dessin ────────────────────────────────────────────────────────────────────────────────────────────────────
function ENT:Draw()
    if ARK_KIRI_RENDU or not IsValid(self.Enma) then return end
    local owner = self:GetOwner()
    if not IsValid(owner) then return end
    local S = ARK_SINGE
    local now = CurTime()
    local m = self.Enma
    if EyePos():DistToSqr(self:GetPos()) > 6000 * 6000 then return end
    -- une seule mise a jour par image (reflets d'eau et autres passes : on redessine sans faire avancer)
    local fn = FrameNumber()
    if self.ArkImage ~= fn then
        self.ArkImage = fn
        self:MettreAJour(m, now)
    end
    local bt = self:GetBarriereT()
    if bt > 0 and now - bt > T_CAGE then
        if S and S.DessinerBaton then DessinerCage(S, self:GetBarriereCentre(), self:GetBarriereRayon(), now - bt - T_CAGE, self.EclatCage or 0) end
        return
    end
    m:DrawModel()
    -- l'Enma du jeu frappe a mains nues (dans le jeu, le baton est Enma lui-meme)
    if S and S.BatonEnMain and not self.Jeu then
        local lu = 0
        if self.CoupDebut and now - self.CoupDebut < 0.5 then lu = 0.6 * (1 - (now - self.CoupDebut) / 0.5) end
        S.BatonEnMain(m, self.Echelle, lu)
    end
end

function ENT:DrawTranslucent()
    if ARK_KIRI_RENDU then return end
    local owner = self:GetOwner()
    if not IsValid(owner) then return end
    local S = ARK_SINGE
    local now = CurTime()
    local bt = self:GetBarriereT()
    local enCage = bt > 0 and now - bt > T_CAGE
    -- l'Enma du jeu : les griffes laissent deux trainees d'or pendant les coups
    if self.Jeu and not enCage and self.CoupDebut then
        local x = now - self.CoupDebut
        local C = JEU.coups[self.CoupI or 1]
        local f = Clamp(1 - math.abs(x - C.contact) / 0.22, 0, 1)
        if f > 0.02 then
            render.SetMaterial(MAT_GRIFFE)
            for _, T in ipairs(self.Mains) do
                local n = #T
                if n >= 2 then
                    render.StartBeam(n)
                    for k, e in ipairs(T) do
                        local a = Clamp(1 - (now - e.t) / 0.16, 0, 1) * f * (k / n)
                        render.AddBeam(e.p, 9 * a + 1, k / n, Col(255 * a, 190 * a, 90 * a, 255))
                    end
                    render.EndBeam()
                end
            end
        end
    end
    -- la trainee d'or du baton pendant les coups
    if S and S.TraineeDessiner and not enCage and not self.Jeu then
        local f = 0
        if self.CoupDebut then
            local x = now - self.CoupDebut
            f = (x > 0.08 and x < 0.45) and 1 or 0
        end
        if self:EnBond(now) then f = max(f, 0.35) end
        S.TraineeDessiner(self.Trainee, now, 0.12, f)
    end
    -- la barre de vie (cachee dans le mode propre de l'outil de tournage)
    if ArkCam and ArkCam.Propre then return end
    local hp, mx = self:Health(), max(self:GetPVMax(), 1)
    if hp <= 0 then return end
    local haut
    if enCage then
        local H = CageGeometrie(self:GetBarriereRayon())
        haut = self:GetBarriereCentre() + UP * (H + 40)
    else
        haut = (IsValid(self.Enma) and self.Enma:GetPos() or self:GetPos()) + UP * 135
    end
    if EyePos():DistToSqr(haut) > 2200 * 2200 then return end
    local ang = EyeAngles()
    ang:RotateAroundAxis(ang:Right(), 90)
    ang:RotateAroundAxis(ang:Up(), -90)
    cam.Start3D2D(haut, ang, 0.12)
        local w, h = 300, 16
        local f = Clamp(hp / mx, 0, 1)
        surface.SetDrawColor(10, 8, 6, 200)
        surface.DrawRect(-w / 2 - 3, -h / 2 - 3, w + 6, h + 6)
        surface.SetDrawColor(120, 70, 18, 255)
        surface.DrawRect(-w / 2, -h / 2, w, h)
        surface.SetDrawColor(250, 190, 70, 255)
        surface.DrawRect(-w / 2, -h / 2, w * f, h)
        surface.SetDrawColor(255, 240, 190, 120)
        surface.DrawRect(-w / 2, -h / 2, w * f, 4)
        draw.SimpleTextOutlined(enCage and "Kongō Rōheki" or "Enma", "Trebuchet24", 0, -h - 10,
            Color(250, 200, 90), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 2, Color(0, 0, 0, 230))
    cam.End3D2D()
end

-- la cage qui tombe : les batons volent en eclats (l'entite est deja partie)
hook.Add("PostDrawOpaqueRenderables", "ArkEnma_Eclats", function(bDepth, bSky3D, b3DSky)
    if bDepth or b3DSky or (bSky3D and render.GetRenderTarget()) or ARK_KIRI_RENDU then return end
    local L = ARK_ENMA_ECLATS
    local S = ARK_SINGE
    if not L or #L == 0 or not S then return end
    local now = CurTime()
    for i = #L, 1, -1 do
        local e = L[i]
        local t = now - e.t0
        if t > 0.75 then
            table.remove(L, i)
        else
            DessinerCage(S, e.c, e.R, 1, 0, Sortie(t / 0.75))
        end
    end
end)
hook.Remove("PostDrawTranslucentRenderables", "ArkEnma_Eclats")   -- version v1 (translucide), remplacee

