# CLAUDE.md — ¿Qué cocino?

Instrucciones para Claude Code. Léelas completas antes de escribir código y síguelas al pie de la letra.

## 0. Contexto y objetivo

App móvil Flutter: el usuario registra los ingredientes que tiene en casa y la app le sugiere recetas ordenadas por porcentaje de coincidencia, mostrando lo que le falta.

Es un proyecto final universitario que **se entrega HOY**. El objetivo es un MVP que compile, funcione en un teléfono Android y se pueda demostrar. Prioridad absoluta: **que funcione de punta a punta**, no que sea perfecto.

## 0.1 Repositorio

- URL: **https://github.com/JhonERJ1/que-cocino.git**
- Rama de trabajo: `main` (por la fecha de entrega, se trabaja directo en `main`; sin ramas ni PR).
- El repositorio ya puede tener `README.md` y `.gitignore`: **consérvalos**.

**Puesta en marcha (al inicio de la Fase 0):**

1. La carpeta **no está vacía** (ya tiene este `CLAUDE.md` y el `.docx` de la documentación), así que `git clone .` fallaría. Usa:
   ```bash
   git init -b main
   git remote add origin https://github.com/JhonERJ1/que-cocino.git
   git pull origin main
   ```
   Si ya es un repo con el remoto configurado, solo `git pull origin main`.
   Mueve el `.docx` de la documentación a `docs/` (créala) para que no quede en la raíz del proyecto Flutter. `CLAUDE.md` se queda en la raíz y se sube.
2. Crear el proyecto Flutter dentro de la misma carpeta (el nombre de la carpeta lleva guion, por eso se pasa `--project-name`):
   ```bash
   flutter create --org com.quecocino --project-name que_cocino --platforms android,ios .
   ```
3. Si `flutter create` sobrescribió `README.md` o `.gitignore`, restáuralos con `git checkout -- README.md .gitignore` y asegúrate de que el `.gitignore` incluya las reglas estándar de Flutter (`build/`, `.dart_tool/`, `.flutter-plugins*`, etc.).
4. En `README.md`, reemplaza `https://github.com/<usuario>/que-cocino.git` por la URL real.

**Subir cambios:** al cerrar cada fase, después del commit, haz `git push origin main`. Si el push falla por credenciales, avisa en una línea y sigue trabajando con commits locales; no intentes configurar credenciales ni tokens.

**No subas secretos:** nada de claves de cuentas de servicio (`*-service-account*.json`), `.env` ni tokens. `lib/firebase_options.dart` y `android/app/google-services.json` sí se pueden subir (son configuración del cliente).

## 1. Reglas de trabajo (obligatorias)

1. **Solo el alcance de la sección 2.** No agregues funcionalidades, pantallas, paquetes ni archivos que no estén aquí. Si algo no está listado, no se hace.
2. **No redundar.** Antes de crear un widget, función o clase, busca si ya existe. Un solo lugar para cada cosa: constantes en `core/constants.dart`, tema en `core/theme.dart`, rutas en `core/router.dart`.
3. **Sin generación de código.** Nada de `build_runner`, `freezed`, `json_serializable` ni `riverpod_generator`. Modelos con `fromJson`/`toJson` escritos a mano. Riverpod con `Provider`, `StreamProvider`, `FutureProvider` y `Notifier`/`AsyncNotifier` normales.
4. **Solo estos paquetes:** `firebase_core`, `firebase_auth`, `cloud_firestore`, `flutter_riverpod`, `go_router`. Agrégalos con `flutter pub add` (versiones más recientes compatibles). No agregues otros.
5. **Trabaja por fases (sección 7) y en orden.** Al terminar cada fase:
   - `dart format .`
   - `flutter analyze` → 0 errores y 0 warnings.
   - `flutter test` → todo en verde.
   - Commit con Conventional Commits, ej.: `feat(pantry): agregar ingredientes con autocompletado`.
   - `git push origin main`.
   No pases a la siguiente fase con errores.
6. **No preguntes salvo que estés bloqueado.** Toma la decisión más simple que cumpla esta guía y sigue. Si algo requiere acción humana (ej. Firebase), dilo en una línea y continúa con lo que no dependa de eso.
7. **No crees documentación extra** (ningún `.md` nuevo). Solo actualiza `README.md` al final si algo cambió.
8. **Código en inglés, textos de la interfaz en español.** Nombres de clases y variables en inglés; todo lo que ve el usuario en español.
9. **Archivos cortos y enfocados:** una pantalla por archivo, menos de ~250 líneas. Si crece, extrae widgets a `widgets/` de esa feature.
10. **No toques** `android/`, `ios/` ni la configuración nativa, salvo lo que exija FlutterFire (minSdk de Firebase).

