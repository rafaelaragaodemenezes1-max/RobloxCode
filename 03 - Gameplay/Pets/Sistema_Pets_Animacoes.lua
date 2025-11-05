--[[
    Sistema de Pets com Animações
    Autor: [Seu Nome]
    Data: [Data]
    Versão: 2.0
    Descrição: Sistema completo de pets que seguem o jogador com animações de movimento
    Dependências: Players, TweenService, RunService
--]]

-- Services
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

-- Configurações
local CONFIG = {
    PET_FOLLOW_DISTANCE = 5, -- Distância para seguir o jogador
    PET_SPEED = 16, -- Velocidade do pet
    PET_ANIMATION_SPEED = 1, -- Velocidade das animações
    PET_JUMP_HEIGHT = 10, -- Altura do pulo
    PET_SOUND_ID = "rbxasset://sounds/button.wav",
    PET_TYPES = {
        DOG = {
            name = "Cachorro",
            model = "Dog",
            color = Color3.new(0.8, 0.4, 0.2),
            size = Vector3.new(2, 2, 3)
        },
        CAT = {
            name = "Gato",
            model = "Cat",
            color = Color3.new(0.6, 0.6, 0.6),
            size = Vector3.new(1.5, 1.5, 2)
        },
        BIRD = {
            name = "Pássaro",
            model = "Bird",
            color = Color3.new(0.2, 0.8, 0.2),
            size = Vector3.new(1, 1, 1.5)
        }
    }
}

-- Variáveis globais
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local playerPets = {}
local petSounds = {}

-- Função para criar sons
local function createSounds()
    petSounds.follow = Instance.new("Sound")
    petSounds.follow.SoundId = CONFIG.PET_SOUND_ID
    petSounds.follow.Volume = 0.3
    petSounds.follow.Parent = SoundService
    
    petSounds.jump = Instance.new("Sound")
    petSounds.jump.SoundId = "rbxasset://sounds/impact_water.wav"
    petSounds.jump.Volume = 0.2
    petSounds.jump.Parent = SoundService
end

