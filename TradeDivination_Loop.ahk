;
; Trade Divination Cards - Loop Simples de Cliques
; Apenas repete: Clicar na carta → Trade → Pegar recompensa
;

#SingleInstance force
#NoEnv
#Persistent
#IfWinActive, Path of Exile ahk_class POEWindowClass

SetBatchLines, -1
CoordMode, Mouse, Screen
CoordMode, Pixel, Screen

; ============================================
; CONFIGURAÇÃO - AJUSTE ESTAS 3 COORDENADAS!
; ============================================

; 1. Posição da PRIMEIRA carta (centro do primeiro slot)
global FirstCardX := 1725
global FirstCardY := 815

; Tamanho de cada slot do inventário (medido centro a centro)
global SlotWidth := 73
global SlotHeight := 73

; Grade do inventário (12 colunas x 5 linhas no PoE)
global InventoryCols := 12
global InventoryRows := 5

; 2. Posição do botão "Trade" na janela de trade
global TradeButtonX := 846
global TradeButtonY := 976

; 3. Posição da recompensa (onde clicar para pegar o item)
global RewardX := 831
global RewardY := 598

; Delays (ajuste se estiver rápido/lento demais)
global DelayAfterClickCard := 150      ; Delay após clicar na carta
global DelayAfterTrade := 200          ; Delay após clicar em Trade
global DelayAfterReward := 150         ; Delay após pegar recompensa
global DelayBetweenLoops := 100        ; Delay entre cada loop completo

; ============================================
; HOTKEYS
; ============================================

F8::StartTradeLoop()       ; F8 = Iniciar loop de trade
F9::PauseLoop()            ; F9 = Pausar/Continuar
^Esc::ExitApp              ; Ctrl+Esc = Sair do script
F1::ShowHelp()             ; F1 = Ajuda

; ============================================
; VARIÁVEIS GLOBAIS
; ============================================

global LoopRunning := false
global LoopPaused := false
global TotalTraded := 0

; Variáveis para salvar posição quando pausado
global LastProcessedCol := -1  ; -1 indica que ainda não começou
global LastProcessedRow := -1

; ============================================
; FUNÇÕES PRINCIPAIS
; ============================================

