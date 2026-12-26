-- oink.industries
-- lua source: addons/lbdh_biere_cigarettes/lua/lbdh_biere_cigarettes/cl_anims.lua
--[[---------------------------------------------------------------------------
    LBDH · Bière et tabac — gestes animés dans Blender             [CLIENT]
    ---------------------------------------------------------------------------
    FICHIER GÉNÉRÉ par Desktop/Claude code/biere-cigarettes/anim/03_exporter.py
    à partir de gestes.json (clés réglées et rendues dans l'atelier Blender,
    02_apercu.py). Ne pas modifier à la main : modifier gestes.json, revoir la
    planche dans Blender, puis relancer l'export.

    t = 0..1 sur la fenêtre du geste ; w = poids (0 = animation du jeu) ;
    pos = point tenu par rapport aux lèvres (F devant, L gauche, U haut) ;
    axeZ/axeX = orientation de la main ; pole = coude ; tete = bascule (°) ;
    doigts = flexion par doigt (pouce..auriculaire) ; cig = cigarette en main.
-----------------------------------------------------------------------------]]

if SERVER then return end

LBDH_BC = LBDH_BC or {}
local BC = LBDH_BC

BC.AnimsOrdre = { "boire", "decapsuler", "allumer", "fumer", "sortir", "trinquer", "cendre", "offrir" }
BC.Anims = {
    boire = {
        duree = 4.57,
        prise = Vector(4.7, -2.2, -8.2),
        cles = {
            { t = 0, w = 0, cig = 0 },
            { t = 0.12, w = 1, pos = Vector(9, -3, -9), axeZ = Vector(0.2, 0, -1), axeX = Vector(0, 0.3, 1), pole = Vector(0.4, -0.6, -1), tete = 0, doigts = { { 0, 0, 0 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 } }, cig = 0 },
            { t = 0.24, w = 1, pos = Vector(0.3, 0, 0), axeZ = Vector(0.9, 0, 0.3), axeX = Vector(0, 0, 1), pole = Vector(0.5, -0.3, -1), tete = 8, doigts = { { 0, 0, 0 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 } }, cig = 0 },
            { t = 0.45, w = 1, pos = Vector(0.3, 0, 0), axeZ = Vector(0.75, 0, 0.66), axeX = Vector(0, 0, 1), pole = Vector(0.5, -0.3, -0.9), tete = 25, doigts = { { 0, 0, 0 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 } }, cig = 0 },
            { t = 0.68, w = 1, pos = Vector(0.3, 0, 0), axeZ = Vector(0.7, 0, 0.72), axeX = Vector(0, 0, 1), pole = Vector(0.5, -0.3, -0.9), tete = 28, doigts = { { 0, 0, 0 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 } }, cig = 0 },
            { t = 0.8, w = 1, pos = Vector(3, -1, -2), axeZ = Vector(0.95, 0, 0.1), axeX = Vector(0, 0, 1), pole = Vector(0.5, -0.3, -1), tete = 6, doigts = { { 0, 0, 0 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 } }, cig = 0 },
            { t = 0.92, w = 1, pos = Vector(9, -3, -9), axeZ = Vector(0.2, 0, -1), axeX = Vector(0, 0.3, 1), pole = Vector(0.4, -0.6, -1), tete = 0, doigts = { { 0, 0, 0 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 } }, cig = 0 },
            { t = 1, w = 0, cig = 0 },
        },
    },
    decapsuler = {
        duree = 4,
        prise = Vector(4.7, -2.2, -8.2),
        cles = {
            { t = 0, w = 0, cig = 0 },
            { t = 0.15, w = 1, pos = Vector(9, -1, -4), axeZ = Vector(0.15, 0.1, -1), axeX = Vector(0.2, 1, 0), pole = Vector(0.2, -0.7, -1), tete = -10, doigts = { { 0, 0, 0 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 } }, cig = 0 },
            { t = 0.3, w = 1, pos = Vector(9, -1, -3.8), axeZ = Vector(0.15, 0.1, -1), axeX = Vector(0.7, 0.7, 0), pole = Vector(0.2, -0.7, -1), tete = -12, doigts = { { 0, 0, 0 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 } }, cig = 0 },
            { t = 0.42, w = 1, pos = Vector(9, -1, -3.8), axeZ = Vector(0.15, 0.1, -1), axeX = Vector(-0.3, 1, 0), pole = Vector(0.2, -0.7, -1), tete = -12, doigts = { { 0, 0, 0 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 } }, cig = 0 },
            { t = 0.52, w = 1, pos = Vector(9, -1, -4.2), axeZ = Vector(0.15, 0.1, -1), axeX = Vector(0.6, 0.8, 0), pole = Vector(0.2, -0.7, -1), tete = -12, doigts = { { 0, 0, 0 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 } }, cig = 0 },
            { t = 0.56, w = 1, pos = Vector(9, -1, -3.2), axeZ = Vector(0.25, 0.1, -1), axeX = Vector(0.2, 1, 0), pole = Vector(0.2, -0.7, -1), tete = -6, doigts = { { 0, 0, 0 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 } }, cig = 0 },
            { t = 0.7, w = 1, pos = Vector(9, -1, -4), axeZ = Vector(0.15, 0.1, -1), axeX = Vector(0.2, 1, 0), pole = Vector(0.2, -0.7, -1), tete = -8, doigts = { { 0, 0, 0 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 } }, cig = 0 },
            { t = 0.85, w = 1, pos = Vector(7, -4, -11), axeZ = Vector(0.1, 0, -1), axeX = Vector(0.6, 0.6, 0), pole = Vector(-0.2, -0.6, -1), tete = -2, doigts = { { 0, 0, 0 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 } }, cig = 0 },
            { t = 1, w = 0, cig = 0 },
        },
    },
    allumer = {
        duree = 3.6,
        prise = Vector(5.3, -0.8, -0.6),
        cles = {
            { t = 0, w = 0, cig = 0 },
            { t = 0.15, w = 1, pos = Vector(5.4, 0.3, -1.8), axeZ = Vector(0, 0, -1), axeX = Vector(0.2, 1, 0), pole = Vector(0.35, -0.45, -1), tete = -6, doigts = { { 10, 20, 15 }, { 25, 30, 20 }, { 30, 35, 20 }, { 35, 40, 25 }, { 40, 40, 25 } }, cig = 0 },
            { t = 0.66, w = 1, pos = Vector(5.4, 0.3, -1.8), axeZ = Vector(0, 0, -1), axeX = Vector(0.2, 1, 0), pole = Vector(0.35, -0.45, -1), tete = -8, doigts = { { 10, 20, 15 }, { 25, 30, 20 }, { 30, 35, 20 }, { 35, 40, 25 }, { 40, 40, 25 } }, cig = 0 },
            { t = 0.78, w = 1, pos = Vector(1.6, 0, 0), axeZ = Vector(0, 1, -0.8), axeX = Vector(0, 0.8, 1), pole = Vector(0.35, -0.45, -1), tete = 0, doigts = { { 0, 10, 10 }, { -20, -25, -10 }, { -15, -25, -10 }, { 40, 50, 30 }, { 45, 50, 30 } }, cig = 0 },
            { t = 0.8, w = 1, pos = Vector(1.6, 0, 0), axeZ = Vector(0, 1, -0.8), axeX = Vector(0, 0.8, 1), pole = Vector(0.35, -0.45, -1), tete = 0, doigts = { { 0, 10, 10 }, { -20, -25, -10 }, { -15, -25, -10 }, { 40, 50, 30 }, { 45, 50, 30 } }, cig = 1 },
            { t = 0.88, w = 1, pos = Vector(6, -3, -6), axeZ = Vector(0, 1, -0.6), axeX = Vector(0.3, 0.6, 1), pole = Vector(0.3, -0.5, -1), tete = 0, doigts = { { 0, 10, 10 }, { -20, -25, -10 }, { -15, -25, -10 }, { 40, 50, 30 }, { 45, 50, 30 } }, cig = 1 },
            { t = 1, w = 0, cig = 1 },
        },
    },
    fumer = {
        duree = 5,
        prise = Vector(5.3, -0.8, -0.6),
        cles = {
            { t = 0, w = 0, cig = 1 },
            { t = 0.13, w = 1, pos = Vector(7, -3, -9), axeZ = Vector(0, 1, -0.6), axeX = Vector(0.3, 0.6, 1), pole = Vector(0.3, -0.5, -1), tete = 0, doigts = { { 0, 10, 10 }, { -20, -25, -10 }, { -15, -25, -10 }, { 40, 50, 30 }, { 45, 50, 30 } }, cig = 1 },
            { t = 0.23, w = 1, pos = Vector(1.6, 0, 0), axeZ = Vector(0, 1, -0.8), axeX = Vector(0, 0.8, 1), pole = Vector(0.35, -0.45, -1), tete = 0, doigts = { { 0, 10, 10 }, { -20, -25, -10 }, { -15, -25, -10 }, { 40, 50, 30 }, { 45, 50, 30 } }, cig = 1 },
            { t = 0.48, w = 1, pos = Vector(1.6, 0, 0.2), axeZ = Vector(0, 1, -0.8), axeX = Vector(0, 0.8, 1), pole = Vector(0.35, -0.45, -1), tete = 7, doigts = { { 0, 10, 10 }, { -20, -25, -10 }, { -15, -25, -10 }, { 40, 50, 30 }, { 45, 50, 30 } }, cig = 1 },
            { t = 0.6, w = 1, pos = Vector(6, -3, -6), axeZ = Vector(0, 1, -0.6), axeX = Vector(0.3, 0.6, 1), pole = Vector(0.3, -0.5, -1), tete = 2, doigts = { { 0, 10, 10 }, { -20, -25, -10 }, { -15, -25, -10 }, { 40, 50, 30 }, { 45, 50, 30 } }, cig = 1 },
            { t = 0.78, w = 0, cig = 1 },
            { t = 1, w = 0, cig = 1 },
        },
    },
    sortir = {
        duree = 3.3,
        prise = Vector(3.3, -1.7, -3.9),
        cles = {
            { t = 0, w = 0, cig = 0 },
            { t = 0.22, w = 1, pos = Vector(7, -2, -6), axeZ = Vector(0.7, 0, -0.7), axeX = Vector(0.3, 0.4, 1), pole = Vector(0.3, -0.6, -1), tete = 0, doigts = { { 0, 0, 0 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 } }, cig = 0 },
            { t = 0.45, w = 1, pos = Vector(0.4, 0, 0), axeZ = Vector(1, 0, 0), axeX = Vector(0, 0.4, 1), pole = Vector(0.4, -0.5, -1), tete = -4, doigts = { { 0, 0, 0 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 } }, cig = 0 },
            { t = 0.62, w = 1, pos = Vector(0.4, 0, 0), axeZ = Vector(1, 0, 0), axeX = Vector(0, 0.4, 1), pole = Vector(0.4, -0.5, -1), tete = -2, doigts = { { 0, 0, 0 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 } }, cig = 0 },
            { t = 0.78, w = 1, pos = Vector(7, -3, -9), axeZ = Vector(0.7, 0, -0.7), axeX = Vector(0.3, 0.4, 1), pole = Vector(0.3, -0.6, -1), tete = 0, doigts = { { 0, 0, 0 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 } }, cig = 0 },
            { t = 1, w = 0, cig = 0 },
        },
    },
    trinquer = {
        duree = 2.4,
        prise = Vector(4.7, -2.2, -8.2),
        cles = {
            { t = 0, w = 0, cig = 0 },
            { t = 0.28, w = 1, pos = Vector(15, -5, 3), axeZ = Vector(0.1, 0, -1), axeX = Vector(1, 0.3, 0), pole = Vector(0.2, -0.8, -0.6), tete = -4, doigts = { { 0, 0, 0 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 } }, cig = 0 },
            { t = 0.4, w = 1, pos = Vector(16, -5, 5), axeZ = Vector(0.15, 0, -1), axeX = Vector(1, 0.3, 0), pole = Vector(0.2, -0.8, -0.6), tete = -6, doigts = { { 0, 0, 0 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 } }, cig = 0 },
            { t = 0.62, w = 1, pos = Vector(15.5, -5, 4), axeZ = Vector(0.1, 0, -1), axeX = Vector(1, 0.3, 0), pole = Vector(0.2, -0.8, -0.6), tete = -5, doigts = { { 0, 0, 0 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 } }, cig = 0 },
            { t = 0.82, w = 1, pos = Vector(8, -5, -8), axeZ = Vector(0.1, 0, -1), axeX = Vector(1, 0.3, 0), pole = Vector(-0.1, -0.7, -1), tete = -1, doigts = { { 0, 0, 0 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 } }, cig = 0 },
            { t = 1, w = 0, cig = 0 },
        },
    },
    cendre = {
        duree = 1.8,
        prise = Vector(5.3, -0.8, -0.6),
        cles = {
            { t = 0, w = 0, cig = 1 },
            { t = 0.22, w = 1, pos = Vector(9, -5, -15), axeZ = Vector(0, 0.2, -1), axeX = Vector(1, 0.3, 0.1), pole = Vector(-0.2, -0.6, -1), tete = 3, doigts = { { 0, 10, 10 }, { -5, -10, 0 }, { -5, -10, 0 }, { 40, 50, 30 }, { 45, 50, 30 } }, cig = 1 },
            { t = 0.32, w = 1, pos = Vector(9, -5, -16.3), axeZ = Vector(0, 0.2, -1), axeX = Vector(1, 0.3, -0.2), pole = Vector(-0.2, -0.6, -1), tete = 4, doigts = { { 0, 10, 10 }, { -5, -10, 0 }, { -5, -10, 0 }, { 40, 50, 30 }, { 45, 50, 30 } }, cig = 1 },
            { t = 0.42, w = 1, pos = Vector(9, -5, -15), axeZ = Vector(0, 0.2, -1), axeX = Vector(1, 0.3, 0.1), pole = Vector(-0.2, -0.6, -1), tete = 4, doigts = { { 0, 10, 10 }, { -5, -10, 0 }, { -5, -10, 0 }, { 40, 50, 30 }, { 45, 50, 30 } }, cig = 1 },
            { t = 0.52, w = 1, pos = Vector(9, -5, -16.3), axeZ = Vector(0, 0.2, -1), axeX = Vector(1, 0.3, -0.2), pole = Vector(-0.2, -0.6, -1), tete = 4, doigts = { { 0, 10, 10 }, { -5, -10, 0 }, { -5, -10, 0 }, { 40, 50, 30 }, { 45, 50, 30 } }, cig = 1 },
            { t = 0.64, w = 1, pos = Vector(9, -5, -15), axeZ = Vector(0, 0.2, -1), axeX = Vector(1, 0.3, 0.1), pole = Vector(-0.2, -0.6, -1), tete = 2, doigts = { { 0, 10, 10 }, { -5, -10, 0 }, { -5, -10, 0 }, { 40, 50, 30 }, { 45, 50, 30 } }, cig = 1 },
            { t = 1, w = 0, cig = 1 },
        },
    },
    offrir = {
        duree = 1.4,
        prise = Vector(5.3, -0.8, -0.6),
        cles = {
            { t = 0, w = 0, cig = 1 },
            { t = 0.35, w = 1, pos = Vector(17, -4, -9), axeZ = Vector(0, 0.3, -1), axeX = Vector(1, 0.2, 0.1), pole = Vector(0, -0.7, -1), tete = 0, doigts = { { 0, 10, 10 }, { -5, -10, 0 }, { -5, -10, 0 }, { 40, 50, 30 }, { 45, 50, 30 } }, cig = 1 },
            { t = 0.62, w = 1, pos = Vector(17, -4, -9), axeZ = Vector(0, 0.3, -1), axeX = Vector(1, 0.2, 0.1), pole = Vector(0, -0.7, -1), tete = 0, doigts = { { 0, 10, 10 }, { -5, -10, 0 }, { -5, -10, 0 }, { 40, 50, 30 }, { 45, 50, 30 } }, cig = 1 },
            { t = 1, w = 0, cig = 1 },
        },
    },
}

