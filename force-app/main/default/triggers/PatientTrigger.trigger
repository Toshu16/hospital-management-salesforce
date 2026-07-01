/**
 * Trigger for Patient__c.
 * Delegates business logic to PatientTriggerHandler.
 */
trigger PatientTrigger on Patient__c (before insert, before update) {
    PatientTriggerHandler handler = new PatientTriggerHandler();

    if (Trigger.isBefore && Trigger.isInsert) {
        handler.beforeInsert(Trigger.new);
    }

    if (Trigger.isBefore && Trigger.isUpdate) {
        handler.beforeUpdate(Trigger.new, Trigger.oldMap);
    }
}
