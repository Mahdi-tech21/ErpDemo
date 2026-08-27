/**********************************************************************
  02_legacy_seed.sql
  ERP Web Demo - seed data for the "legacy" schema

  Produces:
     40  customers  (5 inactive)
     60  items      (15 families x 4 variants)
    400  invoices   spread over the last 18 months
    ~1400 invoice lines (1-6 per invoice)

  Randomness is DETERMINISTIC (SHA2_256 of a fixed key), so re-running
  this script always produces the same data. Only InvDate depends on
  today's date, so the data always looks recent.

  Currency: USD.  VAT: 11%.

  Compatible with SQL Server 2016+
**********************************************************************/

USE ErpDemo;
GO

SET NOCOUNT ON;

DELETE FROM legacy.tblSalesInvoiceDet;
DELETE FROM legacy.tblSalesInvoice;
DELETE FROM legacy.tblItem;
DELETE FROM legacy.tblCustomer;
GO

/*====================================================================
  Helper: numbers table 1..1000
====================================================================*/
IF OBJECT_ID('tempdb..#Nums') IS NOT NULL DROP TABLE #Nums;

SELECT TOP (1000)
       n = CAST(ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS int)
INTO #Nums
FROM sys.all_objects a
CROSS JOIN sys.all_objects b;

CREATE UNIQUE CLUSTERED INDEX IX_Nums ON #Nums(n);
GO

/*====================================================================
  1. CUSTOMERS  (40, last 5 inactive)
====================================================================*/
INSERT INTO legacy.tblCustomer (CustCode, CustName, CustNameAr, Phone, CreditLimit, InActive)
VALUES
 ('C0001','Cedar Trading Co.',           N'شركة الأرز التجارية',        '01-345678',  25000, 0),
 ('C0002','Beirut Supplies SARL',        N'بيروت للتوريدات ش.م.م',      '01-987654',  40000, 0),
 ('C0003','Hariri Contracting',          N'الحريري للمقاولات',          '03-112233',  75000, 0),
 ('C0004','Nour Electrical',             N'النور للكهرباء',             '03-445566',  15000, 0),
 ('C0005','Al Sharq Industries',         N'الشرق للصناعات',             '05-220011',  60000, 0),
 ('C0006','Khoury Brothers',             N'إخوان خوري',                 '01-556677',  30000, 0),
 ('C0007','Mediterranean Steel',         N'الأبيض المتوسط للحديد',      '01-778899',  90000, 0),
 ('C0008','Jbeil Hardware',              N'جبيل للأدوات الصحية',        '09-540321',  12000, 0),
 ('C0009','Tripoli Building Materials',  N'طرابلس لمواد البناء',        '06-431122',  55000, 0),
 ('C0010','Saida Plumbing Center',       N'صيدا لمستلزمات السباكة',     '07-720044',  18000, 0),
 ('C0011','Zahle Agro Supplies',         N'زحلة للتجهيزات الزراعية',    '08-800112',  22000, 0),
 ('C0012','Green Valley Est.',           N'مؤسسة الوادي الأخضر',        '03-667788',  35000, 0),
 ('C0013','Phoenicia Trading',           N'فينيقيا التجارية',           '01-334455',  48000, 0),
 ('C0014','Achrafieh Interiors',         N'الأشرفية للديكور',           '01-201202',  20000, 0),
 ('C0015','Bekaa Industrial Works',      N'البقاع للأشغال الصناعية',    '08-901234',  65000, 0),
 ('C0016','Metn Construction',           N'المتن للإنشاءات',            '04-712345',  80000, 0),
 ('C0017','Sarafand Metal Works',        N'الصرفند للمعادن',            '07-455667',  27000, 0),
 ('C0018','Batroun Marine Supplies',     N'البترون للتجهيزات البحرية',  '06-741852',  16000, 0),
 ('C0019','Chouf Timber Co.',            N'الشوف للأخشاب',              '05-500600',  33000, 0),
 ('C0020','Hamra Office Solutions',      N'الحمرا لتجهيزات المكاتب',    '01-750750',  14000, 0),
 ('C0021','Baalbek General Trading',     N'بعلبك للتجارة العامة',       '08-370370',  29000, 0),
 ('C0022','Sin El Fil Electronics',      N'سن الفيل للإلكترونيات',      '01-490490',  21000, 0),
 ('C0023','Dbayeh Marine',               N'ضبية مارين',                 '04-544544',  38000, 0),
 ('C0024','Halba Agri Center',           N'حلبا للمركز الزراعي',        '06-690690',  17000, 0),
 ('C0025','Aley Glass Works',            N'عاليه للزجاج',               '05-556655',  24000, 0),
 ('C0026','Nabatieh Tools Depot',        N'النبطية لمستودع العدد',      '07-762762',  19000, 0),
 ('C0027','Verdun Home Center',          N'فردان سنتر للمنزل',          '01-808080',  26000, 0),
 ('C0028','Jounieh Paint Supply',        N'جونية للدهانات',             '09-931931',  23000, 0),
 ('C0029','Tyre Cold Storage',           N'صور للتبريد',                '07-345345',  42000, 0),
 ('C0030','Antelias Auto Parts',         N'أنطلياس لقطع الغيار',        '04-410410',  31000, 0),
 ('C0031','Ghazir Ceramics',             N'غزير للسيراميك',             '09-855855',  28000, 0),
 ('C0032','Furn El Chebbak Traders',     N'فرن الشباك للتجارة',         '01-292929',  20000, 0),
 ('C0033','Kaslik Design Studio',        N'الكسليك للتصميم',            '09-644644',  13000, 0),
 ('C0034','Bourj Hammoud Metals',        N'برج حمود للمعادن',           '01-262626',  36000, 0),
 ('C0035','Hazmieh Logistics',           N'الحازمية للخدمات اللوجستية', '05-457457',  50000, 0),
 ('C0036','Rmeil Trading House',         N'الرميل التجارية',            '01-448448',  22000, 0),
 -- inactive customers (still have historical invoices - realistic)
 ('C0037','Old Port Suppliers',          N'المرفأ القديم للتوريدات',    '01-580580',      0, 1),
 ('C0038','Karantina Steel (closed)',    N'الكرنتينا للحديد (مقفلة)',   '01-591591',      0, 1),
 ('C0039','Dora Trading (dormant)',      N'الدورة التجارية (متوقفة)',   '01-255255',      0, 1),
 ('C0040','Mkalles Depot (closed)',      N'مستودع المكلس (مقفل)',       '01-683683',      0, 1);
