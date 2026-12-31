-- oink.industries
-- lua source: addons/lp_secours/lua/lp_secours/cl_secours.lua
--[[-------------------------------------------------------------------------
    lp_secours : interface (client)
    - écran de coma Liberty Paris (remplace la fenêtre bleue de l'addon) ;
    - état de santé (hémorragie, poison, arrêt cardiaque, morphine, fracture) en pastilles discrètes ;
    - notifications de l'addon affichées par lp_hud ;
    - performances : plus d'icônes de tous les corps de la carte à travers les murs pour les soignants
      (recherche de toutes les entités à chaque image) ; terminal médical dessiné en 3D seulement de près.
---------------------------------------------------------------------------]]
local H = LPHud
local cfg = LPSecours.Config

local function retirer()
    hook.Remove("HUDPaint", "HUDPaint.MedicMod")
    hook.Remove("HUDPaint", "MedicMod.HUDNotifications")
    if LPSecours.Actif() then
        net.Receive("MedicMod:NotifyPlayer", function()
            local msg, duree = net.ReadString(), net.ReadInt(32)
            if H and H.Notifier then H.Notifier(msg, 0, math.Clamp(duree, 2, 12)) else chat.AddText(msg) end
        end)
        local term = scripted_ents.GetStored("terminal_medicmod")
        if term and term.t and not term.t.LPSecours then
            term.t.LPSecours = true
            local orig = term.t.Draw
            local d2 = cfg.DistanceTerminal ^ 2
            term.t.Draw = function(self, ...)
                if EyePos():DistToSqr(self:GetPos()) > d2 then return self:DrawModel() end
                return orig(self, ...)
            end
        end
    end
end
hook.Add("Initialize", "LPSecours.Client", function() timer.Simple(1, retirer) end)
hook.Add("InitPostEntity", "LPSecours.Client", retirer)

if not H then return end

local function S(v) return H.S(v) end
local P = {}
local function polices()
    P.Titre = H.Police("SecTitre", 800, 30)
    P.Texte = H.Police("SecTexte", 600, 15)
    P.Gras = H.Police("SecGras", 700, 14)
    P.Petit = H.Police("SecPetit", 600, 12)
end
polices()
hook.Add("LPHud_Echelle", "LPSecours.UI", polices)

local FOND, BORD, TEXTE, GRIS, ROUGE, AMBRE, VERT = { 11, 20, 40 }, { 34, 48, 77 }, { 243, 239, 227 }, { 155, 164, 185 }, { 222, 74, 60 }, { 236, 186, 92 }, { 120, 210, 150 }

---------------------------------------------------------------- écran de coma
local debutComa, maintienDebut, echeance, debutAttente
local PISTE = { 54, 68, 96 }
local function jauge(x, y, largeur, progression, couleur, alpha)
    local hauteur = S(8)
    H.Boite(x, y, largeur, hauteur, hauteur / 2, PISTE, alpha)
    H.Boite(x, y, largeur * math.Clamp(progression, 0, 1), hauteur, hauteur / 2, couleur, alpha)
end
-- 1.2.0 : nom de la touche de réapparition (celle liée à l'action, ex. « R » pour +reload)
local ACTIONS = { [IN_RELOAD] = "+reload", [IN_USE] = "+use", [IN_ATTACK2] = "+attack2", [IN_JUMP] = "+jump", [IN_ATTACK] = "+attack" }
local function nomTouche()
    local a = ACTIONS[cfg.Coma.Touche or IN_RELOAD]
    local b = a and input.LookupBinding(a, true)
    return b and string.upper(b) or "R"
end
hook.Add("HUDPaint", "LPSecours.Coma", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    if lp:Alive() or not LPSecours.Actif() then
        debutComa, maintienDebut, echeance, debutAttente = nil, nil, nil, nil
        return
    end
    debutComa = debutComa or RealTime()
    local apparition = math.Clamp((RealTime() - debutComa) / 1.2, 0, 1)
    local sec = MedicMod and MedicMod.seconds
    local maintenant = CurTime()
    -- Même horloge pour le texte et la barre, dès la première image du décompte.
    if sec ~= echeance then
        echeance, debutAttente, maintienDebut = sec, maintenant, nil
    end
    local attente = sec and sec > maintenant
    -- voile sombre qui respire
    local pouls = 0.5 + 0.5 * math.sin(RealTime() * 1.6)
    surface.SetDrawColor(10, 4, 6, (150 + 40 * pouls) * apparition)
    surface.DrawRect(0, 0, ScrW(), ScrH())

    local w, h = S(460), S(150)
    local x, y = (ScrW() - w) / 2, ScrH() * 0.62
    local a = 255 * apparition
    H.BoiteBord(x, y, w, h, S(20), FOND, BORD, 235 * apparition)
    H.Texte("Inconscient", P.Titre, x + w / 2, y + S(20), TEXTE, a, 1)
    local ligne, couleur
    if sec == -1 then
        ligne, couleur = "Quelqu'un te prodigue un massage cardiaque…", VERT
    elseif attente then
        local r = math.ceil(sec - maintenant)
        ligne, couleur = string.format("Réapparition possible dans %d:%02d", math.floor(r / 60), r % 60), GRIS
    elseif cfg.Coma.Touche == false then
        ligne, couleur = "Clique pour réapparaître", TEXTE
    else
        ligne, couleur = "Maintiens " .. nomTouche() .. " pour réapparaître", TEXTE
    end
    H.Texte(ligne, P.Texte, x + w / 2, y + S(64), couleur, a, 1)
    H.Texte("Un témoin peut appeler le 18 : les pompiers peuvent te réanimer.", P.Petit, x + w / 2, y + S(96), GRIS, a, 1)
    local bx, by, largeur = x + S(30), y + h - S(24), w - S(60)
    if attente then
        jauge(bx, by, largeur, (maintenant - debutAttente) / (sec - debutAttente), ROUGE, a)
    elseif sec ~= -1 and cfg.Coma.Touche ~= false then
        if lp:KeyDown(cfg.Coma.Touche or IN_RELOAD) then
            maintienDebut = maintienDebut or maintenant
        else
            maintienDebut = nil
        end
        local maintien = maintienDebut and (maintenant - maintienDebut) / (cfg.Coma.Maintien or 1.5) or 0
        jauge(bx, by, largeur, maintien, VERT, a)
    end
end)

---------------------------------------------------------------- état de santé (pastilles à gauche, au milieu)
local ETATS = {
    { "IsBleeding", "Hémorragie", ROUGE },
    { "IsPoisoned", "Empoisonné", { 150, 210, 140 } },
    { "GetHeartAttack", "Arrêt cardiaque", ROUGE },
    { "IsMorphine", "Morphine", { 175, 200, 246 } },
    { "IsFractured", "Fracture", AMBRE },
}
hook.Add("HUDPaint", "LPSecours.Etats", function()
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() or not LPSecours.Actif() then return end
    local y = ScrH() * 0.42
    local actifs, largeur = {}, 0
    for _, e in ipairs(ETATS) do
        local f = lp[e[1]]
        if f and f(lp) then
            local w = H.Largeur(e[2], P.Gras) + S(40)
            actifs[#actifs+1] = {et = e, w = w}
            largeur = math.max(largeur,w)
        end
    end
    if #actifs == 0 then return end
    local hh, ecart = S(30), S(6)
    if H.Disposition then H.Disposition.Debut("sante", S(24), y, largeur, #actifs*(hh+ecart)-ecart, 0, 0) end
    local pulse = 0.65 + 0.35 * math.sin(RealTime() * 4)
    for _, ligne in ipairs(actifs) do
        local e = ligne.et
        H.BoiteBord(S(24), y, ligne.w, hh, hh / 2, FOND, BORD, 225)
        H.Rond(S(24) + S(16), y + hh / 2, S(5), e[3], 255 * pulse)
        H.Texte(e[2], P.Gras, S(24) + S(28), y + (hh - H.Hauteur(P.Gras)) / 2, TEXTE)
        y = y + hh + ecart
    end
    if H.Disposition then H.Disposition.Fin() end
end)

