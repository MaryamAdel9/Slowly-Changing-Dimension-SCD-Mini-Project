CREATE OR ALTER PROCEDURE SP_Customer_SCD_Using_Merge
AS
BEGIN
	
    DECLARE @CURRENT_TIME DATETIME = GETDATE()

	-- Handle new customers
	-- Identify rows in staging and not in dim
	MERGE INTO [dbo].[Dim_Customer] T
	USING [dbo].[Staging_Customer] S
	ON T.[SourceCustomerID] = S.[SourceCustomerID]
	WHEN NOT MATCHED BY TARGET THEN
		INSERT(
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
          ,[IsCurrent])
		VALUES(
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
          ,@CURRENT_TIME
          ,NULL
          ,1);

    -- Handle type2
    -- Identify rows with changes in type2 attributes
    -- Update the dim to expire them with conditions on type2 attributes
    -- Insert their equivelant from staging with conditions on the rows just deactivated
    MERGE INTO [dbo].[Dim_Customer] T
    USING [dbo].[Staging_Customer] S
    ON T.[SourceCustomerID] = S.[SourceCustomerID]
    WHEN MATCHED 
        AND T.isCurrent = 1
        AND (
            S.Address <> T.Address OR
            S.City <> T.City OR
            S.CustomerSegment <> T.CustomerSegment OR
            S.FirstName <> T.FirstName OR
            S.LastName <> T.LastName OR
            S.State <> T.State OR
            S.ZipCode <> T.ZipCode)
    THEN 
        UPDATE SET 
            T.isCurrent = 0, EndDate = @CURRENT_TIME;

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
          ,@CURRENT_TIME [StartDate]
          ,NULL [EndDate]
          ,1 [IsCurrent]
    FROM [dbo].[Staging_Customer] S
    INNER JOIN [dbo].[Dim_Customer] T
    ON T.[SourceCustomerID] = S.[SourceCustomerID]
    WHERE T.IsCurrent = 0 AND T.EndDate = @CURRENT_TIME


    -- Handle type1
    -- Identify rows which include changes in type1 attributes
    MERGE INTO [dbo].[Dim_Customer] T
    USING [dbo].[Staging_Customer] S
    ON T.[SourceCustomerID] = S.[SourceCustomerID]
    WHEN MATCHED 
        AND T.isCurrent = 1
        AND (S.Email <> T.Email OR S.PhoneNumber <> T.PhoneNumber)
    THEN 
        UPDATE SET
            T.Email = S.Email, T.PhoneNumber = S.PhoneNumber;


END