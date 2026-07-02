/**
 * Test class for HospitalUtility.
 * Provides coverage for shared validation and helper methods.
 */
@IsTest
private class HospitalUtilityTest {

    @TestSetup
    static void setupPermissions() {
        HospitalTestHelper.getPrivilegedUser();
    }

    /**
     * Tests validateRecordId with a valid Patient__c Id.
     */
    @IsTest
    static void testValidateRecordIdSuccess() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Patient__c patient = new Patient__c(
                Patient_Name__c = 'Utility Patient',
                Phone__c = '5550100100'
            );
            insert patient;

            Test.startTest();
            HospitalUtility.validateRecordId(
                patient.Id,
                Patient__c.SObjectType,
                'Patient'
            );
            Test.stopTest();

            System.assert(true, 'Validation should pass without exception');
        }
    }

    /**
     * Tests validateRecordId throws when Id is null.
     */
    @IsTest
    static void testValidateRecordIdNull() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                HospitalUtility.validateRecordId(
                    null,
                    Patient__c.SObjectType,
                    'Patient'
                );
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests validateRecordId throws when Id type is invalid.
     */
    @IsTest
    static void testValidateRecordIdInvalidType() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                HospitalUtility.validateRecordId(
                    UserInfo.getUserId(),
                    Patient__c.SObjectType,
                    'Patient'
                );
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests validateNotNull throws when record is null.
     */
    @IsTest
    static void testValidateNotNull() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                HospitalUtility.validateNotNull(null, 'Patient');
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests validateUpdateId throws when Id is missing.
     */
    @IsTest
    static void testValidateUpdateId() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                HospitalUtility.validateUpdateId(new Patient__c(), 'Patient');
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests validateRequiredString throws when value is blank.
     */
    @IsTest
    static void testValidateRequiredString() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                HospitalUtility.validateRequiredString(null, 'Patient Name');
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests validateRequiredId throws when value is null.
     */
    @IsTest
    static void testValidateRequiredId() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                HospitalUtility.validateRequiredId(null, 'Patient');
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests validateRequiredDate throws when value is null.
     */
    @IsTest
    static void testValidateRequiredDate() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                HospitalUtility.validateRequiredDate(null, 'Appointment Date');
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests ensureRecordFound throws when list is empty.
     */
    @IsTest
    static void testEnsureRecordFoundEmpty() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Boolean exceptionThrown = false;
            Id fakeId = HospitalUtility.generateFakeId(Patient__c.SObjectType);

            Test.startTest();
            try {
                HospitalUtility.ensureRecordFound(
                    new List<Patient__c>(),
                    'Patient',
                    fakeId
                );
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'AuraHandledException should be thrown');
        }
    }

    /**
     * Tests buildDmlException returns AuraHandledException with message.
     */
    @IsTest
    static void testBuildDmlException() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Boolean exceptionThrown = false;

            Test.startTest();
            try {
                insert new Patient__c(Patient_Name__c = 'A'.repeat(256));
            } catch (DmlException e) {
                AuraHandledException result = HospitalUtility.buildDmlException(
                    e,
                    'Failed to create patient'
                );
                System.assertNotEquals(null, result);
                exceptionThrown = true;
            }
            Test.stopTest();

            System.assert(exceptionThrown, 'DmlException should occur');
        }
    }

    /**
     * Tests buildException returns AuraHandledException with message.
     */
    @IsTest
    static void testBuildException() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Test.startTest();
            AuraHandledException result = HospitalUtility.buildException(
                new TypeException('Test error'),
                'Operation failed'
            );
            Test.stopTest();

            System.assertNotEquals(null, result);
        }
    }

    /**
     * Tests generateFakeId returns Id with correct key prefix.
     */
    @IsTest
    static void testGenerateFakeId() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            Test.startTest();
            Id fakeId = HospitalUtility.generateFakeId(Doctor__c.SObjectType);
            Test.stopTest();

            System.assertEquals(
                Doctor__c.SObjectType,
                fakeId.getSObjectType(),
                'Fake Id should match Doctor__c type'
            );
        }
    }

    /**
     * Tests queryRecords executes SOQL and returns results.
     */
    @IsTest
    static void testQueryRecords() {
        System.runAs(HospitalTestHelper.getPrivilegedUser()) {
            insert new Staff__c(
                Staff_Name__c = 'Utility Staff',
                Phone__c = '5550100400'
            );

            Test.startTest();
            List<SObject> results = HospitalUtility.queryRecords(
                'SELECT Id, Staff_Name__c FROM Staff__c'
            );
            Test.stopTest();

            System.assertEquals(1, results.size(), 'Query should return one record');
        }
    }
}
