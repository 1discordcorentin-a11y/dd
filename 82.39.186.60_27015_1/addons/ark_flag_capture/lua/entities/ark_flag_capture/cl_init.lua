-- oink.industries
-- lua source: addons/ark_flag_capture/lua/entities/ark_flag_capture/cl_init.lua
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

include("shared.lua")

surface.CreateFont("ArkFlag_Titanic", { font = "Poppins SemiBold", size = 160, weight = 800, antialias = true })
surface.CreateFont("ArkFlag_Large", { font = "Poppins SemiBold", size = 110, weight = 700, antialias = true })
surface.CreateFont("ArkFlag_Medium", { font = "Poppins SemiBold", size = 80, weight = 600, antialias = true })
surface.CreateFont("ArkFlag_Small", { font = "Poppins SemiBold", size = 55, weight = 500, antialias = true })

local color_white = Color(255, 255, 255)
local color_black_glass = Color(15, 15, 15, 245)
local color_progress_bg = Color(20, 20, 20, 200)
local color_contested = Color(231, 76, 60)
local color_protected = Color(255, 210, 60)

local faction_colors = {
    ["Neutral"] = Color(189, 195, 199),
    ["Konoha"] = Color(231, 76, 60),
    ["Kiri"] = Color(52, 152, 219),
    ["Suna"] = Color(241, 196, 15)
}

local faction_names = {
    ["Neutral"] = "ZONE CONTESTABLE",
    ["Konoha"] = "KONOHA",
    ["Kiri"] = "KIRI",
    ["Suna"] = "SUNA"
}

-- constantes hoistees (zero alloc par frame)
local color_outline_title  = Color(0, 0, 0, 255)
local color_outline_status = Color(0, 0, 0, 200)
local color_outline_pct    = Color(0, 0, 0, 220)
local color_outline_sub    = Color(0, 0, 0, 150)
local color_bar_shine      = Color(255, 255, 255, 40)

-- couleurs pulse mutees en place (uniquement en contestation)
local col_alert         = Color(255, 50, 50, 150)
local col_contested_txt = Color(255, 50, 50)

-- Angle scratch du 3D2D (seul le yaw change)
local draw_ang = Angle(0, 0, 90)

