public with sharing class EngagementController {
    public class EngagementSummaryResponse {
        @AuraEnabled public Decimal amount;
        @AuraEnabled public Integer completedTasks;
        @AuraEnabled public Integer upcomingEvents;
        @AuraEnabled public String engagementName;
    }

    @AuraEnabled(cacheable=true)
    public static EngagementSummaryResponse getEngagementSummary(Id engagementId) {
        if (engagementId == null) {
            throw new AuraHandledException('Engagement Id is required.');
        }

        EngagementSummaryResponse response = new EngagementSummaryResponse();
        response.amount = resolveAmount(engagementId);
        response.completedTasks = [
            SELECT COUNT()
            FROM Task
            WHERE WhatId = :engagementId
            AND IsClosed = true
        ];
        response.upcomingEvents = [
            SELECT COUNT()
            FROM Event
            WHERE WhatId = :engagementId
            AND StartDateTime >= :System.now()
        ];

        Engagement__c engagementRecord = [
            SELECT Id, Name
            FROM Engagement__c
            WHERE Id = :engagementId
            LIMIT 1
        ];
        response.engagementName = engagementRecord.Name;

        return response;
    }

    @AuraEnabled
    public static void createFollowUpTask(Id engagementId, String engagementName) {
        if (engagementId == null) {
            throw new AuraHandledException('Engagement Id is required.');
        }

        Task followUpTask = new Task(
            WhatId = engagementId,
            Subject = buildTaskSubject(engagementName),
            Status = resolveTaskStatus(),
            ActivityDate = Date.today()
        );
        insert followUpTask;
    }

    private static Decimal resolveAmount(Id engagementId) {
        Map<String, Schema.SObjectField> fieldMap = Schema.SObjectType.Engagement__c.fields.getMap();

        List<String> amountFields = new List<String>();
        if (fieldMap.containsKey('Amount__c')) {
            amountFields.add('Amount__c');
        }

        for (String fieldName : fieldMap.keySet()) {
            Schema.DescribeFieldResult describeField = fieldMap.get(fieldName).getDescribe();
            if (describeField.getType() == Schema.DisplayType.CURRENCY && fieldName.toLowerCase().contains('amount')) {
                amountFields.add(fieldName);
            }
        }

        for (String amountField : amountFields) {
            String query = 'SELECT ' + amountField + ' FROM Engagement__c WHERE Id = :engagementId LIMIT 1';
            SObject engagementRecord = Database.query(query);
            Object amountValue = engagementRecord.get(amountField);
            if (amountValue != null) {
                return (Decimal)amountValue;
            }
        }

        return 0;
    }

    private static String buildTaskSubject(String engagementName) {
        String subjectName = String.isBlank(engagementName) ? 'Engagement' : engagementName;
        return 'Follow-up Call - ' + subjectName;
    }

    private static String resolveTaskStatus() {
        for (Schema.PicklistEntry entry : Schema.SObjectType.Task.fields.Status.getPicklistValues()) {
            if (entry.isActive()) {
                return entry.getValue();
            }
        }

        return 'Not Started';
    }
}