GO

/*====================================================================
  2. ITEMS  (15 families x 4 variants = 60)
====================================================================*/
;WITH Fam AS (
    SELECT * FROM (VALUES
        ( 1, N'Steel Pipe',        'PCS ',   45.00),
        ( 2, N'Copper Wire',       'MTR ',    3.20),
        ( 3, N'PVC Conduit',       'MTR ',    1.80),
        ( 4, N'Portland Cement',   'BAG ',    7.50),
        ( 5, N'Ceramic Tile',      'BOX ',   22.00),
        ( 6, N'Acrylic Paint',     'GAL ',   31.00),
        ( 7, N'Plywood Sheet',     'SHT ',   28.00),
        ( 8, N'Insulation Roll',   'ROLL',   64.00),
        ( 9, N'LED Panel',         'PCS ',   18.50),
        (10, N'Circuit Breaker',   'PCS ',   26.00),
        (11, N'Water Pump',        'PCS ',  185.00),
        (12, N'Gate Valve',        'PCS ',   39.00),
        (13, N'Sanitary Basin',    'PCS ',   72.00),
        (14, N'Door Handle Set',   'SET ',   15.00),
        (15, N'Silicone Sealant',  'TUBE',    4.60)
    ) f(FamId, FamName, UOM, BaseCost)
),
Var AS (
    SELECT * FROM (VALUES
        (1, N'Type A', 1.00),
        (2, N'Type B', 1.35),
        (3, N'Type C', 1.80),
        (4, N'Type D', 2.40)
    ) v(VarId, VarName, Mult)
),
Items AS (
    SELECT ItemNo = ((f.FamId - 1) * 4) + v.VarId,
           ItemDesc = f.FamName + N' - ' + v.VarName,
           f.UOM,
           StdCost = CAST(ROUND(f.BaseCost * v.Mult, 2) AS money)
    FROM Fam f CROSS JOIN Var v
)
INSERT INTO legacy.tblItem (ItemCode, ItemDesc, UOM, StdCost, IsActive)
SELECT CAST('ITM' + RIGHT('00000' + CAST(ItemNo AS varchar(5)), 5) AS char(15)),
       ItemDesc,
       UOM,
       StdCost,
       CASE WHEN ItemNo % 20 = 0 THEN 0 ELSE 1 END      -- 3 discontinued items
FROM Items;
GO

