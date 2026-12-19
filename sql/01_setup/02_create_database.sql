USE master;
GO
IF DB_ID(N'RetailDW') IS NULL
BEGIN
    CREATE DATABASE RetailDW;
END;
GO
SELECT name AS DatabaseName, state_desc AS DatabaseStatus FROM sys.databases WHERE name = N'RetailDW';
