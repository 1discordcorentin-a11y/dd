-- oink.industries
-- lua source: addons/ark_barriere/lua/autorun/client/cl_barriere_office.lua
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

-- Categorie « Barriere » du bureau des Kages : cote client.
--
-- Expose ShowBarriereView(parent, faction), appelee par cl_village_ui.lua sur
-- le meme principe que l'onglet Police : le bureau ne connait pas le contenu,
-- il appelle une fonction globale si l'addon est present ET si la capacite
-- « barriere » est accordee au grade.
--
-- Purement declaratif : tout ce qui est affiche vient du serveur, et le seul
-- geste possible (changer le grade prevenu) est revalide la-bas.
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

local TEXT_WHITE = Color(235, 235, 240)
local TEXT_DIM   = Color(150, 150, 160)
local TEXT_GRAY  = Color(180, 180, 190)
local CARD_BG    = Color(38, 38, 46)
local PANEL_IN   = Color(30, 30, 37)
local ACCENT     = Color(190, 60, 55)
local ACCENT_H   = Color(215, 80, 72)
local SUCCESS    = Color(60, 190, 110)
local DANGER     = Color(215, 70, 70)
local GOLD       = Color(212, 175, 90)

local function S()   return math.min(ScrW() / 1920, ScrH() / 1080) end
local function RSX(v) return math.floor(v * (ScrW() / 1920)) end
local function RSY(v) return math.floor(v * (ScrH() / 1080)) end

-- Police du titre : Reggae One (licence libre OFL), livree par l'article Workshop 10.
-- Sous Linux une police se demande par son fichier, ailleurs par son nom.
local POLICE = system.IsLinux() and "arkaia_reggae_one.ttf" or "Arkaia Reggae"

local function CreateFonts()
    local s = S()
    surface.CreateFont("ArkBarriereUI_Big",   { font = POLICE, size = math.floor(30 * s), weight = 800, antialias = true })
    surface.CreateFont("ArkBarriereUI_Sect",  { font = POLICE, size = math.floor(21 * s), weight = 700, antialias = true })
    surface.CreateFont("ArkBarriereUI_Name",  { font = POLICE, size = math.floor(19 * s), weight = 700, antialias = true })
    surface.CreateFont("ArkBarriereUI_Body",  { font = POLICE, size = math.floor(16 * s), weight = 500, antialias = true })
    surface.CreateFont("ArkBarriereUI_Small", { font = POLICE, size = math.floor(14 * s), weight = 500, antialias = true })
end
CreateFonts()
hook.Add("OnScreenSizeChanged", "ARK_BarriereUI_Fonts", CreateFonts)

-- Derniere reponse du serveur. nil = on attend encore.
local _data     = nil
local _rebuild  = nil   -- callback de reconstruction de la vue ouverte

net.Receive("ARK_Barriere_OfficeData", function()
    local d = {
        village  = net.ReadString(),
        active   = net.ReadBool(),
        minGrade = net.ReadString(),
        logs     = {},
    }

    local n = net.ReadUInt(8)
    for _ = 1, n do
        d.logs[#d.logs + 1] = {
            t    = net.ReadUInt(32),
            name = net.ReadString(),
            from = net.ReadString(),
            zone = net.ReadString(),
        }
    end

    _data = d
    if _rebuild then _rebuild() end
end)

