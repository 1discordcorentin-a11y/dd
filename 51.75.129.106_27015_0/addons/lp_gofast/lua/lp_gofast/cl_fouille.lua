-- oink.industries
-- lua source: addons/lp_gofast/lua/lp_gofast/cl_fouille.lua
--[[-------------------------------------------------------------------------
    lp_gofast : fouille du véhicule par la police (client) — 3.1.0 (17/12/2026)
    Le serveur envoie LPGoFast.Fouille (véhicule, nombre de blocs) quand un agent ouvre le coffre de la voiture
    du go-fast (E sur la voiture presque arrêtée, ou R au coffre). La fenêtre MONTRE la drogue (modèles 3D des blocs) ;
    « Saisir » envoie LPGoFast.Saisir : le serveur revérifie l'agent, la distance et la vitesse.
---------------------------------------------------------------------------]]
local G = LPGoFast
local H = LPHud
if not H then return end
local S = H.S
local C, P, L = G.C, G.P, G.L
local cfg = G.Config

local fenetre
local function fermer() if IsValid(fenetre) then fenetre:Remove() end fenetre = nil end

local function bouton(parent, texte, principal, fn)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.survol = 0
    function b:Paint(w, h)
        self.survol = H.Lisser(self.survol, self:IsHovered() and 1 or 0, 14)
        local fond = principal and H.Melange(C.Rouge, C.Ivoire, self.survol * 0.25) or H.Melange(C.Carte, C.Bord, self.survol)
        H.Boite(0, 0, w, h, S(10), fond, 255)
        H.Texte(texte, P.Bouton, w / 2, (h - L.Bouton) / 2, C.Ivoire, 255, 1)
        return true
    end
    b.DoClick = function() surface.PlaySound("ui/buttonclick.wav") fn() end
    return b
end

net.Receive("LPGoFast.Fouille", function()
    local v = net.ReadEntity()
    local n = net.ReadUInt(8)
    fermer()
    if not IsValid(v) or n <= 0 then return end
    local w, h = S(420), S(330)
    local p = vgui.Create("EditablePanel")
    fenetre = p
    p:SetSize(w, h)
    p:Center()
    p:MakePopup()
    p:SetKeyboardInputEnabled(false)
    p.t0 = RealTime()
    function p:Think()
        if input.IsKeyDown(KEY_ESCAPE) then fermer() gui.HideGameUI() return end
        local moi = LocalPlayer()
        if not IsValid(moi) or not moi:Alive() or not IsValid(v) or moi:GetPos():DistToSqr(v:GetPos()) > 400 ^ 2 then fermer() end
    end
    function p:Paint(pw, ph)
        local k = math.Clamp((RealTime() - self.t0) / 0.2, 0, 1)
        local a = 255 * k
        H.BoiteBord(0, 0, pw, ph, S(18), C.Marine, C.Rouge, 245 * k)
        H.Texte("Fouille du coffre", P.Titre, S(24), S(18), C.Ivoire, a)
        H.Texte("Stupéfiants découverts", P.Sous, S(24), S(18) + L.Titre + S(2), C.Rouge, a)
        H.Rect(S(24), S(70), pw - S(48), 1, C.Bord, a)
        H.Texte(n .. " bloc" .. (n > 1 and "s" or "") .. " de résine de cannabis, emballés pour la revente.", P.Texte, S(24), S(236), C.Ivoire, a)
    end
    -- les blocs, en 3D (comme sur la palette)
    local vue = vgui.Create("DModelPanel", p)
    vue:SetPos(S(24), S(80))
    vue:SetSize(w - S(48), S(146))
    vue:SetModel(G.Modele(cfg.ModeleBloc, cfg.ModeleBlocSecours))
    vue:SetFOV(32)
    vue.LayoutEntity = function() end
    local ent = vue:GetEntity()
    if IsValid(ent) then
        local mn, mx = ent:GetRenderBounds()
        local lx, ly, lz = mx.x - mn.x + 1, mx.y - mn.y + 1, mx.z - mn.z
        local cols = math.min(n, 3)
        local rangs = math.ceil(math.min(n, 6) / 3)
        local etages = math.ceil(n / 6)
        local centre = Vector(lx * (cols - 1) / 2, ly * (rangs - 1) / 2, lz * etages / 2)
        local taille = math.max(lx * cols, ly * rangs, lz * etages)
        vue:SetLookAt(centre)
        vue:SetCamPos(centre + Vector(taille * 1.3, taille * 1.1, taille * 0.9))
        function vue:DrawModel()
            local e = self:GetEntity()
            for i = 0, n - 1 do
                local col, rang, etage = i % 3, math.floor(i / 3) % 2, math.floor(i / 6)
                e:SetPos(Vector(col * lx, rang * ly, etage * lz) - Vector(0, 0, mn.z))
                e:SetupBones()
                e:DrawModel()
            end
        end
    end
    local bS = bouton(p, "Saisir la marchandise", true, function()
        net.Start("LPGoFast.Saisir")
        net.WriteEntity(v)
        net.SendToServer()
        fermer()
    end)
    bS:SetPos(S(24), h - S(64)) bS:SetSize((w - S(58)) * 0.62, S(40))
    local bF = bouton(p, "Fermer", false, fermer)
    bF:SetPos(S(24) + (w - S(58)) * 0.62 + S(10), h - S(64)) bF:SetSize((w - S(58)) * 0.38, S(40))
end)

