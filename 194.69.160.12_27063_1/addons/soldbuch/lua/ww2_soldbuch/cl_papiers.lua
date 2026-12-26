-- oink.industries
-- lua source: addons/soldbuch/lua/ww2_soldbuch/cl_papiers.lua
--[[ ============================================================================
    PAPIERS MILITAIRES — le livret à l'écran                       [refonte 30/11/2026]

    Remplace le livret de 14 pages (7 feuillets, couverture, coins tourne-page, palette d'en-tête). Il reste
    UNE double page de papier, sans cadre autour, et une rangée de boutons dessous :

        [Identité] [Service] [Contrôles]  |  boutons du rôle  …  [Fermer]

      · Identité  : photo, signature, signalement (4 lignes) | état civil (grade, nom, unité, naissance, sang)
      · Service   : affectations et grades, formations, parcours | décorations, santé
      · Contrôles : tampons et marques | remarques, avertissements, validation des papiers

    Intitulés imprimés en allemand (Soldbuch) ou en anglais (Pay Record, côté US), traduction en petit dessous.
    « auto » = rempli par le serveur. Une ligne pointillée qu'on a le droit d'écrire est un champ : on clique,
    on tape, c'est enregistré tout seul (0,7 s après la dernière touche, ou en quittant le champ).

    Boutons selon celui qui regarde (le serveur revalide chaque acte) :
      · titulaire         : Changer de personnage, Papiers gardés (N) s'il garde ceux d'autres soldats ;
      · police militaire  : Tamponner, Inscrire une remarque, Valider les papiers, Garder les papiers / Rendre ;
      · officier          : Décorer, Inscrire une remarque (et Tamponner s'il a un tampon ou une signature) ;
      · médecin           : Visite médicale ;  formateur : Formation.

    Les marques posées sur les anciennes pages (« page:2 »…« page:14 ») restent visibles : chaque page de ce
    livret reprend les contextes des anciennes pages qu'elle remplace (voir PAGES plus bas).
============================================================================ ]]

WW2_SB = WW2_SB or {}
local K = WW2_SB.K
local R = WW2_SB.R
local U = WW2_SB.UI
local ENCRES = K.P

----------------------------------------------------------------------
-- Polices du papier. Les TTF sont livrés par le pack de contenu (resource/fonts) ; sans eux, GMod retombe
-- sur sa police par défaut : le livret reste lisible.
----------------------------------------------------------------------
local function Fonte(nom, police, taille, gras)
    surface.CreateFont(nom, { font = police, size = taille, weight = gras or 500, antialias = true, extended = true })
end
Fonte("PM_Gothique",  "UnifrakturMaguntia", 50)
Fonte("PM_GothiqueM", "UnifrakturMaguntia", 30)
Fonte("PM_TitreUS",   "Old Standard TT",    23, 700)
Fonte("PM_Imprime",   "Old Standard TT",    17)
Fonte("PM_ImprimeG",  "Old Standard TT",    15, 700)
Fonte("PM_ImprimeP",  "Old Standard TT",    14)
Fonte("PM_Machine",   "Special Elite",      18)
Fonte("PM_MachineP",  "Special Elite",      15)
Fonte("PM_Main",      "Homemade Apple",     17)
local F_FR = "PM_FR"
surface.CreateFont(F_FR, { font = "Manrope", size = 12, weight = 500, antialias = true, extended = true })

local PW, PH, GOUT = 450, 640, 10      -- une page, la reliure
local MARGE = 34                       -- marge intérieure du papier
local HAUT, BARRE = 44, 52             -- pastille du titre au-dessus, rangée de boutons dessous

-- Encres du papier
local INK      = Color(31, 26, 20)
local INK_DOUX = Color(92, 77, 55)
local INK_PALE = Color(139, 125, 105)
local INK_FR   = Color(107, 93, 70)
local INK_ROUGE = Color(140, 36, 30)
local INK_BLEU = Color(29, 42, 74)

----------------------------------------------------------------------
-- Papier : texture du pack (grain, marbrure) répétée, sinon crème uni.
----------------------------------------------------------------------
local MAT_PAPIER = {}
local function MatPapier(side)
    local cle = side == "us" and "us" or "axe"
    if MAT_PAPIER[cle] == nil then
        local m = Material("ww2_soldbuch/papier_" .. cle .. ".png", "smooth noclamp")
        MAT_PAPIER[cle] = (m and not m:IsError()) and m or false
    end
    return MAT_PAPIER[cle] or nil
end

local function PeindrePage(x, y, w, h, side, gauche)
    local m = MatPapier(side)
    if m then
        -- tuiles de 512 px, coupées au bord : les UV restent dans [0, 1] (pas besoin de répétition de texture)
        surface.SetMaterial(m); surface.SetDrawColor(255, 255, 255)
        for ty = 0, h - 1, 512 do
            local th = math.min(512, h - ty)
            for tx = 0, w - 1, 512 do
                local tw = math.min(512, w - tx)
                surface.DrawTexturedRectUV(x + tx, y + ty, tw, th, 0, 0, tw / 512, th / 512)
            end
        end
    else
        local base = side == "us" and Color(234, 222, 196) or Color(230, 220, 195)
        surface.SetDrawColor(base); surface.DrawRect(x, y, w, h)
    end
    draw.NoTexture()
    -- ombre de la reliure, côté intérieur
    for i = 0, 34 do
        surface.SetDrawColor(60, 40, 15, 70 * (1 - i / 34) ^ 1.6)
        surface.DrawRect(gauche and (x + w - 1 - i) or (x + i), y, 1, h)
    end
    -- bords un peu jaunis
    for i = 0, 10 do
        local a = 26 * (1 - i / 10)
        surface.SetDrawColor(110, 80, 35, a)
        surface.DrawRect(x, y + i, w, 1); surface.DrawRect(x, y + h - 1 - i, w, 1)
        surface.DrawRect(gauche and (x + i) or (x + w - 1 - i), y, 1, h)
    end
end

-- Capitales, y compris les lettres accentuées (string.upper laisse « ö » en minuscule).
local MAJ = { ["ä"] = "Ä", ["ö"] = "Ö", ["ü"] = "Ü", ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["à"] = "À", ["â"] = "Â",
              ["ç"] = "Ç", ["î"] = "Î", ["ô"] = "Ô", ["û"] = "Û", ["ù"] = "Ù", ["ë"] = "Ë", ["ï"] = "Ï" }
local function Capitales(s)
    return (string.gsub(string.upper(s or ""), "\195[\128-\191]", function(c) return MAJ[c] or c end))
end

-- Pointillés d'une ligne à remplir.
local function Pointilles(x0, x1, y, col)
    surface.SetDrawColor(col or INK_DOUX)
    for x = x0, x1 - 2, 5 do surface.DrawRect(x, y, 2, 1) end
end

----------------------------------------------------------------------
-- Intitulés imprimés : { allemand, anglais, traduction }
----------------------------------------------------------------------
local T = {
    titre      = { "Soldbuch", "SOLDIER'S INDIVIDUAL PAY RECORD" },
    sousTitre  = { "zugleich Personalausweis", "W. D., A. G. O. Form No. 28" },
    nr         = { "Nr.", "Army Serial No.", "numéro du livret" },
    grade      = { "Dienstgrad", "Grade", "grade" },
    nom        = { "Vor- und Zuname", "Name", "prénom et nom" },
    unite      = { "Truppenteil", "Organization", "unité" },
    naissance  = { "Geburtstag", "Date of birth", "né le" },
    lieu       = { "Geburtsort", "Place of birth", "lieu de naissance" },
    sang       = { "Blutgruppe", "Blood type", "groupe sanguin" },
    photo      = { "Lichtbild des Inhabers", "Photograph of soldier", "photo du titulaire" },
    signature  = { "Eigenhändige Unterschrift des Inhabers", "Signature of soldier", "signature du titulaire" },
    signal     = { "Personalbeschreibung", "Description", "signalement" },
    taille     = { "Größe", "Height", "taille" },
    cheveux    = { "Haar", "Hair", "cheveux" },
    yeux       = { "Augen", "Eyes", "yeux" },
    signes     = { "Besondere Kennzeichen", "Distinguishing marks", "signes particuliers" },
    affect     = { "Zugehörigkeit zu Einheiten", "Record of service", "affectations et grades" },
    formation  = { "Ausbildung", "Training", "formations validées" },
    parcours   = { "Lebenslauf", "Personal history", "parcours du soldat" },
    medailles  = { "Orden und Ehrenzeichen", "Decorations", "décorations" },
    sante      = { "Lazarett · Gesundheit", "Medical record", "santé" },
    controles  = { "Kontrollvermerke", "Inspections", "contrôles et tampons" },
    remarques  = { "Bemerkungen", "Remarks", "remarques, avertissements" },
    valide     = { "Geprüft", "Verified", "papiers validés" },
    inhaber    = { "Inhaber", "Holder", "titulaire" },
    datum      = { "Datum", "Date" },
}
local function Txt(cle, side) local t = T[cle]; return t[side == "us" and 2 or 1], t[3] end

-- Pages : l'ancien contexte des marques (tampons, signatures) de chaque page, et ceux des anciennes pages
-- qu'elle remplace (alias) — une marque posée avant la refonte reste visible.
local PAGES = {
    { g = "page:3",  gAlias = { ["page:4"] = true },
      d = "page:2",  dAlias = {} },
    { g = "page:8",  gAlias = { ["page:5"] = true, ["page:6"] = true, ["page:7"] = true },
      d = "page:10", dAlias = { ["page:9"] = true } },
    { g = "page:12", gAlias = { ["page:11"] = true },
      d = "page:13", dAlias = { ["page:14"] = true } },
}
local ONGLETS = { "Identité", "Service", "Contrôles" }

-- Tri des dates RP « JJ-MM-1944[ HH:MM] - AAAA » (AAAA = année réelle), repli « JJ/MM/AAAA ».
local function CleDate(s)
    s = tostring(s or "")
    local d, m, hh, mn, y = string.match(s, "(%d+)%-(%d+)%-%d+%s*(%d*):?(%d*)%s*%-%s*(%d+)")
    if not y then d, m, y, hh, mn = string.match(s, "(%d+)/(%d+)/(%d+)%s*(%d*):?(%d*)") end
    if not y then return -1 end
    return (tonumber(y) or 0) * 1e8 + (tonumber(m) or 0) * 1e6 + (tonumber(d) or 0) * 1e4 + (tonumber(hh) or 0) * 100 + (tonumber(mn) or 0)
end
local function DateCourte(s)
    s = WW2_SB.Clean(s, "")
    local d, m, y = string.match(s, "^(%d+)%-(%d+)%-(%d+)")
    if d then return string.format("%s.%s.%s", d, m, string.sub(y, -2)) end
    d, m, y = string.match(s, "^(%d+)/(%d+)/(%d+)")
    if d then return string.format("%s.%s.%s", d, m, string.sub(y, -2)) end
    return s
end

----------------------------------------------------------------------
-- Fenêtres annexes : personnages, papiers gardés, choix (remarque, formation)
----------------------------------------------------------------------
local PERSOS_FEN, PERSOS_DATA

local function Choix(titre, aide, icone, options)
    local UI = K.UIv3()
    if not UI then return K.SansLib() end
    local S = UI.S
    local bh = S(40)
    local f = K.Fenetre(UI, { W = S(440), H = S(68) + #options * (bh + S(8)) + S(16), modal = true,
        icone = icone, titre = titre, aide = aide })
    for i, o in ipairs(options) do
        local b = vgui.Create("LimuleUIButton", f.boite)
        b:SetVariant(i == 1 and "primary" or "secondary"); b:SetLabel(o.label)
        b:SetPos(f.pad, S(68) + (i - 1) * (bh + S(8))); b:SetSize(f.W - 2 * f.pad, bh)
        b.DoClick = function() f.Fermer(true); o.fn() end
    end
    return f
end

local function RemplirPersos()
    local f = PERSOS_FEN
    if not IsValid(f) then return end
    local UI = K.UIv3(); if not UI then return end
    local S = UI.S
    local liste = f.liste
    liste:Clear()
    local d = PERSOS_DATA
    if not istable(d) then
        K.Texte(UI, liste, "Chargement des personnages…", UI.Font(14, 500), UI.Colors.Text2)
        return
    end
    local lp = LocalPlayer()
    local monCamp = WW2_SB.Side(lp)
    local staff = WW2_SB.IsStaff(lp)
    for i = 1, WW2_SB.MAX_PERSOS do
        local p = istable(d.persos) and d.persos[i] or nil
        local actif = tonumber(d.active or 1) == i
        local carte = vgui.Create("Panel", liste)
        carte:Dock(TOP); carte:DockMargin(0, 0, S(6), S(6)); carte:SetTall(S(58))
        local nom
        if istable(p) then
            local rp = (IsValid(lp) and lp.getDarkRPVar and lp:getDarkRPVar("rpname")) or ""
            nom = (p.name ~= "" and p.name) or (rp ~= "" and rp) or lp:Nick()
        end
        local choisir = (not istable(p)) or p.side == monCamp
        carte.Paint = function(s, w, h)
            local Co = UI.Colors
            K.Carte(UI, w, h)
            if actif then UI.RoundRect(0, S(8), S(3), h - S(16), S(2), Co.Accent) end
            if istable(p) then
                UI.TextMidFit(s, (actif and "● " or "") .. nom, UI.Font(15, 600), S(16), h / 2 - S(9), w * 0.5, Co.Text)
                UI.TextMid((p.side == "us" and "US" or "Axe") .. "  ·  emplacement " .. i, UI.Font(13, 500), S(16), h / 2 + S(10), Co.Text3)
            else
                UI.TextMid("Emplacement " .. i .. " — vide", UI.Font(15, 500), S(16), h / 2, Co.Text3)
            end
        end
        local bs = {}
        local function bouton(label, variant, fn)
            local b = vgui.Create("LimuleUIButton", carte)
            b:SetLabel(label); b:SetVariant(variant or "secondary"); b.DoClick = fn
            bs[#bs + 1] = b
            return b
        end
        if not actif then
            local b = bouton(choisir and (istable(p) and "Prendre" or "Créer") or "Autre camp", "primary", function()
                net.Start("WW2_Persos_Select"); net.WriteUInt(i, 4); net.SendToServer()
            end)
            b:SetEnabled(choisir)
        end
        if istable(p) then
            bouton("Renommer", "secondary", function()
                UI.Prompt({ title = K.Tr("Renommer le personnage"), text = K.Tr("Nom RP de l'emplacement " .. i .. ", visible de tous."),
                    value = p.name or "", max = 48, allowEmpty = true,
                    onSubmit = function(txt) net.Start("WW2_Persos_SetName"); net.WriteUInt(i, 4); net.WriteString(txt or ""); net.SendToServer() end })
            end)
            if staff then
                local b = bouton("Supprimer", "secondary", function()
                    UI.Confirm({ kind = "danger", title = K.Tr("Supprimer ce personnage ?"),
                        text = K.Tr("Ses papiers, ses médailles et son parcours disparaissent."), confirm = K.Tr("Supprimer"),
                        onConfirm = function() net.Start("WW2_Persos_DeleteSelf"); net.WriteUInt(i, 4); net.SendToServer() end })
                end)
                K.BoutonRouge(UI, b)
            end
        end
        carte.PerformLayout = function(_, w, h)
            local x = w - S(12)
            for k = #bs, 1, -1 do
                local b = bs[k]
                x = x - b:GetWide(); b:SetPos(x, math.floor((h - b:GetTall()) / 2)); x = x - S(8)
            end
        end
    end
    if not staff then
        K.Texte(UI, liste, "Pour supprimer un personnage, ouvre un ticket auprès du staff.", UI.Font(13, 500), UI.Colors.Text3, S(4))
    end
end

function WW2_SB.OuvrirPersos()
    local UI = K.UIv3()
    if not UI then return K.SansLib() end
    local S = UI.S
    if IsValid(PERSOS_FEN) then PERSOS_FEN:MoveToFront() return end
    local f = K.Fenetre(UI, { W = S(560), H = S(68) + WW2_SB.MAX_PERSOS * S(64) + S(56), modal = true,
        icone = "users", titre = "Mes personnages", aide = "Un personnage par camp est pris automatiquement selon ton poste." })
    PERSOS_FEN = f
    local liste = K.Defile(f.boite)
    liste:SetPos(f.pad, S(68)); liste:SetSize(f.W - 2 * f.pad, f.H - S(68) - f.pad)
    f.liste = liste
    RemplirPersos()
    net.Start("WW2_Persos_Request"); net.SendToServer()
end

net.Receive("WW2_Persos_Open", function()
    PERSOS_DATA = net.ReadTable()
    if IsValid(PERSOS_FEN) then RemplirPersos() else WW2_SB.OuvrirPersos() end
end)

-- Papiers que je garde pour d'autres soldats (police militaire).
local function OuvrirGardes(liste)
    local UI = K.UIv3()
    if not UI then return K.SansLib() end
    local S = UI.S
    local rowH = S(60)
    local f = K.Fenetre(UI, { W = S(520), H = S(68) + #liste * rowH + S(16), modal = true,
        icone = "identification-card", titre = "Papiers gardés", aide = #liste .. " soldat(s) · rendre : être à côté de lui" })
    for i, e in ipairs(liste) do
        local carte = vgui.Create("Panel", f.boite)
        carte:SetPos(f.pad, S(68) + (i - 1) * rowH); carte:SetSize(f.W - 2 * f.pad, rowH - S(6))
        carte.Paint = function(s, w, h)
            K.Carte(UI, w, h)
            UI.TextMidFit(s, WW2_SB.Clean(e.name, "?"), UI.Font(15, 600), S(14), h / 2, w * 0.5, UI.Colors.Text)
        end
        local ouvrir = vgui.Create("LimuleUIButton", carte)
        ouvrir:SetVariant("primary"); ouvrir:SetLabel("Ouvrir")
        ouvrir.DoClick = function()
            if IsValid(e.ent) then net.Start("WW2_SB_OuvrirGarde"); net.WriteEntity(e.ent); net.SendToServer() end
            f.Fermer(true)
        end
        local rendre = vgui.Create("LimuleUIButton", carte)
        rendre:SetLabel("Rendre")
        rendre.DoClick = function()
            if IsValid(e.ent) then net.Start("WW2_SB_Rendre"); net.WriteEntity(e.ent); net.SendToServer() end
            f.Fermer(true)
        end
        carte.PerformLayout = function(_, w, h)
            local y = math.floor((h - ouvrir:GetTall()) / 2)
            rendre:SetPos(w - S(10) - rendre:GetWide(), y)
            ouvrir:SetPos(w - S(18) - rendre:GetWide() - ouvrir:GetWide(), y)
        end
    end
end

-- Tamponner : ma signature, mes tampons (on les pose où on veut sur la page), les tampons de contrôle.
local function OuvrirTampons(target, P, side, allerControles)
    local opts = {}
    if P.canStampSig and P.mySig then
        opts[#opts + 1] = { label = "Ma signature (à poser sur la page)", fn = function()
            WW2_SB._carry = { kind = "sig", sig = WW2_SB.DecodeSig(P.mySig or "") }; allerControles()
        end }
    end
    for _, t in ipairs(istable(P.myTampons) and P.myTampons or {}) do
        opts[#opts + 1] = { label = "Tampon : " .. WW2_SB.Clean(t.label, t.id), fn = function()
            WW2_SB._carry = { kind = "stamp", stampId = t.id, label = t.label, side = t.side }; allerControles()
        end }
    end
    local av = IsValid(target) and WW2_SB.AvailableStamps(LocalPlayer(), target) or {}
    if #av > 0 then
        opts[#opts + 1] = { label = "Mention de contrôle (laissez-passer, refus…)", fn = function()
            local ids = {}
            for _, id in ipairs(av) do ids[#ids + 1] = WW2_SB.STAMP_INDEX[id] end
            WW2_SB.OpenStampSelector(target, ids)
        end }
    end
    if #opts == 0 then return K.Dire("Tu n'as ni tampon ni signature validée.", "ERROR") end
    if #opts == 1 then return opts[1].fn() end
    Choix("Tamponner", "Choisis, puis clique sur la page pour poser (clic droit : annuler).", "stamp", opts)
end

----------------------------------------------------------------------
-- LE LIVRET
----------------------------------------------------------------------
local function OuvrirLivret(target, model, data)
    local L = K.UIv3()
    if not L then K.SansLib() return end
    WW2_SB._dernierLivret = { target = target, model = model, data = data }

    local P = data.perms or {}
    local lp = LocalPlayer()
    local isOwner = P.canEditSelf == true
    local isStaff = P.canEditAll == true
    data.side = (data.side == "us") and "us" or "axis"
    local side = data.side
    local US = side == "us"
    data.displayName = (data.name ~= "" and data.name) or (IsValid(target) and target:Nick()) or "—"

    -- une fenêtre remplacée par un renvoi du serveur ne fait pas son « au revoir »
    local refait = IsValid(WW2_SB_FRAME)
    if refait then
        WW2_SB_FRAME.sbRebuild = true
        if WW2_SB_FRAME.Fermer then WW2_SB_FRAME.Fermer(true) else WW2_SB_FRAME:Remove() end
    end
    WW2_SB._openCtx = { data = data, P = P, target = target }

    local W = PW * 2 + GOUT
    local H = HAUT + PH + 30 + BARRE
    local frame = vgui.Create("EditablePanel")
    frame:SetSize(W, H)
    frame:SetPos(math.floor((ScrW() - W) / 2), math.max(8, math.floor((ScrH() - H) / 2)))
    WW2_SB_FRAME = frame
    function frame.Fermer(sansSon)
        if not IsValid(frame) or frame.ferme then return end
        frame.ferme = true
        if sansSon then frame.sansSon = true end
        WW2_SB.UnregisterClosable(frame)
        frame:SetVisible(false); frame:Remove()
    end
    WW2_SB.RegisterClosable(frame, 1)
    K.ModeSouris(frame, "SB_FrameChat", true)
    if not refait then L.Sound("open") end

    local onglet = 1
    local editFields = {}
    local pageDirty = false
    local SavePage, FlushSave, ScheduleSave

    -- titre au-dessus du livret
    local titre
    if isOwner then titre = "Mes papiers  ·  " .. data.displayName
    elseif P.heldByMe then titre = "Papiers gardés  ·  " .. data.displayName
    else titre = "Papiers de " .. data.displayName end

    local astuce = function()
        if WW2_SB._carry then return "Clique sur la page pour poser · clic droit : annuler" end
        if not frame.sbMouse then return "Mode marche · F3 : reprendre la souris" end
        if isOwner then return "Clique sur une ligne pointillée pour l'écrire · « auto » = rempli par le serveur · F3 : marcher" end
        return "F3 : marcher · clic droit ou Échap : fermer"
    end

    frame.Paint = function(s, w, h)
        local Co = L.Colors
        -- pastille du titre
        local f15 = L.Font(15, 600)
        local tw = L.TextW(K.Tr(titre), f15) + L.S(36)
        L.RoundRect(w / 2 - tw / 2, 4, tw, 32, 16, L.Alpha(Co.Surface1, 225))
        L.TextMid(titre, f15, w / 2, 20, Co.Text, TEXT_ALIGN_CENTER)
        -- ombre portée du livret
        for i = 1, 14 do
            surface.SetDrawColor(0, 0, 0, 9)
            surface.DrawRect(i * 0.6, HAUT + i, w - i * 1.2, PH + i * 0.6)
        end
        PeindrePage(0, HAUT, PW, PH, side, true)
        PeindrePage(PW + GOUT, HAUT, PW, PH, side, false)
        -- reliure
        surface.SetDrawColor(92, 76, 52); surface.DrawRect(PW, HAUT, GOUT, PH)
        surface.SetDrawColor(60, 46, 28); surface.DrawRect(PW + GOUT / 2 - 1, HAUT, 2, PH)
        -- folios
        draw.SimpleText("— " .. (onglet * 2 - 1) .. " —", "PM_ImprimeP", PW / 2, HAUT + PH - 22, INK_PALE, TEXT_ALIGN_CENTER)
        draw.SimpleText("— " .. (onglet * 2) .. " —", "PM_ImprimeP", PW + GOUT + PW / 2, HAUT + PH - 22, INK_PALE, TEXT_ALIGN_CENTER)
        -- astuce sous le livret
        L.TextMid(astuce(), L.Font(13, 500), w / 2, HAUT + PH + 14, L.Alpha(Co.Text, 150), TEXT_ALIGN_CENTER)
    end

    local hotes = {}
    for i = 1, 2 do
        local h = vgui.Create("Panel", frame)
        h:SetPos((i - 1) * (PW + GOUT), HAUT); h:SetSize(PW, PH); h.Paint = nil
        hotes[i] = h
    end

    ------------------------------------------------------------------
    -- Briques de page
    ------------------------------------------------------------------
    -- Contenu d'une page : marges du papier, défilement si ça déborde.
    local function Page(hote)
        hote:Clear()
        local s = K.Defile(hote)
        s:SetPos(MARGE, MARGE - 6); s:SetSize(PW - 2 * MARGE + 8, PH - 2 * MARGE - 10)
        return s
    end

    -- Grand titre (Fraktur côté Axe, capitales de formulaire côté US).
    local function Titre(s, cle, sousCle, haut)
        local de = Txt(cle, side)
        local sous = sousCle and Txt(sousCle, side)
        local p = vgui.Create("Panel", s); p:Dock(TOP); p:SetTall(haut or (US and 64 or 78))
        p.Paint = function(_, w, h)
            if US then
                draw.SimpleText(de, "PM_TitreUS", w / 2, 8, INK, TEXT_ALIGN_CENTER)
                if sous then draw.SimpleText(sous, "PM_ImprimeP", w / 2, 38, INK_DOUX, TEXT_ALIGN_CENTER) end
            else
                draw.SimpleText(de, "PM_Gothique", w / 2, 0, INK, TEXT_ALIGN_CENTER)
                if sous then draw.SimpleText(sous, "PM_Imprime", w / 2, 54, INK_DOUX, TEXT_ALIGN_CENTER) end
            end
        end
        return p
    end

    -- Intitulé de rubrique : capitales imprimées + traduction, filet dessous.
    local function Rubrique(s, cle, marge)
        local de, fr = Txt(cle, side)
        local p = vgui.Create("Panel", s); p:Dock(TOP); p:SetTall(38); p:DockMargin(0, marge or 12, 0, 4)
        p.Paint = function(_, w, h)
            draw.SimpleText(Capitales(de), "PM_ImprimeG", w / 2, 2, INK, TEXT_ALIGN_CENTER)
            if fr then draw.SimpleText(K.Tr(fr), F_FR, w / 2, 20, INK_FR, TEXT_ALIGN_CENTER) end
            surface.SetDrawColor(INK.r, INK.g, INK.b, 160); surface.DrawRect(0, h - 2, w, 1)
        end
        return p
    end

    -- Texte libre à l'encre (vide = en pâle).
    local function Mention(s, texte, police, col, marge)
        return K.Texte(L, s, texte, police or "PM_MachineP", col or INK_PALE, marge or 4, 2)
    end

    -- Droit d'écrire un champ (même règle que le serveur : CanEditField, gel de la validation pour le titulaire).
    local function PeutEcrire(cle)
        if not IsValid(target) then return false end
        if isOwner then return not WW2_SB.FieldFrozen(data, cle) and WW2_SB.FIELD_RULES[cle] ~= nil end
        return WW2_SB.CanEditField(lp, target, cle, data)
    end

    -- Ligne de formulaire : intitulé imprimé (et sa traduction) à gauche, valeur sur une ligne pointillée.
    -- o = { cle = champ modifiable, auto = rempli par le serveur, main = écrit à la main, multi = plusieurs lignes,
    --       hauteur, attente = texte d'attente }
    local function Ligne(s, cleTxt, valeur, o)
        o = o or {}
        local de, fr = Txt(cleTxt, side)
        local multi = o.multi
        local p = vgui.Create("Panel", s); p:Dock(TOP); p:DockMargin(0, multi and 8 or 4, 0, 0)
        p:SetTall(multi and (o.hauteur or 96) or 40)
        surface.SetFont("PM_Imprime")
        local lw = surface.GetTextSize(de)
        surface.SetFont(F_FR)
        lw = math.max(lw, (surface.GetTextSize(K.Tr(fr or ""))))
        local vx = multi and 0 or (lw + 12)
        local vy = multi and (o.nu and 2 or 36) or 4
        local ecrit = o.cle and PeutEcrire(o.cle)
        local police = o.main and "PM_Main" or "PM_Machine"
        local encre = o.main and INK_BLEU or INK
        p.Paint = function(_, w, h)
            if not o.nu then
                draw.SimpleText(de, "PM_Imprime", 0, multi and 0 or 2, INK)
                if fr then draw.SimpleText(K.Tr(fr), F_FR, 0, multi and 18 or 21, INK_FR) end
            end
            -- hauteur d'une ligne = celle de la police (comme dans le champ de saisie multiligne de GMod)
            surface.SetFont(police)
            local _, lh = surface.GetTextSize("Ág")
            lh = math.max(18, lh)
            if multi then
                for y = vy + lh, h - 2, lh do Pointilles(0, w, y) end
            else
                Pointilles(vx, w, h - 6)
            end
            if o.auto then
                local tag = "auto"
                surface.SetFont(F_FR); local tw = surface.GetTextSize(tag)
                surface.SetDrawColor(INK_PALE); surface.DrawOutlinedRect(w - tw - 10, h - 22, tw + 8, 14, 1)
                draw.SimpleText(tag, F_FR, w - tw - 6, h - 22, INK_PALE)
            end
            if not ecrit then
                local v = WW2_SB.Clean(valeur, "")
                if multi then
                    local lignes = R.Wrap(v, police, w - 6)
                    for i, ln in ipairs(lignes) do
                        local y = vy + (i - 1) * lh
                        if y + lh > h then break end
                        draw.SimpleText(ln, police, 2, y + 2, encre)
                    end
                else
                    local maxw = w - vx - (o.auto and 44 or 4)
                    local lignes = R.Wrap(v, police, maxw)
                    draw.SimpleText((lignes[1] or "") .. (#lignes > 1 and " …" or ""), police, vx + 2, h - 26, encre)
                end
            end
        end
        if ecrit then
            local e = K.Champ(L, p, multi, police, side == "us" and ENCRES.us or ENCRES.axe)
            e:SetText(WW2_SB.Clean(valeur, ""))
            if o.attente then e:SetPlaceholderText(o.attente) end
            e.Paint = function(c, w, h)
                if c.entry:HasFocus() then
                    surface.SetDrawColor(255, 250, 235, 120); surface.DrawRect(0, 0, w, h)
                    surface.SetDrawColor(184, 137, 58, 220); surface.DrawOutlinedRect(0, 0, w, h, 2)
                elseif c:IsHovered() or c.entry:IsHovered() then
                    surface.SetDrawColor(255, 250, 235, 60); surface.DrawRect(0, 0, w, h)
                end
            end
            e.PaintText = function(c, ent)
                local sel = Color(184, 137, 58, 90)
                if ent:GetValue() == "" and c.placeholder and not ent:HasFocus() then
                    ent:SetText(c.placeholder); ent:DrawTextEntryText(INK_PALE, sel, INK_PALE); ent:SetText("")
                    return
                end
                ent:DrawTextEntryText(encre, sel, encre)
            end
            p.PerformLayout = function(_, w, h)
                if multi then e:SetPos(0, vy - 2); e:SetSize(w, h - vy + 2)
                else e:SetPos(vx - 4, 0); e:SetSize(w - vx + 4, h - 4) end
            end
            editFields[o.cle] = e
            e.OnChange = function() ScheduleSave() end
            e.OnBlur = function() FlushSave(true) end
            if multi then
                e.entry.OnKeyCode = function(_, kc)
                    if (kc == KEY_ENTER or kc == KEY_PAD_ENTER) and (input.IsKeyDown(KEY_LCONTROL) or input.IsKeyDown(KEY_RCONTROL)) then FlushSave(false) end
                end
            else
                e.noEnterSound = true
                e.OnEnter = function() FlushSave(false) end
            end
        end
        return p
    end

    -- Cadre imprimé autour d'un groupe de lignes.
    local function Cadre(s, marge)
        local c = vgui.Create("Panel", s); c:Dock(TOP); c:DockMargin(0, marge or 12, 0, 0); c:DockPadding(12, 6, 12, 10)
        c.Paint = function(_, w, h) surface.SetDrawColor(INK.r, INK.g, INK.b, 200); surface.DrawOutlinedRect(0, 0, w, h, 1) end
        c.PerformLayout = function(self)
            local t = 16
            for _, ch in ipairs(self:GetChildren()) do
                local _, mt, _, mb = ch:GetDockMargin()
                t = t + ch:GetTall() + mt + mb
            end
            if self:GetTall() ~= t then self:SetTall(t) end
        end
        return c
    end

    -- Bouton discret posé sur le papier.
    local function BoutonPapier(parent, label, genre, fn)
        local b = K.BoutonPapier(L, parent, label, genre or "camp", side)
        b.DoClick = fn
        return b
    end
    local function RangeeBoutons(s, marge)
        local r = vgui.Create("Panel", s); r:Dock(TOP); r:SetTall(30); r:DockMargin(0, marge or 6, 0, 0); r.Paint = nil
        r.PerformLayout = function(self, w)
            local x = 0
            for _, b in ipairs(self:GetChildren()) do b:SetPos(x, 0); b:SetTall(28); x = x + b:GetWide() + 8 end
        end
        return r
    end

    ------------------------------------------------------------------
    -- Enregistrement (titulaire : SaveSelf ; autrui habilité : FieldSet, champ par champ)
    ------------------------------------------------------------------
    SavePage = function(silent)
        pageDirty = false
        if isOwner then
            local payload = { slot = data.slot }
            for k, ent in pairs(editFields) do if IsValid(ent) then payload[k] = ent:GetValue(); data[k] = ent:GetValue() end end
            net.Start("WW2_Soldbuch_SaveSelf"); net.WriteTable(payload); net.SendToServer()
        else
            local wire = {}
            for i, k in ipairs(WW2_SB.FIELD_KEYS) do wire[k] = i end
            local changes = {}
            for k, ent in pairs(editFields) do
                if IsValid(ent) and wire[k] and ent:GetValue() ~= tostring(data[k] or "") then
                    changes[#changes + 1] = { idx = wire[k], val = ent:GetValue(), key = k }
                end
            end
            if #changes == 0 then return end
            local n = math.min(#changes, 31)
            net.Start("WW2_Soldbuch_FieldSet")
                net.WriteEntity(target); net.WriteUInt(n, 5)
                for i = 1, n do net.WriteUInt(changes[i].idx, 8); net.WriteString(changes[i].val) end
            net.SendToServer()
            for i = 1, n do data[changes[i].key] = changes[i].val end
        end
        if not silent and not K.Notifier("Papiers enregistrés.", "SUCCESS", 3, "ww2_sb_enregistre") then L.Sound("success") end
    end
    FlushSave = function(silent)
        timer.Remove("WW2_SB_AutoSave")
        if pageDirty then SavePage(silent) end
    end
    ScheduleSave = function()
        pageDirty = true
        timer.Create("WW2_SB_AutoSave", 0.7, 1, function() if FlushSave then FlushSave(true) end end)
    end

    ------------------------------------------------------------------
    -- IDENTITÉ
    ------------------------------------------------------------------
    local function IdentiteGauche(hote)
        local s = Page(hote)
        local de, fr = Txt("photo", side)
        local hd = vgui.Create("Panel", s); hd:Dock(TOP); hd:SetTall(36)
        hd.Paint = function() draw.SimpleText(de, "PM_Imprime", 0, 0, INK); draw.SimpleText(K.Tr(fr), F_FR, 0, 19, INK_FR) end

        -- photo d'identité, collée de travers sur la page, tirage sépia
        local cadre = vgui.Create("Panel", s); cadre:Dock(TOP); cadre:SetTall(168); cadre:DockMargin(0, 2, 0, 0)
        local photo
        cadre.PerformLayout = function(self, w)
            local pw, ph = 140, 160
            if IsValid(photo) then photo:SetPos(math.floor(w / 2 - pw / 2) + 6, 4 + 6); photo:SetSize(pw - 12, ph - 12) end
        end
        cadre.Paint = function(self, w, h)
            local x = math.floor(w / 2 - 70)
            surface.SetDrawColor(0, 0, 0, 50); surface.DrawRect(x + 3, 7, 140, 160)
            surface.SetDrawColor(240, 233, 216); surface.DrawRect(x, 4, 140, 160)
        end
        photo = WW2_SB.CreatePhoto(cadre, model)
        local basePO = photo.PaintOver
        photo.PaintOver = function(self, w, h)
            if basePO then basePO(self, w, h) end
            surface.SetDrawColor(120, 92, 52, 80); surface.DrawRect(0, 0, w, h)   -- virage sépia
        end

        -- signature du titulaire
        local sd, sfr = Txt("signature", side)
        local sig = istable(data.signature) and data.signature or {}
        local aSig = isstring(sig.data) and sig.data ~= ""
        local traits = aSig and WW2_SB.DecodeSig(sig.data) or {}
        local zs = vgui.Create("Panel", s); zs:Dock(TOP); zs:SetTall(102); zs:DockMargin(0, 8, 0, 0)
        zs.Paint = function(_, w, h)
            draw.SimpleText(sd, "PM_Imprime", 0, 0, INK)
            draw.SimpleText(K.Tr(sfr), F_FR, 0, 19, INK_FR)
            if aSig then WW2_SB.DrawSignature(traits, 30, 36, w - 120, 46, INK_BLEU)
            else draw.SimpleText(K.Tr("(pas encore signé)"), "PM_Main", 30, 46, INK_PALE) end
            Pointilles(0, w, 84)
            local etat, col
            if aSig and sig.validated then
                etat, col = "signature validée par " .. WW2_SB.Clean(sig.valBy, "?") .. (sig.valDate and sig.valDate ~= "" and (" · " .. DateCourte(sig.valDate)) or ""), INK_ROUGE
            elseif aSig then
                etat, col = "en attente de validation par la " .. (US and "Military Police" or "Feldgendarmerie"), INK_DOUX
            end
            if etat then draw.SimpleText(K.Tr(etat), F_FR, 0, 89, col) end
        end
        if P.canSetSig or P.canValidateSig or P.canClearSig then
            -- boutons dans la zone de signature, en haut à droite : la page tient sans défilement
            local r = vgui.Create("Panel", zs); r.Paint = nil
            zs.PerformLayout = function(_, w)
                local x = 0
                for _, b in ipairs(r:GetChildren()) do b:SetPos(x, 0); b:SetTall(26); x = x + b:GetWide() + 6 end
                r:SetSize(math.max(0, x - 6), 26); r:SetPos(w - r:GetWide(), 2)
            end
            if P.canSetSig then BoutonPapier(r, "Signer", "send", function() WW2_SB.OpenSignatureDialog() end) end
            if P.canValidateSig then BoutonPapier(r, "Valider la signature", "send", function()
                net.Start("WW2_Sig_Validate"); net.WriteEntity(target); net.SendToServer() end) end
            if P.canClearSig and aSig then BoutonPapier(r, "Effacer", "danger", function()
                net.Start("WW2_Sig_Clear"); net.WriteEntity(target); net.SendToServer() end) end
        end

        -- signalement, réduit à 4 lignes
        local c = Cadre(s, 16)
        local cd, cfr = Txt("signal", side)
        local ct = vgui.Create("Panel", c); ct:Dock(TOP); ct:SetTall(22)
        ct.Paint = function() draw.SimpleText(Capitales(cd), "PM_ImprimeG", 0, 2, INK); surface.SetFont("PM_ImprimeG")
            draw.SimpleText("· " .. K.Tr(cfr), F_FR, surface.GetTextSize(Capitales(cd)) + 6, 4, INK_FR) end
        Ligne(c, "taille", data.height, { cle = "height", attente = "1,78 m" })
        Ligne(c, "cheveux", data.hair, { cle = "hair", attente = "châtain" })
        Ligne(c, "yeux", data.eyes, { cle = "eyes", attente = "gris-bleu" })
        Ligne(c, "signes", data.marks, { cle = "marks", main = true, attente = "cicatrice, tatouage…" })
    end

    local function IdentiteDroite(hote)
        local s = Page(hote)
        Titre(s, "titre", "sousTitre")
        Ligne(s, "nr", data.serial, { auto = true })
        if not US then
            local f = vgui.Create("Panel", s); f:Dock(TOP); f:SetTall(26)
            f.Paint = function(_, w) draw.SimpleText("für den", "PM_Imprime", w / 2, 6, INK, TEXT_ALIGN_CENTER) end
        end
        Ligne(s, "grade", data.rank, { auto = true })
        Ligne(s, "nom", data.displayName, { cle = (not isOwner) and "name" or nil })
        Ligne(s, "unite", data.unit, { auto = true })
        local c = Cadre(s, 16)
        Ligne(c, "naissance", data.birthDate, { cle = "birthDate", attente = "12.03.1921" })
        Ligne(c, "lieu", data.birthPlace, { cle = "birthPlace", attente = US and "Dayton, Ohio" or "Lübeck" })
        Ligne(c, "sang", data.blood, { cle = "blood", attente = "A" })
        if isOwner and not data.official then
            Mention(s, "Pour changer de nom : « Changer de personnage », puis Renommer.", F_FR, INK_FR, 8)
        end
        -- validation des papiers : tampon rouge imprimé en bas de page
        if istable(data.official) then
            local v = vgui.Create("Panel", s); v:Dock(TOP); v:SetTall(92); v:DockMargin(0, 16, 0, 0)
            local vd, vfr = Txt("valide", side)
            v.Paint = function(_, w, h)
                local x, y, bw, bh = w - 230, 6, 220, 74
                surface.SetDrawColor(INK_ROUGE.r, INK_ROUGE.g, INK_ROUGE.b, 200)
                surface.DrawOutlinedRect(x, y, bw, bh, 2); surface.DrawOutlinedRect(x + 4, y + 4, bw - 8, bh - 8, 1)
                draw.SimpleText(Capitales(vd), "PM_ImprimeG", x + bw / 2, y + 10, INK_ROUGE, TEXT_ALIGN_CENTER)
                draw.SimpleText(WW2_SB.Clean(data.official.by, "?"), "PM_MachineP", x + bw / 2, y + 30, INK_ROUGE, TEXT_ALIGN_CENTER)
                draw.SimpleText(DateCourte(data.official.date) .. "  ·  " .. K.Tr(vfr), F_FR, x + bw / 2, y + 52, INK_ROUGE, TEXT_ALIGN_CENTER)
            end
        end
    end

    ------------------------------------------------------------------
    -- SERVICE
    ------------------------------------------------------------------
    local CARRIERE = { promotion = "", demotion = "Rétrogradation", transfer = "Transfert", conviction = "Condamnation",
        change = "Changement de fonction", tampon = "Tampon", perm = "Permission" }

    -- Tableau réglé : en-têtes, lignes (texte machine, ou écrit à la main dans la dernière colonne).
    local function Tableau(s, entetes, largeurs, lignes, vides, surClic)
        local rowH = 28
        local n = #lignes + (vides or 0)
        local t = vgui.Create("Panel", s); t:Dock(TOP); t:SetTall(22 + n * rowH); t:DockMargin(0, 2, 0, 0)
        local function colX(w)
            local xs, x = {}, 0
            for i, l in ipairs(largeurs) do xs[i] = x; x = x + (l > 0 and l or (w - x - 0)) end
            return xs
        end
        t.Paint = function(self, w, h)
            local xs = colX(w)
            for i, e in ipairs(entetes) do draw.SimpleText(e, "PM_ImprimeP", xs[i] + 4, 2, INK) end
            surface.SetDrawColor(INK.r, INK.g, INK.b, 200); surface.DrawRect(0, 20, w, 1)
            local mx, my = self:CursorPos()
            for r = 1, n do
                local y = 22 + (r - 1) * rowH
                surface.SetDrawColor(INK.r, INK.g, INK.b, 80); surface.DrawRect(0, y + rowH - 1, w, 1)
                local ln = lignes[r]
                if ln then
                    if surClic and self:IsHovered() and my >= y and my < y + rowH then
                        surface.SetDrawColor(120, 90, 40, 22); surface.DrawRect(0, y, w, rowH - 1)
                    end
                    for c = 1, #entetes do
                        local v = ln[c] or ""
                        local main = ln.main and c == #entetes
                        local police = main and "PM_Main" or "PM_MachineP"
                        local cw = ((xs[c + 1] or w) - xs[c]) - 8
                        local wr = R.Wrap(v, police, cw)
                        draw.SimpleText((wr[1] or "") .. (#wr > 1 and "…" or ""), police, xs[c] + 4, y + (main and 2 or 6),
                            ln.rouge and INK_ROUGE or (main and INK_BLEU or (ln.barre and INK_PALE or INK)))
                    end
                    if ln.barre then surface.SetDrawColor(INK_ROUGE.r, INK_ROUGE.g, INK_ROUGE.b, 170); surface.DrawRect(4, y + rowH / 2, w - 8, 1) end
                    if ln.suppr then
                        local sur = self:IsHovered() and my >= y and my < y + rowH and mx >= w - 22
                        draw.SimpleText("×", "PM_Imprime", w - 10, y + rowH / 2, sur and INK_ROUGE or INK_PALE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    end
                end
            end
        end
        if surClic then
            t:SetCursor("hand")
            t.OnMousePressed = function(self, mc)
                if mc ~= MOUSE_LEFT then return end
                local mx, my = self:CursorPos()
                local r = math.floor((my - 22) / rowH) + 1
                local ln = lignes[r]
                if not ln then return end
                L.Sound("click")
                if ln.suppr and mx >= self:GetWide() - 22 then ln.suppr() else surClic(r, ln) end
            end
        end
        return t
    end

    local function ServiceGauche(hote)
        local s = Page(hote)
        Rubrique(s, "affect", 0)
        local car = {}
        for _, e in ipairs(istable(data.career) and data.career or {}) do car[#car + 1] = e end
        table.sort(car, function(a, b) return CleDate(a.date) < CleDate(b.date) end)
        local lignes = {}
        for _, e in ipairs(car) do
            local quoi = WW2_SB.Clean(e.to, "")
            local pre = CARRIERE[e.type] or ""
            if pre ~= "" then quoi = pre .. (quoi ~= "" and (" : " .. quoi) or "") end
            if quoi == "" then quoi = WW2_SB.Clean(e.detail, "") end
            lignes[#lignes + 1] = { DateCourte(e.date), quoi, rouge = (e.type == "conviction" or e.type == "demotion") }
        end
        Tableau(s, { Txt("datum", side), US and "Organization · Grade" or "Truppenteil · Dienstgrad" }, { 86, 0 }, lignes, math.max(0, 4 - #lignes))

        Rubrique(s, "formation", 18)
        local form = {}
        for _, f in ipairs(istable(data.gradeFormations) and data.gradeFormations or {}) do
            local spec = WW2_SB.GRADE_BYID and WW2_SB.GRADE_BYID[f.id]
            if spec then form[#form + 1] = { f = f, spec = spec, grade = true } end
        end
        for _, f in ipairs(istable(data.formations) and data.formations or {}) do
            local spec = WW2_SB.FORMATION_BYID and WW2_SB.FORMATION_BYID[f.id]
            if spec then form[#form + 1] = { f = f, spec = spec } end
        end
        table.sort(form, function(a, b) return CleDate(a.f.date) < CleDate(b.f.date) end)
        local lf = {}
        for _, x in ipairs(form) do
            local ok = x.f.result == "validée"
            lf[#lf + 1] = { DateCourte(x.f.date), (x.grade and x.spec.grade or x.spec.name) .. (ok and "" or " (refusée)"),
                WW2_SB.Clean(x.f.by, ""), main = true, barre = not ok }
        end
        Tableau(s, { Txt("datum", side), US and "Course" or "Lehrgang", US and "Instructor" or "Ausbilder" }, { 86, 0, 120 }, lf,
            math.max(0, 2 - #lf), function(i)
                local x = form[i]
                if x.grade then WW2_SB.OpenGradeManual(x.spec, x.f) else WW2_SB.OpenFormationDetail(x.spec, x.f) end
            end)

        if isOwner or WW2_SB.Clean(data.history, "") ~= "" then
            if not (data.settings and data.settings.hideHistory and not isOwner and not isStaff) then
                Rubrique(s, "parcours", 18)
                Ligne(s, "parcours", data.history, { cle = "history", multi = true, main = true, nu = true, hauteur = 150,
                    attente = "Retrace le parcours de ton soldat…" })
            end
        end
    end

    local function ServiceDroite(hote)
        local s = Page(hote)
        Rubrique(s, "medailles", 0)
        local med = istable(data.medals) and data.medals or {}
        if data.settings and data.settings.hideMedals and not isOwner and not isStaff then med = {} end
        if #med == 0 then Mention(s, US and "None." or "Keine.", "PM_MachineP", INK_PALE, 6) end
        for mi = 1, #med do
            local m = med[mi]
            local def = WW2_SB.FindMedal(m.id)
            if def then
                local b = vgui.Create("DButton", s); b:SetText(""); b:Dock(TOP); b:SetTall(54); b:DockMargin(0, 4, 0, 0)
                b.Paint = function(self, w, h)
                    if self:IsHovered() then surface.SetDrawColor(120, 90, 40, 22); surface.DrawRect(0, 0, w, h) end
                    WW2_SB.DrawMedal(0, 3, 48, side, def)
                    draw.SimpleText(def.name, "PM_MachineP", 58, 8, INK)
                    draw.SimpleText(K.Tr("par ") .. WW2_SB.Clean(m.by, "—") .. "  ·  " .. DateCourte(m.date), F_FR, 58, 30, INK_FR)
                    surface.SetDrawColor(INK.r, INK.g, INK.b, 70); surface.DrawRect(0, h - 1, w, 1)
                    return true
                end
                b.DoClick = function()
                    L.Sound("click")
                    local body = WW2_SB.Clean(def.desc, "")
                    local cit = WW2_SB.Clean(m.reason, "")
                    if cit ~= "" then body = body .. (body ~= "" and "\n\n" or "") .. "Citation : " .. cit end
                    WW2_SB.DetailPopup(def.name, "Décernée par " .. WW2_SB.Clean(m.by, "—") .. "  ·  " .. WW2_SB.Clean(m.date, "—"), body,
                        "medal:" .. tostring(m.id or def.id or ""))
                end
            end
        end

        Rubrique(s, "sante", 18)
        local st = WW2_SB.Clean(data.fitness, "")
        local exam = istable(data.medicalExam) and data.medicalExam or nil
        local apt = vgui.Create("Panel", s); apt:Dock(TOP); apt:SetTall(44)
        apt.Paint = function(_, w)
            local txt, col
            if st == "apte" then txt, col = US and "Fit for duty" or "Kriegsverwendungsfähig (k.v.)", Color(40, 96, 52)
            elseif st == "inapte" then txt, col = US and "Unfit for duty" or "Dienstunfähig", INK_ROUGE
            else txt, col = US and "Not examined" or "Nicht untersucht", INK_PALE end
            draw.SimpleText(txt, "PM_Machine", 0, 2, col)
            local sous = st ~= "" and (WW2_SB.Clean(data.fitnessBy, "—") .. "  ·  " .. DateCourte(data.fitnessDate)
                .. (exam and exam.moyenne and ("  ·  " .. string.format("%.1f/20", exam.moyenne)) or "")) or K.Tr("aucune visite médicale")
            draw.SimpleText(sous, F_FR, 0, 26, INK_FR)
        end
        local vac = WW2_SB.Clean(data.vaccinations, "")
        if vac ~= "" then Mention(s, (US and "Immunizations : " or "Impfungen : ") .. vac, "PM_MachineP", INK, 4) end
        local rap = {}
        local list = istable(data.medical) and data.medical or {}
        for i = #list, 1, -1 do
            local r = list[i]
            rap[#rap + 1] = { DateCourte(r.date), WW2_SB.Clean(r.title, "") ~= "" and r.title or WW2_SB.Clean(r.body or r.text, ""),
                WW2_SB.Clean(r.by, ""), main = true, idx = i }
            -- l'auteur du rapport (ou un superadmin) peut le retirer
            if IsValid(target) and (lp:IsSuperAdmin() or (r.bySid and r.bySid == lp:SteamID64())) then
                local idx = i
                rap[#rap].suppr = function()
                    L.Confirm({ kind = "danger", title = K.Tr("Supprimer ce rapport médical ?"), text = K.Tr("Il disparaît des papiers."),
                        confirm = K.Tr("Supprimer"), guard = false, onConfirm = function()
                            net.Start("WW2_Report_Erase"); net.WriteEntity(target); net.WriteString("medical"); net.WriteUInt(idx, 8); net.SendToServer()
                        end })
                end
            end
        end
        if #rap > 0 then
            Tableau(s, { Txt("datum", side), US and "Findings" or "Befund", US and "Surgeon" or "Arzt" }, { 86, 0, 110 }, rap, 0, function(_, ln)
                local r = list[ln.idx]
                if r then WW2_SB.DetailPopupReport("medical", "Rapport médical", r, "medical:" .. ln.idx) end
            end)
        end
    end

    ------------------------------------------------------------------
    -- CONTRÔLES
    ------------------------------------------------------------------
    local function ControlesGauche(hote)
        local s = Page(hote)
        Rubrique(s, "controles", 0)
        local raw = istable(data.stamps) and data.stamps or {}
        if #raw > 0 then
            local stamps = {}
            for i = #raw, 1, -1 do stamps[#stamps + 1] = raw[i] end
            local rows = math.ceil(#stamps / 3)
            local g = vgui.Create("Panel", s); g:Dock(TOP); g:SetTall(rows * 118)
            g.Paint = function(_, w)
                local bw = w / 3
                for i, st in ipairs(stamps) do
                    local cx = ((i - 1) % 3) * bw + bw / 2
                    local cy = math.floor((i - 1) / 3) * 118 + 40
                    local mat = st.stampId and WW2_SB.TamponMat(st.stampId)
                    if mat then
                        surface.SetMaterial(mat); surface.SetDrawColor(255, 255, 255, 235)
                        surface.DrawTexturedRect(cx - 36, cy - 36, 72, 72); draw.NoTexture()
                    else
                        R.Stamp(cx, cy, WW2_SB.Clean(st.label, "CONTRÔLE"), "", side)
                    end
                    draw.SimpleText(WW2_SB.Clean(st.by, ""), F_FR, cx, cy + 40, INK_DOUX, TEXT_ALIGN_CENTER)
                    draw.SimpleText(DateCourte(st.date), F_FR, cx, cy + 54, INK_PALE, TEXT_ALIGN_CENTER)
                    if st.motif and st.motif ~= "" then draw.SimpleText("« " .. st.motif .. " »", F_FR, cx, cy + 68, INK_ROUGE, TEXT_ALIGN_CENTER) end
                end
            end
        end
        local vide = vgui.Create("Panel", s); vide:Dock(TOP); vide:SetTall(80); vide:DockMargin(0, 8, 0, 0)
        vide.Paint = function(_, w)
            local n = 0
            for _, st in ipairs(istable(data.sigStamps) and data.sigStamps or {}) do
                if st.ctx == PAGES[3].g or PAGES[3].gAlias[st.ctx] then n = n + 1 end
            end
            if n == 0 and #raw == 0 then
                draw.SimpleText(K.Tr("Aucun contrôle. Les tampons se posent n'importe où sur cette page."), F_FR, w / 2, 10, INK_PALE, TEXT_ALIGN_CENTER)
            end
        end
    end

    local function ControlesDroite(hote)
        local s = Page(hote)
        -- rappel du titulaire, pour le contrôleur
        local h = vgui.Create("Panel", s); h:Dock(TOP); h:SetTall(58)
        local ihd, ihfr = Txt("inhaber", side)
        h.Paint = function(_, w)
            draw.SimpleText(ihd .. "  ·  " .. K.Tr(ihfr), F_FR, 0, 0, INK_FR)
            draw.SimpleText(WW2_SB.Clean(data.rank, "") .. "  " .. data.displayName, "PM_Machine", 0, 16, INK)
            draw.SimpleText((US and "A.S.N. " or "Nr. ") .. WW2_SB.Clean(data.serial, "—") .. "  ·  " .. WW2_SB.Clean(data.unit, ""), "PM_MachineP", 0, 38, INK_DOUX)
        end
        Rubrique(s, "remarques", 10)
        local warns = istable(data.warnings) and data.warnings or {}
        local mySid = lp:SteamID64()
        local items = {}
        for i = #warns, 1, -1 do items[#items + 1] = { w = warns[i], idx = i } end
        -- anciens ordres de mission et PV d'incident : en lecture, sous les remarques
        local anc = {}
        for _, o in ipairs(istable(data.orders) and data.orders or {}) do
            anc[#anc + 1] = { date = o.date, by = o.by, text = (US and "Order : " or "Befehl : ") .. WW2_SB.Clean(o.subject, ""), body = o.body, titre = "Ordre de mission" }
        end
        for _, r in ipairs(istable(data.incidents) and data.incidents or {}) do
            anc[#anc + 1] = { date = r.date, by = r.by, text = (US and "Incident : " or "Meldung : ") .. WW2_SB.Clean(r.title, ""), body = r.body or r.text, titre = "PV d'incident" }
        end
        if #items == 0 and #anc == 0 then Mention(s, US and "None." or "Keine.", "PM_MachineP", INK_PALE, 6) end
        for _, it in ipairs(items) do
            local wrec, wi = it.w, it.idx
            local avert = wrec.kind == nil or wrec.kind == "warning"
            local void = istable(wrec.voided) and wrec.voided or nil
            local b = vgui.Create("DButton", s); b:SetText(""); b:Dock(TOP); b:SetTall(void and 58 or 46); b:DockMargin(0, 2, 0, 0)
            local txt = WW2_SB.Clean(wrec.text, "")
            b.Paint = function(self, w, hh)
                if self:IsHovered() then surface.SetDrawColor(120, 90, 40, 22); surface.DrawRect(0, 0, w, hh) end
                local tete = DateCourte(wrec.date) .. "  ·  " .. WW2_SB.Clean(wrec.by, "?") .. (avert and ("  ·  " .. K.Tr("AVERTISSEMENT")) or "")
                draw.SimpleText(tete, F_FR, 0, 3, avert and INK_ROUGE or INK_FR)
                local wl = R.Wrap(txt, "PM_Main", w - 60)
                local ligne = (wl[1] or "") .. (#wl > 1 and " …" or "")
                draw.SimpleText(ligne, "PM_Main", 0, 17, void and INK_PALE or INK_BLEU)
                if void then
                    surface.SetFont("PM_Main"); local tw = surface.GetTextSize(ligne)
                    surface.SetDrawColor(INK_ROUGE.r, INK_ROUGE.g, INK_ROUGE.b, 185); surface.DrawRect(0, 30, math.min(tw, w - 60), 1)
                    draw.SimpleText(K.Tr("ANNULÉ par ") .. WW2_SB.Clean(void.by, "?") .. "  ·  " .. DateCourte(void.date), F_FR, 0, 42, INK_ROUGE)
                end
                surface.SetDrawColor(INK.r, INK.g, INK.b, 70); surface.DrawRect(0, hh - 1, w, 1)
                return true
            end
            b.DoClick = function()
                L.Sound("click")
                WW2_SB.DetailPopup(avert and "Avertissement" or "Remarque", WW2_SB.Clean(wrec.by, "?") .. "  ·  " .. WW2_SB.Clean(wrec.date, ""), txt, "warn:" .. wi)
            end
            local efface = isStaff or (wrec.bySid and wrec.bySid == mySid) or (P.canLock and (tonumber(wrec.byRank) or -1) >= 0)
            if efface and IsValid(target) then
                local function send(dur)
                    net.Start("WW2_Remark_Erase"); net.WriteEntity(target); net.WriteUInt(wi, 8); net.WriteBool(dur); net.SendToServer()
                end
                local raye
                if not void then
                    raye = K.Croix(L, b, "prohibit", "Annuler : la remarque reste, barrée", L.Alpha(ENCRES.encreDouce, 200), ENCRES.sepia)
                    raye.DoClick = function() send(false) end
                end
                local del = K.Croix(L, b, "x", "Supprimer définitivement (contenu sans valeur RP)", L.Alpha(ENCRES.rouge, 200), ENCRES.rouge)
                del.DoClick = function() send(true) end
                b.PerformLayout = function(_, w)
                    if IsValid(raye) then raye:SetPos(w - 52, 8) end
                    del:SetPos(w - 26, 8)
                end
            end
        end
        for _, a in ipairs(anc) do
            local b = vgui.Create("DButton", s); b:SetText(""); b:Dock(TOP); b:SetTall(40); b:DockMargin(0, 2, 0, 0)
            b.Paint = function(self, w, hh)
                if self:IsHovered() then surface.SetDrawColor(120, 90, 40, 22); surface.DrawRect(0, 0, w, hh) end
                draw.SimpleText(DateCourte(a.date) .. "  ·  " .. WW2_SB.Clean(a.by, "?"), F_FR, 0, 3, INK_FR)
                local wl = R.Wrap(a.text, "PM_MachineP", w - 8)
                draw.SimpleText((wl[1] or "") .. (#wl > 1 and " …" or ""), "PM_MachineP", 0, 18, INK)
                surface.SetDrawColor(INK.r, INK.g, INK.b, 70); surface.DrawRect(0, hh - 1, w, 1)
                return true
            end
            b.DoClick = function() L.Sound("click"); WW2_SB.DetailPopup(a.titre, WW2_SB.Clean(a.by, "?") .. "  ·  " .. WW2_SB.Clean(a.date, ""), WW2_SB.Clean(a.body, a.text)) end
        end
    end

    local BUILD = {
        { IdentiteGauche, IdentiteDroite },
        { ServiceGauche, ServiceDroite },
        { ControlesGauche, ControlesDroite },
    }

    ------------------------------------------------------------------
    -- Rangée de boutons
    ------------------------------------------------------------------
    local barre = vgui.Create("Panel", frame)
    barre:SetPos(0, HAUT + PH + 30); barre:SetSize(W, BARRE); barre.Paint = nil
    local tabs, actions = {}, {}

    local function Aller(n)
        if FlushSave then FlushSave(true) end
        editFields = {}
        onglet = math.Clamp(n, 1, 3)
        WW2_SB._lastSheet = { ent = target, sheet = onglet, t = CurTime() }
        local pg = PAGES[onglet]
        for i = 1, 2 do
            BUILD[onglet][i](hotes[i])
            WW2_SB.MakeSigDropLayer(hotes[i], i == 1 and pg.g or pg.d, data, P, target, i == 1 and pg.gAlias or pg.dAlias)
        end
        for i, t in ipairs(tabs) do t:SetVariant(i == onglet and "primary" or "secondary") end
    end

    for i, nom in ipairs(ONGLETS) do
        local b = vgui.Create("LimuleUIButton", barre)
        b:SetLabel(nom)
        b.DoClick = function() if onglet ~= i then surface.PlaySound("physics/cardboard/cardboard_box_impact_soft" .. math.random(1, 3) .. ".wav"); Aller(i) end end
        b.noClickSound = true
        tabs[i] = b
    end

    local function Action(label, fn, genre)
        local b = vgui.Create("LimuleUIButton", barre)
        b:SetLabel(label)
        b:SetVariant(genre == "primary" and "primary" or "secondary")
        if genre == "danger" then K.BoutonRouge(L, b) end
        b.DoClick = fn
        actions[#actions + 1] = b
        return b
    end
    local function allerControles() if IsValid(frame) then Aller(3) end end

    if isOwner then
        Action("Changer de personnage", function() WW2_SB.OuvrirPersos() end)
        if istable(P.held) and #P.held > 0 then
            Action("Papiers gardés (" .. #P.held .. ")", function() OuvrirGardes(P.held) end)
        end
    elseif IsValid(target) then
        local av = WW2_SB.AvailableStamps(lp, target)
        if P.canUseTampon or (P.canStampSig and P.mySig) or #av > 0 then
            Action("Tamponner", function() OuvrirTampons(target, P, side, allerControles) end, "primary")
        end
        Action("Inscrire une remarque", function()
            if P.canWarn then
                Choix("Inscrire une remarque", data.displayName, "note-pencil", {
                    { label = "Remarque", fn = function() WW2_SB.OpenNoteDialog(target) end },
                    { label = "Avertissement officiel", fn = function() WW2_SB.OpenWarnDialog(target) end },
                })
            else
                WW2_SB.OpenNoteDialog(target)
            end
        end)
        if P.canLock then
            if istable(data.official) then
                Action("Lever la validation", function()
                    L.Confirm({ title = K.Tr("Lever la validation ?"), text = K.Tr("Le titulaire pourra de nouveau modifier son identité."),
                        confirm = K.Tr("Lever"), onConfirm = function()
                            net.Start("WW2_Soldbuch_Official"); net.WriteEntity(target); net.WriteBool(false); net.SendToServer() end })
                end)
            else
                Action("Valider les papiers", function()
                    L.Confirm({ title = K.Tr("Valider ces papiers ?"), text = K.Tr("Son identité et son signalement seront figés : lui ne pourra plus les modifier."),
                        confirm = K.Tr("Valider"), onConfirm = function()
                            net.Start("WW2_Soldbuch_Official"); net.WriteEntity(target); net.WriteBool(true); net.SendToServer() end })
                end)
            end
        end
        if P.heldByMe then
            Action("Rendre", function()
                net.Start("WW2_SB_Rendre"); net.WriteEntity(target); net.SendToServer()
                if IsValid(frame) then frame.Fermer() end
            end, "primary")
        elseif P.canKeep then
            Action("Garder les papiers", function()
                L.Confirm({ kind = "danger", title = K.Tr("Garder ses papiers ?"),
                    text = K.Tr("Il ne les aura plus sur lui jusqu'à ce que tu les rendes (à côté de lui)."), confirm = K.Tr("Garder"),
                    onConfirm = function() net.Start("WW2_SB_Garder"); net.WriteEntity(target); net.SendToServer() end })
            end, "danger")
        end
        if P.canAward or P.canRemoveMedal or isStaff then
            Action("Décorer", function() net.Start("WW2_Medal_OpenStaff_Req"); net.WriteEntity(target); net.SendToServer() end)
        end
        if P.canFitness then
            Action("Visite médicale", function()
                local exam = istable(data.medicalExam) and data.medicalExam or nil
                WW2_SB.OpenMedicalForm(target, { scores = exam and exam.scores or nil, vaccins = data.vaccinations })
            end)
        end
        local fs, gs = P.formationSpecs or {}, P.gradeSpecs or {}
        if next(fs) or next(gs) then
            Action("Formation", function()
                if next(fs) and next(gs) then
                    Choix("Formation", data.displayName, "graduation-cap", {
                        { label = "Spécialité", fn = function() WW2_SB.OpenFormationValidate(target, fs) end },
                        { label = "Grade", fn = function() WW2_SB.OpenGradeValidate(target, gs) end },
                    })
                elseif next(fs) then WW2_SB.OpenFormationValidate(target, fs)
                else WW2_SB.OpenGradeValidate(target, gs) end
            end)
        end
    end
    Action("Fermer", function() if IsValid(frame) then frame.Fermer() end end)

    -- Une rangée (onglets | actions) quand tout tient sous le livret ; sinon les onglets dessus et les actions
    -- en dessous, sur autant de rangées qu'il faut (staff, officier médecin…) : la fenêtre grandit d'autant.
    barre.PerformLayout = function(self, w, h)
        local gap, sep = 8, 22
        local function largeur(liste)
            local t = 0
            for _, b in ipairs(liste) do t = t + b:GetWide() + gap end
            return math.max(0, t - gap)
        end
        local bh = tabs[1] and tabs[1]:GetTall() or 36
        local lt, la = largeur(tabs), largeur(actions)
        local rangees
        if lt + sep + la <= w then
            rangees = nil
        else
            rangees = { {} }
            local cur = 0
            for _, b in ipairs(actions) do
                local r = rangees[#rangees]
                if #r > 0 and cur + gap + b:GetWide() > w then r = {}; rangees[#rangees + 1] = r; cur = 0 end
                cur = cur + (#r > 0 and gap or 0) + b:GetWide()
                r[#r + 1] = b
            end
        end
        local hv = BARRE + (rangees and #rangees * (bh + 8) or 0)
        if h ~= hv then
            self:SetTall(hv)
            frame:SetTall(HAUT + PH + 30 + hv)
            frame:SetY(math.max(8, math.floor((ScrH() - frame:GetTall()) / 2)))
            return
        end
        local function poser(liste, x, y)
            for _, b in ipairs(liste) do b:SetPos(x, y); x = x + b:GetWide() + gap end
            return x
        end
        local y = math.floor((BARRE - bh) / 2)
        if rangees then
            self.sepX = nil
            poser(tabs, math.floor(w / 2 - lt / 2), y)
            for k, r in ipairs(rangees) do poser(r, math.floor(w / 2 - largeur(r) / 2), y + k * (bh + 8)) end
        else
            local x = poser(tabs, math.floor(w / 2 - (lt + sep + la) / 2), y)
            self.sepX = x - gap + sep / 2
            poser(actions, x - gap + sep, y)
        end
    end
    barre.Paint = function(self, w, h)
        if self.sepX then surface.SetDrawColor(255, 255, 255, 46); surface.DrawRect(self.sepX, 10, 1, h - 20) end
    end

    ------------------------------------------------------------------
    -- Fermeture, mises à jour en direct, ouverture sur le bon onglet
    ------------------------------------------------------------------
    frame.OnRemove = function(self)
        if FlushSave then FlushSave(true) end
        if not self.sansSon then L.Sound("close") end
        WW2_SB.UnregisterClosable(self)
        if not self.sbRebuild then
            hook.Remove("StartChat", "SB_FrameChat"); hook.Remove("FinishChat", "SB_FrameChat")
            WW2_SB._carry = nil; WW2_SB._openCtx = nil
            if WW2_SB._view and WW2_SB._view.ent == target then WW2_SB._view = nil end
            if isfunction(SB_NotifyBookClosed) then SB_NotifyBookClosed() end
            net.Start("WW2_SB_CloseView"); net.SendToServer()
        end
        if WW2_SB_FRAME == self then WW2_SB_FRAME = nil end
    end

    WW2_SB._view = {
        ent = target, data = data, perms = P,
        redraw = function(full) if IsValid(frame) and full then Aller(onglet) end end,
        aller = function(n) if IsValid(frame) then Aller(n) end end,
    }
    local ls = WW2_SB._lastSheet
    local reprise = istable(ls) and ls.ent == target and ls.sheet and (CurTime() - (ls.t or 0)) < 5
    Aller(reprise and ls.sheet or (isOwner and 1 or 3))
end

net.Receive("WW2_Soldbuch_Open", function()
    local target = net.ReadEntity()
    local model  = net.ReadString()
    local data   = net.ReadTable()
    OuvrirLivret(target, model, data)
end)

-- L'échelle de l'interface a changé : le livret ouvert se refait sur le même onglet.
function WW2_SB.RefaireLivret()
    local d = WW2_SB._dernierLivret
    if not (IsValid(WW2_SB_FRAME) and d) then return end
    if istable(WW2_SB._lastSheet) then WW2_SB._lastSheet.t = CurTime() end
    OuvrirLivret(d.target, d.model, d.data)
end

-- Aller à un onglet du livret ouvert (scripts, captures) : ww2_sb_feuillet <1-3>
concommand.Add("ww2_sb_feuillet", function(_, _, args)
    local v = WW2_SB._view
    if v and v.aller then v.aller(tonumber(args[1]) or 1) end
end)
net.Receive("lbdh_sb_feuillet", function()
    local v = WW2_SB._view
    if v and v.aller then v.aller(net.ReadUInt(8)) end
end)

----------------------------------------------------------------------
-- Demande de contrôle (chez la cible) et refus (chez la police militaire, qui peut forcer)
----------------------------------------------------------------------
local function Question(titre, sous, oui, non, surOui, surNon, icone, danger)
    local UI = K.UIv3()
    if not UI then K.SansLib(); if surNon then surNon() end return nil end
    local S = UI.S
    local f = K.Fenetre(UI, { W = S(420), H = S(68) + S(38) + S(18), prio = 0, sansClicDroit = true,
        icone = icone or "identification-card", titre = titre, aide = sous })
    local pad = f.pad
    local bw = math.floor((f.W - 2 * pad - S(10)) / 2)
    local repondu = false
    local ok = vgui.Create("LimuleUIButton", f)
    ok:SetVariant("primary"); ok:SetLabel(oui)
    if danger then K.BoutonRouge(UI, ok) end
    ok:SetPos(pad, S(68)); ok:SetSize(bw, S(38))
    ok.DoClick = function() repondu = true; f.Fermer(true); if surOui then surOui() end end
    local ko = vgui.Create("LimuleUIButton", f)
    ko:SetLabel(non); ko:SetPos(pad + bw + S(10), S(68)); ko:SetSize(bw, S(38))
    ko.DoClick = function() repondu = true; f.Fermer(true); if surNon then surNon() end end
    local base = f.OnRemove
    f.OnRemove = function(s) if base then base(s) end if not repondu and surNon then surNon() end end
    return f
end

net.Receive("SB_Control_Ask", function()
    local viewer = net.ReadEntity()
    local isFeld = net.ReadBool()
    local police = (IsValid(viewer) and WW2_SB.Side(viewer) == "us") and "La Military Police" or "La Feldgendarmerie"
    local qui = isFeld and police or (IsValid(viewer) and viewer:Nick() or "Quelqu'un")
    local fait = false
    local function repondre(b)
        if fait then return end
        fait = true
        net.Start("SB_Control_Answer"); net.WriteBool(b); net.SendToServer()
    end
    local f = Question(qui, "te demande tes papiers.", "Montrer", "Refuser", function() repondre(true) end, function() repondre(false) end)
    timer.Simple(20, function() if IsValid(f) then f.Fermer(true) end repondre(false) end)
end)

net.Receive("SB_Control_Refused", function()
    local target = net.ReadEntity()
    if not IsValid(target) then return end
    Question("Refus de montrer ses papiers", "Forcer le contrôle (" .. (WW2_SB.Side(LocalPlayer()) == "us" and "Military Police" or "Feldgendarmerie") .. ") ?",
        "Forcer", "Laisser", function() net.Start("SB_Control_Force"); net.WriteEntity(target); net.SendToServer() end, nil, "warning", true)
end)

-- Aperçu hors serveur (scénarios de l'aperçu sans GMod)
WW2_SB._apercu = WW2_SB._apercu or {}
WW2_SB._apercu.livret = OuvrirLivret
WW2_SB._apercu.gardes = OuvrirGardes