/*====================================================================
  3. INVOICE HEADERS  (400, InvNo 1001..1400)
     Totals are filled in step 5 from the actual lines.
====================================================================*/
;WITH H AS (
    SELECT n,
           InvNo = 1000 + n,
           hDate = CONVERT(int, SUBSTRING(HASHBYTES('SHA2_256', CONCAT('date|',  n)), 1, 4)) & 2147483647,
           hTime = CONVERT(int, SUBSTRING(HASHBYTES('SHA2_256', CONCAT('time|',  n)), 1, 4)) & 2147483647,
           hCust = CONVERT(int, SUBSTRING(HASHBYTES('SHA2_256', CONCAT('cust|',  n)), 1, 4)) & 2147483647,
           hPost = CONVERT(int, SUBSTRING(HASHBYTES('SHA2_256', CONCAT('post|',  n)), 1, 4)) & 2147483647,
           hUser = CONVERT(int, SUBSTRING(HASHBYTES('SHA2_256', CONCAT('user|',  n)), 1, 4)) & 2147483647,
           hRem  = CONVERT(int, SUBSTRING(HASHBYTES('SHA2_256', CONCAT('rem|',   n)), 1, 4)) & 2147483647
    FROM #Nums
    WHERE n <= 400
)
INSERT INTO legacy.tblSalesInvoice (InvNo, InvDate, CustCode, Remarks, TotalAmount, VatAmount, NetAmount, PostedFlag, UserID)
SELECT
    H.InvNo,
    -- spread over the last ~18 months, business hours 08:00-17:00
    DATEADD(minute, 480 + (H.hTime % 540),
        DATEADD(day, -(H.hDate % 548), CAST(CAST(GETDATE() AS date) AS datetime))),
    CAST('C' + RIGHT('000' + CAST(1 + (H.hCust % 40) AS varchar(4)), 4) AS char(10)),
    CASE H.hRem % 5
        WHEN 0 THEN N'Delivery to site'
        WHEN 1 THEN N'Payment on 30 days'
        WHEN 2 THEN NULL
        WHEN 3 THEN N'Customer pickup'
        ELSE NULL
    END,
    0, 0, 0,                                   -- totals filled later
    CASE WHEN (H.hPost % 10) < 7 THEN 'Y' ELSE 'N' END,
    CASE H.hUser % 4
        WHEN 0 THEN 'ADMIN'
        WHEN 1 THEN 'SALES1'
        WHEN 2 THEN 'SALES2'
        ELSE 'SALES3'
    END
FROM H;
GO

/*====================================================================
  4. INVOICE LINES  (1-6 per invoice)
====================================================================*/
;WITH Shape AS (
    SELECT i.InvNo,
           LineCount = 1 + ((CONVERT(int, SUBSTRING(HASHBYTES('SHA2_256', CONCAT('lines|', i.InvNo)), 1, 4)) & 2147483647) % 6)
    FROM legacy.tblSalesInvoice i
),
Raw AS (
    SELECT s.InvNo,
           LineNum = CAST(l.n AS smallint),
           hItem  = CONVERT(int, SUBSTRING(HASHBYTES('SHA2_256', CONCAT('item|',  s.InvNo, '|', l.n)), 1, 4)) & 2147483647,
           hQty   = CONVERT(int, SUBSTRING(HASHBYTES('SHA2_256', CONCAT('qty|',   s.InvNo, '|', l.n)), 1, 4)) & 2147483647,
           hPrice = CONVERT(int, SUBSTRING(HASHBYTES('SHA2_256', CONCAT('price|', s.InvNo, '|', l.n)), 1, 4)) & 2147483647,
           hDisc  = CONVERT(int, SUBSTRING(HASHBYTES('SHA2_256', CONCAT('disc|',  s.InvNo, '|', l.n)), 1, 4)) & 2147483647
    FROM Shape s
    JOIN #Nums l ON l.n <= s.LineCount
),
Calc AS (
    SELECT r.InvNo,
           r.LineNum,
           ItemCode = CAST('ITM' + RIGHT('00000' + CAST(1 + (r.hItem % 60) AS varchar(5)), 5) AS char(15)),
           -- some fractional quantities on purpose (rounding edge cases)
           Qty = CAST(1 + (r.hQty % 40) AS decimal(18,4))
                 + CASE WHEN r.hQty % 7 = 0 THEN 0.5000 ELSE 0.0000 END,
           PriceMult = 1.15 + CAST(r.hPrice % 45 AS decimal(9,4)) / 100.0,
           -- discounts on roughly 1 line in 5
           DiscPct = CAST(CASE WHEN r.hDisc % 5 = 0 THEN r.hDisc % 16 ELSE 0 END AS decimal(5,2))
    FROM Raw r
),
Priced AS (
    SELECT c.InvNo, c.LineNum, c.ItemCode, c.Qty, c.DiscPct,
           UnitPrice = CAST(ROUND(it.StdCost * c.PriceMult, 2) AS money)
    FROM Calc c
    JOIN legacy.tblItem it ON it.ItemCode = c.ItemCode
)
INSERT INTO legacy.tblSalesInvoiceDet (InvNo, LineNum, ItemCode, Qty, UnitPrice, DiscPct, LineTotal)
SELECT p.InvNo,
       p.LineNum,
       p.ItemCode,
       p.Qty,
       p.UnitPrice,
       p.DiscPct,
       CAST(ROUND(CAST(p.Qty AS decimal(18,4))
                  * CAST(p.UnitPrice AS decimal(18,4))
                  * (1 - p.DiscPct / 100.0), 2) AS money)
