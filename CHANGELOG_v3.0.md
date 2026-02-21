# Changelog - Trade Divination Loop v3.0

## Data: 30 de Novembro de 2025

---

## 🎉 Novas Funcionalidades

### 1. ✨ Sistema de Resume (Continuar de Onde Parou)

**Problema anterior:**
- Quando o script era pausado, ele não sabia onde estava
- Ao retomar, começava do zero novamente
- Perdia todo o progresso se precisasse parar

**Solução implementada:**
- Duas novas variáveis globais:
  - `LastProcessedCol`: Salva a coluna do último slot processado
  - `LastProcessedRow`: Salva a linha do último slot processado
  
- **Quando pausar (F9):** O script salva automaticamente a posição atual
- **Quando parar (Ctrl):** O script também salva a posição antes de cancelar
- **Ao iniciar (F8) novamente:** O script detecta se existe uma posição salva e oferece continuar de onde parou

**Benefícios:**
- ✅ Nunca mais perde progresso
- ✅ Pode pausar para atender algo urgente
- ✅ Pode parar e voltar depois
- ✅ Exibe mensagem informando a última posição

---

### 2. 🔄 Navegação Vertical (Coluna por Coluna)

**Problema anterior:**
- Script navegava horizontal (linha por linha)
- Linha 1: todos os 12 slots → Linha 2: todos os 12 slots → etc
- Não era eficiente para alguns layouts de cartas

**Solução implementada:**
- Mudança completa na lógica de loop
- Agora navega **verticalmente** (coluna por coluna):
  - **Coluna 1:** linha 1 → linha 2 → linha 3 → linha 4 → linha 5
  - **Coluna 2:** linha 1 → linha 2 → linha 3 → linha 4 → linha 5
  - **Coluna 3:** linha 1 → linha 2 → linha 3 → linha 4 → linha 5
  - ... até coluna 12

**Código modificado:**
```ahk
; ANTES (horizontal):
Loop, %InventoryRows% {          ; Para cada linha
    row := A_Index - 1
    Loop, %InventoryCols% {      ; Para cada coluna
        col := A_Index - 1
        ; processar slot...
    }
}

; DEPOIS (vertical):
Loop, %InventoryCols% {          ; Para cada coluna
    col := A_Index - 1
    Loop, %InventoryRows% {      ; Para cada linha
        row := A_Index - 1
        ; processar slot...
    }
}
```

**Benefícios:**
- ✅ Navegação mais intuitiva para inventários organizados em colunas
- ✅ Facilita organizar cartas por tipo em colunas
- ✅ Tooltip agora mostra "Coluna X/12 | Linha Y/5"

---

## 🔧 Melhorias Adicionais

### Mensagens Aprimoradas

**Tooltip durante execução:**
```
Trades: 15 | Coluna: 3/12 | Linha: 2/5
F9=Pausar | Ctrl=Parar
```

**Tooltip quando pausado:**
```
Loop PAUSADO
Última posição: Coluna 2, Linha 4
Pressione F9 para continuar
```

**Mensagem ao retomar:**
```
Retomando de onde parou!

Última posição: Coluna 2, Linha 4
Continuará da próxima posição.

Pressione OK para continuar!
```

**Mensagem ao finalizar com interrupção:**
```
Loop pausado/interrompido!

Total de trades realizados: 23
Última posição: Coluna 5, Linha 3

Pressione F8 novamente para continuar de onde parou.
```

---

## 📋 Alterações no Código

### Variáveis Globais Adicionadas

```ahk
; Variáveis para salvar posição quando pausado
global LastProcessedCol := -1  ; -1 indica que ainda não começou
global LastProcessedRow := -1
```

### Lógica de Retomada

```ahk
; Verificar se está retomando de onde parou
isResuming := (LastProcessedCol >= 0 && LastProcessedRow >= 0)

; Determinar de onde começar
startCol := isResuming ? LastProcessedCol : 0
startRow := isResuming ? (LastProcessedRow + 1) : 0

; Se a última linha da coluna foi processada, ir para próxima coluna
if (isResuming && startRow >= InventoryRows) {
    startCol++
    startRow := 0
}
```

### Salvamento Contínuo

```ahk
; Salvar posição processada após cada slot
LastProcessedCol := col
LastProcessedRow := row
```

### Salvamento ao Pausar

```ahk
; Verificar se foi pausado
while (LoopPaused) {
    ; Salvar a posição atual quando pausado
    LastProcessedCol := col
    LastProcessedRow := row
    ToolTip, Loop PAUSADO`nÚltima posição: Coluna %col%, Linha %row%`nPressione F9 para continuar
    Sleep, 100
}
```

