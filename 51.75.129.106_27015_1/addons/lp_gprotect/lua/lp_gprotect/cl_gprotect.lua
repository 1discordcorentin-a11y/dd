-- oink.industries
-- lua source: addons/lp_gprotect/lua/lp_gprotect/cl_gprotect.lua
--[[-------------------------------------------------------------------------
    lp_gprotect : client
    Le cadre « propriétaire » de gProtect s'affiche en permanence sur tout ce qu'on regarde (portes, véhicules, imprimantes).
    Pour l'immersion, il ne s'affiche plus qu'avec le physgun, l'outil ou le gravity gun en main.
    Sa recherche de l'objet regardé passe de 20 à 10 fois par seconde (aucune différence visible, moitié moins de calcul).
---------------------------------------------------------------------------]]
local nombre, limite
net.Receive("LPGProtect.Props", function()
    nombre, limite = net.ReadUInt(32), net.ReadInt(32)
end)

local libelle, chiffres
hook.Add("HUDPaint", "LPGProtect.Props", function()
    local p, H = LocalPlayer(), LPHud
    if not nombre or not H or not LPGProtect.OutilConstruction(p) then return end
    local S, C, D = H.S, H.Config.Couleurs, H.Disposition
    if not libelle then
        libelle = H.Police("PropsLibelle", 600, 15)
        chiffres = H.Police("PropsNombre", 800, 17)
    end
    local valeur = nombre .. " / " .. (limite < 0 and "Illimité" or limite)
    local plein = limite >= 0 and nombre >= limite
    local accent = plein and C.Rouge or C.Or
    local w = math.max(S(206), S(74) + H.Largeur("Props posés", libelle) + H.Largeur(valeur, chiffres))
    local h = S(limite > 0 and 50 or 38)
    local staff = LPMod and LPMod.EnService and LPMod.EnService(p)
    local x, y = ScrW() - S(28) - w, ScrH() - S(staff and 72 or 28) - h
    if D then D.Debut("props", x, y, w, h, 1, 1) end
    H.BoiteBord(x, y, w, h, S(12), C.Fond, C.Bord)
    local cy = y + S(19)
    H.Icone("box", x + S(21), cy, S(16), accent)
    H.Texte("Props posés", libelle, x + S(37), cy - H.Hauteur(libelle)/2, C.TexteGris)
    H.Texte(valeur, chiffres, x + w - S(14), cy - H.Hauteur(chiffres)/2, plein and C.Rouge or C.Texte, 255, 2)
    if limite > 0 then
        local largeur = w - S(28)
        H.Boite(x + S(14), y + S(35), largeur, S(4), S(2), C.Bord)
        H.Boite(x + S(14), y + S(35), largeur * math.min(nombre / limite, 1), S(4), S(2), accent)
    end
    if D then D.Fin() end
end)

local enveloppe

local function appliquer()
    local f = hook.GetTable().HUDPaint and hook.GetTable().HUDPaint["gP:EntInfo"]
    if isfunction(f) and f ~= enveloppe then
        local origine = f
        enveloppe = function(...)
            if not LPGProtect.OutilConstruction(LocalPlayer()) then return end
            return origine(...)
        end
        hook.Add("HUDPaint", "gP:EntInfo", enveloppe)
    end
    if timer.Exists("gP:updateLookAt") then timer.Adjust("gP:updateLookAt", 0.1) end
end

hook.Add("InitPostEntity", "LPGProtect.Client", function() timer.Simple(3, appliquer) end)
timer.Create("LPGProtect.Client", 15, 0, appliquer)       -- au cas où gProtect se charge plus tard (sLib)

---------------------------------------------------------------- menu Q : cacher les outils non autorisés
-- gProtect bloque bien les outils hors liste côté serveur, mais en mode « liste blanche » son menu ne les cache pas
-- (il ne cache que les outils marqués). On cache ici les outils hors liste pour les joueurs (pas le staff).
-- Même liste que le préréglage serveur (sv_gprotect.lua, OUTILS_JOUEURS).
local AUTORISES = { keypad = true, keypad_willox = true, textscreen = true, stacker = true, stacker_improved = true,
    fading_door = true, advdupe2 = true }
local STAFF = { moderateur = true, resp_modo = true, admin = true, supermodo = true, resp_staff = true, superadmin = true }

local function filtrerOutils()
    local moi = LocalPlayer()
    if not IsValid(moi) or STAFF[moi:GetUserGroup()] or not IsValid(g_SpawnMenu) then return end
    local ok = pcall(function()
        local toolsTab = g_SpawnMenu:GetToolMenu().ToolPanels[1]
        local canevas = toolsTab.List:GetChildren()[1]
        for _, cat in ipairs(canevas:GetChildren()) do
            local visibles = 0
            for _, outil in ipairs(cat:GetChildren()) do
                if outil.Name then
                    local ok2 = AUTORISES[outil.Name] == true
                    outil:SetVisible(ok2)
                    if ok2 then visibles = visibles + 1 end
                end
            end
            cat:SetVisible(visibles > 0)
            cat:InvalidateLayout(true)
        end
    end)
    if not ok then print("[lp_gprotect] menu des outils : structure inattendue, rien n'est caché (le serveur bloque quand même)") end
end
hook.Add("OnSpawnMenuOpen", "LPGProtect.Outils", function() timer.Simple(0, filtrerOutils) end)

