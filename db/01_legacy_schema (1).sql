/**********************************************************************
  01_legacy_schema.sql
  ERP Web Demo - "legacy" schema

  Stands in for the existing VB.NET desktop ERP database.
  Styled deliberately like a legacy system:
     - tbl prefixes
     - char() codes as primary keys
     - money columns
     - bit flags instead of enums
     - NO foreign keys, NO rowversion, NO identity columns

  This schema is owned by the desktop application.
  EF Core must never touch it - no entities, no migrations.

  Compatible with SQL Server 2016+
  Run this first, then 02_legacy_seed.sql
**********************************************************************/

-- ---------------------------------------------------------------
-- Database
-- ---------------------------------------------------------------
IF DB_ID('ErpDemo') IS NULL
BEGIN
    PRINT 'Creating database ErpDemo...';
    EXEC('CREATE DATABASE ErpDemo');
END
GO

USE ErpDemo;
GO

-- ---------------------------------------------------------------
-- Clean re-run support (safe: only drops the legacy schema)
-- ---------------------------------------------------------------
IF OBJECT_ID('legacy.tblSalesInvoiceDet') IS NOT NULL DROP TABLE legacy.tblSalesInvoiceDet;
IF OBJECT_ID('legacy.tblSalesInvoice')    IS NOT NULL DROP TABLE legacy.tblSalesInvoice;
IF OBJECT_ID('legacy.tblItem')            IS NOT NULL DROP TABLE legacy.tblItem;
IF OBJECT_ID('legacy.tblCustomer')        IS NOT NULL DROP TABLE legacy.tblCustomer;
GO

IF SCHEMA_ID('legacy') IS NULL
    EXEC('CREATE SCHEMA legacy');
GO

-- ---------------------------------------------------------------
-- Customers
-- ---------------------------------------------------------------
CREATE TABLE legacy.tblCustomer
(
    CustCode     char(10)      NOT NULL,
    CustName     nvarchar(100) NOT NULL,
    CustNameAr   nvarchar(100) NULL,
    Phone        varchar(25)   NULL,
    CreditLimit  money         NOT NULL CONSTRAINT DF_tblCustomer_CreditLimit DEFAULT (0),
    InActive     bit           NOT NULL CONSTRAINT DF_tblCustomer_InActive    DEFAULT (0),
    CONSTRAINT PK_tblCustomer PRIMARY KEY CLUSTERED (CustCode)
);
GO

-- ---------------------------------------------------------------
-- Items
-- ---------------------------------------------------------------
CREATE TABLE legacy.tblItem
(
    ItemCode     char(15)      NOT NULL,
    ItemDesc     nvarchar(150) NOT NULL,
    UOM          char(5)       NOT NULL,
    StdCost      money         NOT NULL CONSTRAINT DF_tblItem_StdCost  DEFAULT (0),
    IsActive     bit           NOT NULL CONSTRAINT DF_tblItem_IsActive DEFAULT (1),
    CONSTRAINT PK_tblItem PRIMARY KEY CLUSTERED (ItemCode)
);
GO

-- ---------------------------------------------------------------
-- Sales invoice header
--   TotalAmount = sum of line totals (pre-VAT)
--   VatAmount   = 11%
--   NetAmount   = TotalAmount + VatAmount
--   PostedFlag  = 'Y' / 'N'
-- ---------------------------------------------------------------
CREATE TABLE legacy.tblSalesInvoice
(
    InvNo        int           NOT NULL,
    InvDate      datetime      NOT NULL,
    CustCode     char(10)      NOT NULL,
    Remarks      nvarchar(250) NULL,
    TotalAmount  money         NOT NULL CONSTRAINT DF_tblSalesInvoice_TotalAmount DEFAULT (0),
    VatAmount    money         NOT NULL CONSTRAINT DF_tblSalesInvoice_VatAmount   DEFAULT (0),
    NetAmount    money         NOT NULL CONSTRAINT DF_tblSalesInvoice_NetAmount   DEFAULT (0),
    PostedFlag   char(1)       NOT NULL CONSTRAINT DF_tblSalesInvoice_PostedFlag  DEFAULT ('N'),
    UserID       varchar(20)   NULL,
    CONSTRAINT PK_tblSalesInvoice PRIMARY KEY CLUSTERED (InvNo)
);
GO

CREATE INDEX IX_tblSalesInvoice_InvDate  ON legacy.tblSalesInvoice (InvDate);
CREATE INDEX IX_tblSalesInvoice_CustCode ON legacy.tblSalesInvoice (CustCode);
GO

-- ---------------------------------------------------------------
-- Sales invoice lines
--   LineTotal = ROUND(Qty * UnitPrice * (1 - DiscPct/100), 2)
-- ---------------------------------------------------------------
CREATE TABLE legacy.tblSalesInvoiceDet
(
    InvNo        int            NOT NULL,
    LineNum       smallint       NOT NULL,
    ItemCode     char(15)       NOT NULL,
    Qty          decimal(18,4)  NOT NULL,
    UnitPrice    money          NOT NULL,
    DiscPct      decimal(5,2)   NOT NULL CONSTRAINT DF_tblSalesInvoiceDet_DiscPct DEFAULT (0),
    LineTotal    money          NOT NULL,
    CONSTRAINT PK_tblSalesInvoiceDet PRIMARY KEY CLUSTERED (InvNo, LineNum)
);
GO

PRINT 'Legacy schema created. Now run 02_legacy_seed.sql';
GO
