# GymFit Manager · Tarea 11: Distribución de la aplicación

**Alumno:** Mauro Rodríguez Ponce
**Módulo:** Desarrollo de Interfaces · Tema 11 · Distribución de aplicaciones

GymFit Manager es la aplicación de escritorio (JavaFX) rediseñada en la Tarea 6-7. En esta tarea se empaqueta, se firma, se convierte en ejecutable de Windows y se distribuye con un instalador con asistente.

## Enlaces de descarga

| Archivo | Enlace |
|---|---|
| Instalador de Windows | [GymFitManager_Setup.exe](https://github.com/MauroRodriguezPonce/Tarea-11-Distribuci-n-de-la-aplicaci-n-GymFit-Manager-empaquetado-firma-e-instalador-/releases/download/v1.0/GymFitManager_Setup.exe) |
| JAR firmado | [GymFitManager.jar](https://github.com/MauroRodriguezPonce/Tarea-11-Distribuci-n-de-la-aplicaci-n-GymFit-Manager-empaquetado-firma-e-instalador-/releases/download/v1.0/GymFitManager.jar) |

## Requisitos

- Windows 10/11 de 64 bits.
- **Java 21 o superior (JRE)** instalado. Las librerías de JavaFX ya van dentro del JAR.

---

## 1. JAR ejecutable

Para generar un JAR que se pueda ejecutar con doble clic o con `java -jar` he usado Maven con el plugin `maven-shade-plugin`, configurado en el [`pom.xml`](pom.xml). Este plugin crea un único JAR que incluye las clases de la aplicación, los ficheros FXML, la hoja de estilos CSS y las librerías de JavaFX.

La clase con el método `main` indicada en el manifiesto es `gymfit.Launcher`, que simplemente llama a `gymfit.Main`. Hace falta esta clase intermedia porque, si la clase principal extiende `Application` (como `Main`), Java intenta arrancarla como una aplicación JavaFX modular y da el error *"JavaFX runtime components are missing"* cuando JavaFX va dentro del JAR.

Además, el plugin excluye los ficheros `.SF`, `.DSA` y `.RSA` de las librerías, para que no choquen con la firma que se añade después.

Comando de construcción: `mvn clean package` → genera `target/GymFitManager.jar`.
Ejecución: `java -jar GymFitManager.jar` o doble clic.

Al construir, Maven muestra avisos de recursos solapados entre librerías; no son errores (la construcción termina con `BUILD SUCCESS`). Al arrancar, JavaFX muestra avisos sobre acceso nativo en consola, que tampoco impiden que la aplicación funcione.

![Compilación correcta](capturas/01-build.png)
![JAR ejecutándose](capturas/02-jar-ejecutando.png)

## 2. Firma digital con jarsigner

Comandos usados (la contraseña se escribe cuando el programa la pide, no aparece en ningún comando):

```
keytool -genkeypair -alias gymfit -keyalg DSA -keysize 2048 -validity 365 -keystore C:\claves\gymfit.jks -dname "CN=Mauro, OU=DAM, O=GymFit, L=Sevilla, C=ES"
jarsigner -keystore C:\claves\gymfit.jks -signedjar C:\gymfit-entrega\dist\GymFitManager.jar target\GymFitManager.jar gymfit
jarsigner -verify -verbose -certs C:\gymfit-entrega\dist\GymFitManager.jar
jar tf C:\gymfit-entrega\dist\GymFitManager.jar | findstr META-INF
```

**Conceptos** <!-- REVISAR: reescribe estas explicaciones con tus propias palabras -->

- **Keystore (`gymfit.jks`):** es el archivo, protegido con contraseña, donde se guardan las claves y los certificados que se usan para firmar.
- **Alias (`gymfit`):** es el nombre que identifica una clave concreta dentro del keystore. Al firmar hay que indicar con qué alias se hace.
- **Fichero `.SF` (Signature File):** va dentro de `META-INF` (`GYMFIT.SF`) y contiene la lista de ficheros del JAR con su huella hash. Sirve para detectar si algún archivo ha sido modificado después de firmar.
- **Fichero `.DSA`:** también va en `META-INF` (`GYMFIT.DSA`). Contiene la firma digital del fichero `.SF`, generada con la clave privada, y el certificado con la clave pública, que permite verificarla. Se llama `.DSA` porque la clave se generó con el algoritmo DSA.

El keystore y la contraseña **no están en el repositorio**: se guardan fuera del proyecto. La verificación indica `jar verified`. Como el certificado es autofirmado (no lo ha emitido una autoridad de certificación) y la firma no lleva sello de tiempo, `jarsigner` muestra avisos; son esperables en un certificado creado para esta práctica.

![Creación del keystore con el alias gymfit](capturas/03-keytool.png)
![Firma del JAR](capturas/04-.jar-firmado.png)
![Verificación: jar verified](capturas/04.1-firma-.jar-verificada.png)
![META-INF con GYMFIT.SF y GYMFIT.DSA](capturas/05-meta-inf.png)

## 3. Ejecutable EXE con Launch4j

El EXE no envuelve el JAR: lo busca junto a él, porque el instalador copia ambos a la misma carpeta.

| Pestaña | Ajuste | Valor |
|---|---|---|
| Basic | Output file | `C:\gymfit-entrega\dist\GymFitManager.exe` |
| Basic | Jar runtime path | `GymFitManager.jar` |
| Basic | Don't wrap the jar, launch only | Marcado |
| Basic | Icon | `gymfit.ico` |
| Header | Header type | **GUI** (sin ventana de consola) |
| JRE | Min JRE version | 21 |

La configuración está guardada en [`instalador/gymfit-launch4j.xml`](instalador/gymfit-launch4j.xml). <!-- REVISAR: borra esta frase si no subes el archivo -->

![Launch4j · Basic](capturas/06-launch4j-basic.png)
![Launch4j · Header](capturas/07-launch4j-header.png)
![Launch4j · JRE](capturas/08-launch4j-jre.png)
![El EXE generado junto al JAR y el icono](capturas/09-.exe-ejecutado.png)

## 4. Asistente de instalación con Inno Setup

El script [`instalador/gymfit.iss`](instalador/gymfit.iss) genera `GymFitManager_Setup.exe`. El asistente:

- Instala en **Program Files** y permite **elegir la ruta** de instalación.
- Muestra la **licencia** ([`LICENSE.txt`](instalador/LICENSE.txt)) y la barra de **progreso**.
- Copia `GymFitManager.exe` y `GymFitManager.jar` (que ya incluye las librerías de JavaFX).
- Permite elegir la carpeta del menú Inicio y crear un acceso directo en el escritorio.
- Ofrece **ejecutar la aplicación** al terminar.
- Está en español y crea un desinstalador.

![Compilación del instalador](capturas/10-inno-compilacion-completa_.png)

## 5. Paquete Linux (DEB)

> **Nota:** no dispongo de un sistema Linux, así que este apartado **describe el proceso**, pero no lo he ejecutado.

Proceso previsto:

1. En Ubuntu/Debian, instalar las herramientas: `sudo apt install openjdk-21-jdk maven git checkinstall`.
2. Clonar el repositorio del proyecto y compilar **dentro de Linux** con `mvn clean package`. Es necesario compilar allí porque las librerías nativas de JavaFX dependen del sistema operativo, y el JAR generado en Windows no serviría.
3. Crear un script `install.sh` que copie el JAR a `/opt/gymfit/` y cree un lanzador `/usr/local/bin/gymfit` que ejecute `java -jar /opt/gymfit/GymFitManager.jar`.
4. Generar el paquete con checkinstall, que ejecuta el script y registra los archivos instalados:
   `sudo checkinstall --pkgname=gymfit-manager --pkgversion=1.0 --pkgrelease=1 --install=no ./install.sh`
5. El resultado es `gymfit-manager_1.0-1_amd64.deb`.

### Comandos de gestión del paquete

| Acción | Comando | Efecto |
|---|---|---|
| Instalar | `sudo dpkg -i gymfit-manager_1.0-1_amd64.deb` | Instala el paquete DEB en el sistema |
| Desinstalar | `sudo apt-get remove gymfit-manager` | Elimina el programa, pero conserva sus ficheros de configuración |
| Limpiar | `sudo apt-get clean` | Borra la caché de paquetes descargados (`/var/cache/apt/archives`); no desinstala nada |
| Purgar | `sudo apt-get purge gymfit-manager` | Elimina el programa y también sus ficheros de configuración |

## 6. Distribución y prueba

Los archivos se han publicado en **GitHub Releases** (etiqueta `v1.0`), con el instalador y el JAR firmado como archivos descargables.

![Release publicada](capturas/11-release.png)

La prueba de instalación y desinstalación se ha realizado en un equipo con Windows 11 <!-- REVISAR: indica aquí si fue tu propio PC, Windows Sandbox o una máquina virtual, y qué Java tenías -->. Pasos:

1. Descarga del instalador desde la página de la Release.
2. Ejecución del asistente: licencia, carpeta de destino, carpeta del menú Inicio, tareas adicionales, progreso y final con la opción de ejecutar la aplicación.
3. Comprobación de que la aplicación arranca y de que los archivos están en `C:\Program Files\GymFit Manager` (EXE, JAR y desinstalador).
4. Desinstalación con `unins000.exe`.

![Descarga del instalador](capturas/12-gymfit-descargado.png)
![Asistente · licencia](capturas/13-acuerdo-de-licencia.png)
![Asistente · carpeta de destino](capturas/14-eleccion-carpeta-instalacion.png)
![Asistente · carpeta del menú Inicio](capturas/15-seleccion-carpeta-menu-inicio.png)
![Asistente · tareas adicionales](capturas/16-acceso-directo-en-escritorio.png)
![Asistente · progreso de la instalación](capturas/17-barra-de-progreso-instalacion.png)
![Asistente · instalación completada](capturas/18-instalaci%C3%B3n-finalizada.png)
![Aplicación en ejecución tras instalar](capturas/19-app-ejecutandose.png)
![Archivos en Program Files](capturas/20-carpeta-program-files.png)
![Desinstalación](capturas/21-desisntalar-programa.png)
![Desinstalación completada](capturas/22-desinstalacion-completada.png)

## Código fuente

El código de la interfaz es el de la Tarea 6-7 (JavaFX, FXML y CSS). Está en este mismo repositorio, en `src/`.

## Uso de IA
Me he apoyado un poco con la IA con algun que otro comando.
