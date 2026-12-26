-- oink.industries
-- lua source: addons/limule_kits/lua/limkits/client/cl_menu_v3.lua
--[[ limule_kits : armurerie, fenêtre principale « Choisir son équipement » (style LBDH : or, Manrope, Phosphor).
     Refaite le 10/11 avec les composants de LimuleLib v3 seulement (sa demande : « il faut les refaire avec la lib
     v3, pas simplement les convertir »), disposition validée le 08/11 inchangée :
       - toute la fenêtre est une scène 3D sur fond uni : le soldat à gauche, l'arme choisie en main
         (cl_menu_v3_scene.lua) ;
       - en-tête posé sur la scène : icône dans un rond, « Choisir son équipement », croix (LimuleUIIconButton) ;
       - à droite, dans un LimuleUIScroll : quatre cartes (arme principale, secondaire, équipements A et B) avec
         l'image de l'arme et un LimuleUIButton « Choisir », puis côte à côte le fourni d'office et le poids ;
       - juste dessous, le bouton « Maintenir pour valider » : un LimuleUIButton tenu 1,5 s.
     Cartes, blocs et jauge sont dessinés par UI.RoundRect, UI.Pill, UI.DrawIcon, UI.Text et UI.TextMid ; couleurs
     lues dans UI.Colors au dessin, tailles en UI.S, polices en UI.Font aux tailles sûres (13, 14, 20, 24), icônes
     en 16 ou 18. Plus de flou, de halo ni de matériau du jeu, plus de découpe à la main, plus d'ancien menu.
     Le choix d'une arme pour un emplacement est dans cl_menu_v3_choix.lua.
     Côté serveur : même message LimKits_SelectLoadout, même table, mêmes contrôles ; depuis le 11/11 le serveur
     répond (LimKits_LoadoutResult) et le bouton de validation attend cette réponse.
     Échap (hook OnPauseMenuShow, posé à l'ouverture et retiré à la fermeture), la croix ou la mort ferment le
     menu ; une fenêtre de choix ou une question ouverte se ferme d'abord.
     Tout est en px 1080p (Limule.UI.S) : suit limule_ui_scale ; trop haut pour l'écran, la colonne de droite
     se resserre puis défile. ]]

LimKits = LimKits or {}
LimKits.V3 = LimKits.V3 or {}
local V = LimKits.V3

local function S(v) return Limule.UI.S(v) end

--[[ La version anglaise (lbdh_langue) traduit un texte au moment où il est dessiné, par son texte français entier.
     Un texte replié en lignes, coupé, ou donné à une fenêtre ou à une notification de la lib lui échappe : on le
     traduit ici avant. ]]
function V.Tr(texte)
    local Lg = LBDH_Langue
    if Lg and Lg.T then return Lg.T(texte) end
    return texte
end
local Tr = V.Tr

-- === Emplacements ==============================================================
-- Identifiants inchangés (ceux du serveur) ; libellés en casse normale.

V.ORDER = { "primary", "secondary", "equip1", "equip2" }
V.SLOTS = {
    primary   = { label = "Arme principale", dans = "arme principale", cat = "primary", icon = "crosshair" },
    secondary = { label = "Arme secondaire", dans = "arme secondaire", cat = "secondary", icon = "crosshair" },
    equip1    = { label = "Équipement A", dans = "équipement A", cat = "equipment", icon = "package" },
    equip2    = { label = "Équipement B", dans = "équipement B", cat = "equipment", icon = "package" },
}

-- === Données d'une arme ========================================================

-- Armes fournies d'office absentes du catalogue par défaut (sh_config) : un nom lisible plutôt que la classe.
local NOMS = {
    wep_radio_usa_ww2 = "Radio",
    ["weapon-tel35-mine"] = "Tellermine 35",
    ["weapon-m1a1-mine"] = "Mine M1A1",
}

local infoCache, imgCache = {}, {}

--[[ Image de l'arme dans une zone large. Les icônes ARC9 (entities/<classe>.png) sont des silhouettes claires sur
     un carré de 256 px, l'arme couchée dans la bande du milieu : on met le carré à l'échelle de la LARGEUR
     (plafonné pour que la bande des pistolets, plus haute, reste dans la zone) ; les pixels transparents qui
     dépassent en haut et en bas ne se voient pas. col : teinte de la silhouette. ]]
function V.DrawImage(mat, x, y, w, h, col, alpha)
    local s = math.floor(math.min(w * 0.96, h * 2.2))
    surface.SetMaterial(mat)
    surface.SetDrawColor(col.r, col.g, col.b, alpha or 255)
    surface.DrawTexturedRect(math.floor(x + (w - s) / 2), math.floor(y + (h - s) / 2), s, s)
    draw.NoTexture()
end

-- Vidé à chaque ouverture : le catalogue peut changer en jeu (config « kits »).
function V.ResetCache()
    infoCache = {}
end

-- { name, desc, cat, weight } d'une classe. Hors catalogue : catégorie équipement, comme l'ancien menu.
function V.Info(class)
    local c = infoCache[class]
    if c then return c end
    local db = LimKits.Config and LimKits.Config.WeaponDatabase or {}
    local d = db[class]
    if d then
        c = {
            name = tostring(d.name or class),
            desc = tostring(d.description or d.desc or ""),
            cat = d.category or "equipment",
            weight = tonumber(d.weight) or 0,
        }
    else
        local name = NOMS[class]
        if not name then
            local stored = weapons.GetStored(class)
            local pn = stored and stored.PrintName
            if isstring(pn) and pn ~= "" then
                if string.sub(pn, 1, 1) == "#" then pn = language.GetPhrase(string.sub(pn, 2)) end
                name = pn
            end
        end
        c = { name = name or class, desc = "", cat = "equipment", weight = 0 }
    end
    infoCache[class] = c
    return c
end

-- Image de l'arme (icône d'apparition entities/<classe>.png), ou nil. Gardée pour toute la session.
function V.Image(class)
    local m = imgCache[class]
    if m ~= nil then return m or nil end
    m = false
    local path = "entities/" .. class .. ".png"
    if file.Exists("materials/" .. path, "GAME") then
        local mat = Material(path, "smooth mips")
        if mat and not mat:IsError() then m = mat end
    end
    imgCache[class] = m
    return m or nil
