/*
PROYECTO 5 - ANÁLISIS DE CRM PARA GERENTES
*/

/*
RENDIMIENTO DEL CUATRIMESTRE ACTUAL
*/

/*
1. ¿Cuánto fue el valor total de las ventas cerradas para el Q4 del 2017 por el equipo del gerente Melvin Marxen?
*/
SELECT
	st.manager AS Gerente,
	ROUND(SUM(sp.close_value) /1000) AS Venta
FROM sales_pipeline sp
JOIN sales_teams st ON sp.sales_agent = st.sales_agent
WHERE st.manager = "Melvin Marxen" 
	AND YEAR(sp.close_date) = 2017 
    AND QUARTER(sp.close_date) = 4
GROUP BY st.manager;


/*
2. ¿Cuánto fue el valor promedio por venta cerrada para el Q4 del 2017 por el equipo del gerente Melvin Marxen?
*/
SELECT
	st.manager AS Gerente,
	ROUND(AVG(sp.close_value)) AS Venta_promedio
FROM sales_pipeline sp
JOIN sales_teams st ON sp.sales_agent = st.sales_agent
WHERE st.manager = "Melvin Marxen" 
	AND YEAR(sp.close_date) = 2017 
    AND QUARTER(sp.close_date) = 4
    AND sp.deal_stage = "Won"
GROUP BY st.manager;


/*
3. ¿Cuánto fue el tiempo promedio (en semanas) para cerrar una oportunidad en el Q4 del 2017 por el equipo del gerente Melvin Marxen?
*/
SELECT
	st.manager AS Gerente,
	ROUND((AVG(DATEDIFF(sp.close_date, sp.engage_date))/7),2) AS tiempo_cierre
FROM sales_pipeline sp
JOIN sales_teams st ON sp.sales_agent = st.sales_agent
WHERE st.manager = "Melvin Marxen" 
	AND YEAR(sp.close_date) = 2017 
    AND QUARTER(sp.close_date) = 4
GROUP BY st.manager;

/*
4. ¿Cuántas nuevas oportunidades fueron creadas en el Q4 del 2017 para el equipo del gerente Melvin Marxen?
*/

SELECT
	st.manager AS Gerente,
	COUNT(*) AS nuevas_oportunidades
FROM sales_pipeline sp
JOIN sales_teams st ON sp.sales_agent = st.sales_agent
WHERE st.manager = "Melvin Marxen" 
	AND YEAR(sp.engage_date) = 2017 
    AND QUARTER(sp.engage_date) = 4
GROUP BY st.manager;

/*
5. ¿Cuál es el valor potencial de las oportunidades abiertas con el status de "Engaging" en el 
Q4 del 2017 por el equipo del gerente Melvin Marxen?
Nota: Maneja los valores en miles
*/

SELECT
	st.manager AS Gerente,
	ROUND(SUM(p.sales_price) /1000) AS Venta_potencial
FROM sales_pipeline sp
JOIN sales_teams st ON sp.sales_agent = st.sales_agent
JOIN products p ON sp.product = p.product
WHERE st.manager = "Melvin Marxen" 
    AND sp.engage_date <= "2017-12-31"
    AND sp.deal_stage = "Engaging"
GROUP BY st.manager;

