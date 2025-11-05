# Script para conectar o repositório local ao GitHub
# Execute este script após instalar o Git e configurar sua conta

Write-Host "=== Script de Conexão com GitHub ===" -ForegroundColor Cyan
Write-Host ""

# Verificar se a conta está configurada
$localName = git config user.name 2>$null
$localEmail = git config user.email 2>$null

if (-not $localName -or -not $localEmail) {
    Write-Host "⚠ Aviso: Conta do GitHub não configurada para este projeto!" -ForegroundColor Yellow
    Write-Host "  Execute primeiro: .\configurar_minha_conta.ps1" -ForegroundColor Yellow
    Write-Host ""
    $continue = Read-Host "Deseja continuar mesmo assim? (s/n)"
    if ($continue -ne "s" -and $continue -ne "S") {
        exit 0
    }
} else {
    Write-Host "✓ Conta configurada: $localName ($localEmail)" -ForegroundColor Green
    Write-Host ""
}

# Verificar se o Git está instalado
try {
    $gitVersion = git --version
    Write-Host "✓ Git encontrado: $gitVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ Git não encontrado. Por favor, instale o Git primeiro:" -ForegroundColor Red
    Write-Host "  https://git-scm.com/download/win" -ForegroundColor Yellow
    exit 1
}

Write-Host ""
Write-Host "Digite a URL do seu repositório do GitHub:" -ForegroundColor Yellow
Write-Host "Exemplo: https://github.com/seu-usuario/nome-do-repo.git" -ForegroundColor Gray
$repoUrl = Read-Host "URL do repositório"

if ([string]::IsNullOrWhiteSpace($repoUrl)) {
    Write-Host "✗ URL não pode estar vazia!" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "Configurando repositório remoto..." -ForegroundColor Cyan

# Verificar se já existe um remote
$existingRemote = git remote get-url origin 2>$null
if ($existingRemote) {
    Write-Host "⚠ Remote 'origin' já existe: $existingRemote" -ForegroundColor Yellow
    $update = Read-Host "Deseja atualizar? (s/n)"
    if ($update -eq "s" -or $update -eq "S") {
        git remote set-url origin $repoUrl
        Write-Host "✓ Remote atualizado!" -ForegroundColor Green
    }
} else {
    git remote add origin $repoUrl
    Write-Host "✓ Remote 'origin' adicionado!" -ForegroundColor Green
}

Write-Host ""
Write-Host "Verificando status do repositório..." -ForegroundColor Cyan
git status

Write-Host ""
Write-Host "=== Próximos passos ===" -ForegroundColor Cyan
Write-Host "1. Adicione seus arquivos: git add ." -ForegroundColor Yellow
Write-Host "2. Faça um commit: git commit -m 'Initial commit'" -ForegroundColor Yellow
Write-Host "3. Envie para o GitHub: git push -u origin main" -ForegroundColor Yellow
Write-Host ""
Write-Host "Ou use 'git push -u origin master' se sua branch principal for 'master'" -ForegroundColor Gray

