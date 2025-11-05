# Script para configurar SUA conta do GitHub apenas para este projeto
# Isso NÃO afeta a configuração global do seu pai

Write-Host "=== Configuração da SUA Conta do GitHub ===" -ForegroundColor Cyan
Write-Host ""

# Verificar se o Git está instalado
try {
    $gitVersion = git --version
    Write-Host "✓ Git encontrado: $gitVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ Git não encontrado!" -ForegroundColor Red
    Write-Host "  Por favor, instale o Git primeiro:" -ForegroundColor Yellow
    Write-Host "  https://git-scm.com/download/win" -ForegroundColor Yellow
    exit 1
}

Write-Host ""
Write-Host "IMPORTANTE: Esta configuração será APENAS para esta pasta," -ForegroundColor Yellow
Write-Host "não vai afetar outras pastas ou a conta do seu pai!" -ForegroundColor Yellow
Write-Host ""

# Solicitar informações do usuário
Write-Host "Digite seu NOME (como aparece no GitHub):" -ForegroundColor Cyan
$userName = Read-Host "Nome"

if ([string]::IsNullOrWhiteSpace($userName)) {
    Write-Host "✗ Nome não pode estar vazio!" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "Digite seu EMAIL do GitHub:" -ForegroundColor Cyan
Write-Host "(O mesmo email que você usa para fazer login)" -ForegroundColor Gray
$userEmail = Read-Host "Email"

if ([string]::IsNullOrWhiteSpace($userEmail)) {
    Write-Host "✗ Email não pode estar vazio!" -ForegroundColor Red
    exit 1
}

# Verificar configuração atual
Write-Host ""
Write-Host "Verificando configuração atual..." -ForegroundColor Cyan
$currentName = git config user.name 2>$null
$currentEmail = git config user.email 2>$null

if ($currentName -or $currentEmail) {
    Write-Host "⚠ Configuração atual encontrada:" -ForegroundColor Yellow
    if ($currentName) { Write-Host "  Nome: $currentName" -ForegroundColor Gray }
    if ($currentEmail) { Write-Host "  Email: $currentEmail" -ForegroundColor Gray }
    Write-Host ""
    $confirm = Read-Host "Deseja atualizar? (s/n)"
    if ($confirm -ne "s" -and $confirm -ne "S") {
        Write-Host "Operação cancelada." -ForegroundColor Yellow
        exit 0
    }
}

# Configurar (SEM --global, apenas para esta pasta)
Write-Host ""
Write-Host "Configurando..." -ForegroundColor Cyan
git config user.name $userName
git config user.email $userEmail

Write-Host ""
Write-Host "✓ Configuração concluída!" -ForegroundColor Green
Write-Host ""

# Mostrar configuração final
Write-Host "Configuração atual (apenas esta pasta):" -ForegroundColor Cyan
Write-Host "  Nome: $(git config user.name)" -ForegroundColor Green
Write-Host "  Email: $(git config user.email)" -ForegroundColor Green

Write-Host ""
Write-Host "=== Lembrete ===" -ForegroundColor Yellow
Write-Host "Esta configuração é LOCAL (apenas esta pasta)." -ForegroundColor Gray
Write-Host "Não afeta outras pastas ou a configuração global." -ForegroundColor Gray
Write-Host ""
Write-Host "Próximo passo: Execute .\conectar_github.ps1 para conectar ao repositório" -ForegroundColor Cyan

