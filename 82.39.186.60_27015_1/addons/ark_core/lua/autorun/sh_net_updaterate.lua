-- oink.industries
-- lua source: addons/ark_core/lua/autorun/sh_net_updaterate.lua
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
-- Fenetre d'interpolation client (voir FLUIDITE-ENTITES.md §1 et §4).
--
-- Le client interpole les entites avec une fenetre de
--   TICKS_TO_TIME( TIME_TO_TICKS( max(cl_interp, cl_interp_ratio / cl_updaterate) ) + 1 )
-- ou cl_updaterate est borne par sv_minupdaterate / sv_maxupdaterate.
-- Sur un serveur a 20 ticks qui laisse sv_maxupdaterate a 66, un client GMod par
-- defaut (cl_interp 0, cl_interp_ratio 1, cl_updaterate 66) obtient 1/66 s ->
-- arrondi a 0 tick, +1 = UN SEUL tick = 50 ms = exactement l'ecart entre deux
-- echantillons. Zero marge : des que le rendu depasse le dernier echantillon,
-- l'entite se fige jusqu'au snapshot suivant -> avance / pause / avance a 20 Hz,
-- visible sur tout ce qui va vite (projectiles), meme parfaitement interpole.
--
-- Caler sv_maxupdaterate sur le tickrate reel ne change rien au trafic (le
-- serveur n'envoie de toute facon qu'un snapshot par frame) mais donne a tous
-- les clients une fenetre >= 2 ticks. Desactive par defaut : A/B live via
--   ark_net_updaterate_sync 1   (et 0 pour restaurer les valeurs d'origine)
-- Diagnostic cote client : ark_net_lerp

if SERVER then
    local cv = CreateConVar("ark_net_updaterate_sync", "0", { FCVAR_ARCHIVE, FCVAR_NOTIFY },
        "1 = cale sv_maxupdaterate sur le tickrate reel (fenetre d'interpolation client >= 2 ticks). 0 = valeurs d'origine.",
        0, 1)

    local saved = nil

    local function Apply(on)
        local maxCv = GetConVar("sv_maxupdaterate")
        local minCv = GetConVar("sv_minupdaterate")
        if not maxCv or not minCv then return end

        if on then
            local tick = math.Round(1 / engine.TickInterval())
            if not saved then
                saved = { max = maxCv:GetInt(), min = minCv:GetInt() }
            end
            if minCv:GetInt() > tick then minCv:SetInt(tick) end
            maxCv:SetInt(tick)
            print(string.format("[ARK Net] sv_maxupdaterate %d -> %d (tickrate %d)", saved.max, tick, tick))
        elseif saved then
            maxCv:SetInt(saved.max)
            minCv:SetInt(saved.min)
            print(string.format("[ARK Net] sv_maxupdaterate restaure a %d", saved.max))
            saved = nil
        end
    end

    cvars.AddChangeCallback("ark_net_updaterate_sync", function(_, _, new)
        Apply(tonumber(new) == 1)
    end, "ARK_NetUpdaterate")

    hook.Add("InitPostEntity", "ARK_NetUpdaterate_Init", function()
        if cv:GetBool() then Apply(true) end
    end)
end

if CLIENT then
    local function Num(name, default)
        local c = GetConVar(name)
        return c and c:GetFloat() or default
    end

    concommand.Add("ark_net_lerp", function()
        local tick     = engine.TickInterval()
        local interp   = Num("cl_interp", 0)
        local ratio    = math.Clamp(Num("cl_interp_ratio", 1),
                                    Num("sv_client_min_interp_ratio", 1),
                                    Num("sv_client_max_interp_ratio", 5))
        local upd      = math.Clamp(Num("cl_updaterate", 66),
                                    Num("sv_minupdaterate", 10),
                                    Num("sv_maxupdaterate", 66))
        local want     = math.max(interp, ratio / upd)
        local ticks    = math.floor(0.5 + want / tick) + 1
        local ms       = ticks * tick * 1000

        print(string.format("[ARK Net] serveur %d ticks/s | cl_interp %.3f | cl_interp_ratio %g | cl_updaterate %g (borne par sv_maxupdaterate %g)",
            math.Round(1 / tick), interp, ratio, upd, Num("sv_maxupdaterate", 66)))
        print(string.format("[ARK Net] fenetre d'interpolation = %d tick(s) = %.0f ms  ->  %s",
            ticks, ms, ticks >= 2 and "OK (>= 2 ticks)" or "TROP COURTE : 1 tick = zero marge, les entites avancent par a-coups"))
    end)
end

