/**
 * Test class for StaffController.
 * Provides coverage for all CRUD operations and validation logic.
 */
@IsTest
private class StaffControllerTest {

    @TestSetup
    static void setupPermissions() {
        HospitalTestHelper.getPrivilegedUser();
    }

    /**
     * Creates a test staff record with sample data.
     * @return Staff__c test record (not inserted)
     */
    private static Staff__c buildTestStaff() {
        return new Staff__c(
            Staff_Name__c = 'Jane Nurse',
            Role__c = 'Nurse',
            Department__c = 'Emergency',
            Phone__c = '5550100300'
        );
    }

    /**
     * Tests getStaff returns inserted staff records.
     */
    @IsTest
    static void testGetStaff() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            insert buildTestStaff();

            Test.startTest();
            List<Staff__c> staffMembers = StaffController.getStaff();
            Test.stopTest();

            System.assertNotEquals(null, staffMembers, 'Staff list should not be null');
            System.assertEquals(1, staffMembers.size(), 'Should return one staff member');
            System.assertEquals(
                'Jane Nurse',
                staffMembers[0].Staff_Name__c,
                'Staff name should match'
            );
        }
    }

    /**
     * Tests getStaffById returns the correct record.
     */
    @IsTest
    static void testGetStaffById() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Staff__c staff = buildTestStaff();
            insert staff;

            Test.startTest();
            Staff__c result = StaffController.getStaffById(staff.Id);
            Test.stopTest();

            System.assertNotEquals(null, result, 'Staff should not be null');
            System.assertEquals(staff.Id, result.Id, 'Ids should match');
            System.assertEquals(
                'Jane Nurse',
                result.Staff_Name__c,
                'Staff name should match'
            );
        }
    }

    /**
     * Tests getStaffById throws when Id is null.
     */
    @IsTest
    static void testGetStaffByIdNullId() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                StaffController.getStaffById(null);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests getStaffById throws when staff is not found.
     */
    @IsTest
    static void testGetStaffByIdNotFound() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Id fakeId = getFakeStaffId();
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                StaffController.getStaffById(fakeId);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests getStaffById throws when Id is not a Staff__c Id.
     */
    @IsTest
    static void testGetStaffByIdInvalidSObjectType() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                StaffController.getStaffById(UserInfo.getUserId());
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests createStaff inserts a valid record.
     */
    @IsTest
    static void testCreateStaff() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Staff__c staff = buildTestStaff();

            Test.startTest();
            Staff__c result = StaffController.createStaff(staff);
            Test.stopTest();

            System.assertNotEquals(null, result.Id, 'Record should have an Id');
            System.assertEquals(
                'Jane Nurse',
                result.Staff_Name__c,
                'Staff name should match'
            );

            List<Staff__c> stored = [
                SELECT Id, Staff_Name__c
                FROM Staff__c
                WHERE Id = :result.Id
            ];
            System.assertEquals(1, stored.size(), 'Record should exist in database');
        }
    }

    /**
     * Tests createStaff validation when name is missing.
     */
    @IsTest
    static void testCreateStaffMissingName() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Staff__c staff = new Staff__c();
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                StaffController.createStaff(staff);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests createStaff validation when staff is null.
     */
    @IsTest
    static void testCreateStaffNullData() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                StaffController.createStaff(null);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests createStaff handles DML errors when field length is exceeded.
     */
    @IsTest
    static void testCreateStaffDmlFailure() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Staff__c staff = buildTestStaff();
            staff.Staff_Name__c = 'A'.repeat(256);
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                StaffController.createStaff(staff);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests updateStaff modifies an existing record.
     */
    @IsTest
    static void testUpdateStaff() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Staff__c staff = buildTestStaff();
            insert staff;
            staff.Staff_Name__c = 'Jane Senior Nurse';
            staff.Department__c = 'ICU';

            Test.startTest();
            Staff__c result = StaffController.updateStaff(staff);
            Test.stopTest();

            System.assertEquals('Jane Senior Nurse', result.Staff_Name__c);
            System.assertEquals('ICU', result.Department__c);
        }
    }

    /**
     * Tests updateStaff validation when Id is missing.
     */
    @IsTest
    static void testUpdateStaffMissingId() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Staff__c staff = buildTestStaff();
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                StaffController.updateStaff(staff);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests updateStaff handles DML errors when record does not exist.
     */
    @IsTest
    static void testUpdateStaffDmlFailure() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Staff__c staff = buildTestStaff();
            staff.Id = getFakeStaffId();
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                StaffController.updateStaff(staff);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests deleteStaff removes a record.
     */
    @IsTest
    static void testDeleteStaff() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Staff__c staff = buildTestStaff();
            insert staff;

            Test.startTest();
            StaffController.deleteStaff(staff.Id);
            Test.stopTest();

            List<Staff__c> remaining = [
                SELECT Id
                FROM Staff__c
                WHERE Id = :staff.Id
            ];
            System.assertEquals(0, remaining.size(), 'Staff should be deleted');
        }
    }

    /**
     * Tests deleteStaff validation when Id is null.
     */
    @IsTest
    static void testDeleteStaffNullId() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                StaffController.deleteStaff(null);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests deleteStaff handles record not found DML errors.
     */
    @IsTest
    static void testDeleteStaffNotFound() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Id fakeId = getFakeStaffId();
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                StaffController.deleteStaff(fakeId);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests deleteStaff validation when Id is not a Staff__c Id.
     */
    @IsTest
    static void testDeleteStaffInvalidSObjectType() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                StaffController.deleteStaff(UserInfo.getUserId());
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Generates a valid-format Staff__c Id that does not exist in the org.
     * @return Fake Staff__c Id
     */
    private static Id getFakeStaffId() {
        String keyPrefix = Staff__c.SObjectType.getDescribe().getKeyPrefix();
        return (Id) (keyPrefix + '0'.repeat(12));
    }
}
