
# MediSistema — Examen MySQL I

## Descripción del proyecto

MediSistema es una base de datos relacional para gestionar la información de un centro de salud. Permite registrar médicos titulares, interinos y sustitutos, empleados no médicos, pacientes asignados, horarios de consulta, períodos de sustitución y vacaciones planificadas y disfrutadas.

## Tecnologías

- MySQL 8.x
- MySQL Workbench
- SQL
- Git y GitHub

## Archivos del proyecto

| Archivo | Contenido |
| --- | --- |
| `estructura.sql` | Creación de la base de datos, siete tablas, claves primarias y foráneas. |
| `datos.sql` | Inserción de datos ficticios de prueba en el orden correcto. |
| `consultas.sql` | Creación de tres vistas y ejecución de las 20 consultas del examen. |
| `README.md` | Documentación e instrucciones de ejecución. |
| `Diagrama.mwb` | Archivo de modelo de MySQL Workbench recibido. |
| `Diagrama.mmd` | Fuente editable del diagrama entidad-relación Mermaid, sincronizado con el esquema SQL. |

El diagrama lógico de este README y su fuente `Diagrama.mmd` corresponden al esquema SQL. Se conserva `Diagrama.mwb` como archivo recibido; hay que actualizarlo en Workbench para que también represente la relación médico-supervisor. Las capturas reales del modelo y de los resultados de consultas deben exportarse desde Workbench después de conectar el servidor y ejecutar los scripts.

## Instrucciones de ejecución

1. Abrir MySQL Workbench y conectarse al servidor MySQL.
2. Abrir y ejecutar `estructura.sql` para crear la base de datos `MediSistema` y sus siete tablas, incluida la relación opcional entre médicos y empleados supervisores.
3. Abrir y ejecutar `datos.sql` una sola vez para cargar todos los datos de prueba. El script inserta primero empleados y luego médicos, pacientes, horarios, sustituciones y vacaciones.
4. Abrir `consultas.sql`. Ejecutarlo completo crea o actualiza las tres vistas y ejecuta las consultas numeradas; también se puede ejecutar la sección de vistas una vez y luego seleccionar cada consulta individualmente.
5. Revisar los resultados en Result Grid. Para obtener capturas de evidencia, seleccionar cada consulta y ejecutarla individualmente.

Los scripts de creación e inserción están previstos para una base de datos nueva; no deben volver a ejecutarse sobre las mismas tablas y registros sin preparar previamente el entorno. Si las vistas ya existen, ejecutar únicamente las consultas SELECT.

## Modelo de datos

| Entidad | Clave primaria | Claves foráneas / relaciones |
| --- | --- | --- |
| `empleado` | `id` | Personal no médico y supervisores. |
| `medico` | `id` | `id_empleado_supervisor` → `empleado.id` (opcional). |
| `paciente` | `id` | `id_medico` → `medico.id`. |
| `horario_medico` | `id` | `id_medico` → `medico.id`. |
| `sustitucion` | `id` | `id_medico_sustituido` y `id_medico_sustituto` → `medico.id`. |
| `vacaciones_medico` | `id` | `id_medico` → `medico.id`. |
| `vacaciones_empleado` | `id` | `id_empleado` → `empleado.id`. |

### Relaciones y cardinalidades

- Un empleado puede supervisar cero o muchos médicos; cada médico puede tener cero o un supervisor.
- Un médico puede tener cero o muchos pacientes; cada paciente tiene un médico asignado.
- Un médico puede tener cero o muchos horarios y registros de vacaciones.
- Un médico puede participar en cero o muchas sustituciones en cada rol (sustituido o sustituto); cada sustitución relaciona exactamente un médico de cada rol.
- Un empleado puede tener cero o muchos registros de vacaciones.

```mermaid
erDiagram
    EMPLEADO ||--o{ MEDICO : supervisa
    MEDICO ||--o{ PACIENTE : tiene_asignado
    MEDICO ||--o{ HORARIO_MEDICO : tiene
    MEDICO ||--o{ VACACIONES_MEDICO : registra
    EMPLEADO ||--o{ VACACIONES_EMPLEADO : registra
    MEDICO ||--o{ SUSTITUCION : es_sustituido
    MEDICO ||--o{ SUSTITUCION : sustituye
```

