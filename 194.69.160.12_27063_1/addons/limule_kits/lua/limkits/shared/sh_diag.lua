-- oink.industries
-- lua source: addons/limule_kits/lua/limkits/shared/sh_diag.lua
--[[ limule_kits — diagnostic de l'armurerie.

     Sert a repondre en jeu a la seule question qui compte quand un joueur dit
     "je ne vois aucune arme" : est-ce que SA config est arrivee, ou est-ce que
     son grade n'a rien de configure ? Les deux se soignent differemment.

       - client : lbdh_kits_diag           (dans sa console, resultat chez lui)
       - serveur : lbdh_kits_diag <pseudo> (console serveur / RCON, admin only)

     Comparer les deux sorties designe le coupable : des chiffres differents
     entre client et serveur = probleme de synchronisation ; des chiffres
     identiques et a zero = job absent de la config des kits. ]]

LimKits = LimKits or {}

-- Compte les armes autorisees d'un joueur, par categorie du catalogue.
local function summarise(ply)
    local allowed = LimKits:GetAllowedWeapons(ply)
    local counts = { primary = 0, secondary = 0, equipment = 0, inconnue = 0 }
    local total = 0

    for class in pairs(allowed) do
        total = total + 1
        local data = LimKits.Config.WeaponDatabase[class]
        if not data then
            counts.inconnue = counts.inconnue + 1
        else
            local cat = data.category or "equipment"
            counts[cat] = (counts[cat] or 0) + 1
        end
    end

    return total, counts
end

local function report(ply, say)
    local total, counts = summarise(ply)

    say("--- LimKits : diagnostic armurerie ---")
    say("  joueur          : " .. ply:Nick())
    say("  job detecte     : " .. (LimKits.GetJobName(ply) ~= "" and LimKits.GetJobName(ply) or "(aucun)"))
    say("  niveau          : " .. LimKits:GetPlayerLevel(ply))
    say("  catalogue       : " .. table.Count(LimKits.Config.WeaponDatabase or {}) .. " armes")
    say("  jobs configures : " .. table.Count(LimKits.Config.JobAllowedWeapons or {}))
    say("  autorisees      : " .. total .. "  (principale " .. counts.primary ..
        ", secondaire " .. counts.secondary .. ", equipement " .. counts.equipment ..
        ", hors catalogue " .. counts.inconnue .. ")")

    if CLIENT then
        -- "kits" nommement : savoir qu'une AUTRE config est arrivee ne dit rien
        -- sur celle qui alimente l'armurerie.
        -- Config v3 « limkits » (11/11) : LimKits.ConfigRecue est posé par son onApply à l'arrivée des valeurs.
        local synced = LimKits.ConfigRecue and "OUI" or "NON"
        say("  config kits recue du serveur : " .. synced)
        if synced == "NON" then
            say("  >> La config n'est jamais arrivee : c'est un probleme de synchronisation,")
            say("     pas de configuration. Reconnectez-vous et signalez-le a un admin.")
        elseif total == 0 then
            say("  >> Config recue mais aucune arme pour ce job : le grade n'est pas")
            say("     configure (limule_menu > Armurerie > Configuration > Armes autorisees par job).")
        end
    elseif total == 0 then
        say("  >> Aucune arme cote SERVEUR pour ce job : a configurer dans limule_menu > Armurerie >")
        say("     Configuration > 'Armes autorisees par job'.")
    end
end

if CLIENT then
    concommand.Add("lbdh_kits_diag", function()
        report(LocalPlayer(), function(line) MsgC(Color(210, 160, 50), line .. "\n") end)
    end)
else
    concommand.Add("lbdh_kits_diag", function(caller, _, args)
        -- Console serveur (caller invalide) ou admin uniquement.
        if IsValid(caller) and not caller:IsAdmin() then return end

        local say = function(line)
            if IsValid(caller) then caller:PrintMessage(HUD_PRINTCONSOLE, line) else MsgC(Color(210, 160, 50), line .. "\n") end
        end

        local needle = string.lower(args[1] or "")
        if needle == "" then
            if IsValid(caller) then report(caller, say) else say("Usage : lbdh_kits_diag <pseudo>") end
            return
        end

        local found = false
        for _, ply in ipairs(player.GetAll()) do
            if string.find(string.lower(ply:Nick()), needle, 1, true) then
                report(ply, say)
                found = true
            end
        end

        if not found then say("[LimKits] Aucun joueur ne correspond a '" .. needle .. "'.") end
    end)
end

