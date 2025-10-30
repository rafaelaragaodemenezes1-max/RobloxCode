--[[
    UI Manager - Gerenciador de Interface
    Autor: [Seu Nome]
    Data: [Data]
    Descrição: Sistema para gerenciar interfaces de usuário de forma organizada
--]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local UIManager = {}

-- Função para criar uma GUI básica
function UIManager.createGUI(name, size, position)
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = name
    screenGui.Parent = playerGui
    
    local frame = Instance.new("Frame")
    frame.Size = size
    frame.Position = position
    frame.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
    frame.BorderSizePixel = 0
    frame.Parent = screenGui
    
    -- Adicionar cantos arredondados
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = frame
    
    return frame
end

-- Função para criar botão
function UIManager.createButton(parent, text, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0, 100, 0, 30)
    button.Text = text
    button.BackgroundColor3 = Color3.new(0.3, 0.3, 0.3)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Parent = parent
    
    -- Adicionar cantos arredondados
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 5)
    corner.Parent = button
    
    -- Conectar evento de clique
    button.MouseButton1Click:Connect(callback)
    
    return button
end

-- Função para animar GUI
function UIManager.animateGUI(gui, property, targetValue, duration)
    local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local tween = TweenService:Create(gui, tweenInfo, {[property] = targetValue})
    tween:Play()
    return tween
end

return UIManager

