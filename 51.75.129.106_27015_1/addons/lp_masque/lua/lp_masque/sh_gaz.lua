-- oink.industries
-- lua source: addons/lp_masque/lua/lp_masque/sh_gaz.lua
--[[-------------------------------------------------------------------------
    lp_masque : neutralisation des effets du gaz sur un joueur masqué (partagé)

    Les addons de gaz (grenades lacrymogènes, Gazeuse) ne sont pas modifiés. On reconnaît ce qu'ils
    font à la pile d'appels : si l'appel vient d'un de leurs fichiers (Config.Gaz.Fichiers) et vise
    un joueur qui porte le masque, il est ignoré.
      - dégâts (sv_masque.lua) ;
      - sons de toux sur le joueur (Config.Gaz.Sons), où qu'ils soient joués ;
      - fondu, secousse de la vue, effet sonore (ScreenFade, ViewPunch, SetDSP, ConCommand) ;
      - client : effets d'écran (DrawMotionBlur, DrawColorModify, DrawMaterialOverlay…), sons locaux,
        et leurs hooks d'affichage (HUDPaint, RenderScreenspaceEffects…) tant que le masque est porté.
    lp_masque_effets (client) : liste les hooks d'affichage et marque « GAZ » ceux qui seront coupés.
---------------------------------------------------------------------------]]
local M = LPMasque
local G = M.Config.Gaz
local find, lower = string.find, string.lower

local function porte(ply)
    return IsValid(ply) and ply:IsPlayer() and ply:GetNW2Int("LPMasque", 0) == M.PORTE
end

-- ce chemin de fichier appartient-il à un addon de gaz ?
local cacheSrc = {}
function M.FichierGaz(src)
    local v = cacheSrc[src]
    if v ~= nil then return v end
    v = false
    local s = lower(src or "")
    for _, p in ipairs(G.Fichiers) do
        if find(s, p, 1, true) then v = true break end
    end
    cacheSrc[src] = v
    return v
end

-- l'appel en cours vient-il d'un addon de gaz ? (remonte la pile depuis l'appelant)
function M.AppelGaz(depart)
    for i = depart or 3, 16 do
        local info = debug.getinfo(i, "S")
        if not info then return false end
        if info.what ~= "C" and M.FichierGaz(info.short_src) then return true end
    end
    return false
end

M.Neutralises = M.Neutralises or 0

---------------------------------------------------------------- sons de toux
local function sonDeToux(nom)
    nom = lower(nom or "")
    for _, p in ipairs(G.Sons) do
        if find(nom, p, 1, true) then return true end
    end
    return false
end

hook.Add("EntityEmitSound", "LPMasque.Toux", function(t)
    if porte(t.Entity) and sonDeToux(t.SoundName) then
        M.Neutralises = M.Neutralises + 1
        return false
    end
end)

---------------------------------------------------------------- fonctions du joueur
local PM = FindMetaTable("Player")
for _, nom in ipairs({ "ScreenFade", "ViewPunch", "SetDSP", "ConCommand" }) do
    local orig = PM["LPMasque_" .. nom] or PM[nom]
    if orig then
        PM["LPMasque_" .. nom] = orig
        PM[nom] = function(self, ...)
            if self:GetNW2Int("LPMasque", 0) == M.PORTE and M.AppelGaz(3) then
                M.Neutralises = M.Neutralises + 1
                return
            end
            return orig(self, ...)
        end
    end
end

if SERVER then return end

---------------------------------------------------------------- client : effets d'écran et sons locaux
local function emballer(tbl, cle, nomGlobal)
    if not tbl then return end
    local orig = tbl["LPMasque_" .. cle] or tbl[cle]
    if not isfunction(orig) then return end
    tbl["LPMasque_" .. cle] = orig
    tbl[cle] = function(...)
        if porte(LocalPlayer()) and M.AppelGaz(3) then
            M.Neutralises = M.Neutralises + 1
            return
        end
        return orig(...)
    end
end

for _, f in ipairs({ "DrawMotionBlur", "DrawColorModify", "DrawMaterialOverlay", "DrawSharpen", "DrawBloom",
                     "DrawToyTown", "DrawSobel", "DrawTexturize", "DrawSunbeams" }) do
    emballer(_G, f)
end
emballer(surface, "PlaySound")
emballer(sound, "Play")
emballer(sound, "PlayFile")
emballer(util, "ScreenShake")

-- hooks d'affichage installés par les addons de gaz : ignorés tant que le masque est porté
local EVENEMENTS = { "HUDPaint", "HUDPaintBackground", "RenderScreenspaceEffects", "PostDrawHUD", "PreDrawHUD",
                     "PostRender", "RenderScene", "DrawOverlay", "PostDrawTranslucentRenderables",
                     "PostDrawOpaqueRenderables", "CalcView", "Think", "Tick" }

local function sourceDe(fn)
    local info = isfunction(fn) and debug.getinfo(fn, "S")
    return info and info.short_src or "?"
end

local function emballerHooks()
    local tous = hook.GetTable()
    for _, ev in ipairs(EVENEMENTS) do
        for id, fn in pairs(tous[ev] or {}) do
            if isfunction(fn) and not M.HooksEmballes[fn] and M.FichierGaz(sourceDe(fn)) then
                local orig = fn
                local enveloppe = function(...)
                    if porte(LocalPlayer()) then return end
                    return orig(...)
                end
                M.HooksEmballes[enveloppe] = sourceDe(fn)
                hook.Add(ev, id, enveloppe)
            end
        end
    end
end
M.HooksEmballes = M.HooksEmballes or {}
hook.Add("InitPostEntity", "LPMasque.Gaz", function()
    emballerHooks()
    timer.Simple(10, emballerHooks)          -- addons qui ajoutent leurs hooks plus tard
end)
timer.Create("LPMasque.GazHooks", 30, 0, emballerHooks)

concommand.Add("lp_masque_effets", function()
    print("[lp_masque] hooks d'affichage (GAZ = coupés quand le masque est porté) :")
    local tous = hook.GetTable()
    for _, ev in ipairs(EVENEMENTS) do
        for id, fn in pairs(tous[ev] or {}) do
            local src = M.HooksEmballes[fn] or sourceDe(fn)
            local gaz = M.HooksEmballes[fn] and "GAZ " or "    "
            if M.HooksEmballes[fn] or not find(src, "lp_", 1, true) then
                print(string.format("  %s%-28s %-30s %s", gaz, ev, tostring(id), src))
            end
        end
    end
    print("[lp_masque] effets neutralisés depuis la connexion : " .. M.Neutralises)
end)

