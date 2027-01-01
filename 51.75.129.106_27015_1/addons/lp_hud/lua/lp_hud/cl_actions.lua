-- oink.industries
-- lua source: addons/lp_hud/lua/lp_hud/cl_actions.lua
--[[-------------------------------------------------------------------------
    LP HUD : actions contextuelles (client)
    Maintenir G en visant une cible → boutons fixes à droite du viseur,
    le curseur apparaît. Clic = action ; relâcher G en survolant un
    bouton joueur = action ; relâcher ailleurs = fermer.
---------------------------------------------------------------------------]]

local H   = LPHud
local cfg = H.Config
local C   = cfg.Couleurs
local A   = H.Actions
local S   = H.S
local floor, max, min = math.floor, math.max, math.min

local P, L = {}, {}
local function polices()
    P.Bouton = H.Police("ActBouton", 600, 13)
    P.Titre  = H.Police("ActTitre", 700, 11)
    P.Aide   = H.Police("ActAide", 600, 11)
    for k, v in pairs(P) do L[k] = H.Hauteur(v) end
end
polices()
hook.Add("LPHud_Echelle", "LPHud.Actions", polices)

local etat = { maintenue = false, cible = nil, liste = {}, panneau = nil }

local function titreCible(ent)
    local typ = A.Type(ent)
    if typ == "joueur" then return "Personne" end
    if ent:GetClass() == "fire" then return "Incendie" end
    if ent.IsDeathRagdoll and ent:IsDeathRagdoll() then return "Personne au sol" end
    if typ == "porte" then
        local t = ent.getKeysTitle and ent:getKeysTitle()
        return (t and t ~= "") and t or "Porte"
    end
    local n = ent.PrintName
    return (n and n ~= "") and language.GetPhrase(n) or "Objet"
end

local function viser()
    local ply = LocalPlayer()
    local yeux = ply:EyePos()
    local tr = util.TraceLine({ start = yeux, endpos = yeux + ply:GetAimVector() * (cfg.Actions.Distance or 140), filter = ply, mask = MASK_SHOT })
    return hook.Run("LPHud_CibleAction", ply, tr) or tr.Entity
end

local function executer(def, ent)
    if not IsValid(ent) then return end
    surface.PlaySound("garrysmod/ui_click.wav")
    if def.client then def.client(ent) return end
    net.Start("LPHud.Action")
        net.WriteString(def.id)
        net.WriteEntity(ent)
    net.SendToServer()
end

local function fermer()
    local panneau = etat.panneau
    etat.panneau, etat.cible, etat.horsPortee = nil, nil, nil
    if not panneau then return end
    if IsValid(panneau) then panneau:Remove() end
    gui.EnableScreenClicker(false)
end

-- Le tutoriel fournit une cible fictive et son propre traitement local.
function A.CreerMenu(parent, titre, liste, ent, selection)
    local ply = LocalPlayer()
    local h, gap = S(40), S(8)
    local noms, positions = {}, {}
    local rp, staff = 0, 0
    local larg = 0
    for i, def in ipairs(liste) do
        positions[i] = def.staff and staff or rp
        if def.staff then staff = staff + 1 else rp = rp + 1 end
        noms[i] = A.Nom(def, ply, ent)
        larg = max(larg, S(14) + S(16) + S(10) + H.Largeur(noms[i], P.Bouton) + S(18))
    end
    larg = max(larg, H.Largeur(titre, P.Titre) + S(8))
    local actif = false
    local n = max(rp, staff)
    local hTitre = L.Titre + S(10)
    local ongletsY = hTitre
    if staff > 0 then larg = max(larg, S(200)) end
    if staff > 0 and rp > 0 then hTitre = hTitre + S(38) end
    local total = hTitre + n * h + (n - 1) * gap + S(10) + L.Aide

    local p = vgui.Create("EditablePanel", parent)
    p:SetSize(larg, total)
    p:SetAlpha(0)
    p:AlphaTo(255, 0.12, 0)
    local boutons = {}
    local function afficher(mode)
        actif = mode
        for _, b in ipairs(boutons) do b:SetVisible((not not b.def.staff) == actif) end
    end
    if staff > 0 and rp > 0 then H.OngletsStaff(p, 0, ongletsY, larg, P.Titre, afficher) end
    p.Paint = function(self)
        H.Texte(self.horsPortee and "Hors de portée" or titre, P.Titre, S(4), 0, self.horsPortee and C.Rouge or C.Texte)
        local nb = actif and staff or rp
        H.Texte(actif and "STAFF  ·  Clic uniquement" or "Relâche " .. (cfg.Actions.NomTouche or "G") .. " pour fermer", P.Aide, S(4), hTitre + nb * (h + gap) + S(2), actif and H.VioletStaff or C.TexteGris)
    end
    for i, def in ipairs(liste) do
        local b = vgui.Create("DButton", p)
        b:SetText("")
        b:SetPos(0, hTitre + positions[i] * (h + gap))
        b:SetSize(larg, h)
        b.Paint = function(self, w, hh)
            local survol = self:IsHovered()
            H.BoiteBord(0, 0, w, hh, hh / 2, survol and C.Actif or C.Fond, def.staff and H.VioletStaff or survol and C.ActifBord or C.Bord)
            local c = def.couleur or C.Texte
            H.Icone(def.icone or "hand", S(14) + S(8), hh / 2, S(16), c)
            H.Texte(noms[i], P.Bouton, S(14) + S(16) + S(10), (hh - L.Bouton) / 2, C.Texte)
        end
        b.DoClick = function() if (not not def.staff) == actif then selection(def) end end
        b.def = def
        boutons[i] = b
    end
    afficher(staff > 0 and rp == 0)
    function p:ValiderSurvol()
        if actif then return false end
        for _, b in ipairs(boutons) do
            if not b.def.staff and b:IsHovered() then
                selection(b.def)
                return true
            end
        end
        return false
    end
    return p
