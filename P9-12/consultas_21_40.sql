-- ============================================================================
-- CUESTIONARIO SQL (PREGUNTAS 21 A 40) - UNIVERSIDAD_AVANZADA
-- ============================================================================

-- 21. Lista el nombre completo de todos los profesores con su departamento
SELECT p.nombre || ' ' || p.apellido AS nombre_completo,
       d.nombre AS departamento
FROM profesores p
LEFT JOIN departamentos d ON p.id_departamento = d.id_departamento
ORDER BY p.apellido, p.nombre;

-- 22. ¿Cuántos estudiantes están inscritos en asignaturas del departamento 'Ciencias de la Computación'?
SELECT COUNT(DISTINCT i.matricula_estudiante) AS total_estudiantes
FROM inscripciones i
JOIN grupos g ON i.id_grupo = g.id_grupo
JOIN asignaturas a ON g.codigo_asignatura = a.codigo
JOIN departamentos d ON a.id_departamento = d.id_departamento
WHERE d.nombre = 'Ciencias de la Computación';

-- 23. Muestra todas las asignaturas con sus prerequisitos (nombre de ambas)
SELECT a.nombre AS asignatura,
       p.obligatorio,
       pre.nombre AS prerequisito
FROM asignaturas a
LEFT JOIN prerequisitos p ON a.codigo = p.asignatura
LEFT JOIN asignaturas pre ON p.prerequisito = pre.codigo
ORDER BY a.nombre, pre.nombre;

-- 24. ¿Cuántos profesores de categoría 'TIT' imparten grupos en semestre 2024-1?
SELECT COUNT(DISTINCT p.DNI) AS total_profesores_tit
FROM profesores p
JOIN grupos g ON p.DNI = g.dni_profesor
WHERE p.categoria = 'TIT'
  AND g.semestre = '2024-1';

-- 25. ¿Cuántos estudiantes tienen como tutor a un profesor del departamento 'Matemáticas'?
SELECT COUNT(*) AS total_estudiantes
FROM estudiantes e
JOIN profesores p ON e.tutor_dni = p.DNI
JOIN departamentos d ON p.id_departamento = d.id_departamento
WHERE d.nombre = 'Matemáticas';

-- 26. ¿Cuál es el nombre del profesor con el salario más alto?
SELECT nombre || ' ' || apellido AS nombre_completo, salario
FROM profesores
WHERE salario = (SELECT MAX(salario) FROM profesores);

-- 27. ¿Cuántos profesores ganan más que el salario promedio?
SELECT COUNT(*) AS profesores_sobre_promedio
FROM profesores
WHERE salario > (SELECT AVG(salario) FROM profesores);

-- 28. ¿Cuál es el nombre del estudiante con el promedio más alto?
SELECT nombre || ' ' || apellido AS nombre_completo, promedio
FROM estudiantes
WHERE promedio = (SELECT MAX(promedio) FROM estudiantes);

-- 29. ¿Cuántas asignaturas tienen más créditos totales (teoría+práctica) que el promedio?
SELECT COUNT(*) AS asignaturas_sobre_promedio
FROM asignaturas
WHERE (creditos_teoria + creditos_practica) > (
    SELECT AVG(creditos_teoria + creditos_practica) FROM asignaturas
);

-- 30. ¿Qué departamento tiene el mayor presupuesto? (nombre)
SELECT nombre
FROM departamentos
WHERE presupuesto = (SELECT MAX(presupuesto) FROM departamentos);

-- 31. ¿Qué departamento tiene más profesores? (nombre y cantidad)
SELECT d.nombre AS departamento, COUNT(p.DNI) AS cantidad_profesores
FROM departamentos d
JOIN profesores p ON d.id_departamento = p.id_departamento
GROUP BY d.id_departamento, d.nombre
ORDER BY cantidad_profesores DESC, d.nombre
LIMIT 1;

-- 32. ¿Qué profesor imparte más grupos en semestre 2024-1? (nombre completo)
SELECT p.nombre || ' ' || p.apellido AS nombre_completo
FROM profesores p
JOIN grupos g ON p.DNI = g.dni_profesor
WHERE g.semestre = '2024-1'
GROUP BY p.DNI, p.nombre, p.apellido
ORDER BY COUNT(*) DESC
LIMIT 1;

-- 33. ¿Cuántos estudiantes tiene cada tutor? (solo tutores con más de 2 estudiantes)
SELECT p.DNI,
       p.nombre || ' ' || p.apellido AS tutor,
       COUNT(e.matricula) AS total_estudiantes
FROM profesores p
JOIN estudiantes e ON p.DNI = e.tutor_dni
GROUP BY p.DNI, p.nombre, p.apellido
HAVING COUNT(e.matricula) > 2
ORDER BY total_estudiantes DESC;

-- 34. ¿Cuál es el promedio de calificaciones finales de estudiantes aprobados?
SELECT ROUND(AVG(calificacion_final), 2) AS promedio_aprobados
FROM inscripciones
WHERE estado = 'Aprobado';

-- 35. ¿Cuántas asignaturas hay por cada nivel? (Básico, Intermedio, Avanzado, Especialización)
SELECT nivel, COUNT(*) AS total_asignaturas
FROM asignaturas
GROUP BY nivel
ORDER BY nivel;

-- 36. ¿Cuántos grupos están al límite o sobrecupo (inscritos >= cupo)?
SELECT COUNT(*) AS grupos_limite_o_sobrecupo
FROM grupos
WHERE inscritos >= cupo;

-- 37. ¿Cuántas asignaturas NO tienen prerequisitos?
SELECT COUNT(*) AS asignaturas_sin_prerequisitos
FROM asignaturas a
WHERE NOT EXISTS (
    SELECT 1
    FROM prerequisitos p
    WHERE p.asignatura = a.codigo
);

-- 38. ¿Cuántos profesores NO imparten grupos en el semestre 2024-1?
SELECT COUNT(*) AS profesores_sin_grupos_2024_1
FROM profesores p
WHERE NOT EXISTS (
    SELECT 1
    FROM grupos g
    WHERE g.dni_profesor = p.DNI
      AND g.semestre = '2024-1'
);

-- 39. ¿Cuántos estudiantes tienen promedio superior al promedio general?
SELECT COUNT(*) AS estudiantes_sobre_promedio
FROM estudiantes
WHERE promedio > (SELECT AVG(promedio) FROM estudiantes);

-- 40. ¿Cuál es la asignatura más popular (más inscripciones) en semestre 2024-1?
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
