--[[
    DEBUG DO BOTÃO "VOE"
    ===================
    
    Este script diagnostica por que o botão "Voe" não está funcionando.
    Ele vai mostrar informações detalhadas no console.
    
    INSTRUÇÕES DE USO:
    1. Coloque este script em ServerScriptService
    2. Abra o Output (F9) no Roblox Studio
    3. Clique no botão "Voe" e veja as mensagens
]]--

-- Serviços necessários
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

-- ========================================
-- CONFIGURAÇÕES
-- ========================================
local ADMIN_GROUP_ID = 0 -- ID do grupo (substitua pelo ID real)
local ADMIN_RANKS = {255, 254, 253} -- Ranks que podem usar

-- ========================================
-- FUNÇÕES DE DEBUG
-- ========================================

-- Função para verificar se jogador é admin
local function isPlayerAdmin(player)
    if not player then 
        print("❌ Player é nil")
        return false 
    end
    
    print("🔍 Verificando admin para: " .. player.Name)
    
    local success, result = pcall(function()
        return player:GetRankInGroup(ADMIN_GROUP_ID)
    end)
    
    if not success then 
        print("❌ Erro ao verificar rank: " .. tostring(result))
        return false 
    end
    
    print("📊 Rank do jogador: " .. tostring(result))
    
    for _, rank in pairs(ADMIN_RANKS) do
        if result >= rank then
            print("✅ Jogador é admin! Rank: " .. result .. " >= " .. rank)
            return true
        end
    end
    
    print("❌ Jogador não é admin. Rank: " .. result)
    return false
end

-- Função para listar todos os objetos no workspace
local function listWorkspaceObjects()
    print("🔍 === OBJETOS NO WORKSPACE ===")
    for _, obj in pairs(workspace:GetChildren()) do
        print("📁 " .. obj.Name .. " (" .. obj.ClassName .. ")")
        
        -- Se for um Model, lista os filhos
        if obj:IsA("Model") then
            for _, child in pairs(obj:GetChildren()) do
                print("  └── " .. child.Name .. " (" .. child.ClassName .. ")")
            end
        end
    end
    print("🔍 === FIM DOS OBJETOS ===")
end

-- Função para procurar painel admin
local function findAdminPanel()
    print("🔍 === PROCURANDO PAINEL ADMIN ===")
    
    -- Procura no workspace
    local possibleNames = {
        "AdminPanel",
        "AdminPanel", 
        "AdminGui",
        "AdminGUI",
        "Admin"
    }
    
    for _, name in pairs(possibleNames) do
        local panel = workspace:FindFirstChild(name)
        if panel then
            print("✅ Painel encontrado no workspace: " .. name)
            print("📊 Tipo: " .. panel.ClassName)
            return panel
        end
    end
    
    -- Procura em PlayerGui de todos os jogadores
    for _, player in pairs(Players:GetPlayers()) do
        local playerGui = player:FindFirstChild("PlayerGui")
        if playerGui then
            for _, name in pairs(possibleNames) do
                local panel = playerGui:FindFirstChild(name)
                if panel then
                    print("✅ Painel encontrado em PlayerGui de " .. player.Name .. ": " .. name)
                    print("📊 Tipo: " .. panel.ClassName)
                    return panel
                end
            end
        end
    end
    
    print("❌ Nenhum painel admin encontrado!")
    return nil
end

-- Função para procurar botão Voe
local function findVoeButton(panel)
    if not panel then
        print("❌ Painel é nil")
        return nil
    end
    
    print("🔍 === PROCURANDO BOTÃO 'VOE' ===")
    print("📁 Painel: " .. panel.Name)
    
    -- Lista todos os filhos do painel
    print("📋 Filhos do painel:")
    for _, child in pairs(panel:GetChildren()) do
        print("  └── " .. child.Name .. " (" .. child.ClassName .. ")")
    end
    
    -- Procura pelo botão Voe
    local possibleNames = {
        "Voe",
        "Fly", 
        "FlyButton",
        "VoeButton"
    }
    
    for _, name in pairs(possibleNames) do
        local button = panel:FindFirstChild(name)
        if button then
            print("✅ Botão encontrado: " .. name)
            print("📊 Tipo: " .. button.ClassName)
            print("📊 É GuiButton: " .. tostring(button:IsA("GuiButton")))
            return button
        end
    end
    
    print("❌ Botão 'Voe' não encontrado!")
    return nil
end

-- Função para testar clique no botão
local function testButtonClick(button)
    if not button then
        print("❌ Botão é nil")
        return
    end
    
    print("🔍 === TESTANDO BOTÃO ===")
    print("📊 Nome: " .. button.Name)
    print("📊 Tipo: " .. button.ClassName)
    print("📊 É GuiButton: " .. tostring(button:IsA("GuiButton")))
    
    if button:IsA("GuiButton") then
        print("✅ Botão é um GuiButton válido")
        
        -- Conecta evento de clique
        button.MouseButton1Click:Connect(function()
            print("🖱️ BOTÃO 'VOE' CLICADO!")
            
            for _, player in pairs(Players:GetPlayers()) do
                print("👤 Verificando jogador: " .. player.Name)
                if isPlayerAdmin(player) then
                    print("✅ Admin " .. player.Name .. " ativou voo!")
                    return
                end
            end
            
            print("❌ Nenhum admin encontrado!")
        end)
        
        print("✅ Evento de clique conectado!")
    else
        print("❌ Botão não é um GuiButton!")
    end
end

-- ========================================
-- SISTEMA DE DEBUG PRINCIPAL
-- ========================================

local function debugVoeButton()
    print("🔧 === INICIANDO DEBUG DO BOTÃO 'VOE' ===")
    
    -- Lista objetos do workspace
    listWorkspaceObjects()
    
    -- Procura painel admin
    local adminPanel = findAdminPanel()
    
    if adminPanel then
        -- Procura botão Voe
        local voeButton = findVoeButton(adminPanel)
        
        if voeButton then
            -- Testa o botão
            testButtonClick(voeButton)
        else
            print("❌ Botão 'Voe' não encontrado no painel!")
        end
    else
        print("❌ Painel admin não encontrado!")
    end
    
    print("🔧 === FIM DO DEBUG ===")
end

-- ========================================
-- SISTEMA DE MONITORAMENTO
-- ========================================

-- Monitora quando jogadores entram
Players.PlayerAdded:Connect(function(player)
    print("👤 Jogador entrou: " .. player.Name)
    
    -- Verifica se é admin
    if isPlayerAdmin(player) then
        print("✅ " .. player.Name .. " é admin!")
    else
        print("❌ " .. player.Name .. " não é admin")
    end
end)

-- ========================================
-- INICIALIZAÇÃO
-- ========================================

-- Executa debug imediatamente
debugVoeButton()

-- Executa debug novamente após 3 segundos
wait(3)
print("🔄 === EXECUTANDO DEBUG NOVAMENTE ===")
debugVoeButton()

print("🔧 Sistema de Debug do Botão 'Voe' carregado!")
print("💡 Abra o Output (F9) para ver as mensagens de debug")
print("💡 Clique no botão 'Voe' e veja o que acontece no console")



