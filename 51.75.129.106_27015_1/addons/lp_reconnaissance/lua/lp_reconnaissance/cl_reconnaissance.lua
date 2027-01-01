-- oink.industries
-- lua source: addons/lp_reconnaissance/lua/lp_reconnaissance/cl_reconnaissance.lua
--[[-------------------------------------------------------------------------
    lp_reconnaissance : client

    LPConn.Nom(ply) : nom à afficher pour ce joueur
      - soi-même, ou personnage connu         → « Jean Dupont »
      - vu par le staff                        → « Jean Dupont #1042 »
      - inconnu                                → « Inconnu #1042 »
    Remplacé partout où le nom apparaît :
      chat (préfixes DarkRP : parler, /me, crier, annonces…), notifications,
      pseudo au-dessus de la tête (drawPlayerInfo / drawWantedInfo de DarkRP),
      liste des personnes qui parlent au micro, avis de mort, TAB (lp_hud).
    Limite : DarkRP transmet le nom RP à tous les clients (indispensable à son
    fonctionnement). Le nom est caché à l'affichage, pas secret pour un tricheur.
---------------------------------------------------------------------------]]
local cfg = LPConn.Config
local connus = {}
LPConn.Connus = connus

net.Receive("LPConn.Liste", function()
    if net.ReadBool() then for k in pairs(connus) do connus[k] = nil end end
    local n = net.ReadUInt(16)
    for _ = 1, n do connus[net.ReadUInt(32)] = true end
end)
net.Receive("LPConn.Ajout", function() connus[net.ReadUInt(32)] = true end)

---------------------------------------------------------------- nom affiché
function LPConn.Connait(ply)
    if not IsValid(ply) then return false end
    local moi = LocalPlayer()
    if ply == moi then return true end
    local id = LPConn.PersoID(ply)
    return id > 0 and connus[id] == true
end

function LPConn.Nom(ply)
    if not IsValid(ply) then return "" end
    local moi = LocalPlayer()
    if ply == moi then return ply:Nick() end
    local num = LPConn.Numero(ply)
    if not num then return ply:IsBot() and ply:Nick() or cfg.Inconnu end
    if LPMod and LPMod.VoitNoms and LPMod.VoitNoms(moi) then return ply:Nick() .. " #" .. num end
    if connus[LPConn.PersoID(ply)] then return ply:Nick() end
    return cfg.Inconnu .. " #" .. num
end

