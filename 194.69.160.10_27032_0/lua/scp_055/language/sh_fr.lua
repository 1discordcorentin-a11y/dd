-- oink.industries
-- lua source: lua/scp_055/language/sh_fr.lua
-- SCP-055, A representation of a paranormal object on a fictional series on the game Garry's Mod.
-- Copyright (C) 2023  MrMarrant aka BIBI.

-- This program is free software: you can redistribute it and/or modify
-- it under the terms of the GNU General Public License as published by
-- the Free Software Foundation, either version 3 of the License, or
-- (at your option) any later version.

-- This program is distributed in the hope that it will be useful,
-- but WITHOUT ANY WARRANTY; without even the implied warranty of
-- MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
-- GNU General Public License for more details.

-- You should have received a copy of the GNU General Public License
-- along with this program.  If not, see <https://www.gnu.org/licenses/>.

local LANG_FR = {
    enter = "ENTRER",
    quit = "QUITTER",
    not055 = "Ce n'est pas toi",
    notstupid = "Ce n'est pas stupide",
    notalone = "Ce n'est pas seul",
    isalive = "Ce n'est pas vivant",

    introtalkevent_1 = "Et j'ai entendu comme le bruit du tonnerre",
    introtalkevent_2 = "Une des quatre bêtes disant viens et regardes",
    introtalkevent_3 = "Et j'ai vu",
    introtalkevent_4 = "Et je contemplais un cheval blanc",

    outrotalkevent_1 = "Et j'ai entendu une voix s'élever au milieu des quatre bêtes",
    outrotalkevent_2 = "Et j'ai regardé et contemplé, un cheval blême",
    outrotalkevent_3 = "Et son nom était la Mort",
    outrotalkevent_4 = "Et l'Enfer le suivait",

    ohsothatis = "Oh… alors c'est donc ça",

    needcard_description = "Si coché, le joueur aura besoin d'avoir la carte d'autorisation sur lui pour ouvrir la mallette",
    radiuseffect_description = "Zone de rayon de l'effet de la mallette, mettez-le à 0 pour désactiver l'effet",
    warningsettings = "Seuls les Super Admins peuvent modifier ces valeurs, les autres rôles n'auront aucun effet sur ces valeurs.",
    useonceperlife_description = "Si coché, un joueur ne pourra utiliser SCP-055 qu'une seule fois par vie.",
    maxdurationgameevent_description = "Définis le temps maximum en secondes avant de tp directement sur le dernier écran lors de l'événement mini jeu.",

    -- Subtiles TalkEvent
    subtiles_1 = "Est-ce que je peux entrer ?",
    subtiles_2 = "Mais bien sûr",
    subtiles_3 = "Il y a assez de morceaux de vitre pour tout le monde !",
    subtiles_4 = "Je blaguais, hein.",
    subtiles_5 = "Tu aurais pu prendre une chaise.",
    subtiles_6 = "Ça ira. La combinaison est solide.",
    subtiles_7 = "Comme tu voudras.",
    subtiles_8 = "Hé, C'est un sacré attirail que tu as là.",
    subtiles_9 = "On échange ?",
    subtiles_10 = "Pas question ! J'ai lu le rapport.",
    subtiles_11 = "Ça valait le coup d'essayer.",
    subtiles_12 = "Ça fait un moment que tu n'as pas rigolé, hein ?",
    subtiles_13 = "Faut dire qu'il n'y a pas vraiment eu de quoi rire.",
    subtiles_14 = "Même pas quand Pesterbot est apparu sur toutes les chaînes de télévision ?",
    subtiles_15 = "Bon ok, c'était assez drôle.",
    subtiles_16 = "Alors comme ça, tu t'es aussi échappé. Enfin, je suppose que tu étais un gars de la Fondation, pas une des nombreuses personnes que j'ai fait chier pour me venger au cours de la vie que j'ai passé ici.", 
    subtiles_17 = "Les deux sont pareils, non ?",
    subtiles_18 = "Tu commences à comprendre !",
    subtiles_19 = "Ouais, je suis de la Fondation. Du moins j'étais de la Fondation. J'ai eu de la chance quand tout ça a commencé, j'ai enfilé la combinaison et je me suis échappé. Et vous ?",
    subtiles_20 = "Eh bien, j'étais membre du personnel senior, on nous avait parlé du plan avant tout le monde, mais bon sang si seulement j'arrivais à me souvenir de ce que c'était. Ça c'est probablement à cause du second fichier.",
    subtiles_21 = "Le second fichier ? Vous l'avez vu ? Qu'est-ce que c'était ?!",
    subtiles_22 = "Wow, calme-toi, gamin. On a tout notre temps. C'était juste un ensemble d'images : des oeufs, des arbres et des trucs religieux. Ça ne voulait rien dire pour moi, mais je suppose qu'ils ont encodé quelque chose là-dedans. Ça n'a pas marché comme prévu sur moi, probablement à cause de ce truc.",
    subtiles_23 = "Elles ne signifiaient rien pour moi en elles-mêmes, mais je suppose qu'il y avait quelque chose d'encodé en elles. Ils n'ont pas pris comme ils auraient dû, probablement à cause de ce truc",
    subtiles_24 = "Donc c'était un agent mémétique...",
    subtiles_25 = "J'en sais rien. Il m'est arrivé à peu près tout ce qui est possible d'arriver, enfin, de m'arriver. Je connais les sensations qu'on ressent devant un agent mémétique.",
    subtiles_26 = "Ce n'est pas ce que j'ai ressenti, c'est plus comme si j'étais libéré de quelque chose que comme si on m'imposait quelque chose",
    subtiles_27 = "Je... je vois. Donc, vous ne savez pas vraiment ce qui se passe non plus ?",
    subtiles_28 = "Quedal.",
    subtiles_29 = "P ... utain.",
    subtiles_30 = "Du coup, tu te rends quelque part ou bien tu erres sans but en t'apitoyant sur ton sort ?",
    subtiles_31 = "Je me dirige vers 579.",
    subtiles_32 = "Si tu es suicidaire, il y a des moyens plus faciles de s'en sortir, crois-moi !",
    subtiles_33 = "Vous savez ce que c'est ?",
    subtiles_34 = "Pas la moindre idée, ce qui est inquiétant, je suis quand même pas n'importe qui.",
    subtiles_35 = "Peu importe. Je dois y aller.",
    subtiles_36 = "Pourquoi ?",
    subtiles_37 = "Je dois le faire, c'est tout. Et vous, où allez-vous ?",
    subtiles_38 = "À 1437. Je vais voir si je peux pas aller taper l'incruste dans un autre univers. Je jetterai cette amulette dedans et je verrai bien où je me réveille.",
    subtiles_39 = "Ça m'a l'air d'un bon plan. Bonne chance à vous.",
    subtiles_40 = "Je te souhaiterais aussi bien bonne chance, mais on sait tous les deux que tu n'y arriveras pas.",
    subtiles_41 = "La journée est sur le point de se terminer, je m'en vais.",
    subtiles_42 = "Okay.",
    subtiles_43 = "J'espère que tu trouveras au moins ce que tu cherches.",
    subtiles_44 = "Moi aussi."
}

scp_055.AddLanguage("fr", LANG_FR)
