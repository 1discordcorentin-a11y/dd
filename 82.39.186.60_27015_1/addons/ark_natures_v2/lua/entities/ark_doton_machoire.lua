-- oink.industries
-- lua source: addons/ark_natures_v2/lua/entities/ark_doton_machoire.lua
-- Doton (Arkaia) : horloge des murs des Machoires de schiste, base de reference Doton_07. Invisible. Murs, poussiere et gravats : PCF du jeu ; seul le deplacement du point de controle des murs est en Lua (ecart signale), comme AttachParticle sur une boite qui se deplace dans de reference.
-- Repere de la reference : boite a lacet owner + 90, particule a + 90 de plus : lacet Source du CP0 = lacet du lanceur + 180. Gauche : -droite x 1 500 cm.

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Murs des Machoires de schiste"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OTHER

ARK_DOTON = ARK_DOTON or {}
local E = ARK_DOTON
local PCF = "arkaia_doton_machoires_fx"

-- distance de chaque mur au centre au temps t depuis la sortie
function E.MachoireEcart(d, t)
    if t <= d.depart then return d.ecart end
    return Lerp(math.Clamp((t - d.depart) / d.fermeture, 0, 1), d.ecart, d.ecart_min or 0)
end

if CLIENT then
    function ENT:Draw() end

    local function Poser(fx, pos, ang)
        fx:SetControlPoint(0, pos)
        fx:SetControlPointOrientation(0, ang:Forward(), ang:Right(), ang:Up())
    end

    function ENT:Think()
        local d = E.MACHOIRES
        local t0 = self:GetNWFloat("ArkT0", 0)
        if not d or t0 == 0 or CurTime() < t0 then return end
        local t = CurTime() - t0
        local centre = self:GetNWVector("ArkCentre")
        local yaw = self:GetNWFloat("ArkYaw", 0)
        local rt = E.RT and E.RT.Actif() and E.MACHOIRES_ENFANTS and #E.MACHOIRES_ENFANTS > 0
        if not self.Tout and rt then      -- 27/11 retouches : sous-systemes de « tout » sans les nuages d'air, point leve de 3 u (roches noires) : sous-systemes de « tout » lances seuls (memes instants), sauf les nuages d'air
            local ang = Angle(0, yaw + 180, 0)
            self.Tout = true
            self.Enfants = {}
            local c3 = centre + Vector(0, 0, 3)
            for _, n in ipairs(E.MACHOIRES_ENFANTS) do
                local fx = CreateParticleSystemNoEntity(n, c3, ang)
                if IsValid(fx) then Poser(fx, c3, ang) self.Enfants[#self.Enfants + 1] = fx end
            end
        end
        if not self.Tout then      -- explosions : une seule racine, instants dans le PCF
            local ang = Angle(0, yaw + 180, 0)
            self.Tout = CreateParticleSystemNoEntity(PCF .. "_tout", centre, ang)
            if IsValid(self.Tout) then Poser(self.Tout, centre, ang) else self.Tout = true end
        end
        -- demande de l'user, 20 h 17 et 20 h 36 : 3 paires des murs de la reference, grandes faces parallèles, se referment l'une contre l'autre, puis rentrent sous le sol
        self.Paires = self.Paires or {}
        local m = d.mur
        for i, p in ipairs(d.claquements) do
            local st = self.Paires[i]
            local u = t - p.t
            if u >= 0 and st == nil then
                local ang = Angle(0, yaw + 180 + p.rot, 0)
                st = { ang = ang, dr = Angle(0, yaw + p.rot, 0):Right(), g = CreateParticleSystemNoEntity(PCF .. "_mur_g", centre, ang), d = CreateParticleSystemNoEntity(PCF .. "_mur_d", centre, ang) }
                self.Paires[i] = st
            end
            if st then
                local k = math.Clamp((u - m.depart) / m.fermeture, 0, 1)      -- TranslateTo de la reference : lineaire
                local e = Lerp(k, p.ecart, m.ecart_min)
                local s = math.Clamp((u - m.depart - m.fermeture - m.impact - m.tenue) / m.enfonce, 0, 1)
                local b = Vector(0, 0, -m.enfonce_z * s)
                if IsValid(st.g) then Poser(st.g, centre - st.dr * e + b, st.ang) end
                if IsValid(st.d) then Poser(st.d, centre + st.dr * e + b, st.ang) end
                if rt and E.RT.OmbreMur then      -- 27/11 retouches : ombre douce des murs au sol (couleur des murs inchangee)
                    local k = math.Clamp(u / m.depart, 0, 1) * (1 - s)
                    local lg = Angle(0, yaw + p.rot, 0):Forward()
                    E.RT.OmbreMur(self:EntIndex() * 10 + i * 2, centre - st.dr * e, lg, 1080, 300, k)
                    E.RT.OmbreMur(self:EntIndex() * 10 + i * 2 + 1, centre + st.dr * e, lg, 1080, 300, k)
                end
                if s >= 1 then
                    if IsValid(st.g) then st.g:StopEmissionAndDestroyImmediately() end
                    if IsValid(st.d) then st.d:StopEmissionAndDestroyImmediately() end
                    self.Paires[i] = false
                end
            end
        end
    end

    function ENT:OnRemove()
        if self.Tout and self.Tout ~= true and IsValid(self.Tout) then self.Tout:StopEmissionAndDestroyImmediately() end
        for _, fx in ipairs(self.Enfants or {}) do if IsValid(fx) then fx:StopEmissionAndDestroyImmediately() end end
        for _, st in pairs(self.Paires or {}) do
            if st then
                if IsValid(st.g) then st.g:StopEmissionAndDestroyImmediately() end
                if IsValid(st.d) then st.d:StopEmissionAndDestroyImmediately() end
            end
        end
    end
    return
end

function E.Machoire(o)
    local e = ents.Create("ark_doton_machoire")
    if not IsValid(e) then return nil end
    e:SetPos(o.centre)
    e:SetOwner(o.lanceur)
    e:SetNWVector("ArkCentre", o.centre)
    e:SetNWFloat("ArkYaw", o.yaw)
    e:SetNWFloat("ArkT0", CurTime())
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
    timer.Simple(10, function() if IsValid(self) then self:Remove() end end)
end

