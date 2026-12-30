-- oink.industries
-- lua source: addons/ark_fuinjutsu/lua/ark_fuinjutsu/cl_gedo_choix.lua
-- ───────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
-- Tous droits réservés. Toute reproduction, redistribution, modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────
--
-- STATUE GEDŌ, MODE CRACHAT : choix du bijū à faire sortir (06/12/2026 nuit, Slayn : « Le lanceur sélectionne le joueur qui
-- incarnera le Bijū, puis le Bijū à faire sortir »). Le joueur est celui que le lanceur visait ; le serveur (sv_arkaia.lua,
-- F.ProposerChoixGedo) envoie la liste des bijū que la statue retient, avec ce que chacun fera. Un clic (ou la touche 1..9)
-- répond ; « Annuler », 20 s sans réponse ou la mort ferment le menu. Le serveur revérifie tout à la réponse.

local F = ARK_FUINJUTSU
local DUREE = 20

local FOND, BORD, TEXTE, GRIS, OR_C, ROUGE = Color(14, 15, 19, 242), Color(255, 196, 84, 90), Color(236, 236, 240),
    Color(150, 152, 160), Color(255, 196, 84), Color(210, 90, 80)

local function Polices()
    if F.ChoixPolicesH == ScrH() then return end
    F.ChoixPolicesH = ScrH()
    local k = ScrH() / 1080
    surface.CreateFont("ArkFJ_ChoixT", { font = "Roboto", size = math.max(16, math.Round(28 * k)), weight = 800, extended = true })
    surface.CreateFont("ArkFJ_ChoixL", { font = "Roboto", size = math.max(14, math.Round(24 * k)), weight = 700, extended = true })
    surface.CreateFont("ArkFJ_ChoixS", { font = "Roboto", size = math.max(12, math.Round(18 * k)), weight = 500, extended = true })
end

local function Fermer()
    if IsValid(F.ChoixPanel) then F.ChoixPanel:Remove() end
    F.ChoixPanel = nil
end

-- 06/12 nuit : le meme menu sert au SCELLEMENT (« on selectionne la victime et la cible pas sur nous même », Slayn) :
-- message ArkFuinjutsuSceauChoix, une ligne par hote possible (le lanceur, les joueurs proches) ; meme format reseau.
local message = "ArkFuinjutsuGedoChoix"
local function Repondre(cle)
    net.Start(message)
    net.WriteString(cle or "")
    net.SendToServer()
    Fermer()
end
F.RepondreChoixGedo = Repondre

local function Ouvrir(nom, titre, SousTitre)
    message = nom
    local vise = net.ReadString()
    local n = net.ReadUInt(4)
    local liste = {}
    for i = 1, n do
        liste[i] = { cle = net.ReadString(), nom = net.ReadString(), note = net.ReadString(), ok = net.ReadBool() }
    end
    Fermer()
    if n == 0 then return end
    Polices()
    local k = ScrH() / 1080
    local pad, hl, ht = math.Round(18 * k), math.Round(58 * k), math.Round(84 * k)
    local w = math.Round(560 * k)
    local h = ht + (n + 1) * (hl + math.Round(6 * k)) + pad
    local P = vgui.Create("EditablePanel")
    F.ChoixPanel = P
    P:SetSize(w, h)
    P:Center()
    P:MakePopup()
    P:SetKeyboardInputEnabled(true)
    P.fin = CurTime() + DUREE
    function P:Paint(pw, ph)
        draw.RoundedBox(6, 0, 0, pw, ph, FOND)
        surface.SetDrawColor(BORD)
        surface.DrawOutlinedRect(0, 0, pw, ph, 1)
        draw.SimpleText(titre, "ArkFJ_ChoixT", pad, pad, OR_C)
        local sous = SousTitre(vise)
        local reste = math.max(0, math.ceil(self.fin - CurTime()))
        draw.SimpleText(sous .. "   ·   " .. reste .. " s", "ArkFJ_ChoixS", pad, pad + math.Round(36 * k), GRIS)
    end
    function P:Think()
        local lp = LocalPlayer()
        if CurTime() > self.fin or not (IsValid(lp) and lp:Alive()) then Fermer() end
    end
    function P:OnKeyCodePressed(code)
        local i = code - KEY_1 + 1
        if i >= 1 and i <= math.min(n, 9) and liste[i].ok then Repondre(liste[i].cle) end
        if code == KEY_BACKSPACE or code == KEY_ESCAPE then Repondre("") end
    end
    local y = ht
    local function Ligne(titre, note, actif, fn, num)
        local B = vgui.Create("DButton", P)
        B:SetText("")
        B:SetPos(pad, y)
        B:SetSize(w - pad * 2, hl)
        B:SetEnabled(actif)
        y = y + hl + math.Round(6 * k)
        function B:Paint(bw, bh)
            local survol = actif and self:IsHovered()
            draw.RoundedBox(4, 0, 0, bw, bh, survol and Color(255, 196, 84, 38) or Color(255, 255, 255, 8))
            if survol then surface.SetDrawColor(OR_C) surface.DrawRect(0, 0, 3, bh) end
            local x = math.Round(14 * k)
            if num then
                draw.SimpleText(num, "ArkFJ_ChoixL", x, bh * 0.5, actif and OR_C or GRIS, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                x = x + math.Round(30 * k)
            end
            draw.SimpleText(titre, "ArkFJ_ChoixL", x, bh * 0.36, actif and TEXTE or GRIS, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if note ~= "" then
                draw.SimpleText(note, "ArkFJ_ChoixS", x, bh * 0.72, actif and GRIS or ROUGE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
        B.DoClick = fn
    end
    for i, b in ipairs(liste) do
        Ligne(b.nom, b.note, b.ok, function() Repondre(b.cle) end, i <= 9 and tostring(i) or nil)
    end
    Ligne("Annuler", "", true, function() Repondre("") end)
end

-- titres sans macron, comme F.Txt
net.Receive("ArkFuinjutsuGedoChoix", function()
    Ouvrir("ArkFuinjutsuGedoChoix", "Statue Gedo — biju à recracher", function(v) return v end)
end)
-- 19/12 (Toshi : « celui qui scelle décide quel bijū va être scellé ») : le bijū à sceller / aspirer, puis (crachat) le
-- joueur qui incarnera le bijū recraché. Même format réseau, le serveur revérifie tout à la réponse.
net.Receive("ArkFuinjutsuVictimeChoix", function()
    Ouvrir("ArkFuinjutsuVictimeChoix", "Quel biju sceller ?", function(v) return v end)
end)
net.Receive("ArkFuinjutsuGedoJoueur", function()
    Ouvrir("ArkFuinjutsuGedoJoueur", "Statue Gedo — qui l'incarne ?", function(v) return v end)
end)
net.Receive("ArkFuinjutsuSceauChoix", function()
    Ouvrir("ArkFuinjutsuSceauChoix", "Sceau — dans qui sceller le biju ?", function(v) return v end)
end)