/*
DESEMPEÑO POR AGENTE (TABLA)

6.	¿Cuál es la tasa de conversión (oportunidades cerradas / oportunidades totales) 
por agentes bajo el equipo del gerente Melvin Marxen en el Q4 del 2017?

7. ¿Cuál es la cantidad de oportunidades ganadas por agentes
bajo el equipo del gerente Melvin Marxen en el Q4 del 2017?

8. ¿Cuál es el valor total de oportunidades ganadas por agentes
bajo el equipo del gerente Melvin Marxen en el Q4 del 2017?

9. ¿Cuál es el promedio de ventas de las oportunidades ganadas por agentes
bajo el equipo del gerente Melvin Marxen en el Q4 del 2017?

10. ¿Cuál es el promedio de semanas para ganar una oportunidad por agente
bajo el equipo del gerente Melvin Marxen en el Q4 del 2017?

11. ¿Cuál es el % de oportunidades ganadas con un descuento en el precio del producto por agente
bajo el equipo del gerente Melvin Marxen en el Q4 del 2017?
*/
WITH agent_stats AS (
	SELECT
		sp.sales_agent AS Agente,
		COUNT(sp.opportunity_id) AS oportunidades_totales,
		SUM(CASE
			WHEN sp.deal_stage = "Won" THEN 1
			ELSE 0
		END) AS oportunidades_ganadas,
	   SUM(CASE
			WHEN sp.deal_stage = "Won" THEN sp.close_value
			ELSE 0
		END) AS monto_oportunidades_ganadas,
		ROUND((AVG(DATEDIFF(sp.close_date, sp.engage_date))/7),2) AS tiempo_cierre
	FROM sales_pipeline sp
	JOIN sales_teams st ON sp.sales_agent = st.sales_agent
	WHERE st.manager = "Melvin Marxen" 
		AND YEAR(sp.close_date) = 2017 
		AND QUARTER(sp.close_date) = 4
	GROUP BY sp.sales_agent
),
discount_stats AS(
	SELECT
		st.sales_agent AS agente,
		ROUND(SUM(CASE
			WHEN p.sales_price > sp.close_value THEN 1
			ELSE 0
		END) / COUNT(sp.opportunity_id) * 100, 1) AS oportunidades_con_descuento
	FROM sales_pipeline sp
	JOIN sales_teams st ON sp.sales_agent = st.sales_agent
	JOIN products p ON sp.product = p.product
	WHERE st.manager = "Melvin Marxen" 
		AND YEAR(sp.close_date) = 2017 
		AND QUARTER(sp.close_date) = 4
		AND sp.deal_stage = "Won"
	GROUP BY sp.sales_agent
)

SELECT
	ag.agente,
	ROUND(ag.oportunidades_ganadas / ag.oportunidades_totales, 1) AS tasa_conversion,
    ag.oportunidades_ganadas,
    ag.monto_oportunidades_ganadas,
    ROUND(ag.monto_oportunidades_ganadas / ag.oportunidades_ganadas) AS monto_promedio,
    ag.tiempo_cierre,
    ds.oportunidades_con_descuento
FROM agent_stats ag
JOIN discount_stats ds ON ag.agente = ds.agente;

/*
VENTAS Y CONVERSION POR PRODUCTO (TABLA)

12. ¿Cuál es la tasa de conversion por producto bajo el equipo del gerente Melvin Marxen en el Q4 del 2017?

13. ¿Cuál es la cantidad de oportunidades gandas por producto bajo el equipo del gerente Melvin Marxen en el Q4 del 2017?

14. ¿Cuánto dinero se genero por las oportunidades ganadas que fueron hechas por producto 
bajo el equipo del gerente Melvin Marxen en el Q4 del 2017?
*/
WITH prod_stats AS(
	SELECT
		sp.product,
        COUNT(*) AS oportunidades_totales,
        SUM(CASE
			WHEN sp.deal_stage = "Won" THEN 1
			ELSE 0
		END) AS oportunidades_ganadas,
        SUM(CASE
			WHEN sp.deal_stage = "Won" THEN sp.close_value
			ELSE 0
		END) AS monto_oportunidades_ganadas
	FROM sales_pipeline sp
    JOIN sales_teams st ON sp.sales_agent = st.sales_agent
    WHERE st.manager = "Melvin Marxen" 
		AND YEAR(sp.close_date) = 2017 
		AND QUARTER(sp.close_date) = 4
	GROUP BY sp.product
    ORDER BY monto_oportunidades_ganadas DESC)

SELECT
	ps.product,
    ROUND(ps.oportunidades_ganadas / ps.oportunidades_totales, 2) AS tasa_conversion,
    ps.oportunidades_ganadas,
    ps.monto_oportunidades_ganadas
