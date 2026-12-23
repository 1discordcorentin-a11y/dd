-- oink.industries
-- lua source: addons/common_computer/lua/common_computer/lang/fr.lua
--[[
    I'm regrouping all strings in one file because it's more easier to translate than
    having to move in each application lang file.
]]

-- Common
ComComp.Lang["startmenu"] = "Menu démarrer"
ComComp.Lang["disabledapp"] = "L'application %q est désactivé !"
ComComp.Lang["shutdown"] = "Éteindre"
ComComp.Lang["take"] = "Prendre"
ComComp.Lang["use"] = "Utiliser"
ComComp.Lang["laptop"] = "Laptop"
ComComp.Lang["desktop_computer"] = "Ordinateur de bureau"
ComComp.Lang["projector"] = "Projecteur"
ComComp.Lang["printer"] = "Imprimante"
ComComp.Lang["3dprinter"] = "Imprimante 3D"
ComComp.Lang["phone"] = "Téléphone"
ComComp.Lang["dropoff"] = "Déposer"
ComComp.Lang["configuration"] = "Configuration"
ComComp.Lang["yes"] = "Oui"
ComComp.Lang["no"] = "Non"
ComComp.Lang["ok"] = "Ok"
ComComp.Lang["warning"] = "Attention"
ComComp.Lang["remove"] = "Supprimer"
ComComp.Lang["back"] = "Retour"
ComComp.Lang["buy"] = "Acheter"
ComComp.Lang["view"] = "Voir"
ComComp.Lang["price"] = "Prix"
ComComp.Lang["add"] = "Ajouter"
ComComp.Lang["name"] = "Nom"
ComComp.Lang["description"] = "Description"
ComComp.Lang["send"] = "Envoyer"
ComComp.Lang["footer"] = "Base de page"
ComComp.Lang["camera"] = "Caméra"
ComComp.Lang["save"] = "Sauvegarder"
ComComp.Lang["open"] = "Ouvrir"
ComComp.Lang["cancel"] = "Annuler"
ComComp.Lang["file"] = "Fichier"
ComComp.Lang["new"] = "Nouveau"
ComComp.Lang["color"] = "Couleur"
ComComp.Lang["previous"] = "Précédent"
ComComp.Lang["next"] = "Suivant"
ComComp.Lang["chromium_branch"] = "Vous devez utiliser la branche chrome du Garry's Mod pour utiliser cette fonctionnalité."

ComComp.Lang["phone_incall"] = "Appel en cours..."
ComComp.Lang["phone_dialing"] = "Numérotation"
ComComp.Lang["phone_incomingcall"] = "Appel entrant"
ComComp.Lang["phone_answer"] = "Répondre"
ComComp.Lang["phone_decline"] = "Raccrocher"
ComComp.Lang["phone_configure_title"] = "Configuration du téléphone"
ComComp.Lang["phone_configure"] = "Vous pouvez configurer votre téléphone en cliquant avec le bouton droit de la souris et en changeant son nom, vous pouvez également activer le mode \"wall\" pour plus de style. Une fois créé, votre téléphone est accessible de n'importe où."

-- Camera
if not ComComp.IsAppDisabled("camera") then -- Don't waste memory
    ComComp.Lang["camera_filesaved"] = "La photo a été sauvegardée sous %s"
end

-- Connect4
if not ComComp.IsAppDisabled("connect4") then
    ComComp.Lang["connect4"] = "Puissance 4"
    ComComp.Lang["connect4_choose_color"] = "Votre couleur:"
    ComComp.Lang["connect4_wantplay"] = "Souhaite jouer"
    ComComp.Lang["connect4_sentrequest"] = "Invitation envoyée"
    ComComp.Lang["connect4_redwin"] = "Les rouges ont gagnés !"
    ComComp.Lang["connect4_yellowwin"] = "Les jaunes ont gagnés !"
end

