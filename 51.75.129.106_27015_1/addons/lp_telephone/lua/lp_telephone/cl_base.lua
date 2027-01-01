-- oink.industries
-- lua source: addons/lp_telephone/lua/lp_telephone/cl_base.lua
--[[-------------------------------------------------------------------------
    lp_telephone : état et réseau (CLIENT)
      LPTel.Etat        { actif, sorti, tels = { ... } } envoyé par le serveur
      LPTel.Actuel()    téléphone actif (table de LPTel.Etat.tels) ou nil
      LPTel.Action(op, ecrire, rappel)   envoie une action ; rappel(ok, message, donnees)
      LPTel.ContactsCache[telId]         répertoire du téléphone (chargé à la demande)
      LPTel.Appel       appel en cours vu par ce joueur (voir plus bas) ou nil
    Hooks : LPTel_Etat(), LPTel_Message(telId, de, nom, texte, id, d), LPTel_Appel(etat, ancien)
---------------------------------------------------------------------------]]
local cfg = LPTel.Config
local OP, EVT, AP = LPTel.OP, LPTel.EVT, LPTel.APPEL

LPTel.Etat = LPTel.Etat or { actif = 0, sorti = false, tels = {} }
LPTel.ContactsCache = LPTel.ContactsCache or {}

function LPTel.Actuel()
    for _, t in ipairs(LPTel.Etat.tels or {}) do
        if t.id == LPTel.Etat.actif then return t end
    end
end

-- nom du contact pour un numéro du téléphone actif, sinon le numéro formaté
function LPTel.NomPour(numero, telId)
    local service = LPTel.ServiceParNumero(numero)
    if service then return service.nom, true end
    if numero == "" then return "Numéro masqué", false end
    local liste = LPTel.ContactsCache[telId or LPTel.Etat.actif]
    for _, c in ipairs(liste or {}) do
        if c.numero == numero then return c.nom, true end
    end
    return LPTel.Formater(numero), false
end

-- annonce publiée : ligne dans le chat de tous, comme une publicité
--   [Annonce · Vente] Marc (ou 06 12 34 56 78) : texte
--   [Annonce anonyme · Vente] texte en rouge
function LPTel.AnnonceChat(cat, anonyme, numero, texte)
    local CA = cfg.Annonces
    local c = CA.Categories[cat] or CA.Categories[#CA.Categories]
    local blanc = Color(243, 239, 227)
    if anonyme then
        local r = CA.CouleurAnonyme or { 235, 72, 72 }
        chat.AddText(Color(r[1], r[2], r[3]), "[Annonce anonyme · " .. c.nom .. "] ", Color(r[1], r[2], r[3]), texte)
    else
        local t = c.texte
        chat.AddText(Color(t[1], t[2], t[3]), "[Annonce · " .. c.nom .. "] ", blanc, (LPTel.NomPour(numero)), Color(155, 164, 185), " : ", blanc, texte)
    end
end

---------------------------------------------------------------- actions
local ticket, attente = 0, {}

function LPTel.Action(op, ecrire, rappel)
    ticket = (ticket % 65535) + 1
    if rappel then attente[ticket] = { f = rappel, t = RealTime() } end
    net.Start("LPTel.Action")
        net.WriteUInt(op, 8)
        net.WriteUInt(ticket, 16)
        if ecrire then ecrire() end
    net.SendToServer()
end

-- 31/12 : une réponse illisible était remplacée par une table vide sans rien dire, et l'écran plantait plus loin.
-- On signale maintenant l'étape en cause, une fois par étape et par session (l'erreur remonte dans la console du serveur).
local signale = {}
local function illisible(etape, n)
    if signale[etape] then return end
    signale[etape] = true
    ErrorNoHalt(string.format("[LP:telephone] réponse du serveur illisible (%s, %d octets reçus) : l'écran affiche « indisponible ».\n", etape, n))
end

local function lireJSON()
    local n = net.ReadUInt(16)
    if n == 0 then return {} end
    local s = util.Decompress(net.ReadData(n) or "")
    if not s then illisible("décompression", n) return {} end
    local t = util.JSONToTable(s)
    if not istable(t) then illisible("JSON", n) return {} end
    return t
end

