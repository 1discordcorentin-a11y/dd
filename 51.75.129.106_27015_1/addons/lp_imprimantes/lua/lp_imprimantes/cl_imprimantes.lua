-- oink.industries
-- lua source: addons/lp_imprimantes/lua/lp_imprimantes/cl_imprimantes.lua
--[[-------------------------------------------------------------------------
    lp_imprimantes : client
    L'addon redessine, à chaque image et pour chaque imprimante, deux textures 1024 × 512 (même de loin) et en crée de
    nouvelles à chaque imprimante sans jamais les libérer ; il affiche aussi le vrai pseudo du propriétaire à l'arrière.
    Remplacement : écran dessiné directement (sans texture intermédiaire), seulement à moins de DistanceEcran, aux couleurs
    du serveur ; plus d'étiquette de propriétaire ; message d'argent récupéré en français.
---------------------------------------------------------------------------]]
local I = LPImp
local cfg = I.Config

local function polices()
    local f = (LPHud and LPHud.Config and LPHud.Config.Polices) or {}
    local function police(nom, poids, taille)
        surface.CreateFont(nom, { font = f[poids] or "Roboto", size = taille, weight = poids, extended = true, antialias = true })
    end
    police("LPImpEcranPetit", 700, 44)
    police("LPImpEcranMoyen", 800, 60)
    police("LPImpEcranGrand", 800, 120)
end
polices()

local FOND, CARTE, BORD = Color(11, 20, 40), Color(19, 30, 54), Color(34, 48, 77)
local IVOIRE, GRIS, ROUGE, VERT = Color(243, 239, 227), Color(155, 164, 185), Color(229, 72, 77), Color(70, 190, 110)
local W, H = 985, 400

local function argent(n)
    local s = tostring(math.floor(n or 0))
    s = string.reverse((string.gsub(string.reverse(s), "(%d%d%d)", "%1 ")))
    return string.Trim(s) .. " €"
end

local function barre(x, y, w, titre, valeur, p, couleur)
    draw.SimpleText(titre, "LPImpEcranPetit", x, y, GRIS)
    draw.SimpleText(valeur, "LPImpEcranPetit", x + w, y, IVOIRE, TEXT_ALIGN_RIGHT)
    draw.RoundedBox(8, x, y + 54, w, 16, BORD)
    if p > 0 then draw.RoundedBox(8, x, y + 54, math.max(16, w * math.Clamp(p, 0, 1)), 16, couleur) end
end

local function ecran(self)
    local m = I.Modele(self:GetTier()) or cfg.Modeles[1]
    local acc = Color(m.couleur[1], m.couleur[2], m.couleur[3])
    draw.RoundedBox(28, 0, 0, W, H, FOND)
    draw.RoundedBox(28, 0, 0, 14, H, acc)
    if self:GetExploding() then
        draw.SimpleText("SURCHAUFFE", "LPImpEcranGrand", W / 2, H / 2, ROUGE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        return
    end
    local maxM = self.MaxMoney or m.Max
    local plein = self:GetMoney() >= maxM
    local etat, ce = "EN MARCHE", VERT
    if self:GetInk() <= 0 then etat, ce = "ENCRE VIDE", ROUGE
    elseif plein then etat, ce = "PLEINE", acc
    elseif self:GetDurability() <= 30 then etat, ce = "SURCHAUFFE", ROUGE end
    draw.SimpleText(string.upper(m.nom), "LPImpEcranPetit", 44, 30, acc)
    surface.SetFont("LPImpEcranPetit")
    local tw = surface.GetTextSize(etat) + 50
    draw.RoundedBox(24, W - 40 - tw, 24, tw, 54, CARTE)
    draw.SimpleText(etat, "LPImpEcranPetit", W - 40 - tw / 2, 51, ce, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(argent(self:GetMoney()), "LPImpEcranGrand", 44, 80, IVOIRE)
    -- 1.0.1 : temps avant la prochaine impression
    if self:GetInk() > 0 and not plein then
        local s = math.max(0, math.ceil(self:GetNextPrint() - CurTime()))
        draw.SimpleText(string.format("+%s dans %d:%02d", argent(self.PrintAmount or m.Montant), math.floor(s / 60), s % 60),
            "LPImpEcranPetit", W - 40, 150, GRIS, TEXT_ALIGN_RIGHT)
    end
    local bw = (W - 44 * 2 - 40 * 2) / 3
    barre(44, 262, bw, "Argent", math.floor(100 * self:GetMoney() / math.max(1, maxM)) .. " %", self:GetMoney() / math.max(1, maxM), acc)
    barre(44 + bw + 40, 262, bw, "Encre", self:GetInk() .. " / " .. self:GetMaxInk(), self:GetInk() / math.max(1, self:GetMaxInk()), IVOIRE)
    barre(44 + (bw + 40) * 2, 262, bw, "État", self:GetDurability() .. " %", self:GetDurability() / 100,
        self:GetDurability() > 50 and VERT or ROUGE)
end

local function remplacer()
    local st = scripted_ents.GetStored(I.CLASSE)
    if not st or not st.t then return false end
    local ENT = st.t
    if ENT.LPImpRemplace then return true end
    ENT.LPImpRemplace = true

    function ENT:DrawTranslucent()
        self:DrawModel()
        if EyePos():DistToSqr(self:GetPos()) > cfg.DistanceEcran ^ 2 then return end
        if not self.GetTier then return end
        -- écran avant (mêmes repères que l'addon)
        local pos, ang = self:GetPos(), self:GetAngles()
        ang:RotateAroundAxis(ang:Forward(), 90)
        ang:RotateAroundAxis(ang:Right(), -90)
        pos = pos + ang:Up() * 9.3 + ang:Forward() * -13.45 + ang:Right() * -7
        cam.Start3D2D(pos, ang, 0.0165)
            ecran(self)
        cam.End3D2D()
        -- écran du dessus
        pos, ang = self:GetPos(), self:GetAngles()
        ang:RotateAroundAxis(ang:Up(), 90)
        pos = pos + ang:Up() * 9.05 + ang:Forward() * -13.75 + ang:Right() * -6.33
        cam.Start3D2D(pos, ang, 0.0165)
            ecran(self)
        cam.End3D2D()
    end
    return true
end

local function nettoyer()
    -- panneau HTML invisible de l'addon (logo), créé au chargement et gardé en permanence : inutile ici
    if elegant_printers and IsValid(elegant_printers.LogoPanel) then elegant_printers.LogoPanel:Remove() end
    net.Receive("elegant_printers_receivemoney", function()
        net.ReadEntity()
        local n = net.ReadInt(32)
        surface.PlaySound("elegant_printers/money_pickup.wav")
        if LPHud and LPHud.Notifier then LPHud.Notifier("Tu récupères " .. argent(n) .. ".", 0, 4)
        else chat.AddText(IVOIRE, "Tu récupères " .. argent(n) .. ".") end
    end)
    net.Receive("elegant_printers_event_announce", function()
        local mult, duree = net.ReadFloat(), net.ReadFloat()
        local t = "Événement : les imprimantes produisent " .. math.Round((mult - 1) * 100) .. " % de plus pendant " .. math.Round(duree / 60) .. " min."
        if LPHud and LPHud.Notifier then LPHud.Notifier(t, 0, 8) else chat.AddText(IVOIRE, t) end
    end)
end

if not remplacer() then hook.Add("Initialize", "LPImp.Client", function() timer.Simple(0, remplacer) end) end
hook.Add("Initialize", "LPImp.ClientNettoyer", function() timer.Simple(0.1, nettoyer) end)

