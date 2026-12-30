-- oink.industries
-- lua source: addons/[library]_clib/lua/clib/vgui/lego.lua
--[[
Purpose:
    Solution to create interfaces. Uses columns and rows to layout elements evenly across axis.

    P.S. Not sure if you can build figma interface with it but you can try!

Additions:
    - `CLibLego` (via `vgui.Create`)
]]

if SERVER then
    AddCSLuaFile()

    return
end

---@class Panel
---@field IsCLibLego? true

---@class CLibLego : PANEL
---
---@field IsCLibLego true
---
--- If `false` then makes axis to be "column".
---
--- NOTE: to apply changes call `PANEL:InvalidateLayout`.
---
--- Default: `true`
---@field IsRow boolean
---
--- If `false` then makes axis to be "column".
---
--- NOTE: to apply changes call `PANEL:InvalidateLayout`.
---
--- Default: `0`
---@field Spacing number
---
--- In pixels.
---
--- Used in `GetContentSize` to calculate minimum panel size.
---
--- Default: `0`
---@field MinAxisSpace number
---
--- In pixels.
---
--- Used in `GetContentSize` to calculate minimum panel size.
---
--- Default: `0`
---@field MinCrossAxisSpace number
---
--- Enables auto stretch on every InvalidateLayout.
---
---@field AutoStretch boolean|"axis"|"cross-axis"|"both"
---
---@field PutSpacingAtStart boolean
---@field PutSpacingAtEnd boolean
---
--- List of element states.
---@field ElementStates CLibLego.ElementState[]
---
--- Element states mapped to element keys
---@field ElementStateByKey { [CLibLego.ElementKey]: CLibLego.ElementState }
---
--- First non-ignored element state
---@field FirstElementState? CLibLego.ElementState
---
--- Last non-ignored element state
---@field LastElementState? CLibLego.ElementState
---
---@field private _DebugIndex? integer
local PANEL = {}

PANEL.IsCLibLego = true

PANEL.IsRow = true
PANEL.Spacing = 0

PANEL.PutSpacingAtStart = false
PANEL.PutSpacingAtEnd = false

PANEL.MinAxisSpace = 0
PANEL.MinCrossAxisSpace = 0

PANEL.AutoStretch = false

---@alias CLibLego.ElementKey any

---@class CLibLego.CalcElementLength
---
--- Length that's optimal for layout axis space
---@field Length number
---
--- Panel's wanted length
---@field WantedLength? number
---
--- Length that's optimal for layout cross axis space
---@field CrossLength number
---
--- Panel's wanted cross axis length
---@field WantedCrossLength? number

---@class CLibLego.ElementState
---@field Panel Panel|"*space*"
---@field Parent Panel
---@field Length CLibLego.Length
---
--- Index in `ElementStates`
---@field Index integer
---
--- Last applied offset via layout
---@field LastOffset number
---
--- Passed rules from `PANEL:AddElements` (and etc.)
---@field Rules? CLibLego.Element.Rules
---
--- Passed key from `PANEL:AddElements`
---@field Key? CLibLego.ElementKey
---
--- Lego that contains state's panel by state's key
---@field ExportedTo CLibLego

---@alias CLibLego.LengthNoFill
---| number # (0; 1] - In percents
---| integer # 0, (1; ∞] - In pixels
---| nil # `nil` - prefer wanted panel length or fallback to "fill"

---@alias CLibLego.Length
---| CLibLego.LengthNoFill
---| "fill" # Fill free axis space

---@class CLibLego.Element.Rules
--- Inherits Width/Height from element.
---
--- `true` is equivalent to `InheritLength = { Axis = true }`
---
--- Default: `nil`
---@field InheritLength? CLibLego.ElementRules.InheritLength|true
---
--- Default: `nil`
---@field Padding? CLibLego.ElementRules.Padding|CLibLego.Length
---
--- Positions element in provided space.
---
--- Default: `nil`
---@field Pos? CLibLego.ElementRules.Pos

---@class CLibLego.ElementRules.InheritLength
---
--- Inherit panel's size along axis
---
--- WARN: incompatible with `SizeToContents`/`CrossAxisProportion`!
---
--- Default: `false`
---@field Axis? boolean
---
--- Inherit panel's size along cross axis
---
--- WARN: incompatible with `SizeToContents`/`CrossAxisProportion`!
---
--- Default: `false`
---@field CrossAxis? boolean
---
--- Calls `PANEL:GetContentSize` before layout.
---
--- WARN: incompatible with `CrossAxisProportion`/`Axis`/`CrossAxis`!
---
--- Default: `false`
---@field SizeToContents? boolean|{ X?: boolean, Y?: boolean }
---
--- Calculates percentage length based on cross-axis length.
---
--- WARN: incompatible with `SizeToContents`/`Axis`/`CrossAxis`!
---
--- Default: `nil`
---@field CrossAxisProportion? number

