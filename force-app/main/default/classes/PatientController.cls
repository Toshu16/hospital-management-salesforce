/**
 * Controller for Patient__c CRUD operations.
 * Exposes @AuraEnabled methods for Lightning Web Components.
 */
public with sharing class PatientController {

    /**
     * Retrieves all patient records ordered by name.
     * @return List of Patient__c records
     */
    @AuraEnabled(cacheable=true)
    public static List<Patient__c> getPatients() {
        return PatientService.getPatients();
    }

    /**
     * Retrieves a single patient by Salesforce Id.
     * @param patientId Salesforce Id of the patient record
     * @return Patient__c record
     */
    @AuraEnabled(cacheable=true)
    public static Patient__c getPatientById(Id patientId) {
        return PatientService.getPatientById(patientId);
    }

    /**
     * Creates a new patient record.
     * @param patient Patient__c record with field values (Id not required)
     * @return Newly created Patient__c record
     */
    @AuraEnabled
    public static Patient__c createPatient(Patient__c patient) {
        return PatientService.createPatient(patient);
    }

    /**
     * Updates an existing patient record.
     * @param patient Patient__c record including Id and fields to update
     * @return Updated Patient__c record
     */
    @AuraEnabled
    public static Patient__c updatePatient(Patient__c patient) {
        return PatientService.updatePatient(patient);
    }

    /**
     * Deletes a patient record by Id.
     * @param patientId Salesforce Id of the patient to delete
     */
    @AuraEnabled
    public static void deletePatient(Id patientId) {
        PatientService.deletePatient(patientId);
    }
}
