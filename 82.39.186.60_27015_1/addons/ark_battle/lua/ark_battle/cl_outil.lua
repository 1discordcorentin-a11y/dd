-- oink.industries
-- lua source: addons/ark_battle/lua/ark_battle/cl_outil.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- L'OUTIL DE POSE, côté joueur : ce qui est déjà posé (points des deux camps, tour de la zone) et ce qui manque.
-- Rien n'est envoyé d'ici : l'arme agit côté serveur.

if not CLIENT then return end

local BN = ARK_BATTLE
local COL = BN.COULEUR
local function S(v) return ARK_UI.S(v) end

local QUOI = { "Retour Konoha", "Retour Kiri", "Tour de la zone" }
local TEINTE = { Color(96, 190, 120), Color(96, 150, 220), Color(232, 168, 72) }
local D = { lieu = "", manque = "", t = { {}, {}, {} } }

net.Receive(BN.NET.POINTS, function()
    D.lieu, D.manque = net.ReadString(), net.ReadString()
    for i = 1, 3 do
        local l = {}
        for k = 1, net.ReadUInt(6) do l[k] = net.ReadVector() end
        D.t[i] = l
    end
end)

-- les outils connus de ce client (SWEP:Initialize) : sans aucun, les deux crochets par image sortent tout de suite
local OUTILS = BN._outils or setmetatable({}, { __mode = "k" })
BN._outils = OUTILS

local function EnMain()
    local p = LocalPlayer()
    local w = IsValid(p) and p:GetActiveWeapon()
    return IsValid(w) and w:GetClass() == "ark_battle_outil" and w or nil
end

local CORPS_MIN, CORPS_MAX, HAUT, DROIT = Vector(-16, -16, 0), Vector(16, 16, 72), Vector(0, 0, 6), Angle(0, 0, 0)
hook.Add("PostDrawTranslucentRenderables", "ARK_Battle_Outil", function(_, ciel)
    if ciel or next(OUTILS) == nil or not EnMain() then return end
    render.SetColorMaterial()
    for i = 1, 2 do
        for _, v in ipairs(D.t[i]) do render.DrawWireframeBox(v, DROIT, CORPS_MIN, CORPS_MAX, TEINTE[i], true) end
    end
    local z = D.t[3]
    for k, v in ipairs(z) do
        local s = z[k % #z + 1]
        render.DrawWireframeBox(v, DROIT, CORPS_MIN, CORPS_MAX, TEINTE[3], true)
        if #z > 1 then render.DrawLine(v + HAUT, s + HAUT, TEINTE[3], true) end
    end
end)

hook.Add("HUDPaint", "ARK_Battle_Outil", function()
    if next(OUTILS) == nil then return end
    local w = EnMain()
    if not w then return end
    local mode = math.Clamp(w:GetMode(), 1, 3)
    local fT, f = BN.Police("g", 17, true), BN.Police("t", 14, true)
    local x, y = S(40), S(300)
    BN.Texte(D.lieu ~= "" and ("Lieu : " .. D.lieu) or "Aucun lieu : /battle_lieu nom", fT, x, y, COL.texte)
    for i = 1, 3 do
        BN.Rect(x, y + S(14) + i * S(24), S(10), S(10), TEINTE[i])
        BN.Texte(QUOI[i] .. " : " .. #D.t[i], i == mode and BN.Police("g", 14, true) or f, x + S(20), y + S(8) + i * S(24), i == mode and COL.or_ or COL.doux)
    end
    BN.Texte(D.manque == "" and "Prêt à lancer." or D.manque, f, x, y + S(110), D.manque == "" and COL.glace or COL.alerte)
    BN.Texte("Clic gauche : poser ici · Clic droit : changer · R : retirer", f, x, y + S(134), COL.doux)
end)

