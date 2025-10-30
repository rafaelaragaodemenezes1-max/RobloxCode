# 📝 Convenções e Dicas de Organização

## 🏷️ Convenções de Nomenclatura

### Arquivos
- Use **snake_case** para nomes de arquivos: `sistema_loja.lua`
- Inclua o tipo no nome: `UI_menu_principal.lua`, `SYS_inventario.lua`
- Use prefixos para identificar categorias:
  - `UI_` - Interfaces de usuário
  - `SYS_` - Sistemas de jogo
  - `UTIL_` - Utilitários
  - `TEMPLATE_` - Templates/modelos

### Pastas
- Use números para ordenação: `01 - Scripts Simples`
- Use nomes descritivos: `Sistemas de Combate`
- Mantenha consistência na nomenclatura

## 📋 Estrutura de Comentários

### Cabeçalho do Arquivo
```lua
--[[
    Nome do Script
    Autor: [Seu Nome]
    Data: [Data de Criação]
    Versão: [Versão]
    Descrição: [Descrição breve do que o script faz]
    Dependências: [Lista de dependências se houver]
--]]
```

### Comentários no Código
```lua
-- Comentário de linha única

--[[
    Comentário de múltiplas linhas
    para explicar lógica complexa
--]]

-- Função para calcular dano
local function calculateDamage(weapon, target)
    -- Lógica aqui
end
```

## 🗂️ Organização de Código

### Estrutura Recomendada
1. **Imports/Services** - No topo
2. **Variáveis Globais** - Configurações
3. **Funções Auxiliares** - Funções pequenas
4. **Funções Principais** - Lógica principal
5. **Eventos** - Conectores de eventos
6. **Inicialização** - Código que roda ao carregar

### Exemplo:
```lua
-- Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Configurações
local CONFIG = {
    MAX_HEALTH = 100,
    DAMAGE_MULTIPLIER = 1.5
}

-- Funções auxiliares
local function validatePlayer(player)
    return player and player.Character
end

-- Função principal
local function dealDamage(attacker, target, damage)
    if not validatePlayer(target) then return end
    -- Lógica de dano
end

-- Eventos
Players.PlayerAdded:Connect(function(player)
    -- Inicialização do jogador
end)
```

## 📊 Versionamento

### Sistema de Versões
- **v1.0** - Versão inicial
- **v1.1** - Pequenas correções
- **v2.0** - Mudanças significativas
- **v2.1** - Novas funcionalidades

### Arquivo de Changelog
Mantenha um arquivo `CHANGELOG.md` em cada projeto:
```markdown
# Changelog

## [v2.0] - 2024-01-15
### Adicionado
- Sistema de inventário
- Interface de loja

### Modificado
- Sistema de moedas melhorado

### Removido
- Sistema antigo de itens
```

## 🔍 Dicas de Busca

### Tags para Busca Rápida
Adicione tags no cabeçalho dos arquivos:
```lua
--[[
    Sistema de Loja
    Tags: #loja #economia #compra #venda
    Categoria: Sistemas de Jogo
--]]
```

### Palavras-chave Comuns
- `#ui` - Interfaces
- `#economia` - Sistemas monetários
- `#combate` - Sistemas de luta
- `#inventario` - Gerenciamento de itens
- `#save` - Sistema de salvamento
- `#multiplayer` - Funcionalidades online

## 🚀 Boas Práticas

### Reutilização de Código
- Crie bibliotecas reutilizáveis na pasta `04 - Utilidades/Bibliotecas`
- Use módulos para código compartilhado
- Documente APIs e funções públicas

### Testes
- Teste scripts antes de adicionar ao portfólio
- Mantenha versões de teste separadas
- Use prints para debug (remova antes de publicar)

### Performance
- Use `local` para variáveis que não precisam ser globais
- Evite loops desnecessários
- Use `spawn()` ou `task.spawn()` para código assíncrono

### Segurança
- Valide inputs do jogador
- Use RemoteEvents para comunicação cliente-servidor
- Nunca confie em dados do cliente

## 📁 Estrutura de Projetos Completos

Para projetos completos, use esta estrutura:
```
Nome do Projeto/
├── README.md
├── CHANGELOG.md
├── ServerScripts/
│   ├── GameManager.lua
│   ├── DataManager.lua
│   └── Systems/
├── LocalScripts/
│   ├── UIManager.lua
│   ├── InputHandler.lua
│   └── UI/
├── ReplicatedStorage/
│   ├── GameData.lua
│   ├── Events/
│   └── Modules/
└── Assets/
    ├── Models/
    ├── Sounds/
    └── Images/
```

---

*Mantenha essas convenções para garantir que seu portfólio permaneça organizado e profissional!*

