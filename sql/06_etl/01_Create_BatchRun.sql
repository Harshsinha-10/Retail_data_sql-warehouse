USE RetailDW;
GO

CREATE TABLE etl.BatchRun
(
    BatchID BIGINT IDENTITY(1,1) NOT NULL,
    PipelineName VARCHAR(100) NOT NULL,
    SourceFileName VARCHAR(500) NULL,
    StartTime DATETIME2 NOT NULL
        DEFAULT SYSUTCDATETIME(),
    EndTime DATETIME2 NULL,
    ExecutionStatus VARCHAR(20) NOT NULL
        DEFAULT 'STARTED',
    RecordsRead BIGINT NOT NULL DEFAULT 0,
    RecordsInserted BIGINT NOT NULL DEFAULT 0,
    RecordsRejected BIGINT NOT NULL DEFAULT 0,
    ErrorMessage NVARCHAR(MAX) NULL,

    CONSTRAINT PK_BatchRun
        PRIMARY KEY (BatchID)
);
GO
