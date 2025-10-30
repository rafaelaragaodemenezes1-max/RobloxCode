--[[
    Sistema de Loja Básico
    Autor: [Seu Nome]
    Data: [Data]
    Descrição: Sistema simples de loja para compra de itens
--]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Configurações da loja
local shopItems = {
    {name = "Espada", price = 100, itemId = "sword_001"},
    {name = "Escudo", price = 75, itemId = "shield_001"},
    {name = "Poção", price = 25, itemId = "potion_001"}
}

-- Função para criar GUI da loja
local function createShopGUI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "ShopGUI"
    screenGui.Parent = playerGui
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 400, 0, 300)
    frame.Position = UDim2.new(0.5, -200, 0.5, -150)
    frame.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
    frame.BorderSizePixel = 0
    frame.Parent = screenGui
    
    -- Título
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 40)
    title.Position = UDim2.new(0, 0, 0, 0)
    title.BackgroundColor3 = Color3.new(0.1, 0.1, 0.1)
    title.Text = "LOJA"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextScaled = true
    title.Parent = frame
    
    return frame
end

-- Função para comprar item
local function buyItem(itemId, price)
    -- Aqui você implementaria a lógica de compra
    print("Comprou item:", itemId, "por", price, "moedas")
end

-- Criar a loja
local shopFrame = createShopGUI()

