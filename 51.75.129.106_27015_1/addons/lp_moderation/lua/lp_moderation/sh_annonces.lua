-- oink.industries
-- lua source: addons/lp_moderation/lua/lp_moderation/sh_annonces.lua
local A = { MaxCaracteres = 240, Duree = 15 }
LPMod.Annonces = A
A.MaxOctets = A.MaxCaracteres * 4

function A.Valider(texte)
    if #texte > A.MaxOctets then return nil, "Le message est trop long." end
    texte = string.Trim((texte:gsub("[%c%s]+", " ")))
    local n = utf8.len(texte)
    if not n then return nil, "Le message contient des caractères invalides." end
    if n == 0 then return nil, "Écris un message à diffuser.", n end
    if n > A.MaxCaracteres then return nil, "Le message est trop long.", n end
    return texte, nil, n
end

