# Configuración de Cloud Firestore para Ingredientes

## 📋 Estructura de la Colección

### Nombre de la colección: `ingredientes`

### Estructura de cada documento:

```json
{
  "nombre": "Arroz",
  "precio": 1500,
  "categoria": "Granos",
  "unidad": "kg",
  "fechaElaboracion": null,
  "fechaVencimiento": null,
  "fechaCreacion": "2025-11-15T10:00:00Z",
  "fechaModificacion": "2025-11-15T10:00:00Z",
  "userId": "EJZunCRYXBUgmVIn1eqElKKeTS32"
}
```

## 🔐 Reglas de Firestore Recomendadas

Basándome en las reglas que mostraste, aquí están las reglas sugeridas para la colección de ingredientes:

```javascript
rules_version = '2';

service cloud.firestore {
  match /databases/{database}/documents {
    
    // Regla para la colección de ingredientes
    match /ingredientes/{ingredienteId} {
      // Permitir lectura solo si el documento pertenece al usuario autenticado
      allow read: if request.auth != null && 
                     resource.data.userId == request.auth.uid;
      
      // Permitir crear solo si el usuario está autenticado y el userId coincide
      allow create: if request.auth != null && 
                       request.resource.data.userId == request.auth.uid &&
                       request.resource.data.keys().hasAll(['nombre', 'precio', 'categoria', 'unidad', 'userId']);
      
      // Permitir actualizar solo si el documento pertenece al usuario
      allow update: if request.auth != null && 
                       resource.data.userId == request.auth.uid &&
                       request.resource.data.userId == request.auth.uid;
      
      // Permitir eliminar solo si el documento pertenece al usuario
      allow delete: if request.auth != null && 
                       resource.data.userId == request.auth.uid;
    }
  }
}
```

## 📊 Datos de Ejemplo para Iniciar la Colección

Cuando vayas a Firebase Console > Firestore Database > Iniciar una colección, usa estos valores:

### Paso 1: ID de la colección
```
ingredientes
```

### Paso 2: ID del primer documento (déjalo en "Generar ID automáticamente")

### Paso 3: Campos del documento

| Campo | Tipo | Valor de ejemplo |
|-------|------|------------------|
| `nombre` | string | Arroz |
| `precio` | number | 1500 |
| `categoria` | string | Granos |
| `unidad` | string | kg |
| `fechaElaboracion` | timestamp | (null o vacío) |
| `fechaVencimiento` | timestamp | (null o vacío) |
| `fechaCreacion` | timestamp | (usar fecha/hora actual) |
| `fechaModificacion` | timestamp | (usar fecha/hora actual) |
| `userId` | string | EJZunCRYXBUgmVIn1eqElKKeTS32 |

## 📝 Pasos para Configurar en Firebase Console

### 1. Crear la colección:
1. Ve a Firebase Console: https://console.firebase.google.com/
2. Selecciona tu proyecto "dishbudget-86559"
3. En el menú lateral, haz clic en "Firestore Database"
4. Si no has inicializado Firestore, haz clic en "Crear base de datos"
   - Selecciona modo: **Producción** (para usar las reglas de seguridad)
   - Ubicación: Selecciona la más cercana a tus usuarios (ej: us-central)
5. Haz clic en "Iniciar colección"
6. ID de la colección: `ingredientes`

### 2. Agregar el primer documento:
1. Haz clic en "Agregar documento"
2. ID del documento: Deja que se genere automáticamente
3. Agrega los campos según la tabla de arriba
4. Haz clic en "Guardar"

### 3. Configurar las reglas de seguridad:
1. En Firestore Database, ve a la pestaña "Reglas"
2. Copia y pega las reglas de arriba
3. Haz clic en "Publicar"

## 🔄 Migrar Datos Existentes

Si quieres migrar los ingredientes que ya tienes en tu código a Firestore, puedes:

### Opción 1: Usar un botón de migración (recomendado)

Agrega un botón temporal en tu pantalla que ejecute:

