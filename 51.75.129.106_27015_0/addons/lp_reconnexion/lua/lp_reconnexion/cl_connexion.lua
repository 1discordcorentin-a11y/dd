-- oink.industries
-- lua source: addons/lp_reconnexion/lua/lp_reconnexion/cl_connexion.lua
if LPHud then LPHud.ToucheAnnuler = KEY_F6 end
return function(cfg, afficher)
    local id = "LPReconnexion"
    local arme, panne, essai, bandeau, precedent
    local annonce, echeance
    local ferme = false
    local fenetre, retour

    local function fermer()
        if IsValid(fenetre) then
            if not fenetre.sortie then fenetre:MouseCapture(false) end
            fenetre:SetMouseInputEnabled(false)
            fenetre:SetKeyboardInputEnabled(false)
            fenetre:SetVisible(false)
            fenetre:Remove()
        end
        fenetre = nil
    end

    local function tenter(etat)
        if etat.test then
            if etat == essai then essai, retour = nil, SysTime() end
            return
        end
        if etat ~= panne or etat.annule or ferme then return end
        local _, age = GetTimeoutInfo()
        if not age or age < cfg.detection then return end
        local t = SysTime()
        if etat.tentative and t - etat.tentative < 3 then return end
        etat.tentative = t
        etat.bloque = IsConCommandBlocked("retry")
        if not etat.bloque then RunConsoleCommand("retry") end
    end

    local function annulerAction(etat)
        if etat == essai then essai = nil
        elseif etat == panne then etat.annule = true end
    end

    local function interruption(t, reboot, age)
        return { debut = t, fin = t + cfg.attente - (age or cfg.detection), reboot = reboot }
    end

    concommand.Add("lp_reconnexion_test", function(_, _, args)
        local mode, t = args[1], SysTime()
        essai, retour = nil, nil
        if mode == "stop" then return end
        if mode == "arret" then
            essai = { final = true, arretPanel = true, debut = t, fin = t + 12 }
        elseif mode == "final" then
            essai = { final = true, debut = t, fin = t + 10 }
        elseif mode == "preavis" then
            essai = { preavis = true, fin = t + cfg.preavis }
        elseif mode == "perte" or mode == "retour" or mode == "reboot" then
            essai = interruption(t, mode == "reboot")
            if mode == "retour" then essai.arret = t + 4 end
        else
            print("lp_reconnexion_test perte | retour | reboot | preavis | final | arret | stop")
            return
        end
        essai.test = true
    end)

    hook.Add("ShutDown", id, function()
        ferme = true
        fermer()
        panne, essai, bandeau = nil, nil, nil
    end)

    local function surveiller()
        if ferme then return end
        local t = SysTime()
        local touche = input.IsKeyDown(LPHud and LPHud.ToucheAnnuler or KEY_F6)
        local annuler = touche and not precedent and not gui.IsGameUIVisible()
        precedent = touche
        if essai and (annuler or t >= (essai.arret or essai.fin)) then
            if not annuler and essai.arret then retour = t end
            essai = nil
        end

        if game.SinglePlayer() or engine.IsPlayingDemo() or not IsValid(LocalPlayer()) then
            arme, panne, bandeau, annonce, echeance = false, nil, nil, nil, nil
            return
        end

        -- CurTime peut se figer pendant une coupure. Garder une échéance locale réelle.
        local _, age = GetTimeoutInfo()
        if not age then return end
        if age < cfg.detection then
            if panne then retour = t end
            arme, panne = true, nil
            -- lp_redemarrage publie déjà le terme et dessine son propre bandeau.
            local plan = GetGlobal2Float("LPReboot_Fin", 0)
            local externe = GetGlobalFloat("LPReconnexion.Reboot", 0)
            local interne = plan > 0 and (externe <= CurTime() or plan <= externe)
            local valeur = interne and plan or externe
            if valeur ~= annonce then
                annonce = valeur
                echeance = valeur > 0 and t + valeur - CurTime() or nil
                bandeau = nil
            end
            if not interne and echeance and t >= echeance - cfg.preavis and t < echeance then
                bandeau = bandeau or { preavis = true, fin = echeance }
            else
                bandeau = nil
            end
            return
        end

        if not arme then return end
        bandeau, essai = nil, nil
        if not panne then
            local coupure = t - age
            local reboot = echeance and coupure >= echeance - 3 and coupure <= echeance + cfg.tolerance
            panne = interruption(t, reboot, age)
        end
        if annuler then panne.annule = true end
        if panne.annule or panne.tentative or t < panne.fin then return end

        tenter(panne)
    end

    local function courant(t)
        if panne then return panne end
        if LPReboot and LPReboot.Finale then
            local reste, duree, motif = LPReboot.Finale()
            if reste then
                return { final = true, arretPanel = GetGlobal2Bool("LPReboot_Arret",false),
                    debut = t + reste - duree, fin = t + reste, motif = motif }
            end
        end
        return bandeau or essai
    end

    LPReconnexionPleinEcran = true
    hook.Add("Think", id, function()
        if ferme then return end
        surveiller()
        local t = SysTime()
        local etat = courant(t)
        if etat and not etat.preavis and not etat.annule then
            retour = nil
            if IsValid(fenetre) and fenetre.sortie then fermer() end
            if not IsValid(fenetre) then
                fenetre = afficher.ouvrir(tenter, annulerAction)
            end
            fenetre.etat = etat
            fenetre:SetVisible(not gui.IsGameUIVisible())
            fenetre:disposer()
        else
            local enFondu = retour and IsValid(fenetre) and fenetre:IsVisible()
                and not gui.IsGameUIVisible() and fenetre:sortir(t - retour)
            if not enFondu then fermer() end
        end
        if retour and t - retour >= afficher.dureeRetour then retour = nil end
    end)

    hook.Add("DrawOverlay", id, function()
        if ferme or gui.IsGameUIVisible() then return end
        local t = SysTime()
        local etat = courant(t)
        if retour then afficher.reprise(t - retour)
        elseif etat and (etat.preavis or etat.annule) then afficher.dessiner(etat,t) end
    end)
end

