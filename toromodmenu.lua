--[[
    TOURO MOD MENU
    - Tela de carregamento (SEJA BEM-VINDO) com barra de progresso
    - Ao chegar a 100%, animação caindo pra baixo
    - ESP (Nome + Distância) + Esqueleto RGB
    - AimFOV com círculo + Aimbot
    - Speed Hack (20-100)
    - Jump Power (40-150)
    - Infinite Jump
    - Noclip (atravessar paredes)
    - Notificações na FRENTE do painel
    - Scroll para rolar o painel
    - Botão Info (Criador por Pedrinho Xit)
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Player = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- ==============================================
-- Variáveis do Menu
-- ==============================================
local Menu = {
    Aberto = false,
    Esp = false,
    Skeleton = false,
    AimFov = false,
    InfiniteJump = false,
    SpeedEnabled = false,
    JumpEnabled = false,
    NoclipEnabled = false,
    AimFovRadius = 150,
    SpeedValue = 25,
    JumpValue = 80,
}

local espData = {}

-- ==============================================
-- TELA DE CARREGAMENTO (SPLASH SCREEN)
-- ==============================================
local function CriarTelaCarregamento()
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "SplashScreen"
    ScreenGui.Parent = Player:WaitForChild("PlayerGui")
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

    -- Fundo preto (cobre TUDO)
    local fundo = Instance.new("Frame")
    fundo.Name = "Fundo"
    fundo.Size = UDim2.new(1, 0, 1, 0)
    fundo.Position = UDim2.new(0, 0, 0, 0)
    fundo.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    fundo.BorderSizePixel = 0
    fundo.ZIndex = 1000
    fundo.Parent = ScreenGui

    -- Container principal (para animação de queda)
    local container = Instance.new("Frame")
    container.Name = "Container"
    container.Size = UDim2.new(1, 0, 1, 0)
    container.Position = UDim2.new(0, 0, 0, 0)
    container.BackgroundTransparency = 1
    container.ZIndex = 1001
    container.Parent = ScreenGui

    -- Título "SEJA BEM-VINDO"
    local titulo = Instance.new("TextLabel")
    titulo.Size = UDim2.new(1, 0, 0, 80)
    titulo.Position = UDim2.new(0, 0, 0.25, 0)
    titulo.BackgroundTransparency = 1
    titulo.Text = "SEJA BEM-VINDO"
    titulo.TextColor3 = Color3.fromRGB(255, 255, 255)
    titulo.TextSize = 40
    titulo.Font = Enum.Font.GothamBold
    titulo.TextScaled = true
    titulo.ZIndex = 1002
    titulo.Parent = container

    -- Container da barra de progresso
    local barraContainer = Instance.new("Frame")
    barraContainer.Size = UDim2.new(0, 300, 0, 24)
    barraContainer.Position = UDim2.new(0.5, -150, 0.55, 0)
    barraContainer.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    barraContainer.BackgroundTransparency = 0.5
    barraContainer.BorderSizePixel = 0
    barraContainer.ZIndex = 1002
    barraContainer.Parent = container

    local containerCorner = Instance.new("UICorner")
    containerCorner.CornerRadius = UDim.new(0, 12)
    containerCorner.Parent = barraContainer

    -- Barra de progresso (verde)
    local barraProgresso = Instance.new("Frame")
    barraProgresso.Name = "BarraProgresso"
    barraProgresso.Size = UDim2.new(0, 0, 1, 0)
    barraProgresso.BackgroundColor3 = Color3.fromRGB(0, 200, 80)
    barraProgresso.BorderSizePixel = 0
    barraProgresso.ZIndex = 1003
    barraProgresso.Parent = barraContainer

    local barraCorner = Instance.new("UICorner")
    barraCorner.CornerRadius = UDim.new(0, 12)
    barraCorner.Parent = barraProgresso

    -- Texto da porcentagem
    local porcentagem = Instance.new("TextLabel")
    porcentagem.Size = UDim2.new(1, 0, 0, 35)
    porcentagem.Position = UDim2.new(0, 0, 1, 5)
    porcentagem.BackgroundTransparency = 1
    porcentagem.Text = "0%"
    porcentagem.TextColor3 = Color3.fromRGB(255, 255, 255)
    porcentagem.TextSize = 20
    porcentagem.Font = Enum.Font.GothamBold
    porcentagem.ZIndex = 1002
    porcentagem.Parent = barraContainer

    -- Subtexto "Carregando..."
    local carregando = Instance.new("TextLabel")
    carregando.Size = UDim2.new(1, 0, 0, 30)
    carregando.Position = UDim2.new(0, 0, 0.72, 0)
    carregando.BackgroundTransparency = 1
    carregando.Text = "Carregando..."
    carregando.TextColor3 = Color3.fromRGB(150, 150, 150)
    carregando.TextSize = 16
    carregando.Font = Enum.Font.GothamMedium
    carregando.ZIndex = 1002
    carregando.Parent = container

    -- Brilho da barra
    local brilho = Instance.new("Frame")
    brilho.Name = "Brilho"
    brilho.Size = UDim2.new(0, 0, 1, 0)
    brilho.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    brilho.BackgroundTransparency = 0.3
    brilho.BorderSizePixel = 0
    brilho.ZIndex = 1004
    brilho.Parent = barraContainer

    return {
        ScreenGui = ScreenGui,
        Fundo = fundo,
        Container = container,
        Titulo = titulo,
        BarraContainer = barraContainer,
        BarraProgresso = barraProgresso,
        Porcentagem = porcentagem,
        Carregando = carregando,
        Brilho = brilho
    }
end

-- ==============================================
-- INICIA O CARREGAMENTO
-- ==============================================
local splash = CriarTelaCarregamento()
local tempoTotal = 8 -- segundos
local inicio = tick()
local progresso = 0
local carregamentoCompleto = false

-- Animação de carregamento
task.spawn(function()
    while progresso < 100 do
        local tempoDecorrido = tick() - inicio
        progresso = math.min((tempoDecorrido / tempoTotal) * 100, 100)
        
        -- Atualiza barra
        splash.BarraProgresso.Size = UDim2.new(progresso / 100, 0, 1, 0)
        splash.Porcentagem.Text = math.floor(progresso) .. "%"
        
        -- Atualiza brilho
        splash.Brilho.Size = UDim2.new(progresso / 100, 0, 1, 0)
        splash.Brilho.Position = UDim2.new(0, 0, 0, 0)
        
        task.wait(0.05)
    end
    
    -- 100% completo
    carregamentoCompleto = true
    splash.Porcentagem.Text = "100%"
    splash.BarraProgresso.Size = UDim2.new(1, 0, 1, 0)
    splash.Brilho.Size = UDim2.new(1, 0, 1, 0)
    
    -- Pequena pausa
    task.wait(0.8)
    
    -- ANIMAÇÃO: TELA CAI PARA BAIXO
    local tweenQueda = TweenService:Create(splash.Container, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        Position = UDim2.new(0, 0, 1, 0)
    })
    tweenQueda:Play()
    
    tweenQueda.Completed:Connect(function()
        splash.ScreenGui:Destroy()
        InicializarMenu()
    end)
end)

-- ==============================================
-- FUNÇÃO QUE INICIA O MENU
-- ==============================================
function InicializarMenu()
    CriarMenu()
end

-- ==============================================
-- VARIÁVEIS GLOBAIS DO MENU
-- ==============================================
local ScreenGui
local FloatingButton
local MainPanel
local FovCircle

-- ==============================================
-- NOTIFICAÇÕES (ficam na FRENTE de tudo)
-- ==============================================
local function Notify(texto, cor)
    if not ScreenGui then return end
    local notif = Instance.new("Frame")
    notif.Size = UDim2.new(0, 280, 0, 45)
    notif.Position = UDim2.new(0.5, -140, 0.85, 0)
    notif.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    notif.BackgroundTransparency = 0.8
    notif.BorderSizePixel = 0
    notif.ZIndex = 999
    notif.Parent = ScreenGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = notif

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = texto
    label.TextColor3 = cor or Color3.fromRGB(255, 255, 255)
    label.TextSize = 16
    label.Font = Enum.Font.GothamBold
    label.TextScaled = true
    label.Parent = notif

    notif.Position = UDim2.new(0.5, -140, 1, 0)
    local tweenIn = TweenService:Create(notif, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Position = UDim2.new(0.5, -140, 0.85, 0)
    })
    tweenIn:Play()

    task.wait(2.5)
    local tweenOut = TweenService:Create(notif, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        Position = UDim2.new(0.5, -140, 1, 0)
    })
    tweenOut:Play()
    tweenOut.Completed:Connect(function() notif:Destroy() end)
