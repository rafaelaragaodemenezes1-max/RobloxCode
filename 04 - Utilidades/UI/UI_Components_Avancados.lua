--[[
    Componentes de UI Avançados
    Autor: [Seu Nome]
    Data: [Data]
    Versão: 2.0
    Descrição: Biblioteca de componentes de UI reutilizáveis e avançados
    Dependências: TweenService, Players
--]]

-- Services
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

-- Configurações
local CONFIG = {
    ANIMATION_DURATION = 0.3,
    HOVER_SCALE = 1.05,
    CLICK_SCALE = 0.95,
    DEFAULT_COLORS = {
        PRIMARY = Color3.new(0.2, 0.6, 1),
        SECONDARY = Color3.new(0.8, 0.8, 0.8),
        SUCCESS = Color3.new(0.2, 0.8, 0.2),
        WARNING = Color3.new(1, 0.6, 0.2),
        ERROR = Color3.new(1, 0.2, 0.2)
    }
}

-- Variáveis globais
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Função para criar botão avançado
local function createAdvancedButton(parent, text, callback, options)
    options = options or {}
    
    local button = Instance.new("TextButton")
    button.Name = "AdvancedButton"
    button.Size = options.size or UDim2.new(0, 120, 0, 40)
    button.Position = options.position or UDim2.new(0, 0, 0, 0)
    button.BackgroundColor3 = options.color or CONFIG.DEFAULT_COLORS.PRIMARY
    button.Text = text
    button.TextColor3 = options.textColor or Color3.new(1, 1, 1)
    button.TextScaled = true
    button.Font = options.font or Enum.Font.GothamBold
    button.Parent = parent
    
    -- Cantos arredondados
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, options.cornerRadius or 8)
    corner.Parent = button
    
    -- Sombra
    local shadow = Instance.new("Frame")
    shadow.Name = "Shadow"
    shadow.Size = UDim2.new(1, 4, 1, 4)
    shadow.Position = UDim2.new(0, -2, 0, -2)
    shadow.BackgroundColor3 = Color3.new(0, 0, 0)
    shadow.BackgroundTransparency = 0.7
    shadow.ZIndex = button.ZIndex - 1
    shadow.Parent = parent
    
    -- Cantos arredondados para sombra
    local shadowCorner = Instance.new("UICorner")
    shadowCorner.CornerRadius = UDim.new(0, options.cornerRadius or 8)
    shadowCorner.Parent = shadow
    
    -- Efeitos de hover
    button.MouseEnter:Connect(function()
        local hoverTween = TweenService:Create(
            button,
            TweenInfo.new(CONFIG.ANIMATION_DURATION, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            {
                Size = button.Size * CONFIG.HOVER_SCALE,
                BackgroundColor3 = button.BackgroundColor3:Lerp(Color3.new(1, 1, 1), 0.2)
            }
        )
        hoverTween:Play()
    end)
    
    button.MouseLeave:Connect(function()
        local leaveTween = TweenService:Create(
            button,
            TweenInfo.new(CONFIG.ANIMATION_DURATION, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            {
                Size = options.size or UDim2.new(0, 120, 0, 40),
                BackgroundColor3 = options.color or CONFIG.DEFAULT_COLORS.PRIMARY
            }
        )
        leaveTween:Play()
    end)
    
    -- Efeito de clique
    button.MouseButton1Down:Connect(function()
        local clickTween = TweenService:Create(
            button,
            TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            {Size = button.Size * CONFIG.CLICK_SCALE}
        )
        clickTween:Play()
    end)
    
    button.MouseButton1Up:Connect(function()
        local releaseTween = TweenService:Create(
            button,
            TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            {Size = button.Size / CONFIG.CLICK_SCALE}
        )
        releaseTween:Play()
    end)
    
    -- Conectar callback
    button.MouseButton1Click:Connect(callback)
    
    return button
end

-- Função para criar card
local function createCard(parent, title, content, options)
    options = options or {}
    
    local card = Instance.new("Frame")
    card.Name = "Card"
    card.Size = options.size or UDim2.new(0, 200, 0, 150)
    card.Position = options.position or UDim2.new(0, 0, 0, 0)
    card.BackgroundColor3 = options.backgroundColor or Color3.new(0.15, 0.15, 0.15)
    card.BorderSizePixel = 0
    card.Parent = parent
    
    -- Cantos arredondados
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, options.cornerRadius or 12)
    corner.Parent = card
    
    -- Sombra
    local shadow = Instance.new("Frame")
    shadow.Name = "Shadow"
    shadow.Size = UDim2.new(1, 6, 1, 6)
    shadow.Position = UDim2.new(0, -3, 0, -3)
    shadow.BackgroundColor3 = Color3.new(0, 0, 0)
    shadow.BackgroundTransparency = 0.8
    shadow.ZIndex = card.ZIndex - 1
    shadow.Parent = parent
    
    -- Cantos arredondados para sombra
    local shadowCorner = Instance.new("UICorner")
    shadowCorner.CornerRadius = UDim.new(0, options.cornerRadius or 12)
    shadowCorner.Parent = shadow
    
    -- Título
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "Title"
    titleLabel.Size = UDim2.new(1, -20, 0, 30)
    titleLabel.Position = UDim2.new(0, 10, 0, 10)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = title
    titleLabel.TextColor3 = options.titleColor or Color3.new(1, 1, 1)
    titleLabel.TextScaled = true
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.Parent = card
    
    -- Conteúdo
    local contentLabel = Instance.new("TextLabel")
    contentLabel.Name = "Content"
    contentLabel.Size = UDim2.new(1, -20, 1, -50)
    contentLabel.Position = UDim2.new(0, 10, 0, 40)
    contentLabel.BackgroundTransparency = 1
    contentLabel.Text = content
    contentLabel.TextColor3 = options.contentColor or Color3.new(0.8, 0.8, 0.8)
    contentLabel.TextScaled = true
    contentLabel.TextXAlignment = Enum.TextXAlignment.Left
    contentLabel.TextYAlignment = Enum.TextYAlignment.Top
    contentLabel.Font = Enum.Font.Gotham
    contentLabel.Parent = card
    
    return card
end

-- Função para criar modal
local function createModal(parent, title, content, options)
    options = options or {}
    
    local modal = Instance.new("Frame")
    modal.Name = "Modal"
    modal.Size = UDim2.new(1, 0, 1, 0)
    modal.Position = UDim2.new(0, 0, 0, 0)
    modal.BackgroundColor3 = Color3.new(0, 0, 0)
    modal.BackgroundTransparency = 0.5
    modal.BorderSizePixel = 0
    modal.Parent = parent
    
    -- Conteúdo do modal
    local modalContent = Instance.new("Frame")
    modalContent.Name = "ModalContent"
    modalContent.Size = options.size or UDim2.new(0, 400, 0, 300)
    modalContent.Position = UDim2.new(0.5, -200, 0.5, -150)
    modalContent.BackgroundColor3 = Color3.new(0.1, 0.1, 0.1)
    modalContent.BorderSizePixel = 0
    modalContent.Parent = modal
    
    -- Cantos arredondados
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 15)
    corner.Parent = modalContent
    
    -- Título
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "Title"
    titleLabel.Size = UDim2.new(1, 0, 0, 50)
    titleLabel.Position = UDim2.new(0, 0, 0, 0)
    titleLabel.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
    titleLabel.Text = title
    titleLabel.TextColor3 = Color3.new(1, 1, 1)
    titleLabel.TextScaled = true
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.Parent = modalContent
    
    -- Cantos arredondados para título
    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 15)
    titleCorner.Parent = titleLabel
    
    -- Conteúdo
    local contentLabel = Instance.new("TextLabel")
    contentLabel.Name = "Content"
    contentLabel.Size = UDim2.new(1, -20, 1, -100)
    contentLabel.Position = UDim2.new(0, 10, 0, 60)
    contentLabel.BackgroundTransparency = 1
    contentLabel.Text = content
    contentLabel.TextColor3 = Color3.new(1, 1, 1)
    contentLabel.TextScaled = true
    contentLabel.TextXAlignment = Enum.TextXAlignment.Left
    contentLabel.TextYAlignment = Enum.TextYAlignment.Top
    contentLabel.Font = Enum.Font.Gotham
    contentLabel.Parent = modalContent
    
    -- Botão de fechar
    local closeButton = createAdvancedButton(
        modalContent,
        "Fechar",
        function()
            modal:Destroy()
        end,
        {
            size = UDim2.new(0, 100, 0, 30),
            position = UDim2.new(1, -110, 1, -40),
            color = CONFIG.DEFAULT_COLORS.ERROR
        }
    )
    
    return modal
