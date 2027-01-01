-- oink.industries
-- lua source: addons/lp_pompiers/lua/lp_pompiers/cl_radio.lua
--[[-------------------------------------------------------------------------
    lp_pompiers : radio des sapeurs-pompiers (client) — séparée de la radio police
    Réglages : page « Radio » de la tablette (ou lp_pompiers_radio).
    Touches : les mêmes que la radio police (convars lp_radio_parler / lp_radio_couper) — on n'est
    jamais pompier et policier en même temps. Fréquence habituelle : lp_pompiers_radio_frequence.
---------------------------------------------------------------------------]]
local H = LPHud
if not H then return end
local U = LPPompiers.UI
local C, S = U.C, U.S
local CR = LPPompiers.Config.Radio
local OP, EVT = LPPompiers.RADIO, LPPompiers.RADIO_EVT
local FormatFreq = LPPompiers.FormatFreq

local R = LPPompiers.RadioUI or {}
LPPompiers.RadioUI = R
R.muet = R.muet or false
R.tx = false
R.parleurs = R.parleurs or {}
R.flash = 0
R.comptes = R.comptes or {}

local function convar(nom, defaut, aide)
    return GetConVar(nom) or CreateClientConVar(nom, defaut, true, false, aide)
end
local cvParler = convar("lp_radio_parler", "", "Touche radio : parler (maintenir). Ex. : CAPSLOCK, MOUSE4, T")
local cvCouper = convar("lp_radio_couper", "", "Touche radio : couper / rétablir la réception")
local cvVolume = convar("lp_radio_volume", "0.8", "Volume du bip radio (0 à 1)")
local cvFreq = convar("lp_pompiers_radio_frequence", FormatFreq(CR.Defaut), "Fréquence radio pompiers habituelle")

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
cvars.AddChangeCallback("lp_radio_parler", lireTouches, "LPPompiers.Radio")
cvars.AddChangeCallback("lp_radio_couper", lireTouches, "LPPompiers.Radio")
function R.NomTouche(c) return (c and c > 0) and string.upper(input.GetKeyName(c) or "?") or "—" end

local function entrave(lp) return lp:GetNW2Bool("LP_Serflex", false) end
function R.Dispo()
    local lp = LocalPlayer()
    return IsValid(lp) and LPPompiers.EnService(lp) and not entrave(lp) and R.f ~= nil
end
function R.NomCanal(f)
    local c = f and LPPompiers.CanalRadio(f)
    return c and c.nom or "Fréquence libre"
end

local function envoyer(op, ecrire)
    net.Start("LPPompiers.Radio")
        net.WriteUInt(op, 3)
        if ecrire then ecrire() end
    net.SendToServer()
end
function R.Regler(f) envoyer(OP.REGLER, function() net.WriteUInt(f, 16) end) end
function R.Muet(v) envoyer(OP.MUET, function() net.WriteBool(v) end) end
function R.DemanderComptes() envoyer(OP.COMPTES) end

local function bip()
    local v = math.Clamp(cvVolume:GetFloat(), 0, 1)
    if v > 0 then U.JouerSon(CR.Bip, (CR.BipSecours or {})[2], v) end
end

local function micro(oui)
    if permissions and permissions.EnableVoiceChat then permissions.EnableVoiceChat(oui)
    else RunConsoleCommand(oui and "+voicerecord" or "-voicerecord") end
end
local dernierAppui = 0
function R.Emettre(oui)
    if oui == R.tx then return end
    if oui then
        if RealTime() - dernierAppui < 0.25 then return end
        dernierAppui = RealTime()
        R.tx = true
        envoyer(OP.PARLER)
        micro(true)
    else
        R.tx = false
        micro(false)
        envoyer(OP.ARRET)
        bip()
    end
end

net.Receive("LPPompiers.RadioEvt", function()
    local typ = net.ReadUInt(3)
    if typ == EVT.ETAT then
        local f, muet, initial = net.ReadUInt(16), net.ReadBool(), net.ReadBool()
        local frequence = f > 0 and f or nil
        local change = frequence ~= R.f or muet ~= R.muet
        if change then R.flash = RealTime() + 3 end
        R.f, R.muet = frequence, muet
        if R.f then RunConsoleCommand("lp_pompiers_radio_frequence", FormatFreq(R.f)) end
        if initial then
            local voulu = LPPompiers.LireFreq(cvFreq:GetString())
            if voulu and voulu ~= f and voulu >= CR.Min and voulu <= CR.Max then R.Regler(voulu) end
        end
        if change then R.parleurs = {} end
    elseif typ == EVT.DEBUT then
        local uid, lib = net.ReadUInt(32), net.ReadString()
        if R.muet then return end
        R.parleurs[uid] = { lib = lib, t0 = RealTime() }
    elseif typ == EVT.FIN then
        local uid = net.ReadUInt(32)
        if not R.parleurs[uid] then return end
        R.parleurs[uid] = nil
        bip()
    elseif typ == EVT.COMPTES then
        local n = net.ReadUInt(8)
        local c = {}
        for _ = 1, n do local f = net.ReadUInt(16) c[f] = net.ReadUInt(8) end
        R.comptes = c
    end
end)

