<# 
Proyecto Final Sistemas Operativos
Herramienta de administracion para data center - PowerShell / Windows
#>

$ErrorActionPreference = "Continue"

function Pause-Menu {
    Write-Host ""
    Read-Host "Presione Enter para volver al menu" | Out-Null
}

function Format-Bytes {
    param([Nullable[double]]$Value)

    if ($null -eq $Value) {
        return "0"
    }

    return ([Int64]$Value).ToString()
}

function Show-Header {
    Clear-Host
    Write-Host "==============================================="
    Write-Host " Herramienta de Administracion - Data Center"
    Write-Host " PowerShell / Windows"
    Write-Host "==============================================="
    Write-Host ""
}

function Show-Users {
    Show-Header
    Write-Host "Usuarios creados en el sistema y ultimo login"
    Write-Host ""

    try {
        Get-LocalUser | Sort-Object Name | ForEach-Object {
            [PSCustomObject]@{
                Usuario     = $_.Name
                Habilitado  = $_.Enabled
                UltimoLogin = if ($_.LastLogon) { $_.LastLogon } else { "Nunca" }
            }
        } | Format-Table -AutoSize
    }
    catch {
        Write-Host "No fue posible usar Get-LocalUser. Intentando consulta alternativa..."
        Get-CimInstance Win32_UserAccount -Filter "LocalAccount=True" |
            Sort-Object Name |
            Select-Object Name, Disabled, Domain |
            Format-Table -AutoSize

        Write-Host ""
        Write-Host "Nota: la consulta alternativa no siempre incluye la fecha de ultimo login."
    }

    Pause-Menu
}

function Show-Disks {
    Show-Header
    Write-Host "Discos y filesystems conectados"
    Write-Host ""

    Get-CimInstance Win32_LogicalDisk |
        Where-Object { $_.DriveType -in 2, 3, 4, 5 } |
        Sort-Object DeviceID |
        ForEach-Object {
            [PSCustomObject]@{
                Disco             = $_.DeviceID
                Nombre            = $_.VolumeName
                Filesystem        = $_.FileSystem
                Tipo              = switch ($_.DriveType) {
                    2 { "Removible" }
                    3 { "Local" }
                    4 { "Red" }
                    5 { "CD/DVD" }
                    default { "Otro" }
                }
                TamanoBytes       = Format-Bytes $_.Size
                EspacioLibreBytes = Format-Bytes $_.FreeSpace
            }
        } | Format-Table -AutoSize

    Pause-Menu
}

function Show-LargestFiles {
    Show-Header
    Write-Host "Diez archivos mas grandes"
    Write-Host ""

    $path = Read-Host "Ingrese el disco, filesystem o directorio a revisar (ejemplo: C:\Users)"

    if (-not (Test-Path -LiteralPath $path)) {
        Write-Host ""
        Write-Host "La ruta indicada no existe: $path"
        Pause-Menu
        return
    }

    Write-Host ""
    Write-Host "Buscando archivos. Esto puede tardar si la ruta es muy grande..."
    Write-Host ""

    Get-ChildItem -LiteralPath $path -Recurse -File -Force -ErrorAction SilentlyContinue |
        Sort-Object Length -Descending |
        Select-Object -First 10 |
        ForEach-Object {
            [PSCustomObject]@{
                TamanoBytes = $_.Length
                RutaCompleta = $_.FullName
            }
        } | Format-Table -Wrap -AutoSize

    Pause-Menu
}

