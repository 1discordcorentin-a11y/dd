-- oink.industries
-- lua source: addons/ark_ui/lua/autorun/client/cl_ark_ui_demo.lua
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
--  ARK_UI — VITRINE (client)
--  Trois écrans de démonstration pour juger le style AVANT de l'appliquer :
--
--      ark_ui_demo            galerie des composants
--      ark_ui_demo bureau     le bureau de l'hôpital refait
--      ark_ui_demo popups     confirmation / saisie / message
--
--  Rien n'est branché : données factices, aucun message réseau. Ce fichier
--  disparaîtra une fois le style validé et appliqué.
-- ============================================================================

if not CLIENT then return end

local UI = ARK_UI
local S = UI.S

-- ----------------------------------------------------------------------------
-- 1. Galerie des composants
-- ----------------------------------------------------------------------------

local function Galerie()
    local f = UI.Frame{
        title = "SYSTEME DE DESIGN",
        sub = "Tous les composants, un seul style",
        w = 1040, h = 700, accent = UI.GOLD,
    }

    local tabs = UI.Tabs(f.Body, { "COMPOSANTS", "LISTES", "FORMULAIRE" }, function(i)
        f.Body.Page = i
        f:Rebuild()
    end)

    local page = vgui.Create("EditablePanel", f.Body)
    page:Dock(FILL)
    page.Accent = f.Accent

    function f:Rebuild()
        page:Clear()
        local idx = f.Body.Page or 1

        if idx == 1 then
            -- ── tuiles de statistiques (rangée du haut)
            local strip = vgui.Create("EditablePanel", page)
            strip:Dock(TOP)
            strip:SetTall(S(104))
            strip:DockMargin(0, 0, 0, S(UI.SP.md))
            local stats = {
                { "REVENUS TOTAUX", "8 520 ryos", UI.GOLD },
                { "ACTES FACTURES", "25", UI.CYAN },
                { "PERSONNEL", "8", UI.SUCCESS },
                { "IMPAYES", "0", UI.DANGER },
            }
            for i, s in ipairs(stats) do
                local c = UI.Stat(strip, s[1], s[2], s[3])
                c:Dock(LEFT)
                c:SetWide(S(228))
                if i < #stats then c:DockMargin(0, 0, S(UI.SP.md), 0) end
            end

            -- ── boutons
            local card = UI.Card(page, { h = 150 })
            card:Dock(TOP)
            card:DockMargin(0, 0, 0, S(UI.SP.md))
            card.PaintInner = function(_, w, h)
                draw.SimpleText("BOUTONS", UI.F("Tiny"), S(UI.SP.lg), S(UI.SP.md),
                    UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            end
            local row = vgui.Create("EditablePanel", card)
            row:SetPos(S(UI.SP.lg), S(52))
            row:SetSize(S(940), S(46))
            row.Accent = UI.GOLD
            local styles = {
                { "PRIMAIRE", "primary" }, { "SECONDAIRE", "ghost" },
                { "VALIDER", "success" }, { "SUPPRIMER", "danger" },
            }
            for i, b in ipairs(styles) do
                local btn = UI.Button(row, b[1], { style = b[2] })
                btn:Dock(LEFT)
                btn:SetWide(S(200))
                btn:DockMargin(0, 0, S(UI.SP.sm), 0)
            end

            -- ── pastilles + interrupteur
            local card2 = UI.Card(page, { h = 120 })
            card2:Dock(TOP)
            card2.Accent = UI.VIOLET
            card2.PaintInner = function(_, w, h)
                draw.SimpleText("ETIQUETTES & BASCULE", UI.F("Tiny"), S(UI.SP.lg), S(UI.SP.md),
                    UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                local x = S(UI.SP.lg)
                local pw = UI.Pill(x, S(52), "CHEF", UI.GOLD)
                x = x + pw + S(UI.SP.sm)
                pw = UI.Pill(x, S(52), "MEDECIN", UI.CYAN)
                x = x + pw + S(UI.SP.sm)
                pw = UI.Pill(x, S(52), "EN LIGNE", UI.SUCCESS)
                x = x + pw + S(UI.SP.sm)
                UI.Pill(x, S(52), "IMPAYE", UI.DANGER)
                draw.SimpleText("Soins reserves au personnel", UI.F("Body"),
                    w - S(120), S(64), UI.TEXT, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
            local tg = UI.Toggle(card2, true)
            tg:SetPos(S(940) - S(58), S(50))

        elseif idx == 2 then
            local scroll = UI.Scroll(page)
            scroll:Dock(FILL)
            local staff = {
                { "slayn .gg/arkaia", "CHEF", UI.GOLD, "12 actes  —  4 300 ryos" },
                { "Izao Chololo", "MEDECIN", UI.CYAN, "7 actes  —  1 900 ryos" },
                { "Naorama Senju", "MEDECIN", UI.CYAN, "4 actes  —  1 120 ryos" },
                { "Zetsu Raimei", "MEDECIN", UI.CYAN, "2 actes  —  600 ryos" },
                { "Kaito Arashi", "INTERNE", UI.MUTED, "0 acte" },
            }
            for _, m in ipairs(staff) do
                local r = UI.Row(scroll, { h = 64, accent = m[3] })
                r.PaintInner = function(_, w, h)
                    UI.Pill(S(UI.SP.md), h * 0.5 - S(13), m[2], m[3])
                    draw.SimpleText(m[1], UI.F("Body"), S(140), h * 0.5 - S(11),
                        UI.TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw.SimpleText(m[4], UI.F("Small"), S(140), h * 0.5 + S(12),
                        UI.DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw.SimpleText("RENVOYER", UI.F("Small"), w - S(UI.SP.lg), h * 0.5,
                        UI.DANGER, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                end
            end

        else
            local card = UI.Card(page, { h = 300 })
            card:Dock(TOP)
            card.Accent = UI.CYAN
            card.PaintInner = function(_, w, h)
                draw.SimpleText("FORMULAIRE", UI.F("Tiny"), S(UI.SP.lg), S(UI.SP.md),
                    UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                draw.SimpleText("Libelle de la ligne", UI.F("Small"), S(UI.SP.lg), S(56),
                    UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                draw.SimpleText("Montant", UI.F("Small"), S(700), S(56),
                    UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            end
            local e1 = UI.Input(card, "Consommables, honoraires...", { host = f })
            e1:SetPos(S(UI.SP.lg), S(82))
            e1:SetSize(S(640), S(44))
            local e2 = UI.Input(card, "ryos", { numeric = true, host = f })
            e2:SetPos(S(700), S(82))
            e2:SetSize(S(200), S(44))

            local add = UI.Button(card, "AJOUTER LA LIGNE", { style = "primary" })
            add:SetPos(S(UI.SP.lg), S(150))
            add:SetSize(S(880), S(48))

            local empty = UI.Empty(page, "Aucune ligne sur cette note",
                "Les actes factures apparaitront ici")
            empty:Dock(FILL)
        end
    end

    f.Body.Page = 1
    f:Rebuild()
    return f
end

-- ----------------------------------------------------------------------------
-- 2. Le bureau de l'hôpital, refait avec le kit (comparaison directe)
-- ----------------------------------------------------------------------------

local function Bureau()
    local f = UI.Frame{
        title = "DIRECTION DE L'HOPITAL",
        sub = "Konoha  ·  chef de service",
        w = 1080, h = 700, accent = UI.CYAN,
    }

    local page = vgui.Create("EditablePanel", f.Body)
    page.Accent = f.Accent

    local tabs = UI.Tabs(f.Body, { "VUE", "PERSONNEL", "TARIFS", "REGISTRE" }, function(i)
        f.Page = i
        f:Rebuild()
    end)
    page:Dock(FILL)

    function f:Rebuild()
        page:Clear()
        local idx = self.Page or 1

        if idx == 1 then
            local strip = vgui.Create("EditablePanel", page)
            strip:Dock(TOP)
            strip:SetTall(S(104))
            strip:DockMargin(0, 0, 0, S(UI.SP.md))
            local stats = {
                { "REVENUS TOTAUX", "8 520 ryos", UI.GOLD },
                { "ACTES FACTURES", "25", UI.CYAN },
                { "PERSONNEL", "8", UI.SUCCESS },
                { "IMPAYES EN COURS", "0", UI.DANGER },
            }
            for i, s in ipairs(stats) do
                local c = UI.Stat(strip, s[1], s[2], s[3])
                c:Dock(LEFT)
                c:SetWide(S(240))
                if i < #stats then c:DockMargin(0, 0, S(UI.SP.md), 0) end
            end

            local pol = UI.Card(page, { h = 132, accent = UI.CYAN })
            pol:Dock(TOP)
            pol.PaintInner = function(_, w, h)
                draw.SimpleText("POLITIQUE EN VIGUEUR", UI.F("Tiny"), S(UI.SP.lg), S(UI.SP.md),
                    UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                local x = S(UI.SP.lg)
                local pw = UI.Pill(x, S(48), "TARIFS x2.00", UI.GOLD)
                x = x + pw + S(UI.SP.sm)
                pw = UI.Pill(x, S(48), "TAXE HOPITAL 10%", UI.CYAN)
                x = x + pw + S(UI.SP.sm)
                UI.Pill(x, S(48), "SOINS RESERVES AU PERSONNEL", UI.VIOLET)
                UI.Sep(S(UI.SP.lg), S(92), w - S(UI.SP.lg) * 2)
                draw.SimpleText("Derniere modification par slayn .gg/arkaia — il y a 2 h",
                    UI.F("Small"), S(UI.SP.lg), S(104), UI.DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            end

        elseif idx == 2 then
            local bar = UI.Card(page, { h = 76 })
            bar:Dock(TOP)
            bar:DockMargin(0, 0, 0, S(UI.SP.md))
            bar.PaintInner = function(_, w, h)
                draw.SimpleText("EMBAUCHER", UI.F("Tiny"), S(UI.SP.lg), S(12),
                    UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            end
            local search = UI.Input(bar, "Rechercher un personnage du village...", { host = f })
            search:SetPos(S(150), S(16))
            search:SetSize(S(640), S(44))
            local hire = UI.Button(bar, "EMBAUCHER", { style = "primary" })
            hire:SetPos(S(810), S(16))
            hire:SetSize(S(210), S(44))

            local scroll = UI.Scroll(page)
            scroll:Dock(FILL)
            local staff = {
                { "slayn .gg/arkaia", "CHEF", UI.GOLD, "12 actes  ·  4 300 ryos generes", true },
                { "Izao Chololo", "MEDECIN", UI.CYAN, "7 actes  ·  1 900 ryos generes" },
                { "Naorama Senju", "MEDECIN", UI.CYAN, "4 actes  ·  1 120 ryos generes" },
                { "Souji Oselemaki", "MEDECIN", UI.CYAN, "1 acte  ·  260 ryos generes" },
            }
            for _, m in ipairs(staff) do
                local r = UI.Row(scroll, { h = 66, accent = m[3] })
                r.PaintInner = function(_, w, h)
                    UI.Pill(S(UI.SP.md), h * 0.5 - S(13), m[2], m[3])
                    draw.SimpleText(m[1], UI.F("Body"), S(150), h * 0.5 - S(11),
                        UI.TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw.SimpleText(m[4], UI.F("Small"), S(150), h * 0.5 + S(12),
                        UI.DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    if not m[5] then
                        draw.SimpleText("RENVOYER", UI.F("Small"), w - S(UI.SP.lg), h * 0.5,
                            UI.DANGER, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                    end
                end
            end

        elseif idx == 3 then
            -- ATTENTION : une carte dockée n'a PAS encore sa largeur au moment
            -- où on la remplit. Tout ce qui se pose dedans est docké ou placé
            -- dans PerformLayout — jamais avec un GetWide() lu trop tôt (c'est
            -- ce qui empilait les boutons dans le coin).
            local mult = UI.Card(page, { h = 92, accent = UI.GOLD })
            mult:Dock(TOP)
            mult:DockMargin(0, 0, 0, S(UI.SP.sm))
            mult.PaintInner = function(_, w, h)
                draw.SimpleText("MULTIPLICATEUR TARIFAIRE", UI.F("Body"), S(UI.SP.lg), h * 0.5,
                    UI.TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end

            local plus = UI.Button(mult, "+", { style = "ghost", h = 44 })
            plus:Dock(RIGHT)
            plus:SetWide(S(52))
            plus:DockMargin(0, S(24), S(UI.SP.lg), S(24))

            local val = vgui.Create("DPanel", mult)
            val:Dock(RIGHT)
            val:SetWide(S(120))
            val.Paint = function(_, w, h)
                draw.SimpleText("x2.00", UI.F("Num"), w * 0.5, h * 0.5,
                    UI.GOLD, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end

            local minus = UI.Button(mult, "−", { style = "ghost", h = 44 })
            minus:Dock(RIGHT)
            minus:SetWide(S(52))
            minus:DockMargin(0, S(24), 0, S(24))

            local scroll = UI.Scroll(page)
            scroll:Dock(FILL)
            local acts = {
                { "Desinfection", "40 ryos", true },
                { "Points de suture", "45 ryos", true },
                { "Suture", "90 ryos", false },
                { "Chirurgie", "320 ryos", false },
                { "Greffe / prothese", "900 ryos", false },
            }
            for _, a in ipairs(acts) do
                local r = UI.Row(scroll, { h = 64 })
                r.PaintInner = function(_, w, h)
                    draw.SimpleText(a[1], UI.F("Body"), S(UI.SP.lg), h * 0.5,
                        UI.TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    -- le prix se place APRÈS les contrôles dockés à droite
                    draw.SimpleText(a[2] .. (a[3] and "" or "   (defaut)"), UI.F("Body"),
                        w - S(250), h * 0.5,
                        a[3] and UI.GOLD or UI.MUTED, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                end
                local fix = UI.Button(r, "FIXER", { style = "ghost", h = 40 })
                fix:Dock(RIGHT)
                fix:SetWide(S(104))
                fix:DockMargin(S(UI.SP.sm), S(12), S(UI.SP.md), S(12))

                local e = UI.Input(r, "ryos", { numeric = true, host = f, h = 40 })
                e:Dock(RIGHT)
                e:SetWide(S(110))
                e:DockMargin(0, S(12), 0, S(12))
            end

        else
            local scroll = UI.Scroll(page)
            scroll:Dock(FILL)
            local led = {
                { "Izao Chololo", "Suture (Plaie profonde)", "1 000 ryos", "16/08 04:36" },
                { "Zadan Uchiha", "Chirurgie (Traumatisme cranien)", "5 060 ryos", "16/08 03:12" },
                { "Karui Roana", "Desinfection (Ecorchures)", "500 ryos", "15/08 23:48" },
            }
            for _, l in ipairs(led) do
                local r = UI.Row(scroll, { h = 62, accent = UI.SUCCESS })
                r.PaintInner = function(_, w, h)
                    draw.SimpleText(l[2], UI.F("Body"), S(UI.SP.md), h * 0.5 - S(11),
                        UI.TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw.SimpleText(l[1] .. "  ·  " .. l[4], UI.F("Small"),
                        S(UI.SP.md), h * 0.5 + S(12), UI.DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw.SimpleText(l[3], UI.F("Num"), w - S(UI.SP.lg), h * 0.5,
                        UI.GOLD, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                end
            end
        end
    end

    f.Page = 1
    f:Rebuild()
    return f
end

-- ----------------------------------------------------------------------------
-- 3. Modales
-- ----------------------------------------------------------------------------

local function Popups()
    UI.Confirm{
        title = "Detruire l'objet",
        text = "« Tenue Jashin 2 » sera definitivement perdue.",
        confirm = "DETRUIRE", danger = true,
        onConfirm = function()
            UI.Prompt{
                title = "Mettre en vente",
                text = "Prix demande — taxe de 10% prelevee a la vente.",
                placeholder = "2500", numeric = true, confirm = "METTRE EN VENTE",
                onConfirm = function(v)
                    UI.Alert{
                        title = "En vente",
                        text = "Tenue Jashin 2 affichee a " .. (v ~= "" and v or "2500")
                            .. " ryos. Vous toucherez 90% du prix.",
                        accent = UI.SUCCESS,
                    }
                end,
            }
        end,
    }
end

-- ----------------------------------------------------------------------------

concommand.Add("ark_ui_demo", function(_, _, args)
    local what = string.lower(args[1] or "")
    if what == "bureau" or what == "office" then
        Bureau()
    elseif what == "popups" or what == "modal" then
        Popups()
    else
        Galerie()
    end
end)