end

-- Função para criar slider
local function createSlider(parent, min, max, value, callback, options)
    options = options or {}
    
    local slider = Instance.new("Frame")
    slider.Name = "Slider"
    slider.Size = options.size or UDim2.new(0, 200, 0, 30)
    slider.Position = options.position or UDim2.new(0, 0, 0, 0)
    slider.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
    slider.BorderSizePixel = 0
    slider.Parent = parent
    
    -- Cantos arredondados
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 15)
    corner.Parent = slider
    
    -- Barra de progresso
    local progressBar = Instance.new("Frame")
    progressBar.Name = "ProgressBar"
    progressBar.Size = UDim2.new(0, 0, 1, 0)
    progressBar.Position = UDim2.new(0, 0, 0, 0)
    progressBar.BackgroundColor3 = options.color or CONFIG.DEFAULT_COLORS.PRIMARY
    progressBar.BorderSizePixel = 0
    progressBar.Parent = slider
    
    -- Cantos arredondados para barra
    local progressCorner = Instance.new("UICorner")
    progressCorner.CornerRadius = UDim.new(0, 15)
    progressCorner.Parent = progressBar
    
    -- Handle do slider
    local handle = Instance.new("Frame")
    handle.Name = "Handle"
    handle.Size = UDim2.new(0, 20, 1, 0)
    handle.Position = UDim2.new(0, 0, 0, 0)
    handle.BackgroundColor3 = Color3.new(1, 1, 1)
    handle.BorderSizePixel = 0
    handle.Parent = slider
    
    -- Cantos arredondados para handle
    local handleCorner = Instance.new("UICorner")
    handleCorner.CornerRadius = UDim.new(0, 10)
    handleCorner.Parent = handle
    
    -- Valor atual
    local valueLabel = Instance.new("TextLabel")
    valueLabel.Name = "ValueLabel"
    valueLabel.Size = UDim2.new(1, 0, 1, 0)
    valueLabel.Position = UDim2.new(0, 0, 0, 0)
    valueLabel.BackgroundTransparency = 1
    valueLabel.Text = tostring(value)
    valueLabel.TextColor3 = Color3.new(1, 1, 1)
    valueLabel.TextScaled = true
    valueLabel.Font = Enum.Font.GothamBold
    valueLabel.Parent = slider
    
    -- Atualizar posição inicial
    local progress = (value - min) / (max - min)
    progressBar.Size = UDim2.new(progress, 0, 1, 0)
    handle.Position = UDim2.new(progress, -10, 0, 0)
    
    -- Conectar eventos de input
    local isDragging = false
    
    local function updateSlider(input)
        if not isDragging then return end
        
        local relativeX = input.Position.X - slider.AbsolutePosition.X
        local progress = math.clamp(relativeX / slider.AbsoluteSize.X, 0, 1)
        local newValue = math.floor(min + progress * (max - min))
        
        -- Atualizar visual
        progressBar.Size = UDim2.new(progress, 0, 1, 0)
        handle.Position = UDim2.new(progress, -10, 0, 0)
        valueLabel.Text = tostring(newValue)
        
        -- Chamar callback
        if callback then
            callback(newValue)
        end
    end
    
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            isDragging = true
        end
    end)
    
    handle.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            isDragging = false
        end
    end)
    
    UserInputService.InputChanged:Connect(updateSlider)
    
    return slider
