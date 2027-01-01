-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/cl_vigipirate.lua
--[[-------------------------------------------------------------------------
    lp_police : plan Vigipirate (client) — 1.13.0
    - début : sirène + carillon + annonce vocale (sound.PlayFile, non spatialisé), grand panneau 14 s, message de chat ;
    - pendant le plan : pastille discrète en haut de l'écran (temps restant) + rappel dans le chat toutes les 3 min ;
    - fin : annonce courte, message de chat ;
    - page « Vigipirate » de la tablette (commissaires et RAID en service) : déclencher / lever, avec confirmation.
    Volume personnel : lp_vigipirate_volume 0-1.
---------------------------------------------------------------------------]]
local H = LPHud
if not H then return end
local U = LPPolice.UI
local C, S = U.C, U.S
local CV = LPPolice.Config.Vigipirate

local cvVolume = CreateClientConVar("lp_vigipirate_volume", "1", true, false, "Volume de la sirène et de l'annonce Vigipirate (0-1)", 0, 1)

local V = { grandJusqua = 0, prochainRappel = 0, vu = false }
LPPolice.VigipirateUI = V

local ROUGE_V = { 200, 30, 40 }

local function restant() return LPPolice.VigipirateRestant() end
local function mmss(s) s = math.max(0, math.floor(s)) return string.format("%d:%02d", math.floor(s / 60), s % 60) end

---------------------------------------------------------------- sons
local flux
local function jouer(chemin)
    if IsValid(flux) then flux:Stop() end
    sound.PlayFile(chemin, "noplay", function(st)
        if not IsValid(st) then return end
        flux = st
        st:SetVolume(math.Clamp((CV.Volume or 1) * cvVolume:GetFloat(), 0, 1))
        st:Play()
    end)
end

local function chat_(...)
    chat.AddText(Color(ROUGE_V[1] + 40, ROUGE_V[2] + 40, ROUGE_V[3] + 40), "[Vigipirate] ", Color(243, 239, 227), ...)
end
local function rappelChat()
    local r = restant()
    if not r then return end
    chat_("Plan Vigipirate en cours : " .. string.lower(table.concat(CV.Consignes, " · ")) .. ". Fin dans " .. math.max(1, math.ceil(r / 60)) .. " min.")
end

net.Receive("LPPolice.VigipirateEvt", function()
    local t = net.ReadUInt(2)
    net.ReadString()
    if t == 1 then
        V.grandJusqua = RealTime() + 14
        V.prochainRappel = RealTime() + (CV.Rappel or 180)
        V.vu = true
        jouer(CV.Sons.Debut)
        chat_("PLAN VIGIPIRATE DÉCLENCHÉ pour " .. math.floor(CV.Duree / 60) .. " minutes. " .. table.concat(CV.Consignes, ". ") .. ".")
    else
        V.grandJusqua, V.vu = 0, false
        jouer(CV.Sons.Fin)
        chat_("Le plan Vigipirate est levé. Merci de votre vigilance.")
    end
end)

---------------------------------------------------------------- affichage
hook.Add("HUDPaint", "LPPolice.Vigipirate", function()
    local r = restant()
    if not r then return end
    local P, LH = U.P, U.LH
    local W = ScrW()
    if not V.vu then                                    -- arrivé pendant le plan : un rappel
        V.vu = true
        V.prochainRappel = RealTime() + (CV.Rappel or 180)
        rappelChat()
    elseif RealTime() >= V.prochainRappel then
        V.prochainRappel = RealTime() + (CV.Rappel or 180)
        rappelChat()
    end
    local haut = (LPReboot and LPReboot.BandeauBas and LPReboot.BandeauBas > 0) and (LPReboot.BandeauBas + S(10)) or S(22)
    local file = H.HautY ~= nil                          -- 1.14.5 : file commune en haut au centre (lp_hud 2.3.11)

    if RealTime() < V.grandJusqua then
        -- grand panneau d'annonce (14 s)
        local t = V.grandJusqua - RealTime()
        local a = math.Clamp(math.min(14 - t, t) / 0.4, 0, 1) * 255
        local w, h = S(760), S(196)
        local x, y = (W - w) / 2, file and H.HautY("vigipirate", h, 20) or haut
        local disposition = LPHud and LPHud.Disposition
        if disposition then disposition.Debut("vigipirate", x, y, w, h, 0.5, 0) end
        H.Boite(x, y, w, h, S(18), { 11, 20, 40 }, a)
        H.Boite(x, y, w, S(60), S(18), ROUGE_V, a)
        H.Rect(x, y + S(42), w, S(18), ROUGE_V, a)
        local pulse = 0.6 + 0.4 * math.abs(math.sin(RealTime() * 4))
        H.Icone("siren", x + S(36), y + S(30), S(20), C.Blanc, a * pulse)
        H.Texte("PLAN VIGIPIRATE", P.Grand, x + S(64), y + (S(60) - LH.Grand) / 2, C.Blanc, a)
        H.Texte(mmss(r), P.Grand, x + w - S(24), y + (S(60) - LH.Grand) / 2, C.Blanc, a, 2)
        H.Texte("Urgence attentat · déclenché par " .. GetGlobal2String("LPVigi_Par", "la direction"), P.Moyen, x + S(28), y + S(76), C.Texte, a)
        for i, c in ipairs(CV.Consignes) do
            local yy = y + S(76) + LH.Moyen + S(14) + (i - 1) * (LH.Texte + S(10))
            H.Rond(x + S(34), yy + LH.Texte / 2, S(3), { 243, 163, 166 }, a)
            H.Texte(c, P.Texte, x + S(48), yy, C.Gris, a)
        end
        if disposition then disposition.Fin() end
        return
    end

    -- pastille discrète
    local txt = "Plan Vigipirate · " .. mmss(r)
    local w = H.Largeur(txt, P.Gras) + S(48)
    local h = S(34)
    local x, y = (W - w) / 2, file and H.HautY("vigipirate", h, 20) or haut
    local disposition = LPHud and LPHud.Disposition
    if disposition then disposition.Debut("vigipirate", x, y, w, h, 0.5, 0) end
    H.Boite(x - 1, y - 1, w + 2, h + 2, h / 2 + 1, { 70, 26, 32 }, 235)
    H.Boite(x, y, w, h, h / 2, { 24, 18, 24 }, 235)
    H.Rond(x + S(18), y + h / 2, S(5), ROUGE_V, 140 + 115 * math.abs(math.sin(RealTime() * 2.5)))
    H.Texte(txt, P.Gras, x + S(32), y + (h - LH.Gras) / 2, C.Texte, 255)
    if disposition then disposition.Fin() end
end)

