trigger InterviewTrigger on Interview__c (after insert, after update) {
    TriggerDispatcher.run(new InterviewTriggerHandler());
}
