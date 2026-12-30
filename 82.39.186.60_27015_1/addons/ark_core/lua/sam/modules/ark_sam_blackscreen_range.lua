-- oink.industries
-- lua source: addons/ark_core/lua/sam/modules/ark_sam_blackscreen_range.lua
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

if SAM_LOADED then return end

local sam, command = sam, sam.command

local function arkMsg(ply, msg)
    if sam and sam.player and sam.player.send_message then
        sam.player.send_message(ply, msg)
    elseif IsValid(ply) then
        ply:ChatPrint(msg)
    end
end

if SERVER then
    util.AddNetworkString("ARK_SAM_BlackScreenRangePreview")
end

if CLIENT then
    net.Receive("ARK_SAM_BlackScreenRangePreview", function()
        local radius = net.ReadFloat()
        local duration = net.ReadFloat()
        if ARK_SAM_RADIUS_PREVIEW then
            ARK_SAM_RADIUS_PREVIEW.Flash(radius, duration)
        end
    end)
end

command.set_category("Arkaia")

command.new("blackscreenrange")
    :Aliases("arkblackscreenrange", "blackscreenrayon")
    :SetPermission("ark_blackscreen_range", "admin")
    :Help("Affiche un ecran noir avec un texte centre sur tous les joueurs dans un rayon autour de vous.")
    :AddArg("ark_radius_preview", { hint = "rayon", round = true, min = 1, max = 4096, default = 256 })
    :AddArg("number", { hint = "duree (s)", round = true, min = 1, max = 600 })
    :AddArg("text", { hint = "texte" })
    :GetRestArgs()
    :OnExecute(function(ply, radius, duration, text)
        if not SERVER then return end
        if not IsValid(ply) then return end

        if not (ARK_BlackScreen and ARK_BlackScreen.Start) then
            arkMsg(ply, "[ARK] Module blackscreen indisponible.")
            return
        end

        radius = math.Clamp(math.Round(tonumber(radius) or 0), 1, 4096)
        text = tostring(text or ""):Trim()

        local origin = ply:GetPos()
        local radiusSqr = radius * radius
        local targets = {}

        -- Immunite SAM : un rang au-dessus du sien n'est pas touche.
        for _, target in ipairs(player.GetAll()) do
            if IsValid(target) and target:IsPlayer() and target ~= ply and target:GetPos():DistToSqr(origin) <= radiusSqr
                and ply:CanTarget(target) then
                targets[#targets + 1] = target
            end
        end

        if #targets < 1 then
            arkMsg(ply, "[ARK] Aucun joueur dans le rayon.")
            return
        end

        for i = 1, #targets do
            ARK_BlackScreen.Start(targets[i], duration, text)
        end

        net.Start("ARK_SAM_BlackScreenRangePreview")
            net.WriteFloat(radius)
            net.WriteFloat(3)
        net.Send(ply)

        sam.player.send_message(nil, "{A} a applique un ecran noir a {T} joueur(s) (rayon {M}, duree {D}s).", {
            A = ply,
            T = targets,
            M = radius,
            D = duration,
        })
    end)
:End()

