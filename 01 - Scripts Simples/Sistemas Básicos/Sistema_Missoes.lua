-- SISTEMA DE MISSOES FUNCIONAL - SEM ERROS
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

local currentMission = 1
local missionCompleted = false
local distanceWalked = 0
local jumpCount = 0
local lastPosition = Vector3.new(0, 0, 0)
local jumpConnection = nil
local isJumping = false
local lastJumpTime = 0

local missions = {
    {
        title = "Aprenda a Andar",
        description = "Ande 20 blocos de distancia",
        target = 20,
        type = "walk"
    },
    {
        title = "Aprenda a Pular",
        description = "Pule 5 vezes",
        target = 5,
        type = "jump"
    },
    {
        title = "Missao Final",
        description = "Ande 30 blocos e pule 3 vezes",
        target = {walk = 30, jump = 3},
        type = "both"
    }
}

local function createGUI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "MissionGUI"
    screenGui.Parent = player.PlayerGui
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 400, 0, 200)
    frame.Position = UDim2.new(0, 20, 0, 20)
    frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    frame.BackgroundTransparency = 0.3
    frame.BorderSizePixel = 0
    frame.Parent = screenGui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = frame
    
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, 0, 0, 40)
    titleLabel.Position = UDim2.new(0, 0, 0, 0)
    titleLabel.BackgroundColor3 = Color3.fromRGB(0, 100, 200)
    titleLabel.BorderSizePixel = 0
    titleLabel.Text = "MISSAO ATIVA"
    titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleLabel.TextScaled = true
    titleLabel.Font = Enum.Font.SourceSansBold
    titleLabel.Parent = frame
    
    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 10)
    titleCorner.Parent = titleLabel
    
    local missionTitle = Instance.new("TextLabel")
    missionTitle.Size = UDim2.new(1, -20, 0, 30)
    missionTitle.Position = UDim2.new(0, 10, 0, 50)
    missionTitle.BackgroundTransparency = 1
    missionTitle.Text = missions[currentMission].title
    missionTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
    missionTitle.TextScaled = true
    missionTitle.Font = Enum.Font.SourceSansBold
    missionTitle.Parent = frame
    
    local missionDesc = Instance.new("TextLabel")
    missionDesc.Size = UDim2.new(1, -20, 0, 40)
    missionDesc.Position = UDim2.new(0, 10, 0, 80)
    missionDesc.BackgroundTransparency = 1
    missionDesc.Text = missions[currentMission].description
    missionDesc.TextColor3 = Color3.fromRGB(200, 200, 200)
    missionDesc.TextScaled = true
    missionDesc.Font = Enum.Font.SourceSans
    missionDesc.Parent = frame
    
    local progressLabel = Instance.new("TextLabel")
    progressLabel.Size = UDim2.new(1, -20, 0, 30)
    progressLabel.Position = UDim2.new(0, 10, 0, 130)
    progressLabel.BackgroundTransparency = 1
    progressLabel.Text = "Progresso: 0/0"
    progressLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
    progressLabel.TextScaled = true
    progressLabel.Font = Enum.Font.SourceSans
    progressLabel.Parent = frame
    
    local completeLabel = Instance.new("TextLabel")
    completeLabel.Size = UDim2.new(1, -20, 0, 30)
    completeLabel.Position = UDim2.new(0, 10, 0, 160)
    completeLabel.BackgroundTransparency = 1
    completeLabel.Text = ""
    completeLabel.TextColor3 = Color3.fromRGB(255, 255, 0)
    completeLabel.TextScaled = true
    completeLabel.Font = Enum.Font.SourceSansBold
    completeLabel.Parent = frame
    
    return missionTitle, missionDesc, progressLabel, completeLabel
end

local function updateGUI(missionTitle, missionDesc, progressLabel, completeLabel)
    local mission = missions[currentMission]
    missionTitle.Text = mission.title
    missionDesc.Text = mission.description
    
    if mission.type == "walk" then
        progressLabel.Text = "Distancia: " .. math.floor(distanceWalked) .. "/" .. mission.target .. " blocos"
    elseif mission.type == "jump" then
        progressLabel.Text = "Pulos: " .. jumpCount .. "/" .. mission.target
    elseif mission.type == "both" then
        progressLabel.Text = "Andar: " .. math.floor(distanceWalked) .. "/" .. mission.target.walk .. " | Pular: " .. jumpCount .. "/" .. mission.target.jump
    end
    
    if missionCompleted and currentMission == #missions then
        completeLabel.Text = "TODAS AS MISSOES CONCLUIDAS!"
    elseif missionCompleted then
        completeLabel.Text = "Avançando para proxima missao..."
    end
