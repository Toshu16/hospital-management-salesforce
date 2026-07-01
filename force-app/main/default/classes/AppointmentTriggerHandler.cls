/**
 * Handler for Appointment__c trigger logic.
 * Contains bulk-safe validation and data preparation for appointments.
 */
public with sharing class AppointmentTriggerHandler {

    /**
     * Processes Appointment__c records before insert.
     * @param newAppointments List of Appointment__c records being inserted
     */
    public void beforeInsert(List<Appointment__c> newAppointments) {
        generateAppointmentNumberIfRequired(newAppointments);
        validateAppointmentDates(newAppointments);
        preventDuplicateAppointments(newAppointments);
    }

    /**
     * Generates an appointment number when required.
     * Auto-number Name fields are assigned automatically by Salesforce on insert.
     * @param newAppointments List of Appointment__c records being inserted
     */
    private void generateAppointmentNumberIfRequired(
        List<Appointment__c> newAppointments
    ) {
        if (Schema.SObjectType.Appointment__c.fields.Name.isAutoNumber()) {
            return;
        }

        // Name is a text field in this org; generation is handled by Salesforce configuration.
        for (Appointment__c appointment : newAppointments) {
            if (String.isBlank(appointment.Name)) {
                appointment.addError(
                    'Appointment Number is required when auto-number is not enabled.'
                );
            }
        }
    }

    /**
     * Validates appointment dates on incoming records.
     * @param newAppointments List of Appointment__c records being inserted
     */
    private void validateAppointmentDates(List<Appointment__c> newAppointments) {
        Date today = Date.today();

        for (Appointment__c appointment : newAppointments) {
            if (appointment.Appointment_Date__c == null) {
                appointment.addError('Appointment Date is required.');
                continue;
            }

            if (appointment.Appointment_Date__c < today) {
                appointment.addError('Appointment Date cannot be in the past.');
            }
        }
    }

    /**
     * Prevents duplicate appointments for the same doctor, date, and time.
     * @param newAppointments List of Appointment__c records being inserted
     */
    private void preventDuplicateAppointments(
        List<Appointment__c> newAppointments
    ) {
        Set<String> batchKeys = new Set<String>();
        Set<Id> doctorIds = new Set<Id>();
        Set<Date> appointmentDates = new Set<Date>();

        for (Appointment__c appointment : newAppointments) {
            if (!isDuplicateCheckReady(appointment)) {
                continue;
            }

            String compositeKey = buildCompositeKey(appointment);

            if (batchKeys.contains(compositeKey)) {
                appointment.addError(
                    'Duplicate appointment in the same batch for this doctor, date, and time.'
                );
                continue;
            }

            batchKeys.add(compositeKey);
            doctorIds.add(appointment.Doctor__c);
            appointmentDates.add(appointment.Appointment_Date__c);
        }

        if (doctorIds.isEmpty()) {
            return;
        }

        Map<String, Appointment__c> existingAppointments =
            getExistingAppointmentsByKey(doctorIds, appointmentDates);

        for (Appointment__c appointment : newAppointments) {
            if (!isDuplicateCheckReady(appointment)) {
                continue;
            }

            String compositeKey = buildCompositeKey(appointment);

            if (existingAppointments.containsKey(compositeKey)) {
                appointment.addError(
                    'An appointment already exists for this doctor at the selected date and time.'
                );
            }
        }
    }

    /**
     * Determines whether duplicate validation can run for a record.
     * @param appointment Appointment__c record to evaluate
     * @return True when doctor, date, and time are populated
     */
    private Boolean isDuplicateCheckReady(Appointment__c appointment) {
        return appointment.Doctor__c != null
            && appointment.Appointment_Date__c != null
            && appointment.Appointment_Time__c != null;
    }

    /**
     * Builds a composite key for doctor, date, and time comparison.
     * @param appointment Appointment__c record to evaluate
     * @return Composite key string
     */
    private String buildCompositeKey(Appointment__c appointment) {
        return String.valueOf(appointment.Doctor__c)
            + '|'
            + String.valueOf(appointment.Appointment_Date__c)
            + '|'
            + String.valueOf(appointment.Appointment_Time__c);
    }

    /**
     * Retrieves existing appointments and maps them by composite key.
     * @param doctorIds Doctor Ids to include in the query
     * @param appointmentDates Appointment dates to include in the query
     * @return Map of composite key to existing Appointment__c record
     */
    private Map<String, Appointment__c> getExistingAppointmentsByKey(
        Set<Id> doctorIds,
        Set<Date> appointmentDates
    ) {
        Map<String, Appointment__c> appointmentsByKey =
            new Map<String, Appointment__c>();

        for (Appointment__c existingAppointment : [
            SELECT Id, Doctor__c, Appointment_Date__c, Appointment_Time__c
            FROM Appointment__c
            WHERE Doctor__c IN :doctorIds
            AND Appointment_Date__c IN :appointmentDates
        ]) {
            appointmentsByKey.put(
                buildCompositeKey(existingAppointment),
                existingAppointment
            );
        }

        return appointmentsByKey;
    }
}
