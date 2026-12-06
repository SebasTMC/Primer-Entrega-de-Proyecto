-- EJERCICIO 3.4: Consultas analiticas sobre el almacen asignado (Sismos)
-- Base de datos: datawarehouse (Proyecto_Fork, PostgreSQL 17)

-- Consulta 1: Ranking nacional por entidad federativa segun impacto economico total
SELECT
    z.nom_ent AS entidad,
    COUNT(*) AS total_sismos,
    ROUND(AVG(s.magnitud)::numeric, 2) AS magnitud_promedio,
    SUM(f.poblacion_afectada) AS poblacion_afectada_total,
    ROUND(SUM(f.impacto_economico)::numeric, 2) AS impacto_economico_total,
    DENSE_RANK() OVER (ORDER BY SUM(f.impacto_economico) DESC) AS ranking_impacto,
    ROUND(
        (100.0 * SUM(f.impacto_economico) / NULLIF(SUM(SUM(f.impacto_economico)) OVER (), 0))::numeric,
        2
    ) AS pct_impacto_nacional
FROM fact_impacto_sismos_imputed f
JOIN dim_zonas z ON z.id_zonas = f.id_zonas
JOIN dim_sismos s ON s.id_sismo = f.id_sismo
GROUP BY z.nom_ent
ORDER BY ranking_impacto, entidad;

-- Consulta 2: Evolucion anual de sismos e impacto economico con acumulados historicos
SELECT
    t.anio,
    COUNT(*) AS sismos_anio,
    ROUND(MAX(s.magnitud)::numeric, 2) AS magnitud_maxima,
    ROUND(SUM(f.impacto_economico)::numeric, 2) AS impacto_anual,
    SUM(COUNT(*)) OVER (
        ORDER BY t.anio
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS sismos_acumulados,
    ROUND(
        SUM(SUM(f.impacto_economico)) OVER (
            ORDER BY t.anio
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        )::numeric,
        2
    ) AS impacto_acumulado
FROM fact_impacto_sismos_imputed f
JOIN dim_tiempo t ON t.id_tiempo = f.id_tiempo
JOIN dim_sismos s ON s.id_sismo = f.id_sismo
GROUP BY t.anio
ORDER BY t.anio;

-- Consulta 3: Top 3 entidades con mayor impacto economico por anio frente a su promedio trimestral
WITH impacto_trimestral AS (
    SELECT
        t.anio,
        t.trimestre,
        z.nom_ent AS entidad,
        ROUND(AVG(e.valor_agregado)::numeric, 2) AS valor_agregado_entidad,
        COUNT(*) AS eventos_trimestre,
        ROUND(SUM(f.impacto_economico)::numeric, 2) AS impacto_trimestral,
        ROUND(AVG(f.indice_zscore)::numeric, 4) AS zscore_promedio
    FROM fact_impacto_sismos_imputed f
    JOIN dim_tiempo t ON t.id_tiempo = f.id_tiempo
    JOIN dim_zonas z ON z.id_zonas = f.id_zonas
    JOIN dim_economia e ON e.id_economia = f.id_economia
    GROUP BY t.anio, t.trimestre, z.nom_ent
),
clasificado AS (
    SELECT
        anio,
        trimestre,
        entidad,
        valor_agregado_entidad,
        eventos_trimestre,
        impacto_trimestral,
        zscore_promedio,
        ROUND(AVG(impacto_trimestral) OVER (PARTITION BY entidad)::numeric, 2) AS promedio_trimestral_entidad,
        ROW_NUMBER() OVER (PARTITION BY anio ORDER BY impacto_trimestral DESC) AS top_en_anio
    FROM impacto_trimestral
)
SELECT *
FROM clasificado
WHERE top_en_anio <= 3
ORDER BY anio, top_en_anio;