end

local function checkComplete()
    local mission = missions[currentMission]
    
    if mission.type == "walk" then
        return distanceWalked >= mission.target
    elseif mission.type == "jump" then
        return jumpCount >= mission.target
    elseif mission.type == "both" then
        return distanceWalked >= mission.target.walk and jumpCount >= mission.target.jump
    end
    
    return false
end

local function nextMission()
    if currentMission < #missions then
        currentMission = currentMission + 1
        missionCompleted = false
        distanceWalked = 0
        jumpCount = 0
        print("Nova missao: " .. missions[currentMission].title)
    else
        print("Todas as missoes concluidas!")
        missionCompleted = true
    end
end

local function onJump()
    local currentTime = tick()
    
    if missionCompleted then return end
    
    local mission = missions[currentMission]
    if mission.type == "both" and jumpCount >= mission.target.jump then
        return
    end
    
    if currentTime - lastJumpTime < 0.5 then
        return
    end
    
    jumpCount = jumpCount + 1
    lastJumpTime = currentTime
    isJumping = true
    
    print("Pulo detectado! Total: " .. jumpCount .. " | Missao: " .. currentMission)
    
    spawn(function()
        wait(1)
        isJumping = false
    end)
end

local function updateDistance(character)
    if not character or not character.Parent or not character:FindFirstChild("HumanoidRootPart") then return end
    
    local humanoid = character:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    if missionCompleted then return end
    
    local mission = missions[currentMission]
    if mission.type == "both" and distanceWalked >= mission.target.walk then
        return
    end
    
    if mission.type == "both" and jumpCount >= mission.target.jump then
        return
    end
    
    local currentPos = character.HumanoidRootPart.Position
    local horizontalDistance = Vector3.new(currentPos.X - lastPosition.X, 0, currentPos.Z - lastPosition.Z).Magnitude
    
    if horizontalDistance > 0.1 then
        if mission.type == "walk" or mission.type == "both" then
            distanceWalked = distanceWalked + horizontalDistance
            lastPosition = currentPos
            print("Distancia atualizada: " .. math.floor(distanceWalked) .. " | Missao: " .. currentMission)
        elseif not (isJumping or humanoid.Jump or humanoid.FloorMaterial == Enum.Material.Air) then
            distanceWalked = distanceWalked + horizontalDistance
            lastPosition = currentPos
            print("Distancia atualizada: " .. math.floor(distanceWalked) .. " | Missao: " .. currentMission)
        end
    end
end

local function init(character)
    if not character then return end
    
    print("Sistema de missoes iniciado!")
    
    if jumpConnection then
        jumpConnection:Disconnect()
        jumpConnection = nil
    end
    
    isJumping = false
    lastJumpTime = 0
    
    local missionTitle, missionDesc, progressLabel, completeLabel = createGUI()
    
    local humanoid = character:WaitForChild("Humanoid")
    
    if not jumpConnection then
        jumpConnection = humanoid.Jumping:Connect(onJump)
        print("Conexao de pulo criada!")
    end
    
    if character and character:FindFirstChild("HumanoidRootPart") then
        lastPosition = character.HumanoidRootPart.Position
    end
    
    local connection
    connection = RunService.Heartbeat:Connect(function()
        if character and character.Parent then
            updateDistance(character)
            updateGUI(missionTitle, missionDesc, progressLabel, completeLabel)
            
            if checkComplete() and not missionCompleted then
                missionCompleted = true
                print("Missao " .. currentMission .. " concluida!")
                
                spawn(function()
                    wait(2)
                    nextMission()
                end)
            end
        end
    end)
    
    print("Missao atual: " .. missions[currentMission].title)
end

if player.Character then
    init(player.Character)
else
    player.CharacterAdded:Connect(init)
end

print("Sistema de missoes carregado!")





