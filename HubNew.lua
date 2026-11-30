-- no lo voy a ofuscar porque me da flojera xdxdxdxdxd

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local InviteRemote = ReplicatedStorage:WaitForChild("Invite")

local JumpKick = Remotes:WaitForChild("JumpKick")
local HandKick = Remotes:WaitForChild("HandKick")
local DoubleReg = Remotes:WaitForChild("DoubleReg")
local Stun = Remotes:WaitForChild("Stun")
local PushUp = Remotes:WaitForChild("PushUp")
local Bench = Remotes:WaitForChild("Bench")
local Dumbell = Remotes:WaitForChild("Dumbell")

-- Persistencia local del menu (requiere readfile/writefile del ejecutor).
local HttpService = game:GetService("HttpService")
local SAVE_FILE = "LereikHub_Config_" .. tostring(player.UserId) .. ".json"
local saved = { toggles = {}, hitboxes = {}, hitboxDefaultSize = "10", lastTab = "Farming" }
local persistenceAvailable = type(readfile) == "function" and type(writefile) == "function"
local function loadSettings()
    if not persistenceAvailable then return end
    local ok, result = pcall(function()
        if type(isfile) == "function" and not isfile(SAVE_FILE) then return nil end
        return HttpService:JSONDecode(readfile(SAVE_FILE))
    end)
    if ok and type(result) == "table" then
        if type(result.toggles) == "table" then saved.toggles = result.toggles end
        if type(result.hitboxes) == "table" then saved.hitboxes = result.hitboxes end
        if type(result.hitboxDefaultSize) == "string" then saved.hitboxDefaultSize = result.hitboxDefaultSize end
        if result.lastTab == "Farming" or result.lastTab == "PVP" or result.lastTab == "Utilities" then
            saved.lastTab = result.lastTab
        end
    end
end
loadSettings()
local function saveSettings()
    if not persistenceAvailable then return end
    local ok, err = pcall(function()
        writefile(SAVE_FILE, HttpService:JSONEncode(saved))
    end)
    if not ok then warn("LereikHub: no se pudieron guardar ajustes: " .. tostring(err)) end
end
local function saveToggle(key, active)
    saved.toggles[key] = active == true
    saveSettings()
end

local INTERVAL = 0

-- colors pa que se vea bien
local BG = Color3.fromRGB(13, 13, 18)
local PANEL = Color3.fromRGB(23, 23, 32)
local PURPLE = Color3.fromRGB(155, 90, 255)
local TEXT = Color3.fromRGB(235, 235, 245)
local MUTED = Color3.fromRGB(135, 135, 155)
local OFF = Color3.fromRGB(48, 48, 62)

-- guisante
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "LereikHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = playerGui

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0, 290, 0, 390)
Main.Position = UDim2.new(0.5, -145, 0.5, -195)
Main.BackgroundColor3 = BG
Main.BorderSizePixel = 0
Main.Parent = ScreenGui

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = PURPLE
MainStroke.Thickness = 1
MainStroke.Parent = Main

-- BARRA SUPERIOR
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 49)
Header.BackgroundColor3 = PANEL
Header.BorderSizePixel = 0
Header.Parent = Main

local Accent = Instance.new("Frame")
Accent.Size = UDim2.new(1, 0, 0, 3)
Accent.BackgroundColor3 = PURPLE
Accent.BorderSizePixel = 0
Accent.Parent = Header

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -95, 0, 28)
Title.Position = UDim2.new(0, 13, 0, 11)
Title.BackgroundTransparency = 1
Title.Text = "LereiK HUB"
Title.TextColor3 = TEXT
Title.Font = Enum.Font.GothamBold
Title.TextSize = 19
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local Version = Instance.new("TextLabel")
Version.Size = UDim2.new(0, 40, 0, 15)
Version.Position = UDim2.new(0, 150, 0, 19)
Version.BackgroundTransparency = 1
Version.Text = "v2.0"
Version.TextColor3 = PURPLE
Version.Font = Enum.Font.GothamBold
Version.TextSize = 10
Version.Parent = Header

local function createHeaderButton(text, x, color)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 30, 0, 29)
    b.Position = UDim2.new(1, x, 0, 11)
    b.BackgroundColor3 = color
    b.BorderSizePixel = 0
    b.Text = text
    b.TextColor3 = TEXT
    b.Font = Enum.Font.GothamBold
    b.TextSize = 15
    b.Parent = Header
    return b
end

local Hide = createHeaderButton("-", -72, OFF)
local Close = createHeaderButton("X", -37, Color3.fromRGB(145, 42, 65))


local running = true
local controllers = {}

-- opciones ekisde
local function createOption(name, note, y, remoteEvents, interval, saveKey)
    interval = interval or INTERVAL

    local Option = Instance.new("Frame")
    Option.Name = name
    Option.Size = UDim2.new(1, -26, 0, 62)
    Option.Position = UDim2.new(0, 13, 0, y)
    Option.BackgroundColor3 = PANEL
    Option.BorderSizePixel = 0
    Option.Parent = Main

    local Indicator = Instance.new("Frame")
    Indicator.Size = UDim2.new(0, 3, 1, 0)
    Indicator.BackgroundColor3 = OFF
    Indicator.BorderSizePixel = 0
    Indicator.Parent = Option

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0, 170, 0, 24)
    Label.Position = UDim2.new(0, 12, 0, 9)
    Label.BackgroundTransparency = 1
    Label.Text = name
    Label.TextColor3 = TEXT
    Label.Font = Enum.Font.GothamBold
    Label.TextSize = 13
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Option

    local Note = Instance.new("TextLabel")
    Note.Size = UDim2.new(0, 175, 0, 18)
    Note.Position = UDim2.new(0, 12, 0, 32)
    Note.BackgroundTransparency = 1
    Note.Text = note
    Note.TextColor3 = MUTED
    Note.Font = Enum.Font.Code
    Note.TextSize = 11
    Note.TextXAlignment = Enum.TextXAlignment.Left
    Note.Parent = Option

    local Toggle = Instance.new("TextButton")
    Toggle.Size = UDim2.new(0, 56, 0, 29)
    Toggle.Position = UDim2.new(1, -68, 0, 16)
    Toggle.BackgroundColor3 = OFF
    Toggle.BorderSizePixel = 0
    Toggle.Text = "OFF"
    Toggle.TextColor3 = TEXT
    Toggle.Font = Enum.Font.GothamBold
    Toggle.TextSize = 12
    Toggle.Parent = Option

    local Active = false
    local generation = 0

    local function updateVisual()
        Toggle.Text = Active and "ON" or "OFF"
        Toggle.BackgroundColor3 = Active and PURPLE or OFF
        Indicator.BackgroundColor3 = Active and PURPLE or OFF
    end

    local function stop()
        Active = false
        generation += 1

        if Toggle.Parent then
            updateVisual()
        end
    end

    local function start()
        if Active or not running then
            return
        end

        Active = true
        generation += 1

        local currentGeneration = generation
        updateVisual()

        task.spawn(function()
            while running
                and Active
                and generation == currentGeneration
                and ScreenGui.Parent do

                for _, action in ipairs(remoteEvents) do
                    if saveKey == "Farming_KillAura" then
                        -- Farming solo apunta a la pieza "Bag" dentro de cada PunchingBag.
                        -- No envia JumpKick sin objetivo ni selecciona personajes.
                        local bagParts = {}
                        for _, object in ipairs(workspace:GetDescendants()) do
                            if object.Name == "PunchingBag" and object:IsA("Model") then
                                local targetPart = object:FindFirstChild("Bag", true)
                                if targetPart and targetPart:IsA("BasePart") then
                                    table.insert(bagParts, targetPart)
                                end
                            end
                        end

                        for _, bagPart in ipairs(bagParts) do
                            if not running
                                or not Active
                                or generation ~= currentGeneration then
                                break
                            end

                            local repeats = action.repetitions or 2
                            for i = 1, repeats do
                                if not running
                                    or not Active
                                    or generation ~= currentGeneration
                                    or not bagPart.Parent then
                                    break
                                end

                                action.remote:FireServer(bagPart)
                            end
                        end
                    else
                        -- PVP conserva el mismo ciclo de ataque que tenía Farming.
                        local repeats = action.repetitions or 2
                        for i = 1, repeats do
                            if not running
                                or not Active
                                or generation ~= currentGeneration then
                                break
                            end

                            action.remote:FireServer(
                                table.unpack(action.args or {})
                            )
                        end
                    end

                    if not running or not Active then
                        break
                    end
                end

                task.wait(interval)
            end
        end)
    end

    Toggle.MouseButton1Click:Connect(function()
        if Active then stop() else start() end
        if saveKey then saveToggle(saveKey, Active) end
    end)
    if saveKey and saved.toggles[saveKey] == true then
        task.defer(start)
    end

    table.insert(controllers, stop)

    return function()
        return Active
    end
end

-- PESTAÑAS
local sections = { Farming = {}, PVP = {}, Utilities = {} }
local tabs = {}
local currentSection = "Farming"
local UtilitiesScroll

local function addToSection(section, name, identifier)
    local item = Main:FindFirstChild(name)
    if item then
        item.Name = identifier
        item.Visible = (section == currentSection)
        table.insert(sections[section], item)
    end
end