end

-- Icône Phosphor de repli, d'après la classe (pas d'image) ou la catégorie.
local MOTS = {
    { "ifak", "first-aid" }, { "medkit", "first-aid" }, { "bandage", "first-aid" }, { "medic", "first-aid" },
    { "wrench", "wrench" }, { "_tool", "wrench" }, { "mechanic", "wrench" },
    { "binocular", "binoculars" }, { "shovel", "shovel" }, { "ciga", "cigarette" }, { "radio", "radio" },
    { "ladder", "ladder" }, { "mine", "bomb" }, { "granat", "bomb" }, { "grenade", "bomb" },
    { "nightstick", "hand-fist" }, { "cuff", "hand-fist" }, { "leucht", "flashlight" }, { "pistolet_m8", "flashlight" },
    { "bazooka", "rocket" }, { "panzer", "rocket" }, { "flame", "fire-simple" }, { "flammen", "fire-simple" },
}
local iconCache = {}
function V.IconOf(class, cat)
    if not class then return cat == "equipment" and "package" or "crosshair" end
    local ic = iconCache[class]
    if ic then return ic end
    local low = string.lower(class)
    for _, m in ipairs(MOTS) do
        if string.find(low, m[1], 1, true) then ic = m[2] break end
    end
    ic = ic or ((cat or V.Info(class).cat) == "equipment" and "package" or "crosshair")
    iconCache[class] = ic
    return ic
end

-- === Dessins communs ===========================================================

-- Boîte bordée : un trait d'un pixel autour d'un fond, coins lissés par la lib.
function V.Carte(x, y, w, h, r, fond, bord)
    local UI = Limule.UI
    UI.RoundRect(x, y, w, h, r, bord)
    UI.RoundRect(x + 1, y + 1, w - 2, h - 2, math.max(r - 1, 0), fond)
end

-- Icône de 18 dans un rond : la place d'une image qui manque (emplacement vide, arme sans image, message).
function V.Pastille(cx, cy, icone, fond, col)
    local UI = Limule.UI
    local r = S(20)
    cx, cy = math.Round(cx), math.Round(cy)
    UI.RoundRect(cx - r, cy - r, r * 2, r * 2, r, fond)
    UI.DrawIcon(icone, cx, cy, 18, col)
end

-- Bord en tirets d'un pixel (tirets de 4 px, espaces de 3 px, en px 1080p) ; les coins restent ouverts, comme
-- un espace entre deux tirets.
function V.Dashed(x, y, w, h, col)
    local UI = Limule.UI
    local d, g, r = math.max(2, S(4)), math.max(2, S(3)), math.max(2, S(4))
    for i = x + r, x + w - r - 1, d + g do
        local l = math.min(d, x + w - r - i)
        UI.Rect(i, y, l, 1, col)
        UI.Rect(i, y + h - 1, l, 1, col)
    end
    for j = y + r, y + h - r - 1, d + g do
        local l = math.min(d, y + h - r - j)
        UI.Rect(x, j, 1, l, col)
        UI.Rect(x + w - 1, j, 1, l, col)
    end
end

-- === État du menu ================================================================

function V.Locked(st, class)
    if not (LimKits.Config and LimKits.Config.EnableLevelRestriction) then return false, 0 end
    local req = tonumber(LimKits:GetWeaponRequiredLevel(st.job, class)) or 0
    return st.level < req, req
end

-- Autre emplacement qui contient déjà cette classe, ou nil.
function V.DupSlot(st, slot, class)
    for _, other in ipairs(V.ORDER) do
        if other ~= slot and st.sel[other] == class then return other end
    end
end

-- Nom du poste sans le symbole de tête (✠, ✪ : Manrope ne les a pas).
function V.JobLabel(job)
    job = tostring(job or "")
    for _ = 1, 3 do
        local s = string.gsub(job, "^[\226-\239][\128-\191][\128-\191]%s*", "")
        if s == job then break end
        job = s
    end
    job = string.Trim(job)
    return job ~= "" and job or "Sans poste"
end

