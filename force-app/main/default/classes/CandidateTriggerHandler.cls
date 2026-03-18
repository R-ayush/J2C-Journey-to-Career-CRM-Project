public with sharing class CandidateTriggerHandler implements ITriggerHandler {
    
    public static Boolean disabled = false;
    
    public Boolean isDisabled() {
        return disabled;
    }

    public void beforeInsert(List<SObject> newItems) {}
    public void beforeUpdate(Map<Id, SObject> newItems, Map<Id, SObject> oldItems) {}
    public void beforeDelete(Map<Id, SObject> oldItems) {}
    
    public void afterInsert(Map<Id, SObject> newItems) {
        CandidateService.handleAfterInsert((Map<Id, Candidate__c>)newItems);
    }
    
    public void afterUpdate(Map<Id, SObject> newItems, Map<Id, SObject> oldItems) {
        CandidateService.handleAfterUpdate((Map<Id, Candidate__c>)newItems, (Map<Id, Candidate__c>)oldItems);
    }
    
    public void afterDelete(Map<Id, SObject> oldItems) {}
    public void afterUndelete(Map<Id, SObject> newItems) {}
}
