-- oink.industries
-- lua source: addons/ark_reroll/lua/autorun/client/cl_reroll_pupils.lua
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

if SERVER then return end

ARK_REROLL_PUPILS = ARK_REROLL_PUPILS or {}
ARK_REROLL_PUPILS.Config = ARK_REROLL_PUPILS.Config or {}

local function RX(x) return x * math.min(ScrW() / 1920, ScrH() / 1080) end
local function RY(y) return y * math.min(ScrW() / 1920, ScrH() / 1080) end

-- Charte ARK_UI. RNDX directement : ark_ui se charge après cet addon, donc la
-- globale ARK_UI n'existe pas quand ce fichier est lu.
local RNDX = include("rndx.lua")
local function S(v) return math.max(1, math.floor(v * (ScrH() / 1080))) end

-- Polices LOCALES : celles qu'elles remplacent (ArkRerollMons*, ArkBoutique*)
-- étaient toutes dimensionnées en RX = ScrW()/1920, on garde donc ce facteur
-- pour ne pas changer la taille du texte dans une mise en page inchangée. Les
-- ArkUI_*, elles, suivent ScrH()/1080 : les citer ici ferait grossir le texte
-- sans faire grossir les cadres. Familles et tailles de la charte.
-- Bloc identique dans cl_reroll_kg.lua.
local ARKREROLL_FONTS = {
    ["ArkReroll_Display"] = { "JANSINA", 42, 500 },
    ["ArkReroll_H1"]      = { "JANSINA", 30, 500 },
    ["ArkReroll_H2"]      = { "JANSINA", 22, 700 },
    ["ArkReroll_Body"]    = { "JANSINA",          21, 500 },
    ["ArkReroll_Small"]   = { "JANSINA",          17, 500 },
    ["ArkReroll_Tiny"]    = { "JANSINA",          15, 500 },
}
local function BuildRerollFonts()
    local f = math.min(ScrW() / 1920, ScrH() / 1080)
    for name, def in pairs(ARKREROLL_FONTS) do
        surface.CreateFont(name, {
            font      = def[1],
            size      = math.max(1, math.floor(def[2] * f)),
            weight    = def[3],
            antialias = true,
            extended  = true,
        })
    end
end
BuildRerollFonts()
hook.Add("OnScreenSizeChanged", "ArkReroll_Pupils_Fonts", BuildRerollFonts)

local F_DISPLAY = "ArkReroll_Display" -- Chinese Rocks : titre d'écran
local F_TITRE   = "ArkReroll_H1"      -- Chinese Rocks : gros bouton
local F_BTN     = "ArkReroll_H2"      -- Chinese Rocks : onglets
local F_TXT     = "ArkReroll_Body"    -- Poppins : texte courant
local F_TINY    = "ArkReroll_Tiny"    -- Poppins : légendes serrées

local COL_TEXTE  = Color(232, 238, 246)
local COL_MUET   = Color(146, 160, 181)
local COL_DIM    = Color(97, 110, 131)
local COL_OR     = Color(232, 168, 72)
local COL_ENCRE  = Color(20, 17, 11)   -- texte posé SUR de l'or
local COL_CARTE  = Color(26, 33, 45)
local COL_CARTE2 = Color(34, 43, 58)
local COL_BORD   = Color(44, 55, 74)
local COL_BORD2  = Color(60, 75, 99)
local COL_DANGER = Color(226, 84, 84)

-- couleurs de travail : réutilisées à chaque frame, aucune Color allouée dans
-- un Paint (OPTIMISATION.md). Les textes composés, eux, sont hissés hors des
-- Paint plein écran et recalculés seulement quand leur source change.
local sc1, sc2, sc3 = Color(0, 0, 0), Color(0, 0, 0), Color(0, 0, 0)
local function Mix(sc, a, b, t)
    -- Lerp(FrameTime() * 14, ...) dépasse 1 sous 14 fps : sans borne les canaux
    -- partent au-dessus de 255.
    t = math.Clamp(t, 0, 1)
    sc.r = a.r + (b.r - a.r) * t
    sc.g = a.g + (b.g - a.g) * t
    sc.b = a.b + (b.b - a.b) * t
    sc.a = (a.a or 255) + ((b.a or 255) - (a.a or 255)) * t
    return sc
end
local function Alpha(sc, col, a)
    -- Borne obligatoire : les appelants ecrivent "150 + 105 * _hov" avec un _hov
    -- issu de Lerp(FrameTime() * 14, ...), qui depasse 1 sous 14 images/seconde.
    -- Color() bornait ses arguments, l'ecriture directe du champ non.
    sc.r, sc.g, sc.b, sc.a = col.r, col.g, col.b, math.Clamp(a, 0, 255)
    return sc
end

-- 08/12 (chargement du jeu) : ces images etaient decodees par chaque joueur au chargement. Chacune l'est
-- maintenant a son premier dessin.
local CHEMINS_MATS = {
    BG      = { "ark_reroll/Ark_Background.png", "smooth noclamp" },
    Base    = { "ark_reroll/ark_rerollbase.png", "smooth noclamp" },
    Btn     = { "ark_reroll/Ark_Bouton.png", "smooth noclamp" },
    Arrow   = { "ark_reroll/ark_arrow.png", "smooth noclamp" },
    Cursor  = { "ark_reroll/ark_curseur.png", "smooth noclamp" },
    GemBg   = { "ark_boutiquev2/ark_reroll/ark_back_gemme.png", "smooth noclamp" },
    GemPlus = { "ark_boutiquev2/ark_reroll/ark_plus_gemme.png", "smooth noclamp" },
}
local MATS = setmetatable({}, { __index = function(t, k)
    local c = CHEMINS_MATS[k]
    if not c then return nil end
    local m = Material(c[1], c[2])
    rawset(t, k, m)
    return m
end })

