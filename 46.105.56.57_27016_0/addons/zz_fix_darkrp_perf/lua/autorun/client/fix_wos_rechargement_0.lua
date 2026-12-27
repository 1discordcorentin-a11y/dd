-- oink.industries
-- lua source: addons/zz_fix_darkrp_perf/lua/autorun/client/fix_wos_rechargement.lua
-- =====================================================================
--  Sunset EasyRP — Connexion : ne plus recharger tous les modeles pour rien
--
--  SUNSET PERF 17/12/2026 : mesure externe d'une connexion (_outils/mesure_connexion,
--  17/12 12h59). Juste apres le Lua, la memoire du jeu tombe d'un coup de 6,2 a 4,4 Go,
--  puis le jeu relit 4 Go de modeles et de textures pendant ~50 s, fenetre figee ; il
--  recommence a la premiere image affichee.
--  Cause : l'addon workshop [wOS] DynaBase (2916561591) lance "r_flushlod" (jeter et
--  recharger TOUS les modeles) deux fois a chaque connexion :
--    1. hook InitLoadAnimations / FixConflictingBases : remonte son propre .gma par-dessus
--       les autres au cas ou un autre addon fournirait aussi models/m_anm.mdl ;
--    2. au premier PostRender, pour que les modeles de joueur prennent la liste
--       d'animations qu'il vient d'ecrire dans data/wos/dynabase/anim_dynamic*.dat.
--
--  Ces fichiers restent sur le PC du joueur d'une visite a l'autre : s'ils n'ont pas
--  change, les modeles charges avec la carte ont DEJA la bonne liste. Donc :
--    - meme liste qu'a la derniere visite : aucun rechargement ;
--    - premiere visite, ou liste differente (autre serveur entre-temps, extension
--      ajoutee) : un seul rechargement, pendant l'ecran de chargement ;
--    - un autre addon du joueur remplace vraiment models/*_anm.mdl : wOS fait comme avant.
--  Les animations (taunts, emotes) sont les memes dans tous les cas, et un changement de
--  liste en cours de partie (menu wOS) garde le code d'origine.
--
--  Coupure, sur le PC du joueur : sunset_wos_rapide 0 puis se reconnecter.
--  Ordre : autorun/client passe apres autorun (ou wOS se charge) et avant le gamemode
--  (ou wOS recharge). Nouveau fichier client : arrive au prochain redemarrage.
-- =====================================================================

local cvActif = CreateClientConVar("sunset_wos_rapide", "1", true, false,
    "1 = ne recharge tous les modeles a la connexion que si la liste d'animations a change, 0 = comme wOS")

local D = wOS and wOS.DynaBase
if not D or not cvActif:GetBool() then return end
if D.InitCompleted then return end -- lua refresh en jeu : le chargement est deja passe

local EXT = WOS_DYNABASE_FILE_EXTENSION or ".dat"
local LISTES = { "anim_dynamic", "anim_dynamic_male", "anim_dynamic_female", "anim_dynamic_zombie" }
local BASES = {
    ["models/m_anm.mdl"] = "anim_dynamic_maleptr",
    ["models/f_anm.mdl"] = "anim_dynamic_femaler",
    ["models/z_anm.mdl"] = "anim_dynamic_zombier",
}

local function lireListes()
    local t = {}
    for i, s in ipairs(LISTES) do
        t[i] = file.Read("wos/dynabase/" .. s .. EXT, "DATA") or ""
    end
    return t
end

-- Le jeu voit-il bien les bases d'animation de DynaBase, et pas celles d'un autre addon ?
-- Celles de DynaBase renvoient a ses fichiers anim_dynamic_* : on cherche ce nom dedans.
-- (Comparer avec file.Read(fichier, titre de l'addon) ne marchait pas : mesure du 17/12 13h33,
-- le correctif se croyait en conflit et laissait wOS tout recharger.)
local function sansConflit()
    for sBase, sNom in pairs(BASES) do
        local sVu = file.Read(sBase, "GAME")
        if not sVu or not string.find(sVu, sNom, 1, true) then return false, sBase, sVu and #sVu or 0 end
    end
    return true
end

local bLibre, sBase, iTaille = sansConflit()
if not bLibre then
    print(("[Sunset] Animations wOS : un autre addon remplace %s (%d octets), rechargement d'origine"):format(sBase, iTaille))
    return
end

local tAvant = lireListes() -- la liste avec laquelle le jeu a charge les modeles de la carte
hook.Remove("InitLoadAnimations", "wOS.DynaBase.FixConflictingBases")

-- Initialize passe apres CreateTeams, ou wOS ecrit ses listes et demande le rechargement
hook.Add("Initialize", "SunsetWosRechargement", function()
    if not D.InitCompleted or not D.ReloadModelBool then return end
    local bPareil = true
    for i, s in ipairs(lireListes()) do
        if s == "" or s ~= tAvant[i] then bPareil = false break end
    end

    D.ReloadModelBool = false -- annule celui de la premiere image
    D.DataCachePass = 0
    D.FIRST_TIME_LOADED = true
    if not bPareil then RunConsoleCommand("r_flushlod") end
    hook.Call("PostLoadAnimations")
    print(bPareil and "[Sunset] Animations wOS : liste inchangee, aucun rechargement des modeles"
        or "[Sunset] Animations wOS : nouvelle liste, un seul rechargement des modeles")
end)

