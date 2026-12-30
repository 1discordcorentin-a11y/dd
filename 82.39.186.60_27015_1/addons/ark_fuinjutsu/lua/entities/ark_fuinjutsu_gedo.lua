-- oink.industries
-- lua source: addons/ark_fuinjutsu/lua/entities/ark_fuinjutsu_gedo.lua
-- ark_fuinjutsu_gedo (01/12/2026) : la statue GEDŌ MAZŌ du scellement Akatsuki (sh_ark_fuinjutsu_gedo.lua). Modèle porté de Storm
-- Connections (models/ark_fuinjutsu/gedo_mazo.mdl, séquences « sortie » et « cri »), à l'échelle du bijū. Sans collision.
-- Rendu : échelles d'os de Storm rejouées image par image (ARK_FUINJUTSU.GEDO.ECHELLES) ; point d'éclairage posé au milieu du corps
-- (piège « modèle tout noir » : pendant la sortie le centre du modèle est sous le sol ; $illumposition dans le QC + SetLightingOrigin).
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Gedō Mazō (Fuinjutsu)"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.AutomaticFrameAdvance = true

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "Echelle")
    self:NetworkVar("String", 0, "Seq")
    self:NetworkVar("String", 1, "Mode")       -- "aspirer" / "recracher"
    -- V2d (01/12, banc v2c : la statue devenait NOIRE quand elle était profonde, en montant et en redescendant : SetLightingOrigin
    -- ignoré, le moteur éclairait depuis $illumposition sous le sol) : l'entité reste POSÉE au sol, la montée / descente dans le sceau
    -- décale les OS côté client (ENT:Decaler) ; profondeur = NetworkVar (même paquet que NoDraw, pas d'image à pleine hauteur)
    self:NetworkVar("Float", 1, "DeplT")       -- début du déplacement (CurTime)
    self:NetworkVar("Float", 2, "DeplD")       -- durée (s)
    self:NetworkVar("Float", 3, "DeplP")       -- profondeur sous la place au sol (u) ; 0 = posée
    self:NetworkVar("Bool", 0, "DeplM")        -- true = monte (P -> 0), false = redescend (0 -> P)
end

local function G() return ARK_FUINJUTSU and ARK_FUINJUTSU.GEDO end
local function Lisse(k) k = math.Clamp(k, 0, 1) return k * k * (3 - 2 * k) end
-- profondeur courante sous la place au sol (u)
function ENT:Profondeur()
    local p = self:GetDeplP()
    if p <= 0 then return 0 end
    local k = Lisse((CurTime() - self:GetDeplT()) / math.max(self:GetDeplD(), 0.01))
    return self:GetDeplM() and p * (1 - k) or p * k
end

if SERVER then
    function ENT:Initialize()
        local g = G()
        self:SetModel(g and g.MODELE or "models/ark_fuinjutsu/gedo_mazo.mdl")
        self:SetModelScale(self:GetEchelle() > 0 and self:GetEchelle() or 3, 0)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_NONE)
        self:DrawShadow(true)
        if self:GetSeq() == "" then self:Jouer("cri", 1) end
    end
    -- joue une séquence : gel = cycle figé (0..1) ou nil (joue) ; suite = séquence enchaînée à la fin (figée sur sa dernière image)
    function ENT:Jouer(seq, gel, suite)
        local id = self:LookupSequence(seq)
        if not id or id < 0 then return end
        self:ResetSequence(id)
        self:SetCycle(gel or 0)
        self:SetPlaybackRate(gel and 0 or 1)
        self:SetSeq(seq)
        self.suite = suite
    end
    -- V2 (01/12, Toshi : « un sceau de fuinjutsu pour la faire apparaître », « à genoux ») : la statue MONTE du sceau (translation depuis
    -- sous le sol, déjà à genoux) et y REDESCEND à la fin. base = sa place au sol ; prof = profondeur de départ / d'arrivée (u)
    -- V2d : l'entité reste à base ; seule la profondeur (NetworkVars Depl*) change
    function ENT:Cacher(prof)                  -- sous le sol, en attente de Monter
        self:SetDeplP(prof)
        self:SetDeplM(true)
        self:SetDeplD(1)
        self:SetDeplT(CurTime() + 100000)
        self:SetNoDraw(true)
    end
    function ENT:Apparaitre()                  -- V3 : apparaît d'un coup à sa place (dans la brume d'invocation)
        self:SetDeplP(0)
        self:SetNoDraw(false)
    end
    function ENT:Monter(dur, base, prof)
        if base then self:SetPos(base) end
        self:SetDeplP(prof)
        self:SetDeplM(true)
        self:SetDeplD(dur or 1.5)
        self:SetDeplT(CurTime())
        self:SetNoDraw(false)
        self:SetNWFloat("ArkGedoMonte", CurTime())
    end
    function ENT:Descendre(dur, prof)
        self:SetDeplP(prof or (self:GetModelScale() * 520))
        self:SetDeplM(false)
        self:SetDeplD(dur or 2.6)
        self:SetDeplT(CurTime())
        self.finDepl = CurTime() + (dur or 2.6)
        self:SetNWFloat("ArkGedoDescend", CurTime())
    end
    function ENT:Think()
        if self.finDepl and CurTime() >= self.finDepl then
            self.finDepl = nil
            self:SetNoDraw(true)
        end
        if self.suite and self:GetPlaybackRate() > 0 and self:GetCycle() >= 0.999 then
            local s = self.suite
            self.suite = nil
            self:Jouer(s, nil)
        elseif not self.suite and self:GetPlaybackRate() > 0 and self:GetCycle() >= 0.999 then
            self:SetCycle(1)
            self:SetPlaybackRate(0)                   -- tient la dernière image
        end
        self:NextThink(CurTime())
        return true
    end
    return