end

local function disponible(ply)
    return IsValid(ply) and ply:Alive() and not (LPTuto and LPTuto.etape)
        and system.HasFocus() and not gui.IsGameUIVisible() and not ply:IsTyping()
        and not IsValid(vgui.GetKeyboardFocus())
end

local function aPortee(ply, ent)
    local yeux = ply:EyePos()
    local distance = (cfg.Actions.Distance or 140) + 30
    return yeux:DistToSqr(ent:NearestPoint(yeux)) <= distance * distance
end

local function ouvrir(ent)
    local ply = LocalPlayer()
    if not aPortee(ply, ent) then return end
    local p
    p = A.CreerMenu(nil, titreCible(ent), etat.liste, ent, function(def)
        if etat.panneau ~= p or etat.cible ~= ent then return end
        if not disponible(ply) or not IsValid(ent) then fermer() return end
        if not aPortee(ply, ent) then return end
        -- Libérer le curseur avant une action qui ouvre sa propre fenêtre.
        fermer()
        executer(def, ent)
    end)
    etat.cible, etat.panneau = ent, p
    -- La caméra et les joueurs peuvent bouger sans déplacer les boutons.
    local x = min(ScrW()/2 + S(90), ScrW() - p:GetWide() - S(30))
    local y = max(S(12), (ScrH() - p:GetTall())/2)
    p:SetPos(floor(x), floor(y))
    gui.EnableScreenClicker(true)
    -- Le curseur mémorisé par le jeu pourrait déjà survoler une action.
    input.SetCursorPos(floor(ScrW()/2), floor(ScrH()/2))
    surface.PlaySound("garrysmod/ui_hover.wav")
end

hook.Add("Think", "LPHud.Actions", function()
    local bas = input.IsKeyDown(cfg.Actions.Touche or KEY_G)
    local appui = bas and not etat.maintenue
    etat.maintenue = bas
    if not appui and not etat.panneau then return end
    local ply = LocalPlayer()
    if not disponible(ply) then fermer() return end

    local p = etat.panneau
    if p then
        local ent = etat.cible
        if not IsValid(p) or not IsValid(ent) then fermer() return end
        if not aPortee(ply, ent) then
            -- Tolérer un bref écart en marchant, sans exécuter hors portée.
            etat.horsPortee = etat.horsPortee or RealTime()
            p.horsPortee = true
            if not bas or RealTime() - etat.horsPortee >= 0.45 then fermer() end
            return
        end
        etat.horsPortee, p.horsPortee = nil, false
        if not bas then
            p:ValiderSurvol()
            if etat.panneau == p then fermer() end
        end
        return
    end

    if vgui.CursorVisible() then return end
    local ent = viser()
    if not IsValid(ent) then return end
    A.Pour(ply, ent, etat.liste)
    if #etat.liste > 0 then ouvrir(ent) end
end)

