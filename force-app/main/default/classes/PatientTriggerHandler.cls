/**
 * Handler for Patient__c trigger logic.
 * Contains bulk-safe status management for patient records.
 */
public with sharing class PatientTriggerHandler {

    private static final String STATUS_REGISTERED = 'Registered';
    private static final String STATUS_SCHEDULED = 'Scheduled';

    /**
     * Processes Patient__c records before insert.
     * @param newPatients List of Patient__c records being inserted
     */
    public void beforeInsert(List<Patient__c> newPatients) {
        updateStatusOnInsert(newPatients);
    }

    /**
     * Processes Patient__c records before update.
     * @param newPatients List of updated Patient__c records
     * @param oldPatientsMap Map of prior Patient__c records by Id
     */
    public void beforeUpdate(
        List<Patient__c> newPatients,
        Map<Id, Patient__c> oldPatientsMap
    ) {
        updateStatusOnUpdate(newPatients, oldPatientsMap);
    }

    /**
     * Sets default patient status on insert when status is blank.
     * @param newPatients List of Patient__c records being inserted
     */
    private void updateStatusOnInsert(List<Patient__c> newPatients) {
        for (Patient__c patient : newPatients) {
            if (patient.Appointment__c != null) {
                patient.Status__c = STATUS_SCHEDULED;
            } else if (String.isBlank(patient.Status__c)) {
                patient.Status__c = STATUS_REGISTERED;
            }
        }
    }

    /**
     * Updates patient status when appointment linkage changes.
     * @param newPatients List of updated Patient__c records
     * @param oldPatientsMap Map of prior Patient__c records by Id
     */
    private void updateStatusOnUpdate(
        List<Patient__c> newPatients,
        Map<Id, Patient__c> oldPatientsMap
    ) {
        for (Patient__c patient : newPatients) {
            Patient__c oldPatient = oldPatientsMap.get(patient.Id);

            if (oldPatient == null) {
                continue;
            }

            if (appointmentAssigned(patient, oldPatient)) {
                patient.Status__c = STATUS_SCHEDULED;
            } else if (appointmentRemoved(patient, oldPatient)) {
                patient.Status__c = STATUS_REGISTERED;
            }
        }
    }

    /**
     * Determines the status to assign on patient insert.
     * @param patient Patient__c record being inserted
     * @return Status value for the new patient
     */
    private String resolveInsertStatus(Patient__c patient) {
        if (patient.Appointment__c != null) {
            return STATUS_SCHEDULED;
        }

        return STATUS_REGISTERED;
    }

    /**
     * Checks whether an appointment was newly assigned to the patient.
     * @param patient Updated Patient__c record
     * @param oldPatient Prior Patient__c record
     * @return True when appointment lookup is newly populated
     */
    private Boolean appointmentAssigned(
        Patient__c patient,
        Patient__c oldPatient
    ) {
        return patient.Appointment__c != null
            && patient.Appointment__c != oldPatient.Appointment__c;
    }

    /**
     * Checks whether an appointment was removed from the patient.
     * @param patient Updated Patient__c record
     * @param oldPatient Prior Patient__c record
     * @return True when appointment lookup was cleared
     */
    private Boolean appointmentRemoved(
        Patient__c patient,
        Patient__c oldPatient
    ) {
        return patient.Appointment__c == null
            && oldPatient.Appointment__c != null;
    }
}