FROM prod_stats ps;



/*
VENTAS DEL CUATRIMESTRE ACTUAL
*/


/*
15. ¿Cuál es la venta total (en dinero) por sector bajo el equipo del gerente Melvin Marxen en el Q4 del 2017?
Nota: Maneja los valores en miles y sin decimales
*/
SELECT
	a.sector,
	ROUND(SUM(sp.close_value) /1000) AS Venta
FROM sales_pipeline sp
JOIN sales_teams st ON sp.sales_agent = st.sales_agent
JOIN accounts a ON sp.account = a.account
WHERE st.manager = "Melvin Marxen" 
	AND YEAR(sp.close_date) = 2017 
    AND QUARTER(sp.close_date) = 4
GROUP BY a.sector
ORDER BY Venta DESC;

/*
16. ¿Cuál es la venta total (en dinero) por producto bajo el equipo del gerente Melvin Marxen en el Q4 del 2017?
Nota: Maneja los valores en millones y con 2 decimales
*/
SELECT
	sp.product,
	ROUND(SUM(sp.close_value) /1000000, 2) AS Venta
FROM sales_pipeline sp
JOIN sales_teams st ON sp.sales_agent = st.sales_agent
WHERE st.manager = "Melvin Marxen" 
	AND YEAR(sp.close_date) = 2017 
    AND QUARTER(sp.close_date) = 4
GROUP BY sp.product;

/*
17. Identifica las 5 mejores cuentas bajo el equipo del gerente Melvin Marxen en el Q4 del 2017
Nota: Maneja los valores en miles y sin decimales
*/
SELECT
	sp.account,
	ROUND(SUM(sp.close_value) /1000) AS Venta
FROM sales_pipeline sp
JOIN sales_teams st ON sp.sales_agent = st.sales_agent
WHERE st.manager = "Melvin Marxen" 
	AND YEAR(sp.close_date) = 2017 
    AND QUARTER(sp.close_date) = 4
GROUP BY sp.account
ORDER BY Venta DESC
LIMIT 5;

/*
18. Crea una tabla con el detalle de cada venta bajo el equipo del gerente Melvin Marxen en el Q4 del 2017 
que contenga las siguientes columnas:

	1. Nombre del agente
	2. Fecha de cierre de la oportunidad
	3. Semanas para lograr el cierre
	4. Cuenta
	5. Producto
	6. Valor de la venta
*/

SELECT
	sp.sales_agent AS Agent,
    sp.close_date AS Closed,
    ROUND(DATEDIFF(sp.close_date,sp.engage_date)/7) AS Wks_to_close,
    sp.account AS Account,
    sp.product AS Porduct,
    sp.close_value AS Sale_Value
FROM sales_pipeline sp
JOIN sales_teams st ON sp.sales_agent = st.sales_agent
WHERE st.manager = "Melvin Marxen" 
	AND YEAR(sp.close_date) = 2017 
    AND QUARTER(sp.close_date) = 4
    AND sp.deal_stage = "Won"
ORDER BY Closed DESC;

/*
REPORTE DE OPORTUNIDADES ABIERTAS
*/


/*
19. Haz una tabla con todas las oportunidades abiertas bajo el equipo del gerente Melvin Marxen en el Q4 del 2017
con las siguientes columnas
	1. Agente
    2. Producto
    3. Cuenta
    4. Fecha de contacto
    5. Valor de la oportunidad
*/
SELECT DISTINCT deal_stage FROM sales_pipeline;


SELECT
	sp.sales_agent AS Agent,
    sp.product AS Product,
    COALESCE(sp.account, "") AS Account,
    sp.engage_date AS Engaged_Date,
    p.sales_price AS Opp_Value
FROM sales_pipeline sp
JOIN sales_teams st ON sp.sales_agent = st.sales_agent
JOIN products p USING (product)
WHERE st.manager = "Melvin Marxen" 
    AND sp.deal_stage = "Engaging"
