# Resumo - Script Trade Divination Cards

## 📋 Contexto do Projeto

**Objetivo:** Criar um script AutoHotkey para automatizar o trade de divination cards no Path of Exile com a NPC Lilly Roth.

**Problema Original:** O PoEapikit.ahk (projeto original) apresentava erro de recursão infinita porque as DLLs estavam desatualizadas para a versão atual do Path of Exile. Tentamos corrigir o arquivo `ahkpp.ahk` mas o problema persistiu devido aos offsets desatualizados.

**Solução:** Criamos um script standalone completamente independente que não usa DLLs nem leitura de memória.

---

## 🎯 Script Criado: `TradeDivination_Loop.ahk`

### Características

- ✅ **Totalmente independente** - não precisa de DLLs, offsets ou outros arquivos
- ✅ **Automação de interface** - usa coordenadas de tela e simula cliques
- ✅ **Loop automático** - processa todos os 60 slots do inventário (12x5)
- ✅ **Anti-detecção** - randomiza cliques em ±4 pixels
- ✅ **Usa QOL do PoE** - Ctrl+Click para mover itens automaticamente
- ✅ **Funciona em 1440p** - monitor principal do usuário

---

## ⚙️ Como Funciona

### Fluxo de Execução

1. **Preparação manual:**
   - Usuário enche inventário com divination cards completos
   - Usuário clica em Lilly Roth
   - Usuário seleciona "Trade Divination Cards"
   - Usuário pressiona **F8**

2. **Loop automático (para cada um dos 60 slots):**
   - **Ctrl+Click na carta** → vai direto para a janela de trade
   - **Click no botão "Trade"** → confirma o trade
   - **Ctrl+Click na recompensa** → vai direto para o inventário
   - Repete para o próximo slot

3. **Navegação pela grade:**
   - Percorre 12 colunas × 5 linhas
   - Calcula posição de cada slot baseado na primeira posição + offset
   - Randomiza cada clique em ±4 pixels (anti-detecção)

---

## 📐 Coordenadas Configuradas

### Resolução: 1440p (monitor principal)

```ahk
; Centro do primeiro slot do inventário
global FirstCardX := 1725
global FirstCardY := 815

; Espaçamento entre slots (medido centro a centro)
global SlotWidth := 73
global SlotHeight := 73

; Grade do inventário
global InventoryCols := 12
global InventoryRows := 5

; Botão "Trade" na janela de trade com Lilly
global TradeButtonX := 846
global TradeButtonY := 976

; Posição da recompensa
global RewardX := 831
global RewardY := 598
```

### Como foram obtidas:

1. **Primeira carta (centro):** F2 sobre o centro do primeiro slot
2. **Segunda carta (centro):** F2 sobre o centro do segundo slot → calculou diferença = 73 pixels
3. **Botão Trade:** F2 sobre o botão de confirmar trade
4. **Recompensa:** F2 sobre a área onde aparece o item recebido

---

## 🎮 Controles

| Tecla | Função |
|-------|--------|
| **F8** | Inicia o loop automático (processa todo inventário) |
| **F9** | Pausa/Continua o loop |
| **Ctrl** (segurar) | Para completamente |
| **F2** | Mostra coordenadas do mouse (para configuração) |
| **F1** | Ajuda |
| **Ctrl+Esc** | Fecha o script |

---

## 🔧 Delays Configurados

```ahk
global DelayAfterClickCard := 150      ; Após clicar na carta
global DelayAfterTrade := 200          ; Após clicar em Trade
global DelayAfterReward := 150         ; Após pegar recompensa
global DelayBetweenLoops := 100        ; Entre cada loop completo
```

---

## 🎲 Sistema Anti-Detecção

Cada clique é randomizado em ±4 pixels:

```ahk
Random, randX, -4, 4
Random, randY, -4, 4
currentX := FirstCardX + (col * SlotWidth) + randX
currentY := FirstCardY + (row * SlotHeight) + randY
```

Isso evita que todos os cliques sejam no mesmo pixel exato, simulando comportamento humano.

---

## 💡 Decisões de Design

### Por que Ctrl+Click?

**Problema inicial:** Quando um item grande (2x2, 2x3, etc.) era recebido como recompensa, o script tentava colocá-lo na posição da próxima carta e falhava.

