-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/context_menu/cl_context.lua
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

local RNDX        = include("rndx.lua")
local RNDX_Draw   = RNDX.Draw
local RNDX_NO_TL  = RNDX.NO_TL
local RNDX_NO_TR  = RNDX.NO_TR
local RNDX_NO_BL  = RNDX.NO_BL
local RNDX_NO_BR  = RNDX.NO_BR

HMZ_CONTEXT = HMZ_CONTEXT or {}

local baseWidth = 1920
local function GetScale() return ScrW() / baseWidth end
local scale = GetScale()
local function RS(v) return math.Round(v * scale) end

local COL_BG       = Color(16, 17, 19)
local COL_HEADER   = Color(22, 23, 26)
local COL_BORDER   = Color(48, 52, 60)
local COL_ROW_HOV  = Color(33, 35, 39)
local COL_TEXT     = Color(223, 226, 231)
local COL_TEXT_DIM = Color(138, 143, 151)
local COL_ACCENT   = Color(96, 110, 124)
local COL_DANGER   = Color(196, 64, 64)
local COL_DANGER_H = Color(58, 30, 32)

local COL_PANEL_TOP = Color(15, 16, 19)
local COL_PANEL_BOT = Color(8, 9, 10)
local COL_REST_TOP  = Color(26, 28, 33)
local COL_REST_BOT  = Color(16, 17, 21)
local COL_HOV_TOP   = Color(56, 66, 84)
local COL_HOV_BOT   = Color(22, 26, 33)
local COL_DGR_TOP   = Color(126, 52, 56)
local COL_DGR_BOT   = Color(40, 22, 26)

local MAT_GRAD = Material("vgui/gradient-u")

local function fillGrad(r, x, y, w, h, top, bottom, flags)
    RNDX_Draw(r, x, y, w, h, top, flags)
    RNDX.DrawMaterial(r, x, y, w, h, bottom, MAT_GRAD, flags)
end

local function RefreshFonts()
    surface.CreateFont("ArkCtx_Name", { font = "Poppins SemiBold", size = RS(16), weight = 600, antialias = true })
    surface.CreateFont("ArkCtx_Sub",  { font = "Poppins",          size = RS(11), weight = 500, antialias = true })
    surface.CreateFont("ArkCtx_Row",  { font = "Poppins",          size = RS(13), weight = 500, antialias = true })
end
RefreshFonts()

hook.Add("OnScreenSizeChanged", "ARK_Context_Rescale", function()
    scale = GetScale()
    RefreshFonts()
end)

local function notify(title, msg, kind)
    if ARK_ShowLocalNotification then
        ARK_ShowLocalNotification(title, msg, kind or "info", 4)
    else
        chat.AddText(Color(96, 160, 224), "[Arkaïa] ", color_white, msg or title)
    end
end

local function hasPerm(perm)
    if not perm then return true end
    local ply = LocalPlayer()
    if not IsValid(ply) then return false end
    if ply.HasPermission then
        return ply:HasPermission(perm)
    end
    return ply:IsAdmin()
end

local function runSam(...)
    RunConsoleCommand("sam", ...)
end