-- Poses de repos (tenue de l'objet bras le long du corps), posées en continu.
BC.Repos = {
    biere = { prise = Vector(4.7, -2.2, -8.2), pos = Vector(0, -10, -19), axeZ = Vector(0, 0, -1), axeX = Vector(1, 0.15, 0), pole = Vector(-0.5, -0.3, -1), tete = 0, doigts = { { 0, 0, 0 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 } }, allonge = 0.9 },
    paquet = { prise = Vector(3.6, -1.25, -0.4), pos = Vector(3, -9, -28), axeZ = Vector(-0.7, 0.7, -0.07), axeX = Vector(0.1, 0, -1), pole = Vector(-0.3, -0.4, -1), tete = 0, doigts = { { 30, 30, 20 }, { 65, 75, 45 }, { 68, 75, 45 }, { 70, 75, 45 }, { 72, 75, 45 } }, allonge = 0.97 },
}

BC.DoigtsPresets = {
    serre = { { 0, 0, 0 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 }, { 15, 20, 10 } },
    v = { { 0, 10, 10 }, { -20, -25, -10 }, { -15, -25, -10 }, { 40, 50, 30 }, { 45, 50, 30 } },
    coupe = { { 10, 20, 15 }, { 25, 30, 20 }, { 30, 35, 20 }, { 35, 40, 25 }, { 40, 40, 25 } },
    tenue = { { 0, 10, 10 }, { -5, -10, 0 }, { -5, -10, 0 }, { 40, 50, 30 }, { 45, 50, 30 } },
    paquet = { { 30, 30, 20 }, { 65, 75, 45 }, { 68, 75, 45 }, { 70, 75, 45 }, { 72, 75, 45 } },
    repos = { { 0, 10, 10 }, { 0, 0, 0 }, { 5, 0, 0 }, { 40, 50, 30 }, { 45, 50, 30 } },
}