net.Receive("LPTel.Rep", function()
    local t, ok, message = net.ReadUInt(16), net.ReadBool(), net.ReadString()
    local donnees = lireJSON()
    local a = attente[t]
    attente[t] = nil
    if a then
        local bon, err = pcall(a.f, ok, message, donnees)
        if not bon then ErrorNoHalt("[LP:telephone] " .. tostring(err) .. "\n") end
    elseif not ok and message ~= "" then
        LPTel.Info(message)
    end
end)

-- Réponses jamais arrivées : on libère après 15 s
timer.Create("LPTel.Attente", 5, 0, function()
    local limite = RealTime() - 15
    for k, a in pairs(attente) do if a.t < limite then attente[k] = nil end end
end)

net.Receive("LPTel.Etat", function()
    local e = lireJSON()
    e.tels = e.tels or {}
    LPTel.Etat = e
    hook.Run("LPTel_Etat")
end)

---------------------------------------------------------------- messages d'information
function LPTel.Info(texte, typ)
    if texte == nil or texte == "" then return end
    if LPTel.UI and LPTel.UI.Ouvert() then return LPTel.UI.Bandeau(texte) end
    if LPHud and LPHud.Notifier then LPHud.Notifier(texte, typ or 0, 5) else notification.AddLegacy(texte, typ or 0, 5) end
end

net.Receive("LPTel.Evt", function()
    local typ, texte = net.ReadUInt(4), net.ReadString()
    if typ == EVT.MESSAGE then
        local telId, de, nom, msg, id, d = net.ReadUInt(32), net.ReadString(), net.ReadString(), net.ReadString(), net.ReadUInt(32), net.ReadUInt(32)
        if nom == "" then nom = (LPTel.NomPour(de, telId)) end
        msg = LPTel.Apercu(msg)
        local t = LPTel.Actuel()
        if t and t.id == telId and t.s == 1 and t.v == 1 and LPTel.UI and LPTel.UI.Ouvert() then LPTel.UI.Vibrer(0.5) end
        local gere = hook.Run("LPTel_Message", telId, de, nom, msg, id, d)
        if not gere then
            local apercu = string.len(msg) > 70 and (LPCore.Couper(msg, 70) .. "…") or msg
            if LPTel.UI and LPTel.UI.Ouvert() then
                LPTel.UI.Bandeau(nom .. " : " .. apercu, "message", de)
            elseif LPHud and LPHud.Notifier then
                LPHud.Notifier("Message de " .. nom .. " : " .. apercu, 0, 6)
            end
        end
    elseif typ == EVT.INFO then
        LPTel.Info(texte)
    elseif typ == EVT.APPEL_POSITION then
        local id, partage = net.ReadUInt(32), net.ReadBool()
        local a = LPTel.Appel
        if not a or a.id ~= id or a.etat ~= AP.ACTIF then return end
        if partage then
            LPTel.AllerA(texte, net.ReadVector())
            if not LPTel.UI.Ouvert() then LPTel.Info("Position reçue sur le GPS.") end
        else
            a.positionExpire = net.ReadDouble()
            LPTel.Info(texte)
        end
    elseif typ == EVT.APPEL then
        LPTel.RecevoirAppel(texte)
    elseif typ == EVT.NUMERO then
        LPTel.NumeroRecu(texte)
    elseif typ == EVT.ANNONCE then
        local id, supprimee = net.ReadUInt(32), net.ReadBool()
        if not supprimee then
            LPTel.AnnoncesNouvelles = (LPTel.AnnoncesNouvelles or 0) + 1
            if net.ReadBool() then
                local cat, anonyme, numero, txt = net.ReadUInt(3), net.ReadBool(), net.ReadString(), net.ReadString()
                LPTel.AnnonceChat(cat, anonyme, numero, txt)
            end
        end
        hook.Run("LPTel_Annonce", id, supprimee)
    elseif typ == EVT.BANQUE then
        hook.Run("LPTel_Banque")
    elseif typ == EVT.FERMER then
        if LPTel.UI and LPTel.UI.Ouvert() then LPTel.UI.Fermer(true) end
        if texte ~= "" then LPTel.Info(texte, 1) end
    end
end)

