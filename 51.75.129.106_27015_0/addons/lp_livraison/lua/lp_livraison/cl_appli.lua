-- oink.industries
-- lua source: addons/lp_livraison/lua/lp_livraison/cl_appli.lua
--[[-------------------------------------------------------------------------
    lp_livraison : appli « Liberty Eats » du téléphone (lp_telephone, LPTel.AjouterAppli) — client.
      livraison   commande en cours (étape, lieux, temps, paie), prendre / annuler, itinéraire GPS, bilan de la session.
    lp_telephone se charge après lp_livraison (ordre alphabétique) : l'appli est installée à Initialize.
    Rien n'est décidé ici : le serveur revérifie tout (métier, téléphone, délais, plafond horaire).
---------------------------------------------------------------------------]]
local R = LPLivraison
local cfg = R.Config

local demandeT = 0
local function demanderEtat(force)
    if not force and RealTime() - demandeT < 5 then return end
    demandeT = RealTime()
    R.Action(3)
end

local function installer()
    if not (LPTel and LPTel.UI and LPTel.UI.Ecrans and LPTel.AjouterAppli) then return false end
    local UI = LPTel.UI
    local E = UI.Ecrans
    local U, C = UI.U, UI.C
    local OR = { 232, 176, 52 }
    local NOIR = { 18, 18, 20 }

    LPTel.AjouterAppli("livraison", { nom = "Liberty Eats", ecran = "livraison", icone = "send", fond = OR,
        badge = function() return (R.Ma or R.Offre) and 1 or 0 end })

    E.livraison = {
        Construire = function(p)
            local w, h = p:GetWide(), p:GetTall()
            local y = UI.Entete(p, nil, "Liberty Eats")
            local c, s = R.Ma, R.Session
            local livreur = R.EstLivreur(LocalPlayer())

            -- boutons du bas
            local hb = U(48)
            local boutons = {}
            if livreur then
                if c then
                    boutons[#boutons + 1] = { "Itinéraire", "primaire", function()
                        local pos, nom = R.Cible()
                        if pos and LPTel.AllerA then LPTel.AllerA(nom, pos, "autre") end
                    end, "nav" }
                    boutons[#boutons + 1] = { "Annuler la commande", "danger", function() R.Action(2) end }
                elseif R.Offre then
                    boutons[#boutons + 1] = { "Accepter la commande", "succes", function() R.Action(1) end, "check",
                        function() return R.Offre ~= nil and R.Offre.expire > CurTime() end }
                    boutons[#boutons + 1] = { "Refuser", "danger", function() R.Action(2) end, "x" }
                else
                    boutons[#boutons + 1] = { s.dispo == false and "Reprendre les commandes" or "Me mettre en pause",
                        s.dispo == false and "succes" or "neutre", function() R.Action(4) end }
                end
            end
            local basListe = h - U(24) - #boutons * (hb + U(10))
            local l = UI.Defiler(p, U(14), y - U(10), w - U(28), basListe - y + U(4))
            p.liste = l
            l.n = 0

            if not livreur then
                UI.Section(l, "Livreurs partenaires", true)
                UI.LigneG(l, U(64), function(_, lw, lh)
                    UI.Brillant(U(12), lh / 2 - U(19), U(38), U(38), U(11), OR)
                    UI.Ico("send", U(31), lh / 2, 18, NOIR)
                    UI.TexteV("Deviens livreur", UI.F.Nom, U(62), lh / 2 - U(10), C.Texte)
                    UI.TexteV("Métier « Livreur » dans le menu F4", UI.F.Petit, U(62), lh / 2 + U(11), C.Gris)
                end)
                UI.Pied(l, "Récupère les commandes dans les restaurants partenaires et livre-les à pied à l'adresse du client. Paie à la course, bonus express et pourboires.")
                return
            end

            if c then
                UI.Section(l, "Commande en cours", true)
                -- carte principale : étape, cible, temps
                UI.LigneG(l, U(92), function(_, lw, lh)
                    local mc = R.Ma
                    if not mc then return end
                    local pos, nom, col = R.Cible()
                    UI.Brillant(U(12), U(14), U(38), U(38), U(11), col)
                    UI.Ico(mc.etape == 1 and "map" or "nav", U(31), U(33), 18, NOIR)
                    UI.TexteV(mc.etape == 1 and "À RÉCUPÉRER" or "À LIVRER", UI.F.Micro, U(62), U(22), col)
                    UI.TexteV(UI.Couper(nom, UI.F.Nom, lw - U(150)), UI.F.Nom, U(62), U(42), C.Texte)
                    local reste = mc.limite - CurTime()
                    local tcol = reste < 0 and C.Rouge or (reste < 30 and C.Ambre or C.Texte)
                    UI.TexteV(reste < 0 and ("+" .. R.Duree(-reste)) or R.Duree(reste), UI.F.Moyen, lw - U(16), U(30), tcol, 255, 2)
                    UI.TexteV(reste < 0 and "en retard" or "restant", UI.F.Petit, lw - U(16), U(50), C.Gris, 255, 2)
                    local m = IsValid(LocalPlayer()) and R.Metres(LocalPlayer():GetPos():Distance(pos)) or 0
                    UI.TexteV(m .. " m · " .. (reste < 0 and "paie ÷ 2" or ("≈ " .. R.ArgentTexte(mc.paie))), UI.F.Petit, U(62), U(70), C.Gris)
                end)
                UI.Section(l, "Trajet")
                UI.LigneG(l, U(50), function(_, lw, lh)
                    local mc = R.Ma
                    if not mc then return end
                    UI.Ico(mc.etape == 2 and "check" or "map", U(26), lh / 2, 16, mc.etape == 2 and C.Vert or OR)
                    UI.TexteV(UI.Couper(mc.resto, UI.F.Nom, lw - U(120)), UI.F.Nom, U(50), lh / 2, mc.etape == 2 and C.Gris or C.Texte)
                    UI.TexteV(mc.etape == 2 and "récupérée" or "restaurant", UI.F.Petit, lw - U(16), lh / 2, C.Doux, 255, 2)
                end)
                UI.LigneG(l, U(50), function(_, lw, lh)
                    local mc = R.Ma
                    if not mc then return end
                    UI.Ico("nav", U(26), lh / 2, 16, mc.etape == 2 and C.Vert or C.Doux)
                    UI.TexteV(UI.Couper(mc.adresse, UI.F.Nom, lw - U(120)), UI.F.Nom, U(50), lh / 2, C.Texte)
                    UI.TexteV("client", UI.F.Petit, lw - U(16), lh / 2, C.Doux, 255, 2)
                end)
                UI.Pied(l, "Récupère la commande auprès du restaurant (E), puis livre-la à pied devant l'adresse (E). En retard, la paie est divisée par deux ; " ..
                    math.floor(cfg.Retard / 60) .. " min après l'heure prévue, le client annule.")
            elseif R.Offre then
                UI.Section(l, "Nouvelle commande", true)
                UI.LigneG(l, U(118), function(_, lw, lh)
                    local o = R.Offre
                    if not o then return end
                    local reste = math.max(0, o.expire - CurTime())
                    UI.Brillant(U(12), U(14), U(38), U(38), U(11), OR)
                    UI.Ico("send", U(31), U(33), 18, NOIR)
                    UI.TexteV("À RÉCUPÉRER", UI.F.Micro, U(62), U(22), OR)
                    UI.TexteV(UI.Couper(o.resto, UI.F.Nom, lw - U(150)), UI.F.Nom, U(62), U(42), C.Texte)
                    UI.TexteV("À LIVRER", UI.F.Micro, U(62), U(66), C.Vert)
                    UI.TexteV(UI.Couper(o.adresse, UI.F.Nom, lw - U(150)), UI.F.Nom, U(62), U(86), C.Texte)
                    UI.TexteV("≈ " .. R.ArgentTexte(o.paie), UI.F.Moyen, lw - U(16), U(30), C.Vert, 255, 2)
                    UI.TexteV(math.ceil(reste) .. " s", UI.F.Petit, lw - U(16), U(52), reste < 8 and C.Rouge or C.Gris, 255, 2)
                    local lp = LocalPlayer()
                    local m = IsValid(lp) and R.Metres(lp:GetPos():Distance(o.restoPos) + o.restoPos:Distance(o.adressePos)) or 0
                    UI.TexteV("trajet ≈ " .. m .. " m", UI.F.Petit, U(62), U(106), C.Doux)
                    UI.Boite(U(12), lh - U(4), (lw - U(24)) * math.Clamp(reste / cfg.Offres.Duree, 0, 1), U(3), U(1), OR)
                end)
                UI.Pied(l, "Accepte pour recevoir l'itinéraire du restaurant. Sans réponse, la commande part à un autre livreur.")
            else
                UI.Section(l, "Statut", true)
                UI.LigneG(l, U(64), function(_, lw, lh)
                    local dispo = R.Session.dispo ~= false
                    UI.Brillant(U(12), lh / 2 - U(19), U(38), U(38), U(11), dispo and OR or { 90, 90, 96 })
                    UI.Ico("send", U(31), lh / 2, 18, NOIR)
                    local titre, sous
                    if R.Session.restos == 0 or R.Session.adresses == 0 then titre, sous = "Service fermé", "Aucun restaurant ou adresse sur la carte"
                    elseif not dispo then titre, sous = "En pause", "Tu ne reçois pas de commandes"
                    elseif R.Session.heure >= cfg.ParHeure then titre, sous = "Pause obligatoire", "Plafond de " .. cfg.ParHeure .. " livraisons par heure"
                    else
                        local pts = string.rep(".", 1 + math.floor(RealTime() * 2) % 3)
                        titre, sous = "En attente d'une commande" .. pts, "Les commandes arrivent ici automatiquement"
                    end
                    UI.TexteV(titre, UI.F.Nom, U(62), lh / 2 - U(10), C.Texte)
                    UI.TexteV(sous, UI.F.Petit, U(62), lh / 2 + U(11), C.Gris)
                end)
                UI.Pied(l, "Garde ton téléphone sur toi : une notification arrive à chaque nouvelle commande, à accepter ici.")
            end

            UI.Section(l, "Ta session")
            local function stat(nom, valeur)
                UI.LigneG(l, U(46), function(_, lw, lh)
                    UI.TexteV(nom, UI.F.Texte, U(16), lh / 2, C.Texte)
                    UI.TexteV(valeur(), UI.F.Nom, lw - U(16), lh / 2, C.Gris, 255, 2)
                end)
            end
            stat("Livraisons", function() return tostring(R.Session.n) end)
            stat("Gains", function() return R.ArgentTexte(R.Session.gains) end)
            stat("Cette heure", function() return R.Session.heure .. " / " .. cfg.ParHeure end)

            local by = basListe + U(6)
            for _, b in ipairs(boutons) do
                local bt = UI.Bouton(p, b[1], b[2], b[3], b[4])
                bt:SetPos(U(16), by) bt:SetSize(w - U(32), hb)
                if b[5] then bt.Think = function(self) self.actif = b[5]() end end
                by = by + hb + U(10)
            end
            demanderEtat()      -- au plus toutes les 5 s : la réponse reconstruit l'écran seulement si quelque chose a changé
        end,
    }
    return true
end
if not installer() then hook.Add("Initialize", "LPLivraison.Appli", function() if not installer() then timer.Simple(5, installer) end end) end

