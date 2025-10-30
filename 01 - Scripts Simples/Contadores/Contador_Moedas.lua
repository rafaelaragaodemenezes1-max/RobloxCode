--[[
    Contador de Moedas
    Autor: [Seu Nome]
    Data: [Data]
    Descrição: Sistema simples para contar e exibir moedas do jogador
--]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Criar GUI para mostrar moedas
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CoinCounter"
screenGui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 200, 0, 50)
frame.Position = UDim2.new(0, 10, 0, 10)
frame.BackgroundColor3 = Color3.new(0, 0, 0)
frame.BackgroundTransparency = 0.3
frame.Parent = screenGui

local label = Instance.new("TextLabel")
label.Size = UDim2.new(1, 0, 1, 0)
label.BackgroundTransparency = 1
label.Text = "Moedas: 0"
label.TextColor3 = Color3.new(1, 1, 1)
label.TextScaled = true
label.Parent = frame

-- Variável para armazenar moedas
local coins = 0

-- Função para atualizar o contador
local function updateCounter()
    label.Text = "Moedas: " .. coins
end

-- Função para adicionar moedas
local function addCoins(amount)
    coins = coins + amount
    updateCounter()
end

-- Exemplo de uso
addCoins(50)

