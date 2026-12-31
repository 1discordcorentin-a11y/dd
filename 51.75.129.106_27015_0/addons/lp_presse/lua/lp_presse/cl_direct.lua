-- oink.industries
-- lua source: addons/lp_presse/lua/lp_presse/cl_direct.lua
--[[-------------------------------------------------------------------------
    lp_presse : client — image du direct
    - Le spectateur dessine la vue de la caméra du journaliste dans une texture (render.RenderView), à Images par
      seconde au plus, et SEULEMENT quand l'image est affichée (appli du téléphone ou plein écran) : P.Besoin().
    - P.DessinerDirect(x, y, w, h, j) : image + habillage « Liberty Info » (EN DIRECT, titre, spectateurs, durée).
    - Viseur du journaliste quand il tient la caméra.
---------------------------------------------------------------------------]]
local P = LPPresse
local cfg = P.Config
local CD = cfg.Direct
local C, S = P.C, P.S
local floor, min, max, sin, Clamp = math.floor, math.min, math.max, math.sin, math.Clamp

local RT = GetRenderTargetEx("lp_presse_direct_rt", CD.Largeur, CD.Hauteur, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_SEPARATE,
    bit.bor(4, 8), 0, IMAGE_FORMAT_RGB888)
local MAT = CreateMaterial("lp_presse_direct_mat", "UnlitGeneric", { ["$basetexture"] = RT:GetName(), ["$vertexcolor"] = 1 })

P.Regarde = P.Regarde or {}       -- { j = journaliste }
net.Receive("LPPresse.Regarde", function()
    local actif, j = net.ReadBool(), net.ReadEntity()
    P.Regarde = actif and { j = j, t0 = RealTime() } or {}
    hook.Run("LPPresse_Regarde", actif)
end)

function P.JRegarde() local j = P.Regarde.j return IsValid(j) and j:GetNW2Bool("lpp_direct", false) and j or nil end
function P.Regarder(j) P.Action(P.OP.REGARDER, function() net.WriteEntity(j) end) end
function P.ArreterDeRegarder() if P.Regarde.j then P.Action(P.OP.ARRETER) end P.Regarde = {} end

local besoin = 0
function P.Besoin() besoin = RealTime() end

---------------------------------------------------------------- rendu dans la texture
local prochaine, enRendu = 0, false
local angLisse
hook.Add("RenderScene", "LPPresse.Direct", function()
    local j = P.JRegarde()
    if not j or RealTime() - besoin > 0.4 or RealTime() < prochaine then return end
    prochaine = RealTime() + 1 / CD.Images
    local ang = j:EyeAngles()
    angLisse = angLisse and LerpAngle(0.35, angLisse, ang) or ang        -- léger amorti, comme une caméra d'épaule
    local fov = CD.Zooms[j:GetNW2Int("lpp_zoom", 1)] or CD.Zooms[1]
    local pos = j:EyePos() + ang:Forward() * 9 + ang:Right() * 7 + ang:Up() * 1
    enRendu = true
    render.PushRenderTarget(RT)
    render.Clear(0, 0, 0, 255, true, true)
    render.RenderView({ origin = pos, angles = angLisse, x = 0, y = 0, w = CD.Largeur, h = CD.Hauteur, fov = fov, znear = 4,
        drawviewmodel = false, drawhud = false, drawmonitors = false, dopostprocess = false, bloomtone = false })
    render.PopRenderTarget()
    enRendu = false
end)
-- le spectateur se voit lui-même s'il est dans le champ ; le journaliste n'est pas dessiné dans sa propre caméra
hook.Add("ShouldDrawLocalPlayer", "LPPresse.Direct", function() if enRendu then return true end end)
hook.Add("PrePlayerDraw", "LPPresse.Direct", function(ply) if enRendu and ply == P.Regarde.j then return true end end)

