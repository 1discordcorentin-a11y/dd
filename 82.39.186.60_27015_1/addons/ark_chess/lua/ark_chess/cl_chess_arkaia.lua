-- oink.industries
-- lua source: addons/ark_chess/lua/ark_chess/cl_chess_arkaia.lua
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

-- LES ECHECS DANS L'INTERFACE D'ARKAIA (08/11/2026) : la touche du menu des binds, la camera
-- qui cede pendant la partie, les touches du serveur mises en pause, et le precache.

ArkChess = ArkChess or {}
ArkChess.Client = ArkChess.Client or {}
local K = ArkChess.Client
local C = ArkChess.Config

-- ── 1. Une touche au menu des binds ──────────────────────────────────────────

-- La meme touche invoque la table et la renvoie (le serveur bascule). Par defaut P (libre :
-- aucune action du serveur ni du jeu de base ne la prend) ; chacun la change dans le menu des
-- touches, et un choix enregistre passe toujours avant le defaut.
local DEFAUT = "p"

-- Le defaut ne se pose que si le joueur n'a pas deja mis P sur une autre action : sinon un
-- appui ferait les deux. Les touches enregistrees sont chargees avant InitPostEntity.
local function DefautLibre()
    for _, b in ipairs(ARK_KEYBINDINGS.Binds) do
        local k = (Ark_PlayerKeybinds and Ark_PlayerKeybinds[b.id]) or b.default
        if b.id ~= "chess_invoquer" and string.lower(k or "") == DEFAUT then return false end
    end
    return true
end

local function Declarer()
    if not (ARK_KEYBINDINGS and istable(ARK_KEYBINDINGS.Binds)) then return false end
    for _, b in ipairs(ARK_KEYBINDINGS.Binds) do
        if b.id == "chess_invoquer" then return true end
    end
    table.insert(ARK_KEYBINDINGS.Binds, {
        id = "chess_invoquer", name = "Invoquer / renvoyer une table d'échecs",
        default = DefautLibre() and DEFAUT or "", cmd = "ark_chess_invoquer",
    })
    hook.Run("ARK_KeybindsChanged")
    return true
end
-- sans valeur de retour : un ecouteur qui renvoie true/false coupe tous les suivants (21/11/2026)
if not Declarer() then hook.Add("InitPostEntity", "ArkChess_Touche", function() Declarer() end) end

-- ── 2. La camera d'Arkaia cede pendant la partie ─────────────────────────────

ARK_CAM_CEDE = ARK_CAM_CEDE or {}
ARK_CAM_CEDE.Echecs = function(ply)
    return ply == LocalPlayer() and K.View ~= nil and K.View.active == true
end

-- ── 3. Les touches du serveur en pause pendant la partie ─────────────────────

-- Assis, R, T, N et E servent aux echecs (regles, classement, nulle, abandon) : sans
-- pause, N ouvrait aussi le menu des touches, R chargeait le chakra, T ouvrait le Byakugan.
ARK_KEYBINDINGS_SUSPENSION = ARK_KEYBINDINGS_SUSPENSION or {}
ARK_KEYBINDINGS_SUSPENSION.Echecs = function()
    return K.Session ~= nil
end

-- ── 4. La mise en ryos (sv_chess_mise.lua) ───────────────────────────────────

local ST = ArkChess.STATE
local NET = ArkChess.NET

-- 12500 -> « 12 500 »
function K.Ryos(n)
    local t = tostring(math.floor(tonumber(n) or 0))
    return (string.gsub(string.reverse(string.gsub(string.reverse(t), "(%d%d%d)", "%1 ")), "^%s+", ""))
end