end

-- Função para criar notificação
local function createNotification(text, type, duration)
    type = type or "info"
    duration = duration or 3
    
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "Notification"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = playerGui
    
    local notification = Instance.new("Frame")
    notification.Name = "Notification"
    notification.Size = UDim2.new(0, 300, 0, 60)
    notification.Position = UDim2.new(1, -320, 0, 20)
    notification.BackgroundColor3 = CONFIG.DEFAULT_COLORS[type:upper()] or CONFIG.DEFAULT_COLORS.PRIMARY
    notification.BorderSizePixel = 0
    notification.Parent = screenGui
    
    -- Cantos arredondados
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = notification
    
    -- Texto
    local textLabel = Instance.new("TextLabel")
    textLabel.Name = "Text"
    textLabel.Size = UDim2.new(1, -20, 1, 0)
    textLabel.Position = UDim2.new(0, 10, 0, 0)
    textLabel.BackgroundTransparency = 1
    textLabel.Text = text
    textLabel.TextColor3 = Color3.new(1, 1, 1)
    textLabel.TextScaled = true
    textLabel.TextXAlignment = Enum.TextXAlignment.Left
    textLabel.Font = Enum.Font.Gotham
    textLabel.Parent = notification
    
    -- Animação de entrada
    local slideIn = TweenService:Create(
        notification,
        TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
        {Position = UDim2.new(1, -320, 0, 20)}
    )
    slideIn:Play()
    
    -- Remover após duração
    wait(duration)
    
    -- Animação de saída
    local slideOut = TweenService:Create(
        notification,
        TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.In),
        {Position = UDim2.new(1, 0, 0, 20)}
    )
    slideOut:Play()
    
    slideOut.Completed:Connect(function()
        screenGui:Destroy()
    end)
    
    return notification