## Vistas

Las vistas permiten reutilizar los resultados de las agrupaciones sin repetir consultas completas. Se deben crear antes de ejecutar las consultas que dependen de ellas.

```sql
USE MediSistema;

CREATE OR REPLACE VIEW vista_pacientes_medicos AS
SELECT m.id, m.nombre, m.apellido,
       COUNT(p.id) AS CantidadPacientes
FROM medico AS m
LEFT JOIN paciente AS p ON m.id = p.id_medico
GROUP BY m.id, m.nombre, m.apellido;

CREATE OR REPLACE VIEW vista_horas_medicos AS
SELECT m.id, m.nombre, m.apellido,
       COALESCE(SUM(TIME_TO_SEC(TIMEDIFF(h.hora_fin, h.hora_inicio)) / 3600), 0) AS HorasSemanales
FROM medico AS m
LEFT JOIN horario_medico AS h ON m.id = h.id_medico
GROUP BY m.id, m.nombre, m.apellido;

CREATE OR REPLACE VIEW vista_supervisores AS
SELECT e.id, e.nombre, e.apellido,
       COUNT(p.id) AS CantidadPacientes
FROM empleado AS e
LEFT JOIN medico AS m ON e.id = m.id_empleado_supervisor
LEFT JOIN paciente AS p ON m.id = p.id_medico
GROUP BY e.id, e.nombre, e.apellido;
```

## Consultas

### 1. Número de pacientes atendidos por cada médico

```sql
SELECT *
FROM vista_pacientes_medicos;
```

**Explicación:** consulta la vista que relaciona médicos con pacientes y utiliza COUNT para obtener la cantidad por médico. LEFT JOIN conserva incluso los médicos sin pacientes. El modelo registra pacientes asignados, utilizados como referencia de pacientes atendidos.

### 2. Total de días de vacaciones planificadas y disfrutadas por cada empleado

```sql
SELECT e.nombre, e.apellido,
       COALESCE(SUM(
           CASE
               WHEN v.estado = 'Planificada'
               THEN DATEDIFF(v.fecha_fin, v.fecha_inicio) + 1
           END
       ), 0) AS DiasPlanificados,
       COALESCE(SUM(
           CASE
               WHEN v.estado = 'Disfrutada'
               THEN DATEDIFF(v.fecha_fin, v.fecha_inicio) + 1
           END
       ), 0) AS DiasDisfrutados
FROM empleado AS e
LEFT JOIN vacaciones_empleado AS v ON e.id = v.id_empleado
GROUP BY e.id, e.nombre, e.apellido;
```

**Explicación:** CASE separa los registros según su estado; DATEDIFF calcula los días, incluyendo ambos extremos mediante + 1. SUM acumula las vacaciones y COALESCE convierte valores nulos en cero.

### 3. Médicos con mayor cantidad de horas de consulta en la semana

```sql
SELECT *
FROM vista_horas_medicos
WHERE HorasSemanales = (
    SELECT MAX(HorasSemanales)
    FROM vista_horas_medicos
);
```

**Explicación:** la vista suma la duración de los horarios semanales. La subconsulta obtiene el máximo y el filtro recupera todos los médicos que alcanzan ese valor.

### 4. Número de sustituciones realizadas por cada médico sustituto

```sql
SELECT m.nombre, m.apellido,
       COUNT(s.id) AS CantidadSustituciones
FROM medico AS m
LEFT JOIN sustitucion AS s
ON m.id = s.id_medico_sustituto
AND s.fecha_fin < CURDATE()
WHERE m.tipo = 'Sustituto'
GROUP BY m.id, m.nombre, m.apellido;
```

**Explicación:** cuenta las sustituciones finalizadas antes de la fecha actual de cada médico de tipo Sustituto. LEFT JOIN permite incluir sustitutos sin sustituciones finalizadas.

### 5. Número de médicos que están actualmente en sustitución

```sql
SELECT COUNT(DISTINCT id_medico_sustituido) AS MedicosEnSustitucion
FROM sustitucion
WHERE fecha_inicio <= CURDATE()
AND (fecha_fin >= CURDATE() OR fecha_fin IS NULL);
```

