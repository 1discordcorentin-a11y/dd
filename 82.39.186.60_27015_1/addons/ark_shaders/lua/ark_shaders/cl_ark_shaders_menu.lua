-- oink.industries
-- lua source: addons/ark_shaders/lua/ark_shaders/cl_ark_shaders_menu.lua
-- ARK_SHADERS (client) : fenêtre « Effets visuels » (menu Échap, /shaders, ark_shaders_menu). ARK_UI (CLAUDE.md §26).
-- Le choix du joueur est mémorisé sur son PC (convars archivées) ; « réglage du serveur » = suivre la valeur par défaut.

local P = ARK_SHADERS

local LIGNES = {
    [0] = { "DÉSACTIVÉ", "Image d'origine, aucun effet" },
    [1] = { "BAS", "Couleurs de la zone, contraste filmique, exposition automatique" },
    [2] = { "MOYEN", "+ halo des lumières (bloom)" },
    [3] = { "HAUT", "+ halo large, brume de profondeur au loin" },
    [4] = { "ULTRA", "+ ombres de contact, rayons de soleil, anticrénelage (GShaders)" },
}

local function titre(UI, parent, txt)
    local l = vgui.Create("EditablePanel", parent)
    l:Dock(TOP)
    l:SetTall(UI.S(30))
    l:DockMargin(0, 0, 0, UI.S(UI.SP.xs))
    l.Paint = function(_, w, h)
        draw.SimpleText(txt, UI.F("Tiny"), 0, h * 0.5, UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    return l
end

function P.Menu()
    local UI = ARK_UI
    if not UI then return end
    if IsValid(P.fenetre) then P.fenetre:Close() end
    local S = UI.S
    -- sans voile : le joueur voit l'image changer derrière la fenêtre
    local f = UI.Frame{ title = "EFFETS VISUELS", sub = "Lumière et couleurs de la map · réglage gardé sur ton PC",
        w = 760, h = 660, dim = false, onClose = function() P.fenetre = nil end }
    P.fenetre = f

    local ok, pourquoi = P.Disponible()
    if not ok then
        UI.Empty(f.Body, "Indisponible", tostring(pourquoi))
        return
    end
    if not P.ServeurActif() then
        UI.Empty(f.Body, "Coupés par le serveur", "Les effets visuels reviendront à la prochaine ouverture.")
        return
    end

    local cvQ = GetConVar("ark_shaders_qualite")
    local gsOk = P.GS.Present() and #P.GS.Liste() > 0
    local defQ = P.cvQualiteDefaut and P.cvQualiteDefaut:GetInt() or 2
    local defNom = (LIGNES[defQ] or LIGNES[2])[1]

    -- pied : revenir au réglage du serveur
    local pied = vgui.Create("EditablePanel", f.Body)
    pied:Dock(BOTTOM)
    pied:SetTall(S(48))
    pied:DockMargin(0, S(UI.SP.md), 0, 0)
    local suivre = UI.Button(pied, "RÉGLAGE DU SERVEUR", { style = "ghost", w = 280, onClick = function()
        RunConsoleCommand("ark_shaders_qualite", "-1")
        RunConsoleCommand("ark_shaders_style", "")
    end })
    suivre:Dock(RIGHT)
    local texteDef = "Par défaut sur le serveur : " .. defNom
    pied.Paint = function(_, w, h)
        draw.SimpleText(texteDef, UI.F("Tiny"), 0, h * 0.5, UI.DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local defil = UI.Scroll(f.Body)
    defil:Dock(FILL)

    titre(UI, defil, "QUALITÉ")
    for q = 0, 4 do
        local nom, desc = LIGNES[q][1], LIGNES[q][2]
        local permis = q < 4 or gsOk
        if q == 4 and not gsOk then desc = "Nécessite les articles Workshop GShaders (SSAO, rayons, SMAA)" end
        local r = UI.Row(defil, { h = 60, clickable = permis })
        r.PaintInner = function(_, w, h)
            local choisi = cvQ:GetInt() == q
            local effectif = P.Qualite() == q
            UI.RNDX.DrawCircle(S(24), h * 0.5, S(7), effectif and UI.GOLD or UI.SURFACE_3)
            draw.SimpleText(nom, UI.F("BodyB"), S(44), h * 0.5 - S(10), permis and UI.TEXT or UI.DIM,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(desc, UI.F("Tiny"), S(44), h * 0.5 + S(12), permis and UI.MUTED or UI.DIM,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if effectif then
                UI.AccentBar(0, 0, h, UI.GOLD)
                if choisi or cvQ:GetInt() < 0 then
                    draw.SimpleText(choisi and "TON CHOIX" or "SERVEUR", UI.F("Tiny"), w - S(18), h * 0.5, UI.GOLD,
                        TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                end
            end
        end
        r.DoClick = function()
            if not permis then
                surface.PlaySound("common/wpn_denyselect.wav")
                return
            end
            surface.PlaySound("ui/buttonclickrelease.wav")
            RunConsoleCommand("ark_shaders_qualite", tostring(q))
        end
    end

    titre(UI, defil, "AMBIANCE")
    local st = UI.Row(defil, { h = 60 })
    st.PaintInner = function(_, w, h)
        draw.SimpleText("RENDU DORÉ EN EXTÉRIEUR", UI.F("BodyB"), S(20), h * 0.5 - S(10), UI.TEXT,
            TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("Jour plus chaud et lumineux ; nuit et intérieurs inchangés", UI.F("Tiny"), S(20),
            h * 0.5 + S(12), UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    local tg
    tg = UI.Toggle(st, P.NomStyle() == "dore", function(v)
        tg.Attente = RealTime() + 0.3   -- la commande s'applique à l'image suivante
        RunConsoleCommand("ark_shaders_style", v and "dore" or "arkaia")
    end)
    tg:Dock(RIGHT)
    tg:DockMargin(0, S(15), S(18), S(15))
    -- suit le style effectif (réglage du serveur tant que le joueur n'a rien choisi, bouton du pied compris)
    tg.Think = function(self)
        if self.Attente and RealTime() < self.Attente then return end
        local v = P.NomStyle() == "dore"
        if self.State ~= v then self.State = v end
    end
end

concommand.Add("ark_shaders_menu", function() P.Menu() end)
net.Receive("ark_shaders_menu", function()
    if P.Disponible() then
        P.Menu()
    else
        local UI = ARK_UI
        chat.AddText(UI and UI.GOLD or color_white, "[Arkaïa] ", color_white,
            "Effets visuels indisponibles : contenu pas encore téléchargé ou DirectX trop ancien.")
    end
end)

