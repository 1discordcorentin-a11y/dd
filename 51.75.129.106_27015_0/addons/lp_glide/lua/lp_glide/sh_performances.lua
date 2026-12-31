-- oink.industries
-- lua source: addons/lp_glide/lua/lp_glide/sh_performances.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : puissance des véhicules de police, BAC, CRS et RAID (partagé ; lu par lp_gl_base au serveur)
    lp_glide v193 (15/11/2026) — remplace l'ancien multiplicateur LPGlide.PUISSANCE (couple × 1,25, pont × 0,9).
    v216 (28/12/2026) : quand la conduite 2.0 est active (lp_glide_conduite 1), le moteur de chaque véhicule vient de sa
    fiche (lp_glide/sh_fiches.lua + sh_calibrage.lua), posée après cette table. Celle-ci ne sert plus que de secours
    quand le module est coupé (lp_glide_conduite 0).

    Calibré au banc hors jeu (moteur et roues de Glide, module de conduite 1.5.0) par rapport aux voitures civiles :
      civiles courantes 6,5-10 s au 0-100 et 165-225 km/h ; sportives (GT-R 6,0 s / 241, G 63 6,3 / 257).
      Police / BAC / CRS légères : 4,7-4,9 s, 230-240 km/h (au-dessus de toute civile courante).
      SUV et monospaces : 5,5-6,1 s, 210-220 ; Berlingo 7,2 / 185 ; fourgons 8,9 / 165 ; blindés : PVP 10,2 s / 140, Titus 9,3 s / 120.
      v194 (15/11) : accélération + 15 % sur demande (couple), vitesses max inchangées.

    Par classe de VARIANTE (le modèle et ses versions civiles ne changent pas) :
      couple = { à bas régime, à haut régime }  (MinRPMTorque, MaxRPMTorque)
      pont   = DifferentialRatio (plus petit = vitesse max plus haute, accélération plus douce)
      cible  = { 0-100 km/h (s), vitesse max (km/h) } mesurés au banc (pour mémoire)
    Tous : boîte rapide (FastTransmission : passages de rapport 2 × plus courts).
    Motos non concernées. Un véhicule absent de cette liste garde ses réglages d'origine.
---------------------------------------------------------------------------]]
LPGlide = LPGlide or {}

LPGlide.PERFORMANCES = {
    -- Police nationale
    lp_gl_police_citroen_berlingo      = { couple = {  6607,  8075 }, pont = 0.586, cible = { 7.2, 185 } },
    lp_gl_police_megane_4_estate       = { couple = {  6837,  7862 }, pont = 0.614, cible = { 4.7, 240 } },
    -- v208 (06/12) : traction pure (comme le vrai 5008) : même 0-100 / vitesse max avec moins de couple, sans patinage
    lp_gl_police_peugeot_5008          = { couple = {  5790,  6750 }, pont = 0.539, cible = { 5.4, 220 } },
    lp_gl_police_peugeot_508           = { couple = { 10405, 12140 }, pont = 0.428, cible = { 4.9, 235 } },
    -- 18/11 (v2) : Octavia RS 4x4, puissante et maniable (banc : 4,4 s / 247 km/h, rayons de virage plus courts que la 508)
    lp_gl_police_skoda_octavia         = { couple = {  9500,  8200 }, pont = 0.580, cible = { 4.4, 247 } },
    lp_gl_police_touran                = { couple = {  8643, 10083 }, pont = 0.478, cible = { 5.8, 210 } },
    lp_gl_police_touran_prefecture     = { couple = {  8643, 10083 }, pont = 0.478, cible = { 5.8, 210 } },
    -- BAC
    lp_gl_bac_megane_4_estate          = { couple = {  6837,  7862 }, pont = 0.614, cible = { 4.7, 240 } },
    lp_gl_bac_passat                   = { couple = { 11061, 12587 }, pont = 0.550, cible = { 4.7, 240 } },
    lp_gl_bac_passat_blanc             = { couple = { 11061, 12587 }, pont = 0.550, cible = { 4.7, 240 } },
    lp_gl_bac_passat_gris              = { couple = { 11061, 12587 }, pont = 0.550, cible = { 4.7, 240 } },
    lp_gl_bac_peugeot_308              = { couple = {  9168, 10661 }, pont = 0.432, cible = { 4.9, 230 } },
    -- CRS
    lp_gl_crs_master_2020              = { couple = {  7832,  9008 }, pont = 0.493, cible = { 8.9, 165 } },
    lp_gl_crs_master_van               = { couple = {  7823,  8997 }, pont = 0.493, cible = { 8.9, 165 } },
    lp_gl_crs_master_vct               = { couple = {  7847,  9026 }, pont = 0.493, cible = { 8.9, 165 } },
    lp_gl_crs_megane_4_estate          = { couple = {  6837,  7862 }, pont = 0.614, cible = { 4.7, 240 } },
    -- v210 (16/12) : Clio IV BAC volontairement absente (mêmes réglages que la Clio civile, demande du 16/12).
    -- v210 (16/12) : Trafic PN Paolo, ESTIMÉS (pas de banc) : un peu plus vif qu'un Master (plus léger), ~8,4 s / 170 km/h
    lp_gl_crs_trafic_mo_refl           = { couple = {  7370,  8480 }, pont = 0.489, cible = { 8.4, 170 } },
    lp_gl_crs_trafic_crs               = { couple = {  7370,  8480 }, pont = 0.489, cible = { 8.4, 170 } },
    -- RAID
    lp_gl_raid_g63_banalisee           = { couple = {  9863, 12442 }, pont = 0.625, cible = { 4.4, 255 } },
    lp_gl_raid_pvp                     = { couple = { 12377, 14027 }, pont = 0.657, cible = { 10.2, 140 } },
    lp_gl_raid_renault_master_van      = { couple = {  7823,  8997 }, pont = 0.493, cible = { 8.9, 165 } },
    lp_gl_raid_titus                   = { couple = {  9212, 10887 }, pont = 1.075, cible = { 9.3, 120 } },
    lp_gl_raid_toyota_land_cruiser     = { couple = { 11319, 13061 }, pont = 0.531, cible = { 6.1, 210 } },
    lp_gl_raid_volkswagen_multivan     = { couple = {  8393,  9760 }, pont = 0.498, cible = { 7.2, 190 } },
}

-- Applique la puissance d'un véhicule (appelé par lp_gl_base après ENT.LPEngine) ; renvoie true si appliquée
function LPGlide.AppliquerPerformances(ent)
    local p = LPGlide.PERFORMANCES[ent:GetClass()]
    if not p then return false end
    ent:SetMinRPMTorque(p.couple[1])
    ent:SetMaxRPMTorque(p.couple[2])
    ent:SetDifferentialRatio(p.pont)
    if ent.SetFastTransmission then ent:SetFastTransmission(true) end
    return true
end

