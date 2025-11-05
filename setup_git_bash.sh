#!/bin/bash
# Script para configurar Git no Git Bash
# Execute: bash setup_git_bash.sh

echo "=========================================="
echo "  CONFIGURAÇÃO DO GIT - SUA CONTA"
echo "=========================================="
echo ""

# Verificar se está na pasta correta
CURRENT_DIR=$(pwd)
echo "Pasta atual: $CURRENT_DIR"
echo ""

# Verificar Git
if ! command -v git &> /dev/null; then
    echo "❌ Git não encontrado! Por favor, instale o Git primeiro."
    exit 1
fi

echo "✅ Git encontrado: $(git --version)"
echo ""

# Verificar se já existe repositório Git
if [ -d ".git" ]; then
    echo "✅ Repositório Git já inicializado"
    git status &> /dev/null
    if [ $? -eq 0 ]; then
        echo ""
        echo "Status atual:"
        git status --short
    fi
else
    echo "⚠️  Repositório Git não encontrado"
    read -p "Deseja inicializar? (s/n): " init_repo
    if [ "$init_repo" = "s" ] || [ "$init_repo" = "S" ]; then
        git init
        echo "✅ Repositório inicializado"
    fi
fi

echo ""
echo "=========================================="
echo "  CONFIGURAR SUA CONTA"
echo "=========================================="
echo ""

# Verificar configuração atual
CURRENT_NAME=$(git config user.name 2>/dev/null)
CURRENT_EMAIL=$(git config user.email 2>/dev/null)

if [ -n "$CURRENT_NAME" ] || [ -n "$CURRENT_EMAIL" ]; then
    echo "Configuração atual encontrada:"
    if [ -n "$CURRENT_NAME" ]; then
        echo "  Nome: $CURRENT_NAME"
    fi
    if [ -n "$CURRENT_EMAIL" ]; then
        echo "  Email: $CURRENT_EMAIL"
    fi
    echo ""
    read -p "Deseja atualizar? (s/n): " update_config
    if [ "$update_config" != "s" ] && [ "$update_config" != "S" ]; then
        echo "Operação cancelada."
        exit 0
    fi
fi

# Solicitar informações
echo ""
read -p "Digite seu NOME (como aparece no GitHub): " user_name
read -p "Digite seu EMAIL do GitHub: " user_email

if [ -z "$user_name" ] || [ -z "$user_email" ]; then
    echo "❌ Nome e email são obrigatórios!"
    exit 1
fi

# Configurar (SEM --global, apenas esta pasta)
git config user.name "$user_name"
git config user.email "$user_email"

echo ""
echo "✅ Configuração concluída!"
echo ""
echo "Configuração atual (apenas esta pasta):"
echo "  Nome: $(git config user.name)"
echo "  Email: $(git config user.email)"
echo ""

echo "=========================================="
echo "  PRÓXIMOS PASSOS"
echo "=========================================="
echo ""
echo "1. Crie um repositório no GitHub (se ainda não criou)"
echo "2. Execute para conectar:"
echo "   git remote add origin https://github.com/SEU-USUARIO/nome-do-repo.git"
echo ""
echo "3. Para enviar seus arquivos:"
echo "   git add ."
echo "   git commit -m 'Initial commit'"
echo "   git push -u origin main"
echo ""

