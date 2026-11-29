local Pepsi = {}

Pepsi.Version = "1.0.0"
Pepsi.WorkspaceName = "Pepsi Lib"
Pepsi.Width = 560
Pepsi.Height = 300

Pepsi.flags = {}
Pepsi.Flags = Pepsi.flags
Pepsi.elements = {}
Pepsi.registry = {}
Pepsi.objects = {}
Pepsi.signals = {}
Pepsi.colored = {}
Pepsi.globals = {}
Pepsi.windows = {}
Pepsi.files = {}
Pepsi.subs = {}
Pepsi.Subs = Pepsi.subs
Pepsi.unloaded = false

Pepsi.configuration = {
    toggled = true,
    hideKeybind = Enum.KeyCode.RightShift,
    smoothDragging = false,
    easingStyle = Enum.EasingStyle.Quart,
    easingDirection = Enum.EasingDirection.Out,
}

Pepsi.metrics = {
    width = 560,
    height = 300,
    title = 24,
    rail = 90,
    pad = 6,
    gap = 6,
    column = 228,
    row = 20,
    rowgap = 2,
    header = 18,
    scroll = 6,
    popup = 150,
    rowin = 12,
}

Pepsi.colors = {
    main = Color3.fromRGB(255, 39, 39),
    background = Color3.fromRGB(40, 40, 40),
    outerBorder = Color3.fromRGB(15, 15, 15),
    innerBorder = Color3.fromRGB(73, 63, 73),
    topGradient = Color3.fromRGB(35, 35, 35),
    bottomGradient = Color3.fromRGB(29, 29, 29),
    sectionBackground = Color3.fromRGB(35, 34, 34),
    section = Color3.fromRGB(176, 175, 176),
    otherElementText = Color3.fromRGB(129, 127, 129),
    elementText = Color3.fromRGB(147, 145, 147),
    elementBorder = Color3.fromRGB(20, 20, 20),
    selectedOption = Color3.fromRGB(55, 55, 55),
    unselectedOption = Color3.fromRGB(40, 40, 40),
    hoveredOptionTop = Color3.fromRGB(65, 65, 65),
    unhoveredOptionTop = Color3.fromRGB(50, 50, 50),
    hoveredOptionBottom = Color3.fromRGB(45, 45, 45),
    unhoveredOptionBottom = Color3.fromRGB(35, 35, 35),
    tabText = Color3.fromRGB(185, 185, 185),
    shadow = Color3.fromRGB(12, 12, 12),
}

local m = Pepsi.metrics

local function kind(value)
    if type(typeof) == "function" then
        return typeof(value)
    end
    return type(value)
end

local function clamp(value, low, high)
    if high < low then
        high = low
    end
    if value < low then
        return low
    end
    if value > high then
        return high
    end
    return value
end

local function round(value, decimals)
    local factor = 10 ^ (decimals or 0)
    return math.floor(value * factor + 0.5) / factor
end

local function Comma(value)
    local text = tostring(value)
    local out, count = "", 0
    for i = #text, 1, -1 do
        local char = string.sub(text, i, i)
        out = char .. out
        if string.match(char, "%d") then
            count = count + 1
            if count % 3 == 0 and i > 1 then
                out = "," .. out
            end
        end
    end
    return out
end

local function Color3FromHex(hex)
    hex = tostring(hex or "")
    hex = string.gsub(hex, "#", "")
    hex = string.gsub(hex, "%s", "")
    if #hex == 3 then
        hex = string.sub(hex, 1, 1) .. string.sub(hex, 1, 1) .. string.sub(hex, 2, 2) .. string.sub(hex, 2, 2) .. string.sub(hex, 3, 3) .. string.sub(hex, 3, 3)
    end
    if #hex ~= 6 then
        return nil
    end
    local r = tonumber(string.sub(hex, 1, 2), 16)
    local g = tonumber(string.sub(hex, 3, 4), 16)
    local b = tonumber(string.sub(hex, 5, 6), 16)
    if not r or not g or not b then
        return nil
    end
    return Color3.fromRGB(r, g, b)
end

local function Color3ToHex(color)
    local r = clamp(math.floor(color.R * 255 + 0.5), 0, 255)
    local g = clamp(math.floor(color.G * 255 + 0.5), 0, 255)
    local b = clamp(math.floor(color.B * 255 + 0.5), 0, 255)
    return string.format("%02x%02x%02x", r, g, b)
end

local function darkenColor(color, intensity)
    intensity = intensity or 0.5
    return Color3.fromRGB(
        clamp(math.floor(color.R * 255 * intensity + 0.5), 0, 255),
        clamp(math.floor(color.G * 255 * intensity + 0.5), 0, 255),
        clamp(math.floor(color.B * 255 * intensity + 0.5), 0, 255)
    )
end

local function removeSpaces(text)
    return (string.gsub(tostring(text or ""), "%s", ""))
end

local function textToSize(text, size, font)
    local width = #tostring(text or "") * ((size or 12) * 0.52)
    local ok, service = pcall(function()
        return game:GetService("TextService")
    end)
    if ok and service and service.GetTextSize then
        local success, result = pcall(function()
            return service:GetTextSize(tostring(text or ""), size or 12, font or Enum.Font.Gotham, Vector2.new(10000, 100))
        end)
        if success and result then
            width = result.X
        end
    end
    return Vector2.new(math.ceil(width), size or 12)
end

local function sleep(seconds)
    if task and task.wait then
        task.wait(seconds)
    elseif wait then
        wait(seconds)
    end
end

local function spawn(fn)
    if task and task.spawn then
        task.spawn(fn)
    elseif spawn then
        spawn(fn)
    else
        fn()
    end
end

