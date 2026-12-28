-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/npc/shared/config.lua
Aeris = Aeris or {}
Aeris.NPC = Aeris.NPC or {}

Aeris.NPC.Config = Aeris.NPC.Config or {}



Aeris.NPC.Config["ent_aeris_fish_seller"] = {
    name = "Pêcheur",
    steps = {
        [1] = {
            texts = {
                "Bienvenue ! Je rachète les Pokémon aquatiques pêchés à la canne, et je m'en occupe très bien.",
                "Si tu es ici, c'est que tu veux me vendre tes plus belles prises.",
                "Alors, dis-moi… qu'as-tu à me proposer aujourd'hui ?",
            },

            buttons = {
                {
                    text = "Vendre.",
                    callback = function(vFrame, eNPC)
                        vFrame:Remove()
                        timer.Simple(1.5, function()
                            Aeris.FishSeller:OpenInterface(eNPC)
                        end)
                    end,
                },
                {
                    text = "Quitter",
                    callback = function(vFrame, eNPC)
                        vFrame:Remove()
                    end,
                },
            },

        },

    }
}

Aeris.NPC.Config["ent_aeris_vendor"] = {
    name = "Vendeur",
    steps = {
        [1] = {
            texts = {
                "Bienvenue dans ma boutique ! Je suis le Vendeur.",
                "Ici, tu peux acheter des objets utiles à prix fixe ou me vendre tes trésors.",
                "Alors, dis-moi… qu'est-ce qui t'amène aujourd'hui ?",
            },
            buttons = {
                {
                    text = "Acheter",
                    callback = function(vFrame, eNPC)
                        vFrame:Remove()
                        timer.Simple(1.5, function()
                            Aeris.Vendor:OpenInterface(eNPC)
                        end)
                    end,
                },
                {
                    text = "Vendre",
                    callback = function(vFrame, eNPC)
                        vFrame:Remove()
                        timer.Simple(1.5, function()
                            Aeris.SellablesSeller:OpenInterface(eNPC)
                        end)
                    end,
                },
                {
                    text = "Au revoir",
                    callback = function(vFrame, eNPC)
                        vFrame:Remove()
                    end,
                },
            },

        },

    }
}

Aeris.NPC.Config["ent_aeris_sellables_seller"] = Aeris.NPC.Config["ent_aeris_vendor"]

Aeris.NPC.Config["ent_aeris_ore_seller"] = {
    name = "Marchand de minerais",
    steps = {
        [1] = {
            texts = {
                "Bienvenue dans ma boutique de minerais ! Je suis le Marchand de minerais, spécialisé dans l'achat de minerais de grande qualité.",
                "Si tu es ici, c'est que tu veux me vendre tes minerais.",
                "Alors, dis-moi… qu'as-tu à me proposer aujourd'hui ?",
            },
            buttons = {
                {
                    text = "Vendre.",
                    callback = function(vFrame, eNPC)
                        vFrame:Remove()
                        timer.Simple(1.5, function()
                            Aeris.OreSeller:OpenInterface(eNPC)
                        end)
                    end,
                },
                {
                    text = "Quitter",
                    callback = function(vFrame, eNPC)
                        vFrame:Remove()
                    end,
                },
            },

        },

    }
}

Aeris.NPC.Config["ent_aeris_npc_hdv"] = {
    name = "Hôtel de vente",
    steps = {
        [1] = {
            texts = {
                "Bienvenue dans l'hôtel de vente !",
                "Ici tu peux vendre tes objets ou en acheter à des prix intéressants.",
                "Alors, dis-moi… qu'as-tu à me proposer aujourd'hui ?",
            },
            buttons = {
                {
                    text = "Ouvrir.",
                    callback = function(vFrame, eNPC)
                        vFrame:Remove()
                        timer.Simple(1.5, function()
                            Aeris.HDV:OpenInterface(eNPC)
                        end)
                    end,
                },
                {
                    text = "Quitter",
                    callback = function(vFrame, eNPC)
                        vFrame:Remove()
                    end,
                },
            },

        },

    }
}

Aeris.NPC.Config["ent_aeris_npc_marchand"] = {
    name = "Orion",
    steps = {
        [1] = {
            texts = {
                "Bonjour, je suis Orion, le marchand de la ville.",
                "Je suis ici pour vous vendre mes produits.",
                "Je change d'emplacement et de stock assez souvent, donc je peux vous vendre des produits intéressants.",
            },
            buttons = {
                {
                    text = "Ouvrir.",
                    callback = function(vFrame, eNPC)
                        vFrame:Remove()
                        timer.Simple(1.5, function()
                            if not Aeris.Marchand or not Aeris.Marchand.OpenMenu then return end
                            Aeris.Marchand:OpenMenu(eNPC)
                        end)
                    end,
                },
                {
                    text = "Quitter",
                    callback = function(vFrame, eNPC)
                        vFrame:Remove()
                    end,
                },
            },

        },

    }
}

Aeris.NPC.Config["ent_aeris_npc_healer"] = {
    name = "Infirmière",
    steps = {
        [1] = {
            texts = {
                "Bienvenue au Centre Pokémon !",
                "Voulez-vous que je soigne vos Pokémon ?",
            },
            buttons = {
                {
                    text = "Soigner.",
                    callback = function(vFrame, eNPC)
                        if CLIENT then
                            Aeris.Healer:RequestHeal(vFrame, eNPC)
                        end
                    end,
                },
                {
                    text = "Quitter",
                    callback = function(vFrame, eNPC)
                        vFrame:Remove()
                    end,
                },
            },

        },

    }
}

Aeris.NPC.Config["ent_aeris_npc_character"] = {
    name = "Gestionnaire de personnages",
    steps = {
        [1] = {
            texts = {
                "Bonjour ! Je gère les personnages des aventuriers.",
                "Tu veux changer de personnage ou en créer un nouveau ?",
            },
            buttons = {
                {
                    text = "Changer.",
                    callback = function(vFrame, eNPC)
                        if CLIENT then
                            vFrame:Remove()
                            net.Start("Aeris:CharacterCreator:RequestSelector")
                            net.WriteEntity(eNPC)
                            net.SendToServer()
                        end
                    end,
                },
                {
                    text = "Quitter",
                    callback = function(vFrame, eNPC)
                        vFrame:Remove()
                    end,
                },
            },
        },
    }
}

