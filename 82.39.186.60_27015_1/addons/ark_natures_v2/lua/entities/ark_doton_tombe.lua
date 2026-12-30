-- oink.industries
-- lua source: addons/ark_natures_v2/lua/entities/ark_doton_tombe.lua
-- Doton (Arkaia) : bloc de la Motte de terre (Jirobo eveille, Sphere of Graves).
-- AJOUT sortie du sol (decision de Core, demande de l'user), images 6 a 19, pas dans les donnees. Tenue : attach_fire00 de l'Anm, images 19 a 43. Lancer image 43 : vol du XML rock_e_blt00, vitesse, gravite, guidage et rayons d'origine, depart horizontal.

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Bloc de la Motte de terre"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OTHER

ARK_DOTON = ARK_DOTON or {}
local E = ARK_DOTON

-- position avant le lancer, en repere lanceur : image f (flottant) de l'Anm
local function PoseAvant(d, f)
    if f < d.img_tir then
        local k = math.Clamp((f - d.img_sortie) / (d.img_tir - d.img_sortie), 0, 1)
        k = k * k * (3 - 2 * k)         -- depart doux : la butte sortait du sol en une image (QA)
        return LerpVector(k, d.sortie, d.suivi[1])
    end
    local n = f - d.img_tir
    local i = math.Clamp(math.floor(n), 0, #d.suivi - 2)
    return LerpVector(math.Clamp(n - i, 0, 1), d.suivi[i + 1], d.suivi[i + 2])
end

if CLIENT then
    function ENT:Draw() end

    -- rendu des cailloux du rang D avec un peu plus de lumiere ambiante : le bloc, enorme et rond, avait tout le dessous au palier sombre de la rampe (QA)
    local function Dessiner(self, flags)
        local R = E.ROCHE_RENDU
        local a = Angle(0, self.ArkDotonYaw or 0, 0)
        local dd = a:Forward() * R.dir.x + a:Right() * R.dir.y + Vector(0, 0, R.dir.z)
        dd:Normalize()
        render.SuppressEngineLighting(true)
        render.ResetModelLighting(R.ambiante.x + 0.3, R.ambiante.y + 0.3, R.ambiante.z + 0.3)      -- l'ambiante des cailloux du rang D vaut 0
        render.SetLocalModelLights({ { type = MATERIAL_LIGHT_DIRECTIONAL, color = R.directe, dir = dd } })
        self:DrawModel(flags)
        render.SetLocalModelLights()
        render.SuppressEngineLighting(false)
    end

    function ENT:Think()
        local t = CurTime()
        local d = E.TOMBES
        if not d then return end
        -- donnees reseau pas encore arrivees : sans ce garde-fou le client croyait le bloc deja lance et figeait une hauteur de vol fausse, sous le sol (« demi-dome », clignotement a la naissance, QA)
        local t0 = self:GetNWFloat("ArkDotonT0", 0)
        if t0 == 0 then return end
        -- 18/12 : IsValid et pas seulement nil, comme le Pilon (06/12) : le modele client peut etre supprime sous l'entite ;
        -- on le recree au lieu d'appeler SetPos sur un NULL a chaque image.
        if not IsValid(self.Corps) then
            local c = ClientsideModel(d.mdl, RENDERGROUP_OPAQUE)
            if not IsValid(c) then return end
            c:SetNoDraw(false)
            c:DrawShadow(true)
            c:CreateShadow()                -- un ClientsideModel n'a pas d'ombre sans cela ; le clip montre une grande ombre au sol
            c:SetRenderBounds(Vector(-400, -400, -400), Vector(400, 400, 400))
            c.ArkDotonYaw = self:GetNWFloat("ArkDotonYaw0", 0)
            c.RenderOverride = Dessiner
            if E.RT and E.RT.Actif() then                -- 27/11 retouches discretes : normales + phong, meme ambiante (+0,3), ombre douce au sol
                E.RT.Habiller(c)
                local R = E.ROCHE_RENDU
                c.RT_AMB = Vector(R.ambiante.x + 0.3, R.ambiante.y + 0.3, R.ambiante.z + 0.3)
                c.RenderOverride = E.RT.DessinerRoche
            end
            c.Matrice = Matrix()
            self.Corps = c
            self.TPrec = t
        end
        local c = self.Corps
        local origine = self:GetNWVector("ArkDotonOrigine", self:GetPos())
        local rep = Angle(0, c.ArkDotonYaw, 0)
        local dt = math.max(t - self.TPrec, 0)
        self.TPrec = t
        local e = t - t0
        local pos
        if e < 0 then
            pos = LocalToWorld(PoseAvant(d, d.img_lancer + e * 30 * d.accel), angle_zero, origine, rep)
        else
            if not self.PosH then self.PosH = LocalToWorld(d.suivi[#d.suivi], angle_zero, origine, rep) self.Z0 = self.PosH.z end
            -- calcule ici a chaque image, comme le serveur ; recalage doux sur la position recue a cause du guidage
            self.PosH = self.PosH + Angle(0, self:GetNWFloat("ArkDotonYaw", 0), 0):Forward() * (self:GetNWFloat("ArkDotonVh", d.v * d.accel) * dt)
            local srv = self:GetPos()
            self.PosH.x = Lerp(0.02, self.PosH.x, srv.x)
            self.PosH.y = Lerp(0.02, self.PosH.y, srv.y)
            pos = Vector(self.PosH.x, self.PosH.y, self.Z0 - 0.5 * d.g * d.accel * d.accel * e * e)      -- meme trajectoire, parcourue plus vite
        end
        c:SetPos(pos)
        -- ECART : roulement leger (donnees : rotation nulle) : la tenue au point fixe de l'Anm se lisait comme un gel, et le clip montre un rocher qui avance en roulant
        c:SetAngles(Angle((e < 0) and (e * 20) or (e * 150 - 50 * math.min(e / 0.12, 1)), c.ArkDotonYaw, 0))      -- QA v8, v9 : le decalage de -50 degres n'agit qu'apres le lancer : la montee garde sa face ;       -- QA v4 : le clip roule ; QA v5 : a 360 degres/s le dessous mouchete se voyait
        local s = d.croissance[1]
        c.Matrice:SetScale(Vector(s, s, s))
        c:EnableMatrix("RenderMultiply", c.Matrice)
        if c.RT then E.RT.Placer(c, pos, c:GetAngles(), Vector(s, s, s)) end
        self:SetNextClientThink(t)
        return true
    end

    function ENT:OnRemove()
        if IsValid(self.Corps) and self.Corps.RT and E.RT then E.RT.Fin(self.Corps) end
        if IsValid(self.Corps) then self.Corps:Remove() end
    end
    return
end

-- o : { origine, yaw, avant (s avant le lancer), lanceur, Cibles(pos, rayon), cible (ou nil), SurImpact(ent, pos, parCible) }
function E.Tombe(o)
    local e = ents.Create("ark_doton_tombe")
    if not IsValid(e) then return nil end
    local rep = Angle(0, o.yaw, 0)
    e:SetPos(LocalToWorld(E.TOMBES.sortie, angle_zero, o.origine, rep))
    e:SetAngles(rep)
    e:SetOwner(o.lanceur)
    e.Opts = o
    e.Yaw = o.yaw
    e:SetNWFloat("ArkDotonYaw0", o.yaw)
    e:SetNWFloat("ArkDotonYaw", o.yaw)
    e:SetNWVector("ArkDotonOrigine", o.origine)
    e:SetNWFloat("ArkDotonT0", CurTime() + o.avant)
    -- 08/12 (Toshi : la motte s'ecrase la ou on regarde) : point vise (o.vise) : vitesse a plat reglee pour que le centre du
    -- bloc arrive a rayon_sol au-dessus de lui en tombant (meme gravite), bornee a [0,25 ; 2,5] x la vitesse d'origine. Posee
    -- a la creation : le client la lit des le premier instant du vol. Sans point vise : vitesse d'origine.
    local d = E.TOMBES
    e.Vh = d.v * d.accel
    if o.vise then
        local p0 = LocalToWorld(d.suivi[#d.suivi], angle_zero, o.origine, rep)
        local chute = p0.z - (o.vise.z + d.rayon_sol)
        local plat = Vector(o.vise.x - p0.x, o.vise.y - p0.y, 0):Length()
        if chute > 1 then
            e.Vh = math.Clamp(plat / math.sqrt(2 * chute / (d.g * d.accel * d.accel)), d.v * d.accel * 0.25, d.v * d.accel * 2.5)
        end
    end
    e:SetNWFloat("ArkDotonVh", e.Vh)
    e:Spawn()
    e:Activate()
    return e
end

function ENT:UpdateTransmitState() return TRANSMIT_ALWAYS end

function ENT:Initialize()
    self:SetModel("models/hunter/plates/plate.mdl")
    self:DrawShadow(false)
    self:SetSolid(SOLID_NONE)
    self:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
    self:SetMoveType(MOVETYPE_NONE)
    local o = self.Opts or {}
    self.T0 = CurTime() + (o.avant or 0)
    self:NextThink(CurTime())
end

function ENT:Finir(pos, parCible)
    if self.Fini then return end
    self.Fini = true
    local o = self.Opts or {}
    if o.SurImpact then pcall(o.SurImpact, self, pos, parCible) end
    -- le bloc reste 4 images sous le flash, qui le masque : il disparaissait en une image, sans rien devant (QA)
    self:Remove()      -- QA 07/11 : le bloc restait entier sous le hit ; QA v8 : retire a l'image du contact
end

function ENT:Think()
    local o, d = self.Opts or {}, E.TOMBES
    local now = CurTime()
    if not d or self.Fini then return end
    local rep = Angle(0, o.yaw, 0)
    if now < self.T0 then
        self:SetPos(LocalToWorld(PoseAvant(d, d.img_lancer + (now - self.T0) * 30 * d.accel), angle_zero, o.origine, rep))
        self:NextThink(now)
        return true
    end
    if not self.PosVol then
        self.PosVol = LocalToWorld(d.suivi[#d.suivi], angle_zero, o.origine, rep)
        self.Z0 = self.PosVol.z
        self.TPrec = now
    end
    local dt = now - self.TPrec
    self.TPrec = now
    local e = now - self.T0
    if IsValid(o.cible) then
        local vers = (o.cible:WorldSpaceCenter() - self.PosVol):Angle().y
        self.Yaw = math.ApproachAngle(self.Yaw, vers, d.guidage_deg_par_img * 30 * d.accel * dt)
        self:SetNWFloat("ArkDotonYaw", self.Yaw)
    end
    local dir = Angle(0, self.Yaw, 0):Forward()
    self.PosVol = self.PosVol + dir * ((self.Vh or d.v * d.accel) * dt)
    local p = Vector(self.PosVol.x, self.PosVol.y, self.Z0 - 0.5 * d.g * d.accel * d.accel * e * e)
    self:SetPos(p)
    -- personnage : rayon de touche du XML
    if o.Cibles and #o.Cibles(p, d.rayon_touche) > 0 then self:Finir(p, true) return end
    -- monde : rayon monde du XML (le centre du bloc descend donc a ~58 u du sol, le bloc s'y enfonce comme au jeu)
    local bas = util.TraceLine({ start = p, endpos = p - Vector(0, 0, d.rayon_sol), mask = MASK_SOLID_BRUSHONLY })
    if bas.Hit then self:Finir(p) return end
    local avant = util.TraceLine({ start = p, endpos = p + dir * d.rayon_sol, mask = MASK_SOLID_BRUSHONLY })
    if avant.Hit then self:Finir(p) return end
    if e > d.vie_max / d.accel then self:Finir(p) return end
    self:NextThink(now)
    return true
end

