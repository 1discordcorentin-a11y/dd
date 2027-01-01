-- oink.industries
-- lua source: addons/lp_annonces/lua/autorun/lp_annonces.lua
LPAnnonces = LPAnnonces or {}
local A = LPAnnonces

-- Chaque famille remplace son état précédent pour la même personne.
A.Types = {
    recherche = { titre = "Avis de recherche", famille = "avis", icone = "search", couleur = "Rouge" },
    fin_recherche = { titre = "Avis de recherche levé", famille = "avis", icone = "check", couleur = "Vert" },
    mandat = { titre = "Mandat de perquisition", famille = "mandat", icone = "file", couleur = "Faim" },
    arrestation = { titre = "Arrestation", famille = "prison", icone = "lock", couleur = "Armure" },
    liberation = { titre = "Remise en liberté", famille = "prison", icone = "unlock", couleur = "Vert" },
    deces = { titre = "Décès en détention", famille = "prison", icone = "skull", couleur = "TexteGris" },
}

if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("lp_annonces/sh_config.lua")
    AddCSLuaFile("lp_annonces/cl_bandeau.lua")
    AddCSLuaFile("lp_annonces/cl_admin.lua")
end
include("lp_annonces/sh_config.lua")

if SERVER then
    include("lp_annonces/sv_config.lua")
    util.AddNetworkString("LPAnnonces.Avis")

    -- Appelé au point de diffusion, après les éventuelles décisions de silence.
    function A.Publier(typeAvis, cible, motif, secondes, destinataires)
        if not A.Types[typeAvis] or not IsValid(cible) or not cible:IsPlayer() then return false end
        local cfg = A.Config[typeAvis]
        -- true signifie « traité », même en cas de silence voulu. Sinon DarkRP
        -- réafficherait son ancien message au centre de l'écran.
        if not cfg.actif then return true end
        destinataires = A.Filtrer(cfg.public, cible, destinataires)
        if istable(destinataires) and #destinataires == 0 then return true end
        motif = string.Trim(tostring(motif or ""):gsub("%c", " "))
        motif = utf8.force(string.sub(motif, 1, 384))
        secondes = math.Clamp(math.ceil(tonumber(secondes) or 0), 0, 4294967295)
        net.Start("LPAnnonces.Avis")
        net.WriteString(typeAvis)
        net.WriteUInt(cible:UserID(), 32)
        net.WriteString(motif)
        net.WriteUInt(secondes, 32)
        if destinataires then net.Send(destinataires) else net.Broadcast() end
        hook.Run("LPAnnonces_Publiee", typeAvis, cible, motif, secondes, destinataires)
        return true
    end
else
    include("lp_annonces/cl_bandeau.lua")
    include("lp_annonces/cl_admin.lua")
end

