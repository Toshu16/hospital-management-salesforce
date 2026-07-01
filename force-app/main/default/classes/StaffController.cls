/**
 * Controller for Staff__c CRUD operations.
 * Exposes @AuraEnabled methods for Lightning Web Components.
 */
public with sharing class StaffController {

    /**
     * Retrieves all staff records ordered by name.
     * @return List of Staff__c records
     */
    @AuraEnabled(cacheable=true)
    public static List<Staff__c> getStaff() {
        return StaffService.getStaff();
    }

    /**
     * Retrieves a single staff member by Salesforce Id.
     * @param staffId Salesforce Id of the staff record
     * @return Staff__c record
     */
    @AuraEnabled(cacheable=true)
    public static Staff__c getStaffById(Id staffId) {
        return StaffService.getStaffById(staffId);
    }

    /**
     * Creates a new staff record.
     * @param staff Staff__c record with field values (Id not required)
     * @return Newly created Staff__c record
     */
    @AuraEnabled
    public static Staff__c createStaff(Staff__c staff) {
        return StaffService.createStaff(staff);
    }

    /**
     * Updates an existing staff record.
     * @param staff Staff__c record including Id and fields to update
     * @return Updated Staff__c record
     */
    @AuraEnabled
    public static Staff__c updateStaff(Staff__c staff) {
        return StaffService.updateStaff(staff);
    }

    /**
     * Deletes a staff record by Id.
     * @param staffId Salesforce Id of the staff to delete
     */
    @AuraEnabled
    public static void deleteStaff(Id staffId) {
        StaffService.deleteStaff(staffId);
    }
}
