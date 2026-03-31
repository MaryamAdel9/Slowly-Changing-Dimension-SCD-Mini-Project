CREATE OR ALTER PROCEDURE dbo.SP_Customer_SCD
AS
BEGIN
    DECLARE @currentDateTime DATETIME = getdate()

    -- 1. Handle New Records (Insert records from Staging_Customer that don't exist in DimCustomer)
    INSERT INTO [dbo].[Dim_Customer](
        [SourceCustomerID]
        ,[FirstName]
        ,[LastName]
        ,[Email]
        ,[PhoneNumber]
        ,[Address]
        ,[City]
        ,[State]
        ,[ZipCode]
        ,[CustomerSegment]
        ,[StartDate]
        ,[EndDate]
        ,[IsCurrent]
    ) 
    SELECT S.[SourceCustomerID]
        ,S.[FirstName]
        ,S.[LastName]
        ,S.[Email]
        ,S.[PhoneNumber]
        ,S.[Address]
        ,S.[City]
        ,S.[State]
        ,S.[ZipCode]
        ,S.[CustomerSegment]
        ,@currentDateTime as [StartDate]
        ,NULL [EndDate]
        ,1 as [IsCurrent]
    FROM [dbo].[Staging_Customer]  AS S
    LEFT JOIN [dbo].[Dim_Customer] AS T
    ON S.[SourceCustomerID] = T.[SourceCustomerID] 
    WHERE T.[SourceCustomerID] IS NULL 
    

    --2. Handle SCD type2 changes (1. close old records<update statement>, 2. insert new records with the updated data<insert statment>)
    -- This involves identifying changes in Type2 attributes for currently active records
    -- This comparison between staging and dim tables require Inner join on the natural key With condition on source and target tables type2 attributes

    UPDATE T
    SET T.[IsCurrent] = 0, EndDate = @currentDateTime
    FROM [dbo].[Staging_Customer] AS S
    INNER JOIN [dbo].[Dim_Customer] AS T
    ON S.[SourceCustomerID] = T.[SourceCustomerID]
    WHERE T.IsCurrent = 1
    AND (
        S.Address != T.Address OR
        S.City != T.City OR
        S.CustomerSegment != T.CustomerSegment OR
        S.FirstName != T.FirstName OR
        S.LastName != T.LastName OR
        S.State != T.State OR
        S.ZipCode != T.ZipCode
    )

    INSERT INTO [dbo].[Dim_Customer](
        [SourceCustomerID]
        ,[FirstName]
        ,[LastName]
        ,[Email]
        ,[PhoneNumber]
        ,[Address]
        ,[City]
        ,[State]
        ,[ZipCode]
        ,[CustomerSegment]
        ,[StartDate]
        ,[EndDate]
        ,[IsCurrent]
    )
    SELECT S.[SourceCustomerID]
        ,S.[FirstName]
        ,S.[LastName]
        ,S.[Email]
        ,S.[PhoneNumber]
        ,S.[Address]
        ,S.[City]
        ,S.[State]
        ,S.[ZipCode]
        ,S.[CustomerSegment]
        ,@currentDateTime [StartDate]
        ,NULL AS [EndDate]
        ,1 AS [IsCurrent]
    FROM [dbo].[Staging_Customer] AS S
    INNER JOIN [dbo].[Dim_Customer] AS T
    ON S.[SourceCustomerID] = T.[SourceCustomerID]
    WHERE T.IsCurrent = 0 AND EndDate = @currentDateTime;  -- Ensure it's the record we just deactivated

    -- 3. Handle SCD Type 1 Changes (Updates to existing records that overwrite values)
    -- This applies to records where only 'Type 1' attributes have changed, and no 'Type 2' changes occurred in this batch.

    -- Step 1: Identify records that were just deactivated as part of a Type 2 change
    WITH DeactivatedRecords AS (
        SELECT SourceCustomerID
        FROM [dbo].[Dim_Customer]
        WHERE IsCurrent = 0 
          AND EndDate = @currentDateTime
    )

    UPDATE T
    SET T.Email = S.Email,
        T.PhoneNumber = S.PhoneNumber
    FROM [dbo].[Dim_Customer] AS T
    INNER JOIN [dbo].[Staging_Customer] AS S
        ON T.[SourceCustomerID] = S.[SourceCustomerID]
    LEFT JOIN DeactivatedRecords AS DR
        ON S.SourceCustomerID = DR.SourceCustomerID
    WHERE T.IsCurrent = 1
        -- Check for Type 1 attribute changes
        AND (
            ISNULL(S.Email, '') <> ISNULL(T.Email, '') OR 
            ISNULL(S.PhoneNumber, '') <> ISNULL(T.PhoneNumber, '')
        )
        -- Ensure no Type 2 change happened for this customer in the current execution
        AND DR.SourceCustomerID IS NULL;


    
    --Replaced to avoid Correlated subquery
    --UPDATE T
    --SET Email = S.Email,
    --    PhoneNumber = S.PhoneNumber
    --FROM [dbo].[Staging_Customer] AS S
    --INNER JOIN [dbo].[Dim_Customer] AS T
    --ON S.[SourceCustomerID] = T.[SourceCustomerID]
    --WHERE T.IsCurrent=1
    --    AND (
    --        S.Email != T.Email OR
    --        S.PhoneNumber != T.PhoneNumber
    --    )
    --    AND NOT EXISTS (
    --        SELECT 1
    --        FROM [dbo].[Dim_Customer] AS T_CHECK
    --        WHERE T_CHECK.SourceCustomerID = S.SourceCustomerID
    --        AND T_CHECK.IsCurrent = 0
    --        AND T_CHECK.EndDate = @currentDateTime
    --    )
END 