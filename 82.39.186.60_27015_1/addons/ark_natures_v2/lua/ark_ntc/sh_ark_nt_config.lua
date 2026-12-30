-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_ntc/sh_ark_nt_config.lua
-- ───────────────────────────────────────────────────────────────
-- Jutsus de nature (Katon, Doton, Raiton, Suiton, Futon) : réglages
--
-- Le code des jutsus est celui du serveur d'origine, chargé tel quel
-- (lua/ark_nt/natures). Ce fichier ne règle que la frontière avec GMod :
-- unités, capsule des persos, réseau, garde-fous.
-- Toutes les distances du code d'origine sont en cm d'Unreal (X avant,
-- Y droite, Z haut) ; ECHELLE les ramène aux unités Source.
-- ───────────────────────────────────────────────────────────────

ARK_NTC = ARK_NTC or {}
local C = ARK_NTC.Config or {}      -- même table : un rechargement à chaud reste vu des autres fichiers
ARK_NTC.Config = C

-- Échelle d'Unreal (cm) -> Source (u) : celle des auto-attaques
C.ECHELLE = (ARK_AA and ARK_AA.Config and ARK_AA.Config.ECHELLE) or 0.453

-- Capsule du perso d'origine : GetLocation() = centre de capsule, 88 cm
-- au-dessus des pieds ; rayon 42 cm (comme ark_auto_attaques)
C.CENTRE = 88
C.CAPSULE = {rayon = 42, demi = 88}

-- Gravité du monde d'Unreal (cm/s²) et gravité par défaut d'un perso
-- (CharacterSimple:ResetGravity d'origine : 1,5)
C.GRAVITE_UE = 980
C.GRAVITE_PERSO = 1.5

-- Écarts assumés (voir rapports/runtime.md)
C.BLOQUER_SI_EFFET = true      -- étourdi / silence / projeté / mort : pas de lancement
C.HOOK_TAKEDAMAGE = true       -- le hook « TakeDamage » attendu par les jutsus est appelé à chaque dégât
C.DEGATS = 1.0                 -- multiplicateur des dégâts (1 = valeurs d'origine)

-- Chakra : pris au système du serveur s'il existe (ARK_GetChakra / ARK_SetChakra),
-- sinon NW « Ark_Chakra » / « Ark_MaxChakra » (lues par ark_hud)
C.CHAKRA_MAX = 500
C.REGEN_CHAKRA = 5             -- par seconde, seulement sans système de chakra externe

-- Réseau : garde-fous côté serveur
C.ANTISPAM = {
    lancer = 0.15,             -- s entre deux lancements d'un même joueur
    rafale = 20,               -- lancements au plus sur « fenetre » s
    fenetre = 10,
    messages = 90,             -- messages client -> serveur par seconde au plus
    octets = 24000,            -- taille maxi d'un message client
    octets_seconde = 48000,    -- octets client -> serveur par seconde au plus, par joueur
    execution = 3,             -- s pour que le client renvoie la visée d'un jutsu
}
C.PORTEE_ARGS = 60000          -- cm : une position envoyée par un client doit être à moins de ça du lanceur
C.PORTEE_AUTORITE = 12000      -- cm : une hitbox pilotée par un client reste à moins de ça de son lanceur

-- Simulation serveur
C.TICK_HITBOX = 0.033          -- 30 Hz, comme les hitbox d'origine
C.SYNC_ACTEURS = 0.05          -- s entre deux positions envoyées aux clients (acteurs en mouvement)
C.GRACE_MONDE = 90             -- cm : un projectile ne touche pas le décor avant de s'être éloigné de son point de départ

-- Projectiles « CharacterSimple » (ABP cuits, illisibles) : mouvement déduit
-- des événements d'origine (SetSpeed, SetMoveDirection, SetDriveMode…)
C.PROJECTILE = {
    hauteur = 100,             -- cm au-dessus du sol sans SetHeightStep
    rayon = 60,                -- cm : capsule touchable (collision Normal)
    montee = 60,               -- cm de marche franchissable
}

-- Écran (SetPostProcessMaterial d'origine) : le matériau est livré comme système PCF (table VFX,
-- ex. M_Vfx_water -> arkaia_nt_m_vfx_water), collé à la vue par cl_ark_nt_hud.lua ; plus d'overlay Lua

-- Os d'origine (squelette Arkaïa) -> os ValveBiped
C.OS = {
    Head = "ValveBiped.Bip01_Head1",
    Mouth = "ValveBiped.Bip01_Head1",
    LeftHand = "ValveBiped.Bip01_L_Hand",
    RightHand = "ValveBiped.Bip01_R_Hand",
    Spine1 = "ValveBiped.Bip01_Spine1",
    Spine = "ValveBiped.Bip01_Spine",
    LeftFoot = "ValveBiped.Bip01_L_Foot",
    RightFoot = "ValveBiped.Bip01_R_Foot",
    Pelvis = "ValveBiped.Bip01_Pelvis",
}
-- décalage (cm, repère du perso) quand l'os est introuvable
C.OS_DEFAUT = {
    Head = {0, 0, 70}, Mouth = {12, 0, 62}, LeftHand = {30, -25, 20}, RightHand = {30, 25, 20},
    Spine1 = {0, 0, 30}, Spine = {0, 0, 15}, LeftFoot = {0, -12, -85}, RightFoot = {0, 12, -85}, Pelvis = {0, 0, 0},
}

-- Modèle d'anims des natures (séquences absentes des modèles joueur) : ajouté
-- aux modèles proxy d'ark_auto_attaques au chargement
C.MODELE_ANIMS = "models/ark_nt/ark_nt_anims.mdl"

-- Ordre des natures (arme de test, liste)
C.NATURES = {"Raiton"}

-- Journal : une ligne par asset manquant (jamais d'erreur Lua)
C.JOURNAL_ASSETS = true

