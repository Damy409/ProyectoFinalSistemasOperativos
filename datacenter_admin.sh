#!/usr/bin/env bash

# Proyecto Final Sistemas Operativos
# Herramienta de administracion para data center - Bash / Linux

pause_menu() {
    echo
    read -r -p "Presione Enter para volver al menu..." || true
}

show_header() {
    clear 2>/dev/null || true
    echo "==============================================="
    echo " Herramienta de Administracion - Data Center"
    echo " Bash / Linux"
    echo "==============================================="
    echo
}

show_users() {
    show_header
    echo "Usuarios creados en el sistema y ultimo login"
    echo

    if command -v lastlog >/dev/null 2>&1; then
        lastlog
    elif command -v getent >/dev/null 2>&1; then
        printf "%-30s %-30s\n" "Usuario" "Ultimo login"
        getent passwd | cut -d: -f1 | while read -r user; do
            last_login=$(last -n 1 "$user" 2>/dev/null | head -n 1)
            if [ -z "$last_login" ]; then
                last_login="Nunca o no registrado"
            fi
            printf "%-30s %-30s\n" "$user" "$last_login"
        done
    else
        printf "%-30s %-30s\n" "Usuario" "Ultimo login"
        cut -d: -f1 /etc/passwd | while read -r user; do
            printf "%-30s %-30s\n" "$user" "No disponible"
        done
    fi

    pause_menu
}

show_disks() {
    show_header
    echo "Discos y filesystems conectados"
    echo

    if df -B1 --output=source,target,fstype,size,avail >/dev/null 2>&1; then
        df -B1 --output=source,target,fstype,size,avail
    else
        echo "Filesystem                         Montado_en                Tamano_bytes        Libre_bytes"
        df -kP | awk 'NR > 1 { printf "%-35s %-25s %-18d %-18d\n", $1, $6, $2 * 1024, $4 * 1024 }'
    fi

    pause_menu
}

show_largest_files() {
    show_header
    echo "Diez archivos mas grandes"
    echo

    read -r -p "Ingrese el disco, filesystem o directorio a revisar (ejemplo: /home): " path

    if [ ! -d "$path" ]; then
        echo
        echo "La ruta indicada no existe o no es un directorio: $path"
        pause_menu
        return
    fi

    echo
    echo "Buscando archivos. Esto puede tardar si la ruta es muy grande..."
    echo
    printf "%-18s %s\n" "Tamano_bytes" "Ruta_completa"

    find "$path" -type f -printf '%s\t%p\n' 2>/dev/null |
        sort -nr |
        head -n 10 |
        awk -F '\t' '{ printf "%-18s %s\n", $1, $2 }'

    pause_menu
}

show_memory() {
    show_header
    echo "Memoria libre y swap en uso"
    echo

    if command -v free >/dev/null 2>&1; then
        mem_line=$(free -b | awk '/^Mem:/ { print $2, $7 }')
        swap_line=$(free -b | awk '/^Swap:/ { print $2, $3 }')

        total_mem=$(echo "$mem_line" | awk '{ print $1 }')
        available_mem=$(echo "$mem_line" | awk '{ print $2 }')
        total_swap=$(echo "$swap_line" | awk '{ print $1 }')
        used_swap=$(echo "$swap_line" | awk '{ print $2 }')
    else
        total_mem=$(awk '/^MemTotal:/ { print $2 * 1024 }' /proc/meminfo)
        available_mem=$(awk '/^MemAvailable:/ { print $2 * 1024 }' /proc/meminfo)
        total_swap=$(awk '/^SwapTotal:/ { print $2 * 1024 }' /proc/meminfo)
        used_swap=$(awk '
            /^SwapTotal:/ { total = $2 * 1024 }
            /^SwapFree:/ { free = $2 * 1024 }
            END { print total - free }
        ' /proc/meminfo)
    fi

    mem_percent=$(awk -v available="$available_mem" -v total="$total_mem" 'BEGIN { if (total > 0) printf "%.2f", (available / total) * 100; else printf "0.00" }')
    swap_percent=$(awk -v used="$used_swap" -v total="$total_swap" 'BEGIN { if (total > 0) printf "%.2f", (used / total) * 100; else printf "0.00" }')

    printf "%-35s %s\n" "Memoria libre/disponible bytes:" "$available_mem"
    printf "%-35s %s%%\n" "Memoria libre/disponible porcentaje:" "$mem_percent"
    printf "%-35s %s\n" "Swap usado bytes:" "$used_swap"
    printf "%-35s %s%%\n" "Swap usado porcentaje:" "$swap_percent"

    pause_menu
}

backup_to_usb() {
    show_header
    echo "Backup de directorio a memoria USB"
    echo

    read -r -p "Ingrese el directorio origen que desea respaldar: " source_dir

    if [ ! -d "$source_dir" ]; then
        echo
        echo "El directorio origen no existe: $source_dir"
        pause_menu
        return
    fi

    echo
    echo "Dispositivos y puntos de montaje detectados:"
    if command -v lsblk >/dev/null 2>&1; then
        lsblk -o NAME,SIZE,TYPE,RM,TRAN,MOUNTPOINT
    else
        df -h
    fi

    echo
    read -r -p "Ingrese la ruta de destino en la USB (ejemplo: /media/usuario/USB/backups): " usb_path

    if [ ! -d "$usb_path" ]; then
        echo
        echo "La ruta destino no existe: $usb_path"
        pause_menu
        return
    fi

    timestamp=$(date +"%Y%m%d_%H%M%S")
    backup_root="$usb_path/backup_$timestamp"
    data_destination="$backup_root/archivos"
    catalog_path="$backup_root/catalogo.csv"

    mkdir -p "$data_destination"

    echo
    echo "Copiando archivos..."
    cp -a "$source_dir"/. "$data_destination"/ 2>/dev/null

    echo "Generando catalogo..."
    printf "ruta_completa,ultima_modificacion\n" > "$catalog_path"
    find "$source_dir" -type f -print0 2>/dev/null | while IFS= read -r -d '' file; do
        modification_date=$(stat -c '%y' "$file" 2>/dev/null)
        escaped_file=$(printf '%s' "$file" | sed 's/"/""/g')
        escaped_date=$(printf '%s' "$modification_date" | sed 's/"/""/g')
        printf '"%s","%s"\n' "$escaped_file" "$escaped_date" >> "$catalog_path"
    done

    echo
    echo "Backup completado."
    echo "Carpeta del backup: $backup_root"
    echo "Catalogo generado: $catalog_path"

    pause_menu
}

show_menu() {
    option=""

    while [ "$option" != "0" ]; do
        show_header
        echo "1. Desplegar usuarios y fecha/hora de ultimo login"
        echo "2. Desplegar filesystems o discos conectados"
        echo "3. Desplegar los diez archivos mas grandes de una ruta"
        echo "4. Desplegar memoria libre y swap en uso"
        echo "5. Hacer backup de un directorio a una memoria USB"
        echo "0. Salir"
        echo
        if ! read -r -p "Seleccione una opcion: " option; then
            echo
            echo "Entrada finalizada. Saliendo de la herramienta..."
            break
        fi

        case "$option" in
            1) show_users ;;
            2) show_disks ;;
            3) show_largest_files ;;
            4) show_memory ;;
            5) backup_to_usb ;;
            0) echo "Saliendo de la herramienta..." ;;
            *)
                echo
                echo "Opcion invalida. Intente nuevamente."
                pause_menu
                ;;
        esac
    done
}

show_menu
