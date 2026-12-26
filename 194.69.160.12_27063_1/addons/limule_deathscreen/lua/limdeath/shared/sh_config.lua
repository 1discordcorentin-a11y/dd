-- oink.industries
-- lua source: addons/limule_deathscreen/lua/limdeath/shared/sh_config.lua
-- limule_deathscreen — valeurs de depart. Le delai et la duree du maintien se reglent aussi en jeu (sh_serverconfig.lua).

LimDeath = LimDeath or {}
LimDeath.Config = LimDeath.Config or {}

local C = LimDeath.Config

-- ManageRespawn a false si un round system gere deja le respawn.
C.ManageRespawn = true
C.RespawnTime   = 12

C.HoldToRespawn = true
C.HoldTime      = 1.8

-- Par defaut : titre, ligne "tue par", decompte, citation.
C.ShowCause        = true  -- phrase sous le titre : de quoi on est mort
C.ShowQuote        = true  -- citation en bas d'ecran

-- Premiere personne, la vision se retrecit, puis le noir tombe.
C.FirstPerson    = true
C.BlackoutDelay  = 0.9 -- temps a la premiere personne avant le fondu
C.BlackoutTime   = 0.6 -- duree du fondu ; noir complet a Delay + Time (1.5s)

-- Ambiance
C.Desaturate = true -- l'image perd ses couleurs
C.Blur       = true -- flou de mouvement
C.Glow       = true  -- l'ecran blanchit pendant le maintien de la touche

-- DSP du moteur. 31 = sourd facon sous l'eau ; 0 a 133, voir le README.
C.MuffleSound = true
C.MuffleDSP   = 31

-- Écrit tel quel : l'écran ne met plus rien en capitales.
C.Title = "Tombé au combat"

