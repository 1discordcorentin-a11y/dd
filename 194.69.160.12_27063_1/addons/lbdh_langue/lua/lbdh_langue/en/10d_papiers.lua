-- oink.industries
-- lua source: addons/lbdh_langue/lua/lbdh_langue/en/10d_papiers.lua
--[[ LBDH Langue — dictionnaire anglais : Papiers militaires (refonte du 30/11/2026).
     Le livret à 3 onglets, l'arme, le contrôle (demander / montrer / garder / rendre).
     Les intitulés allemands et américains imprimés sur les pages ne se traduisent pas. ]]

LBDH_Langue.Ajouter({
    -- arme
    ["Papiers militaires"] = "Military papers",
    ["Clic gauche : ouvrir mes papiers. Clic droit en visant : les montrer. R en visant : demander ses papiers."] =
        "Left click: open my papers. Right click while aiming: show them. R while aiming: ask for their papers.",
    ["Clic droit : montrer mes papiers   ·   R : demander ses papiers"] = "Right click: show my papers   ·   R: ask for their papers",

    -- livret : titre, onglets, aide
    ["Mes papiers  ·  %s"] = "My papers  ·  %s",
    ["Papiers gardés  ·  %s"] = "Papers held  ·  %s",
    ["Papiers de %s"] = "Papers of %s",
    ["Identité"] = "Identity", ["Service"] = "Service", ["Contrôles"] = "Checks",
    ["Clique sur une ligne pointillée pour l'écrire · « auto » = rempli par le serveur · F3 : marcher"] =
        "Click a dotted line to write on it · « auto » = filled in by the server · F3: walk",
    ["F3 : marcher · clic droit ou Échap : fermer"] = "F3: walk · right click or Esc: close",
    ["Mode marche · F3 : reprendre la souris"] = "Walk mode · F3: take the mouse back",
    ["Clique sur la page pour poser · clic droit : annuler"] = "Click the page to place it · right click: cancel",
    ["Papiers enregistrés."] = "Papers saved.",

    -- petites légendes françaises sous les intitulés imprimés
    ["numéro du livret"] = "papers number", ["prénom et nom"] = "first and last name", ["unité"] = "unit",
    ["lieu de naissance"] = "place of birth", ["groupe sanguin"] = "blood type", ["photo du titulaire"] = "holder's photo",
    ["signature du titulaire"] = "holder's signature", ["signes particuliers"] = "distinguishing marks",
    ["affectations et grades"] = "postings and ranks", ["formations validées"] = "validated trainings",
    ["parcours du soldat"] = "soldier's history", ["décorations"] = "decorations", ["santé"] = "health",
    ["contrôles et tampons"] = "checks and stamps", ["remarques, avertissements"] = "remarks, warnings",
    ["papiers validés"] = "papers validated",
    ["châtain"] = "brown", ["gris-bleu"] = "grey-blue", ["cicatrice, tatouage…"] = "scar, tattoo…",
    ["(pas encore signé)"] = "(not signed yet)",
    ["signature validée par %s"] = "signature validated by %s",
    ["en attente de validation par la Military Police"] = "waiting for validation by the Military Police",
    ["en attente de validation par la Feldgendarmerie"] = "waiting for validation by the Feldgendarmerie",
    ["Valider la signature"] = "Validate the signature",
    ["Pour changer de nom : « Changer de personnage », puis Renommer."] = "To change your name: « Change character », then Rename.",
    ["Retrace le parcours de ton soldat…"] = "Write your soldier's story…",
    ["%s (refusée)"] = "%s (refused)",
    ["par "] = "by ",
    ["aucune visite médicale"] = "no medical exam",
    ["Supprimer ce rapport médical ?"] = "Delete this medical report?",
    ["Il disparaît des papiers."] = "It disappears from the papers.",
    ["Aucun contrôle. Les tampons se posent n'importe où sur cette page."] = "No checks yet. Stamps can go anywhere on this page.",
    ["AVERTISSEMENT"] = "WARNING",
    ["Annuler : la remarque reste, barrée"] = "Void: the remark stays, struck through",
    ["Supprimer définitivement (contenu sans valeur RP)"] = "Delete for good (content with no RP value)",

    -- boutons sous le livret
    ["Changer de personnage"] = "Change character",
    ["Papiers gardés (%d)"] = "Papers held (%d)",
    ["Tamponner"] = "Stamp",
    ["Inscrire une remarque"] = "Write a remark",
    ["Valider les papiers"] = "Validate the papers",
    ["Lever la validation"] = "Lift the validation",
    ["Lever la validation ?"] = "Lift the validation?",
    ["Lever"] = "Lift",
    ["Le titulaire pourra de nouveau modifier son identité."] = "The holder will be able to edit their identity again.",
    ["Valider ces papiers ?"] = "Validate these papers?",
    ["Son identité et son signalement seront figés : lui ne pourra plus les modifier."] =
        "Their identity and description will be locked: they will no longer be able to edit them.",
    ["Garder les papiers"] = "Keep the papers",
    ["Garder ses papiers ?"] = "Keep their papers?",
    ["Garder"] = "Keep",
    ["Il ne les aura plus sur lui jusqu'à ce que tu les rendes (à côté de lui)."] =
        "They won't have them anymore until you give them back (next to them).",
    ["Rendre"] = "Give back", ["Formation"] = "Training", ["Fermer"] = "Close",
    ["Décorer"] = "Decorate",
    ["Visite médicale"] = "Medical exam",

    -- tamponner
    ["Ma signature (à poser sur la page)"] = "My signature (to place on the page)",
    ["Tampon : %s"] = "Stamp: %s",
    ["Mention de contrôle (laissez-passer, refus…)"] = "Check entry (pass, refusal…)",
    ["Tu n'as ni tampon ni signature validée."] = "You have no stamp and no validated signature.",
    ["Choisis, puis clique sur la page pour poser (clic droit : annuler)."] = "Pick one, then click the page to place it (right click: cancel).",

    -- personnages
    ["Mes personnages"] = "My characters",
    ["Un personnage par camp est pris automatiquement selon ton poste."] = "One character per side is picked automatically from your job.",
    ["US  ·  emplacement %d"] = "US  ·  slot %d",
    ["Axe  ·  emplacement %d"] = "Axis  ·  slot %d",
    ["Emplacement %d — vide"] = "Slot %d — empty",
    ["Ses papiers, ses médailles et son parcours disparaissent."] = "Their papers, medals and history disappear.",
    ["Pour supprimer un personnage, ouvre un ticket auprès du staff."] = "To delete a character, open a ticket with the staff.",

    -- papiers gardés
    ["Papiers gardés"] = "Papers held",
    ["%d soldat(s) · rendre : être à côté de lui"] = "%d soldier(s) · to give back: stand next to them",

    -- contrôle
    ["te demande tes papiers."] = "asks for your papers.",
    ["Montrer"] = "Show", ["Refuser"] = "Refuse",
    ["Refus de montrer ses papiers"] = "Refused to show their papers",
    ["Forcer le contrôle (Military Police) ?"] = "Force the check (Military Police)?",
    ["Forcer le contrôle (Feldgendarmerie) ?"] = "Force the check (Feldgendarmerie)?",

    -- messages du serveur
    ["[Contrôle] Vise un soldat (ou un véhicule occupé) pour lui demander ses papiers."] = "[Check] Aim at a soldier (or an occupied vehicle) to ask for their papers.",
    ["[Contrôle] Demande envoyée à %s."] = "[Check] Request sent to %s.",
    ["[Contrôle] Demande envoyée à %s (bot)…"] = "[Check] Request sent to %s (bot)…",
    ["[Contrôle] %s a refusé de présenter ses papiers."] = "[Check] %s refused to show their papers.",
    ["[Contrôle] Tu présentes tes papiers à %s."] = "[Check] You show your papers to %s.",
    ["[Contrôle] Les papiers de %s sont gardés par %s."] = "[Check] %s's papers are held by %s.",
    ["[Contrôle] Aucun refus à forcer."] = "[Check] No refusal to force.",
    ["[Papiers] Vise un soldat pour lui montrer tes papiers."] = "[Papers] Aim at a soldier to show them your papers.",
    ["[Papiers] Tu montres tes papiers à %s."] = "[Papers] You show your papers to %s.",
    ["[Papiers] %s te montre ses papiers."] = "[Papers] %s shows you their papers.",
    ["[Contrôle] Tu gardes déjà les papiers de %s."] = "[Check] You already hold %s's papers.",
    ["[Contrôle] Tu gardes déjà %d papiers : rends-en avant d'en garder d'autres."] = "[Check] You already hold %d papers: give some back before keeping more.",
    ["[Contrôle] %s garde tes papiers."] = "[Check] %s is keeping your papers.",
    ["[Contrôle] Tu gardes les papiers de %s. Ils sont dans tes papiers, onglet « Papiers gardés »."] =
        "[Check] You are keeping %s's papers. They are in your papers, « Papers held » button.",
    ["[Contrôle] On t'a rendu tes papiers."] = "[Check] Your papers were given back.",
    ["[Contrôle] Papiers de %s rendus."] = "[Check] %s's papers given back.",
    ["[Contrôle] Papiers rendus."] = "[Check] Papers given back.",
    ["[Contrôle] Seule la police militaire du même camp peut garder des papiers."] = "[Check] Only the military police of the same side can keep papers.",
    ["[Contrôle] Tu ne gardes pas les papiers de %s."] = "[Check] You don't hold %s's papers.",
    ["[Contrôle] Trop loin : approche-toi de %s pour lui rendre ses papiers."] = "[Check] Too far: get closer to %s to give their papers back.",
    ["[Papiers] Tes papiers sont gardés par %s."] = "[Papers] Your papers are held by %s.",
    ["[Papiers] Tes papiers sont gardés par %s : demande-lui de te les rendre."] = "[Papers] Your papers are held by %s: ask them to give them back.",
    ["[Contrôle] Les papiers de %s sont déjà gardés par %s."] = "[Check] %s's papers are already held by %s.",
})

