# que-cocino

Aplicación móvil que te dice qué puedes cocinar con los ingredientes que tienes en casa.
Registras tu despensa y la app te sugiere recetas ordenadas por porcentaje de coincidencia, mostrando qué ingredientes te faltan.

Proyecto final de **Desarrollo de Aplicaciones Móviles**.

---

## Funcionalidades (MVP)

- Registro e inicio de sesión con correo electrónico.
- **Despensa:** agregar ingredientes con autocompletado, verlos agrupados por categoría y eliminarlos.
- **¿Qué cocino?:** recetas ordenadas por porcentaje de coincidencia, con la lista de ingredientes que faltan.
- **Detalle de receta:** ingredientes (marcados los que ya tienes) y pasos de preparación.
- **Favoritos:** guardar recetas para verlas después.
- Ingredientes básicos (sal, aceite, agua) que se asumen siempre disponibles.

## Cómo funciona la sugerencia

Cada receta recibe un porcentaje según cuántos de sus ingredientes obligatorios tienes:

```
coincidencia = (ingredientes de la receta que tienes / ingredientes obligatorios de la receta) × 100
```

Las recetas se ordenan por coincidencia (mayor primero), luego por menos ingredientes faltantes y luego por menor tiempo de preparación. Se muestran las que tienen al menos 50 % de coincidencia o les faltan 2 ingredientes o menos.

## Tecnologías

| Área | Tecnología |
| --- | --- |
| Framework | Flutter 3 (Dart 3) |
| Estado e inyección de dependencias | flutter_riverpod |
| Navegación | go_router |
| Autenticación | Firebase Authentication |
| Base de datos | Cloud Firestore |
| Catálogo de recetas e ingredientes | Archivos JSON en `assets/data/` |
| Pruebas | flutter_test |

**Arquitectura:** Clean Architecture con patrón MVVM, organizada por funcionalidad (`features/`), con tres capas en cada una: `presentation`, `domain` y `data`.

## Estructura del proyecto

```
lib/
  core/                 # tema, rutas, constantes y utilidades
  features/
    auth/               # login, registro y sesión
      data/             # repositorios y modelos
      domain/           # entidades y casos de uso
      presentation/     # pantallas y ViewModels
    pantry/             # despensa
    recipes/            # sugerencias y detalle de receta
    favorites/          # favoritos
  firebase_options.dart # generado por FlutterFire
  main.dart
assets/
  data/
    ingredients.json    # catálogo de ingredientes
    recipes.json        # catálogo de recetas
test/                   # pruebas unitarias y de widgets
```

## Requisitos previos

- [Flutter](https://docs.flutter.dev/get-started/install) 3.x (verifica con `flutter doctor`)
- Android Studio con un emulador, o un teléfono Android con depuración USB activada
- [Firebase CLI](https://firebase.google.com/docs/cli) y [FlutterFire CLI](https://firebase.google.com/docs/flutter/setup)
- Acceso al proyecto de Firebase del equipo

## Cómo ejecutar el proyecto

```bash
# 1. Clonar el repositorio
git clone https://github.com/JhonERJ1/que-cocino.git
cd que-cocino

# 2. Instalar dependencias
flutter pub get

# 3. Conectar con Firebase (reemplaza el lib/firebase_options.dart de ejemplo)
#    Antes: en la consola de Firebase activa Authentication > Correo/contraseña,
#    crea Firestore Database y pega las reglas de firestore.rules
dart pub global activate flutterfire_cli
flutterfire configure

# 4. Ejecutar
flutter run
```

### Pruebas

```bash
flutter test
```

### Generar el APK

```bash
flutter build apk --release --split-per-abi
```

Se genera un APK por arquitectura en `build/app/outputs/flutter-apk/`. El que se instala en casi todos los teléfonos es `app-arm64-v8a-release.apk`.

## Modelo de datos en Firestore

```
users/{uid}
    pantry/{ingredientId}     # ingredientes de la despensa del usuario
    favorites/{recipeId}      # recetas favoritas
```

Cada usuario solo puede leer y escribir sus propios datos (reglas de seguridad de Firestore).

## Equipo

| Integrante | Responsabilidad |
| --- | --- |
| Jhonatan E. Romero Jacinto | Datos y lógica: Firebase, repositorios, algoritmo de coincidencia, APK |
| Oswaldo Cuevas | Interfaz: navegación, pantallas, catálogo de ingredientes, demo |

## Flujo de trabajo

- `main` siempre debe compilar. No se hace push directo a `main`.
- Una rama por tarea: `feature/T05-recetas-json`, `fix/T21-login-vacio`.
- Cada cambio entra por pull request, revisado por el otro integrante.
- Mensajes de commit con [Conventional Commits](https://www.conventionalcommits.org/es/v1.0.0/):
  - `feat:` nueva funcionalidad
  - `fix:` corrección de error
  - `test:` pruebas
  - `docs:` documentación
  - `chore:` configuración y mantenimiento

Ejemplo: `feat(pantry): agregar ingredientes con autocompletado`

## Trabajo futuro

- Lista de compras con los ingredientes faltantes
- Filtros por tiempo, dificultad y restricciones alimentarias
- Notificaciones de ingredientes por vencer
- Reconocimiento de ingredientes por foto
- Publicación en Google Play y App Store
