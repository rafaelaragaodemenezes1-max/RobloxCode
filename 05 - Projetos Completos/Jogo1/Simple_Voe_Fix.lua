--[[
    CORREÇÃO SIMPLES DO BOTÃO "VOE"
    ===============================
    
    Este script é mais direto e vai funcionar independentemente
    de onde está o painel admin.
    
    INSTRUÇÕES DE USO:
    1. Coloque este script em ServerScriptService
    2. Configure o ADMIN_GROUP_ID
    3. O sistema funcionará automaticamente
]]--

-- Serviços necessários
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

-- ========================================
-- CONFIGURAÇÕES
-- ========================================
local ADMIN_GROUP_ID = 0 -- ID do grupo (substitua pelo ID real)
local ADMIN_RANKS = {255, 254, 253} -- Ranks que podem usar
local FLY_SPEED = 50 -- Velocidade do voo

-- ========================================
-- VARIÁVEIS GLOBAIS
-- ========================================
local flyEnabled = {}
local flyVelocity = {}

-- ========================================
-- FUNÇÕES AUXILIARES
-- ========================================

-- Função para verificar se jogador é admin
local function isPlayerAdmin(player)
    if not player then return false end
    
    local success, result = pcall(function()
        return player:GetRankInGroup(ADMIN_GROUP_ID)
    end)
    
    if not success then return false end
    
    for _, rank in pairs(ADMIN_RANKS) do
        if result >= rank then
            return true
        end
    end
    
    return false
end

-- ========================================
-- SISTEMA DE VOO SIMPLES
-- ========================================

-- Função para ativar voo
local function enableFly(player)
    if not isPlayerAdmin(player) then
        print("❌ " .. player.Name .. " não é admin!")
        return false
    end
    
    if not player.Character or not player.Character:FindFirstChild("Humanoid") then
        print("❌ Character não encontrado para " .. player.Name)
        return false
    end
    
    local humanoid = player.Character:FindFirstChild("Humanoid")
    local rootPart = player.Character:FindFirstChild("HumanoidRootPart")
    
    if not rootPart then 
        print("❌ HumanoidRootPart não encontrado para " .. player.Name)
        return false 
    end
    
    -- Ativa voo
    flyEnabled[player.UserId] = true
    flyVelocity[player.UserId] = Vector3.new(0, 0, 0)
    humanoid.PlatformStand = true
    
    -- Cria BodyVelocity para voo
    local bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.MaxForce = Vector3.new(4000, 4000, 4000)
    bodyVelocity.Velocity = Vector3.new(0, 0, 0)
    bodyVelocity.Parent = rootPart
    
    print("✈️ " .. player.Name .. " ativou o voo!")
    return true
end

-- Função para desativar voo
local function disableFly(player)
    if not flyEnabled[player.UserId] then return end
    
    flyEnabled[player.UserId] = false
    flyVelocity[player.UserId] = nil
    
    if player.Character and player.Character:FindFirstChild("Humanoid") then
        local humanoid = player.Character:FindFirstChild("Humanoid")
        humanoid.PlatformStand = false
        
        -- Remove BodyVelocity
        local bodyVelocity = player.Character:FindFirstChild("BodyVelocity")
        if bodyVelocity then bodyVelocity:Destroy() end
    end
    
    print("✈️ " .. player.Name .. " desativou o voo!")
end

-- Função para alternar voo
local function toggleFly(player)
    if flyEnabled[player.UserId] then
        disableFly(player)
    else
        enableFly(player)
    end
end

-- ========================================
-- SISTEMA DE CONTROLES DE VOO
-- ========================================

-- Função para atualizar voo
local function updateFly(player)
    if not flyEnabled[player.UserId] or not player.Character then
        return
    end
    
    local rootPart = player.Character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return end
    
    local bodyVelocity = rootPart:FindFirstChild("BodyVelocity")
    if not bodyVelocity then return end
    
    local humanoid = player.Character:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    local camera = workspace.CurrentCamera
    local moveDirection = humanoid.MoveDirection
    
    -- Aplica rotação da câmera
    local cameraCFrame = camera.CFrame
    local lookDirection = cameraCFrame.LookVector
    local rightDirection = cameraCFrame.RightVector
    local upDirection = cameraCFrame.UpVector
    
    -- Calcula direção final
    local finalDirection = Vector3.new(0, 0, 0)
    
    -- Movimento para frente/trás
    if moveDirection.Z ~= 0 then
        finalDirection = finalDirection + lookDirection * moveDirection.Z
    end
    
    -- Movimento para esquerda/direita
    if moveDirection.X ~= 0 then
        finalDirection = finalDirection + rightDirection * moveDirection.X
    end
    
    -- Movimento para cima/baixo
    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
        finalDirection = finalDirection + upDirection
    elseif UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
        finalDirection = finalDirection - upDirection
    end
    
    -- Aplica velocidade
    bodyVelocity.Velocity = finalDirection * FLY_SPEED
end

