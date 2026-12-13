

\c postgres

DROP DATABASE IF EXISTS universidad_triggers;
CREATE DATABASE universidad_triggers TEMPLATE universidad_avanzada;

\c universidad_triggers

UPDATE grupos g
SET inscritos = (
    SELECT COUNT(*)
    FROM inscripciones i
    WHERE i.id_grupo = g.id_grupo
);

SELECT COUNT(*) AS grupos_descuadrados_inicio
FROM grupos g
LEFT JOIN (
    SELECT id_grupo, COUNT(*) AS real
    FROM inscripciones
    GROUP BY id_grupo
) r ON g.id_grupo = r.id_grupo
WHERE g.inscritos <> COALESCE(r.real, 0);

CREATE OR REPLACE FUNCTION fn_actualizar_inscritos_grupo()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        UPDATE grupos
        SET inscritos = inscritos + 1
        WHERE id_grupo = NEW.id_grupo;
        RETURN NEW;

    ELSIF TG_OP = 'DELETE' THEN
        UPDATE grupos
        SET inscritos = inscritos - 1
        WHERE id_grupo = OLD.id_grupo;
        RETURN OLD;

    ELSIF TG_OP = 'UPDATE' THEN
        IF NEW.id_grupo IS DISTINCT FROM OLD.id_grupo THEN
            UPDATE grupos
            SET inscritos = inscritos - 1
            WHERE id_grupo = OLD.id_grupo;

            UPDATE grupos
            SET inscritos = inscritos + 1
            WHERE id_grupo = NEW.id_grupo;
        END IF;
        RETURN NEW;
    END IF;

    RETURN NULL;
END;
$$;

CREATE TRIGGER trg_mantener_inscritos_grupo
AFTER INSERT OR UPDATE OF id_grupo OR DELETE ON inscripciones
FOR EACH ROW
EXECUTE FUNCTION fn_actualizar_inscritos_grupo();

SELECT id_grupo, codigo_asignatura, numero_grupo, inscritos AS antes_insert
FROM grupos WHERE id_grupo = 1;

INSERT INTO inscripciones (matricula_estudiante, id_grupo, fecha_inscripcion, estado)
VALUES ('2021-001', 1, CURRENT_DATE, 'Inscrito');

SELECT id_grupo, codigo_asignatura, numero_grupo, inscritos AS despues_insert
FROM grupos WHERE id_grupo = 1;

-- Comprobación de cuadre tras INSERT
SELECT COUNT(*) AS descuadrados_tras_insert
FROM grupos g
LEFT JOIN (SELECT id_grupo, COUNT(*) AS real FROM inscripciones GROUP BY id_grupo) r
  ON g.id_grupo = r.id_grupo
WHERE g.inscritos <> COALESCE(r.real, 0);


SELECT id_grupo, codigo_asignatura, numero_grupo, inscritos AS antes_update
FROM grupos WHERE id_grupo IN (1, 2) ORDER BY id_grupo;

UPDATE inscripciones
SET id_grupo = 2
WHERE matricula_estudiante = '2021-001' AND id_grupo = 1;

SELECT id_grupo, codigo_asignatura, numero_grupo, inscritos AS despues_update
FROM grupos WHERE id_grupo IN (1, 2) ORDER BY id_grupo;

SELECT COUNT(*) AS descuadrados_tras_update
FROM grupos g
LEFT JOIN (SELECT id_grupo, COUNT(*) AS real FROM inscripciones GROUP BY id_grupo) r
  ON g.id_grupo = r.id_grupo
WHERE g.inscritos <> COALESCE(r.real, 0);

DELETE FROM inscripciones
WHERE matricula_estudiante = '2021-001' AND id_grupo = 2;

SELECT id_grupo, codigo_asignatura, numero_grupo, inscritos AS despues_delete
FROM grupos WHERE id_grupo = 2;

SELECT COUNT(*) AS descuadrados_tras_delete
FROM grupos g
LEFT JOIN (SELECT id_grupo, COUNT(*) AS real FROM inscripciones GROUP BY id_grupo) r
  ON g.id_grupo = r.id_grupo
WHERE g.inscritos <> COALESCE(r.real, 0);


SELECT id_grupo, codigo_asignatura, numero_grupo, inscritos AS antes_borrar_estudiante
FROM grupos WHERE id_grupo IN (7, 8, 17) ORDER BY id_grupo;

DELETE FROM estudiantes WHERE matricula = '2022-001';

SELECT id_grupo, codigo_asignatura, numero_grupo, inscritos AS despues_borrar_estudiante
FROM grupos WHERE id_grupo IN (7, 8, 17) ORDER BY id_grupo;

SELECT COUNT(*) AS descuadrados_tras_cascade
FROM grupos g
LEFT JOIN (SELECT id_grupo, COUNT(*) AS real FROM inscripciones GROUP BY id_grupo) r
  ON g.id_grupo = r.id_grupo
WHERE g.inscritos <> COALESCE(r.real, 0);