---------------------------------------------------------------- habillage
function P.DessinerDirect(x, y, w, h, j, k)
    k = k or (h / 360)
    local function s(v) return floor(v * k + 0.5) end
    surface.SetDrawColor(255, 255, 255, 255)
    surface.SetMaterial(MAT)
    surface.DrawTexturedRect(x, y, w, h)
    if not IsValid(j) then return end
    -- logo et EN DIRECT
    local pulse = 0.55 + 0.45 * sin(RealTime() * 4)
    draw.RoundedBox(s(4), x + s(14), y + s(14), s(30), s(30), C.Rouge)
    draw.SimpleText("LI", "LPPresse.Badge", x + s(29), y + s(29), C.Blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.RoundedBox(s(4), x + w - s(118), y + s(16), s(104), s(26), Color(0, 0, 0, 150))
    draw.RoundedBox(s(5), x + w - s(108), y + s(24), s(10), s(10), Color(C.Rouge.r, C.Rouge.g, C.Rouge.b, 255 * pulse))
    draw.SimpleText("EN DIRECT", "LPPresse.Badge", x + w - s(92), y + s(29), C.Blanc, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    -- bandeau du bas (titre, spectateurs, durée)
    local bh = s(56)
    local by = y + h - bh - s(16)
    draw.RoundedBox(0, x + s(14), by, s(6), bh, C.Rouge)
    draw.RoundedBox(0, x + s(20), by, w - s(34), bh, Color(11, 20, 40, 215))
    render.SetScissorRect(x + s(20), by, x + w - s(14), by + bh, true)
    draw.SimpleText(j:GetNW2String("lpp_titre", ""), "LPPresse.Moyen", x + s(34), by + s(8), C.Blanc)
    local n = j:GetNW2Int("lpp_spect", 0)
    draw.SimpleText(cfg.Media .. " · " .. P.Duree(CurTime() - j:GetNW2Float("lpp_debut", CurTime())) .. " · " .. n .. " spectateur" .. (n > 1 and "s" or ""),
        "LPPresse.Petit", x + s(34), by + s(32), C.Gris)
    render.SetScissorRect(0, 0, 0, 0, false)
end

---------------------------------------------------------------- plein écran
local plein
function P.PleinEcran()
    if IsValid(plein) then plein:Remove() end
    plein = vgui.Create("DFrame")
    plein:SetSize(ScrW(), ScrH())
    plein:SetTitle("")
    plein:ShowCloseButton(false)
    plein:SetDraggable(false)
    plein:MakePopup()
    plein:SetKeyboardInputEnabled(false)
    plein.Paint = function(self, w, h)
        local j = P.JRegarde()
        if not j then self:Remove() return end
        P.Besoin()
        surface.SetDrawColor(0, 0, 0, 255)
        surface.DrawRect(0, 0, w, h)
        local iw = min(w, h * 16 / 9)
        local ih = iw * 9 / 16
        P.DessinerDirect((w - iw) / 2, (h - ih) / 2, iw, ih, j)
        draw.SimpleText("Échap ou clic droit : quitter le plein écran", "LPPresse.Petit", w / 2, h - S(28), C.Doux, TEXT_ALIGN_CENTER)
    end
    plein.OnMousePressed = function(self, b) if b == MOUSE_RIGHT then self:Remove() end end
    plein.Think = function(self) if input.IsKeyDown(KEY_ESCAPE) then self:Remove() gui.HideGameUI() end end
    local f = vgui.Create("DButton", plein)
    f:SetText("")
    f:SetSize(S(150), S(40))
    f:SetPos(ScrW() - S(170), S(20))
    f.Paint = function(self, w, h)
        draw.RoundedBox(S(8), 0, 0, w, h, self:IsHovered() and C.RougeF or Color(0, 0, 0, 170))
        draw.SimpleText("Quitter le direct", "LPPresse.Petit", w / 2, h / 2, C.Blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    f.DoClick = function() P.ArreterDeRegarder() if IsValid(plein) then plein:Remove() end end
end

---------------------------------------------------------------- viseur du journaliste
hook.Add("HUDPaint", "LPPresse.Viseur", function()
    local lp = LocalPlayer()
    local w = lp:GetActiveWeapon()
    if not IsValid(w) or w:GetClass() ~= cfg.Armes.Camera or lp:ShouldDrawLocalPlayer() then return end
    local sw, sh = ScrW(), ScrH()
    local m, L = S(70), S(46)
    surface.SetDrawColor(255, 255, 255, 170)
    for _, c in ipairs({ { m, m, 1, 1 }, { sw - m, m, -1, 1 }, { m, sh - m, 1, -1 }, { sw - m, sh - m, -1, -1 } }) do
        surface.DrawRect(c[1] - (c[3] < 0 and S(3) or 0), c[2] - (c[4] < 0 and L or 0), S(3), L)
        surface.DrawRect(c[1] - (c[3] < 0 and L or 0), c[2] - (c[4] < 0 and S(3) or 0), L, S(3))
    end
    surface.DrawRect(sw / 2 - S(12), sh / 2, S(24), S(2))
    surface.DrawRect(sw / 2, sh / 2 - S(12), S(2), S(24))
    local direct = lp:GetNW2Bool("lpp_direct", false)
    local zoom = lp:GetNW2Int("lpp_zoom", 1)
    if direct then
        local pulse = 0.5 + 0.5 * sin(RealTime() * 5)
        draw.RoundedBox(S(8), m + S(10), m + S(12), S(16), S(16), Color(C.Rouge.r, C.Rouge.g, C.Rouge.b, 255 * pulse))
        draw.SimpleText("REC · EN DIRECT", "LPPresse.Moyen", m + S(36), m + S(10), C.Blanc)
        draw.SimpleText(P.Duree(CurTime() - lp:GetNW2Float("lpp_debut", CurTime())), "LPPresse.Mono", m + S(36), m + S(34), C.Gris)
        local n = lp:GetNW2Int("lpp_spect", 0)
        draw.SimpleText(n .. " spectateur" .. (n > 1 and "s" or ""), "LPPresse.Moyen", sw - m - S(10), m + S(10), C.Blanc, TEXT_ALIGN_RIGHT)
        draw.SimpleText(lp:GetNW2String("lpp_titre", ""), "LPPresse.Petit", sw - m - S(10), m + S(34), C.Gris, TEXT_ALIGN_RIGHT)
    else
        draw.SimpleText("PRÊT", "LPPresse.Moyen", m + S(14), m + S(10), C.Gris)
    end
    draw.SimpleText("×" .. ({ 1, 2, 4 })[zoom], "LPPresse.Moyen", sw - m - S(10), sh - m - S(36), C.Blanc, TEXT_ALIGN_RIGHT)
    local aide = direct and "Clic gauche : couper le direct · Clic droit : zoom · R : rédaction"
        or "Clic gauche : lancer le direct · Clic droit : zoom · R : rédaction"
    draw.SimpleTextOutlined(aide, "LPPresse.Petit", sw / 2, sh - m - S(10), C.Blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, Color(0, 0, 0, 160))
end)

-- fenêtre « titre du direct »
function P.DemanderTitre()
    if IsValid(P.FenTitre) then return end
    local f = vgui.Create("DFrame")
    P.FenTitre = f
    f:SetSize(S(480), S(190))
    f:Center()
    f:SetTitle("")
    f:ShowCloseButton(false)
    f:MakePopup()
    f.Paint = function(self, w, h)
        draw.RoundedBox(S(12), 0, 0, w, h, C.Fond)
        P.Logo(S(18), S(16), S(26))
        draw.SimpleText("Titre du direct", "LPPresse.Grand", S(18), S(56), C.Texte)
    end
    local e = vgui.Create("DTextEntry", f)
    e:SetPos(S(18), S(92))
    e:SetSize(S(444), S(38))
    e:SetFont("LPPresse.Texte")
    e:SetPlaceholderText("Ex. : Braquage en cours rue de Rivoli")
    e:RequestFocus()
    local function lancer()
        local t = string.Trim(e:GetValue())
        P.Action(P.OP.DIRECT, function() net.WriteBool(true) net.WriteString(t) end)
        f:Remove()
    end
    e.OnEnter = lancer
    local function bouton(texte, x, couleur, fn)
        local b = vgui.Create("DButton", f)
        b:SetText("")
        b:SetPos(x, S(140))
        b:SetSize(S(214), S(36))
        b.Paint = function(self, w, h)
            draw.RoundedBox(S(8), 0, 0, w, h, self:IsHovered() and Color(couleur.r + 15, couleur.g + 15, couleur.b + 15) or couleur)
            draw.SimpleText(texte, "LPPresse.TexteG", w / 2, h / 2, C.Blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.DoClick = fn
    end
    bouton("Annuler", S(18), C.Carte2, function() f:Remove() end)
    bouton("Lancer le direct", S(248), C.Rouge, lancer)
end

