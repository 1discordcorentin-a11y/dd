-- oink.industries
-- lua source: addons/lbdh_langue/lua/lbdh_langue/cl_moteur.lua
--[[ LBDH Langue — moteur client.

     T(texte) rend l'anglais d'un texte français, ou le texte lui-même s'il est
     inconnu. Cherché dans l'ordre : dictionnaire exact ; même texte en
     capitales (les menus mettent souvent les libellés en majuscules) ; texte
     terminé ou commencé par un nombre (« Alliés 12 », « 3 joueurs en ligne ») ;
     lignes séparées (textes multi-lignes) ; motifs (entrées du dictionnaire
     contenant %d / %s / %.1f, transformées en motifs Lua au chargement).

     Les surcharges (Installer) touchent surface.DrawText et GetTextSize — donc
     draw.SimpleText, draw.DrawText, les HUD, le 3D2D —, Panel:SetText (Derma),
     chat.AddText (messages du serveur, DarkRP, ChatPrint) et markup.Parse.
     Les originaux sont gardés dans LBDH_Langue.Orig : rechargement Lua sans
     double enveloppe.

     Coût : un accès de table par texte dessiné (cache), vidé au-delà de
     4 000 entrées et à chaque changement de langue. ]]

LBDH_Langue = LBDH_Langue or {}
local M = LBDH_Langue

M.Dico = M.Dico or {}       -- français → anglais, exact
M.DicoMaj = M.DicoMaj or {} -- FRANÇAIS EN CAPITALES → ANGLAIS EN CAPITALES
M.Motifs = M.Motifs or {}   -- { motif Lua, remplacement }
M.Orig = M.Orig or {}
M.Exclus = M.Exclus or {}   -- noms propres jamais traduits (points de capture, secteurs…)

local Dico, DicoMaj, Motifs, Exclus = M.Dico, M.DicoMaj, M.Motifs, M.Exclus
local cache, nCache = {}, 0
local actif = false
local enCours = false
local string_gsub, string_upper, string_find, string_match = string.gsub, string.upper, string.find, string.match
local type, tostring = type, tostring

--[[---------------------------------------------------------------------------
    Capitales (string.upper laisse « é » en minuscule)
-----------------------------------------------------------------------------]]