## 2. Alcance del MVP (lo único que se construye)

| ID | Funcionalidad |
| --- | --- |
| RF-01 | Registro con correo y contraseña (mínimo 8 caracteres) |
| RF-01 | Inicio de sesión con correo y contraseña |
| RF-05 (parcial) | Cerrar sesión (eliminar cuenta queda fuera) |
| RF-03 | Recuperar contraseña por correo (un botón en Login que llama a `sendPasswordResetEmail`) |
| RF-06 | Agregar ingredientes a la despensa buscando en el catálogo, con autocompletado (desde 2 letras), sin duplicados |
| RF-09 | Eliminar ingredientes de la despensa (deslizar o ícono) |
| RF-10 | Despensa agrupada por categoría |
| RF-11 | Ingredientes básicos siempre disponibles: `sal`, `aceite`, `agua` (constante, no configurable) |
| RF-12 | Sugerir recetas ordenadas por coincidencia |
| RF-13 | Cada resultado muestra % y los ingredientes que faltan |
| RF-16 | Detalle de receta: tiempo, porciones, dificultad, ingredientes (marcando los que tiene) y pasos numerados |
| RF-18 | Guardar y quitar favoritos; pantalla Favoritos |
| RF-15 (opcional) | Solo si todo lo anterior funciona: switch "Solo vegetarianas" en ¿Qué cocino? |

**Fuera del alcance** (no implementar aunque el documento técnico lo mencione): Cloud Functions, API REST, Drift/SQLite, Google Sign-In, lista de compras, historial, perfil, notificaciones, porciones ajustables, imágenes de recetas, Crashlytics, CI, modo invitado.

## 3. Arquitectura

Clean Architecture + MVVM, organizada por feature:

```
lib/
  main.dart                    # init Firebase + ProviderScope + MaterialApp.router
  firebase_options.dart        # lo genera flutterfire (no editar)
  core/
    constants.dart             # basicIngredientIds, umbrales del algoritmo
    theme.dart                 # Material 3, color semilla naranja, claro y oscuro
    router.dart                # go_router + redirección según sesión
    widgets/                   # widgets compartidos (EmptyState, LoadingView, ErrorView)
  features/
    auth/
      data/auth_repository.dart
      presentation/login_screen.dart
      presentation/register_screen.dart
    catalog/
      domain/ingredient.dart
      domain/recipe.dart
      data/catalog_repository.dart          # lee assets/data/*.json
    pantry/
      domain/pantry_item.dart
      data/pantry_repository.dart           # Firestore
      presentation/pantry_screen.dart
      presentation/add_ingredient_sheet.dart
    recipes/
      domain/recipe_match.dart
      domain/suggest_recipes.dart           # algoritmo (Dart puro)
      presentation/suggestions_screen.dart
      presentation/recipe_detail_screen.dart
    favorites/
      data/favorites_repository.dart        # Firestore
      presentation/favorites_screen.dart
  shell/home_shell.dart        # Scaffold con NavigationBar de 3 pestañas
assets/data/
  ingredients.json
  recipes.json
test/
  catalog_test.dart
  suggest_recipes_test.dart
  pantry_duplicates_test.dart
docs/                          # el .docx de la documentación técnica
firestore.rules
```

- `domain/` es Dart puro: no importa Flutter ni Firebase.
- Los repositorios se exponen con providers de Riverpod; las pantallas solo hablan con providers, nunca con Firebase directamente.
- Lo que se repite en dos pantallas va a `core/widgets/`.

## 4. Datos

### 4.1 `assets/data/ingredients.json`

~80 ingredientes comunes en República Dominicana y Latinoamérica.

```json
[
  {
    "id": "huevo",
    "name": "Huevo",
    "synonyms": ["huevos"],
    "category": "Lácteos y huevos",
    "isAnimalProduct": false
  }
]
```

- `id`: slug en minúsculas, sin tildes, con guiones (`pechuga-de-pollo`).
- Categorías (solo estas): `Verduras`, `Frutas`, `Carnes y pescados`, `Lácteos y huevos`, `Granos y pastas`, `Despensa`, `Condimentos`.
- Deben existir `sal`, `aceite` y `agua`.
- `isAnimalProduct` es `true` solo para carnes, pescados y embutidos. Huevo y lácteos van en `false` (son vegetarianos).

### 4.2 `assets/data/recipes.json`

~40 recetas reales y sencillas (desayuno, almuerzo, cena), variadas en ingredientes para que las coincidencias sean interesantes. Todo `ingredientId` debe existir en `ingredients.json`.

