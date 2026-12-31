-- oink.industries
-- lua source: addons/lp_hud/lua/lp_hud/cl_chat_commandes.lua
--[[-------------------------------------------------------------------------
    LP HUD 2.3.16 (10/12) : suggestions de commandes dans le chat, comme Discord.
    - Taper « / » ou « ! » : liste des commandes disponibles au-dessus de la barre de saisie
      (nom, arguments, description en français, rangées par catégorie). La liste se filtre en tapant.
    - Flèches Haut / Bas : choisir ; Tab : compléter ; Entrée : compléter, ou envoyer si la commande
      est déjà écrite en entier ; clic : compléter. Une fois la commande écrite, son aide reste affichée.
    - Liste : Config.Chat.Commandes.Liste et alias ULX autorisés. Une commande DarkRP n'apparaît que si elle existe sur le serveur
      et que sa condition DarkRP est remplie pour ce joueur (même règle que le menu F1 d'origine : vert / rouge).
    - F1 ouvre le chat sur « / » (remplace le menu d'aide DarkRP).
    Affichage seulement : les commandes restent vérifiées par le serveur comme avant.
---------------------------------------------------------------------------]]

local H   = LPHud
local cfg = H.Config
local C   = cfg.Couleurs
local S   = H.S
local Chat = H.Chat
local CC  = cfg.Chat or {}
local CM  = CC.Commandes or {}
if CM.Actif == false then return end

local Cmd = {}
Chat.Cmd = Cmd

local P, L = {}, {}
local function polices()
    P.Nom     = H.Police("ChatCmdNom", 700, 13)
    P.Args    = H.Police("ChatCmdArgs", 500, 13)
    P.Desc    = H.Police("ChatCmdDesc", 500, 11)
    P.Section = H.Police("ChatCmdSection", 700, 10)
    for k, v in pairs(P) do L[k] = H.Hauteur(v) end
end
polices()
hook.Add("LPHud_Echelle", "LPHud.ChatCmd", polices)

local GRIS = { 155, 164, 185 }

---------------------------------------------------------------- commandes disponibles pour ce joueur
local function autorise(fn, ...)
    if not fn then return false end
    local ok, valeur = pcall(fn, ...)
    return ok and valeur == true
end

-- ULX enregistre aussi la commande inverse sous le même objet. Ne jamais
-- attribuer les alias de la commande principale au droit de son inverse.
local function ajouterULX(ply, liste)
    if not (ULib and ULib.ucl and ULib.cmds) then return end
    local vus, ajouts = {}, {}
    for _, c in ipairs(liste) do vus[string.lower(c.cmd)] = true end
    for cle, obj in pairs(ULib.cmds.translatedCmds or {}) do
        if obj.say_cmd and obj.cmd and cle == string.lower(obj.cmd) and autorise(ULib.ucl.query, ply, obj.cmd) then
            local alias = type(obj.say_cmd) == "table" and obj.say_cmd or { obj.say_cmd }
            local base = ULib.cmds.TranslateCommand
            local ok, args = pcall(base and base.getUsage, obj, ply)
            for _, nom in ipairs(alias) do
                if type(nom) == "string" and nom:match("^[/!]%S+$") and not vus[nom:lower()] then
                    vus[nom:lower()] = true
                    ajouts[#ajouts + 1] = { cmd = nom, args = ok and args or "",
                        desc = obj.helpStr or obj.cmd, cat = "ULX" }
                end
            end
        end
    end
    table.sort(ajouts, function(a, b) return a.cmd < b.cmd end)
    for _, c in ipairs(ajouts) do liste[#liste + 1] = c end
end

local function conditionOK(d, ply)
    if not d.condition then return true end
    local ok, v = pcall(d.condition, ply)
    return ok and v and true or false
end

function Cmd.Disponibles()
    local ply = LocalPlayer()
    local liste, connues = {}, {}
    if not IsValid(ply) then return liste end
    local drp = DarkRP and DarkRP.getChatCommand
    for _, e in ipairs(CM.Liste or {}) do
        local ok = true
        if e.acces then
            local droit = LPMod and LPMod.Acces and LPMod.Acces[e.acces]
            ok = droit and autorise(LPMod.Peut, ply, droit)
        elseif e.staff then
            ok = LPMod and autorise(LPMod.EstStaff, ply)
        end
        if ok and e.si and _G[e.si] == nil then ok = false end
        if ok and e.darkrp then
            connues[string.lower(e.darkrp)] = true
            local trouve, d = pcall(drp, e.darkrp)
            ok = trouve and type(d) == "table" and conditionOK(d, ply)
        end
        if ok then
            liste[#liste + 1] = { staff = e.staff, cmd = e[1], args = e[2] or "", desc = e[3] or "", cat = e[4] or "Commandes" }
        end
    end
    -- facultatif : autres commandes DarkRP (sans les « Devenir … » / « Acheter … » : le F4 s'en charge)
    if CM.AutresDarkRP and DarkRP and DarkRP.getSortedChatCommands then
        local pre = (GAMEMODE and GAMEMODE.Config and GAMEMODE.Config.chatCommandPrefix) or "/"
        local ok, toutes = pcall(DarkRP.getSortedChatCommands)
        for _, d in ipairs(ok and toutes or {}) do
            local n = string.lower(d.command or "")
            local desc = (DarkRP.getChatCommandDescription and DarkRP.getChatCommandDescription(n)) or d.description or ""
            if n ~= "" and not connues[n] and not string.find(desc, "^Become ") and not string.find(desc, "^Purchase ")
                and not string.find(desc, "^Buy ") and conditionOK(d, ply) then
                liste[#liste + 1] = { cmd = pre .. n, args = "", desc = desc, cat = "Autres" }
            end
        end
    end
    ajouterULX(ply, liste)
    return liste
end

---------------------------------------------------------------- filtre
local function sansPrefixe(c) return string.lower(string.sub(c, 2)) end

-- texte saisi → lignes à afficher, mode ("liste" | "aide" | nil)
function Cmd.Filtrer(dispo, texte)
    texte = texte or ""
    local premier = string.sub(texte, 1, 1)
    if premier ~= "/" and premier ~= "!" then return {}, nil end
    local esp = string.find(texte, " ", 1, true)
    local mot = string.lower(esp and string.sub(texte, 1, esp - 1) or texte)
    local q = sansPrefixe(mot)
    if esp then
        -- commande écrite : son aide reste affichée tant qu'on tape les arguments
        for _, c in ipairs(dispo) do
            if string.lower(c.cmd) == mot then return { c }, "aide" end
        end
        return {}, nil
    end
    local exact, debut, dedans, autres = {}, {}, {}, {}
    for _, c in ipairs(dispo) do
        local n = sansPrefixe(c.cmd)
        if string.sub(c.cmd, 1, 1) ~= premier then
            if string.find(n, q, 1, true) then autres[#autres + 1] = c end
        elseif n == q then exact[#exact + 1] = c
        elseif string.sub(n, 1, #q) == q then debut[#debut + 1] = c
        elseif string.find(n, q, 1, true) then dedans[#dedans + 1] = c end
    end
    for _, groupe in ipairs({ debut, dedans, autres }) do
        for _, c in ipairs(groupe) do exact[#exact + 1] = c end
    end
    return exact, (#exact > 0) and "liste" or nil
end

---------------------------------------------------------------- panneau des suggestions
-- p : carte du chat, e : champ de saisie, barre : barre de saisie, pad : marge intérieure
function Cmd.Attacher(p, e, barre, pad)
    local dispo, prochain, metier, groupe = {}, 0
    local s = vgui.Create("DPanel", p)
    s:SetVisible(false)
    s.lignes, s.mode, s.sel, s.haut = {}, nil, 1, 0
    p.commandes = s
    Cmd.panneau, Cmd.saisie, Cmd.completeA = s, e, nil
    local dernier

    local ligneH = function() return S(40) end
    local sectionH = function() return S(22) end
    local piedH = function() return S(22) end

    -- éléments dessinés : sections (quand rien n'est filtré) + commandes
    local function construire()
        local el, avec = {}, (s.mode == "liste") and (sansPrefixe(string.lower(e:GetValue() or "")) == "")
        local cat
        for i, c in ipairs(s.lignes) do
            if avec and c.cat ~= cat then cat = c.cat el[#el + 1] = { section = cat, h = sectionH() } end
            el[#el + 1] = { c = c, i = i, h = ligneH() }
        end
        s.elements, s.contenu = el, 0
        for _, x in ipairs(el) do s.contenu = s.contenu + x.h end
    end

    local function hauteurContenu()
        return s.contenu or 0
    end

    local function placer(limite, haut)
        local contenu = hauteurContenu()
        local maxH = (CM.Max or 6) * ligneH() + sectionH()
        local zone = math.min(contenu, maxH, math.max(1, limite - S(6) - (s.mode == "liste" and piedH() or S(6))))
        local h = S(6) + zone + (s.mode == "liste" and piedH() or S(6))
        s.zone = zone
        s:SetSize(p:GetWide() - pad * 2, h)
        s:SetPos(pad, haut)
    end

    -- garde l'élément choisi dans la zone visible
    local function suivreSelection()
        local y = 0
        for _, x in ipairs(s.elements or {}) do
            if x.i == s.sel then
                if y < s.haut then s.haut = y end
                if y + x.h > s.haut + s.zone then s.haut = y + x.h - s.zone end
                break
            end
            y = y + x.h
        end
        s.haut = math.Clamp(s.haut, 0, math.max(0, hauteurContenu() - s.zone))
    end

    -- Le parent reste actif même quand le panneau de suggestions est masqué.
    local limite, haut = S(300), S(50)
    local function maj(force)
        local v = (Chat.mode == "staff" or Chat.mode == "mp") and "" or e:GetValue() or ""
        if not v:match("^[/!]") then
            dernier, s.mode, prochain = nil, nil, 0
            s:SetVisible(false)
            return 0
        end
        local ply, t = LocalPlayer(), RealTime()
        if not IsValid(ply) then s:SetVisible(false) return 0 end
        if t >= prochain or metier ~= ply:Team() or groupe ~= ply:GetUserGroup() then
            dispo = Cmd.Disponibles()
            metier, groupe, prochain = ply:Team(), ply:GetUserGroup(), t + 2
            force = true
        end
        if v ~= dernier or force or s.limite ~= limite then
            local change = v ~= dernier or s.limite ~= limite
            dernier, s.limite = v, limite
            local ancien = s.lignes[s.sel]
            s.lignes, s.mode = Cmd.Filtrer(dispo, v)
            if change or not ancien or not s.lignes[s.sel] or s.lignes[s.sel].cmd ~= ancien.cmd then
                s.sel, s.haut, s.survol = 1, 0, nil
                change = true
            end
            if s.mode then
                construire()
                placer(limite, haut)
                if change then suivreSelection() end
                s.haut = math.Clamp(s.haut, 0, math.max(0, hauteurContenu() - s.zone))
            end
            s:SetVisible(s.mode ~= nil)
        end
        return s.mode and s:GetTall() or 0
    end
    function p:MajCommandes(h, y)
        limite, haut = h, y
        return maj()
    end

    s.Paint = function(self, w, h)
        H.BoiteBord(0, 0, w, h, S(12), C.F4Fond2 or C.F4Fond, C.F4Bord)
        local x0, y0 = S(6), S(6)
        local sx, sy = self:LocalToScreen(0, y0)
        render.SetScissorRect(sx, sy, sx + w, sy + self.zone, true)
        local y = y0 - self.haut
        for _, x in ipairs(self.elements or {}) do
            if y + x.h >= y0 and y <= y0 + self.zone then
                if x.section then
                    H.Texte(string.upper(x.section), P.Section, x0 + S(10), y + (x.h - L.Section) / 2 + S(2), C.TexteDoux)
                else
                    local c = x.c
                    local choisi = self.mode == "liste" and x.i == self.sel
                    if choisi then H.Boite(x0, y + S(2), w - x0 * 2, x.h - S(4), S(8), C.Actif)
                    elseif self.mode == "liste" and self.survol == x.i then H.Boite(x0, y + S(2), w - x0 * 2, x.h - S(4), S(8), C.Survol) end
                    local ty = y + (x.h - L.Nom - L.Desc - S(2)) / 2
                    local nw = H.Texte(c.cmd, P.Nom, x0 + S(10), ty, c.staff and H.VioletStaff or C.Texte)
                    local marge = self.mode == "liste" and H.Largeur(c.cat, P.Desc) + S(14) or 0
                    local libre = w - 2*x0 - S(20) - marge
                    if c.args ~= "" then H.Texte(H.Couper(c.args, P.Args, math.max(0, libre - nw - S(6))), P.Args, x0 + S(10) + nw + S(6), ty, GRIS) end
                    H.Texte(H.Couper(c.desc, P.Desc, libre), P.Desc, x0 + S(10), ty + L.Nom + S(2), C.TexteDoux)
                    if c.cat and self.mode == "liste" then H.Texte(c.cat, P.Desc, w - x0 - S(10), y + (x.h - L.Desc) / 2, c.staff and H.VioletStaff or C.TexteDoux, c.staff and 255 or 160, 2) end
                end
            end
            y = y + x.h
        end
        render.SetScissorRect(0, 0, 0, 0, false)
        if self.mode == "liste" then
            local total = hauteurContenu()
            if total > self.zone then
                local hauteur = self.zone * self.zone / total
                H.Boite(w - S(6), y0 + self.haut * self.zone / total, S(3), hauteur, S(1), C.Or)
            end
            local py = y0 + self.zone
            H.Rect(x0 + S(4), py, w - x0 * 2 - S(8), 1, C.F4Ligne)
            H.Texte("↑ ↓ choisir   ·   Tab compléter   ·   Entrée valider", P.Desc, x0 + S(10), py + (piedH() - L.Desc) / 2, C.TexteDoux)
        end
    end

    -- élément sous la souris (index de commande)
    local function sousCurseur(my)
        if my < S(6) or my >= S(6) + s.zone then return end
        local y = S(6) - s.haut
        for _, x in ipairs(s.elements or {}) do
            if my >= y and my < y + x.h then return x.i end
            y = y + x.h
        end
    end
    s.OnCursorMoved = function(self, _, my) self.survol = sousCurseur(my) end
    s.OnCursorExited = function(self) self.survol = nil end
    s.OnMouseWheeled = function(self, d)
        self.haut = math.Clamp(self.haut - d * S(40), 0, math.max(0, hauteurContenu() - self.zone))
        return true
    end
    s.OnMousePressed = function(self, code)
        if code ~= MOUSE_LEFT or self.mode ~= "liste" then e:RequestFocus() return end
        local _, my = self:CursorPos()
        local i = sousCurseur(my)
        if i then self.sel = i Cmd.Completer() end
        e:RequestFocus()
    end

    function Cmd.Completer()
        local c = s.lignes[s.sel]
        if not c or not IsValid(e) then return nil end
        local t = c.cmd .. (c.args ~= "" and " " or "")
        e:SetText(t)
        e:SetCaretPos(#t)
        maj(true)
        return c
    end

    -- touches du champ (avant le comportement normal) → true si gérée
    function Cmd.Touche(code)
        if not IsValid(s) or not s:IsVisible() or s.mode ~= "liste" then return false end
        if code == KEY_UP or code == KEY_DOWN then
            local n = #s.lignes
            s.sel = ((s.sel - 1 + (code == KEY_DOWN and 1 or -1)) % n) + 1
            suivreSelection()
            return true
        elseif code == KEY_TAB then
            Cmd.Completer()
            timer.Simple(0, function() if IsValid(e) then e:RequestFocus() e:SetCaretPos(#e:GetValue()) end end)
            return true
        end
        return false
    end

    -- Entrée → true : complétée, ne pas envoyer ; false : envoyer le texte
    function Cmd.Entree()
        if IsValid(s) and IsValid(e) then maj() end
        if not IsValid(s) or not s:IsVisible() or s.mode ~= "liste" then return false end
        local v = string.lower(string.Trim(e:GetValue() or ""))
        local selection = s.lignes[s.sel]
        if selection and string.lower(selection.cmd) == v then return false end
        local c = Cmd.Completer()
        if not c then return false end
        -- Une suggestion partielle ne lance jamais une action à elle seule.
        Cmd.completeA = RealTime()
        return true
    end

    return s
end

