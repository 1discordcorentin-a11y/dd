-- oink.industries
-- lua source: addons/ark_reroll/lua/autorun/client/cl_reroll_kg.lua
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

ARK_REROLL = ARK_REROLL or {}
ARK_REROLL.Config = ARK_REROLL.Config or {}
ARK_REROLL.Config.Rates = ARK_REROLL.Config.Rates or {}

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
-- Bloc identique dans cl_reroll_pupils.lua.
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
hook.Add("OnScreenSizeChanged", "ArkReroll_KG_Fonts", BuildRerollFonts)

local F_TITRE = "ArkReroll_H1"      -- Chinese Rocks : titres de fenêtre
local F_BTN   = "ArkReroll_H2"      -- Chinese Rocks : boutons
local F_TXT   = "ArkReroll_Body"    -- Poppins : texte courant
local F_SMALL = "ArkReroll_Small"   -- Poppins : légendes
local F_TINY  = "ArkReroll_Tiny"    -- Poppins : lignes serrées, surtitres

local COL_TEXTE  = Color(232, 238, 246)
local COL_MUET   = Color(146, 160, 181)
local COL_DIM    = Color(97, 110, 131)
local COL_OR     = Color(232, 168, 72)
local COL_ENCRE  = Color(20, 17, 11)   -- texte posé SUR de l'or
local COL_FOND   = Color(19, 24, 33)
local COL_CARTE  = Color(26, 33, 45)
local COL_CARTE2 = Color(34, 43, 58)
local COL_BORD   = Color(44, 55, 74)
local COL_BORD2  = Color(60, 75, 99)
local COL_SUCCES = Color(76, 189, 118)
local COL_DANGER = Color(226, 84, 84)
local COL_INFO   = Color(86, 152, 230)
local COL_VIOLET = Color(150, 120, 235)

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

-- Console historique des rolls (roll %)
ARK_REROLL.RollLog      = ARK_REROLL.RollLog or {}
ARK_REROLL._PendingRoll = ARK_REROLL._PendingRoll or {}

local REROLL_RARITY_COLORS = {
    ["Commun"]     = COL_MUET,
    ["Rare"]       = COL_INFO,
    ["Épique"]     = COL_VIOLET,
    ["Légendaire"] = COL_OR,
}
local scRare = Color(0, 0, 0)
local function RerollRarityCol(r, a)
    local c = REROLL_RARITY_COLORS[r] or COL_TEXTE
    scRare.r, scRare.g, scRare.b, scRare.a = c.r, c.g, c.b, a or 255
    return scRare
end

-- Nombres a la francaise, composes hors des Paint.
local function Virgule(x, dec)
    return (string.gsub(string.format("%." .. dec .. "f", x), "%.", ","))
end
-- Bonus (fraction) en pourcentage signe, sans zeros inutiles : 0,045 -> « +4,5 ».
-- Arrondi au centieme en entiers, demi vers le haut : les flottants 32 bits du
-- message (0,1875 x 0,7 = 0,13124999...) s'ecrivent comme la boutique (+13,13).
local function BonusTxt(b)
    local c = math.floor(math.max(0, tonumber(b) or 0) * 10000 + 0.5 + 1e-4)
    local t = string.format("%d,%02d", math.floor(c / 100), c % 100)
    t = string.gsub(t, "0+$", "")
    t = string.gsub(t, ",$", "")
    return "+" .. t
end
-- Tirage et seuil du journal : le moins de decimales possible SANS fausser la
-- comparaison lue a l'ecran (1,7449 perdu contre 1,7416 ne s'ecrit pas « 1,74 »).
local function JournalTextes(e)
    for _, dec in ipairs({ 2, 3, 4, 6 }) do
        local ds = math.max(3, dec)
        local rt, st = string.format("%." .. dec .. "f", e.roll), string.format("%." .. ds .. "f", e.threshold)
        local rv, sv = tonumber(rt), tonumber(st)
        if dec == 6 or (e.won and rv <= sv) or (not e.won and rv > sv) then
            e.jRoll, e.jSeuil = (string.gsub(rt, "%.", ",")), (string.gsub(st, "%.", ","))
            break
        end
    end
    e.jCmp = e.won and "<" or ">"
    e.jKG = e.won and e.kg or "—"
    if e.suivi then e.jBonus, e.jN = BonusTxt(e.b), tostring(e.n) end
end

-- Le journal du menu : tout vient du serveur (tirage, seuil reel, gain), et pendant
-- le bonus des rerolls le compteur de rates avant ce tirage, le bonus applique et
-- « gagne grace au bonus ». Rien n'est renvoye au serveur.
net.Receive("ArkReroll_RollLog", function()
    local entry = {
        roll      = net.ReadFloat(),
        threshold = net.ReadFloat(),
        won       = net.ReadBool(),
        kg        = net.ReadString(),
        rarity    = net.ReadString(),
    }
    if net.ReadBool() then
        entry.suivi = true
        entry.n     = net.ReadUInt(17)
        entry.b     = net.ReadFloat()
        entry.grace = net.ReadBool()
    end
    -- lignes composées une fois ici : la console est dessinée dans un Paint
    -- plein écran, elle n'y formate plus rien
    entry.rollTxt = string.format("%.2f%%", entry.roll)
    entry.cmpTxt  = (entry.won and "≤ " or "> ") .. string.format("%.2f%%", entry.threshold)
    entry.resTxt  = entry.won and entry.kg or "PERDU"
    JournalTextes(entry)
    -- bufferisé pendant le spin, flush à la fin du roll (pas de spoiler)
    table.insert(ARK_REROLL._PendingRoll, 1, entry)
end)

-- Bonus des rerolls (serveur -> client) : tout est calculé par le serveur et composé
-- ici une fois, jamais dans un Paint. Reçu pendant un tirage, il attend la fin de la
-- bande (pas de spoiler) : le panneau le prend quand la bande est arrêtée.
-- false = rien à afficher (coupé, terminé, compteur pas encore lu).
local RARETES_SUIVI = { "Commun", "Rare", "Épique", "Légendaire" }
net.Receive("ArkReroll_Suivi", function()
    local e = false
    if net.ReadBool() then
        local n, auPlafond = net.ReadUInt(17), net.ReadUInt(17)
        local b, bMax = net.ReadFloat(), net.ReadFloat()
        local chance, base, chanceMax = net.ReadFloat(), net.ReadFloat(), net.ReadFloat()
        local parts = {}
        for i, rar in ipairs(RARETES_SUIVI) do parts[i] = rar .. " " .. BonusTxt(b * net.ReadFloat()) .. " %" end
        local fin = net.ReadUInt(32)
        e = {
            n           = n,
            fin         = fin,
            prog        = auPlafond > 0 and math.Clamp(n / auPlafond, 0, 1) or 0,
            txtVu       = tostring(auPlafond > 0 and math.min(n, auPlafond) or n),
            txtMax      = auPlafond > 0 and ("/ " .. auPlafond .. " ratés") or "ratés",
            txtFin      = "jusqu'au " .. os.date("!%d/%m", fin + 3600),
            txtChance   = Virgule(chance, 3) .. " %",
            txtBase     = "de base " .. Virgule(base, 3) .. " %",
            -- fenetre « Taux de drop » (ark_boutique) : les regles y sont, pas sur
            -- l'ecran. Le bonus est un % DE la chance de base, pas des points en plus
            -- (« +15,45 % » seul se lirait 1,74 % + 15,45) : la ligne le dit.
            txtTauxTitre = "Kekkei Genkai · probabilités de base, sans ton bonus",
            txtTaux1     = "Avec ton bonus : chance de KG " .. Virgule(chance, 3) .. " % (au plus "
                .. Virgule(chanceMax, 3) .. " %)",
            txtTaux2     = "En % de la chance de base : " .. table.concat(parts, " · "),
            txtTaux3     = "Chaque raté monte le bonus · KG Commun : compteur divisé par 2"
                .. " · KG Rare ou mieux : remis à 0",
        }
    end
    ARK_REROLL._SuiviRecu = e
    -- Coupé : tout disparaît tout de suite, partout (panneau, journal, Taux de drop).
    if not e then ARK_REROLL.SuiviEtat = nil end
end)

-- Petite police du panneau et du journal (17 px a 1080p), refaite si l'echelle change.
local petitK = nil
local function PolicePetite(k)
    if petitK == k then return end
    petitK = k
    surface.CreateFont("ArkRerollPetit", { font = "JANSINA", size = math.max(12, math.Round(17 * k)),
        weight = 400, extended = true, antialias = true })
end
-- Titre du panneau (Slayn choisit) : « PITY » ou « BONUS DE PERSÉVÉRANCE ».
local SUIVI_TITRE = "PITY"
local scFlash = Color(255, 255, 255)

local MATS = {
    BG = Material("ark_rerollv2/ark_background.jpg", "smooth noclamp"),
    Btn = Material("ark_reroll/Ark_Bouton.png", "smooth noclamp"),
    Arrow = Material("ark_reroll/ark_arrow.png", "smooth noclamp"),
    GemBg = Material("ark_boutiquev2/ark_reroll/ark_back_gemme.png", "smooth noclamp"),
    Info = Material("ark_rerollv2/ark_info.png", "smooth noclamp"),
    GemPlus = Material("ark_boutiquev2/ark_reroll/ark_plus_gemme.png", "smooth noclamp"),
    Icons = {
        ["Meiton"]    = Material("ark_rerollv2/ark_meiton_icone.png", "smooth noclamp"),
        ["Deiton"]    = Material("ark_rerollv2/ark_deiton_icone.png", "smooth noclamp"),
        ["Yoton"]     = Material("ark_rerollv2/ark_yoton_icone.png", "smooth noclamp"),
        -- Cle en ASCII PUR, et elle doit le rester : elle portait un u long,
        -- qu'un reenregistrement dans le mauvais encodage a transforme en
        -- octets illisibles. Le serveur, lui, envoie "Hyoton" : la table ne
        -- trouvait donc plus rien et retombait sur l'icone "None".
        ["Hyoton"]    = Material("ark_rerollv2/ark_hyoton_icone.png", "smooth noclamp"),
        ["Inkuton"]   = Material("ark_rerollv2/ark_inkuton_icone.png", "smooth noclamp"),
        ["Bakuton"]   = Material("ark_rerollv2/ark_bakuton_icone.png", "smooth noclamp"),
        ["Mokuton"]   = Material("ark_rerollv2/ark_mokuton_icone.png", "smooth noclamp"),
        ["Sakin"]     = Material("ark_rerollv2/ark_sakin_icone.png", "smooth noclamp"),
        ["Jikuton"]   = Material("ark_rerollv2/ark_jikuton_icone.png", "smooth noclamp"),
        ["Shakuton"]  = Material("ark_rerollv2/ark_shakuton_icone.png", "smooth noclamp"),
        ["Ranton"]    = Material("ark_rerollv2/ark_ranton_icone.png", "smooth noclamp"),
        ["Shoton"]    = Material("ark_rerollv2/ark_shoton_icone.png", "smooth noclamp"),
        ["Komyoton"]  = Material("ark_rerollv2/ark_komyoton_icone.png", "smooth noclamp"),
        ["Kuton"]     = Material("ark_rerollv2/ark_kuton_icone.png", "smooth noclamp"),
        ["Sokuton"]   = Material("ark_rerollv2/ark_sokuton_icone.png", "smooth noclamp"),
        ["Taiton"]    = Material("ark_rerollv2/ark_taiton_icone.png", "smooth noclamp"),
        ["None"]      = Material("ark_rerollv2/ark_none_icone.png", "smooth noclamp"),
    }
}

local function GetIcon(name)
    if ArkBoutique and ArkBoutique.Design and ArkBoutique.Design.Ready() then
        local key = name == "Kuton" and "koton" or string.lower(name or "none")
        local mat = ArkBoutique.Design.Material(key == "none" and "case_none" or "kg_" .. key)
        if not mat:IsError() then return mat end
    end
    return MATS.Icons[name] or MATS.Icons["None"]
end

-- LA CIBLE DU TIRAGE : un seul endroit pose les trois champs que lisent
-- l'ecran, la confirmation et la capture. Sans perso (0), le serveur prend le
-- personnage incarne ; dans tous les cas il revalide la cible au tirage.
local function ChoisirCible(c)
    ARK_REROLL.TargetCharId   = c and c.id or 0
    ARK_REROLL.TargetCharName = c and c.name or nil
    ARK_REROLL.TargetCharKG   = (c and c.kg and c.kg ~= "") and c.kg or nil
end

-- Personnages jouables et emplacements KG du compte, tels que le serveur les
-- envoie avec ArkReroll_TransferInfo : vivants, hors animation, hors
-- verrouilles, chacun avec son KG, et l'inventaire complet. C'est la liste de
-- l'ecran habille, meme avec un seul personnage. nil = pas encore recue.
ARK_REROLL.PersosVersion = ARK_REROLL.PersosVersion or 0
local MAX_KG = 3 -- emplacements KG par compte (MAX_KG_SLOTS, cote serveur)

-- Le serveur n'accepte qu'une demande par seconde : une demande trop proche
-- part plus tard au lieu d'etre perdue.
local prochaineDemande = 0
local function DemanderInventaire()
    local now = RealTime()
    if now < prochaineDemande then
        timer.Create("ArkReroll_Inventaire", prochaineDemande - now + 0.05, 1, DemanderInventaire)
        return
    end
    prochaineDemande = now + 1.2
    net.Start("ArkReroll_TransferRequest")
    net.SendToServer()
end

-- Garde la cible si elle est toujours jouable, sinon le personnage incarne,
-- sinon le premier de la liste.
local function ReprendreCible()
    local persos = ARK_REROLL.Persos
    if not persos then return end
    local courant = LocalPlayer():GetNWInt("CharacterId", 0)
    local garde, joue
    for _, c in ipairs(persos) do
        if c.id == ARK_REROLL.TargetCharId then garde = c end
        if c.id == courant then joue = c end
    end
    ChoisirCible(garde or joue or persos[1])