ORDER BY Engaged_Date;



/*
RENDIMIENTO DEL CUATRIMESTRE ACTUAL POR EQUIPO
*/

    
/*
20. ¿Cuánto fue el valor total de las ventas (en dinero) de todos los equipos agrupado por gerente en el Q4 del 2017?
Nota: Maneja los valores en miles y sin decimales
*/
SELECT
	st.manager AS Manager,
    ROUND(SUM(sp.close_value) /1000) AS Venta
FROM sales_pipeline sp
JOIN sales_teams st ON sp.sales_agent = st.sales_agent
WHERE YEAR(sp.close_date) = 2017 
    AND QUARTER(sp.close_date) = 4
GROUP BY st.manager
ORDER BY Venta DESC;

/*
21. ¿Cuánto fue el número de oportunidades ganadas de todos los equipos agrupado por gerente en el Q4 del 2017?
*/
SELECT
	st.manager AS Manager,
    SUM(CASE
		WHEN sp.deal_stage = "Won" THEN 1 ELSE 0
        END) AS Oportunidades_Ganadas
FROM sales_pipeline sp
JOIN sales_teams st ON sp.sales_agent = st.sales_agent
WHERE YEAR(sp.close_date) = 2017 
    AND QUARTER(sp.close_date) = 4
GROUP BY st.manager
ORDER BY Oportunidades_Ganadas DESC;


/*
22. ¿Cuánto fue el promedio del valor de las ventas (en dinero) de oportunidades ganadas de todos los equipos 
agrupado por gerente en el Q4 del 2017?
Nota: Maneja los valores en miles y sin decimales
*/
WITH sales_stats AS(
	SELECT
		st.manager AS Manager,
		SUM(sp.close_value)  AS Venta,
		SUM(CASE
		WHEN sp.deal_stage = "Won" THEN 1 ELSE 0
        END) AS Oportunidades_Ganadas,
        ROUND((AVG(DATEDIFF(sp.close_date, sp.engage_date))/7),2) AS tiempo_cierre
	FROM sales_pipeline sp
	JOIN sales_teams st ON sp.sales_agent = st.sales_agent
	WHERE YEAR(sp.close_date) = 2017 
		AND QUARTER(sp.close_date) = 4
	GROUP BY st.manager),
discount_stats AS(
	SELECT
		st.manager AS Manager,
		ROUND(SUM(CASE
			WHEN p.sales_price > sp.close_value THEN 1
			ELSE 0
		END) / COUNT(sp.opportunity_id) * 100, 1) AS oportunidades_con_descuento
	FROM sales_pipeline sp
	JOIN sales_teams st ON sp.sales_agent = st.sales_agent
	JOIN products p ON sp.product = p.product
	WHERE st.manager = "Melvin Marxen" 
		AND YEAR(sp.close_date) = 2017 
		AND QUARTER(sp.close_date) = 4
		AND sp.deal_stage = "Won"
	GROUP BY sp.sales_agent
)

SELECT
	ss.Manager,
    ss.Venta,
    ss.Oportunidades_Ganadas,
    ROUND(ss.Venta / ss.Oportunidades_Ganadas) AS Venta_Promedio
FROM sales_stats ss
ORDER BY Venta_Promedio DESC;
	

/*
23. ¿Cuánto fue el promedio de semanas para cerrar una oportunidad entre todos los equipos 
agrupado por gerente en el Q4 del 2017?
Nota: Maneja los numeros con 1 decimal
*/
WITH sales_stats AS(
	SELECT
		st.manager AS Manager,
		SUM(sp.close_value)  AS Venta,
		SUM(CASE
		WHEN sp.deal_stage = "Won" THEN 1 ELSE 0
        END) AS Oportunidades_Ganadas,
        ROUND((AVG(DATEDIFF(sp.close_date, sp.engage_date))/7),1) AS tiempo_cierre
	FROM sales_pipeline sp
	JOIN sales_teams st ON sp.sales_agent = st.sales_agent
	WHERE YEAR(sp.close_date) = 2017 
		AND QUARTER(sp.close_date) = 4
	GROUP BY st.manager),