end

function ENT:Initialize()
    local mn, mx = self:GetModelBounds()
    local s = math.max(self:GetEchelle(), 1)
    -- la sortie part de 30 m sous le sol (Storm) et les bras s'écartent : boîte de rendu large
    if mn then self:SetRenderBounds(Vector(-700, -700, -1700) * s, Vector(700, 700, 750) * s) end
    self:AddCallback("BuildBonePositions", function(ent) ent:Echelles() ent:Paupieres() ent:Decaler() end)
end

-- V4 -> V5 (02/12, Toshi : « je veux que tu fasses le modèle directement, où il y a la possibilité que les yeux s'ouvrent » ; « faut
-- faire en sorte qu'ils s'ouvrent vraiment, pas que tu mettes une image dessus ») : les 9 yeux du bandeau s'ouvrent DANS LE MODÈLE
-- (outils\gedo_storm\gedo_paupieres.py) : chaque paupière (os paup_h_k / paup_b_k, avec son épaisseur) GLISSE vers le haut / le bas et
-- RENTRE dans la tête en se repliant ; le GLOBE (os globe_k, vraie sphère, iris peint dessus) sort de l'orbite ; ouverture en 0,32 s
-- (on voit le mouvement), grandes ouvertes au BAM (NW « ArkGedoBam ») ; ensuite les globes REGARDENT (le bijū, sinon le lanceur), petits
-- mouvements vivants. NW « ArkGedoOuvFixe » (0..1, banc) : ouverture figée pour les gros plans fermé / mi-ouvert / ouvert.
local OUV_D = 0.32
function ENT:Ouverture()
    local fixe = self:GetNWFloat("ArkGedoOuvFixe", -1)
    if fixe >= 0 then return fixe, 0 end
    -- 02/12 RECRACHER : yeux DÉJÀ ouverts (NW « ArkGedoYeuxOuv »), qui regardent ; puis ils se FERMENT (NW « ArkGedoYeuxFerme ») :
    -- l'ouverture V5 jouée à l'envers en 0,32 s (le globe rentre, les paupières ressortent et se rejoignent)
    local yo = self:GetNWFloat("ArkGedoYeuxOuv", 0)
    if yo > 0 then
        local apres = math.max(0, CurTime() - yo)
        local tf = self:GetNWFloat("ArkGedoYeuxFerme", 0)
        if tf > 0 and CurTime() >= tf then
            local x = (CurTime() - tf) / OUV_D
            if x >= 1 then return 0, 0 end
            return 1 - x ^ 3, apres
        end
        return 1, apres
    end
    local tb = self:GetNWFloat("ArkGedoBam", 0)
    if tb <= 0 then return 0, 0 end
    local u = CurTime() - (tb - OUV_D)
    if u <= 0 then return 0, 0 end
    if u < OUV_D then local x = u / OUV_D return 1 - (1 - x) ^ 3, 0 end
    return 1 + 0.05 * math.exp(-(u - OUV_D) * 8) * math.sin((u - OUV_D) * 25), u - OUV_D
