-- oink.industries
-- lua source: addons/ark_craft/lua/ark_craft/ui/atelier/ark_atelier_layout.lua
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

-- ───────────────────────────────────────────────────────────────
-- Arkaïa — Atelier (UI native) — table GÉNÉRÉE, ne pas éditer à la main.
-- Table GÉNÉRÉE : coordonnées de la mise en page, en fractions du cadre.
-- ───────────────────────────────────────────────────────────────
ArkAtelier = ArkAtelier or {}
ArkAtelier.Layout = {
  stage = {
    wpx = 1751,
    hpx = 985,
    aspect = 1.77779
  },
  els = {
    {
      rect = {
        x = 0,
        y = 0,
        w = 1,
        h = 1
      },
      img = "ark_atelier/ark_tab_Background.png",
      cls = "view",
      id = "viewMain",
      tag = "div"
    },
    {
      rect = {
        x = 0.32,
        y = 0.4,
        w = 0.35999,
        h = 0.4
      },
      z = 1,
      bgSize = "auto",
      bgPos = "0% 0%",
      opacity = 0.692724,
      cls = "atelier-forgeGlow",
      tag = "div"
    },
    {
      rect = {
        x = 0.32,
        y = 0.3,
        w = 0.35999,
        h = 0.5
      },
      z = 1,
      cls = "atelier-embers",
      id = "atelierEmbers",
      tag = "div"
    },
    {
      rect = {
        x = 0,
        y = 0,
        w = 1,
        h = 1
      },
      z = 2,
      img = "ark_atelier/ark_atelier_Atelier.png",
      cls = "zone zone-left",
      tag = "div"
    },
    {
      rect = {
        x = 0.90546,
        y = 0.15879,
        w = 0.01667,
        h = 0.02962
      },
      bgSize = "auto",
      bgPos = "0% 0%",
      img = "ark_atelier/ark_atelier_fermer.png",
      radius = 0.02855,
      cls = "atelier-close",
      id = "atelierClose",
      tag = "button"
    },
    {
      rect = {
        x = 0.08958,
        y = 0.30098,
        w = 0.02396,
        h = 0.04074
      },
      bg = "ark_atelier/ark_slot_filtre.png",
      bgSize = "100% 100%",
      bgPos = "50% 50%",
      img = "ark_atelier/icons/ui/ark_atelier_f_ressources.png",
      cls = "atelier-filter atelier-filter--1 active",
      tag = "button"
    },
    {
      rect = {
        x = 0.11667,
        y = 0.30098,
        w = 0.02396,
        h = 0.04074
      },
      bg = "ark_atelier/ark_slot_filtre.png",
      bgSize = "100% 100%",
      bgPos = "50% 50%",
      img = "ark_atelier/icons/ui/ark_atelier_f_crafts.png",
      cls = "atelier-filter atelier-filter--2",
      tag = "button"
    },
    {
      rect = {
        x = 0.14376,
        y = 0.30098,
        w = 0.02396,
        h = 0.04074
      },
      bg = "ark_atelier/ark_slot_filtre.png",
      bgSize = "100% 100%",
      bgPos = "50% 50%",
      img = "ark_atelier/icons/ui/ark_atelier_f_materiaux.png",
      cls = "atelier-filter atelier-filter--3",
      tag = "button"
    },
    {
      rect = {
        x = 0.17085,
        y = 0.30098,
        w = 0.02396,
        h = 0.04074
      },
      bg = "ark_atelier/ark_slot_filtre.png",
      bgSize = "100% 100%",
      bgPos = "50% 50%",
      img = "ark_atelier/icons/ui/ark_atelier_f_hauts.png",
      cls = "atelier-filter atelier-filter--4",
      tag = "button"
    },
    {
      rect = {
        x = 0.19794,
        y = 0.30098,
        w = 0.02396,
        h = 0.04074
      },
      bg = "ark_atelier/ark_slot_filtre.png",
      bgSize = "100% 100%",
      bgPos = "50% 50%",
      img = "ark_atelier/icons/ui/ark_atelier_f_bas.png",
      cls = "atelier-filter atelier-filter--5",
      tag = "button"
    },
    {
      rect = {
        x = 0.22502,
        y = 0.30098,
        w = 0.02396,
        h = 0.04074
      },
      bg = "ark_atelier/ark_slot_filtre.png",
      bgSize = "100% 100%",
      bgPos = "50% 50%",
      img = "ark_atelier/icons/ui/ark_atelier_f_bottesgants.png",
      cls = "atelier-filter atelier-filter--6",
      tag = "button"
    },
    {
      rect = {
        x = 0.25211,
        y = 0.30098,
        w = 0.02396,
        h = 0.04074
      },
      bg = "ark_atelier/ark_slot_filtre.png",
      bgSize = "100% 100%",
      bgPos = "50% 50%",
      img = "ark_atelier/icons/ui/ark_atelier_f_bagues.png",
      cls = "atelier-filter atelier-filter--7",
      tag = "button"
    },
    {
      rect = {
        x = 0.2792,
        y = 0.30098,
        w = 0.02396,
        h = 0.04074
      },
      bg = "ark_atelier/ark_slot_filtre.png",
      bgSize = "100% 100%",
      bgPos = "50% 50%",
      img = "ark_atelier/icons/ui/ark_atelier_f_colliers.png",
      cls = "atelier-filter atelier-filter--8",
      tag = "button"
    },
    {
      rect = {
        x = 0.0897,
        y = 0.34729,
        w = 0.0474,
        h = 0.08704
      },
      cls = "atelier-invSlot atelier-invSlot--1 grabbable",
      tag = "button"
    },
    {
      rect = {
        x = 0.0897,
        y = 0.34729,
        w = 0.0474,
        h = 0.08704
      },
      img = "ark_atelier/ark_atelier_slot_inventaire_craft.png",
      cls = "slot-wrap",
      tag = "div"
    },
    {
      rect = {
        x = 0.09633,
        y = 0.35947,
        w = 0.03414,
        h = 0.06267
      },
      img = "ark_atelier/icons/res/ark_atelier_branche.png",
      cls = "icon",
      tag = "div"
    },
    {
      rect = {
        x = 0.12147,
        y = 0.41429,
        w = 0.01232,
        h = 0.01482
      },
      text = "40",
      font = "JANSINA",
      fsize = 0.00833,
      weight = "400",
      color = "rgb(255, 255, 255)",
      align = "right",
      ls = "normal",
      cls = "qty",
      tag = "div"
    },
    {
      rect = {
        x = 0.14567,
        y = 0.34729,
        w = 0.0474,
        h = 0.08704
      },
      cls = "atelier-invSlot atelier-invSlot--2 grabbable",
      tag = "button"
    },
    {
      rect = {
        x = 0.14567,
        y = 0.34729,
        w = 0.0474,
        h = 0.08704
      },
      img = "ark_atelier/ark_atelier_slot_inventaire_craft.png",
      cls = "slot-wrap",
      tag = "div"
    },
    {
      rect = {
        x = 0.1523,
        y = 0.35947,
        w = 0.03414,
        h = 0.06267
      },
      img = "ark_atelier/icons/res/ark_atelier_seve_brute.png",
      cls = "icon",
      tag = "div"
    },
    {
      rect = {
        x = 0.17744,
        y = 0.41429,
        w = 0.01232,
        h = 0.01482
      },
      text = "40",
      font = "JANSINA",
      fsize = 0.00833,
      weight = "400",
      color = "rgb(255, 255, 255)",
      align = "right",
      ls = "normal",
      cls = "qty",
      tag = "div"
    },
    {
      rect = {
        x = 0.20166,
        y = 0.34729,
        w = 0.0474,
        h = 0.08704
      },
      cls = "atelier-invSlot atelier-invSlot--3 grabbable",
      tag = "button"
    },
    {
      rect = {
        x = 0.20166,
        y = 0.34729,
        w = 0.0474,
        h = 0.08704
      },
      img = "ark_atelier/ark_atelier_slot_inventaire_craft.png",
      cls = "slot-wrap",
      tag = "div"
    },
    {
      rect = {
        x = 0.20829,
        y = 0.35947,
        w = 0.03414,
        h = 0.06267
      },
      img = "ark_atelier/icons/res/ark_atelier_fibre_vegetale.png",
      cls = "icon",
      tag = "div"
    },
    {
      rect = {
        x = 0.23342,
        y = 0.41429,
        w = 0.01232,
        h = 0.01482
      },
      text = "60",
      font = "JANSINA",
      fsize = 0.00833,
      weight = "400",
      color = "rgb(255, 255, 255)",
      align = "right",
      ls = "normal",
      cls = "qty",
      tag = "div"
    },
    {
      rect = {
        x = 0.25763,
        y = 0.34729,
        w = 0.0474,
        h = 0.08704
      },
      cls = "atelier-invSlot atelier-invSlot--4 grabbable",
      tag = "button"
    },
    {
      rect = {
        x = 0.25763,
        y = 0.34729,
        w = 0.0474,
        h = 0.08704
      },
      img = "ark_atelier/ark_atelier_slot_inventaire_craft.png",
      cls = "slot-wrap",
      tag = "div"
    },
    {
      rect = {
        x = 0.26426,
        y = 0.35947,
        w = 0.03414,
        h = 0.06267
      },
      img = "ark_atelier/icons/res/ark_atelier_os.png",
      cls = "icon",
      tag = "div"
    },
    {
      rect = {
        x = 0.28939,
        y = 0.41429,
        w = 0.01232,
        h = 0.01482
      },
      text = "30",
      font = "JANSINA",
      fsize = 0.00833,
      weight = "400",
      color = "rgb(255, 255, 255)",
      align = "right",
      ls = "normal",
      cls = "qty",
      tag = "div"
    },
    {
      rect = {
        x = 0.0897,
        y = 0.44927,
        w = 0.0474,
        h = 0.08704
      },
      cls = "atelier-invSlot atelier-invSlot--5 grabbable",
      tag = "button"
    },
    {
      rect = {
        x = 0.0897,
        y = 0.44927,
        w = 0.0474,
        h = 0.08704
      },
      img = "ark_atelier/ark_atelier_slot_inventaire_craft.png",
      cls = "slot-wrap",
      tag = "div"
    },
    {
      rect = {
        x = 0.09633,
        y = 0.46145,
        w = 0.03414,
        h = 0.06267
      },
      img = "ark_atelier/icons/res/ark_atelier_pierre.png",
      cls = "icon",
      tag = "div"
    },
    {
      rect = {
        x = 0.12147,
        y = 0.51628,
        w = 0.01232,
        h = 0.01482
      },
      text = "30",
      font = "JANSINA",
      fsize = 0.00833,
      weight = "400",
      color = "rgb(255, 255, 255)",
      align = "right",
      ls = "normal",
      cls = "qty",
      tag = "div"
    },
    {
      rect = {
        x = 0.14567,
        y = 0.44927,
        w = 0.0474,
        h = 0.08704
      },
      cls = "atelier-invSlot atelier-invSlot--6 grabbable",
      tag = "button"
    },
    {
      rect = {
        x = 0.14567,
        y = 0.44927,
        w = 0.0474,
        h = 0.08704
      },
      img = "ark_atelier/ark_atelier_slot_inventaire_craft.png",
      cls = "slot-wrap",
      tag = "div"
    },
    {
      rect = {
        x = 0.1523,
        y = 0.46145,
        w = 0.03414,
        h = 0.06267
      },
      img = "ark_atelier/icons/res/ark_atelier_cristal.png",
      cls = "icon",
      tag = "div"
    },
    {
      rect = {
        x = 0.17744,
        y = 0.51628,
        w = 0.01232,
        h = 0.01482
      },
      text = "12",
      font = "JANSINA",
      fsize = 0.00833,
      weight = "400",
      color = "rgb(255, 255, 255)",
      align = "right",
      ls = "normal",
      cls = "qty",
      tag = "div"
    },
    {
      rect = {
        x = 0.20166,
        y = 0.44927,
        w = 0.0474,
        h = 0.08704
      },
      cls = "atelier-invSlot atelier-invSlot--7 grabbable",
      tag = "button"
    },
    {
      rect = {
        x = 0.20166,
        y = 0.44927,
        w = 0.0474,
        h = 0.08704
      },
      img = "ark_atelier/ark_atelier_slot_inventaire_craft.png",
      cls = "slot-wrap",
      tag = "div"
    },
    {
      rect = {
        x = 0.20829,
        y = 0.46145,
        w = 0.03414,
        h = 0.06267
      },
      img = "ark_atelier/icons/res/ark_atelier_herbe_medicinale.png",
      cls = "icon",
      tag = "div"
    },
    {
      rect = {
        x = 0.23342,
        y = 0.51628,
        w = 0.01232,
        h = 0.01482
      },
      text = "20",
      font = "JANSINA",
      fsize = 0.00833,
      weight = "400",
      color = "rgb(255, 255, 255)",
      align = "right",
      ls = "normal",
      cls = "qty",
      tag = "div"
    },
    {
      rect = {
        x = 0.25763,
        y = 0.44927,
        w = 0.0474,
        h = 0.08704
      },
      cls = "atelier-invSlot atelier-invSlot--8 grabbable",
      tag = "button"
    },
    {
      rect = {
        x = 0.25763,
        y = 0.44927,
        w = 0.0474,
        h = 0.08704
      },
      img = "ark_atelier/ark_atelier_slot_inventaire_craft.png",
      cls = "slot-wrap",
      tag = "div"
    },
    {
      rect = {
        x = 0.26426,
        y = 0.46145,
        w = 0.03414,
        h = 0.06267
      },
      img = "ark_atelier/icons/res/ark_atelier_ambre.png",
      cls = "icon",
      tag = "div"
    },
    {
      rect = {
        x = 0.28939,
        y = 0.51628,
        w = 0.01232,
        h = 0.01482
      },
      text = "12",
      font = "JANSINA",
      fsize = 0.00833,
      weight = "400",
      color = "rgb(255, 255, 255)",
      align = "right",
      ls = "normal",
      cls = "qty",
      tag = "div"
    },
    {
      rect = {
        x = 0.0897,
        y = 0.55127,
        w = 0.0474,
        h = 0.08704
      },
      cls = "atelier-invSlot atelier-invSlot--9 grabbable",
      tag = "button"
    },
    {
      rect = {
        x = 0.0897,
        y = 0.55127,
        w = 0.0474,
        h = 0.08704
      },
      img = "ark_atelier/ark_atelier_slot_inventaire_craft.png",
      cls = "slot-wrap",
      tag = "div"
    },
    {
      rect = {
        x = 0.09633,
        y = 0.56345,
        w = 0.03414,
        h = 0.06267
      },
      img = "ark_atelier/icons/res/ark_atelier_fleur_de_celerite.png",
      cls = "icon",
      tag = "div"
    },
    {
      rect = {
        x = 0.12147,
        y = 0.61827,
        w = 0.01232,
        h = 0.01482
      },
      text = "20",
      font = "JANSINA",
      fsize = 0.00833,
      weight = "400",
      color = "rgb(255, 255, 255)",
      align = "right",
      ls = "normal",
      cls = "qty",
      tag = "div"
    },
    {
      rect = {
        x = 0.14567,
        y = 0.55127,
        w = 0.0474,
        h = 0.08704
      },
      cls = "atelier-invSlot atelier-invSlot--10 grabbable",
      tag = "button"
    },
    {
      rect = {
        x = 0.14567,
        y = 0.55127,
        w = 0.0474,
        h = 0.08704
      },
      img = "ark_atelier/ark_atelier_slot_inventaire_craft.png",
      cls = "slot-wrap",
      tag = "div"
    },
    {
      rect = {
        x = 0.1523,
        y = 0.56345,
        w = 0.03414,
        h = 0.06267
      },
      img = "ark_atelier/icons/res/ark_atelier_corne.png",
      cls = "icon",
      tag = "div"
    },
    {
      rect = {
        x = 0.17744,
        y = 0.61827,
        w = 0.01232,
        h = 0.01482
      },
      text = "15",
      font = "JANSINA",
      fsize = 0.00833,
      weight = "400",
      color = "rgb(255, 255, 255)",
      align = "right",
      ls = "normal",
      cls = "qty",
      tag = "div"
    },
    {
      rect = {
        x = 0.20166,
        y = 0.55127,
        w = 0.0474,
        h = 0.08704
      },
      cls = "atelier-invSlot atelier-invSlot--11 grabbable",
      tag = "button"
    },
    {
      rect = {
        x = 0.20166,
        y = 0.55127,
        w = 0.0474,
        h = 0.08704
      },
      img = "ark_atelier/ark_atelier_slot_inventaire_craft.png",
      cls = "slot-wrap",
      tag = "div"
    },
    {
      rect = {
        x = 0.20829,
        y = 0.56345,
        w = 0.03414,
        h = 0.06267
      },
      img = "ark_atelier/icons/res/ark_atelier_obsidienne.png",
      cls = "icon",
      tag = "div"
    },
    {
      rect = {
        x = 0.23342,
        y = 0.61827,
        w = 0.01232,
        h = 0.01482
      },
      text = "15",
      font = "JANSINA",
      fsize = 0.00833,
      weight = "400",
      color = "rgb(255, 255, 255)",
      align = "right",
      ls = "normal",
      cls = "qty",
      tag = "div"
    },
    {
      rect = {
        x = 0.25763,
        y = 0.55127,
        w = 0.0474,
        h = 0.08704
      },
      cls = "atelier-invSlot atelier-invSlot--12 grabbable",
      tag = "button"
    },
    {
      rect = {
        x = 0.25763,
        y = 0.55127,
        w = 0.0474,
        h = 0.08704
      },
      img = "ark_atelier/ark_atelier_slot_inventaire_craft.png",
      cls = "slot-wrap",
      tag = "div"
    },
    {
      rect = {
        x = 0.26426,
        y = 0.56345,
        w = 0.03414,
        h = 0.06267
      },
      img = "ark_atelier/icons/res/ark_atelier_eclat_nocturne.png",
      cls = "icon",
      tag = "div"
    },
    {
      rect = {
        x = 0.28939,
        y = 0.61827,
        w = 0.01232,
        h = 0.01482
      },
      text = "8",
      font = "JANSINA",
      fsize = 0.00833,
      weight = "400",
      color = "rgb(255, 255, 255)",
      align = "right",
      ls = "normal",
      cls = "qty",
      tag = "div"
    },
    {
      rect = {
        x = 0.0897,
        y = 0.65327,
        w = 0.0474,
        h = 0.08704
      },
      cls = "atelier-invSlot atelier-invSlot--13 grabbable",
      tag = "button"
    },
    {
      rect = {
        x = 0.0897,
        y = 0.65327,
        w = 0.0474,
        h = 0.08704
      },
      img = "ark_atelier/ark_atelier_slot_inventaire_craft.png",
      cls = "slot-wrap",
      tag = "div"
    },
    {
      rect = {
        x = 0.09633,
        y = 0.66545,
        w = 0.03414,
        h = 0.06267
      },
      img = "ark_atelier/icons/res/ark_atelier_fleur_nocturne.png",
      cls = "icon",
      tag = "div"
    },
    {
      rect = {
        x = 0.12147,
        y = 0.72027,
        w = 0.01232,
        h = 0.01482
      },
      text = "12",
      font = "JANSINA",
      fsize = 0.00833,
      weight = "400",
      color = "rgb(255, 255, 255)",
      align = "right",
      ls = "normal",
      cls = "qty",
      tag = "div"
    },
    {
      rect = {
        x = 0.14567,
        y = 0.65327,
        w = 0.0474,
        h = 0.08704
      },
      cls = "atelier-invSlot atelier-invSlot--14 grabbable",
      tag = "button"
    },
    {
      rect = {
        x = 0.14567,
        y = 0.65327,
        w = 0.0474,
        h = 0.08704
      },
      img = "ark_atelier/ark_atelier_slot_inventaire_craft.png",
      cls = "slot-wrap",
      tag = "div"
    },
    {
      rect = {
        x = 0.1523,
        y = 0.66545,
        w = 0.03414,
        h = 0.06267
      },
      img = "ark_atelier/icons/res/ark_atelier_venin.png",
      cls = "icon",
      tag = "div"
    },
    {
      rect = {
        x = 0.17744,
        y = 0.72027,
        w = 0.01232,
        h = 0.01482
      },
      text = "15",
      font = "JANSINA",
      fsize = 0.00833,
      weight = "400",
      color = "rgb(255, 255, 255)",
      align = "right",
      ls = "normal",
      cls = "qty",
      tag = "div"
    },
    {
      rect = {
        x = 0.20166,
        y = 0.65327,
        w = 0.0474,
        h = 0.08704
      },
      cls = "atelier-invSlot atelier-invSlot--15 grabbable",
      tag = "button"
    },
    {
      rect = {
        x = 0.20166,
        y = 0.65327,
        w = 0.0474,
        h = 0.08704
      },
      img = "ark_atelier/ark_atelier_slot_inventaire_craft.png",
      cls = "slot-wrap",
      tag = "div"
    },
    {
      rect = {
        x = 0.20829,
        y = 0.66545,
        w = 0.03414,
        h = 0.06267
      },
      img = "ark_atelier/icons/res/ark_atelier_spores_brutes.png",
      cls = "icon",
      tag = "div"
    },
    {
      rect = {
        x = 0.23342,
        y = 0.72027,
        w = 0.01232,
        h = 0.01482
      },
      text = "15",
      font = "JANSINA",
      fsize = 0.00833,
      weight = "400",
      color = "rgb(255, 255, 255)",
      align = "right",
      ls = "normal",
      cls = "qty",
      tag = "div"
    },
    {
      rect = {
        x = 0.25763,
        y = 0.65327,
        w = 0.0474,
        h = 0.08704
      },
      cls = "atelier-invSlot atelier-invSlot--16 grabbable",
      tag = "button"
    },
    {
      rect = {
        x = 0.25763,
        y = 0.65327,
        w = 0.0474,
        h = 0.08704
      },
      img = "ark_atelier/ark_atelier_slot_inventaire_craft.png",
      cls = "slot-wrap",
      tag = "div"
    },
    {
      rect = {
        x = 0.26426,
        y = 0.66545,
        w = 0.03414,
        h = 0.06267
      },
      img = "ark_atelier/icons/res/ark_atelier_bois_traite.png",
      cls = "icon",
      tag = "div"
    },
    {
      rect = {
        x = 0.28939,
        y = 0.72027,
        w = 0.01232,
        h = 0.01482
      },
      text = "20",
      font = "JANSINA",
      fsize = 0.00833,
      weight = "400",
      color = "rgb(255, 255, 255)",
      align = "right",
      ls = "normal",
      cls = "qty",
      tag = "div"
    },
    {
      rect = {
        x = 0,
        y = 0,
        w = 1,
        h = 1
      },
      z = 2,
      cls = "zone zone-center",
      tag = "div"
    },
    {
      rect = {
        x = 0.42187,
        y = 0.36296,
        w = 0.15625,
        h = 0.27778
      },
      cls = "atelier-preview",
      id = "atelierPreview",
      tag = "div"
    },
    {
      rect = {
        x = 0.44264,
        y = 0.44859,
        w = 0.02556,
        h = 0.10186
      },
      text = "?",
      font = "JANSINA",
      fsize = 0.05729,
      weight = "400",
      color = "rgba(255, 255, 255, 0.42)",
      align = "start",
      ls = "normal",
      cls = "",
      tag = "span"
    },
    {
      rect = {
        x = 0.47236,
        y = 0.45667,
        w = 0.02556,
        h = 0.10186
      },
      text = "?",
      font = "JANSINA",
      fsize = 0.05729,
      weight = "400",
      color = "rgba(255, 255, 255, 0.42)",
      align = "start",
      ls = "normal",
      cls = "",
      tag = "span"
    },
    {
      rect = {
        x = 0.50207,
        y = 0.46213,
        w = 0.02556,
        h = 0.10186
      },
      text = "?",
      font = "JANSINA",
      fsize = 0.05729,
      weight = "400",
      color = "rgba(255, 255, 255, 0.42)",
      align = "start",
      ls = "normal",
      cls = "",
      tag = "span"
    },
    {
      rect = {
        x = 0.53178,
        y = 0.46388,
        w = 0.02556,
        h = 0.10186
      },
      text = "?",
      font = "JANSINA",
      fsize = 0.05729,
      weight = "400",
      color = "rgba(255, 255, 255, 0.42)",
      align = "start",
      ls = "normal",
      cls = "",
      tag = "span"
    },
    {
      rect = {
        x = 0,
        y = 0,
        w = 1,
        h = 1
      },
      z = 2,
      img = "ark_atelier/ark_atelier_panneau_fond_statique.png",
      cls = "zone zone-right",
      tag = "div"
    },
    {
      rect = {
        x = 0.68906,
        y = 0.24074,
        w = 0.03717,
        h = 0.03655
      },
      text = "????",
      font = "JANSINA",
      fsize = 0.02083,
      weight = "400",
      color = "rgb(255, 255, 255)",
      align = "left",
      ls = "normal",
      cls = "atelier-recipeName",
      id = "atelierRecipeName",
      tag = "div"
    },
    {
      rect = {
        x = 0.68906,
        y = 0.27962,
        w = 0.01454,
        h = 0.01421
      },
      text = "????",
      font = "JANSINA",
      fsize = 0.00833,
      weight = "400",
      color = "rgb(160, 160, 160)",
      align = "left",
      ls = "-0.145927px",
      cls = "atelier-recipeRarity",
      id = "atelierRecipeRarity",
      tag = "div"
    },
    {
      rect = {
        x = 0.68957,
        y = 0.30925,
        w = 0.03301,
        h = 0.01421
      },
      text = "Statistique",
      font = "JANSINA",
      fsize = 0.00833,
      weight = "400",
      color = "rgb(255, 255, 255)",
      align = "start",
      ls = "-0.145927px",
      cls = "atelier-recipeStatLabel",
      tag = "div"
    },
    {
      rect = {
        x = 0.68957,
        y = 0.3361,
        w = 0.0109,
        h = 0.01421
      },
      text = "???",
      font = "JANSINA",
      fsize = 0.00833,
      weight = "400",
      color = "rgb(255, 255, 255)",
      align = "left",
      ls = "-0.145927px",
      cls = "atelier-recipeStatLeft",
      id = "atelierStatLeft",
      tag = "div"
    },
    {
      rect = {
        x = 0.82395,
        y = 0.3361,
        w = 0.0109,
        h = 0.01421
      },
      text = "???",
      font = "JANSINA",
      fsize = 0.00833,
      weight = "400",
      color = "rgb(255, 255, 255)",
      align = "left",
      ls = "-0.145927px",
      cls = "atelier-recipeStatRight",
      id = "atelierStatRight",
      tag = "div"
    },
    {
      rect = {
        x = 0.7179,
        y = 0.38544,
        w = 0.04335,
        h = 0.07724
      },
      cls = "atelier-recipeSlot atelier-recipeSlot--1 empty",
      tag = "button"
    },
    {
      rect = {
        x = 0.7179,
        y = 0.38544,
        w = 0.04335,
        h = 0.07724
      },
      img = "ark_atelier/ark_atelier_slot_inventaire_craft.png",
      cls = "slot-wrap",
      tag = "div"
    },
    {
      rect = {
        x = 0.76738,
        y = 0.38544,
        w = 0.04335,
        h = 0.07724
      },
      cls = "atelier-recipeSlot atelier-recipeSlot--2 empty",
      tag = "button"
    },
    {
      rect = {
        x = 0.76738,
        y = 0.38544,
        w = 0.04335,
        h = 0.07724
      },
      img = "ark_atelier/ark_atelier_slot_inventaire_craft.png",
      cls = "slot-wrap",
      tag = "div"
    },
    {
      rect = {
        x = 0.81687,
        y = 0.38544,
        w = 0.04335,
        h = 0.07724
      },
      cls = "atelier-recipeSlot atelier-recipeSlot--3 empty",
      tag = "button"
    },
    {
      rect = {
        x = 0.81687,
        y = 0.38544,
        w = 0.04335,
        h = 0.07724
      },
      img = "ark_atelier/ark_atelier_slot_inventaire_craft.png",
      cls = "slot-wrap",
      tag = "div"
    },
    {
      rect = {
        x = 0.7179,
        y = 0.46878,
        w = 0.04335,
        h = 0.07724
      },
      cls = "atelier-recipeSlot atelier-recipeSlot--4 empty",
      tag = "button"
    },
    {
      rect = {
        x = 0.7179,
        y = 0.46878,
        w = 0.04335,
        h = 0.07724
      },
      img = "ark_atelier/ark_atelier_slot_inventaire_craft.png",
      cls = "slot-wrap",
      tag = "div"
    },
    {
      rect = {
        x = 0.76738,
        y = 0.46878,
        w = 0.04335,
        h = 0.07724
      },
      cls = "atelier-recipeSlot atelier-recipeSlot--5 empty",
      tag = "button"
    },
    {
      rect = {
        x = 0.76738,
        y = 0.46878,
        w = 0.04335,
        h = 0.07724
      },
      img = "ark_atelier/ark_atelier_slot_inventaire_craft.png",
      cls = "slot-wrap",
      tag = "div"
    },
    {
      rect = {
        x = 0.81687,
        y = 0.46878,
        w = 0.04335,
        h = 0.07724
      },
      cls = "atelier-recipeSlot atelier-recipeSlot--6 empty",
      tag = "button"
    },
    {
      rect = {
        x = 0.81687,
        y = 0.46878,
        w = 0.04335,
        h = 0.07724
      },
      img = "ark_atelier/ark_atelier_slot_inventaire_craft.png",
      cls = "slot-wrap",
      tag = "div"
    },
    {
      rect = {
        x = 0.7179,
        y = 0.55211,
        w = 0.04335,
        h = 0.07724
      },
      cls = "atelier-recipeSlot atelier-recipeSlot--7 empty",
      tag = "button"
    },
    {
      rect = {
        x = 0.7179,
        y = 0.55211,
        w = 0.04335,
        h = 0.07724
      },
      img = "ark_atelier/ark_atelier_slot_inventaire_craft.png",
      cls = "slot-wrap",
      tag = "div"
    },
    {
      rect = {
        x = 0.76738,
        y = 0.55211,
        w = 0.04335,
        h = 0.07724
      },
      cls = "atelier-recipeSlot atelier-recipeSlot--8 empty",
      tag = "button"
    },
    {
      rect = {
        x = 0.76738,
        y = 0.55211,
        w = 0.04335,
        h = 0.07724
      },
      img = "ark_atelier/ark_atelier_slot_inventaire_craft.png",
      cls = "slot-wrap",
      tag = "div"
    },
    {
      rect = {
        x = 0.81687,
        y = 0.55211,
        w = 0.04335,
        h = 0.07724
      },
      cls = "atelier-recipeSlot atelier-recipeSlot--9 empty",
      tag = "button"
    },
    {
      rect = {
        x = 0.81687,
        y = 0.55211,
        w = 0.04335,
        h = 0.07724
      },
      img = "ark_atelier/ark_atelier_slot_inventaire_craft.png",
      cls = "slot-wrap",
      tag = "div"
    },
    {
      rect = {
        x = 0.73932,
        y = 0.68193,
        w = 0.09895,
        h = 0.0398
      },
      img = "ark_atelier/ark_atelier_bouton_fabriquer_fond_normal.png",
      cls = "atelier-craftBtn",
      id = "atelierCraftBtn",
      tag = "button"
    },
    {
      rect = {
        x = 0.75358,
        y = 0.68331,
        w = 0.07044,
        h = 0.03704
      },
      text = "Fabriquer",
      font = "JANSINA",
      fsize = 0.02083,
      weight = "400",
      color = "rgb(255, 255, 255)",
      align = "center",
      ls = "normal",
      opacity = 0.6,
      cls = "label",
      tag = "span"
    },
    {
      rect = {
        x = 0.875,
        y = 0.23,
        w = 0.02,
        h = 0.03499
      },
      z = 4,
      bgColor = "rgba(0, 0, 0, 0.4)",
      text = "?",
      font = "JANSINA",
      fsize = 0.00938,
      weight = "400",
      color = "rgb(214, 210, 198)",
      align = "center",
      ls = "normal",
      border = 0.00057,
      borderColor = "rgba(255, 255, 255, 0.35)",
      radius = 0.02855,
      cls = "atelier-help",
      id = "atelierHelp",
      tag = "button"
    },
    {
      rect = {
        x = 0,
        y = 0,
        w = 1,
        h = 1
      },
      z = 2,
      img = "ark_atelier/ark_atelier_progression_statique.png",
      cls = "zone zone-bottom",
      tag = "div"
    },
    {
      rect = {
        x = 0.42187,
        y = 0.78518,
        w = 0,
        h = 0.01851
      },
      bgColor = "rgb(203, 144, 63)",
      cls = "atelier-xpFill",
      id = "atelierXpFill",
      tag = "div"
    },
    {
      rect = {
        x = 0.42187,
        y = 0.76943,
        w = 0.02377,
        h = 0.01421
      },
      text = "Niveaux",
      font = "JANSINA",
      fsize = 0.00833,
      weight = "400",
      color = "rgb(255, 255, 255)",
      align = "start",
      ls = "-0.145927px",
      cls = "atelier-levelLabel",
      tag = "div"
    },
    {
      rect = {
        x = 0.59323,
        y = 0.77037,
        w = 0.02096,
        h = 0.01421
      },
      text = "0/500",
      font = "JANSINA",
      fsize = 0.00833,
      weight = "400",
      color = "rgb(255, 255, 255)",
      align = "start",
      ls = "-0.145927px",
      cls = "atelier-xpText",
      id = "atelierXpText",
      tag = "div"
    },
    {
      rect = {
        x = 0.36979,
        y = 0.74814,
        w = 0.03646,
        h = 0.06204
      },
      text = "0",
      font = "JANSINA",
      fsize = 0.025,
      weight = "400",
      color = "rgb(255, 255, 255)",
      align = "start",
      ls = "normal",
      cls = "atelier-levelNumber",
      id = "atelierLevelNumber",
      tag = "div"
    },
    {
      rect = {
        x = 0.34714,
        y = 0.18499,
        w = 0.30572,
        h = 0.04721
      },
      z = 30,
      bg = "ark_atelier/ark_atelier_pop_up_craft.png",
      bgSize = "100% 100%",
      bgPos = "50% 50%",
      opacity = 0,
      cls = "atelier-toast",
      id = "atelierToast",
      tag = "div"
    },
    {
      rect = {
        x = 0.5,
        y = 0.2086,
        w = 0,
        h = 0
      },
      cls = "atelier-toast-inner",
      id = "atelierToastInner",
      tag = "div"
    },
    {
      rect = {
        x = 0,
        y = 0,
        w = 0.15052,
        h = 0.11666
      },
      z = 30,
      bg = "ark_atelier/ark_atelier_pop_up.png",
      bgSize = "100% 100%",
      bgPos = "50% 50%",
      opacity = 0,
      cls = "atelier-tooltip",
      id = "atelierTooltip",
      tag = "div"
    },
    {
      rect = {
        x = -0.04365,
        y = 0,
        w = 0,
        h = 0
      },
      z = 40,
      bgColor = "rgba(0, 0, 0, 0.72)",
      cls = "atelier-tuto",
      id = "atelierTuto",
      tag = "div"
    },
    {
      rect = {
        x = -0.04365,
        y = 0,
        w = 0,
        h = 0
      },
      bgColor = "rgb(26, 23, 18)",
      border = 0.00057,
      borderColor = "rgb(20, 20, 20)",
      cls = "atelier-tuto-card",
      tag = "div"
    },
    {
      rect = {
        x = -0.04365,
        y = 0,
        w = 0,
        h = 0
      },
      cls = "tuto-page",
      tag = "div"
    },
    {
      rect = {
        x = -0.04365,
        y = 0,
        w = 0,
        h = 0
      },
      text = "Placer les matériaux",
      font = "JANSINA",
      fsize = 0.01562,
      weight = "400",
      color = "rgb(240, 196, 106)",
      align = "start",
      ls = "normal",
      cls = "",
      tag = "h3"
    },
    {
      rect = {
        x = -0.04365,
        y = 0,
        w = 0,
        h = 0
      },
      text = "Chaque recette a une forme : placez les ",
      font = "JANSINA",
      fsize = 0.00938,
      weight = "400",
      color = "rgb(230, 225, 212)",
      align = "start",
      ls = "-0.164168px",
      cls = "",
      tag = "p"
    },
    {
      rect = {
        x = -0.04365,
        y = 0,
        w = 0,
        h = 0
      },
      cls = "tuto-grid",
      id = "tutoGrid",
      tag = "div"
    },
    {
      rect = {
        x = -0.04365,
        y = 0,
        w = 0,
        h = 0
      },
      bgColor = "rgba(255, 255, 255, 0.02)",
      border = 0.00057,
      borderColor = "rgba(255, 255, 255, 0.18)",
      radius = 0.00208,
      cls = "",
      tag = "div"
    },
    {
      rect = {
        x = -0.04365,
        y = 0,
        w = 0,
        h = 0
      },
      bgColor = "rgba(224, 138, 42, 0.28)",
      text = "Fi",
      font = "JANSINA",
      fsize = 0.00781,
      weight = "400",
      color = "rgb(240, 196, 106)",
      align = "start",
      ls = "normal",
      border = 0.00057,
      borderColor = "rgba(240, 196, 106, 0.6)",
      radius = 0.00208,
      cls = "tuto-fill",
      tag = "div"
    },
    {
      rect = {
        x = -0.04365,
        y = 0,
        w = 0,
        h = 0
      },
      bgColor = "rgba(255, 255, 255, 0.02)",
      border = 0.00057,
      borderColor = "rgba(255, 255, 255, 0.18)",
      radius = 0.00208,
      cls = "",
      tag = "div"
    },
    {
      rect = {
        x = -0.04365,
        y = 0,
        w = 0,
        h = 0
      },
      bgColor = "rgba(255, 255, 255, 0.02)",
      border = 0.00057,
      borderColor = "rgba(255, 255, 255, 0.18)",
      radius = 0.00208,
      cls = "",
      tag = "div"
    },
    {
      rect = {
        x = -0.04365,
        y = 0,
        w = 0,
        h = 0
      },
      bgColor = "rgba(224, 138, 42, 0.28)",
      text = "Fi",
      font = "JANSINA",
      fsize = 0.00781,
      weight = "400",
      color = "rgb(240, 196, 106)",
      align = "start",
      ls = "normal",
      border = 0.00057,
      borderColor = "rgba(240, 196, 106, 0.6)",
      radius = 0.00208,
      cls = "tuto-fill",
      tag = "div"
    },
    {
      rect = {
        x = -0.04365,
        y = 0,
        w = 0,
        h = 0
      },
      bgColor = "rgba(255, 255, 255, 0.02)",
      border = 0.00057,
      borderColor = "rgba(255, 255, 255, 0.18)",
      radius = 0.00208,
      cls = "",
      tag = "div"
    },
    {
      rect = {
        x = -0.04365,
        y = 0,
        w = 0,
        h = 0
      },
      bgColor = "rgba(255, 255, 255, 0.02)",
      border = 0.00057,
      borderColor = "rgba(255, 255, 255, 0.18)",
      radius = 0.00208,
      cls = "",
      tag = "div"
    },
    {
      rect = {
        x = -0.04365,
        y = 0,
        w = 0,
        h = 0
      },
      bgColor = "rgba(224, 138, 42, 0.28)",
      text = "Sè",
      font = "JANSINA",
      fsize = 0.00781,
      weight = "400",
      color = "rgb(240, 196, 106)",
      align = "start",
      ls = "normal",
      border = 0.00057,
      borderColor = "rgba(240, 196, 106, 0.6)",
      radius = 0.00208,
      cls = "tuto-fill",
      tag = "div"
    },
    {
      rect = {
        x = -0.04365,
        y = 0,
        w = 0,
        h = 0
      },
      bgColor = "rgba(255, 255, 255, 0.02)",
      border = 0.00057,
      borderColor = "rgba(255, 255, 255, 0.18)",
      radius = 0.00208,
      cls = "",
      tag = "div"
    },
    {
      rect = {
        x = -0.04365,
        y = 0,
        w = 0,
        h = 0
      },
      text = "Exemple : Corde végétale (verticale)",
      font = "JANSINA",
      fsize = 0.00833,
      weight = "400",
      color = "rgb(201, 194, 176)",
      align = "start",
      ls = "normal",
      cls = "tuto-ex",
      id = "tutoEx",
      tag = "div"
    },
    {
      rect = {
        x = -0.04365,
        y = 0,
        w = 0,
        h = 0
      },
      cls = "tuto-page",
      tag = "div"
    },
    {
      rect = {
        x = -0.04365,
        y = 0,
        w = 0,
        h = 0
      },
      text = "Quantités",
      font = "JANSINA",
      fsize = 0.01562,
      weight = "400",
      color = "rgb(240, 196, 106)",
      align = "start",
      ls = "normal",
      cls = "",
      tag = "h3"
    },
    {
      rect = {
        x = -0.04365,
        y = 0,
        w = 0,
        h = 0
      },
      text = "Les objets identiques sont empilés dans ",
      font = "JANSINA",
      fsize = 0.00938,
      weight = "400",
      color = "rgb(230, 225, 212)",
      align = "start",
      ls = "-0.164168px",
      cls = "",
      tag = "p"
    },
    {
      rect = {
        x = -0.04365,
        y = 0,
        w = 0,
        h = 0
      },
      text = "Exemple : Fibre tressée ×2 dans une seul",
      font = "JANSINA",
      fsize = 0.00833,
      weight = "400",
      color = "rgb(201, 194, 176)",
      align = "start",
      ls = "normal",
      cls = "tuto-ex",
      tag = "div"
    },
    {
      rect = {
        x = -0.04365,
        y = 0,
        w = 0,
        h = 0
      },
      cls = "tuto-page",
      tag = "div"
    },
    {
      rect = {
        x = -0.04365,
        y = 0,
        w = 0,
        h = 0
      },
      text = "Découverte",
      font = "JANSINA",
      fsize = 0.01562,
      weight = "400",
      color = "rgb(240, 196, 106)",
      align = "start",
      ls = "normal",
      cls = "",
      tag = "h3"
    },
    {
      rect = {
        x = -0.04365,
        y = 0,
        w = 0,
        h = 0
      },
      text = "Expérimentez avec vos ressources. Une fa",
      font = "JANSINA",
      fsize = 0.00938,
      weight = "400",
      color = "rgb(230, 225, 212)",
      align = "start",
      ls = "-0.164168px",
      cls = "",
      tag = "p"
    },
    {
      rect = {
        x = -0.04365,
        y = 0,
        w = 0,
        h = 0
      },
      cls = "tuto-nav",
      tag = "div"
    },
    {
      rect = {
        x = -0.04365,
        y = 0,
        w = 0,
        h = 0
      },
      bgColor = "rgba(0, 0, 0, 0.35)",
      text = "Précédent",
      font = "JANSINA",
      fsize = 0.00833,
      weight = "400",
      color = "rgb(230, 225, 212)",
      align = "center",
      ls = "normal",
      border = 0.00057,
      borderColor = "rgba(255, 255, 255, 0.3)",
      radius = 0.00208,
      opacity = 0.35,
      cls = "",
      id = "tutoPrev",
      tag = "button"
    },
    {
      rect = {
        x = -0.04365,
        y = 0,
        w = 0,
        h = 0
      },
      text = "1 / 3",
      font = "JANSINA",
      fsize = 0.00781,
      weight = "400",
      color = "rgb(138, 131, 117)",
      align = "center",
      ls = "normal",
      cls = "",
      id = "tutoDots",
      tag = "span"
    },
    {
      rect = {
        x = -0.04365,
        y = 0,
        w = 0,
        h = 0
      },
      bgColor = "rgba(0, 0, 0, 0.35)",
      text = "Suivant",
      font = "JANSINA",
      fsize = 0.00833,
      weight = "400",
      color = "rgb(230, 225, 212)",
      align = "center",
      ls = "normal",
      border = 0.00057,
      borderColor = "rgba(255, 255, 255, 0.3)",
      radius = 0.00208,
      cls = "",
      id = "tutoNext",
      tag = "button"
    },
    {
      rect = {
        x = -0.04365,
        y = 0,
        w = 0,
        h = 0
      },
      bgColor = "rgba(0, 0, 0, 0.35)",
      text = "Compris",
      font = "JANSINA",
      fsize = 0.00833,
      weight = "400",
      color = "rgb(240, 196, 106)",
      align = "center",
      ls = "normal",
      border = 0.00057,
      borderColor = "rgb(224, 138, 42)",
      radius = 0.00208,
      cls = "",
      id = "tutoDone",
      tag = "button"
    },
    {
      rect = {
        x = -0.04365,
        y = 0,
        w = 0,
        h = 0
      },
      z = 38,
      opacity = 0,
      cls = "atelier-failpop",
      id = "atelierFailpop",
      tag = "div"
    },
    {
      rect = {
        x = -0.04365,
        y = 0,
        w = 0,
        h = 0
      },
      bgColor = "rgb(28, 19, 16)",
      border = 0.00057,
      borderColor = "rgb(122, 42, 34)",
      cls = "failpop-card",
      tag = "div"
    },
    {
      rect = {
        x = -0.04365,
        y = 0,
        w = 0,
        h = 0
      },
      text = "Échec de l’amélioration",
      font = "JANSINA",
      fsize = 0.0125,
      weight = "400",
      color = "rgb(232, 106, 90)",
      align = "center",
      ls = "0.437781px",
      cls = "failpop-title",
      tag = "div"
    },
    {
      rect = {
        x = -0.04365,
        y = 0,
        w = 0,
        h = 0
      },
      text = "Équipement intact",
      font = "JANSINA",
      fsize = 0.00781,
      weight = "400",
      color = "rgb(138, 131, 117)",
      align = "center",
      ls = "normal",
      cls = "failpop-intact",
      tag = "div"
    }
  },
  invCells = {
    {
      i = 0,
      x = 0.0897,
      y = 0.34729,
      w = 0.0474,
      h = 0.08704
    },
    {
      i = 1,
      x = 0.14567,
      y = 0.34729,
      w = 0.0474,
      h = 0.08704
    },
    {
      i = 2,
      x = 0.20166,
      y = 0.34729,
      w = 0.0474,
      h = 0.08704
    },
    {
      i = 3,
      x = 0.25763,
      y = 0.34729,
      w = 0.0474,
      h = 0.08704
    },
    {
      i = 4,
      x = 0.0897,
      y = 0.44927,
      w = 0.0474,
      h = 0.08704
    },
    {
      i = 5,
      x = 0.14567,
      y = 0.44927,
      w = 0.0474,
      h = 0.08704
    },
    {
      i = 6,
      x = 0.20166,
      y = 0.44927,
      w = 0.0474,
      h = 0.08704
    },
    {
      i = 7,
      x = 0.25763,
      y = 0.44927,
      w = 0.0474,
      h = 0.08704
    },
    {
      i = 8,
      x = 0.0897,
      y = 0.55127,
      w = 0.0474,
      h = 0.08704
    },
    {
      i = 9,
      x = 0.14567,
      y = 0.55127,
      w = 0.0474,
      h = 0.08704
    },
    {
      i = 10,
      x = 0.20166,
      y = 0.55127,
      w = 0.0474,
      h = 0.08704
    },
    {
      i = 11,
      x = 0.25763,
      y = 0.55127,
      w = 0.0474,
      h = 0.08704
    },
    {
      i = 12,
      x = 0.0897,
      y = 0.65327,
      w = 0.0474,
      h = 0.08704
    },
    {
      i = 13,
      x = 0.14567,
      y = 0.65327,
      w = 0.0474,
      h = 0.08704
    },
    {
      i = 14,
      x = 0.20166,
      y = 0.65327,
      w = 0.0474,
      h = 0.08704
    },
    {
      i = 15,
      x = 0.25763,
      y = 0.65327,
      w = 0.0474,
      h = 0.08704
    }
  },
  craftCells = {
    {
      i = 0,
      x = 0.7179,
      y = 0.38544,
      w = 0.04335,
      h = 0.07724
    },
    {
      i = 1,
      x = 0.76738,
      y = 0.38544,
      w = 0.04335,
      h = 0.07724
    },
    {
      i = 2,
      x = 0.81687,
      y = 0.38544,
      w = 0.04335,
      h = 0.07724
    },
    {
      i = 3,
      x = 0.7179,
      y = 0.46878,
      w = 0.04335,
      h = 0.07724
    },
    {
      i = 4,
      x = 0.76738,
      y = 0.46878,
      w = 0.04335,
      h = 0.07724
    },
    {
      i = 5,
      x = 0.81687,
      y = 0.46878,
      w = 0.04335,
      h = 0.07724
    },
    {
      i = 6,
      x = 0.7179,
      y = 0.55211,
      w = 0.04335,
      h = 0.07724
    },
    {
      i = 7,
      x = 0.76738,
      y = 0.55211,
      w = 0.04335,
      h = 0.07724
    },
    {
      i = 8,
      x = 0.81687,
      y = 0.55211,
      w = 0.04335,
      h = 0.07724
    }
  }
}

