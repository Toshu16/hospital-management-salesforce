/**
 * Trigger for Appointment__c.
 * Delegates business logic to AppointmentTriggerHandler.
 */
trigger AppointmentTrigger on Appointment__c (before insert) {
    if (Trigger.isBefore && Trigger.isInsert) {
        new AppointmentTriggerHandler().beforeInsert(Trigger.new);
    }
}
