-- oink.industries
-- lua source: addons/[tool]_precision_alignment_retooled/lua/precision_align/core/classes.lua
function PrecisionAlign.Class(baseclass)
    return setmetatable({}, {__index = baseclass, __call = function(self, ...)
        local obj = setmetatable({}, {__index = self, __tostring = self.ToString})
        if self.__new then self.__new(obj, ...) end
        return obj
    end})
end
