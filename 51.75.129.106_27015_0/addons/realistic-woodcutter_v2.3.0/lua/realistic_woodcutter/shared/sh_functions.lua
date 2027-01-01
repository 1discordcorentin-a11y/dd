-- oink.industries
-- lua source: addons/realistic-woodcutter_v2.3.0/lua/realistic_woodcutter/shared/sh_functions.lua
/*
    Addon id: 0bfa7c6e-0f6c-4756-928b-083281ad04b3
    Version: v2.3.0 (stable)
*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0f3c38179f2bd9ad3c91bae8a2a6598f969712fe2f0db196970997bb5358a1e2


--[[ Make sure sentence exist and also langage exist]]
function Realistic_Woodcutter.GetSentence(string)
    local result = "Lang Problem"
    local sentence = istable(Realistic_Woodcutter.Language[Realistic_Woodcutter.Lang]) and Realistic_Woodcutter.Language[Realistic_Woodcutter.Lang][string] or "Lang Problem"
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9efeb3dc5ac81d188e0890cb2434026a7617827b2d96b5efd47c5a16f35d3009
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464

    if istable(Realistic_Woodcutter.Language[Realistic_Woodcutter.Lang]) and isstring(sentence) then
        result = sentence
    elseif istable(Realistic_Woodcutter.Language["en"]) and isstring(Realistic_Woodcutter.Language["en"][sentence]) then
        result = Realistic_Woodcutter.Language["en"][sentence]
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f5f5b42427a9a50ef59365c4f6369509f32b4a22486400a9c1a6b2a3cc71e0f6

    return result
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f5f5b42427a9a50ef59365c4f6369509f32b4a22486400a9c1a6b2a3cc71e0f6

