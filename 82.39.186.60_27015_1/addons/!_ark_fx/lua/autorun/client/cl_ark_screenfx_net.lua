-- oink.industries
-- lua source: addons/!_ark_fx/lua/autorun/client/cl_ark_screenfx_net.lua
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
-- LES EFFETS D'ECRAN — LA RECEPTION.
--
-- Le serveur envoie UN message pour tout le monde. C'est ici qu'il devient
-- personnel : chacun sait ou il se tient, donc chacun calcule sa propre
-- distance au point, et sa propre intensite. Cinquante joueurs, cinquante
-- ressentis differents, un seul message.
--
-- LES TROIS ATTENUATIONS, et quand se servir de laquelle :
--
--   LINEAIRE  l'effet decroit regulierement jusqu'au bord. C'est le defaut, et
--             ce qui convient a presque tout.
--   CARREE    l'effet reste fort pres du centre puis chute vite. Pour ce qui a
--             un epicentre net — une explosion, un impact au sol. On veut que
--             celui qui est dessus le prenne en pleine figure et que celui qui
--             est a mi-distance le sente a peine.
--   PLATE     meme intensite partout dans le rayon. Pour ce qui n'a pas de
--             centre : une zone de genjutsu, une nappe de brouillard.
--
-- Un message perdu n'a aucune consequence : chaque effet porte sa propre fin
-- (voir le catalogue). Il n'y a pas d'ordre d'arret a rater.

if not CLIENT then return end

ARK_FX = ARK_FX or {}

net.Receive("ARK_FX", function()
    local numero = net.ReadUInt(ARK_FX.BITS_PRESET)
    local force  = net.ReadUInt(8) / 255

    local duree
    if net.ReadBool() then duree = net.ReadFloat() end

    local nom = ARK_FX.ParNumero[numero]
    if not nom then return end

    if net.ReadBool() then
        local pos   = net.ReadVector()
        local rayon = net.ReadUInt(13)
        local att   = net.ReadUInt(2)

        local ply = LocalPlayer()
        if not IsValid(ply) then return end

        local d = ply:GetPos():Distance(pos)
        if d >= rayon then return end

        if att == 1 then            -- CARREE
            local k = 1 - d / rayon
            force = force * k * k
        elseif att ~= 2 then        -- LINEAIRE (2 = PLATE, on ne touche a rien)
            force = force * (1 - d / rayon)
        end

        -- En dessous, l'effet ne se voit pas mais couterait quand meme une
        -- copie d'ecran par frame. On n'ouvre pas le moteur pour ca.
        if force < 0.04 then return end
    end

    ARK_FX.JouerLocal(nom, force, duree)
end)

-- ── L'ATELIER ──────────────────────────────────────────────────────────────
--
-- Regler un effet en lisant des nombres ne marche pas : il faut le voir. La
-- commande joue n'importe quelle entree du catalogue sur soi, tout de suite.
--
--   ark_fx souffle
--   ark_fx genjutsu 1 8      (force 1, duree totale 8 s)
--   ark_fx                   (ouvre l'atelier)
concommand.Add("ark_fx", function(ply, cmd, args)
    local nom = args[1]

    -- Sans argument, on ouvre l'atelier plutot que d'imprimer une liste : un
    -- effet d'ecran ne se choisit pas sur un nom, il se choisit en le voyant.
    if not nom or nom == "" then
        if ARK_FX.OuvrirAtelier then
            ARK_FX.OuvrirAtelier()
        else
            MsgC(Color(255, 120, 120), "[ARK_FX] atelier indisponible.\n")
        end
        return
    end

    if not ARK_FX.Presets[nom] then
        MsgC(Color(255, 120, 120), "[ARK_FX] effet inconnu : " .. nom .. "\n")
        return
    end

    ARK_FX.JouerLocal(nom, tonumber(args[2]) or 1, tonumber(args[3]))
end, function(cmd, args)
    local out, debut = {}, string.Trim(args or ""):lower()
    for i = 1, #ARK_FX.ParNumero do
        local n = ARK_FX.ParNumero[i]
        if debut == "" or n:find(debut, 1, true) == 1 then
            out[#out + 1] = "ark_fx " .. n
        end
    end
    return out
end, "Joue un effet d'ecran sur soi. Sans argument : ouvre l'atelier.")

concommand.Add("ark_fx_stop", function()
    ARK_FX.ToutCouper()
end, nil, "Coupe tous les effets d'ecran en cours.")

