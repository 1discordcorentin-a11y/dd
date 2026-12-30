-- oink.industries
-- lua source: addons/ark_forces_speciales/lua/ark_fs/cl_tablette.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- Forces spéciales : la tablette (ARK_UI), la demande de sceau, la carte de convocation et son repère, les touches.
-- !fs ouvre la tablette (commande attrapée côté serveur), touches : « Rejoindre son chef » (P) et tablette (libre)
-- dans le menu des touches ; le Kage voit aussi la convocation. Le sceau, l'ombre et la traque sont des techniques (slots).

local P = ARK_FS
local rgba = P.Rgba
local SCEAU = P.MAT.sceau

local function action(nom, ecrire)
    net.Start("ArkFS_Action")
    net.WriteString(nom)
    if ecrire then ecrire() end
    net.SendToServer()
end
P.Action = action

local function demanderTablette()
    net.Start("ArkFS_Tablette")
    net.SendToServer()
end

-- notifications de secours (le serveur passe d'abord par ARK_SendNotification)
net.Receive("ArkFS_Info", function()
    local txt = net.ReadString()
    if ARK_SendNotification then ARK_SendNotification("Forces spéciales", txt, "info", 5) end
end)

-- ════════════════════════════════════════════════════════════════════════
-- La tablette
-- ════════════════════════════════════════════════════════════════════════
local FENETRE
local DONNEES

local construire

-- trois façons d'ouvrir : la tablette (!fs), le bureau des forces spéciales (gestion), le dossier lu par le Kage
local TITRES = { tablette = "FORCES SPÉCIALES", bureau = "BUREAU DES FORCES SPÉCIALES",
    lecture = "DOSSIER DES FORCES SPÉCIALES", appel = "CONVOQUER LES FORCES SPÉCIALES" }

local ongletVoulu   -- posé par la touche du menu : ouvrir directement sur CONVOQUER

local function ouvrir(d)
    local UI = ARK_UI
    if not UI then return end
    DONNEES = d
    local mode = d.kage and "appel" or (d.lecture and "lecture" or (d.bureau and "bureau" or "tablette"))
    if IsValid(FENETRE) and FENETRE.Mode == mode then construire(FENETRE, d) return end
    if IsValid(FENETRE) then FENETRE:Close() end
    local f = UI.Frame{ title = TITRES[mode], sub = d.village, w = 1040, h = 700, accent = UI.DANGER,
        onClose = function() FENETRE = nil end }
    FENETRE = f
    f.Mode = mode
    f.Body.Accent = UI.DANGER
    f.Onglet = ongletVoulu or 1
    ongletVoulu = nil
    construire(f, d)
end

net.Receive("ArkFS_Tablette", function()
    local n = net.ReadUInt(16)
    local d = util.JSONToTable(util.Decompress(net.ReadData(n)) or "")
    if d then ouvrir(d) end
end)

local function rangDe(id) return P.RangParId[id] or P.RangParId.recrue end

local function ligneAgent(UI, parent, m, chef, moiId)
    local S = UI.S
    local r = UI.Row(parent, { h = 64, accent = m.rang == "chef" and UI.DANGER or nil })
    r.PaintInner = function(_, w, h)
        local col = m.ombre and UI.VIOLET or (m.en_ligne and UI.SUCCESS or UI.DIM)
        UI.RNDX.DrawCircle(S(26), h * 0.5, S(5), col)
        draw.SimpleText(m.code, UI.F("H2"), S(44), h * 0.5 - S(10), UI.TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(m.nom .. (m.id == moiId and "  ·  toi" or ""), UI.F("Small"), S(44), h * 0.5 + S(12), UI.MUTED,
            TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        UI.Pill(S(330), h * 0.5 - S(12), string.upper(rangDe(m.rang).nom), m.rang == "chef" and UI.DANGER or UI.GOLD)
        draw.SimpleText(m.ombre and "dans l'ombre" or (m.en_ligne and "en ligne" or "absent"), UI.F("Tiny"), S(500), h * 0.5,
            col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    if not chef or m.rang == "chef" then return end
    local function bouton(txt, style, w, cb)
        local b = UI.Button(r, txt, { style = style, h = 40, w = w, onClick = cb })
        b:Dock(RIGHT)
        b:DockMargin(0, S(12), S(10), S(12))
        return b
    end
    if m.en_ligne then
        -- présent : le gérant lui lève le sceau EN PERSONNE (technique du sceau) ; d'ici, il peut le faire éclater
        bouton("FAIRE EXPLOSER", "danger", 180, function()
            UI.Confirm{ title = "FAIRE EXPLOSER LE SCEAU", danger = true, confirm = "FAIRE EXPLOSER",
                text = "Le sceau éclate dans la main de " .. m.code .. " (" .. m.nom .. ") : il meurt. MORT DÉFINITIVE (RPK).",
                onConfirm = function()
                    UI.Confirm{ title = "DERNIÈRE CHANCE", danger = true, confirm = "OUI, LE TUER",
                        text = m.nom .. " sera définitivement mort. Rien ne pourra l'annuler.",
                        onConfirm = function() action("exploser", function() net.WriteUInt(m.id, 32) end) end }
                end }
        end)
    else
        bouton("LEVER (ABSENT)", "ghost", 170, function()
            UI.Confirm{ title = "LEVER LE SCEAU", danger = true, confirm = "LEVER",
                text = m.code .. " (" .. m.nom .. ") est absent : il ne portera plus le sceau des forces spéciales.",
                onConfirm = function() action("lever", function() net.WriteUInt(m.id, 32) end) end }
        end)
    end
    bouton("AUTRE NOM", "ghost", 150, function()
        UI.Confirm{ title = "NOM DE CODE", confirm = "TIRER",
            text = m.nom .. " perd le nom « " .. m.code .. " » : un autre est tiré au hasard.",
            onConfirm = function() action("code", function() net.WriteUInt(m.id, 32) end) end }
    end)
    bouton("RANG", "ghost", 96, function()
        local menu = DermaMenu()
        for _, rg in ipairs(P.Rangs) do
            if rg.id ~= "chef" then
                menu:AddOption(rg.nom, function()
                    action("rang", function() net.WriteUInt(m.id, 32) net.WriteString(rg.id) end)
                end)
            end
        end
        menu:Open()
    end)
end

local function ongletEffectif(UI, f, corps, d)
    local S = UI.S
    local moi = LocalPlayer()
    local chef = P.EstChef(moi)
    local barre = vgui.Create("EditablePanel", corps)
    barre:Dock(TOP)
    barre:SetTall(S(48))
    barre:DockMargin(0, 0, 0, S(UI.SP.md))
    local gere = chef and d.bureau == true
    barre.Paint = function(_, w, h)
        local en = 0
        for _, m in ipairs(d.liste) do if m.en_ligne then en = en + 1 end end
        draw.SimpleText(#d.liste .. " / " .. (d.max or 24) .. " agents  ·  " .. en .. " en ligne", UI.F("Body"), 0, h * 0.5,
            UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if chef and not gere then
            draw.SimpleText("Rangs, noms de code, sceaux : au bureau des forces spéciales", UI.F("Tiny"), w, h * 0.5,
                UI.DIM, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end
    local defil = UI.Scroll(corps)
    defil:Dock(FILL)
    if #d.liste == 0 then
        UI.Empty(defil, "Aucun agent", "Le gérant recrute avec la technique « Sceau des forces spéciales ».")
        return
    end
    for _, m in ipairs(d.liste) do ligneAgent(UI, defil, m, gere, d.moi) end
end

local function ongletConvoquer(UI, f, corps, d)
    local S = UI.S
    f.Choix = f.Choix or { tous = true, sel = {}, message = P.Messages[1], lieu = { type = "chef", index = 0 } }
    local ch = f.Choix
    local gauche = vgui.Create("EditablePanel", corps)
    gauche:Dock(LEFT)
    gauche:SetWide(S(470))
    gauche:DockMargin(0, 0, S(UI.SP.lg), 0)
    local droite = vgui.Create("EditablePanel", corps)
    droite:Dock(FILL)

    -- qui
    local tete = vgui.Create("EditablePanel", gauche)
    tete:Dock(TOP) tete:SetTall(S(40)) tete:DockMargin(0, 0, 0, S(UI.SP.sm))
    tete.Paint = function(_, w, h) draw.SimpleText("Tous les agents en ligne", UI.F("BodyB"), 0, h * 0.5, UI.TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
    local tg = UI.Toggle(tete, ch.tous, function(v) ch.tous = v end)
    tg:Dock(RIGHT) tg:DockMargin(0, S(5), 0, S(5))
    local defil = UI.Scroll(gauche)
    defil:Dock(FILL)
    local n = 0
    for _, m in ipairs(d.liste) do
        if m.en_ligne and m.id ~= d.moi then
            n = n + 1
            local r = UI.Row(defil, { h = 52, clickable = true })
            r.PaintInner = function(_, w, h)
                local pris = ch.tous or ch.sel[m.id]
                UI.RNDX.DrawCircle(S(22), h * 0.5, S(7), pris and UI.DANGER or UI.SURFACE_3)
                draw.SimpleText(m.code, UI.F("BodyB"), S(40), h * 0.5, pris and UI.TEXT or UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(rangDe(m.rang).nom, UI.F("Tiny"), w - S(16), h * 0.5, UI.DIM, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
            r.DoClick = function()
                if ch.tous then return end
                ch.sel[m.id] = not ch.sel[m.id] or nil
                surface.PlaySound(P.Sons.clic)
            end
        end
    end
    if n == 0 then UI.Empty(defil, "Personne en ligne", "Les agents absents ne reçoivent pas l'ordre.") end

    -- l'ordre
    local titre = function(parent, txt)
        local l = vgui.Create("EditablePanel", parent)
        l:Dock(TOP) l:SetTall(S(30)) l:DockMargin(0, 0, 0, S(UI.SP.xs))
        l.Paint = function(_, w, h) draw.SimpleText(txt, UI.F("Tiny"), 0, h * 0.5, UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
    end
    titre(droite, "ORDRE")
    for _, msg in ipairs(P.Messages) do
        local r = UI.Row(droite, { h = 40, clickable = true })
        r.PaintInner = function(_, w, h)
            draw.SimpleText(msg, UI.F("Small"), S(16), h * 0.5, ch.message == msg and UI.TEXT or UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if ch.message == msg then UI.AccentBar(0, 0, h, UI.DANGER) end
        end
        r.DoClick = function() ch.message = msg surface.PlaySound(P.Sons.clic) end
    end
    local libre = UI.Input(droite, "Ou écris ton ordre…", { host = f })
    libre:Dock(TOP) libre:DockMargin(0, S(UI.SP.xs), S(UI.SP.sm), S(UI.SP.md))
    libre:SetUpdateOnType(true)
    libre.OnValueChange = function(_, v) v = string.Trim(v or "") if v ~= "" then ch.message = v end end

    -- le lieu
    titre(droite, "LIEU")
    local lieux = vgui.Create("EditablePanel", droite)
    lieux:Dock(TOP) lieux:SetTall(S(44)) lieux:DockMargin(0, 0, 0, S(UI.SP.md))
    local choixLieux = { { "À MES CÔTÉS", "chef", 0 }, { "OÙ JE REGARDE", "regard", 0 } }
    for i, nom in ipairs(d.lieux or {}) do choixLieux[#choixLieux + 1] = { string.upper(nom), "nomme", i } end
    for _, l in ipairs(choixLieux) do
        local b = UI.Button(lieux, l[1], { style = "ghost", w = 190, onClick = function() ch.lieu = { type = l[2], index = l[3] } end })
        b:Dock(LEFT) b:DockMargin(0, 0, S(UI.SP.sm), 0)
        b.Think = function(self) self.Style = (ch.lieu.type == l[2] and ch.lieu.index == l[3]) and "primary" or "ghost" end
    end

    -- envoi
    local fin = CurTime() + (d.delai or 0)
    local go = UI.Button(droite, "CONVOQUER", { style = "danger", h = 56, onClick = function()
        if CurTime() < fin then return end
        local ids = {}
        for id in pairs(ch.sel) do ids[#ids + 1] = id end
        action("appel", function()
            net.WriteBool(ch.tous)
            net.WriteUInt(math.min(#ids, 63), 6)
            for i = 1, math.min(#ids, 63) do net.WriteUInt(ids[i], 32) end
            net.WriteString(ch.message)
            net.WriteString(ch.lieu.type)
            net.WriteUInt(ch.lieu.index, 6)
        end)
        surface.PlaySound(P.Sons.sceau[2])
    end })
    go:Dock(BOTTOM)
    go.Think = function(self)
        local reste = fin - CurTime()
        self:SetEnabled2(reste <= 0)
        self.Label = reste > 0 and ("CONVOQUER  ·  " .. math.ceil(reste) .. " s") or "CONVOQUER"
    end
end

construire = function(f, d)
    local UI = ARK_UI
    f.Body:Clear()
    -- Le Kage n'a que le formulaire d'appel, aucun onglet de gestion.
    if d.kage then
        local corps = vgui.Create("EditablePanel", f.Body)
        corps:Dock(FILL)
        ongletConvoquer(UI, f, corps, d)
        return
    end
    local moi = LocalPlayer()
    local onglets = { "EFFECTIF" }
    if P.PeutConvoquer(moi) and (not d.lecture or d.kage) then onglets[2] = "CONVOQUER" end
    if f.Onglet > #onglets then f.Onglet = 1 end
    local tabs = UI.Tabs(f.Body, onglets, function(i) f.Onglet = i construire(f, DONNEES) end)
    tabs.Index = f.Onglet
    -- pied : rien à rendre soi-même (18/11) : seul le gérant lève un sceau, en personne
    local pied = vgui.Create("EditablePanel", f.Body)
    pied:Dock(BOTTOM)
    pied:SetTall(UI.S(48))
    pied:DockMargin(0, UI.S(UI.SP.md), 0, 0)
    local agent = P.EstMembre(moi) and not P.EstChef(moi)
    -- traque lisible pour les daltoniens (lettres + couleurs adaptées), réglage gardé sur le PC du joueur
    if P.EstMembre(moi) and P.BasculerDaltonien then
        local b = UI.Button(pied, "", { style = "ghost", w = 260, onClick = function() P.BasculerDaltonien() end })
        b:Dock(RIGHT)
        b.Think = function(self)
            self.Label = "TRAQUE DALTONIEN : " .. ((P.TraqueDaltonien and P.TraqueDaltonien()) and "OUI" or "NON")
        end
    end
    pied.Paint = function(_, w, h)
        if agent then
            draw.SimpleText("Seul ton gérant peut lever ton sceau.", UI.F("Tiny"), 0, h * 0.5, UI.DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end
    local corps = vgui.Create("EditablePanel", f.Body)
    corps:Dock(FILL)
    if f.Onglet == 2 then ongletConvoquer(UI, f, corps, d) else ongletEffectif(UI, f, corps, d) end
end

-- ════════════════════════════════════════════════════════════════════════
-- CONFIDENTIEL : ce que trouve au bureau quiconque n'est pas agent du village
-- ════════════════════════════════════════════════════════════════════════
local CONF
local C_ROUGE, C_ROUGE_PALE, C_FOND = Color(196, 38, 42), Color(196, 38, 42, 60), Color(12, 12, 15, 235)
-- le tampon encreur (item 9) et le sceau en filigrane (item 1) ; même rendu qu'au bureau des Kages
local TAMPON = Material("slayn/arkaia/arkaia_fs/arkaia_fs_tampon_confidentiel.png", "smooth mips")
local FILIGRANE = Material("slayn/arkaia/arkaia_fs/arkaia_fs_sceau")
net.Receive("ArkFS_Confidentiel", function()
    local UI = ARK_UI
    if not UI then return end
    if IsValid(CONF) then CONF:Close() end
    local f = UI.Frame{ title = "BUREAU DES FORCES SPÉCIALES", sub = "Accès refusé", w = 620, h = 380, accent = UI.DANGER,
        onClose = function() CONF = nil end }
    CONF = f
    local S = UI.S
    local p = vgui.Create("EditablePanel", f.Body)
    p:Dock(FILL)
    local debut, frappe = RealTime(), false
    p.Paint = function(_, w, h)
        local cy = h * 0.44
        if not FILIGRANE:IsError() then
            local r = S(150)
            surface.SetMaterial(FILIGRANE)
            surface.SetDrawColor(255, 255, 255, 30)
            surface.DrawTexturedRect(w * 0.5 - r, cy - r, r * 2, r * 2)
        end
        if not TAMPON:IsError() then
            -- le tampon s'abat : un peu trop grand et transparent, puis net, et le bruit du coup
            local k = math.Clamp((RealTime() - debut) / 0.18, 0, 1)
            local e = 1 + 0.25 * (1 - k)
            local tw = math.min(w * 0.86, S(520)) * e
            surface.SetMaterial(TAMPON)
            surface.SetDrawColor(255, 255, 255, 255 * k)
            surface.DrawTexturedRectRotated(w * 0.5, cy, tw, tw * 340 / 1024, -9) -- même pente qu'au bureau des Kages
            if k >= 1 and not frappe then frappe = true surface.PlaySound(P.Sons.marque) end
        else
            local bw, bh = S(400), S(104)
            local x, y = (w - bw) * 0.5, cy - bh * 0.5
            surface.SetDrawColor(C_FOND)
            surface.DrawRect(x, y, bw, bh)
            surface.SetDrawColor(C_ROUGE)
            surface.DrawOutlinedRect(x, y, bw, bh, S(4))
            surface.SetDrawColor(C_ROUGE_PALE)
            surface.DrawOutlinedRect(x + S(9), y + S(9), bw - S(18), bh - S(18), S(2))
            draw.SimpleText("CONFIDENTIEL", "ArkUI_Display", w * 0.5, cy, C_ROUGE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        draw.SimpleText("ACCÈS CONFIDENTIEL", UI.F("H2"), w * 0.5, h - S(74), C_ROUGE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Dossier réservé aux forces spéciales.", UI.F("Small"), w * 0.5, h - S(44),
            UI.MUTED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end)

function P.FermerTablette()
    if IsValid(FENETRE) then FENETRE:Close() end
end

function P.OuvrirTablette()
    if not P.EstMembre(LocalPlayer()) and not P.EstKage(LocalPlayer()) then return end
    if IsValid(FENETRE) then FENETRE:Close() return end
    demanderTablette()
end

-- la touche du menu (T par défaut) : n'importe où, le gérant, un capitaine ou le Kage arrive sur CONVOQUER
function P.OuvrirMenu()
    local moi = LocalPlayer()
    if not P.EstMembre(moi) and not P.EstKage(moi) then return end
    if IsValid(FENETRE) then FENETRE:Close() return end
    ongletVoulu = P.PeutConvoquer(moi) and 2 or 1
    demanderTablette()
end
concommand.Add("ark_fs_convoquer", P.OuvrirMenu)
concommand.Add("ark_fs_menu", P.OuvrirTablette)

-- ════════════════════════════════════════════════════════════════════════
-- La demande de sceau (côté recrue)
-- ════════════════════════════════════════════════════════════════════════
local DEMANDE
net.Receive("ArkFS_Demande", function()
    local codeGer, nomGer, code = net.ReadString(), net.ReadString(), net.ReadString()
    local jeton, delai = net.ReadUInt(31), net.ReadFloat()
    local retrait = net.ReadBool()
    local UI = ARK_UI
    if IsValid(DEMANDE) then DEMANDE:Remove() end
    local function repondre(oui)
        net.Start("ArkFS_Demande") net.WriteBool(oui) net.WriteUInt(jeton, 31) net.SendToServer()
    end
    if not UI then repondre(false) return end
    DEMANDE = UI.Confirm{ title = retrait and "LEVER LE SCEAU" or "LE SCEAU DES FORCES SPÉCIALES",
        text = retrait and (nomGer .. " (" .. codeGer .. ") veut lever le sceau de ta main. « " .. code
                .. " » quittera les forces spéciales.")
            or (nomGer .. " (" .. codeGer .. ") veut apposer le sceau sur ta main. Ton nom de code serait « " .. code .. " »."),
        cancel = "REFUSER", confirm = "TENDRE LA MAIN", accent = UI.DANGER,
        onConfirm = function() repondre(true) end, onCancel = function() repondre(false) end }
    local d = DEMANDE
    timer.Simple(delai, function() if IsValid(d) and not d.Closed then d.Closed = true d:Remove() end end)
end)

-- ════════════════════════════════════════════════════════════════════════
-- Après la convocation : carte et repère
-- ════════════════════════════════════════════════════════════════════════
local CARTE
function P.ApresConvocation(c)
    CARTE = c
    CARTE.tFin = CurTime()
    CARTE.finRepere = CurTime() + P.Reglages.dureeRepere
    CARTE.finShunshin = CurTime() + math.max(0, (c.fenetre or 0) - P.TempsCinematique.fin)
end
function P.CarteConvocation() return CARTE end

local function rejoindre()
    -- appuyer pendant la cinématique de convocation : elle s'arrête et on part tout de suite (Slayn, 18/11 : « pour
    -- rejoindre le chef immédiatement, ça ne fonctionne pas » — la carte n'existait qu'après les 8 s de cinématique)
    if not CARTE and P.CinematiqueEnCours and P.CinematiqueEnCours() and P.FinCinematique then P.FinCinematique() end
    if not CARTE or CurTime() > (CARTE.finShunshin or 0) then return end
    action("rejoindre")
    CARTE.finShunshin, CARTE.finRepere = 0, 0
end
concommand.Add("ark_fs_rejoindre", rejoindre)

local function touche(id, defaut)
    local k = Ark_GetKeyForAction and Ark_GetKeyForAction(id) or defaut
    return string.upper(k ~= "" and k or "?")
end

local ROUGE, FOND = Color(214, 48, 52), Color(14, 15, 19)
hook.Add("HUDPaint", "ArkFS_Carte", function()
    if not CARTE then return end
    local maintenant = CurTime()
    local dist = LocalPlayer():GetPos():Distance(CARTE.pos)
    -- arrivé au rendez-vous (à pied ou par shunshin) : plus de repère ni d'invitation au shunshin
    if dist < P.Reglages.arriveRepere then
        CARTE.finRepere = math.min(CARTE.finRepere, maintenant)
        CARTE.finShunshin = math.min(CARTE.finShunshin or 0, maintenant)
    end
    local shunshin = maintenant < (CARTE.finShunshin or 0)
    local repere = maintenant < CARTE.finRepere
    if not shunshin and not repere then CARTE = nil return end
    if _G.ARK_ECRAN_VIDE then return end   -- écran vide (F6)
    local W, H = ScrW(), ScrH()
    local s = H / 1080
    local cw, ch = 440 * s, shunshin and 136 * s or 106 * s
    local x, y = W - cw - 36 * s, 120 * s
    local a = math.Clamp((maintenant - CARTE.tFin) / 0.3, 0, 1)
    draw.RoundedBox(14 * s, x, y, cw, ch, rgba(FOND.r, FOND.g, FOND.b, 225 * a))
    surface.SetDrawColor(ROUGE.r, ROUGE.g, ROUGE.b, 255 * a)
    surface.DrawRect(x, y + 14 * s, 3 * s, ch - 28 * s)
    surface.SetMaterial(SCEAU)
    surface.SetDrawColor(255, 255, 255, 255 * a)
    surface.DrawTexturedRect(x + 18 * s, y + 16 * s, 34 * s, 34 * s)
    draw.SimpleText("CONVOCATION · " .. string.upper(CARTE.chef), "ArkUI_Tiny", x + 62 * s, y + 18 * s, rgba(236, 120, 112, 255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText(CARTE.lieu, "ArkUI_BodyB", x + 62 * s, y + 38 * s, rgba(244, 240, 232, 255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText(math.Round(dist / 52.5) .. " m", "ArkUI_Tiny", x + cw - 18 * s, y + 20 * s, rgba(150, 154, 166, 255 * a), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    draw.SimpleText(CARTE.message, "ArkUI_Tiny", x + 62 * s, y + 70 * s, rgba(200, 202, 208, 230 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    if shunshin then
        local k = touche("fs_rejoindre", "f")
        draw.RoundedBox(6 * s, x + 62 * s, y + 98 * s, 26 * s, 24 * s, rgba(255, 255, 255, 230 * a))
        draw.SimpleText(k, "ArkUI_Tiny", x + 75 * s, y + 110 * s, rgba(12, 12, 15, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Rejoindre par shunshin · " .. math.ceil(CARTE.finShunshin - maintenant) .. " s", "ArkUI_Tiny",
            x + 98 * s, y + 110 * s, rgba(244, 240, 232, 255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    if repere then
        local sp = (CARTE.pos + Vector(0, 0, 40)):ToScreen()
        if sp.visible then
            local r = 18 * s
            local px, py = math.Clamp(sp.x, 40 * s, W - 40 * s), math.Clamp(sp.y, 40 * s, H - 40 * s)
            surface.SetMaterial(SCEAU)
            surface.SetDrawColor(255, 255, 255, 220)
            surface.DrawTexturedRect(px - r, py - r, r * 2, r * 2)
            draw.SimpleText(math.Round(dist / 52.5) .. " m", "ArkUI_Tiny", px, py + r + 10 * s, rgba(244, 238, 228, 220), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
end)

-- ════════════════════════════════════════════════════════════════════════
-- Touches (menu des touches du serveur ; visibles des seuls agents)
-- ════════════════════════════════════════════════════════════════════════
local function declarerTouches()
    if not (ARK_KEYBINDINGS and istable(ARK_KEYBINDINGS.Binds)) then return false end
    for _, b in ipairs(ARK_KEYBINDINGS.Binds) do if b.id == "fs_rejoindre" then return true end end
    local membre = function() return P.EstMembre(LocalPlayer()) end
    -- F (Slayn, 18/11) : sans convocation en cours, la touche ne fait rien ici ; T : menu du chef et du Kage
    table.insert(ARK_KEYBINDINGS.Binds, { id = "fs_rejoindre", name = "Forces spéciales : rejoindre son chef", default = "f",
        func = rejoindre, visible = membre })
    table.insert(ARK_KEYBINDINGS.Binds, { id = "fs_tablette", name = "Forces spéciales : menu (convocation)", default = "t",
        func = P.OuvrirMenu, visible = function() return membre() or P.EstKage(LocalPlayer()) end })
    hook.Run("ARK_KeybindsChanged")
    return true
end
-- sans valeur de retour : un ecouteur qui renvoie true/false coupe tous les suivants (21/11/2026)
if not declarerTouches() then hook.Add("InitPostEntity", "ArkFS_Touches", function() declarerTouches() end) end

