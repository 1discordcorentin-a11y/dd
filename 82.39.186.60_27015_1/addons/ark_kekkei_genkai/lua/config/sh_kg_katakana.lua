-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/config/sh_kg_katakana.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- ============================================================================
--  LES NOMS DE KEKKEI GENKAI, ECRITS POUR ETRE LUS A VOIX HAUTE
--
--  La voix de l'annonce est japonaise. Elle lit correctement un nom japonais a
--  condition qu'on le lui ecrive en KATAKANA : le romaji lui fait deviner, et
--  elle devine mal — « Hyoton » sort « hi-o-tonne ».
--
--  CETTE TABLE EST DE LA DONNEE, PAS DE LA MECANIQUE. Elle ne donne aucun
--  pouvoir, ne modifie aucun tirage, et ne change rien pour un joueur qui ne
--  l'entend pas. Elle vit ici, a cote de `ARK_KG_RARITY`, parce que c'est un
--  attribut du Kekkei Genkai au meme titre que sa rarete.
--
--  AUCUN KG NE PEUT ETRE MUET. La table couvre les dix-neuf familles connues du
--  serveur ; tout nom qu'elle ignore passe par la conversion automatique plus
--  bas. Un KG ajoute demain aura donc une prononciation le jour de son ajout,
--  approximative peut-etre, mais jamais absente — et c'est exactement ce qui
--  manquait : `Komyoton` et `Sakin`, deux Legendaires, n'avaient pas de ligne.
-- ============================================================================

--- Les familles connues, et leur prononciation.
---
--- L'ECRITURE EST CELLE DU JAPONAIS, pas une transcription du francais. Le
--- « ton » final de la plupart des familles est le suffixe 遁 (とん) des
--- techniques : il s'ecrit トン partout, sans exception.
ARK_KG_KATAKANA = {
    -- Commun
    Deiton     = "デイトン",        -- 泥遁, la boue
    Taiton     = "タイトン",        -- le corps
    Meiton     = "メイトン",        -- 冥遁, les tenebres

    -- Rare
    Hyoton     = "ヒョウトン",      -- 氷遁, la glace
    Ranton     = "ラントン",        -- 嵐遁, la tempete
    Yoton      = "ヨウトン",        -- 溶遁, la lave

    -- Épique
    Jikuton    = "ジクウトン",      -- 時空遁, l'espace-temps
    Shoton     = "ショウトン",      -- 晶遁, le cristal
    Shakuton   = "シャクトン",      -- 灼遁, la brulure
    Bakuton    = "バクトン",        -- 爆遁, l'explosion
    Inkuton    = "インクトン",      -- l'encre

    -- Légendaire
    Sokuton    = "ソクトン",
    Komyoton   = "コウミョウトン",  -- 光明遁, la lumiere
    Sakin      = "サキン",          -- 砂金, la poudre d'or
    Kuton      = "クトン",
    Mokuton    = "モクトン",        -- 木遁, le bois

    -- Familles de l'arbre qui ne tombent pas au tirage. Elles n'ont pas de
    -- rarete, donc pas d'annonce ; leur prononciation est la quand meme, pour
    -- le jour ou elles en auront une.
    Futton     = "フットン",        -- 沸遁, la vapeur — le tsu double
    Jiton      = "ジトン",          -- 磁遁, le magnetisme
    Kami       = "カミ",
}

--- La prononciation d'une famille, toujours.
---
--- REND TOUJOURS QUELQUE CHOSE POUR UN NOM NON VIDE. Une table figee redevient
--- incomplete au premier KG ajoute, et c'est ainsi que deux Legendaires se sont
--- retrouves sans ligne. Le repli n'est pas aussi bon qu'une entree ecrite a la
--- main — il ne sait pas que « Hyo » se dit ヒョウ et non ヒヨ — mais il vaut
--- infiniment mieux qu'une annonce amputee de son sujet.
---
--- @param famille string le nom interne, « Hyoton »
--- @return string|nil les katakana, ou nil si le nom est vide
function ARK_KG_Katakana(famille)
    if not isstring(famille) or famille == "" then return nil end

    local ecrit = ARK_KG_KATAKANA[famille]
    if ecrit then return ecrit end

    -- Le repli : la meme conversion que pour les noms de joueurs. Elle vit dans
    -- le generateur ; ici on se contente de ne rien inventer si elle manque.
    if ARK_RomajiKatakana then
        local auto = ARK_RomajiKatakana(famille)
        if auto and auto ~= "" then return auto end
    end

    return nil
end

--- Cette famille merite-t-elle l'annonce au serveur entier ?
---
--- TOUTE FAMILLE QUI A UNE RARETE. Slayn a d'abord voulu « Épique et plus »
--- (2 septembre), puis les Rares (11 septembre), puis les Communs aussi
--- (24 novembre) : plus personne ne se tait. La frontiere est lue dans
--- `ARK_KG_RARITY_MUETTE` (vide aujourd'hui), pas recopiee ici : elle a sa
--- propre table parce qu'elle ne coincide plus avec le verrou du menu de combat.
---
--- UNE FAMILLE SANS RARETE NE S'ANNONCE PAS. C'est le cas de celles qui ne
--- tombent pas au tirage : elles n'arrivent que par le staff, et le staff ne
--- declenche jamais l'annonce.
---
--- @return boolean, string|nil merite l'annonce, et la rarete lue
function ARK_KG_MeriteAnnonce(famille)
    if not isstring(famille) or famille == "" then return false, nil end

    local rarete = ARK_KG_RARITY and ARK_KG_RARITY[famille]
    if not rarete then return false, nil end

    -- Sans la table, PERSONNE ne s'annonce : un fichier de config absent ne
    -- doit pas transformer chaque tirage en annonce.
    local merite = ARK_KG_RARITY_MUETTE ~= nil
               and ARK_KG_RARITY_MUETTE[rarete] ~= true

    -- ET IL FAUT SAVOIR LE PRONONCER. Une annonce sans nom de KG n'a pas de
    -- sujet : mieux vaut se taire que sonner les carillons pour rien.
    if merite and not ARK_KG_Katakana(famille) then return false, rarete end

    return merite == true, rarete
end

