# 🔧 Troubleshooting - Erro de Conexão com Banco de Dados

## Erro Atual
```
java.sql.SQLException: Access denied for user 'adminuser'@'68.155.227.109' (using password: YES)
```

## ✅ Soluções Implementadas

### 1. Docker Compose - Variáveis de Ambiente Adicionadas
O `docker-compose.yml` foi atualizado para passar as variáveis de ambiente do banco de dados para o container.

**Antes:**
- ❌ Não tinha variáveis de banco de dados

**Depois:**
- ✅ Todas as variáveis necessárias foram adicionadas

### 2. Arquivo .env.example Criado
Um template foi criado para facilitar a configuração local.

## 🔍 Diagnóstico Passo a Passo

### Passo 1: Verificar Variáveis no Azure App Service

Execute no Azure CLI ou Azure Portal:

```bash
# Via Azure CLI
az webapp config appsettings list \
  --name meujavaspring \
  --resource-group devops2_MexicoArriba \
  --output table
```

**Variáveis esperadas:**
- `SPRING_DATASOURCE_URL`
- `SPRING_DATASOURCE_USERNAME`
- `SPRING_DATASOURCE_PASSWORD`
- `WEBSITES_PORT`
- `SERVER_PORT`

### Passo 2: Verificar Senha no Variable Group do Azure DevOps

1. Acesse Azure DevOps > Pipelines > Library
2. Abra o Variable Group: `devops-variables`
3. Verifique se existe a variável: `mysqlPassword`
4. **IMPORTANTE**: Certifique-se que a senha está correta

### Passo 3: Verificar Permissões do MySQL

O erro mostra que a conexão vem de `68.155.227.109`. Verifique:

```bash
# No Azure MySQL, verifique as regras de firewall
az mysql server firewall-rule list \
  --server-name meusql-server-mexico \
  --resource-group devops2_MexicoArriba \
  --output table
```

**Possíveis problemas:**
- ❌ IP `68.155.227.109` não está nas regras de firewall
- ❌ Azure App Service IP não está permitido

**Solução:** Adicionar regra de firewall

```bash
# Permitir Azure Services
az mysql server firewall-rule create \
  --resource-group devops2_MexicoArriba \
  --server-name meusql-server-mexico \
  --name AllowAzureServices \
  --start-ip-address 0.0.0.0 \
  --end-ip-address 0.0.0.0

# OU permitir IP específico
az mysql server firewall-rule create \
  --resource-group devops2_MexicoArriba \
  --server-name meusql-server-mexico \
  --name AllowAppServiceIP \
  --start-ip-address 68.155.227.109 \
  --end-ip-address 68.155.227.109
```

### Passo 4: Verificar Usuário e Senha do MySQL

Teste a conexão diretamente:

```bash
mysql -h meusql-server-mexico.mysql.database.azure.com \
  -u adminuser \
  -p \
  devops_prod
```

Se falhar, pode ser:
- ❌ Senha incorreta
- ❌ Usuário não existe
- ❌ Usuário não tem permissão no database `devops_prod`

### Passo 5: Verificar Logs do Container

```bash
# No Azure App Service
az webapp log tail \
  --name meujavaspring \
  --resource-group devops2_MexicoArriba
```

Procure por:
- `SPRING_DATASOURCE_URL` - deve mostrar a URL correta
- `SPRING_DATASOURCE_USERNAME` - deve mostrar `adminuser`
- Erros de conexão detalhados

### Passo 6: Forçar Rebuild do Container

Às vezes as variáveis não são aplicadas corretamente. Force um rebuild:

```bash
# Trigger novo build no Azure DevOps
# OU
az webapp restart \
  --name meujavaspring \
  --resource-group devops2_MexicoArriba
```

## 🚀 Como Testar Localmente

1. Crie arquivo `.env` baseado no `.env.example`:
```bash
cp .env.example .env
```

2. Edite `.env` com suas credenciais:
```env
SPRING_DATASOURCE_PASSWORD=sua_senha_real
```

3. Suba o container:
```bash
docker-compose down
docker-compose up --build
```

4. Verifique logs:
```bash
docker logs meujavaspring -f
```

## 🔐 Checklist de Segurança

- [ ] Senha está correta no Variable Group `devops-variables`
- [ ] Variáveis de ambiente estão configuradas no Azure App Service
- [ ] Firewall do MySQL permite conexões do Azure App Service
- [ ] Usuário `adminuser` existe e tem permissões no database `devops_prod`
- [ ] SSL está configurado corretamente (requireSSL=true)
- [ ] Arquivo `.env` está no `.gitignore` (nunca commitar credenciais!)

## 📊 Verificação Rápida

Execute este script no Azure CLI para verificar tudo de uma vez:

```bash
#!/bin/bash
RG="devops2_MexicoArriba"
APP="meujavaspring"
MYSQL="meusql-server-mexico"

echo "=== APP SERVICE SETTINGS ==="
az webapp config appsettings list --name $APP --resource-group $RG --query "[?name=='SPRING_DATASOURCE_PASSWORD'].{Name:name, Value:value}" --output table

echo "\n=== MYSQL FIREWALL RULES ==="
az mysql server firewall-rule list --server-name $MYSQL --resource-group $RG --output table

echo "\n=== APP SERVICE OUTBOUND IPs ==="
az webapp show --name $APP --resource-group $RG --query outboundIpAddresses --output tsv
```

## 🆘 Ainda com Problemas?

Se após todos os passos ainda houver erro:

1. **Verifique se o problema é de senha ou de firewall:**
   - Se for `Access denied (using password: YES)` = senha incorreta
   - Se for `Connection refused` ou `timeout` = firewall bloqueando

2. **Teste com senha temporária:**
   - Altere a senha do MySQL temporariamente
   - Atualize no Variable Group
   - Execute o pipeline novamente

3. **Verifique caracteres especiais:**
   - Alguns caracteres especiais na senha podem causar problemas
   - Teste com senha simples (apenas letras e números)
   - Se funcionar, o problema estava na codificação da senha original
