-- oink.industries
-- lua source: addons/lbdh_pistolet_signal/lua/entities/lbdh_fusee_signal.lua
--[[ LBDH - Fusée de signalisation (tirée par les pistolets, voir lua/autorun/lbdh_signal.lua).

     Le serveur suit la trajectoire calculée et cherche les impacts : un sol
     l'arrête (elle y brûle encore LBDH_Signal.AuSol secondes), un mur, un
     plafond, le ciel ou un joueur la fait retomber, l'eau l'éteint. Le client la dessine (halo vu de toute la carte, lumière, fumée,
     étincelles) dans PostDrawTranslucentRenderables : l'entité elle-même n'a
     rien à afficher. ]]

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Fusée de signalisation"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "Couleur")
    self:NetworkVar("Float", 0, "Allumage") -- départ du tir : la combustion se compte de là
    self:NetworkVar("Float", 1, "Debut")    -- début du trajet en cours (un rebond en recommence un)
    self:NetworkVar("Float", 2, "Arret")    -- posée depuis (0 = en vol) ; elle est alors en Depart
    self:NetworkVar("Vector", 0, "Depart")
    self:NetworkVar("Vector", 1, "Elan")
end

-- Position à l'instant t (CurTime).
function ENT:PositionA(t)
    if self:GetArret() > 0 then return self:GetDepart() end
    -- côté client : déjà posée, en avance sur le serveur (voir ENT:SuivreSol)
    if self.PoseCl and self.PoseDebut == self:GetDebut() then return self.PoseCl end
    return LBDH_Signal.Position(self:GetDepart(), self:GetElan(), math.max(t - self:GetDebut(), 0))
end

function ENT:Teinte()
    local c = LBDH_Signal.Couleurs[self:GetCouleur()] or LBDH_Signal.Couleurs[1]
    return c.col
end

-- Intensité 0..1 : allumage en 0,2 s, pleine en vol, extinction sur les deux
-- dernières secondes au sol. Pas de scintillement ici : il ferait pulser la
-- lumière et le halo, donc tout le décor (retour du 04/11 : « ça clignote »).
function ENT:Eclat(t)
    local age = t - self:GetAllumage()
    if age < 0 then return 0 end
    local e = math.min(age / 0.2, 1)
    local arret = self:GetArret()
    if arret > 0 then
        local reste = LBDH_Signal.AuSol - (t - arret)
        if reste <= 0 then return 0 end
        if reste < 2 then e = e * reste / 2 end
    end
    return e
end

if SERVER then
    function ENT:Initialize()
        self:SetModel("models/hunter/plates/plate.mdl")
        self:SetNoDraw(true)
        self:DrawShadow(false)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_NONE)
        self.Prec = self:GetDepart()
    end

    -- Vue de toute la carte, hors PVS compris.
    function ENT:UpdateTransmitState()
        return TRANSMIT_ALWAYS
    end

    function ENT:Repartir(pos, elan)
        self:SetDepart(pos)
        self:SetElan(elan)
        self:SetDebut(CurTime())
        self:SetPos(pos)
        self.Prec = pos
    end

    local EAU = bit.bor(CONTENTS_WATER, CONTENTS_SLIME)
    local MASQUE = bit.bor(MASK_SOLID, EAU)

    function ENT:Think()
        local t = CurTime()
        local arret = self:GetArret()
        if (arret > 0 and t - arret > LBDH_Signal.AuSol + 0.5) or t - self:GetAllumage() > LBDH_Signal.VolMax then
            self:Remove()
            return
        end

        if arret == 0 then
            local p = self:PositionA(t)
            local tr = util.TraceLine({
                start = self.Prec, endpos = p, mask = MASQUE,
                -- le tireur ne bloque pas sa propre fusée au départ
                filter = (t - self:GetAllumage() < 0.3) and { self, self:GetOwner() } or self,
            })
            if tr.Hit and bit.band(tr.Contents or 0, EAU) ~= 0 then
                -- tombée à l'eau : éteinte
                self:Remove()
                return
            elseif tr.Hit then
                local e = tr.Entity
                local vivant = IsValid(e) and (e:IsPlayer() or e:IsNPC() or e:IsVehicle())
                if tr.HitNormal.z > 0.6 and not vivant and not tr.HitSky then
                    -- un sol : elle y finit de brûler
                    local pos = tr.HitPos + tr.HitNormal * 2
                    self:SetDepart(pos)
                    self:SetArret(t)
                    self:SetPos(pos)
                else
                    -- un mur, un plafond, le ciel, un joueur, un véhicule : elle
                    -- retombe (avant le 04/11, le ciel la supprimait en vol)
                    self:Repartir(tr.HitPos + tr.HitNormal * 4, tr.HitNormal * 60 + Vector(0, 0, -40))
                end
            else
                self:SetPos(p)
                self.Prec = p
            end
        end

        self:NextThink(t + 0.05)
        return true
    end
