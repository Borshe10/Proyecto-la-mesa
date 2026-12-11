# Cuestionario SQL: Preguntas 21 a 40 

---

## 21. Lista el nombre completo de todos los profesores con su departamento
- **R:** Todos los profesores con su nombre, apellido y el nombre de su departamento (usando `LEFT JOIN` para incluir también profesores sin departamento asignado).
- **SQL:**
```sql
SELECT p.nombre || ' ' || p.apellido AS nombre_completo,
       d.nombre AS departamento
FROM profesores p
LEFT JOIN departamentos d ON p.id_departamento = d.id_departamento
ORDER BY p.apellido, p.nombre;
```

---

## 22. ¿Cuántos estudiantes están inscritos en asignaturas del departamento 'Ciencias de la Computación'?
- **R:** **4** estudiantes distintos (`2022-002`, `2023-001`, `2023-002` y `2024-001`).
- **SQL:**
```sql
SELECT COUNT(DISTINCT i.matricula_estudiante) AS total_estudiantes
FROM inscripciones i
JOIN grupos g ON i.id_grupo = g.id_grupo
JOIN asignaturas a ON g.codigo_asignatura = a.codigo
JOIN departamentos d ON a.id_departamento = d.id_departamento
WHERE d.nombre = 'Ciencias de la Computación';
```

---

## 23. Muestra todas las asignaturas con sus prerequisitos (nombre de ambas)
- **R:** Todas las asignaturas junto con el nombre de su asignatura prerrequisito (usando `LEFT JOIN` para no omitir las asignaturas que no tienen prerrequisitos).
- **SQL:**
```sql
SELECT a.nombre AS asignatura,
       p.obligatorio,
       pre.nombre AS prerequisito
FROM asignaturas a
LEFT JOIN prerequisitos p ON a.codigo = p.asignatura
LEFT JOIN asignaturas pre ON p.prerequisito = pre.codigo
ORDER BY a.nombre, pre.nombre;
```

---

## 24. ¿Cuántos profesores de categoría 'TIT' imparten grupos en semestre 2024-1?
- **R:** **4** profesores (`P001`, `P003`, `P005` y `P012`).
- **SQL:**
```sql
SELECT COUNT(DISTINCT p.DNI) AS total_profesores_tit
FROM profesores p
JOIN grupos g ON p.DNI = g.dni_profesor
WHERE p.categoria = 'TIT'
  AND g.semestre = '2024-1';
```

---

## 25. ¿Cuántos estudiantes tienen como tutor a un profesor del departamento 'Matemáticas'?
- **R:** **2** estudiantes (`2023-004` y `2023-005`, ambos tutorados por `P003` del departamento de Matemáticas).
- **SQL:**
```sql
SELECT COUNT(*) AS total_estudiantes
FROM estudiantes e
JOIN profesores p ON e.tutor_dni = p.DNI
JOIN departamentos d ON p.id_departamento = d.id_departamento
WHERE d.nombre = 'Matemáticas';
```

---

## 26. ¿Cuál es el nombre del profesor con el salario más alto?
- **R:** **Patricia Hernández Cruz** (`P007`, con salario `60000.00`).
- **SQL:**
```sql
SELECT nombre || ' ' || apellido AS nombre_completo, salario
FROM profesores
WHERE salario = (SELECT MAX(salario) FROM profesores);
```

---

## 27. ¿Cuántos profesores ganan más que el salario promedio?
- **R:** **6** profesores (`P001`, `P003`, `P005`, `P007`, `P010` y `P012`, por encima del promedio salarial general de `46800.00`).
- **SQL:**
```sql
SELECT COUNT(*) AS profesores_sobre_promedio
FROM profesores
WHERE salario > (SELECT AVG(salario) FROM profesores);
```

---

## 28. ¿Cuál es el nombre del estudiante con el promedio más alto?
- **R:** **Carmen Flores Vega** (`2022-001`, con promedio `9.50`).
- **SQL:**
```sql
SELECT nombre || ' ' || apellido AS nombre_completo, promedio
FROM estudiantes
WHERE promedio = (SELECT MAX(promedio) FROM estudiantes);
```

---

## 29. ¿Cuántas asignaturas tienen más créditos totales (teoría+práctica) que el promedio?
- **R:** **8** asignaturas con `7.0` créditos totales (`CS202`, `CS302`, `CS401`, `SE202`, `SI301`, `NET201`, `SEC301` y `SEC401`), que superan el promedio de créditos totales (`6.14`).
- **SQL:**
```sql
SELECT COUNT(*) AS asignaturas_sobre_promedio
FROM asignaturas
WHERE (creditos_teoria + creditos_practica) > (
    SELECT AVG(creditos_teoria + creditos_practica) FROM asignaturas
);
```

---

## 30. ¿Qué departamento tiene el mayor presupuesto? (nombre)
- **R:** **Inteligencia Artificial** (`600000.00`).
- **SQL:**
```sql
SELECT nombre
FROM departamentos
WHERE presupuesto = (SELECT MAX(presupuesto) FROM departamentos);
```

---