end

-- « 3,08 » : chance d'obtenir un KG a chaque tirage, d'apres les taux recus.
local function ChanceTxt()
    local total = 0
    for _, d in pairs(ARK_REROLL.Config.Rates or {}) do total = total + (tonumber(d.rate) or 0) end
    return (string.gsub(string.format("%.2f", total), "%.", ","))
end

-- ── GROS « X2 » DU MENU (hausse temporaire des taux, Slayn 25/12/2026) ──────────
-- Dessin seulement : ni taux, ni tirage, ni gemmes. Le serveur envoie ses vrais
-- taux (ArkReroll_SyncRates) : le X2 ne se montre que s'ils sont vraiment doublés
-- et avant X2_FIN. Hausse finie ou coupée au serveur : le menu redevient celui
-- d'avant, même ouvert (relu une fois par seconde).
local X2_FIN  = 1799017200   -- lundi 04/01/2027 00:00, Paris : HAUSSE_FIN de sv_reroll_kg.lua
local X2_BASE = 1.7416       -- total normal des taux (%), pour reconnaître le doublement
local X2_TITRE, X2_LIGNE = "X2", "TAUX DE DROP DOUBLÉS JUSQU'AU 3 JANVIER"
local X2_NOIR = Color(10, 6, 6)
local x2PoliceK = nil
local function X2Polices(k)
    if x2PoliceK == k then return end
    x2PoliceK = k
    surface.CreateFont("ArkRrX2Gros", { font = "JANSINA", size = math.max(40, math.Round(250 * k)), weight = 400, extended = true, antialias = true })
    surface.CreateFont("ArkRrX2Ligne", { font = "JANSINA", size = math.max(12, math.Round(29 * k)), weight = 400, extended = true, antialias = true })
end
local x2VuA, x2Vu = 0, false
local function X2Actif()
    local t = RealTime()
    if t < x2VuA then return x2Vu end
    x2VuA = t + 1
    local s = 0
    for _, d in pairs(ARK_REROLL.Config.Rates or {}) do s = s + (tonumber(d.rate) or 0) end
    x2Vu = os.time() < X2_FIN and s > X2_BASE * 1.95 and s < X2_BASE * 2.05
    return x2Vu
end
-- Bords du cadre pinceau jaune (slot_code), sans son centre, posés sur le cadre rouge de la bande.
local function X2Cadre(D, x, y, w, h, s, a)
    local mat = D.Material("slot_code")
    if not mat or mat:IsError() then return end
    local l, t, b = 16 * s, 10 * s, 8 * s
    local u1, u2, v1, v2, v3 = 16 / 414, 398 / 414, 10 / 74, 50 / 74, 58 / 74
    surface.SetMaterial(mat)
    surface.SetDrawColor(255, 255, 255, a)
    local T = surface.DrawTexturedRectUV
    T(x, y, l, t, 0, 0, u1, v1) T(x + l, y, w - 2 * l, t, u1, 0, u2, v1) T(x + w - l, y, l, t, u2, 0, 1, v1)
    T(x, y + t, l, h - t - b, 0, v1, u1, v2) T(x + w - l, y + t, l, h - t - b, u2, v1, 1, v2)
    T(x, y + h - b, l, b, 0, v2, u1, v3) T(x + l, y + h - b, w - 2 * l, b, u1, v2, u2, v3) T(x + w - l, y + h - b, l, b, u2, v2, 1, v3)
end
local X2_OMBRE = { { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 }, { -0.7, -0.7 }, { 0.7, -0.7 }, { -0.7, 0.7 }, { 0.7, 0.7 } }
local function X2Gros(OR, cx, cy, k)
    local e = 7 * k
    for i = 1, 8 do draw.SimpleText(X2_TITRE, "ArkRrX2Gros", cx + X2_OMBRE[i][1] * e, cy + X2_OMBRE[i][2] * e, X2_NOIR, 1, 1) end
    draw.SimpleText(X2_TITRE, "ArkRrX2Gros", cx + 8 * k, cy + 11 * k, X2_NOIR, 1, 1)
    draw.SimpleText(X2_TITRE, "ArkRrX2Gros", cx, cy, OR, 1, 1)
end