local function MakeButton(parent, text, base, hover, font)
    local b = vgui.Create("DButton", parent)
    b:SetText(""); b:SetCursor("hand")
    b._anim = 0
    b.Paint = function(self, w, h)
        self._anim = Lerp(FrameTime() * 12, self._anim, self:IsHovered() and 1 or 0)
        local c = self._anim > 0.02 and hover or base
        draw.RoundedBox(RSY(8), 0, 0, w, h, c)
        draw.SimpleText(text, font or "ArkBarriereUI_Body", w / 2, h / 2,
            TEXT_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    return b
end

local function GradeLabel(key)
    if ARK_GetGradeLabel then
        local l = ARK_GetGradeLabel(key)
        if l and l ~= "" then return l end
    end
    return key or "?"
end

function ShowBarriereView(parent, faction)
    local scroll = vgui.Create("DScrollPanel", parent)
    scroll:Dock(FILL)

    local function Build()
        if not IsValid(scroll) then return end
        scroll:Clear()

        local title = scroll:Add("DLabel")
        title:Dock(TOP); title:SetTall(RSY(40)); title:DockMargin(RSX(4), RSY(2), 0, RSY(10))
        title:SetFont("ArkBarriereUI_Big"); title:SetTextColor(TEXT_WHITE)
        title:SetText("BARRIÈRE — " .. tostring(faction):upper())

        if not _data or _data.village ~= faction then
            local l = scroll:Add("DLabel")
            l:Dock(TOP); l:SetTall(RSY(36)); l:DockMargin(RSX(4), 0, 0, 0)
            l:SetFont("ArkBarriereUI_Body"); l:SetTextColor(TEXT_DIM)
            l:SetText("Chargement...")
            return
        end

        -- ── Etat de la barriere (lecture seule) ─────────────────────────────
        -- L'armement reste un geste de staff (commande sam « barriere ») : le
        -- bureau l'affiche pour que le haut commandement sache si la garde est
        -- en place, il ne le decide pas.
        local active = _data.active
        local state = scroll:Add("DPanel")
        state:Dock(TOP); state:SetTall(RSY(72)); state:DockMargin(RSX(4), 0, RSX(4), RSY(14))
        state.Paint = function(self, w, h)
            draw.RoundedBox(RSY(10), 0, 0, w, h, CARD_BG)
            draw.RoundedBox(RSY(10), 0, 0, RSX(4), h, active and SUCCESS or DANGER)
            draw.SimpleText(active and "BARRIÈRE ARMÉE" or "BARRIÈRE INACTIVE",
                "ArkBarriereUI_Name", RSX(20), h / 2 - RSY(10),
                active and SUCCESS or DANGER, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(active
                    and "Toute entrée ennemie fait sonner l'alerte et marque l'intrus."
                    or  "Aucune détection en cours sur le territoire du village.",
                "ArkBarriereUI_Body", RSX(20), h / 2 + RSY(14),
                TEXT_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        -- ── Grade prevenu ───────────────────────────────────────────────────
        local sect1 = scroll:Add("DLabel")
        sect1:Dock(TOP); sect1:SetTall(RSY(28)); sect1:DockMargin(RSX(4), 0, 0, RSY(8))
        sect1:SetFont("ArkBarriereUI_Sect"); sect1:SetTextColor(TEXT_WHITE)
        sect1:SetText("Qui est prévenu")

        local cur = _data.minGrade or ""
        local gradeCard = scroll:Add("DPanel")
        gradeCard:Dock(TOP); gradeCard:SetTall(RSY(76)); gradeCard:DockMargin(RSX(4), 0, RSX(4), RSY(16))
        gradeCard.Paint = function(self, w, h)
            draw.RoundedBox(RSY(10), 0, 0, w, h, CARD_BG)
            draw.SimpleText(GradeLabel(cur) .. " et au-dessus", "ArkBarriereUI_Name",
                RSX(20), h / 2 - RSY(10), GOLD, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("Reçoivent l'appel de la barrière et voient les intrus à l'écran.",
                "ArkBarriereUI_Body", RSX(20), h / 2 + RSY(14),
                TEXT_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local changeBtn = MakeButton(gradeCard, "MODIFIER", ACCENT, ACCENT_H, "ArkBarriereUI_Body")
        changeBtn:SetSize(RSX(170), RSY(42))
        gradeCard.PerformLayout = function(self, w, h)
            changeBtn:SetPos(w - RSX(170) - RSX(16), (h - RSY(42)) / 2)
        end
        changeBtn.DoClick = function()
            -- DermaMenu : deja habille par le skin du projet.
            local menu = DermaMenu()
            for _, g in ipairs(ARK_GRADES_ORDERED or {}) do
                menu:AddOption(GradeLabel(g) .. (g == cur and "   ✓" or ""), function()
                    if g == cur then return end
                    Derma_Query(
                        "Faire porter l'alerte de la barrière aux " .. GradeLabel(g)
                            .. " et au-dessus ?",
                        "BARRIÈRE",
                        "CONFIRMER", function()
                            net.Start("ARK_Barriere_SetGrade")
                                net.WriteString(faction)
                                net.WriteString(g)
                            net.SendToServer()
                        end,
                        "ANNULER")
                end)
            end
            menu:Open()
        end

        -- ── Journal des intrusions ──────────────────────────────────────────
        local sect2 = scroll:Add("DLabel")
        sect2:Dock(TOP); sect2:SetTall(RSY(28)); sect2:DockMargin(RSX(4), 0, 0, RSY(8))
        sect2:SetFont("ArkBarriereUI_Sect"); sect2:SetTextColor(TEXT_WHITE)
        sect2:SetText("Journal des intrusions")

        local logs = _data.logs or {}
        if #logs == 0 then
            local l = scroll:Add("DLabel")
            l:Dock(TOP); l:SetTall(RSY(40)); l:DockMargin(RSX(4), 0, 0, 0)
            l:SetFont("ArkBarriereUI_Body"); l:SetTextColor(TEXT_DIM)
            l:SetText("Aucune intrusion enregistrée.")
            return
        end

        for _, entry in ipairs(logs) do
            local when = entry.t > 0 and os.date("%d/%m/%Y  %H:%M", entry.t) or "?"
            local who  = entry.name ~= "" and entry.name or "Inconnu"
            local from = entry.from ~= "" and entry.from or "sans village"
            local zone = entry.zone or ""

            local row = scroll:Add("DPanel")
            row:Dock(TOP); row:SetTall(RSY(52)); row:DockMargin(RSX(4), 0, RSX(4), RSY(6))
            row.Paint = function(self, w, h)
                draw.RoundedBox(RSY(8), 0, 0, w, h, PANEL_IN)
                draw.RoundedBox(RSY(8), 0, 0, RSX(3), h, ACCENT)

                draw.SimpleText(who, "ArkBarriereUI_Name", RSX(18), h / 2 - RSY(9),
                    TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

                local sub = from
                if zone ~= "" then sub = sub .. "  ·  " .. zone end
                draw.SimpleText(sub, "ArkBarriereUI_Small", RSX(18), h / 2 + RSY(12),
                    TEXT_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

                draw.SimpleText(when, "ArkBarriereUI_Body", w - RSX(18), h / 2,
                    TEXT_DIM, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end
    end

    -- La vue se reconstruit toute seule quand la reponse arrive. Le callback est
    -- garde tant que le panneau existe ; on ne laisse jamais un rebuild pointer
    -- sur un scroll detruit (changement d'onglet, fermeture du bureau).
    _rebuild = function()
        if not IsValid(scroll) then _rebuild = nil return end
        Build()
    end
    scroll.OnRemove = function() _rebuild = nil end

    -- On repart d'une ardoise vide : sans ca, ouvrir le bureau d'un autre
    -- village afficherait une seconde les donnees du precedent.
    _data = nil
    Build()

    net.Start("ARK_Barriere_OfficeRequest")
        net.WriteString(faction)
    net.SendToServer()
end

