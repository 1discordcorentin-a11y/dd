-- oink.industries
-- lua source: addons/lbdh_activite/lua/lbdh_activite/cl_vote.lua
--[[ LBDH Activité du front — panneau de vote (colonne droite du HUD). CLIENT.

     Refait le 10/11 avec les composants de LimuleLib v3 seulement :
       - les deux boutons sont des LimuleUIButton (icône Phosphor, survol, enfoncement et son par la lib) ;
       - la boîte, la barre d'accent et la jauge sont en UI.RoundRect, les textes en UI.TextMid avec UI.Font aux
         tailles sûres (13, 14, 20), sans capitales ;
       - couleurs lues dans UI.Colors au dessin, tailles en UI.S (repère 1920x1080).
     Avant : DPanel et DButton peints à la main avec les polices et les couleurs de l'ancienne lib (v2).

     La disposition validée ne change pas : question et chrono en haut, décompte, Oui et Non côte à côte, aide,
     jauge du temps restant en bas, barre d'accent à gauche. Colonne droite du HUD, posé sous le cadre NLR et
     sous la liste des membres du cadre Escouade, pour ne rien couvrir.
     Pas de MakePopup : le panneau ne vole ni la souris ni le clavier. On clique avec le curseur de DarkRP (F3),
     ou on vote au chat : !oui / !non. Avec cl_drawhud 0 il ne dessine plus rien et revient avec cl_drawhud 1.
     Sans la lib v3 : pas de panneau ; l'annonce du serveur dans le chat et !oui / !non suffisent pour voter. ]]

local A = LBDH_Activite

-- Sans la lib seulement (avec elle : UI.Sound).
local SON_VOTE_REPLI = "buttons/blip1.wav"

local function PeutVoter()
    return A.Camp(LocalPlayer()) ~= nil
end

local function Envoyer(oui)
    net.Start("LBDH_Activite_Voter")
        net.WriteBool(oui)
    net.SendToServer()
end

--[[ Place dans la colonne du HUD. Le cadre NLR, juste au-dessus, est posé en fractions d'écran (repère 2560x1440,
     il finit à 355/1440 de la hauteur) : même règle ici pour la POSITION, sinon un joueur qui change l'échelle
     de la lib verrait le panneau glisser sur lui. Les TAILLES, elles, sont en UI.S : le panneau ne grandit que
     vers la gauche et vers le bas (contrôlé dans l'aperçu aux échelles 0,75 et 1,5, et en 1280x720). ]]
local function MargeDroite() return math.Round(ScrW() * 25 / 2560) end
local function Haut() return math.Round(ScrH() * 375 / 1440) end

--[[ Bas du cadre Escouade (ww2_squads/client/40_hud.lua). Depuis sa refonte du 09/11 il liste les membres et
     descend dans la colonne : à partir de trois membres il passait SOUS le panneau de vote, qui les cachait.
     Le panneau se pose donc sous la liste. Mêmes mesures que ce fichier, à reprendre ici s'il change :
     haut S(150), en-tête et jauge S(56) + S(16), puis S(26) par membre. Sans escouade ou sans l'addon : 0. ]]
local function BasEscouade(UI)
    local e = WW2Squads and WW2Squads.ClientSquad
    if not istable(e) or not istable(e.members) then return 0 end
    local S = UI.S
    return S(150) + S(56) + S(16) + table.Count(e.members) * S(26)
end

local function Place(UI, W)
    return ScrW() - W - MargeDroite(), math.max(Haut(), BasEscouade(UI) + UI.S(10))
end

local cvHUD = GetConVar("cl_drawhud")

--[[---------------------------------------------------------------------------
    Panneau
-----------------------------------------------------------------------------]]

local function Creer(UI)
    local S = UI.S
    -- 25 de plus que les cadres voisins (225) : la question, le décompte et l'aide tiennent aussi en anglais
    local W, H = S(250), S(132)
    local gauche, droite = S(18), S(13)
    local dedans = W - gauche - droite
    local rayon = S(10)
    local barre = S(5)

    local p = vgui.Create("Panel")
    p:SetSize(W, H)
    p:SetPos(Place(UI, W))
    p:SetMouseInputEnabled(true)
    p:SetKeyboardInputEnabled(false)
    p:SetAlpha(0)
    p:AlphaTo(255, 0.2, 0)

    p.Paint = function(self, w, h)
        if self.hudCoupe then return end
        local C = UI.Colors
        local V, now = A.Vote, CurTime()

        -- boîte ; la barre d'accent est le bord gauche d'un fond d'accent que la surface recouvre
        UI.RoundRect(0, 0, w, h, rayon, C.Line)
        UI.RoundRect(1, 1, barre + rayon * 2, h - 2, rayon - 1, C.Accent)
        UI.RoundRectEx(1 + barre, 1, w - 2 - barre, h - 2, rayon - 1, C.Surface1, false, true, false, true)

        -- question et chrono
        local chrono = A.Chrono(V.fin - now)
        local pc = UI.Font(14, 600)
        UI.TextMid(chrono, pc, w - droite, S(24), C.Text2, TEXT_ALIGN_RIGHT)
        -- La question s'arrête avant le chrono. Les textes sont traduits ici (A.T) : UI.TextMidFit coupe ce qui
        -- dépasse, et un texte coupé ne serait plus reconnu par la version anglaise.
        UI.TextMidFit(p, A.T("Lancer l'actif ?"), UI.Font(20, 700), gauche, S(23),
            dedans - UI.TextW(chrono, pc) - S(8), C.Text)

        -- décompte
        local exprimes = V.oui + V.non
        local minimum = math.ceil(V.eligibles * V.participation / 100)
        local ligne = string.format("%d vote%s sur %d", exprimes, exprimes > 1 and "s" or "", V.eligibles)
        if minimum > 0 then ligne = ligne .. " · minimum " .. minimum end
        UI.TextMidFit(p, A.T(ligne), UI.Font(13, 500), gauche, S(47), dedans, C.Text2)

        -- aide sous les boutons
        local aide
        if not PeutVoter() then
            aide = "Réservé aux soldats des 2 camps"
        elseif V.monVote == 0 then
            aide = "F3 pour cliquer · !oui / !non"
        else
            aide = "Vote enregistré · modifiable"
        end
        UI.TextMidFit(p, A.T(aide), UI.Font(13, 500), gauche, S(109), dedans, C.Text3)

        -- jauge du temps restant
        local total = math.max(1, (A.Cfg().DureeVote or 60))
        local ratio = math.Clamp((V.fin - now) / total, 0, 1)
        local jw, jh = dedans, S(3)
        local jy = h - jh - S(9)
        UI.RoundRect(gauche, jy, jw, jh, jh, C.Surface3)
        UI.RoundRect(gauche, jy, jw * ratio, jh, jh, C.Accent)
    end

    -- Oui / Non : vert et rouge du thème ; le choix du joueur est plein, l'autre reste gris avec son texte en couleur.
    local ecart = S(8)
    local bw = math.floor((dedans - ecart) / 2)
    local bh = S(34)

    local function Bouton(oui, x)
        local b = vgui.Create("LimuleUIButton", p)
        b:SetIcon(oui and "check" or "x")
        b.oui = oui
        b:SetPos(x, S(60))
        b.DoClick = function()
            if not PeutVoter() then return end
            Envoyer(oui)
        end
        return b
    end
    local boutons = { Bouton(true, gauche), Bouton(false, gauche + bw + ecart) }

    -- Libellés, couleurs et état des boutons, place sous le cadre Escouade : à chaque message de vote, et deux
    -- fois par seconde (changement de poste, d'escouade, de thème ou de langue pendant le vote).
    function p:Rafraichir()
        local C = UI.Colors
        local V = A.Vote
        local peut = PeutVoter()
        local x, y = Place(UI, W)
        local px, py = self:GetPos()
        if x ~= px or y ~= py then self:SetPos(x, y) end
        for _, b in ipairs(boutons) do
            local base = b.oui and C.Ok or C.Bad
            local choisi = V.monVote == (b.oui and 1 or 2)
            if choisi then
                b:SetColors(base, UI.Mix(base, C.Text, 0.14), b.oui and C.OnAccent or C.OnBad)
            else
                b:SetColors(C.Surface3, C.Hover, base)
            end
            b:SetLabel(A.T(b.oui and "Oui" or "Non") .. "  " .. (b.oui and V.oui or V.non))
            b:SetSize(bw, bh) -- SetLabel ajuste la largeur au texte : on la repose
            b:SetEnabled(peut)
        end
        self.prochain = RealTime() + 0.5
    end

    --[[ HUD coupé (cl_drawhud 0) : le panneau reste visible pour le moteur. Caché par SetVisible, son Think ne
         tournerait plus et rien ne le ferait revenir à cl_drawhud 1. Il ne dessine donc rien (Paint sort tout de
         suite), cache ses deux boutons et laisse passer la souris ; !oui / !non marchent toujours. ]]
    local function SuivreHUD()
        local coupe = cvHUD ~= nil and not cvHUD:GetBool()
        if p.hudCoupe == coupe then return end
        p.hudCoupe = coupe
        for _, b in ipairs(boutons) do b:SetVisible(not coupe) end
        p:SetMouseInputEnabled(not coupe)
    end

    p.Think = function(self)
        SuivreHUD()
        if RealTime() >= (self.prochain or 0) then self:Rafraichir() end
    end

    p:Rafraichir()
    SuivreHUD()
    return p
end

--[[---------------------------------------------------------------------------
    Ouverture / fermeture (appelé par cl_activite.lua à chaque message de vote)
-----------------------------------------------------------------------------]]

function A.OnVote(etaitOuvert, ouvert)
    if ouvert then
        if IsValid(A.PanneauVote) then
            A.PanneauVote:Rafraichir()
            return
        end
        local UI = A.UIv3()
        if UI then
            A.PanneauVote = Creer(UI)
            if not etaitOuvert then UI.Sound("notif_info") end
        elseif not etaitOuvert then
            surface.PlaySound(SON_VOTE_REPLI)
        end
    elseif IsValid(A.PanneauVote) then
        local p = A.PanneauVote
        A.PanneauVote = nil
        p:AlphaTo(0, 0.3, 0, function() if IsValid(p) then p:Remove() end end)
    end
end

-- Écran ou échelle de la lib changés : le panneau est refait à la bonne taille.
local function Refaire()
    if not IsValid(A.PanneauVote) then return end
    A.PanneauVote:Remove()
    A.PanneauVote = nil
    if A.Vote and A.Vote.ouvert then A.OnVote(true, true) end
end
hook.Add("OnScreenSizeChanged", "LBDH_Activite_Vote", Refaire)
hook.Add("Limule.UI.ScaleChanged", "LBDH_Activite_Vote", Refaire)

-- Rechargement à chaud : l'ancien panneau garde les anciennes méthodes.
if IsValid(A.PanneauVote) then
    A.PanneauVote:Remove()
    A.PanneauVote = nil
end
if A.Vote and A.Vote.ouvert then A.OnVote(true, true) end

