USE RetailDW;
GO

CREATE TABLE bronze.Sales
(
    BronzeSalesID BIGINT IDENTITY(1,1) NOT NULL,

    OrderID VARCHAR(50) NULL,
    OrderLineID VARCHAR(50) NULL,
    OrderDate VARCHAR(50) NULL,
    CustomerID VARCHAR(50) NULL,
    ProductID VARCHAR(50) NULL,
    StoreID VARCHAR(50) NULL,

    Quantity VARCHAR(50) NULL,
    UnitPrice VARCHAR(50) NULL,
    DiscountAmount VARCHAR(50) NULL,
    TotalAmount VARCHAR(50) NULL,

    SourceFileName VARCHAR(500) NULL,
    BatchID BIGINT NULL,

    IngestionTimestamp DATETIME2 NOT NULL
        DEFAULT SYSUTCDATETIME(),

    CONSTRAINT PK_BronzeSales
        PRIMARY KEY (BronzeSalesID)
);
GO
