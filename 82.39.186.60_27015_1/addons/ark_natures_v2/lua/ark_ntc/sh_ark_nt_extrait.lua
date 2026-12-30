-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_ntc/sh_ark_nt_extrait.lua
-- ───────────────────────────────────────────────────────────────
-- EXTRAIT d'ark_natures (livraison Slayn du 03/12/2026, ajout de l'extrait).
-- Seule la CAGE DE FOUDRE (Raiton_11 = Hiden Raiton, cage S+ d'origine, validée par Toshi le 28/11)
-- est livrée avec ses effets. Les 53 autres jutsus de nature sont COUPÉS par la liste blanche ci-dessous :
-- leurs particules, textures et sons ne sont pas dans l'extrait.
-- Le code des 5 natures reste chargé tel quel (moteur d'origine). Seuls 4 points sont filtrés :
--   * sv_ark_nt_lancer.lua         : lancement refusé hors liste (avant les signes) ;
--   * sh_ark_nt_chargement.lua     : liste des jutsus (ark_nt_liste, arme de test, complétion) filtrée ;
--   * sh_ark_nt_resolution.lua     : seuls les effets de la liste sont précachés / résolus ;
--   * cl_ark_nt_prechargement.lua  : préchargement client limité aux jutsus de la liste.
-- Garde-fou : si ark_natures COMPLET est aussi monté (particles/arkaia_nt_k1.pcf présent), la liste blanche
-- se coupe d'elle-même et tout se comporte comme ark_natures complet (fichiers communs identiques).
-- ───────────────────────────────────────────────────────────────

ARK_NTC = ARK_NTC or {}
local X = ARK_NTC.Extrait or {}
ARK_NTC.Extrait = X

-- jutsus lançables (id BaseSkill)
X.JUTSUS = {
    Raiton_11 = true,       -- cage de foudre (Hiden Raiton)
}
-- effets (clés de ARK_NTC.Assets.VFX) livrés : ceux de Raiton_11, du passif Raiton (étourdissement) et de
-- l'étourdissement commun du moteur (sv_ark_nt_effets.lua)
X.VFX = {
    NS_Raiton_Rang_S_plus__Cage = true,
    NS_Raiton_Rang_S_plus__Sphere = true,
    NS_Raiton_Rang_S_plus__Hit = true,
    NS_Raiton_Rang_C_Hit = true,
    ARK_Raiton_Rang_C_Hit = true,
    ARK_Stun_Final = true,
}

X.COMPLET_PRESENT = file.Exists("particles/arkaia_nt_k1.pcf", "GAME")
X.ACTIF = not X.COMPLET_PRESENT

-- Interrupteur. Arkaia (12/12/2026) : 1 par defaut et non archive (comme les autres kits V2 : c'est le mode des natures V2
-- qui decide si la technique existe) ; 0 coupe la cage pour tous.
X.cvar = CreateConVar("ark_raiton_hiden_cage", "1", bit.bor(FCVAR_REPLICATED, FCVAR_NOTIFY), "Hiden Raiton, cage de foudre : 1 = autorisee, 0 = refusee")
function ARK_NTC.CageOuverte() return X.cvar:GetBool() end
-- Arkaia : aucune demande de lancement venue d'un CLIENT (ancienne commande ark_nt_lancer, arme de test) : la barre de combat
-- est la seule porte (ark_nv2/raccords/sv_raiton_cage.lua).
function ARK_NTC.ClientPeutLancer()
    return false
end

function ARK_NTC.JutsuAutorise(id)
    if not X.ACTIF then return true end
    return X.JUTSUS[id] == true
end

function ARK_NTC.VfxAutorise(nom)
    if not X.ACTIF then return true end
    return X.VFX[nom] == true
end

if X.ACTIF then
    MsgC(Color(120, 200, 255), "[ark_nt] extrait : seule la cage de foudre (Raiton_11) est active, les autres jutsus de nature sont coupés.\n")
else
    MsgC(Color(255, 200, 80), "[ark_nt] extrait : ark_natures complet détecté, liste blanche coupée (comportement d'ark_natures complet).\n")
end