```json
[
  {
    "id": "tortilla-de-papa",
    "title": "Tortilla de papa",
    "prepTimeMin": 25,
    "servings": 2,
    "difficulty": "Fácil",
    "vegetarian": true,
    "ingredients": [
      { "ingredientId": "huevo", "quantity": "4", "unit": "unidades", "optional": false },
      { "ingredientId": "papa", "quantity": "2", "unit": "unidades", "optional": false },
      { "ingredientId": "cebolla", "quantity": "1", "unit": "unidad", "optional": true },
      { "ingredientId": "sal", "quantity": "1", "unit": "pizca", "optional": false }
    ],
    "steps": ["Pelar y cortar las papas.", "Freírlas en aceite...", "..."]
  }
]
```

- `difficulty`: `Fácil`, `Media` o `Difícil`.
- `vegetarian` debe ser coherente con `isAnimalProduct` de sus ingredientes.

### 4.3 Firestore

```
users/{uid}/pantry/{ingredientId}     { ingredientId, name, category, addedAt }
users/{uid}/favorites/{recipeId}      { recipeId, title, savedAt }
```

Usar el `ingredientId` / `recipeId` como id del documento evita duplicados por diseño. Leer con `snapshots()` para que la UI se actualice sola (Firestore ya funciona sin conexión).

**No esperes (`await`) las escrituras** (`set`, `delete`) antes de cerrar un sheet o navegar: su `Future` solo termina cuando el servidor confirma, y sin internet la pantalla se quedaría congelada. Lanza la escritura, cierra/actualiza la UI de inmediato y captura errores con `.catchError` para mostrar un SnackBar.

