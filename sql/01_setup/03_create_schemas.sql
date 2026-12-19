USE RetailDW;
GO

IF SCHEMA_ID('bronze') IS NULL
    EXEC('CREATE SCHEMA bronze');
GO

IF SCHEMA_ID('silver') IS NULL
    EXEC('CREATE SCHEMA silver');
GO

IF SCHEMA_ID('gold') IS NULL
    EXEC('CREATE SCHEMA gold');
GO

IF SCHEMA_ID('etl') IS NULL
    EXEC('CREATE SCHEMA etl');
GO

SELECT
    schema_id AS SchemaID,
    name AS SchemaName
FROM sys.schemas
WHERE name IN ('bronze', 'silver', 'gold', 'etl')
ORDER BY name;
