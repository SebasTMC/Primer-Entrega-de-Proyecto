# Cambio de Esquema Individual — Bryan David Encarnacion Lorenzana (`bRYANNDAVID78`)
* **Consulta habilitada:** `SELECT z.nom_ent, a.nivel_severidad, COUNT(*) FROM alertas_sismicas_evaluadas a JOIN dim_zonas z ON z.id_zonas = a.id_zonas GROUP BY z.nom_ent, a.nivel_severidad;`
* **Justificacion:** Crea `alertas_sismicas_evaluadas` con `UNIQUE(id_sismo, id_zonas)` sin alterar `fact_impacto_sismos_imputed`.