StartTradeLoop() {
    global LoopRunning, LoopPaused, TotalTraded, LastProcessedCol, LastProcessedRow
    
    IfWinNotActive, Path of Exile ahk_class POEWindowClass
    {
        MsgBox, 48, Aviso, Path of Exile não está ativo!
        return
    }
    
    if (LoopRunning) {
        MsgBox, 64, Aviso, Loop já está rodando!`nPressione F9 para pausar.
        return
    }
    
    ; Verificar se está retomando de onde parou
    isResuming := (LastProcessedCol >= 0 && LastProcessedRow >= 0)
    
    if (!isResuming) {
        MsgBox, 64, Iniciar Loop de Trade, 
        (
        PREPARAÇÃO:
        
        ✓ Cartas divination COMPLETAS no inventário
        ✓ Janela de trade com Lilly Roth ABERTA
        ✓ Cursor está dentro da janela do Path of Exile
        
        O script irá processar TODO O INVENTÁRIO:
        NAVEGAÇÃO VERTICAL (coluna por coluna):
        - Coluna 1: linhas 1→5
        - Coluna 2: linhas 1→5
        - Coluna 3: linhas 1→5
        - ... até coluna 12
        
        1. Ctrl+Click na carta (vai direto pra janela)
        2. Click no botão Trade
        3. Ctrl+Click na recompensa (vai direto pro inventário)
        4. Repetir para o próximo slot
        
        ✓ Usa Ctrl+Click (QOL do PoE)
        ✓ Randomiza cliques (anti-detecção)
        ✓ Salva posição ao pausar (continua de onde parou)
        
        ⚠️ Se não houver carta em um slot, ele tentará mesmo assim
        (não é problema, só clica no vazio)
        
        Para PARAR: Pressione F9 ou Ctrl
        
        Pressione OK para iniciar!
        )
    } else {
        MsgBox, 64, Retomar Loop, 
        (
        Retomando de onde parou!
        
        Última posição: Coluna %LastProcessedCol%, Linha %LastProcessedRow%
        Continuará da próxima posição.
        
        Pressione OK para continuar!
        )
    }
    
    LoopRunning := true
    LoopPaused := false
    
    if (!isResuming) {
        TotalTraded := 0
        LastProcessedCol := -1
        LastProcessedRow := -1
        ToolTip, Loop iniciado! Navegacao VERTICAL (coluna por coluna)...
    } else {
        ToolTip, Retomando loop...
    }
    Sleep, 1500
    
    ; Determinar de onde começar
    startCol := isResuming ? LastProcessedCol : 0
    startRow := isResuming ? (LastProcessedRow + 1) : 0
    
    ; Se a última linha da coluna foi processada, ir para próxima coluna
    if (isResuming && startRow >= InventoryRows) {
        startCol++
        startRow := 0
    }
    
    ; Loop por todas as COLUNAS primeiro (navegação VERTICAL)
    Loop, %InventoryCols% {
        col := A_Index - 1
        
        ; Pular colunas já processadas
        if (col < startCol)
            continue
        
        ; Determinar linha inicial
        initialRow := (col = startCol) ? startRow : 0
        
        Loop, %InventoryRows% {
            row := A_Index - 1
            
            ; Pular linhas já processadas
            if (col = startCol && row < initialRow)
                continue
            
            if (!LoopRunning)
                break
                
            ; Verificar se foi pausado
            while (LoopPaused) {
                ; Salvar a posição atual quando pausado
                LastProcessedCol := col
                LastProcessedRow := row
                displayCol := col + 1
                displayRow := row + 1
                pauseMsg := "Loop PAUSADO" . "`n" . "Posicao: Col " . displayCol . " / Lin " . displayRow . "`n" . "Pressione F9 para continuar"
                ToolTip, %pauseMsg%
                Sleep, 100
            }
            
            ; Verificar se Ctrl está pressionado (cancelar)
            if (GetKeyState("Ctrl", "P")) {
                ; Salvar posição antes de cancelar
                LastProcessedCol := col
                LastProcessedRow := row
                displayCol := col + 1
                displayRow := row + 1
                cancelMsg := "Loop CANCELADO" . "`n" . "Posicao salva: Col " . displayCol . " / Lin " . displayRow
                ToolTip, %cancelMsg%
                Sleep, 2000
                ToolTip
                LoopRunning := false
                break
            }
            
            ; Calcular posição da carta atual com randomização anti-detecção
            Random, randX, -4, 4
            Random, randY, -4, 4
            currentX := FirstCardX + (col * SlotWidth) + randX
            currentY := FirstCardY + (row * SlotHeight) + randY
            
            ; ===== PASSO 1: Ctrl+Click na carta (vai direto pra janela de trade) =====
            MouseMove, %currentX%, %currentY%, 0
            Sleep, 50
            Send, ^{Click}
            Sleep, %DelayAfterClickCard%
            
            ; ===== PASSO 2: Click no botão Trade =====
            Random, randX, -4, 4
            Random, randY, -4, 4
            tradeX := TradeButtonX + randX
            tradeY := TradeButtonY + randY
            MouseMove, %tradeX%, %tradeY%, 0
            Sleep, 50
            Click
            Sleep, %DelayAfterTrade%
            
            ; ===== PASSO 3: Ctrl+Click na recompensa (vai direto pro inventário) =====
            Random, randX, -4, 4
            Random, randY, -4, 4
            rewX := RewardX + randX
            rewY := RewardY + randY
            MouseMove, %rewX%, %rewY%, 0
            Sleep, 50
            Send, ^{Click}
            Sleep, %DelayAfterReward%
            
            ; Salvar posição processada
            LastProcessedCol := col
            LastProcessedRow := row
            
            TotalTraded++
            slotInfo := "Trades: " . TotalTraded . " | Coluna: " . (col + 1) . "/" . InventoryCols . " | Linha: " . (row + 1) . "/" . InventoryRows . "`n" . "F9=Pausar | Ctrl=Parar"
            ToolTip, %slotInfo%
            
            ; Delay entre loops
            Sleep, %DelayBetweenLoops%
        }
        
        if (!LoopRunning)
            break
    }
    
    ; Se completou tudo, resetar posições
    if (LoopRunning) {
        LastProcessedCol := -1
        LastProcessedRow := -1
    }
    
    LoopRunning := false
    ToolTip
    
    if (LastProcessedCol = -1) {
        MsgBox, 64, Loop Finalizado, 
        (
        Trade concluído!
        
        Total de trades realizados: %TotalTraded%
        
        Pressione F8 novamente para fazer mais trades.
        )
    } else {
        MsgBox, 64, Loop Interrompido, 
        (
        Loop pausado/interrompido!
        
        Total de trades realizados: %TotalTraded%
        Última posição: Coluna %LastProcessedCol%, Linha %LastProcessedRow%
        
        Pressione F8 novamente para continuar de onde parou.
        )
    }
}