---@class CLibLego.ElementRules.Padding
---
--- Default: `nil`
---@field Left? CLibLego.LengthNoFill
---
--- Default: `nil`
---@field Right? CLibLego.LengthNoFill
---
--- Default: `nil`
---@field Top? CLibLego.LengthNoFill
---
--- Default: `nil`
---@field Bottom? CLibLego.LengthNoFill
---
--- `Left` and `Right` fields at the same time.
---
--- Default: `nil`
---@field X? CLibLego.LengthNoFill
---
--- `Top` and `Bottom` fields at the same time.
---
--- Default: `nil`
---@field Y? CLibLego.LengthNoFill

---@alias CLibLego.ElementRules.Pos.AlignX
---| "left"
---| "center"
---| "right"

---@alias CLibLego.ElementRules.Pos.AlignY
---| "top"
---| "center"
---| "bottom"

---@class CLibLego.ElementRules.Pos
--- If negative then it will automatically set `AlignX` (if not overridden) to "right"
--- If 0.5 then it will automatically set `AlignX` (if not overridden) to "center".
--- If 1 then it will automatically set `AlignX` (if not overridden) to "right".
---
--- Default: `nil`
---@field X? CLibLego.Length
--
--- If negative then it will automatically set `AlignY` (if not overridden) to "bottom".
--- If 0.5 then it will automatically set `AlignY` (if not overridden) to "center".
--- If 1 then it will automatically set `AlignY` (if not overridden) to "bottom".
---
--- Default: `nil`
---@field Y? CLibLego.Length
---
--- Default: `nil`
---@field W? CLibLego.Length
---
--- Default: `nil`
---@field H? CLibLego.Length
---
--- Default: `left`
---@field AlignX? CLibLego.ElementRules.Pos.AlignX
---
--- Default: `top`
---@field AlignY? CLibLego.ElementRules.Pos.AlignY

---@class CLibLego.Element.Space
---@field [1] "*space*"
---
--- Length of space.
---@field [2]? CLibLego.Length
---
--- Export key name that exports element into `CLibLego`.
---@field Key? CLibLego.ElementKey
---
--- Rules for new panel.
---@field Rules? CLibLego.Element.Rules

---@class CLibLego.Element.Panel<T>
---
--- Panel's class that passed into `vgui.Create` or panel instance.
---@field [1] `T`|Panel
---
--- Length.
---@field [2]? CLibLego.Length
---
--- Export key name that exports element into `CLibLego`.
---@field Key? CLibLego.ElementKey
---
--- Rules for new panel.
---@field Rules? CLibLego.Element.Rules
---
--- Calls when panel is being created.
---
--- NOTE: _please_ use only if you're overwhelmed with tables and want to use functions to remove
--- code duplication and etc.
---@field OnSetup? fun(panel: T, root: CLibLego)

---@class CLibLego.Element.Lego
---
--- Sets axis for new CLibLego.
---@field [1] "column"|"row"
---
--- Length.
---@field [2]? CLibLego.Length
---
--- Elements passed into `CLibLego:AddElements`.
---@field Elements CLibLego.Element<Panel>[]
---
--- Alias to `MinAxisSpace`
---@field MinLength? number
---
--- Alias to `MinCrossAxisSpace`
---@field MinCrossAxisLength? number
---
--- Export key name that exports element into `CLibLego`.
---@field Key? CLibLego.ElementKey
---
--- Rules for new panel.
---@field Rules? CLibLego.Element.Rules
---
--- Spacing alias
---@field Spacing? number
---
--- NOTE: _please_ use only if you're overwhelmed with tables and want to use functions to remove
--- code duplication and etc.
---@field OnSetup? fun(panel: CLibLego, root: CLibLego)

---@alias CLibLego.Element<T>
---| string # Panel's class that passed into `vgui.Create`.
---| "*space*"
---| Panel
---| CLibLego.Element.Space
---| CLibLego.Element.Panel<T>
---| CLibLego.Element.Lego

---@param space number
---@param length CLibLego.Length
---@return number
local function calcLengthOccupation(space, length)
    if not length or length == "fill" then
        return space
    elseif length > 0 and length <= 1 then
        return space * length
    else
        ---@cast length number

        return length
    end
end

---@return number axis
---@return number crossAxis
function PANEL:GetAxisAndCrossAxisSpace()
    local w, h = self:GetSize()

    local addLength = 0.0

    if self.PutSpacingAtStart then
        addLength = addLength + self.Spacing
    end

    if self.PutSpacingAtEnd then
        addLength = addLength + self.Spacing
    end

    if self.IsRow then
        return h, w + addLength
    else -- Column
        return w + addLength, h
    end
end

--- Adds multiple elements and exports created panels to @destLego
---
---@param elements CLibLego.Element<Panel>[]
---@param destLego CLibLego
function PANEL:AddElementsAndExportTo(elements, destLego)
    for _, element in ipairs(elements) do
        self:_AddElementAndExportTo(element, destLego)
    end

    self:RequestResize()
end

--- Adds multiple elements
---
---@param elements CLibLego.Element<Panel>[]
function PANEL:AddElements(elements)
    self:AddElementsAndExportTo(elements, self)
end

