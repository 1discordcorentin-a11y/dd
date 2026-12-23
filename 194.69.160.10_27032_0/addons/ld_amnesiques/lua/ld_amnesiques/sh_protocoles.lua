-- oink.industries
-- lua source: addons/ld_amnesiques/lua/ld_amnesiques/sh_protocoles.lua
local A = LDAmnesiques

A.Minutes = {A = 15, B = 120, H = 10, I = 10}
A.InjectTime = 1.2
A.MaxContext = 180 -- octets UTF-8
A.Order = {"A", "B", "C", "D", "E", "F", "G", "H", "I"}
A.Grades = {[1] = "Chercheur junior", [3] = "Chercheur confirmé", [5] = "Chercheur principal",
    [7] = "Responsable de programme", [9] = "Chef de division"}
A.Devices = {injecteur = "Injection", spray = "Pulvérisation", lanceur = "Impact de capsule"}
A.Classes = {ld_amnesiques_injecteur = "injecteur", ld_amnesiques_spray = "spray", ld_amnesiques_lanceur = "lanceur"}
A.RemoteProtocols = {A = true, E = true, G = true}
A.Protocols = {
    A = {name = "Oubli immédiat", grade = 1, color = Color(216, 135, 105),
        effect = "Les %d minutes précédant l’administration ont disparu de votre mémoire. Vos souvenirs plus anciens restent intacts."},
    B = {name = "Oubli récent étendu", grade = 3, color = Color(200, 99, 94),
        effect = "Vous avez oublié les %d minutes précédant l’administration. Vous vous souvenez de ce qui s’est passé avant cette période."},
    C = {name = "Effacement sélectif", grade = 5, color = Color(196, 125, 151),
        field = "Événements à effacer", example = "Ex. Le briefing et la découverte dans le sas.",
        effect = "Vous avez oublié les événements désignés. Les souvenirs qui les précèdent, les séparent et les suivent restent accessibles."},
    D = {name = "Effacement du passé ancien", grade = 7, color = Color(187, 99, 115),
        field = "Dernier repère du passé effacé", example = "Ex. Votre arrivée sur le site, incluse.",
        effect = "Votre passé depuis la naissance jusqu’au repère indiqué est effacé. Vous vous souvenez de ce qui s’est passé ensuite."},
    E = {name = "Atténuation émotionnelle", grade = 1, color = Color(163, 142, 205),
        field = "Souvenir ou sujet concerné", example = "Ex. L’alarme entendue pendant l’évacuation.",
        effect = "Vous vous souvenez des faits. Lorsque vous évoquez le sujet indiqué, l’émotion qui lui était associée paraît lointaine."},
    F = {name = "Effacement identitaire", grade = 9, color = Color(199, 83, 86),
        effect = "Votre nom, votre parcours et vos liens personnels vous échappent. Vous pouvez encore parler, agir et utiliser vos savoir-faire."},
    G = {name = "Mise en doute", grade = 3, color = Color(151, 131, 197),
        field = "Souvenir à rendre incertain", example = "Ex. Le visage aperçu à travers la vitre.",
        effect = "Vous vous rappelez le souvenir indiqué, mais vous doutez de sa fiabilité. Les autres souvenirs restent aussi fiables qu’avant."},
    H = {name = "Amnésie antérograde", grade = 7, color = Color(215, 158, 76),
        effect = "Pendant %d minutes, vous pouvez réagir à ce que vous vivez, sans en garder de souvenir durable. Votre passé reste accessible.",
        ending = "Vous formez de nouveaux souvenirs. La période écoulée depuis l’administration reste absente de votre mémoire."},
    I = {name = "Blocage temporaire du rappel", grade = 5, color = Color(222, 176, 99),
        effect = "Pendant %d minutes, vos souvenirs antérieurs sont inaccessibles. Vous pouvez mémoriser ce que vous vivez maintenant.",
        ending = "Vous retrouvez l’accès aux souvenirs qui étaient temporairement bloqués."},
}

-- Consigne du protocole (id string), commune au dossier, à la confirmation et au patient.
function A.Instruction(id)
    local protocol = A.Protocols[id]
    return A.Minutes[id] and string.format(protocol.effect, A.Minutes[id]) or protocol.effect
end

-- Renvoie le grade scientifique du joueur (0 = assistant, nil = autre métier).
function A.Grade(ply)
    local job = RPExtraTeams and RPExtraTeams[ply:Team()]
    if not job or job.category ~= "Scientifique" then return end
    if job.command == "assistant" then return 0 end
    if job.command == "superviseur" then return 9 end
    return tonumber(string.match(job.command or "", "^sci_%a%a%a_(%d%d)$"))
end

-- Vérifie le couple appareil/classe pour le métier actuel. Renvoie bool, motif français.
function A.Allowed(ply, device, id)
    local protocol = A.Protocols[id]
    if not protocol or not A.Devices[device] then return false, "Protocole inconnu." end
    if ply:IsSuperAdmin() then return true end
    if device ~= "injecteur" and not A.RemoteProtocols[id] then return false, "Injecteur requis." end
    if device == "spray" then return true end
    local job = RPExtraTeams and RPExtraTeams[ply:Team()]
    if device ~= "injecteur" and job and (job.category == "Sécurité" or job.command == "administrateur") then
        return true
    end
    if (A.Grade(ply) or -1) >= protocol.grade then return true end
    return false, "Habilitation requise · " .. A.Grades[protocol.grade]
end

-- Droit de retrait sans carte limité aux deux appareils de ce catalogue.
function A.ArmoryAccess(ply, armory, item)
    if not armory or armory.id ~= "securite" then return false end
    local device = item and A.Classes[item.class] or nil
    if item and device ~= "spray" and device ~= "lanceur" then return false end
    return A.Allowed(ply, device or "spray", "A")
end