local PALETTE_MATS = { [1] = {}, [2] = {} }

local function EnsurePaletteMats(paletteId)
    if PALETTE_MATS[paletteId] and #PALETTE_MATS[paletteId] > 0 then return end
    local cfg = ARK_REROLL_PUPILS.Config.Palettes and ARK_REROLL_PUPILS.Config.Palettes[paletteId]
    if not cfg then return end
    PALETTE_MATS[paletteId] = {}
    for i = 1, cfg.count do
        PALETTE_MATS[paletteId][i] = Material(cfg.icons[i], "smooth noclamp")
    end
end

local function GetPupilIcon(paletteId, index)
    EnsurePaletteMats(paletteId)
    return PALETTE_MATS[paletteId] and PALETTE_MATS[paletteId][index] or MATS.Base
end

-- ── MA PUPILLE ──
-- Ce que le serveur dit de la pupille du personnage. Lui seul decide : l'ecran
-- n'envoie que « equiper » ou « retirer », jamais un materiau.
ARK_REROLL_PUPILS.MaPupille = ARK_REROLL_PUPILS.MaPupille
    or { connu = false, mat = "", porte = false, peutPorter = false, liste = {}, choix = 0, yeuxLibres = false, version = 0 }

local function DemanderEtat()
    net.Start("ArkRerollPupils_Etat")
    net.SendToServer()
end

net.Receive("ArkRerollPupils_Etat", function()
    local E = ARK_REROLL_PUPILS.MaPupille
    E.connu = net.ReadBool()
    E.liste = {}
    if E.connu then
        E.mat        = net.ReadString()
        E.porte      = net.ReadBool()
        E.peutPorter = net.ReadBool()
        -- LA COLLECTION DU COMPTE (18/10/2026) : toutes les pupilles tirees. Elles
        -- restent apres une mort RP et s'equipent sur n'importe quel personnage.
        for i = 1, net.ReadUInt(8) do E.liste[i] = net.ReadString() end
        E.yeuxLibres = net.ReadBool()
    else
        E.mat, E.porte, E.peutPorter, E.yeuxLibres = "", false, false, false
    end
    -- La pupille montree par la carte : celle du personnage si la collection la
    -- contient, sinon la premiere de la collection.
    E.choix = 0
    for i, m in ipairs(E.liste) do
        if m == E.mat then E.choix = i break end
    end
    if E.choix == 0 and #E.liste > 0 then E.choix = 1 end
    E.attente = nil
    E.version = (E.version or 0) + 1
end)