### 4.4 `firestore.rules`

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{uid}/{document=**} {
      allow read, write: if request.auth != null && request.auth.uid == uid;
    }
  }
}
```

## 5. Algoritmo de coincidencia (`suggest_recipes.dart`)

Función pura:

```dart
List<RecipeMatch> suggestRecipes({
  required List<Recipe> recipes,
  required Map<String, Ingredient> ingredientsById,
  required Set<String> pantryIds,
  bool onlyVegetarian = false,
})
```

`ingredientsById` (el catálogo indexado por id) sirve para convertir los ids faltantes en objetos `Ingredient` con nombre.

1. `available = pantryIds ∪ basicIngredientIds` (`sal`, `aceite`, `agua`).
2. Para cada receta (si `onlyVegetarian`, descarta las no vegetarianas):
   - `required` = ingredientes con `optional == false` y que **no** son básicos.
   - Si `required` está vacío, la receta se ignora.
   - `have = required ∩ available`, `missing = required − available`.
   - `percent = (have.length / required.length * 100).round()`.
3. Incluir solo si `percent >= 50` **o** `missing.length <= 2`, y `have` no está vacío.
4. Ordenar: `percent` desc → `missing.length` asc → `prepTimeMin` asc.

`RecipeMatch { Recipe recipe; int percent; List<Ingredient> missing; }`

### Pruebas obligatorias (`test/suggest_recipes_test.dart`)

- **CP-01:** despensa {huevo, papa}, receta {huevo, papa, cebolla} → 67 %, falta cebolla.
- **CP-02:** despensa con todos los obligatorios → 100 %, sin faltantes, primera en la lista.
- **CP-03:** receta que pide sal sin tenerla en la despensa → la sal no cuenta como faltante.
- Despensa vacía → lista vacía.
- Filtro vegetariano → ninguna receta con `vegetarian == false`.

### Prueba del catálogo (Fase 1, `test/catalog_test.dart`)

- Todo `ingredientId` de `recipes.json` existe en `ingredients.json`.
- Existen `sal`, `aceite` y `agua`.
- Ids únicos en ambos archivos.
- Coherencia: si una receta tiene `vegetarian: true`, ninguno de sus ingredientes tiene `isAnimalProduct: true`.

## 6. Interfaz

- Material 3, `ColorScheme.fromSeed(seedColor: Colors.deepOrange)`, modo claro y oscuro según el sistema.
- `go_router` con redirección: sin sesión → `/login`; con sesión → `/pantry`.
- Rutas: `/login`, `/register`, y un `StatefulShellRoute` con 3 pestañas: `/pantry` (Despensa), `/suggestions` (¿Qué cocino?), `/favorites` (Favoritos). Detalle: `/recipe/:id`.
- AppBar con ícono de cerrar sesión.
- **Login / Registro:** validación de campos, indicador de carga en el botón y errores de Firebase traducidos al español en `auth_repository.dart`, mapeando al menos estos códigos:
  - `invalid-credential`, `user-not-found`, `wrong-password` → "Correo o contraseña incorrectos" (los proyectos nuevos de Firebase devuelven `invalid-credential` para ambos casos).
  - `invalid-email` → "El correo no es válido".
  - `weak-password` → "La contraseña es muy débil (mínimo 8 caracteres)".
  - `email-already-in-use` → "Ese correo ya está registrado".
  - `network-request-failed` → "Sin conexión. Revisa tu internet".
  - `too-many-requests` → "Demasiados intentos. Espera un momento".
  - Cualquier otro → "Ocurrió un error. Intenta de nuevo".
- **Despensa:** lista agrupada por categoría, deslizar para eliminar, botón flotante "+" que abre un bottom sheet con buscador (`Autocomplete` o `SearchAnchor`) que filtra por `name` y `synonyms`, ignorando tildes y mayúsculas. Si ya está en la despensa: SnackBar "Ya está en tu despensa". Estado vacío: "Agrega tu primer ingrediente".
- **¿Qué cocino?:** tarjetas con título, tiempo, dificultad, % (círculo de progreso con el número siempre visible; verde ≥ 80, ámbar 50–79, gris < 50) y "Te falta: cebolla, ajo" o "¡Tienes todo!". Switch "Solo vegetarianas" (opcional). Estado vacío con botón que lleva a Despensa.
- **Detalle:** datos rápidos (tiempo, porciones, dificultad), ingredientes con ✓ si los tiene (los básicos también cuentan como disponibles), pasos numerados, botón de corazón para favorito en el AppBar. Si el `id` de la ruta no existe en el catálogo, mostrar `ErrorView` ("Receta no encontrada"), nunca lanzar una excepción.
- **Favoritos:** lista de recetas guardadas; tocar abre el detalle. Estado vacío.
- Sin imágenes: usar un ícono o la inicial de la receta en un `CircleAvatar`.

## 7. Fases (en este orden)

| Fase | Contenido | Listo cuando |
| --- | --- | --- |
| 0 | Puesta en marcha del repositorio (sección 0.1), `flutter create`, paquetes, estructura de carpetas, tema, router con pantallas vacías, shell de 3 pestañas | La app abre, navega entre pestañas y el primer commit está en GitHub |
| 1 | Modelos de dominio, `ingredients.json`, `recipes.json`, `catalog_repository` con prueba de que todos los `ingredientId` existen | `flutter test` pasa |
| 2 | Algoritmo `suggest_recipes` + pruebas de la sección 5 | `flutter test` pasa |
| 3 | Firebase: `main.dart` inicializa, `auth_repository`, Login, Registro, recuperar contraseña, redirección del router | Se puede registrar, entrar y salir |
| 4 | `pantry_repository` + pantalla Despensa + agregar/eliminar | Los ingredientes persisten al reiniciar la app |
| 5 | Pantalla ¿Qué cocino? + Detalle de receta | Se ven sugerencias reales de la despensa |
| 6 | `favorites_repository` + corazón en Detalle + pantalla Favoritos | Favoritos persisten |
| 7 | (Opcional) switch vegetariano. Revisión final: `flutter analyze`, `flutter test`, `flutter build apk --release --split-per-abi` (un APK por arquitectura, más liviano; el de `arm64-v8a` es el que se instala en casi todos los teléfonos). Actualizar README si algo cambió | APK generado |

**Si la Fase 3 se bloquea por Firebase** (falta `firebase_options.dart`), avisa en una línea y continúa adelantando las fases 4–6 en la parte de UI y dominio; conecta los repositorios cuando Firebase esté listo.

## 8. Acción humana necesaria (no la intentes tú)

Antes de la Fase 3, el desarrollador debe:

1. Crear un proyecto en la consola de Firebase.
2. Activar **Authentication → Correo/contraseña**.
3. Crear **Firestore Database** y pegar las reglas de `firestore.rules`.
4. En la raíz del proyecto: `dart pub global activate flutterfire_cli` y `flutterfire configure` (genera `lib/firebase_options.dart`).

Lo que sí haces tú (Claude Code) después de eso: asegurar `minSdk = 23` en `android/app/build.gradle.kts` (lo exige `firebase_auth`). Recuerda que guardar `firestore.rules` en el repo **no** las publica: si aparece `permission-denied`, avisa al desarrollador que las pegue en la consola de Firebase.

## 9. Definición de terminado

- Las 6 pantallas funcionan de punta a punta en un emulador o teléfono Android.
- `flutter analyze` sin errores ni warnings; `flutter test` en verde.
- `flutter build apk --release --split-per-abi` genera los APK.
- Ningún archivo, paquete o pantalla fuera de esta guía.