local couperBas = false
hook.Add("Think", "LPPompiers.Radio", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local dispo = R.Dispo()
    if not dispo and not R.tx and not next(R.parleurs) then return end   -- pas pompier : rien à faire
    local libre = not gui.IsGameUIVisible() and vgui.GetKeyboardFocus() == nil
    local bas = dispo and libre and touches.parler > 0 and input.IsButtonDown(touches.parler)
    if bas ~= R.tx then R.Emettre(bas) end
    local c = dispo and libre and touches.couper > 0 and input.IsButtonDown(touches.couper)
    if c and not couperBas then R.Muet(not R.muet) surface.PlaySound("buttons/lightswitch2.wav") end
    couperBas = c
    if not dispo and next(R.parleurs) then R.parleurs = {} end
end)

hook.Add("HUDPaint", "LPPompiers.Radio", function()
    local lp = LocalPlayer()
    if not IsValid(lp) or not LPPompiers.EnService(lp) then return end
    local P, LH = U.P, U.LH
    local t = RealTime()
    local parle = next(R.parleurs) ~= nil
    local sansTouche = touches.parler == 0
    if not (R.tx or parle or R.muet or sansTouche or t < R.flash) then return end
    local x, w = ScrW() - S(300) - S(18), S(300)
    local y = math.floor(ScrH() * 0.56)
    local h = S(46)
    local titre, sous, coul, ico
    if R.tx then titre, sous, coul, ico = "Émission · " .. FormatFreq(R.f or 0), R.NomCanal(R.f), C.Accent, "mic"
    elseif R.muet then titre, sous, coul, ico = "Radio coupée · " .. FormatFreq(R.f or 0), "Rétablir : " .. R.NomTouche(touches.couper) .. " ou tablette", C.Doux, "mute"
    else titre, sous, coul, ico = "Radio pompiers · " .. FormatFreq(R.f or 0), R.NomCanal(R.f), C.VertC, "mic" end
    if sansTouche and not R.tx and not parle then sous = "Choisis ta touche : tablette → Radio" end
    local disposition = LPHud and LPHud.Disposition
    if disposition then disposition.Debut("radioPompiers", x, y, w, h + math.min(3, table.Count(R.parleurs))*S(34), 1, 0) end
    H.BoiteBord(x, y, w, h, S(14), C.Fond, R.tx and C.Accent or C.Bord, 230)
    local pulse = R.tx and (0.6 + 0.4 * math.sin(t * 8)) or 1
    H.Rond(x + S(24), y + h / 2, S(13), coul, 60 * pulse)
    H.Icone(ico, x + S(24), y + h / 2, S(14), coul, 255 * pulse)
    H.Texte(titre, P.Gras, x + S(44), y + S(7), C.Texte)
    H.Texte(H.Couper(sous, P.Petit, w - S(56)), P.Petit, x + S(44), y + S(9) + LH.Gras, C.Gris)
    local yy, n = y + h + S(6), 0
    for _, pp in pairs(R.parleurs) do
        n = n + 1
        if n > 3 then break end
        local ph = S(30)
        H.Boite(x, yy, w, ph, S(10), C.Fond, 215)
        local o = 0.5 + 0.5 * math.sin((t - pp.t0) * 9)
        for i = 0, 2 do H.Boite(x + S(14) + i * S(5), yy + ph / 2 - S(3) - S(5) * o * (i == 1 and 1 or 0.6), S(3), S(6) + S(10) * o * (i == 1 and 1 or 0.6), S(1.5), C.VertC) end
        H.Texte(H.Couper(pp.lib, P.Petit, w - S(46)), P.Petit, x + S(36), yy + (ph - LH.Petit) / 2, C.Texte)
        yy = yy + ph + S(4)
    end
    if disposition then disposition.Fin() end
end)

---------------------------------------------------------------- page « Radio » de la tablette
local function binder(parent, cv)
    local b = vgui.Create("DBinder", parent)
    b:SetValue(code(cv))
    b:SetText("")
    b.UpdateText = function(self) self:SetText("") end
    local clic = b.DoClick
    b.DoClick = function(self) clic(self) self:SetText("") end
    b.Paint = function(self, w, h)
        local actif = self.Trapping
        H.Boite(0, 0, w, h, h / 2, actif and C.Accent or C.Champ)
        local t = actif and "Appuie sur une touche…" or (code(cv) > 0 and R.NomTouche(code(cv)) or "Choisir…")
        H.Texte(t, U.P.Bouton, w / 2, (h - U.LH.Bouton) / 2, actif and C.Blanc or C.Texte, 255, 1)
        return true
    end
    b:SetTooltip("Clic : choisir une touche ou un bouton de souris")
    b.OnChange = function(_, num)
        if num == KEY_ESCAPE then num = 0 end
        RunConsoleCommand(cv:GetName(), (num and num > 0) and (input.GetKeyName(num) or "") or "")
    end
    return b
end