end

-- ==============================================
-- FUNÇÃO PARA CRIAR O MENU
-- ==============================================
function CriarMenu()
    -- ==============================================
    -- ScreenGui
    -- ==============================================
    ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "ModMenu"
    ScreenGui.Parent = Player:WaitForChild("PlayerGui")
    ScreenGui.ResetOnSpawn = false

    -- ==============================================
    -- BOTÃO FLUTUANTE ⚙️
    -- ==============================================
    FloatingButton = Instance.new("TextButton")
    FloatingButton.Size = UDim2.new(0, 60, 0, 60)
    FloatingButton.Position = UDim2.new(0, 30, 0.5, -30)
    FloatingButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    FloatingButton.BackgroundTransparency = 0.4
    FloatingButton.BorderSizePixel = 0
    FloatingButton.Text = "⚙️"
    FloatingButton.TextSize = 36
    FloatingButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    FloatingButton.Font = Enum.Font.SourceSansBold
    FloatingButton.ZIndex = 10
    FloatingButton.Parent = ScreenGui

    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 30)
    btnCorner.Parent = FloatingButton

    local dragStart, dragStartPos, isDragging
    FloatingButton.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragStart = input.Position
            dragStartPos = FloatingButton.Position
            isDragging = false
        end
    end)

    FloatingButton.InputChanged:Connect(function(input)
        if dragStart and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - dragStart
            if delta.Magnitude > 10 then
                isDragging = true
                FloatingButton.Position = UDim2.new(
                    dragStartPos.X.Scale, dragStartPos.X.Offset + delta.X,
                    dragStartPos.Y.Scale, dragStartPos.Y.Offset + delta.Y
                )
            end
        end
    end)

    FloatingButton.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragStart = nil
            dragStartPos = nil
        end
    end)

    FloatingButton.MouseButton1Click:Connect(function()
        if not isDragging and not Menu.Aberto then
            MostrarPainel()
        end
        isDragging = false
    end)

    -- ==============================================
    -- PAINEL PRINCIPAL COM SCROLL
    -- ==============================================
    MainPanel = Instance.new("Frame")
    MainPanel.Size = UDim2.new(0, 290, 0, 450)
    MainPanel.Position = UDim2.new(0.5, -145, 0.5, -225)
    MainPanel.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
    MainPanel.BackgroundTransparency = 0.1
    MainPanel.BorderSizePixel = 0
    MainPanel.Visible = false
    MainPanel.ZIndex = 20
    MainPanel.Parent = ScreenGui
    MainPanel.ClipsDescendants = true

    local panelCorner = Instance.new("UICorner")
    panelCorner.CornerRadius = UDim.new(0, 16)
    panelCorner.Parent = MainPanel

    -- SCROLLING FRAME
    local ScrollingFrame = Instance.new("ScrollingFrame")
    ScrollingFrame.Size = UDim2.new(1, 0, 1, -50)
    ScrollingFrame.Position = UDim2.new(0, 0, 0, 50)
    ScrollingFrame.BackgroundTransparency = 1
    ScrollingFrame.BorderSizePixel = 0
    ScrollingFrame.ZIndex = 21
    ScrollingFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    ScrollingFrame.ScrollBarThickness = 4
    ScrollingFrame.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 100)
    ScrollingFrame.Parent = MainPanel

    -- CONTEÚDO DO SCROLL
    local ContentFrame = Instance.new("Frame")
    ContentFrame.Size = UDim2.new(1, -10, 0, 0)
    ContentFrame.BackgroundTransparency = 1
    ContentFrame.ZIndex = 22
    ContentFrame.Parent = ScrollingFrame

    local Layout = Instance.new("UIListLayout")
    Layout.Padding = UDim.new(0, 6)
    Layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    Layout.SortOrder = Enum.SortOrder.LayoutOrder
    Layout.Parent = ContentFrame

    Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        ScrollingFrame.CanvasSize = UDim2.new(0, 0, 0, Layout.AbsoluteContentSize.Y + 20)
    end)

    function MostrarPainel()
        if Menu.Aberto then return end
        Menu.Aberto = true
        MainPanel.Visible = true
        local tween = TweenService:Create(MainPanel, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Position = UDim2.new(0.5, -145, 0.5, -225)
        })
        tween:Play()
    end

    function MinimizarPainel()
        if not Menu.Aberto then return end
        local tween = TweenService:Create(MainPanel, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Position = UDim2.new(0.5, -145, -0.5, 0)
        })
        tween:Play()
        tween.Completed:Connect(function()
            MainPanel.Visible = false
            Menu.Aberto = false
        end)
    end

    -- ==============================================
    -- BARRA DE TÍTULO
    -- ==============================================
    local TitleBar = Instance.new("Frame")
    TitleBar.Size = UDim2.new(1, 0, 0, 50)
    TitleBar.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    TitleBar.BackgroundTransparency = 0
    TitleBar.BorderSizePixel = 0
    TitleBar.ZIndex = 30
    TitleBar.Parent = MainPanel

    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 16)
    titleCorner.Parent = TitleBar

    local TitleLabel = Instance.new("TextLabel")
    TitleLabel.Size = UDim2.new(1, -100, 1, 0)
    TitleLabel.Position = UDim2.new(0, 15, 0, 0)
    TitleLabel.BackgroundTransparency = 1
    TitleLabel.Text = "TOURO MOD MENU"  -- <--- NOME ALTERADO AQUI
    TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    TitleLabel.TextSize = 22
    TitleLabel.Font = Enum.Font.GothamBold
    TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
    TitleLabel.ZIndex = 30
    TitleLabel.Parent = TitleBar

    -- Botão Info
    local InfoButton = Instance.new("TextButton")
    InfoButton.Size = UDim2.new(0, 30, 0, 30)
    InfoButton.Position = UDim2.new(1, -75, 0.5, -15)
    InfoButton.BackgroundColor3 = Color3.fromRGB(0, 120, 215)
    InfoButton.BackgroundTransparency = 0
    InfoButton.Text = "i"
    InfoButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    InfoButton.TextSize = 18
    InfoButton.Font = Enum.Font.SourceSansBold
    InfoButton.ZIndex = 30
    InfoButton.Parent = TitleBar

    local infoCorner = Instance.new("UICorner")
    infoCorner.CornerRadius = UDim.new(0, 8)
    infoCorner.Parent = InfoButton

    InfoButton.Activated:Connect(function()
        Notify("Criador por Pedrinho Xit", Color3.fromRGB(0, 200, 255))
    end)

    -- Botão Minimizar
    local MinimizeButton = Instance.new("TextButton")
    MinimizeButton.Size = UDim2.new(0, 30, 0, 30)
    MinimizeButton.Position = UDim2.new(1, -40, 0.5, -15)
    MinimizeButton.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    MinimizeButton.BackgroundTransparency = 0
    MinimizeButton.Text = "▶️"
    MinimizeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    MinimizeButton.TextSize = 18
    MinimizeButton.Font = Enum.Font.SourceSansBold
    MinimizeButton.ZIndex = 30
    MinimizeButton.Parent = TitleBar

    local minCorner = Instance.new("UICorner")
    minCorner.CornerRadius = UDim.new(0, 8)
    minCorner.Parent = MinimizeButton

    MinimizeButton.Activated:Connect(MinimizarPainel)

    -- Arraste do painel
    local panelDragStart, panelStartPos, panelDragging
    TitleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            panelDragging = true
            panelDragStart = input.Position
            panelStartPos = MainPanel.Position
        end
    end)

    TitleBar.InputChanged:Connect(function(input)
        if panelDragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - panelDragStart
            MainPanel.Position = UDim2.new(
                panelStartPos.X.Scale, panelStartPos.X.Offset + delta.X,
                panelStartPos.Y.Scale, panelStartPos.Y.Offset + delta.Y
            )
        end
    end)

    TitleBar.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            panelDragging = false
            panelDragStart = nil
            panelStartPos = nil
        end
    end)

    -- ==============================================
    -- FUNÇÃO PARA CRIAR TOGGLES
    -- ==============================================
    local function CreateToggle(name, default, callback, notifNome)
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, -10, 0, 36)
        frame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
        frame.BackgroundTransparency = 0.2
        frame.BorderSizePixel = 0
        frame.ZIndex = 22
        frame.Parent = ContentFrame

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 10)
        corner.Parent = frame

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(0, 130, 1, 0)
        label.Position = UDim2.new(0, 10, 0, 0)
        label.BackgroundTransparency = 1
        label.Text = name
        label.TextColor3 = Color3.fromRGB(220, 220, 220)
        label.TextSize = 13
        label.Font = Enum.Font.GothamMedium
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.ZIndex = 23
        label.Parent = frame

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 45, 0, 20)
        btn.Position = UDim2.new(1, -60, 0.5, -10)
        btn.BackgroundColor3 = default and Color3.fromRGB(0, 170, 90) or Color3.fromRGB(80, 80, 80)
        btn.Text = ""
        btn.BorderSizePixel = 0
        btn.ZIndex = 23
        btn.Parent = frame

        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 10)
        btnCorner.Parent = btn

        local state = default
        btn.Activated:Connect(function()
            state = not state
            btn.BackgroundColor3 = state and Color3.fromRGB(0, 170, 90) or Color3.fromRGB(80, 80, 80)
            callback(state)
            local texto = (state and "✅ ATIVADO: " or "❌ DESATIVADO: ") .. (notifNome or name)
            Notify(texto, state and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(255, 100, 100))
        end)
    end

    -- ==============================================
    -- TOGGLES
    -- ==============================================
    CreateToggle("ESP (Nome + Dist)", false, function(v)
        Menu.Esp = v
        if not v then
            for _, data in pairs(espData) do if data and data.Bill then data.Bill:Destroy() end end
            espData = {}
        end
    end, "ESP")

    CreateToggle("ESP Esqueleto", false, function(v)
        Menu.Skeleton = v
        if not v then
            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= Player and player.Character then
                    local cont = player.Character:FindFirstChild("SkeletonContainer")
                    if cont then cont:Destroy() end
                end
            end
        end
    end, "Esqueleto")

    CreateToggle("AimFOV + Aimbot", false, function(v) Menu.AimFov = v end, "Aimbot")

    CreateToggle("Speed Hack", false, function(v)
        Menu.SpeedEnabled = v
        local char = Player.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then hum.WalkSpeed = v and Menu.SpeedValue or 16 end
        end
    end, "Speed")

    CreateToggle("Jump Power", false, function(v)
        Menu.JumpEnabled = v
        local char = Player.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then hum.JumpPower = v and Menu.JumpValue or 50 end
        end
    end, "Jump Power")

    CreateToggle("Infinite Jump", false, function(v) Menu.InfiniteJump = v end, "Pulo Infinito")

    CreateToggle("Noclip (Atravessar Paredes)", false, function(v)
        Menu.NoclipEnabled = v
        AplicarNoclip(v)
    end, "Noclip")

    -- ==============================================
    -- FUNÇÃO NOCLIP
    -- ==============================================
    function AplicarNoclip(ativo)
        local char = Player.Character
        if not char then return end
        
        for _, part in pairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = not ativo
            end
        end
    end

    Player.CharacterAdded:Connect(function(char)
        task.wait(0.5)
        if Menu.NoclipEnabled then
            AplicarNoclip(true)
        end
    end)

    -- ==============================================
    -- SLIDER SPEED (20-100)
    -- ==============================================
    local SpeedSlider = Instance.new("Frame")
    SpeedSlider.Size = UDim2.new(1, -10, 0, 45)
    SpeedSlider.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    SpeedSlider.BackgroundTransparency = 0.2
    SpeedSlider.BorderSizePixel = 0
    SpeedSlider.ZIndex = 22
    SpeedSlider.Parent = ContentFrame

    local spCorner = Instance.new("UICorner")
    spCorner.CornerRadius = UDim.new(0, 10)
    spCorner.Parent = SpeedSlider

    local SpeedLabel = Instance.new("TextLabel")
    SpeedLabel.Size = UDim2.new(1, -24, 0, 18)
    SpeedLabel.Position = UDim2.new(0, 12, 0, 2)
    SpeedLabel.BackgroundTransparency = 1
    SpeedLabel.Text = "Velocidade: " .. Menu.SpeedValue
    SpeedLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
    SpeedLabel.TextSize = 13
    SpeedLabel.Font = Enum.Font.GothamMedium
    SpeedLabel.TextXAlignment = Enum.TextXAlignment.Left
    SpeedLabel.ZIndex = 23
    SpeedLabel.Parent = SpeedSlider

    local SpeedInput = Instance.new("TextBox")
    SpeedInput.Size = UDim2.new(1, -24, 0, 18)
    SpeedInput.Position = UDim2.new(0, 12, 0, 24)
    SpeedInput.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    SpeedInput.Text = tostring(Menu.SpeedValue)
    SpeedInput.TextColor3 = Color3.fromRGB(255, 255, 255)
    SpeedInput.TextSize = 13
    SpeedInput.Font = Enum.Font.SourceSans
    SpeedInput.ZIndex = 23
    SpeedInput.PlaceholderText = "20-100"
    SpeedInput.Parent = SpeedSlider

    local spInputCorner = Instance.new("UICorner")
    spInputCorner.CornerRadius = UDim.new(0, 6)
    spInputCorner.Parent = SpeedInput

    SpeedInput.FocusLost:Connect(function()
        local num = tonumber(SpeedInput.Text)
        if num then
            num = math.clamp(math.floor(num), 20, 100)
            Menu.SpeedValue = num
            SpeedLabel.Text = "Velocidade: " .. num
            if Menu.SpeedEnabled then
                local char = Player.Character
                if char then
                    local hum = char:FindFirstChildOfClass("Humanoid")
                    if hum then hum.WalkSpeed = num end
                end
            end
        end
        SpeedInput.Text = tostring(Menu.SpeedValue)
    end)

    -- ==============================================
    -- SLIDER JUMP POWER (40-150)
    -- ==============================================
    local JumpSlider = Instance.new("Frame")
    JumpSlider.Size = UDim2.new(1, -10, 0, 45)
    JumpSlider.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    JumpSlider.BackgroundTransparency = 0.2
    JumpSlider.BorderSizePixel = 0
    JumpSlider.ZIndex = 22
    JumpSlider.Parent = ContentFrame

    local jpCorner = Instance.new("UICorner")
    jpCorner.CornerRadius = UDim.new(0, 10)
    jpCorner.Parent = JumpSlider

    local JumpLabel = Instance.new("TextLabel")
    JumpLabel.Size = UDim2.new(1, -24, 0, 18)
    JumpLabel.Position = UDim2.new(0, 12, 0, 2)
    JumpLabel.BackgroundTransparency = 1
    JumpLabel.Text = "Pulo: " .. Menu.JumpValue
    JumpLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
    JumpLabel.TextSize = 13
    JumpLabel.Font = Enum.Font.GothamMedium
    JumpLabel.TextXAlignment = Enum.TextXAlignment.Left
    JumpLabel.ZIndex = 23
    JumpLabel.Parent = JumpSlider

    local JumpInput = Instance.new("TextBox")
    JumpInput.Size = UDim2.new(1, -24, 0, 18)
    JumpInput.Position = UDim2.new(0, 12, 0, 24)
    JumpInput.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    JumpInput.Text = tostring(Menu.JumpValue)
    JumpInput.TextColor3 = Color3.fromRGB(255, 255, 255)
    JumpInput.TextSize = 13
    JumpInput.Font = Enum.Font.SourceSans
    JumpInput.ZIndex = 23
    JumpInput.PlaceholderText = "40-150"
    JumpInput.Parent = JumpSlider

    local jpInputCorner = Instance.new("UICorner")
    jpInputCorner.CornerRadius = UDim.new(0, 6)
    jpInputCorner.Parent = JumpInput

    JumpInput.FocusLost:Connect(function()
        local num = tonumber(JumpInput.Text)
        if num then
            num = math.clamp(math.floor(num), 40, 150)
            Menu.JumpValue = num
            JumpLabel.Text = "Pulo: " .. num
            if Menu.JumpEnabled then
                local char = Player.Character
                if char then
                    local hum = char:FindFirstChildOfClass("Humanoid")
                    if hum then hum.JumpPower = num end
                end
            end
        end
        JumpInput.Text = tostring(Menu.JumpValue)
    end)

    -- ==============================================
    -- SLIDER FOV (50-300)
    -- ==============================================
    local FovSlider = Instance.new("Frame")
    FovSlider.Size = UDim2.new(1, -10, 0, 45)
    FovSlider.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    FovSlider.BackgroundTransparency = 0.2
    FovSlider.BorderSizePixel = 0
    FovSlider.ZIndex = 22
    FovSlider.Parent = ContentFrame

    local fvCorner = Instance.new("UICorner")
    fvCorner.CornerRadius = UDim.new(0, 10)
    fvCorner.Parent = FovSlider

    local FovLabel = Instance.new("TextLabel")
    FovLabel.Size = UDim2.new(1, -24, 0, 18)
    FovLabel.Position = UDim2.new(0, 12, 0, 2)
    FovLabel.BackgroundTransparency = 1
    FovLabel.Text = "FOV Raio: " .. Menu.AimFovRadius
    FovLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
    FovLabel.TextSize = 13
    FovLabel.Font = Enum.Font.GothamMedium
    FovLabel.TextXAlignment = Enum.TextXAlignment.Left
    FovLabel.ZIndex = 23
    FovLabel.Parent = FovSlider

    local FovInput = Instance.new("TextBox")
    FovInput.Size = UDim2.new(1, -24, 0, 18)
    FovInput.Position = UDim2.new(0, 12, 0, 24)
    FovInput.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    FovInput.Text = tostring(Menu.AimFovRadius)
    FovInput.TextColor3 = Color3.fromRGB(255, 255, 255)
    FovInput.TextSize = 13
    FovInput.Font = Enum.Font.SourceSans
    FovInput.ZIndex = 23
    FovInput.PlaceholderText = "50-300"
    FovInput.Parent = FovSlider

    local fvInputCorner = Instance.new("UICorner")
    fvInputCorner.CornerRadius = UDim.new(0, 6)
    fvInputCorner.Parent = FovInput

    FovInput.FocusLost:Connect(function()
        local num = tonumber(FovInput.Text)
        if num then
            num = math.clamp(math.floor(num), 50, 300)
            Menu.AimFovRadius = num
            FovLabel.Text = "FOV Raio: " .. num
        end
        FovInput.Text = tostring(Menu.AimFovRadius)
    end)

    -- ==============================================
    -- CÍRCULO DO FOV
    -- ==============================================
    FovCircle = Instance.new("ImageLabel")
    FovCircle.Size = UDim2.new(0, Menu.AimFovRadius * 2, 0, Menu.AimFovRadius * 2)
    FovCircle.Position = UDim2.new(0.5, -Menu.AimFovRadius, 0.5, -Menu.AimFovRadius)
    FovCircle.BackgroundTransparency = 1
    FovCircle.Image = "rbxassetid://8539883401"
    FovCircle.ImageColor3 = Color3.fromRGB(255, 255, 255)
    FovCircle.ImageTransparency = 0.6
    FovCircle.ZIndex = 5
    FovCircle.Visible = false
    FovCircle.Parent = ScreenGui

    -- ==============================================
    -- AIMBOT
    -- ==============================================
    function GetClosestEnemy()
        local closest, minDist = nil, Menu.AimFovRadius
        local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= Player and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                local root = player.Character.HumanoidRootPart
                local pos, onScreen = Camera:WorldToScreenPoint(root.Position)
                if onScreen then
                    local screenPos = Vector2.new(pos.X, pos.Y)
                    local dist = (screenPos - center).Magnitude
                    if dist < minDist then
                        minDist = dist
                        closest = {
                            Player = player,
                            Root = root,
                            Head = player.Character:FindFirstChild("Head") or root,
                        }
                    end
                end
            end
        end
        return closest
    end

    UserInputService.InputBegan:Connect(function(input, processed)
        if processed then return end
        if Menu.AimFov then
            local isTouch = input.UserInputType == Enum.UserInputType.Touch
            local isMouse = input.UserInputType == Enum.UserInputType.MouseButton1
            if isTouch or isMouse then
                local target = GetClosestEnemy()
                if target then
                    Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Head.Position)
                end
            end
        end
    end)

    -- ==============================================
    -- ESP (Nome + Distância)
    -- ==============================================
    local hue = 0

    local function CreateESP(player)
        if not player.Character then return end
        if player.Character:FindFirstChild("ESP_Container") then return end

        local bill = Instance.new("BillboardGui")
        bill.Name = "ESP_Container"
        bill.Size = UDim2.new(0, 120, 0, 45)
        bill.AlwaysOnTop = true
        bill.StudsOffset = Vector3.new(0, 2.5, 0)
        bill.Adornee = player.Character:FindFirstChild("HumanoidRootPart") or player.Character:FindFirstChild("Head")
        bill.Parent = player.Character

        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, 0, 1, 0)
        frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        frame.BackgroundTransparency = 0.5
        frame.BorderSizePixel = 0
        frame.Parent = bill
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 6)
        corner.Parent = frame

        local nameLabel = Instance.new("TextLabel")
        nameLabel.Name = "Name"
        nameLabel.Size = UDim2.new(1, 0, 0.5, 0)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text = player.Name
        nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        nameLabel.TextSize = 11
        nameLabel.Font = Enum.Font.GothamBold
        nameLabel.ZIndex = 3
        nameLabel.Parent = frame

        local distLabel = Instance.new("TextLabel")
        distLabel.Name = "Distance"
        distLabel.Size = UDim2.new(1, 0, 0.5, 0)
        distLabel.Position = UDim2.new(0, 0, 0.5, 0)
        distLabel.BackgroundTransparency = 1
        distLabel.Text = "0m"
        distLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
        distLabel.TextSize = 10
        distLabel.Font = Enum.Font.GothamMedium
        distLabel.ZIndex = 3
        distLabel.Parent = frame

        espData[player] = {Bill = bill, Name = nameLabel, Dist = distLabel}
    end

    -- ==============================================
    -- ESP ESQUELETO
    -- ==============================================
    local function CreateSkeleton(player)
        if not player.Character then return end
        if player.Character:FindFirstChild("SkeletonContainer") then return end

        local container = Instance.new("Folder")
        container.Name = "SkeletonContainer"
        container.Parent = player.Character

        local joints = {
            "Head", "UpperTorso", "LowerTorso",
            "LeftUpperArm", "RightUpperArm",
            "LeftLowerArm", "RightLowerArm",
            "LeftUpperLeg", "RightUpperLeg",
            "LeftLowerLeg", "RightLowerLeg"
        }

        for _, name in ipairs(joints) do
            local part = player.Character:FindFirstChild(name)
            if part then
                local bill = Instance.new("BillboardGui")
                bill.Size = UDim2.new(0, 6, 0, 6)
                bill.AlwaysOnTop = true
                bill.StudsOffset = Vector3.new(0, 0, 0)
                bill.Parent = container
                bill.Adornee = part

                local frame = Instance.new("Frame")
                frame.Size = UDim2.new(1, 0, 1, 0)
                frame.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
                frame.BackgroundTransparency = 0.3
                frame.BorderSizePixel = 0
                frame.Parent = bill
                local corner = Instance.new("UICorner")
                corner.CornerRadius = UDim.new(1, 0)
                corner.Parent = frame
            end
        end
        container:SetAttribute("Joints", joints)
    end

    local function UpdateSkeletonLines()
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= Player and player.Character then
                local container = player.Character:FindFirstChild("SkeletonContainer")
                if container and Menu.Skeleton then
                    for _, child in pairs(container:GetChildren()) do
                        if child:IsA("Frame") and child.Name == "SkeletonLine" then
                            child:Destroy()
                        end
                    end

                    local joints = container:GetAttribute("Joints")
                    if not joints then continue end
                    local parts = {}
                    for _, name in ipairs(joints) do
                        parts[name] = player.Character:FindFirstChild(name)
                    end

                    local color = Color3.fromHSV(hue, 1, 1)
                    local function Connect(a, b)
                        if not a or not b then return end
                        local posA, onA = Camera:WorldToScreenPoint(a.Position)
                        local posB, onB = Camera:WorldToScreenPoint(b.Position)
                        if onA and onB then
                            local line = Instance.new("Frame")
                            line.Name = "SkeletonLine"
                            line.Size = UDim2.new(0, 1, 0, 1)
                            line.BackgroundColor3 = color
                            line.BackgroundTransparency = 0.5
                            line.BorderSizePixel = 0
                            line.ZIndex = 4
                            line.Parent = container
                            local center = (posA + posB) / 2
                            local diff = posB - posA
                            local dist = diff.Magnitude
                            local angle = math.atan2(diff.Y, diff.X)
                            line.Size = UDim2.new(0, dist, 0, 2)
                            line.Position = UDim2.new(0, center.X, 0, center.Y)
                            line.Rotation = math.deg(angle)
                            line.AnchorPoint = Vector2.new(0.5, 0.5)
                        end
                    end

                    Connect(parts["Head"], parts["UpperTorso"])
                    Connect(parts["UpperTorso"], parts["LowerTorso"])
                    Connect(parts["UpperTorso"], parts["LeftUpperArm"])
                    Connect(parts["UpperTorso"], parts["RightUpperArm"])
                    Connect(parts["LeftUpperArm"], parts["LeftLowerArm"])
                    Connect(parts["RightUpperArm"], parts["RightLowerArm"])
                    Connect(parts["LowerTorso"], parts["LeftUpperLeg"])
                    Connect(parts["LowerTorso"], parts["RightUpperLeg"])
                    Connect(parts["LeftUpperLeg"], parts["LeftLowerLeg"])
                    Connect(parts["RightUpperLeg"], parts["RightLowerLeg"])
                end
            end
        end
    end

    -- ==============================================
    -- ATUALIZAÇÃO PRINCIPAL
    -- ==============================================
    RunService.RenderStepped:Connect(function()
        -- FOV Circle
        FovCircle.Visible = Menu.AimFov
        if Menu.AimFov then
            local r = Menu.AimFovRadius
            FovCircle.Size = UDim2.new(0, r * 2, 0, r * 2)
            FovCircle.Position = UDim2.new(0.5, -r, 0.5, -r)
        end

        hue = (hue + 0.005) % 1
        local rgb = Color3.fromHSV(hue, 1, 1)

        -- ESP Nome+Dist
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= Player then
                if Menu.Esp and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                    if not espData[player] then CreateESP(player) end
                    local data = espData[player]
                    if data then
                        if data.Name then data.Name.TextColor3 = rgb end
                        if data.Dist and Player.Character then
                            local root = Player.Character:FindFirstChild("HumanoidRootPart")
                            local targetRoot = player.Character:FindFirstChild("HumanoidRootPart")
                            if root and targetRoot then
                                local dist = (root.Position - targetRoot.Position).Magnitude
                                data.Dist.Text = string.format("%.1fm", dist)
                            end
                        end
                    end
                else
                    if espData[player] then
                        if espData[player].Bill then espData[player].Bill:Destroy() end
                        espData[player] = nil
                    end
                end
            end
        end

        -- ESP Esqueleto
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= Player then
                if Menu.Skeleton and player.Character then
                    if not player.Character:FindFirstChild("SkeletonContainer") then
                        CreateSkeleton(player)
                    end
                    local container = player.Character:FindFirstChild("SkeletonContainer")
                    if container then
                        for _, child in pairs(container:GetChildren()) do
                            if child:IsA("BillboardGui") then
                                local frame = child:FindFirstChildOfClass("Frame")
                                if frame then frame.BackgroundColor3 = rgb end
                            end
                        end
                    end
                else
                    local container = player.Character and player.Character:FindFirstChild("SkeletonContainer")
                    if container then container:Destroy() end
                end
            end
        end

        UpdateSkeletonLines()
    end)

    -- ==============================================
    -- DETECTA NOVOS JOGADORES
    -- ==============================================
    Players.PlayerAdded:Connect(function(player)
        player.CharacterAdded:Connect(function()
            task.wait(0.5)
            if Menu.Esp then CreateESP(player) end
            if Menu.Skeleton then CreateSkeleton(player) end
        end)
    end)

    -- ==============================================
    -- INFINITE JUMP
    -- ==============================================
    UserInputService.JumpRequest:Connect(function()
        if Menu.InfiniteJump then
            local char = Player.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum and hum:GetState() ~= Enum.HumanoidStateType.Jumping then
                    hum:ChangeState(Enum.HumanoidStateType.Jumping)
                end
            end
        end
    end)

    print("✅ TOURO MOD MENU carregado!")
    Notify("TOURO MOD MENU carregado! Clique em ⚙️", Color3.fromRGB(0, 255, 100))
end