end

if CLIENT then
    -- Halo additif (la nuit) ; point coloré en mélange normal, seul visible sur
    -- un ciel de jour où un additif s'efface (essai du 25/10 sur Cavigny).
    local HALO = Material("sprites/light_glow02_add")
    local POINT = CreateMaterial("lbdh_fusee_point", "UnlitGeneric", {
        ["$basetexture"] = "particle/particle_glow_04",
        ["$translucent"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
    })
    local BLANC = Color(255, 255, 255)
    local actives = {}

    function ENT:Initialize()
        actives[self] = true
        self.Fumee = 0
        -- allumage et combustion : fumigène et torche d'Enlisted (pack ARC9 LBDH) ;
        -- combustion.wav porte un repère de boucle, Source la rejoue sans fin
        self:EmitSound("weapons/arc9_lbdh/signal/allumage_" .. math.random(1, 3) .. ".wav", 80, math.random(96, 104), 0.8)
        self.Son = CreateSound(self, "weapons/arc9_lbdh/signal/combustion.wav")
        if self.Son then
            self.Son:SetSoundLevel(75)
            self.Son:PlayEx(0.5, 100)
        end
    end

    function ENT:OnRemove()
        actives[self] = nil
        if self.Son then self.Son:Stop() end
        if self.Emetteur then
            self.Emetteur:Finish()
            self.Emetteur = nil
        end
    end

    function ENT:Draw() end

    -- Le serveur cherche les impacts toutes les 0,05 s et l'annonce avec le
    -- ping de retard : sans ce suivi, la fusée s'enfoncerait dans le sol puis
    -- remonterait d'un coup. Le client cherche donc le sol lui-même.
    function ENT:SuivreSol(t)
        if self:GetArret() > 0 then return end
        local debut = self:GetDebut()
        if self.PrecDebut ~= debut then
            -- nouveau trajet (départ ou rebond annoncé par le serveur)
            self.PrecDebut, self.PrecCl, self.PoseCl = debut, self:GetDepart(), nil
        end
        if self.PoseCl then return end
        local p = LBDH_Signal.Position(self:GetDepart(), self:GetElan(), math.max(t - debut, 0))
        local tr = util.TraceLine({ start = self.PrecCl, endpos = p, mask = MASK_SOLID, filter = { self, self:GetOwner() } })
        local e = tr.Entity
        if tr.Hit and not tr.HitSky and tr.HitNormal.z > 0.6
            and not (IsValid(e) and (e:IsPlayer() or e:IsNPC() or e:IsVehicle())) then
            self.PoseCl, self.PoseDebut = tr.HitPos + tr.HitNormal * 2, debut
        else
            self.PrecCl = p
        end
    end

    function ENT:Think()
        local t = CurTime()
        self:SuivreSol(t)
        local e = self:Eclat(t)
        local p = self:PositionA(t)
        local c = self:Teinte()
        local d2 = EyePos():DistToSqr(p)
        local sol = self:GetArret() > 0 or self.PoseCl ~= nil

        if self.Son then self.Son:ChangeVolume(0.5 * e, 0.1) end

        -- lumière fixe (sans pulsation) ; au sol, elle n'éclaire que les abords
        if e > 0 and d2 < 7000 * 7000 then
            local dl = DynamicLight(self:EntIndex())
            if dl then
                dl.pos = sol and (p + Vector(0, 0, 12)) or p
                dl.r, dl.g, dl.b = c.r, c.g, c.b
                dl.brightness = sol and 2.5 or 3
                dl.size = (sol and 650 or (self:GetCouleur() == 3 and 2600 or 1800)) * e
                dl.decay = 4000
                dl.dietime = t + 0.15
            end
        end

        -- traînée de fumée blanche (plus claire que le ciel de jour, sinon elle
        -- s'y fond), un peu teintée de la couleur de la fusée ; et étincelles.
        -- Au sol : panache qui monte, deux fois moins dense.
        if e > 0 and t >= self.Fumee and d2 < 9000 * 9000 then
            self.Fumee = t + (d2 < 5000 * 5000 and 0.03 or 0.08) * (sol and 2 or 1)
            if not self.Emetteur then
                self.Emetteur = ParticleEmitter(p)
                -- l'émetteur suit la fusée : sans une boîte large, le moteur
                -- écarte les bouffées restées en arrière (traînée coupée)
                self.Emetteur:SetBBox(Vector(-6000, -6000, -6000), Vector(6000, 6000, 6000))
            end
            self.Emetteur:SetPos(p)
            local f = self.Emetteur:Add("particle/smokesprites_000" .. math.random(1, 9), p)
            if f then
                f:SetVelocity(VectorRand() * 8 + Vector(0, 0, sol and 28 or 6))
                f:SetDieTime(math.Rand(4, 6))
                f:SetStartAlpha(200 * e)
                f:SetEndAlpha(0)
                f:SetStartSize(14)
                f:SetEndSize(math.Rand(55, 75))
                f:SetRoll(math.Rand(0, 360))
                f:SetRollDelta(math.Rand(-0.4, 0.4))
                f:SetColor(235 + (c.r - 235) * 0.1, 235 + (c.g - 235) * 0.1, 235 + (c.b - 235) * 0.1)
                f:SetAirResistance(30)
            end
            if math.random() < 0.5 then
                local s = self.Emetteur:Add("effects/spark", p)
                if s then
                    s:SetVelocity(VectorRand() * 60 + (sol and Vector(0, 0, 50) or vector_origin))
                    s:SetGravity(Vector(0, 0, -300))
                    s:SetDieTime(math.Rand(0.4, 0.8))
                    s:SetStartAlpha(255)
                    s:SetEndAlpha(0)
                    s:SetStartSize(1.5)
                    s:SetEndSize(0)
                    s:SetStartLength(6)
                    s:SetEndLength(0)
                    s:SetColor(c.r, c.g, c.b)
                end
            end
        end

        self:SetNextClientThink(t)
        return true
    end

    -- Tailles proportionnelles à la distance : la fusée garde à peu près la même
    -- taille à l'écran, de près comme de l'autre bout de la carte. Les sprites
    -- gardent le test de profondeur : un bâtiment cache la fusée. Halo réduit
    -- le 04/11 (il faisait des éclairs dans le ciel, coupés par le relief) ;
    -- seul le cœur blanc scintille, lentement.
    local COULEUR = Color(255, 255, 255)
    local HAUSSE = Vector(0, 0, 6)
    hook.Add("PostDrawTranslucentRenderables", "lbdh_fusees_signal", function(profondeur, ciel, ciel3d)
        if profondeur or ciel or ciel3d or next(actives) == nil then return end
        local t = CurTime()
        local oeil = EyePos()
        for ent in pairs(actives) do
            if IsValid(ent) then
                local e = ent:Eclat(t)
                if e > 0 then
                    local p = ent:PositionA(t)
                    -- au sol, un peu relevée : le halo n'est pas coupé en deux par le terrain
                    if ent:GetArret() > 0 or ent.PoseCl then p = p + HAUSSE end
                    local d = oeil:Distance(p)
                    local c = ent:Teinte()
                    local h = math.Clamp(d * 0.12, 60, 3600) * e
                    local k = math.Clamp(d * 0.06, 24, 1800) * e
                    local i = ent:EntIndex()
                    local b = k * 0.35 * (1 + 0.05 * math.sin(t * 7 + i) + 0.03 * math.sin(t * 17 + i * 3))
                    render.SetMaterial(HALO)
                    render.DrawSprite(p, h, h, c)
                    render.SetMaterial(POINT)
                    COULEUR.r, COULEUR.g, COULEUR.b, COULEUR.a = c.r, c.g, c.b, 255 * e
                    render.DrawSprite(p, k, k, COULEUR)
                    render.SetMaterial(HALO)
                    render.DrawSprite(p, b, b, BLANC)
                end
            else
                actives[ent] = nil
            end
        end
    end)
end

