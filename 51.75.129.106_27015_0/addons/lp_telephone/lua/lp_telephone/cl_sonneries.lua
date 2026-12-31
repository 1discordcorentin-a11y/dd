-- oink.industries
-- lua source: addons/lp_telephone/lua/lp_telephone/cl_sonneries.lua
local UI = LPTel.UI
local U, C, F = UI.U, UI.C, UI.F
local cfg = LPTel.Config
local repertoire = "lp_telephone/sonneries"
local fichierChoix = "lp_telephone/sonneries.json"
file.CreateDir("lp_telephone")
file.CreateDir(repertoire)

local choix = util.JSONToTable(file.Read(fichierChoix, "DATA") or "") or {}

local function cle(tel)
    return game.GetIPAddress() .. "/" .. tel.numero
end

local function mp3Valide(nom)
    return isstring(nom) and nom:match("^[%w_%. %-]+$") and nom:lower():sub(-4) == ".mp3"
        and file.Size(repertoire .. "/" .. nom, "DATA") > 0
end

local function personnalisee(tel)
    local nom = choix[cle(tel)]
    if mp3Valide(nom) then return nom end
end

local function sauver(tel, nom)
    local cleTel = cle(tel)
    local ancien = choix[cleTel]
    if ancien == nom then return true end
    choix[cleTel] = nom
    if file.Write(fichierChoix, util.TableToJSON(choix)) then return true end
    choix[cleTel] = ancien
    LPTel.Info("Impossible d’enregistrer le choix du MP3.", 1)
end

function LPTel.NomSonnerie(tel)
    return personnalisee(tel) or LPTel.Sonnerie(tel.r or 0).nom
end

local appelSon, apercu

local function couper(lecture)
    if not lecture then return end
    if IsValid(lecture.canal) then lecture.canal:Stop() end
    if lecture.son and IsValid(LocalPlayer()) then LocalPlayer():StopSound(lecture.son) end
end

local function arreterAppel()
    couper(appelSon)
    appelSon = nil
end

local function arreterApercu()
    couper(apercu)
    apercu = nil
end

local function jouerModele(lecture, id, volume)
    couper(lecture)
    local sonnerie = LPTel.Sonnerie(id)
    if sonnerie.incluse and not file.Exists("sound/" .. sonnerie.son, "GAME") then
        sonnerie = LPTel.Sonnerie(0)
    end
    if sonnerie == LPTel.Sonnerie(0) and not file.Exists("sound/" .. sonnerie.son, "GAME") then
        sonnerie = LPTel.Sonnerie(1)
    end
    lecture.son = sonnerie.son
    LocalPlayer():EmitSound(lecture.son, 0, 100, volume)
end

local function ouvrirMP3(nom, rappel)
    sound.PlayFile("data/" .. repertoire .. "/" .. nom, "noplay", rappel)
end

hook.Add("LPTel_Appel", "LPTel.Sonneries", function(etat)
    arreterAppel()
    if etat ~= LPTel.APPEL.FIN then arreterApercu() end
end)

net.Receive("LPTel.Sonnerie", function()
    local idAppel, audible = net.ReadUInt(32), net.ReadBool()
    local appel = LPTel.Appel
    if not appel or appel.etat ~= LPTel.APPEL.ENTRANT or appel.id ~= idAppel then return end
    if not audible then return arreterAppel() end
    local id = net.ReadUInt(8)
    local nom
    for _, tel in ipairs(LPTel.Etat.tels) do
        if tel.id == appel.telId then nom = personnalisee(tel) break end
    end
    if not appelSon or appelSon.nom ~= nom then
        arreterAppel()
        appelSon = { nom = nom }
    end
    local lecture = appelSon
    if not nom or lecture.erreur then return jouerModele(lecture, id, 0.85) end
    if lecture.charge or (IsValid(lecture.canal) and lecture.canal:GetState() == GMOD_CHANNEL_PLAYING) then return end
    couper(lecture)
    lecture.charge = true
    ouvrirMP3(nom, function(canal)
        if appelSon ~= lecture then
            if IsValid(canal) then canal:Stop() end
            return
        end
        lecture.charge = false
        if not IsValid(canal) then
            lecture.erreur = true
            return jouerModele(lecture, id, 0.85)
        end
        lecture.canal = canal
        canal:SetVolume(0.65)
        canal:Play()
    end)
end)

local function ecouter(p, valeur)
    if LPTel.Appel then return LPTel.Info("Aperçu indisponible pendant un appel.", 1) end
    local meme = apercu and apercu.valeur == valeur
    arreterApercu()
    if meme then return end
    local lecture = { valeur = valeur, page = p }
    apercu = lecture
    if isnumber(valeur) then
        local sonnerie = LPTel.Sonnerie(valeur)
        if (sonnerie.incluse or valeur == 0) and not file.Exists("sound/" .. sonnerie.son, "GAME") then
            arreterApercu()
            return LPTel.Info("Sonnerie absente sur ce PC. Reconnecte-toi pour la télécharger.", 1)
        end
        jouerModele(lecture, valeur, 0.65)
    else
        if not mp3Valide(valeur) then
            arreterApercu()
            return LPTel.Info("Ce MP3 est introuvable.", 1)
        end
        ouvrirMP3(valeur, function(canal)
            if apercu ~= lecture then
                if IsValid(canal) then canal:Stop() end
                return
            end
            if not IsValid(canal) then
                arreterApercu()
                return LPTel.Info("Ce fichier MP3 est illisible.", 1)
            end
            lecture.canal = canal
            canal:SetVolume(0.65)
            canal:Play()
        end)
    end
    timer.Simple(4, function() if apercu == lecture then arreterApercu() end end)
