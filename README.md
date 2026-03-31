# Slowly Changing Dimension (SCD) Mini-Project

## 1. Business Idea: E-commerce Customer Relationship Management (CRM)

An e-commerce company aims to enhance it's customer relationship management and analytical capabilities. They need to track customer information, including demographics and contact details, and maintain a historical record of these changes over time. This historical data is crucial for various analytical purposes, such as understanding customer behaviour evolution, performing targeted marketing campaigns based on past dempgraphics, and ensuring data integrity for compliance.

## 2. Data Model

Implement a 'Dim_Customer' dimension table in a data warehouse environment, populated from a 'Staging_Customer' table which represents incoming data from the operational system.

### 2.1. Staging Table: `Staging_Customer`

This table holds the most recent customer data extracted from the operational system before it is processed and loaded into the `DimCustomer` dimension.

| Column Name       | Data Type     | Description                                       |
| :---------------- | :------------ | :------------------------------------------------ |
| `SourceCustomerID`| `INT`         | Unique identifier of the customer from the source system (Natural Key). |
| `FirstName`       | `NVARCHAR(100)`| Customer's first name.                            |
| `LastName`        | `NVARCHAR(100)`| Customer's last name.                             |
| `Email`           | `NVARCHAR(255)`| Customer's email address.                         |
| `PhoneNumber`     | `NVARCHAR(50)` | Customer's phone number.                          |
| `Address`         | `NVARCHAR(255)`| Customer's street address.                        |
| `City`            | `NVARCHAR(100)`| Customer's city.                                  |
| `State`           | `NVARCHAR(100)`| Customer's state.                                 |
| `ZipCode`         | `NVARCHAR(20)` | Customer's zip code.                              |
| `CustomerSegment` | `NVARCHAR(50)` | Current segment the customer belongs to. |
| `LoadDate`        | `DATETIME`    | Timestamp when the record was loaded into the staging area. |

### 2.2. Dimension Table: `DimCustomer`

This table stores the customer dimension data, utilizing Slowly Changing Dimension logic to handle historical changes.

| Column Name       | Data Type     | Description                                       |
| :---------------- | :------------ | :------------------------------------------------ |
| `CustomerID`      | `INT IDENTITY(1,1)` | Surrogate key, unique identifier for each dimension record. (Primary Key) |
| `SourceCustomerID`| `INT`         | Natural key, links to the original customer ID in the source system. |
| `FirstName`       | `NVARCHAR(100)`| Customer's first name.                            |
| `LastName`        | `NVARCHAR(100)`| Customer's last name.                             |
| `Email`           | `NVARCHAR(255)`| Customer's email address (SCD Type 1).            |
| `PhoneNumber`     | `NVARCHAR(50)` | Customer's phone number (SCD Type 1).             |
| `Address`         | `NVARCHAR(255)`| Customer's street address (SCD Type 2).           |
| `City`            | `NVARCHAR(100)`| Customer's city (SCD Type 2).                     |
| `State`           | `NVARCHAR(100)`| Customer's state (SCD Type 2).                    |
| `ZipCode`         | `NVARCHAR(20)` | Customer's zip code (SCD Type 2).                 |
| `CustomerSegment` | `NVARCHAR(50)` | Customer's segment (SCD Type 2).                  |
| `StartDate`       | `DATETIME`    | The date and time when this version of the customer record became active. |
| `EndDate`         | `DATETIME`    | The date and time when this version of the customer record became inactive. `NULL` for the currently active record. |
| `IsCurrent`       | `BIT`         | Flag indicating if this is the currently active record (1 = True, 0 = False). |

## 3. Slowly Changing Dimension (SCD) Strategy

This project will demonstrate the implementation of **SCD Type1** and **SCD Type2** within a single stored procedure.

* **SCD Type1 (Overwrite):** For attributes where only the most current value is needed. When a change occurs, the existing record in 'DimCustomer' is updated directly. In our 'Dim_Customer' table, 'Email' and 'PhoneNumber' will be handled as SCD Type1 attributes.

* **SCD Type2 (New Record):** For attributes where historical tracking is important. When a change occurs, a new record is created in 'Dim_Customer' with the updated data. The previous record is marked as inactive by setting its 'EndDate' and 'IsCurrent' flag. 
In our 'Dim_Customer' table, 'Address', 'City', 'State', 'ZipCode', and 'CustomerSegment' will be handled as SCD Type2 attributes. 'FirstName' and 'LastName' will be treated as part of the Type2 change only for demonstration purposes

## 4. Stored Procedure Logic Overview

The procedure will perform the following steps:

1. **Identify New Records:** Find customers in 'Staging_Customer' that do not exist in 'Dim_Customer' based on 'SourceCustomerID'. Insert these as new, active records into 'Dim_Customer'.
2. **Identify Changed Records (SCD Type2):** Find customers in 'Staging_Customer' that exist in 'Dim_Customer' but have changes in SCD Type2 attributes ('Address', 'City', 'State', 'ZipCode', 'CustomerSegment', 'FirstName', 'LastName') compared to their *current* 'Dim_Customer' record. For these:
    * Update the 'EndDate' and 'IsCurrent' flag of the existing 'Dim_Customer' record to mark it as inactive.
    * Insert a new record into 'Dim_Customer' with the updated data, a new 'startDate', and 'IsCurrent' set to 1.
3. **Identity Changed Records (SCD Type1):** Find customers in 'Staging_Customer' that exist in 'Dim_Customer' and have changes in SCD Type1 attributes ('Email', 'PhoneNumber') but *no changes* in SCD Type2 attributes. For these, update the 'Email' and 'PhoneNumber' directly in the *current* 'Dim_Customer' record.