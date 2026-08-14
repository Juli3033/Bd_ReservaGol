# Bd_ReservaGol 🏟️

Base de datos SQL Server para un sistema de **reserva de canchas de fútbol**.

## 📋 Descripción

Este proyecto implementa la estructura de base de datos para una aplicación multi-empresa de reserva de canchas de fútbol 5. Incluye:

- **Gestión de usuarios** con roles y niveles de acceso
- **Administración de empresas** propietarias de canchas
- **Catálogo de canchas** con información de ubicación y precios
- **Estructura normalizada** con relaciones correctamente orientadas

## ⚙️ Mejoras Implementadas

✅ Corrección de llaves foráneas mal orientadas  
✅ Tipos de dato correctos (dinero, teléfono, NIT)  
✅ Restricción UNIQUE en correo para evitar duplicados  
✅ Relación Canchas → Empresas (modelo multi-empresa)  
✅ Índices en columnas de clave foránea  
✅ CHECK constraints para columnas de estado  
✅ Nombres sin caracteres especiales problemáticos  

## 📊 Tablas Principales

| Tabla | Descripción |
|-------|------------|
| **Roles** | Define roles de usuario y niveles de acceso |
| **Usuarios** | Usuarios del sistema con autenticación segura |
| **Empresas** | Empresas propietarias de canchas |
| **Canchas** | Canchas disponibles para reserva |

## 🔧 Requisitos

- SQL Server 2019+ (compatible con versión 150)
- Permisos de administrador en SQL Server
- Script SQL: `Bd_ReservaGol.sql`

## 🚀 Instalación

1. Abre **SQL Server Management Studio (SSMS)**
2. Conecta al servidor SQL Server
3. Abre el archivo `Bd_ReservaGol.sql`
4. Ejecuta el script completo (**F5**)
5. La base de datos se creará automáticamente

```sql
-- El script crea:
-- ✓ Base de datos Bd_ReservaGol
-- ✓ Tablas con restricciones
-- ✓ Índices y relaciones
```

## 📝 Columnas Importantes

### Usuarios
- `Id_Usuario`: UUID único
- `Correo`: Único y obligatorio
- `Password_Hash`: Hash seguro (bcrypt/argon2)
- `Id_Roles`: Relación con tabla de roles

### Empresas
- `Nit`: Único, formato varchar (preserva guiones/ceros)
- `Activo`: Control de empresas activas/inactivas

### Canchas
- `Precio_Hora`: Decimal(10,2) para precisión monetaria
- `Id_Empresa`: Identificación del propietario
- `Activo`: Control de disponibilidad

## 🔐 Seguridad

- Contraseñas almacenadas como hash (no en texto plano)
- Restricciones UNIQUE en campos críticos
- Relaciones con integridad referencial
- Campos sensibles con tipos de dato seguros

## 📞 Contacto & Soporte

Para preguntas o reportes, consulta con el equipo de desarrollo.

---

**Último actualizado:** 2026  
**Versión de SQL Server:** 150+
