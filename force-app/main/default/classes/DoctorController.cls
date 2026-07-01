/**
 * Controller for Doctor__c CRUD operations.
 * Exposes @AuraEnabled methods for Lightning Web Components.
 */
public with sharing class DoctorController {

    /**
     * Retrieves all doctor records ordered by name.
     * @return List of Doctor__c records
     */
    @AuraEnabled(cacheable=true)
    public static List<Doctor__c> getDoctors() {
        return DoctorService.getDoctors();
    }

    /**
     * Retrieves a single doctor by Salesforce Id.
     * @param doctorId Salesforce Id of the doctor record
     * @return Doctor__c record
     */
    @AuraEnabled(cacheable=true)
    public static Doctor__c getDoctorById(Id doctorId) {
        return DoctorService.getDoctorById(doctorId);
    }

    /**
     * Creates a new doctor record.
     * @param doctor Doctor__c record with field values (Id not required)
     * @return Newly created Doctor__c record
     */
    @AuraEnabled
    public static Doctor__c createDoctor(Doctor__c doctor) {
        return DoctorService.createDoctor(doctor);
    }

    /**
     * Updates an existing doctor record.
     * @param doctor Doctor__c record including Id and fields to update
     * @return Updated Doctor__c record
     */
    @AuraEnabled
    public static Doctor__c updateDoctor(Doctor__c doctor) {
        return DoctorService.updateDoctor(doctor);
    }

    /**
     * Deletes a doctor record by Id.
     * @param doctorId Salesforce Id of the doctor to delete
     */
    @AuraEnabled
    public static void deleteDoctor(Id doctorId) {
        DoctorService.deleteDoctor(doctorId);
    }
}