end
local function RotV(v, k, an)
    local c, s_ = math.cos(an), math.sin(an)
    return v * c + k:Cross(v) * s_ + k * (k:Dot(v) * (1 - c))
end
function ENT:Paupieres()
    local g = G()
    local PP = g and g.PAUPIERES
    if not PP then return end
    self.os = self.os or {}
    local function Os(nom)
        local id = self.os[nom]
        if id == nil then id = self:LookupBone(nom) or false self.os[nom] = id end
        return id
    end
    local it = Os(g.OS_TETE or "head")
    local mt = it and self:GetBoneMatrix(it)
    if not mt then return end
    local Ph = mt:GetTranslation()
    local kt = 1                                                 -- échelle Storm de l'os du bandeau à cette image (comme sa peau)
    local seq = self:GetSeq()
    local E = g.ECHELLES and g.ECHELLES[seq]
    if E and E[g.OS_TETE or "head"] then
        local n = g.SEQS[seq] and g.SEQS[seq].images or 1
        local f = math.Clamp(math.floor(self:GetCycle() * (n - 1) + 0.5), 0, n - 1) + 1
        kt = E[g.OS_TETE or "head"][f] or 1
    end
    local ms = self:GetModelScale() * kt
    local o, apres = self:Ouverture()
    local oc = math.Clamp(o, 0, 1)
    local cible = (o > 0.5) and g.CibleRegard and g.CibleRegard(self) or nil
    local function Cols(m)
        return Vector(m:GetField(1, 1), m:GetField(2, 1), m:GetField(3, 1)), Vector(m:GetField(1, 2), m:GetField(2, 2), m:GetField(3, 2)),
            Vector(m:GetField(1, 3), m:GetField(2, 3), m:GetField(3, 3))
    end
    local function Poser(m, cols, t)
        for col, v in ipairs(cols) do m:SetField(1, col, v.x) m:SetField(2, col, v.y) m:SetField(3, col, v.z) end
        m:SetTranslation(t)
    end
    for _, p in ipairs(PP) do
        local wu, wn
        for j, nom in ipairs({ p.haut, p.bas }) do
            local id = Os(nom)
            local m = id and self:GetBoneMatrix(id)
            if m then
                local c1, c2, c3 = Cols(m)
                wu = c1 * p.up.x + c2 * p.up.y + c3 * p.up.z
                wu:Normalize()
                wn = c1 * p.n.x + c2 * p.n.y + c3 * p.n.z
                wn:Normalize()
                local k = 1 - 0.55 * oc                           -- elle se replie...
                local cols = {}
                for col, cv in ipairs({ c1, c2, c3 }) do cols[col] = (cv - wu * (cv:Dot(wu) * (1 - k))) * kt end
                local sg = (j == 1) and 1 or -1                   -- ...glisse vers le haut (le bas) et rentre dans la tête
                local t = Ph + (m:GetTranslation() - Ph) * kt + (wu * (sg * p.h * 0.40) - wn * (p.dh * 1.30)) * (ms * oc)
                Poser(m, cols, t)
                self:SetBoneMatrix(id, m)
            end
        end
        local id = p.globe and Os(p.globe)
        local m = id and self:GetBoneMatrix(id)
        if m then
            local c1, c2, c3 = Cols(m)
            wn = wn or (c1 * p.n.x + c2 * p.n.y + c3 * p.n.z)
            wn:Normalize()
            local cols = { c1 * kt, c2 * kt, c3 * kt }
            local t = Ph + (m:GetTranslation() - Ph) * kt - wn * ((p.bombe + 0.5) * ms * (1 - oc))   -- caché tant que c'est fermé
            if cible and apres > 0 then                           -- le regard : il tourne vers la cible (14° au plus), vivant
                local d = cible - t
                d:Normalize()
                local ax = wn:Cross(d)
                local sn = ax:Length()
                if sn > 1e-4 then
                    ax:Mul(1 / sn)
                    local an = math.min(math.asin(math.min(sn, 1)), math.rad(14)) * math.Clamp(apres / 0.5, 0, 1)
                    an = an + math.rad(1.5) * math.sin(CurTime() * 2.3 + p.k)
                    for col = 1, 3 do cols[col] = RotV(cols[col], ax, an) end
                end
            end
            Poser(m, cols, t)
            self:SetBoneMatrix(id, m)
        end
    end