**Explicación:** filtra los períodos vigentes en la fecha actual y cuenta los médicos sustituidos sin duplicarlos. Una fecha final nula representa un período sin cierre registrado.

### 6. Horas totales de consulta por médico por día de la semana

```sql
SELECT m.nombre, m.apellido, h.dia_semana,
       SUM(TIME_TO_SEC(TIMEDIFF(h.hora_fin, h.hora_inicio)) / 3600) AS HorasTotales
FROM medico AS m
INNER JOIN horario_medico AS h ON m.id = h.id_medico
GROUP BY m.id, m.nombre, m.apellido, h.dia_semana;
```

**Explicación:** TIMEDIFF obtiene la duración de cada horario; TIME_TO_SEC la convierte en segundos y la división entre 3600 en horas. SUM agrupa el total por médico y día.

### 7. Médico con mayor cantidad de pacientes asignados

```sql
SELECT *
FROM vista_pacientes_medicos
WHERE CantidadPacientes = (
    SELECT MAX(CantidadPacientes)
    FROM vista_pacientes_medicos
);
```

**Explicación:** obtiene la mayor cantidad de pacientes de la vista y muestra todos los médicos que tienen ese máximo.

### 8. Empleados con más de 10 días de vacaciones disfrutadas

```sql
SELECT e.nombre, e.apellido,
       SUM(DATEDIFF(v.fecha_fin, v.fecha_inicio) + 1) AS DiasDisfrutados
FROM empleado AS e
INNER JOIN vacaciones_empleado AS v ON e.id = v.id_empleado
WHERE v.estado = 'Disfrutada'
GROUP BY e.id, e.nombre, e.apellido
HAVING DiasDisfrutados > 10;
```

**Explicación:** WHERE selecciona las vacaciones disfrutadas; SUM acumula los días por empleado y HAVING conserva únicamente los totales superiores a 10.

### 9. Médicos que actualmente están realizando una sustitución

```sql
SELECT DISTINCT m.id, m.nombre, m.apellido, m.tipo
FROM medico AS m
INNER JOIN sustitucion AS s ON m.id = s.id_medico_sustituto
WHERE s.fecha_inicio <= CURDATE()
AND (s.fecha_fin >= CURDATE() OR s.fecha_fin IS NULL);
```

**Explicación:** relaciona al médico sustituto con sus períodos vigentes; DISTINCT evita repetir un médico con más de un registro activo.

### 10. Promedio de horas de consulta por médico por día de la semana

```sql
SELECT m.nombre, m.apellido, h.dia_semana,
       AVG(TIME_TO_SEC(TIMEDIFF(h.hora_fin, h.hora_inicio)) / 3600) AS PromedioHoras
FROM medico AS m
INNER JOIN horario_medico AS h ON m.id = h.id_medico
GROUP BY m.id, m.nombre, m.apellido, h.dia_semana;
```

**Explicación:** AVG calcula la duración promedio de los bloques de consulta registrados para cada médico y día de la semana.

### 11. Empleados con mayor número de pacientes atendidos por los médicos bajo su supervisión

```sql
SELECT *
FROM vista_supervisores
WHERE CantidadPacientes = (
    SELECT MAX(CantidadPacientes)
    FROM vista_supervisores
);
```

**Explicación:** la vista relaciona empleados supervisores, médicos y pacientes asignados. La subconsulta identifica el máximo y devuelve todos los supervisores que lo alcanzan.

### 12. Médicos con más de 5 pacientes y total de horas de consulta en la semana

```sql
SELECT vp.nombre, vp.apellido,
       vp.CantidadPacientes, vh.HorasSemanales
FROM vista_pacientes_medicos AS vp
LEFT JOIN vista_horas_medicos AS vh ON vp.id = vh.id
WHERE vp.CantidadPacientes > 5;
```

**Explicación:** une las vistas por el identificador del médico para mostrar cantidad de pacientes y horas semanales sin multiplicar los registros de horarios y pacientes. WHERE filtra cantidades mayores que cinco.

