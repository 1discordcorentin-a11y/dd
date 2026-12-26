-- oink.industries
-- lua source: addons/improved_admin_system/lua/autorun/ipr_admin_system_loader.lua
// SCRIPT BY Inj3
// https://steamcommunity.com/id/Inj3/
// Improved Admin System
 
Improved_Admin_System = Improved_Admin_System or {}   
Improved_Admin_System.Version = "3.3.4" 

local function ipr_SendFile(tbl, tbl_)
    local ipr_Tb = tbl.file
    if string.find(tbl.file, "*") then ipr_Tb = string.Replace(ipr_Tb, "*", "") else tbl_ = "" end

    if (CLIENT) then
        include(ipr_Tb ..tbl_)
        return
    end
    if (tbl.send.include) then
        include(ipr_Tb ..tbl_)
    end
    if (tbl.send.addcs) then
        AddCSLuaFile(ipr_Tb ..tbl_)
    end
end

local function ipr_AddFile(tbl)
    if (CLIENT and tbl.only_sv) then
        return
    end
    local ipr_Find = file.Find(tbl.file, "LUA")
    local ipr_Lang = (tbl.exclude) and Improved_Admin_System.Mode_Lang
    local ipr_Length = #ipr_Find
    local ipr_Tx = {
        s = SERVER and "SERVER" or "CLIENT",
        c = SERVER and Color(3, 169, 244) or Color(222, 169, 9),
    }

    for i = 1, ipr_Length do
        local ipr_FindFile = ipr_Find[i]
        if (i == 1) then
            MsgC(ipr_Tx.c, "\nFile found [" ..tbl.text.. "] :")
        end
        local ipr_m = ipr_Lang and 100 or math.Round((i / ipr_Length) * 100)
        MsgC(ipr_Tx.c, "\n-> File loading " ..ipr_FindFile.. " - " ..i.."/" ..ipr_Length.." - 100% - progress : " ..ipr_m.. "%")

        if (ipr_Lang ~= nil) then
                ipr_Lang = string.lower(ipr_Lang)
            if (ipr_FindFile ~= ipr_Lang ..".lua") then
                continue
            else
                ipr_SendFile(tbl, ipr_FindFile)
                MsgC(ipr_Tx.c, "\nImproved Admin System " ..tbl.text.. " - " ..ipr_Tx.s.. " - 1 file(s) loaded correctly \n")
                break
            end
        end

        ipr_SendFile(tbl, ipr_FindFile)
        if (i == ipr_Length) then
            MsgC(ipr_Tx.c, "\nImproved Admin System " ..tbl.text.. " - " ..ipr_Tx.s.. " - " ..ipr_Length.. " file(s) loaded correctly \n")
        end
    end
end

local function ipr_StartLoader()
    local ipr_loader = {
        {
            init_sh = {
                file = "ipr_admin_system_lua/shared/*",
                text = "Init_sh",
                send = {
                    addcs = true,
                    include = true,
                }
            }
        },
        {
            advancedconfig_sh = {
                file = "ipr_admin_system_lua/advanced_config/sh_config/*",
                text = "Configuration advanced_config sh",
                send = {
                    addcs = true,
                    include = true,
                }
            }
        },
        {
            clang_sh = {
                file = "ipr_admin_system_language/sh_config/*",
                text = "Configuration Langue Sh",
                send = {
                    addcs = true,
                    include = true,
                }
            }
        },
        {
            lang = {
                file = "ipr_admin_system_language/*",
                text = "Language",
                exclude = true,
                send = {
                    addcs = true,
                    include = true,
                }
            }
        },
        {
            configsys_cl = {
                file = "ipr_admin_system_configuration/cl_config/*",
                text = "Configuration Cl",
                send = {
                    addcs = true,
                    include = false,
                }
            }
        },
        {
            configsys_sh = {
                file = "ipr_admin_system_configuration/sh_config/*",
                text = "Configuration Sh",
                send = {
                    addcs = true,
                    include = true,
                }
            }
        },
        {
            configsys_sv = {
                file = "ipr_admin_system_configuration/sv_config/*",
                text = "Configuration Sv",
                send = {
                    addcs = false,
                    include = true,
                }
            }
        },
        {
            bfunc_cl = {
                file = "ipr_admin_system_lua/advanced_config/cl_config/*",
                text = "Configuration advanced_config cl",
                send = {
                    addcs = true,
                    include = false,
                }
            }
        },
        {
            serversys = {
                file = "ipr_admin_system_lua/server/*",
                text = "Server",
                only_sv = true,
                send = {
                    addcs = false,
                    include = true,
                }
            }
        },
        {
            clientsys = {
                file = "ipr_admin_system_lua/client/*",
                text = "Client",
                send = {
                    addcs = true,
                    include = false,
                }
            }
        },
        {
            hooksys = {
                file = "ipr_admin_system_lua/client/hud/*",
                text = "Hook",
                send = {
                    addcs = true,
                    include = false,
                }
            }
        },
        {
            vguisys = {
                file = "ipr_admin_system_lua/client/vgui/*",
                text = "Vgui",
                send = {
                    addcs = true,
                    include = false,
                }
            }
        },
    }
    MsgC("-----------\nImproved Admin System v" ..Improved_Admin_System.Version.. " loading files..")

    for i = 1, #ipr_loader do
        for _, d in pairs(ipr_loader[i]) do
            ipr_AddFile(d)
        end
    end

    if (SERVER) then
        local ipr_Resource = {
            [0] = {
                Func = function()
                    print("[Improved Admin System] Aucune ressource téléchargée !")
                end,
            },
            [1] = {
                Func = function()
                    resource.AddWorkshop("2250503116")

                    print("[Improved Admin System] Ressource Workshop")
                end,
            },
            [2] = {
                Func = function()
                    resource.AddFile("resource/fonts/Rajdhani-Bold.ttf")
                    resource.AddFile("resource/fonts/Rajdhani-Medium.ttf")

                    print("[Improved Admin System] FastDL")
                end,
            },
        }

        ipr_Resource[Improved_Admin_System.Ressource].Func()
    end
end

ipr_StartLoader()
