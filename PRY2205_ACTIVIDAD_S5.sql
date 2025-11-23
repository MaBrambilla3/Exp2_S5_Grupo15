-- ===========================================
-- CASO 1
-- ===========================================

PROMPT === CONSULTA CASO 1 ===

SELECT
    c.numrun AS RUT,
    INITCAP(
        c.pnombre || ' ' ||
        NVL(c.snombre,'') || ' ' ||
        c.appaterno || ' ' ||
        NVL(c.apmaterno,'')
    ) AS NOMBRE_COMPLETO,
    p.nombre_prof_ofic AS PROFESION,
    EXTRACT(YEAR FROM c.fecha_inscripcion) AS ANIO_INSCRIPCION
FROM cliente c
JOIN profesion_oficio p
    ON c.cod_prof_ofic = p.cod_prof_ofic
JOIN tipo_cliente tc
    ON c.cod_tipo_cliente = tc.cod_tipo_cliente
WHERE tc.nombre_tipo_cliente LIKE '%dependientes%'
  AND LOWER(p.nombre_prof_ofic) IN ('contador', 'vendedor')
  AND EXTRACT(YEAR FROM c.fecha_inscripcion) >
        (SELECT ROUND(AVG(EXTRACT(YEAR FROM fecha_inscripcion)))
         FROM cliente)
ORDER BY RUT ASC;


-- ===========================================
-- CASO 2
-- ===========================================

PROMPT === CREANDO TABLA CLIENTES_CUPOS_COMPRA ===

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE CLIENTES_CUPOS_COMPRA';
EXCEPTION
    WHEN OTHERS THEN NULL;
END;
/

CREATE TABLE CLIENTES_CUPOS_COMPRA (
    RUT              NUMBER(10),
    EDAD             NUMBER(3),
    CUPO_DISPONIBLE  NUMBER(10),
    FECHA_PROCESO    DATE
);

PROMPT === INSERTANDO DATOS EN CLIENTES_CUPOS_COMPRA ===

INSERT INTO CLIENTES_CUPOS_COMPRA (RUT, EDAD, CUPO_DISPONIBLE, FECHA_PROCESO)
SELECT
    c.numrun AS RUT,
    FLOOR(MONTHS_BETWEEN(SYSDATE, c.fecha_nacimiento) / 12) AS EDAD,
    tc.cupo_disp_compra AS CUPO_DISPONIBLE,
    SYSDATE AS FECHA_PROCESO
FROM cliente c
JOIN tarjeta_cliente tc
    ON c.numrun = tc.numrun
WHERE tc.cupo_disp_compra >= (
          SELECT MAX(tc2.cupo_disp_compra)
          FROM tarjeta_cliente tc2
          WHERE EXTRACT(YEAR FROM tc2.fecha_solic_tarjeta) = EXTRACT(YEAR FROM SYSDATE) - 1
      )
ORDER BY EDAD ASC;

COMMIT;

PROMPT === DATOS INSERTADOS ===

SELECT * FROM CLIENTES_CUPOS_COMPRA;
