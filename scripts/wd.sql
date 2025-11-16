CREATE SCHEMA IF NOT EXISTS dw;
SET schema 'dw';

-------------------------------------------------------
-- 1. Cargar staging (ya sin conversiones a DATE)
-------------------------------------------------------
DROP TABLE IF EXISTS staging_exportaciones;

CREATE TABLE staging_exportaciones AS
SELECT *
FROM read_csv_auto('C:/Users/Haxeb/OneDrive/Escritorio/Ing. Datos/Final/data/staging/gold/exportaciones_completo_limpio.csv');

-------------------------------------------------------
-- 2. DIM FECHA (fecha es STRING → hay que partirla)
-------------------------------------------------------
DROP TABLE IF EXISTS dw.dim_fecha;

CREATE TABLE dw.dim_fecha AS
SELECT DISTINCT
    FECHA_PROCESO AS fecha_raw,
    DATE_TRUNC('month', FECHA_PROCESO)::DATE AS fecha_id,
    EXTRACT(YEAR FROM FECHA_PROCESO)::INT AS ano,
    LPAD(EXTRACT(MONTH FROM FECHA_PROCESO)::TEXT, 2, '0') AS mes
FROM dw.staging_exportaciones
WHERE FECHA_PROCESO IS NOT NULL;

-------------------------------------------------------
-- 3. DIM EXPORTADOR
-------------------------------------------------------
DROP TABLE IF EXISTS dim_exportador;

CREATE TABLE dim_exportador AS
SELECT DISTINCT
    NIT_EXPORTADOR::BIGINT        AS exportador_id,
    RAZON_SOCIAL_EXPORTADOR       AS razon_social,
    DIREC_EXPORTADOR              AS direccion,
    CLASE_EXPORTADOR,
    TIPO_USUARIO,
    COD_USUARIO
FROM staging_exportaciones
WHERE NIT_EXPORTADOR IS NOT NULL;

-------------------------------------------------------
-- 4. DIM TRANSPORTE
-------------------------------------------------------
DROP TABLE IF EXISTS dim_transporte;

CREATE TABLE dim_transporte AS
SELECT DISTINCT
    COD_MODO_TRANSPORTE       AS transporte_id,
    MODO_TRANSPORTE,
    BANDERA,
    COD_NACIONALIDAD_BANDERA,
    NACIONALIDAD_BANDERA
FROM staging_exportaciones
WHERE COD_MODO_TRANSPORTE IS NOT NULL;

-------------------------------------------------------
-- 5. DIM ADUANA
-------------------------------------------------------
DROP TABLE IF EXISTS dim_aduana;

CREATE TABLE dim_aduana AS
SELECT DISTINCT
    COD_ADUANA_DESPACHO       AS aduana_id,
    ADUANA_DESPACHO,
    COD_ADUANA_SALIDA,
    ADUANA_SALIDA
FROM staging_exportaciones
WHERE COD_ADUANA_DESPACHO IS NOT NULL;

-------------------------------------------------------
-- 6. DIM SUBPARTIDA
-------------------------------------------------------
DROP TABLE IF EXISTS dim_subpartida;

CREATE TABLE dim_subpartida AS
SELECT DISTINCT
    SUBPARTIDA,
    COD_REGION_ORIGEN,
    REGION_DE_ORIGEN
FROM staging_exportaciones
WHERE SUBPARTIDA IS NOT NULL;

-------------------------------------------------------
-- 7. FACT TABLE
-------------------------------------------------------
DROP TABLE IF EXISTS fact_exportaciones;

CREATE TABLE fact_exportaciones AS
SELECT
    NIT_EXPORTADOR::BIGINT       AS exportador_id,
    COD_PAIS_DESTINO_NUM         AS pais_id,
    COD_MODO_TRANSPORTE          AS transporte_id,
    COD_ADUANA_DESPACHO          AS aduana_id,
    SUBPARTIDA                   AS subpartida_id,
    PAIS_DESTINO_FINAL           AS nombre_pais,

    -- fecha transformada a primer día del mes
    DATE_TRUNC('month', FECHA_PROCESO)::DATE AS fecha_id,

    NUMERO_SERIE,
    OFICINA,
    TIPO_DECLARACION,
    TIPO_DESPACHO,
    COD_MONEDA_TRANSACCION,
    FORMA_PAGO,
    COD_TIPO_EMBARQUE,
    TIPO_DE_EMBARQUE,
    COD_TIPO_DATOS,
    TIPO_DE_DATOS,

    CANTIDAD_UNIDADES_FISICAS,
    PESO_BRUTO_KGS,
    PESO_NETO_KGS,
    VALOR_FOB_USD,
    VALOR_FOB_PESOS,
    VLR_SERIE_AGREGADO_NAL_USD,
    VALOR_SERIE_FLETES_USD,
    VALOR_SERIE_SEGUROS_USD,
    VLR_SERIE_OTROS_GASTOS_USD

FROM staging_exportaciones
WHERE FECHA_PROCESO IS NOT NULL;

