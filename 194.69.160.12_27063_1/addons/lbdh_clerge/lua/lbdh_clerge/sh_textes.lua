-- oink.industries
-- lua source: addons/lbdh_clerge/lua/lbdh_clerge/sh_textes.lua
--[[---------------------------------------------------------------------------
    LBDH Clergé · prières et ordinaire de la messe
    ---------------------------------------------------------------------------
    Textes d'avant 1965, tels qu'on les disait en 1944 : la messe est en latin
    (rite tridentin, messe basse), les prières du fidèle en français
    traditionnel (« Notre Père, qui êtes aux cieux… », vouvoiement).
    Partagé : une lecture à voix haute n'envoie qu'un identifiant, chaque
    client affiche le texte qu'il a déjà.

    Chaque texte est découpé en phrases : ce sont les « lignes » des
    sous-titres, affichées l'une après l'autre.
-----------------------------------------------------------------------------]]

LBDH_Clerge = LBDH_Clerge or {}

local L = LBDH_Clerge

--[[---------------------------------------------------------------------------
    PRIÈRES (en tête de la liste des livres dans la bible)
-----------------------------------------------------------------------------]]

L.Prieres = {
    {
        id = "signe", nom = "Signe de croix",
        fr = { "Au nom du Père, et du Fils, et du Saint-Esprit.", "Ainsi soit-il." },
        la = { "In nomine Patris, et Filii, et Spiritus Sancti.", "Amen." },
    },
    {
        id = "pater", nom = "Notre Père",
        fr = {
            "Notre Père, qui êtes aux cieux, que votre nom soit sanctifié ;",
            "que votre règne arrive ; que votre volonté soit faite sur la terre comme au ciel.",
            "Donnez-nous aujourd'hui notre pain de chaque jour ;",
            "pardonnez-nous nos offenses, comme nous pardonnons à ceux qui nous ont offensés ;",
            "et ne nous laissez pas succomber à la tentation, mais délivrez-nous du mal.",
            "Ainsi soit-il.",
        },
        la = {
            "Pater noster, qui es in caelis, sanctificetur nomen tuum.",
            "Adveniat regnum tuum. Fiat voluntas tua, sicut in caelo et in terra.",
            "Panem nostrum quotidianum da nobis hodie,",
            "et dimitte nobis debita nostra, sicut et nos dimittimus debitoribus nostris.",
            "Et ne nos inducas in tentationem, sed libera nos a malo.",
            "Amen.",
        },
    },
    {
        id = "ave", nom = "Je vous salue, Marie",
        fr = {
            "Je vous salue, Marie, pleine de grâce ; le Seigneur est avec vous ;",
            "vous êtes bénie entre toutes les femmes, et Jésus, le fruit de vos entrailles, est béni.",
            "Sainte Marie, Mère de Dieu, priez pour nous, pauvres pécheurs,",
            "maintenant et à l'heure de notre mort.",
            "Ainsi soit-il.",
        },
        la = {
            "Ave Maria, gratia plena, Dominus tecum.",
            "Benedicta tu in mulieribus, et benedictus fructus ventris tui, Iesus.",
            "Sancta Maria, Mater Dei, ora pro nobis peccatoribus,",
            "nunc et in hora mortis nostrae.",
            "Amen.",
        },
    },
    {
        id = "gloria", nom = "Gloire au Père",
        fr = {
            "Gloire au Père, et au Fils, et au Saint-Esprit,",
            "comme il était au commencement, maintenant et toujours, et dans les siècles des siècles.",
            "Ainsi soit-il.",
        },
        la = {
            "Gloria Patri, et Filio, et Spiritui Sancto.",
            "Sicut erat in principio, et nunc, et semper, et in saecula saeculorum.",
            "Amen.",
        },
    },
    {
        id = "credo", nom = "Symbole des Apôtres",
        fr = {
            "Je crois en Dieu, le Père tout-puissant, Créateur du ciel et de la terre ;",
            "et en Jésus-Christ, son Fils unique, Notre-Seigneur,",
            "qui a été conçu du Saint-Esprit, est né de la Vierge Marie,",
            "a souffert sous Ponce Pilate, a été crucifié, est mort, a été enseveli,",
            "est descendu aux enfers ; le troisième jour est ressuscité des morts ;",
            "est monté aux cieux, est assis à la droite de Dieu le Père tout-puissant,",
            "d'où il viendra juger les vivants et les morts.",
            "Je crois au Saint-Esprit, à la sainte Église catholique, à la communion des saints,",
            "à la rémission des péchés, à la résurrection de la chair, à la vie éternelle.",
            "Ainsi soit-il.",
        },
        la = {
            "Credo in Deum, Patrem omnipotentem, Creatorem caeli et terrae.",
            "Et in Iesum Christum, Filium eius unicum, Dominum nostrum,",
            "qui conceptus est de Spiritu Sancto, natus ex Maria Virgine,",
            "passus sub Pontio Pilato, crucifixus, mortuus, et sepultus,",
            "descendit ad inferos ; tertia die resurrexit a mortuis ;",
            "ascendit ad caelos ; sedet ad dexteram Dei Patris omnipotentis :",
            "inde venturus est iudicare vivos et mortuos.",
            "Credo in Spiritum Sanctum, sanctam Ecclesiam catholicam, Sanctorum communionem,",
            "remissionem peccatorum, carnis resurrectionem, vitam aeternam.",
            "Amen.",
        },
    },
    {
        id = "contrition", nom = "Acte de contrition",
        fr = {
            "Mon Dieu, j'ai un très grand regret de vous avoir offensé,",
            "parce que vous êtes infiniment bon, infiniment aimable, et que le péché vous déplaît.",
            "Je prends la ferme résolution, avec le secours de votre sainte grâce,",
            "de ne plus vous offenser et de faire pénitence.",
        },
    },
    {
        id = "angelus", nom = "Angélus",
        fr = {
            "L'ange du Seigneur annonça à Marie, et elle conçut du Saint-Esprit.",
            "Voici la servante du Seigneur ; qu'il me soit fait selon votre parole.",
            "Et le Verbe s'est fait chair, et il a habité parmi nous.",
            "Priez pour nous, sainte Mère de Dieu,",
            "afin que nous devenions dignes des promesses de Jésus-Christ.",
        },
        la = {
            "Angelus Domini nuntiavit Mariae. Et concepit de Spiritu Sancto.",
            "Ecce ancilla Domini. Fiat mihi secundum verbum tuum.",
            "Et Verbum caro factum est. Et habitavit in nobis.",
            "Ora pro nobis, sancta Dei Genetrix.",
            "Ut digni efficiamur promissionibus Christi.",
        },
    },
    {
        id = "michel", nom = "Prière à saint Michel",
        fr = {
            "Saint Michel Archange, défendez-nous dans le combat ;",
            "soyez notre secours contre la malice et les embûches du démon.",
            "Que Dieu lui fasse sentir son empire, nous vous en supplions ;",
            "et vous, Prince de la milice céleste, repoussez en enfer, par la vertu divine,",
            "Satan et les autres esprits mauvais qui rôdent dans le monde pour la perte des âmes.",
            "Ainsi soit-il.",
        },
        la = {
            "Sancte Michael Archangele, defende nos in proelio ;",
            "contra nequitiam et insidias diaboli esto praesidium.",
            "Imperet illi Deus, supplices deprecamur :",
            "tuque, Princeps militiae caelestis, Satanam aliosque spiritus malignos,",
            "qui ad perditionem animarum pervagantur in mundo, divina virtute in infernum detrude.",
            "Amen.",
        },
    },
    {
        id = "salve", nom = "Salve Regina",
        fr = {
            "Salut, ô Reine, Mère de miséricorde, notre vie, notre douceur et notre espérance, salut !",
            "Enfants d'Ève, exilés, nous crions vers vous ;",
            "vers vous nous soupirons, gémissant et pleurant dans cette vallée de larmes.",
            "Ô vous, notre avocate, tournez vers nous vos regards miséricordieux.",
            "Et, après cet exil, montrez-nous Jésus, le fruit béni de votre sein.",
            "Ô clémente, ô miséricordieuse, ô douce Vierge Marie.",
        },
        la = {
            "Salve, Regina, mater misericordiae, vita, dulcedo, et spes nostra, salve.",
            "Ad te clamamus exsules filii Hevae.",
            "Ad te suspiramus, gementes et flentes in hac lacrimarum valle.",
            "Eia, ergo, advocata nostra, illos tuos misericordes oculos ad nos converte.",
            "Et Iesum, benedictum fructum ventris tui, nobis post hoc exsilium ostende.",
            "O clemens, o pia, o dulcis Virgo Maria.",
        },
    },
    {
        id = "requiem", nom = "Prière pour les défunts",
        fr = {
            "Donnez-leur, Seigneur, le repos éternel,",
            "et que la lumière sans déclin luise pour eux.",
            "Qu'ils reposent en paix. Ainsi soit-il.",
        },
        la = {
            "Requiem aeternam dona eis, Domine,",
            "et lux perpetua luceat eis.",
            "Requiescant in pace. Amen.",
        },
    },
    {
        id = "benediction", nom = "Bénédiction",
        fr = { "Que Dieu tout-puissant vous bénisse, le Père, et le Fils, et le Saint-Esprit.", "Ainsi soit-il." },
        la = { "Benedicat vos omnipotens Deus, Pater, et Filius, et Spiritus Sanctus.", "Amen." },
    },
}