## 31. ¿Qué departamento tiene más profesores? (nombre y cantidad)
- **R:** **Ciencias de la Computación** con **3** profesores (`P001`, `P002` y `P008`).
- **SQL:**
```sql
SELECT d.nombre AS departamento, COUNT(p.DNI) AS cantidad_profesores
FROM departamentos d
JOIN profesores p ON d.id_departamento = p.id_departamento
GROUP BY d.id_departamento, d.nombre
ORDER BY cantidad_profesores DESC, d.nombre
LIMIT 1;
```

---

## 32. ¿Qué profesor imparte más grupos en semestre 2024-1? (nombre completo)
- **R:** **Ana García Martínez** (`P001`, con 3 grupos asignados en el semestre `2024-1`).
- **SQL:**
```sql
SELECT p.nombre || ' ' || p.apellido AS nombre_completo
FROM profesores p
JOIN grupos g ON p.DNI = g.dni_profesor
WHERE g.semestre = '2024-1'
GROUP BY p.DNI, p.nombre, p.apellido
ORDER BY COUNT(*) DESC
LIMIT 1;
```

---

## 33. ¿Cuántos estudiantes tiene cada tutor? (solo tutores con más de 2 estudiantes)
- **R:** Ningún tutor tiene estrictamente más de 2 estudiantes asignados en los datos cargados (el máximo por tutor es 2, por lo que `HAVING COUNT(*) > 2` no devuelve filas).
- **SQL:**
```sql
SELECT p.DNI,
       p.nombre || ' ' || p.apellido AS tutor,
       COUNT(e.matricula) AS total_estudiantes
FROM profesores p
JOIN estudiantes e ON p.DNI = e.tutor_dni
GROUP BY p.DNI, p.nombre, p.apellido
HAVING COUNT(e.matricula) > 2
ORDER BY total_estudiantes DESC;
```

---

## 34. ¿Cuál es el promedio de calificaciones finales de estudiantes aprobados?
- **R:** El promedio aritmético de `calificacion_final` para todas las inscripciones con `estado = 'Aprobado'`.
- **SQL:**
```sql
SELECT ROUND(AVG(calificacion_final), 2) AS promedio_aprobados
FROM inscripciones
WHERE estado = 'Aprobado';
```

---

## 35. ¿Cuántas asignaturas hay por cada nivel? (Básico, Intermedio, Avanzado, Especialización)
- **R:** Conteo de asignaturas agrupado por `nivel` (`Básico`: 4, `Intermedio`: 7, `Avanzado`: 8, `Especialización`: 2).
- **SQL:**
```sql
SELECT nivel, COUNT(*) AS total_asignaturas
FROM asignaturas
GROUP BY nivel
ORDER BY nivel;
```

---

## 36. ¿Cuántos grupos están al límite o sobrecupo (inscritos >= cupo)?
- **R:** **2** grupos (`CS101` grupo `B` con `inscritos = 40` y `cupo = 40`; `MA101` grupo `B` con `inscritos = 46` y `cupo = 45`).
- **SQL:**
```sql
SELECT COUNT(*) AS grupos_limite_o_sobrecupo
FROM grupos
WHERE inscritos >= cupo;
```

---

## 37. ¿Cuántas asignaturas NO tienen prerequisitos?
- **R:** **9** asignaturas sin prerrequisitos registrados en `prerequisitos`.
- **SQL:**
```sql
SELECT COUNT(*) AS asignaturas_sin_prerequisitos
FROM asignaturas a
WHERE NOT EXISTS (
    SELECT 1
    FROM prerequisitos p
    WHERE p.asignatura = a.codigo
);
```

---

## 38. ¿Cuántos profesores NO imparten grupos en el semestre 2024-1?
- **R:** **2** profesores (`P008` y `P015` no tienen grupos registrados en `'2024-1'`).
- **SQL:**
```sql
SELECT COUNT(*) AS profesores_sin_grupos_2024_1
FROM profesores p
WHERE NOT EXISTS (
    SELECT 1
    FROM grupos g
    WHERE g.dni_profesor = p.DNI
      AND g.semestre = '2024-1'
);
```

---

## 39. ¿Cuántos estudiantes tienen promedio superior al promedio general?
- **R:** **8** estudiantes cuyo `promedio` es mayor al promedio general de la tabla `estudiantes`.
- **SQL:**
```sql
SELECT COUNT(*) AS estudiantes_sobre_promedio
FROM estudiantes
WHERE promedio > (SELECT AVG(promedio) FROM estudiantes);
```

---

## 40. ¿Cuál es la asignatura más popular (más inscripciones) en semestre 2024-1?
- **R:** **CS102** (`Estructuras de Datos`), encabezando el orden por número de inscripciones en el semestre `2024-1`.
- **SQL:**
```sql
SELECT a.codigo,
       a.nombre,
       COUNT(i.id_inscripcion) AS total_inscripciones
FROM asignaturas a
JOIN grupos g ON a.codigo = g.codigo_asignatura
JOIN inscripciones i ON g.id_grupo = i.id_grupo
WHERE g.semestre = '2024-1'
GROUP BY a.codigo, a.nombre
ORDER BY total_inscripciones DESC, a.codigo
LIMIT 1;
```