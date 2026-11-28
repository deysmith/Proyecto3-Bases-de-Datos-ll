SET LANGUAGE Spanish;
GO

INSERT INTO Dim_Fecha (
    date_key,
    full_date,
    year,
    month,
    month_name,
    day,
    day_name
) VALUES (
    0,
    '19000101',
    0,
    0,
    'Desconocido',
    0,
    'Desconocido'
);
GO

WITH calendario AS (
    SELECT CAST('2010-01-01' AS DATE) AS fecha
    UNION ALL
    SELECT DATEADD(DAY, 1, fecha)
    FROM calendario
    WHERE fecha < '2030-12-31'
)
INSERT INTO Dim_Fecha (
    date_key,
    full_date,
    year,
    month,
    month_name,
    day,
    day_name
)
SELECT
    CONVERT(INT, CONVERT(CHAR(8), fecha, 112)),
    fecha,
    YEAR(fecha),
    MONTH(fecha),
    DATENAME(MONTH, fecha),
    DAY(fecha),
    DATENAME(WEEKDAY, fecha)
FROM calendario
OPTION (MAXRECURSION 0);
GO

select * from Dim_Fecha