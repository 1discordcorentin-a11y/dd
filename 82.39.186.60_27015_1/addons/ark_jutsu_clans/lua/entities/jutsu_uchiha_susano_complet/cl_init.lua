-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/jutsu_uchiha_susano_complet/cl_init.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

--
-- VFX du Susano Complet unifié, 100 % client-side (aucun broadcast /
-- aucune NW var ajoutée) : couleur choisie via le flag Mangekyou du
-- porteur. L'entité est déjà réseauée -> tout le monde en PVS joue le VFX.
--
-- Le modèle apparaît directement (avec sa propre anim susanoospawn), plus
-- de révélation par clip plane. Cinématique caméra orbitale à l'invocation.

include('shared.lua')

local LINGER    = 2.0   -- persistance de l'aura corps après disparition
local CINE_DUR  = 3.0   -- durée de la cinématique d'invocation
local SOBEL_DUR = 2.0   -- durée de l'effet sobel d'apparition

-- Copie de l'écran (capturé AVANT le sobel) : sert à restaurer le haut de
-- l'écran pour que le sobel ne couvre que la partie sous le front qui monte.
local matSobelCopy = CreateMaterial("ark_susano_sobel_copy", "UnlitGeneric", {
    ["$basetexture"] = "_rt_FullFrameFB",
    ["$translucent"] = "1",
})

-- Noms d'attachements "mains" candidats (varient selon les modèles).
local HAND_ATTACHMENTS = {
    "hand_R", "hand_L", "hand_r", "hand_l",
    "righthand", "lefthand",
    "anim_attachment_RH", "anim_attachment_LH",
}

function ENT:Initialize()
    self:SetAutomaticFrameAdvance(true)

    self.SpawnT  = CurTime()
    self.FX      = { hands = {} }
    self.HandsUp = false

    local owner = self:GetOwner()
    self.MSFX = self:GetMSFX()

    if IsValid(owner) and self.MSFX then
        -- Impact sol one-shot + aura sol + aura corps (suivent le joueur).
        ParticleEffect("arkaia_impact_sol_add_lim", owner:GetPos(), Angle(0, 0, 0))
        self.FX.ground = CreateParticleSystem(owner, self.MSFX.ground, PATTACH_ABSORIGIN_FOLLOW)
        self.FX.body   = CreateParticleSystem(owner, self.MSFX.body,   PATTACH_ABSORIGIN_FOLLOW)
    end

    self:StartCinematic()
    self:StartSobel()
end

-- Sobel d'apparition (vu par tous les joueurs proches, voir StartSobel) : DrawSobel est un post-process
-- PLEIN écran, il n'a pas de notion de "bas vers le haut". Astuce : on
-- capture l'écran AVANT le sobel, on applique le sobel partout, puis on
-- RESTAURE la partie au-dessus d'un front qui monte -> le sobel ne reste
-- visible que sous le front. Puis on estompe (seuil qui monte) et on retire.
function ENT:StartSobel()
    -- Visible par TOUS les joueurs qui voient le susano (pas seulement le
    -- caster) : l'entité n'existe que dans le PVS, donc seuls les clients
    -- proches jouent l'effet.
    local owner = self:GetOwner()
    if not IsValid(owner) then return end

    local startT   = self.SpawnT
    local hookName = "ARK_SusanoSobel_" .. self:EntIndex()
    self.SobelHook = hookName

    hook.Add("RenderScreenspaceEffects", hookName, function()
        if not IsValid(owner) then
            hook.Remove("RenderScreenspaceEffects", hookName)
            return
        end
        local t = (CurTime() - startT) / SOBEL_DUR
        if t >= 1 then
            hook.Remove("RenderScreenspaceEffects", hookName)
            return
        end

        -- Capture l'écran AVANT le sobel.
        render.UpdateScreenEffectTexture()

        -- Montée (0 -> 0.65), puis estompe (0.65 -> 1) via le seuil.
        local rise = math.Clamp(t / 0.65, 0, 1)
        local fade = math.Clamp((t - 0.65) / 0.35, 0, 1)
        DrawSobel(Lerp(fade, 0.05, 1.0))

        -- Front qui monte du bas (rise=0) vers le haut (rise=1), lissé.
        local sm     = rise * rise * (3 - 2 * rise)
        local frontY = ScrH() * (1 - sm)
        if frontY > 1 then
            render.SetScissorRect(0, 0, ScrW(), frontY, true)
                render.SetMaterial(matSobelCopy)
                render.DrawScreenQuad()
            render.SetScissorRect(0, 0, 0, 0, false)
        end
    end)
end

