-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/cl_stationnement.lua
--[[-------------------------------------------------------------------------
    lp_police : contraventions de stationnement (client) — 1.19.0 (19/12)
    - Fenêtre de l'agent : barème de stationnement (un motif), précisions, « Poser l'avis ».
    - Fenêtre du conducteur (en essayant d'entrer dans un véhicule verbalisé) : motif, montant, Payer / Plus tard.
    - Avis de contravention dessiné au-dessus du véhicule (visible de tous à moins de Stationnement.Affichage).
---------------------------------------------------------------------------]]
local H = LPHud
if not H then return end
local U = LPPolice.UI
local C = U.C
local S = U.S
local St = LPPolice.Stationnement
local SC = LPPolice.Config.Stationnement

local function proche(v, marge)
    local me = LocalPlayer()
    return IsValid(v) and IsValid(me) and me:GetPos():DistToSqr(v:GetPos()) < (SC.Distance + (marge or 150)) ^ 2
end

---------------------------------------------------------------- fenêtre de l'agent
net.Receive("LPPolice.StatOuvrir", function()
    local v = net.ReadEntity()
    if not IsValid(v) or not LPPolice.EstAgent(LocalPlayer()) then return end
    local P, LH = U.P, U.LH
    local choix = 0
    local bareme = St.Bareme
    local pad = S(24)
    local hLigne = S(52)
    local voile, f = U.Ouvrir(S(620), S(150) + (#bareme) * (hLigne + S(8)) + S(110), {
        garder = function() return proche(v, 250) and LPPolice.EstAgent(LocalPlayer()) end,
    })
    local W, Ht = f:GetWide(), f:GetTall()
    f.Paint = function(_, w, h)
        H.BoiteBord(0, 0, w, h, S(22), C.Fond, C.Bord)
        H.Texte("Avis de contravention", P.Titre, pad, pad, C.Texte)
        H.Texte(St.NomVehicule(v) .. " · Véhicule bloqué jusqu’au paiement de l’avis", P.Petit, pad, pad + LH.Titre + S(2), C.Gris)
    end
    local y = S(90)
    for i, m in ipairs(bareme) do
        local montant = St.Montant(m)
        local b = vgui.Create("DButton", f)
        b:SetText("")
        b:SetPos(pad, y)
        b:SetSize(W - pad * 2, hLigne)
        b.survol = 0
        b.Paint = function(self, w, h)
            self.survol = U.Approche(self.survol, self:IsHovered() and 1 or 0, 14)
            local actif = choix == i
            H.BoiteBord(0, 0, w, h, S(14), actif and C.AmbreF or H.Melange(C.Carte, C.Survol, self.survol), actif and C.Ambre or C.Bord)
            H.Rond(S(24), h / 2, S(8), actif and C.Ambre or C.Bord)
            if actif then H.Rond(S(24), h / 2, S(4), C.Fond) end
            H.Texte(H.Couper(m.nom, P.Texte, w - S(170)), P.Texte, S(44), (h - LH.Texte) / 2, C.Texte)
            H.Texte(H.Argent(montant), P.Moyen, w - S(18), (h - LH.Moyen) / 2, actif and C.Ambre or C.Gris, 255, 2)
        end
        b.DoClick = function() choix = i surface.PlaySound("ui/buttonclick.wav") end
        y = y + hLigne + S(8)
    end
    local precisions = U.Champ(f, "Précisions (lieu, circonstances)…")
    precisions:SetPos(pad, y + S(4))
    precisions:SetSize(W - pad * 2, S(40))
    local bw = (W - pad * 2 - S(12)) / 2
    local annuler = U.Bouton(f, "Annuler", "neutre", function() voile:Fermer() end)
    annuler:SetPos(pad, Ht - pad - S(44)) annuler:SetSize(bw, S(44))
    local poser = U.Bouton(f, "Poser l'avis", "primaire", function()
        if choix == 0 then return end
        net.Start("LPPolice.StatVerbaliser")
        net.WriteEntity(v)
        net.WriteUInt(choix, 4)
        net.WriteString(string.sub(precisions:GetValue() or "", 1, 240))
        net.SendToServer()
        voile:Fermer()
    end)
    poser:SetPos(pad + bw + S(12), Ht - pad - S(44)) poser:SetSize(bw, S(44))
    poser.Think = function(self) self:SetActif(choix > 0) end
end)

---------------------------------------------------------------- fenêtre du conducteur
local ouverte
net.Receive("LPPolice.StatPayer", function()
    local v = net.ReadEntity()
    local montant = net.ReadUInt(20)
    local motif = net.ReadString()
    if not IsValid(v) or IsValid(ouverte) then return end
    local P, LH = U.P, U.LH
    local pad = S(24)
    local voile, f = U.Ouvrir(S(480), S(300), {
        garder = function() return proche(v, 250) and St.Verbalise(v) end,
    })
    ouverte = voile
    local W, Ht = f:GetWide(), f:GetTall()
    f.Paint = function(_, w, h)
        H.BoiteBord(0, 0, w, h, S(22), C.Fond, C.Bord)
        H.Boite(pad, pad, S(6), S(48), S(3), C.Ambre)
        H.Texte("Véhicule verbalisé", P.Titre, pad + S(18), pad, C.Texte)
        H.Texte(St.NomVehicule(v) .. " · avis de contravention", P.Petit, pad + S(18), pad + LH.Titre + S(4), C.Gris)
        H.BoiteBord(pad, S(96), w - pad * 2, S(96), S(16), C.Carte, C.Bord)
        H.Texte("MOTIF", P.Label, pad + S(16), S(108), C.Doux)
        local lignes = H.Lignes(motif, P.Texte, w - pad * 2 - S(170), 2)
        for i, l in ipairs(lignes) do H.Texte(l, P.Texte, pad + S(16), S(108) + LH.Label + S(4) + (i - 1) * (LH.Texte + S(2)), C.Texte) end
        H.Texte("À PAYER", P.Label, w - pad - S(16), S(108), C.Doux, 255, 2)
        H.Texte(H.Argent(montant), P.Grand, w - pad - S(16), S(108) + LH.Label + S(4), C.Ambre, 255, 2)
        H.Texte("Payable par n'importe qui sur place · poche puis banque.", P.Petit, w / 2, S(204), C.Gris, 255, 1)
    end
    local bw = (W - pad * 2 - S(12)) / 2
    local plusTard = U.Bouton(f, "Plus tard", "neutre", function() voile:Fermer() end)
    plusTard:SetPos(pad, Ht - pad - S(44)) plusTard:SetSize(bw, S(44))
    local payer = U.Bouton(f, "Payer " .. H.Argent(montant), "succes", function()
        net.Start("LPPolice.StatPaiement")
        net.WriteEntity(v)
        net.SendToServer()
        voile:Fermer()
    end)
    payer:SetPos(pad + bw + S(12), Ht - pad - S(44)) payer:SetSize(bw, S(44))
end)

---------------------------------------------------------------- avis au-dessus des véhicules verbalisés
local avis = {}
timer.Create("LPPolice.StatAvis", 1, 0, function()
    local me = LocalPlayer()
    for k in pairs(avis) do avis[k] = nil end
    if not IsValid(me) then return end
    for _, e in ipairs(ents.FindInSphere(me:GetPos(), SC.Affichage)) do
        if e.IsGlideVehicle and e:GetNW2Int("LPStat", 0) > 0 then avis[#avis + 1] = e end
    end
end)

local polT, polM
-- polices fixes (3D2D : pas d'échelle d'écran), même famille que le HUD
local function polices()
    local fam = (H.Config and H.Config.Polices) or {}
    surface.CreateFont("LPPolice.StatAvisT", { font = fam[800] or "Roboto", size = 34, weight = 800, extended = true, antialias = true })
    surface.CreateFont("LPPolice.StatAvisM", { font = fam[600] or "Roboto", size = 22, weight = 600, extended = true, antialias = true })
    polT, polM = "LPPolice.StatAvisT", "LPPolice.StatAvisM"
end
hook.Add("PostDrawTranslucentRenderables", "LPPolice.StatAvis", function(prof, ciel)
    if ciel or prof or #avis == 0 then return end
    if not polT then polices() end
    local eye = EyePos()
    for _, v in ipairs(avis) do
        if IsValid(v) and v:GetNW2Int("LPStat", 0) > 0 then
            local mx = v:OBBMaxs()
            local pos = v:LocalToWorld(Vector(v:OBBCenter().x, v:OBBCenter().y, mx.z + 14))
            local d = eye:Distance(pos)
            local a = math.Clamp((SC.Affichage - d) / 200, 0, 1) * 255
            if a > 1 then
                local ang = (eye - pos):Angle()
                ang = Angle(0, ang.y + 90, 90)
                cam.Start3D2D(pos, ang, 0.09)
                    local w, h = 420, 132
                    H.Boite(-w / 2, -h / 2, w, h, 10, { 250, 246, 232 }, a)
                    H.Boite(-w / 2, -h / 2, w, 34, 10, { 235, 160, 60 }, a)
                    H.Boite(-w / 2, -h / 2 + 24, w, 10, 0, { 235, 160, 60 }, a)
                    H.Texte("AVIS DE CONTRAVENTION", polM, 0, -h / 2 + 5, { 30, 24, 14 }, a, 1)
                    H.Texte(H.Argent(v:GetNW2Int("LPStat", 0)), polT, 0, -h / 2 + 42, { 30, 24, 14 }, a, 1)
                    H.Texte(H.Couper(v:GetNW2String("LPStatMotif", ""), polM, w - 30), polM, 0, -h / 2 + 86, { 90, 80, 60 }, a, 1)
                cam.End3D2D()
            end
        end
    end
end)

