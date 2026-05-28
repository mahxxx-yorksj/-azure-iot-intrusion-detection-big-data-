CREATE DATABASE IoTIDS;
GO

USE IoTIDS;
GO

CREATE MASTER KEY ENCRYPTION BY PASSWORD = 'Globalnabeel2026!.';
GO

CREATE DATABASE SCOPED CREDENTIAL WorkspaceIdentity
WITH IDENTITY = 'Managed Identity';
GO

CREATE EXTERNAL DATA SOURCE IoTDataLake
WITH (
    LOCATION = 'https://mahjabeen.dfs.core.windows.net/mahjabeenbd',
    CREDENTIAL = WorkspaceIdentity
);
GO