local function createTab(name, index)
    local tab = Instance.new("TextButton")
    tab.Name = "Tab_" .. name
    tab.Size = UDim2.new(0, 83, 0, 29)
    tab.Position = UDim2.new(0, 13 + (index - 1) * 91, 0, 58)
    tab.BackgroundColor3 = PANEL
    tab.BorderSizePixel = 0
    tab.Text = name
    tab.TextColor3 = MUTED
    tab.Font = Enum.Font.GothamMedium
    tab.TextSize = 12
    tab.Parent = Main
    tabs[name] = tab
    return tab
end

createTab("Farming", 1)
createTab("PVP", 2)
createTab("Utilities", 3)

-- Area desplazable exclusiva de PVP (sin aumentar el tamano del HUB)
local PVPScroll = Instance.new("ScrollingFrame")
PVPScroll.Name = "PVPScroll"
PVPScroll.Size = UDim2.new(1, 0, 0, 285)
PVPScroll.Position = UDim2.new(0, 0, 0, 94)
PVPScroll.BackgroundTransparency = 1
PVPScroll.BorderSizePixel = 0
PVPScroll.ScrollBarThickness = 3
PVPScroll.ScrollBarImageColor3 = PURPLE
PVPScroll.ScrollingDirection = Enum.ScrollingDirection.Y
PVPScroll.CanvasSize = UDim2.new(0, 0, 0, 470)
PVPScroll.Visible = false
PVPScroll.Parent = Main

local function showSection(section)
    currentSection = section
    saved.lastTab = section
    saveSettings()
    PVPScroll.Visible = (section == "PVP")
    UtilitiesScroll.Visible = (section == "Utilities")
    for name, items in pairs(sections) do
        for _, option in ipairs(items) do
            option.Visible = (name == section)
        end
    end
    for name, tab in pairs(tabs) do
        local selected = (name == section)
        tab.BackgroundColor3 = selected and PURPLE or PANEL
        tab.TextColor3 = selected and TEXT or MUTED
    end
end

for name, tab in pairs(tabs) do
    tab.MouseButton1Click:Connect(function()
        showSection(name)
    end)
end

-- FARMING: AUTO DUMBELL
local AutoDumbellEnabled = createOption(
    "AUTO DUMBELL", "farm strength", 101,
    {{remote = Dumbell, args = {"Rep", 1}}}, 0, "Farming_AutoDumbell"
)
addToSection("Farming", "AUTO DUMBELL", "Farming_AutoDumbell")

-- FARMING: AUTO BENCH (se mantiene el orden de eventos original)
local AutoBenchEnabled = createOption(
    "AUTO BENCH", "Health farm", 173,
    {
        {remote = PushUp},
        {remote = Bench},
        {remote = Bench},
        {remote = Bench},
        {remote = Bench},
        {remote = PushUp},
        {remote = Bench},
        {remote = Bench},
        {remote = Bench},
        {remote = PushUp},
        {remote = Bench},
        {remote = Bench},
        {remote = Bench},
        {remote = PushUp},
        {remote = Bench},
        {remote = Bench},
        {remote = Bench},
        {remote = Bench}
    }, nil, "Farming_AutoBench"
)
addToSection("Farming", "AUTO BENCH", "Farming_AutoBench")

-- FARMING: KILL AURA (solo objetos PunchingBag)
local KillAuraEnabled = createOption(
    "KILL AURA", "PunchingBag only", 245,
    {{remote = JumpKick, repetitions = 11}},
    0, "Farming_KillAura"
)
addToSection("Farming", "KILL AURA", "Farming_KillAura")

-- PVP: KILL AURA (mismo ciclo de ataque que el Farming original)
local PvpKillAuraEnabled = createOption(
    "KILL AURA", "attack players", 101,
    {{remote = JumpKick, repetitions = 11}},
    0, "PVP_KillAura"
)
addToSection("PVP", "KILL AURA", "PVP_KillAura")

-- PVP: SPAM SWEEP
local SpamSweepEnabled = createOption(
    "SPAM SWEEP", "Hurts", 173,
    {{remote = Stun, repetitions = 1}},
    0.5, "PVP_SpamSweep"
)
addToSection("PVP", "SPAM SWEEP", "PVP_SpamSweep")

-- PVP: ANTI FLING
-- Proteccion actualizada, colisiones desactivadas y limites nuevos.
local RunService = game:GetService("RunService")
local MAX_SPEED = 140
local MAX_SPIN = 70
local SafePos
local Targets = {}

local FlingOption = Instance.new("Frame")
FlingOption.Name = "PVP_AntiFling"
FlingOption.Size = UDim2.new(1, -26, 0, 62)
FlingOption.Position = UDim2.new(0, 13, 0, 245)
FlingOption.BackgroundColor3 = PANEL
FlingOption.BorderSizePixel = 0
FlingOption.Parent = Main
table.insert(sections.PVP, FlingOption)

local FlingIndicator = Instance.new("Frame")
FlingIndicator.Size = UDim2.new(0, 3, 1, 0)
FlingIndicator.BackgroundColor3 = OFF
FlingIndicator.BorderSizePixel = 0
FlingIndicator.Parent = FlingOption

local FlingLabel = Instance.new("TextLabel")
FlingLabel.Size = UDim2.new(0, 170, 0, 24)
FlingLabel.Position = UDim2.new(0, 12, 0, 9)
FlingLabel.BackgroundTransparency = 1
FlingLabel.Text = "ANTI FLING"
FlingLabel.TextColor3 = TEXT
FlingLabel.Font = Enum.Font.GothamBold
FlingLabel.TextSize = 13
FlingLabel.TextXAlignment = Enum.TextXAlignment.Left
FlingLabel.Parent = FlingOption

local FlingNote = Instance.new("TextLabel")
FlingNote.Size = UDim2.new(0, 175, 0, 18)
FlingNote.Position = UDim2.new(0, 12, 0, 32)
FlingNote.BackgroundTransparency = 1
FlingNote.Text = "Fling protection"
FlingNote.TextColor3 = MUTED
FlingNote.Font = Enum.Font.Code
FlingNote.TextSize = 11
FlingNote.TextXAlignment = Enum.TextXAlignment.Left
FlingNote.Parent = FlingOption

local FlingToggle = Instance.new("TextButton")
FlingToggle.Size = UDim2.new(0, 56, 0, 29)
FlingToggle.Position = UDim2.new(1, -68, 0, 16)
FlingToggle.BackgroundColor3 = OFF
FlingToggle.BorderSizePixel = 0
FlingToggle.Text = "OFF"
FlingToggle.TextColor3 = TEXT
FlingToggle.Font = Enum.Font.GothamBold
FlingToggle.TextSize = 12
FlingToggle.Parent = FlingOption

local flingActive = false
local flingHeartbeatConnection
local flingSimulationConnection
local flingCharacterConnection
local flingPlayerAddedConnection
local flingPlayerRemovingConnection
local flingPlayerConnections = {}
local flingDescendantConnections = {}

local function disconnectTarget(playerToClear)
    local connections = flingPlayerConnections[playerToClear]
    if connections then
        for _, connection in ipairs(connections) do
            connection:Disconnect()
        end
        flingPlayerConnections[playerToClear] = nil
    end
    if flingDescendantConnections[playerToClear] then
        flingDescendantConnections[playerToClear]:Disconnect()
        flingDescendantConnections[playerToClear] = nil
    end
    local parts = Targets[playerToClear]
    if parts then
        for part, originalCanCollide in pairs(parts) do
            if part.Parent then
                part.CanCollide = originalCanCollide
            end
        end
        Targets[playerToClear] = nil
    end
end

local function protectPlayer(otherPlayer)
    if otherPlayer == player or flingPlayerConnections[otherPlayer] then return end

    local connections = {}
    flingPlayerConnections[otherPlayer] = connections

    local function onCharacter(char)
        if flingDescendantConnections[otherPlayer] then
            flingDescendantConnections[otherPlayer]:Disconnect()
            flingDescendantConnections[otherPlayer] = nil
        end
        local oldParts = Targets[otherPlayer]
        if oldParts then
            for part, original in pairs(oldParts) do
                if part.Parent then part.CanCollide = original end
            end
        end
        local parts = {}
        Targets[otherPlayer] = parts

        local function addPart(obj)
            if not flingActive then return end
            if obj:IsA("BasePart") then
                if parts[obj] == nil then
                    parts[obj] = obj.CanCollide
                end
                obj.CanCollide = false
            end
        end

        for _, obj in ipairs(char:GetDescendants()) do
            addPart(obj)
        end
        flingDescendantConnections[otherPlayer] = char.DescendantAdded:Connect(addPart)
    end

    table.insert(connections, otherPlayer.CharacterAdded:Connect(onCharacter))
    if otherPlayer.Character then
        onCharacter(otherPlayer.Character)
    end
end

local function stopAntiFling()
    flingActive = false
    if flingHeartbeatConnection then
        flingHeartbeatConnection:Disconnect()
        flingHeartbeatConnection = nil
    end
    if flingSimulationConnection then
        flingSimulationConnection:Disconnect()
        flingSimulationConnection = nil
    end
    if flingCharacterConnection then
        flingCharacterConnection:Disconnect()
        flingCharacterConnection = nil
    end
    if flingPlayerAddedConnection then
        flingPlayerAddedConnection:Disconnect()
        flingPlayerAddedConnection = nil
    end
    if flingPlayerRemovingConnection then
        flingPlayerRemovingConnection:Disconnect()
        flingPlayerRemovingConnection = nil
    end
    for otherPlayer in pairs(flingPlayerConnections) do
        disconnectTarget(otherPlayer)
    end
    SafePos = nil
    if FlingToggle.Parent then
        FlingToggle.Text = "OFF"
        FlingToggle.BackgroundColor3 = OFF
        FlingIndicator.BackgroundColor3 = OFF
    end