-- Grand titre et grands chiffres du décompte (56 et 40 de la lib, comme l'écran validé). false : les deux en 24,
-- la plus grande des tailles de police mesurées en jeu.
C.BigTitle = true

-- Secondes apres la mort. 0 = automatique, cale sur la ligne "tue par".
C.SoundTextDelay = 0

-- Chemins relatifs a sound/. Vide = rien ne joue.
C.Sounds = {
    Death   = "limdeath/fadein.wav",                -- a l'instant de la mort
    Text    = "limdeath/endfadein.wav",             -- quand les textes apparaissent
    Ambient = "limdeath/backgroundafterfadein.wav", -- en boucle, apres Text
    Respawn = "limdeath/respawn.wav",               -- des que le maintien est complet
    Tick    = "",                                   -- chaque seconde des 5 dernieres
    Ready   = "",                                   -- fin du decompte
}

C.Quotes = {
    { text = "La guerre est le domaine de l'incertitude.",                                   author = "Carl von Clausewitz" },
    { text = "La guerre est la simple continuation de la politique par d'autres moyens.",    author = "Carl von Clausewitz" },
    { text = "Tout est très simple à la guerre, mais le plus simple est difficile.",         author = "Carl von Clausewitz" },
    { text = "Ils font un désert et ils appellent cela la paix.",                            author = "Tacite" },
    { text = "La suprême habileté consiste à vaincre sans combattre.",                       author = "Sun Tzu" },
    { text = "Toute guerre est fondée sur la tromperie.",                                    author = "Sun Tzu" },
    { text = "Connais ton ennemi et connais-toi toi-même.",                                  author = "Sun Tzu" },
    { text = "Une armée sans vivres est une armée déjà vaincue.",                            author = "Sun Tzu" },
    { text = "Il est doux et honorable de mourir pour sa patrie.",                           author = "Horace" },
    { text = "Le sort en est jeté.",                                                         author = "Jules César" },
    { text = "Les hommes croient volontiers ce qu'ils désirent.",                            author = "Jules César" },
    { text = "Le secret du bonheur est la liberté, celui de la liberté le courage.",         author = "Thucydide" },
    { text = "Les forts font ce qu'ils peuvent, les faibles subissent ce qu'ils doivent.",   author = "Thucydide" },
    { text = "Nul n'est assez fou pour préférer la guerre à la paix.",                       author = "Hérodote" },
    { text = "Qui veut la paix prépare la guerre.",                                          author = "Végèce" },
    { text = "Le courage vaut mieux que le nombre.",                                         author = "Végèce" },
    { text = "Un soldat se bat pour un bout de ruban coloré.",                               author = "Napoléon Bonaparte" },
    { text = "La victoire appartient au plus persévérant.",                                  author = "Napoléon Bonaparte" },
    { text = "Le moral est aux forces physiques ce que trois est à un.",                     author = "Napoléon Bonaparte" },
    { text = "On ne s'appuie que sur ce qui résiste.",                                       author = "Napoléon Bonaparte" },
    { text = "Aucun plan ne survit au contact de l'ennemi.",                                 author = "Helmuth von Moltke" },
    { text = "La guerre est trop sérieuse pour la confier à des militaires.",                author = "Georges Clemenceau" },
    { text = "Mon centre cède, ma droite recule. Situation excellente. J'attaque.",          author = "Ferdinand Foch" },
    { text = "Il est bon que la guerre soit si terrible, sans quoi nous l'aimerions trop.",  author = "Robert E. Lee" },
    { text = "La guerre, c'est l'enfer.",                                                    author = "William T. Sherman" },
    { text = "La guerre est une chose trop grave pour être laissée au hasard.",              author = "Anonyme" },
    { text = "Encore une victoire comme celle-là et je suis perdu.",                         author = "Pyrrhus" },
    { text = "La première victime de la guerre, c'est la vérité.",                           author = "Anonyme" },
    { text = "Il est plus facile de commencer une guerre que de la finir.",                  author = "Anonyme" },
    { text = "La guerre se décide chez les vieillards et se paie chez les jeunes.",          author = "Anonyme" },
    { text = "Le courage, c'est de tenir une minute de plus.",                               author = "Anonyme" },
    { text = "Vieux soldats ne meurent jamais, ils s'effacent.",                             author = "Ballade de caserne" },
    { text = "On ne gagne pas une tranchée, on l'occupe un moment.",                         author = "Anonyme" },
    { text = "Adieu la vie, adieu l'amour, adieu toutes les femmes.",                        author = "Chanson de Craonne, 1917" },
    { text = "Ceux qui tombent ne vieilliront pas.",                                         author = "Inscription, cimetière militaire" },
    { text = "Ici reposent des hommes qui n'ont pas choisi.",                                author = "Inscription, cimetière militaire" },
    { text = "Passant, va dire au pays que nous sommes tombés à son ordre.",                 author = "Simonide de Céos" },
    { text = "Reviens avec ton bouclier, ou dessus.",                                        author = "Mère spartiate" },
    { text = "Deux armées, c'est un seul grand suicide.",                                    author = "Victor Hugo" },
    { text = "La guerre est une invention barbare qu'il faudra bien abolir.",                author = "Victor Hugo" },
    { text = "Le canon ne fait pas de discours.",                                            author = "Carnet d'un fantassin, 1940" },
    { text = "On n'est jamais assez loin de la ligne de front.",                             author = "Carnet d'un fantassin, 1944" },
    { text = "Le silence après la canonnade est le pire de tout.",                           author = "Carnet d'un fantassin, 1943" },
    { text = "On compte les jours, puis on compte les hommes.",                              author = "Carnet d'un fantassin, 1942" },
    { text = "Trois semaines qu'il pleut. La boue tue plus que l'acier.",                    author = "Carnet d'un fantassin, 1944" },
    { text = "La relève n'arrive jamais quand on l'attend.",                                 author = "Carnet d'un fantassin, 1941" },
    { text = "On s'habitue au bruit. Jamais à l'attente.",                                   author = "Carnet d'un fantassin, 1943" },
    { text = "J'ai appris à dormir debout et à me réveiller en courant.",                    author = "Carnet d'un fantassin, 1944" },
    { text = "Le pain était dur, la nuit encore plus.",                                      author = "Carnet d'un fantassin, 1942" },
    { text = "On enterre vite, on écrit lentement.",                                         author = "Carnet d'un fantassin, 1945" },
    { text = "Rien ne prépare au premier mort qu'on connaît.",                               author = "Carnet d'un fantassin, 1943" },
    { text = "Le front, c'est là où les cartes s'arrêtent d'être justes.",                   author = "Carnet d'un fantassin, 1944" },
    { text = "La mort ça fait mal. Je crois. A tester.",                                     author = "Limule" },
}

-- Cause de la mort -> ligne affichee sous le titre.
C.Causes = {
    explosion = {
        "Déchiqueté par un éclat",
        "Soufflé par la déflagration",
        "L'explosion ne vous a rien laissé",
        "Démembré, il ne reste rien de vous"
    },
    fire = {
        "Brûlé vif",
        "Les flammes ont eu le dernier mot",
        "Parti en fumée",
    },
    gas = {
        "Asphyxié par les gaz",
        "Suffoqué",
        "Les poumons brûlés par le gaz",
    },
    drown = {
        "Noyé",
        "L'eau vous a pris",
        "Coulé à pic",
    },
    fall = {
        "La chute a été fatale",
        "Tombé de trop haut",
        "Mort dans la chute",
    },
    crush = {
        "Vous avez fini écrasé",
        "Écrasé, tout simplement",
        "Broyé sous le poids",
    },
    vehicle = {
        "Fauché par un véhicule",
        "Renversé",
        "Percuté de plein fouet",
    },
    melee = {
        "Achevé à l'arme blanche",
        "La lame a été plus rapide",
        "Réglé au corps à corps",
    },
    bullet = {
        "Touché",
        "Une balle a suffi",
        "Le tir vous a trouvé",
    },
    suicide = {
        "Mort de sa propre main",
        "Vous n'avez eu besoin de personne",
        "Vous vous êtes chargé du travail",
    },
    world = {
        "Le champ de bataille a eu raison de vous",
        "Le front ne pardonne rien",
        "La guerre vous a rattrapé",
    },
    unknown = {
        "Porté disparu au combat",
        "Personne ne saura comment",
        "Tombé, sans témoin",
    },
}