### 13. Total de días de vacaciones planificadas y disfrutadas por cada tipo de empleado

```sql
SELECT e.cargo,
       COALESCE(SUM(
           CASE
               WHEN v.estado = 'Planificada'
               THEN DATEDIFF(v.fecha_fin, v.fecha_inicio) + 1
           END
       ), 0) AS DiasPlanificados,
       COALESCE(SUM(
           CASE
               WHEN v.estado = 'Disfrutada'
               THEN DATEDIFF(v.fecha_fin, v.fecha_inicio) + 1
           END
       ), 0) AS DiasDisfrutados
FROM empleado AS e
LEFT JOIN vacaciones_empleado AS v ON e.id = v.id_empleado
GROUP BY e.cargo;
```

**Explicación:** agrupa los empleados por cargo y acumula los días de vacaciones de acuerdo con su estado mediante CASE, SUM y DATEDIFF.

### 14. Total de pacientes por cada tipo de médico

```sql
SELECT m.tipo, COUNT(p.id) AS TotalPacientes
FROM medico AS m
LEFT JOIN paciente AS p ON m.id = p.id_medico
GROUP BY m.tipo;
```

**Explicación:** agrupa los médicos por su tipo (Titular, Interino o Sustituto) y cuenta los pacientes asignados a cada grupo.

### 15. Total de horas de consulta por médico y día de la semana

```sql
SELECT m.nombre, m.apellido, h.dia_semana,
       SUM(TIME_TO_SEC(TIMEDIFF(h.hora_fin, h.hora_inicio)) / 3600) AS TotalHoras
FROM medico AS m
INNER JOIN horario_medico AS h ON m.id = h.id_medico
GROUP BY m.id, m.nombre, m.apellido, h.dia_semana;
```

**Explicación:** suma las horas de consulta para cada médico y día. Se conserva la consulta como punto independiente porque el examen la solicita nuevamente.

### 16. Número de sustituciones por tipo de médico

```sql
SELECT m.tipo, COUNT(s.id) AS TotalSustituciones
FROM medico AS m
LEFT JOIN sustitucion AS s ON m.id = s.id_medico_sustituido
GROUP BY m.tipo;
```

**Explicación:** cuenta los períodos de sustitución registrados, agrupados según el tipo del médico sustituido. Incluye todos los períodos registrados, no solo los finalizados.

### 17. Total de pacientes por médico y por especialidad

```sql
SELECT m.nombre, m.apellido, m.especialidad,
       COUNT(p.id) AS TotalPacientes
FROM medico AS m
LEFT JOIN paciente AS p ON m.id = p.id_medico
GROUP BY m.id, m.nombre, m.apellido, m.especialidad;
```

**Explicación:** muestra el total de pacientes asignados a cada médico junto con su especialidad. LEFT JOIN incluye médicos sin pacientes.

### 18. Empleados y médicos con más de 20 días de vacaciones planificadas

```sql
SELECT e.nombre, e.apellido,
       'Empleado' AS TipoPersonal,
       SUM(DATEDIFF(v.fecha_fin, v.fecha_inicio) + 1) AS DiasPlanificados
FROM empleado AS e
INNER JOIN vacaciones_empleado AS v ON e.id = v.id_empleado
WHERE v.estado = 'Planificada'
GROUP BY e.id, e.nombre, e.apellido
HAVING DiasPlanificados > 20

UNION ALL

SELECT m.nombre, m.apellido,
       'Medico' AS TipoPersonal,
       SUM(DATEDIFF(v.fecha_fin, v.fecha_inicio) + 1) AS DiasPlanificados
FROM medico AS m
INNER JOIN vacaciones_medico AS v ON m.id = v.id_medico
WHERE v.estado = 'Planificada'
GROUP BY m.id, m.nombre, m.apellido
HAVING DiasPlanificados > 20;
```

**Explicación:** calcula los días planificados de cada empleado y médico, filtra los totales mayores que 20 y combina los resultados con UNION ALL. Con los datos de prueba actuales no hay personas que cumplan la condición; un resultado vacío es válido.

### 19. Médicos con el mayor número de pacientes actualmente en sustitución

