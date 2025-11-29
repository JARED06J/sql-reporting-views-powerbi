/*
Vista: v_ResumenAlquileres
Propósito:
Genera un resumen mensual de las reservas registradas, incluyendo métricas clave
para análisis en Power BI y reportes gerenciales.

Incluye:
- Cantidad total de reservas por mes
- Promedio de días reservados
- Costo promedio por día (normalizado por reserva)
- Monto total cancelado por los clientes
- Formato de mes en nombre y número
- Fecha de generación para control de auditoría

Esta vista centraliza indicadores de desempeño mensual y facilita el consumo
directo desde herramientas de Business Intelligence.
*/

create or alter view v_ResumenAlquileres
AS
SELECT 
	FORMAT(r.fecha_inicio, 'MMMM', 'es-ES') AS MesNombre,
	YEAR(r.fecha_inicio) as Año,
	MONTH(r.fecha_inicio) AS MES,

	COUNT(*) AS CantidadReservas,

	AVG(DATEDIFF(DAY, r.fecha_inicio, r.fecha_fin)) * 1.0 AS DiasPromedio,

	AVG(CASE
		WHEN DATEDIFF(DAY, r.fecha_inicio, r.fecha_fin) > 0
			THEN r.monto_total_cliente / DATEDIFF(DAY, r.fecha_inicio, r.fecha_fin)
			else NULL
		END) AS CostoPromedioPorDia,
	SUM(r.monto_total_cliente) AS MontoTotalCancelado,

	GETDATE() AS FechaGeneracion
FROM Reservaciones r
GROUP BY
	YEAR(r.fecha_inicio),
	MONTH(r.fecha_inicio),
	FORMAT(r.fecha_inicio, 'MMMM', 'es-ES');
GO

GRANT SELECT ON dbo.v_ResumenAlquileres TO db_reporter;