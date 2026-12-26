-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/lbdh_entrainements/client/soins/50_choix.lua
-- client/soins/50_choix.lua : lit vide, [E] d'un médecin : choix du niveau du blessé d'entraînement. Trois cartes
-- (Brancardier, Infirmier, Docteur) ; celles au-dessus du poste médical du joueur sont verrouillées (le serveur
-- revérifie). Le délai entre deux demandes s'affiche et grise les cartes (sablier sur la pastille).
-- Un blessé demandé est toujours du niveau choisi (B.NouveauBlesse) : la pastille « Récompenses × m » est tenue. Fermeture à la distance, à la mort, si le lit est pris.
local E = LBDH_ENTR
local B = E.Soins
local K = E.UI
local UI = Limule.UI
local S = UI.S
local P = B.CL
local A = E.A

local ICONES = { "bandaids", "first-aid-kit", "stethoscope" }

local function peindreNiveau(s, w, h)
    local C = UI.Colors
    local actif = s:IsEnabled()
    local hov = UI.Anim(s, "h", (s:IsHovered() and actif) and 1 or 0, 16)
    local fond = UI.LerpColor(UI.PC(s, "bg"), hov, C.Surface1, C.Surface2)
    local bord = UI.LerpColor(UI.PC(s, "bd"), hov, C.Line, C.Accent)
    K.Cadre(0, 0, w, h, S(12), fond, bord)

    -- éteinte : verrouillée (poste trop bas) ou en attente du délai entre deux demandes (sablier)
    local attend = not actif and not s.verrou
    local eteint = s.verrou or attend
    local x = S(22)
    local y = S(22)
    UI.Dot(x + S(26), y + S(26), S(52), UI.Mix(C.Surface2, eteint and C.Text3 or C.Accent, 0.16))
    UI.DrawIcon(ICONES[s.niv], x + S(26), y + S(26), 24, eteint and C.Text3 or C.Accent, "bold")
    y = y + S(52) + S(18)
    K.Texte(K.T(B.NomNiveau(s.niv)), 25, 700, x, y, attend and C.Text3 or C.Text)
    y = y + UI.LineH(K.Font(25, 700)) + S(8)
    K.Paragraphe(P.L("ui.ch_desc" .. s.niv), 15, 500, x, y, w - x * 2, attend and C.Text3 or C.Text2)

    local py = h - S(22) - S(30)
    if s.verrou then
        UI.DrawIcon("lock-simple", x + S(8), py + S(15), 16, C.Warn, "bold")
        K.TexteMid(P.L("ui.ch_reserve", { niv = K.T(B.NomNiveau(s.niv)) }), 15, 600, x + S(24), py + S(15), C.Warn)
    else
        local t = P.L("ui.ch_mult", { m = P.Nombre(B.Config.NiveauMult[s.niv] or 1) })
        local f = K.Font(15, 700)
        local ix = attend and S(26) or 0
        local pw = UI.TextW(t, f) + S(24) + ix
        UI.Pill(x, py, pw, S(30), UI.Mix(C.Surface2, attend and C.Text3 or C.Accent, attend and 0.08 or 0.14))
        if attend then UI.DrawIcon("hourglass", x + S(21), py + S(15), 16, C.Text3, "bold") end
        UI.TextMid(t, f, x + S(12) + ix, py + S(15), attend and C.Text3 or C.AccentText)
    end
    return true
end

function P.Choix(d)
    local lit = d.lit
    if not IsValid(lit) then return end
    local finAttente = CurTime() + d.attente
    local fen = K.Fenetre({
        titre = P.L("ui.ch_titre"),
        sousTitre = P.L("ui.ch_sous", { camp = K.T(B.CampCle(d.camp, "nom")) }),
        icone = "first-aid",
        largeur = 900, hauteur = 440,
    })
    local corps = fen:Corps()

    local pied = P.Texte(corps, 15, 500, "Text2")
    pied:Dock(BOTTOM)
    pied.icone = "info"
    pied.Think = function(s)
        local r = math.ceil(finAttente - CurTime())
        s.couleur = r > 0 and "Warn" or "Text2"
        s:SetTexte(r > 0 and P.L("ui.ch_attente", { n = r }) or P.L("ui.ch_aide"))
    end

    local rang = vgui.Create("Panel", corps)
    rang:Dock(FILL)
    rang:DockMargin(0, S(4), 0, S(16))
    rang.cartes = {}
    rang.PerformLayout = function(s, w, h)
        local gap = S(14)
        local cw = math.floor((w - 2 * gap) / 3)
        for i, c in ipairs(s.cartes) do
            c:SetPos((i - 1) * (cw + gap), 0)
            c:SetSize(cw, h)
        end
    end
    for i = 1, 3 do
        local c = vgui.Create("LimuleUIButton", rang)
        c.niv, c.verrou = i, i > d.max
        c.Paint = peindreNiveau
        c.DoClick = function()
            if not IsValid(lit) then return fen:Fermer() end
            A.Net.SendToServer("soins.demander", { lit = lit, niveau = i })
            fen:Fermer()
        end
        c:SetEnabled(not c.verrou and d.attente <= 0)
        rang.cartes[i] = c
    end

    -- lit parti, pris ou trop loin : on ferme ; fin du délai : les cartes se débloquent
    corps.Think = function(s)
        if (s._prochain or 0) > CurTime() then return end
        s._prochain = CurTime() + 0.25
        local lp = LocalPlayer()
        if not IsValid(lit) or lit:GetOccupe() or not IsValid(lp)
            or lp:GetPos():Distance(lit:GetPos()) > B.Config.Portee + 40 then
            fen:Fermer()
            return
        end
        local pret = CurTime() >= finAttente
        for _, c in ipairs(rang.cartes) do
            local voulu = pret and not c.verrou
            if c:IsEnabled() ~= voulu then c:SetEnabled(voulu) end
        end
    end
    return fen
end

A.Net.Receive("soins.choix", function(d) P.Choix(d) end)

