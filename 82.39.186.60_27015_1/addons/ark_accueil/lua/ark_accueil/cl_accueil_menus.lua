-- oink.industries
-- lua source: addons/ark_accueil/lua/ark_accueil/cl_accueil_menus.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- ============================================================================
--  LES MENUS : le nouveau ouvre lui-meme le menu des touches (N) puis son
--  escouade (K) ; une bulle explique. Deux menus seulement (Slayn, 12/12 :
--  « juste le menu des touches et le menu escouade ») ; se presenter est
--  l'etape d'apres, dans le parcours.
--
--  Rien n'est force : chaque invitation attend un moment puis passe a la
--  suivante, « Plus tard » ferme les bulles d'un menu, et `!tuto menus`
--  rejoue le tout quand on veut (sans rien envoyer au serveur).
--
--  Dans F4, un voile assombrit tout sauf l'onglet montre ; il laisse passer
--  la souris (on peut cliquer l'onglet a travers). La bulle seule prend la
--  souris, pour ses deux boutons.
--
--  Les panneaux sont crees a l'entree et retires a la sortie : aucun crochet
--  ne reste, et rien ne tourne hors du parcours.
-- ============================================================================

if not CLIENT then return end

local A = ARK_ACCUEIL
local S = A.S
local COL = A.COL

local NOM = "ARK_Accueil_Menus"
local ATTENTE = 45                      -- s d'invitation avant de passer au menu suivant

local function TouchesOuvert()
    if ARK_MENU and ARK_MENU.TouchesOuvert then return ARK_MENU.TouchesOuvert() and true or false end
    return ArkHUD ~= nil and IsValid(ArkHUD.BindMenu)
end
local function EscouadeOuvert()
    return ARK_Escouades and ARK_Escouades.MenuOuvert and ARK_Escouades.MenuOuvert() or false
end

local MENUS = {
    { id = "keybindings_menu", defaut = "N", invite = "Ouvre le menu des touches", sur = "TOUCHES", ouvert = TouchesOuvert,
      bulles = {
        { titre = "Tes touches", puces = { "Chaque menu a sa touche", "Change celles qui ne te vont pas" } },
      } },
    { id = "squad_menu", defaut = "K", invite = "Ouvre ton escouade", sur = "ESCOUADE", ouvert = EscouadeOuvert,
      bulles = {
        { titre = "Ton escouade", puces = { "Joue en groupe avec d'autres ninjas", "Invite-les depuis ce menu" } },
      } },
}

-- Les surtitres, ecrits une fois (rien n'est assemble pendant le dessin)
for i, menu in ipairs(MENUS) do
    menu.surInvite = "ACCUEIL · MENUS " .. i .. " / " .. #MENUS
    for j, bu in ipairs(menu.bulles) do
        bu.sur = #menu.bulles > 1 and (menu.sur .. " · " .. j .. " / " .. #menu.bulles) or menu.sur
    end
end

local M = nil                          -- le guide en cours
local hud, voile, bulle = nil, nil, nil

-- ── Le dessin ───────────────────────────────────────────────────────────────

local halo = nil
local function Halo()
    if halo == nil then
        local m = Material("ark_peche/ui/halo.png", "smooth")
        halo = (m and not m:IsError()) and m or false
    end
    return halo
end

--- Voile flou a bords fondus derriere un texte du HUD (jamais un bloc).
local function Voile(cx, cy, w, h, alpha)
    local m = Halo()
    if not m then return end
    surface.SetMaterial(m)
    surface.SetDrawColor(5, 8, 12, 215 * alpha / 255)
    surface.DrawTexturedRect(cx - w / 2, cy - h / 2, w, h)
end

--- Les segments de progression, centres sur `cx`.
local function Segments(cx, y, n, actif, alpha)
    local sw, g = S(26), S(5)
    local total = n * sw + (n - 1) * g
    local x0 = cx - total / 2
    for i = 1, n do
        if i < actif then surface.SetDrawColor(COL.GLACE.r, COL.GLACE.g, COL.GLACE.b, alpha)
        elseif i == actif then surface.SetDrawColor(COL.OR.r, COL.OR.g, COL.OR.b, alpha)
        else surface.SetDrawColor(255, 255, 255, 56 * alpha / 255) end
        surface.DrawRect(x0 + (i - 1) * (sw + g), y, sw, S(3))
    end
end

--- L'invitation : « [F4] Ouvre tes techniques », en bas au centre.
local function PeindreInvite(w, h, a)
    local menu = MENUS[M.i]
    local cx, y = w / 2, h - S(250)
    Voile(cx, y + S(20), S(760), S(220), a)
    A.Texte(menu.surInvite, "ARK_Accueil_Sur", cx, y - S(18), COL.GLACE,
        TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, a)
    surface.SetFont("ARK_Accueil_Titre")
    local tw = surface.GetTextSize(menu.invite)
    surface.SetFont("ARK_Accueil_ToucheG")
    local kw = math.max(S(40) * 1.13, surface.GetTextSize(M.touches[M.i]) + S(18))
    local x0 = cx - (kw + S(14) + tw) / 2
    A.Touche(M.touches[M.i], x0, y - S(6), S(40), "ARK_Accueil_ToucheG", a)
    A.Texte(menu.invite, "ARK_Accueil_Titre", x0 + kw + S(14), y + S(14), COL.TEXTE,
        TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, a)
    Segments(cx, y + S(48), #MENUS, M.i, a)
end

local function PeindreHUD(self, w, h)
    if not M or not ARK_UI then return end
    -- un menu ouvert (curseur) : l'invitation s'efface, la bulle prend le relais
    if vgui.CursorVisible() or gui.IsGameUIVisible() then return end
    local a = 255 * math.Clamp((CurTime() - M.debut) / 0.4, 0, 1)
    if M.mode == "invite" then PeindreInvite(w, h, a) end
end

-- ── Le voile de F4 : tout s'assombrit sauf l'onglet montre ──────────────────

local function Trou()
    local b = M and M.mode == "bulles" and MENUS[M.i].bulles[M.bulle]
    if not b or not b.onglet or not ARK_PERSO or not ARK_PERSO.ZoneOnglet then return nil end
    local x, y, w, h = ARK_PERSO.ZoneOnglet(b.onglet)
    if not x then return nil end
    return x - S(21), y - S(13), w + S(42), h + S(26)
end

local function PeindreVoile(self, w, h)
    local UI = ARK_UI
    if not UI then return end
    local x, y, tw, th = Trou()
    if not x then return end
    surface.SetDrawColor(3, 5, 9, 158)
    surface.DrawRect(0, 0, w, y)
    surface.DrawRect(0, y + th, w, h - y - th)
    surface.DrawRect(0, y, x, th)
    surface.DrawRect(x + tw, y, w - x - tw, th)
    UI.Out(S(12), x, y, tw, th, COL.OR, 2)
end

-- ── La bulle ────────────────────────────────────────────────────────────────

local BW = 430

local function HauteurBulle(b)
    return S(96) + #b.puces * S(27) + S(14) + S(38) + S(22)
end

local function PlacerBulle()
    if not IsValid(bulle) or not M then return end
    local b = MENUS[M.i].bulles[M.bulle]
    local w, h = S(BW), HauteurBulle(b)
    bulle:SetSize(w, h)
    local x, y, tw, th = Trou()
    if x then
        bulle:SetPos(math.Clamp(x + tw / 2 - S(108), S(32), ScrW() - w - S(32)), y + th + S(16))
    else
        -- F3 et I : en haut a droite, hors des colonnes du menu
        bulle:SetPos(ScrW() - w - S(32), S(96))
    end
end

local Suivant, ArreterBulles

local function PeindreBulle(self, w, h)
    local UI = ARK_UI
    if not UI or not M then return end
    local menu = MENUS[M.i]
    local b = menu.bulles[M.bulle]
    UI.Shadow(S(14), 0, 0, w, h, UI.C(COL.NOIR, 120), S(18), S(26))
    UI.Draw(S(14), 0, 0, w, h, UI.C(COL.VERRE, 236))
    UI.Out(S(14), 0, 0, w, h, COL.FILET, 1)
    local p = S(24)
    A.Texte(b.sur, "ARK_Accueil_Sur", p, S(22), COL.GLACE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    A.Texte(b.titre, "ARK_Accueil_Bulle", p, S(42), COL.TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    local y = S(92)
    for i = 1, #b.puces do
        UI.Draw(S(3), p, y + S(9), S(6), S(6), COL.GLACE)
        A.Texte(b.puces[i], "ARK_Accueil_Corps", p + S(16), y, COL.TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        y = y + S(27)
    end
    if #menu.bulles > 1 then
        -- les segments tiennent a gauche des boutons, quel que soit leur nombre
        local n, g = #menu.bulles, S(6)
        local lim = (self.limTirets or w) - S(14)
        local sw = math.min(S(22), math.floor((lim - p - (n - 1) * g) / n))
        for i = 1, n do
            if i == M.bulle then surface.SetDrawColor(COL.OR.r, COL.OR.g, COL.OR.b, 255)
            else surface.SetDrawColor(255, 255, 255, 46) end
            surface.DrawRect(p + (i - 1) * (sw + g), h - S(22) - S(19) - S(2), sw, S(4))
        end
    end
end

local function OuvrirBulle()
    local UI = ARK_UI
    if not UI then return end
    if not IsValid(voile) then
        voile = vgui.Create("DPanel")
        voile:SetPos(0, 0)
        voile:SetSize(ScrW(), ScrH())
        voile:MakePopup()
        voile:SetMouseInputEnabled(false)
        voile:SetKeyboardInputEnabled(false)
        voile.Paint = PeindreVoile
    end
    if not IsValid(bulle) then
        bulle = vgui.Create("DPanel")
        bulle:MakePopup()
        bulle:SetKeyboardInputEnabled(false)
        bulle.Accent = UI.GOLD
        bulle.Paint = PeindreBulle
        local suivant = UI.Button(bulle, "SUIVANT", { style = "primary", h = 38, w = 132,
            onClick = function()
                if not M then return end
                local menu = MENUS[M.i]
                if M.bulle < #menu.bulles then
                    M.bulle = M.bulle + 1
                    PlacerBulle()
                    bulle:InvalidateLayout()
                else
                    ArreterBulles()
                    M.mode = "plustard"
                end
            end })
        local tard = UI.Button(bulle, "PLUS TARD", { style = "ghost", h = 38, w = 132,
            onClick = function()
                if not M then return end
                ArreterBulles()
                M.mode = "plustard"
            end })
        bulle.PerformLayout = function(self, w, h)
            local m = MENUS[M and M.i or 1]
            local dernier = M and M.bulle >= #m.bulles
            suivant.Label = dernier and "COMPRIS" or "SUIVANT"
            suivant:SetPos(w - S(24) - suivant:GetWide(), h - S(22) - suivant:GetTall())
            tard:SetPos(w - S(24) - suivant:GetWide() - S(10) - tard:GetWide(), h - S(22) - tard:GetTall())
            self.limTirets = tard:GetX()
        end
        -- le menu repris au clic passerait devant : on revient devant lui
        bulle.Think = function(self)
            if (self.devant or 0) > CurTime() then return end
            self.devant = CurTime() + 0.2
            if IsValid(voile) then voile:MoveToFront() end
            self:MoveToFront()
            PlacerBulle()
        end
    end
    PlacerBulle()
    bulle:InvalidateLayout()
end

ArreterBulles = function()
    if IsValid(bulle) then bulle:Remove() end
    if IsValid(voile) then voile:Remove() end
    bulle, voile = nil, nil
end

-- ── La marche du guide ──────────────────────────────────────────────────────

local function Finir()
    local parcours = M and M.parcours
    A.ArreterMenus()
    if parcours then A.Action(A.ACT.MENUS) end
end

Suivant = function()
    ArreterBulles()
    M.i = M.i + 1
    M.debut = CurTime()
    M.mode = "invite"
    -- le dernier menu passe : le guide est fini (plus de carte des autres touches)
    if M.i > #MENUS then Finir() end
end

local function Tic()
    if not M then timer.Remove(NOM) return end
    local menu = MENUS[M.i]
    if M.mode == "invite" then
        if menu.ouvert() then
            M.mode, M.bulle, M.debut = "bulles", 1, CurTime()
            OuvrirBulle()
        elseif CurTime() - M.debut > ATTENTE then
            Suivant()
        end
    elseif M.mode == "bulles" then
        if not menu.ouvert() then Suivant() end
    elseif M.mode == "plustard" then
        if not menu.ouvert() then Suivant() end
    end
end

--- Le guide des menus est-il a l'ecran (invitation, bulle ou fin) ?
function A.MenusEnCours() return M ~= nil end

function A.ArreterMenus()
    timer.Remove(NOM)
    ArreterBulles()
    if IsValid(hud) then hud:Remove() end
    hud, M = nil, nil
end

--- Lance le guide des menus. `parcours` : dans le parcours (le serveur est
--- prevenu a la fin), sinon `!tuto menus` (rien n'est envoye).
function A.LancerMenus(parcours)
    A.ArreterMenus()
    local touches = {}
    for i, m in ipairs(MENUS) do touches[i] = A.ToucheDe(m.id, m.defaut) end
    M = { parcours = parcours == true, i = 1, mode = "invite", debut = CurTime(), bulle = 1,
          touches = touches }
    hud = vgui.Create("DPanel")
    hud:SetPos(0, 0)
    hud:SetSize(ScrW(), ScrH())
    hud:SetMouseInputEnabled(false)
    hud:SetKeyboardInputEnabled(false)
    hud.Paint = PeindreHUD
    timer.Create(NOM, 0.1, 0, Tic)
end