-- Opération en cours (sv_flag_operations) : celle que suit le joueur, essai
-- compris (le vrai drapeau n'est jamais touché par un essai), sinon celle que
-- le drapeau diffuse à tout le monde.
local OP_PREPARATION, OP_CAPTURE, OP_CONTESTE = 1, 2, 3
local function OpSuivie(self)
    local F = ARK_FLAGOPS
    return F and F.EtatPour and F.EtatPour(self:GetFlagName()) or nil
end

ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:Initialize()
    self.AutomaticFrameAdvance = true
    self.SmoothProgress = 0
    self.SmoothBarProgress = 0
end

function ENT:Think()
    self:FrameAdvance()

    local targetProgress = self:GetCaptureProgress() or 0
    local op = OpSuivie(self)
    if op and op.phase == OP_CAPTURE then targetProgress = op.progress end
    self.SmoothProgress = Lerp(FrameTime() * 5, self.SmoothProgress or 0, targetProgress)
    self.SmoothBarProgress = Lerp(FrameTime() * 8, self.SmoothBarProgress or 0, targetProgress)

    local currentSeq = self:GetSequence()
    local targetSeqName = "idle_down"
    if self.SmoothProgress >= 99.9 then targetSeqName = "idle_up"
    elseif self.SmoothProgress > 0.1 then targetSeqName = "montee_drapeau" end

    local targetSeq = self:LookupSequence(targetSeqName)
    if currentSeq ~= targetSeq then self:SetSequence(targetSeq) end

    if targetSeqName == "montee_drapeau" then
        self:SetCycle(self.SmoothProgress / 100)
        self:SetPlaybackRate(0)
    else
        self:SetPlaybackRate(1)
        if self:GetCycle() >= 0.99 then self:SetCycle(0) end
    end
end

function ENT:Draw()
    self:DrawModel()
end

function ENT:DrawTranslucent()
    if self:GetPos():DistToSqr(LocalPlayer():GetPos()) > 6250000 then return end

    local name = self:GetFlagName()
    local owner = self:GetOwnerFaction()
    local capturing = self:GetCapturingFaction()
    local progress = self:GetCaptureProgress()
    local contested = self:GetIsContested()

    local op = OpSuivie(self)
    local opPhase, opFin, attaquant
    if op then
        opPhase, opFin, attaquant = op.phase, op.fin, op.att
        progress = op.phase == OP_CAPTURE and op.progress or 0
        contested = op.phase == OP_CAPTURE and op.etat == OP_CONTESTE
    else
        opPhase, opFin, attaquant = self:GetOpPhase(), self:GetOpFin(), capturing
        if opPhase == OP_PREPARATION then progress = 0 end
    end
    local enOp = opPhase == OP_PREPARATION or opPhase == OP_CAPTURE

    -- mutation du retour de GetPos() (copie fraiche) : pas de Vector supplementaire
    local pos = self:GetPos()
    pos.z = pos.z + 480

    local ang = LocalPlayer():EyeAngles()
    ang:RotateAroundAxis(ang:Forward(), 90)
    ang:RotateAroundAxis(ang:Right(), 90)
    draw_ang.y = ang.y

    -- pulse calcule uniquement en contestation
    local pulse
    if contested then
        pulse = (math.sin(CurTime() * 5) + 1) * 0.5
        col_alert.a = 150 + (pulse * 105)
    end

    -- nom en majuscules cache (keye par nom)
    if self._upperNameSrc ~= name then
        self._upperNameSrc = name
        self._upperName = string.upper(name)
    end

    cam.IgnoreZ(true)
    cam.Start3D2D(pos, draw_ang, 0.18)

        draw.SimpleTextOutlined(self._upperName, "ArkFlag_Titanic", 0, -250, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 8, color_outline_title)

        local borderColor = contested and col_alert or (faction_colors[enOp and attaquant or owner] or color_white)
        draw.RoundedBox(35, -455, -135, 910, 320, borderColor)

        draw.RoundedBox(30, -450, -130, 900, 310, color_black_glass)

        local statusText = faction_names[owner] or owner
        local statusColor = faction_colors[owner] or color_white
        local subStatusText = ""
        local subStatusColor = color_white

        if enOp then
            -- l'attaquant, ou la zone contestée, et le compte à rebours
            if contested then
                statusText = "ZONE CONTESTÉE"
                col_contested_txt.g = 50 + (pulse * 100)
                col_contested_txt.b = 50 + (pulse * 100)
                statusColor = col_contested_txt
            else
                statusText = faction_names[attaquant] or attaquant
                statusColor = faction_colors[attaquant] or color_white
            end
            local reste = math.max(0, (opFin or 0) - CurTime())
            local cle = opPhase * 100000 + math.floor(reste)
            if self._opSrc ~= cle then
                self._opSrc = cle
                self._opText = (opPhase == OP_PREPARATION and "CAPTURE DANS %02d:%02d" or "CAPTURE EN COURS — %02d:%02d")
                    :format(math.floor(reste / 60), math.floor(reste % 60))
            end
            subStatusText = self._opText
            subStatusColor = color_protected
        elseif contested then
            statusText = "ZONE CONTESTÉE"
            col_contested_txt.g = 50 + (pulse * 100)
            col_contested_txt.b = 50 + (pulse * 100)
            statusColor = col_contested_txt
        elseif capturing ~= "Neutral" and capturing ~= owner then
            statusText = faction_names[capturing] or capturing
            statusColor = faction_colors[capturing] or color_white
            subStatusText = "REPRISE EN COURS"
        elseif capturing ~= "Neutral" and capturing == owner and progress < 100 then
            statusText = faction_names[owner] or owner
            subStatusText = "DÉFENSE ACTIVE"
        end

        local protectedUntil = self:GetProtectedUntil() or 0
        if not enOp and protectedUntil > CurTime() then
            local remain = protectedUntil - CurTime()
            -- texte protege cache, keye par la seconde entiere
            local secKey = math.floor(remain)
            if self._protSrc ~= secKey then
                self._protSrc = secKey
                self._protText = ("🔒 PROTÉGÉ — %02d:%02d"):format(math.floor(remain / 60), math.floor(remain % 60))
            end
            subStatusText = self._protText
            subStatusColor = color_protected
        end

        -- captures figées par le staff (flag_gel) : prime sur le reste
        if GetGlobalBool("ARK_FlagGel", false) then
            subStatusText = "CAPTURES SUSPENDUES"
            subStatusColor = color_protected
        end

        draw.SimpleTextOutlined(statusText, "ArkFlag_Large", 0, -65, statusColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 3, color_outline_status)

        draw.RoundedBox(20, -420, 0, 840, 90, color_progress_bg)

        -- en préparation la jauge reste vide : la capture n'a pas commencé
        local barre = opPhase == OP_PREPARATION and 0 or self.SmoothBarProgress
        if barre > 0 then
            local barWidth = (barre / 100) * 840
            render.SetScissorRect(-420, 0, -420 + barWidth, 90, true)
            draw.RoundedBox(20, -420, 0, 840, 90, statusColor)
            draw.RoundedBox(20, -420, 0, 840, 40, color_bar_shine)
            render.SetScissorRect(0, 0, 0, 0, false)
        end

        -- texte pourcentage cache, keye par la valeur arrondie
        local pct = math.Round(progress)
        if self._pctSrc ~= pct then
            self._pctSrc = pct
            self._pctText = pct .. "%"
        end
        draw.SimpleTextOutlined(opPhase == OP_PREPARATION and "PRÉPARATION" or self._pctText, "ArkFlag_Medium", 0, 45,
            color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 3, color_outline_pct)

        if subStatusText ~= "" then
            draw.SimpleTextOutlined(subStatusText, "ArkFlag_Small", 0, 135, subStatusColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_outline_sub)
        end
    cam.End3D2D()
    cam.IgnoreZ(false)
end

