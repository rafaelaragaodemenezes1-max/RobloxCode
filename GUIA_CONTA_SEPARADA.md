# Guia: Usar Sua Própria Conta do GitHub

## 🎯 Objetivo
Configurar seu repositório para usar **SUA** conta do GitHub, sem afetar a conta do seu pai.

---

## 📋 Passo 1: Instalar Git (se ainda não tiver)

1. Baixe o Git: https://git-scm.com/download/win
2. Durante a instalação, escolha **"Use Git from the Windows Command Prompt"** ou **"Git from the command line and also from 3rd-party software"**
3. Reinicie o PowerShell após instalar

---

## 🔐 Passo 2: Configurar Sua Conta Apenas para Este Projeto

**IMPORTANTE:** Vamos configurar o Git **APENAS para esta pasta**, não globalmente!

Execute estes comandos no PowerShell (substitua pelos seus dados):

```bash
# Configurar seu nome (apenas para este projeto)
git config user.name "Seu Nome"

# Configurar seu email (apenas para este projeto)
git config user.email "seu-email@exemplo.com"
```

**✅ Vantagem:** Isso não afeta a configuração global do seu pai!

---

## 🔑 Passo 3: Autenticação com GitHub

### Opção A: Personal Access Token (Recomendado)

1. Acesse: https://github.com/settings/tokens
2. Clique em **"Generate new token"** → **"Generate new token (classic)"**
3. Dê um nome (ex: "Meu PC - Roblox Codes")
4. Marque as permissões:
   - ✅ `repo` (acesso completo aos repositórios)
5. Clique em **"Generate token"**
6. **COPIE O TOKEN** (você só vê ele uma vez!)

### Opção B: GitHub CLI (Mais Fácil)

```bash
# Instalar GitHub CLI (se ainda não tiver)
winget install --id GitHub.cli

# Fazer login com SUA conta
gh auth login
```

---

## 🚀 Passo 4: Criar e Conectar o Repositório

1. **Crie o repositório no GitHub:**
   - Acesse: https://github.com/new
   - Nome: escolha um nome (ex: "roblox-codes")
   - **Publique como PRIVADO** se quiser manter privado
   - **NÃO marque** "Initialize with README"
   - Clique em **"Create repository"**

2. **Copie a URL do repositório** (ex: `https://github.com/SEU-USUARIO/nome-do-repo.git`)

3. **Execute o script de conexão:**
   ```bash
   .\conectar_github.ps1
   ```

---

## ✅ Verificação Final

Execute para verificar se está usando sua conta:

```bash
# Verificar configuração local (apenas este projeto)
git config user.name
git config user.email

# Verificar remote
git remote -v
```

---

## 🛡️ Garantias de Segurança

- ✅ Configuração **local** (apenas nesta pasta) não afeta outras pastas
- ✅ Seu pai pode continuar usando a conta dele em outros projetos
- ✅ Cada repositório pode ter configurações diferentes

---

## ❓ Dúvidas Comuns

**P: Isso vai mudar a configuração do meu pai?**
R: **NÃO!** Usamos `git config` (sem `--global`), então só afeta esta pasta.

**P: E se eu quiser usar minha conta em outros projetos?**
R: Você pode repetir os comandos `git config` em outras pastas, ou configurar globalmente depois.

**P: Como alternar entre contas?**
R: Cada projeto pode ter sua própria configuração. Basta usar `git config` em cada pasta.

---

## 📞 Próximos Passos

Depois de configurar, você pode:
1. Adicionar arquivos: `git add .`
2. Fazer commit: `git commit -m "Mensagem"`
3. Enviar para GitHub: `git push -u origin main`

