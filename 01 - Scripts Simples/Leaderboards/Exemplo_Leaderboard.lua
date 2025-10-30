--[[
    Exemplo de Leaderboard Simples
    Autor: [Seu Nome]
    Data: [Data]
    Descrição: Sistema básico de leaderboard para mostrar pontuação dos jogadores
--]]

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")

local leaderstats = Instance.new("Folder")
leaderstats.Name = "leaderstats"
leaderstats.Parent = game.Players.LocalPlayer

local coins = Instance.new("IntValue")
coins.Name = "Coins"
coins.Value = 0
coins.Parent = leaderstats

-- Função para adicionar moedas
local function addCoins(amount)
    coins.Value = coins.Value + amount
end

-- Exemplo de uso
addCoins(100) -- Adiciona 100 moedas