end

-- Função para criar loading spinner
local function createLoadingSpinner(parent, size)
    size = size or 50
    
    local spinner = Instance.new("Frame")
    spinner.Name = "LoadingSpinner"
    spinner.Size = UDim2.new(0, size, 0, size)
    spinner.Position = UDim2.new(0.5, -size/2, 0.5, -size/2)
    spinner.BackgroundTransparency = 1
    spinner.Parent = parent
    
    -- Criar círculo
    local circle = Instance.new("Frame")
    circle.Name = "Circle"
    circle.Size = UDim2.new(1, 0, 1, 0)
    circle.BackgroundColor3 = Color3.new(1, 1, 1)
    circle.BorderSizePixel = 0
    circle.Parent = spinner
    
    -- Cantos arredondados para círculo
    local circleCorner = Instance.new("UICorner")
    circleCorner.CornerRadius = UDim.new(0.5, 0)
    circleCorner.Parent = circle
    
    -- Animação de rotação
    local rotationConnection
    rotationConnection = RunService.Heartbeat:Connect(function()
        circle.Rotation = circle.Rotation + 5
    end)
    
    -- Função para parar spinner
    function spinner:Stop()
        rotationConnection:Disconnect()
        spinner:Destroy()
    end
    
    return spinner
end

-- Expor funções para uso externo
_G.UIComponents = {
    createAdvancedButton = createAdvancedButton,
    createCard = createCard,
    createModal = createModal,
    createSlider = createSlider,
    createNotification = createNotification,
    createLoadingSpinner = createLoadingSpinner
}

print("✅ Componentes de UI Avançados carregados com sucesso!")









