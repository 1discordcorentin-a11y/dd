-- oink.industries
-- lua source: addons/kvn_duplicateur/lua/kvn_duplicateur/sh_config.lua





KvnDupe = KvnDupe or {}
KvnDupe.Config = KvnDupe.Config or {}
local C = KvnDupe.Config

C.Outil = "kvn_duplicateur"
C.Nom = "Duplicateur"
C.Dossier = "kvn_duplicateur"





C.ObjetsMax = 1000



C.LiaisonsMax = 1000
C.LiaisonsCollage = 200
C.LiaisonsParObjet = 4


C.RefusDeSuite = 3



C.EtendueMax = 4000
C.HauteurMax = 3000

C.ExtrasMax = 40
C.ExtraValeurMax = 512
C.ModeleMax = 160
C.NomMax = 40



C.TexteMax = 400 * 1024
C.EnvoiMax = 60 * 1024
C.LigneMax = 8 * 1024



C.RayonMin = 40

C.RayonMax = 4000
C.RayonDefaut = 300
C.RayonPas = 20




C.DistanceMax = 1500
C.HauteurReglageMax = 500



C.ParPasse = 8
C.LiaisonsParPasse = 20
C.Passe = 0.05

C.BudgetPasse = 0.004
C.FileMax = 12

C.DelaiCopie = 0.5
C.DelaiCollage = 3
C.DelaiEnvoi = 2



C.ModelesMax = 150
C.ModelesNouveauxMax = 120
C.ModelesFenetre = 600



C.ApercuMax = 200
C.ApercuParImage = 12







C.Classes = {
	prop_physics = true,
	keypad = true,
	sammyservers_textscreen = true,
	gmod_button = true,
}


C.ClasseProp = "prop_physics"


C.RendusPermis = { [0] = true, [1] = true, [2] = true, [3] = true, [4] = true, [5] = true, [8] = true, [9] = true }
C.EffetMax = 24