local MAJ = { ["à"] = "À", ["â"] = "Â", ["ä"] = "Ä", ["ç"] = "Ç", ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["ë"] = "Ë",
              ["î"] = "Î", ["ï"] = "Ï", ["ô"] = "Ô", ["ö"] = "Ö", ["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü", ["œ"] = "Œ" }
local function Maj(s)
    s = string_upper(s)
    return (string_gsub(s, "\195[\128-\191]", function(c) return MAJ[c] or c end))
end
M.Maj = Maj

--[[---------------------------------------------------------------------------
    Dictionnaire
-----------------------------------------------------------------------------]]

local function Echapper(s)
    return (string_gsub(s, "[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0"))
end

-- Une entrée avec des spécificateurs de format (« %d joueurs », « %.1f s »)
-- devient un motif : le français sert de motif ancré, l'anglais de remplacement.
local CAPTURE = { d = "(%-?%d+)", i = "(%-?%d+)", f = "(%-?[%d%.,]+)", s = "(.-)" }
function M.Motif(fr, en)
    local motif, pos, n = "^", 1, 0
    while true do
        local a, b, spec = string_find(fr, "%%[%-%d%.]*([dsfi%%])", pos)
        if not a then break end
        motif = motif .. Echapper(string.sub(fr, pos, a - 1))
        if spec == "%" then
            motif = motif .. "%%"
        else
            n = n + 1
            motif = motif .. CAPTURE[spec]
        end
        pos = b + 1
    end
    motif = motif .. Echapper(string.sub(fr, pos)) .. "$"
    -- remplacement : les spécificateurs de l'anglais, dans l'ordre, deviennent %1, %2…
    local k = 0
    local rempl = string_gsub(en, "%%[%-%d%.]*[dsfi%%]", function(spec)
        if spec == "%%" then return "%%" end
        k = k + 1
        return "%" .. k
    end)
    Motifs[#Motifs + 1] = { motif, rempl }
end

-- Ajoute une table { ["français"] = "english", … } au dictionnaire.
function M.Ajouter(t)
    for fr, en in pairs(t) do
        if type(fr) == "string" and type(en) == "string" then
            if string_find(fr, "%%[%-%d%.]*[dsfi]") then
                M.Motif(fr, en)
            else
                Dico[fr] = en
                DicoMaj[Maj(fr)] = Maj(en)
            end
        end
    end
    cache = {}
    nCache = 0
end

--[[---------------------------------------------------------------------------
    Traduction
-----------------------------------------------------------------------------]]

local function Chercher(s, profondeur)
    if Exclus[s] then return nil end
    profondeur = profondeur or 1
    local r = Dico[s] or DicoMaj[s]
    if r then return r end
    -- texte terminé par un nombre (compteur, points, niveau…)
    local tete, nombre = string_match(s, "^(.-%D)(%-?%d[%d%s%.,:/%%]*)$")
    if tete then
        local t = Dico[tete] or DicoMaj[tete]
        if t then return t .. nombre end
    end
    -- texte commencé par un nombre
    local nombre2, queue = string_match(s, "^(%-?%d[%d%s%.,:/%%]*)(%s%D.*)$")
    if queue then
        local t = Dico[queue] or DicoMaj[queue]
        if t then return nombre2 .. t end
    end
    for i = 1, #Motifs do
        local m = Motifs[i]
        local caps = { string_match(s, m[1]) }
        if caps[1] ~= nil then
            -- chaque capture est elle-même traduite si on la connaît (« Proposé
            -- par X », nom de camp…), un seul niveau de profondeur
            if profondeur < 2 then
                for k = 1, #caps do
                    local c = caps[k]
                    if type(c) == "string" and #c > 1 then
                        local t = Chercher(c, profondeur + 1)
                        if t then caps[k] = t end
                    end
                end
            end
            return (string_gsub(m[2], "%%(%d)", function(k) return caps[tonumber(k)] or "" end))
        end
    end
    return nil
end

-- Un nom propre (point de capture, secteur, lieu de la carte) : identique
-- pour tout le monde, jamais traduit, même en capitales ou avec des espaces.
function M.Exclure(s)
    if type(s) ~= "string" then return end
    s = string_match(s, "^%s*(.-)%s*$")
    if s == "" or Exclus[s] then return end
    Exclus[s] = true
    Exclus[Maj(s)] = true
    cache[s], cache[Maj(s)] = nil, nil
end

function M.T(s)
    if not actif or enCours or type(s) ~= "string" or #s < 2 then return s end
    if Exclus[s] then return s end
    local c = cache[s]
    if c then return c end
    local r = Chercher(s)
    if not r and string_find(s, "\n", 1, true) then
        -- multi-lignes : ligne par ligne, retours gardés
        local change = false
        r = string_gsub(s, "[^\n]+", function(l)
            local t = Chercher(l)
            if t then change = true return t end
            local blanc, coeur, fin = string_match(l, "^(%s*)(.-)(%s*)$")
            if coeur ~= "" and coeur ~= l then
                t = Chercher(coeur)
                if t then change = true return blanc .. t .. fin end
            end
        end)
        if not change then r = nil end
    end
    if not r then
        -- espaces autour (fragments concaténés)
        local blanc, coeur, fin = string_match(s, "^(%s*)(.-)(%s*)$")
        if coeur ~= "" and coeur ~= s then
            local t = Chercher(coeur)
            if t then r = blanc .. t .. fin end
        end
    end
    r = r or s
    if nCache >= 4000 then cache = {} nCache = 0 end
    cache[s] = r
    nCache = nCache + 1
    return r
end

-- Pour les addons qui veulent traduire explicitement (fr ou en selon la langue).
function M.Anglais() return actif end
function M.Code() return actif and "en" or "fr" end

--[[---------------------------------------------------------------------------
    Choix de la langue
-----------------------------------------------------------------------------]]

local cv = CreateClientConVar("lbdh_langue", "auto", true, false,
    "Langue des menus et textes du serveur : auto (celle de Garry's Mod), fr ou en")

function M.Recalculer()
    local v = string.lower(cv:GetString())
    local avant = actif
    if v == "en" or v == "english" or v == "anglais" then
        actif = true
    elseif v == "fr" or v == "francais" or v == "français" then
        actif = false
    else
        local gl = GetConVar("gmod_language")
        local code = gl and string.lower(gl:GetString()) or "en"
        actif = (code ~= "fr")
    end
    cache = {}
    nCache = 0
    if avant ~= actif then hook.Run("LBDH_LangueChangee", actif) end
end

cvars.AddChangeCallback("lbdh_langue", function() M.Recalculer() end, "LBDH_Langue")

-- 08/11 : choisir la langue depuis le Lua (menu Échap, guide, accueil). Avant, ces boutons passaient par
-- RunConsoleCommand("lbdh_langue", ...) : la commande console portait le MÊME nom que la convar et ne répondait pas
-- (« English version » sans effet, vu sur le test). La convar se règle directement, son callback recalcule.
function M.Choisir(v)
    v = string.lower(tostring(v or ""))
    if v == "basculer" or v == "toggle" then v = actif and "fr" or "en" end
    if v ~= "en" and v ~= "fr" and v ~= "auto" then return false end
    cv:SetString(v)
    M.Recalculer()
    -- guide de première connexion : « Choisis ta langue » se coche quel que soit le bouton (accueil, guide, Échap, chat)
    local A = LBDH_Accueil
    if A and A.Guide and A.Guide() and A.Action and A.ACTION and A.ACTION.LANGUE
        and not (A.EtapeFaite and A.EtapeFaite("langue")) then
        A.Action(A.ACTION.LANGUE, actif and 1 or 0)
    end
    return true
end
cvars.AddChangeCallback("gmod_language", function() M.Recalculer() end, "LBDH_Langue")

--[[---------------------------------------------------------------------------
    Surcharges
-----------------------------------------------------------------------------]]

local O = M.Orig
local function Garder(nom, f)
    if O[nom] == nil then O[nom] = f end
    return O[nom]
end

local function EnvelopperSetText(t, cle)
    if not t or t.__LBDH_Langue then return end
    local f = rawget(t, "SetText")
    if not f then return end
    t.SetText = function(self, s, ...)
        -- un champ de saisie porte le texte du joueur (brouillon de lettre, nom) : jamais traduit
        if self.LBDH_LangueBrut or self:GetClassName() == "TextEntry" then return f(self, s, ...) end
        return f(self, M.T(s), ...)
    end
    t.__LBDH_Langue = true
end

-- Les contrôles Derma qui ont leur propre SetText (en plus de celui de Panel).
local function EnvelopperDerma()
    if not derma or not derma.GetControlList then return end
    for _, c in ipairs(derma.GetControlList()) do
        local t = c.ClassName and vgui.GetControlTable(c.ClassName)
        if t and rawget(t, "SetText") then EnvelopperSetText(t) end
    end
end

-- chat.AddText est remplacé par echat à son chargement : on enveloppe la
-- version en place, et on recommence si elle a changé (InitPostEntity).
local function EnvelopperChat()
    if M.chatEnveloppe and M.chatEnveloppe == chat.AddText then return end
    local orig = chat.AddText
    local function nouveau(...)
        if not actif then return orig(...) end
        local n = select("#", ...)
        local args = { ... }
        for i = 1, n do
            if type(args[i]) == "string" then args[i] = M.T(args[i]) end
        end
        return orig(unpack(args, 1, n))
    end
    chat.AddText = nouveau
    M.chatEnveloppe = nouveau
end

function M.Installer()
    local sDrawText = Garder("surface.DrawText", surface.DrawText)
    function surface.DrawText(s, additif)
        return sDrawText(M.T(s), additif)
    end

    local sGetTextSize = Garder("surface.GetTextSize", surface.GetTextSize)
    function surface.GetTextSize(s)
        return sGetTextSize(M.T(s))
    end

    -- draw.DrawText coupe sur les retours à la ligne et dessine ligne par
    -- ligne : on traduit le bloc entier d'abord, puis on laisse passer.
    local dDrawText = Garder("draw.DrawText", draw.DrawText)
    function draw.DrawText(s, police, x, y, col, ax)
        if not actif or enCours then return dDrawText(s, police, x, y, col, ax) end
        local t = M.T(tostring(s))
        enCours = true
        local h = dDrawText(t, police, x, y, col, ax)
        enCours = false
        return h
    end

    local PANEL = FindMetaTable("Panel")
    local pSetText = Garder("Panel.SetText", PANEL.SetText)
    function PANEL:SetText(s)
        if self.LBDH_LangueBrut or self:GetClassName() == "TextEntry" then return pSetText(self, s) end
        return pSetText(self, M.T(s))
    end
    local pPlaceholder = Garder("Panel.SetPlaceholderText", PANEL.SetPlaceholderText)
    if pPlaceholder then
        function PANEL:SetPlaceholderText(s)
            return pPlaceholder(self, M.T(s))
        end
    end
    local pTooltip = Garder("Panel.SetTooltip", PANEL.SetTooltip)
    if pTooltip then
        function PANEL:SetTooltip(s)
            return pTooltip(self, M.T(s))
        end
    end

    if markup and markup.Parse then
        local mParse = Garder("markup.Parse", markup.Parse)
        function markup.Parse(s, largeur)
            return mParse(M.T(s), largeur)
        end
    end

    EnvelopperDerma()
    EnvelopperChat()
    M.Recalculer()
end

hook.Add("InitPostEntity", "LBDH_Langue", function()
    EnvelopperDerma()
    EnvelopperChat()
    -- au cas où un addon tardif remplace encore chat.AddText
    timer.Simple(5, EnvelopperChat)
end)

-- Si un dessin a planté entre les deux bornes, le drapeau ne doit pas rester levé.
hook.Add("Think", "LBDH_Langue.Garde", function() enCours = false end)