function Show-Memory {
    Show-Header
    Write-Host "Memoria libre y swap/page file en uso"
    Write-Host ""

    $os = Get-CimInstance Win32_OperatingSystem
    $freeMemoryBytes = [Int64]$os.FreePhysicalMemory * 1024
    $totalMemoryBytes = [Int64]$os.TotalVisibleMemorySize * 1024
    $freeMemoryPercent = if ($totalMemoryBytes -gt 0) {
        [Math]::Round(($freeMemoryBytes / $totalMemoryBytes) * 100, 2)
    }
    else {
        0
    }

    $pageFiles = Get-CimInstance Win32_PageFileUsage -ErrorAction SilentlyContinue
    $allocatedSwapBytes = [Int64](($pageFiles | Measure-Object -Property AllocatedBaseSize -Sum).Sum) * 1MB
    $usedSwapBytes = [Int64](($pageFiles | Measure-Object -Property CurrentUsage -Sum).Sum) * 1MB
    $usedSwapPercent = if ($allocatedSwapBytes -gt 0) {
        [Math]::Round(($usedSwapBytes / $allocatedSwapBytes) * 100, 2)
    }
    else {
        0
    }

    [PSCustomObject]@{
        MemoriaLibreBytes       = $freeMemoryBytes
        MemoriaLibrePorcentaje  = "$freeMemoryPercent%"
        SwapPageFileUsadoBytes  = $usedSwapBytes
        SwapPageFileUsadoPorcen = "$usedSwapPercent%"
    } | Format-List

    Pause-Menu
}

function Backup-ToUsb {
    Show-Header
    Write-Host "Backup de directorio a memoria USB"
    Write-Host ""

    $source = Read-Host "Ingrese el directorio origen que desea respaldar"

    if (-not (Test-Path -LiteralPath $source -PathType Container)) {
        Write-Host ""
        Write-Host "El directorio origen no existe: $source"
        Pause-Menu
        return
    }

    Write-Host ""
    Write-Host "Unidades removibles detectadas:"
    Get-CimInstance Win32_LogicalDisk -Filter "DriveType=2" |
        Select-Object DeviceID, VolumeName, FileSystem, Size, FreeSpace |
        Format-Table -AutoSize

    Write-Host ""
    $usbPath = Read-Host "Ingrese la ruta destino en la USB (ejemplo: E:\Backups)"

    if (-not (Test-Path -LiteralPath $usbPath -PathType Container)) {
        Write-Host ""
        Write-Host "La ruta destino no existe: $usbPath"
        Pause-Menu
        return
    }

    $timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $backupRoot = Join-Path -Path $usbPath -ChildPath "backup_$timestamp"
    $dataDestination = Join-Path -Path $backupRoot -ChildPath "archivos"
    $catalogPath = Join-Path -Path $backupRoot -ChildPath "catalogo.csv"

    New-Item -ItemType Directory -Path $dataDestination -Force | Out-Null

    Write-Host ""
    Write-Host "Copiando archivos..."
    Get-ChildItem -LiteralPath $source -Force -ErrorAction SilentlyContinue |
        Copy-Item -Destination $dataDestination -Recurse -Force -ErrorAction SilentlyContinue

    Write-Host "Generando catalogo..."
    Get-ChildItem -LiteralPath $source -Recurse -File -Force -ErrorAction SilentlyContinue |
        Select-Object FullName, LastWriteTime |
        Export-Csv -Path $catalogPath -NoTypeInformation -Encoding UTF8

    Write-Host ""
    Write-Host "Backup completado."
    Write-Host "Carpeta del backup: $backupRoot"
    Write-Host "Catalogo generado: $catalogPath"

    Pause-Menu
}

function Show-Menu {
    do {
        Show-Header
        Write-Host "1. Desplegar usuarios y fecha/hora de ultimo login"
        Write-Host "2. Desplegar filesystems o discos conectados"
        Write-Host "3. Desplegar los diez archivos mas grandes de una ruta"
        Write-Host "4. Desplegar memoria libre y swap/page file en uso"
        Write-Host "5. Hacer backup de un directorio a una memoria USB"
        Write-Host "0. Salir"
        Write-Host ""

        $option = Read-Host "Seleccione una opcion"

        switch ($option) {
            "1" { Show-Users }
            "2" { Show-Disks }
            "3" { Show-LargestFiles }
            "4" { Show-Memory }
            "5" { Backup-ToUsb }
            "0" { Write-Host "Saliendo de la herramienta..." }
            default {
                Write-Host ""
                Write-Host "Opcion invalida. Intente nuevamente."
                Pause-Menu
            }
        }
    } while ($option -ne "0")
}

Show-Menu
