-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/cl_radio.lua
--[[-------------------------------------------------------------------------
    lp_police : radio police maison (client) — v1.4

    Réglages : page « Radio » de la tablette police (ou lp_police_radio) :
      - fréquence : canaux nommés ou fréquence libre de la bande police (100.0 → 199.9) ;
      - touches choisies par chaque joueur : « Parler » (maintenir) et « Couper / rétablir » ;
        clavier ou boutons de souris. Aucune touche par défaut : la radio le rappelle à l'écran.
      La radio elle-même s'utilise sans ouvrir la tablette.
      - nombre d'agents sur chaque canal (demandé au serveur toutes les 2 s, page ouverte).
    Console : lp_radio_parler <touche>, lp_radio_couper <touche>, lp_radio_volume 0-1 (bip),
              lp_radio_frequence 110.5

    Sons (v1.4, retours du 19/10) : bip fourni UNIQUEMENT en fin d'émission, quand on lâche la
    touche (chez celui qui parlait et chez ceux qui l'écoutaient) ; rien à l'appui ;
    plus de grésillement ni de bouton « effets radio ».
    L'effet talkie-walkie est traité sur le serveur par le module radio lorsqu'il est disponible.
    Micro : permissions.EnableVoiceChat — la première fois, le jeu demande au joueur
    d'autoriser le serveur à activer son micro.
---------------------------------------------------------------------------]]
local H = LPHud
if not H then return end
local U = LPPolice.UI
local C, S = U.C, U.S
local CR = LPPolice.Config.Radio
local OP, EVT = LPPolice.RADIO, LPPolice.RADIO_EVT
local FormatFreq = LPPolice.FormatFreq

local R = LPPolice.RadioUI or {}
LPPolice.RadioUI = R
R.f = R.f or nil          -- fréquence réglée (confirmée par le serveur)
R.muet = R.muet or false
R.tx = false              -- j'émets
R.parleurs = R.parleurs or {}   -- [uid] = { lib, t0 }
R.flash = 0               -- affichage temporaire après un changement
R.comptes = R.comptes or {}     -- [fréquence] = nombre d'agents (page Radio)

local cvParler = CreateClientConVar("lp_radio_parler", "", true, false, "Touche radio : parler (maintenir). Ex. : CAPSLOCK, MOUSE4, T")
local cvCouper = CreateClientConVar("lp_radio_couper", "", true, false, "Touche radio : couper / rétablir la réception")
local cvVolume = CreateClientConVar("lp_radio_volume", "0.8", true, false, "Volume du bip radio (0 à 1)")
local cvFreq = CreateClientConVar("lp_radio_frequence", FormatFreq(CR.Defaut), true, false, "Fréquence radio habituelle (rétablie à la prise de service)")

local function code(cv)
    local n = string.Trim(cv:GetString())
    if n == "" then return 0 end
    local c = input.GetKeyCode(string.upper(n))
    if not c or c <= 0 then c = input.GetKeyCode(string.lower(n)) end
    return (c and c > 0) and c or 0
end
local touches = {}
local function lireTouches() touches.parler, touches.couper = code(cvParler), code(cvCouper) end
lireTouches()
cvars.AddChangeCallback("lp_radio_parler", lireTouches, "LPPolice.Radio")
cvars.AddChangeCallback("lp_radio_couper", lireTouches, "LPPolice.Radio")

function R.NomTouche(c) return (c and c > 0) and string.upper(input.GetKeyName(c) or "?") or "—" end
function R.Touches() return touches end

-- la radio est-elle utilisable ? (le serveur vérifie de son côté)
function R.Dispo()
    local lp = LocalPlayer()
    return IsValid(lp) and LPPolice.EstAgent(lp) and not LPPolice.SousSerflex(lp) and R.f ~= nil
end

function R.NomCanal(f)
    local c = f and LPPolice.CanalRadio(f)
    return c and c.nom or "Fréquence libre"
end

---------------------------------------------------------------- envoi
local function envoyer(op, ecrire)
    net.Start("LPPolice.Radio")
        net.WriteUInt(op, 3)
        if ecrire then ecrire() end
    net.SendToServer()
end
function R.Regler(f) envoyer(OP.REGLER, function() net.WriteUInt(f, 16) end) end
function R.Muet(v) envoyer(OP.MUET, function() net.WriteBool(v) end) end
function R.DemanderComptes() envoyer(OP.COMPTES) end

---------------------------------------------------------------- sons
local function volume() return math.Clamp(cvVolume:GetFloat(), 0, 1) end
-- bip fourni ; s'il manque sur le jeu du joueur : clics radio du jeu de base (début / fin)
local function bip(fin)
    local v = volume()
    if v <= 0 then return end
    local secours = CR.BipSecours or {}
    LPPolice.JouerSon(CR.Bip, fin and secours[2] or secours[1], v)
end

R.MajEffetVoix = nil   -- retire l'ancien filtre lors d'un rechargement Lua

---------------------------------------------------------------- micro
local function micro(oui)
    if permissions and permissions.EnableVoiceChat then permissions.EnableVoiceChat(oui)
    else RunConsoleCommand(oui and "+voicerecord" or "-voicerecord") end
end

local dernierAppui = 0
function R.Emettre(oui)
    if oui == R.tx then return end
    if oui then
        if RealTime() - dernierAppui < 0.25 then return end   -- même délai que le serveur
        dernierAppui = RealTime()
        R.tx = true
        envoyer(OP.PARLER)
        micro(true)   -- pas de bip à l'appui (demande du 19/10) : seulement quand on lâche
    else
        R.tx = false
        micro(false)
        envoyer(OP.ARRET)
        bip(true)
    end
end

---------------------------------------------------------------- réception
net.Receive("LPPolice.RadioEvt", function()
    local typ = net.ReadUInt(3)
    if typ == EVT.ETAT then
        local f, muet, initial = net.ReadUInt(16), net.ReadBool(), net.ReadBool()
        local frequence = f > 0 and f or nil
        local change = frequence ~= R.f or muet ~= R.muet
        R.f, R.muet = frequence, muet
        if change then R.flash = RealTime() + 3 end
        if R.f then RunConsoleCommand("lp_radio_frequence", FormatFreq(R.f)) end
        -- prise de service : rétablir la fréquence habituelle du joueur
        if initial then
            local voulu = LPPolice.LireFreq(cvFreq:GetString())
            if voulu and voulu ~= f and voulu >= CR.Min and voulu <= CR.Max then R.Regler(voulu) end
        end
        if change then R.parleurs = {} end
        hook.Run("LPPolice_Radio")
    elseif typ == EVT.DEBUT then
        local uid, lib = net.ReadUInt(32), net.ReadString()
        if R.muet then return end
        R.parleurs[uid] = { lib = lib, t0 = RealTime() }
    elseif typ == EVT.FIN then
        local uid = net.ReadUInt(32)
        if not R.parleurs[uid] then return end
        R.parleurs[uid] = nil
        bip(true)
    elseif typ == EVT.COMPTES then
        local n = net.ReadUInt(8)
        local c = {}
        for _ = 1, n do local f = net.ReadUInt(16) c[f] = net.ReadUInt(8) end
        R.comptes = c
    end
end)

---------------------------------------------------------------- touches
local couperBas = false
hook.Add("Think", "LPPolice.Radio", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local libre = not gui.IsGameUIVisible() and vgui.GetKeyboardFocus() == nil
    local dispo = R.Dispo()
    -- parler : maintenir
    local bas = dispo and libre and touches.parler > 0 and input.IsButtonDown(touches.parler)
    if bas ~= R.tx then R.Emettre(bas) end
    -- couper / rétablir : appui
    local c = dispo and libre and touches.couper > 0 and input.IsButtonDown(touches.couper)
    if c and not couperBas then R.Muet(not R.muet) surface.PlaySound("buttons/lightswitch2.wav") end
    couperBas = c
    -- plus de radio : on oublie les émissions en cours
    if not dispo and next(R.parleurs) then R.parleurs = {} end
end)

---------------------------------------------------------------- HUD (côté droit)
hook.Add("HUDPaint", "LPPolice.Radio", function()
    local lp = LocalPlayer()
    if not IsValid(lp) or not LPPolice.EstAgent(lp) then return end
    local P, LH = U.P, U.LH
    local t = RealTime()
    local serflex = LPPolice.SousSerflex(lp)
    local parle = next(R.parleurs) ~= nil
    local sansTouche = touches.parler == 0
    if not (R.tx or parle or R.muet or serflex or sansTouche or t < R.flash) then return end

    local x, w = ScrW() - S(300) - S(18), S(300)
    local y = math.floor(ScrH() * 0.56)
    local h = S(46)
    local titre, sous, coul, ico
    if serflex then
        titre, sous, coul, ico = "Radio inutilisable", "Mains attachées", C.Rouge, "mute"
    elseif R.tx then
        titre, sous, coul, ico = "Émission · " .. FormatFreq(R.f or 0), R.NomCanal(R.f), C.Rouge, "mic"
    elseif R.muet then
        titre, sous, coul, ico = "Radio coupée · " .. FormatFreq(R.f or 0), "Rétablir : " .. R.NomTouche(touches.couper) .. " ou tablette", C.Doux, "mute"
    else
        titre, sous, coul, ico = "Radio · " .. FormatFreq(R.f or 0), R.NomCanal(R.f), C.VertC, "mic"
    end
    if sansTouche and not R.tx and not parle and not serflex then sous = "Choisis ta touche : tablette → Radio" end
    local disposition = LPHud and LPHud.Disposition
    if disposition then disposition.Debut("radioPolice", x, y, w, h + math.min(3, table.Count(R.parleurs))*S(34), 1, 0) end
    H.BoiteBord(x, y, w, h, S(14), C.Fond, R.tx and C.Rouge or C.Bord, 230)
    local pulse = R.tx and (0.6 + 0.4 * math.sin(t * 8)) or 1
    H.Rond(x + S(24), y + h / 2, S(13), coul, 60 * pulse)
    H.Icone(ico, x + S(24), y + h / 2, S(14), coul, 255 * pulse)
    H.Texte(titre, P.Gras, x + S(44), y + S(7), C.Texte)
    H.Texte(H.Couper(sous, P.Petit, w - S(56)), P.Petit, x + S(44), y + S(9) + LH.Gras, C.Gris)
    -- qui parle (3 au plus)
    local yy = y + h + S(6)
    local n = 0
    for _, p in pairs(R.parleurs) do
        n = n + 1
        if n > 3 then break end
        local ph = S(30)
        H.Boite(x, yy, w, ph, S(10), C.Fond, 215)
        local o = 0.5 + 0.5 * math.sin((t - p.t0) * 9)
        for i = 0, 2 do H.Boite(x + S(14) + i * S(5), yy + ph / 2 - S(3) - S(5) * o * (i == 1 and 1 or 0.6), S(3), S(6) + S(10) * o * (i == 1 and 1 or 0.6), S(1.5), C.VertC) end
        H.Texte(H.Couper(p.lib, P.Petit, w - S(46)), P.Petit, x + S(36), yy + (ph - LH.Petit) / 2, C.Texte)
        yy = yy + ph + S(4)
    end
    if disposition then disposition.Fin() end
end)

---------------------------------------------------------------- panneau de réglage
local function binder(parent, cv, defaut)
    local b = vgui.Create("DBinder", parent)
    b:SetValue(code(cv))
    b.Paint = function(self, w, h)
        local actif = self.Trapping
        H.Boite(0, 0, w, h, h / 2, actif and C.Bleu or C.Champ)
        local t = actif and "Appuie sur une touche…" or (code(cv) > 0 and R.NomTouche(code(cv)) or defaut)
        H.Texte(t, U.P.Bouton, w / 2, (h - U.LH.Bouton) / 2, actif and C.Blanc or C.Texte, 255, 1)
        return true
    end
    -- le texte de DBinder est remplacé par notre dessin
    b:SetText("")
    b.UpdateText = function(self) self:SetText("") end
    local clic = b.DoClick
    b.DoClick = function(self) clic(self) self:SetText("") end
    b:SetTooltip("Clic : choisir une touche ou un bouton de souris · clic droit : effacer")
    b.OnChange = function(_, num)
        if num == KEY_ESCAPE then num = 0 end
        RunConsoleCommand(cv:GetName(), (num and num > 0) and (input.GetKeyName(num) or "") or "")
    end
    return b
end

-- page « Radio » de la tablette (décision du 19/10 : réglages sur la tablette, pas dans le menu C)
local function pageRadio(p)
    local T = LPPolice.TabletteUI
    local O = T.Outils
    local P, LH = U.P, U.LH
    O.entete(p, "Radio", "Fréquence, canaux et tes touches · la radio s'utilise sans ouvrir la tablette")
    -- nombre d'agents par canal : demandé à l'ouverture puis toutes les 2 s tant que la page est ouverte
    R.DemanderComptes()
    local prochain = RealTime() + 2
    p.Think = function()
        if RealTime() >= prochain then prochain = RealTime() + 2 R.DemanderComptes() end
    end
    local function agents(n)
        if not n then return "…" end
        return n .. (n > 1 and " agents" or " agent")
    end
    local W, Hp = p:GetWide(), p:GetTall()
    local gauche = math.floor((W - S(24)) * 0.56)
    local xd = gauche + S(24)
    local wd = W - xd
    p.Paint = function(self, w)
        self.PaintEntete(w)
        -- état
        O.carte(0, S(58), W, S(64), 255)
        H.Rond(S(34), S(90), S(16), R.muet and C.Doux or C.VertC, 50)
        H.Icone(R.muet and "mute" or "mic", S(34), S(90), S(16), R.muet and C.Doux or C.VertC)
        local etat = R.f and (FormatFreq(R.f) .. " MHz · " .. R.NomCanal(R.f)) or "Réglage en cours…"
        H.Texte(etat, P.Moyen, S(62), S(70), C.Texte)
        H.Texte((R.muet and "Radio coupée : tu n'entends plus la radio (tu peux toujours parler)"
            or (R.tx and "Émission en cours" or "En écoute")) .. (R.f and (" · " .. agents(R.comptes[R.f]) .. " sur cette fréquence") or ""),
            P.Petit, S(62), S(72) + LH.Moyen, R.muet and C.Doux or (R.tx and C.RougeC or C.Gris))
        -- titres de colonnes
        H.Texte("CANAUX", P.Sur, 0, S(140), C.Doux)
        H.Texte("FRÉQUENCE LIBRE · " .. FormatFreq(CR.Min) .. " → " .. FormatFreq(CR.Max), P.Sur, xd, S(140), C.Doux)
        H.Texte("MES TOUCHES", P.Sur, xd, S(262), C.Doux)
        H.Texte("Parler (maintenir)", P.Texte, xd, S(286) + (S(38) - LH.Texte) / 2, C.Texte)
        H.Texte("Couper / rétablir", P.Texte, xd, S(332) + (S(38) - LH.Texte) / 2, C.Texte)
        H.Texte("Clic : choisir une touche ou un bouton de souris · clic droit : effacer", P.Petit, xd, S(378), C.Doux)
        H.Texte("RÉCEPTION", P.Sur, xd, S(418), C.Doux)
    end
    -- canaux (2 colonnes)
    local col = (gauche - S(8)) / 2
    for i, c in ipairs(CR.Canaux) do
        local b = vgui.Create("DButton", p)
        b:SetText("")
        b:SetPos(((i - 1) % 2) * (col + S(8)), S(162) + math.floor((i - 1) / 2) * S(58))
        b:SetSize(col, S(50))
        b.v = 0
        b.Paint = function(self, w, h)
            local actif = R.f == c.f
            self.v = U.Approche(self.v, actif and 1 or (self:IsHovered() and 0.4 or 0), 14)
            H.Boite(0, 0, w, h, S(12), H.Melange(C.Carte, C.Actif, self.v))
            if actif then H.Boite(0, S(12), S(3), h - S(24), S(2), C.Bleu) end
            H.Texte(c.nom, P.Gras, S(16), S(8), C.Texte)
            local acces = c.officier and "officiers" or (c.spe and ("spécialité " .. ((LPPolice.Config.Specialites[c.spe] or {}).nom or c.spe)))
                or (c.corps and (c.corps.raid and "RAID" or "réservé")) or "tous les agents"
            H.Texte(FormatFreq(c.f) .. " MHz · " .. acces, P.Petit, S(16), S(10) + LH.Gras, C.Gris)
            -- nombre d'agents sur ce canal
            local n = R.comptes[c.f]
            local txt = agents(n)
            local pw = H.Largeur(txt, P.Label) + S(18)
            H.Boite(w - pw - S(12), (h - S(24)) / 2, pw, S(24), S(12), (n or 0) > 0 and C.VertF or C.Champ)
            H.Texte(txt, P.Label, w - S(12) - pw / 2, (h - LH.Label) / 2, (n or 0) > 0 and C.VertC or C.Doux, 255, 1)
        end
        b.DoClick = function() R.Regler(c.f) surface.PlaySound("ui/buttonclick.wav") end
    end
    -- fréquence libre
    local champ = U.Champ(p, "ex. 142.5")
    champ.indication = "ex. 142.5"
    champ:SetPos(xd, S(162))
    champ:SetSize(wd - S(128), S(40))
    local regler = U.Bouton(p, "Régler", "primaire", function()
        local v = LPPolice.LireFreq(champ:GetText())
        if not v or v < CR.Min or v > CR.Max then return H.Notifier("Fréquence entre " .. FormatFreq(CR.Min) .. " et " .. FormatFreq(CR.Max) .. ".", 1) end
        R.Regler(v)
    end)
    regler:SetPos(xd + wd - S(120), S(162))
    regler:SetSize(S(120), S(40))
    champ.OnEnter = function() regler.DoClick(regler) end
    -- touches
    local b1 = binder(p, cvParler, "Choisir…")
    b1:SetPos(xd + wd - S(200), S(286)) b1:SetSize(S(200), S(38))
    local b2 = binder(p, cvCouper, "Choisir…")
    b2:SetPos(xd + wd - S(200), S(332)) b2:SetSize(S(200), S(38))
    -- couper / rétablir (le bouton « effets radio » est retiré, demande du 19/10)
    local muet = U.Bouton(p, R.muet and "Rétablir la radio" or "Couper la radio", "neutre", function() R.Muet(not R.muet) end)
    muet.Think = function(self) self.texte = R.muet and "Rétablir la radio" or "Couper la radio" end
    muet:SetPos(xd, S(440)) muet:SetSize(wd, S(38))
end

if LPPolice.TabletteUI and LPPolice.TabletteUI.Constructeurs then
    LPPolice.TabletteUI.Constructeurs.radio = pageRadio
end

-- ouvre la tablette sur la page Radio (commande lp_police_radio)
function LPPolice.OuvrirRadio()
    if not LPPolice.EstAgent(LocalPlayer()) then return H.Notifier("La radio police est réservée aux agents en service.", 1) end
    local T = LPPolice.TabletteUI
    if T and IsValid(T.voile) and T.Aller then T.Aller("radio") elseif LPPolice.OuvrirTablette then LPPolice.OuvrirTablette("radio") end
end
concommand.Add("lp_police_radio", function() LPPolice.OuvrirRadio() end)

