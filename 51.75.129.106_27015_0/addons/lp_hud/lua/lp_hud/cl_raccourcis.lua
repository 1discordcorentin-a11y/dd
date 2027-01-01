-- oink.industries
-- lua source: addons/lp_hud/lua/lp_hud/cl_raccourcis.lua
-- Les addons conservent leurs ConVars et leurs propres contrôles de contexte.
local H, S = LPHud, LPHud.S
local function raccourci(id, cfg, champ, etiquette, serveur)
    if not cfg or not cfg[champ] then return end
    local cv = CreateClientConVar(id, tostring(cfg[champ]), true, serveur or false)
    local defaut = tonumber(cv:GetDefault())
    local function lire()
        local k = cv:GetInt()
        if k < KEY_0 or k > KEY_F12 or k == KEY_ESCAPE then k = defaut end
        cfg[champ] = k
        if etiquette then cfg[etiquette] = string.upper(input.GetKeyName(k) or "?") end
    end
    cvars.AddChangeCallback(id, lire, "LPHud.Raccourcis")
    lire()
end
raccourci("lp_actions_touche", H.Config.Actions, "Touche", "NomTouche")
raccourci("lp_carte_touche", H.Config.Carte, "Touche", "NomTouche")

local function modules()
    raccourci("lp_reconnexion_touche", H, "ToucheAnnuler", "NomAnnuler")
    raccourci("lp_bijouterie_touche", Jewelry_Robbery, "TouchePolice", "NomPolice")
    raccourci("lp_accessoires_touche", LPArmes, "ToucheAccessoires", "NomAccessoires")
    raccourci("lp_cine_touche", LPCine, "ToucheMenu", "NomMenu")
    raccourci("lp_bots_touche", LPBots, "ToucheRetour", "NomRetour")
    raccourci("lp_secourir_touche", ConfigurationMedicMod, "CPRKey", nil, true)
    raccourci("lp_staff_touche", LPMod and LPMod.Config, "Touche", "NomTouche")
    raccourci("lp_sac_touche", PDRobberyConfig, "DropBagKey", "DropBagKeyText")
    raccourci("lp_explosif_touche", PDRobberyConfig, "SetExplosivesKey")
    raccourci("lp_glide_portes", LPPortes, "TOUCHE", "NomPortes", true)
    raccourci("lp_glide_fleche", LPFlu, "TOUCHE_MODE", "NomFleche", true)
    raccourci("lp_glide_rabattre", LPFlu, "TOUCHE_ETEINDRE", "NomRabattre", true)
    raccourci("lp_glide_triflash", LPDir, "TOUCHE_TRIFLASH", "NomTri", true)
    raccourci("lp_glide_picto", LPDir, "TOUCHE_PICTO", "NomPicto", true)
    raccourci("lp_glide_message", LPDir, "TOUCHE_MENU", "NomMenu")
end
hook.Add("InitPostEntity", "LPHud.Raccourcis", modules)
if IsValid(LocalPlayer()) then modules() end

