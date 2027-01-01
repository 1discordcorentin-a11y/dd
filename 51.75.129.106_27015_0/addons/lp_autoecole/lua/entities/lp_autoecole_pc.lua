-- oink.industries
-- lua source: addons/lp_autoecole/lua/entities/lp_autoecole_pc.lua
--[[-------------------------------------------------------------------------
    lp_autoecole_pc : poste du code de la route = bureau + écran + clavier + chaise (27/10).
    Posé par lp_autoecole_poser pc (sv_base.lua), le bureau face au staff. Modèles : Config.PC (27/10 : bureau, ordinateur et
    chaise choisis par l'utilisateur, contenu Counter-Strike / carte : doit être présent chez les joueurs). E sur le bureau ou l'écran → le joueur s'assoit sur la chaise et la fenêtre du code s'ouvre ;
    « Se lever » (ou E) → il se lève. La chaise ne sert qu'au poste (on ne peut pas s'y asseoir autrement).
    Les éléments sont placés d'après la taille réelle du bureau (boîte de collision) : réglages fins dans Config.PC.
---------------------------------------------------------------------------]]
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Auto-école (poste du code)"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE

local function cfg() return LPAutoEcole and LPAutoEcole.Config.PC end

function ENT:Initialize()
    if CLIENT then return end
    local c = cfg()
    self:SetModel(c and c.Bureau or "models/props_interiors/Furniture_Desk01a.mdl")
    -- le point posé est le SOL : on remonte le bureau de la hauteur sous son origine (sinon il s'enfonce, retour du 27/10)
    self:SetPos(self:GetPos() + Vector(0, 0, -self:OBBMins().z))
    -- on s'assoit sur le GRAND côté du bureau (27/10) : si le grand côté est le long de X, l'avant du poste est l'axe Y du
    -- modèle ; le bureau est tourné pour que cet avant (où va la chaise) soit du côté du staff qui l'a posé.
    local mn, mx = self:OBBMins(), self:OBBMaxs()
    self.LPAxeY = (mx.x - mn.x) > (mx.y - mn.y)
    local av = (c and c.Avant) or 1
    local yaw = self:GetAngles().y + (self.LPAxeY and -90 * av or 0) + ((c and c.BureauLacet) or 0)
    self:SetAngles(Angle(0, yaw, 0))
    self:PhysicsInit(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_NONE)
    self:SetUseType(SIMPLE_USE)
    local ph = self:GetPhysicsObject()
    if IsValid(ph) then ph:EnableMotion(false) end
    timer.Simple(0, function() if IsValid(self) then self:CreerElements() end end)
end

if SERVER then
    local function objet(poste, modele, pos, ang)
        if not modele or modele == "" then return end
        local e = ents.Create("prop_physics")
        if not IsValid(e) then return end
        e:SetModel(modele)
        e:SetPos(pos + Vector(0, 0, -e:OBBMins().z))       -- posé sur sa base (origine du modèle souvent au centre)
        e:SetAngles(ang)
        e:Spawn()
        local ph = e:GetPhysicsObject()
        if IsValid(ph) then ph:EnableMotion(false) end
        e.LPAEPoste = poste
        e.PhysgunDisabled = true
        e.LPAEElement = true
        return e
    end

    -- chaise : le modèle choisi est un simple décor ; le siège est un siège GMod INVISIBLE (« Seat_Airboat », fait pour
    -- asseoir un joueur à la hauteur de son origine) placé à Config.PC.SiegeHauteur au-dessus du sol (27/10 : avec le modèle
    -- de chaise comme siège, le joueur était assis au niveau du sol, sous le plancher en 1re et 3e personne).
    local function chaise(poste, modele, pos, ang)
        local c = cfg() or {}
        local deco = objet(poste, modele, pos, ang)
        local def = list.Get("Vehicles")["Seat_Airboat"]
        local e = ents.Create("prop_vehicle_prisoner_pod")
        if not IsValid(e) then return nil, deco end
        e:SetModel(def and def.Model or "models/nova/airboat_seat.mdl")
        e:SetKeyValue("vehiclescript", "scripts/vehicles/prisoner_pod.txt")
        e:SetKeyValue("limitview", "0")
        if def and def.KeyValues then for k, v in pairs(def.KeyValues) do e:SetKeyValue(k, v) end end
        e:SetPos(pos + Vector(0, 0, c.SiegeHauteur or 16))
        e:SetAngles(Angle(ang.p, ang.y + (c.SiegeLacet or 0), ang.r))
        e:Spawn()
        e:Activate()
        if def and def.Members then table.Merge(e, def.Members) end
        if not e.HandleAnimation then
            e.HandleAnimation = function(_, ply) return ply:SelectWeightedSequence(ACT_HL2MP_SIT) end
        end
        e:SetNoDraw(true)
        e:SetCollisionGroup(COLLISION_GROUP_WORLD)
        e:DrawShadow(false)
        local ph = e:GetPhysicsObject()
        if IsValid(ph) then ph:EnableMotion(false) end
        e.LPAEPoste = poste
        e.PhysgunDisabled = true
        e.LPAEElement = true
        return e, deco
    end

    function ENT:CreerElements()
        local c = cfg() or {}
        local mn, mx = self:OBBMins(), self:OBBMaxs()
        local haut = mx.z
        local av = c.Avant or 1                                  -- côté du bureau où l'on s'assoit (sens de l'axe avant)
        -- repère du poste : F = vers la chaise (axe court du bureau), L = le long du bureau
        local axeF, axeL = self.LPAxeY and "y" or "x", self.LPAxeY and "x" or "y"
        local F = self.LPAxeY and Vector(0, av, 0) or Vector(av, 0, 0)
        local L = self.LPAxeY and Vector(1, 0, 0) or Vector(0, 1, 0)
        local profondeur = mx[axeF] - mn[axeF]
        local cF, cL = (mx[axeF] + mn[axeF]) / 2, (mx[axeL] + mn[axeL]) / 2
        local bordAvant = av > 0 and mx[axeF] or mn[axeF]
        local function local3(f, l, z) return F * f + L * l + Vector(0, 0, z) end   -- f : coordonnée le long de F (signe compris)
        local function monde(v) return self:LocalToWorld(v) end
        local yawF = self:LocalToWorldAngles(F:Angle()).y      -- direction bureau → chaise dans le monde
        local function regard(delta) return Angle(0, yawF + delta, 0) end
        local zero = Vector(0, 0, 0)
        local ecran = objet(self, c.Ecran or "models/props_lab/monitor01a.mdl",
            monde(local3(cF * av - profondeur * 0.15, cL, haut) + (c.EcranDecalage or zero)), regard(c.EcranLacet or 0))
        local clavier = objet(self, c.Clavier,
            monde(local3(bordAvant * av - 8, cL, haut + 0.5) + (c.ClavierDecalage or zero)), regard(c.ClavierLacet or 0))
        local siege, deco = chaise(self, c.Chaise or "models/nova/chair_office02.mdl",
            monde(local3(bordAvant * av + (c.ChaiseRecul or 20), cL, mn.z) + (c.ChaiseDecalage or zero)), regard(180 + (c.ChaiseLacet or 0)))
        self.LPElements = {}
        for _, e in pairs({ ecran or false, clavier or false, siege or false, deco or false }) do   -- (pas de trou : clavier peut être absent)
            if e and IsValid(e) then self.LPElements[#self.LPElements + 1] = e end
        end
        self.LPChaise = siege
    end

    function ENT:OnRemove()
        for _, e in ipairs(self.LPElements or {}) do if IsValid(e) then e:Remove() end end
    end

    function ENT:Use(ply)
        if IsValid(ply) and ply:IsPlayer() and LPAutoEcole and LPAutoEcole.Ouvrir then LPAutoEcole.Ouvrir(ply, self) end
    end
    function ENT:UpdateTransmitState() return TRANSMIT_PVS end
else
    local fond, texte, or_ = Color(11, 20, 40, 220), Color(243, 239, 227), Color(198, 163, 94)
    function ENT:Draw()
        self:DrawModel()
        local ep = EyePos()
        local d2 = ep:DistToSqr(self:GetPos())
        if d2 > 300 ^ 2 or (LocalPlayer():InVehicle()) then return end
        local a = math.Clamp(1 - (math.sqrt(d2) - 200) / 100, 0, 1)
        local pos = self:GetPos() + Vector(0, 0, self:OBBMaxs().z + 34)
        local ang = Angle(0, (ep - pos):Angle().y + 90, 90)
        cam.Start3D2D(pos, ang, 0.08)
            draw.RoundedBox(10, -150, -10, 300, 70, ColorAlpha(fond, 220 * a))
            draw.SimpleText("AUTO-ÉCOLE", "DermaDefaultBold", 0, 6, ColorAlpha(or_, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            draw.SimpleText("Code et permis · E", "DermaLarge", 0, 22, ColorAlpha(texte, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        cam.End3D2D()
    end
end