local function new(class, props, parent)
    local object = Instance.new(class)
    for key, value in next, props or {} do
        object[key] = value
    end
    if parent then
        object.Parent = parent
    end
    Pepsi.objects[#Pepsi.objects + 1] = object
    return object
end

local function connect(signal, callback)
    local connection = signal:Connect(callback)
    Pepsi.signals[#Pepsi.signals + 1] = connection
    return connection
end

local function guiParent()
    local ok, result = pcall(function()
        return game:GetService("CoreGui")
    end)
    if ok and result then
        return result
    end
    ok, result = pcall(function()
        return game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
    end)
    if ok and result then
        return result
    end
    ok, result = pcall(function()
        return game:GetService("StarterGui")
    end)
    if ok and result then
        return result
    end
    return nil
end

local function viewport()
    local ok, camera = pcall(function()
        return workspace.CurrentCamera
    end)
    if ok and camera and camera.ViewportSize then
        return camera.ViewportSize
    end
    return Vector2.new(1920, 1080)
end

function Pepsi:SetColor(object, property, key, shade)
    local color = self.colors[key]
    if not color then
        return
    end
    if shade and shade ~= 1 then
        color = darkenColor(color, shade)
    end
    object[property] = color
    self.colored[#self.colored + 1] = { object, property, key, shade }
end

function Pepsi:Solid(props, parent, key, shade)
    local object = new("Frame", props, parent)
    object.BorderSizePixel = 0
    if key then
        self:SetColor(object, "BackgroundColor3", key, shade)
    end
    return object
end

local function updatecolors(tweenTime)
    local tween = nil
    local ok, service = pcall(function()
        return game:GetService("TweenService")
    end)
    if ok and service and tweenTime then
        tween = service
    end
    for index = #Pepsi.colored, 1, -1 do
        local data = Pepsi.colored[index]
        local object = data[1]
        if not object or not object.Parent then
            table.remove(Pepsi.colored, index)
        else
            local color = Pepsi.colors[data[3]]
            if color then
                if data[4] and data[4] ~= 1 then
                    color = darkenColor(color, data[4])
                end
                if tween then
                    local success = pcall(function()
                        tween:Create(object, TweenInfo.new(tweenTime, Pepsi.configuration.easingStyle, Pepsi.configuration.easingDirection), { [data[2]] = color }):Play()
                    end)
                    if not success then
                        object[data[2]] = color
                    end
                else
                    object[data[2]] = color
                end
            end
        end
    end
end

function Pepsi.subs.Wait(seconds)
    sleep(seconds or 0)
    return not Pepsi.unloaded
end

function Pepsi.subs.updatecolors(tweenTime)
    updatecolors(tweenTime)
end

Pepsi.subs.removeSpaces = removeSpaces
Pepsi.subs.Color3ToHex = Color3ToHex
Pepsi.subs.Color3FromHex = Color3FromHex
Pepsi.subs.textToSize = textToSize
Pepsi.subs.darkenColor = darkenColor
Pepsi.subs.Comma = Comma

function Pepsi.subs.Instance_new(class, parent)
    return new(class, nil, parent)
end

local jsonEncode, jsonDecode

do
    local escapes = {
        ['"'] = '\\"',
        ["\\"] = "\\\\",
        ["\b"] = "\\b",
        ["\f"] = "\\f",
        ["\n"] = "\\n",
        ["\r"] = "\\r",
        ["\t"] = "\\t",
    }

    local function encodeString(value)
        return '"' .. string.gsub(value, '[%z\1-\31\\"]', function(char)
            return escapes[char] or string.format("\\u%04x", string.byte(char))
        end) .. '"'
    end

    local function encode(value, stack)
        local valueType = type(value)
        if valueType == "nil" then
            return "null"
        elseif valueType == "boolean" then
            return tostring(value)
        elseif valueType == "number" then
            if value ~= value or value == math.huge or value == -math.huge then
                return "null"
            end
            return string.format("%.14g", value)
        elseif valueType == "string" then
            return encodeString(value)
        elseif valueType == "table" then
            if stack[value] then
                return "null"
            end
            stack[value] = true
            local isArray = true
            local count = 0
            for key in next, value do
                count = count + 1
                if type(key) ~= "number" or key ~= math.floor(key) or key < 1 then
                    isArray = false
                end
            end
            local parts = {}
            if isArray and count > 0 then
                for index = 1, count do
                    parts[index] = encode(value[index], stack)
                end
                stack[value] = nil
                return "[" .. table.concat(parts, ",") .. "]"
            elseif count == 0 then
                stack[value] = nil
                return "{}"
            else
                local keys = {}
                for key in next, value do
                    keys[#keys + 1] = tostring(key)
                end
                table.sort(keys)
                for index = 1, #keys do
                    local key = keys[index]
                    parts[index] = encodeString(key) .. ":" .. encode(value[key], stack)
                end
                stack[value] = nil
                return "{" .. table.concat(parts, ",") .. "}"
            end
        end
        return "null"
    end

    jsonEncode = function(value)
        local ok, result = pcall(function()
            return game:GetService("HttpService"):JSONEncode(value)
        end)
        if ok and type(result) == "string" then
            return result
        end
        return encode(value, {})
    end

    local function decodeFail(text, position, message)
        error(string.format("json error at %d: %s", position, message), 0)
    end

    local function skip(text, position)
        while true do
            local char = string.sub(text, position, position)
            if char == " " or char == "\n" or char == "\r" or char == "\t" then
                position = position + 1
            else
                return position
            end
        end
    end

    local parseValue

    local function parseString(text, position)
        local out = {}
        position = position + 1
        while true do
            local char = string.sub(text, position, position)
            if char == "" then
                decodeFail(text, position, "unterminated string")
            elseif char == '"' then
                return table.concat(out), position + 1
            elseif char == "\\" then
                local nextChar = string.sub(text, position + 1, position + 1)
                local map = { b = "\b", f = "\f", n = "\n", r = "\r", t = "\t", ['"'] = '"', ["\\"] = "\\", ["/"] = "/" }
                if map[nextChar] then
                    out[#out + 1] = map[nextChar]
                    position = position + 2
                elseif nextChar == "u" then
                    local code = tonumber(string.sub(text, position + 2, position + 5), 16) or 63
                    out[#out + 1] = string.char(code % 128)
                    position = position + 6
                else
                    decodeFail(text, position, "bad escape")
                end
            else
                out[#out + 1] = char
                position = position + 1
            end
        end
    end

    local function parseNumber(text, position)
        local start = position
        local char = string.sub(text, position, position)
        if char == "-" then
            position = position + 1
        end
        while true do
            char = string.sub(text, position, position)
            if string.match(char, "[%d%.eE%+%-]") then
                position = position + 1
            else
                break
            end
        end
        local number = tonumber(string.sub(text, start, position - 1))
        if not number then
            decodeFail(text, start, "bad number")
        end
        return number, position
    end

    parseValue = function(text, position)
        position = skip(text, position)
        local char = string.sub(text, position, position)
        if char == "{" then
            local object = {}
            position = skip(text, position + 1)
            if string.sub(text, position, position) == "}" then
                return object, position + 1
            end
            while true do
                position = skip(text, position)
                if string.sub(text, position, position) ~= '"' then
                    decodeFail(text, position, "expected key")
                end
                local key
                key, position = parseString(text, position)
                position = skip(text, position)
                if string.sub(text, position, position) ~= ":" then
                    decodeFail(text, position, "expected colon")
                end
                local value
                value, position = parseValue(text, position + 1)
                object[key] = value
                position = skip(text, position)
                local sep = string.sub(text, position, position)
                if sep == "}" then
                    return object, position + 1
                elseif sep == "," then
                    position = position + 1
                else
                    decodeFail(text, position, "expected , or }")
                end
            end
        elseif char == "[" then
            local array = {}
            local index = 1
            position = skip(text, position + 1)
            if string.sub(text, position, position) == "]" then
                return array, position + 1
            end
            while true do
                local value
                value, position = parseValue(text, position)
                array[index] = value
                index = index + 1
                position = skip(text, position)
                local sep = string.sub(text, position, position)
                if sep == "]" then
                    return array, position + 1
                elseif sep == "," then
                    position = position + 1
                else
                    decodeFail(text, position, "expected , or ]")
                end
            end
        elseif char == '"' then
            return parseString(text, position)
        elseif string.sub(text, position, position + 3) == "true" then
            return true, position + 4
        elseif string.sub(text, position, position + 4) == "false" then
            return false, position + 5
        elseif string.sub(text, position, position + 3) == "null" then
            return nil, position + 4
        elseif char == "" then
            decodeFail(text, position, "unexpected end")
        else
            return parseNumber(text, position)
        end
    end

    jsonDecode = function(text)
        if type(text) ~= "string" or text == "" then
            return nil
        end
        local ok, result = pcall(function()
            return game:GetService("HttpService"):JSONDecode(text)
        end)
        if ok and result ~= nil then
            return result
        end
        local success, value = pcall(function()
            local parsed
            parsed = parseValue(text, 1)
            return parsed
        end)
        if success then
            return value
        end
        return nil
    end
end

function Pepsi.subs.JSONEncode(value)
    return jsonEncode(value)
end

function Pepsi.subs.JSONDecode(text)
    return jsonDecode(text)
end

local function ensureFolder(path)
    if type(makefolder) == "function" then
        pcall(makefolder, path)
    end
    Pepsi.files["dir:" .. path] = true
end

local function fileExists(path)
    if type(isfile) == "function" then
        local ok, result = pcall(isfile, path)
        if ok then
            return result
        end
    end
    return Pepsi.files[path] ~= nil
end

local function readFile(path)
    if type(readfile) == "function" then
        local ok, result = pcall(readfile, path)
        if ok and result then
            return result
        end
    end
    return Pepsi.files[path]
end

local function writeFile(path, data)
    Pepsi.files[path] = data
    if type(writefile) == "function" then
        pcall(writefile, path, data)
    end
end

local function deleteFile(path)
    Pepsi.files[path] = nil
    if type(delfile) == "function" then
        pcall(delfile, path)
    end
end

Pepsi.subs.writeFile = writeFile
Pepsi.subs.readFile = readFile
Pepsi.subs.deleteFile = deleteFile
Pepsi.subs.fileExists = fileExists

function Pepsi:IsGuiValid()
    for index = 1, #self.windows do
        local window = self.windows[index]
        if window.Gui then
            local ok, parent = pcall(function()
                return window.Gui.Parent
            end)
            if ok and parent then
                return true
            end
        end
    end
    return false
end

local Window = {}
Window.__index = Window

local Section

local function popupsBounds(window, x, y, width, height)
    local maxX = window.Width - width - 2
    local maxY = window.Height - height - 2
    return clamp(x, 2, maxX), clamp(y, 2, maxY)
end

function Window:SetPosition(x, y)
    local size = viewport()
    local maxX = math.max(0, size.X - self.Width)
    local maxY = math.max(0, size.Y - self.Height)
    x = clamp(math.floor(x), 0, maxX)
    y = clamp(math.floor(y), 0, maxY)
    self.Position = Vector2.new(x, y)
    if self.Main then
        self.Main.Position = UDim2.fromOffset(x, y)
    end
    return x, y
end

function Window:Show()
    if self.Main then
        self.Main.Visible = true
    end
    self.Visible = true
    self.Library.configuration.toggled = true
end

function Window:Hide()
    if self.Main then
        self.Main.Visible = false
    end
    self.Visible = false
    self.Library.configuration.toggled = false
end

function Window:Visibility(state)
    if state == nil then
        return self.Visible
    end
    if state then
        self:Show()
    else
        self:Hide()
    end
    return self.Visible
end

function Window:Toggle(state)
    if state == nil then
        state = not self.Visible
    end
    self:Visibility(state)
    return self.Visible
end

function Window:GoHome()
    if self.Tabs[1] then
        self.Tabs[1]:Select()
    end
end

function Window:MoveTabSlider(tabObject)
    if not self.TabSlider then
        return
    end
    local target = tabObject and tabObject.Button
    if not target then
        self.TabSlider.Visible = false
        return
    end
    self.TabSlider.Visible = true
    local absolute = target.AbsolutePosition
    local mainAbsolute = self.Main.AbsolutePosition
    if absolute and mainAbsolute then
        self.TabSlider.Position = UDim2.fromOffset(absolute.X - mainAbsolute.X, absolute.Y + target.AbsoluteSize.Y)
        self.TabSlider.Size = UDim2.fromOffset(target.AbsoluteSize.X, 2)
    end
end

function Window:UpdateAll()
    for index = 1, #self.Tabs do
        self.Tabs[index]:UpdateAll()
    end
end

local Tab = {}
Tab.__index = Tab

function Tab:Select()
    for index = 1, #self.Window.Tabs do
        local tab = self.Window.Tabs[index]
        local active = tab == self
        if tab.Page then
            tab.Page.Visible = active
        end
        if tab.Label then
            tab.Label.TextColor3 = self.Window.Library.colors[active and "main" or "tabText"]
        end
        if tab.Button then
            tab.Button.BackgroundColor3 = self.Window.Library.colors[active and "selectedOption" or "unselectedOption"]
        end
    end
    self.Window.ActiveTab = self
    self.Window:MoveTabSlider(self)
end

function Tab:UpdateAll()
    for index = 1, #self.Sections do
        self.Sections[index]:Update()
    end
end

function Tab:CreateSection(options)
    options = options or {}
    local library = self.Window.Library
    local side = tostring(options.Side or "Left")
    side = (string.lower(side) == "right") and "Right" or "Left"
    local column = self.Columns[side]

    local section = setmetatable({
        Library = library,
        Window = self.Window,
        Tab = self,
        Name = options.Name or "Section",
        Side = side,
        Column = column,
        Cursor = column.Cursor,
        Rows = 0,
        Destroyed = false,
    }, Section)

    local frame = new("Frame", {
        Name = "Section",
        BackgroundColor3 = library.colors.sectionBackground,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, column.Cursor),
        Size = UDim2.fromOffset(column.Width, m.header),
        Parent = column.Frame,
    }, column.Frame)
    library:SetColor(frame, "BackgroundColor3", "sectionBackground")

    local line = new("Frame", {
        BackgroundColor3 = library.colors.innerBorder,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromOffset(column.Width, 1),
        Parent = frame,
    }, frame)
    library:SetColor(line, "BackgroundColor3", "innerBorder", 0.8)

    local headline = new("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(8, 3),
        Size = UDim2.fromOffset(column.Width - 16, m.header - 6),
        Font = Enum.Font.Gotham,
        Text = section.Name,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        Parent = frame,
    }, frame)
    library:SetColor(headline, "TextColor3", "section")

    local content = new("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, m.header),
        Size = UDim2.fromOffset(column.Width, 0),
        Parent = frame,
    }, frame)

    section.Frame = frame
    section.Content = content
    section.Headline = headline
    section.Width = column.Width
    section.Cursor = 0

    column.Cursor = column.Cursor + m.header + m.scroll
    column.Sections[#column.Sections + 1] = section
    self.Sections[#self.Sections + 1] = section
    self.Window.Sections[#self.Window.Sections + 1] = section
    section:Update()
    return section
end

Section = {}
Section.__index = Section

function Section:Row(height)
    height = height or m.row
    local row = new("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, self.Cursor),
        Size = UDim2.fromOffset(self.Width, height),
        Parent = self.Content,
    }, self.Content)
    self.Cursor = self.Cursor + height + m.rowgap
    self.Rows = self.Rows + 1
    self:Update()
    return row
end

function Section:Insert(row, height, index)
    local shift = height + m.rowgap
    for _, child in next, self.Content:GetChildren() do
        if child ~= row and child.Position and child.Position.Y.Offset >= row.Position.Y.Offset then
            child.Position = UDim2.fromOffset(0, child.Position.Y.Offset + shift)
        end
    end
    self.Cursor = self.Cursor + shift
    self:Update()
    return row
end

function Section:Update()
    if not self.Frame then
        return
    end
    self.Frame.Size = UDim2.fromOffset(self.Width, m.header + self.Cursor)
    self.Content.Size = UDim2.fromOffset(self.Width, self.Cursor)
    self.Column:Layout()
end

function Section:UpdateAll(...)
    self:Update()
    return self
end

function Section:SetName(name)
    self.Name = tostring(name or self.Name)
    self.Headline.Text = self.Name
    return self.Name
end

local function registerElement(library, element, flag)
    if flag and flag ~= "" then
        library.elements[flag] = element
        if element.Get then
            library.flags[flag] = element:Get()
        end
    end
    library.registry[#library.registry + 1] = element
end

local function fireCallback(element, callback, newValue, oldValue)
    if type(callback) ~= "function" then
        return newValue
    end
    if element.AllowDuplicateCalls == false and newValue == oldValue then
        return newValue
    end
    local ok, err = pcall(callback, newValue, oldValue)
    if not ok then
        if warn then warn("[Pepsi] callback error: " .. tostring(err)) end    end
    return newValue
end

local function newColumn(tab, side, x)
    local library = tab.Window.Library
    local frame = new("ScrollingFrame", {
        Name = side,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(x, 0),
        Size = UDim2.fromOffset(m.column, m.height - m.title - m.pad),
        CanvasSize = UDim2.fromOffset(m.column, 0),
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = library.colors.innerBorder,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ClipsDescendants = true,
        Parent = tab.Page,
    }, tab.Page)
    local column = {
        Side = side,
        Frame = frame,
        Width = m.column,
        Cursor = m.pad,
        Sections = {},
    }
    function column:Layout()
        local offset = m.pad
        for index = 1, #self.Sections do
            local section = self.Sections[index]
            if section.Frame then
                section.Frame.Position = UDim2.fromOffset(0, offset)
                offset = offset + section.Frame.Size.Y.Offset + m.scroll
            end
        end
        self.Cursor = offset
        local view = m.height - m.title - m.pad
        self.Frame.CanvasSize = UDim2.fromOffset(self.Width, math.max(offset, view))
    end

    function column:Refresh()
        self:Layout()
    end
    return column
end

function Pepsi:CreateWindow(options)
    options = options or {}
    local win = setmetatable({}, Window)
    win.Library = self
    win.Name = options.Name or "Pepsi"
    win.Options = options
    win.Width = m.width
    win.Height = m.height
    win.Tabs = {}
    win.Sections = {}
    win.Visible = true
    win.Flags = self.flags

    local parent = guiParent()
    win.Gui = new("ScreenGui", {
        Name = "PepsiGui",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 999,
        ZIndexBehavior = Enum.ZIndexBehavior.Global,
        Parent = parent,
    }, nil)

    local main = new("Frame", {
        Name = "Main",
        BackgroundColor3 = self.colors.outerBorder,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(win.Width, win.Height),
        Parent = win.Gui,
    }, win.Gui)
    self:SetColor(main, "BackgroundColor3", "outerBorder")
    win.Main = main

    local body = new("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(1, 1),
        Size = UDim2.fromOffset(win.Width - 2, win.Height - 2),
        ClipsDescendants = true,
        Parent = main,
    }, main)
    win.Body = body

    local fill = self:Solid({
        BackgroundTransparency = 0,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromOffset(win.Width - 2, win.Height - 2),
        Parent = body,
    }, body, "background")
    win.Background = fill

    local title = new("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromOffset(win.Width - 2, m.title),
        Parent = body,
    }, body)
    win.TitleBar = title
    self:SetColor(new("Frame", {
        BackgroundTransparency = 0,
        Size = UDim2.fromOffset(win.Width - 2, m.title),
        Parent = title,
    }, title), "BackgroundColor3", "topGradient")

    local titleLine = new("Frame", {
        BackgroundTransparency = 0,
        Position = UDim2.fromOffset(0, m.title - 1),
        Size = UDim2.fromOffset(win.Width - 2, 1),
        Parent = title,
    }, title)
    self:SetColor(titleLine, "BackgroundColor3", "elementBorder")

    local titleText = new("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(8, 0),
        Size = UDim2.fromOffset(win.Width - 80, m.title),
        Font = Enum.Font.Gotham,
        Text = win.Name,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = title,
    }, title)
    self:SetColor(titleText, "TextColor3", "section")

    local dots = new("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(win.Width - 62, 0),
        Size = UDim2.fromOffset(40, m.title),
        Font = Enum.Font.Gotham,
        Text = "560 x 300",
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Right,
        Parent = title,
    }, title)
    self:SetColor(dots, "TextColor3", "otherElementText")

    local close = new("TextButton", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(win.Width - 22, 0),
        Size = UDim2.fromOffset(18, m.title),
        Font = Enum.Font.Gotham,
        Text = "x",
        TextSize = 12,
        Parent = title,
    }, title)
    self:SetColor(close, "TextColor3", "elementText")
    connect(close.MouseButton1Click, function()
        win:Hide()
    end)

    local rail = new("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, m.title),
        Size = UDim2.fromOffset(m.rail - 1, win.Height - m.title - 2),
        Parent = body,
    }, body)
    self:SetColor(new("Frame", {
        BackgroundTransparency = 0,
        Size = UDim2.fromOffset(m.rail - 1, win.Height - m.title - 2),
        Parent = rail,
    }, rail), "BackgroundColor3", "bottomGradient", 0.8)
    self:SetColor(new("Frame", {
        BackgroundTransparency = 0,
        Position = UDim2.fromOffset(m.rail - 1, 0),
        Size = UDim2.fromOffset(1, win.Height - m.title - 2),
        Parent = rail,
    }, rail), "BackgroundColor3", "elementBorder")
    win.Rail = rail

    local content = new("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(m.rail, m.title),
        Size = UDim2.fromOffset(win.Width - m.rail - 2, win.Height - m.title - 2),
        ClipsDescendants = true,
        Parent = body,
    }, body)
    win.Content = content

    local overlay = new("Frame", {
        Name = "Overlay",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromOffset(win.Width, win.Height),
        ClipsDescendants = true,
        ZIndex = 50,
        Parent = main,
    }, main)
    win.Overlay = overlay

    win.TabsHolder = new("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromOffset(m.rail - 1, win.Height - m.title - 2),
        Parent = rail,
    }, rail)

    win.TabSlider = new("Frame", {
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromOffset(0, 2),
        ZIndex = 4,
        Parent = main,
    }, main)
    self:SetColor(win.TabSlider, "BackgroundColor3", "main")

    local dragging, dragStart, startPosition = false, nil, nil

    local function dragBounds()
        local size = viewport()
        return math.max(0, size.X - win.Width), math.max(0, size.Y - win.Height)
    end

    connect(title.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = Vector2.new(input.Position.X, input.Position.Y)
            startPosition = win.Position or Vector2.new(main.Position.X.Offset, main.Position.Y.Offset)
        end
    end)

    local inputService
    local ok = pcall(function()
        inputService = game:GetService("UserInputService")
    end)
    if ok and inputService then
        connect(inputService.InputChanged, function(input)
            if not dragging then
                return
            end
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                local position = Vector2.new(input.Position.X, input.Position.Y)
                local delta = position - dragStart
                local maxX, maxY = dragBounds()
                local x = clamp(math.floor(startPosition.X + delta.X), 0, maxX)
                local y = clamp(math.floor(startPosition.Y + delta.Y), 0, maxY)
                win:SetPosition(x, y)
            end
        end)
        connect(inputService.InputEnded, function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)
        connect(inputService.InputBegan, function(input, processed)
            if processed then
                return
            end
            if input.KeyCode == win.Library.configuration.hideKeybind then
                win:Toggle()
            end
        end)
    end

    local size = viewport()
    win.Position = Vector2.new(
        clamp(math.floor(size.X / 2 - win.Width / 2), 0, math.max(0, size.X - win.Width)),
        clamp(math.floor(size.Y / 2 - win.Height / 2), 0, math.max(0, size.Y - win.Height))
    )
    win:SetPosition(win.Position.X, win.Position.Y)

    self.windows[#self.windows + 1] = win
    self.window = win
    self.main = win
    if self.Input then
        self:Input()
    end
    return win
end

function Window:CreateTab(options)
    options = options or {}
    local library = self.Library
    local index = #self.Tabs + 1
    local tab = setmetatable({
        Library = library,
        Window = self,
        Name = options.Name or ("Tab " .. index),
        Image = options.Image,
        Sections = {},
        Index = index,
    }, Tab)

    local y = m.pad + (index - 1) * (m.row + 4)
    local button = new("TextButton", {
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(m.pad, y),
        Size = UDim2.fromOffset(m.rail - m.pad * 2 - 2, m.row),
        Font = Enum.Font.Gotham,
        Text = "",
        TextSize = 11,
        AutoButtonColor = false,
        Parent = self.TabsHolder,
    }, self.TabsHolder)
    library:SetColor(button, "BackgroundColor3", "unselectedOption")

    local label = new("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(6, 0),
        Size = UDim2.fromOffset(m.rail - m.pad * 2 - 16, m.row),
        Font = Enum.Font.Gotham,
        Text = tab.Name,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = button,
    }, button)
    library:SetColor(label, "TextColor3", "tabText")

    local page = new("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromOffset(self.Width - m.rail - 2, self.Height - m.title - 2),
        Visible = false,
        Parent = self.Content,
    }, self.Content)
    tab.Page = page

    local leftX = m.pad
    local rightX = m.pad + m.column + m.gap
    tab.Columns = {
        Left = newColumn(tab, "Left", leftX),
        Right = newColumn(tab, "Right", rightX),
    }

    tab.Button = button
    tab.Label = label
    self.Tabs[index] = tab

    connect(button.MouseButton1Click, function()
        tab:Select()
    end)

    if index == 1 then
        tab:Select()
    end
    return tab
