# VK Desk — operaciones del negocio (Flutter + Firebase)

App Android para gestionar pedidos, diseño y ventas del negocio, con sincronización en tiempo real.

## Qué incluye (v0.5.0)

- Registro e inicio de sesión con correo y contraseña, Google y recuperación de contraseña.
- **Resumen**: pedidos por estado, ventas del mes, pedidos esperando diseñador y accesos rápidos.
- **Pedidos**: registro, búsqueda, filtros por estado y marcar como entregado.
- **Centro de diseño**: tomar un pedido (asignación transaccional, dos personas no pueden tomar el mismo), soltarlo o terminarlo.
- **Ventas**: registro con total en vivo, ingresos acumulados / del año / del mes, unidades, productos más vendidos e historial.
- Reglas de Firestore que solo permiten el flujo normal de estados y validan los datos.
- Pruebas unitarias de formato de dinero, estados y estadísticas de ventas.

## Flujo de un pedido

```
Sin diseñador → En diseño → Diseño terminado → Entregado
                   ↺ (el diseñador puede soltarlo)
```

## Estructura del código

```
lib/
├── main.dart                 Arranque e inicialización de Firebase
├── app.dart                  MaterialApp y tema
├── firebase_options.dart     Configuración Firebase Android
├── core/                     Tema, formato de dinero/fechas, manejo de errores
├── models/                   Datos puros: WorkOrder, Sale, AppUser, SalesStats…
├── services/                 Acceso a Firebase (auth, pedidos, ventas)
├── widgets/                  Componentes compartidos (tarjetas, estados, diálogos)
└── features/                 Una carpeta por sección de la app
    ├── auth/                 Login y control de acceso
    ├── home/                 Barra inferior y navegación
    ├── dashboard/            Resumen
    ├── orders/               Pedidos
    ├── design/               Centro de diseño
    ├── sales/                Ventas
    └── profile/              Mi cuenta
test/                         Pruebas unitarias
firestore.rules               Reglas de seguridad de Firestore
.github/workflows/            Compilación del APK en GitHub Actions
```

Para agregar una función nueva: modelo en `models/`, acceso a datos en `services/`, pantalla en `features/<nombre>/`.

## Datos Firebase

- Proyecto: `vkdeskapp`
- Paquete Android: `com.example.vk_desk`
- Archivo de cliente: `android-google-services.json`

En Firebase Authentication habilita Email/Password y Google. Para Google Sign-In, la compilación imprime el SHA-1 en GitHub Actions: añádelo en Firebase Console → Configuración del proyecto → Tus apps → Android → Huellas digitales SHA, descarga el `google-services.json` actualizado, reemplaza `android-google-services.json` y vuelve a compilar.

## Subir a GitHub y compilar

1. Extrae el ZIP.
2. En el repositorio: Code → Add file → Upload files, y sube **el contenido** de esta carpeta a la raíz (incluida `.github/`), reemplazando lo anterior.
3. Confirma en la rama `main`.
4. Actions → `VK Desk - Compilar APK`. Si termina en verde, descarga `VK-Desk-APK-Beta` en Artifacts y extrae `app-debug.apk`.

## Reglas de Firestore

Copia `firestore.rules` en Firebase Console → Firestore Database → Rules y publica. **Publícalas junto con esta versión de la app**: las reglas nuevas validan los campos que escribe el código nuevo.

Siguen siendo reglas de beta: todos los empleados autenticados ven todos los pedidos y ventas. Antes de usar datos reales de clientes o pagos falta implementar permisos por rol.

## Pendiente

- Notificaciones push (FCM).
- Caja con apertura/cierre, abonos y saldo pendiente.
- Gestión de empleados y roles (administrador).
- Archivos de diseño adjuntos, exportar PDF/Excel y reportes anuales comparativos.
- Firma de producción y publicación en Google Play.
