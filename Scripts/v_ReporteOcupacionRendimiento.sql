

/*
Vista: v_ReporteOcupacionRendimiento
Propósito:
Proporciona métricas detalladas de ocupación y rendimiento por sitio y por mes,
optimizada para análisis en Power BI.

Incluye:
- Número total de reservas por sitio
- Días totales reservados
- Días promedio por reserva
- Costo promedio por día (normalizado por sitio)
- Monto total generado por cada sitio
- Identificadores y nombres de sitio
- Fecha de generación para auditoría

Esta vista soporta análisis de rentabilidad, ocupación y desempeño operativo
por ubicación dentro del sistema.
*/

CREATE or alter VIEW v_ReporteOcupacionRendimiento
AS
SELECT
	YEAR(r.fecha_inicio) AS Año,
	MONTH(r.fecha_inicio) as Mes,
	FORMAT(r.fecha_inicio, 'MMMM', 'es-ES') AS MesNombre,
	s.id_sitio,
	s.nombre_sitio,
	COUNT(r.id_reservacion) AS CantidadReservas,

	SUM(DATEDIFF(day, r.fecha_inicio, r.fecha_fin)) AS TotalDiasReservados,

	Case WHEN COUNT(r.id_reservacion) > 0
		THEN AVG(DATEDIFF(day, r.fecha_inicio, r.fecha_fin))
		ELSE 0 END AS DiasPromedio,

	CASE WHEN SUM(DATEDIFF(day, r.fecha_inicio, r.fecha_fin)) > 0
		THEN SUM(r.monto_total_cliente) * 1.0
			/ SUM(DATEDIFF(day, r.fecha_inicio, r.fecha_fin))
		ELSE 0 END AS CostoPromedioPorDia,

	SUM(r.monto_total_cliente) AS MontoGenerado,

	GETDATE() as FechaGeneracion
FROM Reservaciones r
INNER JOIN Sitios s on r.id_sitio = s.id_sitio
GROUP BY 
	YEAR(r.fecha_inicio),
	MONTH(r.fecha_inicio),
	FORMAT(r.fecha_inicio, 'MMMM', 'es-ES'),
	s.id_sitio,
	s.nombre_sitio
GO

GRANT SELECT ON v_ReporteOcupacionRendimiento TO db_reporter;