function ARK_REROLL_PUPILS.OpenUI(parent)

    if GetGlobalBool("ArkaiaDB_Maintenance", false) then
        if ARK_ShowLocalNotification then
            ARK_ShowLocalNotification("REROLL", "Service temporairement indisponible.", "error")
        else
            LocalPlayer():ChatPrint("[REROLL PUPILLE] Service temporairement indisponible (maintenance).")
        end
        return
    end

    if IsValid(ARK_REROLL_PUPILS.Panel) then ARK_REROLL_PUPILS.Panel:Remove() end

    local pnl = vgui.Create("DPanel", parent)
    ARK_REROLL_PUPILS.Panel = pnl
    pnl:SetSize(ScrW(), ScrH())
    pnl:SetAlpha(0)
    pnl:AlphaTo(255, 0.4)
    pnl:MakePopup()

    local activePalette = 1
    -- Ecran habille : les gemmes se choisissent a l'ecran, avant LANCER, avec
    -- le meme selecteur que le reroll de KG. Sans les images, la fenetre de
    -- paiement commune apres LANCER.
    local habille = ArkBoutique.Design and ArkBoutique.Design.Ready() or false
    local choixDevise
    local function PrixPalette()
        local cfg = ARK_REROLL_PUPILS.Config.Palettes and ARK_REROLL_PUPILS.Config.Palettes[activePalette]
        return cfg and cfg.price or 100
    end

    local gemPnl = vgui.Create("DPanel", pnl)
    gemPnl:SetSize(RX(240), RY(45))
    gemPnl:SetPos(RX(1552), RY(65))
    gemPnl.Paint = function(self, w, h)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(MATS.GemBg)
        surface.DrawTexturedRect(0, 0, w, h)
        local gems = (ArkBoutique and ArkBoutique.GetGems and ArkBoutique.GetGems() or LocalPlayer():GetNWInt("ark_gems", 0))
        draw.SimpleText(string.Comma(gems), F_TXT, w / 2 - RX(5), h / 2, COL_TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local plusBtn = vgui.Create("DButton", pnl)
    plusBtn:SetSize(RX(30), RY(30))
    plusBtn:SetPos(RX(1750), RY(71))
    plusBtn:SetText("")
    plusBtn.lerp = 0
    plusBtn.Paint = function(self, w, h)
        self.lerp = Lerp(FrameTime() * 10, self.lerp, self:IsHovered() and 1.15 or 1)
        local scale = self.lerp
        local sw, sh = w * scale, h * scale
        local ox, oy = (sw - w) / 2, (sh - h) / 2
        surface.SetDrawColor(255, 255, 255, self:IsHovered() and 255 or 200)
        surface.SetMaterial(MATS.GemPlus)
        surface.DrawTexturedRect(-ox, -oy, sw, sh)
    end
    plusBtn.DoClick = function()
        local vipItems = ArkBoutique and ArkBoutique.Config and ArkBoutique.Config.VIPItems or {}
        if #vipItems > 0 and vipItems[1].link then
            gui.OpenURL(vipItems[1].link)
        end
    end

    local iconSize = RX(163)
    local iconGap = RX(39)
    local stepSize = iconSize + iconGap
    local startOffsetIcons = 5

    local isRolling = false
    local rollOffset = startOffsetIcons * stepSize
    local targetOffset = rollOffset
    local rollSpeed = 0
    local resultIndex = nil
    local resultPalette = nil
    local stopAnim = nil

    local reel = {}

    local function RandomPupil()
        local cfg = ARK_REROLL_PUPILS.Config.Palettes and ARK_REROLL_PUPILS.Config.Palettes[activePalette]
        if not cfg then return 1 end
        return math.random(1, cfg.count)
    end

    local function PopulateReel()
        reel = {}
        for i = 1, 150 do
            table.insert(reel, RandomPupil())
        end
    end
    PopulateReel()

    local function RecycleOne()
        table.remove(reel, 1)
        table.insert(reel, RandomPupil())
    end

    local function EaseOutQuint(t)
        t = math.Clamp(t, 0, 1)
        return 1 - (1 - t) ^ 5
    end

    local SCISSOR = {
        x = RX(303),
        y = RY(137),
        w = RX(1314),
        h = RY(613),
    }

    -- Icone de la roue : fonction creee une fois, pas a chaque image.
    local function IconeRoue(index) return GetPupilIcon(activePalette, index) end
    pnl.Paint = function(self, w, h)
        if ArkBoutique.Design and ArkBoutique.Design.Ready() then
            local cfg=ARK_REROLL_PUPILS.Config.Palettes[activePalette]
            -- La palette se lit dans sa case, sous la bande ; sous la roue, la
            -- phrase de l'ecran (pour qui, ou ce qui manque).
            return ArkBoutique.Design.RerollPaint(self, "pupille", reel, rollOffset, stepSize, iconSize,
                IconeRoue, cfg.price, nil, self.arkLigne, self.arkLigneCol)
        end


        surface.SetMaterial(MATS.BG)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRect(0, 0, w, h)

        surface.SetMaterial(MATS.Base)
        surface.DrawTexturedRect(RX(200), RY(127), RX(1521), RY(604))

        local reelY = RY(505)
        local reelX_Center = RX(960)

        render.SetScissorRect(SCISSOR.x, SCISSOR.y, SCISSOR.x + SCISSOR.w, SCISSOR.y + SCISSOR.h, true)

        local currentX = reelX_Center - rollOffset
        for i, pupilIdx in ipairs(reel) do
            local x = currentX + (i - 1) * stepSize - (iconSize / 2)
            if x > -RX(500) and x < w + RX(500) then
                local mat = GetPupilIcon(activePalette, pupilIdx)
                surface.SetMaterial(mat)
                surface.SetDrawColor(255, 255, 255, 255)
                surface.DrawTexturedRect(x, reelY, iconSize, iconSize)
            end
        end

        render.SetScissorRect(0, 0, 0, 0, false)

        surface.SetMaterial(MATS.Cursor)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRect(RX(958), RY(500), RX(4), RY(160))

        -- La pupille du personnage vit dans la carte « Ma pupille », plus bas.

        local cfg = ARK_REROLL_PUPILS.Config.Palettes and ARK_REROLL_PUPILS.Config.Palettes[activePalette]
        local price = cfg and cfg.price or 100
        if price ~= self._priceSrc then
            self._priceSrc = price
            self._priceTxt = "Prix : " .. ARK_GEMS.Libelle(price)
        end
        draw.SimpleText(self._priceTxt, F_TXT, RX(1620), RY(750), COL_OR, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

        draw.SimpleText("REROLL PUPILLES", F_DISPLAY, RX(960), RY(100), COL_TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    -- LA PHRASE SOUS LA ROUE : le tirage vise toujours le personnage incarne
    -- (le serveur n'accepte pas d'autre cible), on le dit. Recomposee
    -- seulement quand une de ses sources change.
    local src = {}
    local function MajLigne()
        local prix = PrixPalette()
        local devise = choixDevise and choixDevise.Devise() or nil
        local peut = ARK_GEMS.PeutPayer(LocalPlayer(), prix, devise)
        local cfg = ARK_REROLL_PUPILS.Config.Palettes and ARK_REROLL_PUPILS.Config.Palettes[activePalette]
        local nom = LocalPlayer():GetNWString("Ark_CharacterNameReal", "")
        -- Rerolls gratuits VIP du jour : tant qu'il en reste, aucune devise.
        local g, gmax = 0, 0
        if ARK_VIP_RerollsGratuits then g, gmax = ARK_VIP_RerollsGratuits() end
        if src.devise == devise and src.peut == peut and src.prix == prix and src.cfg == cfg and src.nom == nom
            and src.g == g and src.gmax == gmax then return end
        src.devise, src.peut, src.prix, src.cfg, src.nom, src.g, src.gmax = devise, peut, prix, cfg, nom, g, gmax
        local C = ArkBoutique.Design.C
        if g > 0 then
            local n = cfg and cfg.count or 0
            pnl.arkLigne, pnl.arkLigneCol = "Tirage gratuit VIP (" .. g .. "/" .. gmax .. " aujourd'hui) · "
                .. n .. " pupilles, toutes aussi probables", C.JAUNE
        elseif not peut then
            pnl.arkLigne, pnl.arkLigneCol = ARK_GEMS.Manque(prix, devise), C.ROUGE
        elseif choixDevise and not devise then
            -- Au moins une devise suffit, mais le joueur n'a rien choisi.
            pnl.arkLigne, pnl.arkLigneCol = "Choisissez vos gemmes : bleues ou jaunes.", C.JAUNE
        else
            local n = cfg and cfg.count or 0
            pnl.arkLigne, pnl.arkLigneCol = "Tirage pour " .. (nom ~= "" and nom or "votre personnage")
                .. " · " .. n .. " pupilles, toutes aussi probables", C.BLANC
        end
    end

    pnl.Think = function(self)
        if habille and not isRolling then MajLigne() end
        if not isRolling then return end

        local dt = FrameTime()
        local oldOffset = rollOffset

        if not resultIndex and self.RollStartTime and (CurTime() - self.RollStartTime) > 6 then
            isRolling = false
            self.rollSpeed = 0
            resultIndex = nil
            resultPalette = nil
            ARK_ShowLocalNotification("ERREUR", "Aucune réponse du serveur (cooldown ?).", "error")
            return
        end

        if stopAnim then
            local t = (CurTime() - stopAnim.t0) / stopAnim.dur
            local e = EaseOutQuint(t)
            rollOffset = Lerp(e, stopAnim.from, stopAnim.to)

            if t >= 1 then
                rollOffset = stopAnim.to
                stopAnim = nil
                isRolling = false
                self:OnRollEnd()
                resultIndex = nil
                resultPalette = nil
                self.rollSpeed = 0
            end
        else

            self.rollSpeed = self.rollSpeed or 0
            local targetSpeed = 900
            self.rollSpeed = Lerp(dt * 2, self.rollSpeed, targetSpeed)
            rollOffset = rollOffset + self.rollSpeed * dt

            local safeMax = stepSize * 105
            while rollOffset > safeMax do
                rollOffset = rollOffset - stepSize
                RecycleOne()
            end
        end

        if math.floor(oldOffset / stepSize) ~= math.floor(rollOffset / stepSize) then
            LocalPlayer():EmitSound("garrysmod/ui_hover.wav", 60, 100 + math.random(20))
        end
    end

    -- Equipee tout de suite, ou seulement gardee (yeux greffes, creves ou de
    -- clan) : le serveur le dit avec le resultat.
    local resultPorte = true

    function pnl:OnRollEnd()
        surface.PlaySound("narutorp/ui_luckdraw_001.wav")
        if resultPorte then
            ARK_ShowLocalNotification("NOUVELLE PUPILLE", "Vos yeux ont changé !", "success")
        else
            ARK_ShowLocalNotification("NOUVELLE PUPILLE", "Ajoutée à votre collection (« Ma pupille »).", "success")
        end
        -- La carte « Ma pupille » ne bouge qu'ici : plus tot, elle devoilait le
        -- tirage avant l'arret de la roue.
        DemanderEtat()
    end

    local function CreatePaletteTab(paletteId, label, xPos)
        local tab = vgui.Create("DButton", pnl)
        tab:SetSize(RX(200), RY(45))
        tab:SetPos(xPos, RY(880))
        tab:SetText("")
        tab.lerp = 0

        tab.Paint = function(self, w, h)
            local isActive = (activePalette == paletteId)
            self.lerp = Lerp(FrameTime() * 14, self.lerp, self:IsHovered() and 1 or 0)

            RNDX.Draw(S(9), 0, 0, w, h, Mix(sc1, COL_CARTE, COL_CARTE2, isActive and 1 or self.lerp))
            RNDX.DrawOutlined(S(9), 0, 0, w, h,
                isActive and COL_OR or Mix(sc2, COL_BORD, COL_BORD2, self.lerp), 1)

            local cfg = ARK_REROLL_PUPILS.Config.Palettes and ARK_REROLL_PUPILS.Config.Palettes[paletteId]
            local price = cfg and cfg.price or 100
            local textColor = isActive and COL_OR or Mix(sc3, COL_MUET, COL_TEXTE, self.lerp)
            draw.SimpleText(label .. " (" .. price .. " G)", F_BTN, w / 2, h / 2, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        tab.OnCursorEntered = function()
            LocalPlayer():EmitSound("ark_sound/ark_hover.wav", 60, 100)
        end

        tab.DoClick = function()
            if isRolling then return end
            if activePalette == paletteId then return end
            activePalette = paletteId
            PopulateReel()
            rollOffset = startOffsetIcons * stepSize
            LocalPlayer():EmitSound("ark_sound/ark_click.wav")
        end

        return tab
    end

    -- Ecran habille : les palettes sont des cases sous la bande (plus bas).
    if not habille then
        CreatePaletteTab(1, "Palette 1", RX(710))
        CreatePaletteTab(2, "Palette 2", RX(1010))
    end

    local launchBtn = vgui.Create("DButton", pnl)
    launchBtn:SetSize(RX(298), RY(58))
    launchBtn:SetPos(RX(815), RY(708))
    launchBtn:SetText("")
    launchBtn.lerp = 0

    launchBtn.Paint = function(self, w, h)
        local cfg = ARK_REROLL_PUPILS.Config.Palettes and ARK_REROLL_PUPILS.Config.Palettes[activePalette]
        local price = cfg and cfg.price or 100
        local hasEnough = ARK_GEMS.PeutPayer(LocalPlayer(), price)

        local hovered = self:IsHovered() and (not isRolling or resultIndex)
        self.lerp = Lerp(FrameTime() * 10, self.lerp, (hovered and hasEnough) and 1 or 0)

        local zoomFactor = 0.05 * self.lerp
        local extraW = w * zoomFactor
        local extraH = h * zoomFactor

        -- bouton primaire : aplat d'accent, texte sombre par-dessus
        DisableClipping(true)
            local bx, by = -extraW * 0.5, -extraH * 0.5
            local bw, bh = w + extraW, h + extraH
            if hasEnough then
                RNDX.Draw(S(999), bx, by, bw, bh, Mix(sc1, COL_OR, COL_TEXTE, 0.18 * self.lerp))
            else
                RNDX.Draw(S(999), bx, by, bw, bh, Alpha(sc1, COL_CARTE, 235))
                RNDX.DrawOutlined(S(999), bx, by, bw, bh, COL_BORD, 1)
            end
        DisableClipping(false)

        local btnText = isRolling and "PASSER" or "LANCER"
        -- état désactivé : même traitement que le LANCER de l'écran KG
        local txtCol = hasEnough and Alpha(sc2, COL_ENCRE, 200 + 55 * self.lerp) or Alpha(sc2, COL_DIM, 200)
        draw.SimpleText(btnText, F_TITRE, w * 0.5, h * 0.5, txtCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        if not hasEnough and not isRolling then
            draw.SimpleText("Il faut " .. ARK_GEMS.Libelle(price), F_TINY, w * 0.5, h + RY(5), COL_DANGER, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
    end

    launchBtn.OnCursorEntered = function()
        LocalPlayer():EmitSound("ark_sound/ark_hover.wav", 60, 100)
    end

    launchBtn.DoClick = function(self)

        if isRolling then
            if stopAnim then
                stopAnim.from = rollOffset
                stopAnim.t0 = CurTime()
                stopAnim.dur = 0.4
                LocalPlayer():EmitSound("ark_sound/ark_click.wav")
            else
                self.ShouldInstantStop = true
                LocalPlayer():EmitSound("ark_sound/ark_click.wav")
            end
            return
        end

        self.NextAllowed = self.NextAllowed or 0
        if CurTime() < self.NextAllowed then
            LocalPlayer():EmitSound("common/wpn_denyselect.wav")
            return
        end
        self.NextAllowed = CurTime() + 2

        local cfg = ARK_REROLL_PUPILS.Config.Palettes and ARK_REROLL_PUPILS.Config.Palettes[activePalette]
        local price = cfg and cfg.price or 100
        -- Ecran habille : des gemmes choisies a l'ecran, qui suffisent seules.
        -- Sans choix, rien ne part : jamais de devise prise a sa place.
        local choix = choixDevise and choixDevise.Devise() or nil
        -- Un reroll gratuit VIP du jour part sans devise : rien n'est debite.
        local gratuit = ARK_VIP_RerollsGratuits and (ARK_VIP_RerollsGratuits()) > 0
        if not gratuit and choixDevise and not choix then
            LocalPlayer():EmitSound("common/wpn_denyselect.wav")
            return
        end
        if not gratuit and not ARK_GEMS.PeutPayer(LocalPlayer(), price, choix) then
            LocalPlayer():EmitSound("common/wpn_denyselect.wav")
            ARK_ShowLocalNotification("ERREUR", choix and ARK_GEMS.Manque(price, choix) or ("Il faut " .. ARK_GEMS.Libelle(price) .. "."), "error")
            return
        end

        -- LE JOUEUR CHOISIT SES GEMMES, puis la roue part. La palette est
        -- figee au clic ; la devise voyage avec la demande.
        local btn = self
        local palette = activePalette
        local function Lancer(devise)
            if not IsValid(pnl) or not IsValid(btn) or isRolling then return end
            net.Start("ArkRerollPupils_Perform")
                net.WriteUInt(palette, 4)
                ARK_GEMS.EcrireDevise(devise)
            net.SendToServer()

            PopulateReel()
            rollOffset = startOffsetIcons * stepSize
            isRolling = true
            resultIndex = nil
            resultPalette = nil
            stopAnim = nil
            btn.ShouldInstantStop = false
            pnl.RollStartTime = CurTime()
            pnl.rollSpeed = 0
            LocalPlayer():EmitSound("ark_sound/ark_click.wav")
        end

        -- Tirage gratuit VIP, ou ecran habille (devise deja choisie) : pas de
        -- fenetre.
        if gratuit or choix then
            Lancer(choix)
            return
        end

        ARK_GEMS.Demander{
            titre = "Reroll pupille",
            texte = "Un tirage dans la " .. ((cfg and cfg.name) or ("palette " .. palette)) .. ".",
            prix = price,
            onChoix = Lancer,
        }
    end

    local backBtn = vgui.Create("DButton", pnl)
    backBtn:SetSize(RX(150), RY(40))
    backBtn:SetPos(RX(101), RY(993))
    backBtn:SetText("")
    backBtn._hov = 0
    backBtn.Paint = function(self, w, h)
        self._hov = Lerp(FrameTime() * 14, self._hov, self:IsHovered() and 1 or 0)
        surface.SetMaterial(MATS.Arrow)
        surface.SetDrawColor(255, 255, 255, 150 + 105 * self._hov)
        surface.DrawTexturedRect(0, (h - RY(23)) / 2, RX(26), RY(23))
        draw.SimpleText("Retour", F_TXT, RX(35), h / 2, Mix(sc1, COL_MUET, COL_TEXTE, self._hov), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    backBtn.DoClick = function()
        if isRolling then return end
        pnl:AlphaTo(0, 0.3, 0, function() pnl:Remove() end)
    end

    -- ── MA PUPILLE ──
    -- La pupille tiree reste au personnage. On l'equipe ou on la retire ici,
    -- gratuitement ; retiree, ce sont les yeux regles chez le chirurgien qui se
    -- voient. Meme place dans les deux habillages, a gauche des onglets.
    -- L'etat d'une ouverture precedente peut etre celui d'un autre personnage :
    -- on repart de zero jusqu'a la reponse.
    local E = ARK_REROLL_PUPILS.MaPupille
    E.connu, E.attente, E.mat, E.porte, E.peutPorter = false, nil, "", false, false
    E.liste, E.choix, E.yeuxLibres = {}, 0, false
    E.version = (E.version or 0) + 1
    DemanderEtat()

    local CARTE_W, CARTE_H, BTN_W, BTN_H = 520, 96, 128, 44

    local carte = vgui.Create("DPanel", pnl)
    carte:SetSize(RX(CARTE_W), RY(CARTE_H))
    carte:SetPos(RX(180), RY(852))
    carte._ver = -1
    carte._relance = CurTime() + 3

    -- Une demande peut se perdre (cadence reseau) : on la refait toutes les
    -- 3 s tant que l'etat est inconnu, et quand une reponse n'arrive pas.
    -- Jamais pendant la roue : la reponse devoilerait le tirage avant l'arret.
    carte.Think = function(self)
        local now = CurTime()
        if E.attente and now > E.attente then
            E.attente = nil
            self._relance = now + 3
            DemanderEtat()
        elseif not E.connu and not isRolling and now > self._relance then
            self._relance = now + 3
            DemanderEtat()
        end
    end

    -- Textes et icone ne se refont qu'au changement d'etat : rien n'est
    -- fabrique dans le Paint.
    -- La pupille montree : celle choisie dans la collection (fleches), sinon celle
    -- du personnage. Le bouton agit sur elle.
    local function Montree()
        return (E.choix > 0 and E.liste[E.choix]) or E.mat
    end
    local function MontreePortee()
        return E.porte and Montree() == E.mat
    end
    local function MajCarte(self)
        self._ver = E.version
        local mat = Montree()
        local p, i = ARK_REROLL_PUPILS.EstPupille(mat)
        local cfg = p and ARK_REROLL_PUPILS.Config.Palettes[p]
        self._portee = MontreePortee()
        self._icone = p and GetPupilIcon(p, i) or nil
        self._titre = (#E.liste > 1) and ("MA PUPILLE  ·  " .. E.choix .. " / " .. #E.liste) or "MA PUPILLE"
        if not E.connu then
            self._nom, self._statut = "...", ""
        elseif not p then
            self._nom, self._statut = "Aucune pupille", "Obtenez-en une par un tirage."
        else
            self._nom = (cfg and cfg.name or "Palette") .. " · n°" .. i
            if self._portee then
                self._statut = "Équipée"
            elseif not E.yeuxLibres then
                self._statut = "Yeux non libres"
            elseif mat == E.mat then
                self._statut = "Retirée"
            else
                self._statut = "Dans votre collection"
            end
        end
        -- L'explication longue va dans l'infobulle, pas dans la carte.
        self:SetTooltip((p and not self._portee and not E.yeuxLibres)
            and "Une orbite vide, un œil crevé ou une pupille de clan ne se recouvrent pas."
            or "Vos pupilles appartiennent à votre compte : elles restent après une mort RP et s'équipent sur tous vos personnages. Retirée, vos yeux redeviennent ceux du chirurgien.")
    end

    carte.Paint = function(self, w, h)
        if self._ver ~= E.version then MajCarte(self) end
        RNDX.Draw(S(9), 0, 0, w, h, COL_CARTE)
        RNDX.DrawOutlined(S(9), 0, 0, w, h, self._portee and COL_OR or COL_BORD, 1)

        local pad = RY(12)
        local ic = h - pad * 2
        if self._icone then
            surface.SetMaterial(self._icone)
            surface.SetDrawColor(255, 255, 255, 255)
            surface.DrawTexturedRect(pad, pad, ic, ic)
        else
            RNDX.DrawOutlined(S(999), pad, pad, ic, ic, COL_BORD2, 1)
        end

        local tx = pad * 2 + ic
        draw.SimpleText(self._titre or "MA PUPILLE", F_TINY, tx, RY(22), COL_MUET, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(self._nom, F_TXT, tx, RY(48), COL_TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(self._statut, F_TINY, tx, RY(74), self._portee and COL_OR or COL_MUET, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local porterBtn = vgui.Create("DButton", carte)
    porterBtn:SetText("")
    porterBtn:SetSize(RX(BTN_W), RY(BTN_H))
    porterBtn:SetPos(RX(CARTE_W - 12 - BTN_W), RY((CARTE_H - BTN_H) / 2))
    porterBtn.lerp = 0

    local function PorterActif()
        if not E.connu or isRolling then return false end
        if E.attente and CurTime() < E.attente then return false end
        if not ARK_REROLL_PUPILS.EstPupille(Montree()) then return false end
        if MontreePortee() then return true end     -- RETIRER
        return E.yeuxLibres                         -- EQUIPER celle montree
    end

    porterBtn.Paint = function(self, w, h)
        local actif = PorterActif()
        self.lerp = Lerp(FrameTime() * 14, self.lerp, (actif and self:IsHovered()) and 1 or 0)
        local txtCol
        local retirer = MontreePortee()
        if actif and not retirer then
            -- EQUIPER : bouton primaire, aplat d'accent et texte sombre
            RNDX.Draw(S(999), 0, 0, w, h, Mix(sc1, COL_OR, COL_TEXTE, 0.18 * self.lerp))
            txtCol = COL_ENCRE
        elseif actif then
            -- RETIRER : bouton secondaire, contour
            RNDX.Draw(S(999), 0, 0, w, h, Mix(sc1, COL_CARTE2, COL_BORD2, self.lerp))
            RNDX.DrawOutlined(S(999), 0, 0, w, h, COL_BORD2, 1)
            txtCol = COL_TEXTE
        else
            RNDX.Draw(S(999), 0, 0, w, h, Alpha(sc1, COL_CARTE2, 235))
            RNDX.DrawOutlined(S(999), 0, 0, w, h, COL_BORD, 1)
            txtCol = COL_DIM
        end
        draw.SimpleText(retirer and "RETIRER" or "ÉQUIPER", F_BTN, w * 0.5, h * 0.5, txtCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    porterBtn.OnCursorEntered = function()
        LocalPlayer():EmitSound("ark_sound/ark_hover.wav", 60, 100)
    end

    porterBtn.DoClick = function()
        if not PorterActif() then
            LocalPlayer():EmitSound("common/wpn_denyselect.wav")
            return
        end
        -- Inerte jusqu'a la reponse du serveur ; filet de 4 s si elle se perd.
        E.attente = CurTime() + 4
        -- Equiper envoie le RANG de la pupille montree dans la collection (le
        -- serveur relit la sienne), jamais un materiau ; 0 = celle du personnage.
        local retirer = MontreePortee()
        net.Start("ArkRerollPupils_Porter")
            net.WriteUInt(retirer and 2 or 1, 2)
            if not retirer then net.WriteUInt(math.Clamp(E.choix or 0, 0, 255), 8) end
        net.SendToServer()
        LocalPlayer():EmitSound("ark_sound/ark_click.wav")
    end

    -- PARCOURIR LA COLLECTION DU COMPTE. Montrer une pupille n'equipe rien : le
    -- bouton le fait, sur celle qui est montree. Fleches visibles des 2 pupilles.
    local FLECHE = 30
    local fleches = {}
    local function Fleche(sens, x)
        local b = vgui.Create("DButton", carte)
        b:SetText("")
        b:SetSize(RX(FLECHE), RY(FLECHE))
        b:SetPos(RX(x), RY((CARTE_H - FLECHE) / 2))
        b:SetVisible(false)
        b.arkSens = sens
        b.Paint = function(self, w, h)
            local survol = self:IsHovered() and not isRolling
            RNDX.Draw(S(999), 0, 0, w, h, survol and COL_CARTE2 or Alpha(sc1, COL_CARTE2, 170))
            RNDX.DrawOutlined(S(999), 0, 0, w, h, survol and COL_BORD2 or COL_BORD, 1)
            draw.SimpleText(sens < 0 and "<" or ">", F_TXT, w * 0.5, h * 0.5, survol and COL_TEXTE or COL_MUET,
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.OnCursorEntered = function()
            LocalPlayer():EmitSound("ark_sound/ark_hover.wav", 60, 100)
        end
        b.DoClick = function()
            if #E.liste < 2 or isRolling then return end
            E.choix = ((E.choix - 1 + sens) % #E.liste) + 1
            E.version = (E.version or 0) + 1
            LocalPlayer():EmitSound("ark_sound/ark_click.wav")
        end
        fleches[#fleches + 1] = b
    end
    Fleche(-1, CARTE_W - 12 - BTN_W - 8 - FLECHE * 2 - 4)
    Fleche(1, CARTE_W - 12 - BTN_W - 8 - FLECHE)
    -- Un panneau cache ne reflechit plus : c'est la carte, toujours visible, qui
    -- montre ou cache les fleches.
    local carteThink = carte.Think
    carte.Think = function(self)
        carteThink(self)
        local v = #E.liste > 1
        for _, b in ipairs(fleches) do
            if b:IsVisible() ~= v then b:SetVisible(v) end
        end
    end

    if habille then
        local D = ArkBoutique.Design
        local C = D.C
        local k = D.Polices()
        local function Fige() return isRolling end
        D.SkinReroll(pnl, "pupille", launchBtn, backBtn, gemPnl, plusBtn, function() return isRolling end, function()
            if ARK_VIP_RerollsGratuits and (ARK_VIP_RerollsGratuits()) > 0 then return true end
            local devise = choixDevise and choixDevise.Devise() or nil
            return devise ~= nil and ARK_GEMS.PeutPayer(LocalPlayer(), PrixPalette(), devise)
        end)

        -- LA PALETTE, a gauche sous la bande, comme la cible du reroll de KG.
        local palettes = {}
        for id, cfg in ipairs(ARK_REROLL_PUPILS.Config.Palettes or {}) do
            palettes[#palettes + 1] = { id = id, cfg = cfg }
        end
        local GA = D.GEO.gaucheP
        D.Rangee(pnl, RX(GA.x), RY(GA.y), RX(GA.w), RY(GA.h), "PALETTE", {
            items = function() return palettes end,
            choisi = function(p) return p.id == activePalette end,
            verrou = Fige,
            onClick = function(p)
                if activePalette == p.id then return end
                activePalette = p.id
                PopulateReel()
                rollOffset = startOffsetIcons * stepSize
            end,
            contenu = function(p, case, w, h, sel, ok, t)
                if not case.arkNom then
                    case.arkNom = D.Couper(p.cfg.name or ("Palette " .. p.id), "ArkShopText", w - h - RX(24))
                    case.arkSous = (p.cfg.count or 0) .. " pupilles"
                    case.arkIcone = GetPupilIcon(p.id, 1)
                end
                local s = h - RX(16)
                surface.SetMaterial(case.arkIcone) surface.SetDrawColor(255, 255, 255, 255 * t)
                surface.DrawTexturedRect(RX(8), RX(8), s, s)
                draw.SimpleText(case.arkNom, "ArkShopText", RX(16) + s, h * 0.34, D.Alpha(C.BLANC, (sel and 255 or 215) * t), 0, 1)
                draw.SimpleText(case.arkSous, "ArkShopSmall", RX(16) + s, h * 0.73, D.Alpha(C.TERNE, 120 * t), 0, 1)
            end,
        })

        -- LE CHOIX DES GEMMES : le meme composant que le reroll de KG ; le
        -- prix suit la palette choisie.
        local DR = D.GEO.droiteP
        choixDevise = D.SelecteurDevise(pnl, RX(DR.x), RY(DR.y), RX(DR.w), RY(DR.h), {
            prix = PrixPalette,
            verrou = Fige,
        })

        -- « Taux de drop » est dessine dans l'image de la bande : il devient un
        -- vrai lien (toutes les pupilles d'une palette ont la meme chance).
        local taux = vgui.Create("DButton", pnl)
        taux:SetText("") taux:SetPos(RX(1540), RY(790)) taux:SetSize(RX(180), RY(44))
        taux.Paint = function() end
        taux.OnCursorEntered = function() D.Son("hover") end
        taux.DoClick = function()
            D.Son("tab")
            local lignes = {}
            for _, p in ipairs(palettes) do
                local n = p.cfg.count or 0
                lignes[#lignes + 1] = (p.cfg.name or ("Palette " .. p.id)) .. " · " .. n .. " pupilles · "
                    .. (n > 0 and (string.gsub(string.format("%.2f", 100 / n), "%.", ",")) or "0") .. " % chacune"
            end
            D.Popup(pnl, { w = 760, h = 300, titre = "TAUX DE DROP", dessin = function(w)
                draw.SimpleText("Pupilles · probabilités par tirage", "ArkShopSmall", w / 2, 102 * k, C.JAUNE, 1, 1)
                for i, l in ipairs(lignes) do
                    draw.SimpleText(l, "ArkShopText", w / 2, (150 + (i - 1) * 44) * k, C.BLANC, 1, 1)
                end
            end })
        end

        -- MA PUPILLE : sous LANCER, au theme (case pinceau, boutons de la
        -- livraison). Memes textes, memes regles, meme bouton.
        local G = D.GEO.bas
        carte:SetPos(RX(640), RY(G.y - 8)) carte:SetSize(RX(640), RY(68))
        carte.Paint = function(self, w, h)
            if self._ver ~= E.version then MajCarte(self) end
            if not D.Nine("case", 0, 0, w, h, 0.2 * k) then
                surface.SetDrawColor(21, 21, 21, 255) surface.DrawRect(0, 0, w, h)
            end
            local s = h - 16 * k
            if self._icone then
                surface.SetMaterial(self._icone) surface.SetDrawColor(255, 255, 255, 255)
                surface.DrawTexturedRect(8 * k, 8 * k, s, s)
            else
                D.Image("case", 8 * k, 8 * k, s, s, 110)
            end
            local tx = 20 * k + s
            draw.SimpleText(self._titre or "MA PUPILLE", "ArkShopSmall", tx, h * 0.24, C.JAUNE, 0, 1)
            draw.SimpleText(self._nom, "ArkShopText", tx, h * 0.52, C.BLANC, 0, 1)
            draw.SimpleText(self._statut, "ArkShopSmall", tx, h * 0.8, self._portee and C.JAUNE or C.TERNE, 0, 1)
        end
        porterBtn:SetSize(RX(190), RY(46))
        porterBtn:SetPos(RX(640 - 12 - 190), RY((68 - 46) / 2))
        -- Les fleches de la collection suivent la carte de l'habillage (640 x 68).
        if fleches[1] then fleches[1]:SetPos(RX(640 - 12 - 190 - 8 - FLECHE * 2 - 4), RY((68 - FLECHE) / 2)) end
        if fleches[2] then fleches[2]:SetPos(RX(640 - 12 - 190 - 8 - FLECHE), RY((68 - FLECHE) / 2)) end
        for _, b in ipairs(fleches) do
            local sens = b.arkSens
            b.Paint = function(self, w, h)
                D.HoverImage(self, "btn_auto_p", w, h)
                draw.SimpleText(sens < 0 and "<" or ">", "ArkShopText", w / 2, h / 2, C.BLANC, 1, 1)
            end
        end
        porterBtn.Paint = function(self, w, h)
            local actif = PorterActif()
            -- EQUIPER : bouton d'achat jaune ; RETIRER : contour ; inactif : grise.
            local retirer = MontreePortee()
            if actif and not retirer then
                D.HoverImage(self, "btn_credits", w, h)
                draw.SimpleText("Équiper", "ArkShopText", w / 2, h / 2, C.ENCRE, 1, 1)
            elseif actif then
                D.HoverImage(self, "btn_auto_p", w, h)
                draw.SimpleText("Retirer", "ArkShopText", w / 2, h / 2, C.BLANC, 1, 1)
            else
                D.Image(retirer and "btn_auto_p" or "btn_credits", 0, 0, w, h, 90)
                draw.SimpleText(retirer and "Retirer" or "Équiper", "ArkShopText", w / 2, h / 2, C.TERNE, 1, 1)
            end
        end
    end

    net.Receive("ArkRerollPupils_Result", function()
        local success = net.ReadBool()
        if not success then
            if IsValid(pnl) then
                isRolling = false
                pnl.rollSpeed = 0
            end
            return
        end

        local palId = net.ReadUInt(4)
        local pupilIdx = net.ReadUInt(8)
        local matPath = net.ReadString()
        resultPorte = net.ReadBool()

        resultIndex = pupilIdx
        resultPalette = palId

        if not IsValid(pnl) then
            chat.AddText(Color(50, 255, 50), "[REROLL PUPILLE] ", Color(255, 255, 255), "Nouvelle pupille obtenue !")
            return
        end

        local currentReelPos = math.floor(rollOffset / stepSize)
        local winIndex = currentReelPos + 35

        for i = #reel + 1, winIndex + 10 do
            table.insert(reel, RandomPupil())
        end

        reel[winIndex] = pupilIdx

        targetOffset = (winIndex - 1) * stepSize
        isRolling = true

        stopAnim = {
            from = rollOffset,
            to = targetOffset,
            t0 = CurTime(),
            dur = 7.0,
        }

        if IsValid(launchBtn) and launchBtn.ShouldInstantStop then
            stopAnim.t0 = CurTime()
            stopAnim.dur = 0.8
            launchBtn.ShouldInstantStop = false
        end
    end)
end