end

local function toggleAntiFling()
    if not running then return end
    if flingActive then
        stopAntiFling()
        saveToggle("PVP_AntiFling", false)
        return
    end

    flingActive = true
    SafePos = nil

    for _, otherPlayer in ipairs(Players:GetPlayers()) do
        protectPlayer(otherPlayer)
    end
    flingPlayerAddedConnection = Players.PlayerAdded:Connect(protectPlayer)
    flingPlayerRemovingConnection = Players.PlayerRemoving:Connect(disconnectTarget)

    flingSimulationConnection = RunService.PreSimulation:Connect(function()
        for _, parts in pairs(Targets) do
            for part in pairs(parts) do
                if part.Parent then
                    part.CanCollide = false
                else
                    parts[part] = nil
                end
            end
        end
    end)

    flingCharacterConnection = player.CharacterAdded:Connect(function()
        SafePos = nil
    end)

    flingHeartbeatConnection = RunService.Heartbeat:Connect(function()
        local char = player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not root or not hum or hum.Health <= 0 then return end

        local speed = root.AssemblyLinearVelocity.Magnitude
        local spin = root.AssemblyAngularVelocity.Magnitude

        if speed > MAX_SPEED or spin > MAX_SPIN then
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            if SafePos then
                char:PivotTo(SafePos)
            end
        elseif speed < 45 and spin < 25
            and hum.FloorMaterial ~= Enum.Material.Air then
            SafePos = root.CFrame
        end
    end)

    FlingToggle.Text = "ON"
    FlingToggle.BackgroundColor3 = PURPLE
    FlingIndicator.BackgroundColor3 = PURPLE
    saveToggle("PVP_AntiFling", true)
end
FlingToggle.MouseButton1Click:Connect(toggleAntiFling)
if saved.toggles.PVP_AntiFling == true then task.defer(toggleAntiFling) end

table.insert(controllers, stopAntiFling)

-- PVP: BLOCK (cada 0.5 segundos mientras este activado)
local BlockEvent = Remotes:WaitForChild("Block")

local BlockOption = Instance.new("Frame")
BlockOption.Name = "PVP_Block"
BlockOption.Size = UDim2.new(1, -26, 0, 62)
BlockOption.Position = UDim2.new(0, 13, 0, 317)
BlockOption.BackgroundColor3 = PANEL
BlockOption.BorderSizePixel = 0
BlockOption.Parent = Main
table.insert(sections.PVP, BlockOption)

local BlockIndicator = Instance.new("Frame")
BlockIndicator.Size = UDim2.new(0, 3, 1, 0)
BlockIndicator.BackgroundColor3 = OFF
BlockIndicator.BorderSizePixel = 0
BlockIndicator.Parent = BlockOption

local BlockLabel = Instance.new("TextLabel")
BlockLabel.Size = UDim2.new(0, 170, 0, 24)
BlockLabel.Position = UDim2.new(0, 12, 0, 9)
BlockLabel.BackgroundTransparency = 1
BlockLabel.Text = "BLOCK"
BlockLabel.TextColor3 = TEXT
BlockLabel.Font = Enum.Font.GothamBold
BlockLabel.TextSize = 13
BlockLabel.TextXAlignment = Enum.TextXAlignment.Left
BlockLabel.Parent = BlockOption

local BlockNote = Instance.new("TextLabel")
BlockNote.Size = UDim2.new(0, 175, 0, 18)
BlockNote.Position = UDim2.new(0, 12, 0, 32)
BlockNote.BackgroundTransparency = 1
BlockNote.Text = "always block on"
BlockNote.TextColor3 = MUTED
BlockNote.Font = Enum.Font.Code
BlockNote.TextSize = 11
BlockNote.TextXAlignment = Enum.TextXAlignment.Left
BlockNote.Parent = BlockOption

local BlockToggle = Instance.new("TextButton")
BlockToggle.Size = UDim2.new(0, 56, 0, 29)
BlockToggle.Position = UDim2.new(1, -68, 0, 16)
BlockToggle.BackgroundColor3 = OFF
BlockToggle.BorderSizePixel = 0
BlockToggle.Text = "OFF"
BlockToggle.TextColor3 = TEXT
BlockToggle.Font = Enum.Font.GothamBold
BlockToggle.TextSize = 12
BlockToggle.Parent = BlockOption

local blockActive = false
local blockGeneration = 0

local function stopBlock()
    blockActive = false
    blockGeneration += 1
    if BlockToggle.Parent then
        BlockToggle.Text = "OFF"
        BlockToggle.BackgroundColor3 = OFF
        BlockIndicator.BackgroundColor3 = OFF
    end
end

local function toggleBlock()
    if not running then return end
    if blockActive then
        stopBlock()
        saveToggle("PVP_Block", false)
        return
    end

    blockActive = true
    blockGeneration += 1
    local thisGeneration = blockGeneration
    BlockToggle.Text = "ON"
    BlockToggle.BackgroundColor3 = PURPLE
    BlockIndicator.BackgroundColor3 = PURPLE
    saveToggle("PVP_Block", true)

    task.spawn(function()
        while running and blockActive and blockGeneration == thisGeneration and ScreenGui.Parent do
            task.wait(1.6)
            if not running or not blockActive or blockGeneration ~= thisGeneration or not ScreenGui.Parent then
                break
            end
            BlockEvent:FireServer("Begin")
        end
    end)
end
BlockToggle.MouseButton1Click:Connect(toggleBlock)
if saved.toggles.PVP_Block == true then task.defer(toggleBlock) end

table.insert(controllers, stopBlock)

-- PVP: HITBOX EXPANDER MULTIJUGADOR
-- Cada objetivo tiene su propio tamaño, interruptor y seguimiento del respawn.
local HitboxOption = Instance.new("Frame")
HitboxOption.Name = "PVP_HitboxExpander"
HitboxOption.Size = UDim2.new(1, -26, 0, 170)
HitboxOption.Position = UDim2.new(0, 13, 0, 389)
HitboxOption.BackgroundColor3 = PANEL
HitboxOption.BorderSizePixel = 0
HitboxOption.Parent = Main
table.insert(sections.PVP, HitboxOption)

local HitboxIndicator = Instance.new("Frame")
HitboxIndicator.Size = UDim2.new(0, 3, 1, 0)
HitboxIndicator.BackgroundColor3 = PURPLE
HitboxIndicator.BorderSizePixel = 0
HitboxIndicator.Parent = HitboxOption

local HitboxLabel = Instance.new("TextLabel")
HitboxLabel.Size = UDim2.new(1, -24, 0, 24)
HitboxLabel.Position = UDim2.new(0, 12, 0, 7)
HitboxLabel.BackgroundTransparency = 1
HitboxLabel.Text = "HITBOX EXPANDER"
HitboxLabel.TextColor3 = TEXT
HitboxLabel.Font = Enum.Font.GothamBold
HitboxLabel.TextSize = 13
HitboxLabel.TextXAlignment = Enum.TextXAlignment.Left
HitboxLabel.Parent = HitboxOption

local function makeHitboxField(parent, text, size, position, initial)
    local field = Instance.new("TextBox")
    field.Size = size
    field.Position = position
    field.BackgroundColor3 = BG
    field.BorderSizePixel = 0
    field.PlaceholderText = text
    field.PlaceholderColor3 = MUTED
    field.Text = initial or ""
    field.TextColor3 = TEXT
    field.Font = Enum.Font.GothamMedium
    field.TextSize = 12
    field.TextXAlignment = Enum.TextXAlignment.Left
    field.ClearTextOnFocus = false
    field.Parent = parent
    local padding = Instance.new("UIPadding")
    padding.PaddingLeft = UDim.new(0, 7)
    padding.PaddingRight = UDim.new(0, 7)
    padding.Parent = field
    return field
end

local HitboxName = makeHitboxField(
    HitboxOption, "Nombre del jugador",
    UDim2.new(1, -24, 0, 30), UDim2.new(0, 12, 0, 37), ""
)
local HitboxSize = makeHitboxField(
    HitboxOption, "Tamano (2 - 35)",
    UDim2.new(0, 148, 0, 30), UDim2.new(0, 12, 0, 74), "10"
)

local AddHitbox = Instance.new("TextButton")
AddHitbox.Size = UDim2.new(0, 92, 0, 30)
AddHitbox.Position = UDim2.new(1, -104, 0, 74)
AddHitbox.BackgroundColor3 = PURPLE
AddHitbox.BorderSizePixel = 0
AddHitbox.Text = "+ ANADIR"
AddHitbox.TextColor3 = TEXT
AddHitbox.Font = Enum.Font.GothamBold
AddHitbox.TextSize = 11
AddHitbox.Parent = HitboxOption