L.PrieresParId = {}
for i, p in ipairs(L.Prieres) do
    p.index = i
    L.PrieresParId[p.id] = p
end

-- Formule dite pendant l'extrême-onction (sous-titre du geste).
L.FormuleOnction = {
    la = "Per istam sanctam Unctionem et suam piissimam misericordiam, indulgeat tibi Dominus quidquid deliquisti. Amen.",
    fr = "Par cette onction sainte et par sa très douce miséricorde, que le Seigneur te pardonne tout ce que tu as commis.",
}

--[[---------------------------------------------------------------------------
    MESSE
    ---------------------------------------------------------------------------
    Une étape = un titre, la ligne latine du célébrant, sa traduction, et
    éventuellement :
      son     = "orgue" | "clochette" | "elevation" | "fin"
      lecture = "epitre" | "evangile"  (le célébrant choisit un passage)
      libre   = true                    (le prêtre parle lui-même : sermon)
      pose    = geste du célébrant (sh_poses.lua) : signe, orans, elevation…
-----------------------------------------------------------------------------]]

-- Numéros de livre de sh_bible_index.lua.
local ROMAINS, ISAIE, PSAUMES, SAGESSE = 52, 29, 23, 27
local MATTHIEU, LUC, JEAN, THESS1 = 47, 49, 50, 59