-- texte d'aperçu d'un message (notification, liste des conversations)
function LPTel.Apercu(texte)
    if LPTel.LirePosition(texte) then return "Position partagée" end
    return texte
end

---------------------------------------------------------------- touche (flèche haut par défaut, modifiable)
local cv = CreateClientConVar("lp_tel_touche", cfg.ToucheDefaut, true, false, "Touche pour sortir / ranger le téléphone (ex. UPARROW, M, F3)")
local codeTouche
local enfonce = false
local function codePourNom(nom)
    local code = input.GetKeyCode(nom)
    if not code or code <= 0 then
        -- Retrouver aussi les noms renvoyés par le clavier local.
        for k = KEY_0, KEY_F12 do
            if nom ~= "" and string.upper(input.GetKeyName(k) or "") == nom then
                code = k
                break
            end
        end
    end
    return (code and code > 0) and code or KEY_UP
end
local function lireTouche(_, _, valeur)
    codeTouche = codePourNom(string.upper(string.Trim(valeur or cv:GetString())))
    enfonce = input.IsKeyDown(codeTouche)
end
lireTouche()
cvars.AddChangeCallback("lp_tel_touche", lireTouche, "LPTel")

local NOMS_TOUCHES = { UPARROW = "flèche haut", DOWNARROW = "flèche bas", LEFTARROW = "flèche gauche", RIGHTARROW = "flèche droite" }
function LPTel.CodeTouche() return codeTouche end
function LPTel.NomTouche()
    local n = string.upper(input.GetKeyName(codeTouche) or "")
    return NOMS_TOUCHES[n] or n
end

local capture
local echapConsomme = false
function LPTel.ChoisirTouche(fin)
    -- Après F12, les codes représentent les états persistants des verrous.
    local tenues = {}
    for code = KEY_0, KEY_F12 do
        if input.IsKeyDown(code) then tenues[code] = true end
    end
    capture = { fin = fin, tenues = tenues }
end
function LPTel.AnnulerChoixTouche()
    if not capture then return end
    local fin = capture.fin
    capture = nil
    enfonce = input.IsKeyDown(codeTouche)
    fin(false, nil)
end
function LPTel.ChoixToucheEnCours() return capture ~= nil end
function LPTel.EchapReserve() return capture ~= nil or echapConsomme end
function LPTel.NomLisible(n) return NOMS_TOUCHES[string.upper(n or "")] or string.upper(n or "") end

local function capterTouche()
    if input.IsKeyDown(KEY_ESCAPE) then
        echapConsomme = true
        LPTel.AnnulerChoixTouche()
        return
    end
    for code = KEY_0, KEY_F12 do
        if not input.IsKeyDown(code) then
            capture.tenues[code] = nil
        elseif not capture.tenues[code] then
            local fin = capture.fin
            capture = nil
            local nom = string.upper(input.GetKeyName(code) or "")
            if nom == "" or codePourNom(nom) ~= code then return fin(false, "Touche inconnue.") end
            cv:SetString(nom)
            -- Un nouvel appui est nécessaire, même si la touche n'a pas changé.
            lireTouche()
            if codeTouche ~= code then return fin(false, "Touche non enregistrée.") end
            fin(true, nom)
            return
        end
    end
end

hook.Add("Think", "LPTel.Touche", function()
    if echapConsomme and not input.IsKeyDown(KEY_ESCAPE) then echapConsomme = false end
    if LPTuto and LPTuto.etape then return end
    if capture then capterTouche() return end
    local bas = input.IsKeyDown(codeTouche)
    if bas == enfonce then return end
    enfonce = bas
    if not bas then return end
    if gui.IsGameUIVisible() or gui.IsConsoleVisible() then return end
    local lp = LocalPlayer()
    if not IsValid(lp) or lp:IsTyping() then return end
    local focus = vgui.GetKeyboardFocus()
    if IsValid(focus) and not (LPTel.UI and LPTel.UI.EstRacine(focus)) then return end
    if LPTel.UI and LPTel.UI.Ouvert() then
        if LPTel.UI.Saisie() then return end
        LPTel.UI.Fermer()
    elseif LPTel.UI then
        LPTel.UI.Ouvrir()
    end
end)

