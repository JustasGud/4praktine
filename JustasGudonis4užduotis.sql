-- 1.
ALTER TABLE Abonentas
ADD nuolaida decimal(3, 2) NOT NULL
    CONSTRAINT DF_Abonentas_nuolaida DEFAULT (0.00) WITH VALUES;

-- 2.
ALTER TABLE Asmuo
ADD elPastas varchar(50) NULL;

-- 3.
CREATE TABLE Domenas
(
    domenoID int IDENTITY(1, 1) NOT NULL,
    pavadinimas varchar(15) NOT NULL,
    CONSTRAINT PK_Domenas PRIMARY KEY (domenoID)
);

-- 4.
INSERT INTO Domenas (pavadinimas)
VALUES
    ('gmail.com'),
    ('yahoo.com'),
    ('hotmail.com'),
    ('eif.viko.lt');

-- 5.
EXEC sys.sp_executesql N'
;WITH AtsitiktiniaiDomenai AS
(
    SELECT
        a.asmensID,
        d.pavadinimas,
        ROW_NUMBER() OVER
        (
            PARTITION BY a.asmensID
            ORDER BY NEWID()
        ) AS eilutesNumeris
    FROM Asmuo AS a
    CROSS JOIN Domenas AS d
)
UPDATE a
SET a.elPastas = LOWER
(
    CONCAT
    (
        REPLACE(a.vardas, '' '', ''''),
        ''.'',
        REPLACE(a.pavarde, '' '', ''''),
        ''@'',
        ad.pavadinimas
    )
)
FROM Asmuo AS a
INNER JOIN AtsitiktiniaiDomenai AS ad
    ON ad.asmensID = a.asmensID
   AND ad.eilutesNumeris = 1;
';

-- 6.
CREATE TABLE Mob_telefonas
(
    mobTelID int IDENTITY(1, 1) NOT NULL,
    gamintojas varchar(15) NULL,
    modelis varchar(30) NULL,
    kaina float NULL,
    [kaina/men] float NULL,
    CONSTRAINT PK_Mob_telefonas PRIMARY KEY (mobTelID)
);

-- 7.
ALTER TABLE Abonentas
ADD mobTelID int NULL;

-- 8.
ALTER TABLE Abonentas
ADD CONSTRAINT FK_Abonentas_Mob_telefonas
    FOREIGN KEY (mobTelID) REFERENCES Mob_telefonas (mobTelID);

-- 9.
BULK INSERT Mob_telefonas
FROM 'C:\Users\gudon\Desktop\Studijos\5 semestras\duomenu baziu valdymo sistemos\duomenu baze\mobilieji-telefonai.txt'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    ROWTERMINATOR = '0x0a',
    CODEPAGE = '65001',
    TABLOCK
);

-- 10.
EXEC sys.sp_executesql N'
;WITH AtsitiktiniaiTelefonai AS
(
    SELECT
        a.abonentoID,
        mt.mobTelID,
        ROW_NUMBER() OVER
        (
            PARTITION BY a.abonentoID
            ORDER BY NEWID()
        ) AS eilutesNumeris
    FROM Abonentas AS a
    CROSS JOIN Mob_telefonas AS mt
    WHERE a.sutartiesPabaiga IS NULL
)
UPDATE a
SET a.mobTelID = at.mobTelID
FROM Abonentas AS a
INNER JOIN AtsitiktiniaiTelefonai AS at
    ON at.abonentoID = a.abonentoID
   AND at.eilutesNumeris = 1;
';