-- Função para criar pet
local function createPet(petType, position)
    local petData = CONFIG.PET_TYPES[petType]
    if not petData then return nil end
    
    local pet = Instance.new("Model")
    pet.Name = petData.name
    pet.Parent = workspace
    
    -- Corpo do pet
    local body = Instance.new("Part")
    body.Name = "Body"
    body.Size = petData.size
    body.Position = position
    body.Material = Enum.Material.Neon
    body.Color = petData.color
    body.CanCollide = false
    body.Anchored = false
    body.Parent = pet
    
    -- Humanoid para animações
    local humanoid = Instance.new("Humanoid")
    humanoid.MaxHealth = 100
    humanoid.Health = 100
    humanoid.WalkSpeed = CONFIG.PET_SPEED
    humanoid.JumpPower = CONFIG.PET_JUMP_HEIGHT
    humanoid.Parent = pet
    
    -- RootPart
    local rootPart = Instance.new("Part")
    rootPart.Name = "HumanoidRootPart"
    rootPart.Size = Vector3.new(2, 2, 1)
    rootPart.Position = position
    rootPart.Material = Enum.Material.Neon
    rootPart.Color = petData.color
    rootPart.CanCollide = false
    rootPart.Anchored = false
    rootPart.Parent = pet
    
    -- Conectar rootPart ao humanoid
    humanoid.RootPart = rootPart
    
    -- Cabeça do pet
    local head = Instance.new("Part")
    head.Name = "Head"
    head.Size = Vector3.new(1.5, 1.5, 1.5)
    head.Position = position + Vector3.new(0, 1.5, 0)
    head.Material = Enum.Material.Neon
    head.Color = petData.color
    head.CanCollide = false
    head.Anchored = false
    head.Parent = pet
    
    -- Orelhas (para cachorro)
    if petType == "DOG" then
        local leftEar = Instance.new("Part")
        leftEar.Name = "LeftEar"
        leftEar.Size = Vector3.new(0.3, 0.8, 0.3)
        leftEar.Position = head.Position + Vector3.new(-0.4, 0.5, 0)
        leftEar.Material = Enum.Material.Neon
        leftEar.Color = petData.color
        leftEar.CanCollide = false
        leftEar.Anchored = false
        leftEar.Parent = pet
        
        local rightEar = Instance.new("Part")
        rightEar.Name = "RightEar"
        rightEar.Size = Vector3.new(0.3, 0.8, 0.3)
        rightEar.Position = head.Position + Vector3.new(0.4, 0.5, 0)
        rightEar.Material = Enum.Material.Neon
        rightEar.Color = petData.color
        rightEar.CanCollide = false
        rightEar.Anchored = false
        rightEar.Parent = pet
    end
    
    -- Olhos
    local leftEye = Instance.new("Part")
    leftEye.Name = "LeftEye"
    leftEye.Size = Vector3.new(0.2, 0.2, 0.2)
    leftEye.Position = head.Position + Vector3.new(-0.3, 0.2, 0.6)
    leftEye.Material = Enum.Material.Neon
    leftEye.Color = Color3.new(1, 1, 1)
    leftEye.CanCollide = false
    leftEye.Anchored = false
    leftEye.Parent = pet
    
    local rightEye = Instance.new("Part")
    rightEye.Name = "RightEye"
    rightEye.Size = Vector3.new(0.2, 0.2, 0.2)
    rightEye.Position = head.Position + Vector3.new(0.3, 0.2, 0.6)
    rightEye.Material = Enum.Material.Neon
    rightEye.Color = Color3.new(1, 1, 1)
    rightEye.CanCollide = false
    rightEye.Anchored = false
    rightEye.Parent = pet
    
    -- Nariz
    local nose = Instance.new("Part")
    nose.Name = "Nose"
    nose.Size = Vector3.new(0.1, 0.1, 0.1)
    nose.Position = head.Position + Vector3.new(0, -0.1, 0.7)
    nose.Material = Enum.Material.Neon
    nose.Color = Color3.new(0, 0, 0)
    nose.CanCollide = false
    nose.Anchored = false
    nose.Parent = pet
    
    -- Patas
    local leftFrontPaw = Instance.new("Part")
    leftFrontPaw.Name = "LeftFrontPaw"
    leftFrontPaw.Size = Vector3.new(0.5, 0.5, 0.5)
    leftFrontPaw.Position = body.Position + Vector3.new(-0.8, -0.8, 0.8)
    leftFrontPaw.Material = Enum.Material.Neon
    leftFrontPaw.Color = petData.color
    leftFrontPaw.CanCollide = false
    leftFrontPaw.Anchored = false
    leftFrontPaw.Parent = pet
    
    local rightFrontPaw = Instance.new("Part")
    rightFrontPaw.Name = "RightFrontPaw"
    rightFrontPaw.Size = Vector3.new(0.5, 0.5, 0.5)
    rightFrontPaw.Position = body.Position + Vector3.new(0.8, -0.8, 0.8)
    rightFrontPaw.Material = Enum.Material.Neon
    rightFrontPaw.Color = petData.color
    rightFrontPaw.CanCollide = false
    rightFrontPaw.Anchored = false
    rightFrontPaw.Parent = pet
    
    local leftBackPaw = Instance.new("Part")
    leftBackPaw.Name = "LeftBackPaw"
    leftBackPaw.Size = Vector3.new(0.5, 0.5, 0.5)
    leftBackPaw.Position = body.Position + Vector3.new(-0.8, -0.8, -0.8)
    leftBackPaw.Material = Enum.Material.Neon
    leftBackPaw.Color = petData.color
    leftBackPaw.CanCollide = false
    leftBackPaw.Anchored = false
    leftBackPaw.Parent = pet
    
    local rightBackPaw = Instance.new("Part")
    rightBackPaw.Name = "RightBackPaw"
    rightBackPaw.Size = Vector3.new(0.5, 0.5, 0.5)
    rightBackPaw.Position = body.Position + Vector3.new(0.8, -0.8, -0.8)
    rightBackPaw.Material = Enum.Material.Neon
    rightBackPaw.Color = petData.color
    rightBackPaw.CanCollide = false
    rightBackPaw.Anchored = false
    rightBackPaw.Parent = pet
    
    -- Cauda
    local tail = Instance.new("Part")
    tail.Name = "Tail"
    tail.Size = Vector3.new(0.3, 0.3, 1.5)
    tail.Position = body.Position + Vector3.new(0, 0, -1.5)
    tail.Material = Enum.Material.Neon
    tail.Color = petData.color
    tail.CanCollide = false
    tail.Anchored = false
    tail.Parent = pet
    
    -- Efeito de brilho
    local pointLight = Instance.new("PointLight")
    pointLight.Color = petData.color
    pointLight.Brightness = 1
    pointLight.Range = 10
    pointLight.Parent = body
    
    -- Adicionar ao inventário de pets do jogador
    table.insert(playerPets, pet)
    
    return pet
