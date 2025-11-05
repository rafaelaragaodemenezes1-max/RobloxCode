--[[
    SERVER SCRIPT PARA COMANDOS ADMIN
    ==================================
    
    Este script deve ser colocado em ServerScriptService
    para receber comandos do LocalScript do painel admin
]]--

-- Serviços
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Configurações
local ADMIN_GROUP_ID = 1110542092
local ADMIN_RANKS = {255, 254, 253}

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

-- Cria RemoteEvents se não existirem
local function createRemoteEvents()
    local remoteEventsFolder = ReplicatedStorage:FindFirstChild("RemoteEvents")
    if not remoteEventsFolder then
        remoteEventsFolder = Instance.new("Folder")
        remoteEventsFolder.Name = "RemoteEvents"
        remoteEventsFolder.Parent = ReplicatedStorage
    end
    
    -- RemoteEvent para Kick
    if not remoteEventsFolder:FindFirstChild("KickPlayer") then
        local kickEvent = Instance.new("RemoteEvent")
        kickEvent.Name = "KickPlayer"
        kickEvent.Parent = remoteEventsFolder
    end
    
    -- RemoteEvent para Ban
    if not remoteEventsFolder:FindFirstChild("BanPlayer") then
        local banEvent = Instance.new("RemoteEvent")
        banEvent.Name = "BanPlayer"
        banEvent.Parent = remoteEventsFolder
    end
    
    print("✅ RemoteEvents criados!")
end

-- Configura eventos
createRemoteEvents()

local remoteEvents = ReplicatedStorage.RemoteEvents

-- Evento de Kick
if remoteEvents:FindFirstChild("KickPlayer") then
    remoteEvents.KickPlayer.OnServerEvent:Connect(function(player, targetPlayerName)
        if not isPlayerAdmin(player) then
            warn(player.Name .. " tentou kickar mas não é admin!")
            return
        end
        
        local targetPlayer = Players:FindFirstChild(targetPlayerName)
        if targetPlayer then
            targetPlayer:Kick("Você foi kickado por " .. player.Name)
            print(player.Name .. " kickou " .. targetPlayer.Name)
        else
            print("Jogador " .. targetPlayerName .. " não encontrado!")
        end
    end)
    print("✅ Evento KickPlayer configurado!")
end

-- Evento de Ban
if remoteEvents:FindFirstChild("BanPlayer") then
    remoteEvents.BanPlayer.OnServerEvent:Connect(function(player, targetPlayerName)
        if not isPlayerAdmin(player) then
            warn(player.Name .. " tentou banir mas não é admin!")
            return
        end
        
        local targetPlayer = Players:FindFirstChild(targetPlayerName)
        if targetPlayer then
            targetPlayer:Kick("Você foi banido por " .. player.Name)
            print(player.Name .. " baniu " .. targetPlayer.Name)
        else
            print("Jogador " .. targetPlayerName .. " não encontrado!")
        end
    end)
    print("✅ Evento BanPlayer configurado!")
end

print("🎮 Sistema de Admin ServerScript carregado com sucesso!")

