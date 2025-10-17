
CREATE PROCEDURE Auth.ActionData_GetLenderCode
    @ActionDataID UNIQUEIDENTIFIER
AS 
    BEGIN
        SET NOCOUNT ON

		SELECT [we].[ClientCode] FROM Workflow.[WorkflowEntity] AS [we]
			INNER JOIN [Workflow].[QueueEntity] AS [qe] ON [qe].[WorkflowEntityID] = [we].[WorkflowEntityID]
			INNER JOIN [Workflow].[QueuePathEntity] AS [qpe] ON [qpe].[QueueEntityID] = [qe].[QueueEntityID]
			INNER JOIN [Workflow].[ActionEntity] AS [ae] ON [ae].[QueuePathEntityID] = [qpe].[QueuePathEntityID]
			INNER JOIN [Workflow].[ActionData] AS [ad] ON [ad].[ActionEntityID] = [ae].[ActionEntityID]
		WHERE [ad].[ActionDataID] = @ActionDataID
    
    END
