USE RetailDW;
GO
SELECT schema_id AS SchemaID, name AS SchemaName
FROM sys.schemas
WHERE name IN (N'raw', N'stg', N'dw', N'etl')
ORDER BY name;
GO
IF (SELECT COUNT(*) FROM sys.schemas WHERE name IN (N'raw', N'stg', N'dw', N'etl')) <> 4
    THROW 51000, 'Expected four warehouse schemas.', 1;
GO