---------------------------------------------------------------- sons d'interface (pour soi seulement)
function LPTel.Son(nom)
    local s = cfg.Sons[nom]
    if s then surface.PlaySound(s) end
end

---------------------------------------------------------------- appels
--[[ LPTel.Appel = {
        id, etat (LPTel.APPEL.SORTANT / ENTRANT / ACTIF), telId, numero (du correspondant),
        nom (contact ou numéro formaté), connu, depuis (RealTime du début de la conversation), muet, hp }
     LPTel.AppelFin = { texte, t, numero, nom, occupe } : dernier appel terminé (écran « Appel terminé ») ]]
function LPTel.DureeAppel()
    local a = LPTel.Appel
    if not a or a.etat ~= AP.ACTIF then return 0 end
    return math.max(0, RealTime() - a.depuis)
end

function LPTel.FormatDuree(s)
    s = math.floor(s or 0)
    if s >= 3600 then return string.format("%d:%02d:%02d", math.floor(s / 3600), math.floor(s / 60) % 60, s % 60) end
    return string.format("%02d:%02d", math.floor(s / 60), s % 60)
end

-- tonalité de retour d'appel : pour soi seulement, arrêtée dès que l'appel change d'état
local function tonalite(oui)
    local lp = LocalPlayer()
    timer.Remove("LPTel.Tonalite")
    if IsValid(lp) then lp:StopSound(cfg.Sons.Tonalite) end
    if not oui then return end
    local function jouer() if IsValid(LocalPlayer()) then LocalPlayer():EmitSound(cfg.Sons.Tonalite, 0, 100, 0.6) end end
    jouer()
    timer.Create("LPTel.Tonalite", 5, 0, function()
        if LPTel.Appel and LPTel.Appel.etat == AP.SORTANT then jouer() else timer.Remove("LPTel.Tonalite") end
    end)
end

function LPTel.RecevoirAppel(texte)
    local etat = net.ReadUInt(2)
    local ancien = LPTel.Appel
    if etat == AP.FIN then
        local occupe = net.ReadBool()
        LPTel.Appel = nil
        tonalite(false)
        LPTel.AppelFin = { texte = texte, t = RealTime(), numero = ancien and ancien.numero, masque = ancien and ancien.masque, nom = ancien and ancien.nom, occupe = occupe }
        if occupe then LPTel.Son("Occupe") elseif ancien and texte ~= "" then LPTel.Son("Raccroche") end
        hook.Run("LPTel_Appel", etat, ancien)
        if texte ~= "" and not (LPTel.UI and LPTel.UI.Ouvert()) then
            LPTel.Info(texte == "Appel manqué" and ancien and (texte .. " : " .. ancien.nom) or texte)
        end
        return
    end
    local id, telId, numero, nom = net.ReadUInt(32), net.ReadUInt(32), net.ReadString(), net.ReadString()
    local duree, muet, hp, masque = net.ReadUInt(16), net.ReadBool(), net.ReadBool(), net.ReadBool()
    local connu = nom ~= ""
    if not connu then nom, connu = LPTel.NomPour(numero, telId) end
    LPTel.Appel = { id = id, etat = etat, telId = telId, numero = numero, nom = nom, connu = connu,
        masque = masque, depuis = RealTime() - duree, muet = muet, hp = hp }
    if net.ReadBool() then LPTel.Appel.prochainePosition = net.ReadDouble() end
    LPTel.AppelFin = nil
    tonalite(etat == AP.SORTANT)
    hook.Run("LPTel_Appel", etat, ancien)
end

-- actions d'appel (le serveur vérifie tout)
function LPTel.Appeler(numero, rappel) LPTel.Action(OP.APPELER, function() net.WriteString(numero) end, rappel) end
local function ecrireAppel()
    net.WriteUInt(LPTel.Appel and LPTel.Appel.id or 0, 32)
end
function LPTel.Decrocher(rappel) LPTel.Action(OP.DECROCHER, ecrireAppel, rappel) end
function LPTel.Raccrocher() LPTel.Action(OP.RACCROCHER, ecrireAppel) end
function LPTel.OptionAppel(cle, valeur)
    LPTel.Action(OP.APPEL_OPTION, function() net.WriteUInt(cle, 2) net.WriteBool(valeur) end)
end

