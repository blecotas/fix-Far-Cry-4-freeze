$ErrorActionPreference = "SilentlyContinue"
$host.UI.RawUI.WindowTitle = "FC4 Optimizer - by Blecotas"

function Write-Color {
    param([string]$text, [ConsoleColor]$color = "White")
    Write-Host $text -ForegroundColor $color
}

function Draw-Header {
    Clear-Host
    Write-Color ""
    Write-Color "  ######    ####   ##  ##    ####   ######  ##  ##  ##" "DarkYellow"
    Write-Color "  ##       ##  ##  ##  ##   ##  ##    ##    ##  ### ##" "DarkYellow"
    Write-Color "  ####     ######  ######   ##        ##    ##  ######" "DarkYellow"
    Write-Color "  ##       ##  ##  ##  ##   ##  ##    ##    ##  ## ###" "DarkYellow"
    Write-Color "  ##       ##  ##  ##  ##    ####   ######  ##  ##  ##" "DarkYellow"
    Write-Color ""
    Write-Color "          CRY 4  //  CPU OPTIMIZER  //  v1.0" "Gray"
    Write-Color ""
    Write-Color "  --------------------------------------------------------" "DarkGray"
    Write-Host  "                    " -NoNewline
    Write-Host  "powered by " -NoNewline -ForegroundColor DarkGray
    Write-Host  "BLECOTAS" -ForegroundColor DarkRed
    Write-Color "  --------------------------------------------------------" "DarkGray"
    Write-Color ""
}

function Draw-Problem {
    Write-Color "  PROBLEMA RILEVATO:" "Yellow"
    Write-Color ""
    Write-Color "  Far Cry 4 e' stato sviluppato nel 2014 per CPU a 4 core" "Gray"
    Write-Color "  fisici. Su processori moderni con HyperThreading (es." "Gray"
    Write-Color "  i7-4770: 4 core / 8 thread) il motore di gioco va in" "Gray"
    Write-Color "  deadlock sul thread di rendering ogni 20 secondi." "Gray"
    Write-Color ""
    Write-Color "  Ubisoft Connect reimposta l'affinita' CPU a 255 (tutti" "Gray"
    Write-Color "  gli 8 thread) continuamente durante il gioco, causando" "Gray"
    Write-Color "  freeze periodici con audio che continua." "Gray"
    Write-Color ""
    Write-Color "  SOLUZIONE: forzare affinita' 0x55 (4 core fisici, no HT)" "Cyan"
    Write-Color "  e mantenerla contro i reset di Ubisoft Connect." "Cyan"
    Write-Color ""
    Write-Color "  --------------------------------------------------------" "DarkGray"
    Write-Color ""
}

function Draw-Status {
    param(
        [string]$line1,
        [ConsoleColor]$color1 = "White",
        [string]$line2 = "",
        [ConsoleColor]$color2 = "Gray"
    )
    Write-Host "  " -NoNewline
    Write-Host $line1 -ForegroundColor $color1
    if ($line2 -ne "") {
        Write-Host "  " -NoNewline
        Write-Host $line2 -ForegroundColor $color2
    }
}

# --- MAIN ---

Draw-Header
Draw-Problem

Write-Color "  STATO:" "Yellow"
Write-Color ""

$interventions = 0
$fc4Running    = $false
$announced     = $false

while ($true) {
    $p = Get-Process FarCry4 -ErrorAction SilentlyContinue

    if ($p) {
        if (-not $announced) {
            Draw-Status "[OK] Far Cry 4 rilevato (PID $($p.Id))" "Green"
            Draw-Status "     Ottimizzazione attiva - buona partita!" "DarkGreen"
            Write-Color ""
            $announced  = $true
            $fc4Running = $true
        }

        $current = [int]$p.ProcessorAffinity
        if ($current -ne 85) {
            $p.ProcessorAffinity = 0x55
            $p.PriorityClass     = "High"
            $interventions++
            Draw-Status "[$(Get-Date -Format 'HH:mm:ss')] Ubisoft ha resettato l'affinita' ($current -> 85) - corretto. [interventi: $interventions]" "DarkYellow"
        }
    } else {
        if ($fc4Running) {
            Write-Color ""
            Draw-Status "[$(Get-Date -Format 'HH:mm:ss')] Far Cry 4 chiuso." "Gray"
            Draw-Status "     Interventi totali: $interventions" "DarkGray"
            Draw-Status "     Puoi chiudere questa finestra." "DarkGray"
            Write-Color ""
            Write-Host  "  " -NoNewline
            Write-Host  "powered by " -NoNewline -ForegroundColor DarkGray
            Write-Host  "BLECOTAS" -ForegroundColor DarkRed
            Write-Color ""
            $fc4Running = $false
            $announced  = $false
            $interventions = 0
        } elseif (-not $announced) {
            Draw-Status "[$(Get-Date -Format 'HH:mm:ss')] In attesa di Far Cry 4..." "DarkGray"
            Draw-Status "     Avvia il gioco normalmente da Steam." "DarkGray"
            $announced = $true
        }
    }

    Start-Sleep -Seconds 5
}
