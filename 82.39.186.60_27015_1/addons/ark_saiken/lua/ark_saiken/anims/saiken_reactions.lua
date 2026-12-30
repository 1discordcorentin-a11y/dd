-- oink.industries
-- lua source: addons/ark_saiken/lua/ark_saiken/anims/saiken_reactions.lua
-- saiken_reactions.lua (26/11/2026, Toshi : « dans la bulle ... je veux la meme animation que tu avais mis dans la bulle Suiton ...
-- exactement la meme ») : reactions communes Storm de la victime (1cmnsta0 / 1cmndwn0 / 1cmndxn0), modele d'anims de la prison
-- Suiton (pc8, lui-meme copie du Doton) COPIE A L'IDENTIQUE sous un nom Saiken (nom interne du MDL change, sequences inchangees).
ARK_SAIKEN.AjouterAnims("models/slayn/arkaia/arkaia_saiken/anims/arkaia_saiken_reactions.mdl", {
    ["arkaia_doton_garde_sta0"] = { duree = 1.4000, boucle = false },  -- 1cmnsta0 : touche, jouee au ralenti dans la bulle
    ["arkaia_doton_garde_dwn0"] = { duree = 1.5667, boucle = false },  -- 1cmndwn0 : chute a l'eclatement
    ["arkaia_doton_garde_dxn0"] = { duree = 0.5333, boucle = false },  -- 1cmndxn0 : se releve
})