end

-- Função para fazer pet seguir o jogador
local function makePetFollow(pet, targetPlayer)
    if not pet or not targetPlayer or not targetPlayer.Character then return end
    
    local humanoid = pet:FindFirstChild("Humanoid")
    local rootPart = pet:FindFirstChild("HumanoidRootPart")
    local targetRootPart = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
    
    if not humanoid or not rootPart or not targetRootPart then return end
    
    local connection
    connection = RunService.Heartbeat:Connect(function()
        if not pet.Parent or not targetPlayer.Character then
            connection:Disconnect()
            return
        end
        
        local distance = (rootPart.Position - targetRootPart.Position).Magnitude
        
        if distance > CONFIG.PET_FOLLOW_DISTANCE then
            -- Mover pet em direção ao jogador
            local direction = (targetRootPart.Position - rootPart.Position).Unit
            humanoid:Move(direction)
            
            -- Animação de andar
            animatePetWalk(pet)
        else
            -- Parar movimento
            humanoid:Move(Vector3.new(0, 0, 0))
            
            -- Animação de idle
            animatePetIdle(pet)
        end
        
        -- Animação da cauda
        animatePetTail(pet)
    end)
end

-- Função para animar pet andando
local function animatePetWalk(pet)
    local body = pet:FindFirstChild("Body")
    if not body then return end
    
    -- Animação de balanço
    local time = tick() * CONFIG.PET_ANIMATION_SPEED
    local sway = math.sin(time * 4) * 0.1
    
    body.CFrame = body.CFrame * CFrame.Angles(0, 0, sway)
end

-- Função para animar pet parado
local function animatePetIdle(pet)
    local body = pet:FindFirstChild("Body")
    if not body then return end
    
    -- Animação de respiração
    local time = tick() * CONFIG.PET_ANIMATION_SPEED * 0.5
    local breathe = math.sin(time) * 0.05
    
    body.CFrame = body.CFrame * CFrame.Angles(0, 0, breathe)
end

-- Função para animar cauda do pet
local function animatePetTail(pet)
    local tail = pet:FindFirstChild("Tail")
    if not tail then return end
    
    local time = tick() * CONFIG.PET_ANIMATION_SPEED * 2
    local wag = math.sin(time) * 0.3
    
    tail.CFrame = tail.CFrame * CFrame.Angles(0, wag, 0)
end

-- Função para fazer pet pular
local function makePetJump(pet)
    local humanoid = pet:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    humanoid.Jump = true
    
    -- Tocar som de pulo
    if petSounds.jump then
        petSounds.jump:Play()
    end
    
    -- Animação de pulo
    local body = pet:FindFirstChild("Body")
    if body then
        local jumpTween = TweenService:Create(
            body,
            TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            {CFrame = body.CFrame * CFrame.new(0, 2, 0)}
        )
        
        local returnTween = TweenService:Create(
            body,
            TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
            {CFrame = body.CFrame * CFrame.new(0, -2, 0)}
        )
        
        jumpTween:Play()
        jumpTween.Completed:Connect(function()
            returnTween:Play()
        end)
    end
