-- oink.industries
-- lua source: lua/marnal_releve_sh.lua
-- Reglages communs au serveur et aux joueurs.
MarnalReleve = MarnalReleve or {}
MarnalReleve.VERSION = 1
MarnalReleve.MAX_FENETRES = 30
MarnalReleve.MAX_GELS = 10
MarnalReleve.MAX_ERREURS = 4
MarnalReleve.MAX_ARMES = 14 -- armes differentes par envoi ; 0 = aucune, 15 = autre
MarnalReleve.TAILLE_ERREUR = 400
MarnalReleve.Actif = CreateConVar("marnal_releve", "1", FCVAR_REPLICATED, "Releve de performance de la carte (0 = coupe)", 0, 1)