discount_stats AS(
	SELECT
		st.manager AS Manager,
		ROUND(SUM(CASE
			WHEN p.sales_price > sp.close_value THEN 1
			ELSE 0
		END) / COUNT(sp.opportunity_id) * 100, 1) AS oportunidades_con_descuento
	FROM sales_pipeline sp
	JOIN sales_teams st ON sp.sales_agent = st.sales_agent
	JOIN products p ON sp.product = p.product
	WHERE st.manager = "Melvin Marxen" 
		AND YEAR(sp.close_date) = 2017 
		AND QUARTER(sp.close_date) = 4
		AND sp.deal_stage = "Won"
	GROUP BY sp.sales_agent
)

SELECT
	ss.Manager,
    ss.tiempo_cierre AS Wks_to_Close
FROM sales_stats ss
ORDER BY Wks_to_Close;

/*
24. ¿Cuánto fue el porcentaje de descuento de las oportunidades ganadas entre todos los equipos 
agrupado por gerente en el Q4 del 2017?
Nota: Maneja los numeros con 1 decimal
*/
WITH sales_stats AS(
	SELECT
		st.manager AS Manager,
		SUM(sp.close_value)  AS Venta,
		SUM(CASE
		WHEN sp.deal_stage = "Won" THEN 1 ELSE 0
        END) AS Oportunidades_Ganadas,
        ROUND((AVG(DATEDIFF(sp.close_date, sp.engage_date))/7),1) AS tiempo_cierre
	FROM sales_pipeline sp
	JOIN sales_teams st ON sp.sales_agent = st.sales_agent
	WHERE YEAR(sp.close_date) = 2017 
		AND QUARTER(sp.close_date) = 4
	GROUP BY st.manager),
discount_stats AS(
	SELECT
		st.manager AS Manager,
		ROUND(SUM(CASE
			WHEN p.sales_price > sp.close_value THEN 1
			ELSE 0
		END) / COUNT(sp.opportunity_id) * 100, 1) AS oportunidades_con_descuento
	FROM sales_pipeline sp
	JOIN sales_teams st ON sp.sales_agent = st.sales_agent
	JOIN products p ON sp.product = p.product
	WHERE YEAR(sp.close_date) = 2017 
		AND QUARTER(sp.close_date) = 4
		AND sp.deal_stage = "Won"
	GROUP BY st.manager
)

SELECT
	ds.Manager,
    ds.oportunidades_con_descuento
FROM discount_stats ds
ORDER BY ds.oportunidades_con_descuento;


/*
25. ¿Cuánto fue la cantidad de nuevas oportunidades entre todos los equipos agrupado por gerente en el Q4 del 2017?
*/
	SELECT
		st.manager AS Manager,
		COUNT(*) AS Nuevas_Opps
	FROM sales_pipeline sp
	JOIN sales_teams st ON sp.sales_agent = st.sales_agent
	WHERE sp.engage_date >= "2017-10-01" 
		AND sp.engage_date <= "2017-12-31"
	GROUP BY st.manager
    ORDER BY Nuevas_Opps DESC;

/*
BONUS
*/

/*
1. ¿Cuánto fue el valor total de las ventas cerradas para el Q4 del 2017 por el equipo del gerente Melvin Marxen?
	- Crea una columna donde obtengas al valor del cuatrimestre anterior
    - Crea una columna donde obtengas el valor promedio de todos los equipos
    - AVANZADO: Obteng solo una fila por cada columna
*/

WITH closed_sales AS(
	SELECT
		st.manager AS Gerente,
        QUARTER(sp.close_date) AS Trimestre,
		SUM(sp.close_value) AS Venta
    FROM sales_pipeline sp
    JOIN sales_teams st ON sp.sales_agent = st.sales_agent
    WHERE sp.close_date IS NOT NULL
		AND YEAR(sp.close_date) = 2017
    GROUP BY Gerente, Trimestre),