### Reset ao Completar

```ahk
; Se completou tudo, resetar posições
if (LoopRunning) {
    LastProcessedCol := -1
    LastProcessedRow := -1
}
```

---

## 🔄 Fluxo de Execução Atualizado

### Primeira Execução (Normal)

1. Usuário pressiona **F8**
2. Script mostra mensagem de preparação
3. Inicializa variáveis: `LastProcessedCol = -1`, `LastProcessedRow = -1`
4. Começa do slot (Coluna 0, Linha 0)
5. Processa verticalmente: Col 0 → todas as linhas → Col 1 → etc

### Execução com Retomada

1. Usuário pressiona **F8** após ter pausado antes
2. Script detecta: `LastProcessedCol >= 0` e `LastProcessedRow >= 0`
3. Mostra mensagem: "Retomando de onde parou! Última posição: Coluna X, Linha Y"
4. Calcula próximo slot: `startRow = LastProcessedRow + 1`
5. Se última linha foi processada: `startCol++, startRow = 0`
6. Continua processamento do ponto salvo

---

## 🎮 Teclas de Controle (Atualizadas)

| Tecla | Função | Comportamento com Resume |
|-------|--------|--------------------------|
| **F8** | Iniciar/Retomar | Se houver posição salva, continua de onde parou |
| **F9** | Pausar/Continuar | Salva posição atual ao pausar |
| **Ctrl** | Parar completamente | Salva posição antes de parar |
| **F2** | Ver coordenadas | (sem mudança) |
| **F1** | Ajuda | (sem mudança) |
| **Ctrl+Esc** | Sair do script | (sem mudança) |

---

## 📂 Arquivos

### Backup Criado
- `TradeDivination_Loop_BACKUP.ahk` - Versão anterior (v2.0)

### Versão Atual
- `TradeDivination_Loop.ahk` - Versão nova (v3.0)

---

## ⚙️ Compatibilidade

**Não requer reconfiguração:**
- ✅ Todas as coordenadas permanecem iguais
- ✅ Delays permanecem os mesmos
- ✅ Funciona com as mesmas teclas
- ✅ Compatível com configurações existentes

**O que muda para o usuário:**
- Navegação agora é vertical (coluna por coluna)
- Pode pausar e continuar de onde parou
- Mensagens mais informativas

---

## 🧪 Como Testar

### Teste 1: Navegação Vertical

1. Coloque uma carta em cada slot da primeira coluna (5 cartas)
2. Execute o script (F8)
3. Observe que ele processa: (0,0) → (0,1) → (0,2) → (0,3) → (0,4)
4. Depois vai para coluna 2: (1,0) → (1,1) → etc

### Teste 2: Resume Funcional

1. Coloque 20 cartas no inventário
2. Inicie o script (F8)
3. Após 8 trades, pressione F9 para pausar
4. Observe o tooltip mostrando a última posição
5. Pressione F9 para continuar
6. Verifique que continua exatamente de onde parou
7. Pressione Ctrl para parar
8. Pressione F8 novamente
9. Verifique que oferece retomar de onde parou

### Teste 3: Completar Tudo

1. Encha o inventário completamente (60 slots)
2. Inicie o script
3. Aguarde processar tudo
4. Ao finalizar, verifique que a posição foi resetada (-1, -1)
5. Pressione F8 novamente, deve começar do zero

---

## 📝 Notas Técnicas

### Indexação
- Colunas e linhas são **zero-indexed** internamente (0-11 para colunas, 0-4 para linhas)
- Na interface de usuário, são mostradas como **1-indexed** (1-12 para colunas, 1-5 para linhas)

### Performance
- Não há impacto significativo de performance
- O salvamento contínuo da posição é praticamente instantâneo

### Estado Persistente
- As variáveis `LastProcessedCol` e `LastProcessedRow` persistem enquanto o script estiver rodando
- Se fechar o script (Ctrl+Esc), a posição é perdida
- Se apenas pausar ou parar com Ctrl, a posição é mantida

---

## ✅ Checklist de Implementação

- [x] Backup do script original criado
- [x] Variáveis de posição adicionadas
- [x] Lógica de navegação mudada de horizontal para vertical
- [x] Sistema de detecção de retomada implementado
- [x] Salvamento automático de posição ao pausar
- [x] Salvamento automático de posição ao parar
- [x] Mensagens de retomada adicionadas
- [x] Tooltip atualizado para mostrar coluna/linha
- [x] Reset de posição ao completar tudo
- [x] Mensagem de inicialização atualizada (v3.0)
- [x] Documentação criada

---

## 🚀 Versão

**v3.0 - Vertical + Resume**

Data: 30 de Novembro de 2025