L.Messes = {
    paix = {
        nom = "Messe pour la paix",
        aide = "Messe basse du temps de guerre",
        lectures = {
            epitre = {
                { ROMAINS, 8, 35, 39, "Qui nous séparera de l'amour du Christ ?" },
                { PSAUMES, 91, 1, 7, "Le psaume du soldat" },
                { ISAIE, 2, 4, 4, "Ils forgeront leurs épées en socs de charrue" },
                { PSAUMES, 23, 1, 6, "Le Seigneur est mon pasteur" },
            },
            evangile = {
                { JEAN, 15, 12, 14, "Donner sa vie pour ses amis" },
                { MATTHIEU, 5, 3, 10, "Les Béatitudes" },
                { MATTHIEU, 11, 28, 30, "Venez à moi, vous qui êtes fatigués" },
            },
        },
        etapes = {
            { titre = "Prières au bas de l'autel", pose = "signe", son = "orgue",
              la = "In nomine Patris, et Filii, et Spiritus Sancti. Introibo ad altare Dei.",
              fr = "Au nom du Père, et du Fils, et du Saint-Esprit. Je monterai à l'autel de Dieu." },
            { titre = "Confiteor", pose = "incliner",
              la = "Misereatur vestri omnipotens Deus, et, dimissis peccatis vestris, perducat vos ad vitam aeternam.",
              fr = "Que Dieu tout-puissant vous fasse miséricorde, qu'il vous pardonne vos péchés et vous conduise à la vie éternelle." },
            { titre = "Kyrie", pose = "prier",
              la = "Kyrie, eleison. Christe, eleison. Kyrie, eleison.",
              fr = "Seigneur, ayez pitié. Christ, ayez pitié. Seigneur, ayez pitié." },
            { titre = "Gloria", pose = "orans",
              la = "Gloria in excelsis Deo, et in terra pax hominibus bonae voluntatis.",
              fr = "Gloire à Dieu au plus haut des cieux, et paix sur la terre aux hommes de bonne volonté." },
            { titre = "Collecte pour la paix", pose = "orans",
              la = "Dominus vobiscum. Oremus. Deus, a quo sancta desideria, recta consilia et iusta sunt opera : da servis tuis illam, quam mundus dare non potest, pacem.",
              fr = "Le Seigneur soit avec vous. Prions. Ô Dieu, de qui viennent les saints désirs, les bons conseils et les œuvres justes : donnez à vos serviteurs cette paix que le monde ne peut donner." },
            { titre = "Épître", lecture = "epitre",
              la = "Lectio Epistolae.", fr = "Lecture de l'Épître." },
            { titre = "Évangile", pose = "signe", lecture = "evangile",
              la = "Dominus vobiscum. Sequentia sancti Evangelii. Gloria tibi, Domine.",
              fr = "Le Seigneur soit avec vous. Suite du saint Évangile. Gloire à vous, Seigneur." },
            { titre = "Sermon", libre = true,
              la = "", fr = "Le prêtre prend la parole." },
            { titre = "Credo", pose = "prier",
              la = "Credo in unum Deum, Patrem omnipotentem, factorem caeli et terrae, visibilium omnium et invisibilium.",
              fr = "Je crois en un seul Dieu, le Père tout-puissant, créateur du ciel et de la terre, de toutes les choses visibles et invisibles." },
            { titre = "Offertoire", pose = "prier",
              la = "Orate, fratres : ut meum ac vestrum sacrificium acceptabile fiat apud Deum Patrem omnipotentem.",
              fr = "Priez, mes frères, afin que mon sacrifice, qui est aussi le vôtre, soit agréable à Dieu le Père tout-puissant." },
            { titre = "Sanctus", pose = "incliner", son = "clochette",
              la = "Sanctus, Sanctus, Sanctus, Dominus Deus Sabaoth. Pleni sunt caeli et terra gloria tua. Hosanna in excelsis.",
              fr = "Saint, Saint, Saint, le Seigneur, Dieu des armées. Le ciel et la terre sont remplis de votre gloire. Hosanna au plus haut des cieux." },
            { titre = "Consécration", pose = "elevation", son = "elevation",
              la = "Hoc est enim Corpus meum. Hic est enim Calix Sanguinis mei.",
              fr = "Ceci est mon Corps. Ceci est le calice de mon Sang." },
            { titre = "Pater noster", pose = "orans",
              la = "Pater noster, qui es in caelis, sanctificetur nomen tuum. Adveniat regnum tuum. Fiat voluntas tua.",
              fr = "Notre Père, qui êtes aux cieux, que votre nom soit sanctifié. Que votre règne arrive. Que votre volonté soit faite." },
            { titre = "Agnus Dei", pose = "prier",
              la = "Agnus Dei, qui tollis peccata mundi, miserere nobis. Agnus Dei, qui tollis peccata mundi, dona nobis pacem.",
              fr = "Agneau de Dieu, qui effacez les péchés du monde, ayez pitié de nous. Agneau de Dieu, qui effacez les péchés du monde, donnez-nous la paix." },
            { titre = "Communion", pose = "prier", son = "clochette",
              la = "Domine, non sum dignus, ut intres sub tectum meum : sed tantum dic verbo, et sanabitur anima mea.",
              fr = "Seigneur, je ne suis pas digne que vous entriez sous mon toit, mais dites seulement une parole et mon âme sera guérie." },
            { titre = "Ite, missa est", pose = "benir", son = "fin",
              la = "Ite, missa est. Deo gratias. Benedicat vos omnipotens Deus, Pater, et Filius, et Spiritus Sanctus.",
              fr = "Allez, la messe est dite. Rendons grâces à Dieu. Que Dieu tout-puissant vous bénisse, le Père, et le Fils, et le Saint-Esprit." },
        },
    },

    requiem = {
        nom = "Messe de Requiem",
        aide = "Obsèques : sans Gloria ni Credo, glas final",
        lectures = {
            epitre = {
                { SAGESSE, 3, 1, 6, "Les âmes des justes sont dans la main de Dieu" },
                { THESS1, 4, 13, 14, "Au sujet de ceux qui se sont endormis" },
                { PSAUMES, 130, 1, 4, "De profundis" },
            },
            evangile = {
                { JEAN, 11, 25, 26, "Je suis la résurrection et la vie" },
                { JEAN, 14, 1, 3, "Il y a beaucoup de demeures dans la maison de mon Père" },
                { LUC, 23, 42, 43, "Aujourd'hui tu seras avec moi dans le Paradis" },
            },
        },
        etapes = {
            { titre = "Introït", pose = "signe", son = "orgue",
              la = "Requiem aeternam dona eis, Domine, et lux perpetua luceat eis.",
              fr = "Donnez-leur, Seigneur, le repos éternel, et que la lumière sans déclin luise pour eux." },
            { titre = "Kyrie", pose = "prier",
              la = "Kyrie, eleison. Christe, eleison. Kyrie, eleison.",
              fr = "Seigneur, ayez pitié. Christ, ayez pitié. Seigneur, ayez pitié." },
            { titre = "Collecte", pose = "orans",
              la = "Dominus vobiscum. Oremus. Fidelium, Deus, omnium Conditor et Redemptor, animabus famulorum famularumque tuarum remissionem cunctorum tribue peccatorum.",
              fr = "Le Seigneur soit avec vous. Prions. Ô Dieu, créateur et rédempteur de tous les fidèles, accordez aux âmes de vos serviteurs la rémission de tous leurs péchés." },
            { titre = "Épître", lecture = "epitre",
              la = "Lectio Epistolae.", fr = "Lecture de l'Épître." },
            { titre = "Évangile", pose = "signe", lecture = "evangile",
              la = "Dominus vobiscum. Sequentia sancti Evangelii. Gloria tibi, Domine.",
              fr = "Le Seigneur soit avec vous. Suite du saint Évangile. Gloire à vous, Seigneur." },
            { titre = "Sermon", libre = true,
              la = "", fr = "Le prêtre prend la parole." },
            { titre = "Offertoire", pose = "prier",
              la = "Domine Iesu Christe, Rex gloriae, libera animas omnium fidelium defunctorum de poenis inferni.",
              fr = "Seigneur Jésus-Christ, Roi de gloire, délivrez les âmes de tous les fidèles défunts des peines de l'enfer." },
            { titre = "Sanctus", pose = "incliner", son = "clochette",
              la = "Sanctus, Sanctus, Sanctus, Dominus Deus Sabaoth. Hosanna in excelsis.",
              fr = "Saint, Saint, Saint, le Seigneur, Dieu des armées. Hosanna au plus haut des cieux." },
            { titre = "Consécration", pose = "elevation", son = "elevation",
              la = "Hoc est enim Corpus meum. Hic est enim Calix Sanguinis mei.",
              fr = "Ceci est mon Corps. Ceci est le calice de mon Sang." },
            { titre = "Pater noster", pose = "orans",
              la = "Pater noster, qui es in caelis, sanctificetur nomen tuum.",
              fr = "Notre Père, qui êtes aux cieux, que votre nom soit sanctifié." },
            { titre = "Agnus Dei", pose = "prier",
              la = "Agnus Dei, qui tollis peccata mundi, dona eis requiem. Agnus Dei, qui tollis peccata mundi, dona eis requiem sempiternam.",
              fr = "Agneau de Dieu, qui effacez les péchés du monde, donnez-leur le repos. Agneau de Dieu, qui effacez les péchés du monde, donnez-leur le repos éternel." },
            { titre = "Absoute", pose = "benir",
              la = "Libera me, Domine, de morte aeterna, in die illa tremenda.",
              fr = "Délivrez-moi, Seigneur, de la mort éternelle, en ce jour redoutable." },
            { titre = "Requiescant in pace", pose = "signe", son = "glas",
              la = "Requiem aeternam dona eis, Domine. Requiescant in pace. Amen.",
              fr = "Donnez-leur, Seigneur, le repos éternel. Qu'ils reposent en paix. Ainsi soit-il." },
        },
    },
}

L.OrdreMesses = { "paix", "requiem" }