-- remplace dans un texte les noms des personnes que l'on ne connaît pas
local tri = {}
function LPConn.Anonymiser(texte)
    if not isstring(texte) or texte == "" then return texte end
    local moi = LocalPlayer()
    if not IsValid(moi) or (LPMod and LPMod.VoitNoms and LPMod.VoitNoms(moi)) then return texte end
    for i = #tri, 1, -1 do tri[i] = nil end
    for _, p in ipairs(player.GetAll()) do
        if p ~= moi and not LPConn.Connait(p) then
            local n = p:Nick()
            if n and #n >= 3 then tri[#tri + 1] = p end
        end
    end
    if #tri == 0 then return texte end
    table.sort(tri, function(a, b) return #a:Nick() > #b:Nick() end)   -- noms longs d'abord
    for _, p in ipairs(tri) do
        local n = p:Nick()
        if string.find(texte, n, 1, true) then texte = string.Replace(texte, n, LPConn.Nom(p)) end
    end
    return texte
end

---------------------------------------------------------------- chat
-- DarkRP : hook.Call("OnPlayerChat", GM, ply, texte, false, mort, prefixe, col1, col2)
hook.Add("OnPlayerChat", "LPConn.Chat", function(ply, texte, _, _, prefixe, col1, col2)
    if not cfg.ChatAnonyme then return end
    if not isstring(prefixe) or prefixe == "" then return end
    local nouveau = LPConn.Anonymiser(prefixe)
    if nouveau == prefixe then return end
    chat.AddNonParsedText(col1 or Color(255, 255, 255), nouveau, col2 or Color(255, 255, 255), ": " .. texte)
    return true
end)

-- messages DarkRP sans texte séparé (/me, annonces…) : ChatText(…, "darkrp")
hook.Add("ChatText", "LPConn.Chat", function(_, _, texte, genre)
    if not cfg.ChatAnonyme or genre ~= "darkrp" then return end
    local nouveau = LPConn.Anonymiser(texte)
    if nouveau == texte then return end
    chat.AddNonParsedText(Color(255, 255, 255), nouveau)
    return true
end)

---------------------------------------------------------------- éléments DarkRP qui affichent des noms
hook.Add("HUDShouldDraw", "LPConn.Masquer", function(nom)
    -- liste « qui va entendre ton message » pendant la saisie (affiche les vrais noms)
    if nom == "DarkRP_ChatReceivers" then return false end
    -- icône micro de DarkRP (la capsule de lp_hud affiche déjà « Micro ouvert »)
    if nom == "DarkRP_VoiceChat" then return false end
end)

---------------------------------------------------------------- polices / style (lp_hud si présent)
local H = LPHud
local P, L = {}, {}
local C
local function polices()
    if not H then return end
    C = H.Config.Couleurs
    P.Nom   = H.Police("ConnNom", 700, 14)
    P.Metier= H.Police("ConnMetier", 600, 11)
    P.Voix  = H.Police("ConnVoix", 600, 13)
    P.Alerte= H.Police("ConnAlerte", 700, 11)
    for k, v in pairs(P) do L[k] = H.Hauteur(v) end
end
polices()
hook.Add("LPHud_Echelle", "LPConn.Polices", polices)

---------------------------------------------------------------- pseudo au-dessus de la tête
local function etiquette(ply, recherche)
    local pos = ply:EyePos()
    pos.z = pos.z + 12
    local ecran = pos:ToScreen()
    if not ecran.visible then return end
    local S = H.S
    local nom = LPConn.Nom(ply)
    local job = tostring(ply:getDarkRPVar("job") or team.GetName(ply:Team()) or "")
    local tc = team.GetColor(ply:Team()) or Color(255, 255, 255)
    local place = H.Chat and H.Chat.PlaceAction and H.Chat.PlaceAction(ply) or 0
    local x, y = ecran.x, ecran.y - math.max(S(36), place)

    local wNom = H.Largeur(nom, P.Nom)
    local wJob = H.Largeur(job, P.Metier)
    local w = math.max(wNom + S(15), wJob) + S(28)
    local h = S(10) + L.Nom + S(2) + L.Metier + S(9)
    H.BoiteBord(x - w / 2, y - h, w, h, S(12), C.Fond, C.Bord)
    local ny = y - h + S(10)
    local nx = x - (wNom + S(15)) / 2
    H.Rond(nx + S(3.5), ny + L.Nom / 2, S(3.5), { tc.r, tc.g, tc.b })
    H.Texte(nom, P.Nom, nx + S(15), ny, C.Texte)
    H.Texte(job, P.Metier, x, ny + L.Nom + S(2), C.TexteGris, 255, 1)

    if recherche then
        local txt = "Recherché · " .. tostring(ply:getDarkRPVar("wantedReason") or "")
        local ww = H.Largeur(txt, P.Alerte) + S(20)
        local hh = L.Alerte + S(8)
        local ry = y - h - S(6) - hh
        H.Boite(x - ww / 2, ry, ww, hh, hh / 2, C.Rouge)
        H.Texte(txt, P.Alerte, x, ry + S(4), { 255, 255, 255 }, 255, 1)
    end
end

local function brancherDarkRP()
    local meta = FindMetaTable("Player")
    if not meta or not H or not cfg.Etiquette then return end
    meta.drawPlayerInfo = function(self) etiquette(self, false) end
    meta.drawWantedInfo = function(self)
        if not self:Alive() then return end
        etiquette(self, true)
    end
end
brancherDarkRP()
hook.Add("InitPostEntity", "LPConn.DarkRP", brancherDarkRP)
hook.Add("DarkRPFinishedLoading", "LPConn.DarkRP", brancherDarkRP)

---------------------------------------------------------------- micro : qui parle (bas-droite)
local parlent = {}         -- [joueur] = { t = apparition 0..1, fin = bool }

local function brancherVoix()
    local GM = GAMEMODE or GM
    if not GM or GM.LPConnVoix then return end
    GM.LPConnVoix = true
    -- remplace les cadres de voix par défaut (qui affichent le vrai nom et l'avatar Steam)
    GM.PlayerStartVoice = function(self, ply)
        if not IsValid(ply) then return end
        if ply == LocalPlayer() then ply.DRPIsTalking = true return end
        parlent[ply] = parlent[ply] or { t = 0 }
        parlent[ply].fin = false
    end
    GM.PlayerEndVoice = function(self, ply)
        if not IsValid(ply) then return end
        if ply == LocalPlayer() then ply.DRPIsTalking = false return end
        if parlent[ply] then parlent[ply].fin = true end
    end
end
hook.Add("InitPostEntity", "LPConn.Voix", brancherVoix)
hook.Add("DarkRPFinishedLoading", "LPConn.Voix", brancherVoix)
if GAMEMODE then brancherVoix() end

hook.Add("HUDPaint", "LPConn.Voix", function()
    if not H or next(parlent) == nil then return end
    local S = H.S
    local h, gap = S(34), S(8)
    local xd = ScrW() - S(28)
    local y = ScrH() - S(28) - h
    -- laisse la place au bandeau « Mode staff » (lp_moderation) en bas à droite
    if LPMod and LPMod.EnService and LPMod.EnService(LocalPlayer()) then y = y - S(34) - S(10) end
    for ply, e in pairs(parlent) do
        if not IsValid(ply) then parlent[ply] = nil
        else
            e.t = H.Lisser(e.t, e.fin and 0 or 1, e.fin and 12 or 10)
            if e.fin and e.t < 0.02 then parlent[ply] = nil
            else
                local a = 255 * e.t
                local nom = LPConn.Nom(ply)
                local w = S(14) + S(22) + S(10) + H.Largeur(nom, P.Voix) + S(16)
                local x = xd - w + (1 - e.t) * S(20)
                H.BoiteBord(x, y, w, h, h / 2, C.Fond, C.Bord, a)
                local vol = ply.VoiceVolume and ply:VoiceVolume() or 0.5
                for i = 1, 4 do
                    local bh = S(3) + S(11) * math.Clamp(vol * 1.6 * (0.6 + 0.4 * math.sin(RealTime() * 9 + i * 1.4)), 0, 1)
                    H.Boite(x + S(14) + (i - 1) * S(6), y + h / 2 - bh / 2, S(3), bh, S(1), C.Vert, a)
                end
                H.Texte(nom, P.Voix, x + S(14) + S(22) + S(10), y + (h - L.Voix) / 2, C.Texte, a)
                y = y - (h + gap) * e.t
            end
        end
    end
end)

---------------------------------------------------------------- avis de mort (haut-droite par défaut)
hook.Add("AddDeathNotice", "LPConn.Morts", function(attaquant, eq1, arme, victime, eq2)
    if LPConn.EnCours then return end
    local a2, v2 = LPConn.Anonymiser(attaquant), LPConn.Anonymiser(victime)
    if a2 == attaquant and v2 == victime then return end
    LPConn.EnCours = true
    if GAMEMODE and GAMEMODE.AddDeathNotice then GAMEMODE:AddDeathNotice(a2, eq1, arme, v2, eq2) end
    LPConn.EnCours = false
    return true
end)

