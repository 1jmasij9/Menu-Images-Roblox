if getgenv().Library and getgenv().Library.Exit then
    getgenv().Library:Exit()
end

cloneref = cloneref or function(Object) return Object end

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local TextService = game:GetService("TextService")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local CoreGui = cloneref(game:GetService("CoreGui"))

gethui = gethui or function() return CoreGui end

local LocalPlayer = Players.LocalPlayer
local IsMobile = UserInputService.TouchEnabled or false
local Camera = Workspace.CurrentCamera
local GuiInset = 0
local Mouse = cloneref(LocalPlayer:GetMouse())

local function getViewport()
    local cam = Workspace.CurrentCamera
    if cam and cam.ViewportSize then
        return cam.ViewportSize
    end
    return Vector2.new(1280, 720)
end

local function isSmallScreen()
    local vp = getViewport()
    return IsMobile or vp.X < 900 or vp.Y < 650
end

local Library = {
    Flags = { },
    MenuKeybind = tostring(Enum.KeyCode.X),

    Directory = "SentinelHub",
    Logo = "rbxthumb://type=Asset&id=103342026206238&w=150&h=150",
    Folders = {
        Assets = "/Assets",
        Configs = "/Configs"
    },

    FontSize = 17,

    Animation = {
        Time = 0.3,
        Style = "Quint",
        Direction = "Out"
    },

    ZIndexOrder = {
        ["OptionHolder"] = 4,
        ["KeybindWindow"] = 4,
        ["ColorpickerWindow"] = 6
    },

    Theme = nil,

    Threads = { },
    Connections = { },
    SetFlags = { },

    ThemingStuff = { },
    ThemeMap = { },

    OpenFrames = { },
    Keybinds = { },
    Scales = { },
    WindowScale = 1,

    Holder = nil,
    UnusedHolder = nil,
    PopupHolder = nil,

    Font = nil
} do
    Library.__index = Library

    local Flags = Library.Flags
    local SetFlags = Library.SetFlags

    local Keys = {
        ["Unknown"]           = "Unknown",
        ["Backspace"]         = "Back",
        ["Tab"]               = "Tab",
        ["Clear"]             = "Clear",
        ["Return"]            = "Return",
        ["Pause"]             = "Pause",
        ["Escape"]            = "Escape",
        ["Space"]             = "Space",
        ["QuotedDouble"]      = '"',
        ["Hash"]              = "#",
        ["Dollar"]            = "$",
        ["Percent"]           = "%",
        ["Ampersand"]         = "&",
        ["Quote"]             = "'",
        ["LeftParenthesis"]   = "(",
        ["RightParenthesis"]  = " )",
        ["Asterisk"]          = "*",
        ["Plus"]              = "+",
        ["Comma"]             = ",",
        ["Minus"]             = "-",
        ["Period"]            = ".",
        ["Slash"]             = "`",
        ["Three"]             = "3",
        ["Seven"]             = "7",
        ["Eight"]             = "8",
        ["Colon"]             = ":",
        ["Semicolon"]         = ";",
        ["LessThan"]          = "<",
        ["GreaterThan"]       = ">",
        ["Question"]          = "?",
        ["Equals"]            = "=",
        ["At"]                = "@",
        ["LeftBracket"]       = "LeftBracket",
        ["RightBracket"]      = "RightBracked",
        ["BackSlash"]         = "BackSlash",
        ["Caret"]             = "^",
        ["Underscore"]        = "_",
        ["Backquote"]         = "`",
        ["LeftCurly"]         = "{",
        ["Pipe"]              = "|",
        ["RightCurly"]        = "}",
        ["Tilde"]             = "~",
        ["Delete"]            = "Delete",
        ["End"]               = "End",
        ["KeypadZero"]        = "Keypad0",
        ["KeypadOne"]         = "Keypad1",
        ["KeypadTwo"]         = "Keypad2",
        ["KeypadThree"]       = "Keypad3",
        ["KeypadFour"]        = "Keypad4",
        ["KeypadFive"]        = "Keypad5",
        ["KeypadSix"]         = "Keypad6",
        ["KeypadSeven"]       = "Keypad7",
        ["KeypadEight"]       = "Keypad8",
        ["KeypadNine"]        = "Keypad9",
        ["KeypadPeriod"]      = "KeypadP",
        ["KeypadDivide"]      = "KeypadD",
        ["KeypadMultiply"]    = "KeypadM",
        ["KeypadMinus"]       = "KeypadM",
        ["KeypadPlus"]        = "KeypadP",
        ["KeypadEnter"]       = "KeypadE",
        ["KeypadEquals"]      = "KeypadE",
        ["Insert"]            = "Insert",
        ["Home"]              = "Home",
        ["PageUp"]            = "PageUp",
        ["PageDown"]          = "PageDown",
        ["RightShift"]        = "RightShift",
        ["LeftShift"]         = "LeftShift",
        ["RightControl"]      = "RightControl",
        ["LeftControl"]       = "LeftControl",
        ["LeftAlt"]           = "LeftAlt",
        ["RightAlt"]          = "RightAlt"
    }

    if isfolder and makefolder and not isfolder(Library.Directory) then
        makefolder(Library.Directory)
    end

    for _, Folder in Library.Folders do
        if isfolder and makefolder and not isfolder(Library.Directory .. Folder) then
            makefolder(Library.Directory .. Folder)
        end
    end

    pcall(function()
        local Old = "ZenithHub" .. Library.Folders.Configs
        if isfolder(Old) then
            for _, File in listfiles(Old) do
                local Name = string.match(File, "[^/\\]+%.json$")
                local Target = Name and (Library.Directory .. Library.Folders.Configs .. "/" .. Name)
                if Target and not isfile(Target) then
                    writefile(Target, readfile(File))
                end
            end
        end
    end)

    local Themes = {
        ["Preset"] = {
            ["Background"] = Color3.fromRGB(16, 17, 20),
            ["Inline"] = Color3.fromRGB(27, 28, 33),
            ["Top"] = Color3.fromRGB(31, 33, 38),
            ["Outline"] = Color3.fromRGB(29, 31, 36),
            ["Text"] = Color3.fromRGB(255, 255, 255),
            ["Inactive Text"] = Color3.fromRGB(140, 141, 143),
            ["Hovered Element"] = Color3.fromRGB(37, 38, 43),
            ["Element"] = Color3.fromRGB(23, 23, 26),
            ["Accent"] = Color3.fromRGB(255, 118, 178)
        }
    }

    Library.Theme = Themes.Preset

    local CustomFont = { } do
        function CustomFont:New(Name, Weight, Style, Data)
            if not isfile(Data.Id) then
                writefile(Data.Id, game:HttpGet(Data.Url))
            end

            local Data = {
                name = Name,
                faces = {
                    {
                        name = Name,
                        weight = Weight,
                        style = Style,
                        assetId = getcustomasset(Data.Id)
                    }
                }
            }

            writefile(`{Library.Directory .. Library.Folders.Assets}/{Name}.font`, HttpService:JSONEncode(Data))
            return Font.new(getcustomasset(`{Library.Directory .. Library.Folders.Assets}/{Name}.font`))
        end

        Library.Font = (isfile and writefile and getcustomasset and CustomFont:New("Figtree", 400, "Regular", {
            Id = "Figtree",
            Url = "https://github.com/sametexe001/luas/raw/refs/heads/main/fonts/Figtree-SemiBold.ttf"
        })) or Font.fromEnum(Enum.Font.Gotham)
    end

    local function MeasureText(Text, FontFace, Size)
        local Params = Instance.new("GetTextBoundsParams")
        Params.Text = Text
        Params.Font = FontFace
        Params.Size = Size
        Params.Width = 10000

        local Ok, Bounds = pcall(TextService.GetTextBoundsAsync, TextService, Params)
        Params:Destroy()
        return Ok and Bounds or nil
    end

    -- yields until the custom font is ready, otherwise AutomaticSize uses wrong widths
    MeasureText("Preload", Library.Font, Library.FontSize)

    -- sizes a text object from measured bounds, again whenever its text changes
    Library.FitText = function(Self, Object, Padding)
        local function Fit()
            task.spawn(function()
                local Text = Object.Text
                local Bounds = MeasureText(Text, Object.FontFace, Object.TextSize)

                if Bounds and Object.Text == Text then
                    Object.AutomaticSize = Enum.AutomaticSize.None
                    Object.Size = UDim2.new(0, math.ceil(Bounds.X) + Padding, Object.Size.Y.Scale, Object.Size.Y.Offset)
                end
            end)
        end

        Library:Connect(Object:GetPropertyChangedSignal("Text"), Fit)
        Fit()
    end

    Library.Exit = function(Self)
        if Self.Unloaded then
            return
        end
        Library.Unloaded = true

        for _, Connection in Library.Connections do
            Connection:Disconnect()
        end
        table.clear(Library.Connections)

        for _, Thread in Library.Threads do
            pcall(coroutine.close, Thread) -- a running thread can't be closed
        end
        table.clear(Library.Threads)

        -- blur part and depth of field live outside our ScreenGuis
        for _, Object in Library.External or {} do
            pcall(Object.Destroy, Object)
        end
        Library.External = nil

        if Self.Holder then
            Self.Holder.Instance:Destroy()
        end

        if Self.PopupHolder then
            Self.PopupHolder.Instance:Destroy()
        end

        if Self.UnusedHolder then
            Self.UnusedHolder.Instance:Destroy()
        end

        getgenv().Library = nil
        getgenv().SentinelHub = nil
    end

    Library.Create = function(Self, Class, Properties)
        local Data = {
            Class = Class,
            Properties = Properties,
            Instance = Instance.new(Class)
        }

        for Index, Property in Properties do
            if Index == "FontFace" then
                Data.Instance[Index] = Library.Font
                continue
            end

            if Index == "TextSize" then
                Data.Instance[Index] = Library.FontSize
                continue
            end

            if Index == "Name" then
                Data.Instance[Index] = "\0"
                continue
            end

            if Class == "TextButton" then
                if Index == "AutoButtonColor" then
                    Data.Instance[Index] = false
                    continue
                end

                if Index == "Text" then
                    Data.Instance[Index] = ""
                    continue
                end
            end

            Data.Instance[Index] = Property
        end

        if Class == "TextLabel" and Properties.TextXAlignment == nil then
            local Auto = Data.Instance.AutomaticSize
            if Auto == Enum.AutomaticSize.X or Auto == Enum.AutomaticSize.XY then
                Data.Instance.TextXAlignment = Enum.TextXAlignment.Left
            end
        end

        return setmetatable(Data, Library)
    end

    Library.Thread = function(Self, Function)
        local NewThread = coroutine.create(Function)

        coroutine.wrap(function()
            coroutine.resume(NewThread)
        end)()

        table.insert(Library.Threads, NewThread)
        return NewThread
    end

    Library.Connect = function(Self, Signal, Callback)
        local Connection

        if Self.Instance then
            if Self.Instance[Signal] then
                if IsMobile and Signal == "MouseButton1Down" then
                    Connection = Self.Instance.InputBegan:Connect(function(Input)
                        if Input.UserInputType == Enum.UserInputType.Touch or Input.UserInputType == Enum.UserInputType.MouseButton1 then
                            Callback(Input)
                        end
                    end)

                    table.insert(Library.Connections, Connection)
                    return Connection
                end

                Connection = Self.Instance[Signal]:Connect(Callback)
            else
                Connection = Signal:Connect(Callback)
            end
        else
            Connection = Signal:Connect(Callback)
        end

        table.insert(Library.Connections, Connection)
        return Connection
    end

    Library.Tween = function(Self, Properties, Info, IsRawItem)
        local Object = Self.Instance or IsRawItem
        Info = Info or TweenInfo.new(Library.Animation.Time, Enum.EasingStyle[Library.Animation.Style], Enum.EasingDirection[Library.Animation.Direction])

        if not Object then
            return
        end

        local NewTween = TweenService:Create(Object, Info, Properties)
        NewTween:Play()

        return NewTween
    end

    Library.GetTweenProperty = function(Self, IsRawItem)
        local Object = Self.Instance or IsRawItem

        if not Object then
            return { }
        end

        if Object:IsA("Frame") then
            return { "BackgroundTransparency" }
        elseif Object:IsA("TextLabel") or Object:IsA("TextButton") then
            return { "TextTransparency", "BackgroundTransparency" }
        elseif Object:IsA("ImageLabel") or Object:IsA("ImageButton") then
            return { "BackgroundTransparency", "ImageTransparency" }
        elseif Object:IsA("ScrollingFrame") then
            return { "BackgroundTransparency", "ScrollBarImageTransparency" }
        elseif Object:IsA("TextBox") then
            return { "TextTransparency", "BackgroundTransparency" }
        elseif Object:IsA("UIStroke") then
            return { "Transparency" }
        end
    end

    Library.Fade = function(Self, Property, Visibility, IsRawItem)
        local Object = Self.Instance or IsRawItem

        if not Object then
            return
        end

        local OldTransparency = Object[Property]
        Object[Property] = Visibility and 1 or OldTransparency

        local NewTween = Library:Tween({
            [Property] = Visibility and OldTransparency or 1
        }, nil, Object)

        Library:Connect(NewTween.Completed, function()
            if not Visibility then
                task.wait()
                Object[Property] = OldTransparency
            end
        end)

        return NewTween
    end

    Library.FadeDescendants = function(Self, Visibility, Callback)
        if Visibility then
            Self.Instance.Visible = true
        end

        local NewTween

        local Children = Self.Instance:GetDescendants()
        table.insert(Children, Self.Instance)

        for _, Child in Children do
            local TransparencyProperty = Library:GetTweenProperty(Child)

            if not TransparencyProperty then
                continue
            end

            if type(TransparencyProperty) == "table" then
                for _, Property in TransparencyProperty do
                    NewTween = Library:Fade(Property, Visibility, Child)
                end
            else
                NewTween = Library:Fade(TransparencyProperty, Visibility, Child)
            end
        end

        Library:Connect(NewTween.Completed, function()
            if Callback and type(Callback) == "function" then
                Callback()
            end

            Self.Instance.Visible = Visibility
        end)
    end

    Library.MakeDraggable = function(Self)
        if not Self.Instance then
            return
        end

        local Gui = Self.Instance
        local Dragging = false
        local DragStart
        local StartPosition

        local Set = function(Input)
            local DragDelta = Input.Position - DragStart
            local NewX = StartPosition.X.Offset + DragDelta.X
            local NewY = StartPosition.Y.Offset + DragDelta.Y

            local ScreenSize = Gui.Parent.AbsoluteSize
            local GuiSize = Gui.AbsoluteSize
            -- may hang off the sides and bottom, but 60x40 px always stays grabbable
            NewX = math.clamp(NewX, math.min(0, 60 - GuiSize.X), math.max(0, ScreenSize.X - math.min(GuiSize.X, 60)))
            NewY = math.clamp(NewY, 0, math.max(0, ScreenSize.Y - math.min(GuiSize.Y, 40)))

            Self:Tween({Position = UDim2.new(0, NewX, 0, NewY)}, TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out))
        end

        local InputChanged

        Self:Connect("InputBegan", function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                Dragging = true
                DragStart = Input.Position
                StartPosition = Gui.Position

                if InputChanged then
                    return
                end

                InputChanged = Input.Changed:Connect(function()
                    if Input.UserInputState == Enum.UserInputState.End then
                        Dragging = false
                        InputChanged:Disconnect()
                        InputChanged = nil
                    end
                end)
            end
        end)

        Library:Connect(UserInputService.InputChanged, function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch then
                if Dragging then
                    Set(Input)
                end
            end
        end)

        return Dragging
    end

    Library.MakeResizeable = function(Self, Minimum)
        if not Self.Instance then
            return
        end

        local Gui = Self.Instance
        Minimum = Minimum or Vector2.new(320, 240)

        local Resizing = false
        local CurrentSide = nil

        local StartMouse = nil
        local StartPosition = nil
        local StartSize = nil

        local EdgeThickness = 6
        local MinX, MinY = Minimum.X, Minimum.Y

        local MakeEdge = function(Name, Position, Size)
            local Button = Library:Create("TextButton", {
                Name = "\0",
                Size = Size,
                Position = Position,
                BackgroundColor3 = Color3.fromRGB(166, 147, 243),
                BackgroundTransparency = 1,
                Text = "",
                BorderSizePixel = 0,
                AutoButtonColor = false,
                Parent = Gui,
                ZIndex = 99999,
            })  Button:AddToTheme({BackgroundColor3 = "Accent"})

            return Button
        end

        local Edges = {
            {Button = MakeEdge(
                "Left",
                UDim2.new(0, 0, 0, 0),
                UDim2.new(0, EdgeThickness, 1, 0)),
                Side = "L"
            },

            {Button = MakeEdge(
                "Right",
                UDim2.new(1, -EdgeThickness, 0, 0),
                UDim2.new(0, EdgeThickness, 1, 0)),
                Side = "R"
            },

            {Button = MakeEdge(
                "Top", UDim2.new(0, 0, 0, 0),
                UDim2.new(1, 0, 0, EdgeThickness)),
                Side = "T"
            },

            {Button = MakeEdge(
                "Bottom",
                UDim2.new(0, 0, 1, -EdgeThickness),
                UDim2.new(1, 0, 0, EdgeThickness)),
                Side = "B"
            },

            {Button = MakeEdge(
                "BottomRight",
                UDim2.new(1, -20, 1, -20),
                UDim2.new(0, 20, 0, 20)),
                Side = "BR"
            },
        }

        local BeginResizing = function(Side)
            Resizing = true
            CurrentSide = Side

            StartMouse = UserInputService:GetMouseLocation()

            StartPosition = Vector2.new(Gui.Position.X.Offset, Gui.Position.Y.Offset)
            StartSize = Vector2.new(Gui.Size.X.Offset, Gui.Size.Y.Offset)

            for Index, Value in Edges do
                Value.Button.Instance.BackgroundTransparency = 1
            end
        end

        local EndResizing = function()
            Resizing = false
            CurrentSide = nil

            for Index, Value in Edges do
                Value.Button.Instance.BackgroundTransparency = 1
            end
        end

        for Index, Value in Edges do
            Value.Button:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    BeginResizing(Value.Side)
                end
            end)
        end

        Library:Connect(UserInputService.InputEnded, function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                if Resizing then
                    EndResizing()
                end
            end
        end)

        Library:Connect(RunService.RenderStepped, function()
            if not Resizing or not CurrentSide then
                return
            end

            local MouseLocation = UserInputService:GetMouseLocation()
            local Scale = Library.CurrentWindow and Library.CurrentWindow.Scale or 1
            local dx = (MouseLocation.X - StartMouse.X) / Scale
            local dy = (MouseLocation.Y - StartMouse.Y) / Scale

            local x, y = StartPosition.X, StartPosition.Y
            local w, h = StartSize.X, StartSize.Y

            if CurrentSide == "L" then
                x = StartPosition.X + dx
                w = StartSize.X - dx
            elseif CurrentSide == "R" then
                w = StartSize.X + dx
            elseif CurrentSide == "T" then
                y = StartPosition.Y + dy
                h = StartSize.Y - dy
            elseif CurrentSide == "B" then
                h = StartSize.Y + dy
            elseif CurrentSide == "BR" then
                w = StartSize.X + dx
                h = StartSize.Y + dy
            end

            local vp = getViewport()
            local minX, minY = MinX, MinY
            local maxW = math.max(minX, vp.X)
            local maxH = math.max(minY, vp.Y)

            if w < minX then
                if CurrentSide == "L" then
                    x = x - (minX - w)
                end
                w = minX
            end
            if h < minY then
                if CurrentSide == "T" then
                    y = y - (minY - h)
                end
                h = minY
            end

            w = math.clamp(w, minX, maxW)
            h = math.clamp(h, minY, maxH)
            x = math.clamp(x, 0, math.max(0, vp.X - w))
            y = math.clamp(y, 0, math.max(0, vp.Y - h))

            if CurrentSide == "R" or CurrentSide == "B" or CurrentSide == "BR" then
                w = math.clamp(w, minX, math.max(minX, vp.X - x))
                h = math.clamp(h, minY, math.max(minY, vp.Y - y))
            end

            Gui.Position = UDim2.fromOffset(x, y)
            Gui.Size = UDim2.fromOffset(w, h)
        end)
    end

    Library.IsMouseOverFrame = function(Self)
        if not Self.Instance then
            return
        end

        local Object = Self.Instance

        local MousePosition = Vector2.new(Mouse.X, Mouse.Y)

        return MousePosition.X >= Object.AbsolutePosition.X and MousePosition.X <= Object.AbsolutePosition.X + Object.AbsoluteSize.X
        and MousePosition.Y >= Object.AbsolutePosition.Y and MousePosition.Y <= Object.AbsolutePosition.Y + Object.AbsoluteSize.Y
    end

    Library.SafeCall = function(Self, Function, ...)
        local Arguements = { ... }
        local Success, Result = pcall(Function, table.unpack(Arguements))

        if not Success then
            warn(Result)
            return false
        end

        return Success, Result
    end

    Library.Round = function(Self, Number, Float)
        Number = tonumber(Number) or 0
        Float = tonumber(Float) or 1
        if Float <= 0 or Float ~= Float then
            Float = 1
        end
        return math.floor(Number / Float + 0.5) * Float
    end

    Library.GetConfig = function(Self)
        local Config = { }

        local Success, Result = Library:SafeCall(function()
            for Index, Value in Library.Flags do
                if type(Value) == "table" and Value.Key then
                    Config[Index] = {Key = tostring(Value.Key), Mode = Value.Mode}
                elseif type(Value) == "table" and Value.Color then
                    Config[Index] = {Color = "#" .. Value.HexValue, Alpha = Value.Alpha}
                else
                    Config[Index] = Value
                end
            end
        end)

        if not Success then
            warn("Failed to get config:\n"..Result)
            return
        end

        return HttpService:JSONEncode(Config)
    end

    Library.LoadConfig = function(Self, Config)
        local Ok, Decoded = pcall(HttpService.JSONDecode, HttpService, Config)
        if not Ok or type(Decoded) ~= "table" then
            return false, "Config file is not valid JSON"
        end

        local Success, Result = Library:SafeCall(function()
            for Index, Value in Decoded do
                local SetFunction = Library.SetFlags[Index]

                if not SetFunction then
                    continue
                end

                if type(Value) == "table" and Value.Key then
                    SetFunction(Value)
                elseif type(Value) == "table" and Value.Color then
                    SetFunction(Value.Color, Value.Alpha)
                else
                    SetFunction(Value)
                end
            end
        end)

        return Success, Result
    end

    Library.GetConfigsList = function(Self, Element)
        local List = { }
        local ReturnList = { }

        List = listfiles(Library.Directory .. Library.Folders.Configs)

        for Index = 1, #List do
            local File = List[Index]

            if File:sub(-5) == ".json" then
                local Position = File:find(".json", 1, true)
                local StartPosition = Position

                local Character = File:sub(Position, Position)
                while Character ~= "/" and Character ~= "\\" and Character ~= "" do
                    Position = Position - 1
                    Character = File:sub(Position, Position)
                end

                if Character == "/" or Character == "\\" then
                    table.insert(ReturnList, File:sub(Position + 1, StartPosition - 1))
                end
            end
        end

        Element:Refresh(ReturnList)
    end

    Library.AddToTheme = function(Self, Properties)
        local Object = Self.Instance

        local ThemeData = {
            Item = Object,
            Properties = Properties,
        }

        for Property, Value in ThemeData.Properties do
            if type(Value) == "string" then
                if not Library.Theme[Value] then
                    Object[Property] = Value
                end

                Object[Property] = Library.Theme[Value]
            else
                Object[Property] = Value()
            end
        end

        table.insert(Library.ThemingStuff, ThemeData)
        Library.ThemeMap[Object] = ThemeData
        return Self
    end

    Library.ChangeItemTheme = function(Self, Properties)
        local Object = Self.Instance

        if not Library.ThemeMap[Object] then
            return
        end

        Library.ThemeMap[Object].Properties = Properties
        Library.ThemeMap[Object] = Library.ThemeMap[Object]
    end

    Library.ChangeTheme = function(Self, Theme, Color)
        Library.Theme[Theme] = Color

        for _, Item in Library.ThemingStuff do
            for Property, Value in Item.Properties do
                if type(Value) == "string" and Value == Theme then
                    Item.Item[Property] = Color
                elseif type(Value) == "function" then
                    Item.Item[Property] = Value()
                end
            end
        end
    end

    Library.OnHover = function(Self, OnHoverEnter, OnHoverLeave)
        local Object = Self.Instance

        if not Object then
            return
        end

        Library:Connect(Object.MouseEnter, OnHoverEnter)
        Library:Connect(Object.MouseLeave, OnHoverLeave)
    end

    Library.GetCalculatedRayPosition = function(Self, Position, Normal, Origin, Direction)
        local N = Normal
        local D = Direction
        local V = Origin - Position

        local Number = (N.x * V.x) + (N.y * V.y) + (N.z * V.z)
        local Den = (N.x * D.x) + (N.y * D.y) + (N.z * D.z)
        local A = -Number / Den

        return Origin + (A * Direction)
    end

    Library.MakeBlurred = function(Self, Window)
        local BlurItem = Self.Instance

        if not BlurItem then
            return
        end

        local Part = Library:Create("Part", {
            Material = Enum.Material.Glass,
            Transparency = 1,
            Reflectance = 1,
            CastShadow = false,
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CollisionGroup = " ",
            Size = Vector3.new(1, 1, 1) * 0.01,
            Color = Color3.fromRGB(0,0,0),
            Parent = Camera
        })

        local BlockMesh = Library:Create("BlockMesh", {Parent = Part.Instance})

        local DepthOfField = Library:Create("DepthOfFieldEffect", {
            Parent = Lighting,
            Enabled = true,
            FarIntensity = 0,
            FocusDistance = 0,
            InFocusRadius = 1000,
            NearIntensity = 1,
            Name = ""
        })

        Library.External = Library.External or {}
        table.insert(Library.External, Part.Instance)
        table.insert(Library.External, DepthOfField.Instance)

        Library:Connect(RunService.RenderStepped, function()
            if Window.IsOpen then
                DepthOfField:Tween({NearIntensity = 1})

                Part:Tween({Transparency = 0.97})
                Part:Tween({Size = Vector3.new(1, 1, 1) * 0.01})

                local Corner0 = BlurItem.AbsolutePosition;
                local Corner1 = Corner0 + BlurItem.AbsoluteSize;

                local Ray0 = Camera.ScreenPointToRay(Camera, Corner0.X, Corner0.Y, 1);
                local Ray1 = Camera.ScreenPointToRay(Camera, Corner1.X, Corner1.Y, 1);

                local Origin = Camera.CFrame.Position + Camera.CFrame.LookVector * (0.05 - Camera.NearPlaneZ);

                local Normal = Camera.CFrame.LookVector;

                local Position0 = Library:GetCalculatedRayPosition(Origin, Normal, Ray0.Origin, Ray0.Direction)
                local Position1 = Library:GetCalculatedRayPosition(Origin, Normal, Ray1.Origin, Ray1.Direction)

                Position0 = Camera.CFrame:PointToObjectSpace(Position0)
                Position1 = Camera.CFrame:PointToObjectSpace(Position1)

                local Size = Position1 - Position0
                local Center = (Position0 + Position1) / 2

                BlockMesh.Instance.Offset = Center
                BlockMesh.Instance.Scale  = Size / 0.0101

                Part.Instance.CFrame = Camera.CFrame
            else
                DepthOfField:Tween({NearIntensity = 0})

                BlockMesh.Instance.Offset = Vector3.new(0, 0, 0)
                BlockMesh.Instance.Scale  = Vector3.new(0, 0, 0)
            end
        end)
    end

    Library.Holder = Library:Create("ScreenGui", {
        Parent = gethui(),
        IgnoreGuiInset = true,
        Name = "\0",
        ZIndexBehavior = Enum.ZIndexBehavior.Global,
        ResetOnSpawn = false,
        DisplayOrder = 999
    })

    Library.UnusedHolder = Library:Create("ScreenGui", {
        Parent = gethui(),
        Name = "\0",
        Enabled = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Global,
        ResetOnSpawn = false
    })

    -- CanvasGroups only fade their children properly under Sibling ZIndexBehavior,
    -- so the profile popups and ESP preview get their own ScreenGui
    Library.PopupHolder = Library:Create("ScreenGui", {
        Parent = gethui(),
        IgnoreGuiInset = true,
        Name = "\0",
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        ResetOnSpawn = false,
        DisplayOrder = 1000
    })

    Library.NotifHolder = Library:Create("Frame", {
        Name = "\0",
        Parent = Library.Holder.Instance,
        AnchorPoint = Vector2.new(1, 0),
        BackgroundTransparency = 1,
        Position = UDim2.new(1, 0, 0, 0),
        Size = UDim2.new(0, 0, 1, 0),
        BorderSizePixel = 0,
        AutomaticSize = Enum.AutomaticSize.X
    })

    Library:Create("UIListLayout", {
        Name = "\0",
        Parent = Library.NotifHolder.Instance,
        SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        Padding = UDim.new(0, 8)
    })

    Library:Create("UIPadding", {
        Name = "\0",
        Parent = Library.NotifHolder.Instance,
        PaddingTop = UDim.new(0, 8),
        PaddingBottom = UDim.new(0, 8),
        PaddingRight = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 8)
    })

    do
        Library.CreateColorpicker = function(Self, Data)
            local Colorpicker = {
                Hue = 0,
                Saturation = 0,
                Value = 0,

                Alpha = 0,

                Color = Color3.fromRGB(255, 255, 255),
                HexValue = "#FFFFFF",

                Flag = Data.Flag,
                IsOpen = false,

                Items = { }
            }

            local Items = { } do
                Items["ColorpickerButton"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Data.Parent.Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Size = UDim2.new(0, 20, 0, 20),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(255, 0, 4)
                })

                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["ColorpickerButton"].Instance,
                    Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(229, 229, 229))
                }
                })

                Library:Create("UICorner", {
                    Name = "\0",
                    Parent = Items["ColorpickerButton"].Instance
                })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["ColorpickerButton"].Instance,
                    Color = Library.Theme["Outline"],
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                }):AddToTheme({Color = 'Outline'})

                Items["ColorpickerWindow"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Library.UnusedHolder.Instance,
                    Visible = false,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Position = UDim2.new(0, 40, 0, 321),
                    Size = UDim2.new(0, 222, 0, 222),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Background"]
                }):AddToTheme({BackgroundColor3 = 'Background'})

                Library:Create("UICorner", {
                    Name = "\0",
                    Parent = Items["ColorpickerWindow"].Instance
                })

                Items["Palette"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["ColorpickerWindow"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Position = UDim2.new(0, 10, 0, 10),
                    Size = UDim2.new(1, -50, 1, -92),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(255, 0, 0)
                })

                Library:Create("UICorner", {
                    Name = "\0",
                    Parent = Items["Palette"].Instance
                })

                Items["Saturation"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Palette"].Instance,
                    Size = UDim2.new(1, 0, 1, 0),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    BorderSizePixel = 0
                })

                Library:Create("UICorner", {
                    Name = "\0",
                    Parent = Items["Saturation"].Instance
                })

                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["Saturation"].Instance,
                    Transparency = NumberSequence.new{
                    NumberSequenceKeypoint.new(0, 1),
                    NumberSequenceKeypoint.new(1, 0)
                }
                })

                Items["Value"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Palette"].Instance,
                    Size = UDim2.new(1, 0, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                })

                Library:Create("UICorner", {
                    Name = "\0",
                    Parent = Items["Value"].Instance
                })

                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["Value"].Instance,
                    Rotation = 90,
                    Transparency = NumberSequence.new{
                    NumberSequenceKeypoint.new(0, 1),
                    NumberSequenceKeypoint.new(1, 0)
                }
                })

                Items["PaletteDragger"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Palette"].Instance,
                    Size = UDim2.new(0, 5, 0, 5),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    BorderSizePixel = 0
                })

                Library:Create("UICorner", {
                    Name = "\0",
                    Parent = Items["PaletteDragger"].Instance
                })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["PaletteDragger"].Instance,
                    Color = Library.Theme["Outline"],
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                }):AddToTheme({Color = 'Outline'})

                Items["Background"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["ColorpickerWindow"].Instance,
                    Active = true,
                    AnchorPoint = Vector2.new(0, 1),
                    BackgroundTransparency = 0.10000000149011612,
                    Position = UDim2.new(0, 10, 1, -10),
                    Size = UDim2.new(1, -20, 0, 30),
                    Selectable = true,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element"]
                }):AddToTheme({BackgroundColor3 = 'Element'})

                Library:Create("UICorner", {
                    Name = "\0",
                    Parent = Items["Background"].Instance
                })

                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(229, 229, 229))
                }
                })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    Color = Library.Theme["Outline"],
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                }):AddToTheme({Color = 'Outline'})

                Items["Input"] = Library:Create("TextBox", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Background"].Instance,
                    Active = false,
                    Selectable = false,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    PlaceholderColor3 = Library.Theme["Inactive Text"],
                    Size = UDim2.new(0, 0, 0, 15),
                    TextColor3 = Library.Theme["Text"],
                    Text = "255, 0, 0",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({TextColor3 = 'Text'})

                Items["Hue"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["ColorpickerWindow"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    AutoButtonColor = false,
                    AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, -10, 0, 10),
                    Size = UDim2.new(0, 20, 1, -61),
                    BorderSizePixel = 0
                })

                Library:Create("UICorner", {
                    Name = "\0",
                    Parent = Items["Hue"].Instance
                })

                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["Hue"].Instance,
                    Rotation = 90,
                    Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
                    ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
                    ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
                    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
                    ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
                    ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0))
                }
                })

                Items["HueDragger"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Hue"].Instance,
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    Size = UDim2.new(1, 0, 0, 4),
                    ZIndex = 3,
                    BorderSizePixel = 0
                })

                Library:Create("UICorner", {
                    Name = "\0",
                    Parent = Items["HueDragger"].Instance
                })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["HueDragger"].Instance,
                    Color = Library.Theme["Outline"],
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                }):AddToTheme({Color = 'Outline'})

                Items["Alpha"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["ColorpickerWindow"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, 10, 1, -51),
                    Size = UDim2.new(1, -50, 0, 20),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(255, 0, 0)
                })

                Library:Create("UICorner", {
                    Name = "\0",
                    Parent = Items["Alpha"].Instance
                })

                Items["Checkers"] = Library:Create("ImageLabel", {
                    Name = "\0",
                    Parent = Items["Alpha"].Instance,
                    ScaleType = Enum.ScaleType.Tile,
                    TileSize = UDim2.new(0, 6, 0, 6),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    Image = "http://www.roblox.com/asset/?id=18274452449",
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 1, 0),
                    ZIndex = 2,
                    BorderSizePixel = 0
                })

                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["Checkers"].Instance,
                    Transparency = NumberSequence.new{
                    NumberSequenceKeypoint.new(0, 1),
                    NumberSequenceKeypoint.new(0.37, 0.5),
                    NumberSequenceKeypoint.new(1, 0)
                }
                })

                Library:Create("UICorner", {
                    Name = "\0",
                    Parent = Items["Checkers"].Instance
                })

                Items["AlphaDragger"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Alpha"].Instance,
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    Size = UDim2.new(0, 4, 1, 0),
                    ZIndex = 3,
                    BorderSizePixel = 0
                })

                Library:Create("UICorner", {
                    Name = "\0",
                    Parent = Items["AlphaDragger"].Instance
                })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["AlphaDragger"].Instance,
                    Color = Library.Theme["Outline"],
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                }):AddToTheme({Color = 'Outline'})

                Colorpicker.Items = Items
            end

            Colorpicker.Holder = Items["ColorpickerWindow"]

            function Colorpicker:SetVisibility(Bool)
                Items["ColorpickerButton"].Instance.Visible = Bool
            end

            function Colorpicker:Update(IsFromAlpha)
                local Hue, Saturation, Value = Colorpicker.Hue, Colorpicker.Saturation, Colorpicker.Value
                Colorpicker.Color = Color3.fromHSV(Hue, Saturation, Value)
                Colorpicker.HexValue = Colorpicker.Color:ToHex()

                Items["ColorpickerButton"]:Tween({BackgroundColor3 = Colorpicker.Color})
                Items["Palette"]:Tween({BackgroundColor3 = Color3.fromHSV(Hue, 1, 1)})

                Flags[Colorpicker.Flag] = {
                    Alpha = Colorpicker.Alpha,
                    Color = Colorpicker.Color,
                    HexValue = Colorpicker.HexValue,
                    Transparency = Colorpicker.Alpha -- Alpha is 0 = solid, 1 = clear
                }

                local Red, Green, Blue = math.floor(Colorpicker.Color.R * 255), math.floor(Colorpicker.Color.G * 255), math.floor(Colorpicker.Color.B * 255)

                Items["Input"].Instance.Text = tostring(Red)..", "..tostring(Green)..", "..tostring(Blue)

                if not IsFromAlpha then
                    Items["Alpha"]:Tween({BackgroundColor3 = Colorpicker.Color})
                end

                if Data.Callback then
                    Library:SafeCall(Data.Callback, Colorpicker.Color, Colorpicker.Alpha)
                end
            end

            local Debounce = false
            local ColorpickerWindow = Items["ColorpickerWindow"].Instance
            local ColorpickerButton = Items["ColorpickerButton"].Instance

            local IsSettings = Data.Section and Data.Section.IsSettings

            function Colorpicker:SetOpen(Bool)
                if Debounce then
                    return
                end

                Colorpicker.IsOpen = Bool

                Debounce = true

                if Colorpicker.IsOpen then
                    ColorpickerWindow.Position = UDim2.new(0, ColorpickerButton.AbsolutePosition.X, 0, ColorpickerButton.AbsolutePosition.Y + ColorpickerButton.AbsoluteSize.Y + GuiInset)

                    ColorpickerWindow.Parent = Library.Holder.Instance
                    ColorpickerWindow.Visible = true
                    Items["ColorpickerWindow"]:Tween({Position = UDim2.new(0, ColorpickerButton.AbsolutePosition.X, 0, ColorpickerButton.AbsolutePosition.Y + ColorpickerButton.AbsoluteSize.Y + 10 + GuiInset)})

                    Items["ColorpickerWindow"]:FadeDescendants(true, function()
                        Debounce = false
                    end)

                    for Index, Value in Library.OpenFrames do
                        if Value ~= IsSettings then
                            Value:SetOpen(false)
                        end
                    end

                    Library.OpenFrames[Colorpicker] = Colorpicker
                else
                    Items["ColorpickerWindow"]:Tween({Position = UDim2.new(0, ColorpickerButton.AbsolutePosition.X, 0, ColorpickerButton.AbsolutePosition.Y + ColorpickerButton.AbsoluteSize.Y - 10 + GuiInset)})
                    Items["ColorpickerWindow"]:FadeDescendants(false, function()
                        ColorpickerWindow.Parent = Library.UnusedHolder.Instance
                        Debounce = false
                    end)

                    if Library.OpenFrames[Colorpicker] then
                        Library.OpenFrames[Colorpicker] = nil
                    end
                end

                local Descendants = ColorpickerWindow:GetDescendants()
                table.insert(Descendants, ColorpickerWindow)

                for Index, Value in Descendants do
                    if Value.ClassName:find("UI") then
                        continue
                    end

                    if IsSettings then
                        Value.ZIndex = Colorpicker.IsOpen and Library.ZIndexOrder.ColorpickerWindow + 4 or 1
                    else
                        Value.ZIndex = Colorpicker.IsOpen and Library.ZIndexOrder.ColorpickerWindow or 1
                    end
                end
            end

            local SlidingPalette = false
            local PaletteChanged

            function Colorpicker:SlidePalette(Input)
                if not Input or not SlidingPalette then
                    return
                end

                local ValueX = math.clamp(1 - (Input.Position.X - Items["Palette"].Instance.AbsolutePosition.X) / Items["Palette"].Instance.AbsoluteSize.X, 0, 1)
                local ValueY = math.clamp(1 - (Input.Position.Y - Items["Palette"].Instance.AbsolutePosition.Y) / Items["Palette"].Instance.AbsoluteSize.Y, 0, 1)

                Colorpicker.Saturation = ValueX
                Colorpicker.Value = ValueY

                local SlideX = math.clamp((Input.Position.X - Items["Palette"].Instance.AbsolutePosition.X) / Items["Palette"].Instance.AbsoluteSize.X, 0, 0.98)
                local SlideY = math.clamp((Input.Position.Y - Items["Palette"].Instance.AbsolutePosition.Y) / Items["Palette"].Instance.AbsoluteSize.Y, 0, 0.98)

                Items["PaletteDragger"]:Tween({Position = UDim2.new(SlideX, 0, SlideY, 0)}, TweenInfo.new(Library.Animation.Time, Enum.EasingStyle.Quart, Enum.EasingDirection.Out))
                Colorpicker:Update()
            end

            local SlidingHue = false
            local HueChanged

            function Colorpicker:SlideHue(Input)
                if not Input or not SlidingHue then
                    return
                end

                local ValueY = math.clamp((Input.Position.Y - Items["Hue"].Instance.AbsolutePosition.Y) / Items["Hue"].Instance.AbsoluteSize.Y, 0, 1)

                Colorpicker.Hue = ValueY

                local SlideY = math.clamp((Input.Position.Y - Items["Hue"].Instance.AbsolutePosition.Y) / Items["Hue"].Instance.AbsoluteSize.Y, 0, 0.985)

                Items["HueDragger"]:Tween({Position = UDim2.new(0, 0, SlideY, 0)}, TweenInfo.new(Library.Animation.Time, Enum.EasingStyle.Quart, Enum.EasingDirection.Out))
                Colorpicker:Update()
            end

            local SlidingAlpha = false
            local AlphaChanged

            function Colorpicker:SlideAlpha(Input)
                if not Input or not SlidingAlpha then
                    return
                end

                local ValueX = math.clamp((Input.Position.X - Items["Alpha"].Instance.AbsolutePosition.X) / Items["Alpha"].Instance.AbsoluteSize.X, 0, 1)

                Colorpicker.Alpha = ValueX

                local SlideX = math.clamp((Input.Position.X - Items["Alpha"].Instance.AbsolutePosition.X) / Items["Alpha"].Instance.AbsoluteSize.X, 0, 0.98)

                Items["AlphaDragger"]:Tween({Position = UDim2.new(SlideX, 0, 0, 0)}, TweenInfo.new(Library.Animation.Time, Enum.EasingStyle.Quart, Enum.EasingDirection.Out))
                Colorpicker:Update(true)
            end

            function Colorpicker:Set(Color, Alpha)
                if type(Color) == "table" then
                    Color = Color3.fromRGB(Color[1], Color[2], Color[3])
                elseif type(Color) == "string" then
                    Color = Color3.fromHex(Color)
                else
                    Color = Color
                end

                Colorpicker.Hue, Colorpicker.Saturation, Colorpicker.Value = Color:ToHSV()
                Colorpicker.Alpha = math.clamp(tonumber(Alpha) or 0, 0, 1)

                local PaletteValueX = math.clamp(1 - Colorpicker.Saturation, 0, 0.985)
                local PaletteValueY = math.clamp(1 - Colorpicker.Value, 0, 0.985)

                local AlphaPositionX = math.clamp(Colorpicker.Alpha, 0, 0.99)

                local HuePositionY = math.clamp(Colorpicker.Hue, 0, 0.98)

                Items["PaletteDragger"]:Tween({Position = UDim2.new(PaletteValueX, 0, PaletteValueY, 0)}, TweenInfo.new(Library.Animation.Time, Enum.EasingStyle.Quart, Enum.EasingDirection.Out))
                Items["HueDragger"]:Tween({Position = UDim2.new(0, 0, HuePositionY, 0)}, TweenInfo.new(Library.Animation.Time, Enum.EasingStyle.Quart, Enum.EasingDirection.Out))
                Items["AlphaDragger"]:Tween({Position = UDim2.new(AlphaPositionX, 0, 0, 0)}, TweenInfo.new(Library.Animation.Time, Enum.EasingStyle.Quart, Enum.EasingDirection.Out))
                Colorpicker:Update()
            end

            Items["ColorpickerButton"]:Connect("MouseButton1Down", function()
                Colorpicker:SetOpen(not Colorpicker.IsOpen)
            end)

            Items["Palette"]:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    SlidingPalette = true

                    Colorpicker:SlidePalette(Input)

                    if PaletteChanged then
                        return
                    end

                    PaletteChanged = Input.Changed:Connect(function()
                        if Input.UserInputState == Enum.UserInputState.End then
                            SlidingPalette = false

                            PaletteChanged:Disconnect()
                            PaletteChanged = nil
                        end
                    end)
                end
            end)

            Items["Hue"]:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    SlidingHue = true

                    Colorpicker:SlideHue(Input)

                    if HueChanged then
                        return
                    end

                    HueChanged = Input.Changed:Connect(function()
                        if Input.UserInputState == Enum.UserInputState.End then
                            SlidingHue = false

                            HueChanged:Disconnect()
                            HueChanged = nil
                        end
                    end)
                end
            end)

            Items["Alpha"]:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    SlidingAlpha = true

                    Colorpicker:SlideAlpha(Input)

                    if AlphaChanged then
                        return
                    end

                    AlphaChanged = Input.Changed:Connect(function()
                        if Input.UserInputState == Enum.UserInputState.End then
                            SlidingAlpha = false

                            AlphaChanged:Disconnect()
                            AlphaChanged = nil
                        end
                    end)
                end
            end)

            Items["Input"]:Connect("FocusLost", function()
                local RGBText = Items["Input"].Instance.Text
                local R, G, B = RGBText:match("(%d+),%s*(%d+),%s*(%d+)")
                R, G, B = tonumber(R), tonumber(G), tonumber(B)

                Colorpicker:Set({R, G, B}, Colorpicker.Alpha)
            end)

            Library:Connect(UserInputService.InputChanged, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch then
                    if SlidingPalette then
                        Colorpicker:SlidePalette(Input)
                    end

                    if SlidingHue then
                        Colorpicker:SlideHue(Input)
                    end

                    if SlidingAlpha then
                        Colorpicker:SlideAlpha(Input)
                    end
                end
            end)

            Library:Connect(UserInputService.InputBegan, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    if Colorpicker.IsOpen then
                        if Items["ColorpickerWindow"]:IsMouseOverFrame() then
                            return
                        end

                        Colorpicker:SetOpen(false)
                    end
                end
            end)

            if Data.Default then
                Colorpicker:Set(Data.Default, Data.Alpha)
            end

            SetFlags[Colorpicker.Flag] = function(Value, Alpha)
                Colorpicker:Set(Value, Alpha)
            end

            return Colorpicker, Items
        end

        Library.CreateKeybind = function(Self, Data)
            local Keybind = {
                Flag = Data.Flag,
                IsOpen = false,

                Key = "",
                Mode = "",
                Value = "",

                Toggled = false,
                Picking = false,

                Items = { },
            }

            local Items = { } do
                Items["KeyButton"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Data.Parent.Instance,
                    TextColor3 = Library.Theme["Text"],
                    TextTransparency = 0.5,
                    Text = "Space",
                    AutoButtonColor = false,
                    Size = UDim2.new(0, 0, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({TextColor3 = 'Text'})

                Library:FitText(Items["KeyButton"].Instance, 24)

                Items["Icon"] = Library:Create("ImageLabel", {
                    Name = "\0",
                    Parent = Items["KeyButton"].Instance,
                    ImageTransparency = 0.5,
                    Image = "rbxassetid://123270284055054",
                    BackgroundTransparency = 1,
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(0, -6, 0.5, 0),
                    Size = UDim2.new(0, 16, 0, 16),
                    BorderSizePixel = 0
                }):AddToTheme({ImageColor3 = 'Text'})

                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["KeyButton"].Instance,
                    PaddingLeft = UDim.new(0, 24)
                })

                Items["KeybindWindow"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Library.UnusedHolder.Instance,
                    Visible = false,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Position = UDim2.new(0, 40, 0, 563),
                    Size = UDim2.new(0, 222, 0, 75),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Background"]
                }):AddToTheme({BackgroundColor3 = 'Background'})

                Library:Create("UICorner", {
                    Name = "\0",
                    Parent = Items["KeybindWindow"].Instance
                })

                Keybind.Items = Items
            end

            Keybind.Holder = Items["KeybindWindow"]

            local Debounce = false
            local KeybindWindow = Items["KeybindWindow"].Instance
            local KeyButton = Items["KeyButton"].Instance

            local IsSettings = Data.Section and Data.Section.IsSettings

            local ListItem

            local function RefreshListItem()
                if ListItem then
                    ListItem:Set(Data.Name or Keybind.Flag, Keybind.Value)
                    ListItem:SetStatus(Keybind.Toggled == true and Keybind.Value ~= "None")
                end
            end

            function Keybind:AttachList(List)
                if ListItem or Data.NoList then
                    return
                end

                ListItem = List:Add(Data.Name or Keybind.Flag, Keybind.Value)
                RefreshListItem()
            end

            function Keybind:SetOpen(Bool)
                if Debounce then
                    return
                end

                Keybind.IsOpen = Bool

                Debounce = true

                if Keybind.IsOpen then
                    KeybindWindow.Position = UDim2.new(0, KeyButton.AbsolutePosition.X, 0, KeyButton.AbsolutePosition.Y + KeyButton.AbsoluteSize.Y + GuiInset)

                    KeybindWindow.Parent = Library.Holder.Instance
                    KeybindWindow.Visible = true
                    Items["KeybindWindow"]:Tween({Position = UDim2.new(0, KeyButton.AbsolutePosition.X, 0, KeyButton.AbsolutePosition.Y + KeyButton.AbsoluteSize.Y + 10 + GuiInset)})

                    Items["KeybindWindow"]:FadeDescendants(true, function()
                        Debounce = false
                    end)

                    for Index, Value in Library.OpenFrames do
                        if Value ~= IsSettings then
                            Value:SetOpen(false)
                        end
                    end

                    Library.OpenFrames[Keybind] = Keybind
                else
                    Items["KeybindWindow"]:Tween({Position = UDim2.new(0, KeyButton.AbsolutePosition.X, 0, KeyButton.AbsolutePosition.Y + KeyButton.AbsoluteSize.Y - 10 + GuiInset)})
                    Items["KeybindWindow"]:FadeDescendants(false, function()
                        Items["KeybindWindow"].Instance.Parent = Library.UnusedHolder.Instance
                        Debounce = false
                    end)

                    if Library.OpenFrames[Keybind] then
                        Library.OpenFrames[Keybind] = nil
                    end
                end

                local Descendants = KeybindWindow:GetDescendants()
                table.insert(Descendants, KeybindWindow)

                for Index, Value in Descendants do
                    if Value.ClassName:find("UI") then
                        continue
                    end

                    if IsSettings then
                        Value.ZIndex = Keybind.IsOpen and Library.ZIndexOrder.KeybindWindow or 1
                    else
                        Value.ZIndex = Keybind.IsOpen and Library.ZIndexOrder.KeybindWindow + 1 or 1
                    end
                end
            end

            function Keybind:SetMode(Mode)
                Flags[Keybind.Flag] = {
                    Mode = Keybind.Mode,
                    Key = Keybind.Key,
                    Toggled = Keybind.Toggled
                }

                RefreshListItem()

                if Data.Callback then
                    Library:SafeCall(Data.Callback, Keybind.Toggled)
                end
            end

            local ModeDropdown = Library:Dropdown({
                Name = "Mode",
                Flag = Keybind.Flag .. "ModeDropdown",
                Parent = Items["KeybindWindow"],
                Items = { "Toggle", "Hold", "Always" },
                Default = "Toggle",
                Callback = function(Value)
                    Keybind.Mode = Value

                    Keybind:SetMode(Value)

                    if Value == "Always" then
                        Keybind:Press(true)
                    end
                end
            })

            ModeDropdown.Items.Dropdown.Instance.Position = UDim2.new(0, 10, 0, 10)
            ModeDropdown.Items.Dropdown.Instance.Size = UDim2.new(1, -20, 0, 55)

            function Keybind:Press(Bool)
                if Keybind.Mode == "Toggle" then
                    Keybind.Toggled = not Keybind.Toggled
                elseif Keybind.Mode == "Hold" then
                    Keybind.Toggled = Bool
                elseif Keybind.Mode == "Always" then
                    Keybind.Toggled = true
                end

                RefreshListItem()

                Flags[Keybind.Flag] = {
                    Mode = Keybind.Mode,
                    Key = Keybind.Key,
                    Toggled = Keybind.Toggled
                }

                if Data.Callback then
                    Library:SafeCall(Data.Callback, Keybind.Toggled)
                end
            end

            function Keybind:Set(Key)
                if string.find(tostring(Key), "Enum") then
                    Keybind.Key = tostring(Key)

                    Key = Key.Name == "Backspace" and "None" or Key.Name

                    local KeyString = Keys[Keybind.Key] or string.gsub(Key, "Enum.", "") or "None"
                    local TextToDisplay = string.gsub(string.gsub(KeyString, "KeyCode.", ""), "UserInputType.", "") or "None"

                    Keybind.Value = TextToDisplay
                    Items["KeyButton"].Instance.Text = TextToDisplay

                    Flags[Keybind.Flag] = {
                        Mode = Keybind.Mode,
                        Key = Keybind.Key,
                        Toggled = Keybind.Toggled
                    }

                    if Data.Callback then
                        Library:SafeCall(Data.Callback, Keybind.Toggled)
                    end

                elseif type(Key) == "table" then
                    local RealKey = Key.Key == "Backspace" and "None" or Key.Key
                    Keybind.Key = tostring(Key.Key)

                    if Key.Mode then
                        Keybind.Mode = Key.Mode
                        Keybind:SetMode(Key.Mode)
                    else
                        Keybind.Mode = "Toggle"
                        Keybind:SetMode("Toggle")
                    end

                    local KeyString = Keys[Keybind.Key] or string.gsub(tostring(RealKey), "Enum.", "") or RealKey
                    local TextToDisplay = KeyString and string.gsub(string.gsub(KeyString, "KeyCode.", ""), "UserInputType.", "") or "None"

                    TextToDisplay = string.gsub(string.gsub(KeyString, "KeyCode.", ""), "UserInputType.", "")

                    Keybind.Value = TextToDisplay
                    Items["KeyButton"].Instance.Text = TextToDisplay

                    if Data.Callback then
                        Library:SafeCall(Data.Callback, Keybind.Toggled)
                    end

                elseif table.find({"Toggle", "Hold", "Always"}, Key) then
                    Keybind.Mode = Key
                    Keybind:SetMode(Key)

                    if Data.Callback then
                        Library:SafeCall(Data.Callback, Keybind.Toggled)
                    end
                end

                Keybind.Picking = false
                RefreshListItem()
            end

            Items["KeyButton"]:Connect("MouseButton1Click", function()
                Keybind.Picking = true

                Items["KeyButton"].Instance.Text = ". . ."

                local InputBegan
                InputBegan = Library:Connect(UserInputService.InputBegan, function(Input)
                    if Input.UserInputType == Enum.UserInputType.Keyboard then
                        Keybind:Set(Input.KeyCode)
                    else
                        Keybind:Set(Input.UserInputType)
                    end

                    InputBegan:Disconnect()
                    InputBegan = nil
                end)
            end)

            Library:Connect(UserInputService.InputBegan, function(Input, GPE)
                if Keybind.Value == "None" then
                    return
                end

                if not GPE then
                    if tostring(Input.KeyCode) == Keybind.Key then
                        if Keybind.Mode == "Toggle" then
                            Keybind:Press()
                        elseif Keybind.Mode == "Hold" then
                            Keybind:Press(true)
                        elseif Keybind.Mode == "Always" then
                            Keybind:Press(true)
                        end
                    elseif tostring(Input.UserInputType) == Keybind.Key then
                        if Keybind.Mode == "Toggle" then
                            Keybind:Press()
                        elseif Keybind.Mode == "Hold" then
                            Keybind:Press(true)
                        elseif Keybind.Mode == "Always" then
                            Keybind:Press(true)
                        end
                    end
                end
            end)

            Library:Connect(UserInputService.InputEnded, function(Input, GPE)
                if GPE then
                    return
                end

                if Keybind.Value == "None" then
                    return
                end

                if tostring(Input.KeyCode) == Keybind.Key then
                    if Keybind.Mode == "Hold" then
                        Keybind:Press(false)
                    elseif Keybind.Mode == "Always" then
                        Keybind:Press(true)
                    end
                elseif tostring(Input.UserInputType) == Keybind.Key then
                    if Keybind.Mode == "Hold" then
                        Keybind:Press(false)
                    elseif Keybind.Mode == "Always" then
                        Keybind:Press(true)
                    end
                end
            end)

            Items["KeyButton"]:Connect("MouseButton2Down", function()
                Keybind:SetOpen(not Keybind.IsOpen)
            end)

            Library:Connect(UserInputService.InputBegan, function(Input)
                local Type = Input.UserInputType
                if Type ~= Enum.UserInputType.MouseButton1 and Type ~= Enum.UserInputType.MouseButton2 and Type ~= Enum.UserInputType.Touch then
                    return
                end

                if not Keybind.IsOpen then
                    return
                end

                if Items["KeybindWindow"]:IsMouseOverFrame() or Items["KeyButton"]:IsMouseOverFrame() then
                    return
                end

                -- the mode option list is parented outside the popup
                if ModeDropdown.IsOpen and ModeDropdown.Holder:IsMouseOverFrame() then
                    return
                end

                if ModeDropdown.IsOpen then
                    ModeDropdown:SetOpen(false)
                end

                Keybind:SetOpen(false)
            end)

            if Data.Default then
                Keybind:Set({
                    Mode = Data.Mode or "Toggle",
                    Key = Data.Default,
                })
            end

            SetFlags[Keybind.Flag] = function(Value)
                Keybind:Set(Value)
            end

            table.insert(Library.Keybinds, Keybind)
            if Library.KeyList then
                Keybind:AttachList(Library.KeyList)
            end

            return Keybind, Items
        end

        -- shared card style for the watermark, keybind list, preview and notifications
        Library.MakePanel = function(Self, Parent, Radius)
            local Panel = Library:Create("Frame", {
                Name = "\0",
                Parent = Parent,
                BorderSizePixel = 0,
                BackgroundTransparency = 0.08,
                BackgroundColor3 = Library.Theme["Background"]
            }):AddToTheme({BackgroundColor3 = 'Background'})

            Library:Create("UICorner", {Name = "\0", Parent = Panel.Instance, CornerRadius = UDim.new(0, Radius or 12)})

            return Panel
        end

        Library.MakeText = function(Self, Parent, Text, ThemeKey, TextSize)
            local Label = Library:Create("TextLabel", {
                Name = "\0",
                FontFace = Library.Font,
                Parent = Parent,
                Text = Text,
                TextColor3 = Library.Theme[ThemeKey],
                TextXAlignment = Enum.TextXAlignment.Left,
                BackgroundTransparency = 1,
                BorderSizePixel = 0
            }):AddToTheme({TextColor3 = ThemeKey})

            -- set after Create, which forces Library.FontSize for a TextSize property
            Label.Instance.TextSize = TextSize or Library.FontSize
            return Label
        end

        Library.Notification = function(Self, Name, Description, Duration)
            Duration = Duration or 3
            local Width = 280
            local SlideInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

            -- clips the card while it slides in from the right
            local Slot = Library:Create("Frame", {
                Name = "\0",
                Parent = Library.NotifHolder.Instance,
                Size = UDim2.fromOffset(Width + 2, 0),
                BackgroundTransparency = 1,
                ClipsDescendants = true,
                BorderSizePixel = 0
            })

            local Card = Library:MakePanel(Slot.Instance, 10)
            Card.Instance.Position = UDim2.fromOffset(Width + 2, 1)
            Card.Instance.Size = UDim2.fromOffset(Width, 0)
            Card.Instance.AutomaticSize = Enum.AutomaticSize.Y
            Library:Create("UIListLayout", {Name = "\0", Parent = Card.Instance, SortOrder = Enum.SortOrder.LayoutOrder})

            local Body = Library:Create("Frame", {Name = "\0", Parent = Card.Instance, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = 1})
            Library:Create("UIPadding", {Name = "\0", Parent = Body.Instance, PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12)})

            local Icon = Library:Create("ImageLabel", {Name = "\0", Parent = Body.Instance, Image = Library.Logo, Size = UDim2.fromOffset(28, 28), BackgroundTransparency = 1, BorderSizePixel = 0})
            Library:Create("UICorner", {Name = "\0", Parent = Icon.Instance, CornerRadius = UDim.new(1, 0)})

            local Column = Library:Create("Frame", {Name = "\0", Parent = Body.Instance, Position = UDim2.fromOffset(40, 0), Size = UDim2.new(1, -40, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, BorderSizePixel = 0})
            Library:Create("UIListLayout", {Name = "\0", Parent = Column.Instance, Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder})

            for Order, Line in { {Name, "Text", 16}, {Description, "Inactive Text", 14} } do
                local Text = tostring(Line[1] or "")
                if Text ~= "" then
                    local Label = Library:MakeText(Column.Instance, Text, Line[2], Line[3])
                    Label.Instance.Size = UDim2.new(1, 0, 0, 0)
                    Label.Instance.AutomaticSize = Enum.AutomaticSize.Y
                    Label.Instance.TextWrapped = true
                    Label.Instance.LayoutOrder = Order
                end
            end

            local Track = Library:Create("Frame", {Name = "\0", Parent = Card.Instance, Size = UDim2.new(1, 0, 0, 6), BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = 2})
            local Bar = Library:Create("Frame", {Name = "\0", Parent = Track.Instance, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -24, 0, 2), BorderSizePixel = 0, BackgroundColor3 = Library.Theme["Accent"]}):AddToTheme({BackgroundColor3 = 'Accent'})
            Library:Create("UICorner", {Name = "\0", Parent = Bar.Instance, CornerRadius = UDim.new(1, 0)})

            task.spawn(function()
                task.wait() -- let AutomaticSize measure the card
                if not Slot.Instance.Parent then
                    return
                end

                Slot:Tween({Size = UDim2.fromOffset(Width + 2, Card.Instance.AbsoluteSize.Y + 2)}, SlideInfo)
                Card:Tween({Position = UDim2.fromOffset(1, 1)}, SlideInfo)
                Bar:Tween({Size = UDim2.fromOffset(0, 2)}, TweenInfo.new(Duration, Enum.EasingStyle.Linear))

                task.wait(Duration)
                if not Slot.Instance.Parent then
                    return
                end

                Card:Tween({Position = UDim2.fromOffset(Width + 2, 1)}, SlideInfo)
                task.wait(0.3)
                Slot:Tween({Size = UDim2.fromOffset(Width + 2, 0)}, SlideInfo)
                task.wait(0.5)
                Slot.Instance:Destroy()
            end)
        end

        Library.Watermark = function(Self, Params)
            if Library.WatermarkInstance then
                return Library.WatermarkInstance
            end

            Params = Params or { }

            local Watermark = {
                Name = Params.Name or Params.name or "Watermark",
                Logo = Params.Logo or Params.logo or Library.Logo,
                Items = { }
            }

            local Items = { } do
                Items["Watermark"] = Library:MakePanel(Library.Holder.Instance, 12)
                local Panel = Items["Watermark"].Instance
                Panel.BackgroundTransparency = 0.12
                Panel.Size = UDim2.fromOffset(0, 40)
                Panel.AutomaticSize = Enum.AutomaticSize.X
                Items["Watermark"]:MakeDraggable()
                Library:AddScale(Panel)

                Library:Create("UIPadding", {Name = "\0", Parent = Panel, PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 14)})
                Library:Create("UIListLayout", {Name = "\0", Parent = Panel, FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 14), SortOrder = Enum.SortOrder.LayoutOrder})

                Items["Logo"] = Library:Create("ImageLabel", {Name = "\0", Parent = Panel, Image = Watermark.Logo, Size = UDim2.fromOffset(22, 22), BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = 1})
                Library:Create("UICorner", {Name = "\0", Parent = Items["Logo"].Instance, CornerRadius = UDim.new(1, 0)})

                Items["Title"] = Library:MakeText(Panel, Watermark.Name, "Text", 15)
                Items["Title"].Instance.Size = UDim2.new(0, 0, 1, 0)
                Items["Title"].Instance.LayoutOrder = 2
                Library:FitText(Items["Title"].Instance, 0)

                Library:Create("Frame", {Name = "\0", Parent = Panel, Size = UDim2.fromOffset(1, 20), BorderSizePixel = 0, BackgroundTransparency = 0.75, BackgroundColor3 = Library.Theme["Inactive Text"], LayoutOrder = 3}):AddToTheme({BackgroundColor3 = 'Inactive Text'})

                Items["Stats"] = Library:Create("Frame", {Name = "\0", Parent = Panel, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = 4})
                Library:Create("UIListLayout", {Name = "\0", Parent = Items["Stats"].Instance, FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 14), SortOrder = Enum.SortOrder.LayoutOrder})

                for Order, Key in { "FPS", "Ping" } do
                    Items[Key] = Library:MakeText(Items["Stats"].Instance, "", "Text", 15)
                    Items[Key].Instance.RichText = true
                    Items[Key].Instance.TextColor3 = Color3.fromRGB(255, 255, 255)
                    Items[Key]:ChangeItemTheme({TextColor3 = function() return Color3.fromRGB(255, 255, 255) end}) -- stays white on theme change
                    Items[Key].Instance.Size = UDim2.new(0, 0, 0, 17)
                    Items[Key].Instance.AutomaticSize = Enum.AutomaticSize.X
                    Items[Key].Instance.LayoutOrder = Order
                end

                Watermark.Items = Items
            end

            function Watermark:SetVisibility(Bool)
                Items["Watermark"].Instance.Visible = Bool
            end

            function Watermark:SetText(Text)
                Items["Title"].Instance.Text = tostring(Text)
            end

            function Watermark:SetMeta(Text)
                Items["Ping"].Instance.Text = tostring(Text)
            end

            local Frames = 0
            local Last = os.clock()

            local function SetStat(Label, Name, Value)
                Label.Instance.Text = string.format('%s <font color="#FFFFFF">%s</font>', Name, Value)
            end

            SetStat(Items["FPS"], "FPS", 0)
            SetStat(Items["Ping"], "PING", "0ms")

            Library:Connect(RunService.RenderStepped, function()
                Frames += 1

                local Now = os.clock()
                if Now - Last < 1 then
                    return
                end

                local Fps = math.floor(Frames / (Now - Last) + 0.5)
                Frames = 0
                Last = Now

                local Ok, Ping = pcall(function()
                    return math.floor(LocalPlayer:GetNetworkPing() * 1000)
                end)

                SetStat(Items["FPS"], "FPS", Fps)
                SetStat(Items["Ping"], "PING", (Ok and Ping or 0) .. "ms")
            end)

            -- bottom centre, stored as pure offsets because MakeDraggable only reads offsets
            task.defer(function()
                local Gui = Items["Watermark"].Instance
                task.wait()
                if Gui.Parent then
                    local Screen = Gui.Parent.AbsoluteSize
                    Gui.Position = UDim2.fromOffset((Screen.X - Gui.AbsoluteSize.X) / 2, Screen.Y - Gui.AbsoluteSize.Y - 10)
                end
            end)

            Library:WithGameName(function(GameName)
                local Gui = Items["Watermark"].Instance
                if not Gui.Parent then
                    return
                end
                local Screen = Gui.Parent.AbsoluteSize
                local Centred = math.abs(Gui.AbsolutePosition.X + Gui.AbsoluteSize.X / 2 - Screen.X / 2) < 4

                Watermark:SetText(Watermark.Name)
                task.wait(0.2)

                if Centred and Gui.Parent then
                    Gui.Position = UDim2.new(0, (Screen.X - Gui.AbsoluteSize.X) / 2, Gui.Position.Y.Scale, Gui.Position.Y.Offset)
                end
            end)

            Library.WatermarkInstance = Watermark
            return setmetatable(Watermark, Library)
        end

        -- scale shared by the floating panels ("Windows Scale")
        Library.AddScale = function(Self, Parent)
            local Scale = Library:Create("UIScale", {Parent = Parent, Scale = Library.WindowScale})
            table.insert(Library.Scales, Scale.Instance)
            return Scale.Instance
        end

        Library.SetWindowScale = function(Self, Value)
            Library.WindowScale = math.clamp(tonumber(Value) or 1, 0.5, 1)
            Flags.WindowScale = Library.WindowScale
            for _, Scale in Library.Scales do
                Scale.Scale = Library.WindowScale
            end
        end
        SetFlags.WindowScale = function(Value) Library:SetWindowScale(Value) end

        -- calls back with the place name; never called if Roblox cannot provide one
        Library.WithGameName = function(Self, Callback)
            task.spawn(function()
                local Ok, Info = pcall(function()
                    return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
                end)

                if Ok and Info and Info.Name and Library and Library.Holder.Instance.Parent then
                    local Name = Info.Name
                    local Cut = (utf8.len(Name) or 0) > 28 and utf8.offset(Name, 27)
                    Callback(Cut and (string.sub(Name, 1, Cut - 1) .. "...") or Name)
                end
            end)
        end

        -- a line between two points, used for icons that need no image asset
        local function Stroke(Parent, X1, Y1, X2, Y2, ThemeKey)
            local DX, DY = X2 - X1, Y2 - Y1
            local Line = Library:Create("Frame", {
                Name = "\0",
                Parent = Parent,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromOffset((X1 + X2) / 2, (Y1 + Y2) / 2),
                Size = UDim2.fromOffset(math.sqrt(DX * DX + DY * DY), 1.5),
                Rotation = math.deg(math.atan2(DY, DX)),
                BorderSizePixel = 0,
                BackgroundColor3 = Library.Theme[ThemeKey or "Inactive Text"]
            }):AddToTheme({BackgroundColor3 = ThemeKey or "Inactive Text"})
            return Line
        end

        local function Box(Parent, X, Y, Width, Height, Radius, ThemeKey)
            local Frame = Library:Create("Frame", {Name = "\0", Parent = Parent, Position = UDim2.fromOffset(X, Y), Size = UDim2.fromOffset(Width, Height), BackgroundTransparency = 1, BorderSizePixel = 0})
            Library:Create("UICorner", {Name = "\0", Parent = Frame.Instance, CornerRadius = UDim.new(0, Radius)})
            Library:Create("UIStroke", {Name = "\0", Parent = Frame.Instance, Thickness = 1.5, Color = Library.Theme[ThemeKey or "Inactive Text"]}):AddToTheme({Color = ThemeKey or "Inactive Text"})
        end

        -- 18x18 row icons
        local function Chevron(Parent, XOffset)
            return Library:Create("ImageLabel", {
                Name = "\0",
                Parent = Parent,
                Image = "rbxassetid://73883327119089", -- the reference library's dropdown arrow
                ImageColor3 = Library.Theme["Inactive Text"],
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, XOffset, 0.5, 0),
                Size = UDim2.fromOffset(14, 14),
                Rotation = -90,
                BackgroundTransparency = 1,
                BorderSizePixel = 0
            }):AddToTheme({ImageColor3 = "Inactive Text"})
        end

        Library.MakeArrow = function(Self, Parent)
            local Arrow = Library:Create("Frame", {Name = "\0", Parent = Parent, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(8, 12), BackgroundTransparency = 1, BorderSizePixel = 0})
            for _, Stroke in { {4, 45}, {8, -45} } do
                Library:Create("Frame", {Name = "\0", Parent = Arrow.Instance, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(4, Stroke[1]), Size = UDim2.fromOffset(7, 1), Rotation = Stroke[2], BorderSizePixel = 0, BackgroundColor3 = Library.Theme["Inactive Text"]}):AddToTheme({BackgroundColor3 = 'Inactive Text'})
            end
            return Arrow
        end

        Library.MakeCloseButton = function(Self, Parent, OnClose)
            local Button = Library:Create("TextButton", {Name = "\0", Parent = Parent, Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 8), Size = UDim2.fromOffset(24, 24), BackgroundTransparency = 1, BorderSizePixel = 0})
            Stroke(Button.Instance, 7, 7, 17, 17)
            Stroke(Button.Instance, 17, 7, 7, 17)
            Button:Connect("MouseButton1Down", OnClose)
        end

        local function Avatar(Parent, Size, Position)
            local Image = Library:Create("ImageLabel", {
                Name = "\0",
                Parent = Parent,
                Image = "rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=150&h=150",
                Position = Position,
                Size = UDim2.fromOffset(Size, Size),
                BorderSizePixel = 0,
                BackgroundColor3 = Library.Theme["Inline"]
            }):AddToTheme({BackgroundColor3 = "Inline"})
            Library:Create("UICorner", {Name = "\0", Parent = Image.Instance, CornerRadius = UDim.new(1, 0)})
        end

        local function Truncated(Parent, Text, ThemeKey, TextSize, Position, Size)
            local Label = Library:MakeText(Parent, Text, ThemeKey, TextSize)
            Label.Instance.Position = Position
            Label.Instance.Size = Size
            Label.Instance.TextTruncate = Enum.TextTruncate.AtEnd
            return Label
        end

        local function Raise(Root, ZIndex)
            Root.ZIndex = ZIndex
            for _, Child in Root:GetDescendants() do
                if Child:IsA("GuiObject") then
                    Child.ZIndex = ZIndex + 1
                end
            end
        end

        local function IsClick(Input)
            return Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch
        end

        local MENU_TRANSPARENCY = 0.12 -- profile menu and scale flyout

        -- popup panel that swallows clicks so nothing underneath reacts
        local function Popup(Width, Height)
            local Panel = Library:MakePanel(Library.Holder.Instance, 12)
            Panel.Instance.BackgroundTransparency = 0.02
            Panel.Instance.Size = UDim2.fromOffset(Width, Height)
            Panel.Instance.Visible = false
            local Sink = Library:Create("TextButton", {Name = "\0", Parent = Panel.Instance, Text = "", AutoButtonColor = false, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0})
            return Panel, Sink.Instance
        end

        local function Row(Parent, Y, Height, NoHover)
            local Button = Library:Create("TextButton", {Name = "\0", Parent = Parent, Text = "", AutoButtonColor = false, Position = UDim2.fromOffset(6, Y), Size = UDim2.new(1, -12, 0, Height), BackgroundTransparency = 1, BorderSizePixel = 0, BackgroundColor3 = Library.Theme["Hovered Element"]}):AddToTheme({BackgroundColor3 = "Hovered Element"})
            Library:Create("UICorner", {Name = "\0", Parent = Button.Instance, CornerRadius = UDim.new(0, 8)})
            if not NoHover then
                Button:OnHover(function()
                    Button:Tween({BackgroundTransparency = 0.3}, TweenInfo.new(0.15))
                end, function()
                    Button:Tween({BackgroundTransparency = 1}, TweenInfo.new(0.15))
                end)
            end
            return Button
        end

        -- bottom-left profile card, its menu and the scale flyout
        Library.ProfileCard = function(Self, Window)
            local Main = Window.Items.MainFrame.Instance

            -- token-guarded fade/scale popup (same pattern as the old flyout, no snap-to-black)
            local function SmoothPopup(Width, Height)
                local Group = Library:Create("CanvasGroup", {
                    Name = "\0",
                    Parent = Library.PopupHolder.Instance,
                    Size = UDim2.fromOffset(Width, Height),
                    BackgroundColor3 = Library.Theme["Background"],
                    BackgroundTransparency = MENU_TRANSPARENCY,
                    BorderSizePixel = 0,
                    Visible = false,
                    GroupTransparency = 1
                }):AddToTheme({BackgroundColor3 = "Background"})
                Library:Create("UICorner", {Name = "\0", Parent = Group.Instance, CornerRadius = UDim.new(0, 12)})
                local Sink = Library:Create("TextButton", {Name = "\0", Parent = Group.Instance, Text = "", AutoButtonColor = false, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0})
                local Scale = Library:Create("UIScale", {Name = "\0", Parent = Group.Instance, Scale = 0.96})

                local Popup = { Handle = Group, Group = Group.Instance, Sink = Sink.Instance, Scale = Scale.Instance, Token = 0, IsOpen = false }

                function Popup:SetOpen(Bool)
                    if Popup.IsOpen == Bool then
                        return
                    end
                    Popup.IsOpen = Bool
                    Popup.Token += 1
                    local CurrentToken = Popup.Token
                    if Bool then
                        Popup.Group.Visible = true
                    end
                    if Bool then
                        Popup.Group.BackgroundTransparency = MENU_TRANSPARENCY
                    end
                    local Info = TweenInfo.new(Bool and 0.22 or 0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
                    local Fade = TweenService:Create(Popup.Group, Info, {GroupTransparency = Bool and 0 or 1})
                    TweenService:Create(Popup.Scale, Info, {Scale = (Popup.Fit or 1) * (Bool and 1 or 0.96)}):Play()
                    Fade.Completed:Once(function()
                        if Popup.Token == CurrentToken and not Bool then
                            Popup.Group.Visible = false
                        end
                    end)
                    Fade:Play()
                end

                return Popup
            end

            local Card = Row(Window.Items.Side.Instance, 0, 52, true)
            Card.Instance.AnchorPoint = Vector2.new(0, 1)
            Card.Instance.Position = UDim2.new(0, 8, 1, -8)
            Card.Instance.Size = UDim2.new(1, -16, 0, 52)
            Card.Instance.BackgroundTransparency = 1
            Avatar(Card.Instance, 36, UDim2.fromOffset(6, 8))
            Truncated(Card.Instance, LocalPlayer.DisplayName, "Text", 15, UDim2.fromOffset(50, 9), UDim2.new(1, -72, 0, 18))
            Truncated(Card.Instance, "@" .. LocalPlayer.Name, "Inactive Text", 13, UDim2.fromOffset(50, 27), UDim2.new(1, -72, 0, 16))
            local ProfileArrow = Library:MakeArrow(Card.Instance)
            ProfileArrow.Instance.AnchorPoint = Vector2.new(1, 0.5)
            ProfileArrow.Instance.Position = UDim2.new(1, -10, 0.5, 0)
            ProfileArrow.Instance.Rotation = 90

            local WIDTH, HEIGHT = 240, 364
            local Menu = SmoothPopup(WIDTH, HEIGHT)
            Avatar(Menu.Group, 52, UDim2.fromOffset(16, 14))
            Truncated(Menu.Group, LocalPlayer.DisplayName, "Text", 16, UDim2.fromOffset(80, 21), UDim2.new(1, -92, 0, 18))
            Truncated(Menu.Group, "@" .. LocalPlayer.Name, "Inactive Text", 14, UDim2.fromOffset(80, 41), UDim2.new(1, -92, 0, 18))

            local function Divider(Y)
                Library:Create("Frame", {Name = "\0", Parent = Menu.Group, Position = UDim2.fromOffset(14, Y), Size = UDim2.new(1, -28, 0, 1), BorderSizePixel = 0, BackgroundTransparency = 0.3, BackgroundColor3 = Library.Theme["Hovered Element"]}):AddToTheme({BackgroundColor3 = "Hovered Element"})
            end

            local Flyout = SmoothPopup(130, 172)
            local Scales = { {1, "100%"}, {0.9, "90%"}, {0.8, "80%"}, {0.7, "70%"}, {0.6, "60%"} }
            local Percent = { "100%", "90%", "80%", "70%", "60%" }
            local Choices = { MenuScale = Percent, WindowScale = Percent }
            local Values, Options = { }, { }
            local ActiveKey, ActiveY = "MenuScale", 0

            local function Current(Key)
                if Key == "MenuScale" then return math.floor(Window.Scale * 100 + 0.5) .. "%" end
                if Key == "WindowScale" then return math.floor(Library.WindowScale * 100 + 0.5) .. "%" end
                return ""
            end

            local Switches = { }
            local SwitchInfo = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
            local BindLabel
            local Picking = false

            local function Refresh()
                for Key, Label in Values do
                    Label.Instance.Text = Current(Key)
                end
                for Key, Switch in Switches do
                    local On = Flags[Key] == true
                    local Color = On and Library.Theme.Accent or Color3.fromRGB(255, 255, 255)
                    -- Refresh runs every frame, so only tween when something changed
                    if Switch.State ~= On or Switch.Color ~= Color then
                        local First = Switch.State == nil
                        local Flipped = not First and Switch.State ~= On
                        Switch.State, Switch.Color = On, Color
                        local Info = First and TweenInfo.new(0) or SwitchInfo
                        TweenService:Create(Switch.Knob, Info, {
                            AnchorPoint = Vector2.new(On and 1 or 0, 0.5),
                            Position = UDim2.new(On and 1 or 0, On and -3 or 3, 0.5, 0),
                            BackgroundTransparency = On and 0 or 0.6,
                            BackgroundColor3 = Color
                        }):Play()
                        TweenService:Create(Switch.Check, Info, {ImageTransparency = On and 0 or 1, Rotation = On and 0 or 180}):Play()
                        if Flipped then
                            TweenService:Create(Switch.Knob, TweenInfo.new(0.09, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, true), {Size = UDim2.fromOffset(18, 14)}):Play()
                        end
                    end
                end
                if BindLabel then
                    BindLabel.Text = Picking and ". . ." or (string.match(Library.MenuKeybind, "[^%.]+$") or "None")
                end
            end

            local function Choose(Value)
                for _, Option in Scales do
                    if Option[2] == Value then
                        if ActiveKey == "MenuScale" then
                            Window:SetScale(Option[1])
                        else
                            Library:SetWindowScale(Option[1])
                        end
                    end
                end
                Refresh()
            end

            for Index = 1, 5 do
                local Button = Row(Flyout.Group, 6 + (Index - 1) * 32, 32)
                local Label = Truncated(Button.Instance, "", "Text", 14, UDim2.fromOffset(12, 0), UDim2.new(1, -24, 1, 0))
                Options[Index] = { Button = Button, Label = Label }
                Button:Connect("MouseButton1Down", function()
                    local Value = Choices[ActiveKey][Index]
                    if Value then
                        Choose(Value)
                        Flyout:SetOpen(false) -- Pinned resets on the next open or tap
                    end
                end)
            end

            local function OpenFlyout(Key, Y)
                ActiveKey, ActiveY = Key, Y
                local List = Choices[Key]
                for Index, Option in Options do
                    Option.Button.Instance.Visible = List[Index] ~= nil
                    Option.Label.Instance.Text = List[Index] or ""
                end
                Flyout.Group.Size = UDim2.fromOffset(130, 12 + #List * 32)
                Flyout:SetOpen(true)
            end

            local RowIcons = {
                MenuScale = 116892295548280,
                WindowScale = 92273148690267,
                Preview = 132747267333053,
                Watermark = 92914705692411,
                KeybindList = 136550878216035,
                UIBind = 90685464830386,
                Chat = 114204479330188
            }

            local Pinned -- flyout opened by a tap; stays until tapped again
            local Hoverable = { } -- rows that open the flyout

            local function AddRow(Y, Key, Text, OnClick)
                local Button = Row(Menu.Group, Y, 36, Key ~= "MenuScale" and Key ~= "WindowScale")
                local Icon = Library:Create("Frame", {Name = "\0", Parent = Button.Instance, Position = UDim2.fromOffset(10, 9), Size = UDim2.fromOffset(18, 18), BackgroundTransparency = 1, BorderSizePixel = 0})
                Library:Create("ImageLabel", {Name = "\0", Parent = Icon.Instance, Image = "rbxthumb://type=Asset&id=" .. RowIcons[Key] .. "&w=150&h=150", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScaleType = Enum.ScaleType.Fit}):AddToTheme({ImageColor3 = "Text"})
                Truncated(Button.Instance, Text, "Text", 15, UDim2.fromOffset(42, 0), UDim2.new(0, 120, 1, 0))
                if Choices[Key] then
                    Values[Key] = Truncated(Button.Instance, "", "Text", 14, UDim2.new(1, -96, 0, 0), UDim2.new(0, 74, 1, 0))
                    Values[Key].Instance.TextXAlignment = Enum.TextXAlignment.Right
                    local Arrow = Library:MakeArrow(Button.Instance)
                    Arrow.Instance.AnchorPoint = Vector2.new(1, 0.5)
                    Arrow.Instance.Position = UDim2.new(1, -8, 0.5, 0)
                    Arrow.Instance.Rotation = 0
                end
                Button:Connect("MouseButton1Down", function(Input)
                    -- mobile passes the InputObject, desktop passes numbers
                    local Touch = typeof(Input) == "Instance" and Input.UserInputType == Enum.UserInputType.Touch
                    if OnClick then
                        Pinned = nil
                        Flyout:SetOpen(false)
                        OnClick()
                        Refresh()
                    elseif Touch and Pinned == Key and Flyout.IsOpen then
                        Pinned = nil
                        Flyout:SetOpen(false)
                    else
                        Pinned = Touch and Key or nil
                        OpenFlyout(Key, Y)
                    end
                end)
                if not OnClick then
                    Hoverable[Key] = Button.Instance
                    Button:Connect("MouseEnter", function()
                        if Menu.IsOpen and UserInputService:GetLastInputType() ~= Enum.UserInputType.Touch then
                            Pinned = nil
                            OpenFlyout(Key, Y)
                        end
                    end)
                end
                return Button
            end

            Divider(80)
            AddRow(86, "MenuScale", "Menu Scale")
            AddRow(122, "WindowScale", "Windows Scale")
            Divider(162)

            local function AddSwitch(Y, Key, Text, GetPanel)
                local Button = AddRow(Y, Key, Text, function()
                    local Value = not Flags[Key]
                    if SetFlags[Key] then
                        SetFlags[Key](Value)
                    else
                        Flags[Key] = Value
                    end
                    GetPanel():SetVisibility(Value)
                end)
                local Track = Library:Create("Frame", {Name = "\0", Parent = Button.Instance, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(40, 20), BorderSizePixel = 0, BackgroundTransparency = 0.1, BackgroundColor3 = Library.Theme["Element"]}):AddToTheme({BackgroundColor3 = "Element"})
                local Knob = Library:Create("Frame", {Name = "\0", Parent = Track.Instance, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), Size = UDim2.fromOffset(14, 14), BorderSizePixel = 0, BackgroundTransparency = 0.6, BackgroundColor3 = Color3.fromRGB(255, 255, 255)})
                for _, Frame in { Track, Knob } do
                    Library:Create("UICorner", {Name = "\0", Parent = Frame.Instance, CornerRadius = UDim.new(1, 0)})
                    Library:Create("UIGradient", {Name = "\0", Parent = Frame.Instance, Rotation = Frame == Knob and -180 or 0, Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(163, 163, 163))})
                end
                Library:Create("UIStroke", {Name = "\0", Parent = Track.Instance, Color = Library.Theme["Outline"], ApplyStrokeMode = Enum.ApplyStrokeMode.Border}):AddToTheme({Color = "Outline"})
                local Check = Library:Create("ImageLabel", {Name = "\0", Parent = Knob.Instance, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(10, 10), Image = "rbxassetid://74901569057026", ImageColor3 = Color3.fromRGB(0, 0, 0), ImageTransparency = 1, Rotation = 180, BackgroundTransparency = 1, BorderSizePixel = 0})
                Switches[Key] = { Knob = Knob.Instance, Check = Check.Instance }
            end

            AddSwitch(168, "Watermark", "Watermark", function()
                return Library:Watermark({Name = "Sentinel Hub"})
            end)
            AddSwitch(204, "KeybindList", "Keybinds List", function()
                return Library:KeybindList({Name = "Keybinds"})
            end)

            local Bind = AddRow(240, "UIBind", "UI Bind", function()
                Picking = true
            end)
            local BindText = Truncated(Bind.Instance, "", "Text", 14, UDim2.new(1, -110, 0, 0), UDim2.new(0, 100, 1, 0))
            BindText.Instance.TextXAlignment = Enum.TextXAlignment.Right
            BindLabel = BindText.Instance

            Library:Connect(UserInputService.InputBegan, function(Input)
                if not Picking or Input.UserInputType ~= Enum.UserInputType.Keyboard then
                    return
                end
                Picking = false
                local Key = Input.KeyCode
                if Key == Enum.KeyCode.Escape or Key == Enum.KeyCode.Backspace then
                    Refresh()
                    return
                end
                -- deferred so this same key press doesn't also toggle the menu
                task.defer(function()
                    if SetFlags.UIBind then
                        SetFlags.UIBind({Key = Key, Mode = "Toggle"})
                    end
                    Library.MenuKeybind = tostring(Key)
                    Refresh()
                end)
            end)

            Divider(280)
            AddRow(286, "Preview", "ESP Preview", function()
                local Preview = Window:ESPPreview()
                Preview:SetVisibility(not Preview.Enabled)
            end)
            AddRow(322, "Chat", "Chat", function()
                local Chat = Window:Chat()
                Chat:SetVisibility(not Chat.Enabled)
            end)

            Refresh()

            -- rows must sit above the sink button or clicks never land
            Raise(Menu.Group, 60)
            Menu.Sink.ZIndex = 60
            Raise(Flyout.Group, 70)
            Flyout.Sink.ZIndex = 70

            -- Mouse.X/Y share AbsolutePosition's origin (below the top bar); GetMouseLocation does not
            local function Over(Object, Pad)
                local Point, Position, Size = Vector2.new(Mouse.X, Mouse.Y), Object.AbsolutePosition, Object.AbsoluteSize
                Pad = Pad or 0
                return Point.X >= Position.X - Pad and Point.X <= Position.X + Size.X + Pad
                    and Point.Y >= Position.Y - Pad and Point.Y <= Position.Y + Size.Y + Pad
            end
            local LeftAt

            local function Close()
                Pinned = nil
                Picking = false
                Flyout:SetOpen(false)
                Menu:SetOpen(false)
                Card:Tween({BackgroundTransparency = 1}, TweenInfo.new(0.15))
            end

            Card:OnHover(function()
                if not Menu.IsOpen then
                    Card:Tween({BackgroundTransparency = 0.82}, TweenInfo.new(0.15))
                end
            end, function()
                Card:Tween({BackgroundTransparency = Menu.IsOpen and 0.82 or 1}, TweenInfo.new(0.15))
            end)

            Card:Connect("MouseButton1Down", function()
                if Menu.IsOpen then
                    Close()
                else
                    Refresh()
                    Menu.Fit = math.min(1, (Library.Holder.Instance.AbsoluteSize.Y - 8) / HEIGHT)
                    Menu:SetOpen(true)
                    Card:Tween({BackgroundTransparency = 0.82}, TweenInfo.new(0.15))
                end
            end)

            Library:Connect(UserInputService.InputBegan, function(Input)
                if not IsClick(Input) or not Menu.IsOpen then
                    return
                end

                if Over(Menu.Group) or Over(Card.Instance) or (Flyout.IsOpen and Over(Flyout.Group)) then
                    return
                end

                Close()
            end)

            Library:Connect(RunService.RenderStepped, function()
                if not Menu.IsOpen then
                    return
                end

                if not Window.IsOpen then
                    Close()
                    return
                end

                Refresh()

                -- hover-opened flyout closes shortly after the mouse leaves
                if Flyout.IsOpen and not Pinned and UserInputService:GetLastInputType() ~= Enum.UserInputType.Touch then
                    local Row = Hoverable[ActiveKey]
                    if (Row and Over(Row)) or Over(Flyout.Group, 8) then
                        LeftAt = nil
                    else
                        LeftAt = LeftAt or os.clock()
                        if os.clock() - LeftAt > 0.2 then
                            Flyout:SetOpen(false)
                            LeftAt = nil
                        end
                    end
                else
                    LeftAt = nil
                end

                local Screen = Library.Holder.Instance.AbsoluteSize
                local Fit = Menu.Fit or 1
                local X = math.clamp(Main.Position.X.Offset + 8, 0, math.max(0, Screen.X - WIDTH * Fit))
                local Bottom = Main.Position.Y.Offset + Main.AbsoluteSize.Y - 64 * Window.Scale
                local Y = math.clamp(Bottom - HEIGHT * Fit, 0, math.max(0, Screen.Y - HEIGHT * Fit))
                Menu.Group.Position = UDim2.fromOffset(X, Y)

                local FlyX = X + (WIDTH + 6) * Fit
                if FlyX + 130 > Screen.X then
                    FlyX = math.max(0, X - 136)
                end
                local FlyY = math.clamp(Y + ActiveY * Fit, 0, math.max(0, Screen.Y - Flyout.Group.Size.Y.Offset))
                Flyout.Group.Position = UDim2.fromOffset(FlyX, FlyY)
            end)
        end

        -- game name under the title, and the expanding search box
        Library.SetupHeader = function(Self, Window)
            local Items = Window.Items

            local Subtitle = Truncated(Items.Top.Instance, "", "Inactive Text", 13, UDim2.new(0, 58, 0.5, 2), UDim2.new(1, -64, 0, 16))
            Library:WithGameName(function(Name)
                Subtitle.Instance.Text = Name
            end)

            local Bar = Items.Searchbar
            local Input = Items.SearchInput.Instance
            local Info = TweenInfo.new(0.55, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut)
            local FadeInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
            local Hidden = { }
            local SearchToken = 0
            Input.TextTransparency = 1

            local function Matches(Object, Query)
                local List = Object:GetDescendants()
                table.insert(List, Object)
                for _, Value in List do
                    if Value:IsA("TextLabel") and string.find(string.lower(Value.Text), Query, 1, true) then
                        return true
                    end
                end
                return false
            end

            local function Hide(Object)
                if Object.Visible then
                    Object.Visible = false
                    table.insert(Hidden, Object)
                end
            end

            local function Filter()
                for _, Object in Hidden do
                    Object.Visible = true
                end
                table.clear(Hidden)

                local Query = string.lower(Input.Text)
                if Query == "" then
                    return
                end

                for _, Page in Window.Pages do
                    if not Page.Active then
                        continue
                    end

                    for _, Section in Page.Sections do
                        if string.find(string.lower(Section.Name), Query, 1, true) then
                            continue
                        end

                        local Found = false
                        for _, Element in Section.Items.Content.Instance:GetChildren() do
                            if Element:IsA("GuiObject") then
                                if Matches(Element, Query) then
                                    Found = true
                                else
                                    Hide(Element)
                                end
                            end
                        end

                        if not Found then
                            Hide(Section.Items.Section.Instance)
                        end
                    end
                end
            end

            function Window:ClearSearch()
                Input.Text = ""
            end

            local Opener = Library:Create("TextButton", {Name = "\0", Parent = Bar.Instance, Text = "", AutoButtonColor = false, Size = UDim2.new(0, 40, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0})

            local function SetExpanded(Expanded)
                SearchToken += 1
                local Token = SearchToken
                local Wide = math.min(260, Items.Topbar.Instance.AbsoluteSize.X / Window.Scale - 20)
                Bar:Tween({Size = UDim2.new(0, Expanded and Wide or 40, 1, -20)}, Info)
                if Expanded then
                    Input.Visible = true
                    Input.TextTransparency = 1
                    task.delay(0.15, function()
                        if SearchToken == Token then
                            TweenService:Create(Input, FadeInfo, {TextTransparency = 0}):Play()
                        end
                    end)
                else
                    TweenService:Create(Input, FadeInfo, {TextTransparency = 1}):Play()
                    task.delay(0.3, function()
                        if SearchToken == Token then
                            Input.Visible = false
                        end
                    end)
                end
            end

            local function Open()
                SetExpanded(true)
                task.defer(function()
                    Input:CaptureFocus()
                end)
            end

            Opener:Connect("MouseButton1Down", Open)
            Library:Connect(Input:GetPropertyChangedSignal("Text"), Filter)
            Library:Connect(Input.FocusLost, function()
                if Input.Text == "" then
                    SetExpanded(false)
                end
            end)
        end

        -- empty chat panel under the character preview
        Library.Chat = function(Self)
            if Library.ChatObject then
                return Library.ChatObject
            end

            local Window = (Self.Items and Self.Items.MainFrame and Self) or Library.CurrentWindow
            local Chat = { Enabled = false, Items = { } }

            local Holder = Library:MakePanel(Library.Holder.Instance, 14)
            Holder.Instance.Size = UDim2.fromOffset(230, 240)
            Holder.Instance.Visible = false
            Library:AddScale(Holder.Instance)

            Truncated(Holder.Instance, "Chat", "Text", Library.FontSize, UDim2.fromOffset(14, 0), UDim2.new(1, -56, 0, 40))
            Library:Create("Frame", {Name = "\0", Parent = Holder.Instance, Position = UDim2.fromOffset(12, 40), Size = UDim2.new(1, -24, 0, 1), BorderSizePixel = 0, BackgroundColor3 = Library.Theme["Hovered Element"]}):AddToTheme({BackgroundColor3 = "Hovered Element"})

            local List = Library:Create("ScrollingFrame", {Name = "\0", Parent = Holder.Instance, Position = UDim2.fromOffset(10, 48), Size = UDim2.new(1, -20, 1, -96), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, ScrollBarImageColor3 = Library.Theme["Accent"], CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y}):AddToTheme({ScrollBarImageColor3 = "Accent"})
            Library:Create("UIListLayout", {Name = "\0", Parent = List.Instance, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6)})

            local InputBox = Library:Create("Frame", {Name = "\0", Parent = Holder.Instance, Position = UDim2.new(0, 10, 1, -42), Size = UDim2.new(1, -20, 0, 32), BorderSizePixel = 0, BackgroundColor3 = Library.Theme["Inline"]}):AddToTheme({BackgroundColor3 = "Inline"})
            Library:Create("UICorner", {Name = "\0", Parent = InputBox.Instance, CornerRadius = UDim.new(0, 8)})
            local Input = Library:Create("TextBox", {Name = "\0", FontFace = Library.Font, Parent = InputBox.Instance, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ClearTextOnFocus = false, ClipsDescendants = true, Text = "", PlaceholderText = "Message...", TextXAlignment = Enum.TextXAlignment.Left}):AddToTheme({TextColor3 = "Text", PlaceholderColor3 = "Inactive Text"})
            Input.Instance.TextSize = 14

            local Count = 0

            -- local only: hook your own backend up to Chat.OnSend / Chat:AddMessage
            function Chat:AddMessage(Text, Mine)
                Count += 1
                local Line = Library:Create("Frame", {Name = "\0", Parent = List.Instance, Size = UDim2.new(1, -4, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = Count})
                local Bubble = Library:MakeText(Line.Instance, tostring(Text), "Text", 14)
                local Label = Bubble.Instance
                Label.AnchorPoint = Vector2.new(Mine and 1 or 0, 0)
                Label.Position = UDim2.fromScale(Mine and 1 or 0, 0)
                Label.AutomaticSize = Enum.AutomaticSize.XY
                Label.TextWrapped = true
                Label.BackgroundTransparency = Mine and 0.15 or 0
                Bubble:AddToTheme({BackgroundColor3 = Mine and "Accent" or "Inline"})
                Library:Create("UISizeConstraint", {Name = "\0", Parent = Label, MaxSize = Vector2.new(170, math.huge)})
                Library:Create("UICorner", {Name = "\0", Parent = Label, CornerRadius = UDim.new(0, 8)})
                Library:Create("UIPadding", {Name = "\0", Parent = Label, PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9)})

                task.defer(function()
                    List.Instance.CanvasPosition = Vector2.new(0, List.Instance.AbsoluteCanvasSize.Y)
                end)
            end

            Library:Connect(Input.Instance.FocusLost, function(Enter)
                local Text = Input.Instance.Text
                if not Enter or string.match(Text, "^%s*$") then
                    return
                end
                Input.Instance.Text = ""
                Chat:AddMessage(Text, true)
                if Chat.OnSend then
                    Library:SafeCall(Chat.OnSend, Text)
                end
            end)

            function Chat:SetVisibility(Bool)
                Chat.Enabled = Bool
                Holder.Instance.Visible = Bool and Window.IsOpen
            end

            Library:MakeCloseButton(Holder.Instance, function()
                Chat:SetVisibility(false)
            end)

            Library:Connect(RunService.RenderStepped, function()
                local Main = Window.Items.MainFrame.Instance
                local Visible = Chat.Enabled and Window.IsOpen and Main.Visible
                Holder.Instance.Visible = Visible
                if not Visible then
                    return
                end

                local Screen = Library.Holder.Instance.AbsoluteSize
                local Size = Holder.Instance.AbsoluteSize
                local X = Main.Position.X.Offset + Main.AbsoluteSize.X + 10
                if X + Size.X > Screen.X then
                    X = math.max(0, Main.Position.X.Offset - Size.X - 10)
                end

                local Preview = Library.ESPPreviewObject
                local Y = Main.Position.Y.Offset
                if Preview and Preview.Enabled then
                    Y += Preview.Items.Holder.Instance.AbsoluteSize.Y + 10
                end

                Holder.Instance.Position = UDim2.fromOffset(X, math.clamp(Y, 0, math.max(0, Screen.Y - Size.Y)))
            end)

            Library.ChatObject = Chat
            return Chat
        end

        Library.Window = function(Self, Params)
            Params = Params or { }

            local Window = {
                Name = Params.Name or Params.name or "Window",
                Logo = Params.Logo or Params.logo or Library.Logo,

                IsOpen = true,
                Scale = 1,
                Pages = { },
                Items = { }
            }

            local Items = { } do
                local vp = getViewport()
                local small = isSmallScreen()
                local defaultW = small and math.clamp(math.floor(vp.X * 0.88), 320, 700) or math.clamp(math.floor(vp.X * 0.50), 520, 760)
                local defaultH = small and math.clamp(math.floor(vp.Y * 0.68), 240, 500) or math.clamp(math.floor(vp.Y * 0.56), 340, 520)

                Items["MainFrame"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Library.Holder.Instance,
                    AnchorPoint = Vector2.new(0, 0),
                    BackgroundTransparency = 0.10000000149011612,
                    Position = UDim2.new(0, math.floor((vp.X - defaultW) / 2), 0, math.floor((vp.Y - defaultH) / 2)),
                    Size = UDim2.new(0, defaultW, 0, defaultH),
                    ClipsDescendants = true,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Background"]
                }):AddToTheme({BackgroundColor3 = 'Background'})

                Items["MainFrame"]:MakeDraggable()
                Items["MainFrame"]:MakeResizeable(Vector2.new(320, 240))

                Items["SizeGrip"] = Library:Create("TextButton", {
                    Name = "\0",
                    Parent = Items["MainFrame"].Instance,
                    AnchorPoint = Vector2.new(1, 1),
                    Position = UDim2.new(1, -3, 1, -3),
                    Size = UDim2.fromOffset(20, 20),
                    BackgroundTransparency = 1,
                    Text = "",
                    AutoButtonColor = false,
                    ZIndex = 100050,
                    BorderSizePixel = 0
                })

                for _, Line in { {11, 11, 12}, {13, 13, 6} } do
                    Library:Create("Frame", {Name = "\0", Parent = Items["SizeGrip"].Instance, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(Line[1], Line[2]), Size = UDim2.fromOffset(Line[3], 1), Rotation = -45, BorderSizePixel = 0, ZIndex = 100051, BackgroundColor3 = Library.Theme["Inactive Text"]}):AddToTheme({BackgroundColor3 = 'Inactive Text'})
                end

                do
                    local grip = Items["SizeGrip"].Instance
                    local gui = Items["MainFrame"].Instance
                    local draggingGrip = false
                    local startMouse, startSize
                    local sizes = {
                        UDim2.new(0, math.clamp(math.floor(vp.X * 0.55), 340, 760), 0, math.clamp(math.floor(vp.Y * 0.60), 260, 560)),
                        UDim2.new(0, math.clamp(math.floor(vp.X * 0.78), 420, 980), 0, math.clamp(math.floor(vp.Y * 0.72), 320, 680)),
                        UDim2.new(0, math.max(320, vp.X - 12), 0, math.max(260, vp.Y - 12)),
                    }
                    local sizeIndex = small and 1 or 2

                    grip.InputBegan:Connect(function(input)
                        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                            draggingGrip = true
                            startMouse = input.Position
                            startSize = gui.AbsoluteSize / Window.Scale
                            input.Changed:Connect(function()
                                if input.UserInputState == Enum.UserInputState.End then
                                    draggingGrip = false
                                end
                            end)
                        end
                    end)

                    -- drag-only grip (no auto size cycling)

                    Library:Connect(UserInputService.InputChanged, function(input)
                        if not draggingGrip then return end
                        if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
                        local delta = (input.Position - startMouse) / Window.Scale
                        local nvp = getViewport()
                        local maxW = math.max(320, nvp.X - gui.AbsolutePosition.X)
                        local maxH = math.max(240, nvp.Y - gui.AbsolutePosition.Y)
                        local w = math.clamp(startSize.X + delta.X, 320, math.min(maxW, nvp.X))
                        local h = math.clamp(startSize.Y + delta.Y, 240, math.min(maxH, nvp.Y))
                        gui.Size = UDim2.fromOffset(math.floor(w), math.floor(h))
                    end)
                end

                Library:Create("UICorner", {
                    Name = "\0",
                    Parent = Items["MainFrame"].Instance,
                    CornerRadius = UDim.new(0, 14)
                })

                Items["Side"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["MainFrame"].Instance,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(0, 170, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Text"]
                })

                Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Side"].Instance,
                    AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, 0, 0, 0),
                    Size = UDim2.new(0, 1, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Outline"]
                }):AddToTheme({BackgroundColor3 = 'Outline'})

                Items["Top"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Side"].Instance,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 60),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Text"]
                })

                Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Top"].Instance,
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, 0, 1, 0),
                    Size = UDim2.new(1, 0, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Outline"]
                }):AddToTheme({BackgroundColor3 = 'Outline'})

                Items["Logo"] = Library:Create("ImageLabel", {
                    Name = "\0",
                    Parent = Items["Top"].Instance,
                    AnchorPoint = Vector2.new(0, 0.5),
                    Image = Window.Logo,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 10, 0.5, 0),
                    Size = UDim2.fromOffset(40, 40),
                    BorderSizePixel = 0
                })
                Library:Create("UICorner", {Name = "\0", Parent = Items["Logo"].Instance, CornerRadius = UDim.new(1, 0)})

                Items["Title"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = 25,
                    Parent = Items["Top"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = Window.Name,
                    AnchorPoint = Vector2.new(0, 0.5),
                    Size = UDim2.new(0, 0, 0, 20),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 58, 0.5, -9),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = Library.Theme["Text"]
                }):AddToTheme({TextColor3 = 'Text'})

                Items["Pages"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Side"].Instance,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 0, 0, 60),
                    Size = UDim2.new(1, 0, 1, -128),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Text"]
                })

                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["Pages"].Instance,
                    PaddingTop = UDim.new(0, 10),
                    PaddingBottom = UDim.new(0, 10),
                    PaddingRight = UDim.new(0, 10),
                    PaddingLeft = UDim.new(0, 10)
                })

                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["Pages"].Instance,
                    Padding = UDim.new(0, 10),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Items["Topbar"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["MainFrame"].Instance,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 170, 0, 0),
                    Size = UDim2.new(1, -170, 0, 60),
                    BorderSizePixel = 0
                })

                Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Topbar"].Instance,
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, 0, 1, 0),
                    Size = UDim2.new(1, 0, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    BackgroundColor3 = Library.Theme["Outline"]
                }):AddToTheme({BackgroundColor3 = 'Outline'})

                Items["Searchbar"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Topbar"].Instance,
                    AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, -10, 0, 10),
                    Size = UDim2.new(0, 40, 1, -20),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Inline"]
                }):AddToTheme({BackgroundColor3 = 'Inline'})

                Library:Create("UICorner", {
                    Name = "\0",
                    Parent = Items["Searchbar"].Instance
                })

                Items["Searchbar"].Instance.ClipsDescendants = true

                Items["Icon"] = Library:Create("ImageLabel", {
                    Name = "\0",
                    Parent = Items["Searchbar"].Instance,
                    ImageColor3 = Library.Theme["Inactive Text"],
                    AnchorPoint = Vector2.new(0, 0.5),
                    Image = "rbxassetid://130663768058348",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 9, 0.5, 0),
                    Size = UDim2.fromOffset(22, 22),
                    BorderSizePixel = 0
                }):AddToTheme({ImageColor3 = 'Inactive Text'})

                Items["SearchInput"] = Library:Create("TextBox", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Searchbar"].Instance,
                    Visible = false,
                    ClearTextOnFocus = false,
                    PlaceholderText = "Search what you need.",
                    Position = UDim2.fromOffset(40, 0),
                    Size = UDim2.new(1, -50, 1, 0),
                    TextColor3 = Library.Theme["Text"],
                    Text = "",
                    TextXAlignment = Enum.TextXAlignment.Left,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0
                }):AddToTheme({TextColor3 = 'Text', PlaceholderColor3 = 'Inactive Text'})

                Items["Content"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["MainFrame"].Instance,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 170, 0, 60),
                    Size = UDim2.new(1, -170, 1, -60),
                    BorderSizePixel = 0
                })

                Window.Items = Items
            end

            local Debounce = false

            function Window:SetOpen(Bool)
                if Debounce then
                    return
                end

                Debounce = true

                Window.IsOpen = Bool
                Items["MainFrame"]:FadeDescendants(Bool, function()
                    Debounce = false
                end)

                for Index, Value in Library.OpenFrames do
                    Value:SetOpen(false)
                end
            end

            function Window:Center()
                local Gui = Items["MainFrame"].Instance
                local vp = getViewport()
                local size = Gui.AbsoluteSize
                local x = math.clamp((vp.X - size.X) / 2, 0, math.max(0, vp.X - size.X))
                local y = math.clamp((vp.Y - size.Y) / 2, 0, math.max(0, vp.Y - size.Y))
                Gui.AnchorPoint = Vector2.new(0, 0)
                Gui.Position = UDim2.new(0, x, 0, y)
            end

            Library:Connect(UserInputService.InputBegan, function(Input)
                if tostring(Input.KeyCode) == Library.MenuKeybind or tostring(Input.UserInputType) == Library.MenuKeybind then
                    if UserInputService:GetFocusedTextBox() then
                        return
                    end

                    Window:SetOpen(not Window.IsOpen)
                end
            end)

            local MenuScale = Library:Create("UIScale", {Parent = Items["MainFrame"].Instance, Scale = 1}).Instance

            function Window:SetScale(Value)
                Window.Scale = math.clamp(tonumber(Value) or 1, 0.5, 1)
                MenuScale.Scale = Window.Scale
                Flags.MenuScale = Window.Scale
            end
            SetFlags.MenuScale = function(Value) Window:SetScale(Value) end

            Library.CurrentWindow = Window
            setmetatable(Window, Library)

            Library:SetupHeader(Window)
            Library:ProfileCard(Window)

            -- start smaller on phones and tablets (no keyboard); Menu Scale can still change it
            if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
                local Viewport = getViewport()
                Window:SetScale(math.min(Viewport.X, Viewport.Y) < 600 and 0.7 or 0.85)
                task.defer(function()
                    Window:Center()
                end)
            end

            return Window
        end

        Library.Page = function(Self, Params)
            Params = Params or { }

            local Page = {
                Name = Params.Name or Params.name or "Page",
                Icon = Params.Icon or Params.icon or "rbxassetid://97387794662218",

                Window = Self,
                ColumnsData = { },
                Sections = { },
                Items = { },
                Active = false
            }

            local Items = { } do
                Items["Inactive"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Page.Window.Items["Pages"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 35),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Inline"]
                }):AddToTheme({BackgroundColor3 = 'Inline'})

                Library:Create("UICorner", {
                    Name = "\0",
                    Parent = Items["Inactive"].Instance
                })

                Items["Icon"] = Library:Create("ImageLabel", {
                    Name = "\0",
                    Parent = Items["Inactive"].Instance,
                    ImageTransparency = 0.5,
                    AnchorPoint = Vector2.new(0, 0.5),
                    Image = Page.Icon,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 10, 0.5, 0),
                    Size = UDim2.new(0, 16, 0, 16),
                    BorderSizePixel = 0
                })

                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Inactive"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    TextTransparency = 0.5,
                    Text = Page.Name,
                    Size = UDim2.new(0, 0, 0, 15),
                    AnchorPoint = Vector2.new(0, 0.5),
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 38, 0.5, -1),
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({TextColor3 = 'Text'})

                Items["Page"] = Library:Create("Frame", {
                    Name = "\0",
                    Visible = false,
                    Parent = Library.UnusedHolder.Instance,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 1, 0),
                    BorderSizePixel = 0
                })

                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["Page"].Instance,
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalFlex = Enum.UIFlexAlignment.Fill,
                    Padding = UDim.new(0, 10),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Items["LeftColumn"] = Library:Create("ScrollingFrame", {
                    Name = "\0",
                    Parent = Items["Page"].Instance,
                    ScrollBarImageColor3 = Color3.fromRGB(0, 0, 0),
                    Active = true,
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    ScrollBarThickness = 0,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 1, 0),
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.new(0, 0, 0, 0)
                })

                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["LeftColumn"].Instance,
                    PaddingTop = UDim.new(0, 10),
                    PaddingBottom = UDim.new(0, 10),
                    PaddingRight = UDim.new(0, 1),
                    PaddingLeft = UDim.new(0, 10)
                })

                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["LeftColumn"].Instance,
                    Padding = UDim.new(0, 10),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Items["RightColumn"] = Library:Create("ScrollingFrame", {
                    Name = "\0",
                    Parent = Items["Page"].Instance,
                    ScrollBarImageColor3 = Color3.fromRGB(0, 0, 0),
                    Active = true,
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    ScrollBarThickness = 0,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 1, 0),
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.new(0, 0, 0, 0)
                })

                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["RightColumn"].Instance,
                    PaddingTop = UDim.new(0, 10),
                    PaddingBottom = UDim.new(0, 10),
                    PaddingRight = UDim.new(0, 10),
                    PaddingLeft = UDim.new(0, 1)
                })

                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["RightColumn"].Instance,
                    Padding = UDim.new(0, 10),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Page.ColumnsData[1] = Items["LeftColumn"]
                Page.ColumnsData[2] = Items["RightColumn"]

                Page.Items = Items
            end

            local Debounce = false

            function Page:Turn(Bool)
                if Debounce then
                    return
                end

                Debounce = true

                Page.Active = Bool

                if Bool then
                    Items["Page"].Instance.Parent = Page.Window.Items["Content"].Instance

                    Items["Inactive"]:Tween({BackgroundTransparency = 0})

                    Items["Text"]:Tween({TextTransparency = 0})
                    Items["Icon"]:Tween({ImageTransparency = 0})
                else
                    Items["Inactive"]:Tween({BackgroundTransparency = 1})

                    Items["Text"]:Tween({TextTransparency = 0.5})
                    Items["Icon"]:Tween({ImageTransparency = 0.5})
                end

                Items["Page"]:FadeDescendants(Bool, function()
                    Debounce = false

                    if Items["Page"].Instance.Visible then
                        Items["Page"].Instance.Parent = Page.Window.Items["Content"].Instance
                    else
                        Items["Page"].Instance.Parent = Library.UnusedHolder.Instance
                    end
                end)
            end

            Items["Inactive"]:Connect("MouseButton1Down", function()
                Page.Window:ClearSearch()
                for Index, Value in Page.Window.Pages do
                    Value:Turn(Value == Page)
                end
            end)

            if #Page.Window.Pages == 0 then
                Page:Turn(true)
            end

            table.insert(Page.Window.Pages, Page)
            return setmetatable(Page, Library)
        end

        Library.Section = function(Self, Params)
            Params = Params or { }

            local Section = {
                Name = Params.Name or Params.name or "Section",
                Side = Params.Side or Params.side or 1,

                Window = Self.Window,
                Page = Self,
                Items = { },
            }

            local Items = { } do
                Items["Section"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Section.Page.ColumnsData[Section.Side].Instance,
                    BackgroundTransparency = 0.30000001192092896,
                    Size = UDim2.new(1, 0, 0, 50),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundColor3 = Library.Theme["Inline"]
                }):AddToTheme({BackgroundColor3 = 'Inline'})

                Library:Create("UICorner", {
                    Name = "\0",
                    Parent = Items["Section"].Instance
                })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Section"].Instance,
                    Color = Library.Theme["Outline"],
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                }):AddToTheme({Color = 'Outline'})

                Items["Topbar"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Section"].Instance,
                    Size = UDim2.new(1, 0, 0, 35),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Top"]
                }):AddToTheme({BackgroundColor3 = 'Top'})

                Library:Create("UICorner", {
                    Name = "\0",
                    Parent = Items["Topbar"].Instance
                })

                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Topbar"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = Section.Name,
                    AnchorPoint = Vector2.new(0, 0.5),
                    Size = UDim2.new(0, 0, 0, 15),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 12, 0.5, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({TextColor3 = 'Text'})

                Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Topbar"].Instance,
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, 0, 1, 0),
                    Size = UDim2.new(1, 0, 0, 8),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Top"]
                }):AddToTheme({BackgroundColor3 = 'Top'})

                Items["Content"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Section"].Instance,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 0, 0, 35),
                    Size = UDim2.new(1, 0, 0, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.Y
                })

                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["Content"].Instance,
                    Padding = UDim.new(0, 6),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["Content"].Instance,
                    PaddingTop = UDim.new(0, 8),
                    PaddingBottom = UDim.new(0, 8),
                    PaddingRight = UDim.new(0, 10),
                    PaddingLeft = UDim.new(0, 10)
                })

                Section.Items = Items
            end

            table.insert(Section.Page.Sections, Section)
            return setmetatable(Section, Library)
        end

        Library.Toggle = function(Self, Params)
            Params = Params or { }

            local Toggle = {
                Name = Params.Name or Params.name or "Toggle",
                Flag = Params.Flag or Params.flag or (Params.Name or Params.name),
                Default = Params.Default or Params.default or false,
                Callback = Params.Callback or Params.callback or function() end,

                Window = Self.Window,
                Page = Self.Page,
                Section = Self,

                Value = false,
                Items = { }
            }

            local Parent

            if Params.Parent then
                Parent = Params.Parent
            else
                Parent = Toggle.Section.Items["Content"]
            end

            local Items = { } do
                Items["Toggle"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Parent.Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 20),
                    BorderSizePixel = 0
                })

                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Toggle"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    TextTransparency = 0.5,
                    Text = Toggle.Name,
                    Size = UDim2.new(0, 0, 0, 15),
                    AnchorPoint = Vector2.new(0, 0.5),
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 0, 0.5, 0),
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({TextColor3 = 'Text'})

                Items["Indicator"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Toggle"].Instance,
                    AnchorPoint = Vector2.new(1, 0.5),
                    BackgroundTransparency = 0.10000000149011612,
                    Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.new(0, 40, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element"]
                }):AddToTheme({BackgroundColor3 = 'Element'})

                Library:Create("UICorner", {
                    Name = "\0",
                    Parent = Items["Indicator"].Instance,
                    CornerRadius = UDim.new(1, 0)
                })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Indicator"].Instance,
                    Color = Library.Theme["Outline"],
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                }):AddToTheme({Color = 'Outline'})

                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["Indicator"].Instance,
                    Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(163, 163, 163))
                }
                })

                Items["Circle"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Indicator"].Instance,
                    AnchorPoint = Vector2.new(0, 0.5),
                    BackgroundTransparency = 0.6000000238418579,
                    Position = UDim2.new(0, 3, 0.5, 0),
                    Size = UDim2.new(0, 14, 0, 14),
                    BorderSizePixel = 0
                }):AddToTheme({BackgroundColor3 = function()
                    return Color3.fromRGB(255, 255, 255)
                end})

                Library:Create("UICorner", {
                    Name = "\0",
                    Parent = Items["Circle"].Instance,
                    CornerRadius = UDim.new(1, 0)
                })

                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["Circle"].Instance,
                    Rotation = -180,
                    Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(163, 163, 163))
                }
                })

                Items["CheckImage"] = Library:Create("ImageLabel", {
                    Name = "\0",
                    Parent = Items["Circle"].Instance,
                    ImageColor3 = Color3.fromRGB(0, 0, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Image = "rbxassetid://74901569057026",
                    BackgroundTransparency = 1,
                    ImageTransparency = 1,
                    Rotation = 180,
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    Size = UDim2.new(0, 10, 0, 10),
                    BorderSizePixel = 0
                })

                Items["Toggle"]:OnHover(function()
                    Items["Indicator"]:Tween({BackgroundColor3 = Library.Theme["Hovered Element"]})
                end, function()
                    Items["Indicator"]:Tween({BackgroundColor3 = Library.Theme["Element"]})
                end)

                Toggle.Items = Items
            end

            local SlideInfo = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
            local Stretch = TweenInfo.new(0.09, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, true) -- reverses itself

            function Toggle:Set(Bool, Instant)
                Bool = Bool == true
                if not Instant and Toggle.Value ~= Bool then
                    Items["Circle"]:Tween({Size = UDim2.new(0, 18, 0, 14)}, Stretch)
                end
                Toggle.Value = Bool

                -- the window/page fade cancels tweens on these objects, so the
                -- starting state is written directly instead of tweened
                local function Apply(Item, Properties)
                    if Instant then
                        for Property, Value in Properties do
                            Item.Instance[Property] = Value
                        end
                    else
                        Item:Tween(Properties, SlideInfo)
                    end
                end

                if Bool then
                    Items["Circle"]:ChangeItemTheme({BackgroundColor3 = "Accent"})
                    Apply(Items["Circle"], {
                        AnchorPoint = Vector2.new(1, 0.5),
                        Position = UDim2.new(1, -3, 0.5, 0),
                        BackgroundTransparency = 0,
                        BackgroundColor3 = Library.Theme.Accent
                    })

                    Apply(Items["CheckImage"], {ImageTransparency = 0, Rotation = 0})
                    Apply(Items["Text"], {TextTransparency = 0})
                else
                    Items["Circle"]:ChangeItemTheme({BackgroundColor3 = function()
                        return Color3.fromRGB(255, 255, 255)
                    end})
                    Apply(Items["Circle"], {
                        AnchorPoint = Vector2.new(0, 0.5),
                        Position = UDim2.new(0, 3, 0.5, 0),
                        BackgroundTransparency = 0.6,
                        BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    })

                    Apply(Items["CheckImage"], {ImageTransparency = 1, Rotation = 180})
                    Apply(Items["Text"], {TextTransparency = 0.5})
                end

                Flags[Toggle.Flag] = Bool
                Library:SafeCall(Toggle.Callback, Bool)
            end

            function Toggle:SetVisibility(Bool)
                Items["Toggle"].Instance.Visible = Bool
            end

            function Toggle:SetText(Text)
                Items["Text"].Instance.Text = tostring(Text)
            end

            local SubElements -- holds a keybind left of the switch

            function Toggle:Keybind(Data)
                Data = Data or { }
                SubElements = Library:Create("Frame", {Name = "\0", Parent = Items["Toggle"].Instance, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -48, 0, 0), Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, BorderSizePixel = 0})

                return (Library:CreateKeybind({
                    Parent = SubElements,
                    Name = Data.Name or Toggle.Name,
                    Flag = Data.Flag or (Toggle.Flag .. "Key"),
                    Default = Data.Default or Enum.KeyCode.E,
                    Mode = Data.Mode or "Toggle",
                    Callback = Data.Callback or function(State)
                        Toggle:Set(State)
                    end,
                    NoList = Data.NoList,
                    Page = Toggle.Page,
                    Section = Toggle.Section
                }))
            end

            Items["Toggle"]:Connect("MouseButton1Down", function()
                -- on touch the row also receives taps aimed at the keybind
                if SubElements and SubElements:IsMouseOverFrame() then
                    return
                end
                Toggle:Set(not Toggle.Value)
            end)

            Toggle:Set(Toggle.Default, true)

            SetFlags[Toggle.Flag] = function(Value)
                Toggle:Set(Value)
            end

            return setmetatable(Toggle, Library)
        end

        Library.Button = function(Self, Params)
            Params = Params or { }

            local Button = {
                Name = Params.Name or Params.name or "Button",
                Callback = Params.Callback or Params.callback or function() end,

                Window = Self.Window,
                Page = Self.Page,
                Section = Self,
                Items = { }
            }

            local Parent

            if Params.Parent then
                Parent = Params.Parent
            else
                Parent = Button.Section.Items["Content"]
            end

            local Items = { } do
                Items["RealButton"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Parent.Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    BackgroundTransparency = 0.10000000149011612,
                    Size = UDim2.new(1, 0, 0, 30),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element"]
                }):AddToTheme({BackgroundColor3 = 'Element'})

                Library:Create("UICorner", {
                    Name = "\0",
                    Parent = Items["RealButton"].Instance
                })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["RealButton"].Instance,
                    Color = Library.Theme["Outline"],
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                }):AddToTheme({Color = 'Outline'})

                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["RealButton"].Instance,
                    Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(229, 229, 229))
                }
                })

                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["RealButton"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = Button.Name,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Size = UDim2.new(0, 0, 0, 15),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0.5, 0, 0.5, -1),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({TextColor3 = 'Text'})

                Items["RealButton"]:OnHover(function()
                    Items["RealButton"]:Tween({BackgroundColor3 = Library.Theme["Hovered Element"]})
                end, function()
                    Items["RealButton"]:Tween({BackgroundColor3 = Library.Theme["Element"]})
                end)

                Button.Items = Items
            end

            function Button:Press()
                Items["RealButton"]:ChangeItemTheme({BackgroundColor3 = "Accent"})
                Items["RealButton"]:Tween({BackgroundColor3 = Library.Theme.Accent})
                task.wait(0.1)
                Items["RealButton"]:ChangeItemTheme({BackgroundColor3 = "Element"})
                Items["RealButton"]:Tween({BackgroundColor3 = Library.Theme.Element})

                Library:SafeCall(Button.Callback)
            end

            function Button:SetVisibility(Bool)
                Items["RealButton"].Instance.Visible = Bool
            end

            function Button:SetText(Text)
                Items["Text"].Instance.Text = tostring(Text)
            end

            Items["RealButton"]:Connect("MouseButton1Down", function()
                Button:Press()
            end)

            return setmetatable(Button, Library)
        end

        Library.Slider = function(Self, Params)
            Params = Params or { }

            local Slider = {
                Name = Params.Name or Params.name or "Slider",
                Flag = Params.Flag or Params.flag or (Params.Name or Params.name),
                Default = Params.Default or Params.default or 0,
                Min = Params.Min or Params.min or 0,
                Max = Params.Max or Params.max or 100,
                Callback = Params.Callback or Params.callback or function() end,
                Decimals = Params.Decimals or Params.decimals or 0,
                Suffix = Params.Suffix or Params.suffix or "",

                Window = Self.Window,
                Page = Self.Page,
                Section = Self,

                Value = 0,
                Sliding = false,
                Items = { }
            }

            local Parent

            if Params.Parent then
                Parent = Params.Parent
            else
                Parent = Slider.Section.Items["Content"]
            end

            local Items = { } do
                Items["Slider"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Parent.Instance,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 39),
                    BorderSizePixel = 0
                })

                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Slider"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = Slider.Name,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(0, 0, 0, 15),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({TextColor3 = 'Text'})

                Items["RealSlider"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Slider"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    AnchorPoint = Vector2.new(0, 1),
                    BackgroundTransparency = 0.10000000149011612,
                    Position = UDim2.new(0, 0, 1, 0),
                    Size = UDim2.new(1, 0, 0, 10),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element"]
                }):AddToTheme({BackgroundColor3 = 'Element'})

                Library:Create("UICorner", {
                    Name = "\0",
                    Parent = Items["RealSlider"].Instance,
                    CornerRadius = UDim.new(0, 6)
                })

                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["RealSlider"].Instance,
                    Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(229, 229, 229))
                }
                })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["RealSlider"].Instance,
                    Color = Library.Theme["Outline"],
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                }):AddToTheme({Color = 'Outline'})

                Items["Accent"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["RealSlider"].Instance,
                    Size = UDim2.new(0.5, 0, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Accent"]
                }):AddToTheme({BackgroundColor3 = 'Accent'})

                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["Accent"].Instance,
                    Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(229, 229, 229))
                }
                })

                Library:Create("UICorner", {
                    Name = "\0",
                    Parent = Items["Accent"].Instance,
                    CornerRadius = UDim.new(0, 6)
                })

                Items["Dragger"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Accent"].Instance,
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, 5, 0.5, 0),
                    Size = UDim2.new(0, 15, 0, 15),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    BorderSizePixel = 0
                })

                Library:Create("UICorner", {
                    Name = "\0",
                    Parent = Items["Dragger"].Instance,
                    CornerRadius = UDim.new(1, 0)
                })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Dragger"].Instance
                }):AddToTheme({Color = 'Outline'})

                Items["Value"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Slider"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = "50%",
                    AnchorPoint = Vector2.new(1, 0),
                    Size = UDim2.new(0, 0, 0, 15),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(1, 0, 0, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({TextColor3 = 'Text'})

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Value"].Instance,
                    Transparency = 0.6800000071525574
                })

                Items["RealSlider"]:OnHover(function()
                    Items["RealSlider"]:Tween({BackgroundColor3 = Library.Theme["Hovered Element"]})
                end, function()
                    Items["RealSlider"]:Tween({BackgroundColor3 = Library.Theme["Element"]})
                end)

                Slider.Items = Items
            end

            function Slider:Set(Value)
                local minimum = tonumber(Slider.Min) or 0
                local maximum = tonumber(Slider.Max) or minimum
                if maximum < minimum then
                    minimum, maximum = maximum, minimum
                end
                local number = tonumber(Value) or tonumber(Slider.Default) or minimum
                if number ~= number or number == math.huge or number == -math.huge then
                    number = minimum
                end
                Slider.Value = math.clamp(Library:Round(math.clamp(number, minimum, maximum), Slider.Decimals), minimum, maximum)
                local range = maximum - minimum
                local fraction = range > 0 and math.clamp((Slider.Value - minimum) / range, 0, 1) or 0
                Items["Accent"]:Tween({Size = UDim2.new(fraction, 0, 1, 0)}, TweenInfo.new(Library.Animation.Time, Enum.EasingStyle.Quart, Enum.EasingDirection.Out))
                Items["Value"].Instance.Text = string.format("%s%s", tostring(Slider.Value), Slider.Suffix)

                if Slider.Value == Slider.Min then
                    Items["Dragger"]:Tween({Position = UDim2.new(1, 10, 0.5, 0)})
                else
                    Items["Dragger"]:Tween({Position = UDim2.new(1, 5, 0.5, 0)})
                end

                Flags[Slider.Flag] = Slider.Value
                Library:SafeCall(Slider.Callback, Slider.Value)
            end

            function Slider:SetVisibility(Bool)
                Items["Slider"].Instance.Visible = Bool
            end

            function Slider:GetSize(Input)
                local width = Items["RealSlider"].Instance.AbsoluteSize.X
                if width <= 0 then
                    return Slider.Value
                end
                local SizeX = math.clamp((Input.Position.X - Items["RealSlider"].Instance.AbsolutePosition.X) / width, 0, 1)
                return ((Slider.Max - Slider.Min) * SizeX) + Slider.Min
            end

            function Slider:SetText(Text)
                Items["Text"].Instance.Text = tostring(Text)
            end

            local InputChanged

            Items["RealSlider"]:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    Slider.Sliding = true

                    local Value = Slider:GetSize(Input)

                    Slider:Set(Value)

                    if InputChanged then
                        return
                    end

                    InputChanged = Input.Changed:Connect(function()
                        if Input.UserInputState == Enum.UserInputState.End then
                            Slider.Sliding = false

                            InputChanged:Disconnect()
                            InputChanged = nil
                        end
                    end)
                end
            end)

            Library:Connect(UserInputService.InputChanged, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch then
                    if Slider.Sliding then
                        local Value = Slider:GetSize(Input)

                        Slider:Set(Value)
                    end
                end
            end)

            Slider:Set(Slider.Default)

            SetFlags[Slider.Flag] = function(Value)
                Slider:Set(Value)
            end

            return setmetatable(Slider, Library)
        end

        Library.Dropdown = function(Self, Params)
            Params = Params or { }

            local Dropdown = {
                Name = Params.Name or Params.name or "Dropdown",
                OptionItems = Params.Items or Params.items or { },
                Flag = Params.Flag or Params.flag or (Params.Name or Params.name),
                Default = Params.Default or Params.default or "",
                MaxSize = Params.MaxSize or Params.maxsize or 120,
                Callback = Params.Callback or Params.callback or function() end,
                Multi = Params.Multi or Params.multi or false,

                Window = Self.Window,
                Page = Self.Page,
                Section = Self,

                Value = { },
                Options = { },
                IsOpen = false,
                Items = { }
            }

            local Parent

            if Params.Parent then
                Parent = Params.Parent
            else
                Parent = Dropdown.Section.Items["Content"]
            end

            local Items = { } do
                Items["Dropdown"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Parent.Instance,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 55),
                    BorderSizePixel = 0
                })

                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Dropdown"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = Dropdown.Name,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(0, 0, 0, 15),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({TextColor3 = 'Text'})

                Items["RealDropdown"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Dropdown"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    AnchorPoint = Vector2.new(0, 1),
                    BackgroundTransparency = 0.10000000149011612,
                    Position = UDim2.new(0, 0, 1, 0),
                    Size = UDim2.new(1, 0, 0, 30),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element"]
                }):AddToTheme({BackgroundColor3 = 'Element'})

                Library:Create("UICorner", {
                    Name = "\0",
                    Parent = Items["RealDropdown"].Instance
                })

                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["RealDropdown"].Instance,
                    Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(229, 229, 229))
                }
                })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["RealDropdown"].Instance,
                    Color = Library.Theme["Outline"],
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                }):AddToTheme({Color = 'Outline'})

                Items["Value"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["RealDropdown"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = "...",
                    AnchorPoint = Vector2.new(0, 0.5),
                    Size = UDim2.new(0, 0, 0, 15),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 10, 0.5, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({TextColor3 = 'Text'})

                Items["Icon"] = Library:Create("ImageLabel", {
                    Name = "\0",
                    Parent = Items["RealDropdown"].Instance,
                    AnchorPoint = Vector2.new(1, 0.5),
                    Image = "rbxassetid://125099720033465",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(1, -8, 0.5, 0),
                    Size = UDim2.new(0, 16, 0, 16),
                    BorderSizePixel = 0
                })

                Items["RealDropdown"]:OnHover(function()
                    Items["RealDropdown"]:Tween({BackgroundColor3 = Library.Theme["Hovered Element"]})
                end, function()
                    Items["RealDropdown"]:Tween({BackgroundColor3 = Library.Theme["Element"]})
                end)

                Items["OptionHolder"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Library.UnusedHolder.Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Position = UDim2.new(0, 50, 0, 154),
                    Size = UDim2.new(0, 200, 0, 150),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Background"]
                }):AddToTheme({BackgroundColor3 = 'Background'})

                Library:Create("UICorner", {
                    Name = "\0",
                    Parent = Items["OptionHolder"].Instance
                })

                Items["Searchbar"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["OptionHolder"].Instance,
                    Position = UDim2.new(0, 10, 0, 10),
                    Size = UDim2.new(1, -20, 0, 30),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Inline"]
                }):AddToTheme({BackgroundColor3 = 'Inline'})

                Library:Create("UICorner", {
                    Name = "\0",
                    Parent = Items["Searchbar"].Instance,
                    CornerRadius = UDim.new(0, 6)
                })

                Items["SearchIcon"] = Library:Create("ImageLabel", {
                    Name = "\0",
                    Parent = Items["Searchbar"].Instance,
                    ImageColor3 = Color3.fromRGB(155, 155, 155),
                    AnchorPoint = Vector2.new(0, 0.5),
                    Image = "rbxassetid://130663768058348",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 8, 0.5, 0),
                    Size = UDim2.new(0, 22, 0, 22),
                    BorderSizePixel = 0
                }):AddToTheme({ImageColor3 = 'Inactive Text'})

                Items["SearchInput"] = Library:Create("TextBox", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Searchbar"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = "",
                    Size = UDim2.new(0, 0, 0, 15),
                    Position = UDim2.new(0, 40, 0.5, -1),
                    AnchorPoint = Vector2.new(0, 0.5),
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    PlaceholderColor3 = Color3.fromRGB(155, 155, 155),
                    AutomaticSize = Enum.AutomaticSize.X,
                    PlaceholderText = "Search.."
                }):AddToTheme({TextColor3 = 'Text', PlaceholderColor3 = 'Inactive Text'})

                Items["Holder"] = Library:Create("ScrollingFrame", {
                    Name = "\0",
                    Parent = Items["OptionHolder"].Instance,
                    ScrollBarImageColor3 = Color3.fromRGB(0, 0, 0),
                    Active = true,
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    ScrollBarThickness = 0,
                    Size = UDim2.new(1, -20, 1, -55),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 10, 0, 45),
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.new(0, 0, 0, 0)
                })

                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["Holder"].Instance,
                    Padding = UDim.new(0, 4),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Dropdown.Items = Items
            end

            Dropdown.Holder = Items["OptionHolder"]

            function Dropdown:Set(Value)
                if Dropdown.Multi then
                    if type(Value) ~= "table" then
                        return
                    end

                    Dropdown.Value = Value

                    for Index, Value in Value do
                        local OptionData = Dropdown.Options[Value]

                        if not OptionData then
                            continue
                        end

                        OptionData.IsSelected = true
                        OptionData:ToggleState("Active")
                    end

                    Flags[Dropdown.Flag] = Value
                    Items["Value"].Instance.Text = table.concat(Value, ", ")
                else
                    if not Dropdown.Options[Value] then
                        return
                    end

                    local OptionData = Dropdown.Options[Value]

                    Dropdown.Value = Value

                    for Index, Value in Dropdown.Options do
                        if Value ~= OptionData then
                            Value.IsSelected = false
                            Value:ToggleState("Inactive")
                        else
                            Value.IsSelected = true
                            Value:ToggleState("Active")
                        end
                    end

                    Flags[Dropdown.Flag] = Value
                    Items["Value"].Instance.Text = Value
                end

                Library:SafeCall(Dropdown.Callback, Dropdown.Value)
            end

            function Dropdown:Add(Value)
                local OptionButton = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Holder"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 25),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Inline"]
                }):AddToTheme({BackgroundColor3 = 'Inline'})

                Library:Create("UICorner", {
                    Name = "\0",
                    Parent = OptionButton.Instance,
                    CornerRadius = UDim.new(0, 4)
                })

                local OptionText = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = OptionButton.Instance,
                    TextColor3 = Library.Theme["Text"],
                    TextTransparency = 0.5,
                    Text = Value,
                    Size = UDim2.new(0, 0, 0, 15),
                    AnchorPoint = Vector2.new(0, 0.5),
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 10, 0.5, 0),
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({TextColor3 = 'Text'})

                local OptionData = {
                    Button = OptionButton,
                    Name = Value,
                    Text = OptionText,
                    IsSelected = false
                }

                OptionButton:OnHover(function()
                    if OptionData.IsSelected then
                        return
                    end

                    OptionData.Text:Tween({TextTransparency = 0})
                end, function()
                    if OptionData.IsSelected then
                        return
                    end

                    OptionData.Text:Tween({TextTransparency = 0.5})
                end)

                function OptionData:ToggleState(Value)
                    if Value == "Active" then
                        OptionData.Button:Tween({BackgroundTransparency = 0})
                        OptionData.Text:Tween({TextTransparency = 0})
                    else
                        OptionData.Button:Tween({BackgroundTransparency = 1})
                        OptionData.Text:Tween({TextTransparency = 0.5})
                    end
                end

                function OptionData:Set()
                    OptionData.IsSelected = not OptionData.IsSelected

                    if Dropdown.Multi then
                        local Index = table.find(Dropdown.Value, OptionData.Name)

                        if Index then
                            table.remove(Dropdown.Value, Index)
                        else
                            table.insert(Dropdown.Value, OptionData.Name)
                        end

                        OptionData:ToggleState(Index and "Inactive" or "Active")

                        Flags[Dropdown.Flag] = Dropdown.Value

                        local TextFormat = #Dropdown.Value > 0 and table.concat(Dropdown.Value, ", ") or "..."
                        Items["Value"].Instance.Text = TextFormat
                    else
                        if OptionData.IsSelected then
                            Dropdown.Value = OptionData.Name
                            Flags[Dropdown.Flag] = OptionData.Name

                            OptionData.IsSelected = true
                            OptionData:ToggleState("Active")

                            for Index, Value in Dropdown.Options do
                                if Value ~= OptionData then
                                    Value.IsSelected = false
                                    Value:ToggleState("Inactive")
                                end
                            end

                            Items["Value"].Instance.Text = OptionData.Name
                        else
                            Dropdown.Value = nil
                            Flags[Dropdown.Flag] = nil

                            OptionData.IsSelected = false
                            OptionData:ToggleState("Inactive")

                            Items["Value"].Instance.Text = "..."
                        end
                    end

                    Library:SafeCall(Dropdown.Callback, Dropdown.Value)
                end

                OptionData.Button:Connect("MouseButton1Down", function()
                    OptionData:Set()
                end)

                Dropdown.Options[OptionData.Name] = OptionData
                return OptionData
            end

            function Dropdown:Remove(Option)
                if Dropdown.Options[Option] then
                    Dropdown.Options[Option].Button.Instance:Destroy()
                    Dropdown.Options[Option] = nil
                end
            end

            function Dropdown:Refresh(List)
                for Index, Value in Dropdown.Options do
                    Dropdown:Remove(Value.Name)
                end

                for Index, Value in List do
                    Dropdown:Add(Value)
                end
            end

            function Dropdown:SetText(Text)
                Items["Text"].Instance.Text = tostring(Text)
            end

            function Dropdown:SetVisibility(Bool)
                Items["Dropdown"].Instance.Visible = Bool
            end

            local OptionHolder = Items["OptionHolder"].Instance
            local RealDropdown = Items["RealDropdown"].Instance

            local IsSettings = Dropdown.Section and Dropdown.Section.IsSettings

            -- one CanvasGroup fades the whole list, so no child text can be left behind
            local Group = Library:Create("CanvasGroup", {Name = "\0", Parent = Library.PopupHolder.Instance, BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, GroupTransparency = 1}).Instance
            OptionHolder.Parent = Group
            OptionHolder.Position = UDim2.new()
            OptionHolder.Size = UDim2.fromScale(1, 1)
            OptionHolder.Visible = true

            local Token = 0
            local ListInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

            function Dropdown:SetOpen(Bool)
                if Dropdown.IsOpen == Bool then
                    return
                end

                Dropdown.IsOpen = Bool
                Token += 1
                local Current = Token

                local X = RealDropdown.AbsolutePosition.X
                local Y = RealDropdown.AbsolutePosition.Y + RealDropdown.AbsoluteSize.Y + GuiInset

                if Bool then
                    Items["Icon"]:Tween({Rotation = -90})
                    if not Group.Visible then
                        Group.Position = UDim2.fromOffset(X, Y)
                    end
                    Group.Size = UDim2.fromOffset(RealDropdown.AbsoluteSize.X, Dropdown.MaxSize)
                    Group.Visible = true

                    for Index, Value in Library.OpenFrames do
                        if Value ~= IsSettings and not Params.Parent then
                            Value:SetOpen(false)
                        end
                    end

                    Library.OpenFrames[Dropdown] = Dropdown
                else
                    Items["Icon"]:Tween({Rotation = 0})
                    Library.OpenFrames[Dropdown] = nil
                end

                TweenService:Create(Group, ListInfo, {Position = UDim2.fromOffset(X, Y + (Bool and 10 or 0))}):Play()

                local Fade = TweenService:Create(Group, ListInfo, {GroupTransparency = Bool and 0 or 1})
                Fade.Completed:Once(function()
                    if Token == Current and not Bool then
                        Group.Visible = false
                    end
                end)
                Fade:Play()

                local Descendants = OptionHolder:GetDescendants()
                table.insert(Descendants, OptionHolder)

                for Index, Value in Descendants do
                    if Value.ClassName:find("UI") then
                        continue
                    end

                    if not Params.Parent then
                        Value.ZIndex = Dropdown.IsOpen and Library.ZIndexOrder.OptionHolder or 1
                    else
                        Value.ZIndex = Dropdown.IsOpen and Library.ZIndexOrder.OptionHolder + 3 or 1
                    end
                end
            end

            Items["RealDropdown"]:Connect("MouseButton1Down", function()
                Dropdown:SetOpen(not Dropdown.IsOpen)
            end)

            Library:Connect(UserInputService.InputBegan, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    if Dropdown.IsOpen then
                        if Items["OptionHolder"]:IsMouseOverFrame() then
                            return
                        end

                        Dropdown:SetOpen(false)
                    end
                end
            end)

            Items["SearchInput"]:Connect("Focused", function()
                Items["SearchIcon"]:ChangeItemTheme({ImageColor3 = "Text"})
                Items["SearchIcon"]:Tween({ImageColor3 = Library.Theme.Text})
            end)

            Items["SearchInput"]:Connect("Changed", function(Property)
                if Property == "Text" then
                    for Index, Value in Dropdown.Options do
                        if string.find(string.lower(tostring(Value.Name)), string.lower(Items["SearchInput"].Instance.Text), 1, true) then
                            Value.Button.Instance.Visible = true
                        else
                            Value.Button.Instance.Visible = false
                        end
                    end
                end
            end)

            Items["SearchInput"]:Connect("FocusLost", function()
                Items["SearchIcon"]:ChangeItemTheme({ImageColor3 = "Inactive Text"})
                Items["SearchIcon"]:Tween({ImageColor3 = Library.Theme["Inactive Text"]})
            end)

            for Index, Value in Dropdown.OptionItems do
                Dropdown:Add(Value)
            end

            Dropdown:Set(Dropdown.Default)

            SetFlags[Dropdown.Flag] = function(Value)
                Dropdown:Set(Value)
            end

            return setmetatable(Dropdown, Library)
        end

        Library.Label = function(Self, Params)
            Params = Params or { }

            local Label = {
                Name = Params.Name or Params.name or "Label",

                Window = Self.Window,
                Page = Self.Page,
                Section = Self,

                Items = { }
            }

            local Parent

            if Params.Parent then
                Parent = Params.Parent
            else
                Parent = Label.Section.Items["Content"]
            end

            local Items = { } do
                Items["Label"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Parent.Instance,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 20),
                    BorderSizePixel = 0
                })

                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Label"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = Label.Name,
                    AnchorPoint = Vector2.new(0, 0.5),
                    Size = UDim2.new(0, 0, 0, 15),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 0, 0.5, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({TextColor3 = 'Text'})

                Items["SubElements"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Label"].Instance,
                    AnchorPoint = Vector2.new(1, 0),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(1, 0, 0, 0),
                    Size = UDim2.new(0, 0, 1, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                })

                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["SubElements"].Instance,
                    FillDirection = Enum.FillDirection.Horizontal,
                    Padding = UDim.new(0, 8),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Label.Items = Items
            end

            function Label:SetVisibility(Bool)
                Items["Label"].Instance.Visible = Bool
            end

            function Label:SetText(Text)
                Items["Text"].Instance.Text = tostring(Text)
            end

            function Label:Colorpicker(Data)
                Data = Data or { }

                local Colorpicker = {
                    Flag = Data.Flag or Data.flag or (Data.Name or Data.name or Label.Name),
                    Default = Data.Default or Data.default or Color3.fromRGB(255, 255, 255),
                    Callback = Data.Callback or Data.callback or function() end,
                    Alpha = Data.Alpha or Data.alpha or 0,

                    Window = Label.Window,
                    Page = Label.Page,
                    Section = Label.Section,
                }

                local NewColorpicker, ColorpickerItems = Library:CreateColorpicker({
                    Parent = Items["SubElements"],
                    Page = Colorpicker.Page,
                    Section = Colorpicker.Section,
                    Flag = Colorpicker.Flag,
                    Default = Colorpicker.Default,
                    Callback = Colorpicker.Callback,
                    Alpha = Colorpicker.Alpha
                })

                return NewColorpicker
            end

            function Label:Keybind(Data)
                Data = Data or { }

                local Keybind = {
                    Name = Data.Name or Data.name or Label.Name,
                    Flag = Data.Flag or Data.flag or (Data.Name or Data.name or Label.Name),
                    Default = Data.Default or Data.default or Enum.KeyCode.E,
                    Callback = Data.Callback or Data.callback or function() end,
                    Mode = Data.Mode or Data.mode or "Toggle",
                    NoList = Data.NoList,

                    Window = Label.Window,
                    Page = Label.Page,
                    Section = Label.Section,
                }

                local NewKeybind, KeybindItems = Library:CreateKeybind({
                    Parent = Items["SubElements"],
                    Name = Keybind.Name,
                    NoList = Keybind.NoList,
                    Page = Keybind.Page,
                    Section = Keybind.Section,
                    Flag = Keybind.Flag,
                    Default = Keybind.Default,
                    Mode = Keybind.Mode,
                    Callback = Keybind.Callback
                })

                return NewKeybind
            end

            Label:SetText(Label.Name)

            return setmetatable(Label, Library)
        end

        Library.Textbox = function(Self, Params)
            Params = Params or { }

            local Textbox = {
                Name = Params.Name or Params.name or "Textbox",
                Flag = Params.Flag or Params.flag or (Params.Name or Params.name),
                Default = Params.Default or Params.default or "",
                Callback = Params.Callback or Params.callback or function() end,
                Finished = Params.Finished or Params.finished or false,
                Placeholder = Params.Placeholder or Params.placeholder or "",
                Numeric = Params.Numeric or Params.numeric or false,

                Window = Self.Window,
                Page = Self.Page,
                Section = Self,
                Value = "",

                Items = { },
            }

            local Parent

            if Params.Parent then
                Parent = Params.Parent
            else
                Parent = Textbox.Section.Items["Content"]
            end

            local Items = { } do
                Items["Textbox"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Parent.Instance,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 55),
                    BorderSizePixel = 0
                })

                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Textbox"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = Textbox.Name,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(0, 0, 0, 15),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({TextColor3 = 'Text'})

                Items["Background"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Textbox"].Instance,
                    ClipsDescendants = true,
                    AnchorPoint = Vector2.new(0, 1),
                    Size = UDim2.new(1, 0, 0, 30),
                    BackgroundTransparency = 0.10000000149011612,
                    Position = UDim2.new(0, 0, 1, 0),
                    Selectable = true,
                    Active = true,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element"]
                }):AddToTheme({BackgroundColor3 = 'Element'})

                Library:Create("UICorner", {
                    Name = "\0",
                    Parent = Items["Background"].Instance
                })

                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(229, 229, 229))
                }
                })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    Color = Library.Theme["Outline"],
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                }):AddToTheme({Color = 'Outline'})

                Items["Input"] = Library:Create("TextBox", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Background"].Instance,
                    Active = false,
                    Selectable = false,
                    AnchorPoint = Vector2.new(0, 0.5),
                    PlaceholderColor3 = Library.Theme["Inactive Text"],
                    PlaceholderText = Textbox.Placeholder,
                    Size = UDim2.new(1, -20, 0, 15),
                    TextColor3 = Library.Theme["Text"],
                    Text = "",
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    CursorPosition = -1,
                    Position = UDim2.new(0, 10, 0.5, 0),
                    BorderSizePixel = 0
                }):AddToTheme({TextColor3 = 'Text', PlaceholderColor3 = 'Inactive Text'})

                Items["Background"]:OnHover(function()
                    Items["Background"]:Tween({BackgroundColor3 = Library.Theme["Hovered Element"]})
                end, function()
                    Items["Background"]:Tween({BackgroundColor3 = Library.Theme["Element"]})
                end)

                Textbox.Items = Items
            end

            function Textbox:SetVisibility(Bool)
                Items["Textbox"].Instance.Visible = Bool
            end

            function Textbox:SetText(Text)
                Items["Text"].Instance.Text = tostring(Text)
            end

            function Textbox:Set(Value)
                if Textbox.Numeric then
                    if (not tonumber(Value)) and string.len(tostring(Value)) > 0 then
                        Value = Textbox.Value
                    end
                end

                Textbox.Value = Value
                Items["Input"].Instance.Text = Value
                Flags[Textbox.Flag] = Value

                Library:SafeCall(Textbox.Callback, Value)
            end

            if Textbox.Finished then
                Items["Input"]:Connect("FocusLost", function(PressedEnterQuestionMark)
                    if PressedEnterQuestionMark then
                        Textbox:Set(Items["Input"].Instance.Text)
                    end
                end)
            else
                Library:Connect(Items["Input"].Instance:GetPropertyChangedSignal("Text"), function()
                    Textbox:Set(Items["Input"].Instance.Text)
                end)
            end

            Textbox:Set(Textbox.Default)

            SetFlags[Textbox.Flag] = function(Value)
                Textbox:Set(Value)
            end

            return setmetatable(Textbox, Library)
        end

        Library.KeybindList = function(Self, Params)
            if Library.KeyList then
                return Library.KeyList
            end

            Params = Params or { }

            local KeybindList = {
                Name = Params.Name or Params.name or "Keybind List",
                Keys = { },
                Items = { }
            }

            local Items = { } do
                Items["KeybindList"] = Library:MakePanel(Library.Holder.Instance, 12)
                local Panel = Items["KeybindList"].Instance
                Panel.Position = UDim2.fromOffset(14, math.floor(getViewport().Y * 0.4))
                Panel.Size = UDim2.fromOffset(220, 0)
                Panel.AutomaticSize = Enum.AutomaticSize.Y
                Items["KeybindList"]:MakeDraggable()
                Library:AddScale(Panel)
                Library:Create("UIListLayout", {Name = "\0", Parent = Panel, SortOrder = Enum.SortOrder.LayoutOrder})

                local Header = Library:Create("Frame", {Name = "\0", Parent = Panel, Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = 1})

                Items["Title"] = Library:MakeText(Header.Instance, KeybindList.Name, "Text")
                Items["Title"].Instance.Position = UDim2.fromOffset(14, 0)
                Items["Title"].Instance.Size = UDim2.new(1, -28, 1, 0)

                Library:Create("Frame", {Name = "\0", Parent = Header.Instance, Position = UDim2.new(0, 12, 1, -1), Size = UDim2.new(1, -24, 0, 1), BorderSizePixel = 0, BackgroundColor3 = Library.Theme["Hovered Element"]}):AddToTheme({BackgroundColor3 = 'Hovered Element'})

                Items["Content"] = Library:Create("Frame", {Name = "\0", Parent = Panel, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = 2})
                Library:Create("UIPadding", {Name = "\0", Parent = Items["Content"].Instance, PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14)})
                Library:Create("UIListLayout", {Name = "\0", Parent = Items["Content"].Instance, SortOrder = Enum.SortOrder.LayoutOrder})

                KeybindList.Items = Items
            end

            local RowTween = TweenInfo.new(0.4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
            local RowHeight = 18
            local RowSlot = RowHeight + 6
            local Slide = 14

            -- rows stay hidden until SetStatus(true)
            function KeybindList:Add(Name, Key)
                local Row = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Content"].Instance,
                    BackgroundTransparency = 1,
                    ClipsDescendants = true,
                    Size = UDim2.new(1, 0, 0, 0),
                    Visible = false,
                    BorderSizePixel = 0
                })

                local function MakeLabel(Text, ThemeKey, Alignment, Offset)
                    return Library:Create("TextLabel", {
                        Name = "\0",
                        FontFace = Library.Font,
                        TextSize = Library.FontSize,
                        Parent = Row.Instance,
                        Text = Text,
                        TextColor3 = Library.Theme[ThemeKey],
                        TextTransparency = 1,
                        TextXAlignment = Alignment,
                        Position = UDim2.new(0, Offset, 0, 0),
                        Size = UDim2.new(1, 0, 0, RowHeight),
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0
                    }):AddToTheme({TextColor3 = ThemeKey})
                end

                local Left = MakeLabel(tostring(Name), "Text", Enum.TextXAlignment.Left, -Slide)
                local Right = MakeLabel(string.upper(tostring(Key or "None")), "Inactive Text", Enum.TextXAlignment.Right, Slide)

                local Entry = { Active = false }

                function Entry:Set(NewName, NewKey)
                    if NewName ~= nil then
                        Left.Instance.Text = tostring(NewName)
                    end

                    if NewKey ~= nil then
                        Right.Instance.Text = string.upper(tostring(NewKey))
                    end
                end

                function Entry:SetKey(NewKey)
                    Entry:Set(nil, NewKey)
                end

                function Entry:SetStatus(Bool)
                    if Entry.Active == Bool then
                        return
                    end

                    Entry.Active = Bool

                    if Bool then
                        Row.Instance.Visible = true
                    else
                        task.delay(0.4, function()
                            if not Entry.Active and Row.Instance.Parent then
                                Row.Instance.Visible = false
                            end
                        end)
                    end

                    local Transparency = Bool and 0 or 1
                    Row:Tween({Size = UDim2.new(1, 0, 0, Bool and RowSlot or 0)}, RowTween)
                    Left:Tween({TextTransparency = Transparency, Position = UDim2.new(0, Bool and 0 or -Slide, 0, 0)}, RowTween)
                    Right:Tween({TextTransparency = Transparency, Position = UDim2.new(0, Bool and 0 or Slide, 0, 0)}, RowTween)
                end

                function Entry:Remove()
                    local Index = table.find(KeybindList.Keys, Entry)
                    if Index then
                        table.remove(KeybindList.Keys, Index)
                    end

                    Row.Instance:Destroy()
                end

                table.insert(KeybindList.Keys, Entry)
                return Entry
            end

            function KeybindList:SetVisibility(Bool)
                Items["KeybindList"].Instance.Visible = Bool
            end

            function KeybindList:SetText(Text)
                Items["Title"].Instance.Text = tostring(Text)
            end

            Library.KeyList = KeybindList
            Library.KeybindListObject = KeybindList

            -- keybinds created before the list existed
            for _, Keybind in Library.Keybinds do
                Keybind:AttachList(KeybindList)
            end

            return KeybindList
        end

        Library.ESPPreview = function(Self, Params)
            if Library.ESPPreviewObject then
                return Library.ESPPreviewObject
            end

            Params = Params or { }

            local Window = (Self.Items and Self.Items.MainFrame and Self) or Library.CurrentWindow
            assert(Window, "ESPPreview: create a Window first")

            local ESPPreview = {
                Name = Params.Name or Params.name or "Character Preview",
                Window = Window,
                Model = nil,
                Enabled = false,
                Spinning = false,
                Items = { },
                Settings = { Boxes = false, Names = false, Health = false, Distance = false }
            }

            local Items = { } do
                -- parented to the ScreenGui: MainFrame clips its descendants
                Items["Holder"] = Library:Create("CanvasGroup", {
                    Name = "\0",
                    Parent = Library.PopupHolder.Instance,
                    BorderSizePixel = 0,
                    BackgroundTransparency = 0.08,
                    BackgroundColor3 = Library.Theme["Background"],
                    GroupTransparency = 0
                }):AddToTheme({BackgroundColor3 = 'Background'})
                Library:Create("UICorner", {Name = "\0", Parent = Items["Holder"].Instance, CornerRadius = UDim.new(0, 14)})
                local Panel = Items["Holder"].Instance
                Panel.Size = UDim2.fromOffset(230, 330)
                Panel.Visible = false
                Library:AddScale(Panel)
                Library:MakeCloseButton(Panel, function()
                    ESPPreview:SetVisibility(false)
                end)

                Items["Title"] = Library:MakeText(Panel, ESPPreview.Name, "Text")
                Items["Title"].Instance.Position = UDim2.fromOffset(14, 0)
                Items["Title"].Instance.Size = UDim2.new(1, -28, 0, 40)

                Library:Create("Frame", {Name = "\0", Parent = Panel, Position = UDim2.fromOffset(12, 40), Size = UDim2.new(1, -24, 0, 1), BorderSizePixel = 0, BackgroundColor3 = Library.Theme["Hovered Element"]}):AddToTheme({BackgroundColor3 = 'Hovered Element'})

                local Stage = Library:Create("Frame", {Name = "\0", Parent = Panel, Position = UDim2.fromOffset(10, 50), Size = UDim2.new(1, -20, 1, -94), BorderSizePixel = 0, BackgroundColor3 = Library.Theme["Inline"]}):AddToTheme({BackgroundColor3 = 'Inline'})
                Library:Create("UICorner", {Name = "\0", Parent = Stage.Instance, CornerRadius = UDim.new(0, 10)})

                Items["Preview"] = Library:Create("TextButton", {Name = "\0", Parent = Stage.Instance, Text = "", AutoButtonColor = false, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, BorderSizePixel = 0})

                Items["Viewport"] = Library:Create("ViewportFrame", {Name = "\0", Parent = Items["Preview"].Instance, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Ambient = Color3.fromRGB(200, 200, 200), LightColor = Color3.fromRGB(255, 255, 255), BorderSizePixel = 0})

                Items["Box"] = Library:Create("Frame", {Name = "\0", Parent = Items["Preview"].Instance, BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ZIndex = 2})
                Library:Create("UICorner", {Name = "\0", Parent = Items["Box"].Instance, CornerRadius = UDim.new(0, 6)})
                Library:Create("UIStroke", {Name = "\0", Parent = Items["Box"].Instance, Color = Library.Theme["Accent"], Thickness = 1}):AddToTheme({Color = 'Accent'})

                local function MakeTag(Text, ThemeKey, AnchorY)
                    local Tag = Library:MakeText(Items["Preview"].Instance, Text, ThemeKey, 14)
                    Tag.Instance.TextXAlignment = Enum.TextXAlignment.Center
                    Tag.Instance.AnchorPoint = Vector2.new(0.5, AnchorY)
                    Tag.Instance.Size = UDim2.fromOffset(200, 16)
                    Tag.Instance.Visible = false
                    Tag.Instance.ZIndex = 2
                    return Tag
                end

                Items["Name"] = MakeTag(LocalPlayer.DisplayName, "Text", 1)
                Items["Distance"] = MakeTag("[25m]", "Inactive Text", 0)

                Items["HealthBg"] = Library:Create("Frame", {Name = "\0", Parent = Items["Preview"].Instance, BackgroundColor3 = Color3.fromRGB(20, 20, 20), BorderSizePixel = 0, Visible = false, ZIndex = 2})
                Items["HealthFill"] = Library:Create("Frame", {Name = "\0", Parent = Items["HealthBg"].Instance, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0.75), BackgroundColor3 = Color3.fromRGB(88, 255, 88), BorderSizePixel = 0, ZIndex = 3})
                for _, Bar in { Items["HealthBg"], Items["HealthFill"] } do
                    Library:Create("UICorner", {Name = "\0", Parent = Bar.Instance, CornerRadius = UDim.new(1, 0)})
                end

                Items["Bottom"] = Library:Create("Frame", {Name = "\0", Parent = Panel, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, -12), Size = UDim2.new(1, -28, 0, 20), BackgroundTransparency = 1, BorderSizePixel = 0})

                ESPPreview.Items = Items
            end

            local Camera3D = Instance.new("Camera")
            Camera3D.Parent = Items["Viewport"].Instance
            Items["Viewport"].Instance.CurrentCamera = Camera3D

            local Pivot = Vector3.new(0, 2, 0)
            local Zoom, Yaw, Pitch = 6, math.rad(180), 0
            local YawVelocity = 0
            local Dragging, LastPosition = false, nil

            local function SetupModel(Character)
                if ESPPreview.Model then
                    ESPPreview.Model:Destroy()
                    ESPPreview.Model = nil
                end

                local Archivable = Character.Archivable
                Character.Archivable = true
                local Model = Character:Clone()
                Character.Archivable = Archivable

                local Root = Model and Model:FindFirstChild("HumanoidRootPart")
                if not Root then
                    return
                end

                for _, Value in Model:GetDescendants() do
                    if Value:IsA("LuaSourceContainer") then
                        Value:Destroy()
                    elseif Value:IsA("BasePart") then
                        Value.Anchored = true
                    end
                end

                Model.PrimaryPart = Root
                Model.Parent = Items["Viewport"].Instance
                ESPPreview.Model = Model
            end

            local function LoadCharacter(Character)
                task.spawn(function()
                    if not Character:WaitForChild("HumanoidRootPart", 10) then
                        return
                    end

                    local Deadline = os.clock() + 5
                    while not LocalPlayer:HasAppearanceLoaded() and os.clock() < Deadline do
                        task.wait(0.1)
                    end
                    task.wait(0.25)

                    -- skip if respawned or unloaded while waiting
                    if LocalPlayer.Character == Character and Items["Holder"].Instance.Parent then
                        SetupModel(Character)
                    end
                end)
            end

            if LocalPlayer.Character then
                LoadCharacter(LocalPlayer.Character)
            end
            Library:Connect(LocalPlayer.CharacterAdded, LoadCharacter)

            Items["Preview"]:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    Dragging, LastPosition, YawVelocity = true, Input.Position, 0
                end
            end)

            Library:Connect(UserInputService.InputEnded, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    Dragging = false
                end
            end)

            Library:Connect(UserInputService.InputChanged, function(Input)
                if not Dragging then
                    return
                end

                if Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch then
                    local Delta = Input.Position - LastPosition
                    LastPosition = Input.Position

                    Yaw -= math.rad(Delta.X * 0.7)
                    Pitch = math.clamp(Pitch - math.rad(Delta.Y * 0.7), math.rad(-80), math.rad(80))
                    YawVelocity = -Delta.X * 0.01
                end
            end)

            Items["Preview"]:Connect("InputChanged", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseWheel then
                    Zoom = math.clamp(Zoom - Input.Position.Z, 4, 20)
                end
            end)

            -- screen rectangle of the model's bounding box inside the viewport
            local function ProjectBounds(Model, Size)
                local Center, Extents = Model:GetBoundingBox()
                local TanHalf = math.tan(math.rad(Camera3D.FieldOfView) / 2)
                local MinX, MinY, MaxX, MaxY = math.huge, math.huge, -math.huge, -math.huge

                for X = -1, 1, 2 do
                    for Y = -1, 1, 2 do
                        for Z = -1, 1, 2 do
                            local World = Center:PointToWorldSpace(Extents * Vector3.new(X, Y, Z) / 2)
                            local Point = Camera3D.CFrame:PointToObjectSpace(World)
                            local Depth = -Point.Z

                            if Depth <= 0.1 then
                                return nil
                            end

                            local ScreenX = Size.X / 2 + Point.X / (Depth * TanHalf) * (Size.Y / 2)
                            local ScreenY = Size.Y / 2 - Point.Y / (Depth * TanHalf) * (Size.Y / 2)

                            MinX, MaxX = math.min(MinX, ScreenX), math.max(MaxX, ScreenX)
                            MinY, MaxY = math.min(MinY, ScreenY), math.max(MaxY, ScreenY)
                        end
                    end
                end

                return MinX, MinY, MaxX - MinX, MaxY - MinY
            end

            local function FollowWindow()
                local Main = Window.Items.MainFrame.Instance
                local Holder = Items["Holder"].Instance
                local Visible = ESPPreview.Enabled and Window.IsOpen and Main.Visible

                if not Visible then
                    if ESPPreview.Enabled == false and Holder.Visible and Holder.GroupTransparency < 1 then
                        -- fading out handled by SetVisibility
                    else
                        Holder.Visible = false
                    end
                    Dragging = false
                    return false
                end

                if not Holder.Visible then
                    Holder.Visible = true
                    Holder.GroupTransparency = 0
                end

                local X = Main.Position.X.Offset + Main.AbsoluteSize.X + 10
                if X + Holder.AbsoluteSize.X > Holder.Parent.AbsoluteSize.X then
                    X = math.max(0, Main.Position.X.Offset - Holder.AbsoluteSize.X - 10)
                end

                local MaxY = math.max(0, Holder.Parent.AbsoluteSize.Y - Holder.AbsoluteSize.Y)
                Holder.Position = UDim2.fromOffset(X, math.clamp(Main.Position.Y.Offset, 0, MaxY))
                return true
            end

            Library:Connect(RunService.RenderStepped, function(DeltaTime)
                if not FollowWindow() then
                    return
                end

                if not Dragging then
                    if ESPPreview.Spinning then
                        Yaw += math.rad(35) * DeltaTime
                    else
                        Yaw += YawVelocity
                        YawVelocity *= 0.95
                    end
                end

                Camera3D.CFrame = CFrame.lookAt(Pivot + Vector3.new(0, 0, Zoom), Pivot)

                local Model = ESPPreview.Model
                local X, Y, Width, Height
                if Model and Model.PrimaryPart then
                    Model:PivotTo(CFrame.new(Pivot) * CFrame.Angles(Pitch, Yaw, 0))
                    X, Y, Width, Height = ProjectBounds(Model, Items["Viewport"].Instance.AbsoluteSize / Library.WindowScale)
                end

                local Settings = ESPPreview.Settings
                local HasRect = X ~= nil

                Items["Box"].Instance.Visible = HasRect and Settings.Boxes
                Items["Name"].Instance.Visible = HasRect and Settings.Names
                Items["Distance"].Instance.Visible = HasRect and Settings.Distance
                Items["HealthBg"].Instance.Visible = HasRect and Settings.Health

                if HasRect then
                    Items["Box"].Instance.Position = UDim2.fromOffset(X, Y)
                    Items["Box"].Instance.Size = UDim2.fromOffset(Width, Height)
                    Items["Name"].Instance.Position = UDim2.fromOffset(X + Width / 2, Y - 2)
                    Items["Distance"].Instance.Position = UDim2.fromOffset(X + Width / 2, Y + Height + 2)
                    Items["HealthBg"].Instance.Position = UDim2.fromOffset(X - 7, Y)
                    Items["HealthBg"].Instance.Size = UDim2.fromOffset(3, Height)
                end
            end)

            Library:Toggle({
                Name = "Spin",
                Flag = "ESPPreviewSpin",
                Parent = Items["Bottom"],
                Callback = function(Value)
                    ESPPreview.Spinning = Value
                end
            })

            function ESPPreview:SetVisibility(Bool)
                ESPPreview.Enabled = Bool
                local Holder = Items["Holder"].Instance
                if Bool then
                    Holder.Visible = true
                    Holder.GroupTransparency = 1
                    TweenService:Create(Holder, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {GroupTransparency = 0}):Play()
                else
                    local t = TweenService:Create(Holder, TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {GroupTransparency = 1})
                    t:Play()
                    t.Completed:Once(function()
                        if not ESPPreview.Enabled then
                            Holder.Visible = false
                        end
                    end)
                end
                FollowWindow()
            end

            function ESPPreview:SetText(Text)
                Items["Title"].Instance.Text = tostring(Text)
            end

            function ESPPreview:SetSetting(Name, Value)
                ESPPreview.Settings[Name] = Value
            end

            FollowWindow()

            Library.ESPPreviewObject = ESPPreview
            return ESPPreview
        end

        Library.InitWindow = function(Self, Win)
            local Target = Win or (Self and Self.Items and Self.Items.Pages and Self) or Library.CurrentWindow or Self
            local SettingsPage = Target:Page({Name = "Settings", Icon = "rbxassetid://122377900702229"})

            local ConfigsSection = SettingsPage:Section({Name = "Configs", Side = 1})
            local ThemingSection = SettingsPage:Section({Name = "Theming", Side = 2})

            local ConfigName
            local ConfigSelected
            local ConfigsFolder = Library.Directory .. Library.Folders.Configs .. "/"

            do
                local ConfigsDropdown = ConfigsSection:Dropdown({
                    Name = "Configs",
                    Flag = "ConfigsDropdown",
                    MaxSize = 150,
                    Items = { },
                    Multi = false,
                    Callback = function(Value)
                        ConfigSelected = Value
                    end
                })

                ConfigsSection:Textbox({
                    Name = "Config name",
                    Flag = "ConfigName",
                    Placeholder = "Config name",
                    Callback = function(Value)
                        ConfigName = Value
                    end
                })

                ConfigsSection:Button({
                    Name = "Create",
                    Callback = function()
                        if ConfigName then
                            if ConfigName == "" then
                                return
                            end

                            writefile(ConfigsFolder .. ConfigName .. ".json", Library:GetConfig())
                            Library:GetConfigsList(ConfigsDropdown)

                            Library:Notification("Success", "Created config ".. ConfigName .. " succesfully", 3)
                        end
                    end
                })

                ConfigsSection:Button({
                    Name = "Delete",
                    Callback = function()
                        if ConfigSelected then
                            if isfile(ConfigsFolder .. ConfigSelected .. ".json") then
                                delfile(ConfigsFolder .. ConfigSelected .. ".json")
                                Library:GetConfigsList(ConfigsDropdown)

                                Library:Notification("Success", "Deleted config ".. ConfigSelected .. " succesfully", 3)
                            end
                        end
                    end
                })

                ConfigsSection:Button({
                    Name = "Load",
                    Callback = function()
                        if ConfigSelected then
                            if isfile(ConfigsFolder.. ConfigSelected .. ".json") then
                                local ConfigContent = readfile(ConfigsFolder.. ConfigSelected .. ".json")
                                local Success, Error = Library:LoadConfig(ConfigContent)

                                if Success then
                                    Library:Notification("Success", "Loaded config ".. ConfigSelected .. " succesfully", 3)
                                else
                                    Library:Notification("Error", "Failed to load config ".. ConfigSelected .. "\n" .. Error, 3)
                                end
                            end
                        end
                    end
                })

                ConfigsSection:Button({
                    Name = "Save",
                    Callback = function()
                        if ConfigSelected then
                            if isfile(ConfigsFolder.. ConfigSelected .. ".json") then
                                local Success, Error = pcall(function()
                                    writefile(ConfigsFolder .. ConfigSelected .. ".json", Library:GetConfig())
                                end)

                                if Success then
                                    Library:Notification("Success", "Saved config ".. ConfigSelected .. " succesfully", 3)
                                else
                                    Library:Notification("Error", "Failed to save config ".. ConfigSelected .. "\n" .. Error, 3)
                                end
                            end
                        end
                    end
                })

                ConfigsSection:Button({
                    Name = "Refresh",
                    Callback = function()
                        Library:GetConfigsList(ConfigsDropdown)
                    end
                })

                ConfigsSection:Button({
                    Name = "Unload Library",
                    Callback = function()
                        Library:Exit()
                    end
                })

                local wm = Library:Watermark({Name = "Sentinel Hub"})
                local kb = Library:KeybindList({Name = "Keybinds"})

                for Flag, Panel in { Watermark = wm, KeybindList = kb } do
                    SetFlags[Flag] = function(Value)
                        Flags[Flag] = Value
                        Panel:SetVisibility(Value)
                    end
                    SetFlags[Flag](true)
                end

                -- still saved in configs; changed from the profile menu
                SetFlags.UIBind = function(Value)
                    local Key = tostring(Value.Key)
                    Library.MenuKeybind = Key
                    Flags.UIBind = {Key = Key, Mode = "Toggle"}
                end
                SetFlags.UIBind({Key = Enum.KeyCode.RightShift})

                Library:GetConfigsList(ConfigsDropdown)
            end

            do
                for Index, Value in Library.Theme do
                    ThemingSection:Label({Name = Index}):Colorpicker({
                        Name = Index,
                        Flag = Index,
                        Default = Value,
                        Callback = function(Value)
                            Library.Theme[Index] = Value
                            Library:ChangeTheme(Index, Value)
                        end
                    })
                end
            end
        end
    end
end
getgenv().Library = Library

local SentinelHub = {}
function SentinelHub:Window(params)
    local Logo = params.Logo and "rbxassetid://" .. (tostring(params.Logo):gsub("rbxassetid://", ""))
    local real = Library:Window({Name = params.Name or "Sentinel Hub", Logo = Logo})
    local wrapper = {}
    function wrapper:Tab(info)
        local tab = {}
        function tab:SubTab(sub)
            return real:Page({Name = sub.Name, Icon = "rbxassetid://97387794662218"})
        end
        return tab
    end
    return wrapper
end
getgenv().SentinelHub = SentinelHub

return Library