**Solução:** Usar a QOL do Path of Exile:
- **Ctrl+Click na carta** → vai direto para a janela de trade (não precisa clicar e depois clicar na janela)
- **Ctrl+Click na recompensa** → vai direto para o primeiro slot livre do inventário que caiba o item

### Por que randomização?

Para evitar detecção de bot. Cliques sempre no mesmo pixel são um padrão não-humano.

### Por que CoordMode Screen?

O usuário usa monitor de 1440p como principal. `CoordMode, Screen` usa coordenadas absolutas da tela, funcionando independente da posição da janela.

---

## 🐛 Problemas Resolvidos Durante Desenvolvimento

### 1. Erro de Recursão no PoEapikit Original
- **Causa:** DLLs desatualizadas, offsets incompatíveis
- **Tentativas:** Múltiplas correções em `ahkpp.ahk` (try/catch, validações)
- **Resultado:** Erro persistiu
- **Solução final:** Criar script standalone

### 2. Script Executando no Monitor Errado
- **Causa:** `CoordMode, Mouse, Client` (coordenadas relativas à janela)
- **Solução:** Mudou para `CoordMode, Mouse, Screen` (coordenadas absolutas)

### 3. Slots Desalinhados
- **Causa:** SlotWidth inicial incorreto (53, depois 81, depois 77)
- **Solução:** Mediu centro a centro: 1798 - 1725 = **73 pixels exatos**

### 4. Última Coluna/Linha Ignorada
- **Causa:** Clicks não estavam no centro dos slots
- **Solução:** Usuário forneceu coordenadas dos 4 cantos do inventário para validação
- **Resultado:** SlotWidth = 73, SlotHeight = 73

### 5. Itens Grandes Causavam Travamento
- **Causa:** Script tentava colocar recompensa grande no slot da próxima carta
- **Solução:** Usar Ctrl+Click que o PoE coloca automaticamente no primeiro slot livre

### 6. Erro de Sintaxe com Variáveis
- **Causa:** Conflito de nomes de variáveis (CardX, CardY)
- **Solução:** Renomeou para currentX, currentY dentro do loop

---

## 📦 Dependências

**Único requisito:**
- AutoHotkey 64-bit v1.1.x
- Instalado em: `C:\Program Files\AutoHotkey\AutoHotkeyU64.exe`

**Não precisa:**
- ❌ DLLs do PoEapi
- ❌ Offsets atualizados
- ❌ Outros arquivos do projeto
- ❌ Bibliotecas externas

---

## 🚀 Como Executar

### Via PowerShell:
```powershell
& "C:\Program Files\AutoHotkey\AutoHotkeyU64.exe" ".\TradeDivination_Loop.ahk"
```

### Via duplo clique:
- Basta dar duplo clique no arquivo `.ahk`
- AutoHotkey abre automaticamente se estiver associado

---

## 🔄 Melhorias Futuras Possíveis

1. **Detecção de slot vazio:** Verificar cor do pixel antes de clicar (evitar cliques desnecessários)
2. **Parada inteligente:** Detectar quando acabaram as cartas e parar automaticamente
3. **Interface gráfica:** Mostrar progresso visual, configurar coordenadas pela interface
4. **Múltiplos monitores:** Detectar automaticamente qual monitor tem o PoE
5. **Profiles:** Salvar diferentes configurações de coordenadas (fullscreen vs windowed, diferentes resoluções)

---

## 📝 Notas Importantes

- O script é **específico para a resolução 1440p do usuário**
- Se mudar a resolução ou escala da UI do PoE, precisa reconfigurar coordenadas
- O script clica em todos os 60 slots, mesmo vazios (não é problema, só clica no ar)
- Recomenda-se não mover o mouse durante a execução
- O inventário deve ter espaço suficiente para receber as recompensas

---

## ✅ Status Final

**Script funcionando perfeitamente!** ✨

Processa automaticamente todo o inventário de divination cards usando Ctrl+Click, randomização anti-detecção, e é totalmente independente do projeto PoEapi original.

---

**Data de Criação:** 26 de Novembro de 2025  
**Versão Final:** v2.0 - Auto Grid com Anti-Detecção  
**Arquivo:** `TradeDivination_Loop.ahk` (standalone)

