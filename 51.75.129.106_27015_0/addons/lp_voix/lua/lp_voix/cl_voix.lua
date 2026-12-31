-- oink.industries
-- lua source: addons/lp_voix/lua/lp_voix/cl_voix.lua
--[[-------------------------------------------------------------------------
    LP Voix : client
    - Touche (M par défaut, lp_voix_touche <touche>) : Normal → Crier → Chuchotement → Normal…
      Commande pour un bind : lp_voix (mode suivant) ou lp_voix 1 | 2 | 3.
    - Le mode choisi est retenu d'une connexion à l'autre (lp_voix_prefere).
    - Indicateur : pastille ronde à droite de la capsule du HUD, 3 barres = portée (1 chuchotement, 3 crier),
      vertes quand le micro est ouvert. Au changement, elle s'élargit 2 s pour afficher le nom du mode.
      lp_voix_hud 0 pour la masquer. Sans lp_hud : simple notification au changement.
---------------------------------------------------------------------------]]
local V = LPVoix
local cfg = V.Config
local floor, min = math.floor, math.min

local cvTouche = CreateClientConVar("lp_voix_touche", cfg.ToucheDefaut, true, false, "Touche pour changer la portée de la voix (ex. M, F3, KP_PLUS)")
local cvPref = CreateClientConVar("lp_voix_prefere", tostring(cfg.Defaut), true, false, "Dernier mode de voix choisi (1 chuchotement, 2 normal, 3 crier)")
local cvHud = CreateClientConVar("lp_voix_hud", "1", true, false, "Indicateur de portée de la voix (0 / 1)")

local mode = cfg.Defaut
local changeA = 0            -- RealTime du dernier changement (libellé affiché)
local prochain = 0

function V.Mode() return mode end
function V.NomLocal() return V.Nom(mode) end

---------------------------------------------------------------- demande au serveur
local function demander(m, silencieux)
    m = V.ModeValide(m)
    if not m then return end
    local t = RealTime()
    if t < prochain then return end
    prochain = t + cfg.Delai + 0.05
    net.Start("LPVoix.Mode")
        net.WriteUInt(m, 2)
    net.SendToServer()
    if m ~= mode then
        mode = m                           -- affiché tout de suite, confirmé par le serveur
        RunConsoleCommand("lp_voix_prefere", tostring(m))
        if not silencieux then
            changeA = t
            local lp = LocalPlayer()
            if IsValid(lp) and cfg.Son then lp:EmitSound(cfg.Son, 75, 125, cfg.VolumeSon, CHAN_STATIC) end
            if not LPHud or not cvHud:GetBool() then
                notification.AddLegacy("Voix : " .. V.Nom(m) .. " (" .. cfg.Modes[m].metres .. " m)", NOTIFY_GENERIC, 2)
            end
        end
    end
end
V.Demander = demander

local function suivant() demander(mode % #cfg.Modes + 1) end

net.Receive("LPVoix.Mode", function()
    local m = V.ModeValide(net.ReadUInt(2))
    if m then mode = m end
end)

concommand.Add("lp_voix", function(_, _, args)
    if args[1] then demander(args[1]) else suivant() end
end)

-- à l'arrivée : le serveur part du mode par défaut, on lui redonne celui du joueur
local function envoyerPrefere()
    local p = V.ModeValide(cvPref:GetInt())
    if p and p ~= cfg.Defaut then prochain = 0 demander(p, true) end
end
hook.Add("Initialize", "LPVoix", function()
    timer.Create("LPVoix.Arrivee", 1, 0, function()
        if not IsValid(LocalPlayer()) then return end
        timer.Remove("LPVoix.Arrivee")
        timer.Simple(2, envoyerPrefere)
    end)
end)

---------------------------------------------------------------- touche
local codeTouche
function V.CodeTouche() return codeTouche end
local function lireTouche()
    local c = input.GetKeyCode(string.upper(string.Trim(cvTouche:GetString())))
    if not c or c <= 0 then c = input.GetKeyCode(cfg.ToucheDefaut) end
    codeTouche = (c and c > 0) and c or KEY_M
end
lireTouche()
cvars.AddChangeCallback("lp_voix_touche", lireTouche, "LPVoix")

local enfonce = false
hook.Add("Think", "LPVoix.Touche", function()
    local bas = input.IsKeyDown(codeTouche)
    if bas == enfonce then return end
    enfonce = bas
    if not bas then return end
    if gui.IsGameUIVisible() or gui.IsConsoleVisible() then return end
    local lp = LocalPlayer()
    if not IsValid(lp) or lp:IsTyping() then return end
    if IsValid(vgui.GetKeyboardFocus()) then return end      -- champ de texte (F4, téléphone, tablette…)
    if LPTuto and LPTuto.etape and LPTuto.etape ~= 4 then return end
    suivant()
    hook.Run("LPVoix_Touche", mode)
end)

---------------------------------------------------------------- indicateur
local polices
local largeur = 0            -- largeur animée de la partie libellé

hook.Add("HUDPaint", "LPVoix.Indicateur", function()
    local H = LPHud
    if not H or not H.S or not cfg.Indicateur.Actif or not cfg.Actif or not cvHud:GetBool() then return end
    local R = H.CapsuleRect
    if not R or FrameNumber() - (R.f or 0) > 2 or (R.a or 0) < 3 then return end   -- capsule masquée
    local S, C = H.S, H.Config.Couleurs
    if not polices then polices = H.Police("VoixLibelle", 700, 13) end

    local t = RealTime() - changeA
    local montrer = t < cfg.Indicateur.DureeLibelle
    local texte = V.Nom(mode) .. " · " .. cfg.Modes[mode].metres .. " m"
    local cible = montrer and (H.Largeur(texte, polices) + S(12)) or 0
    largeur = H.Lisser(largeur, cible, montrer and 14 or 10)
    if largeur < 0.5 then largeur = 0 end

    local h = S(32)
    local x = R.x + R.w + S(8)
    local y = floor(R.y + R.h / 2 - h / 2)
    local w = h + largeur
    local a = R.a
    local D = H.Disposition
    local px, py, k = x, y, 1
    if D then px, py, k = D.Debut("voix", x, y, w, h, 0, 0.5) end
    if LPTuto and LPTuto.etape == 7 then hook.Run("LPHud_Indicateur","voix",px,py,w*k,h*k) end
    H.BoiteBord(x, y, w, h, h / 2, C.Fond, C.Bord, a)

    -- 3 barres (portée), alignées en bas
    local bw, ecart = S(3), S(3)
    local hauteurs = { S(6), S(10), S(14) }
    local bx = floor(x + h / 2 - (bw * 3 + ecart * 2) / 2 + 0.5)
    local base = floor(y + h / 2 + S(7) + 0.5)
    local actif = H.MicroOuvert and H.MicroOuvert() and C.Vert or C.Texte
    for i = 1, 3 do
        local bh = hauteurs[i]
        H.Boite(bx + (i - 1) * (bw + ecart), base - bh, bw, bh, 1, i <= mode and actif or C.Separateur, a)
    end

    if largeur > S(14) then
        local la = a * min(1, (largeur - S(14)) / S(20))
        render.SetScissorRect(px, py, px + (w - S(6))*k, py + h*k, true)
        H.Texte(texte, polices, x + h - S(2), y + h / 2 - H.Hauteur(polices) / 2, C.Texte, la)
        render.SetScissorRect(0, 0, 0, 0, false)
    end
    if D then D.Fin() end
end)

