--[[
    Sistema de Pet Básico
    Autor: [Seu Nome]
    Data: [Data]
    Descrição: Sistema simples de pets com alimentação e carinho
--]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer

-- Configurações do pet
local petData = {
    name = "Pet Fofo",
    happiness = 100,
    hunger = 100,
    level = 1,
    experience = 0
}

-- Função para criar o pet
local function createPet()
    local pet = Instance.new("Model")
    pet.Name = "Pet"
    pet.Parent = workspace
    
    -- Parte do corpo do pet
    local head = Instance.new("Part")
    head.Name = "Head"
    head.Size = Vector3.new(2, 2, 2)
    head.Shape = Enum.PartType.Ball
    head.Material = Enum.Material.Neon
    head.Color = Color3.new(1, 0.5, 0.5)
    head.Parent = pet
    
    -- Posicionar o pet
    head.CFrame = player.Character.HumanoidRootPart.CFrame + Vector3.new(5, 0, 0)
    
    return pet
end

-- Função para alimentar o pet
local function feedPet()
    petData.hunger = math.min(100, petData.hunger + 20)
    petData.happiness = math.min(100, petData.happiness + 10)
    print("Pet alimentado! Fome:", petData.hunger, "Felicidade:", petData.happiness)
end

-- Função para acariciar o pet
local function petPet()
    petData.happiness = math.min(100, petData.happiness + 15)
    print("Pet acariciado! Felicidade:", petData.happiness)
end

-- Criar o pet
local pet = createPet()

-- Exemplo de uso
feedPet()
petPet()