local HitboxStatus = Instance.new("TextLabel")
HitboxStatus.Size = UDim2.new(1, -24, 0, 18)
HitboxStatus.Position = UDim2.new(0, 12, 0, 110)
HitboxStatus.BackgroundTransparency = 1
HitboxStatus.Text = "Agrega jugadores con control individual"
HitboxStatus.TextColor3 = MUTED
HitboxStatus.Font = Enum.Font.Code
HitboxStatus.TextSize = 10
HitboxStatus.TextXAlignment = Enum.TextXAlignment.Left
HitboxStatus.Parent = HitboxOption

local hitboxEntries = {}
local hitboxOrder = {}
local HITBOX_ROW_HEIGHT = 52
HitboxSize.Text = saved.hitboxDefaultSize

local function persistHitboxes()
    saved.hitboxes = {}
    for _, entry in ipairs(hitboxOrder) do
        table.insert(saved.hitboxes, {
            userId = entry.userId,
            username = entry.username,
            size = entry.size,
            active = entry.active,
        })
    end
    saved.hitboxDefaultSize = HitboxSize.Text
    saveSettings()
end

local function findHitboxPlayer(query)
    query = query:lower():gsub("^%s+", ""):gsub("%s+$", "")
    if query == "" then return nil end
    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= player and other.Name:lower() == query then return other end
    end
    local match
    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= player and (other.Name:lower():sub(1, #query) == query
                or other.DisplayName:lower():sub(1, #query) == query) then
            if match then return nil end
            match = other
        end
    end
    return match
end

local function updateHitboxLayout()
    for i, entry in ipairs(hitboxOrder) do
        entry.frame.Position = UDim2.new(0, 12, 0, 133 + (i - 1) * HITBOX_ROW_HEIGHT)
    end
    local h = 141 + #hitboxOrder * HITBOX_ROW_HEIGHT
    HitboxOption.Size = UDim2.new(1, -26, 0, h)
    PVPScroll.CanvasSize = UDim2.new(0, 0, 0, 295 + h + 18)
end

local function restoreEntry(entry)
    if entry.root and entry.root.Parent then
        pcall(function()
            entry.root.Size = entry.originalSize
            entry.root.Transparency = entry.originalTransparency
            entry.root.CanCollide = entry.originalCanCollide
        end)
    end
    entry.root = nil
    entry.originalSize = nil
    entry.originalTransparency = nil
    entry.originalCanCollide = nil
end

local function renderEntry(entry)
    if not entry.toggle.Parent then return end
    entry.toggle.Text = entry.active and "ON" or "OFF"
    entry.toggle.BackgroundColor3 = entry.active and PURPLE or OFF
    entry.indicator.BackgroundColor3 = entry.active and PURPLE or OFF
    entry.nameLabel.Text = entry.username .. (entry.target and "" or " [fuera]")
end

local function detachEntry(entry)
    entry.generation += 1
    if entry.respawnConnection then
        entry.respawnConnection:Disconnect()
        entry.respawnConnection = nil
    end
    restoreEntry(entry)
    entry.target = nil
    renderEntry(entry)
end

local function applyEntry(entry, character, generation)
    local root = character:WaitForChild("HumanoidRootPart", 8)
    if not root or not running or not entry.active or entry.generation ~= generation
        or not entry.target or entry.target.Character ~= character then return end
    restoreEntry(entry)
    entry.root = root
    entry.originalSize = root.Size
    entry.originalTransparency = root.Transparency
    entry.originalCanCollide = root.CanCollide
    root.Size = Vector3.new(entry.size, entry.size, entry.size)
    root.Transparency = 0.65
    root.CanCollide = false
end

local function bindEntry(entry, target)
    detachEntry(entry)
    entry.target = target
    entry.username = target.Name
    if entry.active then
        local generation = entry.generation
        entry.respawnConnection = target.CharacterAdded:Connect(function(character)
            task.spawn(applyEntry, entry, character, generation)
        end)
        if target.Character then
            task.spawn(applyEntry, entry, target.Character, generation)
        end
    end
    renderEntry(entry)
end

local function stopEntry(entry)
    entry.active = false
    detachEntry(entry)
    local current = Players:GetPlayerByUserId(entry.userId)
    if current then entry.target = current end
    renderEntry(entry)
end

local function startEntry(entry)
    if not running or entry.active then return end
    entry.active = true
    local target = Players:GetPlayerByUserId(entry.userId)
    if target and target ~= player then
        bindEntry(entry, target)
    else
        renderEntry(entry)
        HitboxStatus.Text = entry.username .. " guardado; se activara al entrar"
    end
end

local function removeEntry(entry)
    stopEntry(entry)
    hitboxEntries[entry.userId] = nil
    for i, item in ipairs(hitboxOrder) do
        if item == entry then table.remove(hitboxOrder, i) break end
    end
    entry.frame:Destroy()
    updateHitboxLayout()
    persistHitboxes()
end

local function createHitboxEntry(userId, username, size, enabled)
    userId = tonumber(userId)
    size = tonumber(size)
    if not userId or userId == player.UserId or not size or size < 2 or size > 999
        or hitboxEntries[userId] then return end

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -24, 0, 45)
    frame.BackgroundColor3 = BG
    frame.BorderSizePixel = 0
    frame.Parent = HitboxOption

    local indicator = Instance.new("Frame")
    indicator.Size = UDim2.new(0, 3, 1, 0)
    indicator.BackgroundColor3 = OFF
    indicator.BorderSizePixel = 0
    indicator.Parent = frame

    local name = Instance.new("TextLabel")
    name.Size = UDim2.new(0, 104, 0, 18)
    name.Position = UDim2.new(0, 9, 0, 4)
    name.BackgroundTransparency = 1
    name.Text = username
    name.TextTruncate = Enum.TextTruncate.AtEnd
    name.TextColor3 = TEXT
    name.Font = Enum.Font.GothamMedium
    name.TextSize = 11
    name.TextXAlignment = Enum.TextXAlignment.Left
    name.Parent = frame

    local sizeField = makeHitboxField(frame, "Tamano", UDim2.new(0, 67, 0, 21),
        UDim2.new(0, 9, 0, 22), tostring(size))
    sizeField.TextSize = 11

    local toggle = Instance.new("TextButton")
    toggle.Size = UDim2.new(0, 48, 0, 27)
    toggle.Position = UDim2.new(1, -87, 0, 9)
    toggle.BackgroundColor3 = OFF
    toggle.BorderSizePixel = 0
    toggle.Text = "OFF"
    toggle.TextColor3 = TEXT
    toggle.Font = Enum.Font.GothamBold
    toggle.TextSize = 11
    toggle.Parent = frame

    local remove = Instance.new("TextButton")
    remove.Size = UDim2.new(0, 28, 0, 27)
    remove.Position = UDim2.new(1, -33, 0, 9)
    remove.BackgroundColor3 = Color3.fromRGB(145, 42, 65)
    remove.BorderSizePixel = 0
    remove.Text = "X"
    remove.TextColor3 = TEXT
    remove.Font = Enum.Font.GothamBold
    remove.TextSize = 11
    remove.Parent = frame

    local entry = { userId = userId, username = tostring(username), size = size,
        frame = frame, indicator = indicator, toggle = toggle, nameLabel = name,
        active = false, generation = 0 }
    hitboxEntries[userId] = entry
    table.insert(hitboxOrder, entry)

    toggle.MouseButton1Click:Connect(function()
        if entry.active then stopEntry(entry) else startEntry(entry) end
        persistHitboxes()
    end)
    remove.MouseButton1Click:Connect(function() removeEntry(entry) end)
    sizeField.FocusLost:Connect(function()
        local nextSize = tonumber(sizeField.Text)
        if not nextSize or nextSize < 2 or nextSize > 999 then
            sizeField.Text = tostring(entry.size)
            HitboxStatus.Text = "Tamano invalido: usa 2 a 999"
            return
        end
        if nextSize ~= entry.size then
            local wasActive = entry.active
            stopEntry(entry)
            entry.size = nextSize
            if wasActive then startEntry(entry) end
            persistHitboxes()
        end
    end)
    updateHitboxLayout()
    if enabled then startEntry(entry) else
        local target = Players:GetPlayerByUserId(userId)
        if target then entry.target = target end
        renderEntry(entry)
    end
    return entry
end

local function addHitboxPlayer()
    local target = findHitboxPlayer(HitboxName.Text)
    local size = tonumber(HitboxSize.Text)
    if not target then
        HitboxStatus.Text = "Jugador no encontrado o ambiguo"
        return
    end
    if not size or size < 2 or size > 999 then
        HitboxStatus.Text = "Tamano invalido: usa 2 a 999"
        return
    end
    if hitboxEntries[target.UserId] then
        HitboxStatus.Text = "Ya agregado: " .. target.Name
        return
    end
    createHitboxEntry(target.UserId, target.Name, size, true)
    HitboxName.Text = ""
    HitboxStatus.Text = "Agregado: " .. target.Name .. " | " .. tostring(size)
    persistHitboxes()
end

AddHitbox.MouseButton1Click:Connect(addHitboxPlayer)
HitboxSize.FocusLost:Connect(function() persistHitboxes() end)

-- Cargar todos los usuarios guardados, aunque no esten conectados.
for _, data in ipairs(saved.hitboxes) do
    if type(data) == "table" then
        createHitboxEntry(data.userId, data.username or ("User " .. tostring(data.userId)),
            data.size, data.active == true)
    end
end
if #hitboxOrder > 0 then
    HitboxStatus.Text = tostring(#hitboxOrder) .. " jugadores recuperados"
elseif not persistenceAvailable then
    HitboxStatus.Text = "Sin readfile/writefile: no se guardara al salir"
end

local playerAddedHitboxConnection = Players.PlayerAdded:Connect(function(joined)
    local entry = hitboxEntries[joined.UserId]
    if entry then bindEntry(entry, joined) end
end)
local playerRemovingConnection = Players.PlayerRemoving:Connect(function(leaving)
    local entry = hitboxEntries[leaving.UserId]
    if entry then detachEntry(entry) end
end)

local function stopAllHitboxes()
    playerAddedHitboxConnection:Disconnect()
    playerRemovingConnection:Disconnect()
    for _, entry in ipairs(hitboxOrder) do stopEntry(entry) end
end

table.insert(controllers, stopAllHitboxes)
updateHitboxLayout()

-- Colocar las cuatro opciones originales y la nueva dentro del scroll PVP.
-- Se conservan sus coordenadas relativas, apariencia y funciones.
for _, option in ipairs(sections.PVP) do
    option.Position = UDim2.new(0, 13, 0, option.Position.Y.Offset - 94)
    option.Parent = PVPScroll
end

-- UTILITIES: ANTI AFK (nuevo; no modifica createOption)
local AFKOption = Instance.new("Frame")
AFKOption.Name = "Utilities_AntiAFK"
AFKOption.Size = UDim2.new(1, -26, 0, 62)
AFKOption.Position = UDim2.new(0, 13, 0, 101)
AFKOption.BackgroundColor3 = PANEL
AFKOption.BorderSizePixel = 0
AFKOption.Parent = Main

table.insert(sections.Utilities, AFKOption)

local AFKIndicator = Instance.new("Frame")
AFKIndicator.Size = UDim2.new(0, 3, 1, 0)
AFKIndicator.BackgroundColor3 = OFF
AFKIndicator.BorderSizePixel = 0
AFKIndicator.Parent = AFKOption

local AFKLabel = Instance.new("TextLabel")
AFKLabel.Size = UDim2.new(0, 170, 0, 24)
AFKLabel.Position = UDim2.new(0, 12, 0, 9)
AFKLabel.BackgroundTransparency = 1
AFKLabel.Text = "ANTI AFK"
AFKLabel.TextColor3 = TEXT
AFKLabel.Font = Enum.Font.GothamBold
AFKLabel.TextSize = 13
AFKLabel.TextXAlignment = Enum.TextXAlignment.Left
AFKLabel.Parent = AFKOption

local AFKNote = Instance.new("TextLabel")
AFKNote.Size = UDim2.new(0, 175, 0, 18)
AFKNote.Position = UDim2.new(0, 12, 0, 32)
AFKNote.BackgroundTransparency = 1
AFKNote.Text = "Idle protection"
AFKNote.TextColor3 = MUTED
AFKNote.Font = Enum.Font.Code
AFKNote.TextSize = 11
AFKNote.TextXAlignment = Enum.TextXAlignment.Left
AFKNote.Parent = AFKOption

local AFKToggle = Instance.new("TextButton")
AFKToggle.Size = UDim2.new(0, 56, 0, 29)
AFKToggle.Position = UDim2.new(1, -68, 0, 16)
AFKToggle.BackgroundColor3 = OFF
AFKToggle.BorderSizePixel = 0
AFKToggle.Text = "OFF"
AFKToggle.TextColor3 = TEXT
AFKToggle.Font = Enum.Font.GothamBold
AFKToggle.TextSize = 12
AFKToggle.Parent = AFKOption

local afkActive = false
local afkConnection = nil

local function stopAntiAFK()
    afkActive = false
    if afkConnection then
        afkConnection:Disconnect()
        afkConnection = nil
    end
    if AFKToggle.Parent then
        AFKToggle.Text = "OFF"
        AFKToggle.BackgroundColor3 = OFF
        AFKIndicator.BackgroundColor3 = OFF
    end
end

local function toggleAntiAFK()
    if not running then return end
    if afkActive then
        stopAntiAFK()
        saveToggle("Utilities_AntiAFK", false)
        return
    end
    local ok, connection = pcall(function()
        local VirtualUser = game:GetService("VirtualUser")
        return Players.LocalPlayer.Idled:Connect(function()
            if not afkActive then return end
            pcall(function()
                warn("anti-afk")
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.new())
            end)
        end)
    end)
    if ok and connection then
        afkConnection = connection
        afkActive = true
        AFKToggle.Text = "ON"
        AFKToggle.BackgroundColor3 = PURPLE
        AFKIndicator.BackgroundColor3 = PURPLE
        saveToggle("Utilities_AntiAFK", true)
    else
        warn("No se pudo activar ANTI AFK")
    end
end
AFKToggle.MouseButton1Click:Connect(toggleAntiAFK)
if saved.toggles.Utilities_AntiAFK == true then task.defer(toggleAntiAFK) end

table.insert(controllers, stopAntiAFK)

-- UTILITIES: INVITE ALL DOJO (bucle continuo de invitaciones)
local InviteAllOption = Instance.new("Frame")
InviteAllOption.Name = "Utilities_InviteAllDojo"
InviteAllOption.Size = UDim2.new(1, -26, 0, 62)
InviteAllOption.Position = UDim2.new(0, 13, 0, 173)
InviteAllOption.BackgroundColor3 = PANEL
InviteAllOption.BorderSizePixel = 0
InviteAllOption.Parent = Main
table.insert(sections.Utilities, InviteAllOption)

local InviteAllIndicator = Instance.new("Frame")
InviteAllIndicator.Size = UDim2.new(0, 3, 1, 0)
InviteAllIndicator.BackgroundColor3 = OFF
InviteAllIndicator.BorderSizePixel = 0
InviteAllIndicator.Parent = InviteAllOption

local InviteAllLabel = Instance.new("TextLabel")
InviteAllLabel.Size = UDim2.new(0, 170, 0, 24)
InviteAllLabel.Position = UDim2.new(0, 12, 0, 9)
InviteAllLabel.BackgroundTransparency = 1
InviteAllLabel.Text = "INVITE ALL DOJO"
InviteAllLabel.TextColor3 = TEXT
InviteAllLabel.Font = Enum.Font.GothamBold
InviteAllLabel.TextSize = 13
InviteAllLabel.TextXAlignment = Enum.TextXAlignment.Left
InviteAllLabel.Parent = InviteAllOption

local InviteAllNote = Instance.new("TextLabel")
InviteAllNote.Size = UDim2.new(0, 175, 0, 18)
InviteAllNote.Position = UDim2.new(0, 12, 0, 32)
InviteAllNote.BackgroundTransparency = 1
InviteAllNote.Text = "invite every player"
InviteAllNote.TextColor3 = MUTED
InviteAllNote.Font = Enum.Font.Code
InviteAllNote.TextSize = 11
InviteAllNote.TextXAlignment = Enum.TextXAlignment.Left
InviteAllNote.Parent = InviteAllOption

local InviteAllButton = Instance.new("TextButton")
InviteAllButton.Size = UDim2.new(0, 72, 0, 29)
InviteAllButton.Position = UDim2.new(1, -84, 0, 16)
InviteAllButton.BackgroundColor3 = PURPLE
InviteAllButton.BorderSizePixel = 0
InviteAllButton.Text = "OFF"
InviteAllButton.BackgroundColor3 = OFF
InviteAllButton.TextColor3 = TEXT
InviteAllButton.Font = Enum.Font.GothamBold
InviteAllButton.TextSize = 11
InviteAllButton.Parent = InviteAllOption

local inviteAllActive = false

local function stopInviteAllDojo()
    inviteAllActive = false
    if InviteAllButton.Parent then
        InviteAllButton.Text = "OFF"
        InviteAllButton.BackgroundColor3 = OFF
        InviteAllIndicator.BackgroundColor3 = OFF
    end
end

local function toggleInviteAllDojo()
    if not running then return end

    if inviteAllActive then
        stopInviteAllDojo()
        return
    end

    inviteAllActive = true
    InviteAllButton.Text = "ON"
    InviteAllButton.BackgroundColor3 = PURPLE
    InviteAllIndicator.BackgroundColor3 = PURPLE

    task.spawn(function()
        while inviteAllActive and running do
            for _, targetPlayer in ipairs(Players:GetPlayers()) do
                if not inviteAllActive or not running then break end
                if targetPlayer ~= player and targetPlayer.Parent == Players then
                    pcall(function()
                        InviteRemote:FireServer(targetPlayer.Name)
                    end)
                    task.wait(0.15)
                end
            end
            -- Pausa breve antes de volver a invitar a todos.
            if inviteAllActive and running then
                task.wait(2)
            end
        end
    end)
end

InviteAllButton.MouseButton1Click:Connect(toggleInviteAllDojo)
table.insert(controllers, stopInviteAllDojo)

-- UTILITIES: BUSCAR ZIFERUS (cambia de servidor hasta encontrarlo)
local ZiferusOption = Instance.new("Frame")
ZiferusOption.Name = "Utilities_FindZiferus"
ZiferusOption.Size = UDim2.new(1, -26, 0, 82)
ZiferusOption.Position = UDim2.new(0, 13, 0, 245)
ZiferusOption.BackgroundColor3 = PANEL
ZiferusOption.BorderSizePixel = 0
ZiferusOption.Parent = Main
table.insert(sections.Utilities, ZiferusOption)

local ZiferusIndicator = Instance.new("Frame")
ZiferusIndicator.Size = UDim2.new(0, 3, 1, 0)
ZiferusIndicator.BackgroundColor3 = OFF
ZiferusIndicator.BorderSizePixel = 0
ZiferusIndicator.Parent = ZiferusOption

local ZiferusLabel = Instance.new("TextLabel")
ZiferusLabel.Size = UDim2.new(0, 170, 0, 22)
ZiferusLabel.Position = UDim2.new(0, 12, 0, 7)
ZiferusLabel.BackgroundTransparency = 1
ZiferusLabel.Text = "BUSCAR ZIFERUS"
ZiferusLabel.TextColor3 = TEXT
ZiferusLabel.Font = Enum.Font.GothamBold
ZiferusLabel.TextSize = 13
ZiferusLabel.TextXAlignment = Enum.TextXAlignment.Left
ZiferusLabel.Parent = ZiferusOption

local ZiferusNote = Instance.new("TextLabel")
ZiferusNote.Size = UDim2.new(1, -24, 0, 17)
ZiferusNote.Position = UDim2.new(0, 12, 0, 29)
ZiferusNote.BackgroundTransparency = 1
ZiferusNote.Text = "cambia de servidor hasta encontrarlo"
ZiferusNote.TextColor3 = MUTED
ZiferusNote.Font = Enum.Font.Code
ZiferusNote.TextSize = 10
ZiferusNote.TextXAlignment = Enum.TextXAlignment.Left
ZiferusNote.Parent = ZiferusOption

local ZiferusStatus = Instance.new("TextLabel")
ZiferusStatus.Size = UDim2.new(1, -24, 0, 22)
ZiferusStatus.Position = UDim2.new(0, 12, 0, 49)
ZiferusStatus.BackgroundTransparency = 1
ZiferusStatus.Text = "Búsqueda detenida"
ZiferusStatus.TextColor3 = MUTED
ZiferusStatus.Font = Enum.Font.Code
ZiferusStatus.TextSize = 9
ZiferusStatus.TextWrapped = true
ZiferusStatus.TextXAlignment = Enum.TextXAlignment.Left
ZiferusStatus.Parent = ZiferusOption

local ZiferusButton = Instance.new("TextButton")
ZiferusButton.Size = UDim2.new(0, 72, 0, 29)
ZiferusButton.Position = UDim2.new(1, -84, 0, 13)
ZiferusButton.BackgroundColor3 = OFF
ZiferusButton.BorderSizePixel = 0
ZiferusButton.Text = "OFF"
ZiferusButton.TextColor3 = TEXT
ZiferusButton.Font = Enum.Font.GothamBold
ZiferusButton.TextSize = 11
ZiferusButton.Parent = ZiferusOption

local ZIFERUS_USERNAME = "ziferus"
local ziferusSearchActive = false
local ziferusSearchBusy = false
local ziferusVisitedServers = {}
local ziferusRetryDelay = 4
local searchZiferus

local function hasZiferusInServer()
    for _, currentPlayer in ipairs(Players:GetPlayers()) do
        if string.lower(currentPlayer.Name) == ZIFERUS_USERNAME then
            return true
        end
    end
    return false
end

local function stopZiferusSearch(found)
    ziferusSearchActive = false
    ziferusSearchBusy = false
    saveToggle("Utilities_FindZiferus", false)
    if ZiferusButton.Parent then
        ZiferusButton.Text = found and "FOUND" or "OFF"
        ZiferusButton.BackgroundColor3 = found and PURPLE or OFF
        ZiferusIndicator.BackgroundColor3 = found and PURPLE or OFF
        ZiferusStatus.Text = found and "¡Ziferus encontrado en este servidor!" or "Búsqueda detenida"
    end
end

local function getZiferusRequest()
    if type(request) == "function" then return request end
    if type(http_request) == "function" then return http_request end
    if syn and type(syn.request) == "function" then return syn.request end
    return nil
end

local function retryZiferusSearch(message)
    ziferusSearchBusy = false
    if not ziferusSearchActive or not running then return end
    ZiferusStatus.Text = tostring(message) .. " Reintentando..."
    task.delay(ziferusRetryDelay, function()
        if ziferusSearchActive and running and not ziferusSearchBusy then
            searchZiferus()
        end
    end)
end

searchZiferus = function()
    if ziferusSearchBusy or not ziferusSearchActive or not running then return end
    if hasZiferusInServer() then
        stopZiferusSearch(true)
        return
    end

    local httpRequest = getZiferusRequest()
    if not httpRequest then
        retryZiferusSearch("Tu ejecutor no admite solicitudes HTTP.")
        return
    end

    ziferusSearchBusy = true
    ZiferusButton.Text = "ON"
    ZiferusButton.BackgroundColor3 = PURPLE
    ZiferusIndicator.BackgroundColor3 = PURPLE
    ZiferusStatus.Text = "Buscando a Ziferus en servidores públicos..."

    task.spawn(function()
        local teleportService = game:GetService("TeleportService")
        local placeId = game.PlaceId
        local currentJobId = game.JobId
        local candidates = {}
        local cursor = nil

        local requestOk, requestError = pcall(function()
            for page = 1, 4 do
                if not ziferusSearchActive or not running then return end
                if hasZiferusInServer() then
                    stopZiferusSearch(true)
                    return
                end

                local url = "https://games.roblox.com/v1/games/" .. tostring(placeId) .. "/servers/Public?limit=100&sortOrder=Asc"
                if cursor then
                    url = url .. "&cursor=" .. HttpService:UrlEncode(cursor)
                end

                local response = httpRequest({
                    Url = url,
                    Method = "GET",
                    Headers = { ["Accept"] = "application/json" }
                })
                local status = response and tonumber(response.StatusCode)
                if not response or not status or status < 200 or status >= 300 then
                    error("Roblox no permitió consultar la lista de servidores")
                end

                local decodedOk, data = pcall(function()
                    return HttpService:JSONDecode(response.Body)
                end)
                if not decodedOk or type(data) ~= "table" then
                    error("Roblox devolvió una respuesta inválida")
                end

                for _, server in ipairs(data.data or {}) do
                    local serverId = server.id and tostring(server.id)
                    local playing = tonumber(server.playing) or 0
                    local maxPlayers = tonumber(server.maxPlayers) or 0
                    if serverId and serverId ~= currentJobId and not ziferusVisitedServers[serverId]
                        and maxPlayers > playing then
                        table.insert(candidates, serverId)
                    end
                end

                cursor = data.nextPageCursor
                if not cursor or #candidates >= 30 then break end
            end
        end)

        if not ziferusSearchActive or not running then
            ziferusSearchBusy = false
            return
        end
        if hasZiferusInServer() then
            stopZiferusSearch(true)
            return
        end
        if not requestOk then
            retryZiferusSearch(tostring(requestError):gsub("^.-:%d+:%s*", "Error al consultar servidores:"))
            return
        end
        if #candidates == 0 then
            ziferusVisitedServers = {}
            retryZiferusSearch("No hay servidores nuevos disponibles.")
            return
        end

        local totalAttempts = math.min(5, #candidates)
        for attempt = 1, totalAttempts do
            if not ziferusSearchActive or not running then
                ziferusSearchBusy = false
                return
            end
            if hasZiferusInServer() then
                stopZiferusSearch(true)
                return
            end

            local index = math.random(1, #candidates)
            local serverId = table.remove(candidates, index)
            ziferusVisitedServers[serverId] = true
            ZiferusStatus.Text = "Cambiando de servidor " .. tostring(attempt) .. "/" .. tostring(totalAttempts) .. "..."

            local teleportOk = pcall(function()
                teleportService:TeleportToPlaceInstance(placeId, serverId, player)
            end)
            if teleportOk then
                ZiferusStatus.Text = "Conectando... buscando a Ziferus"
                task.delay(15, function()
                    if ziferusSearchActive and running and ziferusSearchBusy and game.JobId == currentJobId then
                        retryZiferusSearch("No se completó el cambio de servidor.")
                    end
                end)
                return
            end
            task.wait(0.5)
        end

        retryZiferusSearch("No se pudo entrar a los servidores encontrados.")
    end)
end

local function toggleZiferusSearch()
    if not running then return end
    if ziferusSearchActive then
        stopZiferusSearch(false)
        return
    end

    ziferusSearchActive = true
    saveToggle("Utilities_FindZiferus", true)
    ZiferusButton.Text = "ON"
    ZiferusButton.BackgroundColor3 = PURPLE
    ZiferusIndicator.BackgroundColor3 = PURPLE
    if hasZiferusInServer() then
        stopZiferusSearch(true)
    else
        ZiferusStatus.Text = "Búsqueda activada..."
        searchZiferus()
    end
end

ZiferusButton.MouseButton1Click:Connect(toggleZiferusSearch)
Players.PlayerAdded:Connect(function(joinedPlayer)
    if ziferusSearchActive and string.lower(joinedPlayer.Name) == ZIFERUS_USERNAME then
        stopZiferusSearch(true)
    end
end)

game:GetService("TeleportService").TeleportInitFailed:Connect(function(failedPlayer, teleportResult, errorMessage)
    if failedPlayer ~= player or not ziferusSearchActive or not running then return end
    retryZiferusSearch("Falló el teletransporte: " .. tostring(errorMessage or teleportResult))
end)

table.insert(controllers, function()
    if ziferusSearchActive then stopZiferusSearch(false) end
end)

-- UTILITIES: ANTI JOIN (guia de privacidad de Roblox)
-- Un LocalScript no puede ocultar una instancia publica ni bloquear su lista de servidores.
-- Este boton facilita copiar la configuracion de privacidad que limita las uniones desde el perfil.
local AntiJoinOption = Instance.new("Frame")
AntiJoinOption.Name = "Utilities_AntiJoin"
AntiJoinOption.Size = UDim2.new(1, -26, 0, 48)
AntiJoinOption.Position = UDim2.new(0, 13, 0, 335)
AntiJoinOption.BackgroundColor3 = PANEL
AntiJoinOption.BorderSizePixel = 0
AntiJoinOption.Parent = Main
table.insert(sections.Utilities, AntiJoinOption)

local AntiJoinIndicator = Instance.new("Frame")
AntiJoinIndicator.Size = UDim2.new(0, 3, 1, 0)
AntiJoinIndicator.BackgroundColor3 = OFF
AntiJoinIndicator.BorderSizePixel = 0
AntiJoinIndicator.Parent = AntiJoinOption

local AntiJoinLabel = Instance.new("TextLabel")
AntiJoinLabel.Size = UDim2.new(0, 150, 0, 21)
AntiJoinLabel.Position = UDim2.new(0, 12, 0, 4)
AntiJoinLabel.BackgroundTransparency = 1
AntiJoinLabel.Text = "ANTI JOIN"
AntiJoinLabel.TextColor3 = TEXT
AntiJoinLabel.Font = Enum.Font.GothamBold
AntiJoinLabel.TextSize = 13
AntiJoinLabel.TextXAlignment = Enum.TextXAlignment.Left
AntiJoinLabel.Parent = AntiJoinOption

local AntiJoinNote = Instance.new("TextLabel")
AntiJoinNote.Size = UDim2.new(1, -105, 0, 17)
AntiJoinNote.Position = UDim2.new(0, 12, 0, 25)
AntiJoinNote.BackgroundTransparency = 1
AntiJoinNote.Text = "copy privacy instructions"
AntiJoinNote.TextColor3 = MUTED
AntiJoinNote.Font = Enum.Font.Code
AntiJoinNote.TextSize = 9
AntiJoinNote.TextXAlignment = Enum.TextXAlignment.Left
AntiJoinNote.TextTruncate = Enum.TextTruncate.AtEnd
AntiJoinNote.Parent = AntiJoinOption

local AntiJoinButton = Instance.new("TextButton")
AntiJoinButton.Size = UDim2.new(0, 72, 0, 27)
AntiJoinButton.Position = UDim2.new(1, -84, 0, 10)
AntiJoinButton.BackgroundColor3 = OFF
AntiJoinButton.BorderSizePixel = 0
AntiJoinButton.Text = "COPIAR"
AntiJoinButton.TextColor3 = TEXT
AntiJoinButton.Font = Enum.Font.GothamBold
AntiJoinButton.TextSize = 10
AntiJoinButton.Parent = AntiJoinOption

AntiJoinButton.MouseButton1Click:Connect(function()
    local instructions = "Roblox > Settings > Privacy > Who can join me in experiences > No one. " ..
        "Esto limita las uniones desde tu perfil, pero NO oculta tu servidor publico de la lista de servidores. " ..
        "Para impedir de verdad que entren, usa un servidor privado o un sistema de acceso controlado desde el servidor del juego."
    local clipboard = setclipboard or toclipboard
    if type(clipboard) == "function" then
        local ok = pcall(clipboard, instructions)
        if ok then
            AntiJoinNote.Text = "Instrucciones copiadas; no oculta servidores publicos"
            AntiJoinButton.Text = "COPIADO"
            AntiJoinIndicator.BackgroundColor3 = PURPLE
        else
            AntiJoinNote.Text = "No se pudo copiar; revisa la privacidad de Roblox"
        end
    else
        AntiJoinNote.Text = "Ajustes > Privacidad > Quien puede unirse: Nadie"
        AntiJoinButton.Text = "VER"
    end
end)

-- UTILITIES: SOLO MODE (ocultacion local de los demas jugadores)
-- Solo afecta lo que dibuja/simula este cliente; no los elimina de Players ni
-- cambia las colisiones autoritativas del servidor.
local SoloOption = Instance.new("Frame")
SoloOption.Name = "Utilities_SoloMode"
SoloOption.Size = UDim2.new(1, -26, 0, 70)
SoloOption.Position = UDim2.new(0, 13, 0, 407)
SoloOption.BackgroundColor3 = PANEL
SoloOption.BorderSizePixel = 0
SoloOption.Parent = Main
table.insert(sections.Utilities, SoloOption)

local SoloIndicator = Instance.new("Frame")
SoloIndicator.Size = UDim2.new(0, 3, 1, 0)
SoloIndicator.BackgroundColor3 = OFF
SoloIndicator.BorderSizePixel = 0
SoloIndicator.Parent = SoloOption

local SoloLabel = Instance.new("TextLabel")
SoloLabel.Size = UDim2.new(0, 170, 0, 23)
SoloLabel.Position = UDim2.new(0, 12, 0, 7)
SoloLabel.BackgroundTransparency = 1
SoloLabel.Text = "SOLO MODE"
SoloLabel.TextColor3 = TEXT
SoloLabel.Font = Enum.Font.GothamBold
SoloLabel.TextSize = 13
SoloLabel.TextXAlignment = Enum.TextXAlignment.Left
SoloLabel.Parent = SoloOption

local SoloNote = Instance.new("TextLabel")
SoloNote.Size = UDim2.new(1, -24, 0, 30)
SoloNote.Position = UDim2.new(0, 12, 0, 31)
SoloNote.BackgroundTransparency = 1
SoloNote.Text = "hide players + local collision off"
SoloNote.TextColor3 = MUTED
SoloNote.Font = Enum.Font.Code
SoloNote.TextSize = 9
SoloNote.TextWrapped = true
SoloNote.TextXAlignment = Enum.TextXAlignment.Left
SoloNote.Parent = SoloOption

local SoloButton = Instance.new("TextButton")
SoloButton.Size = UDim2.new(0, 56, 0, 29)
SoloButton.Position = UDim2.new(1, -68, 0, 17)
SoloButton.BackgroundColor3 = OFF
SoloButton.BorderSizePixel = 0
SoloButton.Text = "OFF"
SoloButton.TextColor3 = TEXT
SoloButton.Font = Enum.Font.GothamBold
SoloButton.TextSize = 12
SoloButton.Parent = SoloOption

local soloActive = false
local soloPlayerAddedConnection
local soloPlayerRemovingConnection
local soloSimulationConnection
local soloCharacterConnections = {}
local soloDescendantConnections = {}
local soloSaved = {}

local function restoreSoloCharacter(otherPlayer)
    local record = soloSaved[otherPlayer]
    if not record then return end
    if record.descendantConnection then
        record.descendantConnection:Disconnect()
        record.descendantConnection = nil
    end
    for instance, values in pairs(record.instances) do
        if instance and instance.Parent then
            pcall(function()
                if instance:IsA("BasePart") then
                    instance.LocalTransparencyModifier = values.localTransparency
                    instance.CanCollide = values.canCollide
                elseif instance:IsA("Decal") or instance:IsA("Texture") then
                    instance.Transparency = values.transparency
                elseif instance:IsA("ParticleEmitter") or instance:IsA("Trail")
                    or instance:IsA("Beam") then
                    instance.Enabled = values.enabled
                elseif instance:IsA("Humanoid") then
                    instance.DisplayDistanceType = values.displayDistanceType
                    instance.NameDisplayDistance = values.nameDisplayDistance
                    instance.HealthDisplayDistance = values.healthDisplayDistance
                end
            end)
        end
    end
    soloSaved[otherPlayer] = nil
end

local function hideSoloInstance(record, instance)
    if not soloActive or not instance or record.instances[instance] then return end
    local ok = pcall(function()
        if instance:IsA("BasePart") then
            record.instances[instance] = {
                localTransparency = instance.LocalTransparencyModifier,
                canCollide = instance.CanCollide,
            }
            instance.LocalTransparencyModifier = 1
            instance.CanCollide = false
        elseif instance:IsA("Decal") or instance:IsA("Texture") then
            record.instances[instance] = { transparency = instance.Transparency }
            instance.Transparency = 1
        elseif instance:IsA("ParticleEmitter") or instance:IsA("Trail")
            or instance:IsA("Beam") then
            record.instances[instance] = { enabled = instance.Enabled }
            instance.Enabled = false
        elseif instance:IsA("Humanoid") then
            record.instances[instance] = {
                displayDistanceType = instance.DisplayDistanceType,
                nameDisplayDistance = instance.NameDisplayDistance,
                healthDisplayDistance = instance.HealthDisplayDistance,
            }
            instance.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
            instance.NameDisplayDistance = 0
            instance.HealthDisplayDistance = 0
        end
    end)
    if not ok then record.instances[instance] = nil end
end

local function hideSoloCharacter(otherPlayer, character)
    if not soloActive or otherPlayer == player or not character then return end
    restoreSoloCharacter(otherPlayer)
    local record = { instances = {}, descendantConnection = nil }
    soloSaved[otherPlayer] = record
    for _, descendant in ipairs(character:GetDescendants()) do
        hideSoloInstance(record, descendant)
    end
    hideSoloInstance(record, character)
    record.descendantConnection = character.DescendantAdded:Connect(function(descendant)
        hideSoloInstance(record, descendant)
    end)
end

local function bindSoloPlayer(otherPlayer)
    if otherPlayer == player or soloCharacterConnections[otherPlayer] then return end
    soloCharacterConnections[otherPlayer] = otherPlayer.CharacterAdded:Connect(function(character)
        task.defer(hideSoloCharacter, otherPlayer, character)
    end)
    if otherPlayer.Character then
        hideSoloCharacter(otherPlayer, otherPlayer.Character)
    end
end

local function stopSoloMode()
    soloActive = false
    if soloPlayerAddedConnection then soloPlayerAddedConnection:Disconnect(); soloPlayerAddedConnection = nil end
    if soloPlayerRemovingConnection then soloPlayerRemovingConnection:Disconnect(); soloPlayerRemovingConnection = nil end
    if soloSimulationConnection then soloSimulationConnection:Disconnect(); soloSimulationConnection = nil end
    for otherPlayer, connection in pairs(soloCharacterConnections) do
        connection:Disconnect()
        soloCharacterConnections[otherPlayer] = nil
        restoreSoloCharacter(otherPlayer)
    end
    for otherPlayer in pairs(soloSaved) do restoreSoloCharacter(otherPlayer) end
    SoloButton.Text = "OFF"
    SoloButton.BackgroundColor3 = OFF
    SoloIndicator.BackgroundColor3 = OFF
end

local function toggleSoloMode()
    if not running then return end
    if soloActive then
        stopSoloMode()
        saveToggle("Utilities_SoloMode", false)
        SoloNote.Text = "players visible again (local only)"
        return
    end
    soloActive = true
    for _, otherPlayer in ipairs(Players:GetPlayers()) do bindSoloPlayer(otherPlayer) end
    soloPlayerAddedConnection = Players.PlayerAdded:Connect(bindSoloPlayer)
    soloPlayerRemovingConnection = Players.PlayerRemoving:Connect(function(leavingPlayer)
        local connection = soloCharacterConnections[leavingPlayer]
        if connection then connection:Disconnect(); soloCharacterConnections[leavingPlayer] = nil end
        restoreSoloCharacter(leavingPlayer)
    end)
    -- Reaplica valores localmente para evitar que una actualizacion visual los restaure.
    soloSimulationConnection = RunService.PreSimulation:Connect(function()
        if not soloActive then return end
        for _, record in pairs(soloSaved) do
            for instance in pairs(record.instances) do
                if instance and instance.Parent then
                    pcall(function()
                        if instance:IsA("BasePart") then
                            instance.LocalTransparencyModifier = 1
                            instance.CanCollide = false
                        elseif instance:IsA("Decal") or instance:IsA("Texture") then
                            instance.Transparency = 1
                        elseif instance:IsA("ParticleEmitter") or instance:IsA("Trail")
                            or instance:IsA("Beam") then
                            instance.Enabled = false
                        elseif instance:IsA("Humanoid") then
                            instance.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
                            instance.NameDisplayDistance = 0
                            instance.HealthDisplayDistance = 0
                        end
                    end)
                end
            end
        end
    end)
    SoloButton.Text = "ON"
    SoloButton.BackgroundColor3 = PURPLE
    SoloIndicator.BackgroundColor3 = PURPLE
    SoloNote.Text = "players hidden locally; server still sees them"
    saveToggle("Utilities_SoloMode", true)
end

SoloButton.MouseButton1Click:Connect(toggleSoloMode)
if saved.toggles.Utilities_SoloMode == true then task.defer(toggleSoloMode) end
table.insert(controllers, stopSoloMode)

-- Scroll propio de Utilities para que las opciones nuevas no queden fuera del HUB.
UtilitiesScroll = Instance.new("ScrollingFrame")
UtilitiesScroll.Name = "UtilitiesScroll"
UtilitiesScroll.Size = UDim2.new(1, 0, 0, 285)
UtilitiesScroll.Position = UDim2.new(0, 0, 0, 94)
UtilitiesScroll.BackgroundTransparency = 1
UtilitiesScroll.BorderSizePixel = 0
UtilitiesScroll.ScrollBarThickness = 3
UtilitiesScroll.ScrollBarImageColor3 = PURPLE
UtilitiesScroll.ScrollingDirection = Enum.ScrollingDirection.Y
UtilitiesScroll.CanvasSize = UDim2.new(0, 0, 0, 390)
UtilitiesScroll.Visible = false
UtilitiesScroll.Parent = Main
for _, option in ipairs(sections.Utilities) do
    local originalY = option.Position.Y.Offset
    option.Position = UDim2.new(0, 13, 0, originalY - 94)
    option.Parent = UtilitiesScroll
end
UtilitiesScroll.CanvasSize = UDim2.new(0, 0, 0, 407 + 70 - 94 + 12)

if saved.toggles.Utilities_FindZiferus == true then
    task.defer(function()
        if running and not ziferusSearchActive then
            ziferusSearchActive = true
            ZiferusButton.Text = "ON"
            ZiferusButton.BackgroundColor3 = PURPLE
            ZiferusIndicator.BackgroundColor3 = PURPLE
            searchZiferus()
        end
    end)
end

showSection(saved.lastTab)

-- boton chido
local Mini = Instance.new("TextButton")
Mini.Name = "Mini"
Mini.Size = UDim2.new(0, 142, 0, 36)
Mini.Position = UDim2.new(0, 15, 0.5, 0)
Mini.AnchorPoint = Vector2.new(0, 0.5)
Mini.BackgroundColor3 = BG
Mini.BorderSizePixel = 0
Mini.Text = ""
Mini.AutoButtonColor = true
Mini.Visible = false
Mini.Parent = ScreenGui

local MiniStroke = Instance.new("UIStroke")
MiniStroke.Color = PURPLE
MiniStroke.Thickness = 1
MiniStroke.Parent = Mini

local Accent = Instance.new("Frame")
Accent.Size = UDim2.new(0, 3, 1, 0)
Accent.BackgroundColor3 = PURPLE
Accent.BorderSizePixel = 0
Accent.Parent = Mini

local MiniTitle = Instance.new("TextLabel")
MiniTitle.Size = UDim2.new(1, -40, 1, 0)
MiniTitle.Position = UDim2.new(0, 13, 0, 0)
MiniTitle.BackgroundTransparency = 1
MiniTitle.Text = "LereiK HUB"
MiniTitle.TextColor3 = Color3.fromRGB(225, 215, 245)
MiniTitle.Font = Enum.Font.GothamMedium
MiniTitle.TextSize = 12
MiniTitle.TextXAlignment = Enum.TextXAlignment.Left
MiniTitle.Parent = Mini

local MiniPlus = Instance.new("TextLabel")
MiniPlus.Size = UDim2.new(0, 30, 1, 0)
MiniPlus.Position = UDim2.new(1, -34, 0, 0)
MiniPlus.BackgroundTransparency = 1
MiniPlus.Text = "+"
MiniPlus.TextColor3 = PURPLE
MiniPlus.Font = Enum.Font.Gotham
MiniPlus.TextSize = 20
MiniPlus.Parent = Mini

-- Minimizarekisde
Hide.MouseButton1Click:Connect(function()
    Main.Visible = false
    Mini.Visible = true
end)

-- Arrastrar boton minimizado (PC y movil)
local miniDragging = false
local miniDragStart
local miniStartPos
local miniDragInput
local miniWasDragged = false

Mini.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        miniDragging = true
        miniWasDragged = false
        miniDragStart = input.Position
        miniStartPos = Mini.Position

        if input.UserInputType == Enum.UserInputType.Touch then
            miniDragInput = input
        end

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                miniDragging = false
            end
        end)
    end
end)

Mini.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        miniDragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not miniDragging or input ~= miniDragInput then
        return
    end

    local delta = input.Position - miniDragStart
    if math.abs(delta.X) > 5 or math.abs(delta.Y) > 5 then
        miniWasDragged = true
    end

    if miniWasDragged then
        Mini.Position = UDim2.new(
            miniStartPos.X.Scale,
            miniStartPos.X.Offset + delta.X,
            miniStartPos.Y.Scale,
            miniStartPos.Y.Offset + delta.Y
        )
    end
end)

-- Restoree
Mini.MouseButton1Click:Connect(function()
    if miniWasDragged then
        return
    end
    Main.Visible = true
    Mini.Visible = false
end)

-- arrastrada
local dragging = false
local dragStart
local startPos
local dragInput

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragStart = input.Position
        startPos = Main.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

Header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart

        Main.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

-- LIMPIEZA
local function cleanup()
    if not running then
        return
    end

    running = false

    for _, stop in ipairs(controllers) do
        stop()
    end
end

_G.LereikHubCleanup = cleanup

Close.MouseButton1Click:Connect(function()
    cleanup()
    ScreenGui:Destroy()
end)

ScreenGui.Destroying:Connect(cleanup)
