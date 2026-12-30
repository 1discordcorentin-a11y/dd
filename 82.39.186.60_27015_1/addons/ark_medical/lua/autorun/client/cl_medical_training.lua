-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/client/cl_medical_training.lua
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
--  ARK_MEDICAL — choisir sur un lit libre : s'allonger, ou s'entraîner
--
--  Le serveur ne décide pas à la place du soignant : appuyer sur E devant un lit
--  vide lui pose la question. Le catalogue des gestes est SHARED, donc la liste
--  se construit ici, sans aller-retour réseau — le serveur revalide de toute
--  façon tout ce qu'on lui renvoie.
-- ============================================================================

if not CLIENT then return end

ARK_MEDICAL_TRAIN = ARK_MEDICAL_TRAIN or {}

-- ark_medical se charge AVANT ark_ui : la globale n'existe pas à la lecture de
-- ce fichier, on ne la capture qu'à l'ouverture du menu.
local function Charte()
    return ARK_UI
end

--- Les gestes répétables, triés par nom. Un acte sans épreuve (repos surveillé)
--- n'a rien à entraîner.
local function GestesEntrainables()
    local out = {}
    for id, act in pairs(ARK_MEDICAL.Acts or {}) do
        if istable(act) and (act.minigame or act.qte or act.op) then
            out[#out + 1] = { id = id, nom = act.name or id, act = act }
        end
    end
    table.sort(out, function(a, b) return a.nom < b.nom end)
    return out
end

local function Lancer(bed, id)
    if not IsValid(bed) then return end
    net.Start("ARK_MED_Train_Do")
    net.WriteEntity(bed)
    net.WriteString(id)
    net.SendToServer()
end

--- Liste des gestes, dans une vraie fenêtre.
---
--- PAS un DermaMenu : il n'ouvre pas de popup, donc sans autre fenêtre active le
--- curseur disparaît et le menu s'affiche sans pouvoir être cliqué. La fenêtre
--- reste ouverte après le choix — on s'entraîne en répétant.
local function ChoisirGeste(bed)
    local UI = Charte()
    if not UI then return end

    local gestes = GestesEntrainables()
    if #gestes == 0 then return end

    local f = UI.Frame{
        title = "ENTRAINEMENT",
        sub = "Repetez un geste a blanc — rien n'est soigne, rien n'est facture",
        w = 620, h = 560, accent = UI.CYAN,
    }

    local liste = UI.Scroll(f.Body)
    liste:Dock(FILL)

    for _, g in ipairs(gestes) do
        local r = UI.Row(liste, { h = 62, clickable = true,
            accent = g.act.heavy and UI.DANGER or UI.CYAN })
        r:Dock(TOP)
        r:DockMargin(0, 0, 0, UI.S(UI.SP.sm))
        r.PaintInner = function(_, w, h)
            draw.SimpleText(g.nom, UI.F("Body"), UI.S(UI.SP.lg), h * 0.5 - UI.S(10),
                UI.TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            local quoi = g.act.minigame and ("minijeu : " .. g.act.minigame)
                or (g.act.qte and ("QTE — " .. (g.act.qte.rounds or 1) .. " manches"))
                or "operation"
            draw.SimpleText(g.act.heavy and (quoi .. "   ·   geste lourd") or quoi,
                UI.F("Small"), UI.S(UI.SP.lg), h * 0.5 + UI.S(13),
                g.act.heavy and UI.DANGER or UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            draw.SimpleText("REPETER", UI.F("Tiny"), w - UI.S(UI.SP.lg), h * 0.5,
                UI.CYAN, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
        r.DoClick = function()
            Lancer(bed, g.id)
            -- la fenêtre se ferme : le minijeu prend l'écran juste après
            if IsValid(f) then f:Remove() end
        end
    end
end

net.Receive("ARK_MED_Train_Menu", function()
    local bed = net.ReadEntity()
    if not IsValid(bed) then return end

    local UI = Charte()
    if not UI then
        -- socle absent : le lit doit rester utilisable, on s'allonge
        net.Start("ARK_MED_Bed_Lie")
        net.WriteEntity(bed)
        net.SendToServer()
        return
    end

    UI.Dialog{
        title = "LIT LIBRE",
        text = "Vous pouvez vous y allonger, ou repeter un geste a blanc : "
            .. "meme minijeu, meme difficulte, mais rien n'est soigne ni facture.",
        accent = UI.CYAN,
        w = 520,
        buttons = {
            { label = "M'ALLONGER", style = "ghost", onClick = function()
                net.Start("ARK_MED_Bed_Lie")
                net.WriteEntity(bed)
                net.SendToServer()
            end },
            { label = "M'ENTRAINER", style = "primary", onClick = function()
                -- le menu s'ouvre APRES la fermeture du dialogue, sinon il naît
                -- derrière lui et se ferme avec
                timer.Simple(0.05, function() ChoisirGeste(bed) end)
            end },
        },
    }
end)

