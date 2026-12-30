-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/carry/cl_carry.lua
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

if not CLIENT then return end

hook.Add("PrePlayerDraw", "Ark_Carry_HideCarried", function(pPlayer)
    if pPlayer:IsCarried() then
        -- LA TETE SE CACHE ICI, PAS DANS UN PostPlayerDraw. Le return true
        -- ci-dessous coupe le rendu du joueur, donc aussi tout PostPlayerDraw :
        -- un masqueur pose la-bas ne tournerait jamais. La chevelure suit la
        -- tete toute seule, par son RenderOverride.
        if IsValid(pPlayer.ARKHead) then pPlayer.ARKHead:SetNoDraw(true) end
        return true
    end
end)

local function Ark_Carry_StartCleanup()
    if timer.Exists("Ark_Carry_CleanupFakePlayer") then return end
    timer.Create("Ark_Carry_CleanupFakePlayer", 0.5, 0, function()
        local bAnyActive = false
        for _, pPlayer in ipairs(player.GetAll()) do
            if pPlayer.CarriedFakePlayer then
                if not pPlayer:IsCarrying() then
                    ARK_RemoveFakePlayer(pPlayer.CarriedFakePlayer)
                    pPlayer.CarriedFakePlayer = nil
                else
                    bAnyActive = true
                end
            end
        end
        if not bAnyActive then
            timer.Remove("Ark_Carry_CleanupFakePlayer")
        end
    end)
end

local _vuPorte = setmetatable({}, { __mode = "k" })
hook.Add("PostPlayerDraw", "Ark_Carry_Render", function(pPlayer, flags)
    local pCarriedPlayer = pPlayer:GetNWEntity("pCarriedPlayer")

    if not IsValid(pCarriedPlayer) then
        if pPlayer.CarriedFakePlayer then
            ARK_RemoveFakePlayer(pPlayer.CarriedFakePlayer)
            pPlayer.CarriedFakePlayer = nil
        end
        return
    end

    if not ARK_CreateFakePlayer then return end

    local fp = pPlayer.CarriedFakePlayer
    if not ARK_IsFakePlayerValid(fp) or fp.modelName ~= pCarriedPlayer:GetModel() then
        if fp then ARK_RemoveFakePlayer(fp) end
        fp = ARK_CreateFakePlayer(pCarriedPlayer)
        pPlayer.CarriedFakePlayer = fp
        Ark_Carry_StartCleanup()

        if fp then
            -- essaie plusieurs noms : selon la base d'anim mergee sur le model porte
            -- (raw vs arkaia_, + variantes cooppiggyback de la base m_anm)
            local seq = -1
            for _, name in ipairs({
                "piggyback_2", "arkaia_piggyback_2",
                "piggyback_1", "arkaia_piggyback_1",
                "arkaia_kb_mha3_cp021_cooppiggyback", "kb_mha3_cp021_cooppiggyback",
            }) do
                seq = fp.body:LookupSequence(name)
                if seq and seq >= 0 then break end
            end
            if seq and seq >= 0 then
                fp.body:SetSequence(seq)
            end
        end
    end

    if not fp then return end

    -- Un dessin par vue (16/12/2026, fps) : le moteur rappelle ce hook 3 a 6 fois par joueur et par image, chaque fois
    -- un corps, une tete et une coiffure redessines au meme endroit.
    if ARK_PasseRefraction then return end
    if ARK_UneFoisParVue and ARK_UneFoisParVue(_vuPorte, pPlayer, flags) then return end

    -- index du bone Spine2 cache par (joueur, model) : plus de
    -- LookupBone(string) par porteur par frame
    local mdl = pPlayer:GetModel()
    if pPlayer._ArkCarryBoneModel ~= mdl then
        pPlayer._ArkCarryBoneModel = mdl
        pPlayer._ArkCarryBone = pPlayer:LookupBone("ValveBiped.Bip01_Spine2") or false
    end
    local iBone = pPlayer._ArkCarryBone
    if iBone == false then return end

    local vecBone = pPlayer:GetBonePosition(iBone)
    if not vecBone then return end
    vecBone.z = vecBone.z - 45

    local angPlayer = pPlayer:EyeAngles()
    angPlayer.x = 0

    fp.body:SetPos(vecBone + angPlayer:Forward() * -18)
    fp.body:SetAngles(angPlayer)
    fp.body:SetupBones()
    if ARK_AvancerAnim then ARK_AvancerAnim(fp.body) else fp.body:FrameAdvance(FrameTime()) end
    fp.body:DrawModel()

    if IsValid(fp.head) then
        fp.head:SetupBones()
        if fp.head.ARK_Flexes then
            -- table index->poids construite UNE fois (zero GetFlexName/frame)
            local idx = fp.head.ARK_FlexIdx
            if not idx or idx.src ~= fp.head.ARK_Flexes then
                idx = { src = fp.head.ARK_Flexes, n = fp.head:GetFlexNum() - 1 }
                for i = 0, idx.n do
                    idx[i] = fp.head.ARK_Flexes[fp.head:GetFlexName(i)] or 0
                end
                fp.head.ARK_FlexIdx = idx
            end
            for i = 0, idx.n do
                fp.head:SetFlexWeight(i, idx[i])
            end
        end
        fp.head:DrawModel()
        if ARK_DessinerCheveux then ARK_DessinerCheveux(fp.head) end
        if ARK_DessinerVisageCouvert then ARK_DessinerVisageCouvert(fp) end
    end
end)

