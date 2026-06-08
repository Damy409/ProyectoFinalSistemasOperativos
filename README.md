# Proyecto Final Sistemas Operativos

### Damy Villegas - A00398942

Herramientas de administracion para un data center, desarrolladas en dos versiones:

- `datacenter_admin.ps1`: herramienta para Windows usando PowerShell.
- `datacenter_admin.sh`: herramienta para Linux usando Bash.

Cada herramienta despliega un menu interactivo con las cinco opciones solicitadas en el proyecto.

## Objetivo del proyecto

El objetivo es crear dos aplicaciones de consola que ayuden a un administrador de data center a consultar informacion importante del sistema operativo:

1. Usuarios creados en el sistema y fecha/hora de su ultimo login.
2. Discos o filesystems conectados, con tamano y espacio libre en bytes.
3. Los diez archivos mas grandes dentro de un disco o filesystem indicado por el usuario.
4. Memoria libre y swap en uso, en bytes y porcentaje.
5. Backup de un directorio hacia una memoria USB, incluyendo un catalogo de archivos con su fecha de ultima modificacion.

Estas funciones estan relacionadas con temas vistos en Sistemas Operativos: usuarios, procesos de administracion, memoria principal, memoria virtual, almacenamiento masivo, subsistema de I/O e interfaz del sistema de archivos.

## Funcionalidades

La herramienta permite:

- Consultar usuarios locales y su último inicio de sesión.
- Visualizar discos y filesystems conectados.
- Identificar los diez archivos más grandes de una ruta especificada.
- Consultar memoria RAM libre y uso de memoria virtual (swap/page file).
- Realizar copias de seguridad con generación automática de catálogo.


## Como ejecutar la herramienta PowerShell

La herramienta PowerShell esta pensada para Windows.

1. Abrir PowerShell.
2. Entrar a la carpeta del proyecto:

En mi caso:

```powershell
cd "C:\Users\Damy\Desktop\FINALOPERATIVOS\ProyectoFinalSistemasOperativos"
```

3. En dado caso que Windows no permita ejecutar scripts, habilitar temporalmente la ejecucion solo para la sesion actual:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

4. Ejecutar el script:

```powershell
.\datacenter_admin.ps1
```

## Como ejecutar la herramienta Bash

La herramienta Bash esta pensada para Linux. Tambien puede abrirse desde Git Bash en Windows, pero algunas opciones dependen de comandos tipicos de Linux como `df`, `free`, `lsblk`, `lastlog` y `find`.

En Linux, en mi caso ejecutar los siguientes comandos:

```bash
cd ~/Desktop/FINALOPERATIVOS/ProyectoFinalSistemasOperativos
chmod +x datacenter_admin.sh
./datacenter_admin.sh
```

Si no se quiere cambiar permisos, tambien se puede ejecutar asi:

```bash
bash datacenter_admin.sh
```

## Explicacion general del menu

Ambas herramientas usan un ciclo principal que muestra un menu, lee la opcion del usuario y ejecuta una funcion segun la opcion elegida.

El flujo general es:

1. Mostrar titulo y opciones.
2. Pedir una opcion.
3. Validar la opcion.
4. Ejecutar la funcion correspondiente.
5. Pausar para que el usuario lea el resultado.
6. Volver al menu hasta que el usuario seleccione salir.

## Funcionalidades implementadas

### Opción 1: Usuarios y último login

Permite visualizar los usuarios registrados en el sistema junto con la fecha y hora de su último inicio de sesión.

**Conceptos relacionados:**

- Administración de usuarios.
- Seguridad y autenticación.
- Auditoría de accesos.

---

### Opción 2: Discos o filesystems conectados

Muestra los discos o sistemas de archivos disponibles, incluyendo:

- Nombre o identificador.
- Tipo de filesystem.
- Tamaño total.
- Espacio libre disponible.

**Conceptos relacionados:**

- Sistemas de archivos.
- Almacenamiento masivo.
- Gestión de recursos.

---

### Opción 3: Diez archivos más grandes

Permite identificar los diez archivos de mayor tamaño dentro de una ruta especificada por el usuario.

La salida incluye:

- Nombre del archivo.
- Ruta completa.
- Tamaño.

**Conceptos relacionados:**

- Jerarquía de directorios.
- Administración del almacenamiento.
- Optimización del uso del disco.

---

### Opción 4: Memoria libre y swap/page file

Muestra información sobre:

- Memoria RAM libre.
- Porcentaje de memoria disponible.
- Espacio de swap o page file utilizado.
- Porcentaje de utilización.

**Conceptos relacionados:**

- Memoria principal.
- Memoria virtual.
- Gestión de memoria.

---

### Opción 5: Backup a memoria USB

Permite realizar una copia de seguridad de un directorio seleccionado por el usuario.

La herramienta:

- Copia todos los archivos y subdirectorios.
- Genera una carpeta de respaldo con fecha y hora.
- Crea un archivo `catalogo.csv` que contiene:
  - Nombre del archivo.
  - Fecha de última modificación.

**Conceptos relacionados:**

- Sistemas de archivos.
- Almacenamiento masivo.
- Operaciones de entrada/salida (I/O).
- Recuperación y protección de información.

---

## Pruebas realizadas

Se verificó el correcto funcionamiento de todas las funcionalidades implementadas:

- Listado de usuarios y último inicio de sesión.
- Consulta de discos y espacio disponible.
- Búsqueda de los diez archivos más grandes.
- Consulta de memoria libre y uso de swap/page file.
- Generación de copias de seguridad y catálogo CSV.