PauseLoop() {
    global LoopRunning, LoopPaused
    
    if (!LoopRunning) {
        MsgBox, 48, Aviso, Nenhum loop está rodando!
        return
    }
    
    LoopPaused := !LoopPaused
    
    if (LoopPaused) {
        ToolTip, Loop PAUSADO - Pressione F9 para continuar
    } else {
        ToolTip, Loop RETOMADO
        Sleep, 1000
    }
}

ShowHelp() {
    MsgBox, 64, Ajuda - Trade Loop,
    (
    === COMO CONFIGURAR ===
    
    1. Abra o Window Spy:
       C:\Program Files\AutoHotkey\WindowSpy.ahk
    
    2. No Path of Exile, abra a janela de trade com Lilly
    
    3. Anote 3 coordenadas (X e Y):
       
       a) Posição de uma carta no seu inventário
          → Sempre use a MESMA posição
          → Exemplo: primeira carta = 1300, 600
       
       b) Posição do botão "Trade" 
          → O botão que confirma o trade
          → Exemplo: 960, 520
       
       c) Posição da recompensa
          → Onde aparece o item que você recebe
          → Exemplo: 960, 450
    
    4. Edite este arquivo e coloque as coordenadas:
       
       global CardX := 1300          ; ← Sua coord X
       global CardY := 600           ; ← Sua coord Y
       
       global TradeButtonX := 960    ; ← Sua coord X
       global TradeButtonY := 520    ; ← Sua coord Y
       
       global RewardX := 960         ; ← Sua coord X
       global RewardY := 450         ; ← Sua coord Y
    
    5. Salve e recarregue o script
    
    === COMO USAR ===
    
    1. Coloque cartas divination COMPLETAS no inventário
       (na posição que você configurou)
    
    2. Clique em Lilly Roth
    
    3. Selecione "Trade Divination Cards"
    
    4. Pressione F8
    
    5. O script fará os trades automaticamente!
    
    === TECLAS ===
    
    F8 = Iniciar loop
    F9 = Pausar/Continuar
    Ctrl (manter pressionado) = Parar
    F1 = Esta ajuda
    Ctrl+Esc = Fechar script
    
    === DICAS ===
    
    • Organize as cartas na MESMA posição sempre
    • Se estiver rápido demais, aumente os delays
    • Se estiver lento, diminua os delays
    • Teste com 2-3 cartas primeiro!
    )
}

; ============================================
; FUNÇÃO PARA DESCOBRIR COORDENADAS
; ============================================

F2::ShowCoordinates()

ShowCoordinates() {
    MouseGetPos, mx, my
    ToolTip, Coordenadas:`nX: %mx%`nY: %my%`n`nPressione F2 novamente para atualizar
}

; ============================================
; INICIALIZAÇÃO
; ============================================

MsgBox, 64, Trade Divination Loop v3.0 - Vertical + Resume,
(
Script carregado! ✓

═══════════════════════════════════

🎯 MODO AUTOMÁTICO VERTICAL:

Processa TODO o inventário automaticamente!
Navegação COLUNA POR COLUNA (vertical):
- Coluna 1: linhas 1→5
- Coluna 2: linhas 1→5  
- Coluna 3: linhas 1→5
- ... até coluna 12

✨ NOVA FUNCIONALIDADE:
Salva posição ao pausar!
Continue exatamente de onde parou!

═══════════════════════════════════

COMO USAR:

1. Encha o inventário com cartas completas
2. Abra janela de trade com Lilly
3. Pressione F8
4. Aguarde processar tudo!

═══════════════════════════════════

TECLAS:

F8 = Iniciar/Retomar (continua de onde parou!)
F9 = Pausar/Continuar
Ctrl = Parar (salva posição)
F2 = Ver coordenadas
Ctrl+Esc = Sair

═══════════════════════════════════

⚠️ Se precisar ajustar o tamanho dos slots,
   edite SlotWidth e SlotHeight no arquivo!
)

return

; ============================================
; FIM DO SCRIPT
; ============================================