end

-- V2d : montée / descente dans le sceau = tous les os décalés vers le bas (l'entité, donc son éclairage, reste au sol)
function ENT:Decaler()
    local p = self:Profondeur()
    if p < 0.5 then return end
    for i = 0, self:GetBoneCount() - 1 do
        local m = self:GetBoneMatrix(i)
        if m then
            local t = m:GetTranslation()
            t.z = t.z - p
            m:SetTranslation(t)
            self:SetBoneMatrix(i, m)
        end
    end
end

-- échelles d'os Storm de l'image courante (01/12, banc p4 : la statue FLOTTAIT avec ManipulateBoneScale) : le MDL garde les positions
-- d'os du jeu ; l'échelle MONDE de chaque os (G.ECHELLES) est posée sur sa matrice (peau grossie / amincie autour de l'os, comme Storm)
local VK = Vector(1, 1, 1)
function ENT:Echelles()
    local g = G()
    local seq = self:GetSeq()
    local E = g and g.ECHELLES and g.ECHELLES[seq]
    if not E then return end
    local n = g.SEQS[seq] and g.SEQS[seq].images or 1
    local f = math.Clamp(math.floor(self:GetCycle() * (n - 1) + 0.5), 0, n - 1) + 1
    self.os = self.os or {}
    for b, ks in pairs(E) do
        local id = self.os[b]
        if id == nil then id = self:LookupBone(b) or false self.os[b] = id end
        local k = id and ks[f] or 1
        if id and k ~= 1 then
            local m = self:GetBoneMatrix(id)
            if m then
                VK.x, VK.y, VK.z = k, k, k
                m:Scale(VK)
                self:SetBoneMatrix(id, m)
            end
        end
    end
end

-- 01/12 (bancs p1, p3) : avec sa grande boîte de rendu, la statue était AUSSI dessinée dans la passe du ciel 3D (copie géante, sombre et
-- brumeuse, qui flottait dans le ciel) : pas de dessin pendant la passe du ciel
local CIEL = false
hook.Add("PreDrawSkyBox", "ArkFuinjutsuGedo_Ciel", function() CIEL = true end)
hook.Add("PostDrawSkyBox", "ArkFuinjutsuGedo_Ciel", function() CIEL = false end)

function ENT:Draw(flags)
    if CIEL then return end
    local g = G()
    -- V2 : à genoux ; pendant qu'elle monte du sceau ou y redescend, le point d'éclairage reste au-dessus du sol (sa place finale)
    local H = (g and (g.HAUTEUR_GENOUX_TOT or g.HAUTEUR_MDL) or 549) * self:GetModelScale()
    local base = self:GetNWVector("ArkGedoBase", vector_origin)
    local o = (base ~= vector_origin) and base or self:GetPos()
    render.SetLightingOrigin(o + Vector(0, 0, math.max(H * 0.5, 60)))
    -- V4 : elle TIRE par à-coups (G.TireStatue) et RECULE quand la chaîne casse (NW « ArkGedoRecul ») : buste penché en arrière
    local k = g and g.TireStatue and g.TireStatue(self) or 0
    local tr = self:GetNWFloat("ArkGedoRecul", 0)
    if tr > 0 and CurTime() > tr then
        local u = CurTime() - tr
        k = math.max(k, 2.6 * math.sin(math.min(u / 0.10, 1) * math.pi / 2) * math.exp(-math.max(0, u - 0.10) * 1.4))
    end
    if k > 0.005 then
        local fw = self:GetNetworkAngles():Forward()
        self:SetRenderOrigin(self:GetNetworkOrigin() - fw * (H * 0.010 * k))
        self:SetRenderAngles(self:GetNetworkAngles() + Angle(-1.6 * k, 0, 0))
        self.arkRendu = true
    elseif self.arkRendu then
        self.arkRendu = nil
        self:SetRenderOrigin(nil)
        self:SetRenderAngles(nil)
    end
    self:DrawModel(flags)
end

