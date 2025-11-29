/*
Procedimiento almacenado: usp_ReportesGananciasPorAño
Propósito:
Genera un reporte anual segmentado por mes, utilizado para análisis de tendencias
y reportes ejecutivos en herramientas de BI.

Incluye:
- Mes y nombre del mes
- Cantidad de reservas en el año consultado
- Promedio de días reservados por mes
- Fecha de generación para trazabilidad

Este SP facilita consultas dinámicas según el año solicitado y permite
integración directa con dashboards y modelos de datos externos.
*/

CREATE or alter PROCEDURE usp_ReportesGananciasPorAño
	@año INT
AS 
BEGIN
	SET NOCOUNT ON;

	SELECT 
		@año AS AÑO,
		MONTH(r.fecha_inicio) as Mes,
		FORMAT(r.fecha_inicio, 'MMMM', 'es-ES') AS MesNombre,

		COUNT(*) AS CantidadReservas,

		AVG(
			CASE 
				WHEN DATEDIFF(DAY, r.fecha_inicio, r.fecha_fin) > 0
					THEN DATEDIFF(DAY, r.fecha_fin, r.fecha_fin)
				ELSE NULL
			END
		) * 1.0 AS DiasPromedio,

		GETDATE() AS FechaGeneracion
	FROM Reservaciones r
	WHERE YEAR(r.fecha_inicio) = @año
	GROUP BY
		MONTH(r.fecha_inicio),
		FORMAT(r.fecha_inicio, 'MMMM', 'es-ES')
	ORDER BY
		MONTH(r.fecha_inicio);
END;
GO

GRANT EXECUTE ON usp_ReportesGananciasPorAño TO db_reporter;

