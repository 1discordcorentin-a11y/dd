-- oink.industries
-- lua source: addons/lbdh_langue/lua/lbdh_langue/en/03_jobs.lua
--[[ LBDH Langue — dictionnaire anglais : noms et descriptions des postes
     (darkrpmodification/lua/darkrp_customthings/jobs.lua). ]]

LBDH_Langue.Ajouter({
    -- Noms de postes : la partie « · Niveau N » et les quelques noms français
    ["%s · Niveau %d"] = "%s · Level %d",
    ["%s · Niveau %d-%d"] = "%s · Level %d-%d",
    ["%s Niveau %d"] = "%s Level %d",
    ["✪ Pilote Déchu "] = "✪ Fallen Pilot ",
    ["✪ Pilote Déchu"] = "✪ Fallen Pilot",
    ["FFI Espion"] = "FFI Spy",
    ["FFI Soldat"] = "FFI Soldier",
    ["✠ Pionnier"] = "✠ Pioneer",
    ["Pionnier / Engineer"] = "Pioneer / Engineer",
    ["✠ Artillerie"] = "✠ Artillery",
    ["Artillerie / Artillery"] = "Artillery",
    ["Artillerie"] = "Artillery",
    ["✠ Anwärter (Recrue)"] = "✠ Anwärter (Recruit)",
    ["✪ Formateur"] = "✪ Trainer",
    ["✠ Formateur"] = "✠ Trainer",
    ["Formateur"] = "Trainer",
    ["Brevet DCA"] = "AA Licence",
    ["Sacristain"] = "Sacristan",
    ["Vicaire"] = "Vicar",
    ["Abbé"] = "Father",
    ["Curé"] = "Parish priest",
    ["Service de Santé"] = "Medical Service",
    ["Brancardier"] = "Litter bearer",
    ["Infirmier"] = "Nurse",
    ["Docteur"] = "Doctor",
    ["Avancé"] = "Advanced",
    ["Vétéran"] = "Veteran",
    ["Élite"] = "Elite",
    ["Événement · emplacement %d"] = "Event · slot %d",
    ["Emplacement réservé aux événements. Aucun événement en cours."] = "Slot reserved for events. No event in progress.",
    ["Aucun événement en cours sur cet emplacement."] = "No event in progress on this slot.",
    ["Rôle retiré : prenez « Sturmtruppe »."] = "Role removed: take “Sturmtruppe”.",
    ["Rôle retiré : prenez « Grenadier »."] = "Role removed: take “Grenadier”.",
    ["Régiment complet : 4 joueurs maximum (tous grades confondus)."] = "Regiment full: 4 players maximum (all ranks combined).",
    ["Qualification servant de DCA. Ce n'est pas un poste : il ne se prend pas, il se delivre depuis la whitelist GAS."]
        = "AA gunner qualification. Not a post: it cannot be taken, it is granted from the GAS whitelist.",
    ["Le brevet DCA n'est pas un poste : il se delivre par la whitelist."] = "The AA licence is not a post: it is granted through the whitelist.",
    ["Poste donné par le chef d'une escouade de Pionniers (F2)."] = "Post given by the leader of a Pioneer squad (F2).",
    ["Poste donné par le chef d'un Engineer Squad (F2)."] = "Post given by the leader of an Engineer Squad (F2).",
    ["En pause : tu restes figé au spawn, connecté sans jouer, et tu gagnes des points de caisses (15 par heure). Ni dégâts, ni véhicules. Reprends un job (F4) pour jouer."]
        = "Paused: you stay frozen at spawn, connected without playing, and you earn crate points (15 per hour). No damage, no vehicles. Take a job (F4) to play.",
    ["Job Perso de Ethanos"] = "Ethanos' custom job",
    ["*Job Perso de Ethanos* Vous êtes un pilote déchu est vous combattez avec les alliés."] = "*Ethanos' custom job* You are a fallen pilot and you fight alongside the Allies.",

    -- Descriptions : spécialités
    ["JOB PRESTIGE : Vous êtes membre des Rangers américains, vous excellez dans les raids de position."]
        = "PRESTIGE JOB: You are a member of the US Rangers, you excel at raiding positions.",
    ["Vous êtes un opérateur radio, vous maintenez la communication et la coordination entre les unités."]
        = "You are a radio operator, you maintain communication and coordination between units.",
    ["Vous êtes un soldat lourdement équipé avec une mitrailleuse prête à supprimer l'ennemi."]
        = "You are a heavily equipped soldier with a machine gun ready to suppress the enemy.",
    ["Vous êtes un soldat spécialisé dans la destruction de véhicules blindés."]
        = "You are a soldier specialised in destroying armoured vehicles.",
    ["Vous êtes spécialisé dans la reconnaissance ainsi que l'assasinat a distance."]
        = "You are specialised in reconnaissance and long-range assassination.",
    ["Vous êtes un mitrailleur d'une escouade d'infanterie allemande. Votre rôle est de soutenir votre groupe avec la puissance de feu de vôtre arme. Vous êtes le pilier des tactiques d'infanterie allemande."]
        = "You are the machine gunner of a German infantry squad. Your role is to support your group with the firepower of your weapon. You are the backbone of German infantry tactics.",
    ["Vous êtes le transmetteur radio de l'escouade. Votre objectif est de relayer les informations entre les chefs d'escouade et le commandement."]
        = "You are the squad's radio operator. Your objective is to relay information between squad leaders and the command.",
    ["Vous êtes le grenadier d'assaut de l'escouade. Votre objectif est de percer les défenses ennemies pour votre escouade lors des incursions."]
        = "You are the squad's assault grenadier. Your objective is to break through enemy defences for your squad during raids.",
    ["Vous êtes le mitrailleur de l'escouade américaine. Votre objectif est de soutenir l'escouade avec votre puissance de feu importante. Vous êtes un pilier de la tactique d'infanterie américaine."]
        = "You are the machine gunner of the American squad. Your objective is to support the squad with your heavy firepower. You are a backbone of American infantry tactics.",
    ["Vous êtes un soldat armé d'un lance roquettes antichar. Votre objectif est de trouver les véhicules blindés ennemis et de les détruire."]
        = "You are a soldier armed with an anti-tank rocket launcher. Your objective is to find enemy armoured vehicles and destroy them.",
    ["Vous êtes un soldat du génie militaire. Vous constituez des défenses avancés avec du matériel spécial afin d'enrayer la progression ennemie."]
        = "You are a combat engineer. You build forward defences with special equipment to halt the enemy advance.",
    ["Vous êtes un soldat des troupes de reconnaissance. Votre objectif est de vous infiltrer dans les lignes ennemies avec votre tireur de précision afin de prendre des informations et d'effectuer des éliminations de cibles prioritaires. Vous évoluez en duo et dirigez le groupe afin de donner des ordres à votre tireur."]
        = "You are a reconnaissance soldier. Your objective is to infiltrate enemy lines with your marksman to gather information and eliminate priority targets. You work as a pair and lead the team, giving orders to your shooter.",
    ["Vous êtes un soldat des troupes de reconnaissance. Votre objectif est de vous infiltrer dans les lignes ennemies avec votre observateur afin d'effectuer de la prise d'information et des éliminations de cibles prioritaires avec votre fusil à lunette. Vous évoluez en duo et suivez strictement les ordres de votre observateur."]
        = "You are a reconnaissance soldier. Your objective is to infiltrate enemy lines with your observer to gather information and eliminate priority targets with your scoped rifle. You work as a pair and strictly follow your observer's orders.",
    ["Vous êtes un opérateur d'artillerie. Votre objectif est de fournir une puissance de feu conséquente à votre commandement pour détruire les positions ennemies afin de renverser le cours de la bataille."]
        = "You are an artillery operator. Your objective is to give your command substantial firepower to destroy enemy positions and turn the tide of the battle.",
    ["Vous êtes un brancardier de la 41st. Votre objectif est de secourir les blessés au combat afin de les stabiliser et les convoyer vers le poste de secours."]
        = "You are a litter bearer of the 41st. Your objective is to rescue the wounded in combat, stabilise them and carry them to the aid station.",
    ["Infirmier de la 41st. Assure les soins prolongés au poste de secours et encadre les brancardiers."]
        = "Nurse of the 41st. Provides extended care at the aid station and supervises the litter bearers.",
    ["Docteur de la 41st. Officier du Service de Santé : supervise médics, brancardiers et infirmiers, et dirige les soins lourds."]
        = "Doctor of the 41st. Medical Service officer: supervises medics, litter bearers and nurses, and leads major care.",
    ["Vous êtes un ingénieur de combat armé d'un lance-flammes. Votre objectif est d'anihiller les défenses ennemies en milieu confiné."]
        = "You are a combat engineer armed with a flamethrower. Your objective is to annihilate enemy defences in confined spaces.",
    ["Vous êtes formateur : vous encadrez et entraînez les nouvelles recrues du camp allié."]
        = "You are a trainer: you supervise and train the new recruits of the Allied side.",
    ["Vous êtes formateur : vous encadrez et entraînez les nouvelles recrues du camp de l'Axe."]
        = "You are a trainer: you supervise and train the new recruits of the Axis side.",
    ["Vous servez une pièce de défense antiaérienne du IX Tactical Air Command. Votre objectif est de monter un Bofors L60 sur les axes d'approche et d'interdire le ciel aux appareils ennemis."]
        = "You man an anti-aircraft gun of the IX Tactical Air Command. Your objective is to set up a Bofors L60 on the approach routes and deny the sky to enemy aircraft.",
    ["Vous servez une pièce de Flak de la Luftflotte 3. Votre objectif est de mettre en batterie une Flak 18 de 88 sur les axes d'approche et d'interdire le ciel aux appareils ennemis."]
        = "You man a Flak gun of Luftflotte 3. Your objective is to deploy an 88 mm Flak 18 on the approach routes and deny the sky to enemy aircraft.",
    ["Vous êtes le chef de pièce du canon antichar du Pioniertrupp, poste donné par le chef de l'escouade. Vous seul pouvez poser le canon antichar avec l'outil d'emplacement, au choix dès l'entrée : PaK 36, PaK 38, PaK 97/38, PaK 40 ou PaK 43/41. Les pionniers vous aident à le monter à la pelle. Votre objectif est de barrer une route aux blindés ennemis. Le canon disparaît 30 secondes après votre mort."]
        = "You are the gun commander of the Pioniertrupp's anti-tank gun, a post given by the squad leader. Only you can place the anti-tank gun with the emplacement tool, your choice from the start: PaK 36, PaK 38, PaK 97/38, PaK 40 or PaK 43/41. The pioneers help you build it with the shovel. Your objective is to block a road to enemy armour. The gun disappears 30 seconds after your death.",
    ["Vous êtes le chef de pièce du canon antichar de l'Engineer Squad, poste donné par le chef de l'escouade. Vous seul pouvez poser le canon antichar avec l'outil d'emplacement, au choix dès l'entrée : canon de 37 mm M3, canon de 57 mm M1 ou canon de 3 pouces M5 (affût M1 ou M6). Les engineers vous aident à le monter à la pelle. Votre objectif est de barrer une route aux blindés ennemis. Le canon disparaît 30 secondes après votre mort."]
        = "You are the gun commander of the Engineer Squad's anti-tank gun, a post given by the squad leader. Only you can place the anti-tank gun with the emplacement tool, your choice from the start: 37 mm M3 gun, 57 mm M1 gun or 3-inch M5 gun (M1 or M6 carriage). The engineers help you build it with the shovel. Your objective is to block a road to enemy armour. The gun disappears 30 seconds after your death.",

    -- Descriptions : grades US
    ["Vous êtes une recrue de l'United States Army. Vous devez passer votre basic training (entraînement de base) afin de pouvoir intégrer les unités de combat."]
        = "You are a recruit of the United States Army. You must complete your basic training before joining the combat units.",
    ["Vous êtes un soldat d'infanterie. Votre responsabilité est d'obéir aux ordres de vos supérieurs dans la mesure de vos capacités."]
        = "You are an infantry soldier. Your responsibility is to obey your superiors' orders to the best of your abilities.",
    ["Vous exercez une grande influence sur la vie quotidienne et les activités de vos hommes. Vous êtes chargé de missions d’encadrement, de formation et d’exécution des tâches opérationnelles. Vous servez de relais entre les soldats et les officiers."]
        = "You have a great influence on the daily life and activities of your men. You are in charge of supervision, training and carrying out operational tasks. You are the link between the soldiers and the officers.",
    ["Vous encadrez, assurez la formation des jeunes sous-officiers et soldats, conseillez les officiers, gérez l'opérationnel et la logistique."]
        = "You supervise, train the junior NCOs and soldiers, advise the officers, and manage operations and logistics.",
    ["Vous êtes un officier de l'armée américaine. Vous commandez une unité au combat et administrez celle-ci. Vos escouades comptent sur votre charisme et votre expertise stratégique pour remporter la victoire."]
        = "You are an officer of the US Army. You command a unit in combat and administer it. Your squads rely on your charisma and strategic expertise to win.",
    ["Vous commandez des unités stratégiques, participez à la planification militaire et conseillez les gouvernements sur les questions de défense. Vous êtes souvent impliqué dans la prise de décision politique ou stratégique."]
        = "You command strategic units, take part in military planning and advise governments on defence matters. You are often involved in political or strategic decision-making.",
    ["Vous êtes maintenant un soldat aguerri de la 29th."] = "You are now a seasoned soldier of the 29th.",
    ["Vous êtes un soldat aguerri de la 29th."] = "You are a seasoned soldier of the 29th.",
    ["Vous êtes un sous-officier subalterne de la 29th, suivez les ordres et mener votre escouade."] = "You are a junior NCO of the 29th: follow orders and lead your squad.",
    ["Vous êtes un sous-officier subalterne expérimenté de la 29th, mener votre escouade au coeur de l'action."] = "You are an experienced junior NCO of the 29th: lead your squad into the heart of the action.",
    ["Vous êtes un sous-officier supérieur de la 29th, donnez les ordres et encadrer vos escouades."] = "You are a senior NCO of the 29th: give orders and supervise your squads.",
    ["Vous êtes un officier subalterne, vous commandez un peloton composé de quatre escouades."] = "You are a junior officer, you command a platoon of four squads.",
    ["Vous êtes un officier subalterne, vous commandez une compagnie composée de trois pelotons."] = "You are a junior officer, you command a company of three platoons.",
    ["Vous êtes un officier supérieur, vous commandez un bataillon composé de trois compagnies."] = "You are a senior officer, you command a battalion of three companies.",
    ["Vous êtes un officier supérieur, vous êtes l'adjoint du commandement de la 29th"] = "You are a senior officer, you are the deputy commander of the 29th",
    ["Vous êtes un officier supérieur, vous êtes le commandant de la 29th."] = "You are a senior officer, you are the commander of the 29th.",
    ["Vous êtes une recrue du 67th Armored Regiment de la 2nd Armored Division."] = "You are a recruit of the 67th Armored Regiment, 2nd Armored Division.",
    ["Vous êtes un tankiste du 67th Armored Regiment de la 2nd Armored Division."] = "You are a tanker of the 67th Armored Regiment, 2nd Armored Division.",
    ["Vous êtes un sous-officier subalterne du 67th Armored Regiment de la 2nd Armored Division."] = "You are a junior NCO of the 67th Armored Regiment, 2nd Armored Division.",
    ["Vous êtes un sous-officier supérieur du 67th Armored Regiment de la 2nd Armored Division."] = "You are a senior NCO of the 67th Armored Regiment, 2nd Armored Division.",
    ["Vous êtes un officier subalterne du 67th Armored Regiment de la 2nd Armored Division."] = "You are a junior officer of the 67th Armored Regiment, 2nd Armored Division.",
    ["Vous êtes un officier supérieur du 67th Armored Regiment de la 2nd Armored Division."] = "You are a senior officer of the 67th Armored Regiment, 2nd Armored Division.",
    ["Vous êtes un réserviste du 506th Parachute Infantery Régiment."] = "You are a reservist of the 506th Parachute Infantry Regiment.",
    ["Vous êtes maintenant un soldat aguerri du 506th Parachute Infantery Regiment."] = "You are now a seasoned soldier of the 506th Parachute Infantry Regiment.",
    ["Vous êtes un soldat aguerri du 506th Parachute Infantery Regiment."] = "You are a seasoned soldier of the 506th Parachute Infantry Regiment.",
    ["Vous êtes un sous-officier subalterne du 506th Parachute Infantery Regiment, suivez les ordres et mener votre escouade."] = "You are a junior NCO of the 506th Parachute Infantry Regiment: follow orders and lead your squad.",
    ["Vous êtes un sous-officier subalterne expérimenté du 506th Parachute Infantery Regiment, mener votre escouade au coeur de l'action."] = "You are an experienced junior NCO of the 506th Parachute Infantry Regiment: lead your squad into the heart of the action.",
    ["Vous êtes un sous-officier supérieur du 506th Parachute Infantery Regiment, donnez les ordres et encadrer vos escouades."] = "You are a senior NCO of the 506th Parachute Infantry Regiment: give orders and supervise your squads.",
    ["Vous êtes un officier supérieur, vous êtes l'adjoint du commandant au 506th PIR."] = "You are a senior officer, you are the deputy commander of the 506th PIR.",
    ["Vous êtes un officier supérieur, vous êtes le commandant du 506th PIR."] = "You are a senior officer, you are the commander of the 506th PIR.",
    ["Vous occupez le poste de chargeur ou de pilote au sein d'un équipage, sous les ordres du commandant de char. Vous chargez les obus sur ordre ou conduisez le véhicule selon les indications reçues, sans prendre d'initiative. Restez discipliné, parlez peu, répondez \"Oui Sergent/Caporal\" à vos supérieurs."]
        = "You serve as loader or driver in a crew, under the tank commander's orders. You load the shells on command or drive the vehicle as instructed, without taking initiative. Stay disciplined, speak little, answer \"Yes Sergeant/Corporal\" to your superiors.",
    ["Vous êtes commandant de char : vous occupez la tourelle, choisissez la cible, donnez l'ordre de tir au tireur, dirigez le pilote vers la position voulue, et coordonnez votre char avec l'infanterie au sol. Vous commandez l'équipage et les caporaux sous vos ordres. Gardez une autorité calme, décidez vite sous pression."]
        = "You are a tank commander: you man the turret, pick the target, give the fire order to the gunner, direct the driver to the desired position, and coordinate your tank with the infantry on the ground. You command the crew and the corporals under your orders. Keep a calm authority, decide quickly under pressure.",
    ["Vous commandez votre char et une unité de chars (plusieurs équipages) : vous planifiez les objectifs simples, donnez la formation d'avance, désignez les priorités de tir au niveau du peloton. Vous commandez les Sergents. Imposez votre autorité malgré l'inexpérience."]
        = "You command your tank and a tank unit (several crews): you plan simple objectives, set the advance formation, assign fire priorities at platoon level. You command the Sergeants. Assert your authority despite inexperience.",
    ["Vous patrouillez, contrôlez les identités/uniformes sous supervision, exécutez les ordres. Vous êtes disciplinés, professionnels et prenez peu d'initiative seul."]
        = "You patrol, check identities/uniforms under supervision, carry out orders. You are disciplined, professional and take little initiative on your own.",
    ["Vous commandez une équipe complète de Police Militaire : répartition des patrouilles, gestion des arrestations, remontée des fautes graves. Vous gardez une autorité posée et n'agissez jamais par excès de zèle gratuit."]
        = "You command a full Military Police team: assigning patrols, handling arrests, reporting serious offences. You keep a composed authority and never act out of gratuitous zeal.",
    ["Vous êtes officier de Police Militaire, vous supervisez un peloton de patrouilles/checkpoints. Vous montrez l'exemple en premier, vu le rôle de contrôle des policier militaires."]
        = "You are a Military Police officer, you supervise a platoon of patrols/checkpoints. You lead by example first, given the military police's role of control.",
    ["Vous êtes le premier officier de Police Militaire, vous supervisez un peloton de patrouilles/checkpoints. Vous montrez l'exemple en premier, vu le rôle de contrôle des policier militaires."]
        = "You are the first Military Police officer, you supervise a platoon of patrols/checkpoints. You lead by example first, given the military police's role of control.",
    ["Personnel du IX Tactical Air Command. Vous armez, ravitaillez et guidez les appareils qui appuient la percée en Normandie, sous les ordres de vos sous-officiers et officiers."]
        = "Personnel of the IX Tactical Air Command. You arm, refuel and guide the aircraft supporting the breakout in Normandy, under the orders of your NCOs and officers.",
    ["Sous-officier subalterne du IX Tactical Air Command. Vous encadrez le personnel au sol et assurez la liaison entre les équipages et le commandement."]
        = "Junior NCO of the IX Tactical Air Command. You supervise the ground personnel and liaise between the aircrews and the command.",
    ["Sous-officier supérieur du IX Tactical Air Command. Vous dirigez les équipes au sol, planifiez les rotations et veillez à la discipline de l'unité."]
        = "Senior NCO of the IX Tactical Air Command. You lead the ground teams, plan the rotations and ensure the unit's discipline.",
    ["Officier du IX Tactical Air Command. Vous commandez les missions d'appui aérien et répondez de vos hommes devant l'état-major."]
        = "Officer of the IX Tactical Air Command. You command the air support missions and answer for your men before the staff.",
    ["Général du IX Tactical Air Command. Vous dirigez l'ensemble de l'appui aérien tactique du secteur et coordonnez l'aviation avec les régiments au sol."]
        = "General of the IX Tactical Air Command. You lead all tactical air support in the sector and coordinate aviation with the regiments on the ground.",

    -- Descriptions : grades allemands
    ["Vous êtes un artilleur, opérant canons et mortiers depuis les bases, prêt à écraser l’ennemi sous un déluge de projectiles."]
        = "You are an artilleryman, operating guns and mortars from the bases, ready to crush the enemy under a hail of shells.",
    ["Vous êtes du génie militaire et votre objectif est de sécuriser vos avant-postes avec des mines et des fortifications développées."]
        = "You are a combat engineer and your objective is to secure your outposts with mines and developed fortifications.",
    ["Vous êtes une unité de reconnaissance légère, chargée d'observer, repérer et transmettre les positions ennemies."]
        = "You are a light reconnaissance unit, tasked with observing, spotting and reporting enemy positions.",
    ["Vous êtes spécialisé dans la reconnaissance avancée et le tir à longue distance."] = "You are specialised in forward reconnaissance and long-range shooting.",
    ["Vous êtes un Scharfschütze vétéran de niveau 75 ou plus."] = "You are a veteran Scharfschütze of level 75 or more.",
    ["La 2. SS-Panzerdivision est une unité blindée d'élite de la Waffen-SS."] = "The 2. SS-Panzerdivision is an elite armoured unit of the Waffen-SS.",
    ["La 17. SS-Panzergrenadier-Division \"Götz von Berlichingen\" est une division de grenadiers blindés de la Waffen-SS."]
        = "The 17. SS-Panzergrenadier-Division \"Götz von Berlichingen\" is an armoured grenadier division of the Waffen-SS.",
    ["Vous êtes membres des \"Fallschirmjäger\", votre entrainement de parachutiste Allemand sera un atout."]
        = "You are a member of the \"Fallschirmjäger\": your German paratrooper training will be an asset.",
    ["Krankenträger de la 17. Évacue les blessés du front vers les postes de secours à l'arrière."]
        = "Krankenträger of the 17. Evacuates the wounded from the front to the aid stations in the rear.",
    ["Krankenschwester de la 17. Assure les soins au poste de secours et l'accompagnement des blessés."]
        = "Krankenschwester of the 17. Provides care at the aid station and looks after the wounded.",
    ["Doktor de la 17. Chef du service de santé : supervise le personnel médical et les soins lourds."]
        = "Doktor of the 17. Head of the medical service: supervises the medical staff and major care.",
    ["Vous occupez le poste de chargeur ou de pilote au sein d'un équipage, sous les ordres du commandant de char. Vous chargez les obus sur ordre ou conduisez le véhicule selon les indications reçues."]
        = "You serve as loader or driver in a crew, under the tank commander's orders. You load the shells on command or drive the vehicle as instructed.",
    ["Vous êtes commandant de char : vous occupez la tourelle, choisissez la cible, donnez l'ordre de tir, dirigez le pilote, et coordonnez avec l'infanterie au sol. Gardez une autorité calme, décidez vite."]
        = "You are a tank commander: you man the turret, pick the target, give the fire order, direct the driver, and coordinate with the infantry on the ground. Keep a calm authority, decide quickly.",
    ["Vous commandez votre char et un peloton de chars : objectifs simples, formation d'avance, priorités de tir au niveau du peloton. Imposez votre autorité malgré l'inexpérience."]
        = "You command your tank and a tank platoon: simple objectives, advance formation, fire priorities at platoon level. Assert your authority despite inexperience.",
    ["Vous êtes un soldat d'infanterie peu expérimenté et pouvez être désignés par des termes comme « recrue » ou « stagiaire ». Votre responsabilité est d'obéir aux ordres de vos supérieurs dans la mesure de vos capacités."]
        = "You are an inexperienced infantry soldier and may be called “recruit” or “trainee”. Your responsibility is to obey your superiors' orders to the best of your abilities.",
    ["Vous êtes un soldat d'infanterie ayant reçu une disctintion d'expérience. Votre responsabilité est d'obéir aux ordres de vos supérieurs dans la mesure de vos capacités."]
        = "You are an infantry soldier who has received a distinction for experience. Your responsibility is to obey your superiors' orders to the best of your abilities.",
    ["Vous êtes un officier de premier échelon. Vous commandez un peloton (20-50 hommes) au combat. Vos escouades comptent sur votre charisme et votre expertise stratégique pour remporter la victoire."]
        = "You are a first-echelon officer. You command a platoon (20-50 men) in combat. Your squads rely on your charisma and strategic expertise to win.",
    ["Personnel de la Luftflotte 3. Vous armez et ravitaillez les appareils qui défendent le ciel de Normandie, sous les ordres de vos supérieurs."]
        = "Personnel of Luftflotte 3. You arm and refuel the aircraft defending the skies of Normandy, under your superiors' orders.",
    ["Sous-officier subalterne de la Luftflotte 3. Vous encadrez le personnel au sol et assurez la liaison entre les équipages et le commandement."]
        = "Junior NCO of Luftflotte 3. You supervise the ground personnel and liaise between the aircrews and the command.",
    ["Sous-officier supérieur de la Luftflotte 3. Vous dirigez les équipes au sol, planifiez les rotations et veillez à la discipline de l'unité."]
        = "Senior NCO of Luftflotte 3. You lead the ground teams, plan the rotations and ensure the unit's discipline.",
    ["Officier de la Luftflotte 3. Vous commandez les missions aériennes du secteur et répondez de vos hommes devant l'état-major."]
        = "Officer of Luftflotte 3. You command the sector's air missions and answer for your men before the staff.",
    ["Général de la Luftflotte 3. Vous dirigez l'ensemble de l'aviation du secteur et coordonnez la Luftwaffe avec les régiments au sol."]
        = "General of Luftflotte 3. You lead all aviation in the sector and coordinate the Luftwaffe with the regiments on the ground.",

    -- Civils et clergé
    ["Vous êtes un civil. Vous n'appartenez à aucune armée. Vous tentez de survivre dans le plus grand conflit mondial de l'Histoire."]
        = "You are a civilian. You belong to no army. You try to survive the greatest world conflict in history.",
    ["Vous veillez sur l'église. Vous sonnez les cloches (l'Angélus, la volée de la messe, le glas des obsèques, le tocsin quand le village est menacé), vous entretenez les cierges et vous servez la messe à l'encensoir."]
        = "You look after the church. You ring the bells (the Angelus, the peal for Mass, the knell for funerals, the tocsin when the village is threatened), you tend the candles and you serve Mass with the censer.",
    ["Prêtre de la paroisse. Vous célébrez la messe, bénissez les fidèles, lisez l'Écriture, gravez les tombes et tenez le registre ; vous pouvez installer la cloche et le missel. Sur le champ de bataille, vous donnez l'extrême-onction aux mourants : elle leur laisse un peu plus de temps pour qu'un médecin arrive. Vous n'êtes d'aucun camp."]
        = "Priest of the parish. You celebrate Mass, bless the faithful, read Scripture, engrave the graves and keep the register; you can install the bell and the missal. On the battlefield, you give the last rites to the dying: it leaves them a little more time for a medic to arrive. You belong to no side.",
    ["Le curé de la paroisse. Vous faites tout ce que fait le vicaire, et vous répondez de l'église : vous seul pouvez rayer un acte du registre et installer le registre paroissial. Vous êtes la voix de la paroisse auprès des deux armées et de la population."]
        = "The parish priest. You do everything the vicar does, and you answer for the church: only you can strike a record from the register and install the parish register. You are the voice of the parish to both armies and the population.",
})

