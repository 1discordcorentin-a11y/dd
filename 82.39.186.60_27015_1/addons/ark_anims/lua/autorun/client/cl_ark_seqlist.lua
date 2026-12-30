-- oink.industries
-- lua source: addons/ark_anims/lua/autorun/client/cl_ark_seqlist.lua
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

--
-- Outil dev : liste les noms de séquences (BRUTS) d'un modèle.
--   ark_seqlist                -> l'entité sous le viseur
--   ark_seqlist <chemin.mdl>   -> un modèle précis (ex: un susano)
-- Sert à récupérer les vrais noms à passer à LookupSequence/ResetSequence.

if not CLIENT then return end

concommand.Add("ark_seqlist", function(_, _, args)
    local temp = false
    local ent

    if args[1] and args[1] ~= "" then
        ent = ClientsideModel(args[1], RENDERGROUP_OPAQUE)
        if not IsValid(ent) then
            MsgN("[ark_seqlist] Modèle invalide : " .. tostring(args[1]))
            return
        end
        ent:SetNoDraw(true)
        temp = true
    else
        local tr = LocalPlayer():GetEyeTrace()
        ent = tr.Entity
        if not IsValid(ent) then
            MsgN("[ark_seqlist] Rien sous le viseur (vise une entité/joueur).")
            return
        end
    end

    local mdl = ent:GetModel() or "?"
    local n = ent:GetSequenceCount() or 0
    MsgN("=== ark_seqlist : " .. mdl .. " ===")
    MsgN("-- Séquences (" .. n .. ") --")
    for i = 0, n - 1 do
        MsgN(string.format("  [%d] %s", i, tostring(ent:GetSequenceName(i))))
    end

    -- Attachements (points où accrocher des particules, ex: mains).
    local atts = ent:GetAttachments()
    MsgN("-- Attachements (" .. (atts and #atts or 0) .. ") --")
    if atts then
        for _, a in ipairs(atts) do
            MsgN(string.format("  [%d] %s", a.id, tostring(a.name)))
        end
    end
    MsgN("=== fin ===")

    if temp and IsValid(ent) then ent:Remove() end
end)