function ARK_REROLL.OpenUI(parent)

    if GetGlobalBool("ArkaiaDB_Maintenance", false) then
        if ARK_ShowLocalNotification then
            ARK_ShowLocalNotification("REROLL", "Service temporairement indisponible.", "error")
        else
            LocalPlayer():ChatPrint("[REROLL] Service temporairement indisponible (maintenance).")
        end
        return
    end

    if IsValid(ARK_REROLL.Panel) then ARK_REROLL.Panel:Remove() end
    timer.Remove("ArkReroll_Auto")

    local pnl = vgui.Create("DPanel", parent)
    ARK_REROLL.Panel = pnl
    pnl:SetSize(ScrW(), ScrH())
    pnl:SetAlpha(0)
    pnl:AlphaTo(255, 0.4)
    pnl:MakePopup()
    pnl.OnRemove = function()
        timer.Remove("ArkReroll_Auto")
    end
    -- Ecran habille : la cible et les gemmes se choisissent SUR l'ecran, avant
    -- LANCER. Sans les images de la boutique, l'ancien ecran et ses fenetres.
    local habille = ArkBoutique.Design and ArkBoutique.Design.Ready() or false
    pnl.arkCibleEcran = habille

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
    local x2Gagne = false   -- dernier tirage gagné : le gros X2 frappe fort et le cadre reste or 3 s
    local rollOffset = startOffsetIcons * stepSize
    local targetOffset = rollOffset
    local rollSpeed = 0
    local resultKG = nil
    local frozenKG = nil

    local rollNonce = ARK_REROLL.RollSequence or 0
    local activeNonce = 0

    local autoReroll = false
    local autoRerollCount = 0

    local reel = {}

    local function RandomKG()
        local rates = ARK_REROLL.Config.Rates or {}

        if math.random() < 0.6 then return "None" end

        if table.IsEmpty(rates) then
            local fallbacks = {"Meiton", "Deiton", "Yoton", "Hyoton", "Inkuton", "Bakuton", "Mokuton", "Sakin"}
            return fallbacks[math.random(#fallbacks)]
        end

        local totalRate = 0
        for _, data in pairs(rates) do totalRate = totalRate + (data.rate or 0) end

        local roll = math.random() * totalRate
        local cumul = 0
        for name, data in pairs(rates) do
            cumul = cumul + (data.rate or 0)
            if roll <= cumul then return name end
        end

        return "None"
    end

    local function PopulateReel()
        reel = {}

        -- Sous le curseur au repos : le KG de la CIBLE, pas celui du
        -- personnage incarne (ce n'est pas forcement le meme).
        local currentKG = ARK_REROLL.TargetCharKG or "None"
        pnl.arkKGReel = currentKG

        for i = 1, 150 do
            if i == (startOffsetIcons + 1) then
                table.insert(reel, currentKG)
            else
                table.insert(reel, RandomKG())
            end
        end
    end

    ARK_REROLL.TargetCharId = nil
    ARK_REROLL.TargetCharName = nil
    ARK_REROLL.TargetCharKG = LocalPlayer().Ark_Kekkeigenkai or nil
    if habille then
        -- Avant la liste du serveur : le personnage incarne, que le serveur
        -- vise quand la cible vaut 0. Puis la liste connue, puis la fraiche.
        ARK_REROLL.TargetCharName = LocalPlayer():GetNWString("Ark_CharacterNameReal", "")
        if ARK_REROLL.TargetCharName == "" then ARK_REROLL.TargetCharName = LocalPlayer():GetNWString("CharacterName", "") end
        if ARK_REROLL.TargetCharName == "" then ARK_REROLL.TargetCharName = nil end
        ReprendreCible()
        DemanderInventaire()
    else
        net.Start("ArkReroll_RequestCharList")
        net.SendToServer()
    end
    PopulateReel()

    local function RecycleOne()
        table.remove(reel, 1)
        table.insert(reel, RandomKG())
    end

    local stopAnim = nil
    local function EaseOutQuint(t)
        t = math.Clamp(t, 0, 1)
        return 1 - (1 - t) ^ 5
    end

    local SCISSOR = {
        x = RX(400),
        y = RY(550),
        w = RX(1121),
        h = RY(150)
    }

    pnl.Paint = function(self, w, h)
        if ArkBoutique.Design and ArkBoutique.Design.Ready() then
            -- Le KG de la cible est dans sa case, sous la bande : plus de nom
            -- orphelin en bas d'ecran. Sous la roue, la phrase de l'ecran.
            return ArkBoutique.Design.RerollPaint(self, "kekkei", reel, rollOffset, stepSize, iconSize, GetIcon,
                ARK_REROLL.Config.Price, nil, self.arkLigne, self.arkLigneCol)
        end


        surface.SetMaterial(MATS.BG)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRect(0, 0, w, h)

        local reelY = RY(590)
        local reelX_Center = RX(960)

        render.SetScissorRect(SCISSOR.x, SCISSOR.y, SCISSOR.x + SCISSOR.w, SCISSOR.y + SCISSOR.h, true)

            local currentX = reelX_Center - rollOffset
            for i, kg in ipairs(reel) do
                local x = currentX + (i-1) * stepSize - (iconSize/2)

                if x > -RX(500) and x < w + RX(500) then
                    surface.SetMaterial(GetIcon(kg))
                    surface.SetDrawColor(255, 255, 255, 255)
                    surface.DrawTexturedRect(x, reelY, iconSize, iconSize)
                end
            end

        render.SetScissorRect(0, 0, 0, 0, false)

        local displayKG = ARK_REROLL.TargetCharKG or "Aucun"
        if displayKG ~= self._kgLineSrc then
            self._kgLineSrc = displayKG
            self._kgLineTxt = "Votre Kekkei Genkai actuel : " .. displayKG
        end

        surface.SetMaterial(MATS.Info)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRect(RX(1187), RY(823), RX(26), RY(28))
        draw.SimpleText(self._kgLineTxt, F_TXT, RX(1187 + 26 + 8), RY(823 + 4), COL_TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        -- ── Console historique des rolls (roll %) ──
        local rlog   = ARK_REROLL.RollLog or {}
        local boxX, boxY = RX(397), RY(823)
        local boxW, boxH = RX(358), RY(105)

        draw.SimpleText("DERNIERS ROLLS", F_SMALL, boxX + RX(4), boxY - RY(4), COL_OR, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        RNDX.Draw(S(11), boxX, boxY, boxW, boxH, Alpha(sc1, COL_CARTE, 235))
        RNDX.DrawOutlined(S(11), boxX, boxY, boxW, boxH, COL_BORD, 1)

        local maxLines = math.min(#rlog, 3)
        if maxLines == 0 then
            draw.SimpleText("Aucun roll pour l'instant.", F_TINY, boxX + boxW / 2, boxY + boxH / 2, COL_DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            local lineH = RY(30)
            for i = 1, maxLines do
                local e   = rlog[i]
                local ly  = boxY + RY(10) + (i - 1) * lineH
                local a   = (i == 1) and 255 or (i == 2 and 200 or 150)

                -- entrée d'avant rechargement : on compose une fois, pas par frame
                if not e.rollTxt then
                    e.rollTxt = string.format("%.2f%%", e.roll or 0)
                    e.cmpTxt  = (e.won and "≤ " or "> ") .. string.format("%.2f%%", e.threshold or 0)
                    e.resTxt  = e.won and e.kg or "PERDU"
                end

                -- roll % (gros, gauche) — vert si gagné, rouge si perdu
                local rollCol = Alpha(sc1, e.won and COL_SUCCES or COL_DANGER, a)
                draw.SimpleText(e.rollTxt, F_TXT, boxX + RX(12), ly, rollCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

                -- comparateur + seuil
                draw.SimpleText(e.cmpTxt, F_TINY, boxX + RX(100), ly + RY(3), Alpha(sc2, COL_MUET, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

                -- résultat (droite, couleur rareté)
                local resCol
                if e.won then
                    resCol = RerollRarityCol(e.rarity, a)
                else
                    resCol = Alpha(sc3, COL_DIM, a)
                end
                draw.SimpleText(e.resTxt, F_TINY, boxX + boxW - RX(12), ly + RY(3), resCol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
            end
        end
    end

    --- Annule un lancement en cours et REMET LA BANDE A SA PLACE.
    ---
    --- C'est le point important. Jusqu'ici on posait seulement
    --- `isRolling = false` : la bande s'arretait net, et l'icone qui se
    --- trouvait sous le curseur a cet instant y restait affichee. Le joueur la
    --- lisait comme son gain. L'un d'eux a ainsi cru decrocher quelque chose
    --- qui n'a jamais existe — son compte n'en portait aucune trace, et pour
    --- cause : le serveur n'avait rien attribue du tout.
    ---
    --- On recale donc la bande sur sa position de depart : plus rien ne se
    --- trouve sous le curseur, et une annulation se lit comme une annulation.
    -- Declare ici : AnnulerRoulement le lit, et une locale declaree plus bas
    -- n'y etait qu'une globale vide.
    local launchBtn
    local choixDevise   -- selecteur de gemmes de l'ecran habille (sinon nil)
    local function AnnulerRoulement()
        isRolling   = false
        stopAnim    = nil
        frozenKG    = nil
        resultKG    = nil
        activeNonce = 0

        PopulateReel()
        rollOffset = startOffsetIcons * stepSize

        if IsValid(launchBtn) then
            launchBtn.rollSpeed = 0
            launchBtn.ShouldInstantStop = false
        end
    end

    -- LA PHRASE SOUS LA ROUE : pour qui, avec quelles gemmes, et ce qui sera
    -- perdu. Recomposee seulement quand une de ses sources change.
    local src = {}
    local function MajLigne()
        local prix = ARK_REROLL.Config.Price or 500
        local devise = choixDevise and choixDevise.Devise() or nil
        local peut = ARK_GEMS.PeutPayer(LocalPlayer(), prix, devise)
        local nom, kg = ARK_REROLL.TargetCharName, ARK_REROLL.TargetCharKG
        local n = ARK_REROLL.Persos and #ARK_REROLL.Persos or -1
        local inv = ARK_REROLL.Inventaire and #ARK_REROLL.Inventaire or -1
        -- Rerolls gratuits VIP du jour : tant qu'il en reste, aucune devise.
        local g, gmax = 0, 0
        if ARK_VIP_RerollsGratuits then g, gmax = ARK_VIP_RerollsGratuits() end
        local choix = ARK_REROLL.ChoixAttente
        if src.devise == devise and src.peut == peut and src.nom == nom and src.kg == kg
            and src.n == n and src.inv == inv and src.prix == prix and src.g == g and src.gmax == gmax
            and src.choix == choix then return end
        src.devise, src.peut, src.nom, src.kg, src.n, src.inv, src.prix = devise, peut, nom, kg, n, inv, prix
        src.g, src.gmax, src.choix = g, gmax, choix
        local C = ArkBoutique.Design.C
        local qui = nom or "ce personnage"
        local gratuit = "Tirage gratuit VIP (" .. g .. "/" .. gmax .. " aujourd'hui)"
        -- RIEN N'EST DETRUIT AVANT LE TIRAGE (26/12/2026) : un gain sur un KG
        -- deja pose laisse choisir lequel garder ; les gemmes, elles, sont
        -- depensees dans les deux cas, et la phrase le dit avant LANCER.
        if choix then
            pnl.arkLigne, pnl.arkLigneCol = "Votre choix attend : " .. choix.ancien .. " ou " .. choix.nouveau .. ".", C.JAUNE
        elseif n == 0 then
            pnl.arkLigne, pnl.arkLigneCol = "Aucun personnage vivant et jouable à relancer.", C.ROUGE
        elseif g > 0 and kg then
            pnl.arkLigne, pnl.arkLigneCol = gratuit .. " · si gain : garder " .. kg .. " ou le nouveau", C.JAUNE
        elseif g > 0 and inv >= MAX_KG then
            pnl.arkLigne, pnl.arkLigneCol = gratuit .. " · inventaire KG plein : vous désignerez lequel remplacer", C.JAUNE
        elseif g > 0 then
            pnl.arkLigne, pnl.arkLigneCol = gratuit .. " · " .. ChanceTxt() .. " % de chance d'obtenir un KG", C.JAUNE
        elseif not peut then
            pnl.arkLigne, pnl.arkLigneCol = ARK_GEMS.Manque(prix, devise), C.ROUGE
        elseif not devise then
            -- Au moins une devise suffit, mais le joueur n'a rien choisi.
            pnl.arkLigne, pnl.arkLigneCol = "Choisissez vos gemmes : bleues ou jaunes.", C.JAUNE
        elseif kg then
            pnl.arkLigne, pnl.arkLigneCol = "Si gain : garder " .. kg .. " ou le nouveau · gemmes dépensées dans les deux cas", C.JAUNE
        elseif inv >= MAX_KG then
            pnl.arkLigne, pnl.arkLigneCol = "Inventaire KG plein (" .. inv .. "/" .. MAX_KG .. ") : vous désignerez lequel un gain remplacerait.", C.JAUNE
        else
            pnl.arkLigne, pnl.arkLigneCol = "Tirage pour " .. qui .. " · " .. ChanceTxt() .. " % de chance d'obtenir un KG", C.BLANC
        end
    end
    -- LANCER ne part que si les gemmes choisies suffisent et qu'il existe un
    -- personnage a relancer. Le serveur revoit tout de toute facon.
    local function PeutLancer()
        if ARK_REROLL.Persos and #ARK_REROLL.Persos == 0 then return false end
        -- Un reroll gratuit VIP du jour part sans devise : rien n'est debite.
        if ARK_VIP_RerollsGratuits and (ARK_VIP_RerollsGratuits()) > 0 then return true end
        local devise = choixDevise and choixDevise.Devise() or nil
        -- Sans gemmes choisies a l'ecran, rien ne part : jamais de devise
        -- prise a la place du joueur.
        if choixDevise and not devise then return false end
        return ARK_GEMS.PeutPayer(LocalPlayer(), ARK_REROLL.Config.Price or 500, devise)
    end

    local ouvert = RealTime()
    pnl.arkRelance = ouvert + 3
    pnl.Think = function(self)
        if habille then
            -- Une demande peut se perdre (cadence reseau) : on la refait toutes
            -- les 3 s tant que la liste de cette ouverture n'est pas arrivee.
            if (ARK_REROLL.PersosRecu or 0) < ouvert and RealTime() > self.arkRelance then
                self.arkRelance = RealTime() + 3
                DemanderInventaire()
            end
            if not isRolling then
                MajLigne()
                -- Nouvelle liste ou autre cible : la case sous le curseur
                -- montre le KG de la cible (jamais pendant un tirage).
                if (ARK_REROLL.TargetCharKG or "None") ~= self.arkKGReel then
                    PopulateReel()
                    rollOffset = startOffsetIcons * stepSize
                end
            end
        end
        if not isRolling then return end

        local dt = FrameTime()
        local oldOffset = rollOffset

        if not resultKG and self.RollStartTime and (CurTime() - self.RollStartTime) > 6 then
            AnnulerRoulement()

            if autoReroll then
                autoReroll = false
                timer.Remove("ArkReroll_Auto")
                ARK_ShowLocalNotification("AUTO-REROLL", "Arrêté : timeout serveur (" .. autoRerollCount .. " rolls)", "error")
                autoRerollCount = 0
            else
                ARK_ShowLocalNotification("ERREUR", "Aucune réponse du serveur (cooldown ?).", "error")
            end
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
                self:OnRollEnd(resultKG)
                resultKG = nil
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
            EmitSound("ark_sound/ark_reroll_tick.wav", LocalPlayer():GetPos(), nil, CHAN_STATIC, 0.7, 75, 0, 100)
        end
    end

    -- Le KG de la cible vient de changer : un gain sur une place libre lui est
    -- attribue. L'ecran le montre tout de suite, puis se recale sur ce que dit
    -- le serveur. Un echec ne change rien (rien n'est detruit avant le
    -- tirage), et un gain sur un emplacement pris attend le choix du joueur.
    local function MajKGCible(kg)
        ARK_REROLL.TargetCharKG = kg
        for _, c in ipairs(ARK_REROLL.Persos or {}) do
            if c.id == ARK_REROLL.TargetCharId then c.kg = kg or "" end
        end
        pnl.arkKGReel = kg or "None"
    end
    -- Le gain va-t-il directement a la cible ? Non si elle a deja un KG, ou
    -- si les emplacements sont tous pris : alors un choix s'ouvre.
    local function PlaceLibre()
        if ARK_REROLL.ChoixAttente then return false end
        if ARK_REROLL.TargetCharKG and ARK_REROLL.TargetCharKG ~= "" then return false end
        return not (ARK_REROLL.Inventaire and #ARK_REROLL.Inventaire >= MAX_KG)
    end
    -- La roue tourne-t-elle ? L'ecran du choix attend qu'elle s'arrete.
    function pnl:ArkRoule() return isRolling end

    function pnl:OnRollEnd(kg)
        x2Gagne = kg ~= nil and kg ~= "FAIL"
        frozenKG = nil
        activeNonce = 0
        local libre = PlaceLibre()
        if kg ~= "FAIL" and kg and libre then MajKGCible(kg) end

        -- Flush historique roll % bufferisé pendant le spin
        if #ARK_REROLL._PendingRoll > 0 then
            for _, e in ipairs(ARK_REROLL._PendingRoll) do
                table.insert(ARK_REROLL.RollLog, 1, e)
            end
            ARK_REROLL._PendingRoll = {}
            while #ARK_REROLL.RollLog > 12 do
                table.remove(ARK_REROLL.RollLog)
            end
        end

        if kg == "FAIL" then

            if autoReroll and IsValid(pnl) and IsValid(launchBtn) then
                local price = ARK_REROLL.Config.Price or 500
                local gems = (ArkBoutique and ArkBoutique.GetGems and ArkBoutique.GetGems() or LocalPlayer():GetNWInt("ark_gems", 0))
                -- La serie continue dans la devise choisie au premier tirage, et
                -- s'arrete quand ELLE est epuisee : jamais de bascule muette.
                if ARK_GEMS.PeutPayer(LocalPlayer(), price, launchBtn.DeviseAuto) then
                    autoRerollCount = autoRerollCount + 1

                    timer.Create("ArkReroll_Auto", 0.7, 1, function()
                        if IsValid(pnl) and IsValid(launchBtn) and autoReroll and not isRolling then

                            launchBtn.IsAutoChained = true
                            launchBtn:DoClick()
                        end
                    end)
                else
                    autoReroll = false
                    ARK_ShowLocalNotification("AUTO-REROLL", "Arrêt : plus assez de gemmes (" .. autoRerollCount .. " rolls)", "error")
                    autoRerollCount = 0
                end
            end
        else
            surface.PlaySound("ark_sound/ark_reroll_win.wav")
            if libre then ARK_REROLL.TargetCharKG = kg end

            if autoReroll then
                autoReroll = false
                timer.Remove("ArkReroll_Auto")
                autoRerollCount = 0
            end
            -- Gain sur un emplacement pris : l'ecran du choix, s'il est deja
            -- arrive (sinon son message l'ouvrira a son arrivee).
            if ARK_REROLL.MontrerChoix then ARK_REROLL.MontrerChoix(true) end
        end

        -- La liste du serveur se recale apres un tirage seul ou a la fin d'une
        -- serie, pas entre deux tirages automatiques (l'ecran est deja a jour).
        if habille and not autoReroll then DemanderInventaire() end
    end

    launchBtn = vgui.Create("DButton", pnl)
    launchBtn:SetSize(RX(200), RY(60))
    launchBtn:SetPos(RX(860), RY(802))
    launchBtn:SetText("")
    launchBtn.lerp = 0
    launchBtn.Paint = function(self, w, h)
        local price = ARK_REROLL.Config.Price or 500
        local hasEnough = ARK_GEMS.PeutPayer(LocalPlayer(), price)

        local hovered = self:IsHovered() and (not isRolling or resultKG)
        self.lerp = Lerp(FrameTime() * 10, self.lerp, (hovered and hasEnough) and 1 or 0)

        -- bouton primaire : aplat d'accent, texte sombre par-dessus
        if hasEnough then
            RNDX.Draw(S(999), 0, 0, w, h, Mix(sc1, COL_OR, COL_TEXTE, 0.18 * self.lerp))
        else
            RNDX.Draw(S(999), 0, 0, w, h, Alpha(sc1, COL_CARTE, 235))
            RNDX.DrawOutlined(S(999), 0, 0, w, h, COL_BORD, 1)
        end

        local btnText = isRolling and "PASSER" or "LANCER"
        local txtCol = hasEnough and Alpha(sc2, COL_ENCRE, 220 + 35 * self.lerp) or Alpha(sc2, COL_DIM, 200)
        draw.SimpleText(btnText, F_TITRE, w * 0.5, h * 0.5, txtCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        if not hasEnough and not isRolling then
            draw.SimpleText("Il faut " .. ARK_GEMS.Libelle(price), F_TINY, w * 0.5, h + RY(5), COL_DANGER, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
    end

    launchBtn.OnCursorEntered = function()
        LocalPlayer():EmitSound("ark_sound/ark_hover.wav", 60, 100)
    end
    launchBtn.DoClick = function(self)

        local isAutoChained = self.IsAutoChained
        self.IsAutoChained = false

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

        -- Un gain attend le choix du joueur : aucun tirage ne part (le serveur
        -- le refuserait), l'ecran du choix revient.
        if ARK_REROLL.ChoixAttente and ARK_REROLL.MontrerChoix then
            autoReroll = false
            timer.Remove("ArkReroll_Auto")
            ARK_REROLL.MontrerChoix(true)
            return
        end

        self.NextAllowed = self.NextAllowed or 0
        if not autoReroll and CurTime() < self.NextAllowed then
            LocalPlayer():EmitSound("common/wpn_denyselect.wav")
            return
        end
        self.NextAllowed = CurTime() + 2

        local price = ARK_REROLL.Config.Price or 500
        -- Ecran habille : les gemmes choisies a l'ecran doivent suffire seules.
        -- Sans lui, l'une ou l'autre suffit (le choix vient ensuite).
        local choix = choixDevise and choixDevise.Devise() or nil
        local gratuit = ARK_VIP_RerollsGratuits and (ARK_VIP_RerollsGratuits()) > 0
        if (not gratuit and not ARK_GEMS.PeutPayer(LocalPlayer(), price, choix)) or (habille and not PeutLancer()) then
            if autoReroll then
                autoReroll = false
                autoRerollCount = 0
                timer.Remove("ArkReroll_Auto")
            end
            LocalPlayer():EmitSound("common/wpn_denyselect.wav")
            return
        end

        -- LE TIRAGE PART UNE FOIS LA DEVISE CHOISIE : elle voyage avec la
        -- demande, et le serveur ne debite qu'elle.
        local btn = self
        local function Lancer(devise)
            if not IsValid(pnl) or not IsValid(btn) or isRolling then return end
            btn.DeviseAuto = devise

            rollNonce = (rollNonce % 4294967294) + 1
            ARK_REROLL.RollSequence = rollNonce
            activeNonce = rollNonce

            net.Start("ArkReroll_PerformMulti")
            net.WriteUInt(ARK_REROLL.TargetCharId or 0, 32)
            net.WriteUInt(activeNonce, 32)
            ARK_GEMS.EcrireDevise(devise)
            net.SendToServer()

            -- La cible qui vient de partir : les fenetres qui suivent la nomment,
            -- meme si le joueur clique un autre personnage pendant que la
            -- demande voyage.
            btn.CibleId, btn.CibleNom = ARK_REROLL.TargetCharId or 0, ARK_REROLL.TargetCharName

            -- Le KG affiche de la cible reste en place jusqu'au resultat : un
            -- refus ne doit pas le faire disparaitre. Plus de confirmation
            -- avant le tirage (rien n'est detruit) : la bande part tout de suite.
            local currentKG = ARK_REROLL.TargetCharKG
            frozenKG = (currentKG and currentKG ~= "") and currentKG or "Aucun"

            if not isAutoChained then
                PopulateReel()
                rollOffset = startOffsetIcons * stepSize
            end
            isRolling = true
            resultKG = nil
            stopAnim = nil
            btn.ShouldInstantStop = false
            pnl.RollStartTime = CurTime()
            btn.rollSpeed = 0
            surface.PlaySound("ark_sound/ark_reroll_begin.wav")
            LocalPlayer():EmitSound("ark_sound/ark_click.wav")
        end

        -- L'AUTO-REROLL garde la devise du premier tirage sans redemander.
        if isAutoChained and self.DeviseAuto then
            Lancer(self.DeviseAuto)
            return
        end

        -- Tirage gratuit VIP : aucune devise a demander, le serveur ne debite rien.
        if gratuit then
            Lancer(choix)
            return
        end

        -- Ecran habille : les gemmes sont choisies a l'ecran, plus de fenetre.
        if choix then
            Lancer(choix)
            return
        end

        ARK_GEMS.Demander{
            titre = "Reroll Kekkei Genkai",
            texte = "Lancer un tirage de Kekkei Genkai.",
            prix = price,
            onChoix = Lancer,
            onAnnuler = function()
                -- Annuler le premier tirage d'une serie coupe l'auto-reroll.
                if autoReroll then
                    autoReroll = false
                    autoRerollCount = 0
                    timer.Remove("ArkReroll_Auto")
                end
            end,
        }
    end

    local autoToggle = vgui.Create("DButton", pnl)
    autoToggle:SetSize(RX(130), RY(27))
    autoToggle:SetPos(RX(896), RY(879))
    autoToggle:SetText("")
    autoToggle._hov = 0
    autoToggle.Paint = function(self, w, h)
        local on = autoReroll
        self._hov = Lerp(FrameTime() * 14, self._hov, self:IsHovered() and 1 or 0)

        RNDX.Draw(S(999), 0, 0, w, h, Mix(sc1, COL_CARTE, COL_CARTE2, self._hov))
        RNDX.DrawOutlined(S(999), 0, 0, w, h, on and COL_OR or Mix(sc2, COL_BORD, COL_BORD2, self._hov), 1)
        -- Le libelle ne change qu'au basculement et au compteur : le composer a
        -- chaque image fabriquait une chaine par frame.
        if self._lblOn ~= on or self._lblN ~= autoRerollCount then
            self._lblOn, self._lblN = on, autoRerollCount
            self._lbl = on
                and ("AUTO ON" .. (autoRerollCount > 0 and (" (" .. autoRerollCount .. ")") or ""))
                or "AUTO-REROLL"
        end
        local label = self._lbl
        local txtCol = on and COL_OR or Mix(sc3, COL_MUET, COL_TEXTE, self._hov)
        draw.SimpleText(label, F_TINY, w / 2, h / 2, txtCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    autoToggle.OnCursorEntered = function()
        LocalPlayer():EmitSound("ark_sound/ark_hover.wav", 60, 100)
    end
    autoToggle.DoClick = function()
        autoReroll = not autoReroll
        if autoReroll then
            autoRerollCount = 0
            LocalPlayer():EmitSound("ark_sound/ark_click.wav")
            if not isRolling and IsValid(launchBtn) then
                launchBtn:DoClick()
            end
        else
            timer.Remove("ArkReroll_Auto")
            LocalPlayer():EmitSound("common/wpn_denyselect.wav")
            autoRerollCount = 0
        end
    end

    local transferBtn = vgui.Create("DButton", pnl)
    transferBtn:SetSize(RX(150), RY(27))
    transferBtn:SetPos(RX(1036), RY(879))
    transferBtn:SetText("")
    transferBtn._hov = 0
    transferBtn.Paint = function(self, w, h)
        self._hov = Lerp(FrameTime() * 14, self._hov, self:IsHovered() and 1 or 0)
        RNDX.Draw(S(999), 0, 0, w, h, Mix(sc1, COL_CARTE, COL_CARTE2, self._hov))
        RNDX.DrawOutlined(S(999), 0, 0, w, h, Mix(sc2, COL_BORD, COL_OR, self._hov), 1)
        draw.SimpleText("TRANSFERT KG", F_TINY, w / 2, h / 2,
            Mix(sc3, COL_MUET, COL_TEXTE, self._hov), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    transferBtn.OnCursorEntered = function()
        LocalPlayer():EmitSound("ark_sound/ark_hover.wav", 60, 100)
    end
    transferBtn.DoClick = function()
        LocalPlayer():EmitSound("ark_sound/ark_click.wav")
        if ARK_REROLL.OpenTransferUI then ARK_REROLL.OpenTransferUI() end
    end

    local backBtn = vgui.Create("DButton", pnl)
    backBtn:SetSize(RX(150), RY(40))
    backBtn:SetPos(RX(101), RY(993))
    backBtn:SetText("")
    backBtn._hov = 0
    backBtn.Paint = function(self, w, h)
        self._hov = Lerp(FrameTime() * 14, self._hov, self:IsHovered() and 1 or 0)
        surface.SetMaterial(MATS.Arrow)
        surface.SetDrawColor(255, 255, 255, math.Clamp(150 + 105 * self._hov, 0, 255))
        surface.DrawTexturedRect(0, (h - RY(23))/2, RX(26), RY(23))

        draw.SimpleText("Retour", F_TXT, RX(35), h/2, Mix(sc1, COL_MUET, COL_TEXTE, self._hov), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    backBtn.DoClick = function()
        autoReroll = false
        autoRerollCount = 0
        timer.Remove("ArkReroll_Auto")
        pnl:AlphaTo(0, 0.3, 0, function() pnl:Remove() end)
    end

    -- MES KEKKEI GENKAI : les emplacements du compte, et la regle en clair.
    -- On relance un PERSONNAGE, pas un emplacement ; rien n'est detruit avant
    -- le tirage : un gain sur un emplacement pris laisse choisir lequel garder.
    local function OuvrirInventaire()
        local D = ArkBoutique.Design
        local k = D.Polices()
        local lignes = {}
        for i = 1, MAX_KG do
            local e = ARK_REROLL.Inventaire and ARK_REROLL.Inventaire[i]
            if e then
                local etat, sur = e.state or "", ""
                if etat == "libre" then sur = "Libre : sur aucun personnage"
                elseif string.StartWith(etat, "vivant:") then sur = "Sur " .. string.sub(etat, 8)
                elseif string.StartWith(etat, "mort:") then sur = "Sur " .. string.sub(etat, 6) .. " (mort)"
                elseif string.StartWith(etat, "anim:") then sur = "Sur " .. string.sub(etat, 6) .. " (animation)"
                elseif string.StartWith(etat, "verrou:") then sur = "Sur " .. string.sub(etat, 8) .. " (verrouillé)" end
                lignes[i] = { kg = e.name, sur = sur, icone = GetIcon(e.name) }
            else
                lignes[i] = { vide = true, sur = ARK_REROLL.Inventaire and "Emplacement libre" or "Chargement..." }
            end
        end
        -- Textes composes une fois ici, pas a chaque image dans la fenetre.
        local regle1 = "Un Kekkei Genkai par personnage, " .. MAX_KG .. " au plus sur le compte."
        local regle3 = "À " .. MAX_KG .. "/" .. MAX_KG .. ", vous désignez le KG qu'un gain pourrait remplacer."
        local card = D.Popup(pnl, { w = 760, h = 560, titre = "MES KEKKEI GENKAI", dessin = function(w)
            draw.SimpleText(regle1, "ArkShopText", w / 2, 104 * k, D.C.BLANC, 1, 1)
            draw.SimpleText("Un gain sur un KG déjà posé : vous choisissez lequel garder.", "ArkShopSmall", w / 2, 140 * k, D.C.JAUNE, 1, 1)
            draw.SimpleText(regle3, "ArkShopSmall", w / 2, 166 * k, D.C.TERNE, 1, 1)
        end })
        for i, l in ipairs(lignes) do
            local row = vgui.Create("DPanel", card)
            row:SetPos(60 * k, (196 + (i - 1) * 78) * k) row:SetSize(640 * k, 68 * k)
            local ne = RealTime() + (i - 1) * 0.06
            row.Paint = function(_, w, h)
                local t = math.Clamp((RealTime() - ne) / 0.22, 0, 1)
                if t <= 0 then return end
                if not D.Nine("case", 0, 0, w, h, 0.2 * k, 255 * t) then
                    surface.SetDrawColor(21, 21, 21, 255 * t) surface.DrawRect(0, 0, w, h)
                end
                local s = h - 16 * k
                if l.icone then
                    surface.SetMaterial(l.icone) surface.SetDrawColor(255, 255, 255, 255 * t)
                    surface.DrawTexturedRect(8 * k, 8 * k, s, s)
                    if not D.Etiquette(l.kg, s + 22 * k, h * 0.08, h * 0.62, 255 * t) then
                        draw.SimpleText(l.kg, "ArkShopText", s + 24 * k, h * 0.38, D.Alpha(D.C.LABEL_KG, 255 * t), 0, 1)
                    end
                    draw.SimpleText(l.sur, "ArkShopSmall", s + 24 * k, h * 0.76, D.Alpha(D.C.BLANC, 200 * t), 0, 1)
                else
                    draw.SimpleText(l.sur, "ArkShopText", w / 2, h / 2, D.Alpha(D.C.TERNE, 120 * t), 1, 1)
                end
            end
        end
        D.Bouton(card, (760 / 2 - 223 / 2) * k, 452 * k, 223 * k, 52 * k, "Transférer un KG", "second", function()
            card.Fermer()
            if ARK_REROLL.OpenTransferUI then ARK_REROLL.OpenTransferUI() end
        end)
    end

    if habille then
        local D = ArkBoutique.Design
        local C = D.C
        -- Rien ne bouge pendant un tirage ni pendant une serie automatique.
        local function Fige() return isRolling or autoReroll end
        D.SkinReroll(pnl, "kekkei", launchBtn, backBtn, gemPnl, plusBtn, function() return isRolling end, PeutLancer)

        -- Actions secondaires : une paire centree sous LANCER, a la proportion
        -- de btn_auto_k.
        local G = D.GEO.bas
        autoToggle:SetPos(RX(960 - G.w - G.gap / 2), RY(G.y)) autoToggle:SetSize(RX(G.w), RY(G.h))
        autoToggle.Paint = function(self, w, h)
            D.HoverImage(self, "btn_auto_k", w, h)
            -- Libelle refait au basculement et au compteur seulement.
            if self._lblOn ~= autoReroll or self._lblN ~= autoRerollCount then
                self._lblOn, self._lblN = autoReroll, autoRerollCount
                self._lbl = autoReroll and ("Arrêter l'auto" .. (autoRerollCount > 0 and (" (" .. autoRerollCount .. ")") or "")) or "Auto-reroll"
            end
            draw.SimpleText(self._lbl, "ArkShopSmall", w / 2, h / 2, autoReroll and C.JAUNE or C.BLANC, 1, 1)
        end
        transferBtn:SetPos(RX(960 + G.gap / 2), RY(G.y)) transferBtn:SetSize(RX(G.w), RY(G.h))
        transferBtn.Paint = function(self, w, h)
            D.HoverImage(self, "btn_auto_k", w, h)
            draw.SimpleText("Transférer un KG", "ArkShopSmall", w / 2, h / 2, C.BLANC, 1, 1)
        end

        -- Sous la bande, a gauche : les emplacements KG (le lien en face de
        -- « Taux de drop »).
        local lienSrc, lienTxt = false, nil
        D.Lien(pnl, RX(197), RY(D.GEO.lien.y), RX(330), RY(D.GEO.lien.h), function()
            local n = ARK_REROLL.Inventaire and #ARK_REROLL.Inventaire or nil
            if n ~= lienSrc then
                lienSrc = n
                lienTxt = n and ("Mes Kekkei Genkai · " .. n .. "/" .. MAX_KG) or "Mes Kekkei Genkai"
            end
            return lienTxt
        end, OuvrirInventaire)

        -- LE BONUS DES REROLLS (PITY), deux colonnes de part et d'autre du
        -- torii, dans le vide du fond (rien sur les yeux ni sur les boutons) :
        --  * a gauche, sous les gemmes : compteur, barre et chance de KG, rien
        --    d'autre (Slayn : « trop d'infos sur l'ecran ») ; les regles sont
        --    dans la fenetre « Taux de drop » ;
        --  * a droite, sous « retour » : le journal des derniers tirages.
        -- Les deux SEULEMENT quand la boutique l'a allume, avant la date de fin
        -- et le compteur lu : sinon rien n'est dessine, l'ecran est celui d'avant.
        -- Textes composes a la reception ; ici, seulement du dessin.
        PolicePetite(math.min(ScrW() / 1920, ScrH() / 1080))
        -- Etat a l'ecran : un etat recu pendant la bande attend qu'elle s'arrete
        -- (pas de spoiler) ; « coupe » s'applique des la reception.
        local function SuiviAffiche()
            if not isRolling and ARK_REROLL._SuiviRecu ~= nil then
                ARK_REROLL.SuiviEtat = ARK_REROLL._SuiviRecu or nil
                ARK_REROLL._SuiviRecu = nil
            end
            local e = ARK_REROLL.SuiviEtat
            if e and os.time() >= e.fin then return nil end
            return e
        end
        local suivi = vgui.Create("DPanel", pnl)
        suivi:SetPos(RX(40), RY(178)) suivi:SetSize(RX(312), RY(158))
        suivi:SetMouseInputEnabled(false)
        local progAff, nVu, flashT, vuTxt, vuW = nil, nil, -10, nil, 0
        suivi.Paint = function(self, w, h)
            local e = SuiviAffiche()
            if not e then progAff, nVu = nil, nil return end
            -- Apres un tirage, le compteur change sous les yeux : le chiffre
            -- passe en or puis revient au blanc, la barre glisse.
            if nVu ~= e.n then
                if nVu ~= nil then flashT = CurTime() end
                nVu = e.n
            end
            progAff = progAff and Lerp(math.min(1, FrameTime() * 6), progAff, e.prog) or e.prog
            local k = math.min(ScrW() / 1920, ScrH() / 1080)
            local P, dx = 16 * k, w - 16 * k
            if not D.Nine("case", 0, 0, w, h, 0.2 * k) then
                surface.SetDrawColor(21, 21, 21, 255) surface.DrawRect(0, 0, w, h)
            end
            if SUIVI_TITRE == "PITY" then
                draw.SimpleText(SUIVI_TITRE, "ArkShopText", P, 12 * k, C.JAUNE, 0, 0)
            else
                draw.SimpleText(SUIVI_TITRE, "ArkShopSmall", P, 16 * k, C.JAUNE, 0, 0)
            end
            if vuTxt ~= e.txtVu then
                vuTxt = e.txtVu
                surface.SetFont("ArkShopTitle")
                vuW = surface.GetTextSize(vuTxt)
            end
            local f = math.Clamp(1 - (CurTime() - flashT) / 1.5, 0, 1)
            scFlash.g, scFlash.b = 255 - 60 * f, 255 - 255 * f
            draw.SimpleText(e.txtVu, "ArkShopTitle", P, 92 * k, scFlash, 0, TEXT_ALIGN_BOTTOM)
            draw.SimpleText(e.txtMax, "ArkShopSmall", P + vuW + 8 * k, 92 * k, C.TERNE, 0, TEXT_ALIGN_BOTTOM)
            draw.SimpleText(e.txtFin, "ArkShopSmall", dx, 92 * k, C.TERNE, 2, TEXT_ALIGN_BOTTOM)
            local bw = w - 2 * P
            surface.SetDrawColor(D.Alpha(C.BLANC, 30)) surface.DrawRect(P, 96 * k, bw, 6 * k)
            if progAff > 0.001 then
                surface.SetDrawColor(C.JAUNE) surface.DrawRect(P, 96 * k, math.max(1, bw * progAff), 6 * k)
            end
            draw.SimpleText("CHANCE DE KG", "ArkRerollPetit", P, 114 * k, C.TERNE, 0, 0)
            draw.SimpleText(e.txtBase, "ArkRerollPetit", P, 134 * k, C.TERNE, 0, 0)
            draw.SimpleText(e.txtChance, "ArkShopText", dx, 116 * k, C.BLANC, 2, 0)
        end

        -- Journal : 6 derniers tirages, du plus recent au plus ancien. Hauteur
        -- et colonnes revues quand une ligne arrive, jamais dans le Paint.
        local journal = vgui.Create("DPanel", pnl)
        journal:SetPos(RX(1548), RY(228)) journal:SetSize(RX(332), RY(250))
        journal:SetMouseInputEnabled(false)
        local jPremier, jNb, jLignes, jSuivi, jGrace = false, -1, 0, false, false
        journal.Think = function(self)
            local log = ARK_REROLL.RollLog
            if log[1] == jPremier and #log == jNb then return end
            jPremier, jNb = log[1], #log
            jLignes, jSuivi, jGrace = math.min(#log, 6), false, false
            for i = 1, jLignes do
                local e = log[i]
                if not e.jRoll then JournalTextes(e) end
                if e.suivi then jSuivi = true end
                if e.grace then jGrace = true end
            end
            self:SetTall(RY(66 + jLignes * 24 + (jGrace and 30 or 0) + 8))
        end
        journal.Paint = function(self, w, h)
            if jLignes == 0 or not SuiviAffiche() then return end
            local log = ARK_REROLL.RollLog
            local k = math.min(ScrW() / 1920, ScrH() / 1080)
            local P, dx = 16 * k, w - 16 * k
            if not D.Nine("case", 0, 0, w, h, 0.2 * k) then
                surface.SetDrawColor(21, 21, 21, 255) surface.DrawRect(0, 0, w, h)
            end
            draw.SimpleText("DERNIERS TIRAGES", "ArkShopSmall", P, 12 * k, C.JAUNE, 0, 0)
            draw.SimpleText("TIRAGE", "ArkRerollPetit", P, 42 * k, C.TERNE, 0, 0)
            draw.SimpleText("SEUIL", "ArkRerollPetit", P + 70 * k, 42 * k, C.TERNE, 0, 0)
            if jSuivi then
                draw.SimpleText("BONUS", "ArkRerollPetit", P + 126 * k, 42 * k, C.TERNE, 0, 0)
                draw.SimpleText("RATÉS", "ArkRerollPetit", P + 226 * k, 42 * k, C.TERNE, 2, 0)
            end
            draw.SimpleText("KG", "ArkRerollPetit", dx, 42 * k, C.TERNE, 2, 0)
            for i = 1, math.min(jLignes, #log) do
                local e = log[i]
                if e.jRoll then
                    local ly, a = (66 + (i - 1) * 24) * k, i == 1 and 255 or 190
                    local col = e.grace and C.JAUNE or (e.won and C.LABEL_KG or C.BLANC)
                    draw.SimpleText(e.jRoll, "ArkShopSmall", P, ly, D.Alpha(col, a), 0, 0)
                    draw.SimpleText(e.jCmp, "ArkShopSmall", P + 56 * k, ly, C.TERNE, 0, 0)
                    draw.SimpleText(e.jSeuil, "ArkShopSmall", P + 70 * k, ly, C.TERNE, 0, 0)
                    if jSuivi and e.jBonus then
                        draw.SimpleText(e.jBonus, "ArkShopSmall", P + 126 * k, ly, C.TERNE, 0, 0)
                        draw.SimpleText(e.jN, "ArkShopSmall", P + 226 * k, ly, C.TERNE, 2, 0)
                    end
                    draw.SimpleText(e.jKG, "ArkShopSmall", dx, ly, e.won and D.Alpha(col, a) or C.TERNE, 2, 0)
                end
            end
            if jGrace then
                draw.SimpleText("En or : gagné grâce au bonus", "ArkRerollPetit", P, h - 32 * k, C.JAUNE, 0, 0)
            end
        end

        -- LE PERSONNAGE CIBLE, choisi avant LANCER : chaque personnage jouable
        -- et son KG actuel. Ce qui part au serveur n'est qu'un identifiant qu'il
        -- revalide (appartenance, vivant, animation, verrou).
        local provisoire = { { id = 0, name = ARK_REROLL.TargetCharName or "Personnage actuel",
            kg = LocalPlayer().Ark_Kekkeigenkai or "" } }
        local aucun = { { id = -1, name = "Aucun personnage jouable", kg = "", vide = true } }
        local GA = D.GEO.gauche
        D.Rangee(pnl, RX(GA.x), RY(GA.y), RX(GA.w), RY(GA.h), "PERSONNAGE", {
            version = function() return ARK_REROLL.PersosVersion end,
            largeurMax = RX(250),
            items = function()
                local persos = ARK_REROLL.Persos
                if not persos then return provisoire end
                if #persos == 0 then return aucun end
                return persos
            end,
            choisi = function(c) return not c.vide and c.id == (ARK_REROLL.TargetCharId or 0) end,
            dispo = function(c) return not c.vide end,
            verrou = Fige,
            onClick = function(c)
                ChoisirCible(c)
                if not isRolling then
                    PopulateReel()
                    rollOffset = startOffsetIcons * stepSize
                end
            end,
            contenu = function(c, case, w, h, sel, ok, t)
                -- Nom coupe et icone refaits quand le perso ou son KG change.
                -- Le texte s'arrete avant le bord droit du cadre pinceau (~20 px
                -- a 1080p), pas contre lui.
                local kg = c.kg or ""
                if case.arkNom ~= c.name or case.arkKG ~= kg then
                    case.arkNom, case.arkKG = c.name, kg
                    case.arkIcone = kg ~= "" and GetIcon(kg) or nil
                    case.arkNomTxt = D.Couper(c.name, c.vide and "ArkShopSmall" or "ArkShopText", c.vide and w - RX(40) or w - h - RX(24))
                    case.arkKGTxt = kg ~= "" and D.Couper(kg, "ArkShopSmall", w - h - RX(24)) or (c.vide and "" or "Aucun KG")
                end
                local s = h - RX(16)
                if case.arkIcone then
                    surface.SetMaterial(case.arkIcone) surface.SetDrawColor(255, 255, 255, 255 * t)
                    surface.DrawTexturedRect(RX(8), RX(8), s, s)
                elseif not c.vide then
                    D.Image("case", RX(8), RX(8), s, s, 110 * t)
                end
                local x = c.vide and RX(16) or RX(16) + s
                draw.SimpleText(case.arkNomTxt, c.vide and "ArkShopSmall" or "ArkShopText", x, c.vide and h / 2 or h * 0.34,
                    D.Alpha(ok and C.BLANC or C.TERNE, (ok and (sel and 255 or 215) or 120) * t), 0, 1)
                if not (kg ~= "" and D.Etiquette(kg, x - RX(2), h * 0.5, h * 0.46, 255 * t)) then
                    draw.SimpleText(case.arkKGTxt, "ArkShopSmall", x, h * 0.73, D.Alpha(kg ~= "" and C.LABEL_KG or C.TERNE, (kg ~= "" and 255 or 120) * t), 0, 1)
                end
            end,
        })

        -- LE CHOIX DES GEMMES, visible avant LANCER (plus de fenetre apres).
        local DR = D.GEO.droite
        choixDevise = D.SelecteurDevise(pnl, RX(DR.x), RY(DR.y), RX(DR.w), RY(DR.h), {
            prix = function() return ARK_REROLL.Config.Price or 500 end,
            verrou = Fige,
        })

        -- LE GROS « X2 » (hausse temporaire des taux, voir X2Actif) : devant le
        -- torii, entre les deux yeux ; il frappe au lancement, le cadre de la
        -- bande passe à l'or pendant le tirage. Sous les boutons (ZPos -1),
        -- jamais cliquable. Rien ne change au tirage ni à l'auto-reroll.
        local x2 = vgui.Create("DPanel", pnl)
        pnl.arkX2 = x2   -- repère : le code à chaud du même dessin ne se pose pas par-dessus
        x2:SetPos(0, 0) x2:SetSize(pnl:GetWide(), pnl:GetTall())
        x2:SetMouseInputEnabled(false) x2:SetKeyboardInputEnabled(false)
        x2:SetZPos(-1)
        local OR, BLANC = C.JAUNE, C.BLANC
        local tournait, depart, arret = false, -99, -99
        local mat, vt, vs = Matrix(), Vector(0, 0, 0), Vector(1, 1, 1)
        x2.Paint = function(self, w, h)
            if not X2Actif() then return end
            local k = math.min(ScrW() / 1920, ScrH() / 1080)
            X2Polices(k)
            local t = RealTime()
            local roule = isRolling
            if roule ~= tournait then
                tournait = roule
                if roule then depart, x2Gagne = t, false else arret = t end
            end
            -- Le cadre : rouge au repos, or pendant le tirage (du centre vers les bords), 3 s de plus sur un gain.
            local a = 0
            if roule then a = 1
            elseif x2Gagne then a = 1 - math.Clamp((t - arret - 3) / 0.6, 0, 1)
            else a = 1 - math.Clamp((t - arret) / 0.5, 0, 1) end
            if a > 0 then
                local large = 780 * k * math.Clamp((t - depart) / 0.3, 0, 1)
                local sx, sy = self:LocalToScreen(950 * k, 0)
                render.SetScissorRect(sx - large, sy + 470 * k, sx + large, sy + 790 * k, true)
                X2Cadre(D, 181 * k, 483 * k, 1539 * k, 293 * k, 1.5 * k, 255 * a)
                render.SetScissorRect(0, 0, 0, 0, false)
                surface.SetDrawColor(OR.r, OR.g, OR.b, 255 * a)
                surface.DrawOutlinedRect((960 - 81.5) * k, 537 * k, 163 * k, 168 * k, math.max(2, math.Round(5 * k)))
            end
            -- Le X2 frappe au lancement, un petit coup à l'arrêt, un grand coup sur un gain.
            local d, f, ech = t - depart, t - arret, 1
            if d < 0.3 then ech = 1 + 0.42 * math.sin(math.pi * d / 0.3)
            elseif not roule and x2Gagne and f < 0.45 then ech = 1 + 0.42 * math.sin(math.pi * f / 0.45)
            elseif not roule and f < 0.25 then ech = 1 + 0.16 * math.sin(math.pi * f / 0.25) end
            local cx, cy = 959 * k, 335 * k
            if ech > 1.001 then
                local sx, sy = self:LocalToScreen(cx, cy)
                vt:SetUnpacked(sx * (1 - ech), sy * (1 - ech), 0)
                vs:SetUnpacked(ech, ech, 1)
                mat:Identity() mat:Translate(vt) mat:Scale(vs)
                cam.PushModelMatrix(mat)
                X2Gros(OR, cx, cy, k)
                cam.PopModelMatrix()
            else
                X2Gros(OR, cx, cy, k)
            end
            draw.SimpleTextOutlined(X2_LIGNE, "ArkRrX2Ligne", 959 * k, 466 * k, BLANC, 1, 1, math.max(1, math.Round(2 * k)), X2_NOIR)
        end
    end

    net.Receive("ArkReroll_ChooseSlot", function()
        local targetCharId = net.ReadUInt(32)
        local count = net.ReadUInt(8)
        local kgList = {}
        for i = 1, count do
            local entryId = net.ReadUInt(32)
            local kgName = net.ReadString()
            local charName = net.ReadString()
            table.insert(kgList, { id = entryId, kg = kgName, charName = charName })
        end

        if autoReroll then
            autoReroll = false
            timer.Remove("ArkReroll_Auto")
            if autoRerollCount > 0 then
                ARK_ShowLocalNotification("AUTO-REROLL", "Arrete : choix de slot requis (" .. autoRerollCount .. " rolls)", "info")
                autoRerollCount = 0
            end
        end

        -- La bande s'arrete, mais le tirage n'est pas fini : il repart avec le
        -- KG cede, sous le MEME nonce. Le remettre a zero faisait ignorer son
        -- resultat, et l'ecran ne montrait rien du tout.
        if isRolling then
            isRolling = false
            stopAnim = nil
            frozenKG = nil
            resultKG = nil
            if IsValid(launchBtn) then
                launchBtn.rollSpeed = 0
                launchBtn.ShouldInstantStop = false
            end
            -- Rien sous le curseur qui ressemble a un gain.
            PopulateReel()
            rollOffset = startOffsetIcons * stepSize
        end

        -- Ecran deja ferme : rien a poser (le serveur n'engage rien sans choix).
        if not IsValid(pnl) then return end

        -- UNE fenetre au theme : on designe le KG qu'un gain pourrait
        -- remplacer, puis on lance. Rien n'est perdu ici : si le tirage gagne,
        -- l'ecran du choix demande lequel garder.
        local D = ArkBoutique.Design
        local k = D.Polices()
        local choisi
        -- Le personnage vise est celui que nomme le serveur, pas forcement la
        -- case choisie a l'ecran a cet instant. Un prenom va jusqu'a 48
        -- caracteres : coupe, la phrase tient dans le cadre.
        local qui = (IsValid(launchBtn) and launchBtn.CibleNom) or ARK_REROLL.TargetCharName or "Ce personnage"
        for _, c in ipairs(ARK_REROLL.Persos or {}) do
            if c.id == targetCharId then qui = c.name or qui break end
        end
        qui = D.Couper(qui, "ArkShopText", 240 * k)
        local ligne1 = qui .. " n'a pas de KG et vos " .. MAX_KG .. " emplacements sont pris."
        local lignes = math.max(1, #kgList)
        local card = D.Popup(pnl, {
            w = 760, h = 318 + lignes * 78,
            titre = "INVENTAIRE KG PLEIN (" .. MAX_KG .. "/" .. MAX_KG .. ")",
            dessin = function(w)
                draw.SimpleText(ligne1, "ArkShopText", w / 2, 104 * k, D.C.BLANC, 1, 1)
                draw.SimpleText("Désignez celui qu'un gain pourrait remplacer : vous choisirez après le tirage.", "ArkShopSmall", w / 2, 140 * k, D.C.JAUNE, 1, 1)
            end,
            -- Fermee sans choix : ce tirage ne rendra pas de resultat.
            onAnnuler = function() activeNonce = 0 end,
        })
        for i, e in ipairs(kgList) do
            local sur = (e.charName and e.charName ~= "") and ("sur " .. e.charName) or "libre : sur aucun personnage"
            local icone = GetIcon(e.kg)
            D.Choix(card, 60 * k, (172 + (i - 1) * 78) * k, 640 * k, 68 * k, {
                delai = (i - 1) * 0.06,
                choisi = function() return choisi == e end,
                onClick = function() choisi = e end,
                contenu = function(_, w, h, sel, ok, t)
                    local s = h - 16 * k
                    surface.SetMaterial(icone) surface.SetDrawColor(255, 255, 255, 255 * t)
                    surface.DrawTexturedRect(8 * k, 8 * k, s, s)
                    if not D.Etiquette(e.kg, s + 22 * k, h * 0.08, h * 0.62, 255 * t) then
                        draw.SimpleText(e.kg, "ArkShopText", s + 24 * k, h * 0.38, D.Alpha(D.C.LABEL_KG, 255 * t), 0, 1)
                    end
                    draw.SimpleText(sur, "ArkShopSmall", s + 24 * k, h * 0.76, D.Alpha(D.C.BLANC, 200 * t), 0, 1)
                end,
            })
        end
        local by = (318 + lignes * 78 - 98) * k
        D.Bouton(card, (380 - 223 - 10) * k, by, 223 * k, 52 * k, "Annuler", "second", function() card.Fermer() end)
        local libelle, libelleDe = "Choisir un KG", false
        D.Bouton(card, (380 + 10) * k, by - 11 * k, 223 * k, 74 * k, function()
            if choisi ~= libelleDe then
                libelleDe = choisi
                libelle = choisi and "Lancer le tirage" or "Désigner un KG"
            end
            return libelle
        end, "lancer", function()
            if not choisi then return end
            net.Start("ArkReroll_SlotChosen")
                net.WriteUInt(choisi.id, 32)
            net.SendToServer()
            card.Valider()
        end, { actif = function() return choisi ~= nil end })
    end)

    net.Receive("ArkReroll_HardFail", function()
        local nonce = net.ReadUInt(32)
        local reason = net.ReadString()

        if autoReroll then
            autoReroll = false
            timer.Remove("ArkReroll_Auto")
            if autoRerollCount > 0 then
                ARK_ShowLocalNotification("AUTO-REROLL", "Arrete : " .. (reason or "impossible") .. " (" .. autoRerollCount .. " rolls)", "error")
                autoRerollCount = 0
            end
        end

        if isRolling then
            AnnulerRoulement()
        end
    end)

    net.Receive("ArkReroll_Result", function()
        local nonce = net.ReadUInt(32)
        local win = net.ReadBool()
        local kg = win and net.ReadString() or nil
        local rarity = win and net.ReadString() or nil

        if nonce ~= activeNonce then return end

        if not IsValid(pnl) then
            activeNonce = 0
            if win and kg then
                chat.AddText(Color(50, 255, 50), "[REROLL] ", Color(255, 255, 255), "Vous avez obtenu : " .. kg .. " (" .. (rarity or "?") .. ") !")
            else
                chat.AddText(Color(255, 100, 100), "[REROLL] ", Color(255, 255, 255), "Aucun Kekkei Genkai obtenu cette fois.")
            end
            return
        end

        if not isRolling then
            frozenKG = LocalPlayer().Ark_Kekkeigenkai or "Aucun"
            PopulateReel()
            rollOffset = startOffsetIcons * stepSize
            isRolling = true
            stopAnim = nil
            pnl.RollStartTime = CurTime()
            if IsValid(launchBtn) then
                launchBtn.ShouldInstantStop = false
                launchBtn.rollSpeed = 0
            end
            surface.PlaySound("ark_sound/ark_reroll_begin.wav")
        end

        local suspenseIcons = (autoReroll and not win) and 4 or 35
        local suspenseDur = (autoReroll and not win) and 0.5 or 7.0

        local currentIndex = math.floor(rollOffset / stepSize)
        local winIndex = currentIndex + suspenseIcons

        for i = #reel + 1, winIndex + 10 do
            table.insert(reel, RandomKG())
        end

        if win then
            reel[winIndex] = kg
            resultKG = kg
        else
            reel[winIndex] = "None"
            resultKG = "FAIL"
        end

        targetOffset = (winIndex - 1) * stepSize

        stopAnim = {
            from = rollOffset,
            to   = targetOffset,
            t0   = CurTime(),
            dur  = suspenseDur
        }

        if IsValid(launchBtn) and launchBtn.ShouldInstantStop then
            stopAnim.t0 = CurTime()
            stopAnim.dur = 0.8
            launchBtn.ShouldInstantStop = false
        end
    end)

    net.Receive("ArkReroll_SelectCharacter", function()
        -- L'ecran habille a sa propre liste (inventaire du compte) et sa cible.
        if IsValid(pnl) and pnl.arkCibleEcran then return end
        local charList = net.ReadTable()

        if not charList or #charList == 0 then
            ARK_REROLL.TargetCharId = 0
            ARK_REROLL.TargetCharName = nil
            ARK_REROLL.TargetCharKG = LocalPlayer().Ark_Kekkeigenkai or nil
            return
        end

        if #charList == 1 then
            ARK_REROLL.TargetCharId = charList[1].id
            ARK_REROLL.TargetCharName = charList[1].name
            ARK_REROLL.TargetCharKG = (charList[1].kg and charList[1].kg ~= "") and charList[1].kg or nil
            return
        end

        local currentCharId = LocalPlayer():GetNWInt("CharacterId", 0)
        local defaultChar = charList[1]
        for _, c in ipairs(charList) do
            if c.id == currentCharId then defaultChar = c; break end
        end
        ARK_REROLL.TargetCharId = defaultChar.id
        ARK_REROLL.TargetCharName = defaultChar.name
        ARK_REROLL.TargetCharKG = (defaultChar.kg and defaultChar.kg ~= "") and defaultChar.kg or nil

        if not IsValid(pnl) then return end

        local btnW, btnH = RX(240), RY(38)
        local startX, startY = RX(50), RY(180)
        local spacing = RY(10)
        local selectedShift = RX(20)

        for i, charInfo in ipairs(charList) do
            local btn = vgui.Create("DButton", pnl)
            btn:SetSize(btnW, btnH)
            btn._curX = (charInfo.id == ARK_REROLL.TargetCharId) and (startX + selectedShift) or startX
            btn:SetPos(btn._curX, startY + (i - 1) * (btnH + spacing))
            btn:SetText("")

            btn.Think = function(s)
                local isSelected = (charInfo.id == ARK_REROLL.TargetCharId)
                local targetX = startX + (isSelected and selectedShift or 0)
                s._curX = Lerp(FrameTime() * 10, s._curX or targetX, targetX)
                s:SetPos(s._curX, startY + (i - 1) * (btnH + spacing))
            end

            btn._hov = 0
            btn.Paint = function(self, w, h)
                local isSelected = (charInfo.id == ARK_REROLL.TargetCharId)
                self._hov = Lerp(FrameTime() * 14, self._hov, self:IsHovered() and 1 or 0)

                RNDX.Draw(S(999), 0, 0, w, h, Mix(sc1, COL_CARTE, COL_CARTE2, self._hov))
                RNDX.DrawOutlined(S(999), 0, 0, w, h,
                    isSelected and COL_OR or Mix(sc2, COL_BORD, COL_BORD2, self._hov), 1)
                draw.SimpleText(charInfo.name, F_TXT, w / 2, h / 2,
                    isSelected and COL_OR or Mix(sc3, COL_MUET, COL_TEXTE, self._hov), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end

            btn.OnCursorEntered = function()
                LocalPlayer():EmitSound("ark_sound/ark_hover.wav", 60, 100)
            end

            btn.DoClick = function()
                ARK_REROLL.TargetCharId = charInfo.id
                ARK_REROLL.TargetCharName = charInfo.name
                ARK_REROLL.TargetCharKG = (charInfo.kg and charInfo.kg ~= "") and charInfo.kg or nil
                LocalPlayer():EmitSound("ark_sound/ark_click.wav")
            end
        end
    end)

    -- (Retire le 26/12/2026) La confirmation AVANT le tirage (« Relancer detruit
    -- ce Kekkei Genkai ») : rien n'est plus detruit avant. Un gain sur un
    -- emplacement pris ouvre l'ecran du choix (ARK_REROLL.MontrerChoix).

    -- Un nouveau menu : un choix repousse dans le precedent revient.
    ARK_REROLL.ChoixRepousse = nil
end

-- ── L'ECRAN DU CHOIX, APRES UN GAIN (Slayn, 26/12/2026) ──────────────────────
--
--  « on puisse reroll sur un slot sans perdre son KG et que lorsqu'on drop
--  quelque chose, on choisit si on souhaite garder ou si on souhaite perdre
--  le kg ». Le gain est deja ecrit en base quand cet ecran s'ouvre : il ne
--  renvoie que le numero du choix et « garder » ou « prendre ». Ce qui est
--  perdu est lu par le serveur, jamais par cet ecran. Ferme sans repondre, le
--  choix attend : il revient au menu, au choix du personnage, a LANCER.
--  Une seule confirmation : le premier clic montre ce qui sera perdu, le
--  second l'envoie.

--- « 3 techniques (7 niveaux) », composes hors des Paint.
local function TechniquesTxt(n, niveaux)
    if n <= 0 then return "aucune technique apprise" end
    return n .. (n > 1 and " techniques (" or " technique (") .. niveaux .. (niveaux > 1 and " niveaux)" or " niveau)")
end

--- Ce que coute « prendre » : une phrase, deja composee.
local function PerteTxt(c)
    local pts = c.rendus > 0 and (" · " .. c.rendus .. (c.rendus > 1 and " points rendus" or " point rendu")) or ""
    if c.ancien == c.nouveau then
        if c.n <= 0 then return "Même KG : le prendre ne change rien." end
        return "Même KG : le prendre remet ses " .. TechniquesTxt(c.n, c.niveaux) .. " à zéro" .. pts .. "."
    end
    if not c.memePerso and c.ancienNom == "" then
        return "Prendre " .. c.nouveau .. " : " .. c.ancien .. " (libre) est perdu."
    end
    if c.n <= 0 then
        return "Prendre " .. c.nouveau .. " : " .. c.ancien .. " est perdu."
    end
    return "Prendre " .. c.nouveau .. " : " .. c.ancien .. " est perdu, avec " .. TechniquesTxt(c.n, c.niveaux) .. pts .. "."
end

net.Receive("ArkReroll_Choix", function()
    local c = {}
    c.id = net.ReadUInt(32)
    c.nouveau = net.ReadString()
    c.rarete = net.ReadString()
    c.ancien = net.ReadString()
    c.ancienRarete = net.ReadString()
    c.cible = net.ReadString()
    c.memePerso = net.ReadBool()
    c.ancienNom = c.memePerso and c.cible or net.ReadString()
    c.n = net.ReadUInt(8)
    c.niveaux = net.ReadUInt(16)
    c.rendus = net.ReadUInt(16)
    if c.id == 0 or c.nouveau == "" or c.ancien == "" then return end
    ARK_REROLL.ChoixAttente = c
    ARK_REROLL.MontrerChoix()
end)

net.Receive("ArkReroll_ChoixFin", function()
    local id = net.ReadUInt(32)
    local c = ARK_REROLL.ChoixAttente
    if c and c.id == id then ARK_REROLL.ChoixAttente = nil end
    local carte = ARK_REROLL.ChoixCarte
    if IsValid(carte) and carte.arkId == id then carte.Valider() end
    -- Le KG de la cible et l'inventaire se recalent sur le serveur.
    if IsValid(ARK_REROLL.Panel) then DemanderInventaire() end
end)

--- Montre le choix en attente. `force` : demande du joueur (LANCER, fin de la
--- roue), meme s'il l'avait ferme dans ce menu.
function ARK_REROLL.MontrerChoix(force)
    local c = ARK_REROLL.ChoixAttente
    if not c or not ArkBoutique or not ArkBoutique.Design then return end
    if IsValid(ARK_REROLL.ChoixCarte) then
        if ARK_REROLL.ChoixCarte.arkId == c.id then return end   -- deja a l'ecran
        ARK_REROLL.ChoixCarte.Valider()
    end
    local pnl = ARK_REROLL.Panel
    -- Ferme dans CE menu : il ne revient pas a chaque relecture de la liste.
    local rep = ARK_REROLL.ChoixRepousse
    if not force and rep and rep.id == c.id and IsValid(pnl) and rep.pnl == pnl then return end
    -- La roue d'abord : l'ecran s'ouvre quand elle s'arrete.
    if IsValid(pnl) and pnl.ArkRoule and pnl:ArkRoule() then return end

    local D = ArkBoutique.Design
    local k = D.Polices()
    -- Hors du menu (connexion, choix du personnage) : un hote plein ecran.
    local hote = pnl
    if not IsValid(hote) then
        hote = vgui.Create("EditablePanel")
        hote:SetPos(0, 0)
        hote:SetSize(ScrW(), ScrH())
        hote:MakePopup()
    end

    -- Textes composes une fois, coupes a leur place.
    local cible = D.Couper(c.cible ~= "" and c.cible or "Ce personnage", "ArkShopText", 300 * k)
    local tete
    if c.memePerso then
        tete = cible .. " : gardez " .. c.ancien .. " ou prenez " .. c.nouveau .. "."
    else
        tete = cible .. " n'a pas de KG : " .. c.nouveau .. " remplacerait " .. c.ancien .. "."
    end
    local perte = PerteTxt(c)
    local laisse = "Garder " .. c.ancien .. " : " .. c.nouveau .. " est perdu."
    local gemmes = "Gemmes dépensées dans les deux cas : garder ne rend rien."
    local plusTard = "Fermer : décider plus tard, le choix vous attend."
    local cotes = {
        garder = {
            etiquette = "ACTUEL", kg = c.ancien, rarete = c.ancienRarete, icone = GetIcon(c.ancien),
            l1 = (c.memePerso or c.ancienNom ~= "") and ("sur " .. D.Couper(c.ancienNom, "ArkShopSmall", 300 * k))
                or "libre : sur aucun personnage",
            l2 = TechniquesTxt(c.n, c.niveaux),
            bouton = "Garder " .. c.ancien, confirmer = "Confirmer : laisser " .. c.nouveau,
        },
        prendre = {
            etiquette = "TIRÉ", kg = c.nouveau, rarete = c.rarete, icone = GetIcon(c.nouveau),
            l1 = "pour " .. cible,
            l2 = c.ancien == c.nouveau and "techniques à zéro" or "techniques à apprendre",
            bouton = "Prendre " .. c.nouveau, confirmer = "Confirmer : perdre " .. c.ancien,
        },
    }

    local arme      -- "garder" / "prendre" : premier clic fait, le second envoie
    local envoye = false
    local card
    card = D.Popup(hote, {
        w = 960, h = 610,
        titre = "NOUVEAU KEKKEI GENKAI",
        dessin = function(w)
            draw.SimpleText(tete, "ArkShopText", w / 2, 102 * k, D.C.BLANC, 1, 1)
            draw.SimpleText(arme == "garder" and laisse or perte, "ArkShopSmall", w / 2, 418 * k, D.C.ROUGE, 1, 1)
            draw.SimpleText(gemmes, "ArkShopSmall", w / 2, 446 * k, D.C.TERNE, 1, 1)
            draw.SimpleText(plusTard, "ArkShopSmall", w / 2, 578 * k, D.C.TERNE, 1, 1)
        end,
        -- Croix, voile ou menu ferme : rien n'est envoye, le choix attend.
        onAnnuler = function()
            if envoye then return end
            ARK_REROLL.ChoixRepousse = { id = c.id, pnl = IsValid(pnl) and pnl or nil }
            chat.AddText(Color(255, 195, 0), "[REROLL] ", Color(255, 255, 255),
                "Votre choix attend : " .. c.ancien .. " ou " .. c.nouveau .. ". Il revient à l'ouverture du menu.")
        end,
    })
    card.arkId = c.id
    ARK_REROLL.ChoixCarte = card
    -- L'hote plein ecran part avec la fenetre.
    if hote ~= pnl then
        hote.Think = function(self) if not IsValid(card) then self:Remove() end end
    end

    local function Envoyer(prendre)
        if envoye then return end
        envoye = true
        local parti = false
        local function Partir()
            if parti then return end
            parti = true
            net.Start("ArkReroll_ChoixReponse")
                net.WriteUInt(c.id, 32)
                net.WriteBool(prendre)
                net.WriteString("")
            net.SendToServer()
            -- Refuse par le serveur (il le dit en notification) : la main revient.
            timer.Simple(6, function() if IsValid(card) then envoye = false arme = nil end end)
        end
        -- La preuve : une capture de cet ecran, que le serveur reclame ensuite.
        if ARK_Screenshot and ARK_Screenshot.RequestSelf then
            ARK_Screenshot.RequestSelf("reroll_choix:" .. c.id, { on_captured = Partir })
            timer.Simple(1.5, Partir)
        else
            Partir()
        end
    end
    local function Cliquer(cote)
        if envoye then return end
        if arme ~= cote then arme = cote return end
        Envoyer(cote == "prendre")
    end

    -- Une carte par KG, cliquable : la tuile de la boutique, un trait or une
    -- fois choisie (premier clic), comme le bouton qui lui repond.
    local trait = math.max(2, math.Round(3 * k))
    for i, cote in ipairs({ "garder", "prendre" }) do
        local e = cotes[cote]
        local b = vgui.Create("DButton", card)
        b:SetPos((60 + (i - 1) * 430) * k, 132 * k)
        b:SetSize(410 * k, 256 * k)
        b:SetText("")
        local ne = RealTime() + (i - 1) * 0.06
        b.Paint = function(self, w, h)
            local t = math.Clamp((RealTime() - ne) / 0.22, 0, 1)
            if t <= 0 then return end
            local sel = arme == cote
            self.arkHover = Lerp(math.min(1, FrameTime() * 14), self.arkHover or 0, (not envoye and self:IsHovered()) and 1 or 0)
            if not D.Nine("case", 0, 0, w, h, 0.2 * k, (envoye and 150 or 205 + 50 * self.arkHover) * t) then
                surface.SetDrawColor(21, 21, 21, 255 * t) surface.DrawRect(0, 0, w, h)
            end
            if sel then
                surface.SetDrawColor(D.Alpha(D.C.JAUNE, 255 * t))
                surface.DrawOutlinedRect(0, 0, w, h, trait)
            end
            local s = 120 * k
            draw.SimpleText(e.etiquette, "ArkShopSmall", 24 * k, 30 * k, D.Alpha(sel and D.C.JAUNE or D.C.TERNE, 255 * t), 0, 1)
            surface.SetMaterial(e.icone) surface.SetDrawColor(255, 255, 255, 255 * t)
            surface.DrawTexturedRect(20 * k, 52 * k, s, s)
            if not D.Etiquette(e.kg, s + 36 * k, 60 * k, 56 * k, 255 * t) then
                draw.SimpleText(e.kg, "ArkShopText", s + 38 * k, 88 * k, D.Alpha(D.C.LABEL_KG, 255 * t), 0, 1)
            end
            if e.rarete ~= "" then
                draw.SimpleText(e.rarete, "ArkShopText", s + 38 * k, 144 * k, RerollRarityCol(e.rarete, 255 * t), 0, 1)
            end
            draw.SimpleText(e.l1, "ArkShopSmall", 24 * k, 200 * k, D.Alpha(D.C.BLANC, 210 * t), 0, 1)
            draw.SimpleText(e.l2, "ArkShopSmall", 24 * k, 228 * k, D.Alpha(D.C.BLANC, 160 * t), 0, 1)
        end
        b.OnCursorEntered = function() if not envoye then D.Son("hover") end end
        b.DoClick = function()
            if envoye then D.Son("error") return end
            D.Son("tab")
            Cliquer(cote)
        end
    end
    local function Libelle(cote)
        return function()
            if envoye and arme == cote then return "Envoi..." end
            return arme == cote and cotes[cote].confirmer or cotes[cote].bouton
        end
    end
    local actif = function() return not envoye end
    -- Deux boutons identiques (taille, image, police) : aucun ne pousse a
    -- prendre, qui fait perdre l'ancien KG.
    D.Bouton(card, 100 * k, 480 * k, 360 * k, 60 * k, Libelle("garder"), "second",
        function() Cliquer("garder") end, { actif = actif })
    D.Bouton(card, 500 * k, 480 * k, 360 * k, 60 * k, Libelle("prendre"), "second",
        function() Cliquer("prendre") end, { actif = actif })
end

net.Receive("ArkReroll_SyncRates", function()
    ARK_REROLL.Config.Rates = net.ReadTable()
    print("[ARK REROLL] Rates synced from server.")
end)

local ArkKG_MigrationFrame = nil

net.Receive("ArkKG_VIP3MigrateSelect", function()
    local kgName = net.ReadString()
    local charList = net.ReadTable()

    if not charList or #charList == 0 then return end

    if IsValid(ArkKG_MigrationFrame) then ArkKG_MigrationFrame:Remove() end

    local frame = vgui.Create("DFrame")
    ArkKG_MigrationFrame = frame
    frame:SetTitle("")
    frame:SetSize(RX(560), RY(140 + #charList * 62))
    frame:Center()
    frame:SetDraggable(false)
    frame:ShowCloseButton(false)
    frame:SetZPos(32000)
    frame:MakePopup()

    timer.Simple(0, function()
        if IsValid(frame) then frame:MoveToFront() frame:RequestFocus() end
    end)
    timer.Simple(0.5, function()
        if IsValid(frame) then frame:MoveToFront() frame:RequestFocus() end
    end)

    local ownerTxt = "Votre " .. kgName .. " est sur tous vos personnages."
    frame.Paint = function(self, w, h)
        RNDX.Draw(S(15), 0, 0, w, h, COL_FOND)
        RNDX.DrawOutlined(S(15), 0, 0, w, h, COL_BORD, 1)
        RNDX.Draw(S(999), RX(20), 4, w - RX(40), 3, COL_INFO)
        draw.SimpleText("NOUVEAU SYSTÈME PAR PERSONNAGE", F_SMALL, w / 2, RY(22), COL_INFO, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(ownerTxt, F_TXT, w / 2, RY(50), COL_TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Choisissez sur lequel le garder :", F_TXT, w / 2, RY(76), COL_MUET, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("(il sera retiré des autres)", F_TINY, w / 2, RY(98), COL_DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local currentCharId = LocalPlayer():GetNWInt("CharacterId", 0)
    local yOffset = RY(110)

    for _, charInfo in ipairs(charList) do
        local btn = vgui.Create("DButton", frame)
        btn:SetPos(RX(20), yOffset)
        btn:SetSize(RX(520), RY(52))
        btn:SetText("")

        local isCurrentChar = (charInfo.id == currentCharId)

        local nameText = charInfo.name .. " (" .. charInfo.faction .. ")"
        if isCurrentChar then nameText = nameText .. "  [ACTUEL]" end

        btn.lerp = 0
        btn.Paint = function(self, w, h)
            self.lerp = Lerp(FrameTime() * 14, self.lerp, self:IsHovered() and 1 or 0)
            RNDX.Draw(S(11), 0, 0, w, h, Mix(sc1, COL_CARTE, COL_CARTE2, self.lerp))
            RNDX.DrawOutlined(S(11), 0, 0, w, h, Mix(sc2, COL_BORD, COL_BORD2, self.lerp), 1)

            if isCurrentChar then
                RNDX.Draw(S(999), 0, S(8), S(3), h - S(16), COL_INFO)
            end

            draw.SimpleText(nameText, F_TXT, RX(15), h * 0.5, COL_TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        btn.DoClick = function()
            frame:Remove()
            net.Start("ArkKG_VIP3MigrateChosen")
                net.WriteUInt(charInfo.id, 32)
            net.SendToServer()
            LocalPlayer():EmitSound("ark_sound/ark_click.wav")
        end

        btn.OnCursorEntered = function()
            LocalPlayer():EmitSound("ark_sound/ark_hover.wav", 60, 100)
        end

        yOffset = yOffset + RY(57)
    end
end)

-- Locale, pas globale : plus aucun appelant hors de ce fichier depuis le passage
-- a Mix, et une fonction de ce nom vit deja en local dans ark_hdv et ark_core.
-- Dans _G elle pouvait etre ecrasee par n'importe qui, ou en ecraser un autre.
local function LerpColor(t, c1, c2)
    return Color(
        Lerp(t, c1.r, c2.r),
        Lerp(t, c1.g, c2.g),
        Lerp(t, c1.b, c2.b),
        Lerp(t, c1.a, c2.a)
    )
end

-- ───────────────────────────────────────────────────────────────
-- Transfert de KG : fenêtre ouverte depuis le menu reroll
-- ───────────────────────────────────────────────────────────────

local TRANSFER_DATA = nil

local function FormatRemaining(sec)
    if sec <= 0 then return nil end
    local days  = math.floor(sec / 86400)
    local hours = math.floor((sec % 86400) / 3600)
    local mins  = math.ceil((sec % 3600) / 60)
    if days > 0 then return string.format("%dj %dh", days, hours) end
    if hours > 0 then return string.format("%dh %dmin", hours, mins) end
    return string.format("%dmin", math.max(1, mins))
end

-- Au theme de la boutique, comme l'ecran de reroll dont il s'ouvre : les
-- gemmes se choisissent dans la fenetre, puis une confirmation dit tout
-- (quel KG, sur qui, pour combien). Le serveur revoit tout : prix, delai d'une
-- semaine, appartenance du KG et du personnage.
function ARK_REROLL.OpenTransferUI()
    local ancienne = ARK_REROLL.TransferFrame
    if IsValid(ancienne) then
        if ancienne.Fermer then ancienne.Fermer() else ancienne:Remove() end
    end

    local D = ArkBoutique.Design
    local k = D.Polices()
    local C = D.C
    -- Pose sur l'ecran de reroll ; ouverte seule, elle se donne un hote plein
    -- ecran qui disparait avec elle.
    local hote = ARK_REROLL.Panel
    local propre
    if not IsValid(hote) then
        propre = vgui.Create("EditablePanel")
        propre:SetSize(ScrW(), ScrH())
        propre:MakePopup()
        propre.Paint = function() end
        hote = propre
    end

    local infoSrc, infoTxt, infoCol
    local frame = D.Popup(hote, {
        w = 1000, h = 700,
        titre = "TRANSFERT DE KEKKEI GENKAI",
        dessin = function(w)
            draw.SimpleText(infoTxt or "", "ArkShopSmall", w / 2, 100 * k, infoCol or C.TERNE, 1, 1)
            draw.SimpleText("VOS KEKKEI GENKAI", "ArkShopSmall", 50 * k, 146 * k, C.JAUNE, 0, 1)
            draw.SimpleText("PERSONNAGE DESTINATAIRE (VIVANT)", "ArkShopSmall", 515 * k, 146 * k, C.JAUNE, 0, 1)
        end,
        onAnnuler = function() if IsValid(propre) then propre:Remove() end end,
    })
    ARK_REROLL.TransferFrame = frame
    frame.selKG = nil
    frame.selChar = nil

    local function Prix() return (TRANSFER_DATA and TRANSFER_DATA.price) or 500 end
    local function Reste() return frame.GetRemaining and frame.GetRemaining() or 0 end

    -- Ligne d'information : prix, regle, delai. Refaite a la minute pres.
    frame.Think = function()
        local reste = Reste()
        local cle = Prix() * 100000 + math.ceil(reste / 60)
        if cle == infoSrc then return end
        infoSrc = cle
        local rem = FormatRemaining(reste)
        infoTxt = ARK_GEMS.Court(Prix())
            .. (rem and ("  |  Prochain transfert dans " .. rem) or "")
        infoCol = rem and C.ROUGE or C.TERNE
    end

    local function Colonne(x)
        local scroll = vgui.Create("DScrollPanel", frame)
        scroll:SetPos(x * k, 166 * k)
        scroll:SetSize(435 * k, 296 * k)
        -- Pas de fond : le skin Derma poserait sa couleur sur le cadre pinceau.
        scroll.Paint = function() end
        local sbar = scroll:GetVBar()
        if IsValid(sbar) then
            sbar:SetWide(4 * k)
            sbar.Paint = function() end
            sbar.btnUp.Paint = function() end
            sbar.btnDown.Paint = function() end
            sbar.btnGrip.Paint = function(_, w2, h2) surface.SetDrawColor(C.JAUNE) surface.DrawRect(0, 0, w2, h2) end
        end
        return scroll
    end
    local kgScroll   = Colonne(50)
    local charScroll = Colonne(515)

    local choixDevise = D.SelecteurDevise(frame, 50 * k, 486 * k, 520 * k, 96 * k, { prix = Prix })

    -- Pourquoi le transfert ne peut pas partir, ou ce qu'il fera. Refait
    -- quand la selection, le delai ou le solde changent.
    local etatSrc, etatTxt, etatOk = {}, nil, false
    local function Etat()
        local kg, cible = frame.selKG, frame.selChar
        local reste = Reste() > 0
        local devise = choixDevise.Devise()
        local paye = ARK_GEMS.PeutPayer(LocalPlayer(), Prix(), devise)
        if etatSrc.kg == kg and etatSrc.cible == cible and etatSrc.reste == reste
            and etatSrc.devise == devise and etatSrc.paye == paye then return etatOk end
        etatSrc.kg, etatSrc.cible, etatSrc.reste, etatSrc.devise, etatSrc.paye = kg, cible, reste, devise, paye
        etatOk = false
        if reste then
            etatTxt = "Transfert indisponible pour le moment."
        elseif not paye then
            etatTxt = ARK_GEMS.Manque(Prix(), devise)
        elseif not devise then
            etatTxt = "Choisissez vos gemmes : bleues ou jaunes."
        elseif not kg or not cible then
            etatTxt = "Choisissez un KG et un personnage."
        elseif (kg.charId or 0) == cible.id then
            etatTxt = cible.name .. " porte déjà ce KG."
        else
            etatOk = true
            if cible.kg ~= "" and string.StartWith(kg.state or "", "vivant:") then
                etatTxt = "Échange : " .. kg.name .. " contre " .. cible.kg .. " (sur " .. cible.name .. ")."
            elseif cible.kg ~= "" then
                etatTxt = kg.name .. " sur " .. cible.name .. " ; " .. cible.kg .. " retourne dans votre inventaire."
            else
                etatTxt = kg.name .. " sur " .. cible.name .. "."
            end
        end
        return etatOk
    end
    local etat = vgui.Create("DPanel", frame)
    etat:SetPos(50 * k, 604 * k) etat:SetSize(900 * k, 40 * k)
    etat.Paint = function(_, w, h)
        local ok = Etat()
        draw.SimpleText(etatTxt or "", "ArkShopSmall", w / 2, h / 2, ok and C.BLANC or C.ROUGE, 1, 1)
    end

    D.Bouton(frame, 700 * k, 500 * k, 223 * k, 74 * k, "Transférer", "lancer", function()
        if not Etat() then return end
        local kg, cible = frame.selKG, frame.selChar
        local devise = choixDevise.Devise()
        local prix = ARK_GEMS.Prix(Prix(), devise)
        -- Derniere question, au theme, avec le prix exact dans la devise choisie.
        -- Le texte est fige au clic, comme le KG et la cible : une liste recue
        -- entre-temps ne change pas ce qu'on confirme. Coupe pour tenir.
        local texte = D.Couper(etatTxt or "", "ArkShopText", 660 * k)
        local ligne2 = "pour " .. ARK_GEMS.Nom(devise, prix) .. " ?"
        local conf = D.Popup(hote, { w = 760, h = 330, titre = "CONFIRMER LE TRANSFERT", dessin = function(w)
            draw.SimpleText(texte, "ArkShopText", w / 2, 112 * k, C.BLANC, 1, 1)
            draw.SimpleText(ligne2, "ArkShopSmall", w / 2, 152 * k, C.TERNE, 1, 1)
        end })
        D.Bouton(conf, (380 - 223 - 10) * k, 226 * k, 223 * k, 52 * k, "Annuler", "second", function() conf.Fermer() end)
        D.Bouton(conf, (380 + 10) * k, 215 * k, 223 * k, 74 * k, "Transférer", "lancer", function()
            net.Start("ArkReroll_TransferDo")
                net.WriteUInt(kg.id, 32)
                net.WriteUInt(cible.id, 32)
                ARK_GEMS.EcrireDevise(devise)
            net.SendToServer()
            conf.Valider()
        end)
    end, { actif = Etat })

    -- Une ligne par KG ou par personnage : case pinceau, choisie en jaune.
    local function Ligne(scroll, i, texte1, texte2, col2, icone, kgNom, choisi, onClick)
        local c = D.Choix(scroll:GetCanvas(), 0, (i - 1) * 72 * k, 425 * k, 64 * k, {
            delai = (i - 1) * 0.05,
            choisi = choisi,
            onClick = onClick,
            contenu = function(_, w, h, sel, ok, t)
                local s = h - 16 * k
                local x = s + 20 * k
                if icone then
                    surface.SetMaterial(icone) surface.SetDrawColor(255, 255, 255, 255 * t)
                    surface.DrawTexturedRect(8 * k, 8 * k, s, s)
                else
                    D.Image("case", 8 * k, 8 * k, s, s, 110 * t)
                end
                if not (kgNom and D.Etiquette(kgNom, x - 2 * k, h * 0.02, h * 0.6, 255 * t)) then
                    draw.SimpleText(texte1, "ArkShopText", x, h * 0.32, D.Alpha(C.BLANC, 255 * t), 0, 1)
                end
                draw.SimpleText(texte2, "ArkShopSmall", x, h * 0.74, D.Alpha(col2, col2.a * t), 0, 1)
            end,
        })
        return c
    end
    local function Vide(scroll, texte)
        local l = vgui.Create("DPanel", scroll:GetCanvas())
        l:SetPos(0, 0) l:SetSize(425 * k, 40 * k)
        l.Paint = function(_, w, h) draw.SimpleText(texte, "ArkShopSmall", 8 * k, h / 2, C.TERNE, 0, 1) end
    end

    frame.PopulateFromData = function(data)
        if not IsValid(frame) then return end
        frame.selKG = nil
        frame.selChar = nil
        frame.GetRemaining = function()
            return math.max(0, (data.remaining or 0) - (SysTime() - (data.receivedAt or SysTime())))
        end

        kgScroll:Clear()
        charScroll:Clear()

        if #data.kgs == 0 then Vide(kgScroll, "Aucun Kekkei Genkai dans votre inventaire.") end
        for i, kg in ipairs(data.kgs) do
            local etatKG, colKG
            if kg.state == "libre" then
                etatKG, colKG = "Libre", C.JAUNE
            elseif string.StartWith(kg.state, "mort:") then
                etatKG, colKG = "Sur " .. string.sub(kg.state, 6) .. " (mort)", C.ROUGE
            elseif string.StartWith(kg.state, "anim:") then
                etatKG, colKG = "Sur " .. string.sub(kg.state, 6) .. " (animation)", C.ROUGE
            elseif string.StartWith(kg.state, "verrou:") then
                etatKG, colKG = "Sur " .. string.sub(kg.state, 8) .. " (verrouillé)", C.ROUGE
            else
                etatKG, colKG = "Sur " .. string.sub(kg.state, 8), C.BLANC
            end
            Ligne(kgScroll, i, kg.name, D.Couper(etatKG, "ArkShopSmall", 330 * k), colKG, GetIcon(kg.name), kg.name,
                function() return frame.selKG == kg end, function() frame.selKG = kg end)
        end

        if #data.chars == 0 then Vide(charScroll, "Aucun personnage vivant.") end
        for i, char in ipairs(data.chars) do
            local nom = D.Couper(char.name .. "  (" .. char.faction .. ")", "ArkShopText", 330 * k)
            local kgTxt = "KG actuel : " .. (char.kg ~= "" and char.kg or "aucun")
            Ligne(charScroll, i, nom, kgTxt, char.kg ~= "" and C.LABEL_KG or C.TERNE,
                char.kg ~= "" and GetIcon(char.kg) or nil, nil,
                function() return frame.selChar == char end, function() frame.selChar = char end)
        end
    end

    if TRANSFER_DATA then frame.PopulateFromData(TRANSFER_DATA) end

    DemanderInventaire()
end

net.Receive("ArkReroll_TransferInfo", function()
    local data = {
        price      = net.ReadUInt(16),
        remaining  = net.ReadUInt(32),
        receivedAt = SysTime(),
        kgs        = {},
        chars      = {},
    }

    local kgCount = net.ReadUInt(8)
    for i = 1, kgCount do
        data.kgs[i] = {
            id     = net.ReadUInt(32),
            name   = net.ReadString(),
            state  = net.ReadString(),
            charId = net.ReadUInt(32),
        }
    end

    local charCount = net.ReadUInt(8)
    for i = 1, charCount do
        data.chars[i] = {
            id      = net.ReadUInt(32),
            name    = net.ReadString(),
            faction = net.ReadString(),
            kg      = net.ReadString(),
        }
    end

    TRANSFER_DATA = data
    if IsValid(ARK_REROLL.TransferFrame) and ARK_REROLL.TransferFrame.PopulateFromData then
        ARK_REROLL.TransferFrame.PopulateFromData(data)
    end

    -- Meme reponse pour l'ecran de reroll : ses personnages jouables et les
    -- emplacements KG du compte. La cible n'y bouge que si l'ecran habille est
    -- ouvert (l'ancien ecran garde sa propre liste).
    -- Memes personnages : on met a jour les cases en place (leur KG a pu
    -- changer), sans les reconstruire ni rejouer leur apparition.
    local anciens = ARK_REROLL.Persos
    local memes = anciens ~= nil and #anciens == #data.chars
    if memes then
        for i, c in ipairs(data.chars) do
            if anciens[i].id ~= c.id then memes = false break end
        end
    end
    if memes then
        for i, c in ipairs(data.chars) do
            anciens[i].name, anciens[i].faction, anciens[i].kg = c.name, c.faction, c.kg
        end
    else
        ARK_REROLL.Persos = data.chars
        ARK_REROLL.PersosVersion = (ARK_REROLL.PersosVersion or 0) + 1
    end
    ARK_REROLL.Inventaire = data.kgs
    ARK_REROLL.PersosRecu = RealTime()
    if IsValid(ARK_REROLL.Panel) and ARK_REROLL.Panel.arkCibleEcran then
        ReprendreCible()
    end
end)

net.Receive("ArkReroll_TransferResult", function()
    local ok = net.ReadBool()
    net.ReadString()
    if ok then
        surface.PlaySound("ark_sound/ark_reroll_win.wav")
    end
end)

print("[ARK REROLL] Custom Visual UI loaded")

