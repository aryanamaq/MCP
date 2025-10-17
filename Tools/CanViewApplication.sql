
CREATE PROCEDURE Auth.CanViewApplication @ApplicationID INT
                                        ,@LenderCode CHAR(10)
AS
    SET NOCOUNT ON;

    DECLARE @appID INT = @ApplicationID;
    DECLARE @lenCode CHAR(10) = @LenderCode;

    --Short circuit logic for new applications and CUDL users
    IF @appID <= 0
       OR LTRIM(RTRIM(@lenCode)) = '000'
        BEGIN
            SELECT 1 AS LenderCanViewApplication;
            RETURN;
        END;

    DECLARE @OrganizationID INT
           ,@OrganizationTypeID INT
           ,@LenderCanViewApplication BIT;

    SET @LenderCanViewApplication = 1;

    SELECT @OrganizationID = o.OrganizationID
          ,@OrganizationTypeID = o.OrganizationTypeID
    FROM dbo.Lender l 
         INNER JOIN dbo.Organization o ON l.OrganizationID = o.OrganizationID
    WHERE l.LenderCode = @lenCode;

    IF @OrganizationTypeID IS NULL
       OR @OrganizationTypeID = 1
       OR @OrganizationID IS NULL
        BEGIN
            SET @LenderCanViewApplication = 0;
        END;
    ELSE IF NOT EXISTS (SELECT * FROM dbo.Application WHERE Application.ApplicationID = @appID AND Application.LenderID = @OrganizationID)
        BEGIN
            IF @OrganizationTypeID = 2 -- Lender
                BEGIN
                    SET @LenderCanViewApplication = 0;
                END;
            ELSE IF @OrganizationTypeID IN ( 4, 5 ) -- CUSO & ACORP
                BEGIN
                    IF NOT EXISTS (SELECT * FROM dbo.ApplicationCUSO WHERE ApplicationCUSO.ApplicationID = @appID AND ApplicationCUSO.OrganizationID = @OrganizationID)
                       AND NOT EXISTS (SELECT *
                                       FROM dbo.Application a 
                                            INNER JOIN dbo.OrganizationRelationship o ON a.LenderID = o.OrganizationID
                                       WHERE a.ApplicationID = @appID
                                             AND o.ParentOrganizationID = @OrganizationID)
                        BEGIN
                            SET @LenderCanViewApplication = 0;
                        END;
                END;
        END;

    SELECT @LenderCanViewApplication AS LenderCanViewApplication;