function ENT:StartHandFX()
    if self.HandsUp or not self.MSFX then return end
    self.HandsUp = true
    for i = 1, #HAND_ATTACHMENTS do
        local a = self:LookupAttachment(HAND_ATTACHMENTS[i])
        if a and a > 0 then
            local p = CreateParticleSystem(self, self.MSFX.hand, PATTACH_POINT_FOLLOW, a)
            if p then self.FX.hands[#self.FX.hands + 1] = p end
        end
    end
end

-- Position/angle EXACTS de la caméra TPS "susano_complet" (miroir du bloc
-- de cl_ark_camera) — sert de cible pour raccorder l'orbite sans saut.
local function SusanoTPSView(owner)
    local eyePos = owner:EyePos()
    local eyeAng = owner:EyeAngles()
    -- DOIT rester identique au bloc "susano_complet" de cl_ark_camera.lua,
    -- sinon le raccord orbite -> TPS saute.
    return eyePos - eyeAng:Forward() * 900 + Vector(0, 0, 340), eyeAng
end

-- Cinématique d'invocation (caster uniquement) : la caméra part DEVANT le
-- joueur puis orbite 180° jusqu'à l'arrière, et se fond EXACTEMENT sur la
-- TPS dans les 30 derniers % -> handoff sans saut.
function ENT:StartCinematic()
    local owner = self:GetOwner()
    if owner ~= LocalPlayer() then return end

    local startT   = self.SpawnT
    local hookName = "ARK_SusanoCine_" .. self:EntIndex()
    self.CineHook  = hookName

    hook.Add("CalcView", hookName, function(_, _, _, fov)
        if not IsValid(owner) then hook.Remove("CalcView", hookName) return end
        local t = (CurTime() - startT) / CINE_DUR
        if t >= 1 then hook.Remove("CalcView", hookName) return end

        local p = t * t * (3 - 2 * t) -- smoothstep

        local base   = owner:GetPos()
        local Y      = owner:EyeAngles().y
        local camYaw = Y + 180 * p               -- devant (p=0) -> arrière (p=1)
        -- Part très reculée/haute, puis se cale sur la TPS (900/404) à l'arrivée.
        local radius = Lerp(p, 1150, 900)
        local height = Lerp(p, 620, 404)

        local dir      = Angle(0, camYaw, 0):Forward()
        local orbitPos = base + Vector(0, 0, height) + dir * radius
        local orbitAng = (base + Vector(0, 0, 170) - orbitPos):Angle()

        -- Fond sur la TPS exacte dans les 30 derniers %.
        local tpsPos, tpsAng = SusanoTPSView(owner)
        local b      = math.Clamp((p - 0.7) / 0.3, 0, 1)
        local camPos = LerpVector(b, orbitPos, tpsPos)
        local camAng = LerpAngle(b, orbitAng, tpsAng)

        -- Anti-clip mur.
        local tr = util.TraceHull({
            start  = base + Vector(0, 0, 60), endpos = camPos,
            mins   = Vector(-8, -8, -8), maxs = Vector(8, 8, 8),
            filter = owner, mask = MASK_SOLID
        })
        if tr.Hit then camPos = tr.HitPos + tr.HitNormal * 8 end

        return {
            origin     = camPos,
            angles     = camAng,
            fov        = (ARK_CamFov and ARK_CamFov(fov) or fov),
            drawviewer = true,
        }
    end)
end

-- Transition de sortie : à la fin du susano, fond de la TPS "susano_complet"
-- vers la caméra de base (TPS normale) sur ~0.6s -> pas de snap.
function ENT:StartExitTransition()
    local owner = self:GetOwner()
    if owner ~= LocalPlayer() then return end

    local startT   = CurTime()
    local dur      = 0.6
    local hookName = "ARK_SusanoExit_" .. self:EntIndex()

    hook.Add("CalcView", hookName, function(_, origin, angles, fov)
        if not IsValid(owner) then hook.Remove("CalcView", hookName) return end
        local t = (CurTime() - startT) / dur
        if t >= 1 then hook.Remove("CalcView", hookName) return end
        local b = t * t * (3 - 2 * t)

        local fromPos, fromAng = SusanoTPSView(owner)

        local nrm   = ARK_GetArkCameraTPSView and ARK_GetArkCameraTPSView(owner, owner:EyeAngles(), fov)
        local toPos = nrm and nrm.origin or origin
        local toAng = nrm and nrm.angles or angles
        local toFov = nrm and nrm.fov or fov

        return {
            origin     = LerpVector(b, fromPos, toPos),
            angles     = LerpAngle(b, fromAng, toAng),
            fov        = Lerp(b, (ARK_CamFov and ARK_CamFov(fov) or fov), toFov),   -- 19/12 : part du champ de la cinematique (reglage du joueur)
            drawviewer = true,
        }
    end)
end

function ENT:Think()
    local owner = self:GetOwner()
    if owner == LocalPlayer() and IsValid(owner) then
        self:SetRenderOrigin(owner:GetPos() + Vector(0, 0, self.ModelZOffset or 0))
        self:SetRenderAngles(Angle(0, owner:GetAngles().y, 0))
    end

    -- Attache les particules mains dès que le modèle est prêt.
    if not self.HandsUp then self:StartHandFX() end

    -- Idle en boucle client-side (si l'idle du modèle n'est pas flag loop).
    if self.IdleSeqC == nil then
        local s = self:LookupSequence("susanooidle")
        if s < 0 then s = self:LookupSequence("idle") end
        self.IdleSeqC = s
    end
    if self.IdleSeqC and self.IdleSeqC >= 0
        and self:GetSequence() == self.IdleSeqC and self:GetCycle() >= 0.99 then
        self:SetCycle(0)
    end
end

function ENT:Draw()
    self:DrawModel()
end

function ENT:OnRemove()
    if self.CineHook then hook.Remove("CalcView", self.CineHook) end
    if self.SobelHook then hook.Remove("RenderScreenspaceEffects", self.SobelHook) end
    self:StartExitTransition()

    local fx = self.FX
    if not fx then return end

    if IsValid(fx.ground) then fx.ground:StopEmission() end
    for i = 1, #fx.hands do
        if IsValid(fx.hands[i]) then fx.hands[i]:StopEmission() end
    end

    -- Aura corps : persiste LINGER secondes puis s'éteint (fade propre).
    local body = fx.body
    if body then
        timer.Simple(LINGER, function()
            if body and body:IsValid() then body:StopEmission() end
        end)
    end
end