-- G-Cord
if not ComComp.IsAppDisabled("gcord") then
    ComComp.Lang["gcord"] = "G-Cord"
    ComComp.Lang["gcord_invaliduser"] = "invalid-user"
    ComComp.Lang["gcord_searchbar"] = "Chercher/Démarrer une nouvelle conversation"
    ComComp.Lang["gcord_joincall"] = "Se joindre à l'appel"
    ComComp.Lang["gcord_decline"] = "Refuser"
    ComComp.Lang["gcord_incomingcall"] = "Appel entrant..."
    ComComp.Lang["gcord_heavy"] = "Ce fichier est trop lourd!"
    ComComp.Lang["gcord_advanced"] = "Utilisation avancée"
    ComComp.Lang["gcord_sendfiles"] = "Vous pouvez envoyer des fichiers très facilement en cliquant sur l'icône \"plus\" qui peut être utilisée pour envoyer vos captures d'écran ou même vos créations voxels à vos amis !"
end

-- Doc browser
if not ComComp.IsAppDisabled("docbrowser") then
    ComComp.Lang["docbrowser"] = "Navigateur de documents"
    ComComp.Lang["docbrowser_listdoc"] = "Liste des documents:"
    ComComp.Lang["docbrowser_result"] = "résultat(s) !"
    ComComp.Lang["docbrowser_title"] = "Titre"
    ComComp.Lang["docbrowser_author"] = "Auteur"
    ComComp.Lang["docbrowser_action"] = "Action"
    ComComp.Lang["docbrowser_remove_title"] = "Supprimer le document"
    ComComp.Lang["docbrowser_remove_desc"] = "Êtes-vous sûr de vouloir supprimer le document?"
    ComComp.Lang["docbrowser_remove_btn"] = "Supprimer"
end

-- File browser
if not ComComp.IsAppDisabled("filebrowser") then
    ComComp.Lang["explorer"] = "Explorateur de fichiers"
    ComComp.Lang["explorer_filename"] = "Nom du fichier :"
    ComComp.Lang["explorer_setaswallpaper"] = "Définir comme fond d'écran"
    ComComp.Lang["explorer_editwithnotepad"] = "Modifier avec notepad"
    ComComp.Lang["recyclebin"] = "Corbeille"
end

-- Firefox
if not ComComp.IsAppDisabled("browser") then
    ComComp.Lang["browser"] = "Navigateur internet"
end

-- Flappy Bird
if not ComComp.IsAppDisabled("flappybird") then
    ComComp.Lang["flappy"] = "Flappy Online"
    ComComp.Lang["flappy_play"] = "Cliquez pour jouer !"
    ComComp.Lang["flappy_score"] = "Vous avez marqué %u point(s)!"
    ComComp.Lang["flappy_mvp"] = "MVP: %s (%u)"
end

-- Notepad
if not ComComp.IsAppDisabled("notepad") then
    ComComp.Lang["notepad"] = "Notepad"
    ComComp.Lang["notepad_file_filesaved"] = "Le fichier a été sauvegardé sous %s"
end

-- Paint
if not ComComp.IsAppDisabled("paint") then
    ComComp.Lang["paint"] = "Paint"
end

-- Photos
if not ComComp.IsAppDisabled("photos") then
    ComComp.Lang["photos"] = "Photos"
    ComComp.Lang["photos_invalid"] = "Image invalide"
end

-- Safepay
if not ComComp.IsAppDisabled("safepay") then
    ComComp.Lang["safepay"] = "SafePay"
    ComComp.Lang["safepay_goingtobuy"] = "Vous allez acheter: "
    ComComp.Lang["safepay_buybtn"] = "Acheter"
    ComComp.Lang["safepay_price"] = "Prix"
    ComComp.Lang["safepay_nomoney"] = "Vous n'avez pas assez d'argent"
end