local function vehicules(liste, ajouter)
    if not (Glide and Glide.Config and Glide.Config.binds and Glide.InputGroups) then return end
    local general, route, air = "general_controls", "land_controls", "aircraft_controls"
    local groupe = "Véhicules · Glide · Conduite"
    local function commande(id, action, label)
        local touches, defauts = Glide.Config.binds[id], Glide.InputGroups[id]
        if not touches or not defauts or not defauts[action] then return end
        liste[#liste+1] = {groupe=groupe, action=label, glide=id, cle=action, defaut=defauts[action]}
    end
    local function repere(label, bind)
        ajouter(groupe, label, nil, nil, string.upper(input.LookupBinding(bind) or "Libre"))
    end
    repere("Monter ou descendre", "+use")
    commande(general, "toggle_engine", "Démarrer ou couper le moteur")
    commande(route, "accelerate", "Accélérer")
    commande(route, "brake", "Freiner ou reculer")
    commande(route, "steer_left", "Tourner à gauche")
    commande(route, "steer_right", "Tourner à droite")
    commande(route, "handbrake", "Frein à main")
    commande(route, "toggle_cruise_control", "Régulateur de vitesse")
    commande(route, "throttle_modifier", "Modifier l’accélération")
    commande(route, "detach_trailer", "Détacher la remorque")
    repere("Ouvrir le coffre · à l’arrière", "+reload")
    groupe = "Véhicules · Glide · Feux et signalisation"
    commande(general, "headlights", "Allumer ou éteindre les phares")
    commande(route, "signal_left", "Clignotant gauche")
    commande(route, "signal_right", "Clignotant droit")
    commande(route, "horn", "Klaxon")
    commande(route, "siren", "Sirène")
    groupe = "Véhicules · Glide · Caméra et sièges"
    repere("Changer de vue", "+duck")
    commande(general, "free_look", "Regarder autour de soi")
    repere("Zoomer · maintenir", "+zoom")
    ajouter(groupe, "Régler la distance de la caméra extérieure", nil, nil, "Molette")
    ajouter(groupe, "Changer de siège", nil, nil, "1 à 9 puis 0")
    groupe = "Véhicules · Glide · Boîte manuelle et moto"
    commande(route, "shift_up", "Passer la vitesse supérieure")
    commande(route, "shift_down", "Rétrograder")
    commande(route, "shift_neutral", "Passer au point mort")
    commande(route, "lean_forward", "Moto · se pencher en avant")
    commande(route, "lean_back", "Moto · se pencher en arrière")
    groupe = "Véhicules · Glide · Pilotage et armement"
    commande(air, "throttle_up", "Augmenter les gaz")
    commande(air, "throttle_down", "Réduire les gaz")
    commande(air, "pitch_up", "Lever le nez")
    commande(air, "pitch_down", "Baisser le nez")
    commande(air, "yaw_left", "Lacet à gauche")
    commande(air, "yaw_right", "Lacet à droite")
    commande(air, "roll_left", "Incliner à gauche")
    commande(air, "roll_right", "Incliner à droite")
    commande(air, "landing_gear", "Train d’atterrissage")
    commande(air, "countermeasures", "Contre-mesures")
    commande(general, "attack", "Tir principal")
    commande(air, "attack_alt", "Tir secondaire")
    commande(general, "switch_weapon", "Changer d’arme")
    return true
end

local function catalogue()
    local liste = {}
    local function ajouter(groupe, action, id, parNom, fixe)
        local cv = id and GetConVar(id)
        if id and not cv then return end
        liste[#liste+1] = {groupe=groupe, action=action, cv=cv, nom=parNom, fixe=fixe}
    end
    local jeu, radio, mission, auto = "Au quotidien", "Police et secours", "Missions", "Véhicules"
    ajouter(jeu, "Interagir avec une cible · maintenir", "lp_actions_touche")
    ajouter(jeu, "Ouvrir le téléphone", "lp_tel_touche", true)
    ajouter(jeu, "Changer la portée de la voix", "lp_voix_touche", true)
    ajouter(jeu, "Carte et GPS", "lp_carte_touche")
    ajouter(jeu, "Postures", "lp_poses_touche", true)
    ajouter(jeu, "Accessoires de l’arme", "lp_accessoires_touche")
    ajouter(jeu, "Mettre ou retirer le masque à gaz", "lp_masque_touche")
    ajouter(radio, "Parler à la radio · maintenir", "lp_radio_parler", true)
    ajouter(radio, "Couper ou rétablir la radio", "lp_radio_couper", true)
    ajouter(radio, "Bouton panique · maintenir", "lp_police_panique_touche", true)
    ajouter(radio, "Massage cardiaque", "lp_secourir_touche")
    ajouter(radio, "Mesurer la vitesse au radar", "lp_radar_touche")
    ajouter(radio, "Bijouterie · arrêter le braquage", "lp_bijouterie_touche")
    ajouter(mission, "Convoyeur · poser la mallette", "lp_convoyeur_touche")
    ajouter(mission, "Go-fast · poser le bloc", "lp_gofast_touche")
    ajouter(mission, "Braquage · poser le sac", "lp_sac_touche")
    ajouter(mission, "Braquage · placer les explosifs", "lp_explosif_touche")
    local avecGlide = vehicules(liste, ajouter)
    ajouter(auto, "Bus · ouvrir ou fermer les portes", "lp_glide_portes")
    ajouter(auto, "CRS · changer la flèche lumineuse", "lp_glide_fleche")
    ajouter(auto, "CRS · rabattre la flèche", "lp_glide_rabattre")
    ajouter(auto, "DIR · lever ou rabattre le triflash", "lp_glide_triflash")
    ajouter(auto, "DIR · changer de pictogramme", "lp_glide_picto")
    ajouter(auto, "DIR · écrire sur le panneau", "lp_glide_message")
    if LPMod and LPMod.Peut(LocalPlayer(), LPMod.Acces.panel) then
        ajouter("Équipe", "Ouvrir le panneau staff", "lp_staff_touche")
    end
    if LPCine and LPCine.CanUse(LocalPlayer()) then ajouter("Équipe", "Ouvrir le studio cinéma", "lp_cine_touche") end
    if LPBots and (LocalPlayer():IsSuperAdmin() or (LPMod and LPMod.Peut(LocalPlayer(),"lp_bots_manage"))) then
        ajouter("Équipe", "Quitter la caméra du bot", "lp_bots_touche")
    end
    ajouter("Connexion", "Annuler la reconnexion", "lp_reconnexion_touche")
    hook.Run("LPHud_Raccourcis", ajouter)
    local function repere(action, touche)
        ajouter("Commandes fixes", action, nil, nil, touche)
    end
    repere("Se rendre", "Ctrl + Maj + "..string.upper(input.LookupBinding("+use") or "E"))
    repere("Pompiers · orienter l’échelle", "Flèches")
    repere("Pompiers · déployer l’échelle", "Maj + flèches")

    for _, v in ipairs({
        {"Menu rapide · maintenir", "+menu_context"}, {"Métiers et menu principal", "gm_showspare2"},
        {"Parler au micro · maintenir", "+voicerecord"}, {"Utiliser un objet", "+use"},
        {"Liste des joueurs", "+showscores"}, {"Écrire dans le chat", "messagemode"},
        {"Lampe / sommer de se rendre", "impulse 100"}, {"Recharger", "+reload"}
    }) do
        ajouter("Garry’s Mod · Options > Clavier", v[1], nil, nil, string.upper(input.LookupBinding(v[2]) or "Libre"))
    end
    return liste, avecGlide
end

local function code(r)
    if r.glide then return Glide.Config.binds[r.glide][r.cle] or r.defaut end
    if r.fixe then return input.GetKeyCode(r.fixe) end
    if not r.nom then return r.cv:GetInt() end
    local n = string.Trim(r.cv:GetString())
    if n ~= "" then return input.GetKeyCode(n:upper()) end
end
local function enregistrer(r, valeur)
    if not r.glide then return r.cv:SetString(valeur) end
    local config = Glide.Config
    config.binds[r.glide][r.cle] = tonumber(valeur)
    config:Save()
    config:TransmitInputSettings()
end
local noms = {UPARROW="Flèche haut", DOWNARROW="Flèche bas", LEFTARROW="Flèche gauche", RIGHTARROW="Flèche droite",
    MOUSE1="Clic gauche", MOUSE2="Clic droit", MOUSE3="Clic molette", LALT="Alt gauche", RALT="Alt droit",
    SPACE="Espace", END="Fin", BACKSPACE="Retour", ENTER="Entrée", LSHIFT="Maj gauche", RSHIFT="Maj droite"}
local function nom(k)
    if not k or k <= 0 then return "Attribuer" end
    local n = string.upper(input.GetKeyName(k) or "?")
    return noms[n] or n
end
local function normaliser(s)
    return (string.lower(s):gsub("é","e"):gsub("è","e"):gsub("ê","e"):gsub("à","a"):gsub("ô","o"))
end

local nuit, tuile, survol = Color(11,20,40), Color(20,33,57), Color(35,51,80)
local orFin, ivoire, doux, vert = Color(239,201,133), Color(247,244,235), Color(179,193,215), Color(129,223,187)
function H.OuvrirRaccourcis(retour)
    if IsValid(H.FenetreRaccourcis) then H.FenetreRaccourcis:MoveToFront() return end
    if LPTuto and LPTuto.etape and not retour then return end
    H.MenuC.Fermer()
    local liste, avecGlide = catalogue()
    local titre = H.Police("RacTitre",800,24)
    local corps = H.Police("RacCorps",600,15)
    local petit = H.Police("RacPetit",600,13)
    local w,h = math.min(S(680),ScrW()-S(24)), math.min(S(752),ScrH()-S(30))
    local f = vgui.Create("EditablePanel")
    H.FenetreRaccourcis = f
    f:SetSize(w,h)
    f:Center()
    f:MakePopup()
    f.OnRemove = function()
        if retour then retour() end
    end
    local aide = "Clique sur une touche puis appuie sur la nouvelle."
    local message, capture = nil, nil
    local function texte(s,font,x,y,c,centre)
        draw.SimpleText(s,font,x,y,c,centre and TEXT_ALIGN_CENTER or TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
    end
    local function bouton(parent,x,y,l,a,label,fn,fort)
        local b = vgui.Create("DButton",parent)
        b:SetPos(x,y)
        b:SetSize(l,a)
        b:SetText("")
        b.DoClick = fn
        b.Paint = function(self,bw,bh)
            local actif = self:IsHovered() or fort
            draw.RoundedBox(S(7),0,0,bw,bh,actif and orFin or survol)
            texte(isfunction(label) and label() or label,petit,bw/2,bh/2,actif and nuit or ivoire,true)
        end
        return b
    end
    f.Paint = function(self,bw,bh)
        draw.RoundedBox(S(16),0,0,bw,bh,nuit)
        texte("Mes raccourcis",titre,S(24),S(32),ivoire)
        texte(aide,petit,S(24),S(62),doux)
        texte(message or "!raccourci   ·   Enregistrement automatique",petit,S(24),bh-S(32),message and vert or doux)
    end
    bouton(f,w-S(119),h-S(49),S(95),S(34),retour and "Retour" or "Terminé",function() f:Remove() end,true)
    local champ = vgui.Create("DTextEntry",f)
    champ:SetPos(S(24),S(85))
    champ:SetSize(w-S(avecGlide and 178 or 48),S(40))
    champ:SetFont(corps)
    local aideRecherche = "Rechercher une action, un métier ou une touche…"
    champ.Paint = function(self,bw,bh)
        draw.RoundedBox(S(8),0,0,bw,bh,survol)
        if self:GetValue()=="" then texte(aideRecherche,petit,S(8),bh/2,doux) end
        self:DrawTextEntryText(ivoire,nuit,orFin)
    end
    local scroll = vgui.Create("DScrollPanel",f)
    scroll:SetPos(S(24),S(137))
    scroll:SetSize(w-S(43),h-S(201))
    local barre = scroll:GetVBar()
    barre:SetWide(S(8))
    barre:SetHideButtons(true)
    barre.Paint = function() end
    barre.btnGrip.Paint = H.Poignee
    local function fermerCapture()
        if IsValid(capture) then capture:Remove() end
        capture = nil
        f:RequestFocus()
    end
    local incompatibles = {
        lp_glide_fleche="lp_glide_rabattre", lp_glide_triflash="lp_glide_picto",
        lp_radio_parler="lp_radio_couper"
    }
    local function modifier(r, defaut)
        capture = vgui.Create("EditablePanel",f)
        capture:SetSize(w,h)
        capture:SetKeyboardInputEnabled(true)
        capture:SetMouseInputEnabled(true)
        capture:MoveToFront()
        capture:RequestFocus()
        local proposition, alerte, choisi
        local function sauver(valeur)
            enregistrer(r,valeur)
            message = r.action .. "  ·  " .. nom(code(r))
            fermerCapture()
        end
        local oui = bouton(capture,w/2+S(8),h/2+S(54),S(143),S(36),"Utiliser aussi",function() sauver(proposition) end,true)
        oui:SetVisible(false)
        bouton(capture,w/2-S(151),h/2+S(54),S(143),S(36),"Annuler",fermerCapture)
        capture.Paint = function(_,bw,bh)
            draw.RoundedBox(S(16),0,0,bw,bh,Color(4,9,20,235))
            texte(r.action,corps,bw/2,bh/2-S(74),ivoire,true)
            texte(proposition and nom(choisi) or "Appuie sur une touche",titre,bw/2,bh/2-S(24),orFin,true)
            texte(alerte or "Échap pour annuler",petit,bw/2,bh/2+S(19),doux,true)
        end
        local function prendre(k)
            if k == KEY_ESCAPE then return end
            proposition, alerte, choisi = nil,nil
            oui:SetVisible(false)
            local n = input.GetKeyName(k)
            if r.glide and Glide.SEAT_SWITCH_BUTTONS and Glide.SEAT_SWITCH_BUTTONS[k] then
                alerte = "Glide réserve les chiffres au changement de siège."
                return
            end
            local souris = (r.glide or r.cv:GetName()=="lp_radio_parler" or r.cv:GetName()=="lp_radio_couper")
                and (k==MOUSE_MIDDLE or k==MOUSE_4 or k==MOUSE_5)
            if r.glide and (k==MOUSE_LEFT or k==MOUSE_RIGHT) then souris=true end
            if (not souris and (k < KEY_0 or k > KEY_F12)) or k == KEY_BACKQUOTE or not n or (r.nom and input.GetKeyCode(n:upper()) ~= k) then
                alerte = "Touche indisponible. Essaie une autre touche."
                return
            end
            if code(r)==k then fermerCapture() return end
            for _,autre in ipairs(liste) do
                if autre~=r and code(autre)==k then
                    if r.cv and autre.cv then
                        local a,b = r.cv:GetName(),autre.cv:GetName()
                        if incompatibles[a]==b or incompatibles[b]==a then
                            alerte = "Choisis une autre touche pour garder les deux actions disponibles."
                            return
                        end
                    end
                    alerte = alerte or "Déjà utilisée pour « "..autre.action.." »."
                end
            end
            local bind = input.LookupKeyBinding(k)
            if not alerte and bind and bind~="" then alerte = "Déjà utilisée par le jeu. Les deux actions resteront actives." end
            choisi = k
            proposition = r.nom and n or tostring(k)
            if alerte then oui:SetVisible(true) else sauver(proposition) end
        end
        capture.OnKeyCodePressed = function(_,k) prendre(k) end
        capture.OnMousePressed = function(_,k)
            if k==MOUSE_MIDDLE or k==MOUSE_4 or k==MOUSE_5 or (r.glide and (k==MOUSE_LEFT or k==MOUSE_RIGHT)) then prendre(k) end
        end
        if defaut then prendre(defaut) end
    end
    local function remplir()
        scroll:Clear()
        scroll:GetVBar():SetScroll(0)
        local filtre, groupe = normaliser(string.Trim(champ:GetValue()))
        for _,r in ipairs(liste) do
            local function touche() return r.fixe or nom(code(r)) end
            if normaliser(r.groupe.." "..r.action.." "..touche()):find(filtre,1,true) then
                if groupe ~= r.groupe then
                    groupe = r.groupe
                    local entete = scroll:Add("DPanel")
                    entete:Dock(TOP)
                    entete:SetTall(S(37))
                    entete.Paint = function(_,_,bh) texte(r.groupe,corps,0,bh/2,orFin) end
                end
                local ligne = scroll:Add("DPanel")
                ligne:Dock(TOP)
                ligne:DockMargin(0,0,S(5),S(4))
                ligne:SetTall(S(48))
                ligne.Paint = function(_,bw,bh)
                    draw.RoundedBox(S(9),0,0,bw,bh,tuile)
                    texte(r.action,corps,S(13),bh/2,ivoire)
                    if r.fixe then texte(r.fixe,petit,bw-S(80),bh/2,doux,true) end
                end
                if r.cv or r.glide then
                    local function droite(b,l)
                        b:Dock(RIGHT)
                        b:SetWide(S(l))
                        b:DockMargin(0,S(7),S(8),S(7))
                    end
                    local def = bouton(ligne,0,0,1,1,"Défaut",function()
                        local valeur = r.defaut or r.cv:GetDefault()
                        local k = r.nom and valeur~="" and input.GetKeyCode(valeur:upper()) or tonumber(valeur)
                        if k and k>0 then
                            for _,autre in ipairs(liste) do
                                if autre~=r and code(autre)==k and code(r)~=k then
                                    modifier(r,k)
                                    return
                                end
                            end
                        end
                        enregistrer(r,valeur)
                        message = "Réglage rétabli  ·  "..r.action
                    end)
                    def:SetTooltip("Rétablir la touche d’origine")
                    droite(def,74)
                    droite(bouton(ligne,0,0,1,1,touche,function() modifier(r) end),130)
                end
            end
        end
        if not groupe then
            local vide = scroll:Add("DPanel")
            vide:Dock(TOP)
            vide:SetTall(S(90))
            vide.Paint = function(_,bw,bh) texte("Aucun résultat. Essaie un autre mot.",corps,bw/2,bh/2,doux,true) end
        end
    end
    champ.OnChange = remplir
    if avecGlide then
        local function filtreAuto() return champ:GetValue()=="Véhicules" end
        bouton(f,w-S(144),S(85),S(120),S(40),function()
            return filtreAuto() and "Tout afficher" or "Véhicules"
        end,function()
            champ:SetText(filtreAuto() and "" or "Véhicules")
            remplir()
        end)
    end
    remplir()
    f:RequestFocus()
    f.Annuler = function()
        if IsValid(capture) then fermerCapture() else f:Remove() end
    end
end
hook.Add("OnPauseMenuShow","LPHud.Raccourcis",function()
    if IsValid(H.FenetreRaccourcis) then H.FenetreRaccourcis.Annuler() return false end
end)
hook.Add("OnScreenSizeChanged","LPHud.Raccourcis",function()
    if IsValid(H.FenetreRaccourcis) then H.FenetreRaccourcis:Remove() end
end)
concommand.Add("lp_raccourci",function() H.OuvrirRaccourcis() end)
net.Receive("LPHud.Raccourcis",function() H.OuvrirRaccourcis() end)