end
local function writeLocation(options, value)
    if options.Location and options.LocationFlag then
        options.Location[options.LocationFlag] = value
    end
end

local function keyName(key)
    if key == nil then
        return "None"
    end
    if type(key) == "string" then
        return key
    end
    local ok, name = pcall(function()
        return key.Name
    end)
    if ok and name then
        return name
    end
    return tostring(key)
end

local function keyFromValue(value, fallback)
    if value == nil then
        return fallback
    end
    if type(value) == "string" then
        local ok, code = pcall(function()
            return Enum.KeyCode[value]
        end)
        if ok and code then
            return code
        end
        return fallback
    end
    return value
end

local function resolveKeyName(element, key)
    local names = element and element.Options and element.Options.KeyNames
    if type(names) == "table" and names[key] then
        return tostring(names[key])
    end
    return keyName(key)
end

local function makeKeybind(library, element, options, onChange)
    local state = keyFromValue(options.Value, nil)
    local bind = {
        Options = options,
        Value = state,
        Flag = options.Flag,
        Mode = options.Mode or "Toggle",
        DynamicTime = options.DynamicTime or 0.65,
    }
    bind.Element = element

    function bind:Get()
        return state
    end

    function bind:Set(newValue, skipCallback)
        local old = state
        state = keyFromValue(newValue, old)
        bind.Value = state
        if options.Flag then
            library.flags[options.Flag] = state
        end
        if onChange then
            onChange(state, old)
        end
        if not skipCallback then
            fireCallback(bind, options.Callback, state, old)
        end
        return state
    end

    if options.Flag then
        library.elements[options.Flag] = bind
        library.flags[options.Flag] = state
    end
    bind.Reset = function()
        return bind:Set(options.Value, true)
    end
    library.keybinds = library.keybinds or {}
    library.keybinds[#library.keybinds + 1] = bind
    return bind
end

local function keybindButton(library, parent, x, text)
    local button = library:Solid({
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(x, 4),
        Size = UDim2.fromOffset(46, 12),
        Visible = true,
        Parent = parent,
    }, parent, "unselectedOption")
    local label = new("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(46, 12),
        Font = Enum.Font.Gotham,
        Text = text,
        TextSize = 9,
        Parent = button,
    }, button)
    library:SetColor(label, "TextColor3", "otherElementText")
    return button, label
end

function Section:AddLabel(options)
    options = options or {}
    local library = self.Library
    local text = options.Text or options.Value or options.Name or "Label"
    local row = self:Row(m.row)
    local label = new("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(8, 0),
        Size = UDim2.fromOffset(self.Width - 16, m.row),
        Font = Enum.Font.Gotham,
        Text = tostring(text),
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        Parent = row,
    }, row)
    library:SetColor(label, "TextColor3", "elementText")

    local element = {
        Options = options,
        Type = "Label",
        Name = tostring(options.Name or text),
        Default = tostring(text),
        Parent = self,
        Instance = label,
        AllowDuplicateCalls = true,
    }

    local state = tostring(text)

    function element:Get()
        return state
    end

    function element:Set(newText, skipCallback)
        local old = state
        state = tostring(newText)
        label.Text = state
        if options.Flag then
            library.flags[options.Flag] = state
        end
        writeLocation(options, state)
        if not skipCallback then
            fireCallback(self, options.Callback, state, old)
        end
        return state
    end

    element.RawSet = element.Set
    element.Update = element.Get
    function element:Reset()
        return self:Set(element.Default, true)
    end

    registerElement(library, element, options.Flag)
    return element
end

function Section:AddToggle(options)
    options = options or {}
    local library = self.Library
    local name = tostring(options.Name or "Toggle")
    local default = options.Value
    if default == nil then
        default = options.Enabled
    end
    default = default and true or false

    local row = self:Row(m.row)
    local hasBind = options.Keybind ~= nil or options.Key ~= nil or options.KeyBind ~= nil
    local textWidth = self.Width - 16 - (hasBind and 54 or 0) - 20
    local label = new("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(8, 0),
        Size = UDim2.fromOffset(textWidth, m.row),
        Font = Enum.Font.Gotham,
        Text = name,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = row,
    }, row)
    library:SetColor(label, "TextColor3", "elementText")

    local boxX = self.Width - 8 - 12
    local border = library:Solid({
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(boxX, 4),
        Size = UDim2.fromOffset(12, 12),
        Parent = row,
    }, row, "elementBorder")
    local fill = library:Solid({
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(1, 1),
        Size = UDim2.fromOffset(10, 10),
        Parent = border,
    }, border, "main")

    local element = {
        Options = options,
        Type = "Toggle",
        Name = name,
        Default = default,
        Parent = self,
        Instance = border,
        Locked = options.Locked and true or false,
        AllowDuplicateCalls = options.AllowDuplicateCalls ~= false,
    }

    local state = default

    local function paint()
        fill.Visible = state
    end

    function element:Get()
        return state
    end

    function element:SetLocked(locked)
        self.Locked = locked and true or false
        label.TextTransparency = self.Locked and 0.5 or 0
        return self.Locked
    end

    function element:Lock()
        return self:SetLocked(true)
    end

    function element:Unlock()
        return self:SetLocked(false)
    end

    function element:SetCondition(condition)
        options.Condition = condition
        return condition
    end

    function element:RawSet(newValue)
        local old = state
        state = newValue and true or false
        paint()
        if options.Flag then
            library.flags[options.Flag] = state
        end
        writeLocation(options, state)
        return state, old
    end

    function element:Set(newValue, skipCallback)
        if self.Locked then
            return state
        end
        newValue = newValue and true or false
        if newValue == state and self.AllowDuplicateCalls == false then
            return state
        end
        if type(options.Condition) == "function" then
            local ok, allowed = pcall(options.Condition, newValue, state)
            if not ok or not allowed then
                return state
            end
        end
        local old = state
        state = newValue
        paint()
        if options.Flag then
            library.flags[options.Flag] = state
        end
        writeLocation(options, state)
        if not skipCallback then
            fireCallback(self, options.Callback, state, old)
        end
        return state
    end

    element.Update = element.Get
    function element:Reset()
        return self:Set(self.Default)
    end

    if hasBind then
        local bindOptions = options.Keybind or options.Key or options.KeyBind
        if type(bindOptions) ~= "table" then
            bindOptions = { Value = bindOptions }
        end
        bindOptions.Value = bindOptions.Value or Enum.KeyCode.F
        local button, buttonLabel = keybindButton(library, row, self.Width - 8 - 12 - 6 - 46, "None")
        element.Keybind = makeKeybind(library, element, bindOptions, function(newKey)
            buttonLabel.Text = newKey and resolveKeyName(element, newKey) or "None"
        end)
        buttonLabel.Text = resolveKeyName(element, element.Keybind:Get())
    end

    registerElement(library, element, options.Flag)
    paint()
    return element
end

