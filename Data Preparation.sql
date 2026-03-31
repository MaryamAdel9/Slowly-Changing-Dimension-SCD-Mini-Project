
CREATE TABLE dbo.Staging_Customer (
    SourceCustomerID INT PRIMARY KEY,
    FirstName NVARCHAR(100) NOT NULL,
    LastName NVARCHAR(100) NOT NULL,
    Email NVARCHAR(255) NULL,
    PhoneNumber NVARCHAR(50) NULL,
    Address NVARCHAR(255) NULL,
    City NVARCHAR(100) NULL,
    State NVARCHAR(100) NULL,
    ZipCode NVARCHAR(20) NULL,
    CustomerSegment NVARCHAR(50) NULL,
    LoadDate DATETIME DEFAULT GETDATE()
);
------------
CREATE TABLE dbo.Dim_Customer (
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    SourceCustomerID INT NOT NULL,
    FirstName NVARCHAR(100) NOT NULL,
    LastName NVARCHAR(100) NOT NULL,
    Email NVARCHAR(255) NULL,
    PhoneNumber NVARCHAR(50) NULL,
    Address NVARCHAR(255) NULL,
    City NVARCHAR(100) NULL,
    State NVARCHAR(100) NULL,
    ZipCode NVARCHAR(20) NULL,
    CustomerSegment NVARCHAR(50) NULL,
    StartDate DATETIME NOT NULL,
    EndDate DATETIME NULL,
    IsCurrent BIT NOT NULL
);
--------------------

INSERT INTO dbo.Staging_Customer (SourceCustomerID, FirstName, LastName, Email, PhoneNumber, Address, City, State, ZipCode, CustomerSegment)
VALUES
(101, 'Maryam', 'Adel', 'Maryam.Adel@example.com', '01120688473', 'Mokattam', 'Anytown', 'CA', '90210', 'Gold'),
(102, 'Ali', 'youssef', 'Ali.y@example.com', '0102293455', 'Maadi', 'Degla', 'NY', '10001', 'Silver'),
(103, 'Dalia', 'Ahmed', 'Dalia.b@example.com', '011302222873', 'New Cairo', 'Mivida', 'TX', '75001', 'New');
----------------------

TRUNCATE TABLE [dbo].[Staging_Customer]
----------------------

INSERT INTO dbo.Staging_Customer (SourceCustomerID, FirstName, LastName, Email, PhoneNumber, Address, City, State, ZipCode, CustomerSegment)
VALUES
(101, 'Maryam', 'Adel', 'Maryam.A@newexample.com', '01120688473', 'Zahraa Maadi', 'Anytown', 'CA', '90210', 'Gold'), -- Email and Address change
(102, 'Ali', 'youssef', 'Ali.y@example.com', '0102293455', 'Maadi', 'Degla', 'NY', '10001', 'Platinum'), -- Segment change
(104, 'Diana', 'Potros', 'diana.p@example.com', '01130448888', 'Giza', 'Faisal', 'DC', '20001', 'New'); -- New customer


execute dbo.SP_Customer_SCD


select *
from dbo.Dim_Customer