end

local function choisir(p, valeur)
    local tel = LPTel.Actuel()
    if p.demande or not tel or tel.id ~= p.telId or tel.verrouille then return end
    local demande = {}
    p.demande = demande
    local function finir()
        if not IsValid(p) or p.demande ~= demande then return false end
        p.demande = nil
        return true
    end
    timer.Simple(16, function()
        if finir() then LPTel.Info("Choix non confirmé. Réessaie.", 1) end
    end)
    if isnumber(valeur) then
        local ancien = choix[cle(tel)]
        LPTel.Action(LPTel.OP.REGLAGE, function()
            net.WriteUInt(LPTel.REG.SONNERIE, 4)
            net.WriteUInt(valeur, 8)
            net.WriteUInt(tel.id, 32)
        end, function(ok, message)
            local valide = finir()
            if ok then
                if choix[cle(tel)] == ancien then sauver(tel, nil) end
            elseif valide then
                LPTel.Info(message ~= "" and message or "Choix non enregistré. Réessaie.", 1)
            end
        end)
        return
    end
    if not mp3Valide(valeur) then
        finir()
        return LPTel.Info("Ce MP3 est introuvable.", 1)
    end
    ouvrirMP3(valeur, function(canal)
        local lisible = IsValid(canal)
        if lisible then canal:Stop() end
        if not finir() or not UI.Ouvert() or UI.Courant() ~= p then return end
        if lisible then sauver(tel, valeur)
        else LPTel.Info("Ce fichier MP3 est illisible.", 1) end
    end)
end

local function carte(p, valeur, nom)
    local liste = p.liste
    local ligne = UI.LigneG(liste, U(54), function(_, w, h)
        local tel = LPTel.Actuel()
        local perso = tel and personnalisee(tel)
        local actif = tel and (perso == valeur or (not perso and (tel.r or 0) == valeur))
        UI.TexteV(UI.Couper(nom, F.TexteG, w - U(104)), F.TexteG, U(16), h / 2, C.Texte)
        if actif then UI.IcoGras("check", w - U(65), h / 2, 18, C.Or) end
    end, function() choisir(p, valeur) end)
    local ecoute = UI.Rond(ligne, function()
        return apercu and apercu.valeur == valeur and "x" or "volume"
    end, C.Or, function() ecouter(p, valeur) end, "Écouter ou arrêter l’aperçu", 34, nil, "teinte")
    ligne.PerformLayout = function(_, w) ecoute:SetPos(w - U(44), U(10)) end
end

UI.Ecrans.sonneries = {
    Construire = function(p)
        local y = UI.Entete(p, "Réglages", "Sonnerie", {
            { icone = "refresh", nom = "Actualiser les MP3", fn = function() UI.Ecrans.sonneries.Remplir(p) end },
        })
        p.liste = UI.Defiler(p, U(16), y, p:GetWide() - U(32), p:GetTall() - y - U(30))
        p.OnRemove = function()
            if apercu and apercu.page == p then arreterApercu() end
        end
        UI.Ecrans.sonneries.Remplir(p)
    end,
    Remplir = function(p)
        local liste = p.liste
        liste:Clear()
        UI.Section(liste, "Sonneries intégrées", true)
        for id = 0, #cfg.Sonneries do carte(p, id, LPTel.Sonnerie(id).nom) end
        UI.Pied(liste, "Double carillon par zenosounds (CC BY 4.0). Converti en mono, gain ajusté.")

        UI.Section(liste, "Mes MP3")
        local ajouter = UI.Bouton(nil, "Copier le chemin du dossier", "neutre", function()
            SetClipboardText("garrysmod/data/" .. repertoire)
            LPTel.Info("Chemin copié. Ajoute ton MP3 et actualise.")
        end)
        ajouter:Dock(TOP)
        ajouter:SetTall(U(42))
        liste:AddItem(ajouter)
        UI.Pied(liste, "Dépose ton MP3 dans le dossier, actualise et choisis-le. Toi seul entends ton MP3. Les joueurs proches entendent la sonnerie intégrée.")
        local trouve = false
        for _, nom in ipairs(file.Find(repertoire .. "/*", "DATA", "nameasc") or {}) do
            if mp3Valide(nom) then
                carte(p, nom, nom)
                trouve = true
            end
        end
        if not trouve then UI.Pied(liste, "Aucun MP3 trouvé. Utilise un nom de fichier sans accents.") end
    end,
    Think = function(p)
        if apercu and apercu.page == p and (UI.Courant() ~= p or not UI.Ouvert()) then arreterApercu() end
    end,
}