hook.Add("CalcView", "Ark_Carry_CalcView", function(ply, pos, angles, fov)
    if not ply:IsCarried() then return end

    local pCarrier = ply:GetNWEntity("pCarrier")
    if not IsValid(pCarrier) then return end

    local vecOrigin = pCarrier:GetPos() + Vector(0, 0, 70)
    local angView = ply:EyeAngles()

    local vecBack = vecOrigin - angView:Forward() * 120 + angView:Up() * 20

    local tr = util.TraceLine({
        start = vecOrigin,
        endpos = vecBack,
        filter = { ply, pCarrier },
        mask = MASK_SOLID_BRUSHONLY,
    })

    local view = {}
    view.origin = tr.HitPos + tr.HitNormal * 5
    view.angles = angView
    view.fov = ARK_CamFov(fov)
    view.drawviewer = true

    return view
end)

local matBlur = Material("pp/blurscreen")

local function DrawBlurPanel(pnl, w, h, intensity)
    local x, y = pnl:LocalToScreen(0, 0)
    surface.SetMaterial(matBlur)
    surface.SetDrawColor(255, 255, 255, 255)
    for i = 0.2, 1, 0.2 do
        matBlur:SetFloat("$blur", i * (intensity or 6))
        matBlur:Recompute()
        render.UpdateScreenEffectTexture()
        surface.DrawTexturedRect(-x, -y, ScrW(), ScrH())
    end
end

local function CreateCarryPopup(pRequester)

    if IsValid(ArkCarryPopup) then ArkCarryPopup:Remove() end

    local sName = "Quelqu'un"
    if IsValid(pRequester) then
        sName = KL_DisplayName(LocalPlayer(), pRequester, true)
    end

    local scrW, scrH = ScrW(), ScrH()
    local pW, pH = 360, 140
    local startTime = SysTime()
    local duration = 15
    local fadeIn = 0.3

    local panel = vgui.Create("DPanel")
    panel:SetSize(pW, pH)
    panel:SetPos(scrW / 2 - pW / 2, scrH * 0.3 - pH / 2)
    -- Plus de MakePopup : la fenetre prenait la souris en pleine partie et il
    -- fallait viser un bouton. On repond au clavier : E accepte, R refuse.
    panel:SetMouseInputEnabled(false)

    ArkCarryPopup = panel

    local colBg      = Color(15, 15, 25, 200)
    local colBorder   = Color(80, 140, 255, 120)
    local colTitle    = Color(255, 255, 255, 255)
    local colSubtitle = Color(180, 200, 255, 200)
    local colBar      = Color(80, 140, 255, 180)
    local colBtnAccept = Color(40, 160, 80, 200)
    local colBtnRefuse = Color(160, 40, 40, 200)
    local colBtnText   = Color(255, 255, 255, 255)
    local colBarBg    = Color(40, 40, 60, 150)

    panel.Paint = function(self, w, h)
        local alpha = math.Clamp((SysTime() - startTime) / fadeIn, 0, 1)
        if alpha < 1 then
            self:SetAlpha(alpha * 255)
        end

        DrawBlurPanel(self, w, h, 6)

        draw.RoundedBox(10, 0, 0, w, h, colBg)

        surface.SetDrawColor(colBorder)
        surface.DrawOutlinedRect(0, 0, w, h, 1)

        draw.SimpleText(sName, "DermaLarge", w / 2, 30, colTitle, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        draw.SimpleText("veut monter sur ton dos", "DermaDefault", w / 2, 55, colSubtitle, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        draw.RoundedBox(8, 30, 72, 140, 28, colBtnAccept)
        draw.SimpleText("E  Accepter", "DermaDefaultBold", 100, 86, colBtnText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.RoundedBox(8, w - 170, 72, 140, 28, colBtnRefuse)
        draw.SimpleText("R  Refuser", "DermaDefaultBold", w - 100, 86, colBtnText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        local elapsed = SysTime() - startTime
        local frac = math.Clamp(1 - elapsed / duration, 0, 1)
        local barY = h - 18
        local barMargin = 20
        local barW = w - barMargin * 2

        draw.RoundedBox(4, barMargin, barY, barW, 6, colBarBg)
        if frac > 0 then
            draw.RoundedBox(4, barMargin, barY, barW * frac, 6, colBar)
        end
    end

    timer.Simple(duration, function()
        if IsValid(panel) then
            panel:Remove()
        end
    end)
end

net.Receive("Ark_Carry_AskToBeCarried", function()
    local pRequester = net.ReadEntity()
    CreateCarryPopup(pRequester)
end)

local flLastCarryRequest = 0

-- ALT + E en regardant quelqu'un : demander a monter sur son dos.
-- Quand une demande s'affiche : E l'accepte, R la refuse (30/10/2026).
local function Repondre(bAccepte)
    ArkCarryPopup:Remove()
    net.Start("Ark_Carry_AskToBeCarried")
        net.WriteBool(bAccepte)
    net.SendToServer()
end

hook.Add("PlayerButtonDown", "Ark_Carry_AltE_Request", function(ply, button)
    if button ~= KEY_E and button ~= KEY_R then return end
    if not IsValid(ply) or not ply:Alive() then return end
    if ply:IsCarrying() or ply:IsCarried() then return end

    if IsValid(ArkCarryPopup) then
        Repondre(button == KEY_E)
        return
    end

    if button ~= KEY_E then return end
    if not input.IsKeyDown(KEY_LALT) and not input.IsKeyDown(KEY_RALT) then return end

    -- Debounce local (= cooldown serveur) : Alt+E n'envoie qu'UNE demande par
    -- fenetre, plus de spam de "Attendez Xs avant de refaire une demande".
    if CurTime() - flLastCarryRequest < 5 then return end
    flLastCarryRequest = CurTime()

    net.Start("Ark_Carry_RequestCarry")
    net.SendToServer()
end)

print("[Arkaia] Carry client module loaded")