-- Touche M, assis comme hote a une table libre : le montant que chacun engage. Le serveur juge
-- (hote, table libre, plafond, solde) et repond par une notification.
function K.DemanderMise()
    local S = K.Session
    local ent = K.GetTable and K.GetTable()
    if not S or not IsValid(ent) then return end
    if S.state ~= ST.FREE then K.Toast("La mise se fixe avant la partie.") return end
    local max = (C.Mise and C.Mise.Max) or 5000
    local function Envoyer(v)
        local n = math.floor(tonumber(v) or -1)
        if n < 0 then return end
        net.Start(NET.Mise)
            net.WriteUInt(math.min(n, 4294967295), 32)
        net.SendToServer()
    end
    local texte = "Ryos que chaque joueur engage (0 = partie amicale, " .. K.Ryos(max)
        .. " au plus). Le gagnant emporte le double ; nulle ou annulation : chacun récupère sa mise."
    if ARK_UI and ARK_UI.Prompt then
        ARK_UI.Prompt{ title = "MISE EN RYOS", text = texte, default = tostring(ent:GetMise()), numeric = true,
            onConfirm = Envoyer }
    else
        Derma_StringRequest("Mise en ryos", texte, tostring(ent:GetMise()), Envoyer)
    end
end

-- Le serveur demande de confirmer avant de s'asseoir a une table a mise.
function K.ConfirmerMise(montant, texte)
    local function Jouer() if K.SendAnswer then K.SendAnswer(ArkChess.ANSWER.Stake, true) end end
    if ARK_UI and ARK_UI.Confirm then
        ARK_UI.Confirm{ title = "PARTIE AVEC MISE", text = texte, confirm = "JOUER " .. K.Ryos(montant) .. " RYOS",
            onConfirm = Jouer }
    else
        Derma_Query(texte, "Partie avec mise", "Jouer", Jouer, "Annuler")
    end
end

-- La mise se voit AVANT de s'asseoir : en visant une table qui joue des ryos, une ligne sous le
-- viseur. La table visee est cherchee 5 fois par seconde ; le texte n'est refait que s'il change.
local COL_OR = Color(236, 188, 70)
local COL_OMBRE = Color(0, 0, 0, 200)
local visee, viseeT, viseeMise, viseeTxt = nil, 0, -1, nil
local DIST2 = 250 * 250

hook.Add("HUDPaint", "ArkChess_MiseVisee", function()
    if K.Session then return end
    local now = RealTime()
    if now >= viseeT then
        viseeT = now + 0.2
        visee = nil
        local lp = LocalPlayer()
        if IsValid(lp) then
            local e = lp:GetEyeTrace().Entity
            if IsValid(e) and e:GetClass() == C.Table.Class and e.GetMise and e:GetMise() > 0
                and lp:GetPos():DistToSqr(e:GetPos()) < DIST2 then
                visee = e
            end
        end
    end
    if not IsValid(visee) then return end
    local mise = visee:GetMise()
    if mise <= 0 then return end
    if mise ~= viseeMise then
        viseeMise = mise
        viseeTxt = "Échecs · mise " .. K.Ryos(mise) .. " ryos · le gagnant emporte " .. K.Ryos(mise * 2)
    end
    local UI = ARK_UI
    draw.SimpleTextOutlined(viseeTxt, "ArkUI_Body", ScrW() * 0.5, ScrH() * 0.5 + 60,
        (UI and UI.GOLD) or COL_OR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, COL_OMBRE)
end)

-- ── 5. Precache des particules, a InitPostEntity ─────────────────────────────

-- Au chargement, le systeme n'est pas encore connu : « unknown particle system ».
hook.Add("InitPostEntity", "ArkChess_Precache", function()
    for _, name in pairs({ C.Fx.Circle, C.Fx.Smoke, C.Fx.Seal, C.Fx.SealEnd }) do
        if name then PrecacheParticleSystem(name) end
    end
    -- sons de partie : un premier clic sans accroc
    for _, cle in ipairs({ "Pose", "Prise", "Bac", "Check", "Fin" }) do
        local v = C.Sounds[cle]
        for _, son in ipairs(istable(v) and v or { v }) do util.PrecacheSound(son) end
    end
end)