function V.NewState(ply)
    local st = { ver = 0 }
    st.job = LimKits.GetJobName(ply)
    st.level = tonumber(LimKits:GetPlayerLevel(ply)) or 0
    st.allowed = LimKits:GetAllowedWeapons(ply) or {}
    st.base = LimKits:GetJobBaseWeapons(ply) or {}
    st.any = next(st.allowed) ~= nil

    --[[ Config des kits jamais reçue : la liste ne montre que les valeurs par défaut du .lua. Depuis le 11/11 les
         kits sont réglés dans le menu de LimuleLib v3 (config « limkits », shared/sh_serverconfig.lua) : son
         onApply pose LimKits.ConfigRecue quand les valeurs du serveur arrivent (à l'entrée en jeu). ]]
    st.synced = LimKits.ConfigRecue == true

    -- Contenu de chaque catégorie, calculé une fois : libres (niveau requis, puis nom), puis verrouillées.
    st.lists = { primary = {}, secondary = {}, equipment = {} }
    for class in pairs(st.allowed) do
        local list = st.lists[V.Info(class).cat]  -- autre catégorie : ignorée, comme dans l'ancien menu
        if list then list[#list + 1] = class end
    end
    local function key(class)
        local locked, req = V.Locked(st, class)
        return locked and 1 or 0, req, string.lower(V.Info(class).name)
    end
    for _, list in pairs(st.lists) do
        table.sort(list, function(a, b)
            local la, ra, na = key(a)
            local lb, rb, nb = key(b)
            if la ~= lb then return la < lb end
            if ra ~= rb then return ra < rb end
            if na ~= nb then return na < nb end
            return a < b
        end)
    end

    --[[ Sélection gardée pour la session et pour le poste : le menu se rouvre sur le dernier choix (avant, il se
         rouvrait vide après une validation alors que le joueur portait son kit). Retirées : les armes qui ne sont
         plus autorisées, celles verrouillées par le niveau, les doublons et les clés inconnues. ]]
    local sel = LimKits.CurrentSelection
    if not istable(sel) or LimKits.CurrentSelectionJob ~= st.job then sel = {} end
    local clean, seen = {}, {}
    for _, slot in ipairs(V.ORDER) do
        local c = sel[slot]
        if isstring(c) and st.allowed[c] and not seen[c] and V.Info(c).cat == V.SLOTS[slot].cat
            and not V.Locked(st, c) then
            clean[slot] = c
            seen[c] = true
        end
    end
    st.sel = clean
    LimKits.CurrentSelection = clean
    LimKits.CurrentSelectionJob = st.job
    return st
end

function V.SetSlot(st, slot, class)
    st.sel[slot] = class
    st.ver = st.ver + 1
    st.montre = class -- la dernière arme choisie : c'est elle que le soldat prend en main
    st.eclat = { slot = slot, t = RealTime() }
    LimKits.CurrentSelection = st.sel
    local fr = LimKits.Frame
    if IsValid(fr) and IsValid(fr.soldat) then fr.soldat:Montrer(V.ArmeAMontrer(st)) end
end

-- Arme que le soldat tient : la dernière choisie si elle est encore dans un emplacement, sinon la principale,
-- la secondaire, puis les équipements. nil : les mains vides.
function V.ArmeAMontrer(st)
    local m = st.montre
    if m then
        for _, slot in ipairs(V.ORDER) do
            if st.sel[slot] == m then return m end
        end
    end
    return st.sel.primary or st.sel.secondary or st.sel.equip1 or st.sel.equip2
end

-- Vrai si aucun des quatre emplacements n'est rempli.
function V.Aucune(st)
    for _, slot in ipairs(V.ORDER) do
        if st.sel[slot] then return false end
    end
    return true
end

-- Poids total : les 4 emplacements + les armes fournies d'office (le serveur compte toutes les armes portées).
function V.Total(st)
    local t = 0
    for _, slot in ipairs(V.ORDER) do
        local c = st.sel[slot]
        if c then t = t + V.Info(c).weight end
    end
    for _, c in ipairs(st.base) do t = t + V.Info(c).weight end
    return t
end

-- Seuils de la section « Vitesse » de la config (sh_serverconfig.lua), mêmes formules que sv_speed.lua.
function V.Speed(total)
    local cfg = LimKits.Speed and LimKits.Speed.Config
    local th = cfg and cfg.WeightThresholds or {}
    local minSpeed = tonumber(th.MinSpeed) or 60
    local noJump = tonumber(th.NoJump) or 60
    local pct = math.max(100 - total, minSpeed)
    return pct, total <= noJump, minSpeed, noJump
end

-- === Envoi ==========================================================================

-- Notification de la lib (dessinée par-dessus le menu) ; attention = avertissement, sinon erreur. Elle joue son
-- propre son.
function V.Dire(texte, attention)
    local N, K = Limule.Notify, Limule.NOTIFY
    if N and N.Show and K then N.Show(Tr(texte), attention and K.WARN or K.ERROR, 4) end
end

--[[ Une armurerie assez près : le MÊME calcul que le serveur (sv_core IsNearArmory : origine de l'entité contre
     ply:GetPos(), DistToSqr < ArmoryMaxDistSq), avec 4 u de marge pour l'écart de prédiction. Pas de
     FindInSphere : il teste la boîte englobante, et laissait passer jusqu'à ~200 u d'origine, distance où le
     serveur jette la demande. Toute classe limkits_armory* compte (râteliers allemand et américain). ]]
function V.NearArmory(ply)
    local maxSq = LimKits.Config and LimKits.Config.ArmoryMaxDistSq or 22500
    local lim = (math.sqrt(maxSq) + 4) ^ 2
    local pos = ply:GetPos()
    for _, e in ipairs(ents.FindByClass("limkits_armory*")) do
        if IsValid(e) and e:GetPos():DistToSqr(pos) < lim then return true end
    end
    return false
end

-- Délai entre deux envois, le même que celui du serveur (sv_core.lua) : inutile de lui envoyer une demande
-- qu'il refuserait.
local DELAI_ENVOI = 2
local dernierEnvoi = -DELAI_ENVOI

-- Envoie la sélection. Renvoie true, ou false et la raison (le menu reste alors ouvert).
function V.Send(st)
    local ply = LocalPlayer()
    if not ply:Alive() then return false, "Tu dois être en vie pour prendre un équipement." end
    if not V.NearArmory(ply) then return false, "Trop loin de l'armurerie : rapproche-toi pour valider." end
    -- Délai d'envoi vérifié AVANT de fermer : avant, le menu se fermait sans rien envoyer.
    if CurTime() < dernierEnvoi + DELAI_ENVOI then
        return false, "Patiente un instant avant de reprendre un équipement."
    end
    dernierEnvoi = CurTime()
    local out = {}
    for _, slot in ipairs(V.ORDER) do
        if st.sel[slot] then out[slot] = st.sel[slot] end
    end
    net.Start("LimKits_SelectLoadout")
    net.WriteTable(out)
    net.WriteTable({})
    net.SendToServer()
    LimKits.CurrentSelection = st.sel
    LimKits.CurrentSelectionJob = st.job
    return true
end

-- === Carte d'emplacement ==============================================================
--[[ Une carte par emplacement, à droite de la scène. À gauche de la carte, le plateau (44 % de la largeur) avec
     l'image de l'arme ; à droite, le libellé, le nom en grand, la description et le poids. Vide : cadre en tirets,
     « Emplacement vide » et le bouton « Choisir » (LimuleUIButton primaire). Un clic n'importe où sur la carte
     ouvre le choix. ]]

local function slotCard(parent, st, slot)
    local UI = Limule.UI
    local def = V.SLOTS[slot]
    local sansImage = def.cat == "equipment" -- pas de rendu pour les équipements : texte seul
    local row = vgui.Create("DButton", parent)
    row:SetText("")
    row.slot = slot

    -- Catégorie vide pour ce poste : carte grisée, pas de choix. Sauf si la config manque ou si le poste n'a
    -- aucune arme : la fenêtre de choix explique alors pourquoi.
    local function rien()
        return #st.lists[def.cat] == 0 and st.synced and st.any
    end

    local choisir = vgui.Create("LimuleUIButton", row)
    choisir:SetVariant("primary")
    choisir:SetIcon("hand-grabbing")
    choisir:SetLabel("Choisir")
    choisir.DoClick = function() V.OpenPicker(st, slot) end
    row.choisir = choisir

    function row:Think()
        local off = rien()
        local show = not off and st.sel[slot] == nil
        if choisir:IsVisible() ~= show then choisir:SetVisible(show) end
        local cur = off and "arrow" or "hand"
        if self.curs ~= cur then self.curs = cur self:SetCursor(cur) end
    end

    -- Carte étroite (équipements A et B côte à côte) : plateau plus petit, bouton sous le texte.
    function row:Etroite() return self:GetWide() < S(620) end

    function row:PerformLayout(w, h)
        if self:Etroite() and not sansImage then
            local pw = math.floor(w * 0.36)
            local fLabel, fMain = UI.Font(13, 600), UI.Font(20, 600)
            local total = UI.LineH(fLabel) + S(4) + UI.LineH(fMain) + S(8) + choisir:GetTall()
            choisir:SetPos(pw + S(18), math.Round((h - total) / 2) + UI.LineH(fLabel) + S(4) + UI.LineH(fMain) + S(8))
        else
            choisir:SetPos(w - S(20) - choisir:GetWide(), math.Round((h - choisir:GetTall()) / 2))
        end
    end

    function row:DoClick()
        if rien() then return end
        V.OpenPicker(st, slot)
    end

    function row:Paint(w, h)
        local C = UI.Colors
        local off = rien()
        local class = st.sel[slot]
        local hot = not off and (self:IsHovered() or self:IsChildHovered())
        local hov = UI.Anim(self, "h", hot and 1 or 0, 18)
        local r = S(12)
        -- Éclat : l'Accent qui s'estompe en 0,7 s après un choix dans cet emplacement (V.SetSlot pose st.eclat).
        local eclat = 0
        if st.eclat and st.eclat.slot == slot then eclat = math.Clamp(1 - (RealTime() - st.eclat.t) / 0.7, 0, 1) end
        local bord = UI.LerpColor(UI.PC(self, "bd"), hov, C.Line, C.Line2)
        if eclat > 0 then bord = UI.LerpColor(UI.PC(self, "be"), eclat, bord, C.Accent) end
        V.Carte(0, 0, w, h, r, UI.LerpColor(UI.PC(self, "bg"), hov, C.Surface2, C.Surface3), bord)
        if eclat > 0.5 then UI.RoundRect(1, 1, w - 2, h - 2, r - 1, UI.Alpha(C.Accent, 255 * (eclat - 0.5) * 2)) end

        -- Plateau : 44 % de la carte, fond plus sombre, coins arrondis du côté du bord de la carte.
        local etroite = self:Etroite()
        local pw = sansImage and 0 or math.floor(w * (etroite and 0.36 or 0.44))
        if not sansImage then
            local couleur = class and V.ImageCouleur(class)
            local fond = couleur and C.Surface1 or UI.LerpColor(UI.PC(self, "p"), hov, C.Surface1, C.Surface2)
            UI.RoundRectEx(1, 1, pw - 1, h - 2, r - 1, fond, true, false, true, false)
            if class then
                -- L'image couleur de l'arme sur tout le plateau (elle glisse un peu au survol) ; sinon le modèle 3D,
                -- sinon la silhouette de l'arme, sinon une icône.
                local glisse = math.Round(S(6) * hov)
                if not V.DrawImageCouleur(glisse, 0, pw, h, class)
                    and not V.DrawArme3D(self, S(10), S(10), pw - S(20), h - S(20), class, 180 + hov * 14) then
                    local mat = V.Image(class)
                    if mat then
                        V.DrawImage(mat, S(10), S(10), pw - S(20), h - S(20), C.Text, 245)
                    else
                        V.Pastille(pw / 2, h / 2, V.IconOf(class, def.cat), C.Surface3, C.Text2)
                    end
                end
            else
                V.Dashed(S(14), S(14), pw - S(28), h - S(28), off and C.Line or C.Line2)
                V.Pastille(pw / 2, h / 2, def.icon, off and C.Surface2 or C.Surface3, off and C.Line2 or C.Text2)
            end
        end

        local x = sansImage and S(20) or (pw + (etroite and S(18) or S(22)))
        local fLabel = UI.Font(13, 600)
        local right = w - S(20)

        if class then
            local info = V.Info(class)
            UI.DrawIcon("caret-right", w - S(20) - S(9), math.Round(h / 2), 18, C.Text3)
            right = w - S(20) - S(18) - S(16)
            local fName, fDesc, fW = UI.Font(20, 700), UI.Font(13, 500), UI.Font(13, 600)
            local lh1, lh2, lh3 = UI.LineH(fLabel), UI.LineH(fName), UI.LineH(fDesc)
            local desc = Tr(info.desc)
            local nomLignes = UI.Wrap(Tr(info.name), fName, right - x)
            if #nomLignes > 2 then nomLignes = { nomLignes[1], UI.Ellipsis(table.concat(nomLignes, " ", 2), fName, right - x) } end
            local total = lh1 + S(2) + lh2 * #nomLignes + (desc ~= "" and (S(4) + lh3) or 0) + S(6) + lh3
            local y = math.Round((h - total) / 2)
            UI.Text(def.label, fLabel, x, y, C.Text3)
            y = y + lh1 + S(2)
            for _, l in ipairs(nomLignes) do
                UI.Text(l, fName, x, y, C.Text)
                y = y + lh2
            end
            if desc ~= "" then
                y = y + S(4)
                UI.DrawFit(self, desc, fDesc, x, y, right - x, C.Text2)
                y = y + lh3
            end
            y = y + S(6)
            UI.Text("Poids", fDesc, x, y, C.Text2)
            UI.Text(info.weight .. " kg", fW, x + UI.TextW("Poids", fDesc) + S(6), y, C.Text)
        else
            local fMain = off and UI.Font(14, 500) or UI.Font(20, 600)
            local txt = Tr(off and "Rien de ce type pour ton poste" or "Emplacement vide")
            if not off and (not etroite or sansImage) then right = w - S(20) - choisir:GetWide() - S(16) end
            local lh1, lh2 = UI.LineH(fLabel), UI.LineH(fMain)
            local lignes = UI.Wrap(txt, fMain, right - x)
            if #lignes > 2 then lignes = { lignes[1], UI.Ellipsis(table.concat(lignes, " ", 2), fMain, right - x) } end
            local bas = (etroite and not sansImage and not off) and (S(8) + choisir:GetTall()) or 0
            local total = lh1 + S(4) + lh2 * #lignes + bas
            local y = math.Round((h - total) / 2)
            UI.Text(def.label, fLabel, x, y, C.Text3)
            y = y + lh1 + S(4)
            for _, l in ipairs(lignes) do
                UI.Text(l, fMain, x, y, C.Text3)
                y = y + lh2
            end
        end
        return true
    end

    return row
end

-- === Bloc « Fourni d'office » ===========================================================

local function infoBlock(parent, st)
    local UI = Limule.UI
    local p = vgui.Create("Panel", parent)
    p:SetMouseInputEnabled(true)
    function p:Paint(w, h)
        local C = UI.Colors
        V.Carte(0, 0, w, h, S(12), C.Surface2, C.Line)
        local pad = S(18)
        UI.DrawIcon("info", pad + S(8), S(24), 18, C.Info, "fill")
        UI.TextMid("Fourni d'office", UI.Font(14, 700), pad + S(16) + S(8), S(24), C.Text)

        -- Une rangée de pastilles (une par pièce fournie) ; ce qui ne tient pas devient « +N ».
        local f = UI.Font(13, 600)
        local ph, gap, px = S(26), S(6), S(11)
        local y = S(46)
        local x = pad
        local noms = {}
        for _, c in ipairs(st.base) do noms[#noms + 1] = Tr(V.Info(c).name) end
        if #noms == 0 then
            UI.TextMid("Rien en plus de ton choix", f, pad, y + ph / 2, C.Text3)
            return
        end
        local plusW = UI.TextW("+" .. #noms, f) + px * 2
        local maxX = w - pad
        for i, nom in ipairs(noms) do
            local pw = UI.TextW(nom, f) + px * 2
            local reste = #noms - i
            local place = x + pw + (reste > 0 and (gap + plusW) or 0)
            if place > maxX then
                UI.Pill(x, y, plusW, ph, C.Surface1)
                UI.TextMid("+" .. (reste + 1), f, x + plusW / 2, y + ph / 2, C.Text3, TEXT_ALIGN_CENTER)
                break
            end
            UI.Pill(x, y, pw, ph, C.Surface1)
            UI.TextMid(nom, f, x + pw / 2, y + ph / 2, C.Text2, TEXT_ALIGN_CENTER)
            x = x + pw + gap
        end
    end
    return p
end

-- === Bloc « Poids total » ================================================================

local function weightBlock(parent, st)
    local UI = Limule.UI
    local p = vgui.Create("Panel", parent)
    p:SetMouseInputEnabled(true)
    function p:Paint(w, h)
        local C = UI.Colors
        V.Carte(0, 0, w, h, S(12), C.Surface2, C.Line)
        local total = V.Total(st)
        local pct, canJump, minSpeed, noJump = V.Speed(total)

        UI.DrawIcon("scales", S(18) + S(8), S(24), 16, C.Text2)
        UI.TextMid("Poids total", UI.Font(14, 700), S(18) + S(16) + S(8), S(24), C.Text)
        local fMax, fVal = UI.Font(14, 500), UI.Font(20, 700)
        local suffix = " / 100 kg"
        UI.TextMid(suffix, fMax, w - S(18), S(24), C.Text3, TEXT_ALIGN_RIGHT)
        UI.TextMid(tostring(total), fVal, w - S(18) - UI.TextW(suffix, fMax) - S(4), S(24), C.Text, TEXT_ALIGN_RIGHT)

        --[[ Jauge : or, puis orange au plancher de vitesse, puis rouge quand le saut est perdu. Pas C.Warn seul :
             lbdh_limule3 met l'accent en or (210,160,50), presque la même teinte que Warn (230,180,80). ]]
        local col, colTxt = C.Accent, C.Text3
        if not canJump then
            col, colTxt = C.Bad, C.Bad
        elseif total >= 100 - minSpeed then
            col = UI.Mix(C.Warn, C.Bad, 0.5)
        end
        local bx, by, bw, bh = S(18), S(46), w - S(36), S(6)
        UI.Pill(bx, by, bw, bh, C.Surface3)
        local ratio = UI.Anim(self, "ratio", math.Clamp(total / 100, 0, 1), 10)
        local fill = math.max(bh, math.Round(bw * ratio))
        if ratio > 0 then UI.Pill(bx, by, fill, bh, col) end
        -- Le repère au bout de la barre : un disque clair, détouré de la couleur du bloc.
        local cx, cy, cr, tour = bx + fill, by + bh / 2, S(8), S(3)
        UI.Pill(cx - cr - tour, cy - cr - tour, (cr + tour) * 2, (cr + tour) * 2, C.Surface2)
        UI.Pill(cx - cr, cy - cr, cr * 2, cr * 2, C.Text)

        -- Une ligne courte.
        local txt
        if not canJump then
            txt = "Vitesse " .. pct .. " % · saut impossible (plus de " .. noJump .. " kg)"
        else
            txt = "Vitesse " .. pct .. " % · pas de saut au-dessus de " .. noJump .. " kg"
        end
        UI.DrawFit(self, Tr(txt), UI.Font(13, 500), S(18), S(58), w - S(36), colTxt)
    end
    return p
end

-- === Bouton de validation ===============================================================
--[[ Sous la colonne des cartes, de sa largeur : un LimuleUIButton tenu 1,5 s (le fond, le survol, l'enfoncement,
     l'icône et le libellé sont ceux de la lib ; la progression est une teinte posée par-dessus, dans le masque
     arrondi de la lib). Sans aucune arme choisie, il devient « Rendre ton équipement » (variante neutre) et passe
     par une question en un clic (UI.Confirm « warn », sans case à cocher : retouche du 11/11).
     Depuis le 11/11, le menu attend la réponse du serveur (message LimKits_LoadoutResult, sv_core.lua) : le bouton
     passe en attente (SetBusy, « Envoi… ») ; accepté, il se ferme ; refusé, il reste ouvert, le bouton se libère et
     la raison s'affiche (notification du serveur, ou une notification d'erreur ici si le serveur n'a rien dit).
     Sans réponse au bout de DELAI_REPONSE secondes, le bouton se libère aussi. ]]

local DELAI_REPONSE = 5

-- Réponse du serveur à la dernière demande : remise au bouton qui l'attend (s'il est encore ouvert).
net.Receive("LimKits_LoadoutResult", function()
    local ok, dit = net.ReadBool(), net.ReadBool()
    local fr = LimKits.Frame
    local b = IsValid(fr) and fr.valider
    if IsValid(b) and b.Reponse then b:Reponse(ok, dit) end
end)

function V.BoutonValider(parent, st, fr)
    local UI = Limule.UI
    local b = vgui.Create("LimuleUIButton", parent)
    b.noClickSound = true -- pas un clic : un appui tenu (le son est celui de la validation)
    b.prog = 0
    function b:LabelFont() return UI.Font(14, 700) end

    --[[ Attente : SetBusy de la lib (icône qui tourne, « Envoi… »). La lib dessine alors le libellé en Text3, peu
         lisible sur l'or : le bouton passe en variante secondaire le temps de l'attente. SetBusy remet le bouton à
         la largeur de son libellé : on lui rend sa taille. ]]
    local function occupe(etat)
        if etat and b.Etat then b:Etat() end -- icône à jour avant de figer le bouton
        local w, h = b:GetSize()
        if etat then
            b.variantAvant = b.variantAvant or b.variant
            b:SetVariant("secondary")
        elseif b.variantAvant then
            b:SetVariant(b.variantAvant)
            b.variantAvant = nil
        end
        b:SetBusy(etat, "Envoi…")
        b:SetSize(w, h)
    end

    local function envoyer()
        local ok, why = V.Send(st)
        if ok then
            b.attente = RealTime() + DELAI_REPONSE
            b.lock, b.prog = true, 0
            occupe(true)
        else
            b.lock, b.prog = true, 0
            V.Dire(why)
        end
    end

    -- Le serveur a répondu. dit : sa notification a déjà donné la raison d'un refus.
    function b:Reponse(ok, dit)
        if not self.attente or self.done then return end
        self.attente = nil
        if ok then
            self.done = true
            occupe(false)
            UI.Sound("success")
            fr:Fermer(true, 0.35)
            return
        end
        occupe(false)
        self.lock, self.prog = true, 0
        if not dit then V.Dire("Ton équipement a été refusé par le serveur.") end
    end

    -- Le maintien est arrivé au bout : on envoie, ou on demande d'abord si rien n'est choisi.
    function b:Valider()
        if not V.Aucune(st) then return envoyer() end
        self.lock, self.prog = true, 0
        local noms = {}
        for _, c in ipairs(st.base) do noms[#noms + 1] = Tr(V.Info(c).name) end
        local texte
        if #noms > 0 then
            texte = Tr("Tu repartiras avec le fourni d'office seulement :") .. " " .. table.concat(noms, ", ") .. "."
        else
            texte = Tr("Tu repartiras les mains vides.")
        end
        UI.Confirm({
            kind = "warn",
            guard = false, -- un seul clic (retouche du 11/11) : pas de case « J'ai compris »
            title = Tr("Rendre ton équipement ?"),
            text = texte,
            confirm = Tr("Rendre"),
            cancel = Tr("Garder"),
            onConfirm = envoyer,
        })
    end

    -- Libellé, icône et variante suivent la sélection. SetLabel et SetIcon remettent le bouton à la largeur de
    -- son libellé : on lui rend sa taille.
    function b:Etat()
        if self:IsBusy() then return end -- en attente du serveur : libellé et variante de l'attente
        local etat = self.done and "fait" or (V.Aucune(st) and "rendre" or "valider")
        if etat == self.etat then return end
        self.etat = etat
        local w, h = self:GetSize()
        self:SetVariant(etat == "rendre" and "secondary" or "primary")
        self:SetIcon(etat == "rendre" and "arrow-u-up-left" or "check")
        self:SetLabel(etat == "fait" and "Équipement validé"
            or (etat == "rendre" and "Rendre ton équipement" or "Maintenir pour valider"))
        self:SetSize(w, h)
    end
    b:Etat()

    local classe = vgui.GetControlTable("LimuleUIButton")
    function b:Think()
        if classe and classe.Think then classe.Think(self) end
        self:Etat()
        if self.done then return end
        -- En attente du serveur : pas de nouveau maintien ; sans réponse à temps, le bouton se libère.
        if self.attente then
            if RealTime() > self.attente then
                self.attente = nil
                occupe(false)
                V.Dire("Pas de réponse du serveur : réessaie.")
            end
            self.prog = 0
            return
        end
        if self:IsDown() and not self.lock then
            self.prog = math.min(1, self.prog + FrameTime() / 1.5)
            if self.prog >= 1 then self:Valider() end
        else
            if not self:IsDown() then self.lock = nil end
            self.prog = math.max(0, self.prog - FrameTime() * 2)
        end
    end

    -- Relâcher avant la fin ne fait rien : seul le maintien valide.
    function b:DoClick() end

    function b:PaintOver(w, h)
        if self.prog <= 0 or self.done then return end
        local C = UI.Colors
        local teinte = self.etat == "rendre" and UI.Alpha(C.Text, 28) or UI.Alpha(C.OnAccent, 56)
        UI.MaskBegin(0, 0, w, h, UI.R())
        UI.Rect(0, 0, math.Round(w * self.prog), h, teinte)
        UI.MaskEnd()
    end

    return b
end

-- === Mise en page de la colonne de droite =================================================

--[[ Cartes de 136 px, resserrées jusqu'à 110 px si l'écran est trop bas ; au-delà, la colonne défile.
     Deux blocs côte à côte sous les cartes (fourni d'office, poids), puis le bouton de validation. ]]
function V.LayoutRight(st, sh)
    local L = st.L
    local infoH = S(84)
    local fixed = S(28) + S(12) + S(24) + S(28) + S(16) + infoH + S(16) + S(64)
    local R = S(136)
    local total = fixed + R * 3
    if total > sh then
        R = math.max(S(110), math.floor((sh - fixed) / 3))
        total = fixed + R * 3
    end
    L.infoH, L.R, L.total = infoH, R, total
end

-- === Fenêtre ======================================================================

--[[ Échap : le menu du jeu ne s'ouvre pas, l'armurerie se ferme. Si la fenêtre de choix ou la question de la lib
     est ouverte (UI.Dialog), c'est elle qui se ferme d'abord : le hook de la lib s'en charge et retient le menu du
     jeu, on ne touche à rien. Pendant le fondu de fermeture, Échap reste retenu. Posé à l'ouverture, retiré quand
     la fenêtre est détruite. ]]
local HOOK_ECHAP = "LimKits.Armurerie"
-- Rechargement à chaud : le hook permanent de la version d'avant (même événement, autre nom) ne doit pas rester.
hook.Remove("OnPauseMenuShow", "LimKits.ArmurerieV3")
local function Echap()
    local fr = LimKits.Frame
    if not (IsValid(fr) and fr.st) then
        hook.Remove("OnPauseMenuShow", HOOK_ECHAP)
        return
    end
    local UI = Limule and Limule.UI
    if UI and IsValid(UI.Dialog) then return end
    fr:Fermer()
    return false
end

function LimKits:OpenLoadoutMenuV3()
    local UI = LimKits.UIv3 and LimKits.UIv3()
    if not UI then return end
    if IsValid(LimKits.Frame) then LimKits.Frame:Remove() end
    if IsValid(V.Dlg) then V.Dlg:Remove() end
    V.ResetCache()

    local ply = LocalPlayer()
    local st = V.NewState(ply)
    st.L = {}

    local fr = vgui.Create("EditablePanel")
    fr:SetPos(0, 0)
    fr:SetSize(ScrW(), ScrH())
    fr:MakePopup()
    fr:SetAlpha(0)
    fr:AlphaTo(255, 0.15, 0)
    fr.st = st
    LimKits.Frame = fr
    hook.Add("OnPauseMenuShow", HOOK_ECHAP, Echap)
    UI.Sound("open")

    -- Fermeture : fondu court ; silent quand la validation a déjà joué son son.
    function fr:Fermer(silent, delay)
        if self.closing then return end
        self.closing = true
        if IsValid(V.Dlg) then V.Dlg:Remove() end
        if not silent then UI.Sound("close") end
        self:SetMouseInputEnabled(false)
        self:SetKeyboardInputEnabled(false)
        self:AlphaTo(0, 0.15, delay or 0, function() if IsValid(self) then self:Remove() end end)
    end
    function fr:Close() self:Fermer() end

    function fr:OnRemove()
        if IsValid(V.Dlg) then V.Dlg:Remove() end
        -- Une autre armurerie a pu s'ouvrir entre-temps (échelle changée) : c'est alors elle qui tient le hook.
        if LimKits.Frame == self or not IsValid(LimKits.Frame) then
            LimKits.Frame = nil
            hook.Remove("OnPauseMenuShow", HOOK_ECHAP)
        end
    end

    -- Mort pendant le choix : le serveur refuserait la validation sans rien dire.
    function fr:Think()
        if self.closing then return end
        if not IsValid(ply) or not ply:Alive() then self:Fermer() end
    end

    -- La scène 3D couvre tout l'écran, sous le reste (ZPos bas) : elle peint le fond et le soldat.
    local scene = V.ScenePanel(fr, ply, st, fr)
    scene:SetZPos(-10)
    fr.soldat = scene

    -- En-tête posé sur la scène : icône dans un rond, titre, croix. Pas de poste ni de niveau.
    local head = vgui.Create("Panel", fr)
    function head:Paint(w, h)
        local C = UI.Colors
        local r = S(22)
        local cy = math.Round(h / 2)
        UI.RoundRect(0, cy - r, r * 2, r * 2, r, UI.Mix(C.Surface2, C.Accent, 0.16))
        UI.DrawIcon("backpack", r, cy, 18, C.AccentText)
        UI.TextMid("Choisir son équipement", UI.Font(24, 700), r * 2 + S(14), cy, C.Text)
    end
    local close = vgui.Create("LimuleUIIconButton", fr)
    close:SetIcon("x", 18)
    close.DoClick = function() fr:Fermer() end

    -- Bandeau d'alerte si la config des kits n'est pas arrivée.
    local bandeau = vgui.Create("Panel", fr)
    bandeau:SetVisible(not st.synced)
    function bandeau:Paint(w, h)
        local C = UI.Colors
        UI.RoundRect(0, 0, w, h, S(10), UI.Mix(C.Bg, C.Bad, 0.18))
        UI.DrawIcon("warning", S(18), math.Round(h / 2), 18, C.Bad, "fill")
        UI.TextMidFit(self, Tr("Les kits du serveur ne sont pas arrivés : la liste peut être fausse. Referme et rouvre l'armurerie."),
            UI.Font(13, 600), S(38), h / 2, w - S(50), C.Text)
    end

    -- Colonne de droite : titres de section, quatre cartes, deux blocs, le bouton.
    local scroll = vgui.Create("LimuleUIScroll", fr)
    local content = vgui.Create("Panel", scroll)
    content:Dock(TOP)
    function content:Paint()
        local C = UI.Colors
        local f = UI.Font(13, 600)
        UI.Text("Armes", f, 0, S(3), C.Text3)
        if st.L.y2 then UI.Text("Équipement", f, 0, st.L.y2 + S(3), C.Text3) end
    end

    local rows = {}
    for _, slot in ipairs(V.ORDER) do rows[slot] = slotCard(content, st, slot) end
    local info = infoBlock(content, st)
    local weight = weightBlock(content, st)
    local valider = V.BoutonValider(content, st, fr)
    fr.rows, fr.valider = rows, valider

    function content:PerformLayout(w)
        local L = st.L
        local R = L.R or S(136)
        local y = S(28)
        rows.primary:SetPos(0, y) rows.primary:SetSize(w, R)
        y = y + R + S(12)
        rows.secondary:SetPos(0, y) rows.secondary:SetSize(w, R)
        y = y + R + S(24)
        L.y2 = y
        y = y + S(28)
        local half = math.floor((w - S(12)) / 2)
        rows.equip1:SetPos(0, y) rows.equip1:SetSize(half, R)
        rows.equip2:SetPos(w - half, y) rows.equip2:SetSize(half, R)
        y = y + R + S(16)
        local ih = L.infoH or S(84)
        info:SetPos(0, y) info:SetSize(half, ih)
        weight:SetPos(w - half, y) weight:SetSize(half, ih)
        y = y + ih + S(16)
        valider:SetPos(0, y) valider:SetSize(w, S(64))
    end

    function fr:PerformLayout(w, h)
        local gut = S(40)
        scene:SetPos(0, 0)
        scene:SetSize(w, h)

        head:SetPos(gut, S(28))
        head:SetSize(w - gut * 2 - S(56), S(56))
        close:SetSize(S(40), S(40))
        close:SetPos(w - gut - S(40), S(36))

        local top = S(104)
        if not st.synced then
            bandeau:SetPos(gut, top)
            bandeau:SetSize(w - gut * 2, S(40))
            top = top + S(40) + S(12)
        end

        -- Colonne de droite à 860/1920 (près du soldat, qui occupe la zone de gauche), centrée verticalement si
        -- la place le permet.
        local rx = math.Round(w * 860 / 1920)
        local rw = math.min(w - rx - gut, math.Round(w * 960 / 1920))
        local sh = h - gut - top
        V.LayoutRight(st, sh)
        local ch = math.min(sh, st.L.total)
        scroll:SetPos(rx, top + math.floor((sh - ch) / 2))
        scroll:SetSize(rw, ch)

        content:SetTall(st.L.total)
        content:InvalidateLayout()
        scroll:InvalidateLayout()
    end

    fr:InvalidateLayout(true)
    content:InvalidateLayout(true)

    return fr
end

-- Échelle ou thème de l'interface changés pendant le choix : on rouvre, la sélection est gardée.
local function Rouvrir()
    local fr = LimKits.Frame
    -- En attente de la réponse du serveur : rouvrir tout de suite créerait un bouton qui ne l'attend plus (réponse
    -- ignorée, menu laissé ouvert sur un kit pourtant donné). On rouvre une fois la réponse arrivée (ou le délai
    -- passé), si le menu est encore là ; s'il s'est fermé sur un succès, il n'y a rien à rouvrir.
    if IsValid(fr) and IsValid(fr.valider) and fr.valider.attente then
        timer.Create("LimKits.RouvrirApresReponse", 0.2, 0, function()
            if not (IsValid(fr) and LimKits.Frame == fr and not fr.closing) then
                timer.Remove("LimKits.RouvrirApresReponse")
                return
            end
            if IsValid(fr.valider) and fr.valider.attente then return end
            timer.Remove("LimKits.RouvrirApresReponse")
            LimKits:OpenLoadoutMenu()
        end)
        return
    end
    if IsValid(fr) and fr.st and not fr.closing then
        timer.Simple(0, function()
            if IsValid(LimKits.Frame) and LimKits.Frame == fr then LimKits:OpenLoadoutMenu() end
        end)
    end
end
hook.Add("Limule.UI.ScaleChanged", "LimKits.ArmurerieV3", Rouvrir)
hook.Add("Limule.UI.ThemeChanged", "LimKits.ArmurerieV3", Rouvrir)