function PANEL:GetContentSize()
    local minCrossAxisSpace = self.MinCrossAxisSpace

    for _, state in ipairs(self.ElementStates) do
        ---@cast state CLibLego.ElementState

        if state.Panel ~= "*space*" then
            local w, h

            if state.Panel.IsCLibLego then
                w, h = state.Panel:GetContentSize()
            else
                w, h = state.Panel:GetSize()
            end

            if self.IsRow then
                minCrossAxisSpace = math.max(minCrossAxisSpace, w or 0)
            else
                minCrossAxisSpace = math.max(minCrossAxisSpace, h or 0)
            end
        end
    end

    local elementLengths = self:CalcElementsLength(self.MinAxisSpace, minCrossAxisSpace)

    local axisLength = 0.0
    local elementsCounted = 0

    for _, length in ipairs(elementLengths) do
        ---@cast length CLibLego.CalcElementLength

        local lengthToUse = length.WantedLength or length.Length

        if lengthToUse > 0 then
            axisLength = axisLength + lengthToUse

            elementsCounted = elementsCounted + 1
        end

        local crossLengthToUse = length.WantedCrossLength or length.CrossLength

        if crossLengthToUse > 0 then
            minCrossAxisSpace = math.max(minCrossAxisSpace, crossLengthToUse or 0)
        end
    end

    if elementsCounted > 0 then
        axisLength = axisLength + (elementsCounted - 1) * self.Spacing
    end

    if self.PutSpacingAtStart then
        axisLength = axisLength + self.Spacing
    end

    if self.PutSpacingAtEnd then
        axisLength = axisLength + self.Spacing
    end

    if self.IsRow then
        return minCrossAxisSpace, axisLength
    else
        return axisLength, minCrossAxisSpace
    end
end

--- Layouts multiple elements without invalidating layout.
---
--- NOTE: try to layout multiple elements in one call, it will be more performant than by calling in
--- separate calls
---@param ... CLibLego.ElementKey
function PANEL:LayoutElements(...)
    local axisSpace, crossAxisSpace = self:GetAxisAndCrossAxisSpace()
    local w, h = self:GetSize()

    local lengths, ignored = self:CalcElementsLength(axisSpace, crossAxisSpace)

    return self:_LayoutElements(lengths, ignored, axisSpace, crossAxisSpace, w, h, ...)
end

--- Replaces element with a new panel
---
---@param key CLibLego.ElementKey
---@param newPanel Panel|"*space*"
function PANEL:ReplaceElement(key, newPanel)
    local state = self.ElementStateByKey[key]
    local panel = state.Panel

    if panel ~= "*space*" then
        panel:Remove()
    end

    if newPanel ~= "*space*" then
        newPanel:SetParent(state.Parent)

        self[key] = newPanel
    end

    state.Panel = newPanel

    self:RequestResize()
end

--- Finds element state by panel.
---
---@param panel Panel
---@return CLibLego.ElementState?
function PANEL:FindElementByPanel(panel)
    for _, state in ipairs(self.ElementStates) do
        if state.Panel == panel then
            return state
        end
    end
end

--- Removes element.
---
---@param stateToRemove CLibLego.ElementState
function PANEL:RemoveElementByState(stateToRemove)
    local panel = stateToRemove.Panel

    table.remove(self.ElementStates, stateToRemove.Index)

    -- move elements to -1 index
    for i = stateToRemove.Index, #self.ElementStates do
        local state = self.ElementStates[i]

        state.Index = state.Index - 1
    end

    if panel ~= "*space*" then
        ---@cast panel Panel

        panel:Remove()

        if stateToRemove.Key then
            --- no, we're allowed to do it!
            ---@diagnostic disable-next-line: inject-field
            stateToRemove.ExportedTo[stateToRemove.Key] = nil
        end
    end

    if stateToRemove.Key then
        self.ElementStateByKey[stateToRemove.Key] = nil
    end

    self:RequestResize()
end

--- Removes element.
---
---@param key CLibLego.ElementKey
---@param noError? boolean
---@return boolean
function PANEL:RemoveElement(key, noError)
    local stateToRemove = self.ElementStateByKey[key]

    if not stateToRemove then
        if not noError then
            error('Tried to remove element by key "' .. tostring(key) .. "\" but there's no such state!")
        end

        return false
    end

    self:RemoveElementByState(stateToRemove)

    return true
end

--- Swaps element order (indices)
---
---@param keyA CLibLego.ElementKey
---@param keyB CLibLego.ElementKey
function PANEL:SwapElementOrder(keyA, keyB)
    local stateA = self.ElementStateByKey[keyA]
    local stateB = self.ElementStateByKey[keyB]

    self.ElementStates[stateB.Index] = stateA
    self.ElementStates[stateA.Index] = stateB

    local tmpStateBIndex = stateB.Index
    stateB.Index = stateA.Index
    stateA.Index = tmpStateBIndex

    self:InvalidateLayout()
end