local function openPrompt(opts)
    local W = RS(360)
    local hasReason  = opts.reason ~= false
    local durations  = opts.durations
    local H = RS(70) + (hasReason and RS(54) or 0) + (durations and (RS(40) + RS(8)) or 0) + RS(48)

    local frame = vgui.Create("DFrame")
    frame:SetSize(W, H)
    frame:Center()
    frame:MakePopup()
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:SetDraggable(false)
    HMZ_CONTEXT.Prompt = frame
    frame.OnRemove = function() HMZ_CONTEXT.Prompt = nil end
    frame.Paint = function(_, w, h)
        RNDX_Draw(10, 0, 0, w, h, COL_BG)
        RNDX_Draw(10, 0, 0, w, RS(40), COL_HEADER, RNDX_NO_BL + RNDX_NO_BR)
        draw.SimpleText(opts.title or "Action", "ArkCtx_Name", RS(16), RS(20), COL_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if opts.subtitle then
            draw.SimpleText(opts.subtitle, "ArkCtx_Sub", w - RS(16), RS(20), COL_TEXT_DIM, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end

    local y = RS(52)
    local reasonEntry
    if hasReason then
        reasonEntry = vgui.Create("DTextEntry", frame)
        reasonEntry:SetPos(RS(16), y)
        reasonEntry:SetSize(W - RS(32), RS(40))
        reasonEntry:SetFont("ArkCtx_Row")
        reasonEntry:SetPlaceholderText(opts.required and "Motif (obligatoire)" or "Motif (optionnel)")
        reasonEntry:SetUpdateOnType(true)
        reasonEntry:SetPaintBackground(false)
        reasonEntry:SetTextColor(COL_TEXT)
        reasonEntry.Paint = function(self, w, h)
            RNDX_Draw(8, 0, 0, w, h, COL_HEADER)
            RNDX.DrawOutlined(8, 0, 0, w, h, COL_BORDER, 1)
            self:DrawTextEntryText(COL_TEXT, COL_ACCENT, COL_TEXT)
        end
        y = y + RS(54)
    end

    local selectedMinutes = durations and durations[1].minutes or 0
    if durations then
        local bar = vgui.Create("DPanel", frame)
        bar:SetPos(RS(16), y)
        bar:SetSize(W - RS(32), RS(40))
        bar:SetPaintBackground(false)
        local btnW = (W - RS(32) - RS(6) * (#durations - 1)) / #durations
        for i, d in ipairs(durations) do
            local b = vgui.Create("DButton", bar)
            b:SetText("")
            b:SetPos((btnW + RS(6)) * (i - 1), 0)
            b:SetSize(btnW, RS(40))
            b.Paint = function(self, w, h)
                local on = selectedMinutes == d.minutes
                RNDX_Draw(8, 0, 0, w, h, on and COL_ROW_HOV or COL_HEADER)
                RNDX.DrawOutlined(8, 0, 0, w, h, on and COL_ACCENT or COL_BORDER, 1)
                draw.SimpleText(d.label, "ArkCtx_Row", w / 2, h / 2, on and COL_TEXT or COL_TEXT_DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            b.DoClick = function() selectedMinutes = d.minutes end
        end
        y = y + RS(40) + RS(8)
    end

    local confirm = vgui.Create("DButton", frame)
    confirm:SetText("")
    confirm:SetPos(RS(16), H - RS(40))
    confirm:SetSize((W - RS(32) - RS(8)) / 2, RS(32))
    confirm.Paint = function(self, w, h)
        local c = self:IsHovered() and (opts.danger and COL_DANGER or COL_ACCENT) or COL_HEADER
        RNDX_Draw(8, 0, 0, w, h, c)
        RNDX.DrawOutlined(8, 0, 0, w, h, opts.danger and COL_DANGER or COL_ACCENT, 1)
        draw.SimpleText(opts.confirmText or "Confirmer", "ArkCtx_Row", w / 2, h / 2, COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    confirm.DoClick = function()
        local reason = reasonEntry and reasonEntry:GetValue() or ""
        if opts.required and string.Trim(reason) == "" then
            notify("Motif", "Il faut écrire un motif.", "error")
            return
        end
        opts.onConfirm(reason, selectedMinutes)
        frame:Remove()
    end

    local cancel = vgui.Create("DButton", frame)
    cancel:SetText("")
    cancel:SetPos(RS(16) + (W - RS(32) - RS(8)) / 2 + RS(8), H - RS(40))
    cancel:SetSize((W - RS(32) - RS(8)) / 2, RS(32))
    cancel.Paint = function(self, w, h)
        RNDX_Draw(8, 0, 0, w, h, self:IsHovered() and COL_ROW_HOV or COL_HEADER)
        RNDX.DrawOutlined(8, 0, 0, w, h, COL_BORDER, 1)
        draw.SimpleText("Annuler", "ArkCtx_Row", w / 2, h / 2, COL_TEXT_DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    cancel.DoClick = function() frame:Remove() end
end

local PLAYER_ACTIONS = {
    {
        label = "Se présenter",
        run = function(target)
            if not IsValid(target) or not target:IsPlayer() then return end
            net.Start("ARK_KL_RequestKnow")
                net.WriteEntity(target)
            net.SendToServer()
        end,
    },
    {
        label = "Copier le pseudo",
        run = function(target)
            SetClipboardText(target:Name())
            notify("Presse-papiers", "Pseudo copié.", "success")
        end,
    },
    {
        label = "Copier le SteamID",
        run = function(target, sid)
            SetClipboardText(sid)
            notify("Presse-papiers", "SteamID copié.", "success")
        end,
    },
    {
        label = "Copier le SteamID64",
        run = function(target, sid, sid64)
            SetClipboardText(sid64)
            notify("Presse-papiers", "SteamID64 copié.", "success")
        end,
    },
    {
        label = "Ouvrir le profil Steam",
        run = function(target, sid, sid64)
            gui.OpenURL("https://steamcommunity.com/profiles/" .. sid64)
        end,
    },
}

-- 22/12/2026 (Toshi : « il y a des fonctionnalités à l'intérieur qui ne fonctionnent pas », « ajoute le freeze ») :
--  * kick appelait « sam arkkick » : l'alias n'existe plus (le kick de SAM, chargé après, remplace celui d'Arkaia et ses
--    alias). Kick, ban, avertir et geler passent désormais par les actions du menu staff F11 (ark_menu_staff, net
--    ArkMS_Action) : le serveur y refait permission, immunité, cadence et motif obligatoire ;
--  * le ban en jeu est réservé aux superadmins (BanEnJeuRefuse, ark_sam util.lua) : les autres sont renvoyés au hub ;
--  * les commandes SAM reçoivent le SteamID64 (le « : » d'un STEAM_0 n'a plus à traverser la console).
local function MS() return ARK_MS end
local function msPeut(perm)
    local M = MS()
    if M and M.Peut then return M.Peut(LocalPlayer(), perm) end
    return hasPerm(perm)
end
local function msEnvoyer(id, target, idx, texte)
    local M = MS()
    if not (M and M.Envoyer) then
        notify("Menu staff", "Menu staff indisponible sur ce serveur.", "error")
        return
    end
    M.Envoyer(id, target, idx or 0, texte or "")
end

local STAFF_ACTIONS = {
    {
        label = "Infos du joueur", perm = "ark_info",
        run = function(target, sid, sid64)
            runSam("info", sid64)
        end,
    },
    {
        label = "Unstuck", perm = "ark_unstuck",
        run = function(target, sid, sid64)
            runSam("unstuck", sid64)
        end,
    },
    {
        label = "Geler", perm = "freeze", ms = true,
        labelFn = function(target) return target:GetNWBool("ArkMS_Gele", false) and "Dégeler" or "Geler" end,
        run = function(target)
            msEnvoyer("geler", target)
        end,
    },
    {
        label = "Avertir", perm = "ark_warn_add", ms = true,
        run = function(target)
            openPrompt({
                title = "Avertir",
                subtitle = target:Name(),
                confirmText = "Avertir",
                required = true,
                onConfirm = function(reason)
                    if IsValid(target) then msEnvoyer("avertir", target, 0, reason) end
                end,
            })
        end,
    },
    {
        label = "Kick", perm = "kick", ms = true, danger = true,
        run = function(target)
            openPrompt({
                title = "Expulser",
                subtitle = target:Name(),
                confirmText = "Expulser",
                danger = true,
                required = true,
                onConfirm = function(reason)
                    if IsValid(target) then msEnvoyer("expulser", target, 0, reason) end
                end,
            })
        end,
    },
    {
        label = "Ban", perm = "ban", ms = true, danger = true,
        run = function(target)
            if not LocalPlayer():IsSuperAdmin() then
                notify("Ban", "Le ban en jeu est réservé aux superadmins : passe par le hub (Sanctions).", "error")
                return
            end
            -- index des durées du menu staff (le serveur relit la valeur dans SA liste)
            local durations = {}
            local M = MS()
            local liste = M and M.Config and M.Config.DureesBan or {}
            for i, d in ipairs(liste) do
                local court = d.v == 0 and "Perma" or (d.v < 1440 and (d.v / 60) .. "h") or (d.v / 1440) .. "j"
                durations[#durations + 1] = { label = court, minutes = i }
            end
            if #durations == 0 then
                notify("Ban", "Durées de ban indisponibles.", "error")
                return
            end
            openPrompt({
                title = "Bannir",
                subtitle = target:Name(),
                confirmText = "Bannir",
                danger = true,
                required = true,
                durations = durations,
                onConfirm = function(reason, idx)
                    if IsValid(target) then msEnvoyer("bannir", target, idx, reason) end
                end,
            })
        end,
    },
}

HMZ_CONTEXT.anim    = HMZ_CONTEXT.anim or {}
HMZ_CONTEXT.Buttons = {}

local function ctxOpen()
    if not vgui.CursorVisible() then return false end
    if HMZ_CONTEXT.MenuOpen then return true end
    return IsValid(g_ContextMenu) and g_ContextMenu:IsVisible()
end

hook.Add("OnContextMenuOpen", "HMZ_Context_State", function()
    HMZ_CONTEXT.MenuOpen = true
end)

hook.Add("OnContextMenuClose", "HMZ_Context_State", function()
    HMZ_CONTEXT.MenuOpen = false
    HMZ_CONTEXT.Buttons = {}
    HMZ_CONTEXT.Target = nil
end)

-- 22/12/2026 (Toshi : « des fois pas la bonne personne ; j'aimerais bien qu'on puisse sélectionner à la souris ») :
-- avant, la cible était le joueur dont la tête était la plus proche du curseur, recalculée à chaque image : elle sautait
-- d'un joueur à l'autre dans un groupe. Désormais rien ne s'affiche avant un CLIC GAUCHE sur un joueur (sous la souris,
-- sinon la tête la plus proche du curseur à 70 px) ; il reste choisi jusqu'à un clic ailleurs ou la fermeture du menu C.
local MAX_TARGET_DIST = 200          -- joueur : « Se présenter », copier...
local MAX_TARGET_DIST_STAFF = 1500   -- staff

-- UN JOUEUR INVISIBLE N'EST PAS CIBLABLE (24/11/2026, Slayn) : menu C ouvert, la souris pres d'une force
-- speciale dans l'ombre ou d'un eclaireur invisible faisait apparaitre ce menu sur lui (« Se presenter »,
-- « Copier le pseudo »...) et trahissait sa position. La regle est commune a tous les menus (sh_ark_core.lua).
local function Ciblable(p)
    return ARK_MenuPeutMontrer(p)
end

local function estStaff()
    local lp = LocalPlayer()
    if ARK_STAFF and ARK_STAFF.IsStaffOrWhitelisted then return ARK_STAFF.IsStaffOrWhitelisted(lp) == true end
    return IsValid(lp) and lp:IsAdmin()
end

local function porteeMax()
    return estStaff() and MAX_TARGET_DIST_STAFF or MAX_TARGET_DIST
end

-- joueur sous la souris : trace exacte, sinon tête (ou buste) la plus proche du curseur
local function joueurSousSouris()
    local lp = LocalPlayer()
    if not IsValid(lp) then return nil end
    local maxD = porteeMax()
    local maxSqr = maxD * maxD
    local mx, my = gui.MouseX(), gui.MouseY()
    local dir = gui.ScreenToVector(mx, my)
    local tr = util.TraceLine({ start = lp:EyePos(), endpos = lp:EyePos() + dir * maxD * 1.2, filter = lp, mask = MASK_SHOT })
    local e = tr.Entity
    if IsValid(e) and e:IsPlayer() and e ~= lp and Ciblable(e) and lp:GetPos():DistToSqr(e:GetPos()) <= maxSqr then
        return e
    end
    local best, bestD = nil, RS(70) * RS(70)
    for _, p in ipairs(player.GetAll()) do
        if p ~= lp and Ciblable(p) and lp:GetPos():DistToSqr(p:GetPos()) <= maxSqr then
            local sp = p:EyePos():ToScreen()
            if sp.visible then
                local d = (sp.x - mx) ^ 2 + (sp.y - my) ^ 2
                if d < bestD then best, bestD = p, d end
            end
            sp = p:WorldSpaceCenter():ToScreen()
            if sp.visible then
                local d = (sp.x - mx) ^ 2 + (sp.y - my) ^ 2
                if d < bestD then best, bestD = p, d end
            end
        end
    end
    return best
end

-- cible choisie : gardée tant qu'elle reste valide, ciblable et à portée (marge de 20 %)
local function updateTarget()
    local cur = HMZ_CONTEXT.Target
    local lp  = LocalPlayer()
    if not IsValid(cur) or not IsValid(lp) or cur == lp or not Ciblable(cur) then return nil end
    local keep = porteeMax() * 1.2
    if lp:GetPos():DistToSqr(cur:GetPos()) > keep * keep then return nil end
    return cur
end

local function visibleStaff()
    local t = {}
    for _, a in ipairs(STAFF_ACTIONS) do
        if (a.ms and msPeut(a.perm)) or (not a.ms and hasPerm(a.perm)) then t[#t + 1] = a end
    end
    return t
end

-- Rebuild des boutons SEULEMENT au changement de cible (ou toutes les 1s en
-- garde-fou perms staff) : avant, ~10 tables + 10 closures + 10 GetTextSize
-- etaient realloues CHAQUE frame tant que le menu C etait ouvert. Les
-- positions sont stockees en RELATIF au centre et re-projetees par frame.
local lastBuiltTarget = nil
local nextForcedRebuild = 0

local function rebuild(target)
    HMZ_CONTEXT.Buttons = {}
    lastBuiltTarget = target
    nextForcedRebuild = CurTime() + 1
    if not IsValid(target) then return end

    local sid, sid64 = target:SteamID(), target:SteamID64()

    local rowH = RS(28)
    local gap  = RS(6)
    local offX = RS(40)

    surface.SetFont("ArkCtx_Row")

    local function place(list, side)
        local n = #list
        if n == 0 then return end
        local totalH = n * rowH + (n - 1) * gap
        local startRelY = -totalH / 2
        for i, a in ipairs(list) do
            local label = a.labelFn and a.labelFn(target) or a.label
            local tw = surface.GetTextSize(label)
            local w  = tw + RS(28)
            local relX = (side == 1) and offX or (-offX - w)
            local relY = startRelY + (i - 1) * (rowH + gap)
            HMZ_CONTEXT.Buttons[#HMZ_CONTEXT.Buttons + 1] = {
                x = 0, y = 0, relX = relX, relY = relY, w = w, h = rowH,
                label = label, danger = a.danger,
                run = function()
                    if IsValid(target) then
                        a.run(target, sid, sid64)
                    else
                        notify("Erreur", "Le joueur n'est plus connecté.", "error")
                    end
                end,
            }
        end
    end

    place(PLAYER_ACTIONS, 1)
    place(visibleStaff(), -1)
end

hook.Add("HUDPaint", "HMZ_Context_Draw", function()
    if not ctxOpen() then
        HMZ_CONTEXT.Buttons = {}
        HMZ_CONTEXT.Target = nil
        lastBuiltTarget = nil
        return
    end
    if IsValid(HMZ_CONTEXT.Prompt) then
        HMZ_CONTEXT.Buttons = {}
        lastBuiltTarget = nil
        return
    end

    local target = updateTarget()
    if not IsValid(target) then
        -- aucune cible : le nom du joueur qu'un clic choisirait, sous le curseur
        local survol = joueurSousSouris()
        if IsValid(survol) then
            local mx, my = gui.MouseX(), gui.MouseY()
            draw.SimpleText("Clic : " .. survol:Name(), "ArkCtx_Sub", mx + RS(16), my + RS(18), COL_TEXT_DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
    end
    HMZ_CONTEXT.Target = target
    if target ~= lastBuiltTarget
        or (IsValid(target) and #HMZ_CONTEXT.Buttons == 0)
        or CurTime() >= nextForcedRebuild then
        rebuild(target)
    end
    if not IsValid(target) or #HMZ_CONTEXT.Buttons == 0 then return end

    -- re-projection du centre + repositionnement des boutons (relatif -> ecran)
    local ep = target:EyePos()
    ep.z = ep.z - 30
    local center = ep:ToScreen()
    if not center.visible then return end      -- cible derrière la caméra : gardée, rien à dessiner
    HMZ_CONTEXT.cx, HMZ_CONTEXT.cy = center.x, center.y
    for _, b in ipairs(HMZ_CONTEXT.Buttons) do
        b.x = HMZ_CONTEXT.cx + b.relX
        b.y = HMZ_CONTEXT.cy + b.relY
    end

    local mx, my = gui.MouseX(), gui.MouseY()
    local rad    = RS(8)
    local cx, cy = HMZ_CONTEXT.cx, HMZ_CONTEXT.cy

    surface.SetDrawColor(COL_BORDER.r, COL_BORDER.g, COL_BORDER.b, 170)
    for _, b in ipairs(HMZ_CONTEXT.Buttons) do
        local ix = (b.x > cx) and b.x or (b.x + b.w)
        surface.DrawLine(cx, cy, ix, b.y + b.h / 2)
    end
    RNDX.DrawCircle(cx, cy, RS(8), COL_ACCENT)
    RNDX.DrawCircle(cx, cy, RS(3), COL_TEXT)

    local topY = cy
    for _, b in ipairs(HMZ_CONTEXT.Buttons) do
        if b.y < topY then topY = b.y end

        local hovered = mx >= b.x and mx <= b.x + b.w and my >= b.y and my <= b.y + b.h
        HMZ_CONTEXT.anim[b.label] = Lerp(FrameTime() * 12, HMZ_CONTEXT.anim[b.label] or 0, hovered and 1 or 0)
        local a = HMZ_CONTEXT.anim[b.label]

        fillGrad(rad, b.x, b.y, b.w, b.h, COL_REST_TOP, COL_REST_BOT)
        if a > 0.01 then
            local top = b.danger and COL_DGR_TOP or COL_HOV_TOP
            local bot = b.danger and COL_DGR_BOT or COL_HOV_BOT
            RNDX_Draw(rad, b.x, b.y, b.w, b.h, ColorAlpha(top, 255 * a))
            RNDX.DrawMaterial(rad, b.x, b.y, b.w, b.h, ColorAlpha(bot, 255 * a), MAT_GRAD)
            RNDX.DrawOutlined(rad, b.x, b.y, b.w, b.h, ColorAlpha(b.danger and COL_DANGER or COL_ACCENT, 220 * a), 1)
        else
            RNDX.DrawOutlined(rad, b.x, b.y, b.w, b.h, COL_BORDER, 1)
        end
        draw.SimpleText(b.label, "ArkCtx_Row", b.x + b.w / 2, b.y + b.h / 2, b.danger and COL_DANGER or COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    surface.SetFont("ArkCtx_Name")
    local name = target:Name()
    local nw   = surface.GetTextSize(name)
    local bw, bh = nw + RS(24), RS(26)
    local bx, by = cx - bw / 2, topY - bh - RS(8)
    fillGrad(rad, bx, by, bw, bh, COL_PANEL_TOP, COL_PANEL_BOT)
    RNDX.DrawOutlined(rad, bx, by, bw, bh, COL_BORDER, 1)
    draw.SimpleText(name, "ArkCtx_Name", cx, by + bh / 2, COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

hook.Add("GUIMousePressed", "HMZ_Context_Click", function(mc)
    if mc ~= MOUSE_LEFT then return end
    if not ctxOpen() or IsValid(HMZ_CONTEXT.Prompt) then return end

    local mx, my = gui.MouseX(), gui.MouseY()
    for _, b in ipairs(HMZ_CONTEXT.Buttons) do
        if mx >= b.x and mx <= b.x + b.w and my >= b.y and my <= b.y + b.h then
            surface.PlaySound("ui/buttonclickrelease.wav")
            b.run()
            return true
        end
    end
    local p = joueurSousSouris()
    if IsValid(p) then
        if p ~= HMZ_CONTEXT.Target then surface.PlaySound("ui/buttonclickrelease.wav") end
        HMZ_CONTEXT.Target = p
        return true
    end
    HMZ_CONTEXT.Target = nil
end)