---------------------------------------------------------------- page de la tablette
local function envoyer(action)
    net.Start("LPPolice.Vigipirate")
        net.WriteUInt(action, 1)
    net.SendToServer()
end

local function pageVigipirate(p)
    local T = LPPolice.TabletteUI
    local O = T.Outils
    local P, LH = U.P, U.LH
    O.entete(p, "Plan Vigipirate", "Commissaires et RAID · sirène et annonce dans toute la ville · " .. math.floor(CV.Duree / 60) .. " min")
    local W = p:GetWide()
    p.Paint = function(self, w)
        self.PaintEntete(w)
        local r = restant()
        local att = math.max(0, GetGlobal2Float("LPVigi_Prochain", 0) - CurTime())
        O.carte(0, S(58), W, S(150), 255)
        if r then
            local pulse = 0.5 + 0.5 * math.abs(math.sin(RealTime() * 3))
            H.Rond(S(40), S(104), S(20), ROUGE_V, 60 + 120 * pulse)
            H.Icone("siren", S(40), S(104), S(18), C.Blanc)
            H.Texte("PLAN EN COURS", P.Sur, S(76), S(80), C.RougeC)
            H.Texte(mmss(r), P.Ecran, S(76), S(80) + U.LH.Sur + S(2), C.Texte)
            H.Texte("Déclenché par " .. GetGlobal2String("LPVigi_Par", "la direction"), P.Petit, S(76), S(80) + U.LH.Sur + S(6) + LH.Ecran, C.Gris)
        else
            H.Rond(S(40), S(104), S(20), C.Champ)
            H.Icone("siren", S(40), S(104), S(18), C.Doux)
            H.Texte("AUCUN PLAN EN COURS", P.Sur, S(76), S(80), C.Doux)
            H.Texte(att > 0 and ("Prochain plan possible dans " .. math.ceil(att / 60) .. " min") or "Prêt à être déclenché", P.Moyen,
                S(76), S(80) + U.LH.Sur + S(4), att > 0 and C.Ambre or C.Texte)
        end
        H.Texte("EFFET", P.Sur, 0, S(232), C.Doux)
        local lignes = {
            "Sirène, carillon et annonce vocale chez tous les joueurs, grand message à l'écran.",
            "Rappel discret à l'écran et dans le chat toutes les " .. math.floor((CV.Rappel or 180) / 60) .. " min jusqu'à la fin.",
            "Consignes annoncées : " .. string.lower(table.concat(CV.Consignes, " · ")) .. ".",
            "Durée " .. math.floor(CV.Duree / 60) .. " min · " .. math.floor(CV.Delai / 60) .. " min d'attente avant le plan suivant · action tracée.",
        }
        for i, l in ipairs(lignes) do H.Texte(l, P.Texte, 0, S(256) + (i - 1) * (LH.Texte + S(8)), C.Gris) end
    end

    local b = U.Bouton(p, "", "danger")
    b:SetPos(W - S(300) - S(24), S(58) + (S(150) - S(46)) / 2)
    b:SetSize(S(300), S(46))
    b.confirmer = 0
    b.Think = function(self)
        local actif = restant() ~= nil
        local att = math.max(0, GetGlobal2Float("LPVigi_Prochain", 0) - CurTime())
        local conf = RealTime() < self.confirmer
        self.style = actif and "neutre" or "danger"
        if actif then
            self.texte = conf and "Confirmer : lever le plan" or "Lever le plan"
            self:SetActif(true)
        else
            self.texte = conf and "Confirmer le déclenchement" or "Déclencher le plan Vigipirate"
            self:SetActif(att <= 0)
        end
    end
    b.DoClick = function(self)
        if not self.actif then return end
        surface.PlaySound("ui/buttonclick.wav")
        if RealTime() < self.confirmer then
            self.confirmer = 0
            envoyer(restant() and 0 or 1)
        else
            self.confirmer = RealTime() + 5
        end
    end
end

if LPPolice.TabletteUI and LPPolice.TabletteUI.Constructeurs then
    LPPolice.TabletteUI.Constructeurs.vigipirate = pageVigipirate
end