avg_team AS(
	SELECT
		ROUND(AVG(cs.Venta),2) AS Venta_Promedio_Trimestre
    FROM closed_sales cs
    WHERE cs.Trimestre = 4)

SELECT
	cs.Gerente,
	MAX(CASE WHEN cs.Trimestre = 4 THEN cs.Venta END) AS Total_Q4,
    MAX(CASE WHEN cs.Trimestre = 3 THEN cs.Venta END) AS Total_Q3,
    at.Venta_Promedio_Trimestre AS Venta_Promedio_Equipo_Q4
FROM closed_sales cs, avg_team at
WHERE cs.Gerente = "Melvin Marxen";


/*
2. ¿Cuánto fue el valor promedio por venta cerrada para el Q4 del 2017 por el equipo del gerente Melvin Marxen?
	- Crea una columna donde obtengas al valor del cuatrimestre anterior
    - Crea una columna donde obtengas el valor promedio de todos los equipos
    - AVANZADO: Obteng solo una fila por cada columna
*/
WITH closed_sales AS(
	SELECT
		st.manager AS Gerente,
        QUARTER(sp.close_date) AS Trimestre,
		ROUND(AVG(sp.close_value)) AS Venta_Promedio
    FROM sales_pipeline sp
    JOIN sales_teams st ON sp.sales_agent = st.sales_agent
    WHERE sp.close_date IS NOT NULL
		AND YEAR(sp.close_date) = 2017
        AND sp.deal_stage = "Won"
    GROUP BY Gerente, Trimestre),
avg_team AS(
	SELECT
		ROUND(AVG(cs.Venta_Promedio)) AS Venta_Promedio_Trimestre
    FROM closed_sales cs
    WHERE cs.Trimestre = 4)

SELECT
	cs.Gerente,
	MAX(CASE WHEN cs.Trimestre = 4 THEN cs.Venta_Promedio END) AS Total_Q4,
    MAX(CASE WHEN cs.Trimestre = 3 THEN cs.Venta_Promedio END) AS Total_Q3,
    at.Venta_Promedio_Trimestre AS Venta_Promedio_Equipo_Q4
FROM closed_sales cs, avg_team at
WHERE cs.Gerente = "Melvin Marxen";

/*
3. ¿Cuánto fue el tiempo promedio (en semanas) para cerrar una oportunidad en el Q4 del 2017 por el equipo del gerente Melvin Marxen?
	- Crea una columna donde obtengas al valor del cuatrimestre anterior
    - Crea una columna donde obtengas el valor promedio de todos los equipos
    - AVANZADO: Obteng solo una fila por cada columna
*/
WITH closed_sales AS(
	SELECT
		st.manager AS Gerente,
        QUARTER(sp.close_date) AS Trimestre,
		ROUND((AVG(DATEDIFF(sp.close_date, sp.engage_date))/7),1) AS tiempo_cierre
    FROM sales_pipeline sp
    JOIN sales_teams st ON sp.sales_agent = st.sales_agent
    WHERE sp.close_date IS NOT NULL
		AND YEAR(sp.close_date) = 2017
        AND sp.deal_stage = "Won"
    GROUP BY Gerente, Trimestre),
avg_team AS(
	SELECT
		ROUND(AVG(cs.tiempo_cierre)) AS Cierre_Promedio_Trimestre
    FROM closed_sales cs
    WHERE cs.Trimestre = 4)

SELECT
	cs.Gerente,
	MAX(CASE WHEN cs.Trimestre = 4 THEN cs.tiempo_cierre END) AS Total_Q4,
    MAX(CASE WHEN cs.Trimestre = 3 THEN cs.tiempo_cierre END) AS Total_Q3,
    at.Cierre_Promedio_Trimestre AS Cierre_Promedio_Equipo_Q4
FROM closed_sales cs, avg_team at
WHERE cs.Gerente = "Melvin Marxen";