-- Security Camera
if not ComComp.IsAppDisabled("security_camera") then
    ComComp.Lang["security_camera"] = "Caméra de sécurité"
    ComComp.Lang["security_camera_nosignal"] = "Aucun signal"
    ComComp.Lang["security_camera_filesaved"] = "La photo a été sauvegardée sous %s"
    ComComp.Lang["security_camera_nocoowner"] = "Pas de copropriété"
    ComComp.Lang["security_camera_coowner"] = "Copropriétaire: %s"
    
    ComComp.Lang["security_camera_adding_coowner_title"] = "Ajout d'un copropriétaire"
    ComComp.Lang["security_camera_adding_coowner"] = "Vous pouvez ajouter un copropriétaire en cliquant sur le texte en haut à gauche de la demande."
    ComComp.Lang["security_camera_moving_title"] = "Déplacer la caméra"
    ComComp.Lang["security_camera_moving"] = "Vous pouvez déplacer et zoomer la caméra en utilisant vos touches de mouvement par défaut et la molette de votre souris."
end

-- Settings
if not ComComp.IsAppDisabled("settings") then
    ComComp.Lang["settings"] = "Paramètres"
    ComComp.Lang["settings_appearance"] = "Apparence"
    ComComp.Lang["settings_wallpaper"] = "Fond d'écran"
end

-- Slicer
if not ComComp.IsAppDisabled("slicer") then
    ComComp.Lang["slicer"] = "Slicer"
    ComComp.Lang["slicer_print"] = "Imprimer"
    ComComp.Lang["slicer_print_voxel"] = "Modèle voxel"
    ComComp.Lang["slicer_print_import_voxel"] = "Importer Voxel"
    ComComp.Lang["slicer_print_heavy"] = "Désolé, ce fichier est trop lourd pour être imprimé !"
    ComComp.Lang["slicer_print_errorlimit"] = "Veuillez attendre %i secondes avant d'imprimer un autre objet !"
    ComComp.Lang["slicer_print_start"] = "L'impression a démarrée dans l'imprimante la plus proche"
    ComComp.Lang["slicer_print_nofound"] = "Aucune imprimante n'a été trouvée"

    ComComp.Lang["slicer_config_modelpath"] = "Path du modèle"
    ComComp.Lang["slicer_config_name"] = "Nom"
    ComComp.Lang["slicer_config_class"] = "Class"
    ComComp.Lang["slicer_config_skin"] = "Skin"
    ComComp.Lang["slicer_config_scale"] = "Taille du modèle"
    ComComp.Lang["slicer_config_price"] = "Prix"
    ComComp.Lang["slicer_config_duration"] = "Durée"
    ComComp.Lang["slicer_config_speed"] = "Vitesse"
    ComComp.Lang["slicer_config_simulate"] = "Simuler"
    ComComp.Lang["slicer_config_finish"] = "Sauvegarder"
    ComComp.Lang["slicer_config_unnamed"] = "Sans nom"
    
    ComComp.Lang["slicer_printing_voxel_title"] = "Impression de modèles Voxel"
    ComComp.Lang["slicer_printing_voxel"] = "Vous pouvez imprimer votre création en appuyant sur le bouton \"Importer Voxel\" !"
    ComComp.Lang["slicer_printing_result"] = "Voici le résultat !"
end