local function pageRadio(p)
    local T = LPPompiers.TabletteUI
    local O = T.Outils
    local P, LH = U.P, U.LH
    O.entete(p, "Radio", "Radio des sapeurs-pompiers (séparée de la police) · touches communes avec la radio police")
    R.DemanderComptes()
    local prochain = RealTime() + 2
    p.Think = function() if RealTime() >= prochain then prochain = RealTime() + 2 R.DemanderComptes() end end
    local function agents(n) if not n then return "…" end return n .. (n > 1 and " pompiers" or " pompier") end
    local W = p:GetWide()
    local gauche = math.floor((W - S(24)) * 0.56)
    local xd = gauche + S(24)
    local wd = W - xd
    p.Paint = function(self)
        self.PaintEntete()
        O.carte(0, S(58), W, S(64), 255)
        H.Rond(S(34), S(90), S(16), R.muet and C.Doux or C.VertC, 50)
        H.Icone(R.muet and "mute" or "mic", S(34), S(90), S(16), R.muet and C.Doux or C.VertC)
        local etat = R.f and (FormatFreq(R.f) .. " MHz · " .. R.NomCanal(R.f)) or "Réglage en cours…"
        H.Texte(etat, P.Moyen, S(62), S(70), C.Texte)
        H.Texte((R.muet and "Radio coupée : tu n'entends plus la radio (tu peux toujours parler)" or (R.tx and "Émission en cours" or "En écoute"))
            .. (R.f and (" · " .. agents(R.comptes[R.f]) .. " sur cette fréquence") or ""), P.Petit, S(62), S(72) + LH.Moyen, R.muet and C.Doux or (R.tx and C.AccentC or C.Gris))
        H.Texte("CANAUX", P.Sur, 0, S(140), C.Doux)
        H.Texte("FRÉQUENCE LIBRE · " .. FormatFreq(CR.Min) .. " → " .. FormatFreq(CR.Max), P.Sur, xd, S(140), C.Doux)
        H.Texte("MES TOUCHES", P.Sur, xd, S(262), C.Doux)
        H.Texte("Parler (maintenir)", P.Texte, xd, S(286) + (S(38) - LH.Texte) / 2, C.Texte)
        H.Texte("Couper / rétablir", P.Texte, xd, S(332) + (S(38) - LH.Texte) / 2, C.Texte)
        H.Texte("RÉCEPTION", P.Sur, xd, S(400), C.Doux)
    end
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
            if actif then H.Boite(0, S(12), S(3), h - S(24), S(2), C.Accent) end
            H.Texte(c.nom, P.Gras, S(16), S(8), C.Texte)
            local acces = c.officier and "officiers" or (c.medecin and "branche médecin" or "tous les pompiers")
            H.Texte(FormatFreq(c.f) .. " MHz · " .. acces, P.Petit, S(16), S(10) + LH.Gras, C.Gris)
            local n = R.comptes[c.f]
            local txt = agents(n)
            local pw = H.Largeur(txt, P.Label) + S(18)
            H.Boite(w - pw - S(12), (h - S(24)) / 2, pw, S(24), S(12), (n or 0) > 0 and C.VertF or C.Champ)
            H.Texte(txt, P.Label, w - S(12) - pw / 2, (h - LH.Label) / 2, (n or 0) > 0 and C.VertC or C.Doux, 255, 1)
        end
        b.DoClick = function() R.Regler(c.f) surface.PlaySound("ui/buttonclick.wav") end
    end
    local champ = U.Champ(p, "ex. 231.5")
    champ:SetPos(xd, S(162)) champ:SetSize(wd - S(128), S(40))
    local regler = U.Bouton(p, "Régler", "primaire", function()
        local v = LPPompiers.LireFreq(champ:GetText())
        if not v or v < CR.Min or v > CR.Max then return H.Notifier("Fréquence entre " .. FormatFreq(CR.Min) .. " et " .. FormatFreq(CR.Max) .. ".", 1) end
        R.Regler(v)
    end)
    regler:SetPos(xd + wd - S(120), S(162)) regler:SetSize(S(120), S(40))
    champ.OnEnter = function() regler.DoClick(regler) end
    local b1 = binder(p, cvParler) b1:SetPos(xd + wd - S(200), S(286)) b1:SetSize(S(200), S(38))
    local b2 = binder(p, cvCouper) b2:SetPos(xd + wd - S(200), S(332)) b2:SetSize(S(200), S(38))
    local muet = U.Bouton(p, R.muet and "Rétablir la radio" or "Couper la radio", "neutre", function() R.Muet(not R.muet) end)
    muet.Think = function(self) self.texte = R.muet and "Rétablir la radio" or "Couper la radio" end
    muet:SetPos(xd, S(422)) muet:SetSize(wd, S(38))
end
LPPompiers.TabletteUI.Constructeurs.radio = pageRadio

concommand.Add("lp_pompiers_radio", function()
    if not LPPompiers.EnService(LocalPlayer()) then return H.Notifier("La radio pompiers est réservée aux pompiers en service.", 1) end
    local T = LPPompiers.TabletteUI
    if IsValid(T.voile) and T.Aller then T.Aller("radio") else LPPompiers.OuvrirTablette("radio") end
end)