--- Swaps element order (indices)
---
---@param from? integer # Default: `1`
---@param to? integer # Default: `#self.ElementStates`
function PANEL:Reverse(from, to)
    from = from or 1
    to = to or #self.ElementStates

    -- separates range into two lists: left and right.
    --
    -- [ 1, 5, 3, 4, 2 ]
    --
    --        | |
    --        | |
    --       \   /
    --        \ /
    --         `
    --
    --  *left*     *right*
    -- [ 1, 5 ] 3 [ 4, 2 ]
    --          ^
    --          |
    -- .--------+--------------------------------------------------------------------.
    --  if range is not even (5), then it lefts middle element (3) at the same place.
    --
    --
    -- then we swap from left to right:
    --
    -- [ 1, 5 ] 3 [ 4, 2 ]
    --   \            /
    --    \          /
    --     `-->-->--*-.
    --             /   \
    --    .-<--<--`    |
    --   /             |
    -- [ 2, 5 ] 3 [ 4, 1 ]
    --
    -- ... and final result is ...
    --
    -- [ 2, 4 ] 3 [ 5, 1 ]

    local stopAt = math.floor((to - (from - 1)) / 2)

    for i = from, stopAt do
        local stateAIdx = i
        local stateA = self.ElementStates[stateAIdx]

        local stateBIdx = to - (i - 1)
        local stateB = self.ElementStates[stateBIdx]

        stateA--[[@cast -?]].Index = stateBIdx
        stateB--[[@cast -?]].Index = stateAIdx

        self.ElementStates[stateBIdx] = stateA
        self.ElementStates[stateAIdx] = stateB
    end

    self:InvalidateLayout()
end

---@param sorter fun(a: Panel, b: Panel): boolean
function PANEL:Sort(sorter)
    ---@type CLibLego.ElementState[]
    local toSort = {}

    -- copy element states
    for i, state in ipairs(self.ElementStates) do
        toSort[i] = state
    end

    table.sort(toSort, function(a, b)
        local panelA = a.Panel
        local panelB = b.Panel

        -- TODO: have no idea how to deal with spaces, so let it be like that.

        if panelA == "*space*" and panelB == "*state*" then
            return false
        elseif panelA == "*space*" then
            return false
        elseif panelB == "*space*" then
            return true
        end

        ---@cast panelA -"*space*"
        ---@cast panelB -"*space*"

        return sorter(panelA, panelB)
    end)

    for newIndex, state in ipairs(toSort) do
        ---@cast state CLibLego.ElementState

        self.ElementStates[newIndex] = state
        state.Index = newIndex
    end

    self:InvalidateLayout()
end

function PANEL:Clear()
    for _, state in ipairs(self.ElementStates) do
        ---@cast state CLibLego.ElementState

        if state.Panel ~= "*space*" then
            state.Panel:Remove()
        end
    end

    self.ElementStates = {}
    self.ElementStateByKey = {}

    self:RequestResize()
end

--- Invalidates this lego's layout and all lego parents of this panel recursively.
---
--- Made for correctly layout tree of legos if inner lego changed it's elements (added/resized/removed)
---
---@param layoutNow? boolean # Default: `false`
function PANEL:RequestResize(layoutNow)
    self:InvalidateLayout(layoutNow)

    local parent = self

    while true do
        parent = parent:GetParent() --[[@as CLibLego]]

        if not IsValid(parent) or not parent.IsCLibLego then
            break
        end

        parent:InvalidateLayout(layoutNow)
    end
end

------------------------------
--- Private implementation ---
------------------------------

---@private
---@generic T : Panel
---@param element CLibLego.Element<T>
---@param destLego CLibLego
function PANEL:_AddElementAndExportTo(element, destLego)
    local panel, length, key, rules

    if element == "*space*" then
        panel = element
    elseif type(element) == "string" then
        ---@diagnostic disable-next-line: generic-constraint-mismatch
        panel = self:Add(element)
    elseif type(element) == "Panel" then
        ---@cast element Panel

        panel = element
        panel:SetParent(self)
    elseif type(element) == "table" then
        if element[1] == "column" or element[1] == "row" then
            panel = self:Add("CLibLego") --[[@as CLibLego]]
            panel.IsRow = element[1] == "row"
            panel.Spacing = element.Spacing or panel.Spacing
            panel.MinAxisSpace = element.MinLength or panel.MinAxisSpace
            panel.MinCrossAxisSpace = element.MinCrossAxisLength or panel.MinCrossAxisSpace
            panel:AddElementsAndExportTo(element.Elements --[[@cast -?]], destLego)

            length = element[2]
            key = element.Key

            if key then
                ---@diagnostic disable-next-line: inject-field
                destLego[key] = panel
            end
        elseif element[1] == "*space*" then
            panel = element[1]
            length = element[2]
            key = element.Key
        else
            if type(element[1]) == "Panel" then
                panel = element[1]
                panel--[[@cast -?]]:SetParent(self)
            else
                panel = self:Add(element[1] --[[@as string]])
            end

            length = element[2]
            key = element.Key

            if key then
                ---@diagnostic disable-next-line: inject-field
                destLego[key] = panel
            end
        end

        rules = element.Rules
    end
    ---@cast panel Panel
    ---@cast length CLibLego.Length

    if panel ~= "*space*" and element.OnSetup then
        element.OnSetup(panel, destLego)
    end

    ---@type CLibLego.ElementState
    local outState = {
        Panel = panel,
        Parent = self,
        Length = length,
        Rules = rules,
        LastOffset = 0,
        Index = -1,
        Key = key,
        ExportedTo = destLego,
    }

    outState.Index = table.insert(self.ElementStates, outState)

    if key then
        self.ElementStateByKey[key] = outState

        destLego.ElementStateByKey[key] = outState
    end
end

---@protected
---@param axisSpace number
---@param crossAxisSpace number
---@param ignoreHidden? boolean # Default: `true`
---@return CLibLego.CalcElementLength[]
---@return { [CLibLego.ElementState]: true? } ignoredStates
---@return { First?: { Index: integer, State: CLibLego.ElementState }, Last?: { Index: integer, State: CLibLego.ElementState } }
function PANEL:CalcElementsLength(axisSpace, crossAxisSpace, ignoreHidden)
    if #self.ElementStates == 0 then
        return {}, {}, {}
    end

    ignoreHidden = ignoreHidden ~= false

    local dbg = cvars.Number("developer") >= 2

    ---@type { [integer]: CLibLego.CalcElementLength }
    local elementLengths = {}

    -- prepare all lengths
    for i = 1, #self.ElementStates do
        elementLengths[i] = { Length = 0, WantedLength = nil, CrossLength = crossAxisSpace, WantedCrossLength = nil }
    end

    --- List of ignored elements
    ---@type { [CLibLego.ElementState]: boolean }
    local ignoredStates = {}
    local ignoredStatesCount = 0

    local firstNonIgnoredStateIndex = 0
    local lastNonIgnoredStateIndex = 0

    -- first: determine panel's wanted length, ignore elements based on visibility and apply rules
    do
        if dbg then
            print("1. determine panel's wanted length and apply rules")
        end

        for i, state in ipairs(self.ElementStates) do
            ---@cast state CLibLego.ElementState

            local panel = state.Panel
            local rules = state.Rules

            local hidden = panel ~= "*space*" and ignoreHidden and not panel:IsVisible()

            if hidden then
                ignoredStates[state] = true
                ignoredStatesCount = ignoredStatesCount + 1
            else
                if firstNonIgnoredStateIndex == 0 then
                    firstNonIgnoredStateIndex = i
                end

                lastNonIgnoredStateIndex = i
            end

            if not hidden and rules then
                local inheritLength = rules.InheritLength

                if inheritLength then
                    ---@cast panel Panel

                    -- same as InheritLength = { Axis = true }
                    if inheritLength == true then
                        local w, h = panel:GetSize()

                        if self.IsRow then
                            elementLengths[i].WantedLength = h
                        else
                            elementLengths[i].WantedLength = w
                        end

                        if dbg then
                            print(
                                i,
                                "rules.InheritLength: wanted length is now "
                                    .. tostring(elementLengths[i].WantedLength)
                                    .. " and wanted cross length is now "
                                    .. tostring(elementLengths[i].WantedCrossLength)
                            )
                        end
                    elseif inheritLength.Axis ~= nil or inheritLength.CrossAxis ~= nil then
                        local inheritAxis = inheritLength.Axis
                        local inheritCrossAxis = inheritLength.CrossAxis

                        local w, h = panel:GetSize()

                        if self.IsRow then
                            if inheritAxis then
                                elementLengths[i].WantedLength = h
                            end

                            if inheritCrossAxis then
                                elementLengths[i].WantedCrossLength = w
                            end
                        else
                            if inheritAxis then
                                elementLengths[i].WantedLength = w
                            end

                            if inheritCrossAxis then
                                elementLengths[i].WantedCrossLength = h
                            end
                        end

                        if dbg then
                            print(
                                i,
                                "rules.InheritLength: wanted length is now "
                                    .. tostring(elementLengths[i].WantedLength)
                                    .. " and wanted cross length is now "
                                    .. tostring(elementLengths[i].WantedCrossLength)
                            )
                        end
                    else
                        local crossAxisProportion = inheritLength.CrossAxisProportion
                        local sizeToContents = inheritLength.SizeToContents

                        if crossAxisProportion then
                            elementLengths[i].WantedLength = crossAxisSpace * crossAxisProportion
                            elementLengths[i].WantedCrossLength = crossAxisSpace

                            if dbg then
                                print(
                                    i,
                                    "inheritLength.CrossAxisProportion: wanted length is now "
                                        .. tostring(elementLengths[i].WantedLength)
                                        .. " and wanted cross length is now "
                                        .. tostring(elementLengths[i].WantedCrossLength)
                                )
                            end
                        elseif sizeToContents then
                            local ew, eh = panel:GetContentSize()
                            ---@cast ew +?
                            ---@cast eh +?

                            if type(sizeToContents) == "table" then
                                if not sizeToContents.X then
                                    ---@diagnostic disable-next-line: assign-type-mismatch
                                    ew = nil
                                end

                                if not sizeToContents.Y then
                                    ---@diagnostic disable-next-line: assign-type-mismatch
                                    eh = nil
                                end
                            end

                            if self.IsRow then
                                elementLengths[i].WantedLength = eh
                                elementLengths[i].WantedCrossLength = ew
                            else
                                elementLengths[i].WantedLength = ew
                                elementLengths[i].WantedCrossLength = eh
                            end

                            if dbg then
                                print(
                                    i,
                                    "rules.InheritLength.SizeToContents: wanted length is now "
                                        .. tostring(elementLengths[i].WantedLength)
                                        .. " and wanted cross length is now "
                                        .. tostring(elementLengths[i].WantedCrossLength)
                                )
                            end
                        end
                    end
                end
            end
        end
    end

    -- subtract spacing
    axisSpace = axisSpace - ((#elementLengths - ignoredStatesCount - 1) * self.Spacing)

    -- second: subtract free space from ALL fixed length elements and set fixed length to
    -- elementLengths
    do
        if dbg then
            print("2. subtract free space from ALL fixed length elements and set fixed length to elementLengths")
            print("pre axisSpace = " .. axisSpace)
        end

        for i, state in ipairs(self.ElementStates) do
            ---@cast state CLibLego.ElementState

            if not ignoredStates[state] then
                local length = state.Length or elementLengths[i].WantedLength

                if length and length ~= "fill" and (length == 0 or length > 1) then
                    axisSpace = axisSpace - length

                    elementLengths[i].Length = length --[[@as number]]
                end
            end
        end

        if dbg then
            print("post axisSpace = " .. axisSpace)
        end
    end

    -- third: layout elements that have percentage of free space
    do
        -- List of all percentage based elements to evenly distribute space between them
        ---@type CLibLego.ElementState[]
        local percentElements = {}

        for i, state in ipairs(self.ElementStates) do
            ---@cast state CLibLego.ElementState

            if not ignoredStates[state] then
                local length = state.Length or elementLengths[i].WantedLength

                if length and length ~= "fill" and (length > 0 and length <= 1) then
                    table.insert(percentElements, state)
                end
            end
        end

        if dbg then
            print("3. layout elements that have percentage of free space: " .. #percentElements)
            print("pre axisSpace = " .. axisSpace)
        end

        -- backup axisSpace because we'll mess with it
        local spaceToWorkWith = axisSpace

        local eachElementSpaceToWorkWith = spaceToWorkWith / #percentElements

        for _, state in ipairs(percentElements) do
            ---@cast state CLibLego.ElementState

            local i = state.Index
            local length = state.Length or elementLengths[i].WantedLength
            local space = math.floor(eachElementSpaceToWorkWith * length)

            elementLengths[i].Length = space

            axisSpace = axisSpace - space
        end

        if dbg then
            print("post axisSpace = " .. axisSpace)
        end
    end

    -- fourth: layout elements that occupying free space
    do
        -- finding all "free space" elements to evenly distribute space between them
        ---@type CLibLego.ElementState[]
        local axisSpaceElements = {}

        for i, state in ipairs(self.ElementStates) do
            ---@cast state CLibLego.ElementState

            if not ignoredStates[state] then
                local length = state.Length or elementLengths[i].WantedLength

                if not length or length == "fill" then
                    table.insert(axisSpaceElements, state)
                end
            end
        end

        if dbg then
            print("4. layout elements that occupies free space count: " .. #axisSpaceElements)
            print("pre axisSpace = " .. axisSpace)
        end

        if
            #axisSpaceElements ~= 0 -- stop NaN
        then
            local eachElementLength = math.floor(axisSpace / #axisSpaceElements)

            for _, state in ipairs(axisSpaceElements) do
                ---@cast state CLibLego.ElementState

                elementLengths[state.Index].Length = eachElementLength
            end

            axisSpace = axisSpace - (eachElementLength * #axisSpaceElements)
        end

        if dbg then
            print("post axisSpace = " .. axisSpace)
        end
    end

    return elementLengths,
        ignoredStates,
        {
            First = {
                Index = firstNonIgnoredStateIndex,
                State = self.ElementStates[firstNonIgnoredStateIndex] --[[@cast -?]],
            },
            Last = {
                Index = lastNonIgnoredStateIndex,
                State = self.ElementStates[lastNonIgnoredStateIndex] --[[@cast -?]],
            },
        }
end

---@private
---@param elementLengths CLibLego.CalcElementLength[]
---@param ignored { [CLibLego.ElementState]: true? }
---@param axisSpace number
---@param crossAxisSpace number
---@param w number
---@param h number
---@param key? CLibLego.ElementKey
---@param ... CLibLego.ElementKey
function PANEL:_LayoutElements(elementLengths, ignored, axisSpace, crossAxisSpace, w, h, key, ...)
    if not key then
        return
    end

    local state = self.ElementStateByKey[key]

    if not ignored[state] then
        self:_LayoutElementByState(nil, state, elementLengths, axisSpace, crossAxisSpace, w, h)
    end

    return self:_LayoutElements(elementLengths, ignored, axisSpace, crossAxisSpace, w, h, ...)
end

---@private
---@param offset number? # If `nil` then it will take it from @state.Offset
---@param state CLibLego.ElementState
---@param elementLengths CLibLego.CalcElementLength[]
---@param axisSpace number? # If `nil` then it will calculate it
---@param crossAxisSpace number? # If `nil` then it will calculate it
---@param w number
---@param h number
---@return number offset
function PANEL:_LayoutElementByState(offset, state, elementLengths, axisSpace, crossAxisSpace, w, h)
    offset = offset or state.LastOffset

    if not axisSpace or not crossAxisSpace then
        local as, cas = self:GetAxisAndCrossAxisSpace()

        axisSpace = axisSpace or as
        crossAxisSpace = crossAxisSpace or cas
    end

    local panel = state.Panel
    local length = elementLengths[state.Index]
    ---@cast length CLibLego.CalcElementLength

    if panel ~= "*space*" then
        ---@cast panel Panel

        local rules = state.Rules
        local padding = rules and rules.Padding or nil
        local pos = rules and rules.Pos or nil

        local newPanelX, newPanelY = 0.0, 0.0

        -- Wanted is what panel wants (`PANEL:GetContentSize`) to size to. We use "Wanted" as
        -- calculations for alignment and final panel size
        local newPanelW, newPanelH, newWantedPanelW, newWantedPanelH = 0.0, 0.0, 0.0, 0.0

        if self.IsRow then
            newPanelX = 0
            newPanelY = offset

            newPanelW = w
            newWantedPanelW = length.WantedCrossLength or w

            newPanelH = length.Length
            newWantedPanelH = length.WantedLength or length.Length
        else -- Column
            newPanelX = offset
            newPanelY = 0

            newPanelW = length.Length
            newWantedPanelW = length.WantedLength or length.Length

            newPanelH = h
            newWantedPanelH = length.WantedCrossLength or h
        end

        if pos then
            local posX = pos.X
            local posY = pos.Y
            local posW = pos.W
            local posH = pos.H
            local alignX = pos.AlignX
            local alignY = pos.AlignY

            -- override wanted panel length based on Pos.W/H

            if posW then
                newWantedPanelW = math.floor(calcLengthOccupation(newPanelW, posW))
            end

            if posH then
                newWantedPanelH = math.floor(calcLengthOccupation(newPanelH, posH))
            end

            if posX then
                if posX == 1 then
                    alignX = alignX or "right"

                    newPanelX = newPanelX + newPanelW
                elseif posX == 0.5 then
                    alignX = alignX or "center"

                    newPanelX = newPanelX + math.floor(newPanelW / 2)
                else
                    -- calculate X based on available space, not wanted panel length. same goes for posY
                    local cx = math.floor(math.abs(calcLengthOccupation(newPanelW, posX)))

                    if posX < 0 then
                        alignX = alignX or "right"

                        newPanelX = newPanelX + newPanelW - cx
                    else
                        newPanelX = newPanelX + cx
                    end
                end
            end

            if posY then
                if posY == 1 then
                    alignY = alignY or "bottom"

                    newPanelY = newPanelY + newPanelH
                elseif posY == 0.5 then
                    alignY = alignY or "center"

                    newPanelY = newPanelY + math.floor(newPanelH / 2)
                else
                    local cy = math.floor(math.abs(calcLengthOccupation(newPanelH, posY)))

                    if posY < 0 then
                        alignY = alignY or "bottom"

                        newPanelY = newPanelY + newPanelH - cy
                    else
                        newPanelY = newPanelY + cy
                    end
                end
            end

            -- align panel position based on panel's wanted size

            if alignX == "center" then
                newPanelX = math.floor(newPanelX - newWantedPanelW / 2)
            elseif alignX == "right" then
                newPanelX = newPanelX - newWantedPanelW
            end

            if alignY == "center" then
                newPanelY = math.floor(newPanelY - newWantedPanelH / 2)
            elseif alignY == "bottom" then
                newPanelY = newPanelY - newWantedPanelH
            end
        end

        if padding then
            local pl, pr, pt, pb

            if type(padding) == "table" then
                pl = padding.Left or padding.X
                pr = padding.Right or padding.X
                pt = padding.Top or padding.Y
                pb = padding.Bottom or padding.Y
            else
                pl = padding
                pr = padding
                pt = padding
                pb = padding
            end

            if pl then
                local occupied = calcLengthOccupation(newPanelW, pl)

                newPanelX = newPanelX + occupied
                newWantedPanelW = newWantedPanelW - occupied
            end

            if pr then
                local occupied = calcLengthOccupation(newPanelW, pr)

                newWantedPanelW = newWantedPanelW - occupied
            end

            if pt then
                local occupied = calcLengthOccupation(newPanelH, pt)

                newPanelY = newPanelY + occupied
                newWantedPanelH = newWantedPanelH - occupied
            end

            if pb then
                local occupied = calcLengthOccupation(newPanelH, pb)

                newWantedPanelH = newWantedPanelH - occupied
            end
        end

        panel:SetPos(newPanelX, newPanelY)
        panel:SetSize(newWantedPanelW, newWantedPanelH)
    end

    state.LastOffset = offset

    offset = offset + length.Length

    if self.PutSpacingAtEnd or self.LastElementState ~= state then
        offset = offset + self.Spacing
    end

    return offset
end

local _freeDebugIndex = 0

---@protected
--- `developer 2` - render hovered and child
--- `developer 3` - render only hovered
--- `developer 4` - render all
function PANEL:PaintOver(w, h)
    local developer = cvars.Number("developer")

    if developer <= 1 then
        return true
    end

    if not self._DebugIndex then
        self._DebugIndex = _freeDebugIndex

        _freeDebugIndex = _freeDebugIndex + 1
    end

    local clr = HSVToColor((self._DebugIndex * 60) % 360, 1, 1)

    surface.SetDrawColor(clr)

    if self.IsRow then
        -- draw arrow from top to bottom

        surface.DrawLine(w * 0.5, h * 0.1, w * 0.5, h * 0.9)
        surface.DrawLine(w * 0.5, h * 0.9, w * 0.3, h * 0.6)
        surface.DrawLine(w * 0.5, h * 0.9, w * 0.7, h * 0.6)
    else -- Column
        -- draw arrow from left to right

        surface.DrawLine(w * 0.1, h * 0.5, w * 0.9, h * 0.5)
        surface.DrawLine(w * 0.9, h * 0.5, w * 0.6, h * 0.3)
        surface.DrawLine(w * 0.9, h * 0.5, w * 0.6, h * 0.7)
    end

    if developer == 2 then
        if not self:IsHovered() and not self:IsChildHovered() then
            return true
        end
    elseif developer == 3 then
        if not self:IsHovered() then
            return true
        end
    end

    surface.SetAlphaMultiplier(0.5)

    surface.SetDrawColor(clr)

    local step = math.max(5, math.max(w, h) / 25)

    for x = -math.max(w, h), math.max(w, h) * 2, step do
        surface.DrawLine(x, 0, 0, x)
    end

    local cw, ch = self:GetContentSize()

    local oState = DisableClipping(true)
    draw.SimpleText(("%dx%d"):format(cw, ch), nil, 0, 0, clr, nil, TEXT_ALIGN_BOTTOM)

    surface.SetDrawColor(clr)
    surface.DrawOutlinedRect(0, 0, cw, ch)
    DisableClipping(oState)

    surface.SetAlphaMultiplier(1)

    return true
end

local isAutoStretching = false

---@protected
function PANEL:PerformLayout(w, h)
    if isAutoStretching then
        return
    end

    local autoStretchAxis = self.AutoStretch == true or self.AutoStretch == "axis" or self.AutoStretch == "both"
    local autoStretchCrossAxis = self.AutoStretch == "cross-axis" or self.AutoStretch == "both"

    local axisSpace, crossAxisSpace = self:GetAxisAndCrossAxisSpace()
    local elementLengths, ignored, firstLast = self:CalcElementsLength(axisSpace, crossAxisSpace)

    if autoStretchCrossAxis then
        local wantedCrossAxisSpace = 0.0

        for i, state in ipairs(self.ElementStates) do
            ---@cast state CLibLego.ElementState

            if not ignored[state] then
                wantedCrossAxisSpace =
                    math.max(wantedCrossAxisSpace, elementLengths[i].WantedCrossLength or elementLengths[i].CrossLength)
            end
        end

        if wantedCrossAxisSpace ~= crossAxisSpace then
            crossAxisSpace = wantedCrossAxisSpace
        end
    end

    self.FirstElementState = firstLast.First and firstLast.First.State or nil
    self.LastElementState = firstLast.Last and firstLast.Last.State or nil

    local offset = self.PutSpacingAtStart and self.Spacing or 0.0

    for i = firstLast.First and firstLast.First.Index or 1, firstLast.Last and firstLast.Last.Index or #self.ElementStates do
        local state = self.ElementStates[i]
        ---@cast state -?

        if not ignored[state] then
            offset = self:_LayoutElementByState(offset, state, elementLengths, axisSpace, crossAxisSpace, w, h)
        end
    end

    if self.AutoStretch then
        isAutoStretching = true

        if self.AutoStretch == "both" then
            if self.IsRow then
                self:SetSize(crossAxisSpace, offset)
            else
                self:SetSize(offset, crossAxisSpace)
            end
        elseif autoStretchAxis then
            if self.IsRow then
                self:SetTall(offset)
            else
                self:SetWide(offset)
            end
        elseif autoStretchCrossAxis then
            if self.IsRow then
                self:SetWide(crossAxisSpace)
            else
                self:SetTall(crossAxisSpace)
            end
        end

        self:InvalidateLayout(true)

        isAutoStretching = false
    end
end

---@private
function PANEL:Init()
    self.ElementStates = {}
    self.ElementStateByKey = {}
end

vgui.Register("CLibLego", PANEL, "EditablePanel")