function Section:AddButton(options)
    options = options or {}
    local library = self.Library
    local name = tostring(options.Name or "Button")
    local row = self:Row(m.row)
    local button = new("TextButton", {
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(8, 2),
        Size = UDim2.fromOffset(self.Width - 16, m.row - 4),
        Font = Enum.Font.Gotham,
        Text = name,
        TextSize = 10,
        AutoButtonColor = false,
        Parent = row,
    }, row)
    library:SetColor(button, "BackgroundColor3", "unselectedOption")
    library:SetColor(button, "TextColor3", "elementText")

    local element = {
        Options = options,
        Type = "Button",
        Name = name,
        Parent = self,
        Instance = button,
        PressCount = 0,
        Locked = options.Locked and true or false,
        AllowDuplicateCalls = true,
    }

    function element:Get()
        return options.Callback, self.PressCount
    end

    function element:SetText(text)
        self.Name = tostring(text)
        button.Text = self.Name
        return self.Name
    end

    function element:SetCallback(callback)
        options.Callback = callback
        return callback
    end

    function element:SetLocked(locked)
        self.Locked = locked and true or false
        button.TextTransparency = self.Locked and 0.5 or 0
        return self.Locked
    end

    function element:Lock()
        return self:SetLocked(true)
    end

    function element:Unlock()
        return self:SetLocked(false)
    end

    function element:SetCondition(condition)
        options.Condition = condition
        return condition
    end

    function element:Update()
        return self.Name
    end

    function element:RawPress(...)
        if type(options.Callback) == "function" then
            local ok, err = pcall(options.Callback, ...)
            if not ok then
                if warn then warn("[Pepsi] button callback error: " .. tostring(err)) end            end
        end
        return ...
    end

    function element:Press(...)
        if self.Locked then
            return
        end
        if type(options.Condition) == "function" then
            local ok, allowed = pcall(options.Condition, self.PressCount + 1)
            if not ok or not allowed then
                return
            end
        end
        self.PressCount = self.PressCount + 1
        self:RawPress(...)
        return self.PressCount
    end

    function element:Reset()
        self.PressCount = 0
    end

    connect(button.MouseButton1Click, function()
        element:Press()
    end)

    registerElement(library, element, options.Flag)
    return element
end

function Section:AddTextbox(options)
    options = options or {}
    local library = self.Library
    local name = tostring(options.Name or "Textbox")
    local row = self:Row(m.row + 2)

    local box = new("TextBox", {
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(8, 2),
        Size = UDim2.fromOffset(self.Width - 16, m.row - 2),
        Font = options.Font or options.TextFont or Enum.Font.Gotham,
        PlaceholderText = tostring(options.Placeholder or name),
        PlaceholderColor3 = library.colors.otherElementText,
        Text = "",
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        Parent = row,
    }, row)
    library:SetColor(box, "BackgroundColor3", "unselectedOption")
    library:SetColor(box, "TextColor3", "elementText")

    if options.Rich or options.RichText or options.RichTextBox then
        box.RichText = true
    end
    if options.Lines or options.MultiLine then
        box.MultiLine = true
    end
    if options.Scaled or options.TextScaled then
        box.TextScaled = true
    end
    if type(options.CustomProperties) == "table" then
        for key, value in next, options.CustomProperties do
            pcall(function()
                box[key] = value
            end)
        end
    end

    local decimals = options.Decimals or options.Precision or options.Precise
    local element = {
        Options = options,
        Type = "Textbox",
        Name = name,
        Default = options.Value,
        Parent = self,
        Instance = box,
        AllowDuplicateCalls = options.AllowDuplicateCalls ~= false,
    }

    local state = options.Value
    if state == nil then
        state = ""
    end

    local function format(value)
        local text = tostring(value)
        if type(options.PostFormat) == "function" then
            local ok, formatted = pcall(options.PostFormat, text)
            if ok and formatted ~= nil then
                text = tostring(formatted)
            end
        end
        return text
    end

    local function resolve(raw)
        local text = raw
        if type(options.PreFormat) == "function" then
            local ok, formatted = pcall(options.PreFormat, text)
            if ok and formatted ~= nil then
                text = tostring(formatted)
            end
        end
        local number
        if options.Hex then
            local hex = removeSpaces(text)
            hex = string.gsub(hex, "#", "")
            number = tonumber(hex, 16)
        elseif options.Binary then
            number = tonumber(tostring(text), 2)
        else
            local base = options.Base or 10
            number = tonumber(tostring(text), base)
        end
        if not number then
            return nil
        end
        if decimals then
            number = round(number, decimals)
        end
        if options.Min and number < options.Min then
            number = options.Min
        end
        if options.Max and number > options.Max then
            number = options.Max
        end
        return number
    end

    local function paint(value)
        local text = value == nil and "" or format(value)
        box.Text = text
        if options.Type == "number" then
            local parsed = tonumber(text)
            state = parsed or state
        else
            state = text
        end
    end

    function element:Get()
        return state
    end

    function element:RawSet(newValue)
        paint(newValue)
        if options.Flag then
            library.flags[options.Flag] = state
        end
        writeLocation(options, state)
        return state
    end

    function element:Set(newValue, skipCallback)
        local old = state
        if options.Type == "number" then
            local number = resolve(newValue)
            if number == nil then
                return state
            end
            newValue = number
        end
        paint(newValue)
        if old == state then
            return state
        end
        if options.Flag then
            library.flags[options.Flag] = state
        end
        writeLocation(options, state)
        if not skipCallback then
            fireCallback(self, options.Callback, state, old)
        end
        return state
    end

    element.Update = element.Get
    function element:Reset()
        return self:Set(self.Default, true)
    end

    connect(box.FocusLost, function()
        element:Set(box.Text)
    end)

    if options.Value ~= nil then
        paint(options.Value)
    end
    if options.Flag then
        library.flags[options.Flag] = state
    end
    registerElement(library, element, options.Flag)
    return element
end

function Section:AddKeybind(options)
    options = options or {}
    local library = self.Library
    local name = tostring(options.Name or "Keybind")
    local row = self:Row(m.row)
    local label = new("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(8, 0),
        Size = UDim2.fromOffset(self.Width - 70, m.row),
        Font = Enum.Font.Gotham,
        Text = name,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = row,
    }, row)
    library:SetColor(label, "TextColor3", "elementText")

    local button, buttonLabel = keybindButton(library, row, self.Width - 8 - 46, "None")

    local element = {
        Options = options,
        Type = "Keybind",
        Name = name,
        Default = options.Value,
        Parent = self,
        Instance = button,
        AllowDuplicateCalls = options.AllowDuplicateCalls ~= false,
        Listening = false,
    }

    local listening = false
    local bind = makeKeybind(library, element, options, function(newKey, oldKey)
        buttonLabel.Text = newKey and resolveKeyName(element, newKey) or "None"
        fireCallback(element, options.Callback, newKey, oldKey)
    end)
    element.Keybind = bind

    element.OnPress = options.Pressed

    function element:Get()
        return bind:Get()
    end

    function element:Set(newValue, skipCallback)
        return bind:Set(newValue, skipCallback)
    end

    function element:RawSet(newValue)
        return bind:Set(newValue, true)
    end

    element.Update = element.Get
    function element:Reset()
        return bind:Set(element.Default, true)
    end

    connect(button.MouseButton1Click, function()
        listening = not listening
        element.Listening = listening
        buttonLabel.Text = listening and "..." or resolveKeyName(element, bind:Get())
    end)

    element.StopListening = function()
        listening = false
        element.Listening = false
        buttonLabel.Text = resolveKeyName(element, bind:Get())
    end
    element.StartListening = function()
        listening = true
        element.Listening = true
        buttonLabel.Text = "..."
    end
    element.IsListening = function()
        return listening
    end

    buttonLabel.Text = bind:Get() and resolveKeyName(element, bind:Get()) or "None"
    registerElement(library, element, options.Flag)
    return element
end

function Section:AddSlider(options)
    options = options or {}
    local library = self.Library
    local name = tostring(options.Name or "Slider")
    local row = self:Row(m.row + 4)
    local min = tonumber(options.Min or 0) or 0
    local max = tonumber(options.Max or 100) or 100
    if max < min then
        min, max = max, min
    end
    local decimals = options.Decimals or options.Precision or options.Precise
    local default = tonumber(options.Value or min) or min
    default = clamp(default, min, max)
    if decimals then
        default = round(default, decimals)
    end

    local hasTextbox = options.Textbox or options.InputBox or options.CustomInput
    local labelWidth = self.Width - 16 - (hasTextbox and 100 or 50)

    local label = new("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(8, 1),
        Size = UDim2.fromOffset(labelWidth, 14),
        Font = Enum.Font.Gotham,
        Text = name,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = row,
    }, row)
    library:SetColor(label, "TextColor3", "elementText")

    local valueLabel = new("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(self.Width - 8 - (hasTextbox and 94 or 50), 1),
        Size = UDim2.fromOffset(hasTextbox and 46 or 50, 14),
        Font = Enum.Font.Gotham,
        Text = tostring(default),
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Right,
        Parent = row,
    }, row)
    library:SetColor(valueLabel, "TextColor3", "otherElementText")

    local trackY = m.row - 2
    local track = library:Solid({
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(8, trackY),
        Size = UDim2.fromOffset(self.Width - 16, 4),
        Parent = row,
    }, row, "elementBorder")
    local fill = library:Solid({
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromOffset(0, 4),
        Parent = track,
    }, track, "main")
    local knob = library:Solid({
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, -3),
        Size = UDim2.fromOffset(6, 10),
        Parent = fill,
    }, fill, "section")

    local inputBox
    if hasTextbox then
        inputBox = new("TextBox", {
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(self.Width - 8 - 44, 2),
            Size = UDim2.fromOffset(44, 14),
            Font = Enum.Font.Gotham,
            Text = tostring(default),
            TextSize = 9,
            ClearTextOnFocus = false,
            Parent = row,
        }, row)
        library:SetColor(inputBox, "BackgroundColor3", "unselectedOption")
        library:SetColor(inputBox, "TextColor3", "elementText")
    end

    local element = {
        Options = options,
        Type = "Slider",
        Name = name,
        Default = default,
        Parent = self,
        Instance = track,
        AllowDuplicateCalls = options.AllowDuplicateCalls ~= false,
        Min = min,
        Max = max,
    }

    local value = default

    local function format(current)
        local formatted
        if type(options.Format) == "function" then
            local ok, result = pcall(options.Format, current, value)
            if ok and result ~= nil then
                formatted = tostring(result)
            end
        elseif type(options.Format) == "string" then
            formatted = string.format(options.Format, current)
        end
        if not formatted then
            if decimals then
                formatted = tostring(round(current, decimals))
            else
                formatted = tostring(current)
            end
        end
        return formatted
    end

    local function paint()
        local alpha = 0
        if element.Max > element.Min then
            alpha = (value - element.Min) / (element.Max - element.Min)
        end
        alpha = clamp(alpha, 0, 1)
        local width = self.Width - 16
        fill.Size = UDim2.fromOffset(math.floor(width * alpha), 4)
        knob.Position = UDim2.fromOffset(math.max(0, math.floor(width * alpha) - 3), -3)
        valueLabel.Text = format(value)
        if inputBox then
            inputBox.Text = tostring(round(value, decimals or 2))
        end
    end

    function element:Get()
        return value
    end

    function element:RawSet(newValue)
        local old = value
        value = clamp(tonumber(newValue) or old, self.Min, self.Max)
        if decimals then
            value = round(value, decimals)
        end
        paint()
        if options.Flag then
            library.flags[options.Flag] = value
        end
        writeLocation(options, value)
        return value, old
    end

    function element:Set(newValue, skipCallback)
        local old = value
        self:RawSet(newValue)
        if old == value and self.AllowDuplicateCalls == false then
            return value
        end
        if not skipCallback then
            fireCallback(self, options.Callback, value, old)
        end
        return value
    end

    function element:SetConstraints(newMin, newMax)
        self.Min = tonumber(newMin) or self.Min
        self.Max = tonumber(newMax) or self.Max
        if self.Max < self.Min then
            self.Min, self.Max = self.Max, self.Min
        end
        self:Set(value)
        return self.Min, self.Max
    end

    function element:SetMin(newMin)
        return self:SetConstraints(newMin, self.Max)
    end

    function element:SetMax(newMax)
        return self:SetConstraints(self.Min, newMax)
    end

    element.Update = element.Get
    function element:Reset()
        return self:Set(self.Default, true)
    end

    local sliding = false
    local function slide(input)
        local absolute = track.AbsolutePosition
        local width = track.AbsoluteSize.X
        if not absolute or not width or width <= 0 then
            return
        end
        local alpha = clamp((input.Position.X - absolute.X) / width, 0, 1)
        local newValue = self.Min + (self.Max - self.Min) * alpha
        if decimals then
            newValue = round(newValue, decimals)
        end
        element:Set(newValue)
    end

    connect(track.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            sliding = true
            slide(input)
        end
    end)

    if inputBox then
        connect(inputBox.FocusLost, function()
            local number = tonumber(inputBox.Text)
            if number then
                if options.IllegalInput then
                    value = number
                    paint()
                    fireCallback(element, options.Callback, value, value)
                else
                    element:Set(number)
                end
            else
                paint()
            end
        end)
    end

    element.Slide = slide
    element.IsSliding = function()
        return sliding
    end
    element.SetSliding = function(state)
        sliding = state
    end
    paint()
    if options.Flag then
        library.flags[options.Flag] = value
    end
    registerElement(library, element, options.Flag)
    return element