-- Onion
if not ComComp.IsAppDisabled("onion") then
    ComComp.Lang["onionbrowser"] = "Onion Browser"
    ComComp.Lang["onion_dn_title"] = "<img style='max-width:85px; height:auto;'src='https://i.imgur.com/sWdKIOI.png'>Your<span style='color: #ff4a4a;'>Target</span>"
    ComComp.Lang["onion_dn_subtitle"] = "Acheter des armes et des munitions à bas prix"
    ComComp.Lang["onion_dn_categories"] = "Catégories: "
    ComComp.Lang["onion_dn_cat_edit"] = "Ajouter/Modifier une catégorie"
    ComComp.Lang["onion_dn_art_edit"] = "Ajouter/Modifier un article"
    ComComp.Lang["onion_dn_articles"] = "Articles: "
    ComComp.Lang["onion_dn_gmodClass"] = "Gmod class"
    ComComp.Lang["onion_dn_imageUrl"] = "URL de l'image"
    ComComp.Lang["onion_dn_goingBuy"] = "Vous allez acheter: "
    ComComp.Lang["onion_dn_locChoose"] = "Sélectionnez un lieu de livraison: "
    ComComp.Lang["onion_dn_loading"] = "Chargement ..."
    ComComp.Lang["onion_dn_footer"] = "<img style='max-width:32px; height:auto;' src='https://i.imgur.com/JUdrQRy.png'><br>Nous n'acceptons que les paiements par bitcoin"
    ComComp.Lang["onion_dn_modalfooter"] = "Aucun remboursement ne peut être effectué. Le délai de livraison peut varier considérablement, de 1 jour à 4 mois. Veuillez garder un œil sur l'adresse de livraison."
    ComComp.Lang["onion_dn_success"] = "Votre commande a été passée avec succès ! Votre colis arrivera en %G minutes"
    ComComp.Lang["onion_dn_nodeliveryloc"] = "Vous n'avez pas précisé le lieu de livraison !"
    ComComp.Lang["onion_usage_title"] = "Utilisation du darknet"
    ComComp.Lang["onion_usage"] = "Pour utiliser le darknet, utilisez le lien <colour=41, 128, 185, 255>%s</colour> et procédez à vos achats"
end

-- Voxel
if not ComComp.IsAppDisabled("voxel") then
    ComComp.Lang["voxel"] = "Voxel Editor"
    ComComp.Lang["voxel_move"] = "Maintenir espace + zqsd pour se déplacer"
    ComComp.Lang["voxel_movement_title"] = "Mouvement"
    ComComp.Lang["voxel_movement"] = "Vous pouvez vous déplacer dans l'éditeur en maintenant la touche espace enfoncée et en utilisant vos touches de déplacement par défaut. Vous pouvez également tourner en orbite autour d'un cube en maintenant le bouton central de la souris enfoncé tout en déplaçant votre souris."
end

-- Word
if not ComComp.IsAppDisabled("word") then
    ComComp.Lang["word"] = "Word"
    ComComp.Lang["word_placeholder"] = "Tapez votre texte..."
    ComComp.Lang["word_doc_publish"] = "Publier le document"
    ComComp.Lang["word_publish_title"] = "Titre:"
    ComComp.Lang["word_publish_category"] = "Catégorie:"
    ComComp.Lang["word_publish_btn"] = "Publier"
    ComComp.Lang["word_print"] = "Imprimer"
    ComComp.Lang["word_project"] = "Projeter"
    ComComp.Lang["word_background"] = "Fond"
    ComComp.Lang["word_print_errorlimit"] = "Veuillez patienter %i secondes avant d'imprimer un autre document !"
    ComComp.Lang["word_print_nofound"] = "Aucune imprimante n'a été trouvée"
    ComComp.Lang["word_print_start"] = "L'impression a commencé dans l'imprimante la plus proche"
    ComComp.Lang["word_project_nofound"] = "Aucun projecteur n'a été trouvé"
    ComComp.Lang["word_project_start"] = "Le document a été projeté sur le projecteur le plus proche"
    
    ComComp.Lang["word_creating_document_title"] = "Créations de documents"
    ComComp.Lang["word_creating_document"] = "Vous pouvez créer des documents à l'aide de l'application Word, vous pouvez formater votre texte en sélectionnant le texte souhaité. Vous pouvez également choisir le style de votre feuille ! \n\n <font=ComComp16Bold>Tip:</font> Si vous souhaitez ajouter une image à votre document, copiez le lien de l'image dans votre document, sélectionnez-le et cliquez sur le bouton \"image\""
    ComComp.Lang["word_creating_created_document"] = "Une fois que votre document est terminé et enregistré, vous pouvez y accéder à partir de l'application \"Document Browser\", c'est là que vous pouvez l'imprimer ou le projeter."
end

-- Help center
if not ComComp.IsAppDisabled("helpcenter") then
    ComComp.Lang["helpcenter"] = "Centre d'aide"
end