```sql
SELECT vp.nombre, vp.apellido, vp.CantidadPacientes
FROM vista_pacientes_medicos AS vp
WHERE vp.id IN (
    SELECT s.id_medico_sustituido
    FROM sustitucion AS s
    WHERE s.fecha_inicio <= CURDATE()
    AND (s.fecha_fin >= CURDATE() OR s.fecha_fin IS NULL)
)
AND vp.CantidadPacientes = (
    SELECT MAX(vp2.CantidadPacientes)
    FROM vista_pacientes_medicos AS vp2
    INNER JOIN sustitucion AS s ON vp2.id = s.id_medico_sustituido
    WHERE s.fecha_inicio <= CURDATE()
    AND (s.fecha_fin >= CURDATE() OR s.fecha_fin IS NULL)
);
```

**Explicación:** identifica los médicos que están siendo sustituidos en la fecha actual y compara sus cantidades de pacientes para obtener el mayor valor entre ellos.

### 20. Total de horas de consulta por especialidad y día de la semana

```sql
SELECT m.especialidad, h.dia_semana,
       SUM(TIME_TO_SEC(TIMEDIFF(h.hora_fin, h.hora_inicio)) / 3600) AS TotalHoras
FROM medico AS m
INNER JOIN horario_medico AS h ON m.id = h.id_medico
GROUP BY m.especialidad, h.dia_semana;
```

**Explicación:** calcula la duración de los horarios y acumula las horas por especialidad y día de la semana.

## Resultados de referencia

Los datos ficticios propuestos incluyen 5 médicos, 5 empleados, 11 pacientes, 9 horarios, 3 sustituciones, 4 registros de vacaciones de médicos y 4 de empleados.

| Consulta | Resultado esperado |
| --- | --- |
| 1 | Carlos: 6; Laura: 2; Andrés, Sofía y Daniel: 1 cada uno. |
| 2 | María: 15 días planificados; Ana: 15 disfrutados; Pedro: 16 planificados; Diana: 15 disfrutados; Luisa: 0. |
| 3 | Carlos Ramírez: 14 horas. |
| 4 | Sofía: 1; Daniel: 0 sustituciones finalizadas. |
| 5 | 1 médico en sustitución. |
| 6 | 9 filas agrupadas por médico y día. |
| 7 | Carlos Ramírez: 6 pacientes. |
| 8 | Ana Pérez y Diana Castro: 15 días cada una. |
| 9 | Sofía Martínez. |
| 10 | 9 filas de promedios por médico y día. |
| 11 | María López: 8 pacientes. |
| 12 | Carlos Ramírez: 6 pacientes y 14 horas. |
| 13 | 4 cargos con sus totales de vacaciones. |
| 14 | Titular: 8; Interino: 1; Sustituto: 2. |
| 15 | 9 filas agrupadas por médico y día. |
| 16 | Titular: 3; Interino: 0; Sustituto: 0. |
| 17 | 5 médicos con sus especialidades y cantidad de pacientes. |
| 18 | 0 registros. |
| 19 | Carlos Ramírez: 6 pacientes. |
| 20 | 7 filas agrupadas por especialidad y día. |

Los resultados de las consultas 4, 5, 9 y 19 corresponden al 2 de diciembre de 2026 y pueden variar al ejecutarlas en otra fecha debido al uso de CURDATE().

## Evidencias y consideraciones

- Adjuntar las capturas reales del modelo lógico y del modelo físico, así como las evidencias de ejecución disponibles.
- El modelo no almacena atenciones clínicas individuales; las consultas sobre pacientes atendidos se interpretan como pacientes asignados.
- Los días de vacaciones se cuentan como días calendario, incluyendo la fecha inicial y final.
- Las horas se calculan a partir de los bloques de consulta del horario semanal, registrados dentro del mismo día.
- Los datos son ficticios y tienen fines académicos.

## Conclusión

MediSistema organiza la información del centro de salud mediante siete tablas relacionadas y tres vistas reutilizables. Las veinte consultas permiten obtener información sobre pacientes, personal, vacaciones, sustituciones y horarios de consulta utilizando operaciones de selección, relaciones, agrupaciones, funciones de agregación y subconsultas en MySQL.