end
local function itemText(item)
    if type(item) == "table" then
        return tostring(item.Text or item.Name or item.Value or item)
    end
    return tostring(item)
end

local function itemValue(item)
    if type(item) == "table" and item.Value ~= nil then
        return item.Value
    end
    return item
end

local function buildList(list, filter, method)
    if type(list) == "function" then
        local ok, result = pcall(list)
        if ok then
            list = result
        else
            list = {}
        end
    end

    local items = {}
    if type(list) == "table" then
        if list.GetEnumItems then
            local ok, enumItems = pcall(function()
                return list:GetEnumItems()
            end)
            if ok and enumItems then
                items = enumItems
            end
        else
            for index = 1, #list do
                items[#items + 1] = list[index]
            end
        end
    elseif list ~= nil and type(list) == "userdata" then
        local args = { list }
        local call
        if type(method) == "string" then
            call = list[method]
            if not call then
                call = list.GetDescendants
            end
        elseif type(method) == "function" then
            call = method
            args = { list }
        elseif type(method) == "table" then
            local name = method[1] or method.Method
            args = method.Args or method.Arguments or method
            call = type(name) == "string" and list[name] or name
        else
            call = list.GetDescendants
        end
        if type(call) == "function" then
            local ok, result = pcall(call, table.unpack and table.unpack(args) or unpack(args))
            if ok and type(result) == "table" then
                items = result
            end
        end
    end

    if type(filter) == "function" then
        local filtered = {}
        for index = 1, #items do
            local ok, allowed = pcall(filter, items[index])
            if ok and allowed then
                filtered[#filtered + 1] = items[index]
            end
        end
        items = filtered
    elseif type(filter) == "string" then
        local pattern = string.lower(filter)
        local filtered = {}
        for index = 1, #items do
            if string.find(string.lower(itemText(items[index])), pattern, 1, true) then
                filtered[#filtered + 1] = items[index]
            end
        end
        items = filtered
    elseif type(filter) == "table" then
        local inverse = filter[0]
        local filtered = {}
        for index = 1, #items do
            local matched = false
            for termIndex = 1, #filter do
                local term = filter[termIndex]
                if term ~= nil then
                    if type(term) == "function" then
                        local ok, allowed = pcall(term, items[index])
                        matched = ok and allowed or false
                    elseif string.find(string.lower(itemText(items[index])), string.lower(tostring(term)), 1, true) then
                        matched = true
                    end
                    if matched then
                        break
                    end
                end
            end
            if inverse then
                matched = not matched
            end
            if matched then
                filtered[#filtered + 1] = items[index]
            end
        end
        items = filtered
    end

    return items
end

local function sortList(items, sort)
    if sort == false or sort == nil then
        return items
    end
    if type(sort) == "function" then
        table.sort(items, sort)
    else
        table.sort(items, function(a, b)
            return string.lower(itemText(a)) < string.lower(itemText(b))
        end)
    end
    return items
end

local function anchorTo(window, anchor, width, height)
    local absolute = anchor.AbsolutePosition
    local anchorSize = anchor.AbsoluteSize
    local mainAbsolute = window.Main.AbsolutePosition
    if not absolute or not mainAbsolute then
        return 2, 2
    end
    local x = absolute.X - mainAbsolute.X
    local y = absolute.Y - mainAbsolute.Y + (anchorSize and anchorSize.Y or m.row) + 2
    width = width or anchorSize and anchorSize.X or 200
    height = height or m.popup
    if y + height > window.Height - 2 then
        y = absolute.Y - mainAbsolute.Y - height - 2
    end
    return popupsBounds(window, x, y, width, height)
end

local Panel

function Window:OpenPanel(anchor, width, height, offsetX)
    self:ClosePanel()
    width = width or ((anchor.AbsoluteSize and anchor.AbsoluteSize.X) or 212)
    height = height or m.popup
    local x, y = anchorTo(self, anchor, width, height)
    if offsetX then
        x = clamp(x + offsetX, 2, self.Width - width - 2)
    end

    local catcher = new("TextButton", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(self.Width, self.Height),
        Text = "",
        AutoButtonColor = false,
        ZIndex = 55,
        Parent = self.Overlay,
    }, self.Overlay)

    local panel = setmetatable({
        Window = self,
        Width = width,
        Height = height,
        X = x,
        Y = y,
    }, Panel)

    local frame = self.Library:Solid({
        BackgroundTransparency = 0,
        BorderSizePixel = 1,
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(width, height),
        ClipsDescendants = true,
        ZIndex = 60,
        Parent = self.Overlay,
    }, self.Overlay, "sectionBackground")
    self.Library:SetColor(frame, "BorderColor3", "elementBorder")

    panel.Frame = frame
    panel.Catcher = catcher
    self.Panel = panel

    connect(catcher.MouseButton1Click, function()
        panel:Close()
    end)
    return panel
end

function Window:ClosePanel()
    if self.Panel then
        if self.Panel.Frame then
            self.Panel.Frame:Destroy()
        end
        if self.Panel.Catcher then
            self.Panel.Catcher:Destroy()
        end
        self.Panel = nil
    end
end

Panel = {}
Panel.__index = Panel

function Panel:Close()
    if self.Closed then
        return
    end
    self.Closed = true
    if self.Frame then
        self.Frame:Destroy()
    end
    if self.Catcher then
        self.Catcher:Destroy()
    end
    if self.Window and self.Window.Panel == self then
        self.Window.Panel = nil
    end
    if self.OnClose then
        self.OnClose()
    end
end

local function hsvToColor(hue, saturation, value)
    hue = (hue or 0) % 1
    saturation = clamp(saturation or 0, 0, 1)
    value = clamp(value or 0, 0, 1)
    local sector = hue * 6
    local index = math.floor(sector)
    local fraction = sector - index
    local p = value * (1 - saturation)
    local q = value * (1 - saturation * fraction)
    local t = value * (1 - saturation * (1 - fraction))
    index = index % 6
    if index == 0 then
        return Color3.new(value, t, p)
    elseif index == 1 then
        return Color3.new(q, value, p)
    elseif index == 2 then
        return Color3.new(p, value, t)
    elseif index == 3 then
        return Color3.new(p, q, value)
    elseif index == 4 then
        return Color3.new(t, p, value)
    end
    return Color3.new(value, p, q)
end

local function colorToHsv(color)
    local r, g, b = color.R, color.G, color.B
    local maximum = math.max(r, g, b)
    local minimum = math.min(r, g, b)
    local delta = maximum - minimum
    local hue = 0
    if delta > 0 then
        if maximum == r then
            hue = ((g - b) / delta) % 6
        elseif maximum == g then
            hue = (b - r) / delta + 2
        else
            hue = (r - g) / delta + 4
        end
        hue = hue / 6
    end
    local saturation = (maximum == 0) and 0 or (delta / maximum)
    return hue, saturation, maximum
end

function Section:AddDropdown(options)
    options = options or {}
    local library = self.Library
    local window = self.Window
    local name = tostring(options.Name or "Dropdown")
    local row = self:Row(m.row)
    local width = self.Width - 16

    local button = new("TextButton", {
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(8, 1),
        Size = UDim2.fromOffset(width, m.row - 2),
        Font = Enum.Font.Gotham,
        Text = "",
        AutoButtonColor = false,
        Parent = row,
    }, row)
    library:SetColor(button, "BackgroundColor3", "unselectedOption")

    local nameLabel = new("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(6, 0),
        Size = UDim2.fromOffset(width - 74, m.row - 2),
        Font = Enum.Font.Gotham,
        Text = name,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = button,
    }, button)
    library:SetColor(nameLabel, "TextColor3", "elementText")

    local valueLabel = new("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(width - 90, 0),
        Size = UDim2.fromOffset(68, m.row - 2),
        Font = Enum.Font.Gotham,
        Text = tostring(options.BlankValue or options.NoValueString or options.Nothing or "None"),
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Right,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = button,
    }, button)
    library:SetColor(valueLabel, "TextColor3", "otherElementText")

    local marker = new("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(width - 20, 0),
        Size = UDim2.fromOffset(16, m.row - 2),
        Font = Enum.Font.Gotham,
        Text = "+",
        TextSize = 11,
        Parent = button,
    }, button)
    library:SetColor(marker, "TextColor3", "elementText")

    local multi = options.Multi or options.Multiple or options.MultiSelect
    local multiLabel = type(multi) == "string" and multi or "Multi"
    local blank = tostring(options.BlankValue or options.NoValueString or options.Nothing or "None")

    local element = {
        Options = options,
        Type = "Dropdown",
        Name = name,
        Parent = self,
        Instance = button,
        AllowDuplicateCalls = options.AllowDuplicateCalls ~= false,
        Multi = multi and true or false,
        Items = {},
        Selected = {},
    }

    local function rawList()
        return buildList(options.List, options.Filter, options.Method)
    end

    local function selectedItems()
        local list = {}
        for value in next, element.Selected do
            list[#list + 1] = value
        end
        return list
    end

    local function displayText()
        if element.Multi then
            local list = selectedItems()
            if #list == 0 then
                return blank
            end
            local texts = {}
            for index = 1, #list do
                texts[index] = itemText(list[index])
            end
            return table.concat(texts, ", ")
        end
        local value = element.Value
        if value == nil then
            return blank
        end
        return itemText(value)
    end

    local function paint()
        valueLabel.Text = displayText()
    end

    element.Value = options.Value
    if element.Multi then
        element.Value = nil
        if type(options.Value) == "table" then
            for index = 1, #options.Value do
                element.Selected[options.Value[index]] = true
            end
        end
    end

    local function commit(newValue, oldValue, called)
        element:Close()
        if options.Flag then
            library.flags[options.Flag] = element:Get()
        end
        writeLocation(options, element:Get())
        if not called then
            fireCallback(element, options.Callback, newValue, oldValue)
        end
    end

    function element:Get()
        if self.Multi then
            return selectedItems()
        end
        return self.Value
    end

    function element:RawSet(newValue)
        local old = self:Get()
        self.Selected = {}
        if self.Multi and type(newValue) == "table" then
            for index = 1, #newValue do
                self.Selected[newValue[index]] = true
            end
        else
            self.Value = newValue
        end
        paint()
        if options.Flag then
            library.flags[options.Flag] = self:Get()
        end
        return self:Get(), old
    end

    function element:Set(newValue, skipCallback)
        local old = self:Get()
        self:RawSet(newValue)
        if not skipCallback then
            fireCallback(self, options.Callback, self:Get(), old)
        end
        return self:Get()
    end

    function element:Reset()
        return self:Set(self.Default, true)
    end

    function element:UpdateList(newList, validate)
        options.List = newList
        self.Items = rawList()
        sortList(self.Items, options.Sort)
        if validate then
            self:Validate()
        end
        if self.Panel then
            self:Close()
            self:Open()
        end
        return self.Items
    end

    function element:Validate(invalidValue)
        local list = self.Items
        if #list == 0 then
            list = rawList()
        end
        local valid = false
        for index = 1, #list do
            if itemValue(list[index]) == self.Value then
                valid = true
                break
            end
        end
        if not valid then
            self:Set(invalidValue or self.Default, true)
        end
        return valid
    end

    function element:Close()
        if self.Panel then
            self.Panel:Close()
            self.Panel = nil
        end
        marker.Text = "+"
    end

    function element:Open()
        local items = rawList()
        sortList(items, options.Sort)
        self.Items = items
        local visibleHeight = math.min(#items * 16 + 4, m.popup)
        if visibleHeight < 20 then
            visibleHeight = 20
        end
        local panel = window:OpenPanel(button, width, visibleHeight)
        panel.OnClose = function()
            marker.Text = "+"
            element.Panel = nil
        end
        self.Panel = panel
        marker.Text = "-"

        local scroller = new("ScrollingFrame", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.fromOffset(width - 2, visibleHeight - 2),
            CanvasSize = UDim2.fromOffset(width - 2, #items * 16 + 4),
            ScrollBarThickness = 2,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            ZIndex = 61,
            Parent = panel.Frame,
        }, panel.Frame)

        local textBox
        if self.Search or options.Search then
            textBox = new("TextBox", {
                BackgroundTransparency = 0,
                BorderSizePixel = 0,
                Position = UDim2.fromOffset(2, 2),
                Size = UDim2.fromOffset(width - 4, 16),
                Font = Enum.Font.Gotham,
                PlaceholderText = "search",
                Text = "",
                TextSize = 9,
                ZIndex = 61,
                Parent = panel.Frame,
            }, panel.Frame)
            library:SetColor(textBox, "BackgroundColor3", "unselectedOption")
            library:SetColor(textBox, "TextColor3", "elementText")
        end

        local listFrame = scroller
        if textBox then
            listFrame.Position = UDim2.fromOffset(0, 20)
            listFrame.Size = UDim2.fromOffset(width - 2, visibleHeight - 22)
        end

        local rows = {}

        local function rebuild(filter)
            for index = 1, #rows do
                rows[index]:Destroy()
            end
            rows = {}
            local shown = items
            if filter and filter ~= "" then
                shown = buildList(items, filter)
            end
            scroller.CanvasSize = UDim2.fromOffset(width - 2, #shown * 16 + 4)
            for index = 1, #shown do
                local item = shown[index]
                local value = itemValue(item)
                local selected = self.Multi and self.Selected[value] or (self.Value == value)
                local itemButton = new("TextButton", {
                    BackgroundTransparency = 0,
                    BorderSizePixel = 0,
                    Position = UDim2.fromOffset(0, (index - 1) * 16),
                    Size = UDim2.fromOffset(width - 4, 16),
                    Font = Enum.Font.Gotham,
                    Text = itemText(item),
                    TextSize = 9,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    AutoButtonColor = false,
                    ZIndex = 61,
                    Parent = listFrame,
                }, listFrame)
                library:SetColor(itemButton, "BackgroundColor3", selected and "selectedOption" or "unselectedOption")
                library:SetColor(itemButton, "TextColor3", selected and "main" or "elementText")
                rows[#rows + 1] = itemButton
                connect(itemButton.MouseButton1Click, function()
                    if self.Multi then
                        local old = selectedItems()
                        if self.Selected[value] then
                            self.Selected[value] = nil
                        else
                            self.Selected[value] = true
                        end
                        paint()
                        if options.Flag then
                            library.flags[options.Flag] = self:Get()
                        end
                        fireCallback(self, options.Callback, self:Get(), old)
                        rebuild(textBox and textBox.Text or nil)
                    else
                        local old = self.Value
                        self.Value = value
                        paint()
                        commit(value, old)
                    end
                end)
            end
        end

        if textBox then
            connect(textBox:GetPropertyChangedSignal("Text"), function()
                rebuild(textBox.Text)
            end)
        end
        rebuild(nil)
    end

    connect(button.MouseButton1Click, function()
        if self.Panel then
            self:Close()
        else
            self:Open()
        end
    end)

    element.Default = options.Value
    paint()
    if options.Flag then
        library.flags[options.Flag] = element:Get()
    end
    registerElement(library, element, options.Flag)
    return element
end

function Section:AddSearchBox(options)
    options = options or {}
    local library = self.Library
    local window = self.Window
    local name = tostring(options.Name or "SearchBox")
    local row = self:Row(m.row + 2)
    local width = self.Width - 16

    local box = new("TextBox", {
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(8, 2),
        Size = UDim2.fromOffset(width, m.row - 2),
        Font = Enum.Font.Gotham,
        PlaceholderText = tostring(options.Placeholder or name),
        Text = "",
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        Parent = row,
    }, row)
    library:SetColor(box, "BackgroundColor3", "unselectedOption")
    library:SetColor(box, "TextColor3", "elementText")

    local element = {
        Options = options,
        Type = "SearchBox",
        Name = name,
        Parent = self,
        Instance = box,
        AllowDuplicateCalls = options.AllowDuplicateCalls ~= false,
    }

    element.Value = options.Value
    element.Default = options.Value

    local function commit(value, old)
        element.Value = value
        box.Text = itemText(value)
        if options.Flag then
            library.flags[options.Flag] = value
        end
        writeLocation(options, value)
        if element.Panel then
            element.Panel:Close()
        end
        fireCallback(element, options.Callback, value, old)
        return value
    end

    element.Get = function(self)
        return self.Value
    end
    element.RawSet = function(self, value)
        local old = self.Value
        self.Value = value
        box.Text = itemText(value)
        if options.Flag then
            library.flags[options.Flag] = value
        end
        return value, old
    end
    element.Set = function(self, value, skipCallback)
        local old = self.Value
        if not skipCallback then
            return commit(value, old)
        end
        element.RawSet(self, value)
        return value
    end
    element.Update = element.Get
    element.Reset = function(self)
        return element.Set(self, self.Default, true)
    end

    element.UpdateList = function(self, list, validate)
        options.List = list
        if validate then
            self:Validate()
        end
        return buildList(options.List, options.Filter, options.Method)
    end

    element.Validate = function(self, invalidValue)
        local items = buildList(options.List, options.Filter, options.Method)
        for index = 1, #items do
            if itemValue(items[index]) == self.Value then
                return true
            end
        end
        self:Set(invalidValue or self.Default, true)
        return false
    end

    local function search()
        local items = buildList(options.List, options.Filter, options.Method)
        sortList(items, options.Sort)
        local text = box.Text or ""
        if text ~= "" then
            items = buildList(items, text)
        end
        local shown = {}
        for index = 1, math.min(#items, 8) do
            shown[#shown + 1] = items[index]
        end
        if element.Panel then
            element.Panel:Close()
            element.Panel = nil
        end
        if box:IsFocused() and #shown > 0 then
            local height = #shown * 16 + 4
            local panel = window:OpenPanel(box, width, height)
            element.Panel = panel
            panel.OnClose = function()
                element.Panel = nil
            end
            for index = 1, #shown do
                local item = shown[index]
                local itemButton = new("TextButton", {
                    BackgroundTransparency = 0,
                    BorderSizePixel = 0,
                    Position = UDim2.fromOffset(0, (index - 1) * 16),
                    Size = UDim2.fromOffset(width - 4, 16),
                    Font = Enum.Font.Gotham,
                    Text = itemText(item),
                    TextSize = 9,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    AutoButtonColor = false,
                    ZIndex = 61,
                    Parent = panel.Frame,
                }, panel.Frame)
                library:SetColor(itemButton, "BackgroundColor3", "unselectedOption")
                library:SetColor(itemButton, "TextColor3", "elementText")
                connect(itemButton.MouseButton1Click, function()
                    commit(itemValue(item), element.Value)
                end)
            end
        end
    end

    connect(box:GetPropertyChangedSignal("Text"), search)
    connect(box.FocusLost, function(enterPressed)
        if enterPressed then
            local items = buildList(options.List, options.Filter, options.Method)
            if #items > 0 then
                commit(itemValue(items[1]), element.Value)
            end
        end
    end)

    registerElement(library, element, options.Flag)
    return element
end

function Section:AddColorpicker(options)
    options = options or {}
    local library = self.Library
    local window = self.Window
    local name = tostring(options.Name or "Colorpicker")
    local row = self:Row(m.row)
    local width = self.Width - 16

    local button = new("TextButton", {
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(8, 1),
        Size = UDim2.fromOffset(width, m.row - 2),
        Font = Enum.Font.Gotham,
        Text = "",
        AutoButtonColor = false,
        Parent = row,
    }, row)
    library:SetColor(button, "BackgroundColor3", "unselectedOption")

    local label = new("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(6, 0),
        Size = UDim2.fromOffset(width - 34, m.row - 2),
        Font = Enum.Font.Gotham,
        Text = name,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = button,
    }, button)
    library:SetColor(label, "TextColor3", "elementText")

    local swatch = new("Frame", {
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(width - 24, 3),
        Size = UDim2.fromOffset(18, m.row - 8),
        Parent = button,
    }, button)

    local element = {
        Options = options,
        Type = "Colorpicker",
        Name = name,
        Parent = self,
        Instance = button,
        AllowDuplicateCalls = options.AllowDuplicateCalls ~= false,
        Rainbow = options.Rainbow and true or false,
        Random = options.Random and true or false,
    }

    local hue, saturation, value = 0, 1, 1
    local state = options.Value
    if type(state) ~= "string" then
        state = state or Color3.fromRGB(255, 39, 39)
        hue, saturation, value = colorToHsv(state)
    elseif state == "rainbow" then
        element.Rainbow = true
        state = Color3.new(1, 0, 0)
    elseif state == "random" then
        element.Random = true
        state = Color3.new(1, 0, 0)
    else
        state = Color3FromHex(state) or Color3.fromRGB(255, 39, 39)
        hue, saturation, value = colorToHsv(state)
    end

    local function paint()
        swatch.BackgroundColor3 = state
    end

    local function apply(newColor, skipCallback)
        local old = state
        state = newColor
        paint()
        if options.Flag then
            library.flags[options.Flag] = state
        end
        if not skipCallback then
            fireCallback(element, options.Callback, state, old)
        end
        return state
    end

    function element:Get()
        return state
    end

    function element:Set(newValue, skipCallback)
        if type(newValue) == "string" then
            newValue = Color3FromHex(newValue) or state
        end
        hue, saturation, value = colorToHsv(newValue)
        return apply(newValue, skipCallback)
    end

    function element:RawSet(newValue)
        return self:Set(newValue, true)
    end

    element.Update = element.Get
    function element:Reset()
        return self:Set(element.Default, true)
    end

    function element:SetRainbow(mode)
        self.Rainbow = mode and true or false
        if self.Rainbow then
            self:StartRainbow()
        end
        return self.Rainbow
    end

    function element:StartRainbow()
        if self.RainbowThread then
            return
        end
        self.RainbowThread = true
        spawn(function()
            while self.RainbowThread and not library.unloaded do
                hue = (hue + 0.005) % 1
                local color = hsvToColor(hue, saturation, value)
                apply(color)
                sleep(0.05)
            end
            self.RainbowThread = nil
        end)
    end

    function element:StopRainbow()
        self.RainbowThread = nil
        return self.Rainbow
    end

    function element:Open()
        local panel = window:OpenPanel(button, 208, 128)
        self.Panel = panel
        panel.OnClose = function()
            self.Panel = nil
        end

        local square = library:Solid({
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(6, 6),
            Size = UDim2.fromOffset(120, 92),
            ZIndex = 61,
            Parent = panel.Frame,
        }, panel.Frame, "section")

        local saturationLayer = library:Solid({
            BorderSizePixel = 0,
            Size = UDim2.fromOffset(120, 92),
            BackgroundColor3 = Color3.new(1, 1, 1),
            ZIndex = 62,
            Parent = square,
        }, square)
        saturationLayer.BackgroundTransparency = 0

        local valueLayer = library:Solid({
            BorderSizePixel = 0,
            Size = UDim2.fromOffset(120, 92),
            ZIndex = 63,
            Parent = square,
        }, square, "outerBorder")
        valueLayer.BackgroundTransparency = 0

        local hueBar = library:Solid({
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(132, 6),
            Size = UDim2.fromOffset(14, 92),
            ZIndex = 61,
            Parent = panel.Frame,
        }, panel.Frame, "unselectedOption")
        local hueKnob = library:Solid({
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(0, 0),
            Size = UDim2.fromOffset(14, 3),
            ZIndex = 63,
            Parent = hueBar,
        }, hueBar, "section")

        local preview = library:Solid({
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(154, 6),
            Size = UDim2.fromOffset(48, 30),
            ZIndex = 61,
            Parent = panel.Frame,
        }, panel.Frame, "main")
        preview.BackgroundColor3 = state

        local hex = new("TextBox", {
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(154, 42),
            Size = UDim2.fromOffset(48, 16),
            Font = Enum.Font.Gotham,
            Text = Color3ToHex(state),
            TextSize = 9,
            ClearTextOnFocus = false,
            ZIndex = 61,
            Parent = panel.Frame,
        }, panel.Frame)
        library:SetColor(hex, "BackgroundColor3", "unselectedOption")
        library:SetColor(hex, "TextColor3", "elementText")

        local rainbowButton = new("TextButton", {
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(154, 64),
            Size = UDim2.fromOffset(48, 16),
            Font = Enum.Font.Gotham,
            Text = element.Rainbow and "rainbow on" or "rainbow",
            TextSize = 8,
            AutoButtonColor = false,
            ZIndex = 61,
            Parent = panel.Frame,
        }, panel.Frame)
        library:SetColor(rainbowButton, "BackgroundColor3", "unselectedOption")
        library:SetColor(rainbowButton, "TextColor3", "otherElementText")

        local function refresh()
            local base = hsvToColor(hue, 1, 1)
            saturationLayer.BackgroundColor3 = base
            valueLayer.BackgroundColor3 = Color3.new(0, 0, 0)
            valueLayer.BackgroundTransparency = 1 - value
            hueKnob.Position = UDim2.fromOffset(0, math.floor(89 * hue))
            preview.BackgroundColor3 = state
            hex.Text = Color3ToHex(state)
        end

        local function updateFromSquare(input)
            local absolute = square.AbsolutePosition
            local size = square.AbsoluteSize
            if not absolute or not size or size.X <= 0 then
                return
            end
            saturation = clamp((input.Position.X - absolute.X) / size.X, 0, 1)
            value = 1 - clamp((input.Position.Y - absolute.Y) / size.Y, 0, 1)
            local color = hsvToColor(hue, saturation, value)
            apply(color)
            refresh()
        end

        local function updateFromHue(input)
            local absolute = hueBar.AbsolutePosition
            local size = hueBar.AbsoluteSize
            if not absolute or not size or size.Y <= 0 then
                return
            end
            hue = clamp((input.Position.Y - absolute.Y) / size.Y, 0, 1)
            local color = hsvToColor(hue, saturation, value)
            apply(color)
            refresh()
        end

        local draggingSquare, draggingHue = false, false

        connect(square.InputBegan, function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                draggingSquare = true
                updateFromSquare(input)
            end
        end)
        connect(hueBar.InputBegan, function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                draggingHue = true
                updateFromHue(input)
            end
        end)

        local inputService = game:GetService("UserInputService")
        connect(inputService.InputChanged, function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                if draggingSquare then
                    updateFromSquare(input)
                elseif draggingHue then
                    updateFromHue(input)
                end
            end
        end)
        connect(inputService.InputEnded, function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                draggingSquare, draggingHue = false, false
            end
        end)

        connect(hex.FocusLost, function()
            local color = Color3FromHex(hex.Text)
            if color then
                hue, saturation, value = colorToHsv(color)
                apply(color)
                refresh()
            else
                refresh()
            end
        end)

        connect(rainbowButton.MouseButton1Click, function()
            element.Rainbow = not element.Rainbow
            rainbowButton.Text = element.Rainbow and "rainbow on" or "rainbow"
            if element.Rainbow then
                element:StartRainbow()
            else
                element:StopRainbow()
            end
        end)

        refresh()
    end

    connect(button.MouseButton1Click, function()
        if self.Panel then
            self.Panel:Close()
        else
            self:Open()
        end
    end)

    element.Default = state
    paint()
    if element.Rainbow then
        element:StartRainbow()
    end
    if options.Flag then
        library.flags[options.Flag] = state
    end
    registerElement(library, element, options.Flag)
    return element
end

function Section:AddPersistence(options)
    options = options or {}
    local library = self.Library
    local name = tostring(options.Name or "Persistence")
    local row = self:Row(m.row)
    local width = self.Width - 16

    local label = new("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(8, 0),
        Size = UDim2.fromOffset(70, m.row),
        Font = Enum.Font.Gotham,
        Text = name,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = row,
    }, row)
    library:SetColor(label, "TextColor3", "elementText")

    local fileBox = new("TextBox", {
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(76, 2),
        Size = UDim2.fromOffset(56, m.row - 4),
        Font = Enum.Font.Gotham,
        Text = tostring(options.Value or options.Name or "config"),
        TextSize = 9,
        ClearTextOnFocus = false,
        Parent = row,
    }, row)
    library:SetColor(fileBox, "BackgroundColor3", "unselectedOption")
    library:SetColor(fileBox, "TextColor3", "elementText")

    local function smallButton(text, x, callback)
        local button = new("TextButton", {
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(x, 2),
            Size = UDim2.fromOffset(28, m.row - 4),
            Font = Enum.Font.Gotham,
            Text = text,
            TextSize = 8,
            AutoButtonColor = false,
            Parent = row,
        }, row)
        library:SetColor(button, "BackgroundColor3", "unselectedOption")
        library:SetColor(button, "TextColor3", "otherElementText")
        connect(button.MouseButton1Click, callback)
        return button
    end

    smallButton("save", 136, function()
        library:SaveFile(fileBox.Text)
    end)
    smallButton("load", 166, function()
        library:LoadFile(fileBox.Text)
    end)
    smallButton("del", 196, function()
        library:DeleteFile(fileBox.Text)
    end)

    local element = {
        Options = options,
        Type = "Persistence",
        Name = name,
        Parent = self,
        Instance = row,
        AllowDuplicateCalls = options.AllowDuplicateCalls ~= false,
        Workspace = options.Workspace or "Configs",
        Suffix = options.Suffix or "Mods",
        Default = options.Value,
    }

    local current = fileBox.Text

    function element:Get()
        return current
    end

    function element:Set(newName, skipCallback)
        local old = current
        current = tostring(newName or current)
        fileBox.Text = current
        if options.Flag then
            library.flags[options.Flag] = current
        end
        writeLocation(options, current)
        if not skipCallback then
            fireCallback(self, options.Callback, current, old)
        end
        return current
    end

    function element:RawSet(newName)
        return self:Set(newName, true)
    end

    element.Update = element.Get
    function element:Reset()
        return self:Set(element.Default, true)
    end

    function element:SaveFile(fileName)
        return library:SaveFile(fileName or current, self.Workspace, self.Suffix)
    end

    function element:LoadFile(fileName)
        return library:LoadFile(fileName or current, self.Workspace, self.Suffix)
    end

    function element:LoadJSON(text)
        return library:LoadJSON(text)
    end

    function element:LoadFileRaw(fileName)
        return library:LoadFileRaw(fileName or current, self.Workspace, self.Suffix)
    end

    function element:LoadJSONRaw(text)
        return library:LoadJSONRaw(text)
    end

    function element:GetJSON(callback)
        return library:GetJSON(callback)
    end

    registerElement(library, element, options.Flag)
    return element
end
function Window:CreateDesigner(options)
    options = options or {}
    local library = self.Library
    if self.Designer then
        return self.Designer
    end

    local tab = self:CreateTab({ Name = "Designer" })
    local section = tab:CreateSection({ Name = "Theme", Side = "Left" })
    local info = tab:CreateSection({ Name = "Library", Side = "Right" })

    info:AddLabel({ Text = "Pepsi " .. library.Version })
    info:AddLabel({ Text = options.Info or "560 x 300" })
    if options.Credit ~= false then
        info:AddLabel({ Text = "Pepsi UI, reworked" })
    end
    info:AddButton({ Name = "Reset theme", Callback = function()
        for key, value in next, library.defaultColors do
            library.colors[key] = value
        end
        updatecolors(0.15)
    end })

    local designer = {
        Options = options,
        Parent = self,
        Name = "Designer",
        Type = "Designer",
        Instance = tab.Page,
        Background = nil,
        BackgroundVisible = false,
    }

    function designer:SetBackground(asset, transparency, visible)
        if type(asset) == "boolean" then
            designer.BackgroundVisible = asset
        elseif type(asset) == "number" and transparency == nil then
            transparency = asset
        end
        if type(transparency) == "boolean" then
            designer.BackgroundVisible = transparency
        end
        if type(visible) ~= "nil" then
            designer.BackgroundVisible = visible and true or false
        end
        if type(asset) == "string" or type(asset) == "number" then
            local image = tostring(asset)
            if not string.find(image, "://", 1, true) then
                image = "rbxassetid://" .. image
            end
            designer.BackgroundImage = image
        end
        if not designer.Background and designer.BackgroundImage then
            designer.Background = new("ImageLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(0, m.title),
                Size = UDim2.fromOffset(self.Width - 2, self.Height - m.title - 2),
                ZIndex = 0,
                Parent = self.Body,
            }, self.Body)
        end
        if designer.Background then
            if designer.BackgroundImage then
                designer.Background.Image = designer.BackgroundImage
            end
            if transparency then
                if transparency > 1 then
                    transparency = transparency / 100
                end
                designer.Background.ImageTransparency = clamp(transparency, 0, 1)
            end
            designer.Background.Visible = designer.BackgroundVisible
        end
        return designer.BackgroundVisible
    end

    local sorted = {}
    for key in next, library.colors do
        sorted[#sorted + 1] = key
    end
    table.sort(sorted)

    for index = 1, #sorted do
        local key = sorted[index]
        local picker = section:AddColorpicker({
            Name = key,
            Value = library.colors[key],
            Callback = function(color)
                library.colors[key] = color
                updatecolors(0.1)
            end,
        })
        picker.Options.Flag = nil
        designer[key] = picker
    end

    self.Designer = designer
    library.designer = designer
    return designer
end

function Pepsi:Notify(data, ...)
    data = data or {}
    if type(data) == "string" then
        data = { Title = data, Text = ... }
    end
    local title = tostring(data.Title or data.Name or "Notification")
    local text = tostring(data.Text or data.Description or data.Content or "")
    local duration = tonumber(data.Duration or data.Time or data.Length or 3) or 3

    local gui = self.notifyGui
    if not gui then
        gui = new("ScreenGui", {
            Name = "PepsiNotifications",
            ResetOnSpawn = false,
            IgnoreGuiInset = true,
            DisplayOrder = 1000,
            Parent = guiParent(),
        }, nil)
        self.notifyGui = gui
    end

    local list = self.notifications or {}
    self.notifications = list

    local height = 40
    local frame = new("Frame", {
        BackgroundColor3 = self.colors.sectionBackground,
        BorderSizePixel = 1,
        Size = UDim2.fromOffset(220, height),
        Position = UDim2.new(1, -230, 1, -10 - height * (#list + 1) - 4 * #list),
        Parent = gui,
    }, gui)
    self:SetColor(frame, "BackgroundColor3", "sectionBackground")
    self:SetColor(frame, "BorderColor3", "elementBorder")

    local accent = self:Solid({
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(3, height - 2),
        Position = UDim2.fromOffset(0, 0),
        Parent = frame,
    }, frame, "main")

    local titleLabel = new("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(10, 4),
        Size = UDim2.fromOffset(200, 13),
        Font = Enum.Font.Gotham,
        Text = title,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = frame,
    }, frame)
    self:SetColor(titleLabel, "TextColor3", "section")

    local textLabel = new("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(10, 18),
        Size = UDim2.fromOffset(200, 16),
        Font = Enum.Font.Gotham,
        Text = text,
        TextSize = 10,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = frame,
    }, frame)
    self:SetColor(textLabel, "TextColor3", "elementText")

    local notification = {
        Options = data,
        Frame = frame,
        Title = title,
        Text = text,
        Duration = duration,
        Visible = true,
    }

    local index = #list + 1
    list[index] = notification

    function notification:SetText(newText)
        self.Text = tostring(newText)
        textLabel.Text = self.Text
        return self.Text
    end

    function notification:Hide()
        if self.Frame then
            self.Frame.Visible = false
        end
        self.Visible = false
    end

    function notification:Show()
        if self.Frame then
            self.Frame.Visible = true
        end
        self.Visible = true
    end

    function notification:SetVisible(state)
        if state then
            self:Show()
        else
            self:Hide()
        end
        return self.Visible
    end

    function notification:AddTime(extension)
        self.Duration = self.Duration + (tonumber(extension) or 0)
        return self.Duration
    end

    function notification:Remove()
        if self.Frame then
            self.Frame:Destroy()
            self.Frame = nil
        end
        for position = #list, 1, -1 do
            if list[position] == self then
                table.remove(list, position)
            end
        end
    end

    spawn(function()
        local total = 0
        while total < duration and not self.unloaded do
            sleep(0.1)
            total = total + 0.1
            if not frame or not frame.Parent then
                break
            end
            if notification.Visible then
                total = 0
                duration = notification.Duration
                break
            end
        end
        if frame and frame.Parent then
            notification:Remove()
        end
    end)

    return notification
end

function Pepsi:Prompt(data, ...)
    data = data or {}
    if type(data) == "string" then
        data = { Title = data, Options = { ... } }
    end
    local title = tostring(data.Title or data.Name or "Select")
    local options = data.Options or data.List or data.Values or {}
    local multi = data.Multi and true or false
    local callback = data.Callback

    local window = self.window or self.windows[1]
    local parent = window and window.Overlay or self.notifyGui
    if not parent then
        return nil
    end

    local width, height = 300, 210
    local area
    if window and parent == window.Overlay then
        area = Vector2.new(window.Width, window.Height)
    else
        area = viewport()
    end
    local x = clamp(math.floor(area.X / 2 - width / 2), 0, math.max(0, area.X - width))
    local y = clamp(math.floor(area.Y / 2 - height / 2), 0, math.max(0, area.Y - height))

    local catcher = new("TextButton", {
        BackgroundTransparency = 0.4,
        BackgroundColor3 = Color3.new(0, 0, 0),
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 1, 0),
        Text = "",
        AutoButtonColor = false,
        ZIndex = 70,
        Parent = parent,
    }, parent)

    local frame = self:Solid({
        BorderSizePixel = 1,
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(width, height),
        ZIndex = 71,
        Parent = parent,
    }, parent, "sectionBackground")
    self:SetColor(frame, "BorderColor3", "elementBorder")

    local titleLabel = new("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(10, 6),
        Size = UDim2.fromOffset(width - 20, 18),
        Font = Enum.Font.Gotham,
        Text = title,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 72,
        Parent = frame,
    }, frame)
    self:SetColor(titleLabel, "TextColor3", "section")

    local close = new("TextButton", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(width - 26, 6),
        Size = UDim2.fromOffset(18, 16),
        Font = Enum.Font.Gotham,
        Text = "x",
        TextSize = 11,
        AutoButtonColor = false,
        ZIndex = 72,
        Parent = frame,
    }, frame)
    self:SetColor(close, "TextColor3", "elementText")

    local search = new("TextBox", {
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(10, 26),
        Size = UDim2.fromOffset(width - 20, 16),
        Font = Enum.Font.Gotham,
        PlaceholderText = "search",
        Text = "",
        TextSize = 10,
        ClearTextOnFocus = false,
        ZIndex = 72,
        Parent = frame,
    }, frame)
    self:SetColor(search, "BackgroundColor3", "unselectedOption")
    self:SetColor(search, "TextColor3", "elementText")

    local scroller = new("ScrollingFrame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(10, 46),
        Size = UDim2.fromOffset(width - 20, height - 82),
        CanvasSize = UDim2.fromOffset(width - 22, #options * 18),
        ScrollBarThickness = 2,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ZIndex = 72,
        Parent = frame,
    }, frame)

    local selected = {}
    local rows = {}

    local prompt = {
        Options = data,
        Frame = frame,
        Catcher = catcher,
        Name = title,
        Type = "Prompt",
        Selected = selected,
    }

    local function finish(value, index)
        if type(callback) == "function" then
            pcall(callback, value, index)
        end
    end

    local function closePrompt()
        if prompt.Closed then
            return
        end
        prompt.Closed = true
        catcher:Destroy()
        frame:Destroy()
    end

    function prompt:Close()
        closePrompt()
    end

    function prompt:PressAll()
        for index = 1, #options do
            finish(itemValue(options[index]), index)
        end
    end

    function prompt:ReOrder(sortFunction)
        table.sort(options, sortFunction)
        return options
    end

    local function rebuild(filter)
        for index = #rows, 1, -1 do
            rows[index]:Destroy()
            table.remove(rows, index)
        end
        local shown = {}
        for index = 1, #options do
            local item = options[index]
            if not filter or filter == "" or string.find(string.lower(itemText(item)), string.lower(filter), 1, true) then
                shown[#shown + 1] = item
            end
        end
        scroller.CanvasSize = UDim2.fromOffset(width - 22, #shown * 18 + 2)
        for index = 1, #shown do
            local item = shown[index]
            local value = itemValue(item)
            local button = new("TextButton", {
                BackgroundTransparency = 0,
                BorderSizePixel = 0,
                Position = UDim2.fromOffset(0, (index - 1) * 18),
                Size = UDim2.fromOffset(width - 24, 18),
                Font = Enum.Font.Gotham,
                Text = itemText(item),
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Left,
                AutoButtonColor = false,
                ZIndex = 72,
                Parent = scroller,
            }, scroller)
            self:SetColor(button, "BackgroundColor3", selected[value] and "selectedOption" or "unselectedOption")
            self:SetColor(button, "TextColor3", selected[value] and "main" or "elementText")
            rows[#rows + 1] = button
            connect(button.MouseButton1Click, function()
                if multi then
                    selected[value] = not selected[value] or nil
                    rebuild(search.Text)
                    finish(value, index)
                else
                    closePrompt()
                    finish(value, index)
                end
            end)
        end
    end

    connect(search:GetPropertyChangedSignal("Text"), function()
        rebuild(search.Text)
    end)
    connect(close.MouseButton1Click, closePrompt)
    connect(catcher.MouseButton1Click, closePrompt)
    rebuild("")

    return prompt
end

local function encodeValue(value)
    if type(value) == "userdata" then
        local okColor, hex = pcall(Color3ToHex, value)
        if okColor and hex then
            return "#" .. hex
        end
        local ok, name = pcall(function()
            return value.Name
        end)
        if ok and name then
            return "Enum." .. tostring(name)
        end
    elseif type(value) == "table" then
        if value.R and value.G and value.B then
            return "#" .. Color3ToHex(value)
        end
        if value.Name and value.EnumType then
            return "Enum." .. tostring(value.Name)
        end
    end
    return value
end

local function decodeValue(value)
    if type(value) == "string" then
        if string.sub(value, 1, 5) == "Enum." then
            local name = string.sub(value, 6)
            local ok, code = pcall(function()
                return Enum.KeyCode[name]
            end)
            if ok and code then
                return code
            end
        elseif string.sub(value, 1, 1) == "#" then
            local color = Color3FromHex(value)
            if color then
                return color
            end
        end
    end
    return value
end

function Pepsi:GetFlags()
    local flags = {}
    for key, value in next, self.flags do
        flags[key] = encodeValue(value)
    end
    return flags
end

function Pepsi:GetJSON(callback)
    local json = jsonEncode({ Flags = self:GetFlags(), Version = self.Version })
    if callback == true then
        if type(setclipboard) == "function" then
            pcall(setclipboard, json)
        end
    elseif type(callback) == "function" then
        pcall(callback, json)
    end
    return json
end

function Pepsi:ApplyFlags(flags)
    if type(flags) ~= "table" then
        return false
    end
    for key, value in next, flags do
        local element = self.elements[key]
        local decoded = decodeValue(value)
        if element then
            if element.Multi and type(decoded) ~= "table" then
                decoded = { decoded }
            end
            if element.RawSet then
                local ok = pcall(element.RawSet, element, decoded)
                if not ok and element.Set then
                    pcall(element.Set, element, decoded, true)
                end
            elseif element.Set then
                pcall(element.Set, element, decoded, true)
            else
                self.flags[key] = decoded
            end
        else
            self.flags[key] = decoded
        end
    end
    return true
end

function Pepsi:SaveFile(fileName, folder, suffix)
    fileName = tostring(fileName or "config")
    folder = tostring(folder or "Configs")
    local directory = self.WorkspaceName .. "/" .. folder
    ensureFolder(self.WorkspaceName)
    ensureFolder(directory)
    local path = directory .. "/" .. fileName .. (suffix and ("_" .. suffix) or "") .. ".json"
    writeFile(path, self:GetJSON())
    return path
end

function Pepsi:LoadFile(fileName, folder, suffix)
    fileName = tostring(fileName or "config")
    folder = tostring(folder or "Configs")
    local path = self.WorkspaceName .. "/" .. folder .. "/" .. fileName .. (suffix and ("_" .. suffix) or "") .. ".json"
    local contents = readFile(path)
    if not contents then
        return false
    end
    return self:LoadJSON(contents)
end

function Pepsi:LoadFileRaw(fileName, folder, suffix)
    local path = self.WorkspaceName .. "/" .. tostring(folder or "Configs") .. "/" .. tostring(fileName or "config") .. (suffix and ("_" .. suffix) or "") .. ".json"
    local contents = readFile(path)
    if not contents then
        return false
    end
    return self:LoadJSONRaw(contents)
end

function Pepsi:LoadJSON(text)
    local data = jsonDecode(text)
    if type(data) ~= "table" then
        return false
    end
    return self:ApplyFlags(data.Flags or data)
end

function Pepsi:LoadJSONRaw(text)
    local data = jsonDecode(text)
    if type(data) ~= "table" then
        return false
    end
    for key, value in next, (data.Flags or data) do
        self.flags[key] = decodeValue(value)
    end
    return true
end

function Pepsi:DeleteFile(fileName, folder)
    local path = self.WorkspaceName .. "/" .. tostring(folder or "Configs") .. "/" .. tostring(fileName or "config") .. ".json"
    deleteFile(path)
    return true
end

function Pepsi:ListFiles(folder)
    local directory = self.WorkspaceName .. "/" .. tostring(folder or "Configs")
    local found = {}
    if type(listfiles) == "function" then
        local ok, result = pcall(listfiles, directory)
        if ok and type(result) == "table" then
            for index = 1, #result do
                found[#found + 1] = result[index]
            end
        end
    end
    if #found == 0 then
        local prefix = directory .. "/"
        for path in next, self.files do
            if string.sub(path, 1, #prefix) == prefix and string.sub(path, -5) == ".json" then
                found[#found + 1] = path
            end
        end
    end
    return found
end

function Pepsi:ResetAll()
    for index = 1, #self.registry do
        local element = self.registry[index]
        if element.Reset then
            pcall(element.Reset, element)
        end
    end
    self.flags = {}
    self.Flags = self.flags
    for index = 1, #self.registry do
        local element = self.registry[index]
        local flag = element.Options and element.Options.Flag
        if flag and element.Get then
            self.flags[flag] = element:Get()
        end
    end
    return true
end

function Pepsi:Input()
    if self.inputHooked then
        return
    end
    self.inputHooked = true

    local ok, inputService = pcall(function()
        return game:GetService("UserInputService")
    end)
    if not ok or not inputService then
        return
    end

    connect(inputService.InputBegan, function(input, processed)
        if processed then
            return
        end
        for index = 1, #self.registry do
            local element = self.registry[index]
            if element.IsListening and element.IsListening() and element.Set then
                if input.UserInputType == Enum.UserInputType.Keyboard then
                    element:Set(input.KeyCode)
                    element.StopListening()
                    return
                end
            end
        end
        local binds = self.keybinds or {}
        for index = 1, #binds do
            local bind = binds[index]
            if bind.Value == input.KeyCode then
                local element = bind.Element
                if element and element.Type == "Toggle" then
                    element:Set(not element:Get())
                elseif bind.Options and type(bind.Options.Pressed) == "function" then
                    pcall(bind.Options.Pressed, input, processed)
                elseif element and element.OnPress then
                    pcall(element.OnPress, input, processed)
                end
            end
        end
    end)

    connect(inputService.InputChanged, function(input)
        for index = 1, #self.registry do
            local element = self.registry[index]
            if element.Type == "Slider" and element.IsSliding and element.IsSliding() then
                element.Slide(input)
            end
        end
    end)

    connect(inputService.InputEnded, function(input)
        for index = 1, #self.registry do
            local element = self.registry[index]
            if element.Type == "Slider" and element.SetSliding then
                element:SetSliding(false)
            end
        end
    end)
end

function Pepsi:unload()
    if self.unloaded then
        return
    end
    self.unloaded = true

    if type(self.unloadcallbacks) == "table" then
        for index = 1, #self.unloadcallbacks do
            local data = self.unloadcallbacks[index]
            local element = data[1]
            if element.RawSet then
                pcall(element.RawSet, element, data[3])
            end
            pcall(data[2])
        end
    end

    for index = #self.signals, 1, -1 do
        local connection = self.signals[index]
        if connection and connection.Disconnect then
            pcall(function()
                connection:Disconnect()
            end)
        end
    end
    self.signals = {}

    for index = #self.objects, 1, -1 do
        local object = self.objects[index]
        if object and object.Destroy then
            pcall(function()
                object:Destroy()
            end)
        end
    end
    self.objects = {}

    for index = 1, #self.windows do
        local window = self.windows[index]
        if window.Gui then
            pcall(function()
                window.Gui:Destroy()
            end)
        end
        window.Panel = nil
    end
    if self.notifyGui then
        pcall(function()
            self.notifyGui:Destroy()
        end)
        self.notifyGui = nil
    end
    self.windows = {}
    self.window = nil
    self.main = nil
    self.registry = {}
    self.elements = {}
end

Pepsi.Unload = Pepsi.unload

function Pepsi:init()
    self:Input()
    return self
end

function Pepsi:SetOpen(state)
    local window = self.window
    if not window then
        return false
    end
    window:Visibility(state)
    return window.Visible
end

function Pepsi:IsOpen()
    local window = self.window
    return window and window.Visible or false
end

Pepsi.defaultColors = {}
for key, value in next, Pepsi.colors do
    Pepsi.defaultColors[key] = value
end

Pepsi.subs.ResolveID = function(value)
    if type(value) == "number" then
        return "rbxassetid://" .. tostring(value)
    end
    if type(value) == "string" then
        if string.find(value, "://", 1, true) then
            return value
        end
        local digits = string.match(value, "^%d+$")
        if digits then
            return "rbxassetid://" .. digits
        end
    end
    return value
end

Pepsi.windows = {}
Pepsi.objects = Pepsi.objects

if type(getgenv) == "function" then
    local ok, environment = pcall(getgenv)
    if ok and type(environment) == "table" then
        environment.pepsi = Pepsi
        environment.Pepsi = Pepsi
    end
end

return Pepsi