```dart
Future<void> migrarIngredientesAFirestore() async {
  final service = FirestoreIngredientesService();
  
  final ingredientesIniciales = [
    Ingrediente(nombre: 'Arroz', precio: 1500, categoria: 'Granos', unidad: 'kg'),
    Ingrediente(nombre: 'Pollo', precio: 4500, categoria: 'Carnes', unidad: 'kg'),
    Ingrediente(nombre: 'Tomate', precio: 2200, categoria: 'Verduras', unidad: 'kg'),
    Ingrediente(nombre: 'Cebolla', precio: 1200, categoria: 'Verduras', unidad: 'kg'),
    Ingrediente(nombre: 'Papas', precio: 800, categoria: 'Verduras', unidad: 'kg'),
    Ingrediente(nombre: 'Aceite', precio: 2500, categoria: 'Condimentos', unidad: 'litro'),
    Ingrediente(nombre: 'Sal', precio: 600, categoria: 'Condimentos', unidad: 'kg'),
    Ingrediente(nombre: 'Azúcar', precio: 1200, categoria: 'Dulces', unidad: 'kg'),
    Ingrediente(nombre: 'Harina', precio: 900, categoria: 'Granos', unidad: 'kg'),
    Ingrediente(nombre: 'Leche', precio: 1100, categoria: 'Lácteos', unidad: 'litro'),
    Ingrediente(nombre: 'Huevos', precio: 150, categoria: 'Lácteos', unidad: 'unidad'),
    Ingrediente(nombre: 'Pan', precio: 100, categoria: 'Granos', unidad: 'unidad'),
    Ingrediente(nombre: 'Coca Cola', precio: 1800, categoria: 'Bebidas', unidad: 'litro'),
    Ingrediente(nombre: 'Agua', precio: 800, categoria: 'Bebidas', unidad: 'litro'),
    Ingrediente(nombre: 'Cerveza', precio: 1500, categoria: 'Bebidas', unidad: 'litro'),
  ];
  
  final exito = await service.crearIngredientesEnLote(ingredientesIniciales);
  
  if (exito) {
    print('✅ Ingredientes migrados exitosamente');
  } else {
    print('❌ Error al migrar ingredientes');
  }
}
```

### Opción 2: Agregar manualmente desde Firebase Console

Puedes agregar cada ingrediente manualmente desde la consola de Firebase siguiendo la estructura de campos mencionada arriba.

## 📱 Categorías Disponibles

Las categorías que se están usando son:
- Granos
- Carnes
- Verduras
- Condimentos
- Dulces
- Lácteos
- Bebidas

## 🔍 Índices Compuestos (si es necesario)

Si Firestore te pide crear índices, puedes hacerlo desde la consola o agregar este archivo `firestore.indexes.json`:

```json
{
  "indexes": [
    {
      "collectionGroup": "ingredientes",
      "queryScope": "COLLECTION",
      "fields": [
        {
          "fieldPath": "userId",
          "order": "ASCENDING"
        },
        {
          "fieldPath": "categoria",
          "order": "ASCENDING"
        },
        {
          "fieldPath": "nombre",
          "order": "ASCENDING"
        }
      ]
    },
    {
      "collectionGroup": "ingredientes",
      "queryScope": "COLLECTION",
      "fields": [
        {
          "fieldPath": "userId",
          "order": "ASCENDING"
        },
        {
          "fieldPath": "fechaVencimiento",
          "order": "ASCENDING"
        }
      ]
    }
  ]
}
```

## 🚀 Próximos Pasos

1. ✅ Crear la colección `ingredientes` en Firebase Console
2. ✅ Configurar las reglas de seguridad
3. ✅ Agregar el primer documento de prueba
4. ✅ Actualizar tu código Flutter para usar FirestoreIngredientesService
5. ✅ Probar la funcionalidad en tu app
6. ✅ (Opcional) Migrar los datos existentes

## 💡 Ventajas de usar Cloud Firestore

- ✅ Sincronización en tiempo real
- ✅ Los datos persisten entre sesiones
- ✅ Acceso desde múltiples dispositivos
- ✅ Búsquedas y filtros más eficientes
- ✅ Escalabilidad automática
- ✅ Seguridad granular con reglas
