/**
 * Service layer for Staff__c business logic and data access.
 */
public with sharing class StaffService {

    private static final String STAFF_FIELDS =
        'Id, Name, Staff_Name__c, Role__c, Department__c, Phone__c, ' +
        'CreatedDate, LastModifiedDate';

    /**
     * Retrieves all staff records ordered by name.
     * @return List of Staff__c records
     */
    public static List<Staff__c> getStaff() {
        try {
            String query =
                'SELECT ' + STAFF_FIELDS + ' FROM Staff__c ORDER BY Staff_Name__c ASC';
            return (List<Staff__c>) HospitalUtility.queryRecords(query);
        } catch (Exception e) {
            throw HospitalUtility.buildException(
                e,
                'Failed to retrieve staff'
            );
        }
    }

    /**
     * Retrieves a single staff member by Salesforce Id.
     * @param staffId Salesforce Id of the staff record
     * @return Staff__c record
     */
    public static Staff__c getStaffById(Id staffId) {
        try {
            HospitalUtility.validateRecordId(
                staffId,
                Staff__c.SObjectType,
                'Staff'
            );

            List<Staff__c> staffMembers = [
                SELECT
                    Id,
                    Name,
                    Staff_Name__c,
                    Role__c,
                    Department__c,
                    Phone__c,
                    CreatedDate,
                    LastModifiedDate
                FROM Staff__c
                WHERE Id = :staffId
                WITH USER_MODE
                LIMIT 1
            ];

            HospitalUtility.ensureRecordFound(staffMembers, 'Staff', staffId);

            return staffMembers[0];
        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw HospitalUtility.buildException(
                e,
                'Failed to retrieve staff'
            );
        }
    }

    /**
     * Creates a new staff record.
     * @param staff Staff__c record with field values (Id not required)
     * @return Newly created Staff__c record
     */
    public static Staff__c createStaff(Staff__c staff) {
        try {
            validateStaffForSave(staff, false);

            insert staff;

            return getStaffById(staff.Id);
        } catch (DmlException e) {
            throw HospitalUtility.buildDmlException(e, 'Failed to create staff');
        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw HospitalUtility.buildException(e, 'Failed to create staff');
        }
    }

    /**
     * Updates an existing staff record.
     * @param staff Staff__c record including Id and fields to update
     * @return Updated Staff__c record
     */
    public static Staff__c updateStaff(Staff__c staff) {
        try {
            validateStaffForSave(staff, true);

            update staff;

            return getStaffById(staff.Id);
        } catch (DmlException e) {
            throw HospitalUtility.buildDmlException(e, 'Failed to update staff');
        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw HospitalUtility.buildException(e, 'Failed to update staff');
        }
    }

    /**
     * Deletes a staff record by Id.
     * @param staffId Salesforce Id of the staff to delete
     */
    public static void deleteStaff(Id staffId) {
        try {
            HospitalUtility.validateRecordId(
                staffId,
                Staff__c.SObjectType,
                'Staff'
            );

            delete new Staff__c(Id = staffId);
        } catch (DmlException e) {
            throw HospitalUtility.buildDmlException(e, 'Failed to delete staff');
        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw HospitalUtility.buildException(e, 'Failed to delete staff');
        }
    }

    /**
     * Validates staff data before insert or update.
     * @param staff Staff record to validate
     * @param isUpdate True for update, false for insert
     */
    private static void validateStaffForSave(
        Staff__c staff,
        Boolean isUpdate
    ) {
        HospitalUtility.validateNotNull(staff, 'Staff');

        if (isUpdate) {
            HospitalUtility.validateUpdateId(staff, 'Staff');
        }

        HospitalUtility.validateRequiredString(
            staff.Staff_Name__c,
            'Staff Name'
        );
    }
}
