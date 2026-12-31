-- oink.industries
-- lua source: addons/lp_masque/lua/lp_masque/cl_reglage.lua
--[[-------------------------------------------------------------------------
    lp_masque : outil de placement du masque par modèle de joueur (client, superadmin)
    lp_masque_reglage : caméra face au personnage, masque affiché sur soi, curseurs en direct.
    « Copier la ligne » met dans le presse-papiers la ligne à coller dans Config.Reglages
    (lua/lp_masque/sh_config.lua, sur le serveur), puis redémarrage.
    Les réglages faits ici ne sont visibles que sur ton écran tant qu'ils ne sont pas dans la config.
---------------------------------------------------------------------------]]
local M = LPMasque
local cfg = M.Config
M.ReglageLocal = M.ReglageLocal or {}

local fenetre, vueAngle, vueDist = nil, 0, 30

function M.Apercu(ply)
    return IsValid(fenetre) and ply == LocalPlayer()
end

hook.Add("ShouldDrawLocalPlayer", "LPMasque.Reglage", function()
    if IsValid(fenetre) then return true end
end)

hook.Add("CalcView", "LPMasque.Reglage", function(ply, origine, angles, fov)
    if not IsValid(fenetre) or ply ~= LocalPlayer() then return end
    local p, av, ga, ha = M.RepereTete(ply)
    if not p then return end
    local r = M.Reglage(ply:GetModel())
    local centre = p + av * r.avant + ga * r.gauche + ha * r.haut
    local dir = av * math.cos(math.rad(vueAngle)) + ga * math.sin(math.rad(vueAngle))
    local pos = centre + dir * vueDist + ha * 2
    return { origin = pos, angles = (centre - pos):Angle(), fov = 60, drawviewer = true }
end)

local function ligne(mdl, r)
    return string.format('["%s"] = { avant = %.2f, gauche = %.2f, haut = %.2f, tangage = %.1f, echelle = %.2f, sangles = %s },',
        mdl, r.avant, r.gauche, r.haut, r.tangage, r.echelle, r.sangles == false and "false" or "true")
end

concommand.Add("lp_masque_reglage", function()
    local moi = LocalPlayer()
    if not IsValid(moi) or not moi:IsSuperAdmin() then
        print("[lp_masque] réservé aux superadmins")
        return
    end
    if IsValid(fenetre) then fenetre:Remove() return end
    local mdl = string.lower(moi:GetModel() or "")
    local base = M.Reglage(mdl)
    local r = table.Copy(base)
    M.ReglageLocal[mdl] = r

    fenetre = vgui.Create("DFrame")
    fenetre:SetTitle("Masque à gaz : placement pour " .. mdl)
    fenetre:SetSize(420, 420)
    fenetre:SetPos(40, ScrH() / 2 - 210)
    fenetre:MakePopup()
    local nuit, carte, bord = Color(11,20,40), Color(19,30,54), Color(34,48,77)
    local orLogo, ivoire = Color(198,163,94), Color(243,239,227)
    fenetre.Paint = function(_, w, h)
        draw.RoundedBox(10, 0, 0, w, h, bord)
        draw.RoundedBox(9, 1, 1, w-2, h-2, nuit)
        draw.RoundedBoxEx(9, 1, 1, w-2, 25, carte, true, true, false, false)
    end
    local function habiller(b, principal)
        b:SetTextColor(principal and nuit or ivoire)
        b.Paint = function(self, w, h)
            local fond = principal and (self:IsHovered() and ivoire or orLogo) or (self:IsHovered() and bord or carte)
            draw.RoundedBox(7, 0, 0, w, h, fond)
        end
    end
    fenetre.OnRemove = function() M.ReglageLocal[mdl] = nil end

    local y = 34
    local function curseur(nom, cle, mini, maxi, dec, fn)
        local s = vgui.Create("DNumSlider", fenetre)
        s:SetPos(12, y) s:SetSize(396, 28)
        s:SetText(nom) s:SetMin(mini) s:SetMax(maxi) s:SetDecimals(dec)
        s:SetValue(cle and r[cle] or fn())
        s.OnValueChanged = function(_, v)
            if cle then r[cle] = v else fn(v) end
        end
        y = y + 32
        return s
    end
    curseur("Avant", "avant", -4, 4, 2)
    curseur("Gauche", "gauche", -3, 3, 2)
    curseur("Haut", "haut", -4, 4, 2)
    curseur("Inclinaison", "tangage", -30, 30, 1)
    curseur("Taille", "echelle", 0.7, 1.4, 2)
    curseur("Vue : angle", nil, -180, 180, 0, function(v) if v then vueAngle = v end return vueAngle end)
    curseur("Vue : distance", nil, 12, 80, 0, function(v) if v then vueDist = v end return vueDist end)

    local cb = vgui.Create("DCheckBoxLabel", fenetre)
    cb:SetPos(14, y + 4) cb:SetText("Sangles visibles (décocher pour un modèle casqué)")
    cb:SetValue(r.sangles ~= false)
    cb.OnChange = function(_, v) r.sangles = v end
    y = y + 32

    local copier = vgui.Create("DButton", fenetre)
    copier:SetPos(12, y + 8) copier:SetSize(196, 34)
    copier:SetText("Copier la ligne de config")
    habiller(copier, true)
    copier.DoClick = function()
        local l = ligne(mdl, r)
        SetClipboardText(l)
        print("[lp_masque] " .. l)
        notification.AddLegacy("Ligne copiée (aussi dans la console)", NOTIFY_GENERIC, 4)
    end
    local reset = vgui.Create("DButton", fenetre)
    reset:SetPos(212, y + 8) reset:SetSize(196, 34)
    reset:SetText("Revenir à la config")
    habiller(reset, false)
    reset.DoClick = function()
        fenetre:Remove()
        timer.Simple(0, function() RunConsoleCommand("lp_masque_reglage") end)
    end
end)

