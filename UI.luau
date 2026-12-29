-- made with ai dont come in discord and say we use ai we obv used it only for the ui Thx!!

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
    Title = "Sentinel Hub",
    GameName = "Loading game..",
    GameNameLabels = { },
    Subscription = { DaysLeft = 59 }, -- display value only; feed it with Library:SetSubscriptionDays
    ScaledPanels = { },
    WindowsScale = 1,
    ChatHandler = nil, -- function(text): connect your chat backend here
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

    Holder = nil,
    UnusedHolder = nil,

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
            ["Accent"] = Color3.fromRGB(255, 122, 182)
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
        for _, Connection in Library.Connections do
            Connection:Disconnect()
        end

        for _, Thread in Library.Threads do
            coroutine.close(Thread)
        end

        if Self.Holder then
            Self.Holder.Instance:Destroy()
        end

        if Self.UnusedHolder then
            Self.UnusedHolder.Instance:Destroy()
        end

        Library = nil
        getgenv().Library = nil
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
                BackgroundColor3 = Color3.fromRGB(255, 122, 182),
                BackgroundTransparency = 1,
                Text = "",
                BorderSizePixel = 0,
                AutoButtonColor = false,
                Parent = Gui,
                ZIndex = 99999,
            })

            if Name ~= "BottomRight" then
                local Vertical = Name == "Left" or Name == "Right"
                local Far = (Name == "Right" or Name == "Bottom") and 1 or 0
                local Line = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Button.Instance,
                    AnchorPoint = Vertical and Vector2.new(Far, 0) or Vector2.new(0, Far),
                    Position = Vertical and UDim2.new(Far, 0, 0, 14) or UDim2.new(0, 14, Far, 0),
                    Size = Vertical and UDim2.new(0, 1, 1, -28) or UDim2.new(1, -28, 0, 1),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    ZIndex = 99999
                })
                Line:AddToTheme({BackgroundColor3 = "Accent"})
                Button.Line = Line.Instance
            end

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
                if Value.Button.Line then
                    Value.Button.Line.BackgroundTransparency = (Value.Side == Side) and 0.2 or 1
                end
            end
        end

        local EndResizing = function()
            Resizing = false
            CurrentSide = nil

            for Index, Value in Edges do
                if Value.Button.Line then
                    Value.Button.Line.BackgroundTransparency = 1
                end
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
            local dx = MouseLocation.X - StartMouse.X
            local dy = MouseLocation.Y - StartMouse.Y

            local UIScale = Gui:FindFirstChildOfClass("UIScale")
            local Scale = UIScale and UIScale.Scale or 1
            local sx, sy = dx / Scale, dy / Scale
            local x, y = StartPosition.X, StartPosition.Y
            local w, h = StartSize.X, StartSize.Y

            if CurrentSide == "L" then
                x = StartPosition.X + dx
                w = StartSize.X - sx
            elseif CurrentSide == "R" then
                w = StartSize.X + sx
            elseif CurrentSide == "T" then
                y = StartPosition.Y + dy
                h = StartSize.Y - sy
            elseif CurrentSide == "B" then
                h = StartSize.Y + sy
            elseif CurrentSide == "BR" then
                w = StartSize.X + sx
                h = StartSize.Y + sy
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
        local Decoded = HttpService:JSONDecode(Config)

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
                    Transparency = 1 - Colorpicker.Alpha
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
                Colorpicker.Alpha = Alpha or 0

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
                InputBegan = UserInputService.InputBegan:Connect(function(Input)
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
            Library:Create("UIStroke", {Name = "\0", Parent = Panel.Instance, Color = Library.Theme["Outline"], ApplyStrokeMode = Enum.ApplyStrokeMode.Border}):AddToTheme({Color = 'Outline'})

            if Library.Holder and Parent == Library.Holder.Instance then
                local Scale = Library:Create("UIScale", {Name = "\0", Parent = Panel.Instance, Scale = Library.WindowsScale})
                table.insert(Library.ScaledPanels, Scale.Instance)
            end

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
                Panel.Size = UDim2.fromOffset(0, 46)
                Panel.AutomaticSize = Enum.AutomaticSize.X
                Items["Watermark"]:MakeDraggable()

                Library:Create("UIPadding", {Name = "\0", Parent = Panel, PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 6)})
                Library:Create("UIListLayout", {Name = "\0", Parent = Panel, FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder})

                Items["Logo"] = Library:Create("ImageLabel", {Name = "\0", Parent = Panel, Image = Watermark.Logo, Size = UDim2.fromOffset(30, 30), BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = 1})
                Library:Create("UICorner", {Name = "\0", Parent = Items["Logo"].Instance, CornerRadius = UDim.new(1, 0)})

                local Titles = Library:Create("Frame", {Name = "\0", Parent = Panel, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = 2})
                Library:Create("UIListLayout", {Name = "\0", Parent = Titles.Instance, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 1), SortOrder = Enum.SortOrder.LayoutOrder})
                Items["Title"] = Library:MakeText(Titles.Instance, Watermark.Name, "Text", 15)
                Items["Title"].Instance.Size = UDim2.fromOffset(0, 18)
                Items["Title"].Instance.LayoutOrder = 1
                Library:FitText(Items["Title"].Instance, 0)
                Items["Game"] = Library:MakeText(Titles.Instance, "", "Inactive Text", 13)
                Items["Game"].Instance.Size = UDim2.fromOffset(0, 15)
                Items["Game"].Instance.LayoutOrder = 2
                Library:FitText(Items["Game"].Instance, 0)
                Library:BindGameName(Items["Game"].Instance)

                Library:Create("Frame", {Name = "\0", Parent = Panel, Size = UDim2.fromOffset(1, 28), BorderSizePixel = 0, BackgroundTransparency = 0.75, BackgroundColor3 = Library.Theme["Inactive Text"], LayoutOrder = 3}):AddToTheme({BackgroundColor3 = 'Inactive Text'})

                for Order, Stat in { {"FPS", 58}, {"Ping", 54} } do
                    local Key, Width = Stat[1], Stat[2]
                    if Order > 1 then
                        Library:Create("Frame", {Name = "\0", Parent = Panel, Size = UDim2.fromOffset(1, 14), BorderSizePixel = 0, BackgroundTransparency = 0.8, BackgroundColor3 = Library.Theme["Inactive Text"], LayoutOrder = 2 + Order * 2}):AddToTheme({BackgroundColor3 = 'Inactive Text'})
                    end
                    Items[Key] = Library:MakeText(Panel, "", "Text", 14)
                    Items[Key].Instance.RichText = true
                    Items[Key].Instance.TextXAlignment = Enum.TextXAlignment.Center
                    Items[Key].Instance.Size = UDim2.new(0, Width, 1, 0)
                    Items[Key].Instance.LayoutOrder = 3 + Order * 2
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
                Label.Instance.Text = string.format('%s <font color="#%s">%s</font>', Value, Library.Theme["Inactive Text"]:ToHex(), Name)
            end

            SetStat(Items["FPS"], "FPS", 0)
            SetStat(Items["Ping"], "ms", 0)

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
                SetStat(Items["Ping"], "ms", Ok and Ping or 0)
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

            Library.WatermarkInstance = Watermark
            return setmetatable(Watermark, Library)
        end

        Library.Window = function(Self, Params)
            Params = Params or { }

            local Window = {
                Name = Params.Name or Params.name or Library.Title,
                Logo = Params.Logo or Params.logo or Library.Logo,

                IsOpen = true,
                Pages = { },
                Items = { }
            }

            local Items = { } do
                local vp = getViewport()
                local small = isSmallScreen()
                local defaultW = small and 520 or math.clamp(math.floor(vp.X * 0.46), 540, 680)
                local defaultH = small and 340 or math.clamp(math.floor(vp.Y * 0.54), 360, 460)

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
                    Position = UDim2.new(1, -4, 1, -4),
                    Size = UDim2.new(0, 24, 0, 24),
                    BackgroundTransparency = 0.15,
                    BackgroundColor3 = Library.Theme["Inline"],
                    Text = "",
                    AutoButtonColor = false,
                    ZIndex = 100050,
                    BorderSizePixel = 0
                }):AddToTheme({BackgroundColor3 = 'Inline'})

                Library:Create("UICorner", {Name = "\0", Parent = Items["SizeGrip"].Instance, CornerRadius = UDim.new(0, 6)})
                Library:Create("UIStroke", {Name = "\0", Parent = Items["SizeGrip"].Instance, Color = Library.Theme["Outline"], ApplyStrokeMode = Enum.ApplyStrokeMode.Border}):AddToTheme({Color = 'Outline'})

                Items["SizeGripIcon"] = Library:Create("ImageLabel", {
                    Name = "\0",
                    Parent = Items["SizeGrip"].Instance,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    Size = UDim2.new(0, 14, 0, 14),
                    BackgroundTransparency = 1,
                    Image = "rbxassetid://138588001096729",
                    ImageColor3 = Library.Theme["Accent"],
                    BorderSizePixel = 0,
                    ZIndex = 100051
                }):AddToTheme({ImageColor3 = 'Accent'})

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
                            startSize = gui.AbsoluteSize / (Window.Scale or 1)
                            input.Changed:Connect(function()
                                if input.UserInputState == Enum.UserInputState.End then
                                    draggingGrip = false
                                end
                            end)
                        end
                    end)

                    -- drag-only grip (no auto size cycling)

                    UserInputService.InputChanged:Connect(function(input)
                        if not draggingGrip then return end
                        if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
                        local delta = (input.Position - startMouse) / (Window.Scale or 1)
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

                Items["Title"] = Library:MakeText(Items["Top"].Instance, Window.Name, "Text", 17)
                Items["Title"].Instance.Position = UDim2.fromOffset(56, 11)
                Items["Title"].Instance.Size = UDim2.new(1, -62, 0, 20)
                Items["Title"].Instance.TextScaled = true
                Library:Create("UITextSizeConstraint", {Name = "\0", Parent = Items["Title"].Instance, MaxTextSize = 17})

                Items["Game"] = Library:MakeText(Items["Top"].Instance, "", "Inactive Text", 14)
                Items["Game"].Instance.Position = UDim2.fromOffset(56, 32)
                Items["Game"].Instance.Size = UDim2.new(1, -62, 0, 16)
                Items["Game"].Instance.TextTruncate = Enum.TextTruncate.AtEnd
                Library:BindGameName(Items["Game"].Instance)

                Items["Pages"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Side"].Instance,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 0, 0, 60),
                    Size = UDim2.new(1, 0, 1, -122),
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
                    BackgroundColor3 = Library.Theme["Outline"]
                }):AddToTheme({BackgroundColor3 = 'Outline'})

                Items["Searchbar"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Topbar"].Instance,
                    AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, -10, 0, 10),
                    Size = UDim2.fromOffset(40, 40),
                    ClipsDescendants = true,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Inline"]
                }):AddToTheme({BackgroundColor3 = 'Inline'})

                Library:Create("UICorner", {
                    Name = "\0",
                    Parent = Items["Searchbar"].Instance
                })

                Items["Icon"] = Library:Create("ImageLabel", {
                    Name = "\0",
                    Parent = Items["Searchbar"].Instance,
                    ImageColor3 = Color3.fromRGB(155, 155, 155),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Image = "rbxassetid://130663768058348",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 20, 0.5, 0),
                    Size = UDim2.new(0, 22, 0, 22),
                    BorderSizePixel = 0
                })

                Items["SearchInput"] = Library:Create("TextBox", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Searchbar"].Instance,
                    Visible = false,
                    AnchorPoint = Vector2.new(0, 0.5),
                    PlaceholderColor3 = Color3.fromRGB(155, 155, 155),
                    PlaceholderText = "Search what you need.",
                    ClearTextOnFocus = false,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Size = UDim2.new(1, -52, 1, 0),
                    TextColor3 = Library.Theme["Text"],
                    Text = "",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 42, 0.5, 0),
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
                if not Bool and Window.CloseOverlays then
                    Window.CloseOverlays()
                end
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

            Library.CurrentWindow = Window
            Library:BuildChrome(Window)
            return setmetatable(Window, Library)
        end

        Library.Page = function(Self, Params)
            Params = Params or { }

            local Page = {
                Name = Params.Name or Params.name or "Page",
                Icon = Params.Icon or Params.icon or "rbxassetid://97387794662218",

                Window = Self,
                ColumnsData = { },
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
                if Page.Window.ClearSearch then
                    Page.Window.ClearSearch()
                end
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
                Section.Page.SectionList = Section.Page.SectionList or { }
                table.insert(Section.Page.SectionList, Section)
            end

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

            function Toggle:Set(Bool)
                Toggle.Value = Bool

                if Bool then
                    Items["Circle"]:ChangeItemTheme({BackgroundColor3 = "Accent"})
                    Items["Circle"]:Tween({
                        AnchorPoint = Vector2.new(1, 0.5),
                        Position = UDim2.new(1, -3, 0.5, 0),
                        BackgroundTransparency = 0,
                        BackgroundColor3 = Library.Theme.Accent
                    })

                    Items["CheckImage"]:Tween({ImageTransparency = 0, Rotation = 0})
                    Items["Text"]:Tween({TextTransparency = 0})
                else
                    Items["Circle"]:ChangeItemTheme({BackgroundColor3 = function()
                        return Color3.fromRGB(255, 255, 255)
                    end})
                    Items["Circle"]:Tween({
                        AnchorPoint = Vector2.new(0, 0.5),
                        Position = UDim2.new(0, 3, 0.5, 0),
                        BackgroundTransparency = 0.6,
                        BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    })

                    Items["CheckImage"]:Tween({ImageTransparency = 1, Rotation = 180})
                    Items["Text"]:Tween({TextTransparency = 0.5})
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

            Items["Toggle"]:Connect("MouseButton1Down", function()
                Toggle:Set(not Toggle.Value)
            end)

            Toggle:Set(Toggle.Default)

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

            local Debounce = false
            local OptionHolder = Items["OptionHolder"].Instance
            local RealDropdown = Items["RealDropdown"].Instance

            local IsSettings = Dropdown.Section and Dropdown.Section.IsSettings

            function Dropdown:SetOpen(Bool)
                if Debounce then
                    return
                end

                Dropdown.IsOpen = Bool

                Debounce = true

                if Dropdown.IsOpen then
                    Items["Icon"]:Tween({Rotation = -90})
                    OptionHolder.Position = UDim2.new(0, RealDropdown.AbsolutePosition.X, 0, RealDropdown.AbsolutePosition.Y + RealDropdown.AbsoluteSize.Y + GuiInset)
                    OptionHolder.Size = UDim2.new(0, RealDropdown.AbsoluteSize.X, 0, Dropdown.MaxSize)

                    OptionHolder.Parent = Library.Holder.Instance
                    OptionHolder.Visible = true
                    Items["OptionHolder"]:Tween({Position = UDim2.new(0, RealDropdown.AbsolutePosition.X, 0, RealDropdown.AbsolutePosition.Y + RealDropdown.AbsoluteSize.Y + 10 + GuiInset)})

                    Items["OptionHolder"]:FadeDescendants(true, function()
                        Debounce = false
                    end)

                    for Index, Value in Library.OpenFrames do
                        if Value ~= IsSettings and not Params.Parent then
                            Value:SetOpen(false)
                        end
                    end

                    Library.OpenFrames[Dropdown] = Dropdown
                else
                    Items["Icon"]:Tween({Rotation = 0})
                    Items["OptionHolder"]:Tween({Position = UDim2.new(0, RealDropdown.AbsolutePosition.X, 0, RealDropdown.AbsolutePosition.Y + RealDropdown.AbsoluteSize.Y - 10 + GuiInset)})
                    Items["OptionHolder"]:FadeDescendants(false, function()
                        OptionHolder.Parent = Library.UnusedHolder.Instance
                        Debounce = false
                    end)

                    if Library.OpenFrames[Dropdown] then
                        Library.OpenFrames[Dropdown] = nil
                    end
                end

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
                if Index == "Text" then
                    for Index, Value in Dropdown.Options do
                        if string.find(string.lower(Value.Name), string.lower(Items["SearchInput"].Instance.Text)) then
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
                Items["Holder"] = Library:MakePanel(Library.Holder.Instance, 14)
                local Panel = Items["Holder"].Instance
                Panel.Size = UDim2.fromOffset(230, 330)

                Items["Title"] = Library:MakeText(Panel, ESPPreview.Name, "Text")
                Items["Title"].Instance.Position = UDim2.fromOffset(14, 0)
                Items["Title"].Instance.Size = UDim2.new(1, -54, 0, 40)
                Library:MakeCloseButton(Panel, function()
                    ESPPreview:SetVisibility(false)
                end)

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

            local PreviewFader = Library:MakeFader(Items["Holder"].Instance)

            local function FollowWindow()
                local Main = Window.Items.MainFrame.Instance
                local Holder = Items["Holder"].Instance
                local Visible = ESPPreview.Enabled and Window.IsOpen and Main.Visible

                PreviewFader:Set(Visible)
                if not Visible then
                    Dragging = false
                end
                if not Holder.Visible then
                    return false
                end

                local X = Main.Position.X.Offset + Main.AbsoluteSize.X + 10
                if X + Holder.AbsoluteSize.X > Holder.Parent.AbsoluteSize.X then
                    X = math.max(0, Main.Position.X.Offset - Holder.AbsoluteSize.X - 10)
                end

                local Stack = Holder.AbsoluteSize.Y
                local Chat = Library.ChatObject
                if Chat and Chat.Enabled then
                    Stack += Chat.Panel.AbsoluteSize.Y + 10
                end
                local MaxY = math.max(0, Holder.Parent.AbsoluteSize.Y - Stack)
                Holder.Position = UDim2.fromOffset(X + (1 - PreviewFader:Alpha()) * 14, math.clamp(Main.Position.Y.Offset, 0, MaxY))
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
                    X, Y, Width, Height = ProjectBounds(Model, Items["Viewport"].Instance.AbsoluteSize)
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

        -- fades a whole panel, the ViewportFrame included
        Library.MakeFader = function(Self, Panel)
            local Fader = { Shown = false }
            local Driver = Instance.new("NumberValue")
            local Base = { }
            local Tween

            local function Apply()
                local Alpha = Driver.Value
                local All = Panel:GetDescendants()
                table.insert(All, Panel)
                for _, Object in All do
                    local Names
                    if Object:IsA("UIStroke") then
                        Names = { "Transparency" }
                    elseif Object:IsA("GuiObject") then
                        Names = { "BackgroundTransparency" }
                        if Object:IsA("TextLabel") or Object:IsA("TextButton") or Object:IsA("TextBox") then
                            table.insert(Names, "TextTransparency")
                        elseif Object:IsA("ImageLabel") or Object:IsA("ViewportFrame") then
                            table.insert(Names, "ImageTransparency")
                        elseif Object:IsA("ScrollingFrame") then
                            table.insert(Names, "ScrollBarImageTransparency")
                        end
                    else
                        continue
                    end
                    Base[Object] = Base[Object] or { }
                    for _, Name in Names do
                        if Base[Object][Name] == nil then
                            Base[Object][Name] = Object[Name]
                        end
                        Object[Name] = 1 - (1 - Base[Object][Name]) * Alpha
                    end
                end
            end

            Driver.Changed:Connect(Apply)
            Panel.Visible = false

            function Fader:Alpha()
                return Driver.Value
            end

            function Fader:Set(Bool)
                if Fader.Shown == Bool then
                    return
                end
                Fader.Shown = Bool
                if Tween then
                    Tween:Cancel()
                end
                if Bool then
                    Apply()
                    Panel.Visible = true
                end
                Tween = TweenService:Create(Driver, TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Value = Bool and 1 or 0})
                Tween.Completed:Once(function(State)
                    if State ~= Enum.PlaybackState.Completed then
                        return
                    end
                    if Bool then
                        table.clear(Base) -- recapture next time, controls may change while shown
                    else
                        Panel.Visible = false
                    end
                end)
                Tween:Play()
            end

            return Fader
        end

        Library.AutoScale = function(Self)
            if not isSmallScreen() then
                return 1
            end
            local Viewport = getViewport()
            return math.clamp(math.min(Viewport.X * 0.82 / 520, Viewport.Y * 0.8 / 340), 0.55, 0.8)
        end

        Library.BindGameName = function(Self, Label)
            table.insert(Library.GameNameLabels, Label)
            Label.Text = Library.GameName
            if Library.GameNameRequested then
                return
            end
            Library.GameNameRequested = true

            task.spawn(function()
                local Ok, Info = pcall(function()
                    return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
                end)
                if not Library then
                    return
                end
                Library.GameName = (Ok and Info and Info.Name) or "Unknown game"
                for _, Target in Library.GameNameLabels do
                    Target.Text = Library.GameName
                end
            end)
        end

        local function MakeArrow(Parent)
            local Arrow = Library:Create("Frame", {Name = "\0", Parent = Parent, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(8, 12), BackgroundTransparency = 1, BorderSizePixel = 0})
            for _, Stroke in { {4, 45}, {8, -45} } do
                Library:Create("Frame", {Name = "\0", Parent = Arrow.Instance, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(4, Stroke[1]), Size = UDim2.fromOffset(7, 1), Rotation = Stroke[2], BorderSizePixel = 0, BackgroundColor3 = Library.Theme["Inactive Text"]}):AddToTheme({BackgroundColor3 = 'Inactive Text'})
            end
            return Arrow
        end

        Library.MakeCloseButton = function(Self, Parent, Callback)
            local Button = Library:Create("TextButton", {Name = "\0", Text = "", AutoButtonColor = false, Parent = Parent, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 8), Size = UDim2.fromOffset(24, 24), BackgroundTransparency = 1, BorderSizePixel = 0})
            for _, Angle in { 45, -45 } do
                Library:Create("Frame", {Name = "\0", Parent = Button.Instance, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(14, 2), Rotation = Angle, BorderSizePixel = 0, BackgroundColor3 = Library.Theme["Inactive Text"]}):AddToTheme({BackgroundColor3 = 'Inactive Text'})
            end
            Button:Connect("MouseButton1Click", Callback)
            return Button
        end

        Library.ChatPanel = function(Self, Window)
            if Library.ChatObject then
                return Library.ChatObject
            end

            local Chat = { Enabled = false, Count = 0 }
            local Holder = Library:MakePanel(Library.Holder.Instance, 14)
            local Panel = Holder.Instance
            Panel.Size = UDim2.fromOffset(230, 220)
            Chat.Panel = Panel

            local Title = Library:MakeText(Panel, "Chat", "Text")
            Title.Instance.Position = UDim2.fromOffset(14, 0)
            Title.Instance.Size = UDim2.new(1, -54, 0, 40)
            Library:MakeCloseButton(Panel, function()
                Chat.Enabled = false
            end)
            Library:Create("Frame", {Name = "\0", Parent = Panel, Position = UDim2.fromOffset(12, 40), Size = UDim2.new(1, -24, 0, 1), BorderSizePixel = 0, BackgroundColor3 = Library.Theme["Hovered Element"]}):AddToTheme({BackgroundColor3 = 'Hovered Element'})

            local Messages = Library:Create("ScrollingFrame", {Name = "\0", Parent = Panel, Position = UDim2.fromOffset(12, 48), Size = UDim2.new(1, -24, 1, -92), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 2, BackgroundTransparency = 1, BorderSizePixel = 0})
            Library:Create("UIListLayout", {Name = "\0", Parent = Messages.Instance, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder})

            local Box = Library:Create("Frame", {Name = "\0", Parent = Panel, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 10, 1, -10), Size = UDim2.new(1, -20, 0, 30), BorderSizePixel = 0, BackgroundColor3 = Library.Theme["Inline"]}):AddToTheme({BackgroundColor3 = 'Inline'})
            Library:Create("UICorner", {Name = "\0", Parent = Box.Instance, CornerRadius = UDim.new(0, 8)})
            local Input = Library:Create("TextBox", {Name = "\0", Parent = Box.Instance, FontFace = Library.Font, TextSize = 14, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -16, 1, 0), Text = "", PlaceholderText = "Message..", ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true}):AddToTheme({TextColor3 = 'Text', PlaceholderColor3 = 'Inactive Text'})

            function Chat:AddMessage(Author, Text)
                Chat.Count += 1
                local Label = Library:MakeText(Messages.Instance, `{Author}: {Text}`, "Text", 14)
                Label.Instance.Size = UDim2.new(1, -4, 0, 0)
                Label.Instance.AutomaticSize = Enum.AutomaticSize.Y
                Label.Instance.TextWrapped = true
                Label.Instance.LayoutOrder = Chat.Count
                Messages.Instance.CanvasPosition = Vector2.new(0, 1e6)
            end

            Input:Connect("FocusLost", function(Enter)
                local Text = Input.Instance.Text
                if not Enter or Text == "" then
                    return
                end
                Input.Instance.Text = ""
                Chat:AddMessage(LocalPlayer.DisplayName, Text)
                if Library.ChatHandler then
                    task.spawn(Library.ChatHandler, Text)
                end
            end)

            if not Library.ChatHandler then
                Chat:AddMessage("System", "Not connected. Messages stay on your screen.")
            end

            local ChatFader = Library:MakeFader(Panel)

            Library:Connect(RunService.RenderStepped, function()
                local Main = Window.Items.MainFrame.Instance
                ChatFader:Set(Chat.Enabled and Window.IsOpen and Main.Visible)
                if not Panel.Visible then
                    return
                end

                local Screen = Panel.Parent.AbsoluteSize
                local Preview = Library.ESPPreviewObject
                local Above = Preview and Preview.Enabled and Preview.Items.Holder.Instance
                local X, Y
                if Above then
                    X = Above.Position.X.Offset
                    Y = Above.Position.Y.Offset + Above.AbsoluteSize.Y + 10
                else
                    X = Main.Position.X.Offset + Main.AbsoluteSize.X + 10
                    if X + Panel.AbsoluteSize.X > Screen.X then
                        X = math.max(0, Main.Position.X.Offset - Panel.AbsoluteSize.X - 10)
                    end
                    Y = Main.Position.Y.Offset
                end
                Panel.Position = UDim2.fromOffset(X + (1 - ChatFader:Alpha()) * 14, math.clamp(Y, 0, math.max(0, Screen.Y - Panel.AbsoluteSize.Y)))
            end)

            Library.ChatObject = Chat
            return Chat
        end

        Library.SetSubscriptionDays = function(Self, Days)
            Library.Subscription.DaysLeft = Days
            for _, Label in Library.DaysLabels or { } do
                Label.Text = `{Days} days left`
            end
        end

        local function BuildSearch(Window)
            local Bar = Window.Items.Searchbar.Instance
            local Icon = Window.Items.Icon.Instance
            local Input = Window.Items.SearchInput.Instance
            local Info = TweenInfo.new(0.55, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut)
            local Token = 0
            Input.TextTransparency = 1
            local Hidden = { }
            local Open = false

            local Button = Library:Create("TextButton", {Name = "\0", Text = "", AutoButtonColor = false, Parent = Bar, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 5})

            local function Restore()
                for Object in Hidden do
                    Object.Visible = true
                end
                table.clear(Hidden)
            end

            local function Hide(Object)
                if Object.Visible then
                    Hidden[Object] = true
                    Object.Visible = false
                end
            end

            local function TextOf(Object)
                local Parts = { }
                local All = Object:GetDescendants()
                table.insert(All, Object)
                for _, Value in All do
                    if Value:IsA("TextLabel") then
                        table.insert(Parts, Value.Text)
                    end
                end
                return string.lower(table.concat(Parts, " "))
            end

            local function Filter()
                Restore()
                local Query = string.lower(Input.Text)
                if Query == "" then
                    return
                end
                for _, Page in Window.Pages do
                    if not Page.Active then
                        continue
                    end
                    for _, Section in Page.SectionList or { } do
                        if string.find(string.lower(Section.Name), Query, 1, true) then
                            continue
                        end
                        local Any = false
                        for _, Child in Section.Items.Content.Instance:GetChildren() do
                            if Child:IsA("GuiObject") then
                                if string.find(TextOf(Child), Query, 1, true) then
                                    Any = Any or Child.Visible
                                else
                                    Hide(Child)
                                end
                            end
                        end
                        if not Any then
                            Hide(Section.Items.Section.Instance)
                        end
                    end
                end
            end

            local function SetOpen(Bool)
                Open = Bool
                Token += 1
                local Current = Token
                Button.Instance.Visible = not Bool
                if Bool then
                    Input.Visible = true
                end
                -- pink icon while collapsed means a filter is still applied
                local Color = (not Bool and Input.Text ~= "") and Library.Theme.Accent or Color3.fromRGB(155, 155, 155)
                TweenService:Create(Icon, Info, {ImageColor3 = Color}):Play()
                TweenService:Create(Input, Info, {TextTransparency = Bool and 0 or 1}):Play()
                local Tween = TweenService:Create(Bar, Info, {Size = Bool and UDim2.new(1, -20, 0, 40) or UDim2.fromOffset(40, 40)})
                Tween.Completed:Once(function()
                    if Token == Current and not Bool then
                        Input.Visible = false
                    end
                end)
                Tween:Play()
            end

            Button:Connect("MouseButton1Click", function()
                SetOpen(true)
                task.defer(Input.CaptureFocus, Input)
            end)
            -- fires for Enter and for clicks elsewhere; the filter stays so results can be clicked
            Library:Connect(Input.FocusLost, function()
                SetOpen(false)
            end)
            Library:Connect(Input:GetPropertyChangedSignal("Text"), Filter)
            Library:Connect(UserInputService.InputBegan, function(Event)
                if not Open or (Event.UserInputType ~= Enum.UserInputType.MouseButton1 and Event.UserInputType ~= Enum.UserInputType.Touch) then
                    return
                end
                local Local = Vector2.new(Event.Position.X, Event.Position.Y) - Bar.AbsolutePosition
                if Local.X < 0 or Local.Y < 0 or Local.X > Bar.AbsoluteSize.X or Local.Y > Bar.AbsoluteSize.Y then
                    Input:ReleaseFocus()
                    SetOpen(false)
                end
            end)

            Window.ClearSearch = function()
                Input.Text = ""
                Restore()
                Icon.ImageColor3 = Color3.fromRGB(155, 155, 155)
            end
            Window.CollapseSearch = function()
                Input:ReleaseFocus()
                SetOpen(false)
            end
        end

        Library.BuildChrome = function(Self, Window)
            local Main = Window.Items.MainFrame.Instance
            local Side = Window.Items.Side.Instance
            Library.DaysLabels = { }

            local MenuScale = Library:Create("UIScale", {Name = "\0", Parent = Main}).Instance
            BuildSearch(Window)

            local Auto = Library:AutoScale()
            Window.Scale = Auto
            MenuScale.Scale = Auto
            Library.WindowsScale = Auto
            for _, Object in Library.ScaledPanels do
                Object.Scale = Auto
            end
            local View = getViewport()
            Main.Position = UDim2.fromOffset(math.floor((View.X - Main.Size.X.Offset * Auto) / 2), math.floor((View.Y - Main.Size.Y.Offset * Auto) / 2))

            local function MakeProfile(Parent, Handle)
                local Avatar = Library:Create("ImageLabel", {Name = "\0", Parent = Parent, Position = UDim2.fromOffset(8, 7), Size = UDim2.fromOffset(38, 38), BackgroundTransparency = 1, BorderSizePixel = 0})

                local Name = Library:MakeText(Parent, LocalPlayer.DisplayName, "Text", 15)
                Name.Instance.Position = UDim2.fromOffset(54, 8)
                Name.Instance.Size = UDim2.new(1, -78, 0, 18)
                Name.Instance.TextTruncate = Enum.TextTruncate.AtEnd

                local Days = Library:MakeText(Parent, Handle or `{Library.Subscription.DaysLeft} days left`, "Inactive Text", 13)
                Days.Instance.Position = UDim2.fromOffset(54, 27)
                Days.Instance.Size = UDim2.new(1, -78, 0, 16)
                if not Handle then
                    table.insert(Library.DaysLabels, Days.Instance)
                end

                task.spawn(function()
                    local Ok, Image = pcall(Players.GetUserThumbnailAsync, Players, LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
                    if Ok and Library then
                        Avatar.Instance.Image = Image
                    end
                end)
            end

            local Card = Library:Create("TextButton", {Name = "\0", Text = "", AutoButtonColor = false, Parent = Side, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 8, 1, -8), Size = UDim2.new(1, -16, 0, 52), BorderSizePixel = 0, BackgroundColor3 = Library.Theme["Inline"]}):AddToTheme({BackgroundColor3 = 'Inline'})
            Library:Create("UICorner", {Name = "\0", Parent = Card.Instance, CornerRadius = UDim.new(0, 10)})
            MakeProfile(Card.Instance)
            MakeArrow(Card.Instance)

            local Info = TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

            local function Raise(Object, Depth)
                if Object:IsA("GuiObject") then
                    Object.ZIndex = Depth
                end
                for _, Child in Object:GetChildren() do
                    Raise(Child, Depth + 1)
                end
            end

            -- a panel that fades and grows in from its anchor corner
            local function MakeFlyout(Width, Anchor)
                local Group = Library:Create("CanvasGroup", {Name = "\0", Parent = Library.Holder.Instance, AnchorPoint = Anchor, Size = UDim2.fromOffset(Width, 0), AutomaticSize = Enum.AutomaticSize.Y, GroupTransparency = 1, Visible = false, BorderSizePixel = 0, BackgroundColor3 = Library.Theme["Inline"]}):AddToTheme({BackgroundColor3 = 'Inline'}).Instance
                Library:Create("UICorner", {Name = "\0", Parent = Group, CornerRadius = UDim.new(0, 12)})
                local Stroke = Library:Create("UIStroke", {Name = "\0", Parent = Group, Color = Library.Theme["Hovered Element"], Transparency = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}):AddToTheme({Color = 'Hovered Element'}).Instance
                local Scale = Library:Create("UIScale", {Name = "\0", Parent = Group, Scale = 0.94}).Instance
                Library:Create("UIListLayout", {Name = "\0", Parent = Group, SortOrder = Enum.SortOrder.LayoutOrder})
                Library:Create("UIPadding", {Name = "\0", Parent = Group, PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6)})

                local Flyout = { Group = Group, IsOpen = false }
                local Token = 0

                function Flyout:SetOpen(Bool)
                    if Flyout.IsOpen == Bool then
                        return
                    end
                    Flyout.IsOpen = Bool
                    Token += 1
                    local Current = Token
                    local Target = Window.Scale or 1
                    if Bool then
                        Group.Visible = true
                    end
                    TweenService:Create(Stroke, Info, {Transparency = Bool and 0 or 1}):Play()
                    TweenService:Create(Scale, Info, {Scale = Bool and Target or Target * 0.94}):Play()
                    local Fade = TweenService:Create(Group, Info, {GroupTransparency = Bool and 0 or 1})
                    Fade.Completed:Once(function()
                        if Token == Current and not Bool then
                            Group.Visible = false
                        end
                    end)
                    Fade:Play()
                end

                function Flyout:Rescale()
                    if Flyout.IsOpen then
                        TweenService:Create(Scale, Info, {Scale = Window.Scale or 1}):Play()
                    end
                end

                return Flyout
            end

            local Menu = MakeFlyout(220, Vector2.new(0, 1))
            local Submenus = { }

            local function CloseSubmenus(Except)
                for _, Entry in Submenus do
                    if Entry ~= Except then
                        Entry.Flyout:SetOpen(false)
                        Entry.Row.BackgroundTransparency = 1
                    end
                end
            end

            local function CloseMenu()
                CloseSubmenus()
                Menu:SetOpen(false)
            end

            local Header = Library:Create("Frame", {Name = "\0", Parent = Menu.Group, Size = UDim2.new(1, 0, 0, 54), BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = 1})
            MakeProfile(Header.Instance, "@" .. LocalPlayer.Name)

            local function MakeDivider(Order)
                local Slot = Library:Create("Frame", {Name = "\0", Parent = Menu.Group, Size = UDim2.new(1, 0, 0, 9), BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = Order})
                Library:Create("Frame", {Name = "\0", Parent = Slot.Instance, Position = UDim2.fromOffset(14, 4), Size = UDim2.new(1, -28, 0, 1), BorderSizePixel = 0, BackgroundColor3 = Library.Theme["Hovered Element"]}):AddToTheme({BackgroundColor3 = 'Hovered Element'})
            end

            MakeDivider(2)
            local Plan = Library:Create("Frame", {Name = "\0", Parent = Menu.Group, Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = 3})
            local PlanName = Library:MakeText(Plan.Instance, "Subscription", "Inactive Text", 14)
            PlanName.Instance.Position = UDim2.fromOffset(14, 0)
            PlanName.Instance.Size = UDim2.new(0, 90, 1, 0)
            local PlanDays = Library:MakeText(Plan.Instance, `{Library.Subscription.DaysLeft} days left`, "Accent", 14)
            PlanDays.Instance.Position = UDim2.new(1, -124, 0, 0)
            PlanDays.Instance.Size = UDim2.new(0, 110, 1, 0)
            PlanDays.Instance.TextXAlignment = Enum.TextXAlignment.Right
            table.insert(Library.DaysLabels, PlanDays.Instance)
            MakeDivider(4)

            local function MakeRow(Order, Text, Value, Callback)
                local Row = Library:Create("TextButton", {Text = "", AutoButtonColor = false, Name = "\0", Parent = Menu.Group, Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = Order, BackgroundColor3 = Library.Theme["Hovered Element"]}):AddToTheme({BackgroundColor3 = 'Hovered Element'})
                local Label = Library:MakeText(Row.Instance, Text, "Text", 14)
                Label.Instance.Position = UDim2.fromOffset(14, 0)
                Label.Instance.Size = UDim2.new(1, -40, 1, 0)
                local Current = Library:MakeText(Row.Instance, Value, "Inactive Text", 14)
                Current.Instance.Position = UDim2.new(1, -90, 0, 0)
                Current.Instance.Size = UDim2.new(0, 60, 1, 0)
                Current.Instance.TextXAlignment = Enum.TextXAlignment.Right
                MakeArrow(Row.Instance)

                Row:OnHover(function()
                    Row.Instance.BackgroundTransparency = 0
                end, function()
                    local Entry = Submenus[Text]
                    if not (Entry and Entry.Flyout.IsOpen) then
                        Row.Instance.BackgroundTransparency = 1
                    end
                end)
                Row:Connect("MouseButton1Click", function()
                    Callback(Row.Instance)
                end)
                return Row.Instance, Current.Instance
            end

            local Choices = { "Auto", "75%", "90%", "100%", "115%", "130%" }
            local function ScaleOf(Choice)
                if Choice == "Auto" then
                    return Library:AutoScale()
                end
                return tonumber((string.gsub(Choice, "%%", ""))) / 100
            end

            local function MakeScaleRow(Order, Text, Apply)
                local Entry
                local Row, Current = MakeRow(Order, Text, Choices[1], function()
                    CloseSubmenus(Entry)
                    Entry.Flyout:SetOpen(not Entry.Flyout.IsOpen)
                end)
                Entry = { Row = Row, Flyout = MakeFlyout(130, Vector2.new(0, 0)) }
                Submenus[Text] = Entry

                local Labels = { }
                for Index, Choice in Choices do
                    local Option = Library:Create("TextButton", {Text = "", AutoButtonColor = false, Name = "\0", Parent = Entry.Flyout.Group, Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = Index, BackgroundColor3 = Library.Theme["Hovered Element"]}):AddToTheme({BackgroundColor3 = 'Hovered Element'})
                    local Label = Library:MakeText(Option.Instance, Choice, Index == 1 and "Text" or "Inactive Text", 14)
                    Label.Instance.Position = UDim2.fromOffset(14, 0)
                    Label.Instance.Size = UDim2.new(1, -14, 1, 0)
                    Labels[Choice] = Label

                    Option:OnHover(function()
                        Option.Instance.BackgroundTransparency = 0
                    end, function()
                        Option.Instance.BackgroundTransparency = 1
                    end)
                    Option:Connect("MouseButton1Click", function()
                        for Name, Other in Labels do
                            local Key = Name == Choice and "Text" or "Inactive Text"
                            Other:ChangeItemTheme({TextColor3 = Key})
                            Other.Instance.TextColor3 = Library.Theme[Key]
                        end
                        Current.Text = Choice
                        Apply(ScaleOf(Choice))
                        Entry.Flyout:SetOpen(false)
                        Row.BackgroundTransparency = 1
                    end)
                end
                Raise(Entry.Flyout.Group, 40)
            end

            MakeScaleRow(5, "Menu Scale", function(Scale)
                Window.Scale = Scale
                TweenService:Create(MenuScale, Info, {Scale = Scale}):Play()
                Menu:Rescale()
            end)
            MakeScaleRow(6, "Windows Scale", function(Scale)
                Library.WindowsScale = Scale
                for _, Object in Library.ScaledPanels do
                    TweenService:Create(Object, Info, {Scale = Scale}):Play()
                end
            end)
            MakeDivider(7)

            local function SetState(Label, On)
                local Key = On and "Accent" or "Inactive Text"
                Library.ThemeMap[Label].Properties = { TextColor3 = Key }
                Label.TextColor3 = Library.Theme[Key]
                Label.Text = On and "On" or "Off"
            end

            local _, PreviewState = MakeRow(8, "ESP Preview", "Off", function()
                CloseSubmenus()
                local Preview = Window:ESPPreview()
                Preview:SetVisibility(not Preview.Enabled)
            end)
            local _, ChatState = MakeRow(9, "Chat", "Off", function()
                CloseSubmenus()
                local Chat = Library:ChatPanel(Window)
                Chat.Enabled = not Chat.Enabled
            end)
            Raise(Menu.Group, 30)

            Card:Connect("MouseButton1Click", function()
                if Menu.IsOpen then
                    CloseMenu()
                else
                    Menu:SetOpen(true)
                end
            end)

            local function Inside(Object, Point)
                local Local = Point - Object.AbsolutePosition
                return Local.X >= 0 and Local.Y >= 0 and Local.X <= Object.AbsoluteSize.X and Local.Y <= Object.AbsoluteSize.Y
            end

            Library:Connect(UserInputService.InputBegan, function(Event)
                if not Menu.IsOpen or (Event.UserInputType ~= Enum.UserInputType.MouseButton1 and Event.UserInputType ~= Enum.UserInputType.Touch) then
                    return
                end
                local Point = Vector2.new(Event.Position.X, Event.Position.Y)
                if Inside(Menu.Group, Point) or Inside(Card.Instance, Point) then
                    return
                end
                for _, Entry in Submenus do
                    if Entry.Flyout.IsOpen and Inside(Entry.Flyout.Group, Point) then
                        return
                    end
                end
                CloseMenu()
            end)

            Window.CloseOverlays = function()
                CloseMenu()
                Window.CollapseSearch()
            end

            Library:Connect(RunService.RenderStepped, function()
                if not Menu.Group.Visible then
                    return
                end
                local Preview, Chat = Library.ESPPreviewObject, Library.ChatObject
                SetState(PreviewState, Preview ~= nil and Preview.Enabled)
                SetState(ChatState, Chat ~= nil and Chat.Enabled)
                local Origin = Library.Holder.Instance.AbsolutePosition
                local Screen = Library.Holder.Instance.AbsoluteSize
                local Offset = Card.Instance.AbsolutePosition - Origin
                Menu.Group.Position = UDim2.fromOffset(Offset.X, math.max(Menu.Group.AbsoluteSize.Y, Offset.Y - 8))

                for _, Entry in Submenus do
                    local Group = Entry.Flyout.Group
                    if not Group.Visible then
                        continue
                    end
                    local Base = Menu.Group.AbsolutePosition - Origin
                    local Right = Base.X + Menu.Group.AbsoluteSize.X + 8
                    local Fits = Right + Group.AbsoluteSize.X <= Screen.X
                    local Y = math.clamp(Entry.Row.AbsolutePosition.Y - Origin.Y - 6, 0, math.max(0, Screen.Y - Group.AbsoluteSize.Y))
                    Group.AnchorPoint = Vector2.new(Fits and 0 or 1, 0)
                    Group.Position = UDim2.fromOffset(Fits and Right or Base.X - 8, Y)
                end
            end)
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

                ConfigsSection:Label({Name = "UI Bind"}):Keybind({Flag = "UIBind", NoList = true, Mode = "Toggle", Default = Enum.KeyCode.RightShift, Callback = function(Value)
                    Library.MenuKeybind = Flags["UIBind"].Key
                end})

                local wm = Library:Watermark({Name = Library.Title})
                wm:SetVisibility(true)
                local kb = Library:KeybindList({Name = "Keybinds"})
                kb:SetVisibility(true)

                ConfigsSection:Toggle({
                    Name = "Watermark",
                    Flag = "Watermark",
                    Default = true,
                    Callback = function(Value)
                        if wm and wm.SetVisibility then wm:SetVisibility(Value) end
                    end
                })

                ConfigsSection:Toggle({
                    Name = "Keybind List",
                    Flag = "KeybindList",
                    Default = true,
                    Callback = function(Value)
                        if kb and kb.SetVisibility then kb:SetVisibility(Value) end
                    end
                })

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
    local real = Library:Window({Name = params.Name or Library.Title, Logo = Logo})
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
