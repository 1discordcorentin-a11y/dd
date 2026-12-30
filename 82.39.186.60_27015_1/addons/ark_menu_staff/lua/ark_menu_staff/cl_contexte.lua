-- oink.industries
-- lua source: addons/ark_menu_staff/lua/ark_menu_staff/cl_contexte.lua
-- ============================================================================
--  MENU STAFF ARKAIA — clic droit sur un joueur dans le menu C (client)
--
--  Menu C ouvert → clic DROIT sur un joueur (ou tout près de lui à l'écran) →
--  petit menu sombre à la souris : « Signaler le joueur | ID », interactions,
--  et pour le staff « Administration › » (mêmes actions que le menu staff,
--  même net message, même contrôle côté serveur).
--  Les entrées se déclarent dans MS.Contexte (cl_contexte_entrees.lua) : un
--  autre addon peut en ajouter avec MS.AjouterInteraction{...}.
-- ============================================================================

ARK_MS = ARK_MS or {}
local MS = ARK_MS
local S = MS.S
local RNDX = include("rndx.lua")

local function Polices()
    surface.CreateFont("ArkMS_Ctx",  { font = "Roboto",        size = S(18), weight = 400, antialias = true, extended = true })
    surface.CreateFont("ArkMS_CtxB", { font = "Roboto",        size = S(18), weight = 400, antialias = true, extended = true })
    surface.CreateFont("ArkMS_CtxChev", { font = "Roboto", size = S(26), weight = 300, antialias = true, extended = true })
end
Polices()
hook.Add("OnScreenSizeChanged", "ArkMS_CtxPolices", Polices)

local COL = {
    fond   = Color(17, 17, 18, 242),
    bord   = Color(255, 255, 255, 23),
    survol = Color(255, 255, 255, 22),
    trait  = Color(255, 255, 255, 31),
    texte  = Color(241, 242, 244),
    cat    = Color(255, 92, 92),
    rouge  = Color(255, 107, 107),
    dim    = Color(154, 161, 170),
    blanc  = Color(255, 255, 255),
    ombre  = Color(0, 0, 0, 150),
}

MS.Ctx = MS.Ctx or {}
local X = MS.Ctx

local function FermerTout()
    for i = #(X.panneaux or {}), 1, -1 do
        if IsValid(X.panneaux[i]) then X.panneaux[i]:Remove() end
    end
    X.panneaux = {}
end
MS.FermerContexte = FermerTout

-- ----------------------------------------------------------------------------
-- Un panneau = une liste d'entrées { t, ic, sous = fn() -> entrées, run = fn(), cat, rouge, dim,
--                                    droite = "texte", droiteCouleur, tete, info } ou "-"
-- ----------------------------------------------------------------------------
local Ouvrir
local function Panneau(entrees, x, y, niveau)
    local hL, hT, pad = S(32), S(11), S(14)
    surface.SetFont("ArkMS_CtxB")
    local w = S(280)
    for _, e in ipairs(entrees) do
        if e ~= "-" then
            local tw = surface.GetTextSize(e.t or "")
            local dw = e.droite and (surface.GetTextSize(e.droite) + S(18)) or 0
            if e.sous then dw = dw + S(26) end
            if e.ic then tw = tw + S(26) end
            w = math.max(w, tw + dw + pad * 2)
        end
    end
    local h = S(8)
    for _, e in ipairs(entrees) do h = h + (e == "-" and hT or hL) end
    -- reste dans l'écran
    if x + w > ScrW() - S(8) then x = (niveau > 1 and X.panneaux[niveau - 1]) and (X.panneaux[niveau - 1]:GetX() - w + S(1)) or (ScrW() - w - S(8)) end
    if y + h > ScrH() - S(8) then y = ScrH() - h - S(8) end

    local p = vgui.Create("DPanel")
    p:SetPos(x, y)
    p:SetSize(w, h)
    p:MakePopup()
    p:SetKeyboardInputEnabled(false)
    p.niveau = niveau
    p.entrees = entrees
    p.survol = nil
    p.Paint = function(self, pw, ph)
        RNDX.DrawShadows(0, 0, 0, pw, ph, COL.ombre, S(16), S(20))
        RNDX.Draw(0, 0, 0, pw, ph, COL.fond)
        RNDX.DrawOutlined(0, 0, 0, pw, ph, COL.bord, 1)
        local yy = S(4)
        for i, e in ipairs(self.entrees) do
            if e == "-" then
                RNDX.Draw(0, 0, yy + hT / 2, pw, 1, COL.trait)
                yy = yy + hT
            else
                if self.survol == i and not e.info and not e.tete then
                    RNDX.Draw(0, 0, yy, pw, hL, COL.survol)
                end
                local tx = pad
                if e.ic then
                    surface.SetMaterial(MS.Icone(e.ic))
                    surface.SetDrawColor(255, 255, 255, 255)
                    surface.DrawTexturedRect(tx, yy + hL / 2 - S(8), S(16), S(16))
                    tx = tx + S(26)
                end
                local col = (e.cat and COL.cat) or (e.rouge and COL.rouge) or (e.dim and COL.dim) or COL.texte
                draw.SimpleText(e.t or "", (e.tete or e.info) and "ArkMS_CtxB" or "ArkMS_Ctx", tx, yy + hL / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                local rx = pw - pad
                if e.sous then
                    draw.SimpleText("›", "ArkMS_CtxChev", rx, yy + hL / 2 - S(2), COL.texte, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                    rx = rx - S(24)
                end
                if e.droite then
                    draw.SimpleText(e.droite, (e.info or e.tete) and "ArkMS_CtxB" or "ArkMS_Ctx", rx, yy + hL / 2, e.droiteCouleur or (e.tete and COL.cat) or COL.blanc, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                end
                yy = yy + hL
            end
        end
    end
    local function EntreeA(my)
        local yy = S(4)
        for i, e in ipairs(entrees) do
            local hh = (e == "-") and hT or hL
            if my >= yy and my < yy + hh then return i, e, yy end
            yy = yy + hh
        end
    end
    p.Think = function(self)
        local mx, my = self:CursorPos()
        if mx < 0 or mx > self:GetWide() or my < 0 or my > self:GetTall() then return end
        local i, e, yy = EntreeA(my)
        if i ~= self.survol then
            self.survol = i
            -- ferme les sous-menus plus profonds
            for k = #X.panneaux, niveau + 1, -1 do
                if IsValid(X.panneaux[k]) then X.panneaux[k]:Remove() end
                X.panneaux[k] = nil
            end
            if istable(e) and e.sous then
                local sx, sy = self:LocalToScreen(self:GetWide() - S(1), yy - S(4))
                Ouvrir(e.sous(), sx, sy, niveau + 1)
            end
        end
    end
    p.OnMousePressed = function(self, code)
        local _, my = self:CursorPos()
        local _, e = EntreeA(my)
        if not istable(e) or e.info or e.tete and not e.run then return end
        if e.sous and not e.run then return end
        if e.run then
            surface.PlaySound("ui/buttonclickrelease.wav")
            FermerTout()
            e.run()
        end
    end
    X.panneaux[niveau] = p
    return p
end

Ouvrir = function(entrees, x, y, niveau)
    X.panneaux = X.panneaux or {}
    for k = #X.panneaux, niveau, -1 do
        if IsValid(X.panneaux[k]) then X.panneaux[k]:Remove() end
        X.panneaux[k] = nil
    end
    return Panneau(entrees, x, y, niveau)
end

-- ----------------------------------------------------------------------------
-- Joueur sous la souris : trace exacte, sinon tête la plus proche du curseur
-- ----------------------------------------------------------------------------
local function JoueurSousSouris()
    local lp = LocalPlayer()
    if not IsValid(lp) then return nil end
    local dir = gui.ScreenToVector(gui.MouseX(), gui.MouseY())
    local tr = util.TraceLine({ start = lp:EyePos(), endpos = lp:EyePos() + dir * 4000, filter = lp, mask = MASK_SHOT })
    if IsValid(tr.Entity) and tr.Entity:IsPlayer() then return tr.Entity end
    local mx, my = gui.MouseX(), gui.MouseY()
    local meilleur, dMin = nil, (S(70) * S(70))
    local porteeMax = (MS.Config.PorteeClicDroit or 1500) ^ 2
    for _, p in ipairs(player.GetAll()) do
        if p ~= lp and p:Alive() and lp:GetPos():DistToSqr(p:GetPos()) < porteeMax then
            for _, pos in ipairs({ p:EyePos(), p:WorldSpaceCenter() }) do
                local sp = pos:ToScreen()
                if sp.visible then
                    local d = (sp.x - mx) ^ 2 + (sp.y - my) ^ 2
                    if d < dMin then meilleur, dMin = p, d end
                end
            end
        end
    end
    return meilleur
end
MS.JoueurSousSouris = JoueurSousSouris

-- survol forcé d'une entrée (tests au banc, navigation sans souris)
function MS.SurvolContexte(niveau, i)
    local p = X.panneaux and X.panneaux[niveau]
    if not IsValid(p) then return end
    p.survol = i
    for k = #X.panneaux, niveau + 1, -1 do
        if IsValid(X.panneaux[k]) then X.panneaux[k]:Remove() end
        X.panneaux[k] = nil
    end
    local e = p.entrees[i]
    if istable(e) and e.sous then
        local yy = S(4)
        for j = 1, i - 1 do yy = yy + ((p.entrees[j] == "-") and S(11) or S(32)) end
        local sx, sy = p:LocalToScreen(p:GetWide() - S(1), yy - S(4))
        Ouvrir(e.sous(), sx, sy, niveau + 1)
    end
end

function MS.OuvrirContexte(cible, x, y)
    if not IsValid(cible) or not cible:IsPlayer() then return end
    FermerTout()
    Ouvrir(MS.EntreesContexte(cible), x or gui.MouseX(), y or gui.MouseY(), 1)
end

local function MenuCOuvert()
    if not vgui.CursorVisible() then return false end
    return IsValid(g_ContextMenu) and g_ContextMenu:IsVisible()
end

hook.Add("GUIMousePressed", "ArkMS_ClicDroit", function(code)
    if code ~= MOUSE_RIGHT then
        if code == MOUSE_LEFT and X.panneaux and #X.panneaux > 0 then FermerTout() end
        return
    end
    if not MenuCOuvert() then return end
    local cible = JoueurSousSouris()
    if not IsValid(cible) then return end
    MS.OuvrirContexte(cible)
    return true
end)
hook.Add("OnContextMenuClose", "ArkMS_ClicDroit", FermerTout)