FROM Priced p;
GO

/*====================================================================
  5. ROLL UP HEADER TOTALS FROM THE LINES
     Total = SUM(LineTotal)   VAT = 11%   Net = Total + VAT
====================================================================*/
UPDATE i
SET TotalAmount = t.LineSum,
    VatAmount   = CAST(ROUND(t.LineSum * 0.11, 2) AS money),
    NetAmount   = t.LineSum + CAST(ROUND(t.LineSum * 0.11, 2) AS money)
FROM legacy.tblSalesInvoice i
JOIN (
    SELECT InvNo, LineSum = CAST(SUM(CAST(LineTotal AS decimal(18,4))) AS money)
    FROM legacy.tblSalesInvoiceDet
    GROUP BY InvNo
) t ON t.InvNo = i.InvNo;
GO

/*====================================================================
  6. DELIBERATE DATA DRIFT  (3 invoices)

     Real legacy systems accumulate headers whose stored totals no
     longer match their lines. The web app recalculates from the lines
     and shows a warning badge. These three invoices prove it works.

     Invoices: 1007, 1153, 1288
====================================================================*/
UPDATE legacy.tblSalesInvoice
SET TotalAmount = TotalAmount + 12.50,
    VatAmount   = CAST(ROUND((TotalAmount + 12.50) * 0.11, 2) AS money),
    NetAmount   = (TotalAmount + 12.50) + CAST(ROUND((TotalAmount + 12.50) * 0.11, 2) AS money)
WHERE InvNo IN (1007, 1153, 1288);
GO

/*====================================================================
  7. VERIFICATION - read the output of these before writing any C#
====================================================================*/
PRINT '--- Row counts ---';
SELECT 'Customers' AS Entity, COUNT(*) AS Cnt FROM legacy.tblCustomer
UNION ALL SELECT 'Items',         COUNT(*) FROM legacy.tblItem
UNION ALL SELECT 'Invoices',      COUNT(*) FROM legacy.tblSalesInvoice
UNION ALL SELECT 'Invoice lines', COUNT(*) FROM legacy.tblSalesInvoiceDet;

PRINT '--- Date range (should span ~18 months) ---';
SELECT MinDate = MIN(InvDate), MaxDate = MAX(InvDate) FROM legacy.tblSalesInvoice;

PRINT '--- Posted split (expect roughly 70/30) ---';
SELECT PostedFlag, Cnt = COUNT(*) FROM legacy.tblSalesInvoice GROUP BY PostedFlag;

PRINT '--- Header/line mismatches (expect EXACTLY 3: 1007, 1153, 1288) ---';
SELECT i.InvNo,
       HeaderTotal = i.TotalAmount,
       LineTotal   = t.LineSum,
       Diff        = i.TotalAmount - t.LineSum
FROM legacy.tblSalesInvoice i
JOIN (
    SELECT InvNo, LineSum = CAST(SUM(CAST(LineTotal AS decimal(18,4))) AS money)
    FROM legacy.tblSalesInvoiceDet GROUP BY InvNo
) t ON t.InvNo = i.InvNo
WHERE ABS(i.TotalAmount - t.LineSum) > 0.01
ORDER BY i.InvNo;

PRINT '--- Sample: 10 most recent invoices ---';
SELECT TOP (10) i.InvNo, i.InvDate, i.CustCode, c.CustName,
       i.TotalAmount, i.VatAmount, i.NetAmount, i.PostedFlag
FROM legacy.tblSalesInvoice i
JOIN legacy.tblCustomer c ON c.CustCode = i.CustCode
ORDER BY i.InvDate DESC;

PRINT '--- Sample: one full invoice with its lines ---';
SELECT * FROM legacy.tblSalesInvoice WHERE InvNo = 1042;
SELECT d.*, it.ItemDesc, it.UOM
FROM legacy.tblSalesInvoiceDet d
JOIN legacy.tblItem it ON it.ItemCode = d.ItemCode
WHERE d.InvNo = 1042
ORDER BY d.LineNum;
GO