-- ========================================
-- SISTEMA DE DETECÇÃO AUTOMÁTICA
-- ========================================

-- Função para detectar e conectar botão Voe
local function connectVoeButton()
    print("🔍 Procurando botão 'Voe'...")
    
    -- Procura em todos os locais possíveis
    local searchLocations = {
        workspace,
        game:GetService("ReplicatedStorage"),
        game:GetService("ServerStorage")
    }
    
    -- Adiciona PlayerGui de todos os jogadores
    for _, player in pairs(Players:GetPlayers()) do
        local playerGui = player:FindFirstChild("PlayerGui")
        if playerGui then
            table.insert(searchLocations, playerGui)
        end
    end
    
    for _, location in pairs(searchLocations) do
        -- Procura por painel admin
        local adminPanel = location:FindFirstChild("AdminPanel") or 
                          location:FindFirstChild("AdminPanel") or
                          location:FindFirstChild("AdminGui") or
                          location:FindFirstChild("AdminGUI")
        
        if adminPanel then
            print("✅ Painel admin encontrado em: " .. location.Name)
            
            -- Procura pelo botão Voe
            local voeButton = adminPanel:FindFirstChild("Voe") or 
                             adminPanel:FindFirstChild("Fly") or
                             adminPanel:FindFirstChild("FlyButton")
            
            if voeButton then
                print("✅ Botão 'Voe' encontrado!")
                
                if voeButton:IsA("GuiButton") then
                    -- Conecta funcionalidade
                    voeButton.MouseButton1Click:Connect(function()
                        print("🖱️ Botão 'Voe' clicado!")
                        
                        for _, player in pairs(Players:GetPlayers()) do
                            if isPlayerAdmin(player) then
                                print("✅ Admin " .. player.Name .. " ativou voo")
                                toggleFly(player)
                                break
                            end
                        end
                    end)
                    
                    print("✅ Botão 'Voe' configurado com sucesso!")
                    return true
                else
                    print("❌ Botão 'Voe' não é um GuiButton!")
                end
            else
                print("❌ Botão 'Voe' não encontrado no painel!")
            end
        end
    end
    
    print("❌ Botão 'Voe' não encontrado em nenhum local!")
    return false
end

-- ========================================
-- SISTEMA DE COMANDO ALTERNATIVO
-- ========================================

-- Função para criar comando de chat alternativo
local function setupChatCommand()
    print("💬 Criando comando de chat alternativo...")
    
    -- Comando: /fly
    game:GetService("Players").PlayerAdded:Connect(function(player)
        player.Chatted:Connect(function(message)
            if message:lower() == "/fly" then
                if isPlayerAdmin(player) then
                    print("💬 " .. player.Name .. " usou comando /fly")
                    toggleFly(player)
                else
                    print("❌ " .. player.Name .. " tentou usar /fly mas não é admin")
                end
            end
        end)
    end)
    
    print("✅ Comando /fly criado!")
end

-- ========================================
-- SISTEMA DE ATUALIZAÇÃO CONTÍNUA
-- ========================================

-- Função para atualizar voo de todos os jogadores
local function updateAllFlyingPlayers()
    for _, player in pairs(Players:GetPlayers()) do
        if flyEnabled[player.UserId] then
            updateFly(player)
        end
    end
end

-- ========================================
-- EVENTOS
-- ========================================

-- Quando jogador entra
Players.PlayerAdded:Connect(function(player)
    print("👤 Jogador entrou: " .. player.Name)
    
    -- Verifica se é admin
    if isPlayerAdmin(player) then
        print("✅ " .. player.Name .. " é admin!")
    else
        print("❌ " .. player.Name .. " não é admin")
    end
end)

-- Quando jogador sai
Players.PlayerRemoving:Connect(function(player)
    disableFly(player)
    flyEnabled[player.UserId] = nil
    flyVelocity[player.UserId] = nil
end)

-- ========================================
-- INICIALIZAÇÃO
-- ========================================

-- Inicia loop de atualização
RunService.Heartbeat:Connect(updateAllFlyingPlayers)

-- Tenta conectar botão Voe
local function initializeVoeFix()
    print("🔧 Iniciando correção do botão 'Voe'...")
    
    -- Tenta conectar imediatamente
    if connectVoeButton() then
        print("✅ Botão 'Voe' conectado com sucesso!")
    else
        print("⏳ Tentando novamente em 3 segundos...")
        
        -- Tenta novamente após 3 segundos
        wait(3)
        if connectVoeButton() then
            print("✅ Botão 'Voe' conectado com sucesso!")
        else
            print("❌ Botão 'Voe' não encontrado!")
            print("💡 Use o comando /fly como alternativa")
        end
    end
    
    -- Cria comando de chat alternativo
    setupChatCommand()
end

-- Inicializa o sistema
initializeVoeFix()

print("✈️ Sistema de Correção Simples do Botão 'Voe' carregado!")
print("💡 Se o botão não funcionar, use o comando /fly no chat")



