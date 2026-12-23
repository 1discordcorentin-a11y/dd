-- oink.industries
-- lua source: lua/scp_263/language/sh_zh-cn.lua
-- SCP-263, A representation of a paranormal object on a fictional series on the game Garry's Mod.
-- Copyright (C) 2023  MrMarrant aka BIBI.

-- This program is free software: you can redistribute it and/or modify
-- it under the terms of the GNU General Public License as published by
-- the Free Software Foundation, either version 3 of the License, or
-- (at your option) any later version.

-- This program is distributed in the hope that it will be useful,
-- but WITHOUT ANY WARRANTY; without even the implied warranty of
-- MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
-- GNU General Public License for more details.

-- You should have received a copy of the GNU General Public License
-- along with this program.  If not, see <https://www.gnu.org/licenses/>.

local LANG_ZHCN = {
    Answer_a = "A",
    Answer_b = "B",
    Answer_c = "C",
    Answer_d = "D",
    
    tuto_answer = "在聊天框中写下正确的字母，回答问题",
    
    Warning_setting = "只有超级管理员可以修改这些值,其他角色对它们没有影响.",
    Time_to_burn = "玩家被烧伤的总时间",
    Time_to_answer = "玩家回答问题的总时间",
    Maximum_delimitation_game = "游戏的最大距离划定",
    Enable_anticheat = "启用游戏的防作弊系统",
}

SCP_263.AddLanguage("zh-CN", LANG_ZHCN)