end

-- Função para fazer pet rolar
local function makePetRoll(pet)
    local body = pet:FindFirstChild("Body")
    if not body then return end
    
    local rollTween = TweenService:Create(
        body,
        TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {CFrame = body.CFrame * CFrame.Angles(0, 0, math.rad(360))}
    )
    
    rollTween:Play()
end

-- Função para fazer pet sentar
local function makePetSit(pet)
    local body = pet:FindFirstChild("Body")
    if not body then return end
    
    local sitTween = TweenService:Create(
        body,
        TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {CFrame = body.CFrame * CFrame.Angles(math.rad(45), 0, 0)}
    )
    
    sitTween:Play()
end

-- Função para fazer pet deitar
local function makePetLieDown(pet)
    local body = pet:FindFirstChild("Body")
    if not body then return end
    
    local lieTween = TweenService:Create(
        body,
        TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {CFrame = body.CFrame * CFrame.Angles(math.rad(90), 0, 0)}
    )
    
    lieTween:Play()
end

-- Função para criar GUI de pets
local function createPetGUI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "PetGUI"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = playerGui
    
    -- Frame principal
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.new(0, 200, 0, 300)
    mainFrame.Position = UDim2.new(1, -220, 0, 20)
    mainFrame.BackgroundColor3 = Color3.new(0.1, 0.1, 0.1)
    mainFrame.BorderSizePixel = 0
    mainFrame.Parent = screenGui
    
    -- Cantos arredondados
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = mainFrame
    
    -- Título
    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Size = UDim2.new(1, 0, 0, 40)
    title.Position = UDim2.new(0, 0, 0, 0)
    title.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
    title.Text = "🐾 PETS"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextScaled = true
    title.Font = Enum.Font.GothamBold
    title.Parent = mainFrame
    
    -- Cantos arredondados para título
    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 10)
    titleCorner.Parent = title
    
    -- Botão para criar cachorro
    local dogButton = Instance.new("TextButton")
    dogButton.Name = "DogButton"
    dogButton.Size = UDim2.new(1, -20, 0, 30)
    dogButton.Position = UDim2.new(0, 10, 0, 50)
    dogButton.BackgroundColor3 = Color3.new(0.8, 0.4, 0.2)
    dogButton.Text = "🐕 Criar Cachorro"
    dogButton.TextColor3 = Color3.new(1, 1, 1)
    dogButton.TextScaled = true
    dogButton.Font = Enum.Font.GothamBold
    dogButton.Parent = mainFrame
    
    -- Cantos arredondados para botão
    local dogCorner = Instance.new("UICorner")
    dogCorner.CornerRadius = UDim.new(0, 5)
    dogCorner.Parent = dogButton
    
    -- Botão para criar gato
    local catButton = Instance.new("TextButton")
    catButton.Name = "CatButton"
    catButton.Size = UDim2.new(1, -20, 0, 30)
    catButton.Position = UDim2.new(0, 10, 0, 90)
    catButton.BackgroundColor3 = Color3.new(0.6, 0.6, 0.6)
    catButton.Text = "🐱 Criar Gato"
    catButton.TextColor3 = Color3.new(1, 1, 1)
    catButton.TextScaled = true
    catButton.Font = Enum.Font.GothamBold
    catButton.Parent = mainFrame
    
    -- Cantos arredondados para botão
    local catCorner = Instance.new("UICorner")
    catCorner.CornerRadius = UDim.new(0, 5)
    catCorner.Parent = catButton
    
    -- Botão para criar pássaro
    local birdButton = Instance.new("TextButton")
    birdButton.Name = "BirdButton"
    birdButton.Size = UDim2.new(1, -20, 0, 30)
    birdButton.Position = UDim2.new(0, 10, 0, 130)
    birdButton.BackgroundColor3 = Color3.new(0.2, 0.8, 0.2)
    birdButton.Text = "🐦 Criar Pássaro"
    birdButton.TextColor3 = Color3.new(1, 1, 1)
    birdButton.TextScaled = true
    birdButton.Font = Enum.Font.GothamBold
    birdButton.Parent = mainFrame
    
    -- Cantos arredondados para botão
    local birdCorner = Instance.new("UICorner")
    birdCorner.CornerRadius = UDim.new(0, 5)
    birdCorner.Parent = birdButton
    
    -- Botão para fazer pets pular
    local jumpButton = Instance.new("TextButton")
    jumpButton.Name = "JumpButton"
    jumpButton.Size = UDim2.new(1, -20, 0, 30)
    jumpButton.Position = UDim2.new(0, 10, 0, 170)
    jumpButton.BackgroundColor3 = Color3.new(0, 0.5, 0)
    jumpButton.Text = "🦘 Pular"
    jumpButton.TextColor3 = Color3.new(1, 1, 1)
    jumpButton.TextScaled = true
    jumpButton.Font = Enum.Font.GothamBold
    jumpButton.Parent = mainFrame
    
    -- Cantos arredondados para botão
    local jumpCorner = Instance.new("UICorner")
    jumpCorner.CornerRadius = UDim.new(0, 5)
    jumpCorner.Parent = jumpButton
    
    -- Botão para fazer pets rolar
    local rollButton = Instance.new("TextButton")
    rollButton.Name = "RollButton"
    rollButton.Size = UDim2.new(1, -20, 0, 30)
    rollButton.Position = UDim2.new(0, 10, 0, 210)
    rollButton.BackgroundColor3 = Color3.new(0, 0, 0.5)
    rollButton.Text = "🌀 Rolar"
    rollButton.TextColor3 = Color3.new(1, 1, 1)
    rollButton.TextScaled = true
    rollButton.Font = Enum.Font.GothamBold
    rollButton.Parent = mainFrame
    
    -- Cantos arredondados para botão
    local rollCorner = Instance.new("UICorner")
    rollCorner.CornerRadius = UDim.new(0, 5)
    rollCorner.Parent = rollButton
    
    -- Conectar eventos dos botões
    dogButton.MouseButton1Click:Connect(function()
        local pet = createPet("DOG", player.Character.HumanoidRootPart.Position + Vector3.new(5, 0, 0))
        if pet then
            makePetFollow(pet, player)
        end
    end)
    
    catButton.MouseButton1Click:Connect(function()
        local pet = createPet("CAT", player.Character.HumanoidRootPart.Position + Vector3.new(5, 0, 0))
        if pet then
            makePetFollow(pet, player)
        end
    end)
    
    birdButton.MouseButton1Click:Connect(function()
        local pet = createPet("BIRD", player.Character.HumanoidRootPart.Position + Vector3.new(5, 0, 0))
        if pet then
            makePetFollow(pet, player)
        end
    end)
    
    jumpButton.MouseButton1Click:Connect(function()
        for _, pet in pairs(playerPets) do
            makePetJump(pet)
        end
    end)
    
    rollButton.MouseButton1Click:Connect(function()
        for _, pet in pairs(playerPets) do
            makePetRoll(pet)
        end
    end)
    
    return mainFrame
end

-- Função para remover pet
local function removePet(pet)
    if pet and pet.Parent then
        pet:Destroy()
        
        -- Remover da lista
        for i, p in pairs(playerPets) do
            if p == pet then
                table.remove(playerPets, i)
                break
            end
        end
    end
end

-- Função para obter pets do jogador
local function getPlayerPets()
    return playerPets
end

-- Inicialização
local function initialize()
    -- Criar sons
    createSounds()
    
    -- Criar GUI
    createPetGUI()
    
    print("✅ Sistema de Pets carregado com sucesso!")
end

-- Expor funções para uso externo
_G.PetSystem = {
    createPet = createPet,
    makePetFollow = makePetFollow,
    makePetJump = makePetJump,
    makePetRoll = makePetRoll,
    makePetSit = makePetSit,
    makePetLieDown = makePetLieDown,
    removePet = removePet,
    getPlayerPets = getPlayerPets
}

-- Inicializar
initialize()









